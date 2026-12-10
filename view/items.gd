extends RefCounted
# 地上的東西: 晶簇、養分、經驗、寶箱、掉落的道具。會微微發光、上下浮動; 快消失的道具會閃。只管畫面, 不影響玩法。

const D := preload("res://data.gd")
const Game := preload("res://game.gd")
const Sprites := preload("res://view/sprites.gd")
const Draw := preload("res://view/draw.gd")
const Units := preload("res://view/units.gd")


# 一顆十字形的小亮點 (晶簇和寶箱旁邊一閃一閃的)
static func twinkle(g: Game, at: Vector2, size: float, color: Color) -> void:
	at = at.round()
	g.draw_rect(Rect2(at + Vector2(-size, -1), Vector2(size * 2.0, 2)), color)
	g.draw_rect(Rect2(at + Vector2(-1, -size), Vector2(2, size * 2.0)), color)


# 晶簇: 底下一圈綠光一明一暗, 本體慢慢浮動, 旁邊有小亮點。同一份清單裡的樹和石頭照原樣畫
static func crystals(g: Game, now: float, seen: Rect2) -> void:
	var img := Sprites.pick(Sprites.ITEMS, "晶簇")
	var near := seen.grow(40.0)
	for c in g.sim.crystals:
		var p: Vector2 = c.pos
		if not near.has_point(p):
			continue
		var glow := 0.75 + 0.25 * sin(now * 3.0 + p.x)
		var kind: String = c.get("kind", "")
		if kind != "":  # D-025 提議中: 樹、石頭 (不是晶簇, 不發光): 有素材圖畫圖, 沒有畫色塊
			var raw := Sprites.pick(Sprites.ITEMS, kind)
			if not raw.is_empty():
				Units.oval(g, p + Vector2(0, 18), 20.0, 6.0, Color(0, 0, 0, 0.22))
				Sprites.put(g, raw, p)
				if kind == "樹":  # 高的樹分上下兩格
					Sprites.put(g, Sprites.pick(Sprites.ITEMS, "樹頂"), p)
			elif kind == "樹":
				g.draw_rect(Rect2(p + Vector2(-5, -6), Vector2(10, 22)), Color("6b4a2e"))
				g.draw_circle(p + Vector2(0, -20), 20, Color("2f7a3a"))
				g.draw_circle(p + Vector2(-9, -12), 13, Color("3a8f45"))
			else:
				g.draw_colored_polygon(PackedVector2Array([p + Vector2(-20, 12), p + Vector2(-14, -8), p + Vector2(2, -16), p + Vector2(18, -4), p + Vector2(20, 12)]), Color("8a8a94"))
				g.draw_line(p + Vector2(-6, -6), p + Vector2(4, 6), Color("5c5c66"), 2.0)
		elif not img.is_empty():
			Units.oval(g, p + Vector2(0, 16), 18.0, 6.0, Color(0, 0, 0, 0.25))
			Units.oval(g, p + Vector2(0, -4), 30.0 + 6.0 * glow, 30.0 + 6.0 * glow, Color(0.4, 1.0, 0.55, 0.1 + 0.1 * glow))
			var shine := 0.9 + 0.2 * glow
			Sprites.put(g, img, p + Vector2(0, roundf(sin(now * 2.0 + p.x) * 2.0)), false, Color(shine, shine, shine))
			for i in 2:
				var beat := now * 0.7 + p.x * 0.01 + i * 0.5
				var t := fmod(beat, 1.0)  # 一顆亮點從亮起來到熄掉
				var at := p + Vector2(0, -8) + Vector2.from_angle(p.x + i * 2.6 + floorf(beat) * 1.9) * 24.0
				twinkle(g, at + Vector2(0, -8.0 * t), 5.0 * sin(t * PI), Color(0.85, 1.0, 0.85, sin(t * PI)))
		else:
			g.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -26), p + Vector2(16, 0), p + Vector2(0, 14), p + Vector2(-16, 0)]), Color(0.35, 0.95, 0.55) * glow)
		if c.hp < D.CRYSTAL_HP:
			Draw.bar(g, p + Vector2(0, 22), 36, c.hp / D.CRYSTAL_HP, Color("f4ecd8"))
		if kind != "":  # 樹和石頭底下寫字, 和路邊裝飾分得出來
			var label := "木頭" if kind == "樹" else "石頭"
			g.draw_string_outline(ThemeDB.fallback_font, p + Vector2(-30, 40), label, HORIZONTAL_ALIGNMENT_CENTER, 60, 13, 4, Color(0.07, 0.05, 0.1))
			g.draw_string(ThemeDB.fallback_font, p + Vector2(-30, 40), label, HORIZONTAL_ALIGNMENT_CENTER, 60, 13, Color("f4ecd8"))


# 養分和經驗: 上下浮動, 相鄰的幾顆錯開 (數量多, 每顆只畫一次; 浮動的高度每幀先算好 8 種輪流用)
static func orbs(g: Game, now: float, seen: Rect2) -> void:
	var sim := g.sim
	var bob: Array[Vector2] = []
	for k in 8:
		bob.append(Vector2(0, roundf(sin(now * 3.5 + k * 2.3) * 2.0)))
	var orb_img := Sprites.pick(Sprites.ITEMS, "養分")
	var i := 0
	for o in sim.orbs:
		i += 1
		if seen.has_point(o):
			if not orb_img.is_empty():
				Sprites.put(g, orb_img, o + bob[i & 7])
			else:
				g.draw_circle(o + bob[i & 7], 6, Color("8cff7a"))
	var gem_img := Sprites.pick(Sprites.ITEMS, "經驗")
	i = 0
	for gem in sim.gems:
		i += 1
		if seen.has_point(gem):
			if not gem_img.is_empty():
				Sprites.put(g, gem_img, gem + bob[i & 7])
			else:
				g.draw_rect(Rect2(gem - Vector2(5, 5) + bob[i & 7], Vector2(10, 10)), Color("6ee7ff"))


# 寶箱: 金色箱子, 底下一圈金光一明一暗, 旁邊有小亮點往上飄
static func chest(g: Game, at: Vector2, now: float) -> void:
	if at.distance_to(g.camera.position) > 1100 / g.camera.zoom.x:
		return
	var glow := 0.5 + 0.5 * sin(now * 5.0)
	Units.oval(g, at, 34.0 + glow * 8.0, 34.0 + glow * 8.0, Color(1.0, 0.85, 0.3, 0.14 + 0.1 * glow))
	Units.oval(g, at, 22.0 + glow * 4.0, 22.0 + glow * 4.0, Color(1.0, 0.92, 0.55, 0.16))
	Units.oval(g, at + Vector2(0, 18), 22.0, 7.0, Color(0, 0, 0, 0.3))
	for i in 3:
		var beat := now * 0.8 + i / 3.0
		var t := fmod(beat, 1.0)
		twinkle(g, at + Vector2(sin(i * 2.1 + floorf(beat) * 1.7) * 26.0, 6.0 - 40.0 * t), 5.0 * sin(t * PI), Color(1.0, 0.95, 0.6, sin(t * PI)))
	var img := Sprites.pick(Sprites.ITEMS, "寶箱")
	if not img.is_empty():
		Sprites.put(g, img, at + Vector2(0, roundf(-absf(sin(now * 5.0)) * 2.0)))
		return
	g.draw_rect(Rect2(at + Vector2(-18, -6), Vector2(36, 20)), Color("b8791f"))
	g.draw_rect(Rect2(at + Vector2(-20, -18), Vector2(40, 14)), Color("ffd45e"))
	g.draw_rect(Rect2(at + Vector2(-20, -18), Vector2(40, 32)), Color("5a3a12"), false, 2.0)
	g.draw_rect(Rect2(at + Vector2(-4, -8), Vector2(8, 8)), Color("fff3c4"))


# 地上道具: 各一個小圖示加名字, 上下浮動讓人注意到; 快消失時開始閃, 越接近消失閃越快
static func pickup(g: Game, item: Dictionary, now: float) -> void:
	var base: Vector2 = item.pos
	if base.distance_to(g.camera.position) > 1100 / g.camera.zoom.x:
		return
	var left: float = item.get("left", D.PICKUP_LIFE)
	var fade := 1.0
	if left < D.PICKUP_BLINK:
		var beat := 0.14 + 0.3 * left / D.PICKUP_BLINK  # 閃一次幾秒
		if fmod(now, beat) < beat * 0.4:
			fade = 0.2
	var p := base + Vector2(0, sin(now * 4.0 + base.x) * 4.0 - 6.0)
	var glow := 0.3 + 0.2 * sin(now * 6.0 + base.x)
	Units.oval(g, base + Vector2(0, 12), 12.0, 4.2, Color(0, 0, 0, 0.3 * fade))
	Units.oval(g, p, 18.0, 18.0, Color(1, 1, 1, glow * 0.5 * fade))
	var img := Sprites.pick(Sprites.PICKUPS, item.kind)
	Sprites.put(g, img, p, false, Color(1, 1, 1, fade))
	match item.kind if img.is_empty() else "":  # 有素材圖的上面畫過了, 沒有的畫色塊
		"烤肉":  # 紅色的肉加一根骨頭
			g.draw_line(p + Vector2(4, 4), p + Vector2(14, 12), Color(Color("f1e3c4"), fade), 4)
			g.draw_circle(p, 10, Color(Color("d9483b"), fade))
			g.draw_circle(p + Vector2(-3, -3), 4, Color(Color("ff8a6a"), fade))
		"磁石":  # 藍色的 U 形磁鐵
			g.draw_arc(p + Vector2(0, -2), 9, PI, TAU, 12, Color(Color("3f8cff"), fade), 6)
			g.draw_rect(Rect2(p + Vector2(-12, -2), Vector2(6, 8)), Color(Color("3f8cff"), fade))
			g.draw_rect(Rect2(p + Vector2(6, -2), Vector2(6, 8)), Color(Color("3f8cff"), fade))
			g.draw_rect(Rect2(p + Vector2(-12, 6), Vector2(6, 4)), Color(1, 1, 1, fade))
			g.draw_rect(Rect2(p + Vector2(6, 6), Vector2(6, 4)), Color(1, 1, 1, fade))
		"震波":  # 白黃色的星芒加一圈
			var star := PackedVector2Array()
			for i in 8:
				star.append(p + Vector2.from_angle(TAU * i / 8 - PI / 2) * (12.0 if i % 2 == 0 else 5.0))
			g.draw_colored_polygon(star, Color(Color("fff3a0"), fade))
			g.draw_arc(p, 14, 0, TAU, 20, Color(1, 1, 1, 0.9 * fade), 2)
		"沙漏":  # 紫色的兩個三角形
			g.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, -12), p + Vector2(9, -12), p]), Color(Color("b06cff"), fade))
			g.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, 12), p + Vector2(9, 12), p]), Color(Color("8a4be0"), fade))
			g.draw_line(p + Vector2(-11, -12), p + Vector2(11, -12), Color(Color("f1e3c4"), fade), 3)
			g.draw_line(p + Vector2(-11, 12), p + Vector2(11, 12), Color(Color("f1e3c4"), fade), 3)
	var font := ThemeDB.fallback_font
	g.draw_string_outline(font, base + Vector2(-30, 30), item.kind, HORIZONTAL_ALIGNMENT_CENTER, 60, 13, 4, Color(0.07, 0.05, 0.1))
	g.draw_string(font, base + Vector2(-30, 30), item.kind, HORIZONTAL_ALIGNMENT_CENTER, 60, 13, Color("f4ecd8"))
