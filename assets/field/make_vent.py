# 灰燼荒原的火裂縫: 縫裡的岩漿和噴火的動畫 (原本是程式畫的粗線和三角形)
# 用法: python make_vent.py。產生 (一格 = 畫面上 2 像素, 正中央是裂縫中心):
#   vent_lava.png  72×48, 裂縫圖 (assets/coarse/v2_ash_vent.png) 上岩漿的位置, 白色, 遊戲染色; 右半邊是漫出來的寬版 (噴火時用)
#   vent_fire.png  14 格左右排, 每格 72×64: 冒出來、燒旺、熄掉; 裂縫中心在每格的 (36, 46)
import os
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__)) + "/"
W, H, FRAMES, CX, CY = 72, 64, 14, 36, 46
RX, RY = 28.0, 16.5  # 火燒到的範圍 (會受傷的範圍是 30×18 格)

vent = np.asarray(Image.open(HERE + "../coarse/v2_ash_vent.png").convert("RGBA").resize((72, 48), Image.NEAREST)).astype(int)
hot = (vent[..., 3] > 0) & (vent[..., 0] > 150) & (vent[..., 0] > vent[..., 2] + 60)
wide = hot.copy()
for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, -1)):
    wide |= np.roll(hot, (dy, dx), (0, 1))
mask = np.concatenate([hot, wide], 1)
Image.fromarray(np.dstack([np.full(mask.shape + (3,), 255), mask * 255]).astype(np.uint8), "RGBA").save(HERE + "vent_lava.png", optimize=True)
assert hot.sum() > 60

RAMP = [(122, 34, 24), (196, 62, 24), (240, 118, 32), (255, 186, 72), (255, 240, 178)]  # 外圈暗紅 -> 中間發白
rng = np.random.default_rng(5)
# 火舌: 從沿著裂縫 (左下到右上) 的點往上燒, 中間的高
tongues = []
for i in range(26):  # 向日葵的排法: 整圈都有, 不會擠在一邊
    a, r = i * 2.39996 + rng.uniform(-0.3, 0.3), np.sqrt((i + 0.5) / 26) * 0.92
    bx, by = np.cos(a) * r * RX, np.sin(a) * r * RY
    near = 1.0 - min(1.0, abs(by + bx * 0.45) / 14.0)  # 離裂縫多近
    tongues.append((by, bx, 3.2 + 3.0 * near + rng.uniform(0, 1.2), (12 + 26 * near) * (1.0 - 0.45 * r) * rng.uniform(0.8, 1.15), rng.uniform(0, 6.28), rng.uniform(-0.07, 0.10)))
tongues.sort()  # 後面的先畫
sparks = np.stack([rng.uniform(0, 1, 14), rng.uniform(-0.75, 0.75, 14)], 1)
yy, xx = np.mgrid[0:H, 0:W]
sheet = np.zeros((H, W * FRAMES, 4), np.uint8)
for f in range(FRAMES):
    t = (f + 0.5) / FRAMES
    img = np.zeros((H, W, 4), np.uint8)
    # 地上的火光: 三圈, 一格一格的邊
    d = np.hypot((xx + 0.5 - CX) / RX, (yy + 0.5 - CY) / RY)
    burn = np.clip(min(t / 0.18, (1.0 - t) / 0.3), 0, 1)
    for size, col, a in ((1.05, (150, 44, 22), 120), (0.8, (214, 84, 30), 150), (0.5, (255, 160, 60), 175)):
        img[d < size * (0.55 + 0.45 * burn)] = col + (int(a * burn),)
    for by, bx, w, h, ph, late in tongues:
        k = np.clip(min((t - max(0.0, late)) / 0.16, (0.96 - t + late) / 0.34), 0, 1)
        tall = h * k * (0.82 + 0.18 * np.sin(f * 2.1 + ph))
        if tall < 2:
            continue
        u = (CY + by - yy) / tall  # 0 在腳底, 1 在火尖
        mid = CX + bx + np.sin(u * 4.2 - f * 1.25 + ph) * 2.4 * np.clip(u, 0, 1)
        half = w * np.where(u < 0.18, 0.72 + u * 1.6, np.clip(1.0 - (u - 0.18) / 0.82, 0, 1) ** 0.75)
        e = np.where((u >= -0.06) & (u < 1.0), 1.0 - np.abs(xx + 0.5 - mid) / np.maximum(half, 0.01), -1.0)
        heat = np.where(e > 0, e * 1.25 + (0.62 - u) * 0.75, -1.0)
        for lv, col in enumerate(RAMP):
            img[(e > 0) & (heat > (-9, 0.12, 0.42, 0.78, 1.18)[lv])] = col + (255,)
    for ph, sx in sparks:  # 往上飛的火星
        up = (t * 1.7 + ph) % 1.0
        if 0.12 < t < 0.95:
            x, y = int(CX + sx * RX * (0.8 + 0.3 * up)), int(CY - 6 - up * 38)
            if 0 <= y < H and img[y, x, 3] < 255:
                img[y, x] = (RAMP[3] if up < 0.55 else RAMP[1]) + (255,)
    sheet[:, f * W:(f + 1) * W] = img
Image.fromarray(sheet, "RGBA").save(HERE + "vent_fire.png", optimize=True)
