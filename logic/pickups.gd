extends RefCounted
# 地上道具：掉落、撿取和四種效果（烤肉、磁石、震波、沙漏）

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Enemies := preload("res://logic/enemies.gd")


# 有 chance 的機率在 pos 掉一個道具; 地上已經滿了就不掉
static func drop(s: Sim, pos: Vector2, chance: float) -> void:
	if s.pickups.size() >= D.PICKUP_CAP or s.rng.randf() >= chance:
		return
	s.pickups.append({"pos": pos, "kind": roll_kind(s), "left": D.PICKUP_LIFE})


# 照 PICKUP_WEIGHTS 的權重隨機挑一種
static func roll_kind(s: Sim) -> String:
	var total := 0
	for k in D.PICKUP_WEIGHTS:
		total += D.PICKUP_WEIGHTS[k]
	var roll := s.rng.randi_range(1, total)
	for k in D.PICKUP_WEIGHTS:
		roll -= D.PICKUP_WEIGHTS[k]
		if roll <= 0:
			return k
	return D.PICKUP_WEIGHTS.keys()[0]


# 英雄走到道具上就用掉 (道具不受磁力吸引); 放太久或被甩在後面太遠的清掉
static func run(s: Sim, delta: float) -> void:
	for p in s.pickups:
		p["left"] = p.get("left", D.PICKUP_LIFE) - delta
	take(s)
	for mate in range(1, s.party()):  # 多人 (D-019 提議中): 隊友走到也撿得到, 效果算在撿的人身上
		s.swap(mate)
		take(s)
		s.swap(mate)
	s.pickups = s.pickups.filter(func(p: Dictionary) -> bool: return p.left > 0.0 and p.pos.x > s.beast.x - 1500)


# 現在這位英雄 (多人時是換進來的那位) 走到道具上就用掉
static func take(s: Sim) -> void:
	if s.down > 0.0:
		return
	for p in s.pickups.duplicate():
		if s.hero.distance_to(p.pos) < D.PICKUP_REACH:
			s.pickups.erase(p)
			use(s, p.kind)
			s.sounds.append("pickup")


static func use(s: Sim, kind: String) -> void:
	match kind:
		"烤肉":
			s.hero_hp = minf(s.hero_max, s.hero_hp + D.PICKUP_HEAL)
		"磁石":
			s.vacuum = maxf(s.vacuum, D.DAWN_VACUUM)
		"震波":  # 清掉附近的普通怪, 精英和頭目只扣血
			s.bursts.append([s.hero, D.SHOCK_REACH, Color(1.0, 0.95, 0.6)])
			s.quake = maxf(s.quake, 8.0)
			s.sounds.append("boom")
			var struck: Array = []  # 精英和頭目只扣一次
			for sweep in 2:  # 掃兩次: 分裂者裂出來的爬行者也清掉
				for e: Sim.Enemy in s.enemies.duplicate():
					if e.pos.distance_to(s.hero) < D.SHOCK_REACH and not struck.has(e):
						struck.append(e)
						Enemies.hurt(s, e, D.SHOCK_ELITE if e.elite or Enemies.is_boss(e.kind) else D.SHOCK_POWER)
		"沙漏":  # 附近的怪停住, 頭目只變慢
			s.bursts.append([s.hero, D.FREEZE_REACH, Color(0.75, 0.55, 1.0)])
			for e in s.enemies:
				if e.pos.distance_to(s.hero) < D.FREEZE_REACH:
					if Enemies.is_boss(e.kind):
						Enemies.apply_slow(e, D.FREEZE_TIME, 0.5)
					else:
						e.freeze = D.FREEZE_TIME
