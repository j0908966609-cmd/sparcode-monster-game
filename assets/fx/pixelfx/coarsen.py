# 把 bake.mjs 烤出來的三張細圖 (一點 = 畫面 1) 併成和角色、地面一樣粗的像素 (一點 = 2), 顏色減到每種零件十色、透明只留三階。
# 大招的招牌順便縮小 (SHRINK), 後期才不會蓋住整個畫面。coarse.png 本來就是 2, 不動。
# 重做: 先跑 bake.mjs, 再跑一次 python3 assets/fx/pixelfx/coarsen.py (要有 Pillow)。只能跑一次, 跑過的會在 fx_atlas.gd 第一行留記號。
import math, os, re
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ATLAS = os.path.join(HERE, "../../../view/fx_atlas.gd")
SHEETS = {0: "atlas.png", 1: "ultimate.png", 2: "ground.png"}
SHRINK = {"u_pillar": 0.7, "u_void": 0.8, "u_earth": 0.75, "u_nuke": 0.75, "u_crystal": 0.62, "u_shard": 0.62, "ice": 0.85, "ice_lean": 0.85, "wind_big": 0.8, "u_cloud": 0.8, "wind": 0.9}
COLORS = 10
DONE = "已併成 2 (coarsen.py)"

text = open(ATLAS, encoding="utf-8").read()
if DONE in text.split("\n", 1)[0]:
    raise SystemExit("已經併過了, 要先重跑 bake.mjs")
pieces = {m[1]: int(m[2]) for m in re.finditer(r'^\t"(\w+)": \[(\d), \d+, \d+, [\d.]+\],$', text, re.M)}
head, rest = text.split("const FRAMES := {", 1)
frames_text, tail = rest.split("\n}", 1)
frames = {m[1]: [int(v) for v in m[2].split(",")] for m in re.finditer(r'^\t"(\w+)": \[([-\d, ]+)\],$', frames_text, re.M)}
sheets = {k: Image.open(os.path.join(HERE, f)).convert("RGBA") for k, f in SHEETS.items()}


def small(img, ox, oy, cell):  # 一格 cell 點, 格子從零件的原點算起
    w, h = img.size
    x0, y0 = math.floor(ox / cell), math.floor(oy / cell)
    x1, y1 = math.ceil((ox + w) / cell), math.ceil((oy + h) / cell)
    pad = math.ceil(cell) + 1
    big = Image.new("RGBA", (w + pad * 2, h + pad * 2))
    big.paste(img, (pad, pad))
    left, top = x0 * cell - ox + pad, y0 * cell - oy + pad
    n = (x1 - x0, y1 - y0)
    out = big.convert("RGBa").resize(n, Image.BOX, (left, top, left + n[0] * cell, top + n[1] * cell)).convert("RGBA")
    alpha = out.getchannel("A").point(lambda a: 0 if a < 62 else 110 if a < 112 else 180 if a < 170 else 255)
    out.putalpha(alpha)
    return out, x0, y0


cells = {k: [] for k in SHEETS}
for name, at in frames.items():
    sheet = pieces[name]
    if sheet not in SHEETS:
        continue
    done = []
    for i in range(0, len(at), 6):
        x, y, w, h, ox, oy = at[i:i + 6]
        done.append(small(sheets[sheet].crop((x, y, x + w, y + h)), ox, oy, 2.0 / SHRINK.get(name, 1.0)))
    seen = [p[:3] for img, _, _ in done for p in img.getdata() if p[3] > 0]
    if seen and name not in ("haze", "slash"):  # 同一種零件的每一格共用一組顏色
        strip = Image.new("RGB", (len(seen), 1))
        strip.putdata(seen)
        pal = strip.quantize(COLORS, Image.MEDIANCUT, kmeans=3)
        for k, (img, ox, oy) in enumerate(done):
            flat = img.convert("RGB").quantize(palette=pal, dither=Image.NONE).convert("RGB")
            flat.putalpha(img.getchannel("A"))
            done[k] = (flat, ox, oy)
    for k, (img, ox, oy) in enumerate(done):
        cells[sheet].append((name, k, img, ox, oy))

for sheet, all_ in cells.items():
    width = 2048
    x = y = row = 0
    spots = {}
    for name, k, img, ox, oy in sorted(all_, key=lambda c: (-c[2].height, -c[2].width)):
        if x + img.width > width:
            x, y, row = 0, y + row + 1, 0
        spots[(name, k)] = (x, y)
        x += img.width + 1
        row = max(row, img.height)
    out = Image.new("RGBA", (width, y + row))
    for name, k, img, ox, oy in all_:
        out.paste(img, spots[(name, k)])
        frames[name][k * 6:k * 6 + 6] = [*spots[(name, k)], *img.size, ox, oy]
    out.save(os.path.join(HERE, SHEETS[sheet]), optimize=True)
    print(SHEETS[sheet], out.size)

lines = head.split("\n", 1)
lines[0] = re.sub(r"3 coarse: 畫的時候放大兩倍", "3 coarse", lines[0]) + "。" + DONE
body = "\n".join('\t"%s": [%s],' % (n, ", ".join(map(str, v))) for n, v in frames.items())
open(ATLAS, "w", encoding="utf-8").write("\n".join(lines) + "const FRAMES := {\n" + body + "\n}" + tail)
