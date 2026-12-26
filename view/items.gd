extends RefCounted
# 地上的東西: 晶簇、養分、經驗、寶箱、掉落的道具。寶箱和道具會發光、上下浮動 (少見、要讓人注意到); 快消失的道具會閃。
# 養分和經驗數量多 (一局最多九百多顆), 所以不動、畫小一點。只管畫面, 不影響玩法。

const D := preload("res://data.gd")
const Game := preload("res://game.gd")
const UI := preload("res://view/ui.gd")
const Sprites := preload("res://view/sprites.gd")
const Draw := preload("res://view/draw.gd")
const Units := preload("res://view/units.gd")
const Ground := preload("res://view/ground.gd")
const Bet := preload("res://logic/bet.gd")
const Early := preload("res://logic/early.gd")


# 一顆十字形的小亮點 (晶簇和寶箱旁邊一閃一閃的)
static func twinkle(g: Game, at: Vector2, size: float, color: Color) -> void:
	at = at.snapped(Vector2(2, 2))
	var arm := maxf(0.0, snappedf(size - 1.0, 2.0))  # 一格一格長, 和圖的像素一樣粗
	g.draw_rect(Rect2(at + Vector2(-arm, 0), Vector2(arm * 2.0 + 2.0, 2)), color)
	g.draw_rect(Rect2(at + Vector2(0, -arm), Vector2(2, arm * 2.0 + 2.0)), color)


# 樹、石頭用哪張圖 (晶簇和沒有素材圖的回傳 {}): 每棵樹照地圖和位置挑一種 (不翻面; V2 的枯樹本來就是枯的, 不用再染色)
static func look(g: Game, c: Dictionary) -> Dictionary:
	var kind: String = c.get("kind", "")
	if kind == "":
		return {}
	var raw := Sprites.pick(Sprites.ITEMS, kind)
	if kind == "樹" and not raw.is_empty():
		var kinds: Array = Sprites.TREES.get(g.sim.map, Sprites.TREES["王國平原"])
		raw = Sprites.pick({"樹": kinds[absi(hash(Vector2i(c.pos))) % kinds.size()]}, "樹")
	return raw


# 晶簇: 底下一圈淡淡的綠光, 旁邊一顆小亮點 (本體不浮動: 它是長在地上的)。同一份清單裡的樹和石頭照原樣畫;
# 英雄走近樹或石頭時, 底下才寫「木頭」「石頭」(敲了會拿到什麼)
static func crystals(g: Game, now: float, seen: Rect2) -> void:
	var img := Sprites.pick(Sprites.ITEMS, "晶簇")
	var near := seen.grow(40.0)
	# 凱昀 12/12: 後面的樹不能蓋到前面那棵的葉子上 -> 照腳底由上往下畫; 樹、石頭的影子全部先畫
	var list := g.sim.crystals.filter(func(c: Dictionary) -> bool: return near.has_point(c.pos)).map(func(c: Dictionary) -> Array:
		var raw := look(g, c)
		return [c, raw, Sprites.foot(raw, c.pos) if not Sprites.baked(raw) else c.pos.y + 18.0])
	list.sort_custom(func(a: Array, b: Array) -> bool: return a[2] < b[2])
	for e in list:
		if not e[1].is_empty() and Draw.Stage.live == null:
			Sprites.cast(g, e[1], e[0].pos, false, Units.dark)
	for e in hit:  # 上一幀還在敲、現在沒了: 剛敲倒
		if e[0].hp <= 0.0:
			fell(e[1], e[0].pos, e[0].kind)
	hit = list.filter(func(e: Array) -> bool: return e[0].has("kind") and e[0].hp < D.CRYSTAL_HP)
	for e in list:
		var c: Dictionary = e[0]
		var p: Vector2 = c.pos
		var glow := 0.9 + 0.1 * sin(now * 2.0 + p.x)
		var kind: String = c.get("kind", "")
		if kind != "":  # D-025 提議中: 樹、石頭 (不是晶簇, 不發光): 有素材圖畫圖, 沒有畫色塊
			var raw: Dictionary = e[1]
			if not raw.is_empty():
				var spot := p + Vector2(0, 18) if Sprites.baked(raw) else p  # Gemini 的樹: 影子烤在圖上, 腳底在圖的正中間
				raw = chipped(raw, c.hp)
				# 凱昀 12/23: 路邊可以砍的樹、可以敲的石頭也和人、怪照腳底排前後 (view/draw.gd depth); 血條和字等圖畫完再畫
				spot = Sprites.snug(raw, spot)
				Draw.tall["c%d,%d" % [roundi(p.x), roundi(p.y)]] = [e[2], spot, raw, Color.WHITE, marks.bind(g, c, p, kind)]
				continue
			elif kind == "樹":
				g.draw_rect(Rect2(p + Vector2(-5, -6), Vector2(10, 22)), Color("6b4a2e"))
				g.draw_circle(p + Vector2(0, -20), 20, Color("2f7a3a"))
				g.draw_circle(p + Vector2(-9, -12), 13, Color("3a8f45"))
			else:
				g.draw_colored_polygon(PackedVector2Array([p + Vector2(-20, 12), p + Vector2(-14, -8), p + Vector2(2, -16), p + Vector2(18, -4), p + Vector2(20, 12)]), Color("8a8a94"))
				g.draw_line(p + Vector2(-6, -6), p + Vector2(4, 6), Color("5c5c66"), 2.0)
		elif not img.is_empty():
			glow_of(g, img, p, now)
		else:
			g.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -26), p + Vector2(16, 0), p + Vector2(0, 14), p + Vector2(-16, 0)]), Color(0.35, 0.95, 0.55) * glow)
		marks(g, c, p, kind)


# 敲到一半的樹、石頭: 掉葉子、有缺口
static func chipped(img: Dictionary, hp: float) -> Dictionary:
	var broken := Sprites.pick(Sprites.FELL, img.get("sheet", "")) if hp < D.CRYSTAL_HP else {}
	return img if broken.is_empty() else broken.merged({"f": mini(2, int((1.0 - hp / D.CRYSTAL_HP) * 3.0))})


# 晶簇、樹、石頭底下的血條, 走近時寫敲了拿到什麼
# (先記著, 樹都畫好才畫: 前面的樹不能蓋住)
static var waiting: Array[Callable] = []


static func marks(g: Game, c: Dictionary, p: Vector2, kind: String) -> void:
	waiting.append(mark.bind(g, c, p, kind))


static func notes() -> void:
	for m in waiting:
		m.call()
	waiting.clear()


static func mark(g: Game, c: Dictionary, p: Vector2, kind: String) -> void:
	if c.hp < D.CRYSTAL_HP:
		Draw.bar(g, p + Vector2(0, 22), 36, c.hp / D.CRYSTAL_HP, Color("f4ecd8"))
	if kind != "" and close(g, p):  # 走近才寫字 (路邊裝飾已經畫淡了, 圖本身分得出來; 字只是告訴玩家敲了拿到什麼)
		var label := "木頭" if kind == "樹" else "石頭"
		UI.outlined(g, p + Vector2(-40, 44), label, UI.SMALL, Color("f4ecd8"), HORIZONTAL_ALIGNMENT_CENTER, 80)


# 剛敲倒的樹、石頭: 倒下 (碎掉) 的動畫加一把碎屑, 演完就不見。只管畫面
const FALL_FPS := 9.0
static var hit: Array = []  # 正在敲的樹、石頭 [那一筆, 圖]
static var falls: Array = []  # [動畫, 位置, 樹或石, 開始的時間]


static func fell(img: Dictionary, at: Vector2, kind: String) -> void:
	falls.append([Sprites.pick(Sprites.FELL, img.get("sheet", "")), at, kind, Time.get_ticks_msec() / 1000.0])


static func falling() -> void:  # 和樹一樣排前後、打光 (view/draw.gd depth)
	var t := Time.get_ticks_msec() / 1000.0
	falls = falls.filter(func(e: Array) -> bool: return t - e[3] < 6.0 / FALL_FPS)
	for e in falls:
		var f := floori((t - e[3]) * FALL_FPS)
		var foot: float = e[1].y + 16.0
		if f < 5 and not e[0].is_empty():  # 動畫的第 3～7 格 (前 3 格是還沒倒)
			Draw.tall["f%s" % e[1]] = [foot, e[1], e[0].merged({"f": 3 + f}), Color.WHITE, Callable()]
		var chips := Sprites.pick(Sprites.CHIPS, e[2])
		if not chips.is_empty():
			Draw.tall["p%s" % e[1]] = [foot + 1.0, e[1] + Vector2(0, 4), chips.merged({"f": f}), Color.WHITE, Callable()]


# 12/15 試玩: 晶簇的光原本只是一個淡綠圓圈 -> 改成:
# 地上一圈壓扁的光 (三層一格一格的光暈, 照在地面上), 晶簇本身慢慢一明一暗地發光,
# 幾顆 2×2 的綠色光點從晶簇往上飄、慢慢熄掉, 加上原本的十字亮點。每個晶簇的節奏照位置錯開
const CRYSTAL_GREEN := Color(0.4, 1.0, 0.55)
const CRYSTAL_SPARK := Color(0.85, 1.0, 0.85)
const CRYSTAL_MOTES := 3  # 往上飄的光點有幾顆
static func glow_of(g: Game, img: Dictionary, p: Vector2, now: float) -> void:
	var phase := p.x * 0.013 + p.y * 0.007
	var pulse := 0.5 + 0.5 * sin(now * 1.6 + phase * 6.0)  # 0 ～ 1, 大約 4 秒一輪
	p = Sprites.snug(img, p)
	var foot := (p + Vector2(0, 16)).snapped(Vector2(2, 2))
	if Draw.Stage.live != null:  # 2.5D: 真的影子
		g.stage.cast_img(img, Draw.box_of(img, p))
	else:
		Units.oval(g, foot, 18.0, 6.0, Color(0, 0, 0, 0.25))  # 影子
	for k in 3:  # 地上的光: 外圈大而淡, 內圈小而亮, 一層一層 (像素畫的漸層)
		var w := 36.0 - k * 10.0 + pulse * 2.0
		Units.oval(g, foot, roundf(w / 2.0) * 2.0, roundf(w * 0.3 / 2.0) * 2.0, Color(CRYSTAL_GREEN, 0.07 + 0.05 * k + 0.04 * pulse))
	Sprites.put(g, img, p)
	Sprites.put(g, img, p, false, Color(CRYSTAL_GREEN, 0.05 + 0.13 * pulse), true)  # 晶簇本身發光: 疊一層綠色剪影, 一明一暗
	for i in CRYSTAL_MOTES:  # 往上飄的光點
		var life := 2.2 + 0.4 * i
		var t := fmod(now + phase * 5.0 + i * life / CRYSTAL_MOTES, life) / life  # 0 冒出來 ～ 1 熄掉
		var side := sin(phase * 13.0 + i * 2.4) * 12.0
		var at := p + Vector2(side + sin(t * TAU + i) * 3.0, -6.0 - 34.0 * t)
		var a := sin(t * PI)
		g.draw_rect(Rect2(at.snapped(Vector2(2, 2)) - Vector2(1, 1), Vector2(2, 2)), Color(CRYSTAL_SPARK, 0.85 * a))
		if a > 0.6:  # 最亮的時候外面多一圈淡淡的光
			g.draw_rect(Rect2(at.snapped(Vector2(2, 2)) - Vector2(3, 1), Vector2(6, 2)), Color(CRYSTAL_GREEN, 0.25 * a))
			g.draw_rect(Rect2(at.snapped(Vector2(2, 2)) - Vector2(1, 3), Vector2(2, 6)), Color(CRYSTAL_GREEN, 0.25 * a))
	var beat := now * 0.7 + p.x * 0.01
	var t := fmod(beat, 1.0)  # 一顆十字亮點從亮起來到熄掉
	var at := p + Vector2(0, -8) + Vector2.from_angle(p.x + floorf(beat) * 1.9) * 24.0
	twinkle(g, at + Vector2(0, -8.0 * t), 5.0 * sin(t * PI), Color(CRYSTAL_SPARK, sin(t * PI)))


const ORBS_MANY := 120  # 地上的養分加經驗超過這麼多顆: 畫小一半
const LABEL_NEAR := 120.0  # 英雄離樹、石頭這麼近才顯示名字


# 有沒有哪一位英雄在 p 旁邊
static func close(g: Game, p: Vector2) -> bool:
	var sim := g.sim
	if sim.hero.distance_squared_to(p) < LABEL_NEAR * LABEL_NEAR:
		return true
	for m in sim.mates:
		if (m.hero as Vector2).distance_squared_to(p) < LABEL_NEAR * LABEL_NEAR:
			return true
	return false


const ORB_GLOW := Color(0.45, 0.95, 0.4)  # 2.5D 的晚上自己發亮, 不然灰灰的看不到
const GEM_GLOW := Color(0.4, 0.8, 1.0)


# 養分和經驗: 不浮動 (幾百顆一起上下動, 整個畫面都在抖); 地上很多顆的時候畫小一半 (原本一律放大 2 倍, 和小怪差不多大, 蓋住怪)
static func orbs(g: Game, _now: float, seen: Rect2) -> void:
	var sim := g.sim
	var many := sim.orbs.size() + sim.gems.size() > ORBS_MANY
	var scale := 1 if many else 2
	var orb_img := Sprites.pick(Sprites.ITEMS, "養分")
	var glows: bool = Draw.Stage.live != null and Draw.Night.dark_now > 0.02
	for o in sim.orbs:
		if seen.has_point(o):
			if glows:
				g.stage.sheen(o, 22.0 * scale, ORB_GLOW * Draw.Night.dark_now)
			if not orb_img.is_empty():
				Sprites.put(g, orb_img, o, false, Color.WHITE, false, scale)
			else:
				g.draw_circle(o, 4 if many else 6, Color("8cff7a"))
	var gem_img := Sprites.pick(Sprites.ITEMS, "經驗")
	for gem in sim.gems:
		if seen.has_point(gem):
			if glows:
				g.stage.sheen(gem, 22.0 * scale, GEM_GLOW * Draw.Night.dark_now)
			if not gem_img.is_empty():
				Sprites.put(g, gem_img, gem, false, Color.WHITE, false, scale)
			else:
				g.draw_rect(Rect2(gem - Vector2(3, 3), Vector2(6, 6)) if many else Rect2(gem - Vector2(5, 5), Vector2(10, 10)), Color("6ee7ff"))


# 寶箱: 金色箱子, 底下一圈金光一明一暗, 旁邊有小亮點往上飄
static func chest(g: Game, at: Vector2, now: float) -> void:
	if at.distance_to(g.camera.position) > 1100 / g.camera.zoom.x:
		return
	var glow := 0.5 + 0.5 * sin(now * 5.0)
	var img := Sprites.pick(Sprites.ITEMS, "寶箱")
	if Draw.Stage.live == null:
		Units.oval(g, at, 34.0 + glow * 8.0, 34.0 + glow * 8.0, Color(1.0, 0.85, 0.3, 0.14 + 0.1 * glow))
	else:  # 2.5D: 金光平貼在箱子腳下的地上, 不動; 晚上另外有真的燈 (Draw.lamps)
		Units.oval(g, at + Vector2(0, 16), 34.0, 14.0, Color(1.0, 0.85, 0.3, 0.12))
		Units.oval(g, at + Vector2(0, 16), 24.0, 9.0, Color(1.0, 0.85, 0.3, 0.16))
	if Draw.Stage.live != null:
		g.stage.cast_img(img, Draw.box_of(img, at))
	else:
		Units.oval(g, at + Vector2(0, 18), 22.0, 7.0, Color(0, 0, 0, 0.3))
	for i in 2:
		var beat := now * 0.8 + i / 2.0
		var t := fmod(beat, 1.0)
		twinkle(g, at + Vector2(sin(i * 2.1 + floorf(beat) * 1.7) * 26.0, 6.0 - 40.0 * t), 5.0 * sin(t * PI), Color(1.0, 0.95, 0.6, sin(t * PI)))
	if not img.is_empty():
		Sprites.put(g, img, at + Vector2(0, roundf(-absf(sin(now * 5.0)) * 2.0)))
		return
	g.draw_rect(Rect2(at + Vector2(-18, -6), Vector2(36, 20)), Color("b8791f"))
	g.draw_rect(Rect2(at + Vector2(-20, -18), Vector2(40, 14)), Color("ffd45e"))
	g.draw_rect(Rect2(at + Vector2(-20, -18), Vector2(40, 32)), Color("5a3a12"), false, 2.0)
	g.draw_rect(Rect2(at + Vector2(-4, -8), Vector2(8, 8)), Color("fff3c4"))


# 地上道具: 各一個小圖示加名字, 上下浮動讓人注意到; 快消失時開始閃, 越接近消失閃越快
static func pickup(g: Game, item: Dictionary, now: float) -> void:
	var base: Vector2 = item.pos
	if base.distance_to(g.camera.position) > 1100 / g.camera.zoom.x:
		return
	var left: float = item.get("left", D.PICKUP_LIFE)
	var fade := 1.0
	if left < D.PICKUP_BLINK:
		var beat := 0.14 + 0.3 * left / D.PICKUP_BLINK  # 閃一次幾秒
		if fmod(now, beat) < beat * 0.4:
			fade = 0.2
	var p := base + Vector2(0, sin(now * 4.0 + base.x) * 4.0 - 6.0)
	var glow := 0.3 + 0.2 * sin(now * 6.0 + base.x)
	var img := Sprites.pick(Sprites.PICKUPS, item.kind)
	if Draw.Stage.live != null:
		if fade == 1.0:
			g.stage.cast_img(img, Draw.box_of(img, p), false, 0, base.y + 12.0 - Draw.box_of(img, p).end.y)
	else:
		Units.oval(g, base + Vector2(0, 12), 12.0, 4.2, Color(0, 0, 0, 0.3 * fade))
	if Draw.Stage.live == null:
		Units.oval(g, p, 18.0, 18.0, Color(1, 1, 1, glow * 0.5 * fade))
	Sprites.put(g, img, p, false, Color(1, 1, 1, fade))
	match item.kind if img.is_empty() else "":  # 有素材圖的上面畫過了, 沒有的畫色塊
		"烤肉":  # 紅色的肉加一根骨頭
			g.draw_line(p + Vector2(4, 4), p + Vector2(14, 12), Color(Color("f1e3c4"), fade), 4)
			g.draw_circle(p, 10, Color(Color("d9483b"), fade))
			g.draw_circle(p + Vector2(-3, -3), 4, Color(Color("ff8a6a"), fade))
		"磁石":  # 藍色的 U 形磁鐵
			g.draw_arc(p + Vector2(0, -2), 9, PI, TAU, 12, Color(Color("3f8cff"), fade), 6)
			g.draw_rect(Rect2(p + Vector2(-12, -2), Vector2(6, 8)), Color(Color("3f8cff"), fade))
			g.draw_rect(Rect2(p + Vector2(6, -2), Vector2(6, 8)), Color(Color("3f8cff"), fade))
			g.draw_rect(Rect2(p + Vector2(-12, 6), Vector2(6, 4)), Color(1, 1, 1, fade))
			g.draw_rect(Rect2(p + Vector2(6, 6), Vector2(6, 4)), Color(1, 1, 1, fade))
		"震波":  # 白黃色的星芒加一圈
			var star := PackedVector2Array()
			for i in 8:
				star.append(p + Vector2.from_angle(TAU * i / 8 - PI / 2) * (12.0 if i % 2 == 0 else 5.0))
			g.draw_colored_polygon(star, Color(Color("fff3a0"), fade))
			g.draw_arc(p, 14, 0, TAU, 20, Color(1, 1, 1, 0.9 * fade), 2)
		"沙漏":  # 紫色的兩個三角形
			g.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, -12), p + Vector2(9, -12), p]), Color(Color("b06cff"), fade))
			g.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, 12), p + Vector2(9, 12), p]), Color(Color("8a4be0"), fade))
			g.draw_line(p + Vector2(-11, -12), p + Vector2(11, -12), Color(Color("f1e3c4"), fade), 3)
			g.draw_line(p + Vector2(-11, 12), p + Vector2(11, 12), Color(Color("f1e3c4"), fade), 3)
	UI.outlined(g, base + Vector2(-40, 34), item.kind, UI.SMALL, Color(Color("f4ecd8"), fade), HORIZONTAL_ALIGNMENT_CENTER, 80)


const TIDE := Color("b06cff")  # 暗潮的紫
const TIDE_HOT := Color("f0d0ff")
const BET_PX := 2.0  # 一格 2 單位, 和素材圖一樣粗
static var pool: Texture2D  # 圈裡地上的紫光 (算一次存起來)


# D-056 提議中: 加碼的圖騰。備戰時地上一個紫圈 (就是要站進去的範圍), 站滿的進度沿著圈變亮;
# 圖騰頂上三格亮幾格就是加了幾級。入夜後只有加了碼才留著, 地上的圈收掉
static func totem(g: Game) -> void:
	var sim := g.sim
	var open := Bet.open(sim)
	if not open and not (sim.night and sim.bet > 0):
		return
	var at := Bet.spot(sim).round()
	if open:
		circle(g, at)
	var img := Sprites.pick(Sprites.BET_TOTEM, "圖騰")
	at = Sprites.snug(img, at)
	var done := totem_marks.bind(g, at, open)
	if img.is_empty():
		g.draw_rect(Rect2(at + Vector2(-10, -30), Vector2(20, 60)), Color("4a2a5e"))
		done.call()
		return
	Sprites.cast(g, img, at, false, Units.dark)
	Sprites.rim(g, img, at, false, TIDE, BET_PX)  # 一圈紫邊: 天黑時也看得出來
	Draw.tall["bet"] = [Sprites.foot(img, at), at, img, Color.WHITE, done]  # 和人、怪照腳底排前後


# D-061 提議中: 提早開打的圈。養分的綠色, 在巨獸前面的路上; 站著時從上面順時針亮起來, 上面寫現在開打可以拿多少養分
static func early(g: Game) -> void:
	var sim := g.sim
	if not Early.open(sim):
		return
	var at := Early.spot(sim).round()
	Units.oval(g, at, D.BET_REACH, D.BET_REACH, Color(UI.FOOD, 0.1))
	Draw.ring(g, at, D.BET_REACH, Color(UI.FOOD, 0.95), Color("ffffff"), sim.early_t / D.EARLY_TIME)
	var here := Bet.crowd(sim, at)
	var note := "等隊友進圈" if here[0] > 0 and here[0] < here[1] else "提早開打　養分 +%d" % Early.pay(sim)
	var w := ceilf(UI.font().get_string_size(TranslationServer.translate(note), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x / 4.0) * 4.0 + 12.0
	var box := Rect2(at + Vector2(-w / 2.0, -D.BET_REACH - 30.0), Vector2(w, 24))
	if Draw.Stage.live != null and Units.dark > 0.0:  # 備戰時天色已暗: 和血條一樣墊底、不變暗, 字才讀得到
		g.stage.shine(box)
	g.draw_rect(box, Color("14101c"))
	UI.outlined(g, box.position + Vector2(0, 18), note, UI.SMALL, UI.FOOD, HORIZONTAL_ALIGNMENT_CENTER, w)


static func circle(g: Game, at: Vector2) -> void:
	var r := D.BET_REACH
	if pool == null:
		var n := int(r)  # 直徑 2r, 一格 2 單位
		var pic := Image.create(n, n, false, Image.FORMAT_RGBA8)
		for y in n:
			for x in n:
				var far := (Vector2(x, y) + Vector2(0.5, 0.5) - Vector2(n, n) / 2.0).length() / (n / 2.0)
				if far < 1.0:
					pic.set_pixel(x, y, Color(TIDE, 0.5) if far > 1.0 - 4.0 / n else Color(TIDE, 0.12 + 0.2 * far * far))
		pool = Sprites.crisp(ImageTexture.create_from_image(pic))
	g.draw_texture_rect(pool, Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), false)
	var full := g.sim.bet_t / D.BET_TIME if g.sim.bet < D.BET_MAX else 1.0
	var steps := int(TAU * r / BET_PX)
	for i in int(steps * full):  # 從正上方順時針走一圈
		var p := at + Vector2.from_angle(TAU * i / steps - PI / 2.0) * (r - 3.0)
		g.draw_rect(Rect2((p / BET_PX).floor() * BET_PX - Vector2(BET_PX, BET_PX), Vector2(BET_PX, BET_PX) * 2.0), TIDE_HOT)


static func totem_marks(g: Game, at: Vector2, open: bool) -> void:
	var sim := g.sim
	for i in D.BET_MAX:
		var c := at + Vector2(-19 + i * 14, -48)
		g.draw_rect(Rect2(c, Vector2(10, 10)), Color("14101c"))
		g.draw_rect(Rect2(c + Vector2(2, 2), Vector2(6, 6)), TIDE_HOT if i < sim.bet else Color("4a3a5e"))
	var here := Bet.crowd(sim)
	var waiting := open and here[0] > 0 and here[0] < here[1] and sim.bet < D.BET_MAX
	UI.outlined(g, at + Vector2(-80, -56), "等隊友進圈" if waiting else "加碼 %d／%d" % [sim.bet, D.BET_MAX], UI.SMALL, TIDE_HOT, HORIZONTAL_ALIGNMENT_CENTER, 160)
