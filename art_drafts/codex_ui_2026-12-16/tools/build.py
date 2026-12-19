"""Rebuild or check all 25 UI sprites and the review compositions."""
import argparse
import hashlib
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import binary_fill_holes, label

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT.parent
REPO = ART.parent
sys.path.insert(0, str(ART))
import codex_convert as cv

PROMPTS = ART / 'codex_prompts_ui_2026-12-16.md'
PALETTE = ROOT / 'palette_ui.json'
HUD_PALETTE = ROOT / 'palette_ui_hud.json'
FONT = REPO / 'assets/fonts/cubic_11/Cubic_11.ttf'
BACKDROP = ART / 'town_hub_v8_2026-12-15/pixel/preview_max.png'
BATTLE = ART / 'town_hub_v8_2026-12-15/reference/battle.png'
NAMES = {
    'ui_panel': ('通用面板', (16, 16, 16, 16)),
    'ui_panel_gold': ('金邊面板', (16, 16, 16, 16)),
    'ui_button': ('普通', (6, 9, 6, 6)),
    'ui_button_down': ('按下', (6, 9, 6, 6)),
    'ui_button_focus': ('焦點框', (6, 9, 6, 6)),
    'ui_slot': ('物品格', (6, 6, 6, 6)),
    'ui_slot_gold': ('選取／進化', (6, 6, 6, 6)),
}
HUD = {
    'ui_bar': '血量與經驗條',
    'ui_bar_boss': '頭目血條',
    'ui_banner': '夜晚橫幅',
    'ui_clock': '日夜時鐘',
    'ui_minimap': '小地圖框',
    'ui_keycap': '按鍵',
}
ICONS = {
    'icon_heart': '血量',
    'icon_wagon': '戰車',
    'icon_orb': '養分',
    'icon_gem': '經驗',
    'icon_sun': '白天',
    'icon_moon': '夜晚',
    'icon_skull': '擊殺',
    'icon_reroll': '重抽',
    'icon_lock': '上鎖',
    'icon_pin': '畫面外方向',
    'icon_check': '完成',
    'icon_warn': '警告',
}
# Horizontal fill begins after the fixed ornaments and stops before the other cap.
# Top and bottom are the measured empty channel rows in the converted sprites.
BAR_TRACKS = {'ui_bar': (8, 6, 9), 'ui_bar_boss': (20, 6, 11)}
NEAREST = Image.Resampling.NEAREST
CREAM = '#f3dfbb'
MUTED = '#c3a483'


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def scaled(im, factor):
    return im.resize((im.width * factor, im.height * factor), NEAREST)


def stretch(im, size, insets):
    """Composite nine image patches; original corner pixels are copied at 1:1."""
    w, h = size
    left, top, right, bottom = insets
    assert w >= left + right and h >= top + bottom
    sx, sy = (0, left, im.width-right, im.width), (0, top, im.height-bottom, im.height)
    dx, dy = (0, left, w-right, w), (0, top, h-bottom, h)
    out = Image.new('RGBA', size)
    for j in range(3):
        for i in range(3):
            patch = im.crop((sx[i], sy[j], sx[i+1], sy[j+1]))
            dest = (dx[i+1]-dx[i], dy[j+1]-dy[j])
            out.paste(patch if patch.size == dest else patch.resize(dest, NEAREST), (dx[i], dy[j]))
    return out


def line(im, pos, text, px=18, fill=CREAM):
    ImageDraw.Draw(im).text(pos, text, font=ImageFont.truetype(str(FONT), px), fill=fill, anchor='lt')


def frame(im, images, name, pos, size, zoom=2):
    patch = stretch(images[name], size, NAMES[name][1])
    im.alpha_composite(scaled(patch, zoom), pos)


def stretch_bar(im, width, cap):
    """Keep both end caps at native size and stretch the center horizontally."""
    assert width > 2 * cap
    out = Image.new('RGBA', (width, im.height))
    out.paste(im.crop((0, 0, cap, im.height)), (0, 0))
    middle = im.crop((cap, 0, im.width-cap, im.height))
    out.paste(middle.resize((width-2*cap, im.height), NEAREST), (cap, 0))
    out.paste(im.crop((im.width-cap, 0, im.width, im.height)), (width-cap, 0))
    return out


def meter(im, images, name, pos, width, fraction, color):
    cap, top, bottom = BAR_TRACKS[name]
    bar = stretch_bar(images[name], width, cap)
    inner_width = round((width-2*cap) * fraction)
    if inner_width:
        ImageDraw.Draw(bar).rectangle(
            (cap, top, cap+inner_width-1, bottom-1), fill=color
        )
    im.alpha_composite(scaled(bar, 2), pos)


def sprite(im, images, name, pos, zoom=2):
    im.alpha_composite(scaled(images[name], zoom), pos)


def clock_face(im, images, pos, night):
    x, y = pos
    sprite(im, images, 'ui_clock', pos)
    sprite(im, images, 'icon_moon' if night else 'icon_sun', (x+13, y+19), 1)
    line(im, (x+50, y+20), '第 1 晚  62' if night else '第 1 天  104', 16)


def map_preview(im, images, pos):
    x, y = pos
    draw = ImageDraw.Draw(im)
    draw.rectangle((x+34, y+36, x+155, y+157), fill='#201b2a')
    draw.line([(x+29, y+133), (x+65, y+124), (x+96, y+98), (x+129, y+94), (x+160, y+66)], fill='#83674c', width=7)
    for dx, dy in [(43, 99), (99, 89), (146, 113), (127, 53)]:
        draw.rectangle((x+dx, y+dy, x+dx+4, y+dy+4), fill='#679773')
    draw.rectangle((x+90, y+96, x+98, y+104), fill='#e5b361')
    sprite(im, images, 'ui_minimap', pos)


def hud_review(images):
    sheet = Image.new('RGBA', (1056, 628), '#211b24')
    line(sheet, (30, 23), '戰鬥介面｜條、橫幅與外框', 32)
    line(sheet, (30, 68), '原生素材放大 2 倍。血條填色、圖示與文字由畫面疊加。', 18, MUTED)
    for i, name in enumerate(('ui_bar', 'ui_bar_boss')):
        y = 115+i*110
        im = images[name]
        line(sheet, (30, y), f'{HUD[name]}  ·  {im.width}×{im.height}', 20)
        sprite(sheet, images, name, (30, y+37))
        meter(sheet, images, name, (300, y+37), 205, .64, '#ae514c')
        line(sheet, (300, y+74), '兩端固定，中間拉寬', 16, MUTED)
    line(sheet, (30, 342), '夜晚橫幅  ·  192×32', 20)
    sprite(sheet, images, 'ui_banner', (30, 380))
    line(sheet, (165, 409), '第 1 晚', 24)
    line(sheet, (30, 490), '日夜時鐘  ·  96×24', 20)
    clock_face(sheet, images, (30, 531), False)
    clock_face(sheet, images, (245, 531), True)

    line(sheet, (793, 115), '小地圖框  ·  96×96', 20)
    map_preview(sheet, images, (797, 151))
    line(sheet, (793, 355), '框內地圖為疊放示意', 16, MUTED)
    line(sheet, (793, 402), '按鍵  ·  16×16', 20)
    for i, key in enumerate(('', '1', 'R')):
        x = 798+i*70
        sprite(sheet, images, 'ui_keycap', (x, 443), 3)
        if key:
            line(sheet, (x+16, 451), key, 24, '#211b24')
    return sheet


def icon_review(images):
    sheet = Image.new('RGBA', (1056, 422), '#211b24')
    line(sheet, (30, 24), '戰鬥圖示｜16×16', 32)
    line(sheet, (30, 68), '左側為 2 倍顯示，右側放大檢查輪廓。', 18, MUTED)
    for i, (name, caption) in enumerate(ICONS.items()):
        x, y = 30+(i%6)*168, 111+(i//6)*145
        draw = ImageDraw.Draw(sheet)
        draw.rectangle((x, y, x+151, y+128), fill='#2b2330')
        sprite(sheet, images, name, (x+14, y+30))
        sprite(sheet, images, name, (x+69, y+15), 4)
        line(sheet, (x+14, y+95), caption, 18)
    return sheet


def battle_review(images):
    with Image.open(BATTLE) as capture:
        scene = capture.crop((0, 464, 2560, 1288)).resize((1280, 412), NEAREST).convert('RGBA')
    scene.alpha_composite(Image.new('RGBA', scene.size, (21, 13, 28, 92)))
    frame(scene, images, 'ui_panel', (19, 18), (158, 73))
    for name, y, fraction, color in (
        ('icon_heart', 41, .74, '#bd535a'),
        ('icon_wagon', 72, .86, '#d69b5a'),
        ('icon_gem', 103, .48, '#6b9fca'),
    ):
        sprite(scene, images, name, (39, y), 1)
        meter(scene, images, 'ui_bar', (69, y-3), 122, fraction, color)
    sprite(scene, images, 'icon_orb', (39, 129), 1)
    line(scene, (67, 129), '身上 12    車上 24', 18, MUTED)

    clock_face(scene, images, (543, 16), True)
    meter(scene, images, 'ui_bar_boss', (454, 75), 186, .61, '#a74750')
    sprite(scene, images, 'ui_banner', (448, 135))
    line(scene, (585, 164), '第 1 晚', 25)
    map_preview(scene, images, (1068, 198))
    sprite(scene, images, 'ui_keycap', (21, 334))
    line(scene, (31, 341), 'R', 18, '#211b24')
    sprite(scene, images, 'icon_reroll', (62, 343), 1)
    line(scene, (89, 340), '重抽', 20)
    line(scene, (20, 388), '戰鬥介面示意', 18)
    return scene


def review_images(images):
    atlas = Image.new('RGBA', (1056, 823), '#211b24')
    line(atlas, (30, 26), '暗潮紀元｜面板、按鈕與物品格', 32)
    line(atlas, (30, 68), '原生素材放大 2 倍，拉寬範例維持四角尺寸。', 18, MUTED)
    for i, name in enumerate(('ui_panel', 'ui_panel_gold')):
        x = 30 + i*522
        line(atlas, (x, 120), NAMES[name][0]+' · 48×48', 20)
        atlas.alpha_composite(scaled(images[name], 2), (x, 160))
        frame(atlas, images, name, (x+116, 160), (180, 66))
        line(atlas, (x+162, 208), ('戰鬥狀態', '寶箱獎勵')[i], 24)
    line(atlas, (30, 337), '按鈕三態 · 48×24', 23)
    for i, name in enumerate(('ui_button', 'ui_button_down', 'ui_button_focus')):
        x = 30 + i*342
        line(atlas, (x, 379), NAMES[name][0], 20)
        atlas.alpha_composite(scaled(images[name], 2), (x, 417))
        if name == 'ui_button_focus':
            frame(atlas, images, 'ui_button', (x, 489), (149, 33))
        frame(atlas, images, name, (x, 489), (149, 33))
        line(atlas, (x+100, 517), '進入王城', 24)
    line(atlas, (30, 609), '物品格 · 24×24', 23)
    for i, name in enumerate(('ui_slot', 'ui_slot_gold')):
        x = 30 + i*262
        line(atlas, (x, 655), NAMES[name][0], 18)
        atlas.alpha_composite(scaled(images[name], 2), (x, 699))
        frame(atlas, images, name, (x+65, 699), (46, 41))
    line(atlas, (578, 669), '焦點框是獨立透明圖層。', 18, MUTED)
    line(atlas, (578, 703), '字只出現在預覽，由遊戲字型排版。', 18, MUTED)

    scene = Image.open(BACKDROP).convert('RGBA')
    scene.alpha_composite(Image.new('RGBA', scene.size, (18, 13, 26, 146)))
    frame(scene, images, 'ui_panel_gold', (324, 132), (316, 267))
    line(scene, (384, 191), '出征準備', 42)
    line(scene, (389, 253), '選擇裝備後，準備離開王城。', 22, MUTED)
    for i, name in enumerate(('ui_slot', 'ui_slot', 'ui_slot_gold', 'ui_slot')):
        frame(scene, images, name, (388+i*83, 313), (32, 32))
    frame(scene, images, 'ui_panel', (386, 402), (254, 51))
    line(scene, (431, 446), '黃昏前返回戰車。', 23)
    for name in ('ui_button', 'ui_button_focus'):
        frame(scene, images, name, (388, 536), (147, 35))
    frame(scene, images, 'ui_button_down', (710, 536), (92, 35))
    line(scene, (477, 563), '準備出征', 26)
    line(scene, (750, 563), '返回', 26)
    line(scene, (36, 749), '場景示意 · 未接入遊戲', 22)
    return {
        'components.png': atlas,
        'in_scene.png': scene,
        'hud.png': hud_review(images),
        'icons.png': icon_review(images),
        'in_battle.png': battle_review(images),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    check = parser.parse_args().check
    images, masks, entries = {}, {}, {}
    palettes = {path: (cv.palette_img(path), set(cv.palette_cols(path)))
                for path in (PALETTE, HUD_PALETTE)}
    specs = cv.specs(PROMPTS)
    for folder in ('pixel', 'review'):
        if not check:
            (ROOT/folder).mkdir(exist_ok=True)

    def save(im, path):
        if check:
            actual = Image.open(path).convert('RGBA')
            assert actual.size == im.size and actual.tobytes() == im.tobytes(), path
        else:
            im.save(path)
        return sha(path)

    names = [*NAMES, *HUD, *ICONS]
    assert {p.stem for p in (ROOT/'source').glob('*.png')} == set(names) == specs.keys()
    for name in names:
        src = ROOT/'source'/(name+'.png')
        meta_path = ROOT/'provenance'/(name+'.json')
        meta = json.loads(meta_path.read_text())
        w, h, n = specs[name]
        palette = PALETTE if name in NAMES else HUD_PALETTE
        pal, colors = palettes[palette]
        assert n == 1 and meta['target_size'] == [w, h], name
        assert meta['prompt_document_sha256'] == sha(PROMPTS) and meta['prompt'].strip(), name
        assert meta['source_sha256'] == sha(src), name
        for ref in meta['refs']:
            assert ref['sha256'] == sha(ROOT/ref['path']), name
        im = cv.convert(src, w, h, n, False, pal)
        cv.check(im, w, h, n, False, colors)
        a = np.asarray(im)
        mask = a[:,:,3] == 255
        assert int(mask.sum()) >= 12, name + ': empty or tiny'
        center = a[h//2-2:h//2+2, w//2-4:w//2+4]
        hole = binary_fill_holes(mask) & ~mask
        if name == 'ui_button_focus':
            assert label(mask, structure=np.ones((3,3)))[1] == 1, name
            assert not center[:,:,3].any() and int(hole.sum()) > 500, 'Focus outline not closed/clear'
        elif name in NAMES:
            assert not hole.any() and (center == [26,20,32,255]).all(), 'Panel center changed: '+name
        elif name == 'ui_minimap':
            assert not center[:,:,3].any() and int(hole.sum()) >= 2000, 'Map opening not clear'
        elif name in ICONS:
            assert not mask.all(), name + ': icon has a filled background'
        images[name], masks[name] = im, mask
        image_hash = save(im, ROOT/'pixel'/(name+'.png'))
        entry = dict(size=[w,h], bounds=list(im.getbbox()), palette=palette.name, source_sha256=sha(src),
                     provenance_sha256=sha(meta_path), pixel_sha256=image_hash)
        if name in NAMES:
            # Check that corners remain pinned when the destination grows.
            insets = NAMES[name][1]
            ww, hh = w+121, h+41
            stretch_test = stretch(im, (ww, hh), insets)
            left, top, right, bottom = insets
            assert stretch_test.crop((0,0,left,top)).tobytes() == im.crop((0,0,left,top)).tobytes()
            assert stretch_test.crop((ww-right,hh-bottom,ww,hh)).tobytes() == im.crop((w-right,h-bottom,w,h)).tobytes()
            entry['insets'] = list(insets)
        if name in BAR_TRACKS:
            cap, top, bottom = BAR_TRACKS[name]
            track = a[top:bottom, cap:w-cap]
            assert track[:,:,3].all() and track[:,:,:3].max() < 65, 'Bar fill covers frame: '+name
            wider = stretch_bar(im, w+73, cap)
            assert wider.crop((0,0,cap,h)).tobytes() == im.crop((0,0,cap,h)).tobytes()
            assert wider.crop((w+73-cap,0,w+73,h)).tobytes() == im.crop((w-cap,0,w,h)).tobytes()
            entry['fixed_end_width'] = cap
            entry['fill_rect'] = [cap, top, w-cap, bottom]
        entries[name] = entry
    for a,b in [('ui_panel','ui_panel_gold'),('ui_button','ui_button_down'),('ui_slot','ui_slot_gold')]:
        assert np.array_equal(masks[a], masks[b]), 'State silhouette changes: '+a
    assert images['ui_button_focus'].getbbox() == images['ui_button'].getbbox()
    assert not (masks['ui_button_focus'] & ~masks['ui_button']).any(), 'Focus sticks out'

    previews = {name:save(im, ROOT/'review'/name) for name,im in review_images(images).items()}
    manifest = dict(scope='UI sections 1–3', converter_sha256=sha(ART/'codex_convert.py'),
                    prompt_document_sha256=sha(PROMPTS), palette_sha256=sha(PALETTE),
                    hud_palette_sha256=sha(HUD_PALETTE),
                    backdrop_sha256=sha(BACKDROP), battle_capture_sha256=sha(BATTLE),
                    font_sha256=sha(FONT), assets=entries, previews=previews)
    data = json.dumps(manifest, indent=2, ensure_ascii=False)+'\n'
    path = ROOT/'manifest.json'
    if check:
        assert path.read_text() == data, 'Manifest mismatch'
    else:
        path.write_text(data)
    print(f'PASS: {len(images)} UI sprites, source hashes, palette, cutouts, state geometry, fixed corners/caps and {len(previews)} review PNGs')


if __name__ == '__main__':
    main()
