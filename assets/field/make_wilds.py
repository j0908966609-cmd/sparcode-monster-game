# 灰燼荒原、黑潮沼澤的地面和路 (原本是一格 32×32 的圖一直重複, 看得出一格一格的)
# 來源: 王國平原的草地、泥土路 (make_plains.py 產生的 plains_grass.png、plains_path.png), 照明暗換成這兩張地圖的顏色,
# 再加上一塊一塊大小不同的裂土、暖色的灰 (荒原) 和濕泥、小水窪、青苔 (沼澤; 水窪都很小, 因為樹會長在上面)。用法: python make_wilds.py
# 產生: ash_ground.png、swamp_ground.png (512×512, 四邊接得起來, 遊戲放大 2 倍畫)、ash_path.png、swamp_path.png (512×54)
import os
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__)) + "/"
N = 512  # 一邊幾格
yy, xx = np.mgrid[0:N, 0:N]


def rgb(*names):
    return np.array([[int(n[i:i + 2], 16) for i in (0, 2, 4)] for n in names], np.uint8)


def noise(size, seed):  # 四邊接得起來的雜訊, 0～1 (照大小排名, 所以「大於 0.7」剛好是三成的面積)
    f = np.hypot(np.fft.fftfreq(N)[:, None], np.fft.fftfreq(N)[None, :]) * size
    n = np.fft.ifft2(np.fft.fft2(np.random.default_rng(seed).normal(size=(N, N))) * np.exp(-f * f * 6.0)).real
    return n.argsort(axis=None).argsort().reshape(N, N) / (N * N)


def mixed(size, seed, rough=0.25):  # 大塊的形狀, 邊緣帶一點碎
    n = noise(size, seed) + rough * noise(size / 5.0, seed + 100) + rough * 0.4 * noise(size / 16.0, seed + 200)
    return n.argsort(axis=None).argsort().reshape(N, N) / (N * N)


def shift(m, dx, dy):
    return np.roll(m, (dy, dx), (0, 1))


def steps(value, ramp):  # 0～1 -> 一階一階的顏色
    return ramp[np.clip((value * len(ramp)).astype(int), 0, len(ramp) - 1)]


def cells(side, seed):  # 每一格離最近兩個點差多少: 小 = 在兩塊的交界 (裂縫)。點排成歪掉的格子, 不會有兩個點黏在一起變成一大塊黑
    rng = np.random.default_rng(seed)
    near, second = np.full((N, N), 1e9), np.full((N, N), 1e9)
    for gx in range(N // side):
        for gy in range(N // side):
            px, py = (np.array([gx, gy]) + 0.5 + rng.uniform(-0.38, 0.38, 2)) * side
            dx, dy = np.abs(xx - px), np.abs(yy - py)
            d = np.hypot(np.minimum(dx, N - dx), np.minimum(dy, N - dy) * 1.3)  # 斜著看: 上下壓扁一點
            second = np.where(d < near, near, np.minimum(second, d))
            near = np.minimum(near, d)
    return second - near


# 草地的明暗 (0～1) 和不是草的地方 (土、石頭、樹枝)。同一張鋪四份會看出重複, 所以分成幾區, 每區拿草地的不同位置 (邊界在草的紋理裡, 看不出來)
one = np.asarray(Image.open(HERE + "plains_grass.png").convert("RGB")).astype(float)[::2, ::2]
one = np.tile(one, (2, 2, 1))
src = one.copy()
part = mixed(45, 20, 0.5)
for i, (dx, dy) in enumerate([(97, 31), (41, 173), (211, 119), (149, 227)]):
    pick = (part > i * 0.2) & (part <= (i + 1) * 0.2)
    src[pick] = np.roll(one[:, ::-1] if i % 2 else one, (dy, dx), (0, 1))[pick]
light = src @ [0.3, 0.6, 0.1]
light = np.clip((light - np.percentile(light, 1)) / (np.percentile(light, 99.5) - np.percentile(light, 1)), 0, 1)
earth = src[..., 0] > src[..., 1] + 4


def ash():
    zone = mixed(90, 1)
    out = steps(light * 0.8 + 0.32 * (zone - 0.5) + 0.12, rgb("28242d", "35313b", "423e48", "504c55", "625d63", "7b7472"))
    warm = mixed(60, 2, 0.6) > 0.74  # 風吹成堆的暖色灰
    out[warm] = steps(light * 0.85 + 0.12, rgb("2f2729", "413634", "54463f", "69584c", "83705d"))[warm]
    out[earth] = steps(light, rgb("1e1a20", "2a2324", "3c302c", "574338", "76604e"))[earth]
    # 一塊一塊的裂土: 縫是黑的, 縫的右下邊亮一格 (光從左上來, 照到對面那片土的邊)
    dry = mixed(70, 3)
    gap = cells(13, 4) < np.where(dry > 0.86, 1.9, 1.2)
    crack = gap & (dry > 0.70)
    edge = shift(crack, 1, 1) & ~crack
    out[edge] = np.clip(out[edge].astype(int) + 20, 0, 255)
    out[crack] = rgb("1c1922")[0]
    return out


def swamp():
    zone = mixed(80, 11)
    out = steps(light * 0.85 + 0.3 * (zone - 0.5) + 0.1, rgb("1c2f33", "24403f", "2e504b", "3a6252", "4c7355", "68885c"))
    out[earth] = steps(light, rgb("231f21", "332c29", "473d33", "5f523f", "7d6e50"))[earth]
    wet = mixed(55, 12, 0.5)  # 越大越濕: 先是深色的泥, 最濕的地方才積一點水
    mud = wet > 0.74
    out[mud] = steps(light * 0.9, rgb("1c2629", "253233", "303f3c", "3e4e45", "4f5e4d"))[mud]
    pit = mixed(13, 13, 0.3)
    water = (wet > 0.80) & (pit > 0.66)
    out[water] = steps((pit[water] - 0.66) / 0.34 * 0.999, rgb("2f5558", "284a50", "224048"))
    lip = water & shift(~water, 0, 1)  # 靠上面的邊往下露出一截土, 看得出水比地低
    out[lip] = rgb("161f23")[0]
    out[~water & shift(water, 0, -1)] = rgb("1f282b")[0]
    out[water & ~lip & shift(lip, 0, 2) & (noise(5, 14) > 0.55)] = rgb("4c7a7a")[0]  # 停著不動的短反光
    moss = ~water & (mixed(22, 15, 0.6) > 0.88)  # 一片一片比較亮的青苔
    out[moss] = steps(light, rgb("2f5044", "3c6049", "4c714f", "628458"))[moss]
    return out


def road(ramp):  # 路: 泥土路照明暗換顏色, 透明的地方不動
    im = np.asarray(Image.open(HERE + "plains_path.png").convert("RGBA")).copy()
    l = im[..., :3].astype(float) @ [0.3, 0.6, 0.1]
    solid = im[..., 3] > 0
    lo, hi = np.percentile(l[solid], [1, 99.5])
    im[..., :3] = steps(np.clip((l - lo) / (hi - lo), 0, 0.999), ramp)
    return Image.fromarray(im, "RGBA")


for name, px in (("ash", ash()), ("swamp", swamp())):
    img = Image.fromarray(px.astype(np.uint8), "RGB")
    assert img.getcolors(64), "顏色太多就不像像素圖了"
    img.save(HERE + name + "_ground.png", optimize=True)
road(rgb("33261f", "4a382c", "634a39", "7a5d46", "907154", "a88a68")).save(HERE + "ash_path.png")
road(rgb("241f22", "332b2a", "443a33", "564a3d", "695b48", "82735a")).save(HERE + "swamp_path.png")
