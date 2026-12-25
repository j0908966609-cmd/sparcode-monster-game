extends CanvasLayer
# 王城一覽 (D-045): 固定全景、透明度點選；所有構圖資料讀 data.gd。
# 素材關閉或缺圖時仍沿用相同位置、按鍵與升級邏輯。

const D := preload("res://data.gd")
const Meta := preload("res://logic/meta.gd")
const UI := preload("res://view/ui.gd")
const Sprites := preload("res://view/sprites.gd")
# 凱昀 12/15: 救回來的人在王城裡走來走去。路線 (原生座標) 照背景的路描: 城門路到廣場、廣場往村子、廣場往城堡
const WALK_PATHS := [
	[Vector2(84, 281), Vector2(90, 292), Vector2(104, 303), Vector2(126, 311), Vector2(155, 309), Vector2(195, 301), Vector2(228, 292), Vector2(246, 283), Vector2(262, 275), Vector2(300, 273), Vector2(345, 272)],
	[Vector2(345, 270), Vector2(346, 256), Vector2(345, 238), Vector2(343, 222), Vector2(341, 208), Vector2(332, 194), Vector2(320, 182), Vector2(311, 173)],
	[Vector2(300, 273), Vector2(344, 270), Vector2(346, 256), Vector2(346, 238), Vector2(356, 226), Vector2(380, 220), Vector2(412, 213), Vector2(442, 203), Vector2(456, 190), Vector2(462, 176), Vector2(482, 166), Vector2(515, 157), Vector2(538, 149), Vector2(534, 142), Vector2(516, 137)],
]
const WALK_FAR := 137.0  # 走到城堡門口 (原生 y) 時人縮成 0.45 倍, 走到城門口 (330) 是原本大小
const WALK_FRONT := 330.0  # 底邊比這低的建築 (工坊、鐵匠鋪、採石場) 在路的前面, 會擋住走路的人
const CHIMNEYS := {"鐵匠鋪": Vector2(264, 272), "酒館": Vector2(184, 218), "收容所": Vector2(242, 156)}  # 煙囪口 (原生座標)
const WINDOWS := {  # 亮著的窗 (原生座標), 燭光慢慢明暗
	"酒館": [Rect2(160, 245, 9, 8), Rect2(152, 265, 7, 7), Rect2(171, 264, 9, 9)],
	"收容所": [Rect2(216, 208, 7, 9), Rect2(298, 193, 6, 8)],
}
const HEARTH := Vector2(271, 344)  # 鐵匠鋪爐膛裡火的左下角
const FLAGS := [Vector2(43, 160), Vector2(474, 70), Vector2(527, 42), Vector2(564, 68)]  # 城門、城堡的旗子 (assets/town_hub/hub_flag0～3 的左上角)
const WALKER_SIZE := 0.42  # 32×48 的人物畫成原生 13×20 左右, 跟門差不多高 (近處)
const WALKER_SPEED := 9.0  # 原生像素／秒
const WALKERS_MAX := 9
const TOWNSFOLK := ["國民", "遊民", "士兵"]
const NATIVE_SIZE := Vector2(640, 400)
const ASSET_DIR := "res://assets/town_hub/"
const ACCEPT_KEYS := [KEY_W, KEY_UP, KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]
const BUILD_COLORS := {
	"城門": Color("89715b"), "鐵匠鋪": Color("686271"), "酒館": Color("94694c"),
	"收容所": Color("6f7956"), "戰車工坊": Color("8b6448"), "城牆": Color("73717b"),
	"採石場": Color("8b8278"), "伐木場": Color("647350"),
}

const GROUNDS := {  # 沒有點到任何圖時也算點到它: 城門的拱門中間、還沒蓋東西的空地 (原生座標)
	"城門": Rect2(71, 240, 34, 56), "伐木場": Rect2(430, 196, 145, 40), "採石場": Rect2(458, 330, 145, 36),
}

var g: Node
var scene := Control.new()
var info := Label.new()  # 保留 game/menu/tests 使用的介面；現在位於底列。
var selected_id := "城門"
var hovered_id := ""
var panel_id := ""
var deny_until := 0
var deny_text := ""
var title := Label.new()
var lore := Label.new()
var bar := Panel.new()
var nav_hint := Label.new()
var depart_button := Button.new()
var selection_label := Label.new()
var notice := Label.new()
var upgrade_panel := PanelContainer.new()
var panel_title := Label.new()
var panel_level := Label.new()
var panel_note := Label.new()
var panel_cost := Label.new()
var upgrade_button := Button.new()
var close_button := Button.new()
var _textures: Dictionary = {}
var _images: Dictionary = {}
var _rims: Dictionary = {}
var _nav: Array = []
var _draw_order: Array = []
var _time := 0.0
var _stick_directions: Dictionary = {}
var _stick_repeat: Dictionary = {}
var _last_art := true
var _last_progress := ""


func _init(game: Node) -> void:
	g = game
	layer = 3
	visible = false


func _ready() -> void:
	scene.set_anchors_preset(Control.PRESET_FULL_RECT)
	scene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scene.theme = UI.theme()
	scene.draw.connect(paint)
	scene.resized.connect(_layout)
	add_child(scene)
	for entry: Dictionary in D.TOWN_HUB_LAYOUT:
		_nav.append(entry)
		_draw_order.append(entry)
	_nav.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.nav) < int(b.nav))
	# layout 本身就是審閱過的遮擋順序（城牆最先、城門在酒館後），不可按 y 重排。

	_label(title, "王城", UI.HUGE, UI.GOLD)
	_label(lore, "失落的王國：派英雄跟著戰車出征，救回國民，重建王城。", UI.SMALL, UI.INK)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.resized.connect(_layout)  # 切換語言時標題變寬
	lore.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("panel", UI.flat(Color(UI.BG, 0.96), UI.BRONZE, 8.0))
	bar.mouse_filter = Control.MOUSE_FILTER_STOP
	scene.add_child(bar)
	_label(info, "", UI.SMALL, UI.INK, bar)
	_label(nav_hint, "← →／A D／搖桿：選建築\nW／E／Enter／A：確定　Esc：選單", UI.SMALL, UI.DIM, bar)
	_button(depart_button, "出征", func() -> void: activate_id("城門"), bar)
	UI.primary(depart_button)
	_label(selection_label, "", UI.TEXT, UI.BRIGHT)
	selection_label.add_theme_stylebox_override("normal", UI.flat(Color(UI.BG, 0.9), UI.GOLD, 6.0))
	selection_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	selection_label.visible = false
	_label(notice, "", UI.SMALL, UI.BAD)
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_stylebox_override("normal", UI.flat(Color(UI.BG, 0.96), UI.BAD, 8.0))
	notice.visible = false

	upgrade_panel.add_theme_stylebox_override("panel", UI.flat(Color(UI.BG, 0.97), UI.BRONZE, 16.0))
	upgrade_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	scene.add_child(upgrade_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	upgrade_panel.add_child(column)
	_label(panel_title, "", UI.HEAD, UI.GOLD, column)
	_label(panel_level, "", UI.TEXT, UI.INK, column)
	_label(panel_note, "", UI.SMALL, UI.INK, column)
	panel_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(panel_cost, "", UI.TEXT, UI.INK, column)
	panel_cost.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_button(upgrade_button, "建造", upgrade_selected, column)
	_button(close_button, "關閉", close_panel, column)
	upgrade_panel.visible = false
	_last_art = art()
	_layout()
	refresh()


func _label(label: Label, text: String, size: int, color: Color, parent: Node = null) -> void:
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(parent if parent != null else scene).add_child(label)


func _button(button: Button, text: String, callback: Callable, parent: Node) -> void:
	button.text = text
	button.add_theme_font_size_override("font_size", UI.TEXT)
	button.focus_mode = Control.FOCUS_NONE  # 王城的鍵盤／手把由 handle_input 統一處理。
	button.pressed.connect(callback)
	parent.add_child(button)


func _layout() -> void:
	if not is_instance_valid(scene) or not is_instance_valid(bar):
		return
	var s := _viewport_size()
	title.position = Vector2(24, 14)
	lore.position = Vector2(maxf(124.0, title.position.x + title.size.x + 16.0), 31)  # 英文的標題比較長, 說明往後排
	lore.size = Vector2(maxf(100.0, s.x - lore.position.x - 26.0), 40)
	var bh := 50.0
	bar.position = Vector2(0, s.y - bh)
	bar.size = Vector2(s.x, bh)
	info.position = Vector2(20, 4)
	info.size = Vector2(s.x * 0.39 - 24.0, 44)
	info.add_theme_font_size_override("font_size", 16)
	depart_button.position = Vector2(s.x * 0.5 - 88.0, 5)
	depart_button.size = Vector2(176, 40)
	nav_hint.position = Vector2(s.x * 0.5 + 112.0, 5)
	nav_hint.size = Vector2(maxf(100.0, s.x * 0.5 - 126.0), 42)
	nav_hint.add_theme_font_size_override("font_size", 14)
	var pw := minf(352.0, s.x * 0.42)
	upgrade_panel.position = Vector2(s.x - pw - 20.0, 94.0)
	upgrade_panel.size = Vector2(pw, 0)
	panel_note.custom_minimum_size.x = pw - 32.0
	panel_cost.custom_minimum_size.x = pw - 32.0
	notice.position = Vector2(20, bar.position.y - 48.0)
	notice.size = Vector2(s.x - 40.0, 42.0)
	_update_selection_label()
	scene.queue_redraw()


func _viewport_size() -> Vector2:
	return scene.size if scene.size.x > 0.0 and scene.size.y > 0.0 else get_viewport().get_visible_rect().size


func hub_scale() -> float:
	var s := _viewport_size()
	return minf(s.x / NATIVE_SIZE.x, s.y / NATIVE_SIZE.y)


func hub_origin() -> Vector2:
	return ((_viewport_size() - NATIVE_SIZE * hub_scale()) * 0.5).floor()


func native_to_screen(point: Vector2) -> Vector2:
	return hub_origin() + point * hub_scale()


func screen_to_native(point: Vector2) -> Vector2:
	return (point - hub_origin()) / maxf(0.01, hub_scale())


func entry_for(id: String) -> Dictionary:
	for entry: Dictionary in D.TOWN_HUB_LAYOUT:
		if entry.id == id:
			return entry
	return {}


func building_rect(id: String) -> Rect2:
	var entry := entry_for(id)
	if entry.is_empty():
		return Rect2()
	var size: Vector2 = entry.size
	return Rect2(Vector2(entry.pos) - Vector2(size.x * 0.5, size.y), size)


func level(id: String) -> int:
	var entry := entry_for(id)
	if entry.is_empty() or not D.TOWN_BUILDS.has(id):
		return 0
	return clampi(int(g.progress.get("build", {}).get(id, 0)), 0, int(entry.levels) - 1)


func sprite_name(id: String) -> String:
	var entry := entry_for(id)
	if entry.is_empty():
		return ""
	if id == "收容所" and shut(id):
		return str(entry.prefix) + "_shut"
	return str(entry.prefix) + str(level(id)) if D.TOWN_BUILDS.has(id) else str(entry.prefix)


func _texture(name: String) -> Texture2D:
	if not _textures.has(name):
		var path := ASSET_DIR + name + ".png"
		var image: Texture2D = load(path) as Texture2D if ResourceLoader.exists(path) else null
		_textures[name] = image
		if image != null:
			var pixels := image.get_image()
			if pixels.is_compressed():
				pixels.decompress()
			_images[name] = pixels
	return _textures[name] as Texture2D


func _rim(name: String) -> Texture2D:
	if _rims.has(name):
		return _rims[name] as Texture2D
	var texture := _texture(name)
	if texture == null:
		return null
	var source: Image = _images[name]
	var result := Image.create(source.get_width() + 2, source.get_height() + 2, false, Image.FORMAT_RGBA8)
	result.fill(Color.TRANSPARENT)
	# 只擴張 alpha 邊界一個原生像素，沒有矩形的選取框。
	for y in range(-1, source.get_height() + 1):
		for x in range(-1, source.get_width() + 1):
			if x >= 0 and y >= 0 and x < source.get_width() and y < source.get_height() and source.get_pixel(x, y).a > 0.0:
				continue
			var edge := false
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var q := Vector2i(x + dx, y + dy)
					if q.x >= 0 and q.y >= 0 and q.x < source.get_width() and q.y < source.get_height() and source.get_pixelv(q).a > 0.0:
						edge = true
			if edge:
				result.set_pixel(x + 1, y + 1, UI.BRIGHT)
	var rim := ImageTexture.create_from_image(result)
	_rims[name] = rim
	return rim


# point 是 viewport 螢幕座標；由前景往後找，透明像素不攔住後面的建築。
func hit_test(point: Vector2) -> String:
	if _over_gui(point):
		return ""
	var local := screen_to_native(point)
	for i in range(_draw_order.size() - 1, -1, -1):
		var entry: Dictionary = _draw_order[i]
		var rect := building_rect(entry.id)
		if not rect.has_point(local):
			continue
		if not art():
			return str(entry.id)
		var name := sprite_name(entry.id)
		if _texture(name) == null:
			return str(entry.id)
		var pixels: Image = _images[name]
		var uv := (local - rect.position) / rect.size
		var pixel := Vector2i(int(uv.x * pixels.get_width()), int(uv.y * pixels.get_height()))
		if pixel.x >= 0 and pixel.y >= 0 and pixel.x < pixels.get_width() and pixel.y < pixels.get_height() and pixels.get_pixelv(pixel).a > 0.0:
			return str(entry.id)
	for id: String in GROUNDS if art() else {}:
		if GROUNDS[id].has_point(local):
			return id
	return ""


func _menu_visible() -> bool:
	return g.main_menu != null and g.main_menu.visible


func art() -> bool:
	return bool(g.settings.get("sprites", true))


func open() -> void:
	visible = true
	close_panel()
	if entry_for(selected_id).is_empty():
		selected_id = "城門"
	refresh()


func refresh() -> void:
	var p: Dictionary = g.progress
	info.text = "獸骨 %d　木頭 %d　石頭 %d\n救回國民 %d 位　%d 人玩（F2 更換）" % [p.get("bones", 0), p.get("wood", 0), p.get("stone", 0), p.get("citizens", 0), g.players]
	info.visible = not _menu_visible()
	_last_progress = _progress_stamp()
	_update_panel()
	_update_selection_label()
	scene.queue_redraw()


func _progress_stamp() -> String:
	# 只追蹤王城介面會顯示的資料；避免每幀重建 Label 及 StyleBox。
	return str([g.progress.get("bones", 0), g.progress.get("wood", 0), g.progress.get("stone", 0), g.progress.get("citizens", 0), g.progress.get("build", {}), g.progress.get("rescued", []), g.players])


func select(id: String) -> void:
	if entry_for(id).is_empty():
		return
	selected_id = id
	hovered_id = ""
	close_panel()
	_update_selection_label()
	scene.queue_redraw()


func navigate(direction: int) -> void:
	if _nav.is_empty():
		return
	var index := -1
	for i in _nav.size():
		if _nav[i].id == selected_id:
			index = i
	select(str(_nav[posmod(index + direction, _nav.size())].id))


func near() -> String:
	return selected_id


# 鍵盤與手把的確定：先開面板，再按一次才建造／升級。
func use() -> void:
	if panel_id != "" and panel_id == selected_id:
		upgrade_selected()
	else:
		activate_id(selected_id)


func activate_id(id: String) -> void:
	if entry_for(id).is_empty():
		return
	selected_id = id
	if D.TOWN_BUILDS.has(id):
		panel_id = id
		_update_panel()
		_update_selection_label()
		scene.queue_redraw()
		return
	close_panel()
	if shut(id):
		_deny("在野外救回第一個人之後開放")
		return
	var entry := entry_for(id)
	var page := str(entry.get("page", ""))
	if page == "":
		return
	info.visible = false
	selection_label.visible = false
	g.main_menu.visible = true
	g.main_menu.show_page(page)


func shut(id: String) -> bool:
	return id == "收容所" and g.progress.get("rescued", []).is_empty() and int(g.progress.get("citizens", 0)) <= 0  # 只救到一般國民也要進得去派工


func prompt(id: String) -> String:
	if shut(id):
		return "在野外救回第一個人之後開放"
	if not D.TOWN_BUILDS.has(id):
		return "進入%s" % id
	var lv := level(id)
	var cost := Meta.build_cost(g.progress, id)
	if cost.is_empty():
		return "%s Lv%d（已滿級）：%s" % [id, lv, D.TOWN_BUILDS[id].note]
	return "%s%s：木頭 %d、石頭 %d\n%s" % ["建造" if lv == 0 else "升級", id, cost[0], cost[1], D.TOWN_BUILDS[id].note]


func _deny(text: String) -> void:
	g.play("deny", 0.0)
	deny_text = text
	deny_until = Time.get_ticks_msec() + 2200
	notice.text = text
	notice.visible = true
	scene.queue_redraw()


func upgrade_selected() -> void:
	if panel_id == "" or not D.TOWN_BUILDS.has(panel_id):
		return
	var id := panel_id
	if Meta.build(g.progress, id):
		g.save_progress()
		g.play("build", 0.0)
	else:
		var cost := Meta.build_cost(g.progress, id)
		_deny("%s已經滿級" % id if cost.is_empty() else "木頭或石頭不足，無法%s%s" % ["建造" if level(id) == 0 else "升級", id])
	refresh()  # 素材名由 level() 決定，升級當幀就會換圖。


func close_panel() -> void:
	panel_id = ""
	upgrade_panel.visible = false


func _update_panel() -> void:
	upgrade_panel.visible = panel_id != "" and visible and not _menu_visible()
	if panel_id == "" or not D.TOWN_BUILDS.has(panel_id):
		return
	var lv := level(panel_id)
	var costs := Meta.build_cost(g.progress, panel_id)
	panel_title.text = panel_id
	panel_level.text = "目前等級：Lv%d" % lv
	panel_note.text = str(D.TOWN_BUILDS[panel_id].note)
	var affordable := not costs.is_empty() and int(g.progress.get("wood", 0)) >= int(costs[0]) and int(g.progress.get("stone", 0)) >= int(costs[1])
	panel_cost.text = "已達最高等級" if costs.is_empty() else "下一級需要\n木頭 %d　石頭 %d" % [costs[0], costs[1]]
	upgrade_button.text = "已滿級" if costs.is_empty() else "建造" if lv == 0 else "升級到 Lv%d" % [lv + 1]
	# 真正停用按鈕；handle_input 另外接住對灰色按鈕的點擊，仍播放拒絕音效。
	upgrade_button.disabled = not affordable
	upgrade_button.set_meta("unaffordable", not affordable)
	upgrade_button.add_theme_stylebox_override("normal", UI.flat(Color("3d2c1c") if affordable else Color("24212a"), UI.GOLD if affordable else Color("4d4751"), 10.0, true))
	upgrade_button.add_theme_color_override("font_color", UI.BRIGHT if affordable else Color("85808c"))
	upgrade_button.add_theme_color_override("font_hover_color", UI.BRIGHT if affordable else Color("a49ba8"))
	upgrade_button.tooltip_text = "" if affordable else "已達最高等級" if costs.is_empty() else "木頭或石頭不足"
	# 清掉長說明留下的舊高度，Container 下一次 layout 會取新的最小高度。
	upgrade_panel.reset_size()


func _update_selection_label() -> void:
	var id := hovered_id if hovered_id != "" else selected_id
	selection_label.visible = visible and not _menu_visible() and id != "" and not entry_for(id).is_empty()
	if not selection_label.visible:
		return
	selection_label.text = id + ("　Lv%d" % level(id) if D.TOWN_BUILDS.has(id) else "") + ("（尚未開放）" if shut(id) else "")
	selection_label.reset_size()
	var rect := building_rect(id)
	var pic := sprite_name(id)
	if art() and _texture(pic) != null:  # 名字放在現在這一級的圖上面, 不是每一級共用的那個大框
		var used := Rect2(_images[pic].get_used_rect())
		var k := rect.size / Vector2(_images[pic].get_size())
		rect = Rect2(rect.position + used.position * k, used.size * k)
	var at := native_to_screen(Vector2(rect.position.x + rect.size.x * 0.5, rect.position.y))
	var s := _viewport_size()
	selection_label.position = Vector2(clampf(at.x - selection_label.size.x * 0.5, 12.0, maxf(12.0, s.x - selection_label.size.x - 12.0)), maxf(68.0, at.y - 38.0))


# game._input 先呼叫；true 代表已使用，需 set_input_as_handled()。
# Esc／F2／Start 留給 game.gd；GUI 面板與底列的滑鼠事件留給 Godot Button。
func handle_input(event: InputEvent) -> bool:
	if not visible or _menu_visible():
		return false
	if event is InputEventMouseMotion:
		var over_ui := _over_gui(event.position)
		hovered_id = "" if over_ui else hit_test(event.position)
		_update_selection_label()
		scene.queue_redraw()
		return false
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed and upgrade_panel.visible and upgrade_button.disabled and upgrade_button.get_global_rect().has_point(event.position):
			upgrade_selected()
			return true
		if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed or _over_gui(event.position):
			return false
		var id := hit_test(event.position)
		if id == "":
			close_panel()
		else:
			activate_id(id)
		return true
	if event is InputEventJoypadMotion:
		if event.axis != JOY_AXIS_LEFT_X:
			return false
		var dir := 0 if absf(event.axis_value) < 0.55 else 1 if event.axis_value > 0.0 else -1
		var previous := int(_stick_directions.get(event.device, 0))
		_stick_directions[event.device] = dir
		if dir != 0 and dir != previous:
			navigate(dir)
			_stick_repeat[event.device] = Time.get_ticks_msec() + 360
		return true
	if not event.is_pressed() or event.is_echo():
		return false
	if event is InputEventKey:
		var key := event as InputEventKey
		var code: int = key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode
		if code in [KEY_LEFT, KEY_A]:
			navigate(-1)
			return true
		if code in [KEY_RIGHT, KEY_D]:
			navigate(1)
			return true
		if code in ACCEPT_KEYS:
			if code in [KEY_W, KEY_UP] and panel_id != "" and panel_id == selected_id:
				return true  # 面板已經開著: 「往上走進去」的鍵不當成購買 (面板上的按鈕上下排, 按上會直接花掉木頭石頭)
			use()
			return true
	if event is InputEventJoypadButton:
		if event.button_index in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP]:
			navigate(-1)
			return true
		if event.button_index in [JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN]:
			navigate(1)
			return true
		if event.button_index == JOY_BUTTON_A:
			use()
			return true
		if event.button_index == JOY_BUTTON_B and panel_id != "":
			close_panel()
			return true
	return false


func _over_gui(point: Vector2) -> bool:
	return bar.get_global_rect().has_point(point) or upgrade_panel.visible and upgrade_panel.get_global_rect().has_point(point)


func _unhandled_input(event: InputEvent) -> void:
	if handle_input(event):
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible:
		_stick_directions.clear()
		return
	_time += delta
	if _menu_visible():
		info.visible = false
		upgrade_panel.visible = false
		selection_label.visible = false
		notice.visible = false
		_stick_directions.clear()
		return
	info.visible = true
	var now := Time.get_ticks_msec()
	for device: int in _stick_directions:
		var dir := int(_stick_directions[device])
		if dir != 0 and now >= int(_stick_repeat.get(device, 0)):
			navigate(dir)
			_stick_repeat[device] = now + 180
	notice.visible = now < deny_until
	if _last_art != art() or _last_progress != _progress_stamp():
		_last_art = art()
		refresh()
	scene.queue_redraw()


func paint() -> void:
	var s := _viewport_size()
	var whole := Rect2(hub_origin(), NATIVE_SIZE * hub_scale())
	scene.draw_rect(Rect2(Vector2.ZERO, s), Color("17131f"))
	var backdrop := _texture("hub_backdrop") if art() else null
	if backdrop != null:
		scene.draw_texture_rect(backdrop, whole, false)
	else:
		_fallback_backdrop(whole)
	_clouds()
	if art():
		_birds()
		for i in range(1, FLAGS.size()):
			_flag(i)
	var walked := not art()
	var highlight := hovered_id if hovered_id != "" else selected_id
	for entry: Dictionary in _draw_order:
		var id := str(entry.id)
		if not walked and entry.pos.y > WALK_FRONT:
			walked = true
			_walkers()
		var native := building_rect(id)
		var dest := Rect2(native_to_screen(native.position), native.size * hub_scale())
		var name := sprite_name(id)
		var texture := _texture(name) if art() else null
		if texture != null:
			scene.draw_texture_rect(texture, dest, false)
			if id == highlight:
				var edge := _rim(name)
				if edge != null:
					scene.draw_texture_rect(edge, dest.grow(hub_scale()), false)
		else:
			_fallback_building(entry, dest, id == highlight)
		if art() and not shut(id):
			_ambience(entry)


func _fallback_backdrop(rect: Rect2) -> void:
	scene.draw_rect(rect, Color("352b40"))
	scene.draw_rect(Rect2(native_to_screen(Vector2(0, 155)), Vector2(640, 245) * hub_scale()), Color("53553e"))
	var road := PackedVector2Array([native_to_screen(Vector2(120, 400)), native_to_screen(Vector2(640, 400)), native_to_screen(Vector2(489, 132)), native_to_screen(Vector2(470, 132))])
	scene.draw_colored_polygon(road, Color("77614a"))
	# 遠方城堡只是造景，永遠不加入 hit_test/nav。
	var castle := Rect2(native_to_screen(Vector2(460, 44)), Vector2(100, 93) * hub_scale())
	scene.draw_rect(castle, Color("252532"))
	for x in [456, 485, 518, 551]:
		scene.draw_rect(Rect2(native_to_screen(Vector2(x, 35)), Vector2(14, 104) * hub_scale()), Color("252532"))


func _fallback_building(entry: Dictionary, dest: Rect2, chosen: bool) -> void:
	var id := str(entry.id)
	var color: Color = BUILD_COLORS.get(id, Color("73695e"))
	if shut(id):
		color = color.darkened(0.45)
	if D.TOWN_BUILDS.has(id) and level(id) == 0:
		color = color.darkened(0.28)
	UI.panel(scene, dest.grow(-2.0), UI.BRIGHT if chosen else color.lightened(0.25), 1.0)
	scene.draw_rect(dest.grow(-6.0), color)
	var caption := id + (" Lv%d" % level(id) if D.TOWN_BUILDS.has(id) else "")
	UI.outlined(scene, dest.get_center() + Vector2(-dest.size.x * 0.5, 7.0), caption, UI.SMALL, UI.BRIGHT if chosen else UI.INK, HORIZONTAL_ALIGNMENT_CENTER, dest.size.x)
	if shut(id):
		scene.draw_line(dest.position + dest.size * Vector2(0.15, 0.3), dest.position + dest.size * Vector2(0.85, 0.75), Color("987349"), 6.0)
		scene.draw_line(dest.position + dest.size * Vector2(0.15, 0.75), dest.position + dest.size * Vector2(0.85, 0.3), Color("987349"), 6.0)


func _clouds() -> void:
	# 少量低對比雲，固定於遠景天空；不蓋住互動入口。
	for i in 3:
		var x := fmod(_time * 1.4 + float(i) * 238.0, 760.0) - 80.0
		var y := 34.0 + float(i % 2) * 24.0
		var color := Color(0.35, 0.27, 0.36, 0.09)
		for j in 4:
			var p := native_to_screen(Vector2(x + j * 16.0, y + sin(float(j)) * 4.0)).round()
			scene.draw_rect(Rect2(p, Vector2(28.0, 5.0 + float(j % 2) * 3.0) * hub_scale()), color)


func _ambience(entry: Dictionary) -> void:
	var id := str(entry.id)
	for k in WINDOWS.get(id, []).size():
		var pane: Rect2 = WINDOWS[id][k]
		var glow := 0.10 + 0.08 * sin(_time * 1.7 + float(k) * 2.1 + float(int(entry.nav)))
		scene.draw_rect(Rect2(native_to_screen(pane.position).round(), pane.size * hub_scale()), Color(1.0, 0.72, 0.30, glow))
	if id == "鐵匠鋪":
		_hearth()
	elif id == "城門":
		_flag(0)
	if not CHIMNEYS.has(id):
		return
	for i in 4:
		var age := fmod(_time * 0.12 + i / 4.0, 1.0)
		var drift := sin(age * 4.0 + float(i)) * 3.0 + age * 9.0
		var at := native_to_screen((CHIMNEYS[id] + Vector2(drift - 1.0, -age * 24.0)).round())
		var puff := 3.0 + floorf(age * 5.0)
		scene.draw_rect(Rect2(at, Vector2(puff, puff - 1.0) * hub_scale()), Color(0.80, 0.77, 0.82, 0.55 * (1.0 - age)))


# 爐膛裡的火: 疊在原圖的火上, 一格一格的火舌每秒換 8 次高度 (減少閃光時不動)
func _hearth() -> void:
	var beat := 0.0 if g.settings.get("calm", false) else floorf(_time * 8.0)
	for layer: Array in [[Color("e0701c"), 1.0], [Color("f7a52e"), 0.72], [Color("ffe07a"), 0.42]]:
		for i in 6:
			var tall := (6.0 + 5.0 * sin(float(i) * 0.63) + 3.0 * absf(sin(beat * 2.4 + float(i) * 1.9))) * float(layer[1])
			scene.draw_rect(Rect2(native_to_screen(HEARTH + Vector2(i * 2.0, -roundf(tall))), Vector2(2.0, roundf(tall)) * hub_scale()), layer[0])


# 旗子: 一直條一直條上下錯開, 離旗桿越遠擺越大
func _flag(i: int) -> void:
	var texture := _texture("hub_flag%d" % i)
	if texture == null:
		return
	var size := texture.get_size()
	for x in int(size.x):
		var sway := roundf(sin(_time * 4.0 + i * 1.7 - x * 0.5) * 0.08 * x)
		scene.draw_texture_rect_region(texture, Rect2(native_to_screen(FLAGS[i] + Vector2(x, sway)), Vector2(1.0, size.y) * hub_scale()), Rect2(x, 0, 1, size.y))


# 遠處的鳥: 三隻慢慢飛過天空, 拍幾下翅膀滑翔一下
func _birds() -> void:
	for i in 3:
		var t := _time + i * 1.3
		var x := fmod(t * 7.0 + 150.0 + i * 9.0, 760.0) - 60.0
		var at := Vector2(x, 102.0 - x * 0.12 + i * 7.0 + 5.0 * sin(t * 0.4)).round()  # 越飛越高, 從城堡上面過去
		var flap := roundf(sin(t * 7.0) * 2.0) if fmod(t, 5.0) < 3.0 else -1.0
		for side: float in [-1.0, 1.0]:
			for k in 4:
				var y := roundf(flap * k / 3.0) + (1.0 if k == 3 else 0.0)
				scene.draw_rect(Rect2(native_to_screen(at + Vector2(side * k, y)), Vector2.ONE * hub_scale()), Color("2a2028"))


# 誰在城裡走: 點名救回的人 (獵戶、藥師、老兵) 先, 再補到國民人數, 最多 WALKERS_MAX 個
func walker_names() -> Array:
	var names: Array = []
	for npc: String in g.progress.get("rescued", []):
		if Sprites.PEOPLE.has(npc):
			names.append(npc)
	var count := mini(WALKERS_MAX, maxi(names.size(), int(g.progress.get("citizens", 0))))
	var jobs: Dictionary = g.progress.get("jobs", {})  # 派了工的國民換成那份工作的人 (農夫、礦工、工匠、伐木工、採石工)
	for job: String in jobs:
		for k in int(jobs[job]):
			if names.size() < count and Sprites.PEOPLE.has(job):
				names.append(job)
	var i := 0
	while names.size() < count:
		names.append(TOWNSFOLK[i % TOWNSFOLK.size()])
		i += 1
	return names


# 第 i 個人現在在哪: 沿自己的路來回走, 兩端停 2 秒。回傳 [位置, 朝左, 走了多遠 (-1 = 停著)]
static func walker_at(i: int, time: float) -> Array:
	var path: Array = WALK_PATHS[i % WALK_PATHS.size()]
	var length := 0.0
	for k in path.size() - 1:
		length += (path[k] as Vector2).distance_to(path[k + 1])
	var rest := 2.0
	var cycle := (length / WALKER_SPEED + rest) * 2.0
	var t := fmod(time + float(i) * 7.3, cycle)
	var back := t >= cycle * 0.5
	var leg := fmod(t, cycle * 0.5)
	var moving := leg < length / WALKER_SPEED
	var d := minf(leg * WALKER_SPEED, length)
	if back:
		d = length - d
	var at: Vector2 = path[0]
	var left := false
	for k in path.size() - 1:
		var a: Vector2 = path[k]
		var b: Vector2 = path[k + 1]
		var seg := a.distance_to(b)
		if d <= seg or k == path.size() - 2:
			at = a.lerp(b, clampf(d / maxf(seg, 0.01), 0.0, 1.0))
			left = (b.x < a.x) != back
			break
		d -= seg
	return [at, left, leg * WALKER_SPEED if moving else -1.0]


func _walkers() -> void:
	var names := walker_names()
	var drawn: Array = []
	for i in names.size():
		var img: Dictionary = Sprites.pick(Sprites.PEOPLE, names[i])
		if img.is_empty():
			continue
		var w := walker_at(i, _time)
		drawn.append([w[0].y, img, w])
	drawn.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])  # 後面的人先畫
	for row: Array in drawn:
		var img: Dictionary = row[1]
		var w: Array = row[2]
		var walking: bool = w[2] >= 0.0
		var f := floori(w[2] / (2.2 * 8.0 / float(img.get("frames", 8)))) if walking else 0  # 每走 2.2 原生像素換一格 (8 格一步週期; 工人只有 4 格, 一格走 4.4)
		var size := Vector2(img.frame) * WALKER_SIZE * hub_scale() * clampf(remap(w[0].y, WALK_FAR, 330.0, 0.45, 1.0), 0.45, 1.0)
		var feet := native_to_screen(w[0])
		var bob := -roundf(absf(sin(w[2] * 0.7)) * hub_scale() * 0.5) if walking else 0.0
		var dest := Rect2((feet - Vector2(size.x * 0.5, size.y - bob)).round(), size)
		scene.draw_rect(Rect2(feet + Vector2(-size.x * 0.25, -hub_scale()), Vector2(size.x * 0.5, hub_scale() * 1.5)).abs(), Color(0.05, 0.05, 0.1, 0.28))  # 腳下的影子
		if w[1] != img.get("faces_left", false):
			dest = Rect2(dest.position + Vector2(size.x, 0.0), Vector2(-size.x, size.y))
		scene.draw_texture_rect_region(Sprites.textures[img.sheet], dest, Sprites.region(img, f))

