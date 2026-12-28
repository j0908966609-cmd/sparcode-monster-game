extends ColorRect
# 過場: 把換畫面之前的樣子當成一張紙, 從一點燒開, 底下露出新的畫面 (view/burn.gdshaderinc)。
# 出城、回城整個畫面都燒; 選好路線時只燒那張紙地圖。不擋操作。王城進出屋子用同一種燒法, 在 view/room.gd。

const CELL := 2.0  # 一格幾個畫面單位: 和素材圖放大 2 倍後的一格一樣大
const TRAVEL := 1.5  # 出城、回城燒幾秒
const CODE := """
shader_type canvas_item;
#include "res://view/burn.gdshaderinc"
uniform sampler2D paper : filter_nearest;
uniform sampler2D cut : filter_nearest, hint_default_white;
uniform vec2 cells = vec2(640.0, 400.0);
uniform vec2 from = vec2(320.0, 200.0);
uniform float far = 400.0;
uniform float t = 0.0;
uniform float clock = 0.0;
void fragment() {
	vec4 c = vec4(texture(paper, UV).rgb, step(0.5, texture(cut, UV).a));
	COLOR = burn(c, floor(UV * cells), from, far, t, clock);
}
"""

static var shader: Shader

var length := 1.4
var age := 0.0


# 現在的畫面從 from (畫面座標) 開始燒。area: 只燒這一塊 (空的 = 整個畫面); cut: 照這張圖的透明邊裁。
# host: 放在誰裡面 (沒給 = 蓋在所有選單上面)。沒有畫面 (跑測試)、設定了「減少閃光」時什麼都不做, 回傳 null
static func over(g: Node, from: Vector2, sec: float, area := Rect2(), cut: Texture2D = null, host: Node = null) -> ColorRect:
	if DisplayServer.get_name() == "headless" or g.settings.calm or g.perf != null or not g.is_inside_tree():
		return null
	var view: Viewport = g.get_viewport()
	var whole: Vector2 = g.get_viewport_rect().size
	var img: Image = view.get_texture().get_image()
	if img == null or img.is_empty():
		return null
	if area.size == Vector2.ZERO:
		area = Rect2(Vector2.ZERO, whole)
	var k := Vector2(img.get_size()) / whole  # 高解析度螢幕上, 畫面比畫面單位多幾倍像素
	img = img.get_region(Rect2i(Rect2(area.position * k, area.size * k)))
	if shader == null:
		shader = Shader.new()
		shader.code = CODE
	var made: ColorRect = load("res://view/burn.gd").new()
	made.length = sec
	made.position = area.position
	made.size = area.size
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("paper", ImageTexture.create_from_image(img))
	if cut != null:
		m.set_shader_parameter("cut", cut)
	aim(m, area.size, from - area.position)
	made.material = m
	if host == null:
		host = CanvasLayer.new()
		host.layer = 7
		made.tree_exited.connect(host.queue_free)
		g.add_child(host)
	host.add_child(made)
	g.play("burn")
	return made


# 格子多大、從哪裡燒、最遠燒到哪個角
static func aim(m: ShaderMaterial, size: Vector2, from: Vector2) -> void:
	var cells := (size / CELL).ceil()
	var at := (from / CELL).floor().clamp(Vector2.ZERO, cells)
	var far := 0.0
	for corner: Vector2 in [Vector2.ZERO, Vector2(cells.x, 0), Vector2(0, cells.y), cells]:
		far = maxf(far, at.distance_to(corner))
	m.set_shader_parameter("cells", cells)
	m.set_shader_parameter("from", at)
	m.set_shader_parameter("far", far)


func _process(delta: float) -> void:
	age += minf(delta, 1.0 / 30.0)  # 換場景那一下常常卡一格, 不要因此跳過開頭
	if age >= length:
		queue_free()
		return
	material.set_shader_parameter("t", ease_in(age / length))
	material.set_shader_parameter("clock", age)


# 剛點著時慢, 之後穩穩地燒
static func ease_in(t: float) -> float:
	return t * t * (1.6 - 0.6 * t)
