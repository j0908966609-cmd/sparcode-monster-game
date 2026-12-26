extends CanvasLayer
# 視窗和版本字樣: 視窗最小尺寸、螢幕太小時縮到放得下; 城鎮和選單的右下角顯示這是哪一版,
# 試玩的人回報問題時截圖裡就看得到。版本寫在 res://version.txt, 由 GitHub 打包時產生
# (.github/workflows 的 play.yml、desktop.yml); 本機直接開沒有那個檔, 顯示「開發版」。

const FILE := "res://version.txt"
const UI := preload("res://view/ui.gd")
const MIN_SIZE := Vector2i(640, 400)  # 再小字就看不清楚了。視窗不是 16:10 時畫面跟著變寬或變高 (project.godot 的 aspect=expand), 不留黑邊

var g: Node
var label := Label.new()
var cheat_tag := Label.new()  # 破解版 (12/15 測畫面用): 右上角一直標著, 截圖時分得出是哪一版


func _init(game: Node) -> void:
	g = game
	layer = 9  # 蓋在選單 (4) 上面, 效能量測 (10) 下面


func _ready() -> void:
	label.text = version()
	label.add_theme_font_size_override("font_size", UI.SMALL)
	label.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	label.add_theme_constant_override("outline_size", 4)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)  # 釘在右下角, 字往左上長
	label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	label.offset_left = -10
	label.offset_right = -10
	label.offset_top = -6
	label.offset_bottom = -6
	add_child(label)
	if g.cheat:
		cheat_tag.text = "破解版：資源用不完（存檔和正常版分開）"
		cheat_tag.add_theme_font_size_override("font_size", UI.SMALL)
		cheat_tag.add_theme_color_override("font_color", Color("ffd27a"))
		cheat_tag.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
		cheat_tag.add_theme_constant_override("outline_size", 4)
		cheat_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cheat_tag.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		cheat_tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		cheat_tag.offset_left = -10
		cheat_tag.offset_right = -10
		cheat_tag.offset_top = 6
		add_child(cheat_tag)
	fit_window()


func _process(_delta: float) -> void:
	# 戰鬥中不顯示, 免得擋到畫面; 暫停、升級、結算這些選單開著時會出現
	label.visible = not g.started or g.main_menu.visible
	var bottom := -156.0 if g.started and not g.Camp.seated() else -6.0  # 出城後右下角是小地圖 (view/hud.gd, 高 150), 字移到它上面
	if label.offset_bottom != bottom:
		label.offset_top = bottom
		label.offset_bottom = bottom


static func version() -> String:
	if not FileAccess.file_exists(FILE):
		return "開發版"
	# 檔案裡只有英數字 (例如 "12/10 14:03 a1b2c3d"): 網頁版的字型只含程式裡出現過的字, 中文要寫在這裡才顯示得出來
	var text := FileAccess.get_file_as_string(FILE).strip_edges().get_slice("\n", 0)
	return "版本 " + text.left(40) if text != "" else "開發版"


func fit_window() -> void:
	if OS.has_feature("web") or DisplayServer.get_name() == "headless":
		return  # 網頁版的大小跟著瀏覽器視窗
	var window := get_window()
	window.min_size = MIN_SIZE
	if window.mode != Window.MODE_WINDOWED:
		return
	# 小筆電 (例如 1366x768) 放不下預設的 1280x800: 等比例縮到螢幕裡再置中, 不然標題列或下緣會跑出螢幕
	var area := DisplayServer.screen_get_usable_rect(window.current_screen)
	var room := Vector2(area.size) - Vector2(40, 80)  # 留給標題列和邊框
	var size := Vector2(window.size)
	# 高解析螢幕 (例如 Retina Mac, 縮放 2.0): 預設的 1280x800 是像素, 在螢幕上只有一半大、字很小; 照螢幕縮放放大, 放不下的話下面會再縮回來
	var dense := DisplayServer.screen_get_scale(window.current_screen)
	if dense > 1.0:
		size *= dense
		window.size = Vector2i(size)
		window.position = area.position + (area.size - window.size) / 2
	if room.x <= 0 or room.y <= 0 or (size.x <= room.x and size.y <= room.y):
		return
	var k := minf(room.x / size.x, room.y / size.y)
	window.size = Vector2i((size * k).floor()).max(MIN_SIZE)
	window.position = area.position + (area.size - window.size) / 2
