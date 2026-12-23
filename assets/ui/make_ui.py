# 介面圖: 把沙子軒的 Codex 畫的 #343 原圖 (16×16、48×48…) 放大 2 倍存進 assets/ui, 再拼出打勾框和滑桿的把手。
# 用法: python assets/ui/make_ui.py <放原圖的資料夾, 例如 art_drafts/codex_ui_2026-12-16/pixel>
import os
import sys
from PIL import Image

SRC, OUT = sys.argv[1], os.path.dirname(os.path.abspath(__file__))
USED = ["ui_panel", "ui_panel_gold", "ui_button", "ui_button_down", "ui_bar_boss", "ui_banner", "icon_sun", "icon_moon", "icon_pin", "icon_wagon"]


def load(name):
    return Image.open(os.path.join(SRC, name + ".png")).convert("RGBA")


def save(im, name):
    im.resize((im.width * 2, im.height * 2), Image.NEAREST).save(os.path.join(OUT, name + ".png"))


for n in USED:
    save(load(n), n)

# 打勾框: 物品格的四個角縮成 14×14, 開的時候把勾放中間 (勾會超出框一點, 一眼看得出開了)
slot, half = load("ui_slot"), 7
box = Image.new("RGBA", (16, 16))
for x in (0, 1):
    for y in (0, 1):
        part = slot.crop((x * (24 - half), y * (24 - half), x * (24 - half) + half, y * (24 - half) + half))
        box.paste(part, (1 + x * half, 1 + y * half))
save(box, "ui_check_off")
on = box.copy()
on.alpha_composite(load("icon_check"))
save(on, "ui_check_on")

# 滑桿的把手: 8×11 的銅塊, 顏色從金邊面板的角取
EDGE, DARK, MID, LIGHT = (26, 20, 32, 255), (117, 80, 58, 255), (176, 122, 62, 255), (224, 168, 78, 255)
knob = Image.new("RGBA", (8, 11), EDGE)
for y in range(1, 10):
    for x in range(1, 7):
        knob.putpixel((x, y), LIGHT if y == 1 or x == 1 else DARK if y == 9 or x == 6 else MID)
for x, y in ((0, 0), (7, 0), (0, 10), (7, 10)):
    knob.putpixel((x, y), (0, 0, 0, 0))
save(knob, "ui_knob")
