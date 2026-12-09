extends RefCounted
# D-018 提議中：野外救 NPC。三位各用一種救法:
# 獵戶 = 路邊救出來帶回巨獸 (之後每天路邊還有一般國民可以救); 藥師 = 打倒抓著他的擄人怪; 老兵 = 撐過第 3 晚自己來投靠
# 救到的記在 s.rescued, 一局結束 (贏或輸, 放棄不算) 才存進進度。已經救過的 (s.known) 不會再出現

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Enemies := preload("res://logic/enemies.gd")


static func open(s: Sim, name: String) -> bool:  # 這局還能救這位嗎
	return s.npc_on and not s.known.has(name) and not s.rescued.has(name)


static func run(s: Sim, delta: float) -> void:
	if not s.npc_on:
		return
	trapped(s, delta)
	captor(s)
	if open(s, "老兵") and s.day > D.VETERAN_NIGHT:
		save(s, "老兵", "老兵撐過黑潮找到你們，加入了！")


static func save(s: Sim, name: String, text: String) -> void:
	s.rescued.append(name)
	Enemies.announce(s, text)
	s.sounds.append("level")


# 路邊被困的人: 每個白天出現一位 (第一次是獵戶, 救過獵戶之後是一般國民)
# 站旁邊 3 秒救出來 (離開會慢慢退回), 之後跟著英雄, 走到巨獸身邊才算救回; 隔天還沒救出來就不見了
static func trapped(s: Sim, delta: float) -> void:
	if not s.npc_on:
		return
	if not s.trapped.is_empty() and not s.trapped.free and s.trapped.day != s.day:
		s.trapped = {}
	if s.trapped.is_empty():
		if not s.night and s.trapped_day < s.day:
			var side := 1.0 if s.rng.randf() < 0.5 else -1.0
			var who := "獵戶" if open(s, "獵戶") else "國民"
			s.trapped = {"pos": s.beast + Vector2(D.TRAPPED_AHEAD.x, D.TRAPPED_AHEAD.y * side), "t": 0.0, "free": false, "who": who, "day": s.day}
			s.trapped_day = s.day
		return
	var t := s.trapped
	var helper := closest(s, t.pos)  # 多人時誰都可以救、他會跟著最近的玩家走
	var near: bool = helper.distance_to(t.pos) < D.FREE_REACH
	if not t.free:
		t.t = minf(D.FREE_TIME, t.t + delta) if near else maxf(0.0, t.t - delta * 0.5)
		if t.t >= D.FREE_TIME:
			t.free = true
			Enemies.announce(s, "救出%s了！帶回巨獸身邊" % t.who)
		return
	if helper.is_finite() and t.pos.distance_to(helper) > 40.0:  # 大家都倒下時他留在原地等
		t.pos = t.pos.move_toward(helper, D.FOLLOW_SPEED * delta)
	if t.pos.distance_to(s.beast) < D.BEAST_REACH:
		s.trapped = {}
		if t.who == "國民":
			s.citizens += 1
			Enemies.announce(s, "一位國民平安回到巨獸背上！")
			s.sounds.append("level")
		else:
			save(s, t.who, "%s平安回到巨獸背上！" % t.who)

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
				Enemies.announce(s, "前方有擄人怪抓著一個人！")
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