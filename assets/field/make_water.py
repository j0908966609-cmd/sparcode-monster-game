# 王國平原的河流和各種形狀、大小的湖 (凱昀 12/12: 河要有彎折但規整, 直的加 45 度斜的轉折; 湖有大有小、不同形狀)
# 用 art_drafts 裡做示範地圖的兩支程式: river_2026-12-11/natural.py (沿曲線彎拉直的河道)、
# lake_2026-12-11/make_lake.py (任何形狀的湖, 套拉直的湖岸)。在 3 倍大上算, 再 3×3 合 1、用共用調色盤。
# 用法: python assets/field/make_water.py   (在專案資料夾執行; 要先有 art_drafts 那兩組的 tiles/)
#   plains_river_{0,1,2}.png  RIVER_W × RIVER_H, 河從上流到下; 中間那一列 (y = RIVER_H/2) 河心正好在 x = RIVER_W/2, 而且是直的 (橋搭在那裡)
#   plains_lake_{0..7}.png    各種大小形狀的湖, 草的地方透明 (邊緣淡進草地)
import os, sys
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
ART = HERE + '../../art_drafts/'
sys.path[:0] = [ART + 'river_2026-12-11', ART + 'lake_2026-12-11']
os.chdir(ART + 'lake_2026-12-11')  # make_lake 用相對路徑存 tiles
from natural import river_layer
from make_lake import lake_layer
F = 3
RIVER_W, RIVER_H = 420, 2400  # 鏡頭上下看得到的範圍 (路上下各約 450) 外面還多很多
WIDE = 1.6  # 河比示範地圖寬這麼多倍 (在小 WIDE 倍的畫布上算, 再放大回來)
PAL = Image.open(ART + 'grass_2026-12-11/palette.png')

def shrink(L, size=None):
    """3 倍大的 RGBA 浮點 -> 原大小 RGBA 圖 (顏色只用調色盤的, 透明度保留邊緣的淡出)"""
    a = np.clip(L[..., 3:], 0, 1)
    pre = Image.fromarray(np.clip(np.dstack([L[..., :3] * a, a * 255]), 0, 255).astype(np.uint8), 'RGBA')
    w, h = size or (L.shape[1] // F, L.shape[0] // F)
    small = np.asarray(pre.resize((w, h), Image.BOX)).astype(float)
    al = small[..., 3:] / 255
    rgb = np.where(al > 0, small[..., :3] / np.maximum(al, 1e-6), 0)
    q = np.asarray(Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8)).quantize(palette=PAL, dither=Image.Dither.NONE).convert('RGB'))
    alpha = np.where(al[..., 0] > 0.92, 255, np.round(al[..., 0] * 4) / 4 * 255)  # 邊緣只留 4 階淡出, 不要一堆半透明
    return Image.fromarray(np.dstack([q, alpha]).astype(np.uint8), 'RGBA')

def terraces(rng, y0, y1, cx):
    """y0 到 y1 這段 (兩頭都在 cx): 直直的一段一段, 中間用 45 度斜的接起來 (像梯形), 回傳折線的轉角"""
    xs = [cx] + [cx + rng.choice([-1, 1]) * rng.uniform(50, RIVER_W / 2 - 120) for _ in range(rng.integers(1, 3))] + [cx]
    slant = sum(abs(b - a) for a, b in zip(xs, xs[1:]))
    runs = rng.dirichlet(np.ones(len(xs))) * (y1 - y0 - slant)  # 剩下的長度分給直的那幾段
    assert runs.min() > 0, '這段太短, 斜不下'
    pts, y = [(cx, y0)], y0
    for i, x in enumerate(xs):
        y += runs[i]
        pts.append((x, y))
        if i + 1 < len(xs):
            y += abs(xs[i + 1] - x)
            pts.append((xs[i + 1], y))
    return pts

def dense(pts, step=12):
    """折線每 step 像素取一點: 曲線穿過很密的點, 轉角只會圓一點點, 其他都是直的"""
    out = []
    for (ax, ay), (bx, by) in zip(pts, pts[1:]):
        n = max(1, int(np.hypot(bx - ax, by - ay) // step))
        out += [(ax + (bx - ax) * t / n, ay + (by - ay) * t / n) for t in range(n)]
    return out + [pts[-1]]

def river(seed):
    """凱昀 12/12: 河規整一點, 不要太多弧形, 有一點直角、梯形: 直的河道 + 45 度斜的轉折"""
    rng = np.random.default_rng(seed)
    mid, cx = RIVER_H / 2, RIVER_W / 2
    pts = terraces(rng, -150, mid - 120, cx) + terraces(rng, mid + 120, RIVER_H + 150, cx)  # 過路的地方 (mid ± 120) 直直的, 搭橋
    L, _ = river_layer([(x / WIDE, y / WIDE) for x, y in dense(pts)], round(RIVER_W / WIDE), round(RIVER_H / WIDE), seed=seed)
    return shrink(L, (RIVER_W, RIVER_H))

def lake(seed, w, h):
    rng = np.random.default_rng(100 + seed)
    W, H = (w + 40) * F, (h + 40) * F
    yy, xx = np.mgrid[0:H, 0:W]
    ang = np.arctan2(yy - H / 2, xx - W / 2)
    rad = 1 + sum(rng.uniform(0.04, 0.16) * np.sin(k * ang + rng.uniform(0, 6.28)) for k in (2, 3, 5))
    mask = ((xx - W / 2) / (w * F * 0.5)) ** 2 + ((yy - H / 2) / (h * F * 0.5)) ** 2 < (rad * 0.9) ** 2
    out = shrink(lake_layer(mask))
    return out.crop(out.getbbox())

if __name__ == '__main__':
    for i in range(3):
        im = river(i + 1)
        assert im.size == (RIVER_W, RIVER_H)
        assert im.getpixel((RIVER_W // 2, RIVER_H // 2))[3] == 255  # 橋那裡是水
        im.save(HERE + f'plains_river_{i}.png')
    sizes = [(70, 54), (96, 70), (130, 84), (170, 110), (220, 130), (280, 150), (340, 190), (420, 220)]
    for i, (w, h) in enumerate(sizes):
        im = lake(i, w, h)
        im.save(HERE + f'plains_lake_{i}.png')
        print('lake', i, im.size)
    print('ok')
