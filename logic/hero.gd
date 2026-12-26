extends RefCounted
# 英雄：移動、存養分、受傷、倒下與復活

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Terrain := preload("res://logic/terrain.gd")
const Deck := preload("res://logic/deck.gd")
const Collide := preload("res://logic/collide.gd")


static func move(s: Sim, delta: float, dir: Vector2) -> void:
	if s.down > 0.0:
		s.down -= delta
		if s.down <= 0.0:
			s.hero = s.beast + Vector2(0, 140)
			s.hero_hp = s.hero_max
			s.guard = D.REVIVE_GUARD
		return
	s.guard = maxf(0.0, s.guard - delta)
	if s.air > 0.0:
		Deck.fly(s, delta)
	else:
		Deck.lean(s, dir, delta)
	if s.air <= 0.0:
		var was := s.hero
		s.hero = Deck.walk(s, dir.limit_length(1.0) * s.hero_speed * Terrain.slow_at(s, s.hero) * delta, s.ride)  # D-055 提議中: 車身擋人, 從樓梯上車
		s.hero = Collide.hero(s, s.hero, was)  # 撞到樹幹、石頭、岩壁被擋住 (D-064、D-072 提議中)
	if s.hero_hp > 0.0:
		s.hero_hp = minf(s.hero_max, s.hero_hp + s.regen * delta)
	if s.hero.distance_to(s.beast) < D.BEAST_REACH and s.carried > 0:
		s.stored += s.carried
		s.carried = 0
		s.sounds.append("store")
		s.got.append(["store", s.hero])
	if s.hero_hp <= 0.0:
		s.down = D.HERO_DOWN
		s.air = 0.0
		s.rail = 0.0
		s.carried = s.carried / 2  # 倒下掉一半
		s.sounds.append("down")


static func hurt(s: Sim, amount: float) -> void:
	if s.guard > 0.0:  # 剛復活
		return
	s.hero_hp -= amount * (1.0 - s.armor)
	if s.hero_hit <= 0.0:
		s.hero_hit = 0.25
		s.quake = maxf(s.quake, 4.0)
		s.sounds.append("hurt")
