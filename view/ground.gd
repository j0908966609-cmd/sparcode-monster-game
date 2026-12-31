extends RefCounted
# 地面: 草地、巨獸走的土路、黑潮沼澤的泥沼。只管畫面。
# 有素材圖時, 每張地圖開局先拼好三張圖 (一大塊草地、一段路、一攤泥), 之後每幀只是把這幾張圖鋪上去,
# 所以地面跟著鏡頭捲動、不會閃, 也不用每幀畫上千個小格。素材圖關掉時照舊畫色塊。

const Terrain := preload("res://logic/terrain.gd")
const D := preload("res://data.gd")
const Game := preload("res://game.gd")
const Sprites := preload("res://view/sprites.gd")
const Stage := preload("res://view/stage.gd")
const Season := preload("res://view/season.gd")
const Draw := preload("res://view/draw.gd")

const CELL := 16
const SCALE := 2.0  # 一個圖上的像素 = 畫面上 2 像素 (和其他素材圖一樣)
const TILES := 32  # 草地一大塊是幾格 × 幾格
const SIZE := TILES * CELL  # 草地一大塊的邊長 (圖上的像素); 路也是這麼長一段
const PATH_H := 54  # 路的寬度 (圖上的像素)
const PATH_Y := 22.0  # 路的上緣在巨獸中心下面多遠 (畫面像素); 巨獸的腳踩在路中間
const VENT_SIZE := Vector2(D.VENT_REACH * 2.4, D.VENT_REACH * 1.6)  # 火裂縫圖畫在畫面上多大
const MUD_SIZE := 96  # 泥沼那張圖的邊長; 泥的半徑照 D.MUD_REACH
# 王國平原的草地和泥土路 (凱昀: 示範地圖的美術, assets/field/make_plains.py 產生); 圖不在就照舊用 V2 拼
const PLAINS_GRASS := "res://assets/field/plains_grass.png"  # SIZE x SIZE, 四邊接得起來, 原尺寸畫 (和 V2 一樣)
const PLAINS_PATH := "res://assets/field/plains_path.png"  # SIZE x PATH_H, 左右接得起來, 放大 SCALE 倍 (戰車的輪子才踩得在路上)
# 灰燼荒原、黑潮沼澤的地面和路 (assets/field/make_wilds.py 產生): <名字>_ground.png 是 SIZE x SIZE、<名字>_path.png 和 PLAINS_PATH 一樣大, 都放大 SCALE 倍畫
const WILDS := {"灰燼荒原": "ash", "黑潮沼澤": "swamp"}
# 王國平原的河和湖 (只是畫面, 不擋路; assets/field/make_water.py 產生, 原尺寸畫):
# 每 RIVER_EVERY 一條彎來彎去的河 (3 種輪流, 有的左右翻), 路過河的地方有橋 (放大 SCALE 倍); 路邊零星大大小小的湖
const RIVER_EVERY := D.RIVER_EVERY  # 河、湖的位置在 data.gd (logic/terrain.gd 也要知道: 可以砍的樹不長在水上)
const RIVERS := 3
const LAKE_GAP := D.LAKE_GAP
static var river_tex: Array[Texture2D] = []
static var river_img: Array[Image] = []  # 拿來查哪裡是水 (透明度)
static var lake_tex: Array[Texture2D] = []
static var lake_img: Array[Image] = []
# *_glint.png 是 GLINT_FRAMES 格左右排, 每格和水一樣大, 疊在水上: 反光每格一樣 (不動), 河裡一階一階的瀑布每格不同 (會流)
const GLINT_FRAMES := 4
static var river_glint: Array[Texture2D] = []
static var lake_glint: Array[Texture2D] = []
static var bridge_tex: Texture2D
static var last_road := 0.0

# 每張地圖的樣子。cells: [素材圖的哪一格, 比重]; tint: 整片草地染的顏色; path: 路染的顏色
const LOOKS := {
	"王國平原": {
		"cells": [[Vector2i(0, 0), 70], [Vector2i(1, 0), 24], [Vector2i(2, 0), 4]],
		"extra": [[Vector2i(5, 1), 2]],  # 疊在草上的小東西 (嫩芽): [哪一格, 一大塊裡放幾個]
		"tint": Color(1, 1, 1), "path": Color(0.9, 0.86, 0.8), "dark": 0.92, "light": 1.05,
		"flowers": [Color("fff6d8"), Color("ffd45e"), Color("ff9db0"), Color("b8d8ff")], "flower_count": 60, "pebbles": 30,
	},
	"黑潮沼澤": {
		"cells": [[Vector2i(0, 0), 80], [Vector2i(1, 0), 20]],
		"extra": [[Vector2i(5, 1), 6], [Vector2i(5, 2), 3]],
		"tint": Color(0.5, 0.66, 0.64), "path": Color(0.6, 0.56, 0.56), "dark": 0.8, "light": 1.06,
		"flowers": [Color("b9a8e0"), Color("8fd0c0")], "flower_count": 20, "pebbles": 45,
	},
	"灰燼荒原": {
		"cells": [[Vector2i(0, 0), 60], [Vector2i(1, 0), 40]],
		"extra": [[Vector2i(5, 1), 1]],
		"tint": Color(0.62, 0.5, 0.42), "path": Color(0.5, 0.4, 0.36), "dark": 0.82, "light": 1.06,
		"flowers": [Color("ff8a3d"), Color("ffd45e")], "flower_count": 0, "pebbles": 70,
		"ash": [Color("231e20"), Color("6a5f5a")], "embers": 46, "cracks": 16,  # 焦土: 草地換成灰黑的灰燼, 撒餘燼和發紅的地縫
		"plants": Color(0.62, 0.5, 0.42),  # 樹和草叢枯成褐色
	},
}

# 遠征路線的每一站地的顏色不一樣 (草、樹叢跟著): 森林深綠, 山谷乾黃, 獵場踩得發紅, 遺跡灰灰的
const SOIL := {"森林": Color(0.74, 0.9, 0.78), "山谷": Color(1.2, 0.98, 1.05), "獵場": Color(1.06, 0.9, 0.82), "遺跡": Color(0.9, 0.9, 1.0)}
static var soil := Color.WHITE


# 這張地圖上的樹、草叢要染什麼顏色 (灰燼荒原的植物是枯的)
static func plants(map: String) -> Color:
	return (LOOKS.get(map, {}) as Dictionary).get("plants", Color.WHITE) * soil


# V2 地面 (assets/v2/ground_*.png: 一排 4 格 32×32): 每張地圖用哪張、4 格各佔多少比重。有這些圖就用 V2 拼, 沒有才用上面 Tiny Town 的格子
const V2_GROUND := {"王國平原": "v2_ground_plains", "黑潮沼澤": "v2_ground_swamp", "灰燼荒原": "v2_ground_ash"}
const V2_TURN := {"王國平原": true}  # 素的草格子可以轉向 (沒有方向性); 沼澤、焦土的格子有水紋、裂縫, 轉了會連成一格一格的紋路, 只翻面
const V2_WEIGHTS := [88, 4, 4, 4]  # 第 1 格是素的草 (轉向、翻面當 8 種用), 其他 3 格有石頭、木頭這些東西, 少放才不會一格一格看得出來
const V2_TILE := 32

static var made := ""  # 現在拼好的是哪張地圖的圖
static var grass_px := SIZE * SCALE  # 一大塊草地畫在畫面上多大 (V2 原尺寸畫, 是舊的一半)
static var vent_tex: Texture2D  # V2 的火裂縫 (沒有就照舊用程式畫的坑)
const VENT_LAVA := preload("res://assets/field/vent_lava.png")  # 縫裡岩漿的位置 (白色, 畫的時候染色): 左半平常, 右半漫出來的 (assets/field/make_vent.py)
const VENT_FIRE := preload("res://assets/field/vent_fire.png")  # 噴火, VENT_FRAMES 格左右排
const VENT_FRAMES := 14
static var vent_lava: Texture2D  # 上面兩張, 最近點取樣 (不然放大 2 倍會糊)
static var vent_fire: Texture2D
static var grass: Texture2D
static var path: Texture2D
static var mud_tex: Texture2D


# 接得起來的雜訊 (-1.9 ～ 1.9): 幾道週期剛好是一大塊的波疊在一起, 所以一大塊的左右、上下邊接得上
static func wave(x: float, y: float) -> float:
	var k := TAU / SIZE
	return sin((x + 2.0 * y) * k + 1.3) + 0.8 * sin((3.0 * x - y) * k + 4.1) + 0.6 * sin((2.0 * x + 5.0 * y) * k + 0.7) + 0.4 * sin((-6.0 * x + 3.0 * y) * k + 2.2)


# 換地圖的路上 (logic/trip.gd) 兩張地圖的圖都要用: 拼好的留著, 切換時直接拿
const KEEP: Array[StringName] = [&"grass", &"path", &"grass_px", &"mud_tex", &"vent_tex", &"vent_lava", &"vent_fire", &"river_tex", &"river_img", &"lake_tex", &"lake_img", &"river_glint", &"lake_glint", &"bridge_tex"]
static var sets := {}  # 地圖 -> KEEP 那些
static var wets := {}  # [地圖, 路] -> [wet_seen, wet_gen]
static var wet_new := 0


# 出城: 換成第 n 季 (view/season.gd), 拼好的圖重拼
static func dress(n: int) -> void:
	if n != Season.now:
		Season.wear(n)
		made = ""
		grass = null
		sets.clear()
		edge_for = ""


# 換成 sim 現在這張地圖、這條路、這一站的
static func use(sim: Draw.Sim) -> bool:
	var map := sim.map
	var ok := ready(map)
	soil = Color.WHITE if sim.route.is_empty() else SOIL.get(sim.route[sim.node].kind, Color.WHITE)
	last_road = roundf(sim.beast.y + PATH_Y + PATH_H * SCALE / 2.0)
	if wet_road != last_road or wet_map != map:
		wets[[wet_map, wet_road]] = [wet_seen, wet_gen]
		wet_map = map
		wet_road = last_road
		var old: Array = wets.get([map, last_road], [])
		if old.is_empty():
			if wets.size() > 6:
				wets.clear()
			wet_new += 1
			old = [{}, wet_new]
		wet_seen = old[0]
		wet_gen = old[1]
		wet_front = -INF
	return ok


static func ready(map: String) -> bool:
	if not Sprites.on:
		return false
	if made == map:
		return grass != null
	var me: GDScript = load("res://view/ground.gd")
	if made != "":
		var now := {}
		for k in KEEP:
			var v: Variant = me.get(k)
			now[k] = v.duplicate() if v is Array else v
		sets[made] = now
	made = map
	if sets.has(map):
		for k in KEEP:
			me.set(k, sets[map][k])
		return grass != null
	return build(map)


# 開局 (或換地圖) 時拼一次圖。回傳 false: 沒有素材圖可用 (開關關著、無頭模式), 呼叫的人照舊畫色塊
static func build(map: String) -> bool:
	grass = null
	river_tex.clear()
	river_img.clear()  # 換到沒有河的地圖, 不要再拿上一張地圖的河和湖擋裝飾 (原本只清了畫的圖, 查水的圖還留著)
	lake_img.clear()
	lake_tex.clear()
	river_glint.clear()
	lake_glint.clear()
	var look: Dictionary = LOOKS.get(map, LOOKS["王國平原"])
	var tiles := image_of(V2_GROUND.get(map, "v2_ground_plains"))
	var town := image_of("town")
	if tiles != null and town != null:  # 路照舊用程式畫的 (V2 那格路偏粉紅、接起來一條一條, 不如原本的)
		var plains := map == Sprites.MIX_MAP and ResourceLoader.exists(PLAINS_GRASS) and ResourceLoader.exists(PLAINS_PATH)
		var wild: String = WILDS.get(map, "")
		if wild != "":
			grass = Season.ground(wild + "_ground")
			if grass == null:
				grass = Sprites.crisp(load("res://assets/field/%s_ground.png" % wild))
			path = Season.ground(wild + "_path")
			if path == null:
				path = Sprites.crisp(load("res://assets/field/%s_path.png" % wild))
		elif not plains:  # 王國平原的草地和路下面直接換成畫好的圖, 不用先拼一張再丟掉 (拼草地一次約 0.1 秒, 開局會頓一下)
			grass = Sprites.crisp(ImageTexture.create_from_image(Sprites.chunky(make_grass_v2(tiles, V2_TURN.get(map, false)))))
			path = Sprites.crisp(ImageTexture.create_from_image(make_path(town, look)))
		var pool := image_of("v2_mud_pool")
		mud_tex = Sprites.crisp(ImageTexture.create_from_image(pool)) if pool != null else Sprites.crisp(ImageTexture.create_from_image(make_mud()))
		var vent := image_of("v2_ash_vent")
		if vent != null:  # 凱昀 12/13: 地面一格要和物件一樣 2×2 -> 縮成畫面大小的一半, 畫的時候剛好放大 2 倍
			vent = vent.duplicate()
			vent.resize(roundi(VENT_SIZE.x / 2.0), roundi(VENT_SIZE.y / 2.0), Image.INTERPOLATE_NEAREST)
		vent_lava = Sprites.crisp(VENT_LAVA)
		vent_fire = Sprites.crisp(VENT_FIRE)
		vent_tex = Sprites.crisp(ImageTexture.create_from_image(vent)) if vent != null else null
		grass_px = SIZE if wild == "" else SIZE * SCALE
		if plains:
			var g_img := image_at(PLAINS_GRASS)
			grass = Season.ground("grass")
			if grass == null:
				grass = Sprites.crisp(ImageTexture.create_from_image(Sprites.chunky(g_img)) if g_img != null else load(PLAINS_GRASS))
			path = Season.ground("path")
			if path == null:
				path = Sprites.crisp(load(PLAINS_PATH))
			var rivers := []
			var lakes := []
			for i in RIVERS:
				rivers.append(image_at("res://assets/field/plains_river_%d.png" % i))
			for i in D.LAKE_SIZES.size():
				lakes.append(image_at("res://assets/field/plains_lake_%d.png" % i))
			if not (rivers + lakes).has(null):  # 少一張就不畫水 (無頭模式拿不到圖)
				river_img.assign(rivers.map(Sprites.chunky))  # 水也和場景一樣粗 (路和橋本來就放大 2 倍畫)
				lake_img.assign(lakes.map(Sprites.chunky))
				river_tex.assign(river_img.map(slim))
				lake_tex.assign(lake_img.map(slim))
				for i in river_tex.size():  # 查水照原圖, 只換看到的
					var worn := Season.ground("river_%d" % i)
					river_tex[i] = worn if worn != null else river_tex[i]
				for i in lake_tex.size():
					var worn := Season.ground("lake_%d" % i)
					lake_tex[i] = worn if worn != null else lake_tex[i]
				bridge_tex = Sprites.crisp(load("res://assets/field/plains_bridge.png"))
				river_glint.assign(range(RIVERS).map(func(i: int) -> Texture2D: return glint_at("res://assets/field/plains_river_%d_glint.png" % i)))
				lake_glint.assign(range(D.LAKE_SIZES.size()).map(func(i: int) -> Texture2D: return glint_at("res://assets/field/plains_lake_%d_glint.png" % i)))
		return true
	grass_px = SIZE * SCALE
	vent_tex = null
	var path_id: String = Sprites.SHEETS["town"]
	if not ResourceLoader.exists(path_id):
		return false
	var tex: Texture2D = load(path_id)
	var sheet := tex.get_image() if tex != null else null  # 無頭模式 (測試) 拿不到圖
	if sheet == null or sheet.is_empty():
		return false
	sheet.convert(Image.FORMAT_RGBA8)
	grass = Sprites.crisp(ImageTexture.create_from_image(make_grass(sheet, look)))
	path = Sprites.crisp(ImageTexture.create_from_image(make_path(sheet, look)))
	mud_tex = Sprites.crisp(ImageTexture.create_from_image(make_mud()))
	return true


static func glint_at(file: String) -> Texture2D:
	var img := image_at(file)
	if img == null:
		return null
	return slim(img if even(img) else Sprites.chunky(img))  # 偶數邊長: 原圖縮一半就等於粗化後再縮一半, 省掉先放大再縮小


static func even(img: Image) -> bool:
	return img.get_width() % 2 == 0 and img.get_height() % 2 == 0


# 粗化過的圖 (Sprites.chunky) 每 2×2 一格同色: 邊長是偶數就只存一半大小, 畫的時候照原本的大小放大回去,
# 畫面一模一樣, 顯示卡的記憶體只要 1/4 (三條河和它們的反光原本約 60 MB, 網頁版很吃緊)。
# 邊長是奇數的放大回去會差一格, 照原大小存。所以畫水的時候大小要看 river_img、lake_img, 不能看圖本身
static func slim(img: Image) -> Texture2D:
	if even(img):
		var small := img.duplicate() as Image
		small.resize(img.get_width() / 2, img.get_height() / 2, Image.INTERPOLATE_NEAREST)
		return Sprites.crisp(ImageTexture.create_from_image(small))
	return Sprites.crisp(ImageTexture.create_from_image(img))


# 反光動畫第 f 格 (畫在水的位置 rect 上; rect 寬是負的就是左右翻)
static func glint(g: Game, tex: Texture2D, rect: Rect2, f: int) -> void:
	if tex != null:
		var w := tex.get_width() / float(GLINT_FRAMES)
		g.draw_texture_rect_region(tex, rect, Rect2(f * w, 0.0, w, tex.get_height()))


# SHEETS 裡這張圖的像素 (無頭模式、圖不見回傳 null)
static func image_of(id: String) -> Image:
	return image_at(Sprites.SHEETS.get(id, ""))


static func image_at(file: String) -> Image:
	if file == "" or not ResourceLoader.exists(file):
		return null
	var tex: Texture2D = load(file)
	var img := tex.get_image() if tex != null else null
	if img == null or img.is_empty():
		return null
	img.convert(Image.FORMAT_RGBA8)
	return img


# V2 草地: 一大塊 SIZE 見方, 照比重鋪 4 種格子 (有東西的格子長成一片一片, 不是平均撒), 再整片做一點深淺
static func make_grass_v2(tiles: Image, turns: bool) -> Image:
	var out := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var n := SIZE / V2_TILE
	var total := 0
	for w: int in V2_WEIGHTS:
		total += w
	for ty in n:
		for tx in n:
			var roll := rng.randi() % total
			var pick := 0
			for i in V2_WEIGHTS.size():
				roll -= V2_WEIGHTS[i]
				if roll < 0:
					pick = i
					break
			if pick != 0 and wave(tx * V2_TILE + 90.0, ty * V2_TILE) < -0.5:
				pick = 0
			var turn := rng.randi() % 4 if pick == 0 and turns else 0  # 素的草隨便轉、翻; 有東西的格子只翻面 (光從左上來, 轉了影子會錯)
			var flip := rng.randf() < 0.5
			var last := V2_TILE - 1
			for y in V2_TILE:
				for x in V2_TILE:
					var sx := last - x if flip else x
					var sy := y
					for r in turn:
						var t := sx
						sx = last - sy
						sy = t
					out.set_pixel(tx * V2_TILE + x, ty * V2_TILE + y, tiles.get_pixel(pick * V2_TILE + sx, sy))
	for y in SIZE:
		for x in SIZE:
			var k := wave(x, y)
			var mul := 1.04 if k > 1.1 else (0.93 if k < -1.0 else 1.0)
			if mul != 1.0:
				var c := out.get_pixel(x, y)
				out.set_pixel(x, y, Color(c.r * mul, c.g * mul, c.b * mul))
	return out


# 草地: 先照比重鋪格子, 再整片做深淺 (一塊一塊比較深或比較亮的草), 最後撒小花和小碎石 (不對齊格子, 看不出格線)
static func make_grass(sheet: Image, look: Dictionary) -> Image:
	var out := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var total := 0
	for c in look.cells:
		total += int(c[1])
	for ty in TILES:
		for tx in TILES:
			var roll := rng.randi() % total
			var cell: Vector2i = look.cells[0][0]
			for c in look.cells:
				roll -= int(c[1])
				if roll < 0:
					cell = c[0]
					break
			if cell != look.cells[0][0] and wave(tx * CELL * 2.0 + 90.0, ty * CELL * 2.0) < -0.3:
				cell = look.cells[0][0]  # 花和草叢長成一片一片的, 不是平均撒
			out.blit_rect(sheet, Rect2i(cell * CELL, Vector2i(CELL, CELL)), Vector2i(tx, ty) * CELL)
	for e in look.extra:
		for i in int(e[1]):
			out.blend_rect(sheet, Rect2i(e[0] * CELL, Vector2i(CELL, CELL)), Vector2i(rng.randi() % (SIZE - CELL), rng.randi() % (SIZE - CELL)))
	var tint: Color = look.tint
	var dark: float = look.dark
	var light: float = look.light
	for y in SIZE:
		for x in SIZE:
			var n := wave(x, y) + (0.12 if (x + y) % 2 == 0 else -0.12)  # 交界處一格深一格淺, 邊緣不會太死
			var k := 1.0
			if n > 1.0:
				k = light
			elif n < -1.5:
				k = dark * dark
			elif n < -0.8:
				k = dark
			var c := out.get_pixel(x, y)
			if look.has("ash"):  # 焦土: 照草地的明暗換成灰燼的顏色 (草的紋理留著, 看起來像一層灰)
				var ash: Array = look.ash
				var c2: Color = (ash[0] as Color).lerp(ash[1], clampf(c.get_luminance() * 1.7 - 0.25, 0.0, 1.0)) * k
				out.set_pixel(x, y, Color(c2.r, c2.g, c2.b))
				continue
			out.set_pixel(x, y, Color(c.r * tint.r * k, c.g * tint.g * k, c.b * tint.b * k))
	var ink := Color(0.16, 0.3, 0.14) * tint
	if look.has("ash"):
		ink = Color(0.1, 0.08, 0.08)
		for i in int(look.cracks):  # 地縫: 歪歪的一條黑線, 有的中間透出紅光
			var at := Vector2(rng.randi() % SIZE, rng.randi() % SIZE)
			var dir := Vector2.from_angle(rng.randf() * TAU)
			var hot := rng.randf() < 0.5
			for k in rng.randi_range(8, 22):
				dir = dir.rotated(rng.randf_range(-0.6, 0.6))
				at += dir
				dot(out, Vector2i(at), ink)
				if hot and k % 3 != 0:
					dot(out, Vector2i(at) + Vector2i(0, 1), Color("b8401e"))
		for i in int(look.embers):  # 餘燼: 一個亮橘點, 旁邊暗紅
			var at := Vector2i(rng.randi() % SIZE, rng.randi() % SIZE)
			dot(out, at, Color("ffb347") if rng.randf() < 0.5 else Color("ff7a2a"))
			dot(out, at + Vector2i(1, 0), Color("8a2a16"))
			dot(out, at + Vector2i(0, 1), Color("5a1a10"))
	for i in int(look.flower_count):  # 小花: 十字形的 5 個點
		var at := Vector2i(rng.randi() % SIZE, rng.randi() % SIZE)
		if wave(at.x * 2.0 + 90.0, at.y * 2.0) < 0.0:
			continue
		var petal: Color = (look.flowers[rng.randi() % look.flowers.size()] as Color).lerp(Color(0.45, 0.66, 0.3) * tint, 0.35)  # 花瓣偏一點草色: 小花是背景
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			dot(out, at + d, petal)
		dot(out, at, Color("f2a83a").lerp(Color(0.45, 0.66, 0.3) * tint, 0.35))
		dot(out, at + Vector2i(0, 2), ink)
	for i in int(look.pebbles):  # 小碎石: 兩三個點, 底下一點陰影
		var at := Vector2i(rng.randi() % SIZE, rng.randi() % SIZE)
		var stone := Color(0.62, 0.62, 0.6) * tint.lerp(Color.WHITE, 0.5)
		dot(out, at, stone.lightened(0.25))
		dot(out, at + Vector2i(1, 0), stone)
		dot(out, at + Vector2i(0, 1), ink)
		dot(out, at + Vector2i(1, 1), ink)
		if rng.randf() < 0.4:
			dot(out, at + Vector2i(2, 0), stone.darkened(0.15))
			dot(out, at + Vector2i(2, 1), ink)
	return out


# 在圖上點一個點; 超出邊界就繞到另一邊 (一大塊才接得起來)
static func dot(img: Image, at: Vector2i, color: Color) -> void:
	img.set_pixel(posmod(at.x, img.get_width()), posmod(at.y, img.get_height()), color)


# 路: 一長條土, 上下邊緣彎彎曲曲; 邊上一圈深色的草, 中間有淺色的土粒、小石子和兩道壓出來的痕跡
static func make_path(sheet: Image, look: Dictionary) -> Image:
	var out := Image.create(SIZE, PATH_H, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var tint: Color = look.path
	var soil := sheet.get_pixel(CELL + 8, 2 * CELL + 8) * tint  # 素材圖裡土路中間的顏色
	soil.a = 1.0
	var rim := Color(0.3, 0.5, 0.22) * (look.tint as Color)
	var k := TAU / SIZE
	for x in SIZE:
		var top := 5.0 + 2.4 * sin(3.0 * x * k + 1.0) + 1.6 * sin(7.0 * x * k + 2.0) + 1.0 * sin(19.0 * x * k)
		var bottom := PATH_H - 6.0 + 2.4 * sin(4.0 * x * k + 3.0) + 1.6 * sin(9.0 * x * k + 0.5) + 1.0 * sin(23.0 * x * k + 1.0)
		for y in PATH_H:
			if y < top - 1.0 or y > bottom + 1.0:
				continue
			var c := soil
			if y < top or y > bottom:
				c = rim  # 草和土交界的深色邊
			elif y < top + 1.5:
				c = soil.darkened(0.12)
			elif y > bottom - 2.0:
				c = soil.darkened(0.2)  # 下緣是背光的那一邊
			else:
				var rut := absf(y - PATH_H * 0.36) < 1.0 or absf(y - PATH_H * 0.7) < 1.0
				if rut and (x / 5) % 4 != 0:
					c = soil.darkened(0.07)  # 壓出來的痕跡, 斷斷續續
			out.set_pixel(x, y, c)
	for i in 260:  # 土粒和小石子
		var at := Vector2i(rng.randi() % SIZE, 9 + rng.randi() % (PATH_H - 20))
		if i % 5 == 0:
			var stone := Color(0.66, 0.64, 0.6) * tint
			dot(out, at, stone)
			dot(out, at + Vector2i(1, 0), stone.lightened(0.2))
			dot(out, at + Vector2i(0, 1), soil.darkened(0.3))
			dot(out, at + Vector2i(1, 1), soil.darkened(0.3))
		else:
			var grain := soil.lightened(0.14) if i % 2 == 0 else soil.darkened(0.12)
			dot(out, at, grain)
			if i % 3 == 0:
				dot(out, at + Vector2i(1, 0), grain)
	return out


# 泥沼: 一攤陷下去的濕泥, 邊緣不規則。外圈是被泥水浸濕的深色草, 上緣有岸邊落下的影子、下緣反光 (看起來是凹的, 不是一塊石頭);
# 泥面有一圈一圈的水紋、反光和浮萍
static func make_mud() -> Image:
	var out := Image.create(MUD_SIZE, MUD_SIZE, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var mid := MUD_SIZE / 2.0 - 0.5
	var reach := D.MUD_REACH / SCALE
	var mud_color := Color(0.3, 0.23, 0.14)
	for y in MUD_SIZE:
		for x in MUD_SIZE:
			var v := Vector2(x - mid, y - mid)
			var a := v.angle()
			var edge := reach - 1.0 + 2.6 * sin(a * 3.0 + 1.0) + 1.6 * sin(a * 5.0 + 4.0) + 0.9 * sin(a * 11.0 + 2.0)
			var d := v.length()
			if d > edge + 2.5:
				continue
			var c := mud_color
			if d > edge:
				c = Color(0.1, 0.16, 0.1, 0.55 if (x + y) % 2 == 0 or d < edge + 1.2 else 0.0)  # 浸濕的草
			elif d > edge - 3.0:
				c = Color(0.15, 0.11, 0.08) if v.y < d * 0.3 else Color(0.44, 0.35, 0.22)  # 上緣是岸的影子, 下緣反光
			else:
				var ring := sin(d * 0.75 + sin(a * 2.0) * 1.5)  # 水紋
				if ring > 0.93 and d > 6.0:
					c = mud_color.lightened(0.1)
				elif sin(x * 0.19 + y * 0.11) + sin(x * 0.09 - y * 0.23 + 2.0) < -1.3:
					c = mud_color.darkened(0.14)
			out.set_pixel(x, y, c)
	for i in 10:  # 泥面的反光: 短短的橫線
		var at := Vector2(mid, mid) + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(4.0, reach - 12.0)
		var n := 3 + rng.randi() % 4
		for j in n:
			out.set_pixel(int(at.x) + j, int(at.y), Color(0.56, 0.47, 0.32) if j > 0 and j < n - 1 else Color(0.42, 0.33, 0.21))
	for i in 12:  # 浮萍
		var at := Vector2(mid, mid) + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(4.0, reach - 9.0)
		out.set_pixel(int(at.x), int(at.y), Color(0.36, 0.5, 0.24))
		out.set_pixel(int(at.x) + 1, int(at.y), Color(0.28, 0.4, 0.2))
	return out


# 鏡頭看得到的範圍 (含震動的位移), 多留一點邊
static func seen(g: Game, margin: float) -> Rect2:
	var half := g.get_viewport_rect().size / 2.0 / g.camera.zoom
	return Rect2(g.camera.position + g.camera.offset - half, half * 2.0).grow(margin)


# 換地圖的路上: 左邊是上一站的地, 右邊是新的一站, 中間 BLEND 那麼寬一格一格交雜 (assets/field/make_seam.py 的遮罩)
const MASK := preload("res://assets/field/seam_mask.png")
const BLEND := 1024.0
static var edge_for := ""
static var edge_grass: Texture2D  # 新的一站的草地、路, 左邊開始一格一格變多
static var edge_path: Texture2D


static func make_edges(map: String) -> void:
	if edge_for == map:
		return
	edge_for = map
	var mask := MASK.get_image()
	mask.convert(Image.FORMAT_RGBA8)
	var ground := grass.get_image()
	ground.convert(Image.FORMAT_RGBA8)
	var out := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var n := roundi(grass_px / SCALE)  # 一塊草地是幾格
	ground.resize(n, n, Image.INTERPOLATE_NEAREST)
	for y in range(0, SIZE, n):
		for x in range(0, SIZE, n):
			out.blit_rect_mask(ground, mask.get_region(Rect2i(x, y, n, n)), Rect2i(0, 0, n, n), Vector2i(x, y))
	edge_grass = Sprites.crisp(ImageTexture.create_from_image(out))
	var road := path.get_image()
	road.convert(Image.FORMAT_RGBA8)
	out = Image.create(SIZE, road.get_height(), false, Image.FORMAT_RGBA8)
	out.blit_rect_mask(road, mask.get_region(Rect2i(0, 0, SIZE, road.get_height())), Rect2i(0, 0, SIZE, road.get_height()), Vector2i.ZERO)
	edge_path = Sprites.crisp(ImageTexture.create_from_image(out))


# 一張貼滿 view: tile 是一塊畫多大
static func pave(g: Game, tex: Texture2D, tile: float, view: Rect2, tint: Color) -> void:
	var y := floorf(view.position.y / tile) * tile
	while y < view.end.y:
		var x := floorf(view.position.x / tile) * tile
		while x < view.end.x:
			g.draw_texture_rect(tex, Rect2(x, y, tile, tile), false, tint)
			x += tile
		y += tile


# 路: 平的一段一段貼, 正在彎的地方切成一條一條
static func lay(g: Game, tex: Texture2D, view: Rect2) -> void:
	var tall := tex.get_height() * SCALE
	var up := PATH_Y + (PATH_H * SCALE - tall) / 2.0
	var x := maxf(view.position.x, floorf(view.position.x / BLEND) * BLEND)
	while x < view.end.x:
		var bent := not g.sim.was.is_empty() and x + BLEND > g.sim.bend.x and x < g.sim.bend.y
		var wide := 8.0 if bent else BLEND - fposmod(x, BLEND)
		if bent:
			x = floorf(x / 8.0) * 8.0
		var top := roundf((g.sim.lane(x + wide / 2.0) + up) / SCALE) * SCALE if bent else roundf(g.sim.lane(x) + up)
		if top < view.end.y and top + tall > view.position.y:
			g.draw_texture_rect_region(tex, Rect2(x, top, wide, tall), Rect2(fposmod(x, BLEND) / SCALE, 0, wide / SCALE, tex.get_height()))
		x += wide


# 回傳 true: 用素材圖鋪的; false: 畫的是色塊
static func draw(g: Game) -> bool:
	var sim := g.sim
	if not ready(sim.map):
		blocks(g)
		return false
	var view := seen(g, 8.0)
	bridges.clear()
	poured = false
	var sides := Draw.sides(sim, view)
	for side: Array in sides:  # [是不是上一站, 從 x, 到 x]
		var keep := Draw.enter(sim, side[0])
		use(sim)
		var part := view
		if not sim.was.is_empty():
			var from: float = -INF if side[0] else sim.seam + BLEND
			var to: float = sim.seam + BLEND if side[0] else INF
			part.position.x = maxf(view.position.x, from)
			part.end.x = minf(view.end.x, to)
		if part.size.x > 0.0:
			pave(g, grass, grass_px, part, soil)
		Draw.leave(sim, keep)
		if part.size.x > 0.0:
			lay(g, path, part)
		keep = Draw.enter(sim, side[0])
		if not side[0] and not sim.was.is_empty() and view.position.x < sim.seam + BLEND and view.end.x > sim.seam:
			make_edges(sim.map)
			var band := Rect2(sim.seam, view.position.y, BLEND, view.size.y)
			pave(g, edge_grass, BLEND, Rect2(band.position + Vector2(1, 0), band.size - Vector2(2, 0)), soil)
			Draw.leave(sim, keep)
			lay(g, edge_path, band)
			keep = Draw.enter(sim, side[0])
		if not river_tex.is_empty():
			water(g, view, last_road, side)
		Draw.leave(sim, keep)
	if poured:
		Stage.live.fill(g, view)
	for b: Array in bridges:
		g.draw_texture_rect(b[0], b[1], false)
	if not sim.mud.is_empty():
		mud(g, view)
	vents(g, view)
	return true


static var bridges: Array = []  # 這一幀的橋: 水都畫好才畫
static var poured := false


# 離 x 最近的那條河: [第幾條, 中心 x]
static func river_at(x: float) -> Array:
	return Terrain.river_at(x)


# 第 n 條河用哪張圖、要不要左右翻 (翻了還是從橋那裡過路)
static func river_kind(n: int) -> Vector2i:
	var h := absi(hash(Vector2i(n, 71)))
	return Vector2i(h % RIVERS, h / 7 % 2)


# 沿著路第 cx 格的湖: [第幾張, 中心]; 這格沒有湖回傳 [] (road: 路中間的 y)
static func lake(cx: int, road: float) -> Array:
	return [] if lake_img.is_empty() else Terrain.lake(cx, road)


# 圖上 local 這一點 (以圖的左上角為原點) 附近 margin 內是不是水 (看透明度)
static func wet(img: Image, local: Vector2, margin: float, blue := false) -> bool:  # blue: 只算藍色的水, 不算圖上的泥岸
	for off: Vector2 in [Vector2.ZERO, Vector2(margin, 0), Vector2(-margin, 0), Vector2(0, margin), Vector2(0, -margin)]:
		var p := Vector2i((local + off).floor())
		if p.x >= 0 and p.y >= 0 and p.x < img.get_width() and p.y < img.get_height():
			var c := img.get_pixel(p.x, p.y)
			if c.a > 0.5 and (not blue or c.b > c.r + 0.04):
				return true
	return false


# at 是不是在河或湖上 (多留 margin): 野外的裝飾、樹、建築不要放在水裡。
# 野外的東西每幀都重新決定放哪裡, 同一個點每幀都會問一次, 查一次要算河、三個湖、讀好幾個像素, 是畫野外最花時間的地方:
# 答案只看位置和路在哪, 所以記下來 (路換了或記太多就清掉; 換地圖在 ready() 清)
static var wet_seen := {}  # Vector3(x, y, margin) -> 是不是水
static var wet_road := INF  # wet_seen 是在路的中線在哪時記的
static var wet_map := ""
static var wet_gen := 0  # 每清一次 wet_seen 加 1: 別的地方記了和水有關的答案, 看到這個變了就跟著重記
const WET_KEEP := 60000  # 記超過這麼多個就全部清掉重記 (一直往前走, 舊的用不到)


static var wet_front := -INF  # 問過最前面的 x: 修剪時只丟遠在後面的, 現在這一帶的答案留著不用重算


static func in_water(at: Vector2, margin: float) -> bool:
	if river_img.is_empty():
		return false
	wet_front = maxf(wet_front, at.x)
	if wet_seen.size() > WET_KEEP:
		# 只丟後面的舊答案。全部清掉的話, 下一幀畫野外要把這一帶幾千個點重算一次, 那一幀會明顯卡住
		for k: Vector3 in wet_seen.keys():
			if k.x < wet_front - 4000.0:
				wet_seen.erase(k)
		if wet_seen.size() > WET_KEEP:  # 修剪完還是太多 (例如一直站在原地問新點): 照舊全清
			wet_seen.clear()
			wet_new += 1
			wet_gen = wet_new
	var key := Vector3(at.x, at.y, margin)
	var hit: Variant = wet_seen.get(key)
	if hit == null:
		hit = water_here(at, margin)
		wet_seen[key] = hit
	return hit


static func water_here(at: Vector2, margin: float, blue := false) -> bool:
	var r := river_at(at.x)
	var kind := river_kind(r[0])
	var img := river_img[kind.x]
	var local := Vector2(at.x - r[1] + img.get_width() / 2.0, posmod(roundi(at.y - last_road) + img.get_height() / 2, img.get_height()))
	if kind.y == 1:
		local.x = img.get_width() - local.x
	if wet(img, local, margin, blue):
		return true
	var c := floori(at.x / LAKE_GAP)
	for dx in [-1, 0, 1]:
		var l := lake(c + dx, last_road)
		if not l.is_empty() and wet(lake_img[l[0]], at - l[1] + Vector2(lake_img[l[0]].get_size()) / 2.0, margin, blue):
			return true
	return false


# 王國平原的河、橋、湖 (畫在路後面: 河蓋過路, 橋再蓋在河上); road: 路中間的 y
static func water(g: Game, view: Rect2, road: float, side: Array) -> void:
	var stage: Stage = Stage.live  # 2.5D: 凹下去、有倒影的水
	# 凱昀 12/15: 水面的光不要一直動 -> 反光每格都一樣, 只有河裡的瀑布會流 (減少閃光時停著)
	var f := 0 if g.settings.calm else Time.get_ticks_msec() / 160 % GLINT_FRAMES
	for cx in range(floori((view.position.x - 300.0) / LAKE_GAP), ceili((view.end.x + 300.0) / LAKE_GAP)):
		var l := lake(cx, road)
		if not l.is_empty() and l[1].x > side[1] and l[1].x < side[2]:
			var size := Vector2(lake_img[l[0]].get_size())
			var corner: Vector2 = ((l[1] - size / 2.0) / SCALE).round() * SCALE
			if stage != null:
				stage.pour(lake_tex[l[0]], lake_glint[l[0]], 0, GLINT_FRAMES, Rect2(corner, size))
				continue
			g.draw_texture_rect(lake_tex[l[0]], Rect2(corner, size), false)
			glint(g, lake_glint[l[0]], Rect2(corner, size), 0)
	var half := Vector2(river_img[0].get_size()).x / 2.0
	var r := river_at(view.position.x - half)
	var x: float = r[1]
	var n: int = r[0]
	if x + half < view.position.x:
		x += RIVER_EVERY
		n += 1
	poured = poured or stage != null
	while x - half < view.end.x:
		if x < side[1] or x > side[2]:
			x += RIVER_EVERY
			n += 1
			continue
		var kind := river_kind(n)
		var tex := river_tex[kind.x]
		var size := Vector2(river_img[kind.x].get_size())  # 圖可能存一半大小 (slim)
		var y := road - size.y / 2.0 + floorf((view.position.y - (road - size.y / 2.0)) / size.y) * size.y
		while y < view.end.y:  # 上下接著畫 (圖的頭尾都在中線上, 接得起來)
			var rect := Rect2(roundf(x - size.x / 2.0), y, -size.x if kind.y == 1 else size.x, size.y)
			if stage != null:
				stage.pour(tex, river_glint[kind.x], f, GLINT_FRAMES, rect)
			else:
				g.draw_texture_rect(tex, rect, false)
				glint(g, river_glint[kind.x], rect, f)
			y += size.y
		var bs := Vector2(bridge_tex.get_width(), bridge_tex.get_height()) * SCALE
		bridges.append([bridge_tex, Rect2(((Vector2(x, road) - bs / 2.0) / SCALE).round() * SCALE, bs)])
		x += RIVER_EVERY
		n += 1


# 一個火裂縫 (有素材圖時): 都是一格 2×2 的像素。glow: 平常岩漿多亮; t: 發紅開始後幾秒
static func vent(g: Game, v: Vector2, state: String, t: float, glow: float) -> void:
	var box := Rect2((v / SCALE).round() * SCALE - VENT_SIZE / 2.0, VENT_SIZE)
	g.draw_texture_rect(vent_tex, box, false)
	var part := Rect2(Vector2.ZERO, VENT_SIZE / SCALE)
	if state == "warn" or state == "on":
		part.position.x = part.size.x
	var lava := Color(0.95, 0.35, 0.12, glow)
	if state == "warn":
		lava = Color(1.0, 0.6, 0.2, 0.85 if g.settings.calm else 0.6 + 0.4 * absf(sin(Time.get_ticks_msec() * 0.014)))  # 快噴了: 縫裡一閃一閃 (開「減少閃光」就一直亮著)
		var reach := D.VENT_REACH * (0.6 + 0.4 * clampf(t / D.VENT_WARN, 0.0, 1.0))
		for i in 48:  # 往外擴的一圈虛線: 等一下會燒到這裡
			var at := v + Vector2.from_angle(TAU * i / 48.0) * Vector2(reach, reach * 0.6)
			g.draw_rect(Rect2((at / SCALE).floor() * SCALE - Vector2(2, 0), Vector2(4, 2)), Color(1.0, 0.5, 0.18))
	elif state == "on":
		lava = Color(1.0, 0.85, 0.4)
	g.draw_texture_rect_region(vent_lava, box, part, lava)


# 噴出來的火: 蓋過地上的草, 人和怪再畫在火上面 (不然看不到自己站在火裡)
static func fires(g: Game, view: Rect2) -> void:
	var sim := g.sim
	if not Sprites.on or vent_tex == null or sim.vents.is_empty() or Terrain.vent_state(sim) != "on":
		return
	var f := clampi(floori((sim.vent_clock - (D.VENT_EVERY - D.VENT_ON)) / D.VENT_ON * VENT_FRAMES), 0, VENT_FRAMES - 1)
	var size := Vector2(VENT_FIRE.get_width() / float(VENT_FRAMES), VENT_FIRE.get_height())
	for v: Vector2 in sim.vents:
		if view.grow(D.VENT_REACH * 2.0).has_point(v):
			g.draw_texture_rect_region(vent_fire, Rect2(((v / SCALE).round() - Vector2(36, 46)) * SCALE, size * SCALE), Rect2(Vector2(f * size.x, 0), size))


# 灰燼荒原的火裂縫: 平常是黑色裂口, 快噴時發紅, 噴的時候整圈火光
static func vents(g: Game, view: Rect2) -> void:
	var sim := g.sim
	var state := Terrain.vent_state(sim)
	var now := Time.get_ticks_msec() / 1000.0
	var t := sim.vent_clock - (D.VENT_EVERY - D.VENT_ON - D.VENT_WARN)  # 發紅開始後幾秒
	var near := view.grow(D.VENT_REACH + 8.0)
	for v: Vector2 in sim.vents:
		if not near.has_point(v):
			continue
		var seed := v.x * 0.013 + v.y * 0.007
		if Sprites.on and vent_tex != null:
			vent(g, v, state, t, 0.35 + 0.15 * sin(now * 2.0 + seed * 9.0))
			continue
		g.draw_set_transform(v, 0, Vector2(1, 0.6))  # 地上的坑: 壓扁的圓, 邊上一圈隆起的焦土
		g.draw_circle(Vector2.ZERO, D.VENT_REACH, Color(0.09, 0.06, 0.06, 0.6))
		g.draw_arc(Vector2.ZERO, D.VENT_REACH, 0, TAU, 32, Color(0.35, 0.3, 0.28, 0.5), 3.0)
		g.draw_set_transform(Vector2.ZERO)
		var glow := 0.35 + 0.15 * sin(now * 2.0 + seed * 9.0)  # 平常: 縫裡暗暗發紅
		var lava := Color(0.85, 0.25, 0.1)
		if state == "warn":
			glow = 0.6 + 0.4 * absf(sin(now * 14.0))  # 快噴了: 縫裡一閃一閃
			lava = Color(1.0, 0.55, 0.2)
			g.draw_set_transform(v, 0, Vector2(1, 0.6))
			g.draw_arc(Vector2.ZERO, D.VENT_REACH * (0.6 + 0.4 * clampf(t / D.VENT_WARN, 0.0, 1.0)), 0, TAU, 32, Color(1.0, 0.4, 0.15, 0.8), 3.0)
			g.draw_set_transform(Vector2.ZERO)
		elif state == "on":
			glow = 1.0
			lava = Color(1.0, 0.8, 0.35)
		for i in 5:  # 從中間往外裂開的縫
			var a := seed * 5.0 + TAU * i / 5.0
			var tip := Vector2.from_angle(a) * Vector2(1, 0.6) * D.VENT_REACH * (0.65 + 0.25 * sin(seed * 3.0 + i))
			var mid := tip * 0.5 + Vector2.from_angle(a + 1.4) * 6.0
			g.draw_polyline(PackedVector2Array([v, v + mid, v + tip]), Color(0.04, 0.02, 0.02), 5.0)
			g.draw_polyline(PackedVector2Array([v, v + mid, v + tip]), Color(lava, glow), 2.0)
		if state == "on":  # 噴火: 地上一圈火光, 中間一根根往上竄的火舌
			var up := 1.0 - absf((sim.vent_clock - (D.VENT_EVERY - D.VENT_ON)) / D.VENT_ON - 0.5) * 2.0  # 中段最高
			g.draw_set_transform(v, 0, Vector2(1, 0.6))
			g.draw_circle(Vector2.ZERO, D.VENT_REACH, Color(1.0, 0.45, 0.1, 0.4))
			g.draw_circle(Vector2.ZERO, D.VENT_REACH * 0.5, Color(1.0, 0.85, 0.4, 0.55))
			g.draw_set_transform(Vector2.ZERO)
			for i in 7:
				var x := (float(i) / 6.0 - 0.5) * D.VENT_REACH * 1.3
				var tall := (40.0 + 30.0 * absf(sin(now * 11.0 + i * 1.9))) * (0.4 + 0.6 * up) * (1.0 - absf(x) / D.VENT_REACH * 0.7)
				var base := v + Vector2(x, absf(x) * 0.2)
				g.draw_colored_polygon(PackedVector2Array([base + Vector2(-9, 0), base + Vector2(9, 0), base + Vector2(sin(now * 9.0 + i) * 6.0, -tall)]), Color(1.0, 0.5, 0.12, 0.75))
				g.draw_colored_polygon(PackedVector2Array([base + Vector2(-4, 0), base + Vector2(4, 0), base + Vector2(sin(now * 9.0 + i) * 4.0, -tall * 0.6)]), Color(1.0, 0.92, 0.5, 0.85))


# 泥沼: 一攤一攤鋪上去 (大小就是會變慢的範圍), 每攤輪流左右翻面才不會都長一樣; 上面冒兩個泡泡
static func mud(g: Game, view: Rect2) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	var side := MUD_SIZE * SCALE
	var near := view.grow(D.MUD_REACH + 8.0)
	for m: Vector2 in g.sim.mud:
		if not near.has_point(m):
			continue
		var flip := int(absf(m.x)) % 2 == 0
		g.draw_texture_rect(mud_tex, Rect2(((m - Vector2(side, side) / 2.0) / SCALE).round() * SCALE, Vector2(-side if flip else side, side)), false)
		for i in 2:
			var t := fmod(now * 0.45 + m.x * 0.013 + i * 0.5, 1.0)  # 一顆泡泡從冒出來到破掉
			var at := m + Vector2.from_angle(m.x * 0.7 + i * 2.4 + floorf(now * 0.45 + m.x * 0.013 + i * 0.5) * 2.1) * D.MUD_REACH * 0.55
			if t < 0.8:
				g.fx.ring(g, at, 2.0 + 5.0 * t, Color(0.5, 0.4, 0.28, 0.9), 2.0)
			else:
				g.fx.ring(g, at, 9.0 + (t - 0.8) * 30.0, Color(0.5, 0.4, 0.28, (1.0 - t) * 4.0), 2.0)


# 素材圖關掉時: 色塊畫的草地、路、泥沼 (和原本一樣)
static func blocks(g: Game) -> void:
	var sim := g.sim
	var view := Rect2(g.camera.position - Vector2(1000, 700) / g.camera.zoom, Vector2(2000, 1400) / g.camera.zoom)
	g.draw_rect(view, Color("4f6b3a"))
	var step := 120.0
	var start := (view.position / step).floor() * step
	var y := start.y
	while y < view.end.y:
		var x := start.x
		while x < view.end.x:
			var wobble := Vector2(sin(x * 0.013 + y) * 30, cos(y * 0.017 + x) * 30)
			g.draw_rect(Rect2(Vector2(x, y) + wobble, Vector2(10, 4)), Color("5d7c44"))
			x += step
		y += step
	g.draw_rect(Rect2(Vector2(view.position.x, sim.beast.y + 40), Vector2(view.size.x, 70)), Color(0.42, 0.35, 0.25, 0.35))  # 巨獸走過的路
	if not sim.vents.is_empty():
		vents(g, view)
	if not D.MAPS[sim.map].mud:
		return
	g.draw_rect(Rect2(g.camera.position - Vector2(1200, 900) / g.camera.zoom, Vector2(2400, 1800) / g.camera.zoom), Color(0.1, 0.15, 0.2, 0.3))
	for m in sim.mud:
		g.draw_circle(m, D.MUD_REACH, Color(0.16, 0.2, 0.14, 0.85))
		g.draw_circle(m + Vector2(-14, -10), D.MUD_REACH * 0.5, Color(0.22, 0.28, 0.2, 0.9))
