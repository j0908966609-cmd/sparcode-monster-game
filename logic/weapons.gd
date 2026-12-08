extends RefCounted
# 英雄的武器 (自動攻擊)。新增武器: data.gd 的 WEAPONS 加一筆, 這裡加一段 elif

const Sim := preload("res://sim.gd")
const Enemies := preload("res://logic/enemies.gd")


static func axe_reach(s: Sim) -> float:
	return 60.0 + s.weapons.get("旋斧", 0) * 8.0


static func nova_reach(s: Sim) -> float:
	return 110.0 + s.weapons.get("火環", 0) * 20.0


static func attack(s: Sim, delta: float) -> void:
	for w in s.weapons:
		var lv: int = s.weapons[w]
		s.weapon_cd[w] = s.weapon_cd.get(w, 0.0) - delta
		if s.weapon_cd[w] > 0.0:
			continue
		if w == "飛刀":
			var shots_left := 1 + int(lv >= 3) + int(lv >= 5)
			var done := false
			for i in shots_left:
				var e := Enemies.nearest(s, s.hero, 280)
				if e == null:
					break
				s.shots.append([s.hero, e.pos])
				Enemies.hurt(s, e, (12.0 + 4.0 * (lv - 1)) * s.power, s.hero)
				done = true
			if done:
				s.weapon_cd[w] = 0.5
				s.sounds.append("knife")
		elif w == "旋斧":
			s.weapon_cd[w] = 0.35
			var reach := axe_reach(s)
			for e in s.enemies.duplicate():
				var d := s.hero.distance_to(e.pos)
				if d < reach + 18 and d > reach - 30:
					Enemies.hurt(s, e, (5.0 + 2.5 * lv) * s.power, s.hero)
		elif w == "落雷":
			var near := s.enemies.filter(func(e: Sim.Enemy) -> bool: return s.hero.distance_to(e.pos) < 420)
			if near.is_empty():
				continue
			s.weapon_cd[w] = 2.2
			for i in mini(lv, near.size()):
				var e: Sim.Enemy = near[s.rng.randi() % near.size()]
				s.shots.append([e.pos + Vector2(0, -320), e.pos])
				Enemies.hurt(s, e, 26.0 * s.power)
			s.quake = maxf(s.quake, 3.0)
			s.sounds.append("zap")
		elif w == "火環":
			s.weapon_cd[w] = 3.0
			s.bursts.append([s.hero, nova_reach(s)])
			for e in s.enemies.duplicate():
				if s.hero.distance_to(e.pos) < nova_reach(s):
					Enemies.hurt(s, e, (10.0 + 5.0 * lv) * s.power, s.hero)
			s.sounds.append("boom")
		elif w == "長矛":
			var first := Enemies.nearest(s, s.hero, 320)
			if first == null:
				continue
			s.weapon_cd[w] = 1.3
			var dir := s.hero.direction_to(first.pos)
			var length := 320.0 + 30.0 * lv
			s.shots.append([s.hero, s.hero + dir * length])
			for e in s.enemies.duplicate():
				var off: Vector2 = e.pos - s.hero
				var along := off.dot(dir)
				if along > 0.0 and along < length and absf(off.cross(dir)) < 24.0:
					Enemies.hurt(s, e, (14.0 + 5.0 * (lv - 1)) * s.power, s.hero)
			s.sounds.append("knife")
