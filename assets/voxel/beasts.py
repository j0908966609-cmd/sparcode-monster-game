# 另外三隻拉車的巨獸 (make_voxel.py 會用): 青蛙、鹿、高腳骨行獸。單位和座標見 make_voxel.py 開頭
# 造型照沙子軒的 Codex 圖 (art_drafts/codex_beasts_viewmatch_2026-12-23: beast_mossbear, beast_hornox, beast_stridelizard)
import numpy as np
from make_voxel import Model, PAL, hx, h as h_, blur, deck, BEASTS
h = lambda *a: h_(*(np.asarray(k, np.float64) for k in a))  # 低精度算出來的亂數每格動作不一樣, 走路時花紋會閃
FORWARD = 4.225 / 2  # 走路每一格前進幾個方塊 (view/actor.gd 的 STEP)
SHROOM = np.concatenate([PAL, [hx(c) for c in ('8f4030', 'b4553a', 'd08a5a')]])  # 蘑菇的紅

class Beast(Model):
    def __init__(s, name, pose, duty, bob):
        super().__init__(184, 140, 64, -8, -32); s.x, s.y, s.z = (a.astype(np.float32) for a in (s.x, s.y, s.z))
        n = BEASTS[name] - 4; k = pose - n
        s.walk = k < 0; s.t = pose / n if s.walk else 0.; s.ph = s.t * 2 * np.pi; s.n = n; s.duty = duty
        s.down = {1: 7, 2: 14, 3: 13}.get(k, 0) + (int(np.sin(s.ph * 2) > .3) * bob if s.walk else 0)
        s.asleep = k >= 2; s.k = k
        s.ground = s.y; s.y = s.y + np.float32(s.down)  # 身體的座標: 整個往下沉
    bow = 0  # 頭低多少 (y 往下): 低很多時要算的範圍也要跟著往下
    def box(s, a, b, r, ground=False):  # 只算這一塊, 快很多
        d = 0 if ground else s.down + s.bow; r = r + (0 if ground else s.bow)
        lo = np.minimum(a, b) - r - 2 - np.array([s.x0, d, s.z0]); hi = np.maximum(a, b) + r + 3 - np.array([s.x0, d, s.z0])
        return tuple(slice(int(max(p, 0)), int(max(q, 0))) for p, q in zip(lo, hi))
    def paint(s, q, m, c):
        s.occ[q] |= m; c = np.asarray(c, np.float32); s.col[q][m] = c if c.ndim == 1 else c[m]; s.glow[q][m] = False
    def tube(s, a, b, ra, rb, c, ground=False, bump=None):
        """一根頭尾粗細不同的管子。c: 顏色, 或 (x, y, z, 沿著管子 0～1) 算出來的顏色"""
        a, b = np.array(a, float), np.array(b, float); q = s.box(a, b, max(ra, rb) + 2, ground); d = b - a
        x, y, z = s.x[q], (s.ground if ground else s.y)[q], s.z[q]
        t = np.clip(((x - a[0]) * d[0] + (y - a[1]) * d[1] + (z - a[2]) * d[2]) / (d @ d + 1e-6), 0, 1)
        r = ra + (rb - ra) * t + (bump(x, y, z) if bump else 0)
        m = np.sqrt((x - a[0] - t * d[0]) ** 2 + (y - a[1] - t * d[1]) ** 2 + (z - a[2] - t * d[2]) ** 2) < r
        s.paint(q, m, c(x, y, z, t) if callable(c) else c)
    def blob(s, c0, r, c, ground=False, cut=None):
        c0, r = np.array(c0, float), np.array(r, float) * np.ones(3); q = s.box(c0 - r, c0 + r, 0, ground)
        x, y, z = s.x[q], (s.ground if ground else s.y)[q], s.z[q]
        d = np.sqrt(((x - c0[0]) / r[0]) ** 2 + ((y - c0[1]) / r[1]) ** 2 + ((z - c0[2]) / r[2]) ** 2)
        m = d < 1
        if cut: m &= cut(x, y, z)
        s.paint(q, m, c(x, y, z, d) if callable(c) else c)
    def shine(s, m, c):  # 自己發光
        s.put(m, c); s.glow |= m
    def ell(s, c, r): return (np.sqrt(((s.x - c[0]) / r[0]) ** 2 + ((s.y - c[1]) / r[1]) ** 2 + ((s.z - c[2]) / r[2]) ** 2) - 1) * min(r)
    def step(s, late, lift):
        """這隻腳現在離站的位置多遠 (前後, 高度): 踩著的時候剛好跟著地往後退, 腳才不會滑"""
        if not s.walk: return 0., 0.
        t = (s.t + late) % 1.; far = s.n * FORWARD * s.duty
        if t < s.duty: return far * (.5 - t / s.duty), 0.
        u = (t - s.duty) / (1 - s.duty); return far * (u * u * (3 - 2 * u) - .5), lift * np.sin(u * np.pi)

def smin(a, b, k=9): q = np.clip(.5 + .5 * (b - a) / k, 0, 1); return b * (1 - q) + a * q - k * q * (1 - q)
def knee(a, b, l1, l2, side):
    """兩截的腿: 大腿根 a、腳踝 b, 膝蓋在哪 (side: 1 往前彎, -1 往後彎)"""
    a, b = np.array(a, float), np.array(b, float); d = b - a; L = np.linalg.norm(d); D = min(L, (l1 + l2) * .995)
    t = (l1 * l1 - l2 * l2 + D * D) / (2 * D); up = np.sqrt(max(l1 * l1 - t * t, 0)); n = np.array([-d[1], d[0], 0]) / (np.hypot(d[0], d[1]) + 1e-6)
    return a + d / L * t + n * up * side
def pick(v, cuts, names):  # 照數字分階上色
    c = np.zeros(np.shape(v) + (3,)); c[...] = hx(names[0])
    for t, n in zip(cuts, names[1:]): c[v > t] = hx(n)
    return c
def spots(x, y, z, w, seed, r):  # 不規則的圓點, 回傳離點心多遠 (0～1 在點裡)
    best = np.full(np.shape(x), 9., np.float32)
    i0, j0, k0 = (np.floor(a / w) for a in (x, y, z))
    for di in (-1, 0, 1):
        for dj in (-1, 0, 1):
            for dk in (-1, 0, 1):
                i, j, k = i0 + di, j0 + dj, k0 + dk; e = h(i + seed, j, k); f = h(i, j + seed, k + 9.); g = h(i + 5., j, k + seed)
                d = np.sqrt((x - (i + .2 + .6 * e) * w) ** 2 + (y - (j + .2 + .6 * f) * w) ** 2 + (z - (k + .2 + .6 * g) * w) ** 2) / (r * (.55 + .75 * h(i, j, k + seed)))
                best = np.minimum(best, d)
    return best

# ───────── 青蛙 (蕈背巨蟾) ─────────
def shroom(m, x, y, z, r, tilt=0.):
    """r: 傘多寬。傘要扁、柄要長: 鏡頭從斜上方看, 不這樣只看得到一顆球"""
    m.tube((x - tilt * r * .5, y - r * 1.25, z), (x, y, z), r * .34, r * .26, lambda X, Y, Z, t: pick(np.sin(X * 1.7) + .4 * h(np.floor(X), np.floor(Y / 3)), (-.3, .8), ('aaa28d', 'c8b88e', 'e0d0a4')))
    m.blob((x, y, z), (r * .88, r * .24, r * .52), lambda X, Y, Z, d: pick(np.mod(X, 3), (1.4,), ('c09d68', 'c8b88e')))  # 傘的下面
    def cap(X, Y, Z, d):
        c = pick((Y - y) / (r * .62) - .10 * (X - x) / r + .12 * h(np.floor(X / 3), np.floor(Z / 2)), (.30, .74), ('8f4030', 'b4553a', 'd08a5a'))
        dot = spots(X, Y, Z, r * .55, x, max(r * .15, 1.3)) < 1; c[dot] = hx('e0d0a4'); c[Y < y + 1.3] = hx('7a4038'); return c
    m.blob((x, y, z), (r, r * .62, r * .60), cap, cut=lambda X, Y, Z: Y >= y)
def skin(x, y, z, t=0):
    v = np.sin(x * .13 + 2 * np.sin(y * .09)) + np.sin(z * .16 + x * .05) + .9 * h(np.floor(x / 3), np.floor(y / 2), np.floor(z / 3)); c = pick(v, (-1.1, 1.75), ('494130', '5d5829', '6f7230'))
    d = spots(x, y, z, 8.5, 3., 2.3); c[d < 1] = hx('7d5a3c'); c[d < .6] = hx('a87a4c'); return c
def wart(x, y, z): return 1.1 * np.clip(1.2 - spots(x, y, z, 8.5, 3., 2.3), 0, 1)
def toad(pose):
    m = Beast('toad', pose, .7, 1); m.pal = SHROOM; x, y, z = m.x, m.y, m.z; az = np.abs(z)
    # 後腿折起來, 前腿往外撐
    for hipx, footx, lz, late, back in ((26, 13, -18, .5, 1), (100, 111, -20, .75, 0), (24, 12, 21, 0., 1), (98, 112, 23, .25, 0)):
        fx, up = m.step(late, 7); f = np.array([footx + fx, 5 + up, lz * 1.16]); hip = np.array([hipx, 32. - m.down, lz * .86]); far = lz < 0
        dark = (lambda X, Y, Z, t: np.array(skin(X, Y, Z)) * .72) if far else skin
        k = knee(hip, f + [0, 5, 0], 23 if back else 18, 20 if back else 17, 1 if back else -1); k[2] = lz * 1.08
        m.tube(hip, k, 14 if back else 12.5, 10.5, dark, True, wart); m.tube(k, f + [0, 4, 0], 10, 7.5, dark, True, wart)
        m.blob(f + [3, 0, 0], (11, 5.6, 8.5), dark, True)
        for a in (-6, 0, 6): m.tube(f + [6, -1.5, a], f + [14 - abs(a) * .3, -2.6, a * 1.35], 3.6, 3., hx('7d5a3c' if far else 'a87a4c'), True); m.blob(f + [15 - abs(a) * .3, -2.4, a * 1.4], 2.8, hx('aaa28d' if far else 'e0d0a4'), True)
    puff = 1.2 * np.sin(m.ph * 2) if m.walk else {2: -1., 3: 1.5}.get(m.k, 0.)  # 喉嚨一鼓一縮
    body = smin(m.ell((46, 40, 0), (46, 28, 25)), m.ell((92, 42, 0), (34, 26, 26)), 12)
    nod = 1.3 * np.sin(m.ph * 2 + .8) if m.walk else {2: -3, 3: -2.5}.get(m.k, 0); m.y = y = y - nod * np.clip((x - 96) / 20, 0, 1)
    skull = smin(m.ell((128, 56, 0), (33, 17, 24)), m.ell((146, 50, 0), (21, 12, 19)), 7); jaw = m.ell((128, 40 - puff * .4, 0), (33, 19 + puff, 26 + puff))
    f = smin(smin(body, smin(skull, jaw, 3), 8), 99., 1) - wart(x, y, z) * .9
    near = f < 0; c = skin(x, y, z)
    c[(y < 24 + 3 * np.sin(x * .3)) & (x < 104)] = hx('644e34')
    lip = 50 + .0045 * (x - 122) ** 2 * (x < 150) + np.where(x >= 150, 3.5 + (x - 150) * .1, 0)  # 嘴: 往後往上翹
    head = x > 104 + .25 * np.abs(y - 45); low = head & (y < lip)
    c[low] = pick(h(np.floor(x / 4), np.floor(y / 3), np.floor(z / 4)), (.38, .8), ('aaa28d', 'c8b88e', 'e0d0a4'))[low]; c[low & (y < 27)] = hx('a87a4c')
    m.put(near, c)
    mouth = head & (np.abs(y - lip) < 1.1) & (blur(m.occ, 1) > .2) & (x > 108); m.put(mouth & near, hx('2e2427')); m.put(head & near & (np.abs(y - lip + 2.6) < 1.), hx('e0d0a4'))
    m.put(near & (((x - 158) / 1.8) ** 2 + ((y - 59) / 1.4) ** 2 < 1) & (z > 0), hx('2e2427'))
    # 青苔: 從平台下面往身體兩側垂
    hem = 47 - 7 * np.abs(np.mod(x / 9 + h(np.floor(x / 9), 2.) * .3, 1) - .5) * 2 - 6 * h(np.floor(x / 4), 5.)
    moss = (smin(body, 99., 1) < 2.2) & (y > hem) & (x < 108) & (x > 4); th = y + 6 * h(np.floor(x / 5), 3.); u = np.mod(x / 5 + .15 * np.mod(th, 9), 1); v = np.mod(th / 9, 1); lump = np.abs(u - .5) < .55 * v + .12
    c = pick(u, (.45,), ('7e793c', '6f7230')); c[v < .34] = hx('5d5829'); c[~lump] = hx('494130'); m.put(moss, c)
    # 眼睛: 大大的金色, 上面有厚眼皮
    for sg in (-1, 1):
        ex, ey, ez = 132, 63, sg * 15; m.blob((ex, ey, ez), (12.5, 10, 9.5), skin)
        if sg < 0: continue
        u, v = x - ex - 1, ((y - ey) - (z - ez)) / 1.3 - .5; q = np.sqrt(u * u + v * v); face = (y - ey) + (z - ez) > 4; face &= m.ell((ex, ey, ez), (14, 11.5, 11)) < 0  # 對著鏡頭的那一面
        m.put(face & (q < 9.2), hx('48352e')); m.put(face & (q < 8), hx('201f2c'))
        if m.asleep: m.put(face & (q < 8), hx('6e523a')); m.put(face & (q < 8) & (np.abs(v + 1) < .9), hx('201f2c')); continue
        m.shine(face & (q < 6.9), hx('d9963a')); m.shine(face & (q < 6.9) & (v < -2), hx('f0c05c')); m.put(face & (np.sqrt(((u - 1) / 3.1) ** 2 + ((v - .3) / 3.4) ** 2) < 1), hx('201f2c')); m.shine(face & (np.abs(u + .8) < 1.1) & (np.abs(v - 2.2) < 1.1), hx('fff0c8'))
        m.put(face & (q < 9.2) & (v > 5.2), hx('6e523a'))
    band = np.abs(x - 101 - (y - 40) * .30) < 2.8  # 皮帶
    m.put(band & (blur(m.occ, 1) > .3) & (y > 18), np.where((np.abs(x - 101 - (y - 40) * .30) > 1.8)[..., None], hx('48352e'), hx('75503a')))
    m.blob((104, 50, 29), (3.6, 3.6, 3), hx('af8b46'))
    for a in ((104, 88, -12, 17), (100, 74, 8, 9), (6, 58, 14, 12), (25, 42, 27, 12.5), (80, 46, 28, 12), (71, 29, 28, 5), (12, 32, 25, 5), (-1, 48, 6, 6)): shroom(m, *a)
    deck(m, m.down, (8, 40, 14), 26, 27); return m

# ───────── 鹿 (樹角巨靈) ─────────
def bark(x, y, z, t=0):
    v = np.sin(x * .9 + 2.2 * np.sin(y * .16 + z * .2) + z * .7); return pick(v + .5 * h(np.floor(x / 2), np.floor(y / 7), np.floor(z / 2)), (-.75, .75, 1.3), ('48352e', '5b4530', '6e523a', '7d5a3c'))
def elk(pose):
    m = Beast('elk', pose, .65, 1); x, y, z = m.x, m.y, m.z; az = np.abs(z)
    for hipx, footx, lz, late, back in ((22, 18, -13, .5, 1), (92, 95, -13, .75, 0), (20, 16, 14, 0., 1), (91, 95, 15, .25, 0)):
        fx, up = m.step(late, 11); f = np.array([footx + fx, 4 + up, lz * 1.12]); hip = np.array([hipx, 50. - m.down, lz * .8]); far = lz < 0
        col = (lambda X, Y, Z, t: bark(X, Y, Z) * .72) if far else bark
        k = knee(hip, f + [0, 6, 0], 24, 27 if back else 25, 1 if back else -1); k[2] = lz * 1.05
        if back: k2 = f + [-3 - up * .5, 15, 0]
        else: k2 = f + [-1 - up * .8, 14, 0]
        m.tube(hip, k, 13 if back else 11.5, 7.2, col, True); m.tube(k, k2, 6.6, 4.8, col, True); m.tube(k2, f + [0, 3, 0], 4.8, 5.4, col, True)
        for sg in (-1, 1): m.tube(f + [0, -1, sg * 2.6], f + [6, -2, sg * 3.2], 3.6, 2.6, hx('857e6a' if far else 'c09d68'), True)
        for a in range(3): e = a * 2.1 + hipx; m.tube(k + [np.cos(e) * 5, 0, 3 * np.sin(e)], k2 + [np.cos(e + 1) * 5.5, -4, 3], 1.7, 1.1, hx('48352e' if far else '87653f'), True)  # 纏在腿上的樹根
    nod = 1.8 * np.sin(m.ph * 2 + .8) if m.walk else {1: -3, 2: -9, 3: -8}.get(m.k, 0); w = np.clip((x - 98) / 34, 0, 1)
    body = smin(m.ell((40, 52, 0), (38, 17, 20)), m.ell((86, 54, 0), (25, 20, 20)), 12); y0 = y; m.y = y = y - nod * w
    neck = np.full(x.shape, 99., np.float32)
    for (a, b, ra, rb) in (((94, 58), (112, 72), 18, 14), ((112, 72), (126, 82), 14, 10)):
        d = np.array(b, float) - a; t = np.clip(((x - a[0]) * d[0] + (y - a[1]) * d[1]) / (d @ d), 0, 1); neck = np.minimum(neck, np.sqrt((x - a[0] - t * d[0]) ** 2 + (y - a[1] - t * d[1]) ** 2 + z * z) - ra - (rb - ra) * t)
    f = smin(body, neck, 7)
    th = np.arctan2(y - 50, az + .01) * 24; W, H = 7., 11.; vv = th + .15 * x + np.where(x > 98, (x - 98) * .8, 0); j = np.floor(vv / H); u = x + .3 * th + h(j, 1.) * 7; i = np.floor(u / W); fu = u / W - i; fv = vv / H - j + .3 * (h(i, j) - .5)
    inside = np.abs(fu - .5) < .5 * np.clip(fv * 1.6 + .05, 0, 1); f = f - np.where(inside, 2.6 * np.clip(1.1 - fv, 0, 1), 0)  # 一撮一撮的樹皮和葉子
    hem = 34 - 9 * np.abs(np.mod(x / 9 + h(np.floor(x / 9), 2.) * .3, 1) - .5) * 2 - 6 * h(np.floor(x / 4), 5.); skirt = (np.abs(az - 18 + .003 * (x - 58) ** 2) < 2.6) & (y > hem) & (y < 50) & (x > 6) & (x < 106)
    mane = (az < 9) & (x > 104) & (x < 128) & (y < 74) & (y > 52 + (x - 104) * .55 - 9 * np.abs(np.mod(x / 6, 1) - .5) * 2)
    c = pick(fu, (.42,), ('6e523a', '5b4530')); c[fv > .72] = hx('48352e'); leafy = (y0 + 11 * h(i, j, 4.) > 58) | (h(np.floor(i / 2), np.floor(j / 2), 6.) < .2)
    g = pick(fu, (.42,), ('7e793c', '6f7230')); g[fv > .72] = hx('5d5829'); c[leafy] = g[leafy]; c[~inside] = hx('3a2c29'); m.put((f < 0) | skirt | mane, c)
    # 臉: 雕過的木頭面具
    def wood_(X, Y, Z, t): return pick(np.sin((Y + X * .8) * .8 + Z * .5) + .5 * h(np.floor(X / 3), np.floor(Y / 2)), (-.45, .95), ('87653f', 'a87a4c', 'c09d68'))
    m.tube((124, 86, 0), (133, 84, 0), 9.5, 8.6, wood_); m.tube((131, 84, 0), (157, 63, 0), 7.8, 4.2, wood_); m.tube((126, 78, 0), (150, 61, 0), 6, 3.2, hx('75503a'))
    m.blob((158, 63, 3), (1.6, 1.4, 2.5), hx('2e2427')); m.tube((139, 70, 6.6), (156, 58.5, 3.6), .9, .8, hx('48352e'))
    for sg in (-1, 1): m.tube((121, 87, sg * 8), (108, 89, sg * 15), 4, 1.4, hx('6e523a')); m.tube((119, 87.5, sg * 9.6), (111, 89, sg * 14.6), 1.8, .8, hx('a87a4c'))
    u, v = x - 134, (y - 84) - (z - 6) * .8 + (x - 134) * .5; eye = m.occ & (z > 2) & (y > 72)
    m.put(eye & ((u / 5.2) ** 2 + (v / 3.6) ** 2 < 1), hx('2e2427'))
    if not m.asleep: m.shine(eye & ((u / 3.4) ** 2 + (v / 2.1) ** 2 < 1), hx('f0b04c'))
    # 樹枝一樣的角: 左右各一枝, 往後往上分叉
    horn = lambda X, Y, Z, t: pick(np.sin((X + Y) * .8 + Z) + .4 * h(np.floor(X / 2), np.floor(Y / 2)), (-.2, .85), ('5b4530', '6e523a', 'a87a4c'))
    def branch(P, r0, r1):
        for a, (p, q) in enumerate(zip(P, P[1:])): n = len(P) - 1; m.tube(p, q, r0 + (r1 - r0) * a / n, r0 + (r1 - r0) * (a + 1) / n, horn)
    tips = []
    for sg in (-1, 1):  # 兩枝錯開一點, 才不會疊成一團
        o, e = (0, 0) if sg > 0 else (9, 5); Z = lambda v: sg * v
        branch([(125, 92, Z(4)), (117, 101, Z(8)), (107 + o, 106, Z(13)), (98 + o, 108 + e, Z(17)), (91 + o, 115 + e, Z(18))], 2.9, .9)
        branch([(117, 101, Z(8)), (110 + o, 112, Z(10)), (106 + o, 122 + e, Z(10)), (99 + o, 128 + e, Z(11))], 2.1, .8); branch([(107 + o, 118, Z(10)), (112 + o, 127 + e, Z(10))], 1.4, .7)
        branch([(127, 92, Z(5)), (128, 105, Z(8)), (123 + o, 117, Z(10)), (126 + o, 128 + e, Z(10)), (122 + o, 134, Z(10))], 2.7, .8); branch([(128, 106, Z(8)), (138, 114, Z(11)), (141 + o, 125 + e, Z(11))], 1.9, .8)
        branch([(129, 92, Z(5)), (141, 97, Z(9)), (151, 104, Z(12)), (155, 115, Z(11))], 2.3, .8); branch([(141, 97, Z(9)), (152, 96, Z(13)), (160, 101, Z(14))], 1.5, .7)
        tips += [(124 + o, 118, Z(10), 4.8), (140 + o, 119, Z(11), 3.8)] + ([(99, 108, 17, 4), (107, 120, 10, 3.4), (152, 105, 12, 3.6)] if sg > 0 else [])
    for a, b, c_, r in tips:  # 角上的小蘑菇, 夜裡自己亮
        m.tube((a, b - 2, c_), (a, b + r, c_), 1.1, 1.1, hx('c8b88e')); q = np.sqrt(((x - a) / r) ** 2 + ((y - b - r) / (r * .75)) ** 2 + ((z - c_) / (r * .6)) ** 2) < 1; q &= y >= b + r - .5; m.shine(q, hx('d9963a')); m.shine(q & (y > b + r + 1.1), hx('f7d48a'))
    # 青石板: 大腿、肩膀
    for px, py, r in ((21, 47, 8.5), (90, 45, 8)):
        a = np.maximum(np.abs(x - px + .2 * (y - py)) / r, np.abs(y0 - py) / (r * 1.15)); d = np.maximum(a, (np.abs(x - px) + np.abs(y0 - py)) / (r * 1.5)); q = (d < 1) & (blur(m.occ, 1) > .15) & (z > 8) & (blur(m.occ, 1) < .95)
        m.put(q, pick(-d + .25 * h(np.floor((x + y0) / 4), np.floor(y0 / 3), px), (-.80, -.35), ('5f6062', '8f8c80', 'aaa28d')))
    band = np.abs(x - 95 - (y - 50) * .5) < 3.6; m.put(band & (blur(m.occ, 1) > .3) & (y > 36) & (y < 80), np.where((np.abs(x - 95 - (y - 50) * .5) > 2.5)[..., None], hx('48352e'), hx('906f47')))  # 木軛
    m.blob((99, 57, 20), (3.4, 3.4, 3), hx('c09d68')); deck(m, m.down, (6, 48, 11), 36); return m

# ───────── 高腳骨行獸 (白色、細腿) ─────────
def bone(x, y, z, t=0): return pick(h(np.floor((x + y * .5) / 4), np.floor(y / 3), np.floor(z / 4)), (.24, .62), ('aaa28d', 'c8b88e', 'e0d0a4'))
def strider(pose):
    m = Beast('strider', pose, .62, 2); x, y, z = m.x, m.y, m.z; hide = ('494130', '5d5829', '776449')
    for hipx, footx, lz, late, back in ((22, 18, -11, .5, 1), (88, 92, -11, .75, 0), (20, 16, 13, 0., 1), (87, 92, 13, .25, 0)):  # 又細又長的腿: 膝蓋、腳踝鼓起來一節
        fx, up = m.step(late, 15); f = np.array([footx + fx, 5 + up, lz * 1.25]); hip = np.array([hipx, 52. - m.down, lz * .85]); far = lz < 0
        skin_ = hx('48352e' if far else '6e523a'); plate = hx('857e6a' if far else 'c8b88e'); lite = hx('aaa28d' if far else 'e0d0a4')
        k = knee(hip, f + [0, 9, 0], 21, 24, 1 if back else -1); k[2] = lz * 1.1; an = f + [-1 - up * .35, 9, 0]
        m.tube(hip, hip + (k - hip) * .6, 7.4, 3.4, skin_, True); m.tube(hip + (k - hip) * .5, k, 3.4, 2.3, skin_, True); m.tube(k, an, 2.1, 1.9, skin_, True); m.tube(an, f, 2.3, 2.7, skin_, True)
        out = np.array([0, 0, 1.4]); m.tube(hip + (k - hip) * .5 + out, k + out, 2.7, 1.5, plate, True); m.tube(k + (an - k) * .45 + out, k + (an - k) * .92 + out, 1.2, 1.7, plate, True)
        m.blob(k, 3.1, lite, True); m.blob(an, 2.8, plate, True); m.blob(k + (an - k) * .45, 2.3, skin_, True)
        for a in (-1, 0, 1): t0 = f + [1, -2, a * 1.6]; t1 = f + [8 - abs(a) * 1.5, -3 - up * .15, a * 4.2]; m.tube(t0, t1, 2.2, 1.8, skin_, True); m.tube(t1, t1 + [4.5, -.8, a * .6], 1.9, .8, lite, True)
        m.tube(f + [-1, -2, 0], f + [-6, -3.3, 0], 1.7, .8, lite, True)
    body = smin(m.ell((44, 55, 0), (40, 13, 17)), m.ell((84, 56, 0), (22, 15, 16)), 10); near = body < 0
    c = pick(np.sin(x * .55 + np.sin(y * .5) * 1.6) + h(np.floor(x / 3), np.floor(y / 2), np.floor(z / 3)), (.1, 1.2), hide); m.put(near, c)
    for i, px in enumerate(range(36, 80, 11)): m.blob((px, 47, 0), (3.4, 9, 17.4), hx('48352e'), cut=lambda X, Y, Z: Y < 53)  # 肋骨中間的暗縫
    # 骨板: 一片疊一片, 邊緣描深
    for px, py, rx, ry, r in ((19, 55, 15, 12, 1), (87, 54, 14, 13, 1), (39, 60, 9, 7, 0), (69, 60, 9, 7, 0), (30, 50, 7, 8, 0), (76, 49, 7, 8, 0)):
        d = np.sqrt(((x - px + .25 * (y - py)) / rx) ** 2 + ((y - py) / ry) ** 2); q = (d < 1) & (body < 2.4) & (body > -3) & (z > 3); cc = bone(x, y, z); cc[d > .86] = hx('857e6a'); cc[(np.abs(y - py - (x - px) * .5 - 2) < .9) & (d < .8)] = hx('aaa28d'); m.put(q, cc)
    nod = 2.2 * np.sin(m.ph * 2 + .9) if m.walk else {1: -3, 2: -8, 3: -7}.get(m.k, 0); sway = 1.6 * np.sin(m.ph * 2 + .3) if m.walk else 0
    N = [(94, 60), (108, 67), (118, 78), (125, 91), (134, 100)]; R = [12, 9.6, 8, 6.9, 6.4]; N = [(a + sway * i / 4, b + nod * (i / 4) ** 1.5) for i, (a, b) in enumerate(N)]
    for i in range(4):
        a, b = (*N[i], 0), (*N[i + 1], 0); m.tube(a, b, R[i], R[i + 1], hx('5d5829'))
    for i in range(4):  # 脖子上面一節一節的骨板
        for t in (.0, .5):
            p = np.array(N[i]) * (1 - t) + np.array(N[i + 1]) * t; q = np.array(N[i]) * (1 - t - .46) + np.array(N[i + 1]) * (t + .46); d = (q - p) / np.linalg.norm(q - p); up = np.array([-d[1], d[0]]) * R[i] * .32; r = R[i] * .84
            m.tube((*(p + up), 1.6), (*(q + up), 1.6), r, r * .9, lambda X, Y, Z, T: np.where((T < .12)[..., None], hx('aaa28d'), bone(X, Y, Z)))
    hx_, hy = N[-1]; P = lambda a, b, c_: (hx_ + a, hy + b, c_)
    m.tube(P(-1, 1, 0), P(9, 0, 0), 7.6, 6.6, bone); m.tube(P(8, 0, 0), P(24, -8, 0), 5.8, 3.4, bone); m.tube(P(6, -5, 0), P(20, -11, 0), 3.4, 2., hx('aaa28d')); m.tube(P(10, -6.2, 5), P(23, -11.4, 2.5), .8, .7, hx('48352e'))
    for sg in (-1, 1): m.tube(P(0, 6, sg * 4), P(-8, 11, sg * 7), 2.2, 1.8, hx('a87a4c')); m.tube(P(-8, 11, sg * 7), P(-18, 12, sg * 10), 1.8, .7, hx('75503a'))
    u = x - hx_ - 9; v = (y - hy - 1) - (z - 5) * .7 + u * .45; face = m.occ & (z > 2) & (y > hy - 7)  # 窄窄的眼睛, 上面壓著眉甲 (照沙子軒 #423 的銳眼版)
    m.put(face & (np.abs(u) < 5.4) & (np.abs(v - .2) < 3.5 - np.abs(u) * .34), hx('2e2427'))
    if not m.asleep: m.shine(face & (np.abs(u - .4) < 3.6) & (np.abs(v) < 2.3 - np.abs(u) * .35), hx('f0a040')); m.put(face & (np.abs(u - .8) < .8) & (np.abs(v) < 2), hx('2e2427'))
    m.tube(P(3, 8.4, 5), P(15, 2.6, 4.4), 1.6, 1., hx('e0d0a4'))
    m.put(m.occ & (np.abs(x - hx_ - 24) < 1.4) & (np.abs(y - hy + 6) < 1.2) & (z > 0), hx('48352e'))
    band = np.abs(x - 96 - (y - 56) * .35) < 3; m.put(band & (blur(m.occ, 1) > .3) & (y > 38) & (y < 78), np.where((np.abs(x - 96 - (y - 56) * .35) > 2)[..., None], hx('48352e'), hx('a87a4c')))
    m.blob((98, 60, 15), (3, 3, 3), hx('af8b46')); deck(m, m.down, (6, 53, 10), 40); return m

# ───────── 骨面巨鹿 (凱昀 12/27 用 Gemini 生的設計圖: 灰褐長毛、骨頭面具、一片一片的骨板、胸前兩盞燈籠) ─────────
def coat(x, y, z, t=0):  # 腿上的毛: 一束一束往下
    u = np.floor((x + z * .7) / 3); return pick(h(u, np.floor((y + 9 * h(u, 3.)) / 8), 4.) + .25 * np.sin(y * .5 + u), (.16, .52, 1.02), ('3a2c29', '48352e', '5b4530', '655442'))
def plate(m, px, py, rx, ry, seed, lean=.2, thick=2, far=9):
    """貼在最外面的一片骨板 (毛、大腿外面都蓋得上去): 邊緣缺角, 下緣描深, 上面有裂縫。py 照身體的座標"""
    y = m.y[:, :, 40]; x = m.x[:, :, 40]; front = m.occ[:, :, 32:]; out = np.where(front.any(2), front.shape[2] - 1 - front[:, :, ::-1].argmax(2), -9)  # 每個 (x, y) 最靠近鏡頭的方塊
    dx, dy = x - px + lean * (y - py), y - py; a = np.arctan2(dy / ry, dx / rx)
    d = np.sqrt((dx / rx) ** 2 + (dy / ry) ** 2) * (1 + .12 * np.sin(a * 5 + seed) + .07 * np.sin(a * 8 + seed * 2)); k = (d < 1) & (out > 3)
    mid = np.median(out[k]) if k.any() else 0; k &= np.abs(out - mid) < far
    c = pick(dy / ry * .45 + .32 * h(np.floor((x + y) / 4), np.floor(y / 3), seed), (-.16, .40), ('857e6a', 'aaa28d', 'c8b88e'))
    crack = (np.abs(dy - dx * .8 - 1.2 * np.sin(dx * .7 + seed)) < .6) & (np.abs(dx) < rx * .7) | (np.abs(dx + dy * .5 + 1.2 * np.sin(dy * .8 + seed)) < .55) & (dy > ry * .1) & (rx > 7)
    c[crack] = hx('655442'); c[(d > .80) & (dy < 0)] = hx('73716b')
    A, B = np.nonzero((d < 1.12 + 1.1 / min(rx, ry)) & (out > 3) & (np.abs(out - mid) < far)); m.col[A, B, 32 + out[A, B]] = hx('2e2427')  # 骨板下面的影子
    for q in range(1, thick + 1):
        e = k & (d < 1.06 - .08 * q); A, B = np.nonzero(e); C = np.minimum(32 + out[e] + q, 63); m.occ[A, B, C] = True; m.col[A, B, C] = c[e]; m.glow[A, B, C] = False
def stag(pose):
    m = Beast('stag', pose, .65, 1); x, y, z = m.x, m.y, m.z; az = np.abs(z)
    for hipx, footx, lz, late, back in ((33, 37, -13, .5, 1), (80, 73, -13, .75, 0), (21, 15, 15, 0., 1), (89, 93, 16, .25, 0)):  # 遠側的腿往中間、往鏡頭這邊站, 才不會整條被肚子擋住
        fx, up = m.step(late, 10); f = np.array([footx + fx, 4 + up, lz * 1.1 if lz > 0 else 5.]); hip = np.array([hipx, 48. - m.down, lz * .8]); far = lz < 0
        dim = .74 if far else 1.; col = lambda X, Y, Z, t: coat(X, Y, Z) * dim
        k = knee(hip, f + [0, 8, 0], 22, 25 if back else 23, 1 if back else -1); k[2] = lz * 1.04 if lz > 0 else -2.; an = f + [-2 - up * .5, 13, 0]
        m.tube(hip, k, 15.5 if back else 14, 9.6, col, True); m.tube(k, an, 8.8, 6.6, col, True); m.tube(an, f + [0, 4, 0], 6.8, 7.6, col, True)
        for a in range(5): e = a * 1.26; p = f + [6.2 * np.cos(e), 7, 5.6 * np.sin(e)]; m.tube(p, p + [np.cos(e) * 1.6, -5.5, np.sin(e) * 1.4], 2.6, 1., col, True)  # 蹄子上面垂下來的毛
        for sg in (-1, 1): m.tube(f + [1, -.6, sg * 3], f + [8, -1.8, sg * 3.6], 4.4, 3., lambda X, Y, Z, t: pick(t, (.3, .7), ('48352e', '655442', '857e6a')), True)  # 兩瓣的蹄
        b, lite = (hx('655442'), hx('73716b')) if far else (hx('aaa28d'), hx('c8b88e')); out = np.array([1.5, 0, 6.2 if not far else 5]); up_, lo = k + (an - k) * .5 + out, an + (f - an) * .35 + out + [1, 0, .6]
        m.tube(up_, lo, 2.6, 2.4, b, True)  # 綁在小腿上的長骨頭
        for sg in (-1, 1): m.blob(up_ + [sg * 2, 1, 0], 2.7, lite, True); m.blob(lo + [sg * 2, -1, 0], 2.7, lite, True)
        if not back: m.blob(k + [1, 0, 8.6 if not far else 6], (4., 5.4, 2.6), b, True)  # 膝蓋上的骨板
    nod = 1.8 * np.sin(m.ph * 2 + .8) if m.walk else {1: -4, 2: -18, 3: -16.5}.get(m.k, 0); w = np.clip((x - 88) / 24, 0, 1); m.bow = max(int(-nod), 0)
    body = smin(m.ell((38, 50, 0), (37, 18.5, 22)), m.ell((82, 51, 0), (28, 22, 23)), 12); y0 = y; m.y = y = y - nod * w
    neck = np.full(x.shape, 99., np.float32)
    for a, b, ra, rb in (((90, 54), (106, 70), 20, 16.5), ((106, 70), (120, 85), 16.5, 11)):
        d = np.array(b, float) - a; t = np.clip(((x - a[0]) * d[0] + (y - a[1]) * d[1]) / (d @ d), 0, 1); neck = np.minimum(neck, np.sqrt((x - a[0] - t * d[0]) ** 2 + (y - a[1] - t * d[1]) ** 2 + z * z) - ra - (rb - ra) * t)
    f = smin(body, neck, 8)
    # 長毛: 一束一束往下尖
    th = np.arctan2(y - 50, az + .01) * 25; W, H = 6., 13.; vv = th + .12 * x + np.where(x > 96, (x - 96) * .9, 0); j = np.floor(vv / H); u = x + .3 * th + h(j, 1.) * 7; i = np.floor(u / W); fu = u / W - i; fv = vv / H - j + .35 * (h(i, j) - .5)
    inside = np.abs(fu - .5) < .5 * np.clip(fv * 1.6 + .05, 0, 1); f = f - np.where(inside, 2.6 * np.clip(1.1 - fv, 0, 1), 0)
    tuft = 9 * np.abs(np.mod(x / 7 + h(np.floor(x / 7), 2.) * .3, 1) - .5) * 2 + 6 * h(np.floor(x / 3.5), 5.)
    skirt = (np.abs(az - 20 + .003 * (x - 58) ** 2) < 2.8) & (y > 41 - tuft * .5) & (y < 50) & (x > 6) & (x < 100)
    mane = (az < 13 - .1 * np.abs(x - 106)) & (x > 94) & (x < 126) & (y < 74) & (y > 40 + np.maximum(x - 98, 0) * 1.05 - tuft * .8)  # 胸前的長鬃毛
    c = pick(fu, (.42,), ('655442', '5b4530')); c[fv > .70] = hx('48352e'); lite = h(i, j, 8.) < .16; c[lite & (fv < .5)] = hx('776449'); c[~inside] = hx('3a2c29'); c[(y0 < 38) & (h(i, j, 2.) < .5)] = hx('48352e'); m.put((f < 0) | skirt | mane, c)
    m.tube((6, 58, 0), (0, 47, 2), 6, 5, coat); m.tube((0, 47, 2), (-3, 34, 3), 5, 1.5, coat)  # 尾巴
    # 皮鞍: 從平台下面蓋到肚子旁邊; 胸帶和肚帶
    red = lambda X, Y, Z: pick(h(np.floor(X / 4), np.floor(Y / 3), np.floor(Z / 4)), (.3, .86), ('5b4530', '75503a', '7a4038'))
    edge = 55 - 5 * np.cos((x - 49) / 35 * np.pi); pad = (body < 2.6) & (body > -3) & (x > 13) & (x < 88) & (y0 > edge); cc = red(x, y0, z); cc[y0 < edge + 2] = hx('48352e'); m.put(pad, cc)
    skin_ = blur(m.occ, 1)
    for v, lo, hi in ((x - 80 + (y0 - 45) * .12, 24, 60), (x - 93 + (y - 58) * .55, 30, 86)):
        band = (np.abs(v) < 3.2) & (skin_ > .3) & (y > lo) & (y < hi); m.put(band, np.where((np.abs(v) > 2.1)[..., None], hx('3a2c29'), hx('7a4038')))
    for p in ((80, 44, 23), (95, 52, 22), (88, 66, 17)): m.blob(p, (2.6, 2.6, 2.4), hx('8f8c80'))
    # 骨板: 屁股、腰、肩膀
    for p in ((19, 34, 7, 6, 1.), (15, 46, 10.5, 9, 2.), (37, 45, 4.8, 4.8, 3.), (71, 43, 6, 6.5, 4.), (95, 31, 6, 5, 6.), (94, 43, 10, 8.5, 7.)):
        if m.k < 1 or p[1] > 36: plate(m, *p)  # 蹲下、趴下時大腿收起來, 下面那幾片會碎掉
    # 脖子後面一片疊一片的骨板
    n_ = np.array([-.43, .43, .79]); e1 = np.array([.707, .707, 0]); e2 = np.cross(n_, e1)  # 位置固定在脖子上 (不貼毛面), 點頭時才不會閃
    for a, (px, py, r) in enumerate(((114, 78.5, 13), (108, 72, 15.4), (101.5, 65.5, 17.2), (95, 59, 18.4))):
        q = [k_ - o for k_, o in zip((x, y, z), np.array([px, py, 0]) + n_ * r)]; U, V, N = (q[0] * e[0] + q[1] * e[1] + q[2] * e[2] for e in (e1, e2, n_))
        d = np.sqrt((U / 4.6) ** 2 + (V / (5.6 + a * .5)) ** 2) * (1 + .13 * np.sin(np.arctan2(V, U) * 5 + a)); on_ = (N > -5) & (N < 4.6 - d * 1.4)
        m.put((d < 1.28) & (N > -5) & (N < 2.9), hx('2e2427')); c = pick(-U / 4.6 * .5 + .25 * h(np.floor(U / 3), np.floor(V / 3), a), (-.12, .42), ('857e6a', 'aaa28d', 'c8b88e')); c[(np.abs(V - U * .5 - 1) < .6) & (U > -2)] = hx('655442'); m.put((d < 1) & on_, c)
    # 頭: 毛茸茸的臉, 上面罩著一整塊帶尖角的骨頭
    m.tube((119, 86, 0), (128, 84, 0), 10.6, 9, coat); m.tube((127, 82, 0), (141, 75, 0), 7.6, 5, coat); m.tube((129, 75.5, 0), (140, 72, 0), 4.6, 3, hx('48352e'))
    for a in range(4): m.tube((118 + a * 3.4, 80 - a, 6), (115 + a * 3.4, 71 - a, 7), 2.6, .8, hx('5b4530' if a % 2 else '655442'))  # 臉頰的毛
    for sg in (-1, 1): m.tube((115, 88, sg * 8), (105, 88, sg * 16), 3.8, 1.2, hx('5b4530'))
    top = 99 - .10 * (x - 112) - .20 * np.maximum(x - 124, 0); under = np.where(x < 121, 90 - (x - 112) * .1, np.where(x < 130, 89.2, np.where(x < 139, 89.2 - (x - 130) * 1.2, 78.4 + (x - 139) * .7)))
    wide = np.where(x < 122, 10.4, np.maximum(10.4 - (x - 122) * .35, 1.6))
    mask = (x >= 113 + .5 * np.maximum(93 - y, 0)) & (x <= 153 - np.maximum(92 - y, 0) * .85) & (y <= top - az * .5) & (y >= under) & (az <= wide) & (y > 74)
    cc = pick((y - 80) / 18 + .22 * h(np.floor(x / 5), np.floor(y / 3), np.floor(z / 4)), (.34, .80), ('aaa28d', 'c8b88e', 'e0d0a4'))
    crack = (np.abs(z - 4 - 1.6 * np.sin(x * .4)) < .6) & (x > 125) & (x < 141) | (np.abs(x - 131 - 1.5 * np.sin(z * .6 + y * .3)) < .6) & (z > 4)
    cc[crack] = hx('776449'); cc[(y < under + 1.4) & (z > 0)] = hx('857e6a'); m.put(mask, cc)
    m.tube((134, 72, 0), (137, 60, 0), 3.8, .9, lambda X, Y, Z, t: pick(t, (.3, .75), ('e0d0a4', 'c8b88e', 'aaa28d')))  # 下巴的骨刺
    m.put(m.occ & (np.abs(x - 142) < 1.6) & (np.abs(y - 75) < 1.3) & (z > 0) & ~mask, hx('201f2c'))
    face = m.occ & (z > 3) & (y > 78) & (y < 92); u, v = x - 126.5, (y - 86.4) - (z - 9) * .75 + (x - 126.5) * .34  # 斜斜的眼睛, 壓在面具下面
    if m.asleep: m.put(face & (np.abs(u) < 4.2) & (np.abs(v + .8) < .8), hx('201f2c'))  # 閉眼: 一條縫
    else: m.put(face & (np.abs(u) < 5.2) & (np.abs(v) < 3.3 - np.abs(u) * .34), hx('201f2c')); m.shine(face & (np.abs(u) < 3.4) & (np.abs(v) < 2. - np.abs(u) * .38), hx('d9702a')); m.shine(face & (np.abs(u - .5) < 1.2) & (np.abs(v - .1) < 1.1), hx('ffd890'))
    # 角: 往後往上掃, 左右錯開。整枝一起動, 低頭時才不會歪掉
    m.y = y0 - nod
    def branch(P, r0, r1):
        n = len(P) - 1
        for a, (p, q) in enumerate(zip(P, P[1:])): m.tube(p, q, r0 + (r1 - r0) * a / n, r0 + (r1 - r0) * (a + 1) / n, horn)
    for sg in (-1, 1):
        k_ = .72 if sg < 0 else 1.; horn = lambda X, Y, Z, t: k_ * pick(np.sin((X + Y) * .7 + Z) + .5 * h(np.floor(X / 2), np.floor(Y / 3)), (-.5, .75), ('857e6a', 'c8b88e', 'e0d0a4'))
        m.blob((116.5, 95, sg * 6), (5.4, 3.6, 5), hx('3a2c29'))  # 角根部的毛
        if sg > 0:
            branch([(117, 95, 6), (110, 101, 7), (102, 105, 8), (95, 111, 8), (91, 119, 7), (90, 130, 6)], 3.4, 1.)
            branch([(102, 105, 8), (96, 101, 11), (90, 101, 12)], 2.1, .8); branch([(105, 104, 8), (106, 113, 8), (103, 122, 8)], 2.4, .8); branch([(114, 98, 7), (117, 106, 9), (116, 113, 9)], 2.1, .8)
        else:
            branch([(118, 95, -6), (119, 102, -7), (115, 107, -8), (109, 112, -8), (105, 118, -8), (104, 125, -7)], 3.2, 1.)
            branch([(116, 106, -8), (119, 113, -8), (117, 122, -8)], 2.2, .8); branch([(119, 101, -7), (126, 106, -9), (128, 114, -9)], 2.1, .8)
    # 胸前兩盞燈籠
    s_ = 1.2 * np.sin(m.ph * 2) if m.walk else 0.
    for lx, ly, lz in ((103, 41, 17), (112, 45, 9)):
        ly = max(ly + nod * .4, 15 + m.down); lx += s_; m.tube((lx - s_, ly + 17, lz - 3), (lx, ly + 5, lz), .9, .9, hx('8f8c80'))
        bx = lambda a, b, r: (np.abs(x - lx) <= r) & (np.abs(z - lz) <= r) & (y0 >= ly + a) & (y0 <= ly + b)
        m.put(bx(-6, 4, 3.6), hx('48352e')); m.shine(bx(-4, 2, 3.6) & ((np.abs(x - lx) < 2.4) | (np.abs(z - lz) < 2.4)), hx('f7b45a')); m.shine(bx(-3, 0, 3.7) & (np.abs(x - lx) < 1.4), hx('ffe9a8')); m.put(bx(4, 5, 4.6) | bx(6, 7, 2.6) | bx(-7, -6, 4.4), hx('5f6062'))
    deck(m, m.down, (6, 50, 13), 36); return m
