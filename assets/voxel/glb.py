# 把沙子軒做的 3D 模型 (.glb, #423 高腳骨行獸、#425 鹿) 換成小方塊, 變成拉車的巨獸 (make_voxel.py 會用)
# 原本的模型是固定姿勢、沒有骨架: 這裡照零件的名字分成身體、脖子和頭、四條腿, 走路和趴下是另外算的。鹿的頭、角、腿縮成像素看不清楚, 照原模型的樣子重做。平台、梯子、繩子換成每隻共用的 deck()
import json, os, re, struct
from functools import lru_cache
import numpy as np
from scipy.ndimage import binary_fill_holes
from make_voxel import HERE, PAL, hx, h as h_, deck
from beasts import Beast, SHROOM, knee, pick
h = lambda *a: h_(*(np.asarray(k, np.float64) for k in a))
SRC = {'elk3d': 'elk_3d/Elk.glb', 'strider3d': 'strider_3d_sharp/Strider.glb'}
PLATFORM = re.compile('Timber|Shaft|Rivet|Towline|Binding|Tow |Strap|Belly|Ladder|Knot')  # 原模型的平台和繩子不用
LEG = re.compile('Limb|Bark tendon|Hoof|Shoulder|Upper leg|Femur|Greave|Knee|Patella|Shin|Ankle|Pastern|Fetlock|Foot|Talon')
HEAD = re.compile('Mask|Jaw|Ear|Inner|Shadow|Amber|Pupil|Slit|Catch|Carved|Cheek|Grain|Nostril|Antler|Stem|Gills|Cap|Speck|Skull|Swept|Horn|Recessed|Lower orb')
EYE = re.compile('Shadow|Amber|Pupil|Carved|Recessed|Slit|Swept orb|Lower orb')
# 每種材質換成遊戲裡有的顏色: 暗、中、亮
INK = {k: [hx(c) for c in v.split()] for k, v in {
    'Ancient heartwood': '3a2c29 48352e 5b4530', 'Bark': '48352e 5b4530 6e523a', 'Ridge': '6e523a 87653f a87a4c', 'Joint': '2e2427 3a2c29 48352e',
    'Moss0': '3a2c29 494130 524e2f', 'Moss1': '494130 524e2f 5d5829', 'Moss2': '524e2f 5d5829 6f7230', 'Moss3': '5d5829 6f7230 7e793c', 'Moss4': '5d5829 7e793c 857e6a',
    'Cloven hoof': '2e2427 3a2c29 48352e', 'Fossil': '906f47 c09d68 c8b88e', 'Lichen stone': '73716b 8f8c80 aaa28d', 'Honeywood': '906f47 a87a4c c09d68',
    'Obsidian': '201f2c 201f2c 2e2427', 'Umber': '2e2427 3a2c29 48352e', 'Chestnut': '5b4530 75503a 7d5a3c', 'Walnut': '3a2c29 48352e 5b4530',
    'Hammered brass': '906f47 af8b46 c09d68', 'Verdigris': '494a50 5f6062 73716b', 'Olive hide': '494130 5d5829 776449', 'Porcelain bone': 'aaa28d c8b88e e0d0a4',
    **{f'Plank{k}': '6e523a 75503a 87653f' for k in range(4)}, 'Ivory tip': 'c8b88e e0d0a4 e0d0a4', 'Hemp': '906f47 a87a4c c09d68', 'Apricot cap': 'b4553a c86a48 d98458', 'Luminous gills': 'd9963a f0b04c f0c05c', 'Sun amber': 'f0a040 f0a040 f0b04c'}.items()}
GLOW = ('Sun amber', 'Apricot cap', 'Luminous gills')
FORM = {  # 大小、往下放多少、腿縮多短; 腿: 站著時腳在哪 (後、前); 脖子從哪裡開始彎; 趴下時低頭幾度
    'elk3d': dict(s=17.5, wide=17., drop=0., legs=1., duty=.65, bob=1, foot=(17, 91), lift=10, bend=(2.0, 3.3, 3.6), eye=(4.42, 4.04, .55), low=(6, 20, 18), nod=1.6, tie=(6, 48, 13), rung=36, side=25),
    'strider3d': dict(s=15.8, wide=17., drop=7., legs=.9, duty=.62, bob=2, foot=(18, 86), lift=14, bend=(1.7, 3.9, 3.6), eye=(4.46, 6.16, .46), low=(5, 24, 21), nod=2.2, tie=(17, 50, 10), rung=40, side=23)}
BONES = {  # 原模型的關節 (側面看, 大腿根、膝蓋、腳踝、腳): 近後、近前、遠後、遠前
    'elk3d': (((-2.05, 3.05), (-2.9, 1.35), (-3.85, .75), (-3.73, .27)), ((1.91, 3.05), (2.5, 1.35), (3.45, .75), (3.52, .22)), ((-2.02, 3.05), (-1.73, 1.34), (-1.67, .71), (-1.6, .27)), ((1.91, 3.05), (1.3, 1.35), (1.26, .71), (1.36, .22))),
    'strider3d': (((-1.7, 3.9), (-2.42, 2.22), (-3.1, .85), (-3.25, .28)), ((1.7, 3.9), (2.42, 2.22), (3.1, .85), (3.25, .28)), ((-1.59, 3.9), (-1.58, 2.22), (-1.45, .85), (-1.52, .28)), ((1.59, 3.9), (1.58, 2.22), (1.45, .85), (1.52, .28)))}

@lru_cache
def load(name):
    """每個零件: (名字, 材質, 三角形)"""
    path = f'{HERE}/../../art_drafts/{SRC[name]}'; b = open(path, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); data = b[28 + n:]
    def read(i):
        a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; assert 'byteStride' not in v
        t = {5126: '<f4', 5123: '<u2', 5125: '<u4'}[a['componentType']]; k = {'SCALAR': 1, 'VEC3': 3}[a['type']]
        return np.frombuffer(data, t, a['count'] * k, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, k)
    out = []
    for nd in j['nodes']:
        assert 'children' not in nd  # 零件都在最上層, 不用接著算位置
        if PLATFORM.match(nd['name']): continue
        x, y, z, w = nd.get('rotation', (0, 0, 0, 1)); q = np.array([x, y, z])
        for p in j['meshes'][nd['mesh']]['primitives']:
            v = read(p['attributes']['POSITION']) * nd.get('scale', (1, 1, 1)); v = v + 2 * np.cross(q, np.cross(q, v) + w * v) + nd.get('translation', (0, 0, 0))
            out.append((nd['name'], j['materials'][p['material']]['name'], v[read(p['indices']).ravel()].reshape(-1, 3, 3)))
    return sorted(out, key=lambda a: bool(re.match('Shadow|Recessed', a[0])) + 2 * bool(re.match('Amber', a[0])) + 3 * bool(re.match('Pupil|Slit|Speck|Catch', a[0])))  # 眼睛最後畫

def turn(p, c, deg):  # 側面看, 繞著 c 轉
    a = np.radians(deg); d = p[..., :2] - c; q = p.copy()
    q[..., 0] = c[0] + d[..., 0] * np.cos(a) - d[..., 1] * np.sin(a); q[..., 1] = c[1] + d[..., 0] * np.sin(a) + d[..., 1] * np.cos(a); return q

def skin(p, S, T):
    """腿: 每個點跟著最近的那一截骨頭走, 關節附近兩截混在一起。S: 原本的關節, T: 現在的關節"""
    best = np.full(p.shape[:-1], 1e9); u = np.zeros(p.shape[:-1]); moved = []
    for i, (a, b, c, d) in enumerate(zip(S, S[1:], T, T[1:])):
        e = b - a; L = np.hypot(*e); e = e / L; f = d - c; M = np.hypot(*f); f = f / M; r = p[..., :2] - a
        al = r @ e; ac = r[..., 0] * -e[1] + r[..., 1] * e[0]; t = np.clip(al / L, 0, 1); q = p.copy()
        k = np.clip(al, 0, L) * (M / L - 1) + al; q[..., :2] = c + k[..., None] * f + ac[..., None] * np.array([-f[1], f[0]]); moved.append(q)
        dist = np.hypot(al - t * L, ac); m = dist < best - 1e-6; best = np.where(m, dist, best); u = np.where(m, i + t, u)
    out = moved[0]
    for i, q in enumerate(moved[1:]): w = np.clip((u - i - .85) / .3, 0, 1)[..., None]; out = out * (1 - w) + q * w
    return out

def fill(m, tri, ink, glow, tones):
    """三角形塗成方塊: 每一面照朝向挑暗、中、亮, 一面一個顏色才看得出稜角"""
    e = np.linalg.norm(tri - np.roll(tri, 1, 1), axis=-1).max(1); n = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0]); L = np.linalg.norm(n, axis=1); ok = L > 1e-9; tri, e, n = tri[ok], e[ok], n[ok] / L[ok, None]; n = np.where((n[:, 1:].sum(1) < 0)[:, None], -n, n)  # 看得到的面一定朝著鏡頭 (原模型有些薄片是反的)
    tone = np.clip(np.floor((n @ [-.15, .7, .62]) * 1.5 + 1.2), 0, 2).astype(int)
    if tones: g = h(np.arange(len(tone)), len(tone)); tone = np.clip(tone + (g > .92) - (g < .08), 0, 2)  # 幾面深一點淺一點; 照面編號算, 走路時花紋才不會閃
    for k in np.unique(np.ceil(e / .6)).astype(int):
        s = np.ceil(e / .6) == k; a, b = np.meshgrid(np.arange(k + 1), np.arange(k + 1)); a, b = a[a + b <= k] / k, b[a + b <= k] / k
        p = tri[s][:, None, 0] * (1 - a - b)[None, :, None] + tri[s][:, None, 1] * a[None, :, None] + tri[s][:, None, 2] * b[None, :, None]
        i = np.floor(p + .5).astype(int) - [m.x0, 0, m.z0]; t = np.repeat(tone[s], len(a)); nn = np.repeat(n[s], len(a), 0); i = i.reshape(-1, 3)
        q = np.all((i >= 0) & (i < m.occ.shape), 1); i, t, nn = i[q], t[q], nn[q]
        i = tuple(i.T); m.occ[i] = True; m.col[i] = ink[t]; m.glow[i] = glow; m.nor[i] = nn

def bark(X, Y, Z, t):  # 花紋照腿的位置算, 走路時不會閃
    v = h(np.floor(t * 9), np.floor(Z / 2), 3.) + .35 * np.sin(Z * 1.5); c = np.zeros(X.shape + (3,)); c[:] = hx('5b4530'); c[v < .22] = hx('48352e'); c[v > .95] = hx('6e523a'); return c
def deer_leg(m, hip, foot, z, up, back):
    """鹿的腿: 大腿粗、小腿細, 後腿的飛節往後凸, 腳尖是分兩瓣的蹄 (原模型的腿像穿靴子, 縮成像素看不出是鹿)"""
    far = z < 0; col = (lambda *a: bark(*a) * .72) if far else bark; ink = lambda c: hx(c) * (.75 if far else 1)
    f = np.array([foot[0], foot[1], z]); a = np.array([hip[0], hip[1], z * .5]); ankle = f + [-3 - up * .35, 8, 0]
    if back:
        hock = f + [-7 - up * .2, 25 - up * .2, 0]; k = knee(a, hock, 21, 20, 1); k[2] = z * .85
        m.tube(a, k, 14, 10.5, col, True); m.tube(k, hock, 10, 6., col, True); m.tube(hock + [-2.5, 2.5, 0], hock + [0, -2, 0], 4.6, 6.2, col, True); m.tube(hock, ankle, 5.6, 5., col, True); top, low = k, hock
    else:
        k = knee(a, ankle, 25, 20, 1); k[2] = z * .95
        m.tube(a, k, 13, 6.8, col, True); m.tube(k + [.8, 2, 0], k + [.8, -2, 0], 7., 6.4, col, True); m.tube(k, ankle, 5.8, 5., col, True); top, low = a, k
    m.tube(ankle + [-.8, .8, 0], ankle, 5.8, 5.8, col, True); m.tube(ankle, f + [1, 1.5, 0], 5., 6., col, True)
    side = np.array([0, 0, 1.])
    def on(p, q, t, w, r): d = (q - p) / np.linalg.norm(q - p); return p + (q - p) * t + np.array([-d[1], d[0], 0]) * w * r + side * r * np.sqrt(max(1 - w * w, .1))  # 管子表面上的一點
    for p, q, r0, r1 in ((top, low, 10 if back else 10.5, 6), (low, ankle, 5.6, 5.)):  # 纏在腿上的樹根, 亮暗各一條才看得出凸起來
        for w0, w1, c in ((-.75, .25, '87653f'), (.05, -.6, '6e523a'), (.8, .5, '75503a')):
            pts = [on(p, q, t, w0 + (w1 - w0) * t, r0 + (r1 - r0) * t) for t in (.12, .4, .7, 1.)]
            for u, v in zip(pts, pts[1:]): m.tube(u - side * .7 + [.8, -.6, 0], v - side * .7 + [.8, -.6, 0], 1.3, 1.2, ink('3a2c29'), True); m.tube(u, v, 1.15, .95, ink(c), True)
    for q, t in ((low, .0), (low, .35)):  # 關節上的青苔
        c = q + (ankle - q) * t; m.tube(c + [-3, 3.5, 3.4], c + [3, 1.5, 4], 2.4, 1.6, ink('6f7230'), True); m.tube(c + [-2, .8, 4], c + [1.5, -.6, 4.2], 1.6, 1., ink('5d5829'), True)
    for a_ in range(5):  # 蹄上面垂下來的毛
        e = (a_ - 1.6) * 1.9; m.tube(ankle + [e * .8, 0, 4.2 - abs(e) * .35], f + [e * 1.3, 1.8 - a_ % 2, 5.6 - abs(e) * .3], 1.7, .8, ink('a87a4c' if a_ % 2 else '87653f'), True)
    for sg in (-1, 1): m.tube(f + [.5, -.3, sg * 3.1], f + [7, -2.2, sg * 3.5], 4.4, 2.5, ink('3a2c29' if sg < 0 else '494130'), True); m.tube(f + [4, .4, sg * 3.6], f + [7.6, -1.6, sg * 3.6], 1.6, 1., ink('5b4530' if sg < 0 else '857e6a'), True)  # 分兩瓣的蹄, 前緣磨亮

def deer_head(m, joint, deg):
    """鹿的頭和角: 原模型的頭縮成像素會變成一團, 照它的樣子 (木頭面具、樹枝角、發光的蘑菇) 重做一個看得清楚的"""
    P = lambda *a: turn(np.array(a, float), joint, deg)
    def face(X, Y, Z, t): v = Z + 2.2 * np.sin(t * 7); return pick(-np.abs(v - 1), (-6.4, -3.2), ('906f47', 'a87a4c', 'c09d68'))
    m.tube(P(126, 77, 0), P(135, 79, 0), 9.5, 8.6, hx('5b4530'))
    m.tube(P(135, 71.5, 0), P(156, 61, 0), 5.6, 3., hx('6e523a')); m.tube(P(134, 80, 0), P(141, 77, 0), 8.8, 7.4, face); m.tube(P(141, 77, 0), P(161, 65, 0), 7.4, 4., face)
    m.tube(P(161, 64.5, 0), P(162.5, 63, 0), 3.8, 3.2, hx('3a2c29'))
    for sg in (-1, 1):  # 耳朵: 像葉子, 往兩邊張開
        a, b, c = P(128, 83, sg * 7), P(120, 85, sg * 14), P(112, 84, sg * 20); m.tube(a, b, 2.2, 4., hx('6e523a')); m.tube(b, c, 4., .8, hx('6e523a')); m.tube(b + [1, 1, sg], b * .4 + c * .6 + [0, 1.2, 1], 2.4, .8, hx('c09d68'))
    for sg in (-1, 1): m.tube(P(134, 86, sg * 6.4), P(151, 73.5, sg * 6), 2., 1.2, hx('48352e')); m.tube(P(135, 87.4, sg * 6), P(149, 76.6, sg * 5.6), 1.2, .8, hx('87653f'))  # 壓低的眉骨
    q = turn(np.stack([m.x, m.y], -1).astype(float), joint, -deg); u, v = q[..., 0] - 144, q[..., 1] - 74.2 + .62 * (q[..., 0] - 144) - .5 * (m.z - 5); side = m.occ & (m.z > 3) & (q[..., 0] > 130)
    m.put(side & (np.abs(u) < 5.5) & (v < 2.6) & (v > -2.4 + .25 * np.abs(u)), hx('3a2c29')); m.put(side & (np.abs(u) < 4) & (np.abs(v) < 1.6), hx('201f2c'))  # 深陷的眼窩
    if not m.asleep: m.shine(side & (np.abs(u - .6) < 2.1) & (np.abs(v + .3) < .75), hx('d9963a'))  # 只剩一條細縫的光, 沒有眼珠
    for x, y, l in ((139, 71, 6), (145, 67.5, 5), (150, 65, 4)): m.tube(P(x, y, 6.2), P(x + l, y - l * .75, 5.2), .8, .6, hx('5b4530'))  # 臉頰的木紋裂痕
    for x in (137, 142, 147): m.tube(P(x, 71 - (x - 137) * .55, 2.5), P(x - 3, 63 - (x - 137) * .5, 3), 1.9, .7, hx('5d5829' if x == 142 else '6f7230'))  # 下巴垂下來的青苔
    m.tube(P(144, 65.5, 5.2), P(157, 60.5, 3.2), .8, .7, hx('3a2c29')); m.blob(P(160.5, 66.5, 3.4), 1.1, hx('2e2427'))
    horn = lambda X, Y, Z, t: pick(h(np.floor(t * 7), np.floor(Z)) + .5 * t, (.35, 1.1), ('5b4530', '6e523a', '906f47'))
    for sg in (-1, 1):  # 主幹往後彎, 叉都往上長、中間留空; 遠的那枝往前錯開, 才不會疊成一團
        Q = lambda x, y, z: P(x + (24 * np.clip((y - 87) / 12, 0, 1) if sg < 0 else 0), y, sg * z)
        def branch(r0, r1, *pts):
            n = len(pts) - 1; pts = [Q(*a) for a in pts]
            for k in range(n): m.tube(pts[k], pts[k + 1], r0 + (r1 - r0) * k / n, r0 + (r1 - r0) * (k + 1) / n, horn)
        branch(3.3, .9, (131, 86, 4), (122, 92, 8), (111, 96, 10), (100, 103, 11), (94, 113, 11))
        branch(2., .7, (123, 92, 8), (124, 103, 9), (120, 114, 9)); branch(1.9, .7, (111, 96, 10), (111, 107, 11), (106, 118, 11)); branch(1.6, .7, (103, 101, 11), (94, 101, 12), (87, 105, 12))
        if sg > 0: branch(2., .7, (131, 87, 5), (139, 92, 8), (145, 101, 8))
        for x, y, z, w in ((116, 96, 11, 5), (138, 92.5, 8, 4), (101, 104, 12, 4)) if sg > 0 else ((116, 95.5, 10, 4.6), (101, 104, 11, 4)):  # 蘑菇: 傘扁扁的, 夜裡自己亮
            a = np.round(Q(x, y, z)); m.tube(a, a + [0, w * 1.1, 0], w * .3, w * .25, hx('c8b88e')); a = a + [0, w * .9, 0]
            d = np.sqrt(((m.x - a[0]) / w) ** 2 + ((m.y - a[1]) / (w * .75)) ** 2 + ((m.z - a[2]) / (w * .55)) ** 2); c = (d < 1) & (m.y >= a[1])
            m.shine(c, hx('d98458')); m.shine(c & (m.y < a[1] + 1.1), hx('b4553a')); m.shine(c & (np.abs(np.abs(m.x - a[0] + .3 * (m.y - a[1])) - w * .45) < .7) & (m.y > a[1] + 1.5) & (m.y < a[1] + w * .55), hx('f0dcb0'))

def lantern(m, a, swing=0.):
    """掛在身上的舊鐵燈籠: 鐵架, 裡面亮著, 夜裡自己發光"""
    a = np.round(np.array(a, float)); b = a + [round(swing), -7, 0]; m.tube(a, b, .8, .8, hx('48352e'))
    x, y, z = m.x - b[0], m.y - b[1], m.z - b[2]; box = lambda w, lo, hi: (np.abs(x) <= w) & (np.abs(z) <= w) & (y <= lo) & (y > hi)
    m.put(box(2, 1, -1), hx('5f6062')); m.put(box(4, -1, -3), hx('494a50')); m.put(box(3, -3, -11), hx('f0b04c')); g = box(3, -3, -11); m.shine(g, hx('f0b04c')); m.shine(g & (np.abs(y + 7.5) < 2.2) & (np.abs(x) < 2), hx('ffe2a0'))
    m.put(g & ((np.abs(x) > 2.5) & (np.abs(z) > 2.5) | (np.abs(y + 7) < .6) & (np.abs(x) > 1.5)), hx('494a50')); m.put(box(4, -11, -13), hx('494a50'))

def make(name, pose):
    F = FORM[name]; m = Beast(name, pose, F['duty'], F['bob']); m.nor = np.zeros(m.occ.shape + (3,), np.float32); m.pal = np.concatenate([SHROOM, PAL]); s = F['s']
    put = lambda p: np.stack([49 + (p[..., 0] + .23) * s, p[..., 1] * s - F['drop'], p[..., 2] * F['wide']], -1)
    legs = []
    for i, (S, late) in enumerate(zip(BONES[name], (0., .25, .5, .75))):
        S = np.array(S); S = np.stack([49 + (S[:, 0] + .23) * s, S[:, 1] * s], 1); fx, up = m.step(late, F['lift']); back = i % 2 == 0
        T = np.zeros((4, 2)); T[0] = S[0] - [0, F['drop'] + m.down]; T[3] = F['foot'][i % 2] + (0 if i < 2 else 3) + fx, S[3][1] + up
        T[2] = T[3] + [-1.5 - up * .55, (S[2] - S[3])[1]]; l1, l2 = (np.hypot(*(S[k + 1] - S[k])) * F['legs'] for k in (0, 1))
        T[1] = knee((*T[0], 0), (*T[2], 0), l1, max(l2, l1 * .62), 1 if back else -1)[:2]; legs.append((S, T))
    low = 0 if m.walk else (0, *F['low'])[m.k]; nod = F['nod'] * np.sin(m.ph * 2 + .8) if m.walk else 0; a, b, y = F['bend']; joint = put(np.array([a, y, 0.]))[:2]
    if name == 'elk3d':
        for i, (S, T) in enumerate(legs): deer_leg(m, T[0] + [0, 4], T[3], 18 if i < 2 else -18, T[3][1] - S[3][1], i % 2 == 0)
    for part, mat, tri in load(name):
        if m.asleep and re.match('Amber|Sun|Pupil|Slit|Catch', part): continue  # 睡著: 眼睛閉起來
        c = tri.reshape(-1, 3).mean(0)
        if LEG.match(part):
            if name == 'elk3d': continue
            S, T = legs[(0 if c[2] > 0 else 2) + (c[0] > 0)]; p = put(tri); p[..., 1] += F['drop']; p = skin(p, S, T)
        elif name == 'elk3d' and HEAD.match(part): continue
        else:
            tri = tri.copy()
            if EYE.match(part): e = np.array(F['eye']) * [1, 1, np.sign(c[2])]; tri = e + (tri - e) * [1.45, 1.6, 1.15]  # 眼睛放大一點, 縮成像素才看得到眼神
            tri[..., 0] = np.where(tri[..., 0] < -2.5, -2.5 + (tri[..., 0] + 2.5) * .6, tri[..., 0])  # 屁股不要頂到車
            p = put(tri); w = np.ones(p.shape[:-1]) if HEAD.match(part) else np.clip((tri[..., 0] - a) / (b - a), 0, 1) if c[0] > a - .4 else np.zeros(p.shape[:-1])
            if name == 'elk3d': p[..., 0] += 10 * w  # 脖子長一點, 角才不會壓在平台上
            q = turn(p, joint, nod - low); p += (q - p) * w[..., None]; p[..., 1] -= m.down
        fill(m, p, np.array(INK[mat]), mat in GLOW, mat not in GLOW)
    if name == 'elk3d': deer_head(m, joint, nod - low)
    m.occ |= binary_fill_holes(m.occ)
    deck(m, m.down, F['tie'], F['rung'], F['side'])
    if name == 'elk3d':  # 平台前後各掛一盞, 走路時輕輕晃
        for x, late in ((79, 0), (36, 1.4)): lantern(m, (x, 66, 27), 1.3 * np.sin(m.ph * 2 + late) if m.walk else 0)
    return m
def elk3d(pose): return make('elk3d', pose)
def strider3d(pose): return make('strider3d', pose)
