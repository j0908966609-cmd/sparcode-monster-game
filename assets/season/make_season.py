"""野外的四季 (view/season.gd 用): 夏天就是原圖, 這裡算春、秋、冬的樹、草叢、草地、路和水邊。要 Pillow、numpy、scipy
秋天每種樹自己的顏色 (松樹常綠); 冬天草木枯黃, 雪只在朝上的地方, 一片一片、邊緣乾淨。
樹和草叢疊成一張 leaves_<季>.png, 由上到下照 LEAVES 的順序 (和 view/season.gd 的 LEAVES 一樣)。
用法: python make_season.py
"""
import os, re
import numpy as np
from PIL import Image
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
ROOT = HERE + '../'
LEAVES = re.findall(r'"(\w+)"', re.search(r'const LEAVES := \[(.*?)\]', open(ROOT + '../view/season.gd', encoding='utf8').read(), re.S)[1])
SNOW = np.array([(150, 158, 170), (188, 194, 201), (212, 215, 217), (228, 228, 225)])
RAMP = {  # 由暗到亮
    'red': [(46, 24, 30), (98, 36, 32), (146, 54, 36), (184, 82, 44), (212, 124, 62)],
    'orange': [(52, 28, 28), (112, 52, 30), (162, 84, 36), (198, 118, 46), (220, 158, 74)],
    'yellow': [(50, 36, 28), (112, 78, 34), (160, 118, 42), (194, 152, 56), (220, 186, 88)],
    'dry': [(44, 36, 30), (86, 70, 42), (124, 102, 58), (156, 130, 76), (184, 160, 104)],
}
TREE = {'v2_tree_tall': 'yellow', 'v2_tree_s': 'orange', 'v2_tree_m': 'red', 'v2_tree_l': 'orange', 'v2_tree_round': 'red', 'v2_bush_round': 'orange', 'v2_bush_big': 'red', 'v2_bush_leafy': 'orange', 'v2_bush_wide': 'yellow', 'v2_bush_berry': 'orange'}


def small(path):  # 一格像素存一點
    im = Image.open(path).convert('RGBA')
    return np.asarray(im.resize(((im.width + 1) // 2, (im.height + 1) // 2), Image.NEAREST)).astype(float)


def big(a, size=None):
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGBA')
    im = im.resize((im.width * 2, im.height * 2), Image.NEAREST)
    return im.crop((0, 0, *size)) if size else im


def light(a):
    return a[..., 0] * 0.3 + a[..., 1] * 0.59 + a[..., 2] * 0.11


def ramp(lum, name, lo=18, hi=165):
    steps = np.array(RAMP[name], float)
    return steps[np.clip(((lum - lo) / (hi - lo) * len(steps)).astype(int), 0, len(steps) - 1)]


def tidy(on, least, wrap=False):
    for want in (True, False):
        label, _ = nd.label(on == want)
        size = np.bincount(label.ravel())
        on = np.where((on == want) & (size[label] < least), not want, on)
    return on


def wave(shape, wide, seed):  # 平滑的起伏 0～1, 四邊接得起來
    f = nd.gaussian_filter(np.random.default_rng(seed).random(shape), wide, mode='wrap')
    return (f - f.min()) / (f.max() - f.min())


def leafy(a):
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    return (a[..., 3] > 0) & (g > r * 0.86) & (g > b * 1.12)


def plant(name, a, season):
    a = a.copy()
    solid = a[..., 3] > 0
    lum = light(a)
    tree = name.startswith('v2_tree')
    name = name.replace('g_', 'v2_', 1)
    green = leafy(a)
    if tree:  # 樹冠: 綠葉附近的亮面 (金色) 和暗處也算, 樹幹不算
        rows = np.arange(a.shape[0])[:, None]
        crown = nd.uniform_filter(green.astype(float), 7) > 0.28
        r, g, b = a[..., 0], a[..., 1], a[..., 2]
        gold = solid & (g > r * 0.72) & (g < r * 0.9) & (lum > 95) & (rows < a.shape[0] * 0.66)
        dark = solid & (lum < 46) & crown & (rows < a.shape[0] * 0.66)
        leaf = green | (gold & crown) | dark
    else:
        leaf = green
    pine = 'pine' in name
    if season == 0:  # 春天: 嫩綠
        a[leaf, :3] = np.stack([lum * 0.98, lum * 1.20, lum * 0.56], -1)[leaf] * 0.62 + a[leaf, :3] * 0.38
    elif season == 2 and not pine:
        tone = TREE.get(name, 'dry')
        a[leaf, :3] = ramp(lum, tone)[leaf] * 0.88 + a[leaf, :3] * 0.12
    elif season == 3:
        if not tree and 'rock' not in name:  # 花謝了
            leaf = solid
        if not pine:
            a[leaf, :3] = ramp(lum, 'dry')[leaf] * 0.72 * 0.8 + a[leaf, :3] * 0.24
        head = solid & ~np.roll(solid, 1, 0)
        head[0] = solid[0]
        if tree:
            up = nd.gaussian_filter(lum, 0.8) - nd.gaussian_filter(np.roll(lum, -4, 0), 1.6)
            if pine:
                cap = leaf & (up > 5) & (lum > 62)
            else:  # 樹冠的頂上整片, 越往下越少, 下半部沒有
                tall = np.nonzero(leaf.any(1))[0]
                down = (np.arange(a.shape[0])[:, None] - tall[0]) / (a.shape[0] * 0.66)
                soft = nd.gaussian_filter(lum, 1.0)
                leaf = leaf | (solid & (down < 0.42) & (lum > 60))
                cap = leaf & (soft > 62 + 130 * np.clip(down - 0.12, 0, 1)) & ((down < 0.3) | (up > 10)) & (down < 0.62)
        else:
            cap = np.zeros_like(solid)
        rim = head & leaf
        cap = tidy((cap | rim | (np.roll(rim, 1, 0) & leaf)) & leaf, 3)
        shade = cap & ~np.roll(cap, -1, 0)
        a[cap, :3] = SNOW[2]
        a[cap & np.roll(cap, 1, 0) & (lum > 120), :3] = SNOW[3]
        a[cap & head, :3] = SNOW[3]
        a[shade & ~head, :3] = SNOW[1]
    return a


def ground(a, season):
    a = a.copy()
    lum = light(a)
    leaf = leafy(a)
    if season == 0:
        a[leaf, :3] = np.stack([lum * 0.92, lum * 1.16, lum * 0.58], -1)[leaf] * 0.6 + a[leaf, :3] * 0.4
    elif season == 2:  # 草黃了, 一片一片落葉
        a[leaf, :3] = np.stack([lum * 1.24, lum * 0.98, lum * 0.50], -1)[leaf] * 0.72 + a[leaf, :3] * 0.28
        rng = np.random.default_rng(5)
        thick = wave(a.shape[:2], 9, 6)
        for y, x in zip(*np.nonzero(rng.random(a.shape[:2]) < 0.05 * np.clip(thick - 0.42, 0, 1) ** 1.2 * 2)):
            a[y, [x, (x + 1) % a.shape[1]], :3] = RAMP[('red', 'orange', 'yellow')[rng.integers(3)]][rng.integers(2, 4)]
    elif season == 3:  # 雪蓋著, 露出幾片枯草
        a[leaf, :3] = np.stack([lum * 1.12, lum * 1.02, lum * 0.76], -1)[leaf]
        deep = wave(a.shape[:2], 8, 3)
        rough = nd.gaussian_filter(np.abs(lum - nd.gaussian_filter(lum, 3, mode='wrap')), 2.2, mode='wrap')
        cover = tidy(deep * 60 - rough * 2.6 > -7, 40)
        a[cover, :3] = (178, 185, 193)  # 太陽照下來會再亮很多, 先畫暗一點
        a[cover & (wave(a.shape[:2], 7, 8) < 0.45), :3] = (170, 178, 188)
        a[cover & ~np.roll(cover, -1, 0), :3] = SNOW[0]
    return a


def swamp(a, season):  # 黑潮沼澤: 青綠的苔地跟著換季, 水窪冬天結冰
    a = a.copy()
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    lum = light(a)
    pool = tidy(nd.uniform_filter((b > g * 1.02).astype(float), 5, mode='wrap') > 0.55, 60)
    moss = (g > r * 1.12) & ~pool
    if season == 0:
        a[moss, :3] = np.stack([lum * 0.86, lum * 1.2, lum * 0.66], -1)[moss] * 0.55 + a[moss, :3] * 0.45
    elif season == 2:
        a[moss, :3] = np.stack([lum * 1.3, lum * 0.95, lum * 0.52], -1)[moss] * 0.62 + a[moss, :3] * 0.38
    elif season == 3:
        a[:, :, :3] = a[:, :, :3] * 0.5 + lum[..., None] * np.array([0.56, 0.52, 0.46])
        deep = wave(a.shape[:2], 16, 11)
        rough = nd.gaussian_filter((~moss & ~pool).astype(float), 5, mode='wrap')
        cover = tidy((deep * 0.5 - rough > 0.06) & ~pool, 160)
        a[cover, :3] = (178, 185, 193)
        a[cover & (wave(a.shape[:2], 14, 12) < 0.45), :3] = (170, 178, 188)
        a[cover & ~np.roll(cover, -1, 0), :3] = SNOW[0]
        a[pool, :3] = np.array([112, 134, 150]) + (lum[pool][:, None] - 50) * 0.35
        a[pool & np.roll(~pool, 2, 0), :3] = SNOW[1]
    return a


def path(a):  # 冬天的路: 兩邊積雪, 車痕露出來
    a = a.copy()
    solid = a[..., 3] > 0
    h, w = solid.shape
    lum = light(a)
    green = leafy(a)
    a[green, :3] = ramp(lum, 'dry')[green]
    side = np.abs(np.arange(h) - (h - 1) / 2.0)[:, None] / (h / 2.0)
    cover = tidy(solid & (side + (wave((h, w), (2, 7), 4) - 0.5) * 0.9 > 0.74), 14)
    a[solid, :3] = a[solid, :3] * 0.72 + lum[solid][:, None] * 0.24
    a[cover, :3] = (178, 185, 193)
    a[cover & ~np.roll(cover, -1, 0), :3] = SNOW[0]
    return a


def bank(a, season):  # 水邊的草
    a = a.copy()
    leaf = leafy(a) & (a[..., 2] < 90)
    lum = light(a)
    if season == 0:
        return plant('v2_grass', a, 0)
    if season == 2:
        a[leaf, :3] = ramp(lum, 'dry')[leaf]
        return a
    a[leaf, :3] = ramp(lum, 'dry')[leaf] * 0.8
    tuft = nd.binary_closing(leaf, np.ones((3, 3))) & (a[..., 3] > 0)
    top = tidy(tuft & (np.roll(~tuft, 1, 0) | np.roll(~tuft, 2, 0) | (nd.gaussian_filter(lum, 1) > 100)), 5)
    a[top, :3] = (184, 190, 197)
    a[top & ~np.roll(top, -1, 0), :3] = SNOW[0]
    return a


if __name__ == '__main__':
    pick = lambda name: next(p for p in (ROOT + 'coarse/%s.png' % name, ROOT + 'v2/%s.png' % name[3:], ROOT + 'field/%s.png' % name, ROOT + 'field/wild/%s.png' % name[2:]) if os.path.exists(p))
    for season in (0, 2, 3):
        parts = [big(plant(n, small(pick(n)), season)) for n in LEAVES]
        sheet = Image.new('RGBA', (max(p.width for p in parts), sum(p.height for p in parts)))
        y = 0
        for name, p in zip(LEAVES, parts):
            assert p.size == Image.open(pick(name)).size, name
            sheet.paste(p, (0, y))
            y += p.height
        sheet.save(HERE + 'leaves_%d.png' % season)
        big(ground(small(ROOT + 'field/plains_grass.png'), season)).save(HERE + 'grass_%d.png' % season)
        Image.fromarray(np.clip(swamp(np.asarray(Image.open(ROOT + 'field/swamp_ground.png').convert('RGBA')).astype(float), season), 0, 255).astype(np.uint8), 'RGBA').save(HERE + 'swamp_ground_%d.png' % season)
        for kind, count in (('river', 3), ('lake', 5)):  # 存一半大, 畫的時候放大
            for i in range(count):
                Image.fromarray(np.clip(bank(small(ROOT + 'field/plains_%s_%d.png' % (kind, i)), season), 0, 255).astype(np.uint8), 'RGBA').save(HERE + '%s_%d_%d.png' % (kind, i, season))
    for source, name in (('plains_path', 'path_3'), ('swamp_path', 'swamp_path_3')):
        im = Image.open(ROOT + 'field/%s.png' % source).convert('RGBA')
        Image.fromarray(np.clip(path(np.asarray(im).astype(float)), 0, 255).astype(np.uint8), 'RGBA').save(HERE + name + '.png')
