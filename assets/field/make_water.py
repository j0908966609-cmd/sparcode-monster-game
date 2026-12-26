# 王國平原的河和湖 (view/ground.gd 用; 水面往下凹、倒影、燈的反光是 view/stage.gd 的 WATER 加上去的)
# 凱昀 12/26: 河不要只有一條線 -> 彎來彎去、有寬有窄、中間有小島; 有一階一階的落差 (小瀑布); 草、蘆葦、石頭貼著水邊長。湖少一點、大一點
# 用法 (在專案資料夾): python assets/field/make_water.py。一格 = 畫面 2 個像素, 在格子上畫好再放大 2 倍, 所以和其他東西一樣粗
#   plains_river_{0,1,2}.png  RIVER_W × RIVER_H, 從上流到下; 頭、尾、正中間 (橋搭在那裡) 河心都在 x = RIVER_W / 2, 上下接得起來
#   plains_lake_{0..4}.png    大小照 data.gd 的 LAKE_SIZES
#   *_glint.png               疊在水上的亮點, FRAMES 格左右排。只有瀑布每格不一樣 (會流); 水面的反光每格都一樣 (水面的光不要動)
import os, sys
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
W, H, FRAMES = 300, 1200, 4  # 格子 (畫面的一半)
LAKES = [(150, 96), (180, 116), (210, 126), (250, 150), (280, 166)]
hx = lambda s: np.array([[int(c[i:i + 2], 16) for i in (0, 2, 4)] for c in s.split()], float)
DEEP = hx('86a896 5f9088 487f84 366a7a 2b5870 234863 1c3b56')  # 水: 淺 -> 深
SOIL = hx('48352e 5b4530 6e523a 87653f')
LEAF = hx('3b4524 4f5a26 66702a 7f8636 9a9c48')
STONE = hx('3a3b45 5f6062 7d7c74 9c998a')
FOAM = hx('8fb8b8 bcd8d2 e2efe8')
REED = hx('48352e 75503a')

def noise(rng, shape, s, wrap=True):  # -1～1 的一塊一塊, 上下接得起來
    a = gaussian_filter(rng.standard_normal(shape), s, mode=('wrap', 'nearest') if wrap else 'nearest'); return a / np.abs(a).max()

class Pic:
    def __init__(s, wet, rng, wrap):
        s.wet, s.rng, s.wrap = wet, rng, wrap; s.h, s.w = wet.shape
        s.rgb = np.zeros((s.h, s.w, 3)); s.a = np.zeros((s.h, s.w), bool); s.fall = np.zeros((s.h, s.w), bool); s.gl = np.zeros((FRAMES, s.h, s.w, 4))
        big = np.vstack([wet] * 3) if wrap else np.pad(wet, ((s.h, s.h), (0, 0))); s.big = big
        s.into = edt(big)[s.h:2 * s.h]; s.off = edt(~big)[s.h:2 * s.h]; s.y, s.x = np.mgrid[0:s.h, 0:s.w]
    def dot(s, x, y, c):
        x, y = int(x), int(y) % s.h if s.wrap else int(y)
        if 0 <= x < s.w and 0 <= y < s.h: s.rgb[y, x] = c; s.a[y, x] = True; s.fall[y, x] = False; s.gl[:, y, x] = 0
    def ground(s):
        r = s.rng; n = noise(r, s.wet.shape, 5, s.wrap); f = noise(r, s.wet.shape, 1.2, s.wrap)
        bank = ~s.wet & (s.off < 3.2 + 3 * n + 1.6 * f); s.a |= bank  # 土岸窄窄的, 有寬有窄, 有些地方草直接長到水邊
        k = np.clip(np.floor(1.6 + 1.6 * f + (s.off < 1.5) * -.9 + .5 * n), 0, 3).astype(int); s.rgb[bank] = SOIL[k][bank]
        deep = noise(r, s.wet.shape, 9, s.wrap); lev = np.floor((s.into - 1.5 + 6 * deep * np.clip(s.into / 5, 0, 1) + 3.4 * n + 1.8 * f) / 2.8); lev = np.clip(lev, 0, 6).astype(int)  # 深淺一塊一塊的, 不要像等高線
        s.rgb[s.wet] = DEEP[lev][s.wet]; s.a |= s.wet; bed = s.wet & (lev == 0) & (f > .1); s.rgb[bed] = s.rgb[bed] * .5 + SOIL[3] * .5 * [.8, 1.05, 1.]
    def stone(s, x, y, r):  # 一顆石頭: 上亮下暗, 有外框、青苔
        rx, ry = r, max(1.4, r * .72); e = s.rng.uniform(-.2, .2, 9); moss = s.rng.random() < .5
        for j in range(-int(ry) - 1, int(ry) + 2):
            for i in range(-int(rx) - 1, int(rx) + 2):
                d = np.hypot(i / rx, j / ry) + e[int((np.arctan2(j, i) + np.pi) * 1.27) % 9] * .6
                if d < 1.15: t = -.55 * i / rx - .9 * j / ry; c = STONE[0] if d > .92 else STONE[3 if t > .55 else 2 if t > -.1 else 1]; s.dot(x + i, y + j, LEAF[2] if moss and t > .4 and d < .9 and s.rng.random() < .6 else c)
    def tuft(s, x, y, big):  # 一撮草: 從根往外散的葉子, 尖端亮
        r = s.rng
        for k in range(r.integers(4, 7) + 3 * big):
            n = r.integers(3, 6) + 3 * big; lean = r.uniform(-.55, .55); x0 = x + r.integers(-2, 3); t0 = r.integers(1, 3)
            for i in range(n): s.dot(x0 + lean * i * (i / n + .4), y - i, LEAF[min(t0 + (2 * i) // n, 4)] if i else LEAF[0])
    def reed(s, x, y):
        r = s.rng
        for k in range(r.integers(3, 6)):
            n = r.integers(8, 14); lean = r.uniform(-.22, .22); x0 = x + r.integers(-3, 4)
            for i in range(n): s.dot(x0 + lean * i, y - i, LEAF[1 if i < n // 2 else 2])
            if r.random() < .6: [s.dot(x0 + lean * n, y - n - j, REED[1 if j else 0]) for j in range(3)]
    def ledge(s, y0, rng):
        """一階落差: 上面的水從岩壁往下掉。y0: 哪一排"""
        xs = np.arange(s.w); wob = gaussian_filter(rng.standard_normal(s.w), 9); wob = np.round(wob / np.abs(wob).max() * 5 + gaussian_filter(rng.standard_normal(s.w), 2) * 1.6).astype(int); top = y0 + wob
        tall = 7 + np.round(gaussian_filter(rng.standard_normal(s.w), 6) * 4).astype(int).clip(-2, 2)
        inside = [x for x in xs if 0 <= top[x] < s.h - 14 and s.wet[top[x], x] and s.wet[min(top[x] + tall[x], s.h - 1), x]]
        if not inside: return
        a, b = min(inside), max(inside); dry = gaussian_filter(rng.standard_normal(s.w), 2.2); dry = dry > np.quantile(dry[a:b + 1], .84)
        lit = rng.random(s.w); lit = (lit + np.roll(lit, 1) * .7) / 1.7
        for x in range(a - rng.integers(9, 16), b + rng.integers(9, 16)):  # 岩壁: 水裡和兩邊的岸上都有, 才像地面真的低了一階
            if not 0 <= x < s.w: continue
            out = max(a - x, x - b, 0); n = tall[x] - out // 3
            if n < 2: continue
            if a <= x <= b and not dry[x]:
                for j in range(-2, 0): s.dot(x, top[x] + j, DEEP[1])
                for j in range(n): y = top[x] + j; s.dot(x, y, DEEP[3 if j > n // 2 else 2]); s.fall[y % s.h, x] = True
                for f in range(FRAMES):
                    for j in range(-1, n):
                        p = (j * 2 - f * 4 + int(lit[x] * 40)) % 16; c = FOAM[2] if j == 0 or p < 3 else FOAM[1] if p < 7 + 4 * lit[x] else FOAM[0] if p < 12 else None
                        if c is not None: s.gl[f, (top[x] + j) % s.h, x] = (*c, 255)
                    for j in range(n - 1, n + 4):  # 底下的白沫, 每格換位置
                        if s.wet[(top[x] + j) % s.h, x] and rng.random() < (.95, .8, .5, .3, .15)[j - n + 1]: s.gl[f, (top[x] + j) % s.h, x] = (*FOAM[2 if rng.random() < .5 else 1], 255)
            else:
                for j in range(n + 1): c = STONE[3 if j == 0 else 2 if j == 1 else 1 if (x // 3 + j // 2) % 3 else 0] if a <= x <= b else SOIL[2 if j == 1 else 1 if (x // 4 + j // 2) % 3 else 0] if j else LEAF[3]; s.dot(x, top[x] + j, c)
        for x in (a, b): s.stone(x + rng.integers(-3, 4), top[x] + rng.integers(0, 4), rng.uniform(4, 6)); s.stone(x + rng.integers(-7, 8), top[x] + tall[x] + rng.integers(0, 4), rng.uniform(2.5, 4))
        for _ in range(3): x = rng.integers(a, b + 1); s.stone(x, top[x] + tall[x] + rng.integers(1, 7), rng.uniform(1.8, 3.4))
        for x in [*range(a - 12, a - 2, 5), *range(b + 3, b + 13, 5)]:
            if 0 <= x < s.w: s.tuft(x, top[x], False)
    def shore(s, keep=None):
        """貼著水邊長的東西: 草最多, 幾叢蘆葦, 一群一群的石頭。照從上到下的順序畫, 前面的蓋住後面的"""
        r = s.rng; crowd = noise(r, s.wet.shape, 16, s.wrap); things = []
        ys, xs = np.nonzero(~s.wet & (s.off < 5.5))
        for i in r.permutation(len(ys))[:len(ys) // 6]:
            y, x = ys[i], xs[i]; c = crowd[y, x]
            if keep is not None and keep(x, y): continue
            if c > -.12 and r.random() < .5 + c: things.append((y, 't', x, r.random() < .4))
            elif c < -.12 and r.random() < .16: things.append((y, 's', x, r.uniform(1.6, 3.4) if r.random() < .75 else r.uniform(4, 6.5)))
        ys, xs = np.nonzero(s.wet & (s.into < 5) & (s.into > 1))
        for i in r.permutation(len(ys))[:len(ys) // 26]:
            y, x = ys[i], xs[i]; c = crowd[y, x]
            if keep is not None and keep(x, y) or s.fall[max(y - 14, 0):y + 3, max(x - 3, 0):x + 4].any(): continue
            if c > .16 and r.random() < .7: things.append((y, 'r', x, 0))
            elif c < -.12 and r.random() < .3: things.append((y, 's', x, r.uniform(1.6, 3.6)))
        for y, k, x, v in sorted(things): {'t': s.tuft, 's': s.stone}[k](x, y, v) if k != 'r' else s.reed(x, y)
    def pads(s, n):  # 睡蓮葉
        ys, xs = np.nonzero(s.wet & (s.into > 5) & (s.into < 13)); r = s.rng
        for _ in range(n):
            i = r.integers(len(ys))
            for _ in range(r.integers(2, 5)):
                x, y = xs[i] + r.integers(-8, 9), ys[i] + r.integers(-4, 5)
                for a, b in [(a, b) for a in range(-2, 3) for b in range(-1, 2) if abs(a) + abs(b) < 3 and (a, b) != (1, 0)]:
                    if 0 <= y + b < s.h and 0 <= x + a < s.w and s.into[y + b, x + a] > 2: s.dot(x + a, y + b, LEAF[3 if b < 0 else 2])
    def sparkle(s, slope=None):  # 停著不動的反光; 河裡是順著水流的細線
        r = s.rng; ys, xs = np.nonzero(s.wet & (s.into > 5))
        for i in r.permutation(len(ys))[:len(ys) // (170 if slope is None else 110)]:
            y, x, n = ys[i], xs[i], r.integers(3, 7)
            for j in range(n if slope is None else n * 2):
                a, b = (x + j, y) if slope is None else (round(x + slope[y] * j), y + j)
                if 0 <= a < s.w and 0 <= b < s.h and s.wet[b, a] and not s.gl[0, b, a, 3] and is_water(s.rgb[b, a]): s.gl[:, b, a] = (*(DEEP[1] if slope is not None else FOAM[0]), 255)
    def save(s, name):
        up = lambda a: Image.fromarray(a.clip(0, 255).astype(np.uint8), 'RGBA').resize((a.shape[1] * 2, a.shape[0] * 2), 0)
        up(np.dstack([s.rgb, s.a * 255.])).save(f'{HERE}{name}.png', optimize=True); s.gl[:, ~s.a] = 0
        up(np.concatenate(list(s.gl), 1)).save(f'{HERE}{name}_glint.png', optimize=True); print(name, s.w * 2, s.h * 2)

def is_water(c): return c[1] >= c[0] - 2 and c[2] > c[0] * .82  # 和 stage.gd 的 WATER 同一個算法

def river(i):
    rng = np.random.default_rng(40 + i); y = np.arange(H); mid = H // 2
    near = np.minimum(np.minimum(y, H - y), np.abs(y - mid)); env = np.clip((near - 34) / 80, 0, 1); env = env * env * (3 - 2 * env)  # 頭、尾、橋那裡是直的
    c = sum(rng.uniform(.6, 1) * a * np.sin(2 * np.pi * k * y / H + rng.uniform(0, 6.28)) for k, a in ((3, 44), (5, 30), (8, 9))); c = W / 2 + np.clip(c, -72, 72) * env
    w = 27 + env * (6 + 9 * np.sin(2 * np.pi * 4 * y / H + rng.uniform(0, 6.28)) + 5 * np.sin(2 * np.pi * 9 * y / H + rng.uniform(0, 6.28)))  # 一半寬
    isle = [int(v) for v in (mid * .5 + rng.integers(-60, 60), mid * 1.5 + rng.integers(-60, 60))]
    for v in isle: w += 11 * np.exp(-((y - v) / 34.) ** 2)
    c = np.clip(c, 24 + w, W - 24 - w); yy, xx = np.mgrid[0:H, 0:W]; wet = np.zeros((H, W), bool)
    for v in range(0, H, 2):
        r = w[v]
        for q in (v - H, v, v + H):
            a, b = max(int(q - r), 0), min(int(q + r) + 1, H)
            if a < b: wet[a:b] |= (xx[a:b] - c[v]) ** 2 + (yy[a:b] - q) ** 2 < r * r
    rough = noise(rng, (H, W), 4); d = edt(np.vstack([wet] * 3))[H:2 * H] - edt(~np.vstack([wet] * 3))[H:2 * H]; wet = d + rough * 3.4 * np.clip(near[:, None] / 40, 0, 1) > 0
    for v in isle: k = np.hypot((xx - c[v] - rng.integers(-6, 7)) / 9.5, (yy - v) / 21) + rough * .3; wet &= k > 1
    p = Pic(wet, rng, True); p.ground()
    for v in (150, 174, 430, 752, 776, 1010, 1034):  # 有的地方連著兩階
        if min(abs(v - q) for q in isle) > 34: p.ledge(v + int(rng.integers(-8, 9)), rng)
    p.shore(lambda x, y: abs(y - mid) < 40 or min(y, H - y) < 16); p.pads(3); p.sparkle(np.gradient(c)); assert wet[mid, W // 2] and (p.a[0] == p.a[-1]).mean() > .95; p.save(f'plains_river_{i}')

def lake(i, size):
    w, h = size; rng = np.random.default_rng(140 + i); y, x = np.mgrid[0:h, 0:w]; dx, dy = (x - w / 2) / (w / 2 - 13), (y - h / 2 - 3) / (h / 2 - 14); a = np.arctan2(dy, dx)
    rad = .84 + sum(rng.uniform(.03, .10) * np.sin(k * a + rng.uniform(0, 6.28)) for k in (2, 3, 5, 7)); wet = np.hypot(dx, dy) + noise(rng, (h, w), 5, False) * .10 < np.minimum(rad, .99)
    p = Pic(wet, rng, False); p.ground(); p.shore(); p.pads(3 + i); p.sparkle(); p.save(f'plains_lake_{i}')

if __name__ == '__main__':
    for i in range(3): river(i)
    for i, size in enumerate(LAKES): lake(i, size)
