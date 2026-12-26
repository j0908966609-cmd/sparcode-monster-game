extends SceneTree
# 不變量測試: godot --headless --path . -s tests/test_invariants.gd
# 檢查「不管怎麼玩都應該成立」的事: 同一個種子結果相同、擊殺數等於真的死掉的怪數、資源不為負。
# 一般的功能測試在 tests/run_tests.gd。
#
# 第 3 段 (重複擊殺) 在 PR #45 修正前會失敗: 落雷同一次攻擊打到同一隻怪兩次, 已經死的怪再算一次擊殺,
# 分裂者還會多生爬行者。#45 在 hurt() 開頭擋掉已經死的怪, 這裡防止它再壞掉。

const Sim := preload("res://sim.gd")
const D := preload("res://data.gd")
const Meta := preload("res://logic/meta.gd")
const Enemies := preload("res://logic/enemies.gd")
const Weapons := preload("res://logic/weapons.gd")
const Bot := preload("res://tests/bot.gd")
const Levelup := preload("res://logic/levelup.gd")

const DT := 0.05
const RUN_LIMIT := 1100.0  # 一局連休整約 1008 秒 (5 × (白天 105 + 備戰 15 + 夜晚 75) + 4 次天亮整頓 8), 多留一點才看得到 won
const HP_FLOOR := 1000.0  # 血量可以被打到負的 (一次被好幾隻自爆蟲炸到), 但不該負到這麼多
const CAP_SLACK := 20  # 精英、頭目、擄人怪不受同屏上限限制, 留一點空間
const FAR := 4000.0  # 怪離巨獸超過這麼遠就是跑丟了 (白天的怪生在前方 900, 夜晚的生在 800 以內)

var failed := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", what)


func fresh(seed_value := 1234) -> Sim:
	var s := Sim.new()
	s.reset(seed_value)
	s.crystals = []
	return s


func add(s: Sim, kind: String, pos: Vector2, hp := -1.0) -> Sim.Enemy:
	s.add_enemy(kind, pos)
	var e: Sim.Enemy = s.enemies.back()
	if hp > 0.0:
		e.hp = hp
		e.max_hp = hp
	return e


# 一局結束 (或中途) 的狀態, 拿來比對兩次是不是完全一樣
func snapshot(s: Sim, steps: int) -> Dictionary:
	var hp_sum := 0.0
	var pos_sum := Vector2.ZERO
	for e in s.enemies:
		hp_sum += e.hp
		pos_sum += e.pos
	var towers: Array = []
	for t in s.towers:
		towers.append([t.kind, t.slot, t.lv])
	return {
		"state": s.state, "steps": steps, "day": s.day, "night": s.night, "clock": s.clock,
		"kills": s.kills, "level": s.level, "xp": s.xp, "stored": s.stored, "carried": s.carried,
		"beast_hp": s.beast_hp, "hero_hp": s.hero_hp, "beast": s.beast, "hero": s.hero,
		"enemies": s.enemies.size(), "enemy_hp": hp_sum, "enemy_pos": pos_sum,
		"gems": s.gems.size(), "orbs": s.orbs.size(), "crystals": s.crystals.size(),
		"towers": towers, "weapons": s.weapons.duplicate(), "boss_killed": s.boss_killed,
		"bones": Meta.reward(s),
	}


func diff(a: Dictionary, b: Dictionary) -> String:
	var out: Array = []
	for k in a:
		if a[k] != b.get(k):
			out.append("%s: %s / %s" % [k, a[k], b.get(k)])
	return ", ".join(out)


# 每一步之後都應該成立的事。before: 這一步之前的敵人清單; 回傳空字串代表全部成立
func broken(s: Sim, before: Array, kills_before: int, level_before: int, day_before: int) -> String:
	var gained := s.kills - kills_before
	var dead := 0  # 這一步之前就在場、這一步被打死的怪
	for e: Sim.Enemy in before:
		if e.hp <= 0.0:
			dead += 1
	if gained < 0:
		return "擊殺數變少"
	if gained != s.pops.size():
		return "擊殺數 +%d 但死亡事件 %d 個" % [gained, s.pops.size()]
	if gained < dead:
		return "打死 %d 隻但擊殺數只 +%d" % [dead, gained]
	for e in s.enemies:
		if e.hp <= 0.0:
			return "血量歸零的%s還留在場上" % e.kind
		if e.hp > e.max_hp:
			return "%s血量超過上限" % e.kind
		if not e.pos.is_finite():
			return "%s的位置不是有效數字" % e.kind
	if s.xp < 0 or (s.picks.is_empty() and s.xp >= s.need()):
		return "經驗 %d 不在 0 到升級門檻 %d 之間" % [s.xp, s.need()]
	if s.stored < 0 or s.carried < 0 or s.rerolls < 0:
		return "養分或重抽次數變成負的 (%d, %d, %d)" % [s.stored, s.carried, s.rerolls]
	if s.beast_hp > s.beast_max or s.hero_hp > s.hero_max:
		return "巨獸或英雄血量超過上限"
	if s.level < level_before or s.day < day_before or s.day < 1 or s.day > D.NIGHTS_TO_WIN:
		return "等級或天數倒退或超出範圍 (等級 %d, 第 %d 天)" % [s.level, s.day]
	if not s.hero.is_finite() or not s.beast.is_finite():
		return "英雄或巨獸的位置不是有效數字"
	if not is_finite(s.hero_hp) or not is_finite(s.beast_hp) or not is_finite(s.clock) or s.hero_hp < -HP_FLOOR or s.beast_hp < -HP_FLOOR:
		return "英雄或巨獸的血量、時間不是有效數字, 或負到離譜 (英雄 %s, 巨獸 %s)" % [s.hero_hp, s.beast_hp]
	if s.enemies.size() > D.ENEMY_CAP + CAP_SLACK:
		return "同屏 %d 隻怪, 超過上限 %d" % [s.enemies.size(), D.ENEMY_CAP]
	for e in s.enemies:
		if e.pos.distance_to(s.beast) > FAR and e.loot <= 0:  # 偷到養分的竊食蟲會一直往外逃, 天亮才消失: 不算跑丟
			return "%s離巨獸 %d 遠, 永遠走不回來" % [e.kind, int(e.pos.distance_to(s.beast))]
	for i in s.mates.size():  # 多人 (D-019 提議中): 每位隊友自己的數值
		var m: Dictionary = s.mates[i]
		if not m.hero.is_finite() or not is_finite(m.hero_hp) or m.hero_hp > m.hero_max or m.hero_hp < -HP_FLOOR:
			return "%dP 的位置或血量壞了 (%s)" % [i + 2, m.hero_hp]
		if m.weapons.size() - m.fused.size() > s.weapon_slots or m.passives.size() > D.PASSIVE_SLOTS or m.carried < 0:
			return "%dP 的武器或被動超過格數, 或身上養分是負的" % (i + 2)
		for w in m.weapons:
			if m.weapons[w] < 1 or m.weapons[w] > D.WEAPON_MAX_LV:
				return "%dP 的%s等級 %d 超出範圍" % [i + 2, w, m.weapons[w]]
		for p in m.passives:
			if m.passives[p] < 1 or m.passives[p] > D.PASSIVE_MAX_LV:
				return "%dP 的%s等級 %d 超出範圍" % [i + 2, p, m.passives[p]]
	for p in s.passives:
		if s.passives[p] < 1 or s.passives[p] > D.PASSIVE_MAX_LV:
			return "%s等級 %d 超出範圍" % [p, s.passives[p]]
	if s.passives.size() > D.PASSIVE_SLOTS:
		return "被動 %d 種, 超過 %d 格" % [s.passives.size(), D.PASSIVE_SLOTS]
	for n in s.owed:
		if n < 0:
			return "有人欠的升級次數是負的 %s" % [s.owed]
	if s.weapons.size() - s.fused.size() > s.weapon_slots:  # 合體的兩把合佔一格; 買了「操練」會多一格, 不能寫死 D.WEAPON_SLOTS
		return "武器 %d 把, 超過 %d 格" % [s.weapons.size(), s.weapon_slots]
	for w in s.weapons:
		if s.weapons[w] < 1 or s.weapons[w] > D.WEAPON_MAX_LV:
			return "%s等級 %d 超出範圍" % [w, s.weapons[w]]
	var slots := {}
	for t in s.towers:
		if t.lv < 1 or t.lv > D.TOWER_MAX_LV or slots.has(t.slot):
			return "塔的等級超出範圍或同一格有兩座塔"
		slots[t.slot] = true
	if Meta.reward(s) < 0:
		return "獸骨結算是負的"
	if s.actor != 0 or not s.herd.is_empty() or s.elsewhere != 0 or s.source != "":
		return "一步結束後還有人被換進來沒換回去 (actor %d, herd %d, elsewhere %d, source %s)" % [s.actor, s.herd.size(), s.elsewhere, s.source]
	if s.towers.size() > s.slots or s.slots > D.WAGON_SLOTS[s.wagon_lv].size():
		return "塔 %d 座、塔位 %d 格, 超過這一級戰車的 %d 格" % [s.towers.size(), s.slots, D.WAGON_SLOTS[s.wagon_lv].size()]
	for t in s.towers:
		if t.slot < 0 or t.slot >= s.slots:
			return "塔蓋在不存在的第 %d 格" % t.slot
	if s.wood < 0 or s.stone < 0 or s.wood > s.cargo_cap or s.stone > s.cargo_cap or s.rails > D.RAIL_MAX:
		return "木頭、石頭或護欄超出範圍 (%d, %d, %d)" % [s.wood, s.stone, s.rails]
	for p in s.party():  # 每位玩家的三選一: 每一個都要是現在真的能拿的 (滿級的、鎖住的、欄位滿了的新武器不該出現)
		var offer: Array[String] = s.offer(p)
		if offer.is_empty():
			continue
		s.swap(p)
		var pool := Levelup.pool(s)
		s.swap(p)
		for o in offer:
			if not pool.has(o) and not (D.SNACKS.has(o) and pool.size() < 3):
				return "%dP 的升級選項 %s 現在不能拿 (%s)" % [p + 1, o, offer]
	if s.party() > 1:
		for p in s.party():
			if s.state == "play" and (s.owed[p] > 0) != (not s.offer(p).is_empty()):
				return "%dP 欠 %d 次升級, 選項卻是 %s" % [p + 1, s.owed[p], s.offer(p)]
	return ""


# 跑一局機器人 (或跑到 limit 秒)。s 可以傳用過的 Sim, 用來檢查 reset 有沒有清乾淨
func bot_run(label: String, seed_value: int, boss := false, threat := 0, difficulty := "普通", limit := RUN_LIMIT, with_checks := true, s: Sim = null) -> Dictionary:
	if s == null:
		s = Sim.new()
	s.reset(seed_value, {}, boss, threat, [], "獵人", difficulty)
	var bot := Bot.new()
	var steps := 0
	var trail: Array = []  # 每 30 秒記一次擊殺數, 兩次要走一樣的路
	var problem := ""
	while s.state == "play" and steps * DT < limit:
		var before: Array = s.enemies.duplicate() if with_checks else []
		var kills_before := s.kills
		var level_before := s.level
		var day_before := s.day
		var night_before := s.night
		var clock_before := s.clock
		var rest_before := s.rest
		s.step(DT, bot.move(s))
		if with_checks and problem == "":
			problem = broken(s, before, kills_before, level_before, day_before)
			if problem == "" and s.state == "play" and s.day == day_before and s.night == night_before and s.clock >= clock_before and not (s.rest < rest_before) and not (s.night and s.boss() != null):
				problem = "時間沒有前進 (%.2f → %.2f)" % [clock_before, s.clock]  # 頭目還活著的最後一晚會一直延長, 不算; 休整時時鐘停著、改算休整倒數 (D-038)
			if problem != "":
				problem += " (第 %d 秒)" % int(steps * DT)
		if not s.loot.is_empty():  # 寶箱開著的時候遊戲暫停, 要收下才會繼續
			s.take_loot()
		if not s.picks.is_empty():
			s.pick(bot.choose(s))
		s.clear_events()
		steps += 1
		if steps % 600 == 0:
			trail.append(s.kills)
	if with_checks:
		check(problem == "", "%s: 每一步的不變量 %s" % [label, problem])
		if limit >= RUN_LIMIT:
			check(s.state != "play", "%s: 一局要在 %d 秒內分出勝負" % [label, int(RUN_LIMIT)])
		if s.state == "lost":
			check(s.beast_hp <= 0.0, "%s: 輸的時候巨獸血量歸零" % label)
		if s.state == "won":
			check(s.beast_hp > 0.0 and s.day == D.NIGHTS_TO_WIN, "%s: 贏的時候巨獸還活著、撐到最後一天" % label)
	var snap := snapshot(s, steps)
	snap["trail"] = trail
	return snap


# ---- 1. 同一個種子, 結果完全相同 ----
func test_same_seed() -> void:
	var a := bot_run("種子 7", 7)
	var b := bot_run("種子 7 再一次", 7, false, 0, "普通", RUN_LIMIT, false)
	check(a == b, "同一個種子跑兩局結果相同 (%s)" % diff(a, b))
	print("seed 7: %s at %ds, day %d, kills %d, level %d, beast %d" % [a.state, int(a.steps * DT), a.day, a.kills, a.level, int(a.beast_hp)])
	check(a.kills > 0 and a.steps > 1000, "機器人局有實際打到怪 (擊殺 %d, %d 步)" % [a.kills, a.steps])

	var c := bot_run("種子 8", 8, false, 0, "普通", 300.0)
	check(diff(a, c) != "" and a.trail != c.trail, "不同種子的結果不同 (不然上面的比對沒有意義)")

	# 用過的 Sim 重新 reset, 要和全新的一樣 (reset 沒清乾淨的狀態會在這裡露出來)
	var used := Sim.new()
	bot_run("頭目局", 9, true, 2, "困難", 200.0, true, used)
	var d := bot_run("重複使用", 8, false, 0, "普通", 300.0, false, used)
	check(c == d, "reset 之後和全新的一局相同 (%s)" % diff(c, d))

	# 頭目局、威脅等級、困難難度也要能重現
	var e := bot_run("頭目局 威脅 2 困難", 11, true, 2, "困難", 400.0)
	var f := bot_run("頭目局 再一次", 11, true, 2, "困難", 400.0, false)
	check(e == f, "頭目局同一個種子結果相同 (%s)" % diff(e, f))


# ---- 2. 擊殺數 = 真的死掉的怪數 ----
# 不經過 step(), 直接叫武器和塔攻擊站著不動的怪, 這樣場上有幾隻怪完全由測試決定
func test_kill_count() -> void:
	var s := fresh()
	s.weapons = {"飛刀": 3, "旋斧": 3, "火環": 3, "長矛": D.WEAPON_MAX_LV, "連鎖閃電": 3, "毒池": 3, "寒霜": 3, "落雷": 3}
	var tower_kinds: Array = D.TOWERS.keys()
	for i in mini(tower_kinds.size(), D.BASE_SLOTS):
		var t := Sim.Tower.new()
		t.kind = tower_kinds[i]
		t.slot = i
		t.lv = 1 + i % D.TOWER_MAX_LV
		s.towers.append(t)
	var placed: Array = []
	var kinds := ["爬行者", "分裂者", "重甲", "衝鋒者", "吐酸者", "爬行者", "分裂者", "治療者"]
	var splitters := 0
	var xp_total := 0
	for i in 48:
		var kind: String = kinds[i % kinds.size()]
		placed.append(add(s, kind, s.hero + Vector2.from_angle(i * 0.7) * (15.0 + i * 1.5)))
		xp_total += D.ENEMIES[kind].xp
		if kind == "分裂者":
			splitters += 1
	xp_total += splitters * 2 * D.ENEMIES["爬行者"].xp
	var pops := 0
	var steps := 0
	while not s.enemies.is_empty() and steps < 1200:
		s.attack(DT)
		s.run_towers(DT)
		Weapons.tick_zones(s, DT)
		pops += s.pops.size()
		s.clear_events()
		steps += 1
	var dead := 0
	for e: Sim.Enemy in placed:
		if e.hp <= 0.0 and not s.enemies.has(e):
			dead += 1
	check(s.enemies.is_empty() and dead == placed.size(), "競技場: 48 隻怪全部被打死 (死 %d, 剩 %d)" % [dead, s.enemies.size()])
	var expected := placed.size() + splitters * 2
	check(s.kills == expected, "競技場: 擊殺數 = 放的怪 + 分裂出來的爬行者 (%d / %d)" % [s.kills, expected])
	check(pops == s.kills, "競技場: 死亡事件數 = 擊殺數 (%d / %d)" % [pops, s.kills])
	check(s.gems.size() == xp_total, "競技場: 掉的經驗寶石 = 每隻怪該掉的總和 (%d / %d)" % [s.gems.size(), xp_total])

	# 不是被打死的怪不算擊殺: 自爆蟲自己炸掉、天亮時退走的怪
	s = fresh()
	s.night = true
	var bug := add(s, "自爆蟲", s.hero + Vector2(10, 0))
	Enemies.move(s, DT)
	check(not s.enemies.has(bug) and s.kills == 0 and s.gems.is_empty(), "自爆蟲自己炸掉不算擊殺、不掉經驗")
	s = fresh()
	s.night = true
	add(s, "爬行者", s.hero + Vector2(900, 0))
	add(s, "重甲", s.hero + Vector2(0, -900))
	s.dawn()
	check(s.enemies.is_empty() and s.kills == 0, "天亮退走的怪不算擊殺")

	# 獸骨不會被扣成負的
	var progress := {"bones": 137, "lv": {}}
	var bought := 0
	for round in 50:
		for id in D.META:
			if Meta.buy(progress, id):
				bought += 1
			check(progress.bones >= 0, "買強化後獸骨不為負")
	check(bought > 0 and progress.bones >= 0, "獸骨買到不夠為止, 剩 %d" % progress.bones)


# ---- 3. 重複擊殺 (#45 修正前會失敗) ----
func test_double_kill() -> void:
	# 已經死的怪再被打一次, 不該再算一次擊殺
	var s := fresh()
	var e := add(s, "爬行者", s.hero + Vector2(50, 0), 1.0)
	s.hurt(e, 5.0)
	s.hurt(e, 5.0)
	check(s.kills == 1, "同一隻怪被打兩下只算 1 次擊殺 (算了 %d 次)" % s.kills)
	s = fresh()
	e = add(s, "分裂者", s.hero + Vector2(50, 0), 1.0)
	s.hurt(e, 5.0)
	s.hurt(e, 5.0)
	check(s.enemies.size() == 2, "分裂者被打兩下只裂出 2 隻爬行者 (裂出 %d 隻)" % s.enemies.size())

	# Lv3 落雷打 3 隻 1 血的怪: 擊殺數 = 少掉的怪數。換 20 個種子, 有一個多算就算重現
	var over := 0
	var worst := ""
	for seed_value in range(1, 21):
		s = fresh(seed_value)
		s.weapons = {"落雷": 3}
		for i in 3:
			add(s, "爬行者", s.hero + Vector2(-150 + 150 * i, -120), 1.0)
		s.attack(0.1)
		var dead := 3 - s.enemies.size()
		if s.kills != dead:
			over += 1
			if worst == "":
				worst = "種子 %d: 死 %d 隻卻算 %d 次擊殺" % [seed_value, dead, s.kills]
	check(over == 0, "Lv3 落雷打 3 隻 1 血的怪, 擊殺數 = 死掉的怪數 (20 個種子有 %d 個多算; %s)" % [over, worst])

	# Lv3 落雷打 2 隻 1 血的分裂者: 場上的爬行者 = 死掉的分裂者 × 2
	over = 0
	worst = ""
	for seed_value in range(1, 21):
		s = fresh(seed_value)
		s.weapons = {"落雷": 3}
		for i in 2:
			add(s, "分裂者", s.hero + Vector2(-100 + 200 * i, -120), 1.0)
		s.attack(0.1)
		var crawlers := 0
		var splitters := 0
		for o in s.enemies:
			if o.kind == "爬行者":
				crawlers += 1
			else:
				splitters += 1
		var dead := 2 - splitters
		if crawlers != dead * 2 or s.kills != dead:
			over += 1
			if worst == "":
				worst = "種子 %d: 死 %d 隻分裂者, 擊殺 %d, 爬行者 %d 隻" % [seed_value, dead, s.kills, crawlers]
	check(over == 0, "Lv3 落雷打 2 隻分裂者, 每隻只裂一次 (20 個種子有 %d 個多裂; %s)" % [over, worst])

	# 滿級落雷 (雷暴) 打一群 1 血的怪
	over = 0
	worst = ""
	for seed_value in range(1, 21):
		s = fresh(seed_value)
		s.weapons = {"落雷": D.WEAPON_MAX_LV}
		for i in 10:
			add(s, "爬行者", s.hero + Vector2(-180 + 40 * i, -100), 1.0)
		s.attack(0.1)
		var dead := 10 - s.enemies.size()
		if s.kills != dead:
			over += 1
			if worst == "":
				worst = "種子 %d: 死 %d 隻卻算 %d 次擊殺" % [seed_value, dead, s.kills]
	check(over == 0, "雷暴打 10 隻 1 血的怪, 擊殺數 = 死掉的怪數 (20 個種子有 %d 個多算; %s)" % [over, worst])


# ---- 4. 同螢幕多人 (D-019 提議中): 每一步的不變量, 而且沒有人卡在升級選項 ----
# 每位玩家各用一個機器人; 中途輪流讓人倒下。固定種子, 所以每次結果一樣
func test_party() -> void:
	for players in [2, 3, 4]:
		var s := Sim.new()
		s.reset(40 + players)
		s.add_mates(players - 1)
		var bots: Array = []
		for p in players:
			bots.append(Bot.new())
		var problem := ""
		var steps := 0
		var waiting := 0  # 有人的升級選項連續幾步沒被選掉
		var downs := 0
		var mate_kinds := {}
		while s.state == "play" and steps * DT < 420.0:
			var before: Array = s.enemies.duplicate()
			var kills_before := s.kills
			var level_before := s.level
			var day_before := s.day
			for p in range(1, players):
				s.swap(p)
				var dir: Vector2 = bots[p].move(s)
				s.swap(p)
				s.mate_moves[p - 1] = dir
			s.step(DT, bots[0].move(s))
			if problem == "":
				problem = broken(s, before, kills_before, level_before, day_before)
				if problem == "" and s.paused() and s.loot.is_empty() and s.state == "play":
					problem = "多人升級不該暫停"
				if problem != "":
					problem += " (第 %d 秒)" % int(steps * DT)
			if not s.loot.is_empty():
				s.take_loot()
			var pending := false
			for p in players:
				if not s.offer(p).is_empty():
					s.swap(p)
					var i: int = bots[p].choose(s)
					s.swap(p)
					s.pick(i, p)
					pending = pending or not s.offer(p).is_empty()
			waiting = waiting + 1 if pending else 0
			if steps % 1200 == 600:  # 每 60 秒輪流讓一個人倒下 (包含 1P)
				var who: int = (steps / 1200) % players
				if who == 0:
					s.hero_hp = 0.0
				else:
					s.mates[who - 1].hero_hp = 0.0
				downs += 1
			for m in s.mates:
				mate_kinds[m.hero_kind] = true
			s.clear_events()
			steps += 1
		check(problem == "", "%d 人: 每一步的不變量 %s" % [players, problem])
		check(waiting < 3000, "%d 人: 升級選項不會一直選不完" % players)
		check(s.level > 5 and s.kills > 100 and downs >= 3, "%d 人: 有實際打到怪、升級、有人倒下 (等級 %d, 擊殺 %d)" % [players, s.level, s.kills])
		var behind := 0  # 每升一級每人選一次: 選過的次數 + 還欠的 = 升了幾級
		for p in players:
			behind += s.owed[p]
		check(behind <= players * 2, "%d 人: 欠的升級次數不會越積越多 (%s)" % [players, s.owed])
		check(mate_kinds.size() == mini(players - 1, D.HEROES.size() - 1) or players - 1 > D.HEROES.size() - 1, "%d 人: 隊友用和 1P 不同的英雄 %s" % [players, mate_kinds.keys()])
		print("party %d: %s at %ds, day %d, kills %d, level %d, beast %d" % [players, s.state, int(steps * DT), s.day, s.kills, s.level, int(s.beast_hp)])


# ---- 5. 不變量檢查本身: 合法的狀態不能誤報, 壞掉的狀態要抓得到 ----
# 長時間亂玩 (699 局) 時發現的兩個誤報: 買了「操練」多一格武器、偷到養分的竊食蟲往外逃
func test_checks_themselves() -> void:
	var Npc = load("res://logic/npc.gd")
	var s := fresh()
	check(broken(s, [], s.kills, s.level, s.day) == "", "剛開局的狀態沒有違反任何不變量 (%s)" % broken(s, [], s.kills, s.level, s.day))
	Npc.apply_perks(s, ["操練"])
	var names: Array = D.WEAPONS.keys()
	s.weapons = {}
	for i in s.weapon_slots:
		s.weapons[names[i]] = 1
	check(s.weapon_slots == D.WEAPON_SLOTS + 1 and broken(s, [], s.kills, s.level, s.day) == "", "買了「操練」拿滿 %d 把武器是合法的, 不能誤報 (%s)" % [s.weapon_slots, broken(s, [], s.kills, s.level, s.day)])
	s.weapons[names[s.weapon_slots]] = 1
	check(broken(s, [], s.kills, s.level, s.day) != "", "武器比格數多一把要抓得到")
	s = fresh()
	var thief := add(s, "竊食蟲", s.beast + Vector2(FAR + 500.0, 0))
	thief.loot = 5
	check(broken(s, [], s.kills, s.level, s.day) == "", "偷到養分的竊食蟲逃到很遠不算跑丟 (%s)" % broken(s, [], s.kills, s.level, s.day))
	thief.loot = 0
	check(broken(s, [], s.kills, s.level, s.day) != "", "沒偷到東西的怪離巨獸太遠要抓得到")
	s = fresh()
	s.actor = 1
	check(broken(s, [], s.kills, s.level, s.day) != "", "有人被換進來沒換回去要抓得到")
	s = fresh()
	s.slots = D.WAGON_SLOTS[s.wagon_lv].size() + 1
	check(broken(s, [], s.kills, s.level, s.day) != "", "塔位超過這一級戰車的格數要抓得到")
	s = fresh()
	s.wood = -1
	check(broken(s, [], s.kills, s.level, s.day) != "", "木頭變成負的要抓得到")
	s = fresh()
	s.picks.assign(["不存在的東西", "也不存在", "還是不存在"])
	check(broken(s, [], s.kills, s.level, s.day) != "", "升級選項裡有現在不能拿的東西要抓得到")


func _initialize() -> void:
	var t0 := Time.get_ticks_msec()
	test_same_seed()
	test_kill_count()
	test_double_kill()
	test_party()
	test_checks_themselves()

	print("time: %.1fs" % ((Time.get_ticks_msec() - t0) / 1000.0))
	print("failed: ", failed)
	quit(1 if failed else 0)
