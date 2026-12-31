extends RefCounted
# 地圖的環境粒子: 偶爾的一場雨、灰燼荒原飄落的灰燼和往上竄的火星、黑潮沼澤貼地的霧和螢光。只有畫面, sim 不知道這些。
# 不存狀態: 每顆粒子的起點用編號算雜湊, 位置 = 起點 + 速度 × 時間, 再繞回一塊固定大小的世界格子 TILE 裡 (所以不用每幀生、刪)。
# 世界鋪滿一樣的格子, 鏡頭看到哪幾格就畫哪幾格: 粒子釘在世界上, 鏡頭拉遠拉近、2 人分割畫面都不會亂跑
# (12/15 試玩: 原本繞回「鏡頭看得到的範圍」, 範圍一變大小 (2 人拉遠、分割) 全部的粒子就一起滑動, 2P 那半邊最明顯)。

const Sim := preload("res://sim.gd")
const D := preload("res://data.gd")
const Ground := preload("res://view/ground.gd")
const Fx := preload("res://view/fx.gd")
const Calendar := preload("res://logic/calendar.gd")
const Season := preload("res://view/season.gd")

const ASH := 90  # 灰燼片
const EMBERS := 30  # 火星
const MIST := 9  # 沼澤的霧團
const GLOWS := 26  # 沼澤的螢光
const ASH_COLOR := Color(0.86, 0.83, 0.8)
const EMBER_COLOR := Color(1.0, 0.55, 0.2)
const MIST_COLOR := Color(0.62, 0.78, 0.76)
const GLOW_COLOR := Color(0.7, 1.0, 0.62)
const MOTES := 48  # 王國平原白天陽光裡飄的金色光點 (凱昀 12/12: 光影)
const MOTE_COLOR := Color(1.0, 0.88, 0.5)
const FIREFLIES := 30  # 王國平原晚上草叢裡的螢火蟲 (凱昀 12/12)
const FIREFLY_COLOR := Color(0.95, 1.0, 0.45)
const TILE := Vector2(1300, 800)  # 一塊世界格子多大: 每格的粒子數照原本一個畫面的數量, 密度不變
const EDGE := 60.0  # 粒子會繞小圈、霧團很寬: 看得到的範圍外多畫這麼多
static var seen: Array[Rect2] = []  # 這一幀看得到的範圍 (世界座標, 已經加上 EDGE), 外面的點不畫


# ---- 天氣和王城一樣 (D-081 提議中): 照存檔的日期算, 晴、多雲、雨、雪、霧慢慢換; 不碰模擬的亂數。灰燼荒原下的是灰, 沒有這些 ----
const WET := ["王國平原", "黑潮沼澤"]
const TURN := 40.0  # 從晴天換到下大雨要幾秒
const FLAKES := 120  # 一塊世界格子幾片雪
const DROPS := 110  # 一塊世界格子幾個落點在輪流下
const FALL := Vector2(-90, 360)  # 從哪裡斜著掉到落點
const FALLING := 0.36  # 一輪 (一秒) 裡掉多久, 接著是地上的水花
const SPLASH := 0.24
const DROP_COLOR := Color(0.80, 0.89, 1.0)
static var left := Calendar.START  # 出城時王城的日期和時間
static var rain := 0.0  # 現在下多大 0～1 (view/night.gd 每幀算)
static var snow := 0.0
static var fog := 0.0
static var grey := 0.0  # 天多陰
static var last := -1.0
static var spots := PackedVector2Array()  # 固定的落點 (每個輪流四個地方): 水不水只查一次
static var turns := PackedFloat32Array()


static func leave(clock: float) -> void:  # 出城: 天氣接著王城的
	left = clock
	last = -1.0


# 這一局的現在是王城的哪一天幾點: 第 1 天接著出城那時候的天氣; 之後一天一天過 (回城的日期也是這樣算, logic/calendar.gd 的 returned)
static func clock_of(day: int, night: bool, clock: float) -> float:
	if day <= 1 and not night:
		return left
	return floorf(left) + day + (0.80 + 0.40 * (1.0 - clock / D.NIGHT_LEN) if night else 0.25 + 0.55 * (1.0 - clock / D.DAY_LEN))


# 這時候該有的天氣: [雲, 雨, 雪, 霧]
static func sky_at(map: String, day: int, night: bool, clock: float) -> Array:
	if map not in WET:
		return [0.0, 0.0, 0.0, 0.0]
	var at := clock_of(day, night, clock)
	while (day > 1 or night) and Calendar.season(at) != Calendar.worn(left):  # 野外的草木整局不換季: 打到下一季時天氣也留在這一季, 不會紅葉地上下雪
		at -= Calendar.SEASON_DAYS
	return Calendar.sky(at)


# 每幀一次: 往該有的天氣慢慢靠過去 (剛出城直接是那個天氣)
static func turn(s: Sim, now: float) -> void:
	var want := sky_at(s.was.map if s.trip > 0.0 and s.beast.x < s.seam else s.map, s.day, s.night, s.clock)
	var by := 9.0 if last < 0.0 else maxf(0.0, now - last) / TURN
	last = now
	rain = move_toward(rain, want[1], by)
	snow = move_toward(snow, want[2], by)
	fog = move_toward(fog, want[3], by)
	grey = move_toward(grey, maxf(want[0] * 0.5, maxf(want[1], want[2] * 0.6)), by)


# 雪花: 慢慢飄下來, 左右晃。calm: 少一半
static func flakes(g: CanvasItem, now: float, views: Array[Rect2], calm: bool) -> void:
	if snow <= 0.0:
		return
	seen.assign(views)
	for t in tiles(views):
		var area := Rect2(Vector2(t) * TILE, TILE)
		for i in int(FLAKES * snow * (0.5 if calm else 1.0)):
			var at := loop_in(Vector2(rnd(i, 81), rnd(i, 82)), Vector2(-10.0 - 12.0 * rnd(i, 83), 34.0 + 26.0 * rnd(i, 84)), now, area)
			at.x += sin(now * (0.5 + 0.5 * rnd(i, 85)) + i * 1.7) * 12.0
			dot(g, at, 4.0 if i % 5 == 0 else 2.0, Color(0.93, 0.95, 0.98, 0.9))


# 雨絲 (splash = false) 或地上一格一格的小水花。落在水裡的都不畫: 水面不能動。calm: 設定「減少閃光」, 少一半、淡一半
static func drops(g: CanvasItem, now: float, views: Array[Rect2], splash: bool, calm: bool) -> void:
	if rain <= 0.0:
		return
	if spots.is_empty():
		for i in DROPS:
			turns.append(rnd(i, 51))
			for k in 4:
				spots.append((Vector2(rnd(i, 52 + k), rnd(i, 62 + k)) * TILE / PX).floor() * PX)
	var a := rain * (0.5 if calm else 1.0)
	for t in tiles(views):
		var corner := Vector2(t) * TILE
		for i in range(0, DROPS, 2 if splash or calm else 1):
			var turn := now + turns[i]
			var u := fposmod(turn, 1.0)
			if u >= FALLING + SPLASH or splash != (u >= FALLING):
				continue
			var at := corner + spots[i * 4 + int(turn) % 4]
			var up := Vector2.ZERO if splash else ((1.0 - u / FALLING) * FALL / PX).round() * PX
			if not views.any(func(v: Rect2) -> bool: return v.has_point(at - up)) or Ground.in_water(at, 6.0):
				continue
			if splash:
				var wide: float = [0.0, 4.0, 6.0][mini(2, int((u - FALLING) / SPLASH * 3.0))]  # 三格: 一點 → 往兩邊跳起來 → 落下散掉
				var color := Color(DROP_COLOR, a * (0.95 - wide * 0.08))
				g.draw_rect(Rect2(at + Vector2(-wide, -4.0 if wide == 4.0 else 0.0), Vector2(PX, PX)), color)
				if wide > 0.0:
					g.draw_rect(Rect2(at + Vector2(wide, -4.0 if wide == 4.0 else 0.0), Vector2(PX, PX)), color)
			else:
				for k in 3:
					g.draw_rect(Rect2(at - up + Vector2(k * PX, -k * 8.0), Vector2(PX, 8.0)), Color(DROP_COLOR, a * (0.55 - k * 0.13)))


static func rnd(i: int, k: int) -> float:
	var v := sin(i * 12.9898 + k * 78.233) * 43758.5453
	return v - floorf(v)


# 起點 base 往 vel 走了 t 秒, 繞回 view 這個框裡
static func loop_in(base: Vector2, vel: Vector2, t: float, view: Rect2) -> Vector2:
	var p := base * view.size + vel * t - view.position
	return view.position + Vector2(fposmod(p.x, view.size.x), fposmod(p.y, view.size.y))


# 看得到的範圍蓋到哪幾塊世界格子 (幾個範圍重疊的格子只算一次)
static func tiles(views: Array[Rect2]) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for v in views:
		var lo := Vector2i((v.position / TILE).floor())
		var hi := Vector2i((v.end / TILE).floor())
		for y in range(lo.y, hi.y + 1):
			for x in range(lo.x, hi.x + 1):
				if not out.has(Vector2i(x, y)):
					out.append(Vector2i(x, y))
	return out


static func shows(at: Vector2) -> bool:
	for v in seen:
		if v.has_point(at):
			return true
	return false


# 換地圖的路上: 左邊是上一站的天氣, 右邊是新的一站的
static func both(g: CanvasItem, sim: Sim, now: float, views: Array[Rect2], night: float, lit := -1.0) -> void:
	if sim.was.is_empty():
		draw(g, sim.map, now, views, night, lit)
		return
	var mid := sim.seam + 512.0
	for old in [true, false]:
		var part: Array[Rect2] = []
		for v in views:
			var r := v.intersection(Rect2(mid - 1e6 if old else mid, v.position.y, 1e6, v.size.y))
			if r.has_area():
				part.append(r)
		if not part.is_empty():
			draw(g, sim.was.map if old else sim.map, now, part, night, lit)


# views: 每個畫面看得到的範圍 (世界座標; 2 人分割時兩個); night: 0 白天 ～ 1 深夜
# lit < 0: 畫在世界裡 (全部); lit >= 0: 畫在夜色上面, 只畫會發光的火星和螢光, 亮度 × lit
static func draw(g: CanvasItem, map: String, now: float, views: Array[Rect2], night: float, lit := -1.0) -> void:
	seen.clear()
	for v in views:
		seen.append(v.grow(EDGE))
	for t in tiles(seen):
		var area := Rect2(Vector2(t) * TILE, TILE)
		match map:
			"灰燼荒原":
				ash(g, now, area, 1.0, lit)
			"黑潮沼澤":
				swamp(g, now, area, 1.0, night, lit)
			"王國平原":
				if lit < 0.0:
					motes(g, now, area, 1.0, maxf(night, grey))  # 沒太陽就沒有
				if Season.now != 3:  # 冬天沒有螢火蟲
					fireflies(g, now, area, 1.0, night, lit)


# 陽光裡慢慢往右上飄的小光點 (一格一格的小方塊, 外面一圈很淡的光), 忽明忽暗; 天黑就沒有
# 凱昀 12/12: 粒子也要和場景一樣是 2 倍大的像素: 對齊 2 像素的格子, 大小也是 2 的倍數
const PX := 2.0


static func dot(g: CanvasItem, at: Vector2, size: float, color: Color) -> void:
	if not shows(at):
		return
	var s := maxf(PX, roundf(size / PX) * PX)
	g.draw_rect(Rect2(((at - Vector2(s, s) / 2.0) / PX).floor() * PX, Vector2(s, s)), color)


# 像素的光暈: 一個十字 (中間一塊、上下左右各一塊), 不是平滑的圓
static func halo(g: CanvasItem, at: Vector2, r: float, color: Color) -> void:
	if not shows(at):
		return
	var s := maxf(PX, roundf(r / PX) * PX)
	var t := maxf(PX, floorf(s / PX / 2.0) * PX)  # 十字粗細的一半, 也是整格
	var c := (at / PX).floor() * PX
	g.draw_rect(Rect2(c - Vector2(s, t), Vector2(s, t) * 2.0), color)
	g.draw_rect(Rect2(c - Vector2(t, s), Vector2(t, s) * 2.0), color)


# 晚上貼著草叢慢慢繞圈飛、一閃一閃的黃綠小光點; 白天沒有
static func fireflies(g: CanvasItem, now: float, area: Rect2, crowd: float, night: float, lit: float) -> void:
	for i in int(FIREFLIES * crowd * night):
		var at := loop_in(Vector2(rnd(i, 41), rnd(i, 42)), Vector2(4.0 * (rnd(i, 43) - 0.5), -3.0), now, area)
		at += Vector2(sin(now * 0.7 + i * 2.3), cos(now * 1.1 + i * 1.9)) * 22.0
		if not shows(at):
			continue
		var blink := maxf(0.0, sin(now * (0.9 + rnd(i, 44)) + i * 2.7)) * (1.0 if lit < 0.0 else lit)
		halo(g, at, 6.0, Color(FIREFLY_COLOR, 0.15 * blink))
		dot(g, at, 2.0, Color(FIREFLY_COLOR, 0.95 * blink))


static func motes(g: CanvasItem, now: float, area: Rect2, crowd: float, night: float) -> void:
	var day := 1.0 - night
	if day <= 0.0:
		return
	for i in int(MOTES * crowd):
		var at := loop_in(Vector2(rnd(i, 21), rnd(i, 22)), Vector2(6.0 + 8.0 * rnd(i, 23), -5.0 - 6.0 * rnd(i, 24)), now, area)
		at += Vector2(sin(now * (0.4 + 0.5 * rnd(i, 25)) + i), cos(now * (0.3 + 0.4 * rnd(i, 26)) + i * 1.3)) * 9.0
		if not shows(at):
			continue
		var twinkle := 0.5 + 0.5 * sin(now * (1.2 + rnd(i, 27)) + i * 2.1)
		var a := day * twinkle * (0.35 + 0.5 * rnd(i, 28))
		var s := 2.0 if rnd(i, 29) < 0.7 else 4.0
		halo(g, at, s * 2.0, Color(MOTE_COLOR, 0.12 * a))
		dot(g, at, s, Color(MOTE_COLOR, 0.9 * a))


# 夜色上面那一層 (game.gd 的 sparks): 用世界的座標轉換畫, 位置和世界裡那一份完全一樣。
# 2 人分割畫面時左右各一個鏡頭, 改由 view/fx.gd 的 draw_glow 畫
static func over_night(g: Node2D, dark: float) -> void:
	if not g.started or g.town.visible or g.split.active() or dark <= 0.02:
		return
	var c: Control = g.sparks
	c.draw_set_transform_matrix(g.get_viewport().get_canvas_transform())
	both(c, g.sim, Time.get_ticks_msec() / 1000.0, views_of([g.camera], g.get_viewport_rect().size), dark, dark)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)


# 每台鏡頭看得到的範圍 (世界座標, 含震動的位移)
static func views_of(cams: Array, size: Vector2) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for c: Camera2D in cams:
		var half := size / 2.0 / c.zoom
		out.append(Rect2(c.position + c.offset - half, half * 2.0))
	return out


static func ash(g: CanvasItem, now: float, area: Rect2, crowd: float, lit: float) -> void:
	for i in int(ASH * crowd) if lit < 0.0 else 0:
		var fall := 26.0 + 30.0 * rnd(i, 1)
		var at := loop_in(Vector2(rnd(i, 2), rnd(i, 3)), Vector2(-14.0, fall), now, area)
		at.x += sin(now * (0.8 + rnd(i, 4)) + i) * 10.0  # 左右飄
		if not shows(at):
			continue
		var size := 2.0 + 2.5 * rnd(i, 5)
		var tilt := sin(now * 2.0 + i * 1.7)  # 翻面: 寬度忽大忽小
		dot(g, at, size * maxf(absf(tilt), 0.3) * 1.5, Color(ASH_COLOR, 0.5 + 0.4 * rnd(i, 6)))
	for i in int(EMBERS * crowd):
		var life := 3.0 + 2.0 * rnd(i, 11)
		var age := fposmod(now + rnd(i, 12) * life, life) / life  # 0 生出來 ～ 1 熄掉
		var at := loop_in(Vector2(rnd(i, 13), rnd(i, 14)), Vector2(8.0, -40.0 - 30.0 * rnd(i, 15)), now, area)
		at.x += sin(now * 3.0 + i * 2.3) * 6.0
		if not shows(at):
			continue
		var fade := sin(age * PI) * (1.0 if lit < 0.0 else lit)  # 慢慢亮起來再熄掉
		var r := 2.0 + 1.6 * rnd(i, 16)
		halo(g, at, r * 3.0, Color(EMBER_COLOR, 0.16 * fade))
		halo(g, at, r * 1.5, Color(EMBER_COLOR, 0.25 * fade))
		dot(g, at, r, Color(1.0, 0.75 + 0.2 * (1.0 - age), 0.35, 0.9 * fade))


static func swamp(g: CanvasItem, now: float, area: Rect2, crowd: float, night: float, lit: float) -> void:
	for i in int(MIST * crowd) if lit < 0.0 else 0:  # 貼地慢慢飄的霧: 好幾個壓扁的圓疊起來, 邊緣才軟
		var at := loop_in(Vector2(rnd(i, 21), rnd(i, 22)), Vector2(12.0 + 10.0 * rnd(i, 23), 2.0), now, area)
		var w := 170.0 + 140.0 * rnd(i, 24)
		if not shows(at) and not shows(at + Vector2(w, 0)) and not shows(at - Vector2(w, 0)):
			continue
		var breathe := 0.75 + 0.25 * sin(now * 0.4 + i * 1.3)
		for k in 4:
			Fx.dot(g, at, w * (1.0 - k * 0.2), Color(MIST_COLOR, 0.06 * breathe), 0.22)
	var count := int(GLOWS * crowd * (0.35 + 0.65 * night))  # 螢光白天少、晚上多
	for i in count:
		var at := loop_in(Vector2(rnd(i, 31), rnd(i, 32)), Vector2(6.0 * (rnd(i, 33) - 0.5), -5.0), now, area)
		at += Vector2(sin(now * 0.9 + i * 2.1), cos(now * 1.3 + i * 1.7)) * 18.0  # 繞著小圈飛
		if not shows(at):
			continue
		var blink := maxf(0.0, sin(now * (1.2 + rnd(i, 34)) + i * 3.1)) * (1.0 if lit < 0.0 else lit)
		halo(g, at, 6.0, Color(GLOW_COLOR, 0.12 * blink))
		dot(g, at, 2.0, Color(0.85, 1.0, 0.7, 0.95 * blink))
