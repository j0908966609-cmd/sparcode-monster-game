# 主線的圖 (D-070 提議中): 沙子軒 #420 的原圖 -> 遊戲用的像素圖, 存到 assets/v2 (頭目) 和 assets/story (結局、王冠、頭像)
# 每張共用一個比例、同一條地面線, 動作接得起來; 一格 = 2×2 像素, 外框換成和其他怪一樣的棕色
# 用法 (在專案資料夾): python assets/coarse/make_story.py      要 Pillow、numpy、scipy, 還有 #420 的 art_drafts
import json, os, sys
import numpy as np
from PIL import Image
from scipy import ndimage
import make_coarse as mc
ROOT = mc.ROOT
sys.path.insert(0, ROOT + 'art_drafts')
import codex_convert as cc

# 圖名: 縮小幾倍。各張原圖的人大小不一樣, 這個比例讓站著的那一格和走路圖一樣高
BOSS = {'boss_hollowking': .359, 'boss_hollowking_charge': .288, 'boss_hollowking_summon': .288, 'boss_hollowking_acid': .307, 'boss_hollowking_fall': .301,
        'boss_hornking_charge': .225, 'boss_hornking_fall': .259, 'boss_broodmother_birth': .325, 'boss_broodmother_fall': .323, 'boss_acidqueen_ring': .261, 'boss_acidqueen_fall': .245}
UI = {'crown_progress': .14, 'boss_hollowking_stages': .113}

def half(e, scale):
    """一半大小的 RGBA (每格一樣寬, 左右置中, 地面線對齊)"""
    a = np.asarray(Image.open(ROOT + e['file']).convert('RGB')).astype(int)
    lab, _ = ndimage.label(ndimage.binary_opening(~cc.magenta(a), iterations=1))
    boxes, s = ndimage.find_objects(lab), scale / 2
    low, top = max(b[3] for b in e['bounds']), min(b[1] for b in e['bounds'])
    w = int(np.ceil(max(b[2] - b[0] for b in e['bounds']) * s / 2)) * 2 + 2
    h = int(np.ceil((low - top) * s)) + 1
    out = np.zeros((h, w * e['n'], 4), np.uint8)
    for i, (x0, y0, x1, y1) in enumerate(e['bounds']):
        y1 = low
        mine = [k + 1 for k, b in enumerate(boxes) if b[1].start >= x0 - 3 and b[1].stop <= x1 + 3 and b[0].start >= y0 - 3]
        m = np.isin(lab[y0:y1, x0:x1], mine)
        size = max(1, round((x1 - x0) * s)), max(1, round((y1 - y0) * s))
        k = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).resize(size, Image.BOX)) / 255.0
        c = np.stack([np.asarray(Image.fromarray((a[y0:y1, x0:x1, j] * m).astype(np.float32)).resize(size, Image.BOX)) for j in range(3)], -1)
        at = i * w + (w - size[0]) // 2
        out[h - size[1]:, at:at + size[0], :3] = np.clip(c / np.maximum(k, 1e-6)[..., None], 0, 255)
        out[h - size[1]:, at:at + size[0], 3] = (k > 0.5) * 255
    q = np.asarray(Image.fromarray(out[..., :3]).quantize(palette=cc.palette_img(), dither=Image.Dither.NONE).convert('RGB'))
    return np.dstack([q, out[..., 3]])

if __name__ == '__main__':
    with open(ROOT + 'art_drafts/review_five_2026-12-26/manifest.json', encoding='utf-8') as f:
        items = {e['key']: e for e in json.load(f)}
    os.makedirs(ROOT + 'assets/story', exist_ok=True)
    for name, scale in {**BOSS, **UI}.items():
        a = mc.rim(half(items[name], scale).repeat(2, 0).repeat(2, 1))
        assert (a[::2, ::2] == a[1::2, 1::2]).all()
        Image.fromarray(a, 'RGBA').save(ROOT + ('assets/v2/' if name in BOSS else 'assets/story/') + name + '.png')
        print(name, a.shape[1] // items[name]['n'], a.shape[0], items[name]['n'])
    # 開場 (view/opening.gd) 的圖不放大: 那裡整個畫面放大 2 倍畫
    king = half(items['boss_hollowking_acid'], .6)
    king = king[:, :king.shape[1] // 4]
    yy, xx = np.mgrid[:king.shape[0], :king.shape[1]]
    king[(yy < 38) & (xx > 95) & (xx < 123)] = 0  # 開場的王冠是另外飄著碎掉的: 頭上那頂換成圓頂的頭盔
    k = ((xx - 108.5) / 12.5) ** 2 + ((yy - 38) / 13.0) ** 2
    for r, c in [(1.0, (34, 32, 44)), (0.84, (74, 82, 80)), (0.62, (100, 106, 100))]:
        king[(k <= r) & (yy <= 38) & ((r > 0.7) | (xx < 110))] = (*c, 255)
    king[(yy > 35) & (yy <= 38) & (k <= 0.84)] = (150, 104, 56, 255)
    Image.fromarray(king, 'RGBA').save(ROOT + 'assets/story/open_king.png')
    Image.fromarray(half(items['crown_shards'], .09), 'RGBA').save(ROOT + 'assets/story/open_shards.png')
    for name in ['ending_throne', 'ending_dawn']:  # 整張背景: 遊戲裡放大 2 倍剛好滿版
        Image.open(ROOT + items[name]['file']).convert('RGB').resize((640, 400), Image.BOX).quantize(192, dither=Image.Dither.NONE).convert('RGB').save(ROOT + 'assets/story/' + name + '.png', optimize=True)
