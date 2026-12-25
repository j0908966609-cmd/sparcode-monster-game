# 山谷兩側的岩壁 (view/cliff.gd): 和 make_voxel.py 一樣用小方塊堆, 一個方塊 = 2 個世界單位, 只留鏡頭看得到的面。
# 用法 (在專案資料夾): python assets/voxel/make_cliff.py   再跑一次 godot --headless --import
#   cliff.png 顏色, cliff_n.png 法線: 4 座左右排, 一座 160×110 格, 最下面一排 = 山腳
#   cliff_h.png 高度: 每 4×4 格取最高的 (紅色 = 幾格高), 一座 40×12, 遊戲開始時照它堆出投影子的形狀
# 顏色從 stone_node、rock_big、mossy_rock 三張圖取
import os
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__))
W, H, Z, B = 160, 110, 48, 4
hx = lambda s: np.array([int(s[i:i+2], 16) for i in (0, 2, 4)], float)
LINE, DEEP, DARK, MID, LIGHT, PALE = (hx(c) for c in ('48352e', '3a3a42', '494a50', '73716b', '849473', 'aaa28d'))
GRASS = [hx(c) for c in ('4c5825', '5e682a', '707830', '777d38')]
# 寬、從下到上每一層: 高、比下面那層往後退幾格、左邊縮幾格、右邊縮幾格
KINDS = [
	(156, [(19, 0, 0, 0), (17, 3, 4, 12), (13, 3, 5, 26), (12, 3, 22, 8)], 44, 1),
	(118, [(17, 0, 0, 0), (15, 3, 13, 3), (17, 3, 14, 4)], 40, 2),
	(86, [(22, 0, 0, 0), (17, 2, 3, 7), (21, 3, 5, 9)], 34, 3),
	(148, [(16, 0, 0, 0), (13, 3, 16, 5), (8, 4, 34, 9)], 38, 4),
]


def patches(rng, w, h, size):  # 平滑的雜訊 0～1: 一片一片的草
	g = rng.random((w // size + 3, h // size + 3))
	x, y = np.meshgrid(np.arange(w) / size, np.arange(h) / size, indexing='ij')
	i, j = x.astype(int), y.astype(int)
	f, k = (a * a * (3 - 2 * a) for a in (x - i, y - j))
	return (g[i, j] * (1 - f) + g[i + 1, j] * f) * (1 - k) + (g[i, j + 1] * (1 - f) + g[i + 1, j + 1] * f) * k


def steps(rng, n, low, high, size):  # 一段一段的高低 (一塊一塊的石頭): 每格的值, 和每格是第幾塊
	out, ids, k = np.zeros(n, int), np.zeros(n, int), 0
	x = 0
	while x < n:
		w = int(rng.integers(size[0], size[1]))
		out[x:x + w], ids[x:x + w] = rng.integers(low, high + 1), k
		x, k = x + w, k + 1
	return out, ids


def cliff(width, layers, deep, seed):
	rng = np.random.default_rng(seed * 101)
	tall = np.zeros((W, Z), int)
	flat = np.zeros((W, Z), int)  # 投影子的形狀: 每一層的頂是平的, 不然草頂上會有一條一條細細的影子
	base, top, back = (W - width) // 2, 0, 0
	info, left, right = [], base, W - base
	front = Z - 2
	for n, (up, step, lean, side) in enumerate(layers):
		wob, ids = steps(rng, W, -3, 2, (6, 17))
		tip, _ = steps(rng, W, -1, 2 if n == len(layers) - 1 else 1, (9, 22))
		front, left, right = front - step, left + lean, right - side
		top += up
		x = np.arange(W)
		ends = np.minimum(x - left, right - 1 - x)  # 兩頭往後收, 不是一刀切
		f = front + wob - np.clip(7 - ends, 0, 7)
		z = np.arange(Z)[None]
		inside = (ends[:, None] >= 0) & (z < f[:, None]) & (z >= Z - deep + n * 2 + np.clip(9 - ends, 0, 9)[:, None])
		tall = np.where(inside, np.maximum(tall, (top + tip)[:, None]), tall)
		flat = np.where(inside, np.maximum(flat, top + 2), flat)
		info.append((top - up, top, ids, rng.integers(0, 3, ids.max() + 1), rng.integers(-1, 2, ids.max() + 1)))
	# 裂縫: 幾條從上往下的深溝
	for c in rng.choice(np.arange(left + 6, right - 6), 2 if width > 100 else 1, replace=False):
		for i, x in enumerate(range(c, c + 3)):
			tall[x, Z - 16:] = np.minimum(tall[x, Z - 16:], np.maximum(tall[x, Z - 16:] - 9, 0))
	rgb, nor, kind = np.zeros((W, H, 3)), np.zeros((W, H, 3)), np.zeros((W, H), int)
	depth = np.full((W, H), -1)
	spot = rng.random((W, Z + H))
	soft = patches(rng, W, H, 9) * .7 + patches(rng, W, H, 4) * .3
	for x in range(W):
		for z in range(Z):
			t = tall[x, z]
			if t == 0:
				continue
			ahead = tall[x, z + 1] if z + 1 < Z else 0
			row = H - Z + z - t
			grassy = t >= top - 3 or soft[x, (z * 2 + t) % H] > .5
			# 朝上的面: 上層是草, 其他的層一半長草一半是石頭
			if 0 <= row < H and z + t > depth[x, row]:
				g = GRASS[2 + (soft[x, z] > .5)] if spot[x, z] < .93 else GRASS[1]
				c = g if grassy else PALE if ahead < t else LIGHT * .55 + PALE * .45
				if z + 1 < Z and ahead > t or (x and tall[x - 1, z] > t + 3):  # 靠著上面那層的牆腳: 暗
					c = c * .72
				if z and tall[x, z - 1] > t:
					c = GRASS[0] if grassy else MID
				rgb[x, row], nor[x, row], kind[x, row], depth[x, row] = c, (0, 1, 0), 1, z + t
			# 朝前的面: 一層一層的石頭
			for y in range(ahead, t):
				row = H - Z + z - y
				if not 0 <= row < H or z + y < depth[x, row]:
					continue
				lay = next((q for q in info if q[0] <= y < q[1]), info[-1])
				k = lay[2][x]
				edge = x + 1 >= W or lay[2][x + 1] != k
				first = x == 0 or lay[2][x - 1] != k
				far = t - y
				c = [MID, MID * .6 + LIGHT * .4, MID * .75 + DARK * .25][lay[3][k]]
				if far == 1:
					c = PALE
				elif far == 2 or first:
					c = LIGHT * .5 + PALE * .5 if far < 5 else c * .55 + LIGHT * .45
				bed = (y - lay[0] + lay[3][k] * 2) % 6  # 一層裡再分幾條薄的
				if bed == 0 and soft[x, y] > .42 and far > 2:
					c = c * .5 + DARK * .5
				if edge and far > 1:
					c = DARK
				if y - ahead < 3 or y - lay[0] < 1:
					c = DARK if y - ahead else DEEP
				hang = 1 + int(spot[x // 2, 60] * 5) if grassy else 0  # 草從邊緣垂下來
				if far <= hang:
					c = GRASS[1 if far == hang else 3 if far == 1 else 2]
				rgb[x, row], kind[x, row], depth[x, row] = c, 2, z + y
				nor[x, row] = (lay[4][k] * .45 + (.35 if edge else -.35 if first else 0), .25 if far < 3 else 0, 1)
	# 外框, 和其他石頭一樣描一圈深色
	on = kind > 0
	pad = np.pad(on, 1)
	rim = on & ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])
	rgb[rim] = LINE
	for ax in (0, 1):  # 前後差很多的地方也描
		for s in (1, -1):
			near = np.roll(depth, s, ax)
			hit = on & (near - depth > 9) & np.roll(on, s, ax)
			rgb[hit] = rgb[hit] * .5 + LINE * .3
	nor /= np.linalg.norm(nor, axis=-1, keepdims=True) + 1e-6
	a = np.where(on, 255, 0)[..., None]
	low = flat.reshape(W // B, B, Z // B, B).max((1, 3))
	return np.dstack([np.clip(rgb, 0, 255), a]), np.dstack([nor * 127.5 + 127.5, a]), low


parts = [cliff(*k) for k in KINDS]
for name, i in (('cliff', 0), ('cliff_n', 1)):
	Image.fromarray(np.concatenate([p[i] for p in parts], 0).astype(np.uint8).transpose(1, 0, 2)).save(f'{HERE}/{name}.png')
low = np.concatenate([p[2] for p in parts], 0).astype(np.uint8).T
Image.fromarray(np.dstack([low, low, low])).save(f'{HERE}/cliff_h.png')
