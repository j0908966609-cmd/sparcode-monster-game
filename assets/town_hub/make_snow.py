"""王城的冬天: 替底圖和每一棟建築算一張同樣大小的雪 (hub_snow_*.png), 冬天疊在原圖上面。
雪只在朝上的地方: 屋頂、牆頂、樹冠頂、地面、山頂; 牆、門窗、樹幹不碰。一片一片、邊緣乾淨, 只用下面幾個顏色。
小溪、水車的冰也在裡面。要 Pillow、numpy、scipy
用法: python make_snow.py
"""
import os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
SNOW = np.array([(146, 156, 178), (186, 194, 207), (216, 220, 224), (238, 237, 234)])  # 從陰影到最亮
ICE = [(108, 130, 156), (134, 157, 181), (196, 212, 225)]
BRIDGES = [[(445, 262), (448, 252), (470, 247), (500, 262), (494, 268), (478, 266), (476, 270), (458, 270)], [(420, 366), (428, 356), (484, 354), (484, 372), (420, 376)]]  # 橋在水上面
ROOFS = {  # 屋頂的斜面 (那張圖自己的像素)
    'shelter': [[(26, 25), (64, 25), (78, 48), (42, 49)], [(57, 6), (77, 7), (93, 25), (71, 26), (64, 24)], [(84, 14), (108, 14), (120, 33), (92, 34)]],
    'tavern': [[(37, 8), (88, 8), (111, 32), (60, 35)], [(66, 37), (105, 37), (108, 42), (66, 43)]],
    'smith': [[(69, 20), (127, 20), (97, 47), (39, 41)], [(20, 49), (69, 49), (59, 60), (14, 56)]],
    'lumberyard_lv2': [[(97, 2), (146, 3), (165, 20), (118, 21)]],
    'lumberyard_lv3': [[(97, 2), (146, 3), (165, 20), (118, 21)]],
    'quarry_lv3': [[(135, 19), (180, 21), (167, 37), (122, 32)]],
    'workshop_lv1': [[(42, 35), (88, 35), (104, 54), (63, 54)]],
    'workshop_lv2': [[(55, 44), (91, 43), (116, 61), (76, 64)], [(19, 61), (39, 61), (30, 72), (12, 70)]],
    'workshop_lv3': [[(38, 34), (93, 31), (117, 50), (67, 56)]],
    'workshop_lv4': [[(63, 6), (101, 10), (115, 25), (88, 25), (84, 17), (66, 28), (48, 24)], [(38, 41), (57, 38), (49, 54), (32, 50)], [(5, 66), (22, 66), (22, 72), (1, 72)]],
    'gate': [[(23, 18), (46, 37), (0, 37)]],
    'stall': [[(9, 2), (35, 0), (40, 7), (4, 11)]],
    'land': [
        [(318, 154), (342, 152), (350, 162), (330, 165)], [(350, 162), (371, 161), (363, 176), (341, 175)], [(391, 175), (412, 174), (421, 188), (395, 189)], [(386, 156), (404, 156), (408, 164), (382, 164)], [(417, 160), (430, 160), (437, 169), (422, 169)],
        [(318, 234), (335, 234), (339, 241), (314, 242)], [(349, 229), (384, 230), (390, 239), (356, 239)], [(272, 237), (298, 235), (301, 242), (268, 244)],
        [(526, 51), (517, 60), (537, 60)], [(474, 78), (463, 89), (484, 89)], [(564, 78), (553, 87), (576, 87)],
    ],
}
KEEP = {  # 從屋頂裡挖掉的: 煙囪、老虎窗的正面
    'shelter': [(47, 0, 57, 27), (70, 1, 79, 15), (17, 15, 29, 30)], 'tavern': [(51, 0, 63, 23), (78, 19, 89, 31)], 'smith': [(88, 0, 112, 36)], 'workshop_lv4': [(60, 14, 74, 25), (86, 0, 98, 13)],
    'land': [(340, 145, 347, 158), (351, 158, 356, 167), (391, 168, 396, 180), (402, 169, 407, 180), (423, 156, 427, 163), (396, 152, 400, 158)],
}
EDGES = {  # 不靠著空白的牆頂、屋脊: [(起點), (終點), 幾格厚]
    'smith': [((1, 70), (69, 83), 2), ((127, 18), (161, 44), 2), ((127, 18), (100, 46), 2)], 'tavern': [((1, 65), (28, 67), 2)],
    'workshop_lv4': [((84, 17), (55, 36), 2), ((84, 17), (106, 34), 2), ((30, 22), (47, 22), 2), ((105, 21), (122, 21), 2), ((48, 32), (62, 32), 2)],
    'workshop_lv2': [((55, 44), (36, 57), 2)], 'workshop_lv1': [((42, 35), (24, 53), 2)], 'workshop_lv3': [((38, 34), (4, 52), 2)],
    'lumberyard_lv2': [((97, 2), (70, 21), 2)], 'lumberyard_lv3': [((97, 2), (70, 21), 2), ((150, 27), (203, 13), 2)],
    'land': [((345, 203), (366, 210), 2), ((374, 210), (400, 205), 2), ((391, 175), (373, 188), 1), ((371, 161), (380, 173), 1), ((417, 160), (409, 170), 1), ((448, 253), (470, 249), 2), ((470, 248), (500, 261), 2), ((319, 256), (339, 256), 1),
        ((485, 93), (501, 93), 2), ((529, 93), (546, 93), 2), ((501, 100), (529, 99), 1), ((459, 105), (485, 101), 2), ((499, 84), (536, 83), 1), ((546, 100), (560, 103), 1)],
}
TREES = [  # 底圖上的樹叢
    [(0, 173), (18, 176), (30, 196), (60, 200), (100, 185), (118, 196), (140, 197), (145, 183), (168, 168), (195, 152), (234, 154), (270, 165), (280, 150), (318, 130), (332, 138), (334, 152), (318, 154), (300, 190), (226, 232), (215, 245), (150, 250), (105, 265), (72, 268), (60, 306), (40, 318), (0, 324)],
    [(0, 330), (15, 337), (27, 358), (40, 372), (60, 378), (68, 400), (0, 400)],
    [(350, 156), (356, 142), (378, 135), (395, 146), (402, 127), (420, 117), (443, 115), (444, 130), (420, 142), (402, 153), (385, 157), (371, 161)],
    [(440, 135), (442, 128), (454, 121), (470, 117), (482, 122), (486, 130), (498, 127), (498, 134)], [(526, 131), (540, 124), (548, 117), (562, 114), (574, 124), (560, 134), (535, 134)],
    [(568, 126), (590, 110), (604, 94), (615, 87), (625, 72), (640, 72), (640, 236), (625, 229), (612, 217), (604, 212), (607, 182), (600, 178), (590, 178), (585, 190), (560, 188), (550, 180), (544, 170), (548, 154), (558, 138)],
    [(468, 182), (478, 169), (490, 167), (504, 175), (504, 188), (490, 193), (474, 191)], [(584, 192), (597, 189), (604, 198), (598, 204), (586, 202)], [(329, 186), (340, 179), (351, 184), (350, 193), (342, 199), (330, 195)],
    [(364, 201), (372, 196), (398, 202), (396, 210), (372, 210)], [(431, 153), (441, 142), (454, 143), (456, 150), (440, 157)], [(598, 334), (620, 311), (640, 306), (640, 332), (612, 338)], [(300, 282), (318, 276), (330, 286), (341, 305), (335, 322), (348, 338), (322, 346), (300, 340)],
]
ROCKS = [[(505, 262), (540, 240), (560, 224), (590, 214), (612, 217), (640, 236), (640, 308), (600, 326), (580, 313), (530, 314), (505, 300), (511, 280)], [(500, 382), (520, 371), (560, 364), (640, 344), (640, 400), (540, 400)]]
BARE = [  # 只有上面列的地方有雪: 城堡、村屋的牆、水井、攤子
    [(440, 40), (596, 40), (596, 131), (440, 131)], [(312, 163), (320, 152), (349, 160), (349, 172), (340, 181), (314, 183)], [(341, 175), (371, 161), (381, 174), (380, 184), (345, 190)], [(372, 190), (391, 175), (396, 189), (421, 188), (421, 205), (376, 205)],
    [(382, 163), (408, 163), (406, 172), (385, 172)], [(408, 171), (417, 160), (422, 169), (437, 169), (435, 183), (413, 183)], [(313, 241), (341, 241), (341, 269), (316, 269)], [(350, 238), (390, 238), (389, 258), (352, 258)], [(263, 242), (302, 242), (302, 263), (263, 263)],
]
SIDES = {  # 左右延伸圖 (make_side.py) 上的樹、石頭、水: 換了圖要重描
    'side_l': ([[(0, 153), (18, 157), (35, 161), (60, 163), (72, 153), (85, 153), (100, 162), (125, 162), (145, 158), (160, 162), (176, 162), (176, 293), (160, 316), (140, 328), (118, 318), (60, 308), (0, 308)], [(159, 330), (144, 337), (132, 358), (119, 372), (99, 378), (91, 400), (159, 400)], [(20, 330), (35, 337), (47, 358), (60, 372), (80, 378), (88, 400), (20, 400)], [(19, 330), (4, 337), (0, 345), (0, 400), (19, 400)]],
        [[(50, 344), (62, 333), (92, 329), (128, 343), (126, 348), (54, 348)], [(18, 368), (24, 357), (46, 357), (54, 368)], [(60, 370), (68, 362), (112, 360), (125, 370), (112, 374)]], []),
    'side_r': ([[(0, 0), (176, 0), (176, 226), (150, 230), (138, 220), (112, 222), (92, 226), (80, 220), (60, 224), (30, 238), (0, 240)]],
        [[(0, 246), (30, 240), (60, 236), (96, 246), (176, 250), (176, 366), (120, 376), (60, 366), (0, 372)]], [[(70, 180), (72, 222), (96, 226), (120, 236), (176, 234), (176, 256), (90, 252), (62, 228), (40, 215), (40, 180)], [(60, 382), (176, 380), (176, 400), (60, 400)]]),
}
SPOTS = {'shelter_shut': 'shelter'}  # 形狀一樣的圖

def flat(value, on, levels, size=5):
    """一片一片的明暗: 先抹平再分階, 沒有單獨的點"""
    w = nd.gaussian_filter(on.astype(float), 1.3) + 1e-6
    v = nd.gaussian_filter(np.where(on, value, 0.0), 1.3) / w
    return nd.median_filter(np.digitize(v, levels), size=size)

def tidy(on, least=10):
    """去掉零星的點和小洞"""
    on = nd.binary_opening(on, np.ones((2, 2))) if least > 6 else on
    for want in (True, False):
        label, _ = nd.label(on == want)
        size = np.bincount(label.ravel())
        on = np.where((on == want) & (size[label] < least), not want, on)
    return on

def wave(shape, wide, seed):
    """平滑的起伏 (0～1)"""
    field = nd.gaussian_filter(np.random.default_rng(seed).random((shape[0] + 80, shape[1] + 80)), wide)[40:-40, 40:-40]
    return (field - field.min()) / (field.max() - field.min())

def snow(name, im):
    a = np.asarray(im.convert('RGBA')).astype(float)
    h, w = a.shape[:2]
    solid = a[..., 3] > 0
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    lum = 0.3 * r + 0.59 * g + 0.11 * b
    yy, xx = np.mgrid[0:h, 0:w]
    tone = np.full((h, w), -1)  # -1 沒有雪, 0～3 用哪個顏色
    key = SPOTS.get(name, name)
    land = name == 'land' or name in SIDES
    trees, rocks, wet = SIDES.get(name, (TREES, ROCKS, None))

    def poly(points):
        page = Image.new('1', (w, h))
        ImageDraw.Draw(page).polygon(points, fill=1)
        return np.asarray(page) & solid
    def polys(shapes):
        if not shapes:
            return np.zeros((h, w), bool)
        return np.any([poly(points) for points in shapes], 0)
    roof = np.zeros((h, w), bool)
    for points in ROOFS.get(key, []):
        roof |= poly(points)
    if land:
        canopy, rock = polys(trees) & ~roof, polys(rocks)
        dry = polys(BARE if wet is None else []) & ~canopy
        rock &= ~canopy
        far = solid & (yy < 200 - xx * 0.08) & (xx < (305 if name != 'side_r' else 0)) & ~canopy
        water = creek(im) if wet is None else polys(wet) & tidy(nd.uniform_filter(((b > r * 0.93) & (b > 50)).astype(float), 7) > 0.3, 60)
        ground = solid & ~canopy & ~far & ~roof & ~dry & ~(rock & (g < r * 0.98))
        road = tidy(nd.uniform_filter(((r > b * 1.32) & (r > g * 1.12) & (lum > 66)).astype(float), 5) > 0.5, 80) & ground
        # 草地: 全部蓋上, 大片的起伏分兩階; 路: 沿著車痕露出來
        deep = nd.gaussian_filter(lum, 3.5) + wave((h, w), 9, 2) * 40
        tone = np.where(ground & ~road, np.where(tidy(deep > np.median(deep[ground]) - 9, 90), 2, 1), tone)
        ruts = nd.gaussian_filter(lum, 1.2) - nd.gaussian_filter(lum, 7)
        bank = nd.distance_transform_edt(road)
        cover = tidy(road & (ruts * 0.05 + (wave((h, w), 7, 4) - 0.5) * 2.6 - bank * 0.05 + 0.20 > 0), 40)
        tone = np.where(cover, np.where(cover & ~np.roll(cover, -1, 0), 1, 2), tone)
        tone = np.where(tidy(ground & ~road & (lum < 34), 16), -1, tone)  # 籬笆、牆腳這些深色的小東西留著
        # 遠山: 稜線下面一段, 沿著山溝往下伸; 暗的那面露出石頭
        ridge = np.where(solid.any(0), solid.argmax(0), 0)
        depth = yy - nd.uniform_filter(ridge.astype(float), 5)[None, :]
        gully = wave((h * 2, w * 2), (1.2, 6), 9)[(yy - xx // 2) % h + 60, (xx + yy) % w + 60]
        light = nd.gaussian_filter(lum, 1.5) - nd.gaussian_filter(lum, 5)
        peak = np.clip(1.0 - (nd.gaussian_filter1d(ridge.astype(float), 3)[None, :] - 124) / 26.0, 0.25, 1.0)
        cap = tidy(far & (depth < peak * 15 + (gully - 0.5) * 34 + light * 0.5 - 1), 14)
        tone = np.where(cap, np.where(light + (gully - 0.5) * 10 > -0.6, 2, 1), tone)
        tone = np.where(cap, nd.median_filter(tone, 3), tone)
        tone[water] = -1
    else:
        green = (g > r * 0.90) & (g > b * 1.25)
        canopy = solid & (nd.uniform_filter(green.astype(float), 5) > 0.5) & ~roof
        rock = dry = np.zeros((h, w), bool)
    # 樹冠、石頭: 每一團朝上的那一面 (原圖本來就畫得比較亮)
    up = nd.gaussian_filter(lum, 1.1) - nd.gaussian_filter(np.roll(lum, -5, 0), 2.6)
    tops = tidy(canopy & (r < g * 1.28) & (up > 2) & (nd.gaussian_filter(lum, 1.0) > 46), 16)
    tone = np.where(canopy, np.where(tops, np.where(np.roll(tops, -1, 0), np.where(flat(lum, tops, [92], 3) > 0, 3, 2), 1), -1), tone)
    rock = rock & (tone < 0)
    ledge = tidy(rock & (up > 6), 6)
    tone = np.where(rock, np.where(ledge, np.where(np.roll(ledge, -1, 0), 2, 1), -1), tone)
    # 屋頂: 整面, 瓦片的起伏淡淡的; 屋簷那一列是陰影
    for x0, y0, x1, y1 in KEEP.get(key, []):
        roof[y0:y1, x0:x1] = False
    t = flat(lum, roof, [0, 38, 74])
    tone = np.where(roof, np.maximum(t, 2), tone)
    tone = np.where(roof & ~np.roll(roof, -1, 0), 1, tone)
    # 靠著空白的頂 (垛口、煙囪、木頭、石塊): 薄薄兩格
    if True:
        flat_top = solid & ~np.roll(solid, 1, 0)
        flat_top[0] = solid[0]
        run = nd.binary_opening(flat_top, np.ones((1, 2)))
        if land:
            run &= dry
        elif key.startswith('wall') or key == 'gate':
            run &= yy < h * 0.62
        tone = np.where(run, 3, tone)
        tone = np.where(np.roll(run, 1, 0) & solid & (tone < 0), 1, tone)
    for (x0, y0), (x1, y1), thick in EDGES.get(key, []):
        for x in range(min(x0, x1), max(x0, x1) + 1):
            y = round(y0 + (y1 - y0) * (x - x0) / (x1 - x0))
            for k in range(thick):
                if 0 <= x < w and 0 <= y + k < h and solid[y + k, x]:
                    tone[y + k, x] = 3 if k == 0 else 1
    out = np.zeros((h, w, 4), np.uint8)
    out[tone >= 0, :3] = SNOW[tone[tone >= 0]]
    out[tone >= 0, 3] = 255
    if land and water.any():
        frozen = ice(water)
        out[water] = frozen[water]
    if name == 'side_l':  # 遠山是底圖左右翻面接出去的, 雪也翻同一塊, 接縫才對得上
        out[:150, :160] = np.asarray(Image.open(HERE + 'hub_snow_land.png').convert('RGBA'))[:150, 159::-1]
        out[150:][far[150:]] = 0
    if name == 'lumberyard_lv3':  # 輪子下面畫死的水花和水槽裡的水
        splash = tidy(solid & (b > r * 1.02) & (lum > 90) & (xx > 130), 4)
        out[splash] = ice(splash)[splash]
    return Image.fromarray(out)

def ice(on, seed=5):
    """冰面: 岸邊一圈雪影, 中間深淺兩階, 幾條亮的裂紋"""
    h, w = on.shape
    out = np.zeros((h, w, 4), np.uint8)
    deep = nd.gaussian_filter(np.random.default_rng(seed).random((h, w)), (1.5, 4))
    out[on] = (*ICE[1], 255)
    out[on & (deep > np.median(deep[on])) & nd.binary_erosion(on)] = (*ICE[0], 255)
    rng = np.random.default_rng(seed)
    spots = np.argwhere(nd.binary_erosion(on, iterations=2))
    for _ in range(len(spots) // 70):  # 裂紋: 折一兩下的短線
        y, x = spots[rng.integers(len(spots))]
        way = rng.choice([-1, 1])
        for k in range(rng.integers(5, 10)):
            if 0 <= y < h and 0 <= x < w and on[y, x]:
                out[y, x] = (*ICE[2], 255)
            x += way
            y += rng.integers(0, 4) == 0
    out[on & ~np.roll(on, 1, 0)] = (*SNOW[0], 255)  # 上岸的影子
    return out

def creek(im):
    """底圖上有水的地方 (包括 hub_water 會流的那些格)"""
    a = np.asarray(im.convert('RGBA')).astype(float)
    x0, y0 = 420, 176
    flow = np.asarray(Image.open(HERE + 'hub_water.png').convert('RGBA'))[..., 3] > 0
    on = np.zeros(a.shape[:2], bool)
    for y in range(0, flow.shape[0], 224):
        for x in range(0, flow.shape[1], 208):
            on[y0:y0 + 224, x0:x0 + 208] |= flow[y:y + 224, x:x + 208]
    blue = (a[..., 2] > a[..., 0] * 1.02) & (a[..., 2] > 55) & nd.binary_dilation(on, iterations=5)
    return tidy(nd.binary_dilation(nd.binary_closing(on | blue, iterations=3), iterations=2), 20) & ~polys_of(BRIDGES, a.shape[:2])

def polys_of(shapes, size):
    page = Image.new('1', size[::-1])
    for points in shapes:
        ImageDraw.Draw(page).polygon(points, fill=1)
    return np.asarray(page)

def wheel():
    """停住的水車: 水變成冰, 輪子頂上有雪, 水槽下面掛冰柱"""
    size = (90, 60)
    water = np.asarray(Image.open(HERE + 'hub_wheel_water.png').convert('RGBA').crop((0, 0, *size)))[..., 3] > 0
    all_ = np.asarray(Image.open(HERE + 'hub_wheel.png').convert('RGBA').crop((0, 0, *size)))[..., 3] > 0
    out = ice(water)
    out[water] = (*ICE[2], 255)
    out[water & (np.mgrid[0:60, 0:90][1] % 3 == 0)] = (*ICE[1], 255)
    for x in range(6, 84):
        ys = np.where(water[:, x])[0]
        if len(ys):
            out[ys[0], x] = (*SNOW[3], 255)
            if x > 14 and x % 5 < 2:
                for k in range((x * 7 % 4) + 2 - x % 5):
                    y = (np.where(water[:22, x])[0].max() if water[:22, x].any() else 60) + 1 + k
                    if y < 60:
                        out[y, x] = (*ICE[2 if k < 2 else 1], 255)
    return Image.fromarray(out)

if __name__ == '__main__':
    names = ['land', 'side_l', 'side_r', 'gate', 'tavern', 'smith', 'shelter', 'shelter_shut', 'stall'] + ['wall_lv%d' % i for i in range(4)] + ['lumberyard_lv%d' % i for i in range(4)] + ['quarry_lv%d' % i for i in range(4)] + ['workshop_lv%d' % i for i in range(5)]
    for name in names:
        im = Image.open(HERE + 'hub_%s.png' % name)
        snow(name, im).save(HERE + 'hub_snow_%s.png' % name)
    wheel().save(HERE + 'hub_snow_wheel.png')
