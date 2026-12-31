extends Control
# 城堡裡的王座廳 (D-077 提議中): 選單 throne 那一頁的背景, 左下角是國王說的話。字從 logic/story.gd 來

const UI := preload("res://view/ui.gd")
const Story := preload("res://logic/story.gd")
const HALL := preload("res://assets/story/throne_hall.png")  # assets/story/make_throne.py

var who := Label.new()
var said := Label.new()
var box := PanelContainer.new()


func _init() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_NEAREST
	visible = false
	theme = UI.theme()
	box.add_theme_stylebox_override("panel", UI.flat(Color(UI.BG, 0.86), UI.BRONZE, 20.0))
	box.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(box)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 8)
	box.add_child(rows)
	who.add_theme_font_size_override("font_size", UI.TEXT)
	who.add_theme_color_override("font_color", UI.GOLD)
	rows.add_child(who)
	said.add_theme_font_size_override("font_size", UI.TEXT)
	said.add_theme_color_override("font_color", UI.INK)
	said.add_theme_constant_override("line_spacing", 8)
	said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(said)
	resized.connect(place)
	box.resized.connect(place)


func say(name: String, lines: Array) -> void:
	who.text = name
	said.text = "\n".join(lines)
	place()


# 左下角, 寬度不蓋到右邊的主線面板; 字變多時往上長
func place() -> void:
	said.custom_minimum_size.x = size.x * 0.41
	box.size = Vector2.ZERO
	box.position = Vector2(28.0, size.y - box.size.y - 28.0)


func _draw() -> void:  # 圖靠左放大到蓋滿: 國王和王座在左邊; 越寬的螢幕往上移一點, 說話框才不會蓋到他的腳
	var k := maxf(size.x / HALL.get_width(), size.y / HALL.get_height())
	draw_texture_rect(HALL, Rect2(Vector2(0.0, (size.y - HALL.get_height() * k) * 0.35), Vector2(HALL.get_size()) * k), false)
