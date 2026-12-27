extends RefCounted
# 巨獸背上的塔：塔位、蓋塔、升級、自動射擊

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Enemies := preload("res://logic/enemies.gd")
const Resonance := preload("res://logic/resonance.gd")


static func slot_pos(s: Sim, i: int) -> Vector2:
	return s.beast + D.WAGON_SLOTS[s.wagon_lv][i]


# 這一級戰車最多幾個塔位 (戰車等級和局內加塔位都不能超過)
static func slot_max(s: Sim) -> int:
	return D.WAGON_SLOTS[s.wagon_lv].size()


# 英雄站在哪個塔位上; 小車的塔位排得近, 兩格都夠近時選最近的那格
static func slot_near_hero(s: Sim) -> int:
	if s.down > 0.0 or s.air > 0.0:
		return -1
	var best := -1
	var gap := D.SLOT_REACH
	for i in s.slots:
		var d := s.hero.distance_to(slot_pos(s, i))
		if d < gap:
			best = i
			gap = d
	return best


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
		s.sounds.append("upgrade")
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


static func run(s: Sim, delta: float) -> void:
	burn(s, delta)
	shoot_all(s, delta)
	s.source = ""


# D-053 提議中: 親自操塔, 每位英雄站在哪個塔位 (倒下是 -1; 兩個人站同一格不疊加)。畫面的光也問這裡
static func manned(s: Sim) -> Array:
	return range(s.party()).map(func(p: int) -> int: return s.slot_near(p))


# D-057 提議中: 現在著火的塔
static func burning(s: Sim) -> Array[Sim.Tower]:
	return s.towers.filter(func(t: Sim.Tower) -> bool: return t.fire > 0.0)


# 離 at 最近、還沒著火的塔; 沒有就 null
static func next_to_burn(s: Sim, at: Vector2) -> Sim.Tower:
	var best: Sim.Tower = null
	for t in s.towers:
		if t.fire <= 0.0 and (best == null or at.distance_to(slot_pos(s, t.slot)) < at.distance_to(slot_pos(s, best.slot))):
			best = t
	return best


static func kindle(s: Sim, t: Sim.Tower, caught: bool) -> void:
	t.fire = D.FIRE_SPREAD
	t.douse = 0.0
	t.caught = caught
	s.sounds.append("vent_on")


# 戰車被砸到、炸到 (怪在 from): 有機會讓離牠最近的塔著火。不可能著火時不抽亂數, 第 1、2 晚的亂數順序才不會變
static func spark(s: Sim, from: Vector2, chance: float) -> void:
	if not s.night or s.day < D.FIRE_FROM_DAY:
		return
	var lit := burning(s)
	if lit.size() >= D.FIRE_MAX or lit.any(func(t: Sim.Tower) -> bool: return not t.caught):
		return
	var t := next_to_burn(s, from)
	if t != null and s.rng.randf() < chance:
		kindle(s, t, false)


# 著火的塔: 有人站在旁邊就撲滅, 走開歸零; 放著會燒到隔壁
static func burn(s: Sim, delta: float) -> void:
	var lit := burning(s)
	if lit.is_empty():
		return
	var crew := manned(s)
	for t in lit:
		t.douse = t.douse + delta if crew.has(t.slot) else 0.0
		if t.douse >= D.FIRE_OUT:
			t.fire = 0.0
			t.douse = 0.0
			s.bursts.append([slot_pos(s, t.slot), 20.0, Color("b8b4b0"), 0.1, "熄火"])
			s.sounds.append("splat")
			continue
		t.fire -= delta
		if t.fire > 0.0 and lit.size() < D.FIRE_MAX:
			continue
		t.fire = D.FIRE_SPREAD  # 已經兩座時不倒數: 不然一撲滅隔壁又馬上燒回來
		var other := next_to_burn(s, slot_pos(s, t.slot))
		if lit.size() < D.FIRE_MAX and other != null:
			kindle(s, other, true)


# 天亮: 全部熄滅
static func calm(s: Sim) -> void:
	for t in s.towers:
		t.fire = 0.0
		t.douse = 0.0


# 這座塔要播的聲音: 滿級進化後換成另一個, 名字後面加 _ult
static func cry(t: Sim.Tower, id: String) -> String:
	return id + "_ult" if t.lv >= D.TOWER_MAX_LV else id


static func shoot_all(s: Sim, delta: float) -> void:
	var crew := manned(s)
	var sight := D.PART_SIGHT if s.parts.has("瞭望台") else 1.0  # D-060 提議中
	for t in s.towers:
		if t.fire > 0.0:  # D-057 提議中: 著火的塔不會打
			continue
		var info: Dictionary = D.TOWERS[t.kind]
		t.cd -= delta * D.MANNED_TOWER if crew.has(t.slot) else delta
		if t.cd > 0.0:
			continue
		var from := slot_pos(s, t.slot)
		if t.kind == "修補塔":
			heal(s, t, info, from)
			continue
		var e := Enemies.nearest(s, from, info.reach * sight)
		if e == null:
			continue
		t.cd = info.cd
		s.source = Sim.dealt_key(-1, t.kind)
		var amount: float = info.power * (1.0 + 0.5 * (t.lv - 1)) * Resonance.tower_mul(s, t.kind) * (1.0 + D.SOLDIER_TOWER * s.riders.count("士兵") + s.tower_power)  # D-029 提議中: 馬車上的士兵; 被動「築塔」
		var top := t.lv >= D.TOWER_MAX_LV  # 滿級進化
		var at := e.pos
		var look := t.kind + "+" if top else t.kind  # 給畫面挑特效用: 塔名, 滿級多一個「+」
		if info.splash > 0.0:
			var splash: float = D.QUAKE_SPLASH if top else info.splash
			s.shots.append([from, at, look])
			s.bursts.append([at, splash, Color(1.0, 0.6, 0.2), 0.25, look])
			s.sounds.append(cry(t, "t_cannon"))
			s.quake = maxf(s.quake, 5.0 if top else 3.0)
			for other in s.enemies.duplicate():
				if at.distance_to(other.pos) < splash:
					var ice: bool = other.iced and other.slow > 0.0  # D-053 提議中: 冰碎。只認冰霜塔凍的, 震地砲不能自己連招自己
					if ice:  # 用掉減速, 這一發也不再套
						other.slow = 0.0
						s.bursts.append([other.pos, 20.0, Color("9fe3ff"), 0.3, "冰碎"])
						s.sounds.append("crack")
					elif top:  # 震地砲: 炸到的怪變慢
						Enemies.apply_slow(other, 1.5, 0.5)
					Enemies.hurt(s, other, amount * D.ICE_BREAK if ice else amount, from)
		elif t.kind == "毒霧塔":  # 留一灘毒, 由 Weapons.tick_zones 結算
			s.shots.append([from, at, look])
			s.zones.append({"pos": at, "r": 90.0 if top else 55.0, "t": 5.0 if top else 3.0, "dps": amount, "tick": 0.0, "src": s.source})
			s.sounds.append(cry(t, "t_poison"))
		elif t.kind == "雷塔":
			Enemies.chain(s, e, from, 6 if top else 3, 150.0, amount, look)
			s.sounds.append(cry(t, "t_zap"))
		else:
			s.sounds.append(cry(t, "t_frost" if t.kind == "冰霜塔" else "t_arrow"))
			var targets := [e]
			var many := 3 if t.kind == "冰霜塔" else 2  # 永凍塔 3 隻; 連弩塔 2 隻 (3 隻時機器人 4/6 局獲勝, 太簡單)
			if top:
				targets = Enemies.nearest_few(s, from, info.reach * sight, many)
			for o: Sim.Enemy in targets:
				s.shots.append([from, o.pos, look])
				if t.kind == "冰霜塔":
					Enemies.apply_slow(o, 1.5, 0.2 if top else 0.5)
					o.iced = true
				Enemies.hurt(s, o, amount, null if t.kind == "冰霜塔" else from)


# 修補塔: 幫巨獸回血; 滿級 (聖泉塔) 英雄在巨獸附近時也回一半
static func heal(s: Sim, t: Sim.Tower, info: Dictionary, from: Vector2) -> void:
	t.cd = info.cd
	var amount: float = info.power * (1.0 + 0.5 * (t.lv - 1)) * Resonance.tower_mul(s, t.kind)
	var healed := s.beast_hp < s.beast_max
	s.beast_hp = minf(s.beast_max, s.beast_hp + amount)
	if t.lv >= D.TOWER_MAX_LV and s.hero_hp > 0.0 and s.hero.distance_to(s.beast) < 200.0 and s.hero_hp < s.hero_max:
		s.hero_hp = minf(s.hero_max, s.hero_hp + amount * 0.5)
		healed = true
	if t.lv >= D.TOWER_MAX_LV:  # 多人: 在戰車附近的隊友也一起回
		for m: Dictionary in s.mates:
			if m.hero_hp > 0.0 and m.hero_hp < m.hero_max and (m.hero as Vector2).distance_to(s.beast) < 200.0:
				m.hero_hp = minf(m.hero_max, m.hero_hp + amount * 0.5)
				healed = true
	if healed:
		s.bursts.append([from, 30.0, Color(0.5, 1.0, 0.6), 0.25, "修補塔+" if t.lv >= D.TOWER_MAX_LV else "修補塔"])
		s.sounds.append(cry(t, "t_mend"))
