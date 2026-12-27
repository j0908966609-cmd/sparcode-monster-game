"""扎營用的圖 (選路前的營火, view/camp.gd)。素材來自 assets/v2 的營火和破營地 (Codex 生成)。
campfire.png: 6 格, 只有火苗在動, 石頭圈和火炭不動。tent.png: 帳篷, 把布上的破洞補起來。
用法: python assets/camp/make_camp.py
"""
import math
from pathlib import Path
from PIL import Image

HERE = Path(__file__).parent
V2 = HERE.parent / "v2"
FLAME_FOOT = 27  # 這一列以下是火炭和石頭, 不動


def hot(p):
    r, g, b, a = p
    return a > 0 and r > 170 and r - b > 70


def fire(src, f):
    out = src.copy()
    flame = {(x, y) for y in range(FLAME_FOOT) for x in range(12, 36) if hot(src.getpixel((x, y)))}
    edge = {(x + dx, y + dy) for x, y in flame for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
    edge = {(x, y) for x, y in edge if 0 <= y < FLAME_FOOT and sum(src.getpixel((x, y))[:3]) < 330}  # 火苗的深色邊也跟著動
    gone = flame | edge
    for x, y in gone:  # 火苗後面: 上面是空的, 石頭圈裡面是暗的
        out.putpixel((x, y), (43, 30, 34, 255) if y > 12 else (0, 0, 0, 0))
    turn = f / 6 * math.tau
    for x, y in sorted(gone):
        high = (FLAME_FOOT - y) / FLAME_FOOT
        dx = round(math.sin(turn - high * 4.0) * 2.4 * high)
        dy = round((math.sin(turn * 2) + 1) * 1.2 * high)
        if 0 <= x + dx < src.width and y + dy < FLAME_FOOT:
            out.putpixel((x + dx, y + dy), src.getpixel((x, y)))
    return out


def tent(src):
    img = src.crop((0, 0, 64, 39))
    for y in range(17, 32):  # 布上的星形破洞: 換成同一列左邊那塊布的顏色
        for x in range(10, 26):
            if sum(img.getpixel((x, y))[:3]) < 150:
                img.putpixel((x, y), (148, 110, 58, 255) if (x + y) % 5 else (124, 88, 48, 255))
    return img


lit = Image.open(V2 / "campfire_lit.png").convert("RGBA")
sheet = Image.new("RGBA", (48 * 6, 48))
for i in range(6):
    sheet.paste(fire(lit, i), (48 * i, 0))
sheet.save(HERE / "campfire.png")
tent(Image.open(V2 / "camp_abandoned.png").convert("RGBA")).save(HERE / "tent.png")
