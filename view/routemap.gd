extends RefCounted
# 遠征路線的羊皮紙地圖 (選單 show_route 用)。路線圖的連法在 logic/route.gd, 這裡只決定每一站畫在哪、路怎麼彎、旁邊畫什麼。
# 座標是「圖上的格子」, 一格畫在畫面上是 2 個單位。圖由左到右走; 每一站接的兩站, 編號小的畫在上面、大的在下面。
# 羊皮紙、小圖: assets/route/make_route.py

const D := preload("res://data.gd")
const UI := preload("res://view/ui.gd")
const TALL := 212
const EDGE := 14  # 框線裡面從哪裡開始
const PAPER := {330: preload("res://assets/route/paper_s.png"), 430: preload("res://assets/route/paper_l.png")}  # 坐在營火旁、鏡頭佔左邊時用窄的
const WASH := {"王國平原": preload("res://assets/route/wash_plains.png"), "黑潮沼澤": preload("res://assets/route/wash_swamp.png"), "灰燼荒原": preload("res://assets/route/wash_ash.png")}
const MIST := preload("res://assets/route/mist.png")
const SHEET := preload("res://assets/route/stamps.png")
const STAMPS := {"castle": Rect2i(164, 0, 57, 33), "森林": Rect2i(40, 45, 35, 24), "山谷": Rect2i(76, 45, 35, 24), "獵場": Rect2i(222, 0, 28, 25), "遺跡": Rect2i(0, 45, 39, 25), "採集地": Rect2i(143, 45, 30, 21), "角獸王": Rect2i(95, 0, 32, 38), "深淵母巢": Rect2i(128, 0, 35, 37), "酸霧女王": Rect2i(35, 0, 29, 40), "空王": Rect2i(0, 0, 34, 44), "oak": Rect2i(170, 71, 19, 17), "round": Rect2i(39, 93, 14, 16), "tall": Rect2i(54, 93, 9, 16), "pine": Rect2i(92, 71, 12, 19), "dead": Rect2i(190, 71, 15, 17), "bad": Rect2i(64, 93, 15, 16), "rock": Rect2i(206, 93, 12, 11), "grove": Rect2i(105, 71, 31, 19), "pines": Rect2i(31, 71, 29, 20), "swampwood": Rect2i(137, 71, 32, 19), "burnt": Rect2i(112, 45, 30, 22), "mount1": Rect2i(206, 71, 24, 17), "mount2": Rect2i(61, 71, 30, 20), "mount3": Rect2i(99, 93, 20, 13), "range": Rect2i(174, 45, 56, 21), "volcano": Rect2i(0, 71, 30, 21), "ashhill": Rect2i(120, 93, 22, 13), "lake": Rect2i(0, 93, 38, 17), "bog": Rect2i(143, 93, 30, 13), "lava": Rect2i(219, 93, 20, 8), "house": Rect2i(174, 93, 15, 13), "hut": Rect2i(190, 93, 15, 13), "compass": Rect2i(65, 0, 29, 39), "wagon": Rect2i(80, 93, 18, 15)}
const SCENERY := {  # 每種地貌路邊畫什麼: [先放的大東西, 再塞進空位的小東西] (重複的比較常出現)
	"王國平原": [["grove", "grove", "pines", "range", "mount2", "lake", "lake"], ["oak", "round", "tall", "mount1", "mount3", "house"]],
	"黑潮沼澤": [["swampwood", "swampwood", "bog", "bog", "pines"], ["bad", "dead", "pine", "pine", "hut"]],
	"灰燼荒原": [["volcano", "burnt", "burnt", "range"], ["ashhill", "ashhill", "dead", "bad", "lava", "rock"]],
}
const INK := Color("3a261a")
const RED := Color("a32a1c")
const STEP := [0.0, 84.0, 58.0, 45.0]  # 同一層的站上下離多遠: 站越多越擠
const TRIES := 60
const LOOSE := [8.0, 15.0, 13.0, 4.0, 14.0]  # 每一層上下能亂多少

static var images := {}  # 貼圖 -> Image (放圖用, 只轉一次)


static func image(tex: Texture2D) -> Image:
	if not images.has(tex):
		var img := tex.get_image()
		img.convert(Image.FORMAT_RGBA8)
		images[tex] = img
	return images[tex]


static func stamp_of(n: Dictionary, boss: String) -> String:
	return boss if n.kind == D.ROUTE_BOSS else n.kind


# 每一站的腳底、佔的框 (小圖加底下的名牌), 每條路的點。照這張路線圖自己的亂數排, 同一局每次打開都一樣。
# wide: 羊皮紙多寬; plates: 每一站的名牌多寬。亂到打架就重排, 越後面越規矩, 最後一次完全不亂
static func plan(route: Array, boss: String, wide: int, plates: Array) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(route)
	var out := {}
	for attempt in TRIES + 1:
		out = lay(route, boss, wide, plates, rng, 1.0 - float(attempt) / TRIES)
		if clean(out):
			break
	return out


static func lay(route: Array, boss: String, wide: int, plates: Array, rng: RandomNumberGenerator, loose: float) -> Dictionary:
	var out := {"at": [], "box": [], "pic": [], "castle": Rect2(), "paths": {}, "loose": loose}  # pic: 小圖加圈起來的筆跡, 路畫到這裡為止
	var first := 44.0
	var gap := (wide - 40.0 - 112.0) / (D.ROUTE_LAYERS - 1)
	for i in route.size():
		var n: Dictionary = route[i]
		var x: float = first if n.layer == 0 else 112.0 + (n.layer - 1) * gap
		if n.layer == D.ROUTE_LAYERS - 1:  # 最後一排排成弧形, 最上、最下的路才不會擦到隔壁那一站
			x += (absf(n.slot - n.layer / 2.0) - 0.5) * 12.0
		var y: float = TALL / 2.0 + 10.0
		if n.kind == D.ROUTE_BOSS:
			y += 6.0
		elif n.layer > 0:
			y += (n.slot - n.layer / 2.0) * float(STEP[n.layer])
		else:
			y += 14.0
		var sway: float = 0.0 if n.layer in [0, D.ROUTE_LAYERS] else minf(gap * 0.2, 18.0)
		var pic: Vector2 = STAMPS[stamp_of(n, boss)].size
		var half := maxf(pic.x, plates[i]) / 2.0
		var at := Vector2(x + rng.randf_range(-sway, sway) * loose, y + rng.randf_range(-1.0, 1.0) * float(LOOSE[mini(n.layer, 4)]) * loose).round()
		at.x = minf(at.x, floorf(wide - 14.0 - half))  # 英文的名牌比較長, 不要壓到右邊的花邊
		out.at.append(at)
		out.pic.append(Rect2(at - Vector2(pic.x / 2.0, pic.y), pic).grow(4.0))
		out.box.append(Rect2(at.x - half, at.y - pic.y, half * 2.0, pic.y + 13.0))
	var keep: Vector2 = STAMPS.castle.size
	out.castle = Rect2(Vector2(17.0, 22.0), keep)
	for i in route.size():
		for t: int in route[i].next:
			out.paths[Vector2i(i, t)] = road(heart(out, i, route, boss), heart(out, t, route, boss), [out.pic[i], plate(out, i, plates[i]), out.pic[t], plate(out, t, plates[t])], rng.randf_range(-10.0, 10.0) * loose, rng.randf_range(-6.0, 6.0) * loose)
	out.paths[Vector2i(-1, 0)] = road(out.castle.get_center(), heart(out, 0, route, boss), [out.castle.grow(2.0), out.pic[0], plate(out, 0, plates[0])], 5.0 * loose, 2.0 * loose)
	return out


static func heart(p: Dictionary, i: int, route: Array, boss: String) -> Vector2:
	return p.at[i] - Vector2(0, STAMPS[stamp_of(route[i], boss)].size.y / 2.0)


static func plate(p: Dictionary, i: int, wide: float) -> Rect2:  # 名牌的位置
	return Rect2(p.at[i].x - wide / 2.0, p.at[i].y + 1.0, wide, 12.0).grow(1.0)


# 一條彎彎的路, 每 2 格一個點; 兩頭的圖和名牌裡面不畫
static func road(a: Vector2, b: Vector2, skip: Array, bow: float, wave: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var side := (b - a).normalized().orthogonal()
	var n := int(a.distance_to(b) / 2.0)
	for k in n + 1:
		var t := float(k) / n
		var p := a.lerp(b, t) + side * (bow * sin(t * PI) + wave * sin(t * TAU))
		if not skip.any(func(r: Rect2) -> bool: return r.has_point(p)):
			pts.append(p)
	return pts


# 站和站不重疊; 接的兩站一站比現在高、一站比現在低; 路不碰到別站的圖和名牌; 路和路不交叉也不黏在一起
static func clean(p: Dictionary) -> bool:
	var boxes: Array = p.box + [p.castle]
	for i in boxes.size():
		for j in i:
			if boxes[i].grow(1.0).intersects(boxes[j]):
				return false
	var keys: Array = p.paths.keys()
	for a in keys.size():
		var one: PackedVector2Array = p.paths[keys[a]]
		if one.size() < 5:
			return false
		for i in boxes.size():
			if i != keys[a].x and i != keys[a].y and not (keys[a].x == -1 and i == boxes.size() - 1):
				for q in one:
					if boxes[i].grow(2.0).has_point(q):
						return false
		for b in a:
			if keys[a].x == keys[b].x:
				var here: float = p.at[keys[a].x].y
				if (p.at[keys[a].y].y - here) * (p.at[keys[b].y].y - here) >= 0.0:
					return false
			var two: PackedVector2Array = p.paths[keys[b]]
			var near := 4.0 if keys[a].x == keys[b].x or keys[a].y == keys[b].y else 7.0
			for q in one:
				for r in two:
					if absf(q.x - r.x) < near and absf(q.y - r.y) < near:
						return false
	return true


# 不會動的部分烤成一張圖: 紙、地貌的顏色、河、路邊的東西、每一站的小圖、還沒走到的地方的霧
# ahead: 從現在走得到的站; trail: 走過的站
static func bake(route: Array, boss: String, p: Dictionary, wide: int, now: int, ahead: Dictionary, trail: Array) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(route) + 1
	var land := Image.create(wide, TALL, false, Image.FORMAT_RGBA8)
	for i in route.size():
		var wash := turned(image(WASH.get(route[i].map, WASH[D.MAP])), rng.randi() % 2 == 1)
		land.blend_rect(wash, Rect2i(Vector2i.ZERO, wash.get_size()), Vector2i(p.box[i].get_center()) - wash.get_size() / 2 + Vector2i(rng.randi_range(-8, 8), rng.randi_range(-6, 6)))
	var busy: Array[Rect2] = []  # 不能再放東西的地方
	for box: Rect2 in p.box + [p.castle]:
		busy.append(box.grow(2.0))
	busy.append(Rect2(12, TALL - 62, 38, 50))  # 羅盤
	for pts: PackedVector2Array in p.paths.values():
		for k in range(0, pts.size(), 2):
			busy.append(Rect2(pts[k] - Vector2(4, 4), Vector2(8, 8)))
	river(land, p, wide, rng, busy)
	var props := []
	var inside := Rect2(EDGE, EDGE, wide - EDGE * 2, TALL - EDGE * 2)
	for k in 420:
		var foot := Vector2(rng.randi_range(EDGE, wide - EDGE), rng.randi_range(EDGE, TALL - EDGE))
		var close := 0
		for i in route.size():
			if foot.distance_squared_to(p.at[i]) < foot.distance_squared_to(p.at[close]):
				close = i
		var pool: Array = SCENERY.get(route[close].map, SCENERY[D.MAP])[0 if k < 260 else 1]
		var id: String = pool[rng.randi() % pool.size()]
		var size: Vector2 = STAMPS[id].size
		var spot := Rect2(foot - Vector2(floorf(size.x / 2.0), size.y), size)
		if inside.encloses(spot) and not busy.any(func(b: Rect2) -> bool: return b.intersects(spot)):
			busy.append(spot.grow(2.0))
			props.append([id, spot, 1.0])
	props.append(["castle", p.castle, 1.0])
	for i in route.size():
		var id := stamp_of(route[i], boss)
		var size: Vector2 = STAMPS[id].size
		props.append([id, Rect2(p.at[i] - Vector2(floorf(size.x / 2.0), size.y), size), 1.0 if ahead.has(i) or trail.has(i) else 0.45])
	props.sort_custom(func(a: Array, b: Array) -> bool: return a[1].end.y < b[1].end.y)
	var sheet := image(SHEET)
	for prop: Array in props:
		var pic := sheet.get_region(STAMPS[prop[0]])
		if prop[2] < 1.0:  # 走不到的: 墨色很淡
			fade(pic, prop[2])
		land.blend_rect(pic, Rect2i(Vector2i.ZERO, pic.get_size()), Vector2i(prop[1].position))
	var fog := image(MIST)
	for i in route.size():
		if route[i].layer > route[now].layer + 1:
			for k in 2:
				var puff := turned(fog, k == 1)
				land.blend_rect(puff, Rect2i(Vector2i.ZERO, puff.get_size()), Vector2i(p.box[i].get_center()) - puff.get_size() / 2 + Vector2i(rng.randi_range(-22, 22), rng.randi_range(-14, 14)))
	var out := image(PAPER[wide]).duplicate() as Image
	var frame := Rect2i(EDGE - 2, EDGE - 2, wide - EDGE * 2 + 4, TALL - EDGE * 2 + 4)
	out.blend_rect(land, frame, frame.position)
	out.blend_rect(sheet, STAMPS.compass, Vector2i(EDGE + 2, TALL - 59))
	return ImageTexture.create_from_image(out)


static func turned(img: Image, flip: bool) -> Image:
	if not flip:
		return img
	var out := img.duplicate() as Image
	out.flip_x()
	return out


static func fade(img: Image, keep: float) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			img.set_pixel(x, y, Color(c, c.a * keep))


# 一條河從上流到下, 走在兩層站的中間; 有路過去的地方讓路畫在上面
static func river(img: Image, p: Dictionary, wide: int, rng: RandomNumberGenerator, busy: Array[Rect2]) -> void:
	var gap := (wide - 152.0) / (D.ROUTE_LAYERS - 1)
	var x := 112.0 + gap * (rng.randi_range(0, 1) + 0.5)
	var bend := rng.randf() * TAU
	var body := []
	for y in range(EDGE - 2, TALL - EDGE + 2):
		body.append(Vector2i(roundi(x + sin(y * 0.045 + bend) * 7.0 + sin(y * 0.13 + bend * 2.0) * 2.5), y))
	for c: Vector2i in body:
		img.fill_rect(Rect2i(c.x - 3, c.y, 7, 1), Color("4d6a70"))
	for c: Vector2i in body:
		img.fill_rect(Rect2i(c.x - 2, c.y, 5, 1), Color("7fa3a4"))
		if c.y % 7 < 3:
			img.set_pixel(c.x + (c.y / 7) % 3 - 1, c.y, Color("b4cdc4"))
		if c.y % 8 == 0:
			busy.append(Rect2(c.x - 6, c.y - 4, 12, 9))


# ---- 每次重畫的部分: 路、名牌、圈起來的下一站、戰車 ----
# view: {"route", "boss", "plan", "now", "fork", "focus", "ahead", "trail", "names", "calm"}
static func paint(c: Control, tex: Texture2D, view: Dictionary) -> void:
	c.draw_texture_rect(tex, Rect2(Vector2.ZERO, tex.get_size() * 2.0), false)
	var p: Dictionary = view.plan
	var walked := {Vector2i(-1, 0): true}
	for k in range(1, view.trail.size()):
		walked[Vector2i(view.trail[k - 1], view.trail[k])] = true
	for step: Vector2i in p.paths:
		var pts: PackedVector2Array = p.paths[step]
		if walked.has(step):  # 走過的: 實線
			for q in pts:
				dot(c, q, 2, RED.darkened(0.25))
		elif step.x == view.now and view.fork.has(step.y):  # 可以選的: 紅色虛線; 選到的那條比較粗, 一段一段往前走
			var hot: bool = step.y == view.focus
			var shift := 0 if view.calm or not hot else int(Time.get_ticks_msec() / 130.0) % 5
			for k in pts.size():
				if posmod(k - shift, 5) < 3:
					if hot:
						dot(c, pts[k], 4, INK)
			for k in pts.size():
				if posmod(k - shift, 5) < 3:
					dot(c, pts[k], 2, Color("ffcf5a") if hot else RED)
		else:
			var ink := Color(INK, 0.8 if view.ahead.has(step.x) else 0.28)
			for k in pts.size():
				if k % 4 < 3:
					dot(c, pts[k], 1, ink)
	for i in view.route.size():
		var at: Vector2 = p.at[i]
		var pic: Vector2 = STAMPS[stamp_of(view.route[i], view.boss)].size
		if view.fork.has(i):
			ring(c, at - Vector2(0, pic.y / 2.0), pic / 2.0 + Vector2(3, 2), i == view.focus)
		var here: bool = i == view.now
		var text: String = view.names[i]
		var w: float = plate_width(text)
		var r := Rect2(Vector2(at.x - floorf(w / 2.0), at.y + 1.0) * 2.0, Vector2(w * 2.0, 24.0))
		var live: bool = here or view.fork.has(i)
		var gone: bool = not live and not view.ahead.has(i)
		var sheet := Color("e8d3a0") if live else Color("d6b980")
		var edge := RED if view.fork.has(i) else INK
		if here:
			sheet = RED.darkened(0.2)
		elif i == view.focus:
			sheet = Color("ffe08a")
		var a := 0.55 if gone else 1.0
		c.draw_rect(Rect2(r.position + Vector2(2, 0), r.size - Vector2(4, 0)), Color(edge, a))
		c.draw_rect(Rect2(r.position + Vector2(0, 2), r.size - Vector2(0, 4)), Color(edge, a))
		c.draw_rect(r.grow(-2.0), Color(sheet, a))
		UI.label(c, r.position + Vector2(0, 18), text, UI.SMALL, Color("ffeec4") if here else Color(INK, 0.6 if gone else 1.0), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
		if here:  # 戰車的小記號停在這一站的圖前面
			var wagon: Rect2i = STAMPS.wagon
			var hop := 0.0 if view.calm else float(int(Time.get_ticks_msec() / 480.0) % 2)
			c.draw_texture_rect_region(SHEET, Rect2((at + Vector2(minf(pic.x / 2.0, 22.0) - wagon.size.x + 4.0, -wagon.size.y - hop)).round() * 2.0, wagon.size * 2.0), wagon)


static func plate_width(text: String) -> float:
	return ceilf(UI.font().get_string_size(TranslationServer.translate(text), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x / 2.0) + 8.0


static func dot(c: Control, at: Vector2, w: int, color: Color) -> void:
	c.draw_rect(Rect2((at - Vector2(w, w) / 2.0).round() * 2.0, Vector2(w, w) * 2.0), color)


# 用筆圈起來: 繞一圈多一點, 收筆的地方沒有對準
static func ring(c: Control, mid: Vector2, r: Vector2, hot: bool) -> void:
	var seen := {}
	for k in 150:
		var t := k / 140.0 * TAU - 2.2
		var out := 1.0 + 0.07 * (k / 150.0) + 0.02 * sin(t * 3.0)
		var at := (mid + Vector2(cos(t) * r.x, sin(t) * r.y) * out).round()
		if not seen.has(at):
			seen[at] = true
	if hot:
		for at: Vector2 in seen:
			dot(c, at, 4, INK)
	for at: Vector2 in seen:
		dot(c, at, 2, Color("ffcf5a") if hot else RED)
