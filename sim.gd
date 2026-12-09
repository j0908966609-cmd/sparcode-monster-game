extends RefCounted
# 遊戲狀態和每幀的主流程 (不碰畫面和節點, 方便無頭測試)
# 各功能的細節在 logic/ 底下, 一個功能一個檔案

const D := preload("res://data.gd")
const Hero := preload("res://logic/hero.gd")
const Enemies := preload("res://logic/enemies.gd")
const Weapons := preload("res://logic/weapons.gd")
const Gather := preload("res://logic/gather.gd")
const Levelup := preload("res://logic/levelup.gd")
const Towers := preload("res://logic/towers.gd")
const Chest := preload("res://logic/chest.gd")
const Meta := preload("res://logic/meta.gd")
const Pickups := preload("res://logic/pickups.gd")

class Enemy:
	var kind: String
	var pos: Vector2
	var hp: float
	var max_hp: float
	var flash := 0.0
	var kb := Vector2.ZERO
	var cd := 0.0
	var awake := false  # 白天的怪醒來前在原地等
	var slow := 0.0  # 被寒霜減速的剩餘秒數
	var slow_mul := 1.0  # 減速時的速度倍率
	var freeze := 0.0  # 被沙漏停住的剩餘秒數 (不動、不咬、不吐)
	var elite := false  # 精英: 血多、不會被擊退, 死掉掉寶箱

class Tower:
	var kind: String
	var slot: int
	var lv := 1
	var cd := 0.0

class Bolt:  # 吐酸者的酸液
	var pos: Vector2
	var vel: Vector2
	var t := 3.0

var rng := RandomNumberGenerator.new()

var state := "play"  # play / won / lost
var night := false
var day := 1
var clock := 0.0
var wave_cd := 0.0
var spawn_cd := 0.0
var fill_cd := 0.0  # 夜晚怪太少時, 多久後補下一隻
var events_done: Array[String] = []  # 這個夜晚已經發生過的事件
var alert := ""  # 事件提示 (給畫面顯示)
var alert_t := 0.0  # 提示還要顯示幾秒

var beast := Vector2.ZERO
var beast_hp := 0.0
var beast_max := 0.0
var stored := 0  # 巨獸身上的養分

var hero := Vector2.ZERO
var hero_hp := 0.0
var hero_max := 0.0
var hero_speed := 0.0
var down := 0.0
var carried := 0
var magnet := 0.0
var power := 1.0  # 傷害倍率
var armor := 0.0  # 受到的傷害減少比例
var haste := 1.0  # 武器冷卻變快的倍率
var regen := 0.0  # 每秒回血
var kills := 0
var boss_run := false  # 這局有頭目
var threat := 0  # 威脅等級: 打倒頭目的次數, 越高怪越強
var boss_killed := false
var hero_kind := "獵人"
var difficulty := "普通"
var locked: Array = []  # 還沒在鐵匠鋪解鎖的武器, 不會出現在升級選項

var level := 1
var xp := 0
var picks: Array[String] = []  # 非空代表升級三選一中 (遊戲暫停)
var loot_bones := 0  # 這局從寶箱拿到的獸骨, 結算時加進去
var rerolls := 0  # 這局還能重抽升級選項幾次
var weapons := {}  # 名稱 -> 等級
var passives := {}  # 名稱 -> 等級
var evolved := {}  # 已進化的武器 (名稱 -> true)
var loot: Array[String] = []  # 開寶箱拿到的東西, 非空代表開箱畫面中 (遊戲暫停)
var elite_done := false  # 這個白天／夜晚的精英已經出過
var weapon_cd := {}
var axe_tick := 0.0

var enemies: Array[Enemy] = []
var towers: Array[Tower] = []
var bolts: Array[Bolt] = []
var crystals: Array[Dictionary] = []  # {pos, hp}
var gems: Array[Vector2] = []  # 經驗
var orbs: Array[Vector2] = []  # 養分
var zones: Array[Dictionary] = []  # 毒池 {pos, r, t, dps, tick}
var chests: Array[Vector2] = []  # 地上的寶箱
var pickups: Array[Dictionary] = []  # 地上道具 {pos, kind}

# 給畫面用的事件 (每幀由畫面讀走後清空)
var shots: Array = []  # [起點, 終點]
var hits: Array = []  # [位置, 傷害]
var pops: Array[Vector2] = []  # 怪死掉的位置
var bursts: Array = []  # [位置, 半徑]
var sounds: Array[String] = []
var quake := 0.0
var hero_hit := 0.0
var vacuum := 0.0  # 天亮時地上的經驗寶石全部飛向英雄, 剩餘秒數


func reset(seed_value := 0, upgrades := {}, boss := false, threat_level := 0, locked_weapons: Array = [], hero_name := "獵人", difficulty_name := "普通") -> void:  # upgrades: 局外強化等級
	p2 = {}
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	state = "play"
	hero_kind = hero_name
	difficulty = difficulty_name
	night = false
	day = 1
	clock = D.DAY_LEN
	wave_cd = 0.0
	spawn_cd = 2.0
	beast = Vector2.ZERO
	beast_max = D.BEAST_HP
	beast_hp = beast_max
	stored = 0
	hero = Vector2(0, 140)
	hero_max = D.HEROES[hero_kind].hp
	hero_hp = hero_max
	hero_speed = D.HEROES[hero_kind].speed
	down = 0.0
	carried = 0
	magnet = D.MAGNET
	power = 1.0
	armor = 0.0
	haste = 1.0
	regen = 0.0
	kills = 0
	boss_run = boss
	threat = threat_level
	boss_killed = false
	locked = locked_weapons
	level = 1
	xp = 0
	picks = []
	rerolls = D.REROLLS
	loot_bones = 0
	weapons = {D.HEROES[hero_kind].weapon: 1}
	weapon_cd = {}
	passives = {}
	evolved = {}
	loot = []
	elite_done = false
	chests = []
	enemies = []
	towers = []
	bolts = []
	gems = []
	orbs = []
	crystals = []
	zones = []
	pickups = []
	fill_cd = 0.0
	events_done = []
	alert = ""
	alert_t = 0.0
	vacuum = 0.0
	Gather.spawn_crystals(self, beast.x + 200, beast.x + 1400)
	Meta.apply(self, upgrades)


func paused() -> bool:
	return state != "play" or not picks.is_empty() or not loot.is_empty()


func step(delta: float, move: Vector2) -> void:
	own_picks()
	if paused():
		return
	clock -= delta
	if clock <= 0.0:
		if night:
			dawn()
		else:
			dusk()
	if not night:
		beast.x += D.BEAST_PACE * delta
		Gather.grow_ahead(self)

	Hero.move(self, delta, move)
	if not p2.is_empty():
		swap_p2()
		Hero.move(self, delta, p2_move)
		swap_p2()
	Enemies.spawn(self, delta)
	Enemies.spawn_elite(self)
	move_enemies(delta)
	Enemies.move_bolts(self, delta)
	if not p2.is_empty():  # 酸液也打得到 2P
		for b in bolts:
			if p2.down <= 0.0 and b.t > 0.0 and b.pos.distance_to(p2.hero) < 16:
				swap_p2()
				Hero.hurt(self, D.ENEMIES["吐酸者"].hit)
				swap_p2()
				b.t = 0.0
	if down <= 0.0:
		Weapons.attack(self, delta)
		Gather.gather(self, delta)
		Gather.collect(self, delta)
		Chest.open_near(self)
	if not p2.is_empty():
		swap_p2()
		if down <= 0.0:
			Weapons.attack(self, delta)
			Gather.gather(self, delta)
			Gather.collect(self, delta)
			var seen := loot.size()
			Chest.open_near(self)
			for j in range(seen, loot.size()):
				loot[j] = "2P：" + loot[j]
		hero_hit = maxf(0.0, hero_hit - delta)
		swap_p2()
	Towers.run(self, delta)
	Weapons.tick_zones(self, delta)
	Pickups.run(self, delta)
	alert_t = maxf(0.0, alert_t - delta)
	hero_hit = maxf(0.0, hero_hit - delta)
	vacuum = maxf(0.0, vacuum - delta)
	quake = maxf(0.0, quake - 30.0 * delta)
	if beast_hp <= 0.0:
		state = "lost"
	own_picks()


func dusk() -> void:
	night = true
	clock = D.NIGHT_LEN
	wave_cd = 1.0
	elite_done = false
	fill_cd = 0.0
	events_done = []
	if boss_run and day >= D.NIGHTS_TO_WIN:
		Enemies.add(self, D.BOSS, beast + Vector2.from_angle(rng.randf() * TAU) * 700)
		sounds.append("dusk")


func boss() -> Enemy:
	for e in enemies:
		if e.kind == D.BOSS:
			return e
	return null


func dawn() -> void:
	if day >= D.NIGHTS_TO_WIN:
		if boss() != null:  # 頭目還活著, 天不會亮
			clock = 5.0
			return
		state = "won"
		return
	night = false
	day += 1
	vacuum = D.DAWN_VACUUM  # 黑潮退去, 塔在夜裡打下的經驗全部收回來
	clock = D.DAY_LEN
	elite_done = false
	enemies = enemies.filter(func(e: Enemy) -> bool: return e.elite or e.pos.distance_to(hero) < 400)  # 黑潮退去, 只留身邊的和精英
	for e in enemies:
		if e.elite:
			e.awake = true  # 夜裡沒打倒的精英白天繼續追
	bolts = []


func clear_events() -> void:
	shots = []
	hits = []
	pops = []
	bursts = []
	sounds = []


# ---- 給畫面和測試用的捷徑 (實際做法在 logic/) ----

func add_enemy(kind: String, pos: Vector2) -> void:
	Enemies.add(self, kind, pos)


func add_elite(kind: String, pos: Vector2) -> void:
	Enemies.add_elite(self, kind, pos)


func take_loot() -> void:  # 開箱畫面按「收下」
	loot = []


func hurt(e: Enemy, amount: float, from = null) -> void:
	Enemies.hurt(self, e, amount, from)


func attack(delta: float) -> void:
	Weapons.attack(self, delta)


func axe_reach() -> float:
	return Weapons.axe_reach(self)


func collect(delta: float) -> void:
	Gather.collect(self, delta)


func need() -> int:
	return Levelup.need(self)


func pick(i: int) -> void:
	own_picks()
	var valid := i >= 0 and i < picks.size()
	if picks_owner == 1:
		swap_p2()
	Levelup.pick(self, i)
	if picks_owner == 1:
		swap_p2()
	if not p2.is_empty() and valid:  # 實驗: 兩人輪流選升級
		p2_turn = 1 - p2_turn
	picks_owner = -1
	own_picks()


# ---- 實驗：第二位玩家 (D-019 提議中, 這個分支不合併) ----
# 和英雄有關的變數存在 p2, 每步把它換進來跑一次英雄的規則。經驗、升級共用, 升級只有 1P 選
const P2_KEYS := ["hero", "hero_hp", "hero_max", "hero_speed", "down", "carried", "magnet", "power", "armor", "haste", "regen", "weapons", "passives", "evolved", "weapon_cd", "hero_hit", "hero_kind"]
var p2 := {}  # 空 = 單人
var p2_move := Vector2.ZERO
var p2_turn := 0  # 下一次升級輪到誰選: 0 = 1P, 1 = 2P
var picks_owner := -1  # 現在的三選一是替誰抽的 (-1 = 還沒確認)


# 升級選項要照「輪到誰」的武器和被動來抽 (撿到經驗的人不一定是輪到的人)
func own_picks() -> void:
	if picks.is_empty():
		picks_owner = -1
		return
	if p2.is_empty() or picks_owner == p2_turn:
		picks_owner = 0 if p2.is_empty() else picks_owner
		return
	if p2_turn == 1:
		swap_p2()
	Levelup.roll(self)
	if p2_turn == 1:
		swap_p2()
	picks_owner = p2_turn


func slot_near_p2() -> int:
	if p2.is_empty():
		return -1
	swap_p2()
	var i := slot_near_hero()
	swap_p2()
	return i

func add_p2(kind := "") -> void:
	if kind == "":  # 2P 用另一隻英雄, 畫面上分得出來
		kind = "鬥士" if hero_kind == "獵人" else "獵人"
	p2 = {}
	p2_turn = 0
	picks_owner = -1
	for k in P2_KEYS:
		p2[k] = get(k)  # 局外強化 (利爪、嗅覺…) 兩人都套
	p2.hero = hero + Vector2(0, 60)
	p2.hero_kind = kind
	p2.hero_max = hero_max - D.HEROES[hero_kind].hp + D.HEROES[kind].hp  # 保留堅韌加的血量
	p2.hero_hp = p2.hero_max
	p2.hero_speed = hero_speed * D.HEROES[kind].speed / D.HEROES[hero_kind].speed
	p2.weapons = {D.HEROES[kind].weapon: 1}
	p2.passives = {}
	p2.evolved = {}
	p2.weapon_cd = {}


func swap_p2() -> void:
	for k in P2_KEYS:
		var v = get(k)
		set(k, p2[k])
		p2[k] = v


# 這隻怪這一步要追 2P 嗎。只把「真的會追 2P」的分給 2P, 打巨獸的都留在 1P 那群, 咬巨獸的嘴數上限才不會算兩次
func goes_for_p2(foe: Enemy) -> bool:
	var d2 := foe.pos.distance_to(p2.hero)
	if down <= 0.0 and d2 >= foe.pos.distance_to(hero):
		return false
	if night:
		return D.ENEMIES[foe.kind].chase and d2 < D.CHASE_RANGE
	return d2 < foe.pos.distance_to(beast)


# 怪分成兩群: 會追 2P 的那群, 把 2P 換進來再跑一次移動
func move_enemies(delta: float) -> void:
	if p2.is_empty() or p2.down > 0.0:
		Enemies.move(self, delta)
		return
	var mine: Array[Enemy] = []
	var rest: Array[Enemy] = []
	for e in enemies:
		if goes_for_p2(e):
			mine.append(e)
		else:
			rest.append(e)
	enemies.assign(rest)
	Enemies.move(self, delta)
	rest.assign(enemies)
	swap_p2()
	enemies.assign(mine)
	Enemies.move(self, delta)
	mine.assign(enemies)
	swap_p2()
	enemies.assign(rest + mine)


func reroll() -> bool:
	if picks_owner == 1:
		swap_p2()
	var ok := Levelup.reroll(self)
	if picks_owner == 1:
		swap_p2()
	return ok


func slot_pos(i: int) -> Vector2:
	return Towers.slot_pos(self, i)


func slot_near_hero() -> int:
	return Towers.slot_near_hero(self)


func tower_at(slot: int) -> Tower:
	return Towers.tower_at(self, slot)


func upgrade_cost(t: Tower) -> int:
	return Towers.upgrade_cost(t)


func build(kind: String) -> bool:
	return Towers.build(self, kind)


func run_towers(delta: float) -> void:
	Towers.run(self, delta)
