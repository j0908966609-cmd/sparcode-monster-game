extends RefCounted
# 原創像素圖, 直接用文字畫。一個字 = 一個像素, "." 是透明。
# shortcut: 用程式產生圖, 之後有正式美術圖檔就整個換掉

const PX := 4  # 一個像素在畫面上的大小

const PALETTE := {
	"k": "14101c", "w": "f4ecd8", "s": "e8b48c", "b": "3f7fd6", "B": "274f93", "r": "c8434a", "R": "7d2438",
	"y": "ffd45e", "o": "e08a2e", "n": "8a5a34", "N": "573620", "g": "4f9a4a", "G": "2a5f3c", "l": "8fd16a",
	"a": "b9bccb", "A": "767a90", "d": "45475c", "p": "c874f5", "P": "7a3cb0", "c": "7ef2e0", "t": "9c7b66", "T": "6a5048",
}

const SPRITES := {
	"hero": [
		"....kkkk....", "...kyyyyk...", "..kyyyyyyk..", "..kysssssk..", "..ksskssk...", "...kssssk...",
		"..kbbbbbbk..", ".ksbbyybbsk.", ".kskBBBBksk.", "...kBkkBk...", "...kNk.kNk..", "...kk...kk.."],
	"monster": [
		"..k......k..", "..kk....kk..", "..kRkkkkRk..", ".krrrrrrrrk.", "krrrrrrrrrrk", "krykrrrrkyrk",
		"krrrrrrrrrrk", "krRwkwkwkRrk", ".kRRRRRRRRk.", "..kRkkkkRk..", "..kk....kk.."],
	"monster2": [
		"............", "..k......k..", "..kkkkkkkk..", ".krrrrrrrrk.", "krrrrrrrrrrk", "krykrrrrkyrk",
		"krrrrrrrrrrk", "krRwkwkwkRrk", ".kRRRRRRRRk.", ".kRk....kRk.", ".kk......kk."],
	"keep": [
		"........kr......", "........krrr....", "........krrrr...", "........k.......", ".kk.kk.kkk.kk.kk", ".kakkakkakkakkak",
		".kaaaaaaaaaaaaak", ".kAAAAAAAAAAAAAk", "..kaaaaaaaaaaak.", "..kayykaaakyyak.", "..kayykaaakyyak.", "..kaaaaaaaaaaak.",
		"..kAaaakkkaaaAk.", "..kaaakNNNkaaak.", "..kaaakNyNkaaak.", "..kkkkkkkkkkkkk."],
	"arrow_tower": [
		"....kkkk....", "...kooook...", "..koooooook.", ".kkkkkkkkkk.", "..knyknykk..", "..knkknkkk..",
		"..kNnnnnNk..", "...knNNnk...", "...knnnnk...", "...knNNnk...", "..kNnnnnNk..", "..kkkkkkkk.."],
	"cannon": [
		"............", "......kkkkk.", ".....kdddddk", "....kddddkkk", "...kddddk...", "..kdAAddk...",
		".kddAAdddk..", ".kddddddk...", ".kkkkkkkkk..", "knnnnnnnnnk.", "kNkkNNNkkNk.", ".kk.....kk.."],
	"木": [
		".....kkkk.....", "...kkgllgkk...", "..kgllgggggk..", ".kglgggggGggk.", ".kgggggGggggk.", "kggGgggggggGgk",
		"kgggggggGggGGk", ".kGggGgggGGGk.", "..kGGGGGGGGk..", "...kkkNnkkk...", ".....kNnk.....", ".....kNnk.....", "....kNNnnk....", "....kkkkkk...."],
	"石": [
		"............", "....kkkk....", "...kaaaak...", "..kaawaaAk..", ".kaaaaaAAAk.", ".kaaaakaAAk.",
		"kaaAakaaAAdk", "kaAAAAAAAddk", "kdddddddddk.", ".kkkkkkkkk.."],
	"礦": [
		".....kk.....", "....kpwk....", "....kppk.kk.", ".kk.kpPkkpk.", "kpwkkpPkppPk", "kppPkpPkpPPk",
		".kpPkpPkpPk.", ".kpPPpPPPPk.", "kAAkPPPPkAAk", "kdddkkkkdddk", ".kkkk..kkkk."],
	"商人屋": [
		"......kkkk......", "....kkyoyokk....", "..kkyoyoyoyokk..", ".kyoyoyoyoyoyok.", "kkkkkkkkkkkkkkkk", ".knnnnnnnnnnnnk.",
		".knkkkknnkssknk.", ".knkyykknkskknk.", ".knkyykkkkbbkkk.", ".knkkkknnnnnnnk.", ".kNNNNNNNNNNNNk.", ".kkkkkkkkkkkkkk."],
	"弓手屋": [
		".......kk.......", ".....kkggkk.....", "...kkggggggkk...", ".kkggggGGggggkk.", "kGGGGGGGGGGGGGGk", ".kkkkkkkkkkkkkk.",
		".ktttkkkkkkkttk.", ".ktttkNNnNNkttk.", ".kykkkNNnNNkttk.", ".kyktkNNyNNkttk.", ".kTTTkNNnNNkTTk.", ".kkkkkkkkkkkkkk."],
	"兵營": [
		".kr..........kr.", ".krr.........krr", ".k...kkkkkk..k..", ".kkkkrrrrrrkkkk.", "kRRrrrrrrrrrrRRk", "kkkkkkkkkkkkkkkk",
		".kaaaaaaaaaaaak.", ".kaAkkaaaakkAak.", ".kaaaakkkkaaaak.", ".kaaakdddkkaaak.", ".kAAAkdddkkAAAk.", ".kkkkkkkkkkkkkk."],
	"gem": [".kk.", "kcwk", "kcck", ".kk."],
	"axe": ["..kkk.", ".kaawk", "kaaank", "kaaknk", ".kk.nk", "....kk"],
	"leg": [
		"..kkkkkkkkkk..", ".kttttttttttk.", ".ktttTtttttTk.", ".kttttttTtttk.", ".kTtttttttTTk.", "kttttTtttttttk",
		"kTTTTTTTTTTTTk", "kwkTkwwkTkwwkk", ".k..k..k..k..."],
	"head": [
		"..kkkkkkkkk.........", ".kTtttttttTkkk......", "kTttttttttttttkk....", "ktttttttttttttttkk..", "ktttttkkkttttttttTk.", "kttttkyykktttttttttk",
		"kttttkykkktttttttttk", "kttttttttttttttktktk", "ktttttttttttttttttTk", "kTtttttTTTTTTTTTTTk.", "kTtttTkwkwkwkwkwkk..", "kTTttTTkkkkkkkkk....",
		".kTTTTTTTTTTTk......", "..kkkkkkkkkkk......."],
}

# 地形塊配色: 底, 紋路, 邊
const PATCHES := {"沼澤": ["3b4a2a", "5d6e34", "262f1c"], "冰面": ["8fc6dd", "e4f6fb", "5b8fb0"], "熔岩": ["c4461f", "ffb23e", "4a1d16"], "岩石": ["767a90", "b9bccb", "2c2d3d"]}

static func patch(kind: String, radius: float) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = kind.hash()
	var r := int(radius) / PX
	var colors: Array = PATCHES[kind]
	var img := Image.create_empty(r * 2, r * 2, false, Image.FORMAT_RGBA8)
	for y in r * 2:
		for x in r * 2:
			var off := Vector2(x - r + 0.5, y - r + 0.5)
			var edge := r - off.length() - (sin(off.angle() * 7) + 1.0)  # 邊緣不規則
			if edge > 0:
				img.set_pixel(x, y, Color(colors[2] if edge < 2 else colors[0]))
	for i in r * 2:
		var at := Vector2i(rng.randi_range(r / 3, r * 5 / 3), rng.randi_range(r / 3, r * 5 / 3))
		if Vector2(at - Vector2i(r, r)).length() < r - 6:
			img.fill_rect(Rect2i(at, Vector2i(rng.randi_range(2, 4), 1)), Color(colors[1]))
	return upscale(img)

# 地形配色: 底色, 暗點, 亮點
const BIOMES := [
	["33513a", "2a4433", "4c7344"], ["8a6b45", "755838", "a8885a"], ["3d5266", "334558", "5d7890"], ["56324a", "46283e", "78486a"],
]

static func sprite(id: String, swap := {}) -> ImageTexture:
	var rows: Array = SPRITES[id]
	var width := 0
	for row in rows:
		width = maxi(width, row.length())
	var img := Image.create_empty(width, rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			var c: String = rows[y][x]
			if c != ".":
				img.set_pixel(x, y, Color(PALETTE[swap.get(c, c)]))
	return upscale(img)

static func upscale(img: Image) -> ImageTexture:
	img.resize(img.get_width() * PX, img.get_height() * PX, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)

static func ground(biome: int) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 + biome
	var colors: Array = BIOMES[biome]
	var img := Image.create_empty(96, 96, false, Image.FORMAT_RGBA8)
	img.fill(Color(colors[0]))
	for i in 260:
		var at := Vector2i(rng.randi_range(0, 94), rng.randi_range(0, 94))
		img.fill_rect(Rect2i(at, Vector2i(rng.randi_range(1, 2), 1)), Color(colors[1]))
	for i in 45:  # 草叢 / 碎石
		var at := Vector2i(rng.randi_range(1, 93), rng.randi_range(2, 93))
		for p in [Vector2i(0, 0), Vector2i(1, -1), Vector2i(2, 0), Vector2i(1, 0)]:
			img.set_pixelv(at + p, Color(colors[2]))
	return upscale(img)

# 巨獸的背: 龜殼板塊 + 青苔
static func shell(size: Vector2) -> ImageTexture:
	var w := int(size.x) / PX
	var h := int(size.y) / PX
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var centers: Array[Vector2] = []
	for row in 6:
		for col in 7:
			centers.append(Vector2(col * 19 + (row % 2) * 9, row * 16) + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3)))
	for y in h:
		for x in w:
			var corner := Vector2(maxi(0, maxi(9 - x, x - (w - 10))), maxi(0, maxi(9 - y, y - (h - 10))))
			var edge := mini(mini(x, w - 1 - x), mini(y, h - 1 - y))
			if corner.length() > 9.5:
				continue
			# 離最近和第二近的板塊中心一樣遠的地方就是縫
			var first := 999.0
			var second := 999.0
			var nearest := Vector2.ZERO
			for c in centers:
				var d: float = c.distance_to(Vector2(x, y))
				if d < first:
					second = first
					first = d
					nearest = c
				elif d < second:
					second = d
			var color := "t"
			if second - first < 1.2:
				color = "N"
			elif second - first < 3.0:
				color = "T"
			elif y < nearest.y - 4:
				color = "t" if (x + y) % 5 != 0 else "T"
			if edge < 3 or corner.length() > 7.0:
				color = "N"
			if edge == 0 or corner.length() > 8.5:
				color = "k"
			img.set_pixel(x, y, Color(PALETTE[color]).darkened(0.12))
	for i in 38:
		var at := Vector2i(rng.randi_range(6, w - 12), rng.randi_range(6, h - 10))
		img.fill_rect(Rect2i(at, Vector2i(rng.randi_range(2, 5), 2)), Color(PALETTE["G"]))
		img.fill_rect(Rect2i(at + Vector2i(1, -1), Vector2i(2, 1)), Color(PALETTE["g"]))
	return upscale(img)
