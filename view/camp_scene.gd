extends Control
# 扎營選路的畫面 (D-083 提議中): 左邊是營火、坐著的英雄和趴著的戰車, 右邊攤開一張紙地圖。
# 圖是 Codex 畫的 (assets/camp_scene), 路和站的位置照 view/route_map.gd 由程式畫。什麼時候出現、收起來照 view/camp.gd。
# 放在 HUD 底下 (game.gd), 所以暗下去的黑幕和「紮營休息」的字卡會蓋在上面。座標一格 = 畫面上 2 個單位

const D := preload("res://data.gd")
const UI := preload("res://view/ui.gd")
const Camp := preload("res://view/camp.gd")
const RouteMap := preload("res://view/route_map.gd")
const Sim := preload("res://sim.gd")

const DIR := "res://assets/camp_scene/"
const SKY := preload(DIR + "sky.png")
const GROUND := preload(DIR + "ground.png")
const TREES := preload(DIR + "trees.png")
const GRASS := preload(DIR + "grass.png")
const BEAST := preload(DIR + "beast.png")
const FIRE := preload(DIR + "fire.png")
const GLOW := preload(DIR + "glow.png")
const PAPER := preload(DIR + "paper.png")
const SEALS := preload(DIR + "seals.png")
const BOSS := preload(DIR + "boss.png")
const RING := preload(DIR + "ring.png")
const WIND := preload("res://view/wind.gdshader")
const HEROES := {"獵人": preload(DIR + "hunter.png"), "鬥士": preload(DIR + "warrior.png"), "術士": preload(DIR + "warlock.png"), "工兵": preload(DIR + "engineer.png")}
const HIP := {"獵人": 46, "鬥士": 46, "術士": 40, "工兵": 46}  # 屁股在圖上的第幾格 (從左邊數), 要對到木頭上

const UNIT := 2.0
const SHIFT := -24.0  # 地面的圖往左挪, 營火才在地圖紙左邊那塊的中間
const HEARTH := Vector2(160, 366)  # 火焰的底
const SEAT := [Vector2(66, 346), Vector2(254, 346)]  # 左、右那位的屁股在哪裡、腳底多低
const BEAST_AT := Vector2(-6, 44)
const LAMPS := [Vector2(151, 147), Vector2(215, 136)]  # 燈籠在戰車圖上的位置
const PAPER_AT := Vector2(306, 20)
const ROLL := 34.0  # 上下兩根捲軸各多高
const UNROLL := 0.55  # 地圖攤開、捲起來各幾秒
const LOOP := [0, 1, 0, 1, 0, 1, 0, 3, 2, 2, 2, 3]  # 坐著的動作: 呼吸幾次, 再喝一口、烤火、點火苗、看扳手
const BEAT := 0.62
const KINDS := ["採集地", "森林", "山谷", "獵場", "遺跡"]  # seals.png 由左到右
const TINTS := {"王國平原": Color("6f9a3a"), "黑潮沼澤": Color("7a58b0"), "灰燼荒原": Color("cf5426")}  # 圓章外圈: 哪張地圖
const INK := Color("3a2213")
const FADED := Color("8a6843")
const RED := Color("a3241c")

var g
var opened := 0.0  # 地圖什麼時候開始攤開
var plan := {}
var ways := {}  # plan 的每條路切成一點一點
var drawn_for := []  # plan 是照哪一張路線圖排的
var light := Control.new()
var over := Control.new()


func _init(game) -> void:
	g = game
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false
	layer_of(func(c: Control) -> void: sky(c))
	windy(TREES, 236.0 / 400.0, 2.4)
	windy(GRASS, 0.0, 1.0)
	layer_of(func(c: Control) -> void: people(c))
	light.draw.connect(func() -> void: glow(light))
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	light.material = add
	add_layer(light)
	over.draw.connect(func() -> void: front(over))
	add_layer(over)


func add_layer(c: Control) -> void:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)


func layer_of(paint: Callable) -> void:
	var c := Control.new()
	c.draw.connect(func() -> void: paint.call(c))
	add_layer(c)


func windy(tex: Texture2D, base: float, reach: float) -> void:
	var m := ShaderMaterial.new()
	m.shader = WIND
	m.set_shader_parameter("base", base)
	m.set_shader_parameter("reach", reach)
	var c := Control.new()
	c.material = m
	c.draw.connect(func() -> void:
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * UNIT)
		c.draw_texture(tex, Vector2(SHIFT, 0)))
	add_layer(c)


func _process(_delta: float) -> void:
	var on := Camp.seated()
	if on and not visible:
		opened = 0.0
		if not g.sim.route.is_empty():
			layout()  # 趁畫面還是黑的先排好
	visible = on
	if not on:
		return
	if Camp.stage == "rest" and opened == 0.0:
		opened = Camp.clock()
	for c: Control in get_children():
		if c.material is ShaderMaterial:
			c.material.set_shader_parameter("clock", fmod(Camp.clock(), 1000.0))
		else:
			c.queue_redraw()


# 收營: 火熄了幾秒 (負的 = 還燒著)
func out() -> float:
	return Camp.clock() - Camp.since if Camp.stage == "out" else -1.0


# 火光多亮: 小小地跳, 「減少閃光」時不跳
func warm() -> float:
	if out() >= 0.0:
		return maxf(0.0, 1.0 - out() / 0.35) * 0.9
	var t := Camp.clock()
	return 0.9 if g.settings.calm else 0.88 + 0.07 * sin(t * 7.3) + 0.05 * sin(t * 12.7 + 1.0)


# 地圖攤開多少 (0 捲著 ～ 1 全開)
func spread() -> float:
	if opened == 0.0:
		return 0.0
	var t := clampf((Camp.clock() - opened) / UNROLL, 0.0, 1.0)
	if out() >= 0.0:
		t = minf(t, clampf(1.0 - out() / UNROLL, 0.0, 1.0))
	return 1.0 - pow(1.0 - t, 3.0)


func sky(c: Control) -> void:
	var t := Camp.clock()
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * UNIT)
	var w := SKY.get_width()
	var x := -floorf(fmod(t * 3.0, w))
	c.draw_texture(SKY, Vector2(x, 0))
	c.draw_texture(SKY, Vector2(x + w, 0))
	c.draw_texture(GROUND, Vector2(SHIFT, 0))


func people(c: Control) -> void:
	var t := Camp.clock()
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * UNIT)
	cell(c, BEAST, 4, [0, 1, 2, 2, 1, 0, 3, 3][int(t / 0.42) % 8], BEAST_AT)
	for who in mini(g.sim.party(), 2):
		if (g.sim.down if who == 0 else g.sim.mates[who - 1].down) > 0.0:
			continue
		var kind: String = g.sim.hero_kind if who == 0 else g.sim.mates[who - 1].hero_kind
		var tex: Texture2D = HEROES.get(kind, HEROES["獵人"])
		var f: int = LOOP[int(t / BEAT + who * 5.5) % LOOP.size()]
		var at: Vector2 = SEAT[who]
		at.x -= HIP.get(kind, 46) if who == 0 else tex.get_width() / 4 - HIP.get(kind, 46)
		cell(c, tex, 4, f, at - Vector2(0, tex.get_height()), who == 1)
	if out() < 0.0:
		var size := Vector2(FIRE.get_width() / 8.0, FIRE.get_height())
		cell(c, FIRE, 8, int(t * 10.0) % 8, HEARTH - Vector2(size.x / 2.0, size.y).floor())
		embers(c, t)
	smoke(c, t)


static func cell(c: Control, tex: Texture2D, count: int, f: int, at: Vector2, flip := false) -> void:
	var size := Vector2(tex.get_width() / float(count), tex.get_height())
	c.draw_texture_rect_region(tex, Rect2(at.round(), Vector2(-size.x if flip else size.x, size.y)), Rect2(Vector2(size.x * f, 0), size))


# 火星: 從火裡往上飄, 左右晃, 越高越暗
static func embers(c: Control, t: float) -> void:
	for i in 14:
		var life := 1.7 + 0.13 * (i % 5)
		var age := fmod(t + i * 0.37, life) / life
		var turn := floorf((t + i * 0.37) / life)
		var x := sin(i * 12.9 + turn * 4.1) * 12.0 + sin(age * 6.0 + i) * 6.0 * age
		var color := Color("ffe08a") if age < 0.3 else Color("ff9a3a") if age < 0.65 else Color("c8461e")
		c.draw_rect(Rect2((HEARTH + Vector2(x, -58.0 - age * 95.0)).round(), Vector2.ONE * (2.0 if i % 4 == 0 and age < 0.5 else 1.0)), Color(color, 1.0 - age * age))


# 煙: 平常淡淡幾縷; 火熄了冒一大團
func smoke(c: Control, t: float) -> void:
	var dead := out()
	for i in 12 if dead >= 0.0 else 6:
		var age := (dead - i * 0.09) / 1.3 if dead >= 0.0 else fmod(t / 4.2 + i / 6.0, 1.0)
		if age <= 0.0 or age >= 1.0:
			continue
		var at := HEARTH + Vector2(sin(i * 2.4 + age * 5.0) * (3.0 + age * 12.0), (-10.0 if dead >= 0.0 else -92.0) - age * 80.0)
		var half := 2.0 + floorf(age * 5.0)
		var a := (0.75 if dead >= 0.0 else 0.13) * (1.0 - age)
		c.draw_rect(Rect2((at - Vector2(half, half - 1.0)).round(), Vector2(half * 2.0, half * 2.0 - 2.0)), Color(0.66, 0.63, 0.68, a))
		c.draw_rect(Rect2((at - Vector2(half - 1.0, half)).round(), Vector2(half * 2.0 - 2.0, half * 2.0)), Color(0.66, 0.63, 0.68, a))


func glow(c: Control) -> void:
	var t := Camp.clock()
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * UNIT)
	var w := warm()
	if w > 0.0:
		for part: Array in [[Vector2(400, 300), 0.26], [Vector2(190, 140), 0.2]]:
			c.draw_texture_rect(GLOW, Rect2(HEARTH + Vector2(0, -24) - part[0] / 2.0, part[0]), false, Color(1.0, 0.48, 0.16, part[1] * w))
	for i in LAMPS.size():
		var a := 0.3 if g.settings.calm else 0.28 + 0.05 * sin(t * 3.1 + i * 2.0)
		c.draw_texture_rect(GLOW, Rect2(BEAST_AT + LAMPS[i] - Vector2(30, 27), Vector2(60, 54)), false, Color(1.0, 0.62, 0.22, a))


# ---- 地圖 ----

func front(c: Control) -> void:
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * UNIT)
	for i in 7:  # 螢火蟲: 草地上慢慢飄, 亮一下暗一下
		var t := Camp.clock() * 0.35 + i * 7.3
		var at := Vector2(20.0 + i * 41.0 + sin(t * 1.3) * 16.0, 268.0 + sin(t * 1.9 + i) * 26.0)
		var a := 0.6 if g.settings.calm else maxf(0.0, sin(t * 3.1 + i * 2.0))
		c.draw_rect(Rect2(at.round(), Vector2.ONE), Color(0.86, 1.0, 0.5, a))
	var open := spread()
	if open <= 0.0:
		return
	var size := PAPER.get_size()
	var y := roundf(lerpf(ROLL, size.y - ROLL, open))  # 下面那根捲軸現在在哪裡
	c.draw_rect(Rect2(PAPER_AT + Vector2(10, 6), Vector2(size.x - 14.0, y + ROLL - 4.0)), Color(0, 0, 0, 0.35))
	c.draw_texture_rect_region(PAPER, Rect2(PAPER_AT, Vector2(size.x, y)), Rect2(0, 0, size.x, y))
	c.draw_texture_rect_region(PAPER, Rect2(PAPER_AT + Vector2(0, y), Vector2(size.x, ROLL)), Rect2(0, size.y - ROLL, size.x, ROLL))
	if open >= 0.999:
		chart(c, clampf((Camp.clock() - opened - UNROLL) / 0.3, 0.0, 1.0))


# 站的中心在畫面上的哪裡
func at(i: int) -> Vector2:
	layout()
	return (PAPER_AT + plan.at[i]) * UNIT


func layout() -> void:
	if is_same(drawn_for, g.sim.route) and not plan.is_empty():
		return
	drawn_for = g.sim.route
	plan = RouteMap.plan(g.sim.route)
	ways = {}
	for k: Array in plan.roads:
		ways[k] = RouteMap.walk(plan.roads[k], 1.0)


func chart(c: Control, ink: float) -> void:
	layout()
	var sim: Sim = g.sim
	var r: Array = sim.route
	var focus: int = g.main_menu.route_focus
	var t := Camp.clock()
	var ahead := {sim.node: true}  # 從現在這裡還走得到的站 (編號小的在下層, 照順序走一遍就好)
	for i in r.size():
		if ahead.has(i):
			for n: int in r[i].next:
				ahead[n] = true
	c.draw_set_transform(PAPER_AT * UNIT, 0.0, Vector2.ONE * UNIT)
	for k: Array in ways:
		var done: bool = sim.trail.has(k[0]) and sim.trail.has(k[1])
		var live: bool = k[0] == sim.node and sim.fork.has(k[1])
		var hot: bool = live and k[1] == focus
		var color := RED if hot or done else INK if live else Color(FADED, 0.85 if ahead.has(k[0]) else 0.35)
		var line: PackedVector2Array = ways[k]
		var slide := int(t * 14.0) if hot else 0  # 選到的那條: 虛線往前走
		for j in line.size():
			if done or posmod(j - slide, 8) < 5:
				var wide := 2.0
				c.draw_rect(Rect2((line[j] - Vector2.ONE * wide / 2.0).round(), Vector2.ONE * wide), Color(color, color.a * ink))
	for i in r.size():
		var n: Dictionary = r[i]
		var p: Vector2 = plan.at[i]
		var here: bool = i == sim.node
		var open: bool = sim.fork.has(i)
		var a := ink * (1.0 if here or open or ahead.has(i) or sim.trail.has(i) else 0.4)
		if open and i != focus and not g.settings.calm:  # 可以選的站輕輕上下跳, 一眼看得到
			p.y -= roundf(maxf(0.0, sin(t * 4.0 - sim.fork.find(i) * 1.1)) * 2.0)
		if n.kind == D.ROUTE_BOSS:
			if i == focus:
				c.draw_texture_rect(BOSS, Rect2(p - BOSS.get_size() / 2.0 - Vector2(2, 2), BOSS.get_size() + Vector2(4, 4)), false, Color(1.0, 0.75, 0.3, a))
			c.draw_texture(BOSS, (p - BOSS.get_size() / 2.0).round(), Color(1, 1, 1, a))
			continue
		if i == focus:
			c.draw_texture_rect(RING, Rect2((p - Vector2(28, 28)).round(), Vector2(56, 56)), false, Color(RED, a))
		var tint: Color = TINTS.get(n.map, FADED)
		c.draw_texture(RING, (p - Vector2(26, 26)).round(), Color(tint if open or here else tint.lerp(Color("d8b98a"), 0.45), a))
		c.draw_texture_rect_region(SEALS, Rect2((p - Vector2(21, 21)).round(), Vector2(42, 42)), Rect2(KINDS.find(n.kind) * 42.0, 0, 42, 42), Color(1, 1, 1, a))
		if here:
			pin(c, p + Vector2(0, -20.0 - (0.0 if g.settings.calm else roundf(absf(sin(t * 2.6)) * 4.0))), ink)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	words(c, ink, focus)


# 「現在在這裡」的紅圖釘 (尖端在 p)
static func pin(c: Control, p: Vector2, a: float) -> void:
	p = p.round()
	for part: Array in [[Rect2(-1, -5, 3, 6), INK], [Rect2(-5, -15, 11, 9), INK], [Rect2(-4, -16, 9, 11), INK], [Rect2(0, -5, 1, 5), Color("d9c8a8")], [Rect2(-4, -14, 9, 7), RED], [Rect2(-3, -15, 7, 9), RED], [Rect2(-2, -14, 3, 2), Color("e88a70")]]:
		c.draw_rect(Rect2(p + part[0].position, part[0].size), Color(part[1], a))


func words(c: Control, ink: float, focus: int) -> void:
	var sim: Sim = g.sim
	var left := (PAPER_AT.x + 26.0) * UNIT
	var wide := (PAPER.get_width() - 52.0) * UNIT
	var top := PAPER_AT.y * UNIT
	UI.label(c, Vector2(left, top + 106.0), "第 %d 天・選下一站" % sim.day, UI.TEXT, Color(INK, ink), HORIZONTAL_ALIGNMENT_CENTER, wide)
	for i in sim.fork.size():  # 可以選的站: 底下一張小紙條寫數字鍵和名字
		var s: int = sim.fork[i]
		var name := TranslationServer.translate(name_of(sim.route[s]))
		var tag := "%d %s" % [i + 1, name]
		var w := UI.font().get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x + 14.0
		var p := at(s) + Vector2(0, 66 if sim.route[s].kind == D.ROUTE_BOSS else 46)
		var box := Rect2((p - Vector2(w / 2.0, 4)).round(), Vector2(roundf(w), 24))
		c.draw_rect(box.grow(2), Color(RED if s == focus else INK, ink))
		c.draw_rect(box, Color(Color("fff0cf") if s == focus else Color("f3d9a6"), ink))
		c.draw_string(UI.font(), box.position + Vector2(7, 18), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL, Color(RED if s == focus else INK, ink))
	var y := top + 576.0
	if focus < 0:
		UI.label(c, Vector2(left, y + 18.0), "按數字鍵，或點地圖上的站", UI.SMALL, Color(INK, ink), HORIZONTAL_ALIGNMENT_CENTER, wide)
	else:
		var n: Dictionary = sim.route[focus]
		var lines: Array = ["打倒牠就過關"] if n.kind == D.ROUTE_BOSS else [D.ROUTE_KINDS[n.kind].note]
		if n.map != D.MAP:  # 王國平原的說明是「原本的地圖」, 選路時沒有用
			lines.append(D.MAPS[n.map].note)
		for line: String in lines:
			c.draw_multiline_string(UI.font(), Vector2(left, y), TranslationServer.translate(line), HORIZONTAL_ALIGNMENT_CENTER, wide, UI.SMALL, 2, Color(INK, ink))
			y += 40.0 if UI.font().get_string_size(TranslationServer.translate(line), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x > wide else 22.0
	var maps := TINTS.keys().filter(func(m: String) -> bool: return sim.route.any(func(n: Dictionary) -> bool: return n.map == m))
	var x := left + 4.0
	for m: String in maps:  # 外圈的顏色是哪張地圖
		c.draw_rect(Rect2(x, top + 628.0, 12, 12), Color(INK, ink))
		c.draw_rect(Rect2(x + 2, top + 630.0, 8, 8), Color(TINTS[m], ink))
		UI.label(c, Vector2(x + 18.0, top + 640.0), m, UI.SMALL, Color(INK, ink))
		x += UI.font().get_string_size(TranslationServer.translate(m), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x + 40.0


func name_of(n: Dictionary) -> String:
	return n.kind if n.kind != D.ROUTE_BOSS else "舊王座" if g.sim.boss_kind == D.LAST_BOSS else g.sim.boss_kind
