extends RefCounted
# 繪圖。view/sprites.gd 的對照表裡有圖的就畫素材圖, 沒有的 (或設定頁把素材圖關掉) 畫暫代的色塊

const FxDepth := preload("res://view/fx_depth.gd")
const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Game := preload("res://game.gd")
const UI := preload("res://view/ui.gd")
const Sprites := preload("res://view/sprites.gd")
const Resonance := preload("res://logic/resonance.gd")
const Npc := preload("res://logic/npc.gd")
const Ground := preload("res://view/ground.gd")
const Deck := preload("res://logic/deck.gd")
const Units := preload("res://view/units.gd")
const Wade := preload("res://view/wade.gd")
const Alive := preload("res://view/alive.gd")
const Camp := preload("res://view/camp.gd")
const Terrain := preload("res://logic/terrain.gd")
const Night := preload("res://view/night.gd")
const Beast := preload("res://view/beast.gd")
const Items := preload("res://view/items.gd")
const Weather := preload("res://view/weather.gd")
const Stage := preload("res://view/stage.gd")
const Cliff := preload("res://view/cliff.gd")
const Season := preload("res://view/season.gd")
const Enemies := preload("res://logic/enemies.gd")
# 顏色表放常數: 每隻怪每幀重建一次字典很花時間
const ENEMY_COLORS := {"空王": Color("6e6a86"), "竊食蟲": Color("8a8a96"), "爆囊蟲": Color("6ab04a"), "鐵殼蟲": Color("4a6a4a"), "爬行者": Color("6a3c8e"), "重甲": Color("3b2350"), "衝鋒者": Color("b0405a"), "吐酸者": Color("4f8a3a"), "分裂者": Color("c27ad6"), "自爆蟲": Color("ff6a3d"), "治療者": Color("5fd08a"), "角獸王": Color("8a2b2b"), "角獸": Color("a8553a"), "擄人怪": Color("d9c27a"), "飛蝠": Color("5a4a6e"), "鑽地蟲": Color("8a6a3e"), "攻城蟲": Color("7a7f5a"), "深淵母巢": Color("4a2a5e"), "酸霧女王": Color("5e8a2a")}
const TOWER_COLORS := {"箭塔": Color("d9d2c3"), "砲塔": Color("5c5f6b"), "冰霜塔": Color("8fd8ff"), "雷塔": Color("b98cff"), "毒霧塔": Color("7fbf4a"), "修補塔": Color("f2f2f2")}
const HERO_COLORS := {"獵人": Color("4aa3ff"), "鬥士": Color("e0a84e"), "術士": Color("b07ae0"), "工兵": Color("c9a06a")}


# 半徑 1 的圓 (和 draw_circle 一樣切 64 片)。怪的身體、影子、眼睛共用這一個, 用變形放大搬到位置上:
# draw_circle 每次都要重算 64 個點, 一隻怪 3～4 個圓, 是畫怪最花時間的地方
static var disc: ArrayMesh


static func make_disc() -> ArrayMesh:
	var points := PackedVector2Array()
	var corners := PackedInt32Array()
	for i in 65:
		points.append(Vector2.from_angle(i * TAU / 64))
	points.append(Vector2.ZERO)
	for i in 64:
		corners.append_array([i, i + 1, 65])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_INDEX] = corners
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


static func world(g: Game) -> void:
	if disc == null:
		disc = make_disc()
	var sim := g.sim
	var now := Time.get_ticks_msec() / 1000.0
	Sprites.on = g.settings.get("sprites", false)
	tall.clear()
	g.sim.walls.clear()
	verges.clear()
	Units.begin(now)
	Units.lamp = sim.beast
	Units.dark = Night.dark_now
	Stage.live = g.stage if Sprites.on and g.settings.get("view3d", false) else null  # 2.5D (view/stage.gd)
	Sprites.back = Stage.live != null
	if Stage.live == null and g.stage != null:
		g.stage.rest()
	if Stage.live != null:
		var views: Array[Vector2] = []
		for s in g.split.sights(g):
			views.append(s[1] + g.camera.offset)
		g.stage.begin(views, g.get_viewport_rect().size, g.camera.zoom.x)
	# 2 人分割畫面時世界還是只畫一次, 兩半各看各的: 「畫面外不畫」改看一台涵蓋兩半的假鏡頭 (view/split.gd), 畫完換回來
	var real := g.camera
	Alive.walk(g, now)
	for eye in g.split.grounds(g):
		g.camera = eye
		var part := g.get_viewport_rect().size / 2.0 / g.camera.zoom
		if Ground.draw(g):  # 草地、路、泥沼 (view/ground.gd); 有素材圖才放野外的裝飾
			decor(g, Rect2(g.camera.position - part, part * 2.0).grow(60.0))
	g.camera = g.split.eye(g)
	var half := g.get_viewport_rect().size / 2.0 / g.camera.zoom
	# 畫面外的不畫: seen 是鏡頭看得到的範圍 (含震動的位移) 再多留 40
	var seen := Rect2(g.camera.position + g.camera.offset - half, half * 2.0).grow(40.0)
	var small := seen.grow(8.0)  # 養分、經驗、酸液: 半徑都不到 8
	var eyes := Weather.views_of([real, g.split.cam] if g.split.active() else [real], g.get_viewport_rect().size)
	if Stage.live != null:
		g.stage.paint(g)  # 影子蓋在地面和小草上, 樹、車、人畫在影子上面
	Weather.drops(g, now, eyes, true, g.settings.calm)
	Alive.ground(g, now)
	Wade.ripples(g, now)
	Alive.flocks(g, now, seen, false)
	Items.crystals(g, now, seen)
	Items.falling()
	Alive.camp(g)
	if Stage.live != null:
		if Night.dark_now > 0.0:
			torches(g, now)
		for t: Array in tall.values():
			var fire: Array = FIRES.get(t[2].get("sheet", ""), [])
			var sheet: String = t[2].get("sheet", "")
			g.stage.cast_img(t[2], box_of(t[2], t[1]), false, 0, 0.0, false, FIRES.has(sheet), sheet.contains("tree"), wind(g, t, now))
			if not fire.is_empty() and Night.dark_now > 0.0:
				g.stage.flame(Vector2(t[1].x, t[0] - fire[0]), 40.0, FLAME)
				g.stage.lamp(Vector2(t[1].x, t[0] + 2.0), fire[0], fire[1], fire[2], FLAME)
		Cliff.show(g)
	g.fx.zones(g, now)  # 毒池
	Ground.fires(g, seen)  # 灰燼荒原的火裂縫噴火
	Items.totem(g)  # D-056 提議中
	Units.routes(g)  # 角獸王要衝的路線: 畫在地上, 戰車和怪會蓋在上面
	Items.early(g)  # D-061 提議中
	behind_wagon(g, seen)
	pressed(g)
	g.fx.draw_back(g, now)
	Beast.draw(g, now)  # 巨獸和背上的塔 (view/beast.gd)
	if Stage.live != null:
		in_front(g, sim.beast.y + Stage.Actor.wheel_foot(sim.wagon_lv), false)  # 長在輪子前面的草蓋在輪子上: 戰車才像站在草裡
	resonance(g, now)
	Items.orbs(g, now, small)
	for at in sim.chests:
		Items.chest(g, at, now)
	cries.clear()
	for site in sim.sites:  # D-029 提議中: 破屋、牢籠和救出來跟著走的人
		if seen.grow(120.0).has_point(site.pos):
			npc(g, site, now)
	for p in sim.pickups:
		Items.pickup(g, p, now)
	depth(g, now, seen)  # 怪、英雄、樹和建築照腳底排前後; 人被擋住時擋住的那一圈變半透明
	if Stage.live != null:
		g.stage.paint(g, true)  # 白天太陽照在樹、怪、人身上的明暗
	for b in sim.bolts:
		if small.has_point(b.pos):
			g.fx.acid(g, b.pos)
	Items.notes()
	for who in g.sim.party():  # 血條和頭上的 1P～4P (D-019 提議中) 最後畫: 人走到樹後面時也看得到 (身體在 depth 裡畫)
		g.sim.swap(who)
		if g.sim.down <= 0.0 and not Camp.seated():
			var low := lower(g)
			bar(g, g.sim.hero + Vector2(0, low - 46), 40, g.sim.hero_hp / g.sim.hero_max, Color("7dff6a"))
			if g.sim.party() > 1:
				UI.outlined(g, g.sim.hero + Vector2(-10, low - 54), "%dP" % (who + 1), UI.SMALL, PLAYER_COLORS[who])
		g.sim.swap(who)
	Alive.flocks(g, now, seen, true)
	Beast.fire_marks(g, now)
	fx(g)
	Weather.drops(g, now, eyes, false, g.settings.calm)
	Weather.flakes(g, now, eyes, g.settings.calm)
	Weather.both(g, sim, now, eyes, Night.dark_now)  # 灰燼、火星、沼澤的霧和螢光; 2 人分割時兩個畫面各自看到的範圍
	g.camera = real
	if Stage.live != null:
		if Night.dark_now > 0.0:
			lamps(g)
		g.stage.finish(Night.dark_now, 1.0 - clampf(sim.clock / D.DAY_LEN, 0.0, 1.0) if not sim.night else 1.0, 1.0 - 0.6 * Weather.grey, Night.Skies.moon(sim))
		Night.place(g)
	Stage.live = null


# 夜裡的燈 (2.5D; 沒開時照 view/night.gd 原本的光圈)。這裡只決定哪裡有燈, 怎麼照由 view/stage.gd 的 GLOW 管。
# 都不閃 (凱昀 12/15), 會動的只有火焰的圖
static func torch(now: float, k: int) -> Dictionary:
	var img := Sprites.pick({"火把": {"sheet": "torch", "frame": Vector2i(16, 48), "frames": 6, "scale": 1, "offset": Vector2(0, -24)}}, "火把")
	return img if img.is_empty() else img.merged({"f": floori(now * 9.0) + k * 2})  # f: 火焰現在是第幾格


# 火把上面飛起來的火星: 一格一格的小點, 越高越紅、越淡
static func embers(g: Game, at: Vector2, now: float, k: int) -> void:
	for i in 4:
		var t := fposmod(now * 0.55 + i * 0.25 + k * 0.37, 1.0)
		var turn := floorf(now * 0.55 + i * 0.25 + k * 0.37)
		var p := at + Vector2(sin(turn * 5.3 + i * 2.1 + t * 3.0) * (3.0 + 9.0 * t), -44.0 * t)
		g.draw_rect(Rect2(p.snapped(Vector2(2, 2)), Vector2(2, 2)), Color(1.0, 0.85 - 0.6 * t, 0.4 - 0.3 * t, 1.0 - t * t))


const FLAME := Color(1.0, 0.58, 0.25)
const FIRES := {"torch": [], "v2_torch_stand": [36.0, 230.0, 0.95], "v2_campfire_lit": [22.0, 270.0, 1.0], "camp_fire": [22.0, 270.0, 1.0], "v2_brazier": [34.0, 230.0, 0.95], "v2_lantern_post": [30.0, 190.0, 0.8], "v2_candles": [14.0, 120.0, 0.7]}  # 野外自己有火的東西: 火離地多高、照多遠、多亮
static var camp := Vector2.INF  # 今晚在哪裡停車插火把


static func torches(g: Game, now: float) -> void:
	var sim := g.sim
	if sim.night:
		camp = sim.beast.round()
	elif Night.dark_now <= 0.02 or not sim.night and sim.clock < D.DAY_LEN / 2.0:
		camp = Vector2.INF
	if camp == Vector2.INF:
		return
	var lit := clampf((D.NIGHT_LEN - sim.clock) / 1.0, 0.0, 1.0) if sim.night else 1.0  # 入夜後一秒內點起來
	var body: Rect2 = D.WAGON_BODY[sim.wagon_lv]
	var spots: Array[Vector2] = [Vector2(body.position.x - 34.0, 150.0), Vector2(270.0, 158.0), Vector2(590.0, 96.0), Vector2(body.get_center().x, -132.0)]
	for i in spots.size():
		var at := camp + spots[i]
		var img := torch(now, i)
		if img.is_empty() or Ground.in_water(at, 6.0):
			continue
		at = Sprites.snug(img, at)
		tall["torch%d" % i] = [at.y, at, img, Color.WHITE, embers.bind(g, at + Vector2(0, -44), now, i)]
		g.stage.flame(at + Vector2(0, -38), 46.0, FLAME)
		g.stage.lamp(at + Vector2(0, 2), 124.0, 420.0, 2.0 * lit, FLAME, i < 2, false, 38.0)  # 光源比火焰、比怪高很多: 怪貼著火把走過時, 影子才不會拉成一大塊蓋掉半邊地


static func lamps(g: Game) -> void:
	var sim := g.sim
	var body: Rect2 = D.WAGON_BODY[sim.wagon_lv]
	for x: float in [body.position.x + 2.0, body.end.x - 10.0]:  # 前面兩根角柱上的火把 (view/beast.gd 畫)
		g.stage.lamp(sim.beast + Vector2(x, 108.0 - D.WAGON_TRIM[sim.wagon_lv]), 150.0, 350.0, 1.3, FLAME, false, true)
	for spot: Vector2 in [Vector2(253, 124.0 - D.WAGON_TRIM[sim.wagon_lv]), Vector2(253, 20)].slice(0, 2 if sim.wagon_lv > 0 else 1):  # 車頭的油燈 (模型上有)
		g.stage.lamp(sim.beast + spot, 80.0, 150.0, 0.8, Color(1.0, 0.78, 0.5))
		g.stage.flame(sim.beast + spot + Vector2(0, -80), 26.0, FLAME)
	for it: Array in Stage.Actor.LANTERNS.get(Stage.Actor.animal, []):  # 巨獸身上掛的燈籠
		if it[2] > 0.0:
			g.stage.lamp(sim.beast + Vector2(it[0], 132.0), 100.0, 165.0, it[2], Color(1.0, 0.78, 0.5))
		var sway := sin(g.stage.actor.pace * TAU * 2.0 + it[4]) * 8.0 if it.size() > 4 and g.stage.actor.pace >= 0.0 else 0.0
		g.stage.flame(sim.beast + Vector2(it[0] + sway, it[1] + g.stage.actor.down * it[3]), it[5] if it.size() > 5 else 24.0, FLAME)
	for who in sim.party():
		sim.swap(who)
		if sim.down <= 0.0:  # 手上的提燈: 在身體前面一點, 自己的臉才照得到
			var low := lower(g)
			g.stage.lamp(sim.hero + Vector2(-14.0 if (g.face_left if who == 0 else g.mate_face[who - 1]) else 14.0, HERO_FEET + 10.0 + low), 96.0 + Stage.Actor.deck(sim) - low, 285.0, 1.25, Color(1.0, 0.80, 0.52), true, false, 20.0)
		sim.swap(who)
	var vent: String = Terrain.vent_state(sim) if not sim.vents.is_empty() else ""
	for v: Vector2 in sim.vents:
		g.stage.lamp(v, 40.0 if vent == "on" else 10.0, D.VENT_REACH * (4.4 if vent == "on" else 2.2), 2.6 if vent == "on" else 0.75 if vent == "warn" else 0.45, Night.VENT_TINT)
	for at in sim.chests:  # 寶箱和掉落的道具晚上也要一眼看到
		g.stage.lamp(at + Vector2(0, 26), 20.0, 120.0, 0.85, CHEST_LIGHT)
	for item in sim.pickups:
		g.stage.lamp(item.pos + Vector2(0, 24), 18.0, 80.0, 0.8, PICKUP_LIGHT)
	for p: Vector2 in Units.route_lights(sim):  # 角獸王要衝的路線: 暗處也看得到
		g.stage.lamp(p, 20.0, 130.0, 0.9, Units.ROUTE)
	for z in sim.zones:  # 毒池自己發綠光, 快消失時跟著淡掉
		g.stage.lamp(z.pos, 24.0, z.r * 2.4, 0.65 * minf(z.t, 1.0), POISON_LIGHT)
	for c in sim.crystals:  # 四個人分散時一次看得到幾十簇: 放在寶箱、道具、毒池後面, 名額滿了少的是水晶
		if not c.has("kind"):
			g.stage.lamp(c.pos + Vector2(0, 20), 16.0, 95.0, 0.62, Night.CRYSTAL_TINT)
	for f: Array in Night.flashes_of(g.fx).slice(0, Night.FLASHES):  # 閃光放最後: 燈的名額滿了, 少的是閃光, 不是火裂縫
		g.stage.lamp(f[0], 26.0, f[1] * 1.5, f[2] * 1.3, f[3])
	for s in g.fx.flying if not g.settings.calm else []:  # 飛在半空的箭、砲彈、冰: 一小圈光跟著走 (設定「減少閃光」時沒有)
		var tint: Color = SHOT_LIGHT.get(s.tag, Color(1.0, 0.86, 0.62))
		g.stage.lamp(s.from.lerp(s.to, clampf(s.age / s.life, 0.0, 1.0)) + Vector2(0, 14), 14.0, 90.0, 0.8, tint)


const CHEST_LIGHT := Color(1.0, 0.82, 0.4)
const POISON_LIGHT := Color(0.5, 1.0, 0.35)
const PICKUP_LIGHT := Color(1.0, 0.95, 0.85)
const SHOT_LIGHT := {"冰霜塔": Color(0.45, 0.78, 1.0), "毒霧塔": Color(0.55, 1.0, 0.4), "雷塔": Color(0.55, 0.7, 1.0), "砲塔": Color(1.0, 0.6, 0.28)}


# 圖在畫面上佔的方框
static func box_of(img: Dictionary, at: Vector2) -> Rect2:
	var size := Sprites.dims(img)
	return Rect2((at + img.get("offset", Vector2.ZERO)).round() - (size / 2.0).round(), size)


# 戰車後面、和戰車疊在一起的高東西 (路邊可以砍的樹) 先畫, 不然會蓋到戰車上 (英雄站在車上蓋塔, 戰車不和人排前後)
static var early := {}  # 已經先畫的怪
static func behind_wagon(g: Game, seen: Rect2) -> void:
	var sim := g.sim
	var wagon: Rect2 = D.WAGON_BODY[sim.wagon_lv].grow_individual(0, 110, 0, 0).merge(D.CART_BODY)  # 往上多算塔和巨獸的高度
	wagon.position += sim.beast
	for k in tall.keys():
		var t: Array = tall[k]
		if t[0] < wagon.end.y and box_of(t[2], t[1]).intersects(wagon):
			put_tall(g, t, [])
			tall.erase(k)
	early.clear()
	for e in [] if Camp.seated() else sim.enemies:  # 站在車後面的怪: 腳被後面的欄杆擋住 (再靠近就照舊畫在上面, 不然小隻的整隻看不到)
		var foot := Vector2(e.pos.x, Units.feet_y(e))
		if e.climb == 0 and foot.y < sim.beast.y + D.WAGON_BODY[sim.wagon_lv].position.y - 8.0 and wagon.has_point(foot):
			early[e] = true
			Units.enemy(g, e, seen)


# 怪、英雄 (和隊友)、樹、建築照腳底由上往下畫: 腳底在上面的先畫, 被下面的蓋住。
# 怪很多: 沒有站在任何高東西旁邊的怪照原本一次畫完 (和樹沒有前後問題), 只有樹旁邊的才拿出來一起排
static func depth(g: Game, now: float, seen: Rect2) -> void:
	var sim := g.sim
	var cells := {}  # 格子 -> 這一格裡有高東西
	var mark := func(r: Rect2) -> void:
		r = r.grow(48.0)  # 怪的中心在樹的方框外, 圖還是會疊到樹腳
		for cx in range(floori(r.position.x / NEAR_CELL), floori(r.end.x / NEAR_CELL) + 1):
			for cy in range(floori(r.position.y / NEAR_CELL), floori(r.end.y / NEAR_CELL) + 1):
				cells[Vector2i(cx, cy)] = true
	var order: Array = []  # [腳底的 y, 種類 (0 高東西、1 怪、2 英雄), 東西]
	for t: Array in tall.values():
		var r := box_of(t[2], t[1])
		if not r.intersects(seen):
			continue
		order.append([t[0], 0, t])
		mark.call(r)
	if Stage.live != null:  # 猛獁也是高東西: 走在牠前面的怪不能被牠蓋住
		mark.call(g.stage.actor.beast_box())
		for box: Array in g.stage.actor.tail_boxes(sim):
			order.append([box[0], 5, box[1]])
			mark.call(box[1])
	var later := early.duplicate()
	for row: int in FxDepth.rows:
		order.append([row * FxDepth.ROW + FxDepth.ROW, 4, FxDepth.rows[row]])
	for e in [] if Camp.seated() else sim.enemies:  # 扎營時怪不在旁邊
		if not early.has(e) and cells.has(Vector2i((e.pos / NEAR_CELL).floor())):
			later[e] = true
			order.append([Units.feet_y(e), 1, e])
	for d: Array in [] if Camp.seated() else g.fx.doomed:  # 炸彈還沒落地, 怪先站著
		order.append([Units.feet_y(d[1]), 1, d[1]])
	if not Camp.seated():
		Units.enemies(g, seen, later)
	for who in sim.party():
		var at: Vector2 = sim.hero if who == 0 else sim.mates[who - 1].hero
		var up := Stage.live != null and Deck.on_beast(at + Deck.FEET - sim.beast)
		order.append([sim.beast.y + Stage.Actor.GROUND + Stage.Actor.FEET + 0.5 if up else at.y + HERO_FEET, 2, who])
	if Stage.live != null:
		order.append([sim.beast.y + Stage.Actor.GROUND + Stage.Actor.FEET, 3, null])
	order.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or a[0] == b[0] and a[1] < b[1])
	var drawn: Array[Vector2] = []  # 已經畫好的英雄 (被後面才畫的高東西擋住時要挖一圈)
	var face := g.face_left
	for o: Array in order:
		match o[1]:
			0:
				var t: Array = o[2]
				put_tall(g, t, holes_for(box_of(t[2], t[1]), drawn), wind(g, t, now) if Stage.live != null else 0.0)
			1:
				Units.enemy(g, o[2], seen)
			2:
				var who: int = o[2]
				if who > 0:
					g.face_left = g.mate_face[who - 1]
					sim.swap(who)
				Units.hero_n = who  # 照前後順序畫, 不是照 1P、2P 的順序: 告訴它現在畫的是第幾位 (各自的走路步伐)
				var low := lower(g)
				Units.hero_up = Stage.Actor.deck(sim) - low  # 挪動之前先算: 挪過就不在平台的範圍裡了
				sim.hero.y += low
				hero(g, now)
				sim.hero.y -= low
				if sim.down <= 0.0:
					drawn.append(sim.hero + Vector2(0, low))
				if who > 0:
					sim.swap(who)
					g.face_left = face
			4:  # 這一排的特效 (view/fx_depth.gd)
				FxDepth.draw(g.fx, g, o[2])
			5:  # 車尾的箱子
				var act: Stage.Actor = g.stage.actor
				punch(g, act.sheet, Rect2((o[2].position - act.corner) / 2.0, o[2].size / 2.0), o[2], Color.WHITE, holes_for(o[2], drawn))
			3:  # 拉車的猛獁
				var actor: Stage.Actor = g.stage.actor
				var r := actor.beast_box()
				punch(g, actor.sheet, Rect2((r.position - actor.corner) / 2.0, r.size / 2.0), r, Color.WHITE, holes_for(r, drawn))
				FxDepth.shine(g.fx, g, false)
				in_front(g, o[0], true)
				Beast.pack(g, now)
				var hid := Rect2(BEHIND_BEAST.position + sim.beast, BEHIND_BEAST.size)
				for e in sim.enemies:  # 走到猛獁後面的怪: 透出淡淡的紅影, 才知道那裡有怪; 快爆的閃光、精英的血條、偷走的養分照樣看得到
					if BEHIND_BEAST.has_point(e.pos - sim.beast) and Units.feet_y(e) < o[0] and not Enemies.burrowed(sim, e):
						Units.ghost = true
						Units.enemy(g, e, hid)
						Units.ghost = false
				Items.orbs(g, now, hid)  # 掉在猛獁後面的東西再畫一次, 不然看不到、不會去撿
				for at in sim.chests:
					if hid.has_point(at):
						Items.chest(g, at, now)
				for p in sim.pickups:
					if hid.has_point(p.pos):
						Items.pickup(g, p, now)


# 現在這位英雄在巨獸背上時, 畫的位置要往下多少: 巨獸趴下跟著往下, 站在前面的高台往上 (負的)。跳下去時慢慢變回 0
static func lower(g: Game) -> float:
	var sim := g.sim
	var jump := sim.air > 0.0
	if Stage.live == null or not (Deck.SADDLE.has_point(sim.air_from) if jump else Deck.on_beast(sim.hero + Deck.FEET - sim.beast)):
		return 0.0
	var part := sim.air / D.JUMP_TIME if jump else 1.0
	return roundf(g.stage.actor.down * minf(1.0, Deck.height(sim) * Deck.HIGH / Deck.SADDLE_HIGH) - Stage.Actor.lift(sim.air_from.x if jump else sim.hero.x - sim.beast.x) * part)


# 已經畫好的英雄裡, 哪些被這個方框 (後畫的高東西) 擋到: 回傳每一位要挖洞的圓心
static func holes_for(r: Rect2, heroes: Array[Vector2]) -> Array[Vector2]:
	var holes: Array[Vector2] = []
	for p in heroes:
		if r.intersects(Rect2(p + HERO_BOX.position, HERO_BOX.size)):
			holes.append(p + Vector2(0, HERO_BOX.position.y + HERO_BOX.size.y / 2.0))
	return holes


# 畫一個高東西; holes: 被它擋住的英雄在哪裡, 每個英雄周圍挖一圈半透明 (一排一排照圖的像素畫, 圈的邊是一格一格的像素)
static func put_tall(g: Game, t: Array, holes: Array[Vector2], lean := 0.0) -> void:
	if lean < 1.0:
		see_through(g, t[2], t[1], t[3], holes)
	else:
		put_leaning(g, t, holes, lean)
	var after: Callable = t[4]
	if after.is_valid():
		after.call()


# 2.5D: 一陣風從左往右吹過, 樹冠往右推一兩格再回來; 樹幹不動。回傳最上面推幾格 (打光的板子用同一個數, view/stage.gd 的 sway)
static func wind(g: Game, t: Array, now: float) -> float:
	var sheet: String = t[2].get("sheet", "")
	if not sheet.contains("tree") or sheet.contains("stump") or g.settings.calm:
		return 0.0
	var beat := fposmod(now * 0.11 - t[1].x * 0.00035 - t[1].y * 0.0001, 1.0) / 0.3  # 九秒一陣, 每陣不到三秒, 其他時候不動
	return sin(beat * PI) * clampf(Sprites.region(t[2]).size.y / 55.0, 1.2, 2.4) if beat < 1.0 else 0.0


static func put_leaning(g: Game, t: Array, holes: Array[Vector2], lean: float) -> void:
	var img: Dictionary = t[2]
	var tex: Texture2D = Sprites.textures[img.sheet]
	var src := Sprites.region(img)
	var r := box_of(img, t[1])
	var k := r.size / src.size
	var tint: Color = t[3] * img.get("tint", Color.WHITE)
	var rows := src.size.y - Stage.blank(img)
	var y := 0.0
	for s in range(floori((lean + 1.0) / 2.0) * 2, -1, -2):  # 推 s 的那幾排一起畫: 一次推 2, 從偶數排切開, 才不會推到半格
		var end := src.size.y if s == 0 else clampf(roundf(rows * (1.0 - (s - 1.0) / lean) / 2.0) * 2.0, y, rows)
		if end > y:
			var from := Rect2(src.position + Vector2(0, y), Vector2(src.size.x, end - y))
			var to := Rect2(r.position + Vector2(s, y) * k, from.size * k)
			if holes.is_empty():
				g.draw_texture_rect_region(tex, to, from, tint)
			else:
				punch(g, tex, from, to, tint, holes)
		y = end


static func see_through(g: Game, img: Dictionary, at: Vector2, tint: Color, holes: Array[Vector2]) -> void:
	if holes.is_empty() or img.is_empty() or not Sprites.textures.has(img.sheet):
		Sprites.put(g, img, at, false, tint)
		return
	punch(g, Sprites.textures[img.sheet], Sprites.region(img), box_of(img, at), tint * img.get("tint", Color.WHITE), holes)


# 把圖的 src 那一塊畫在 r, 每個洞周圍一圈半透明
static func punch(g: Game, tex: Texture2D, src: Rect2, r: Rect2, color: Color, holes: Array[Vector2]) -> void:
	var k := r.size / src.size  # 圖的一格在畫面上多大
	var faint := Color(color, color.a * SEE_THROUGH)
	var w := int(src.size.x)
	var rows := int(src.size.y)
	var y := 0
	while y < rows:
		var mid := r.position.y + (y + 0.5) * k.y
		var cuts: Array = []
		for h in holes:
			var dy := mid - h.y
			if absf(dy) < HOLE_R:
				var half := sqrt(HOLE_R * HOLE_R - dy * dy)
				cuts.append([clampi(roundi((h.x - half - r.position.x) / k.x), 0, w), clampi(roundi((h.x + half - r.position.x) / k.x), 0, w)])
		if cuts.is_empty():  # 這一排沒有挖到: 往下連著幾排沒挖到的一起畫
			var end := y + 1
			while end < rows and not holes.any(func(h: Vector2) -> bool: return absf(r.position.y + (end + 0.5) * k.y - h.y) < HOLE_R):
				end += 1
			g.draw_texture_rect_region(tex, Rect2(r.position.x, r.position.y + y * k.y, r.size.x, (end - y) * k.y), Rect2(src.position.x, src.position.y + y, w, end - y), color)
			y = end
			continue
		cuts.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		var x := 0
		for c: Array in cuts:
			var from: int = maxi(c[0], x)
			if from > x:
				g.draw_texture_rect_region(tex, Rect2(r.position.x + x * k.x, r.position.y + y * k.y, (from - x) * k.x, k.y), Rect2(src.position.x + x, src.position.y + y, from - x, 1), color)
			if c[1] > from:
				g.draw_texture_rect_region(tex, Rect2(r.position.x + from * k.x, r.position.y + y * k.y, (c[1] - from) * k.x, k.y), Rect2(src.position.x + from, src.position.y + y, c[1] - from, 1), faint)
			x = maxi(x, c[1])
		if x < w:
			g.draw_texture_rect_region(tex, Rect2(r.position.x + x * k.x, r.position.y + y * k.y, (w - x) * k.x, k.y), Rect2(src.position.x + x, src.position.y + y, w - x, 1), color)
		y += 1


static var cries: Array[Vector2] = []  # 這一幀誰在喊救命, 字畫在哪


# 「救命！」在夜色上面再畫一次, 晚上才看得到 (game.gd 的 sparks); 2 人分割畫面時各照自己的鏡頭
static func over_night(g: Game, dark: float) -> void:
	if not g.started or g.town.visible or dark <= 0.02:
		return
	var z: float = g.split.zoom() if g.split.active() else g.get_viewport().get_canvas_transform().get_scale().x
	for who in 2 if g.split.active() else 1:
		for at in cries:
			if g.split.sees(g, at + Vector2(40, 0), who):  # 字的正中間在這一側
				g.sparks.draw_set_transform(g.split.to_screen(g, at, who), 0.0, Vector2(z, z))
				UI.outlined(g.sparks, Vector2.ZERO, "救命！", UI.SMALL, Color(Color("7fe0ff"), dark), HORIZONTAL_ALIGNMENT_CENTER, 80)
	g.sparks.draw_set_transform_matrix(Transform2D.IDENTITY)


# D-029 提議中: 野外的破屋 (遊民、獵戶) 和牢籠 (士兵、老兵)。還關著時畫屋子或籠子和救援進度圈, 救出來後只畫人跟著走
static func npc(g: Game, t: Dictionary, now: float) -> void:
	var at: Vector2 = t.pos
	if Sprites.ODD_SITES.has(t.kind):
		odd_site(g, t)
		return
	var who := Sprites.pick(Sprites.PEOPLE, t.who if Sprites.PEOPLE.has(t.who) else "國民")
	if t.state == "follow":
		var under := Wade.sink(g, "npc%d" % Units.npc_n, at + Vector2(0, 16), Wade.HERO, now, Units.frame_dt)
		if under <= 0.0:
			Units.oval(g, at + Vector2(0, 16), 12.0, 4.0, Color(0, 0, 0, 0.3))
		if not who.is_empty():  # 凱昀 12/15: 跟著走時照走過的距離換走路的格子、一步一跳 (原本只有第一格上下抖 1 像素); 八格版一步換兩格
			var walk := Units.walked_by("npc%d" % Units.npc_n, at, Units.npc_n * 40.0)
			Units.npc_n += 1
			var step: float = walk[0] * 0.052
			if under > 0.0:  # 踩在水裡: 只畫水面以上
				var r := box_of(who, at)
				var f := floori(step / PI * who.get("frames", 4) / 2.0) if walk[1] else 0
				var show := 1.0 - under / r.size.y
				if Stage.live != null:
					g.stage.cast_img(who, Rect2(r.position + Vector2(0, under), r.size * Vector2(1, show)), false, f, 0.0, false, false, false, 0.0, show)
				Units.stamp(g, who, Vector2(r.get_center().x, r.end.y), r.size.x, r.size.y, false, Color.WHITE, false, show, f)
				Wade.line(g, Vector2(r.get_center().x, r.end.y), 24.0)
			elif Stage.live != null:
				g.stage.cast_img(who, box_of(who, at), false, floori(step / PI * who.get("frames", 4) / 2.0) if walk[1] else 0)
			if under <= 0.0:
				Sprites.put(g, who, at + Vector2(0, -roundf(absf(sin(step)) * 2.0) if walk[1] else 0.0), false, Color.WHITE, false, 0, floori(step / PI * who.get("frames", 4) / 2.0) if walk[1] else 0)
		else:
			g.draw_circle(at, 10, Color("7fe0ff"))
		UI.outlined(g, at + Vector2(-40, -26), t.who, UI.SMALL, Color("7fe0ff"), HORIZONTAL_ALIGNMENT_CENTER, 80)
		return
	if t.kind == "破屋":
		var ruin := Sprites.pick({"破屋": Sprites.RUIN_V2}, "破屋")
		if not ruin.is_empty():
			at = Sprites.snug(ruin, at)
			g.sim.walls["破屋%d" % at.x] = base(ruin, at)
			Sprites.put(g, ruin, at)
			if Stage.live != null:
				g.stage.cast_img(ruin, box_of(ruin, at))
		elif Sprites.sheet("town") != null:
			for part: Array in Sprites.RUIN:
				Sprites.put(g, {"sheet": "town", "cell": part[0], "scale": 3}, at + part[1], false, Sprites.RUIN_TINT)
			Sprites.put(g, Sprites.RUIN_DEBRIS, at + Vector2(62, 18))
		else:
			g.draw_rect(Rect2(at + Vector2(-48, -60), Vector2(96, 84)), Color("6b5a48"))
			g.draw_rect(Rect2(at + Vector2(6, -14), Vector2(26, 38)), Color("2a2026"))
	else:
		var cage := Sprites.pick(Sprites.PEOPLE, "籠子")
		if not who.is_empty():
			var inside := Sprites.snug(who, at - Vector2(0, 6.0 if Stage.live != null else 0.0))  # 站在鐵柵後面一點: 兩片板子貼在一起, 光會一點一點地閃
			if Stage.live != null:
				g.stage.cast_img(who, box_of(who, inside))
			Sprites.put(g, who, inside)
		if not cage.is_empty():
			at = Sprites.snug(cage, at)
			g.sim.walls["牢籠%d" % at.x] = base(cage, at)
			Sprites.put(g, cage, at, false, Color(1, 1, 1, 0.6))  # 半透明: 看得到籠子裡的人
			if Stage.live != null:
				g.stage.cast_img(cage, box_of(cage, at))
		else:
			for x in [-16, -6, 6, 16]:
				g.draw_line(at + Vector2(x, -22), at + Vector2(x, 24), Color("8a7a66"), 3.0)
		cries.append(at + Vector2(-40, -40 - 3.0 * sin(now * 4.0)))
		UI.outlined(g, cries[-1], "救命！", UI.SMALL, Color("7fe0ff"), HORIZONTAL_ALIGNMENT_CENTER, 80)
	if t.t > 0.0:
		g.fx.arc(g, at, 40, -PI / 2, -PI / 2 + TAU * t.t / D.FREE_TIME, Color("7fe0ff"), 4.0)


# D-058 提議中: 神龕 (淡青色的圈, 站著時從上面順時針一格一格亮起來) 和破石像 (暗紅色的圈 = 危險); 走近時寫會拿到什麼。用過的變暗、沒有圈
const ODD_SEE := 260.0  # 多近才寫字
static var rings := {}  # 半徑 -> 圈上的每一格 (一格 2 單位), 照順時針排


static func ring(g: Game, at: Vector2, r: float, dim: Color, lit := dim, part := 0.0) -> void:
	if not rings.has(r):
		var cells := []
		var n := ceili(r / 2.0)
		for y in range(-n, n):
			for x in range(-n, n):
				var p := Vector2(x * 2 + 1, y * 2 + 1)
				if absf(p.length() - r + 1.5) <= 1.5:
					cells.append(p)
		cells.sort_custom(func(a: Vector2, b: Vector2) -> bool: return fposmod(a.angle() + PI / 2, TAU) < fposmod(b.angle() + PI / 2, TAU))
		rings[r] = cells
	var from := at.round() - Vector2.ONE
	for i in rings[r].size():
		g.draw_rect(Rect2(from + rings[r][i], Vector2(2, 2)), lit if i < part * rings[r].size() else dim)


static func odd_site(g: Game, t: Dictionary) -> void:
	var at: Vector2 = t.pos
	var shrine: bool = t.kind == "神龕"
	var color := Color("8fd8c8") if shrine else Color("b8322c")
	var reach := D.SHRINE_REACH if shrine else D.STATUE_REACH
	if t.state == "closed":
		Units.oval(g, at, reach, reach, Color(color, 0.1))
		ring(g, at, reach, Color(color, 0.6), Color("e8fff6"), t.t / D.SHRINE_TIME)
	var tint: Color = {"closed": Color.WHITE if shrine else Color(1.0, 0.8, 0.76), "awake": Color(1.0, 0.5, 0.45), "done": Color(0.6, 0.6, 0.66)}[t.state]
	var img := Sprites.pick(Sprites.ODD_SITES, t.kind)
	if img.is_empty():
		g.draw_rect(Rect2(at + Vector2(-14, -44), Vector2(28, 44)), Color("8a8478") * tint)
	else:
		at = Sprites.snug(img, at)
		g.sim.walls["%s%d" % [t.kind, at.x]] = base(img, at, 40.0)  # 破石像要碰得到 (D.STATUE_REACH)
		if Stage.live != null:
			g.stage.cast_img(img, box_of(img, at))
		else:
			Sprites.cast(g, img, at, false, Units.dark)
		tall["site%d" % roundi(at.x)] = [at.y, at, img, tint, Callable()]  # 和人、怪照腳底排前後
	if t.state == "closed" and Npc.closest(g.sim, at).distance_to(at) < ODD_SEE:
		UI.outlined(g, at + Vector2(-120, -68 if shrine else -58), D.SHRINE_BOONS[t.boon].note if shrine else "危險！碰到會醒來", UI.SMALL, Color("b8f0e2") if shrine else Color("ff7a66"), HORIZONTAL_ALIGNMENT_CENTER, 240)


# 野外的灌木和小芽 (只是畫面): 每一格照位置決定放不放、放哪一個, 巨獸走的路上和泥沼裡不放。
# 畫得淡、偏草地的顏色: 它們是背景, 不能和可以敲的樹、石頭、晶簇搶
# 凱昀 12/12: 東西不要疊在一起、大東西的影子要蓋在前面的小草上 ->
# 先全部收集 (先放的優先: 建築 > 地標 > 樹 > 裝飾 > 草, 和已經放的重疊就不放), 再分兩層畫:
# 小的 (草、裝飾) 和它們的影子先畫, 大的 (樹、地標、建築) 的影子再蓋上去 (影子裡的草會變暗), 最後大的照腳底由上往下畫
static var smalls: Array = []  # [腳底的 y, 位置, 圖, 顏色, 種類]
static var bigs: Array = []
static var tall := {}  # 這一幀要和人、怪照腳底排前後的高東西 (樹、建築、路邊可以砍的樹): 名字 -> [腳底的 y, 位置, 圖, 顏色, 畫完圖之後再畫的東西 (血條、字)]
const BEHIND_BEAST := Rect2(286, -120, 300, 224)  # 猛獁擋住的那一塊 (相對巨獸位置)
const SEE_THROUGH := 0.3  # 人被樹、建築擋住時, 擋住的那一圈剩幾成不透明
const HOLE_R := 30.0  # 那一圈多大 (半徑)
const HERO_BOX := Rect2(-16, -30, 32, 48)  # 英雄的圖大約佔哪裡 (相對英雄的位置): 和這一塊重疊才算被擋住
const HERO_FEET := 16.0  # 英雄腳底在位置下面多少 (和腳下的記號同一處)
const NEAR_CELL := 128.0  # 找「站在樹旁邊的怪」用的格子
static var taken := {}  # 格子 -> 這一格裡已經放的東西的範圍
const SPOT_CELL := 64
enum { FLAT, ITEM, TREE, EDGE }  # EDGE: 路邊的草 (verge)。 FLAT: 舊素材的裝飾, 沒有影子; TREE: 森林的樹 (腳下淡影 + 小草)


static func spot(img: Dictionary, at: Vector2) -> Rect2:
	var size := Sprites.dims(img)
	# shortcut: 用圖的方框縮一點當作東西的範圍 (圖四周的透明邊不算), 要更準再改用不透明像素的範圍
	return Rect2(at + img.get("offset", Vector2.ZERO) - size / 2.0, size).grow(-minf(size.x, size.y) * 0.08)


# room、take 每幀要問幾百次: 直接走 r 蓋到的格子, 不另外排出一串格子再走, 少建很多陣列
static func room(r: Rect2) -> bool:
	for cy in range(floori(r.position.y / SPOT_CELL), floori(r.end.y / SPOT_CELL) + 1):
		for cx in range(floori(r.position.x / SPOT_CELL), floori(r.end.x / SPOT_CELL) + 1):
			var here: Variant = taken.get(Vector2i(cx, cy))
			if here != null:
				for o: Rect2 in here:
					if o.intersects(r):
						return false
	return true


static func take(r: Rect2) -> void:
	for cy in range(floori(r.position.y / SPOT_CELL), floori(r.end.y / SPOT_CELL) + 1):
		for cx in range(floori(r.position.x / SPOT_CELL), floori(r.end.x / SPOT_CELL) + 1):
			var c := Vector2i(cx, cy)
			if not taken.has(c):
				taken[c] = []
			taken[c].append(r)


# 放得下就收進 smalls 或 bigs (圖是空的不收)
static func add(list: Array, img: Dictionary, at: Vector2, tint := Color.WHITE, kind := ITEM) -> void:
	if img.is_empty():
		return
	at = Sprites.snug(img, at)
	var r := spot(img, at)
	if not room(r):
		return
	take(r)
	list.append(stand(g_now, Sprites.foot(img, at), at, img) if kind == TREE else [Sprites.foot(img, at), at, img, tint, kind])


# 森林的樹 (凱昀 12/15 提議中: 都能砍): 記進 sim.woods 讓模擬知道哪裡有樹; 砍倒的畫樹樁, 範圍照原本的樹佔, 旁邊的東西不會重排
const STUMP := {"sheet": "v2_stump", "frame": Vector2i(48, 48), "scale": 1}
const TRUNK_UP := 20.0  # 圖的最下面往上多少是樹幹底 (圖底下還有樹根和影子)
static var g_now: Game
static var chopping := {}  # 砍到一半的樹 (倒下那一刻才演動畫, 早就倒的不演)


static func stand(g: Game, foot: float, at: Vector2, img: Dictionary) -> Array:
	var k := Vector2i(at)
	at = Sprites.snug(img, at)
	foot = Sprites.foot(img, at)
	if g.sim.cut.get(k, 1.0) <= 0.0:
		if chopping.erase(k):  # 剛剛砍倒
			Items.fell(img, at, "樹")
		var st := Sprites.pick({"d": Sprites.STUMPS.get(img.get("sheet", ""), STUMP)}, "d")
		return [foot, Sprites.snug(st, Vector2(at.x, foot - Sprites.dims(st).y / 2.0)), st, Color.WHITE, TREE]
	stands[k] = Vector2(at.x, foot - TRUNK_UP)  # 記樹幹的位置 (不是整張圖的中間): 砍樹、撞到樹都看樹幹
	if g.sim.cut.has(k):
		chopping[k] = true
	return [foot, at, img, Color.WHITE, TREE, k]


# 凱昀 12/12: 分布要像野外, 不要每個地方都一樣雜 -> 地圖分成一區一區, 用變化很慢的雜訊決定:
# 低的是石頭地 (石頭多、草少), 中間是草地 (一片一片的花), 高的是樹林 (樹叢、蘑菇、樹樁, 零星的樹)
enum { GRASS, FLOWERS, ROCKS, WOODS }
const ROCKY := -0.18
const LEAFY := 0.18
static var land: FastNoiseLite
static var slant := 0.0  # 遠征路線這一站偏樹林 (正) 還是石頭地 (負), 平常 0 (data.gd ROUTE_KINDS 的 land)
static var pools := {}  # "第一張圖_種類" -> 那一組裡這個種類的圖


static func zone(at: Vector2) -> float:
	if land == null:
		land = FastNoiseLite.new()
		land.seed = 7
		land.frequency = 1.0 / 1300.0
	return land.get_noise_2dv(at) + slant


static var kinds_seen := {}  # 圖名 -> 哪一類 (每幀每叢草都要問一次)


static func kind_of(sheet: String) -> int:
	if not kinds_seen.has(sheet):
		kinds_seen[sheet] = sort_of(sheet)
	return kinds_seen[sheet]


static func sort_of(sheet: String) -> int:
	for w in ["stone", "rock", "crystal"]:
		if sheet.contains(w):
			return ROCKS
	for w in ["bush", "mushroom", "stump", "log", "herb", "berry", "totem"]:
		if sheet.contains(w):
			return WOODS
	for w in ["flower", "dais", "popp", "butter", "lavender", "clover", "reed", "lily"]:  # 沼澤的蘆葦、睡蓮當作「花」: 一片一片長
		if sheet.contains(w):
			return FLOWERS
	return GRASS


# 照這一區挑: 七成挑這一區的東西, 三成是草; 同一片 (360 見方) 大多是同一種, 一樣的花、石頭才會長在一起
static func choose(list: Array, at: Vector2, h: int) -> Dictionary:
	var z := zone(at)
	var cat := (ROCKS if z < ROCKY else WOODS if z > LEAFY else FLOWERS) if h % 10 < 7 else GRASS
	var key := "%s_%d" % [list[0].sheet, cat]
	if not pools.has(key):
		pools[key] = list.filter(func(e: Dictionary) -> bool: return kind_of(e.sheet) == cat)
	var pool: Array = pools[key] if not pools[key].is_empty() else list
	var patch := absi(hash(Vector2i(floori(at.x / 360.0), floori(at.y / 360.0) + cat * 1000)))
	return pool[(patch if h / 7 % 4 != 0 else h / 13) % pool.size()]


# 野外的東西放哪裡只看位置、地圖、路、泥坑、長過的晶簇和砍過的樹: 排一次就記下來, 這些沒變就直接拿來畫。
# (原本每一幀、每一個鏡頭都重排, 分割畫面時佔掉大半的時間, #329)。範圍對齊到 PLACE_SNAP 的格子, 鏡頭走過一格才重排一次
const PLACE_SNAP := 256.0
static var placed: Array = []  # 最近排好的幾份: [條件, smalls, bigs, stands]; 分割畫面兩個鏡頭各用一份
static var walls := {}  # 這一份裡擋路的東西: 名字 -> 腳底佔的方框
static var stands := {}  # 這一份裡還站著的森林樹: Vector2i(圖的中間) -> 樹幹


# 換地圖的路上 (D-090 提議中, logic/trip.gd) 左邊是上一站、右邊是新的一站。野外的東西都照 sim 的地圖、節點、路的高低排:
# 畫哪一邊就先換成那一邊的 (enter), 畫完換回來 (leave)。回傳 view 裡有哪幾邊: [是不是上一站, 從 x, 到 x]
static func sides(s: Sim, view: Rect2) -> Array:
	if s.was.is_empty():
		return [[false, -INF, INF]]
	var out := []
	var mid := s.seam + Ground.BLEND / 2.0
	if view.position.x < s.seam + Ground.BLEND:
		out.append([true, -INF, mid])
	if view.end.x > s.seam:
		out.append([false, mid, INF])
	return out


static func enter(s: Sim, old: bool) -> Array:
	var keep := [s.map, s.node, s.beast.y]
	if not s.was.is_empty():
		if old:
			s.map = s.was.map
			s.node = s.was.node
		s.beast.y = s.was.y if old else s.road_to
	return keep


static func leave(s: Sim, keep: Array) -> void:
	s.map = keep[0]
	s.node = keep[1]
	s.beast.y = keep[2]


# 這一點的東西算不算這一邊的 (中間那段兩邊的交雜著), 有沒有擋在彎過去的路上
static func belongs(s: Sim, old: bool, at: Vector2, room: float) -> bool:
	if s.was.is_empty():
		return true
	if at.x > s.bend.x - 60.0 and at.x < s.bend.y + 60.0 and absf(at.y - s.lane(at.x) - D.ROAD_MID) < room:
		return false
	var mix := float(absi(hash(Vector2i(at))) % 1000) / 1000.0 - 0.5
	return (at.x + mix * Ground.BLEND * 0.7 < s.seam + Ground.BLEND / 2.0) == old


static func decor(g: Game, view: Rect2) -> void:
	var s := g.sim
	var all := [[], [], {}, [], {}]
	for side: Array in sides(s, view):
		var part := view
		if not s.was.is_empty():
			var from := s.seam if not side[0] else -INF
			var to := s.seam + Ground.BLEND if side[0] else INF
			part.position.x = maxf(view.position.x, from)
			part.end.x = minf(view.end.x, to)
		var keep := enter(s, side[0])
		Ground.use(s)
		decor_of(g, part, side[0])
		leave(s, keep)
		all[0].append_array(smalls)
		all[1].append_array(bigs)
		all[2].merge(stands)
		all[3].append_array(fields)
		all[4].merge(walls)
	smalls = all[0]
	bigs = all[1]
	stands = all[2]
	fields = all[3]
	if s.was.is_empty():
		pass
	else:
		smalls.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		bigs.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for k: Vector2i in stands:  # 每幀都要記: 新的一局、換地圖時 sim.woods 會清空
		s.woods[k] = stands[k]
	s.walls.merge(all[4])
	paint_decor(g, view)


static func decor_of(g: Game, view: Rect2, old_side: bool) -> void:
	var s := g.sim
	var from := (view.position / PLACE_SNAP).floor() * PLACE_SNAP
	var area := Rect2(from, (view.end / PLACE_SNAP).ceil() * PLACE_SNAP - from)
	var key := [area, Units.posts.is_empty(), s.map, s.beast.y, s.grown, s.mud.size(), s.mud_x, s.cut.size(), Ground.wet_gen, s.node, s.seam, s.was.is_empty(), old_side, s.sites.map(func(t: Dictionary) -> Vector2: return t.pos if Sprites.ODD_SITES.has(t.kind) else Vector2.ZERO),
		s.crystals[0].pos if not s.crystals.is_empty() else Vector2.INF]  # 最舊的晶簇: 新的一局位置不一樣, 不會拿到上一局排的
	var found := false
	for old: Array in placed:
		if old[0] == key and not old[3].keys().any(func(k: Vector2i) -> bool: return s.cut.get(k, 1.0) <= 0.0):  # 有樹剛倒: 重排, 換成樹樁
			smalls = old[1]
			bigs = old[2]
			stands = old[3]
			fields = old[4]
			walls = old[5]
			found = true
			break
	if not found:
		place(g, area)
		if not s.was.is_empty():
			sift(g, old_side)
		placed = placed.filter(func(old: Array) -> bool: return old[0] != key)
		placed.append([key, smalls, bigs, stands, fields, walls])
		if placed.size() > 6:
			placed.pop_front()


static func sift(g: Game, old: bool) -> void:
	var s := g.sim
	var y := s.beast.y
	smalls = smalls.filter(func(t: Array) -> bool: return belongs(s, old, t[1], 90.0))
	bigs = bigs.filter(func(t: Array) -> bool: return belongs(s, old, Vector2(t[1].x, t[0]), 150.0))
	fields = fields.filter(func(f: Array) -> bool: return belongs(s, old, f[1].get_center(), 260.0))
	for k: Vector2i in stands.keys():
		if not bigs.any(func(t: Array) -> bool: return t.size() > 5 and t[5] is Vector2i and t[5] == k):
			stands.erase(k)
	for k: String in walls.keys():
		if not belongs(s, old, walls[k].get_center(), 150.0):
			walls.erase(k)


static func place(g: Game, view: Rect2) -> void:
	g_now = g
	slant = g.sim.here().get("land", 0.0)
	smalls = []
	bigs = []
	stands = {}
	walls = {}
	fields = []
	taken.clear()
	style = style_of(g.sim)
	Cliff.place(g, view)  # 2.5D 的岩壁先佔位置
	for site in g.sim.sites:  # 樹、裝飾讓開神龕和破石像的圈 (D-058 提議中)
		if Sprites.ODD_SITES.has(site.kind):
			take(Rect2(site.pos - Vector2(1, 1) * D.SHRINE_REACH, Vector2(2, 2) * D.SHRINE_REACH))
	if not Units.posts.is_empty():  # 招式展示場: 木樁那一圈不長樹
		take(Rect2(g.sim.beast + Vector2(-330, -150), Vector2(520, 580)))
	var mix := g.sim.map == Sprites.MIX_MAP
	var wild := Sprites.DECOR_BY_MAP.has(g.sim.map)  # 凱昀 12/13: 灰燼荒原、黑潮沼澤也和王國平原一樣分區、成片、有森林和草
	if mix:
		buildings(g, view.grow(200.0))
		if style != "遺跡":
			farms(g, view.grow(260.0))
	landmarks(g, view.grow(160.0))
	if wild:
		forests(g, view.grow(240.0))
	var gap := Sprites.MIX_DECOR_GAP if wild else Sprites.DECOR_GAP
	var road := g.sim.beast.y + 75.0
	for cy in range(floori(view.position.y / gap), ceili(view.end.y / gap)):
		for cx in range(floori(view.position.x / gap), ceili(view.end.x / gap)):
			var h := absi(hash(Vector2i(cx, cy)))
			if h % 100 >= (Sprites.MIX_DECOR_CHANCE if wild else Sprites.DECOR_CHANCE):
				continue
			var at := Vector2(cx + 0.2 + 0.6 * float(h / 100 % 97) / 97.0, cy + 0.2 + 0.6 * float(h / 9700 % 89) / 89.0) * gap
			if absf(at.y - road) < 110.0 or Ground.in_water(at, 30.0) or g.sim.mud.any(func(m: Vector2) -> bool: return m.distance_squared_to(at) < D.MUD_REACH * D.MUD_REACH):
				continue
			if wild and zone(at) < ROCKY and h / 7 % 5 < 2:  # 石頭地空一點
				continue
			if wild and zone(at) > LEAFY + 0.1 and h / 5 % 5 <= signf(slant) and absf(at.y - road) >= FOREST_ROAD:  # 樹林區零星長樹 (遠征路線的森林多一倍)
				var kinds: Array = Sprites.TREES.get(g.sim.map, [])
				if not kinds.is_empty():
					add(bigs, Sprites.pick({"d": kinds[h / 13 % kinds.size()]}, "d"), at, Color.WHITE, TREE)
					continue
			if mix and h / 3 % 2 == 0:  # 王國平原: 一半用 Gemini 的 (軟影子拿掉了, 和其他東西一樣畫像素影子)
				add(smalls, Sprites.pick({"d": choose(Sprites.G_DECOR, at, h)}, "d"), at)
				continue
			var set: Array = Sprites.DECOR_BY_MAP.get(g.sim.map, [])
			if not set.is_empty():  # V2: 每張地圖自己的一組, 照原色畫 (稍微淡一點, 不和怪、道具搶)
				var pick := choose(set, at, h)
				add(smalls, Sprites.pick({"d": pick}, "d"), at, DECOR_V2_TINT * (Color.WHITE if kind_of(pick.sheet) == ROCKS else Ground.plants(g.sim.map)))  # 荒原的草、樹叢枯成褐色  # 不翻面: 圖的高光在左上
				continue
			add(smalls, Sprites.DECOR[h / 13 % Sprites.DECOR.size()], at, DECOR_TINT * Ground.plants(g.sim.map), FLAT)
	if wild:
		grass(g, view.grow(40.0), GRASS_BY_MAP.get(g.sim.map, 1.0))
		if GRASS_BY_MAP.get(g.sim.map, 1.0) > 0.5:  # 荒原沒什麼草
			verge(g, view.grow(40.0))
	if Stage.live != null:  # 2.5D: 大的石頭、樹叢、倒木、樹樁和樹一樣立著, 影子是真的
		bigs.append_array(smalls.filter(upright))
		smalls = smalls.filter(func(t: Array) -> bool: return not upright(t))
	smalls.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	bigs.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for t: Array in bigs:
		if t[4] != TREE and (t[3] == LANDMARK_TINT or kind_of(t[2].sheet) == ROCKS):  # 樹叢、倒木可以踩過去
			walls["%d,%d" % [roundi(t[1].x), roundi(t[1].y)]] = base(t[2], t[1])
	for t: Array in smalls:  # 小東西很多又不會動: 怎麼畫先算好 [圖, 畫在哪, 圖上哪一塊, 顏色, 會不會被踩彎], 和 Sprites.put 一樣
		var img: Dictionary = t[2]
		var size := Sprites.dims(img)
		var corner: Vector2 = (t[1] + img.get("offset", Vector2.ZERO)).round() - (size / 2.0).round()
		t.append_array([Sprites.textures[img.sheet], Rect2(corner, Vector2(-size.x if img.get("faces_left", false) else size.x, size.y)), Sprites.region(img), t[3] * img.get("tint", Color.WHITE), kind_of(img.sheet) in [GRASS, FLOWERS]])


# 把排好的畫出來。排的範圍比畫面大, 看不到的不畫 (大東西多留一點: 樹冠和影子會伸進畫面)
# 凱昀 12/26: 戰車和巨獸像貼在另一個圖層 -> 輪子和腳邊壓一圈貼地的暗影 (太陽的影子會移開, 這圈不會)
static func pressed(g: Game) -> void:
	if Stage.live == null:
		return
	var b := g.sim.beast
	var lv := g.sim.wagon_lv
	var shade := Color(0.05, 0.04, 0.08, 0.3)
	for x: float in Stage.Actor.wheels_at(lv):
		Units.oval(g, b + Vector2(x, Stage.Actor.wheel_foot(lv) - 2.0), 46.0, 9.0, shade)
	for foot: Array in Stage.live.actor.hooves():
		Units.oval(g, b + Vector2(foot[0], Stage.Actor.GROUND + Stage.Actor.FEET + 4.0 - foot[2]), foot[1], 10.0, shade)


# 路的下緣零星的草, 剛好長在輪子和巨獸的腳前面
const VERGE := 52.0
static var verges: Array = []  # 這一幀畫了哪些


# 路邊的草裡, 根長在 foot 前面的再畫一次, 蓋在剛畫好的戰車或巨獸上
static func in_front(g: Game, foot: float, beast: bool) -> void:
	for t: Array in verges:
		if (t[1].x > g.sim.beast.x + Stage.Actor.SPLIT) == beast and t[0] - Stage.blank(t[2]) * int(t[2].get("scale", 1)) > foot:
			Sprites.put(g, t[2], t[1], false, t[3])


static func verge(g: Game, view: Rect2) -> void:
	for cx in range(floori(view.position.x / VERGE), ceili(view.end.x / VERGE)):
		var h := absi(hash(Vector2i(cx, 4177)))
		var at := Vector2(cx * VERGE + h % 31, g.sim.beast.y + 114.0 + h / 31 % 52).round()
		if h / 7 % 100 < 50 and not Ground.in_water(at, 30.0):
			add(smalls, Sprites.pick({"d": Sprites.GRASS_V2[h / 13 % Sprites.GRASS_V2.size()]}, "d"), at, Ground.plants(g.sim.map), EDGE)


static func paint_decor(g: Game, view: Rect2) -> void:
	var near_view := view.grow(40.0)
	var far_view := view.grow(240.0)
	var low: Array[Array] = []
	for t: Array in smalls:
		if near_view.has_point(t[1]):
			low.append(t)
	var high := bigs.filter(func(t: Array) -> bool: return far_view.has_point(t[1]))
	for f: Array in fields:
		if far_view.intersects(f[1]):
			g.draw_texture_rect(f[0], f[1], false, f[2])
	if Units.dark < 1.0:
		for t in low:
			if t[4] != FLAT:
				Sprites.cast(g, t[2], t[1], false, Units.dark)
	verges.append_array(low.filter(func(t: Array) -> bool: return t[4] == EDGE))
	for t in low:
		var by := Alive.lean(t[1], t[0]) if t[9] else 0.0
		if by == 0.0:
			g.draw_texture_rect_region(t[5], t[6], t[7], t[8])
		else:
			Alive.put_bent(g, t[2], t[1], t[3], by)
	for t in high:  # 凱昀 12/13: 樹腳的草要被樹影蓋住 -> 草先畫, 影子再蓋上去
		if t[4] == TREE:
			tufts(g, t[1] + Vector2(0, 18), absi(hash(Vector2i(t[1]))))
	var shade := Color(0.02, 0.05, 0.12, 0.16 * (1.0 - Units.dark))
	for t in high:  # 樹林底下的地面比較暗 (樹冠擋光): 每棵樹腳下一大片淡影, 疊在一起時林子中間更暗
		if t[4] == TREE:
			Units.oval(g, Vector2(t[1].x, t[0] - 6.0).snapped(Vector2(2, 2)), 46.0, 18.0, shade)
	for t in high if Stage.live == null else []:  # 大東西的影子全部先畫: 蓋在地上的草上 (草變暗), 不會蓋到後面那棵樹的葉子
		Sprites.cast(g, t[2], t[1], false, Units.dark, TREE_SHADOW if t[4] == TREE else 1.0)  # 不翻面: 葉子的高光在左上
	for t in high:  # 凱昀 12/23: 人走到大樹後面時要被樹擋住 -> 樹、建築本身不在地面這一層畫, 記進 tall, 等一下和人、怪照腳底排前後 (影子、樹腳的草還是在地面這一層)
		var img: Dictionary = t[2]
		var after := Callable()
		if t.size() > 5:  # 森林的樹和路邊的樹一樣: 砍的時候有缺口、有進度條, 走近寫「木頭」
			var trunk := Vector2(t[1].x, t[0] - TRUNK_UP)
			var hp: float = g.sim.cut.get(t[5], D.CRYSTAL_HP)
			if hp < D.CRYSTAL_HP or Items.close(g, trunk):
				after = Items.marks.bind(g, {"hp": hp}, trunk, "樹")
				img = Items.chipped(img, hp)
		tall["%d,%d,%s" % [roundi(t[1].x), roundi(t[1].y), t[2].get("sheet", "")]] = [t[0], t[1], img, t[3], after]  # 分割畫面時兩個鏡頭都會放到同一棵: 用位置和圖當名字, 只記一次


# 一張圖站在地上佔多大一塊 (擋路用): 最下面 14 個像素裡有東西的寬度, 厚度照寬度估
static var bases := {}  # [圖, 格] -> 相對位置


static func base(img: Dictionary, at: Vector2, wide := 400.0) -> Rect2:
	var key := [img.sheet, Sprites.region(img)]
	if not bases.has(key):
		var cut := Rect2i(Sprites.region(img))
		var r := Rect2()
		if Sprites.alphas.has(img.sheet):
			var pic := (Sprites.alphas[img.sheet] as Image).get_region(cut)
			var low := pic.get_used_rect().end.y
			var used := pic.get_region(Rect2i(0, maxi(low - 14, 0), cut.size.x, mini(low, 14))).get_used_rect() if low > 0 else Rect2i()
			var k := Sprites.dims(img) / Vector2(cut.size)
			var w := used.size.x * k.x
			var deep := clampf(w * 0.3, 10.0, 44.0)
			r = Rect2((used.position.x - cut.size.x / 2.0) * k.x, (low - cut.size.y / 2.0) * k.y - deep, w, deep)
		bases[key] = r
	var b: Rect2 = bases[key]
	b.position += at + img.get("offset", Vector2.ZERO)
	return b.grow_individual(minf(0.0, (wide - b.size.x) / 2.0), 0, minf(0.0, (wide - b.size.x) / 2.0), 0)


# 2.5D 裡要立起來的裝飾: 48 寬以上的石頭、樹叢、倒木、樹樁; 小的、花草還是平的
static func upright(t: Array) -> bool:
	return t[4] != FLAT and kind_of(t[2].sheet) >= ROCKS and Sprites.dims(t[2]).x >= 48.0


# 王國平原地上一叢一叢的草和小花 (凱昀 12/12: 草還太少): Codex V2 的小草圖, 很密, 一塊多一塊少 (照大格子決定這一帶的密度)
const GRASS_BY_MAP := {"黑潮沼澤": 0.8, "灰燼荒原": 0.25}  # 草的多寡: 荒原只有零星幾叢


static func grass(g: Game, view: Rect2, much := 1.0) -> void:
	var gap := Sprites.GRASS_GAP
	var road := g.sim.beast.y + 75.0
	var set := Sprites.GRASS_V2
	for cy in range(floori(view.position.y / gap), ceili(view.end.y / gap)):
		for cx in range(floori(view.position.x / gap), ceili(view.end.x / gap)):
			var h := absi(hash(Vector2i(cx * 3 + 1, cy * 5 + 2)))
			var patch := absi(hash(Vector2i(floori(cx / 5.0), floori(cy / 4.0)))) % 100  # 這一帶多密
			var at := (Vector2(cx + 0.15 + 0.7 * float(h / 100 % 97) / 97.0, cy + 0.15 + 0.7 * float(h / 9700 % 89) / 89.0) * gap).round()
			var z := zone(at)
			if h % 100 >= (18 + patch * 6 / 10) * (0.4 if z < ROCKY else 1.25 if z > LEAFY else 1.0) * much:  # 石頭地草少, 樹林草多
				continue
			if absf(at.y - road) < 80.0 or Ground.in_water(at, 16.0) or g.sim.mud.any(func(m: Vector2) -> bool: return m.distance_squared_to(at) < D.MUD_REACH * D.MUD_REACH):
				continue
			add(smalls, Sprites.pick({"d": set[h / 13 % set.size()]}, "d"), at, Ground.plants(g.sim.map))  # 每個東西都有影子 (凱昀 12/12); 荒原的草是枯的


# 樹腳下長一兩叢草, 樹看起來是長在地上的, 不是貼上去的
const TREE_SHADOW := 1.0  # 樹影和一般影子一樣深 (凱昀 12/13: 1.5 太黑; 樹下的草和小物件先畫, 被樹影蓋到自然變暗)


static func tufts(g: Game, foot: Vector2, k: int) -> void:
	var set := Sprites.GRASS_V2
	for i in 2 + k / 3 % 2:  # 凱昀 12/12: 樹旁邊多一點草
		var side := -1.0 if (k / 5 + i) % 2 == 0 else 1.0
		var img := Sprites.pick({"d": set[(k / 11 + i * 3) % 5]}, "d")
		var at := Sprites.snug(img, foot + Vector2(side * (14.0 + float(k / 17 % 10) + i * 8.0), 2.0 + i * 4.0))
		Sprites.cast(g, img, at, false, Units.dark)
		Sprites.put(g, img, at, false, Ground.plants(g.sim.map))


# 野外地標 (V2 的廢墟、木桶、墓地、骸骨…): 比裝飾稀疏很多, 離路遠, 照位置決定放不放、放哪個, 每次都一樣
static func landmarks(g: Game, view: Rect2) -> void:
	var set: Array = Sprites.LANDMARKS.get(g.sim.map, [])
	if set.is_empty():
		return
	var gap := Sprites.MIX_LANDMARK_GAP if g.sim.map == Sprites.MIX_MAP else Sprites.LANDMARK_GAP
	var road := g.sim.beast.y + 75.0
	for cy in range(floori(view.position.y / gap), ceili(view.end.y / gap)):
		for cx in range(floori(view.position.x / gap), ceili(view.end.x / gap)):
			var h := absi(hash(Vector2i(cx * 31 + 7, cy * 17 + 3)))
			if h % 100 >= Sprites.LANDMARK_CHANCE:
				continue
			var at := (Vector2(cx + 0.25 + 0.5 * float(h / 100 % 97) / 97.0, cy + 0.25 + 0.5 * float(h / 9700 % 89) / 89.0) * gap).round()
			if absf(at.y - road) < (Sprites.MIX_LANDMARK_ROAD if g.sim.map == Sprites.MIX_MAP else Sprites.LANDMARK_ROAD) or Ground.in_water(at, 120.0) or g.sim.mud.any(func(m: Vector2) -> bool: return m.distance_squared_to(at) < (D.MUD_REACH + 90.0) ** 2):
				continue
			var entry: Dictionary = set[h / 13 % set.size()]
			if g.sim.map == Sprites.MIX_MAP:  # 王國平原: 建築另外放 (buildings), 其他的一半換成 Gemini 的
				if h / 3 % 2 == 0:
					add(bigs, Sprites.pick({"d": Sprites.G_LANDMARKS[h / 13 % Sprites.G_LANDMARKS.size()]}, "d"), at)
					continue
				if building(entry):
					continue
			elif building(entry) and not g.sim.route.is_empty() and style != "遺跡":  # 別的地圖走路線時, 也是到遺跡那一站才有房子
				continue
			add(bigs, Sprites.pick({"d": entry}, "d"), at, LANDMARK_TINT)


static func building(entry: Dictionary) -> bool:
	return String(entry.sheet).contains("ruin") or String(entry.sheet).contains("house")  # 房子也照建築的間隔放, 不會擠在一起


# 這一段路是什麼樣子 (D-068 提議中): "遺跡" 有城池的廢墟, 其他的離王城越遠房子和田越少
static var style := ""
static var fields: Array = []  # 看得到的田: [圖, 範圍]


static func style_of(s: Sim) -> String:
	return "遺跡" if not s.route.is_empty() and s.route[s.node].kind == "遺跡" else ""


# 離王城多近: 1 剛出城 ～ 0 沒有人住過的地方
static func settled(x: float) -> float:
	return clampf(1.0 - x / Sprites.FARM_END, 0.0, 1.0)


# 王國平原的路邊第 cx 段有沒有建築 (V2 的廢墟): 每 BUILDING_GAP 最多一棟, 房子才不會擠在一起; 沒有回傳 INF
# 森林每試一個點要問左中右三段, 每幀幾百次; 答案只看 cx、路和河在哪 -> 記下來, Ground 重記水的時候 (換地圖、路換了) 這裡也重記
static var houses := {}  # [cx, 路, style] -> building_at 的答案


static func building_at(cx: int, road: float) -> Vector2:
	if houses.size() > 4000:
		houses.clear()
	var key := [Ground.wet_gen, cx, road, style]
	var at: Variant = houses.get(key)
	if at == null:
		at = house_at(cx, road)
		houses[key] = at
	return at


static func house_at(cx: int, road: float) -> Vector2:
	var h := absi(hash(Vector2i(cx, 41)))
	if h % 100 >= (90.0 if style == "遺跡" else 110.0 * settled(cx * Sprites.BUILDING_GAP)):
		return Vector2.INF
	var side := 1.0 if h / 7 % 2 == 0 else -1.0
	var at := Vector2((cx + 0.3 + 0.4 * float(h / 100 % 97) / 97.0) * Sprites.BUILDING_GAP, road + side * (240.0 + 70.0 * float(h / 9700 % 89) / 89.0)).round()
	return Vector2.INF if Ground.in_water(at, 150.0) else at


static func named(sheet: String) -> Dictionary:  # 王國平原的地標裡叫這個名字的那張
	for entry: Dictionary in Sprites.LANDMARKS[Sprites.MIX_MAP]:
		if entry.sheet == sheet:
			return Sprites.pick({"d": entry}, "d")
	return {}


static func buildings(g: Game, view: Rect2) -> void:
	var list := Sprites.CITY_HOUSES if style == "遺跡" else Sprites.FARM_HOUSES
	if style == "遺跡":  # 一段城牆從主屋往右伸很長: 主屋還在畫面外時就要放
		view = view.grow_individual(1300.0, 0.0, 700.0, 0.0)
	var road := g.sim.beast.y + 75.0
	for cx in range(floori(view.position.x / Sprites.BUILDING_GAP), ceili(view.end.x / Sprites.BUILDING_GAP)):
		var at := building_at(cx, road)
		if at == Vector2.INF:
			continue
		var h := absi(hash(Vector2i(cx, 43)))
		add(bigs, named(list[h % list.size()]), at, LANDMARK_TINT)
		if style != "遺跡":
			continue
		for i in 14:  # 城池: 路的兩旁各一排倒掉的城牆、柱子, 對面隔幾步還有一間, 看得出以前是一條街
			var k := absi(hash(Vector2i(cx * 17 + i, 47)))
			var far := i % 2 == 1
			var p := Vector2(at.x - 480.0 + i * 95.0 + k % 40, at.y + 10.0 + k / 40 % 40)
			if far:
				p.y = road * 2.0 - at.y + 30.0 + k / 40 % 40
			if i != 9 and k / 7 % 4 == 0 or Ground.in_water(p, 60.0):
				continue
			var what: String = list[(h + 1) % list.size()] if i == 9 else Sprites.CITY_WALLS[k / 11 % Sprites.CITY_WALLS.size()]
			add(bigs, named(what), p.round(), LANDMARK_TINT)


# 廢棄的農田: 路的上下每 FARM_GAP 最多一塊, 旁邊一兩樣農具。越遠越少
static func farms(g: Game, view: Rect2) -> void:
	var road := g.sim.beast.y + 75.0
	for cx in range(floori(view.position.x / Sprites.FARM_GAP), ceili(view.end.x / Sprites.FARM_GAP)):
		for side in [-1, 1]:
			var h := absi(hash(Vector2i(cx * 2 + (side + 1) / 2, 59)))
			if h % 100 >= 75.0 * settled(cx * Sprites.FARM_GAP):
				continue
			var tex := Sprites.sheet("farm_%d" % (h / 100 % 3))
			if tex == null:
				return
			var size := tex.get_size() * 2.0
			var mid := Vector2((cx + 0.4 + 0.2 * float(h / 300 % 97) / 97.0) * Sprites.FARM_GAP, road + side * (150.0 + size.y / 2.0 + h / 29100 % 60))
			var r := Rect2(((mid - size / 2.0) / 2.0).round() * 2.0, size)
			if not room(r) or range(9).any(func(i: int) -> bool: return Ground.in_water(r.position + r.size * Vector2(i % 3, i / 3) / 2.0, 30.0)):
				continue
			for i in 2:  # 農具放在田邊, 先放才佔得到位置
				var k := absi(hash(Vector2i(h, i)))
				var spot_at := Vector2(r.position.x + 40.0 + (size.x - 80.0) * float(k % 89) / 89.0, r.position.y - 4.0) if i == 0 else Vector2(r.end.x + 34.0, r.position.y + 60.0 + k % 70)
				add(bigs, named(Sprites.FARM_THINGS[k % Sprites.FARM_THINGS.size()]), spot_at.round(), LANDMARK_TINT)
			for row in int(size.y / Sprites.FARM_ROW):  # 枯稻一株一株立在田埂上, 有的整段都沒了
				for col in int(size.x / 26.0) if Season.now != 3 else 0:  # 冬天收割完了, 只剩田溝
					var c := absi(hash(Vector2i(h + row * 41, col)))
					if c % 100 > 62 or absi(hash(Vector2i(h + row / 2, col / 4))) % 100 > 62:
						continue
					var crop: Dictionary = Sprites.pick({"d": Sprites.FARM_CROPS[0 if c / 100 % 5 < 3 else 1]}, "d")
					var root := (r.position + Vector2(24.0 + col * 26.0 + c / 700 % 9, 10.0 + row * Sprites.FARM_ROW)).round()
					if not crop.is_empty() and root.x < r.end.x - 24.0:
						root.y -= Sprites.foot(crop, root) - root.y  # 根對在田埂上
						root = Sprites.snug(crop, root)
						smalls.append([Sprites.foot(crop, root), root, crop, Color.WHITE, ITEM])
			take(r)
			fields.append([tex, r, Ground.soil])


# 王國平原的森林: 路的上下每 FOREST_GAP 一段, 有一半會長一片 (幾棵到十來棵擠在一起), 有的只是一棵;
# 離路至少 FOREST_ROAD, 不長在水裡、建築旁邊、可以砍的樹旁邊。樹照腳底由上往下畫, 前面的才蓋得住後面的
const FOREST_ROAD := 160.0


static func forests(g: Game, view: Rect2) -> void:
	var road := g.sim.beast.y + 75.0
	var gap := Sprites.FOREST_GAP
	var kinds: Array = Sprites.TREES.get(g.sim.map, [])  # 凱昀 12/12: 樹只用 Codex V2 的 (Gemini 的樹風格、像素大小不一樣)
	if kinds.is_empty():
		return
	var chop := chopped(g).filter(func(c: Vector2) -> bool: return view.grow(60.0).has_point(c))
	var trees := []  # 凱昀 12/12: 樹和樹也不交疊 -> 每棵選好馬上放進 taken
	for cx in range(floori(view.position.x / gap), ceili(view.end.x / gap)):
		for side in [-1, 1]:
			var h := absi(hash(Vector2i(cx * 2 + (side + 1) / 2, 53)))
			if h % 100 >= Sprites.FOREST_CHANCE + slant * 100.0:
				continue
			var center := Vector2((cx + 0.25 + 0.5 * float(h / 100 % 97) / 97.0) * gap, road + side * (250.0 + 80.0 * float(h / 9700 % 89) / 89.0))
			if zone(center) < ROCKY:  # 石頭地不長森林
				continue
			var count := 1 + h / 17 % 2 if h / 11 % 5 == 0 else 14 + h / 13 % 17  # 大多是一大片 (14～30 棵), 偶爾一兩棵
			var spots: Array[Vector2] = []
			for t: Array in grove(cx * 2 + (side + 1) / 2, h, count, center, road, kinds, g.sim.map == Sprites.MIX_MAP):  # 已經去掉在路上、在水裡、在建築旁的點, 照原本試的順序
				if spots.size() >= count:
					break
				var at: Vector2 = t[0]
				if near(spots, at, 50.0):  # 太擠
					continue
				if g.sim.mud.any(func(m: Vector2) -> bool: return m.distance_squared_to(at) < (D.MUD_REACH + 30.0) ** 2):  # 沼澤的泥坑裡不長樹
					continue
				if chop.any(func(c: Vector2) -> bool: return c.distance_to(at) < 90.0):  # 可以砍的樹畫在森林後面, 樹冠不要交疊
					continue
				if not room(t[2]):
					continue
				spots.append(at)
				take(t[2])
				trees.append(stand(g, t[3], at, t[1]))
	# 凱昀 12/12: 小樹不能跑到後面大樹的葉子上 -> 在 decor 裡和其他大東西一起照「腳底」由上往下畫
	bigs.append_array(trees)


# 森林讓開可以採的東西 (晶簇、可以砍的樹、可以敲的石頭) 的地方: 採掉之後還是記著。
# 不然採掉一個, 森林就照新的情況重新挑樹, 一棵棵的位置跟著變, 後面放的裝飾、草也一起挪 (沙子軒 12/15: 採完水晶附近的東西會重新排列)
static var chops := {}  # Vector2i(位置) -> 位置: 這一局長過的
static var chops_run := Vector2(INF, INF)  # 記的時候的 sim.grown、戰車的 x: 長過的數量或戰車往回退表示開了新的一局


static func chopped(g: Game) -> Array:
	var s := g.sim
	var run := Vector2(s.grown, s.beast.x)
	if run.x < chops_run.x or run.y < chops_run.y - 1.0:
		chops.clear()
	chops_run = run
	for c: Dictionary in s.crystals:
		chops[Vector2i(c.pos)] = c.pos
	if chops.size() > 600:  # 戰車後面很遠的不會再看到
		for k: Vector2i in chops.keys():
			if k.x < s.beast.x - 3000.0:
				chops.erase(k)
	return chops.values()


# 一片森林試的每個點裡, 不在路上、不在水裡、不在建築旁、有圖的那些: [位置, 圖, 範圍 (spot), 腳底的 y], 照試的順序。
# 這些只看位置、路和河 (不看可以砍的樹和已經放的東西), 每幀都一樣, 所以一片森林只算一次記下來;
# 剩下要看這一幀的 (太擠、可以砍的樹、和別的東西重疊) 留在 forests 每幀算
static var groves := {}  # "第幾片_路_樹種" -> 上面那串


static func grove(id: int, h: int, count: int, center: Vector2, road: float, kinds: Array, homes: bool) -> Array:
	if groves.size() > 400:
		groves.clear()
	var key := "%d_%d_%d_%d_%s" % [Ground.wet_gen, id, road, kinds.hash(), style]  # 換地圖 (樹的種類不同) 不會拿到上一張的
	if groves.has(key):
		return groves[key]
	var out := []
	for i in count * 3:  # 多試幾次, 太擠、在水裡、在路上、在建築旁、在可以砍的樹旁的不要
		var k := absi(hash(Vector2i(h, i)))
		var r := (70.0 + 14.0 * count) * sqrt(float(k % 1000) / 1000.0)
		var at := (center + Vector2.from_angle(float(k / 1000 % 628) / 100.0) * Vector2(r * 1.3, r * 0.7)).round()
		if absf(at.y - road) < FOREST_ROAD or Ground.in_water(at, 60.0):
			continue
		var c := floori(at.x / Sprites.BUILDING_GAP)
		if homes and [c - 1, c, c + 1].any(func(b: int) -> bool: return building_at(b, road).distance_to(at) < 170.0):
			continue
		var img := Sprites.pick({"d": kinds[absi(hash(Vector2i(at))) % kinds.size()]}, "d")
		if img.is_empty():
			continue
		out.append([at, img, spot(img, at), Sprites.foot(img, at)])
	groves[key] = out
	return out


static func near(list: Array[Vector2], at: Vector2, reach: float) -> bool:
	for o in list:
		if o.distance_to(at) < reach:
			return true
	return false


const LANDMARK_TINT := Color(0.88, 0.88, 0.86)  # 稍微暗一點, 退到背景
const DECOR_TINT := Color(0.72, 0.9, 0.7, 0.5)
const DECOR_V2_TINT := Color(0.9, 0.92, 0.88, 0.85)


# 共鳴 (實驗): 巨獸周圍一圈是範圍, 英雄在圈外時才畫 (提示要走回去; 在圈內左上角已經寫「共鳴中」)。
# 英雄在裡面時, 有配到武器的塔連一條很淡的線到英雄身上 (哪把武器有配到, 左上角的武器格也有標)
static func resonance(g: Game, _now: float) -> void:
	var sim := g.sim
	if sim.state != "play" or sim.towers.is_empty():
		return
	var on := Resonance.active(sim)
	if not on:
		g.fx.ring(g, sim.beast, D.RESONANCE_REACH, Color(1.0, 0.85, 0.4, 0.14), 2)
	for t: Sim.Tower in Resonance.linked(sim):
		var from := sim.slot_pos(t.slot) + Vector2(0, -20)
		var color: Color = TOWER_COLORS[t.kind].lerp(Color(1.0, 0.85, 0.4), 0.4)
		color.a = 0.16
		g.fx.stroke(g, from, sim.hero, color, 2)


const PLAYER_COLORS := [Color("7dff6a"), Color("6ad0ff"), Color("ff9de0"), Color("ffe066")]  # D-019 提議中: 1P～4P 的標示顏色


static func hero(g: Game, now: float) -> void:
	var sim := g.sim
	if sim.down > 0.0:
		Units.shown.erase(Units.hero_n)
		Units.hero_n += 1  # 倒下的人不畫, 但還是佔掉自己那一格: 後面的人才不會接到前一位的走路步伐 (1P 倒下時 2P 的腳步會跳一下)
		return
	Units.hero(g)  # 影子和身體 (view/units.gd); 血條在 world() 最後才畫, 不會被樹蓋住


# 特效 (武器和塔的攻擊、碎片、傷害數字) 都在 view/fx.gd
static func fx(g: Game) -> void:
	g.fx.draw(g, Time.get_ticks_msec() / 1000.0)


const BEAST_BAR_AT := Vector2(-100, -130)  # 巨獸頭上那條血條的左上角 (相對巨獸) 和大小; view/fx.gd 的反應效果也照這個畫
const BEAST_BAR := Vector2(200, 12)


static func bar(g: Game, at: Vector2, width: float, ratio: float, color: Color) -> void:
	var corner := at - Vector2(width / 2, 0)
	if Stage.live != null and Night.dark_now > 0.0:
		g.stage.shine(Rect2(corner - Vector2(2, 2), Vector2(width + 4, 10)))
	g.draw_rect(Rect2(corner - Vector2(2, 2), Vector2(width + 4, 10)), Color("14101c"))
	g.draw_rect(Rect2(corner, Vector2(width * clampf(ratio, 0.0, 1.0), 6)), color)
