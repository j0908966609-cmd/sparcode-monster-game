# 戰車上的六種車廂件 (data.gd 的 PARTS) 和戰車越來越破的樣子。由 make_voxel.py 叫用, 產生方法見那邊開頭
# 固定位置 (裝在哪由 view/actor.gd 的 GEAR 決定): 磁鐵貨箱、寒霧箱 = 車尾外面後、前; 藥草箱 = 車頭和巨獸中間; 瞭望台 = 後欄杆外面靠車頭;
# 尖刺護板 = 前欄杆下緣和後欄杆上緣; 鐵皮外殼 = 前後欄杆。都不佔甲板, 不碰塔位、樓梯、油燈
import os, re
import numpy as np
from make_voxel import DECK as DK, HERE, LOOK, NARROW, PAL, SPAN, Model, h, hx, wheel, wheels, wood

COLD = [hx(c) for c in '3d5260 56707e 7d9aa6 a9c2c8 d2dfdc'.split()]
LEAF = [hx(c) for c in '39481f 4f6330 6b8240 8a9c52'.split()]
RED = [hx(c) for c in '5a2c2a 7f3a34 9c4d40'.split()]
MIX = np.concatenate([PAL, COLD, LEAF, RED])
IRON = [hx(c) for c in '494a50 5f6062 73716b 8f8c80 aaa28d'.split()]

def pick(t, colors):  # t 0..1
    return np.array(colors)[np.clip((np.asarray(t) * len(colors)).astype(int), 0, len(colors) - 1)]

def bar(m, p, q, r, c, tip=None):  # 一根方的木條 / 尖刺; tip: 尾端多粗
    p, q = np.array(p, float), np.array(q, float); d = q - p; X = np.stack([m.x, m.y, m.z], -1) - p
    t = np.clip(X @ d / (d @ d), 0, 1); m.put(np.abs(X - t[..., None] * d).max(-1) <= (r if tip is None else r + (tip - r) * t), c)

def new(X, Y, Z, x0, z0): m = Model(X, Y, Z, x0, z0); m.pal = MIX; return m

def grid(lv):  # 每一級一樣大的空格子 (一張圖好幾格要同樣大); z: 和戰車一樣, 小車前面往後縮
    m = new(230, DK + 40, 96, -106, -46); return m, m.z + NARROW[lv] * 2

def layout(lv):  # 欄杆的柱子、樓梯在哪 (和 make_voxel.py 的 wagon 一樣算)
    x0, L = SPAN[lv]; n = round((L - x0) / (34 if lv else 28)); posts = [round(v) for v in np.linspace(x0, L - 4, n + 1)]
    cx = wheels(lv); gaps = [(a + b) // 2 for a, b in zip(cx, cx[1:])]
    return x0, L, posts, min(gaps, key=lambda v: abs(v - (x0 + L) // 2)) if gaps else x0 + 13, cx

def crate(m, a, b, c, d, e, f, base, iron=True):  # 箱子: 橫木板、鐵角
    x, y, z = m.x, m.y, m.z; q = (x >= a) & (x <= b) & (y >= c) & (y <= d) & (z >= e) & (z <= f)
    m.put(q, np.where((y == d)[..., None], wood(x, z, 5, base, 3), wood(x, y, 5, base, 4)))
    side = (x - a < 2) | (b - x < 2)
    m.put(q & side & ((f - z < 1) | (d - y < 1)), IRON[1] if iron else hx(base[2]))
    if iron: m.put(q & side & (f - z < 1) & (np.mod(y - c, 6) == 2), IRON[3])
    return q

def brackets(m, x1, y, zs):  # 把箱子撐在車尾的木架
    for z in zs: bar(m, (-18, y, z), (x1, y, z), 1.2, hx('5b4530')); bar(m, (-14, y, z), (0, y - 9, z), 1, hx('48352e'))

def gear_magnet(f):
    m = new(26, 70, 24, -22, -36); x, y, z = m.x, m.y, m.z
    brackets(m, 1, 19, (-24, -19)); crate(m, -18, -2, 21, 34, -31, -18, LOOK[2][0])
    r = np.hypot(x + 10, y - 45); arm = (np.abs(np.abs(x + 10) - 7) <= 2.2) & (y >= 45) & (y <= 57); q = ((r <= 9.4) & (r >= 4.8) & (y <= 45) | arm) & (z >= -27) & (z <= -23)
    m.put(q, pick(.35 + .5 * (y - 36) / 20 - .3 * (z < -24) + .25 * h(np.floor(x / 2), np.floor(y / 3)), RED)); tip = q & (y >= 52)
    m.put(tip, np.where((y >= 53)[..., None], IRON[4], IRON[0]))
    for sg in (-1, 1): m.put((np.abs(x + 10 + sg * 5) <= 1) & (y >= 35) & (y <= 42) & (np.abs(z + 24) <= 4), IRON[1])  # 夾住磁鐵的鐵箍
    for a, b, c in ((-16, 35, -21), (-15, 35, -20), (-5, 35, -20), (-4, 36, -21), (-10, 35, -20), (-18, 26, -17), (-17, 27, -17), (-9, 24, -17), (-4, 29, -17), (-5, 28, -17)): m.put((x == a) & (y == b) & (np.abs(z - c) < 1), IRON[3])  # 吸住的釘子
    if f: g = tip & (y >= 55); m.put(g, COLD[3]); m.glow |= g
    return m

def gear_frost(f):
    m = new(30, 60, 30, -25, 4); x, y, z = m.x, m.y, m.z
    brackets(m, 1, 14, (10, 19)); q = crate(m, -18, -2, 16, 29, 8, 21, ('3a2c29', '48352e', '494a50'))
    rime = q & (h(np.floor(x / 2), np.floor(y / 2), np.floor(z / 2)) < .06 + .75 * np.clip((y - 24) / 5, 0, 1)); m.put(rime, pick(h(x, y, z), COLD[1:4]))
    m.put(q & (y >= 28) & (x > -16) & (x < -4) & (z > 9) & (z < 20), COLD[0])
    for a, c, H, r, lean in ((-10, 12, 12, 3.4, 0), (-15, 14, 8, 2.6, -.25), (-5, 13, 9, 2.6, .25), (-12, 18, 5, 2.2, -.2), (-6, 18, 6, 2.2, .15)):  # 冰晶: 尖的柱子, 左邊亮右邊暗
        t = (y - 28) / H; u = x - a - lean * (y - 28); w = r * np.clip((1.05 - t) * 2.2, 0, 1); s = (t >= 0) & (t < 1) & (np.abs(u) + np.abs(z - c) * .6 <= w); m.put(s, pick(np.where(u < -.3, .7, .3) + .3 * (t - .4), COLD))
        e = s & (np.abs(u + w * .3) < .6) & (z >= c); m.put(e, COLD[3]); m.glow |= (e | s & (u < 0) & (h(np.floor(x), np.floor(y / 2), c) < .5)) & (t > .2)  # 夜裡才不會被火把照成黃的
    for k, a in enumerate(range(-17, -2, 3)): bar(m, (a, 17, 22), (a, 15 - 5 * h(k, 3.), 22), 1, COLD[3], .4)  # 冰柱
    return m

def gear_herbs(f):
    m = new(24, 62, 44, -3, -22); x, y, z = m.x, m.y, m.z
    for c in (-11, 11): bar(m, (0, 25, c), (11, 25, c), 1.2, hx('5b4530')); bar(m, (0, 17, c), (8, 24, c), 1, hx('48352e'))
    q = crate(m, 1, 13, 25, 35, -16, 16, LOOK[4][0], False); m.put(q & (y >= 34) & (x > 2) & (x < 12) & (np.abs(z) < 15), pick(h(x, z), [hx('201f2c'), hx('2e2427'), hx('3a2c29')]))
    m.put(q & (y >= 34) & (np.abs(np.abs(z) - 5) < 1), hx('906f47'))  # 隔成三格, 一格一種
    for k, (a, c) in enumerate(((5, -12), (9, -8), (4, -2), (10, 1), (6, 4), (5, 9), (10, 11), (6, 14))):
        kind = 0 if c < -5 else 1 if c < 5 else 2
        if kind == 1: s = ((x - a) / 3.4) ** 2 + ((y - 36.5) / 3) ** 2 + ((z - c) / 2.4) ** 2 < 1; m.put(s, pick(h(x, y, z) * .4 + (y - 34) / 8, LEAF)); m.put(s & (h(x, y, z, ) < .12) & (y > 37), hx('c8b88e')); continue
        H = 11 if kind == 0 else 8
        for j, lean in enumerate((-.45, 0, .45)):
            hh = H * (1 - abs(lean) * .6); t = (y - 34) / hh; s = (t >= 0) & (t <= 1) & (np.abs(x - a - lean * (y - 34)) < 1) & (np.abs(z - c) < 1); m.put(s, LEAF[(1, 3, 2)[j] if kind == 0 else (0, 2, 1)[j]])
            if kind == 0: m.put(((x - a - lean * hh) ** 2 + (y - 34 - hh) ** 2 <= 2) & (np.abs(z - c) < 1), RED[2])
    return m

def gear_lookout(f):
    m = new(44, 96, 34, -36, -58); x, y, z = m.x, m.y, m.z; A, B, C, E = -26, -5, -50, -34; u = x - (A + B) / 2; w = z - (C + E) / 2
    for a in (A, B):
        for c in (C, E): m.put((np.abs(x - a) <= 1) & (np.abs(z - c) <= 1) & (y >= 12) & (y <= 76), pick(h(x, np.floor(y / 5), c), [hx('644e34'), hx('75503a')]))
    for s in (1, -1): bar(m, (A if s > 0 else B, 40, E), (B if s > 0 else A, 57, E), .9, hx('5b4530'))  # 交叉的撐木
    m.put((x >= A - 2) & (x <= B + 2) & (z >= C - 2) & (z <= E + 2) & (y >= 57) & (y <= 59), wood(x, z, 5, LOOK[3][0], 4))
    rim = (np.maximum(np.abs(u) / 11.5, np.abs(w) / 9) <= 1.02) & ((np.abs(u) >= 10) | (np.abs(w) >= 7.5))
    m.put(rim & (y >= 60) & (y <= 67) & ((np.abs(y - 66.5) < 1) | (np.mod(x + z, 5) < 3) & (y < 65)), wood(y, x + z, 5, LOOK[4][2], 6))  # 齊腰的圍板
    k = np.floor((y - 75) / 2); e = 14 - k * 2.4  # 一層一層疊上去的木瓦
    m.put((y >= 75) & (y <= 84) & (np.abs(u) <= e) & (np.abs(w) <= e * .8), np.where((np.mod(y - 75, 2) < 1)[..., None], hx('3a2c29'), pick(h(np.floor((x + k * 2) / 4), k, 3.), [hx('5b4530'), hx('655442'), hx('644e34')])))
    bar(m, (A + 10.5, 84, -42), (A + 10.5, 89, -42), .6, hx('906f47'))
    m.put((x >= A + 11) & (x <= A + 18) & (y >= 86 + np.floor((x - A) / 9)) & (y <= 89) & (np.abs(z + 42) < 1), RED[2])  # 小三角旗
    m.put((np.abs(u) <= 2) & (np.abs(z - E - 2) < 1) & (y >= 61) & (y <= 65), hx('af8b46')); m.put((np.abs(u) <= 1) & (np.abs(z - E - 3) < 1) & (y >= 62) & (y <= 64), IRON[0])  # 圍板上的銅鈴
    return m

def gear_spikes(lv):
    m, z = grid(lv); x0, L, posts, mid, _ = layout(lv); x, y = m.x, m.y; s = NARROW[lv] * 2
    f = (np.abs(x - mid) > 12) & (x >= x0 + 1) & (x <= L - 1); piece = np.floor((x - x0) / 23); up = np.floor(h(piece, lv) * 2)
    m.put(f & (y >= 42 + up) & (y <= 45 + up) & (z >= 37) & (z <= 38) & (np.mod(x - x0, 23) > 0), wood(x, y, 6, ('5b4530', '48352e', '644e34'), 5))
    m.put(f & (np.mod(x - x0, 23) < 3) & (y >= 41) & (y <= 46) & (z >= 38) & (z <= 39), IRON[1])
    for k, c in enumerate(range(x0 + 6, L - 3, 8)):
        if abs(c - mid) < 15: continue
        q = 44 + h(k, 2.); bar(m, (c, q, 38 - s), (c + h(k, 5.) - .5, q - 1, 46 - s), 2.4, IRON[2], .2); m.put((np.abs(x - c) < .6) & (z >= 40) & (z <= 46) & (np.abs(y - q) < 3) & m.occ, IRON[3]); m.put((np.abs(x - c) <= 2) & (z == 39) & (np.abs(y - q) < 2.6), IRON[0])
    for px in posts: m.put((np.abs(x - px - 2) <= 1) & (np.abs(y - 44) < 1.5) & (z >= 32) & (z <= 37) & f, IRON[0])
    for k, c in enumerate(range(x0 + 5, L - 28, 9)):  # 後欄杆上面削尖的鐵刺
        if abs(c - mid) < 13: continue
        bar(m, (c, 54, -34), (c + (h(k, 7.) - .5) * 3, 61 + 3 * h(k, 8.), -36), 1.6, IRON[2], .4); m.put((np.abs(x - c) <= 2) & (np.abs(y - 54) <= 1) & (m.z >= -34) & (m.z <= -32), IRON[0])
    return m

def gear_iron(lv):
    m, z = grid(lv); x0, L, posts, mid, _ = layout(lv); x, y = m.x, m.y
    def plate(a, b, c, d, q, k):
        a += h(k, 1.) * 2; t = (h(k, 2.) - .5) * .05 * (x - (a + b) / 2); in_ = (x >= a) & (x <= b) & (y >= c + t) & (y <= d + t) & q & (np.abs(x - mid) > 11)
        v = h(np.floor(x / 5), np.floor(y / 3), k); m.put(in_, np.where((v < .3)[..., None], IRON[0], np.where((h(k, 8.) < .5) | (v > .93), 1, 0)[..., None] * (IRON[2] - IRON[1]) + IRON[1]))
        m.put(in_ & (h(np.floor(x / 2), k, 4.) < .28) & (y < c + 2 + 5 * h(np.floor(x / 2), k)), hx('6e523a'))  # 鏽
        edge = in_ & ((x < a + 1) | (x > b - 1) | (y < c + t + 1)); m.put(edge, IRON[0])
        for px in np.arange(a + 3, b - 1, max(5, (b - a - 6) / max(1, round((b - a - 6) / 7)))):
            for py in (c + 2, d - 2): m.put(in_ & (np.abs(x - px) < 1) & (np.abs(y - py - t) < .8), IRON[4])
    for i, (a, b) in enumerate(zip(posts, posts[1:])):  # 一格欄杆兩片, 高低不齊
        c = (a + b + 4) // 2 + round((h(i, lv) - .5) * 6)
        for j, (p, q) in enumerate(((a, c), (c, b + 4))):
            up = round(h(i, j, 5.) * 2); plate(p, q, 51, (54, 55, 56, 58, 58)[lv] + up, (z >= 37) & (z <= 38), i * 2 + j + 1); plate(p, q, 40 + up, 52 + up, (m.z >= -28) & (m.z <= -27), i * 2 + j + 40)
    for px in posts: m.put((np.abs(x - px - 2) <= 1) & (np.abs(y - 53) < 1.5) & (z >= 32) & (z <= 37) & (np.abs(x - mid) > 11), IRON[0])
    return m

def wheelx(f):
    """壞掉的輪子: 缺一段輪框、斷幾根輪輻、一段用繩子綁著。缺口要跟著轉一整圈, 所以是 48 格"""
    m = wheel(f); r = np.hypot(m.x, m.y - 19); a = np.mod(np.arctan2(m.y - 19, m.x) + f * np.pi / 24, 2 * np.pi); jag = .1 * h(np.floor(r), 3.)
    m.occ[(r > 14) & (a > 1.0 + jag) & (a < 1.62 - jag)] = False; m.occ[(r > 17.4) & (a > .75) & (a < 2.1)] = False
    for k, n in ((1, 6), (2, 9), (5, 8)): m.occ[(np.abs(a - k * np.pi / 4) < .35) & (r > n + 2 * h(m.x + m.y)) & (r < 14.4)] = False
    for k in (3.5, 3.72): m.col[(np.abs(a - k) < .06) & (r > 14.4) & m.occ] = hx('a87a4c')
    m.col[(r > 14.4) & ((np.abs(a - .97) < .06) | (np.abs(a - 1.65) < .06)) & (r < 17.6)] = hx('a87a4c')
    return m

def slots(lv):  # data.gd 的塔位, 換成甲板上的方塊 (x, z)
    text = open(f'{HERE}/../../data.gd', encoding='utf8').read().split('const WAGON_SLOTS')[1].split('\n]')[0]
    row = [l for l in text.split('\n') if l.strip().startswith('[')][lv]
    return [(int(a) / 2, int(b) / 2) for a, b in re.findall(r'Vector2\((-?\d+), (-?\d+)\)', row)]

def where_(m, d, front): return (m.z > -d) if front else (m.z < -d)

def wreck(m, lv, s):
    """戰車越來越破: s = 1 (血量 75% 以下)、2 (50%)、3 (25%)。前一階段壞掉的下一階段還是壞的。塔位和樓梯不碰"""
    x0, L, posts, mid, cx = layout(lv); d = NARROW[lv]; x, y = m.x, m.y; z = m.z + d * 2; az = np.abs(m.z + d) + d; side, rail = LOOK[lv][1:]
    RAW, INK = hx('a87a4c'), hx('201f2c'); back = m.z < -d; free = np.abs(x - mid) > 10
    # 甲板的破洞和補丁: 找不碰塔位 (石座)、樓梯的地方, 先大後小
    room = lambda a, b, c, e: abs((a + b) / 2 - mid) > (b - a) / 2 + 11 and all(b < sx - 10 or a > sx + 10 or e < sz - 7 or c > sz + 10 for sx, sz in slots(lv))
    spots = []
    for wide, deep in ((24, 13), (17, 13), (20, 6), (13, 6), (8, 6), (6, 13)):
        for k in np.argsort(h(np.arange(200), wide, lv + 3.)):
            c = int(k) % 7 * 7 - 28; a = x0 + 4 + int(k) // 8 * (L - x0 - 8) // 25; b = a + wide
            lo, hi = c, c + deep  # 整塊的木板, 一塊或兩塊 (z 是小車縮過的)
            if b > L - 4 or hi > 20 or lo - d * 2 < -28: continue  # 再前面會被前欄杆擋住
            if room(a, b, lo - d * 2, hi - d * 2) and all(b + 5 < p or a - 5 > q or hi < u - 1 or lo > v + 1 for p, q, u, v in spots): spots.append((a, b, lo, hi))
    n = len(spots); holes = [0, min(n, 1 + lv // 3), min(n, 2 + lv), min(n, 4 + lv * 3 // 2)][s]
    for k, (a, b, lo, hi) in enumerate(spots[:holes]):
        jag = 3.5 * h(np.floor(z), k, 2.); q = (x >= a + jag) & (x <= b - 3.5 * h(np.floor(z), k, 6.)) & (z >= lo) & (z <= hi)
        lip = (x >= a - 1) & (x <= b + 1) & (z >= lo) & (z <= hi) & (y == DK); m.col[lip & ~q & ((x < a + 4) | (x > b - 4)) & (b - a > 7) & (h(np.floor(z / 2), k, 5.) < .7)] = RAW
        m.occ[q & (y > DK - 8) & (y <= DK + 1)] = False; m.col[(x >= a) & (x <= b) & (z >= lo - 2) & (z <= hi) & (y <= DK - 2) & (y > DK - 12) & m.occ] = INK  # 往下看是黑的
        m.put(q & (y >= DK - 9) & (y <= DK - 8), INK)
        m.put(q & (np.mod(x - x0, 9) < 2) & (y <= DK - 3) & (y > DK - 5), hx('48352e'))  # 露出來的橫樑
        if s == 3 and k % 2 == 0: bar(m, (a + 3, DK - 5, (lo + hi) / 2 - d * 2), (b - 1, DK + 4, (lo + hi) / 2 + 1 - d * 2), 1.3, hx(rail[1]))  # 翹起來的斷板
    for k, (a, b, lo, hi) in enumerate(spots[holes:holes + (s < 3) * (1 + min(lv, 2))]):  # 補丁: 兩塊新一點的木板斜斜釘上去
        mid_ = (lo + hi) / 2
        for o, t in ((-2, .12), (2, -.1)):
            q = (x >= a) & (x <= b) & (np.abs(z - mid_ - o - t * (x - (a + b) / 2)) <= 1.6) & (y == DK + 1); m.put(q, wood(x, z, 9, ('906f47', 'a87a4c', '87653f'), k)); m.put(q & ((np.abs(x - a - 2) < 1) | (np.abs(x - b + 2) < 1)) & (np.mod(z, 3) < 1), IRON[0])
    # 欄杆: 一格一格斷掉
    bays = [(a, b, f) for f in (1, 0) for a, b in zip(posts, posts[1:]) if abs((a + b) / 2 + 2 - mid) > 13]; bays.sort(key=lambda t: float(h(t[0] * .37, t[2] + 2., lv + 1.)))
    F, B = [t for t in bays if t[2]], [t for t in bays if not t[2]]; bays = [t for p in zip(F, B) for t in p]  # 一前一後輪流壞
    N = len(bays)
    for k, (a, b, front) in enumerate(bays[:[0, 2, max(3 if lv == 0 else 2, int(np.ceil(N * .6))), max(3, int(np.ceil(N * .85)))][s]]):
        where = (az >= 28) & (back != bool(front)) & free; row = np.floor(y / 2)
        lo, hi = a + 6 + np.floor(5 * h(row, k, 1.)), b - 2 - np.floor(6 * h(row, k, 2.)); q = where & (x > lo) & (x < hi) & (y > DK + 4); m.occ[q | where & (np.abs(z) > 33) & (x > a + 4) & (x < b) & (y > DK + 4)] = False  # 連掛在上面的毯子
        m.col[where & m.occ & (y > DK + 4) & (np.abs(z) < 33) & ((x == lo) | (x == hi))] = RAW
        if s >= 2 and k % 2 == 0: m.occ[where & (x > lo + 3) & (x < hi - 3) & (y > DK) & (z < 40)] = False  # 矮側板也破了
        zf = (33 if front else -27 + d * 2) - d * 2; e = min(b - 3, a + 19)
        if abs((a + e) / 2 - mid) > 18: bar(m, (a + 4, DK + 10, zf), (e, DK - 3 if front else DK + 2, zf + 1), 1.1, hx(rail[0])) if k % 2 == 0 else bar(m, (b, DK + 9, zf), (b - 15, DK - 5 if front else DK + 2, zf + 1), 1.1, hx(rail[1]))  # 一頭還釘著, 垂下來
        if s >= 2 and k % 2 == 1 or s == 3:  # 柱子: 折斷或歪掉 (四個角的留著)
            if a != posts[0] and abs(a + 2 - mid) > 14:
                p = where & (x >= a) & (x <= a + 4) & (az <= 34); cut = DK + 5 + 2 * h(x, k); m.occ[p & (y > cut)] = False; m.col[p & (y > cut - 2) & (y > DK + 3)] = RAW
                if k % 3 == 1: bar(m, (a + 2, DK + 5, (30 if front else -30 + d * 2) - d * 2), (a - 5, DK + 15, (32 if front else -31 + d * 2) - d * 2), 1.7, hx(rail[2]))
    for k, px in enumerate((x0, L)[:[0, int(lv == 0), 1 + int(lv == 0), 2][s]]):  # 車尾、車頭的欄杆
        q = (np.abs(x - px) < 3) & (np.abs(m.z + d + 4) < 13 - d + 2 * h(np.floor(y / 2), k)); m.occ[q & (y > DK + 3)] = False
    if s == 3:
        p = back & (x <= x0 + 4) & (az <= 34); cut = DK + 4 + 3 * h(x, 6.); m.occ[p & (y > cut)] = False; m.col[p & (y > cut - 2) & (y > DK + 2)] = RAW  # 車尾後面的角柱斷了
        bar(m, (x0 + 3, DK + 4, -29), (x0 + 15 - 6 * (lv == 0), DK + 1, -20), 1.7, hx(rail[2]))
        for k, (a, b, front) in enumerate(bays):  # 甲板的邊被咬掉一塊一塊
            e = (25 if front or room(a + 6, b - 2, -31, -26) else 28) + 3 * h(np.floor(x / 2), k, 9.); q = where_(m, d, front) & (az > e) & (x > a + 5 + 2 * h(z, k)) & (x < b - 1 - 2 * h(z, k, 1.)) & free & (y > DK - 7) & (y <= DK + 5) & (az <= 32); m.occ[q] = False
            m.put(where_(m, d, front) & (az > e) & (az <= 28) & (x > a + 5) & (x < b - 1) & free & (np.abs(y - DK + 8) < 1.1), INK)
        for k, (a, b, lo, hi) in enumerate(spots[holes:holes + 3]):  # 散在甲板上的斷板
            c = (lo + hi) / 2 - d * 2; bar(m, (a, DK + 1, c - 2), (b, DK + 2, c + 3), 1.2, hx(rail[(0, 1, 2)[k]]))
    # 車身側面: 輪子和樓梯中間看得到的地方破洞, 垂著一塊板子
    open_ = np.ones(L - x0 + 1, bool); X = np.arange(x0, L + 1)
    for c, r in [(c, 18) for c in cx] + [(mid, 11)]: open_[np.abs(X - c) < r] = False
    runs = [r for r in np.split(X[open_], np.nonzero(np.diff(X[open_]) > 1)[0] + 1) if len(r) >= 4]
    for k, r in enumerate(sorted(runs, key=len, reverse=True)[:[0, 1, 2, 9][s]]):
        a, b = r[0], r[-1]; c = (a + b) / 2; w = min(6, (b - a) / 2)
        q = (np.abs(x - c) < w - 1.5 * h(np.floor(y / 2), k)) & (y >= 17 + 2 * h(x, k)) & (y <= DK - 6 - 2 * h(x, k, 2.)) & (z >= 22) & (z < 30); m.occ[q] = False; m.col[(np.abs(x - c) < w + 2) & (y < DK - 4) & (z >= 20) & (z < 23) & m.occ] = INK
        if s >= 2: m.occ[(np.abs(x - c) < w + 1) & (y >= DK - 5) & (y <= DK - 1) & (z >= 31) & (z <= 32) & (h(np.floor(x / 2), k, 3.) < .7)] = False
        bar(m, (c - w * .5, DK - 3, 33 - d * 2), (c + w * .7, DK - 19, 34 - d * 2), 1.5, hx(side[1])); m.put((np.abs(x - c + w * .5) < 1) & (np.abs(y - DK + 3) < 1) & (np.abs(z - 34.5) < 1), IRON[3])
    for px in [(a + b) // 2 for a, b in zip(cx, cx[1:]) if (a + b) // 2 != mid] if lv >= 3 and s >= 2 else []:  # 紅布撕破
        m.occ[(np.abs(x - px) <= 7) & (z >= 30) & (z <= 31) & (y < (18 if s == 2 else 25) + 5 * h(np.floor((x - px) / 2), 4.) + (x - px) * .7)] = False
