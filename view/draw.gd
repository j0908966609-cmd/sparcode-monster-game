extends RefCounted
# 繪圖。view/sprites.gd 的對照表裡有圖的就畫素材圖, 沒有的 (或設定頁把素材圖關掉) 畫暫代的色塊

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Game := preload("res://game.gd")
const UI := preload("res://view/ui.gd")
const Sprites := preload("res://view/sprites.gd")
const Resonance := preload("res://logic/resonance.gd")
const Ground := preload("res://view/ground.gd")
const Units := preload("res://view/units.gd")
const Night := preload("res://view/night.gd")
const Beast := preload("res://view/beast.gd")
const Items := preload("res://view/items.gd")
const Weather := preload("res://view/weather.gd")
# 顏色表放常數: 每隻怪每幀重建一次字典很花時間
const ENEMY_COLORS := {"竊食蟲": Color("8a8a96"), "爆囊蟲": Color("6ab04a"), "鐵殼蟲": Color("4a6a4a"), "爬行者": Color("6a3c8e"), "重甲": Color("3b2350"), "衝鋒者": Color("b0405a"), "吐酸者": Color("4f8a3a"), "分裂者": Color("c27ad6"), "自爆蟲": Color("ff6a3d"), "治療者": Color("5fd08a"), "角獸王": Color("8a2b2b"), "角獸": Color("a8553a"), "擄人怪": Color("d9c27a"), "飛蝠": Color("5a4a6e"), "鑽地蟲": Color("8a6a3e"), "攻城蟲": Color("7a7f5a"), "深淵母巢": Color("4a2a5e"), "酸霧女王": Color("5e8a2a")}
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
	Units.begin(now)
	Units.lamp = sim.beast
	Units.dark = Night.dark_now
	# 2 人分割畫面時世界還是只畫一次, 兩半各看各的: 「畫面外不畫」改看一台涵蓋兩半的假鏡頭 (view/split.gd), 畫完換回來
	var real := g.camera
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
	Items.crystals(g, now, seen)
	Items.falling(g)
	g.fx.zones(g, now)  # 毒池
	Beast.draw(g, now)  # 巨獸和背上的塔 (view/beast.gd)
	resonance(g, now)
	Items.orbs(g, now, small)
	for at in sim.chests:
		Items.chest(g, at, now)
	for site in sim.sites:  # D-029 提議中: 破屋、牢籠和救出來跟著走的人
		if seen.grow(120.0).has_point(site.pos):
			npc(g, site, now)
	for p in sim.pickups:
		Items.pickup(g, p, now)
	Units.enemies(g, seen)  # 怪 (view/units.gd)
	for b in sim.bolts:
		if small.has_point(b.pos):
			g.draw_circle(b.pos, 7, Color("b6ff3a"))
	hero(g, now)
	if g.sim.party() > 1:  # D-019 提議中: 隊友借用同一個畫法, 頭上標 1P～4P
		var face := g.face_left
		for who in range(1, g.sim.party()):
			g.face_left = g.mate_face[who - 1]
			g.sim.swap(who)
			hero(g, now)
			g.sim.swap(who)
		g.face_left = face
		for who in g.sim.party():
			g.sim.swap(who)
			if g.sim.down <= 0.0:
				UI.outlined(g, g.sim.hero + Vector2(-10, -38), "%dP" % (who + 1), UI.SMALL, PLAYER_COLORS[who])
			g.sim.swap(who)
	fx(g)
	Weather.draw(g, sim.map, now, Weather.views_of([real, g.split.cam] if g.split.active() else [real], g.get_viewport_rect().size), Night.dark_now)  # 灰燼、火星、沼澤的霧和螢光; 2 人分割時兩個畫面各自看到的範圍
	g.camera = real


# D-029 提議中: 野外的破屋 (遊民、獵戶) 和牢籠 (士兵、老兵)。還關著時畫屋子或籠子和救援進度圈, 救出來後只畫人跟著走
static func npc(g: Game, t: Dictionary, now: float) -> void:
	var at: Vector2 = t.pos
	var who := Sprites.pick(Sprites.PEOPLE, t.who if Sprites.PEOPLE.has(t.who) else "國民")
	if t.state == "follow":
		Units.oval(g, at + Vector2(0, 16), 12.0, 4.0, Color(0, 0, 0, 0.3))
		if not who.is_empty():  # 凱昀 12/15: 跟著走時照走過的距離換走路的格子、一步一跳 (原本只有第一格上下抖 1 像素); 八格版一步換兩格
			var walk := Units.walked_by("npc%d" % Units.npc_n, at, Units.npc_n * 40.0)
			Units.npc_n += 1
			var step: float = walk[0] * 0.052
			Sprites.put(g, who, at + Vector2(0, -roundf(absf(sin(step)) * 2.0) if walk[1] else 0.0), false, Color.WHITE, false, 0, floori(step / PI * who.get("frames", 4) / 2.0) if walk[1] else 0)
		else:
			g.draw_circle(at, 10, Color("7fe0ff"))
		UI.outlined(g, at + Vector2(-40, -26), t.who, UI.SMALL, Color("7fe0ff"), HORIZONTAL_ALIGNMENT_CENTER, 80)
		return
	if t.kind == "破屋":
		var ruin := Sprites.pick({"破屋": Sprites.RUIN_V2}, "破屋")
		if not ruin.is_empty():
			Sprites.put(g, ruin, at)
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
			Sprites.put(g, who, at)
		if not cage.is_empty():
			Sprites.put(g, cage, at, false, Color(1, 1, 1, 0.6))  # 半透明: 看得到籠子裡的人
		else:
			for x in [-16, -6, 6, 16]:
				g.draw_line(at + Vector2(x, -22), at + Vector2(x, 24), Color("8a7a66"), 3.0)
		UI.outlined(g, at + Vector2(-40, -40 - 3.0 * sin(now * 4.0)), "救命！", UI.SMALL, Color("7fe0ff"), HORIZONTAL_ALIGNMENT_CENTER, 80)
	if t.t > 0.0:
		g.draw_arc(at, 40, -PI / 2, -PI / 2 + TAU * t.t / D.FREE_TIME, 32, Color("7fe0ff"), 4.0)


# 野外的灌木和小芽 (只是畫面): 每一格照位置決定放不放、放哪一個, 巨獸走的路上和泥沼裡不放。
# 畫得淡、偏草地的顏色: 它們是背景, 不能和可以敲的樹、石頭、晶簇搶
# 凱昀 12/12: 東西不要疊在一起、大東西的影子要蓋在前面的小草上 ->
# 先全部收集 (先放的優先: 建築 > 地標 > 樹 > 裝飾 > 草, 和已經放的重疊就不放), 再分兩層畫:
# 小的 (草、裝飾) 和它們的影子先畫, 大的 (樹、地標、建築) 的影子再蓋上去 (影子裡的草會變暗), 最後大的照腳底由上往下畫
static var smalls: Array = []  # [腳底的 y, 位置, 圖, 顏色, 種類]
static var bigs: Array = []
static var taken := {}  # 格子 -> 這一格裡已經放的東西的範圍
const SPOT_CELL := 64
enum { FLAT, ITEM, TREE }  # FLAT: 舊素材的裝飾, 沒有影子; TREE: 森林的樹 (腳下淡影 + 小草)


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
	var r := spot(img, at)
	if not room(r):
		return
	take(r)
	list.append(stand(g_now, Sprites.foot(img, at), at, img) if kind == TREE else [Sprites.foot(img, at), at, img, tint, kind])


# 森林的樹 (凱昀 12/15 提議中: 都能砍): 記進 sim.woods 讓模擬知道哪裡有樹; 砍倒的畫樹樁, 範圍照原本的樹佔, 旁邊的東西不會重排
const STUMP := {"sheet": "v2_stump", "frame": Vector2i(48, 48), "scale": 1}
static var g_now: Game
static var chopping := {}  # 砍到一半的樹 (倒下那一刻才演動畫, 早就倒的不演)


static func stand(g: Game, foot: float, at: Vector2, img: Dictionary) -> Array:
	var k := Vector2i(at)
	if g.sim.cut.get(k, 1.0) <= 0.0:
		if chopping.erase(k):  # 剛剛砍倒
			Items.fell(img, at, "樹")
		var st := Sprites.pick({"d": Sprites.STUMPS.get(img.get("sheet", ""), STUMP)}, "d")
		return [foot, Vector2(at.x, foot - Sprites.dims(st).y / 2.0), st, Color.WHITE, TREE]
	if g.sim.cut.has(k):
		chopping[k] = true
	g.sim.woods[k] = at
	return [foot, at, img, Color.WHITE, TREE]


# 凱昀 12/12: 分布要像野外, 不要每個地方都一樣雜 -> 地圖分成一區一區, 用變化很慢的雜訊決定:
# 低的是石頭地 (石頭多、草少), 中間是草地 (一片一片的花), 高的是樹林 (樹叢、蘑菇、樹樁, 零星的樹)
enum { GRASS, FLOWERS, ROCKS, WOODS }
const ROCKY := -0.18
const LEAFY := 0.18
static var land: FastNoiseLite
static var pools := {}  # "第一張圖_種類" -> 那一組裡這個種類的圖


static func zone(at: Vector2) -> float:
	if land == null:
		land = FastNoiseLite.new()
		land.seed = 7
		land.frequency = 1.0 / 1300.0
	return land.get_noise_2dv(at)


static func kind_of(sheet: String) -> int:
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


static func decor(g: Game, view: Rect2) -> void:
	g_now = g
	smalls.clear()
	bigs.clear()
	taken.clear()
	var mix := g.sim.map == Sprites.MIX_MAP
	var wild := Sprites.DECOR_BY_MAP.has(g.sim.map)  # 凱昀 12/13: 灰燼荒原、黑潮沼澤也和王國平原一樣分區、成片、有森林和草
	if mix:
		buildings(g, view.grow(200.0))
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
			if wild and zone(at) > LEAFY + 0.1 and h / 5 % 5 == 0 and absf(at.y - road) >= FOREST_ROAD:  # 樹林區零星長樹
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
	smalls.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	bigs.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for t in smalls:
		if t[4] != FLAT:
			Sprites.cast(g, t[2], t[1], false, Units.dark)
	for t in smalls:
		Sprites.put(g, t[2], t[1], false, t[3])
	for t in bigs:  # 凱昀 12/13: 樹腳的草要被樹影蓋住 -> 草先畫, 影子再蓋上去
		if t[4] == TREE:
			tufts(g, t[1] + Vector2(0, 18), absi(hash(Vector2i(t[1]))))
	var shade := Color(0.02, 0.05, 0.12, 0.16 * (1.0 - Units.dark))
	for t in bigs:  # 樹林底下的地面比較暗 (樹冠擋光): 每棵樹腳下一大片淡影, 疊在一起時林子中間更暗
		if t[4] == TREE:
			Units.oval(g, Vector2(t[1].x, t[0] - 6.0), 46.0, 18.0, shade)
	for t in bigs:  # 大東西的影子全部先畫: 蓋在地上的草上 (草變暗), 不會蓋到後面那棵樹的葉子
		Sprites.cast(g, t[2], t[1], false, Units.dark, TREE_SHADOW if t[4] == TREE else 1.0)  # 不翻面: 葉子的高光在左上
	for t in bigs:
		Sprites.put(g, t[2], t[1], false, t[3])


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
		var at := foot + Vector2(side * (14.0 + float(k / 17 % 10) + i * 8.0), 2.0 + i * 4.0)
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
			add(bigs, Sprites.pick({"d": entry}, "d"), at, LANDMARK_TINT)


static func building(entry: Dictionary) -> bool:
	return String(entry.sheet).contains("ruin") or String(entry.sheet).contains("house")  # 房子也照建築的間隔放, 不會擠在一起


# 王國平原的路邊第 cx 段有沒有建築 (V2 的廢墟): 每 BUILDING_GAP 最多一棟, 房子才不會擠在一起; 沒有回傳 INF
# 森林每試一個點要問左中右三段, 每幀幾百次; 答案只看 cx、路和河在哪 -> 記下來, Ground 重記水的時候 (換地圖、路換了) 這裡也重記
static var houses := {}  # Vector2(cx, 路) -> building_at 的答案
static var houses_gen := -1  # houses 是在 Ground.wet_gen 第幾次時記的


static func building_at(cx: int, road: float) -> Vector2:
	if houses_gen != Ground.wet_gen or houses.size() > 4000:
		houses.clear()
		houses_gen = Ground.wet_gen
	var key := Vector2(cx, road)
	var at: Variant = houses.get(key)
	if at == null:
		at = house_at(cx, road)
		houses[key] = at
	return at


static func house_at(cx: int, road: float) -> Vector2:
	var h := absi(hash(Vector2i(cx, 41)))
	if h % 100 >= Sprites.BUILDING_CHANCE:
		return Vector2.INF
	var side := 1.0 if h / 7 % 2 == 0 else -1.0
	var at := Vector2((cx + 0.3 + 0.4 * float(h / 100 % 97) / 97.0) * Sprites.BUILDING_GAP, road + side * (240.0 + 70.0 * float(h / 9700 % 89) / 89.0)).round()
	return Vector2.INF if Ground.in_water(at, 150.0) else at


static var ruins: Array = []  # LANDMARKS 王國平原裡的建築 (第一次用到時挑出來)


static func buildings(g: Game, view: Rect2) -> void:
	if ruins.is_empty():
		ruins = Sprites.LANDMARKS.get(Sprites.MIX_MAP, []).filter(building)
		if ruins.is_empty():
			return
	var road := g.sim.beast.y + 75.0
	for cx in range(floori(view.position.x / Sprites.BUILDING_GAP), ceili(view.end.x / Sprites.BUILDING_GAP)):
		var at := building_at(cx, road)
		if at == Vector2.INF:
			continue
		var h := absi(hash(Vector2i(cx, 43)))
		add(bigs, Sprites.pick({"d": ruins[h % ruins.size()]}, "d"), at, LANDMARK_TINT)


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
			if h % 100 >= Sprites.FOREST_CHANCE:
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
static var chops_run := Vector3(INF, INF, 0)  # 記的時候的 sim.grown、戰車的 x、地圖: 長過的數量或戰車往回退表示開了新的一局


static func chopped(g: Game) -> Array:
	var s := g.sim
	var run := Vector3(s.grown, s.beast.x, hash(s.map))
	if run.x < chops_run.x or run.y < chops_run.y - 1.0 or run.z != chops_run.z:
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
static var groves_gen := -1  # groves 是在 Ground.wet_gen 第幾次時記的


static func grove(id: int, h: int, count: int, center: Vector2, road: float, kinds: Array, homes: bool) -> Array:
	if groves_gen != Ground.wet_gen or groves.size() > 400:
		groves.clear()
		groves_gen = Ground.wet_gen
	var key := "%d_%d_%d" % [id, road, kinds.hash()]  # 換地圖 (樹的種類不同) 不會拿到上一張的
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
		g.draw_arc(sim.beast, D.RESONANCE_REACH, 0, TAU, 72, Color(1.0, 0.85, 0.4, 0.14), 2)
	for t: Sim.Tower in Resonance.linked(sim):
		var from := sim.slot_pos(t.slot) + Vector2(0, -20)
		var color: Color = TOWER_COLORS[t.kind].lerp(Color(1.0, 0.85, 0.4), 0.4)
		color.a = 0.16
		g.draw_line(from, sim.hero, color, 2)


const PLAYER_COLORS := [Color("7dff6a"), Color("6ad0ff"), Color("ff9de0"), Color("ffe066")]  # D-019 提議中: 1P～4P 的標示顏色


static func hero(g: Game, now: float) -> void:
	var sim := g.sim
	if sim.down > 0.0:
		Units.hero_n += 1  # 倒下的人不畫, 但還是佔掉自己那一格: 後面的人才不會接到前一位的走路步伐 (1P 倒下時 2P 的腳步會跳一下)
		return
	var p := sim.hero
	Units.hero(g)  # 影子和身體 (view/units.gd)
	bar(g, p + Vector2(0, -30), 40, sim.hero_hp / sim.hero_max, Color("7dff6a"))


# 特效 (武器和塔的攻擊、碎片、傷害數字) 都在 view/fx.gd
static func fx(g: Game) -> void:
	g.fx.draw(g, Time.get_ticks_msec() / 1000.0)


const BEAST_BAR_AT := Vector2(20, -130)  # 戰車塔位上方那條血條的左上角 (相對巨獸) 和大小; view/fx.gd 的反應效果也照這個畫
const BEAST_BAR := Vector2(200, 12)


static func bar(g: Game, at: Vector2, width: float, ratio: float, color: Color) -> void:
	var corner := at - Vector2(width / 2, 0)
	g.draw_rect(Rect2(corner - Vector2(2, 2), Vector2(width + 4, 10)), Color("14101c"))
	g.draw_rect(Rect2(corner, Vector2(width * clampf(ratio, 0.0, 1.0), 6)), color)
