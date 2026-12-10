extends RefCounted
# 夜晚的畫面: 整片變暗, 只有巨獸和英雄身邊亮著; 畫面邊緣泛紫 (黑潮)。只管畫面, 不影響玩法

const Game := preload("res://game.gd")

const BEAST_LIGHT := 340.0  # 巨獸身邊亮的範圍 (世界座標的距離)
const HERO_LIGHT := 190.0
const LIGHTS := 5  # 巨獸 + 最多 4 位英雄
const CODE := """
shader_type canvas_item;
uniform float dark = 0.0;
uniform vec2 view_size = vec2(1280.0, 800.0);
uniform int count = 0;
uniform vec2 lights[5];
uniform float reach[5];
uniform float pulse = 0.0;

void fragment() {
	vec2 p = UV * view_size;
	float lit = 0.0;
	for (int i = 0; i < 5; i++) {
		if (i < count) {
			lit = max(lit, 1.0 - smoothstep(reach[i] * 0.35, reach[i], distance(p, lights[i])));
		}
	}
	float edge = smoothstep(0.5, 1.0, length(UV - 0.5) * 1.5);
	float a = dark * mix(0.7, 0.2, lit) + dark * edge * (0.14 + 0.06 * pulse);
	vec3 tint = mix(vec3(0.03, 0.02, 0.11), vec3(0.13, 0.02, 0.17), edge);
	COLOR = vec4(tint, clamp(a, 0.0, 0.9));
}
"""


static func setup(shade: ColorRect) -> void:
	var shader := Shader.new()
	shader.code = CODE
	var mat := ShaderMaterial.new()
	mat.shader = shader
	shade.material = mat


# dark: 0 = 白天, 1 = 深夜 (黃昏在中間)
static func update(g: Game, shade: ColorRect, dark: float, now: float) -> void:
	var mat := shade.material as ShaderMaterial
	shade.visible = dark > 0.0
	if mat == null or dark <= 0.0:
		return
	var sim := g.sim
	var to_screen := g.get_viewport().get_canvas_transform()
	var zoom := g.camera.zoom.x
	var at := PackedVector2Array([to_screen * sim.beast])
	var reach := PackedFloat32Array([BEAST_LIGHT * zoom])
	if sim.down <= 0.0:
		at.append(to_screen * sim.hero)
		reach.append(HERO_LIGHT * zoom)
	for m in sim.mates:
		if at.size() < LIGHTS and m.down <= 0.0:
			at.append(to_screen * m.hero)
			reach.append(HERO_LIGHT * zoom)
	var count := at.size()
	at.resize(LIGHTS)
	reach.resize(LIGHTS)
	mat.set_shader_parameter("dark", dark)
	mat.set_shader_parameter("view_size", shade.size)
	mat.set_shader_parameter("count", count)
	mat.set_shader_parameter("lights", at)
	mat.set_shader_parameter("reach", reach)
	mat.set_shader_parameter("pulse", 0.5 + 0.5 * sin(now * 1.3))
