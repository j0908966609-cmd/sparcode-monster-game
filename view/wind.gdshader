shader_type canvas_item;
// 風吹過: 整排像素左右移整數格 (不會糊)。樹越高擺越多, 草一陣一陣地動 (view/camp_scene.gd)
uniform float clock = 0.0;
uniform float base = 0.0; // 樹根在圖上的高度 (比例); 0 = 這張是草
uniform float reach = 2.0; // 最多移幾格

void fragment() {
	vec2 cell = floor(UV / TEXTURE_PIXEL_SIZE);
	float move;
	if (base > 0.0) {
		float high = clamp((base - UV.y) / base, 0.0, 1.0);
		move = sin(clock * 0.9 + cell.x * 0.02) * 0.7 + sin(clock * 2.1 + cell.x * 0.05) * 0.3;
		move *= high * reach;
	} else {
		move = smoothstep(0.55, 0.9, sin(clock * 1.1 - cell.x * 0.045 + cell.y * 0.06)) * sin(clock * 5.0 + cell.x * 0.7) * reach;
	}
	COLOR = texture(TEXTURE, UV - vec2(floor(move + 0.5) * TEXTURE_PIXEL_SIZE.x, 0.0));
}
