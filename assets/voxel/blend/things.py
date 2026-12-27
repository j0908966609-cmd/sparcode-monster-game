# 要蓋的東西: 戰車、輪子、巨獸背上的平台。尺寸和 make_voxel.py、logic/deck.gd、data.gd 對得上 (站的地方、樓梯、塔位都不能動)
import math, os, re, sys
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
from kit import *
SPAN = [(40, 119), (8, 119), (-22, 119), (-56, 119), (-102, 119)]; NARROW = [9, 6, 3, 0, 0]; WHEELS = [1, 2, 2, 3, 4]; DK = 39.  # 甲板的上面
STEPS = ((61, 3), (64, 7), (67, 10))
def wheels(lv): a, b = SPAN[lv]; return [92] if lv == 0 else [round(v) for v in np.linspace(a + 25, b - 24, WHEELS[lv])]
def layout(lv):
    x0, L = SPAN[lv]; n = round((L - x0) / (34 if lv else 28)); posts = [round(v) for v in np.linspace(x0, L - 4, n + 1)]; cx = wheels(lv); gaps = [(a + b) // 2 for a, b in zip(cx, cx[1:])]
    return x0, L, posts, min(gaps, key=lambda v: abs(v - (x0 + L) // 2)) if gaps else x0 + 13, cx, gaps
pick = lambda c, *a: c[int(h(*a) * len(c)) % len(c)]

def planks(k, x0, x1, z0, z1, top, thick=3., w=7.8, seed=0., cut=(), cols=OAK, joint=52):
    """一排一排的地板, 沿著 x。cut: 破洞 (x0, x1, z0, z1), 斷口參差不齊"""
    n = max(1, round((z1 - z0) / w)); w = (z1 - z0) / n
    for i in range(n):
        a, b = z0 + i * w, z0 + (i + 1) * w; at = x0 + (0 if i % 2 else -joint * .5) - joint * .3 * h(i, seed); runs = []
        while at < x1: runs.append((max(at, x0), min(at + joint, x1))); at += joint
        for u, v, p, q in cut:
            if q <= a + 1.5 or p >= b - 1.5: continue
            u, v = u + 4 * h(i, u), v - 4 * h(i, v, 1.); runs = [r for s, e in runs for r in ((s, min(e, u)), (max(s, v), e)) if r[1] - r[0] > 1.5]
        for s, e in runs:
            if e - s > 2: k.box(s + .15, e - .15, top - thick + .5 * h(i, s) - .3, top + .35 * h(i, s, 2.) - .2, a + .12, b - .12, pick(cols, i, s, seed) * (.93 + .14 * h(s, i)), i + s * .1 + seed, along=0, end=PALE, rough=.2, bev=.55, wob=.1)

def slots(lv):  # data.gd 的塔位 (石座放哪), 換成一格 = 一像素
    text = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../data.gd'), encoding='utf8').read().split('const WAGON_SLOTS')[1].split('\n]')[0]
    row = [l for l in text.split('\n') if l.strip().startswith('[')][lv]; return [(int(a) / 2, int(b) / 2) for a, b in re.findall(r'Vector2\((-?\d+), (-?\d+)\)', row)]

def harm(lv, s):
    """戰車越來越破: s = 1 (血量 75% 以下)、2 (50%)、3 (25%), 0 = 完好。前一階段壞掉的下一階段還是壞的; 不碰塔位和樓梯
    回傳: 甲板破洞、補丁、斷掉的欄杆 [(從哪根柱子, 前面?)]、斷掉的柱子、車身的洞 [(中間, 半寬)]、斷掉的頭尾欄杆"""
    x0, L, posts, mid, cx, _ = layout(lv); d = NARROW[lv]; bays = list(zip(posts, posts[1:])); spots = []
    if not s: return [], [], [], [], [], []
    room = lambda a, b, c, e: abs((a + b) / 2 - mid) > (b - a) / 2 + 11 and all(b < sx - 10 or a > sx + 10 or e < sz - 7 or c > sz + 10 for sx, sz in slots(lv))
    for wide, deep in ((24, 13), (17, 13), (20, 6), (13, 6), (8, 6), (6, 13)):
        for i in sorted(range(200), key=lambda i: h(i, wide, lv + 3.)):
            c = i % 7 * 7 - 28 - 2 * d; a = x0 + 4 + i // 8 * (L - x0 - 8) // 25; b = a + wide; e = c + deep
            if b < L - 4 and e < 20 - 2 * d and c > -29 and room(a, b, c, e) and all(b + 5 < p or a - 5 > q or e < u - 1 or c > v + 1 for p, q, u, v in spots): spots.append((a, b, c, e))
    n = [0, min(len(spots), 1 + lv // 3), min(len(spots), 2 + lv), min(len(spots), 4 + lv * 3 // 2)][s]; fix = spots[n:n + 1 + min(lv, 2)] if s < 3 else []
    rows = [[(a, f) for a, b in sorted(bays, key=lambda t: h(t[0] * .37, f + 2., lv + 1.)) if abs((a + b) / 2 + 2 - mid) > 13] for f in (1, 0)]; rail = [t for p in zip(*rows) for t in p]  # 一前一後輪流壞
    rail = rail[:[0, 2, max(3 if lv == 0 else 2, math.ceil(len(rail) * .6)), max(3, math.ceil(len(rail) * .85))][s]]
    post = [t for k, t in enumerate(rail) if t[0] != posts[0] and abs(t[0] + 2 - mid) > 14 and (s >= 2 and k % 2 or s == 3)] + ([(posts[0], 0)] if s == 3 else [])
    free = [x for x in range(x0 + 3, L - 2) if all(abs(x - c) >= r for c, r in [(c, 18) for c in cx] + [(mid, 11)])]; runs = [r.tolist() for r in np.split(np.array(free), np.nonzero(np.diff(free) > 1)[0] + 1) if len(r) >= 4]
    side = [((r[0] + r[-1]) / 2, min(6, (r[-1] - r[0]) / 2)) for r in sorted(runs, key=len, reverse=True)[:[0, 1, 2, 9][s]]]
    return spots[:n], fix, rail, post, side, [x0, L][:[0, int(lv == 0), 1 + int(lv == 0), 2][s]]

def lamp(k, x, y, z):  # 鐵框油燈, 四面透光
    k.box(x - 3, x + 3, y - 1, y + .6, z - 3, z + 3, IRON, 1., wob=0, moss=0); k.box(x - 2.3, x + 2.3, y + .6, y + 6, z - 2.3, z + 2.3, hx('ffd27a'), 1., wob=0, glow=1., moss=0)
    for a in (-2.6, 2.6):
        for b in (-2.6, 2.6): k.box(x + a - .5, x + a + .5, y, y + 7, z + b - .5, z + b + .5, IRON, 1., wob=0, moss=0, bev=.1)
    k.tube([(x, y + 6.4, z), (x, y + 7.4, z), (x, y + 10, z)], [4, 3.6, .7], IRON, 2., 4, .1, moss=0)

def rope_ring(k, c, r, turns=2, axis=2, w=1.1):
    for t in range(turns):
        pts = []
        for i in range(19): a = i * math.pi / 9; p = [math.cos(a) * (r - t * 1.6), math.sin(a) * (r - t * 1.6)]; pts.append((c[0] + p[0], c[1] + p[1], c[2] + t * .8) if axis == 2 else (c[0] + p[0] * 1.3, c[1] + t * .9, c[2] + p[1]))
        k.tube(pts, w, ROPE, t, 6, .1, ring=(ROPE, ROPE * .74), moss=0)

def wagon(lv, bad=0):
    k = Kit(); x0, L, posts, mid, cx, gaps = layout(lv); d = NARROW[lv]; zb, zf = -31., 32. - 2 * d; col = lambda *a: pick(BEAM, lv, *a); gold = GOLD if lv == 4 else IRON
    holes, fix, rail, snapped, side, gone = harm(lv, bad)
    # 車底和車身: 暗的箱子外面一格一格的框, 框裡是橫板 (越高級越結實: 斜撐、鐵片、石板)
    k.box(x0 + 1, L - 1, 15, 35, zb + .5, zf - 6, INK, 0, wob=0, moss=0); k.box(x0 + 1, L - 1, 30, 38.4, zb - .6, zb + .8, INK, 0, wob=0, moss=0); bays = list(zip(posts, posts[1:]))
    for j in range(4):
        e = x0 + 3.
        for c, w in sorted(side) + [(1e4, 0)]:  # 車身的破洞: 木板斷在那裡
            t = min(c - w + 3 * h(j, c), L - 2) if j else (L - 2 if c > 1e3 else None)
            if t is not None and t - e > 1.5: k.box(e, t, 16 + j * 5, 20.8 + j * 5, zf - 6, zf - 4, pick(OAK, j, lv, 3.), j + 9., along=0, rough=.24, end=PALE)
            if j: e = c + w - 3 * h(j, c, 1.)
    for i, (c, w) in enumerate(side): k.beam((c - w * .5, 35, zf + 1.4), (c + w * .8, 20, zf + 2), 4, 1.6, OAK[i % 3], i, up=(0, 0, 1), end=PALE); k.stud(c - w * .5 + .4, 33.6, zf + 2.4)
    for q, (a, b) in enumerate(bays):
        a, b = a + 4.5, b + .5; free = abs((a + b) / 2 - mid) > 12
        if any(abs((a + b) / 2 - c) < (b - a) / 2 + w for c, w in side): continue
        if lv == 4 and free:  # 王城的石板鑲在框裡
            for r in range(3):
                e = a + (0 if r % 2 else -5)
                while e < b: s_, t_ = max(a, e), min(b, e + 10); t_ - s_ > 2 and k.box(s_ + .2, t_ - .2, 17 + r * 5.6, 22.3 + r * 5.6, zf - 5, zf - 3.2, pick(STONE, e, r), e + r, along=0, rough=.2, bev=.9, iso=True); e += 10
        elif lv >= 1 and free: k.beam((a, 17, zf - 3.4), (b, 33, zf - 3.4), 2.4, 3.2, col(q, 1.), q + 3.) if q % 2 else k.beam((a, 33, zf - 3.4), (b, 17, zf - 3.4), 2.4, 3.2, col(q, 1.), q + 3.)
    k.box(x0 - .5, L + .5, 13, 17, zf - 5, zf - 1.4, col(2.), 20., rough=.24)
    for q, p in enumerate(posts): k.box(p, p + 5, 14, 35, zf - 5, zf - 1.6, col(q, 4.), q + 30.)
    bite = [(a + 7, a + 25, zf - 7, zf + 1) if f else (a + 7, a + 23, zb, zb + 5) for a, f in rail if bad == 3 and a + 25 < L]  # 甲板的邊被咬掉
    planks(k, x0, L + 1, zb, zf, DK, seed=lv, cut=[*holes, *bite])
    for a, b, c, e in holes:  # 看得到底下的橫樑
        for x in range(int(a) + 4, int(b), 9): k.box(x - 1.2, x + 1.2, 34.4, 36.4, c - 1, e + 1, DARK * 1.2, x, along=2, moss=0)
    for i, (a, b, c, e) in enumerate(fix):  # 補丁: 新一點的木板斜斜釘上去
        for o, t in ((-2.2, .5), (2.2, -.4)):
            k.beam((a - 1, DK + .7, (c + e) / 2 + o - t), (b + 1, DK + .7, (c + e) / 2 + o + t), 4, 1.4, BEAM[1] * 1.08, i + o, end=PALE)
            for x, w in ((a + 1, -t), (b - 1, t)): k.box(x - .7, x + .7, DK + 1, DK + 2, (c + e) / 2 + o + w - .7, (c + e) / 2 + o + w + .7, IRON, wob=0, moss=0)
    if bad == 3:
        for i, (a, b, c, e) in enumerate(holes[::2]): k.beam((a + 3, DK - 4, (c + e) / 2), (b - 1, DK + 4.6, (c + e) / 2 + 1.6), 4.4, 1.6, OAK[i % 3], i, end=PALE)  # 翹起來的斷板
    e = x0 - 1.
    for u in sorted(a for a, f in rail if f and bad == 3 and a + 25 < L) + [None]:  # 甲板前面的大樑
        t = L + 1.6 if u is None else u + 9 + 2 * h(u); k.box(e, t, 33, DK - .4, zf - .6, zf + 1.6, col(6.), 40., rough=.24, wob=.35, end=PALE); e = 0 if u is None else u + 21 - 3 * h(u, 1.)
    if lv >= 3:  # 樑下一排石板瓦, 和王城的屋頂一樣
        for i, a in enumerate(np.arange(x0 + 1, L - 2, 6.)):
            if abs(a + 3 - mid) > 12: k.beam((a + 3, 34, zf + .6), (a + 3, 28.4 - h(i), zf + 2.6), 5.6, 1.2, pick(SLATE, i, 1.), i, up=(0, 0, 1), rough=.12, bev=.4)
    # 欄杆: 柱子、矮板、橫木、斜撐; 樓梯那裡開口
    for front, z in ((0, zb), (1, zf)):
        s = 1 if front else -1
        for q, p in enumerate(posts):
            if abs(p + 2.5 - mid) < 11: continue
            t = (12, 13, 14, 15, 16)[lv] + (3 if q in (0, len(posts) - 1) else 1.5 * h(q, lv))
            if (p, front) in snapped:  # 折斷的柱子, 有幾根斷掉的上半截歪在旁邊
                t = 5 + 3 * h(p, front); k.box(p, p + 5, 34, DK + t, z - 2.5, z + 2.5, col(q, front), q + 50. + front, wob=.3, end=PALE); k.crystal((p + 1.4, DK + t - 1, z), (p + .8, DK + t + 3, z), 1.2, PALE); k.crystal((p + 3.6, DK + t - 1, z), (p + 4, DK + t + 2, z), 1, BEAM[1])
                if q % 2: k.beam((p + 3, DK + 4, z + s), (p - 5, DK + 14, z + s * 1.6), 4, 4, col(q), q, end=PALE)
                continue
            k.box(p, p + 5, 34, DK + t, z - 2.5, z + 2.5, col(q, front), q + 50. + front, wob=.3); k.box(p - .7, p + 5.7, DK + t - .5, DK + t + 1.6, z - 3.2, z + 3.2, GOLD * .78 if lv == 4 else BEAM[1] * 1.05, q, along=0, rough=.12, moss=-1. if lv == 4 else 1.)
            if lv >= 2 and front: k.strap(p - .4, p + 5.4, 35, 38, z + 2.5, .7, gold)
        def bar(u, v, *a, **o):  # 樓梯口不能有東西
            for u, v in ((u, min(v, mid - 9)), (max(u, mid + 9), v)): v - u > 1 and k.box(u, v, *a, along=0, end=PALE, **o)
        for i, (a, f) in enumerate(rail):  # 斷掉的欄杆: 剩兩頭, 有的一頭還釘著、垂下來
            if f != front: continue
            b = posts[posts.index(a) + 1]; low = bad < 2 or i % 2
            for y in ((8,) if lv == 0 else (11,)):
                if (a, f) not in snapped: bar(a + 4.5, a + 8 + 4 * h(a, y), DK + y, DK + y + 2.6, z - 1.3, z + 1.3, col(i, y), i + 70.)
                if (b, f) not in snapped: bar(b - 3 - 4 * h(b, y), b + .5, DK + y, DK + y + 2.6, z - 1.3, z + 1.3, col(i, y), i + 71.)
            bar(a + 4.5, b + .5 if low else a + 9 + 3 * h(a, 3.), DK - .5, DK + 4.6, z - .8, z + .8, pick(OAK, i, front, 5.), i + 60.)
            u, v = (b - 14, b) if i % 2 else (a + 5, a + 19)
            if u > mid + 12 or v < mid - 12: k.beam((a + 5, DK + 11, z + s), (min(b - 3, a + 19), DK - (4 if front else -2), z + s * 2), 2.4, 2.6, col(i, 8.), i, end=PALE) if i % 2 == 0 else k.beam((b, DK + 9, z + s), (b - 14, DK - (5 if front else -2), z + s * 2), 2.4, 2.6, col(i, 8.), i, end=PALE)
        ends = [(a + 5, b) for a, b in bays if (a, front) not in rail]; ends = [r for a, b in ends for r in (((a, min(b, mid - 9)), (max(a, mid + 9), b)) if a < mid + 9 and b > mid - 9 else ((a, b),)) if r[1] - r[0] > 2]
        for q, (a, b) in enumerate(ends):
            k.box(a - .5, b + .5, DK - .5, DK + 4.6, z - .8, z + .8, pick(OAK, q, front, 5.), q + 60., along=0)
            tops = (8,) if lv == 0 else (11,); [k.box(a - .5, b + .5, DK + y, DK + y + 2.6, z - 1.3, z + 1.3, col(q, y), q + 70. + y, along=0) for y in tops]
            if lv and b - a > 12: k.beam((a, DK + 5, z), (b, DK + 11, z), 1.8, 2., col(q, 8.), q + 80.) if (q + front) % 2 else k.beam((a, DK + 11, z), (b, DK + 5, z), 1.8, 2., col(q, 8.), q + 80.)
        for sx in (-1, 1): k.box(mid + sx * 9 - 1.6, mid + sx * 9 + 1.6, DK - 2, DK + 12.5, z - 1.6, z + 1.6, BEAM[1], sx + 5.)
    for p in (x0 + 2.5, L - 1.5):  # 車尾、車頭
        k.box(p - 1, p + 1, DK - .5, DK + 4.6, zb + 2, zf - 2, OAK[1], p, along=2)
        for u, v in ((zb + 2, zf - 2),) if (x0 if p < mid + 1 and p < L - 9 else L) not in gone else ((zb + 2, zb + 9 + 4 * h(p)), (zf - 8 - 4 * h(p, 1.), zf - 2)): k.box(p - 1.3, p + 1.3, DK + (8 if lv == 0 else 11), DK + (10.6 if lv == 0 else 13.6), u, v, BEAM[0], p + 1, along=2, end=PALE)
    if lv >= 2: [k.strap(p - .5, p + 5.5, 15, 18.6, zf - 1.6, .9, gold) for p in posts]
    for q, p in enumerate([v for v in gaps if v != mid] if lv >= 3 else []): k.flag(p, 12 + max(bad - 1, 0) * 5, 34, zf + 4.6, 7, max(bad - 1, 0) * .7, q)
    # 樓梯: 六階、兩邊斜板、扶手。每一階的高度照 logic/deck.gd 走的斜率
    top = lambda u: DK - (u - 32) * DK / 13.; o = -2 * d
    for i in range(6): a = 33 + i * 2; t = max(top(a + 1) + .6, 1.6); k.box(mid - 8, mid + 9, t - 1.8, t, a + o, a + 2.6 + o, BEAM[(i + 1) % 3], i, along=0, end=PALE); k.box(mid - 7.5, mid + 8.5, max(t - 5.4, 0), t - 1.8, a + o, a + .8 + o, DARK, i, along=0, moss=0)
    for sx in (-9, 9.6):
        k.beam((mid + sx, DK - 1, 32.4 + o), (mid + sx, 1.2, 45.4 + o), 2., 4.6, BEAM[0], sx); k.beam((mid + sx, DK + 12, 32.4 + o), (mid + sx, 12.6, 45 + o), 2., 2.2, BEAM[1], sx + 1)
        k.box(mid + sx - 1.2, mid + sx + 1.2, 0, 14, 44 + o, 46.4 + o, BEAM[1], sx + 2)
        k.box(mid + sx - 1.2, mid + sx + 1.2, 2, DK + 13, zb - 4.5, zb - 2, BEAM[0], sx + 3)
    for c in cx: k.tube([(c + .5, 19.5, zb + 2), (c + .5, 19.5, zf + 1)], 3, IRON, c, 8, .1)
    for q, (a, b) in enumerate(bays):  # 掛在欄杆外的捲毯、繩圈
        c = (a + b) // 2 + 2.5
        if abs(c - mid) < 24 or (a, 1) in rail: continue
        if q % 2 and lv >= 3 and any(abs(c - v) < 15 for v in gaps if v != mid): continue  # 不要蓋到旗子
        if q % 2 == 0:
            r = RED if q % 4 == 0 else hx('8d7d72'); k.tube([(c - 10, DK + 14.4, zf + 1), (c - 9, DK + 14.4, zf + 1), (c + 9, DK + 14.4, zf + 1), (c + 10, DK + 14.4, zf + 1)], [2.4, 3.3, 3.3, 2.4], r, q, 10, .12, moss=0)
            for e in (-6, 6): k.tube([(c + e - .8, DK + 14.4, zf + 1), (c + e + .8, DK + 14.4, zf + 1)], 3.6, DARK, q, 10, .1, moss=0)
        else: rope_ring(k, (c, DK - 3, zf + 3), 6)
    m = -d + .5  # 拉桿
    for s in (1, -1): k.beam((L, 22, m + s * (21 - d)), (L + 19, 22, .5 + s * 2.4), 3.6, 3.6, BEAM[0], s)
    k.box(L + 14, L + 31, 20, 25, -2, 3, BEAM[2], 3.); k.box(L + 26, L + 31, 18.6, 26.6, -3.6, 4.6, IRON, 3., wob=0, rough=.12)
    for z in (zf - 2.5, zb + 1.5)[:2 if lv else 1]: k.box(L - 1, L + 8, DK + 13, DK + 15, z - 1, z + 1, BEAM[1], z); lamp(k, L + 6.5, DK + 2.5, z)
    return k, dict(X=L - x0 + 48, H=172, x0=x0 - 6, top=-122, mossy=1., mud=9.)

def wheel(f, bad=False):
    k = Kit(); t0 = -f * math.pi / 24; P = lambda r, a, z: (.5 + r * math.cos(a), 19.5 + r * math.sin(a), z)
    gone = lambda a: bad and 1.0 < (t0_ := (a - t0) % (2 * math.pi)) < 1.62
    for i in range(24):  # 輪框一段一段, 外面包鐵
        a, b = t0 + i * math.pi / 12, t0 + (i + 1) * math.pi / 12
        if gone((a + b) / 2): continue
        k.beam(P(15.8, a - .01, 3.4), P(15.8, b + .01, 3.4), 3.8, 5, OAK[i % 3], i % 3, wob=0, up=(0, 0, 1), rough=.16, moss=0, bev=.6)
        if not (bad and .75 < ((a + b) / 2 - t0) % (2 * math.pi) < 2.1): k.beam(P(18.6, a - .01, 3.4), P(18.6, b + .01, 3.4), 1.7, 6, IRON, i % 3, wob=0, up=(0, 0, 1), rough=.1, moss=0, bev=.3)
        if i % 3 == 1: k.stud(*P(15.8, (a + b) / 2, 6.1), .8)
    for i in range(8):
        a = t0 + i * math.pi / 4; n = {1: 6, 2: 9, 5: 8}.get(i, 15) if bad else 15; k.beam(P(3, a, 3.6), P(n, a, 3.6), 3, 2.6, BEAM[1], 1, wob=0, up=(0, 0, 1), rough=.18, moss=0, end=PALE)
    if bad: [k.beam(P(12.6, t0 + q, 3.4), P(19.8, t0 + q, 3.4), 1.6, 7, ROPE, q, wob=0, up=(0, 0, 1), moss=0) for q in (.93, 1.69, 3.5, 3.74)]
    k.tube([(.5, 19.5, 1), (.5, 19.5, 6), (.5, 19.5, 8)], [5.4, 5.2, 4], BEAM[1], 1, 10, .15, moss=0); k.tube([(.5, 19.5, 5), (.5, 19.5, 9.4)], [2.8, 2.2], STUD, 1, 8, .05, moss=0)
    return k, dict(X=46, H=60, x0=-23, top=-44, mossy=0, mud=6.)

def platform():
    """骨面巨鹿的平台: 後面低、前面高, 中間三階; 斜撐、鐵角、石板瓦的簷和王城的工坊同一套"""
    k = Kit(); X0, A, X1, Y0, Z = 12., 67., 89., 72., 23.; UP = 10.; T = Y0 + UP; col = lambda *a: pick(BEAM, 7., *a)
    k.box(X0 + 2, X1 - 2, 65, 69, -Z + 2, Z - 2, INK, 0, wob=0, moss=0)
    planks(k, X0, A + 1, -Z, Z, Y0, seed=3.)
    for s in (-1, 1): k.box(X0 - 1, X1 + 1, 64, 70, s * Z - 1.6, s * Z + 1.6, col(s, 1.), s + 4, rough=.24, wob=.35)
    for z in np.linspace(-Z + 4, Z - 4, 5): k.box(X0 - 1.5, X0 + 2, 65, 69.5, z - 2, z + 2, BEAM[0], z)  # 橫樑的頭
    for i, (a, up) in enumerate(STEPS[:-1]):  # 台階: 踏面亮、側面一階一階看得到
        k.box(a, A + .5, Y0 - 1, Y0 + up - 1.6, -Z + 2, Z + 1, DARK * 1.15, i + 3, along=2, moss=0); k.box(a - .5, a + 3.6, Y0 + up - 1.8, Y0 + up, -Z + 1.6, Z + 1.8, PALE if i % 2 == 0 else BEAM[1], i, along=2, rough=.14)
    k.box(A + 1, X1 - 1, Y0 - 3, T - 3, -Z + 3, Z - 3, INK, 1, wob=0, moss=0); planks(k, A - .5, X1, -Z, Z, T, seed=8., cols=OAK[1:] + BEAM[2:])
    for s in (-1, 1): k.box(A, X1 + .6, T - 5, T - .6, s * Z - 1.4, s * Z + 1.6, col(s, 3.), s + 6)
    k.beam((A + 2, Y0 - 2, Z + .6), (X1 - 3, T - 5, Z + .6), 2, 2.4, BEAM[1], 2.)  # 高台下面的斜撐
    def post(x, z, lo, hi, w=4.): k.box(x - w / 2, x + w / 2, lo, hi, z - w / 2, z + w / 2, col(x, z), x + z, wob=.3); k.box(x - w / 2 - .7, x + w / 2 + .7, hi - .4, hi + 1.6, z - w / 2 - .7, z + w / 2 + .7, BEAM[1] * 1.06, x, along=0, rough=.1)
    for s in (-1, 1):
        z = s * (Z + .4)
        for x, lo, hi in ((X0 + 1, 63, Y0 + 13), (45.5, 63, Y0 + 12), (A + 4.6, 63, T + 10), (X1 - 1, 63, T + 11)): post(x, z, lo, hi)
        k.box(X0 + 3, 43.5, Y0 + 7, Y0 + 9.8, z - 1.2, z + 1.2, col(s, 5.), s + 8); k.box(A + 6.5, X1 - 3, T + 5.6, T + 8.2, z - 1.2, z + 1.2, col(s, 6.), s + 9)
        k.beam((X0 + 3, Y0 + .5, z), (43.5, Y0 + 7, z), 1.6, 1.8, BEAM[2], s + 10) if s < 0 else None
    for x, t in ((X0 + 1, Y0 + 7), (X1 - .6, T + 5.6)): k.box(x - 1.2, x + 1.2, t, t + 2.8, -Z + 2, Z - 2, BEAM[0], x, along=2)
    for x in (X0 + 1, 45.5, A + 4.6, X1 - 1): k.strap(x - 2.6, x + 2.6, 64.4, 69.4, Z + 2.4, .8)
    for x in (A + 4.6, X1 - 1): k.strap(x - 2.6, x + 2.6, T - 5, T - .8, Z + 2.4, .8)
    rope_ring(k, (78.5, T + .9, -12), 5, 2, axis=1)
    for x in (49.9, 63.1): k.beam((x, 73.5, Z + 1.6), (x, 26, Z + 1.6), 2.6, 2.4, BEAM[0], x)
    for i, y in enumerate(range(29, 71, 7)): k.box(50.5, 62.5, y, y + 2.6, Z + .8, Z + 3, PALE if i % 2 else BEAM[1], i, along=0, rough=.15)
    return k, dict(X=100, H=130, x0=4, top=-124, mossy=0., mud=0.)

# ── 車廂件: 位置和 view/actor.gd 的 GEAR、gear_at() 對得上, 不佔甲板、不碰塔位和樓梯 ──
COLD = [hx(c) for c in '3d5260 56707e 7d9aa6 a9c2c8 d2dfdc'.split()]; LEAF = [hx(c) for c in '39481f 4f6330 6b8240 8a9c52'.split()]; REDS = [hx(c) for c in '73291f 8a3226 9c4030'.split()]
def crate(k, a, b, c, d, e, f, cols=OAK, iron=True, lid=True):
    """木箱: 橫板、四角包鐵 (和王城工坊門口的一樣)"""
    k.box(a + 1, b - 1, c + .5, d - 1.5, e + 1, f - 1, INK, wob=0, moss=0); n = max(2, round((d - c) / 4.4)); t = (d - c) / n
    for i in range(n): k.box(a, b, c + i * t + .1, c + i * t + t - .1, f - 1.6, f, pick(cols, i, a), i, along=0); k.box(a, a + 1.6, c + i * t + .1, c + i * t + t - .1, e, f, pick(cols, i, a, 1.), i, along=2); k.box(b - 1.6, b, c + i * t + .1, c + i * t + t - .1, e, f, pick(cols, i, a, 2.), i, along=2)
    if lid: planks(k, a, b, e, f, d, 1.6, 4.4, a, cols=cols)
    for x in (a, b - 2.6): k.box(x - .3, x + 2.9, c - .3, d + .2, f - .4, f + .7, IRON if iron else BEAM[1], x, along=1, wob=0, rough=.12); iron and [k.stud(x + 1.3, y, f + .8, .6) for y in (c + 2, d - 2)]

def brackets(k, x1, y, zs):  # 把箱子撐在車尾的木架
    for z in zs: k.beam((-18, y, z), (x1, y, z), 2.6, 2.6, BEAM[0], z); k.beam((-14, y, z), (0, y - 9, z), 2, 2, BEAM[2], z)

def gear_magnet(f):
    k = Kit(); brackets(k, 1, 19, (-24, -19)); crate(k, -18, -2, 21, 35, -31, -17); P = lambda t: (-10 - 7 * math.cos(t), 45 - 7 * math.sin(t), -25)
    pts = [(-17, 52, -25), *[P(i * math.pi / 8) for i in range(9)], (-3, 52, -25)]
    for i, (p, q) in enumerate(zip(pts, pts[1:])): k.beam(p, q, 5, 5, REDS[1 + i % 2 * (i > 4)], i, wob=0, up=(0, 0, 1), rough=.14, bev=.9, moss=0)
    for x in (-17, -3): k.box(x - 2.6, x + 2.6, 52, 58, -27.6, -22.4, hx('b8aca0') if not f else COLD[4], x, along=1, wob=0, rough=.08, moss=0, glow=float(f)); k.box(x - 2.9, x + 2.9, 51, 52.6, -28, -22, IRON, x, wob=0, moss=0)
    for x in (-15, -5): k.box(x - 1, x + 1, 34, 42, -29, -21.4, IRON, x, along=1, wob=0, moss=0)
    for i, x in enumerate((-15, -12.5, -8, -5)): k.beam((x, 36, -20), (x + h(i) * 3 - 1.5, 39, -19), .9, .9, STUD, i, wob=0, moss=0)
    return k, dict(X=30, H=70, x0=-24, top=-90)

def gear_frost(f):
    k = Kit(); brackets(k, 1, 14, (10, 19)); crate(k, -18, -2, 16, 29, 8, 21, [DARK, hx('5a4029'), hx('543a24')])
    k.box(-17, -3, 28.6, 30, 9, 20, COLD[1], 1., rough=.3, moss=0)
    for i, (a, c, H, r, lean) in enumerate(((-10, 12, 13, 3.6, 0), (-15, 14, 9, 2.8, -.25), (-5, 13, 10, 2.8, .25), (-12, 18, 6, 2.4, -.2), (-6, 18, 7, 2.4, .15))): k.crystal((a, 28, c), (a + lean * H, 28 + H, c), r, COLD[(2, 1, 2, 2, 1)[i]], 1.); k.crystal((a - r * .4, 29, c + r * .5), (a + lean * H * .9, 27 + H, c + r * .3), r * .55, COLD[4], 1.); k.crystal((a + r * .5, 28, c + r * .6), (a + lean * H * .8 + r * .3, 25 + H * .8, c + r * .4), r * .45, COLD[3], 1.)
    for i, a in enumerate(range(-17, -2, 3)): k.crystal((a, 28, 21.6), (a, 24 - 7 * h(i, 3.), 21.8), 1.3, COLD[2 + i % 2], 1.)  # 冰柱
    return k, dict(X=34, H=66, x0=-26, top=-40)

def gear_herbs(f):
    k = Kit()
    for c in (-11, 11): k.beam((0, 25, c), (11, 25, c), 2.6, 2.6, BEAM[0], c); k.beam((0, 17, c), (8, 24, c), 2, 2, BEAM[2], c)
    crate(k, 1, 13, 25, 35, -16, 16, [OAK[1], OAK[2], BEAM[2]], False, False); k.box(2, 12, 30, 33.4, -15, 15, hx('34281e'), 2., rough=.4, moss=0)
    for z in (-5, 5): k.box(1.5, 12.5, 31, 35, z - .8, z + .8, BEAM[1], z, along=0)
    for z in (-16, 16): k.box(.6, 13.4, 34, 36, z - 1, z + 1, BEAM[1], z, along=0)
    for i in range(26):
        z = -13.5 + 27 * (i + .5) / 26; x = 3.5 + 7 * h(i, 1.); kind = 0 if z < -5 else 1 if z < 5 else 2; H = (10, 5, 7)[kind] * (.75 + .5 * h(i, 2.))
        for j in range(3): k.crystal((x, 33, z), (x + (j - 1) * H * .45, 33 + H * (1 if j == 1 else .75), z + (h(i, j) - .5) * 4), (.9, 1.7, 1.2)[kind], LEAF[(1 + j + i) % 4 if kind != 1 else (i + j) % 3 + 1])
        if kind == 0 and i % 2 == 0: k.box(x - 1, x + 1, 32 + H, 34 + H, z - 1, z + 1, REDS[2], i, moss=0)
    return k, dict(X=26, H=62, x0=-5, top=-66)

def gear_lookout(f):
    k = Kit(); A, B, C, E = -26, -5, -50, -34; u = (A + B) / 2; w = (C + E) / 2
    for a in (A, B):
        for c in (C, E): k.box(a - 1.6, a + 1.6, 12, 71, c - 1.6, c + 1.6, pick(BEAM, a, c), a + c, along=1)
    for s in (1, -1): k.beam((A if s > 0 else B, 40, E + 1), (B if s > 0 else A, 57, E + 1), 2, 2.2, BEAM[0], s)
    k.box(A - 3, B + 3, 54.4, 57, E, E + 3, BEAM[1], 1.); planks(k, A - 3, B + 3, C - 3, E + 3, 60, 3, 5, 2.)
    for z in (E + 2, C - 2):
        for i in range(6): k.box(A - 2 + i * 4.3, A + 1.8 + i * 4.3, 60, 66.6 + h(i, z), z - .8, z + .8, pick(OAK, i, z), i, along=1)
        k.box(A - 3, B + 3, 66, 68.4, z - 1.3, z + 1.3, BEAM[1], z, along=0)
    for x in (A - 2, B + 2): k.box(x - 1, x + 1, 61, 67.6, C - 2, E + 2, OAK[2], x, along=2)
    R, H, n = 15.5, 12, 4  # 藍灰石板瓦的尖頂, 和王城的塔一樣: 四面一排一排往上疊
    k.add([(u - R, 70, w - R * .8), (u + R, 70, w - R * .8), (u + R, 70, w + R * .8), (u - R, 70, w + R * .8), (u, 70 + H, w)], [(1, 0, 4), (2, 1, 4), (3, 2, 4), (0, 3, 4), (0, 1, 2, 3)], [(0, 0, 0)] * 5, SLATE[2], moss=0)
    for i in range(n - 1, -1, -1):
        for dx, dz in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            lo, hi = i / n - .02, (i + 1) / n + .06; half = R * (1 - lo) * (.8 if dx else 1); m = max(1, round(half * 2 / 4.4)); out = R * (1 if dx else .8)
            for j in range(m):
                c = -half + half * 2 * (j + .5) / m; P = lambda t, c: (u + (dx * out * (1 - t) if dx else c), 70.6 + H * t + (n - i) * .5, w + (dz * out * (1 - t) if dz else c)); g = c * max(0, 1 - hi) / (1 - lo)
                k.beam(P(min(hi, 1), g), P(lo, c), half * 2 / m - .1, 2.6, SLATE[(i * 2 + (h(i, j, dx + 2 * dz) > .7)) % 4] * (1.04, .9)[i % 2], i * 7 + j, up=(dx, .9, dz), wob=0, rough=.1, bev=.3, moss=.4)
    k.box(u - 1, u + 1, 80, 92.4, w - 1, w + 1, BEAM[1], 1., along=1); k.add([(u + 1, 92, w), (u + 1, 86.8, w), (u + 10, 89.2, w + .6)], [(0, 1, 2)], [(0, 0, 0)] * 3, RED, moss=0)
    k.box(u - 2, u + 2, 61.6, 65.6, E + 3, E + 4.6, GOLD, 1., wob=0, rough=.1, moss=-1)  # 銅鈴
    return k, dict(X=44, H=124, x0=-38, top=-152, mossy=1.)

def gear_spikes(lv):
    k = Kit(); x0, L, posts, mid, _, _ = layout(lv); s = NARROW[lv] * 2
    for i, a in enumerate(range(x0 + 1, L - 1, 23)):
        up = 2 * h(i, lv)
        for u, v in ((a, min(a + 22, L - 1, mid - 12)), (max(a, mid + 12), min(a + 22, L - 1))):
            if v - u > 3: k.box(u, v, 41.6 + up, 45.8 + up, 37 - s, 38.8 - s, pick(BEAM, i, 5.), i, along=0); k.box(u, u + 2.4, 41, 46.6 + up, 37 - s, 39.8 - s, IRON, i, along=1, wob=0, moss=0)
    for i, c in enumerate(range(x0 + 6, L - 3, 8)):
        if abs(c - mid) < 15: continue
        q = 44 + h(i, 2.); k.tube([(c, q, 38 - s), (c, q, 40 - s)], 3, IRON, i, 8, .1, moss=0); k.crystal((c, q, 39 - s), (c + h(i, 5.) - .5, q - 1, 48 - s), 2.4, hx('a89a8c'))
    for i, c in enumerate(range(x0 + 5, L - 28, 9)):  # 後欄杆上面削尖的鐵刺
        if abs(c - mid) >= 13: k.box(c - 2, c + 2, 52.6, 55, -35, -31, IRON, i, wob=0, moss=0); k.crystal((c, 54, -33), (c + (h(i, 7.) - .5) * 3, 63 + 3 * h(i, 8.), -35), 1.9, hx('a89a8c'))
    return k, dict(X=230, H=140, x0=-106, top=-102)

def gear_iron(lv):
    k = Kit(); x0, L, posts, mid, _, _ = layout(lv); s = NARROW[lv] * 2; hue = [hx(c) for c in '5d5650 685f57 4c4540'.split()]
    def plate(a, b, c, d, z, i):
        for u, v in ((a, min(b, mid - 11)), (max(a, mid + 11), b)):
            if v - u < 4: continue
            u += h(i, 1.); t = (h(i, 2.) - .5) * 1.4; k.beam((u, (c + d) / 2 - t, z), (v, (c + d) / 2 + t, z), 1.6, d - c, pick(hue, i), i, wob=0, rough=.2, bev=.5, moss=.4)
            n = max(1, round((v - u - 6) / 7)); [k.stud(u + 3 + (v - u - 6) * j / n, y + t * (2 * j / n - 1), z + 1, .8, hx('b8aca0')) for j in range(n + 1) for y in (c + 2, d - 2)]
            k.box(u + 1 + 5 * h(i, 4.), u + 3 + 5 * h(i, 4.), c - .3, c + 3 + 3 * h(i, 5.), z + .8, z + 1, hx('73492c'), i, along=1, wob=0, rough=.4, moss=0)  # 鏽
    for i, (a, b) in enumerate(zip(posts, posts[1:])):  # 一格欄杆兩片, 高低不齊
        c = (a + b + 4) // 2 + round((h(i, lv) - .5) * 6)
        for j, (p, q) in enumerate(((a, c), (c, b + 4))): up = round(h(i, j, 5.) * 2); plate(p, q, 50.4, (55, 56, 57, 59, 59)[lv] + up, 37.6 - s, i * 2 + j + 1); plate(p, q, 41 + up, 52 + up, -27.6, i * 2 + j + 40)
    return k, dict(X=230, H=140, x0=-106, top=-102)

def cliff(n):
    """山谷兩側的岩壁: 一層一層的灰石塊, 頂上和每一層的邊是草。每一層的位置照 make_cliff.py 的 KINDS, 投的影子才對得上"""
    from make_cliff import KINDS, W, Z
    k = Kit(); width, layers, deep, seed = KINDS[n]; left = (W - width) // 2; right = W - left; front = Z - 2; low = 0; GRASS = [hx(c) for c in ('4c5825', '5e682a', '687130', '6c7630')]
    for i, (up, step, lean, side) in enumerate(layers):
        front -= step; left += lean; right -= side; x = left; j = 0; last = i == len(layers) - 1; back = Z - deep + i * 2
        while x < right - 3:
            w = min(7 + 9 * h(j, i, seed), right - x); w = right - x if right - x - w < 4 else w; r = lambda q: h(j, i, seed, q)
            ends = min(x - left, right - x - w); inset = 9 if ends < 1 else 4 if ends < 15 else 0; f = front + 3 * r(1.) - 2 - inset; t = low + up + 2 * r(2.) - 1; m = 1 + (up > 9) + (up > 17); y = low - (4 if i else 0)
            for q in range(m):  # 一塊岩柱再裂成上下幾塊
                e = low + (t - low) * (q + 1) / m + (2 * r(q + 3.) - 1 if q < m - 1 else 0); k.box(x + .1 + r(q + 6.), x + w - .1 - r(q + 7.), y, e - .3, back + inset, f + 1.6 * r(q + 5.) - q * .7, pick(STONE, j, i, q + seed) * (.82 + .2 * r(q + 8.)), j * 3 + q + i * 40 + seed * 9, along=1, bev=1.8, wob=.8, rough=.3, iso=True); y = e - .6
            if last or r(9.) > .42:  # 草頂, 邊上垂下來
                g = GRASS[1 + int(3 * r(10.)) % 3]; k.box(x - .4, x + w + .4, t - .8, t + 1, back + inset, f + 1.2, g, j, along=0, bev=.8, wob=.6, rough=.34, moss=1.12, iso=True)
                for a in np.arange(x, x + w, 1.7):
                    if h(a, i, 5.) < .62: k.crystal((a + .5, t + .6, f + .6), (a + 1.4 * h(a, i) - .2, t - 1 - 7 * h(a, i, 3.) ** 2, f + 2), 1 + .7 * h(a, 6.), GRASS[int(4 * h(a, seed)) % 4])
                for q in range(int(w * (f - back - inset) / 34)):  # 草叢、石頭
                    a, c = x + 1 + (w - 2) * r(q + 20.), back + inset + 2 + (f - back - inset - 4) * r(q + 40.)
                    if r(q + 60.) < .16: k.box(a - 1.6, a + 1.6, t, t + 1.8, c - 1.3, c + 1.3, pick(STONE, q, j), q, bev=.7, iso=True)
                    else: [k.crystal((a, t + .4, c), (a + o * 1.7, t + 2.4 + 1.6 * r(q + 80.), c + .6), .9, GRASS[(q + o) % 4] * (.86 if o else 1.12)) for o in (-1, 0, 1)]
            x += w; j += 1
        low += up
    for i in range(12): a = left - 30 + (right - left + 60) * h(i, seed, 4.); a = min(max(a, (W - width) // 2 + 4), (W + width) // 2 - 6); r = 1.6 + 2 * h(i, seed, 5.); k.box(a, a + r * 2, 0, r * 1.5, Z - 3 - 3 * h(i, 8.), Z - 1, pick(STONE, i, seed), i, bev=1.2, wob=.6, iso=True)  # 山腳的碎石
    return k, dict(X=W, H=110, x0=0, top=-62, mossy=2.)

def lantern(f):
    """掛在巨獸胸前的燈籠, 原點 = 鉤子。f: 0～4 往後擺到往前擺 (2 = 垂直)"""
    k = Kit(); o = dict(wob=0, moss=0, rough=.1)
    k.box(-1.2, 1.2, -1.2, 1.2, -7, 1, IRON, along=2, **o)  # 從皮帶伸出來的鐵鉤
    n = len(k.v)
    for i in range(4): r = (1.5, .7)[i % 2]; k.box(-r, r, -2.4 - i * 2, -.4 - i * 2, -(2.2 - r), 2.2 - r, (STUD, IRON)[i % 2], along=1, bev=.2, **o)  # 鐵鍊
    k.box(-1.6, 1.6, -11, -8.4, -1.6, 1.6, IRON, **o)  # 煙囪
    k.tube([(0, -10.4, 0), (0, -12.6, 0)], [2.2, 4.8], IRON * 1.45, 1, 6, .1, moss=0); k.tube([(0, -12.4, 0), (0, -13.4, 0)], [5.2, 5.2], GOLD, 5, 6, .1, moss=-1)  # 六角的鐵頂, 黃銅邊
    k.tube([(0, -13, 0), (0, -22.4, 0)], [3.5, 3.5], hx('f0a245'), 2, 6, 0, glow=1., moss=0); k.box(-1.5, 1.5, -21.2, -15.6, 3, 3.5, hx('ffdf94'), wob=0, rough=0, glow=1., moss=0); k.box(-.6, .6, -20.4, -17, 3.4, 3.8, hx('fff6cf'), wob=0, rough=0, glow=1., moss=0)  # 玻璃和火
    for i in range(6): a = i * math.pi / 3; k.box(4 * math.cos(a) - .55, 4 * math.cos(a) + .55, -22.6, -13, 4 * math.sin(a) - .55, 4 * math.sin(a) + .55, IRON, along=1, bev=.1, **o)
    k.tube([(0, -22.2, 0), (0, -23.2, 0), (0, -24.2, 0), (0, -25, 0)], [4.8, 4.8, 2.6, .8], IRON * 1.5, 3, 6, .1, moss=0)
    a = math.radians((f - 2) * 5); k.v[n:] = [(x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a), z) for x, y, z in k.v[n:]]
    return k, dict(X=22, H=40, x0=-11, top=-8)

def torch(f):  # 插在地上、車角的火把桿子 (火焰在 make_torch.py)
    k = Kit(); k.beam((3.5, 0, 0), (3.5, 10, 0), 2.2, 2.2, BEAM[0], 1., wob=0, moss=0, rough=.3); k.box(1.6, 5.4, 8.4, 10, -2, 2, IRON, wob=0, moss=0); k.tube([(3.5, 9.6, 0), (3.5, 12.4, 0)], [2, 3.2], IRON, 1, 8, .1, moss=0); k.box(2.2, 4.8, 5, 6, -1.4, 1.4, IRON, wob=0, moss=0)
    return k, dict(X=8, H=24, x0=0, top=-23)

def shot(name, f, out):
    k, frame = wagon(int(name[5]) - 1, f) if name[:5] == 'wagon' else wheel(f, name == 'wheelx') if name[:5] == 'wheel' else platform() if name == 'platform' else globals()[name](f)
    k.shoot(out=out, **frame)
