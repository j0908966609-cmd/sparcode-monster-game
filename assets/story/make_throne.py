"""王城裡的王座廳 (throne_hall.png, 640×400): 底圖是沙子軒 #433 的 throne_room.png (王座是空的), 王座移到左邊, 右邊留給主線面板。
站在王座前的是披斗篷、看不到臉的人 (grim_people 的 npc_wanderer 換色)。
要 Pillow、numpy、scipy。用法: python make_throne.py
"""
import os
import numpy as np
from PIL import Image
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
W, H = 640, 400
MID = 190  # 王座的中心; 右半邊留給文字

def hall():
    raw = Image.open(HERE + '../../art_drafts/split_2026-12-27/source/throne_room.png').convert('RGB')
    a = np.asarray(raw.resize((W, H), Image.BOX)).astype(float)
    cut = W // 2 - MID
    return np.concatenate([a[:, cut:], a[:, ::-1][:, :cut]], 1)  # 王座移到左邊, 右邊缺的用翻面的牆補 (在主線面板後面)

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
    x0, y0 = MID - size[0] // 2 + 2, 206 - tall  # 腳踩在台階前的紅毯上
    for y in range(3):  # 腳下的影子
        a[204 + y, MID - 16 + y * 2:MID + 20 - y * 2] *= 0.5
    ys, xs = np.where(solid)
    a[y0 + ys, x0 + xs] = np.clip(rgb[ys, xs], 0, 255)

if __name__ == '__main__':
    a = hall()
    king(a)
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).quantize(200, dither=Image.Dither.NONE).convert('RGB').save(HERE + 'throne_hall.png')
