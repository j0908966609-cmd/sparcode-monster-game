extends Node2D
# 畫面、輸入、聲音。邏輯都在 sim.gd。
# 原型階段全部用色塊畫, 素材包到位後再換成圖。

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Sfx := preload("res://sfx.gd")

var sim := Sim.new()
var started := false
var camera := Camera2D.new()
var hud := Label.new()
var hint := Label.new()
var menu := Label.new()
var menu_box := PanelContainer.new()
var shade := ColorRect.new()

# 畫面效果 (有自己的存活時間)
var fx_shots: Array = []  # [起點, 終點, 剩餘秒數]
var fx_hits: Array = []  # [位置, 文字, 剩餘秒數]
var fx_pops: Array = []  # [位置, 剩餘秒數]
var fx_bursts: Array = []  # [位置, 半徑, 剩餘秒數]

var sounds := {}
var speakers: Array[AudioStreamPlayer] = []
var last_played := {}
var was_night := false
var face_left := false


func _ready() -> void:
	add_child(camera)
	var back := CanvasLayer.new()
	back.layer = 1
	add_child(back)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.color = Color(0.05, 0.03, 0.15, 0.0)
	back.add_child(shade)
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	frame(layer, PanelContainer.new(), hud, 15, Control.PRESET_TOP_LEFT)
	frame(layer, PanelContainer.new(), hint, 15, Control.PRESET_BOTTOM_LEFT)
	frame(layer, menu_box, menu, 20, Control.PRESET_CENTER)
	sounds = Sfx.all()
	for i in 12:
		var speaker := AudioStreamPlayer.new()
		speaker.volume_db = -10.0
		add_child(speaker)
		speakers.append(speaker)
	sim.reset()


func frame(layer: CanvasLayer, panel: PanelContainer, label: Label, size: int, where: int) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.08, 0.06, 0.11, 0.85)
	box.border_color = Color("e0a84e")
	box.set_border_width_all(2)
	box.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", box)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color("f4ecd8"))
	panel.add_child(label)
	if where == Control.PRESET_CENTER:
		var middle := CenterContainer.new()
		middle.set_anchors_preset(Control.PRESET_FULL_RECT)
		middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		middle.add_child(panel)
		layer.add_child(middle)
		return
	layer.add_child(panel)
	panel.set_anchors_and_offsets_preset(where, Control.PRESET_MODE_MINSIZE, 10)
	if where == Control.PRESET_BOTTOM_LEFT:
		panel.grow_vertical = Control.GROW_DIRECTION_BEGIN


func _process(delta: float) -> void:
	var move := Vector2(
		float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	if move.x != 0.0:
		face_left = move.x < 0.0
	if started:
		sim.step(delta, move.normalized())
	take_events()
	age_fx(delta)
	if sim.night != was_night:
		play("dusk" if sim.night else "dawn", 0.0)
		was_night = sim.night
	camera.position = sim.hero.lerp(sim.beast, 0.25).round()
	camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)).round() * sim.quake
	var dark := 0.0
	if sim.night:
		dark = 0.55
	elif sim.clock < 8.0:
		dark = 0.55 * (1.0 - sim.clock / 8.0)  # 黃昏
	shade.color.a = dark
	update_hud()
	queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	var code := key.physical_keycode
	if not started:
		if code == KEY_ENTER or code == KEY_SPACE:
			started = true
		return
	if sim.state != "play":
		if code == KEY_R:
			sim.reset()
			clear_fx()
		return
	var number := code - KEY_1
	if not sim.picks.is_empty():
		sim.pick(number)
		return
	if code == KEY_1:
		sim.build("箭塔")
	elif code == KEY_2:
		sim.build("砲塔")


# ---- 效果與聲音 ----

func take_events() -> void:
	for s in sim.shots:
		fx_shots.append([s[0], s[1], 0.08])
	for h in sim.hits:
		if fx_hits.size() < 80:
			fx_hits.append([h[0] + Vector2(randf_range(-12, 12), -20), str(roundi(h[1])), 0.5])
	for p in sim.pops:
		fx_pops.append([p, 0.35])
	for b in sim.bursts:
		fx_bursts.append([b[0], b[1], 0.25])
	for id in sim.sounds:
		play(id)
	sim.clear_events()


func age_fx(delta: float) -> void:
	for list in [fx_shots, fx_hits, fx_pops, fx_bursts]:
		for item in list:
			item[item.size() - 1] -= delta
	fx_shots = fx_shots.filter(func(x: Array) -> bool: return x[2] > 0.0)
	fx_hits = fx_hits.filter(func(x: Array) -> bool: return x[2] > 0.0)
	fx_pops = fx_pops.filter(func(x: Array) -> bool: return x[1] > 0.0)
	fx_bursts = fx_bursts.filter(func(x: Array) -> bool: return x[2] > 0.0)


func clear_fx() -> void:
	fx_shots = []
	fx_hits = []
	fx_pops = []
	fx_bursts = []


# 同一種聲音太密就跳過, 避免一群怪同時被打時爆音
func play(id: String, gap := 0.05) -> void:
	if not sounds.has(id):
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - last_played.get(id, -1.0) < gap:
		return
	last_played[id] = now
	for speaker in speakers:
		if not speaker.playing:
			speaker.stream = sounds[id]
			speaker.pitch_scale = randf_range(0.92, 1.08)
			speaker.play()
			return


# ---- 文字 ----

func update_hud() -> void:
	var phase := "夜晚 %d/%d" % [sim.day, D.NIGHTS_TO_WIN] if sim.night else "白天 %d" % sim.day
	var text := "%s  剩 %d 秒\n巨獸 %d/%d   背上養分 %d\n英雄 %d/%d   身上養分 %d\n等級 %d（%d/%d）" % [
		phase, ceili(sim.clock), ceili(maxf(sim.beast_hp, 0.0)), D.BEAST_HP, sim.stored,
		ceili(maxf(sim.hero_hp, 0.0)), D.HERO_HP, sim.carried, sim.level, sim.xp, sim.need()]
	var gear := PackedStringArray()
	for w in sim.weapons:
		gear.append("%s Lv%d" % [w, sim.weapons[w]])
	text += "\n" + "  ".join(gear)
	hud.text = text

	var tips := ""
	var slot := sim.slot_near_hero()
	if slot >= 0:
		var t: Sim.Tower = sim.tower_at(slot)
		if t == null:
			tips = "塔位：1 箭塔（%d）  2 砲塔（%d）" % [D.TOWERS["箭塔"].cost, D.TOWERS["砲塔"].cost]
		elif t.lv < D.TOWER_MAX_LV:
			tips = "%s Lv%d：按 1 或 2 升級（%d）" % [t.kind, t.lv, sim.upgrade_cost(t)]
		else:
			tips = "%s 已經滿級" % t.kind
	elif sim.down > 0.0:
		tips = "倒下了，%d 秒後在巨獸旁復活" % ceili(sim.down)
	elif sim.night:
		tips = "黑潮來了！守住巨獸。走到巨獸背上的塔位可以蓋塔"
	elif sim.clock < 10.0:
		tips = "快天黑了，回巨獸身邊！"
	else:
		tips = "WASD 移動，武器自動攻擊。靠近發光的晶簇會敲碎它，養分帶回巨獸身邊會自動存進去"
	hint.text = tips

	var popup := ""
	if not started:
		popup = "巨獸背上（原型）\n\n白天跟著巨獸出去打怪、敲晶簇收集養分\n回到巨獸身邊存養分，走到背上的塔位蓋塔\n晚上黑潮來襲，撐過 %d 個夜晚就贏\n\n按 Enter 開始" % D.NIGHTS_TO_WIN
	elif not sim.picks.is_empty():
		popup = "升級！按數字選一個"
		for i in sim.picks.size():
			var p: String = sim.picks[i]
			var note: String = D.PASSIVES[p] if D.PASSIVES.has(p) else "%s（Lv%d）" % [D.WEAPONS[p], sim.weapons.get(p, 0) + 1]
			popup += "\n%d  %s：%s" % [i + 1, p, note]
	elif sim.state == "won":
		popup = "撐過 %d 個夜晚，過關！\n\n按 R 再玩一局" % D.NIGHTS_TO_WIN
	elif sim.state == "lost":
		popup = "巨獸倒下了，撐到第 %d 天\n\n按 R 再玩一局" % sim.day
	menu.text = popup
	menu_box.visible = popup != ""


# ---- 繪圖 (全部是暫代的色塊) ----

func _draw() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	draw_ground()
	for c in sim.crystals:
		var p: Vector2 = c.pos
		if p.distance_to(camera.position) > 1100:
			continue
		var glow := 0.75 + 0.25 * sin(now * 3.0 + p.x)
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, -26), p + Vector2(16, 0), p + Vector2(0, 14), p + Vector2(-16, 0)]), Color(0.35, 0.95, 0.55) * glow)
		if c.hp < D.CRYSTAL_HP:
			bar(p + Vector2(0, 22), 36, c.hp / D.CRYSTAL_HP, Color("f4ecd8"))
	draw_beast(now)
	for o in sim.orbs:
		draw_circle(o, 6, Color("8cff7a"))
	for g in sim.gems:
		draw_rect(Rect2(g - Vector2(5, 5), Vector2(10, 10)), Color("6ee7ff"))
	for e in sim.enemies:
		draw_enemy(e)
	for b in sim.bolts:
		draw_circle(b.pos, 7, Color("b6ff3a"))
	draw_hero(now)
	draw_fx()


func draw_ground() -> void:
	var view := Rect2(camera.position - Vector2(1000, 700), Vector2(2000, 1400))
	draw_rect(view, Color("4f6b3a"))
	var step := 120.0
	var start := (view.position / step).floor() * step
	var y := start.y
	while y < view.end.y:
		var x := start.x
		while x < view.end.x:
			var wobble := Vector2(sin(x * 0.013 + y) * 30, cos(y * 0.017 + x) * 30)
			draw_rect(Rect2(Vector2(x, y) + wobble, Vector2(10, 4)), Color("5d7c44"))
			x += step
		y += step
	# 巨獸走過的路
	draw_rect(Rect2(Vector2(view.position.x, sim.beast.y + 40), Vector2(view.size.x, 70)), Color(0.42, 0.35, 0.25, 0.35))


func draw_beast(now: float) -> void:
	var b := sim.beast
	var walking := not sim.night and sim.state == "play"
	var stride := sin(now * 3.0) * 8.0 if walking else 0.0
	draw_set_transform(b + Vector2(0, 70), 0, Vector2(1, 0.3))
	draw_circle(Vector2.ZERO, 170, Color(0, 0, 0, 0.25))
	draw_set_transform(Vector2.ZERO)
	var leg := Color("6b4a2f")
	for i in 4:
		var x := -110.0 + i * 70.0
		var lift := stride * (1.0 if i % 2 == 0 else -1.0)
		draw_rect(Rect2(b + Vector2(x - 14 + lift, 30 - maxf(0.0, lift)), Vector2(28, 50)), leg)
	draw_set_transform(b, 0, Vector2(1, 0.62))
	draw_circle(Vector2.ZERO, 150, Color("8a6a45"))
	draw_circle(Vector2(0, -10), 128, Color("a2825a"))
	draw_set_transform(Vector2.ZERO)
	var head := b + Vector2(175, -10 + sin(now * 1.5) * 4.0)
	draw_circle(head, 42, Color("8a6a45"))
	draw_circle(head + Vector2(18, -10), 7, Color("ffd45e"))
	draw_rect(Rect2(b + Vector2(-210, -8), Vector2(60, 18)), Color("8a6a45"))
	for i in D.SLOTS.size():
		var at := sim.slot_pos(i)
		var t: Sim.Tower = sim.tower_at(i)
		if t == null:
			var near := sim.slot_near_hero() == i
			draw_arc(at, 18, 0, TAU, 20, Color(1, 0.95, 0.7, 0.9 if near else 0.45), 3 if near else 2)
		else:
			var color := Color("d9d2c3") if t.kind == "箭塔" else Color("5c5f6b")
			draw_rect(Rect2(at - Vector2(16, 30), Vector2(32, 40)), color)
			for l in t.lv:
				draw_rect(Rect2(at + Vector2(-14 + l * 10, -40), Vector2(7, 7)), Color("ffd45e"))
	bar(b + Vector2(0, -120), 160, sim.beast_hp / D.BEAST_HP, Color("ffb347"))


func draw_enemy(e: Sim.Enemy) -> void:
	var info: Dictionary = D.ENEMIES[e.kind]
	var size: float = info.size
	var color: Color = {"爬行者": Color("6a3c8e"), "重甲": Color("3b2350"), "衝鋒者": Color("b0405a"), "吐酸者": Color("4f8a3a")}[e.kind]
	if e.flash > 0.0:
		color = Color.WHITE
	draw_set_transform(e.pos + Vector2(0, size), 0, Vector2(1, 0.35))
	draw_circle(Vector2.ZERO, size, Color(0, 0, 0, 0.25))
	draw_set_transform(Vector2.ZERO)
	if e.kind == "重甲":
		draw_rect(Rect2(e.pos - Vector2(size, size), Vector2(size, size) * 2), color)
	else:
		draw_circle(e.pos, size, color)
	draw_circle(e.pos + Vector2(-size * 0.35, -size * 0.2), maxf(2.0, size * 0.18), Color("8ff0ff"))
	draw_circle(e.pos + Vector2(size * 0.35, -size * 0.2), maxf(2.0, size * 0.18), Color("8ff0ff"))
	if e.hp < e.max_hp and e.kind == "重甲":
		bar(e.pos + Vector2(0, -size - 10), size * 2, e.hp / e.max_hp, Color("ff6a6a"))


func draw_hero(now: float) -> void:
	if sim.down > 0.0:
		return
	var p := sim.hero
	draw_set_transform(p + Vector2(0, 16), 0, Vector2(1, 0.35))
	draw_circle(Vector2.ZERO, 16, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO)
	var color := Color("4aa3ff") if sim.hero_hit <= 0.15 else Color("ff5a5a")
	draw_circle(p, 15, color)
	draw_circle(p + Vector2(-6 if face_left else 6, -4), 4, Color.WHITE)
	bar(p + Vector2(0, -30), 40, sim.hero_hp / D.HERO_HP, Color("7dff6a"))
	if sim.weapons.has("旋斧"):
		var n: int = sim.weapons["旋斧"]
		for i in n:
			var at := p + Vector2.from_angle(now * 6.0 + TAU * i / n) * sim.axe_reach()
			draw_rect(Rect2(at - Vector2(8, 8), Vector2(16, 16)), Color("c9ced8"))


func draw_fx() -> void:
	for s in fx_shots:
		draw_line(s[0], s[1], Color("ffd45e"), 3)
	for b in fx_bursts:
		var grow: float = 1.0 - b[2] / 0.25
		draw_arc(b[0], b[1] * (0.4 + 0.6 * grow), 0, TAU, 40, Color(1.0, 0.6, 0.2, 1.0 - grow), 6)
	for p in fx_pops:
		var spread: float = (0.35 - p[1]) / 0.35
		for i in 8:
			var at: Vector2 = p[0] + Vector2.from_angle(i * TAU / 8 + p[0].x) * (8 + spread * 46) + Vector2(0, spread * spread * 30)
			var size: float = 10.0 * (1.0 - spread) + 2.0
			draw_rect(Rect2(at - Vector2.ONE * size / 2, Vector2.ONE * size), Color("6a3c8e") if i % 2 == 0 else Color("8ff0ff"))
	var font := ThemeDB.fallback_font
	for h in fx_hits:
		var alpha: float = clampf(h[2] / 0.5 * 2.0, 0.0, 1.0)
		var at: Vector2 = h[0] + Vector2(-8, -(0.5 - h[2]) * 60)
		draw_string_outline(font, at, h[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Color(0.07, 0.05, 0.1, alpha))
		draw_string(font, at, h[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, alpha))


func bar(at: Vector2, width: float, ratio: float, color: Color) -> void:
	var corner := at - Vector2(width / 2, 0)
	draw_rect(Rect2(corner - Vector2(2, 2), Vector2(width + 4, 10)), Color("14101c"))
	draw_rect(Rect2(corner, Vector2(width * clampf(ratio, 0.0, 1.0), 6)), color)
