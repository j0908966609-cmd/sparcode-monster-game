"""Save an image_gen original, exact prompt and reproducible pixel conversion."""
import argparse
import hashlib
import importlib.util
import json
import shutil
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parents[1]
PLAN = json.loads((ROOT / 'plan.json').read_text())
spec = importlib.util.spec_from_file_location('converter', ROOT.parent / 'codex_convert.py')
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()

def record(pack, name, original, actual_prompt, references):
    row = next(r for r in PLAN if r['pack'] == pack and r['id'] == name)
    source = ROOT / pack / 'source' / (name + '.png')
    source.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(original, source)
    w, h, n = row['width'] // row['frames'], row['height'], row['frames']
    img = c.convert(source, w, h, n, False, c.palette_img())
    c.check(img, w, h, n, False, set(c.palette_cols()))
    pixel = ROOT / pack / 'pixel' / (name + '.png')
    pixel.parent.mkdir(parents=True, exist_ok=True)
    img.save(pixel)
    metadata = {
        'id': name, 'tool': 'image_gen', 'pack': pack,
        'prompt_file': row['prompt_file'], 'prompt_file_sha256': row['prompt_file_sha256'],
        'prompt': Path(actual_prompt).read_text(), 'original_tool_path': str(original),
        'references': [{'path': str(p), 'sha256': sha(p)} for p in references],
        'raw_sha256': sha(source), 'raw_size': list(Image.open(source).size),
        'pixel_sha256': sha(pixel), 'pixel_size': list(img.size), 'frames': n,
    }
    target = ROOT / pack / 'provenance' / (name + '.json')
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(json.dumps(metadata, ensure_ascii=False, indent=2) + '\n')
    print(pack, name, img.size, 'saved and checked')

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('pack', choices=['extra', 'totem'])
    parser.add_argument('name')
    parser.add_argument('original', type=Path)
    parser.add_argument('actual_prompt', type=Path)
    parser.add_argument('--reference', action='append', default=[], type=Path)
    args = parser.parse_args()
    record(args.pack, args.name, args.original, args.actual_prompt, args.reference)
