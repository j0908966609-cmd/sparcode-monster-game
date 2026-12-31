extends RefCounted
# 凱昀 12/25: 踩進河、湖時下半身沉進水裡, 身邊一圈水線, 走動時往外擴的波紋, 都是像素的。
# 只管畫面, 不影響走多快。水在哪和 view/ground.gd 畫的圖一樣; 橋上、戰車上不算踩水

const D := preload("res://data.gd")
const Game := preload("res://game.gd")
const Ground := preload("res://view/ground.gd")
const Sprites := preload("res://view/sprites.gd")

const CELL := 8.0  # 每這麼大一格查一次水深, 查過就記著 (怪很多, 不能每隻每幀都查)
const KEEP := 20000  # 記超過這麼多格就清掉重記
const SHORE := Vector2(18, 12)  # 離岸這麼近還是淺的
const HERO := 20.0  # 走到深的地方, 英雄和跟著走的人沉下去多少
const GAP := 30.0  # 每走這麼遠留一圈波紋
const REST := 1.3  # 站著不動時, 英雄身邊隔幾秒一圈
const LIFE := 1.5  # 一圈波紋幾秒散掉
const MOST := 48  # 同時最多幾圈: 一大群怪過河時不要整片都是
const FOAM := Color(0.66, 0.86, 0.94)
const GOO := Color(0.72, 0.95, 0.36)  # 毒池裡的水線和波紋
const DROWN := 1.4  # 怪掉進毒池比踩進河裡沉得深
const DRY := 0.35  # 毒池剩這幾秒開始乾, 裡面的浮上來

static var seen := {}  # 格 -> 水深 0 (岸上)、0.5、1
static var seen_road := INF
static var sunk := {}  # 誰 -> [沉了多少, 上一圈波紋的位置, 時間]
static var ponds: Array = []  # 這一幀的毒池 [位置, 半徑], view/fx.gd 的 zones 每幀放進來
static var foam := FOAM  # 剛剛 sink 的那一個身邊的水是什麼顏色 (接著畫的 line 用)
static var waves: Array = []  # [位置, 開始的時間, 多大, 哪一種缺口, 顏色 (沒有就是水的)]
static var rings := {}  # [半徑幾格, 哪一種缺口] -> 一格粗、壓扁、斷斷續續的像素圈


static var seen_front := -INF  # 問過最前面的 x: 修剪時只丟遠在後面的格子


# 這裡的水多深: 0 岸上, 0.5 岸邊, 1 深的地方
static func deep(at: Vector2) -> float:
	if Ground.river_img.is_empty():
		return 0.0
	seen_front = maxf(seen_front, at.x)
	if seen_road != Ground.last_road:
		seen.clear()
		seen_road = Ground.last_road
		seen_front = at.x
	elif seen.size() > KEEP:
		# 只丟後面的舊格子。全部清掉的話下一幀每隻怪都要重查水深, 那一幀會明顯卡住
		for k: Vector2i in seen.keys():
			if k.x * CELL < seen_front - 4000.0:
				seen.erase(k)
		if seen.size() > KEEP:
			seen.clear()
	var c := Vector2i((at / CELL).floor())
	var got: Variant = seen.get(c)
	if got == null:
		got = look((Vector2(c) + Vector2(0.5, 0.5)) * CELL)
		seen[c] = got
	return got


# 毒池裡多深: 0 不在裡面, 從岸邊慢慢加深到 1
static func pond(at: Vector2) -> float:
	var got := 0.0
	for p: Array in ponds:
		got = maxf(got, clampf(inverse_lerp(0.96, 0.6, at.distance_to(p[0]) / p[1]), 0.0, 1.0))
	return got


static func add_pond(at: Vector2, r: float, left: float) -> void:  # r: 現在漫開到多大; left: 還剩幾秒
	if left > DRY:
		ponds.append([at, r])


static func look(p: Vector2) -> float:
	var bridge := Ground.bridge_tex.get_size() * Ground.SCALE
	if Rect2(Vector2(Ground.river_at(p.x)[1], Ground.last_road) - bridge / 2.0, bridge).has_point(p) or not Ground.water_here(p, 0.0, true):
		return 0.0
	for off: Vector2 in [Vector2(SHORE.x, 0), Vector2(-SHORE.x, 0), Vector2(0, SHORE.y), Vector2(0, -SHORE.y)]:
		if not Ground.water_here(p + off, 0.0, true):
			return 0.5
	return 1.0


# 這一幀 who 沉下去多少 (慢慢下去、慢慢上來, 一次一格像素)。most: 最深沉多少; idle: 站著也有波紋
static func sink(g: Game, who: Variant, feet: Vector2, most: float, now: float, dt: float, idle := false) -> float:
	var goo := pond(feet) if not ponds.is_empty() else 0.0
	var want := maxf(deep(feet), goo * (0.6 if idle else DROWN)) * most
	foam = GOO if goo > 0.0 else FOAM
	if want > 0.0 and ((D.WAGON_BODY[g.sim.wagon_lv] as Rect2).has_point(feet - g.sim.beast) or D.CART_BODY.has_point(feet - g.sim.beast)):
		want = 0.0
		goo = 0.0
	if want <= 0.0 and not sunk.has(who):
		return 0.0
	if sunk.size() > 600:  # 死在水裡的怪不會自己走掉
		sunk.clear()
	var s: Array = sunk.get_or_add(who, [0.0, Vector2.INF, 0.0, false])
	if goo > 0.0 and not s[3]:  # 掉進毒池的那一下: 毒液濺起來
		g.fx.plop(feet, most / HERO)
	if goo <= 0.0 and s[3] and randf() < dt * 14.0:  # 剛爬出來: 身上的毒液滴下來
		g.fx.emit(g.fx.SHARD, feet + Vector2(randf_range(-7, 7), randf_range(-16, -4)), Vector2(0, randf_range(10, 30)), 0.35, 3.0, GOO)
	s[3] = goo > 0.0 or s[3] and want <= 0.0
	if s[3]:
		foam = GOO
	s[0] = move_toward(s[0], want, dt * (120.0 if goo > 0.0 else 70.0))
	if s[0] <= 0.0:
		sunk.erase(who)
		return 0.0
	if want > 0.0 and ((s[1] as Vector2).distance_to(feet) > (GAP if idle else GAP * 2.0) or idle and now - s[2] > REST):
		if waves.size() < MOST or idle:
			waves.append([feet + Vector2(randf_range(-6, 6), randf_range(-4, 4)), now, most / HERO * (1.0 if want >= most else 0.5), randi() % 4, foam])  # 岸邊的小一點, 才不會蓋到岸上
		s[1] = feet
		s[2] = now
	if goo > 0.0 and not idle and s[0] >= want:  # 在毒裡掙扎: 一上一下
		return roundf(s[0] / 2.0 + sin(now * 9.0 + feet.x)) * 2.0
	return roundf(s[0] / 2.0) * 2.0


# 往外擴、慢慢淡掉的波紋: 畫在人和怪的腳下。一圈亮的, 晚一點再一圈淡的
static func ripples(g: Game, now: float) -> void:
	waves = waves.filter(func(w: Array) -> bool: return now >= w[1] and now - w[1] < LIFE)
	for w: Array in waves:
		var t: float = (now - w[1]) / LIFE
		for late: float in [0.0, 0.3]:
			if t > late:
				var k := (t - late) / (1.0 - late)
				var r := roundi((6.0 + 26.0 * k) * w[2] / 2.0)
				var tex := ring(r, w[3])
				g.draw_texture_rect(tex, Rect2(((w[0] as Vector2) / 2.0).round() * 2.0 - tex.get_size(), tex.get_size() * 2.0), false, Color(w[4] if w.size() > 4 else FOAM, (0.6 if late == 0.0 else 0.35) * (1.0 - k)))


static func ring(r: int, cut: int) -> Texture2D:
	var key := Vector2i(r, cut)
	if not rings.has(key):
		var img := Image.create(r * 2 + 2, r * 2 + 2, false, Image.FORMAT_RGBA8)
		for i in 180:  # 180 個點夠把 30 格的圈連起來
			if sin(TAU * i / 180.0 * 2.0 + cut * 1.7) + 0.6 * sin(TAU * i / 180.0 * 5.0 + cut) < -0.25:  # 整圈不斷看起來像銅板, 不像水
				continue
			var at := Vector2(r, 0).rotated(TAU * i / 180.0) * Vector2(1, 0.42)
			img.set_pixelv(Vector2i(at.round()) + Vector2i(r, r), Color.WHITE)
		rings[key] = Sprites.crisp(ImageTexture.create_from_image(img))
	return rings[key]


# 身體和水面交界的那圈水線: 前面的半圈蓋在身體上。wide: 身體多寬
static func line(g: Game, feet: Vector2, wide: float) -> void:
	var n := maxi(3, roundi(wide / 4.0))  # 半邊幾格
	var c := (feet / 2.0).round() * 2.0
	for i in range(-n, n + 1):
		var high := 3.0 if foam == GOO else 2.0
		var y := roundf(sqrt(1.0 - (float(i) / (n + 0.5)) ** 2) * high) * 2.0 - high * 2.0
		if foam == GOO:  # 毒池不透明: 水線以下的身體蓋掉, 切口才是彎的不是一刀平
			g.draw_rect(Rect2(c + Vector2(i * 2.0 - 1.0, y), Vector2(2, 2.0 - y)), Color("2c7624"))
		g.draw_rect(Rect2(c + Vector2(i * 2.0 - 1.0, y), Vector2(2, 2)), Color(foam, 0.7 if absi(i) < n - 1 else 0.4))
