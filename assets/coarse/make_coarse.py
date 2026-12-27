# 凱昀 12/12: 場景、怪、武器特效的像素要一樣粗 -> 每 2×2 合成 1 格 (「保留外框」: 格子裡有深色外框就留外框, 不然取最多的顏色),
# 再放大回原大小存到這個資料夾。原圖 (assets/v2) 不動; 遊戲載入時有這裡的檔就用這裡的 (view/sprites.gd setup)。
# 用法 (在專案資料夾): python assets/coarse/make_coarse.py      要 Pillow、numpy
# 哪些圖要粗: view/sprites.gd 的 SHEETS 裡 v2_ 開頭、不是 KEEP_FINE 的 (現在是空的: 全部都粗); KEEP_FINE 的只換外框顏色。
# Gemini 的 g_ 圖 (木桶、陶罐、草叢…): 先拿掉烤在圖上的半透明軟影子 (遊戲改畫和其他東西一樣的像素影子), 再一樣粗化。
import json, re, os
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

# 12/26 沙子軒 #420 的五批圖: 格子大小不平均, 照他們的清單 (manifest.json 的 bounds) 切。整張共用一個比例, 人物走路才不會忽大忽小
FIVE = ROOT + 'art_drafts/review_five_2026-12-26/manifest.json'

def five():
    """{圖名: 清單那一項}; 只收有「像素圖」成品的人物和建築 (採集的成品本來就是 2×2 一格, 直接用)"""
    if not os.path.exists(FIVE):
        return {}
    with open(FIVE, encoding='utf-8') as f:
        return {e['key']: e for e in json.load(f) if e['group'] in ('grim_people', 'match_town') and not e['key'].endswith('_gather')}

def from_five(e):
    import sys
    sys.path.insert(0, ROOT + 'art_drafts')
    import codex_convert as cc
    from scipy import ndimage
    a = np.asarray(Image.open(ROOT + e['file']).convert('RGB')).astype(int)
    lab, _ = ndimage.label(ndimage.binary_opening(~cc.magenta(a), iterations=1))
    boxes = ndimage.find_objects(lab)
    w, h = e['w'] // e['n'] // 2, e['h'] // 2
    tall = max(y1 - y0 for x0, y0, x1, y1 in e['bounds'])
    out = np.zeros((h, w * e['n'], 4), np.uint8)
    for i, (x0, y0, x1, y1) in enumerate(e['bounds']):
        mine = [k + 1 for k, b in enumerate(boxes) if b[1].start >= x0 - 3 and b[1].stop <= x1 + 3 and b[0].start >= y0 - 3 and b[0].stop <= y1 + 3]
        m = np.isin(lab[y0:y1, x0:x1], mine)  # 隔壁那格伸過來的手腳不要
        s = min(w / (x1 - x0), h / tall)
        size = max(1, round((x1 - x0) * s)), max(1, round((y1 - y0) * s))
        k = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).resize(size, Image.BOX)) / 255.0
        c = np.stack([np.asarray(Image.fromarray((a[y0:y1, x0:x1, j] * m).astype(np.float32)).resize(size, Image.BOX)) for j in range(3)], -1)
        at = i * w + (w - size[0]) // 2
        out[h - size[1]:, at:at + size[0], :3] = np.clip(c / np.maximum(k, 1e-6)[..., None], 0, 255)
        out[h - size[1]:, at:at + size[0], 3] = (k > 0.5) * 255
    if e['group'] == 'grim_people':  # 縮到 16 格寬以後暗布料糊成一片: 拉開明暗、顏色濃一點, 認得出誰是誰
        on = out[..., 3] > 0
        c = out[on][:, :3].astype(float)
        lum = c @ [0.3, 0.59, 0.11]
        lo, hi = np.percentile(lum, [4, 96])
        new = 20 + 135 * np.clip((lum - lo) / (hi - lo), 0, 1.25) ** 1.15
        c = (lum[:, None] + (c - lum[:, None]) * 1.25) * (new / np.maximum(lum, 1))[:, None]
        out[on, :3] = np.clip(c, 0, 255)
    pal = cc.palette_img(ROOT + 'art_drafts/match_town_2026-12-26/palette_town.json' if e['group'] == 'match_town' else None)
    q = np.asarray(Image.fromarray(out[..., :3]).quantize(palette=pal, dither=Image.Dither.NONE).convert('RGB'))
    return rim(np.dstack([q, out[..., 3]]).repeat(2, 0).repeat(2, 1))

def keep_fine(src):
    m = re.search(r'^const KEEP_FINE := \[([^\]]*)\]', src, re.M)
    return re.findall(r'"([^"]+)"', m[1])

if __name__ == '__main__':
    src = open(ROOT + 'view/sprites.gd', encoding='utf-8').read()
    fine = keep_fine(src)
    sheets = re.findall(r'^\t"((?:v2|g)_\w+)": "res://([^"]+)"', src, re.M)
    n = 0
    new = five()
    for sid, path in sheets:
        if sid[3:] in new and sid.startswith('v2_'):
            Image.fromarray(from_five(new[sid[3:]]), 'RGBA').save(OUT + sid + '.png')
            n += 1
            continue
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
    # 自我檢查: 每 2×2 同色、外框留著
    t = np.zeros((4, 4, 4), np.uint8); t[:, :, :3] = 200; t[:, :, 3] = 255; t[0, 0, :3] = 10
    r = coarse(t)
    assert (r[0:2, 0:2, :3] == 10).all() and (r[2:, 2:, :3] == 200).all()
    q = np.zeros((6, 6, 4), np.uint8); q[1:5, 1:5] = (20, 20, 30, 255); q[2:4, 2:4] = (200, 200, 200, 255)
    r = rim(q)
    assert tuple(r[1, 1, :3]) == RIM and (r[2, 2, :3] == 200).all()
    print('ok', n)
