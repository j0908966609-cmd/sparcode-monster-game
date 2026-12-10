#!/usr/bin/env python3
"""畫巨獸的像素圖 (自己畫的, 不是素材包)。改完跑一次: python3 assets/beast/make_beast.py
輸出 beast.png: 身體 (0,0,144,80)、頭 (144,0,40,36)、腳 (144,40,14,22)、空塔位的石座 (160,40,14,10)、
休息時半閉眼的頭 (144,80,40,36)、受傷的裂痕兩層 (0,80,144,80) 和 (0,160,144,80, 疊在第一層上面)。
遊戲裡放大 3 倍畫 (view/beast.gd)。"""
import math, os, random
from PIL import Image

OUT = (26, 18, 14, 255)
SHELL_D, SHELL_M, SHELL_L, SHELL_H = (92, 62, 40, 255), (122, 88, 56, 255), (148, 112, 72, 255), (176, 140, 94, 255)
DECK_D, DECK_M, DECK_L = (134, 104, 66, 255), (158, 126, 82, 255), (178, 148, 100, 255)
MOSS_D, MOSS_M, MOSS_L = (70, 98, 48, 255), (96, 130, 58, 255), (128, 164, 76, 255)
SKIN_D, SKIN_M, SKIN_L = (64, 78, 58, 255), (90, 108, 78, 255), (120, 140, 100, 255)
STONE, STONE_L = (112, 108, 104, 255), (150, 146, 140, 255)
EYE, EYE_L, CLAW = (255, 212, 94, 255), (255, 240, 170, 255), (222, 210, 180, 255)

EMBER, EMBER_L = (214, 84, 40, 255), (255, 170, 80, 255)

img = Image.new("RGBA", (192, 240), (0, 0, 0, 0))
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

# ---- 頭: 朝右, 有角和眼睛。sleepy: 晚上趴著休息, 上眼皮蓋下來只剩一條縫 ----
def head(HX, HY, sleepy):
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
    if sleepy:
        for dx in range(5):
            for dy in range(3):
                px[HX + 22 + dx, HY + 12 + dy] = SKIN_L if dy < 2 else SKIN_D  # 眼皮
        px[HX + 25, HY + 15] = OUT
    outline(HX, HY, HX + 40, HY + 36)


head(144, 0, False)
head(144, 80, True)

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

# ---- 空塔位的石座: 一塊方的石板, 中間有插塔的凹槽 ----
PX, PY = 160, 40
STONE_D, STONE_H = (78, 76, 80, 255), (192, 188, 180, 255)
SLAB = [
    ".hhhhhhhhhh.",
    "hhhhhhhhhhhh",
    "hhhddddddhhh",
    "hhhddddddhhh",
    "hhhhllllhhhh",
    "llllllllllll",
    "ssssssssssss",
    ".ssssssssss.",
]
for y, row in enumerate(SLAB):
    for x, ch in enumerate(row):
        if ch != ".":
            px[PX + 1 + x, PY + 1 + y] = {"h": STONE_H, "l": STONE_L, "s": STONE, "d": STONE_D}[ch]
outline(PX, PY, PX + 14, PY + 10)


# ---- 受傷的裂痕: 兩層透明的圖疊在殼上。第一層 (血量 60% 以下) 幾道黑縫; 第二層 (30% 以下) 更多, 縫裡透紅 ----
def crack(oy, x, y, angle, length, glow):
    for i in range(length):
        angle += rnd.uniform(-0.7, 0.7)
        x += math.cos(angle)
        y += math.sin(angle) * 0.7
        ix, iy = round(x), round(y)
        if not (0 <= ix < 144 and 0 <= iy < 80) or math.hypot((ix - CX) / RX, (iy - CY) / RY) > 0.97:
            break
        px[ix, oy + iy] = OUT
        if glow and i % 3 != 2 and iy + 1 < 80:
            px[ix, oy + iy + 1] = EMBER_L if i % 4 == 0 else EMBER
        elif iy + 1 < 80 and rnd.random() < 0.5:
            px[ix, oy + iy + 1] = SHELL_D
        if i == length // 2 and length > 12:  # 分岔
            crack(oy, x, y, angle + rnd.choice((-1.0, 1.0)), length // 2, glow)


rnd = random.Random(11)
for a in (0.5, 1.7, 2.6, 3.6, 4.7, 5.6):  # 從殼的邊緣往裡裂 (避開正中間的塔位)
    crack(80, CX + math.cos(a) * RX * 0.95, CY + math.sin(a) * RY * 0.95, a + math.pi + rnd.uniform(-0.4, 0.4), 30, False)
for a in (1.2, 2.9, 4.4, 5.9, 0.1, 3.3):
    crack(160, CX + math.cos(a) * RX * 0.95, CY + math.sin(a) * RY * 0.95, a + math.pi + rnd.uniform(-0.4, 0.4), 30, True)
for a in (0.9, 2.0, 4.0, 5.0):  # 邊緣崩掉幾塊
    bx, by = round(CX + math.cos(a) * RX * 0.9), round(CY + math.sin(a) * RY * 0.9)
    for dx in range(-2, 3):
        for dy in range(-1, 2):
            if abs(dx) + abs(dy) < 3 and 0 <= bx + dx < 144 and 0 <= by + dy < 80:
                px[bx + dx, 160 + by + dy] = OUT if (dx + dy) % 2 else SHELL_D


img.save(os.path.join(os.path.dirname(os.path.abspath(__file__)), "beast.png"))
