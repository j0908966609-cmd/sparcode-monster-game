"""Convert drawn frames and build the #280 art previews."""

import argparse
import hashlib
import html
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT.parent
REPO = ART.parent
STUMPS = ART / 'codex_stumps_2026-12-15'
sys.path.insert(0, str(ART))
import codex_convert as converter

FONT = REPO / 'assets/fonts/cubic_11/Cubic_11.ttf'
BG = '#302d36'
PAPER = '#f3e5c9'
SUBTLE = '#c7b392'
NEAREST = Image.Resampling.NEAREST


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def runs(signal):
    transitions = np.flatnonzero(np.diff(np.r_[False, signal, False]))
    return list(zip(transitions[::2], transitions[1::2]))


def cut_gutters(mask, count, perpendicular):
    """Find wide magenta gaps close to equal grid boundaries."""
    occupied = mask.any(axis=perpendicular)
    size = len(occupied)
    stride = size / count
    gaps = [(a, b) for a, b in runs(~occupied) if a > 0 and b < size and b-a >= 3]
    cuts = [0]
    for boundary in range(1, count):
        target = boundary * stride
        candidates = [(a, b) for a, b in gaps if abs((a+b)/2-target) < stride * .32]
        if not candidates:
            raise ValueError(f'no magenta gutter near {target:.0f} of {size}')
        a, b = min(candidates, key=lambda span: abs(sum(span)/2-target))
        cuts.append(int((a+b)//2))
    cuts.append(size)
    if not all(b-a > stride*.43 for a, b in zip(cuts, cuts[1:])):
        raise ValueError(f'inconsistent frame spacing {cuts}')
    return cuts


def source_frames(image, grid, explicit_boxes=None):
    pixels = np.asarray(image.convert('RGB')).astype(np.int32)
    mask = ndimage.binary_opening(~converter.magenta(pixels))
    height, width = mask.shape
    if explicit_boxes:
        boxes = explicit_boxes
    else:
        boxes = []
        columns, rows = grid
        row_cuts = cut_gutters(mask, rows, 1)
        for top, bottom in zip(row_cuts, row_cuts[1:]):
            col_cuts = cut_gutters(mask[top:bottom], columns, 0)
            boxes.extend((left, top, right, bottom) for left, right in zip(col_cuts, col_cuts[1:]))
    frames = []
    for left, top, right, bottom in boxes:
        assert 0 <= left < right <= width and 0 <= top < bottom <= height
        y, x = np.where(mask[top:bottom, left:right])
        if len(x) < 40:
            raise ValueError(f'empty source cell {(left,top,right,bottom)}')
        x0, x1 = int(x.min())+left, int(x.max())+left+1
        y0, y1 = int(y.min())+top, int(y.max())+top+1
        frames.append((pixels[y0:y1,x0:x1], mask[y0:y1,x0:x1], (x0,y0,x1,y1)))
    return frames, boxes


def fit_stump(pixels, mask, width, height, maximum_ink_width):
    """Leave margin around the new cut when matching the old tree footprint."""
    ratio = min(maximum_ink_width/mask.shape[1], (height-1)/mask.shape[0])
    return resize_pose(pixels, mask, width, height, ratio, 'feet')


def resize_pose(pixels, mask, width, height, ratio, anchor):
    """Resample color with an alpha-weighted box filter before quantization."""
    h, w = mask.shape
    target = max(1, round(w*ratio)), max(1, round(h*ratio))
    assert target[0] <= width and target[1] <= height
    opacity = Image.fromarray(mask.astype(np.uint8)*255).resize(target, Image.Resampling.BOX)
    coverage = np.asarray(opacity).astype(float)/255
    masked_rgb = Image.fromarray((pixels*mask[...,None]).astype(np.uint8)).resize(target, Image.Resampling.BOX)
    rgb = np.asarray(masked_rgb).astype(float)/np.maximum(coverage[...,None], 1e-6)
    pose = np.dstack([np.clip(rgb, 0, 255).astype(np.uint8), (coverage > .5).astype(np.uint8)*255])
    x = (width-target[0])//2
    y = (height-target[1])//2 if anchor == 'center' else height-target[1]-1
    if isinstance(anchor, tuple):
        # Coordinates identify the same trunk contact point across drawn poses.
        offset = anchor
        x, y = offset[0], offset[1]
    assert 0 <= x <= width-target[0] and 0 <= y <= height-target[1], (x,y,target)
    cell = np.zeros((height, width, 4), dtype=np.uint8)
    cell[y:y+target[1], x:x+target[0]] = pose
    return cell


def convert_sprite(src, entry, meta, pal):
    width, height, count = entry['width']//entry['frames'], entry['height'], entry['frames']
    if count == 1 and 'ink_width' not in meta:
        return converter.convert(src, width, height, 1, False, pal), {}
    with Image.open(src) as image:
        frames, boxes = source_frames(image, meta['grid'], meta.get('frame_boxes'))
    assert len(frames) == count, entry['id']
    if count == 1:
        pixels, mask, _ = frames[0]
        strip = fit_stump(pixels, mask, width, height, meta['ink_width'])
    else:
        # Keeping one scale across all poses prevents a stump/rubble or a
        # tucked limb from growing when the drawn silhouette contracts.
        max_w = max(mask.shape[1] for _, mask, _ in frames)
        max_h = max(mask.shape[0] for _, mask, _ in frames)
        margin = 0 if entry['id'].startswith('fx_') else 2
        ratio = min((width-margin)/max_w, (height-2)/max_h)
        offsets = meta.get('pose_offsets')
        if offsets:
            ratio = meta.get('pose_scale', ratio)
            placements = [tuple(offset) for offset in offsets]
            assert len(placements) == count, entry['id']
        else:
            anchor = 'center' if entry['id'].startswith('fx_') else 'feet'
            placements = [anchor]*count
        strip = np.hstack([resize_pose(pixels, mask, width, height, ratio, anchor)
                           for (pixels, mask, _), anchor in zip(frames, placements)])
    rgb = Image.fromarray(strip[:,:,:3]).quantize(palette=pal, dither=Image.Dither.NONE).convert('RGB')
    return Image.fromarray(np.dstack([np.asarray(rgb), strip[:,:,3]])), {
        'source_boxes': [list(box) for box in boxes],
        'source_ink': [list(frame[2]) for frame in frames],
    }


def split_sheet(sheet, count):
    width = sheet.width//count
    return [sheet.crop((i*width,0,(i+1)*width,sheet.height)) for i in range(count)]


def text(im, xy, label, size=18, fill=PAPER):
    ImageDraw.Draw(im).text(xy, label, font=ImageFont.truetype(str(FONT), size), fill=fill, anchor='lt')


def show_sprite(im, frame, position, zoom=1):
    if zoom != 1:
        frame = frame.resize((frame.width*zoom, frame.height*zoom), NEAREST)
    im.alpha_composite(frame, position)


def preview_canvas(frame, zoom):
    im = Image.new('RGBA', (frame.width*zoom,frame.height*zoom), BG)
    show_sprite(im, frame, (0,0), zoom)
    return im


def contact_sheet(entry, frames):
    zoom = 4 if frames[0].height <= 20 else 2 if frames[0].height <= 48 else 1
    columns = min(6 if len(frames)==12 else 4, len(frames))
    rows = (len(frames)+columns-1)//columns
    cell_w, cell_h = frames[0].width*zoom+14, frames[0].height*zoom+36
    board = Image.new('RGBA', (columns*cell_w+18,rows*cell_h+57), BG)
    for i, frame in enumerate(frames):
        x, y = 9+(i%columns)*cell_w, 39+(i//columns)*cell_h
        show_sprite(board, frame, (x+7,y+13), zoom)
        text(board, (x+7,y), f'{i+1:02}', 12, SUBTLE)
    if board.width >= 200:
        text(board, (16,12), f"{entry['id']} · {len(frames)}", 16)
    return board


def hero_comparison(heroes):
    """Compare the same action phase and integer zoom across the roster."""
    roles = [('warrior','鬥士'), ('warlock','術士'), ('hunter','獵人'), ('engineer','工程師')]
    board = Image.new('RGBA', (580, 430), BG)
    text(board, (20,67), '原角色', 18, SUBTLE)
    text(board, (20,250), '砍樹第 3 格', 18, SUBTLE)
    for i, (role, label) in enumerate(roles):
        x = 102 + 118*i
        text(board, (x+10,23), label, 20)
        with Image.open(REPO/'assets'/'v2'/f'hero_{role}.png') as original:
            show_sprite(board, original.crop((0,0,32,48)).convert('RGBA'), (x,53), 3)
        show_sprite(board, heroes[f'hero_{role}_gather'][2], (x,236), 3)
    return board


def build_gif(path, frames, milliseconds, zoom, check):
    target = [preview_canvas(frame, zoom).convert('RGB') for frame in frames]
    if check:
        with Image.open(path) as im:
            assert im.size == target[0].size and im.n_frames == len(target), path
            assert im.info.get('loop') == 0, path
            for i, (frame, duration) in enumerate(zip(target, milliseconds)):
                im.seek(i)
                assert im.info['duration'] == duration and im.convert('RGB').tobytes() == frame.tobytes(), (path,i)
    else:
        target[0].save(path, save_all=True, append_images=target[1:], duration=milliseconds,
                       loop=0, optimize=False, disposal=2)
    return digest(path)


def art_category(name):
    if name.startswith('beast_'):
        return '巨獸'
    if name.startswith('wagon_'):
        return '戰車'
    if name.startswith('stump_'):
        return '樹樁'
    return '採集'


def panel_card(asset, gif_names):
    name = asset['id']
    label = html.escape(asset['label'].partition('（')[0].strip())
    is_stump = name.startswith('stump_')
    base = '../../codex_stumps_2026-12-15' if is_stump else '..'
    if len(gif_names) == 2:
        media = ''.join(f'<figure><a href="{p}"><img src="{p}" alt="{label} · {title} GIF"></a>'
                        f'<figcaption>{title}</figcaption></figure>'
                        for p,title in zip(gif_names,('砍樹','挖石')))
    elif gif_names:
        media = f'<a href="{gif_names[0]}"><img src="{gif_names[0]}" alt="{label} GIF"></a>'
    else:
        zoom = (4 if asset['height'] <= 20 else 2) if is_stump else 1
        media = f'<img src="{base}/pixel/{name}.png" alt="{label}" width="{asset["width"]*zoom}">'
    return f'''<article><h3>{label}</h3><div class="previews">{media}</div>
<p>{asset['width']//asset['frames']} × {asset['height']} px · {asset['frames']} 格</p>
<p><a href="{base}/source/{name}.png">原圖</a> · <a href="{base}/pixel/{name}.png">像素 PNG</a> · <a href="{name}_frames.png">逐格圖</a></p></article>'''


def review_html(cards):
    title = '巨獸、戰車、採集與樹樁'
    style = '<p><a href="hero_style.png">四位角色畫風對照</a></p>'
    groups = ''.join(f'<section id="group-{i}"><h2>{name} · {len(items)}</h2>'
                     f'{style if name == "採集" else ""}<div class="cards">{"".join(items)}</div></section>'
                     for i,(name,items) in enumerate(cards.items()))
    nav = ' · '.join(f'<a href="#group-{i}">{name}</a>' for i,name in enumerate(cards))
    return f'''<!doctype html><html lang="zh-Hant"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{title}｜美術驗收</title>
<style>
@font-face{{font-family:Cubic;src:url("../../../assets/fonts/cubic_11/Cubic_11.ttf")}}
*{{box-sizing:border-box}}body{{margin:0;background:#1c1a22;color:#f3e5c9;font:16px/1.55 system-ui,sans-serif}}
main{{max-width:1232px;margin:auto;padding:30px 18px 44px}}
h1,h2{{font:clamp(26px,5vw,44px)/1.25 Cubic,system-ui;margin:0 0 12px}}
h2{{font-size:27px}}h3{{font-size:17px;margin:0 0 9px}}
a{{color:#e9c594}}p{{margin:8px 0}}section{{margin-top:34px}}
.cards{{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(270px,100%),1fr));gap:14px}}
article{{padding:14px;min-width:0;background:{BG};border:1px solid #39323d}}
.previews{{display:flex;align-items:center;justify-content:center;flex-wrap:wrap;gap:8px;min-height:105px}}
.previews a{{display:block;max-width:100%}}
img{{display:block;max-width:100%;height:auto;image-rendering:pixelated}}
figure{{margin:0;text-align:center}}figcaption,footer{{color:#c7b392;font-size:14px}}
footer{{margin-top:35px}}
</style><body><main>
<h1>{title}</h1><p>暗潮紀元 · 27 項美術草稿</p><nav aria-label="素材分類">{nav}</nav>
{groups}<footer>Site by JeffreySha</footer></main></body></html>
'''


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    parser.add_argument('--asset', action='append', help='Inspect selected assets without rebuilding the complete review.')
    args = parser.parse_args()
    palette = converter.palette_img()
    palette_colors = set(converter.palette_cols())
    plans = [(folder, json.loads((folder/'plan.json').read_text())) for folder in (ROOT, STUMPS)]
    all_assets = {entry['id'] for _,plan in plans for entry in plan}
    if args.asset and not set(args.asset) <= all_assets:
        parser.error('unknown --asset')
    review_dir = ROOT/'preview'
    if not args.check:
        review_dir.mkdir(exist_ok=True)

    def png(im, path):
        if args.check:
            with Image.open(path) as saved:
                assert saved.size == im.size and saved.convert('RGBA').tobytes()==im.tobytes(), path
        else:
            im.save(path)
        return digest(path)

    results, cards = {}, {title:[] for title in ('巨獸','戰車','採集','樹樁')}
    heroes = {}
    for folder, plan in plans:
        if not args.check:
            (folder/'pixel').mkdir(exist_ok=True)
        for entry in plan:
            name = entry['id']
            if args.asset and name not in args.asset:
                continue
            source = folder/'source'/(name+'.png')
            meta_path = folder/'provenance'/(name+'.json')
            meta = json.loads(meta_path.read_text())
            assert meta['source_sha256'] == digest(source) and meta['actual_prompt'].strip(), name
            assert entry['prompt_file_sha256'] == digest(REPO/entry['prompt_file']), name
            for reference in meta.get('references', []):
                assert reference['sha256'] == digest(REPO/reference['path']), name
            count = entry['frames']
            width, height = entry['width']//count, entry['height']
            assert converter.specs(REPO/entry['prompt_file'])[name] == (width,height,count)
            try:
                sheet, geometry = convert_sprite(source, entry, meta, palette)
            except ValueError as error:
                raise ValueError(f'{name}: {error}') from error
            converter.check(sheet,width,height,count,False,palette_colors)
            frames = split_sheet(sheet,count)
            assert all(frame.getbbox() for frame in frames), name+' empty converted pose'
            assert len({frame.tobytes() for frame in frames}) == count, name+' repeated frame'
            if name.startswith('hero_'):
                heroes[name] = frames
            pixel_hash = png(sheet, folder/'pixel'/(name+'.png'))
            contact_hash = png(contact_sheet(entry,frames), review_dir/(name+'_frames.png'))
            gif_paths, gif_hashes = [], {}
            if count > 1:
                clips = [(name,frames,[130]*count,1)]
                if name.startswith('hero_'):
                    timing = [130,90,90,100,120,130]
                    clips = [(name+suffix,frames[start:start+6],timing,3)
                             for start,suffix in [(0,'_chop'),(6,'_mine')]]
                elif name.startswith(('tree_', 'stone_node_')):
                    clips = [(name,frames,[140]*(count-1)+[530],2)]
                elif name.startswith('fx_'):
                    clips = [(name,frames,[80]*(count-1)+[370],5)]
                for clip, poses, timing, zoom in clips:
                    path = clip+'.gif'
                    gif_paths.append(path)
                    gif_hashes[path] = build_gif(review_dir/path, poses, timing, zoom, args.check)
            print(f'{name} · {width}×{height} × {count}', flush=True)
            results[name] = dict(size=list(sheet.size), frame_size=[width,height], frames=count,
                                 source_sha256=digest(source), provenance_sha256=digest(meta_path),
                                 pixel_sha256=pixel_hash, frame_board_sha256=contact_hash,
                                 gifs=gif_hashes, **geometry)
            cards[art_category(name)].append(panel_card(entry,gif_paths))
    if not args.asset:
        png(hero_comparison(heroes), review_dir/'hero_style.png')
        manifest = json.dumps(results, ensure_ascii=False, indent=2)+'\n'
        page = review_html(cards)
        for path, data in [(ROOT/'manifest.json',manifest), (review_dir/'index.html',page)]:
            if args.check:
                assert path.read_text() == data, path
            else:
                path.write_text(data)
        print(f'PASS {len(results)} sprites, {sum(len(a["gifs"]) for a in results.values())} animation GIFs')


if __name__ == '__main__':
    main()
