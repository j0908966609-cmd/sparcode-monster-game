extends SceneTree
# 不變量測試: godot --headless --path . -s tests/test_invariants.gd
# 檢查「不管怎麼玩都應該成立」的事: 同一個種子結果相同、擊殺數等於真的死掉的怪數、資源不為負。
# 一般的功能測試在 tests/run_tests.gd。
#
# 已知問題 (重複擊殺): 落雷可能在同一次攻擊打到同一隻怪兩次, 已經死的怪再算一次擊殺 (分裂者還會多生爬行者)。
# 修正在 PR #45 (hurt() 開頭擋掉已經死的怪)。#45 合併前這幾項只印 KNOWN, 不算失敗;
# #45 合併後把下面的 DOUBLE_KILL_FIXED 改成 true, 這幾項就會變成正式的檢查。
# 想先看這幾項現在會不會過: 指令最後加 `-- --expect-fixed` (等於暫時把開關打開)。

const Sim := preload("res://sim.gd")
const D := preload("res://data.gd")
const Meta := preload("res://logic/meta.gd")
const Enemies := preload("res://logic/enemies.gd")
const Weapons := preload("res://logic/weapons.gd")
const Bot := preload("res://tests/bot.gd")

const DOUBLE_KILL_FIXED := false  # 已知問題, #45 合併後改成 true
const DT := 0.05
const RUN_LIMIT := 1000.0  # 一局 900 秒, 多留一點才看得到 won

var failed := 0
var known := 0  # 已知問題還重現的項目數
var known_total := 0
var expect_fixed := DOUBLE_KILL_FIXED


func check(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", what)


# 已知問題的檢查: 開關沒開時只記錄、不算失敗
func check_known(ok: bool, what: String) -> void:
	known_total += 1
	if expect_fixed:
		check(ok, what)
	elif not ok:
		known += 1
		print("KNOWN(#45 合併後啟用) ", what)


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
	if s.weapons.size() > D.WEAPON_SLOTS:
		return "武器 %d 把, 超過 %d 格" % [s.weapons.size(), D.WEAPON_SLOTS]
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
		s.step(DT, bot.move(s))
		if with_checks and problem == "":
			problem = broken(s, before, kills_before, level_before, day_before)
			if problem != "":
				problem += " (第 %d 秒)" % int(steps * DT)
		var loot = s.get("loot")  # 寶箱 (PR #45 才有): 開著的時候遊戲暫停, 要收下才會繼續
		if loot != null and not loot.is_empty():
			s.call("take_loot")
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
	s.weapons = {"飛刀": 3, "旋斧": 3, "火環": 3, "長矛": D.WEAPON_MAX_LV, "連鎖閃電": 3, "毒池": 3, "寒霜": 3}  # 落雷另外測 (已知問題)
	var tower_kinds: Array = D.TOWERS.keys()
	for i in mini(tower_kinds.size(), D.SLOTS.size()):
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


# ---- 3. 已知問題: 重複擊殺 (修正在 #45) ----
func test_double_kill() -> void:
	# 已經死的怪再被打一次, 不該再算一次擊殺
	var s := fresh()
	var e := add(s, "爬行者", s.hero + Vector2(50, 0), 1.0)
	s.hurt(e, 5.0)
	s.hurt(e, 5.0)
	check_known(s.kills == 1, "同一隻怪被打兩下只算 1 次擊殺 (算了 %d 次)" % s.kills)
	s = fresh()
	e = add(s, "分裂者", s.hero + Vector2(50, 0), 1.0)
	s.hurt(e, 5.0)
	s.hurt(e, 5.0)
	check_known(s.enemies.size() == 2, "分裂者被打兩下只裂出 2 隻爬行者 (裂出 %d 隻)" % s.enemies.size())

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
	check_known(over == 0, "Lv3 落雷打 3 隻 1 血的怪, 擊殺數 = 死掉的怪數 (20 個種子有 %d 個多算; %s)" % [over, worst])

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
	check_known(over == 0, "Lv3 落雷打 2 隻分裂者, 每隻只裂一次 (20 個種子有 %d 個多裂; %s)" % [over, worst])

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
	check_known(over == 0, "雷暴打 10 隻 1 血的怪, 擊殺數 = 死掉的怪數 (20 個種子有 %d 個多算; %s)" % [over, worst])


func _initialize() -> void:
	expect_fixed = DOUBLE_KILL_FIXED or OS.get_cmdline_user_args().has("--expect-fixed")
	var t0 := Time.get_ticks_msec()
	test_same_seed()
	test_kill_count()
	test_double_kill()

	if not expect_fixed:
		if known > 0:
			print("SKIP 已知問題「重複擊殺」: %d / %d 項還會重現, 不算失敗。修正在 PR #45, 合併後把 DOUBLE_KILL_FIXED 改成 true" % [known, known_total])
		else:
			print("NOTE 已知問題「重複擊殺」已經不會重現, 請把 DOUBLE_KILL_FIXED 改成 true, 讓這 %d 項變成正式檢查" % known_total)
	print("time: %.1fs" % ((Time.get_ticks_msec() - t0) / 1000.0))
	print("failed: ", failed)
	quit(1 if failed else 0)
