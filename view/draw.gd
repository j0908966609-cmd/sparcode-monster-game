extends RefCounted
# 繪圖。view/sprites.gd 的對照表裡有圖的就畫素材圖, 沒有的 (或設定頁把素材圖關掉) 畫暫代的色塊

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Game := preload("res://game.gd")
const Sprites := preload("res://view/sprites.gd")
const Resonance := preload("res://logic/resonance.gd")
const Ground := preload("res://view/ground.gd")
const Units := preload("res://view/units.gd")
const Beast := preload("res://view/beast.gd")
const Items := preload("res://view/items.gd")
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
	Units.begin(now)
	Ground.draw(g)  # 草地、路、泥沼 (view/ground.gd)
	# 畫面外的不畫: seen 是鏡頭看得到的範圍 (含震動的位移) 再多留 40
	var half := g.get_viewport_rect().size / 2.0 / g.camera.zoom
	var seen := Rect2(g.camera.position + g.camera.offset - half, half * 2.0).grow(40.0)
	var small := seen.grow(8.0)  # 養分、經驗、酸液: 半徑都不到 8
	Items.crystals(g, now, seen)
	for z in sim.zones:  # 毒池
		g.draw_circle(z.pos, z.r, Color(0.45, 0.9, 0.25, 0.25 * minf(1.0, z.t)))
		g.draw_arc(z.pos, z.r, 0, TAU, 32, Color(0.55, 1.0, 0.3, 0.6 * minf(1.0, z.t)), 2)
	Beast.draw(g, now)  # 巨獸和背上的塔 (view/beast.gd)
	resonance(g, now)
	Items.orbs(g, now, small)
	for at in sim.chests:
		Items.chest(g, at, now)
	if not sim.trapped.is_empty():
		npc(g, sim.trapped, now)
	for p in sim.pickups:
		Items.pickup(g, p, now)
	Units.enemies(g, seen)  # 怪 (view/units.gd)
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
	g.draw_circle(at + Vector2(0, -6), 8, Color("e8c39e"))  # 頭
	g.draw_rect(Rect2(at + Vector2(-7, 2), Vector2(14, 18)), Color("7fe0ff"))  # 身體
	if not t.free:
		for x in [-16, -6, 6, 16]:
			g.draw_line(at + Vector2(x, -22), at + Vector2(x, 24), Color("8a7a66"), 3.0)  # 籠子
		g.draw_arc(at, 34, -PI / 2, -PI / 2 + TAU * t.t / D.FREE_TIME, 32, Color("7fe0ff"), 4.0)
		g.draw_string(ThemeDB.fallback_font, at + Vector2(-40, -40 - 3.0 * sin(now * 4.0)), "救命！", HORIZONTAL_ALIGNMENT_CENTER, 80, 16, Color("7fe0ff"))
	else:
		g.draw_string(ThemeDB.fallback_font, at + Vector2(-30, -26), t.who, HORIZONTAL_ALIGNMENT_CENTER, 60, 14, Color("7fe0ff"))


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


const PLAYER_COLORS := [Color("7dff6a"), Color("6ad0ff"), Color("ff9de0"), Color("ffe066")]  # D-019 提議中: 1P～4P 的標示顏色


static func hero(g: Game, now: float) -> void:
	var sim := g.sim
	if sim.down > 0.0:
		return
	var p := sim.hero
	Units.hero(g)  # 影子和身體 (view/units.gd)
	bar(g, p + Vector2(0, -30), 40, sim.hero_hp / sim.hero_max, Color("7dff6a"))
	if sim.weapons.has("旋斧"):
		var n: int = sim.weapons["旋斧"]
		for i in n:
			var at := p + Vector2.from_angle(now * 6.0 + TAU * i / n) * sim.axe_reach()
			var big: bool = sim.evolved.has("旋斧")  # 進化成風暴斧
			g.draw_rect(Rect2(at - Vector2(12, 12) if big else at - Vector2(8, 8), Vector2(24, 24) if big else Vector2(16, 16)), Color("ff8a5c") if big else Color("c9ced8"))


static func fx(g: Game) -> void:
	for s in g.fx_shots:
		g.draw_line(s[0], s[1], Color("ffd45e"), 3)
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
