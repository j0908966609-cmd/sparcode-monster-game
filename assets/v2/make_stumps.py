# 凱昀 12/15: 每種樹砍倒後留下自己的樹樁 (大樹的粗、小樹的細)。
# 做法: 從那棵樹的原圖 (assets/v2/tree_*.png) 留樹幹下面那一段 (CUT: 從第幾列切), 去掉綠色的葉子和草,
# 切口畫一個看得到年輪的橢圓。寬和原圖一樣 (樹幹在同一個 x), 高只到切口。輸出 assets/v2/stump_<樹>.png
# 跑法: python assets/v2/make_stumps.py (之後跑 assets/coarse/make_coarse.py 產生遊戲用的粗圖)
import math
from PIL import Image, ImageDraw
from pathlib import Path

HERE = Path(__file__).parent
CUT = {"tree_pine": 104, "tree_tall": 84, "tree_s": 66, "tree_m": 88, "tree_l": 92, "tree_round": 98, "tree_dead": 96, "corrupt_tree": 64}
EDGE = (58, 36, 26, 255)  # 外框 (深棕)
MAX_RX = {"tree_l": 17}  # 大樹那一列連到根和枝, 切口只取中間樹幹那麼寬
BARK = (112, 72, 42, 255)  # 切口最外圈的樹皮
WOOD = [(214, 172, 110, 255), (196, 152, 92, 255)]  # 切口: 一圈淺一圈深
RING = (160, 112, 64, 255)  # 年輪的線
CORE = (122, 80, 46, 255)  # 中心和裂縫


def face(im, cx, cy, rx, ry, seed):
	"""凱昀 12/15: 年輪多一點、細節多一點 -> 一圈一圈的木色 + 年輪線、外圈樹皮、偏一點的中心、一條裂縫"""
	p = im.load()
	rings = max(2, round(ry / 1.7))  # 粗的樹圈數多 (照上下的高算: 每圈至少約 2 像素高, 才看得出一圈一圈)
	ox, oy = rx * 0.12 * (1 if seed % 2 else -1), ry * 0.1  # 中心不在正中間, 比較像真的
	crack = 0.6 + (seed % 7) * 0.7  # 裂縫的方向
	for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
			if not (0 <= x < im.width and 0 <= y < im.height):
				continue
			if ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 > 1.0:
				continue
			dx, dy = (x + 0.5 - cx - ox) / rx, (y + 0.5 - cy - oy) / ry
			r = (dx * dx + dy * dy) ** 0.5 * (1.0 + 0.04 * math.sin(math.atan2(dy, dx) * 3 + seed))  # 年輪稍微歪
			edge = ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2
			if edge > 0.72 and rx >= 4:
				c = BARK
			else:
				band = r * rings
				c = WOOD[int(band) % 2]
				if rx >= 4 and band % 1.0 > 0.68:
					c = RING
				if r < 0.6 / rings:
					c = CORE
			ang = math.atan2(dy, dx)
			if rx >= 6 and 0.25 < r < 0.85 and abs((ang - crack + math.pi) % (2 * math.pi) - math.pi) < 0.12 / max(r, 0.3):
				c = CORE
			p[x, y] = c


def trunk_span(p, w, y, mid):
	if p[mid, y][3] < 128:  # 中間沒東西就找最近的
		mid = min((x for x in range(w) if p[x, y][3] >= 128), key=lambda x: abs(x - mid))
	a = b = mid
	while a > 0 and p[a - 1, y][3] >= 128: a -= 1
	while b < w - 1 and p[b + 1, y][3] >= 128: b += 1
	return a, b


def keep_main(im):  # 只留最大的一塊 (切掉樹冠後散在旁邊的碎枝、碎葉不要)
	w, h = im.size
	p = im.load()
	seen, best = set(), []
	for sy in range(h):
		for sx in range(w):
			if (sx, sy) in seen or p[sx, sy][3] < 128:
				continue
			part, todo = [], [(sx, sy)]
			seen.add((sx, sy))
			while todo:
				x, y = todo.pop()
				part.append((x, y))
				for n in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
					if 0 <= n[0] < w and 0 <= n[1] < h and n not in seen and p[n][3] >= 128:
						seen.add(n)
						todo.append(n)
			if len(part) > len(best):
				best = part
	keep = set(best)
	for y in range(h):
		for x in range(w):
			if p[x, y][3] and (x, y) not in keep:
				p[x, y] = (0, 0, 0, 0)


def stump(name, cut):
	im = Image.open(HERE / f"{name}.png").convert("RGBA")
	w, h = im.size
	p = im.load()
	for y in range(cut, h):  # 樹幹以下: 綠色的葉子、草拿掉
		for x in range(w):
			r, g, b, a = p[x, y]
			if a and g >= r:
				p[x, y] = (0, 0, 0, 0)
	cols = [x for y in range(h - 6, h) for x in range(w) if p[x, y][3] >= 128]
	a, b = trunk_span(p, w, cut, round(sum(cols) / len(cols)) if cols else w // 2)
	rx = (b - a + 1) / 2
	if rx > MAX_RX.get(name, 99):
		mid, rx = (a + b) / 2, MAX_RX[name]
		a, b = mid - rx, mid + rx - 1
	ry = max(2.0, round(rx * 0.5))
	top = int(cut - ry)
	out = Image.new("RGBA", (w, h - top))
	out.alpha_composite(im.crop((0, cut, w, h)), (0, cut - top))
	ImageDraw.Draw(out).ellipse([(a + b) / 2 - rx, cut - top - ry, (a + b) / 2 + rx, cut - top + ry], fill=EDGE)  # 外框
	face(out, (a + b) / 2, cut - top, rx - 1, ry - 1, sum(name.encode()))  # 不用 hash(): 每次跑結果不同
	keep_main(out)
	out.save(HERE / f"stump_{name}.png")
	return out.size


if __name__ == "__main__":
	for n, c in CUT.items():
		print(n, stump(n, c))
