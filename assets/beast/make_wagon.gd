# 戰車圖 (D-027 提議中): 用 Tiny Town／Tiny Dungeon 的圖塊拼出移動堡壘, 存成 wagon.png (原尺寸, 遊戲裡放大 3 倍)
# 設計參考成員二給的戰車圖: 木甲板加欄杆、鐵條木樑的車身、四個輪子、中間有梯子、車頭掛旗子和拖桿
# 三包裡沒有輪子: 輪子照素材包的配色一格一格畫
# 也一起拼戰車前面的馬車 cart.png (D-028 提議中)
# 跑法: godot --headless --path . -s assets/beast/make_wagon.gd
extends SceneTree

const TOWN := "res://assets/kenney_tiny_town/tilemap_packed.png"
const DUNGEON := "res://assets/kenney_tiny_dungeon/tilemap_packed.png"
const SIZE := Vector2i(152, 74)
const DECK := Rect2i(16, 8, 112, 32)  # 甲板: 7 × 2 格; 中心要對齊 data.gd 的 SLOTS 中心 (view/sprites.gd 的 WAGON_AT)
const STAIRS_X := 64  # 前面欄杆在這一格斷開放梯子
const WHEELS := [30, 50, 94, 114]  # 輪子中心的 x
const WHEEL_Y := 60
const CART_SIZE := Vector2i(84, 50)
const CART_DECK := Rect2i(8, 14, 64, 16)  # 馬車甲板: 4 × 1 格
const CART_WHEELS := [22, 58]
const CART_WHEEL_Y := 39
const OUTLINE := Color("2b1d24")
const IRON := Color("9ba3b8")
const IRON_DARK := Color("5d6379")
const WOOD := Color("c8834e")
const WOOD_DARK := Color("7c4a33")
const GOLD := Color("f0c05a")
const HULL := Color("8e3236")  # 車身木樑後面的紅色板子

var town: Image
var dungeon: Image
var out: Image


func _initialize() -> void:
	town = Image.load_from_file(ProjectSettings.globalize_path(TOWN))
	dungeon = Image.load_from_file(ProjectSettings.globalize_path(DUNGEON))
	town.convert(Image.FORMAT_RGBA8)
	dungeon.convert(Image.FORMAT_RGBA8)
	out = Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	# 車身: 先鋪紅色板子加深色外框, 再疊鐵條木樑兩層
	out.fill_rect(Rect2i(DECK.position.x - 1, DECK.end.y, DECK.size.x + 2, 24), OUTLINE)
	out.fill_rect(Rect2i(DECK.position.x, DECK.end.y + 1, DECK.size.x, 22), HULL)
	# 鐵條木樑 (Tiny Dungeon 7, 6／8, 6)
	for x in range(DECK.position.x, DECK.end.x, 16):
		put(dungeon, Vector2i(7 if x % 32 == 0 else 8, 6), Vector2i(x, DECK.end.y - 2))
		put(dungeon, Vector2i(8 if x % 32 == 0 else 7, 6), Vector2i(x, DECK.end.y + 10))
	# 甲板: 木板 (Tiny Town 1, 6), 最左邊一格用有邊的 0, 6
	for y in range(DECK.position.y, DECK.end.y, 16):
		for x in range(DECK.position.x, DECK.end.x, 16):
			put(town, Vector2i(0 if x == DECK.position.x else 1, 6), Vector2i(x, y))
	# 欄杆: 後面、前面 (Tiny Town 9, 6), 左右 (11, 4)
	for x in range(DECK.position.x, DECK.end.x, 16):
		put(town, Vector2i(9, 6), Vector2i(x, DECK.position.y - 9))
	for y in range(DECK.position.y - 6, DECK.end.y - 6, 16):
		put(town, Vector2i(11, 4), Vector2i(DECK.position.x - 8, y))
		put(town, Vector2i(11, 4), Vector2i(DECK.end.x - 8, y))
	for x in range(DECK.position.x, DECK.end.x, 16):
		if x != STAIRS_X:
			put(town, Vector2i(9, 6), Vector2i(x, DECK.end.y - 9))
	# 車頭: 拖桿 (Tiny Town 木頭 10, 8) 和紅旗 (Tiny Dungeon 5, 2)
	put(town, Vector2i(10, 8), Vector2i(DECK.end.x + 2, DECK.end.y + 4))
	put(dungeon, Vector2i(5, 2), Vector2i(DECK.end.x - 6, DECK.end.y - 4), true)
	# 輪子, 再把梯子 (Tiny Dungeon 7, 5) 疊在最前面
	for x in WHEELS:
		wheel(Vector2i(x, WHEEL_Y))
	put(dungeon, Vector2i(7, 5), Vector2i(STAIRS_X, DECK.end.y - 4))
	put(dungeon, Vector2i(7, 5), Vector2i(STAIRS_X, DECK.end.y + 12))
	out.save_png(ProjectSettings.globalize_path("res://assets/beast/wagon.png"))
	print("wagon ", out.get_size())
	cart()
	quit()


# D-028 提議中: 戰車前面的馬車 (載救回來的人和木頭、石頭): 和戰車同樣的做法, 甲板 4 格寬 1 格深、兩個輪子
func cart() -> void:
	out = Image.create(CART_SIZE.x, CART_SIZE.y, false, Image.FORMAT_RGBA8)
	var deck := CART_DECK
	out.fill_rect(Rect2i(deck.position.x - 1, deck.end.y, deck.size.x + 2, 16), OUTLINE)
	out.fill_rect(Rect2i(deck.position.x, deck.end.y + 1, deck.size.x, 14), HULL)
	for x in range(deck.position.x, deck.end.x, 16):
		put(dungeon, Vector2i(7 if x % 32 == 0 else 8, 6), Vector2i(x, deck.end.y - 2))
	for x in range(deck.position.x, deck.end.x, 16):
		put(town, Vector2i(0 if x == deck.position.x else 1, 6), Vector2i(x, deck.position.y))
	for x in range(deck.position.x, deck.end.x, 16):
		put(town, Vector2i(9, 6), Vector2i(x, deck.position.y - 9))
	put(town, Vector2i(11, 4), Vector2i(deck.position.x - 8, deck.position.y - 6))
	put(town, Vector2i(11, 4), Vector2i(deck.end.x - 8, deck.position.y - 6))
	for x in range(deck.position.x, deck.end.x, 16):
		put(town, Vector2i(9, 6), Vector2i(x, deck.end.y - 9))
	put(town, Vector2i(10, 8), Vector2i(deck.end.x - 2, deck.end.y))  # 拖桿 (接馬)
	for x in CART_WHEELS:
		wheel(Vector2i(x, CART_WHEEL_Y))
	out.save_png(ProjectSettings.globalize_path("res://assets/beast/cart.png"))
	print("cart ", out.get_size())


# 貼一格 16×16 的圖塊 (透明的地方不蓋掉底下); only_warm: 只留紅黃色的部分再描一圈外框 (旗子那格有石牆底)
func put(sheet: Image, cell: Vector2i, at: Vector2i, only_warm := false) -> void:
	var tile := sheet.get_region(Rect2i(cell * 16, Vector2i(16, 16)))
	if only_warm:
		var keep := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		for y in 16:
			for x in 16:
				var c := tile.get_pixel(x, y)
				if c.a > 0.0 and c.r - c.b > 0.15:
					keep.set_pixel(x, y, c)
		tile = keep.duplicate()
		for y in 16:
			for x in 16:
				if keep.get_pixel(x, y).a > 0.0:
					continue
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var q: Vector2i = Vector2i(x, y) + d
					if q.x >= 0 and q.y >= 0 and q.x < 16 and q.y < 16 and keep.get_pixelv(q).a > 0.0:
						tile.set_pixel(x, y, OUTLINE)
						break
	out.blend_rect(tile, Rect2i(Vector2i.ZERO, tile.get_size()), at)


# 輪子: 深色外框、鐵輪框、木頭輪面加 8 根輪輻、金色輪軸
func wheel(center: Vector2i) -> void:
	for y in range(-10, 11):
		for x in range(-10, 11):
			var d := Vector2(x, y).length()
			var c := Color(0, 0, 0, 0)
			if d <= 9.5:
				c = OUTLINE
			if d <= 8.5:
				c = IRON
			if d <= 7.0:
				c = IRON_DARK
			if d <= 6.0:
				var angle := fposmod(atan2(y, x), PI / 4.0)
				c = WOOD_DARK if angle < 0.22 or angle > PI / 4.0 - 0.22 else WOOD
			if d <= 2.5:
				c = OUTLINE
			if d <= 1.6:
				c = GOLD
			if c.a > 0.0:
				var p := center + Vector2i(x, y)
				if Rect2i(Vector2i.ZERO, out.get_size()).has_point(p):
					out.set_pixelv(p, c)
