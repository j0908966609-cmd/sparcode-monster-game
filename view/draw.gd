extends RefCounted
# 繪圖。view/sprites.gd 的對照表裡有圖的就畫素材圖, 沒有的 (或設定頁把素材圖關掉) 畫暫代的色塊

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Game := preload("res://game.gd")
const Sprites := preload("res://view/sprites.gd")
const Resonance := preload("res://logic/resonance.gd")
# 顏色表放常數: 每隻怪每幀重建一次字典很花時間
const ENEMY_COLORS := {"爬行者": Color("6a3c8e"), "重甲": Color("3b2350"), "衝鋒者": Color("b0405a"), "吐酸者": Color("4f8a3a"), "分裂者": Color("c27ad6"), "自爆蟲": Color("ff6a3d"), "治療者": Color("5fd08a"), "角獸王": Color("8a2b2b"), "角獸": Color("a8553a"), "擄人怪": Color("d9c27a"), "飛蝠": Color("5a4a6e"), "鑽地蟲": Color("8a6a3e"), "攻城蟲": Color("7a7f5a"), "深淵母巢": Color("4a2a5e"), "酸霧女王": Color("5e8a2a")}
const TOWER_COLORS := {"箭塔": Color("d9d2c3"), "砲塔": Color("5c5f6b"), "冰霜塔": Color("8fd8ff"), "雷塔": Color("b98cff"), "毒霧塔": Color("7fbf4a"), "修補塔": Color("f2f2f2")}
const HERO_COLORS := {"獵人": Color("4aa3ff"), "鬥士": Color("e0a84e"), "術士": Color("b07ae0")}


# 半徑 1 的圓 (和 draw_circle 一樣切 64 片)。怪的身體、影子、眼睛共用這一個, 用變形放大搬到位置上:
# draw_circle 每次都要重算 64 個點, 一隻怪 3～4 個圓, 是畫怪最花時間的地方
static var disc: ArrayMesh


static func make_disc() -> ArrayMesh:
	var points := PackedVector2Array()
	var corners := PackedInt32Array()
	for i in 65:
		points.append(Vector2.from_angle(i * TAU / 64))
	points.append(Vector2.ZERO)
	for i in 64:
		corners.append_array([i, i + 1, 65])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_INDEX] = corners
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


static func world(g: Game) -> void:
	if disc == null:
		disc = make_disc()
	var sim := g.sim
	var now := Time.get_ticks_msec() / 1000.0
	Sprites.on = g.settings.get("sprites", false)
	ground(g)
	mud(g)
	var crystal_img := Sprites.pick(Sprites.ITEMS, "晶簇")
	for c in sim.crystals:
		var p: Vector2 = c.pos
		if p.distance_to(g.camera.position) > 1100 / g.camera.zoom.x:
			continue
		var glow := 0.75 + 0.25 * sin(now * 3.0 + p.x)
		var raw: Dictionary = Sprites.pick(Sprites.ITEMS, c.get("kind", "")) if c.has("kind") else {}
		if not raw.is_empty():  # D-025 提議中: 樹、石頭用素材圖; 素材圖關著才畫下面的色塊
			Sprites.put(g, raw, p)
		elif c.get("kind", "") == "樹":
			g.draw_rect(Rect2(p + Vector2(-5, -6), Vector2(10, 22)), Color("6b4a2e"))
			g.draw_circle(p + Vector2(0, -20), 20, Color("2f7a3a"))
			g.draw_circle(p + Vector2(-9, -12), 13, Color("3a8f45"))
		elif c.get("kind", "") == "石":
			g.draw_colored_polygon(PackedVector2Array([p + Vector2(-20, 12), p + Vector2(-14, -8), p + Vector2(2, -16), p + Vector2(18, -4), p + Vector2(20, 12)]), Color("8a8a94"))
			g.draw_line(p + Vector2(-6, -6), p + Vector2(4, 6), Color("5c5c66"), 2.0)
		elif not crystal_img.is_empty():
			var shine := 0.9 + 0.2 * glow
			Sprites.put(g, crystal_img, p, false, Color(shine, shine, shine))
		else:
			g.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -26), p + Vector2(16, 0), p + Vector2(0, 14), p + Vector2(-16, 0)]), Color(0.35, 0.95, 0.55) * glow)
		if c.hp < D.CRYSTAL_HP:
			bar(g, p + Vector2(0, 22), 36, c.hp / D.CRYSTAL_HP, Color("f4ecd8"))
	for z in sim.zones:  # 毒池
		g.draw_circle(z.pos, z.r, Color(0.45, 0.9, 0.25, 0.25 * minf(1.0, z.t)))
		g.draw_arc(z.pos, z.r, 0, TAU, 32, Color(0.55, 1.0, 0.3, 0.6 * minf(1.0, z.t)), 2)
	beast(g, now)
	resonance(g, now)
	# 畫面外的不畫: seen 是鏡頭看得到的範圍 (含震動的位移) 再多留 40
	var half := g.get_viewport_rect().size / 2.0 / g.camera.zoom
	var seen := Rect2(g.camera.position + g.camera.offset - half, half * 2.0).grow(40.0)
	var small := seen.grow(8.0)  # 養分、經驗、酸液: 半徑都不到 8
	var orb_img := Sprites.pick(Sprites.ITEMS, "養分")
	for o in sim.orbs:
		if small.has_point(o):
			if not orb_img.is_empty():
				Sprites.put(g, orb_img, o)
			else:
				g.draw_circle(o, 6, Color("8cff7a"))
	var gem_img := Sprites.pick(Sprites.ITEMS, "經驗")
	for gem in sim.gems:
		if small.has_point(gem):
			if not gem_img.is_empty():
				Sprites.put(g, gem_img, gem)
			else:
				g.draw_rect(Rect2(gem - Vector2(5, 5), Vector2(10, 10)), Color("6ee7ff"))
	for at in sim.chests:
		chest(g, at, now)
	if not sim.trapped.is_empty():
		npc(g, sim.trapped, now)
	for p in sim.pickups:
		pickup(g, p, now)
	for e in sim.enemies:
		enemy(g, e, seen)
	for b in sim.bolts:
		if small.has_point(b.pos):
			g.draw_circle(b.pos, 7, Color("b6ff3a"))
	hero(g, now)
	if g.sim.party() > 1:  # D-019 提議中: 隊友借用同一個畫法, 頭上標 1P～4P
		var face := g.face_left
		for who in range(1, g.sim.party()):
			g.face_left = g.mate_face[who - 1]
			g.sim.swap(who)
			hero(g, now)
			g.sim.swap(who)
		g.face_left = face
		for who in g.sim.party():
			g.sim.swap(who)
			if g.sim.down <= 0.0:
				g.draw_string(ThemeDB.fallback_font, g.sim.hero + Vector2(-10, -38), "%dP" % (who + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, PLAYER_COLORS[who])
			g.sim.swap(who)
	fx(g)


# D-018 提議中: 路邊被困的人 (獵戶或國民)。被困時畫籠子和救援進度圈, 救出來後跟著英雄走
static func npc(g: Game, t: Dictionary, now: float) -> void:
	var at: Vector2 = t.pos
	var who := Sprites.pick(Sprites.PEOPLE, t.who if Sprites.PEOPLE.has(t.who) else "國民")
	var cage := Sprites.pick(Sprites.PEOPLE, "籠子")
	if not who.is_empty():
		Sprites.put(g, who, at)
	else:
		g.draw_circle(at + Vector2(0, -6), 8, Color("e8c39e"))  # 頭
		g.draw_rect(Rect2(at + Vector2(-7, 2), Vector2(14, 18)), Color("7fe0ff"))  # 身體
	if not t.free:
		if not cage.is_empty():
			Sprites.put(g, cage, at, false, Color(1, 1, 1, 0.55))  # 半透明: 看得到籠子裡的人
		else:
			for x in [-16, -6, 6, 16]:
				g.draw_line(at + Vector2(x, -22), at + Vector2(x, 24), Color("8a7a66"), 3.0)  # 籠子
		g.draw_arc(at, 34, -PI / 2, -PI / 2 + TAU * t.t / D.FREE_TIME, 32, Color("7fe0ff"), 4.0)
		g.draw_string(ThemeDB.fallback_font, at + Vector2(-40, -40 - 3.0 * sin(now * 4.0)), "救命！", HORIZONTAL_ALIGNMENT_CENTER, 80, 16, Color("7fe0ff"))
	else:
		g.draw_string(ThemeDB.fallback_font, at + Vector2(-30, -26), t.who, HORIZONTAL_ALIGNMENT_CENTER, 60, 14, Color("7fe0ff"))


static func ground(g: Game) -> void:
	var sim := g.sim
	var view := Rect2(g.camera.position - Vector2(1000, 700) / g.camera.zoom, Vector2(2000, 1400) / g.camera.zoom)
	var half := g.get_viewport_rect().size / 2.0 / g.camera.zoom
	if Sprites.ground(g, Rect2(g.camera.position + g.camera.offset - half, half * 2.0).grow(8.0)):  # 有地面圖: 只鋪鏡頭看得到的範圍
		g.draw_rect(Rect2(Vector2(view.position.x, sim.beast.y + 40), Vector2(view.size.x, 70)), Color(0.42, 0.35, 0.25, 0.35))  # 巨獸走過的路
		decor(g, Rect2(g.camera.position - half, half * 2.0).grow(60.0))
		return
	g.draw_rect(view, Color("4f6b3a"))
	var step := 120.0
	var start := (view.position / step).floor() * step
	var y := start.y
	while y < view.end.y:
		var x := start.x
		while x < view.end.x:
			var wobble := Vector2(sin(x * 0.013 + y) * 30, cos(y * 0.017 + x) * 30)
			g.draw_rect(Rect2(Vector2(x, y) + wobble, Vector2(10, 4)), Color("5d7c44"))
			x += step
		y += step
	# 巨獸走過的路
	g.draw_rect(Rect2(Vector2(view.position.x, sim.beast.y + 40), Vector2(view.size.x, 70)), Color(0.42, 0.35, 0.25, 0.35))


# 野外的樹、灌木、蘑菇 (只是畫面): 每一格照位置決定放不放、放哪一個, 巨獸走的路上不放
static func decor(g: Game, view: Rect2) -> void:
	var gap := Sprites.DECOR_GAP
	var road := g.sim.beast.y + 75.0
	for cy in range(floori(view.position.y / gap), ceili(view.end.y / gap)):
		for cx in range(floori(view.position.x / gap), ceili(view.end.x / gap)):
			var h := absi(hash(Vector2i(cx, cy)))
			if h % 100 >= Sprites.DECOR_CHANCE:
				continue
			var at := Vector2(cx + 0.2 + 0.6 * float(h / 100 % 97) / 97.0, cy + 0.2 + 0.6 * float(h / 9700 % 89) / 89.0) * gap
			if absf(at.y - road) < 110.0:
				continue
			Sprites.put(g, Sprites.DECOR[h / 13 % Sprites.DECOR.size()], at)


# 共鳴 (實驗): 巨獸周圍一圈是範圍; 英雄在裡面時, 有配到武器的塔會連一條線到英雄身上
static func resonance(g: Game, now: float) -> void:
	var sim := g.sim
	if sim.state != "play" or sim.towers.is_empty():
		return
	var on := Resonance.active(sim)
	g.draw_arc(sim.beast, D.RESONANCE_REACH, 0, TAU, 72, Color(1.0, 0.85, 0.4, 0.28 if on else 0.1), 2)
	for t: Sim.Tower in Resonance.linked(sim):
		var from := sim.beast + D.SLOTS[t.slot] + Vector2(0, -20)
		var color: Color = TOWER_COLORS[t.kind].lerp(Color(1.0, 0.85, 0.4), 0.4)
		color.a = 0.35 + 0.2 * sin(now * 5.0 + t.slot)
		g.draw_line(from, sim.hero, color, 3)
		g.draw_circle(from.lerp(sim.hero, fmod(now * 0.8 + t.slot * 0.17, 1.0)), 4, Color(1, 1, 1, 0.8))  # 沿著線跑的光點


# 黑潮沼澤: 整片地面偏暗, 泥沼畫成深色的圓 (大小就是會變慢的範圍)
static func mud(g: Game) -> void:
	var sim := g.sim
	if not D.MAPS[sim.map].mud:
		return
	g.draw_rect(Rect2(g.camera.position - Vector2(1200, 900) / g.camera.zoom, Vector2(2400, 1800) / g.camera.zoom), Color(0.1, 0.15, 0.2, 0.3))
	for m in sim.mud:
		g.draw_circle(m, D.MUD_REACH, Color(0.16, 0.2, 0.14, 0.85))
		g.draw_circle(m + Vector2(-14, -10), D.MUD_REACH * 0.5, Color(0.22, 0.28, 0.2, 0.9))


static func beast(g: Game, now: float) -> void:
	var sim := g.sim
	var b := sim.beast
	var walking := not sim.night and sim.state == "play"
	var stride := sin(now * 3.0) * 8.0 if walking else 0.0
	var wagon := Sprites.sheet("wagon")
	g.draw_set_transform(b + (Vector2(12, 125) if wagon != null else Vector2(0, 70)), 0, Vector2(1, 0.3))
	g.draw_circle(Vector2.ZERO, 230 if wagon != null else 170, Color(0, 0, 0, 0.25))
	g.draw_set_transform(Vector2.ZERO)
	var art := Sprites.sheet("beast")
	if wagon != null:  # D-027 提議中: 戰車取代巨獸; 走路時上下顛一格
		var rattle := 1.0 if walking and sin(now * 9.0) > 0.0 else 0.0
		g.draw_texture_rect(wagon, Rect2((b + Sprites.WAGON_AT + Vector2(0, rattle)).round(), wagon.get_size() * Sprites.WAGON_SCALE), false)
	elif art != null:  # 素材圖: 腳、頭、身體三塊, 放大 3 倍; 腳和頭照原本的節奏動 (圖的格子見 assets/beast/make_beast.py)
		for i in 4:
			var x := -116.0 + i * 76.0
			var lift := stride * (1.0 if i % 2 == 0 else -1.0)
			g.draw_texture_rect_region(art, Rect2((b + Vector2(x - 21 + lift, 44 - maxf(0.0, lift))).round(), Vector2(42, 66)), Rect2(144, 40, 14, 22))
		g.draw_texture_rect_region(art, Rect2((b + Vector2(119, -63 + sin(now * 1.5) * 4.0)).round(), Vector2(120, 108)), Rect2(144, 0, 40, 36))
		g.draw_texture_rect_region(art, Rect2(b.round() - Vector2(240, 126), Vector2(432, 240)), Rect2(0, 0, 144, 80))
	else:
		var leg := Color("6b4a2f")
		for i in 4:
			var x := -110.0 + i * 70.0
			var lift := stride * (1.0 if i % 2 == 0 else -1.0)
			g.draw_rect(Rect2(b + Vector2(x - 14 + lift, 30 - maxf(0.0, lift)), Vector2(28, 50)), leg)
		g.draw_set_transform(b, 0, Vector2(1, 0.62))
		g.draw_circle(Vector2.ZERO, 150, Color("8a6a45"))
		g.draw_circle(Vector2(0, -10), 128, Color("a2825a"))
		g.draw_set_transform(Vector2.ZERO)
		var head := b + Vector2(175, -10 + sin(now * 1.5) * 4.0)
		g.draw_circle(head, 42, Color("8a6a45"))
		g.draw_circle(head + Vector2(18, -10), 7, Color("ffd45e"))
		g.draw_rect(Rect2(b + Vector2(-210, -8), Vector2(60, 18)), Color("8a6a45"))
	for i in D.SLOTS.size():
		var at := sim.slot_pos(i)
		var t: Sim.Tower = sim.tower_at(i)
		if t == null:
			var near := sim.slot_near_hero() == i or range(1, sim.party()).any(func(who: int) -> bool: return sim.slot_near(who) == i)
			g.draw_arc(at, 18, 0, TAU, 20, Color(1, 0.95, 0.7, 0.9 if near else 0.45), 3 if near else 2)
		else:
			var img := Sprites.pick(Sprites.TOWERS, t.kind)
			if not img.is_empty():  # 素材圖: 塔身加頂上的圖; 滿級進化多墊一層、頂上的圖描金邊; 等級的小黃點移到塔腳
				var top := at
				if t.lv >= D.TOWER_MAX_LV:
					Sprites.put(g, Sprites.TOWER_RAISE, at)
					top = at - Vector2(0, Sprites.side(Sprites.TOWER_RAISE))
					Sprites.put(g, Sprites.TOWER_BASE, top)
					Sprites.rim(g, img, top, false, Color("ffd45e"), 2.0)
				else:
					Sprites.put(g, Sprites.TOWER_BASE, top)
				Sprites.put(g, img, top)
				for l in t.lv:
					g.draw_rect(Rect2(at + Vector2(-15 + l * 11, 12), Vector2(8, 8)), Color("14101c"))
					g.draw_rect(Rect2(at + Vector2(-14 + l * 11, 13), Vector2(6, 6)), Color("ffd45e"))
				continue
			var color: Color = TOWER_COLORS[t.kind]  # 佔位: 之後換塔的美術
			if t.lv >= D.TOWER_MAX_LV:  # 滿級進化: 更高、頂上加金色
				g.draw_rect(Rect2(at - Vector2(20, 46), Vector2(40, 56)), color.darkened(0.15))
				g.draw_rect(Rect2(at - Vector2(22, 52), Vector2(44, 10)), Color("ffd45e"))
			else:
				g.draw_rect(Rect2(at - Vector2(16, 30), Vector2(32, 40)), color)
			for l in t.lv:
				g.draw_rect(Rect2(at + Vector2(-14 + l * 10, -40), Vector2(7, 7)), Color("ffd45e"))
	bar(g, b + Vector2(0, -120), 160, sim.beast_hp / sim.beast_max, Color("ffb347"))


static func enemy(g: Game, e: Sim.Enemy, seen: Rect2) -> void:
	var kind := e.kind
	var p := e.pos
	var info: Dictionary = D.ENEMIES[kind]
	var size: float = info.size * (D.ELITE_SIZE if e.elite else 1.0)  # 精英大一圈
	if not seen.grow(size * 1.5 + 12.0).has_point(p):  # 整隻 (含影子、角、血條) 都在畫面外
		return
	var img := Sprites.pick(Sprites.ENEMIES, kind)
	if not img.is_empty():
		enemy_sprite(g, e, img, size)
		return
	var color: Color = ENEMY_COLORS[kind]
	if e.slow > 0.0 or e.freeze > 0.0:
		color = color.lerp(Color("9fe3ff"), 0.6)  # 被寒霜減速
	if e.flash > 0.0:
		color = Color.WHITE
	g.draw_mesh(disc, null, Transform2D(0.0, Vector2(size, size * 0.35), 0.0, p + Vector2(0, size)), Color(0, 0, 0, 0.25))
	if kind == D.BOSS or kind == D.BOSS_MINION:  # 頭上的角
		for side in [-1.0, 1.0]:
			g.draw_colored_polygon(PackedVector2Array([p + Vector2(side * size * 0.3, -size * 0.7), p + Vector2(side * size * 0.9, -size * 1.5), p + Vector2(side * size * 0.75, -size * 0.45)]), Color("f1e3c4"))
	var heavy := kind == "重甲"
	if heavy:
		g.draw_rect(Rect2(p - Vector2(size, size), Vector2(size, size) * 2), color)
		if e.elite:  # 精英: 金色外框
			g.draw_rect(Rect2(p - Vector2(size, size), Vector2(size, size) * 2), Color("ffd45e"), false, 4.0)
	else:
		g.draw_mesh(disc, null, Transform2D(0.0, Vector2(size, size), 0.0, p), color)
		if e.elite:
			g.draw_arc(p, size, 0, TAU, 32, Color("ffd45e"), 4.0)
	var eye := maxf(2.0, size * 0.18)
	g.draw_mesh(disc, null, Transform2D(0.0, Vector2(eye, eye), 0.0, p + Vector2(-size * 0.35, -size * 0.2)), Color("8ff0ff"))
	g.draw_mesh(disc, null, Transform2D(0.0, Vector2(eye, eye), 0.0, p + Vector2(size * 0.35, -size * 0.2)), Color("8ff0ff"))
	if e.hp < e.max_hp and (heavy or e.elite):
		bar(g, p + Vector2(0, -size - 10), size * 2, e.hp / e.max_hp, Color("ff6a6a"))


# 用素材圖畫一隻怪。圖只有一個朝向: 朝目標左右翻面, 走動時每走一小段路就往上跳一格 (停住或被沙漏定住就不跳)
static func enemy_sprite(g: Game, e: Sim.Enemy, img: Dictionary, size: float) -> void:
	var sim := g.sim
	var p := e.pos
	var scale: int = roundi(img.scale * D.ELITE_SIZE) if e.elite else int(img.scale)  # 精英大一圈
	var px := Sprites.side(img, scale)
	var goal := sim.hero if D.ENEMIES[e.kind].chase and p.distance_squared_to(sim.hero) < D.CHASE_RANGE * D.CHASE_RANGE else sim.beast
	var flip := goal.x < p.x
	g.draw_mesh(disc, null, Transform2D(0.0, Vector2(size, size * 0.35), 0.0, p + Vector2(0, px * 0.44)), Color(0, 0, 0, 0.25))
	var at := p + Vector2(0, -float(scale) if sin(p.x * 0.2 + p.y * 0.13) > 0.3 else 0.0)
	if e.elite:  # 精英: 沿著外形描金邊
		Sprites.rim(g, img, at, flip, Color("ffd45e"), 4.0, scale)
	if e.flash > 0.0:  # 被打到閃白
		Sprites.put(g, img, at, flip, Color.WHITE, true, scale)
	else:
		Sprites.put(g, img, at, flip, Color.WHITE, false, scale)
		if e.slow > 0.0 or e.freeze > 0.0:  # 被寒霜減速、被沙漏定住: 蓋一層半透明的淺藍
			Sprites.put(g, img, at, flip, Color(0.62, 0.89, 1.0, 0.6), true, scale)
	if e.hp < e.max_hp and (e.kind == "重甲" or e.elite):
		bar(g, p + Vector2(0, -px / 2.0 - 12), size * 2, e.hp / e.max_hp, Color("ff6a6a"))


# 寶箱: 金色箱子, 會一閃一閃
static func chest(g: Game, at: Vector2, now: float) -> void:
	if at.distance_to(g.camera.position) > 1100 / g.camera.zoom.x:
		return
	var glow := 0.5 + 0.5 * sin(now * 5.0)
	g.draw_circle(at, 30 + glow * 6, Color(1.0, 0.85, 0.3, 0.18 + 0.12 * glow))
	var img := Sprites.pick(Sprites.ITEMS, "寶箱")
	if not img.is_empty():
		Sprites.put(g, img, at)
		return
	g.draw_rect(Rect2(at + Vector2(-18, -6), Vector2(36, 20)), Color("b8791f"))
	g.draw_rect(Rect2(at + Vector2(-20, -18), Vector2(40, 14)), Color("ffd45e"))
	g.draw_rect(Rect2(at + Vector2(-20, -18), Vector2(40, 32)), Color("5a3a12"), false, 2.0)
	g.draw_rect(Rect2(at + Vector2(-4, -8), Vector2(8, 8)), Color("fff3c4"))
# 地上道具: 各一個小圖示加名字, 上下浮動讓人注意到
static func pickup(g: Game, item: Dictionary, now: float) -> void:
	var base: Vector2 = item.pos
	if base.distance_to(g.camera.position) > 1100 / g.camera.zoom.x:
		return
	if item.get("left", D.PICKUP_LIFE) < D.PICKUP_BLINK and fmod(now, 0.3) < 0.12:  # 快消失了: 閃
		return
	var p := base + Vector2(0, sin(now * 4.0 + base.x) * 4.0 - 6.0)
	var glow := 0.3 + 0.2 * sin(now * 6.0 + base.x)
	g.draw_set_transform(base + Vector2(0, 12), 0, Vector2(1, 0.35))
	g.draw_circle(Vector2.ZERO, 12, Color(0, 0, 0, 0.3))
	g.draw_set_transform(Vector2.ZERO)
	g.draw_circle(p, 18, Color(1, 1, 1, glow * 0.5))
	var img := Sprites.pick(Sprites.PICKUPS, item.kind)
	Sprites.put(g, img, p)
	match item.kind if img.is_empty() else "":  # 有素材圖的上面畫過了, 沒有的畫色塊
		"烤肉":  # 紅色的肉加一根骨頭
			g.draw_line(p + Vector2(4, 4), p + Vector2(14, 12), Color("f1e3c4"), 4)
			g.draw_circle(p, 10, Color("d9483b"))
			g.draw_circle(p + Vector2(-3, -3), 4, Color("ff8a6a"))
		"磁石":  # 藍色的 U 形磁鐵
			g.draw_arc(p + Vector2(0, -2), 9, PI, TAU, 12, Color("3f8cff"), 6)
			g.draw_rect(Rect2(p + Vector2(-12, -2), Vector2(6, 8)), Color("3f8cff"))
			g.draw_rect(Rect2(p + Vector2(6, -2), Vector2(6, 8)), Color("3f8cff"))
			g.draw_rect(Rect2(p + Vector2(-12, 6), Vector2(6, 4)), Color.WHITE)
			g.draw_rect(Rect2(p + Vector2(6, 6), Vector2(6, 4)), Color.WHITE)
		"震波":  # 白黃色的星芒加一圈
			var star := PackedVector2Array()
			for i in 8:
				star.append(p + Vector2.from_angle(TAU * i / 8 - PI / 2) * (12.0 if i % 2 == 0 else 5.0))
			g.draw_colored_polygon(star, Color("fff3a0"))
			g.draw_arc(p, 14, 0, TAU, 20, Color(1, 1, 1, 0.9), 2)
		"沙漏":  # 紫色的兩個三角形
			g.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, -12), p + Vector2(9, -12), p]), Color("b06cff"))
			g.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, 12), p + Vector2(9, 12), p]), Color("8a4be0"))
			g.draw_line(p + Vector2(-11, -12), p + Vector2(11, -12), Color("f1e3c4"), 3)
			g.draw_line(p + Vector2(-11, 12), p + Vector2(11, 12), Color("f1e3c4"), 3)
	var font := ThemeDB.fallback_font
	g.draw_string_outline(font, base + Vector2(-30, 30), item.kind, HORIZONTAL_ALIGNMENT_CENTER, 60, 13, 4, Color(0.07, 0.05, 0.1))
	g.draw_string(font, base + Vector2(-30, 30), item.kind, HORIZONTAL_ALIGNMENT_CENTER, 60, 13, Color("f4ecd8"))


const PLAYER_COLORS := [Color("7dff6a"), Color("6ad0ff"), Color("ff9de0"), Color("ffe066")]  # D-019 提議中: 1P～4P 的標示顏色


static func hero(g: Game, now: float) -> void:
	var sim := g.sim
	if sim.down > 0.0:
		return
	var p := sim.hero
	g.draw_set_transform(p + Vector2(0, 16), 0, Vector2(1, 0.35))
	g.draw_circle(Vector2.ZERO, 16, Color(0, 0, 0, 0.3))
	g.draw_set_transform(Vector2.ZERO)
	var img := Sprites.pick(Sprites.HEROES, sim.hero_kind)
	if not img.is_empty():  # 素材圖: 左右翻面, 每走一小段路往上跳一格; 被打到染紅
		var hop := -float(img.scale) if sin(p.x * 0.16 + p.y * 0.11) > 0.3 else 0.0
		Sprites.put(g, img, p + Vector2(0, hop), g.face_left, Color.WHITE if sim.hero_hit <= 0.15 else Color("ff5a5a"))
	else:
		var color: Color = HERO_COLORS[sim.hero_kind] if sim.hero_hit <= 0.15 else Color("ff5a5a")  # 佔位: 之後換英雄美術
		g.draw_circle(p, 15, color)
		g.draw_circle(p + Vector2(-6 if g.face_left else 6, -4), 4, Color.WHITE)
	bar(g, p + Vector2(0, -30), 40, sim.hero_hp / sim.hero_max, Color("7dff6a"))
	if sim.weapons.has("旋斧"):
		var n: int = sim.weapons["旋斧"]
		for i in n:
			var at := p + Vector2.from_angle(now * 6.0 + TAU * i / n) * sim.axe_reach()
			var big: bool = sim.evolved.has("旋斧")  # 進化成風暴斧
			var axe := Sprites.pick({"旋斧": Sprites.AXE}, "旋斧")
			if not axe.is_empty():
				Sprites.put(g, axe, at, false, Color("ff9a6a") if big else Color.WHITE, false, 3 if big else 0)
				continue
			g.draw_rect(Rect2(at - Vector2(12, 12) if big else at - Vector2(8, 8), Vector2(24, 24) if big else Vector2(16, 16)), Color("ff8a5c") if big else Color("c9ced8"))


static func fx(g: Game) -> void:
	for s in g.fx_shots:  # [起點, 終點, 誰射的, 剩餘秒數]
		var gone: float = 1.0 - s[3] / g.SHOT_LIFE
		if gone < 0.5:
			g.draw_line(s[0], s[1], Color("ffd45e"), 3)
		var img := Sprites.pick(Sprites.SHOTS, s[2])
		if not img.is_empty():  # 武器或塔的圖沿著線飛過去
			Sprites.put(g, img, s[0].lerp(s[1], gone), s[1].x < s[0].x)
	for b in g.fx_bursts:
		var grow: float = 1.0 - b[4] / b[3]
		var tint: Color = b[2]
		g.draw_circle(b[0], b[1] * (0.4 + 0.6 * grow), Color(tint.lightened(0.3), 0.45 * (1.0 - grow)))  # 爆炸範圍內整片閃亮
		g.draw_arc(b[0], b[1] * (0.4 + 0.6 * grow), 0, TAU, 40, Color(tint, 1.0 - grow), 6)
	for p in g.fx_pops:
		var spread: float = (0.35 - p[1]) / 0.35
		for i in 8:
			var at: Vector2 = p[0] + Vector2.from_angle(i * TAU / 8 + p[0].x) * (8 + spread * 46) + Vector2(0, spread * spread * 30)
			var size: float = 10.0 * (1.0 - spread) + 2.0
			g.draw_rect(Rect2(at - Vector2.ONE * size / 2, Vector2.ONE * size), Color("6a3c8e") if i % 2 == 0 else Color("8ff0ff"))
	var font := ThemeDB.fallback_font
	for h in g.fx_hits:
		var alpha: float = clampf(h[2] / 0.5 * 2.0, 0.0, 1.0)
		var at: Vector2 = h[0] + Vector2(-8, -(0.5 - h[2]) * 60)
		g.draw_string_outline(font, at, h[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Color(0.07, 0.05, 0.1, alpha))
		g.draw_string(font, at, h[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, alpha))


static func bar(g: Game, at: Vector2, width: float, ratio: float, color: Color) -> void:
	var corner := at - Vector2(width / 2, 0)
	g.draw_rect(Rect2(corner - Vector2(2, 2), Vector2(width + 4, 10)), Color("14101c"))
	g.draw_rect(Rect2(corner, Vector2(width * clampf(ratio, 0.0, 1.0), 6)), color)
