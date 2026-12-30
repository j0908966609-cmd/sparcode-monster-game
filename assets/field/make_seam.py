# 兩張地圖接起來的地方用的遮罩 (view/ground.gd make_edges): 左邊全是舊的, 右邊全是新的, 中間一坨一坨交雜。上下接得起來。
# 用法: python assets/field/make_seam.py
import numpy as np
from PIL import Image

rng = np.random.default_rng(5)
n = 512
y, x = np.mgrid[0:n, 0:n]
k = 2 * np.pi / n
w = (np.sin((2 * x + 3 * y) * k + 1) + 0.8 * np.sin((5 * x - 7 * y) * k + 4) + 0.7 * np.sin((9 * x + 11 * y) * k + 2) + 0.5 * np.sin((-17 * x + 13 * y) * k)) / 3
v = (x / n) * 1.5 - 0.25 + w * 0.22 + (rng.random((n, n)) - 0.5) * 0.34
a = np.where(v > 0.5, 255, 0).astype("uint8")
a[:, :4] = 0
a[:, -4:] = 255
im = np.full((n, n, 4), 255, "uint8")
im[..., 3] = a
Image.fromarray(im).save("assets/field/seam_mask.png")
