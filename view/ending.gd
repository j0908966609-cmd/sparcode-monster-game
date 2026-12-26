extends CanvasLayer
# 結局 (D-070 提議中): 第一次打倒空王時蓋在結算畫面上。天慢慢亮起來, 字一行一行出現。
# 按一下 = 字全部出來, 再按一下 = 關掉, 底下就是這局的結算。之後要重看: 圖鑑的空王記載

const UI := preload("res://view/ui.gd")
const THRONE := preload("res://assets/story/ending_throne.png")  # 沙子軒 #420: 王座廳和天亮後的王城
const DAWN := preload("res://assets/story/ending_dawn.png")
const LINES := [
	"空王倒下，黑潮從王座上退去。",
	"原來他沒有逃走。他守著王座，守到忘了自己是誰。",
	"王冠放回他手裡，天就亮了。",
	"那天早上，王城第一次沒有聽見怪的聲音。",
]
const EVERY := 2.6  # 幾秒出一行
const FADE := 1.2
const TURN := EVERY * 3.0  # 第幾秒從王座廳換到王城 (第四行字)
const TURN_LEN := 2.4

var lines: Array[String] = []
var at := 0.0
var paper := Control.new()


func _init(rescued: Array, citizens: int) -> void:
	layer = 6  # 蓋過選單
	for l: String in LINES:
		lines.append(TranslationServer.translate(l))
	var people := ""
	if not rescued.is_empty():
		people = TranslationServer.translate("回到家的人：") + TranslationServer.translate("、").join(rescued.map(func(n: String) -> String: return TranslationServer.translate(n)))
	if citizens > 0:
		people += ("　" if people != "" else "") + TranslationServer.translate("國民 %d 位") % citizens
	if people != "":
		lines.append(people)
	lines.append(TranslationServer.translate("其他地方還有黑潮。戰車明天照樣出城。"))


func _ready() -> void:
	paper.set_anchors_preset(Control.PRESET_FULL_RECT)
	paper.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	paper.theme = UI.theme()
	paper.draw.connect(paint)
	add_child(paper)


func _process(delta: float) -> void:
	at += delta
	paper.queue_redraw()


func done() -> float:  # 幾秒後字全部出來
	return EVERY * lines.size()


func _input(event: InputEvent) -> void:
	get_viewport().set_input_as_handled()  # 底下的結算畫面不能跟著動
	var hit: bool = event is InputEventKey and event.pressed and not event.echo or event is InputEventMouseButton and event.pressed or event is InputEventJoypadButton and event.pressed
	if not hit or at < 0.6:  # 剛打完還在按鍵, 不要一出來就跳掉
		return
	if at < done():
		at = maxf(at, done())
	else:
		queue_free()


func paint() -> void:
	var s := paper.size
	var k := maxf(s.x / DAWN.get_width(), s.y / DAWN.get_height())
	var box := Vector2(DAWN.get_size()) * k
	var hall := clampf(at / FADE, 0.0, 1.0)
	var day := clampf((at - TURN) / TURN_LEN, 0.0, 1.0)
	paper.draw_rect(Rect2(Vector2.ZERO, s), Color("0d0b16"))
	var place := Rect2(((s - box) / 2.0).round(), box)
	paper.draw_texture_rect(THRONE, place, false, Color(hall, hall, hall))
	if day > 0.0:
		paper.draw_texture_rect(DAWN, place, false, Color(1, 1, 1, day))
	var step := 38.0
	var top := s.y - 74.0 - step * lines.size()
	paper.draw_rect(Rect2(0, top - 26.0, s.x, s.y - top + 26.0), Color(0.05, 0.04, 0.08, 0.72))
	for i in lines.size():
		var show := clampf((at - EVERY * i) / FADE, 0.0, 1.0)
		if show > 0.0:
			UI.outlined(paper, Vector2(40, top + step * i + 14.0), lines[i], UI.TEXT, Color(UI.INK, show), HORIZONTAL_ALIGNMENT_CENTER, s.x - 80.0, Color(0.07, 0.05, 0.1, show))
	if at >= done():
		UI.outlined(paper, Vector2(40, s.y - 26.0), TranslationServer.translate("按任意鍵繼續"), UI.SMALL, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER, s.x - 80.0)
