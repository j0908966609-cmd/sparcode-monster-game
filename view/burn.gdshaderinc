// 紙燒掉的樣子 (view/room.gd、view/burn.gd 共用): 從一點往外燒, 邊緣參差不齊。
// 由外往內是: 還沒燒的紙 → 烤成焦黃 (網點, 不用半透明) → 一圈火線 → 焦黑的邊 → 洞, 洞裡飄著灰和火星。
// 全部在格子上算 (cell 是第幾格), 顏色只用幾個固定的, 看起來才是像素畫。

float ash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x);
}

float patchy(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(ash(i), ash(i + vec2(1.0, 0.0)), f.x), mix(ash(i + vec2(0.0, 1.0)), ash(i + vec2(1.0, 1.0)), f.x), f.y);
}

// 這一格什麼時候燒到 (0 最早 ～ 1 最晚)。from: 起火點, far: 離起火點最遠有幾格
float burns_at(vec2 cell, vec2 from, float far) {
	float rough = patchy(cell / 34.0) * 0.68 + patchy(cell / 14.0 + 7.0) * 0.23 + patchy(cell / 5.0 + 19.0) * 0.09;
	return length(cell - from) / far * 0.72 + rough * 0.28;
}

float dots(vec2 cell) {  // 4×4 網點
	vec2 a = mod(cell, 4.0);
	vec2 b = floor(a / 2.0);
	vec2 c = mod(a, 2.0);
	return (mod(c.x * 2.0 + c.y * 3.0, 4.0) * 4.0 + mod(b.x * 2.0 + b.y * 3.0, 4.0) + 0.5) / 16.0;
}

// paper: 舊的那一面。t: 燒到哪 (0 還沒 ～ 1 燒光)。回傳的 a = 0 是洞
vec4 burn(vec4 paper, vec2 cell, vec2 from, float far, float t, float clock) {
	float px = 1.0 / far;  // 一格有多遠
	float when = burns_at(cell, from, far);
	float front = mix(-0.02, 1.0 + 26.0 * px, t);
	float ago = (front - when) / px;  // 火線過去幾格了 (負的: 還沒到)
	float flick = ash(cell + floor(clock * 12.0) * 17.0);
	if (ago < 0.0) {
		float near = 1.0 + ago / 46.0;  // 火線前面 46 格開始變色
		vec3 c = paper.rgb;
		if (near > 0.0) {
			float step_at = floor(near * 4.0 + dots(cell)) / 4.0;
			float grey = dot(c, vec3(0.35, 0.5, 0.15));
			vec3 toast = mix(vec3(0.19, 0.09, 0.05), vec3(0.86, 0.6, 0.31), clamp(grey * 1.5, 0.0, 1.0));
			c = mix(c, toast, min(step_at, 1.0) * 0.85);
			c = mix(c, c * vec3(0.42, 0.28, 0.22), step(0.8, near + dots(cell) * 0.12));
		}
		return vec4(c, paper.a);
	}
	float hot = 2.0 + 3.0 * patchy(cell / 9.0 + clock * 0.9);  // 火線有粗有細
	if (ago < hot) {
		float k = ago / hot + (flick - 0.5) * 0.45;
		vec3 c = k < 0.3 ? vec3(1.0, 0.93, 0.6) : k < 0.62 ? vec3(1.0, 0.66, 0.2) : vec3(0.87, 0.3, 0.09);
		return vec4(c, paper.a);
	}
	if (ago < hot + 3.0 + 4.0 * patchy(cell / 6.0 + 41.0)) {
		return vec4(flick > 0.93 ? vec3(0.72, 0.22, 0.08) : vec3(0.1, 0.06, 0.07), paper.a);
	}
	if (ago < 70.0) {  // 洞裡: 往上飄的灰片和火星, 離火線越遠越少
		float left = 1.0 - ago / 70.0;
		vec2 drift = cell + vec2(floor(sin(clock * 2.2 + cell.y * 0.06) * 3.0), floor(clock * 34.0));
		float bit = ash(floor(drift / 2.0));
		if (bit > 1.0 - 0.010 * left) {
			return vec4(bit > 1.0 - 0.004 * left ? vec3(1.0, 0.62, 0.2) : vec3(0.16, 0.12, 0.13), paper.a);
		}
	}
	return vec4(0.0);
}
