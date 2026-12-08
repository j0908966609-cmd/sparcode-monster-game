extends RefCounted
# 敵人：生成、移動、吐酸、受傷與死亡

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Hero := preload("res://logic/hero.gd")


static func scale(s: Sim) -> float:
	return 1.0 + 0.45 * (s.day - 1)


static func add(s: Sim, kind: String, pos: Vector2) -> void:
	if s.enemies.size() >= D.ENEMY_CAP:
		return
	var e := Sim.Enemy.new()
	e.kind = kind
	e.pos = pos
	e.max_hp = D.ENEMIES[kind].hp * scale(s)
	e.hp = e.max_hp
	e.cd = s.rng.randf_range(0.5, D.SPIT_EVERY)
	s.enemies.append(e)


static func spawn(s: Sim, delta: float) -> void:
	if s.night:
		s.wave_cd -= delta
		if s.wave_cd > 0.0:
			return
		s.wave_cd = 7.0
		var side := s.rng.randf() * TAU  # 每一波從一個方向湧來
		var count := 5 + s.day * s.day * 2
		for i in count:
			var at := s.beast + Vector2.from_angle(side + s.rng.randf_range(-0.6, 0.6)) * s.rng.randf_range(650, 800)
			var roll := s.rng.randf()
			var kind := "爬行者"
			if roll < 0.12 + 0.03 * s.day:
				kind = "重甲"
			elif roll < 0.35:
				kind = "衝鋒者"
			elif roll < 0.5 and s.day >= 2:
				kind = "吐酸者"
			add(s, kind, at)
	else:
		s.spawn_cd -= delta
		if s.spawn_cd > 0.0:
			return
		s.spawn_cd = maxf(0.8, 2.6 - s.day * 0.3)
		# 白天零星的怪, 離巨獸越遠越多
		var far := clampf(s.hero.distance_to(s.beast) / 600.0, 0.0, 1.5)
		for i in 1 + int(far * 1.5):
			var at := s.hero + Vector2.from_angle(s.rng.randf() * TAU) * s.rng.randf_range(450, 600)
			add(s, "吐酸者" if s.rng.randf() < 0.2 and s.day >= 2 else "爬行者", at)


static func move(s: Sim, delta: float) -> void:
	for e in s.enemies:
		var info: Dictionary = D.ENEMIES[e.kind]
		e.flash = maxf(0.0, e.flash - delta)
		if e.kb != Vector2.ZERO:
			e.pos += e.kb * delta
			e.kb = e.kb.move_toward(Vector2.ZERO, 1400 * delta)
		if not s.night and s.down > 0.0:
			continue  # 白天的怪只追英雄; 英雄倒下時原地等
		var chase: bool = info.chase and s.down <= 0.0 and (e.pos.distance_to(s.hero) < D.CHASE_RANGE or not s.night)
		var target := s.hero if chase else s.beast
		var dist := e.pos.distance_to(target)
		if e.kind == "吐酸者" and chase:
			e.cd -= delta
			if dist < D.SPIT_RANGE and e.cd <= 0.0:
				e.cd = D.SPIT_EVERY
				var b := Sim.Bolt.new()
				b.pos = e.pos
				b.vel = e.pos.direction_to(s.hero) * 170
				s.bolts.append(b)
			if dist < D.SPIT_RANGE * 0.8:
				continue  # 保持距離
		e.pos += e.pos.direction_to(target) * info.speed * delta
		if target == s.hero and dist < info.size + 14:
			Hero.hurt(s, info.hit * delta)
		elif target == s.beast and dist < 90:
			s.beast_hp -= info.hit * delta


static func move_bolts(s: Sim, delta: float) -> void:
	for b in s.bolts:
		b.pos += b.vel * delta
		b.t -= delta
		if s.down <= 0.0 and b.pos.distance_to(s.hero) < 16:
			Hero.hurt(s, D.ENEMIES["吐酸者"].hit)
			b.t = 0.0
	s.bolts = s.bolts.filter(func(b: Sim.Bolt) -> bool: return b.t > 0.0)


# from: 攻擊從哪裡來, 怪會往反方向退; 不給就不退
static func hurt(s: Sim, e: Sim.Enemy, amount: float, from = null) -> void:
	e.hp -= amount
	e.flash = 0.1
	if s.hits.size() < 80:
		s.hits.append([e.pos, amount])
	s.sounds.append("hit")
	if from != null and from != e.pos:
		e.kb = (e.pos - from).normalized() * minf(120.0 + amount * 10.0, 420.0)
	if e.hp <= 0.0:
		s.enemies.erase(e)
		for i in D.ENEMIES[e.kind].xp:
			s.gems.append(e.pos + Vector2(s.rng.randf_range(-10, 10), s.rng.randf_range(-10, 10)))
		s.pops.append(e.pos)
		s.sounds.append("kill")
		if e.pos.distance_to(s.hero) < 320:
			s.quake = maxf(s.quake, 1.5)


static func nearest(s: Sim, from: Vector2, reach: float) -> Sim.Enemy:
	var best: Sim.Enemy = null
	var best_d := reach
	for e in s.enemies:
		var d := from.distance_to(e.pos)
		if d < best_d:
			best = e
			best_d = d
	return best
