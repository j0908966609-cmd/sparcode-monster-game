# 王國平原的河流和各種形狀、大小的湖 (凱昀 12/12: 河要有彎折但規整, 直的加 45 度斜的轉折; 湖有大有小、不同形狀)
# 用 art_drafts 裡做示範地圖的兩支程式: river_2026-12-11/natural.py (沿曲線彎拉直的河道)、
# lake_2026-12-11/make_lake.py (任何形狀的湖, 套拉直的湖岸)。在 3 倍大上算, 再 3×3 合 1、用共用調色盤。
# 用法: python assets/field/make_water.py   (在專案資料夾執行; 要先有 art_drafts 那兩組的 tiles/)
#   plains_river_{0,1,2}.png  RIVER_W × RIVER_H, 河從上流到下; 中間那一列 (y = RIVER_H/2) 河心正好在 x = RIVER_W/2, 而且是直的 (橋搭在那裡)
#   plains_lake_{0..7}.png    各種大小形狀的湖, 草的地方透明 (邊緣淡進草地)
#   *_glint.png               那張水的反光動畫: FRAMES 格左右排, 每格和水一樣大, 沒反光的地方透明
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

# 凱昀 12/12: 水面要通透, 不是只有一片藍。水的部分重新上色 (只用下面這幾階, 還是像素的一階一階):
# 岸邊淺、看得到河床 (偏綠、偏土色), 越往中間越深 (深藍); 太陽在左上, 左上那側的岸把影子投在水上;
# 水裡零星幾條亮亮的波紋反光和幾個白點
RAMP = [(126, 162, 132), (92, 140, 134), (68, 118, 128), (52, 98, 120), (42, 82, 110), (34, 68, 100), (28, 58, 92)]
BED = (104, 112, 82)  # 河床 (淺水透出來的顏色)
GLINT = [(150, 198, 200), (214, 238, 236)]
FRAMES = 4  # 反光動畫幾格

def blobs(rng, shape, cell):
    """一塊一塊的雜訊 (0～1), 上下左右都接得起來"""
    h, w = shape
    g = rng.random((h // cell + 1, w // cell + 1))
    g[-1], g[:, -1] = g[0], g[:, 0]
    return np.asarray(Image.fromarray((g * 255).astype(np.uint8)).resize((w + cell, h + cell), Image.BILINEAR)).astype(float)[:h, :w] / 255

def water_look(im, seed):
    from scipy import ndimage
    a = np.asarray(im.convert('RGBA')).astype(int)
    H, W = a.shape[:2]
    big = np.vstack([a, a, a])  # 上下各接一份再算, 圖的頭尾才接得起來
    wet = (big[..., 3] == 255) & (big[..., 0] - big[..., 2] < 25)  # 不是土色的岸就是水 (原圖淺水偏綠, 也算水)
    wet = ndimage.binary_opening(ndimage.binary_closing(wet, iterations=2), iterations=1)
    lab, n = ndimage.label(wet)
    wet = np.isin(lab, 1 + np.nonzero(ndimage.sum(wet, lab, range(1, n + 1)) > 300)[0])  # 岸上零星的藍色小石頭不算水
    depth = ndimage.distance_transform_edt(wet)
    rng = np.random.default_rng(seed)
    bed = blobs(rng, wet.shape, 14)
    level = np.clip(np.floor(depth / 4.0) - 1, 0, len(RAMP) - 1)
    level = level + np.where((level >= 1) & (bed > 0.64), -1, 0)  # 有些地方透出河床 (淺一階), 深的地方也看得到底的起伏
    shade = np.zeros_like(wet)  # 左上的岸投下來的影子
    for k in range(1, 7):
        shade |= ~np.roll(np.roll(wet, k, 1), k // 2, 0)
    level = np.clip(np.where(shade & wet, np.maximum(level + 2, 4), level), 0, len(RAMP) - 1).astype(int)  # 岸影: 至少到第 4 階
    out = big.copy()
    col = np.array(RAMP)[level]
    shallow = (level <= 1) & (bed > 0.5)
    col = np.where(shallow[..., None], (col * 0.55 + np.array(BED) * 0.45).astype(int), col)
    out[..., :3] = np.where(wet[..., None], col, big[..., :3])
    # 波紋反光 (凱昀 12/12: 要會動): 另外畫成 FRAMES 格的動畫, 遊戲裡疊在水上輪流播; 每條反光各自錯開:
    # 冒出一點 -> 整條亮 (有的中間有白點) -> 往右下漂一格、變短 -> 消失。只放在中等深度、沒有岸影的地方
    base = Image.fromarray(out[H:2 * H].astype(np.uint8), 'RGBA')
    ok = (wet & (depth > 4) & ~shade)[H:2 * H]
    glint = np.zeros((H, W * FRAMES, 4), np.uint8)
    def put(f, y, x, n, color):
        for xx in range(x, min(x + n, W)):
            if 0 <= y < H and ok[y, xx]:
                glint[y, f * W + xx] = (*color, 255)
    ys, xs = np.nonzero(ok)
    for i in rng.choice(len(ys), size=min(len(ys), int(len(ys) * 0.005)), replace=False):
        y, x, n, p = ys[i], xs[i], rng.integers(2, 6), rng.integers(FRAMES)
        put(p, y, x + n // 2, 1, GLINT[0])
        put((p + 1) % FRAMES, y, x, n, GLINT[0])
        if rng.random() < 0.2:
            put((p + 1) % FRAMES, y, x + n // 2, 1, GLINT[1])
        put((p + 2) % FRAMES, y + 1, x + 1, n - 1, GLINT[0])
    return base, Image.fromarray(glint, 'RGBA')

if __name__ == '__main__':
    for i in range(3):
        im, gl = water_look(river(i + 1), i)
        assert im.size == (RIVER_W, RIVER_H) and gl.size == (RIVER_W * FRAMES, RIVER_H)
        assert im.getpixel((RIVER_W // 2, RIVER_H // 2))[3] == 255  # 橋那裡是水
        im.save(HERE + f'plains_river_{i}.png')
        gl.save(HERE + f'plains_river_{i}_glint.png')
    sizes = [(70, 54), (96, 70), (130, 84), (170, 110), (220, 130), (280, 150), (340, 190), (420, 220)]
    for i, (w, h) in enumerate(sizes):
        im, gl = water_look(lake(i, w, h), 10 + i)
        im.save(HERE + f'plains_lake_{i}.png')
        gl.save(HERE + f'plains_lake_{i}_glint.png')
        print('lake', i, im.size)
    print('ok')
