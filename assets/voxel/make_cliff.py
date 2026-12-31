# 山谷兩側的岩壁 (view/cliff.gd): 石塊在 Blender 裡堆 (blend/things.py 的 cliff), 這裡把照片拼成遊戲用的圖。一格 = 2 個世界單位
# 用法 (在專案資料夾, 先照 make_voxel.py 開頭拍好照片): PHOTOS=照片資料夾 python -X utf8 assets/voxel/make_cliff.py   再跑一次 godot --headless --import
#   cliff.png 顏色, cliff_n.png 法線: 4 座左右排, 一座 160×110 格, 最下面一排 = 山腳
#   cliff_h.png 高度: 每 4×4 格取最高的 (紅色 = 幾格高), 一座 40×12, 遊戲開始時照它堆出投影子的形狀
import os
import numpy as np
W, H, Z, B = 160, 110, 48, 4
# 寬、從下到上每一層: 高、比下面那層往後退幾格、左邊縮幾格、右邊縮幾格; 多深、亂數
KINDS = [
	(156, [(19, 0, 0, 0), (17, 3, 4, 12), (13, 3, 5, 26), (12, 3, 22, 8)], 44, 1),
	(118, [(17, 0, 0, 0), (15, 3, 13, 3), (17, 3, 14, 4)], 40, 2),
	(86, [(22, 0, 0, 0), (17, 2, 3, 7), (21, 3, 5, 9)], 34, 3),
	(148, [(16, 0, 0, 0), (13, 3, 16, 5), (8, 4, 34, 9)], 38, 4),
]


def low(width, layers, deep, _seed):  # 投影子的形狀: 每一層的頂是平的, 不然草頂上會有一條一條細細的影子
	x, z, tall = np.arange(W)[:, None], np.arange(Z)[None], np.zeros((W, Z), int)
	left, front, top = (W - width) // 2, Z - 2, 0
	right = W - left
	for n, (up, step, lean, side) in enumerate(layers):
		front, left, right, top = front - step, left + lean, right - side, top + up
		ends = np.minimum(x - left, right - 1 - x)  # 兩頭往後收
		tall = np.where((ends >= 0) & (z < front - np.clip(7 - ends, 0, 7)) & (z >= Z - deep + n * 2 + np.clip(9 - ends, 0, 9)), top + 1, tall)
	return tall.reshape(W // B, B, Z // B, B).max((1, 3))


if __name__ == "__main__":
	from PIL import Image
	import pix
	HERE = os.path.dirname(os.path.abspath(__file__))
	parts = []
	for n in range(4):
		rgb, nor, _, _, _, _ = pix.pixels(pix.load(f"{os.environ['PHOTOS']}/cliff_{n}.npz"), 8, pix.ROCK)
		a = np.where(rgb[..., 3:] > 0, 1, 0)
		parts.append((np.dstack([rgb[..., :3], a]) * 255, np.dstack([nor * .5 + .5, a]) * 255))
	for i, name in enumerate(('cliff', 'cliff_n')):
		Image.fromarray(np.concatenate([p[i] for p in parts], 0).astype(np.uint8).transpose(1, 0, 2)).save(f'{HERE}/{name}.png')
	tall = np.concatenate([low(*k) for k in KINDS], 0).astype(np.uint8).T
	Image.fromarray(np.dstack([tall, tall, tall])).save(f'{HERE}/cliff_h.png')
