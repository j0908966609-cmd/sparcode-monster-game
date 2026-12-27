#!/usr/bin/env python3
"""城門左邊給巨獸休息的地方 (凱昀 12/27): hub_rest.png = 一塊踩過的泥地 (剪自 hub_land.png 右下的空地), hub_snow_rest.png = 上面冬天的雪,
hub_beast.png = 睡著的骨面巨鹿四格 (吸氣、吐氣), 凱昀用 Gemini 生的圖 (art_drafts/gemini_beast_2026-12-27/stag_rest.jpg) 去掉洋紅底後縮小。圖換了就重跑: python assets/town_hub/make_rest.py"""
import os
import numpy as np
from PIL import Image
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__)) + "/"
BOX = (468, 319, 624, 373)  # hub_land.png 上採石場的空泥地
STEP = 644  # 原圖一格多寬
SMALL = 0.24  # 臀部到肩膀的骨板約 91 格, 和遊戲裡拉車那隻 (assets/voxel/cutout.py) 一樣長
WIDE = 190  # 泥地多寬: 比 BOX 寬, 左右翻面接出去, 接縫藏在後腿後面


def patch(name, seed=4):
    a = np.asarray(Image.open(HERE + name).convert("RGBA").crop(BOX)).copy()
    a = np.hstack([a, a[:, ::-1]])[:, 100:100 + WIDE]
    h, w = a.shape[:2]
    y, x = np.mgrid[:h, :w]
    noise = nd.gaussian_filter(np.random.default_rng(seed).random((h, w)), 3)
    noise = (noise - noise.mean()) / noise.std()
    a[np.hypot((x - w / 2) / (w / 2), (y - h / 2) / (h / 2)) + noise * 0.07 > 0.78, 3] = 0
    return Image.fromarray(a)


def beast(k):
    im = np.asarray(Image.open(HERE + "../../art_drafts/gemini_beast_2026-12-27/stag_rest.jpg").convert("RGB")).astype(float)[354:764, STEP * k:STEP * (k + 1)]
    on = ~((np.minimum(im[..., 0], im[..., 2]) - im[..., 1] > 40))  # 洋紅底和邊緣沾到的洋紅
    lab, n = nd.label(on)
    on = nd.binary_erosion(lab == 1 + np.argmax(nd.sum(on, lab, range(1, n + 1))))
    size = (round(im.shape[1] * SMALL), round(im.shape[0] * SMALL))
    shrink = lambda a: np.asarray(Image.fromarray(a.astype(np.float32)).resize(size, Image.BOX))
    cover = shrink(on * 1.0)
    rgb = np.dstack([shrink(im[..., c] * on) for c in range(3)]) / np.maximum(cover, 0.01)[..., None]
    keep = cover > 0.45
    rgb = np.round(np.clip((rgb - 70) * 1.12 + 66, 0, 255) * np.array([1.0, 0.97, 0.88]) / 9) * 9  # 底圖是傍晚的顏色
    rgb[keep & ~nd.binary_erosion(keep)] *= 0.5
    return np.dstack([np.clip(rgb, 0, 255), keep * 255]).astype(np.uint8)


if __name__ == "__main__":
    patch("hub_land.png").save(HERE + "hub_rest.png")
    snow = np.asarray(patch("hub_snow_land.png")).copy()
    snow[np.asarray(patch("hub_land.png"))[..., 3] == 0] = 0
    Image.fromarray(snow).save(HERE + "hub_snow_rest.png")
    Image.fromarray(np.hstack([beast(k) for k in range(4)])).save(HERE + "hub_beast.png")
