extends RefCounted
# D-018／D-029 提議中：野外救 NPC，要玩家自己去找 (畫面和小地圖不標位置)
# 破屋 = 遊民 (第一次是獵戶); 牢籠 = 士兵 (第一次是老兵, 靠近時有怪看守); 擄人怪抓著藥師 (第 2 天)
# 神龕、破石像 (D-058 提議中) 和破屋、牢籠輪流出現: 站圈拿全隊的小加成; 碰到叫醒一群怪, 打完掉寶箱
# 救出來的人跟著最近的玩家走, 帶到戰車前面的馬車就坐上去 (s.riders)
# 獵戶、藥師、老兵記在 s.rescued, 一局結束 (贏或輸, 放棄不算) 才存進進度; 遊民、士兵記在 s.citizens (回王城變國民)。已經救過的 (s.known) 不會再出現

const D := preload("res://data.gd")
const Gather := preload("res://logic/gather.gd")
const Terrain := preload("res://logic/terrain.gd")
const Trig := preload("res://logic/trig.gd")
const Sim := preload("res://sim.gd")
const Enemies := preload("res://logic/enemies.gd")


static func open(s: Sim, name: String) -> bool:  # 這局還能救這位嗎
	return s.npc_on and not s.known.has(name) and not s.rescued.has(name)


static func run(s: Sim, delta: float) -> void:
	if not s.npc_on:
		return
	sites(s, delta)
	captor(s)


static func save(s: Sim, name: String, text: String) -> void:
	s.rescued.append(name)
	s.riders.append(name)
	Enemies.announce(s, text, "rescue")


# 破屋或牢籠裡住的是誰: 第一次是獵戶／老兵 (這局還沒救、也沒有別處關著他), 之後是遊民／士兵
static func resident(s: Sim, kind: String) -> String:
	var unique := "獵戶" if kind == "破屋" else "老兵"
	if open(s, unique) and not s.sites.any(func(x: Dictionary) -> bool: return x.who == unique):
		return unique
	return "遊民" if kind == "破屋" else "士兵"


# 前方離路比較遠的地方生出破屋、牢籠 (和神龕、破石像); 站旁邊 3 秒救出來 (離開會慢慢退回), 跟著玩家走到馬車就坐上去
static func sites(s: Sim, delta: float) -> void:
	if s.site_next == 0.0:
		s.site_next = s.beast.x + D.SITE_FIRST
	while s.beast.x + D.SITE_AHEAD > s.site_next:
		var kind: String = D.SITE_KINDS[s.site_count % D.SITE_KINDS.size()]
		var odd := kind == "神龕" or kind == "破石像"
		var side := 1.0 if s.rng.randf() < 0.5 else -1.0
		var at := Vector2(s.site_next, s.lane(s.site_next) + side * s.rng.randf_range(D.ODD_SIDE if odd else D.SITE_SIDE.x, D.SITE_SIDE.y))
		while Terrain.wet(s, at, D.SHRINE_REACH + 20.0 if odd else 60.0):  # 不蓋在河裡、湖裡 (樹、石頭、路邊的裝飾都會避開水): 往前挪到岸上
			at.x += 100.0
		s.sites.append({"pos": at, "kind": kind, "who": "" if odd else resident(s, kind), "t": 0.0, "state": "closed", "guarded": false})
		if kind == "神龕":
			s.sites.back().boon = D.SHRINE_BOONS.keys()[s.rng.randi() % D.SHRINE_BOONS.size()]
		s.site_count += 1
		s.site_next += s.here().get("sites", D.SITE_GAP)
	for site in s.sites.duplicate():
		var helper := closest(s, site.pos)  # 多人時誰都可以救, 救出來跟著最近的玩家走
		if site.kind == "神龕" or site.kind == "破石像":
			if site.pos.x < s.beast.x - 1500.0:
				leave(s, site)
			elif site.kind == "神龕":
				shrine(s, site, helper, delta)
			else:
				statue(s, site, helper)
			continue
		if site.state == "closed":
			if site.kind == "牢籠" and not site.guarded and helper.distance_to(site.pos) < D.GUARD_WAKE:
				site.guarded = true
				for i in D.GUARD_BASE + s.day:
					Enemies.add(s, "爬行者" if i % 3 else "重甲", site.pos + Trig.from_angle(TAU * i / (D.GUARD_BASE + s.day)) * 140.0)
			var near: bool = helper.distance_to(site.pos) < D.FREE_REACH
			site.t = minf(D.FREE_TIME, site.t + delta) if near else maxf(0.0, site.t - delta * 0.5)
			if site.t >= D.FREE_TIME:
				site.state = "follow"
				site.pos += Vector2(0, 30)  # 走出屋子或牢籠
				if site.kind == "破屋":
					Gather.load_cargo(s, D.HOUSE_WOOD, 0)
					if s.here().get("chests", false):  # 救完人才搬出來: 先放在旁邊的話, 寶箱的箭頭會直接指出破屋在哪 (D-029: 要自己找)
						s.chests.append(site.pos + Vector2(40, 0))
				Enemies.announce(s, "救出%s了！帶到戰車前面的馬車" % site.who, "pickup")
			elif site.pos.x < s.beast.x - 1500.0:
				s.sites.erase(site)  # 被甩在後面太遠: 這次錯過了
			continue
		if helper.is_finite() and site.pos.distance_to(helper) > 40.0:  # 大家都倒下時他留在原地等
			site.pos = site.pos.move_toward(helper, D.FOLLOW_SPEED * delta)
		if site.pos.distance_to(Enemies.body_point(s, site.pos, 0.0)) < D.BOARD_REACH or Enemies.on_body(s, site.pos):
			s.sites.erase(site)
			board(s, site.who)


# 神龕: 站在圈裡 SHRINE_TIME 秒 (走開歸零), 全隊拿到這一局有效的小加成, 只給一次
static func shrine(s: Sim, site: Dictionary, helper: Vector2, delta: float) -> void:
	if site.state != "closed":
		return
	site.t = site.t + delta if helper.distance_to(site.pos) < D.SHRINE_REACH else 0.0
	if site.t < D.SHRINE_TIME:
		return
	site.state = "done"
	var boon: Dictionary = D.SHRINE_BOONS[site.boon]
	if site.boon == "戰車":  # 戰車大家共用: 只加一次
		s.beast_max += boon.step
		s.beast_hp = minf(s.beast_max, s.beast_hp + boon.step + boon.repair)
	else:
		for p in s.party():  # 倒下的人也拿得到
			s.swap(p)
			match site.boon:
				"傷害": s.power += boon.step
				"速度": s.hero_speed *= 1.0 + boon.step
				"回血": s.regen += boon.step
				"磁力": s.magnet += boon.step
			s.swap(p)
	Enemies.announce(s, boon.note, "rescue")


# 破石像: 碰到就叫醒一隻精英和幾隻怪; 都不在了 (精英一定是被打倒的, 天亮只會帶走小怪) 就在最後一隻的位置掉一個寶箱
static func statue(s: Sim, site: Dictionary, helper: Vector2) -> void:
	if site.state == "closed" and helper.distance_to(site.pos) < D.STATUE_REACH:
		site.state = "awake"
		var before := s.enemies.size()
		var count: int = D.STATUE_BASE + s.day
		Enemies.add_elite(s, "重甲", site.pos + Vector2(D.STATUE_RING, 0))
		for i in range(1, count + 1):
			Enemies.add(s, "爬行者" if i % 3 else "衝鋒者", site.pos + Trig.from_angle(TAU * i / (count + 1)) * D.STATUE_RING, true)
		site.foes = s.enemies.slice(before)
		for e: Sim.Enemy in site.foes:
			e.awake = true
			e.bound = true
		s.quake = maxf(s.quake, 6.0)
		Enemies.announce(s, "石像醒了！全部打倒掉寶箱")
	elif site.state == "awake":
		var left: Array = site.foes.filter(func(e: Sim.Enemy) -> bool: return s.enemies.has(e))
		if left.is_empty():
			site.state = "done"
			s.chests.append(site.foes.back().pos)
		site.foes = left


# 神龕、破石像、還沒救的人留在後面: 沒打完的怪跟著消失。正在玩家畫面裡的不會憑空不見, 變回普通的怪 (精英照常掉自己的寶箱)
static func leave(s: Sim, site: Dictionary) -> void:
	for e: Sim.Enemy in site.get("foes", []):
		e.bound = false
		if not Enemies.seen_by_someone(s, e.pos):
			s.enemies.erase(e)
	s.sites.erase(site)


static func board(s: Sim, who: String) -> void:
	match who:
		"遊民":
			s.riders.append(who)
			s.citizens += 1
			Enemies.announce(s, "遊民坐上馬車了！回王城後會變成國民", "rescue")
		"士兵":
			s.riders.append(who)
			s.citizens += 1
			Enemies.announce(s, "士兵坐上馬車！這局塔的傷害 +%d%%" % roundi(D.SOLDIER_TOWER * 100.0), "rescue")
		_:
			save(s, who, "%s坐上馬車了！" % who)

# 離 at 最近、沒倒下的玩家 (1P 和隊友); 都倒下回傳 (INF, INF)
static func closest(s: Sim, at: Vector2) -> Vector2:
	var best := Vector2(INF, INF)
	var spots: Array = [] if s.down > 0.0 else [s.hero]
	for m in s.mates:
		if m.down <= 0.0:
			spots.append(m.hero)
	for p: Vector2 in spots:
		if p.distance_to(at) < best.distance_to(at):
			best = p
	return best


# 藥師: 第 2 天白天在前方生一隻擄人怪; 牠死掉就救到, 天亮前沒打倒 (被黑潮帶走) 就這局救不到
static func captor(s: Sim) -> void:
	if not open(s, "藥師"):
		return
	if s.captor == null:
		if not s.night and s.day == D.CAPTOR_DAY and not s.captor_done:
			Enemies.add(s, D.CAPTOR, s.beast + D.CAPTOR_AHEAD * Vector2(1.0, 1.0 if s.rng.randf() < 0.5 else -1.0), true)
			if not s.enemies.is_empty() and s.enemies.back().kind == D.CAPTOR:
				s.captor = s.enemies.back()
				s.captor_done = true
		return
	if not s.enemies.has(s.captor):
		if s.captor.hp <= 0.0:
			save(s, "藥師", "打倒擄人怪，救回藥師了！")
		s.captor = null


# 收容所買的強化, 開局時套用
static func apply_perks(s: Sim, perks: Array) -> void:
	if perks.has("陷阱"):
		var t := Sim.Tower.new()
		t.kind = "箭塔"
		t.slot = 0
		s.towers.append(t)
	if perks.has("藥草"):
		s.regen += D.PERK_REGEN
	if perks.has("操練"):
		s.weapon_slots += 1