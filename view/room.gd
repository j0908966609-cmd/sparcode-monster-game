extends ColorRect
# 進到屋子裡: 王城像一張紙從那棟的門口燒開, 底下是室內; 出來時換室內那張燒掉, 露出王城 (view/burn.gdshaderinc)。
# 室內燒出來以前按確定或點滑鼠, 只會讓它燒快一點, 不會買到還看不到的東西。圖在 assets/rooms (640×400), 每間的音樂在 music.gd 的 ROOMS。

const Burn := preload("res://view/burn.gd")
const D := preload("res://data.gd")
const PICS := {
	"酒館": "tavern", "鐵匠鋪": "smith", "收容所": "shelter", "城門": "gate",
	"戰車工坊": "workshop", "城牆": "wall", "伐木場": "lumber", "採石場": "quarry",
}
const ENTER := 1.5  # 進去、出來各幾秒 (沙子軒 12/28: 慢一點、穩重)
const LEAVE := 1.2
const RUSH := 5.0  # 等不及按了鍵: 快幾倍
const SHOWN := 0.62  # 燒到這裡選單、面板開始浮出來, 到 READY 完全看得到
const READY := 0.9
const CODE := """
shader_type canvas_item;
#include "res://view/burn.gdshaderinc"
uniform sampler2D town : hint_screen_texture, filter_nearest;
uniform sampler2D room : filter_nearest;
uniform vec2 cells = vec2(640.0, 400.0);
uniform vec2 from = vec2(320.0, 200.0);
uniform float far = 400.0;
uniform float t = 0.0;
uniform float clock = 0.0;
uniform bool leaving = false;
uniform vec2 cover = vec2(1.0);
uniform float fire = 0.0;
void fragment() {
	vec3 inside = texture(room, 0.5 + (UV - 0.5) * cover).rgb;
	inside *= 1.0 + fire * smoothstep(0.15, 0.5, inside.r - inside.b);
	vec3 outside = textureLod(town, SCREEN_UV, 0.0).rgb;
	vec4 c = burn(vec4(leaving ? inside : outside, 1.0), floor(UV * cells), from, far, leaving ? 1.0 - t : t, clock);
	COLOR = leaving ? c : vec4(mix(inside, c.rgb, c.a), 1.0);
}
"""

var town: Node
var id := ""  # 現在畫的是哪一間
var t := 0.0  # 0 在外面、1 在裡面
var clock := 0.0
var leaving := false  # 正在燒的是室內那張 (出來)
var rush := false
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
	leaving = false
	visible = false


# 正在進去, 選單還看不清楚
func coming() -> bool:
	return visible and t < READY and want() == id


func _input(event: InputEvent) -> void:
	if not coming() or not event.is_pressed() or event.is_echo():
		return
	var key := event as InputEventKey
	if town.g.lab != null and (town.g.lab.opened() or key != null and key.physical_keycode == KEY_T):  # 測試面板
		return
	if key != null and (key.physical_keycode == KEY_ESCAPE or key.keycode == KEY_ESCAPE):  # Esc 照常走出去
		return
	if event is InputEventJoypadButton and event.button_index in [JOY_BUTTON_B, JOY_BUTTON_START]:
		return
	if key != null or event is InputEventMouseButton or event is InputEventJoypadButton or event is InputEventScreenTouch:
		rush = true
		get_viewport().set_input_as_handled()


# 每幀由 view/town.gd 呼叫
func step(delta: float) -> void:
	var to := want() if town.art() else ""
	if to != "" and pic(to) == null:
		to = ""
	if to == "" and id == "":
		town.upgrade_panel.modulate.a = 1.0  # 沒有室內圖 (關掉素材圖): 面板直接出現, 不要留著上次走出來時的透明
		return
	var calm: bool = town._calm()
	if to != "" and to != id:  # 走進新的一間 (上一間還在燒就不管它了)
		id = to
		t = 0.0
		clock = 0.0
		leaving = false
		rush = false
		material.set_shader_parameter("room", pic(id))
		Burn.aim(material, size, town.door(id))
		if not calm:
			town.g.play("burn")
	elif to == "" and not leaving and t == 1.0:
		leaving = true
		rush = false
		clock = 0.0
		if not calm:
			town.g.play("burn")
	var goal := 1.0 if to != "" else 0.0
	var pace := (ENTER if goal > 0.0 else LEAVE) / (RUSH if rush or (goal == 0.0) != leaving else 1.0)  # 燒到一半反悔: 快快退回去
	t = goal if calm else move_toward(t, goal, minf(delta, 1.0 / 30.0) / pace)
	if t == 1.0 and to != "":  # 走出來一半又回去: 室內補滿了
		leaving = false
	visible = t > 0.0
	if not visible:
		id = ""
		leaving = false
		return
	clock += delta
	var k: float = maxf(size.x / 640.0, size.y / 400.0)
	material.set_shader_parameter("cover", size / (Vector2(640, 400) * k))
	material.set_shader_parameter("fire", 0.0 if calm else 0.07 * sin(floorf(clock * 9.0) * 2.4) + 0.05)
	material.set_shader_parameter("leaving", leaving)
	material.set_shader_parameter("clock", clock)
	material.set_shader_parameter("t", 1.0 - Burn.ease_in(1.0 - t) if leaving else Burn.ease_in(t))
	var seen := smoothstep(SHOWN, READY, t)
	town.upgrade_panel.modulate.a = seen
	if to != "" and town._menu_visible():
		town.g.main_menu.fade(seen)
