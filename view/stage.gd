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
const LAMPS := 6  # 夜裡會投影子的燈最多幾盞: 車邊兩支火把、最多 4 位英雄的提燈
const GLOWS := 40  # 夜裡的燈一共最多幾盞 (GLOW 裡的陣列一樣大)
const LIT := 64  # 夜裡「照到什麼顏色的光」那個畫面看的
const SOLID := 1  # 會投影子的東西
const CAR := 32  # 戰車自己一層: 車上的大燈不會被車身擋住
const GROUND := 16  # 接影子的地面
const BRIGHT := 2  # 火把自己一層: 火在它身上, 不會擋住自己的光
const DAY := 128  # 白天受光的板子 (DAY_BOARD)
const PERSON := 4  # 英雄自己一層: 手上的燈不會照出自己的影子 (不然背後黑一大塊)
const SHY := 0.8  # 怪在火光外多暗 (GLOW 的 shy)
const BACK := 256  # 樹冠的後半 (見 cast): 提燈不看這層, 不然英雄從樹後面走過去, 光會突然從左邊跳到右邊

# 地面: 每一點「照得到多少太陽」, 1 = 完全沒被擋。只用紅色那一格; 藍色留著分辨這一點是地面 (0)、板子 (1) 還是戰車和猛獁 (一半)
const CATCH := """
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
void fragment() { ALBEDO = vec3(1.0, 0.0, 0.0); }
void light() { DIFFUSE_LIGHT += vec3(ATTENUATION); }
"""
# 夜裡的光 (凱昀 12/25: 以火把的光影那個方向修到最好, 要有像素的感覺): 每一格「照到什麼顏色的光」, view/night.gd 再乘到畫面上。
# 樹、怪、人、車都在這個畫面裡, 所以站在火把後面的被照亮, 站在前面的是黑的、只有邊緣一圈亮。
# 顏色照「直接加起來就是答案」存 (先轉一次 sRGB, 畫出來剛好抵消), 存一半亮度, 才裝得下比 1 亮的光
const GLOW := """
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform sampler2D list : filter_nearest;  // 所有的燈 (一張小圖, 大家共用): 第 0 排是位置和範圍, 第 1 排是顏色和強度。第 0 格記數量: 一共幾盞、前面幾盞會投影子 (由真的燈算, 這裡只算它們的邊緣光)、接著幾盞在車上 (照不到地面)
varying vec3 at;
varying vec3 base;
varying vec3 face;
varying float wrap;  // 背光時還剩多少
uniform float shy = 0.0;  // 怪: 天空和月亮的光少掉幾成。火光外面只剩剪影和自己發亮的地方, 走進火光才看得清楚
vec3 keep(vec3 c) { c = clamp(c * 0.5, 0.0, 1.0); return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c)); }
// 一盞燈照到這裡的顏色。q: 離燈多遠 (0 ～ 1)。越遠越紅、越近越白。順順地淡出去, 不分階也不加雜點 (凱昀喜歡的樣本就是這樣); 像素感來自一格一個顏色
vec3 fire(vec3 hue, float q, float k) {
	float f = 1.0 - q * q;
	f = f * f / (1.0 + 3.2 * q * q) * k;
	return pow(max(hue, vec3(0.001)), vec3(mix(1.6, 0.72, clamp(f, 0.0, 1.0)))) * f;
}
float facing(vec3 n, float w, vec3 to) { return clamp(dot(n, to) * (1.0 - w) + w, 0.0, 1.0); }
vec3 others(vec3 pos, vec3 n, float w, float rim, bool low) {
	vec4 much = texelFetch(list, ivec2(0, 0), 0);
	int solid = int(much.y);
	int skip = low ? solid + int(much.z) : 0;
	vec3 sum = mix(vec3(0.15, 0.20, 0.36), vec3(0.16, 0.215, 0.38), clamp(n.y, 0.0, 1.0)) * (1.0 - shy);  // 夜空的藍: 朝上的面亮一點
	for (int i = skip; i < int(much.x); i++) {
		vec4 spot = texelFetch(list, ivec2(i + 1, 0), 0);
		vec3 to = spot.xyz - pos;
		float q = length(to) / spot.w;
		if (q >= 1.0) { continue; }
		vec4 hue = texelFetch(list, ivec2(i + 1, 1), 0);
		to = normalize(to);
		if (i >= solid) { sum += fire(hue.rgb, q, hue.a * facing(n, w, to)); }
		if (rim > 0.0) { sum += fire(hue.rgb, q, hue.a * 1.7 * rim * clamp(dot(normalize(n.xy + vec2(0.0, 0.001)), normalize(to.xy + vec2(0.001, 0.0))), 0.0, 1.0)); }
	}
	return sum;
}
// 這裡離火光多近 0～1 (不管面朝哪邊、有沒有被擋)
float close_to(vec3 pos) {
	float sum = 0.0;
	for (int i = 0; i < int(texelFetch(list, ivec2(0, 0), 0).x); i++) {
		vec4 spot = texelFetch(list, ivec2(i + 1, 0), 0);
		float q = min(length(spot.xyz - pos) / spot.w, 1.0);
		sum += (1.0 - q * q) * (1.0 - q * q) * texelFetch(list, ivec2(i + 1, 1), 0).a;
	}
	return smoothstep(0.15, 0.7, sum);
}
"""
# 地上的小東西 (經驗、養分) 夜裡自己的一點光: 一片貼在地上的光斑, 加進「照到什麼顏色的光」裡, 樹擋得住
const SHEEN := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
void fragment() {
	float d = distance(UV, vec2(0.5)) * 2.0;
	float f = COLOR.a > 0.5 ? max(1.0 - d * d, 0.0) : step(d, 1.0);  // a = 0: 整片一樣亮 (怪出手前的預告圈)
	ALBEDO = pow(COLOR.rgb * f * f * 0.5, vec3(2.2));
}
"""
const GLOW_LIGHT := """
void light() {
	if (LIGHT_IS_DIRECTIONAL) {  // 月光
		float s = floor(clamp(dot(face, vec3(0.33, 0.74, 0.58)) * 0.7 + 0.3, 0.0, 1.0) * ATTENUATION * 5.0 + 0.5) / 5.0 * LIGHT_COLOR.g / PI;
		DIFFUSE_LIGHT += keep(base + vec3(0.145, 0.21, 0.31) * s * (1.0 - shy));
	} else {
		float q = pow(max(1.0 - sqrt(clamp(ATTENUATION, 0.0, 1.0)), 0.0), 0.25);  // 燈的衰減是 (1 - q^4)^2 (下面 omni_attenuation = 0), 倒推回離燈多遠; 被擋住 = 最遠
		DIFFUSE_LIGHT += keep(fire(pow(LIGHT_COLOR / PI, vec3(0.4545)), q, facing(face, wrap, normalize((INV_VIEW_MATRIX * vec4(LIGHT, 0.0)).xyz))));
	}
}
"""
const GLOW_FLOOR := """
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() { ALBEDO = vec3(1.0); face = vec3(0.0, 1.0, 0.0); wrap = 0.62; base = others(at, face, wrap, 0.0, true); }
"""
# 平的圖當成有厚度的東西照: 靠近輪廓的地方往外彎 (近的看小彎, 遠的看大彎, 整棵樹冠像一顆球), 圖上亮的地方凸、暗的地方凹 (一叢一叢的葉子、石頭的稜角)
const RELIEF := """
uniform sampler2D tex : source_color, filter_nearest;
varying flat vec4 cut;  // 圖的哪一塊。取樣點常常剛好在兩格像素的交界: 固定往右下偏一點點, 才不會這一格取左邊、下一格取右邊
varying flat float self;
varying flat float lean;
// 風吹樹 (view/draw.gd 的 wind): 越高的地方往旁邊推越多, 一次推 2 (畫面上一格)
vec2 sway(vec2 uv) { return uv - vec2(floor((lean * (1.0 - uv.y) + 1.0) / 2.0) * 2.0 / (float(textureSize(tex, 0).x) * abs(cut.z)), 0.0); }
float solid_at(vec2 uv) {
	return uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0 ? 0.0 : step(0.5, texture(tex, cut.xy + uv * cut.zw).a);
}
float tall_at(vec2 uv) { return dot(texture(tex, cut.xy + clamp(uv, 0.0, 1.0) * cut.zw).rgb, vec3(0.3, 0.6, 0.1)); }
vec2 edge(vec2 uv, vec2 d) {
	return vec2(solid_at(uv - vec2(d.x, 0.0)) - solid_at(uv + vec2(d.x, 0.0)), solid_at(uv + vec2(0.0, d.y)) - solid_at(uv - vec2(0.0, d.y)));
}
vec3 relief(vec2 uv, vec2 d, vec2 near) {
	vec2 bump = vec2(tall_at(uv - vec2(d.x * 1.5, 0.0)) - tall_at(uv + vec2(d.x * 1.5, 0.0)), tall_at(uv + vec2(0.0, d.y * 1.5)) - tall_at(uv - vec2(0.0, d.y * 1.5)));
	vec2 n = near * 0.45 + edge(uv, d * 3.0) * 0.5 + edge(uv, d * 7.0) * 0.45 + edge(uv, d * 14.0) * 0.45 + clamp(bump * 2.2, vec2(-0.7), vec2(0.7));
	return normalize(vec3(n, 1.0) + vec3(0.0, 0.25, 0.0));
}
"""
# COLOR.a = 0 是自己會發光的 (火焰、血條)
const GLOW_BOARD := RELIEF + """
uniform float top = 1.7;  // 火焰多亮
varying float near_fire;
uniform float lift = 0.0;  // 英雄加亮一點: 圖小又是深色, 夜裡要找得到自己
uniform float gem = 0.0;  // 怪身上的水晶、斑紋、囊夜裡自己發亮 (多亮), 不閃
uniform bool sacs = false;  // 橘色的也亮 (自爆蟲、母巢的囊); 別的怪橘色是角和皮
// 圖上這一格是不是會發亮的顏色: 青、亮綠、洋紅、橘。回傳它的顏色, 不是就全黑
vec3 gem_at(vec2 uv) {
	vec4 t = texture(tex, cut.xy + clamp(uv, 0.0, 1.0) * cut.zw);
	vec3 c = t.rgb;
	bool on = c.g > c.r * 1.3 && c.g > 0.42 || c.r > c.g * 1.7 && c.b > c.g * 1.5 && c.r > 0.5 || c.g > c.r && c.g > c.b * 1.5 && c.g > 0.5 || sacs && c.r > 0.72 && c.r > c.b * 1.7;
	return on && t.a > 0.5 ? c : vec3(0.0);
}
void vertex() {
	cut = INSTANCE_CUSTOM + vec4(0.03 / vec2(textureSize(tex, 0)), 0.0, 0.0);
	self = 1.0 - COLOR.a;
	lean = COLOR.r;
	at = VERTEX;
	near_fire = shy > 0.0 ? close_to(at) : 0.0;  // 四個角各算一次就夠, 不用每一格算
	VERTEX += vec3(0.0, 0.11, 0.11);  // 往鏡頭靠一點 (畫面上位置不變): 不會被自己的影子蓋到
}
void fragment() {
	vec2 d = vec2(abs(dFdx(UV.x)), abs(dFdy(UV.y)));
	vec2 uv = sway(UV);
	vec4 c = texture(tex, cut.xy + uv * cut.zw);
	if (solid_at(uv) < 0.5) { discard; }
	vec2 n1 = edge(uv, d);
	face = relief(uv, d, n1);
	wrap = 0.26;
	ALBEDO = vec3(1.0);
	base = others(at, face, wrap, min(length(n1), 1.0), false) + vec3(0.05, 0.05, 0.06) * (1.0 - shy) + lift;
	base += shy * near_fire * vec3(0.46, 0.38, 0.36);  // 走進火光: 背光的那面也看得清楚是哪一種怪
	base += vec3(0.20, 0.27, 0.40) * (1.0 + 7.0 * shy) * step(0.5, dot(n1, vec2(0.45, 0.9)));  // 月光勾出上面和右邊的輪廓: 黑的怪在暗處也看得到
	if (gem > 0.0) {
		vec3 near = gem_at(UV + vec2(d.x, 0.0)) + gem_at(UV - vec2(d.x, 0.0)) + gem_at(UV + vec2(0.0, d.y)) + gem_at(UV - vec2(0.0, d.y));
		vec3 own = gem_at(UV);
		if (dot(own, vec3(1.0)) > 0.0) {
			base = max(base, pow(own / max(own.r, max(own.g, own.b)), vec3(1.6)) * gem);
			face = vec3(0.0, -1.0, 0.0);  // 不再加月光: 會變白
			wrap = 0.0;
		} else { base += near * 0.16; }  // 旁邊一格染上它的光
	}
	if (self > 0.5) { base = vec3(dot(c.rgb, vec3(0.3, 0.6, 0.1)) > 0.42 ? top : 0.72); face = vec3(0.0, -1.0, 0.0); wrap = 0.0; }
}
"""
# 白天的板子: 太陽照到哪一面 (紅)、有沒有被別的東西擋住 (綠)。COAT 再把它變成一層薄薄的明暗, 蓋在樹、石頭、怪和人身上
const DAY_BOARD := """
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled, world_vertex_coords;
varying vec3 face;
uniform float soft = 0.0;  // 英雄的陰影淡一點: 走進樹影裡也找得到自己
""" + RELIEF + """
void vertex() {
	cut = INSTANCE_CUSTOM + vec4(0.03 / vec2(textureSize(tex, 0)), 0.0, 0.0);
	self = 1.0 - COLOR.a;
	lean = COLOR.r;
	VERTEX += vec3(0.0, 0.11, 0.11);
}
void fragment() {
	vec2 d = vec2(abs(dFdx(UV.x)), abs(dFdy(UV.y)));
	vec2 uv = sway(UV);
	if (self > 0.5 || solid_at(uv) < 0.5) { discard; }
	face = relief(uv, d, edge(uv, d));
	ALBEDO = vec3(1.0);
}
void light() {
	vec3 to = normalize((INV_VIEW_MATRIX * vec4(LIGHT, 0.0)).xyz);
	DIFFUSE_LIGHT += vec3(clamp(0.5 + (dot(face, to) - dot(vec3(0.0, 0.243, 0.970), to)) * 0.6 * (1.0 - soft), 0.0, 1.0), mix(ATTENUATION, 1.0, soft), 1.0);  // 0.5 = 和正面一樣亮
}
"""
const COAT := """
shader_type canvas_item;
render_mode blend_disabled;
uniform float fade = 1.0;
void fragment() {
	vec3 c = pow(texture(TEXTURE, UV).rgb, vec3(2.2));
	float dark = max((1.0 - c.g) * 0.75, smoothstep(0.46, 0.12, c.r));  // 在別人的影子裡, 或是背光面
	float warm = smoothstep(0.56, 0.74, c.r) * c.g;
	dark = floor(dark * 5.0 + 0.5) / 5.0;
	warm = floor(warm * 3.0 + 0.5) / 3.0;
	COLOR = c.b < 0.7 ? vec4(0.0) : dark > 0.0 ? vec4(0.05, 0.07, 0.18, dark * 0.42 * fade) : vec4(1.0, 0.86, 0.55, warm * 0.20 * fade);
}
"""


# 直立的板子: 圖上透明的地方挖掉, 影子就是圖的形狀
const BOARD := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D tex : source_color, filter_nearest;
uniform float windy = 1.0;  // 水裡的倒影 = 0: 不跟著風動 (凱昀 12/15: 水面不要一直動)
varying flat vec4 cut;
varying flat float lean;
// 風吹樹 (view/draw.gd 的 wind): 越高的地方往旁邊推越多, 一次推 2 (畫面上一格)
vec2 sway(vec2 uv) { return uv - vec2(floor((lean * (1.0 - uv.y) + 1.0) / 2.0) * 2.0 / (float(textureSize(tex, 0).x) * abs(cut.z)), 0.0); }
void vertex() { cut = INSTANCE_CUSTOM + vec4(0.03 / vec2(textureSize(tex, 0)), 0.0, 0.0); lean = COLOR.r * windy; }
void fragment() {
	vec2 uv = sway(UV);
	vec4 c = texture(tex, cut.xy + uv * cut.zw);
	if (c.a < 0.5 || uv.x < 0.0 || uv.x > 1.0) { discard; }
	ALBEDO = c.rgb;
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
uniform vec3 lamps[8];  // 燈的倒影在第幾格 (x, y), 多亮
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
			c.rgb *= mix(vec3(1.0), vec3(0.80, 0.70, 0.56), dark);  // 夜裡的水比草地暗, 不要像自己在發光
			for (int i = 0; i < 8; i++) {  // 燈的反光: 一段一段的短線, 三個顏色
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
uniform float fade = 1.0;  // 入夜後影子改由夜裡的光那張圖管 (GLOW)
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float s = c.b < 0.2 ? 1.0 - c.r : 0.0;
	if (c.b >= 0.2) {  // 這一格站著東西: 用旁邊地面的影子, 不然圖的邊會多一圈沒有影子的亮點
		for (int i = 0; i < 8; i++) {
			vec4 b = texture(TEXTURE, UV + vec2(i < 4 ? float(i % 2 * 2 - 1) * float(1 + i / 2) : 0.0, i < 4 ? 0.0 : float(i % 2 * 2 - 1) * float(i / 2 - 1)) * TEXTURE_PIXEL_SIZE);
			if (b.b < 0.2) { s = max(s, 1.0 - b.r); }
		}
	}
	COLOR = vec4(ink.rgb, ink.a * fade * floor(s * 4.0 + 0.5) / 4.0);
}
"""


# 一位玩家的鏡頭 (分割畫面時兩個)
class Eye:
	var ink := SubViewport.new()  # 影子圖 (2D, 把亮度換成影子)
	var view := SubViewport.new()  # 亮度 (3D)
	var cam := Camera3D.new()
	var face := TextureRect.new()
	var coat := TextureRect.new()  # ink 的下半張: 白天蓋在樹、怪、人身上的明暗
	var pool := SubViewport.new()  # 河和湖 (2D)
	var mirror := SubViewport.new()  # 水裡的倒影 (3D, 鏡頭在水面下往上看)
	var low := Camera3D.new()
	var lit := SubViewport.new()  # 夜裡每一格照到什麼顏色的光 (3D)
	var lens := Camera3D.new()
	var sheet := Sprites.crisp(ink.get_texture())  # 貼到畫面上用的: 一格一格, 邊不要糊
	var pond := Sprites.crisp(pool.get_texture())
	var paper := RID()  # pool 的畫布
	var waters := {}  # 圖 -> [畫布上的一項, 材質]
	var wet := false  # 這一幀有沒有水
	var step := 1.0  # 現在是哪一種大小的圖 (look)
	var shader: Shader
	var box := Rect2()  # 這張圖蓋住世界的哪一塊

	func _init(host: Node, world: World3D, under: World3D, water: Shader) -> void:
		shader = water
		view.world_3d = world
		view.positional_shadow_atlas_size = 0
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.rotation_degrees.x = -45.0
		cam.far = FAR * 2.0
		cam.cull_mask = GROUND | SOLID | BRIGHT | PERSON | CAR | DAY | BACK  # 影子也只算鏡頭看得到的層 (樹冠的後半只投影子, 加了也看不到)
		view.add_child(cam)
		ink.add_child(view)  # 放在 ink 裡面: 先畫 3D 再畫 2D, 同一幀就用得到
		ink.transparent_bg = true
		ink.disable_3d = true
		for t: Array in [[face, INK], [coat, COAT]]:
			t[0].texture = view.get_texture()
			t[0].texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			var mat := ShaderMaterial.new()
			mat.shader = Shader.new()
			mat.shader.code = t[1]
			t[0].material = mat  # 要最後才掛上去: 先掛空的再填, 畫出來是沒有材質的樣子
			ink.add_child(t[0])
		host.add_child(ink)
		lit.world_3d = world
		lit.positional_shadow_atlas_size = 2048
		lens.projection = Camera3D.PROJECTION_ORTHOGONAL
		lens.rotation_degrees.x = -45.0
		lens.far = FAR * 2.0
		lens.cull_mask = LIT | SOLID | PERSON | CAR | BACK
		lit.add_child(lens)
		host.add_child(lit)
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
			lit.render_target_update_mode = mode
			pool.render_target_update_mode = mode
			mirror.render_target_update_mode = mode

	func look(at: Vector2, size: Vector2, zoom: float) -> void:
		var far := 1.0 if zoom > 0.99 else 0.75 if zoom > 0.75 else 0.5  # 拉遠時換大一號的圖; 只有三種大小, 不會每幀重開
		if far > step and zoom < (0.999 if far == 1.0 else 0.79):  # 剛好在分界來回走: 多拉近一點才換回小的, 不然一直重開
			far = step
		step = far
		var dots := Vector2i((size / far / PX / 2.0).ceil()) * 2 + Vector2i(8, 8)
		if view.size != dots:
			view.size = dots
			ink.size = dots * Vector2i(1, 2)
			face.size = dots
			coat.size = dots
			coat.position.y = dots.y
			pool.size = dots
			mirror.size = dots
			lit.size = dots
		var mid := (at / PX).round() * PX  # 對齊格子: 走路時影子的邊不會一直跳
		box = Rect2(mid - Vector2(dots) * PX / 2.0, Vector2(dots) * PX)
		cam.size = dots.y * PX / U
		cam.position = Vector3(mid.x, 0.0, mid.y * K) / U + Vector3(0, 1, 1) / K * FAR
		lens.size = cam.size
		lens.position = cam.position
		low.size = cam.size
		low.position = Vector3(cam.position.x, -2.0 * SINK * K / U - cam.position.y, cam.position.z)  # 對水面翻過去
		run(true)

	# 這一幀的水從頭放
	func drain() -> void:
		wet = false
		pool.render_target_update_mode = SubViewport.UPDATE_DISABLED  # 沒有水的地圖不會叫 fill
		mirror.render_target_update_mode = SubViewport.UPDATE_DISABLED
		for w: Array in waters.values():
			RenderingServer.canvas_item_clear(w[0])
		if waters.size() > 24:  # 換過好幾張地圖了: 舊的水圖放掉
			for w: Array in waters.values():
				RenderingServer.free_rid(w[0])
			waters.clear()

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
	var lit := MultiMeshInstance3D.new()  # 同一批板子, 夜裡受光的
	var day := MultiMeshInstance3D.new()  # 同一批板子, 白天受光的
	var data := PackedFloat32Array()
	var n := 0
	var fresh := true


# 一張圖放在哪一批、在那一批的圖上從哪裡開始
class Seat:
	var batch: Batch
	var at := Vector2.ZERO
	var size: Vector2  # 那一批的圖多大


var frame := Rect2()  # 板子的範圍框 (3D 的 x、z)
var world := World3D.new()
var under := World3D.new()  # 水裡的世界: 同樣的板子和戰車, 沒有光, 只給倒影看
var below := SubViewport.new()
var eyes: Array[Eye] = []
var actor: Actor  # 立體的戰車和猛獁
var sun := DirectionalLight3D.new()
var moon := DirectionalLight3D.new()
var floor_mat := ShaderMaterial.new()
var ground := MeshInstance3D.new()
var lamps: Array[OmniLight3D] = []
var glows: Array = []  # 這一幀夜裡的燈 [位置, 離地多高, 範圍, 強度, 顏色]
var solids: Array = []  # 其中會投影子的
var flames: Array = []  # [位置, 光暈多大, 顏色]
var decks: Array = []  # 車上的 (照不到地面)
var lights := Image.create(GLOWS + 1, 2, false, Image.FORMAT_RGBAF)
var light_list := ImageTexture.create_from_image(lights)
var glow_floor := ShaderMaterial.new()
var glow_board := Shader.new()
var day_board := Shader.new()
var plain: ImageTexture  # 一塊白的 (血條)
var batches := {}  # [圖, 規則] -> Batch
var seats := {}  # 圖 -> Seat
var quad := QuadMesh.new()
var board := Shader.new()
var awake := true
var full_night := false
var warm := 4  # 剛開始的幾幀先偷偷畫一次夜裡的光 (不顯示), 第一次天黑時才不會頓一下
const SHEENS := 400  # 最多幾顆自己發光, 再多的就不亮
var sheens := MultiMeshInstance3D.new()
var sheen_data := PackedFloat32Array()
var sheen_n := 0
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
	for l: DirectionalLight3D in [sun, moon]:
		l.shadow_enabled = true
		l.shadow_normal_bias = 0.5
		l.shadow_bias = 0.03
		l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		l.directional_shadow_max_distance = FAR * 1.6
		home.add_child(l)
	sun.light_cull_mask = GROUND | DAY | Actor.LAYER  # 戰車和猛獁的顏色也靠它 (夜裡只給平的顏色)
	moon.light_cull_mask = LIT
	moon.rotation_degrees = Vector3(-48.0, 30.0, 0.0)
	for i in LAMPS:
		var l := OmniLight3D.new()
		l.omni_attenuation = 0.0  # 衰減只剩 (1 - (距離/範圍)^4)^2, GLOW_LIGHT 從這條倒推回距離
		l.shadow_enabled = true
		l.shadow_bias = 0.05
		l.visible = false
		l.shadow_caster_mask = SOLID | CAR
		l.light_cull_mask = LIT
		home.add_child(l)
		lamps.append(l)
	var plane := PlaneMesh.new()
	plane.size = Vector2(400, 400)  # 中心跟著 1P, 2P 走很遠時腳下也要有地
	plane.subdivide_width = 49  # 陰影的偏移是在頂點上算的: 一大片沒切開的話, 影子會缺一塊, 燈下變成一個硬邊的圓
	plane.subdivide_depth = 49
	floor_mat.shader = Shader.new()
	floor_mat.shader.code = CATCH
	ground.mesh = plane
	ground.material_override = floor_mat
	ground.layers = GROUND
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	home.add_child(ground)
	var night := MeshInstance3D.new()  # 夜裡受光的地面
	glow_floor.shader = Shader.new()
	glow_floor.shader.code = GLOW + GLOW_FLOOR + GLOW_LIGHT
	glow_floor.set_shader_parameter("list", light_list)
	night.mesh = plane
	night.material_override = glow_floor
	night.layers = LIT
	night.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground.add_child(night)
	var spot := PlaneMesh.new()
	spot.size = Vector2(1.0, K) / U
	spot.material = ShaderMaterial.new()
	spot.material.shader = Shader.new()
	spot.material.shader.code = SHEEN
	sheens.multimesh = MultiMesh.new()
	sheens.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	sheens.multimesh.use_colors = true
	sheens.multimesh.mesh = spot
	sheens.multimesh.instance_count = SHEENS
	sheens.layers = LIT
	sheens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sheens.custom_aabb = AABB(Vector3(-1e5, -1.0, -1e5), Vector3(2e5, 2.0, 2e5))
	sheen_data.resize(SHEENS * 16)
	home.add_child(sheens)
	glow_board.code = GLOW.replace("cull_disabled;", "cull_disabled, world_vertex_coords;") + GLOW_BOARD + GLOW_LIGHT
	day_board.code = DAY_BOARD
	var white := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	white.fill(Color.WHITE)
	plain = ImageTexture.create_from_image(white)
	quad.size = Vector2.ONE
	quad.center_offset = Vector3(0, 0.5, 0)
	board.code = BOARD
	var water := Shader.new()
	water.code = WATER
	for i in 2:
		eyes.append(Eye.new(self, world, under, water))
	actor = Actor.new(self, home, world, below, GLOW + "//MODEL" + GLOW_LIGHT)
	for p: Actor.Part in [actor.body, actor.beast] + actor.wheels:
		p.glow.set_shader_parameter("list", light_list)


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
	glows.clear()
	solids.clear()
	decks.clear()
	flames.clear()
	sheen_n = 0
	for i in eyes.size():
		if i < views.size():
			eyes[i].look(views[i], size, zoom)
			eyes[i].drain()
		else:
			eyes[i].run(false)
			eyes[i].box = Rect2()
	ground.position = place(views[0].round())


# 照對照表的一格圖放板子, rect 是它畫在世界上的方框。圖下面留白的幾排去掉, 影子才會從腳底開始
func cast_img(img: Dictionary, rect: Rect2, flip := false, f := 0, up := 0.0, person := false, bright := false, thick := false, lean := 0.0, show := 1.0) -> void:  # show: 只有上面這麼多露出來 (從地裡冒出來、踩在水裡)
	var tex: Texture2D = Sprites.textures.get(img.get("sheet", ""))
	if tex == null:
		return
	var src := Sprites.region(img, f)
	src.size.y *= show
	var k := rect.size.y / src.size.y
	var gap := blank(img) if show >= 1.0 else 0
	src.size.y -= gap
	rect.size.y -= gap * k
	cast(tex, src, rect, flip != img.get("faces_left", false), up, person, bright, false, lean)
	if thick:
		cast(tex, Rect2(src.position + Vector2(src.size.x / 2.0, 0), src.size * Vector2(0.5, 1.0)), rect, false, up, false, false, true, lean)


static var blanks := {}  # 圖 -> 格 -> 最下面幾排是空的 (每幀每片板子都要查, 不要組字串當鑰匙)


static func blank(img: Dictionary) -> int:
	var cells: Dictionary = blanks.get_or_add(img.sheet, {})
	var key: Vector2i = img.get("cell", Vector2i(-1, -1))  # 整張一個動作的圖 (frame) 沒有 cell
	if not cells.has(key):
		var n := 0
		if Sprites.alphas.has(img.sheet):
			var r := Rect2i(Sprites.region(img))
			var used: Rect2i = (Sprites.alphas[img.sheet] as Image).get_region(r).get_used_rect()
			n = r.size.y - used.end.y if used.has_area() else 0
		cells[key] = n
	return cells[key]


# 放一片板子。rect: 圖在世界上佔的方框 (下緣 = 腳底); up: 腳底離地多高 (飛的、站在車上的)
# back: 樹冠的後半 (和正面那片垂直, 從中間往後伸), 只投影子: 樹是圓的, 光從旁邊照過來時影子才不會變成一條線
func cast(tex: Texture2D, src: Rect2, rect: Rect2, flip := false, up := 0.0, person := false, bright := false, back := false, lean := 0.0) -> void:
	var key: Variant = [tex, person, bright, back] if person or bright or back else tex  # 英雄、會發光的東西各自一批: 投影子的規則不一樣
	var seat: Seat = seats.get(key)
	if seat == null:
		seat = sit(tex, person, bright, back)
		seats[key] = seat
	var b := seat.batch
	var o := b.n * 20
	if b.data.size() < o + 20:
		b.data.resize(o + 320)
		for i in range(o, o + 320, 20):  # 每片板子都一樣的幾格只填一次 (其他沒寫到的是 0)
			b.data[i + 2] = 1.0 if back else 0.0
			b.data[i + 10] = 0.0 if back else 1.0
			b.data[i + 13] = 1.0
			b.data[i + 14] = 1.0
			b.data[i + 15] = 0.0 if bright else 1.0
	var d := b.data
	var size := seat.size
	var from := src.position + seat.at
	var w := rect.size.x
	d[o] = w / U
	d[o + 3] = (rect.position.x + w / 2.0) / U
	d[o + 5] = rect.size.y * K / U
	d[o + 7] = up * K / U
	d[o + 11] = (rect.end.y + up) * K / U
	d[o + 12] = lean
	if back:
		d[o] = 0.0
		d[o + 8] = -w / 2.0 / U
		d[o + 11] -= w / 4.0 / U
	d[o + 16] = (from.x + src.size.x if flip else from.x) / size.x
	d[o + 17] = from.y / size.y
	d[o + 18] = (-src.size.x if flip else src.size.x) / size.x
	d[o + 19] = src.size.y / size.y
	b.n += 1


# 這張圖坐哪一批: 在大圖 (Sprites.atlas) 上、規則又一樣的坐同一批, 一次畫完
func sit(tex: Texture2D, person: bool, bright: bool, back: bool) -> Seat:
	var sheet := str(Sprites.textures.find_key(tex))
	var foe := sheet.begins_with("v2_enemy") or sheet.begins_with("v2_boss")
	var sacs := sheet in ["v2_enemy_bomber", "v2_boss_broodmother", "v2_boss_broodmother_birth"]
	var seat := Seat.new()
	if Sprites.spots.has(tex):
		seat.at = Sprites.spots[tex]
		tex = Sprites.atlas
	seat.size = tex.get_size()
	var key := [tex, person, bright, back, foe, sacs]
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
		b.node.layers = BRIGHT if bright else PERSON if person else BACK if back else SOLID
		b.node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		if tex == plain:
			b.node.layers = 0  # 血條不投影子
			b.twin.layers = 0
		b.lit.multimesh = mm
		b.lit.material_override = ShaderMaterial.new()
		b.lit.material_override.shader = glow_board
		b.lit.material_override.set_shader_parameter("tex", tex.diffuse_texture if tex is CanvasTexture else tex)
		if tex == plain:
			b.lit.material_override.set_shader_parameter("top", 1.0)
		if person:
			b.lit.material_override.set_shader_parameter("lift", 0.22)
		if foe:
			b.lit.material_override.set_shader_parameter("gem", 1.3)
			b.lit.material_override.set_shader_parameter("shy", SHY)
			b.lit.material_override.set_shader_parameter("sacs", sacs)
		b.lit.material_override.set_shader_parameter("list", light_list)
		b.lit.layers = LIT
		b.lit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sun.get_parent().add_child(b.lit)
		b.day.multimesh = mm
		b.day.material_override = ShaderMaterial.new()
		b.day.material_override.shader = day_board
		b.day.material_override.set_shader_parameter("tex", tex.diffuse_texture if tex is CanvasTexture else tex)
		b.day.material_override.set_shader_parameter("soft", 0.55 if person else 0.0)
		b.day.layers = DAY
		b.day.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sun.get_parent().add_child(b.day)
		if back:
			b.lit.layers = 0
			b.day.layers = 0
			b.twin.layers = 0
		b.twin.multimesh = mm
		b.twin.material_override = mat.duplicate()
		b.twin.material_override.set_shader_parameter("windy", 0.0)
		b.twin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sun.get_parent().add_child(b.node)
		below.add_child(b.twin)
		batches[key] = b
	seat.batch = b
	return seat


# 夜裡的一盞燈。at: 腳底在哪; up: 火離地多高; far: 照多遠 (世界單位); solid: 會不會投影子 (最多 LAMPS 盞); deck: 在車上, 照不到地面; flame_up: 水裡的反光照這個高度
func lamp(at: Vector2, up: float, far: float, power: float, color: Color, solid := false, deck := false, flame_up := up) -> void:
	var l := [at, up, far, power, color, flame_up]
	if deck:
		decks.append(l)
	elif solid and solids.size() < LAMPS:
		solids.append(l)
	elif glows.size() < GLOWS - LAMPS - 2 and eyes.any(func(e: Eye) -> bool: return e.box.grow(far).has_point(at)):
		glows.append(l)


# 一團火: 周圍有一小圈光暈 (view/night.gd 畫)
func flame(at: Vector2, r: float, color: Color) -> void:
	flames.append([at, r, color])


# 自己會亮的方塊 (血條): 夜裡不變暗
func shine(rect: Rect2) -> void:
	cast(plain, Rect2(0, 0, 1, 1), rect, false, 300.0, false, true)


# 所有板子和燈都放好以後: 送進 3D。dark: 現在多暗; day: 白天過了多少 (0～1)
# 地上一個小東西自己的光, wide = 光斑多寬; tall > 0: 整片一樣亮的橢圓, 多高 (最後幾格留給它)
func sheen(at: Vector2, wide: float, color: Color, tall := 0.0) -> void:
	if sheen_n >= (SHEENS if tall > 0.0 else SHEENS - 20):
		return
	var p := place(at, 1.0)
	var k := sheen_n * 16
	sheen_data[k] = wide
	sheen_data[k + 3] = p.x
	sheen_data[k + 5] = 1.0
	sheen_data[k + 7] = p.y
	sheen_data[k + 10] = tall if tall > 0.0 else wide
	sheen_data[k + 11] = p.z
	sheen_data[k + 12] = color.r
	sheen_data[k + 13] = color.g
	sheen_data[k + 14] = color.b
	sheen_data[k + 15] = 0.0 if tall > 0.0 else 1.0
	sheen_n += 1


func finish(dark: float, day: float, sunny := 1.0, night := [0.5, 1.0]) -> void:  # sunny: 下雨時影子變淡; night: [月亮走到哪, 月光多亮] (view/sky.gd)
	sheens.visible = sheen_n > 0
	if sheen_n > 0:
		sheens.multimesh.buffer = sheen_data
		sheens.multimesh.visible_instance_count = sheen_n
	var span := Rect2(Vector2(ground.position.x, ground.position.z), Vector2.ZERO)
	if eyes[1].box.has_area():  # 2P 離很遠時框要一起蓋到
		var p := place(eyes[1].box.get_center())
		span = span.expand(Vector2(p.x, p.z))
	var moved := not frame.encloses(span.grow(30.0)) or frame.get_area() > span.grow(44.0).get_area()
	if moved:
		frame = span.grow(36.0)
	for b: Batch in batches.values():
		var mm := b.node.multimesh
		if mm.instance_count * 20 != b.data.size():
			mm.instance_count = b.data.size() / 20
		mm.visible_instance_count = b.n
		if b.node.visible != (b.n > 0):
			b.node.visible = b.n > 0
			b.twin.visible = b.n > 0
			b.lit.visible = b.n > 0
			b.day.visible = b.n > 0
		if b.n > 0:
			mm.buffer = b.data
		if moved or b.fresh:
			b.fresh = false
			b.node.custom_aabb = AABB(Vector3(frame.position.x, -1.0, frame.position.y), Vector3(frame.size.x, 9.0, frame.size.y))  # 只框鏡頭附近: 框太大, 陰影圖的深度會不夠細
			b.twin.custom_aabb = b.node.custom_aabb
			b.lit.custom_aabb = b.node.custom_aabb
			b.day.custom_aabb = b.node.custom_aabb
	# 太陽從左前方照, 一天裡慢慢移: 早上影子長、偏右, 中午短, 傍晚又長。月亮也一樣, 從右邊慢慢移到左邊。
	# 天黑、天亮時兩個各自淡入淡出, 不是同一個燈轉過去 (影子會掃過整片地)
	# 一小段一小段移: 每幀都轉一點點的話, 影子的邊整天在閃
	var at := snappedf(day, 0.01)
	sun.rotation_degrees = Vector3(-lerpf(36.0, 52.0, sin(at * PI)) + 12.0 * smoothstep(0.8, 1.0, at), lerpf(-58.0, -22.0, at), 0.0)  # 太陽快下山時影子拉得更長
	sun.shadow_enabled = dark < 1.0
	var late := snappedf(night[0], 0.02)
	moon.rotation_degrees = Vector3(-lerpf(40.0, 52.0, sin(late * PI)), lerpf(46.0, 12.0, late), 0.0)
	moon.light_energy = night[1]
	moon.visible = dark > 0.0 or warm > 0
	var spots := PackedVector4Array()
	var hues := PackedVector4Array([Vector4.ZERO])
	var all := solids + decks + glows
	for i in LAMPS:
		var l := lamps[i]
		l.visible = i < solids.size() and dark > 0.02 or warm > 0
		if i < solids.size():
			l.position = place(solids[i][0], solids[i][1])
			l.omni_range = solids[i][2] / U
			l.light_color = solids[i][4]
			l.light_energy = pow(solids[i][3], 2.2)
			l.shadow_caster_mask = SOLID | CAR if solids[i][2] < 300.0 else SOLID | CAR | PERSON | BACK  # 地上的火把也照出人影; 自己提的燈不照自己的影子
	spots.append(Vector4(all.size(), solids.size(), decks.size(), 0))
	for i in GLOWS:
		if i < all.size():
			var p := place(all[i][0], all[i][1])
			var c: Color = all[i][4]
			spots.append(Vector4(p.x, p.y, p.z, all[i][2] / U))
			hues.append(Vector4(c.r, c.g, c.b, all[i][3]))
		else:
			spots.append(Vector4(0, 0, 0, 1))
			hues.append(Vector4.ZERO)
	full_night = dark >= 1.0
	warm = maxi(0, warm - 1)
	if dark > 0.0:
		var data := spots.to_byte_array()
		data.append_array(hues.to_byte_array())
		lights.set_data(GLOWS + 1, 2, false, Image.FORMAT_RGBAF, data)
		light_list.update(lights)
	for eye in eyes:
		if not eye.box.has_area():
			continue
		eye.lit.render_target_update_mode = SubViewport.UPDATE_ALWAYS if dark > 0.0 or warm > 0 else SubViewport.UPDATE_DISABLED
		eye.view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if dark < 1.0 else SubViewport.UPDATE_DISABLED
		eye.ink.render_target_update_mode = eye.view.render_target_update_mode
		for t: TextureRect in [eye.face, eye.coat]:
			(t.material as ShaderMaterial).set_shader_parameter("fade", (1.0 - dark) * sunny)
		if eye.wet:
			var spots2 := PackedVector3Array()
			for i in 8:
				spots2.append(Vector3(((all[i][0] + Vector2(0, all[i][5] + SINK * 2.0)) / PX).round().x, roundf((all[i][0].y + all[i][5] + SINK * 2.0) / PX), minf(dark * 1.3, 1.0)) if i < all.size() and dark > 0.02 else Vector3.ZERO)
			for w: Array in eye.waters.values():
				w[1].set_shader_parameter("lamps", spots2)
				w[1].set_shader_parameter("dark", dark)


# 放一塊水 (兩個鏡頭看得到的都放)
func pour(tex: Texture2D, glint: Texture2D, frame: float, frames: int, rect: Rect2) -> void:
	for e in eyes:
		if e.box.has_area():
			e.pour(tex, glint, frame, frames, rect)


# 水貼到地面上 (一個鏡頭畫一次地面, 只貼自己那塊: 貼到另一個的會把那邊已經畫好的橋蓋掉)
func fill(g: CanvasItem, view: Rect2) -> void:
	for e in eyes:
		if e.box.has_area() and view.has_point(e.box.get_center()):
			e.fill()
			if e.wet:
				g.draw_texture_rect(e.pond, e.box, false)


# 把影子 (coat: 樹、怪、人身上的明暗) 疊到畫面上。兩個鏡頭重疊的地方只疊一次
func paint(g: CanvasItem, coat := false) -> void:
	if full_night:  # 全黑以後影子由夜裡的光那張圖管; 白天那張停在最後一格, 不能貼
		return
	for i in 2:
		var b := eyes[i].box
		if b.has_area():
			for r in [b] if i == 0 else minus(b, eyes[0].box):
				g.draw_texture_rect_region(eyes[i].sheet, r, Rect2((r.position - b.position + Vector2(0, b.size.y if coat else 0.0)) / PX, r.size / PX))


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
