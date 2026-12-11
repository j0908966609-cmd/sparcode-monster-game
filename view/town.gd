extends CanvasLayer
# 王城 (D-025 提議中, 範本)：局外養成的畫面。國王在橫向的王城裡左右走動 (比畫面寬, 鏡頭跟著走)
# 走到建築前按 W／↑／E／Enter／手把 A：
#   城門、酒館、鐵匠鋪、收容所 → 進各自的選單 (和以前一樣)
#   伐木場、採石場、城牆 → 用出征帶回的木頭、石頭蓋或升級 (價格、效果在 data.gd 的 TOWN_BUILDS)
# 遊戲一打開就在這裡。

const D := preload("res://data.gd")
const Meta := preload("res://logic/meta.gd")
const UI := preload("res://view/ui.gd")
const PixelBox := preload("res://view/pixelbox.gd")
const Sprites := preload("res://view/sprites.gd")  # 建築、地面、國王用素材包的格子拼 (設定的「素材圖」關著才畫色塊)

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
var labels: Array = []  # 建築名稱先記下來, 夜色蓋上去之後才寫, 字才不會被調暗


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
	title.add_theme_font_size_override("font_size", UI.HUGE)
	title.add_theme_color_override("font_color", Color("e0a84e"))
	title.position = Vector2(24, 16)
	scene.add_child(title)
	var lore := Label.new()
	lore.text = "失落的王國：黑潮吞沒了大地，國民流落四方。國王派英雄跟著戰車出征，帶回國民和木頭、石頭，重建王城。"
	lore.add_theme_font_size_override("font_size", UI.SMALL)
	lore.add_theme_color_override("font_color", Color("b8b0c8"))
	lore.position = Vector2(124, 32)
	scene.add_child(lore)
	info.add_theme_font_size_override("font_size", UI.TEXT)
	info.add_theme_stylebox_override("normal", UI.flat(Color(UI.BG, 0.8), UI.BRONZE, 10.0))  # 像素框: 和戰鬥介面的面板一樣
	info.add_theme_color_override("font_color", Color("f4ecd8"))
	info.position = Vector2(20, 70)
	scene.add_child(info)
	var tip := Label.new()
	tip.text = "A D 走動　　W 進去、蓋建築　　Esc 選單　　手把：搖桿走動、A 互動"
	tip.add_theme_font_size_override("font_size", UI.SMALL)
	tip.add_theme_color_override("font_color", Color("f4ecd8"))
	tip.add_theme_stylebox_override("normal", UI.flat(Color(UI.BG, 0.85), UI.LINE, 10.0))  # 字在草地上: 墊一塊深色的像素框才看得清楚
	tip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 20)
	tip.grow_vertical = Control.GROW_DIRECTION_BEGIN
	scene.add_child(tip)


func open() -> void:
	visible = true
	refresh()


func refresh() -> void:
	var p: Dictionary = g.progress
	info.visible = true
	info.text = "獸骨 %d　木頭 %d　石頭 %d" % [p.bones, p.get("wood", 0), p.get("stone", 0)] + ("　威脅等級 %d" % p.threat if p.threat > 0 else "") + "\n%d 人玩，按 F2 換人數" % g.players + ("\n" + g.pad_text() if g.players > 1 else "")  # 每個人的鍵在城門列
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
	sky(s, gy)
	scene.draw_rect(Rect2(0, gy, s.x, s.y - gy), Color("4d5e38"))  # 地面
	var use_art := art()
	if use_art:
		var px := float(Sprites.CELL * Sprites.TOWN_SCALE)
		var x0 := -fmod(view_x, px) + px / 2.0
		var row := 0
		while gy + row * px < s.y:  # 最上面一排是路, 下面鋪草地
			var x := x0
			while x < s.x + px:
				prop("路" if row == 0 else "草地", Vector2(x, gy + (row + 0.5) * px))
				x += px
			row += 1
		lawn(s, gy + px)
		var tx := 120.0
		while tx < D.TOWN_W:  # 背景的樹
			if absf(tx - view_x - s.x / 2.0) < s.x:
				prop("大樹", Vector2(tx - view_x, gy - 96))
				prop("大樹幹", Vector2(tx - view_x, gy - 32))
			tx += 330.0
	var here := near()
	labels.clear()
	if use_art:
		lamps(gy, false)
	for b in MENUS:
		house(b[1] - view_x, b[2], shut(b[0]), b[0])
	for id in D.TOWN_BUILDS:
		var lv: int = g.progress.get("build", {}).get(id, 0)
		var x: float = D.TOWN_BUILDS[id].x - view_x
		if lv == 0:
			plot(x, id)
		elif id == "城牆":
			wall(x, lv)
		elif id == "戰車工坊":
			workshop(x, lv)
		else:
			yard(x, id, lv)
	# 王城盡頭
	scene.draw_rect(Rect2(D.TOWN_W - view_x - 8, gy - 220, 8, 220), Color("1d1626"))
	scene.draw_rect(Rect2(-view_x, gy - 220, 8, 220), Color("1d1626"))
	night_light(s, gy, use_art)
	for l in labels:
		UI.outlined(scene, Vector2(l[0] - 100, l[1]), l[2], UI.SMALL, UI.INK, HORIZONTAL_ALIGNMENT_CENTER, 200, Color("1d1626"))
	# 國王
	var kx := king - view_x
	if use_art:
		Sprites.put(scene, Sprites.TOWN_PROPS["國王"], Vector2(kx, gy - 32), king_left)
		scene.draw_colored_polygon(PackedVector2Array([Vector2(kx - 11, gy - 62), Vector2(kx - 11, gy - 74), Vector2(kx - 5, gy - 67), Vector2(kx, gy - 77), Vector2(kx + 5, gy - 67), Vector2(kx + 11, gy - 74), Vector2(kx + 11, gy - 62)]), Color("ffd45e"))  # 王冠 (素材包裡沒有國王)
	else:
		draw_king(kx, gy)
	# 旁邊建築的提示
	if here != "":
		hint_box(here, s)


# 天空和遠景: 由上往下變亮的夜空、星星、月亮、飄過的雲, 再來是兩層剪影 (遠山、失落王國的廢墟城牆)。
# 越遠的層跟著國王走得越慢, 看起來有深度。全部用程式畫, 不用素材圖
const SKY_TOP := Color("120e22")
const SKY_LOW := Color("3a2d55")
const FAR_HILLS := Color("2a2342")
const RUINS := Color("1d182f")
const WINDOW := Color("ffb347")


func sky(s: Vector2, gy: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	var bands := 14
	for i in bands:  # 一條一條的色帶 (像素風, 不做平滑漸層)
		var y0 := gy * i / bands
		scene.draw_rect(Rect2(0, y0, s.x, gy / bands + 1.0), SKY_TOP.lerp(SKY_LOW, pow(float(i) / (bands - 1), 1.4)))
	for i in 90:  # 星星: 固定位置 (跟著走得很慢), 有的一閃一閃
		var h := absi(hash(i * 7919))
		var x := fposmod(float(h % 4000) - view_x * 0.05, 4000.0) * s.x / 1600.0 - s.x * 0.1
		var y := float(h / 4000 % 1000) / 1000.0 * gy * 0.62
		var twinkle := 0.55 + 0.45 * sin(now * (1.0 + (h % 7) * 0.4) + h % 100)
		var size := 3.0 if h % 11 == 0 else 2.0
		scene.draw_rect(Rect2(x, y, size, size), Color(1.0, 0.95, 0.85, twinkle * (0.5 + 0.5 * (1.0 - y / gy))))
	var moon := Vector2(s.x * 0.78 - view_x * 0.02, gy * 0.2)  # 月亮: 外面兩圈光暈, 右上角缺一塊 (上弦月)
	scene.draw_circle(moon, 70.0, Color(1.0, 0.9, 0.7, 0.05))
	scene.draw_circle(moon, 48.0, Color(1.0, 0.9, 0.7, 0.08))
	scene.draw_circle(moon, 30.0, Color("f4e6c4"))
	scene.draw_circle(moon + Vector2(12, -8), 26.0, SKY_TOP.lerp(SKY_LOW, 0.25))
	scene.draw_rect(Rect2(moon + Vector2(-14, 4), Vector2(6, 6)), Color("d8c8a4"))  # 坑
	scene.draw_rect(Rect2(moon + Vector2(-20, -8), Vector2(4, 4)), Color("d8c8a4"))
	for i in 5:  # 雲: 細長的幾段, 慢慢往左飄
		var w := 180.0 + (i * 53) % 120
		var x := fposmod(i * 470.0 - now * (6.0 + i) - view_x * 0.1, s.x + 600.0) - 300.0
		var y := gy * (0.12 + 0.09 * i)
		scene.draw_rect(Rect2(x, y, w, 8), Color(0.55, 0.45, 0.7, 0.16))
		scene.draw_rect(Rect2(x + w * 0.2, y - 6, w * 0.5, 6), Color(0.55, 0.45, 0.7, 0.12))
	var far := PackedVector2Array([Vector2(0, gy)])  # 遠山: 鋸齒的稜線
	var step := 60.0
	var x0 := -fposmod(view_x * 0.15, step) - step
	var k := floori(view_x * 0.15 / step) - 1
	var x := x0
	while x < s.x + step * 2.0:
		var h := absi(hash(k * 31))
		far.append(Vector2(x, gy * (0.42 + 0.14 * float(h % 100) / 100.0 + 0.06 * sin(k * 0.7))))
		x += step
		k += 1
	far.append(Vector2(x, gy))
	scene.draw_colored_polygon(far, FAR_HILLS)
	var w0 := 70.0  # 失落王國的廢墟: 高低不一的塔和斷掉的城牆, 有幾扇窗還亮著
	var j := floori(view_x * 0.35 / w0) - 1
	var bx := -fposmod(view_x * 0.35, w0) - w0
	while bx < s.x + w0:
		var h := absi(hash(j * 131 + 17))
		var wide := w0 * (0.55 + 0.4 * float(h % 10) / 10.0)
		var tall := gy * (0.1 + 0.22 * float(h / 10 % 100) / 100.0)
		if h % 5 == 0:
			tall *= 0.45  # 斷牆
		var top := gy - tall
		scene.draw_rect(Rect2(bx, top, wide, tall), RUINS)
		if h % 3 == 0:  # 尖頂
			scene.draw_colored_polygon(PackedVector2Array([Vector2(bx - 4, top), Vector2(bx + wide / 2.0, top - wide * 0.7), Vector2(bx + wide + 4, top)]), RUINS)
		elif h % 3 == 1:  # 城垛
			for c in int(wide / 14.0):
				scene.draw_rect(Rect2(bx + c * 14.0, top - 8, 8, 8), RUINS)
		else:  # 塌了一角
			scene.draw_colored_polygon(PackedVector2Array([Vector2(bx, top), Vector2(bx + wide * 0.6, top), Vector2(bx, top - 18)]), RUINS)
		if h % 4 == 0 and tall > 60.0:
			var lit := 0.7 + 0.3 * sin(now * 1.7 + j)
			scene.draw_rect(Rect2(bx + wide * 0.4, top + tall * 0.3, 6, 8), Color(WINDOW, 0.55 * lit))
		bx += wide + w0 * 0.15
		j += 1
	scene.draw_rect(Rect2(0, gy - 14, s.x, 14), Color(0.11, 0.08, 0.16, 0.6))  # 地平線上一層霧


# 路下面的草地: 夜裡越往下越暗, 撒草叢、小花、小石頭 (跟著國王走, 和建築同速)
func lawn(s: Vector2, top: float) -> void:
	var rows := 6
	for i in rows:
		var y0 := top + (s.y - top) * i / rows
		scene.draw_rect(Rect2(0, y0, s.x, (s.y - top) / rows + 1.0), Color(0.06, 0.04, 0.12, 0.25 + 0.08 * i))
	var cell := 46.0
	var c0 := floori(view_x / cell) - 1
	for c in range(c0, c0 + int(s.x / cell) + 3):
		for r in 4:
			var h := absi(hash(Vector2i(c, r)))
			if h % 3 != 0:
				continue
			var at := Vector2(c * cell - view_x + float(h % 37), top + 18.0 + r * (s.y - top - 30.0) / 4.0 + float(h / 37 % 17))
			if at.y > s.y - 6.0:
				continue
			match h / 7 % 4:
				0, 1:  # 草叢: 三根往上的短線
					for k in 3:
						scene.draw_rect(Rect2(at + Vector2(k * 4 - 4, -6 + absi(k - 1) * 2), Vector2(2, 6 - absi(k - 1) * 2)), Color("2f5a2a"))
				2:  # 小花
					scene.draw_rect(Rect2(at, Vector2(3, 3)), Color("d8b8e8") if h % 2 == 0 else Color("f0d890"))
					scene.draw_rect(Rect2(at + Vector2(1, 3), Vector2(1, 3)), Color("2f5a2a"))
				3:  # 小石頭
					scene.draw_rect(Rect2(at, Vector2(6, 4)), Color("5a5a66"))
					scene.draw_rect(Rect2(at, Vector2(3, 2)), Color("7a7a88"))


func draw_king(kx: float, gy: float) -> void:
	scene.draw_rect(Rect2(kx - 14, gy - 46, 28, 46), Color("6a3fb0"))  # 披風
	scene.draw_circle(Vector2(kx, gy - 58), 13, Color("f0c9a0"))
	scene.draw_colored_polygon(PackedVector2Array([Vector2(kx - 13, gy - 68), Vector2(kx - 13, gy - 82), Vector2(kx - 6, gy - 74), Vector2(kx, gy - 86), Vector2(kx + 6, gy - 74), Vector2(kx + 13, gy - 82), Vector2(kx + 13, gy - 68)]), Color("ffd45e"))  # 王冠
	scene.draw_circle(Vector2(kx + (-5 if king_left else 5), gy - 60), 2.5, Color("1d1626"))


func hint_box(here: String, s: Vector2) -> void:
	var font := ThemeDB.fallback_font
	var gy := ground_y()
	var x: float = (D.TOWN_BUILDS[here].x if D.TOWN_BUILDS.has(here) else MENUS.filter(func(b: Array) -> bool: return b[0] == here)[0][1]) - view_x
	var red := Time.get_ticks_msec() < deny_until
	var lines := prompt(here).split("\n")
	var w := 0.0
	for line in lines:
		w = maxf(w, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x)
	var row := 26.0
	var box := Rect2(x - w / 2.0 - 16, gy - SIZE.y - 130, w + 32, 18 + row * lines.size())
	box.position.x = clampf(box.position.x, 8.0, s.x - box.size.x - 8.0)
	PixelBox.paint(scene.get_canvas_item(), box, Color(UI.BG, 0.92), Color("ff6a6a") if red else UI.GOLD)
	for i in lines.size():
		UI.label(scene, (box.position + Vector2(16, 28 + row * i)).round(), lines[i], UI.SMALL, Color("ff8a8a") if red and i == 0 else UI.INK)


func house(x: float, color: Color, locked: bool, name: String) -> void:
	var gy := ground_y()
	if art():
		stack(Sprites.TOWN_HOUSES[name], x)
		if name == "鐵匠鋪":
			prop("鐵砧", Vector2(x + 100, gy - 24))
		if locked:  # 還沒開放: 蓋一層暗色
			var px := float(Sprites.CELL * Sprites.TOWN_SCALE)
			scene.draw_rect(Rect2(x - px * 1.5, gy - px * 4, px * 3, px * 4), Color(0.1, 0.08, 0.15, 0.6))
		label(x, gy + 26, name)
		return
	var wall_color: Color = color.darkened(0.45) if locked else color
	var body := Rect2(Vector2(x, gy) - Vector2(SIZE.x / 2, SIZE.y), SIZE)
	scene.draw_rect(body, wall_color)
	scene.draw_colored_polygon(PackedVector2Array([body.position + Vector2(-16, 0), body.position + Vector2(SIZE.x / 2, -70), body.position + Vector2(SIZE.x + 16, 0)]), Color("3a2a22").darkened(0.3 if locked else 0.0))
	scene.draw_rect(Rect2(Vector2(x, gy) + Vector2(-22, -64), Vector2(44, 64)), Color("1d1626"))  # 門
	if not locked:
		scene.draw_rect(Rect2(Vector2(x, gy) + Vector2(-70, -110), Vector2(30, 26)), Color("ffd27a"))  # 亮著的窗
		scene.draw_rect(Rect2(Vector2(x, gy) + Vector2(40, -110), Vector2(30, 26)), Color("ffd27a"))
	label(x, gy + 26, name)


# 還沒蓋的空地: 圍欄 (素材圖關著時畫木樁和地基線)
func plot(x: float, id: String) -> void:
	var gy := ground_y()
	if art():
		prop("柵欄左", Vector2(x - 72, gy - 24))
		prop("柵欄", Vector2(x - 24, gy - 24))
		prop("柵欄", Vector2(x + 24, gy - 24))
		prop("柵欄右", Vector2(x + 72, gy - 24))
		prop("告示牌", Vector2(x, gy - 72))
	else:
		for i in 5:
			scene.draw_rect(Rect2(x - 90 + i * 42, gy - 26, 8, 26), Color("8a6a46"))
		scene.draw_line(Vector2(x - 90, gy - 18), Vector2(x + 90, gy - 18), Color("c9b48a"), 2.0)
	label(x, gy + 26, "空地：" + id)


# 伐木場、採石場: 等級越高堆得越多
func yard(x: float, id: String, lv: int) -> void:
	var gy := ground_y()
	if art():
		stack(Sprites.TOWN_HOUSES[id], x - 40)
		prop("斧頭" if id == "伐木場" else "鎬", Vector2(x - 40, gy - 168))
		for i in lv * 2:  # 木頭或石頭堆
			prop("木頭" if id == "伐木場" else "石頭", Vector2(x + 50 + (i % 2) * 44, gy - 24 - (i / 2) * 40))
		label(x, gy + 26, "%s Lv%d" % [id, lv])
		return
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


# 戰車工坊: 紅屋頂木屋, 旁邊停一台戰車 (提議中, Issue #133)
func workshop(x: float, lv: int) -> void:
	var gy := ground_y()
	var look := Sprites.wagon(lv + 1)
	if art():
		stack(Sprites.TOWN_HOUSES["戰車工坊"], x - 50)
	else:
		scene.draw_rect(Rect2(x - 110, gy - 100, 120, 100), Color("7a5a3a"))
	if not look.is_empty():  # 停的是現在等級的戰車, 照比例縮成一半: Lv5 寬 152 (和舊戰車圖一樣), Lv1 只有 84, 升級變大看得出來
		var size: Vector2 = look[0].get_size() * (152.0 / 304.0)
		scene.draw_texture_rect(look[0], Rect2(Vector2(x + 20, gy - size.y), size), false)
	label(x, gy + 26, "戰車 Lv%d" % (lv + 1))


# 城牆: 等級越高越高
func wall(x: float, lv: int) -> void:
	var gy := ground_y()
	if art():
		var px := float(Sprites.CELL * Sprites.TOWN_SCALE)
		for r in lv + 1:
			for i in 4:
				prop("城垛" if r == lv else "牆", Vector2(x + (i - 1.5) * px, gy - px * (r + 0.5)))
		label(x, gy + 26, "城牆 Lv%d" % lv)
		return
	var h := 50.0 + 40.0 * lv
	scene.draw_rect(Rect2(x - 100, gy - h, 200, h), Color("7a7a84"))
	for i in 5:  # 城垛
		scene.draw_rect(Rect2(x - 100 + i * 44, gy - h - 16, 24, 16), Color("7a7a84"))
	for row in int(h / 20):
		scene.draw_line(Vector2(x - 100, gy - row * 20), Vector2(x + 100, gy - row * 20), Color("5c5c66"), 1.0)
	label(x, gy + 26, "城牆 Lv%d" % lv)


func label(x: float, y: float, text: String) -> void:
	labels.append([x, y, text])


# ---- 夜晚打光 ----
# 天空是夜晚, 建築、樹、路的素材圖卻是白天的亮度: 先蓋一層藍黑的夜色, 再把燈光一層層疊回去
const NIGHT := Color(0.06, 0.05, 0.16, 0.42)
const LAMP := Color(1.0, 0.72, 0.36)
const LAMP_GAP := 330.0  # 路燈的間隔, 和背景的樹一樣
const LAMP_FROM := 375.0  # 第一盞: 在店的右邊、下一棵樹的左邊


func flicker(seed: float) -> float:
	var t := Time.get_ticks_msec() / 1000.0
	return 0.88 + 0.07 * sin(t * 7.3 + seed) + 0.05 * sin(t * 13.1 + seed * 2.7)


# 一團暖光: 由外往內疊幾圈半透明的圓。squash < 1 壓扁 (照在地上的光)
func glow(at: Vector2, r: float, color: Color, power: float, squash := 1.0) -> void:
	for i in 14:
		var k := 1.0 - i / 14.0
		var pts := PackedVector2Array()
		for a in 24:
			var ang := TAU * a / 24.0
			pts.append(at + Vector2(cos(ang), sin(ang) * squash) * r * k)
		scene.draw_colored_polygon(pts, Color(color, 0.022 * power * (1.0 + i * 0.12)))


# 路燈: lit = false 畫燈柱本身 (在夜色底下), true 畫燈火和光暈 (在夜色上面)
func lamps(gy: float, lit: bool) -> void:
	var w := scene.size.x
	var x := LAMP_FROM
	while x < D.TOWN_W:
		var sx := x - view_x
		if sx > -200.0 and sx < w + 200.0 and not crowded(x):
			var head := Vector2(sx, gy - 118)
			if not lit:
				scene.draw_rect(Rect2(sx - 3, gy - 112, 6, 112), Color("2a2230"))
				scene.draw_rect(Rect2(sx - 8, gy - 8, 16, 8), Color("2a2230"))
				scene.draw_rect(Rect2(sx - 10, gy - 132, 20, 4), Color("2a2230"))
				scene.draw_rect(Rect2(sx - 8, gy - 128, 16, 18), Color("3a2e3a"))
			else:
				var f := flicker(x * 0.013)
				glow(Vector2(sx, gy + 14), 150.0, LAMP, 1.1 * f, 0.28)  # 照在路上
				glow(head, 110.0, LAMP, 1.0 * f)
				scene.draw_rect(Rect2(sx - 5, gy - 125, 10, 12), Color(1.0, 0.86, 0.55, f))
				scene.draw_rect(Rect2(sx - 2, gy - 122, 4, 6), Color(1.0, 0.97, 0.85))
		x += LAMP_GAP


# 路燈的位置被建築擋住就不放 (空地的圍欄很矮, 照放)
func crowded(x: float) -> bool:
	for b in MENUS:
		if absf(b[1] - x) < 95.0:
			return true
	for id in D.TOWN_BUILDS:
		if g.progress.get("build", {}).get(id, 0) > 0 and absf(D.TOWN_BUILDS[id].x - x) < 160.0:
			return true
	return false


func night_light(s: Vector2, gy: float, use_art: bool) -> void:
	scene.draw_rect(Rect2(Vector2(0, gy - 420), Vector2(s.x, s.y - gy + 420)), NIGHT)
	scene.draw_rect(Rect2(0, gy + 40, s.x, s.y - gy - 40), Color(NIGHT, 0.25))  # 離路越遠越暗
	if not use_art:
		return
	for b in MENUS:  # 開著的店: 門口透出暖光
		if shut(b[0]):
			continue
		var bx: float = b[1] - view_x
		if bx < -300.0 or bx > s.x + 300.0:
			continue
		var f := flicker(b[1] * 0.021)
		glow(Vector2(bx, gy + 12), 150.0, LAMP, 2.0 * f, 0.3)
		if b[0] != "城門":  # 店的右上那格是窗: 點亮
			var px := float(Sprites.CELL * Sprites.TOWN_SCALE)
			var win := Vector2(bx + px, gy - px * 1.5)
			glow(win, 70.0, LAMP, 1.4 * f)
			scene.draw_rect(Rect2(win - Vector2(px, px) * 0.3, Vector2(px, px) * 0.6), Color(1.0, 0.78, 0.42, 0.75 * f))
	lamps(gy, true)
	glow(Vector2(king - view_x, gy - 40), 90.0, Color(1.0, 0.85, 0.6), 0.7)  # 國王身邊一圈亮, 走到哪都看得清楚


# ---- 素材圖 ----

func art() -> bool:
	Sprites.on = g.settings.get("sprites", false)
	return Sprites.sheet("town") != null


func prop(id: String, at: Vector2, flip := false) -> void:
	Sprites.put(scene, Sprites.TOWN_PROPS[id], at, flip)


# 一列列格子由下往上疊, 最下面一列貼地, 以 x 為中心
func stack(rows: Array, x: float, sheet := "town") -> void:
	var px := float(Sprites.CELL * Sprites.TOWN_SCALE)
	var gy := ground_y()
	for r in rows.size():
		var row: Array = rows[rows.size() - 1 - r]
		for i in row.size():
			Sprites.put(scene, {"sheet": sheet, "cell": row[i], "scale": Sprites.TOWN_SCALE}, Vector2(x + (i - (row.size() - 1) / 2.0) * px, gy - px * (r + 0.5)))
