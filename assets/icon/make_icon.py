#!/usr/bin/env python3
"""遊戲圖示、啟動畫面、標題字。全部用程式畫 (夜裡的山脊、大月亮、巨獸拉著載塔的戰車的剪影、下面的黑潮), 不靠別的圖:
    python assets/icon/make_icon.py            輸出到這個資料夾
    python assets/icon/make_icon.py <資料夾>   三個圖示版本都輸出到那裡 (挑圖用)
輸出:
    icon.png    1024×1024 (一格 8 點)。視窗、網頁分頁、mac app 用 (project.godot 的 config/icon)
    icon.ico    Windows 用: 16、24、32、48 各有自己的簡化圖, 不是大圖縮小 (config/windows_native_icon)
    splash.png  1280×800 (一格 2 點), 啟動畫面。四邊淡到 BG, 比視窗小也看不到邊
    title.png   標題字「暗潮紀元」(遊戲裡放大 2 倍畫, 主選單最上面)
拉車的巨獸還沒選定, 所以只畫一團看不出是哪一種的影子。"""
import os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
FONT = os.path.join(HERE, "..", "fonts", "cubic_11", "Cubic_11.ttf")
BG = (20, 16, 28)  # 啟動畫面、網頁載入畫面的底色 (#14101c), 改這裡也要改 project.godot 和 web/shell.html
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0
FINE = 6  # 剪影先畫大幾倍再縮


# ---- 工具 ----
def rand(seed):
    return np.random.default_rng(seed)


def noise(w, h, cx, cy, seed):  # 平滑的雜訊, 0 到 1
    g = rand(seed).random((int(h / cy) + 3, int(w / cx) + 3))
    y, x = np.mgrid[0:h, 0:w].astype(float)
    y, x = y / cy, x / cx
    j, i = y.astype(int), x.astype(int)
    fy, fx = y - j, x - i
    fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    return (g[j, i] * (1 - fx) + g[j, i + 1] * fx) * (1 - fy) + (g[j + 1, i] * (1 - fx) + g[j + 1, i + 1] * fx) * fy


def fbm(w, h, cx, cy, seed):
    return noise(w, h, cx, cy, seed) * 0.5 + noise(w, h, cx / 2, cy / 2, seed + 1) * 0.3 + noise(w, h, cx / 4, cy / 4, seed + 2) * 0.2


def ramp(t, stops):  # t (0 到 1) 對到一串顏色
    t = np.clip(t, 0, 1) * (len(stops) - 1)
    i = np.minimum(t.astype(int), len(stops) - 2)
    s = np.array(stops, float)
    return s[i] + (s[i + 1] - s[i]) * (t - i)[..., None]


def put(img, mask, color):  # mask: 0 到 1; color: 一個顏色或整張圖
    img += (np.asarray(color, float) - img) * np.asarray(mask, float)[..., None]


def glow(img, x, y, r, color, power):  # 燈火的光暈: 加亮
    yy, xx = np.mgrid[0:img.shape[0], 0:img.shape[1]]
    d = np.hypot(xx - x, yy - y) / r
    step = np.floor(np.clip(1 - d, 0, 1) ** 1.7 * 6 + BAYER[yy % 4, xx % 4] * 0.9) / 6
    img += step[..., None] * np.array(color, float) * power


def finish(img, colors=110):  # 收成少少的顏色, 像素畫才乾淨
    im = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8), "RGB")
    return im.quantize(colors, method=Image.Quantize.MEDIANCUT, kmeans=3, dither=Image.Dither.NONE).convert("RGB")


# ---- 背景 ----
def night(w, h, moon, seed=1, horizon=0.72):
    yy, xx = np.mgrid[0:h, 0:w]
    mx, my, r = moon
    t = yy / (h * horizon) + (BAYER[yy % 4, xx % 4] - 0.5) * 0.05
    img = ramp(t, [(13, 13, 30), (22, 24, 50), (40, 44, 78), (74, 72, 104), (104, 92, 116)])
    stars = rand(seed).random((h, w))
    img[(stars > 0.9955) & (yy < h * 0.5)] = (196, 206, 224)
    img[(stars < 0.004) & (yy < h * 0.55)] = (104, 112, 150)
    d = np.hypot(xx - mx, yy - my)
    img += (np.clip(1 - (d - r) / (r * 1.5), 0, 1) ** 2)[..., None] * np.array((62, 66, 74))
    # 月亮: 灰白、有月海和隕石坑, 右下比較暗
    sea = fbm(w, h, r * 0.7, r * 0.6, seed + 20)
    lum = 0.80 + (sea - 0.5) * 0.9 - np.clip((xx - mx + (yy - my) * 1.2) / (r * 2.6), -0.2, 0.5) * 0.55
    rr = rand(seed + 30)
    for _ in range(int(r * 0.6)):
        a, q, s = rr.uniform(0, 6.28), r * rr.uniform(0.1, 0.92) ** 0.6, max(1.0, r * rr.uniform(0.025, 0.11))
        dx, dy = xx - (mx + np.cos(a) * q), yy - (my + np.sin(a) * q)
        e = np.hypot(dx, dy)
        lum += np.where(e < s, -0.10, 0) + np.where((abs(e - s) < 0.8) & (dx + dy > 0), 0.13, 0)
    face = ramp(np.floor(np.clip(lum + (BAYER[yy % 4, xx % 4] - 0.5) * 0.06, 0, 1) * 9) / 9, [(74, 78, 98), (116, 120, 134), (164, 164, 162), (206, 202, 186), (236, 230, 208)])
    put(img, d <= r, face)
    # 橫過月亮的薄雲
    band = fbm(w, h, w * 0.34, h * 0.055, seed + 5)
    veil = np.clip((band - 0.52) * 4.2, 0, 1)
    tone = ramp(np.clip(1 - d / (r * 2.4), 0, 1), [(30, 30, 56), (64, 64, 92), (112, 108, 124)])
    put(img, np.floor(veil * 5 + BAYER[yy % 4, xx % 4] * 0.9) / 5 * 0.72, tone)
    return img


def range_(img, base, tall, color, seed, sharp=1.0, moon=None):  # 一排山: base 平均多高的地方, tall 起伏多大
    h, w = img.shape[:2]
    line = noise(w, 1, w * 0.26, 1, seed)[0] * 0.6 + noise(w, 1, w * 0.09, 1, seed + 1)[0] * 0.28 + noise(w, 1, w * 0.035, 1, seed + 2)[0] * 0.12 * sharp
    top = base - (line - 0.35) * tall
    yy, xx = np.mgrid[0:h, 0:w]
    body = yy >= top[None, :]
    deep = np.clip((yy - top[None, :]) / (h * 0.2), 0, 1)
    c = np.array(color, float) * (1.0 + (fbm(w, h, 9, 5, seed + 3) - 0.5)[..., None] * 0.35)
    c = c + (np.array((92, 84, 108)) - c) * (deep[..., None] * 0.55)  # 山腳有霧
    put(img, body, c)
    edge = body & (yy < top[None, :] + 1.2)
    lit = np.gradient(top)
    side = lit if moon is None else np.where(xx[0] < moon[0], -lit, lit)
    put(img, edge * np.clip(0.35 + side, 0, 0.8)[None, :], (156, 158, 176))
    return top


# ---- 巨獸和戰車的剪影 (單位: 100 寬, y 往上) ----
def shape(k, w, h, ox, ground, draw):  # draw(d, p): p 把單位座標變成放大後的點
    m = Image.new("L", (w * FINE, h * FINE))
    draw(ImageDraw.Draw(m), lambda x, y: ((ox + x * k) * FINE, (ground - y * k) * FINE))
    return np.asarray(m.resize((w, h), Image.BOX)) > 118


def poly(d, p, pts):
    d.polygon([p(*q) for q in pts], fill=255)


def box(d, p, x0, y0, x1, y1):
    a, b = p(x0, y1), p(x1, y0)
    d.rectangle((a[0], a[1], b[0], b[1]), fill=255)


HUMP = [(57.5, 19), (58.5, 26), (62, 30.5), (68, 33), (74, 37.5), (80, 41.5), (86, 41.5), (91, 38), (95, 32.5), (98, 30.5), (102, 31), (106, 28.5), (109.5, 24), (111.5, 18.5), (111, 14), (107.5, 12), (103.5, 13), (100.5, 15.5), (97, 16.5), (94, 13), (90, 11), (80, 12.5), (70, 13.5), (62, 14)]


def beast(d, p):  # 肩膀很高、頭壓得很低的大傢伙; 毛一撮一撮往下掛
    r = rand(4)
    poly(d, p, HUMP)
    for a, b in zip(HUMP[1:9], HUMP[2:10]):  # 背上豎起來的毛
        for t in (0.0, 0.5):
            x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
            s = r.uniform(1.2, 2.8)
            poly(d, p, [(x - 1.8, y - 1.6), (x - s * 0.9, y + s), (x + 1.4, y - 1.0)])
    for x in np.arange(62, 96, 2.6):  # 肚子和胸口垂下來的長毛
        s = r.uniform(1.5, 4.0) + (2.5 if x > 86 else 0)
        poly(d, p, [(x - 1.6, 13.5), (x + 1.6, 13.5), (x - 0.4, 13 - s)])
    for x in np.arange(99, 108, 2.4):  # 下巴的毛
        poly(d, p, [(x - 1.2, 14.5), (x + 1.2, 14.0), (x - 0.8, 14 - r.uniform(1.5, 3.5))])


def legs(d, p, far=False):
    if far:
        poly(d, p, [(69, 15), (76, 15), (76, 7), (78, 1.5), (78.5, 0.4), (71.5, 0.4), (71, 6)])
        poly(d, p, [(92, 15), (98, 16), (99.5, 8), (103, 2), (103.5, 0.4), (96.5, 0.4), (94.5, 7)])
        return
    poly(d, p, [(58, 20), (68, 17), (67, 10), (65, 6), (66, 1.6), (66.5, 0), (58.5, 0), (58.6, 5), (57.4, 11)])
    poly(d, p, [(82, 17), (92, 15), (90.6, 7), (91.4, 1.6), (92, 0), (83.4, 0), (83.6, 7)])


def wagon(d, p):
    box(d, p, 3, 8, 50, 10)  # 車底
    box(d, p, 4, 10, 49, 17.5)
    for x in (3.4, 11.4, 19.4, 27.4, 35.4, 43.4, 48.6):  # 柱子高出欄杆
        box(d, p, x - 0.7, 8, x + 0.7, 20.6)
    box(d, p, 3, 18.6, 49.6, 19.4)
    # 後面的瞭望塔
    box(d, p, 7.5, 17, 17.5, 33)
    box(d, p, 5.6, 31, 19.4, 33.4)
    for x in (6.2, 9.6, 13.0, 16.4):
        box(d, p, x - 0.2, 33, x + 1.9, 35.4)
    box(d, p, 8.2, 35, 9.2, 40)
    box(d, p, 15.8, 35, 16.8, 40)
    poly(d, p, [(4.6, 39.4), (12.5, 48), (20.4, 39.4)])
    box(d, p, 12.0, 47, 13.0, 54)
    poly(d, p, [(12.6, 54), (4.6, 52.6), (6.6, 51), (4.0, 49.6), (12.6, 49.4)])  # 旗子
    # 中間的帆布篷
    poly(d, p, [(20.5, 17), (20.5, 24), (22.5, 27.4), (26, 28.6), (29.5, 27.4), (31.5, 24), (31.5, 17)])
    # 前面的弩砲塔
    box(d, p, 35, 17, 45, 28)
    box(d, p, 33.6, 26.4, 46.4, 28.8)
    for x in (34.0, 37.6, 41.2, 44.4):
        box(d, p, x, 28, x + 1.9, 31)
    poly(d, p, [(37, 31), (50.5, 35.4), (50.8, 34.4), (39, 29.4)])
    poly(d, p, [(46.2, 38.6), (47.4, 38.4), (48.8, 29.6), (47.6, 29.4)])
    # 車轅
    poly(d, p, [(49, 11.4), (62, 19.0), (62, 17.4), (49, 9.4)])
    poly(d, p, [(49, 9.6), (60, 11.6), (60, 10.2), (49, 8.2)])
    box(d, p, -0.6, 13, 4, 13.8)  # 車尾掛燈的桿子
    for q in WHEELS:
        c = p(q[0], q[1])
        s = q[1] * (p(1, 0)[0] - p(0, 0)[0])
        d.ellipse((c[0] - s, c[1] - s, c[0] + s, c[1] + s), fill=255)


WHEELS = [(10, 6.0), (26, 6.0), (42, 6.0)]
LAMPS = [(-0.4, 11.2, 1.0), (12.5, 36.6, 1.25), (40, 23, 0.8), (26, 21.5, 0.8), (50.4, 15.5, 0.8)]  # 車尾、瞭望塔裡、砲塔的窗、帆布裡透出來的光、車頭


def train(img, k, ox, ground, moon, seed=9):  # 整隊畫上去; k: 一單位幾格。地面 ground 是輪子和腳踩的那一格
    h, w = img.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w]
    far = shape(k, w, h, ox, ground - 1, lambda d, p: legs(d, p, True))
    put(img, far, (24, 22, 38))
    body = shape(k, w, h, ox, ground, lambda d, p: (beast(d, p), legs(d, p)))
    cart = shape(k, w, h, ox, ground, wagon)
    fur = noise(w, h, 1.6, 5.0, seed) * 0.6 + noise(w, h, 5, 9, seed + 1) * 0.4
    lift = np.clip((ground - yy) / (46.0 * k), 0, 1)  # 越高越吃到月光
    put(img, body, ramp(np.floor((0.10 + fur * 0.55 * (0.45 + lift)) * 8) / 8, [(10, 9, 18), (22, 20, 34), (42, 38, 52), (70, 64, 74)]))
    plank = ((yy - ground) % max(3, round(2.6 * k)) == 0) | (noise(w, h, 7, 2, seed + 4) > 0.72)
    put(img, cart, np.where(plank[..., None], (18, 13, 19), (38, 27, 30)))
    whole = body | cart
    # 塔窗、輪輻
    for q in WHEELS:
        cx, cy, s = ox + q[0] * k, ground - q[1] * k, q[1] * k
        d = np.hypot(xx - cx, yy - cy)
        a = np.arctan2(yy - cy, xx - cx)
        put(img, (d < s * 0.74) & (d > s * 0.24) & (abs(np.sin(a * 3)) > 0.42), (62, 58, 82))
        put(img, (d <= s) & (d > s * 0.74), (30, 21, 24))
        put(img, (d <= s) & (d > s - 1.1) & (yy < cy) , (92, 78, 78))
    # 月光從背後勾出來的邊
    soft = np.asarray(Image.fromarray((whole * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(max(1.0, 1.5 * k))), float) / 255
    gy, gx = np.gradient(soft)
    n = np.hypot(gx, gy) + 1e-6
    tx, ty = moon[0] - xx, moon[1] - yy
    tl = np.hypot(tx, ty) + 1e-6
    facing = -(gx * tx + gy * ty) / (n * tl)
    up = np.roll(whole, 1, 0)
    rim = whole & ~(up & np.roll(whole, 1, 1) & np.roll(whole, -1, 1))
    # 背上和車頂的青苔
    under = whole & np.roll(up, 0, 0) & ~np.roll(whole, 3, 0)
    put(img, (under & (noise(w, h, 4, 3, seed + 7) > 0.62)) * 0.7, (62, 82, 46))
    put(img, (whole & (noise(w, h, 3, 3, seed + 8) > 0.80) & (lift > 0.25)) * 0.55, (50, 66, 44))
    put(img, rim * np.clip(0.10 + facing * 0.95, 0.0, 0.95), (190, 202, 214))
    inner = whole & ~rim & (np.roll(rim, 1, 0) | np.roll(rim, 1, 1) | np.roll(rim, -1, 1))
    put(img, inner * np.clip(facing * 0.42, 0.0, 0.42), (126, 140, 160))
    ex, ey = round(ox + 105 * k), round(ground - 23.6 * k)  # 一點眼睛的光
    img[ey:ey + max(1, round(0.7 * k)), ex:ex + max(1, round(1.3 * k))] = (226, 150, 74)
    for x, y, s in LAMPS:
        px, py = ox + x * k, ground - y * k
        glow(img, px, py, 13 * k * s, (150, 84, 28), 0.85)
        t = max(1, round(1.5 * k * s))
        x0, y0 = round(px - t / 2), round(py - t / 2)
        img[y0:y0 + t + (1 if k > 0.8 else 0), x0:x0 + t] = (255, 206, 116)
        if t > 2:
            img[y0 + 1:y0 + t, x0 + 1:x0 + t - 1] = (255, 240, 190)
    return whole


# ---- 前景 ----
def ridge(img, top, seed, moon):  # 腳下的山脊: 深色的岩石, 上緣一點草和月光
    h, w = img.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w]
    body = yy >= top[None, :]
    deep = (yy - top[None, :])
    rock = noise(w, h, 7, 3.4, seed) * 0.6 + noise(w, h, 2.4, 1.8, seed + 1) * 0.4
    c = ramp(np.clip(rock * 0.95 - deep / (h * 0.42), 0, 1), [(9, 8, 16), (20, 17, 29), (42, 37, 50), (72, 64, 74)])
    put(img, body, c)
    near = np.clip(1 - abs(xx - moon[0]) / (w * 0.62), 0.12, 1)
    put(img, (body & (deep < 1.0)) * near * 0.85, (128, 132, 128))
    put(img, (body & (deep >= 1.0) & (deep < 2.4) & (noise(w, h, 3, 2, seed + 2) > 0.45)) * 0.8, (62, 78, 46))


def tide(img, base, seed, k=1.0, eyes=9):  # 黑潮: 從下面湧上來的黑浪, 浪頭是一根根結晶, 裡面有眼睛
    h, w = img.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w]
    r = rand(seed)
    for layer, (dy, tone, rim) in enumerate(((0, (28, 20, 48), (96, 70, 142)), (6 * k, (15, 11, 28), (72, 190, 178)))):
        line = base + dy + (noise(w, 1, w * 0.2, 1, seed + layer)[0] - 0.5) * 11 * k
        m = Image.new("L", (w * FINE, h * FINE))
        d = ImageDraw.Draw(m)
        d.polygon([(0, h * FINE)] + [(x * FINE, line[x] * FINE) for x in range(w)] + [(w * FINE, h * FINE)], fill=255)
        x = -3.0
        while x < w + 3:
            i = int(np.clip(x, 0, w - 1))
            tall, wide = r.uniform(5, 16) * k * (1.0 if layer else 1.2), r.uniform(2.4, 4.6) * k
            lean = r.uniform(-0.45, 0.45) * tall
            y = line[i] + 3 * k
            d.polygon([(q[0] * FINE, q[1] * FINE) for q in ((x - wide, y), (x + lean - wide * 0.25, y - tall * 0.82), (x + lean, y - tall), (x + wide, y))], fill=255)
            x += r.uniform(4.5, 11.0) * k
        body = np.asarray(m.resize((w, h), Image.BOX)) > 118
        vein = noise(w, h, 5 * k, 7 * k, seed + 40 + layer)
        put(img, body, np.array(tone) * (0.55 + vein[..., None] * 0.9))
        edge = body & ~np.roll(body, 1, 0)
        side = body & ~np.roll(body, 1, 1)
        put(img, (edge | side) * 0.62, rim)
        put(img, (body & ~side & np.roll(side, 1, 1)) * 0.3, rim)
        if k < 1.5:  # 大張的線太長, 像一團亂線
            put(img, (body & (abs(vein - 0.5) < 0.018)) * 0.5, rim)
    for _ in range(eyes):  # 成對的小眼睛
        x, y = int(r.uniform(0.05, 0.93) * w), int(r.uniform(base + 9 * k, h - 4 * k))
        glow(img, x + 1.5, y, 6 * k, (20, 78, 74), 0.7)
        s = max(1, round(k * 0.9))
        for q in (x, x + s + max(2, round(2 * k))):
            img[y:y + s, q:q + s] = (150, 250, 226)


def vignette(img, power=0.55):
    h, w = img.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w]
    d = np.hypot((xx - w / 2) / (w / 2), (yy - h / 2) / (h / 2))
    img *= (1 - np.clip(d - 0.72, 0, 1) * power)[..., None]


def frame(im, scale=8, radius=17):  # 圓角加一圈暗銅的邊
    w, h = im.size
    m = Image.new("L", (w, h))
    ImageDraw.Draw(m).rounded_rectangle((1, 1, w - 2, h - 2), radius, fill=255)
    out = im.convert("RGBA")
    d = ImageDraw.Draw(out)
    for k, c in enumerate(((26, 17, 18), (150, 108, 62), (92, 62, 40), (30, 20, 24))):
        d.rounded_rectangle((1 + k, 1 + k, w - 2 - k, h - 2 - k), radius - k, outline=c + (255,))
    out.putalpha(m)
    return out.resize((w * scale, h * scale), Image.NEAREST)


# ---- 圖示的三個版本 ----
def road():  # A: 走在山脊上, 背後一輪大月亮, 黑潮在腳下
    n, moon = 128, (69, 47, 39)
    img = night(n, n, moon)
    range_(img, 84, 30, (58, 56, 84), 3, moon=moon)
    range_(img, 90, 22, (38, 36, 60), 8, moon=moon)
    top = 91.0 + (noise(n, 1, 30, 1, 5)[0] - 0.5) * 3 + np.linspace(1.0, -1.0, n)
    train(img, 0.96, 10, 92, moon)
    ridge(img, top, 6, moon)
    tide(img, 107, 12)
    vignette(img)
    return img


def hunted():  # B: 從黑潮裡往上看, 遠遠的一盞燈還在走
    n, moon = 128, (64, 45, 44)
    img = night(n, n, moon, seed=3)
    range_(img, 82, 26, (56, 54, 82), 21, moon=moon)
    x = np.arange(n)
    top = 76 + np.abs(x - 64) ** 1.35 * 0.05 + (noise(n, 1, 14, 1, 15)[0] - 0.5) * 4
    train(img, 0.60, 30, 77, moon)
    ridge(img, top, 16, moon)
    tide(img, 100, 19, 1.7, 7)
    vignette(img, 0.7)
    return img


def coin():  # C: 蝕刻的銅牌, 中間是月下的剪影
    n = 128
    yy, xx = np.mgrid[0:n, 0:n]
    d = np.hypot(xx - 63.5, yy - 63.5)
    a = np.arctan2(yy - 63.5, xx - 63.5)
    img = np.zeros((n, n, 3)) + (17, 14, 24)
    light = -(np.cos(a) + np.sin(a)) * 0.35
    wear = fbm(n, n, 12, 12, 50)
    for r0, r1, flip in ((58, 62, 1), (54, 58, -1), (47, 50, 1), (45, 47, -1)):
        t = 0.45 + light * flip + (wear - 0.5) * 0.7
        put(img, (d <= r1) & (d > r0), ramp(t, [(38, 24, 20), (86, 56, 34), (146, 104, 56), (206, 164, 94), (244, 216, 150)]))
    t = 0.34 + (wear - 0.5) * 0.8
    put(img, (d <= 54) & (d > 50), ramp(t, [(28, 19, 19), (70, 46, 32), (116, 82, 48)]))
    for k in range(36):  # 邊上的刻痕
        q = k / 36 * 6.283
        cx, cy = 63.5 + np.cos(q) * 52, 63.5 + np.sin(q) * 52
        put(img, np.hypot(xx - cx, yy - cy) < 1.2, (22, 14, 16) if k % 3 else (214, 172, 100))
    moon = (68, 52, 27)
    inner = night(n, n, moon, seed=5, horizon=0.66)
    range_(inner, 78, 22, (50, 48, 76), 31, moon=moon)
    train(inner, 0.72, 23, 82, moon)
    ridge(inner, 81.0 + (noise(n, 1, 20, 1, 35)[0] - 0.5) * 3, 36, moon)
    tide(inner, 91, 33, 0.8, 6)
    put(img, d <= 45, inner)
    return img


BLOCK = [(56, 0), (56, 22), (61, 30), (71, 35), (79, 43), (87, 42), (94, 34), (104, 32), (112, 23), (113, 13), (105, 11), (99, 14), (96, 10), (96, 0), (84, 0), (83, 8), (70, 8), (69, 0)]  # 小尺寸的巨獸: 腿粗、肚子低, 縮小才不會像一棵樹
SPIKES = [3.5, 1.0, 5.0, 0.5, 2.5, 4.0, 0.0, 3.0, 1.5, 5.5, 1.0, 3.5, 0.5, 4.5, 2.0, 3.0]


def small(n):  # 小圖示: 只留月亮、一團剪影、兩點燈火、黑潮
    k = n / 32.0
    img = np.zeros((n, n, 3))
    yy, xx = np.mgrid[0:n, 0:n] + 0.5
    img[:] = ramp(yy / n, [(24, 26, 56), (46, 48, 84), (78, 72, 104)])
    d = np.hypot(xx - 17 * k, yy - 12.5 * k)
    put(img, np.clip(1 - (d - 11 * k) / (7 * k), 0, 1) * 0.5, (120, 122, 140))
    put(img, d <= 10.6 * k, (232, 226, 204))
    if n >= 32:
        put(img, (d <= 10.6 * k) & (noise(n, n, 5 * k, 4 * k, 3) > 0.62), (196, 190, 178))
    body = shape(k * 0.258, n, n, 1.8 * k, 24.0 * k, lambda q, p: (poly(q, p, BLOCK), small_wagon(q, p)))
    put(img, body, (16, 13, 24))
    put(img, (body & ~np.roll(body, 1, 0)) * (0.55 if n >= 32 else 0.3), (128, 134, 150))
    put(img, yy > 24 * k, (20, 15, 30))
    wave = 30.0 * k - np.interp(xx, np.arange(16) * n / 15.0, np.array(SPIKES) * k * 0.95)
    put(img, yy > wave, (9, 7, 16))
    put(img, (yy > wave) & (yy <= wave + max(1.0, 0.8 * k)), (70, 150, 146) if n >= 24 else (62, 108, 116))
    for x, y in ((12.5, 25.0), (40.0, 14.0)):
        px, py, s = int(round((1.8 + x * 0.258) * k)), int(round((24.0 - y * 0.258) * k)), max(1, round(1.5 * k))
        glow(img, px + s / 2, py + s / 2, 4.2 * k, (150, 84, 28), 0.8)
        img[py:py + s, px:px + s] = (255, 200, 104)
    m = Image.new("L", (n * 8, n * 8))
    ImageDraw.Draw(m).rounded_rectangle((0, 0, n * 8 - 1, n * 8 - 1), int(n * 8 * 0.15), fill=255)
    out = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8), "RGB").convert("RGBA")
    out.putalpha(m.resize((n, n), Image.BOX))
    return out


def small_wagon(d, p):  # 小尺寸的戰車: 零件少、粗
    box(d, p, 1, 7, 52, 19)
    box(d, p, 6, 17, 19, 36)
    poly(d, p, [(2.5, 35), (12.5, 48), (22.5, 35)])
    box(d, p, 34, 17, 47, 30)
    box(d, p, 50, 11, 62, 16)
    for x in (11, 40):
        c, s = p(x, 7), 7 * (p(1, 0)[0] - p(0, 0)[0])
        d.ellipse((c[0] - s, c[1] - s, c[0] + s, c[1] + s), fill=255)


# ---- 標題字 ----
def title(px=4, gap=7):  # 遊戲字型 12 點, 一點放大成 px 格, 刻成暗金的金屬: 上亮下暗、斜邊、鏽、刮痕, 底下長出黑潮的結晶
    font = ImageFont.truetype(FONT, 12)
    glyphs = []
    for c in "暗潮紀元":
        m = Image.new("L", (14, 14))
        ImageDraw.Draw(m).text((0, 0), c, font=font, fill=255)
        a = np.asarray(m) > 127
        ys, xs = np.nonzero(a)
        glyphs.append(np.kron(a[1:14, xs.min():xs.max() + 1], np.ones((px, px), bool)))
    pad = 9
    w = sum(g.shape[1] for g in glyphs) + gap * 3 + pad * 2
    h = glyphs[0].shape[0] + pad * 2
    m = np.zeros((h, w), bool)
    x = pad
    for g in glyphs:
        m[pad:pad + g.shape[0], x:x + g.shape[1]] = g
        x += g.shape[1] + gap
    # 轉角磨掉一格, 不要像一塊塊積木
    nb = lambda dx, dy: np.roll(np.roll(m, dx, 1), dy, 0)
    corner = sum((~nb(dx, 0) & ~nb(0, dy) & nb(-dx, 0) & nb(0, -dy)).astype(int) for dx in (1, -1) for dy in (1, -1))
    m &= ~(corner > 0)
    ys, xs = np.nonzero(m)
    yy, xx = np.mgrid[0:h, 0:w]
    t = 1 - (yy - ys.min()) / (ys.max() - ys.min())
    wear = fbm(w, h, 11, 7, 60)
    v = 0.30 + t * 0.42 + (wear - 0.5) * 0.55 + (BAYER[yy % 4, xx % 4] - 0.5) * 0.08
    up, left, down, right = np.roll(m, 1, 0), np.roll(m, 1, 1), np.roll(m, -1, 0), np.roll(m, -1, 1)
    v = np.where(m & ~up, v + 0.34, v)
    v = np.where(m & ~left, v + 0.16, v)
    v = np.where(m & ~down, v - 0.34, v)
    v = np.where(m & ~right, v - 0.20, v)
    etch = m & up & down & left & right & (noise(w, h, 9, 1.4, 61) > 0.80)  # 橫的刮痕
    v = np.where(etch, v - 0.22, v)
    gold = ramp(np.floor(np.clip(v, 0, 1) * 10) / 10, [(44, 27, 24), (86, 54, 34), (138, 94, 48), (190, 144, 76), (232, 196, 120), (255, 240, 196)])
    moss = m & (noise(w, h, 6, 5, 62) > 0.70) & (t < 0.6)
    gold = np.where(moss[..., None], gold * 0.45 + np.array((52, 78, 52)) * 0.62, gold)
    out = np.zeros((h, w, 4))
    halo = np.zeros((h, w), bool)
    for dx in range(-2, 3):
        for dy in range(-2, 4):
            if abs(dx) + abs(dy) < 5:
                halo |= np.roll(np.roll(m, dx, 1), dy, 0)
    out[halo] = (12, 9, 18, 255)
    r = rand(63)  # 底下的結晶
    d_im = Image.new("RGBA", (w, h))
    d = ImageDraw.Draw(d_im)
    for _ in range(15):
        x0 = int(r.uniform(pad, w - pad))
        y0 = ys.max() + 3
        tall, lean, half = r.uniform(6, 15), r.uniform(-4, 4), r.uniform(2, 3.6)
        d.polygon([(x0 - half, y0), (x0 + lean, y0 - tall), (x0 + half, y0)], fill=(30, 22, 50, 255))
        d.line((x0 - half, y0, x0 + lean, y0 - tall), fill=(84, 196, 184, 255) if r.random() < 0.4 else (104, 78, 150, 255))
    im = Image.fromarray(out.astype(np.uint8), "RGBA")
    face = np.dstack([np.clip(gold, 0, 255), m * 255]).astype(np.uint8)
    im.alpha_composite(d_im)  # 結晶在字的後面
    im.alpha_composite(Image.fromarray(face, "RGBA"))
    return im


def splash():
    w, h = 640, 400
    moon = (356, 128, 96)
    img = night(w, h, moon, seed=2, horizon=0.66)
    range_(img, 226, 92, (58, 56, 84), 41, moon=moon)
    range_(img, 244, 60, (38, 36, 60), 47, moon=moon)
    top = 240.0 + (noise(w, 1, 90, 1, 45)[0] - 0.5) * 12 + (noise(w, 1, 16, 1, 46)[0] - 0.5) * 3
    flat = np.clip(np.minimum(np.arange(w) - 150, 510 - np.arange(w)) / 60.0, 0, 1)  # 車隊走的這一段比較平
    top += (240 - top) * flat * 0.85
    train(img, 2.3, 190, 241, moon)
    ridge(img, top, 48, moon)
    tide(img, 296, 52, 2.0, 16)
    yy, xx = np.mgrid[0:h, 0:w]
    near = np.minimum(np.minimum(xx, w - 1 - xx) / 110.0, np.minimum(yy, h - 1 - yy) / 62.0)
    keep = np.floor(np.clip(near, 0, 1) ** 0.8 * 12 + BAYER[yy % 4, xx % 4] * 0.9) / 12
    keep *= 1 - np.clip((yy - 292) / 46.0, 0, 0.72)  # 標題後面暗下來
    img = np.array(BG) + (img - np.array(BG)) * np.clip(keep, 0, 1)[..., None]
    im = finish(img, 200).convert("RGBA")
    a = np.asarray(im).copy()
    a[near <= 0.02] = BG + (255,)
    im = Image.fromarray(a, "RGBA")
    t = title()
    im.alpha_composite(t, ((w - t.width) // 2, 318))
    a = np.asarray(im).copy()
    for edge in (a[0], a[-1], a[:, 0], a[:, -1]):
        edge[:] = BG + (255,)
    return Image.fromarray(a, "RGBA").convert("RGB").resize((w * 2, h * 2), Image.NEAREST)


if len(sys.argv) > 1:
    for name, make in (("a", road), ("b", hunted), ("c", coin)):
        frame(finish(make())).save(os.path.join(sys.argv[1], "ui_icon_%s.png" % name))
else:
    big = frame(finish(road()))
    big.save(os.path.join(HERE, "icon.png"), optimize=True)
    sizes = [small(n) for n in (16, 20, 24, 32, 40, 48)] + [big.resize((n, n), Image.BOX) for n in (64, 128)] + [big.resize((256, 256), Image.BOX)]
    sizes[-1].save(os.path.join(HERE, "icon.ico"), format="ICO", sizes=[i.size for i in sizes], append_images=sizes[:-1])
    title().save(os.path.join(HERE, "title.png"), optimize=True)
    splash().save(os.path.join(HERE, "splash.png"), optimize=True)
