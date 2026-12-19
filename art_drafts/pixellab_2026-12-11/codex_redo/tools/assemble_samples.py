"""把 samples/raw/ 的單張和動畫格組成和舊清單同尺寸的圖，並做全覽圖。
在 repo 根目錄執行：python3 art_drafts/pixellab_2026-12-11/codex_redo/tools/assemble_samples.py
"""
from pathlib import Path
from PIL import Image, ImageDraw

D = Path(__file__).resolve().parents[1] / 'samples'
RAW = D / 'raw'


def strip(frames, name):
    ims = [Image.open(RAW / f).convert('RGBA') for f in frames]
    w, h = ims[0].size
    out = Image.new('RGBA', (w * len(ims), h), (0, 0, 0, 0))
    for i, im in enumerate(ims):
        out.paste(im, (i * w, 0))
    out.save(D / name)
    ims[0].save(D / name.replace('.png', '.gif'), save_all=True, append_images=ims[1:], duration=160,
                loop=0, disposal=2)  # 預覽用
    return out


def main():
    for n in ('ruin_chapel', 'house_small', 'tree_round', 'bush_berry', 'icon_knife', 'icon_axe',
              'tower_arrow', 'tower_cannon'):
        Image.open(RAW / f'{n}.png').convert('RGBA').save(D / f'{n}.png')
    for n in ('ground_plains', 'ground_swamp'):
        sheet = Image.open(RAW / f'{n}_sheet.png').convert('RGBA')
        sheet.save(D / f'{n}_sheet.png')
        sheet.crop((0, 0, 32, 32)).save(D / f'{n}.png')
    # 英雄 6 格：站著、走路 4 格、倒地
    for n in ('hero_hunter', 'hero_warlock'):
        strip([f'{n}_f0.png'] + [f'{n}_walk{i}.png' for i in range(1, 5)] + [f'{n}_down.png'], f'{n}.png')
    # 怪、頭目 4 格移動
    for n in ('enemy_crawler', 'enemy_armored', 'boss_hornking'):
        strip([f'{n}_walk{i}.png' for i in range(1, 5)], f'{n}.png')
    overview()


def overview():
    rows = [
        ('建築', ['ruin_chapel', 'house_small']),
        ('植物', ['tree_round', 'bush_berry']),
        ('武器圖示／塔', ['icon_knife', 'icon_axe', 'tower_arrow', 'tower_cannon']),
        ('地面（4 格與 3×3 拼接測試）', ['ground_plains_sheet', 'ground_swamp_sheet', 'TILE:ground_plains', 'TILE:ground_swamp']),
        ('英雄（站、走 4、倒地）', ['hero_hunter', 'hero_warlock']),
        ('怪（移動 4 格）', ['enemy_crawler', 'enemy_armored']),
        ('頭目（移動 4 格）', ['boss_hornking']),
    ]
    S, PAD, LABEL = 3, 16, 28
    tiles = []
    for label, names in rows:
        ims = []
        for n in names:
            if n.startswith('TILE:'):
                t = Image.open(D / f'{n[5:]}.png')
                im = Image.new('RGBA', (96, 96))
                for x in range(3):
                    for y in range(3):
                        im.paste(t, (x * 32, y * 32))
            else:
                im = Image.open(D / f'{n}.png').convert('RGBA')
            ims.append(im.resize((im.width * S, im.height * S), Image.NEAREST))
        tiles.append((label, ims))
    W = max(sum(i.width + PAD for i in ims) + PAD for _, ims in tiles)
    H = sum(max(i.height for i in ims) + LABEL + PAD for _, ims in tiles) + PAD
    sheet = Image.new('RGBA', (W, H), (52, 54, 62, 255))
    dr = ImageDraw.Draw(sheet)
    try:
        from PIL import ImageFont
        font = ImageFont.truetype('/System/Library/Fonts/STHeiti Medium.ttc', 20)
    except Exception:
        font = None
    y = PAD
    for label, ims in tiles:
        dr.text((PAD, y), label, fill=(230, 230, 230), font=font)
        y += LABEL
        x = PAD
        for im in ims:
            # 棋盤格底，看得出透明
            for cy in range(0, im.height, 12):
                for cx in range(0, im.width, 12):
                    c = (78, 80, 90, 255) if (cx // 12 + cy // 12) % 2 else (66, 68, 77, 255)
                    dr.rectangle([x + cx, y + cy, x + min(cx + 11, im.width - 1), y + min(cy + 11, im.height - 1)], fill=c)
            sheet.alpha_composite(im, (x, y))
            x += im.width + PAD
        y += max(i.height for i in ims) + PAD
    sheet.save(D / 'overview.png')


if __name__ == '__main__':
    main()
