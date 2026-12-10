# 戰車圖: 把 source/wagon_source.png (AI 生成的原圖, 深色背景) 去背、裁切、縮小, 存成 wagon.png
# 跑法: godot --headless --path . -s assets/beast/make_wagon.gd
extends SceneTree

const SCALE := 0.3  # 縮小倍率: 甲板要蓋得住 data.gd 的 SLOTS
const DARK := 70  # 跟圖邊相連、而且 RGB 最大值低於這個的都當背景
const RING := 7  # 外框粗細 (原圖的格數)
const OUTLINE := Color("1a1410")
const SPECK := 60  # 縮小後少於這麼多格的碎塊清掉


func _initialize() -> void:
	var src := Image.load_from_file(ProjectSettings.globalize_path("res://assets/beast/source/wagon_source.png"))
	src.convert(Image.FORMAT_RGBA8)
	var w := src.get_width()
	var h := src.get_height()
	var bg := PackedByteArray()
	bg.resize(w * h)
	var todo: Array[int] = []
	for x in w:
		todo.append(x)
		todo.append((h - 1) * w + x)
	for y in h:
		todo.append(y * w)
		todo.append(y * w + w - 1)
	while not todo.is_empty():
		var i: int = todo.pop_back()
		if bg[i] == 1:
			continue
		var c := src.get_pixel(i % w, i / w)
		if maxf(c.r, maxf(c.g, c.b)) * 255.0 >= DARK:
			continue
		bg[i] = 1
		var x := i % w
		var y := i / w
		if x > 0: todo.append(i - 1)
		if x < w - 1: todo.append(i + 1)
		if y > 0: todo.append(i - w)
		if y < h - 1: todo.append(i + w)
	# 外框: 原圖的黑色描邊和背景一樣暗, 會跟著背景被去掉; 沿著車身往外補 RING 格深色當外框
	var dist := PackedByteArray()
	dist.resize(w * h)
	var front: Array[int] = []
	for i in w * h:
		if bg[i] == 0:
			front.append(i)
	for step in RING:
		var next: Array[int] = []
		for i in front:
			var x := i % w
			var y := i / w
			for j in [i - 1 if x > 0 else -1, i + 1 if x < w - 1 else -1, i - w if y > 0 else -1, i + w if y < h - 1 else -1]:
				if j >= 0 and bg[j] == 1 and dist[j] == 0:
					dist[j] = step + 1
					next.append(j)
		front = next
	var x0 := w
	var y0 := h
	var x1 := 0
	var y1 := 0
	for y in h:
		for x in w:
			var i := y * w + x
			if bg[i] == 1:
				src.set_pixel(x, y, OUTLINE if dist[i] > 0 else Color(0, 0, 0, 0))
			if bg[i] == 0 or dist[i] > 0:
				x0 = mini(x0, x)
				y0 = mini(y0, y)
				x1 = maxi(x1, x)
				y1 = maxi(y1, y)
	var cut := src.get_region(Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1))
	cut.resize(roundi(cut.get_width() * SCALE), roundi(cut.get_height() * SCALE), Image.INTERPOLATE_BILINEAR)
	# 透明度只留全有或全無, 看起來才像像素圖
	var edge := Image.create(cut.get_width(), cut.get_height(), false, Image.FORMAT_RGBA8)
	for y in cut.get_height():
		for x in cut.get_width():
			var c := cut.get_pixel(x, y)
			if c.a >= 0.5:
				edge.set_pixel(x, y, Color(c.r / c.a, c.g / c.a, c.b / c.a, 1.0))
	# 燈籠光暈留下的小碎點: 不到 SPECK 格、和車身不相連的一小塊都清掉
	var ow := edge.get_width()
	var oh := edge.get_height()
	var seen := PackedByteArray()
	seen.resize(ow * oh)
	for start in ow * oh:
		if seen[start] == 1 or edge.get_pixel(start % ow, start / ow).a == 0.0:
			continue
		var blob: Array[int] = [start]
		seen[start] = 1
		var k := 0
		while k < blob.size():
			var i: int = blob[k]
			k += 1
			var x := i % ow
			var y := i / ow
			for j in [i - 1 if x > 0 else -1, i + 1 if x < ow - 1 else -1, i - ow if y > 0 else -1, i + ow if y < oh - 1 else -1]:
				if j >= 0 and seen[j] == 0 and edge.get_pixel(j % ow, j / ow).a > 0.0:
					seen[j] = 1
					blob.append(j)
		if blob.size() < SPECK:
			for i in blob:
				edge.set_pixel(i % ow, i / ow, Color(0, 0, 0, 0))
	edge.save_png(ProjectSettings.globalize_path("res://assets/beast/wagon.png"))
	print("source box ", x0, ",", y0, " - ", x1, ",", y1, "  out ", edge.get_size())
	quit()
