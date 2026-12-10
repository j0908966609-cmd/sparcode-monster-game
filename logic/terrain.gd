extends RefCounted
# 地形：黑潮沼澤的泥沼 (英雄和怪走進去會變慢)

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")


# 沿著巨獸的路往前長泥沼, 太後面的丟掉 (清單一直很短, 每幀查很便宜)
static func grow(s: Sim) -> void:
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
