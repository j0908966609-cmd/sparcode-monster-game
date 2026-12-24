extends Node
# 2.5D 的 3D 世界 (docs/2.5D做法.md)。地面、人、怪還是 2D 畫; 這裡另外放一個看不見的 3D 世界, 算出「哪裡被擋住光」,
# 變成一張影子圖疊在地面和草上 (paint)。樹、人、怪在 3D 裡是一片同形狀的板子 (cast), 只負責投影子和水面倒影。
# 座標: 3D 一單位 = 64 個世界單位, 鏡頭正交往下斜看 45 度, 高和深都乘 √2, 所以高度 0 的地方和 2D 畫面完全對得上。
# 只管畫面, 不影響玩法。設定 view3d 關掉、素材圖關掉、沒有畫面 (自動測試) 時不建立, 走原本的 2D

const Sprites := preload("res://view/sprites.gd")
const Actor := preload("res://view/actor.gd")

const U := 64.0
const K := sqrt(2.0)
const PX := 2  # 影子一格幾個世界單位 (和圖的像素一樣粗)
const SINK := 10.0  # 水面比地面低多少 (世界單位)
const FAR := 40.0  # 鏡頭離地面多遠 (3D 單位)
const LAMPS := 5  # 會投影子的燈: 戰車 + 最多 4 位英雄
const SOLID := 1  # 會投影子的東西
const CAR := 32  # 戰車自己一層: 車上的大燈不會被車身擋住
const GROUND := 16  # 接影子的地面
const PERSON := 4  # 英雄自己一層: 手上的燈不會照出自己的影子 (不然背後黑一大塊)

# 地面: 每一點「照得到多少光」, 1 = 完全沒被擋。各盞燈照該有的亮度平均 (want), 所以沒有東西擋時永遠是 1
const CATCH := """
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform float sun = 1.0;
uniform vec4 lamps[5];
uniform float glow[5];
varying vec3 at;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float want = sun;
	for (int i = 0; i < 5; i++) {
		if (glow[i] <= 0.0) { continue; }
		float d = distance(at, lamps[i].xyz) / lamps[i].w;
		float f = max(1.0 - d * d * d * d, 0.0);
		want += glow[i] * f * f;
	}
	ALBEDO = vec3(1.0 / max(want, 0.001));
	ROUGHNESS = 1.0;
}
void light() { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI; }
"""
# 直立的板子: 圖上透明的地方挖掉, 影子就是圖的形狀
const BOARD := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D tex : source_color, filter_nearest;
varying flat vec4 cut;
varying flat vec4 tint;
void vertex() { cut = INSTANCE_CUSTOM; tint = COLOR; }
void fragment() {
	vec4 c = texture(tex, cut.xy + UV * cut.zw);
	if (c.a < 0.5) { discard; }
	ALBEDO = c.rgb * tint.rgb;
}
"""
# 河和湖 (2D, 畫在另一張小圖上): 圖還是原本的圖, 只是水面往下凹 —— 靠北的岸露出一截土牆, 水裡有倒影和燈的反光。
# 都停著不動 (凱昀 12/15: 水面的光不要一直動)
const WATER := """
shader_type canvas_item;
render_mode blend_disabled;
uniform sampler2D glint : filter_nearest;
uniform vec2 glint_cut;  // 反光圖用第幾格 (從哪裡開始, 一格多寬); 寬 0 = 沒有
uniform sampler2D mirror : filter_nearest;
uniform vec2 origin;  // 這張圖左上角是世界的第幾格
uniform float dark;
uniform vec3 lamps[5];  // 燈的倒影在第幾格 (x, y), 多亮
const int WALL = 5;  // 土牆幾格高
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
bool is_water(vec4 c) { return c.a > 0.78 && c.g >= c.r - 0.008 && c.b > c.r * 0.82; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.02) { discard; }
	if (is_water(c)) {
		vec2 cell = floor(FRAGCOORD.xy) + origin;
		vec2 up = vec2(0.0, TEXTURE_PIXEL_SIZE.y * max(1.0, round(abs(dFdy(UV.y)) / TEXTURE_PIXEL_SIZE.y)));
		int edge = 0;
		vec4 bank = c;
		for (int i = 1; i <= WALL * 2; i++) {
			vec4 b = texture(TEXTURE, UV - up * float(i));
			if (b.a > 0.5 && !is_water(b)) { edge = i; bank = b; break; }
		}
		if (edge > 0 && edge <= WALL) {  // 土牆: 上亮下暗, 夾幾顆石頭
			float k = 0.86 - 0.11 * float(edge);
			vec2 stone = floor(vec2(cell.x / 3.0 + float(edge / 2) * 1.5, cell.y / 2.0));
			c.rgb = bank.rgb * k * (hash(stone) < 0.22 ? 1.28 : 1.0) * mix(vec3(1.0), vec3(0.86, 0.9, 1.12), float(edge) / float(WALL));
		} else {
			if (edge > 0) { c.rgb = mix(c.rgb * vec3(0.5, 0.56, 0.66), bank.rgb * 0.34, 0.35); }  // 牆在水裡的倒影
			if (edge == WALL + 1 && hash(vec2(floor(cell.x / 4.0), 3.0)) < 0.55) { c.rgb = vec3(0.44, 0.60, 0.62); }  // 水碰到牆的一條細線
			if (glint_cut.y > 0.0) {
				vec4 l = texture(glint, vec2(glint_cut.x + UV.x * glint_cut.y, UV.y));
				c.rgb = mix(c.rgb, l.rgb, l.a);
			}
			// 倒影: 每兩排左右錯開整數格, 有些地方斷掉, 顏色分階
			float slip = floor(hash(vec2(floor(cell.y / 2.0), 5.0)) * 3.0) - 1.0;
			vec4 m = texture(mirror, vec2(SCREEN_UV.x + slip * SCREEN_PIXEL_SIZE.x, 1.0 - SCREEN_UV.y));
			if (m.a > 0.5 && hash(vec2(floor((cell.x + cell.y * 11.0) / 9.0), cell.y)) > 0.14) {
				vec3 e = floor(m.rgb * 10.0 + 0.5) / 10.0;
				c.rgb = mix(c.rgb, e * vec3(0.62, 0.78, 0.92), 0.58);
			}
			for (int i = 0; i < 5; i++) {  // 燈的反光: 一段一段的短線, 三個顏色
				float near = (1.0 - abs(cell.y - lamps[i].y) / 26.0) * step(0.01, lamps[i].z);
				vec2 seed = vec2(floor(cell.y / 2.0), float(i) * 13.0 + 1.0);
				if (near <= 0.0 || hash(seed) > 0.3 + near * 0.6) { continue; }
				float w = floor(1.0 + 8.0 * near * (0.4 + 0.6 * hash(seed + 1.0)));
				float dx = abs(cell.x - lamps[i].x - floor((hash(seed + 2.0) - 0.5) * 6.0));
				if (dx <= w) {
					vec3 g = dx < w * 0.4 && near > 0.4 ? vec3(1.0, 0.84, 0.5) : dx < w * 0.75 ? vec3(0.85, 0.55, 0.26) : vec3(0.45, 0.32, 0.26);
					c.rgb = mix(c.rgb, g, lamps[i].z);
				}
			}
		}
	}
	COLOR = c;
}
"""
# 亮度 → 影子: 分幾階, 沒有漸層
const INK := """
shader_type canvas_item;
render_mode blend_disabled;
uniform vec4 ink : source_color = vec4(0.05, 0.07, 0.18, 0.45);
void fragment() {
	float s = clamp(1.0 - texture(TEXTURE, UV).r, 0.0, 1.0);
	COLOR = vec4(ink.rgb, ink.a * floor(s * 4.0 + 0.5) / 4.0);
}
"""


# 一位玩家的鏡頭 (分割畫面時兩個)
class Eye:
	var ink := SubViewport.new()  # 影子圖 (2D, 把亮度換成影子)
	var view := SubViewport.new()  # 亮度 (3D)
	var cam := Camera3D.new()
	var face := TextureRect.new()
	var pool := SubViewport.new()  # 河和湖 (2D)
	var mirror := SubViewport.new()  # 水裡的倒影 (3D, 鏡頭在水面下往上看)
	var low := Camera3D.new()
	var paper := RID()  # pool 的畫布
	var waters := {}  # 圖 -> [畫布上的一項, 材質]
	var wet := false  # 這一幀有沒有水
	var shader: Shader
	var box := Rect2()  # 這張圖蓋住世界的哪一塊

	func _init(host: Node, world: World3D, under: World3D, water: Shader) -> void:
		shader = water
		view.world_3d = world
		view.positional_shadow_atlas_size = 2048
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.rotation_degrees.x = -45.0
		cam.far = FAR * 2.0
		cam.cull_mask = GROUND | SOLID | PERSON | CAR  # 影子也只算鏡頭看得到的層
		view.add_child(cam)
		ink.add_child(view)  # 放在 ink 裡面: 先畫 3D 再畫 2D, 同一幀就用得到
		ink.transparent_bg = true
		ink.disable_3d = true
		face.texture = view.get_texture()
		face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var mat := ShaderMaterial.new()
		mat.shader = Shader.new()
		mat.shader.code = INK
		face.material = mat
		ink.add_child(face)
		host.add_child(ink)
		mirror.world_3d = under
		mirror.transparent_bg = true
		mirror.positional_shadow_atlas_size = 0
		low.projection = Camera3D.PROJECTION_ORTHOGONAL
		low.rotation_degrees.x = 45.0
		low.far = FAR * 2.0
		mirror.add_child(low)
		pool.add_child(mirror)
		pool.transparent_bg = true
		pool.disable_3d = true
		host.add_child(pool)
		paper = pool.world_2d.canvas
		run(false)

	func run(on: bool) -> void:
		var mode := SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
		view.render_target_update_mode = mode
		ink.render_target_update_mode = mode
		if not on:
			pool.render_target_update_mode = mode
			mirror.render_target_update_mode = mode

	func look(at: Vector2, size: Vector2, zoom: float) -> void:
		var far := 1.0 if zoom > 0.99 else 0.75 if zoom > 0.75 else 0.5  # 拉遠時換大一號的圖; 只有三種大小, 不會每幀重開
		var dots := Vector2i((size / far / PX / 2.0).ceil()) * 2 + Vector2i(8, 8)
		if view.size != dots:
			view.size = dots
			ink.size = dots
			face.size = dots
			pool.size = dots
			mirror.size = dots
		var mid := (at / PX).round() * PX  # 對齊格子: 走路時影子的邊不會一直跳
		box = Rect2(mid - Vector2(dots) * PX / 2.0, Vector2(dots) * PX)
		cam.size = dots.y * PX / U
		cam.position = Vector3(mid.x, 0.0, mid.y * K) / U + Vector3(0, 1, 1) / K * FAR
		low.size = cam.size
		low.position = Vector3(cam.position.x, -2.0 * SINK * K / U - cam.position.y, cam.position.z)  # 對水面翻過去
		run(true)

	# 這一幀的水從頭放
	func drain() -> void:
		wet = false
		for w: Array in waters.values():
			RenderingServer.canvas_item_clear(w[0])

	# 放一塊水 (rect 是世界座標, 寬是負的就是左右翻); f: 反光用第幾格
	func pour(tex: Texture2D, glint: Texture2D, frame: float, frames: int, rect: Rect2) -> void:
		if not Rect2(rect.position, rect.size.abs()).intersects(box):
			return
		if not waters.has(tex):
			var item := RenderingServer.canvas_item_create()
			var mat := ShaderMaterial.new()
			mat.shader = shader
			mat.set_shader_parameter("mirror", mirror.get_texture())
			if glint != null:
				mat.set_shader_parameter("glint", glint.diffuse_texture if glint is CanvasTexture else glint)
			RenderingServer.canvas_item_set_parent(item, paper)
			RenderingServer.canvas_item_set_material(item, mat.get_rid())
			RenderingServer.canvas_item_set_default_texture_filter(item, RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_NEAREST)
			waters[tex] = [item, mat]
		var mat: ShaderMaterial = waters[tex][1]
		mat.set_shader_parameter("glint_cut", Vector2(frame / frames, 1.0 / frames if glint != null else 0.0))
		mat.set_shader_parameter("origin", (box.position / PX).round())
		tex.draw_rect(waters[tex][0], Rect2(((rect.position - box.position) / PX).round(), rect.size / PX), false)
		wet = true

	# 水都放好了: 沒有水就整張不畫 (省下倒影)
	func fill() -> void:
		var mode := SubViewport.UPDATE_ALWAYS if wet else SubViewport.UPDATE_DISABLED
		pool.render_target_update_mode = mode
		mirror.render_target_update_mode = mode


# 同一張圖的板子一次畫完
class Batch:
	var node := MultiMeshInstance3D.new()  # 只投影子, 鏡頭看不到
	var twin := MultiMeshInstance3D.new()  # 同一批板子, 給水面倒影看的
	var data := PackedFloat32Array()
	var n := 0
	var fresh := true


var frame_at := Vector3.INF  # 板子的範圍框以哪裡為中心
var world := World3D.new()
var under := World3D.new()  # 水裡的世界: 同樣的板子和戰車, 沒有光, 只給倒影看
var below := SubViewport.new()
var eyes: Array[Eye] = []
var actor: Actor  # 立體的戰車和猛獁
var sun := DirectionalLight3D.new()
var floor_mat := ShaderMaterial.new()
var ground := MeshInstance3D.new()
var lamps: Array[OmniLight3D] = []
var batches := {}  # 圖 -> Batch
var quad := QuadMesh.new()
var board := Shader.new()
var awake := true
static var live: Node = null  # 這一幀 2.5D 有沒有開 (Draw.world 開頭設好); null = 照原本 2D 畫


# 世界座標 (和離地多高) → 3D 座標
static func place(at: Vector2, up := 0.0) -> Vector3:
	return Vector3(at.x, up * K, at.y * K) / U


func _init() -> void:
	name = "Stage"


func _ready() -> void:
	var home := SubViewport.new()  # 3D 的東西要住在某個畫面裡; 這個畫面自己不畫
	home.world_3d = world
	home.size = Vector2i(2, 2)
	home.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(home)
	below.world_3d = under
	below.size = Vector2i(2, 2)
	below.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(below)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.WHITE
	world.environment = env
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_HARD)  # 影子邊緣一格一格, 不要糊
	RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_HARD)
	sun.shadow_enabled = true
	sun.shadow_normal_bias = 0.5
	sun.shadow_bias = 0.03
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = FAR * 1.6
	home.add_child(sun)
	for i in LAMPS:
		var l := OmniLight3D.new()
		l.omni_attenuation = 0.0  # 衰減只剩 (1 - (距離/範圍)^4)^2, 和 CATCH 裡的 want 同一條公式
		l.shadow_enabled = true
		l.shadow_bias = 0.05
		l.visible = false
		l.shadow_caster_mask = SOLID | PERSON if i == 0 else SOLID | CAR
		home.add_child(l)
		lamps.append(l)
	var plane := PlaneMesh.new()
	plane.size = Vector2(120, 120)
	floor_mat.shader = Shader.new()
	floor_mat.shader.code = CATCH
	ground.mesh = plane
	ground.material_override = floor_mat
	ground.layers = GROUND
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	home.add_child(ground)
	quad.size = Vector2.ONE
	quad.center_offset = Vector3(0, 0.5, 0)
	board.code = BOARD
	var water := Shader.new()
	water.code = WATER
	for i in 2:
		eyes.append(Eye.new(self, world, under, water))
	actor = Actor.new(self, home, world, below)


# 2.5D 關掉時整個停下來, 不花時間
func rest() -> void:
	if not awake:
		return
	awake = false
	for e in eyes:
		e.run(false)
	actor.view.render_target_update_mode = SubViewport.UPDATE_DISABLED


# 每幀畫世界之前: 鏡頭對好位置, 清空上一幀的板子。views: 每個畫面正中間看著世界的哪裡
func begin(views: Array[Vector2], size: Vector2, zoom: float) -> void:
	awake = true
	actor.view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for b: Batch in batches.values():
		b.n = 0
	for i in eyes.size():
		if i < views.size():
			eyes[i].look(views[i], size, zoom)
			eyes[i].drain()
		else:
			eyes[i].run(false)
			eyes[i].box = Rect2()
	ground.position = place(views[0].round())


# 照對照表的一格圖放板子, rect 是它畫在世界上的方框。圖下面留白的幾排去掉, 影子才會從腳底開始
func cast_img(img: Dictionary, rect: Rect2, flip := false, f := 0, up := 0.0, person := false) -> void:
	var tex: Texture2D = Sprites.textures.get(img.get("sheet", ""))
	if tex == null:
		return
	var src := Sprites.region(img, f)
	var k := rect.size.y / src.size.y
	var gap := blank(img)
	src.size.y -= gap
	rect.size.y -= gap * k
	cast(tex, src, rect, flip != img.get("faces_left", false), up, person)


static var blanks := {}  # 圖 -> 最下面幾排是空的


static func blank(img: Dictionary) -> int:
	var key: String = img.sheet if img.has("frame") else "%s%s" % [img.sheet, img.cell]
	if not blanks.has(key):
		var n := 0
		if Sprites.alphas.has(img.sheet):
			var r := Rect2i(Sprites.region(img))
			var used: Rect2i = (Sprites.alphas[img.sheet] as Image).get_region(r).get_used_rect()
			n = r.size.y - used.end.y if used.has_area() else 0
		blanks[key] = n
	return blanks[key]


# 放一片板子。rect: 圖在世界上佔的方框 (下緣 = 腳底); up: 腳底離地多高 (飛的、站在車上的)
func cast(tex: Texture2D, src: Rect2, rect: Rect2, flip := false, up := 0.0, person := false) -> void:
	var key: Variant = [tex] if person else tex
	var b: Batch = batches.get(key)
	if b == null:
		b = Batch.new()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = quad
		b.node.multimesh = mm
		var mat := ShaderMaterial.new()
		mat.shader = board
		mat.set_shader_parameter("tex", tex.diffuse_texture if tex is CanvasTexture else tex)
		b.node.material_override = mat
		b.node.layers = PERSON if person else SOLID
		b.node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		b.twin.multimesh = mm
		b.twin.material_override = mat
		b.twin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sun.get_parent().add_child(b.node)
		below.add_child(b.twin)
		batches[key] = b
	if b.data.size() < (b.n + 1) * 20:
		b.data.resize((b.n + 16) * 20)
	var o := b.n * 20
	var d := b.data
	var size := tex.get_size()
	var w := rect.size.x
	d[o] = w / U
	d[o + 1] = 0.0
	d[o + 2] = 0.0
	d[o + 3] = (rect.position.x + w / 2.0) / U
	d[o + 4] = 0.0
	d[o + 5] = rect.size.y * K / U
	d[o + 6] = 0.0
	d[o + 7] = up * K / U
	d[o + 8] = 0.0
	d[o + 9] = 0.0
	d[o + 10] = 1.0
	d[o + 11] = (rect.end.y + up) * K / U
	d[o + 12] = 1.0
	d[o + 13] = 1.0
	d[o + 14] = 1.0
	d[o + 15] = 1.0
	d[o + 16] = (src.end.x if flip else src.position.x) / size.x
	d[o + 17] = src.position.y / size.y
	d[o + 18] = (-src.size.x if flip else src.size.x) / size.x
	d[o + 19] = src.size.y / size.y
	b.n += 1


# 所有板子都放好以後: 送進 3D。lights: [[世界位置, 離地多高, 照多遠, 多亮], ...]; dark: 現在多暗; day: 白天過了多少 (0～1)
func finish(lights: Array, dark: float, day: float) -> void:
	var moved := frame_at.distance_to(ground.position) > 6.0
	if moved:
		frame_at = ground.position
	for b: Batch in batches.values():
		var mm := b.node.multimesh
		if mm.instance_count * 20 != b.data.size():
			mm.instance_count = b.data.size() / 20
		mm.visible_instance_count = b.n
		if b.node.visible != (b.n > 0):
			b.node.visible = b.n > 0
			b.twin.visible = b.n > 0
		if b.n > 0:
			mm.buffer = b.data
		if moved or b.fresh:
			b.fresh = false
			b.node.custom_aabb = AABB(frame_at - Vector3(36, 1, 36), Vector3(72, 9, 72))  # 只框鏡頭附近: 框太大, 陰影圖的深度會不夠細
			b.twin.custom_aabb = b.node.custom_aabb
	# 太陽從左前方照, 一天裡慢慢移: 早上影子長、偏右, 中午短, 傍晚又長; 晚上換成淡淡的月光
	var high := lerpf(lerpf(36.0, 52.0, sin(day * PI)), 48.0, dark)
	sun.rotation_degrees = Vector3(-high, lerpf(lerpf(-58.0, -22.0, day), 30.0, dark), 0.0)
	var bright := lerpf(1.0, 0.35, dark)
	sun.light_energy = bright
	var spots := PackedVector4Array()
	var glow := PackedFloat32Array()
	for i in LAMPS:
		var l := lamps[i]
		var on: bool = i < lights.size() and dark > 0.02
		l.visible = on
		if on:
			var p := place(lights[i][0], lights[i][1])
			l.position = p
			l.omni_range = lights[i][2] / U
			l.light_energy = lights[i][3] * dark
			spots.append(Vector4(p.x, p.y, p.z, l.omni_range))
			glow.append(l.light_energy)
		else:
			spots.append(Vector4(0, 0, 0, 1))
			glow.append(0.0)
	for eye in eyes:
		if eye.wet:
			var spots2 := PackedVector3Array()
			for i in LAMPS:
				spots2.append(Vector3(((lights[i][0] + Vector2(0, lights[i][1] + SINK * 2.0)) / PX).round().x, roundf((lights[i][0].y + lights[i][1] + SINK * 2.0) / PX), minf(dark * 1.3, 1.0)) if i < lights.size() and dark > 0.02 else Vector3.ZERO)
			for w: Array in eye.waters.values():
				w[1].set_shader_parameter("lamps", spots2)
	floor_mat.set_shader_parameter("sun", bright)
	floor_mat.set_shader_parameter("lamps", spots)
	floor_mat.set_shader_parameter("glow", glow)


# 放一塊水 (兩個鏡頭看得到的都放)
func pour(tex: Texture2D, glint: Texture2D, frame: float, frames: int, rect: Rect2) -> void:
	for e in eyes:
		if e.box.has_area():
			e.pour(tex, glint, frame, frames, rect)


# 水貼到地面上。兩個鏡頭重疊的地方貼兩次也一樣 (不透明, 內容相同)
func fill(g: CanvasItem) -> void:
	for e in eyes:
		if e.box.has_area():
			e.fill()
			if e.wet:
				g.draw_texture_rect(e.pool.get_texture(), e.box, false)


# 把影子疊到畫面上。兩個鏡頭重疊的地方只疊一次
func paint(g: CanvasItem) -> void:
	g.draw_texture_rect(eyes[0].ink.get_texture(), eyes[0].box, false)
	var b := eyes[1].box
	if not b.has_area():
		return
	for r in minus(b, eyes[0].box):
		g.draw_texture_rect_region(eyes[1].ink.get_texture(), r, Rect2((r.position - b.position) / PX, r.size / PX))


# 方框 a 扣掉方框 b 剩下的幾塊
static func minus(a: Rect2, b: Rect2) -> Array[Rect2]:
	var x := a.intersection(b)
	if not x.has_area():
		return [a]
	var out: Array[Rect2] = []
	for r in [Rect2(a.position, Vector2(a.size.x, x.position.y - a.position.y)), Rect2(a.position.x, x.end.y, a.size.x, a.end.y - x.end.y),
			Rect2(a.position.x, x.position.y, x.position.x - a.position.x, x.size.y), Rect2(x.end.x, x.position.y, a.end.x - x.end.x, x.size.y)]:
		if r.has_area():
			out.append(r)
	return out
