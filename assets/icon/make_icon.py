#!/usr/bin/env python3
"""用 Lv5 戰車的像素圖 (assets/beast/wagon_lv5.png) 做遊戲圖示和啟動畫面。戰車的圖改了就重跑一次:
    python3 assets/icon/make_icon.py [中文字型.ttf]
輸出 (都在這個資料夾):
    icon.png    1024x1024, 夜空月亮前的戰車。視窗、工作列、網頁分頁、Windows exe、mac app 的圖示都從這張縮 (project.godot 的 config/icon)
    splash.png  1280x800, 戰車加遊戲名稱。遊戲剛打開時的啟動畫面 (project.godot 的 boot_splash)
splash.png 的字要中文字型: 給 Noto Sans TC 的路徑才會重畫 (和 .github/workflows/play.yml 下載的是同一個檔); 沒給就只重畫 icon.png。"""
import os, sys
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
WAGON = Image.open(os.path.join(HERE, "..", "beast", "wagon_lv5.png")).convert("RGBA")  # 304x128, 車頭朝右
def trim_rim(img, rim=(179, 173, 175)):
    """去背留下的淺灰外圈: 貼著透明處的這個顏色拿掉 (同色的鐵件亮面在裡面, 不受影響)。深色底上才看得出來, 遊戲裡的圖不改"""
    out = img.copy()
    src, px = img.load(), out.load()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            if src[x, y][3] and src[x, y][:3] == rim and any(
                not (0 <= x + dx < w and 0 <= y + dy < h) or src[x + dx, y + dy][3] == 0 for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                px[x, y] = (0, 0, 0, 0)
    return out


WAGON = trim_rim(WAGON)
WAGON = WAGON.crop(WAGON.getbbox())  # 去掉透明的邊
NIGHT_TOP, NIGHT_LOW = (44, 34, 72), (18, 13, 30)  # 夜晚的深紫藍, 和遊戲選單的底色同一個色系
BG = (20, 16, 28)  # 啟動畫面、網頁載入畫面的底色 (#14101c), 改這裡也要改 project.godot 和 web/shell.html
TITLE = "暗潮紀元"


def big(img, k):
    return img.resize((img.width * k, img.height * k), Image.NEAREST)


def icon():
    size = 256  # 底先照 256 排版, 放大 4 倍成 1024 (mac 的圖示要到 1024) 再放戰車; 戰車放大 3 倍, 像素才整齊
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
    out = big(out, 4)
    wagon = big(WAGON, 3)
    shadow = Image.new("RGBA", out.size, (0, 0, 0, 0))
    y = (out.height - wagon.height) // 2 + 40
    ImageDraw.Draw(shadow).ellipse((150, y + wagon.height - 60, out.width - 150, y + wagon.height + 30), fill=(10, 7, 16, 150))  # 地上的影子
    out.alpha_composite(Image.composite(shadow, Image.new("RGBA", out.size, (0, 0, 0, 0)), big(mask, 4)))
    out.alpha_composite(wagon, ((out.width - wagon.width) // 2, y))
    out.save(os.path.join(HERE, "icon.png"), optimize=True)


def splash(font_path):
    w, h = 1280, 800
    out = Image.new("RGBA", (w, h), BG + (255,))
    d = ImageDraw.Draw(out)
    wagon = big(WAGON, 3)
    bx, by = (w - wagon.width) // 2, 150
    d.ellipse((bx + 40, by + wagon.height - 40, bx + wagon.width - 40, by + wagon.height + 20), fill=(12, 9, 18, 255))  # 地上的影子
    out.alpha_composite(wagon, (bx, by))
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
