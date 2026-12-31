extends RefCounted
# 介面共用的顏色、小圖示、面板、條、按鈕樣式。戰鬥中的 HUD (view/hud.gd) 和選單 (view/menu.gd、view/cards.gd) 都用這一份, 看起來才一致

const D := preload("res://data.gd")
const Sprites := preload("res://view/sprites.gd")
const PixelBox := preload("res://view/pixelbox.gd")

const CHECK_ON := preload("res://assets/ui/ui_check_on.png")
const CHECK_OFF := preload("res://assets/ui/ui_check_off.png")
const KNOB := preload("res://assets/ui/ui_knob.png")
const WAGON := preload("res://assets/ui/icon_wagon.png")

const INK := Color("f4ecd8")  # 一般文字
const DIM := Color("a89f8c")  # 次要文字
const GOLD := Color("e0a84e")  # 標題、重點
const BRIGHT := Color("ffd45e")  # 選到的、共鳴、進化
const BRONZE := Color("8a6a3a")  # 面板的細邊框
const LINE := Color("4a3f36")  # 格子、按鈕平常的邊框
const BG := Color(0.08, 0.06, 0.11)
const WELL := Color("14101c")  # 條和格子的底
const GOOD := Color("7dff6a")
const BAD := Color("ff5a5a")
const HP := Color("7dff6a")
const BEAST := Color("ffb347")
const XP := Color("6ab8ff")
const FOOD := Color("5dffa0")
const DAY := Color("ffd27a")
const NIGHT := Color("b9a4ff")
const DUSK := Color("ff9a4a")

# 字級: 整個遊戲只用這四級。字型是像素字 Tide Pixel (assets/fonts/tide_pixel: 中文 Unifont、英數 Jersey 10), 一個字 16 格,
# 字級要是 8 的倍數: Retina 螢幕 (放大 2 倍) 上每一格剛好是整數個螢幕像素, 筆畫才不會粗細不一
const PIXEL := 16  # 字型一個字幾格
const SMALL := 16  # 次要的說明、圖示角落的等級
const TEXT := 24  # 內文、按鈕、要看的數字
const HEAD := 32  # 標題、倒數、戰鬥中的警告
const HUGE := 40  # 頭目出現、過關、巨獸倒下

# 武器的小圖 (從素材圖裡挑的格子)。沒列的、或設定裡把素材圖關掉時, 用 MARK 的色塊加字
const WEAPON_ICONS := {
	"飛刀": {"sheet": "dungeon", "cell": Vector2i(7, 8)},  # 匕首
	"旋斧": {"sheet": "dungeon", "cell": Vector2i(10, 9)},  # 雙面斧
	"落雷": {"sheet": "dungeon", "cell": Vector2i(10, 10)},  # 藍色法杖
	"火環": {"sheet": "creatures", "cell": Vector2i(5, 5)},  # 小火苗
	"長矛": {"sheet": "dungeon", "cell": Vector2i(11, 10)},  # 細長的槍
	"連鎖閃電": {"sheet": "dungeon", "cell": Vector2i(9, 10)},  # 紫色法杖
	"毒池": {"sheet": "dungeon", "cell": Vector2i(6, 9)},  # 綠藥水 (和毒霧塔同一張)
	"寒霜": {"sheet": "creatures", "cell": Vector2i(9, 5)},  # 小冰晶 (和冰霜塔同一張)
	"血鐮": {"sheet": "town", "cell": Vector2i(9, 10), "tint": Color(1.0, 0.5, 0.55)},  # 鐮刀染紅
	"隕石": {"sheet": "creatures", "cell": Vector2i(7, 5), "tint": Color(1.0, 0.7, 0.5)},  # 小石塊染橘
	"聖光": {"sheet": "creatures", "cell": Vector2i(9, 8), "tint": Color(1.0, 0.92, 0.5)},  # 光球染金
	"十字弩": {"sheet": "town", "cell": Vector2i(10, 9)},  # 弓
	"震地錘": {"sheet": "dungeon", "cell": Vector2i(9, 9)},  # 大錘
	"旋風": {"sheet": "creatures", "cell": Vector2i(8, 4)},  # 龍捲風
}
# 被動的小圖 (從素材圖裡挑的格子, 見 docs/素材來源.md)
const PASSIVE_ICONS := {
	"力量": {"sheet": "dungeon", "cell": Vector2i(11, 8)},  # 銅色的劍
	"腳程": {"sheet": "dungeon", "cell": Vector2i(2, 5), "tint": Color("7fd0a0")},  # 斜線 (跑得快的線) 染綠
	"磁力": {"sheet": "dungeon", "cell": Vector2i(0, 5), "tint": Color("d07ad0")},  # 四個角的框 (撿東西的範圍) 染紫
	"護甲": {"sheet": "dungeon", "cell": Vector2i(2, 6)},  # 鐵胸甲
	"急速": {"sheet": "dungeon", "cell": Vector2i(8, 10)},  # 藍色小藥瓶
	"回復": {"sheet": "dungeon", "cell": Vector2i(7, 9)},  # 紅藥水
	"體魄": {"sheet": "dungeon", "cell": Vector2i(7, 10)},  # 紅色小藥瓶
	"專注": {"sheet": "town", "cell": Vector2i(9, 9)},  # 鑰匙 (多一次重抽)
	"築塔": {"sheet": "town", "cell": Vector2i(8, 10)},  # 槌子
	"守護": {"sheet": "dungeon", "cell": Vector2i(6, 5)},  # 木盾
}
const V2_PASSIVE_FILES := {"力量": "passive_power", "腳程": "passive_speed", "磁力": "passive_magnet", "護甲": "passive_armor", "急速": "passive_haste", "回復": "passive_regen", "體魄": "passive_vigor", "專注": "passive_focus", "築塔": "passive_tower", "守護": "passive_guard"}
const META_ICON_FILES := {"堅韌": "meta_tough", "利爪": "meta_claw", "厚甲": "meta_plate", "存糧": "meta_store", "嗅覺": "meta_scent", "重抽": "meta_reroll"}
# 沒有圖時畫的色塊: [一個字, 顏色]
const MARK := {
	"飛刀": ["刀", Color("d9d2c3")], "旋斧": ["斧", Color("c9a06a")], "落雷": ["雷", Color("b98cff")], "火環": ["火", Color("ff8a3d")],
	"長矛": ["矛", Color("cfd6e0")], "連鎖閃電": ["電", Color("9f8cff")], "毒池": ["毒", Color("7fbf4a")], "寒霜": ["霜", Color("8fd8ff")],
	"迴旋鏢": ["鏢", Color("d9b06a")], "血鐮": ["鐮", Color("e05a6a")], "隕石": ["隕", Color("e08a4a")], "聖光": ["聖", Color("ffe9a0")], "十字弩": ["弩", Color("c9a06a")], "震地錘": ["錘", Color("b0a080")], "旋風": ["風", Color("bfe6d8")],
	"力量": ["力", Color("e8744e")], "腳程": ["腳", Color("7fd0a0")], "磁力": ["磁", Color("d07ad0")], "護甲": ["甲", Color("aab4c4")],
	"急速": ["速", Color("ffd45e")], "回復": ["回", Color("7dff6a")], "體魄": ["體", Color("ff8a8a")], "專注": ["專", Color("6ab8ff")], "築塔": ["築", Color("c9a06a")], "守護": ["守", Color("ffb347")],
	"烤肉": ["肉", Color("c98a5a")], "養分包": ["養", Color("5dffa0")], "獸骨": ["骨", Color("f4ecd8")],
	"箭塔": ["箭", Color("d9d2c3")], "砲塔": ["砲", Color("9a9fae")], "冰霜塔": ["冰", Color("8fd8ff")], "雷塔": ["雷", Color("b98cff")],
	"毒霧塔": ["毒", Color("7fbf4a")], "修補塔": ["補", Color("f2f2f2")],
	"獵人": ["獵", Color("4aa3ff")], "鬥士": ["鬥", Color("e0a84e")], "術士": ["術", Color("b07ae0")], "工兵": ["工", Color("c9a06a")], "巨獸": ["車", Color("ffb347")],
}

static var icons := {}  # 名字 -> 素材圖的哪一格 (第一次用到時從上面和 view/sprites.gd 的表整理出來)
static var look: Theme


static func font() -> Font:
	return ThemeDB.fallback_font


# 這個名字的小圖在素材圖的哪一格; 沒有 (或素材圖關掉) 回傳空字典
static func sprite_of(id: String) -> Dictionary:
	if icons.is_empty():
		for table: Dictionary in [WEAPON_ICONS, PASSIVE_ICONS]:
			for k in table:
				icons[k] = table[k]
		for table: Dictionary in [Sprites.TOWERS, Sprites.HEROES]:
			for k in table:
				var img: Dictionary = table[k].duplicate()
				img.erase("offset")  # 不要原本給戰場用的位移
				icons[k] = img
		for k in Sprites.TOWERS_EVO:  # 滿級的塔: 名字後面加 ★
			var img: Dictionary = Sprites.TOWERS_EVO[k].duplicate()
			img.erase("offset")
			icons[k + "★"] = img
		for k in Sprites.WEAPON_ICON_FILES:  # V2 的武器圖示 (蓋掉上面從素材包挑的格子); 進化過的: 名字後面加 ★
			var f: String = Sprites.WEAPON_ICON_FILES[k]
			icons[k] = {"sheet": "v2_icon_" + f, "frame": Vector2i(32, 32), "scale": 1}
			icons[k + "★"] = {"sheet": "v2_icon_" + f + "_evo", "frame": Vector2i(32, 32), "scale": 1}
		for table: Dictionary in [V2_PASSIVE_FILES, META_ICON_FILES]:  # 沙子軒 #246 的被動、局外強化圖示 (蓋掉上面從素材包挑的格子)
			for k in table:
				icons[k] = {"sheet": "v2_" + table[k], "frame": Vector2i(32, 32), "scale": 1}
		for k in Sprites.RESOURCE_ICONS:
			icons[k] = Sprites.RESOURCE_ICONS[k]
		icons["烤肉"] = Sprites.PICKUPS["烤肉"]
		icons["養分包"] = Sprites.NUTRIENT_PACK
	return Sprites.pick(icons, id)


# 一格小圖示, 左上角在 at, 邊長 px。gold: 進化過的武器, 圖外面多一圈金邊
static func icon(c: CanvasItem, id: String, at: Vector2, px: float, rim := LINE, gold := false) -> void:
	var r := Rect2(at, Vector2(px, px))
	c.draw_rect(r, WELL)
	if "＋" in id:
		crossed(c, id.split("＋"), r)
		frame(c, r, rim, PixelBox.P)
		return
	var img := sprite_of(id + "★") if gold else Sprites.nothing  # 進化過的武器、滿級的塔有自己的圖
	if img.is_empty():
		img = sprite_of(id)
	if not img.is_empty():
		var scale := maxi(1, int((px - 2.0) / Sprites.CELL))
		if gold:
			Sprites.rim(c, img, r.get_center(), false, BRIGHT, float(maxi(1, scale / 2)), scale)
		Sprites.put(c, img, r.get_center(), false, Color.WHITE, false, scale)
	elif id == "巨獸" and Sprites.on:
		glyph(c, WAGON, r.get_center())
	else:
		var m: Array = MARK.get(id, [id.left(1), INK])
		var color: Color = BRIGHT if gold else m[1]
		c.draw_rect(r.grow(-2.0), Color(color, 0.16))
		var size := maxi(int(px * 0.56), mini(SMALL, int(px) - 8))  # 小格子裡的字也不要小於 16
		c.draw_string(font(), at + Vector2(0, px * 0.5 + size * 0.36).round(), m[0], HORIZONTAL_ALIGNMENT_CENTER, px, size, color)
	frame(c, r, rim, PixelBox.P)  # 和面板、按鈕一樣粗的一格


# 合體的一格 (D-062 提議中, 「落雷＋飛刀」): 兩把進化後的圖交叉疊在一起, 前面那把左右翻面、描一圈深色
static func crossed(c: CanvasItem, two: PackedStringArray, r: Rect2) -> void:
	var scale := maxi(1, int((r.size.x - 2.0) / Sprites.CELL))
	for i in 2:
		var img := sprite_of(two[i] + "★")
		if img.is_empty():
			var m: Array = MARK[two[i]]
			c.draw_string(font(), r.position + (Vector2(2, 16) if i == 0 else r.size - Vector2(18, 4)), m[0], HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, m[1])
			continue
		if i == 1:
			for d: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				Sprites.put(c, img, r.get_center() + d * maxf(1.0, scale / 2.0), true, WELL, true, scale)
		Sprites.put(c, img, r.get_center(), i == 1, Color.WHITE, false, scale)


# 空心框: 用四條實心的邊畫, 細線才不會糊
static func frame(c: CanvasItem, r: Rect2, color: Color, w := 1.0) -> void:
	c.draw_rect(Rect2(r.position, Vector2(r.size.x, w)), color)
	c.draw_rect(Rect2(r.position + Vector2(0, r.size.y - w), Vector2(r.size.x, w)), color)
	c.draw_rect(Rect2(r.position + Vector2(0, w), Vector2(w, r.size.y - w * 2.0)), color)
	c.draw_rect(Rect2(r.position + Vector2(r.size.x - w, w), Vector2(w, r.size.y - w * 2.0)), color)


# 深色面板: 像素風的框 (黑邊、方角、一圈邊框色、上亮下暗), 畫法和選單的按鈕同一個 (view/pixelbox.gd)
static func panel(c: CanvasItem, r: Rect2, border := BRONZE, alpha := 0.86) -> void:
	PixelBox.paint(c.get_canvas_item(), r, Color(BG, alpha), border)


# 戰鬥中用的薄框: 半透明的底、黑邊、一圈細線 (厚木框留給選單, 不要蓋住戰場)。edge 有意義的顏色 (每位玩家、警告) 才亮
static func slim(c: CanvasItem, r: Rect2, edge := LINE, alpha := 0.62) -> void:
	var box := Rect2(r.position.round(), r.size.round())
	var to := c.get_canvas_item()
	c.draw_rect(box.grow(-PixelBox.P), Color(BG, alpha))
	PixelBox.notched(to, box, Color(PixelBox.OUT, 0.85), PixelBox.P)
	PixelBox.notched(to, box.grow(-PixelBox.P), edge, PixelBox.P)


# 一條量表: 黑框、深色底、填色; 填色上緣亮一格、下緣暗一格 (看起來有厚度)。一格 = PixelBox.P, 寬度也對齊到整格
static func bar(c: CanvasItem, r: Rect2, ratio: float, color: Color) -> void:
	var p := PixelBox.P
	var box := Rect2(r.position.round(), r.size.round())
	c.draw_rect(box, PixelBox.OUT)
	var well := box.grow(-p)
	c.draw_rect(well, WELL)
	var w := floorf(well.size.x * clampf(ratio, 0.0, 1.0) / p) * p
	if w > 0.0:
		c.draw_rect(Rect2(well.position, Vector2(w, well.size.y)), color)
		if well.size.y >= p * 3.0:
			c.draw_rect(Rect2(well.position, Vector2(w, p)), color.lightened(0.35))
			c.draw_rect(Rect2(well.position + Vector2(0, well.size.y - p), Vector2(w, p)), color.darkened(0.3))


# 用字排出來的小圖 (放大 2 倍, 和別的像素一樣大)。rows: 一行一排, 每個字查 inks 是什麼顏色, 查不到就是空的
static func stamp(rows: Array, inks: Dictionary) -> ImageTexture:
	var img := Image.create(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			img.set_pixel(x, y, inks.get(rows[y][x], Color.TRANSPARENT))
	img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)


const SKULL := [  # 頭目: 長角的骷髏
	"h.........h",
	"hh.......hh",
	"ohh.ooo.hho",
	".ohobbbohho",
	"..obbbbbo..",
	"..obrbrbo..",
	"..obrbrbo..",
	"...obbbo...",
	"...obobo...",
	"....ooo....",
]
static var marks := {}


static func skull(hot := false) -> Texture2D:  # hot: 今晚就來
	var key := "hot" if hot else "skull"
	if not marks.has(key):
		marks[key] = stamp(SKULL, {"o": PixelBox.OUT, "h": Color("c98a4a"), "b": Color("ffd9c4") if hot else Color("d8cfc0"), "r": Color("ff3b30") if hot else Color("5a2028")})
	return marks[key]


# 介面小圖 (assets/ui, 16×16 放大 2 倍 = 32), 中心放在 at
static func glyph(c: CanvasItem, art: Texture2D, at: Vector2, color := Color.WHITE) -> void:
	c.draw_texture(art, (at - art.get_size() / 2.0).round(), color)


# 這行字畫出來多寬: 先翻成現在的語言再量 (照中文量的話, 英文會超出框)
static func wide(s: String, size: int) -> float:
	return font().get_string_size(TranslationServer.translate(s), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


static func label(c: CanvasItem, at: Vector2, s: String, size: int, color := INK, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0) -> void:
	c.draw_string(font(), at, TranslationServer.translate(s), align, width, size, color)


# 量表上面直接寫數字 (血量): 靠左、有描邊, 壓在什麼顏色的條上都看得清楚
static func bar_number(c: CanvasItem, r: Rect2, s: String, size: int, color := INK) -> void:
	outlined(c, Vector2(r.position.x + 7.0, r.get_center().y + size * 0.36).round(), s, size, color)


# 有深色描邊的字: 直接畫在戰場上面也看得清楚。
# 像素字的描邊: 把字往八個方向各挪「字型的一格」先畫一次深色, 邊才是方的 (引擎內建的描邊是圓的, 和像素圖不搭)
static func outlined(c: CanvasItem, at: Vector2, s: String, size: int, color: Color, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0, edge := Color(0.07, 0.05, 0.1)) -> void:
	var step := maxf(1.0, roundf(size / float(PIXEL)))
	var base := at.round()
	var dark := Color(edge, edge.a * color.a)
	s = TranslationServer.translate(s)  # 英文版 (view/lang.gd)
	for d in [Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1), Vector2(-1, 0), Vector2(1, 0), Vector2(-1, 1), Vector2(0, 1), Vector2(1, 1)]:
		c.draw_string(font(), base + d * step, s, align, width, size, dark)
	c.draw_string(font(), base, s, align, width, size, color)


# ---- 選單的按鈕樣式 ----

# 選單用的像素框 (view/pixelbox.gd)。button: 下面多一條影子; sunk: 按下去的樣子
static func flat(bg: Color, border: Color, pad := 10.0, button := false, sunk := false) -> StyleBox:
	var s := PixelBox.new()
	s.bg_color = bg
	s.border_color = border
	s.shadow = button
	s.sunk = sunk
	s.set_content_margin_all(pad)
	s.content_margin_top = pad * 0.6
	s.content_margin_bottom = pad * 0.6
	return s


# 選單整體的樣式: 直角、細邊框; 滑鼠移上去邊框變金色, 鍵盤和手把選到的多一圈亮金框
static func theme() -> Theme:
	if look != null:
		return look
	look = Theme.new()
	var ring := PixelBox.new()
	ring.ring = true
	ring.border_color = BRIGHT
	ring.outset = Vector4(4, 4, 4, 8)  # 下面多一點, 框在按鈕的影子外面
	for kind in ["Button", "CheckButton"]:
		look.set_stylebox("normal", kind, flat(Color("1d1826"), LINE, 10.0, true))
		look.set_stylebox("hover", kind, flat(Color("2c2333"), GOLD, 10.0, true))
		look.set_stylebox("pressed", kind, flat(Color("47341f"), BRIGHT, 10.0, true, true))
		look.set_stylebox("hover_pressed", kind, flat(Color("543d22"), BRIGHT, 10.0, true, true))
		look.set_stylebox("disabled", kind, flat(Color("15121b"), Color("2c2731"), 10.0, true))
		look.set_stylebox("focus", kind, ring)
		look.set_color("font_color", kind, INK)
		look.set_color("font_hover_color", kind, BRIGHT)
		look.set_color("font_focus_color", kind, BRIGHT)
		look.set_color("font_pressed_color", kind, BRIGHT)
		look.set_color("font_hover_pressed_color", kind, BRIGHT)
		look.set_color("font_disabled_color", kind, Color("6b6470"))
	for state: Array in [["normal", LINE], ["pressed", LINE], ["hover", GOLD], ["hover_pressed", GOLD]]:  # 開關: 平的一條, 開或關看右邊的勾就好, 不用整條框起來
		look.set_stylebox(state[0], "CheckButton", flat(Color("1b1624"), state[1], 10.0))
	look.set_color("font_pressed_color", "CheckButton", INK)
	for on in ["checked", "checked_disabled"]:
		look.set_icon(on, "CheckButton", CHECK_ON)
		look.set_icon("un" + on, "CheckButton", CHECK_OFF)
	look.set_stylebox("slider", "HSlider", flat(WELL, BRONZE, 10.0))  # 高 12: 上下內距加起來
	for area in ["grabber_area", "grabber_area_highlight"]:
		look.set_stylebox(area, "HSlider", flat(GOLD if area == "grabber_area" else BRIGHT, BRONZE, 10.0))
	for grab in ["grabber", "grabber_highlight", "grabber_disabled"]:
		look.set_icon(grab, "HSlider", KNOB)
	look.set_stylebox("focus", "HSlider", ring)
	look.set_color("font_color", "Label", INK)
	var tip := flat(Color("14101c"), BRONZE, 8.0)
	look.set_stylebox("panel", "TooltipPanel", tip)
	look.set_color("font_color", "TooltipLabel", INK)
	return look


# 主要的按鈕 (出城、再來一局、繼續): 底色偏暖, 一眼看得出是下一步
static func primary(b: Button) -> void:
	b.add_theme_stylebox_override("normal", flat(Color("3d2c1c"), GOLD, 10.0, true))
	b.add_theme_stylebox_override("hover", flat(Color("54391f"), BRIGHT, 10.0, true))
	b.add_theme_stylebox_override("pressed", flat(Color("6a4722"), BRIGHT, 10.0, true, true))
	b.add_theme_color_override("font_color", BRIGHT)
