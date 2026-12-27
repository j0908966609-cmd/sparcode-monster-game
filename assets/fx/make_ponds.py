# 毒池的圖: 真的一窪池塘 (沙子軒 12/27: 不要法術圈, 就是一個毒池)。形狀不規則、北岸露出一截土牆、南岸一道反光、水面有浮沫和反光。
# 每張圖: 橫的 10 格 (前 4 格從小漫開, 後 6 格水面輪流閃), 直的 3 種長相。一格 = 遊戲裡 2 (和地面一樣粗)。
# 用法 (在專案資料夾): python assets/fx/make_ponds.py      要 Pillow、numpy
import os
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
GROW = [0.34, 0.62, 0.85, 0.97]
LOOP = 6
WATER = [(8, 58, 34), (12, 76, 36), (22, 96, 36), (44, 118, 36), (78, 146, 38)]  # 深 -> 淺
SCUM, GLINT, SHINE = (112, 158, 42), (170, 220, 70), (222, 250, 150)
WALL = [(92, 68, 42), (70, 50, 34), (50, 36, 28), (34, 26, 24)]  # 岸邊的土牆, 上 -> 下
MUD, LIP, REED = (58, 46, 32), (120, 94, 56), (74, 92, 36)


def noise(n, cell, rng):
    k = n // cell + 3
    a = rng.random((k, k))
    t = np.arange(n) / cell
    i = t.astype(int)
    u = t - i
    u = u * u * (3 - 2 * u)
    row = lambda y: a[y][:, i] * (1 - u) + a[y][:, i + 1] * u
    return row(i) * (1 - u[:, None]) + row(i + 1) * u[:, None]


def pond(r, seed):
    rng = np.random.default_rng(seed)
    n = r + 6  # 邊長幾格 (一格 = 2)
    c = (n - 1) / 2
    y, x = np.mgrid[0:n, 0:n]
    a = np.arctan2(y - c, x - c)
    ph = rng.random(5) * 6.283
    edge = 0.905 + 0.05 * np.sin(2 * a + ph[0]) + 0.034 * np.sin(3 * a + ph[1]) + 0.022 * np.sin(5 * a + ph[2]) + 0.012 * np.sin(9 * a + ph[3])
    d = np.hypot(x - c, y - c) / (r / 2) / np.minimum(edge, 1.0) + (noise(n, 4, rng) - 0.5) * 0.045
    rough, tuft = noise(n, 7, rng), rng.random((n, n))
    blot = noise(n, 9, rng) * 0.5 + noise(n, 3, rng) * 0.32 + rng.random((n, n)) * 0.18  # 浮沫: 邊緣是碎的
    sparks = [(int(rng.integers(2, n - 3)), int(rng.integers(2, n - 5)), int(rng.integers(0, LOOP)), int(rng.integers(2, 5))) for _ in range(n * n // 46)]
    tall = max(3, min(6, round(r / 18)))  # 土牆幾格高
    out = []
    for k in GROW + [1.0] * LOOP:
        f = len(out) - len(GROW)
        q = np.zeros((n, n, 4), np.uint8)
        hole = d < k - 4.0 / r
        mud = (d < k + 1.0 / r) & ~hole
        q[mud] = (*MUD, 255)
        q[mud & (tuft < 0.3)] = (*WALL[2], 255)
        q[(d >= k - 1.0 / r) & mud & (tuft > 0.55)] = 0  # 外緣零零碎碎, 和草地接得起來
        depth = np.full((n, n), 99)  # 離正上方的岸幾格
        for s in range(tall + 3, 0, -1):
            above = np.zeros_like(hole)
            above[s:] = hole[:-s]
            depth[hole & ~above] = s
        deep = np.clip((k - d) * 5.2 + (rough - 0.5) * 1.1, 0, 3.99).astype(int)
        water = hole & (depth > tall)
        for i in range(4):
            q[water & (deep == i)] = (*WATER[3 - i], 255)
        q[water & (blot > 0.62) & (deep < 3)] = (*WATER[4], 255)
        q[water & (blot > 0.68)] = (*SCUM, 255)
        q[water & (depth <= tall + 2)] = (*WATER[0], 255)  # 岸投在水上的影子
        for i in range(1, tall + 1):
            shade = WALL[min(3, (i - 1) * 4 // tall)]
            q[hole & (depth == i)] = (*shade, 255)
        q[hole & (depth <= tall) & (tuft < 0.12)] = (*WALL[0], 255)
        low = np.zeros_like(hole)
        low[:-1] = hole[1:]
        lip = mud & low  # 北岸最上面一排被光照到
        q[lip & (tuft > 0.25)] = (*LIP, 255)
        under = np.zeros_like(hole)
        under[:-1] = hole[1:]
        shore = water & ~under  # 南岸水邊的反光
        q[shore] = (*GLINT, 255)
        q[shore & (tuft > 0.72)] = (*SHINE, 255)
        if f >= 0:
            for sy, sx, st, sl in sparks:  # 水面的反光: 一小橫條, 輪流亮、長短會變
                age = (f - st) % LOOP
                if age > 2:
                    continue
                w = sl if age == 1 else max(1, sl - 1)
                for i in range(w):
                    if water[sy, sx + i] and depth[sy, sx + i] > tall + 2:
                        q[sy, sx + i] = (*(GLINT if age == 1 and i < w - 1 else SCUM), 255)
        if k > 0.9:  # 岸邊幾叢枯草
            spots = np.random.default_rng(seed + 9)
            for i in range(max(4, r // 11)):
                t = spots.random() * 6.283
                e = 0.95
                px, py = int(c + np.cos(t) * r / 2 * e), int(c + np.sin(t) * r / 2 * e)
                for j in range(3):
                    for h in range(int(spots.integers(2, 5))):
                        yy, xx = py - h, px + j - 1 + (1 if h > 2 and j == 2 else -1 if h > 2 and j == 0 else 0)
                        if 0 <= yy < n and 0 <= xx < n:
                            q[yy, xx] = (*(REED if h else WALL[2]), 255)
        out.append(q)
    return np.concatenate(out, 1)


for r in (55, 68, 84, 92, 100, 160):
    a = np.concatenate([pond(r, r * 10 + v) for v in range(3)], 0)
    Image.fromarray(a, 'RGBA').quantize(32, method=Image.Quantize.FASTOCTREE).save(HERE + 'pool_%d.png' % r, optimize=True)
    print(r, a.shape)
