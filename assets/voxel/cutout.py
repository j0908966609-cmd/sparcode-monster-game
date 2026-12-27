# 骨面巨鹿 (make_voxel.py 會用): 把凱昀的 Gemini 設計圖 (art_drafts/gemini_beast_2026-12-27/stag_design.jpg) 照部位切下來, 每一塊撐成有厚度的立體, 顏色直接用圖上的。
# 六隻腳: 圖上看得到五隻, 遠側的前腳被擋住, 用遠側中間那隻的樣子補。腿照關節彎, 走路和趴下時圖跟著關節走
from functools import lru_cache
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter
from make_voxel import HERE, PAL, hx, deck_steps
from beasts import Beast, knee
from glb import skin
K = .112  # 圖 (縮成 2000 寬) 一個像素是幾個方塊
B = lambda x, y: ((x - 850) * K + 54, (1095 - y) * K)  # 圖上的位置 → 方塊
BODY = [(455, 590), (470, 530), (510, 492), (600, 470), (1165, 440), (1170, 350), (1235, 362), (1285, 352), (1292, 332), (1345, 318), (1350, 285), (1402, 268), (1405, 240), (1465, 226), (1478, 214), (1500, 232), (1510, 208), (1560, 198), (1590, 212), (1650, 226), (1743, 238),
    (1715, 290), (1700, 320), (1697, 368), (1690, 397), (1640, 398), (1545, 402), (1522, 440), (1512, 482), (1482, 545), (1450, 600), (1420, 650), (1400, 700), (1345, 745), (1290, 772), (1180, 790), (1110, 790), (1000, 775), (960, 750), (850, 760), (780, 730), (690, 712), (640, 745), (520, 765), (490, 720), (480, 660)]
CHIN = [(1598, 385), (1640, 402), (1682, 400), (1672, 476), (1640, 446), (1615, 420)]
TAIL = [(490, 500), (455, 560), (408, 657), (470, 640), (500, 600)]
NEAR_HORN = [(1276, 70), (1284, 70), (1305, 110), (1350, 148), (1362, 148), (1356, 112), (1364, 112), (1385, 150), (1410, 164), (1452, 162), (1460, 145), (1450, 116), (1458, 116), (1478, 140), (1490, 175), (1530, 210), (1545, 240), (1500, 245), (1485, 210), (1440, 188), (1390, 180), (1370, 200), (1325, 197), (1325, 190), (1358, 186), (1350, 165), (1310, 135), (1285, 100)]
FAR_HORN = [(1398, 74), (1406, 74), (1430, 120), (1475, 150), (1468, 110), (1477, 108), (1500, 150), (1530, 158), (1538, 142), (1528, 120), (1540, 120), (1553, 145), (1556, 175), (1585, 212), (1530, 215), (1500, 180), (1440, 155), (1412, 118)]
LEGS = {  # 外形, 關節 (大腿根、膝蓋、腳踝、腳)
    'hind': ([(480, 560), (640, 560), (690, 690), (650, 742), (648, 790), (590, 832), (520, 862), (480, 902), (470, 960), (482, 1010), (492, 1050), (512, 1078), (475, 1096), (400, 1092), (378, 1062), (355, 1050), (375, 960), (390, 900), (384, 850), (400, 820), (470, 780), (480, 700)], [(560, 640), (600, 775), (430, 865), (440, 1060)]),
    'mid': ([(815, 580), (960, 620), (985, 720), (995, 770), (970, 822), (930, 860), (915, 900), (925, 960), (952, 1000), (972, 1030), (1003, 1082), (980, 1096), (890, 1092), (840, 1050), (838, 1000), (850, 950), (818, 890), (820, 868), (862, 830), (850, 780), (815, 720)], [(890, 650), (950, 775), (865, 880), (905, 1060)]),
    'fore': ([(1130, 560), (1290, 580), (1320, 690), (1285, 760), (1312, 830), (1337, 890), (1345, 920), (1370, 950), (1402, 990), (1432, 1010), (1473, 1082), (1450, 1096), (1380, 1092), (1310, 1045), (1308, 1000), (1270, 950), (1255, 900), (1200, 882), (1150, 800), (1130, 740)], [(1210, 660), (1240, 800), (1310, 940), (1385, 1060)]),
    'far_hind': ([(670, 690), (790, 690), (780, 800), (722, 850), (702, 880), (716, 940), (750, 980), (790, 1030), (802, 1046), (770, 1057), (690, 1052), (648, 1020), (655, 980), (640, 920), (603, 870), (610, 845), (650, 810), (655, 740)], [(725, 700), (735, 770), (650, 870), (715, 1025)]),
    'far_mid': ([(1020, 740), (1130, 740), (1125, 830), (1102, 870), (1096, 900), (1080, 960), (1096, 990), (1132, 1030), (1125, 1046), (1080, 1057), (1010, 1052), (998, 1010), (978, 970), (1005, 930), (1015, 870), (1008, 830), (1030, 800)], [(1080, 720), (1070, 830), (1045, 930), (1055, 1025)])}
# 六隻腳: 哪一塊圖, 往前挪幾個方塊, 走路時腳的中心再往前幾個, 左右在哪, 走到一輪的哪裡
FEET = [('far_hind', 2, 0, -2, .5), ('far_mid', 0, 0, -2, .17), ('far_mid', 21, 0, -2, .83), ('hind', 0, 3, 13, 0.), ('mid', 0, 0, 13, .67), ('fore', 0, -5, 13, .33)]

STRAP = [(90, 80), (99, 68), (108, 55), (116, 50)]  # 胸前的皮帶 (設計圖上有), 燈籠掛在上面
LANTERNS = [(107, 56, 20, 0., 1.), (117, 43, -12, 1.4, .72)]  # 左右各一盞: 靠鏡頭這側、另一側 (被胸口擋住一部分, 暗一點, 才看得出在後面)。鉤子在哪, 擺動差多少, 多亮; view/actor.gd 的 LANTERNS 是火的位置

@lru_cache
def art():
    im = Image.open(f'{HERE}/../../art_drafts/gemini_beast_2026-12-27/stag_design.jpg').convert('RGB').resize((2000, 1125), Image.LANCZOS); a = np.asarray(im).astype(np.float32)
    hide = Image.new('L', im.size); d = ImageDraw.Draw(hide)  # 圖上的梯子、繩子: 塗掉, 用旁邊的毛補
    for x0, y0, x1, y1 in ((780, 430, 812, 885), (884, 430, 920, 885)): d.rectangle((x0, y0, x1, y1), fill=255)
    for y in (487, 545, 601, 658, 716, 773, 830): d.rectangle((800, y - 13, 900, y + 13), fill=255)
    d.line([(400, 562), (560, 535), (700, 485)], fill=255, width=36); d.line([(400, 505), (560, 470)], fill=255, width=30)
    near = edt(np.asarray(hide) > 0, return_distances=False, return_indices=True); a = a[tuple(near)]
    return a

@lru_cache
def part(name):
    """一塊圖: 顏色、離邊多遠 (方塊), 都是一格一個方塊; 第 [x, y] 格 = 方塊 (x - 20, y)"""
    a = art(); shape = {'body': [BODY, CHIN, TAIL], 'near_horn': [NEAR_HORN], 'far_horn': [FAR_HORN]}.get(name) or [LEGS[name][0]]
    im = Image.new('L', (2000, 1125)); d = ImageDraw.Draw(im)
    for p in shape: d.polygon(p, fill=255)
    m = np.asarray(im) / 255.; W, H = 202, 122; box = (850 - 74 / K, 1095 - H / K, 850 - 74 / K + W / K, 1095)
    cut = lambda q: np.asarray(Image.fromarray(q.astype(np.float32)).resize((W, H), Image.BOX, box=box))[::-1].T
    on = cut(m); col = np.stack([cut(a[..., c] * (m + 1e-3)) for c in range(3)], -1) / (on + 1e-3)[..., None] / 255
    col += .45 * (col - gaussian_filter(col, (1.3, 1.3, 0)))  # 縮小後變糊: 把毛和骨板的邊加銳利
    on = on > (.3 if 'horn' in name else .5); return np.clip(col, 0, 1) ** .8, edt(on)

def put(m, name, x, y, z0, thick, edge, dim=1., keep=True):
    """把一塊圖撐開: 中間厚 thick, 靠邊 edge 個方塊內慢慢變薄。x, y: 每一格要看圖上的哪裡"""
    col, far = part(name); i, j = np.floor(x + 20).astype(int), np.floor(y).astype(int); ok = (i >= 0) & (i < far.shape[0]) & (j >= 0) & (j < far.shape[1]); i, j = np.clip(i, 0, far.shape[0] - 1), np.clip(j, 0, far.shape[1] - 1)
    d = np.where(ok & keep, far[i, j], 0); w = thick * np.sqrt(1 - (1 - np.clip(d / edge, 0, 1)) ** 2)
    w = np.maximum(w, .8)[..., None]; on = (d > 0)[..., None] & (np.abs(m.z - z0) <= w); a, b, c = np.nonzero(on)
    deep = w[a, b, 0] - (m.z[a, b, c] - z0); u, v = i[a, b], j[a, b]; e = np.clip(v - np.round(deep * .8).astype(int), 0, None); e = np.where(far[u, e] > 1, e, v)  # 朝上的面: 圖接著往回摺, 不然會拉成一條一條
    m.occ[on] = True; m.col[a, b, c] = np.clip(col[u, e] * dim, 0, 1); m.glow[on] = False

def stag(pose):
    m = Beast('stag', pose, .65, 1); m.pal = np.concatenate([[hx('2a2423')], PAL[1:], [hx(c) for c in ('40362f', '564a41', '6b5d50', '857566', 'b8aa8c', 'd3c5a4')]])
    X, G = m.x[:, :, 0] + .5, m.ground[:, :, 0] + .5; nod = 1.8 * np.sin(m.ph * 2 + .8) if m.walk else {1: -4, 2: -15, 3: -13.5}.get(m.k, 0)
    def leg(name, dx, home, z, late):
        fx, up = m.step(late, 9); S = np.array([B(*p) for p in LEGS[name][1]]) + [dx, 0]; T = S.copy(); T[0, 1] -= m.down
        if m.walk: T[3] += [home + fx, up]; T[2] = T[3] + (S[2] - S[3]) + [-(home + fx) * .25 - up * .5, 0]
        l1, l2 = np.hypot(*(S[1] - S[0])), np.hypot(*(S[2] - S[1])); f = min(1, np.hypot(*(T[2] - T[0])) * 1.12 / (l1 + l2)); l1, l2 = l1 * f, l2 * f  # 趴下時腿收短一點, 膝蓋才不會頂到脖子
        T[1] = knee((*T[0], 0), (*T[2], 0), l1, l2, 1)[:2]  # 膝蓋都往前彎
        q = skin(np.stack([X, G], -1), T, S); put(m, name, q[..., 0] - dx, q[..., 1], z, 4, 2.6, 1.12 if z < 0 else 1.05, G + m.down < 46 if z < 0 else True)
    for f in FEET[:3]: leg(*f)
    y = G + m.down; w = np.clip((X - 92) / 22, 0, 1); y = y - nod * w * w * (3 - 2 * w)
    neck = np.clip((X - 88) / 20, 0, 1); put(m, 'body', X, y, 0, 17 - 7 * neck - 6.2 * np.clip((X - 122) / 14, 0, 1), 9 + 3 * neck)
    P = np.array(STRAP, float); d = np.full(X.shape, 99.); along = np.zeros(X.shape); L = 0.
    for p, q in zip(P, P[1:]):
        v = q - p; n = np.hypot(*v); t = np.clip(((X - p[0]) * v[0] + (y - p[1]) * v[1]) / n ** 2, 0, 1); e = np.hypot(X - p[0] - v[0] * t, y - p[1] - v[1] * t); along = np.where(e < d, L + t * n, along); d = np.minimum(d, e); L += n
    on = m.occ & (m.z > 0) & (d < 2.6)[..., None]; c = np.where((d > 1.7)[..., None], hx('3a2c29'), hx('6e523a')); c = np.where(((d < .8) & (np.mod(along, 7) < 1.6))[..., None], hx('aaa28d'), c); m.col[on] = np.broadcast_to(c[:, :, None], m.col.shape)[on]
    put(m, 'far_horn', X, y, -5, 1.4, 2, .85); put(m, 'near_horn', X, y, 5, 1.4, 2, 1.15)
    for f in FEET[3:]: leg(*f)
    ex, ey = B(1573, 298); eye = m.occ & (m.z > 0) & (np.abs(X - ex) < 2.6)[..., None] & (np.abs(y - ey) < 1.6)[..., None]
    if m.asleep: m.put(eye, hx('40362f')); m.put(eye & (np.abs(y - ey) < .6)[..., None], hx('201f2c'))
    else: m.shine(eye & ((X - ex) ** 2 / 4.4 + (y - ey) ** 2 / 1.9 < 1)[..., None], hx('d9763a')); m.shine(eye & ((np.abs(X - ex) < 1) & (np.abs(y - ey) < .8))[..., None], hx('ffe2a0'))
    hang = []
    for lx, ly, lz, late, dim in LANTERNS:
        swing = round(2 + 2 * np.sin(m.ph * 2 + late)) if m.walk else 2; hang.append((f'lantern_{swing}', (lx, round(ly + nod * .4) - m.down, lz), True, dim))
    deck_steps(m, m.down, (9, 58, 12)); m.over = [('platform_0', (0, -m.down, 0), False, 1.), *hang]; return m
