# 凱昀 12/12: 場景、怪、武器特效的像素要一樣粗 -> 每 2×2 合成 1 格 (「保留外框」: 格子裡有深色外框就留外框, 不然取最多的顏色),
# 再放大回原大小存到這個資料夾。原圖 (assets/v2) 不動; 遊戲載入時有這裡的檔就用這裡的 (view/sprites.gd setup)。
# 用法 (在專案資料夾): python assets/coarse/make_coarse.py      要 Pillow、numpy
# 哪些圖要粗: view/sprites.gd 的 SHEETS 裡 v2_ 開頭、不是 KEEP_FINE 的 (現在是空的: 全部都粗); KEEP_FINE 的只換外框顏色。
# Gemini 的 g_ 圖 (木桶、陶罐、草叢…): 先拿掉烤在圖上的半透明軟影子 (遊戲改畫和其他東西一樣的像素影子), 再一樣粗化。
import re, os
import numpy as np
from PIL import Image
ROOT = os.path.dirname(os.path.abspath(__file__)) + '/../../'
OUT = os.path.dirname(os.path.abspath(__file__)) + '/'
DARK = 55  # 亮度低於這個算外框

def coarse(a):
    """RGBA 陣列 (高、寬都是偶數) -> 一樣大、每 2×2 同色的陣列"""
    h, w = a.shape[:2]
    b = a.reshape(h // 2, 2, w // 2, 2, 4).transpose(0, 2, 1, 3, 4).reshape(h // 2, w // 2, 4, 4).astype(int)
    op = b[..., 3] > 127
    rgb = b[..., :3]
    lum = np.where(op, rgb @ np.array([0.3, 0.59, 0.11]), 1e9)
    same = (rgb[..., :, None, :] == rgb[..., None, :, :]).all(-1) & op[..., :, None] & op[..., None, :]
    score = np.where(op, same.sum(-1) * 10000 - rgb.sum(-1), -1e9)  # 一樣的最多; 平手取暗的
    pick = np.where(lum.min(-1) < DARK, lum.argmin(-1), score.argmax(-1))
    col = np.take_along_axis(rgb, pick[..., None, None], 2)[..., 0, :]
    out = np.zeros((h // 2, w // 2, 4), np.uint8)
    keep = op.sum(-1) >= 2
    out[keep, :3] = col[keep]
    out[keep, 3] = 255
    return out.repeat(2, 0).repeat(2, 1)

RIM = (72, 53, 46)  # 凱昀 12/12: 最外圈的框統一用這個棕色 (V2 樹、廢墟本來的框色), 不要黑框

def rim(a, band=2):
    """最外圈 (離透明 band 像素內; 粗圖 2 = 一格, 細圖 1) 太暗的像素換成 RIM; 原本就是棕色、亮色的框不動"""
    op = a[..., 3] > 127
    tp = np.pad(~op, 2, constant_values=False)  # 圖的邊界不算透明: 地面的磚不會多一圈框
    h, w = op.shape
    edge = np.zeros_like(op)
    for dy, dx in [(d * sy, d * sx) for d in range(1, band + 1) for sy, sx in [(-1, 0), (1, 0), (0, -1), (0, 1)]]:
        edge |= tp[2 + dy:2 + dy + h, 2 + dx:2 + dx + w]
    lum = a[..., :3].astype(int) @ np.array([0.3, 0.59, 0.11])
    out = a.copy()
    out[op & edge & (lum < DARK), :3] = RIM
    return out

# 凱昀 12/15: 32 像素的小圖再 2×2 合併會糊到看不出是什麼 -> 有高解析原圖的 (沙子軒 #246 那批), 改從原圖直接縮成一半大的像素圖
# (專案 converter, 同一套色盤), 再每格放大成 2×2: 形狀是從原圖縮出來的, 不是從已經縮過的小圖再併一次
FOLLOWUPS = ROOT + 'art_drafts/codex_followups_2026-12-13/'
GAME_PACKS = ['extra', 'anim8', 'totem']  # 凱昀 12/15: 塔換成圖騰 (#244 的 totem 那組, 名字一樣是 tower_*)
PACKS = {'extra': 'art_drafts/codex_prompts_v2_extra_2026-12-12.md', 'totem': 'art_drafts/codex_prompts_totem_2026-12-13.md',
         'anim8': 'art_drafts/codex_prompts_anim8_2026-12-15.md'}
# 原圖不在 FOLLOWUPS 的組: 組名 -> 資料夾。12/15 八格動作 (#255): 英雄用 aligned/ (倒地的腳不切進上一格), 其他用 source/
PACK_DIRS = {'anim8': ROOT + 'art_drafts/codex_anim8_2026-12-15/'}

def source_of(name, packs=PACKS):
    """有高解析原圖就回傳 (原圖路徑, 提示詞檔); 沒有回傳 None"""
    for pack in packs:
        prompts = PACKS[pack]
        base = PACK_DIRS.get(pack, FOLLOWUPS + pack + '/')
        for f in [base + 'aligned/' + name + '.png', base + 'source/' + name + '.png']:
            if os.path.exists(f):
                return f, ROOT + prompts
    return None

def from_source(name, packs=PACKS):
    """原圖 -> 一半大小的像素圖 -> 每格放大 2×2、外框換棕色; 大小和 */pixel 的成品一樣"""
    import sys
    from pathlib import Path
    sys.path.insert(0, ROOT + 'art_drafts')
    import codex_convert as cc
    f, prompts = source_of(name, packs)
    w, h, n = cc.specs(Path(prompts))[name]
    half = np.asarray(cc.convert(f, w // 2, h // 2, n, False, cc.palette_img()))
    return rim(half.repeat(2, 0).repeat(2, 1))

def warm_to_ochre(rgb, k=0.7):
    """RGB uint8 -> 紅~橘 (色相 -40..60 度) 往土黃推最多 28 度、鮮豔度降最多 30%; 其他顏色不動"""
    h = np.asarray(Image.fromarray(rgb).convert('HSV')).astype(float)
    d = h[..., 0] * 360 / 255
    d = np.where(d > 300, d - 360, d)
    w = np.clip(1 - np.abs(d - 10) / 50, 0, 1) * k
    h[..., 0] = ((d + w * 28) % 360) * 255 / 360
    h[..., 1] *= 1 - 0.3 * w
    return np.asarray(Image.fromarray(np.round(h).astype(np.uint8), 'HSV').convert('RGB'))

def forest_arch(a, backdrop):
    """凱昀 12/15: 城門看出去要是路通到後面的森林 -> 拱門裡保留原圖的路, 路以上 (原本畫的天空、遠山) 換成背景左邊那片森林"""
    yy, xx = np.mgrid[0:a.shape[0], 0:a.shape[1]]
    cx, cy, r = 64, 91, 18.5  # 拱門: 半圓頂的圓心、半徑 (hub_gate 原生像素)
    arch = (((xx - cx) ** 2 + (yy - cy) ** 2 <= r * r) | ((abs(xx - cx) <= r) & (yy >= cy))) & (yy < 126)
    sky = arch & (yy < 97)  # 97 以下是原圖的路
    a[sky] = backdrop[yy[sky] + 115, xx[sky] - 30]  # 背景 (原生) x 15..53, y 187..212: 城門左邊的樹

def keep_fine(src):
    m = re.search(r'^const KEEP_FINE := \[([^\]]*)\]', src, re.M)
    return re.findall(r'"([^"]+)"', m[1])

if __name__ == '__main__':
    src = open(ROOT + 'view/sprites.gd', encoding='utf-8').read()
    fine = keep_fine(src)
    sheets = re.findall(r'^\t"((?:v2|g)_\w+)": "res://([^"]+)"', src, re.M)
    n = 0
    for sid, path in sheets:
        if sid.startswith('v2_') and source_of(sid[3:], GAME_PACKS) and not any(sid.startswith(p) for p in fine):
            Image.fromarray(from_source(sid[3:], GAME_PACKS), 'RGBA').save(OUT + sid + '.png')
            n += 1
            continue
        a = np.asarray(Image.open(ROOT + path).convert('RGBA')).copy()
        if any(sid.startswith(p) for p in fine):  # 人物、塔、圖示、道具不粗化, 只換外框 (凱昀 12/12: 全部一樣, 不要突兀)
            Image.fromarray(rim(a, 1), 'RGBA').save(OUT + sid + '.png')
            n += 1
            continue
        h, w = a.shape[:2]
        if sid.startswith('g_'):
            a[a[..., 3] < 250] = 0  # 烤好的軟影子是半透明的
        a = np.pad(a, ((0, h % 2), (0, w % 2), (0, 0)))  # 奇數邊補一排透明
        b = rim(coarse(a))[:h, :w]
        Image.fromarray(b, 'RGBA').save(OUT + sid + '.png')
        n += 1
    # 凱昀 12/15: 王城一覽 (assets/town_hub) 太紅、跟遊戲本體不搭 -> 紅橘往土黃推、紅的鮮豔度降低 (挑「輕」的); 像素維持原本的細 (粗了太糊)
    os.makedirs(OUT + 'town_hub', exist_ok=True)
    for f in sorted(os.listdir(ROOT + 'assets/town_hub')):
        if f.endswith('.png'):
            a = np.asarray(Image.open(ROOT + 'assets/town_hub/' + f).convert('RGBA'))
            b = np.dstack([warm_to_ochre(a[..., :3]), a[..., 3]])
            if f == 'hub_gate.png':
                forest_arch(b, np.asarray(Image.open(OUT + 'town_hub/hub_backdrop.png').convert('RGBA')))
            Image.fromarray(b, 'RGBA').save(OUT + 'town_hub/' + f)
            n += 1
    # 自我檢查: 每 2×2 同色、外框留著
    t = np.zeros((4, 4, 4), np.uint8); t[:, :, :3] = 200; t[:, :, 3] = 255; t[0, 0, :3] = 10
    r = coarse(t)
    assert (r[0:2, 0:2, :3] == 10).all() and (r[2:, 2:, :3] == 200).all()
    q = np.zeros((6, 6, 4), np.uint8); q[1:5, 1:5] = (20, 20, 30, 255); q[2:4, 2:4] = (200, 200, 200, 255)
    r = rim(q)
    assert tuple(r[1, 1, :3]) == RIM and (r[2, 2, :3] == 200).all()
    t = warm_to_ochre(np.array([[[200, 40, 30], [40, 120, 200]]], np.uint8))
    assert t[0, 0, 1] > 40 and (abs(t[0, 1].astype(int) - [40, 120, 200]) <= 3).all()  # 紅變黃、藍不動
    print('ok', n)
