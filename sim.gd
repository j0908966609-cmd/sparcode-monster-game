extends RefCounted
# 遊戲邏輯 (不碰畫面和節點, 方便無頭測試)

const D := preload("res://data.gd")

class Enemy:
	var kind: String
	var pos: Vector2
	var hp: float
	var max_hp: float
	var flash := 0.0
	var kb := Vector2.ZERO
	var cd := 0.0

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

var beast := Vector2.ZERO
var beast_hp := 0.0
var stored := 0  # 巨獸身上的養分

var hero := Vector2.ZERO
var hero_hp := 0.0
var hero_speed := 0.0
var down := 0.0
var carried := 0
var magnet := 0.0
var power := 1.0  # 傷害倍率

var level := 1
var xp := 0
var picks: Array[String] = []  # 非空代表升級三選一中 (遊戲暫停)
var weapons := {}  # 名稱 -> 等級
var weapon_cd := {}
var axe_tick := 0.0

var enemies: Array[Enemy] = []
var towers: Array[Tower] = []
var bolts: Array[Bolt] = []
var crystals: Array[Dictionary] = []  # {pos, hp}
var gems: Array[Vector2] = []  # 經驗
var orbs: Array[Vector2] = []  # 養分

# 給畫面用的事件 (每幀由畫面讀走後清空)
var shots: Array = []  # [起點, 終點]
var hits: Array = []  # [位置, 傷害]
var pops: Array[Vector2] = []  # 怪死掉的位置
var bursts: Array = []  # [位置, 半徑]
var sounds: Array[String] = []
var quake := 0.0
var hero_hit := 0.0


func reset(seed_value := 0) -> void:
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	state = "play"
	night = false
	day = 1
	clock = D.DAY_LEN
	wave_cd = 0.0
	spawn_cd = 2.0
	beast = Vector2.ZERO
	beast_hp = D.BEAST_HP
	stored = 0
	hero = Vector2(0, 140)
	hero_hp = D.HERO_HP
	hero_speed = D.HERO_SPEED
	down = 0.0
	carried = 0
	magnet = D.MAGNET
	power = 1.0
	level = 1
	xp = 0
	picks = []
	weapons = {"飛刀": 1}
	weapon_cd = {}
	enemies = []
	towers = []
	bolts = []
	gems = []
	orbs = []
	crystals = []
	spawn_crystals(beast.x + 200, beast.x + 1400)


func paused() -> bool:
	return state != "play" or not picks.is_empty()


func step(delta: float, move: Vector2) -> void:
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
		# 前方持續長出養分晶簇
		var ahead := beast.x + 1400
		if crystals.is_empty() or crystals.back().pos.x < ahead - 300:
			spawn_crystals(ahead - 300, ahead)

	move_hero(delta, move)
	spawn_enemies(delta)
	move_enemies(delta)
	move_bolts(delta)
	if down <= 0.0:
		attack(delta)
		gather(delta)
		collect(delta)
	run_towers(delta)
	hero_hit = maxf(0.0, hero_hit - delta)
	quake = maxf(0.0, quake - 30.0 * delta)
	if beast_hp <= 0.0:
		state = "lost"


func dusk() -> void:
	night = true
	clock = D.NIGHT_LEN
	wave_cd = 1.0


func dawn() -> void:
	if day >= D.NIGHTS_TO_WIN:
		state = "won"
		return
	night = false
	day += 1
	clock = D.DAY_LEN
	enemies = enemies.filter(func(e: Enemy) -> bool: return e.pos.distance_to(hero) < 400)  # 黑潮退去, 只留身邊的
	bolts = []


func move_hero(delta: float, move: Vector2) -> void:
	if down > 0.0:
		down -= delta
		if down <= 0.0:
			hero = beast + Vector2(0, 140)
			hero_hp = D.HERO_HP
		return
	hero += move.limit_length(1.0) * hero_speed * delta
	if hero.distance_to(beast) < D.BEAST_REACH and carried > 0:
		stored += carried
		carried = 0
		sounds.append("store")
	if hero_hp <= 0.0:
		down = D.HERO_DOWN
		carried = carried / 2  # 倒下掉一半
		sounds.append("down")


func spawn_crystals(from_x: float, to_x: float) -> void:
	var x := from_x
	while x < to_x:
		x += rng.randf_range(90, 180)
		var side := 1.0 if rng.randf() < 0.5 else -1.0
		var y := beast.y + side * rng.randf_range(160, 520)  # 離路越遠越多
		crystals.append({"pos": Vector2(x, y), "hp": D.CRYSTAL_HP})


func enemy_scale() -> float:
	return 1.0 + 0.45 * (day - 1)


func add_enemy(kind: String, pos: Vector2) -> void:
	if enemies.size() >= D.ENEMY_CAP:
		return
	var e := Enemy.new()
	e.kind = kind
	e.pos = pos
	e.max_hp = D.ENEMIES[kind].hp * enemy_scale()
	e.hp = e.max_hp
	e.cd = rng.randf_range(0.5, D.SPIT_EVERY)
	enemies.append(e)


func spawn_enemies(delta: float) -> void:
	if night:
		wave_cd -= delta
		if wave_cd > 0.0:
			return
		wave_cd = 7.0
		var side := rng.randf() * TAU  # 每一波從一個方向湧來
		var count := 5 + day * day * 2
		for i in count:
			var at := beast + Vector2.from_angle(side + rng.randf_range(-0.6, 0.6)) * rng.randf_range(650, 800)
			var roll := rng.randf()
			var kind := "爬行者"
			if roll < 0.12 + 0.03 * day:
				kind = "重甲"
			elif roll < 0.35:
				kind = "衝鋒者"
			elif roll < 0.5 and day >= 2:
				kind = "吐酸者"
			add_enemy(kind, at)
	else:
		spawn_cd -= delta
		if spawn_cd > 0.0:
			return
		spawn_cd = maxf(0.8, 2.6 - day * 0.3)
		# 白天零星的怪, 離巨獸越遠越多
		var far := clampf(hero.distance_to(beast) / 600.0, 0.0, 1.5)
		for i in 1 + int(far * 1.5):
			var at := hero + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(450, 600)
			add_enemy("吐酸者" if rng.randf() < 0.2 and day >= 2 else "爬行者", at)


func move_enemies(delta: float) -> void:
	for e in enemies:
		var info: Dictionary = D.ENEMIES[e.kind]
		e.flash = maxf(0.0, e.flash - delta)
		if e.kb != Vector2.ZERO:
			e.pos += e.kb * delta
			e.kb = e.kb.move_toward(Vector2.ZERO, 1400 * delta)
		if not night and down > 0.0:
			continue  # 白天的怪只追英雄; 英雄倒下時原地等
		var chase: bool = info.chase and down <= 0.0 and (e.pos.distance_to(hero) < D.CHASE_RANGE or not night)
		var target := hero if chase else beast
		var dist := e.pos.distance_to(target)
		if e.kind == "吐酸者" and chase:
			e.cd -= delta
			if dist < D.SPIT_RANGE and e.cd <= 0.0:
				e.cd = D.SPIT_EVERY
				var b := Bolt.new()
				b.pos = e.pos
				b.vel = e.pos.direction_to(hero) * 170
				bolts.append(b)
			if dist < D.SPIT_RANGE * 0.8:
				continue  # 保持距離
		e.pos += e.pos.direction_to(target) * info.speed * delta
		if target == hero and dist < info.size + 14:
			hurt_hero(info.hit * delta)
		elif target == beast and dist < 90:
			beast_hp -= info.hit * delta


func move_bolts(delta: float) -> void:
	for b in bolts:
		b.pos += b.vel * delta
		b.t -= delta
		if down <= 0.0 and b.pos.distance_to(hero) < 16:
			hurt_hero(D.ENEMIES["吐酸者"].hit)
			b.t = 0.0
	bolts = bolts.filter(func(b: Bolt) -> bool: return b.t > 0.0)


func hurt_hero(amount: float) -> void:
	hero_hp -= amount
	if hero_hit <= 0.0:
		hero_hit = 0.25
		quake = maxf(quake, 4.0)
		sounds.append("hurt")


# from: 攻擊從哪裡來, 怪會往反方向退; 不給就不退
func hurt(e: Enemy, amount: float, from = null) -> void:
	e.hp -= amount
	e.flash = 0.1
	if hits.size() < 80:
		hits.append([e.pos, amount])
	sounds.append("hit")
	if from != null and from != e.pos:
		e.kb = (e.pos - from).normalized() * minf(120.0 + amount * 10.0, 420.0)
	if e.hp <= 0.0:
		enemies.erase(e)
		for i in D.ENEMIES[e.kind].xp:
			gems.append(e.pos + Vector2(rng.randf_range(-10, 10), rng.randf_range(-10, 10)))
		pops.append(e.pos)
		sounds.append("kill")
		if e.pos.distance_to(hero) < 320:
			quake = maxf(quake, 1.5)


func nearest(from: Vector2, reach: float) -> Enemy:
	var best: Enemy = null
	var best_d := reach
	for e in enemies:
		var d := from.distance_to(e.pos)
		if d < best_d:
			best = e
			best_d = d
	return best


func axe_reach() -> float:
	return 60.0 + weapons.get("旋斧", 0) * 8.0


func nova_reach() -> float:
	return 110.0 + weapons.get("火環", 0) * 20.0


func attack(delta: float) -> void:
	for w in weapons:
		var lv: int = weapons[w]
		weapon_cd[w] = weapon_cd.get(w, 0.0) - delta
		if weapon_cd[w] > 0.0:
			continue
		if w == "飛刀":
			var shots_left := 1 + int(lv >= 3) + int(lv >= 5)
			var done := false
			for i in shots_left:
				var e := nearest(hero, 280)
				if e == null:
					break
				shots.append([hero, e.pos])
				hurt(e, (12.0 + 4.0 * (lv - 1)) * power, hero)
				done = true
			if done:
				weapon_cd[w] = 0.5
				sounds.append("knife")
		elif w == "旋斧":
			weapon_cd[w] = 0.35
			var reach := axe_reach()
			for e in enemies.duplicate():
				var d := hero.distance_to(e.pos)
				if d < reach + 18 and d > reach - 30:
					hurt(e, (5.0 + 2.5 * lv) * power, hero)
		elif w == "落雷":
			var near := enemies.filter(func(e: Enemy) -> bool: return hero.distance_to(e.pos) < 420)
			if near.is_empty():
				continue
			weapon_cd[w] = 2.2
			for i in mini(lv, near.size()):
				var e: Enemy = near[rng.randi() % near.size()]
				shots.append([e.pos + Vector2(0, -320), e.pos])
				hurt(e, 26.0 * power)
			quake = maxf(quake, 3.0)
			sounds.append("zap")
		elif w == "火環":
			weapon_cd[w] = 3.0
			bursts.append([hero, nova_reach()])
			for e in enemies.duplicate():
				if hero.distance_to(e.pos) < nova_reach():
					hurt(e, (10.0 + 5.0 * lv) * power, hero)
			sounds.append("boom")


# 靠近晶簇就會敲 (邊走邊敲, 不用站定); 敲碎掉養分
func gather(delta: float) -> void:
	for c in crystals.duplicate():
		if hero.distance_to(c.pos) < 46:
			c.hp -= 30.0 * delta
			if c.hp <= 0.0:
				crystals.erase(c)
				for i in D.CRYSTAL_VALUE:
					orbs.append(c.pos + Vector2(rng.randf_range(-20, 20), rng.randf_range(-20, 20)))
				sounds.append("crack")
	# 被甩在後面太遠的晶簇清掉
	crystals = crystals.filter(func(c: Dictionary) -> bool: return c.pos.x > beast.x - 1500)


func collect(delta: float) -> void:
	var got_xp := 0
	var keep: Array[Vector2] = []
	for g in gems:
		var p := g
		if hero.distance_to(p) < magnet:
			p = p.move_toward(hero, 420 * delta)
		if hero.distance_to(p) < 16:
			got_xp += 1
		else:
			keep.append(p)
	gems = keep
	var keep_orbs: Array[Vector2] = []
	for o in orbs:
		var p := o
		if hero.distance_to(p) < magnet:
			p = p.move_toward(hero, 420 * delta)
		if hero.distance_to(p) < 16:
			carried += 1
			sounds.append("orb")
		else:
			keep_orbs.append(p)
	orbs = keep_orbs
	if got_xp > 0:
		sounds.append("gem")
		gain(got_xp)


func need() -> int:
	return 5 + level * 6


func gain(amount: int) -> void:
	xp += amount
	if not picks.is_empty() or xp < need():
		return
	xp -= need()
	level += 1
	var pool: Array[String] = []
	for p in D.PASSIVES:
		pool.append(p)
	for w in D.WEAPONS:
		var owned: bool = weapons.has(w)
		if (owned and weapons[w] < D.WEAPON_MAX_LV) or (not owned and weapons.size() < D.WEAPON_SLOTS):
			pool.append(w)
	# 洗牌 (用自己的亂數, 測試才能重現)
	for i in range(pool.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var tmp := pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	picks = pool.slice(0, 3)
	sounds.append("level")


func pick(i: int) -> void:
	if i < 0 or i >= picks.size():
		return
	var p := picks[i]
	if D.WEAPONS.has(p):
		weapons[p] = weapons.get(p, 0) + 1
	elif p == "力量":
		power += 0.15
	elif p == "腳程":
		hero_speed *= 1.12
	elif p == "磁力":
		magnet += 40.0
	picks = []
	gain(0)  # 經驗夠就連升


# ---- 塔 ----

func slot_pos(i: int) -> Vector2:
	return beast + D.SLOTS[i]


func slot_near_hero() -> int:
	if down > 0.0:
		return -1
	for i in D.SLOTS.size():
		if hero.distance_to(slot_pos(i)) < D.SLOT_REACH:
			return i
	return -1


func tower_at(slot: int) -> Tower:
	for t in towers:
		if t.slot == slot:
			return t
	return null


func upgrade_cost(t: Tower) -> int:
	return int(D.TOWERS[t.kind].cost * (0.8 + 0.6 * t.lv))


# 在英雄所在的塔位蓋塔; 已經有塔就升級。成功回傳 true
func build(kind: String) -> bool:
	var slot := slot_near_hero()
	if slot < 0 or state != "play":
		return false
	var t := tower_at(slot)
	if t != null:
		if t.lv >= D.TOWER_MAX_LV or stored < upgrade_cost(t):
			return false
		stored -= upgrade_cost(t)
		t.lv += 1
	else:
		var cost: int = D.TOWERS[kind].cost
		if stored < cost:
			return false
		stored -= cost
		t = Tower.new()
		t.kind = kind
		t.slot = slot
		towers.append(t)
	sounds.append("build")
	return true


func run_towers(delta: float) -> void:
	for t in towers:
		var info: Dictionary = D.TOWERS[t.kind]
		t.cd -= delta
		if t.cd > 0.0:
			continue
		var from := slot_pos(t.slot)
		var e := nearest(from, info.reach)
		if e == null:
			continue
		t.cd = info.cd
		var amount: float = info.power * (1.0 + 0.5 * (t.lv - 1))
		shots.append([from, e.pos])
		var at := e.pos
		if info.splash > 0.0:
			bursts.append([at, info.splash])
			sounds.append("boom")
			for other in enemies.duplicate():
				if at.distance_to(other.pos) < info.splash:
					hurt(other, amount, from)
		else:
			hurt(e, amount, from)


func clear_events() -> void:
	shots = []
	hits = []
	pops = []
	bursts = []
	sounds = []
