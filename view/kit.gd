extends RefCounted
# 選單共用的零件: 卡片、等級刻度、進度條、獸骨牌、分段標題、選項卡、像素小圖案。
# 每一頁都用同一組, 大小、間距、顏色才會一致。只管樣子; 按下去做什麼在 view/menu.gd

const UI := preload("res://view/ui.gd")
const Sprites := preload("res://view/sprites.gd")

const GAP := 10  # 卡片和卡片之間
const CARD := Color("1b1624")
const CARD_DIM := Color("14101b")
const EDGE := Color("3a3140")
const RED := Color("e0685e")

# 像素小圖案: 一個字一格 (一格 2 個畫面單位)
const ART := {
	"鎖": [".#####.", "##...##", "#.....#", "#######", "###.###", "###.###", "#######"],
	"勾": ["......#", ".....##", "#...##.", "##.##..", ".###...", "..#...."],
	"獎牌": ["....#....", "....#....", "...###...", "#########", ".#######.", "..#####..", "..#####..", ".###.###.", ".#.....#."],
	"骷髏": [".#####.", "#######", "#..#..#", "#..#..#", "###.###", ".#####.", ".#.#.#."],
	"人": ["..###..", "..###..", "..###..", ".#####.", "#######", "#######"],
}
const MAPS := {
	"王國平原": preload("res://assets/ui/map_plains.png"), "黑潮沼澤": preload("res://assets/ui/map_swamp.png"), "灰燼荒原": preload("res://assets/ui/map_ash.png"),
}


static func text(s: String, size := UI.SMALL, color := UI.INK, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = s
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


# 會換行的說明; 寬度跟著卡片
static func para(s: String, width: float, color := UI.INK, size := UI.SMALL) -> Label:
	var l := text(s, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = width
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


static func hbox(gap := GAP) -> HBoxContainer:
	var b := HBoxContainer.new()
	b.add_theme_constant_override("separation", gap)
	return b


static func vbox(gap := 4) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.add_theme_constant_override("separation", gap)
	return b


static func grid(columns: int, gap := GAP) -> GridContainer:
	var b := GridContainer.new()
	b.columns = columns
	b.add_theme_constant_override("h_separation", gap)
	b.add_theme_constant_override("v_separation", gap)
	return b


static func spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func box(bg: Color, edge: Color, pad := 10.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = edge
	s.set_border_width_all(2)
	s.set_content_margin_all(pad)
	s.anti_aliasing = false
	return s


# 一張卡片。回傳 [卡片, 裡面放東西的橫排]
static func card(width: float, edge := EDGE, bg := CARD) -> Array:
	var c := PanelContainer.new()
	c.custom_minimum_size.x = width
	c.size_flags_vertical = Control.SIZE_FILL
	c.add_theme_stylebox_override("panel", box(bg, edge))
	var row := hbox(12)
	c.add_child(row)
	return [c, row]


# 分段標題: 金色小字, 後面一條線拉到底
static func section(title: String) -> HBoxContainer:
	var row := hbox(12)
	row.add_child(text(title, UI.SMALL, UI.GOLD))
	var line := ColorRect.new()
	line.color = EDGE
	line.custom_minimum_size.y = 2
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(line)
	return row


# 自己畫的一小塊
static func paint(size: Vector2, draw: Callable) -> Control:
	var c := Control.new()
	c.custom_minimum_size = size
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void: draw.call(c))
	return c


# 等級刻度: 一級一格, 有的填滿
static func pips(have: int, most: int, color := UI.GOLD) -> Control:
	return paint(Vector2(most * 18 - 4, 10), func(c: Control) -> void: draw_pips(c, Vector2.ZERO, have, most, UI.BRIGHT if have >= most else color))


static func draw_pips(c: CanvasItem, at: Vector2, have: int, most: int, color: Color, w := 14.0) -> void:
	for i in most:
		var r := Rect2(at + Vector2(i * (w + 4.0), 0), Vector2(w, 10))
		c.draw_rect(r, UI.WELL)
		if i < have:
			c.draw_rect(r.grow(-2.0), color)
			c.draw_rect(Rect2(r.position + Vector2(2, 2), Vector2(w - 4.0, 2)), color.lightened(0.35))
		UI.frame(c, r, color.darkened(0.45) if i < have else EDGE, 2.0)


static func bar(width: float, ratio: float, color := UI.GOLD, height := 12.0) -> Control:
	return paint(Vector2(width, height), func(c: Control) -> void: UI.bar(c, Rect2(Vector2.ZERO, c.size), ratio, color))


# 像素小圖案, 中心在 at
static func glyph(c: CanvasItem, id: String, at: Vector2, color: Color, px := 2.0) -> void:
	var rows: Array = ART[id]
	var corner := (at - Vector2(rows[0].length(), rows.size()) * px / 2.0).round()
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] == "#":
				c.draw_rect(Rect2(corner + Vector2(x, y) * px, Vector2(px, px)), color)


static func badge(id: String, px: float, color: Color, grain := 2.0) -> Control:
	return paint(Vector2(px, px), func(c: Control) -> void:
		c.draw_rect(Rect2(Vector2.ZERO, c.size), UI.WELL)
		glyph(c, id, c.size / 2.0, color, grain)
		UI.frame(c, Rect2(Vector2.ZERO, c.size), color.darkened(0.4), 2.0))


# 人物站在一格裡; known = false 只看得到剪影
static func portrait(img: Dictionary, px: Vector2, known := true) -> Control:
	return paint(px, func(c: Control) -> void:
		c.draw_rect(Rect2(Vector2.ZERO, c.size), UI.WELL)
		c.draw_rect(Rect2(2, c.size.y - 16, c.size.x - 4, 14), Color(0.17, 0.13, 0.2))
		if img.is_empty():
			glyph(c, "人", c.size / 2.0, UI.DIM, 4.0)
		else:
			Sprites.put(c, img, c.size / 2.0 - Vector2(0, 4), false, Color.WHITE if known else Color(0.3, 0.26, 0.38), not known, 4)
		UI.frame(c, Rect2(Vector2.ZERO, c.size), EDGE, 2.0))


# 獸骨、木頭、石頭的小圖 (放大 k 倍, 裁掉透明邊): 介面上寫數量時用圖, 不寫字
const SIGNS := {"獸骨": preload("res://assets/v2/icon_bone.png"), "木頭": preload("res://assets/v2/icon_wood.png"), "石頭": preload("res://assets/v2/icon_stone.png")}
static var signs := {}


static func mark(id: String, k := 2) -> Texture2D:
	var name := "%s%d" % [id, k]
	if not signs.has(name):
		var img: Image = SIGNS[id].get_image()
		if img.is_compressed():
			img.decompress()
		img = img.get_region(img.get_used_rect())
		img.resize(img.get_width() * k, img.get_height() * k, Image.INTERPOLATE_NEAREST)
		signs[name] = ImageTexture.create_from_image(img)
	return signs[name]


static func mark_rect(id: String, k := 2) -> TextureRect:
	var pic := TextureRect.new()
	pic.texture = mark(id, k)
	pic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	pic.mouse_filter = Control.MOUSE_FILTER_PASS
	pic.tooltip_text = id  # 滑鼠移上去才寫是什麼
	return pic


# 圖示加數字。回傳的橫排: [圖, 數字]
static func amount(id: String, n: int, size := UI.TEXT, color := UI.INK, k := 2, plus := "") -> HBoxContainer:
	var row := hbox(6)
	row.add_child(mark_rect(id, k))
	row.add_child(text(plus + str(n), size, color))
	return row


# 直接畫在卡片上的圖示加數字, 以 at 為中心 (side: 0 是 at 在最左邊, 1 是最右邊)。回傳多寬
static func draw_amount(c: Control, id: String, n: int, at: Vector2, color: Color, side := 0.5) -> float:
	var pic := mark(id)
	var font := c.get_theme_default_font()
	var wide := font.get_string_size(str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.TEXT).x
	var whole := pic.get_width() + 6.0 + wide
	var left := roundf(at.x - whole * side)
	c.draw_texture(pic, Vector2(left, roundf(at.y - pic.get_height() / 2.0)))
	UI.label(c, Vector2(left + pic.get_width() + 6.0, at.y + UI.TEXT * 0.36), str(n), UI.TEXT, color)
	return whole


# 手上有多少獸骨: 放在頁面右上角的一塊牌子
static func purse(bones: int) -> Control:
	var c := PanelContainer.new()
	c.add_theme_stylebox_override("panel", box(UI.WELL, UI.BRONZE, 6.0))
	c.add_child(amount("獸骨", bones, UI.TEXT, UI.BRIGHT))
	return c


# 標題底下的細線, 中間一顆菱形
static func rule() -> ColorRect:
	var line := ColorRect.new()
	line.color = UI.BRONZE
	line.custom_minimum_size = Vector2(0, 2)
	line.draw.connect(func() -> void:
		var mid := (line.size / 2.0).round()
		for i in 5:
			var w := 2.0 * (3 - absi(i - 2)) * 2.0 - 2.0
			line.draw_rect(Rect2(mid + Vector2(-w / 2.0, (i - 2) * 2.0 - 1.0), Vector2(w, 2)), UI.GOLD))
	return line


# 直的卡片 (貨架、派工): 上面放圖, 內容置中往下排。回傳 [卡片, 裡面的直排]
static func stand(width: float, edge := EDGE, bg := CARD) -> Array:
	var c := PanelContainer.new()
	c.custom_minimum_size.x = width
	c.size_flags_vertical = Control.SIZE_FILL
	c.add_theme_stylebox_override("panel", box(bg, edge, 12.0))
	var col := vbox(6)
	c.add_child(col)
	return [c, col]


# 撐開直排剩下的高度: 同一排卡片的按鈕才會對齊在最下面
static func push() -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func centered(node: Control) -> Control:
	node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return node


# 頁面最上面一排: 左邊一句說明, 右邊獸骨
static func top(note: String, bones: int) -> HBoxContainer:
	var row := hbox(20)
	var l := text(note, UI.SMALL, UI.DIM)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(l)
	row.add_child(purse(bones))
	return row


# 一格數字: 大字在上、小字說明在下
static func stat(value: String, caption: String, width: float, color := UI.INK, mark := "") -> PanelContainer:
	var c := PanelContainer.new()
	c.custom_minimum_size.x = width
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.add_theme_stylebox_override("panel", box(CARD, UI.GOLD if mark != "" else EDGE, 8.0))
	var col := vbox(0)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	c.add_child(col)
	col.add_child(text(value, UI.HEAD, color, HORIZONTAL_ALIGNMENT_CENTER))
	if SIGNS.has(caption):
		col.add_child(mark_rect(caption))
	else:
		col.add_child(text(caption, UI.SMALL, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER))
	if mark != "":
		col.add_child(text(mark, UI.SMALL, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	return c


# 選項卡: 上面一塊圖, 名字在下面。draw(卡片, 圖的範圍, 能不能選) 畫上面那塊
static func tile(b: Button, size: Vector2, draw: Callable) -> void:
	b.custom_minimum_size = size
	b.clip_text = true
	for state: Array in [["normal", "1d1826", UI.LINE], ["hover", "2c2333", UI.GOLD], ["pressed", "47341f", UI.BRIGHT], ["hover_pressed", "543d22", UI.BRIGHT], ["disabled", "15121b", Color("2c2731")]]:  # 顏色和 view/ui.gd theme() 的按鈕一樣
		var s := UI.flat(Color(state[1]), state[2], 10.0, true, "pressed" in state[0])
		s.content_margin_top = size.y - 36.0  # 字推到最下面一排
		b.add_theme_stylebox_override(state[0], s)
	b.draw.connect(func() -> void:
		draw.call(b, Rect2(8, 12, b.size.x - 16, size.y - 48.0)))


static func locked(c: CanvasItem, r: Rect2) -> void:
	glyph(c, "鎖", r.get_center(), Color("a99fb3"), 3.0)


# 退出、放棄: 字偏紅, 平常不搶眼
static func danger(b: Button) -> void:
	b.add_theme_color_override("font_color", RED)
	b.add_theme_color_override("font_hover_color", Color("ff9a8c"))
	b.add_theme_color_override("font_focus_color", Color("ff9a8c"))
