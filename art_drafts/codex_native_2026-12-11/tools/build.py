"""Generate native sprites, variants and local review pages (Pillow 13.0.0)."""
import argparse
import hashlib
import html
import importlib
import json
from pathlib import Path
import re

from PIL import Image, ImageDraw
from pixel_core import PALETTE, rgba

ROOT = Path(__file__).resolve().parent.parent
GROUND = {'ground_plains', 'ground_swamp', 'ground_ash'}


def load_items():
    manifest = json.loads((ROOT / 'manifest.json').read_text())
    # Parse the partner's source independently of the machine-readable manifest.
    parsed = []
    source = (ROOT / 'prompts.md').read_text()
    pattern = r'^([a-z][a-z0-9_]+)｜([^\n]+)\n```\n(.*?)\n```'
    for match in re.finditer(pattern, source, re.M | re.S):
        size = re.search(r'(\d+)×(\d+)', match[2])
        parsed.append((match[1]+'.png', int(size[1]), int(size[2]), match[3]))
    actual = [(a['filename'], a['width'], a['height'], a['prompt']) for a in manifest['assets']]
    if len(actual) != 209 or parsed != actual or len({a[0] for a in actual}) != 209:
        raise ValueError('Manifest does not match all 209 original prompts')
    return manifest['assets']


def frame_spec(item):
    match = re.search(r'每格 (\d+)×(\d+)', item['description'])
    if not match:
        return item['width'], item['height'], 1
    w, h = map(int, match.groups())
    if item['width'] % w or h != item['height']:
        raise ValueError('Invalid frame geometry: ' + item['filename'])
    return w, h, item['width'] // w


def modules_for(items):
    modules = [importlib.import_module(n) for n in ('architecture', 'nature', 'weapons', 'characters', 'towers')]
    owners = {}
    for module in modules:
        for name in module.NAMES:
            if name in owners:
                raise ValueError('Duplicate renderer ownership: ' + name)
            owners[name] = module
    names = {Path(a['filename']).stem for a in items}
    if names != set(owners):
        raise ValueError(f'Renderer coverage missing={names-set(owners)}, extra={set(owners)-names}')
    return owners


def generate(output):
    items = load_items()
    owners = modules_for(items)
    for subdir in ('sprites', 'variants', 'sheets'):
        (output / subdir).mkdir(parents=True, exist_ok=True)
    for item in items:
        name = Path(item['filename']).stem
        w, h, frames = frame_spec(item)
        sheet = Image.new('RGBA', (item['width'], item['height']))
        for frame in range(frames):
            image = owners[name].render(name, w, h, frame)
            if image.mode != 'RGBA' or image.size != (w, h):
                raise ValueError(f'{name}: renderer returned {image.mode} {image.size}')
            sheet.alpha_composite(image, (frame*w, 0))
        sheet.save(output / 'sprites' / item['filename'], optimize=False)
        if name in GROUND:
            combined = Image.new('RGBA', (w*4, h))
            for variant in range(4):
                tile = owners[name].render(name, w, h, variant)
                combined.alpha_composite(tile, (variant*w, 0))
                if variant:
                    tile.save(output / 'variants' / f'{name}_v{variant}.png')
            combined.save(output / 'sheets' / item['filename'])
    (output / 'palette.json').write_text(json.dumps(PALETTE, indent=2)+'\n')
    return items


def review_pages(output, items):
    """Only previews may be enlarged, using nearest neighbour. Sprites never are."""
    directory = output / 'review'
    directory.mkdir(exist_ok=True)
    cards = []
    for index, item in enumerate(items):
        name = Path(item['filename']).stem
        w, h, frames = frame_spec(item)
        title = item['description'].split('｜')[0]
        if '×' in title:
            title = name
        zoom = 2 if w <= 80 and h <= 96 else 1
        label = f'{index+1:03d} · {name} · {item["width"]}×{item["height"]}'
        animation = ''
        if name in GROUND:
            animation = (f'<p>四種無縫變體：</p><img loading="lazy" src="../sheets/{name}.png" '
                         f'width="256" height="64" alt="{name} four variants">')
        if frames > 1 and not name.startswith('town_'):
            anim_frames = 4
            offset = w if name.startswith('hero_') else 0
            animation = (
                f'<div class="anim" style="width:{w*zoom}px;height:{h*zoom}px;'
                f'background-image:url(../sprites/{item["filename"]});'
                f'background-size:{item["width"]*zoom}px {h*zoom}px;'
                f'--start:{-offset*zoom}px;--end:{-(offset+anim_frames*w)*zoom}px;'
                f'animation:walk .65s steps(4) infinite"></div>')
        cards.append(f'<article><h2>{html.escape(title)}</h2><p>{html.escape(label)}</p>'
                     f'<div class="image"><img loading="lazy" src="../sprites/{item["filename"]}" '
                     f'width="{item["width"]*zoom}" height="{h*zoom}" alt="{html.escape(name)}"></div>'
                     f'{animation}<a href="../sprites/{item["filename"]}">PNG 原檔</a></article>')
    page = '''<!doctype html><html lang="zh-Hant"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Codex 原生像素素材 · 209 項</title><style>
body{margin:24px;background:#201f2c;color:#d8c9a3;font:14px system-ui}
header{max-width:900px}input{padding:12px;width:min(90%,500px);margin:16px 0}
main{display:grid;grid-template-columns:repeat(auto-fit,minmax(300px,1fr));gap:16px}
article{padding:16px;border:1px solid #51415b;min-width:0}h2{font-size:16px}
p{overflow-wrap:anywhere}.image{overflow:auto;background:#302b40;padding:12px}
img,.anim{image-rendering:pixelated;image-rendering:crisp-edges}.anim{margin:12px 0}
a{color:#79b8a0}@keyframes walk{from{background-position-x:var(--start)}to{background-position-x:var(--end)}}
</style><header><h1>Codex 原生像素素材 · 209 項</h1>
<p>原生尺寸繪製，共用 31 色加全透明。這是素材包，不代表已替換遊戲畫面。
預覽可放大顯示，PNG 原檔未縮放。人物下方是動畫；王城橫排是三個建築等級。</p>
<p>地面另有 variants/ 的三種變體及 sheets/ 的四格圖集。搜尋檔名或中文名稱：</p>
<input id="q" type="search" placeholder="例如 hunter、教堂、塔" aria-label="搜尋素材">
<p id="count">209 / 209</p></header><main>'''+''.join(cards)+'''</main><script>
const cards=[...document.querySelectorAll('article')];
document.querySelector('#q').addEventListener('input',e=>{
const q=e.target.value.toLowerCase();let count=0;
cards.forEach(c=>{c.hidden=!c.textContent.toLowerCase().includes(q);if(!c.hidden)count++});
document.querySelector('#count').textContent=`${count} / 209`;
});</script></html>'''
    (directory / 'index.html').write_text(page)
    # Contact sheets show the first frame of each item, with native pixels and names.
    for start in range(0, len(items), 30):
        batch = items[start:start+30]
        canvas = Image.new('RGB', (1200, 6*190), '#302b40')
        draw = ImageDraw.Draw(canvas)
        for j, item in enumerate(batch):
            w, h, _ = frame_spec(item)
            im = Image.open(output / 'sprites' / item['filename']).crop((0, 0, w, h))
            zoom = 2 if w <= 80 and h <= 72 else 1
            if zoom == 2:
                im = im.resize((w*2, h*2), Image.Resampling.NEAREST)
            x,y = (j % 6)*200, (j//6)*220
            canvas.paste(im, (x+(200-im.width)//2,y+8), im)
            draw.text((x+7,y+168), item['filename'].removesuffix('.png'), fill='#d8c9a3')
            draw.text((x+7,y+185), f'{item["width"]} x {item["height"]}', fill='#81905a')
        canvas.save(directory / f'contact_{start//30+1:02d}.png')


def digest_files(output):
    files = [p for sub in ('sprites','variants','sheets') for p in (output/sub).glob('*.png')]
    return {str(p.relative_to(output)): hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(files)}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=ROOT)
    parser.add_argument('--no-preview', action='store_true')
    args = parser.parse_args()
    items = generate(args.output)
    if not args.no_preview:
        review_pages(args.output, items)
    (args.output/'sha256.json').write_text(json.dumps(digest_files(args.output),indent=2)+'\n')
    print('Generated 209 named sprites, 9 ground variants, 3 ground sheets; no production resizing.')
