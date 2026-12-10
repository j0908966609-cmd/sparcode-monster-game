extends CanvasLayer
# 王城 (D-025 提議中, 範本)：局外養成的畫面。國王在橫向的王城裡左右走動 (比畫面寬, 鏡頭跟著走)
# 走到建築前按 W／↑／E／Enter／手把 A：
#   城門、酒館、鐵匠鋪、收容所 → 進各自的選單 (和以前一樣)
#   伐木場、採石場、城牆 → 用出征帶回的木頭、石頭蓋或升級 (價格、效果在 data.gd 的 TOWN_BUILDS)
# 遊戲一打開就在這裡。

const D := preload("res://data.gd")
const Meta := preload("res://logic/meta.gd")

# 名稱, 位置 x, 牆色, 選單頁
const MENUS := [
	["城門", 250.0, Color("6b5a48"), "gate"],
	["酒館", 600.0, Color("8a5a3a"), "shop"],
	["鐵匠鋪", 950.0, Color("5a5f6b"), "smith"],
	["收容所", 1250.0, Color("5e6b4a"), "shelter"],
]
const SIZE := Vector2(190, 150)
const SPEED := 460.0  # 國王走路速度
const REACH := 110.0  # 離建築多近可以互動
const USE_KEYS := [KEY_W, KEY_UP, KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]

var g: Node  # game.gd
var scene := Control.new()
var info := Label.new()
var king := 250.0  # 國王站在王城的哪裡 (x)
var king_left := false
var view_x := 0.0  # 畫面左邊對到王城的哪裡
var deny_until := 0  # 錢不夠時提示變紅到這個時間 (毫秒)


func _init(game: Node) -> void:
	g = game
	layer = 3
	visible = false


func _ready() -> void:
	scene.set_anchors_preset(Control.PRESET_FULL_RECT)
	scene.draw.connect(paint)
	add_child(scene)

	var title := Label.new()
	title.text = "王城"  # D-020 提議中: 失落的王國
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color("e0a84e"))
	title.position = Vector2(24, 16)
	scene.add_child(title)
	var lore := Label.new()
	lore.text = "失落的王國：黑潮吞沒了大地，國民流落四方。國王派英雄跟著巨獸出征，帶回國民和木頭、石頭，重建王城。"
	lore.add_theme_font_size_override("font_size", 16)
	lore.add_theme_color_override("font_color", Color("b8b0c8"))
	lore.position = Vector2(120, 30)
	scene.add_child(lore)
	info.add_theme_font_size_override("font_size", 20)
	info.add_theme_color_override("font_color", Color("f4ecd8"))
	info.position = Vector2(26, 66)
	scene.add_child(info)
	var tip := Label.new()
	tip.text = "A D／← → 走動　W／↑／E 進去或蓋建築　Esc 選單（說明、設定、離開）　手把：搖桿走動、A 互動、Start 選單"
	tip.add_theme_font_size_override("font_size", 16)
	tip.add_theme_color_override("font_color", Color("f4ecd8"))
	tip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 20)
	tip.grow_vertical = Control.GROW_DIRECTION_BEGIN
	scene.add_child(tip)


func open() -> void:
	visible = true
	refresh()


func refresh() -> void:
	var p: Dictionary = g.progress
	info.visible = true
	info.text = "獸骨 %d　木頭 %d　石頭 %d" % [p.bones, p.get("wood", 0), p.get("stone", 0)] + ("　威脅等級 %d" % p.threat if p.threat > 0 else "") + "\n人數：%d 人（按 F2 切換 1～4 人；1P 用 WASD，2P 用方向鍵，手把先給 3P、4P）\n%s" % [g.players, g.pad_text()]
	if not p.rescued.is_empty():  # D-018 提議中: 救回的人
		info.text += "\n收容所住著：" + "、".join(PackedStringArray(p.rescued))
	if p.citizens > 0:  # D-020 提議中
		var jobs := PackedStringArray()
		for job in D.JOBS:
			jobs.append("%s %d" % [job, p.jobs.get(job, 0)])
		info.text += "\n國民 %d 位（%s）" % [p.citizens, "、".join(jobs)]
	scene.queue_redraw()


func _process(delta: float) -> void:
	if not visible or g.main_menu.visible:
		return
	var dir := float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	for pad in Input.get_connected_joypads():
		dir += g.pad_move(pad).x
	dir = clampf(dir, -1.0, 1.0)
	if dir != 0.0:
		king_left = dir < 0.0
	king = clampf(king + dir * SPEED * delta, 60.0, D.TOWN_W - 60.0)
	view_x = clampf(king - scene.size.x / 2.0, 0.0, maxf(0.0, D.TOWN_W - scene.size.x))
	scene.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or g.main_menu.visible or not event.is_pressed() or event.is_echo():
		return
	var key := event as InputEventKey
	var pad := event as InputEventJoypadButton
	if key != null and key.physical_keycode in USE_KEYS or pad != null and pad.button_index == JOY_BUTTON_A:
		use()
		get_viewport().set_input_as_handled()


# 國王旁邊的建築名稱 (最近的一棟); 沒有就是空字串
func near() -> String:
	var best := ""
	var best_d := REACH
	for b in MENUS:
		if absf(b[1] - king) < best_d:
			best = b[0]
			best_d = absf(b[1] - king)
	for id in D.TOWN_BUILDS:
		if absf(D.TOWN_BUILDS[id].x - king) < best_d:
			best = id
			best_d = absf(D.TOWN_BUILDS[id].x - king)
	return best


func use() -> void:
	var id := near()
	if id == "":
		return
	if D.TOWN_BUILDS.has(id):
		if Meta.build(g.progress, id):
			g.save_progress()
			g.play("build", 0.0)
		else:
			g.play("deny", 0.0)
			deny_until = Time.get_ticks_msec() + 600
		refresh()
		return
	if shut(id):
		g.play("deny", 0.0)
		deny_until = Time.get_ticks_msec() + 600
		return
	info.visible = false  # 選單視窗會蓋到左上的資訊, 回王城時 refresh() 再打開
	g.main_menu.visible = true
	for b in MENUS:
		if b[0] == id:
			g.main_menu.show_page(b[3])


# 這棟建築還沒開放嗎。收容所 (D-018 提議中) 救回第一個人之後開放
func shut(id: String) -> bool:
	return id == "收容所" and g.progress.rescued.is_empty()


# 國王站在旁邊時, 建築上方的提示
func prompt(id: String) -> String:
	if not D.TOWN_BUILDS.has(id):
		return "尚未開放：在野外救回第一個人之後開放" if shut(id) else "W 進入%s" % id
	var lv: int = g.progress.get("build", {}).get(id, 0)
	var cost := Meta.build_cost(g.progress, id)
	var note: String = D.TOWN_BUILDS[id].note
	if cost.is_empty():
		return "%s Lv%d（已滿級）：%s" % [id, lv, note]
	return "W %s%s：木頭 %d、石頭 %d\n%s" % ["蓋" if lv == 0 else "升級", id if lv == 0 else "%s 到 Lv%d" % [id, lv + 1], cost[0], cost[1], note]


func ground_y() -> float:
	return scene.size.y * 0.72


func paint() -> void:
	var s := scene.size
	var font := ThemeDB.fallback_font
	var gy := ground_y()
	scene.draw_rect(Rect2(Vector2.ZERO, s), Color("2b2540"))  # 天空
	for i in 8:  # 遠山: 跟著走的速度慢一點, 看起來比較遠
		var hx := i * 420.0 - fmod(view_x * 0.3, 420.0) - 200.0
		scene.draw_colored_polygon(PackedVector2Array([Vector2(hx, gy), Vector2(hx + 210, s.y * 0.42), Vector2(hx + 420, gy)]), Color("3a3352"))
	scene.draw_rect(Rect2(0, gy, s.x, s.y - gy), Color("4d5e38"))  # 地面
	var here := near()
	for b in MENUS:
		house(b[1] - view_x, b[2], shut(b[0]), b[0])
	for id in D.TOWN_BUILDS:
		var lv: int = g.progress.get("build", {}).get(id, 0)
		var x: float = D.TOWN_BUILDS[id].x - view_x
		if lv == 0:
			plot(x, id)
		elif id == "城牆":
			wall(x, lv)
		else:
			yard(x, id, lv)
	# 王城盡頭
	scene.draw_rect(Rect2(D.TOWN_W - view_x - 8, gy - 220, 8, 220), Color("1d1626"))
	scene.draw_rect(Rect2(-view_x, gy - 220, 8, 220), Color("1d1626"))
	# 國王
	var kx := king - view_x
	scene.draw_rect(Rect2(kx - 14, gy - 46, 28, 46), Color("6a3fb0"))  # 披風
	scene.draw_circle(Vector2(kx, gy - 58), 13, Color("f0c9a0"))
	scene.draw_colored_polygon(PackedVector2Array([Vector2(kx - 13, gy - 68), Vector2(kx - 13, gy - 82), Vector2(kx - 6, gy - 74), Vector2(kx, gy - 86), Vector2(kx + 6, gy - 74), Vector2(kx + 13, gy - 82), Vector2(kx + 13, gy - 68)]), Color("ffd45e"))  # 王冠
	scene.draw_circle(Vector2(kx + (-5 if king_left else 5), gy - 60), 2.5, Color("1d1626"))
	# 旁邊建築的提示
	if here != "":
		var x: float = (D.TOWN_BUILDS[here].x if D.TOWN_BUILDS.has(here) else MENUS.filter(func(b: Array) -> bool: return b[0] == here)[0][1]) - view_x
		var red := Time.get_ticks_msec() < deny_until
		var lines := prompt(here).split("\n")
		var w := 0.0
		for line in lines:
			w = maxf(w, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x)
		var box := Rect2(x - w / 2.0 - 12, gy - SIZE.y - 130, w + 24, 14 + 24 * lines.size())
		box.position.x = clampf(box.position.x, 8.0, s.x - box.size.x - 8.0)
		scene.draw_rect(box, Color(0.08, 0.06, 0.11, 0.9))
		scene.draw_rect(box, Color("ff6a6a") if red else Color("e0a84e"), false, 2.0)
		for i in lines.size():
			scene.draw_string(font, box.position + Vector2(12, 26 + 24 * i), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("ff8a8a") if red and i == 0 else Color("f4ecd8"))


func house(x: float, color: Color, locked: bool, name: String) -> void:
	var gy := ground_y()
	var wall_color: Color = color.darkened(0.45) if locked else color
	var body := Rect2(Vector2(x, gy) - Vector2(SIZE.x / 2, SIZE.y), SIZE)
	scene.draw_rect(body, wall_color)
	scene.draw_colored_polygon(PackedVector2Array([body.position + Vector2(-16, 0), body.position + Vector2(SIZE.x / 2, -70), body.position + Vector2(SIZE.x + 16, 0)]), Color("3a2a22").darkened(0.3 if locked else 0.0))
	scene.draw_rect(Rect2(Vector2(x, gy) + Vector2(-22, -64), Vector2(44, 64)), Color("1d1626"))  # 門
	if not locked:
		scene.draw_rect(Rect2(Vector2(x, gy) + Vector2(-70, -110), Vector2(30, 26)), Color("ffd27a"))  # 亮著的窗
		scene.draw_rect(Rect2(Vector2(x, gy) + Vector2(40, -110), Vector2(30, 26)), Color("ffd27a"))
	label(x, gy + 26, name)


# 還沒蓋的空地: 木樁和地基線
func plot(x: float, id: String) -> void:
	var gy := ground_y()
	for i in 5:
		scene.draw_rect(Rect2(x - 90 + i * 42, gy - 26, 8, 26), Color("8a6a46"))
	scene.draw_line(Vector2(x - 90, gy - 18), Vector2(x + 90, gy - 18), Color("c9b48a"), 2.0)
	label(x, gy + 26, "空地：" + id)


# 伐木場、採石場: 等級越高堆得越多
func yard(x: float, id: String, lv: int) -> void:
	var gy := ground_y()
	scene.draw_rect(Rect2(x - 80, gy - 90, 110, 90), Color("7a5a3a") if id == "伐木場" else Color("6b6b74"))
	scene.draw_colored_polygon(PackedVector2Array([Vector2(x - 92, gy - 90), Vector2(x - 25, gy - 130), Vector2(x + 42, gy - 90)]), Color("3a2a22"))
	for i in lv * 2:  # 木頭或石頭堆
		var at := Vector2(x + 52 + (i % 2) * 22, gy - 10 - (i / 2) * 18)
		if id == "伐木場":
			scene.draw_rect(Rect2(at - Vector2(10, 8), Vector2(20, 16)), Color("9a6a3a"))
			scene.draw_circle(at + Vector2(10, 0), 7, Color("c9a06a"))
		else:
			scene.draw_rect(Rect2(at - Vector2(10, 8), Vector2(20, 16)), Color("9a9aa4"))
	label(x, gy + 26, "%s Lv%d" % [id, lv])


# 城牆: 等級越高越高
func wall(x: float, lv: int) -> void:
	var gy := ground_y()
	var h := 50.0 + 40.0 * lv
	scene.draw_rect(Rect2(x - 100, gy - h, 200, h), Color("7a7a84"))
	for i in 5:  # 城垛
		scene.draw_rect(Rect2(x - 100 + i * 44, gy - h - 16, 24, 16), Color("7a7a84"))
	for row in int(h / 20):
		scene.draw_line(Vector2(x - 100, gy - row * 20), Vector2(x + 100, gy - row * 20), Color("5c5c66"), 1.0)
	label(x, gy + 26, "城牆 Lv%d" % lv)


func label(x: float, y: float, text: String) -> void:
	scene.draw_string(ThemeDB.fallback_font, Vector2(x - 100, y), text, HORIZONTAL_ALIGNMENT_CENTER, 200, 18, Color("f4ecd8"))
