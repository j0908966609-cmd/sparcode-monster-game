extends RefCounted
# 測試版 (雙擊「測試版」開的, 畫面在 view/lab.gd): 把一局直接擺成想看的樣子, 不用從第一天打起。正常遊玩不會用到這裡
# 一份「設定」(blank() 的字典) 寫清楚要什麼: 第幾天、什麼時段、身上哪些招式和被動、戰車幾級。
# begin() 用在剛開的一局; change() 用在打到一半; read() 把打到一半的樣子讀回設定

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Enemies := preload("res://logic/enemies.gd")
const Levelup := preload("res://logic/levelup.gd")
const Meta := preload("res://logic/meta.gd")
const Route := preload("res://logic/route.gd")

const TIMES := ["白天", "入夜前", "夜晚", "天亮"]  # 天亮: 剛撐過前一晚, 走遠征路線的話正要選路
const NO_BOSS := "沒有"
const KEEP := "照原樣"  # 打到一半: 塔不動; 開新的一局: 照存起來那時候的塔 (built), 沒有就不蓋
const NO_TOWER := "拆光"
const MIXED := "混搭"
const BY_TOWN := -1  # 戰車等級: 照王城的戰車工坊
const TOWERS := [KEEP, NO_TOWER, MIXED, "箭塔", "砲塔", "冰霜塔", "雷塔", "毒霧塔", "修補塔"]
const EVOLVED_LV := D.WEAPON_MAX_LV + 1  # 招式的等級再加一級 = 進化
const LAST_DAY := 15  # 無盡模式最多跳到第幾天
const BOOST := [25, 1000]  # 倍率 (%) 的範圍
const RICH := 9999
# 只在開新的一局時有用, 打到一半改不了
const NEW_ONLY := ["hero", "mate", "map", "difficulty", "players", "routed", "endless"]

# 第幾天早上通常長怎樣 (12/28 用 tests/bot.gd 各跑 30 局的中位數, 酒館強化 3 級)
# [等級, 帶幾把招式, 招式等級總和, 進化幾把, 幾種被動, 被動等級總和, 塔的等級, 養分]
const USUAL := {1: [1, 1, 1, 0, 0, 0, 0, 0], 2: [7, 4, 7, 0, 2, 2, 1, 18], 3: [14, 4, 14, 1, 3, 4, 2, 28], 4: [22, 4, 20, 2, 4, 7, 3, 26], 5: [31, 4, 20, 4, 4, 14, 3, 134]}


static func blank() -> Dictionary:
	return {"hero": "獵人", "mate": "", "map": D.MAP, "difficulty": "普通", "players": 1, "routed": false, "endless": false,
		"day": 1, "time": TIMES[0], "boss": NO_BOSS,
		"level": 1, "weapons": {}, "fused": {}, "passives": {}, "power": 100, "haste": 100, "speed": 100, "hp": 100,  # weapons 空的 = 照英雄原本的起始招式
		"wagon": BY_TOWN, "wagon_hp": 100, "towers": KEEP, "built": [], "tower_lv": 1, "parts": [], "stored": 0, "wood": 0, "stone": 0}


# 存檔讀進來的設定整理成能用的: 少的補預設, 不認得的名字丟掉, 數字拉回範圍
static func clean(raw: Variant) -> Dictionary:
	var p := blank()
	if not raw is Dictionary:
		return p
	for part: Array in [["hero", D.HEROES.keys()], ["mate", D.HEROES.keys()], ["map", D.MAPS.keys()], ["difficulty", D.DIFFICULTIES.keys()], ["time", TIMES], ["boss", bosses()], ["towers", TOWERS]]:
		if raw.get(part[0]) is String and part[1].has(raw[part[0]]):
			p[part[0]] = raw[part[0]]
	for part: Array in [["players", 1, 2], ["level", 1, 99], ["wagon", BY_TOWN, wagon_max()], ["tower_lv", 1, D.TOWER_MAX_LV], ["stored", 0, RICH], ["wood", 0, RICH], ["stone", 0, RICH],
			["power", BOOST[0], BOOST[1]], ["haste", BOOST[0], BOOST[1]], ["speed", BOOST[0], BOOST[1]], ["hp", BOOST[0], BOOST[1]], ["wagon_hp", BOOST[0], BOOST[1]]]:
		p[part[0]] = clampi(Meta.whole(raw.get(part[0]), p[part[0]]), part[1], part[2])
	p.routed = raw.get("routed") is bool and raw.routed
	p.endless = raw.get("endless") is bool and raw.endless and not p.routed  # 遠征路線有終點, 不接無盡
	p.day = clampi(Meta.whole(raw.get("day"), 1), 1, last_day(p))
	if p.routed and p.boss == NO_BOSS:  # 遠征的盡頭一定有頭目
		p.boss = D.BOSS
	if raw.get("built") is Array:
		for t in raw.built:
			if t is Array and t.size() == 3 and t[0] is int and t[0] >= 0 and D.TOWERS.has(t[1]) and t[2] is int:
				p.built.append([t[0], t[1], clampi(t[2], 1, D.TOWER_MAX_LV)])
	for part: Array in [["weapons", D.WEAPONS, EVOLVED_LV], ["passives", D.PASSIVES, D.PASSIVE_MAX_LV]]:
		var had = raw.get(part[0])
		if had is Dictionary:
			for id: String in part[1]:
				var lv := clampi(Meta.whole(had.get(id), 0), 0, part[2])
				if lv > 0:
					p[part[0]][id] = lv
	if raw.get("fused") is Dictionary:
		p.fused = pairs(p.weapons, raw.fused)
	p.parts = Meta.names(raw.get("parts"), D.PARTS.keys())
	return p


static func bosses() -> Array:
	return [NO_BOSS] + D.BOSSES + [D.LAST_BOSS]


static func wagon_max() -> int:
	return D.WAGON_SLOTS.size() - 1


static func last_day(p: Dictionary) -> int:
	return LAST_DAY if p.endless else D.NIGHTS_TO_WIN


# 設定改成「第 p.day 天早上通常的強度」: 起始招式加上前面幾把, 進化要配的被動先拿
static func usual(p: Dictionary) -> void:
	var u: Array = USUAL[mini(p.day, USUAL.size())]
	var own: String = D.HEROES[p.hero].weapon
	var arms: Array = [own] + D.WEAPONS.keys().filter(func(w: String) -> bool: return w != own)
	arms = arms.slice(0, u[1])
	var kinds: Array = []
	for id: String in arms.map(func(w: String) -> String: return D.EVOLVE_WITH[w]) + D.PASSIVES.keys():
		if not kinds.has(id) and kinds.size() < u[4]:
			kinds.append(id)
	p.weapons = deal(arms, u[2], D.WEAPON_MAX_LV)
	p.fused = {}
	for w: String in arms.slice(0, u[3]):
		p.weapons[w] = EVOLVED_LV
	p.passives = deal(kinds, u[5], D.PASSIVE_MAX_LV)
	p.level = u[0]
	p.towers = MIXED if u[6] > 0 else NO_TOWER
	p.tower_lv = maxi(u[6], 1)
	p.stored = u[7]


# 把 total 級分給這幾個, 前面的先拿, 一個最多 most 級
static func deal(ids: Array, total: int, most: int) -> Dictionary:
	var out := {}
	for i in total:
		var id: String = ids[i % ids.size()]
		if out.get(id, 0) < most:
			out[id] = out.get(id, 0) + 1
	return out


# ---- 套用 ----

# 剛開的一局 (game.gd 的 start_run 已經照平常擺好) 改成設定的樣子
static func begin(s: Sim, p: Dictionary) -> void:
	if p.boss != NO_BOSS:
		s.boss_run = true
		s.boss_kind = p.boss
	elif s.route.is_empty():
		s.boss_run = false
	s.stored = maxi(s.stored, p.stored)  # 酒館「存糧」、礦工給的比較多就照平常
	shape(s, blank(), p)
	s.level = p.level
	s.seen_level = p.level
	jump(s, p.day, p.time)
	s.beast_hp = s.beast_max
	for who in s.party():
		s.swap(who)
		s.hero_hp = s.hero_max
		s.swap(who)


# 打到一半: was 是現在的樣子 (read 讀的), now 是要改成的樣子。日期或時段有改才跳
static func change(s: Sim, was: Dictionary, now: Dictionary) -> void:
	if now.boss != was.boss:
		s.boss_run = now.boss != NO_BOSS or not s.route.is_empty()
		if now.boss != NO_BOSS:
			s.boss_kind = now.boss
		if s.night and s.day == D.NIGHTS_TO_WIN and s.boss_run:  # 已經是最後一晚: 場上那隻直接換掉
			s.enemies = s.enemies.filter(func(e: Sim.Enemy) -> bool: return not Enemies.is_boss(e.kind))
			Enemies.add(s, s.boss_kind, s.beast + Vector2(700, 0))
		elif not s.boss_run:
			s.enemies = s.enemies.filter(func(e: Sim.Enemy) -> bool: return not Enemies.is_boss(e.kind))
	s.stored = now.stored
	shape(s, was, now)
	if now.level != was.level:
		s.level = now.level
		s.xp = 0
	s.seen_level = s.level
	if now.day != was.day or now.time != was.time:
		jump(s, now.day, now.time)


# 現在這一局的樣子寫成設定。倍率從數字看不出來, 沿用上次套用的 (last)
static func read(s: Sim, last: Dictionary) -> Dictionary:
	var p := last.duplicate(true)
	p.hero = s.hero_kind
	p.map = s.map
	p.difficulty = s.difficulty
	p.players = s.party()
	if s.party() > 1:
		p.mate = s.mates[0].hero_kind
	p.routed = not s.route.is_empty()
	p.endless = s.endless
	p.day = s.day
	p.time = TIMES[2] if s.night else {"dusk": TIMES[1], "dawn": TIMES[3]}.get(s.resting(), TIMES[0]) if s.fork.is_empty() else TIMES[3]
	p.boss = s.boss_kind if s.boss_run else NO_BOSS
	p.level = s.level
	p.weapons = s.weapons.duplicate()
	for w: String in s.evolved:
		if p.weapons.has(w):
			p.weapons[w] = EVOLVED_LV
	p.fused = s.fused.duplicate()
	p.passives = s.passives.duplicate()
	p.wagon = s.wagon_lv
	p.towers = KEEP
	p.built = s.towers.map(func(t: Sim.Tower) -> Array: return [t.slot, t.kind, t.lv])
	p.parts = s.parts.duplicate()
	p.stored = s.stored
	p.wood = s.wood
	p.stone = s.stone
	return p


# 招式、被動、倍率、戰車。升到一半沒選的三選一收掉 (選項可能已經不能選了)
static func shape(s: Sim, was: Dictionary, now: Dictionary) -> void:
	var ratio := s.beast_hp / s.beast_max
	s.beast_max -= guarded(s)  # 守護是另外加的, 不跟著戰車等級和倍率放大: 先拿掉, 最後再加回來
	wagon(s, was, now)
	for who in s.party():
		s.swap(who)
		if not now.weapons.is_empty() and (now.weapons != was.weapons or now.fused != was.fused):
			arm(s, now.weapons, now.fused)
		if now.passives != was.passives:
			learn(s, was, now.passives)
		for part: Array in [["power", "power"], ["haste", "haste"], ["hero_speed", "speed"], ["hero_max", "hp"]]:
			s.set(part[0], s.get(part[0]) * float(now[part[1]]) / was[part[1]])
		s.hero_hp = s.hero_max if now.hp != was.hp or now.passives != was.passives else minf(s.hero_hp, s.hero_max)
		var none: Array[String] = []
		s.picks = none
		s.swap(who)
	s.owed.fill(0)
	s.beast_max += guarded(s)
	s.beast_hp = s.beast_max * ratio


static func guarded(s: Sim) -> float:
	var sum := 0.0
	for who in s.party():
		s.swap(who)
		sum += s.passives.get("守護", 0) * D.GUARD_PASSIVE
		s.swap(who)
	return sum


static func arm(s: Sim, weapons: Dictionary, fused: Dictionary) -> void:
	s.weapons = {}
	s.evolved = {}
	for w: String in weapons:
		s.weapons[w] = mini(weapons[w], D.WEAPON_MAX_LV)
		if weapons[w] >= EVOLVED_LV:
			s.evolved[w] = true
	s.fused = pairs(weapons, fused)


# 合體只留兩把都進化了、而且沒有重複用到的
static func pairs(weapons: Dictionary, fused: Dictionary) -> Dictionary:
	var out := {}
	var used := []
	for a in fused:
		var b = fused[a]
		if a is String and b is String and a != b and weapons.get(a, 0) >= EVOLVED_LV and weapons.get(b, 0) >= EVOLVED_LV and not used.has(a) and not used.has(b):
			out[a] = b
			used.append_array([a, b])
	return out


# 進化過的兩兩合體, 照順序配
static func fuse_all(p: Dictionary) -> void:
	var ready: Array = p.weapons.keys().filter(func(w: String) -> bool: return p.weapons[w] >= EVOLVED_LV)
	p.fused = {}
	for i in ready.size() / 2:
		p.fused[ready[i * 2]] = ready[i * 2 + 1]


# 被動換成 now 這些。每一級加多少只寫在 levelup.gd: 另外開兩局空的, 各加一次, 比差多少
const SUMS := ["magnet", "armor", "regen", "rerolls", "tower_power"]
static func learn(s: Sim, was: Dictionary, now: Dictionary) -> void:
	if s.passives == now:
		return
	var a := taught(s.passives)
	var b := taught(now)
	for key: String in SUMS:
		s.set(key, maxf(0.0, s.get(key) + b.get(key) - a.get(key)))
	for part: Array in [["power", "power"], ["hero_max", "hp"]]:  # 倍率是乘在加完被動之後的
		s.set(part[0], maxf(0.1, s.get(part[0]) + (b.get(part[0]) - a.get(part[0])) * was[part[1]] / 100.0))
	for key: String in ["hero_speed", "haste"]:
		s.set(key, s.get(key) * b.get(key) / a.get(key))
	s.passives = now.duplicate()


static func taught(passives: Dictionary) -> Sim:
	var s := Sim.new()
	s.reset(1)
	for id: String in passives:
		for i in passives[id]:
			Levelup.add_passive(s, id)
	return s


static func wagon(s: Sim, was: Dictionary, now: Dictionary) -> void:
	if now.wagon != BY_TOWN and now.wagon != s.wagon_lv:
		var armor := s.beast_armor - D.WAGON_ARMOR * s.wagon_lv  # 車廂件、神龕加的留著
		var more := s.slots - mini(D.WAGON_SLOTS[s.wagon_lv].size(), D.BASE_SLOTS + s.wagon_lv)  # 局內用木頭加的塔位也是
		s.beast_max /= 1.0 + D.WAGON_HP * s.wagon_lv
		Meta.wagon(s, now.wagon)
		s.beast_armor += armor
		s.slots = clampi(s.slots + more, 0, D.WAGON_SLOTS[s.wagon_lv].size())
		s.towers = s.towers.filter(func(t: Sim.Tower) -> bool: return t.slot < s.slots)
	s.beast_max *= float(now.wagon_hp) / was.wagon_hp
	var plate := "鐵皮外殼"
	s.beast_armor += D.PART_PLATE * (int(now.parts.has(plate)) - int(s.parts.has(plate)))
	s.parts.assign(now.parts)
	s.wood = mini(now.wood, s.cargo_cap)
	s.stone = mini(now.stone, s.cargo_cap)
	if now.towers == KEEP:
		if s.towers.is_empty():  # 剛開的一局
			for part: Array in now.built:
				if part[0] < s.slots:
					put_tower(s, part[0], part[1], part[2])
		return
	s.towers.clear()
	if now.towers == NO_TOWER:
		return
	for i in s.slots:
		put_tower(s, i, D.TOWERS.keys()[i % D.TOWERS.size()] if now.towers == MIXED else now.towers, now.tower_lv)


static func put_tower(s: Sim, slot: int, kind: String, lv: int) -> void:
	var t := Sim.Tower.new()
	t.kind = kind
	t.slot = slot
	t.lv = lv
	s.towers.append(t)


# ---- 日期 ----

# 直接到第 day 天的這個時段。場上的怪和還沒選的畫面都清掉; 走遠征路線的話, 前面幾站隨便走
static func jump(s: Sim, day: int, time: String) -> void:
	var dawn: bool = time == TIMES[3] and day > 1
	clear_foes(s)
	s.loot = []
	s.shelf = []
	s.fork = []
	s.late = false
	s.bet = 0
	s.night = false
	s.day = day - 1 if dawn else day
	s.rest = 0.0
	s.clock = D.DAY_LEN
	s.elite_done = false
	s.events_done = []
	if not s.route.is_empty():
		walk(s, mini(s.day - 1, s.route[-1].layer))
		s.trip = 0.0  # 測試版直接跳到: 騎巨獸去下一站的那一段 (logic/trip.gd) 不用真的走
		s.was = {}
		s.pace = 0.0
		s.ride = 0.0
	if dawn:  # 照平常天亮的規則跑: 車廂件、岔路都會出現
		s.night = true
		s.dawn()
	elif time == TIMES[1]:
		s.clock = 0.0
		s.rest = D.DUSK_REST
	elif time == TIMES[2]:
		s.dusk()


# 遠征路線走到第 layer 層; 已經在那一層就不動
static func walk(s: Sim, layer: int) -> void:
	if s.route[s.node].layer == layer:
		return
	if s.route[s.node].layer > layer:
		s.fork = [0]
		s.trail = []
		s.go(0)  # 回起點, 前面重新長
	while s.route[s.node].layer < layer:
		s.fork = Route.choices(s.route, s.node)
		s.go(s.rng.randi() % s.fork.size())
	s.fork = []


static func clear_foes(s: Sim) -> void:
	s.enemies.clear()
	s.bolts.clear()
	s.zones.clear()
	s.squad.clear()
	s.captor = null


# 跳到下一個時段: 白天 → 入夜前 → 夜晚 → 天亮。最後一晚頭目還在的話當作打倒了
static func skip(s: Sim) -> void:
	if s.state != "play":
		return
	s.shelf = []  # 天亮還沒選的: 車廂件不裝, 路隨便走一條 (不走的話日期和路線會對不上)
	if not s.fork.is_empty():
		s.go(s.rng.randi() % s.fork.size())
		s.trip = 0.0  # 同 jump: 直接到下一站
		s.was = {}
		s.pace = 0.0
		s.ride = 0.0
	if s.night:
		if s.boss() != null and s.day >= D.NIGHTS_TO_WIN:
			clear_foes(s)
		s.dawn()
	elif s.resting() == "dusk":
		s.rest = 0.0
		s.dusk()
	else:
		s.rest = D.DUSK_REST
		s.clock = 0.0


# ---- 場上 ----

# 每一步之前叫一次, on 是打開的開關: hero 英雄不會受傷、wagon 戰車不會壞、clock 時間停住、quiet 不出怪
static func hold(s: Sim, on: Dictionary, delta: float) -> void:
	if on.get("hero", false):
		for who in s.party():
			s.swap(who)
			s.guard = maxf(s.guard, 0.5)
			s.down = 0.0  # 倒著的時候打開: 馬上站起來
			s.hero_hp = s.hero_max
			s.swap(who)
	if on.get("wagon", false):
		s.beast_hp = s.beast_max
	if on.get("clock", false):
		if s.rest > 0.0:
			s.rest += delta
		else:
			s.clock += delta
	if on.get("quiet", false):
		s.wave_cd = 9.0
		s.fill_cd = 9.0
		s.spawn_cd = 9.0
		s.elite_done = true
		s.events_done.assign(["包圍", "衝鋒隊"])


# 「不出怪」關掉: 不用再等 9 秒
static func unhold(s: Sim) -> void:
	s.wave_cd = minf(s.wave_cd, 1.0)
	s.fill_cd = minf(s.fill_cd, 1.0)
	s.spawn_cd = minf(s.spawn_cd, 1.0)


# 在英雄右邊叫出 count 隻怪, 排成一團
static func summon(s: Sim, kind: String, count: int, elite: bool) -> void:
	for i in count:
		var at := s.hero + Vector2(260 + (i / 5) * 40, (i % 5 - 2) * 44)
		if elite and not Enemies.is_boss(kind):
			Enemies.add_elite(s, kind, at)
		else:
			Enemies.add(s, kind, at)
		if not s.enemies.is_empty():
			s.enemies.back().awake = true


static func heal(s: Sim) -> void:
	s.beast_hp = s.beast_max
	for who in s.party():
		s.swap(who)
		s.hero_hp = s.hero_max
		s.down = 0.0
		s.swap(who)


static func level_up(s: Sim) -> void:
	Levelup.gain(s, maxi(Levelup.need(s) - s.xp, 0))
