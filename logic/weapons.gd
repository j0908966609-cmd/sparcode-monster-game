extends RefCounted
# 英雄的武器 (自動攻擊)。新增武器: data.gd 的 WEAPONS 加一筆, 這裡加一段 elif; 進化寫在 EVOLVED, 配對的被動寫在 EVOLVE_WITH

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Enemies := preload("res://logic/enemies.gd")
const Resonance := preload("res://logic/resonance.gd")


static func evolved(s: Sim, w: String) -> bool:
	return s.evolved.has(w)


# 進化的條件湊齊了沒: 滿級、還沒進化、身上有配對的被動 (還要開一個寶箱, 見 logic/chest.gd)
static func can_evolve(s: Sim, w: String) -> bool:
	return s.weapons.get(w, 0) >= D.WEAPON_MAX_LV and not evolved(s, w) and D.EVOLVE_WITH.has(w) and s.passives.has(D.EVOLVE_WITH[w])


static func evolve(s: Sim, w: String) -> bool:
	if not can_evolve(s, w):
		return false
	s.evolved[w] = true
	return true


static func axe_reach(s: Sim) -> float:
	return 60.0 + s.weapons.get("旋斧", 0) * 8.0 + (40.0 if evolved(s, "旋斧") else 0.0)


static func nova_reach(s: Sim) -> float:
	return 110.0 + s.weapons.get("火環", 0) * 20.0


# 這把武器的傷害倍率: 全身的力量 × 和塔的共鳴
static func power_of(s: Sim, w: String) -> float:
	return s.power * Resonance.weapon_mul(s, w)


# 給畫面認的名字: 武器名, 進化後多一個「+」(只給畫面挑特效用, 不影響結果)
static func look(s: Sim, w: String) -> String:
	return w + "+" if evolved(s, w) else w


static func attack(s: Sim, delta: float) -> void:
	for w in s.weapons:
		var lv: int = s.weapons[w]
		s.weapon_cd[w] = s.weapon_cd.get(w, 0.0) - delta * s.haste
		if s.weapon_cd[w] > 0.0:
			continue
		if w == "飛刀":
			var shots_left := 5 if evolved(s, w) else 1 + int(lv >= 3)
			var done := false
			for i in shots_left:
				var e := Enemies.nearest(s, s.hero, 280)
				if e == null:
					break
				s.shots.append([s.hero, e.pos, look(s, w)])
				Enemies.hurt(s, e, (12.0 + 4.0 * (lv - 1)) * power_of(s, w), s.hero)
				done = true
			if done:
				s.weapon_cd[w] = 0.35 if evolved(s, w) else 0.5
				s.sounds.append("knife")
		elif w == "連鎖閃電":
			chain(s, w, lv)
		elif w == "毒池":
			poison(s, w, lv)
		elif w == "寒霜":
			frost(s, w, lv)
		elif w == "迴旋鏢":
			boomerang(s, w, lv)
		elif w == "血鐮":
			scythe(s, w, lv)
		elif w == "隕石":
			meteor(s, w, lv)
		elif w == "聖光":
			holy(s, w, lv)
		elif w == "旋斧":
			s.weapon_cd[w] = 0.35
			var reach := axe_reach(s)
			var cut := false  # 只給聲音用: 砍到才響
			for e in s.enemies.duplicate():
				var d := s.hero.distance_to(e.pos)
				if d < reach + 18 and d > reach - 30:
					Enemies.hurt(s, e, (5.0 + 2.5 * lv) * (1.5 if evolved(s, w) else 1.0) * power_of(s, w), s.hero)
					cut = true
			if cut:
				s.sounds.append("axe")
		elif w == "落雷":
			var near := s.enemies.filter(func(e: Sim.Enemy) -> bool: return s.hero.distance_to(e.pos) < 420)
			if near.is_empty():
				continue
			s.weapon_cd[w] = 2.2
			var storm := evolved(s, w)
			for i in mini(8 if storm else lv, near.size()):
				var e: Sim.Enemy = near[s.rng.randi() % near.size()]
				var at := e.pos
				s.shots.append([at + Vector2(0, -320), at, look(s, w)])
				Enemies.hurt(s, e, 26.0 * power_of(s, w))
				if storm:  # 落點爆開
					s.bursts.append([at, 50.0, Color(1.0, 0.6, 0.2), 0.25, look(s, w)])
					for o in s.enemies.duplicate():
						if o != e and o.pos.distance_to(at) < 50.0:
							Enemies.hurt(s, o, 13.0 * power_of(s, w))
			s.quake = maxf(s.quake, 3.0)
			s.sounds.append("thunder")
		elif w == "火環":
			s.weapon_cd[w] = 1.5 if evolved(s, w) else 3.0
			s.bursts.append([s.hero, nova_reach(s), Color(1.0, 0.6, 0.2), 0.25, look(s, w)])
			for e in s.enemies.duplicate():
				if s.hero.distance_to(e.pos) < nova_reach(s):
					Enemies.hurt(s, e, (10.0 + 5.0 * lv) * power_of(s, w), s.hero)
			s.sounds.append("nova")
		elif w == "長矛":
			var first := Enemies.nearest(s, s.hero, 320)
			if first == null:
				continue
			s.weapon_cd[w] = 1.3
			var aim := s.hero.direction_to(first.pos)
			var length := 320.0 + 30.0 * lv
			var dirs := [aim.rotated(-0.45), aim, aim.rotated(0.45)] if evolved(s, w) else [aim]
			for dir: Vector2 in dirs:
				s.shots.append([s.hero, s.hero + dir * length, look(s, w)])
				for e in s.enemies.duplicate():
					var off: Vector2 = e.pos - s.hero
					var along := off.dot(dir)
					if along > 0.0 and along < length and absf(off.cross(dir)) < 24.0:
						Enemies.hurt(s, e, (14.0 + 5.0 * (lv - 1)) * power_of(s, w), s.hero)
			s.sounds.append("spear")


# 打最近的怪, 再跳到附近還沒打過的怪
static func chain(s: Sim, w: String, lv: int) -> void:
	var e := Enemies.nearest(s, s.hero, 300)
	if e == null:
		return
	var big := evolved(s, w)
	s.weapon_cd[w] = 1.6
	Enemies.chain(s, e, s.hero, 12 if big else 2 + lv, 200.0 if big else 140.0, (10.0 + 3.0 * lv) * power_of(s, w), look(s, w))
	s.sounds.append("zap")


# 在附近隨機一隻怪腳下留一灘毒
static func poison(s: Sim, w: String, lv: int) -> void:
	var near := s.enemies.filter(func(e: Sim.Enemy) -> bool: return s.hero.distance_to(e.pos) < 360)
	if near.is_empty():
		return
	var big := evolved(s, w)
	s.weapon_cd[w] = 2.0 if big else 3.0
	var e: Sim.Enemy = near[s.rng.randi() % near.size()]
	s.zones.append({"pos": e.pos, "r": (60.0 + 8.0 * lv) * (1.6 if big else 1.0), "t": 5.0 if big else 3.0, "dps": (6.0 + 3.0 * lv) * power_of(s, w), "tick": 0.0})
	s.sounds.append("poison")


# 毒池每 0.5 秒傷一次裡面的怪, 時間到消失
static func tick_zones(s: Sim, delta: float) -> void:
	for z in s.zones:
		z.t -= delta
		z.tick -= delta
		if z.tick > 0.0:
			continue
		z.tick = 0.5
		for e in s.enemies.duplicate():
			if e.pos.distance_to(z.pos) < z.r:
				Enemies.hurt(s, e, z.dps * 0.5)
	s.zones = s.zones.filter(func(z: Dictionary) -> bool: return z.t > 0.0)


# 寒氣: 小傷害並減速
static func frost(s: Sim, w: String, lv: int) -> void:
	var big := evolved(s, w)
	var reach := 130.0 + 10.0 * lv
	var any := false
	for e in s.enemies.duplicate():
		if s.hero.distance_to(e.pos) < reach:
			any = true
			Enemies.apply_slow(e, 4.0 if big else 2.0 + 0.4 * lv, 0.15 if big else 0.5)
			Enemies.hurt(s, e, (4.0 + 2.0 * lv) * power_of(s, w))
	if not any:
		return
	s.weapon_cd[w] = 2.5
	s.bursts.append([s.hero, reach, Color(0.55, 0.85, 1.0), 0.25, look(s, w)])
	s.sounds.append("frost")


# 迴旋鏢: 一直線飛出去再飛回來, 線上的怪來回各中一次; 進化 (雙月刃) 前後各丟一支
static func boomerang(s: Sim, w: String, lv: int) -> void:
	var first := Enemies.nearest(s, s.hero, 300)
	if first == null:
		return
	var big := evolved(s, w)
	s.weapon_cd[w] = 1.4
	var aim := s.hero.direction_to(first.pos)
	var length := 240.0 + 20.0 * lv + (80.0 if big else 0.0)
	for dir: Vector2 in ([aim, -aim] if big else [aim]):
		s.shots.append([s.hero, s.hero + dir * length, look(s, w)])
		for e in s.enemies.duplicate():
			var off: Vector2 = e.pos - s.hero
			var along := off.dot(dir)
			if along > 0.0 and along < length and absf(off.cross(dir)) < 26.0:
				for pass_ in 2:  # 去一次、回一次
					Enemies.hurt(s, e, (9.0 + 3.0 * (lv - 1)) * power_of(s, w))
	s.sounds.append("boomerang")


# 血鐮: 朝最近的怪揮出 120 度扇形, 每砍中一隻回血 (每次最多回 5 隻份); 進化 (血月鐮) 變一整圈、每隻回 2
static func scythe(s: Sim, w: String, lv: int) -> void:
	var reach := 110.0 + 10.0 * lv
	var first := Enemies.nearest(s, s.hero, reach)
	if first == null:
		return
	var big := evolved(s, w)
	s.weapon_cd[w] = 1.0
	var aim := s.hero.direction_to(first.pos)
	var hit := 0
	for e in s.enemies.duplicate():
		var off: Vector2 = e.pos - s.hero
		if off.length() < reach and (big or absf(aim.angle_to(off)) < PI / 3.0):
			Enemies.hurt(s, e, (8.0 + 3.0 * (lv - 1)) * power_of(s, w), s.hero)
			hit += 1
	if s.hero_hp > 0.0:
		s.hero_hp = minf(s.hero_max, s.hero_hp + mini(hit, 5) * (2.0 if big else 1.0))
	s.bursts.append([s.hero, reach, Color(0.85, 0.2, 0.3), 0.25, look(s, w), aim.angle()])  # 最後一格: 揮的方向
	s.sounds.append("scythe")


# 隕石: 砸向英雄附近 (450 以內) 怪最密集的地方, 落點範圍傷害; 進化 (流星雨) 一次 3 顆、落點更大
static func meteor(s: Sim, w: String, lv: int) -> void:
	var near := s.enemies.filter(func(e: Sim.Enemy) -> bool: return s.hero.distance_to(e.pos) < 450.0)
	if near.is_empty():
		return
	var big := evolved(s, w)
	var reach := 70.0 + 6.0 * lv + (30.0 if big else 0.0)
	s.weapon_cd[w] = 3.0
	var picked: Array = []
	for i in (3 if big else 1):
		var best: Sim.Enemy = null
		var best_count := -1
		for e: Sim.Enemy in near:
			if picked.any(func(at: Vector2) -> bool: return at.distance_to(e.pos) < reach):
				continue  # 每顆砸不同的地方
			var count := near.filter(func(o: Sim.Enemy) -> bool: return o.pos.distance_to(e.pos) < reach).size()
			if count > best_count:
				best = e
				best_count = count
		if best == null:
			break
		var at := best.pos
		picked.append(at)
		s.shots.append([at + Vector2(-120, -320), at, look(s, w)])
		s.bursts.append([at, reach, Color(1.0, 0.55, 0.2), 0.25, look(s, w)])
		for e in s.enemies.duplicate():
			if e.pos.distance_to(at) < reach:
				Enemies.hurt(s, e, (22.0 + 7.0 * (lv - 1)) * power_of(s, w))
	s.quake = maxf(s.quake, 4.0)
	s.sounds.append("meteor")


# 聖光: 以巨獸為中心打傷周圍的怪、幫巨獸補血 (不管英雄在哪); 進化 (天使庇護) 範圍更大、補血加倍, 英雄在範圍內也補
static func holy(s: Sim, w: String, lv: int) -> void:
	var big := evolved(s, w)
	var reach := 180.0 + 10.0 * lv + (60.0 if big else 0.0)
	s.weapon_cd[w] = 2.5
	var heal := (3.0 + 1.5 * lv) * (2.0 if big else 1.0)
	s.beast_hp = minf(s.beast_max, s.beast_hp + heal)
	if big and s.hero_hp > 0.0 and s.hero.distance_to(s.beast) < reach:
		s.hero_hp = minf(s.hero_max, s.hero_hp + heal)
	for e in s.enemies.duplicate():
		if e.pos.distance_to(s.beast) < reach:
			Enemies.hurt(s, e, (14.0 + 5.0 * (lv - 1)) * power_of(s, w))
	s.bursts.append([s.beast, reach, Color(1.0, 0.95, 0.6), 0.25, look(s, w)])
	s.sounds.append("holy")
