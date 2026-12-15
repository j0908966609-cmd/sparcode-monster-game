# 凱昀 12/15: 每種樹砍倒後留下自己的樹樁 (大樹的粗、小樹的細)。
# 做法: 從那棵樹的原圖 (assets/v2/tree_*.png) 留樹幹下面那一段 (CUT: 從第幾列切), 去掉綠色的葉子和草,
# 切口畫一個看得到年輪的橢圓。寬和原圖一樣 (樹幹在同一個 x), 高只到切口。輸出 assets/v2/stump_<樹>.png
# 跑法: python assets/v2/make_stumps.py (之後跑 assets/coarse/make_coarse.py 產生遊戲用的粗圖)
from PIL import Image, ImageDraw
from pathlib import Path

HERE = Path(__file__).parent
CUT = {"tree_pine": 104, "tree_tall": 84, "tree_s": 66, "tree_m": 88, "tree_l": 92, "tree_round": 98, "tree_dead": 96, "corrupt_tree": 64}
EDGE = (58, 36, 26, 255)  # 外框 (深棕)
MAX_RX = {"tree_l": 17}  # 大樹那一列連到根和枝, 切口只取中間樹幹那麼寬
FACE = [(201, 160, 98, 255), (176, 132, 76, 255)]  # 切口: 淺木色, 年輪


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
	ry = max(2.0, round(rx * 0.45))
	top = int(cut - ry)
	out = Image.new("RGBA", (w, h - top))
	out.alpha_composite(im.crop((0, cut, w, h)), (0, cut - top))
	d = ImageDraw.Draw(out)
	cx, cy = (a + b) / 2, cut - top
	d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=FACE[0], outline=EDGE)
	if rx >= 5:  # 粗的才畫得下年輪
		d.ellipse([cx - rx * 0.55, cy - ry * 0.55, cx + rx * 0.55, cy + ry * 0.55], outline=FACE[1])
	keep_main(out)
	out.save(HERE / f"stump_{name}.png")
	return out.size


if __name__ == "__main__":
	for n, c in CUT.items():
		print(n, stump(n, c))
