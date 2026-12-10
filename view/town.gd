extends CanvasLayer
# 城鎮：局外養成的獨立畫面。一張固定的全景圖, 點建築進各自的選單 (D-018 提議中)
# 遊戲一打開就在這裡。酒館 = 永久強化, 鐵匠鋪 = 解鎖武器, 城門 = 問要不要出城, 收容所先標「尚未開放」

const D := preload("res://data.gd")

# 名稱, 位置 (畫面寬度的比例), 牆色, 說明 (空字串 = 已開放)
const BUILDINGS := [
	["城門", 0.14, Color("6b5a48"), ""],
	["酒館", 0.38, Color("8a5a3a"), ""],
	["鐵匠鋪", 0.62, Color("5a5f6b"), ""],
	["收容所", 0.86, Color("5e6b4a"), "尚未開放：在野外救回第一個人之後開放"],
]
const SIZE := Vector2(190, 150)

var g: Node  # game.gd
var scene := Control.new()
var bones := Label.new()
var doors: Array[Button] = []


func _init(game: Node) -> void:
	g = game
	layer = 3
	visible = false


func _ready() -> void:
	scene.set_anchors_preset(Control.PRESET_FULL_RECT)
	scene.draw.connect(paint)
	scene.resized.connect(place)
	add_child(scene)

	var title := Label.new()
	title.text = "王城"  # D-020 提議中: 失落的王國
	var lore := Label.new()
	lore.text = "失落的王國：黑潮吞沒了大地，國民流落四方。國王派英雄跟著巨獸出征，把國民一個個帶回來。"
	lore.add_theme_font_size_override("font_size", 16)
	lore.add_theme_color_override("font_color", Color("b8b0c8"))
	lore.position = Vector2(120, 30)
	scene.add_child(lore)
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color("e0a84e"))
	title.position = Vector2(24, 16)
	scene.add_child(title)
	bones.add_theme_font_size_override("font_size", 22)
	bones.add_theme_color_override("font_color", Color("f4ecd8"))
	bones.position = Vector2(26, 66)
	scene.add_child(bones)
	var tip := Label.new()
	tip.text = "點建築進去　Esc 選單（說明、設定、離開）　手把：十字鍵選、A 進去、Start 選單"
	tip.add_theme_font_size_override("font_size", 16)
	tip.add_theme_color_override("font_color", Color("f4ecd8"))
	tip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 20)
	tip.grow_vertical = Control.GROW_DIRECTION_BEGIN
	scene.add_child(tip)

	for b in BUILDINGS:
		var door := Button.new()
		door.text = b[0]
		door.add_theme_font_size_override("font_size", 20)
		door.custom_minimum_size = Vector2(150, 42)
		door.pressed.connect(enter.bind(b[0]))
		scene.add_child(door)
		doors.append(door)


func enter(id: String) -> void:
	bones.visible = false  # 選單視窗會蓋到左上的資訊, 回城鎮時 refresh() 再打開
	g.main_menu.visible = true
	g.main_menu.show_page({"城門": "gate", "酒館": "shop", "鐵匠鋪": "smith", "收容所": "shelter"}[id])


func open() -> void:
	visible = true
	place()
	refresh()
	doors[0].grab_focus()


func refresh() -> void:
	bones.visible = true
	bones.text = "獸骨 %d" % g.progress.bones + ("　威脅等級 %d" % g.progress.threat if g.progress.threat > 0 else "") + "\n人數：%d 人（按 F2 切換 1～4 人；1P 用 WASD，2P 用方向鍵，手把先給 3P、4P）\n%s" % [g.players, g.pad_text()]
	if not g.progress.rescued.is_empty():  # D-018 提議中: 救回的人
		bones.text += "\n收容所住著：" + "、".join(PackedStringArray(g.progress.rescued))
	if g.progress.citizens > 0:  # D-020 提議中
		bones.text += "\n國民 %d 位（農夫 %d、礦工 %d、工匠 %d）" % [g.progress.citizens, g.progress.jobs.get("農夫", 0), g.progress.jobs.get("礦工", 0), g.progress.jobs.get("工匠", 0)]
	for i in BUILDINGS.size():
		doors[i].disabled = shut(BUILDINGS[i])
		doors[i].tooltip_text = BUILDINGS[i][3] if doors[i].disabled else ""
	scene.queue_redraw()


# 這棟建築還沒開放嗎。收容所 (D-018 提議中) 救回第一個人之後開放
func shut(b: Array) -> bool:
	if b[0] == "收容所":
		return g.progress.rescued.is_empty()
	return b[3] != ""


func ground_y() -> float:
	return scene.size.y * 0.72


func place() -> void:
	for i in doors.size():
		var x: float = scene.size.x * BUILDINGS[i][1]
		doors[i].position = Vector2(x - 75, ground_y() + 16)


func paint() -> void:
	var s := scene.size
	var font := ThemeDB.fallback_font
	scene.draw_rect(Rect2(Vector2.ZERO, s), Color("2b2540"))  # 天空
	scene.draw_rect(Rect2(0, s.y * 0.45, s.x, s.y * 0.3), Color("3a3352"))  # 遠山
	scene.draw_rect(Rect2(0, ground_y(), s.x, s.y - ground_y()), Color("4d5e38"))  # 地面
	for b in BUILDINGS:
		var locked: bool = shut(b)
		var wall: Color = b[2].darkened(0.45) if locked else b[2]
		var base := Vector2(s.x * b[1], ground_y())
		var body := Rect2(base - Vector2(SIZE.x / 2, SIZE.y), SIZE)
		scene.draw_rect(body, wall)
		scene.draw_colored_polygon(PackedVector2Array([
			body.position + Vector2(-16, 0), body.position + Vector2(SIZE.x / 2, -70), body.position + Vector2(SIZE.x + 16, 0)]),
			Color("3a2a22").darkened(0.3 if locked else 0.0))
		scene.draw_rect(Rect2(base + Vector2(-22, -64), Vector2(44, 64)), Color("1d1626"))  # 門
		if not locked:
			scene.draw_rect(Rect2(base + Vector2(-70, -110), Vector2(30, 26)), Color("ffd27a"))  # 亮著的窗
			scene.draw_rect(Rect2(base + Vector2(40, -110), Vector2(30, 26)), Color("ffd27a"))
		else:
			scene.draw_string(font, base + Vector2(-SIZE.x / 2, -SIZE.y - 80), "尚未開放", HORIZONTAL_ALIGNMENT_CENTER, SIZE.x, 16, Color("b8b0c8"))
