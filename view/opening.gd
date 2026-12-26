extends CanvasLayer
# 開場 (D-071 提議中): 全新的存檔第一次開遊戲時播一次, 設定頁可以再看。五頁, 每頁一兩行字。
# 按一下 = 下一頁, Esc 或手把 Start = 全部跳過。畫的時候整張放大 (640×400 的圖), 每一格像素都一樣大

const UI := preload("res://view/ui.gd")
const TOWN := preload("res://assets/town_hub/hub_backdrop.png")
const KING := preload("res://assets/story/open_king.png")
const SHARDS := preload("res://assets/story/open_shards.png")
const ROAD := preload("res://assets/story/open_road.png")  # 遊戲畫面拍下來的 (開場專用, 沒有介面)
const NIGHT := preload("res://assets/story/open_night.png")
const HORDE := [preload("res://assets/coarse/v2_enemy_crawler.png"), preload("res://assets/coarse/v2_enemy_charger.png"), preload("res://assets/coarse/v2_enemy_horned.png"), preload("res://assets/coarse/v2_enemy_armored.png")]
const PAGES := [
	["從前，王國的夜裡，家家都點著燈。"],
	["有一夜，黑潮從地底湧上來。", "燈一盞一盞熄了。"],
	["大家都逃了，只有先王沒有走。", "他的王冠碎成三塊，被怪物叼進黑夜。"],
	["活下來的人，把家搬上巨獸拉的戰車。", "白天趕路，採集、救人。"],
	["天黑了，就守在車邊，等天亮。", "陛下，該出發了。"],
]
const LONG := 6.5  # 一頁幾秒
const FADE := 0.7
const VIEW := Vector2(640, 400)

var page := 0
var at := 0.0
var paper := Control.new()


func _init() -> void:
	layer = 6  # 蓋過選單


func _ready() -> void:
	paper.set_anchors_preset(Control.PRESET_FULL_RECT)
	paper.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	paper.theme = UI.theme()
	paper.draw.connect(paint)
	add_child(paper)


func _process(delta: float) -> void:
	at += delta
	if at >= LONG:
		turn()
	paper.queue_redraw()


func turn() -> void:
	page += 1
	at = 0.0
	if page >= PAGES.size():
		page = PAGES.size() - 1
		at = LONG
		queue_free()


func _input(event: InputEvent) -> void:
	get_viewport().set_input_as_handled()  # 底下的選單不能跟著動
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE or event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_START:
		queue_free()
	elif event is InputEventKey and event.pressed and not event.echo or event is InputEventMouseButton and event.pressed or event is InputEventJoypadButton and event.pressed:
		turn()


func paint() -> void:
	var s := paper.size
	var k := maxf(s.x / VIEW.x, s.y / VIEW.y)
	paper.draw_rect(Rect2(Vector2.ZERO, s), Color("08070f"))
	paper.draw_set_transform(((s - VIEW * k) / 2.0).round(), 0.0, Vector2(k, k))
	var on := clampf(minf(at, LONG - at) / FADE, 0.0, 1.0)  # 淡入、淡出
	var t := clampf(at / LONG, 0.0, 1.0)
	match page:
		0:
			paper.draw_texture(TOWN, Vector2.ZERO, Color(on, on * 0.94, on * 0.86))
		1:
			var dim := Color(0.86, 0.80, 0.74).lerp(Color(0.34, 0.30, 0.52), minf(1.0, t * 2.0))
			paper.draw_texture(TOWN, Vector2.ZERO, Color(dim.r * on, dim.g * on, dim.b * on))
			horde(on, t)
		2:
			king(on, t)
		3:
			wide(ROAD, on, t)
		4:
			wide(NIGHT, on, 1.0 - t)
	paper.draw_set_transform(Vector2.ZERO)
	var lines: Array = PAGES[page]
	var top := s.y - 58.0 - 38.0 * lines.size()
	paper.draw_rect(Rect2(0, top - 34.0, s.x, s.y - top + 34.0), Color(0.03, 0.025, 0.06, 0.78))
	for i in lines.size():
		var show := minf(on, clampf((at - 0.4 - 1.3 * i) / 0.8, 0.0, 1.0))
		UI.outlined(paper, Vector2(40, top + 38.0 * i + 6.0), TranslationServer.translate(lines[i]), UI.TEXT, Color(UI.INK, show), HORIZONTAL_ALIGNMENT_CENTER, s.x - 80.0, Color(0.07, 0.05, 0.1, show))
	UI.outlined(paper, Vector2(24, s.y - 20.0), TranslationServer.translate("按任意鍵下一頁，Esc 跳過"), UI.SMALL, UI.DIM, HORIZONTAL_ALIGNMENT_LEFT, s.x - 64.0)


# 比畫面寬的圖: 慢慢橫移
func wide(img: Texture2D, on: float, t: float) -> void:
	paper.draw_texture(img, Vector2(-(img.get_width() - VIEW.x) * t, 0), Color(on, on, on))


# 黑潮: 三排怪的剪影由左往右走, 腳下的黑霧越來越高
func horde(on: float, t: float) -> void:
	for row in 3:
		for i in 12:
			var pick := (i * 7 + row * 5) % HORDE.size()
			var img: Texture2D = HORDE[pick]
			var one := img.get_height()
			var pace := 26.0 + row * 7.0 + (i * 13 % 9)
			var x := -90.0 - i * 47.0 - row * 21.0 + pace * at * 2.4 + 230.0
			var f := posmod(floori(x / 5.0) + i, 8)
			var foot := 262.0 + row * 24.0 + (i * 5 % 7)
			var shade := 0.75 + 0.12 * row
			paper.draw_texture_rect_region(img, Rect2(Vector2(x, foot - one / 2.0), Vector2(one, one) / 2.0), Rect2(f * one, 0, one, one), Color(shade * 0.85, shade * 0.8, shade, on))
	for i in 9:  # 一階一階的霧, 不用漸層
		var h := (6.0 + i * 8.0) * (0.35 + 0.65 * t)
		paper.draw_rect(Rect2(0, 330.0 - h, VIEW.x, h + 70.0), Color(0.05, 0.03, 0.10, 0.13 * on))


# 先王站在黑暗裡, 頭上的王冠裂成三塊飛走
func king(on: float, t: float) -> void:
	var mid := VIEW.x / 2.0
	for i in 4:  # 一束光, 四階
		var w := 150.0 - i * 28.0
		paper.draw_colored_polygon(PackedVector2Array([Vector2(mid - w * 0.35, 0), Vector2(mid + w * 0.35, 0), Vector2(mid + w, 292), Vector2(mid - w, 292)]), Color(0.42, 0.46, 0.66, 0.07 * on))
	paper.draw_texture(KING, Vector2(roundf(mid - KING.get_width() / 2.0), 292 - KING.get_height()), Color(on, on, on))
	var one := Vector2(SHARDS.get_width() / 3.0, SHARDS.get_height())
	var gone := maxf(0.0, t - 0.42)
	var shake := sin(at * 40.0) * 1.0 if t > 0.32 and gone == 0.0 else 0.0
	for i in 3:
		var side := i - 1
		var fly := Vector2(side * 640.0, -230.0 if i == 1 else -90.0) * gone * gone * 3.0
		var spot := Vector2(mid + side * (one.x - 5.0) - one.x / 2.0 + shake, 88.0 + sin(at * 1.6) * 2.0) + fly
		paper.draw_texture_rect_region(SHARDS, Rect2(spot.round(), one), Rect2(Vector2(one.x * i, 0), one), Color(on, on, on))
