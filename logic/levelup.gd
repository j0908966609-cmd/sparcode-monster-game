extends RefCounted
# 局內升級：經驗、三選一、被動效果

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")


static func need(s: Sim) -> int:
	return D.XP_BASE + s.level * D.XP_STEP


static func gain(s: Sim, amount: int) -> void:
	s.xp += amount
	var solo := s.party() == 1
	if (solo and not s.picks.is_empty()) or s.xp < need(s):
		return
	s.xp -= need(s)
	s.level += 1
	if solo:
		roll(s)  # 多人時由 sim.own_picks 替每個人各抽一次 (D-019 提議中)
	s.sounds.append("level")


# 重抽三選一 (每局次數有限)。成功回傳 true
static func reroll(s: Sim) -> bool:
	if not can_reroll(s):
		return false
	s.rerolls -= 1
	roll(s)
	return true


# 現在重抽有沒有用: 有選項在等、還有次數, 而且能選的東西比 3 個多 (3 個以下重抽出來還是同一組, 不扣次數)
static func can_reroll(s: Sim) -> bool:
	if s.picks.is_empty() or s.rerolls <= 0 or s.picks.all(func(p: String) -> bool: return D.SNACKS.has(p)):
		return false
	return pool(s).size() > 3


# 現在能選的武器和被動 (照 D.PASSIVES、D.WEAPONS 的順序)
static func pool(s: Sim) -> Array[String]:
	var out: Array[String] = []
	for p in D.PASSIVES:
		if can_take_passive(s, p):
			out.append(p)
	for w in D.WEAPONS:
		var owned: bool = s.weapons.has(w)
		if s.locked.has(w) and not owned:  # 還沒在鐵匠鋪解鎖的不出現; 已經在身上的照常能升 (工兵的十字弩、隊友分到的英雄)
			continue
		if (owned and s.weapons[w] < D.WEAPON_MAX_LV) or (not owned and s.weapons.size() - s.fused.size() < s.weapon_slots):
			out.append(w)
	return out


# 從能選的武器和被動裡挑 3 個: 身上的武器、它進化要配的被動比較容易出現 (D-074 提議中, 原本每一個的機率都一樣)
static func roll(s: Sim) -> void:
	var left := pool(s)
	var out: Array[String] = []
	while out.size() < 3 and not left.is_empty():
		var total := 0
		for id in left:
			total += weight(s, id)
		var at := s.rng.randi() % total  # 用自己的亂數, 測試才能重現
		for id in left:
			at -= weight(s, id)
			if at < 0:
				out.append(id)
				left.erase(id)
				break
	if out.size() < 3:  # 武器、被動都滿了: 空位補烤肉和養分包
		for snack in D.SNACKS:
			if out.size() < 3:
				out.append(snack)
	s.picks = out


# 這一個有多容易抽到 (1 = 一般)
static func weight(s: Sim, id: String) -> int:
	if D.WEAPONS.has(id):
		return D.PICK_OWNED if s.weapons.has(id) else 1
	if s.passives.has(id):
		return 1
	for w: String in s.weapons:
		if D.EVOLVE_WITH.get(w, "") == id and not s.evolved.has(w):
			return D.PICK_PAIR
	return 1


# 這個被動還能不能選: 已經有且沒滿級, 或還有空欄位
static func can_take_passive(s: Sim, p: String) -> bool:
	if s.passives.has(p):
		return s.passives[p] < D.PASSIVE_MAX_LV
	return s.passives.size() < D.PASSIVE_SLOTS


# 被動升一級並套用效果 (升級三選一和寶箱共用)
static func add_passive(s: Sim, p: String) -> void:
	s.passives[p] = s.passives.get(p, 0) + 1
	if p == "力量":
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
	elif p == "體魄":
		s.hero_max += 20.0
		s.hero_hp += 20.0
	elif p == "專注":
		s.rerolls += 1
	elif p == "築塔":
		s.tower_power += D.TOWER_PASSIVE
	elif p == "守護":
		s.beast_max += D.GUARD_PASSIVE
		s.beast_hp += D.GUARD_PASSIVE


static func pick(s: Sim, i: int) -> void:
	if i < 0 or i >= s.picks.size():
		return
	var p := s.picks[i]
	if D.WEAPONS.has(p):
		s.weapons[p] = s.weapons.get(p, 0) + 1
	elif D.PASSIVES.has(p):
		add_passive(s, p)
	elif p == "烤肉":
		s.hero_hp = minf(s.hero_max, s.hero_hp + D.SNACK_HEAL)
	elif p == "養分包":
		s.stored += D.SNACK_FOOD
	s.picks = []
	gain(s, 0)  # 經驗夠就連升
