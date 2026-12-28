extends Control
# 扎營選路的畫面 (D-083 提議中): 左邊是營火、坐著的英雄和趴著的戰車, 右邊攤開一張紙地圖。
# 圖是 Codex 畫的 (assets/camp_scene), 路和站的位置照 view/route_map.gd 由程式畫。什麼時候出現、收起來照 view/camp.gd。
# 放在 HUD 底下 (game.gd), 所以暗下去的黑幕和「紮營休息」的字卡會蓋在上面。座標一格 = 畫面上 2 個單位

const D := preload("res://data.gd")
const UI := preload("res://view/ui.gd")
const Camp := preload("res://view/camp.gd")
const RouteMap := preload("res://view/route_map.gd")
const Sim := preload("res://sim.gd")
const Burn := preload("res://view/burn.gd")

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
const BOSS_HALO := preload(DIR + "boss_halo.png")
const RING := preload(DIR + "ring.png")
const HALO := preload(DIR + "halo.png")
const WIND := preload("res://view/wind.gdshader")
const HEROES := {"獵人": preload(DIR + "hunter.png"), "鬥士": preload(DIR + "warrior.png"), "術士": preload(DIR + "warlock.png"), "工兵": preload(DIR + "engineer.png")}
const HIP := {"獵人": 46, "鬥士": 46, "術士": 40, "工兵": 46}  # 屁股在圖上的第幾格 (從左邊數), 要對到木頭上

const UNIT := 2.0
const SHIFT := -24.0  # 地面的圖往左挪, 營火才在地圖紙左邊那塊的中間
const HEARTH := Vector2(160, 366)  # 火焰的底
const SEAT := [Vector2(66, 346), Vector2(254, 346)]  # 左、右那位的屁股在哪裡、腳底多低
const BEAST_AT := Vector2(-6, 44)
const LAMPS := [Vector2(151, 147), Vector2(215, 137)]  # 燈籠在戰車圖上的位置 (擺到正中間時)
const SWING := [-2, -1, 0, 1, 2, 1, 0, -1]  # 戰車每一格燈籠往右擺幾格 (和 make_camp_scene.py 的 breathe 一樣)
const PAPER_AT := Vector2(306, 20)
const ROLL := 34.0  # 上下兩根捲軸各多高
const UNROLL := 0.55  # 地圖攤開、捲起來各幾秒
const BURN := 1.7  # 選好以後地圖燒幾秒
const LOOP := [0, 1, 0, 1, 0, 1, 0, 3, 2, 2, 2, 3]  # 坐著的動作: 呼吸幾次, 再喝一口、烤火、點火苗、看扳手
const BEAT := 0.62
const KINDS := ["採集地", "森林", "山谷", "獵場", "遺跡"]  # seals.png 由左到右
const TINTS := {"王國平原": Color("6f9a3a"), "黑潮沼澤": Color("7a58b0"), "灰燼荒原": Color("cf5426")}  # 圓章外圈: 哪張地圖
const INK := Color("3a2213")
const FADED := Color("8a6843")
const SHEET := Color("f3cc97")  # 紙的顏色
const RED := Color("a3241c")

var g
var opened := 0.0  # 地圖什麼時候開始攤開
var plan := {}
var ways := {}  # plan 的每條路切成一點一點
var boxes := []  # 名字紙條的位置 (view/menu.gd 的 show_route() 算一次)
var drawn_for := []  # plan 是照哪一張路線圖排的
var burning: ColorRect  # 正在燒的地圖 (view/burn.gd)
var burnt := false
var light := Control.new()
var over := Control.new()
var ink := Control.new()  # 地圖上的路和字: 跟著紙一起被下面那根捲軸蓋住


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
	var dusk := Control.new()
	dusk.draw.connect(func() -> void: cold(dusk))
	var mul := CanvasItemMaterial.new()
	mul.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	dusk.material = mul
	add_layer(dusk)
	light.draw.connect(func() -> void: glow(light))
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	light.material = add
	add_layer(light)
	over.draw.connect(func() -> void: front(over))
	add_layer(over)
	ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ink.clip_contents = true
	ink.draw.connect(func() -> void: chart(ink))
	add_child(ink)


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
		burnt = false
		if not g.sim.route.is_empty():
			layout()  # 趁畫面還是黑的先排好
	visible = on
	if not on:
		if is_instance_valid(burning):  # 按鍵跳過了: 沒燒完的不要留在下一站的畫面上
			burning.queue_free()
		burning = null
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
	return Camp.clock() - Camp.since - Camp.LINGER if Camp.stage == "out" else -1.0


# 選了第 i 條路: 地圖從那一站燒開。燒不了 (減少閃光、跑測試) 就照舊捲起來
func burn_map(i: int) -> void:
	burning = Burn.over(g, at(g.sim.fork[i]), BURN, Rect2(PAPER_AT * UNIT, PAPER.get_size() * UNIT), PAPER, self)
	burnt = burning != null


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
	if Camp.stage == "out":
		t = 0.0 if burnt else minf(t, clampf(1.0 - (Camp.clock() - Camp.since) / UNROLL, 0.0, 1.0))
	return 1.0 - pow(1.0 - t, 3.0)


func sky(c: Control) -> void:
	var t := Camp.clock()
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * UNIT)
	var w := SKY.get_width()
	var x := -floorf(fmod(t * 3.0, w))
	c.draw_texture(SKY, Vector2(x, 0))
	c.draw_texture(SKY, Vector2(x + w, 0))
	c.draw_texture(GROUND, Vector2(SHIFT, 0))


# 火熄了: 地面、木頭、人都暗下來偏藍 (地面的圖本身畫了火光的顏色)
func cold(c: Control) -> void:
	if out() >= 0.0:
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color.WHITE.lerp(Color(0.4, 0.48, 0.72), clampf(out() / 0.35, 0.0, 1.0)))


func breath() -> int:
	return int(Camp.clock() / 0.42) % SWING.size()


func people(c: Control) -> void:
	var t := Camp.clock()
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * UNIT)
	cell(c, BEAST, 8, breath(), BEAST_AT)
	for who in mini(g.sim.party(), 2):
		if (g.sim.down if who == 0 else g.sim.mates[who - 1].down) > 0.0:
			continue
		var kind: String = g.sim.hero_kind if who == 0 else g.sim.mates[who - 1].hero_kind
		var tex: Texture2D = HEROES.get(kind, HEROES["獵人"])
		var f: int = LOOP[int(t / BEAT + who * 5.5) % LOOP.size()]
		var at: Vector2 = SEAT[who]
		at.x -= HIP.get(kind, 46) if who == 0 else tex.get_width() / 4 - HIP.get(kind, 46)
		cell(c, tex, 4, f, at - Vector2(0, tex.get_height()), who == 1)
	var size := Vector2(FIRE.get_width() / 8.0, FIRE.get_height())
	var sunk := roundf(clampf(out() / 0.3, 0.0, 1.0) * size.y)  # 熄火: 火苗往下縮進石圈裡
	c.draw_texture_rect_region(FIRE, Rect2(HEARTH + Vector2(-floorf(size.x / 2.0), sunk - size.y), size - Vector2(0, sunk)), Rect2(int(t * 10.0) % 8 * size.x, 0, size.x, size.y - sunk))
	if out() < 0.0:
		embers(c, t)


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


# 煙: 平常淡淡幾縷; 火熄了冒一大團。幾團圓的先合成一個形狀再畫, 重疊的地方才不會看到一圈一圈的邊
func smoke(c: Control, t: float) -> void:
	var dead := out()
	var rows := {}  # 高度 -> 這一排有煙的格子
	for i in 20 if dead >= 0.0 else 8:
		var age := (dead - i * 0.05) / 1.3 if dead >= 0.0 else fmod(t / 4.2 + i / 8.0, 1.0)
		if age <= 0.0 or age >= 1.0:
			continue
		var at := (HEARTH + Vector2(sin(i * 2.4 + age * 5.0) * (3.0 + age * 12.0), (-10.0 if dead >= 0.0 else -92.0) - age * 80.0)).round()
		var half := 3 + int(age * 6.0)
		for row in range(-half, half + 1):
			var w := int(sqrt((half + 0.5) * (half + 0.5) - row * row))
			var line: Dictionary = rows.get_or_add(int(at.y) + row, {})
			for x in range(int(at.x) - w, int(at.x) + w + 1):
				line[x] = true
	for y: int in rows:
		var high := (HEARTH.y - y - (10.0 if dead >= 0.0 else 92.0)) / 86.0  # 越高越淡
		var a := (0.5 if dead >= 0.0 else 0.18) * clampf(1.0 - high, 0.0, 1.0)
		for x: int in rows[y]:
			c.draw_rect(Rect2(x, y, 1, 1), Color(0.66, 0.63, 0.68, a))


func glow(c: Control) -> void:
	var t := Camp.clock()
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * UNIT)
	var w := warm()
	if w > 0.0:
		for part: Array in [[Vector2(400, 300), 0.26], [Vector2(190, 140), 0.2]]:
			c.draw_texture_rect(GLOW, Rect2(HEARTH + Vector2(0, -24) - part[0] / 2.0, part[0]), false, Color(1.0, 0.48, 0.16, part[1] * w))
	for i in LAMPS.size():
		var a := 0.3 if g.settings.calm else 0.28 + 0.05 * sin(t * 3.1 + i * 2.0)
		c.draw_texture_rect(GLOW, Rect2(BEAST_AT + LAMPS[i] + Vector2(SWING[breath()], 0) - Vector2(30, 27), Vector2(60, 54)), false, Color(1.0, 0.62, 0.22, a))


# ---- 地圖 ----

func front(c: Control) -> void:
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * UNIT)
	smoke(c, Camp.clock())  # 在熄火變暗的那層上面, 才看得到
	for i in 7:  # 螢火蟲: 草地上慢慢飄, 亮一下暗一下
		var t := Camp.clock() * 0.35 + i * 7.3
		var at := Vector2(20.0 + i * 41.0 + sin(t * 1.3) * 16.0, 268.0 + sin(t * 1.9 + i) * 26.0)
		var a := 0.6 if g.settings.calm else maxf(0.0, sin(t * 3.1 + i * 2.0))
		c.draw_rect(Rect2(at.round(), Vector2.ONE), Color(0.86, 1.0, 0.5, a))
	var open := spread()
	ink.visible = open > 0.0
	if open <= 0.0:
		return
	var size := PAPER.get_size()
	var y := roundf(lerpf(ROLL, size.y - ROLL, open))  # 下面那根捲軸現在在哪裡
	ink.position = PAPER_AT * UNIT
	ink.size = Vector2(size.x, y) * UNIT
	c.draw_rect(Rect2(PAPER_AT + Vector2(10, 6), Vector2(size.x - 14.0, y + ROLL - 4.0)), Color(0, 0, 0, 0.35))
	c.draw_texture_rect_region(PAPER, Rect2(PAPER_AT, Vector2(size.x, y)), Rect2(0, 0, size.x, y))
	c.draw_texture_rect_region(PAPER, Rect2(PAPER_AT + Vector2(0, y), Vector2(size.x, ROLL)), Rect2(0, size.y - ROLL, size.x, ROLL))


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


func chart(c: Control) -> void:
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
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * UNIT)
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
				c.draw_rect(Rect2((line[j] - Vector2.ONE * wide / 2.0).round(), Vector2.ONE * wide), color)
	for i in r.size():
		var n: Dictionary = r[i]
		var p: Vector2 = plan.at[i]
		var here: bool = i == sim.node
		var open: bool = sim.fork.has(i)
		var a := 1.0 if here or open or ahead.has(i) or sim.trail.has(i) else 0.4
		if open and i != focus and not g.settings.calm:  # 可以選的站輕輕上下跳, 一眼看得到
			p.y -= roundf(maxf(0.0, sin(t * 4.0 - sim.fork.find(i) * 1.1)) * 2.0)
		if n.kind == D.ROUTE_BOSS:
			if i == focus:
				c.draw_texture(BOSS_HALO, (p - BOSS_HALO.get_size() / 2.0).round())
			c.draw_texture(BOSS, (p - BOSS.get_size() / 2.0).round(), Color(1, 1, 1, a))
			continue
		if i == focus:
			c.draw_texture(HALO, (p - Vector2(27, 27)).round())
		var tint: Color = TINTS.get(n.map, FADED)
		if a < 1.0:  # 走不到的: 底下先墊紙色, 不要透出山和樹
			c.draw_circle(p, 20.0, SHEET)
		c.draw_texture(RING, (p - Vector2(22, 22)).round(), Color(tint if open or here else tint.lerp(Color("d8b98a"), 0.45), a))
		c.draw_texture_rect_region(SEALS, Rect2((p - Vector2(18, 18)).round(), Vector2(36, 36)), Rect2(KINDS.find(n.kind) * 36.0, 0, 36, 36), Color(1, 1, 1, a))
	words(c, focus)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * UNIT)
	pin(c, plan.at[sim.node] + Vector2(0, -17.0 - (0.0 if g.settings.calm else roundf(absf(sin(t * 2.6)) * 4.0))))


# 「現在在這裡」的紅圖釘 (尖端在 p)
static func pin(c: Control, p: Vector2) -> void:
	p = p.round()
	for part: Array in [[Rect2(-1, -5, 3, 6), INK], [Rect2(-5, -15, 11, 9), INK], [Rect2(-4, -16, 9, 11), INK], [Rect2(0, -5, 1, 5), Color("d9c8a8")], [Rect2(-4, -14, 9, 7), RED], [Rect2(-3, -15, 7, 9), RED], [Rect2(-2, -14, 3, 2), Color("e88a70")]]:
		c.draw_rect(Rect2(p + part[0].position, part[0].size), part[1])


# 可以選的站 (sim.fork 的第幾個) 的名字紙條放哪裡 (畫面座標): 每張試下、上、右、左, 所有組合裡挑最不擋到圖釘、別的站、別的紙條和路的
func tags() -> Array:
	layout()
	var sim: Sim = g.sim
	var spots := []  # 每張紙條: [[位置, 多擋], ...]
	for i in sim.fork.size():
		var s: int = sim.fork[i]
		var w := roundf(wide(tag(i)) + 14.0)
		var reach := 62.0 if sim.route[s].kind == D.ROUTE_BOSS else 46.0
		spots.append([])
		for off: Vector2 in [Vector2(-w / 2.0, reach), Vector2(-w / 2.0, -reach - 24.0), Vector2(reach + 2.0, -12), Vector2(-reach - 2.0 - w, -12)]:
			var box := Rect2((at(s) + off).round(), Vector2(w, 24))
			spots[i].append([box, blocks(box.grow(4.0), s)])
	var best := []
	var least := INF
	for pick in int(pow(4, spots.size())):
		var boxes := []
		var bad := 0.0
		for i in spots.size():
			var spot: Array = spots[i][(pick >> (i * 2)) & 3]
			bad += spot[1]
			for other: Rect2 in boxes:
				bad += 4.0 * spot[0].grow(4.0).intersection(other).get_area()
			boxes.append(spot[0])
		if bad < least:
			least = bad
			best = boxes
	return best


# s 這一站的紙條放在 room 會擋到多少東西
func blocks(room: Rect2, s: int) -> float:
	var sim: Sim = g.sim
	var bad := 0.0 if Rect2(PAPER_AT * UNIT, PAPER.get_size() * UNIT).grow_individual(-30, -108, -30, -76).encloses(room) else 500.0
	bad += room.intersection(Rect2(at(sim.node) + Vector2(-16, -76), Vector2(32, 44))).get_area()
	for k in sim.route.size():
		if k != s:
			bad += 2.0 * room.intersection(Rect2(at(k) - Vector2(42, 42), Vector2(84, 84))).get_area()
	for k: Array in ways:
		if k[0] == sim.node or k[1] == s:
			for q: Vector2 in ways[k]:
				bad += 6.0 if room.has_point((PAPER_AT + q) * UNIT) else 0.0
	return bad


func tag(i: int) -> String:
	return "%d %s" % [i + 1, TranslationServer.translate(name_of(g.sim.route[g.sim.fork[i]]))]


static func wide(s: String) -> float:
	return UI.font().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x


func words(c: Control, focus: int) -> void:
	var sim: Sim = g.sim
	c.draw_set_transform(-PAPER_AT * UNIT, 0.0, Vector2.ONE)
	var left := (PAPER_AT.x + 26.0) * UNIT
	var span := (PAPER.get_width() - 52.0) * UNIT
	var top := PAPER_AT.y * UNIT
	UI.label(c, Vector2(left, top + 106.0), "第 %d 天・選下一站" % sim.day, UI.TEXT, INK, HORIZONTAL_ALIGNMENT_CENTER, span)
	for i in boxes.size() if boxes.size() == sim.fork.size() else 0:
		var on: bool = sim.fork[i] == focus
		c.draw_rect(boxes[i].grow(2), RED if on else INK)
		c.draw_rect(boxes[i], Color("fff0cf") if on else Color("f3d9a6"))
		c.draw_string(UI.font(), boxes[i].position + Vector2(7, 18), tag(i), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL, RED if on else INK)
	if focus < 0:
		UI.label(c, Vector2(left, top + 602.0), "按數字鍵，或點地圖上的站", UI.SMALL, INK, HORIZONTAL_ALIGNMENT_CENTER, span)
	else:
		var n: Dictionary = sim.route[focus]
		var lines: Array = ["打倒牠就過關"] if n.kind == D.ROUTE_BOSS else [D.ROUTE_KINDS[n.kind].note]
		if n.map != D.MAP:  # 王國平原的說明是「原本的地圖」, 選路時沒有用
			lines.append(D.MAPS[n.map].note)
		var y := top + 612.0  # 從最下面一行往上排
		for k in range(lines.size() - 1, -1, -1):
			var line := TranslationServer.translate(lines[k])
			y -= 20.0 if wide(line) > span else 0.0
			c.draw_multiline_string(UI.font(), Vector2(left, y), line, HORIZONTAL_ALIGNMENT_CENTER, span, UI.SMALL, 2, INK)
			y -= 20.0
	var x := left + 4.0
	for m: String in TINTS:  # 外圈的顏色是哪張地圖
		if not sim.route.any(func(n: Dictionary) -> bool: return n.map == m):
			continue
		c.draw_rect(Rect2(x, top + 628.0, 12, 12), INK)
		c.draw_rect(Rect2(x + 2, top + 630.0, 8, 8), TINTS[m])
		UI.label(c, Vector2(x + 18.0, top + 640.0), m, UI.SMALL, INK)
		x += wide(TranslationServer.translate(m)) + 40.0


func name_of(n: Dictionary) -> String:
	return n.kind if n.kind != D.ROUTE_BOSS else "舊王座" if g.sim.boss_kind == D.LAST_BOSS else g.sim.boss_kind
