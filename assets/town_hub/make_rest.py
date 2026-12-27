#!/usr/bin/env python3
"""城門左邊給巨獸休息的地方 (凱昀 12/27): hub_rest.png = 一塊踩過的泥地 (剪自 hub_land.png 右下的空地), hub_snow_rest.png = 上面冬天的雪,
hub_beast.png = 睡著的骨面巨鹿, 橫的四格是呼吸, 直的八排是小動作 (POSES; 什麼時候做在 view/town_life.gd 的 nap), 凱昀用 Gemini 生的圖 (art_drafts/gemini_beast_2026-12-27/stag_rest.jpg) 去掉洋紅底後縮小。圖換了就重跑: python assets/town_hub/make_rest.py"""
import os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__)) + "/"
BOX = (468, 319, 624, 373)  # hub_land.png 上採石場的空泥地
STEP = 644  # 原圖一格多寬
SMALL = 0.24  # 臀部到肩膀的骨板約 91 格, 和遊戲裡拉車那隻 (assets/voxel/cutout.py) 一樣長
WIDE = 190  # 泥地多寬: 比 BOX 寬, 左右翻面接出去, 接縫藏在後腿後面

PAD = 36  # 甩尾巴、轉頭會超出原本那一格: 左右多留的邊
# 會動的地方: 外形, 繞著哪裡轉 (原圖那一格上的位置), 邊緣多寬慢慢變成不動
PARTS = {
    "tail": ([(-30, 130), (62, 158), (58, 215), (45, 300), (-30, 300)], (72, 165), 12),
    "head": ([(370, 255), (440, 215), (450, 140), (500, 110), (535, 80), (560, 150), (640, 90), (640, 210), (540, 250), (500, 305), (470, 345), (440, 400), (395, 350)], (560, 300), 16),
    "hoof": ([(300, 300), (350, 300), (400, 350), (395, 395), (330, 380), (290, 340)], (285, 305), 10)}
HARD = [[(330, 115), (400, 115), (442, 160), (442, 218), (412, 246), (360, 252), (330, 200)],  # 肩膀的骨板、背上最後幾根骨刺: 硬的, 轉頭時不能跟著拉長
    [(425, 25), (475, 45), (525, 78), (565, 125), (572, 185), (548, 190), (540, 118), (500, 112), (455, 100), (420, 80)]]
POSES = [("", 0), ("tail", 7), ("tail", 14), ("head", 3), ("head", 6), ("head", 8.5), ("hoof", -10), ("hoof", -22)]  # 轉幾度 (順時針)


def patch(name, seed=4):
    a = np.asarray(Image.open(HERE + name).convert("RGBA").crop(BOX)).copy()
    a = np.hstack([a, a[:, ::-1]])[:, 100:100 + WIDE]
    h, w = a.shape[:2]
    y, x = np.mgrid[:h, :w]
    noise = nd.gaussian_filter(np.random.default_rng(seed).random((h, w)), 3)
    noise = (noise - noise.mean()) / noise.std()
    a[np.hypot((x - w / 2) / (w / 2), (y - h / 2) / (h / 2)) + noise * 0.07 > 0.78, 3] = 0
    return Image.fromarray(a)


def bend(im, name, turn):
    """把一塊地方轉幾度, 旁邊的毛跟著拉過去, 不會破洞"""
    shape, (px, py), soft = PARTS[name]
    m = Image.new("L", im.shape[1::-1])
    ImageDraw.Draw(m).polygon([(x + PAD, y) for x, y in shape], fill=255)
    hard = Image.new("L", m.size)
    for one in HARD:
        ImageDraw.Draw(hard).polygon([(x + PAD, y) for x, y in one], fill=255)
    far = np.clip(nd.distance_transform_edt(np.asarray(hard) == 0) / 30.0, 0, 1)
    a = np.radians(turn) * np.clip(nd.gaussian_filter(np.asarray(m) / 255.0, soft) * 1.25, 0, 1) * far
    y, x = np.mgrid[: im.shape[0], : im.shape[1]]
    dx, dy = x - px - PAD, y - py
    at = [py + dy * np.cos(a) - dx * np.sin(a), px + PAD + dx * np.cos(a) + dy * np.sin(a)]
    return np.dstack([nd.map_coordinates(im[..., c], at, order=1, mode="nearest") for c in range(3)])


def beast(k, pose=("", 0)):
    im = np.asarray(Image.open(HERE + "../../art_drafts/gemini_beast_2026-12-27/stag_rest.jpg").convert("RGB")).astype(float)[354:764, STEP * k:STEP * (k + 1)]
    wide = np.full((im.shape[0], im.shape[1] + PAD * 2, 3), (255.0, 0.0, 255.0))
    wide[:, PAD:-PAD] = im
    im = wide
    if pose[0] == "head" and pose[1] > 5:  # 抬頭時睜開眼睛
        y, x = np.mgrid[: im.shape[0], : im.shape[1]]
        for wide_, tall, c in ((11, 6, (214, 112, 52)), (5, 4, (255, 214, 140))):
            im[((x - 481 - PAD) / wide_) ** 2 + ((y - 285) / tall) ** 2 < 1] = c
    if pose[0]:
        im = bend(im, *pose)
    on = ~((np.minimum(im[..., 0], im[..., 2]) - im[..., 1] > 40))  # 洋紅底和邊緣沾到的洋紅
    lab, n = nd.label(on)
    on = nd.binary_erosion(lab == 1 + np.argmax(nd.sum(on, lab, range(1, n + 1))))
    size = (round(im.shape[1] * SMALL), round(im.shape[0] * SMALL))
    shrink = lambda a: np.asarray(Image.fromarray(a.astype(np.float32)).resize(size, Image.BOX))
    cover = shrink(on * 1.0)
    rgb = np.dstack([shrink(im[..., c] * on) for c in range(3)]) / np.maximum(cover, 0.01)[..., None]
    keep = cover > 0.45
    lab, n = nd.label(keep, np.ones((3, 3)))
    keep = lab == 1 + np.argmax(nd.sum(keep, lab, range(1, n + 1)))  # 角尖斷掉的零星幾點不要
    rgb = np.round(np.clip((rgb - 70) * 1.12 + 66, 0, 255) * np.array([1.0, 0.97, 0.88]) / 9) * 9  # 底圖是傍晚的顏色
    rgb[keep & ~nd.binary_erosion(keep)] *= 0.5
    return np.dstack([np.clip(rgb, 0, 255), keep * 255]).astype(np.uint8)


if __name__ == "__main__":
    patch("hub_land.png").save(HERE + "hub_rest.png")
    snow = np.asarray(patch("hub_snow_land.png")).copy()
    snow[np.asarray(patch("hub_land.png"))[..., 3] == 0] = 0
    Image.fromarray(snow).save(HERE + "hub_snow_rest.png")
    Image.fromarray(np.vstack([np.hstack([beast(k, pose) for k in range(4)]) for pose in POSES])).save(HERE + "hub_beast.png")
