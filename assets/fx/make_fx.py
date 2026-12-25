"""戰鬥特效的像素動畫 (view/fx.gd 用, 畫的時候放大 2 倍)。從專案根目錄跑: python assets/fx/make_fx.py
boom_*.png: 爆炸, 一團團的火球往外推、變暗、變成煙散掉。每種大小各一條 (檔名的數字 = 爆炸半徑, 也就是圖上直徑幾格), 才不用縮放
ice.png: 寒霜的冰柱, 3 種 x 長出來到裂開 6 格
pool_*.png: 毒池, 一灘濃濃的綠水, 邊緣不規則 (檔名的數字 = 半徑); 泡泡由程式畫"""
import numpy as np
from PIL import Image

FRAMES = 9
SIZES = (56, 72, 90, 112, 140)
WIDE = 1.35  # 一格的邊長是爆炸直徑的幾倍 (煙會往上飄出去)


def rgb(*hexes):
    return [tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) for h in hexes]


# 由熱到冷, 每一階由亮到暗
FIRE = [rgb("fffbe6", "fff3b4", "ffe07a", "ffc24a"), rgb("fff0a8", "ffcf52", "ff9d32", "e2621e"),
        rgb("ffb648", "f0701f", "b23c1c", "6a2620"), rgb("a8604a", "6e4640", "4c363a", "352b33"), rgb("85787a", "645a60", "4a434b", "37323b")]
BLUE = [rgb("ffffff", "e6f7ff", "bfe9ff", "8fd2ff"), rgb("e0f6ff", "9fdcff", "5fb2f2", "3a7fd0"),
        rgb("a8dcff", "5a9ae6", "365fb4", "273f80"), rgb("7f93c0", "586a98", "424e76", "2f3655"), rgb("8a90a4", "666b80", "4c5064", "383b4c")]


def cloud(rng, w, step):  # 平滑的雜訊 0～1, step 格一個起伏
    k = w // step + 3
    a = rng.random((k, k))
    y, x = np.mgrid[0:w, 0:w] / step
    i, j = y.astype(int), x.astype(int)
    v, u = y - i, x - j
    v, u = v * v * (3 - 2 * v), u * u * (3 - 2 * u)
    return (a[i, j] * (1 - u) + a[i, j + 1] * u) * (1 - v) + (a[i + 1, j] * (1 - u) + a[i + 1, j + 1] * u) * v


def boom(size, ramps, seed):
    rng = np.random.default_rng(seed)
    w = int(size * WIDE) // 2 * 2
    n = 9 + size // 14
    ang = np.arange(n) * 2.39996 + rng.uniform(0, 1, n)
    far = np.sqrt((np.arange(n) + 0.4) / n) * 0.66  # 由裡到外
    big = rng.uniform(0.30, 0.44, n) * (1.12 - 0.35 * far)
    lag = far * 0.10 + rng.uniform(0, 0.07, n)
    lift = rng.uniform(0.10, 0.26, n)
    y, x = np.mgrid[0:w, 0:w] + 0.5
    rough = cloud(rng, w, 7) * 0.6 + cloud(rng, w, 3) * 0.4 - 0.5  # 邊緣和明暗凹凸不平, 才不像一串球
    hot = cloud(rng, w, 9) - 0.5
    holes = cloud(rng, w, 5) * 0.65 + cloud(rng, w, 2) * 0.35
    out = Image.new("RGBA", (w * FRAMES, w))
    for f in range(FRAMES):
        t = f / FRAMES
        img = np.zeros((w, w, 4), np.uint8)
        order = np.argsort(far * np.sin(ang))  # 上面的 (遠的) 先畫
        for i in order:
            u = np.clip((t - lag[i]) / (1 - lag[i]), 0, 1) if t > 0 else 0.0
            push = 1 - (1 - min(1.0, t * 2.6 + 0.25)) ** 2
            q = size / 2 * big[i] * (0.62 + 0.55 * min(1, t * 5)) * (1 - max(0.0, u - 0.30) / 0.70) ** 0.75
            if q < 0.8:
                continue
            cx = w / 2 + np.cos(ang[i]) * far[i] * push * size / 2
            cy = w / 2 + np.sin(ang[i]) * far[i] * push * size / 2 - lift[i] * size / 2 * max(0, u - 0.2) * 1.3
            nx, ny = (x - cx) / q, (y - cy) / q
            d = nx * nx + ny * ny + rough * 0.9
            hit = (d < 1) & (holes > (u - 0.52) * 1.25)
            nz = np.sqrt(np.clip(1 - d, 0, 1))
            light = np.clip(-0.42 * nx - 0.62 * ny + 0.60 * nz + rough * 0.75, 0, 1)
            shade = np.clip(3 - np.floor(light * 4.4), 0, 3).astype(int)
            heat = u * 5.0 + far[i] * 1.5 - 0.35 + hot * 1.8  # 外圈先冷; 燙的地方一塊一塊的
            k = np.clip(np.floor(heat), 0, 4).astype(int)
            table = np.array(ramps)
            col = table[k, shade]
            img[hit, :3] = col[hit]
            img[hit, 3] = 255
        if f == 0:  # 第一格: 白光一閃
            r = np.hypot(x - w / 2, y - w / 2)
            spike = size / 2 * (0.52 + 0.16 * np.cos(np.arctan2(y - w / 2, x - w / 2) * 7 + seed))
            img[r < spike] = (*ramps[0][1], 255)
            img[r < spike * 0.72] = (*ramps[0][0], 255)
        out.paste(Image.fromarray(img), (w * f, 0))
    return out


# 冰柱: 一根斜斜的六角冰晶, 左邊亮右邊暗, 從地上長出來, 最後裂成碎片
ICE = rgb("ffffff", "d9f5ff", "a5e2fa", "68b6e2", "3d7db8", "27507f")
IW, IH = 12, 22


def ice():
    sheet = Image.new("RGBA", (IW * 6, IH * 3))
    crack = cloud(np.random.default_rng(3), IH, 2)
    for kind, (tall, half, lean, extra) in enumerate(((19, 2.6, 0.12, (-3.4, 9, 1.6)), (15, 3.0, -0.10, (3.4, 8, 1.7)), (11, 2.2, 0.0, (-2.6, 6, 1.3)))):
        for f, grow in enumerate((0.35, 0.75, 1.0, 1.0, 1.0, 0.8)):
            px = np.zeros((IH, IW, 4), np.uint8)
            for ox, h, hw in ((extra[0], extra[1], extra[2]), (0, tall, half)):
                h = h * grow
                for row in range(int(round(h))):
                    v = (row + 0.5) / h
                    wide = hw * min(1.0, (1 - v) * 2.6) * (0.8 + 0.2 * min(1, v * 4))
                    c = IW / 2 + ox + lean * row
                    yy = IH - 2 - row
                    for xx in range(IW):
                        s = (xx + 0.5 - c) / max(wide, 0.6)
                        if abs(s) <= 1 and 0 <= yy:
                            tone = 1 if s < -0.35 else 2 if s < 0.25 else 3 if s < 0.7 else 4
                            if s < -0.6 and v > 0.25:
                                tone = 0
                            if row == 0:
                                tone = 5
                            if f >= 4 and crack[yy, xx] < (0.22 if f == 4 else 0.45):  # 碎掉
                                continue
                            px[yy, xx] = (*ICE[tone], 255)
            sheet.paste(Image.fromarray(px), (IW * f, IH * kind))
    return sheet


POOLS = (55, 68, 84, 100, 160)
SLIME = rgb("16331f", "1f4a24", "2f6a29", "4c9330", "86c43c")


def pool(size, seed):
    rng = np.random.default_rng(seed)
    w = size + 4
    y, x = np.mgrid[0:w, 0:w] + 0.5
    dx, dy = x - w / 2, y - w / 2
    r = np.hypot(dx, dy) / (size / 2)
    edge = r + (cloud(rng, w, 11) - 0.5) * 0.18 + (cloud(rng, w, 4) - 0.5) * 0.08 + 0.06
    swirl = cloud(rng, w, 13) * 0.62 + cloud(rng, w, 5) * 0.38 + 0.10 * np.sin(np.arctan2(dy, dx) * 2 + r * 7)
    k = np.clip(np.floor((swirl - 0.24) * 7.5), 0, 3).astype(int)
    k = np.where((edge > 0.86) & (dy < 0), 0, k)  # 上緣是地面的影子
    k = np.where((edge > 0.93), 3, k)
    k = np.where((edge > 0.93) & (dy > 0), 4, k)  # 下緣反光
    k = np.where((swirl > 0.86) & (edge < 0.8), 4, k)
    img = np.zeros((w, w, 4), np.uint8)
    img[..., :3] = np.array(SLIME)[k]
    img[..., 3] = np.where(edge < 1, 255, 0)
    return Image.fromarray(img)


if __name__ == "__main__":
    for name, ramps in (("fire", FIRE), ("blue", BLUE)):
        for i, size in enumerate(SIZES):
            boom(size, ramps, 11 + i).quantize(64, method=Image.Quantize.FASTOCTREE).convert("RGBA").save(f"assets/fx/boom_{name}_{size}.png", optimize=True)
    ice().save("assets/fx/ice.png", optimize=True)
    for i, size in enumerate(POOLS):
        pool(size, 40 + i).save(f"assets/fx/pool_{size}.png", optimize=True)
