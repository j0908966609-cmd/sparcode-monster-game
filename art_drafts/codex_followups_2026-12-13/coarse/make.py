# 凱昀 12/15: 沙子軒 #246 生的 44 張 (extra 32 + totem 12) 做成和遊戲一樣的粗像素 (每 2×2 一格、外框換棕色)。
# 凱昀 12/15: 從 */pixel 再 2×2 合併太糊 -> 改從高解析原圖 (*/source) 直接縮成一半再放大 (make_coarse.from_source)。
# 原圖 (*/pixel) 不動, 粗的存到這個資料夾的 extra/、totem/; preview.png 是左原圖、右粗化的對照 (放大 4 倍)。
# 用法 (在專案資料夾): python art_drafts/codex_followups_2026-12-13/coarse/make.py      要 Pillow、numpy
import importlib.util, pathlib
import numpy as np
from PIL import Image
HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[2]
spec = importlib.util.spec_from_file_location('make_coarse', REPO / 'assets/coarse/make_coarse.py')
mc = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mc)  # 和遊戲用同一套 coarse + rim

pairs = []
for pack in ['extra', 'totem']:
    (HERE / pack).mkdir(exist_ok=True)
    for f in sorted((HERE.parent / pack / 'pixel').glob('*.png')):
        a = np.asarray(Image.open(f).convert('RGBA')).copy()
        b = mc.rim(a, 1) if a.shape[0] <= 16 else mc.from_source(f.stem, [pack])  # 16 像素高的投射物: 遊戲裡本來就放大 2 倍畫, 不再縮
        assert b.shape == a.shape, f.name  # 和原本的成品一樣大
        assert a.shape[0] <= 16 or (b[::2, ::2] == b[1::2, 1::2]).all()  # 每 2×2 同色 (16 像素高的投射物沒縮)
        Image.fromarray(b, 'RGBA').save(HERE / pack / f.name)
        pairs.append((a, b))

# 對照圖: 每列 4 組 (原圖|粗化), 放大 4 倍, 灰底
Z, COLS, CELL = 4, 4, 140
rows = -(-len(pairs) // COLS)
sheet = Image.new('RGBA', (COLS * CELL * 2 * Z // 4 + 0, rows * 52 * Z), (90, 90, 90, 255))
for i, (a, b) in enumerate(pairs):
    x = (i % COLS) * CELL * 2 * Z // 4
    y = (i // COLS) * 52 * Z
    for j, img in enumerate([a, b]):
        im = Image.fromarray(img, 'RGBA')
        im = im.resize((im.width * Z // 2, im.height * Z // 2), Image.NEAREST) if im.width > 64 else im.resize((im.width * Z, im.height * Z), Image.NEAREST)
        sheet.alpha_composite(im, (x + j * CELL * Z // 4, y))
sheet.save(HERE / 'preview.png')
print('ok', len(pairs))
