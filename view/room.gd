extends ColorRect
# 進到屋子裡: 王城鏡頭往門口推、收成一個小圓, 再從小圓打開變成室內。出來時倒著放。
# 不擋操作: 畫面還在換, 選單已經打開了。圖在 assets/rooms (640×400), 每間的音樂在 music.gd 的 ROOMS。

const D := preload("res://data.gd")
const PICS := {
	"酒館": "tavern", "鐵匠鋪": "smith", "收容所": "shelter", "城門": "gate",
	"戰車工坊": "workshop", "城牆": "wall", "伐木場": "lumber", "採石場": "quarry",
}
const ENTER := 0.42  # 進去、出來各幾秒: 每次開店都要看, 不能久
const LEAVE := 0.26
const DOOR_UP := 16.0  # 門口離建築底部多高 (原生像素)
const CODE := """
shader_type canvas_item;
uniform sampler2D town : hint_screen_texture, filter_nearest;
uniform sampler2D room : filter_nearest;
uniform float t = 0.0;
uniform vec2 door = vec2(0.5);
uniform vec2 cells = vec2(320.0, 200.0);
uniform vec2 cover = vec2(1.0);
uniform float fire = 0.0;
void fragment() {
	vec2 cell = (floor(UV * cells) + 0.5) / cells;
	float wide = cells.x / cells.y;
	float gone = clamp(t / 0.45, 0.0, 1.0);
	float open = clamp((t - 0.45) / 0.55, 0.0, 1.0);
	vec3 c;
	float hole;
	vec2 mid;
	if (t < 0.45) {
		c = textureLod(town, door + (UV - door) / (1.0 + 0.6 * gone * gone), 0.0).rgb;
		hole = mix(1.9, 0.0, sqrt(gone));
		mid = door;
	} else {
		float push = 1.0 + 0.1 * (1.0 - open) * (1.0 - open);
		c = texture(room, 0.5 + (UV - 0.5) * cover / push).rgb;
		c *= 1.0 + fire * smoothstep(0.15, 0.5, c.r - c.b);
		hole = 1.1 * open * (2.0 - open);
		mid = vec2(0.5, 0.55);
	}
	float far = length((cell - mid) * vec2(wide, 1.0));
	COLOR = vec4(c * step(far, hole), 1.0);
}
"""

var town: Node
var id := ""  # 現在畫的是哪一間
var t := 0.0  # 0 在外面、1 在裡面
var clock := 0.0
var pics := {}


func _init(at: Node) -> void:
	town = at


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = CODE
	material = ShaderMaterial.new()
	material.shader = shader
	visible = false


# 現在該在哪一間: 開著升級面板的建築, 或選單開著哪間店的頁
func want() -> String:
	if not town.visible:
		return ""
	if town.panel_id != "":
		return town.panel_id
	var menu: Node = town.g.main_menu
	if menu != null and menu.visible:
		for entry: Dictionary in D.TOWN_HUB_LAYOUT:
			if entry.page != "" and entry.page == menu.current:
				return entry.id
	return ""


# 這間屋子的音樂叫什麼 (music.gd ROOMS); 在外面是 ""
func song() -> String:
	return PICS.get(want(), "")


func pic(which: String) -> Texture2D:
	if not pics.has(which):
		var path := "res://assets/rooms/%s.png" % PICS.get(which, "")
		pics[which] = load(path) if ResourceLoader.exists(path) else null
	return pics[which]


# 直接到外面 (打完一局回城)
func reset() -> void:
	t = 0.0
	id = ""
	visible = false


# 每幀由 view/town.gd 呼叫
func step(delta: float) -> void:
	var to := want() if town.art() else ""
	if to != "" and pic(to) == null:
		to = ""
	if to == "" and id == "":
		return
	if to != "" and to != id:
		id = to
		t = 0.0
		material.set_shader_parameter("room", pic(id))
		var box: Rect2 = town.building_rect(id)
		material.set_shader_parameter("door", town.native_to_screen(Vector2(box.get_center().x, box.end.y - DOOR_UP)) / size)
	var goal := 1.0 if to != "" else 0.0
	t = goal if town._calm() else move_toward(t, goal, minf(delta, 1.0 / 30.0) / (ENTER if goal > 0.0 else LEAVE))
	visible = t > 0.0
	if not visible:
		id = ""
		return
	clock += delta
	var k: float = maxf(size.x / 640.0, size.y / 400.0)
	material.set_shader_parameter("cover", size / (Vector2(640, 400) * k))
	material.set_shader_parameter("cells", (size / (k * 2.0)).floor())
	material.set_shader_parameter("fire", 0.0 if town._calm() else 0.07 * sin(floorf(clock * 9.0) * 2.4) + 0.05)
	material.set_shader_parameter("t", t)
	var seen := smoothstep(0.5, 0.95, t)
	town.upgrade_panel.modulate.a = seen
	if to != "" and town._menu_visible():
		town.g.main_menu.fade(seen)
