#!/usr/bin/env python3
"""城門左邊給巨獸休息的地方 (凱昀 12/27): hub_rest.png = 一塊踩過的泥地 (剪自 hub_land.png 右下的空地), hub_snow_rest.png = 上面冬天的雪,
hub_beast.png = 趴著的猛獁兩格 (平常、吸氣), 由 assets/voxel/mammoth.png 打光後縮小。圖換了就重跑: python assets/town_hub/make_rest.py"""
import os
import numpy as np
from PIL import Image
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__)) + "/"
VOXEL = HERE + "../voxel/"
BOX = (468, 319, 624, 373)  # hub_land.png 上採石場的空泥地
CELL, FRAMES, LIE = (173, 134), 16, (14, 15)  # models.res 裡猛獁一格多大、幾格、趴著的是哪兩格
SMALL = 0.62


def patch(name, seed=4):
    a = np.asarray(Image.open(HERE + name).convert("RGBA").crop(BOX)).copy()
    h, w = a.shape[:2]
    y, x = np.mgrid[:h, :w]
    noise = nd.gaussian_filter(np.random.default_rng(seed).random((h, w)), 3)
    noise = (noise - noise.mean()) / noise.std()
    a[np.hypot((x - w / 2) / (w / 2), (y - h / 2) / (h / 2)) + noise * 0.05 > 0.86, 3] = 0
    return Image.fromarray(a)


def beast(k):
    box = (CELL[0] * k, 0, CELL[0] * (k + 1), CELL[1])
    a = np.asarray(Image.open(VOXEL + "mammoth.png").convert("RGBA").crop(box)).astype(float)
    n = np.asarray(Image.open(VOXEL + "mammoth_n.png").convert("RGB").crop(box)).astype(float) / 127.5 - 1
    lit = np.clip(n @ (np.array([-0.55, 0.62, 0.56])), 0, 1)
    a[..., :3] *= (0.42 + 0.85 * lit)[..., None] * np.array([1.06, 0.98, 0.84])  # 底圖是傍晚的顏色
    solid = a[..., 3] > 127
    size = (round(CELL[0] * SMALL), round(CELL[1] * SMALL))
    pre = np.dstack([a[..., :3] * solid[..., None], solid * 255.0])
    small = np.asarray(Image.fromarray(np.clip(pre, 0, 255).astype(np.uint8)).resize(size, Image.BOX)).astype(float)
    on = small[..., 3] > 120
    rgb = small[..., :3] / np.maximum(small[..., 3:], 1) * 255
    rgb = np.round(rgb / 10) * 10
    rim = on & ~nd.binary_erosion(on)
    rgb[rim] *= 0.45
    return np.dstack([np.clip(rgb, 0, 255), on * 255]).astype(np.uint8)


if __name__ == "__main__":
    patch("hub_land.png").save(HERE + "hub_rest.png")
    snow = np.asarray(patch("hub_snow_land.png")).copy()
    snow[np.asarray(patch("hub_land.png"))[..., 3] == 0] = 0
    Image.fromarray(snow).save(HERE + "hub_snow_rest.png")
    Image.fromarray(np.hstack([beast(k) for k in LIE])).save(HERE + "hub_beast.png")
