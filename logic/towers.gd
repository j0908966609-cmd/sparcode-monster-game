extends RefCounted
# 巨獸背上的塔：塔位、蓋塔、升級、自動射擊

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Enemies := preload("res://logic/enemies.gd")


static func slot_pos(s: Sim, i: int) -> Vector2:
	return s.beast + D.SLOTS[i]


static func slot_near_hero(s: Sim) -> int:
	if s.down > 0.0:
		return -1
	for i in D.SLOTS.size():
		if s.hero.distance_to(slot_pos(s, i)) < D.SLOT_REACH:
			return i
	return -1


static func tower_at(s: Sim, slot: int) -> Sim.Tower:
	for t in s.towers:
		if t.slot == slot:
			return t
	return null


static func upgrade_cost(t: Sim.Tower) -> int:
	return int(D.TOWERS[t.kind].cost * (0.8 + 0.6 * t.lv))


# 在英雄所在的塔位蓋塔; 已經有塔就升級。成功回傳 true
static func build(s: Sim, kind: String) -> bool:
	var slot := slot_near_hero(s)
	if slot < 0 or s.state != "play":
		return false
	var t := tower_at(s, slot)
	if t != null:
		if t.lv >= D.TOWER_MAX_LV or s.stored < upgrade_cost(t):
			return false
		s.stored -= upgrade_cost(t)
		t.lv += 1
	else:
		var cost: int = D.TOWERS[kind].cost
		if s.stored < cost:
			return false
		s.stored -= cost
		t = Sim.Tower.new()
		t.kind = kind
		t.slot = slot
		s.towers.append(t)
	s.sounds.append("build")
	return true


static func splash(t: Sim.Tower) -> float:
	return D.TOWERS[t.kind].splash * (1.0 + D.SPLASH_PER_LV * (t.lv - 1))


static func run(s: Sim, delta: float) -> void:
	for t in s.towers:
		var info: Dictionary = D.TOWERS[t.kind]
		t.cd -= delta
		if t.cd > 0.0:
			continue
		var from := slot_pos(s, t.slot)
		var e := Enemies.nearest(s, from, info.reach)
		if e == null:
			continue
		t.cd = info.cd
		var amount: float = info.power * (1.0 + 0.5 * (t.lv - 1))
		s.shots.append([from, e.pos])
		var at := e.pos
		if info.splash > 0.0:
			var r := splash(t)
			s.bursts.append([at, r])
			s.sounds.append("boom")
			s.quake = maxf(s.quake, 3.0)
			for other in s.enemies.duplicate():
				if at.distance_to(other.pos) < r:
					Enemies.hurt(s, other, amount, from)
		else:
			Enemies.hurt(s, e, amount, from)
