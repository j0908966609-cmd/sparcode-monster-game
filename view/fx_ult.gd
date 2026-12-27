# 最終形態 (武器進化、塔滿級) 的大招畫面: 每一招有自己的顏色和一個一眼認得出來的招牌。
# 只有畫面: 半徑、傷害、冷卻照 logic/。地上那一圈還是真正打得到的範圍, 招牌 (火柱、翅膀、蘑菇雲…) 可以比它大。
# 零件: assets/fx/pixelfx/ultimate.png (u_ 開頭的)
const Art := preload("res://view/fx_art.gd")

# 每招的主色 [亮, 深]
const HUE := {
	"火環": [Color("e0bcff"), Color("8a35ea")],  # 紫色的地獄火
	"寒霜": [Color("ffffff"), Color("4aa4f4")],
	"血鐮": [Color("ff8a90"), Color("b8142e")],
	"隕石": [Color("c8e8ff"), Color("2a63dc")],
	"落雷": [Color("f2e6ff"), Color("8f5af0")],
	"震地錘": [Color("ffd45e"), Color("ff6a1a")],  # 裂縫裡的岩漿
	"旋風": [Color("dff5ec"), Color("3fb89a")],
	"聖光": [Color("fffbe0"), Color("ffc93a")],
	"砲塔": [Color("fff2b0"), Color("ff6a1a")],
	"修補塔": [Color("fff6b0"), Color("48c47c")],
	"箭塔": [Color("fff2b0"), Color("ff7a1a")],
	"飛刀": [Color("ffffff"), Color("4aa4f4")],
	"長矛": [Color("c8fbff"), Color("1298c4")],
	"迴旋鏢": [Color("eeeeff"), Color("8a86d8")],
	"十字弩": [Color("fff6c0"), Color("ffb020")],
	"冰霜塔": [Color("ffffff"), Color("4aa4f4")],
	"雷塔": [Color("fff6c0"), Color("ffa52a")],
	"連鎖閃電": [Color("ffffff"), Color("3f8cff")],
	"毒池": [Color("dcff9a"), Color("3a8a1e")],
}
# 打下去的那一下畫面震多大 (照設定的「畫面震動」調, 上限在 view/cam.gd)
const JOLT := {"火環": 7.0, "寒霜": 6.0, "血鐮": 5.0, "隕石": 11.0, "砲塔": 9.0, "落雷": 8.0, "震地錘": 12.0, "旋風": 5.0, "聖光": 5.0}
const JOLT_GAP := 0.45  # 兩次之間至少隔多久, 不然招多的時候畫面一直晃


# 一圈擺 n 個, 方位和遠近都不整齊
static func around(out: Array, id: String, n: int, near: float, far: float, from: float, to: float, tint := Color.WHITE) -> void:
	var a := randf() * TAU
	for i in n:
		a += TAU / n * randf_range(0.75, 1.25)
		out.append(Art.prop(id, Vector2.from_angle(a) * randf_range(near, far), lerpf(from, to, (i + randf()) / n), -1, tint))


# 這個圈的零件; 沒有專屬大招的回傳 false, 照平常的畫
static func fill(b: Object, out: Array) -> bool:
	var r: float = b.r
	var heat := Art.uneven()
	match b.tag:
		"火環":  # 烈焰環: 紫火的魔法陣, 火柱一根根衝出來
			Art.circle(out, "flame_violet", r - 4.0, 11.0, 0.16, heat)
			for i in roundi(r / 4.0):
				var p := Art.prop("flame_violet", Vector2.from_angle(randf() * TAU), 0.0, randi() % 3)
				p.run = r * randf_range(0.86, 0.98)
				out.append(p)
			around(out, "u_pillar", 6, r * 0.55, r * 0.82, 0.04, 0.42)
			Art.scatter(out, "lick_violet", 18, r * 0.95, 0.1, 0.8)
			Art.scatter(out, "star", 14, r, 0.1, 0.8, -1, Color("e0bcff"))
		"寒霜":  # 冰封: 一整圈比人高的水晶, 停一下再全部碎掉
			Art.circle(out, "u_crystal", r * 0.86, 62.0, 0.03, heat, Color.WHITE, 20.0)
			Art.circle(out, "ice", r * 0.97, 24.0, 0.12, heat, Color.WHITE, 10.0)
			around(out, "u_flake", 3, r * 0.3, r * 0.6, 0.0, 0.25)
			Art.scatter(out, "puff", 16, r, 0.0, 0.3, -1, Color(Art.FROST, 0.6))
			Art.scatter(out, "star", 20, r, 0.1, 0.8, -1, Art.FROST)
		"血鐮":  # 血月鐮: 頭上升起一顆血月
			out.append(Art.prop("u_blood", Vector2(0, -r * 0.95), 0.0))
			for i in 26:
				var a := randf() * TAU
				var p := Art.prop("blood", Vector2.from_angle(a) * r * randf_range(0.55, 1.0), randf() * 0.2, randi() % 3)
				p.vel = Vector2.from_angle(a) * randf_range(20, 90)
				out.append(p)
			Art.scatter(out, "star", 14, r, 0.0, 0.3, -1, Color("ff8a90"))
		"隕石":  # 流星雨: 砸出一個藍色的黑洞, 縮進去再炸開
			Art.blow(out, "blast_blue", r, true)
			out.append(Art.prop("u_void", Vector2(0, 26), 0.02))
			Art.scatter(out, "flame_blue", 12, r * 0.85, 0.15, 0.6)
			Art.fling(out, "stone", 8, r * 0.3, r * 2.2, 0.0, Color("9fc4ff"), 520.0, 190.0)
		"砲塔":  # 震地砲: 蘑菇雲, 地上刺出一圈石頭
			Art.circle(out, "rock", r * 0.9, 30.0, 0.05, heat, Color.WHITE, 14.0)
			Art.blow(out, "blast", r, true)
			out.append(Art.prop("u_nuke", Vector2(0, 14), 0.0))
			Art.scatter(out, "flame", 9, r * 0.85, 0.2, 0.5)
		"落雷":  # 雷暴: 天上劈下粗柱, 落點炸一圈紫電
			out.append(Art.prop("u_clap", Vector2(0, 6), 0.0))
			out.append(Art.prop("beam", Vector2(0, 8), 0.0, 0, Color("d8c0ff")))
			Art.scatter(out, "zap", 5, r, 0.02, 0.25)
			Art.fling(out, "stone", 6, 8.0, 150.0, 0.0, Color.WHITE, 520.0, 150.0)
		"震地錘":  # 地裂: 岩漿從裂縫噴出來, 石柱從地底刺穿
			around(out, "u_earth", 5, r * 0.5, r * 0.78, 0.0, 0.16)
			Art.circle(out, "rock", r * 0.95, 32.0, 0.1, heat, Color.WHITE, 12.0)
			Art.scatter(out, "flame", 16, r * 0.9, 0.12, 0.6)
			Art.fling(out, "stone", 18, r * 0.3, r * 1.5, 0.0, Color.WHITE, 520.0, 200.0)
			Art.fling(out, "puff", 14, r * 0.7, r * 0.5, 0.04, Color(Art.EARTH, 0.75))
		"旋風":  # 龍捲: 上面壓著一朵烏雲, 裡面有閃電
			var foot := Vector2(0, r * 0.25)
			for id: String in ["wind_big", "u_cloud"]:
				var p := Art.prop(id, foot, 0.0, -1, Color(1, 1, 1, 0.9))
				p.loops = 1.35 if id == "wind_big" else 1.15
				out.append(p)
			Art.scatter(out, "zap", 7, r * 0.8, 0.1, 0.8)
			Art.fling(out, "puff", 12, r * 0.95, -r * 0.8, 0.0, Color(Art.EARTH, 0.6))
			for i in 26:
				var p := Art.prop("leaf" if i % 3 else "stone", Vector2.from_angle(randf() * TAU) * r * randf_range(0.5, 1.0), randf() * 0.5)
				p.vel = -p.at * randf_range(0.8, 1.5) + p.at.orthogonal() * randf_range(1.0, 2.0)
				out.append(p)
		"聖光":  # 天使庇護: 戰車後面張開一對金翅膀
			out.append(Art.prop("u_wings", Vector2(0, 40), 0.0))
			for i in 22:
				out.append(Art.prop("beam", Vector2.from_angle(randf() * TAU) * r * randf_range(0.6, 0.97), randf() * 0.6, -1, Color(Color.WHITE if i % 3 == 0 else Art.HOLY, 0.9)))
			Art.scatter(out, "star", 26, r, 0.05, 0.9, -1, Art.HOLY)
			Art.scatter(out, "plus", 9, r * 0.6, 0.1, 0.6, -1, Art.GREEN)
		"修補塔":  # 聖泉塔: 塔上噴出一道發光的泉水
			out.append(Art.prop("u_spring", Vector2(0, 4), 0.0))
			for i in 10:
				out.append(Art.prop("plus", Vector2(randf_range(-46, 46), randf_range(-50, 4)), 0.1 + randf() * 0.5, -1, Art.HOLY if i % 3 == 0 else Art.GREEN))
			Art.scatter(out, "star", 10, 50.0, 0.0, 0.5, -1, Art.HOLY)
		"羅盤":
			for i in 8:
				var p := Art.prop("hit", Vector2.from_angle(TAU * i / 8.0) * 30.0, 0.0, 0)
				p.vel = p.at * 5.0
				out.append(p)
			Art.scatter(out, "star", 10, r, 0.0, 0.2, -1, Color("ffe27a"))
			out.append(Art.prop("star", Vector2.ZERO, 0.5 - Art.life("star"), 0, Color(1, 1, 1, 0.0)))  # 羅盤留到這時候
		_:
			return false
	return true


# 地上轉的魔法陣: 兩圈、一顆 n 角星 (每個角連到隔 skip 個的角)、圈上的刻度。step: 第幾格 (一秒 STEPS 格), 同一格的線存在 lines 裡重複用
const STEPS := 15.0
static func sigil(fx: Object, g: CanvasItem, lines: Dictionary, step: int, at: Vector2, r: float, spin: float, n: int, skip: int, color: Color, core: Color) -> void:
	if color.a <= 0.02 or r < 12.0:
		return
	fx.ring(g, at, r, color, 4.0)
	fx.ring(g, at, r * 0.84, Color(core, core.a * 0.8), 2.0)
	if lines.get("step", -1) != step:
		var star := PackedVector2Array()
		var marks := PackedVector2Array()
		for i in n:
			var a := spin + TAU * i / n
			star.append_array(fx.stroke_points(at + Vector2.from_angle(a) * r * 0.83, at + Vector2.from_angle(a + TAU * skip / n) * r * 0.83, 2.0))
		for i in n * 2:  # 兩圈中間的刻度, 往另一邊轉
			var way := Vector2.from_angle(-spin * 1.4 + PI * i / n)
			marks.append_array(fx.stroke_points(at + way * r * 0.87, at + way * r * (0.97 if i % 2 else 0.93), 4.0))
		lines.step = step
		lines.star = net(star, 2.0)
		lines.marks = net(marks, 4.0)
	g.draw_mesh(lines.star, null, Transform2D.IDENTITY, color)
	g.draw_mesh(lines.marks, null, Transform2D.IDENTITY, core)


# 一段段直的、橫的線 -> 網格 (每段一個長方形)。用 draw_multiline 每一幀都要重送幾千個點, 招多的時候會頓
static func net(points: PackedVector2Array, thick: float) -> ArrayMesh:
	var spots := PackedVector2Array()
	var index := PackedInt32Array()
	for i in range(0, points.size() - 1, 2):
		var a := points[i]
		var b := points[i + 1]
		var side := (b - a).orthogonal().normalized() * thick / 2.0
		var k := spots.size()
		spots.append_array([a + side, b + side, b - side, a - side])
		index.append_array([k, k + 1, k + 2, k, k + 2, k + 3])
	var mesh := ArrayMesh.new()
	if spots.is_empty():
		return mesh
	var parts := []
	parts.resize(Mesh.ARRAY_MAX)
	parts[Mesh.ARRAY_VERTEX] = spots
	parts[Mesh.ARRAY_INDEX] = index
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, parts, [], {}, Mesh.ARRAY_FLAG_USE_2D_VERTICES)
	return mesh


# 零件底下的那一層。有畫回傳 true (平常那層就不畫)
static func ground(fx: Object, g: CanvasItem, b: Object, calm: bool) -> bool:
	if b.tag == "羅盤":  # 八方弩: 腳下亮一個金色的八角羅盤
		var fade := 1.0 - clampf(b.age / b.life, 0.0, 1.0)
		sigil(fx, g, b.lines, int(b.age * STEPS), b.pos, b.r * fx.ease_out(clampf(b.age / 0.15, 0.0, 1.0)), 0.0, 8, 3, Color("ffb020", 0.85 * fade), Color("fff6c0", 0.9 * fade))
		return true
	if not HUE.has(b.tag) or not JOLT.has(b.tag):
		return false
	var at: Vector2 = b.pos
	var r: float = b.r
	var t: float = b.age / b.life
	var lit: Color = HUE[b.tag][0]
	var deep: Color = HUE[b.tag][1]
	var wave: float = fx.ease_out(clampf(b.age / 0.3, 0.0, 1.0))
	var late: float = fx.ease_out(clampf((b.age - 0.14) / 0.34, 0.0, 1.0))
	var stay := clampf(b.age * 9.0, 0.0, 1.0) * clampf((1.0 - t) * 2.2, 0.0, 1.0)  # 地上的圖案慢慢淡掉
	if not calm and b.age < 0.07:  # 打中的那一下整片亮
		fx.dot(g, at, r * 0.97, Color(lit, 0.2))
	match b.tag:
		"火環":
			fx.dot(g, at, r * wave, Color(deep.darkened(0.5), 0.2 * stay))
			sigil(fx, g, b.lines, int(b.age * STEPS), at, r * 0.72 * (0.5 + 0.5 * wave), b.seed + b.age * 1.6, 7, 3, Color(deep.lightened(0.25), 0.75 * stay), Color(lit, 0.8 * stay))
		"寒霜":
			fx.dot(g, at, r * wave, Color(0.75, 0.92, 1.0, 0.26 * stay))
			if not g is Control:  # 地上一片大雪花 (夜裡的發光層不用再畫一次)
				var step := clampi(ceili(wave * 5.0), 1, 5)
				if b.lines.get("step", -1) != step:
					var arms := PackedVector2Array()
					var twigs := PackedVector2Array()
					var far := r * step / 5.0
					for i in 6:
						var a: float = b.seed + TAU * i / 6.0
						var way := Vector2.from_angle(a)
						arms.append_array(fx.stroke_points(at + way * r * 0.1, at + way * far * 0.82, 4.0))
						for q: float in [0.36, 0.58]:
							for side: float in [-0.9, 0.9]:
								twigs.append_array(fx.stroke_points(at + way * far * q, at + way * far * q + Vector2.from_angle(a + side) * far * 0.2, 2.0))
					b.lines = {"step": step, "arms": net(arms, 4.0), "twigs": net(twigs, 2.0)}
				g.draw_mesh(b.lines.arms, null, Transform2D.IDENTITY, Color(1, 1, 1, 0.7 * stay))
				g.draw_mesh(b.lines.twigs, null, Transform2D.IDENTITY, Color(1, 1, 1, 0.6 * stay))
		"血鐮":
			fx.dot(g, at, r, Color(0.4, 0.02, 0.08, 0.2 * stay))
			for k in 3:  # 三刀: 外圈、反方向的裡圈、最後再一刀
				var s := clampf((floorf(b.age * 20.0) / 20.0 - k * 0.11) / 0.3, 0.0, 1.0)  # 一秒 20 格: 同一格的弧算過就能重用, 每幀都不一樣會頓
				if s <= 0.0 or s >= 1.0:
					continue
				var start: float = snappedf(b.dir, TAU / 12.0) + k * TAU / 3.0
				fx.slash(g, at, r * [1.0, 0.72, 0.98][k], start, start + TAU * fx.ease_out(minf(1.0, s * 1.6)), 3.6, [0.34, 0.28, 0.2][k], minf(1.0, (1.0 - s) * 1.8))
		"隕石", "砲塔", "落雷":
			if not g is Control:
				fx.dot(g, at, r * 0.8, Color(0.06, 0.05, 0.09, 0.34 * stay))
			lava(fx, g, b, wave, stay, 9 if b.tag != "落雷" else 5, deep, lit)
		"震地錘":
			if not g is Control:
				fx.dot(g, at, r * wave, Color(0.2, 0.08, 0.04, 0.2 * stay))
			lava(fx, g, b, wave, stay, 12, deep, lit)
		"旋風":
			fx.dot(g, at, r, Color(0.1, 0.25, 0.24, 0.16 * stay))
			for i in 9:
				var rr: float = r * (0.96 - 0.085 * i)  # 半徑和長短固定、轉一格 15 度: 算過的弧能重用
				var a: float = snappedf(b.seed + i * 1.7 + b.age * (9.0 + 6.0 * fx.rnd(b.seed + i * 2.1)), TAU / 24.0)
				fx.arc(g, at, rr, a, a + 1.0 + 1.9 * fx.rnd(i * 3.3), Color(lit if i % 2 else deep.lightened(0.3), 0.75 * stay), 2.0 if i % 3 else 6.0)
		"聖光":
			fx.dot(g, at, r * wave, Color(1.0, 0.92, 0.5, 0.12 * stay))
			sigil(fx, g, b.lines, int(b.age * STEPS), at, r * 0.8 * (0.6 + 0.4 * wave), b.seed + b.age * 0.7, 12, 5, Color(deep, 0.7 * stay), Color(lit, 0.8 * stay))
	fx.ring(g, at, r * (0.2 + 0.8 * wave), Color(lit, 1.0 - wave * 0.9), 10.0 - 6.0 * wave)  # 兩道衝擊波, 推到真正打得到的地方
	if late > 0.0:
		fx.ring(g, at, r * (0.2 + 0.8 * late), Color(deep, 0.9 * (1.0 - late)), 6.0)
	fx.ring(g, at, r, Color(deep.lightened(0.2), 0.55 * stay), 2.0)
	return true


# 裂縫, 裡面在發光 (岩漿、藍火、紫電), 慢慢冷掉。裂開分幾段算, 每段只算一次
static func lava(fx: Object, g: CanvasItem, b: Object, wave: float, stay: float, n: int, deep: Color, lit: Color) -> void:
	var step := clampi(ceili(wave * 5.0), 1, 5)
	if b.lines.get("step", -1) != step:
		var dark := PackedVector2Array()
		var hot := PackedVector2Array()
		var core := PackedVector2Array()
		for i in n:
			var way := Vector2.from_angle(b.seed + TAU * (i + 0.7 * fx.rnd(b.seed + i)) / n)
			fx.jag(b.pos + way * b.r * 0.12, b.pos + way * b.r * (0.55 + 0.42 * fx.rnd(b.seed + i * 2.9)) * step / 5.0, b.seed + i, 9.0)
			for k in fx.path.size() - 1:
				dark.append_array(fx.stroke_points(fx.path[k], fx.path[k + 1], 8.0))
				hot.append_array(fx.stroke_points(fx.path[k], fx.path[k + 1], 4.0))
				core.append_array(fx.stroke_points(fx.path[k], fx.path[k + 1], 2.0))
		b.lines = {"step": step, "dark": net(dark, 8.0), "hot": net(hot, 4.0), "core": net(core, 2.0)}
	if not g is Control:
		g.draw_mesh(b.lines.dark, null, Transform2D.IDENTITY, Color(0.12, 0.07, 0.07, 0.85 * stay))
	g.draw_mesh(b.lines.hot, null, Transform2D.IDENTITY, Color(deep, stay))
	if b.age < b.life * 0.5:
		g.draw_mesh(b.lines.core, null, Transform2D.IDENTITY, Color(lit, stay))
