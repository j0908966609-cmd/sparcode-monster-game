extends RefCounted
# 一天的光線: 傍晚整片偏橘, 入夜變暗偏藍紫 (只有巨獸、英雄身邊和晶簇亮著, 畫面邊緣泛紫 = 黑潮),
# 天亮時暗的退掉、亮一下。只管畫面, 不影響玩法

const D := preload("res://data.gd")
const Game := preload("res://game.gd")

const BEAST_LIGHT := 400.0  # 巨獸身邊亮的範圍 (世界座標的距離)
const HERO_LIGHT := 210.0
const CRYSTAL_LIGHT := 60.0  # 晶簇自己發的一小圈光 (小而淡: 晚上要看的是怪, 不是晶簇)
const LIGHTS := 12  # 巨獸 + 最多 4 位英雄 + 畫面上的幾個晶簇
const DUSK := 22.0  # 白天剩幾秒開始偏橘
const DARKEN := 8.0  # 白天剩幾秒開始變暗
const DAWN := 3.0  # 天亮的過場幾秒
const CODE := """
shader_type canvas_item;
uniform float dark = 0.0;
uniform float dusk = 0.0;
uniform float dawn = 0.0;
uniform vec2 view_size = vec2(1280.0, 800.0);
uniform int count = 0;
uniform vec2 lights[12];
uniform float reach[12];
uniform float power[12];
uniform float pulse = 0.0;

void fragment() {
	vec2 p = UV * view_size;
	float lit = 0.0;
	for (int i = 0; i < count; i++) {
		lit = max(lit, power[i] * (1.0 - smoothstep(reach[i] * 0.35, reach[i], distance(p, lights[i]))));
	}
	float edge = smoothstep(0.5, 1.0, length(UV - 0.5) * 1.5);
	// 三層由下往上疊: 傍晚的橘、夜晚的暗、天亮的光
	vec3 col = vec3(1.0, 0.4, 0.1);
	float a = dusk * (0.26 + 0.1 * UV.y);
	float night = clamp(dark * mix(0.62, 0.14, lit) + dark * edge * (0.1 + 0.0 * pulse), 0.0, 0.9);
	vec3 tint = mix(vec3(0.03, 0.03, 0.14), vec3(0.1, 0.02, 0.16), edge);
	float both = night + a * (1.0 - night);
	col = mix(col, tint, night / max(both, 0.0001));
	a = both;
	float glow = dawn * (0.34 - 0.16 * UV.y);
	both = glow + a * (1.0 - glow);
	col = mix(col, vec3(1.0, 0.93, 0.68), glow / max(both, 0.0001));
	COLOR = vec4(col, both);
}
"""

static var was_night := false
static var dawn_at := -100.0  # 上一次天亮的時間 (秒)


static func setup(shade: ColorRect) -> void:
	var shader := Shader.new()
	shader.code = CODE
	var mat := ShaderMaterial.new()
	mat.shader = shader
	shade.material = mat


# 現在的光線 [暗 0～1, 橘 0～1, 天亮的光 0～1]。night: 現在是晚上; clock: 這個白天／夜晚還剩幾秒; since_dawn: 天亮後過了幾秒
static func phase(night: bool, clock: float, since_dawn: float) -> Array:
	if night:
		return [1.0, clampf(1.0 - (D.NIGHT_LEN - clock) / 5.0, 0.0, 1.0), 0.0]  # 入夜後橘色幾秒內退掉
	var dark := clampf(1.0 - clock / DARKEN, 0.0, 1.0)
	var dusk := smoothstep(DUSK, DARKEN * 0.6, clock)
	var glow := 0.0
	if since_dawn >= 0.0 and since_dawn < DAWN:
		var t := since_dawn / DAWN
		dark = maxf(dark, (1.0 - t) * (1.0 - t) * (1.0 - t))  # 暗的先快後慢退掉
		glow = t / 0.25 if t < 0.25 else (1.0 - t) / 0.75  # 亮一下再慢慢淡掉
	return [dark, dusk, glow]


static func update(g: Game, shade: ColorRect, now: float) -> void:
	var mat := shade.material as ShaderMaterial
	var sim := g.sim
	if not g.started:
		was_night = false
		dawn_at = -100.0
	elif sim.night != was_night:
		was_night = sim.night
		if not sim.night:
			dawn_at = now
	var light := phase(sim.night, sim.clock, now - dawn_at) if g.started else [0.0, 0.0, 0.0]
	shade.visible = light[0] > 0.0 or light[1] > 0.0 or light[2] > 0.0
	if mat == null or not shade.visible:
		return
	var to_screen := g.get_viewport().get_canvas_transform()
	var zoom := g.camera.zoom.x
	var at := PackedVector2Array([to_screen * sim.beast])
	var reach := PackedFloat32Array([BEAST_LIGHT * zoom])
	var power := PackedFloat32Array([1.0])
	if sim.down <= 0.0:
		at.append(to_screen * sim.hero)
		reach.append(HERO_LIGHT * zoom)
		power.append(1.0)
	for m in sim.mates:
		if m.down <= 0.0:
			at.append(to_screen * m.hero)
			reach.append(HERO_LIGHT * zoom)
			power.append(1.0)
	var screen := Rect2(Vector2.ZERO, shade.size).grow(CRYSTAL_LIGHT * zoom)
	var flicker := 0.3  # 不閃 (原本 0.55 上下 0.1)
	for c in sim.crystals:
		if at.size() >= LIGHTS:
			break
		if c.has("kind"):  # 樹和石頭不發光
			continue
		var spot: Vector2 = to_screen * (c.pos as Vector2)
		if screen.has_point(spot):
			at.append(spot)
			reach.append(CRYSTAL_LIGHT * zoom)
			power.append(flicker)
	var count := at.size()
	at.resize(LIGHTS)
	reach.resize(LIGHTS)
	power.resize(LIGHTS)
	mat.set_shader_parameter("dark", light[0])
	mat.set_shader_parameter("dusk", light[1])
	mat.set_shader_parameter("dawn", light[2])
	mat.set_shader_parameter("view_size", shade.size)
	mat.set_shader_parameter("count", count)
	mat.set_shader_parameter("lights", at)
	mat.set_shader_parameter("reach", reach)
	mat.set_shader_parameter("power", power)
	mat.set_shader_parameter("pulse", 0.5 + 0.5 * sin(now * 1.3))
