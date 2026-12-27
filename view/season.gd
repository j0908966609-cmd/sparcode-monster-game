extends RefCounted
# 野外的季節 (D-081 提議中): 出城時照王城的日期換樹、草叢、草地和水邊的圖。只有畫面。夏天就是原圖, 別季的圖由 assets/season/make_season.py 產生

const Calendar := preload("res://logic/calendar.gd")
const Sprites := preload("res://view/sprites.gd")

const SUMMER := 1
const LEAVES := [
	"v2_tree_pine", "v2_tree_tall", "v2_tree_s", "v2_tree_m", "v2_tree_l", "v2_tree_round", "v2_tree_pine_fall",
	"v2_bush_round", "v2_bush_leafy", "v2_bush_big", "v2_bush_wide", "v2_bush_berry",
	"v2_grass_tuft", "v2_grass_tall", "v2_grass_big", "v2_grass_flower", "v2_grass_low", "v2_grass_patch", "v2_grass_s", "v2_grass_weeds",
	"v2_flowers_red", "v2_flowers_yellow", "v2_daisies", "v2_wildflowers", "v2_clover", "v2_lavender", "v2_herb",
	"g_grass_s", "g_grass_big", "g_grass_tall", "g_grass_weeds", "g_grass_flower", "g_grass_low", "g_grass_patch", "g_bush_round", "g_bush_leafy", "g_bush_berry", "g_bush_big", "g_bush_wide",
	"g_daisies", "g_poppies", "g_buttercups", "g_wildflowers", "g_clover", "g_lavender", "g_herb", "g_mossy_rock",
]
const FILE := "res://assets/season/%s_%d.png"
static var now := SUMMER
static var plain := {}  # 換掉的圖 -> 夏天的原圖


# 換成第 n 季 (0 春 1 夏 2 秋 3 冬)
static func wear(n: int) -> void:
	if n == now or not Sprites.loaded:
		return
	var sheet: Image = null if n == SUMMER else (load(FILE % ["leaves", n]) as Texture2D).get_image()
	if n != SUMMER and (sheet == null or sheet.is_empty()):  # 無頭模式拿不到圖
		return
	now = n
	if sheet != null:
		sheet.convert(Image.FORMAT_RGBA8)
	var y := 0
	for id: String in LEAVES:
		var tex: CanvasTexture = Sprites.textures.get(id)
		if tex == null:
			continue
		if not plain.has(id):
			plain[id] = tex.diffuse_texture
		var size := Vector2i(tex.get_size())
		var img: Image = (plain[id] as Texture2D).get_image() if sheet == null else sheet.get_region(Rect2i(Vector2i(0, y), size))
		img.convert(Image.FORMAT_RGBA8)
		y += size.y
		tex.diffuse_texture = plain[id] if sheet == null else ImageTexture.create_from_image(img)
		Sprites.repack(tex, img)
	Sprites.seal()


# 這一季的地面圖 (grass、path、river_0…); 沒有就回傳 null, 用原圖
static func ground(name: String) -> Texture2D:
	var file := FILE % [name, now]
	return Sprites.crisp(load(file)) if now != SUMMER and ResourceLoader.exists(file) else null


# 一格草在這一季的顏色 (岩壁頂上的草用; 其他圖先算好了)
static func grass(c: Color) -> Color:
	var l := c.get_luminance()
	match now:
		0: return c.lerp(Color(l * 0.92, l * 1.16, l * 0.58), 0.6)
		2: return c.lerp(Color(l * 1.24, l * 0.98, l * 0.5), 0.72)
		3: return Color(0.74, 0.76, 0.79) if l > 0.3 else Color(l * 1.12, l * 1.02, l * 0.76)
	return c
