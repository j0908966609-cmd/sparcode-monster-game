"""王城裡的王座廳 (throne_hall.png, 640×400): 用結局那張王座廳 (ending_throne.png, 沙子軒 #420) 的柱廊、石階和王座重新拼,
拿掉破牆、樹根和坐著的人, 換成冷一點的光和兩支火把。站在王座前的是披斗篷、看不到臉的人 (grim_people 的 npc_wanderer 換色)。
要 Pillow、numpy、scipy。用法: python make_throne.py
"""
import os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
SRC = np.asarray(Image.open(HERE + 'ending_throne.png').convert('RGB')).astype(float)
W, H = 640, 400
MID = 190  # 王座的中心; 右半邊留給文字
FLOOR = 232

def poly(points):
    page = Image.new('1', (W, H))
    ImageDraw.Draw(page).polygon(points, fill=1)
    return np.asarray(page)

def hall():
    a = np.zeros((H, W, 3))
    bay = SRC[:FLOOR, :118]
    for i in range(-2, 4):  # 柱子、窗, 左右對稱排過去
        part = bay[:, ::-1] if i % 2 == 0 else bay
        for x in range(118):
            if 0 <= MID + i * 118 + x < W:
                a[:FLOOR, MID + i * 118 + x] = part[:, x]
    a[FLOOR:] = SRC[FLOOR:]
    a *= (0.74, 0.76, 0.86)
    # 石階: 往下一階一階變寬
    tile = SRC[158:FLOOR, 452:528]
    tile = np.concatenate([tile, tile[:, ::-1]], 1)
    grey = tile.mean(2, keepdims=True)
    tile = (tile * 0.45 + grey * 0.55) * (0.80, 0.78, 0.80)
    for y in range(158, FLOOR):
        half = 66 + (y - 158) // 11 * 11
        for x in range(MID - half, MID + half):
            a[y, x] = tile[y - 158, (x - MID) % tile.shape[1]] * (0.62 if x in (MID - half, MID + half - 1) else 1.0)
    # 紅毯: 沿著台階垂下來
    for y in range(159, FLOOR + 26):
        half = 15 + (y - 158) // 8
        for x in range(MID - half, MID + half):
            edge = x - (MID - half) < 2 or (MID + half - 1) - x < 2
            c = np.array((150, 104, 58) if edge else (84, 32, 34) if (x - MID + half) % 9 else (70, 28, 31))
            a[y, x] = c * (0.66 if (y - 158) % 11 in (0, 1) and y < FLOOR else 1.0) * (1.0 if y < FLOOR else 0.8)
    return a

def throne(a):
    shape = [(289, 120), (289, 56), (304, 54), (311, 58), (309, 50), (313, 43), (324, 44), (328, 36), (338, 34), (341, 30), (357, 30), (357, 53), (361, 58), (362, 71), (368, 74), (368, 118), (390, 119), (390, 157), (289, 157)]
    t = SRC.copy()
    back = t[78:92, 311:368].copy()  # 椅背
    for y in range(92, 122):
        t[y, 311:368] = back[13 - abs((y - 92) % 26 - 13)] * (0.92 - (y - 92) * 0.008)
    front = t[124:156, 291:325].copy()  # 椅墊下面
    for y in range(122, 157):
        for x in range(325, 379):
            t[y, x] = front[min(31, y - 122), (x - 325) % 34] * 0.62
    t[120:123, 325:379] = (118, 104, 92)
    t[123:125, 325:379] = (44, 36, 38)
    on = poly(shape)
    ys, xs = np.where(on)
    shift = MID - 340
    a[ys, xs + shift] = (t[ys, xs] * 0.7 + t[ys, xs].mean(1, keepdims=True) * 0.3) * (0.90, 0.88, 0.92)

def king(a):
    raw = np.asarray(Image.open(HERE + '../../art_drafts/grim_people_2026-12-26/source/npc_wanderer.png').convert('RGB')).astype(int)
    cell = raw[:, 540:830]
    pink = np.minimum(cell[..., 0], cell[..., 2]) - cell[..., 1]
    label, _ = nd.label(pink < 60)
    on = nd.binary_erosion(label == np.bincount(label[label > 0]).argmax(), iterations=2)
    ys, xs = np.where(on)
    cell = cell[ys.min():ys.max(), xs.min():xs.max()].astype(float)
    on = on[ys.min():ys.max(), xs.min():xs.max()]
    r, g, b = cell[..., 0], cell[..., 1], cell[..., 2]
    lum = (cell * (0.3, 0.59, 0.11)).sum(2)
    cloak = (r > g * 1.16) & (r > b * 1.35) & (np.arange(cell.shape[0])[:, None] < cell.shape[0] * 0.74)
    skin = (r > 175) & (g > 110)
    cell[cloak & ~skin] = (lum[..., None] * (1.1, 0.42, 0.44) + (10, 4, 8))[cloak & ~skin]  # 暗紅的斗篷
    tall = 78
    k = tall / cell.shape[0]
    size = (round(cell.shape[1] * k), tall)
    art = np.dstack([cell * on[..., None], on * 255.0])
    art = np.asarray(Image.fromarray(np.clip(art, 0, 255).astype(np.uint8), 'RGBA').resize((size[0], size[1]), Image.BOX)).astype(float)
    solid = art[..., 3] > 110
    rgb = art[..., :3] / np.maximum(art[..., 3:] / 255, 0.01)
    rgb = (rgb - 70) * 1.15 + 68
    edge = solid & ~nd.binary_erosion(solid)
    rgb[edge] *= 0.55
    x0, y0 = MID - size[0] // 2 + 2, 172 - tall
    for y in range(3):  # 腳下的影子
        a[170 + y, MID - 16 + y * 2:MID + 20 - y * 2] *= 0.5
    ys, xs = np.where(solid)
    a[y0 + ys, x0 + xs] = np.clip(rgb[ys, xs], 0, 255)

def light(a):
    yy, xx = np.mgrid[0:H, 0:W]
    glow = np.zeros((H, W))
    for x, y in TORCHES:
        glow = np.maximum(glow, 1.0 - np.hypot(xx - x, (yy - y) * 1.1) / 120.0)
    glow = np.floor(np.clip(glow, 0, 1) * 8) / 8  # 一階一階
    a *= 0.92 + 0.62 * glow[..., None] * (1.12, 0.92, 0.72)
    a[:, 330:] *= (1.0 - np.floor(np.clip((np.arange(W - 330) - 10) / 150.0, 0, 1) * 6) / 6 * 0.35)[None, :, None]

TORCHES = [(MID - 60, 170), (MID + 60, 170)]

if __name__ == '__main__':
    a = hall()
    throne(a)
    king(a)
    light(a)
    out = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert('RGBA')
    torch = Image.open(HERE + '../coarse/v2_torch_stand.png').convert('RGBA')
    for x, y in TORCHES:
        out.alpha_composite(torch, (x - 8, y - 46))
    out = out.convert('RGB').quantize(160, dither=Image.Dither.NONE).convert('RGB')
    out.save(HERE + 'throne_hall.png')
