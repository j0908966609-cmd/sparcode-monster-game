# 王城一覽的圖。用法 (在專案資料夾): python assets/town_hub/make_town.py      要 Pillow、numpy、scipy
# 全部照沙子軒的 Codex 生的那張夕陽王城 (art_drafts/town_hub_v8_2026-12-15/source/hub_master_sunset.png, #264):
#   底圖就是那張; 每棟建築照輪廓 (SHAPES) 從上面裁下來, 所以城門、路、城牆的銜接和原圖一模一樣。
#   會升級的四塊地 (城牆、伐木場、戰車工坊、採石場): 底圖換成同一套的空地 (hub_backdrop), 每升一級多擺一件, 滿級就是原圖。
#   原圖沒有的等級 (木柵欄、小工坊、最高級的工坊...) 用同一套的單張圖。
# 跑完會印出 data.gd 的 TOWN_HUB_LAYOUT 要填的位置和大小
import importlib.util, json, os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
DRAFTS = HERE + '../../art_drafts/'
V8 = DRAFTS + 'town_hub_v8_2026-12-15/'
spec = importlib.util.spec_from_file_location('converter', DRAFTS + 'codex_convert.py')
cv = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cv)
PLACE = json.load(open(V8 + 'placement_A.json', encoding='utf-8'))
W, H = 640, 400
PINK = (255, 0, 255)

# 照原圖描的輪廓 (原生 640×400 座標)。+ 加、- 挖掉
SHAPES = {
'gate': [
 ('+', [(40,157),(44,157),(45,161),(51,161),(53,164),(59,165),(64,167),(64,169),(57,169),(51,170),(44,168),(44,174),(45,176),(39,176),(40,174)]),
 ('+', [(41,175),(44,175),(50,181),(58,187),(66,193),(66,195),(19,195),(19,193),(27,187),(35,180)]),
 ('+', [(22,194),(63,194),(63,207),(22,207)]),
 ('+', [(25,206),(61,206),(61,208),(66,208),(66,213),(69,213),(69,208),(82,208),(82,214),(85,214),(85,208),(97,208),(97,215),(99,215),(99,209),(111,209),(111,215),(113,215),(113,209),(120,209),(120,206),
        (118,205),(118,197),(143,197),(143,205),(142,207),(142,285),(127,285),(125,293),(120,294),(112,293),(104,290),(104,284),(70,288),(71,298),(60,300),(55,297),(49,293),(42,294),(43,288),(38,285),(33,286),(33,229),(35,228),(35,219),(33,216),(25,217)]),
 ('-', [(70,300),(70,262),(71,254),(75,246),(81,240),(87,237),(94,237),(98,241),(102,246),(104,251),(105,262),(105,283),(104,284),(104,300)]),
],
'wall': [
 ('+', [(-1,212),(4,212),(4,218),(8,218),(8,212),(21,212),(21,218),(25,218),(33,216),(35,219),(35,228),(33,229),(33,286),(29,285),(26,277),(21,267),(18,258),(10,255),(4,258),(-1,255)]),
 ('+', [(142,206),(149,204),(150,199),(160,198),(160,194),(169,192),(170,188),(180,187),(181,184),(187,183),(194,182),(206,183),(192,203),(194,206),(190,209),(180,208),(176,212),(168,220),(161,227),(139,257),(142,262)]),
],
'tavern': [
 ('+', [(139,257),(161,226),(177,226),(176,219),(192,219),(192,226),(213,226),(218,233),(236,250),(236,252),(248,252),(247,257),(246,267),(240,270),(234,267),(233,260),(231,261),(231,271),(238,272),(239,281),(226,285),(214,286),(200,289),(186,291),(184,293),(158,298),(127,293),(127,285),(135,284),(136,275),(144,269),(144,262)]),
],
'shelter': [
 ('+', [(183,182),(189,175),(209,176),(209,174),(213,173),(214,170),(216,170),(220,174),(220,179),(226,179),(225,177),(238,163),(237,156),(248,156),(248,161),(261,161),(261,157),(270,157),(271,165),(277,165),(277,170),(294,170),(303,181),(311,189),(308,191),(309,208),(300,211),(288,212),(281,209),(279,217),(272,217),(266,221),(263,231),(244,231),(229,229),(229,221),(214,220),(214,211),(206,206),(195,206),(191,203),(206,183)]),
],
'smith': [
 ('+', [(165,350),(166,334),(175,334),(176,345),(181,345),(181,330),(178,329),(178,326),(203,320),(206,315),(202,313),(219,303),(232,293),(235,291),(253,292),(253,280),(251,279),(251,273),(276,272),(277,279),(275,281),(275,292),(288,292),(292,291),(298,296),(312,307),(327,317),(325,320),(322,320),(322,336),(324,338),(325,353),(314,354),(313,360),(293,360),(291,356),(277,357),(277,361),(260,362),(250,361),(249,368),(240,370),(236,368),(236,374),(224,373),(206,367),(190,362),(172,356),(166,354)]),
],
'logs': [  # 伐木場 Lv1: 兩堆木頭和吊架
 ('+', [(414,224),(419,221),(424,220),(450,222),(455,225),(457,228),(456,231),(446,234),(440,234),(414,228)]),
 ('+', [(433,202),(442,201),(443,198),(447,198),(448,200),(451,200),(452,197),(455,197),(456,199),(459,198),(459,195),(463,195),(464,198),(470,197),(471,194),(474,194),(475,196),(478,196),(478,193),(482,193),(483,195),(486,195),(486,228),(480,223),(465,226),(464,229),(458,229),(457,224),(440,222),(436,221),(437,206),(433,205)]),
],
'post': [  # 伐木場 Lv1: 吊架右邊那根柱子 (原圖是鋸木棚的柱子), 不然吊架會被直直切斷
 ('+', [(484,194),(490,194),(490,227),(484,227)]),
],
'mill': [  # 伐木場 Lv2: 鋸木棚
 ('+', [(483,196),(484,193),(506,177),(510,176),(556,178),(567,185),(579,194),(579,196),(573,197),(573,224),(567,226),(566,232),(560,236),(540,237),(536,234),(520,236),(500,234),(498,230),(484,227),(483,221),(485,220),(485,197)]),
],
'wheel': [  # 伐木場 Lv3: 水車和引水的木槽
 ('+', [(533,225),(531,218),(532,206),(538,200),(541,198),(553,196),(561,198),(566,199),(590,193),(612,188),(616,188),(616,197),(604,201),(593,203),(593,209),(590,209),(590,204),(583,206),(583,217),(580,217),(580,207),(574,209),(574,226),(569,227),(568,220),(565,228),(561,235),(563,238),(555,240),(546,238),(539,236)]),
 ('+', [(572,205),(604,199),(604,205),(597,209),(588,213),(583,219),(577,225),(572,227)]),
],
'workshop': [
 ('+', [(334,291),(334,289),(350,279),(361,270),(364,268),(369,269),(400,267),(426,266),(429,268),(441,279),(449,286),(449,289),(446,291),(447,312),(443,318),(433,322),(424,324),(424,325),(420,326),(409,329),(399,328),(399,323),(390,325),(384,324),(385,330),(384,338),(374,340),(362,337),(354,337),(354,327),(357,325),(345,321),(339,322),(339,293),(336,292)]),
],
'blocks': [  # 採石場 Lv1
 ('+', [(586,356),(591,354),(591,346),(600,343),(613,344),(614,352),(622,354),(622,364),(610,367),(599,367),(587,363)]),
 ('+', [(503,369),(506,366),(518,365),(521,369),(519,372),(505,372)]),
],
'crane': [  # Lv2: 起重機
 ('+', [(503,271),(507,270),(534,280),(537,280),(537,276),(549,276),(549,282),(552,283),(552,289),(549,290),(549,293),(569,325),(571,323),(573,321),(574,327),(577,331),(579,338),(581,340),(580,344),(567,345),(557,344),(551,346),(540,345),(520,342),(520,337),(525,336),(531,334),(531,325),(536,310),(536,304),(518,280),(512,277),(513,284),(511,289),(524,310),(525,321),(515,324),(500,323),(497,320),(497,312),(504,309),(509,289),(507,284),(509,278),(503,276)]),
],
'rubble': [  # Lv3: 起重機底下的碎石地
 ('+', [(484,318),(497,310),(534,308),(534,342),(520,346),(500,336),(486,328)]),
],
'pile': [  # Lv3: 左邊的石堆、工具棚、推車
 ('+', [(453,347),(461,344),(461,335),(466,333),(466,329),(473,328),(473,324),(487,323),(489,328),(496,329),(496,334),(509,336),(509,344),(514,346),(514,349),(502,352),(502,359),(498,360),(480,355),(454,352)]),
 ('+', [(574,300),(590,288),(612,289),(633,291),(631,302),(630,334),(622,335),(613,333),(610,338),(602,339),(590,336),(585,333),(579,334),(578,304)]),
 ('+', [(536,359),(543,358),(544,353),(555,351),(556,347),(566,346),(577,347),(580,351),(580,357),(577,362),(571,363),(562,363),(559,368),(553,368),(550,362),(546,361),(537,361)]),
],
}

FLAGS = [(43, 160, 65, 171), (474, 69, 488, 78), (526, 41, 542, 50), (564, 67, 579, 76)]  # 城門、城堡的旗子: 底圖上拿掉, view/town.gd 讓它飄
POLES = [(473, 69, 475, 80), (525, 41, 527, 51), (563, 67, 565, 78)]  # 城堡的旗桿: 拿掉旗子時會一起不見, 從原圖貼回來
CORNER = (22, 209, 33, 219)  # 城門左塔靠在滿級城牆上的那個角: 城牆還矮的時候會懸空, 所以跟著滿級的城牆出現
BIRDS = [(146, 91, 162, 101), (160, 100, 174, 108)]

# 採石場單張圖 (Lv2) 裡, 靠著十字鎬的那堆石塊的輪廓 (原圖的像素)
PICK = [[(905, 905), (918, 870), (945, 864), (946, 829), (1005, 816), (1037, 822), (1039, 786), (1115, 766), (1140, 762), (1242, 776), (1250, 842), (1266, 885), (1255, 906), (1160, 908), (1100, 916), (1074, 911), (1072, 924), (1025, 935), (974, 926), (970, 916)], [(1080, 757), (1082, 745), (1140, 732), (1150, 725), (1172, 731), (1172, 748), (1196, 761), (1214, 794), (1218, 812), (1210, 819), (1200, 796), (1180, 772), (1160, 768), (1132, 768), (1135, 752), (1090, 759)]]

def source(name):
    return np.asarray(Image.open(V8 + 'source/' + name + '.png').convert('RGB')).astype(int)

def raster(shape, parts):
    """輪廓 -> 遮罩 (shape 多大就畫多大)"""
    im = Image.new('1', (shape[1], shape[0]))
    d = ImageDraw.Draw(im)
    for sign, points in parts:
        d.polygon([(x * shape[1] / W, y * shape[0] / H) for x, y in points], fill=int(sign == '+'))
    return np.asarray(im).copy()

def mask(*names):
    """原生大小的遮罩: 先放大 4 倍畫再縮, 邊緣才準"""
    big = raster((H * 4, W * 4), [p for n in names for p in SHAPES[n]])
    return big.reshape(H, 4, W, 4).mean((1, 3)) > 0.5

def small(a):
    return np.asarray(Image.fromarray(np.clip(np.round(a), 0, 255).astype(np.uint8)).resize((W, H), Image.BOX)).astype(int)

def box_mask(shape, boxes):
    return raster(shape, [('+', [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]) for x0, y0, x1, y1 in boxes])

def blend(a, b, where, soft=5):
    """where 裡面換成 b, 顏色先照邊界調成一樣、邊緣漸層, 看不出接縫"""
    a, b = a.astype(float), b.astype(float)
    ring = ~where & ndimage.binary_dilation(where, iterations=24)
    w = ndimage.gaussian_filter(ring.astype(float), 14)[..., None] + 1e-6
    shift = np.dstack([ndimage.gaussian_filter(np.where(ring, np.clip(ndimage.gaussian_filter(a[..., c] - b[..., c], 6), -30, 30), 0), 14) for c in range(3)]) / w
    shift[:] = shift.mean(2, keepdims=True)  # 只調亮暗, 不調顏色 (不然泥地會偏粉紅)
    shift *= np.clip(b.mean(2, keepdims=True) / 110, 0, 1)  # 很暗的地方 (樹叢裡) 不要動, 不然會偏藍
    t = np.clip(ndimage.distance_transform_edt(where) / soft, 0, 1)[..., None]
    return a * (1 - t) + (b + shift) * t

def tone(rgb):
    """單張圖比原圖亮、比原圖橘: 調成一樣"""
    return (rgb * 0.84 + rgb.mean(2, keepdims=True) * 0.16) * (0.86, 0.87, 0.90)

def layer(rgb, m):
    return np.dstack([np.clip(rgb, 0, 255), m * 255]).astype(np.uint8)

def over(*layers):
    out = np.zeros((H, W, 4), np.uint8)
    for l in layers:
        out[l[..., 3] > 0] = l[l[..., 3] > 0]
    return out

def piece(name, w, h, x, y):
    """單張圖: 去背、縮成 w×h 的畫布 (照草稿的 placement), 畫布左上角放在 (x, y)"""
    place = PLACE.get(name, {})
    cw, ch = place.get('content_size', (w, h))
    dx, dy = place.get('offset', (0, 0))
    out = Image.new('RGBA', (W, H))
    out.paste(Image.fromarray(cv.cell(source(name), cw, ch, False), 'RGBA'), (x + dx, y + dy))
    a = np.asarray(out)
    return layer(tone(a[..., :3].astype(float)), a[..., 3] > 0)

def heal(a, hole, good, r=4):
    """把 hole 補成 good 那一區的紋路: 從邊緣一塊一塊往內貼最像的 (exemplar inpainting)"""
    a, hole = a.astype(np.float32).copy(), hole.copy()
    size = 2 * r + 1
    ok = ndimage.minimum_filter(good & ~hole, size)  # 整塊都是好的才拿來抄
    ys, xs = np.where(ok & (np.add(*np.indices(ok.shape)) % 3 == 0))  # 抽三分之一來比, 快很多, 看不出差別
    off = np.mgrid[-r:r + 1, -r:r + 1].reshape(2, -1)
    bank = a[ys[:, None] + off[0], xs[:, None] + off[1]]  # (候選, 一塊的格數, 3)
    grey = a.sum(2)
    sure = (~hole).astype(np.float32)
    while hole.any():
        rim = hole & ndimage.binary_dilation(~hole)
        gy, gx = np.gradient(np.where(hole, 0, grey))
        edge = ndimage.uniform_filter(np.where(ndimage.binary_dilation(hole), 0, np.hypot(gx, gy)), size)
        score = np.where(rim, ndimage.uniform_filter(sure, size) * (edge + 5.0), -1.0)
        y, x = np.unravel_index(score.argmax(), score.shape)
        py, px = np.clip(y + off[0], 0, a.shape[0] - 1), np.clip(x + off[1], 0, a.shape[1] - 1)
        known = ~hole[py, px]
        near = np.where((abs(ys - y) < 60) & (abs(xs - x) < 110))[0]  # 層理是橫的: 往旁邊找比往上下找遠
        near = near if len(near) > 50 else np.arange(len(ys))
        diff = ((bank[near][:, known] - a[py, px][known]) ** 2).sum((1, 2)) + 0.02 * known.sum() * ((ys[near] - y) ** 2 + (xs[near] - x) ** 2) ** 0.5
        best = bank[near[diff.argmin()]]
        a[py[~known], px[~known]] = best[~known]
        sure[py[~known], px[~known]] = sure[y, x] * 0.98
        hole[py, px] = False
        grey = a.sum(2)
    return np.round(a).astype(int)


def unsmoke(a):
    """酒館煙囪那道畫死的煙拿掉 (煙由 view/town.gd 畫, 會動)"""
    s = a.shape[1] / W
    x0, y0, x1, y1 = (int(v * s) for v in (160, 183, 216, 232))
    smoke = raster(a.shape, [('+', [(177, 189), (184, 187), (187, 191), (185, 197), (188, 200), (193, 204), (195, 211), (190, 216), (189, 219.4), (179, 219.4), (177, 214), (181, 211), (184, 209), (182, 206), (175, 203), (174, 196)])])
    cut, stone, inn = (m[y0:y1, x0:x1] for m in (smoke, raster(a.shape, SHAPES['wall']), raster(a.shape, SHAPES['tavern'])))
    old = a[y0:y1, x0:x1]
    cut = ndimage.binary_dilation(cut, iterations=2) & (stone | cut) & ~inn | cut  # 煙的邊緣暈開一點
    lit = old.sum(2) > 330  # 被夕陽照亮的石頭不拿來抄
    far = lambda m: ndimage.binary_erosion(m, iterations=2)
    new = heal(old, cut & stone, far(stone & ~cut & ~lit))  # 牆上的只抄牆, 不然會有草的斑點
    new = heal(new, cut & ~stone | inn, far(~(cut | stone | inn)))  # 其他的不抄煙囪, 不然會多浮一截磚
    new[inn & ~cut] = old[inn & ~cut]
    out = a.copy()
    out[y0:y1, x0:x1] = new
    return out

# 城牆走的線 (原生座標): [x, 牆頂 y, 牆腳 y]。左邊一段平的, 右邊從城門右塔接出去、往上爬到收容所後面
WALL_LEFT = [(-2, 214, 268), (36, 214, 268)]
WALL_RIGHT = [(138, 208, 252), (160, 197, 228), (180, 187, 208), (208, 183, 200)]

def wall(lv, tall, clip, like=None):
    """前三級的城牆: 單張圖貼到原圖的牆走的那條線上, tall = 有滿級的幾成高; like: 石頭的顏色調成和這塊一樣"""
    a = source('hub_wall_lv%d' % lv)
    fg = ndimage.binary_opening(~cv.magenta(a) & (np.minimum(a[..., 0], a[..., 2]) - a[..., 1] < 20), iterations=2)
    x0, x1 = np.where(fg.any(0))[0][[0, -1]]
    cols = np.arange(x0, x1 + 1)
    top, foot = fg.argmax(0)[cols], a.shape[0] - fg[::-1].argmax(0)[cols]
    keep = np.ones(len(cols), bool)
    for _ in range(4):  # 小塔、樹叢突出來的地方不算
        t, f = np.polyfit(cols[keep], top[keep], 1), np.polyfit(cols[keep], foot[keep], 1)
        keep = (abs(np.polyval(t, cols) - top) < 45) & (abs(np.polyval(f, cols) - foot) < 45)
    k = 6
    yy, xx = np.mgrid[0:H * k, 0:W * k] / k
    out = np.zeros((H, W, 4), np.uint8)
    for start, line in ((0.02, WALL_LEFT), (0.30, WALL_RIGHT)):
        x, hi, lo = np.array(line, float).T
        sx = x0 + (x1 - x0) * start + (xx - x[0]) * 12.0  # 原圖一格 = 單張圖 12 格
        b = np.interp(xx, x, lo)
        h = (b - np.interp(xx, x, hi)) * tall
        sy = np.polyval(f, sx) - (b - yy) / h * (np.polyval(f, sx) - np.polyval(t, sx))
        ok = (xx >= x[0]) & (xx <= x[-1]) & (sy >= 0) & (sy < a.shape[0]) & (sx < x1)
        ix, iy = np.clip(sx, 0, a.shape[1] - 1).astype(int), np.clip(sy, 0, a.shape[0] - 1).astype(int)
        m = (ok & fg[iy, ix]).astype(float)
        shrink = lambda z: z.reshape(H, k, W, k).mean((1, 3))
        alpha = shrink(m)
        rgb = np.dstack([shrink(a[iy, ix, c] * m) / np.maximum(alpha, 1e-6) for c in range(3)])
        out = over(out, layer(tone(rgb), (alpha > 0.5) & clip))
    if like is not None:
        m = out[..., 3] > 0
        out[m, :3] = np.clip(out[m, :3] * (like[..., :3][like[..., 3] > 0].mean(0) * 1.08 / out[m, :3].mean(0)), 0, 255)
    return out

def plank(a, x0, y0, x1, y1):
    """釘一片木板 (原生像素, 2 格厚, 深色外框)"""
    for x in range(x0, x1 + 1):
        y = round(y0 + (y1 - y0) * (x - x0) / (x1 - x0))
        a[y - 1:y + 3, x, :3] = (46, 32, 26)
        if x0 < x < x1:
            a[y, x, :3], a[y + 1, x, :3] = (178, 126, 74), (134, 90, 52)

def shut(house):
    """收容所還沒開放: 窗戶不亮、整棟暗一點、門窗釘木板"""
    a = house.astype(float)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    glow = np.zeros((H, W), bool)
    glow[203:220, 210:227] = glow[188:206, 294:309] = True
    a[glow & (r > 150) & (r - b > 70), :3] = (34, 28, 30)
    a[..., :3] = (a[..., :3] * 0.7 + a[..., :3].mean(2, keepdims=True) * 0.3) * (0.80, 0.82, 0.88)
    for line in ((244, 219, 258, 216), (244, 225, 258, 223), (269, 208, 281, 206), (269, 213, 281, 212), (212, 209, 225, 212), (212, 214, 225, 211), (295, 195, 307, 197), (295, 200, 307, 196)):
        plank(a, *line)
    return a.astype(np.uint8)

def dry_mill(native):
    """伐木場 Lv2: 還沒有水車, 棚子右邊被水車擋住的那面牆補上木板"""
    a = native.copy()
    m = mask('mill')
    yy, xx = np.mgrid[0:H, 0:W]
    floor = 233 - (xx - 533) * 0.17
    side = m & (xx >= 533) & (yy >= 197) & (yy < floor)
    m &= ~((xx >= 533) & (yy >= floor))
    n = (xx - 533) // 5
    shade = np.array([[88, 62, 41], [78, 54, 36], [94, 67, 44], [82, 57, 38]])[n % 4]
    grain = np.random.default_rng(3).choice([0.9, 1.0, 1.0, 1.1], (H // 3 + 1, W))[yy // 3, xx]  # 木紋
    a[side] = (shade * grain[..., None])[side]
    a[side & ((xx - 533) % 5 == 0)] = (58, 38, 26)
    a[side & (yy < 201)] = (54, 36, 28)  # 屋簷下的陰影
    for at in (549, 569):
        for i, c in enumerate(((44, 30, 24), (160, 110, 62), (130, 87, 48), (94, 64, 39), (44, 30, 24))):
            a[side & (xx == at + i)] = c
    rail = side & (abs(yy - (214 - (xx - 533) * 0.05)) < 1.6) & (xx < 569)
    a[rail] = (124, 85, 50)
    for i in range(5):  # 石頭地基
        row = side & (yy >= floor - 5 + i) & (yy < floor - 4 + i)
        a[row] = ((58, 50, 50), (158, 146, 136), (134, 122, 116), (112, 100, 98), (48, 40, 40))[i]
    a[side & (yy >= floor - 4) & ((xx - 533) % 9 == 0)] = (58, 50, 50)
    return layer(a, m)

def build():
    master, empty = unsmoke(source('hub_master_sunset')), source('hub_backdrop')
    lots = raster(master.shape, [p for n in ('wall', 'logs', 'mill', 'wheel', 'workshop', 'blocks', 'crane', 'rubble', 'pile') for p in SHAPES[n]])
    lots |= box_mask(master.shape, FLAGS + BIRDS) | box_mask(master.shape, [(538, 230, 568, 242), (182, 172, 209, 182), CORNER])  # 水車底下的水花、收容所煙囪左邊的屋頂 (下面的 eave)、城門左塔的牆角
    base = small(blend(master, empty, ndimage.binary_dilation(lots, iterations=9)))
    full = small(master)
    poles = box_mask((H, W), [(x0, y0, x1 - 1, y1 - 1) for x0, y0, x1, y1 in POLES])
    base[poles] = full[poles]
    fixed = mask('gate', 'tavern', 'shelter', 'smith')
    flag = box_mask((H, W), FLAGS)
    cut = lambda *names: layer(full, mask(*names))
    yy, xx = np.mgrid[0:H, 0:W]
    eave = mask('shelter') & (xx < 209 - 2 * np.clip(yy - 181, 0, None)) & (yy < 186)  # 收容所煙囪左邊那段屋頂: 下半截在原圖被滿級的城牆擋住, 城牆還矮的時候會懸空, 所以跟著滿級的城牆出現
    corner = mask('gate') & box_mask((H, W), [CORNER])
    out = {}
    one = {'hub_gate': layer(full, mask('gate') & ~mask('tavern') & ~flag & ~corner), 'hub_tavern': cut('tavern'), 'hub_smith': cut('smith'), 'hub_shelter': layer(full, mask('shelter') & ~eave)}
    one['hub_shelter_shut'] = shut(one['hub_shelter'])
    town = mask('wall') & ~fixed
    yard = lambda lv: piece('hub_lumberyard_lv%d' % lv, 192, 120, 430, 129)
    shop = lambda lv: piece('hub_workshop_lv%d' % lv, 128, 104, 332, 222)
    lot = yard(0)
    for x0, y0, x1, y1 in ((428, 186, 446, 210), (535, 168, 552, 190), (602, 193, 619, 214)):  # 三根沒有繩子的木樁
        lot[y0:y1, x0:x1] = 0
    rope = yard(0)
    rope[:213] = 0  # 只要前面那段繩子圍欄
    rope[:231, 500:538] = 0
    rope[:, :462] = rope[:, 585:] = 0
    rope = np.roll(rope, (128, 36), (0, 1))
    a = source('hub_quarry_lv2')  # 十字鎬靠著石塊
    a[~raster(a.shape, [('+', [(x * W / a.shape[1], y * H / a.shape[0]) for x, y in q]) for q in PICK])] = PINK
    pick = np.zeros((H, W, 4), np.uint8)
    pick[325:351, 534:580] = cv.cell(a, 46, 26, False)
    pick = layer(tone(pick[..., :3].astype(float)), pick[..., 3] > 0)
    full_wall = layer(full, town | eave | corner)
    levels = {
        'hub_wall_lv': [wall(0, 0.62, town, full_wall), wall(1, 0.74, town), wall(2, 0.70, town, full_wall), full_wall],
        'hub_lumberyard_lv': [lot, cut('logs', 'post'), over(cut('logs'), dry_mill(full)), cut('logs', 'mill', 'wheel')],
        'hub_workshop_lv': [shop(0), shop(1), shop(2), cut('workshop'), shop(4)],
        'hub_quarry_lv': [rope, over(cut('blocks'), pick), cut('blocks', 'crane'), cut('blocks', 'rubble', 'crane', 'pile')],
    }
    out.update(one)
    for prefix, ls in levels.items():
        for i, l in enumerate(ls):
            out[prefix + str(i)] = l
    out['hub_backdrop'] = np.dstack([base, np.full((H, W), 255)])
    for i, b in enumerate(FLAGS):
        red = full[..., 0] - full[..., 1]
        m = box_mask((H, W), [b]) & ndimage.binary_dilation((red > 60) & (full[..., 2] < 75) & (full[..., 1] < 85), iterations=1)
        out['hub_flag%d' % i] = layer(full, m)
    # 整套一起挑顏色, 建築和背景才是同一組色
    strip = np.concatenate([a[a[..., 3] > 0][:, :3] for a in out.values()])
    side = int(np.ceil(len(strip) ** 0.5))
    pal = Image.fromarray(np.resize(strip, (side, side, 3)).astype(np.uint8)).quantize(160, Image.Quantize.MAXCOVERAGE, kmeans=6, dither=Image.Dither.NONE)
    for name, a in out.items():
        q = np.asarray(Image.fromarray(a[..., :3].astype(np.uint8)).quantize(palette=pal, dither=Image.Dither.NONE).convert('RGB')).copy()
        q[a[..., 3] == 0] = 0
        out[name] = np.dstack([q, a[..., 3]]).astype(np.uint8)
    return out

def bounds(layers):
    any_ = np.any([l[..., 3] > 0 for l in layers], 0)
    ys, xs = np.where(any_)
    x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), min(ys.max() + 1, 374)  # 375 以下被遊戲的底列蓋住
    if (x1 - x0) % 2:  # 位置是底邊正中間, 寬要是偶數
        x0, x1 = (x0 - 1, x1) if x0 > 0 else (x0, x1 + 1)
    return x0, y0, x1, y1

if __name__ == '__main__':
    done = build()
    Image.fromarray(done.pop('hub_backdrop')[..., :3], 'RGB').save(HERE + 'hub_backdrop.png')
    groups = {}
    for name in done:
        groups.setdefault(name if name.startswith('hub_flag') else name.rstrip('0123456789').replace('_shut', ''), []).append(name)
    for prefix, names in groups.items():
        x0, y0, x1, y1 = bounds([done[n] for n in names])
        for n in names:
            Image.fromarray(done[n][y0:y1, x0:x1], 'RGBA').save(HERE + n + '.png')
        print('%-20s "pos": Vector2(%d, %d), "size": Vector2(%d, %d)' % (prefix, (x0 + x1) // 2, y1, x1 - x0, y1 - y0))
