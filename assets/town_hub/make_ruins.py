"""王城還沒修好的樣子 (hub_ruin_*.png): 從現在的建築圖和底圖改, 大小、輪廓、像素都一樣。
屋頂破洞露出屋樑、掉瓦的地方露出底板、門窗釘木板、牆裂開、牆腳長草; 窗戶不亮。每張再配一張自己的雪 (hub_snow_ruin_*.png)。
hub_weeds.png: 沒人整理的路邊雜草和碎石; hub_flowers.png、hub_bunting.png: 人多起來之後的花和掛旗。
要 Pillow、numpy、scipy。用法: python make_ruins.py (先跑 make_town.py)
"""
import os
import numpy as np
from PIL import Image
from scipy import ndimage as nd
import make_snow as ms

HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
BOARD, BEAM, DARK = (80, 60, 45), (88, 64, 46), (27, 23, 26)
GRASS = [(78, 74, 34), (112, 104, 44), (146, 132, 58)]
# 每一棟: glass 亮著的窗, hole 破洞, bare 掉瓦, plank 釘的木板 (x0, y0, x1, y1), crack 牆上的裂縫, weed 草 (x, 腳底 y, 高), rubble 碎石 (x, y)
WORK = {
    'tavern': {'glass': [(29, 24, 46, 37), (25, 44, 35, 55), (41, 43, 57, 57), (63, 49, 69, 57), (87, 47, 102, 56)], 'hole': [[(61, 25), (66, 23), (72, 25), (73, 31), (69, 33), (63, 31)], [(93, 13), (98, 14), (103, 21), (105, 26), (99, 27), (96, 22)]], 'bare': [[(76, 9), (86, 9), (88, 13), (78, 14)], [(84, 38), (97, 38), (99, 42), (83, 42)]],
        'plank': [(30, 28, 45, 26), (31, 33, 45, 34), (25, 47, 34, 50), (41, 47, 56, 45), (41, 52, 56, 54)], 'crack': [(37, 44), (59, 46)], 'weed': [(12, 77, 5), (30, 77, 4), (60, 73, 5), (88, 69, 4), (108, 64, 5)], 'rubble': [(70, 71), (98, 66)]},
    'smith': {'hole': [[(58, 28), (65, 25), (76, 27), (80, 32), (74, 38), (63, 37)], [(35, 51), (43, 49), (50, 51), (47, 58), (37, 56)]], 'bare': [[(78, 40), (92, 41), (90, 46), (76, 44)], [(44, 36), (54, 35), (52, 41), (42, 40)]],
        'plank': [(72, 61, 84, 59), (72, 65, 84, 67)], 'crack': [(71, 52), (96, 74)], 'weed': [(4, 80, 5), (22, 87, 5), (48, 96, 6), (66, 99, 4), (118, 86, 4), (150, 80, 5)], 'rubble': [(28, 90), (56, 98), (140, 86)], 'gap': [(20, 75, 33, 81)]},
    'shelter': {'glass': [(22, 50, 36, 64), (104, 36, 120, 49)], 'hole': [[(46, 33), (52, 31), (60, 33), (63, 40), (57, 43), (49, 41)], [(73, 15), (81, 14), (86, 20), (84, 24), (77, 23)], [(98, 18), (105, 17), (110, 25), (105, 28), (100, 25)]], 'bare': [[(64, 40), (74, 42), (75, 46), (66, 46)]],
        'plank': [(23, 53, 34, 55), (23, 58, 34, 56), (42, 61, 50, 59), (69, 34, 77, 32), (105, 39, 119, 42), (106, 45, 118, 43)], 'crack': [(64, 54), (88, 40)], 'weed': [(30, 63, 4), (46, 74, 5), (68, 72, 5), (96, 55, 4), (112, 54, 5)], 'rubble': [(82, 59)]},
}
LAND = [  # 底圖上的房子, 照修好的先後 (跟 view/town_life.gd 的 COTTAGES 一樣); 最後是市集。box: 換掉底圖的哪一塊
    {'box': (312, 145, 352, 183), 'body': [(311, 163), (320, 152), (350, 153), (352, 166), (341, 168), (340, 180), (314, 181)], 'hole': [[(330, 156), (336, 155), (340, 159), (338, 163), (332, 162)]], 'bare': [[(344, 160), (350, 160), (350, 164), (345, 164)]], 'plank': [(315, 171, 323, 173), (331, 169, 337, 168)], 'crack': [(329, 170)], 'weed': [(314, 181, 4), (326, 180, 4)], 'rubble': []},
    {'box': (380, 151, 440, 185), 'body': [(381, 164), (388, 156), (405, 156), (408, 164), (418, 160), (430, 160), (438, 169), (435, 183), (412, 182), (406, 173), (384, 172)], 'hole': [[(421, 163), (426, 162), (431, 166), (430, 169), (424, 168)], [(390, 159), (395, 158), (397, 162), (391, 163)]], 'bare': [], 'plank': [(413, 174, 420, 173), (423, 174, 434, 176)], 'crack': [(421, 172)], 'weed': [(414, 184, 4), (436, 184, 4)], 'rubble': []},
    {'box': (340, 157, 384, 194), 'body': [(341, 175), (353, 162), (374, 160), (382, 174), (380, 185), (364, 189), (344, 186)], 'hole': [[(354, 165), (361, 164), (365, 168), (361, 173), (354, 171)]], 'bare': [[(343, 171), (350, 170), (349, 174), (342, 174)]], 'plank': [(354, 180, 361, 181), (365, 181, 373, 179), (368, 170, 375, 171)], 'crack': [(362, 178)], 'weed': [(347, 188, 4), (366, 190, 4)], 'rubble': []},
    {'box': (368, 170, 424, 209), 'body': [(371, 190), (384, 174), (411, 173), (423, 188), (420, 206), (376, 203)], 'hole': [[(397, 178), (403, 176), (409, 180), (411, 186), (404, 187), (399, 184)]], 'bare': [[(388, 177), (394, 177), (395, 181), (390, 181)], [(412, 183), (418, 185), (419, 188), (412, 188)]], 'plank': [(379, 194, 388, 193), (396, 194, 404, 196), (406, 198, 415, 196)], 'crack': [(393, 193), (404, 200)], 'weed': [(379, 206, 5), (400, 206, 4), (418, 207, 4)], 'rubble': [(392, 207)]},
    {'box': (260, 230, 392, 265), 'loose': [[(263, 241), (270, 238), (293, 234), (302, 243), (276, 247)], [(320, 233), (337, 233), (341, 243), (314, 243)], [(349, 229), (384, 230), (391, 239), (356, 240)], [(315, 256), (341, 256), (341, 266), (316, 266)]], 'body': [(262, 262), (262, 240), (303, 234), (303, 262), (314, 262), (314, 234), (341, 234), (341, 262), (348, 262), (348, 228), (391, 236), (391, 258)], 'hole': [[(276, 238), (284, 236), (290, 239), (286, 244), (277, 244)], [(368, 232), (377, 231), (382, 235), (379, 239), (370, 238)], [(326, 236), (332, 236), (333, 240), (327, 241)]], 'bare': [[(356, 231), (362, 231), (363, 235), (358, 235)]], 'plank': [(264, 256, 278, 260), (356, 252, 372, 256)], 'crack': [], 'weed': [(264, 263, 5), (300, 262, 4), (352, 260, 5), (386, 257, 4)], 'rubble': [(294, 262), (374, 260)]},
]

def plank(a, x0, y0, x1, y1):
    """一片釘歪的木板 (和 make_town.py 收容所封起來的一樣)"""
    for x in range(x0, x1 + 1):
        y = round(y0 + (y1 - y0) * (x - x0) / (x1 - x0))
        a[y - 1:y + 2, x, :3] = (42, 31, 27)
        if x0 < x < x1:
            a[y, x, :3] = (138, 100, 64) if (x * 7) % 5 else (112, 80, 52)

def tuft(a, x, y, tall):
    for k, (dx, cut) in enumerate(((-2, 2), (-1, 0), (0, 1), (1, 0), (2, 2), (3, 1))):
        for up in range(max(1, tall - cut)):
            lean = dx + (1 if dx > 0 else -1 if dx < 0 else 0) * (up > tall // 2)
            if 0 <= x + lean < a.shape[1] and 0 <= y - up < a.shape[0]:
                a[y - up, x + lean, :3] = GRASS[min(2, up * 3 // tall)] if k % 2 else GRASS[max(0, up * 3 // tall - 1)]

def stones(a, x, y):
    for dx, dy, wide in ((0, 0, 4), (4, 1, 3), (-3, 1, 2)):
        a[y + dy - 2, x + dx:x + dx + wide, :3] = (142, 132, 124)
        a[y + dy - 1, x + dx:x + dx + wide, :3] = (100, 92, 90)
        a[y + dy, x + dx:x + dx + wide, :3] = (56, 48, 48)

def wreck(a, work, body):
    """把一棟改成破的。回傳破洞在哪裡 (那裡不積雪)"""
    size = a.shape[:2]
    h, w = size
    solid = a[..., 3].copy()
    r, g, b = [a[..., i].astype(float) for i in range(3)]
    f = a[..., :3].astype(float)
    for x0, y0, x1, y1 in work.get('glass', []):  # 熄燈
        pane = np.zeros(size, bool)
        pane[y0:y1, x0:x1] = True
        f[pane & body & (r > b * 1.9) & (r > 120)] = (40, 34, 36)
    if 'loose' in work:  # 沒有描輪廓的攤子: 只有屋頂和深色的木頭算
        body = body & ((r * 0.3 + g * 0.59 + b * 0.11 < 74) | ms.polys_of(work['loose'], size))
    f[body] = ((f * 0.72 + f.mean(2, keepdims=True) * 0.28) * (0.80, 0.80, 0.83))[body]
    moss = body & (ms.wave(size, 2.4, 11) > 0.62) & (np.abs(r - b) < 34) & (r < 130)
    f[moss] = (f * 0.55 + np.array((84, 82, 44)) * 0.45)[moss]
    a[..., :3] = f
    yy, xx = np.mgrid[0:h, 0:w]
    for points in work['bare']:  # 掉瓦: 露出底板, 一條一條
        on = ms.polys_of([points], size) & (solid > 0)
        a[on, :3] = BOARD
        a[on & (yy % 3 == 0), :3] = (52, 39, 32)
    holes = np.zeros(size, bool)
    for points in work['hole']:
        on = ms.polys_of([points], size) & (solid > 0)
        on &= ~(((xx * 5 + yy * 3) % 7 == 0) & ~nd.binary_erosion(on))  # 缺角的邊
        rim = nd.binary_dilation(on) & ~on & (solid > 0)
        a[rim & np.roll(on, 1, 0), :3] = (112, 102, 104)  # 洞下緣的斷瓦照得到光
        a[rim & np.roll(on, -1, 0), :3] = (46, 40, 44)
        a[on, :3] = DARK
        a[on & ((xx * 2 - yy) % 13 < 3), :3] = BEAM  # 屋樑
        a[on & ((xx * 2 - yy) % 13 == 2), :3] = (58, 42, 34)
        a[on & np.roll(~on, 1, 0), :3] = (14, 12, 15)
        holes |= on
    for x0, y0, x1, y1 in work.get('gap', []):  # 矮石牆倒了一段
        for x in range(x0, x1):
            top = y0 + (y1 - y0) * (x - x0) // (x1 - x0) - 3
            deep = 5 if x0 + 2 < x < x1 - 2 else 3
            a[top:top + deep, x, :3] = (58, 48, 40)
            a[top + deep, x, :3] = (128, 118, 110)
    for x, y in work['crack']:
        for k in range(8):
            q = x + (0, 0, 1, 1, 0, -1, -1, 0)[k]
            a[y + k, q, :3] = (44, 36, 38)
            if k in (2, 3, 4):
                a[y + k, q + 1, :3] = (74, 62, 60)
    for line in work['plank']:
        plank(a, *line)
    for x, y in work['rubble']:
        stones(a, x, y)
    for x, y, tall in work['weed']:
        tuft(a, x, y, tall)
    a[..., 3] = solid
    a[solid == 0] = 0
    return holes

def load(name):
    return np.asarray(Image.open(HERE + name + '.png').convert('RGBA')).copy()

def save(a, name):
    Image.fromarray(a.astype(np.uint8)).save(HERE + name + '.png')
    print(name, a.shape[1], a.shape[0])

def buildings():
    for name in WORK:
        a = load('hub_' + name)
        holes = wreck(a, WORK[name], a[..., 3] > 0)
        if name == 'smith':  # 沒有人生火: 爐膛裡畫死的火光變成灰
            r, g, b = (a[52:74, 96:126, k].astype(int) for k in range(3))
            hot = (r - b > 45) & (r > 95)
            ash = ((r * 3 + g * 6 + b) // 10 // 45 * 9 + 22)[hot]
            a[52:74, 96:126, :3][hot] = np.stack([ash, ash * 0.9, ash * 0.92], 1)
        save(a, 'hub_ruin_' + name)
        white = load('hub_snow_' + name)
        white[holes] = 0
        save(white, 'hub_snow_ruin_' + name)
        if name == 'shelter':  # 還沒開放: 連門也釘起來
            for line in ((54, 63, 67, 60), (54, 69, 67, 67), (78, 52, 90, 50), (78, 57, 90, 56)):
                plank(a, *line)
            a[load('hub_shelter')[..., 3] == 0] = 0
            save(a, 'hub_ruin_shelter_shut')
            save(white, 'hub_snow_ruin_shelter_shut')

def village():
    land, white = load('hub_land'), load('hub_snow_land')
    for i in range(len(LAND) - 1, -1, -1):  # 市集和村屋分開; 村屋從最後修好的開始, 前面那張的角落就會有後面那棟破的樣子
        work = LAND[i]
        body = ms.polys_of([work['body']], land.shape[:2]) & (land[..., 3] > 0)
        holes = wreck(land, work, body)
        white[holes] = 0
        x0, y0, x1, y1 = work['box']
        name = 'cottage%d' % i if i < 4 else 'market'
        save(land[y0:y1, x0:x1], 'hub_ruin_' + name)
        save(white[y0:y1, x0:x1], 'hub_snow_ruin_' + name)
        if name == 'market':
            stall = load('hub_stall')
            part = land[233:261, 262:303].copy()
            part[stall[..., 3] == 0] = 0
            save(part, 'hub_ruin_stall')
            cold = white[233:261, 262:303].copy()
            cold[stall[..., 3] == 0] = 0
            save(cold, 'hub_snow_ruin_stall')

def yard():
    """路邊的雜草碎石、花、掛旗: 640×400 透明底"""
    a = np.zeros((400, 640, 4), np.uint8)
    def seal():
        a[..., 3] = np.where(a[..., :3].any(2), 255, 0)
    for x, y, tall in ((112, 318, 6), (118, 322, 5), (156, 352, 6), (232, 306, 6), (238, 309, 4), (300, 224, 4), (338, 214, 4), (344, 217, 4), (404, 236, 5), (326, 385, 6), (333, 388, 5), (380, 352, 5), (452, 300, 5), (494, 150, 3), (508, 158, 3)):
        tuft(a, x, y, tall)
    for x, y in ((122, 300), (246, 306), (312, 282), (410, 232), (344, 360)):
        stones(a, x, y)
    seal()
    save(a, 'hub_weeds')
    a[:] = 0
    petals = [(196, 74, 62), (222, 176, 84), (214, 206, 198)]
    for n, (x, y) in enumerate(((312, 270), (343, 269), (268, 265), (301, 264), (352, 261), (388, 259), (112, 300), (124, 296), (150, 303), (232, 292), (336, 214), (302, 222), (368, 212), (406, 206), (452, 214), (332, 356), (326, 361))):
        for dx, dy in ((-2, 0), (-1, -1), (0, 0), (1, -1), (2, 0), (0, -2), (3, -1)):
            a[y + dy, x + dx, :3] = GRASS[1 + (dx + dy) % 2]
        for dx, dy in ((-2, -1), (0, -3), (2, -2), (4, -1)):
            a[y + dy, x + dx, :3] = petals[(n + dx) % 3]
    seal()
    save(a, 'hub_flowers')
    a[:] = 0
    for (x0, y0), (x1, y1), sag in (((300, 237), (317, 238), 3), ((338, 238), (351, 232), 3), ((236, 262), (266, 242), 5)):  # 酒館、攤子、水井、棚子之間
        for x in range(x0, x1 + 1):
            u = (x - x0) / (x1 - x0)
            y = round(y0 + (y1 - y0) * u + 4 * sag * u * (1 - u))
            a[y, x, :3] = (74, 56, 44)
            if (x - x0) % 5 in (1, 2, 3) and x < x1 - 1:
                color = [(150, 52, 44), (196, 152, 78), (92, 104, 110)][(x - x0) // 5 % 3]
                a[y + 1:y + (4 if (x - x0) % 5 == 2 else 3), x, :3] = color
    seal()
    save(a, 'hub_bunting')

if __name__ == '__main__':
    buildings()
    village()
    yard()
