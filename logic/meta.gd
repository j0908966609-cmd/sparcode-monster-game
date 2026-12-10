extends RefCounted
# 局外養成：獸骨結算、買永久強化、開局套用。存檔在 game.gd
# 進度 (progress) 長這樣: {"bones": int, "lv": {強化名稱: 等級}, "runs": 出城次數, "threat": 打倒頭目次數, "unlocked": [鐵匠鋪解鎖的武器], "heroes": [解鎖的英雄], "hero": 選的英雄, "wins": 過關次數, "difficulty": 選的難度}

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")


static func reward(s: Sim) -> int:
	var days := s.day if s.state == "won" else s.day - 1
	var bones := days * D.BONES_PER_DAY + s.kills / D.BONES_PER_KILLS + s.loot_bones
	if s.state == "won":
		bones += D.BONES_WIN
	if s.boss_killed:
		bones += D.BONES_BOSS
	return roundi(bones * D.DIFFICULTIES[s.difficulty].bones)


static func cost(progress: Dictionary, id: String) -> int:
	return discount(progress, D.META[id].cost * (progress.lv.get(id, 0) + 1))


static func buy(progress: Dictionary, id: String) -> bool:
	var lv: int = progress.lv.get(id, 0)
	if lv >= D.META[id].max or progress.bones < cost(progress, id):
		return false
	progress.bones -= cost(progress, id)
	progress.lv[id] = lv + 1
	return true


static func apply(s: Sim, lv: Dictionary) -> void:
	var bonus := func(id: String) -> float: return D.META[id].step * lv.get(id, 0)
	s.hero_max += bonus.call("堅韌")
	s.hero_hp = s.hero_max
	s.power += bonus.call("利爪")
	s.beast_max += bonus.call("厚甲")
	s.beast_hp = s.beast_max
	s.stored += int(bonus.call("存糧"))
	s.magnet += bonus.call("嗅覺")
	s.rerolls += int(bonus.call("重抽"))


static func boss_next(progress: Dictionary) -> bool:  # 下一次出城有沒有頭目
	return (progress.runs + 1) % D.BOSS_EVERY == 0


static func locked(progress: Dictionary) -> Array:  # 還沒解鎖的武器
	return D.UNLOCKS.keys().filter(func(w: String) -> bool: return not progress.unlocked.has(w))


static func unlock(progress: Dictionary, w: String) -> bool:
	if not D.UNLOCKS.has(w) or progress.unlocked.has(w) or progress.bones < unlock_cost(progress, w):
		return false
	progress.bones -= unlock_cost(progress, w)
	progress.unlocked.append(w)
	return true


static func has_hero(progress: Dictionary, h: String) -> bool:
	return D.HEROES[h].cost == 0 or progress.heroes.has(h)


static func unlock_hero(progress: Dictionary, h: String) -> bool:
	if has_hero(progress, h) or progress.bones < D.HEROES[h].cost:
		return false
	progress.bones -= D.HEROES[h].cost
	progress.heroes.append(h)
	return true


static func has_difficulty(progress: Dictionary, d: String) -> bool:  # 困難要先過關一次, 惡夢要先在困難過關
	var after: String = D.DIFFICULTIES[d].after
	return after == "" or after == "任一" and progress.wins > 0 or progress.get("cleared", []).has(after)


# D-018 提議中: 收容所買救回的人開放的強化。要先救回那個人、還沒買過、獸骨夠
static func buy_perk(progress: Dictionary, npc: String) -> bool:
	var perk: String = D.NPCS[npc].perk
	if not progress.rescued.has(npc) or progress.perks.has(perk) or progress.bones < D.NPCS[npc].cost:
		return false
	progress.bones -= D.NPCS[npc].cost
	progress.perks.append(perk)
	return true


# D-020 提議中: 國民派工。change = +1 派一位閒著的國民去做, -1 叫一位回來
static func assign(progress: Dictionary, job: String, change: int) -> bool:
	var have: int = progress.jobs.get(job, 0)
	if change > 0 and (idle(progress) <= 0 or have >= D.JOB_MAX) or change < 0 and have <= 0:
		return false
	progress.jobs[job] = have + change
	return true


static func idle(progress: Dictionary) -> int:
	var busy := 0
	for job in progress.jobs:
		busy += int(progress.jobs[job])
	return progress.citizens - busy


static func farmed(progress: Dictionary, reward: int) -> int:  # 農夫讓獸骨變多
	return roundi(reward * (1.0 + D.FARM_BONUS * progress.jobs.get("農夫", 0)))


static func unlock_cost(progress: Dictionary, w: String) -> int:
	return discount(progress, D.UNLOCKS[w])


# D-020 提議中: 工匠讓酒館、鐵匠鋪變便宜。沒有派工欄位的進度 (測試、舊存檔) 照原價
static func discount(progress: Dictionary, price: int) -> int:
	return roundi(price * (1.0 - D.CRAFT_DISCOUNT * progress.get("jobs", {}).get("工匠", 0)))


static func boss_kind(progress: Dictionary) -> String:  # 這次頭目局遇到哪一隻: 第幾次頭目局就輪到第幾隻
	return D.BOSSES[(int(progress.runs) / D.BOSS_EVERY) % D.BOSSES.size()]


static func has_map(progress: Dictionary, m: String) -> bool:  # 黑潮沼澤要先過關一次
	return D.MAPS[m].after == "" or progress.wins > 0


# ---- 存檔整理 ----
# 存檔讀進來的東西 (raw) 整理成能用的進度: 少的欄位補預設值; 型別不對、名字已經不存在、數字超出範圍的丟掉或拉回來
# 舊版存檔、手動改過或壞掉的存檔都走這裡, 之後的程式才能放心直接用
static func clean(raw: Dictionary) -> Dictionary:
	var p := raw.duplicate()  # 這裡不認得的欄位原樣留著 (之後新加的欄位不會被丟掉)
	p.merge({"lv": {}, "hero": "獵人", "difficulty": "普通", "map": D.MAP, "jobs": {}}, true)
	for key in ["bones", "runs", "threat", "wins", "citizens"]:
		p[key] = maxi(0, whole(raw.get(key), 0))
	var lv = raw.get("lv")
	if lv is Dictionary:
		for id in D.META:
			var n := clampi(whole(lv.get(id), 0), 0, D.META[id].max)
			if n > 0:
				p.lv[id] = n
	p.unlocked = names(raw.get("unlocked"), D.UNLOCKS.keys())
	p.heroes = names(raw.get("heroes"), D.HEROES.keys())
	p.rescued = names(raw.get("rescued"), D.NPCS.keys())
	p.perks = names(raw.get("perks"), D.NPCS.values().map(func(n: Dictionary) -> String: return n.perk))
	p.cleared = names(raw.get("cleared"), D.DIFFICULTIES.keys())
	var jobs = raw.get("jobs")
	if jobs is Dictionary:
		var free: int = p.citizens
		for job in D.JOBS:
			var n := clampi(whole(jobs.get(job), 0), 0, mini(D.JOB_MAX, free))
			free -= n
			if n > 0:
				p.jobs[job] = n
	# 選的英雄、難度、地圖要真的存在而且已經開放, 不然退回預設
	var hero = raw.get("hero")
	if hero is String and D.HEROES.has(hero) and has_hero(p, hero):
		p.hero = hero
	var level = raw.get("difficulty")
	if level is String and D.DIFFICULTIES.has(level) and has_difficulty(p, level):
		p.difficulty = level
	var map_name = raw.get("map")
	if map_name is String and D.MAPS.has(map_name) and has_map(p, map_name):
		p.map = map_name
	return p


# 存檔裡的數字: 只收真的數字 (整數, 或不是 NaN／無限大的小數), 其他回傳 fallback
static func whole(v: Variant, fallback: int) -> int:
	if v is int:
		return v
	if v is float and is_finite(v):
		return int(v)
	return fallback


# 存檔裡的名單: 只留 allowed 裡有的字串, 重複的只留一個
static func names(v: Variant, allowed: Array) -> Array:
	var out: Array = []
	if v is Array:
		for n in v:
			if n is String and allowed.has(n) and not out.has(n):
				out.append(n)
	return out
