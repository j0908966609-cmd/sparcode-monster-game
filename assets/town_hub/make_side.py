#!/usr/bin/env python3
"""王城底圖左右兩邊的延伸 (寬螢幕看得到的部分), 用 hub_land.png 自己的樹、石頭、草剪貼出來。底圖換了就重跑:
    python assets/town_hub/make_side.py
(先跑過 make_sky.py: 這裡會把天空圖裡被城堡擋住的那一塊補成雲)
輸出 hub_side_l.png (右緣接底圖左緣)、hub_side_r.png (左緣接底圖右緣), 各 176×400 (靠底圖那 16 排蓋在底圖上, 只有幾叢樹, 接縫才看不出來); 更寬的螢幕由 view/town.gd 左右翻面接下去。"""
import math, os, random
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
LAND = Image.open(os.path.join(HERE, "hub_land.png")).convert("RGBA")
W, H = 160, LAND.height
OVER = 16
LEFT, RIGHT = 0, LAND.width - 1
rng = random.Random(7)


def mirror(u, span):  # 來回走, 不會走出 span
    u %= span * 2
    return u if u < span else span * 2 - 1 - u


def blob(box, flip):
    """剪一塊: 邊緣是一團一團的樹葉形狀, 不是方的"""
    piece = LAND.crop(box)
    if flip:
        piece = piece.transpose(Image.FLIP_LEFT_RIGHT)
    px, (w, h) = piece.load(), piece.size
    phase = [rng.random() * 6.28 for _ in range(3)]
    for y in range(h):
        for x in range(w):
            dx, dy = (x + 0.5) / w * 2 - 1, (y + 0.5) / h * 2 - 1
            a = math.atan2(dy, dx)
            reach = 0.86 + 0.09 * math.sin(a * 5 + phase[0]) + 0.06 * math.sin(a * 9 + phase[1]) + 0.04 * math.sin(a * 17 + phase[2])
            if math.hypot(dx, dy) > reach:
                px[x, y] = (0, 0, 0, 0)
    return piece


def put(out, boxes, spots):
    for x, y in spots:  # (x, y) 是這一塊的下緣中間
        piece = blob(rng.choice(boxes), rng.random() < 0.5)
        out.alpha_composite(piece, (max(0, x - piece.width // 2), y - piece.height)) if x >= piece.width // 2 else out.alpha_composite(piece.crop((piece.width // 2 - x, 0, piece.width, piece.height)), (0, y - piece.height))


CANOPY = [(566, 112, 606, 148), (606, 86, 640, 122), (600, 119, 638, 147)]
BUSH = [(615, 194, 640, 216), (616, 312, 640, 330), (584, 190, 606, 203)]
ROCK = [(578, 246, 610, 270), (536, 262, 574, 300), (600, 270, 636, 302), (612, 338, 640, 362), (28, 328, 78, 350), (38, 358, 84, 376)]


def left():
    out = Image.new("RGBA", (W + OVER, H))
    src, px = LAND.load(), out.load()
    for u in range(W):  # u: 離底圖左緣多遠
        for y in range(H):
            if y < 172:
                c = src[mirror(u, 160), y]
            elif y < 306:
                c = src[mirror(u, 14), 232 + (y - 172) % 70]
            else:
                c = src[mirror(u, 70), y]
            px[W - 1 - u, y] = c
    for row, y in enumerate((190, 204, 220, 236, 252, 268, 284, 300, 314)):  # 一排一排的樹, 遠的先
        put(out, CANOPY, [(x + rng.randrange(-5, 6), y + rng.randrange(-5, 6)) for x in range(2 + row % 2 * 12, W, 24)])
    put(out, CANOPY, [(160, 196), (158, 222), (161, 246), (156, 272), (160, 294)])
    put(out, ROCK[4:], [(40, 372), (104, 352)])
    put(out, BUSH[:2], [(14, 340), (76, 338), (136, 334)])
    return out


def right():
    out = Image.new("RGBA", (W + OVER, H))
    src, px = LAND.load(), out.load()
    for u in range(W):
        for y in range(H):
            if y < 196:
                c = src[RIGHT - mirror(u, 40), y]
            else:
                c = src[RIGHT - mirror(u, 128), y]
            px[u + OVER, y] = c
    for row, y in enumerate((122, 140, 158, 176, 194, 212, 228)):
        put(out, CANOPY, [(x + rng.randrange(-6, 7), y + rng.randrange(-6, 7)) for x in range(18 + row % 2 * 13, W + 30, 26)])
    put(out, CANOPY, [(22, 176), (20, 206)])
    put(out, ROCK, [(x + rng.randrange(-6, 7), y + rng.randrange(-4, 5)) for y in (272, 300, 330, 352, 372) for x in range(18 + y % 3 * 8, W + 30, 32)])
    put(out, BUSH, [(18, 243), (50, 246), (82, 244), (112, 246), (144, 244), (20, 330), (54, 322), (74, 318), (110, 344), (100, 316), (146, 318), (84, 372), (30, 388), (14, 366)])
    return out


def clean_sky(name):
    """天空圖裡城堡和樹後面的那一塊 (平常被底圖擋住) 還留著城堡的影子: 寬螢幕、4:3 天空翻面接出去時會看到, 改成旁邊的雲"""
    path = os.path.join(HERE, name)
    sky = Image.open(path)
    mode, sky = sky.mode, sky.convert("RGB")
    src, px, land = sky.copy().load(), sky.load(), LAND.load()
    hidden = lambda x, y: any(0 <= x + d < W0 and land[x + d, y][3] for d in (-2, -1, 0, 1, 2))
    W0, h = sky.size
    for y in range(h):
        x = 0
        while x < W0:
            if not hidden(x, y):
                x += 1
                continue
            end = x
            while end < W0 and hidden(end, y):
                end += 1
            for q in range(x, end):  # 拿左邊的雲翻面過來, 靠近兩端 10 格慢慢接到原本的顏色
                take = x - 1 - (q - x)
                while take > 0 and hidden(take, y):
                    take -= 7
                c = src[max(take, 0), y]
                for near, far in ((x - 1, q - x + 1), (end, end - q)):
                    if 0 <= near < W0 and far < 10:
                        k = far / 10
                        c = tuple(round(a * k + b * (1 - k)) for a, b in zip(c, src[near, y]))
                px[q, y] = c
            x = end
    if name == "hub_sky_dusk.png":  # 原圖山頭後面留了一塊深綠色的髒點: 用正上方的天空翻下來蓋掉
        for y in range(125, 138):
            for x in range(72, 172):
                k = min(1.0, (x - 71) / 6, (172 - x) / 6)
                px[x, y] = tuple(round(a * k + b * (1 - k)) for a, b in zip(px[x, 249 - y], px[x, y]))
    sky.convert(mode).save(path, optimize=True)


if __name__ == "__main__":
    for part in ("sky_dawn", "sky_day", "sky_dusk", "sky_night", "clouds"):
        clean_sky("hub_%s.png" % part)
    left().save(os.path.join(HERE, "hub_side_l.png"), optimize=True)
    right().save(os.path.join(HERE, "hub_side_r.png"), optimize=True)
