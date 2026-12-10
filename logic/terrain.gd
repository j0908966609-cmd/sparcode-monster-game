extends RefCounted
# 地形：黑潮沼澤的泥沼 (英雄和怪走進去會變慢)、灰燼荒原的火裂縫 (定時噴火, 站在上面會受傷)

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Hero := preload("res://logic/hero.gd")
const Enemies := preload("res://logic/enemies.gd")


# 沿著巨獸的路往前長泥沼, 太後面的丟掉 (清單一直很短, 每幀查很便宜)
static func grow(s: Sim) -> void:
	if D.MAPS[s.map].get("vents", false):
		while s.vent_x < s.beast.x + 1600:
			s.vent_x += s.rng.randf_range(D.VENT_GAP * 0.6, D.VENT_GAP * 1.4)
			var side := 1.0 if s.rng.randf() < 0.5 else -1.0
			s.vents.append(Vector2(s.vent_x, s.beast.y + side * s.rng.randf_range(D.VENT_REACH + 140.0, 600.0)))  # 不壓在巨獸的路上
		while not s.vents.is_empty() and s.vents[0].x < s.beast.x - 1600:
			s.vents.pop_front()
	if not D.MAPS[s.map].mud:
		return
	while s.mud_x < s.beast.x + 1600:
		s.mud_x += s.rng.randf_range(D.MUD_GAP * 0.6, D.MUD_GAP * 1.4)
		var side := 1.0 if s.rng.randf() < 0.5 else -1.0
		s.mud.append(Vector2(s.mud_x, s.beast.y + side * s.rng.randf_range(D.MUD_REACH + 40.0, 600.0)))  # 不壓在巨獸的路上
	while not s.mud.is_empty() and s.mud[0].x < s.beast.x - 1600:
		s.mud.pop_front()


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
			Enemies.hurt(s, e, D.VENT_FOE * delta)


static func on_vent(s: Sim, at: Vector2) -> bool:
	for v in s.vents:
		if at.distance_squared_to(v) < D.VENT_REACH * D.VENT_REACH:
			return true
	return false
