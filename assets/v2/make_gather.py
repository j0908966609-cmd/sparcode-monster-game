# 採集動作 (Codex 生成): 英雄砍樹＋挖石頭、松樹倒下。原圖是 2 排格子 -> 轉成一橫排的動畫。
# 不用 codex_convert 轉好的: 它把每張塞進一格, 工具舉高、樹倒下會佔掉格子, 人和樹只剩遊戲裡的六、七成大, 一開始砍就縮小。
# 這裡格子開大一點, 讓人和走路圖、松樹和 tree_pine 一樣大; 直接縮成一半大再每格放大 2×2, 所以之後跑 make_coarse 也不會變。
# 用法 (在專案資料夾): python assets/v2/make_gather.py      要 Pillow、numpy、scipy; 之後跑 assets/coarse/make_coarse.py
import os, sys
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
sys.path.insert(0, HERE + '../../art_drafts')
import codex_convert as cc
SRC = HERE + '../../art_drafts/codex_beast_wagon_2026-12-15/source/'


def sheet(name, cols, cw, ch, ref, tall, feet):
    """cw×ch: 一半大的格子; 第 ref 格 (第一排) 的東西縮成 tall 高; feet: 每一格的腳在原圖格子裡的左右位置 (0～1)"""
    a = np.asarray(Image.open(SRC + name + '.png').convert('RGB')).astype(int)
    fg = ~cc.magenta(a)
    h, w = a.shape[0] // 2, a.shape[1] / cols
    ys = np.where(fg[:h, round(ref * w):round((ref + 1) * w)].any(1))[0]
    k = (ys.max() + 1 - ys.min()) / tall  # 一半大的一格 = 原圖幾像素
    n = cols * 2
    out = np.zeros((ch, cw * n, 4), np.uint8)
    for f in range(n):
        top, left, right = f // cols * h, round(f % cols * w), round((f % cols + 1) * w)
        base = top + np.where(fg[top:top + h, :round(w)].any(1))[0].max() + 1  # 這一排的腳底 (看第一格)
        x0 = (f % cols + feet[f]) * w - cw / 2 * k
        for y in range(ch):
            ya, yb = max(round(base - (ch - y) * k), top), round(base - (ch - y - 1) * k)
            for x in range(cw):
                xa, xb = max(round(x0 + x * k), left), min(round(x0 + (x + 1) * k), right)
                if xa < xb and ya < yb and fg[ya:yb, xa:xb].mean() > 0.5:
                    out[y, f * cw + x] = [*a[ya:yb, xa:xb][fg[ya:yb, xa:xb]].mean(0), 255]
    q = Image.fromarray(out[..., :3]).quantize(palette=cc.palette_img(), dither=Image.Dither.NONE).convert('RGB')
    Image.fromarray(np.dstack([np.asarray(q), out[..., 3]]).repeat(2, 0).repeat(2, 1), 'RGBA').save(HERE + name + '.png')


for who in ['hunter', 'warrior', 'warlock', 'engineer']:
    sheet('hero_%s_gather' % who, 6, 32, 32, 3, 22, [0.43] * 12)  # 22: 揮到一半有點彎腰 (走路圖站直約 23.5)
sheet('tree_pine_fall', 4, 48, 56, 0, 56, [0.505, 0.49, 0.495, 0.34, 0.34, 0.31, 0.335, 0.38])
