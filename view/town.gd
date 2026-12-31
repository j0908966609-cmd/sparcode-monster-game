extends CanvasLayer
# 王城一覽 (D-045): 固定全景、透明度點選；所有構圖資料讀 data.gd。
# 素材關閉或缺圖時仍沿用相同位置、按鍵與升級邏輯。

const D := preload("res://data.gd")
const Meta := preload("res://logic/meta.gd")
const UI := preload("res://view/ui.gd")
const Calendar := preload("res://logic/calendar.gd")
const SHADER := preload("res://view/town.gdshader")
const Sprites := preload("res://view/sprites.gd")
const Kit := preload("res://view/kit.gd")
const Room := preload("res://view/room.gd")
const Life := preload("res://view/town_life.gd")  # 居民、鳥、煙、水的位置和時間
const WINDOWS := {  # 亮著的窗 (原生座標), 燭光慢慢明暗
	"酒館": [Rect2(160, 245, 9, 8), Rect2(152, 265, 7, 7), Rect2(171, 264, 9, 9)],
	"收容所": [Rect2(216, 208, 7, 9), Rect2(298, 193, 6, 8)],
}
const COTTAGE_WINDOWS := [[Rect2(324, 167, 2, 5)], [Rect2(415, 172, 2, 4), Rect2(425, 172, 2, 4)], [Rect2(356, 179, 2, 5), Rect2(368, 178, 3, 5)], [Rect2(382, 192, 3, 6), Rect2(398, 193, 3, 4)]]  # 村子的窗, 順序同 Life.COTTAGES
const LIT := 1.0  # 加在透明度上的記號 (view/town.gdshader): 自己發光, 晚上不變暗
const PLAIN := 2.0  # 不受季節影響
const GRADES := {  # 傍晚的圖乘多少、顏色淡多少、太陽月亮照在邊緣的顏色和多亮、光從左 (-1) 還是右 (1) 來、兩邊差多少、霧、雲影
	"dawn": [Vector3(0.90, 0.90, 1.06), 0.22, Color(1.0, 0.82, 0.70, 0.55), 1.0, 0.14, 0.5, 0.0],
	"day": [Vector3(1.07, 1.15, 1.27), 0.0, Color(1.0, 0.98, 0.90, 0.35), 0.0, 0.0, 0.0, 0.30],
	"dusk": [Vector3.ONE, 0.0, Color(1.0, 0.72, 0.40, 0.45), -1.0, 0.10, 0.0, 0.0],
	"night": [Vector3(0.34, 0.43, 0.72), 0.45, Color(0.62, 0.74, 1.0, 0.60), 1.0, 0.10, 0.0, 0.0],
}
const DRIFT := [  # 春夏秋冬飄的東西: [幾片, 往下多快, 往旁邊多快, 顏色]
	[10, 9.0, 7.0, [Color("eebcc4"), Color("f5dcdc")]], [0, 1.0, 0.0, [Color.WHITE]], [16, 13.0, 11.0, [Color("c9772c"), Color("a84f28"), Color("d9a13c")]], [70, 15.0, 4.0, [Color("eef1f5"), Color("cfd6e2")]],
]
const WINTER_WATER := Color(0.42, 0.56, 0.72)  # 兩岸都是雪, 水要深才看得出是河
const HEARTH := Vector2(271, 344)  # 鐵匠鋪爐膛裡火的左下角
const FLAGS := [Vector2(43, 160), Vector2(474, 70), Vector2(527, 42), Vector2(564, 68)]  # 城門、城堡的旗子 (assets/town_hub/hub_flag0～3 的左上角)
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
var sky := Control.new()  # 天空 (在 scene 後面, 不受 town.gdshader 影響)
var scene := Control.new()
var date := Label.new()
var _paint := ShaderMaterial.new()
var info := Label.new()  # 保留 game/menu/tests 使用的介面；現在位於底列。
var selected_id := ""  # 鍵盤、手把選到的建築。沒有預設: 滑鼠指到哪棟就亮哪棟, 按方向鍵才開始選
var last_id := "城門"  # 上次去的那棟: 方向鍵從這裡開始
var hovered_id := ""
var panel_id := ""
var deny_until := 0
var deny_text := ""
var title := Label.new()
var lore := Label.new()
const CROWN := preload("res://assets/story/crown_progress.png")
var crown := Control.new()  # D-070 提議中: 拼到幾塊的王冠
var crown_note := Label.new()
var bar := Panel.new()
var nav_hint := Label.new()
var depart_button := Button.new()
var selection_label := Label.new()
var notice := Label.new()
var upgrade_panel := PanelContainer.new()
var panel_title := Label.new()
const HINT := "← →／A D／搖桿：選建築\nW／E／Enter／A：確定　Esc：選單"
const HINT_IN := "E／Enter／A：建造、升級\nEsc／B：返回"  # 開著升級面板時
const PANEL_WIDE := 508.0
var panel_view := Control.new()  # 這棟在王城裡的樣子 (照現在的等級)
var panel_level := HBoxContainer.new()  # 等級刻度
var panel_gives := VBoxContainer.new()  # 有什麼用: 現在 → 下一級
var panel_note := Label.new()  # 蓋了也沒用時提醒 (沒有人在這裡工作)
var upgrade_button := Button.new()
var close_button := Button.new()
var cost_row := HBoxContainer.new()  # 下一級要多少木頭、石頭 (圖示加數字, 不夠的標紅)
var purse := HBoxContainer.new()  # 底列最左邊的三個數字
var wallet := {}  # 底列的獸骨、木頭、石頭: 名字 -> 寫數字的 Label
var room := Room.new(self)  # 走進建築時換成室內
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
var _crew := [[], []]  # 城裡的人、每個人的工作 (進度變了才重排)


func _init(game: Node) -> void:
	g = game
	layer = 3
	visible = false


func _ready() -> void:
	scene.set_anchors_preset(Control.PRESET_FULL_RECT)
	scene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scene.theme = UI.theme()
	sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sky.draw.connect(paint_sky)
	add_child(sky)
	_paint.shader = SHADER
	scene.draw.connect(paint)
	scene.resized.connect(_layout)
	add_child(scene)
	scene.add_child(room)  # 最先加: 蓋住王城, 但在底列和升級面板下面
	for entry: Dictionary in D.TOWN_HUB_LAYOUT:
		_nav.append(entry)
		_draw_order.append(entry)
	_nav.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.nav) < int(b.nav))
	# layout 本身就是審閱過的遮擋順序（城牆最先、城門在酒館後），不可按 y 重排。

	_label(title, "王城", UI.HUGE, UI.GOLD)
	_label(lore, "失落的王國：派英雄跟著戰車出征，救回國民，重建王城。", UI.SMALL, UI.INK)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label(date, "", UI.TEXT, UI.BRIGHT)
	date.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for label: Label in [title, lore, date]:  # 白天的天空很亮, 字要有深色的邊
		label.add_theme_constant_override("outline_size", 6)
		label.add_theme_color_override("font_outline_color", Color("17131f"))
	date.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	title.minimum_size_changed.connect(title.reset_size)  # 切換語言時標題變寬或變窄 (框自己只會變大, 不會縮)
	title.resized.connect(_layout)
	lore.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crown.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crown.draw.connect(paint_crown)
	scene.add_child(crown)
	_label(crown_note, "", UI.SMALL, UI.GOLD)
	crown_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crown_note.add_theme_color_override("font_outline_color", UI.BG)
	crown_note.add_theme_constant_override("outline_size", 6)
	bar.add_theme_stylebox_override("panel", UI.flat(Color(UI.BG, 0.96), UI.BRONZE, 8.0))
	bar.mouse_filter = Control.MOUSE_FILTER_STOP
	scene.add_child(bar)
	_label(info, "", UI.SMALL, UI.INK, bar)
	purse.add_theme_constant_override("separation", 18)
	info.add_child(purse)  # 跟著 info 一起出現、收起來; 位置在 _fit_purse()
	for id: String in ["獸骨", "木頭", "石頭"]:
		var one := Kit.amount(id, 0, UI.TEXT)
		purse.add_child(one)
		wallet[id] = one.get_child(1)
	_label(nav_hint, HINT, UI.SMALL, UI.DIM, bar)
	_button(depart_button, "出征", func() -> void: activate_id("城門"), bar)
	UI.primary(depart_button)
	_label(selection_label, "", UI.TEXT, UI.BRIGHT)
	selection_label.add_theme_stylebox_override("normal", UI.flat(Color(UI.BG, 0.9), UI.GOLD, 6.0))
	selection_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	selection_label.visible = false
	selection_label.minimum_size_changed.connect(_update_selection_label)  # 名牌也是
	_label(notice, "", UI.SMALL, UI.BAD)
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_stylebox_override("normal", UI.flat(Color(UI.BG, 0.96), UI.BAD, 8.0))
	notice.visible = false

	upgrade_panel.add_theme_stylebox_override("panel", UI.flat(Color(UI.BG, 0.97), UI.BRONZE, 16.0))
	upgrade_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	scene.add_child(upgrade_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	upgrade_panel.add_child(column)
	_label(panel_title, "", UI.HEAD, UI.GOLD, column)
	panel_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(Kit.rule())
	panel_view.custom_minimum_size = Vector2(PANEL_WIDE, 176)
	panel_view.clip_contents = true
	panel_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_view.draw.connect(paint_view)
	column.add_child(panel_view)
	panel_level.add_theme_constant_override("separation", 14)
	panel_level.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(panel_level)
	panel_gives.add_theme_constant_override("separation", 6)
	column.add_child(panel_gives)
	_label(panel_note, "", UI.SMALL, UI.DUSK, column)
	panel_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cost_row.add_theme_constant_override("separation", 28)
	cost_row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(cost_row)
	var buttons := Kit.hbox(14)
	column.add_child(buttons)
	_button(close_button, "返回", close_panel, buttons)
	close_button.custom_minimum_size = Vector2(150, 48)
	_button(upgrade_button, "建造", upgrade_selected, buttons)
	upgrade_button.custom_minimum_size.y = 48
	upgrade_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
	lore.size = Vector2(maxf(100.0, s.x - lore.position.x - 340.0), 40)
	date.position = Vector2(s.x - 324.0, 22)
	date.size = Vector2(300, 40)
	crown.position = Vector2(22, 58)
	crown_note.position = Vector2(104, 90)
	var bh := 50.0
	bar.position = Vector2(0, s.y - bh)
	bar.size = Vector2(s.x, bh)
	_fit_purse()
	info.add_theme_font_size_override("font_size", 16)
	depart_button.position = Vector2(s.x * 0.5 - 88.0, 5)
	depart_button.size = Vector2(176, 40)
	nav_hint.position = Vector2(s.x * 0.5 + 112.0, 5)
	nav_hint.size = Vector2(maxf(100.0, s.x * 0.5 - 126.0), 42)
	nav_hint.add_theme_font_size_override("font_size", 16)
	_place_panel()
	notice.position = Vector2(20, bar.position.y - 48.0)
	notice.size = Vector2(s.x - 40.0, 42.0)
	_update_selection_label()
	scene.queue_redraw()


# 升級面板: 放在屋子正中間那面空牆 (底列以上的範圍置中)
func _place_panel() -> void:
	upgrade_panel.reset_size()
	var s := _viewport_size()
	upgrade_panel.position = ((Vector2(s.x, bar.position.y) - upgrade_panel.size) / 2.0).round()


# 面板上面那格: 從王城的圖裡裁這棟和它周圍, 蓋好升級當場就看得到新的樣子
func paint_view() -> void:
	if entry_for(panel_id).is_empty():
		return
	var rect := Rect2(Vector2.ZERO, panel_view.size)
	panel_view.draw_rect(rect, UI.WELL)
	var land := _texture("hub_land") if art() else null
	if land != null:
		var k := 2.0
		var mine := drawn_rect(panel_id)
		var see := rect.size / k
		var from := (mine.get_center() - see / 2.0).round().clamp(Vector2.ZERO, NATIVE_SIZE - see)
		var src := Rect2(from, see)
		for pic: String in ["hub_backdrop", "hub_land"]:
			var tex := _texture(pic)
			if tex != null:
				panel_view.draw_texture_rect_region(tex, rect, src)
		for entry: Dictionary in _draw_order:
			var tex := _texture(sprite_name(entry.id))
			var at := building_rect(entry.id)
			if tex != null and at.intersects(src):
				panel_view.draw_texture_rect(tex, Rect2((at.position - from) * k, at.size * k), false, Color.WHITE if entry.id == panel_id else Color(0.62, 0.58, 0.66))
	else:
		UI.label(panel_view, Vector2(0, rect.size.y / 2.0 + 10.0), panel_id, UI.HEAD, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x)
	UI.frame(panel_view, rect, UI.BRONZE, 2.0)


# 底列: 圖示和數字在左, 幾位國民、幾人玩接在右邊 (數字變長就往右讓)
func _fit_purse() -> void:
	purse.reset_size()
	var wide := purse.get_combined_minimum_size()
	info.position = Vector2(20.0 + wide.x + 24.0, 4)
	purse.position = Vector2(-wide.x - 24.0, roundf(21.0 - wide.y / 2.0))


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


# 現在這一級的圖真的有畫東西的範圍 (每一級共用的框比較大)
func drawn_rect(id: String) -> Rect2:
	var rect := building_rect(id)
	var pic := sprite_name(id)
	if not art() or _texture(pic) == null:
		return rect
	var used := Rect2(_images[pic].get_used_rect())
	var k := rect.size / Vector2(_images[pic].get_size())
	return Rect2(rect.position + used.position * k, used.size * k)


# 這棟的門口在螢幕上哪裡 (比建築底部高 16 個原生像素)
func door(id: String) -> Vector2:
	var box := building_rect(id)
	return native_to_screen(Vector2(box.get_center().x, box.end.y - 16.0))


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
	return g.main_menu != null and g.main_menu.visible or g.lab != null and g.lab.opened()


func art() -> bool:
	return bool(g.settings.get("sprites", true))


func open() -> void:
	visible = true
	room.reset()
	close_panel()
	selected_id = ""
	hovered_id = ""
	refresh()


func refresh() -> void:
	var p: Dictionary = g.progress
	info.text = "救回國民 %d 位\n%d 人玩（F2 更換）" % [p.get("citizens", 0), g.players]
	for pair: Array in [["獸骨", "bones"], ["木頭", "wood"], ["石頭", "stone"]]:
		wallet[pair[0]].text = str(p.get(pair[1], 0))
	_fit_purse()
	info.visible = not _menu_visible()
	var got := Meta.shards(p).size()
	crown_note.text = "黑潮退了，其他地方還有人等著被救" if Meta.ended(p) else "王冠拼好了：遠征路線的盡頭是舊王座" if got == D.BOSSES.size() else "王冠碎片 %d／%d：每條遠征路線的頭目都守著一塊" % [got, D.BOSSES.size()]
	crown.queue_redraw()
	_last_progress = _progress_stamp()
	var names := walker_names()
	_crew = [names, Life.assign(names, _built())]
	_update_panel()
	_update_selection_label()
	scene.queue_redraw()


# 墊子上的王冠: 拿回幾塊就拼起幾塊 (沙子軒 #420 的圖)
func paint_crown() -> void:
	crown.draw_texture_rect_region(CROWN, Rect2(0, 0, 72, 76), Rect2(72 * Meta.shards(g.progress).size(), 0, 72, 76))


func _progress_stamp() -> String:
	# 只追蹤王城介面會顯示的資料；避免每幀重建 Label 及 StyleBox。
	return str([g.progress.get("bones", 0), g.progress.get("wood", 0), g.progress.get("stone", 0), g.progress.get("citizens", 0), g.progress.get("build", {}), g.progress.get("rescued", []), g.progress.get("jobs", {}), g.progress.get("codex", {}).get("slain", {}).size(), g.players])


func select(id: String) -> void:
	if entry_for(id).is_empty():
		return
	close_panel()
	selected_id = id
	last_id = id
	hovered_id = ""
	_update_selection_label()
	scene.queue_redraw()


func navigate(direction: int) -> void:
	if _nav.is_empty() or panel_id != "":  # 在屋子裡: 左右鍵不會走到別棟
		return
	var from := shown()
	if from == "":  # 還沒選: 第一下先亮上次去的那棟
		select(last_id)
		return
	var index := -1
	for i in _nav.size():
		if _nav[i].id == from:
			index = i
	select(str(_nav[posmod(index + direction, _nav.size())].id))


func near() -> String:
	return shown()


# 現在亮著的是哪棟: 滑鼠指著的, 不然是鍵盤、手把選的; 都沒有是 ""
func shown() -> String:
	return hovered_id if hovered_id != "" else selected_id


# 鍵盤與手把的確定：先開面板，再按一次才建造／升級。
func use() -> void:
	if panel_id != "":
		upgrade_selected()
	elif shown() == "":  # 還沒選就按確定: 先亮上次去的那棟, 不直接進去
		select(last_id)
	else:
		activate_id(shown())


func activate_id(id: String) -> void:
	if entry_for(id).is_empty():
		return
	last_id = id
	selected_id = ""  # 走出來時不留著選取
	hovered_id = ""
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
	var top: int = D.TOWN_BUILDS[panel_id].cost.size()
	for row: Container in [panel_level, panel_gives]:
		for old in row.get_children():
			row.remove_child(old)
			old.queue_free()
	panel_level.add_child(Kit.text("還沒蓋" if lv == 0 else "Lv%d" % lv, UI.TEXT, UI.DIM if lv == 0 else UI.BRIGHT))
	panel_level.add_child(Kit.pips(lv, top))
	var now := Meta.build_gives(g.progress, panel_id, lv)
	var then := Meta.build_gives(g.progress, panel_id, lv + 1)
	for i in now.size():
		panel_gives.add_child(_gives(now[i][0], now[i][1], "" if costs.is_empty() else then[i][1]))
	var job: String = {"伐木場": "伐木工", "採石場": "採石工"}.get(panel_id, "")
	panel_note.text = "還沒有人在這裡工作，到收容所派%s來" % job
	panel_note.visible = job != "" and int(g.progress.get("jobs", {}).get(job, 0)) == 0
	panel_view.queue_redraw()
	var affordable := not costs.is_empty() and int(g.progress.get("wood", 0)) >= int(costs[0]) and int(g.progress.get("stone", 0)) >= int(costs[1])
	for old in cost_row.get_children():
		cost_row.remove_child(old)
		old.queue_free()
	for i in costs.size():
		if costs[i] > 0:
			var have := int(g.progress.get(["wood", "stone"][i], 0))
			var one := Kit.amount(["木頭", "石頭"][i], costs[i], UI.HEAD, UI.INK if have >= costs[i] else Kit.RED)
			if have < costs[i]:
				var lack := Kit.text("還差 %d" % [costs[i] - have], UI.SMALL, Kit.RED)
				lack.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				one.add_child(lack)
			cost_row.add_child(one)
	cost_row.visible = not costs.is_empty()
	upgrade_button.text = "已滿級" if costs.is_empty() else "建造" if lv == 0 else "升級到 Lv%d" % [lv + 1]
	# 真正停用按鈕；handle_input 另外接住對灰色按鈕的點擊，仍播放拒絕音效。
	upgrade_button.disabled = not affordable
	upgrade_button.set_meta("unaffordable", not affordable)
	upgrade_button.add_theme_stylebox_override("normal", UI.flat(Color("3d2c1c") if affordable else Color("24212a"), UI.GOLD if affordable else Color("4d4751"), 10.0, true))
	upgrade_button.add_theme_color_override("font_color", UI.BRIGHT if affordable else Color("85808c"))
	upgrade_button.add_theme_color_override("font_hover_color", UI.BRIGHT if affordable else Color("a49ba8"))
	upgrade_button.tooltip_text = "" if affordable else "已達最高等級" if costs.is_empty() else "木頭或石頭不足"
	# 清掉長說明留下的舊高度，Container 下一次 layout 會取新的最小高度。
	_place_panel()


# 面板的一行: 左邊名稱, 右邊「現在 → 下一級」(變好的標綠; 滿級只寫現在)
func _gives(what: String, now: String, then: String) -> Control:
	var made := Kit.card(PANEL_WIDE)
	(made[0] as Control).add_theme_stylebox_override("panel", Kit.box(Kit.CARD, Kit.EDGE, 6.0))
	var name := Kit.text(what, UI.SMALL)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	made[1].add_child(name)
	made[1].add_child(Kit.text(now, UI.TEXT, UI.BRIGHT if then == "" else UI.INK))
	if then != "" and then != now:
		made[1].add_child(Kit.text("→", UI.TEXT, UI.DIM))
		made[1].add_child(Kit.text(then, UI.TEXT, UI.GOOD))
	return made[0]


func _update_selection_label() -> void:
	var id := shown()
	selection_label.visible = visible and not _menu_visible() and panel_id == "" and id != "" and not entry_for(id).is_empty()
	if not selection_label.visible:
		return
	selection_label.text = id + ("　Lv%d" % level(id) if D.TOWN_BUILDS.has(id) else "") + ("（尚未開放）" if shut(id) else "")
	selection_label.reset_size()
	var rect := drawn_rect(id)  # 名字放在現在這一級的圖上面, 不是每一級共用的那個大框
	var at := native_to_screen(Vector2(rect.position.x + rect.size.x * 0.5, rect.position.y))
	var s := _viewport_size()
	selection_label.position = Vector2(clampf(at.x - selection_label.size.x * 0.5, 12.0, maxf(12.0, s.x - selection_label.size.x - 12.0)), maxf(68.0, at.y - 38.0))


# game._input 先呼叫；true 代表已使用，需 set_input_as_handled()。
# Esc／F2／Start 留給 game.gd；GUI 面板與底列的滑鼠事件留給 Godot Button。
func handle_input(event: InputEvent) -> bool:
	if not visible or _menu_visible():
		return false
	if panel_id != "" and room.visible and event is InputEventMouse:  # 在屋子裡: 點面板外面就是走出去, 不會點到後面看不到的建築
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and not _over_gui(event.position):
			close_panel()
			return true
		if event is InputEventMouseMotion:
			hovered_id = ""
			return false
	if event is InputEventMouseMotion:
		var over_ui := _over_gui(event.position)
		hovered_id = "" if over_ui else hit_test(event.position)
		if event.relative != Vector2.ZERO:  # 滑鼠動了就聽滑鼠的
			selected_id = ""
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
			if code in [KEY_W, KEY_UP] and panel_id != "":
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
	var before := floori(clock() * 24.0)
	g.progress.clock = clock() + delta / Calendar.DAY_SECONDS
	if floori(clock() * 24.0) != before:  # 王城每過一小時存一次, 直接關掉遊戲也記得日期
		g.save_progress()
	date.text = "%s季　第 %d 天　%s" % [Calendar.SEASONS[Calendar.season(clock())], Calendar.day(clock()), Calendar.part(clock())]
	room.step(delta)
	nav_hint.text = HINT if panel_id == "" else HINT_IN
	bar.visible = not _menu_visible()  # 開著選單時收起來, 不要從選單後面透出來
	for part: Control in [title, lore, date, crown, crown_note]:  # 這幾個在屋子裡也不要: 進去時先淡掉, 走出來再浮出來
		part.modulate.a = smoothstep(0.35, 0.0, room.t)
		part.visible = part.modulate.a > 0.0 and (room.visible or not _menu_visible() and panel_id == "")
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
	if room.t < 1.0:  # 完全在屋子裡時, 外面看不到就不用重畫
		sky.queue_redraw()
		scene.queue_redraw()


func clock() -> float:
	return g.progress.get("clock", Calendar.START)


# 天空: 四張同一片雲、不同顏色的圖, 慢慢換過去
func paint_sky() -> void:
	sky.draw_rect(Rect2(Vector2.ZERO, _viewport_size()), Color("17131f"))
	if not art():
		return
	var now := Calendar.light(clock())
	for k in 2:
		if now[0] == now[1] and k == 1 or k == 1 and now[2] <= 0.0:
			break
		var pic := _texture("hub_backdrop" if now[k] == "dusk" else "hub_sky_" + now[k])
		if pic != null:
			var size := Vector2(640, 150)
			sky.draw_texture_rect_region(pic, Rect2(hub_origin(), size * hub_scale()), Rect2(Vector2.ZERO, size), Color(1, 1, 1, 1.0 if k == 0 else now[2]))


# 這一刻的光: 顏色、季節、哪些燈亮著
func _light() -> void:
	scene.material = _paint if art() else null
	var now := Calendar.light(clock())
	var a: Array = GRADES[now[0]]
	var b: Array = GRADES[now[1]]
	_paint.set_shader_parameter("origin", hub_origin())
	_paint.set_shader_parameter("zoom", hub_scale())
	_paint.set_shader_parameter("gain", (a[0] as Vector3).lerp(b[0], now[2]))
	_paint.set_shader_parameter("fade", lerpf(a[1], b[1], now[2]))
	_paint.set_shader_parameter("beam", (a[2] as Color).lerp(b[2], now[2]))
	_paint.set_shader_parameter("beam_side", Vector2(roundf(lerpf(a[3], b[3], now[2])), -1.0))
	_paint.set_shader_parameter("slant", lerpf(a[4] * absf(a[3]), b[4] * absf(b[3]), now[2]) if a[3] == b[3] or a[3] * b[3] == 0.0 else absf(1.0 - 2.0 * now[2]) * (a[4] if now[2] < 0.5 else b[4]))
	_paint.set_shader_parameter("mist", lerpf(a[5], b[5], now[2]))
	_paint.set_shader_parameter("shade", lerpf(a[6], b[6], now[2]))
	_paint.set_shader_parameter("drift", _beat() * 1.5)
	_paint.set_shader_parameter("dark", Calendar.dark(clock()))
	_paint.set_shader_parameter("season", Calendar.season(clock()))
	var lamps := PackedVector4Array([Vector4(292, 356, 46, 1.0 if forge() else 0.3), Vector4(98, 296, 34, 0.75), Vector4(516, 132, 30, 0.6)])  # 爐子、城門、城堡門口
	if lit():
		lamps.append_array([Vector4(164, 270, 40, 0.9), Vector4(214, 290, 36, 0.95), Vector4(282, 262, 26, 0.6)])  # 酒館的窗、門口、攤子
		if not shut("收容所"):
			lamps.append_array([Vector4(220, 216, 24, 0.7), Vector4(300, 200, 24, 0.7)])
		for i in COTTAGE_WINDOWS.size():
			if _lived_in(i):
				lamps.append(Vector4(COTTAGE_WINDOWS[i][0].position.x + 2.0, COTTAGE_WINDOWS[i][0].position.y + 8.0, 22, 0.7))
	_paint.set_shader_parameter("lamp_count", lamps.size())
	lamps.resize(16)
	_paint.set_shader_parameter("lamps", lamps)


func lit() -> bool:  # 窗裡有沒有點燈: 傍晚點, 睡覺前熄
	var h := Calendar.hour(clock())
	return h >= 16.0 and h < 23.2 or h >= 5.0 and h < 7.0


func forge() -> bool:  # 鐵匠在打鐵
	var h := Calendar.hour(clock())
	return h >= 6.5 and h < 18.5


func _lived_in(i: int) -> bool:
	return int(g.progress.get("citizens", 0)) >= (i + 1) * 2


func paint() -> void:
	_light()
	var whole := Rect2(hub_origin(), NATIVE_SIZE * hub_scale())
	var backdrop := _texture("hub_land") if art() else null
	if backdrop != null:
		scene.draw_texture_rect(backdrop, whole, false)
	else:
		_fallback_backdrop(whole)
	var folk: Array = []
	if art():
		_strip("hub_water", int(_beat() * 9.0) % 24, Vector2(208, 224), Vector2(420, 176), false, WINTER_WATER if Calendar.season(clock()) == 3 else Color.WHITE)
		for i in Life.COTTAGES.size():
			if _lived_in(i):
				_smoke(Life.COTTAGES[i], false, i)
				for pane: Rect2 in COTTAGE_WINDOWS[i] if lit() else []:
					scene.draw_rect(Rect2(native_to_screen(pane.position), pane.size * hub_scale()), Color(0.95, 0.66, 0.28, LIT + 0.9))
		for i in range(1, FLAGS.size()):
			_flag(i)
		folk = _folk()
	var highlight := shown()
	_walkers(folk, 0)
	for k in _draw_order.size():
		var entry: Dictionary = _draw_order[k]
		var id := str(entry.id)
		var native := building_rect(id)
		var dest := Rect2(native_to_screen(native.position), native.size * hub_scale())
		var name := sprite_name(id)
		var texture := _texture(name) if art() else null
		if texture != null:
			scene.draw_texture_rect(texture, dest, false)
			if id == highlight:
				var edge := _rim(name)
				if edge != null:
					scene.draw_texture_rect(edge, dest.grow(hub_scale()), false, Color(1, 1, 1, LIT + 1.0))
		else:
			_fallback_building(entry, dest, id == highlight)
		if art() and not shut(id):
			_ambience(entry)
		_walkers(folk, k + 1)
	for bird: Array in Life.birds(_time, _calm()) if art() and Calendar.dark(clock()) < 0.5 else []:
		var cell := Vector2(7, 7) if bird[1] == "hub_bird_perch" else Vector2(7, 6) if bird[1] == "hub_bird_small" else Vector2(13, 10)
		_strip(bird[1], bird[2], cell, (bird[0] - cell / 2.0).round(), bird[3])
	if art():
		_drift()


# 飄的東西: 春天花瓣、秋天落葉、冬天雪。每片自己的快慢和路線 (減少閃光時不動)
func _drift() -> void:
	var kind: Array = DRIFT[Calendar.season(clock())]
	for i: int in kind[0]:
		var seed := fposmod(float(i) * 0.61803, 1.0)
		var t := _beat() * (0.7 + 0.6 * fposmod(seed * 7.3, 1.0)) + seed * 400.0
		var p := Vector2(fposmod(seed * 9173.0 + t * kind[2] + 6.0 * sin(t * 0.8 + seed * 30.0), 640.0), fposmod(seed * 5381.0 + t * kind[1], 372.0))
		scene.draw_rect(Rect2(native_to_screen(p.floor()), Vector2(2.0 if i % 4 == 0 else 1.0, 1.0) * hub_scale()), Color(kind[3][i % kind[3].size()], PLAIN + 0.9))


func _calm() -> bool:
	return bool(g.settings.get("calm", false))


# 動畫用的時間 (減少閃光: 停在第 0 秒)
func _beat() -> float:
	return 0.0 if _calm() else _time


# 一格一格排好的圖 (make_life.py), 畫第 frame 格, 左上角在底圖的 at
func _strip(name: String, frame: int, cell: Vector2, at: Vector2, flip := false, tint := Color.WHITE) -> void:
	var texture := _texture(name)
	if texture == null:
		return
	var across := int(texture.get_width() / cell.x)
	var dest := Rect2(native_to_screen(at), cell * hub_scale())
	if flip:
		dest.size.x = -dest.size.x  # 負的寬 = 左右翻面, 位置不變
	tint.a += PLAIN
	scene.draw_texture_rect_region(texture, dest, Rect2(Vector2(frame % across, frame / across) * cell, cell), tint)


func _smoke(mouth: Vector2, big: bool, i: int) -> void:
	var cell := Life.SMOKE_BIG if big else Life.SMOKE_SMALL
	_strip("hub_smoke_big" if big else "hub_smoke_small", int(_beat() * 8.0 + i * 17) % Life.SMOKE_FRAMES, cell, mouth - Vector2(6, cell.y))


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


func _ambience(entry: Dictionary) -> void:
	var id := str(entry.id)
	for k in WINDOWS.get(id, []).size():
		var pane: Rect2 = WINDOWS[id][k]
		if not lit():  # 圖上的窗畫成亮的, 白天和睡覺後蓋暗
			scene.draw_rect(Rect2(native_to_screen(pane.position).round(), pane.size * hub_scale()), Color(0.11, 0.12, 0.17, PLAIN + 0.78))
			continue
		var glow := 0.10 + 0.08 * sin(_beat() * 1.7 + float(k) * 2.1 + float(int(entry.nav)))
		scene.draw_rect(Rect2(native_to_screen(pane.position).round(), pane.size * hub_scale()), Color(1.0, 0.72, 0.30, LIT + glow))
	if id == "鐵匠鋪":
		_hearth()
	elif id == "城門":
		_flag(0)
	elif id == "伐木場" and level(id) == int(entry.levels) - 1:  # 滿級才有水車
		_strip("hub_wheel", int(_beat() * 8.0) % 8, Vector2(90, 60), Vector2(530, 186))
		if Calendar.season(clock()) == 3:
			_strip("hub_wheel_water", int(_beat() * 8.0) % 8, Vector2(90, 60), Vector2(530, 186), false, WINTER_WATER)
	for pot: Array in Life.CHIMNEYS.get(id, []):
		var lv: int = 1 if id == "收容所" else level(id)
		if lv >= pot[2] and lv <= pot[3]:
			_smoke(pot[0], pot[1], int(pot[0].x))
	if Life.LADDERS.has(id):
		var ladder: Rect2 = Life.LADDERS[id]
		var texture := _texture("hub_ladder")
		if texture != null:
			scene.draw_texture_rect_region(texture, Rect2(native_to_screen(ladder.position), ladder.size * hub_scale()), Rect2(Vector2.ZERO, ladder.size))


# 爐膛裡的火: 疊在原圖的火上, 一格一格的火舌每秒換 8 次高度 (減少閃光時不動)
func _hearth() -> void:
	var beat := 0.0 if g.settings.get("calm", false) else floorf(_time * 8.0)
	var big := 1.0 if forge() else 0.45  # 收工後剩一點炭火
	for layer: Array in [[Color("e0701c"), 1.0], [Color("f7a52e"), 0.72], [Color("ffe07a"), 0.42]]:
		for i in 6:
			var tall := (6.0 + 5.0 * sin(float(i) * 0.63) + 3.0 * absf(sin(beat * 2.4 + float(i) * 1.9))) * float(layer[1]) * big
			scene.draw_rect(Rect2(native_to_screen(HEARTH + Vector2(i * 2.0, -roundf(tall))), Vector2(2.0, roundf(tall)) * hub_scale()), Color(layer[0], LIT + 1.0))


# 旗子: 一直條一直條上下錯開, 離旗桿越遠擺越大
func _flag(i: int) -> void:
	var texture := _texture("hub_flag%d" % i)
	if texture == null:
		return
	var size := texture.get_size()
	for x in int(size.x):
		var sway := roundf(sin(_beat() * 4.0 + i * 1.7 - x * 0.5) * 0.08 * x)
		scene.draw_texture_rect_region(texture, Rect2(native_to_screen(FLAGS[i] + Vector2(x, sway)), Vector2(1.0, size.y) * hub_scale()), Rect2(x, 0, 1, size.y))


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


# 建築 -> 等級; 收容所開放算 1 級
func _built() -> Dictionary:
	var out := {"收容所": 0 if shut("收容所") else 1}
	for id: String in D.TOWN_BUILDS:
		out[id] = level(id)
	return out


# 每個人現在的樣子, 加上 slot: 畫在第幾棟之後 (0 = 全部建築之前), 遠的先畫
func _folk() -> Array:
	var names: Array = _crew[0]
	var days: Array = _crew[1]
	var out: Array = []
	for i in names.size():
		var one := Life.at(days[i], fposmod(clock(), 1.0) * Calendar.DAY_SECONDS, _calm())
		if one.hidden:
			continue
		one.row = Life.ROLES.get(names[i], 0) + (1 if names[i] == "國民" and i % 2 == 1 else 0)
		one.slot = 0
		for k in _draw_order.size():
			var id: String = _draw_order[k].id
			if one.on != "":
				if id == one.on and id != "城牆":  # 城牆上的人在垛口後面, 要在牆之前畫
					one.slot = k + 1
			elif one.depth >= Life.FRONT[id] and building_rect(id).grow(12.0).has_point(one.pos):
				one.slot = k + 1
		out.append(one)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.depth < b.depth)
	return out


func _walkers(folk: Array, slot: int) -> void:
	for one: Dictionary in folk:
		if one.slot != slot:
			continue
		var tall: int = Life.SIZES[one.size]
		var cell := Vector2(tall * 2 + 8, tall * 2 + 6)
		if not one.climbing and one.on != "城牆":  # 腳下的影子
			var half := roundf(tall * 0.27)
			for row: Array in [[0.0, half], [1.0, half - 1.0]]:
				scene.draw_rect(Rect2(native_to_screen(one.pos + Vector2(-row[1], row[0] - 1.0)), Vector2(row[1] * 2.0, 1.0) * hub_scale()), Color(0.05, 0.05, 0.1, 0.28))
		_strip("hub_folk%d" % one.size, one.row * Life.FRAMES + one.frame, cell, one.pos - Vector2(cell.x / 2.0, cell.y - 3.0), one.left)
		if one.cover != "":
			_strip(one.cover, 0, _texture(one.cover).get_size() if _texture(one.cover) != null else Vector2.ONE, Life.COVERS[one.cover])
