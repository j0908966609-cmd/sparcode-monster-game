shader_type canvas_item;
// 王城的天空: 兩張天色慢慢換, 太陽、月亮照位置畫上去, 雲蓋在它們前面。每個底圖像素算一次
uniform sampler2D from_tex : filter_nearest;
uniform sampler2D to_tex : filter_nearest;
uniform sampler2D clouds : filter_nearest;
uniform sampler2D sun_tex : filter_nearest;
uniform sampler2D moon_tex : filter_nearest;
uniform vec4 seen = vec4(0.0, 0.0, 640.0, 150.0);  // 畫面看得到底圖座標的哪一塊 (左上角、寬高); 超出圖的部分左右、上下翻面接下去
uniform float turn = 0.0;  // 換了多少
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

void fragment() {
	vec2 cell = floor(seen.xy + UV * seen.zw);
	const vec2 full = vec2(640.0, 150.0);
	vec2 back = mod(cell, full * 2.0);
	vec2 uv = (min(back, full * 2.0 - 1.0 - back) + 0.5) / full;
	vec3 c = mix(texture(from_tex, uv).rgb, texture(to_tex, uv).rgb, turn);
	vec3 open = c;
	float cover = texture(clouds, uv).r;
	float low = smoothstep(70.0, 130.0, sun.y);  // 太陽越低越橘
	vec3 warm = mix(vec3(1.0, 0.97, 0.86), vec3(1.0, 0.62, 0.28), low);
	float up = 1.0 - smoothstep(140.0, 178.0, sun.y);
	c = mix(c, warm, ring(length(cell - sun), mix(80.0, 120.0, low)) * 0.45 * up);
	c = mix(c, vec3(0.62, 0.70, 0.92), ring(length(cell - moon), 62.0) * 0.32);
	vec4 s = ball(sun_tex, cell - sun);
	vec4 m = ball(moon_tex, cell - moon);
	c = mix(c, s.rgb * mix(vec3(1.0), vec3(1.0, 0.86, 0.68), low), s.a);
	c = mix(c, m.rgb, m.a);
	float glow = ring(length(cell - sun), 70.0) * 0.35 * up;  // 太陽旁邊的雲被照亮
	c = mix(c, mix(open, warm, glow), max(s.a, m.a) * cover);
	COLOR = vec4(c, 1.0);
}
