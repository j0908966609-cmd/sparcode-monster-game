extends RefCounted
# 原創像素圖, 用形狀拼出來, 再自動加光影和外框。
# shortcut: 用程式產生圖, 之後有正式美術圖檔就整個換掉

const PX := 2  # 一個像素在畫面上的大小
const INK := Color("120c18")

# 地形配色: 底色, 暗色, 亮色
const BIOMES := [
	["79a63f", "6a9438", "9cc455"], ["c9a665", "b58f52", "e0c486"], ["9fb8c4", "89a4b4", "dcebf0"], ["7a5a4e", "69493f", "9c7a62"],
]
# 地形塊配色: 底, 紋路, 邊
const PATCHES := {"沼澤": ["3b4a2a", "5d6e34", "262f1c"], "冰面": ["8fc6dd", "e4f6fb", "5b8fb0"], "熔岩": ["c4461f", "ffb23e", "4a1d16"], "岩石": ["767a90", "b9bccb", "2c2d3d"]}

# ---- 畫筆 ----
static func canvas(w: int, h: int) -> Image:
	return Image.create_empty(w, h, false, Image.FORMAT_RGBA8)

static func dot(img: Image, x: int, y: int, c: String) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, Color(c))

static func box(img: Image, x: int, y: int, w: int, h: int, c: String) -> void:
	img.fill_rect(Rect2i(x, y, w, h), Color(c))

static func oval(img: Image, cx: float, cy: float, rx: float, ry: float, c: String) -> void:
	for y in range(int(cy - ry), int(cy + ry) + 1):
		for x in range(int(cx - rx), int(cx + rx) + 1):
			if pow((x - cx) / rx, 2) + pow((y - cy) / ry, 2) <= 1.0:
				dot(img, x, y, c)

static func line(img: Image, a: Vector2, b: Vector2, thick: int, c: String) -> void:
	for i in int(a.distance_to(b)) + 1:
		var p := a.move_toward(b, i)
		box_clip(img, int(p.x) - thick / 2, int(p.y) - thick / 2, thick, c)

static func box_clip(img: Image, x: int, y: int, size: int, c: String) -> void:
	for dy in size:
		for dx in size:
			dot(img, x + dx, y + dy, c)

static func poly(img: Image, points: Array, c: String) -> void:
	var shape := PackedVector2Array(points)
	for y in img.get_height():
		for x in img.get_width():
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), shape):
				dot(img, x, y, c)

# 野外看到的小號版本: 像素大小不變, 整個縮一半
static func small(t: Texture2D) -> ImageTexture:
	var img := t.get_image()
	img.resize(img.get_width() / (PX * 2), img.get_height() / (PX * 2), Image.INTERPOLATE_NEAREST)
	return upscale(img)

static func stairs() -> ImageTexture:
	var img := canvas(28, 28)
	box(img, 1, 1, 26, 26, "2a1c14")
	for i in 5:
		box(img, 4, 3 + i * 5, 20, 4, ["c09a68", "a8845a", "8c6c48", "6c5038", "4c3826"][i])
		box(img, 4, 3 + i * 5, 20, 1, ["e4c490", "caa876", "ac8c64", "8a6c4c", "665038"][i])
	box(img, 1, 1, 3, 26, "7a5434")
	box(img, 24, 1, 3, 26, "7a5434")
	return finish(img)

static func upscale(img: Image) -> ImageTexture:
	img.resize(img.get_width() * PX, img.get_height() * PX, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)

# 左上亮、右下暗、外圈描黑邊
static func finish(img: Image) -> ImageTexture:
	var src := img.duplicate() as Image
	var w := img.get_width()
	var h := img.get_height()
	var solid := func(x: int, y: int) -> bool:
		return x >= 0 and y >= 0 and x < w and y < h and src.get_pixel(x, y).a > 0.5
	for y in h:
		for x in w:
			if solid.call(x, y):
				if not solid.call(x + 2, y) or not solid.call(x, y + 2):
					img.set_pixel(x, y, src.get_pixel(x, y).darkened(0.28))
				elif not solid.call(x - 2, y) or not solid.call(x, y - 2):
					img.set_pixel(x, y, src.get_pixel(x, y).lightened(0.2))
			elif solid.call(x - 1, y) or solid.call(x + 1, y) or solid.call(x, y - 1) or solid.call(x, y + 1):
				img.set_pixel(x, y, INK)
	return upscale(img)

# ---- 人物 ----
# kind: 獵人 / 蠻兵 / 術士 / soldier / merchant, step: 走路的第幾格
static func person(kind: String, step: int) -> ImageTexture:
	var img := canvas(32, 36)
	var skin := "e8b48c"
	var lift := 2 if step == 1 else 0
	# 腿和靴子
	box(img, 11, 25, 4, 7 - lift, "3a2c3e")
	box(img, 18, 25, 4, 5 + lift, "3a2c3e")
	box(img, 10, 30 - lift, 6, 3, "6b4226")
	box(img, 17, 28 + lift, 6, 3, "6b4226")
	if kind == "獵人":
		poly(img, [Vector2(9, 15), Vector2(23, 15), Vector2(27, 28), Vector2(5, 28)], "2f6b45")  # 披風
		box(img, 11, 16, 11, 11, "9a6a3c")
		line(img, Vector2(11, 16), Vector2(21, 26), 2, "4a2e1c")  # 箭袋背帶
		oval(img, 16, 10, 8, 8, "2f6b45")  # 兜帽
		oval(img, 17, 12, 5, 4.5, skin)
		line(img, Vector2(5, 11), Vector2(7, 6), 2, "e8e0c8")  # 箭羽
		line(img, Vector2(26, 9), Vector2(30, 18), 2, "c08a4a")  # 弓
		line(img, Vector2(30, 18), Vector2(26, 28), 2, "c08a4a")
		line(img, Vector2(26, 9), Vector2(26, 28), 1, "e8e0c8")
	elif kind == "蠻兵":
		box(img, 7, 15, 19, 12, "a83a3a")
		box(img, 7, 22, 19, 3, "5a3a24")
		box(img, 15, 22, 4, 3, "ffd45e")
		oval(img, 7, 17, 4, 4, "8a8fa6")  # 護肩
		oval(img, 25, 17, 4, 4, "8a8fa6")
		oval(img, 16, 10, 7, 6, skin)
		poly(img, [Vector2(10, 11), Vector2(23, 11), Vector2(16, 21)], "d9702c")  # 大鬍子
		oval(img, 16, 6, 8, 4, "8a8fa6")  # 角盔
		poly(img, [Vector2(9, 7), Vector2(3, 0), Vector2(11, 3)], "f0e4c4")
		poly(img, [Vector2(23, 7), Vector2(29, 0), Vector2(21, 3)], "f0e4c4")
		line(img, Vector2(28, 12), Vector2(28, 30), 2, "8a5a34")  # 戰斧
		poly(img, [Vector2(28, 11), Vector2(32, 9), Vector2(32, 21), Vector2(28, 18)], "c8ccdc")
	elif kind == "術士":
		poly(img, [Vector2(11, 15), Vector2(22, 15), Vector2(26, 31), Vector2(7, 31)], "5b3a99")  # 長袍
		line(img, Vector2(16, 16), Vector2(16, 30), 2, "ffd45e")
		oval(img, 16, 12, 5.5, 5, skin)
		poly(img, [Vector2(12, 14), Vector2(21, 14), Vector2(16, 22)], "d8d4e8")
		oval(img, 16, 8, 11, 2.5, "3c2470")  # 尖帽
		poly(img, [Vector2(10, 8), Vector2(22, 8), Vector2(20, 0), Vector2(14, 2)], "3c2470")
		box(img, 11, 6, 11, 2, "ffd45e")
		line(img, Vector2(27, 8), Vector2(27, 31), 2, "8a5a34")  # 法杖
		oval(img, 27, 6, 3.5, 3.5, "7ef2e0")
		dot(img, 26, 5, "ffffff")
	elif kind == "soldier":
		box(img, 10, 15, 13, 12, "7a7f98")
		box(img, 10, 22, 13, 2, "3a2c3e")
		oval(img, 16, 11, 5.5, 5, skin)
		oval(img, 16, 7, 7, 5, "a9aec2")
		box(img, 15, 2, 3, 4, "c8434a")
		line(img, Vector2(27, 4), Vector2(27, 30), 2, "8a5a34")  # 長矛
		poly(img, [Vector2(27, 0), Vector2(30, 6), Vector2(24, 6)], "e4e8f4")
		oval(img, 8, 21, 5, 6, "3f6fb6")  # 盾
		oval(img, 8, 21, 2, 2, "ffd45e")
	else:
		box(img, 10, 15, 13, 13, "c28a2e")
		oval(img, 16, 11, 6, 5, skin)
		oval(img, 16, 7, 8, 3, "7a3a2c")
		oval(img, 7, 22, 5, 6, "9a7a4a")  # 大包袱
	if kind != "蠻兵":
		dot(img, 15, 11, "120c18")
		dot(img, 15, 12, "120c18")
	dot(img, 19, 9 if kind == "蠻兵" else 11, "120c18")
	dot(img, 19, 10 if kind == "蠻兵" else 12, "120c18")
	if kind == "蠻兵":
		dot(img, 14, 9, "120c18")
		dot(img, 14, 10, "120c18")
	return finish(img)

# 黑潮裡爬出來的怪
static func monster(step: int) -> ImageTexture:
	var img := canvas(30, 28)
	var sway := 2 if step == 1 else -2
	for i in 4:
		var x := 6 + i * 6
		line(img, Vector2(x, 19), Vector2(x + (sway if i % 2 == 0 else -sway), 26), 3, "241236")
	oval(img, 15, 15 + step, 11, 9 - step * 0.5, "3d1f5c")
	oval(img, 13, 12 + step, 7, 5, "55297a")
	poly(img, [Vector2(7, 10), Vector2(4, 1), Vector2(12, 7)], "241236")
	poly(img, [Vector2(23, 10), Vector2(26, 1), Vector2(18, 7)], "241236")
	box(img, 9, 12 + step, 4, 3, "7ef2e0")
	box(img, 18, 12 + step, 4, 3, "7ef2e0")
	for i in 5:
		box(img, 10 + i * 2, 19 + step, 1, 2, "e8e0f4")
	return finish(img)

# ---- 立體塑形: 先畫剪影, 再依離邊緣的距離算出弧面和光影 ----
const SKIN := ["1c282c", "283a3e", "354d4f", "456260", "577870", "6f9280", "8dac8e"]

static func stamp(mask: PackedByteArray, w: int, h: int, c: Vector2, rx: float, ry: float) -> void:
	for y in range(maxi(0, int(c.y - ry)), mini(h, int(c.y + ry) + 2)):
		for x in range(maxi(0, int(c.x - rx)), mini(w, int(c.x + rx) + 2)):
			if pow((x - c.x) / rx, 2) + pow((y - c.y) / ry, 2) <= 1.0:
				mask[y * w + x] = 1

static func bezier(a: Vector2, m: Vector2, b: Vector2, t: float) -> Vector2:
	return a.lerp(m, t).lerp(m.lerp(b, t), t)

# 每個像素離剪影邊緣多遠
static func distances(mask: PackedByteArray, w: int, h: int) -> PackedFloat32Array:
	var d := PackedFloat32Array()
	d.resize(w * h)
	for i in w * h:
		d[i] = 999.0 if mask[i] == 1 else 0.0
	for y in range(1, h - 1):
		for x in range(1, w - 1):
			var i := y * w + x
			d[i] = minf(d[i], minf(minf(d[i - 1] + 1, d[i - w] + 1), minf(d[i - w - 1] + 1.4, d[i - w + 1] + 1.4)))
	for y in range(h - 2, 0, -1):
		for x in range(w - 2, 0, -1):
			var i := y * w + x
			d[i] = minf(d[i], minf(minf(d[i + 1] + 1, d[i + w] + 1), minf(d[i + w + 1] + 1.4, d[i + w - 1] + 1.4)))
	return d

static func sculpt(mask: PackedByteArray, w: int, h: int, ramp: Array, depth: float) -> Image:
	var d := distances(mask, w, h)
	var z := PackedFloat32Array()
	z.resize(w * h)
	for i in w * h:
		var k := minf(d[i], depth)
		z[i] = sqrt(maxf(0.0, depth * depth - (depth - k) * (depth - k)))
	var img := canvas(w, h)
	var light := Vector3(-0.45, -0.65, 0.62).normalized()
	var noise := FastNoiseLite.new()
	noise.seed = 4
	noise.frequency = 0.045
	for y in range(1, h - 1):
		for x in range(1, w - 1):
			var i := y * w + x
			if mask[i] == 0:
				continue
			var normal := Vector3((z[i - 1] - z[i + 1]) * 0.5, (z[i - w] - z[i + w]) * 0.5, 1.0).normalized()
			var level := clampf(normal.dot(light) + noise.get_noise_2d(x, y) * 0.22, 0.0, 1.0) * (ramp.size() - 1)
			level += (((x % 2) * 2 + (y % 2) * 3) % 4) / 4.0 - 0.375  # 抖色讓漸層柔和
			img.set_pixel(x, y, Color(ramp[clampi(int(round(level)), 0, ramp.size() - 1)]))
	return img

static func outline(img: Image) -> void:
	var src := img.duplicate() as Image
	for y in range(1, img.get_height() - 1):
		for x in range(1, img.get_width() - 1):
			if src.get_pixel(x, y).a < 0.5 and (src.get_pixel(x - 1, y).a > 0.5 or src.get_pixel(x + 1, y).a > 0.5 or src.get_pixel(x, y - 1).a > 0.5 or src.get_pixel(x, y + 1).a > 0.5):
				img.set_pixel(x, y, INK)

static func tint(img: Image, x: int, y: int, amount: float) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		var c := img.get_pixel(x, y)
		if c.a > 0.5:
			img.set_pixel(x, y, c.lightened(amount) if amount > 0 else c.darkened(-amount))

# 鱗片: 每片下緣陰影、上緣反光
static func scales(img: Image, rng: RandomNumberGenerator) -> void:
	var row := 0
	for gy in range(4, img.get_height(), 6):
		row += 1
		for gx in range(4 + (row % 2) * 4, img.get_width(), 8):
			var c := Vector2(gx + rng.randi_range(-1, 1), gy + rng.randi_range(-1, 1))
			var r := rng.randf_range(3.0, 4.2)
			for i in 9:
				var p := c + Vector2.from_angle(PI * 0.1 + PI * 0.8 * i / 8) * r
				tint(img, int(p.x), int(p.y), -0.24)
				tint(img, int(p.x), int(p.y - r - 1), 0.1)

static func curve(img: Image, a: Vector2, m: Vector2, b: Vector2, thick: float, tip: float, c: String) -> void:
	for i in 41:
		var t := i / 40.0
		var p := bezier(a, m, b, t)
		var r := lerpf(thick, tip, t)
		oval(img, p.x, p.y, maxf(r, 0.6), maxf(r, 0.6), c)

# 角和骨板: 彎的, 有亮面和紋路
static func horn(img: Image, a: Vector2, m: Vector2, b: Vector2, thick: float) -> void:
	curve(img, a, m, b, thick + 1.2, 1.6, "120c18")
	curve(img, a, m, b, thick, 0.7, "b39a72")
	curve(img, a + Vector2(-1, -1), m + Vector2(-1, -1), b, thick * 0.5, 0.6, "e6d6ac")
	for t in [0.2, 0.36, 0.52, 0.68]:
		var p := bezier(a, m, b, t)
		var across := bezier(a, m, b, t + 0.05).direction_to(p).orthogonal() * lerpf(thick, 0.7, t)
		line(img, p - across, p + across, 1, "8a7050")

static func mossy_rock(img: Image, x: float, y: float, r: float) -> void:
	oval(img, x + 1, y + 2, r + 1, r * 0.8 + 1, "1c282c")
	oval(img, x, y, r, r * 0.8, "6a7270")
	oval(img, x - r * 0.25, y - r * 0.25, r * 0.6, r * 0.45, "97a098")
	oval(img, x - r * 0.1, y - r * 0.55, r * 0.7, r * 0.3, "5f8c3c")
	oval(img, x - r * 0.25, y - r * 0.65, r * 0.35, r * 0.18, "8cb44c")

# 2.5D 巨獸: 由後往前一層層疊, 每層各自打光、投影。圖的中心偏移見 BEAST_CENTER
const BEAST_CENTER := Vector2(262, 172)
const BEAST_SIZE := Vector2i(560, 350)

static func empty_mask(w: int, h: int) -> PackedByteArray:
	var mask := PackedByteArray()
	mask.resize(w * h)
	return mask

# 把一個部位疊上去, 並在下面的部位投下影子
static func layer(img: Image, part: Image, cast := Vector2i(7, 10)) -> void:
	outline(part)
	for y in part.get_height():
		for x in part.get_width():
			if part.get_pixel(x, y).a > 0.5:
				var sx := x + cast.x
				var sy := y + cast.y
				if sx < img.get_width() and sy < img.get_height() and (sx >= part.get_width() or sy >= part.get_height() or part.get_pixel(sx, sy).a < 0.5):
					tint(img, sx, sy, -0.3)
	img.blend_rect(part, Rect2i(Vector2i.ZERO, part.get_size()), Vector2i.ZERO)

static func tube(mask: PackedByteArray, w: int, h: int, pts: Array, from_r: float, to_r: float) -> void:
	for i in 121:
		var t := i / 120.0
		var r := lerpf(from_r, to_r, t)
		stamp(mask, w, h, bezier(pts[0], pts[1], pts[2], t), r, r)

# 沿著管狀部位的下緣上淺色肚皮和橫紋
static func belly(img: Image, pts: Array, from_r: float, to_r: float) -> void:
	for i in range(2, 98):
		var t := i / 100.0
		var p := bezier(pts[0], pts[1], pts[2], t)
		var dir := p.direction_to(bezier(pts[0], pts[1], pts[2], t + 0.01))
		var under := dir.orthogonal()
		if under.y < 0:
			under = -under
		var r := lerpf(from_r, to_r, t)
		for k in range(int(r * 0.34), int(r * 0.97)):
			for along in 3:
				var q := p + under * k + dir * along
				var x := int(q.x)
				var y := int(q.y)
				if x > 0 and y > 0 and x < img.get_width() and y < img.get_height() and img.get_pixel(x, y).a > 0.5:
					var shade := Color("c9b88a").darkened(clampf((k / r - 0.34) * 0.75, 0.0, 0.5))
					img.set_pixel(x, y, shade.darkened(0.25) if i % 6 == 0 else shade)

static func ledge(u: float, a: float, b: float) -> float:
	return b * pow(maxf(0.0, 1.0 - pow(absf(u), 3.0)), 1.0 / 3.0)

static func plateau(img: Image, c: Vector2, rng: RandomNumberGenerator, grain: FastNoiseLite) -> void:
	var w := img.get_width()
	var h := img.get_height()
	# 4. 背上的土地, 前緣看得到泥土斷面
	var part := canvas(w, h)
	for x in range(int(c.x) - 128, int(c.x) + 129):
		var u := (x - c.x) / 126.0
		var edge := ledge(u, 126.0, 87.0) + grain.get_noise_2d(x, 0) * 4.0
		var cliff := int(12.0 * sqrt(maxf(0.0, 1.0 - u * u * u * u))) + int(grain.get_noise_2d(x * 3, 50) * 3.0)
		for y in range(int(c.y - edge), int(c.y + edge) + 1):
			var n := grain.get_noise_2d(x * 0.6, y * 0.6)
			var green := "6a8a40" if n > 0.15 else ("5c7a38" if n > -0.15 else "506b33")
			if Vector2(x - c.x, y - c.y).length() < 46 + n * 24:
				green = "8e7e5a" if n > 0.0 else "807050"
			if y < c.y - edge + 3:
				green = "9ab852"  # 後緣受光
			dot(part, x, y, green)
		for k in cliff:
			var soil := "86602e" if k < 3 else ("6a4830" if k < 7 else "4a3224")
			if (x * 5 + k * 3) % 13 == 0:
				soil = "9c7a50"
			dot(part, x, int(c.y + edge) + k, soil)
		dot(part, x, int(c.y + edge) - 1, "a4c25a")
	for i in 520:
		var off := Vector2(rng.randf_range(-112, 112), rng.randf_range(-76, 70))
		if off.length() > 52:
			var p := c + off
			if part.get_pixel(int(p.x), int(p.y)).a > 0.5:
				dot(part, int(p.x), int(p.y), "86a64a")
				dot(part, int(p.x), int(p.y) - 1, "9cba56")
				dot(part, int(p.x) + 2, int(p.y), "86a64a")
				if i % 31 == 0:
					box(part, int(p.x), int(p.y) - 3, 2, 2, "f4d86a" if i % 2 == 0 else "f4ecd8")
	for i in 26:  # 石板路
		var p := c + Vector2.from_angle(i * TAU / 26 + 0.1) * Vector2(40, 30)
		oval(part, p.x, p.y + 1, 4.5, 3.0, "5a5240")
		oval(part, p.x - 1, p.y - 1, 3.6, 2.2, "b0a484")
	layer(img, part, Vector2i(4, 9))
	for i in 30:  # 邊緣的岩石、灌木、垂下的藤蔓
		var angle := i * TAU / 30 + rng.randf_range(-0.07, 0.07)
		var dir := Vector2.from_angle(angle)
		var reach := pow(pow(absf(dir.x) / 126.0, 3.0) + pow(absf(dir.y) / 87.0, 3.0), -1.0 / 3.0)
		var p := c + dir * reach * 0.97
		if i % 3 == 0 and dir.y > 0.1:
			for k in 3:
				var from := p + Vector2(rng.randf_range(-8, 8), 5)
				var to := from + Vector2(rng.randf_range(-4, 4), rng.randf_range(16, 34))
				curve(img, from, from.lerp(to, 0.5) + Vector2(rng.randf_range(-5, 5), 0), to, 1.3, 0.5, "3c6428" if k != 1 else "6a9a3a")
		if i % 2 == 0:
			mossy_rock(img, p.x, p.y - 2, rng.randf_range(4, 8))
		else:
			leaves(img, rng, p.x, p.y - 4, rng.randf_range(5, 9), ["2f5c30", "467a34", "7ca842"])

static func beast() -> ImageTexture:
	var w := BEAST_SIZE.x
	var h := BEAST_SIZE.y
	var c := BEAST_CENTER
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var grain := FastNoiseLite.new()
	grain.seed = 12
	grain.frequency = 0.06
	var img := canvas(w, h)

	# 1. 尾巴 (從身體後面垂到地上)
	var tail := [c + Vector2(-100, 36), c + Vector2(-210, 22), c + Vector2(-250, 118)]
	var mask := empty_mask(w, h)
	tube(mask, w, h, tail, 42, 3)
	var part := sculpt(mask, w, h, SKIN, 30.0)
	scales(part, rng)
	belly(part, tail, 42, 3)
	for i in 8:
		var t := 0.2 + 0.09 * i
		var p := bezier(tail[0], tail[1], tail[2], t)
		var r := lerpf(42, 3, t)
		horn(part, p + Vector2(0, -r * 0.8), p + Vector2(-r * 0.1, -r * 1.15), p + Vector2(-r * 0.45, -r * 1.2), r * 0.14 + 0.8)
	layer(img, part)

	# 背後那一側的大骨板, 被身體擋住下半截
	for i in 9:
		var u := -0.8 + i * 0.2
		var base := Vector2(c.x + u * 142.0, c.y - ledge(u, 142.0, 98.0) + 12)
		var tall := 42.0 - absf(u) * 14.0
		horn(img, base, base + Vector2(-4, -tall * 0.8), base + Vector2(-18, -tall), 8.0 - absf(u) * 2.0)

	# 2. 身體側面: 像一個厚桶, 上亮下暗
	part = canvas(w, h)
	var half := 142.0
	for x in range(int(c.x - half), int(c.x + half) + 1):
		var u := (x - c.x) / half
		var edge := ledge(u, half, 98.0)
		var thick := 58.0 * pow(maxf(0.0, 1.0 - pow(absf(u), 6.0)), 0.4) + sin(u * 11.0) * 2.0
		for y in range(int(c.y - edge), int(c.y + edge + thick) + 1):
			var t := clampf((y - c.y - edge) / maxf(thick, 1.0), 0.0, 1.0)
			var level := 4.6 - t * 4.4 - u * 1.5 - maxf(0.0, absf(u) - 0.8) * 6.0 + grain.get_noise_2d(x, y) * 1.2
			if t > 0.86:
				level += 1.2  # 地面反光
			level += (((x % 2) * 2 + (y % 2) * 3) % 4) / 4.0 - 0.375
			dot(part, x, y, SKIN[clampi(int(round(level)), 0, SKIN.size() - 1)])
	scales(part, rng)
	for i in 15:  # 側面一排大甲片, 越往兩端越窄 (透視)
		var u := -0.93 + i * 0.133
		var x := c.x + u * half
		var y := c.y + ledge(u, half, 98.0) + 14
		var wide := 11.0 * sqrt(1.0 - u * u * 0.8)
		# 一片壓一片的尖底甲片
		poly(part, [Vector2(x - wide, y - 6), Vector2(x + wide, y - 6), Vector2(x + wide * 0.8, y + 10), Vector2(x, y + 22), Vector2(x - wide * 0.8, y + 10)], "1c282c")
		poly(part, [Vector2(x - wide + 1, y - 7), Vector2(x + wide - 1, y - 7), Vector2(x + wide * 0.7, y + 8), Vector2(x, y + 18), Vector2(x - wide * 0.7, y + 8)], "456260" if u < 0.2 else "354d4f")
		line(part, Vector2(x - wide * 0.5, y - 4), Vector2(x - 1, y + 13), 2, "6f9280" if u < 0.2 else "577870")
	layer(img, part)

	# 3. 肩膀和臀部的肌肉隆起
	for hip in [Vector2(-92, 108), Vector2(86, 108)]:
		mask = empty_mask(w, h)
		stamp(mask, w, h, c + hip, 40, 34)
		part = sculpt(mask, w, h, SKIN, 32.0)
		scales(part, rng)
		layer(img, part, Vector2i(8, 8))

	plateau(img, c, rng, grain)

	# 5. 抬起的脖子
	var neck := [c + Vector2(122, 70), c + Vector2(214, 62), c + Vector2(206, -70)]
	mask = empty_mask(w, h)
	tube(mask, w, h, neck, 40, 20)
	part = sculpt(mask, w, h, SKIN, 28.0)
	scales(part, rng)
	belly(part, [neck[0] + Vector2(5, 4), neck[1] + Vector2(8, 6), neck[2] + Vector2(8, 0)], 36, 19)
	layer(img, part, Vector2i(-9, 11))

	# 6. 頭: 遠側角 → 下顎 → 頭顱 → 吻部, 3/4 角度
	var head := c + Vector2(214, -86)
	horn(img, head + Vector2(14, -18), head + Vector2(14, -50), head + Vector2(-6, -70), 4.5)
	mask = empty_mask(w, h)
	tube(mask, w, h, [head + Vector2(0, 18), head + Vector2(28, 34), head + Vector2(54, 28)], 13, 7)
	part = sculpt(mask, w, h, SKIN, 10.0)
	layer(img, part)
	for k in 7:  # 苔鬚
		var from := head + Vector2(4 + k * 7, 36 - absi(k - 3))
		curve(img, from, from + Vector2(-3, 9), from + Vector2(-2 - k % 3 * 2, 15 + (k * 5) % 9), 1.5, 0.5, "5f8c3c" if k % 2 == 0 else "8cb44c")
	mask = empty_mask(w, h)
	stamp(mask, w, h, head, 31, 27)
	tube(mask, w, h, [head + Vector2(10, 4), head + Vector2(34, 6), head + Vector2(52, 14)], 20, 11)
	part = sculpt(mask, w, h, SKIN, 20.0)
	scales(part, rng)
	for k in 4:  # 嘴縫上的牙
		var tooth := head + Vector2(18 + k * 11, 22 - k)
		poly(part, [tooth + Vector2(-3, 0), tooth + Vector2(3, 0), tooth + Vector2(0, 8)], "f0e8d0")
	curve(part, head + Vector2(-2, 19), head + Vector2(28, 26), head + Vector2(60, 18), 1.4, 0.9, "120c18")
	layer(img, part)
	mask = empty_mask(w, h)  # 鼻頭
	stamp(mask, w, h, head + Vector2(49, 9), 12, 9)
	part = sculpt(mask, w, h, SKIN, 9.0)
	oval(part, head.x + 52, head.y + 6, 3.5, 2.5, "120c18")
	img.blend_rect(part, Rect2i(0, 0, w, h), Vector2i.ZERO)
	oval(img, head.x + 14, head.y - 3, 10, 8, "120c18")
	oval(img, head.x + 15, head.y - 2, 8, 6, "e8941e")
	oval(img, head.x + 16, head.y - 3, 6, 4, "ffd45e")
	box(img, int(head.x) + 15, int(head.y) - 7, 3, 10, "120c18")
	box(img, int(head.x) + 11, int(head.y) - 5, 2, 2, "ffffff")
	mask = empty_mask(w, h)  # 凸出的眉骨, 在眼睛上投影
	tube(mask, w, h, [head + Vector2(-8, -11), head + Vector2(14, -22), head + Vector2(34, -7)], 7, 4)
	part = sculpt(mask, w, h, SKIN, 7.0)
	layer(img, part, Vector2i(2, 5))
	horn(img, head + Vector2(-8, -18), head + Vector2(-28, -50), head + Vector2(-62, -50), 7.0)
	for k in 3:  # 臉頰棘刺
		horn(img, head + Vector2(-20, 4 + k * 8), head + Vector2(-34, 6 + k * 9), head + Vector2(-40, 14 + k * 10), 3.0)
	outline(img)
	return upscale(img)

# 柱子一樣的腿: 圓柱打光 + 腳掌 + 爪
static func leg() -> ImageTexture:
	var w := 70
	var h := 84
	var mask := empty_mask(w, h)
	for i in 41:
		var t := i / 40.0
		stamp(mask, w, h, Vector2(35, lerpf(16, 62, t)), lerpf(27, 19, minf(t * 1.6, 1.0)), 13)
	stamp(mask, w, h, Vector2(38, 69), 29, 11)
	var img := sculpt(mask, w, h, SKIN, 24.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	scales(img, rng)
	for k in 3:  # 關節皺褶
		curve(img, Vector2(18, 44 + k * 6), Vector2(35, 50 + k * 6), Vector2(52, 44 + k * 6), 0.8, 0.8, "1c282c")
	for k in 4:
		horn(img, Vector2(16 + k * 14, 71), Vector2(19 + k * 14, 79), Vector2(23 + k * 14, 80), 4.2)
	outline(img)
	return upscale(img)

# ---- 巨龜: 背上是苔殼小山 ----
const SHELL := ["2a2318", "43372a", "5b4b34", "756240", "917c4e", "ae9862"]
const HIDE := ["26331f", "37492b", "4b6238", "627d46", "7b9756", "99b06c"]

# 殼緣的一塊龜甲
static func scute(img: Image, x: float, y: float, wide: float, tall: float, light: int) -> void:
	var hex := func(grow: float) -> Array:
		return [Vector2(x - wide - grow, y - tall * 0.4), Vector2(x - wide * 0.45, y - tall - grow), Vector2(x + wide * 0.45, y - tall - grow), Vector2(x + wide + grow, y - tall * 0.4), Vector2(x + wide * 0.7, y + tall * 0.7 + grow), Vector2(x - wide * 0.7, y + tall * 0.7 + grow)]
	poly(img, hex.call(1.8), SHELL[0])
	poly(img, hex.call(0.0), SHELL[clampi(light, 1, 5)])
	line(img, Vector2(x - wide * 0.5, y - tall * 0.75), Vector2(x + wide * 0.35, y - tall * 0.75), 2, SHELL[clampi(light + 1, 1, 5)])
	for ring in [0.62, 0.3]:  # 年輪紋
		curve(img, Vector2(x - wide * ring, y - tall * ring * 0.6), Vector2(x, y + tall * ring), Vector2(x + wide * ring, y - tall * ring * 0.6), 0.7, 0.7, SHELL[clampi(light - 1, 0, 5)])

static func turtle() -> ImageTexture:
	var w := BEAST_SIZE.x
	var h := BEAST_SIZE.y
	var c := BEAST_CENTER
	var rng := RandomNumberGenerator.new()
	rng.seed = 19
	var grain := FastNoiseLite.new()
	grain.seed = 12
	grain.frequency = 0.06
	var img := canvas(w, h)
	# 小尾巴
	var mask := empty_mask(w, h)
	tube(mask, w, h, [c + Vector2(-130, 52), c + Vector2(-178, 58), c + Vector2(-196, 88)], 20, 3)
	var part := sculpt(mask, w, h, HIDE, 14.0)
	scales(part, rng)
	layer(img, part)
	# 殼的側面: 厚厚一圈
	part = canvas(w, h)
	var half := 154.0
	for x in range(int(c.x - half), int(c.x + half) + 1):
		var u := (x - c.x) / half
		var edge := ledge(u, half, 106.0)
		var thick := 44.0 * pow(maxf(0.0, 1.0 - pow(absf(u), 6.0)), 0.4)
		for y in range(int(c.y - edge), int(c.y + edge + thick) + 1):
			var t := clampf((y - c.y - edge) / maxf(thick, 1.0), 0.0, 1.0)
			var level := 3.6 - t * 3.0 - u * 1.2 + grain.get_noise_2d(x, y) * 1.1
			level += (((x % 2) * 2 + (y % 2) * 3) % 4) / 4.0 - 0.375
			dot(part, x, y, SHELL[clampi(int(round(level)), 0, 5)])
	for i in 13:  # 後緣和側緣的甲片
		var angle := PI * 0.86 + i * PI * 1.28 / 12
		var dir := Vector2.from_angle(angle)
		var reach := pow(pow(absf(dir.x) / half, 3.0) + pow(absf(dir.y) / 106.0, 3.0), -1.0 / 3.0)
		var p := c + dir * (reach - 12)
		scute(part, p.x, p.y, 17, 13, 4 if dir.x < 0.2 else 3)
	for i in 9:  # 前面一排大甲片
		var u := -0.88 + i * 0.22
		var wide := 17.0 * sqrt(1.0 - u * u * 0.7)
		scute(part, c.x + u * half, c.y + ledge(u, half, 106.0) + 17, wide, 17, 4 if u < 0.1 else 3)
	for i in 70:  # 殼上的青苔
		var u := rng.randf_range(-0.9, 0.9)
		var x := c.x + u * half
		var y := c.y + ledge(u, half, 106.0) + rng.randf_range(0, 14)
		oval(part, x, y, rng.randf_range(2, 6), rng.randf_range(1, 3), "5c7a38" if i % 3 else "86a64a")
	for x in range(int(c.x - half) + 8, int(c.x + half) - 8):  # 突出的下緣
		var u := (x - c.x) / half
		var y := int(c.y + ledge(u, half, 106.0) + 40.0 * pow(maxf(0.0, 1.0 - pow(absf(u), 6.0)), 0.4))
		box(part, x, y - 3, 1, 3, SHELL[4] if x < c.x else SHELL[3])
		box(part, x, y, 1, 4, SHELL[1])
	layer(img, part)
	plateau(img, c, rng, grain)
	# 短脖子和圓圓的頭, 位置低
	var neck := [c + Vector2(120, 82), c + Vector2(166, 86), c + Vector2(190, 44)]
	mask = empty_mask(w, h)
	tube(mask, w, h, neck, 28, 23)
	part = sculpt(mask, w, h, HIDE, 22.0)
	scales(part, rng)
	for k in 4:
		var p := bezier(neck[0], neck[1], neck[2], 0.4 + k * 0.14)
		curve(part, p + Vector2(-20, 4), p + Vector2(-2, 18), p + Vector2(20, 6), 0.8, 0.8, HIDE[1])
	layer(img, part, Vector2i(-8, 10))
	var head := c + Vector2(204, 26)
	mask = empty_mask(w, h)
	stamp(mask, w, h, head, 36, 30)
	stamp(mask, w, h, head + Vector2(24, 8), 24, 20)
	part = sculpt(mask, w, h, HIDE, 26.0)
	scales(part, rng)
	for spot in [Vector2(-16, -18), Vector2(0, -24), Vector2(-24, -4), Vector2(14, -22)]:
		oval(part, head.x + spot.x, head.y + spot.y, 7, 5, HIDE[2])
		oval(part, head.x + spot.x - 1, head.y + spot.y - 1, 4, 2.5, HIDE[4])
	curve(part, head + Vector2(2, 17), head + Vector2(26, 26), head + Vector2(47, 12), 1.4, 1.0, HIDE[0])  # 微笑的嘴
	dot(part, int(head.x) + 42, int(head.y) + 2, HIDE[0])
	box(part, int(head.x) + 41, int(head.y), 2, 2, HIDE[0])
	layer(img, part)
	oval(img, head.x + 14, head.y - 6, 9, 9, "1a140e")  # 溫和的大眼睛
	oval(img, head.x + 14, head.y - 5, 7, 7, "5a3a1c")
	oval(img, head.x + 15, head.y - 5, 5, 5, "1a140e")
	box(img, int(head.x) + 11, int(head.y) - 10, 4, 4, "ffffff")
	box(img, int(head.x) + 17, int(head.y) - 3, 2, 2, "ffe9b0")
	curve(img, head + Vector2(3, -13), head + Vector2(14, -20), head + Vector2(26, -11), 3.0, 2.0, HIDE[2])  # 眼皮
	curve(img, head + Vector2(2, -17), head + Vector2(13, -25), head + Vector2(27, -15), 2.6, 1.0, "86a64a")  # 苔眉
	leaves(img, rng, head.x - 12, head.y - 28, 8, ["2f5c30", "467a34", "7ca842"])
	outline(img)
	return upscale(img)

static func turtle_leg() -> ImageTexture:
	var w := 70
	var h := 66
	var mask := empty_mask(w, h)
	for i in 31:
		var t := i / 30.0
		stamp(mask, w, h, Vector2(35, lerpf(18, 44, t)), lerpf(27, 22, t), 15)
	stamp(mask, w, h, Vector2(37, 50), 29, 13)
	var img := sculpt(mask, w, h, HIDE, 24.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	scales(img, rng)
	for k in 3:
		curve(img, Vector2(15, 30 + k * 6), Vector2(35, 36 + k * 6), Vector2(55, 30 + k * 6), 0.8, 0.8, HIDE[1])
	for k in 3:
		oval(img, 21 + k * 17, 58, 6, 4, "1a140e")
		oval(img, 21 + k * 17, 57, 5, 3, "d8c8a0")
	outline(img)
	return upscale(img)

# ---- 水: 北岸看得到泥土斷面, 越中間越深 ----
static func water(mask: PackedByteArray, w: int, h: int) -> Image:
	var d := distances(mask, w, h)
	var img := canvas(w, h)
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var wall := 11
	for y in h:
		for x in w:
			var i := y * w + x
			if mask[i] == 0:
				continue
			var depth_down := 1
			while depth_down <= wall and y - depth_down >= 0 and mask[i - depth_down * w] == 1:
				depth_down += 1
			var c := ""
			if depth_down <= wall:
				c = "3f6a2c" if depth_down <= 2 else ("7a5434" if depth_down < 6 else "5c3c28")
				if depth_down > 3 and (x * 7 + depth_down) % 11 == 0:
					c = "9a7248"
				if depth_down == wall:
					c = "2a2430"
			else:
				var shore := d[i] + (((x % 2) * 2 + (y % 2) * 3) % 4) - 1.5
				c = "d8f4ee" if d[i] <= 2 else ("5cc0b4" if shore < 8 else ("379aa4" if shore < 17 else ("27769a" if shore < 30 else "1d5884")))
				if y - wall - 4 >= 0 and mask[i - (wall + 4) * w] == 0 and d[i] > 2:
					c = "1d5070"  # 岸壁的倒影
			img.set_pixel(x, y, Color(c))
	for k in w * h / 160:
		var x := rng.randi_range(2, w - 9)
		var y := rng.randi_range(2, h - 3)
		if d[y * w + x] > 10 and mask[(y - wall - 5) * w + x if y > wall + 5 else 0] == 1:
			box(img, x, y, rng.randi_range(3, 7), 1, "6fc4cc")
	# 岸邊的石頭
	for k in w * h / 90:
		var x := rng.randi_range(3, w - 4)
		var y := rng.randi_range(3, h - 4)
		var i := y * w + x
		if mask[i] == 0 and (mask[i + 3] == 1 or mask[i - 3] == 1 or mask[i + 3 * w] == 1 or mask[i - 3 * w] == 1):
			mossy_rock(img, x, y, rng.randf_range(1.5, 3.5))
	return img

static func lake(radius: float) -> ImageTexture:
	var r := int(radius) / PX
	var size := r * 2 + 16
	var mask := PackedByteArray()
	mask.resize(size * size)
	var mid := Vector2(size, size) / 2.0
	for y in size:
		for x in size:
			var off := Vector2(x, y) - mid
			if off.length() < r - 5 + sin(off.angle() * 3) * 4 + sin(off.angle() * 7 + 1) * 2:
				mask[y * size + x] = 1
	return upscale(water(mask, size, size))

const RIVER_W := 150  # 圖寬 (像素), 高 256 可上下接起來
const RIVER_H := 256

static func river_offset(y: float) -> float:
	return sin(y * TAU / RIVER_H) * 18.0 + sin(y * TAU * 3 / RIVER_H) * 4.0

static func river() -> ImageTexture:
	var h := RIVER_H * 3
	var mask := PackedByteArray()
	mask.resize(RIVER_W * h)
	for y in h:
		for x in RIVER_W:
			if absf(x - RIVER_W / 2.0 - river_offset(y)) < 46 + sin(y * TAU * 5 / RIVER_H) * 3:
				mask[y * RIVER_W + x] = 1
	return upscale(water(mask, RIVER_W, h).get_region(Rect2i(0, RIVER_H, RIVER_W, RIVER_H)))

# ---- 建築和資源 ----
# 建築跟堡壘圖同一套: 1 像素 = 1 遊戲單位, 木板 + 鐵件 + 紅布 + 粗黑框
static func fine(img: Image) -> ImageTexture:
	var out := finish(img).get_image()
	out.resize(img.get_width(), img.get_height(), Image.INTERPOLATE_NEAREST)
	outline(out)
	return ImageTexture.create_from_image(out)

static func planks(img: Image, x: int, y: int, w: int, h: int) -> void:
	box(img, x, y, w, h, "a8643c")
	for row in range(0, h, 5):
		box(img, x, y + row, w, 1, "6e3a24")
		if row + 1 < h:
			box(img, x, y + row + 1, w, 1, "c47e4a")
		for col in range(3 + (row * 7) % 13, w, 15):
			box(img, x + col, y + row, 1, mini(5, h - row), "6e3a24")

static func iron(img: Image, x: int, y: int, w: int, h: int) -> void:
	box(img, x, y, w, h, "66626c")
	box(img, x, y, w, 2, "9a96a0")
	box(img, x, y + h - 2, w, 2, "403c46")
	for at in range(y + 3, y + h - 2, 7):
		box(img, x + w / 2 - 1, at, 2, 2, "c8c4ce")

static func tiles(img: Image, x: int, y: int, w: int, h: int, c := "9c3034", dark := "6e1e26", light := "c04a44") -> void:
	for row in h:  # 梯形屋頂, 一排排瓦片
		var inset := int((h - 1 - row) * w * 0.32 / h)
		box(img, x + inset, y + row, w - inset * 2, 1, c)
		if row % 5 == 4:
			box(img, x + inset, y + row, w - inset * 2, 1, dark)
		elif row % 5 == 0:
			for col in range(x + inset + (row % 2) * 3, x + w - inset - 3, 6):
				box(img, col, y + row, 3, 2, light)
	box(img, x, y + h, w, 3, "8a5a34")

static func banner(img: Image, x: int, y: int) -> void:
	box(img, x - 1, y, 12, 2, "e0b04a")
	box(img, x, y + 2, 10, 13, "a8282e")
	box(img, x, y + 15, 3, 3, "a8282e")
	box(img, x + 7, y + 15, 3, 3, "a8282e")
	oval(img, x + 5, y + 8, 3, 4, "e0b04a")
	oval(img, x + 5, y + 7, 1.5, 3, "a8282e")

static func lamp(img: Image, x: int, y: int) -> void:
	box(img, x, y, 8, 2, "403c46")
	box(img, x + 1, y + 2, 6, 7, "ffd45e")
	box(img, x + 3, y + 3, 2, 4, "fff3c0")
	box(img, x, y + 9, 8, 2, "403c46")

static func keep() -> ImageTexture:
	var img := canvas(96, 100)
	planks(img, 8, 56, 80, 38)  # 一樓
	planks(img, 26, 30, 44, 22)  # 二樓
	tiles(img, 2, 44, 92, 14)
	tiles(img, 18, 12, 60, 18)
	for x in [6, 84]:
		iron(img, x, 56, 7, 40)
	for x in [24, 66]:
		iron(img, x, 32, 6, 14)
	iron(img, 4, 94, 88, 5)
	box(img, 47, 1, 2, 12, "e0b04a")
	box(img, 49, 2, 12, 7, "a8282e")
	for x in [36, 54]:
		lamp(img, x, 33)
	oval(img, 48, 74, 11, 9, "3a2014")  # 拱門
	box(img, 37, 74, 23, 20, "3a2014")
	for x in range(40, 59, 6):
		box(img, x, 70, 4, 24, "7a4428")
	box(img, 39, 79, 19, 2, "66626c")
	banner(img, 19, 62)
	banner(img, 67, 62)
	return fine(img)

static func arrow_tower() -> ImageTexture:
	var img := canvas(40, 66)
	line(img, Vector2(9, 62), Vector2(12, 34), 4, "8a4e2e")
	line(img, Vector2(30, 62), Vector2(27, 34), 4, "8a4e2e")
	line(img, Vector2(10, 56), Vector2(28, 40), 2, "6e3a24")
	line(img, Vector2(29, 56), Vector2(11, 40), 2, "6e3a24")
	for x in [6, 27]:
		iron(img, x, 58, 7, 7)
	planks(img, 4, 28, 32, 10)  # 平台
	for x in [3, 17, 31]:
		iron(img, x, 25, 6, 13)
	box(img, 8, 18, 3, 9, "6e3a24")
	box(img, 29, 18, 3, 9, "6e3a24")
	line(img, Vector2(14, 20), Vector2(26, 26), 1, "e4e8f4")
	tiles(img, 2, 4, 36, 12)
	box(img, 19, 1, 2, 4, "e0b04a")
	return fine(img)

static func cannon() -> ImageTexture:
	var img := canvas(52, 40)
	planks(img, 6, 22, 36, 10)
	line(img, Vector2(15, 22), Vector2(42, 9), 11, "55525e")
	line(img, Vector2(17, 18), Vector2(40, 7), 2, "8e8a98")
	oval(img, 15, 22, 8, 8, "55525e")
	for at in [Vector2(23, 18), Vector2(35, 12)]:
		line(img, at + Vector2(-3, -6), at + Vector2(3, 6), 3, "e0b04a")
	oval(img, 43, 9, 5, 6, "3a3842")
	oval(img, 44, 9, 2, 3, "120c18")
	for x in [13, 35]:  # 木輪
		oval(img, x, 31, 7, 7, "66626c")
		oval(img, x, 31, 5, 5, "8a4e2e")
		line(img, Vector2(x - 5, 31), Vector2(x + 5, 31), 1, "c47e4a")
		line(img, Vector2(x, 26), Vector2(x, 36), 1, "c47e4a")
		oval(img, x, 31, 2, 2, "e0b04a")
	return fine(img)

static func house(kind: String) -> ImageTexture:
	var img := canvas(52, 52)
	if kind == "商人屋":
		for x in [5, 43]:
			box(img, x, 14, 4, 34, "6e3a24")
		planks(img, 6, 32, 40, 16)  # 櫃台
		for i in 8:
			box(img, 2 + i * 6, 6, 6, 12, "a8282e" if i % 2 == 0 else "e8dcc0")
			oval(img, 5 + i * 6, 18, 3, 2, "a8282e" if i % 2 == 0 else "e8dcc0")
		for i in 5:
			oval(img, 11 + i * 7.5, 29, 3, 3, "e0b04a" if i % 2 == 0 else "7ab648")
		iron(img, 4, 45, 44, 4)
	elif kind == "弓手屋":
		planks(img, 8, 24, 36, 24)
		tiles(img, 2, 6, 48, 16, "3e6a3a", "284826", "5c8c4a")
		for x in [6, 41]:
			iron(img, x, 25, 5, 24)
		box(img, 14, 32, 11, 16, "3a2014")
		oval(img, 33, 35, 6, 6, "e8dcc0")  # 靶
		oval(img, 33, 35, 4, 4, "a8282e")
		oval(img, 33, 35, 1.5, 1.5, "e0b04a")
	else:
		planks(img, 5, 24, 42, 24)
		tiles(img, 1, 8, 50, 14)
		for x in [3, 44]:
			iron(img, x, 22, 5, 27)
		box(img, 20, 31, 13, 17, "3a2014")
		banner(img, 8, 27)
		for x in [36, 40]:  # 兵器架
			line(img, Vector2(x, 29), Vector2(x, 46), 2, "c47e4a")
			box(img, x - 1, 26, 3, 5, "c8c4ce")
		box(img, 34, 38, 9, 2, "6e3a24")
		box(img, 25, 2, 2, 8, "e0b04a")
		box(img, 27, 2, 9, 5, "a8282e")
	return fine(img)

# 一團葉子: 暗底 + 中色 + 左上亮點
static func leaves(img: Image, rng: RandomNumberGenerator, cx: float, cy: float, r: float, tones: Array) -> void:
	oval(img, cx, cy, r, r * 0.85, tones[0])
	oval(img, cx - r * 0.15, cy - r * 0.18, r * 0.75, r * 0.6, tones[1])
	for i in int(r * 5):
		var off := Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * r * 0.85
		var tone: String = tones[2] if off.x + off.y < 0 else tones[0]
		box_clip(img, int(cx + off.x), int(cy + off.y), 2, tone)

# look 0: 大橡樹, look 1: 絲柏
static func tree(look: int) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21 + look
	var img := canvas(80, 100)
	oval(img, 40, 90, 24, 7, "4f7a32")  # 樹下陰影
	poly(img, [Vector2(34, 56), Vector2(46, 56), Vector2(48, 86), Vector2(56, 93), Vector2(43, 90), Vector2(40, 95), Vector2(36, 90), Vector2(24, 93), Vector2(32, 86)], "7a4f2e")
	line(img, Vector2(37, 60), Vector2(36, 86), 2, "5c3820")
	line(img, Vector2(44, 62), Vector2(45, 84), 1, "a8743e")
	if look == 0:
		var tones := ["2f6b3a", "4a8c3c", "86bc48"]
		for blob in [[22, 52, 18], [58, 52, 18], [40, 56, 20], [16, 36, 14], [64, 36, 14], [30, 30, 19], [52, 28, 18], [40, 16, 15], [40, 40, 20]]:
			leaves(img, rng, blob[0], blob[1], blob[2], tones)
	else:
		var tones := ["1f5240", "2f7050", "5c9c5c"]
		for blob in [[40, 62, 20], [40, 50, 21], [40, 38, 18], [40, 27, 15], [40, 17, 11], [40, 8, 7]]:
			leaves(img, rng, blob[0], blob[1], blob[2], tones)
	return finish(img)

static func boulder(img: Image, x: float, y: float, w: float, h: float) -> void:
	poly(img, [Vector2(x, y + h), Vector2(x + w * 0.06, y + h * 0.45), Vector2(x + w * 0.3, y + h * 0.05), Vector2(x + w * 0.68, y), Vector2(x + w * 0.95, y + h * 0.4), Vector2(x + w, y + h)], "8c8a94")
	poly(img, [Vector2(x + w * 0.12, y + h * 0.45), Vector2(x + w * 0.32, y + h * 0.1), Vector2(x + w * 0.66, y + h * 0.06), Vector2(x + w * 0.5, y + h * 0.42)], "bcb9bc")
	poly(img, [Vector2(x + w * 0.5, y + h * 0.42), Vector2(x + w * 0.66, y + h * 0.06), Vector2(x + w * 0.95, y + h * 0.42), Vector2(x + w * 0.98, y + h), Vector2(x + w * 0.62, y + h)], "6c6a7a")
	line(img, Vector2(x + w * 0.5, y + h * 0.42), Vector2(x + w * 0.4, y + h * 0.8), 1, "55536a")
	line(img, Vector2(x + w * 0.3, y + h * 0.1), Vector2(x + w * 0.55, y + h * 0.05), 3, "7aa240")  # 青苔

static func rock(look: int, ore: bool) -> ImageTexture:
	var img := canvas(64, 56)
	oval(img, 32, 47, 29, 8, "5c8236")
	if look == 0:
		boulder(img, 8, 10, 38, 38)
		boulder(img, 36, 28, 24, 22)
	else:
		boulder(img, 20, 6, 36, 42)
		boulder(img, 4, 30, 26, 20)
	boulder(img, 26, 40, 14, 12)
	if ore:
		for p in [[20, 30], [34, 18], [44, 34]] if look == 0 else [[30, 22], [42, 12], [16, 40]]:
			var x: int = p[0]
			var y: int = p[1]
			poly(img, [Vector2(x - 5, y + 8), Vector2(x - 3, y - 4), Vector2(x + 1, y - 9), Vector2(x + 5, y - 2), Vector2(x + 4, y + 8)], "c874f5")
			line(img, Vector2(x - 1, y - 5), Vector2(x - 1, y + 5), 2, "f0d0ff")
			box(img, x + 2, y, 2, 8, "7a3cb0")
	return finish(img)

static func bush() -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var img := canvas(40, 30)
	for blob in [[12, 19, 9], [28, 19, 9], [20, 14, 11]]:
		leaves(img, rng, blob[0], blob[1], blob[2], ["3c7a34", "5c9a3a", "9cc84c"])
	for p in [[12, 14], [25, 12], [30, 21], [17, 22]]:
		box(img, p[0], p[1], 2, 2, "d94a6a")
	return finish(img)

static func flowers() -> ImageTexture:
	var img := canvas(28, 20)
	for p in [[4, 12, "f4ecd8"], [11, 7, "ffd45e"], [18, 13, "f4ecd8"], [23, 8, "e88ac0"], [10, 16, "ffd45e"]]:
		line(img, Vector2(p[0], p[1]), Vector2(p[0], p[1] + 3), 1, "3c7a34")
		box(img, p[0] - 2, p[1] - 1, 5, 1, p[2])
		box(img, p[0], p[1] - 3, 1, 5, p[2])
		dot(img, p[0], p[1] - 1, "e08a2e")
	return upscale(img)

static func tuft() -> ImageTexture:
	var img := canvas(18, 14)
	for blade in [[3, 12, 1, 5], [7, 12, 6, 2], [10, 12, 11, 4], [13, 12, 16, 6]]:
		line(img, Vector2(blade[0], blade[1]), Vector2(blade[2], blade[3]), 2, "5c8c34")
		dot(img, blade[2], blade[3], "b4d860")
	return upscale(img)

static func pickaxe() -> ImageTexture:
	var img := canvas(20, 20)
	line(img, Vector2(3, 18), Vector2(13, 6), 2, "8a5a34")
	line(img, Vector2(6, 3), Vector2(13, 4), 3, "c8ccdc")
	line(img, Vector2(13, 4), Vector2(17, 13), 3, "a4a8ba")
	return finish(img)

static func gem() -> ImageTexture:
	var img := canvas(10, 12)
	poly(img, [Vector2(5, 1), Vector2(9, 6), Vector2(5, 11), Vector2(1, 6)], "7ef2e0")
	box(img, 4, 3, 2, 3, "ffffff")
	return finish(img)

static func axe() -> ImageTexture:
	var img := canvas(18, 18)
	line(img, Vector2(4, 15), Vector2(12, 6), 2, "8a5a34")
	poly(img, [Vector2(7, 3), Vector2(13, 1), Vector2(17, 7), Vector2(14, 12), Vector2(12, 8)], "c8ccdc")
	return finish(img)

static func ground(biome: int) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 + biome
	var colors: Array = BIOMES[biome]
	var img := canvas(192, 192)
	img.fill(Color(colors[0]))
	for i in 14:
		var tone: Color = Color(colors[0]).lerp(Color(colors[1 + i % 2]), 0.35)
		oval(img, rng.randi_range(24, 168), rng.randi_range(18, 174), rng.randi_range(12, 22), rng.randi_range(7, 14), tone.to_html(false))
	for i in 700:
		box(img, rng.randi_range(0, 189), rng.randi_range(0, 191), rng.randi_range(1, 3), 1, colors[1])
	for i in 170:  # 草叢 / 碎石
		var x := rng.randi_range(2, 187)
		var y := rng.randi_range(5, 190)
		for p in [Vector2i(0, 0), Vector2i(0, -1), Vector2i(2, -1), Vector2i(2, -2), Vector2i(2, 0), Vector2i(4, 0), Vector2i(4, -1)]:
			dot(img, x + p.x, y + p.y, colors[2])
	return upscale(img)

# 凸起的高台 / 巨岩: 上面是平台, 前面看得到垂直岩壁
static func cliff(radius: float, top: Color, face: Color, wall: int, seed_id: int) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_id
	var r := int(radius) / PX
	var ry := int(r * 0.7)
	var w := r * 2 + 12
	var h := ry * 2 + wall + 14
	var mid := Vector2(w / 2.0, ry + 4)
	var flat := empty_mask(w, h)
	for y in h:
		for x in w:
			var off := (Vector2(x, y) - mid) * Vector2(1.0, float(r) / ry)
			if off.length() < r + sin(off.angle() * 5 + seed_id) * 3 + sin(off.angle() * 11) * 2:
				flat[y * w + x] = 1
	var img := canvas(w, h)
	for x in w:  # 岩壁: 由平台邊緣往下垂, 一柱一柱明暗不同
		var column := 1.0 + sin(x * 0.55 + seed_id) * 0.12 + sin(x * 0.19) * 0.14 - (x - mid.x) / w * 0.5
		var low := -1
		for y in h:
			if flat[y * w + x] == 1:
				low = y
		if low < 0:
			continue
		for k in wall:
			var shade := face * column
			shade = shade.darkened(float(k) / wall * 0.45)
			if (k + int(sin(x * 0.3) * 2)) % 9 == 0:
				shade = shade.darkened(0.25)
			shade.a = 1.0
			if low + k < h:
				img.set_pixel(x, low + k, shade)
	for y in h:
		for x in w:
			if flat[y * w + x] == 1:
				var tone := top
				if y > 2 and flat[(y + 3) * w + x] == 0:
					tone = top.lightened(0.3)  # 前緣受光
				elif (x * 3 + y * 7) % 23 == 0:
					tone = top.darkened(0.18)
				img.set_pixel(x, y, tone)
	for i in r * 3:
		var at := mid + Vector2(rng.randf_range(-r, r) * 0.82, rng.randf_range(-ry, ry) * 0.75)
		tint(img, int(at.x), int(at.y), 0.16)
		tint(img, int(at.x), int(at.y) - 1, 0.16)
		tint(img, int(at.x) + 2, int(at.y), 0.16)
	for i in 5:
		leaves(img, rng, mid.x + rng.randf_range(-r, r) * 0.65, mid.y + rng.randf_range(-ry, ry * 0.4) * 0.7, rng.randf_range(4, 8), ["2f5c30", "467a34", "7ca842"])
	for i in 7:
		var x := rng.randf_range(10, w - 10)
		var u := (x - mid.x) / r
		mossy_rock(img, x, mid.y + ry * sqrt(maxf(0.0, 1.0 - u * u)) + wall - 3, rng.randf_range(3, 7))
	outline(img)
	return upscale(img)

static func patch(kind: String, radius: float) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = kind.hash()
	var r := int(radius) / PX
	var colors: Array = PATCHES[kind]
	var img := canvas(r * 2, r * 2)
	for y in r * 2:
		for x in r * 2:
			var off := Vector2(x - r + 0.5, y - r + 0.5)
			var edge := r - off.length() - (sin(off.angle() * 7) + sin(off.angle() * 13) + 2.0)  # 邊緣不規則
			if edge > 0:
				dot(img, x, y, colors[2] if edge < 3 else colors[0])
				var over := off - Vector2(0, 7)
				if r - over.length() - (sin(over.angle() * 7) + sin(over.angle() * 13) + 2.0) <= 0:
					dot(img, x, y, "5c3c28" if (x + y) % 7 != 0 else "7a5434")  # 北側坡壁
	for i in r * 3:
		var at := Vector2i(rng.randi_range(r / 4, r * 7 / 4), rng.randi_range(r / 4, r * 7 / 4))
		if Vector2(at - Vector2i(r, r)).length() < r - 9:
			box(img, at.x, at.y, rng.randi_range(3, 7), 1, colors[1])
	return upscale(img)
