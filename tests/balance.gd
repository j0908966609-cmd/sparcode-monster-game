extends SceneTree
# 平衡模擬：讓機器人一次跑很多局，量出節奏、難度、經濟的指標，對照 docs/設計/數值與循環.md 的目標。
# 用法: godot --headless --path . -s tests/balance.gd            (每種情境 20 局)
#       godot --headless --path . -s tests/balance.gd -- 60      (每種情境 60 局)
#       godot --headless --path . -s tests/balance.gd -- 40 箭塔,砲塔,冰霜塔,雷塔,修補塔,毒霧塔   (換一組蓋塔順序)
# 不是測試：不會讓 GitHub 自動測試失敗。數字是「機器人」玩的結果，機器人大約是會躲怪、會蓋塔的新手。

const Sim := preload("res://sim.gd")
const D := preload("res://data.gd")
const Meta := preload("res://logic/meta.gd")
const Bot := preload("res://tests/bot.gd")

const DT := 0.05

var build_order: Array = []  # 第二個參數: 用逗號分開的蓋塔順序, 例如 箭塔,砲塔,冰霜塔,雷塔,修補塔,毒霧塔


# 跑一局，回傳這局的指標
func run(seed_value: int, upgrades: Dictionary, hero: String, difficulty: String, boss := false, threat := 0) -> Dictionary:
	var s := Sim.new()
	s.reset(seed_value, upgrades, boss, threat, D.UNLOCKS.keys() if upgrades.is_empty() else [], hero, difficulty)  # 沒強化的新手還沒在鐵匠鋪解鎖武器
	var bot := Bot.new()
	if not build_order.is_empty():
		bot.build_order = build_order
	var t := 0.0
	var level_times: Array[float] = []
	var evolve_time := -1.0
	var peak := 0
	var peak_night := {}
	var downs := 0
	var was_down := false
	var last_level := s.level
	var span := {true: 0.0, false: 0.0}  # 夜晚／白天各過了幾秒、殺了幾隻
	var slain := {true: 0, false: 0}
	var last_kills := 0
	var chests := 0  # 開了幾次寶箱
	while s.state == "play" and t < 1200.0:
		s.step(DT, bot.move(s))
		if not s.loot.is_empty():
			chests += 1
			s.take_loot()
		if not s.picks.is_empty():
			s.pick(bot.choose(s))
		if s.level != last_level:
			for i in s.level - last_level:
				level_times.append(t)
			last_level = s.level
		if evolve_time < 0.0 and not s.evolved.is_empty():
			evolve_time = t
		span[s.night] += DT
		slain[s.night] += s.kills - last_kills
		last_kills = s.kills
		peak = maxi(peak, s.enemies.size())
		if s.night:
			peak_night[s.day] = maxi(peak_night.get(s.day, 0), s.enemies.size())
		if s.down > 0.0 and not was_down:
			downs += 1
		was_down = s.down > 0.0
		s.clear_events()
		t += DT
	return {
		"won": s.state == "won", "time": t, "day": s.day, "level": s.level, "levels": level_times,
		"evolve": evolve_time, "peak": peak, "peak_night": peak_night, "downs": downs, "kills": s.kills,
		"bones": Meta.reward(s), "day_kpm": slain[false] / maxf(span[false], 1.0) * 60.0, "night_kpm": slain[true] / maxf(span[true], 1.0) * 60.0, "towers": s.towers.size(), "weapons": s.weapons.duplicate(),
		"chests": chests, "evolved": s.evolved.size(),
	}


func avg(a: Array) -> float:
	if a.is_empty():
		return 0.0
	var sum := 0.0
	for v in a:
		sum += v
	return sum / a.size()


func median(a: Array) -> float:
	if a.is_empty():
		return 0.0
	var b := a.duplicate()
	b.sort()
	return b[b.size() / 2]


# 一個情境跑 n 局，印出摘要
func scenario(name: String, n: int, upgrades: Dictionary, hero := "獵人", difficulty := "普通", boss := false, threat := 0) -> Dictionary:
	var runs: Array = []
	for i in n:
		runs.append(run(1000 + i, upgrades, hero, difficulty, boss, threat))
	var wins := runs.filter(func(r: Dictionary) -> bool: return r.won).size()
	var lost_day := {}
	for r in runs:
		if not r.won:
			lost_day[r.day] = lost_day.get(r.day, 0) + 1
	var first: Array = []
	var gaps: Array = []
	var counts: Array = []
	var evolve: Array = []
	var peaks: Array = []
	var bones: Array = []
	var times: Array = []
	var downs: Array = []
	var p5: Array = []
	var chests: Array = []
	var day_kpm: Array = []
	var night_kpm: Array = []
	var evolved: Array = []
	for r in runs:
		chests.append(r.chests)
		day_kpm.append(r.day_kpm)
		night_kpm.append(r.night_kpm)
		evolved.append(r.evolved)
		var lv: Array = r.levels
		if not lv.is_empty():
			first.append(lv[0])
			if lv.size() > 1:
				gaps.append((lv.back() - lv[0]) / (lv.size() - 1))
		counts.append(lv.size())
		if r.evolve >= 0.0:
			evolve.append(r.evolve)
		peaks.append(r.peak)
		bones.append(r.bones)
		times.append(r.time)
		downs.append(r.downs)
		if r.peak_night.has(D.NIGHTS_TO_WIN):
			p5.append(r.peak_night[D.NIGHTS_TO_WIN])
	var out := {
		"name": name, "n": n, "win": float(wins) / n, "lost_day": lost_day,
		"first_level": median(first), "level_gap": avg(gaps), "level_ups": avg(counts),
		"evolve_rate": float(evolve.size()) / n, "evolve_time": median(evolve),
		"peak": avg(peaks), "peak_last_night": avg(p5), "bones": avg(bones), "time": avg(times), "downs": avg(downs),
		"chests": avg(chests), "day_kpm": avg(day_kpm), "night_kpm": avg(night_kpm), "evolved": avg(evolved),
	}
	print("%-14s 勝率 %3d%%  輸在第幾晚 %-22s 時長 %4ds  首次升級 %4.1fs  升級間隔 %4.1fs  升級次數 %4.1f  進化 %3d%% (%3ds)  同屏最多 %3d（最後一晚 %3d）  獸骨 %3d  倒下 %3.1f  寶箱 %3.1f  進化把數 %3.1f  每分鐘擊殺 白天 %d／夜晚 %d" % [
		name, roundi(out.win * 100), str(lost_day), int(out.time), out.first_level, out.level_gap, out.level_ups,
		roundi(out.evolve_rate * 100), int(out.evolve_time), int(out.peak), int(out.peak_last_night), int(out.bones), out.downs, out.chests, out.evolved, int(out.day_kpm), int(out.night_kpm)])
	return out


# 機器人「玩了好幾局、把獸骨花在強化上」時大概的強化等級
func meta_at(level: int) -> Dictionary:
	var lv := {}
	for id in D.META:
		lv[id] = mini(level, D.META[id].max)
	return lv


func _initialize() -> void:
	var n := 20
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		n = int(args[0])
	if args.size() > 1:
		build_order = Array(args[1].split(","))
		print("蓋塔順序: ", build_order)
	var started := Time.get_ticks_msec()
	var rookie := scenario("新手 普通", n, {})
	var fighter := scenario("新手 鬥士", n, {}, "鬥士")
	var mage := scenario("新手 術士", n, {}, "術士")
	var mid := scenario("強化2 普通", n, meta_at(2))
	var full := scenario("強化5 普通", n, meta_at(5))
	var hard := scenario("強化5 困難", n, meta_at(5), "獵人", "困難")
	var boss := scenario("頭目局 強化2", n, meta_at(2), "獵人", "普通", true)
	print("耗時 %d 秒" % ((Time.get_ticks_msec() - started) / 1000))

	# 對照 docs/設計/數值與循環.md 的驗收標準
	var late := 0
	var lost := 0
	for d in rookie.lost_day:
		lost += rookie.lost_day[d]
		if d >= 3:
			late += rookie.lost_day[d]
	var total := 0
	for id in D.META:
		for lv in D.META[id].max:
			total += D.META[id].cost * (lv + 1)
	for w in D.UNLOCKS:
		total += D.UNLOCKS[w]
	for h in D.HEROES:
		total += D.HEROES[h].cost
	var runs_needed := total / avg([rookie.bones, mid.bones, full.bones])
	var goals := [
		["A1 第一次升級 ≤ 20 秒", rookie.first_level <= 20.0, "%.1f 秒" % rookie.first_level],
		["A2 升級間隔 18–30 秒", mid.level_gap >= 18.0 and mid.level_gap <= 30.0 and rookie.level_gap <= 30.0, "新手 %.1f／強化2 %.1f 秒" % [rookie.level_gap, mid.level_gap]],
		["A3 升級次數 28–40（強化2）", mid.level_ups >= 28.0 and mid.level_ups <= 40.0, "%.1f 次" % mid.level_ups],
		["A4 進化 ≥ 60%、240–420 秒（強化2）", mid.evolve_rate >= 0.6 and mid.evolve_time >= 240.0 and mid.evolve_time <= 420.0, "%d%%、%d 秒" % [roundi(mid.evolve_rate * 100), int(mid.evolve_time)]],
		["A5 最後一晚同屏 120–300（強化5）", full.peak_last_night >= 120.0 and full.peak_last_night <= 300.0, "%d 隻" % int(full.peak_last_night)],
		["B1 新手勝率 5–30%、輸在第 3 晚後 ≥ 70%", rookie.win >= 0.05 and rookie.win <= 0.3 and (lost == 0 or float(late) / lost >= 0.7), "%d%%、%d/%d" % [roundi(rookie.win * 100), late, lost]],
		["B2 強化2 勝率 30–65%", mid.win >= 0.3 and mid.win <= 0.65, "%d%%" % roundi(mid.win * 100)],
		["B3 強化5 勝率 ≥ 80%", full.win >= 0.8, "%d%%" % roundi(full.win * 100)],
		["B4 強化5 困難 勝率 25–65%", hard.win >= 0.25 and hard.win <= 0.65, "%d%%" % roundi(hard.win * 100)],
		["B5 頭目局 強化2 勝率 15–50%", boss.win >= 0.15 and boss.win <= 0.5, "%d%%" % roundi(boss.win * 100)],
		["B6 鬥士、術士和獵人勝率差 ≤ 20", absf(fighter.win - rookie.win) <= 0.2 and absf(mage.win - rookie.win) <= 0.2, "鬥士 %d%%、術士 %d%% vs 獵人 %d%%" % [roundi(fighter.win * 100), roundi(mage.win * 100), roundi(rookie.win * 100)]],
		["C1 第一局獸骨 20–90", rookie.bones >= 20.0 and rookie.bones <= 90.0, "%d" % int(rookie.bones)],
		["C2 全部買完 15–25 局", runs_needed >= 15.0 and runs_needed <= 25.0, "約 %.1f 局（共 %d 獸骨）" % [runs_needed, total]],
	]
	var passed := 0
	for g in goals:
		print("%s  %s：%s" % ["PASS" if g[1] else "FAIL", g[0], g[2]])
		passed += int(g[1])
	print("達標 %d/%d" % [passed, goals.size()])
	quit(0)
