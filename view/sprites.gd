extends RefCounted
# 素材圖對照表: 遊戲裡的名字 -> 哪張圖的哪一格。view/draw.gd 查得到就畫圖, 查不到就照舊畫色塊。
# 換素材包只要改這個檔案: 在 SHEETS 加新的圖, 再把下面各表的 sheet 和 cell 改掉 (來源與授權記在 docs/素材來源.md)。
#
# 每一筆的欄位:
#   sheet   用 SHEETS 裡的哪張圖
#   cell    第幾欄、第幾列 (從 0 算, 一格 CELL 像素)
#   scale   放大幾倍 (整數; 16 像素的圖放大 2 倍就是畫面上 32)。怪的大小要蓋得住 data.gd 的 size (半徑)
#   tint    染色 (可省略)
#   offset  畫的位置往哪邊移幾個畫面像素 (可省略)
#   faces_left  原圖朝左就寫 true (可省略; 沒寫當作朝右或正面)

const CELL := 16
const SHEETS := {
	"dungeon": "res://assets/kenney_tiny_dungeon/tilemap_packed.png",
	"town": "res://assets/kenney_tiny_town/tilemap_packed.png",
	"creatures": "res://assets/tiny_creatures/tilemap_packed.png",
	"beast": "res://assets/beast/beast.png",  # 巨獸: 自己畫的 (assets/beast/make_beast.py)
	"wagon": "res://assets/beast/wagon.png",  # D-027 提議中: 取代巨獸的戰車, 用 Tiny Town／Tiny Dungeon 圖塊拼的 (assets/beast/make_wagon.gd)
}
const WAGON_AT := Vector2(-216, -86)  # 戰車圖左上角離巨獸位置多遠 (放大 3 倍後): 甲板中心 (圖上 72, 24) 對齊 data.gd 的 SLOTS 中心 (0, -14)
const WAGON_SCALE := 3

const HEROES := {
	"獵人": {"sheet": "dungeon", "cell": Vector2i(4, 9), "scale": 2},  # 綠頭巾的遊俠
	"鬥士": {"sheet": "dungeon", "cell": Vector2i(3, 7), "scale": 2},  # 戴角盔的戰士
	"術士": {"sheet": "dungeon", "cell": Vector2i(0, 7), "scale": 2},  # 紫袍白鬍子的法師
}

const ENEMIES := {
	"爬行者": {"sheet": "dungeon", "cell": Vector2i(2, 10), "scale": 2},  # 蜘蛛
	"重甲": {"sheet": "creatures", "cell": Vector2i(8, 12), "scale": 3},  # 鐵魔像
	"衝鋒者": {"sheet": "creatures", "cell": Vector2i(0, 16), "scale": 2},  # 山豬
	"吐酸者": {"sheet": "creatures", "cell": Vector2i(0, 4), "scale": 2},  # 綠蛇
	"分裂者": {"sheet": "creatures", "cell": Vector2i(5, 7), "scale": 2},  # 紫色大蟲
	"自爆蟲": {"sheet": "creatures", "cell": Vector2i(3, 0), "scale": 2},  # 火焰骷髏頭
	"治療者": {"sheet": "creatures", "cell": Vector2i(3, 1), "scale": 2},  # 蘑菇人
	"角獸": {"sheet": "creatures", "cell": Vector2i(0, 2), "scale": 3},  # 牛頭人
	"角獸王": {"sheet": "creatures", "cell": Vector2i(3, 12), "scale": 5},  # 紅色有角的食人魔
	"飛蝠": {"sheet": "creatures", "cell": Vector2i(8, 13), "scale": 2},  # 棕色蝙蝠
	"鑽地蟲": {"sheet": "creatures", "cell": Vector2i(4, 14), "scale": 2},  # 棕色長蟲
	"攻城蟲": {"sheet": "creatures", "cell": Vector2i(5, 14), "scale": 3},  # 橘色蠍子
	"深淵母巢": {"sheet": "creatures", "cell": Vector2i(1, 12), "scale": 5},  # 深綠色觸手團
	"酸霧女王": {"sheet": "creatures", "cell": Vector2i(5, 2), "scale": 5},  # 綠色蛇髮女妖
	"擄人怪": {"sheet": "creatures", "cell": Vector2i(0, 1), "scale": 3},  # 紫衣綠皮哥布林
}

# 射出去的東西: 武器或塔射擊時, 這張圖沿著射出去的線飛過去 (名字 = 誰射的)。沒列的只畫線
const SHOTS := {
	"飛刀": {"sheet": "dungeon", "cell": Vector2i(7, 8), "scale": 2},  # 短刀
	"長矛": {"sheet": "dungeon", "cell": Vector2i(11, 10), "scale": 2},  # 長矛
	"迴旋鏢": {"sheet": "dungeon", "cell": Vector2i(11, 9), "scale": 2},  # 單手斧 (三包裡沒有迴旋鏢)
	"落雷": {"sheet": "creatures", "cell": Vector2i(6, 5), "scale": 2},  # 藍色火苗
	"隕石": {"sheet": "creatures", "cell": Vector2i(5, 5), "scale": 3},  # 橘色火苗
	"箭塔": {"sheet": "town", "cell": Vector2i(11, 9), "scale": 2},  # 箭
	"砲塔": {"sheet": "town", "cell": Vector2i(9, 8), "scale": 2},  # 炸彈
	"冰霜塔": {"sheet": "creatures", "cell": Vector2i(9, 5), "scale": 2},  # 小冰晶
	"毒霧塔": {"sheet": "dungeon", "cell": Vector2i(6, 10), "scale": 2},  # 綠色小瓶
}
const AXE := {"sheet": "dungeon", "cell": Vector2i(10, 9), "scale": 2}  # 旋斧: 繞著英雄轉的雙刃斧 (進化成風暴斧時放大、染橘)

# 路邊被困的人 (D-018 提議中) 和籠子
const PEOPLE := {
	"獵戶": {"sheet": "dungeon", "cell": Vector2i(4, 7), "scale": 2},  # 棕髮的人
	"國民": {"sheet": "dungeon", "cell": Vector2i(1, 7), "scale": 2},  # 村民
	"籠子": {"sheet": "dungeon", "cell": Vector2i(5, 6), "scale": 3},  # 鐵柵
}

# 野外的裝飾 (只是畫面, 不擋路、不能採): 每 DECOR_GAP 見方一格, 照位置決定放不放、放哪一個, 每次都一樣
const DECOR := [
	{"sheet": "town", "cell": Vector2i(5, 0), "scale": 3},  # 灌木
	{"sheet": "town", "cell": Vector2i(5, 2), "scale": 2},  # 紅蘑菇
	{"sheet": "town", "cell": Vector2i(5, 1), "scale": 2},  # 小芽
]
const DECOR_GAP := 220.0
const DECOR_CHANCE := 30  # 每格有幾 % 放東西

# 塔 = 塔身 (每種塔共用) + 頂上一個代表這種塔的圖。滿級: 底下多墊一層 TOWER_RAISE、頂上的圖加金邊
const TOWER_BASE := {"sheet": "town", "cell": Vector2i(6, 8), "scale": 2, "offset": Vector2(0, -6)}  # 有城垛的塔頂
const TOWER_RAISE := {"sheet": "town", "cell": Vector2i(5, 10), "scale": 2, "offset": Vector2(0, -6)}  # 有窗的石牆
const TOWERS := {
	"箭塔": {"sheet": "town", "cell": Vector2i(10, 9), "scale": 2, "offset": Vector2(0, -28)},  # 弓
	"砲塔": {"sheet": "town", "cell": Vector2i(9, 8), "scale": 2, "offset": Vector2(0, -28)},  # 炸彈
	"冰霜塔": {"sheet": "creatures", "cell": Vector2i(9, 5), "scale": 2, "offset": Vector2(0, -28)},  # 小冰晶
	"雷塔": {"sheet": "creatures", "cell": Vector2i(9, 8), "scale": 2, "offset": Vector2(0, -28)},  # 藍色光球
	"毒霧塔": {"sheet": "dungeon", "cell": Vector2i(6, 9), "scale": 2, "offset": Vector2(0, -28)},  # 綠藥水
	"修補塔": {"sheet": "dungeon", "cell": Vector2i(7, 9), "scale": 2, "offset": Vector2(0, -28)},  # 紅藥水
}

const ITEMS := {
	"晶簇": {"sheet": "creatures", "cell": Vector2i(9, 8), "scale": 3, "tint": Color(0.45, 1.0, 0.55), "offset": Vector2(0, -6)},  # 藍色光球染綠
	"養分": {"sheet": "creatures", "cell": Vector2i(9, 5), "scale": 2, "tint": Color(0.55, 1.0, 0.45)},  # 小冰晶染綠
	"經驗": {"sheet": "creatures", "cell": Vector2i(6, 5), "scale": 2},  # 藍色小火苗
	"寶箱": {"sheet": "dungeon", "cell": Vector2i(5, 7), "scale": 3, "offset": Vector2(0, -4)},
	"樹": {"sheet": "town", "cell": Vector2i(4, 1), "scale": 3, "offset": Vector2(0, -12)},  # D-025 提議中: 高的綠樹下半 (樹幹)
	"樹頂": {"sheet": "town", "cell": Vector2i(4, 0), "scale": 3, "offset": Vector2(0, -60)},  # 高的綠樹上半, 疊在「樹」上面
	"石": {"sheet": "town", "cell": Vector2i(7, 3), "scale": 4},  # 草地上的一堆石頭
}

# ---- 王城 (D-025 提議中, 範本): 建築用 Tiny Town／Tiny Dungeon 的格子拼, 每一格放大 TOWN_SCALE 倍 ----
# 每棟是由上到下的幾列格子 (欄, 列), 最下面一列貼著地面、以建築位置為中心
const TOWN_SCALE := 3
const TOWN_HOUSES := {
	"城門": [[Vector2i(3, 8), Vector2i(4, 8)], [Vector2i(3, 9), Vector2i(4, 9)], [Vector2i(3, 10), Vector2i(4, 10)]],  # 有城垛的拱門
	"酒館": [[Vector2i(4, 4), Vector2i(5, 4), Vector2i(6, 4)], [Vector2i(4, 5), Vector2i(5, 5), Vector2i(6, 5)], [Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6)], [Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7)]],  # 紅屋頂石屋
	"鐵匠鋪": [[Vector2i(0, 4), Vector2i(1, 4), Vector2i(2, 4)], [Vector2i(0, 5), Vector2i(1, 5), Vector2i(2, 5)], [Vector2i(0, 6), Vector2i(1, 6), Vector2i(2, 6)], [Vector2i(0, 7), Vector2i(1, 7), Vector2i(2, 7)]],  # 灰屋頂木屋
	"收容所": [[Vector2i(0, 4), Vector2i(1, 4), Vector2i(2, 4)], [Vector2i(0, 5), Vector2i(1, 5), Vector2i(2, 5)], [Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6)], [Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7)]],  # 灰屋頂石屋
	"伐木場": [[Vector2i(0, 5), Vector2i(2, 5)], [Vector2i(0, 6), Vector2i(2, 6)], [Vector2i(0, 7), Vector2i(1, 7)]],  # 小木屋
	"採石場": [[Vector2i(4, 5), Vector2i(6, 5)], [Vector2i(4, 6), Vector2i(6, 6)], [Vector2i(4, 7), Vector2i(5, 7)]],  # 小石屋
}
const TOWN_PROPS := {
	"鐵砧": {"sheet": "dungeon", "cell": Vector2i(2, 6), "scale": 3},  # 鐵匠鋪門口
	"木頭": {"sheet": "town", "cell": Vector2i(10, 8), "scale": 3},  # 伐木場旁的木頭堆
	"石頭": {"sheet": "town", "cell": Vector2i(7, 3), "scale": 3},  # 採石場旁的石頭堆
	"斧頭": {"sheet": "town", "cell": Vector2i(7, 10), "scale": 3},
	"鎬": {"sheet": "town", "cell": Vector2i(7, 9), "scale": 3},
	"國王": {"sheet": "dungeon", "cell": Vector2i(4, 8), "scale": 4},  # 白髮長者 (頭上的王冠是程式畫的)
	"大樹": {"sheet": "town", "cell": Vector2i(4, 0), "scale": 4},  # 背景的樹: (4,0) 樹冠 + (4,1) 樹幹
	"大樹幹": {"sheet": "town", "cell": Vector2i(4, 1), "scale": 4},
	"草地": {"sheet": "town", "cell": Vector2i(0, 0), "scale": 3},
	"路": {"sheet": "town", "cell": Vector2i(4, 3), "scale": 3},
	"城垛": {"sheet": "town", "cell": Vector2i(4, 8), "scale": 3},  # 城牆頂
	"牆": {"sheet": "town", "cell": Vector2i(6, 10), "scale": 3},  # 城牆身
	"柵欄左": {"sheet": "town", "cell": Vector2i(8, 6), "scale": 3},  # 空地的圍欄
	"柵欄": {"sheet": "town", "cell": Vector2i(9, 6), "scale": 3},
	"柵欄右": {"sheet": "town", "cell": Vector2i(10, 6), "scale": 3},
	"告示牌": {"sheet": "town", "cell": Vector2i(11, 6), "scale": 3},
}

# 地上道具。磁石、沙漏在這三包裡找不到像的圖, 沒列就照舊畫色塊
const PICKUPS := {
	"烤肉": {"sheet": "dungeon", "cell": Vector2i(6, 5), "scale": 2},  # 棕色的一塊肉
	"震波": {"sheet": "town", "cell": Vector2i(9, 8), "scale": 2},  # 炸彈
}

# 地面: cells 是 [哪一格, 出現的比重]; 比重大的鋪得多
const GROUND := {"sheet": "town", "scale": 2, "cells": [[Vector2i(0, 0), 80], [Vector2i(1, 0), 14], [Vector2i(2, 0), 1]]}
const GROUND_TILES := 16  # 地面一大塊是幾格 × 幾格 (先拼成一張圖, 畫的時候一塊一塊鋪, 不用每幀畫上千個小格)

static var on := true  # 設定頁的「素材圖」開關; 關掉時 pick() 一律回傳空的, 畫面就全部是色塊
static var loaded := false
static var textures := {}  # sheet 名字 -> 圖 (最近點取樣)
static var whites := {}  # sheet 名字 -> 同一張圖的全白剪影 (被打到閃白、精英的金邊用)
static var ground_texture: Texture2D
static var nothing := {}


# 像素圖要用最近點取樣才不會糊。只包在這裡用到的圖上 (CanvasTexture), 不改專案預設值, 所以文字和其他畫面不受影響
static func crisp(tex: Texture2D) -> CanvasTexture:
	var out := CanvasTexture.new()
	out.diffuse_texture = tex
	out.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return out


static func setup() -> void:
	loaded = true
	for id in SHEETS:
		if not ResourceLoader.exists(SHEETS[id]):
			continue
		var tex: Texture2D = load(SHEETS[id])
		if tex == null:
			continue
		textures[id] = crisp(tex)
		var image := tex.get_image()  # 無頭模式 (測試) 拿不到圖, 就不做剪影和地面
		if image == null or image.is_empty():
			continue
		image.convert(Image.FORMAT_RGBA8)
		if id == GROUND.sheet:
			ground_texture = crisp(ImageTexture.create_from_image(make_ground(image)))
		for y in image.get_height():
			for x in image.get_width():
				image.set_pixel(x, y, Color(1, 1, 1, image.get_pixel(x, y).a))
		whites[id] = crisp(ImageTexture.create_from_image(image))


# 把地面的幾種格子照比重拼成一大塊 (每次開遊戲拼出來的都一樣)
static func make_ground(sheet: Image) -> Image:
	var total := 0
	for c in GROUND.cells:
		total += int(c[1])
	var out := Image.create(GROUND_TILES * CELL, GROUND_TILES * CELL, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for ty in GROUND_TILES:
		for tx in GROUND_TILES:
			var roll := rng.randi() % total
			var cell: Vector2i = GROUND.cells[0][0]
			for c in GROUND.cells:
				roll -= int(c[1])
				if roll < 0:
					cell = c[0]
					break
			out.blit_rect(sheet, Rect2i(cell * CELL, Vector2i(CELL, CELL)), Vector2i(tx, ty) * CELL)
	return out


# 查對照表: 有圖回傳那一筆, 沒有 (或開關關掉、圖檔不見) 回傳空字典
static func pick(table: Dictionary, name: String) -> Dictionary:
	if not on:
		return nothing
	if not loaded:
		setup()
	var img: Dictionary = table.get(name, nothing)
	if img.is_empty() or not textures.has(img.sheet):
		return nothing
	return img


# 畫一格圖, 中心在 at。flip: 左右翻面; white: 畫全白剪影 (再用 tint 染成想要的顏色); scale: 0 = 照對照表
static func put(g: CanvasItem, img: Dictionary, at: Vector2, flip := false, tint := Color.WHITE, white := false, scale := 0) -> void:
	if img.is_empty() or not textures.has(img.sheet):
		return
	var px: float = CELL * (scale if scale > 0 else int(img.scale))
	var cell: Vector2i = img.cell
	var corner: Vector2 = (at + img.get("offset", Vector2.ZERO)).round() - Vector2(px, px) / 2.0
	var color: Color = tint if white else tint * img.get("tint", Color.WHITE)
	var tex: Texture2D = whites.get(img.sheet, textures[img.sheet]) if white else textures[img.sheet]
	# 寬度給負的就是左右翻面
	g.draw_texture_rect_region(tex, Rect2(corner, Vector2(-px if flip != img.get("faces_left", false) else px, px)), Rect2(cell * CELL, Vector2(CELL, CELL)), color)


# 沿著圖的外形描一圈邊 (精英的金邊、滿級塔): 把剪影往八個方向各移 thick 畫一次, 再由呼叫的人把圖畫在上面
static func rim(g: CanvasItem, img: Dictionary, at: Vector2, flip: bool, color: Color, thick: float, scale := 0) -> void:
	if img.is_empty() or not whites.has(img.sheet):
		return
	for x in [-thick, 0.0, thick]:
		for y in [-thick, 0.0, thick]:
			if x != 0.0 or y != 0.0:
				put(g, img, at + Vector2(x, y), flip, color, true, scale)


# 整張圖 (巨獸這種不是一格一格的圖用); 開關關著或圖沒載到就回傳 null
static func sheet(id: String) -> Texture2D:
	if not on:
		return null
	if not loaded:
		setup()
	return textures.get(id)


# 這一筆畫出來的邊長 (畫面像素)
static func side(img: Dictionary, scale := 0) -> float:
	return CELL * (scale if scale > 0 else int(img.scale))


# 鋪地面: 只鋪 view 範圍內的大塊。沒有地面圖就回傳 false, 讓呼叫的人照舊畫色塊
static func ground(g: CanvasItem, view: Rect2) -> bool:
	if not on:
		return false
	if not loaded:
		setup()
	if ground_texture == null:
		return false
	var block: float = GROUND_TILES * CELL * int(GROUND.scale)
	var start := (view.position / block).floor() * block
	var y := start.y
	while y < view.end.y:
		var x := start.x
		while x < view.end.x:
			g.draw_texture_rect(ground_texture, Rect2(x, y, block, block), false)
			x += block
		y += block
	return true
