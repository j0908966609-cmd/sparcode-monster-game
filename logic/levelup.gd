extends RefCounted
# 局內升級：經驗、三選一、被動效果

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")


static func need(s: Sim) -> int:
	return D.XP_BASE + s.level * D.XP_STEP


static func gain(s: Sim, amount: int) -> void:
	s.xp += amount
	if not s.picks.is_empty() or s.xp < need(s):
		return
	s.xp -= need(s)
	s.level += 1
	roll(s)
	s.sounds.append("level")


# 重抽三選一 (每局次數有限)。成功回傳 true
static func reroll(s: Sim) -> bool:
	if s.picks.is_empty() or s.rerolls <= 0:
		return false
	s.rerolls -= 1
	roll(s)
	return true


# 從能選的武器和被動裡隨機挑 3 個
static func roll(s: Sim) -> void:
	var pool: Array[String] = []
	for p in D.PASSIVES:
		pool.append(p)
	for w in D.WEAPONS:
		if s.locked.has(w):
			continue
		var owned: bool = s.weapons.has(w)
		if (owned and s.weapons[w] < D.WEAPON_MAX_LV) or (not owned and s.weapons.size() < D.WEAPON_SLOTS):
			pool.append(w)
	# 洗牌 (用自己的亂數, 測試才能重現)
	for i in range(pool.size() - 1, 0, -1):
		var j := s.rng.randi() % (i + 1)
		var tmp := pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	s.picks = pool.slice(0, 3)


static func pick(s: Sim, i: int) -> void:
	if i < 0 or i >= s.picks.size():
		return
	var p := s.picks[i]
	if D.WEAPONS.has(p):
		s.weapons[p] = s.weapons.get(p, 0) + 1
	elif p == "力量":
		s.power += 0.15
	elif p == "腳程":
		s.hero_speed *= 1.12
	elif p == "磁力":
		s.magnet += 40.0
	elif p == "護甲":
		s.armor = minf(s.armor + 0.12, 0.6)
	elif p == "急速":
		s.haste *= 1.1
	elif p == "回復":
		s.regen += 1.0
	s.picks = []
	gain(s, 0)  # 經驗夠就連升
