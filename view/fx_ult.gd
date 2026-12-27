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
			for p: Object in out.filter(func(q: Object) -> bool: return q.id == "u_pillar"):  # 柱腳包一圈火
				for i in 7:
					var low := Art.prop("flame_violet", p.at + Vector2(lerpf(-24, 24, i / 6.0), 3.0 + 5.0 * sin(PI * i / 6.0)), p.delay + randf() * 0.1, 1 + randi() % 3)
					low.loops = randf_range(1.0, 1.5)
					out.append(low)
			Art.scatter(out, "lick_violet", 18, r * 0.95, 0.1, 0.8)
			Art.scatter(out, "star", 14, r, 0.1, 0.8, -1, Color("e0bcff"))
		"寒霜":  # 冰封: 一整圈比人高的水晶, 停一下再全部碎掉
			Art.circle(out, "u_crystal", r * 0.86, 62.0, 0.03, heat, Color.WHITE, 20.0)
			Art.circle(out, "ice", r * 0.97, 24.0, 0.12, heat, Color.WHITE, 10.0)
			Art.rush(out, "puff", r, 16.0, Color(Art.FROST, 0.8))
			around(out, "u_flake", 3, r * 0.3, r * 0.6, 0.0, 0.25)
			Art.scatter(out, "puff", 16, r, 0.0, 0.3, -1, Color(Art.FROST, 0.6))
			Art.scatter(out, "star", 20, r, 0.1, 0.8, -1, Art.FROST)
		"血鐮":  # 血月鐮: 頭上升起一顆血月
			out.append(Art.prop("u_blood", Vector2(0, -r * 0.95), 0.0))
			for i in 9:  # 月亮裂開, 血往下滴
				var p := Art.prop("blood", Vector2(randf_range(-26, 26), -r * 0.95 + randf_range(0, 22)), randf_range(0.25, 0.6), 1 + randi() % 3)
				p.fall = 520.0
				out.append(p)
			for i in 26:
				var a := randf() * TAU
				var p := Art.prop("blood", Vector2.from_angle(a) * r * randf_range(0.55, 1.0), randf() * 0.2, randi() % 3)
				p.vel = Vector2.from_angle(a) * randf_range(20, 90)
				out.append(p)
			Art.scatter(out, "star", 14, r, 0.0, 0.3, -1, Color("ff8a90"))
		"隕石":  # 流星雨: 砸出一個藍色的黑洞, 縮進去再炸開
			Art.blow(out, "blast_blue", r, true)
			out.append(Art.prop("u_void", Vector2(0, 24), 0.02))
			Art.scatter(out, "flame_blue", 12, r * 0.85, 0.15, 0.6)
			Art.fling(out, "stone", 8, r * 0.3, r * 2.2, 0.0, Color("9fc4ff"), 520.0, 190.0)
		"砲塔":  # 震地砲: 蘑菇雲, 地上刺出一圈石頭
			Art.circle(out, "rock", r * 0.9, 30.0, 0.05, heat, Color.WHITE, 14.0)
			Art.blow(out, "blast", r, true)
			out.append(Art.prop("u_nuke", Vector2(0, 14), 0.0))
			Art.scatter(out, "flame", 9, r * 0.85, 0.2, 0.5)
			Art.fling(out, "stone", 12, r * 0.3, r * 2.4, 0.0, Color.WHITE, 520.0, 260.0)
		"落雷":  # 雷暴: 天上劈下粗柱, 落點炸一圈紫電
			out.append(Art.prop("u_clap", Vector2(0, 6), 0.0))
			out.append(Art.prop("beam", Vector2(0, 8), 0.0, 0, Color("d8c0ff")))
			Art.scatter(out, "zap", 5, r, 0.02, 0.25)
			Art.fling(out, "stone", 6, 8.0, 150.0, 0.0, Color.WHITE, 520.0, 150.0)
		"震地錘":  # 地裂: 岩漿從裂縫噴出來, 石柱從地底刺穿
			Art.rush(out, "puff", r, 13.0, Color(Art.EARTH, 0.85))
			around(out, "u_earth", 5, r * 0.5, r * 0.78, 0.0, 0.16)
			Art.circle(out, "rock", r * 0.95, 32.0, 0.1, heat, Color.WHITE, 12.0)
			Art.scatter(out, "flame", 16, r * 0.9, 0.12, 0.6)
			Art.fling(out, "stone", 18, r * 0.3, r * 1.5, 0.0, Color.WHITE, 520.0, 200.0)
			Art.fling(out, "puff", 14, r * 0.7, r * 0.5, 0.04, Color(Art.EARTH, 0.75))
			Art.kick(out, r, 20)
			Art.smoulder(out, r, 8)
		"旋風":  # 龍捲: 上面壓著一朵烏雲, 裡面有閃電
			var foot := Vector2(0, r * 0.25)
			Art.rush(out, "leaf", r, 22.0)
			Art.rush(out, "puff", r, 20.0, Color(Art.EARTH, 0.6))
			for id: String in ["wind_big", "u_cloud"]:
				var p := Art.prop(id, foot + Vector2(0, -224 + 14 if id == "u_cloud" else 0), 0.0, -1, Color(1, 1, 1, 0.9))  # 雲盤蓋在漏斗頂上
				p.loops = 1.35 if id == "wind_big" else 1.2
				out.append(p)
			Art.scatter(out, "zap", 7, r * 0.8, 0.1, 0.8)
			Art.fling(out, "puff", 12, r * 0.95, -r * 0.8, 0.0, Color(Art.EARTH, 0.6))
			for i in 26:
				var p := Art.prop("leaf" if i % 3 else "stone", Vector2.from_angle(randf() * TAU) * r * randf_range(0.5, 1.0), randf() * 0.5)
				p.vel = -p.at * randf_range(0.8, 1.5) + p.at.orthogonal() * randf_range(1.0, 2.0)
				out.append(p)
		"聖光":  # 天使庇護: 戰車後面張開一對金翅膀
			out.append(Art.prop("u_wings", Vector2(0, 34), 0.0, -1, Color(1, 1, 1, 0.88)))
			Art.rush(out, "star", r, 13.0, Art.HOLY)
			for i in 22:
				out.append(Art.prop("beam", Vector2.from_angle(randf() * TAU) * r * randf_range(0.6, 0.97), randf() * 0.6, -1, Color(Color.WHITE if i % 3 == 0 else Art.HOLY, 0.9)))
			Art.scatter(out, "star", 26, r, 0.05, 0.9, -1, Art.HOLY)
			Art.scatter(out, "plus", 9, r * 0.6, 0.1, 0.6, -1, Art.GREEN)
		"修補塔":  # 聖泉塔: 塔上噴出一道發光的泉水
			out.append(Art.prop("u_spring", Vector2(0, 4), 0.0, -1, Color(1, 1, 1, 0.6)))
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


# 地上的魔法陣 (烤好的像素圖): 前 8 格從一個方向刻出來, 之後一直轉、符文輪流亮。v: 第幾種 (星形幾個角、中間的圖案都不同)
const CARVE := 8
static func sigil(g: CanvasItem, id: String, v: int, at: Vector2, age: float, alpha: float) -> void:
	if alpha <= 0.02:
		return
	var f := int(maxf(0.0, age) * Art.Atlas.PIECES[id][3])
	Art.put(g, id, v, f if f < CARVE else CARVE + (f - CARVE) % 8, at, Color(1, 1, 1, alpha))


# 哪一招的地上有魔法陣: [哪一種, 刻得多快, 多濃]。畫在怪、人、戰車的腳下 (fx.gd 的 zones)
const MARKS := {"火環": ["s_fire", 1.0, 0.9], "寒霜": ["s_frost", 1.4, 0.85], "聖光": ["s_holy", 1.0, 0.9], "羅盤": ["s_bolt", 1.6, 1.0]}
static func mark(g: CanvasItem, b: Object, alpha := 1.0) -> void:
	if b.big and b.age >= 0.0 and MARKS.has(b.tag):
		var m: Array = MARKS[b.tag]
		sigil(g, m[0], b.kind, b.pos, b.age * m[1], m[2] * alpha * clampf((1.0 - b.age / b.life) * 2.2, 0.0, 1.0))


# 零件底下的那一層。有畫回傳 true (平常那層就不畫)
static func ground(fx: Object, g: CanvasItem, b: Object, calm: bool) -> bool:
	if b.tag == "羅盤":  # 八方弩: 腳下亮一個金色的八角羅盤
		return true
	if not HUE.has(b.tag) or not JOLT.has(b.tag):
		return false
	var at: Vector2 = b.pos
	var r: float = b.r
	var t: float = b.age / b.life
	var lit: Color = HUE[b.tag][0]
	var deep: Color = HUE[b.tag][1]
	var wave: float = fx.ease_out(clampf(b.age / 0.3, 0.0, 1.0))
	var stay := clampf(b.age * 9.0, 0.0, 1.0) * clampf((1.0 - t) * 2.2, 0.0, 1.0)  # 地上的圖案慢慢淡掉
	if not calm and b.age < 0.07:  # 打中的那一下整片亮
		fx.haze(g, at, r * 0.97, Color(lit, 0.2 * (1.0 - 0.65 * fx.Draw.Night.dark_now)), int(b.seed * 9.0))
	match b.tag:
		"火環":
			fx.haze(g, at, r * wave, Color(deep.darkened(0.5), 0.2 * stay), int(b.seed * 9.0))
		"寒霜":
			fx.haze(g, at, r * wave, Color(0.75, 0.92, 1.0, 0.26 * stay), int(b.seed * 9.0))
		"血鐮":
			fx.haze(g, at, r, Color(0.4, 0.02, 0.08, 0.2 * stay), int(b.seed * 9.0))
			for k in 3:  # 三刀: 外圈、反方向的裡圈、最後再一刀
				var s := clampf((floorf(b.age * 20.0) / 20.0 - k * 0.11) / 0.3, 0.0, 1.0)  # 一秒 20 格: 同一格的弧算過就能重用, 每幀都不一樣會頓
				if s <= 0.0 or s >= 1.0:
					continue
				var start: float = snappedf(b.dir, TAU / 12.0) + k * TAU / 3.0
				fx.blade(g, at, r * [1.0, 0.72, 0.98][k], start, start + TAU * fx.ease_out(minf(1.0, s * 1.6)), 3.6, [0.38, 0.3, 0.24][k], minf(1.0, (1.0 - s) * 1.8))
		"震地錘":
			fx.haze(g, at, r * wave, Color(0.2, 0.08, 0.04, 0.0 if g is Control else 0.3 * stay), int(b.seed * 9.0))
		"旋風":
			fx.haze(g, at, r, Color(0.1, 0.25, 0.24, 0.16 * stay), int(b.seed * 9.0))
			for i in 4:  # 幾道風: 中間粗、兩頭細
				var rr: float = r * (0.95 - 0.19 * i)  # 半徑和長短固定、轉一格 15 度: 算過的弧能重用
				var a: float = snappedf(b.seed + i * 1.7 + b.age * (9.0 + 6.0 * fx.rnd(b.seed + i * 2.1)), TAU / 24.0)
				var long: float = 0.5 + 0.35 * fx.rnd(i * 3.3)
				var tone := Color(lit if i % 2 else deep.lightened(0.3), 0.6 * stay)
				fx.arc(g, at, rr, a, a + long, Color(tone, tone.a * 0.5), 2.0, 1.0, 2.0)
				fx.arc(g, at, rr, a + long, a + long * 2.0, tone, 6.0, 1.0, 2.0)
				fx.arc(g, at, rr, a + long * 2.0, a + long * 2.6, tone, 2.0, 1.0, 2.0)
		"聖光":
			fx.haze(g, at, r * wave, Color(1.0, 0.92, 0.5, 0.12 * stay), int(b.seed * 9.0))
	fx.ring(g, at, r, Color(deep.lightened(0.2), 0.5 * clampf(1.6 - b.age * 2.4, 0.0, 1.0)), 2.0, 1.0, 2.0)  # 打得到多遠: 看清楚就淡掉
	return true
