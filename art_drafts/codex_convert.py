# Codex 生的一般圖 -> 像素圖。大小照 codex_prompts_v2_2026-12-11.md 每條的「轉成 W×H 像素」。
# 用法: python codex_convert.py <Codex 圖的資料夾> <輸出資料夾>
#   --prompts <md> 改用另一份尺寸清單; --extra-palette <json> 額外加入最多 24 色。
#   Codex 圖的檔名 = 提示詞的英文檔名 (例如 well.png)。提示詞裡沒有的檔名會跳過並列出來。
# 做的事: 去洋紅底 -> 裁到物件 -> 縮到格子大小 (腳底置中對齊格子底部) -> 只留全透明/全不透明 -> 套共用調色盤 (草地 64 色 + 子軒的 31 色)。
#   有「N 格」的先按平均欄寬定位, 再用附近的完整洋紅間隙校正切點, 避免切到鄰格。
#   ground_*、road_dirt、river_v、hub_backdrop 是不透明背景: 不去背、整張填滿。
import argparse, json, re
from pathlib import Path
from PIL import Image
import numpy as np
from scipy import ndimage

HERE = Path(__file__).parent
PROMPTS = HERE / 'codex_prompts_v2_2026-12-11.md'
PALETTE = HERE / 'grass_2026-12-11/palette.png'          # 草地、河、路的 64 色 (地面要和已接進遊戲的平原一樣)
NATIVE = HERE / 'codex_native_2026-12-11/palette.json'   # 子軒 #170 的 31 色 (有灰石頭、紫、青, 草地那組沒有)

def extra_palette_cols(path):
    """Read at most 24 RGB hex colours from a list or {"colors": [...]} JSON."""
    if path is None:
        return []
    values = json.loads(Path(path).read_text(encoding='utf-8'))
    if isinstance(values, dict):
        values = values.get('colors')
    if not isinstance(values, list) or len(values) > 24:
        raise ValueError('額外調色盤必須是最多 24 個 #RRGGBB 的 list 或 {"colors": list}')
    if any(not isinstance(v, str) or not re.fullmatch(r'#[0-9a-fA-F]{6}', v) for v in values):
        raise ValueError('額外調色盤每一色必須使用 #RRGGBB，不含透明度')
    return [tuple(int(v[i:i + 2], 16) for i in (1, 3, 5)) for v in values]

def palette_cols(extra_palette=None):
    cols = {c for _, c in Image.open(PALETTE).convert('RGB').getcolors(1 << 16)}
    for v in json.loads(NATIVE.read_text(encoding='utf-8')).values():
        cols.add(tuple(int(v[i:i + 2], 16) for i in (1, 3, 5)))
    cols.update(extra_palette_cols(extra_palette))
    if len(cols) > 256:
        raise ValueError('合併後的調色盤超過 256 色')
    return sorted(cols)

def specs(prompts=None):
    out = {}
    for line in Path(prompts if prompts is not None else PROMPTS).read_text(encoding='utf-8').splitlines():
        m = re.match(r'^(\w+)｜[^｜]+｜轉成 (\d+)×(\d+)(?:（(\d+) 格)?', line)
        if m:
            n = int(m[4] or 1)
            out[m[1]] = (int(m[2]) // n, int(m[3]), n)  # 每格 w, h, 格數
    return out

def palette_img(extra_palette=None):
    cols = palette_cols(extra_palette)
    p = Image.new('P', (1, 1)); flat = [v for c in cols for v in c]
    p.putpalette(flat + flat[:3] * (256 - len(cols)))  # 補滿 256 色用第一色, 不會多出新顏色
    return p

def magenta(a):
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    return (r - g > 90) & (b - g > 90)

def cell(a, w, h, ground):
    """a: 一格的原圖 (H,W,3 int). 回傳 w×h 的 RGBA (alpha 只有 0/255)."""
    if ground:
        rgb = Image.fromarray(a.astype(np.uint8)).resize((w, h), Image.BOX)
        return np.dstack([np.asarray(rgb), np.full((h, w), 255, np.uint8)])
    fg = ndimage.binary_opening(~magenta(a), iterations=1)
    if not fg.any():
        return np.zeros((h, w, 4), np.uint8)
    ys, xs = np.where(fg)
    a, fg = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1], fg[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    s = min(w / a.shape[1], h / a.shape[0])
    tw, th = max(1, round(a.shape[1] * s)), max(1, round(a.shape[0] * s))
    m = Image.fromarray((fg * 255).astype(np.uint8)).resize((tw, th), Image.BOX)
    c = Image.fromarray((a * fg[..., None]).astype(np.uint8)).resize((tw, th), Image.BOX)
    m = np.asarray(m).astype(float) / 255
    col = np.asarray(c).astype(float) / np.maximum(m[..., None], 1e-6)  # 只平均物件的顏色, 不混到洋紅
    out = np.zeros((h, w, 4), np.uint8)
    x0, y0 = (w - tw) // 2, h - th  # 腳底貼格子底部、左右置中
    out[y0:, x0:x0 + tw, :3] = np.clip(col, 0, 255)
    out[y0:, x0:x0 + tw, 3] = (m > 0.5) * 255
    return out

def columns(a, n, ground):
    """Use nearby magenta gutters when generated sprite cells are not perfectly even."""
    width = a.shape[1]
    cuts = [round(i * width / n) for i in range(n + 1)]
    if n == 1 or ground:
        return cuts
    clear = magenta(a).all(axis=0)
    changes = np.diff(np.r_[False, clear, False].astype(int))
    gutters = [(start + end) // 2 for start, end in zip(np.where(changes == 1)[0], np.where(changes == -1)[0])
               if end - start >= 3 and start > 0 and end < width]
    for i in range(1, n):
        nearby = [x for x in gutters if abs(x - cuts[i]) <= width / n / 3]
        if nearby:
            cuts[i] = min(nearby, key=lambda x: abs(x - cuts[i]))
    return cuts

def convert(src, w, h, n, ground, pal):
    a = np.asarray(Image.open(src).convert('RGB')).astype(int)
    cuts = columns(a, n, ground)
    sheet = np.hstack([cell(a[:, cuts[i]:cuts[i + 1]], w, h, ground) for i in range(n)])
    q = Image.fromarray(sheet[..., :3]).quantize(palette=pal, dither=Image.Dither.NONE).convert('RGB')
    return Image.fromarray(np.dstack([np.asarray(q), sheet[..., 3]]), 'RGBA')

def check(img, w, h, n, ground, pal_cols):
    a = np.asarray(img)
    assert img.size == (w * n, h), img.size
    assert set(np.unique(a[..., 3])) <= {0, 255}, '有半透明'
    if ground:
        assert (a[..., 3] == 255).all(), '地面有透明'
    used = {tuple(p) for p in a[a[..., 3] > 0][:, :3]}
    assert used <= pal_cols, '有調色盤以外的顏色'

def main(src_dir, out_dir, prompts=None, extra_palette=None):
    sp, pal = specs(prompts), palette_img(extra_palette)
    pal_cols = set(palette_cols(extra_palette))
    Path(out_dir).mkdir(parents=True, exist_ok=True)
    skipped = []
    for f in sorted(Path(src_dir).iterdir()):
        if f.suffix.lower() not in ('.png', '.jpg', '.jpeg', '.webp'):
            continue
        if f.stem not in sp:
            skipped.append(f.name); continue
        w, h, n = sp[f.stem]
        ground = f.stem.startswith('ground_') or f.stem in {'road_dirt', 'river_v', 'hub_backdrop'}
        img = convert(f, w, h, n, ground, pal)
        check(img, w, h, n, ground, pal_cols)
        img.save(Path(out_dir) / (f.stem + '.png')); print(f.stem, img.size)
    if skipped:
        print('提示詞裡沒有、跳過:', ', '.join(skipped))

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Codex 一般圖轉成專案共用色盤的像素素材')
    parser.add_argument('src_dir', type=Path, help='Codex 圖的資料夾')
    parser.add_argument('out_dir', type=Path, help='輸出資料夾')
    parser.add_argument('--prompts', type=Path, help='尺寸清單 Markdown; 預設使用原 V2 提示詞')
    parser.add_argument('--extra-palette', type=Path, help='最多 24 個 #RRGGBB 的 JSON 額外調色盤')
    args = parser.parse_args()
    main(args.src_dir, args.out_dir, args.prompts, args.extra_palette)
