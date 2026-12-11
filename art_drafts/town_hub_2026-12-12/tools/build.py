"""Reproduce the approved hub pixel assets and both nearest-neighbour previews."""
import importlib.util
import json
import hashlib
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('converter', ROOT.parent / 'codex_convert.py')
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

def names(row):
    if row['prefix'].endswith('_lv'):
        return [row['prefix'] + str(i) for i in range(row['levels'])]
    if row['id'] == '收容所':
        return ['hub_shelter_shut', 'hub_shelter']
    return [row['prefix']]

def build():
    layout = json.loads((ROOT / 'layout.json').read_text())
    specs = c.specs(ROOT / 'codex_town_hub.md')
    expected = ['hub_backdrop'] + [n for r in layout for n in names(r)]
    assert len(expected) == len(set(expected)) == 23
    assert set(specs) == set(expected), set(specs) ^ set(expected)
    for name in expected:
        assert (ROOT / 'source' / (name + '.png')).exists(), name
        assert (ROOT / 'source' / (name + '.json')).exists(), name
    c.main(ROOT / 'source', ROOT / 'pixel', ROOT / 'codex_town_hub.md', ROOT / 'palette_hub.json')
    palette = set(c.palette_cols(ROOT / 'palette_hub.json'))
    manifest = {}
    for name in expected:
        path = ROOT / 'pixel' / (name + '.png')
        img = Image.open(path).convert('RGBA')
        c.check(img, *specs[name], name == 'hub_backdrop', palette)
        manifest[name] = {'size': list(img.size), 'source_sha256': hashlib.sha256((ROOT / 'source' / (name + '.png')).read_bytes()).hexdigest(), 'pixel_sha256': hashlib.sha256(path.read_bytes()).hexdigest()}
    for kind in ('lv0', 'max'):
        canvas = Image.open(ROOT / 'pixel/hub_backdrop.png').convert('RGBA')
        for row in layout:
            name = names(row)[0 if kind == 'lv0' else -1]
            img = Image.open(ROOT / 'pixel' / (name + '.png')).convert('RGBA')
            x,y = row['pos']; w,h = row['size']
            assert img.size == (w,h), name
            assert x-w//2 >= 0 and y-h >= 0 and x+w//2 <= 640 and y <= 400, name
            canvas.alpha_composite(img, (x-w//2,y-h))
        canvas.resize((1280,800), Image.Resampling.NEAREST).save(ROOT / 'pixel' / ('preview_' + kind + '.png'))
    (ROOT / 'manifest.json').write_text(json.dumps({'count':23, 'base_palette':95, 'extra_palette':len(c.extra_palette_cols(ROOT / 'palette_hub.json')), 'assets':manifest}, ensure_ascii=False, indent=2)+'\n')
    print('PASS 23 assets: size, binary alpha, palette, sources and two previews')

if __name__ == '__main__':
    build()
