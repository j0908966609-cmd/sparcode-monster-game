extends SceneTree
# 無頭測試: godot --headless --path . -s tests/run_tests.gd

const Sim := preload("res://sim.gd")
const D := preload("res://data.gd")
const Meta := preload("res://logic/meta.gd")
const Gather := preload("res://logic/gather.gd")
const Levelup := preload("res://logic/levelup.gd")
const Pad := preload("res://logic/pad.gd")

var failed := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", what)


func fresh() -> Sim:
	var s := Sim.new()
	s.reset(1234)
	s.crystals = []
	return s


func add(s: Sim, kind: String, pos: Vector2, hp := -1.0) -> Sim.Enemy:
	s.add_enemy(kind, pos)
	var e: Sim.Enemy = s.enemies.back()
	if hp > 0.0:
		e.hp = hp
		e.max_hp = hp
	return e


# 白天去敲最近的晶簇, 快天黑或身上滿了就回去蓋塔, 晚上守在巨獸旁
func bot_move(s: Sim) -> Vector2:
	var goal: Vector2 = s.beast + Vector2(40, 120)
	if not s.night and s.clock > 12.0 and s.carried < 20:
		var best = null
		for c in s.crystals:
			if c.pos.distance_to(s.beast) < 700 and (best == null or s.hero.distance_to(c.pos) < s.hero.distance_to(best.pos)):
				best = c
		if best != null:
			goal = best.pos
	elif s.stored >= D.TOWERS["箭塔"].cost:
		for i in D.SLOTS.size():
			if s.tower_at(i) == null:
				goal = s.slot_pos(i)
				break
		if s.slot_near_hero() >= 0:
			s.build("箭塔" if s.towers.size() % 2 == 0 else "砲塔")
	return s.hero.direction_to(goal) if s.hero.distance_to(goal) > 10 else Vector2.ZERO


# 每個 .gd 都要能編譯 (測試沒用到的畫面程式打錯字也會被抓到)
func check_scripts(dir: String) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			var path := dir.path_join(f)
			var script: GDScript = load(path)
			check(script != null and script.can_instantiate(), "能編譯 " + path)
	for sub in DirAccess.get_directories_at(dir):
		if not sub.begins_with("."):
			check_scripts(dir.path_join(sub))


func _initialize() -> void:
	check_scripts("res://")

	# 白天巨獸前進, 夜晚停下
	var s := fresh()
	var x0 := s.beast.x
	for i in 50:
		s.step(0.1, Vector2.ZERO)
	check(s.beast.x > x0 + 100, "白天巨獸往前走")
	s.clock = 0.0
	s.step(0.01, Vector2.ZERO)
	check(s.night, "天黑")
	x0 = s.beast.x
	s.step(1.5, Vector2.ZERO)
	check(s.beast.x == x0, "夜晚巨獸停下")
	check(s.enemies.size() >= 5, "夜晚有一波怪")

	# 晶簇與養分
	s = fresh()
	s.crystals = [{"pos": s.hero + Vector2(20, 0), "hp": D.CRYSTAL_HP}]
	s.hero += Vector2(0, 400)  # 先離開巨獸, 避免直接入庫
	s.crystals[0].pos = s.hero + Vector2(20, 0)
	for i in 30:
		s.step(0.1, Vector2.ZERO)
	check(s.crystals.all(func(c: Dictionary) -> bool: return c.pos.distance_to(s.hero) > 60), "靠近晶簇會敲碎")
	check(s.carried == D.CRYSTAL_VALUE, "撿到養分")
	s.hero = s.beast + Vector2(0, 100)
	s.step(0.01, Vector2.ZERO)
	check(s.stored == D.CRYSTAL_VALUE and s.carried == 0, "回到巨獸身邊入庫")

	# 蓋塔與升級
	s = fresh()
	s.hero = s.slot_pos(0)
	check(not s.build("箭塔"), "養分不夠不能蓋")
	s.stored = 100
	check(s.build("箭塔") and s.towers.size() == 1 and s.stored == 100 - D.TOWERS["箭塔"].cost, "蓋箭塔扣養分")
	var before := s.stored
	check(s.build("砲塔") and s.towers[0].lv == 2 and s.towers[0].kind == "箭塔", "同一格再按是升級")
	check(s.stored < before, "升級扣養分")
	s.hero = s.beast + Vector2(0, 300)
	check(not s.build("箭塔"), "不在塔位不能蓋")
	s.stored = 0

	# 塔會打怪
	s.weapons = {}
	var e := add(s, "爬行者", s.slot_pos(0) + Vector2(60, 0), 1.0)
	s.run_towers(0.1)
	check(not s.enemies.has(e) and s.gems.size() >= 1, "塔打死怪掉經驗")

	# 砲塔濺射
	s = fresh()
	s.hero = s.slot_pos(1)
	s.stored = 100
	s.build("砲塔")
	s.weapons = {}
	add(s, "爬行者", s.slot_pos(1) + Vector2(100, 0), 1.0)
	add(s, "爬行者", s.slot_pos(1) + Vector2(130, 0), 1.0)
	s.run_towers(0.1)
	check(s.enemies.is_empty(), "砲塔炸一片")

	# 冰霜塔、雷塔
	s = fresh()
	s.hero = s.slot_pos(0)
	s.stored = 999
	s.build("冰霜塔")
	s.weapons = {}
	var chilled := add(s, "重甲", s.slot_pos(0) + Vector2(80, 0), 999.0)
	s.run_towers(0.1)
	check(chilled.slow > 0.0 and chilled.hp < 999.0, "冰霜塔打到的怪變慢")
	s = fresh()
	s.hero = s.slot_pos(0)
	s.stored = 999
	s.build("雷塔")
	s.weapons = {}
	for i in 3:
		add(s, "爬行者", s.slot_pos(0) + Vector2(80 + i * 100, 0), 1.0)
	s.run_towers(0.1)
	check(s.enemies.is_empty(), "雷塔電流跳到旁邊的怪")

	# 塔滿級進化
	s = fresh()
	s.hero = s.slot_pos(0)
	s.stored = 999
	s.build("箭塔")
	s.weapons = {}
	for i in 3:
		add(s, "爬行者", s.slot_pos(0) + Vector2(80 + i * 30, 0), 1.0)
	s.run_towers(0.1)
	check(s.enemies.size() == 2, "箭塔一次只射一隻")
	add(s, "爬行者", s.slot_pos(0) + Vector2(60, 0), 1.0)
	while s.towers[0].lv < D.TOWER_MAX_LV:
		s.build("箭塔")
	s.towers[0].cd = 0.0
	s.run_towers(0.1)
	check(s.enemies.size() == 1, "連弩塔一次射 2 隻")
	s = fresh()
	s.hero = s.slot_pos(1)
	s.stored = 999
	s.build("砲塔")
	while s.towers[0].lv < D.TOWER_MAX_LV:
		s.build("砲塔")
	s.weapons = {}
	var armored := add(s, "重甲", s.slot_pos(1) + Vector2(100, 0), 999.0)
	var edge := add(s, "爬行者", s.slot_pos(1) + Vector2(100 + D.TOWERS["砲塔"].splash + 20, 0), 1.0)
	s.run_towers(0.1)
	check(not s.enemies.has(edge) and armored.slow > 0.0, "震地砲炸得更大、炸到的怪變慢")

	# 白天的怪在路上等, 有人靠近才醒; 晚上全部衝向巨獸
	s = fresh()
	s.weapons = {}
	s.spawn_cd = 999.0
	e = add(s, "爬行者", s.beast + Vector2(1500, 0))
	var at := e.pos
	s.step(0.5, Vector2.ZERO)
	check(e.pos == at and not e.awake, "白天沒人靠近的怪不動")
	s.hero = e.pos + Vector2(0, D.DAY_AGGRO - 20)
	s.step(0.5, Vector2.ZERO)
	check(e.awake and e.pos.distance_to(s.hero) < D.DAY_AGGRO - 20, "白天英雄靠近, 怪醒來追英雄")
	s = fresh()
	s.weapons = {}
	s.spawn_cd = 999.0
	e = add(s, "爬行者", s.beast + Vector2(D.DAY_AGGRO - 20, 0))
	var gap := e.pos.distance_to(s.beast)
	s.step(0.5, Vector2.ZERO)
	check(e.awake and e.pos.distance_to(s.beast) < gap, "白天巨獸靠近, 怪醒來打巨獸")
	s = fresh()
	s.weapons = {}
	e = add(s, "爬行者", s.beast + Vector2(1500, 0))
	gap = e.pos.distance_to(s.beast)
	s.clock = 0.0
	s.step(0.5, Vector2.ZERO)
	check(s.night and e.pos.distance_to(s.beast) < gap, "晚上路上的怪衝向巨獸")
	s = fresh()
	s.spawn_cd = 0.0
	s.step(0.01, Vector2.ZERO)
	check(s.enemies.size() == 1 and s.enemies[0].pos.x > s.beast.x + D.DAY_SPAWN_AHEAD.x - 10, "白天的怪生在巨獸前方的路上")

	# 武器
	s = fresh()
	e = add(s, "爬行者", s.hero + Vector2(100, 0), 1.0)
	s.attack(0.01)
	check(s.enemies.is_empty(), "飛刀打得到")
	for w in ["旋斧", "落雷", "火環"]:
		s = fresh()
		s.weapons = {w: 1}
		var reach := s.axe_reach() if w == "旋斧" else 80.0
		add(s, "爬行者", s.hero + Vector2(reach, 0), 1.0)
		s.attack(0.01)
		check(s.enemies.is_empty(), w + "打得到")
	s = fresh()
	s.weapons = {"長矛": 1}
	add(s, "爬行者", s.hero + Vector2(100, 0), 1.0)
	add(s, "爬行者", s.hero + Vector2(300, 10), 1.0)
	var aside := add(s, "爬行者", s.hero + Vector2(0, 120), 1.0)
	s.attack(0.01)
	check(s.enemies == [aside], "長矛刺穿一直線, 旁邊的不中")

	# 連鎖閃電、毒池、寒霜
	s = fresh()
	s.weapons = {"連鎖閃電": 1}
	for i in 3:
		add(s, "爬行者", s.hero + Vector2(100 + i * 100, 0), 1.0)
	var far := add(s, "爬行者", s.hero + Vector2(900, 0), 1.0)
	s.attack(0.01)
	check(s.enemies == [far], "連鎖閃電跳到旁邊的怪, 太遠的跳不到")
	s = fresh()
	s.weapons = {"毒池": 1}
	add(s, "重甲", s.hero + Vector2(200, 0), 999.0)
	s.attack(0.01)
	check(s.zones.size() == 1, "毒池留在怪腳下")
	var victim := add(s, "爬行者", s.zones[0].pos, 8.0)  # 要被毒兩次以上才會死
	for i in 10:
		s.step(0.1, Vector2.ZERO)
	check(not s.enemies.has(victim), "待在毒池裡會持續受傷")
	for i in 30:
		s.step(0.1, Vector2.ZERO)
	check(s.zones.size() <= 1, "毒池時間到會消失")
	s = fresh()
	s.night = true
	s.weapons = {"寒霜": 1}
	var cold := add(s, "重甲", s.hero + Vector2(100, 0), 999.0)
	var warm := add(s, "重甲", s.hero + Vector2(100, 600), 999.0)
	s.attack(0.01)
	var cold_at := cold.pos
	var warm_at := warm.pos
	s.weapons = {}
	s.step(0.5, Vector2.ZERO)
	check(cold.slow > 0.0 and cold.pos.distance_to(cold_at) < warm.pos.distance_to(warm_at) * 0.7, "寒霜讓怪變慢")

	# 滿級進化
	var slant := Vector2.from_angle(0.45) * 200.0
	s = fresh()
	s.weapons = {"長矛": D.WEAPON_MAX_LV - 1}
	add(s, "爬行者", s.hero + Vector2(100, 0), 1.0)
	add(s, "爬行者", s.hero + slant, 1.0)
	s.attack(0.01)
	check(s.enemies.size() == 1, "長矛還沒滿級只刺一個方向")
	s = fresh()
	s.weapons = {"長矛": D.WEAPON_MAX_LV}
	add(s, "爬行者", s.hero + Vector2(100, 0), 1.0)
	add(s, "爬行者", s.hero + slant, 1.0)
	s.attack(0.01)
	check(s.enemies.is_empty(), "三叉戟朝三個方向刺")
	s = fresh()
	s.weapons = {"飛刀": D.WEAPON_MAX_LV}
	for i in 5:
		add(s, "爬行者", s.hero + Vector2(60 + i * 20, 0), 1.0)
	s.attack(0.01)
	check(s.enemies.is_empty() and s.weapon_cd["飛刀"] < 0.5, "千刃一次射 5 把、射得更快")
	s = fresh()
	s.weapons = {"落雷": D.WEAPON_MAX_LV}
	add(s, "重甲", s.hero + Vector2(200, 0), 999.0)
	add(s, "爬行者", s.hero + Vector2(230, 0), 1.0)
	s.attack(0.01)
	check(s.enemies.size() == 1 and not s.bursts.is_empty(), "雷暴落點爆開打到旁邊的怪")
	s = fresh()
	s.weapons = {"火環": D.WEAPON_MAX_LV}
	s.attack(0.01)
	check(s.weapon_cd["火環"] < 3.0, "烈焰環爆得更快")
	s = fresh()
	s.weapons = {"旋斧": D.WEAPON_MAX_LV - 1}
	var axe_before := s.axe_reach()
	s.weapons["旋斧"] = D.WEAPON_MAX_LV
	check(s.axe_reach() > axe_before + 20.0, "風暴斧轉得更遠")

	# 分裂者、自爆蟲、治療者
	s = fresh()
	s.weapons = {}
	var splitter := add(s, "分裂者", s.hero + Vector2(300, 0), 1.0)
	s.hurt(splitter, 5.0)
	check(s.enemies.size() == 2 and s.enemies.all(func(x: Sim.Enemy) -> bool: return x.kind == "爬行者"), "分裂者死掉裂成兩隻")
	s = fresh()
	s.night = true
	s.weapons = {}
	s.wave_cd = 99.0  # 不要生新的一波
	add(s, "自爆蟲", s.hero + Vector2(30, 0))
	var hp_before := s.hero_hp
	s.step(0.05, Vector2.ZERO)
	check(s.enemies.is_empty() and s.hero_hp <= hp_before - D.BLAST_HERO * 0.99 and s.kills == 0, "自爆蟲衝到身邊爆炸")
	s = fresh()
	s.night = true
	s.weapons = {}
	s.wave_cd = 99.0
	var healer := add(s, "治療者", s.beast + Vector2(400, 0))
	var patient := add(s, "重甲", s.beast + Vector2(430, 0))
	patient.hp = patient.max_hp * 0.5
	healer.cd = 0.0
	s.step(0.05, Vector2.ZERO)
	check(patient.hp > patient.max_hp * 0.5, "治療者幫旁邊的怪回血")

	# 擊退與閃白
	s = fresh()
	var tough := add(s, "重甲", s.hero + Vector2(40, 0), 999.0)
	s.hurt(tough, 10.0, s.hero)
	check(tough.flash > 0.0 and tough.kb.x > 0.0, "被打會閃白、往後退")

	# 手把: 搖桿死區、和鍵盤合併、按鈕對照
	check(Pad.stick(Vector2(0.2, 0.1)) == Vector2.ZERO, "搖桿輕微偏移不會讓英雄自己走")
	check(is_equal_approx(Pad.stick(Vector2(1, 0)).x, 1.0) and Pad.stick(Vector2(0.6, 0)).x < 0.6, "搖桿推到底全速, 輕推比較慢")
	check(is_equal_approx(Pad.stick(Vector2(1, 1)).length(), 1.0), "搖桿斜推到角落也不超過全速")
	check(Pad.move(Vector2.ZERO, Vector2(1, 1)).is_equal_approx(Vector2(1, 1).normalized()), "十字鍵斜走不會比較快")
	check(Pad.merge(Vector2(1, 1), []).is_equal_approx(Vector2(1, 1).normalized()) and Pad.merge(Vector2(-1, 0), []) == Vector2(-1, 0), "沒接手把時鍵盤移動和以前一樣")
	check(Pad.merge(Vector2.ZERO, [Vector2(0, -0.5)]).is_equal_approx(Vector2(0, -0.5)), "只推搖桿也能移動, 保留力道")
	check(Pad.merge(Vector2(1, 0), [Vector2(1, 0), Vector2(1, 0)]).is_equal_approx(Vector2(1, 0)), "鍵盤加多支手把同方向不會加速")
	s = fresh()
	var start := s.hero
	s.step(0.1, Pad.merge(Vector2.ZERO, [Pad.move(Vector2(1, 0), Vector2.ZERO)]))
	check(is_equal_approx(s.hero.x - start.x, s.hero_speed * 0.1), "搖桿推到底和按鍵盤一樣快")
	check(Pad.action(JOY_BUTTON_START, "play") == "pause" and Pad.action(JOY_BUTTON_START, "pause") == "back", "Start 暫停, 再按一次繼續")
	check(Pad.action(JOY_BUTTON_A, "play") == "build:箭塔" and Pad.action(JOY_BUTTON_Y, "play") == "build:雷塔", "戰鬥中 ABXY 蓋四種塔")
	for tower: String in Pad.BUILD.values():
		check(D.TOWERS.has(tower), "手把蓋的塔存在: " + tower)
	check(Pad.BUILD.size() == D.TOWERS.size(), "每種塔都有手把按鈕")
	check(Pad.action(JOY_BUTTON_Y, "levelup") == "reroll" and Pad.action(JOY_BUTTON_B, "levelup") == "", "升級時 Y 重抽, B 不會跳過升級")
	check(Pad.action(JOY_BUTTON_B, "shop") == "back" and Pad.action(JOY_BUTTON_START, "town") == "menu", "選單 B 返回, 城鎮 Start 開選單")
	check(Pad.action(JOY_BUTTON_A, "town") == "focus" and Pad.action(JOY_BUTTON_DPAD_DOWN, "levelup") == "focus", "沒有按鈕被選中時先選一個")

	# 升級三選一
	s = fresh()
	for i in s.need():
		s.gems.append(s.hero)
	s.collect(0.01)
	check(s.level == 2 and s.picks.size() == 3, "經驗滿了升級三選一")
	var clock := s.clock
	s.step(1.0, Vector2.ZERO)
	check(s.clock == clock, "選升級時暫停")
	s.picks = ["旋斧", "力量", "磁力"]
	s.pick(0)
	check(s.weapons.get("旋斧", 0) == 1 and s.picks.is_empty(), "選到新武器")

	# 英雄倒下後復活
	s = fresh()
	s.hero = s.beast + Vector2(0, 500)
	s.carried = 10
	s.hero_hp = 0.0
	s.step(0.01, Vector2.ZERO)
	check(s.down > 0.0 and s.carried == 5, "倒下掉一半養分")
	for i in 70:
		s.step(0.1, Vector2.ZERO)
	check(s.down <= 0.0 and s.hero_hp == s.hero_max, "倒下後復活")

	# 勝負
	s = fresh()
	s.beast_hp = 0.0
	s.step(0.01, Vector2.ZERO)
	check(s.state == "lost", "巨獸死了就輸")
	s = fresh()
	s.day = D.NIGHTS_TO_WIN
	s.night = true
	s.clock = 0.0
	s.step(0.01, Vector2.ZERO)
	check(s.state == "won", "撐過最後一晚就贏")

	# 局外養成
	s = fresh()
	add(s, "爬行者", s.hero + Vector2(30, 0), 1.0)
	s.hurt(s.enemies[0], 5.0)
	check(s.kills == 1, "殺怪會記數")
	s.day = 3
	s.kills = 12
	s.state = "lost"
	check(Meta.reward(s) == 2 * D.BONES_PER_DAY + 12 / D.BONES_PER_KILLS, "輸了照撐過的天數和殺怪數給獸骨")
	s.state = "won"
	check(Meta.reward(s) == 3 * D.BONES_PER_DAY + 12 / D.BONES_PER_KILLS + D.BONES_WIN, "過關多給獸骨")
	var progress := {"bones": D.META["堅韌"].cost, "lv": {}}
	check(Meta.buy(progress, "堅韌") and progress.bones == 0 and progress.lv["堅韌"] == 1, "買強化扣獸骨、升一級")
	check(not Meta.buy(progress, "堅韌"), "獸骨不夠買不了")
	progress = {"bones": 99999, "lv": {"厚甲": D.META["厚甲"].max}}
	check(not Meta.buy(progress, "厚甲") and progress.bones == 99999, "滿級買不了")
	s = Sim.new()
	s.reset(1234, {"堅韌": 2, "利爪": 1, "厚甲": 1, "存糧": 3, "嗅覺": 1})
	check(s.hero_max == D.HERO_HP + 2 * D.META["堅韌"].step and s.hero_hp == s.hero_max, "堅韌加英雄血量")
	check(is_equal_approx(s.power, 1.0 + D.META["利爪"].step), "利爪加傷害")
	check(s.beast_max == D.BEAST_HP + D.META["厚甲"].step and s.beast_hp == s.beast_max, "厚甲加巨獸血量")
	check(s.stored == 3 * int(D.META["存糧"].step) and s.magnet == D.MAGNET + D.META["嗅覺"].step, "存糧和嗅覺")
	s.reset(1234)
	check(s.hero_max == D.HERO_HP and s.stored == 0, "沒強化就是原本的數值")

	# 新的被動技能
	s = fresh()
	s.picks = ["護甲", "急速", "回復"]
	s.pick(0)
	s.hero_hp = 50.0
	s.step(0.0, Vector2.ZERO)
	load("res://logic/hero.gd").hurt(s, 10.0)
	check(is_equal_approx(s.hero_hp, 50.0 - 10.0 * (1.0 - 0.12)), "護甲減少受到的傷害")
	s.picks = ["急速"]
	s.pick(0)
	s.weapons = {"火環": 1}
	s.weapon_cd = {"火環": 1.0}
	s.attack(0.5)
	check(is_equal_approx(s.weapon_cd["火環"], 1.0 - 0.5 * 1.1), "急速讓武器冷卻變快")
	s.picks = ["回復"]
	s.pick(0)
	s.hero_hp = 50.0
	s.enemies = []
	s.step(1.0, Vector2.ZERO)
	check(s.hero_hp > 50.5 and s.hero_hp <= s.hero_max, "回復每秒回血")

	# 英雄
	s = Sim.new()
	s.reset(1234, {}, false, 0, [], "鬥士")
	check(s.hero_max == D.HEROES["鬥士"].hp and s.hero_speed == D.HEROES["鬥士"].speed and s.weapons.has("旋斧") and not s.weapons.has("飛刀"), "鬥士的血量、速度、起始武器")
	s.reset(1234)
	check(s.hero_kind == "獵人" and s.weapons.has("飛刀"), "預設是獵人")
	var roster := {"bones": 0, "heroes": []}
	check(Meta.has_hero(roster, "獵人") and not Meta.has_hero(roster, "鬥士"), "鬥士一開始要解鎖")
	check(not Meta.unlock_hero(roster, "鬥士"), "獸骨不夠不能解鎖英雄")
	roster.bones = D.HEROES["鬥士"].cost
	check(Meta.unlock_hero(roster, "鬥士") and roster.bones == 0 and Meta.has_hero(roster, "鬥士"), "解鎖鬥士")

	# 難度
	var easy := Sim.new()
	easy.reset(1234)
	var hard := Sim.new()
	hard.reset(1234, {}, false, 0, [], "獵人", "困難")
	easy.add_enemy("爬行者", Vector2.ZERO)
	hard.add_enemy("爬行者", Vector2.ZERO)
	check(is_equal_approx(hard.enemies[0].max_hp, easy.enemies[0].max_hp * D.DIFFICULTIES["困難"].hp), "困難的怪比較硬")
	for sim_ in [easy, hard]:
		sim_.enemies.clear()
		sim_.night = true
		sim_.wave_cd = 0.0
		load("res://logic/enemies.gd").spawn(sim_, 0.01)
	check(hard.enemies.size() > easy.enemies.size(), "困難每波的怪比較多")
	easy.day = 3
	hard.day = 3
	easy.state = "lost"
	hard.state = "lost"
	check(Meta.reward(hard) > Meta.reward(easy), "困難拿比較多獸骨")
	check(Meta.has_difficulty({"wins": 0}, "普通") and not Meta.has_difficulty({"wins": 0}, "困難") and Meta.has_difficulty({"wins": 1}, "困難"), "困難要先過關一次")

	# 鐵匠鋪解鎖武器
	var shop := {"bones": 0, "unlocked": []}
	check(Meta.locked(shop).size() == D.UNLOCKS.size(), "一開始新武器都鎖著")
	check(not Meta.unlock(shop, "毒池"), "獸骨不夠不能解鎖")
	shop.bones = D.UNLOCKS["毒池"]
	check(Meta.unlock(shop, "毒池") and shop.bones == 0 and not Meta.locked(shop).has("毒池"), "解鎖扣獸骨")
	check(not Meta.unlock(shop, "飛刀"), "本來就有的武器不用解鎖")
	s = Sim.new()
	s.reset(1234, {}, false, 0, Meta.locked(shop))
	var seen := {}
	for i in 60:
		s.weapons = {}  # 武器欄保持空的, 每次都可能抽到新武器
		load("res://logic/levelup.gd").gain(s, s.need())
		for p in s.picks:
			seen[p] = true
		s.pick(0)
	check(not seen.has("連鎖閃電") and not seen.has("寒霜") and seen.has("毒池"), "鎖住的武器不會出現在升級選項")

	# 頭目戰與威脅等級
	check(not Meta.boss_next({"runs": 0}) and Meta.boss_next({"runs": D.BOSS_EVERY - 1}), "每幾局才有頭目")
	s = Sim.new()
	s.reset(1234, {}, true)
	s.day = D.NIGHTS_TO_WIN
	s.clock = 0.0
	s.step(0.01, Vector2.ZERO)
	var king := s.boss()
	check(king != null, "頭目局最後一晚頭目出現")
	s.clock = 0.0
	s.step(0.01, Vector2.ZERO)
	check(s.state == "play", "頭目還活著天不會亮")
	s.hurt(king, 99999.0)
	check(s.boss_killed and s.boss() == null, "打倒頭目")
	s.clock = 0.0
	s.step(0.01, Vector2.ZERO)
	check(s.state == "won" and Meta.reward(s) >= D.BONES_BOSS + D.BONES_WIN, "打倒頭目後過關、多給獸骨")
	s = Sim.new()
	s.reset(1234)
	s.night = true
	s.clock = 0.0
	s.day = D.NIGHTS_TO_WIN
	s.step(0.01, Vector2.ZERO)
	check(s.boss() == null, "不是頭目局就沒有頭目")
	var weak := Sim.new()
	weak.reset(1234)
	var strong := Sim.new()
	strong.reset(1234, {}, false, 2)
	weak.add_enemy("爬行者", Vector2.ZERO)
	strong.add_enemy("爬行者", Vector2.ZERO)
	check(is_equal_approx(strong.enemies[0].max_hp, weak.enemies[0].max_hp * (1.0 + 2 * D.THREAT_HP)), "威脅等級讓怪變硬")
	var minions := 0
	strong.night = true
	for i in 20:
		strong.wave_cd = 0.0
		strong.spawn_cd = 0.0
		load("res://logic/enemies.gd").spawn(strong, 0.01)
	for m in strong.enemies:
		minions += int(m.kind == D.BOSS_MINION)
	check(minions > 0, "打倒過頭目後夜裡會混進角獸")

	# 不碰任何按鍵跑完一整局不會壞掉
	s = Sim.new()
	s.reset(99)
	var t := 0.0
	while s.state == "play" and t < 900.0:
		s.step(0.05, Vector2.ZERO)
		if not s.picks.is_empty():
			s.pick(0)
		s.clear_events()
		t += 0.05
	check(s.state != "play", "放著不動一局會結束（%s，%d 秒）" % [s.state, int(t)])

	# 升級三選一可以重抽, 次數用完就不行; 酒館的「重抽」加次數
	s = fresh()
	check(s.rerolls == D.REROLLS, "每局開始有 %d 次重抽" % D.REROLLS)
	check(not s.reroll(), "沒在升級時不能重抽")
	s.xp = s.need()
	s.collect(0.0)
	Levelup.gain(s, 0)
	check(s.picks.size() == 3 and s.reroll() and s.picks.size() == 3 and s.rerolls == D.REROLLS - 1, "升級時可以重抽")
	s.rerolls = 0
	check(not s.reroll(), "重抽次數用完就不能重抽")
	s = Sim.new()
	s.reset(1234, {"重抽": 2})
	check(s.rerolls == D.REROLLS + 2, "酒館的重抽加次數")

	# 天亮時, 夜裡留在地上的經驗寶石會飛回英雄身上
	s = fresh()
	s.night = true
	s.clock = 0.01
	s.gems = [s.hero + Vector2(600, 0), s.hero + Vector2(-500, 300)]
	var xp_before := s.xp + s.level * 1000
	for i in 80:  # 4 秒
		s.step(0.05, Vector2.ZERO)
		if not s.picks.is_empty():
			s.pick(0)
	check(s.gems.is_empty() and s.xp + s.level * 1000 > xp_before, "天亮時遠處的經驗寶石會飛回英雄（剩 %d 顆）" % s.gems.size())
	# 打碎晶簇也會掉經驗
	s = fresh()
	s.crystals = [{"pos": s.hero, "hp": 1.0}]
	Gather.gather(s, 0.1)
	check(s.gems.size() == D.CRYSTAL_XP and s.orbs.size() == D.CRYSTAL_VALUE, "打碎晶簇掉經驗和養分")

	# 簡單的機器人, 看一局能撐多久 (平衡參考, 不算測試失敗)
	for seed_value in [7, 8, 9, 10, 11, 12]:
		s = Sim.new()
		s.reset(seed_value)
		t = 0.0
		while s.state == "play" and t < 900.0:
			s.step(0.05, bot_move(s))
			if not s.picks.is_empty():
				s.pick(0)
			s.clear_events()
			t += 0.05
		print("bot run %d: %s at %ds, day %d, level %d, beast %d, towers %d" % [seed_value, s.state, int(t), s.day, s.level, int(s.beast_hp), s.towers.size()])
	# 頭目局與威脅等級 2 的機器人 (平衡參考)
	for setup in [[true, 0], [false, 2]]:  # [頭目局, 威脅等級]
		for seed_value in [7, 8, 9]:
			s = Sim.new()
			s.reset(seed_value, {}, setup[0], setup[1])
			t = 0.0
			while s.state == "play" and t < 900.0:
				s.step(0.05, bot_move(s))
				if not s.picks.is_empty():
					s.pick(0)
				s.clear_events()
				t += 0.05
			print("bot boss=%s threat=%d run %d: %s at %ds, day %d, boss killed %s" % [setup[0], setup[1], seed_value, s.state, int(t), s.day, s.boss_killed])
	for seed_value in [7, 8, 9]:  # 困難難度的機器人
		s = Sim.new()
		s.reset(seed_value, {}, false, 0, [], "獵人", "困難")
		t = 0.0
		while s.state == "play" and t < 900.0:
			s.step(0.05, bot_move(s))
			if not s.picks.is_empty():
				s.pick(0)
			s.clear_events()
			t += 0.05
		print("bot hard run %d: %s at %ds, day %d" % [seed_value, s.state, int(t), s.day])
	print("idle run: ", s.state, " at ", int(t), "s, day ", s.day, ", enemies ", s.enemies.size())

	print("failed: ", failed)
	quit(1 if failed else 0)
