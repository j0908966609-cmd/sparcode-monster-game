shader_type canvas_item;
// 王城的天空: 兩張天色慢慢換, 太陽、月亮照位置畫上去, 雲蓋在它們前面。每個底圖像素算一次
uniform sampler2D from_tex : filter_nearest;
uniform sampler2D to_tex : filter_nearest;
uniform sampler2D clouds : filter_nearest;
uniform sampler2D sun_tex : filter_nearest;
uniform sampler2D moon_tex : filter_nearest;
uniform vec4 seen = vec4(0.0, 0.0, 640.0, 150.0);  // 畫面看得到底圖座標的哪一塊 (左上角、寬高); 超出圖的部分左右、上下翻面接下去
uniform float turn = 0.0;  // 換了多少
uniform float cloud = 0.0;  // 天氣: 雲多厚
uniform float fog = 0.0;
uniform vec3 haze = vec3(0.8);
uniform vec3 grey = vec3(0.6);  // 陰天的雲現在的顏色
uniform float drift = 0.0;
uniform vec2 sun = vec2(0.0, 400.0);
uniform vec2 moon = vec2(0.0, 400.0);

vec4 ball(sampler2D tex, vec2 off) {
	ivec2 size = textureSize(tex, 0);
	ivec2 q = ivec2(floor(off)) + size / 2;
	return q.x < 0 || q.y < 0 || q.x >= size.x || q.y >= size.y ? vec4(0.0) : texelFetch(tex, q, 0);
}

float ring(float far, float reach) {  // 一圈一圈的光暈, 往外變淡
	float k = clamp(1.0 - far / reach, 0.0, 1.0);
	return floor(k * k * 7.0 + 0.5) / 7.0;
}

float rnd(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float soft(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(rnd(i), rnd(i + vec2(1.0, 0.0)), f.x), mix(rnd(i + vec2(0.0, 1.0)), rnd(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 cell = floor(seen.xy + UV * seen.zw);
	const vec2 full = vec2(640.0, 150.0);
	vec2 back = mod(cell, full * 2.0);
	vec2 uv = (min(back, full * 2.0 - 1.0 - back) + 0.5) / full;
	float away = floor(clamp((-cell.x - 6.0 - 10.0 * rnd(vec2(3.0, floor(cell.y / 3.0)))) / 36.0, 0.0, 1.0) * 6.0) / 6.0;  // 左邊接出去的雲: 只有接縫旁邊翻面, 再過去換成天空右半邊的雲, 不會對折
	vec2 far = vec2(fract((cell.x + 0.5) / full.x), uv.y);
	vec3 c = mix(mix(texture(from_tex, uv).rgb, texture(to_tex, uv).rgb, turn), mix(texture(from_tex, far).rgb, texture(to_tex, far).rgb, turn), away);
	vec3 open = c;
	float cover = mix(texture(clouds, uv).r, texture(clouds, far).r, away);
	float low = smoothstep(70.0, 130.0, sun.y);  // 太陽越低越橘
	vec3 warm = mix(vec3(1.0, 0.97, 0.86), vec3(1.0, 0.62, 0.28), low);
	// 陰天的雲: 一團一團慢慢長出來, 四階深淺
	vec2 at = vec2(cell.x + floor(drift), cell.y * 2.6);
	float heap = soft(at / 95.0) * 0.55 + soft(at / 38.0 + 9.0) * 0.30 + soft(at / 13.0 + 31.0) * 0.15;
	float thick = clamp((heap - 0.78 + cloud * 0.92) * 4.0, 0.0, 1.0) * smoothstep(0.0, 0.25, cloud);
	thick = floor(thick * 5.0 + 0.5) / 5.0;
	float up = (1.0 - smoothstep(140.0, 178.0, sun.y)) * (1.0 - cloud * 0.75);
	c = mix(c, warm, ring(length(cell - sun), mix(80.0, 120.0, low)) * 0.45 * up);
	c = mix(c, vec3(0.62, 0.70, 0.92), ring(length(cell - moon), 62.0) * 0.32 * (1.0 - cloud * 0.75));
	vec4 s = ball(sun_tex, cell - sun);
	vec4 m = ball(moon_tex, cell - moon);
	m.a *= 1.0 - smoothstep(0.65, 0.82, cloud);  // 陰天整顆躲在雲後面, 不會只露中間一條
	c = mix(c, s.rgb * mix(vec3(1.0), vec3(1.0, 0.86, 0.68), low), s.a);
	c = mix(c, m.rgb, m.a);
	float glow = ring(length(cell - sun), 70.0) * 0.35 * up;  // 太陽旁邊的雲被照亮
	c = mix(c, mix(open, warm, glow), max(s.a, m.a) * cover);
	vec3 mass = grey * (0.80 + 0.30 * floor(heap * 7.0) / 7.0);
	c = mix(c, mass, thick * 0.94);
	c = mix(c, haze, fog * floor(mix(0.45, 1.0, cell.y / 150.0) * 10.0) / 10.0 * 0.9);
	COLOR = vec4(c, 1.0);
}
