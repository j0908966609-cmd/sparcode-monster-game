# 王城會動的東西: 溪水、水車、煙、鳥、居民。用法 (在專案資料夾): python assets/town_hub/make_life.py      要 Pillow、numpy、scipy
# 只讀這個資料夾裡 make_town.py 做好的 hub_*.png (不改它們), 所以底圖換了要重跑、重看水的範圍和水車的位置。
# 每張都是一格一格排好的動畫, 畫面上一格 = 底圖一格; 怎麼切、放哪裡寫在 view/town_life.gd (同名的常數要一致)。
import os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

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
# 沙子軒 #420 那批大人比例的居民 (art_drafts/grim_people_2026-12-26/source 的大圖): 走路直接用原圖的四格, 工作的動作在大圖上改
# (上半身彎一點、換手臂、拿東西), 最後才一次縮成王城的大小, 所以每一格都和底圖一樣大。
SIZES = [17, 15, 13, 10, 8]  # 從近到遠五種身高 (含頭)
BIG_H = 300  # 在多高的圖上拼 (身高幾格)
FOLK = [  # 原圖、揮動的工具、把衣服染成什麼 (第二個國民換一件衣服)
    ('npc_villager', 'pick', None), ('npc_villager', 'pick', (0.80, 0.90, 1.00)), ('npc_wanderer', 'pick', None), ('npc_soldier', 'pick', None), ('npc_trapper', 'pick', None), ('npc_herbalist', 'pick', None),
    ('npc_veteran', 'pick', None), ('worker_farmer', 'hoe', None), ('worker_miner', 'pick', None), ('worker_craftsman', 'pick', None), ('worker_lumberjack', 'axe', None), ('worker_quarryman', 'pick', None),
]
STEEL, HANDLE, LOG, BARK, OUTLINE = (156, 158, 156), (122, 82, 48), (186, 140, 84), (98, 66, 40), (38, 28, 30)

def people(name):
    """大圖切成四格, 縮成身高 BIG_H, 腳底對齊、胸口置中"""
    a = np.asarray(Image.open(HERE + '../../art_drafts/grim_people_2026-12-26/source/' + name + '.png').convert('RGB')).astype(int)
    pink = np.minimum(a[..., 0], a[..., 2]) - a[..., 1]
    solid = ndimage.binary_erosion(pink < 60, iterations=2)
    a[..., ::2] -= np.clip(pink - 8, 0, None)[..., None]  # 邊緣沾到的洋紅底色拿掉
    wide = a.shape[1] / (8 if name.startswith('npc') else 4)
    cells = []
    for i in range(4):
        x0, x1 = round(i * wide), round((i + 1) * wide)
        label, _ = ndimage.label(solid[:, x0:x1])  # 只留最大的一塊: 旁邊那格伸過來的手腳不要
        on = label == np.bincount(label[label > 0]).argmax()
        ys, xs = np.where(on)
        cells.append((np.dstack([a[:, x0:x1], on * 255]).astype(np.uint8), xs, ys))
    k = BIG_H / np.median([ys.max() - ys.min() for _, _, ys in cells])
    out = []
    for cell, xs, ys in cells:
        im = Image.fromarray(cell, 'RGBA').resize((round(cell.shape[1] * k), round(cell.shape[0] * k)), Image.LANCZOS)
        page = Image.new('RGBA', (BIG_H * 3, round(BIG_H * 1.7)))
        chest = np.median(xs[ys < ys.min() + (ys.max() - ys.min()) * 0.45])
        page.paste(im, (round(BIG_H * 1.5 - chest * k), round(BIG_H * 1.6 - ys.max() * k)))
        out.append(page)
    return out

PEOPLE = {}

def colors(im):
    """這個人的 [上衣, 褲子, 鞋] 顏色: 從原圖那幾個位置取中間值"""
    a = np.asarray(im)
    def of(y0, y1, x0, x1):
        part = a[round(BIG_H * (1.6 - y1)):round(BIG_H * (1.6 - y0)), round(BIG_H * (1.5 + x0)):round(BIG_H * (1.5 + x1))].reshape(-1, 4)
        part = part[(part[:, 3] > 200) & (part[:, :3].sum(1) > 170)][:, :3]
        return tuple(int(v) for v in np.median(part, 0)) if len(part) else (110, 80, 56)
    return of(0.55, 0.74, -0.16, 0.10), of(0.22, 0.40, -0.10, 0.12), of(0.0, 0.07, -0.2, 0.25)

def figure(who, size, pose):
    """一格: 位置用身高當單位 (x 往臉的方向、y 往上, 腳底是 0)"""
    name, tool, tint = FOLK[who]
    if name not in PEOPLE:
        PEOPLE[name] = people(name)
    im = PEOPLE[name][pose.get('step', 2)].copy()
    shirt, trousers, boots = colors(im)
    skin = (190, 132, 88)
    px = lambda p: (BIG_H * (1.5 + p[0]), BIG_H * (1.6 - p[1]))
    pen = ImageDraw.Draw(im)
    def limb(a, b, thick, color, edge=True):
        a, b, r = px(a), px(b), thick * BIG_H / 2
        for grow, c in (((3.5, OUTLINE), (0, color)) if edge else ((0, color),)):
            w = r + grow
            pen.line([a, b], fill=(*c, 255), width=max(1, round(w * 2)))
            for q in (a, b):
                pen.ellipse([q[0] - w, q[1] - w, q[0] + w, q[1] + w], fill=(*c, 255))
    dim = lambda c, k=0.72: tuple(int(v * k) for v in c)
    drop, lean, waist = pose.get('drop', 0.0), pose.get('lean', 0), 0.44  # 坐著、跪著: 上半身往下移多少; 往前彎幾度
    rad = np.radians(lean)
    turn = lambda p: (p[0] * np.cos(rad) + (p[1] - waist) * np.sin(rad), (p[1] - waist) * np.cos(rad) - p[0] * np.sin(rad) + waist - drop)
    if drop or lean:
        cut = round(BIG_H * (1.6 - waist))
        body, legs = Image.new('RGBA', im.size), im.copy()
        body.paste(im.crop((0, 0, im.width, cut + 12)), (0, 0))
        legs.paste((0, 0, 0, 0), (0, 0, im.width, cut))
        im = Image.new('RGBA', im.size) if drop else legs
        pen = ImageDraw.Draw(im)
        for a, b, c in pose.get('legs', []):  # 後面那條腿先畫
            limb(a, b, 0.105, dim(trousers, 0.8))
            limb(b, c, 0.09, dim(trousers, 0.7))
            limb(c, (c[0] + 0.07, c[1]), 0.06, boots)
        im.alpha_composite(body.rotate(-lean, Image.BICUBIC, center=px((0, waist)), translate=(0, round(drop * BIG_H))))
    def arm(hand, k=1.0):
        shoulder, hand = np.array(turn((-0.05, 0.745))), np.array(hand, float)
        d = hand - shoulder
        far = max(np.hypot(*d), 1e-3)
        side = np.array([d[1], -d[0]]) / far * np.sqrt(max(0.0, 0.21 ** 2 - (min(far, 0.41) / 2) ** 2))
        elbow = (shoulder + hand) / 2 + (side if side[1] < 0 else -side)
        wrist = elbow + (hand - elbow) * 0.45
        limb(shoulder, elbow, 0.10, dim(shirt, k))
        limb(elbow, wrist, 0.085, dim(shirt, k * 0.92))
        limb(wrist, hand, 0.065, dim(skin, k))
    prop, hands = pose.get('prop', ''), pose.get('hands', [])
    if hands:  # 原本垂著的手臂用衣服的暗色蓋掉
        limb(turn((-0.09, 0.70)), turn((-0.09, 0.47)), 0.15, dim(shirt, 0.62), False)
    def stuff():
        n = np.array(hands[0], float)
        if prop in ('hammer', 'swing'):
            kind = 'hammer' if prop == 'hammer' else tool
            a = np.radians(pose['aim'])
            tip = n + np.array([np.cos(a), np.sin(a)]) * (0.24 if kind == 'hammer' else 0.44)
            limb(n - (tip - n) * 0.25, tip, 0.035, HANDLE)
            side = np.array([-np.sin(a), np.cos(a)])
            if kind == 'hammer':
                limb(tip - side * 0.06, tip + side * 0.06, 0.09, STEEL)
            elif kind == 'pick':
                limb(tip - side * 0.2 - (tip - n) * 0.12, tip, 0.045, STEEL)
                limb(tip + side * 0.2 - (tip - n) * 0.12, tip, 0.045, STEEL)
            elif kind == 'axe':
                limb(tip - side * 0.04, tip - side * 0.11, 0.12, STEEL)
            else:
                limb(tip, tip - side * 0.16, 0.05, STEEL)
        elif prop == 'saw':
            limb(n, n + (0.50, -0.08), 0.06, STEEL)
            limb(n + (0, 0.04), n + (0, -0.05), 0.06, HANDLE)
        elif prop == 'log':
            limb((-0.55, 0.83), (0.52, 0.92), 0.13, BARK)
            limb((-0.50, 0.865), (0.48, 0.952), 0.03, LOG, False)
            limb((0.52, 0.92), (0.53, 0.92), 0.09, LOG, False)
        elif prop == 'bucket':
            limb(n + (0, -0.10), n + (0, -0.20), 0.15, HANDLE)
            limb(n + (-0.05, -0.09), n + (0.05, -0.09), 0.04, (120, 138, 142), False)
        elif prop == 'basket':
            limb(n + (-0.08, -0.02), n + (0.10, -0.02), 0.13, (146, 106, 60))
            limb(n + (-0.07, 0.06), n + (0.09, 0.06), 0.07, (98, 112, 50), False)
        elif prop == 'barrow':
            limb(n, n + (0.62, -0.20), 0.04, HANDLE)
            limb(n + (0.24, -0.10), n + (0.62, -0.10), 0.17, BARK)
            limb(n + (0.29, 0.03), n + (0.55, 0.03), 0.16, (132, 124, 122))
            axle = (n[0] + 0.56, 0.11)
            limb(axle, axle, 0.20, (62, 44, 34))
            limb((axle[0] + 0.04 * np.cos(pose['aim']), axle[1] + 0.04 * np.sin(pose['aim'])), axle, 0.03, LOG, False)
        elif prop == 'spear':
            limb((n[0], 0.02), (n[0] + 0.02, 1.10), 0.03, HANDLE)
            limb((n[0] + 0.02, 1.12), (n[0] + 0.02, 1.24), 0.06, STEEL)
        elif prop == 'broom':
            limb(n + (-0.12, -0.25), n + (0.36, 0.80), 0.035, HANDLE)
            limb(n + (0.35, 0.78), n + (0.43, 0.96), 0.12, (66, 52, 48))
        elif prop == 'rope':
            limb((0.40, 1.05), n, 0.025, (150, 124, 88), False)
            limb(n, (n[0] - 0.04, max(0.05, n[1] - 0.4)), 0.025, (130, 104, 74), False)
        elif prop == 'mug':
            limb(n + (0.04, 0.02), n + (0.04, 0.07), 0.09, (166, 130, 78))
    if len(hands) > 1:
        arm(hands[1], 0.6)
    if prop:
        stuff()
    if hands:
        arm(hands[0])
    # 縮成王城的大小
    w, h = size * 2 + 8, size * 2 + 6
    k = BIG_H / size
    a = np.asarray(im.transform((w * 8, h * 8), Image.AFFINE, (k / 8, 0, BIG_H * 1.5 - w / 2 * k, 0, k / 8, BIG_H * 1.6 - (h - 3) * k), Image.BILINEAR)).astype(float)
    pre = np.dstack([a[..., :3] * (a[..., 3:] / 255), a[..., 3]]).reshape(h, 8, w, 8, 4).mean((1, 3))
    on = pre[..., 3] > 105
    rgb = pre[..., :3] / np.maximum(pre[..., 3:] / 255, 0.01)
    if tint is not None:
        row = (h - 3 - np.arange(h)[:, None]) / size
        cloth = (rgb[..., 0] > rgb[..., 2] * 1.05) & (row > 0.42) & (row < 0.84)
        rgb[cloth] = rgb[cloth].mean(1, keepdims=True) * tint * 0.9
    rgb = (rgb - 84) * 1.30 + 112  # 縮小後會變糊, 對比拉回來一點
    rgb = rgb * 0.88 + rgb.mean(2, keepdims=True) * 0.12
    out = np.zeros((h, w, 4), int)
    out[on, :3] = np.clip(rgb[on] * (0.97, 0.97, 0.87), 16, 235)
    out[on, 3] = 255
    side = on & (~np.roll(on, 1, 1) | ~np.roll(on, -1, 1) | ~np.roll(on, -1, 0))
    out[side, :3] = out[side, :3] * 0.80  # 外圈暗一點: 在泥地和草上看得出輪廓, 但不要卡通的黑框
    return out

def still(hands=(), prop='', aim=0, **more):
    return {'hands': list(hands), 'prop': prop, 'aim': aim, **more}

def walk(prop='', hands=()):
    """原圖的四格走路; 拿東西的換掉手臂"""
    return [still(hands, prop, -n * np.pi / 2, step=n) for n in range(4)]

def swing(aims, reach, prop):
    """舉起來、揮下去、打到、彈起一點"""
    return [still([(x, y), (x - 0.05, y - 0.04)], prop, aim, lean=lean, step=0) for aim, (x, y), lean in zip(aims, reach, (0, 6, 24, 16))]

KNEEL = {'drop': 0.17, 'legs': [((0.0, 0.27), (-0.10, 0.05), (-0.26, 0.04)), ((0.0, 0.27), (0.17, 0.24), (0.17, 0.03))]}
SIT = {'drop': 0.34, 'legs': [((0.0, 0.10), (0.18, 0.15), (0.26, -0.03)), ((0.0, 0.10), (0.21, 0.13), (0.30, -0.05))]}
POSES = [  # 名字、每一格; 順序就是 view/town_life.gd 的 POSES
    ('walk', walk()), ('log', walk('log', [(0.10, 0.86)])), ('bucket', walk('bucket', [(0.07, 0.40)])), ('basket', walk('basket', [(0.20, 0.50)])), ('barrow', walk('barrow', [(0.20, 0.42)])), ('march', walk('spear', [(0.17, 0.55)])),
    ('stand', [still(), still(lean=2)]),
    ('guard', [still([(0.17, 0.55)], 'spear'), still([(0.17, 0.55)], 'spear', lean=2)]),
    ('talk', [still(), still([(0.24, 0.54)]), still([(0.27, 0.64)], lean=3), still([(0.20, 0.50)])]),
    ('drink', [still([(0.20, 0.52)], 'mug'), still([(0.21, 0.62)], 'mug'), still([(0.16, 0.78)], 'mug', lean=-5), still([(0.20, 0.55)], 'mug')]),
    ('hammer', swing((112, 60, -8, 24), ((0.12, 0.84), (0.24, 0.74), (0.32, 0.42), (0.30, 0.50)), 'hammer')),
    ('swing', swing((128, 70, -30, -12), ((0.02, 0.88), (0.18, 0.80), (0.30, 0.38), (0.29, 0.44)), 'swing')),
    ('saw', [still([(0.18 + d, 0.48 - d * 0.2)], 'saw', lean=16 + d * 30, step=0) for d in (0.0, 0.07, 0.15, 0.08)]),
    ('rope', [still([(0.24, 0.82), (0.20, 0.60)], 'rope'), still([(0.22, 0.70), (0.22, 0.76)], 'rope'), still([(0.18, 0.56), (0.24, 0.84)], 'rope', lean=-5), still([(0.22, 0.68), (0.22, 0.70)], 'rope')]),
    ('climb', [still([(0.10, u), (0.04, v)], step=n) for n, (u, v) in enumerate(((0.80, 1.02), (0.92, 0.92), (1.02, 0.80), (0.92, 0.92)))]),
    ('mend', [still([(x, y)], 'hammer', a, lean=lean, **KNEEL) for a, x, y, lean in ((100, 0.20, 0.64, 8), (50, 0.27, 0.50, 14), (-14, 0.31, 0.22, 28), (20, 0.30, 0.32, 20))]),
    ('sit', [still([(0.14, 0.22)], **SIT), still([(0.16, 0.24)], lean=3, **SIT)]),
    ('sweep', [still([(0.18, 0.62 + d), (0.10, 0.44 + d)], 'broom') for d in (0.0, 0.08, 0.16, 0.08)]),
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

def castle():
    """城堡的輪廓, 從底圖裁下來 (不含樹和路): 只拿來判斷滑鼠點到沒有、畫選取框"""
    base = rgba('hub_land')
    red, green = base[..., 0], base[..., 1]
    page = Image.new('1', (640, 400))
    ImageDraw.Draw(page).polygon([(436, 40), (596, 40), (596, 118), (560, 122), (540, 131), (488, 131), (470, 120), (444, 118), (436, 100)], fill=1)
    on = np.asarray(page) & (base[..., 3] > 0) & (green <= red * 1.02)
    on = ndimage.binary_opening(on, np.ones((2, 2)))
    label, _ = ndimage.label(on)
    on = ndimage.binary_fill_holes(label == np.bincount(label[label > 0]).argmax())
    ys, xs = np.where(on)
    sheet([np.dstack([base[..., :3], on * 255])[ys.min():ys.max() + 1, xs.min():xs.max() + 1]], 1, 'hub_castle')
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
    castle()
