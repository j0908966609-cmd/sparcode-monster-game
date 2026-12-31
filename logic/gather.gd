extends RefCounted
# 採集：晶簇生成、敲碎、撿經驗和養分

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Levelup := preload("res://logic/levelup.gd")
const Pickups := preload("res://logic/pickups.gd")
const Terrain := preload("res://logic/terrain.gd")


static func spawn_crystals(s: Sim, from_x: float, to_x: float) -> void:
	var x := from_x
	var here := s.here()
	var dense: float = (1.0 + D.PARTY_CRYSTALS * s.mates.size()) * here.get("crystals", 1.0)  # 多人時長得比較密 (D-039 提議中)
	var beside: Array = here.get("beside", D.BESIDE)
	while x < to_x:
		x += s.rng.randf_range(90, 180) / dense
		var side := 1.0 if s.rng.randf() < 0.5 else -1.0
		var y := s.lane(x) + side * s.rng.randf_range(160, 520)  # 離路越遠越多
		s.crystals.append({"pos": Vector2(x, y), "hp": D.CRYSTAL_HP})
		s.grown += 1  # D-025 提議中: 照長過幾個晶簇決定旁邊要不要多一棵樹或一塊石頭 (不多抽亂數)
		var kind: String = beside[s.grown % beside.size()]
		var at := Vector2(x + (50 if kind == "樹" else -50), y + side * 70)
		if kind != "" and not Terrain.wet(s, at):  # 凱昀 12/15: 樹、石頭不長在河、湖上
			s.crystals.append({"pos": at, "hp": D.CRYSTAL_HP, "kind": kind})


# 前方持續長出養分晶簇。要長在所有人的畫面外: 英雄跑到戰車前面、多人時鏡頭拉遠, 都不能在看得到的地方冒出來
const GROW_PAST := 1900.0  # 離跑最前面的英雄這麼遠才長 (2 人鏡頭拉到 0.6 倍、又偏向另一人時, 畫面前緣約在英雄前方 1750)
static func grow_ahead(s: Sim) -> void:
	var lead := s.hero.x if s.down <= 0.0 else s.beast.x
	for m in s.mates:
		if m.down <= 0.0:
			lead = maxf(lead, (m.hero as Vector2).x)
	var ahead := maxf(s.beast.x + 1400, lead + GROW_PAST)
	if s.crystals.is_empty() or s.crystals.back().pos.x < ahead - 300:
		spawn_crystals(s, ahead - 300, ahead)


# 靠近晶簇就會敲 (邊走邊敲, 不用站定); 敲碎掉養分
static func gather(s: Sim, delta: float) -> void:
	var here := s.here()
	var tree_wood: int = D.TREE_WOOD + here.get("wood", 0)
	for c in s.crystals.duplicate():
		if s.hero.distance_to(c.pos) < 46:
			c.hp -= 30.0 * delta
			if c.hp <= 0.0:
				s.crystals.erase(c)
				var kind: String = c.get("kind", "")
				s.sounds.append("chop" if kind == "樹" else "rock" if kind == "石" else "crack")  # 砍樹、敲石頭、敲碎晶簇各有自己的聲音
				if c.get("kind", "") == "樹":  # D-025 提議中: 樹和石頭只給木頭、石頭 (這局結束帶回王城)
					load_cargo(s, tree_wood, 0)
					continue
				if c.get("kind", "") == "石":
					load_cargo(s, 0, D.ROCK_STONE + here.get("stone", 0))
					continue
				for i in D.CRYSTAL_XP:
					s.gems.append(c.pos + Vector2(s.rng.randf_range(-12, 12), s.rng.randf_range(-12, 12)))
				for i in D.CRYSTAL_VALUE:
					s.orbs.append(c.pos + Vector2(s.rng.randf_range(-20, 20), s.rng.randf_range(-20, 20)))
				Pickups.drop(s, c.pos, D.PICKUP_FROM_CRYSTAL)
	for k: Vector2i in s.woods.keys():  # 森林的樹: 一樣邊走邊砍, 倒了留樹樁 (cut <= 0)
		var at: Vector2 = s.woods[k]
		if at.x < s.beast.x - 1500:
			s.woods.erase(k)
			s.cut.erase(k)  # 砍過的紀錄跟著樹一起丟, 不然整局一直長
		elif s.hero.distance_to(at) < 46 and s.cut.get(k, 1.0) > 0.0:
			s.cut[k] = s.cut.get(k, D.CRYSTAL_HP) - 30.0 * delta
			if s.cut[k] <= 0.0:
				s.sounds.append("chop")
				load_cargo(s, tree_wood, 0)
	# 被甩在後面太遠的晶簇清掉
	s.crystals = s.crystals.filter(func(c: Dictionary) -> bool: return c.pos.x > s.beast.x - 1500)


# 木頭、石頭裝上馬車, 裝不下的丟掉並提醒 (D-034 提議中)
static func load_cargo(s: Sim, wood: int, stone: int) -> void:
	var full := (wood > 0 and s.wood + wood > s.cargo_cap) or (stone > 0 and s.stone + stone > s.cargo_cap)
	s.wood = mini(s.cargo_cap, s.wood + wood)
	s.stone = mini(s.cargo_cap, s.stone + stone)
	if full:
		s.alert = "馬車裝滿了！木頭石頭最多各 %d" % s.cargo_cap
		s.alert_t = D.ALERT_TIME


# 多人: 這一點離現在這位玩家最近 (倒下的人、吸不到這一點的人不算)。經驗和養分只讓最近的那位吸,
# 不然兩人都在吸的時候, 同一顆這一幀往 1P 飛、下一幀往 2P 飛, 在兩人中間來回抖
# gem: 這一點是經驗 (多了磁石和「守在戰車旁」兩種吸法), 不是養分
static func mine(s: Sim, p: Vector2, gem := false) -> bool:
	var d := s.hero.distance_squared_to(p)
	for m in s.mates:
		var at: Vector2 = m.hero
		if m.down <= 0.0 and at.distance_squared_to(p) < d and pulls(s, at, m.magnet, p, gem):
			return false
	return true


# 站在 at、撿東西範圍 magnet 的玩家吸不吸得到 p: 比較近但吸不到的人不該擋住吸得到的人 (那一顆會卡在原地)
static func pulls(s: Sim, at: Vector2, magnet: float, p: Vector2, gem: bool) -> bool:
	if at.distance_to(p) < magnet:
		return true
	return gem and (s.vacuum > 0.0 or (at.distance_to(s.beast) < D.BEAST_REACH and p.distance_to(s.beast) < D.BEAST_PULL))


# 被戰車甩在後面這麼遠的經驗和養分清掉: 天亮的吸力 (1100 × DAWN_VACUUM 秒) 也吸不回來,
# 留著只會讓 collect 每一步、畫面每一幀都掃一遍越來越長的清單, 玩越久越卡
const LEFT_BEHIND := 3600.0


static func collect(s: Sim, delta: float) -> void:
	var got_xp := 0
	var keep: Array[Vector2] = []
	var at_beast := s.hero.distance_to(s.beast) < D.BEAST_REACH  # 英雄守在巨獸身邊時, 塔在巨獸周圍打下的經驗會自己飛過來
	var solo := s.mates.is_empty()
	var left := s.beast.x - LEFT_BEHIND
	for g in s.gems:
		var p := g
		if p.x < left:
			continue
		var pull := 0  # 這顆這一步往英雄飛多快 (0 = 吸不到)
		if s.vacuum > 0.0:
			pull = 1100
		elif at_beast and p.distance_to(s.beast) < D.BEAST_PULL:
			pull = 420
		elif s.hero.distance_to(p) < s.magnet:
			pull = 420
		if pull > 0 and (solo or mine(s, p, true)):  # 多人: 自己吸得到的才去問「是不是別人比較近」(別人比較近就讓他吸); 大部分的經驗誰都吸不到, 不用每顆都問, 結果一樣
			p = p.move_toward(s.hero, pull * delta)
		if s.hero.distance_to(p) < 16:
			got_xp += 1
		else:
			keep.append(p)
	s.gems = keep
	var keep_orbs: Array[Vector2] = []
	for o in s.orbs:
		var p := o
		if p.x < left:
			continue
		if s.hero.distance_to(p) < s.magnet and (solo or mine(s, p)):
			p = p.move_toward(s.hero, 420 * delta)
		if s.hero.distance_to(p) < 16:
			s.carried += 1
			s.sounds.append("orb")
			s.got.append(["orb", s.hero])
		else:
			keep_orbs.append(p)
	s.orbs = keep_orbs
	if got_xp > 0:
		s.sounds.append("gem")
		s.got.append(["gem", s.hero])
		Levelup.gain(s, got_xp)
