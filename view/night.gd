extends RefCounted
# 一天的光線: 傍晚整片偏橘, 入夜變暗偏藍紫 (只有巨獸、英雄身邊和晶簇亮著, 畫面邊緣泛紫 = 黑潮),
# 天亮時暗的退掉、亮一下。只管畫面, 不影響玩法

const D := preload("res://data.gd")
const Game := preload("res://game.gd")
const Terrain := preload("res://logic/terrain.gd")
const Sprites := preload("res://view/sprites.gd")
const Units := preload("res://view/units.gd")
const Weather := preload("res://view/weather.gd")
const Skies := preload("res://view/sky.gd")
const Camp := preload("res://view/camp.gd")
const Sim := preload("res://sim.gd")

const BEAST_LIGHT := 330.0  # 凱昀 12/15: 戰車的光太大太橘 -> 小一點、照在地上壓扁 (BEAST_FLAT)、顏色淡一點  # 巨獸身邊亮的範圍 (世界座標的距離)
const HERO_LIGHT := 150.0  # 凱昀 12/15: 油燈太亮、光不好看 -> 小一圈、弱一點 (HERO_POWER)
const HERO_POWER := 0.7
const BEAST_FLAT := 0.6
const ROUTE_LIGHT := 170.0  # 角獸王路線上的紅光 (每 120 一盞)
const CRYSTAL_LIGHT := 60.0  # 晶簇自己發的一小圈光 (小而淡: 晚上要看的是怪, 不是晶簇)
const CRYSTAL_FLAT := 0.45  # 12/15: 晶簇的光照在地上, 壓扁成橢圓 (原本是一個圓圈)
const LIGHTS := 24  # 巨獸 + 最多 4 位英雄 + 爆炸的閃光 + 畫面上的晶簇、火裂縫 (shader 的陣列就是 24 格; 原本 16: 4 人時晶簇分不到光, 有爆炸時還會一閃一閃)
const SPLIT_LIGHTS := 24  # 2 人分割畫面: 兩個畫面各算各的光, 一個最多 12 個
const FLASHES := 6  # 同時最多幾個爆炸、命中的閃光 (一個畫面)
# 光的顏色: 巨獸的燈籠偏橘、英雄偏暖白、晶簇綠; 爆炸照特效的顏色 (火是橘、冰是藍)
const BEAST_TINT := Color(1.0, 0.8, 0.58)
const HERO_TINT := Color(1.0, 0.9, 0.74)  # 英雄提油燈 (view/units.gd lantern); 凱昀 12/15 太黃 -> 偏暖白
const VENT_TINT := Color(1.0, 0.45, 0.18)  # 火裂縫的光
const CRYSTAL_TINT := Color(0.45, 1.0, 0.6)
const DUSK := 22.0  # 白天剩幾秒開始偏橘
const DARKEN := 8.0  # 白天剩幾秒開始變暗
# 每一晚的月色: 第 1 晚照舊的深藍, 一晚比一晚冷、偏紫, 最後一晚淡淡的紅月。只換顏色, 亮度差不多, 怪才看得清楚
const MOONS: Array[Vector3] = [Vector3(1.0, 1.0, 1.0), Vector3(0.86, 1.05, 1.12), Vector3(1.12, 0.95, 1.16), Vector3(1.42, 0.86, 1.08), Vector3(1.75, 0.76, 0.76)]
const DAWN := 3.0  # 天亮的過場幾秒
const MIST := 9.0  # 2.5D: 天亮後地上的薄霧幾秒散掉 (和出發前的整頓差不多長)
# 2.5D: 每張地圖白天的光 [染上的顏色, 陽光多強]。王國平原照舊的暖黃; 沼澤灰綠、陽光弱; 荒原像有煙, 影子偏紫灰
const AIRS := {"黑潮沼澤": [Vector3(0.88, 1.0, 0.92), 0.5], "灰燼荒原": [Vector3(0.98, 0.93, 1.0), 0.65]}


# 換地圖的路上慢慢從上一站的光換成下一站的
static func air_of(s: Sim) -> Array:
	var to: Array = AIRS.get(s.map, [Vector3.ONE, 1.0])
	if s.was.is_empty():
		return to
	var from: Array = AIRS.get(s.was.map, [Vector3.ONE, 1.0])
	var k := smoothstep(s.bend.x - 400.0, s.bend.y, s.beast.x)
	return [from[0].lerp(to[0], k), lerpf(from[1], to[1], k)]


const CODE := """
shader_type canvas_item;
uniform float dark = 0.0;
uniform float dusk = 0.0;
uniform float dawn = 0.0;
uniform vec2 view_size = vec2(1280.0, 800.0);
uniform int count = 0;
uniform vec2 lights[24];
uniform float reach[24];
uniform float power[24];
uniform float side[24];
uniform vec3 tints[24];
uniform float squash[24];  // 光照在地上壓扁多少 (1 = 圓的; 晶簇 0.45: 照在地面上的一片橢圓)
uniform float split = 0.0;
uniform vec2 normal = vec2(1.0, 0.0);
// 白天的光影 (凱昀 12/12: 光影做到極致): 雲影在地上慢慢飄過、左上來的暖色陽光、四個角暗一點
uniform float sun = 0.0;  // 0 不畫 ～ 1 大白天
uniform vec2 cam = vec2(0.0);  // 螢幕左上角在世界的哪裡 (雲影跟著地面走, 不是黏在螢幕上)
uniform vec2 cam2 = vec2(0.0);  // 2 人分割畫面: 2P 那一側用 2P 鏡頭的左上角 (12/15 試玩: 原本兩側都用 1P 的, 2P 那邊的雲影跟著 1P 跑)
uniform float zoom = 1.0;
uniform float rain = 0.0;  // 下雨: 沒有雲影和光斑, 整片變陰 (view/weather.gd)
uniform vec3 moon_tint = vec3(1.0);  // 每一晚的月色 (凱昀 12/25): 只染暗的地方
uniform vec3 tone = vec3(1.0);  // 現在幾點的陽光顏色 (view/sky.gd): 照得到的地方
uniform vec3 tone_dark = vec3(1.0);  // 影子裡
#ifdef LIT
uniform vec3 air = vec3(1.0);  // 這張地圖白天的光色
uniform float mist = 0.0;  // 天亮的薄霧 0～1
uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform sampler2D lit_a : filter_nearest;
uniform sampler2D lit_b : filter_nearest;  // 分割畫面: 2P 那一側
uniform vec4 box_a;  // 光的圖蓋住世界的哪一塊
uniform vec4 box_b;
uniform int fires = 0;
uniform vec3 fire[24];  // 火焰在世界的哪裡、光暈多大
uniform vec3 hue[24];
float glow_at(bool two, vec2 at) {
	return dot(two ? texture(lit_b, (at - box_b.xy) / box_b.zw).rgb : texture(lit_a, (at - box_a.xy) / box_a.zw).rgb, vec3(0.6, 0.6, 0.6));
}
#endif

float hash21(vec2 q) {
	return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 q) {
	vec2 i = floor(q);
	vec2 f = fract(q);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}


void fragment() {
	vec2 p = UV * view_size;
	float mine = dot(p - view_size * 0.5, normal) < 0.0 ? -1.0 : 1.0;
	float edge = smoothstep(0.5, 1.0, length(UV - 0.5) * 1.5);
	vec3 col = vec3(1.0, 0.4, 0.1);
	float a = 0.0;
	float both;
#ifdef LIT
	float cloudy = 0.0;
#else
	float lit = 0.0;  // 被照到多亮 (取最亮的那盞)
	float halo = 0.0;  // 靠近光源中心的光暈
	vec3 warm = vec3(0.0);  // 照到這裡的光的顏色 (各盞照亮程度加權)
	float weight = 0.0;
	// 2 人分割畫面 (split > 0): 光只照自己那一側 (side: -1 是 1P 畫面的光, 1 是 2P 畫面的光, 0 不分; normal 是分隔線的法線, 指向 2P 那一側)
	for (int i = 0; i < count; i++) {
		if (split > 0.0 && side[i] * mine < 0.0) {
			continue;
		}
		vec2 off = p - lights[i];
		off.y /= max(squash[i], 0.05);
		float r = reach[i];
		float d2 = dot(off, off);
		if (d2 >= r * r) {  // 照不到這裡: 後面都不用算 (大部分的像素只在一兩盞燈的範圍裡)
			continue;
		}
		float d = sqrt(d2);
		float q = 1.0 - (d / r) * (d / r);  // 12/19: 光從中心順順地淡出去 (原本中間一塊平的、邊緣才收, 看起來像貼上去的黃圓)
		float f = power[i] * q * q;
		lit = max(lit, f);
		warm += tints[i] * f;
		weight += f;
		float h = max(0.0, 1.0 - d / (r * 0.55));
		halo = max(halo, power[i] * h * h);
	}
	vec3 light_col = weight > 0.0 ? warm / weight : vec3(1.0);
	light_col = mix(light_col, vec3(1.0, 0.96, 0.86), clamp(halo, 0.0, 1.0) * 0.55);  // 光源正中心偏白, 往外才是燈的顏色: 有「在發光」的感覺
	// 四層由下往上疊: 傍晚的橘、夜晚的暗 (偏冷)、光源染上的顏色和光暈、天亮的光
	a = dusk * (0.26 + 0.1 * UV.y);
	float night = clamp(dark * mix(0.72, 0.08, lit) + dark * edge * 0.1, 0.0, 0.9);
	vec3 tint = mix(vec3(0.03, 0.06, 0.18), vec3(0.09, 0.02, 0.16), edge);  // 12/19: 中間偏月光的冷藍, 邊緣才是黑潮的紫
	tint *= moon_tint;
	both = night + a * (1.0 - night);
	col = mix(col, tint, night / max(both, 0.0001));
	a = both;
	float wash = clamp(dark * (lit * 0.2 + halo * 0.3), 0.0, 0.5);  // 暗處被光照到的地方染上光的顏色, 越靠近光源越濃
	both = wash + a * (1.0 - wash);
	col = mix(col, light_col, wash / max(both, 0.0001));
	a = both;
#endif
	float glow = dawn * (0.34 - 0.16 * UV.y);
	both = glow + a * (1.0 - glow);
	col = mix(col, vec3(1.0, 0.93, 0.68), glow / max(both, 0.0001));
	if (sun > 0.0) {  // 疊在最上面, 晚上 (sun 變 0) 就沒有
		vec2 w = floor((split > 0.0 && mine > 0.0 ? cam2 : cam) + p / zoom);  // 這個像素在世界的哪個像素格: 光斑、雲影跟著地面走, 一格一格的
		// 陽光從左上斜斜照下來 (和影子同一個方向 SUN): 沿著光的方向是一道一道的光束, 慢慢飄動
		vec2 across = vec2(-0.45, 0.89);
		float beam = noise(vec2(dot(w, across) / 150.0 + TIME * 0.04, 0.5)) * 0.7 + noise(vec2(dot(w, across) / 55.0 - TIME * 0.03, 3.5)) * 0.3;
		beam = smoothstep(0.5, 0.82, beam);
		// 樹蔭灑下來的光斑: 細碎的亮點和暗點
		float dapple = noise(w / 38.0 + vec2(TIME * 0.05, TIME * 0.02));
		float n = noise(w / 640.0 + vec2(TIME * 0.018, TIME * 0.007)) * 0.65 + noise(w / 260.0 + vec2(TIME * 0.03, -TIME * 0.01)) * 0.35;
		float cloud = smoothstep(0.5, 0.78, n) * 0.26;
		float r = length((UV - vec2(0.5, 0.47)) * vec2(1.15, 1.0));
		float corner = smoothstep(0.25, 0.92, r) * 0.74;  // 四周暗下去, 視線集中在中間
		cloud *= 1.0 - rain;
		float shade_amt = cloud + corner - cloud * corner;
		shade_amt = shade_amt + ((1.0 - beam) * 0.1 * (1.0 - shade_amt) + smoothstep(0.62, 0.8, dapple) * 0.06) * (1.0 - rain);
		float shadow = clamp(shade_amt, 0.0, 0.85) * sun;  // 不分階不加網點 (凱昀 12/12: 草地上不要有奇怪的格子)
#ifdef LIT
		cloudy = shadow * 0.8;  // 2.5D 有真的影子了, 四個角不用再壓那麼暗
#else
		both = shadow + a * (1.0 - shadow);
		col = mix(col, vec3(0.05, 0.05, 0.13), shadow / max(both, 0.0001));
		a = both;
		float wash_day = clamp(length(tone - 1.0) * 0.4, 0.0, 0.16) * sun;  // 平面版: 淡淡蓋一層現在的陽光顏色
		both = wash_day + a * (1.0 - wash_day);
		col = mix(col, clamp(tone * tone * tone * 0.7, 0.0, 1.0), wash_day / max(both, 0.0001));
		a = both;
		both = rain * 0.34 + a * (1.0 - rain * 0.34);
		col = mix(col, vec3(0.30, 0.36, 0.46), rain * 0.34 / max(both, 0.0001));
		a = both;
#endif
	}
#ifdef LIT
	bool two = split > 0.0 && mine > 0.0;
	vec2 spot = (two ? cam2 : cam) + p / zoom;
	vec3 seen = texture(screen, SCREEN_UV).rgb;
	float land = smoothstep(0.12, 0.02, seen.b - seen.r);  // 水面上沒有霧: 水上的光不能動 (凱昀 12/15)
	vec3 l = (two ? texture(lit_b, (spot - box_b.xy) / box_b.zw).rgb : texture(lit_a, (spot - box_a.xy) / box_a.zw).rgb) * 2.0;
	// 草、石頭、路面也有高低: 圖上亮的地方當作凸起來, 朝著燈 (光圖往哪邊變亮) 的那一面亮、背面暗
	vec2 toward = vec2(glow_at(two, spot + vec2(8.0, 0.0)) - glow_at(two, spot - vec2(8.0, 0.0)), glow_at(two, spot + vec2(0.0, 8.0)) - glow_at(two, spot - vec2(0.0, 8.0)));
	vec2 one = SCREEN_PIXEL_SIZE * 2.0 * zoom;
	const vec3 LUM = vec3(0.3, 0.6, 0.1);
	vec2 slope = vec2(dot(texture(screen, SCREEN_UV - vec2(one.x, 0.0)).rgb - texture(screen, SCREEN_UV + vec2(one.x, 0.0)).rgb, LUM), dot(texture(screen, SCREEN_UV - vec2(0.0, one.y)).rgb - texture(screen, SCREEN_UV + vec2(0.0, one.y)).rgb, LUM));
	float steep = length(toward);
	l *= 1.0 + clamp(dot(slope, toward / max(steep, 0.001)) * 2.4, -0.25, 0.4) * smoothstep(0.0, 0.10, steep) * smoothstep(0.7, 0.35, steep);  // 影子和血條的邊 (一下子變很多) 不算
	l *= mix(vec3(1.0), vec3(0.78, 0.62, 0.92), edge * (1.0 - smoothstep(0.35, 0.9, l.r)));  // 畫面邊緣泛紫 = 黑潮; 火照得到的地方不染, 不然木頭會變粉紅
	l *= mix(moon_tint, vec3(1.0), smoothstep(0.3, 0.8, l.r));  // 火把、提燈照到的地方不染
	vec3 now = seen * l;
	now.g = max(now.g, mix(now.g, now.r * 0.56, 0.85 * smoothstep(0.1, 0.7, l.r - l.b) * smoothstep(0.25, 0.42, now.g / max(now.r, 0.001))));  // 火照到紅木板是金黃的, 不是紅的; 純紅的 (頭目外框、受傷) 和本來就偏黃的不動
	float top = max(now.r, max(now.g, now.b));
	vec3 soft = now / max(top, 0.001) * (top > 0.6 ? 0.95 - 0.35 * exp((0.6 - top) / 0.35) : top);  // 太亮的地方慢慢收住, 不會一整片爆掉
	now = mix(min(now, vec3(1.0)), soft, 0.85) + max(top - 1.0, 0.0) * vec3(0.12, 0.13, 0.11);  // 最亮的往黃白走
	vec2 cell = floor(spot / 2.0);
	vec2 drift = cell * 2.0;  // 貼著地面慢慢飄的夜霧: 自己不亮, 旁邊有火就是橘的, 沒有就是淡淡的藍
	float fog = noise(drift / vec2(260.0, 150.0) + vec2(TIME * 0.022, TIME * 0.004)) * 0.6 + noise(drift / vec2(110.0, 60.0) + vec2(-TIME * 0.016, TIME * 0.006)) * 0.4;
	now += l * smoothstep(0.42, 0.95, fog) * 0.15 * land * smoothstep(1.3, 0.6, max(l.r, l.b));  // 火把旁、車上也沒有, 那裡的光才不會一明一暗
	for (int i = 0; i < fires; i++) {  // 火焰周圍的光暈: 幾階, 一格一格的
		float d = distance(cell * 2.0 + 1.0, fire[i].xy) / fire[i].z;
		if (d < 1.0) { now += hue[i] * floor((1.0 - d) * (1.0 - d) * 6.0 + 0.5) / 6.0 * 0.42; }
	}
	seen = mix(seen, now, dark);
	vec3 day = mix(seen, seen * seen * (3.0 - 2.0 * seen), 0.36);  // 白天調色: 亮的更亮、暗的更暗, 亮處偏暖、暗處偏冷
	float bright = dot(day, LUM);
	day = mix(vec3(bright), day, 1.08) * mix(vec3(0.94, 0.98, 1.08), vec3(1.07, 1.03, 0.94), smoothstep(0.12, 0.55, bright));
	seen = mix(seen, max(day, vec3(0.0)), sun * (1.0 - 0.3 * dusk));
	seen *= mix(vec3(1.0), mix(air * air * tone_dark, air * tone, smoothstep(0.12, 0.55, bright)), sun);  // 影子裡染得多一點
	seen = mix(seen, mix(vec3(dot(seen, LUM)), seen, 0.65) * vec3(0.82, 0.90, 1.0), rain);  // 陰天: 顏色淡、偏冷
	seen *= mix(vec3(1.0), vec3(0.36, 0.40, 0.60), cloudy);  // 白天的雲影、樹蔭: 乘上冷色, 顏色還是飽的
	seen = mix(seen, mix(seen * vec3(0.88, 0.72, 1.00) + vec3(0.045, 0.012, 0.085), seen * vec3(1.24, 0.91, 0.60), smoothstep(0.10, 0.42, dot(seen, LUM))), dusk * (1.0 - 0.75 * dark));  // 夕陽: 照得到的地方金黃, 影子裡偏藍紫
	float between = 4.0 * dark * (1.0 - dark);  // 太陽下山到全黑中間那幾秒 (和天剛亮時): 天空的紫紅, 不然會灰灰的
	seen = mix(seen, seen * mix(vec3(0.80, 0.88, 1.50), vec3(1.10, 0.95, 1.04), smoothstep(0.10, 0.36, dot(seen, LUM))) + vec3(0.010, 0.002, 0.045), between * 0.9);
	if (mist > 0.0) {  // 一層一層橫的薄霧, 慢慢散掉
		float bank = noise(drift / vec2(420.0, 70.0) + vec2(TIME * 0.05, 0.0)) * 0.6 + noise(drift / vec2(170.0, 34.0) - vec2(TIME * 0.04, 0.0)) * 0.4;
		seen = mix(seen, vec3(0.74, 0.82, 0.90), smoothstep(0.75 - 0.4 * mist, 1.05 - 0.3 * mist, bank) * mist * 0.34 * land);
	}
	COLOR = vec4(mix(seen, col, a), 1.0);
#else
	COLOR = vec4(col, a);
#endif
}
"""

# 2.5D 開著時的夜晚: 不是蓋一層暗色, 是把畫面乘上「照到什麼顏色的光」(view/stage.gd 的 GLOW), 所以亮的地方顏色飽、暗的地方是深藍。
# 其他 (傍晚的橘、天亮、白天的雲影) 和上面同一份
static func lit_code() -> String:
	return CODE.replace("shader_type canvas_item;", "shader_type canvas_item;\n#define LIT")


static var veil: ShaderMaterial  # 原本的夜色
static var lamplight: ShaderMaterial  # 乘光的夜色
static var dark_now := 0.0  # 現在暗到什麼程度 (0 白天 ～ 1 夜晚), 畫影子時用 (view/units.gd)
static var was_night := false
static var dawn_at := -100.0  # 上一次天亮的時間 (秒)


static func setup(shade: ColorRect) -> void:
	var shader := Shader.new()
	shader.code = CODE
	var mat := ShaderMaterial.new()
	mat.shader = shader
	shade.material = mat
	veil = mat
	lamplight = ShaderMaterial.new()
	lamplight.shader = Shader.new()
	lamplight.shader.code = lit_code()
	# 白天的陽光另外一層, 用「加亮」疊上去 (蓋上一層顏色只會變灰, 加亮才會真的發光): 光束、中間一圈暖光、光斑
	sunlight = ColorRect.new()
	sunlight.set_anchors_preset(Control.PRESET_FULL_RECT)
	sunlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var glow := Shader.new()
	glow.code = SUN_CODE
	var glow_mat := ShaderMaterial.new()
	glow_mat.shader = glow
	sunlight.material = glow_mat
	shade.add_child(sunlight)
	moonlight = ColorRect.new()
	moonlight.set_anchors_preset(Control.PRESET_FULL_RECT)
	moonlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var moon_shader := Shader.new()
	moon_shader.code = MOON_CODE
	var moon_mat := ShaderMaterial.new()
	moon_mat.shader = moon_shader
	moonlight.material = moon_mat
	shade.add_child(moonlight)


static var sunlight: ColorRect
static var moonlight: ColorRect
# 夜晚的月光 (凱昀 12/19: 光影細節做到極致): 和白天的陽光同一套做法, 方向反過來 (月亮在右上), 顏色冷藍、淡很多:
# 一道一道穿過樹梢的月光束、雲影底下沒有月光、地上細碎的月光斑、畫面下半飄著的低低一層夜霧
const MOON_CODE := """
shader_type canvas_item;
render_mode blend_add;
uniform float moon = 0.0;
uniform vec2 cam = vec2(0.0);
uniform vec2 cam2 = vec2(0.0);
uniform float split = 0.0;
uniform vec2 normal = vec2(1.0, 0.0);
uniform float zoom = 1.0;
uniform vec2 view_size = vec2(1280.0, 800.0);

float hash21(vec2 q) {
	return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 q) {
	vec2 i = floor(q);
	vec2 f = fract(q);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}


void fragment() {
	vec2 p = UV * view_size;
	vec2 w = floor((split > 0.0 && dot(p - view_size * 0.5, normal) >= 0.0 ? cam2 : cam) + p / zoom);
	vec2 across = vec2(0.45, 0.89);  // 月亮在右上: 光束的方向和陽光相反
	float beam = noise(vec2(dot(w, across) / 190.0 + TIME * 0.02, 2.5)) * 0.7 + noise(vec2(dot(w, across) / 70.0 - TIME * 0.015, 7.5)) * 0.3;
	beam = smoothstep(0.52, 0.85, beam);
	float n = noise(w / 700.0 + vec2(TIME * 0.012, -TIME * 0.005)) * 0.65 + noise(w / 280.0 + vec2(-TIME * 0.02, TIME * 0.008)) * 0.35;
	float clear = 1.0 - smoothstep(0.5, 0.78, n) * 0.85;  // 雲影底下月光暗下去
	float pool = 1.0 - smoothstep(0.0, 0.75, length((UV - vec2(0.62, 0.38)) * vec2(1.1, 1.0)));  // 畫面中間偏右上一大圈冷光
	float dapple = smoothstep(0.24, 0.08, noise(w / 34.0 + vec2(-TIME * 0.03, TIME * 0.015)));
	float m = noise(w / 230.0 + vec2(TIME * 0.02, TIME * 0.006)) * 0.6 + noise(w / 95.0 + vec2(-TIME * 0.03, TIME * 0.01)) * 0.4;
	float mist = smoothstep(0.3, 0.95, m) * (0.3 + 0.7 * UV.y);  // 夜霧: 越靠畫面下面越濃
	float light = (beam * 0.19 + pool * 0.08 + dapple * beam * 0.12) * clear;
	vec3 col = vec3(0.40, 0.56, 1.0) * light + vec3(0.30, 0.40, 0.66) * mist * 0.075;
	COLOR = vec4(col * moon, 1.0);
}
"""
const SUN_CODE := """
shader_type canvas_item;
render_mode blend_add;
uniform float sun = 0.0;
uniform vec3 hue = vec3(1.0, 0.72, 0.36);  // 陽光的顏色 (view/sky.gd)
uniform vec2 cam = vec2(0.0);
uniform vec2 cam2 = vec2(0.0);  // 2 人分割畫面時 2P 那一側用的 (同上面的夜色)
uniform float split = 0.0;
uniform vec2 normal = vec2(1.0, 0.0);
uniform float zoom = 1.0;
uniform vec2 view_size = vec2(1280.0, 800.0);

float hash21(vec2 q) {
	return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 q) {
	vec2 i = floor(q);
	vec2 f = fract(q);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}


void fragment() {
	vec2 p = UV * view_size;
	vec2 w = floor((split > 0.0 && dot(p - view_size * 0.5, normal) >= 0.0 ? cam2 : cam) + p / zoom);
	vec2 across = vec2(-0.45, 0.89);  // 和光的方向垂直: 光束沿著光的方向拉長
	float beam = noise(vec2(dot(w, across) / 150.0 + TIME * 0.04, 0.5)) * 0.7 + noise(vec2(dot(w, across) / 55.0 - TIME * 0.03, 3.5)) * 0.3;
	beam = smoothstep(0.5, 0.82, beam);
	float n = noise(w / 640.0 + vec2(TIME * 0.018, TIME * 0.007)) * 0.65 + noise(w / 260.0 + vec2(TIME * 0.03, -TIME * 0.01)) * 0.35;
	float clear = 1.0 - smoothstep(0.5, 0.78, n);  // 雲影底下沒有陽光
	float pool = 1.0 - smoothstep(0.0, 0.62, length((UV - vec2(0.42, 0.42)) * vec2(1.1, 1.0)));  // 畫面中間偏左上一大圈暖光
	float dapple = smoothstep(0.24, 0.08, noise(w / 38.0 + vec2(TIME * 0.05, TIME * 0.02)));
	float sky = 1.0 - smoothstep(0.0, 1.0, length((UV - vec2(0.05, -0.1)) * vec2(1.0, 1.3)));
	float light = (beam * 0.22 + pool * 0.14 + sky * 0.08 + dapple * beam * 0.1) * clear * sun;
	COLOR = vec4(hue * light, 1.0);
}
"""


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


# 天亮後的薄霧: 一秒半浮起來, 然後慢慢散掉
static func mist_at(since: float) -> float:
	return smoothstep(0.0, 1.5, since) * (1.0 - smoothstep(2.5, MIST, since))


static func update(g: Game, shade: ColorRect, now: float) -> void:
	var lit: bool = Sprites.back and g.stage != null and g.started  # 2.5D: 乘光
	shade.material = lamplight if lit else veil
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
	if Camp.seated():  # 選路前扎營: 天色退回快天亮的時候, 火光才看得見
		light = [Camp.DARK, 0.0, 0.0]
	dark_now = light[0]
	Weather.rain = Weather.rain_at(sim.map, sim.day, sim.night, sim.clock) if g.started else 0.0
	var sun: float = (1.0 - light[0]) if g.started and Sprites.on else 0.0
	shade.visible = light[0] > 0.0 or light[1] > 0.0 or light[2] > 0.0 or sun > 0.0
	if mat == null or not shade.visible:
		return
	var tone := Skies.tone(Skies.hour(sim)) if g.started else Skies.tone(0.45)
	mat.set_shader_parameter("tone", tone[0])
	mat.set_shader_parameter("tone_dark", tone[1])
	var zoom := g.camera.zoom.x
	var at := PackedVector2Array()
	var reach := PackedFloat32Array()
	var power := PackedFloat32Array()
	var side := PackedFloat32Array()
	var tints := PackedVector3Array()
	var flat := PackedFloat32Array()
	var flashes := flashes_of(g.fx)
	var flicker := 0.3  # 不閃 (原本 0.55 上下 0.1)
	var parts := g.split.sights(g)  # 平常一塊; 2 人分割畫面時左右各一塊, 各算各的光 (view/split.gd)
	var whole := parts.size() == 1
	for i in 0 if lit else parts.size():  # 2.5D 的光在 view/stage.gd 算, 這些光圈用不到
		var to_screen := g.get_viewport().get_canvas_transform()
		if i > 0:
			to_screen = Transform2D(0.0, Vector2(zoom, zoom), 0.0, parts[i][0].get_center() - (parts[i][1] + g.camera.offset) * zoom)  # 2P 的鏡頭和 1P 同倍率
		var area: Rect2 = Rect2(Vector2.ZERO, shade.size)  # 兩個畫面都是整個螢幕大, 各露出自己那一側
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
				power.append(1.0 if j == 0 else HERO_POWER)
				side.append(tag)
				tints.append(vec(BEAST_TINT if j == 0 else HERO_TINT))
				flat.append(BEAST_FLAT if j == 0 else 1.0)
		if Camp.seated() and Camp.stage != "out":  # 扎營的營火
			at.append(to_screen * (Camp.fire - Vector2(0, 20)))
			reach.append(210.0 * zoom)
			power.append(0.9)
			side.append(tag)
			tints.append(Vector3(1.0, 0.72, 0.42))
			flat.append(1.0)
		for p: Vector2 in Units.route_lights(sim):  # 角獸王要衝的路線自己發紅光: 頭目只在晚上來, 路線不能被夜色蓋掉
			var spot: Vector2 = to_screen * p
			if at.size() < room and area.grow(ROUTE_LIGHT * zoom).has_point(spot):
				at.append(spot)
				reach.append(ROUTE_LIGHT * zoom)
				power.append(0.6)
				side.append(tag)
				tints.append(vec(Units.ROUTE))
				flat.append(1.0)
		var used := 0
		for f: Array in flashes:  # 爆炸、砲彈落地: 短短亮一下, 把周圍照成特效的顏色
			if used >= FLASHES or at.size() >= room:
				break
			var spot: Vector2 = to_screen * (f[0] as Vector2)
			var far: float = f[1] * zoom
			if area.grow(far).has_point(spot):
				at.append(spot)
				reach.append(far)
				power.append(f[2])
				side.append(tag)
				tints.append(vec(f[3]))
				flat.append(1.0)
				used += 1
		var vent := Terrain.vent_state(sim) if not sim.vents.is_empty() else ""
		var vent_far := D.VENT_REACH * (2.6 if vent == "on" else 1.8) * zoom
		for v: Vector2 in sim.vents:  # 灰燼荒原的火裂縫: 平常暗暗的紅光, 快噴時變亮, 噴的時候照亮一大片
			if at.size() >= room:
				break
			var spot: Vector2 = to_screen * v
			if area.grow(vent_far).has_point(spot):
				at.append(spot)
				reach.append(vent_far)
				power.append(1.0 if vent == "on" else 0.55 if vent == "warn" else 0.3)
				side.append(tag)
				tints.append(vec(VENT_TINT))
				flat.append(1.0)
		var screen := area.grow(CRYSTAL_LIGHT * 1.5 * zoom)
		for c in sim.crystals:
			if at.size() >= room:
				break
			if c.has("kind"):  # 樹和石頭不發光
				continue
			var spot: Vector2 = to_screen * ((c.pos as Vector2) + Vector2(0, 16))  # 光的中心在晶簇腳下, 照在地上
			if screen.has_point(spot):
				var phase: float = c.pos.x * 0.013 + c.pos.y * 0.007  # 和 view/items.gd glow_of 同一個節奏: 晶簇亮的時候地上也亮
				at.append(spot)
				reach.append(CRYSTAL_LIGHT * 1.5 * zoom)
				power.append(flicker + 0.12 * (0.5 + 0.5 * sin(now * 1.6 + phase * 6.0)))
				side.append(tag)
				tints.append(vec(CRYSTAL_TINT))
				flat.append(CRYSTAL_FLAT)
	var count := at.size()
	at.resize(SPLIT_LIGHTS)
	reach.resize(SPLIT_LIGHTS)
	power.resize(SPLIT_LIGHTS)
	side.resize(SPLIT_LIGHTS)
	tints.resize(SPLIT_LIGHTS)
	flat.resize(SPLIT_LIGHTS)
	mat.set_shader_parameter("sun", sun)
	mat.set_shader_parameter("rain", Weather.rain)
	var corner2: Vector2 = g.split.cam.position + g.split.cam.offset - shade.size / 2.0 / zoom  # 2P 畫面左上角在世界的哪裡 (分割時才用)
	var glow_mat := sunlight.material as ShaderMaterial if sunlight != null else null
	if glow_mat != null:
		sunlight.visible = sun > 0.0
		glow_mat.set_shader_parameter("sun", sun * (1.0 - Weather.rain) * (air_of(sim)[1] if lit else 1.0))
		glow_mat.set_shader_parameter("hue", tone[2])
		glow_mat.set_shader_parameter("zoom", zoom)
		glow_mat.set_shader_parameter("cam", g.get_viewport().get_canvas_transform().affine_inverse() * Vector2.ZERO)
		glow_mat.set_shader_parameter("cam2", corner2)
		glow_mat.set_shader_parameter("split", 1.0 if g.split.active() else 0.0)
		glow_mat.set_shader_parameter("normal", g.split.toward())
		glow_mat.set_shader_parameter("view_size", shade.size)
	if moonlight != null:
		var moon_mat := moonlight.material as ShaderMaterial
		var moon: float = light[0] if g.started and Sprites.on else 0.0
		moonlight.visible = moon > 0.0
		moon_mat.set_shader_parameter("moon", moon * (0.2 * Skies.moon(sim)[1] if lit else minf(Skies.moon(sim)[1], 1.0)))  # 2.5D 的夜晚月光已經算在光裡, 這裡只留淡淡的光束
		moon_mat.set_shader_parameter("zoom", zoom)
		moon_mat.set_shader_parameter("cam", g.get_viewport().get_canvas_transform().affine_inverse() * Vector2.ZERO)
		moon_mat.set_shader_parameter("cam2", corner2)
		moon_mat.set_shader_parameter("split", 1.0 if g.split.active() else 0.0)
		moon_mat.set_shader_parameter("normal", g.split.toward())
		moon_mat.set_shader_parameter("view_size", shade.size)
	mat.set_shader_parameter("zoom", zoom)
	if not lit:
		mat.set_shader_parameter("cam", g.get_viewport().get_canvas_transform().affine_inverse() * Vector2.ZERO)
		mat.set_shader_parameter("cam2", corner2)
	mat.set_shader_parameter("dark", light[0])
	mat.set_shader_parameter("moon_tint", MOONS[clampi(sim.day, 1, MOONS.size()) - 1])
	if lit:
		mat.set_shader_parameter("air", air_of(sim)[0])
		mat.set_shader_parameter("mist", mist_at(now - dawn_at))
	mat.set_shader_parameter("dusk", light[1])
	mat.set_shader_parameter("dawn", light[2])
	mat.set_shader_parameter("view_size", shade.size)
	mat.set_shader_parameter("count", count)
	mat.set_shader_parameter("lights", at)
	mat.set_shader_parameter("reach", reach)
	mat.set_shader_parameter("power", power)
	mat.set_shader_parameter("side", side)
	mat.set_shader_parameter("tints", tints)
	mat.set_shader_parameter("squash", flat)
	mat.set_shader_parameter("split", 1.0 if g.split.active() else 0.0)
	mat.set_shader_parameter("normal", g.split.toward())



# 2.5D 的燈和燈光圖。由 Draw.world 放好這一幀的燈以後叫: update 比它早跑, 拿到的會是上一幀的, 走路時光會慢一格跟著抖
static func place(g: Game) -> void:
	var mat := lamplight
	var spots := PackedVector3Array()
	var hues := PackedVector3Array()
	for f: Array in g.stage.flames.slice(0, 24):
		spots.append(Vector3(f[0].x, f[0].y, f[1]))
		hues.append(vec(f[2]))
	mat.set_shader_parameter("fires", spots.size())
	spots.resize(24)
	hues.resize(24)
	mat.set_shader_parameter("fire", spots)
	mat.set_shader_parameter("hue", hues)
	for i in 2:
		var eye: RefCounted = g.stage.eyes[i]
		mat.set_shader_parameter("lit_b" if i == 1 else "lit_a", eye.lit.get_texture())
		mat.set_shader_parameter("box_b" if i == 1 else "box_a", Vector4(eye.box.position.x, eye.box.position.y, maxf(eye.box.size.x, 1.0), maxf(eye.box.size.y, 1.0)))
	var half := g.get_viewport_rect().size / 2.0 / g.camera.zoom.x
	mat.set_shader_parameter("cam", g.camera.position + g.camera.offset - half)
	mat.set_shader_parameter("cam2", g.split.cam.position + g.split.cam.offset - half)


static func vec(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)


# 正在爆開的大特效 (view/fx.gd 的 rings: 砲彈、隕石、火環、自爆蟲...), 越新越亮。回傳 [[位置, 範圍, 亮度, 顏色], ...], 最亮的在前面
static func flashes_of(fx) -> Array:
	var out := []
	if fx == null or fx.host != null and fx.host.settings.calm:  # 設定「減少閃光」: 爆炸不照亮周圍
		return out
	for r in fx.rings:
		if r.age < 0.0 or r.life <= 0.0 or r.r < 24.0:
			continue
		var t: float = r.age / r.life
		if t >= 1.0:
			continue
		var c: Color = r.color
		out.append([r.pos, maxf(90.0, r.r * 2.2), (1.0 - t) * (0.9 if r.big else 0.6), Color(c.r, c.g, c.b)])
	out.sort_custom(func(x: Array, y: Array) -> bool: return x[2] > y[2])
	return out
