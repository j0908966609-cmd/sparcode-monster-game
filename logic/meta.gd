extends RefCounted
# 局外養成：獸骨結算、買永久強化、開局套用。存檔在 game.gd
# 進度 (progress) 長這樣: {"bones": int, "lv": {強化名稱: 等級}, "runs": 出城次數, "threat": 打倒頭目次數, "unlocked": [鐵匠鋪解鎖的武器], "heroes": [解鎖的英雄], "hero": 選的英雄, "wins": 過關次數, "difficulty": 選的難度}

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Weapons := preload("res://logic/weapons.gd")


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


# 戰車等級 (提議中, Issue #133): lv 是戰車工坊的等級 (0 = 戰車 Lv1)
static func wagon(s: Sim, lv: int) -> void:
	s.beast_max *= 1.0 + D.WAGON_HP * lv
	s.beast_hp = s.beast_max
	s.beast_armor = D.WAGON_ARMOR * lv
	s.cargo_cap = D.CARGO_CAP + D.CARGO_CAP_STEP * lv
	s.wagon_lv = clampi(lv, 0, D.WAGON_SLOTS.size() - 1)
	s.slots = mini(D.WAGON_SLOTS[s.wagon_lv].size(), D.BASE_SLOTS + lv)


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


# 2P 用哪位英雄: 自己選的; 還沒選、或選的現在不能用, 就用排在 1P 後面那位
static func mate_hero(progress: Dictionary) -> String:
	var pick = progress.get("mate")
	return pick if pick is String and D.HEROES.has(pick) and has_mate(progress, pick) else next_hero(progress.hero)


static func next_hero(h: String) -> String:
	var all := D.HEROES.keys()
	return all[(all.find(h) + 1) % all.size()]


# 2P 能不能用這位: 解鎖過的都可以; 排在 1P 後面那位不用解鎖 (不然新存檔兩個人只有獵人)
static func has_mate(progress: Dictionary, h: String) -> bool:
	return has_hero(progress, h) or h == next_hero(progress.hero)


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


static func boss_kind(progress: Dictionary, every := D.BOSS_EVERY) -> String:  # 這次頭目局遇到哪一隻: 第幾次頭目局就輪到第幾隻 (every: 幾局一次頭目)
	return D.BOSSES[(int(progress.runs) / every) % D.BOSSES.size()]


# D-070 提議中: 王冠碎成三塊, 三隻頭目各守一塊。打倒過就算拿到 (看圖鑑, 不用另外存)
static func shards(progress: Dictionary) -> Array:
	var slain: Dictionary = progress.get("codex", {}).get("slain", {})
	return D.BOSSES.filter(func(b: String) -> bool: return slain.has(b))


static func ended(progress: Dictionary) -> bool:  # 打倒過空王
	return progress.get("codex", {}).get("slain", {}).has(D.LAST_BOSS)


static func route_boss(progress: Dictionary) -> String:  # 遠征路線最後遇到誰: 先補還沒拿到的碎片, 集滿是空王, 之後四隻輪流
	var got := shards(progress)
	for b: String in D.BOSSES:
		if not got.has(b):
			return b
	if not ended(progress):
		return D.LAST_BOSS
	var all: Array = D.BOSSES + [D.LAST_BOSS]
	return all[int(progress.get("runs", 0)) % all.size()]


static func has_endless(progress: Dictionary) -> bool:  # 無盡模式 (提議中): 過關一次後開放
	return progress.get("wins", 0) > 0


static func has_map(progress: Dictionary, m: String) -> bool:  # 黑潮沼澤要先過關一次, 或打倒過一隻頭目 (D-074 提議中: 頭目倒下就解開下一站, 之後那晚沒撐過也算)
	return D.MAPS[m].after == "" or progress.wins > 0 or not shards(progress).is_empty()


static func has_route(progress: Dictionary) -> bool:  # 遠征路線 (D-050 提議中): 至少開了兩張地圖才有岔路可以選
	return D.MAPS.keys().filter(func(m: String) -> bool: return has_map(progress, m)).size() > 1


# ---- D-025 提議中 (範本): 木頭、石頭和王城建築 ----

# 這局帶回王城的 [木頭, 石頭]: 局內採到的, 加上伐木工、採石工 (要有伐木場、採石場, 等級越高產越多)
static func haul(progress: Dictionary, wood: int, stone: int) -> Array:
	var built: Dictionary = progress.get("build", {})
	var jobs: Dictionary = progress.get("jobs", {})
	wood += int(jobs.get("伐木工", 0)) * D.WORKER_YIELD * int(built.get("伐木場", 0))
	stone += int(jobs.get("採石工", 0)) * D.WORKER_YIELD * int(built.get("採石場", 0))
	return [wood, stone]


# 王城建築下一級的價格 [木頭, 石頭]; 已滿級回傳空陣列
static func build_cost(progress: Dictionary, id: String) -> Array:
	var lv: int = progress.get("build", {}).get(id, 0)
	var costs: Array = D.TOWN_BUILDS[id].cost
	return costs[lv] if lv < costs.size() else []


# 這棟蓋到 lv 級時有什麼用: [[名稱, 寫在畫面上的數值], …]。升級面板拿現在和下一級的來比
static func build_gives(progress: Dictionary, id: String, lv: int) -> Array:
	match id:
		"伐木場", "採石場":
			var job := "伐木工" if id == "伐木場" else "採石工"
			var each := D.WORKER_YIELD * lv
			return [["每位%s每局帶回" % job, str(each)], ["%d 位%s合計" % [int(progress.get("jobs", {}).get(job, 0)), job], str(each * int(progress.get("jobs", {}).get(job, 0)))]]
		"城牆":
			return [["出征時戰車血量", percent("+", D.WALL_HP * lv)]]
		"戰車工坊":
			return [["戰車等級", "Lv%d" % (lv + 1)], ["戰車血量", percent("+", D.WAGON_HP * lv)], ["受到的傷害", percent("-", D.WAGON_ARMOR * lv)],
				["馬車裝木頭、石頭", str(D.CARGO_CAP + D.CARGO_CAP_STEP * lv)], ["塔位", str(mini(D.WAGON_SLOTS[clampi(lv, 0, D.WAGON_SLOTS.size() - 1)].size(), D.BASE_SLOTS + lv))]]
	return []


static func percent(sign: String, part: float) -> String:
	return "%s%d%%" % ["" if part == 0.0 else sign, roundi(part * 100)]


# 蓋或升級一棟王城建築; 木頭、石頭不夠或滿級回傳 false
static func build(progress: Dictionary, id: String) -> bool:
	var cost := build_cost(progress, id)
	if cost.is_empty() or progress.get("wood", 0) < cost[0] or progress.get("stone", 0) < cost[1]:
		return false
	progress.wood -= cost[0]
	progress.stone -= cost[1]
	if not progress.has("build"):
		progress.build = {}
	progress.build[id] = progress.build.get(id, 0) + 1
	return true


# ---- 破解版 (12/15 子軒、凱昀測畫面用) ----
# 雙擊「破解版」開的遊戲: 養成要用的資源 (獸骨、木頭、石頭、國民) 補滿, 路邊的人全部算救回來 (收容所才買得到東西)。
# 只用在另一份存檔 (game.gd CHEAT_SAVE), 正常遊玩的存檔不受影響。每次存檔前補一次, 所以花了也馬上補回來
const CHEAT_BONES := 999999
const CHEAT_MATERIAL := 99999  # 木頭、石頭


static func cheat(progress: Dictionary) -> Dictionary:
	progress.bones = maxi(int(progress.get("bones", 0)), CHEAT_BONES)
	progress.wood = maxi(int(progress.get("wood", 0)), CHEAT_MATERIAL)
	progress.stone = maxi(int(progress.get("stone", 0)), CHEAT_MATERIAL)
	progress.citizens = maxi(int(progress.get("citizens", 0)), D.JOBS.size() * D.JOB_MAX)  # 每種工作都派得滿
	var rescued: Array = progress.get("rescued", [])
	for npc in D.NPCS:
		if not rescued.has(npc):
			rescued.append(npc)
	progress.rescued = rescued
	return progress


# ---- 存檔整理 ----
const COUNT_MAX := 999999999  # 獸骨、木頭這些數字最大到這裡: 手動改成天文數字的存檔, 再加一點就溢位成負數, 下次讀檔整個歸零
# 存檔讀進來的東西 (raw) 整理成能用的進度: 少的欄位補預設值; 型別不對、名字已經不存在、數字超出範圍的丟掉或拉回來
# 舊版存檔、手動改過或壞掉的存檔都走這裡, 之後的程式才能放心直接用
static func clean(raw: Dictionary) -> Dictionary:
	var p := raw.duplicate()  # 這裡不認得的欄位原樣留著 (之後新加的欄位不會被丟掉)
	p.merge({"lv": {}, "hero": "獵人", "difficulty": "普通", "map": D.MAP, "jobs": {}, "build": {}}, true)
	for key in ["bones", "runs", "threat", "wins", "citizens", "wood", "stone"]:
		p[key] = clampi(whole(raw.get(key), 0), 0, COUNT_MAX)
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
	p.codex = codex(raw.get("codex"))
	if p.rescued.has("藥師") and not p.codex.slain.has(D.CAPTOR):  # 圖鑑上線前就救回藥師的舊存檔: 擄人怪不會再出現, 那一格永遠補不到, 這裡補上 (救到藥師 = 打倒過牠)
		p.codex.slain[D.CAPTOR] = 1
	p.best = best(raw.get("best"))
	p.maps = maps(raw.get("maps"))
	var built = raw.get("build")  # D-025 提議中: 王城建築的等級
	if built is Dictionary:
		for id in D.TOWN_BUILDS:
			var n := clampi(whole(built.get(id), 0), 0, D.TOWN_BUILDS[id].cost.size())
			if n > 0:
				p.build[id] = n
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
	if p.has("mate") and not (p.mate is String and D.HEROES.has(p.mate)):  # 2P 選的英雄; 沒有這一欄 = 還沒選
		p.erase("mate")
	return p


# 圖鑑: 拿過的武器、進化過的武器、合體過哪幾種 (「落雷＋飛刀」)、拿過的被動、每種怪打倒過幾隻。存檔裡長得不對的丟掉
static func codex(raw: Variant) -> Dictionary:
	var book := {"weapons": [], "evolved": [], "fused": [], "passives": [], "slain": {}, "hurt": {}}
	if not raw is Dictionary:
		return book
	book.weapons = names(raw.get("weapons"), D.WEAPONS.keys())
	book.evolved = names(raw.get("evolved"), D.EVOLVED.keys())
	var order := D.FUSE_NAME.keys()
	var pairs: Array = []
	for i in order.size():
		for j in range(i + 1, order.size()):
			pairs.append(Weapons.fuse_key(order[i], order[j]))
	book.fused = names(raw.get("fused"), pairs)
	book.passives = names(raw.get("passives"), D.PASSIVES.keys())
	var slain = raw.get("slain")
	if slain is Dictionary:
		for kind in D.ENEMIES:
			var n := maxi(0, whole(slain.get(kind), 0))
			if n > 0:
				book.slain[kind] = n
	var hurt = raw.get("hurt")  # 每把武器單局 (一位英雄) 最多打出多少傷害
	if hurt is Dictionary:
		for w in D.WEAPONS:
			var n := maxi(0, whole(hurt.get(w), 0))
			if n > 0:
				book.hurt[w] = n
	return book


# 個人紀錄: 單局最多擊殺、最高英雄等級、最多撐過幾天。存檔裡長得不對的當 0
const BEST_KEYS := {"kills": "擊殺", "level": "英雄等級", "days": "撐過幾天"}


static func best(raw: Variant) -> Dictionary:
	var out := {"kills": 0, "level": 0, "days": 0}
	if raw is Dictionary:
		for key in out:
			out[key] = maxi(0, whole(raw.get(key), 0))
	return out


# 每張地圖、每個難度最多撐過幾天 (撐滿 NIGHTS_TO_WIN 天就是過關)。存檔裡長得不對的丟掉
static func maps(raw: Variant) -> Dictionary:
	var out := {}
	if not raw is Dictionary:
		return out
	for m in D.MAPS:
		var row = raw.get(m)
		if not row is Dictionary:
			continue
		for level in D.DIFFICULTIES:
			var n := clampi(whole(row.get(level), 0), 0, D.NIGHTS_TO_WIN)
			if n > 0:
				if not out.has(m):
					out[m] = {}
				out[m][level] = n
	return out


# 回傳要不要在結算畫面寫「新成績」: 比以前在這張地圖、這個難度撐得更久 (第一次打這張圖不算)
static func note_map(progress: Dictionary, map_name: String, level: String, days: int) -> bool:
	var all := maps(progress.get("maps"))
	var row: Dictionary = all.get(map_name, {})
	var old: int = row.get(level, 0)
	var better := mini(days, D.NIGHTS_TO_WIN) > old and D.MAPS.has(map_name) and D.DIFFICULTIES.has(level)
	if better:
		row[level] = mini(days, D.NIGHTS_TO_WIN)
		all[map_name] = row
	progress.maps = all
	return better and old > 0


static func map_news(map_name: String, level: String, days: int) -> String:
	return "%s（%s）新成績：%s" % [map_name, level, "過關" if days >= D.NIGHTS_TO_WIN else "撐過 %d 天" % days]


# 城門選地圖底下的成績: 這張地圖在每個難度的最好成績, 沒打過就空字串
static func map_line(progress: Dictionary, map_name: String) -> String:
	var row: Dictionary = maps(progress.get("maps")).get(map_name, {})
	var parts := PackedStringArray()
	for level in D.DIFFICULTIES:
		if row.has(level):
			parts.append("%s %s" % [level, "過關" if row[level] >= D.NIGHTS_TO_WIN else "撐過 %d 天" % row[level]])
	return "" if parts.is_empty() else "這張地圖的成績：" + "・".join(parts)


# 一局結束時更新個人紀錄, 回傳破了哪幾項 (用結算畫面那格的名字)。
# 以前沒有紀錄 (0) 的那項只記下來、不算「破紀錄」, 免得第一局每格都寫新紀錄
static func note_best(progress: Dictionary, kills: int, level: int, days: int) -> Array:
	var old := best(progress.get("best"))
	var now := {"kills": kills, "level": level, "days": days}
	var broke: Array = []
	for key in BEST_KEYS:
		if now[key] > old[key]:
			if old[key] > 0:
				broke.append(BEST_KEYS[key])
			old[key] = now[key]
	progress.best = old
	return broke


# 一局結束 (或中途放棄) 時把這局看過的東西記進圖鑑: 每位玩家的武器、進化、被動, 和打倒的怪
# 回傳這次第一次記進去的名字 (進化寫進化後的名字), 給結算畫面寫「圖鑑新收錄」
static func note_codex(progress: Dictionary, s: Sim) -> Array:
	var found: Array = []
	var book: Dictionary = progress.get("codex", {})
	for key in ["weapons", "evolved", "fused", "passives"]:
		if not book.get(key) is Array:
			book[key] = []
	if not book.get("slain") is Dictionary:
		book.slain = {}
	if not book.get("hurt") is Dictionary:
		book.hurt = {}
	for p in s.party():
		s.swap(p)
		for w in s.weapons:
			var hurt := int(round(s.dealt.get(Sim.dealt_key(p, w), 0.0)))
			if hurt > int(book.hurt.get(w, 0)):
				book.hurt[w] = hurt
		for part: Array in [["weapons", s.weapons], ["evolved", s.evolved], ["passives", s.passives]]:
			for n in part[1]:
				if not book[part[0]].has(n):
					book[part[0]].append(n)
					found.append(D.EVOLVED[n][0] if part[0] == "evolved" else n)
		for w in s.fused:
			var pair := Weapons.fuse_key(w, s.fused[w])
			if not book.fused.has(pair):
				book.fused.append(pair)
				found.append(Weapons.fuse_name(pair))
		s.swap(p)
	for kind in s.slain:
		if not book.slain.has(kind):
			found.append(kind)
		book.slain[kind] = book.slain.get(kind, 0) + s.slain[kind]
	progress.codex = book
	return found


# 存檔裡的數字: 只收真的數字 (整數, 或不是 NaN／無限大的小數), 其他回傳 fallback
static func whole(v: Variant, fallback: int) -> int:
	if v is int:
		return v
	if v is float and is_finite(v):
		return int(clampf(v, -9.0e18, 9.0e18))  # 超出整數範圍的 (1e300) 直接轉, 每個平台轉出來不一樣 (有的變最大、有的變負的)
	return fallback


# 存檔裡的名單: 只留 allowed 裡有的字串, 重複的只留一個
static func names(v: Variant, allowed: Array) -> Array:
	var out: Array = []
	if v is Array:
		for n in v:
			if n is String and allowed.has(n) and not out.has(n):
				out.append(n)
	return out


static func repaired(progress: Dictionary, id: String) -> bool:  # 王城這一棟修好了沒 (D-076 提議中)
	return int(progress.get("citizens", 0)) >= int(D.TOWN_REPAIRS.get(id, 0))
