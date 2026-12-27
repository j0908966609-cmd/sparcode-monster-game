#!/usr/bin/env python3
"""城門左邊給巨獸休息的地方 (凱昀 12/27): hub_rest.png = 一塊踩過的泥地 (剪自 hub_land.png 右下的空地), hub_snow_rest.png = 上面冬天的雪,
hub_beast.png = 休息的骨面巨鹿, 橫的四格是呼吸, 直的是動作的每一格 (POSES; 什麼時候做在 view/town_life.gd 的 nap), 凱昀用 GPT 生的圖 (art_drafts/gpt_beast_2026-12-28/) 去掉洋紅底、對齊後縮小。
圖換了就重跑: python assets/town_hub/make_rest.py (會印出睜眼的位置, 抄到 view/town.gd 的 BEAST_EYES)"""
import os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__)) + "/"
BOX = (468, 319, 624, 373)  # hub_land.png 上採石場的空泥地
SMALL = 0.24  # 臀部到肩膀的骨板約 91 格, 和遊戲裡拉車那隻 (assets/voxel/cutout.py) 一樣長
WIDE = 190  # 泥地多寬: 比 BOX 寬, 左右翻面接出去

PAD = 36  # 左右多留的邊: 甩尾巴、伸懶腰
TOP = 232  # 上面多留的高度: 抬頭、站起來
FEET = 392.5  # 腳底在第幾列
CELL = 832  # 原圖一格多大, 三張都是 3 x 2 格
# 會動的地方: 外形, 繞著哪裡轉, 邊緣多寬慢慢變成不動
PARTS = {
    "tail": ([(-30, 130), (62, 158), (58, 215), (45, 300), (-30, 300)], (72, 165), 12),
    "head": ([(370, 255), (440, 215), (450, 140), (500, 110), (535, 80), (560, 150), (640, 90), (640, 210), (540, 250), (500, 305), (470, 345), (440, 400), (395, 350)], (560, 300), 16),
    "neck": ([(230, -330), (780, -330), (780, 130), (560, 170), (470, 90), (400, -10), (230, -60)], (500, 170), 40),
    "hoof": ([(300, 300), (350, 300), (400, 350), (395, 395), (330, 380), (290, 340)], (285, 305), 10)}
HARD = [[(330, 115), (400, 115), (442, 160), (442, 218), (412, 246), (360, 252), (330, 200)],  # 肩膀的骨板、背上最後幾根骨刺: 硬的, 轉頭時不能跟著拉長
    [(425, 25), (475, 45), (525, 78), (565, 125), (572, 185), (548, 190), (540, 118), (500, 112), (455, 100), (420, 80)]]
# 原圖每一格: 哪一張, 第幾格, 放大多少 (三張的巨獸大小差一點), 臀部骨板的 x, 腳底的 y
SLEEP = ("look", 0, 1.0, 130, 796)
LOOK = [("look", i, 1.0, 130, 796) for i in range(6)]
YAWN = [("yawn", i, 1.0, 138, 778) for i in range(6)]
STRETCH = [SLEEP, ("stretch", 1, 1.07, 139, 792), ("stretch", 2, 1.07, 147, 791), ("stretch", 3, 1.06, 156, 794), ("stretch", 4, 1.06, 155, 791), ("stretch", 5, 1.06, 154, 778)]
POSES = [(SLEEP, "", 0), (SLEEP, "tail", 7), (SLEEP, "tail", 14), (SLEEP, "hoof", -10), (SLEEP, "hoof", -22), (SLEEP, "head", 3), (SLEEP, "head", 6),  # 轉幾度 (順時針)
    (LOOK[1], "", 0), (LOOK[1], "neck", -9), (LOOK[2], "neck", 9), (LOOK[2], "", 0), (LOOK[3], "", 0), (LOOK[4], "", 0), (LOOK[5], "", 0),
    (YAWN[1], "", 0), (YAWN[2], "", 0), (YAWN[3], "", 0), (YAWN[4], "", 0),
    (STRETCH[1], "", 0), (STRETCH[2], "", 0), (STRETCH[3], "", 0), (STRETCH[4], "", 0), (STRETCH[5], "", 0)]
# 伸懶腰趴低那格 GPT 少畫了中間兩隻腳: 從站著那格剪過來, 墊在身體後面
MIDDLE = [[(209, 188), (299, 188), (282, 268), (311, 378), (306, 394), (226, 394), (214, 288)], [(280, 198), (342, 198), (349, 268), (363, 368), (304, 368), (282, 288)]]
BREATH = [0, 4, 6, 2]  # 吸氣時背鼓起來多少


def patch(name, seed=4):
    a = np.asarray(Image.open(HERE + name).convert("RGBA").crop(BOX)).copy()
    a = a[:, :120]  # 再右邊有石頭和草, 翻面會看出左右對稱
    a = np.hstack([a, a[:, ::-1]])[:, 50:50 + WIDE]
    h, w = a.shape[:2]
    y, x = np.mgrid[:h, :w]
    noise = nd.gaussian_filter(np.random.default_rng(seed).random((h, w)), 3)
    noise = (noise - noise.mean()) / noise.std()
    a[np.hypot((x - w / 2) / (w / 2), (y - h / 2) / (h / 2)) + noise * 0.07 > 0.78, 3] = 0
    return Image.fromarray(a)


def mask(size, shapes):
    m = Image.new("L", size)
    for one in shapes:
        ImageDraw.Draw(m).polygon([(x + PAD, y + TOP) for x, y in one], fill=255)
    return np.asarray(m)


def bend(im, name, turn, breath):
    """把一塊地方轉幾度、背鼓起來一點, 旁邊的毛跟著拉過去, 不會破洞"""
    y, x = np.mgrid[: im.shape[0], : im.shape[1]].astype(float)
    x, y = x - PAD, y - TOP
    y = y + breath * np.clip((FEET - 60 - y) / 200, 0, 1) * np.clip((x - 20) / 120, 0, 1) * np.clip((440 - x) / 120, 0, 1)
    if name:
        shape, (px, py), soft = PARTS[name]
        far = np.clip(nd.distance_transform_edt(mask(im.shape[1::-1], HARD) == 0) / 30.0, 0, 1) if name != "neck" else 1.0
        a = np.radians(turn) * np.clip(nd.gaussian_filter(mask(im.shape[1::-1], [shape]) / 255.0, soft) * 1.25, 0, 1) * far
        dx, dy = x - px, y - py
        x, y = px + dx * np.cos(a) + dy * np.sin(a), py + dy * np.cos(a) - dx * np.sin(a)
    return np.dstack([nd.map_coordinates(im[..., c], [y + TOP, x + PAD], order=1, mode="nearest") for c in range(3)])


def picture(name, i, zoom, hip, feet):
    """原圖的一格, 換到同一個大小和位置 (和 Gemini 那張睡姿一樣大, PARTS 的座標就是照那張量的)"""
    im = Image.new("RGB", (CELL * 2, CELL * 2), (255, 0, 255))
    x, y = i % 3 * CELL, i // 3 * CELL
    im.paste(Image.open(HERE + "../../art_drafts/gpt_beast_2026-12-28/%s.jpg" % name).convert("RGB").crop((x, y, x + CELL, y + CELL)), (CELL // 2, CELL // 2))
    step = 1.298 / zoom
    left, up = CELL // 2 + hip - (100 + PAD) * step, CELL // 2 + feet - (FEET + TOP) * step
    size = (644 + PAD * 2, 410 + TOP)
    im = np.asarray(im.resize(size, Image.LANCZOS, box=(left, up, left + size[0] * step, up + size[1] * step))).astype(float)
    if name == "stretch":  # 胸口下面 GPT 多畫的紅毛改回毛色
        red = (np.arange(size[1])[:, None] > TOP + 90) & (np.arange(size[0]) > PAD + 330) & (np.arange(size[0]) < PAD + 515) & (im[..., 0] < 170) & (im[..., 0] > im[..., 1] * 1.32 + 3) & (im[..., 1] + 25 > im[..., 2])
        im[red] = im[red].mean(-1)[:, None] * np.array([1.14, 0.98, 0.88])
    if (name, i) == ("stretch", 4):
        stand = picture(*STRETCH[3])
        spare = (mask(size, MIDDLE) > 0) & (np.minimum(im[..., 0], im[..., 2]) - im[..., 1] > 40)
        im[spare] = stand[spare]
    return im


def small(im):
    on = ~((np.minimum(im[..., 0], im[..., 2]) - im[..., 1] > 40))  # 洋紅底和邊緣沾到的洋紅
    lab, n = nd.label(on)
    on = nd.binary_erosion(lab == 1 + np.argmax(nd.sum(on, lab, range(1, n + 1))))
    im = im - np.maximum(im[..., 2] - im[..., 1], 0)[..., None] * [1, 0, 1]  # 角尖沾到的洋紅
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
    rows = []
    for n, (cell, part, turn) in enumerate(POSES):
        im = picture(*cell)
        rows.append(np.hstack([small(bend(im, part, turn, b)) for b in BREATH]))
        a = rows[-1][:, : rows[-1].shape[1] // 4].astype(int)
        y, x = np.nonzero((a[..., 3] > 0) & (a[..., 0] > 150) & (a[..., 0] - a[..., 2] > 100) & (a[..., 0] - a[..., 1] > 40))
        if len(x):
            print("BEAST_EYES", n, (int(x.min()), int(y.min())), (int(x.max()), int(y.max())))
    Image.fromarray(np.vstack(rows)).save(HERE + "hub_beast.png")
