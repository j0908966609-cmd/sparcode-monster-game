# 出城那一段路旁的廢棄農田 (D-068 提議中): 泥土用 plains_path.png 的泥土, 枯稻用 assets/v2 的草換成枯黃色。
# 用法: python assets/field/make_farm.py   (在專案根目錄跑; 需要 pillow、numpy)。輸出田埂 farm_0～2.png 和枯稻 farm_grass_*.png, 一格 = 遊戲裡 2 像素
from pathlib import Path
import numpy as np
from PIL import Image

HERE = Path(__file__).parent
V2 = HERE.parent / "v2"


def smooth(rng, h, w, step):
    g = rng.random((h // step + 3, w // step + 3))
    y, x = np.mgrid[0:h, 0:w] / step
    i, j = y.astype(int), x.astype(int)
    v, u = y - i, x - j
    v, u = v * v * (3 - 2 * v), u * u * (3 - 2 * u)
    return (g[i, j] * (1 - u) + g[i, j + 1] * u) * (1 - v) + (g[i + 1, j] * (1 - u) + g[i + 1, j + 1] * u) * v


def straw(name, turn):  # 整張草換成枯黃色, 大小、像素都不變
    img = np.array(Image.open(V2 / name).convert("RGBA")).astype(float)
    lum = (img[..., :3] @ [0.3, 0.6, 0.1] / 255)[..., None]
    out = img[..., :3] * 0.15 + np.concatenate([62 + 215 * lum * turn, 48 + 168 * lum * turn, 30 + 70 * lum], -1) * 0.85
    return Image.fromarray(np.dstack([np.clip(out, 0, 255), img[..., 3]]).astype(np.uint8), "RGBA")


# 一條一條斷斷續續的田埂, 中間是透明的 (就是原本的草地): 每條長短不一, 看不出一個方框
def field(seed, w, rows):
    rng = np.random.default_rng(seed)
    path = np.array(Image.open(HERE / "plains_path.png").convert("RGB")).astype(float)
    mid = path[path.shape[0] // 2 - 9:path.shape[0] // 2 + 9]
    h = rows * GAP + 6
    out = np.zeros((h, w, 4))
    bare, rough = smooth(rng, h, w, 22), smooth(rng, h, w, 3)
    bend = (smooth(rng, 1, w, 60)[0] - 0.5) * 8
    for i in range(rows):
        a, b = rng.integers(0, w // 6), w - rng.integers(0, w // 6)
        for x in range(a, b):
            ends = min(x - a, b - x) / 16.0
            y0 = int(round(4 + i * GAP + bend[x]))
            half = 3.6 * min(1.0, ends) * (0.35 + 1.1 * bare[min(max(y0, 0), h - 1), x]) + (rough[i * GAP, x] - 0.5) * 3
            for d in range(-4, 5):
                y = y0 + d
                if 0 <= y < h and abs(d) <= half:
                    c = mid[(d + i * 5) % 18, (x + i * 97) % mid.shape[1]]
                    out[y, x] = [*np.clip(c * (0.98 if d < 0 else 0.86 if d < half - 1 else 0.66) * [0.92, 0.9, 0.86], 0, 255), 255]
    return Image.fromarray(out.astype(np.uint8), "RGBA")


GAP = 17  # 田埂隔幾格 (和 view/sprites.gd 的 FARM_ROW 一樣)
for i, (seed, w, rows) in enumerate([(3, 190, 5), (11, 160, 4), (29, 215, 5)]):
    field(seed, w, rows).save(HERE / f"farm_{i}.png")
straw("grass_tall.png", 1.0).save(HERE / "farm_grass_tall.png")
straw("grass_s.png", 0.9).save(HERE / "farm_grass_s.png")
