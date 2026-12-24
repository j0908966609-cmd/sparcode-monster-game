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
const FAR := 40.0  # 鏡頭離地面多遠 (3D 單位)
const LAMPS := 5  # 會投影子的燈: 戰車 + 最多 4 位英雄
const SOLID := 1  # 會投影子的東西
const MIRROR := 2  # 只有水面倒影的鏡頭看得到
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
uniform sampler2D tex : filter_nearest;
varying flat vec4 cut;
varying flat vec4 tint;
void vertex() { cut = INSTANCE_CUSTOM; tint = COLOR; }
void fragment() {
	vec4 c = texture(tex, cut.xy + UV * cut.zw);
	if (c.a < 0.5) { discard; }
	ALBEDO = c.rgb * tint.rgb;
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
	var box := Rect2()  # 這張圖蓋住世界的哪一塊

	func _init(host: Node, world: World3D) -> void:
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
		run(false)

	func run(on: bool) -> void:
		var mode := SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
		view.render_target_update_mode = mode
		ink.render_target_update_mode = mode

	func look(at: Vector2, size: Vector2, zoom: float) -> void:
		var far := 1.0 if zoom > 0.99 else 0.75 if zoom > 0.75 else 0.5  # 拉遠時換大一號的圖; 只有三種大小, 不會每幀重開
		var dots := Vector2i((size / far / PX / 2.0).ceil()) * 2 + Vector2i(8, 8)
		if view.size != dots:
			view.size = dots
			ink.size = dots
			face.size = dots
		var mid := (at / PX).round() * PX  # 對齊格子: 走路時影子的邊不會一直跳
		box = Rect2(mid - Vector2(dots) * PX / 2.0, Vector2(dots) * PX)
		cam.size = dots.y * PX / U
		cam.position = Vector3(mid.x, 0.0, mid.y * K) / U + Vector3(0, 1, 1) / K * FAR
		run(true)


# 同一張圖的板子一次畫完
class Batch:
	var node := MultiMeshInstance3D.new()  # 只投影子, 鏡頭看不到
	var twin := MultiMeshInstance3D.new()  # 同一批板子, 給水面倒影看的
	var data := PackedFloat32Array()
	var n := 0


var world := World3D.new()
var eyes: Array[Eye] = []
var actor: Actor  # 立體的戰車和猛獁
var sun := DirectionalLight3D.new()
var floor_mat := ShaderMaterial.new()
var ground := MeshInstance3D.new()
var lamps: Array[OmniLight3D] = []
var batches := {}  # 圖 -> Batch
var quad := QuadMesh.new()
var board := Shader.new()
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
	for i in 2:
		eyes.append(Eye.new(self, world))
	actor = Actor.new(self, home, world)


# 每幀畫世界之前: 鏡頭對好位置, 清空上一幀的板子。views: 每個畫面正中間看著世界的哪裡
func begin(views: Array[Vector2], size: Vector2, zoom: float) -> void:
	for b: Batch in batches.values():
		b.n = 0
	for i in eyes.size():
		if i < views.size():
			eyes[i].look(views[i], size, zoom)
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
	var key: String = "%s%s" % [img.sheet, img.get("cell", "")]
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
		b.twin.layers = MIRROR
		b.twin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sun.get_parent().add_child(b.node)
		sun.get_parent().add_child(b.twin)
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
	for b: Batch in batches.values():
		var mm := b.node.multimesh
		if mm.instance_count * 20 != b.data.size():
			mm.instance_count = b.data.size() / 20
		mm.visible_instance_count = b.n
		b.node.visible = b.n > 0
		b.twin.visible = b.n > 0
		if b.n > 0:
			mm.buffer = b.data
			b.node.custom_aabb = AABB(ground.position - Vector3(30, 1, 30), Vector3(60, 9, 60))  # 只框鏡頭附近: 框太大, 陰影圖的深度會不夠細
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
	floor_mat.set_shader_parameter("sun", bright)
	floor_mat.set_shader_parameter("lamps", spots)
	floor_mat.set_shader_parameter("glow", glow)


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
