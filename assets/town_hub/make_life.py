# 王城會動的東西: 溪水、水車、煙、鳥、居民。用法 (在專案資料夾): python assets/town_hub/make_life.py      要 Pillow、numpy
# 只讀這個資料夾裡 make_town.py 做好的 hub_*.png (不改它們), 所以底圖換了要重跑、重看水的範圍和水車的位置。
# 每張都是一格一格排好的動畫, 畫面上一格 = 底圖一格; 怎麼切、放哪裡寫在 view/town_life.gd (同名的常數要一致)。
import os
import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
rgba = lambda name: np.asarray(Image.open(HERE + name + '.png').convert('RGBA')).astype(int)

def sheet(frames, cols, name):
    """一樣大的格子排成一張"""
    h, w = frames[0].shape[:2]
    out = np.zeros((h * -(-len(frames) // cols), w * cols, 4), np.uint8)
    for i, f in enumerate(frames):
        out[i // cols * h:(i // cols + 1) * h, i % cols * w:(i % cols + 1) * w] = f
    out[out[..., 3] == 0] = 0
    Image.fromarray(out, 'RGBA').save(HERE + name + '.png')
    print('%-14s %d 格, 每格 %d×%d, 一排 %d 格' % (name, len(frames), w, h, cols))

# ---- 水 ----
FOAM, LIGHT, SOFT, WATER, DEEP = (171, 177, 171), (142, 145, 137), (127, 133, 125), (110, 119, 115), (99, 107, 107)
WET = [FOAM, LIGHT, SOFT, WATER, (153, 159, 152), (197, 201, 192)]  # 底圖上水的顏色 (整套只有 160 色, 直接對色)
SHADE = [(95, 88, 95), (84, 80, 90), (104, 94, 98)]  # 岸邊的暗水: 石頭也用這幾色, 所以只留不動
# 溪的中線 (x, y, 半寬), 從上游往下游量; 中間斷開的地方是石頭、橋、路
CREEK = [
    [(624, 179, 4), (613, 182, 6), (611, 186, 6), (615, 191, 6), (618, 196, 6), (615, 201, 6), (609, 206, 5), (604, 209, 3)],
    [(584, 221, 3), (568, 232, 4), (547, 240, 6), (527, 243, 6), (513, 247, 6), (500, 255, 5)],
    [(472, 266, 7), (466, 272, 7), (456, 282, 6), (462, 290, 6), (473, 298, 6), (470, 306, 7), (456, 315, 5)],
    [(455, 331, 6), (440, 341, 8), (430, 352, 9), (428, 359, 9), (440, 364, 8)],
    [(449, 371, 8), (470, 381, 9), (493, 388, 9), (517, 394, 10), (550, 399, 9)],
]
THIN = [(609, 206, 2), (604, 209, 2), (594, 214, 2), (584, 221, 2), (575, 227, 2), (568, 232, 2)]  # 兩段溪中間那截細流: 底圖畫成青灰的石溝, 補上水才接得起來
CREEK_AT = (420, 176, 628, 400)  # hub_water 的一格蓋住底圖的這一塊
CREEK_FRAMES = 24  # 亮紋每格往下游走一個像素, 走 24 個像素剛好接回開頭

def along(line, xx, yy):
    """每個像素: 離中線多遠 (帶正負)、順流走了多遠、在不在河道裡"""
    best = np.full(xx.shape, 1e9)
    side, flow, inside, walked = np.zeros(xx.shape), np.zeros(xx.shape), np.zeros(xx.shape, bool), 0.0
    for (x0, y0, r0), (x1, y1, r1) in zip(line, line[1:]):
        dx, dy = x1 - x0, y1 - y0
        n = np.hypot(dx, dy)
        t = np.clip(((xx - x0) * dx + (yy - y0) * dy) / n ** 2, 0, 1)
        far = np.hypot(xx - x0 - t * dx, yy - y0 - t * dy)
        near = far < best
        best[near] = far[near]
        side[near] = (((xx - x0) * dy - (yy - y0) * dx) / n)[near]
        flow[near] = (walked + t * n)[near]
        inside |= far <= r0 + (r1 - r0) * t
        walked += n
    return side, flow, inside

def is_in(a, colors):
    return np.any([(a[..., :3] == c).all(-1) for c in colors], 0)

def streaks(period, seed):
    """順流的波紋: [第幾道水][流到哪] -> 顏色。每片一兩道寬、長短不一, 外圈淡、中間亮, 位置錯開才不會排成橫條"""
    rng = np.random.default_rng(seed)
    table = np.full((32, period, 3), WATER)
    for lane in range(0, 32, 2):  # 暗的流痕
        at = rng.integers(period)
        for k in range(rng.integers(period // 6, period // 3)):
            table[lane, (at + k) % period] = DEEP
    for lane in range(32):
        at = lane * 11 + rng.integers(4)
        for n in range(max(1, period // 12)):
            start, long = at + n * period // 2 + rng.integers(4), rng.integers(4, 8)
            for k in range(long):
                table[lane, (start + k) % period] = SOFT if k in (0, long - 1) else LIGHT
                if 1 < k < long - 1:
                    table[(lane + 1) % 32, (start + k) % period] = LIGHT if k == 2 else SOFT
            if (lane + n) % 2:
                for k in range(1, rng.integers(3, 5)):
                    table[lane, (start + k) % period] = FOAM
    return table

def creek():
    base = rgba('hub_backdrop')
    yy, xx = np.mgrid[0:400, 0:640]
    table = streaks(CREEK_FRAMES, 5)
    frames = [np.zeros((400, 640, 4), int) for _ in range(CREEK_FRAMES)]
    for i, line in enumerate(CREEK):
        side, flow, inside = along(line, xx, yy)
        wet = is_in(base, WET) & inside
        lane = np.round(side).astype(int) + 8 + i * 5
        for f, out in enumerate(frames):
            out[wet, :3] = table[lane[wet] % 32, (np.floor(flow[wet]).astype(int) - f) % CREEK_FRAMES]
            out[wet, 3] = 255
            still = is_in(base, SHADE) & inside & (abs(side) <= 2.5)  # 河中間的暗水: 照原樣, 冬天才不會被雪蓋斷
            out[still, :3] = base[still, :3]
            out[still, 3] = 255
    side, flow, inside = along(THIN, xx, yy)
    wet = inside & (base[..., 2] >= base[..., 0] - 8) & (frames[0][..., 3] == 0)
    for f, out in enumerate(frames):
        out[wet, :3] = table[np.round(side[wet]).astype(int) + 8, (np.floor(flow[wet]).astype(int) - f) % CREEK_FRAMES]
        out[wet, 3] = 255
    x0, y0, x1, y1 = CREEK_AT
    sheet([f[y0:y1, x0:x1] for f in frames], 6, 'hub_water')

# ---- 水車 (伐木場滿級才有) ----
WHEEL_AT = (530, 186, 620, 246)  # hub_wheel 的一格蓋住底圖的這一塊 (輪子、引水槽、底下的水花)
WHEEL_FRAMES = 8  # 一格轉 45/8 度; 8 根輻條、16 片葉板, 所以 8 格剛好接回開頭
HUB, RX, RY, DEPTH = (554.0, 223.5), 13.5, 18.5, 9  # 正面那圈的圓心、半寬、半高; 後面那圈往左 DEPTH 格
DRAWN = (216.5, 19.5)  # 底圖上原本那個輪子的圓心高度、半高: 比引水槽還高, 水澆不到頂上, 所以往下移, 露出來的地方補成棚子裡的暗處
WOOD = [(38, 29, 26), (56, 38, 26), (78, 53, 34), (101, 67, 38), (130, 85, 46), (166, 110, 58), (202, 146, 82)]  # 暗到亮

def wheel():
    x0, y0, x1, y1 = WHEEL_AT
    yy, xx = np.mgrid[y0:y1, x0:x1]
    mill = np.zeros((400, 640, 4), int)
    yard = rgba('hub_lumberyard_lv3')
    top, left = 249 - yard.shape[0], 518 - yard.shape[1] // 2
    mill[top:249, left:left + yard.shape[1]] = yard
    mill = mill[y0:y1, x0:x1]
    cx, cy = HUB
    u, v = (xx + 0.5 - cx) / RX, (yy + 0.5 - cy) / RY
    r = np.hypot(u, v)
    half = np.sqrt(np.clip(1 - v ** 2, 0, None))
    face = r <= 1
    drum = (abs(v) <= 1) & ~face & (u < 0) & (xx + 0.5 >= cx - DEPTH - half * RX)
    v0 = (yy + 0.5 - DRAWN[0]) / DRAWN[1]
    bare = (abs(v0) <= 1.06) & (xx + 0.5 >= cx - DEPTH - 1 - np.sqrt(np.clip(1.12 - v0 ** 2, 0, None)) * RX) & (xx + 0.5 <= cx + 1 + np.sqrt(np.clip(1.12 - v0 ** 2, 0, None)) * RX) & (yy < 232)
    trough = is_in(mill, WET + SHADE) & (xx >= 565) & (yy < 208) & (yy > 208 - (xx - 565) * 0.28 - 8.5)
    level = 202.3 - 0.27 * (xx - 573)  # 槽裡的水面: 從上游的溪一路斜下來
    trough |= (abs(yy - level) <= 1) & (xx >= 565) & (xx <= 616) & ~np.isin(xx, [582, 592, 602])  # 空著的是架在槽上的橫木
    chute = (xx >= 553) & (xx <= 573) & (yy >= 201) & (yy <= 204)  # 槽往左接一段平的, 伸到輪子頂上
    trough = trough & (xx > 573) | chute & (yy >= 202) & (yy <= 203)
    # 澆在頂上的水: 順著左邊的葉板帶下去, 到底下流進溪裡。across: 在葉板的第幾格 (0 靠正面), down_by: 沿著輪子走了多遠
    across, down_by = cx - half * RX - (xx + 0.5), np.arcsin(np.clip(v, -1, 1)) * RY + 30
    ragged = np.array([0, 1, 1, 0, 1, 0, 0, 1])[yy % 8]
    fall = drum & (across >= 1 + ragged) & (across <= 7 - ragged - (v > 0.5))
    lip = (xx >= 549) & (xx <= 552) & (yy >= 202 + (552 - xx) // 2) & (yy <= 206)  # 離開槽口、還沒碰到葉板的那一小段
    pool = is_in(mill, WET) & (yy >= 233) & ~face & ~drum
    flat, down = streaks(8, 2), streaks(24, 9)
    grit = np.random.default_rng(4).random((32, 90))
    frames = []
    for f in range(WHEEL_FRAMES):
        out = np.zeros(mill.shape, int)
        def put(where, color):
            out[where, :3] = color
            out[where, 3] = 255
        turn = f / WHEEL_FRAMES * np.pi / 4
        put(bare, WOOD[1])  # 棚子裡的木板牆
        put(bare & ((xx % 5 == 0) | (yy < 200) | (grit[xx % 32, yy % 90] < 0.12)), WOOD[0])
        # 側邊的葉板: 看 y 就知道在輪子的哪個角度, 每片上緣一條亮邊、底下一條影子
        angle = np.pi - np.arcsin(np.clip(v, -1, 1)) + turn
        part = angle / (np.pi / 8)
        above = (np.pi - np.arcsin(np.clip(v - 1 / RY, -1, 1)) + turn) / (np.pi / 8)
        below = (np.pi - np.arcsin(np.clip(v + 1 / RY, -1, 1)) + turn) / (np.pi / 8)
        lit = np.where(v < -0.55, 3, np.where(v < 0.25, 4, np.where(v < 0.62, 3, 2)))  # 夕陽在左邊
        edge, under = np.floor(part) != np.floor(above), np.floor(part) != np.floor(below)
        board = np.floor(part).astype(int) % 2  # 轉一輪是兩片葉板, 所以木紋每兩片一樣才接得回來
        grain = (grit[(board * 9 + np.floor(part % 1 * 3).astype(int)) % 32, xx % 90] < 0.24).astype(int) + board
        for tone in range(7):
            put(drum & (np.clip(np.where(edge, lit + 2, np.where(under, lit - 2, lit - grain * (lit > 2))), 0, 6) == tone), WOOD[tone])
        put(drum & (xx + 0.5 < cx - DEPTH - half * RX + 1) & ~edge, WOOD[1])
        # 正面: 裡面是暗的, 隱約看得到後面那圈的輻條
        put(face, WOOD[0])
        def spokes(ox, tones, wide):
            for k in range(8):
                a = k * np.pi / 4 - turn
                ex, ey = np.cos(a) * RX * 0.86, np.sin(a) * RY * 0.86
                n = int(max(abs(ex), abs(ey)) * 2) + 1
                steep = abs(ey) > abs(ex)
                for t in range(n + 1):
                    px, py = int(np.floor(cx + ox + ex * t / n)), int(np.floor(cy + ey * t / n))
                    for w in range(wide):
                        qx, qy = (px + w, py) if steep else (px, py + w)
                        if y0 <= qy < y1 and x0 <= qx < x1 and face[qy - y0, qx - x0]:
                            out[qy - y0, qx - x0, :3] = WOOD[tones[w]]
        spokes(-5, [1], 1)
        spokes(0, [4, 2], 2)
        rim = face & (r > 0.80)
        around = np.arctan2(v, u) + turn
        joint = np.abs((around / (np.pi / 4) + 0.5) % 1 - 0.5) * r * 14 < 0.9
        bright = np.where(u + v * 0.5 < -0.55, 4, np.where(u - v * 0.3 > 0.5, 2, 3))
        bright = bright - (grit[(np.floor(around * 8 * 8 / np.pi).astype(int)) % 16, (r > 0.9).astype(int)] < 0.3)
        for tone in range(7):
            put(rim & (bright - (r > 0.93) * (u > -0.3) + (r > 0.93) * (u < -0.3) == tone), WOOD[tone])
        put(rim & joint, WOOD[5])  # 輻條穿出來的榫頭
        put(face & (r > 0.76) & (r <= 0.80), WOOD[1])
        hub = np.hypot(xx + 0.5 - cx, yy + 0.5 - cy)
        put(hub < 3.2, WOOD[2])
        put(hub < 2.3, WOOD[4])
        put((xx == int(cx) - 1) & (yy == int(cy) - 1), WOOD[6])
        # 槽裡的水往左流到輪子頂上, 澆在葉板上, 輪子跟著轉, 水在底下流進溪裡
        put(chute, WOOD[2])
        put(chute & (yy == 204), WOOD[4])
        put(chute & (yy == 204) & (xx % 7 == 2), WOOD[2])
        put(trough, 0)
        out[trough, :3] = flat[(yy[trough] * 3) % 32, (-xx[trough] - f) % 8]
        wash = fall & ~under  # 每片葉板底下露一條暗的, 看得出水是一階一階被帶下去
        put(wash, 0)
        out[wash, :3] = down[(np.round(across[wash]).astype(int) * 5 + 40) % 32, (np.floor(down_by[wash]).astype(int) - f * 3) % 24]
        put(fall & edge, FOAM)
        put(lip, 0)
        out[lip, :3] = down[(yy[lip] * 5) % 32, (-xx[lip] - f * 3) % 24]
        put(pool, 0)
        out[pool, :3] = flat[(yy[pool] * 7) % 32, (-xx[pool] - f) % 8]
        # 水花: 幾顆水珠照拋物線彈開, 每顆錯開
        rng = np.random.default_rng(11)
        for sx, sy, count, wide, high in ((548, 205, 5, 5, 4), (546, 241, 9, 9, 6)):
            for k in range(count):
                go = (f / 8 + rng.random()) % 1
                px = int(round(sx + (rng.random() * 2 - 1) * wide * go))
                py = int(round(sy - high * (0.5 + rng.random() * 0.5) * 4 * go * (1 - go)))
                put((xx == px) & (yy == py), FOAM if k % 2 else LIGHT)
        swell = np.array([0, 1, 1, 2, 2, 1, 1, 0])[(xx + f + 3) % 8]
        froth = (abs(xx - 546) <= 7) & (yy <= 242) & (yy >= 242 - np.clip(3 - abs(xx - 546) // 3, 0, 3) + swell // 2)
        put(froth, LIGHT)
        put(froth & (np.array([1, 1, 0, 0, 1, 0, 0, 0])[(abs(xx - 546) - f + yy * 3) % 8] == 1), FOAM)
        frames.append(out)
    for f in frames:  # 只有水珠會跳出輪廓
        assert (f[face | drum, 3] == 255).all()
    sheet(frames, 4, 'hub_wheel')
    sheet([f * is_in(f, [FOAM, LIGHT, SOFT, WATER, DEEP])[..., None] for f in frames], 4, 'hub_wheel_water')  # 只有水: 冬天染成和溪一樣深

# ---- 煙 ----
SMOKE_FRAMES = 48  # 一口煙從煙囪口飄到散掉剛好一輪
PALE, HAZE, DUSK = (226, 190, 166), (178, 160, 162), (132, 120, 134)  # 夕陽照到的左上緣、中間、背光的右下

def smoke(name, w, h, puffs, size):
    """煙囪口在 (6, h - 1)。每口煙是幾個小圓湊成的一團, 越高越大、越淡、越往右 (風), 最後碎掉"""
    yy, xx = np.mgrid[0:h, 0:w] + 0.5
    rng = np.random.default_rng(7)
    parts = [[(rng.random() * 6.28, 0.35 + rng.random() * 0.5, 0.5 + rng.random() * 0.4, rng.choice([-1, 1]) * (1 + rng.random())) for _ in range(6)] for _ in range(puffs)]
    frames = []
    for f in range(SMOKE_FRAMES):
        fade = np.full((h, w), 2.0)  # 蓋到這一格的煙裡最年輕的那口幾歲
        for k in range(puffs):
            age = (f / SMOKE_FRAMES + k / puffs) % 1
            x = 6 + (w - 6 - size * 1.3) * age ** 1.5 + np.sin(age * 7 + k * 2.4) * 1.3 * age
            y = h - 1 - (h - size * 1.1) * age ** 0.85
            r = 1.1 + size * age ** 0.75
            for turn, far, big, spin in parts[k]:
                a = turn + spin * age * 2.2
                lobe = r * big * (1 - max(0, age - 0.62) * 1.9)
                hit = np.hypot(xx - x - np.cos(a) * r * far, (yy - y - np.sin(a) * r * far * 0.8) * 1.1) < lobe
                fade = np.where(hit, np.minimum(fade, age), fade)
        body = fade < 2
        lift = lambda dx, dy: np.pad(body, 2)[2 + dy:2 + dy + h, 2 + dx:2 + dx + w]
        out = np.zeros((h, w, 4), int)
        out[body, :3] = HAZE
        out[body & (~lift(1, 1) | ~lift(1, 0) & ~lift(2, 1)), :3] = DUSK
        out[body & (~lift(-1, -1) | ~lift(-1, 0)), :3] = PALE
        out[..., 3] = np.where(body, np.select([fade < 0.18, fade < 0.36, fade < 0.55, fade < 0.75], [190, 150, 108, 70], 38), 0)
        frames.append(out)
    sheet(frames, 12, name)

# ---- 鳥 ----
# 素材包的烏鴉 (tiny_creatures) 只有展翅、停著兩格, 而且一隻快跟這裡的人一樣高, 所以照同樣的黑褐色另外畫小隻的。
# k 身體、m 翅膀背光、l 夕陽照到的邊、o 嘴
INKS = {'k': (43, 33, 41), 'm': (74, 57, 66), 'l': (150, 104, 84), 'o': (204, 142, 72)}
BIG = ["""
....l........
....kl.l.....
....mk.kl....
.....mkkk....
.....mkkk....
k....kkkkkkl.
kkkkkkkkkkkko
....kkkkk....
.............
.............
""", """
.............
..l..........
..kkl..ll....
...mkk.kkl...
....mkkkk....
k....kkkkkkl.
kkkkkkkkkkkko
....kkkkk....
.............
.............
""", """
.............
.............
.............
.lll.........
.kkkkkl..ll..
k.mmkkkkkkkl.
kkkkkkkkkkkko
....kkkkk....
.............
.............
""", """
.............
.............
.............
.............
.............
k...lllkkkkl.
kkkkkkkkkkkko
...kmkkkk....
...mkkk......
..mkkk.......
""", """
.............
.............
.............
.............
.............
k....llkkkkl.
kkkkkkkkkkkko
....kmkkk....
.....mkk.....
.....mkk.....
""", """
.............
.............
.............
.............
...lll.......
k.kkkkkkkkkl.
kkkkmkkkkkkko
...mkkkkk....
..mk.........
.............
""", """
.............
.............
.............
.............
llll.....ll..
kkkkkkkkkkkl.
k.mmkkkkkkkko
....kkkkk....
.............
.............
"""]  # 0～5 拍一下翅膀, 6 滑翔
SMALL = ["""
..l....
..kl...
..mkk..
kkkkkko
.kkkk..
.......
""", """
.......
.lk....
..kkl..
kkkkkko
.kkkk..
.......
""", """
.......
.......
.llk...
kkkkkko
.kkkk..
.......
""", """
.......
.......
...l...
kkkkkko
.mkkk..
..mk...
""", """
.......
.......
...l...
kkkkkko
.kmkk..
...k...
""", """
.......
.......
..ll...
kkkkkko
.mkkk..
.m.....
""", """
.......
.......
ll..l..
kkkkkko
..kkk..
.......
"""]
PERCH = ["""
.......
...ll..
...kkko
..lkk..
.lkkk..
.kmkk..
kk.o...
""", """
.......
.......
.......
..lll..
.lkkkk.
.kmkkko
kk.o...
""", """
.......
...ll..
..okkk.
..lkk..
.lkkk..
.kmkk..
kk.o...
"""]  # 站著、低頭啄、回頭看

def ink(text):
    rows = text.strip('\n').split('\n')
    out = np.zeros((len(rows), len(rows[0]), 4), int)
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c != '.':
                out[y, x] = (*INKS[c], 255)
    return out

# ---- 居民 ----
# 頭從遊戲裡同一個人的圖 (assets/v2) 縮下來, 身體手腳照關節重畫: 原圖只有走路, 沒有敲打、扛東西、爬梯子的動作。
SIZES = [15, 13, 11, 9, 7]  # 從近到遠五種身高 (含頭, 不含外框); 每種各畫一次, 所以每一格都和底圖一樣大, 不是縮放
SKIN = (224, 168, 112)
OUTLINE = (46, 33, 32)
# 頭在原圖的框 (x0, y0, x1, y1)、上衣、褲子、鞋、圍裙或背帶、揮動的工具
FOLK = [
    ('npc_villager', (4, 0, 28, 20), (206, 186, 152), (112, 78, 46), (66, 42, 30), (140, 92, 54), 'pick'),
    ('npc_villager', (4, 0, 28, 20), (108, 122, 138), (84, 68, 62), (58, 40, 32), (72, 82, 98), 'pick'),
    ('npc_wanderer', (5, 0, 30, 20), (156, 104, 62), (92, 78, 56), (72, 46, 32), (124, 80, 48), 'pick'),
    ('npc_soldier', (3, 0, 25, 20), (94, 108, 74), (92, 64, 44), (74, 48, 34), (150, 128, 92), 'pick'),
    ('npc_trapper', (9, 1, 26, 18), (150, 118, 74), (96, 72, 46), (72, 48, 32), (88, 98, 52), 'pick'),
    ('npc_herbalist', (3, 0, 27, 20), (88, 104, 52), (110, 76, 54), (72, 46, 34), (176, 128, 90), 'pick'),
    ('npc_veteran', (6, 0, 28, 22), (124, 140, 134), (94, 66, 46), (72, 48, 34), (98, 78, 50), 'pick'),
    ('worker_farmer', (4, 3, 27, 21), (118, 128, 62), (70, 94, 82), (96, 62, 38), (92, 98, 50), 'hoe'),
    ('worker_miner', (9, 5, 28, 24), (206, 190, 160), (108, 74, 46), (62, 42, 32), (92, 60, 42), 'pick'),
    ('worker_craftsman', (5, 0, 25, 20), (208, 190, 158), (88, 60, 42), (70, 46, 34), (126, 80, 52), 'pick'),
    ('worker_lumberjack', (9, 3, 26, 21), (114, 124, 66), (98, 66, 40), (72, 46, 32), (92, 62, 40), 'axe'),
    ('worker_quarryman', (7, 5, 24, 22), (122, 142, 122), (112, 112, 104), (74, 48, 34), (92, 64, 46), 'pick'),
]
STEEL, HANDLE, LOG, BARK = (164, 168, 164), (136, 92, 52), (206, 156, 92), (116, 76, 44)

def head(name, box, tall, back):
    """tall 格高的頭 (臉朝右); back: 從後面看, 臉換成頭髮或帽子的顏色"""
    im = Image.open(HERE + '../v2/' + name + '.png').convert('RGBA').crop((0, 0, 32, 48)).crop(box)
    a = np.asarray(im).astype(float)
    dark = (a[..., :3].sum(-1) < 150) & (a[..., 3] > 0)  # 原圖的深色外框先拿掉, 縮小後才不會糊成一團黑
    a[dark, 3] = 0
    wide = max(3, round(tall * (box[2] - box[0]) / (box[3] - box[1])))
    pre = a[..., :3] * (a[..., 3:] / 255)
    big = Image.fromarray(np.dstack([pre, a[..., 3]]).astype(np.uint8), 'RGBA').resize((wide * 4, tall * 4), Image.BOX)
    b = np.asarray(big).astype(float).reshape(tall, 4, wide, 4, 4).mean((1, 3))
    on = b[..., 3] > 95
    rgb = b[..., :3] / np.maximum(b[..., 3:] / 255, 0.01)
    rgb = np.clip((rgb - 110) * 1.12 + 112, 0, 255)
    skin = on & (rgb[..., 0] > 165) & (rgb[..., 0] - rgb[..., 2] > 62) & (rgb[..., 1] > 105)
    if back and skin.any():
        rgb[skin] = rgb[on & ~skin].mean(0) * 0.85 if (on & ~skin).any() else (90, 64, 44)
    if not back and 'wanderer' not in name:  # 縮小後臉只剩一條線: 補回一小塊臉和一格眼睛 (兜帽的人本來就看不到臉)
        yy, xx = np.mgrid[0:tall, 0:wide]
        rgb[on & (yy >= tall * 0.48) & (yy < tall * 0.85) & (xx >= wide * 0.55)] = SKIN
        if tall >= 5:
            rgb[int(tall * 0.55), wide - 2] = OUTLINE
    return np.dstack([rgb, on * 255])

def figure(who, size, pose):
    """一格: 關節用身高當單位 (x 往臉的方向、y 往上, 腳底是 0)"""
    name, box, shirt, trousers, boots, apron, tool = FOLK[who]
    w, h = size * 2 + 8, size * 2 + 6
    ox, oy = w // 2, h - 3  # 腳底正中間
    yy, xx = np.mgrid[0:h, 0:w]
    out = np.zeros((h, w, 4), int)
    pt = lambda p: np.array([ox + p[0] * size - 0.5, oy - p[1] * size - 0.5])
    def limb(a, b, thick, color):
        a, b = pt(a), pt(b)
        d = b - a
        n = max((d ** 2).sum(), 1e-6)
        t = np.clip(((xx - a[0]) * d[0] + (yy - a[1]) * d[1]) / n, 0, 1)
        far = np.hypot(xx - a[0] - t * d[0], yy - a[1] - t * d[1])
        hit = far <= max(thick * size / 2, 0.55)
        out[hit, :3] = color
        out[hit, 3] = 255
    def dot(p, color, big=1):
        q = np.round(pt(p) + (0 if big % 2 else 0.5)).astype(int)
        y, x = slice(max(0, q[1] - big // 2), q[1] - big // 2 + big), slice(max(0, q[0] - big // 2), q[0] - big // 2 + big)
        out[y, x] = (*color, 255)
    dim = lambda c, k=0.72: tuple(int(v * k) for v in c)
    hip, neck = pose['hip'], pose['neck']
    hands, feet = pose['hands'], pose['feet']
    prop, back = pose.get('prop', ''), pose.get('back', False)
    shoulder = (neck[0], neck[1] - 0.05)
    def leg(i, k):
        knee = ((hip[0] + feet[i][0]) / 2 + pose.get('knee', 0.05), (hip[1] + feet[i][1]) / 2 + 0.03)
        limb(hip, knee, 0.15, dim(trousers, k))
        limb(knee, (feet[i][0], feet[i][1] + 0.07), 0.13, dim(trousers, k))
        limb((feet[i][0] - 0.01, feet[i][1] + 0.05), (feet[i][0] + (0.0 if back else 0.08), feet[i][1] + 0.05), 0.10, dim(boots, k * 1.05))
    def arm(i, k):
        elbow = ((shoulder[0] + hands[i][0]) / 2 - 0.03, (shoulder[1] + hands[i][1]) / 2 - 0.03)
        limb(shoulder, elbow, 0.13, dim(shirt, k))
        limb(elbow, hands[i], 0.11, dim(shirt, k))
        dot(hands[i], dim(SKIN, min(1, k + 0.12)), 2 if size >= 11 else 1)
    def stuff():
        n, f = np.array(hands[0], float), np.array(hands[1], float)
        if prop in ('hammer', 'swing'):
            kind = 'hammer' if prop == 'hammer' else tool
            a = np.radians(pose['aim'])
            tip = n + np.array([np.cos(a), np.sin(a)]) * (0.30 if kind == 'hammer' else 0.52)
            limb(n - (tip - n) * 0.25, tip, 0.05, HANDLE)
            side = np.array([-np.sin(a), np.cos(a)])
            if kind == 'hammer':
                limb(tip - side * 0.07, tip + side * 0.07, 0.13, STEEL)
            elif kind == 'pick':
                limb(tip - side * 0.24 - (tip - n) * 0.12, tip, 0.05, STEEL)
                limb(tip + side * 0.24 - (tip - n) * 0.12, tip, 0.05, STEEL)
            elif kind == 'axe':
                limb(tip - side * 0.05, tip - side * 0.14, 0.17, STEEL)
            else:
                limb(tip, tip - side * 0.2, 0.06, STEEL)
        elif prop == 'saw':
            limb(n, n + (0.62, -0.10), 0.09, STEEL)
            limb(n + (0, 0.05), n + (0, -0.07), 0.07, HANDLE)
        elif prop == 'log':
            limb((-0.62, neck[1] + 0.02), (0.58, neck[1] + 0.13), 0.21, BARK)
            limb((-0.56, neck[1] + 0.07), (0.54, neck[1] + 0.18), 0.05, LOG)
            dot((0.62, neck[1] + 0.13), LOG, 3 if size >= 11 else 2)
        elif prop == 'bucket':
            limb(n + (0, -0.12), n + (0, -0.22), 0.20, HANDLE)
            limb(n + (-0.07, -0.11), n + (0.07, -0.11), 0.05, (140, 156, 158))
        elif prop == 'basket':
            limb(n + (-0.10, -0.01), n + (0.12, -0.01), 0.18, (166, 120, 66))
            limb(n + (-0.08, 0.09), n + (0.10, 0.09), 0.09, (122, 134, 56))
            dot(n + (0.02, 0.12), (186, 82, 58))
        elif prop == 'barrow':
            limb(n, n + (0.75, -0.02), 0.06, HANDLE)
            limb(n + (0.26, -0.02), n + (0.74, 0.02), 0.20, BARK)
            limb(n + (0.32, 0.14), n + (0.52, 0.14), 0.22, (150, 140, 138))
            limb(n + (0.60, 0.13), n + (0.66, 0.13), 0.17, (128, 118, 120))
            limb((n[0] + 0.72, 0.13), (n[0] + 0.72, 0.13), 0.27, (72, 50, 36))
            dot((n[0] + 0.72 + 0.05 * np.cos(pose['aim']), 0.13 + 0.05 * np.sin(pose['aim'])), LOG)
            limb(n + (0.18, -0.06), (n[0] + 0.16, 0.10), 0.05, HANDLE)
        elif prop == 'spear':
            limb((n[0], 0.02), (n[0] + 0.02, 1.12), 0.05, HANDLE)
            limb((n[0] + 0.02, 1.14), (n[0] + 0.02, 1.26), 0.09, STEEL)
        elif prop == 'broom':
            limb(n + (-0.12, -0.25), n + (0.42, 0.95), 0.05, HANDLE)
            limb(n + (0.40, 0.92), n + (0.50, 1.12), 0.17, (74, 58, 54))
        elif prop == 'rope':
            limb((0.40, 1.02), n, 0.03, (190, 160, 112))
            limb(n, (n[0] - 0.04, max(0.05, n[1] - 0.4)), 0.03, (160, 130, 90))
        elif prop == 'mug':
            dot(n + (0.05, 0.05), (196, 156, 92), 2 if size >= 11 else 1)
    if prop in ('log', 'spear'):
        pass
    arm(1, 0.66)
    leg(1, 0.72)
    leg(0, 1.0)
    waist = (hip[0], hip[1] + 0.13)  # 上衣只到腰, 才看得到腿
    limb(waist, shoulder, 0.29, shirt)
    limb((hip[0] + (0 if back else 0.03), hip[1] + 0.10), (hip[0] * 0.5 + shoulder[0] * 0.5 + (0 if back else 0.04), hip[1] * 0.5 + shoulder[1] * 0.5), 0.2, apron)
    if prop == 'log':
        stuff()
    tall = max(3, round(size * 0.44))
    face = head(name, box, tall, back)
    at = pt((neck[0] + 0.01, neck[1] - 0.03))
    x0, y0 = int(round(at[0] - face.shape[1] / 2 + 0.5)), int(round(at[1])) - tall + 1
    for y in range(tall):
        for x in range(face.shape[1]):
            if face[y, x, 3] and 0 <= y0 + y < h and 0 <= x0 + x < w:
                out[y0 + y, x0 + x] = face[y, x]
    if prop != 'log':
        stuff()
    arm(0, 0.94)
    # 夕陽在左邊、但人會左右翻面, 所以光從上面來: 上緣亮一點, 下緣暗一點
    on = out[..., 3] > 0
    behind = on & ~np.roll(on, 1, 1)  # 背後那一側暗一點, 身體才是圓的
    out[behind, :3] = out[behind, :3] * 0.80
    up, down = np.roll(on, 1, 0), np.roll(on, -1, 0)
    out[on & ~up, :3] = np.clip(out[on & ~up, :3] * 1.10 + 8, 0, 255)
    out[on & ~down, :3] = out[on & ~down, :3] * 0.88
    out[on, :3] = out[on, :3] * (0.95, 0.88, 0.84)  # 調成和夕陽下的底圖一樣暖、一樣暗
    ring = ~on & (up | down | np.roll(on, 1, 1) | np.roll(on, -1, 1))
    out[ring] = (*OUTLINE, 255)
    return out

def walk(n, prop='', aim=0):
    """六格一輪; 拿著東西時手不擺"""
    a = n / 6 * 2 * np.pi
    lift = lambda t: max(0.0, np.sin(t)) * 0.09
    rise = 0.02 * abs(np.sin(a))
    swing = np.cos(a) * 0.17
    p = {'hip': (0, 0.31 + rise), 'neck': (0.03, 0.62 + rise), 'feet': [(np.cos(a) * 0.19, lift(-a)), (-np.cos(a) * 0.19, lift(a))],
         'hands': [(0.03 - swing, 0.36 - abs(swing) * -0.2), (0.03 + swing, 0.36 + abs(swing) * 0.2)], 'prop': prop, 'aim': aim}
    if prop == 'log':
        p['hands'] = [(0.17, 0.66), (0.03 + swing, 0.36)]
    elif prop == 'bucket':
        p['hands'][0] = (0.10, 0.34)
    elif prop == 'basket':
        p['hands'] = [(0.24, 0.42), (0.26, 0.42)]
    elif prop == 'barrow':
        p.update(neck=(0.09, 0.61 + rise), hands=[(0.24, 0.36), (0.26, 0.36)], aim=-a)
    elif prop == 'spear':
        p['hands'][0] = (0.20, 0.46)
    return p

def still(near, far, prop='', aim=0, **more):
    return {'hip': (0, 0.31), 'neck': (0.01, 0.63), 'feet': [(0.09, 0), (-0.08, 0)], 'hands': [near, far], 'prop': prop, 'aim': aim, **more}

def swing(aims, reach, prop):
    """舉起來、揮下去、打到、彈起一點"""
    out = []
    for aim, (x, y), lean in zip(aims, reach, (0.0, 0.02, 0.10, 0.07)):
        out.append({'hip': (-0.02, 0.30), 'neck': (0.01 + lean, 0.63 - lean * 0.5), 'feet': [(0.16, 0), (-0.14, 0)], 'hands': [(x, y), (x - 0.06, y - 0.05)], 'prop': prop, 'aim': aim})
    return out

POSES = [  # 名字、每一格; 順序就是 view/town_life.gd 的 POSES
    ('walk', [walk(n) for n in range(6)]),
    ('log', [walk(n, 'log') for n in range(6)]),
    ('bucket', [walk(n, 'bucket') for n in range(6)]),
    ('basket', [walk(n, 'basket') for n in range(6)]),
    ('barrow', [walk(n, 'barrow') for n in range(6)]),
    ('march', [walk(n, 'spear') for n in range(6)]),
    ('stand', [still((0.09, 0.36), (-0.10, 0.36)), still((0.10, 0.37), (-0.10, 0.36), neck=(0.02, 0.61))]),
    ('guard', [still((0.20, 0.46), (-0.10, 0.36), 'spear'), still((0.20, 0.46), (-0.10, 0.36), 'spear', neck=(0.03, 0.62))]),
    ('talk', [still((0.10, 0.36), (-0.08, 0.36)), still((0.28, 0.48), (-0.08, 0.36)), still((0.30, 0.56), (0.2, 0.40), neck=(0.03, 0.62)), still((0.24, 0.44), (-0.08, 0.36))]),
    ('drink', [still((0.22, 0.44), (-0.08, 0.36), 'mug'), still((0.24, 0.52), (-0.08, 0.36), 'mug'), still((0.20, 0.68), (-0.08, 0.36), 'mug', neck=(-0.01, 0.63)), still((0.22, 0.46), (-0.08, 0.36), 'mug')]),
    ('hammer', swing((112, 60, -8, 24), ((0.14, 0.72), (0.24, 0.62), (0.30, 0.42), (0.28, 0.48)), 'hammer')),
    ('swing', swing((128, 70, -30, -12), ((0.06, 0.74), (0.20, 0.66), (0.28, 0.38), (0.27, 0.42)), 'swing')),
    ('saw', [still((0.16 + d, 0.50 - d * 0.2), (0.12, 0.46), 'saw', hip=(-0.04, 0.30), neck=(0.07 + d * 0.3, 0.60), feet=[(0.14, 0), (-0.16, 0)]) for d in (0.0, 0.07, 0.15, 0.08)]),
    ('rope', [still((0.26, 0.70), (0.22, 0.50), 'rope'), still((0.24, 0.60), (0.24, 0.66), 'rope', neck=(0.0, 0.62)), still((0.20, 0.46), (0.26, 0.72), 'rope', neck=(-0.02, 0.61)), still((0.24, 0.58), (0.24, 0.60), 'rope')]),
    ('climb', [{'hip': (0, 0.33), 'neck': (0, 0.63), 'feet': [(0.09, f), (-0.09, g)], 'hands': [(0.15, u), (-0.15, v)], 'back': True, 'knee': 0} for f, g, u, v in ((0.14, 0, 0.66, 0.94), (0.07, 0.07, 0.80, 0.80), (0, 0.14, 0.94, 0.66), (0.07, 0.07, 0.80, 0.80))]),
    ('mend', [{'hip': (-0.06, 0.20), 'neck': (0.06 + l, 0.50 - l * 0.4), 'feet': [(0.14, 0), (-0.20, 0)], 'hands': [(x, y), (0.24, 0.12)], 'prop': 'hammer', 'aim': a, 'knee': 0.10} for a, x, y, l in ((100, 0.24, 0.52, 0), (50, 0.28, 0.42, 0.02), (-14, 0.30, 0.20, 0.06), (20, 0.29, 0.28, 0.04))]),
    ('sit', [{'hip': (-0.02, 0.12), 'neck': (-0.03, 0.44), 'feet': [(0.26, -0.06), (0.22, -0.06)], 'hands': [(-0.14, 0.12), (0.16, 0.18)], 'knee': 0.08},
             {'hip': (-0.02, 0.12), 'neck': (-0.02, 0.43), 'feet': [(0.26, -0.06), (0.24, -0.02)], 'hands': [(-0.14, 0.12), (0.16, 0.18)], 'knee': 0.08}]),
    ('sweep', [still((0.20, 0.52 + d), (0.12, 0.36 + d), 'broom') for d in (0.0, 0.08, 0.16, 0.08)]),
]

def folk():
    total = sum(len(f) for _, f in POSES)
    for i, size in enumerate(SIZES):
        sheet([figure(who, size, p) for who in range(len(FOLK)) for _, fs in POSES for p in fs], total, 'hub_folk%d' % i)
    at = 0
    for name, fs in POSES:
        print('  "%s": [%d, %d],' % (name, at, len(fs)), end='')
        at += len(fs)
    print()

# ---- 擋在人前面的東西、梯子 ----
# 市場攤子和木橋畫在底圖裡, 人站進去時要再蓋一次前面那幾塊 (底圖座標的多邊形)
COVERS = {
    'hub_stall': [[(262, 243), (270, 237), (291, 233), (302, 241), (302, 244), (299, 244), (277, 246), (262, 244)], [(264, 243), (266, 243), (266, 258), (264, 258)],
                  [(274, 243), (277, 243), (277, 260), (274, 260)], [(297, 243), (299, 243), (299, 256), (297, 256)], [(262, 253), (276, 250), (298, 250), (298, 256), (278, 259), (263, 259)]],
    'hub_rail': [[(437, 361), (439, 361), (439, 374), (437, 374)], [(471, 356), (473, 356), (473, 368), (471, 368)], [(440, 361), (470, 358), (470, 360), (440, 363)], [(474, 355), (482, 355), (482, 359), (474, 359)]],
}

def covers():
    base = rgba('hub_backdrop')
    for name, shapes in COVERS.items():
        m = Image.new('1', (640, 400))
        for q in shapes:
            ImageDraw.Draw(m).polygon(q, fill=1)
        m = np.asarray(m)
        ys, xs = np.where(m)
        out = np.dstack([base[..., :3], m * 255])[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        sheet([out], 1, name)
        print('  左上角 (%d, %d)' % (xs.min(), ys.min()))

def ladder():
    """靠在屋簷上的木梯: 兩根直的、四格一階"""
    out = np.zeros((38, 9, 4), int)
    for y in range(2, 38, 4):
        out[y, 2:7] = (*WOOD[4], 255)
        out[min(y + 1, 37), 2:7] = (*WOOD[1], 255)
    for x, tone in ((1, 5), (2, 2), (6, 4), (7, 1)):
        out[:, x] = (*WOOD[tone], 255)
    sheet([out], 1, 'hub_ladder')

if __name__ == '__main__':
    creek()
    wheel()
    smoke('hub_smoke_big', 40, 64, 13, 4.6)
    smoke('hub_smoke_small', 20, 32, 9, 2.3)
    sheet([ink(t) for t in BIG], 7, 'hub_bird_big')
    sheet([ink(t) for t in SMALL], 7, 'hub_bird_small')
    sheet([ink(t) for t in PERCH], 3, 'hub_bird_perch')
    folk()
    covers()
    ladder()
