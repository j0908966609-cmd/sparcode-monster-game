#!/usr/bin/env python3
"""畫巨獸的像素圖 (自己畫的, 不是素材包)。改完跑一次: python3 assets/beast/make_beast.py
輸出 beast.png: 身體 (0,0,144,80)、頭 (144,0,40,36)、腳 (144,40,14,22)。遊戲裡放大 3 倍畫 (view/draw.gd)。"""
import math, os, random
from PIL import Image

OUT = (26, 18, 14, 255)
SHELL_D, SHELL_M, SHELL_L, SHELL_H = (92, 62, 40, 255), (122, 88, 56, 255), (148, 112, 72, 255), (176, 140, 94, 255)
DECK_D, DECK_M, DECK_L = (134, 104, 66, 255), (158, 126, 82, 255), (178, 148, 100, 255)
MOSS_D, MOSS_M, MOSS_L = (70, 98, 48, 255), (96, 130, 58, 255), (128, 164, 76, 255)
SKIN_D, SKIN_M, SKIN_L = (64, 78, 58, 255), (90, 108, 78, 255), (120, 140, 100, 255)
STONE, STONE_L = (112, 108, 104, 255), (150, 146, 140, 255)
EYE, EYE_L, CLAW = (255, 212, 94, 255), (255, 240, 170, 255), (222, 210, 180, 255)

img = Image.new("RGBA", (192, 80), (0, 0, 0, 0))
px = img.load()
rnd = random.Random(7)


def outline(x0, y0, x1, y1):
    """透明格子只要貼著有顏色的格子就描成深色邊。"""
    edge = []
    for y in range(y0, y1):
        for x in range(x0, x1):
            if px[x, y][3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if x0 <= nx < x1 and y0 <= ny < y1 and px[nx, ny][3] and px[nx, ny] != OUT:
                    edge.append((x, y))
                    break
    for x, y in edge:
        px[x, y] = OUT


# ---- 身體: 殼 + 背上的平台 + 尾巴 ----
CX, CY, RX, RY = 80, 42, 50, 31
for y in range(80):
    for x in range(144):
        d = math.hypot((x - CX) / RX, (y - CY) / RY)
        if d > 1.0:
            continue
        up = (CY - y) / RY  # 上面亮、下面暗
        if d > 0.88:
            c = SHELL_D if up < 0.35 else SHELL_M
        elif d > 0.62:
            c = SHELL_M if up < -0.1 else SHELL_L
            if up > 0.55 and (x + y) % 2 == 0:
                c = SHELL_H
        else:
            c = SHELL_L
        px[x, y] = c
# 殼上的接縫 (從中心往外的放射線) 和邊緣的骨突
for k in range(14):
    a = math.tau * k / 14 + 0.2
    for t in range(60, 100):
        x, y = round(CX + math.cos(a) * RX * t / 100), round(CY + math.sin(a) * RY * t / 100)
        if px[x, y][3]:
            px[x, y] = SHELL_D
    bx, by = round(CX + math.cos(a + 0.22) * RX * 0.93), round(CY + math.sin(a + 0.22) * RY * 0.93)
    for dx, dy in ((0, 0), (1, 0), (0, -1), (1, -1)):
        if 0 <= bx + dx < 144 and 0 <= by + dy < 80 and px[bx + dx, by + dy][3]:
            px[bx + dx, by + dy] = SHELL_H if dy else SHELL_L
# 背上的平台: 塔蓋在這上面 (塔位在中心 ±32, -15..+6 格內)
DX, DY, DRX, DRY = CX, CY - 4, 42, 23
for y in range(80):
    for x in range(144):
        d = math.hypot((x - DX) / DRX, (y - DY) / DRY)
        if d > 1.0:
            continue
        if d > 0.93:
            c = SHELL_D if y > DY else SHELL_M  # 平台邊緣的落差
        else:
            c = DECK_M
            n = rnd.random()
            if n < 0.10:
                c = DECK_L
            elif n < 0.18:
                c = DECK_D
        px[x, y] = c
# 青苔: 幾塊不規則的綠, 靠邊緣多、中間少 (中間要留給塔)
for _ in range(15):
    a, r = rnd.uniform(0, math.tau), rnd.uniform(0.55, 0.9)
    mx, my = DX + math.cos(a) * DRX * r, DY + math.sin(a) * DRY * r
    size = rnd.uniform(2.0, 4.5)
    for y in range(int(my - size - 1), int(my + size + 2)):
        for x in range(int(mx - size * 1.6 - 1), int(mx + size * 1.6 + 2)):
            if not (0 <= x < 144 and 0 <= y < 80):
                continue
            if math.hypot((x - DX) / DRX, (y - DY) / DRY) > 0.92:
                continue
            m = math.hypot((x - mx) / (size * 1.6), (y - my) / size)
            if m < 1.0 and rnd.random() > m * 0.5:
                px[x, y] = MOSS_L if (y < my - size * 0.3 and rnd.random() < 0.5) else (MOSS_D if y > my + size * 0.4 else MOSS_M)
# 平台上的小石頭
for _ in range(7):
    a, r = rnd.uniform(0, math.tau), rnd.uniform(0.2, 0.85)
    sx, sy = round(DX + math.cos(a) * DRX * r), round(DY + math.sin(a) * DRY * r)
    px[sx, sy], px[sx + 1, sy] = STONE_L, STONE
    px[sx, sy + 1] = STONE
# 尾巴: 往左越來越細, 尾端翹起來
for i in range(24):
    x = CX - RX + 4 - i
    thick = max(1, round(5 - i * 0.2))
    mid = CY + 2 - round((i / 24) ** 2 * 7)
    for y in range(mid - thick, mid + thick + 1):
        if 0 <= x < 144 and not px[x, y][3]:
            px[x, y] = SKIN_L if y < mid - thick + 2 else (SKIN_D if y > mid + thick - 2 else SKIN_M)
    if i % 5 == 2 and x >= 0:
        px[x, mid - thick - 1] = SHELL_H  # 尾巴上的骨刺
outline(0, 0, 144, 80)

# ---- 頭: 朝右, 有角和眼睛 ----
HX, HY = 144, 0
for y in range(36):
    for x in range(40):
        fx, fy = x - 17, y - 19
        d = math.hypot(fx / 15.0, fy / 13.0)
        snout = 14 <= x <= 36 and abs(fy - 2) <= 9 - max(0, x - 28) * 0.9
        if d <= 1.0 or snout:
            c = SKIN_M
            if fy < -5:
                c = SKIN_L
            elif fy > 6:
                c = SKIN_D
            px[HX + x, HY + y] = c
for i in range(14):  # 嘴的線
    px[HX + 22 + i, HY + 26 - (1 if i > 9 else 0)] = SKIN_D
for x, y in ((35, 17), (35, 18)):  # 鼻孔
    px[HX + x, HY + y] = OUT
for dy in range(5):  # 眼睛
    for dx in range(5):
        if (dx, dy) in ((0, 0), (4, 0), (0, 4), (4, 4)):
            continue
        px[HX + 22 + dx, HY + 12 + dy] = EYE
px[HX + 23, HY + 13] = EYE_L
for dy in range(3):
    px[HX + 25, HY + 13 + dy] = OUT  # 直的瞳孔
for i in range(8):  # 兩支角, 往後彎
    for hx0 in (9, 17):
        x, y = hx0 - i // 3, 8 - i
        if y >= 0:
            px[HX + x, HY + y] = CLAW
            if i < 5:
                px[HX + x + 1, HY + y] = SHELL_H
for k in range(4):  # 後腦的鱗片
    px[HX + 6 + k * 2, HY + 14 + k * 3] = SKIN_D
    px[HX + 7 + k * 2, HY + 14 + k * 3] = SKIN_D
outline(HX, HY, HX + 40, HY + 36)

# ---- 腳: 一根粗短的腿, 底下三個爪 ----
LX, LY = 144, 40
for y in range(1, 19):
    for x in range(1, 13):
        if y < 3 and (x < 2 or x > 11):
            continue
        px[LX + x, LY + y] = SKIN_L if x < 4 else (SKIN_D if x > 9 or y > 15 else SKIN_M)
for y in (6, 11):  # 皮膚的皺褶
    for x in range(3, 10):
        px[LX + x, LY + y] = SKIN_D
for cx in (2, 6, 10):  # 爪
    px[LX + cx, LY + 19], px[LX + cx + 1, LY + 19] = CLAW, CLAW
    px[LX + cx, LY + 20] = CLAW
outline(LX, LY, LX + 14, LY + 22)

img.save(os.path.join(os.path.dirname(os.path.abspath(__file__)), "beast.png"))
