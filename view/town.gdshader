shader_type canvas_item;
// 王城的日夜和四季: 圖都是傍晚畫的, 這裡把同一張圖換成早晨、白天、晚上的光, 春夏秋冬的草木和雪。
// 每個底圖像素 (cell) 算一次, 不會出現比像素更細的東西。
// 畫的時候用透明度當記號: 0～1 一般; 1～2 自己會發光 (不變暗); 2～3 不受季節影響 (人、水、煙)
uniform vec2 origin;
uniform float zoom = 2.0;
uniform vec3 gain = vec3(1.0);
uniform float fade = 0.0;  // 顏色淡多少
uniform float dark = 0.0;
uniform int season = 1;
uniform vec4 lamps[16];  // 燈: x, y, 照多遠, 多亮
uniform int lamp_count = 0;
uniform vec4 beam = vec4(1.0, 1.0, 1.0, 0.0);  // 太陽、月亮照在邊緣的顏色, 多亮
uniform vec2 beam_side = vec2(-1.0, -1.0);  // 光從哪邊來
uniform float slant = 0.0;  // 靠光那半邊亮、另一半邊暗多少
uniform float mist = 0.0;  // 清晨山谷的霧
uniform float shade = 0.0;  // 白天雲的影子
uniform float drift = 0.0;  // 雲影飄到哪
varying vec2 place;
varying flat float mode;

float rnd(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float soft(vec2 p) {  // 連成一片的雜點
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(rnd(i), rnd(i + vec2(1.0, 0.0)), f.x), mix(rnd(i + vec2(0.0, 1.0)), rnd(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	mode = max(ceil(COLOR.a - 0.001) - 1.0, 0.0);
	COLOR.a -= mode;
	place = (VERTEX - origin) / zoom;
}

void fragment() {
	vec4 c = COLOR;
	if (mode < 0.5 || mode > 1.5) {
		vec2 cell = floor(place);
		float lum = dot(c.rgb, vec3(0.3, 0.59, 0.11));
		if (mode < 0.5) {
			bool leaf = c.g > c.r * 0.86 && c.g > c.b * 1.22 && c.g > 0.12;
			float patchy = soft(cell / 9.0) * 0.7 + soft(cell / 3.0) * 0.3;
			if (season == 0 && leaf) {
				c.rgb = mix(c.rgb, vec3(lum * 0.92, lum * 1.24, lum * 0.52), 0.65);
				if (lum > 0.3 && rnd(cell) > 0.965) { c.rgb = vec3(0.93, 0.72, 0.76); }
			} else if (season == 2 && leaf) {
				vec3 gold = mix(vec3(1.45, 0.88, 0.32), vec3(1.62, 0.66, 0.30), step(0.5, rnd(floor(cell / 11.0))));
				c.rgb = mix(c.rgb, lum * gold, 0.85);
			} else if (season == 3) {
				bool top = texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a < 0.5 || texture(TEXTURE, UV - vec2(0.0, 2.0 * TEXTURE_PIXEL_SIZE.y)).a < 0.5;
				bool land = TEXTURE_PIXEL_SIZE.y > 0.0024 && TEXTURE_PIXEL_SIZE.y < 0.0026;  // 底圖和兩邊的延伸 (400 高), 不是一棟建築
				bool wall = land ? cell.y < 126.0 && cell.x > 436.0 && cell.x < 588.0 : cell.x < 144.0 && cell.y < 300.0;  // 城堡、城門的石牆不積雪, 只有頂上有
				bool grass = wall ? c.g > c.r * 0.74 && c.g > c.b * 1.5 : c.g > c.r * 0.80 && c.g > c.b * 1.16;
				bool slate = !grass && !wall && c.b > c.r * 0.74 && lum > 0.13 && lum < 0.50;
				bool earth = !wall && c.r > c.b * 1.3 && lum > 0.30;
				vec3 snow = mix(vec3(0.36, 0.38, 0.46), vec3(0.90, 0.89, 0.87), clamp(lum * 2.0 - 0.08, 0.0, 1.0));
				if (top) { c.rgb = vec3(0.89, 0.89, 0.90); }
				else if (grass) { c.rgb = mix(c.rgb, snow, lum < 0.14 ? 0.5 : 0.88); }
				else if (slate) { c.rgb = mix(c.rgb, mix(vec3(0.58, 0.61, 0.68), vec3(0.90, 0.90, 0.90), lum * 2.2), land ? 0.78 : patchy > 0.34 ? 0.88 : 0.12); }
				else if (earth) { c.rgb = mix(c.rgb, snow, patchy + (rnd(cell) - 0.5) * 0.14 > 0.60 ? 0.86 : 0.08); }
			}
			lum = dot(c.rgb, vec3(0.3, 0.59, 0.11));
		}
		vec3 now = mix(c.rgb, vec3(lum), fade) * gain;
		if (mode < 0.5) {
			now *= 1.0 + slant * beam_side.x * (cell.x / 320.0 - 1.0);
			if (shade > 0.0) { now *= 1.0 - shade * smoothstep(120.0, 175.0, cell.y) * floor(smoothstep(0.50, 0.68, soft(vec2(cell.x + drift, cell.y * 2.2) / 90.0)) * 4.0) / 4.0; }
			// 邊緣往光的那邊是空的 = 照得到
			if (beam.a > 0.01 && texture(TEXTURE, UV + beam_side * TEXTURE_PIXEL_SIZE).a < 0.5) { now = mix(now, beam.rgb * (0.45 + lum), beam.a * (cell.y < 148.0 && cell.x < 300.0 ? 0.25 : season == 3 ? 0.45 : 1.0)); }  // 遠山的稜線淡一點; 冬天頂上已經有雪, 再加滿就像描邊
			float low = smoothstep(120.0, 170.0, cell.y) * (1.0 - smoothstep(200.0, 262.0, cell.y));
			now = mix(now, vec3(0.80, 0.76, 0.80), mist * floor(low * (0.4 + 0.6 * soft(vec2(cell.x - drift, cell.y * 3.0) / 60.0)) * 6.0) / 6.0);
		}
		if (dark > 0.01) {  // 燈照到的地方回到原本的顏色, 一階一階, 邊緣碎碎的
			float near = 0.0;
			for (int i = 0; i < lamp_count; i++) {
				vec2 d = (cell - lamps[i].xy) * vec2(1.0, 1.5);
				near = max(near, (1.0 - length(d) / lamps[i].z) * lamps[i].w);
			}
			near = clamp(floor((near + (rnd(cell) - 0.5) * 0.10) * 6.0) / 6.0, 0.0, 0.85);
			bool pane = near > 0.3 && c.r > 0.72 && c.r > c.b * 2.6 && c.g > c.b * 1.5;  // 圖上本來就亮著的窗
			now = mix(now, pane ? c.rgb : c.rgb * vec3(1.04, 0.84, 0.62), (pane ? 1.0 : near) * dark);
		}
		c.rgb = now;
	}
	COLOR = c;
}
