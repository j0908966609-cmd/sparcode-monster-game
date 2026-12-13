"""Check all follow-up prompts, original provenance and reproducible pixels."""
import argparse
import contextlib
import hashlib
import importlib.util
import io
import json
import re
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parents[1]
spec = importlib.util.spec_from_file_location('converter', ROOT.parent / 'codex_convert.py')
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()

def require(condition, message):
    if not condition:
        raise ValueError(message)

def validate(partial=False, reproduce=False):
    plan = json.loads((ROOT / 'plan.json').read_text())
    require(len(plan) == 44 and sum(r['frames'] for r in plan) == 59, 'Expected 44 assets / 59 frames')
    colors = set(c.palette_cols())
    seen_raw, seen_pixels = set(), set()
    done, frames = 0, 0
    for pack, expected_count in [('extra', 32), ('totem', 12)]:
        rows = [r for r in plan if r['pack'] == pack]
        expected = {r['id'] for r in rows}
        require(len(rows) == len(expected) == expected_count, pack + ': inventory')
        prompt_path = REPO / rows[0]['prompt_file']
        source = prompt_path.read_text()
        parsed = {m[1]: m[2] for m in re.finditer(r'^(\w+)｜[^\n]+\n```\n(.*?)\n```', source, re.M | re.S)}
        require(set(parsed) == expected, pack + ': source inventory changed')
        specs = c.specs(prompt_path)
        folders = {'source': '.png', 'pixel': '.png', 'provenance': '.json', 'prompts': '.txt'}
        actual = {}
        for folder, suffix in folders.items():
            actual[folder] = {p.stem for p in (ROOT / pack / folder).glob('*' + suffix)}
            require(actual[folder] <= expected, pack + ': unknown ' + folder)
            if not partial:
                require(actual[folder] == expected, pack + ': missing ' + folder + ' ' + str(expected - actual[folder]))
        for row in rows:
            name = row['id']
            if partial and not all(name in names for names in actual.values()):
                continue
            require(row['prompt_file_sha256'] == sha(prompt_path) and row['prompt'] == parsed[name], name + ': source prompt changed')
            w, h, n = specs[name]
            require((w*n, h, n) == (row['width'], row['height'], row['frames']), name + ': plan dimensions')
            raw = ROOT / pack / 'source' / (name + '.png')
            pixel = ROOT / pack / 'pixel' / (name + '.png')
            record = json.loads((ROOT / pack / 'provenance' / (name + '.json')).read_text())
            prompt = (ROOT / pack / 'prompts' / (name + '.txt')).read_text()
            require(record['tool'] == 'image_gen' and record['id'] == name and record['pack'] == pack, name + ': wrong tool record')
            require(record['prompt'] == prompt and row['prompt'] in prompt, name + ': actual prompt mismatch')
            require(record['prompt_file'] == row['prompt_file'] and record['prompt_file_sha256'] == row['prompt_file_sha256'], name + ': prompt origin mismatch')
            require(record['raw_sha256'] == sha(raw) and record['pixel_sha256'] == sha(pixel), name + ': file SHA mismatch')
            require(record['raw_sha256'] not in seen_raw, name + ': duplicate source')
            seen_raw.add(record['raw_sha256'])
            with Image.open(raw) as original:
                require(list(original.size) == record['raw_size'] and max(original.size) >= 512, name + ': not a high-resolution original')
                original.verify()
            with Image.open(pixel) as image:
                require(image.mode == 'RGBA' and image.format == 'PNG', name + ': expected RGBA PNG')
                require(list(image.size) == record['pixel_size'] and n == record['frames'], name + ': record dimensions')
                c.check(image, w, h, n, False, colors)
                alpha = np.asarray(image)[..., 3]
                require((alpha == 255).any() and (alpha == 0).any(), name + ': empty or no transparent margin')
                signature = (image.size, hashlib.sha256(image.tobytes()).hexdigest())
                require(signature not in seen_pixels, name + ': duplicate pixels')
                seen_pixels.add(signature)
                frame_bytes = []
                for i in range(n):
                    frame = image.crop((i*w, 0, (i+1)*w, h))
                    require(frame.getbbox() is not None, name + ': empty frame')
                    frame_bytes.append(frame.tobytes())
                require(len(set(frame_bytes)) == n, name + ': repeated animation frame')
            if pack == 'totem' and name.endswith('_evo'):
                base = ROOT / pack / 'source' / (name.removesuffix('_evo') + '.png')
                require(any(ref['sha256'] == sha(base) for ref in record['references']), name + ': missing base reference')
            done += 1
            frames += n
        if reproduce:
            with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
                c.main(ROOT / pack / 'source', tmp, prompts=prompt_path)
                for name in actual['pixel']:
                    require(sha(Path(tmp) / (name + '.png')) == sha(ROOT / pack / 'pixel' / (name + '.png')), name + ': CLI reproduction differs')
    if not partial:
        manifest = json.loads((ROOT / 'manifest.json').read_text())
        require((manifest['assets'], manifest['frames'], manifest['colors']) == (done, frames, len(colors)), 'Manifest totals differ')
        require(manifest['converter_sha256'] == sha(ROOT.parent / 'codex_convert.py'), 'Converter version differs')
        require(manifest['runtime_replacement'] is False, 'This pack is independent artwork')
        items = {(r['pack'], r['id']): r for r in manifest['items']}
        require(set(items) == {(r['pack'], r['id']) for r in plan}, 'Manifest inventory differs')
        for (pack, name), item in items.items():
            require(item['raw_sha256'] == sha(ROOT / pack / 'source' / (name+'.png')), name + ': manifest source SHA differs')
            require(item['pixel_sha256'] == sha(ROOT / pack / 'pixel' / (name+'.png')), name + ': manifest pixel SHA differs')
    return done, frames, len(colors)

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--partial', action='store_true')
    parser.add_argument('--reproduce', action='store_true')
    args = parser.parse_args()
    done, frames, colors = validate(args.partial, args.reproduce)
    print(f'{"PARTIAL" if args.partial else "PASS"} {done}/44 assets, {frames}/59 frames, {colors} colors; prompts, hashes, alpha and dimensions verified' + ('; exact CLI reproduction passed' if args.reproduce else ''))
