# 用小方塊堆出猛獁和戰車 (docs/2.5D做法.md)。單位 = 一個方塊 = 畫面上 2 個像素; x 往右, y 往上, z 往鏡頭。
# 用法 (在專案資料夾): python assets/voxel/make_voxel.py 暫存資料夾   再跑   godot --headless --path . -s assets/voxel/make_mesh.gd -- 暫存資料夾
# 鏡頭不會轉, 所以只留看得到的面。每個模型輸出:
#   <名字>.png    顏色, 各格動作左右排 (透明度 255 = 照光, 200 = 自己發光, 150 = 外框)
#   <名字>_n.png  法線
#   <名字>.res    形狀 (每格動作一個 surface), 只用來接影子、投影子; 顏色照畫面位置貼上去
# 造型照沙子軒的 Codex 圖 (#371 的猛獁、#341 的戰車)。戰車每一級的大小照 data.gd 的 WAGON_BODY
import json, os, sys
from multiprocessing import Pool
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__))
hx = lambda s: np.array([int(s[i:i+2], 16) for i in (0, 2, 4)]) / 255
LINE = hx('1a1721')
# 戰車只用野外素材圖 (assets/v2 的破屋、木桶、倒木、營地) 裡有的顏色, 站在一起才像同一套圖; 最後一排是鐵、銅、褪色的布
PAL = np.array([hx(c) for c in '''201f2c 2e2427 3a2c29 48352e 494130 5b4530 644e34 655442 6e523a 75503a 7d5a3c 785d39 87653f 906f47 a87a4c af8b46 c09d68
524e2f 5d5829 6f7230 7e793c 776449 857e6a aaa28d
494a50 5f6062 73716b 8f8c80 7a4038 a45a4c c8b88e e0d0a4'''.split()])
def h(*a):  # 固定的亂數 0..1
    v = sum(np.asarray(k) * m for k, m in zip(a, (127.1, 311.7, 74.7)))
    return np.modf(np.abs(np.sin(v) * 43758.5453))[0]
def blur(a, r):
    a = a.astype(np.float32)
    for ax in range(3):
        for _ in range(2):
            p = np.pad(a, [(r + 1, r) if i == ax else (0, 0) for i in range(3)])
            c = np.cumsum(p, ax)
            n = a.shape[ax]
            a = (np.take(c, range(2 * r + 1, 2 * r + 1 + n), ax) - np.take(c, range(0, n), ax)) / (2 * r + 1)
    return a

class Model:
    def __init__(s, X, Y, Z, x0, z0):
        s.occ = np.zeros((X, Y, Z), bool)
        s.col = np.zeros((X, Y, Z, 3), np.float32)
        s.glow = np.zeros((X, Y, Z), bool)
        s.x0, s.z0 = x0, z0
        s.x, s.y, s.z = np.meshgrid(np.arange(X) + x0, np.arange(Y), np.arange(Z) + z0, indexing='ij')
    def put(s, m, c):
        s.occ |= m
        c = np.asarray(c, np.float32)
        s.col[m] = c if c.ndim == 1 else c[m]
        if s.nor is not None: s.nor[m] = 0  # 蓋掉原本的東西, 朝向也要跟著換

    pal = PAL
    nor = None
    def shoot(s, smooth, edge):
        """從鏡頭看過去的一張圖: 顏色、法線、每個像素的深度 (y + z) 和是哪一種面。smooth: 圓滾滾的 (法線用算的); edge: 前後差這麼多就描線"""
        X, Y, Z = s.occ.shape
        o = np.pad(s.occ, 1)
        f = blur(o, 3)
        g = -np.stack(np.gradient(f), -1)[1:-1, 1:-1, 1:-1]
        g /= np.linalg.norm(g, axis=-1, keepdims=True) + 1e-6
        if s.nor is not None: g = np.where(s.nor.any(-1, keepdims=True), g * .35 + s.nor * .65, g); g /= np.linalg.norm(g, axis=-1, keepdims=True) + 1e-6  # 有稜角的模型: 一面一個方向
        ao = blur(o, 4)[1:-1, 1:-1, 1:-1]
        H = Y + Z + 2  # 第幾排 = z - y, 從 -(Y) 開始
        deep = np.full((X, H), -1, int)
        rgb = np.zeros((X, H, 4), np.float32); nor = np.zeros((X, H, 3), np.float32)
        kind = np.zeros((X, H), int); ys = np.zeros((X, H), int); zs = np.zeros((X, H), int)
        for t in (0, 1):  # 0 朝上的面, 1 朝前的面
            nb = o[1:-1, 2:, 1:-1] if t == 0 else o[1:-1, 1:-1, 2:]
            i, j, k = np.nonzero(s.occ & ~nb)
            row = k - j - (1 - t) + Y + 1
            d = j + k
            order = np.argsort(d, kind='stable')  # 靠近鏡頭的最後寫
            i, j, k, row, d = (a[order] for a in (i, j, k, row, d))
            keep = d > deep[i, row]
            i, j, k, row, d = (a[keep] for a in (i, j, k, row, d))
            c = s.col[i, j, k].copy()
            m = np.select([ao[i, j, k] > .72, ao[i, j, k] > .6], [.66, .84], 1.0)  # 凹進去的地方暗一階
            if not smooth:
                up = o[i + 1, np.minimum(j + 2, Y + 1), k + 1]; fr = o[i + 1, j + 1, np.minimum(k + 2, Z + 1)]
                m = np.where(up, m, 1.28) if t else np.where(fr, m, 1.2)  # 木頭的邊亮一條
            n = g[i, j, k] if smooth else np.tile([0, 1, 0] if t == 0 else [0, 0, 1], (len(i), 1))
            deep[i, row] = d
            rgb[i, row, :3] = np.clip(c * m[:, None], 0, 1)
            rgb[i, row, 3] = np.where(s.glow[i, j, k], 200 / 255, 1)
            nor[i, row] = n; kind[i, row] = t; ys[i, row] = j; zs[i, row] = k
        far = deep.copy()
        for ax in (0, 1):  # 外框和裡面前後差很多的地方描一條深色
            for sg in (1, -1):
                nb = np.roll(deep, sg, ax)
                hit = (nb >= 0) & (deep < 0) & (far < 0)
                far[hit] = nb[hit]; kind[hit] = 1; zs[hit] = np.roll(zs, sg, ax)[hit]
                inner = (deep >= 0) & (nb - deep > edge)
                rgb[inner, :3] *= .5
        rim = (deep < 0) & (far >= 0)
        if True:  # 只留素材圖裡有的顏色
            q = (deep >= 0) & (rgb[..., 3] > .9)
            rgb[q, :3] = s.pal[((rgb[q][:, None, :3] - s.pal) ** 2 * [.9, 1.4, .7]).sum(-1).argmin(1)]
        rgb[rim] = [*LINE, 150 / 255]
        if True:  # 外框跟著旁邊的顏色走 (深咖啡), 不要一整圈黑的
            for a, b in zip(*np.nonzero(rim)):
                near = [rgb[a + i, b + j, :3] for i, j in ((0, 1), (0, -1), (1, 0), (-1, 0)) if 0 <= a + i < X and 0 <= b + j < H and deep[a + i, b + j] >= 0]
                if near: rgb[a, b, :3] = PAL[2] if np.mean(near) > .36 else PAL[1]
        nor[rim] = [0, 0, 1]
        for a, b in ((i, j) for i, j in zip(*np.nonzero(rim))):  # 外框貼在旁邊那個面的同一個前後位置
            ys[a, b] = zs[a, b] - (b - Y - 1)
        return rgb, nor, kind, ys, zs, far

def rects(kind, ys, zs, far, x0, z0, Y):
    """一樣平面、連在一起的像素併成長方形"""
    X, H = far.shape
    plane = np.where(far < 0, -9999, np.where(kind == 0, ys * 2, zs * 2 + 1))
    runs = {}; out = []
    for b in range(H):
        now = {}; a = 0
        while a < X:
            p = plane[a, b]
            e = a + 1
            while e < X and plane[e, b] == p:
                e += 1
            if p != -9999:
                now[(a, e, p)] = runs.pop((a, e, p), b)
            a = e
        out += [(*k, s, b) for k, s in runs.items()]
        runs = now
    out += [(*k, s, H) for k, s in runs.items()]
    V = []
    for a, e, p, s, b in out:
        r0, r1 = s - Y - 1, b - Y - 1  # 排 = z - y
        if p % 2 == 0:
            y = p // 2 + 1
            V.append([(a, y, r0 + y), (e, y, r0 + y), (e, y, r1 + y), (a, y, r1 + y)])
        else:
            z = p // 2 + 1
            V.append([(a, z - r0, z), (e, z - r0, z), (e, z - r1, z), (a, z - r1, z)])
    return np.array(V, float) + [x0, 0, z0 * 1.0]

def sheet(far, x0, z0, Y, step=3):
    """圓滾滾的模型: 每 step 個像素一格的起伏的布, 顏色和洞照圖 (面數少很多)"""
    X, H = far.shape
    d = np.where(far < 0, np.nan, far + 1.5)
    for _ in range(step + 2):  # 往外多長幾格, 邊緣的格子才有深度
        p = np.pad(d, 1, constant_values=np.nan)
        with np.errstate(all='ignore'):
            import warnings
            with warnings.catch_warnings():
                warnings.simplefilter('ignore')
                m = np.nanmean([p[:-2, 1:-1], p[2:, 1:-1], p[1:-1, :-2], p[1:-1, 2:]], 0)
        d = np.where(np.isnan(d), m, d)
    V = []
    def at(a, b):
        a_, b_ = min(a, X - 1), min(b, H - 1)
        q = d[max(a_ - 1, 0):a_ + 1, max(b_ - 1, 0):b_ + 1]
        r = b - Y - 1; D = np.nanmean(q) if not np.isnan(q).all() else 0
        return (a, (D - r) / 2, (D + r) / 2)
    for a in range(0, X, step):
        for b in range(0, H, step):
            if (far[a:a + step, b:b + step] >= 0).any():
                e, c = min(a + step, X), min(b + step, H)
                V.append([at(a, b), at(e, b), at(e, c), at(a, c)])
    return np.array(V, float) + [x0, 0, z0 * 1.0]

def shot(a):  # 一個模型的一格: (哪一個, 第幾格)
    name, k = a
    if name in BEASTS: import beasts, glb, cutout; m, smooth, edge = (mammoth if name == 'mammoth' else getattr(cutout if name == 'stag' else glb if name in glb.SRC else beasts, name))(k), True, 9
    elif name == 'wheel': m, smooth, edge = wheel(k), False, 99
    elif name == 'wheelx': import gear; m, smooth, edge = gear.wheelx(k), False, 99
    elif name in GEAR: import gear; m, smooth, edge = getattr(gear, name)(k), False, 14
    else:  # 戰車的 4 格: 完好、血量 75%、50%、25% 以下
        m, smooth, edge = wagon(int(name[-1]) - 1), False, 14
        if k: import gear; gear.wreck(m, int(name[-1]) - 1, k)
    return m.shoot(smooth, edge) + (m.occ.shape[1], m.x0, m.z0)

def save(name, shots, out):
    """shots: 幾格動作 (同樣大小); 全部裁成同一個範圍"""
    smooth = name in BEASTS
    any_ = np.any([s[5] >= 0 for s in shots], 0)
    a = np.nonzero(any_.any(1))[0]; b = np.nonzero(any_.any(0))[0]
    a0, a1, b0, b1 = a[0], a[-1] + 1, b[0], b[-1] + 1
    Y, x0, z0 = shots[0][6:]
    cut = lambda i: np.concatenate([s[i][a0:a1, b0:b1] for s in shots], 0).transpose(1, 0, 2)
    Image.fromarray((cut(0) * 255 + .5).astype(np.uint8), 'RGBA').save(f'{HERE}/{name}.png')
    Image.fromarray((cut(1) * 127.5 + 128).clip(0, 255).astype(np.uint8), 'RGB').save(f'{HERE}/{name}_n.png')
    counts = []
    with open(f'{out}/{name}.v', 'wb') as f:
        for s in shots:
            V = sheet(s[5], x0, z0, Y) if smooth else rects(*s[2:6], x0, z0, Y)
            if name[:5] == 'wagon':  # 車頭、車尾的側面: 鏡頭看不到 (剛好是一條線), 但是要擋住太陽
                c, d = SPAN[int(name[-1]) - 1]; w = NARROW[int(name[-1]) - 1] * 2
                V = np.concatenate([V, [[(q, DECK, -31), (q, DECK, 32 - w), (q, 14, 32 - w), (q, 14, -31)] for q in (c + .5, d + .5)]])
            V.reshape(-1, 3).astype('<f4').tofile(f); counts.append(len(V))
    # 圖的左上角在哪: x 和 排 (z - y)
    json.dump({'at': [int(a0 + x0), int(b0 - Y - 1 + z0)], 'size': [int(a1 - a0), int(b1 - b0)], 'quads': counts}, open(f'{out}/{name}.json', 'w'))
    print(name, (a1 - a0, b1 - b0), '每格面數', counts[:3], flush=True)

def wood(al, ac, w, base, seed=0, joint=46, seam=0):
    """舊木板: al 沿著木紋, ac 橫的。每塊板深淺不同, 有斷斷續續的木紋、木節、磨白的地方; 縫也不是一條直線到底"""
    i = np.floor(ac / w); t = h(i + seed, 3.); al = al + np.floor(t * 37)
    n = np.floor(al / joint); t = h(i * 3 + seed, n + 5.)
    c = np.ones(al.shape + (3,)) * hx(base[0]); c[t > .4] = hx(base[1]); c[t > .72] = hx(base[2])
    row = np.floor(ac)
    g = h(np.floor((al + row * 5) / 7), row, seed + 1.); c = np.where((g < .14)[..., None], c * .84, np.where((g > .92)[..., None], c * 1.12, c))  # 一段一段的木紋
    worn = h(np.floor(al / 13), np.floor(ac / 3), seed + 2.); c = np.where((worn > .93)[..., None], c * 1.12, np.where((worn < .08)[..., None], c * .86, c))
    kx, kr = np.mod(al, joint) - 8 - t * (joint - 16), np.mod(ac, w) - w / 2  # 木節
    c = np.where(((t > .55) & (np.abs(kx) < 2) & (np.abs(kr) < 1.2))[..., None], hx('48352e'), c)
    gap = (np.mod(al, joint) < 1) | ((np.mod(ac, w) < 1) & (h(np.floor(al / 5), i, seed + 3.) > .16))
    return np.where(gap[..., None], c * seam if seam else hx('48352e'), c)

def deck(m, down, tie=(13, 43, 15), foot=32, side=23):
    """背上的平台 (不要房子): 放木頭、石頭, 坐救回來的人。每隻巨獸都一樣高、一樣大, 人站的位置才對得上。直接用方塊的座標, 木板的縫才會整齊
    tie: 繩子綁在身上哪裡; foot: 梯子最下面多高; side: 梯子離中線多遠 (胖的要往外)"""
    ground = getattr(m, 'ground', m.y)  # 離地多高 (beasts.py 的 m.y 已經跟著身體往下沉過)
    x, y, z = m.x, ground + down, m.z; az = np.abs(z)
    X0, X1, Y0, Z1 = 14, 84, 70, 22
    m.occ[(x >= X0 - 2) & (x <= X1 + 2) & (y >= Y0 - 4)] = False
    m.put((x >= X0) & (x <= X1) & (y >= Y0 - 4) & (y < Y0) & (az <= Z1), wood(x, az, 6, ('6b4a35', '7a5540', '5b4030')))
    m.put((x >= X0 - 2) & (x <= X1 + 2) & (y >= Y0) & (y < Y0 + 2) & (az <= Z1 + 2), wood(x, z, 6, LOOK[2][0], 2))
    for px in (X0, X0 + 22, X0 + 45, X1 - 2):
        for sz in (1, -1): m.put((x >= px - 1) & (x <= px + 2) & (y >= Y0) & (y < Y0 + 12) & (z * sz >= Z1 - 1) & (z * sz <= Z1 + 2), hx('906f47'))
    m.put((x >= X0) & (x <= X1) & (y >= Y0 + 7) & (y < Y0 + 9) & (np.abs(az - Z1 - .5) < 1.1), wood(x, y, 9, ('87653f', '906f47', '75503a'), 5))
    for px in (X0, X1): m.put((np.abs(x - px) < 1.1) & (y >= Y0 + 7) & (y < Y0 + 9) & (az <= Z1), hx('87653f'))
    lad = (z >= side) & (z <= side + 1) & (y >= foot) & (y < Y0)  # 梯子
    m.put(lad & ((np.abs(x - 49.5) < 1) | (np.abs(x - 62.5) < 1)), hx('906f47')); m.put(lad & (x > 50) & (x < 62) & (np.mod(y, 7) < 2), hx('87653f'))
    ropes(m, ground, down, tie)

def ropes(m, ground, down, tie):
    for sg in (1, -1):  # 拉車的繩子: 一頭在車的拉桿 (不跟著身體動), 一頭在身上
        a, b = np.array([-6, 22, sg * 2]), np.array([tie[0], tie[1] - down, sg * tie[2]]); d = b - a; q = np.stack([m.x - a[0], ground - a[1], m.z - a[2]], -1); t = np.clip(q @ d / (d @ d), 0, 1)
        m.put(np.linalg.norm(q - t[..., None] * d, axis=-1) < 1.5, np.where((np.mod(m.x + m.y, 4) < 1)[..., None], hx('8a6a48'), hx('c9a878')))

STEPS = ((61, 3), (64, 7), (67, 10))  # 台階: 從哪裡開始, 高幾個方塊 (view/actor.gd 的 lift() 照這個)
def deck_steps(m, down, tie):
    """骨面巨鹿的平台, 照設計圖: 後面低、前面高, 中間三階。低的那層和 deck() 一樣高、梯子一樣寬, 人站的位置才對得上"""
    ground = getattr(m, 'ground', m.y); x, y, z = m.x, ground + down, m.z; az = np.abs(z); X0, X1, Y0, Z1 = 14, 86, 70, 22; A, UP = STEPS[-1]; top = Y0 + 2 + UP
    box = lambda a, b, c, d, w=Z1, i=-1: (x >= a) & (x <= b) & (y >= c) & (y < d) & (az <= w) & (az > i)
    iron = lambda q, a, b, c, d: (m.put(q & (x >= a) & (x <= b) & (y >= c) & (y < d), hx('494a50')), m.put(q & (np.abs(x - (a + b) / 2) < .9) & (np.abs(y - (c + d - 1) / 2) < .9), hx('8f8c80')))
    m.occ[(x >= X0 - 2) & (x <= X1 + 2) & (y >= Y0 - 4)] = False
    m.put(box(X0, X1, Y0 - 4, Y0), wood(x, az, 6, ('6b4a35', '7a5540', '5b4030')))
    m.put(box(X0 - 2, A, Y0, Y0 + 2, Z1 + 1), wood(x, z, 6, LOOK[2][0], 2))  # 低的那層
    m.put(box(X0 - 2, X1 + 2, Y0 - 5, Y0, Z1 + 1, Z1 - 1), wood(x, y, 6, ('87653f', '7d5a3c', '75503a'), 5))  # 前後的粗樑
    for a, up in STEPS[:-1]: m.put(box(a, A, Y0 + 2, Y0 + 2 + up, 21), np.where(((x < a + 1) | (y < Y0 + up))[..., None], hx('48352e'), np.where((np.abs(z) > 19)[..., None], hx('87653f'), hx('c08c55'))))
    m.put(box(A, X1, Y0, top - 5, 20), hx('2e2427')); m.put(box(A, X1 + 2, top - 5, top, Z1 + 1, Z1 - 2), wood(x, y, 6, ('87653f', '7d5a3c', '75503a'), 7)); m.put(box(A, X1 + 2, top - 2, top, Z1), wood(x, z, 6, LOOK[2][0], 4))  # 高的那層, 下面空的
    m.put(box(A, X1 + 2, top - 5, top - 2, Z1) & ((x < A + 2) | (x > X1)), hx('75503a'))
    for px, lo, hi in ((X0 - 1, Y0 - 5, Y0 + 13), (44, Y0 - 5, Y0 + 12), (A, Y0 - 5, top + 10), (X1 - 1, Y0 - 5, top + 10)):  # 粗柱子, 頭上鋸得亮一點
        q = box(px, px + 3, lo, hi, Z1 + 2, Z1 - 2); m.put(q, wood(y, x + z, 9, ('87653f', '906f47', '7d5a3c'), px)); m.put(q & (y >= hi - 1), hx('a87a4c'))
        iron(q, px, px + 3, Y0 - 5, Y0 - 1); top > lo and px >= A and iron(q, px, px + 3, top - 5, top - 1)
    for a, b, h_ in ((X0 + 3, 44, Y0 + 7), (A + 3, X1 - 1, top + 5)): m.put(box(a, b, h_, h_ + 3, Z1 + 1, Z1 - 1), wood(x, y, 9, ('87653f', '906f47', '75503a'), 5))
    for px, h_ in ((X0, Y0 + 7), (X1 + 1, top + 5)): m.put(box(px - 1, px, h_, h_ + 3), wood(z, y, 9, ('87653f', '75503a', '785d39'), 3))
    q = np.hypot((x - 78) / 1.3, z + 12); m.put((np.abs(q - 4) < 1.1) & (y >= top) & (y < top + 2), np.where((np.mod(x + z, 3) < 1)[..., None], hx('8a6a48'), hx('c9a878')))  # 高台上捲起來的繩子
    lad = (z >= 23) & (z <= 24) & (y >= 26) & (y < Y0 + 1)  # 梯子
    m.put(lad & (y >= 28) & (x > 50) & (x < 62) & (np.mod(y, 7) < 2), hx('906f47')); m.put(lad & ((np.abs(x - 49.5) < 1.1) | (np.abs(x - 62.5) < 1.1)), hx('87653f'))
    ropes(m, ground, down, tie)

SIZE = .74  # 比樣本小一點: 太大會擋住打架的地方
def mammoth(pose):
    """pose: 0～11 走路, 12 站著, 13 蹲到一半, 14 趴著, 15 趴著吸氣"""
    m = Model(182, 100, 64, -8, -32)
    walk = pose < 12; ph = pose / 12 * 2 * np.pi
    down = {13: 7, 14: 14, 15: 13}.get(pose, 0) + (int(np.sin(ph * 2) > .3) if walk else 0)  # 身體沉幾個方塊
    low = down / SIZE
    x, y, z = m.x / np.float32(SIZE), m.y / np.float32(SIZE), m.z / np.float32(SIZE)
    ground = y; y = y + np.float32(low)  # 身體的座標: 整個往下沉
    nod = (1.8 * np.sin(ph * 2 + .8) if walk else {14: -5, 15: -4}.get(pose, 0)); sway = 5 * np.sin(ph) if walk else 0
    y = y - np.float32(nod) * np.clip((x - 128) / 30, 0, 1)  # 點頭: 頭、鼻子、牙一起動
    az = np.abs(z)
    ell=lambda c,r:(np.sqrt(((x-c[0])/r[0])**2+((y-c[1])/r[1])**2+((z-c[2])/r[2])**2)-1)*min(r)
    def smin(a,b,k=9): q=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-q)+a*q-k*q*(1-q)
    def cap(a,b,ra,rb):
        a,b=np.array(a,float),np.array(b,float); d=b-a; t=np.clip(((x-a[0])*d[0]+(y-a[1])*d[1]+(z-a[2])*d[2])/(d@d),0,1)
        return np.sqrt((x-a[0]-t*d[0])**2+(y-a[1]-t*d[1])**2+(z-a[2]-t*d[2])**2)-(ra+(rb-ra)*t)
    def capg(a, b, ra, rb):  # 腳: 照地面的座標算, 不跟著身體沉
        a, b = np.array(a, float), np.array(b, float); d = b - a; t = np.clip(((x-a[0])*d[0]+(ground-a[1])*d[1]+(z-a[2])*d[2])/(d@d+1e-6), 0, 1)
        return np.sqrt((x-a[0]-t*d[0])**2+(ground-a[1]-t*d[1])**2+(z-a[2]-t*d[2])**2)-(ra+(rb-ra)*t)
    legs = np.full(x.shape, 99., np.float32); feet = [(38, 17, 0), (122, 18, .25), (58, -17, .5), (146, -16, .75)]  # 象的走法: 同一邊的後腳、前腳接著走
    paws = []
    for lx, lz, late in feet:
        t = (pose / 12 + late) % 1.0 if walk else 0
        fx_, up = (9 - 24 * t / .7, 0) if walk and t < .7 else (-15 + 24 * (t - .7) / .3, 8 * np.sin((t - .7) / .3 * np.pi)) if walk else (0, 0)  # 踩著往後推, 再抬起來往前跨
        hip = 36 - low; hip = max(hip, 15)
        g_ = lambda a, b, ra, rb: capg((a[0], a[1], a[2]), (b[0], b[1], b[2]), ra, rb)
        legs = np.minimum(legs, g_((lx + 2 + fx_ * .25, hip, lz * .9), (lx + fx_, 14 + up, lz), 15.5, 13.5))
        legs = np.minimum(legs, np.maximum(g_((lx + fx_, 7 + up, lz), (lx + 3 + fx_, 7 + up, lz), 15, 15), up - ground))
        paws.append((lx + fx_, up, lz))
    body=smin(ell((78,62,0),(66,33,30)),ell((122,70,0),(38,36,30)),14)
    head=smin(ell((160,80,0),(25,29,22)),ell((158,101,0),(19,15,17)),8)
    fur=smin(body,head,9)
    # 毛: 一撮一撮往下尖
    th=np.arctan2(y-62,az+.01)*34; W,H=11.,17.
    vv=th+.12*x; j=np.floor(vv/H); u=x+.30*th+h(j,1.)*9; i=np.floor(u/W); fx=u/W-i; fv=vv/H-j+.35*(h(i,j)-.5); inside=np.abs(fx-.5)<.5*np.clip(fv*1.5+.05,0,1)
    fur=fur-np.where(inside,2.6*np.clip(1.1-fv,0,1),0)
    hem=33-10*np.abs(np.mod(x/13+h(np.floor(x/13),2.)*.3,1)-.5)*2-5*h(np.floor(x/6.5),5.)
    skirt=(np.abs(az-24.5+.0022*(x-85)**2*.6)<3.5)&(y>hem)&(y<64)&(x>18)&(x<150)
    chin=(az<15)&(x>150)&(x<176)&(y<66)&(y>44-9*np.abs(np.mod(x/9,1)-.5)*2+.5*az)
    furm=(fur<0)|skirt|chin
    m.put(legs<0,np.where((h(np.floor(x/3),np.floor(y/7),np.floor(z/3))<.28)[...,None],hx('48352e'),hx('5b4530')))
    for lx, up, lz in paws:  # 腳趾甲
        for a in (-9,0,9):
            m.put(np.sqrt(((x-lx-4-a)/4.4)**2+((ground-4-up)/6)**2+((z-lz-13.5+abs(a)*.25)/4)**2)<1,hx('857e6a'))
    c=np.where((fx<.42)[...,None],hx('87653f'),hx('6e523a')); c=np.where((fv>.72)[...,None],hx('5b4530'),c)
    mossy=(y+10*h(i,j,4.)+6*np.sin(x/9.)>84)|(h(np.floor(i/2),np.floor(j/2),6.)<.16); m_=np.where((fx<.42)[...,None],hx('7e793c'),hx('6f7230')); m_=np.where((fv>.72)[...,None],hx('5d5829'),m_); c=np.where(mossy[...,None],m_,c)
    c=np.where((~inside)[...,None],hx('48352e'),c); c=np.where(((y<40)&(h(i,j,2.)<.55))[...,None],hx('5b4530'),c)
    m.put(furm,c)
    m.put((cap((10,66,0),(0,34,0),4,3)<0),hx('5b4a30'))
    # 象鼻、耳朵
    pts=[(181,76),(189,60),(192,44),(192,30),(196,18),(205,13),(212,18)]
    pts=[(px+sway*(k/6)**1.5,py+min(low,12)*(k/6)) for k,(px,py) in enumerate(pts)]  # 越靠鼻尖甩越多; 趴下時鼻尖不要插進地裡
    for a,(p,q) in enumerate(zip(pts,pts[1:])):
        d=cap((*p,0),(*q,0),12.5-a*1.45,11.2-a*1.45)<0
        m.put(d,np.where((np.mod(y+x*.35,5)<1.2)[...,None],hx('48352e'),hx('6e523a')))
    ear=ell((139,80,0),(13,21,99))<0
    m.put(ear&(np.abs(az-28+.05*(139-x))<2.6),np.where((((x-139)/9)**2+((y-79)/16)**2<1)[...,None],hx('5b4530'),hx('644e34')))
    # 青石板 (身體兩側、腳上) 和頭上的石面
    surf=m.occ
    def plate(px,py,rx,ry,sk,on,y=y):
        a=np.abs((x-px)+sk*(y-py))/rx; b=np.abs(y-py)/ry; d=np.maximum(np.maximum(a,b),(a+b)*.72)
        near=(np.abs(on)<3.2)&(az>12)&(d<1); c=np.where((d>.80)[...,None],hx('494a50'),hx('73716b'))
        c=np.where(((d<.8)&(h(np.floor((x+y)/5),np.floor(y/4),px)<.25))[...,None],hx('8f8c80'),c); c=np.where(((d<.8)&(h(np.floor(x/3),np.floor(y/3),py)<.09))[...,None],hx('6f7230'),c)
        m.put(near&(z>0),c); m.put(near&(z<0),c)
    for a in ((44,64,15,16,.25,body),(106,60,15,15,-.3,body),(paws[0][0],24+paws[0][1]-low*.6,9,8,.2,legs,ground),(paws[1][0],25+paws[1][1]-low*.6,10,9,-.2,legs,ground)): plate(*a)
    mask=(blur(surf,2)>.10)&(x>146)&(y>90+.45*(170-x))&(y+0*x>0)
    pat=np.abs(np.sin((x*.9+y)*.16)*7+(y-103)-az*.35)<1.7
    m.put(mask,np.where(pat[...,None],hx('af8b46'),np.where((h(np.floor(x/4),np.floor(y/4),np.floor(z/4))<.3)[...,None],hx('5f6062'),hx('73716b'))))
    eye=(blur(m.occ,1)>.25)&(((x-174)/4.2)**2+((y-82)/3.2)**2<1)&(az>8); m.put(eye,hx('201f2c'))
    if pose < 14:  # 趴著睡的時候眼睛閉起來
        e2=eye&(np.abs(x-175)<1.6)&(np.abs(y-82.5)<1.3); m.put(e2,hx('f0b04c')); m.glow|=e2
    # 長牙
    prev=None
    for k in range(15):
        t=k/14; p=np.array([176+34*t+4*np.sin(t*3),62-52*t+58*t*t,14+7*np.sin(t*2.6)])
        if prev is not None:
            for sg in (1,-1):
                a,b=prev*[1,1,sg],p*[1,1,sg]; d=cap(a,b,5-3*t,4.8-3*t)<0
                m.put(d,np.where((y+x*.2>p[1]+x*.2+1)[...,None],hx('e0d0a4'),hx('c09d68')))
        prev=p
    # 皮帶、木軛
    band=np.abs(x-133-(y-62)*.22)<3.6
    m.put(band&(blur(m.occ,2)>.16)&(y>46)&(x<150),np.where((np.abs(x-133-(y-62)*.22)>2.4)[...,None],hx('48352e'),hx('75503a')))
    for sg in (1,-1): m.put(ell((134,64,sg*30),(5,5,3.5))<0,hx('c9a25a'))
    deck(m, down)
    return m

# 戰車: 每一級的車尾、車頭 (方塊), 照 data.gd 的 WAGON_BODY; 原點 = 巨獸位置
SPAN = [(40, 119), (8, 119), (-22, 119), (-56, 119), (-102, 119)]
WHEELS = [1, 2, 2, 3, 4]
NARROW = [9, 6, 3, 0, 0]  # 小車的甲板比較窄: 前面少掉這個數字的兩倍 (data.gd 的 WAGON_TRIM = 四倍)
DECK = 38  # 甲板多高
LOOK = [  # 甲板、車身、欄杆 的木頭顏色 (越高級越新、越亮, 都是舊木頭)
    (('75503a', '6e523a', '644e34'), ('5b4530', '644e34', '48352e'), ('75503a', '785d39', '5b4530')),
    (('75503a', '785d39', '6e523a'), ('5b4530', '644e34', '494130'), ('785d39', '87653f', '644e34')),
    (('785d39', '7d5a3c', '75503a'), ('5b4530', '644e34', '494130'), ('785d39', '87653f', '75503a')),
    (('785d39', '87653f', '7d5a3c'), ('5b4530', '655442', '494130'), ('87653f', '906f47', '75503a')),
    (('87653f', '7d5a3c', '785d39'), ('5b4530', '655442', '494130'), ('87653f', '906f47', '785d39'))]

def wheels(lv):
    a, b = SPAN[lv]
    if lv == 0: return [92]  # 兩輪小車: 輪子在前、樓梯在後
    return [round(v) for v in np.linspace(a + 25, b - 24, WHEELS[lv])]

def wagon(lv):
    x0, x1 = SPAN[lv]
    m = Model(x1 - x0 + 44, DECK + 26, 86, x0 - 4, -38); x, y, z = m.x, m.y, m.z; d = NARROW[lv]; az = np.abs(z + d) + d; z = z + d * 2  # z: 離車前面多遠 (0 = 最寬的車的中間); az: 離車中間多遠
    deck, side, rail = LOOK[lv]; DK = DECK; L = x1
    box = lambda a, b, c, d, e, f: (x >= a) & (x <= b) & (y >= c) & (y <= d) & (z >= e) & (z <= f)
    m.put(box(x0 + 4, L - 4, 16, DK - 3, -99, 99) & (az <= 27), wood(x, y, 7, side, 1, 60))
    m.put(box(x0, L, DK - 2, DK, -99, 99) & (az <= 31), wood(x, z, 7, deck, 2, seam=.62))
    m.put((x >= x0) & (x <= L) & (y > DK) & (y <= DK + 5) & (az >= 29) & (az <= 31), wood(x, y, 9, side, 6))  # 圍著甲板的矮側板
    for px in (x0, L - 2): m.put((x >= px) & (x <= px + 2) & (y > DK) & (y <= DK + 5) & (az <= 30), wood(z, y, 9, side, 7))
    m.put((x >= x0) & (x <= L) & (y >= DK - 5) & (y <= DK - 1) & (az >= 31) & (az <= 32), wood(x, y, 9, rail, 3))
    step = 34 if lv else 28; n = round((L - x0) / step); posts = [round(v) for v in np.linspace(x0, L - 4, n + 1)]
    iron = hx('5f6062') if lv < 4 else hx('af8b46')
    for q, px in enumerate(posts):  # 車身的直柱、欄杆的柱子
        f = (x >= px) & (x <= px + 4) & (y >= 14) & (y < DK - 4) & (az >= 27) & (az <= 29)
        m.put(f, hx(rail[2])); m.put(f & (np.abs(x - px - 2) < 1) & ((np.abs(y - 19) < 1.1) | (np.abs(y - 29) < 1.1)), hx('8f8c80'))
        tall = (12, 13, 14, 15, 16)[lv] + (3 if q in (0, n) else int(h(q, lv) * 3))  # 手工鋸的, 高低不齊
        f = (x >= px) & (x <= px + 4) & (y >= DK - 4) & (y <= DK + tall) & (az >= 28) & (az <= 33)
        m.put(f, np.where((h(x, np.floor(y / 6), q) < .3)[..., None], hx(rail[2]), hx(rail[1]))); m.put(f & (y > DK + tall - 2), hx('906f47') if lv < 4 else hx('af8b46'))
        if lv >= 2: m.put(f & (y >= DK - 3) & (y <= DK - 1), iron)
    for yy in ((8,) if lv == 0 else (5, 11)):
        m.put((x >= x0) & (x <= L) & (y >= DK + yy) & (y <= DK + yy + 1) & (np.abs(az - 30.5) < 1.6), wood(x, y, 9, rail, 4 + yy))
        for px in (x0 + 1, L - 2): m.put((np.abs(x - px) < 1.6) & (y >= DK + yy) & (y <= DK + yy + 1) & (az <= 30), hx(rail[0]))
    if lv >= 2:  # 車身的鐵條
        m.put((x >= x0 + 4) & (x <= L - 4) & (np.abs(y - 24) < 1.1) & (az >= 27) & (az <= 28), iron)
        m.put((x >= x0 + 4) & (x <= L - 4) & (np.abs(y - 24) < .6) & (np.mod(x - x0, 8) < 1) & (az >= 28) & (az <= 28), hx('8f8c80'))
    cx = wheels(lv); gaps = [(a + b) // 2 for a, b in zip(cx, cx[1:])]
    mid = min(gaps, key=lambda v: abs(v - (x0 + L) // 2)) if gaps else x0 + 13  # 梯子和旗子都放在兩個輪子中間, 才不會被輪子擋住
    for px in [v for v in gaps if v != mid] if lv >= 3 else []:  # 掛在車身上的紅布和徽章
        f = (np.abs(x - px) <= 7) & (y >= 10 + np.abs(np.abs(x - px) - 3.5) * .9) & (y <= DK - 4) & (z >= 30) & (z <= 31)
        m.put(f, np.where((np.abs(np.abs(x - px) - 6) < .6)[..., None], hx('af8b46'), np.where((np.mod(x, 5) < 2)[..., None], hx('7a4038'), hx('a45a4c'))))
        m.put(f & (np.abs(x - px) + np.abs(y - 24) < 4.6) & (np.abs(x - px) + np.abs(y - 24) > 1.6), hx('c09d68'))
    m.occ[(np.abs(x - mid) < 9) & (y > DK) & (az > 27)] = False  # 欄杆在樓梯那裡開口 (後面也有一把)
    m.occ[(np.abs(x - mid) < 9) & (az > 32)] = False; m.put(box(mid - 8, mid + 8, DK - 2, DK, -99, 99) & (az <= 32), wood(x, z, 7, deck, 2))
    top = lambda k: DK - (k - 32) * DK / 13.  # 樓梯往前多遠的地方有多高; 踩到地的位置和 logic/deck.gd 的 FOOT 一樣
    lad = (z >= 33) & (z <= 45)
    for k in range(6):  # 踏板: 上面亮、前面暗, 一階一階看得出來
        a = 33 + k * 2; t = round(top(a + 1))
        m.put((np.abs(x - mid) <= 8) & (z >= a) & (z <= a + 1) & (y >= max(t - 5, 0)) & (y <= t), np.where((y >= t - 1)[..., None], hx(rail[1]), hx(side[2])))
    side_ = lad & (np.abs(np.abs(x - mid) - 9) < 1.1)
    m.put(side_ & (np.abs(y - top(z)) < 4) & (y >= 0), hx(rail[2]))  # 兩邊的斜板
    for a, t in ((34, 12), (44, 11)):  # 扶手的柱子
        m.put((np.abs(np.abs(x - mid) - 9) < 1.1) & (z >= a) & (z <= a + 1) & (y >= max(top(a) - 3, 0)) & (y <= top(a) + t), hx(rail[1]))
    m.put(side_ & (np.abs(y - top(z) - 11) < 2) & (z >= 34), hx(rail[0]))
    m.put((np.abs(np.abs(x - mid) - 9) < 1.1) & (az >= 33) & (az <= 35) & (z < 0) & (y >= 2) & (y <= DK + 12), hx(rail[1]))  # 後面的梯子: 只看得到上面露出來的兩根
    for c in cx: m.put((np.hypot(x - c, y - 19) < 3) & (az < 32), hx('4b3a34'))
    load(m, lv, posts, mid, cx, d); m.pal = PAL[:-1]  # 最亮的那色是給高腳骨行獸的, 戰車的毯子不要那麼白
    z = m.z
    for s in (1, -1): m.put((np.abs((z + d * (1 - (x - L) / 18.)) * s - (21 - d - (19 - d) * (x - L) / 18.)) < 2.2) & (x >= L) & (x <= L + 18) & (y >= 20) & (y <= 23), hx(rail[0]))  # 拉桿
    m.put(box(L + 14, L + 30, 20, 24, -2, 2), wood(x, y, 9, rail, 8)); m.put(box(L + 26, L + 30, 18, 26, -4, 4), iron)
    for s in (1, -1) if lv else (1,):  # 車頭的油燈
        m.put((x >= L - 1) & (x <= L + 6) & (y >= DK + 13) & (y <= DK + 14) & (np.abs(az - 30) < 1.2) & ((z + d) * s > 0), hx(rail[2]))
        f = (np.abs(x - L - 6) <= 3) & (y >= DK + 3) & (y <= DK + 12) & (np.abs(az - 30) <= 3) & ((z + d) * s > 0)
        m.put(f, hx('494a50')); g = f & (np.abs(y - DK - 7.5) < 3.2) & ((np.abs(x - L - 6) < 2) | (np.abs(az - 30) < 2)); m.put(g, hx('ffd27a')); m.glow |= g
    old(m)
    return m

def load(m, lv, posts, mid, cx, d):
    """掛在車外面的行李: 欄杆上捲起來的毯子、車身上的繩圈和麻袋 (不佔甲板, 不擋樓梯)"""
    x, y, z = m.x, m.y, m.z + d * 2
    for q, (a, b) in enumerate(zip(posts, posts[1:])):
        c = (a + b) // 2 + 2
        if abs(c - mid) < 24: continue
        if q % 2 == 0:  # 毯子
            r = np.hypot(y - DECK - 11, z - 32); tie = np.abs(np.abs(x - c) - 6) < 1
            f = (np.abs(x - c) <= 10) & (r < 4.2)
            m.put(f, np.where(tie[..., None], hx('48352e'), np.where((np.mod(np.floor(y * .7 + z), 4) < 1)[..., None], hx('776449') if q % 4 else hx('7a4038'), hx('aaa28d') if q % 4 else hx('a45a4c'))))
        else:  # 繩圈
            r = np.hypot((x - c) / .8, y - DECK + 2); f = (r < 6.6) & (r > 3.2) & (z >= 32) & (z <= 34)
            m.put(f, np.where((np.mod(np.floor(r * 1.2 + x * .5), 3) < 1)[..., None], hx('87653f'), hx('c09d68')))

def old(m, y0=0):
    """風吹雨打: 下面濺到的泥巴、一塊一塊的青苔, 邊邊缺角"""
    x, y, z = m.x, m.y - y0, m.z; ink = ~m.glow & m.occ
    blot = blur(h(np.floor(x / 3), np.floor(y / 2), np.floor(z / 3)), 2)
    mud = ink & (y < 5 + 9 * h(np.floor(x / 3), 2.)) & (h(x, y, z) < 1.1 - y / 15)
    m.col[mud] = m.col[mud] * .35 + hx('5b4530') * .65
    moss = ink & (blot > .562) & (z > -28) & ((y < DECK - 1) | (np.abs(z) > 24)) & (y < DECK + 8)
    m.col[moss] = np.where((h(x, y, z) < .55)[moss][:, None], hx('5d5829'), hx('6f7230'))
    edge = m.occ & ~np.pad(m.occ, ((0, 0), (0, 1), (0, 0)))[:, 1:] & (y >= DECK + 4) & (h(np.floor(x / 3), z // 4, 9.) < .2)  # 上緣缺一小塊
    m.occ[edge & ink] = False

def wheel(f):
    m = Model(46, 42, 12, -23, 0); x, y, z = m.x, m.y, m.z; r = np.hypot(x, y - 19); a = np.arctan2(y - 19, x) + f * np.pi / 24  # 8 根輪輻, 6 格轉一根
    m.put((r <= 19.3) & (r >= 14.4) & (z >= 1) & (z <= 5), np.where(((np.abs(r - 16.8) < 1.1) & (np.abs(np.mod(a / (np.pi / 4) + .5, 1) - .5) < .1))[..., None], hx('8f8c80'), np.where((r > 17.7)[..., None], hx('494a50'), np.where((h(np.floor(a * 9), 1.) < .3)[..., None], hx('5b4530'), hx('75503a')))))
    m.put((r < 15) & (np.abs(np.sin(a * 4)) * r / 4 < 1.35) & (z >= 2) & (z <= 4), hx('87653f'))
    m.put((r < 5) & (z >= 1) & (z <= 7), hx('75503a')); m.put((r < 2.2) & (z >= 7) & (z <= 8), hx('8f8c80'))
    mud = m.occ & (y < 5 + 6 * h(x, 4.)); m.col[mud] = hx('5b4530')
    return m

def flat(out):  # 沒開 2.5D 時用的平面圖 (assets/beast/wagon_lv1～5.png): 同一個模型加上輪子, 所以兩種畫面大小一樣
    def pic(name): return Image.open(f'{HERE}/{name}.png').convert('RGBA'), json.load(open(f'{out}/{name}.json'))
    for lv in range(5):
        car, a = pic('wagon%d' % (lv + 1)); car = car.crop((0, 0, *a['size']))  # 第一格 (完好的)
        w, b = pic('wheel'); w = w.crop((0, 0, *b['size']))
        big = Image.new('RGBA', (car.width, car.height + 20)); big.alpha_composite(solid(car))
        for c in wheels(lv): big.alpha_composite(solid(w), (c + b['at'][0] - a['at'][0], 32 - NARROW[lv] * 2 + b['at'][1] - a['at'][1]))
        big = big.crop((0, 0, car.width, big.getbbox()[3])); big.save(f'{HERE}/../beast/wagon_lv{lv + 1}.png')
        print('平面圖 Lv%d' % (lv + 1), big.size, '左上角', a['at'])

def solid(im):
    a = np.array(im); a[..., 3] = np.where(a[..., 3] > 0, 255, 0); return Image.fromarray(a)

BEASTS = {'mammoth': 16, 'toad': 16, 'elk': 20, 'strider': 24, 'elk3d': 20, 'strider3d': 24, 'stag': 16}  # 最後 4 格是站著、蹲、趴、趴著吸氣, 前面都是走路 (步子越大格數越多, 每格前進一樣遠)
GEAR = {'gear_magnet': 2, 'gear_frost': 1, 'gear_herbs': 1, 'gear_lookout': 1, 'gear_spikes': 5, 'gear_iron': 5}  # 車廂件 (gear.py): 尖刺、鐵皮一級戰車一格; 磁鐵第 2 格 = 吸到東西時
FRAMES = {**BEASTS, **GEAR, 'wheel': 6, 'wheelx': 48, **{'wagon%d' % k: 4 for k in range(1, 6)}}
if __name__ == '__main__':
    out = sys.argv[1]; os.makedirs(out, exist_ok=True)
    names = sys.argv[2:] or [*FRAMES]
    todo = [(n, k) for n in names for k in range(FRAMES.get(n, 1))]
    with Pool(6) as pool: done = dict(zip(todo, pool.map(shot, todo, 1)))
    for n in names: save(n, [done[n, k] for k in range(FRAMES.get(n, 1))], out)
    json.dump([wheels(k) for k in range(5)], open(out + '/wheels.json', 'w'))
    flat(out)
