#!/usr/bin/env python3
"""用巨獸的像素圖 (assets/beast/beast.png) 做遊戲圖示和啟動畫面。巨獸的圖改了就重跑一次:
    python3 assets/icon/make_icon.py [中文字型.ttf]
輸出 (都在這個資料夾):
    icon.png    1024x1024, 巨獸的頭。視窗、工作列、網頁分頁、Windows exe、mac app 的圖示都從這張縮 (project.godot 的 config/icon)
    splash.png  1280x800, 整隻巨獸加遊戲名稱。遊戲剛打開時的啟動畫面 (project.godot 的 boot_splash)
splash.png 的字要中文字型: 給 Noto Sans TC 的路徑才會重畫 (和 .github/workflows/play.yml 下載的是同一個檔); 沒給就只重畫 icon.png。"""
import os, sys
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
BEAST = Image.open(os.path.join(HERE, "..", "beast", "beast.png")).convert("RGBA")
BODY, HEAD, LEG = BEAST.crop((0, 0, 144, 80)), BEAST.crop((144, 0, 184, 36)), BEAST.crop((144, 40, 158, 62))
NIGHT_TOP, NIGHT_LOW = (44, 34, 72), (18, 13, 30)  # 夜晚的深紫藍, 和遊戲選單的底色同一個色系
BG = (20, 16, 28)  # 啟動畫面、網頁載入畫面的底色 (#14101c), 改這裡也要改 project.godot 和 web/shell.html
TITLE = "暗潮紀元"


def big(img, k):
    return img.resize((img.width * k, img.height * k), Image.NEAREST)


def icon():
    size, k = 256, 5  # 先照 256 排版, 最後整張放大 4 倍存成 1024 (mac 的圖示要到 1024, 從小圖放大會糊)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    back = Image.new("RGBA", (size, size))
    px = back.load()
    for y in range(size):
        t = y / (size - 1)
        c = tuple(round(NIGHT_TOP[i] + (NIGHT_LOW[i] - NIGHT_TOP[i]) * t) for i in range(3)) + (255,)
        for x in range(size):
            px[x, y] = c
    d = ImageDraw.Draw(back)
    d.ellipse((34, 26, 222, 214), fill=(70, 56, 104, 255))  # 頭後面一輪月亮, 小圖示時輪廓才分得出來
    d.ellipse((46, 38, 210, 202), fill=(88, 72, 124, 255))
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle((8, 8, size - 9, size - 9), radius=44, fill=255)
    out.paste(back, (0, 0), mask)
    head = big(HEAD, k)
    out.alpha_composite(head, ((size - head.width) // 2 + 4, (size - head.height) // 2 + 6))
    big(out, 4).save(os.path.join(HERE, "icon.png"), optimize=True)


def whole_beast(k):
    """照 view/draw.gd 的 beast() 拼: 先腳、再頭、最後身體 (座標是遊戲裡的除以 3)。"""
    out = Image.new("RGBA", (200, 84), (0, 0, 0, 0))
    ox, oy = 82, 42  # 巨獸中心在這張圖的哪裡
    for i in range(4):
        out.alpha_composite(LEG, (ox + round((-116 + i * 76 - 21) / 3), oy + 15))
    out.alpha_composite(HEAD, (ox + 40, oy - 21))
    out.alpha_composite(BODY, (ox - 80, oy - 42))
    return big(out, k)


def splash(font_path):
    w, h = 1280, 800
    out = Image.new("RGBA", (w, h), BG + (255,))
    d = ImageDraw.Draw(out)
    beast = whole_beast(4)
    bx, by = (w - beast.width) // 2 + 8, 170
    d.ellipse((bx + 40, by + beast.height - 44, bx + beast.width - 70, by + beast.height + 16), fill=(12, 9, 18, 255))  # 地上的影子
    out.alpha_composite(beast, (bx, by))
    font = ImageFont.truetype(font_path, 92)
    try:
        font.set_variation_by_axes([700])
    except OSError:
        pass  # 不是可變字型: 照原本的粗細
    box = d.textbbox((0, 0), TITLE, font=font)
    d.text(((w - (box[2] - box[0])) // 2 - box[0], 560 - box[1]), TITLE, font=font, fill=(244, 236, 216, 255))
    out.save(os.path.join(HERE, "splash.png"), optimize=True)


icon()
if len(sys.argv) > 1:
    splash(sys.argv[1])
else:
    print("沒給中文字型, 只重畫 icon.png (splash.png 沒動)")
