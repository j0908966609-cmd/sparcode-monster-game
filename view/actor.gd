extends RefCounted
# 小方塊堆的 3D 戰車和猛獁 (模型: assets/voxel/make_voxel.py)。住在 view/stage.gd 的 3D 世界裡, 所以樹、塔、人的影子會落在它們身上。
# 另外開一張跟著戰車走的小畫面把它們畫出來, 再像一張圖一樣貼進 2D (view/beast.gd): 模型和鏡頭的位置永遠一樣, 像素不會閃。
# 只換畫面: 塔位、車身、碰撞照 data.gd, 一格都沒動

const D := preload("res://data.gd")
const MODELS := preload("res://assets/voxel/models.res")
const TEX := {
	"mammoth": [preload("res://assets/voxel/mammoth.png"), preload("res://assets/voxel/mammoth_n.png")],
	"toad": [preload("res://assets/voxel/toad.png"), preload("res://assets/voxel/toad_n.png")],
	"elk": [preload("res://assets/voxel/elk.png"), preload("res://assets/voxel/elk_n.png")],
	"strider": [preload("res://assets/voxel/strider.png"), preload("res://assets/voxel/strider_n.png")],
	"elk3d": [preload("res://assets/voxel/elk3d.png"), preload("res://assets/voxel/elk3d_n.png")],
	"strider3d": [preload("res://assets/voxel/strider3d.png"), preload("res://assets/voxel/strider3d_n.png")],
	"stag": [preload("res://assets/voxel/stag.png"), preload("res://assets/voxel/stag_n.png")],
	"wheel": [preload("res://assets/voxel/wheel.png"), preload("res://assets/voxel/wheel_n.png")],
	"wagon1": [preload("res://assets/voxel/wagon1.png"), preload("res://assets/voxel/wagon1_n.png")],
	"wagon2": [preload("res://assets/voxel/wagon2.png"), preload("res://assets/voxel/wagon2_n.png")],
	"wagon3": [preload("res://assets/voxel/wagon3.png"), preload("res://assets/voxel/wagon3_n.png")],
	"wagon4": [preload("res://assets/voxel/wagon4.png"), preload("res://assets/voxel/wagon4_n.png")],
	"wagon5": [preload("res://assets/voxel/wagon5.png"), preload("res://assets/voxel/wagon5_n.png")],
	"wheelx": [preload("res://assets/voxel/wheelx.png"), preload("res://assets/voxel/wheelx_n.png")],
	"gear_magnet": [preload("res://assets/voxel/gear_magnet.png"), preload("res://assets/voxel/gear_magnet_n.png")],
	"gear_frost": [preload("res://assets/voxel/gear_frost.png"), preload("res://assets/voxel/gear_frost_n.png")],
	"gear_herbs": [preload("res://assets/voxel/gear_herbs.png"), preload("res://assets/voxel/gear_herbs_n.png")],
	"gear_lookout": [preload("res://assets/voxel/gear_lookout.png"), preload("res://assets/voxel/gear_lookout_n.png")],
	"gear_spikes": [preload("res://assets/voxel/gear_spikes.png"), preload("res://assets/voxel/gear_spikes_n.png")],
	"gear_iron": [preload("res://assets/voxel/gear_iron.png"), preload("res://assets/voxel/gear_iron_n.png")],
}
const PX := 2.0  # 一個方塊幾個世界單位
const LAYER := 8  # 只有這裡的鏡頭看得到
const GROUND := 76.0  # 模型站的地方: 巨獸位置往下多少 (路的中間)
const DECK := preload("res://logic/deck.gd").HIGH  # 甲板離地多高 (世界單位)
const SADDLE := 144.0  # 猛獁背上的平台離地多高 (趴下時再減 down)
const MAMMOTH_X := 133.0  # 猛獁在哪 (方塊; 繩子剛好接到車頭的拉桿)
const WHEEL_Z := 32.0
const AREA := Rect2(-260, -200, 880, 368)  # 小畫面蓋住哪一塊 (相對巨獸位置)
const GEAR := {"磁鐵貨箱": "gear_magnet", "寒霧箱": "gear_frost", "尖刺護板": "gear_spikes", "瞭望台": "gear_lookout", "藥草箱": "gear_herbs", "鐵皮外殼": "gear_iron"}  # data.gd 的 PARTS -> 裝在車上的模型 (assets/voxel/gear.py)
const WEAR := [0.75, 0.5, 0.25]  # 戰車血量低到這裡就換成更破的模型
const MEND := 0.03  # 要比門檻多修好這麼多才換回來: 血量在門檻上下跳時不會一直換
const SPLIT := 272.0  # 這條線左邊是戰車, 右邊是猛獁
const STEP := 50.7 / 12.0  # 走路換一格前進多遠: 照模型的步幅算的, 腳才不會在地上滑 (步子大的巨獸格數比較多, 每格一樣遠)
const SPOKE := 30.3 / 6.0  # 輪子換一格轉過多遠
const FEET := 44.0  # 猛獁腳底在 GROUND 下面多少 (排前後用)

const LOOK := """
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform sampler2D tex : source_color, filter_nearest;
uniform sampler2D nor : filter_nearest;
uniform vec4 box;
uniform int frame = 0;
uniform float dark = 0.0;
uniform float hurt = 0.0;  // 戰車壞了多少 (0 好的 ～ 1 快沒了): 燒焦的木板, 最後裂縫裡有火
varying vec3 at;
varying float own;  // 1 = 外框、燈: 不管光 (用 EMISSION 的話, 夜裡有燈時會整個不見)
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float blob(vec2 p) {  // 平滑的雜訊 0～1
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() { at = VERTEX; }
void fragment() {
	ivec2 q = ivec2(floor(vec2(at.x, at.z - at.y) - box.xy));
	if (q.x < 0 || q.y < 0 || q.x >= int(box.z) || q.y >= int(box.w)) { discard; }
	vec2 plank = vec2(q);
	q.x += frame * int(box.z);
	vec4 c = texelFetch(tex, q, 0);
	if (c.a < 0.1) { discard; }
	NORMAL = normalize((VIEW_MATRIX * vec4(texelFetch(nor, q, 0).xyz * 2.0 - 1.0, 0.0)).xyz);
	if (hurt > 0.0 && c.a > 0.9) {
		// 一片一片不規則的焦黑, 順著木板拉長; 越壞面積越大, 快沒了的時候焦黑的邊上有斷斷續續的火星
		float n = blob(plank * vec2(0.027, 0.05)) * 0.62 + blob(plank * vec2(0.065, 0.12) + 31.0) * 0.27 + hash(plank + 7.0) * 0.11;
		float deep = n - mix(0.70, 0.50, hurt);
		if (deep > 0.0) { c.rgb *= deep > 0.055 ? vec3(0.26, 0.23, 0.25) : vec3(0.55, 0.46, 0.43); }
		if (hurt > 0.5 && deep > 0.045 && deep < 0.062 && blob(plank * 0.16 + 70.0) > 0.58) { c = vec4(0.95, 0.40, 0.10, 0.78); }
	}
	own = c.a < 0.9 ? 1.0 : 0.0;
	ALBEDO = c.rgb;
}
void light() {
	float d = dot(NORMAL, LIGHT);
	if (LIGHT_IS_DIRECTIONAL) {
		float s = floor(clamp(d * 0.75 + 0.25, 0.0, 1.0) * ATTENUATION * 5.0 + 0.5) / 5.0;
		vec3 shade = vec3(0.41, 0.39, 0.48);
		vec3 lit = vec3(1.06, 1.02, 0.94);
		DIFFUSE_LIGHT += own > 0.5 ? vec3(1.0) : mix(mix(shade, lit, s), vec3(0.97, 0.96, 1.0), dark);  // 夜裡的明暗由 stage.gd 的 GLOW 管, 這裡只給顏色
	}
}
"""

# 夜裡受光 (接在 stage.gd 的 GLOW 後面): 照方塊的面算, 油燈的玻璃自己亮
const GLOW_MODEL := """
uniform sampler2D tex : source_color, filter_nearest;
uniform sampler2D nor : filter_nearest;
uniform vec4 box;
uniform int frame = 0;
varying vec3 own_at;
void vertex() { own_at = VERTEX; at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	ivec2 q = ivec2(floor(vec2(own_at.x, own_at.z - own_at.y) - box.xy));
	if (q.x < 0 || q.y < 0 || q.x >= int(box.z) || q.y >= int(box.w)) { discard; }
	q.x += frame * int(box.z);
	vec4 c = texelFetch(tex, q, 0);
	if (c.a < 0.1) { discard; }
	face = normalize(texelFetch(nor, q, 0).xyz * 2.0 - 1.0);
	wrap = 0.3;
	ALBEDO = vec3(1.0);
	base = others(at, face, wrap, 0.0, false);
	if (c.a < 0.9 && c.r > 0.35) { base = vec3(1.1); face = vec3(0.0, -1.0, 0.0); wrap = 0.0; }
}
"""

# 白天那張光影圖裡只佔位置 (擋住後面的板子), 自己的明暗在 LOOK 裡算好了
const MASK := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D tex : source_color, filter_nearest;
uniform vec4 box;
uniform int frame = 0;
varying vec3 own_at;
void vertex() { own_at = VERTEX; }
void fragment() {
	ivec2 q = ivec2(floor(vec2(own_at.x, own_at.z - own_at.y) - box.xy));
	if (q.x < 0 || q.y < 0 || q.x >= int(box.z) || q.y >= int(box.w) || texelFetch(tex, q + ivec2(frame * int(box.z), 0), 0).a < 0.1) { discard; }
	ALBEDO = vec3(0.0, 0.0, 0.3);
}
"""


class Part:
	var node := MeshInstance3D.new()
	var shade := MeshInstance3D.new()  # 同一個形狀, 只投影子
	var twin := MeshInstance3D.new()  # 同一個形狀, 給水面倒影看的
	var plain := ShaderMaterial.new()  # 倒影用的: 不算光
	var mat := ShaderMaterial.new()
	var glow := ShaderMaterial.new()  # 夜裡受光的
	var lit := MeshInstance3D.new()
	var mask := MeshInstance3D.new()
	var hide := ShaderMaterial.new()
	var id := ""

	func off() -> void:
		for n: MeshInstance3D in [node, shade, twin, lit, mask]:
			n.visible = false

	func _init(home: Node, code: Shader, below: Node, flat_code: Shader, glow_code: Shader, mask_code: Shader) -> void:
		hide.shader = mask_code
		mask.material_override = hide
		glow.shader = glow_code
		plain.shader = flat_code
		twin.scale = Vector3(PX, PX * sqrt(2.0), PX * sqrt(2.0)) / 64.0
		twin.material_override = plain
		below.add_child(twin)
		mat.shader = code
		for n: MeshInstance3D in [node, shade]:
			n.material_override = mat
			n.scale = Vector3(PX, PX * sqrt(2.0), PX * sqrt(2.0)) / 64.0
			home.add_child(n)
		lit.material_override = glow
		lit.scale = node.scale
		lit.layers = 64  # stage.gd 的 LIT
		lit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		home.add_child(lit)
		mask.scale = node.scale
		mask.layers = 128  # stage.gd 的 DAY
		mask.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		home.add_child(mask)
		node.layers = LAYER
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY

	# origin: 3D 的原點; at: 往右、往上、往前幾個方塊
	func put(name: String, frame: int, origin: Vector3, at: Vector3, dark: float) -> void:
		var info: Dictionary = MODELS.get_meta(name)
		if id != name:
			id = name
			for m: ShaderMaterial in [mat, plain, glow, hide]:
				m.set_shader_parameter("tex", TEX[name][0])
				m.set_shader_parameter("nor", TEX[name][1])
				m.set_shader_parameter("box", Vector4(info.at.x, info.at.y, info.size.x, info.size.y))
		mat.set_shader_parameter("frame", frame)
		plain.set_shader_parameter("frame", frame)
		glow.set_shader_parameter("frame", frame)
		hide.set_shader_parameter("frame", frame)
		mat.set_shader_parameter("dark", dark)
		for n: MeshInstance3D in [node, shade, twin, lit, mask]:
			n.mesh = info.meshes[frame]
			n.position = origin + at * n.scale
			n.visible = true


static var animal := "stag"  # 哪一隻拉車: stag 骨面巨鹿 (D-079 提議中)、mammoth 猛獁、toad、elk、strider, 還有沙子軒的 3D 模型轉的 elk3d、strider3d。啟動時加 -- beast=mammoth 可以換

var view := SubViewport.new()
var sheet := preload("res://view/sprites.gd").crisp(view.get_texture())  # 貼到畫面上用的: 一格一格, 邊不要糊
var cam := Camera3D.new()
var body: Part
var beast: Part
var wheels: Array[Part] = []
const TAIL_FOOT := {"磁鐵貨箱": -18.0, "寒霧箱": 21.0}  # 箱子最前面在哪 (方塊, assets/voxel/blend/things.py)
var gear := {}  # 車廂件的名字 -> Part
var corner := Vector2.ZERO  # 小畫面左上角在世界的哪裡
var bob := 0.0  # 車身現在往上顛多少 (世界單位; 塔、人跟著動)
static var down := 0.0  # 猛獁現在趴低多少 (世界單位)
var pace := -1.0  # 走到一輪的哪裡 0～1 (-1 = 沒在走)
var last_x := 0.0
var still := 0.0  # 車停了幾秒


func _init(host: Node, home: Node, world: World3D, below: Node, glow: String) -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("beast=") and TEX.has(a.substr(6)):
			animal = a.substr(6)
	var code := Shader.new()
	code.code = LOOK
	var flat_code := Shader.new()
	flat_code.code = LOOK.substr(0, LOOK.find("void light()")).replace("ambient_light_disabled, specular_disabled", "unshaded")
	var glow_code := Shader.new()
	glow_code.code = glow.replace("//MODEL", GLOW_MODEL)
	var mask_code := Shader.new()
	mask_code.code = MASK
	body = Part.new(home, code, below, flat_code, glow_code, mask_code)
	beast = Part.new(home, code, below, flat_code, glow_code, mask_code)
	for i in 4:
		wheels.append(Part.new(home, code, below, flat_code, glow_code, mask_code))
	for part: String in GEAR:
		gear[part] = Part.new(home, code, below, flat_code, glow_code, mask_code)
	for w: Part in [body] + wheels + gear.values():
		w.shade.layers = 32
	view.world_3d = world
	view.transparent_bg = true
	view.positional_shadow_atlas_size = 0  # 燈照得到車, 但不另外算影子 (省時間)
	view.size = Vector2i(AREA.size / PX)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.rotation_degrees.x = -45.0
	cam.far = 80.0
	cam.size = AREA.size.y / 64.0
	cam.cull_mask = LAYER | 1 | 4 | 32 | 256  # 自己, 加上會投影子到車上的 (樹、塔 1, 英雄 4, 戰車 32, 樹冠的後半 256; 見 stage.gd)
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	cam.environment = env
	view.add_child(cam)
	host.add_child(view)


# lv: 戰車 0～4; rest: 0 站著 ～ 1 趴著; at: 巨獸位置
# hp: 戰車還剩幾成血; alarm: 剛被咬; worn: 破到第幾階段 (wear()); fitted: 裝了哪些車廂件; pull: 磁鐵正吸到東西
func pose(at: Vector2, lv: int, rest: float, now: float, dt: float, dark: float, hp := 1.0, alarm := false, worn := 0, fitted: Array[String] = [], pull := false) -> void:
	still = 0.0 if absf(at.x - last_x) > 0.001 else still + dt
	last_x = at.x
	var on := still < 0.15 and rest < 0.05
	var walk: int = MODELS.get_meta(animal).meshes.size() - 4  # 前面都是走路, 最後 4 格: 站著、蹲到一半、趴著、趴著吸氣
	var lie := 0 if rest < 0.3 else 1 if rest < 0.75 else 3 if sin(now * 1.4) > 0.3 else 2
	if alarm and lie > 1:  # 睡著時被咬: 半站起來, 睜開眼睛
		lie = 1
	var broken := clampf((0.6 - hp) / 0.6, 0.0, 1.0) * 0.6  # 模型自己會破, 焦黑淡一點才看得到
	body.mat.set_shader_parameter("hurt", broken)
	bob = PX if on and fposmod(at.x, 46.0) < 9.0 else 0.0  # 路不平: 車身偶爾顛一下, 輪子不動
	pace = posmod(floori(at.x / STEP), walk) / float(walk) if on else -1.0
	down = 0.0 if on else [0.0, 7.0, 14.0, 13.0][lie] * PX
	var p := at.round()
	corner = p + AREA.position
	var k := sqrt(2.0)
	var origin := Vector3(p.x, 0.0, (p.y + GROUND) * k) / 64.0
	var mid := corner + AREA.size / 2.0
	cam.position = Vector3(mid.x, 0.0, mid.y * k) / 64.0 + Vector3(0, 1, 1) / k * 40.0
	body.put("wagon%d" % (lv + 1), worn, origin, Vector3(0, bob / PX, 0), dark)
	beast.put(animal, posmod(floori(at.x / STEP), walk) if on else walk + lie, origin, Vector3(MAMMOTH_X, 0, 0), dark)
	var spots: Array = MODELS.get_meta("wheels")[lv]
	for i in wheels.size():
		var w := wheels[i]
		if i < spots.size():
			var bad := wheel_bad(i, spots.size(), worn)
			w.put("wheelx" if bad else "wheel", posmod(floori(at.x / SPOKE), 48 if bad else 6), origin, Vector3(spots[i], 0, WHEEL_Z - D.WAGON_TRIM[lv] / PX), dark)
		else:
			w.off()
	for part: String in gear:
		var p2: Part = gear[part]
		if not fitted.has(part):
			p2.off()
			continue
		if p2.id == "":  # 夜裡的燈: 和車身看同一張表 (stage.gd 只給了車身、巨獸、輪子)
			p2.glow.set_shader_parameter("list", body.glow.get_shader_parameter("list"))
		p2.put(GEAR[part], gear_frame(part, lv, pull), origin, gear_at(part, lv) + Vector3(0, bob / PX, 0), dark)


# 戰車破到第幾階段: 0 完好、1～3 = 血量 75%、50%、25% 以下。was: 原本是第幾階段
static func wear(was: int, hp: float) -> int:
	var n := 0
	for i in WEAR.size():
		if hp <= WEAR[i] + (MEND if i < was else 0.0):
			n = i + 1
	return n


# 第 i 個輪子是不是壞的: 50% 以下車頭那個 (只有一對輪子的小車還撐著), 25% 以下全部
static func wheel_bad(i: int, many: int, worn: int) -> bool:
	return worn >= 3 or worn == 2 and many > 1 and i == many - 1


# 車廂件的原點離戰車的原點幾個方塊: 磁鐵、寒霧掛在車尾, 藥草、瞭望台靠車頭; 小車比較窄, 前面的往後縮
static func gear_at(part: String, lv: int) -> Vector3:
	var r: Rect2 = D.WAGON_BODY[lv]
	var tail := ceilf(r.position.x / PX)
	var head := r.end.x / PX - 1.0
	match part:
		"磁鐵貨箱": return Vector3(tail, 0, -6)  # 往後挪一點, Lv1 的寒霧箱才不會擋到它
		"寒霧箱": return Vector3(tail, 0, -D.WAGON_TRIM[lv] / PX)
		"藥草箱": return Vector3(head, 0, -D.WAGON_TRIM[lv] / PX / 2.0)
		"瞭望台": return Vector3(head, 0, 0)
	return Vector3.ZERO


static func gear_frame(part: String, lv: int, pull: bool) -> int:
	return lv if part == "尖刺護板" or part == "鐵皮外殼" else int(part == "磁鐵貨箱" and pull)


const HOOVES: Array[float] = [325.0, 440.0]  # 猛獁靠近鏡頭那兩隻腳大約在哪 (相對巨獸位置)
# 其他幾隻的腿分得開, 腳下的暗影要跟著腳走: [後腳、前腳站著時在哪 (方塊), 踩在地上佔走一輪的幾成, 暗影多寬, 腳底比猛獁高多少]。和 assets/voxel/beasts.py、glb.py 同一套算法
# (stag 的腳在 SIX, 這裡只用踩地幾成和暗影多寬)
const PAWS := {"toad": [12.0, 112.0, 0.7, 44.0, 0.0], "elk": [16.0, 95.0, 0.65, 28.0, 14.0], "strider": [16.0, 92.0, 0.62, 26.0, 12.0],
	"elk3d": [17.0, 91.0, 0.65, 30.0, 12.0], "strider3d": [18.0, 86.0, 0.62, 28.0, 12.0], "stag": [8.0, 114.0, 0.65, 36.0, 14.0]}
# 六隻腳的: 每隻腳 [站著時在哪, 走路時中心再往前幾個方塊, 走到一輪的哪裡, 腳底比猛獁高多少], 和 assets/voxel/cutout.py 的 FEET 一樣
const SIX := {"stag": [[41.0, 0.0, 0.5, 52.0], [77.0, 0.0, 0.17, 52.0], [98.0, 0.0, 0.83, 52.0], [8.0, 3.0, 0.0, 14.0], [60.0, 0.0, 0.67, 14.0], [114.0, -5.0, 0.33, 14.0]]}
# 平台分高低兩層的: [台階從哪裡開始, 到哪裡是高台 (相對巨獸位置), 高台高多少], 和 make_voxel.py 的 STEPS 一樣
const TIERS := {"stag": [388.0, 400.0, 20.0]}
# 身上掛的燈籠 (和模型上的位置一樣): [x, 站著時火在哪 (相對巨獸位置), 地上的光多亮, 趴下時跟著往下幾倍 (低頭會再低一點), 走路時會擺的: 擺動差多少 (和 assets/voxel/cutout.py 一樣), 光暈多大]
const LANTERNS := {"elk3d": [[338.0, 32.0, 0.45, 1.0], [424.0, 32.0, 0.45, 1.0]], "stag": [[478.0, 47.0, 0.55, 1.54, 0.0, 24.0], [500.0, 9.0, 0.0, 1.54, 1.4, 13.0]]}
const MOUTH := {"stag": Vector2(560, -75)}  # 大吼從哪裡出來 (相對巨獸位置); 沒寫的用猛獁的 Sprites.HORSE_AT


# 站在巨獸背上 x 這裡 (相對巨獸位置) 比低的那層高多少: 走上台階慢慢變高。只是畫面, 規則 (logic/deck.gd) 還是一整塊平台
static func lift(x: float) -> float:
	var t: Array = TIERS.get(animal, [0.0, 1.0, 0.0])
	return t[2] * clampf(inverse_lerp(t[0], t[1], x), 0.0, 1.0)


# 每隻腳 (不是六隻腳的只算靠近鏡頭那兩隻) 現在踩在哪: [x (相對巨獸位置), 暗影多寬, 往上多少]
func hooves() -> Array:
	if not PAWS.has(animal):
		return HOOVES.map(func(x: float) -> Array: return [x, 44.0, 0.0])
	var p: Array = PAWS[animal]
	var out := []
	for foot: Array in SIX.get(animal, [[p[0], 0.0, 0.0, p[4]], [p[1], 0.0, 0.25, p[4]]]):
		var x: float = (MAMMOTH_X + foot[0] + (foot[1] if pace >= 0.0 else 0.0)) * PX
		if pace >= 0.0:
			var t := fposmod(pace + foot[2], 1.0)
			var far: float = (MODELS.get_meta(animal).meshes.size() - 4) * STEP * p[2]
			x += far * (0.5 - t / p[2]) if t < p[2] else far * (smoothstep(p[2], 1.0, t) - 0.5)
		out.append([x, p[3], foot[3]])
	return out


# 輪子在畫面上碰到地的那一排 (相對巨獸位置)
static func wheel_foot(lv: int) -> float:
	return 156.0 - D.WAGON_TRIM[lv]


# 每個輪子的中心在哪 (相對巨獸位置)
static func wheels_at(lv: int) -> Array:
	return (MODELS.get_meta("wheels")[lv] as Array).map(func(x: float) -> float: return x * PX)


# 猛獁在世界上佔的方框
func beast_box() -> Rect2:
	return Rect2(corner.x + SPLIT - AREA.position.x, corner.y, AREA.end.x - SPLIT, AREA.size.y)


# 掛在車尾的箱子 (磁鐵、寒霧): [腳底的 y, 在畫面上的框]。人走到箱子後面要被擋住 (Draw.depth); 只算車身外面那一段
func tail_boxes(sim: Object) -> Array:
	var list := []
	for part: String in TAIL_FOOT:
		if sim.parts.has(part):
			var info: Dictionary = MODELS.get_meta(GEAR[part])
			var at := gear_at(part, sim.wagon_lv)
			var spot: Vector2 = corner - AREA.position + Vector2(0, GROUND) + (info.at + Vector2(at.x, at.z - at.y)) * PX
			var r := Rect2(spot, info.size * PX)
			r.end.x = minf(r.end.x, corner.x - AREA.position.x + D.WAGON_BODY[sim.wagon_lv].position.x)
			r.position = corner + ((r.position - corner) / PX).round() * PX
			r.size = (r.size / PX).round() * PX
			list.append([corner.y - AREA.position.y + GROUND + (at.z + TAIL_FOOT[part]) * PX, r])
	return list


# 現在這位英雄離地多高 (站在甲板、樓梯上, 或正在跳下車)
static func deck(sim: Object) -> float:
	return DECK * preload("res://logic/deck.gd").height(sim)


# 貼戰車 (猛獁排前後, 由 Draw.depth 貼)
func paint_wagon(g: CanvasItem) -> void:
	var w := SPLIT - AREA.position.x
	g.draw_texture_rect_region(sheet, Rect2(corner, Vector2(w, AREA.size.y)), Rect2(0, 0, w / PX, AREA.size.y / PX))
