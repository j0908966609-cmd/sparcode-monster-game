extends RefCounted
# 一天的光線: 傍晚整片偏橘, 入夜變暗偏藍紫 (只有巨獸、英雄身邊和晶簇亮著, 畫面邊緣泛紫 = 黑潮),
# 天亮時暗的退掉、亮一下。只管畫面, 不影響玩法

const D := preload("res://data.gd")
const Game := preload("res://game.gd")

const BEAST_LIGHT := 400.0  # 巨獸身邊亮的範圍 (世界座標的距離)
const HERO_LIGHT := 210.0
const CRYSTAL_LIGHT := 60.0  # 晶簇自己發的一小圈光 (小而淡: 晚上要看的是怪, 不是晶簇)
const LIGHTS := 12  # 巨獸 + 最多 4 位英雄 + 畫面上的幾個晶簇
const SPLIT_LIGHTS := 16  # 2 人分割畫面: 左右兩半各算各的光, 一半最多 8 個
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
uniform vec2 lights[16];
uniform float reach[16];
uniform float power[16];
uniform float side[16];
uniform float split = 0.0;
uniform float pulse = 0.0;

void fragment() {
	vec2 p = UV * view_size;
	float lit = 0.0;
	// 2 人分割畫面 (split 0 → 1): 光只照自己那一半 (side: -1 左半的光, 1 右半的光, 0 不分), 兩半各有自己的紫色邊緣
	float mine = UV.x < 0.5 ? -1.0 : 1.0;
	for (int i = 0; i < count; i++) {
		float own = side[i] * mine < 0.0 ? 1.0 - split : 1.0;
		lit = max(lit, own * power[i] * (1.0 - smoothstep(reach[i] * 0.35, reach[i], distance(p, lights[i]))));
	}
	float edge = smoothstep(0.5, 1.0, length(UV - 0.5) * 1.5);
	if (split > 0.0) {
		vec2 half_uv = vec2(UV.x < 0.5 ? UV.x * 2.0 : UV.x * 2.0 - 1.0, UV.y);
		edge = mix(edge, smoothstep(0.5, 1.0, length(half_uv - 0.5) * 1.5), split);
	}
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
	var zoom := g.camera.zoom.x
	var at := PackedVector2Array()
	var reach := PackedFloat32Array()
	var power := PackedFloat32Array()
	var side := PackedFloat32Array()
	var flicker := 0.3  # 不閃 (原本 0.55 上下 0.1)
	var parts := g.split.sights(g)  # 平常一塊; 2 人分割畫面時左右各一塊, 各算各的光 (view/split.gd)
	var whole := parts.size() == 1
	for i in parts.size():
		var to_screen := g.get_viewport().get_canvas_transform()
		if i > 0:
			to_screen = Transform2D(0.0, parts[i][0].get_center() - parts[i][1] - g.camera.offset)
		# 左半其實是整個主畫面 (右邊被右半蓋住), 過場時它的光還會照到右邊, 所以範圍用整個畫面
		var area: Rect2 = Rect2(Vector2.ZERO, shade.size) if i == 0 else parts[i][0]
		var tag := 0.0 if whole else -1.0 if i == 0 else 1.0
		var room := LIGHTS if whole else SPLIT_LIGHTS * (i + 1) / 2
		var big := PackedVector2Array([sim.beast])
		if sim.down <= 0.0:
			big.append(sim.hero)
		for m in sim.mates:
			if m.down <= 0.0:
				big.append(m.hero)
		for j in big.size():
			var far := (BEAST_LIGHT if j == 0 else HERO_LIGHT) * zoom
			var here := to_screen * big[j]
			if whole or area.grow(far).has_point(here):  # 分割時不在這一半的不用佔位子
				at.append(here)
				reach.append(far)
				power.append(1.0)
				side.append(tag)
		var screen := area.grow(CRYSTAL_LIGHT * zoom)
		for c in sim.crystals:
			if at.size() >= room:
				break
			if c.has("kind"):  # 樹和石頭不發光
				continue
			var spot: Vector2 = to_screen * (c.pos as Vector2)
			if screen.has_point(spot):
				at.append(spot)
				reach.append(CRYSTAL_LIGHT * zoom)
				power.append(flicker)
				side.append(tag)
	var count := at.size()
	at.resize(SPLIT_LIGHTS)
	reach.resize(SPLIT_LIGHTS)
	power.resize(SPLIT_LIGHTS)
	side.resize(SPLIT_LIGHTS)
	mat.set_shader_parameter("dark", light[0])
	mat.set_shader_parameter("dusk", light[1])
	mat.set_shader_parameter("dawn", light[2])
	mat.set_shader_parameter("view_size", shade.size)
	mat.set_shader_parameter("count", count)
	mat.set_shader_parameter("lights", at)
	mat.set_shader_parameter("reach", reach)
	mat.set_shader_parameter("power", power)
	mat.set_shader_parameter("side", side)
	mat.set_shader_parameter("split", g.split.mix())
	mat.set_shader_parameter("pulse", 0.5 + 0.5 * sin(now * 1.3))
