# 火把 6 格: 桿子在 Blender 裡做 (blend/things.py 的 torch), 火焰這裡畫, 會左右擺 (一格 = 2 像素, 和其他圖一樣粗)
# 用法: PHOTOS=照片資料夾 python -X utf8 assets/voxel/make_torch.py
import math
import os
import numpy as np
from PIL import Image
import pix

FRAMES, W, H = 6, 8, 24
COLORS = [(178, 62, 34), (236, 118, 40), (255, 190, 74), (255, 240, 176)]  # 外 → 裡
WIDE = [1.6, 2.4, 2.9, 3.0, 2.8, 2.4, 2.0, 1.6, 1.2, 0.8, 0.5]  # 從火焰底部往上每一排的半寬

rgb = pix.pixels(pix.load(os.environ["PHOTOS"] + "/torch_0.npz"))[0].transpose(1, 0, 2)
src = Image.fromarray((np.dstack([rgb[..., :3], rgb[..., 3] > 0]) * 255).astype(np.uint8))
out = Image.new("RGBA", (W * FRAMES, H))
for f in range(FRAMES):
    t = f / FRAMES * math.tau
    pic = Image.new("RGBA", (W, H))
    for y in range(11, H):  # 桿子
        for x in range(W):
            pic.putpixel((x, y), src.getpixel((x, y)))
    tall = 10.0 + 1.0 * math.sin(t * 2.0 + 1.0)
    for r in range(11):
        if r > tall:
            continue
        mid = 3.0 + math.sin(t - r * 0.7) * r * 0.13
        half = WIDE[r] * (0.92 + 0.12 * math.sin(t * 2.0 - r))
        for x in range(W):
            d = abs(x - mid) / max(half, 0.4)
            if d > 1.0:
                continue
            heat = (1.0 - d) * 1.25 + (0.5 - r / 8.0)
            pic.putpixel((x, 11 - r), COLORS[max(0, min(3, int(heat * 2.6 + 0.6)))] + (255,))
    out.paste(pic, (f * W, 0))
out.resize((W * FRAMES * 2, H * 2), Image.NEAREST).save("assets/voxel/torch.png")
