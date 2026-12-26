extends RefCounted
# 地形：黑潮沼澤的泥沼 (英雄和怪走進去會變慢)、灰燼荒原的火裂縫 (定時噴火, 站在上面會受傷)

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Hero := preload("res://logic/hero.gd")
const Enemies := preload("res://logic/enemies.gd")


const GROW_PAST := 1900.0  # 離跑最前面的英雄這麼遠才長, 和晶簇一樣 (logic/gather.gd): 英雄跑在戰車前面很遠時, 才不會在畫面裡憑空冒出來


# 沿著巨獸的路往前長泥沼, 太後面的丟掉 (清單一直很短, 每幀查很便宜)
static func grow(s: Sim) -> void:
	var ahead := maxf(s.beast.x + 1600, s.lead_x() + GROW_PAST)
	for list in [s.vents, s.mud]:
		while not list.is_empty() and list[0].x < s.beast.x - 1600:
			list.pop_front()
	if D.MAPS[s.map].get("vents", false):
		while s.vent_x < ahead:
			s.vent_x += s.rng.randf_range(D.VENT_GAP * 0.6, D.VENT_GAP * 1.4)
			var side := 1.0 if s.rng.randf() < 0.5 else -1.0
			s.vents.append(Vector2(s.vent_x, s.lane(s.vent_x) + side * s.rng.randf_range(D.VENT_REACH + 140.0, 600.0)))  # 不壓在巨獸的路上
	if not D.MAPS[s.map].mud:
		return
	while s.mud_x < ahead:
		s.mud_x += s.rng.randf_range(D.MUD_GAP * 0.6, D.MUD_GAP * 1.4)
		var side := 1.0 if s.rng.randf() < 0.5 else -1.0
		s.mud.append(Vector2(s.mud_x, s.lane(s.mud_x) + side * s.rng.randf_range(D.MUD_REACH + 40.0, 600.0)))  # 不壓在巨獸的路上


# 站在泥沼裡的速度倍率
static func slow_at(s: Sim, at: Vector2) -> float:
	for m in s.mud:
		if at.distance_squared_to(m) < D.MUD_REACH * D.MUD_REACH:
			return D.MUD_SLOW
	return 1.0


# 火裂縫現在的狀態: "idle" 沒事、"warn" 發紅預告、"on" 噴火中
static func vent_state(s: Sim) -> String:
	var t := s.vent_clock
	if t >= D.VENT_EVERY - D.VENT_ON:
		return "on"
	if t >= D.VENT_EVERY - D.VENT_ON - D.VENT_WARN:
		return "warn"
	return "idle"


# 噴火時, 站在裂縫上的英雄 (每位玩家) 和怪受傷
static func burn(s: Sim, delta: float) -> void:
	if s.vents.is_empty():
		return
	s.vent_clock = fmod(s.vent_clock + delta, D.VENT_EVERY)
	if vent_state(s) != "on":
		return
	for p in s.party():
		s.swap(p)
		if s.down <= 0.0 and on_vent(s, s.hero):
			Hero.hurt(s, D.VENT_HERO * delta)
		s.swap(p)
	for e in s.enemies.duplicate():
		if on_vent(s, e.pos) and not Enemies.is_boss(e.kind):
			Enemies.hurt(s, e, D.VENT_FOE * delta, null, true)


static func on_vent(s: Sim, at: Vector2) -> bool:
	for v in s.vents:
		if at.distance_squared_to(v) < D.VENT_REACH * D.VENT_REACH:
			return true
	return false


# 王國平原的河、湖在哪 (view/ground.gd 照這個畫圖)。凱昀 12/15: 可以砍的樹、敲的石頭不要長在水上
# 離 x 最近的那條河: [第幾條, 中心 x]
static func river_at(x: float) -> Array:
	var n := roundi((x - D.RIVER_AT) / D.RIVER_EVERY)
	return [n, n * D.RIVER_EVERY + D.RIVER_AT]


static var dry := Vector2.INF  # 從哪裡到哪裡沒有湖: 路正在彎 (logic/trip.gd)


# 沿著路第 cx 格的湖: [第幾張, 中心]; 這格沒有湖、路正在彎或太靠近河回傳 [] (road: 路中間的 y)
static func lake(cx: int, road: float) -> Array:
	var h := absi(hash(Vector2i(cx, 5)))
	if h % 100 >= D.LAKE_CHANCE:
		return []
	var k := h / 100 % D.LAKE_SIZES.size()
	var size: Vector2 = D.LAKE_SIZES[k]
	var side := 1.0 if h / 13 % 2 == 0 else -1.0
	var at := Vector2((cx + 0.3 + 0.4 * float(h / 1100 % 97) / 97.0) * D.LAKE_GAP, road + side * (D.LAKE_ROAD + size.y / 2.0 + 90.0 * float(h / 9700 % 89) / 89.0)).round()
	if absf(at.x - river_at(at.x)[1]) < size.x / 2.0 + D.RIVER_HALF + 60.0 or at.x + size.x / 2.0 > dry.x and at.x - size.x / 2.0 < dry.y:
		return []
	return [k, at]


# at 離河、湖 margin 以內 (河看整條的寬度、湖看橢圓: 比圖上真的水寬一點, 寧可多讓開)
static func wet(s: Sim, at: Vector2, margin := 40.0) -> bool:
	var old := not s.was.is_empty() and at.x < s.seam + 512.0  # 換地圖後, 後面那一段還是上一站的地
	if (s.was.map if old else s.map) != D.WATER_MAP:
		return false
	var road: float = s.was.y if old else s.beast.y if s.was.is_empty() else s.road_to
	var half := D.RIVER_ROAD.x if absf(at.y - road - D.ROAD_MID) < D.RIVER_ROAD.y else D.RIVER_HALF
	if absf(at.x - river_at(at.x)[1]) < half + margin:
		return true
	var c := floori(at.x / D.LAKE_GAP)
	for dx in [-1, 0, 1]:
		var l := lake(c + dx, road + D.ROAD_MID)
		if not l.is_empty() and ((at - (l[1] as Vector2)) / ((D.LAKE_SIZES[l[0]] as Vector2) / 2.0 + Vector2(margin, margin))).length() < 1.0:
			return true
	return false
