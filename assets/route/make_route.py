# 遠征路線圖的羊皮紙和小圖 (view/routemap.gd 用)。一格 = 畫面上 2 個單位, 遊戲裡放大 2 倍畫。
# 用法: python assets/route/make_route.py   (小圖從 assets/v2、assets/town_hub、assets/voxel 縮小、染成墨水的顏色)
import math, os, re
import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ART = os.path.dirname(HERE)
rng = np.random.default_rng(7)
INK = (58, 38, 26)
PAPER = np.array([(120, 86, 52), (150, 113, 70), (176, 138, 88), (196, 160, 106), (210, 177, 122), (221, 191, 138), (230, 204, 154)], float)
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0


def noise(w, h, cell):  # 平滑的雜訊, 0 到 1
    g = rng.random((h // cell + 3, w // cell + 3))
    y, x = np.mgrid[0:h, 0:w] / cell
    j, i = y.astype(int), x.astype(int)
    fy, fx = y - j, x - i
    fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    return (g[j, i] * (1 - fx) + g[j, i + 1] * fx) * (1 - fy) + (g[j + 1, i] * (1 - fx) + g[j + 1, i + 1] * fx) * fy


def cloud(w, h, cells=(48, 22, 9, 4), weights=(0.42, 0.28, 0.18, 0.12)):
    return sum(noise(w, h, c) * k for c, k in zip(cells, weights))


def ragged(w, h):  # 撕過的邊: 每一邊往內 1 到 5 格
    mask = np.ones((h, w), bool)
    y, x = np.mgrid[0:h, 0:w]
    for along, across, n in ((x, y, w), (x, h - 1 - y, w), (y, x, h), (y, w - 1 - x, h)):
        edge = 1.2 + 2.4 * noise(n, 1, 11)[0] + 1.6 * noise(n, 1, 3)[0]
        for _ in range(max(2, n // 130)):  # 幾個比較大的缺口
            at, deep, wide = rng.integers(20, n - 20), rng.uniform(3, 6), rng.uniform(3, 7)
            edge = np.maximum(edge, deep - abs(np.arange(n) - at) * deep / wide)
        mask &= across >= edge[along]
    return mask


def parchment(w, h, name):
    y, x = np.mgrid[0:h, 0:w]
    near = np.minimum(np.minimum(x, w - 1 - x), np.minimum(y, h - 1 - y))
    v = 0.44 + cloud(w, h) * 0.62
    v -= np.clip(1 - near / 26.0, 0, 1) ** 1.6 * (0.42 + 0.3 * noise(w, h, 14))  # 邊緣燒黃
    for at in (w / 3.0, w * 2 / 3.0):  # 摺痕: 一條亮、旁邊一條暗
        line = np.round(at + (noise(1, h, 30)[:, 0] - 0.5) * 3)
        v += (x == line[:, None]) * 0.10 - (x == line[:, None] + 1) * 0.13
    line = np.round(h / 2.0 + (noise(w, 1, 30)[0] - 0.5) * 3)
    v += (y == line[None, :]) * 0.08 - (y == line[None, :] + 1) * 0.11
    for cx, cy, r in ((w * 0.27, h * 0.83, 15), (w * 0.71, h * 0.13, 11)):  # 杯子的水漬
        d = np.hypot(x - cx, y - cy) + noise(w, h, 7) * 2
        v -= np.where(abs(d - r) < 1.1, 0.13, 0) + np.where(d < r, 0.03, 0)
    fiber = rng.random((h, w))
    v += np.where(fiber > 0.985, 0.09, 0) - np.where(fiber < 0.012, 0.12, 0)
    v = np.clip(v, 0, 0.999) * (len(PAPER) - 1)
    step = np.clip((v + (BAYER[y % 4, x % 4] - 0.5) * 0.55).round().astype(int), 0, len(PAPER) - 1)
    rgb = PAPER[step]
    mask = ragged(w, h)
    inner = mask & np.roll(mask, 1, 0) & np.roll(mask, -1, 0) & np.roll(mask, 1, 1) & np.roll(mask, -1, 1)
    rgb[mask & ~inner] = (84, 56, 34)
    im = Image.fromarray(np.dstack([rgb, mask * 255]).astype(np.uint8), "RGBA").copy()
    border(im)
    im.save(os.path.join(HERE, name + ".png"), optimize=True)


def border(im):  # 雙線框、量尺一樣的黑白格、四個角的渦紋
    w, h = im.size
    d = ImageDraw.Draw(im)
    a, b = 7, 11
    d.rectangle((a, a, w - 1 - a, h - 1 - a), outline=INK)
    d.rectangle((b, b, w - 1 - b, h - 1 - b), outline=(112, 78, 48))
    for k in range(a + 7, w - a - 7, 12):
        for y in (a + 2, h - b + 1 - 1):
            d.rectangle((k, y, k + 5, y + 1), fill=(112, 70, 40))
    for k in range(a + 7, h - a - 7, 12):
        for x in (a + 2, w - b + 1 - 1):
            d.rectangle((x, k, x + 1, k + 5), fill=(112, 70, 40))
    curl = ["###########", "#.........#", "#.#######.#", "#.#.....#.#", "#.#.###.#.#", "#.#.#.#.#..", "#.#.#...#..", "#.#.#####..", "#.#........", "#.#######..", "###........"]
    for y, line in enumerate(curl):
        for x, c in enumerate(line):
            col = INK + (255,) if c == "#" else (201, 160, 92, 255)
            for px, py in ((a - 1 + x, a - 1 + y), (w - a - x, a - 1 + y), (a - 1 + x, h - a - y), (w - a - x, h - a - y)):
                im.putpixel((px, py), col)


def compass(im, cx, cy):
    d = ImageDraw.Draw(im)
    d.ellipse((cx - 14, cy - 14, cx + 14, cy + 14), outline=(120, 84, 52))
    d.ellipse((cx - 11, cy - 11, cx + 11, cy + 11), outline=(150, 110, 70))
    for k in range(4):  # 四個斜角的短針
        t = math.pi / 4 + k * math.pi / 2
        d.line((cx, cy, round(cx + 9 * math.cos(t)), round(cy + 9 * math.sin(t))), fill=(120, 84, 52))
    for dx, dy in ((0, -1), (1, 0), (0, 1), (-1, 0)):  # 主針: 一半亮一半暗
        n = 17 if dy == -1 else 14
        tip = (cx + dx * n, cy + dy * n)
        s1, s2 = (cx + dy * 3 + dx * 3, cy + dx * 3 + dy * 3), (cx - dy * 3 + dx * 3, cy - dx * 3 + dy * 3)
        d.polygon([(cx, cy), s1, tip], fill=(158, 44, 32) if dy == -1 else INK)
        d.polygon([(cx, cy), s2, tip], fill=(226, 196, 140))
        d.line([s2, tip], fill=INK)
    d.rectangle((cx - 1, cy - 1, cx + 1, cy + 1), fill=(201, 160, 92))
    for x, y in ((0, 0), (0, 1), (0, 2), (0, 3), (0, 4), (1, 1), (2, 2), (3, 3), (4, 0), (4, 1), (4, 2), (4, 3), (4, 4)):  # N
        im.putpixel((cx - 2 + x, cy - 24 + y), INK + (255,))


# ---- 小圖 ----
def art(path, box=None):
    im = Image.open(os.path.join(ART, path)).convert("RGBA")
    return im.crop(box) if box else im


def shrink(im, height=0, width=0):
    im = im.crop(im.getchannel("A").point(lambda v: 255 if v > 60 else 0).getbbox())
    k = height / im.height if height else width / im.width
    a = np.asarray(im, float) / 255
    a[..., :3] *= a[..., 3:]
    size = (max(1, round(im.width * k)), max(1, round(im.height * k)))
    small = np.dstack([np.asarray(Image.fromarray(a[..., c].astype(np.float32), "F").resize(size, Image.BOX)) for c in range(4)])
    small[..., :3] /= np.maximum(small[..., 3:], 0.01)
    small[..., 3] = small[..., 3] > 0.45
    return Image.fromarray((np.clip(small, 0, 1) * 255).astype(np.uint8), "RGBA")


def ink(im, keep=0.5, light=1.0, line=True):  # 染成墨水加淡彩: keep 留多少原本的顏色; line 外圍描一圈墨線
    a = np.asarray(im, float).copy()
    lum = (a[..., :3] @ [0.3, 0.59, 0.11]) / 255
    on = a[..., 3] > 0
    if on.any():
        lo, hi = np.percentile(lum[on], [4, 96])
        lum = np.clip((lum - lo) / max(hi - lo, 0.05), 0, 1)
    ramp = np.array([(52, 34, 26), (104, 72, 46), (160, 120, 76), (214, 182, 128), (240, 220, 176)], float)
    t = lum * 3.999
    i = np.clip(t.astype(int), 0, 3)
    sepia = ramp[i] + (ramp[i + 1] - ramp[i]) * (t - i)[..., None]
    a[..., :3] = np.clip((sepia * (1 - keep) + np.clip(a[..., :3] * 1.25 + 14, 0, 255) * keep) * light, 0, 255)
    a[..., :3] = (a[..., :3] / 14).round() * 14
    out = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")
    if not line:
        return out
    big = Image.new("RGBA", (out.width + 2, out.height + 2))
    m = Image.new("L", big.size)
    for dx, dy in ((0, 1), (2, 1), (1, 0), (1, 2)):
        m.paste(255, (dx, dy), out.getchannel("A"))
    big.paste(INK + (255,), (0, 0), m)
    big.alpha_composite(out, (1, 1))
    return big


def mount(w, h, seed, snow=False, fire=False, tone=(150, 128, 100)):  # 手繪的山: 左亮右暗, 右邊一條一條的陰影線
    r = np.random.default_rng(seed)
    im = Image.new("RGBA", (w, h))
    peak = int(w * r.uniform(0.4, 0.58))
    top = np.zeros(w)
    for x in range(w):
        t = (peak - x) / max(peak, 1) if x < peak else (x - peak) / max(w - 1 - peak, 1)
        top[x] = 1 + (h - 3) * t ** 0.86
    top += np.convolve(r.uniform(-1.6, 1.6, w + 2), [0.3, 0.4, 0.3], "valid")
    ridge = peak
    for y in range(h):
        ridge += r.choice([-1, 0, 1, 1]) if y % 2 else 0
        for x in range(w):
            if y < top[x]:
                continue
            c = np.array(tone, float) * (1.28 if x < ridge else 0.72)
            if x >= ridge and (x + y * 2) % 5 == 0:
                c *= 0.66
            if x < ridge and (x * 2 - y) % 11 == 0:
                c *= 0.86
            if snow and y < h * 0.36 + (x * 7 % 5) - 2:
                c = np.array((240, 232, 214)) if x < ridge else np.array((176, 166, 160))
            if y > h - 4:
                c = c * 0.75 + np.array((190, 154, 100)) * 0.35
            im.putpixel((x, y), tuple(int(min(255, v)) for v in c) + (255,))
        # 山腳慢慢散掉
    for x in range(w):
        for y in range(h - 3, h):
            if (x + y) % 2 and y >= h - 2:
                im.putpixel((x, y), (0, 0, 0, 0))
    for x in range(w):  # 山稜的墨線
        y = int(max(0, math.ceil(top[x])))
        for k in range(2 if x and abs(top[x] - top[x - 1]) > 1.2 else 1):
            if y + k < h - 1:
                im.putpixel((x, y + k), INK + (255,))
    if fire:
        for x in range(peak - 2, peak + 3):
            for y in range(int(top[x]), int(top[x]) + 3):
                im.putpixel((x, min(y, h - 1)), (226, 104, 40, 255) if y % 2 else (244, 176, 72, 255))
        for k in range(2, 11):
            if k % 3:
                im.putpixel((min(w - 1, peak + 1 + k // 4), min(h - 1, int(top[peak]) + k)), (206, 78, 34, 255))
    return im


def group(parts, size):  # 幾張小圖湊成一叢: [(圖, 左, 腳底)], 腳底低的畫在前面
    im = Image.new("RGBA", size)
    for p, x, y in sorted(parts, key=lambda q: q[2]):
        im.alpha_composite(p, (x, max(0, y - p.height)))
    return im.crop(im.getbbox())


def pool(w, h, tone, edge, seed):
    r = np.random.default_rng(seed)
    im = Image.new("RGBA", (w, h))
    y, x = np.mgrid[0:h, 0:w]
    t = np.arctan2((y - h / 2) * w / h, x - w / 2)
    rad = 0.8 + 0.12 * np.sin(t * 2 + r.uniform(0, 6)) + 0.08 * np.sin(t * 5 + r.uniform(0, 6))
    d = np.hypot((x - w / 2 + 0.5) / (w / 2), (y - h / 2 + 0.5) / (h / 2)) / rad
    for j in range(h):
        for i in range(w):
            if d[j, i] < 1:
                wave = j % 3 == 1 and (i + j * 5) % 9 < 4 and d[j, i] < 0.75
                c = edge if d[j, i] > 0.82 else tuple(min(255, v + 34) for v in tone) if wave else tone
                im.putpixel((i, j), c + (255,))
    return im


def wash(name, w, h, color, marks):  # 水彩暈開的一塊地: 中間實、邊緣一格一格散掉, 上面有那種地貌的小筆觸
    y, x = np.mgrid[0:h, 0:w]
    d = np.hypot((x - w / 2) / (w / 2), (y - h / 2) / (h / 2)) + (cloud(w, h, (26, 12, 5), (0.5, 0.3, 0.2)) - 0.5) * 0.9
    level = np.clip((1.0 - d) * 2.2, 0, 1)
    level = np.floor(level * 4 + BAYER[y % 4, x % 4]) / 4
    a = level * 150
    tone = np.array(color, float) + (noise(w, h, 9)[..., None] - 0.5) * 40
    im = np.dstack([np.clip(tone, 0, 255), a]).astype(np.uint8)
    out = Image.fromarray(im, "RGBA").copy()
    px = out.load()
    for _ in range(w * h // 95):
        i, j = int(rng.integers(6, w - 8)), int(rng.integers(5, h - 5))
        if level[j, i] < 0.75:
            continue
        marks(px, i, j)
    out.save(os.path.join(HERE, name + ".png"), optimize=True)


def dab(px, i, j, color, a=200):
    px[i, j] = color + (a,)


def grass(px, i, j):
    for dx, dy in ((0, 0), (0, -1), (2, 0), (3, -1)):
        dab(px, i + dx, j + dy, (84, 92, 40))


def reeds(px, i, j):
    for dx in range(5):
        dab(px, i + dx, j, (40, 78, 78))
    for dx in (1, 3):
        dab(px, i + dx, j - 1, (56, 92, 74))
        dab(px, i + dx, j - 2, (56, 92, 74))


def cracks(px, i, j):
    for k, (dx, dy) in enumerate(((0, 0), (1, 1), (2, 1), (3, 2), (4, 1), (2, 2), (2, 3))):
        dab(px, i + dx, j + dy, (196, 82, 40) if k % 5 == 2 else (70, 44, 44))


def mist(w, h, name):
    y, x = np.mgrid[0:h, 0:w]
    d = np.hypot((x - w / 2) / (w / 2), (y - h / 2) / (h / 2)) + (cloud(w, h, (30, 13, 6), (0.5, 0.3, 0.2)) - 0.5) * 1.1
    level = np.floor(np.clip((1 - d) * 1.8, 0, 1) * 4 + BAYER[y % 4, x % 4]) / 4
    shade = 214 + (cloud(w, h, (18, 8), (0.6, 0.4))[..., None] - 0.5) * 60
    rgb = np.clip(np.repeat(shade, 3, 2) + np.array([8, 0, -16]), 0, 255)
    Image.fromarray(np.dstack([rgb, level * 95]).astype(np.uint8), "RGBA").save(os.path.join(HERE, name + ".png"), optimize=True)


def bare(w, h, seed, tone):  # 枯樹: 一根歪的樹幹, 往兩邊分岔
    r = np.random.default_rng(seed)
    im = Image.new("RGBA", (w, h))
    d = ImageDraw.Draw(im)
    x, base = w // 2, h - 1
    fork = int(h * 0.55)
    d.line((x, base, x + 1, fork), fill=INK, width=2)
    im.putpixel((x, base - 1), tone + (255,))
    im.putpixel((x + 1, fork + 2), tone + (255,))
    d.line((x - 2, base, x + 3, base), fill=INK)
    for side, up in ((-1, 0.95), (1, 0.8), (-1, 0.45), (1, 0.35)):
        tip = (x + side * int(r.integers(w // 3, w // 2)), int(fork - fork * up + r.integers(0, 2)))
        mid = ((x + tip[0]) // 2 + side, (fork + tip[1]) // 2 + 1)
        d.line([(x, fork), mid, tip], fill=INK)
        d.line((mid[0], mid[1], mid[0] + side, max(0, mid[1] - 4)), fill=(96, 68, 48))
    return im


WAGON = [  # 地圖上代表戰車的小記號: 帆布篷、一座塔、兩個輪子
    "......r...........",
    ".....rrr..........",
    "......i...........",
    "....iiiii.........",
    "....ibbbi.iiiiii..",
    "....ibnbiiccccdii.",
    "...iibbbiccccccddi",
    "...iiiiiiccccccddi",
    "...ibbbbbbbbbbbbbi",
    "...innnnnnnnnnnnni",
    "..iiiiiiiiiiiiiiii",
    "....iwwi.....iwwi.",
    "...iwiiwi...iwiiwi",
    "...iwiiwi...iwiiwi",
    "....iwwi.....iwwi.",
]


def drawn(rows, colors):
    im = Image.new("RGBA", (len(rows[0]), len(rows)))
    for y, line in enumerate(rows):
        for x, c in enumerate(line):
            if c in colors:
                im.putpixel((x, y), colors[c] + (255,))
    return im


def main():
    parchment(330, 212, "paper_s")
    parchment(430, 212, "paper_l")
    wash("wash_plains", 128, 92, (150, 158, 78), grass)
    wash("wash_swamp", 128, 92, (92, 134, 118), reeds)
    wash("wash_ash", 128, 92, (146, 112, 116), cracks)
    mist(112, 76, "mist")

    oak = ink(shrink(art("v2/tree_l.png"), 15), 0.62)
    round_ = ink(shrink(art("v2/tree_round.png"), 14), 0.62)
    tall = ink(shrink(art("v2/tree_tall.png"), 14), 0.62)
    pine = ink(shrink(art("v2/tree_pine.png"), 17), 0.6)
    dead, dead2, bad = bare(15, 17, 1, (170, 134, 92)), bare(13, 14, 5, (170, 134, 92)), bare(15, 16, 9, (120, 90, 130))
    big = lambda n, h: ink(shrink(art("v2/%s.png" % n), h), 0.6)
    rock = ink(shrink(art("v2/rock_big.png"), 9), 0.4)
    frame = lambda n, w, h, k=0: art("v2/%s.png" % n, (w * k, 0, w * k + w, h))
    s = {}
    # 節點
    s["castle"] = ink(shrink(art("town_hub/hub_land.png", CASTLE), 31), 0.55, 1.05)
    s["森林"] = group([(big("tree_pine", 20), 0, 19), (big("tree_l", 17), 7, 23), (big("tree_round", 15), 20, 21), (big("tree_pine", 16), 17, 16), (big("tree_s", 11), 0, 24)], (46, 30))
    s["山谷"] = group([(mount(21, 21, 3, True), 0, 21), (mount(22, 24, 8, True), 13, 24), (big("ore_node", 8), 22, 25)], (46, 30))
    s["獵場"] = group([(ink(shrink(frame("enemy_armored", 64, 64), 20), 0.55, 1.1), 4, 23), (big("beast_bones", 8), 19, 26)], (46, 30))
    s["遺跡"] = group([(big("ruin_gatehouse", 23), 3, 24), (big("pillar_broken", 9), 23, 25), (rock, 0, 25)], (46, 30))
    s["採集地"] = group([(big("signpost", 17), 8, 21), (big("woodpile", 9), 16, 23), (big("stump", 7), 1, 23)], (46, 30))
    s["角獸王"] = ink(shrink(frame("boss_hornking", *BOSS["hornking"]), 36), 0.6, 1.1)
    s["深淵母巢"] = ink(shrink(frame("boss_broodmother", *BOSS["broodmother"]), 35), 0.6, 1.1)
    s["酸霧女王"] = ink(shrink(frame("boss_acidqueen", *BOSS["acidqueen"]), 38), 0.6, 1.1)
    s["空王"] = ink(shrink(frame("boss_hollowking", *BOSS["hollowking"]), 42), 0.6, 1.1)
    # 地貌
    s["oak"], s["round"], s["tall"], s["pine"], s["dead"], s["bad"], s["rock"] = oak, round_, tall, pine, dead, bad, rock
    s["grove"] = group([(oak, 0, 16), (round_, 11, 19), (tall, 22, 17)], (42, 24))
    s["pines"] = group([(pine, 0, 18), (pine, 9, 21), (pine, 17, 17)], (36, 26))
    s["swampwood"] = group([(dead, 0, 17), (pine, 10, 20), (bad, 20, 18)], (42, 26))
    s["burnt"] = group([(dead, 0, 17), (dead2, 13, 20), (rock, 20, 23)], (34, 24))
    s["mount1"], s["mount2"], s["mount3"] = mount(24, 17, 1), mount(30, 20, 2, True), mount(20, 13, 4)
    s["range"] = group([(mount(24, 17, 5), 0, 18), (mount(30, 22, 6, True), 14, 24), (mount(22, 15, 7), 34, 21)], (60, 28))
    s["volcano"] = mount(30, 21, 11, fire=True, tone=(118, 88, 88))
    s["ashhill"] = mount(22, 13, 12, tone=(124, 96, 94))
    s["lake"] = pool(38, 17, (104, 142, 150), (58, 82, 92), 1)
    s["bog"] = pool(30, 13, (74, 100, 92), (44, 58, 52), 2)
    s["lava"] = pool(20, 8, (214, 98, 44), (84, 46, 42), 3)
    s["house"] = ink(shrink(art("v2/house_small.png"), 11), 0.6)

    s["hut"] = ink(shrink(art("v2/ruin_hut.png"), 11), 0.5)
    dial = Image.new("RGBA", (60, 60))
    compass(dial, 30, 34)
    s["compass"] = dial.crop(dial.getbbox())
    s["wagon"] = drawn(WAGON, {"i": INK, "r": (178, 48, 34), "b": (156, 104, 58), "n": (112, 72, 42), "c": (238, 222, 184), "d": (196, 172, 130), "w": (190, 142, 84)})

    x = y = tall_ = 0
    sheet = Image.new("RGBA", (256, 256))
    rects = {}
    for k, im in sorted(s.items(), key=lambda q: -q[1].height):
        if x + im.width > 256:
            x, y, tall_ = 0, y + tall_ + 1, 0
        sheet.paste(im, (x, y))
        rects[k] = (x, y, im.width, im.height)
        x, tall_ = x + im.width + 1, max(tall_, im.height)
    sheet = sheet.crop((0, 0, 256, y + tall_))
    sheet.save(os.path.join(HERE, "stamps.png"), optimize=True)
    line = ("const STAMPS := {" + ", ".join('"%s": Rect2i(%d, %d, %d, %d)' % ((k,) + rects[k]) for k in s) + "}")
    code = os.path.join(os.path.dirname(ART), "view", "routemap.gd")  # 每張小圖在哪裡, 直接寫回程式
    text = open(code, encoding="utf8", newline="").read()
    open(code, "w", encoding="utf8", newline="").write(re.sub(r"const STAMPS := \{[^\r\n]*", lambda _: line, text))


CASTLE = (441, 40, 594, 129)
BOSS = {"hornking": (96, 96), "broodmother": (128, 128), "acidqueen": (96, 96), "hollowking": (92, 122)}
if __name__ == "__main__":
    main()
