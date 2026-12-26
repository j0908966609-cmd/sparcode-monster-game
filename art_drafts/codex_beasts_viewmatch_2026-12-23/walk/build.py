"""Repack generated 4x2 poses, preserve one scale and align the deck across frames.

python3 art_drafts/codex_beasts_viewmatch_2026-12-23/walk/build.py [--check]
No poses are synthesized. Originals stay immutable in raw/.
"""
from pathlib import Path
import hashlib
import html
import importlib.util
import json
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('converter', HERE.parent.parent / 'codex_convert.py')
cv = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cv)
CHECK = '--check' in sys.argv
# Reference rectangles around the wooden platform in frame 1, measured on 512x384 cells.
PLAN = [
    ('beast_mammoth','石甲猛獁',(134,104,295,179)),
    ('beast_shellback','島背巨龜',(137,89,310,165)),
    ('beast_hornox','樹角巨靈',(105,105,278,182)),
    ('beast_mossbear','蕈背巨蟾',(130,50,312,134)),
    ('beast_stridelizard','高腳骨行獸',(131,50,321,132)),
    ('beast_ashboar','熔殼巨甲蟲',(115,69,300,152)),
]
PALETTE = cv.palette_img()
COLORS = set(cv.palette_cols())
SIZE = (256, 192)
sha = lambda p: hashlib.sha256(Path(p).read_bytes()).hexdigest()


def keep(path, im):
    if CHECK:
        old = Image.open(path).convert(im.mode)
        assert old.size == im.size and old.tobytes() == im.tobytes(), f'Not reproducible: {path}'
    else:
        path.parent.mkdir(exist_ok=True, parents=True)
        im.save(path)


def offset(template, image, rect, radius):
    # Register both rail posts and planks, excluding the moving legs and head.
    x,y,u,v = rect
    ref=template[y:v:2,x:u:2].astype(float)
    costs=[(np.abs(ref-image[y+j:v+j:2,x+i:u+i:2]).mean(),i,j)
           for i in range(-radius,radius+1) for j in range(-radius,radius+1)]
    cost,dx,dy=min(costs)
    assert max(abs(dx), abs(dy)) < radius, (dx,dy)
    return dx,dy

items, overview_frames = [], []
all_hashes = set()
combined = [Image.new('RGB', (768,384), '#242831') for _ in range(8)]
for name,label,rect in PLAN:
    rawpath = HERE / 'raw' / f'{name}.png'
    raw = Image.open(rawpath).convert('RGB')
    frames, anchors, extents = [], [], []
    for i in range(8):
        c, row = i % 4, i // 4
        frame = raw.crop((round(c * raw.width / 4), round(row * raw.height / 2),
                          round((c + 1) * raw.width / 4), round((row + 1) * raw.height / 2)))
        # The generator may round total width by a pixel or two. Pad cells,
        # never stretch or discard edge pixels to force equal columns.
        padded = Image.new('RGB', ((raw.width + 3)//4, (raw.height + 1)//2), '#ff00ff')
        padded.paste(frame, (0, 0))
        frame = padded
        rgb = np.asarray(frame).astype(int)
        mask = ~cv.magenta(rgb)
        ys, xs = np.where(mask)
        assert len(xs) > 1000, 'Empty frame'
        assert raw.size == (2048,768)
        assert not mask[[0,-1]].any() and not mask[:,[0,-1]].any(), (name,i,'edge')
        if not i:
            first = rgb
        dx,dy = offset(first,rgb,rect,12)
        x,y,u,v = rect
        ax, ay, width = (x+u)//2+dx, v+dy, u-x
        anchors.append((ax, ay, width))
        extents.append((ax - xs.min(), xs.max() + 1 - ax, ay - ys.min(), ys.max() + 1 - ay))
        frames.append((frame, mask))
    # One affine scale for all eight frames. Deck positions, not varying leg bounds,
    # anchor the sprites. No per-frame fitting or body/leg warping.
    left, right, top, bottom = np.max(extents, axis=0)
    scale = min(248 / (left + right), 184 / (top + bottom))
    target_x, target_y = round(4 + left * scale), round(4 + top * scale)
    pixel_frames = []
    annotation = raw.copy()
    draw = ImageDraw.Draw(annotation)
    for i, ((frame, mask), (ax, ay, width)) in enumerate(zip(frames, anchors)):
        rgb = np.asarray(frame).astype(float)
        tw, th = round(frame.width * scale), round(frame.height * scale)
        premul = Image.fromarray((rgb * mask[:, :, None]).astype(np.uint8)).resize((tw, th), Image.Resampling.BOX)
        coverage = np.asarray(Image.fromarray((mask * 255).astype(np.uint8)).resize((tw, th), Image.Resampling.BOX)) / 255.
        colors = np.asarray(premul).astype(float) / np.maximum(coverage[:, :, None], 1e-6)
        rgba = np.dstack([np.clip(colors, 0, 255).astype(np.uint8), ((coverage > .5) * 255).astype(np.uint8)])
        reduced = Image.fromarray(rgba)
        out = Image.new('RGBA', SIZE)
        px, py = target_x - round(ax * scale), target_y - round(ay * scale)
        out.paste(reduced, (px, py))
        assert np.count_nonzero(np.asarray(out)[:, :, 3]) == np.count_nonzero(rgba[:, :, 3]), 'Clipped artwork'
        arr = np.asarray(out).copy()
        arr[:, :, :3] = np.asarray(out.convert('RGB').quantize(palette=PALETTE, dither=Image.Dither.NONE).convert('RGB'))
        arr[arr[:, :, 3] == 0] = 0
        out = Image.fromarray(arr)
        cv.check(out, 256, 192, 1, False, COLORS)
        pixel_frames.append(out)
        ox, oy = (i % 4) * frame.width, (i // 4) * frame.height
        draw.line((ox + ax - width / 2, oy + ay, ox + ax + width / 2, oy + ay), fill='#00ffff', width=2)
        draw.text((ox + 5, oy + 5), f'{i+1}: deck y={ay}', fill='#ffffff')
    # Register again after quantization at output resolution.
    box=(target_x-round(width*scale/2),target_y-round((v-y)*scale),
         target_x+round(width*scale/2), target_y)
    first=np.asarray(pixel_frames[0])
    measured=[]
    for i,frame in enumerate(pixel_frames):
        dx,dy=offset(first,np.asarray(frame),box,6)
        measured.append(target_y+dy)
        if dx or dy:
            shifted=Image.new('RGBA', SIZE)
            shifted.paste(frame,(-dx,-dy))
            assert np.count_nonzero(np.asarray(shifted)[:,:,3])==np.count_nonzero(np.asarray(frame)[:,:,3])
            pixel_frames[i]=shifted
    final_y=target_y
    shifts=[offset(first,np.asarray(f),box,6) for f in pixel_frames]
    assert all(s==(0,0) for s in shifts), (name,shifts)
    final_measured=[final_y+dy for _,dy in shifts]
    source = Image.new('RGB', (frames[0][0].width * 8, frames[0][0].height))
    sheet = Image.new('RGBA', (2048, 192))
    contact = Image.new('RGB', (1024, 384), '#242831')
    for i, (frame, _) in enumerate(frames):
        source.paste(frame, (i * frame.width, 0))
        sheet.paste(pixel_frames[i], (256 * i, 0))
        contact.paste(pixel_frames[i], ((i % 4) * 256, (i // 4) * 192), pixel_frames[i])
    hashes = [hashlib.sha256(f.tobytes()).hexdigest() for f in pixel_frames]
    assert len(set(hashes)) == 8, 'Repeated animation poses'
    all_hashes.update(hashes)
    alpha_bbox = [f.getbbox() for f in pixel_frames]
    differences = [int(np.any(np.asarray(pixel_frames[i]) != np.asarray(pixel_frames[(i + 1) % 8]), axis=2).sum()) for i in range(8)]
    assert min(differences) > 100, 'Insufficient frame change'
    keep(HERE / 'source' / f'{name}.png', source)
    keep(HERE / 'pixel' / f'{name}.png', sheet)
    keep(HERE / 'preview' / f'{name}_sheet.png', contact)
    keep(HERE / 'review' / f'{name}_anchors.png', annotation)
    gif_frames = []
    for f in pixel_frames:
        canvas = Image.new('RGB', SIZE, '#242831')
        canvas.paste(f, (0, 0), f)
        gif_frames.append(canvas)
    if not CHECK:
        gif_frames[0].save(HERE / 'preview' / f'{name}.gif', save_all=True,
                           append_images=gif_frames[1:], duration=160, loop=0, disposal=2)
    gif = Image.open(HERE / 'preview' / f'{name}.gif')
    assert gif.n_frames == 8 and gif.size == SIZE and gif.info['loop'] == 0
    for i, expected in enumerate(gif_frames):
        combined[i].paste(expected, (len(items)%3*256,len(items)//3*192))
        gif.seek(i)
        assert gif.info['duration'] == 160
        assert np.array_equal(np.asarray(gif.convert('RGB')), np.asarray(expected)), f'GIF frame {i} differs from PNG: {name}'
    # Nearest-neighbor integer preview is verified byte-for-byte.
    zoom = pixel_frames[0].resize((512, 384), Image.Resampling.NEAREST)
    z = np.asarray(zoom)
    assert np.array_equal(z, np.repeat(np.repeat(np.asarray(pixel_frames[0]), 2, 0), 2, 1))
    keep(HERE / 'preview' / f'{name}_2x.png', zoom)
    overview_frames.append((label, pixel_frames[0]))
    items.append(dict(name=name, label=label, size=list(sheet.size), frames=8,
                      raw_size=list(raw.size), raw_sha256=sha(rawpath), source_sha256=sha(HERE/'source'/f'{name}.png'),
                      pixel_sha256=sha(HERE/'pixel'/f'{name}.png'), scale=scale,
                      deck_anchor=[target_x, final_y], raw_deck_anchors=anchors,
                      frame_deck_y=final_measured, pre_alignment_deck_y=measured,
                      alpha_bbox=alpha_bbox, changed_pixels=differences,
                      palette_colors=len({tuple(c) for c in np.asarray(sheet).reshape(-1,4) if c[3]}),
                      visual_acceptance='pending', game_integration='not_started'))

assert len({sha(HERE/'pixel'/f'{name}.png') for name,_,_ in PLAN})==6
assert len(all_hashes)==48
combined_path=HERE/'preview/all.gif'
if not CHECK:
    combined[0].save(combined_path,save_all=True,append_images=combined[1:],duration=160,loop=0,disposal=2)
with Image.open(combined_path) as gallery:
    assert gallery.n_frames==8 and gallery.info['loop']==0
    for i,expected in enumerate(combined):
        gallery.seek(i)
        assert gallery.info['duration']==160 and gallery.convert('RGB').tobytes()==expected.tobytes()
overview = Image.new('RGB', (1024, 654), '#242831')
d = ImageDraw.Draw(overview)
for i, (label, frame) in enumerate(overview_frames):
    x, y = (i % 3) * 340, (i // 3) * 327
    name = PLAN[i][0].replace('beast_', '')
    d.text((x+12, y+12), name, fill='#e9d9b5')
    # 1x image in the overview; 2x exports remain available separately.
    overview.paste(frame, (x+42, y+76), frame)
keep(HERE / 'preview/overview.png', overview)
report = dict(status='automated_checks_passed', visual_acceptance='pending', game_integration='not_started',
              count=6, total_frames=48, palette='project shared palette, no dithering', items=items)
serialized = json.dumps(report, ensure_ascii=False, indent=2)+'\n'
if CHECK:
    assert (HERE/'review/checks.json').read_text() == serialized, 'Report changed'
else:
    (HERE/'review/checks.json').write_text(serialized)
    cards=[]
    for item in items:
        name=item['name']
        cards.append(f'<section><h2>{html.escape(item["label"])}</h2><img class="anim" src="{name}.gif" alt="8格走路動畫"><p>8 格，每格 256×192，循環 1.28 秒。平台對齊 y={item["deck_anchor"][1]}。</p><details><summary>逐格圖</summary><img class="sheet" src="{name}_sheet.png" alt="8格逐格圖"></details><p><a href="../pixel/{name}.png">單排像素圖</a> · <a href="../review/{name}_anchors.png">原圖錨點標記</a></p></section>')
    (HERE/'preview/index.html').write_text('''<!doctype html><html lang="zh-Hant"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>新版奇幻巨獸驗收</title><style>body{background:#191d24;color:#e9e5dc;font:16px/1.6 system-ui;margin:auto;padding:24px;max-width:1200px}h1{font-size:26px}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(280px,1fr));gap:24px}section{background:#242831;padding:18px;min-width:0}h2{font-size:20px}img{image-rendering:pixelated}.anim{width:256px;height:192px;max-width:100%;object-fit:contain}.sheet{max-width:100%;height:auto}a{color:#eac184}p{overflow-wrap:anywhere}</style><h1>沿道路向右行走的奇幻巨獸 · 六隻候選</h1><p>只製作美術，遊戲尚未接入。尺寸、48 格唯一性、透明度、共用色盤、平台錨點與可重現轉換檢查通過，不代表動作與造型已獲兩位成員驗收。</p><main>'''+''.join(cards)+'</main></html>')
print(f'PASS: {len(items)} beasts / 48 unique frames, 2048x192, binary alpha, shared palette, reproducible pixels. Visual acceptance pending.')
