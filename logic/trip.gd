extends RefCounted
# 換地圖的一路 (D-073 提議中): 選好下一站 → 大家自己爬上巨獸 → 巨獸快步走, 路往上或往下彎, 沿路從上一站的地慢慢換成下一站的 → 到了才照常開始。
# 路上不打怪、不扣時間; 按任何鍵走更快 (s.hurry)

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Deck := preload("res://logic/deck.gd")
const Gather := preload("res://logic/gather.gd")
const Terrain := preload("res://logic/terrain.gd")
const Chest := preload("res://logic/chest.gd")
const Npc := preload("res://logic/npc.gd")

const AHEAD := 1300.0  # 路從戰車前面多遠開始彎 (畫面外)
const BEND := 2000.0  # 彎多長
const TURN := 200.0  # 往上、往下多少
const BLEND := 1024.0  # 兩張地圖交雜的那一段多寬 (地面圖一塊的寬度, view/ground.gd)
const PAST := 500.0  # 彎完再走多遠才停
const FAST := 620.0  # 最快每秒走多遠
const HURRY := 2.5
const CLIMB_MOST := 7.0  # 爬最多等幾秒, 還沒上去的直接坐好


# 選了 fork 裡的第 i 條路: 前面看不到的地方換成新的一站
static func start(s: Sim, i: int) -> void:
	var from := s.beast.x + AHEAD
	var seam := 0.0
	while true:  # 兩張地圖接起來的地方: 對齊地面圖, 整段彎路不碰到河 (橋是直的)
		seam = ceilf((from + (BEND - BLEND) / 2.0) / BLEND) * BLEND
		var mid := seam + BLEND / 2.0
		var river: float = Terrain.river_at(mid)[1]
		if absf(river - mid) > BEND / 2.0 + D.RIVER_HALF + 60.0:
			break
		from += BLEND
	s.was = {"map": s.map, "node": s.node, "y": s.beast.y}
	s.seam = seam
	s.bend = Vector2(seam + (BLEND - BEND) / 2.0, seam + (BLEND + BEND) / 2.0)
	s.road_to = s.beast.y + (0.0 if s.fork.size() < 2 else -TURN if i == 0 else TURN)
	s.node = s.fork[i]
	s.map = s.route[s.node].map
	s.fork = []
	Terrain.dry = s.bend
	s.trip = 0.001
	s.hurry = false
	for x in s.sites.duplicate():
		if x.state == "follow":  # 跟著走的人先上車
			s.sites.erase(x)
			Npc.board(s, x.who)
		else:
			Npc.leave(s, x)
	s.enemies.clear()
	s.bolts.clear()
	s.zones.clear()
	s.squad = []
	for p in s.party():  # 地上還沒撿的都帶走
		s.swap(p)
		if s.hero.distance_to(s.beast) > 750.0:  # 走太遠的先叫回來
			s.hero = s.beast + Vector2(Deck.LADDER + 90.0 + 34.0 * p, 170.0) - Deck.FEET
		if s.down <= 0.0:
			for g in s.gems.size():
				s.gems[g] = s.hero
			for o in s.orbs.size():
				s.orbs[o] = s.hero
			Gather.collect(s, 0.0)
		s.swap(p)
	while not s.chests.is_empty():
		s.chests.pop_back()
		Chest.open(s)
	var edge := s.bend.x
	s.crystals = s.crystals.filter(func(c: Dictionary) -> bool: return c.pos.x < edge)
	s.mud.assign(s.mud.filter(func(m: Vector2) -> bool: return m.x < edge))
	s.vents.assign(s.vents.filter(func(m: Vector2) -> bool: return m.x < edge))
	for k: Vector2i in s.woods.keys():
		if s.woods[k].x > edge:
			s.woods.erase(k)
	s.mud_x = seam + BLEND
	s.vent_x = s.mud_x
	s.vent_clock = 0.0  # 從頭算一輪: 新的火裂縫不會一出現就在噴
	s.site_next = s.bend.y + PAST + 600.0
	Gather.spawn_crystals(s, edge, s.bend.y + PAST + Gather.GROW_PAST)  # 一次長滿到停下來看得到的範圍


# 第 p 位坐在巨獸背上的哪裡 (腳底, 相對巨獸)
static func seat(p: int) -> Vector2:
	return Deck.SADDLE.get_center() + Vector2(-36.0 + 24.0 * p, 6.0 if p % 2 == 0 else -10.0)


static func run(s: Sim, delta: float) -> void:
	if s.hurry:
		delta *= HURRY
	s.trip += delta
	var up := true
	for p in s.party():
		s.swap(p)
		up = climb(s, p, delta) and up
		s.swap(p)
	s.ride = 0.0
	if not up:
		s.trip = minf(s.trip, CLIMB_MOST)
		return
	s.pace = minf(minf(FAST, s.pace + 420.0 * delta), 70.0 + (s.bend.y + PAST - s.beast.x) * 1.3)  # 慢慢起步, 快到了慢慢停
	var to := Vector2(minf(s.beast.x + s.pace * delta, s.bend.y + PAST), 0.0)
	to.y = s.lane(to.x)
	var by := to - s.beast
	s.beast = to
	s.ride = by.x
	for p in s.party():
		s.swap(p)
		s.hero += by
		s.swap(p)
	for i in s.pickups.size():  # 地上的道具跟著帶到下一站
		s.pickups[i].pos = s.beast + Vector2(-60.0 + 40.0 * i, 230.0)
	if s.beast.x >= s.bend.y + PAST:
		s.trip = 0.0
		s.pace = 0.0
		s.ride = 0.0
		s.rest = D.DAWN_REST
	Gather.grow_ahead(s)
	Terrain.grow(s)


# 從 a (腳底, 相對巨獸) 走到巨獸梯子的下一個轉彎點: 車上的先下樓梯, 車後面的從旁邊繞到前面, 再沿著路走到梯子
static func round_to_ladder(s: Sim, a: Vector2) -> Vector2:
	if absf(a.x - Deck.LADDER) < 6.0 and a.y >= Deck.LADDER_FOOT - 1.0:
		return a + Vector2(0, -20)
	var front := maxf(Deck.foot(s), Deck.LADDER_FOOT) + 10.0
	if a.y >= front - 1.0:
		return Vector2(Deck.LADDER, front)
	if Deck.aboard(s, a):
		var lane: float = D.WAGON_STAIRS[s.wagon_lv]
		return Vector2(lane, front) if absf(a.x - lane) < Deck.HALF - 2.0 else Vector2(lane, a.y)
	var y := a.y
	while y < front and Deck.can_stand(s, Vector2(a.x, y)):
		y += Deck.STEP
	if y >= front:
		return Vector2(a.x, front)
	var left := Deck.block(s).position.x - 16.0
	var right := Deck.BULK.end.x + 16.0
	return Vector2(left if a.x - left < right - a.x else right, a.y)


# 這位爬上巨獸坐好了沒 (倒下的人由大家抬上去)
static func climb(s: Sim, p: int, delta: float) -> bool:
	var goal := s.beast + seat(p) - Deck.FEET
	s.air = 0.0
	if s.down > 0.0 or s.trip >= CLIMB_MOST:
		s.hero = goal
		return true
	if s.hero.distance_to(goal) < 5.0:
		return true
	var a := s.hero + Deck.FEET - s.beast
	var to := goal
	if not Deck.on_beast(a):
		to = s.beast + round_to_ladder(s, a) - Deck.FEET
	elif not Deck.SADDLE.has_point(a):
		to = s.hero + Vector2(0, -20)
	s.hero = Deck.walk(s, s.hero.direction_to(to) * minf(s.hero.distance_to(to), D.HERO_SPEED * 1.5 * delta))
	return false
