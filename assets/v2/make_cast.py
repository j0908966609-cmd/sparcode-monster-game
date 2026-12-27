# 英雄放招的動作 (Codex 生成, 原圖在 art_drafts/hero_cast_2026-12-27): 每位三排 (丟、施法、揮砸), 一排 4 格。
# 遊戲裡幾乎一直在走路, 所以上半身用放招的、下半身用走路圖的, 站著和走路 8 格各合成一次:
# hero_*_throw / _spell / _slam.png, 橫的 4 個動作 × 9 種腳 (站、走 1-8) = 36 格, 每格 80×64, 腳底在最下面。
# 走路圖換了就再跑一次。
# 用法 (在專案資料夾): python assets/v2/make_cast.py      要 Pillow、numpy
import os, sys
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
sys.path.insert(0, HERE + '../coarse')
import make_coarse as coarse
SRC = HERE + '../../art_drafts/hero_cast_2026-12-27/hero_%s_cast.png'  # 獵人、術士、工兵用新人物的 (hero_grim_*), 戰士沒有換
CELL, WIDE, FW = 32, 40, 16  # 都是一半大: 存檔時每格放大 2×2 (遊戲裡的人物就是這麼粗)
CUT = {'warrior': 8, 'hunter': 8, 'warlock': 7, 'engineer': 8}  # 從腳底算起, 這麼高以下是走路的腳
MARGIN = 5  # 比身體中心往前這麼多的 (斧頭、手) 蓋在腳上面, 不切掉


def figures(who):
    a = np.asarray(Image.open(SRC % (who if who == 'warrior' else 'grim_' + who)).convert('RGB')).astype(int)
    fg = ~((a[..., 0] > 150) & (a[..., 2] > 150) & (a[..., 1] < 110) & (np.abs(a[..., 0] - a[..., 2]) < 90))
    h, w = a.shape[0] / 3, a.shape[1] / 4
    return a, fg, h, w


def body(cell):  # 一格走路圖: 上下範圍
    ys = np.where(cell[..., 3].any(1))[0]
    return ys.min(), ys.max() + 1


def no_axe(q):  # 走路圖腳邊的斧頭塗成褲子的深棕色
    c = q[..., :3].astype(int)
    grey = ((c.max(-1) - c.min(-1) < 42) & (c.sum(-1) > 240) | (c[..., 2] > c[..., 1] + 8) & (c.sum(-1) > 200)) & (q[..., 3] > 0)
    grey &= (np.arange(q.shape[0])[:, None] > 14) & (np.arange(FW)[None] < 10)
    out = q.copy()
    out[grey] = (72, 53, 46, 255)
    return out


for who in CUT:
    walk = np.asarray(Image.open(HERE + '../coarse/v2_hero_%s.png' % who).convert('RGBA'))[::2, ::2]
    legs = [walk[:, i * FW:(i + 1) * FW] for i in range(9)]
    bare = [no_axe(q) for q in legs] if who == 'warrior' else legs
    colors = np.unique(walk[walk[..., 3] > 0][:, :3], axis=0).astype(int)
    a, fg, h, w = figures(who)
    top, low = body(legs[0])
    # 第一排第 4 格是站好的: 用它的身高算原圖一格是幾像素
    box = fg[:int(h), int(3 * w):]
    ys = np.where(box.sum(1) > 3)[0]
    k = (ys.max() + 1 - ys.min()) / (low - top)
    cut = CUT[who]
    for row, name in enumerate(['throw', 'spell', 'slam']):
        out = np.zeros((CELL, WIDE * 36, 4), np.uint8)
        y0 = round(row * h)
        strip = fg[y0:round(y0 + h)]
        base = y0 + np.where(strip.sum(1) > 100)[0].max() + 1
        for f in range(4):
            left, right = round(f * w), round((f + 1) * w)
            feet = np.where(fg[base - round(3 * k):base, left:right].any(0))[0]
            shoes = [feet.min(), feet.max()]
            if row == 2 and f in (1, 2, 3):  # 揮下來的斧頭也碰到地: 只看左邊那一段
                gaps = np.where(np.diff(feet) > k)[0]
                run = feet[:gaps[-1] + 1] if len(gaps) and feet[-1] - feet[0] > 13 * k else feet
                shoes = [run.min(), run.max()]
            mid = left + (shoes[0] + shoes[1]) / 2
            small = np.zeros((CELL, WIDE, 4), np.uint8)
            for y in range(CELL):
                ya, yb = round(base - (CELL - y) * k), round(base - (CELL - y - 1) * k)
                ya = max(ya, y0 if row == 0 else y0 - round(2 * k))
                for x in range(WIDE):
                    xa, xb = max(round(mid + (x - WIDE / 2) * k), left), min(round(mid + (x + 1 - WIDE / 2) * k), right)
                    if xa >= xb or ya >= yb:
                        continue
                    m = fg[ya:yb, xa:xb]
                    if m.mean() <= 0.5:
                        continue
                    c = a[ya:yb, xa:xb][m]
                    dark = c.sum(1) < 150
                    c = np.median(c[dark] if dark.mean() > 0.42 else c[~dark], 0)  # 外框和五官的深線留著
                    near = colors[((colors - c) ** 2).sum(1).argmin()]
                    small[y, x] = [*near, 255]
            ys, xs = np.where(small[CELL - 12:CELL - 7, :, 3] > 0)
            hip = np.median(xs[xs < WIDE / 2 + 4]) if len(xs) else WIDE / 2
            for n, leg in enumerate(bare if row else legs):  # 斧頭舉起來的時候, 腳邊不要再有一把
                cell = small.copy()
                if n and not (row == 2 and f == 2):  # 走路: 換腳 (砸到地的那一格腳站穩)
                    y1 = body(leg)[1]
                    under = np.zeros((CELL, WIDE, 4), np.uint8)
                    lw = np.where(leg[y1 - 12:y1 - 7, :, 3] > 0)[1]
                    dx = round(hip - np.median(lw))
                    for x in range(FW):
                        if 0 <= x + dx < WIDE:
                            under[CELL - cut:, x + dx] = leg[y1 - cut:y1, x]
                    ahead = small.copy()
                    ahead[:, :int(hip) + MARGIN] = 0
                    ahead[CELL - cut + 2:] = 0  # 前腳不要留著
                    cell[CELL - cut:] = under[CELL - cut:]
                    on = ahead[CELL - cut:, :, 3] > 0
                    cell[CELL - cut:][on] = ahead[CELL - cut:][on]
                out[:, (f * 9 + n) * WIDE:(f * 9 + n + 1) * WIDE] = cell
        big = out.repeat(2, 0).repeat(2, 1)
        Image.fromarray(big, 'RGBA').save(HERE + 'hero_%s_%s.png' % (who, name), optimize=True)
        Image.fromarray(coarse.rim(big), 'RGBA').save(HERE + '../coarse/v2_hero_%s_%s.png' % (who, name), optimize=True)
