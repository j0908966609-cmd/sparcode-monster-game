# 城門的地圖縮圖: 遊戲畫面拍下來的一塊縮成 52×36 格 (一格 2 個畫面單位), 遠征路線是一小張羊皮紙。
# 用法: python assets/ui/make_thumbs.py <平原.png> <沼澤.png> <荒原.png>  (1280×800 的截圖, 不開介面)
import os, sys
from PIL import Image, ImageDraw, ImageEnhance

OUT = os.path.dirname(os.path.abspath(__file__))
SIZE = (52, 36)
CROPS = {"plains": (610, 436, 1026, 724), "swamp": (330, 150, 642, 366), "ash": (700, 80, 1012, 296)}


def save(im, name):
    im.resize((im.width * 2, im.height * 2), Image.NEAREST).save(os.path.join(OUT, name + ".png"), optimize=True)


for path, (name, box) in zip(sys.argv[1:], CROPS.items()):
    im = Image.open(path).convert("RGB").crop(box).resize(SIZE, Image.BOX)
    if name == "ash":  # 裂縫的火光縮小後變淡, 補回來
        im = Image.composite(Image.blend(im, Image.new("RGB", SIZE, (255, 106, 26)), 0.75), im, im.getchannel("R").point(lambda v: 255 if v > 122 else 0))
    im = ImageEnhance.Contrast(ImageEnhance.Brightness(im).enhance(1.15)).enhance(1.25).quantize(28, dither=Image.Dither.NONE)
    save(im.convert("RGB"), "thumb_" + name)

paper = Image.new("RGB", SIZE, (196, 164, 112))
d = ImageDraw.Draw(paper)
INK, MID = (84, 56, 34), (158, 124, 78)
for i in range(70):  # 紙上的斑點, 位置固定
    paper.putpixel((i * 29 % 52, (i * 17 + i // 5) % 36), (182, 148, 98) if i % 3 else (210, 180, 130))
d.rectangle((0, 0, 51, 35), outline=MID)
for x, y in ((10, 11), (16, 9), (37, 27), (43, 28)):  # 山
    d.line((x - 4, y + 4, x, y - 2, x + 4, y + 4), fill=INK)
    d.line((x + 1, y, x + 2, y + 3), fill=MID)
for x, y in ((27, 7), (31, 8), (9, 28), (13, 30)):  # 樹
    d.rectangle((x - 1, y - 3, x + 1, y - 1), fill=(98, 108, 58))
    paper.putpixel((x, y), INK)
path = [(5, 21), (13, 20), (20, 17), (27, 19), (34, 15), (41, 13)]
for a, b in zip(path, path[1:]):
    for k in range(0, 4, 2):
        paper.putpixel((round(a[0] + (b[0] - a[0]) * k / 4), round(a[1] + (b[1] - a[1]) * k / 4)), (150, 44, 30))
        paper.putpixel((round(a[0] + (b[0] - a[0]) * k / 4) + 1, round(a[1] + (b[1] - a[1]) * k / 4)), (150, 44, 30))
d.line((42, 9, 47, 14), fill=(170, 40, 28), width=2)
d.line((47, 9, 42, 14), fill=(170, 40, 28), width=2)
save(paper, "thumb_route")
