extends SceneTree
# 無頭測試: godot --headless --path . -s tests/run_tests.gd

const Calendar := preload("res://logic/calendar.gd")
const Sim := preload("res://sim.gd")
const Game := preload("res://game.gd")
const D := preload("res://data.gd")
const HeroRules := preload("res://logic/hero.gd")
const Meta := preload("res://logic/meta.gd")
const Terrain := preload("res://logic/terrain.gd")
const Route := preload("res://logic/route.gd")
const Gather := preload("res://logic/gather.gd")
const Levelup := preload("res://logic/levelup.gd")
const Pad := preload("res://logic/pad.gd")
const SaveDir := preload("res://logic/save_dir.gd")
const Perf := preload("res://view/perf.gd")
const Bot := preload("res://tests/bot.gd")
const Deck := preload("res://logic/deck.gd")
const Sandbox := preload("res://logic/sandbox.gd")
const Showcase := preload("res://logic/showcase.gd")
const Climb := preload("res://logic/climb.gd")
const Enemies := preload("res://logic/enemies.gd")

var failed := 0


class FakeFx:  # 測集氣用: 只有 view/fx_charge.gd 會讀的那幾個變數
	var charges := {}
	var last_way := {}
	var clock := 0.0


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
		for i in s.slots:
			if s.tower_at(i) == null:
				goal = s.slot_pos(i)
				break
		if s.slot_near_hero() >= 0:
			s.build("箭塔" if s.towers.size() % 2 == 0 else "砲塔")
	goal = Deck.way(s, goal)
	return s.hero.direction_to(goal) if s.hero.distance_to(goal) > 10 else Vector2.ZERO


# 拉車的巨獸模型: 每一隻都有走路的格子加最後 4 格 (站、蹲、趴、吸氣), 圖的寬度剛好放得下全部格子
func beast_models() -> void:
	const Actor := preload("res://view/actor.gd")
	for id: String in ["mammoth", "toad", "elk", "strider", "elk3d", "strider3d", "stag"]:
		var info: Dictionary = Actor.MODELS.get_meta(id)
		var tex: Texture2D = Actor.TEX[id][0]
		check(info.meshes.size() >= 16, "%s 有走路和休息的動作 (%d 格)" % [id, info.meshes.size()])
		check(tex.get_size() == Vector2(info.size.x * info.meshes.size(), info.size.y), "%s 的圖和形狀格數一樣 (%s, %s × %d)" % [id, tex.get_size(), info.size, info.meshes.size()])
	check(Actor.animal == "stag", "沒有特別指定時是骨面巨鹿拉車 (D-079 提議中)")
	const Deck := preload("res://logic/deck.gd")
	check(Actor.lift(Deck.SADDLE.position.x) == 0.0 and Actor.lift(Deck.LADDER) == 0.0 and Actor.lift(Deck.SADDLE.end.x) == 20.0, "骨面巨鹿的平台分兩層: 梯子上來是低的那層, 前面高")
	Actor.animal = "mammoth"
	check(Actor.lift(Deck.SADDLE.end.x) == 0.0, "其他巨獸的平台還是平的")
	Actor.animal = "stag"
	wagon_models(Actor)


# 戰車越破換越破的模型, 每一種車廂件都有自己的模型; 位置不碰塔位、樓梯, 彼此也不疊在一起
func wagon_models(Actor: GDScript) -> void:
	var many := {"wheel": 6, "wheelx": 48, "gear_magnet": 2, "gear_frost": 1, "gear_herbs": 1, "gear_lookout": 1, "gear_spikes": 5, "gear_iron": 5}
	for lv in 5:
		many["wagon%d" % (lv + 1)] = Actor.WEAR.size() + 1
	for id: String in many:
		var info: Dictionary = Actor.MODELS.get_meta(id)
		var tex: Texture2D = Actor.TEX[id][0]
		check(info.meshes.size() == many[id] and tex.get_width() <= 8192 and tex.get_size() == Vector2(info.size.x * many[id], info.size.y) and Actor.TEX[id][1].get_size() == tex.get_size(), "%s 有 %d 格, 圖和形狀一樣大" % [id, many[id]])
	var hp := [1.0, 0.76, 0.75, 0.5, 0.52, 0.54, 0.25, 0.1, 0.27, 0.29, 0.79, 1.0]
	var stage := 0
	var seen := []
	for h: float in hp:
		stage = Actor.wear(stage, h)
		seen.append(stage)
	check(seen == [0, 0, 1, 2, 2, 1, 3, 3, 3, 2, 0, 0], "戰車血量 75%%、50%%、25%% 各換一次模型, 多修好 3%% 才換回來 %s" % [seen])
	for part: String in D.PARTS:
		check(Actor.GEAR.has(part), "車廂件有自己的模型: " + part)
	for lv in 5:
		var car := Image.create(260, 240, false, Image.FORMAT_L8)  # 每一格被哪一件佔了
		var clean := true
		for i in D.WAGON_SLOTS[lv].size():
			var slot: Vector2 = (D.WAGON_SLOTS[lv][i] - Vector2(20, 10 + Actor.GROUND)) / Actor.PX
			car.fill_rect(Rect2i(Vector2i(slot) + Vector2i(125, 150), Vector2i(20, 9)), Color.WHITE)  # 石座朝上的那一面
		car.fill_rect(Rect2i(int(D.WAGON_STAIRS[lv] / Actor.PX) - 8 + 125, 150 - 6, 16, 60), Color.WHITE)
		for part: String in D.PARTS:
			var info: Dictionary = Actor.MODELS.get_meta(Actor.GEAR[part])
			var pic: Image = Actor.TEX[Actor.GEAR[part]][0].get_image()
			var at: Vector3 = Actor.gear_at(part, lv)
			var from: Vector2 = info.at + Vector2(at.x, at.z - at.y) + Vector2(125, 150)
			var hits := 0
			for y in int(info.size.y):
				for x in int(info.size.x):
					if part == "瞭望台" and info.at.y + y > -84:  # 下半截在車的後面, 本來就看不到
						continue
					if pic.get_pixel(x + int(info.size.x) * Actor.gear_frame(part, lv, false), y).a > 0.7:
						var spot := Vector2i(from) + Vector2i(x, y)
						hits += int(car.get_pixelv(spot).r > 0.5)
						car.set_pixelv(spot, Color.WHITE)
			clean = clean and hits <= 120  # 一件有上千格, 只有邊邊可以碰到
			if hits > 0:
				print("  戰車 Lv%d %s 疊到 %d 格" % [lv + 1, part, hits])
		check(clean, "戰車 Lv%d 的車廂件不擋塔位、樓梯, 也不互相蓋住" % (lv + 1))


# 猛獁最後一吼 (D-054 提議中): 戰車血量第一次低於 25% 時清掉戰車周圍的怪, 一局一次
func roar_tests() -> void:
	var s := fresh()
	for party in [1, 2]:  # 多人照同一條規則, 全隊共用一次
		s.reset(1234)  # 第二輪也順便看: 重開一局又可以吼
		s.crystals = []
		s.add_mates(party - 1)
		s.spawn_cd = 999.0
		s.hero = s.beast + Vector2(0, 3000)  # 人走遠了: 中心是戰車, 武器也打不到這些怪
		for m: Dictionary in s.mates:
			m.hero = s.hero
		var near: Array = []
		for i in 10:
			near.append(add(s, "爬行者", s.beast + Vector2.from_angle(TAU * i / 10.0) * 400.0))
		var champion := add(s, "重甲", s.beast + Vector2(-200, 300), 1000.0)
		champion.elite = true
		var far := add(s, "爬行者", s.beast + Vector2(0, -600))
		s.beast_hp = s.beast_max * D.ROAR_AT
		s.step(0.01, Vector2.ZERO)
		check(not s.roared and s.kills == 0, "%d 人: 戰車血量剛好 25%% 還不吼" % party)
		s.beast_hp = s.beast_max * 0.24
		s.step(0.01, Vector2.ZERO)
		check(s.roared and s.kills == 10 and not near.any(func(e: Sim.Enemy) -> bool: return s.enemies.has(e)), "%d 人: 戰車血量 24%% 猛獁大吼, 近處 10 隻爬行者全倒, 照算擊殺 (擊殺 %d)" % [party, s.kills])
		check(s.gems.size() == 10 * D.ENEMIES["爬行者"].xp, "%d 人: 被吼掉的怪照常掉經驗 (%d 顆)" % [party, s.gems.size()])
		check(s.enemies.has(champion) and is_equal_approx(champion.hp, 1000.0 - D.ROAR_ELITE), "%d 人: 猛獁大吼對精英只扣 %d (剩 %.0f)" % [party, int(D.ROAR_ELITE), champion.hp])
		check(s.enemies.has(far) and far.hp == far.max_hp, "%d 人: 600 外的怪還在" % party)
		check(s.state == "play" and s.alert == "巨獸大吼！" and s.sounds.has("boss") and s.bursts.any(func(b: Array) -> bool: return b.size() > 4 and b[4] == "猛獁"), "%d 人: 大吼有字、聲音和特效" % party)
		s.clear_events()
		s.beast_hp = s.beast_max
		s.step(0.01, Vector2.ZERO)
		var late := add(s, "爬行者", s.beast + Vector2(0, 400))
		s.beast_hp = s.beast_max * 0.1
		s.step(0.01, Vector2.ZERO)
		check(s.enemies.has(late) and not s.sounds.has("boss"), "%d 人: 修好再掉一次, 這局不會再吼" % party)
	# 一下就從 25% 以上打到 0: 來不及吼, 照樣算輸 (不是免死)
	s = fresh()
	s.spawn_cd = 999.0
	s.hero = s.beast + Vector2(0, 3000)
	s.beast_max = D.BLAST_BEAST * 0.5
	s.beast_hp = s.beast_max
	var bystander := add(s, "爬行者", s.beast + Vector2(0, 400))
	add(s, "自爆蟲", s.beast + D.WAGON_BODY[0].position + Vector2(-20, 100))
	s.step(0.01, Vector2.ZERO)
	check(s.beast_hp <= 0.0 and s.state == "lost" and not s.roared and s.enemies.has(bystander), "戰車滿血被一下炸到 0: 不吼, 算輸 (%s, 戰車 %.0f)" % [s.state, s.beast_hp])
	# 吼的時候身邊沒有怪: 亂數一次都不抽, 同一個種子後面才會一樣
	s = fresh()
	var dice := s.rng.state
	s.roar()
	check(s.rng.state == dice, "猛獁大吼本身不抽亂數")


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
	beast_models()

	# 白天巨獸前進, 夜晚停下
	var s := fresh()
	var x0 := s.beast.x
	for i in 50:
		s.step(0.1, Vector2.ZERO)
	check(s.beast.x > x0 + 100, "白天巨獸往前走")
	# D-038 休整: 白天時鐘走完先備戰 DUSK_REST 秒 (戰車停、不生新怪) 才入夜; 天亮後整頓 DAWN_REST 秒才出發
	s.clock = 0.0
	s.step(0.01, Vector2.ZERO)
	check(not s.night and s.resting() == "dusk", "白天走完: 先備戰, 還沒入夜")
	x0 = s.beast.x
	var packs := s.enemies.size()
	s.spawn_cd = 0.0
	s.step(D.DUSK_REST - 1.0, Vector2.ZERO)
	check(not s.night and s.beast.x == x0 and s.enemies.size() == packs, "備戰時戰車停著、不生新怪")
	s.step(1.0, Vector2.ZERO)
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
	# 晶簇不會在看得到的地方冒出來: 英雄跑到戰車前面很遠時, 新長的晶簇也在他前方 GROW_PAST 外
	var run_ahead := fresh()
	run_ahead.hero = run_ahead.beast + Vector2(2500, 0)
	var had_before := run_ahead.crystals.size()
	run_ahead.step(0.01, Vector2.ZERO)
	var fresh_ones := run_ahead.crystals.slice(had_before)
	check(not fresh_ones.is_empty() and fresh_ones.all(func(c: Dictionary) -> bool: return c.pos.x > run_ahead.hero.x + Gather.GROW_PAST - 320), "英雄跑在前面: 新晶簇長在他的畫面外")
	# D-039 提議中: 多人時路邊的晶簇比較密 (每多一人 +PARTY_CRYSTALS), 開局那一段也照人數重長
	var counts := []
	for n in [0, 1, 3]:
		var ps := Sim.new()
		ps.reset(1234)
		if n > 0:
			ps.add_mates(n)
		ps.crystals = []
		Gather.spawn_crystals(ps, 0.0, 30000.0)
		counts.append(ps.crystals.filter(func(c: Dictionary) -> bool: return not c.has("kind")).size())
	check(absf(counts[1] / float(counts[0]) - (1.0 + D.PARTY_CRYSTALS)) < 0.1 and absf(counts[2] / float(counts[0]) - (1.0 + 3.0 * D.PARTY_CRYSTALS)) < 0.15, "多人時晶簇比較密: 1、2、4 人 %s" % [counts])
	var duo := Sim.new()
	duo.reset(1234)
	var solo_hp := duo.beast_max
	var solo_start := duo.crystals.size()
	duo.add_mates(1)
	check(is_equal_approx(duo.beast_max, solo_hp * (1.0 + Sim.PARTY_BEAST)) and duo.beast_hp == duo.beast_max, "2 人時戰車血量變多 (%.0f → %.0f)" % [solo_hp, duo.beast_max])
	check(duo.crystals.size() > solo_start * 1.3, "2 人開局那一段的晶簇也比較多 (%d → %d)" % [solo_start, duo.crystals.size()])

	# 無盡模式 (提議中): 撐過最後一晚不過關, 接著第 6 天; 一般模式照樣過關
	for endless in [false, true]:
		var e := fresh()
		e.endless = endless
		e.day = D.NIGHTS_TO_WIN
		e.night = true
		e.dawn()
		check(e.state == ("play" if endless else "won") and e.day == (D.NIGHTS_TO_WIN + 1 if endless else D.NIGHTS_TO_WIN), "%s撐過第 %d 晚: %s" % ["無盡模式" if endless else "一般模式", D.NIGHTS_TO_WIN, "接著下一天" if endless else "過關"])
	check(not Meta.has_endless(Meta.clean({})) and Meta.has_endless(Meta.clean({"wins": 1})), "無盡模式過關一次後才開放")

	# 蓋塔與升級
	s = fresh()
	s.hero = s.slot_pos(0)
	s.stored = D.TOWERS["箭塔"].cost - 7
	check(Game.build_block(s, "箭塔").contains("差 7"), "養分不夠蓋塔的提示寫差多少")
	s.stored = 0
	check(not s.build("箭塔"), "養分不夠不能蓋")
	s.stored = 100
	check(s.build("箭塔") and s.towers.size() == 1 and s.stored == 100 - D.TOWERS["箭塔"].cost, "蓋箭塔扣養分")
	var before := s.stored
	check(s.build("砲塔") and s.towers[0].lv == 2 and s.towers[0].kind == "箭塔", "同一格再按是升級")
	check(s.stored < before, "升級扣養分")
	s.stored = s.upgrade_cost(s.towers[0]) - 3
	check(Game.build_block(s, "砲塔") == "車上養分不夠，升級箭塔還差 3", "養分不夠升級的提示寫差多少")
	s.stored += 3
	check(Game.build_block(s, "砲塔") == "", "養分剛好夠就不給提示")
	s.towers[0].lv = D.TOWER_MAX_LV
	check(Game.build_block(s, "箭塔").contains("滿級") and not s.build("箭塔"), "滿級再按會提示已經滿級")
	s.hero = s.beast + Vector2(0, 300)
	check(not s.build("箭塔"), "不在塔位不能蓋")
	check(Game.build_block(s, "箭塔") == "", "不在塔位按蓋塔不給提示")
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

	# 毒霧塔、修補塔
	s = fresh()
	s.hero = s.slot_pos(0)
	s.stored = 999
	s.build("毒霧塔")
	s.weapons = {}
	add(s, "重甲", s.slot_pos(0) + Vector2(80, 0), 999.0)
	s.run_towers(0.1)
	check(s.zones.size() == 1, "毒霧塔在怪腳下留毒")
	s = fresh()
	s.hero = s.slot_pos(0)
	s.stored = 999
	s.build("修補塔")
	s.beast_hp = 100.0
	s.run_towers(0.1)
	check(s.beast_hp > 100.0, "修補塔幫巨獸回血")
	s.beast_hp = s.beast_max
	s.run_towers(5.0)
	check(s.beast_hp == s.beast_max, "修補塔不會補超過上限")
	s.build("修補塔")
	s.build("修補塔")
	s.hero_hp = 10.0
	s.hero = s.beast
	s.run_towers(5.0)
	check(s.hero_hp > 10.0, "聖泉塔也幫附近的英雄回血")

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
	s.rest = 0.001  # 跳過入夜前的備戰 (D-038), 下一步直接入夜
	s.step(0.5, Vector2.ZERO)
	check(s.night and e.pos.distance_to(s.beast) < gap, "晚上路上的怪衝向巨獸")
	s = fresh()
	s.spawn_cd = 0.0
	s.step(0.01, Vector2.ZERO)
	check(not s.enemies.is_empty() and s.enemies.all(func(x: Sim.Enemy) -> bool: return x.pos.x > s.beast.x + D.DAY_SPAWN_AHEAD.x - 10 - D.DAY_PACK_SPREAD), "白天的怪生在巨獸前方的路上")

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

	# 迴旋鏢、血鐮
	s = fresh()
	s.weapons = {"迴旋鏢": 1}
	var tough_one := add(s, "重甲", s.hero + Vector2(150, 0), 999.0)
	var behind := add(s, "重甲", s.hero + Vector2(-150, 0), 999.0)
	s.attack(0.01)
	check(is_equal_approx(tough_one.hp, 999.0 - 18.0) and behind.hp == 999.0, "迴旋鏢來回各中一次, 背後的不中")
	s.weapon_cd["迴旋鏢"] = 0.0
	s.evolved["迴旋鏢"] = true
	s.attack(0.01)
	check(behind.hp < 999.0, "雙月刃前後都丟")
	s = fresh()
	s.weapons = {"血鐮": 1}
	s.hero_hp = 50.0
	add(s, "爬行者", s.hero + Vector2(60, 0), 1.0)
	add(s, "爬行者", s.hero + Vector2(60, 20), 1.0)
	var back := add(s, "爬行者", s.hero + Vector2(-60, 0), 1.0)
	s.attack(0.01)
	check(s.enemies == [back] and s.hero_hp == 52.0, "血鐮砍前方扇形, 每隻回一點血")
	# 扇形是瞄準方向左右各 60 度: 55 度砍得到, 65 度砍不到 (兩側都一樣); 正後方砍不到
	for side: float in [1.0, -1.0]:
		s = fresh()
		s.weapons = {"血鐮": 1}
		add(s, "爬行者", s.hero + Vector2(50, 0), 999.0)  # 最近的一隻: 瞄準方向朝右
		var inside := add(s, "爬行者", s.hero + Vector2.from_angle(deg_to_rad(55.0) * side) * 70.0, 999.0)
		var outside := add(s, "爬行者", s.hero + Vector2.from_angle(deg_to_rad(65.0) * side) * 70.0, 999.0)
		var behind_me := add(s, "爬行者", s.hero + Vector2(-70, 0), 999.0)
		s.attack(0.01)
		check(inside.hp < 999.0 and outside.hp == 999.0 and behind_me.hp == 999.0, "血鐮的扇形是左右各 60 度 (55 度 %s, 65 度 %s, 正後方 %s)" % [inside.hp < 999.0, outside.hp < 999.0, behind_me.hp < 999.0])
	s = fresh()
	s.passives = {}
	var max_before := s.hero_max
	var rr := s.rerolls
	s.picks = ["體魄"]
	s.pick(0)
	s.picks = ["專注"]
	s.pick(0)
	check(s.hero_max == max_before + 20.0 and s.rerolls == rr + 1, "體魄加血量上限、專注加重抽次數")

	# 隕石、聖光
	s = fresh()
	s.weapons = {"隕石": 1}
	var lone := add(s, "重甲", s.hero + Vector2(-200, 0), 999.0)
	var pack: Array = []
	for i in 3:
		pack.append(add(s, "重甲", s.hero + Vector2(200, 20 * i), 999.0))
	s.attack(0.01)
	check(pack.all(func(e) -> bool: return e.hp < 999.0) and lone.hp == 999.0, "隕石砸怪最密集的地方")
	s.weapon_cd["隕石"] = 0.0
	s.evolved["隕石"] = true
	s.attack(0.01)
	check(lone.hp < 999.0, "流星雨一次砸好幾個地方")
	s = fresh()
	s.weapons = {"聖光": 1}
	s.beast_hp = 100.0
	s.hero = s.beast + Vector2(900, 0)
	var by_beast := add(s, "重甲", s.beast + Vector2(100, 0), 999.0)
	var by_hero := add(s, "重甲", s.hero + Vector2(50, 0), 999.0)
	s.attack(0.01)
	check(s.beast_hp == 104.5 and by_beast.hp < 999.0 and by_hero.hp == 999.0, "聖光打巨獸身邊的怪、幫巨獸補血, 英雄走遠也照樣")
	s = fresh()
	s.weapons = {"十字弩": 1}
	var bolt_up := add(s, "重甲", s.hero + Vector2(0, -150), 999.0)
	var bolt_row := add(s, "重甲", s.hero + Vector2(250, 0), 999.0)
	var bolt_slant := add(s, "重甲", s.hero + Vector2(150, 150), 999.0)
	s.attack(0.01)
	check(bolt_up.hp < 999.0 and bolt_row.hp < 999.0 and bolt_slant.hp == 999.0, "十字弩只射上下左右, 斜的打不到")
	s.weapon_cd["十字弩"] = 0.0
	s.evolved["十字弩"] = true
	s.attack(0.01)
	check(bolt_slant.hp < 999.0, "八方弩斜的也射得到")
	s = fresh()
	s.weapons = {"震地錘": 1}
	var hammer_hit := add(s, "重甲", s.hero + Vector2(60, 0), 999.0)
	var hammer_far := add(s, "重甲", s.hero + Vector2(200, 0), 999.0)
	s.attack(0.01)
	check(hammer_hit.hp < 999.0 and hammer_hit.freeze > 0.0 and hammer_far.hp == 999.0 and hammer_far.freeze == 0.0, "震地錘打身邊的怪, 讓牠停住")
	s = fresh()
	s.weapons = {"旋風": 1}
	var wind_mid := s.hero + Vector2(200, 0)
	var wind_pack: Array = []
	for i in 4:
		wind_pack.append(add(s, "重甲", wind_mid + Vector2(0, 20 * i), 999.0))
	var wind_edge := add(s, "重甲", wind_mid + Vector2(90, 30), 999.0)
	var wind_gap := wind_edge.pos.distance_to(wind_mid)
	s.attack(0.01)
	for i in 3:
		s.step(0.02, Vector2.ZERO)
	check(wind_edge.hp < 999.0 and wind_edge.pos.distance_to(wind_mid) < wind_gap, "旋風颳在怪最密集的地方, 把旁邊的怪往中間捲")
	s = fresh()
	s.weapons = {"旋風": 1}
	for i in 4:
		add(s, "爬行者", s.hero + Vector2(200, 20 * i), 999.0)
	var wind_elite := add(s, "重甲", s.hero + Vector2(-250, 0), 999.0)
	wind_elite.elite = true
	s.attack(0.01)
	check(wind_elite.hp < 999.0, "旋風: 附近有精英 (會掉寶箱的怪) 就颳在牠身上, 不會一直打不到")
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
	s.evolved = {"長矛": true}
	add(s, "爬行者", s.hero + Vector2(100, 0), 1.0)
	add(s, "爬行者", s.hero + slant, 1.0)
	s.attack(0.01)
	check(s.enemies.is_empty(), "三叉戟朝三個方向刺")
	s = fresh()
	s.weapons = {"飛刀": D.WEAPON_MAX_LV}
	s.evolved = {"飛刀": true}
	for i in 5:
		add(s, "爬行者", s.hero + Vector2(60 + i * 20, 0), 1.0)
	s.attack(0.01)
	check(s.enemies.is_empty() and s.weapon_cd["飛刀"] == D.ULT["飛刀"][0], "千刃一次射 5 把")
	s = fresh()
	s.weapons = {"落雷": D.WEAPON_MAX_LV}
	s.evolved = {"落雷": true}
	add(s, "重甲", s.hero + Vector2(200, 0), 999.0)
	add(s, "爬行者", s.hero + Vector2(230, 0), 1.0)
	s.attack(0.01)
	check(s.enemies.size() == 1 and not s.bursts.is_empty(), "雷暴落點爆開打到旁邊的怪")
	check(s.shots[0].size() == 3 and s.shots[0][2] == "落雷+" and s.bursts[0][4] == "落雷+", "事件帶著是哪把武器打的 (進化多一個 +), 給畫面挑特效")
	check(s.deaths.size() == s.pops.size() and s.deaths[0][1] == "爬行者" and s.deaths[0][2] == false, "死亡事件帶著怪的種類和是不是精英")
	s = fresh()
	s.weapons = {"火環": D.WEAPON_MAX_LV}
	s.evolved = {"火環": true}
	s.attack(0.01)
	check(s.weapon_cd["火環"] == D.ULT["火環"][0], "烈焰環照大招的冷卻")
	# 大招和小招 (D-082 提議中): 進化後放得比小招慢、每一下比小招痛, 一樣的時間打出的傷害差不多
	for w: String in D.EVOLVE_WITH:
		if w == "旋斧":  # 一直繞著人轉, 沒有「放一次」
			continue
		var rest := []
		var sting := []
		for big in [false, true]:
			s = fresh()
			s.weapons = {w: D.WEAPON_MAX_LV}
			if big:
				s.evolved = {w: true}
			s.hero = s.beast + Vector2(60, 0)
			add(s, "重甲", s.hero + Vector2(50, 0), 9999.0)
			s.attack(0.01)
			rest.append(s.weapon_cd[w])
			sting.append(preload("res://logic/weapons.gd").power_of(s, w))
		check(rest[1] > rest[0] and sting[1] >= sting[0] * 2.0, "%s 的大招放得比較慢 (%.1f → %.1f 秒)、每下至少兩倍痛" % [w, rest[0], rest[1]])
	s = fresh()
	s.weapons = {"旋斧": D.WEAPON_MAX_LV - 1}
	var axe_before := s.axe_reach()
	s.weapons["旋斧"] = D.WEAPON_MAX_LV
	check(is_equal_approx(s.axe_reach(), axe_before + 8.0), "滿級但還沒進化不會變成風暴斧")
	s.evolved = {"旋斧": true}
	check(s.axe_reach() > axe_before + 20.0, "風暴斧轉得更遠")

	# 分裂者、自爆蟲、治療者
	s = fresh()
	s.weapons = {}
	var splitter := add(s, "分裂者", s.hero + Vector2(300, 0), 1.0)
	s.hurt(splitter, 5.0)
	check(s.enemies.size() == 2 and s.enemies.all(func(x: Sim.Enemy) -> bool: return x.kind == "爬行者"), "分裂者死掉裂成兩隻")
	# 竊食蟲、爆囊蟲、鐵殼蟲
	s = fresh()
	s.weapons = {}
	s.night = true
	s.wave_cd = 99.0
	s.fill_cd = 99.0
	s.hero = s.beast + Vector2(0, 900)  # 離巨獸遠: 身上的養分不會自己存進去
	s.carried = 8
	var thief := add(s, "竊食蟲", s.hero + Vector2(10, 0), 999.0)
	s.step(0.05, Vector2.ZERO)
	check(thief.loot == D.THIEF_TAKE and s.carried == 8 - D.THIEF_TAKE, "竊食蟲摸到英雄就偷走身上的養分")
	var gap_before := thief.pos.distance_to(s.hero)
	for i in 5:
		s.step(0.05, Vector2.ZERO)
	check(thief.pos.distance_to(s.hero) > gap_before, "偷到之後往外逃")
	var orbs_before := s.orbs.size()
	s.hurt(thief, 9999.0)
	check(s.orbs.size() == orbs_before + D.THIEF_TAKE, "打死竊食蟲, 偷走的養分掉回地上")
	s = fresh()
	s.weapons = {}
	var pod := add(s, "爆囊蟲", s.hero + Vector2(300, 0), 1.0)
	s.hurt(pod, 5.0)
	check(s.bolts.size() == D.POD_BOLTS, "爆囊蟲死掉向四周噴酸液")
	s = fresh()
	var shell := add(s, "鐵殼蟲", s.hero + Vector2(300, 0), 100.0)
	s.hurt(shell, 4.0)
	check(shell.hp == 99.0, "鐵殼蟲: 小傷害只扣 1")
	s.hurt(shell, 30.0)
	check(shell.hp == 99.0 - (30.0 - D.SHELL_ARMOR), "鐵殼蟲: 大傷害照扣, 只少 %d" % D.SHELL_ARMOR)
	s = fresh()
	s.night = true
	s.weapons = {}
	s.wave_cd = 99.0  # 不要生新的一波
	s.fill_cd = 99.0  # 也不要補怪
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

	# 黑潮沼澤: 泥沼讓英雄和怪變慢, 飛蝠不受影響
	s = fresh()
	s.step(0.01, Vector2.ZERO)
	check(s.mud.is_empty(), "王國平原沒有泥沼")
	check(Terrain.wet(s, Vector2(D.RIVER_AT, s.beast.y + 300.0)) and not Terrain.wet(s, Vector2(D.RIVER_AT + D.RIVER_HALF + 100.0, s.beast.y + 2000.0)), "王國平原: 河上算水, 河外遠處不算")
	check(Terrain.wet(s, Vector2(D.RIVER_AT + 250.0, s.beast.y + 700.0), 0.0) and not Terrain.wet(s, Vector2(D.RIVER_AT + 250.0, s.beast.y + 150.0), 0.0), "王國平原: 車邊的乾地不算水, 跳得下車")
	var art := func(file: String) -> Image: return Image.load_from_file(ProjectSettings.globalize_path("res://assets/field/%s.png" % file))
	for i in D.LAKE_SIZES.size():
		check(Vector2(art.call("plains_lake_%d" % i).get_size()) == D.LAKE_SIZES[i], "湖 %d 的圖和 LAKE_SIZES 一樣大 (不然樹會長在水裡)" % i)
	for i in 3:
		var river: Image = art.call("plains_river_%d" % i)
		var out := 0
		for y in range(river.get_height() / 2 - int(D.RIVER_ROAD.y), river.get_height() / 2 + int(D.RIVER_ROAD.y), 2):
			for x in range(0, river.get_width(), 2):
				out += int(absf(x + 1 - river.get_width() / 2.0) > D.RIVER_ROAD.x and river.get_pixel(x, y).a > 0.5)
		check(river.get_width() == D.RIVER_HALF * 2.0 and out == 0, "河 %d 的圖: 寬度和 RIVER_HALF 一樣, 路附近的水沒有超出 RIVER_ROAD (超出 %d 格)" % [i, out])
	for i in 400:
		Gather.spawn_crystals(s, i * 200.0, i * 200.0 + 200.0)
	check(s.crystals.all(func(c: Dictionary) -> bool: return not c.has("kind") or not Terrain.wet(s, c.pos)), "可以砍的樹、敲的石頭不長在河、湖上")
	var tree := s.hero + Vector2(20, 0)
	s.woods[Vector2i(tree)] = tree
	var wood0 := s.wood
	for i in 60:
		Gather.gather(s, 0.1)
	check(s.cut.get(Vector2i(tree), 1.0) <= 0.0 and s.wood == wood0 + D.TREE_WOOD, "森林的樹走過去就會砍倒, 給木頭, 留樹樁")
	# D-089 提議中: 巨獸擋人, 從梯子爬到背上
	var ride := fresh()
	ride.crystals.clear()
	ride.hero = ride.beast + Vector2(Deck.LADDER + 60, 200)
	for i in 80:
		HeroRules.move(ride, 0.02, Vector2.UP)
	check(not Deck.on_beast(ride.hero + Deck.FEET - ride.beast) and ride.hero.y > ride.beast.y + 90, "巨獸擋人, 不能從身體穿過去")
	ride.hero = ride.beast + Vector2(Deck.LADDER + 20, 200)
	for i in 200:
		HeroRules.move(ride, 0.02, Vector2.UP)
		if Deck.SADDLE.has_point(ride.hero + Deck.FEET - ride.beast):
			break
	check(Deck.SADDLE.has_point(ride.hero + Deck.FEET - ride.beast) and Deck.height(ride) > 1.5 and Deck.out_of_reach(ride, ride.hero, "爬行者"), "從梯子爬得到巨獸背上, 比甲板高, 地上的怪搆不到")
	ride.night = true
	ride.day = D.CLIMB_FROM_DAY
	check(load("res://logic/climb.gd").riders(ride).is_empty(), "人在巨獸背上時, 怪不會爬戰車的樓梯來找他")
	var spot := ride.hero - ride.beast
	ride.beast.x += 5.0
	ride.ride = 5.0
	HeroRules.move(ride, 0.02, Vector2.ZERO)
	check((ride.hero - ride.beast).distance_to(spot) < 0.01, "站在巨獸背上跟著走")
	ride.ride = 0.0
	for i in 200:
		HeroRules.move(ride, 0.02, Vector2.RIGHT)
	check(ride.air <= 0.0 and Deck.can_stand(ride, ride.hero + Deck.FEET - ride.beast) and Deck.height(ride) == 0.0, "在巨獸背上一直往外推會跳下去, 落在走得到的地方")
	# D-064 提議中: 碰撞
	var Collide = load("res://logic/collide.gd")
	var col := fresh()
	col.woods.clear()
	var col_trunk := col.beast + Vector2(0, 400)  # 離戰車遠一點
	col.woods[Vector2i(col_trunk)] = col_trunk
	col.hero = col_trunk - Deck.FEET + Vector2(-30, 3)
	for i in 4:
		HeroRules.move(col, 0.05, Vector2.RIGHT)
	var col_feet: Vector2 = col.hero + Deck.FEET
	check(col_feet.distance_to(col_trunk) >= Collide.FOOT_R + Collide.TRUNK_R - 0.01 and col_feet.y > col_trunk.y + 3, "英雄的腳撞到樹幹被擋住, 往旁邊滑開")
	check(col.hero.distance_to(col_trunk) < 46, "被樹擋住時還在砍樹的距離內")
	col.cut[Vector2i(col_trunk)] = 0.0
	col.hero = col_trunk - Deck.FEET + Vector2(-10, 0)
	HeroRules.move(col, 0.01, Vector2.ZERO)
	check(col.hero == col_trunk - Deck.FEET + Vector2(-10, 0), "砍倒的樹樁不擋路")
	col.woods.clear()
	col.crystals = [{"pos": col_trunk, "hp": 9.0, "kind": "樹"}, {"pos": col_trunk + Vector2(200, 0), "hp": 9.0}]
	col.hero = col_trunk + Collide.LONE - Deck.FEET + Vector2(-5, 0)
	HeroRules.move(col, 0.01, Vector2.ZERO)
	check(col.hero.x < col_trunk.x - Collide.REACH + 0.1 and col.hero.distance_to(col_trunk) < 46, "路邊單獨的樹也擋人, 擋住時還砍得到")
	col.hero = col_trunk + Vector2(200, 0)
	HeroRules.move(col, 0.01, Vector2.ZERO)
	check(col.hero == col_trunk + Vector2(200, 0), "晶簇不擋人")
	col.crystals = [{"pos": col_trunk, "hp": 9.0, "kind": "石"}]  # D-089 提議中
	for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		col.hero = col_trunk - way * 60.0
		for i in 9:
			HeroRules.move(col, 0.02, way)
		check((col.hero + Deck.FEET).distance_to(col_trunk + Collide.ROCK) >= Collide.FOOT_R + Collide.ROCK_R - 0.01 and col.hero.distance_to(col_trunk) < 46, "大石頭擋人, 從 %s 走過去擋住時還敲得到" % way)
	col.crystals.clear()
	col.walls = {"岩壁": Rect2(col_trunk, Vector2(200, 80))}
	col.hero = col_trunk + Vector2(100, 120) - Deck.FEET
	for i in 40:
		HeroRules.move(col, 0.02, Vector2(0.3, -1).normalized())
	col_feet = col.hero + Deck.FEET
	check(absf(col_feet.y - (col_trunk.y + 80 + Collide.FOOT_R)) < 0.5 and col_feet.x > col_trunk.x + 110, "岩壁擋人, 斜著走會貼著牆滑過去")
	col.walls["旁邊"] = Rect2(col_trunk + Vector2(190, 80), Vector2(60, 200))
	for i in 200:
		HeroRules.move(col, 0.02, Vector2(1, -1).normalized())
	check(not Collide.walled(col, col.hero + Deck.FEET), "走進兩面牆的夾角不會被推進牆裡")
	col.chests.assign([col_trunk + Vector2(100, 70)])
	Collide.free_loot(col)
	check(col.chests[0].y >= col_trunk.y + 80, "掉在岩壁裡的寶箱移到牆邊")
	col.chests.clear()
	s.map = "黑潮沼澤"
	s.step(0.01, Vector2.ZERO)
	check(s.mud.size() > 5 and s.mud.all(func(m: Vector2) -> bool: return absf(m.y - s.beast.y) > D.MUD_REACH), "黑潮沼澤沿路長出泥沼, 不壓在巨獸的路上")
	s.weapons = {}
	s.hero = s.mud[2]
	var mud_from := s.hero
	s.step(0.1, Vector2.RIGHT)
	check(is_equal_approx(s.hero.x - mud_from.x, s.hero_speed * D.MUD_SLOW * 0.1), "英雄在泥沼裡變慢")
	check(Terrain.slow_at(s, s.mud[2]) == D.MUD_SLOW and Terrain.slow_at(s, s.beast) == 1.0, "泥沼外不會變慢")
	check(Meta.has_map({"wins": 0}, D.MAP) and not Meta.has_map({"wins": 0}, "黑潮沼澤") and Meta.has_map({"wins": 1}, "黑潮沼澤"), "黑潮沼澤要先過關一次")
	# 灰燼荒原: 火裂縫定時噴火, 站在上面的英雄和怪受傷
	s = fresh()
	s.map = "灰燼荒原"
	s.weapons = {}
	s.step(0.01, Vector2.ZERO)
	check(s.vents.size() > 3 and s.mud.is_empty() and s.vents.all(func(v: Vector2) -> bool: return absf(v.y - s.beast.y) > D.VENT_REACH + 100.0), "灰燼荒原沿路長出火裂縫, 沒有泥沼, 不壓在路上")
	s.hero = s.vents[1]
	var on_fire := add(s, "重甲", s.vents[2], 999.0)  # 站另一個裂縫: 不會咬到英雄
	var vent_hp0 := s.hero_hp
	s.vent_clock = 0.0
	s.step(0.1, Vector2.ZERO)
	check(Terrain.vent_state(s) == "idle" and s.hero_hp == vent_hp0 and on_fire.hp == 999.0, "還沒噴的時候不會受傷")
	s.vent_clock = D.VENT_EVERY - D.VENT_ON + 0.05
	s.step(0.1, Vector2.ZERO)
	check(Terrain.vent_state(s) == "on" and s.hero_hp < vent_hp0 and on_fire.hp < 999.0, "噴火時站在裂縫上的英雄和怪都受傷")

	# 飛蝠、鑽地蟲、攻城蟲	s = fresh()
	s.night = true
	s.weapons = {}
	s.wave_cd = 99.0
	s.fill_cd = 99.0
	s.hero = s.beast + Vector2(0, 600)
	var bat := add(s, "飛蝠", s.hero + Vector2(300, 0))
	var bat_was := bat.pos.distance_to(s.hero)
	for i in 10:
		s.step(0.05, Vector2.ZERO)
	check(bat.pos.distance_to(s.hero) < bat_was - 30.0, "飛蝠在遠一點的地方也會追英雄")
	s = fresh()
	s.night = true
	s.weapons = {}
	s.wave_cd = 99.0
	s.fill_cd = 99.0
	var digger := add(s, "鑽地蟲", s.beast + Vector2(700, 0), 999.0)
	load("res://logic/enemies.gd").apply_slow(digger, 5.0, 0.2)
	s.hurt(digger, 1.0, digger.pos + Vector2(-10, 0))
	var dig_was := digger.pos.x
	s.step(0.1, Vector2.ZERO)
	check(dig_was - digger.pos.x > D.BURROW_SPEED * 0.1 * 0.9 and digger.slow == 0.0, "鑽地蟲在地下跑得快、不會被減速和擊退")
	digger.pos = s.beast + Vector2(150, 0)
	s.hurt(digger, 1.0, digger.pos + Vector2(-10, 0))
	check(digger.kb != Vector2.ZERO, "鑽地蟲鑽出地面後會被擊退")
	s = fresh()
	s.night = true
	s.weapons = {}
	s.wave_cd = 99.0
	s.fill_cd = 99.0
	var front := add(s, "鑽地蟲", s.beast + Vector2(700, 0), 999.0)
	var hp_was := s.beast_hp
	for i in 600:
		s.step(1.0 / 60.0, Vector2.ZERO)
		if s.beast_hp < hp_was:
			break
	check(s.beast_hp < hp_was and not load("res://logic/enemies.gd").burrowed(s, front), "鑽地蟲從車頭方向來, 咬到巨獸時已經鑽出地面 (不會躲在地下咬)")
	# 怪不生在玩家的畫面裡: 英雄跑到離巨獸很遠的地方, 白天和夜晚生出來的怪都不在他身邊
	for dark in [false, true]:
		s = fresh()
		s.weapons = {}
		s.night = dark
		s.hero = s.beast + Vector2(520, -260)
		s.wave_cd = 0.0
		s.spawn_cd = 0.0
		s.fill_cd = 0.0
		var had := s.enemies.size()
		load("res://logic/enemies.gd").spawn(s, 0.1)
		var close := 0
		for born in s.enemies:
			if absf(born.pos.x - s.hero.x) < 640 and absf(born.pos.y - s.hero.y) < 400:
				close += 1
		check(s.enemies.size() > had and close == 0, "怪不會生在玩家的畫面裡 (%s)" % ("夜晚" if dark else "白天"))
	s = fresh()
	var off_screen := s.beast + Vector2(0, -900)
	check(load("res://logic/enemies.gd").unseen(s, off_screen) == off_screen, "本來就在畫面外的位置不會被動到")
	s.sight = Vector2(1006, 450)  # 21:9 的螢幕 (D-078 提議中)
	var wide: Vector2 = load("res://logic/enemies.gd").unseen(s, s.beast + Vector2(700, 0))
	check(absf(wide.x - s.hero.lerp(s.beast, D.CAM_LEAN).x) >= 1006.0, "寬螢幕: 怪推到那個螢幕看不到的地方")
	s.sight = Vector2.ZERO
	s = fresh()
	s.night = true
	s.weapons = {}
	s.wave_cd = 99.0
	s.fill_cd = 99.0
	var siege := add(s, "攻城蟲", s.beast + Vector2(200, 0), 999.0)
	siege.cd = 0.0
	var siege_was := s.beast_hp
	var siege_at := siege.pos
	s.step(0.05, Vector2.ZERO)
	check(s.beast_hp < siege_was and siege.pos == siege_at, "攻城蟲停在遠處丟石頭砸巨獸")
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
	check(Pad.pick(JOY_BUTTON_A) == 0 and Pad.pick(JOY_BUTTON_X) == 2 and Pad.pick(JOY_BUTTON_Y) == -1 and Pad.pick(JOY_BUTTON_LEFT_SHOULDER) == Pad.NO_PICK, "多人升級: 手把 A B X 選、Y 重抽, 其他鍵不選")
	for tower: String in Pad.BUILD.values():
		check(D.TOWERS.has(tower), "手把蓋的塔存在: " + tower)
	check(Pad.BUILD.size() == D.TOWERS.size(), "每種塔都有手把按鈕")
	check(Pad.towers(Pad.DEFAULT_KEYS) == Pad.BUILD, "手把預設的蓋塔鈕和原本的一樣")
	var pk := Pad.DEFAULT_KEYS.duplicate()
	Pad.bind(pk, "箭塔", JOY_BUTTON_RIGHT_SHOULDER)
	check(pk.箭塔 == JOY_BUTTON_RIGHT_SHOULDER and pk.修補塔 == JOY_BUTTON_A, "手把改鈕: 選的鈕別的塔在用時兩個互換")
	check(Pad.action(JOY_BUTTON_RIGHT_SHOULDER, "play", Pad.towers(pk)) == "build:箭塔" and Pad.action(JOY_BUTTON_A, "play", Pad.towers(pk)) == "build:修補塔", "手把改鈕後戰鬥中照新的鈕蓋塔")
	check(Pad.clean(null) == Pad.DEFAULT_KEYS and Pad.clean({"箭塔": JOY_BUTTON_START, "砲塔": "A"}) == Pad.DEFAULT_KEYS, "存檔裡的手把鈕不能用 (Start、型別不對): 用預設")
	check(Pad.clean({"箭塔": JOY_BUTTON_B}).箭塔 == JOY_BUTTON_A, "存檔裡兩種塔搶同一顆鈕: 都用預設")
	check(Pad.clean({"箭塔": JOY_BUTTON_LEFT_STICK}).箭塔 == JOY_BUTTON_LEFT_STICK, "存檔裡改過的手把鈕讀得回來")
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
	check(s.guard > 0.0, "復活後有一小段時間不會受傷")
	HeroRules.hurt(s, 50.0)
	check(s.hero_hp == s.hero_max, "復活後馬上被咬不扣血")
	s.step(D.REVIVE_GUARD, Vector2.ZERO)
	HeroRules.hurt(s, 50.0)
	check(s.guard == 0.0 and s.hero_hp < s.hero_max, "無敵時間過了照常受傷")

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

	# 過關後的幾秒 (D-091 提議中): 怪化成灰, 可以走動, 走完才進結算; 頭目的屍體擋路
	check(s.outro == D.OUTRO and s.enemies.is_empty() and not s.night, "過關: 天亮, 怪都不見")
	var spot0 := s.hero
	var purse := [s.kills, s.wood, s.beast_hp]
	s.hero = s.beast + Vector2(-300, 260)
	spot0 = s.hero
	for i in roundi(D.OUTRO / 0.1) + 2:
		s.step(0.1, Vector2.DOWN)
	check(s.outro == 0.0 and s.paused() and s.hero.y > spot0.y + 100.0 and purse == [s.kills, s.wood, s.beast_hp], "過關: 還能走幾秒, 不再有收入或損失, 然後停下來")
	s = fresh()
	s.crystals = []
	var lying := add(s, D.BOSS, s.beast + Vector2(-500, 300), 1.0)
	s.hurt(lying, 99.0)
	check(s.bodies.size() == 1 and s.bodies[0].size.x > 60.0, "頭目倒下: 屍體留在地上")
	s.gems = []  # 掉的經驗會讓英雄升級、寶箱會打開, 遊戲停下來就量不到
	s.chests = []
	s.weapons = {}
	s.hero = Vector2(s.bodies[0].get_center().x, s.bodies[0].position.y - 60.0)
	for i in 20:
		s.step(0.05, Vector2.DOWN)
	check(s.hero.y + 16.0 <= s.bodies[0].position.y, "頭目倒下: 走不過屍體")
	check(not s.paused() and s.hero.y + 16.0 > s.bodies[0].position.y - 12.0, "頭目倒下: 真的走到屍體旁邊才被擋住")
	s.reset(1)
	check(s.bodies.is_empty() and s.outro == 0.0, "重開一局: 屍體和過關的倒數清掉")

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
	var mage := Sim.new()
	mage.reset(1, {}, false, 0, [], "術士")
	check(mage.weapons == {"落雷": 2}, "術士起始的落雷是 2 級 (其他英雄的起始武器是 1 級)")
	check(s.weapons["旋斧"] == 1, "鬥士的起始武器是 1 級")
	var engineer := Sim.new()
	engineer.reset(1, {}, false, 0, [], "工兵")
	check(engineer.weapons == {"十字弩": 1} and engineer.passives == {"築塔": 1} and is_equal_approx(engineer.tower_power, D.TOWER_PASSIVE), "工兵開局就有十字弩和 1 級築塔")
	var crew := Sim.new()
	crew.reset(1, {}, false, 0, [], "獵人")
	crew.add_mates(3)
	check(crew.mates[2].hero_kind == "工兵" and crew.mates[2].passives == {"築塔": 1} and crew.passives.is_empty() and is_equal_approx(crew.tower_power, D.TOWER_PASSIVE), "四人時 4P 是工兵, 築塔只算在 4P 身上")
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
	check(Meta.has_difficulty({"wins": 0}, "簡單") and not Meta.has_difficulty({"wins": 3, "cleared": ["普通"]}, "惡夢") and Meta.has_difficulty({"wins": 3, "cleared": ["困難"]}, "惡夢"), "簡單一開始就能選, 惡夢要先在困難過關")
	check(not Meta.has_difficulty({"wins": 9, "cleared": ["困難"]}, "煉獄") and Meta.has_difficulty({"wins": 9, "cleared": ["惡夢"]}, "煉獄"), "煉獄要先在惡夢過關")
	var Levelup = load("res://logic/levelup.gd")
	var pas := fresh()
	pas.stored = 99
	pas.hero = pas.slot_pos(0)
	pas.build("箭塔")
	var foe := add(pas, "重甲", pas.slot_pos(0) + Vector2(60, 0), 9999.0)
	load("res://logic/towers.gd").run(pas, 0.01)
	var base_hit := 9999.0 - foe.hp
	Levelup.add_passive(pas, "築塔")
	Levelup.add_passive(pas, "築塔")
	pas.towers[0].cd = 0.0
	foe.hp = 9999.0
	load("res://logic/towers.gd").run(pas, 0.01)
	check(base_hit > 0.0 and is_equal_approx(9999.0 - foe.hp, base_hit * (1.0 + 2.0 * D.TOWER_PASSIVE)), "被動「築塔」每級塔的傷害 +8%")
	Levelup.add_passive(pas, "守護")
	check(pas.beast_max == D.BEAST_HP + D.GUARD_PASSIVE and pas.beast_hp == D.BEAST_HP + D.GUARD_PASSIVE, "被動「守護」巨獸血量上限 +60")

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
	check(Meta.boss_kind({"runs": D.BOSS_EVERY - 1}) == D.BOSS and Meta.boss_kind({"runs": 2 * D.BOSS_EVERY - 1}) == D.BOSSES[1] and Meta.boss_kind({"runs": 4 * D.BOSS_EVERY - 1}) == D.BOSS, "頭目局輪流遇到不同頭目, 輪完再從頭")
	var brood_s := fresh()
	brood_s.night = true
	brood_s.weapons = {}
	brood_s.wave_cd = 99.0
	brood_s.fill_cd = 99.0
	var brood := add(brood_s, "深淵母巢", brood_s.beast + Vector2(600, 0))
	brood.cd = 0.0
	brood_s.step(0.05, Vector2.ZERO)
	check(brood_s.boss() == brood and brood_s.enemies.filter(func(x: Sim.Enemy) -> bool: return x.kind == "爬行者").size() == D.BROOD_COUNT, "深淵母巢是頭目, 會生出一圈爬行者")
	var queen_s := fresh()
	queen_s.night = true
	queen_s.weapons = {}
	queen_s.wave_cd = 99.0
	queen_s.fill_cd = 99.0
	var queen := add(queen_s, "酸霧女王", queen_s.beast + Vector2(600, 0))
	queen.cd = 0.0
	queen_s.step(0.05, Vector2.ZERO)
	check(queen_s.bolts.size() == D.RING_BOLTS and queen.kb == Vector2.ZERO, "酸霧女王向四周放一圈酸液")
	crown_tests()
	s = Sim.new()
	s.reset(1234, {}, true)
	s.day = D.NIGHTS_TO_WIN
	s.clock = 0.0
	s.rest = 0.001  # 跳過入夜前的備戰 (D-038), 下一步直接入夜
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
		if not s.loot.is_empty():
			s.take_loot()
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
	# 身上的武器、它進化要配的被動比較容易抽到 (D-074 提議中)
	s = fresh()
	s.weapons = {"飛刀": 1}
	s.passives = {}
	var pair: String = D.EVOLVE_WITH["飛刀"]
	check(Levelup.weight(s, "飛刀") == D.PICK_OWNED and Levelup.weight(s, pair) == D.PICK_PAIR and Levelup.weight(s, "旋斧") == 1, "升級權重: 身上的武器、配對的被動比較重")
	var seen_n := {}
	for i in 600:
		Levelup.roll(s)
		check(s.picks.size() == 3 and s.picks[0] != s.picks[1] and s.picks[1] != s.picks[2] and s.picks[0] != s.picks[2], "三個選項不重複") if i < 5 else null
		for id in s.picks:
			seen_n[id] = seen_n.get(id, 0) + 1
	check(seen_n.get(pair, 0) > seen_n.get("旋斧", 0) * 2 and seen_n.get("飛刀", 0) > seen_n.get("旋斧", 0) * 1.8, "抽 600 次: 配對被動 %d、身上武器 %d、其他武器 %d" % [seen_n.get(pair, 0), seen_n.get("飛刀", 0), seen_n.get("旋斧", 0)])
	s.passives[pair] = 1
	check(Levelup.weight(s, pair) == 1, "配對的被動拿到以後就和其他的一樣")
	# 重抽出來還是同一組時不扣次數: 能選的只剩 3 個以下
	s = fresh()
	s.weapons = {}
	var passive_names: Array = D.PASSIVES.keys()
	for w in D.WEAPONS.keys().slice(0, s.weapon_slots):
		s.weapons[w] = D.WEAPON_MAX_LV
	s.passives = {}
	for p in passive_names.slice(0, D.PASSIVE_SLOTS):
		s.passives[p] = D.PASSIVE_MAX_LV
	s.passives[passive_names[0]] = 1  # 只剩這一個沒滿
	Levelup.roll(s)
	var same := s.picks.duplicate()
	check(Levelup.pool(s).size() == 1 and not Levelup.can_reroll(s) and not s.reroll() and s.rerolls == D.REROLLS and s.picks == same, "能選的只剩 1 個時重抽出來一樣, 不扣次數 (選項 %s, 剩 %d 次)" % [s.picks, s.rerolls])
	s.passives[passive_names[1]] = 1
	s.passives[passive_names[2]] = 1
	Levelup.roll(s)
	check(Levelup.pool(s).size() == 3 and not s.reroll() and s.rerolls == D.REROLLS, "能選的剛好 3 個時重抽只是換順序, 不扣次數")
	s.passives[passive_names[3]] = 1
	Levelup.roll(s)
	check(Levelup.pool(s).size() == 4 and s.reroll() and s.rerolls == D.REROLLS - 1, "能選的有 4 個就可以重抽")
	# 還沒解鎖的武器不出現在選項; 但已經在身上的 (工兵的十字弩) 照常能升級
	var locked_all: Array = D.UNLOCKS.keys()
	check(locked_all.has("十字弩"), "十字弩要在鐵匠鋪解鎖 (下面的檢查靠這個)")
	s = Sim.new()
	s.reset(7, {}, false, 0, locked_all, "工兵")
	check(Levelup.pool(s).has("十字弩"), "工兵沒解鎖十字弩, 身上那把還是能升級")
	check(locked_all.all(func(w: String) -> bool: return w == "十字弩" or not Levelup.pool(s).has(w)), "其他沒解鎖的武器不出現在選項")
	s.weapons["十字弩"] = D.WEAPON_MAX_LV
	check(not Levelup.pool(s).has("十字弩"), "十字弩滿級後不再出現")
	# 最後一晚天亮的那一步已經過關, 同一步戰車被咬到 0 不改判成輸
	s = fresh()
	s.weapons = {}
	s.day = D.NIGHTS_TO_WIN
	s.night = true
	s.clock = 0.001
	s.beast_hp = 0.5
	for i in 6:
		add(s, "重甲", s.beast + Vector2(0, -60))
	s.step(0.1, Vector2.ZERO)
	check(s.state == "won", "最後一晚天亮的那一步戰車剛好被咬到 0: 算過關 (%s, 戰車 %.1f)" % [s.state, s.beast_hp])
	s = fresh()
	s.beast_hp = 0.0
	s.step(0.1, Vector2.ZERO)
	check(s.state == "lost", "戰車沒血照常算輸")
	# 開新局: 上一局的受傷閃爍、畫面震動不留下來
	s.quake = 9.0
	s.hero_hit = 0.2
	s.mate_moves[0] = Vector2.RIGHT
	s.reset(1234)
	check(s.quake == 0.0 and s.hero_hit == 0.0 and s.mate_moves[0] == Vector2.ZERO, "開新局時畫面震動、受傷閃爍、隊友的移動都歸零")
	# 開局那一段的樹和石頭照這局的地圖長: 平原的湖不能擋到沼澤的
	var lost_plain := 0
	var lost_swamp := 0
	for seed_value in range(1, 121):
		var plain := Sim.new()
		plain.reset(seed_value)
		var swamp := Sim.new()
		swamp.reset(seed_value, {}, false, 0, [], "獵人", "普通", "黑潮沼澤")
		check(swamp.map == "黑潮沼澤", "reset 可以指定地圖")
		var all := Sim.new()  # 對照: 完全不看水
		all.reset(seed_value, {}, false, 0, [], "獵人", "普通", "灰燼荒原")
		lost_plain += all.crystals.size() - plain.crystals.size()
		lost_swamp += all.crystals.size() - swamp.crystals.size()
	check(lost_plain > 0 and lost_swamp == 0, "平原的河、湖會擋掉開局的樹和石頭 (%d 個), 沼澤不會被平原的湖擋掉 (%d 個)" % [lost_plain, lost_swamp])

	# 天亮時, 夜裡留在地上的經驗寶石會飛回英雄身上
	s = fresh()
	s.night = true
	s.clock = 0.01
	s.gems = [s.hero + Vector2(600, 0), s.hero + Vector2(-500, 300)]
	var xp_before := s.xp + s.level * 1000
	for i in 80:  # 4 秒
		s.step(0.05, Vector2.ZERO)
		if not s.loot.is_empty():
			s.take_loot()
		if not s.picks.is_empty():
			s.pick(0)
	check(s.gems.is_empty() and s.xp + s.level * 1000 > xp_before, "天亮時遠處的經驗寶石會飛回英雄（剩 %d 顆）" % s.gems.size())
	# 打碎晶簇也會掉經驗
	s = fresh()
	s.crystals = [{"pos": s.hero, "hp": 1.0}]
	Gather.gather(s, 0.1)
	check(s.gems.size() == D.CRYSTAL_XP and s.orbs.size() == D.CRYSTAL_VALUE, "打碎晶簇掉經驗和養分")

	# 被戰車甩在後面太遠的經驗和養分會清掉 (留著每一步都要掃一遍, 玩越久越卡); 附近的留著
	s = fresh()
	s.gems = [s.beast + Vector2(-5000, 0), s.beast + Vector2(-500, 300)]
	s.orbs = [s.beast + Vector2(-5000, 0), s.beast + Vector2(-500, -300)]
	Gather.collect(s, 0.05)
	check(s.gems.size() == 1 and s.orbs.size() == 1, "甩在後面太遠的經驗和養分清掉, 附近的留著 (經驗 %d, 養分 %d)" % [s.gems.size(), s.orbs.size()])

	# 簡單的機器人, 看一局能撐多久 (平衡參考, 不算測試失敗)
	for seed_value in [7, 8, 9, 10, 11, 12]:
		s = Sim.new()
		s.reset(seed_value)
		t = 0.0
		while s.state == "play" and t < 900.0:
			s.step(0.05, bot_move(s))
			if not s.loot.is_empty():
				s.take_loot()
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
				if not s.loot.is_empty():
					s.take_loot()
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
			if not s.loot.is_empty():
				s.take_loot()
			if not s.picks.is_empty():
				s.pick(0)
			s.clear_events()
			t += 0.05
		print("bot hard run %d: %s at %ds, day %d" % [seed_value, s.state, int(t), s.day])
	print("idle run: ", s.state, " at ", int(t), "s, day ", s.day, ", enemies ", s.enemies.size())

	# 被動有等級和欄位上限 (docs/設計/數值與循環.md §4 F1)
	s = fresh()
	s.picks = ["力量"]
	s.pick(0)
	s.picks = ["力量"]
	s.pick(0)
	check(s.passives.get("力量", 0) == 2 and is_equal_approx(s.power, 1.3), "被動選一次升一級, 效果累加")
	s.passives = {"力量": D.PASSIVE_MAX_LV, "腳程": 1, "磁力": 1, "護甲": 1}
	seen = {}
	for i in 40:
		Levelup.roll(s)
		for p in s.picks:
			seen[p] = true
	check(not seen.has("力量"), "滿級的被動不會再出現")
	check(not seen.has("急速") and not seen.has("回復") and seen.has("腳程"), "被動欄位滿了不會出現新的被動")
	check(not Levelup.can_take_passive(s, "急速") and Levelup.can_take_passive(s, "腳程"), "最多帶 %d 種被動: 滿了不能拿新的, 已有的還能升" % D.PASSIVE_SLOTS)

	# 沒東西可選時補烤肉和養分包
	s = fresh()
	s.weapons = {"飛刀": D.WEAPON_MAX_LV, "旋斧": D.WEAPON_MAX_LV, "落雷": D.WEAPON_MAX_LV, "火環": D.WEAPON_MAX_LV}
	s.passives = {"力量": D.PASSIVE_MAX_LV, "腳程": D.PASSIVE_MAX_LV, "磁力": D.PASSIVE_MAX_LV, "護甲": D.PASSIVE_MAX_LV}
	Levelup.roll(s)
	check(s.picks == ["烤肉", "養分包"], "武器和被動都滿了, 選項是烤肉和養分包")
	s.hero_hp = 10.0
	s.pick(0)
	check(is_equal_approx(s.hero_hp, 10.0 + D.SNACK_HEAL) and s.picks.is_empty(), "烤肉回血")
	s.picks = ["養分包"]
	s.pick(0)
	check(s.stored == D.SNACK_FOOD, "養分包加背上養分")
	s.passives["護甲"] = D.PASSIVE_MAX_LV - 1
	Levelup.roll(s)
	check(s.picks.size() == 3 and s.picks[0] == "護甲", "選項不夠 3 個時, 剩下的用烤肉和養分包補")

	# 進化 = 武器滿級 + 配對的被動 + 寶箱, 少一樣都不會進化
	var Weapons = load("res://logic/weapons.gd")
	var Chest = load("res://logic/chest.gd")
	s = fresh()
	s.weapons = {"飛刀": D.WEAPON_MAX_LV - 1}
	s.picks = ["飛刀"]
	s.pick(0)
	check(s.weapons["飛刀"] == D.WEAPON_MAX_LV and not Weapons.evolved(s, "飛刀"), "武器滿級不會自動進化")
	check(not Weapons.can_evolve(s, "飛刀"), "滿級但沒有配對的被動, 不能進化")
	Chest.open(s)
	check(s.evolved.is_empty(), "沒有配對的被動, 開寶箱也不進化")
	s.take_loot()
	s.picks = [D.EVOLVE_WITH["飛刀"]]
	s.pick(0)
	check(Weapons.can_evolve(s, "飛刀") and not Weapons.evolved(s, "飛刀"), "滿級加被動但沒開寶箱, 還沒進化")
	s.weapons["旋斧"] = D.WEAPON_MAX_LV - 1
	s.passives[D.EVOLVE_WITH["旋斧"]] = 1
	check(not Weapons.can_evolve(s, "旋斧"), "有被動但武器沒滿級, 不能進化")
	s.weapons["旋斧"] = D.WEAPON_MAX_LV
	s.chests.append(s.hero + Vector2(10, 0))
	s.step(0.01, Vector2.ZERO)
	check(s.chests.is_empty() and s.evolved.size() == 1, "走到寶箱旁打開; 一個寶箱只進化一把")
	check(s.loot.size() == 1 and s.loot[0].contains("進化成"), "開箱畫面顯示進化成什麼")
	clock = s.clock
	s.step(1.0, Vector2.ZERO)
	check(s.paused() and s.clock == clock, "開箱時暫停")
	s.take_loot()
	check(s.loot.is_empty() and not s.paused(), "收下後繼續")
	Chest.open(s)
	check(s.evolved.size() == 2 and Weapons.evolved(s, "飛刀") and Weapons.evolved(s, "旋斧"), "再開一個寶箱進化第二把")
	check(s.bursts.any(func(b: Array) -> bool: return b.size() > 4 and b[4] == "寶箱+"), "開寶箱進化: 光柱標成最亮的那種")
	s.take_loot()

	# 寶箱在沒東西可進化時升級身上已有的東西; 都滿了給養分
	for seed_value in [1, 2, 3, 4, 5, 6, 7, 8]:
		s = Sim.new()
		s.reset(seed_value)
		s.weapons = {"飛刀": 1}
		s.passives = {"力量": 1}
		Chest.open(s)
		var gained: int = s.weapons["飛刀"] - 1 + s.passives["力量"] - 1
		check(s.weapons.size() == 1 and s.passives.size() == 1 and (gained == 1 or gained == 3) and s.loot.size() == gained and s.evolved.is_empty(), "寶箱升級身上已有的武器或被動（種子 %d，升了 %d 級）" % [seed_value, gained])
	s = fresh()
	s.weapons = {"飛刀": 1, "旋斧": 1}
	s.passives = {"力量": 1}
	var chest_sizes := {}
	for i in 200:
		s.weapons = {"飛刀": 1, "旋斧": 1}
		s.passives = {"力量": 1}
		s.bursts.clear()
		Chest.open(s)
		chest_sizes[s.loot.size()] = true
		var beam: Array = s.bursts.filter(func(b: Array) -> bool: return b.size() > 4 and b[4] == "寶箱")
		check(beam.size() == 1 and beam[0][2] == (Chest.CHEST_GOLD if s.loot.size() == 3 else Chest.CHEST_BRONZE), "開寶箱的光柱: 開到 3 樣金色、1 樣銅色")
		s.take_loot()
	check(chest_sizes.has(1) and chest_sizes.has(3) and chest_sizes.size() == 2, "寶箱升 1 個, 偶爾一次升 3 個")
	s = fresh()
	s.weapons = {"飛刀": D.WEAPON_MAX_LV}
	s.passives = {"力量": D.PASSIVE_MAX_LV}
	Chest.open(s)
	check(s.loot_bones == D.CHEST_BONES and s.loot.size() == 1 and s.loot[0].contains("獸骨") and Meta.reward(s) >= D.CHEST_BONES, "都滿了寶箱給獸骨, 結算時算進去")
	s = fresh()
	s.down = 3.0
	s.chests.append(s.hero)
	s.step(0.01, Vector2.ZERO)
	check(s.chests.size() == 1 and s.loot.is_empty(), "英雄倒下時不會開寶箱")
	# 多人: 開到的每一行都標是誰的, 1P 的也標 (同一步兩人各開一箱時才分得出來); 單人不標
	s = fresh()
	s.add_mates(1)
	s.mates[0].hero = s.hero + Vector2(400, 0)
	s.chests.append(s.hero)
	s.chests.append(s.mates[0].hero)
	s.step(0.01, Vector2.ZERO)
	check(s.chests.is_empty() and s.loot.size() >= 2 and s.loot[0].begins_with("1P：") and s.loot[-1].begins_with("2P：") and s.loot.all(func(line: String) -> bool: return line.begins_with("1P：") or line.begins_with("2P：")), "2 人同一步各開一箱: 每一行都標 1P 或 2P (%s)" % [s.loot])
	s = fresh()
	s.chests.append(s.hero)
	s.step(0.01, Vector2.ZERO)
	check(s.loot.size() >= 1 and not s.loot.any(func(line: String) -> bool: return line.contains("P：")), "單人開箱不標是誰的 (%s)" % [s.loot])

	# 精英怪 (§4 F2)
	s = fresh()
	s.weapons = {}
	add(s, "重甲", s.hero + Vector2(300, 0))
	var plain: Sim.Enemy = s.enemies.back()
	s.add_elite("重甲", s.hero + Vector2(300, 100))
	var elite: Sim.Enemy = s.enemies.back()
	check(elite.elite and is_equal_approx(elite.max_hp, plain.max_hp * D.ELITE_HP) and elite.hp == elite.max_hp, "精英血量 ×%d" % int(D.ELITE_HP))
	s.hurt(plain, 1.0, s.hero)
	s.hurt(elite, 1.0, s.hero)
	check(plain.kb != Vector2.ZERO and elite.kb == Vector2.ZERO, "精英不會被擊退")
	s.gems = []
	var elite_at := elite.pos
	s.hurt(elite, elite.hp + 1.0)
	check(s.chests.size() == 1 and s.chests[0] == elite_at, "精英死掉在原地掉寶箱")
	check(s.gems.size() == D.ENEMIES["重甲"].xp + D.ELITE_XP, "精英多掉經驗")
	s.hurt(plain, plain.hp + 1.0)
	check(s.chests.size() == 1, "普通怪不掉寶箱")
	s = fresh()
	s.weapons = {}
	add(s, D.BOSS, s.hero + Vector2(300, 0), 1.0)
	s.hurt(s.enemies[0], 5.0)
	check(s.chests.size() == 1, "頭目死掉也掉寶箱")
	s = fresh()
	s.weapons = {}
	s.night = true
	s.hero = s.beast + Vector2(0, 2000)
	add(s, "重甲", s.beast + Vector2(50, 0))
	var beast_before := s.beast_hp
	load("res://logic/enemies.gd").move(s, 1.0)
	var plain_bite := beast_before - s.beast_hp
	s.enemies = []
	s.add_elite("重甲", s.beast + Vector2(50, 0))
	beast_before = s.beast_hp
	load("res://logic/enemies.gd").move(s, 1.0)
	check(is_equal_approx(beast_before - s.beast_hp, plain_bite * D.ELITE_HIT), "精英接觸傷害照 ELITE_HIT 的倍率")

	# 精英出現的時間: 每個夜晚過一半一隻; 第 2 天起白天一隻
	var elites := func(x: Sim) -> int: return x.enemies.filter(func(e: Sim.Enemy) -> bool: return e.elite).size()
	s = fresh()
	s.weapons = {}
	s.step(D.ELITE_DAY_AFTER + 1.0, Vector2.ZERO)
	check(elites.call(s) == 0, "第 1 天白天沒有精英")
	s.dusk()
	s.hero = s.beast + Vector2(0, 3000)
	s.step(1.0, Vector2.ZERO)
	check(elites.call(s) == 0, "夜晚還沒過一半沒有精英")
	s.clock = D.NIGHT_LEN / 2.0
	s.step(0.1, Vector2.ZERO)
	s.step(0.1, Vector2.ZERO)
	check(elites.call(s) == 1, "夜晚過一半來一隻精英, 只來一次")
	s.beast_hp = 99999.0
	s.dawn()
	check(elites.call(s) == 1, "天亮時沒打倒的精英留著")
	check(s.resting() == "dawn" and s.rest == D.DAWN_REST, "天亮後先整頓")
	x0 = s.beast.x
	s.step(D.DAWN_REST - 0.5, Vector2.ZERO)
	check(s.beast.x == x0 and s.clock == D.DAY_LEN, "整頓時戰車停著、時鐘停著")
	s.step(0.5, Vector2.ZERO)
	check(s.resting() == "", "整頓完出發")
	s.enemies = []
	s.step(D.ELITE_DAY_AFTER + 0.1, Vector2.ZERO)
	s.step(0.1, Vector2.ZERO)
	check(s.day == 2 and elites.call(s) == 1, "第 2 天白天路上有一隻精英, 只有一隻")
	var road: Array = s.enemies.filter(func(e: Sim.Enemy) -> bool: return e.elite)
	check(road[0].pos.x > s.beast.x + D.DAY_AGGRO and not road[0].awake, "白天的精英在巨獸前方, 靠近才醒")

	# 升級和開箱同時發生, 兩個都能依序處理完
	s = fresh()
	s.weapons = {"飛刀": 1}
	s.chests.append(s.hero)
	for i in s.need():
		s.gems.append(s.hero)
	s.step(0.01, Vector2.ZERO)
	check(not s.loot.is_empty() and not s.picks.is_empty() and s.paused(), "升級和開箱同時出現")
	s.take_loot()
	check(s.paused(), "收下寶箱後還要選升級")
	s.pick(0)
	check(not s.paused(), "兩個都處理完遊戲繼續")
	# ---- 地上道具 (§4 F3) ----
	var Pickups = load("res://logic/pickups.gd")
	var Enemies = load("res://logic/enemies.gd")
	# 烤肉: 回血, 不超過上限
	s = fresh()
	s.spawn_cd = 999.0
	s.hero_hp = 50.0
	s.pickups = [{"pos": s.hero + Vector2(10, 0), "kind": "烤肉"}]
	s.step(0.01, Vector2.ZERO)
	check(s.pickups.is_empty() and is_equal_approx(s.hero_hp, 50.0 + D.PICKUP_HEAL) and s.sounds.has("pickup"), "走到烤肉上會撿起來回血")
	s.pickups = [{"pos": s.hero + Vector2(10, 0), "kind": "烤肉"}]
	s.hero_hp = s.hero_max - 5.0
	s.step(0.01, Vector2.ZERO)
	check(s.hero_hp == s.hero_max, "烤肉回血不超過上限")
	s.pickups = [{"pos": s.hero + Vector2(D.MAGNET - 10, 0), "kind": "烤肉"}]
	s.step(0.5, Vector2.ZERO)
	check(s.pickups.size() == 1 and s.pickups[0].pos == s.hero + Vector2(D.MAGNET - 10, 0), "道具不受磁力吸引")
	s.pickups = [{"pos": s.hero, "kind": "烤肉"}]
	s.down = 3.0
	s.step(0.01, Vector2.ZERO)
	check(s.pickups.size() == 1, "倒下時撿不到道具")
	s = fresh()
	s.add_mates(1)
	s.mates[0].hero = s.hero + Vector2(400, 0)
	s.mates[0].hero_hp = 50.0
	s.pickups = [{"pos": s.mates[0].hero, "kind": "烤肉"}]
	s.step(0.01, Vector2.ZERO)
	check(s.pickups.is_empty() and is_equal_approx(s.mates[0].hero_hp, 50.0 + D.PICKUP_HEAL) and s.hero_hp == s.hero_max, "2P 也撿得到道具, 烤肉回給 2P")
	s = fresh()
	s.pickups = [{"pos": s.beast + Vector2(-1600, 0), "kind": "烤肉"}]
	s.step(0.01, Vector2.ZERO)
	check(s.pickups.is_empty(), "被甩在後面太遠的道具清掉")
	s.pickups = []
	Pickups.drop(s, s.hero + Vector2(300, 0), 1.0)
	Pickups.run(s, D.PICKUP_LIFE - 1.0)
	var still_there := s.pickups.size() == 1
	Pickups.run(s, 2.0)
	check(still_there and s.pickups.is_empty(), "道具放在地上超過 PICKUP_LIFE 秒就消失")
	# 磁石: 地上的經驗全部飛過來
	s = fresh()
	s.spawn_cd = 999.0
	s.gems = [s.hero + Vector2(600, 0), s.hero + Vector2(-500, 300)]
	s.pickups = [{"pos": s.hero, "kind": "磁石"}]
	s.step(0.01, Vector2.ZERO)
	check(s.vacuum > 0.0, "磁石啟動吸經驗")
	for i in 40:
		s.step(0.05, Vector2.ZERO)
		if not s.picks.is_empty():
			s.pick(0)
	check(s.gems.is_empty(), "磁石把遠處的經驗吸回來（剩 %d 顆）" % s.gems.size())
	# 震波: 清掉範圍內的普通怪, 精英和頭目只扣血, 範圍外的不受影響
	s = fresh()
	s.weapons = {}
	s.spawn_cd = 999.0
	add(s, "爬行者", s.hero + Vector2(200, 0))
	add(s, "重甲", s.hero + Vector2(0, D.SHOCK_REACH - 20))
	var outside := add(s, "爬行者", s.hero + Vector2(D.SHOCK_REACH + 50, 0))
	var champion := add(s, "重甲", s.hero + Vector2(-200, 0), 1000.0)
	champion.elite = true
	var lord := add(s, D.BOSS, s.hero + Vector2(0, -300))
	var king_hp := lord.hp
	var kills_before := s.kills
	Pickups.use(s, "震波")
	check(s.kills == kills_before + 2 and s.enemies.size() == 3 and s.gems.size() >= 2, "震波清掉附近的普通怪, 照常算擊殺和掉經驗")
	check(s.enemies.has(outside) and outside.hp == outside.max_hp, "震波打不到範圍外的怪")
	check(s.enemies.has(champion) and is_equal_approx(champion.hp, 1000.0 - D.SHOCK_ELITE), "震波對精英只扣血")
	check(s.enemies.has(lord) and is_equal_approx(lord.hp, king_hp - D.SHOCK_ELITE), "震波對頭目只扣血")
	roar_tests()
	# 沙漏: 範圍內的怪停住, 頭目只變慢
	s = fresh()
	s.weapons = {}
	s.spawn_cd = 999.0
	s.night = true
	s.wave_cd = 999.0
	s.fill_cd = 999.0
	e = add(s, "爬行者", s.hero + Vector2(300, 0))
	outside = add(s, "爬行者", s.hero + Vector2(D.FREEZE_REACH + 100, 0))
	lord = add(s, D.BOSS, s.hero + Vector2(-400, 0))
	s.pickups = [{"pos": s.hero, "kind": "沙漏"}]
	s.step(0.01, Vector2.ZERO)
	var e_at := e.pos
	var outside_at := outside.pos
	var king_at := lord.pos
	s.step(0.5, Vector2.ZERO)
	check(e.pos == e_at and e.freeze > D.FREEZE_TIME - 1.0, "沙漏讓附近的怪停住")
	e.slow = 1.5  # 冰霜塔或寒霜打到被停住的怪, 不會讓牠提早解凍
	e.slow_mul = 0.5
	var beast_hold := s.beast_hp
	e.pos = s.beast + Vector2(40, 0)
	e_at = e.pos
	s.step(0.5, Vector2.ZERO)
	check(e.pos == e_at and s.beast_hp == beast_hold, "停住的怪被減速打到也不會動, 貼著巨獸也咬不到")
	check(outside.pos != outside_at, "沙漏範圍外的怪照常移動")
	check(lord.pos != king_at and is_equal_approx(lord.slow_mul, 0.5), "沙漏只讓頭目變慢")
	for i in 70:  # 過了 FREEZE_TIME 又會動
		s.step(0.1, Vector2.ZERO)
	check(e.pos != e_at, "沙漏時間過了怪又會動")
	# 已經停住的怪再撿到沙漏: 保留比較久的那個, 短的補成沙漏的時間
	s = fresh()
	var long_hold := add(s, "爬行者", s.hero + Vector2(200, 0))
	var short_hold := add(s, "爬行者", s.hero + Vector2(-200, 0))
	long_hold.freeze = D.FREEZE_TIME + 3.0
	short_hold.freeze = 0.5
	Pickups.use(s, "沙漏")
	check(is_equal_approx(long_hold.freeze, D.FREEZE_TIME + 3.0), "已經停得比沙漏久的怪, 撿到沙漏不會被縮短")
	check(is_equal_approx(short_hold.freeze, D.FREEZE_TIME), "快解凍的怪撿到沙漏, 補成沙漏的時間")

	# 減速: 弱的不會蓋掉還沒結束的強減速
	s = fresh()
	var slowed := add(s, "爬行者", s.hero + Vector2(300, 0))
	Enemies.apply_slow(slowed, 4.0, 0.15)
	Enemies.apply_slow(slowed, 1.5, 0.5)
	check(is_equal_approx(slowed.slow_mul, 0.15) and is_equal_approx(slowed.slow, 4.0), "強減速中被弱減速打到, 不會變快也不會縮短")
	Enemies.apply_slow(slowed, 6.0, 0.15)
	check(is_equal_approx(slowed.slow, 6.0), "一樣強的減速取比較久的")
	Enemies.apply_slow(slowed, 2.0, 0.15)
	check(is_equal_approx(slowed.slow, 6.0), "一樣強但比較短的不會縮短時間")
	Enemies.apply_slow(slowed, 1.0, 0.05)
	check(is_equal_approx(slowed.slow_mul, 0.05) and is_equal_approx(slowed.slow, 1.0), "更強的減速會換上去")
	slowed.slow = 0.0
	Enemies.apply_slow(slowed, 1.5, 0.5)
	check(is_equal_approx(slowed.slow_mul, 0.5) and is_equal_approx(slowed.slow, 1.5), "減速結束後弱的減速照常生效")
	# 掉落: 機率、上限、種類
	s = fresh()
	for i in 20:
		Pickups.drop(s, Vector2(i, 0), 1.0)
	check(s.pickups.size() == D.PICKUP_CAP, "地上滿了不再掉道具（%d 個）" % s.pickups.size())
	check(s.pickups.all(func(p: Dictionary) -> bool: return D.PICKUP_WEIGHTS.has(p.kind)), "掉的道具是四種之一")
	s = fresh()
	Pickups.drop(s, Vector2.ZERO, 0.0)
	check(s.pickups.is_empty(), "機率 0 不會掉道具")
	var kinds_seen := {}
	for i in 200:
		kinds_seen[Pickups.roll_kind(s)] = true
	check(kinds_seen.size() == D.PICKUP_WEIGHTS.size(), "四種道具都掉得出來")
	s = fresh()
	s.spawn_cd = 999.0
	var from_kills := 0
	for i in 2000:
		e = add(s, "爬行者", s.hero + Vector2(500, 0), 1.0)
		s.hurt(e, 5.0)
		from_kills += s.pickups.size()
		if not s.pickups.is_empty():
			check(s.pickups[0].pos == e.pos, "殺怪掉的道具在怪死掉的地方")
		s.pickups = []
		s.gems = []
	check(from_kills > 5 and from_kills < 60, "殺怪偶爾掉道具（2000 隻掉 %d 個）" % from_kills)
	s = fresh()
	s.spawn_cd = 999.0
	s.hero += Vector2(0, 400)
	var from_crystals := 0
	for i in 300:
		s.crystals = [{"pos": s.hero + Vector2(20, 0), "hp": 0.01}]
		Gather.gather(s, 0.1)
		from_crystals += s.pickups.size()
		s.pickups = []
		s.gems = []
		s.orbs = []
	check(from_crystals > 10 and from_crystals < 60, "打碎晶簇有機率掉道具（300 個掉 %d 個）" % from_crystals)

	# ---- 夜晚的怪不會斷、事件、白天怪群 (§4 F4) ----
	# 夜晚怪數低於下限會補, 到下限就不補
	s = fresh()
	s.weapons = {}
	s.night = true
	s.clock = D.NIGHT_LEN
	s.wave_cd = 999.0
	var floor_count: int = Enemies.night_min(s)
	check(floor_count == D.NIGHT_MIN_BASE + D.NIGHT_MIN_GROWTH, "第 1 天夜晚的怪數下限")
	Enemies.spawn(s, 0.01)
	check(s.enemies.size() == 1, "夜晚怪太少會補一隻")
	Enemies.spawn(s, 0.01)
	check(s.enemies.size() == 1, "補怪有間隔")
	for i in 400:  # 20 秒, 還沒到包圍事件
		Enemies.spawn(s, 0.05)
	check(s.enemies.size() == floor_count, "夜晚的怪補到下限就停（%d 隻）" % s.enemies.size())
	s.difficulty = "困難"
	check(Enemies.night_min(s) == roundi(floor_count * D.DIFFICULTIES["困難"].count), "困難的夜晚怪數下限比較高")
	# 包圍: 夜晚過 1/3 時一圈爬行者, 每晚只一次
	s = fresh()
	s.weapons = {}
	s.night = true
	s.wave_cd = 999.0
	s.fill_cd = 999.0
	s.clock = D.NIGHT_LEN * 2.0 / 3.0 + 1.0
	Enemies.spawn(s, 0.01)
	check(s.enemies.is_empty() and s.alert_t == 0.0, "夜晚還沒過 1/3 沒有包圍")
	s.clock = D.NIGHT_LEN * 2.0 / 3.0 - 0.1
	s.hero = s.beast  # 英雄站在巨獸正中間: 落在畫面角落的那幾隻會對稱地往外推 (Enemies.unseen)
	Enemies.spawn(s, 0.01)
	var ring: int = D.RING_BASE + D.RING_GROWTH
	check(s.enemies.size() == ring and s.enemies.all(func(x: Sim.Enemy) -> bool: return x.kind == "爬行者" and x.pos.distance_to(s.beast) > D.RING_REACH - 0.01 and x.pos.distance_to(s.beast) < D.RING_REACH + 200.0 and not Enemies.seen_by_someone(s, x.pos)), "包圍是一圈爬行者（%d 隻）" % s.enemies.size())
	check(s.alert == "包圍！" and s.alert_t > 0.0 and s.sounds.has("alert"), "包圍有提示和音效")
	var spread := Vector2.ZERO
	for x in s.enemies:
		spread += x.pos - s.beast
	check(spread.length() < 1.0, "包圍平均分布在巨獸四周")
	for i in 20:
		Enemies.spawn(s, 0.01)
	check(s.enemies.size() == ring, "包圍每晚只發生一次")
	s.clock = 1.0
	Enemies.spawn(s, 0.01)
	check(s.enemies.size() == ring, "第 1 天沒有衝鋒隊")
	s.step(3.5, Vector2.ZERO)
	check(s.alert_t == 0.0, "事件提示過幾秒會消失")
	s = fresh()
	s.clock = 0.0
	s.rest = 0.001  # 跳過入夜前的備戰 (D-038), 下一步直接入夜
	s.step(0.01, Vector2.ZERO)
	s.events_done.append("包圍")
	s.dawn()
	s.dusk()
	check(s.events_done.is_empty(), "下一個夜晚事件會再發生")
	# 衝鋒隊: 第 3 天起, 夜晚過 2/3 時一排衝鋒者從同一側來
	for d in [2, 3]:
		s = fresh()
		s.weapons = {}
		s.day = d
		s.night = true
		s.wave_cd = 999.0
		s.fill_cd = 999.0
		s.events_done.append("包圍")
		s.clock = D.NIGHT_LEN / 3.0 + 0.5
		Enemies.spawn(s, 0.01)
		check(s.enemies.is_empty(), "夜晚還沒過 2/3 沒有衝鋒隊")
		s.clock = D.NIGHT_LEN / 3.0 - 0.1
		Enemies.spawn(s, 0.01)
		Enemies.spawn(s, 0.01)
		if d < D.CHARGE_FROM_DAY:
			check(s.enemies.is_empty(), "第 %d 天沒有衝鋒隊" % d)
		else:
			var squad: int = D.CHARGE_BASE + D.CHARGE_GROWTH * d
			check(s.enemies.size() == squad and s.enemies.all(func(x: Sim.Enemy) -> bool: return x.kind == "衝鋒者"), "第 %d 天有衝鋒隊（%d 隻）" % [d, s.enemies.size()])
			var toward := s.beast.direction_to(s.enemies[0].pos)
			check(s.enemies.all(func(x: Sim.Enemy) -> bool: return s.beast.direction_to(x.pos).dot(toward) > 0.5), "衝鋒隊從同一側來")
			check(s.alert == "衝鋒隊！" and s.alert_t > 0.0, "衝鋒隊有提示")
			check(s.squad == s.enemies, "箭頭指的是這一隊衝鋒者")
			add(s, "衝鋒者", s.beast - toward * 700.0)
			check(s.squad.size() == squad, "別的衝鋒者不算進衝鋒隊")
	# 白天怪群: 一次出現 DAY_PACK_BASE + 第幾天 隻, 擠在一起, 每群最多 1 隻吐酸者
	for d in [1, 3]:
		s = fresh()
		s.day = d
		s.spawn_cd = 0.0
		Enemies.spawn(s, 0.01)
		check(s.enemies.size() == D.DAY_PACK_BASE + d, "第 %d 天白天一群有 %d 隻" % [d, s.enemies.size()])
		check(s.enemies.all(func(x: Sim.Enemy) -> bool: return x.pos.distance_to(s.enemies[0].pos) <= D.DAY_PACK_SPREAD + 0.01), "白天一群怪擠在一起")
		check(s.spawn_cd == maxf(1.5, 4.0 - d * 0.4), "白天生怪的間隔照舊")
	s = fresh()
	s.day = 3
	var most_spitters := 0
	var any_spitter := false
	for i in 60:
		s.enemies.clear()
		s.spawn_cd = 0.0
		Enemies.spawn(s, 0.01)
		var spitters := s.enemies.filter(func(x: Sim.Enemy) -> bool: return x.kind == "吐酸者").size()
		most_spitters = maxi(most_spitters, spitters)
		any_spitter = any_spitter or spitters > 0
	check(any_spitter and most_spitters == 1, "白天每群最多 1 隻吐酸者")

	# 審查補的: 已經死的怪再被打不會重複算; 場上滿了精英照樣出現; 開箱會重出升級選項
	s = fresh()
	s.weapons = {}
	s.add_elite("重甲", s.hero + Vector2(300, 0))
	var dead: Sim.Enemy = s.enemies.back()
	s.hurt(dead, dead.hp + 1.0)
	s.hurt(dead, 5.0)
	check(s.chests.size() == 1 and s.kills == 1, "已經死的怪再被打到, 不會多掉寶箱或多算擊殺")
	s = fresh()
	s.weapons = {}
	for i in D.ENEMY_CAP:
		add(s, "爬行者", s.hero + Vector2(2000, 0))
	s.add_elite("重甲", s.hero + Vector2(300, 0))
	check(s.enemies.size() == D.ENEMY_CAP + 1 and s.enemies.back().elite, "場上的怪滿了, 精英照樣會出現")
	s = fresh()
	s.weapons = {"飛刀": D.WEAPON_MAX_LV - 1}
	s.passives = {}
	s.picks = ["飛刀", "飛刀", "飛刀"]
	load("res://logic/chest.gd").open(s)
	s.take_loot()
	s.pick(0)
	check(s.weapons.get("飛刀", 0) <= D.WEAPON_MAX_LV, "開箱把武器升滿後, 等著選的升級選項會重出, 不會升過上限")
	# 只剩烤肉和養分包時不能重抽; 前幾晚怪咬巨獸比較輕
	s = fresh()
	s.picks = ["烤肉", "養分包"]
	s.rerolls = 2
	check(not s.reroll() and s.rerolls == 2, "只剩烤肉和養分包時重抽沒作用, 不扣次數")
	var bites := []
	for d in [1, 4]:
		s = fresh()
		s.weapons = {}
		s.night = true
		s.day = d
		s.wave_cd = 999.0
		s.fill_cd = 999.0
		s.hero = s.beast + Vector2(0, 2000)
		add(s, "爬行者", s.beast + Vector2(D.WAGON_BODY[0].get_center().x, D.WAGON_BODY[0].end.y + D.ENEMIES["爬行者"].size + 2.0))  # 貼在車身下緣外面
		var beast_was := s.beast_hp
		load("res://logic/enemies.gd").move(s, 1.0)
		bites.append(beast_was - s.beast_hp)
	var late := minf(1.0, D.NIGHT_BITE_START + D.NIGHT_BITE_STEP * 3)  # 第 4 晚的倍率
	check(is_equal_approx(bites[0] * late, bites[1] * D.NIGHT_BITE_START) and bites[1] > 0.0, "第 1 晚怪咬巨獸的傷害是第 4 晚的 %.2f 倍" % (D.NIGHT_BITE_START / late))
	# 打巨獸的怪停在車身外面咬, 不疊到車上
	s = fresh()
	s.weapons = {}
	s.night = true
	s.wave_cd = 999.0
	s.fill_cd = 999.0
	s.hero = s.beast + Vector2(0, 2000)
	var crowd: Array = []
	for i in 8:
		crowd.append(add(s, "重甲", s.beast + Vector2.from_angle(TAU * i / 8) * 600))
	var inside := add(s, "爬行者", s.beast + Vector2(20, 0))  # 被擊退或生在車身裡的, 會走出去
	var beast_was := s.beast_hp
	for k in 400:
		load("res://logic/enemies.gd").move(s, 0.05)
	var overlaps := func(e: Sim.Enemy) -> bool: return Enemies.body(s).any(func(part: Rect2) -> bool: return part.grow(D.ENEMIES[e.kind].size - 1.0).has_point(e.pos - s.beast))
	check(not crowd.any(overlaps), "打巨獸的怪停在車身 (戰車和馬車) 外面, 不疊到車上")
	check(not overlaps.call(inside), "在車身裡面的怪會走到車身外面")
	check(s.beast_hp < beast_was, "停在車身外面的怪咬得到巨獸")
	# D-036 提議中: 只有蓋塔的戰車會被咬, 前面的馬車不會; 從馬車那頭來的怪繞過馬車, 不踩上去
	s = fresh()
	s.weapons = {}
	s.night = true
	s.wave_cd = 999.0
	s.fill_cd = 999.0
	s.hero = s.beast + Vector2(0, 2000)
	var cart_size: float = D.ENEMIES["爬行者"].size
	var at_cart := add(s, "爬行者", s.beast + Vector2(D.CART_BODY.get_center().x, D.CART_BODY.end.y + cart_size + 2.0))  # 貼在馬車下緣外面
	var cart_was := s.beast_hp
	Enemies.move(s, 0.05)
	check(s.beast_hp == cart_was, "貼在馬車旁的怪咬不到 (只有戰車會被咬)")
	s.enemies.erase(at_cart)
	var ahead := add(s, "爬行者", s.beast + Vector2(D.CART_BODY.end.x + 200.0, D.CART_BODY.get_center().y))  # 在馬車正前方
	var stepped := false
	for k in 400:
		Enemies.move(s, 0.05)
		stepped = stepped or D.CART_BODY.grow(cart_size - 1.0).has_point(ahead.pos - s.beast)
	check(not stepped, "從馬車那頭來的怪繞過馬車, 不踩上去")
	check(s.beast_hp < cart_was and ahead.pos.distance_to(Enemies.body_point(s, ahead.pos, 0.0, Enemies.bite_body(s))) < cart_size + D.BEAST_BITE_GAP, "繞過馬車的怪走到戰車旁邊咬")
	var boom := add(s, "自爆蟲", s.beast + Vector2(D.CART_BODY.end.x - 10.0, D.CART_BODY.get_center().y))
	var boom_was := s.beast_hp
	Enemies.blast(s, boom)
	check(s.beast_hp == boom_was, "自爆蟲在馬車上炸開不傷戰車")
	# 多人: 經驗只往最近的那位飛, 不會被兩人輪流拉著抖
	s = fresh()
	s.add_mates(1)
	s.hero = s.beast + Vector2(0, 600)
	s.mates[0].hero = s.hero + Vector2(120, 0)
	s.magnet = 400.0
	s.mates[0].magnet = 400.0
	s.gems = [s.hero + Vector2(50, 0)]  # 離 1P 50、離 2P 70
	var gem_path: Array[float] = []
	for k in 6:
		load("res://logic/gather.gd").collect(s, 0.016)
		s.swap(1)
		load("res://logic/gather.gd").collect(s, 0.016)
		s.swap(1)
		if not s.gems.is_empty():
			gem_path.append(s.gems[0].distance_to(s.hero))
	var steady := true
	for k in range(1, gem_path.size()):
		steady = steady and gem_path[k] < gem_path[k - 1]
	check(gem_path.size() >= 2 and steady, "兩人中間的經驗一路飛向比較近的 1P, 不會來回抖 (%s)" % [gem_path])

	# 同螢幕多人 (D-019 提議中)
	var G = load("res://game.gd")
	check(G.pad_owners(3) == [2, 1] and G.pad_owners(2) == [1] and G.pad_owners(4) == [2, 3, 1], "手把先給沒有鍵盤的 3P、4P, 多的才給 2P")
	# 手把座位: 出城時照順序排; 戰鬥中有人的手把拔掉, 別人的不換人
	var own4: Array = G.pad_owners(4)
	var seat0: Dictionary = Pad.seat({}, [0, 1], own4)
	check(seat0 == {0: 2, 1: 3}, "手把座位: 兩支手把、4 人 → 3P、4P (%s)" % [seat0])
	var seat1: Dictionary = Pad.seat(seat0, [1], own4)
	check(seat1.get(1, -1) == 3, "手把座位: 3P 的手把拔掉, 4P 的手把還是 4P 的 (原本會變成 3P 的) (%s)" % [seat1])
	check(Pad.seat(seat1, [0, 1], own4) == {0: 2, 1: 3}, "手把座位: 插回來還是原本那個人")
	var seat2: Dictionary = Pad.seat(seat1, [1, 5], own4)
	check(seat2.get(5, -1) == 2 and seat2.get(1, -1) == 3 and not seat2.has(0), "手把座位: 換一支新的手把, 補給沒有手把的 3P (%s)" % [seat2])
	var seat3: Dictionary = Pad.seat(seat2, [1, 5, 7, 8], own4)
	check(seat3.get(7, -1) == 1 and not seat3.has(8), "手把座位: 再多一支給 2P, 還有多的就沒人用 (%s)" % [seat3])
	check(Pad.seat({0: 2, 1: 3}, [0, 1], G.pad_owners(2)) == {0: 1}, "手把座位: 人數變少時, 已經沒有的玩家的座位不留 (%s)" % [Pad.seat({0: 2, 1: 3}, [0, 1], G.pad_owners(2))])
	check(Pad.seat({}, [3, 4, 9], G.pad_owners(3)) == {3: 2, 4: 1}, "手把座位: 重新排的時候照接著的順序, 和城鎮顯示的一樣")
	s = Sim.new()
	s.reset(1234, {"堅韌": 2})
	s.add_mates(1)
	check(s.mates[0].hero_kind == "鬥士" and s.mates[0].hero_max == D.HEROES["鬥士"].hp + 2 * D.META["堅韌"].step and s.mates[0].weapons.has("旋斧"), "2P 是另一隻英雄, 也套局外強化")
	s = Sim.new()
	s.reset(1234)
	s.add_mates(3)
	check(s.party() == 4 and s.mates.size() == 3, "最多 4 人")
	for i in 200:
		s.step(0.05, Vector2.ZERO)
	check(s.state == "play", "4 人跑 10 秒不會壞")
	s = fresh()
	s.add_mates(1)
	s.weapons = {}
	s.mates[0].weapons = {}
	s.night = true
	s.wave_cd = 999.0
	s.fill_cd = 999.0
	s.hero = s.beast + Vector2(0, -150)
	s.mates[0].hero = s.beast + Vector2(600, 0)
	var chaser := add(s, "爬行者", s.mates[0].hero + Vector2(100, 0), 999.0)
	var p2_was: float = s.mates[0].hero_hp
	for i in 40:
		s.step(0.05, Vector2.ZERO)
	check(chaser.pos.distance_to(s.mates[0].hero) < 40.0 and s.mates[0].hero_hp < p2_was, "怪會追離自己比較近的 2P 並打傷他")
	s.enemies.clear()
	var bolt := Sim.Bolt.new()
	bolt.pos = s.mates[0].hero
	bolt.t = 3.0
	s.bolts.append(bolt)
	p2_was = s.mates[0].hero_hp
	s.step(0.01, Vector2.ZERO)
	check(s.mates[0].hero_hp < p2_was, "酸液打得到 2P")
	s = fresh()
	s.add_mates(1)
	s.stored = 999
	s.mates[0].hero = s.slot_pos(2)
	s.hero = s.beast + Vector2(0, 400)
	s.swap(1)
	s.build("砲塔")
	s.swap(1)
	check(s.tower_at(2) != null and s.tower_at(2).kind == "砲塔", "2P 可以在自己站的塔位蓋塔")
	s = fresh()
	s.add_mates(1)
	s.weapons = {"飛刀": 1}
	s.mates[0].weapons = {"旋斧": 1}
	s.xp = s.need()
	load("res://logic/levelup.gd").gain(s, 0)
	s.step(0.01, Vector2.ZERO)
	check(s.offer(0).size() == 3 and s.offer(1).size() == 3 and s.paused(), "多人升級: 每人各有一組選項, 大家一起暫停")
	var clock_was := s.clock
	s.step(0.5, Vector2.ZERO)
	check(s.clock == clock_was, "多人升級時時間停住")
	var only_axe: Array[String] = ["旋斧"]
	s.mates[0].picks = only_axe
	s.pick(0, 1)
	check(s.mates[0].weapons["旋斧"] == 2 and not s.weapons.has("旋斧") and s.offer(1).is_empty() and s.offer(0).size() == 3, "2P 先選也可以: 選的給 2P, 1P 的選項還在")
	s.picks = ["旋斧"]
	s.pick(0)
	check(s.weapons.get("旋斧", 0) == 1 and s.offer(0).is_empty() and s.owed == [0, 0] and not s.paused(), "1P 選的給 1P, 兩人都選完就沒有欠, 繼續玩")
	for n in 2:
		s.xp = s.need()
		load("res://logic/levelup.gd").gain(s, 0)
		s.step(0.01, Vector2.ZERO)
	check(s.owed[1] == 2 and s.offer(1).size() == 3, "多人連升兩級: 每人欠兩次, 一次出一組")
	s.pick(0, 1)
	check(s.owed[1] == 1 and s.offer(1).size() == 3, "選完一組, 下一組接著出現")
	# 效能量測的計算: 幾段怪數、平均、最慢 1%、判讀
	check(Perf.stages(D.ENEMY_CAP).back() == D.ENEMY_CAP and Perf.stages(300) == [100, 200, 300], "效能量測分三段, 最後一段是怪物上限")
	var ms := PackedFloat32Array()
	for i in 198:
		ms.append(10.0)
	ms.append(30.0)
	ms.append(50.0)
	var st := Perf.stats(ms, PackedFloat32Array([2.0, 4.0]))
	check(st.frames == 200 and is_equal_approx(st.avg_ms, 10.3) and is_equal_approx(st.fps, 1000.0 / 10.3), "效能量測: 平均每幀毫秒和平均 FPS")
	check(is_equal_approx(st.low_ms, 40.0) and is_equal_approx(st.max_ms, 50.0), "效能量測: 最慢 1% 是最慢那幾幀的平均, 另外記最慢的一幀")
	check(is_equal_approx(st.step_ms, 3.0) and is_equal_approx(st.rest_ms, 7.3), "效能量測: 遊戲邏輯和其餘時間分開算")
	check(is_equal_approx(Perf.stats(PackedFloat32Array([8.0])).low_ms, 8.0) and Perf.stats(PackedFloat32Array()).fps == 0.0, "效能量測: 只有一幀或沒有幀也算得出來")
	check(Perf.verdict(300, 16.0).contains("有達到") and Perf.verdict(300, 20.0).contains("沒有達到"), "效能量測: 最慢 1% 在 16.7 毫秒以內才算達到 60 FPS")
	check(Perf.capped([{"fps": 59.8}, {"fps": 60.1}], 60.0) and not Perf.capped([{"fps": 140.0}, {"fps": 60.0}], 60.0) and not Perf.capped([{"fps": 60.0}], 0.0), "效能量測: 每段都貼著螢幕更新率才提醒垂直同步")
	load("res://tests/ui_tests.gd").run(check)  # 介面: 新手提示、升級卡片、結算的獸骨
	check_resonance()
	check_audio()
	check_hit_sounds()
	check_night_tension()
	check_sprites()
	check_weather()
	check_trip()
	check_saddle()
	check_town_hub()
	check_town_repairs()
	check_story()
	check_calendar()
	check_town_life()
	check_cheat()
	check_english()
	sandbox_tests()
	showcase_tests()
	pick_tests()
	check_talk()
	check_lore()
	check_records()
	check_calm()
	check_effects()
	check_telegraphs()
	check_feet()
	npc_tests()
	save_tests()
	dealt_tests()
	fuse_tests()
	codex_tests()
	best_tests()
	mate_pickup_tests()
	party_fair_tests()
	combat_fix_tests()
	siege_side_tests()
	night_and_terrain_tests()
	party_pull_tests()
	pixel_fx_tests()
	mutation_guard_tests()
	crew_ice_tests()
	tower_fire_tests()
	deck_tests()
	climb_tests()
	jump_tests()
	follow_tests()
	trig_tests()
	route_map_tests()
	route_tests()
	bet_tests()
	rush_tests()
	early_tests()
	parts_tests()
	settled_tests()
	check_same_as_before()
	print("failed: ", failed)
	quit(1 if failed else 0)


# logic/trig.gd 的 sin/cos 在每台電腦都要算出一模一樣的位元 (不然同一個種子在 Mac、Windows、Linux 會跑出不同的模擬)。
# 這裡紅燈 = trig.gd 被改到或這台電腦算錯; 這裡綠燈但下面的指紋紅燈 = 模擬裡還有別的地方用到作業系統的數學函式
func trig_tests() -> void:
	var Trig := load("res://logic/trig.gd")
	var out := PackedFloat32Array()
	for i in 6000:
		var a: Vector2 = Trig.from_angle((i - 3000) * 0.37)  # 大角度、負角度
		var b: Vector2 = Trig.from_angle((i - 3000) * 0.0005)  # 小角度
		var c: Vector2 = Trig.rotated(Vector2(i * 0.5 - 300.0, 7.25), i * 0.011)
		out.append_array([a.x, a.y, b.x, b.y, c.x, c.y])
	var h := HashingContext.new()
	h.start(HashingContext.HASH_MD5)
	h.update(out.to_byte_array())
	var got := h.finish().hex_encode()
	check(got == "0b279a6f58a9fb83b9b6483c78fbd2b7", "logic/trig.gd 算出來的 sin/cos 和記錄的不一樣: 現在 %s" % got)
	check(Trig.from_angle(0.0) == Vector2.RIGHT and Trig.rotated(Vector2(3, 4), 0.0) == Vector2(3, 4), "角度 0 不能轉")
	# 怪血量的天數倍率用連乘, 不用 pow() (Windows 的 pow(2.3, 3) 和 Linux、Mac 差最後一個位元)
	var EnemyRules = load("res://logic/enemies.gd")
	var mul := 1.0
	var mul_ok := true
	for day in range(1, 9):
		mul_ok = mul_ok and EnemyRules.day_mul(day) == mul and is_equal_approx(mul, pow(D.HP_DAY_MUL, day - 1))
		mul *= D.HP_DAY_MUL
	check(mul_ok, "第 N 天的血量倍率是 HP_DAY_MUL 連乘 N-1 次 (每台電腦一樣), 和 pow() 只差在最後一位")
	# 模擬 (sim.gd、logic/) 裡不能直接呼叫作業系統的數學函式: 掃原始碼, 有新的就紅燈
	# 例外 (只給畫面用, 差最後一位不影響結果): 血鐮揮的方向 angle()
	# 函式名和括號中間可以有空白 (sin (x) 也是合法的寫法); 例外只把那一個呼叫拿掉再掃, 同一行的其他呼叫照樣要抓
	var allowed := ["aim.angle()"]
	var risky := RegEx.new()
	risky.compile("(?<![\\w.])(sin|cos|tan|asin|acos|atan|atan2|sinh|cosh|tanh|pow|exp|log|randfn)\\s*\\(|Vector2\\s*\\.\\s*from_angle\\s*\\(|(?<!Trig)\\.\\s*rotated\\s*\\(|\\.\\s*angle\\s*\\(|\\.\\s*angle_to\\s*\\(|\\.\\s*angle_to_point\\s*\\(|\\.\\s*slerp\\s*\\(|\\.\\s*randfn\\s*\\(")
	var is_risky := func(code: String) -> bool:
		for ok: String in allowed:
			code = code.replace(ok, "")
		return risky.search(code) != null
	var caught := ["x = sin(a)", "x = sin (a)", "v = Vector2.from_angle(a)", "v = d.rotated (a)", "a = v.angle_to(w)", "x = aim.angle() + cos(a)", "x = rng.randfn(0.0, 1.0)", "x = pow (2.0, n)"]
	var fine := ["x = aim.angle()", "v = Trig.rotated(d, a)", "x = Trig.sin(a)", "var cosine := 1.0", "x = my_pow(2.0)", "dialog(text)"]
	check(caught.all(is_risky) and not fine.any(is_risky), "掃描規則本身: 該抓的 %s 都抓得到, 不該抓的 %s 不會誤抓" % [caught.filter(func(c: String) -> bool: return not is_risky.call(c)), fine.filter(is_risky)])
	var files: Array = ["res://sim.gd"]
	for f in DirAccess.get_files_at("res://logic"):
		if f.ends_with(".gd") and f != "trig.gd":
			files.append("res://logic/" + f)
	var found: Array = []
	for path: String in files:
		var n := 0
		for line in FileAccess.get_file_as_string(path).split("\n"):
			n += 1
			var code := line.split("#")[0]
			if is_risky.call(code):
				found.append("%s:%d %s" % [path.trim_prefix("res://"), n, code.strip_edges()])
	check(files.size() > 10 and found.is_empty(), "sim.gd、logic/ 不能直接用作業系統的 sin/cos/pow… (改用 logic/trig.gd 或連乘): %s" % [found])
	check(Trig.from_angle(1.0).distance_to(Vector2.from_angle(1.0)) < 1e-6 and Trig.rotated(Vector2(3, 4), 2.5).distance_to(Vector2(3, 4).rotated(2.5)) < 1e-5, "trig.gd 和引擎的 from_angle / rotated 要幾乎一樣")


# 加速遊戲邏輯不能改到結果: 固定情境每一步的狀態都要和優化前一樣 (細節和怎麼更新見 tests/perf_golden.gd)
func check_same_as_before() -> void:
	var Golden := load("res://tests/perf_golden.gd")
	for diff in Golden.mismatches():
		check(false, "模擬結果和 tests/perf_golden.gd 記的不一樣 (故意改玩法或數值的話, 照那個檔案開頭說的更新) %s" % diff)
	for diff in Golden.queries_differ():
		check(false, "加速過的查詢和原本的寫法結果不一樣: %s" % diff)


# D-018／D-029 提議中: 野外的破屋、牢籠、擄人怪, 救回的人坐上馬車; 收容所
func npc_tests() -> void:
	var Npc = load("res://logic/npc.gd")
	var s := fresh()
	s.step(0.1, Vector2.ZERO)
	check(s.sites.is_empty(), "沒開 NPC 時野外沒有破屋和牢籠")
	s = fresh()
	s.npc_on = true
	s.step(0.1, Vector2.ZERO)
	check(s.sites.size() == 1 and s.sites[0].kind == "破屋" and s.sites[0].who == "獵戶", "第一處是破屋, 裡面是獵戶")
	check(absf(s.sites[0].pos.y - s.beast.y) >= D.SITE_SIDE.x, "破屋離巨獸走的路比晶簇遠, 要特地走過去")
	var cart := Vector2(380, 60)  # 戰車前面的馬車上 (相對巨獸)
	var free_one := func(sim: Sim, site: Dictionary) -> void:
		for i in 32:
			sim.enemies.clear()
			sim.hero = site.pos
			sim.step(0.1, Vector2.ZERO)
	free_one.call(s, s.sites[0])
	check(s.sites[0].state == "follow" and s.wood == D.HOUSE_WOOD, "在破屋前待 3 秒帶出獵戶, 順便撿到木頭")
	check(not s.rescued.has("獵戶"), "還沒帶到馬車不算")
	for i in 100:
		s.enemies.clear()
		s.hero = s.beast + cart
		s.step(0.1, Vector2.ZERO)
	check(s.rescued.has("獵戶") and s.riders == ["獵戶"] and s.sites.all(func(x: Dictionary) -> bool: return x.state == "closed"), "獵戶跟著英雄走到馬車就坐上去, 算救回")

	s = fresh()
	s.npc_on = true
	s.known = ["獵戶"]
	s.step(0.1, Vector2.ZERO)
	check(s.sites[0].who == "遊民", "救過獵戶之後, 破屋裡是遊民")
	free_one.call(s, s.sites[0])
	for i in 100:
		s.enemies.clear()
		s.hero = s.beast + cart
		s.step(0.1, Vector2.ZERO)
	check(s.citizens == 1 and s.rescued.is_empty() and s.riders == ["遊民"], "遊民坐上馬車, 記在國民人數 (回王城才有用), 不算 NPC")

	s = fresh()
	s.npc_on = true
	s.step(0.1, Vector2.ZERO)
	s.beast.x += D.SITE_GAP  # 往前走一段, 前方多一處
	s.step(0.1, Vector2.ZERO)
	var jail: Dictionary = s.sites.back()
	check(jail.kind == "牢籠" and jail.who == "老兵", "破屋、牢籠輪流出現, 第一個牢籠關著老兵")
	s.enemies.clear()
	s.hero = jail.pos + Vector2(D.GUARD_WAKE - 20.0, 0)
	s.step(0.01, Vector2.ZERO)
	check(s.enemies.size() == D.GUARD_BASE + s.day, "走近牢籠時出現看守的怪")
	free_one.call(s, jail)
	for i in 100:
		s.enemies.clear()
		s.hero = s.beast + cart
		s.step(0.1, Vector2.ZERO)
	check(s.rescued.has("老兵"), "打開牢籠帶回老兵")
	var guarded := 0
	for site in s.sites:
		guarded += int(site.guarded)
	check(guarded == 0, "看守只出現一次")

	s = fresh()
	s.npc_on = true
	s.known = ["老兵"]
	s.sites = [{"pos": s.beast + Vector2(300, 700), "kind": "牢籠", "who": Npc.resident(s, "牢籠"), "t": 0.0, "state": "closed", "guarded": true}]
	s.site_next = s.beast.x + 99999.0
	check(s.sites[0].who == "士兵", "救過老兵之後, 牢籠裡是士兵")
	free_one.call(s, s.sites[0])
	for i in 100:
		s.enemies.clear()
		s.hero = s.beast + cart
		s.step(0.1, Vector2.ZERO)
	check(s.riders == ["士兵"] and s.citizens == 1, "士兵坐上馬車, 回王城也變國民")
	var hits := []
	for soldiers in [0, 1]:
		var t := fresh()
		t.riders.assign(["士兵"] if soldiers else [])
		t.stored = 99
		t.hero = t.slot_pos(0)
		t.build("箭塔")
		var foe := add(t, "重甲", t.slot_pos(0) + Vector2(60, 0), 9999.0)
		load("res://logic/towers.gd").run(t, 0.01)
		hits.append(9999.0 - foe.hp)
	check(hits[0] > 0.0 and is_equal_approx(hits[1], hits[0] * (1.0 + D.SOLDIER_TOWER)), "馬車上每位士兵讓塔的傷害 +%d%%" % roundi(D.SOLDIER_TOWER * 100.0))

	s = fresh()
	s.npc_on = true
	s.add_mates(1)
	s.step(0.1, Vector2.ZERO)
	s.hero = s.beast + Vector2(0, 100)
	for i in 32:
		s.enemies.clear()
		s.mates[0].hero = s.sites[0].pos
		s.step(0.1, Vector2.ZERO)
	check(s.sites[0].state == "follow", "多人: 2P 也能把人救出來")
	for i in 100:
		s.enemies.clear()
		s.mates[0].hero = s.beast + cart
		s.step(0.1, Vector2.ZERO)
	check(s.rescued.has("獵戶"), "多人: 跟著 2P 走到馬車也算")
	s = fresh()
	s.npc_on = true
	s.step(0.1, Vector2.ZERO)
	s.beast.x = s.sites[0].pos.x + 1600.0
	s.site_next = s.beast.x + 99999.0
	s.step(0.1, Vector2.ZERO)
	check(s.sites.is_empty(), "沒去找的破屋被甩在後面太遠就錯過了")
	s = fresh()
	s.npc_on = true
	s.known = ["獵戶"]
	s.day = 2
	s.step(0.1, Vector2.ZERO)
	check(s.captor != null and s.captor.kind == D.CAPTOR, "第 2 天出現擄人怪")
	check(s.alert == "" or not s.alert.contains("擄人怪"), "擄人怪出現時不廣播位置")
	s.hurt(s.captor, 99999.0)
	s.step(0.1, Vector2.ZERO)
	check(s.rescued.has("藥師") and s.captor == null and s.riders.has("藥師"), "打倒擄人怪救回藥師, 坐上馬車")

	var progress := {"bones": 200, "rescued": ["藥師"], "perks": []}
	check(not Meta.buy_perk(progress, "老兵"), "沒救回的人不能買")
	check(Meta.buy_perk(progress, "藥師") and progress.bones == 150 and progress.perks == ["藥草"], "收容所買強化扣獸骨")
	check(not Meta.buy_perk(progress, "藥師"), "同一項強化不能買兩次")

	var town := {"citizens": 2, "jobs": {}}
	check(Meta.assign(town, "農夫", 1) and Meta.assign(town, "農夫", 1) and Meta.idle(town) == 0, "派兩位國民去種田")
	check(not Meta.assign(town, "礦工", 1), "沒有閒著的國民不能再派")
	check(Meta.farmed(town, 100) == 120, "兩位農夫讓獸骨 +20%")
	check(Meta.assign(town, "農夫", -1) and Meta.idle(town) == 1 and not Meta.assign(town, "礦工", -1), "叫回國民; 沒人的工作不能再減")
	town = {"citizens": 9, "jobs": {"工匠": D.JOB_MAX}, "bones": 999, "lv": {}, "unlocked": []}
	check(not Meta.assign(town, "工匠", 1), "每種工作有人數上限")
	var w: String = D.UNLOCKS.keys()[0]
	check(Meta.unlock_cost(town, w) == roundi(D.UNLOCKS[w] * 0.7) and Meta.unlock(town, w) and town.bones == 999 - roundi(D.UNLOCKS[w] * 0.7), "5 位工匠讓鐵匠鋪便宜 30%")
	check(Meta.cost(town, "堅韌") == roundi(D.META["堅韌"].cost * 0.7) and Meta.cost({"lv": {}}, "堅韌") == D.META["堅韌"].cost, "工匠讓酒館強化變便宜; 沒派工照原價")

	s = fresh()
	load("res://logic/npc.gd").apply_perks(s, ["陷阱", "藥草", "操練"])
	check(s.towers.size() == 1 and s.towers[0].kind == "箭塔", "陷阱：開局有一座箭塔")
	check(s.weapon_slots == D.WEAPON_SLOTS + 1, "操練：武器欄 +1")

	# D-025 提議中 (範本): 木頭、石頭和王城建築
	s = fresh()
	s.hero += Vector2(0, 400)
	s.crystals = [{"pos": s.hero + Vector2(20, 0), "hp": 0.01, "kind": "樹"}, {"pos": s.hero + Vector2(-20, 0), "hp": 0.01, "kind": "石"}]
	s.step(0.1, Vector2.ZERO)
	check(s.wood == D.TREE_WOOD and s.stone == D.ROCK_STONE and s.carried == 0 and s.orbs.is_empty(), "砍樹得木頭、敲石頭得石頭, 不掉養分")
	s = fresh()
	load("res://logic/gather.gd").spawn_crystals(s, 0.0, 3000.0)
	check(s.crystals.any(func(c: Dictionary) -> bool: return c.get("kind", "") == "樹") and s.crystals.any(func(c: Dictionary) -> bool: return c.get("kind", "") == "石"), "野外有樹也有石頭")
	town = {"wood": 12, "stone": 0, "build": {}, "jobs": {"伐木工": 2, "採石工": 1}}
	check(Meta.haul(town, 5, 1) == [5, 1], "沒蓋伐木場、採石場, 工人不產")
	check(Meta.build(town, "伐木場") and town.wood == 2 and town.build["伐木場"] == 1, "用木頭蓋伐木場")
	check(not Meta.build(town, "伐木場") and town.build["伐木場"] == 1, "木頭、石頭不夠不能升級")
	check(Meta.haul(town, 5, 1) == [5 + 2 * D.WORKER_YIELD, 1], "伐木工每局多帶回木頭")
	town.wood = 999
	town.stone = 999
	for i in 5:
		Meta.build(town, "城牆")
	for lv in D.TOWN_BUILDS["戰車工坊"].cost.size() + 1:  # 升級面板寫的數字和真的套用的一樣
		var built_wagon := Sim.new()
		built_wagon.reset(1)
		var bare := built_wagon.beast_max
		Meta.wagon(built_wagon, lv)
		check(Meta.build_gives({}, "戰車工坊", lv).map(func(row: Array) -> String: return row[1]) == ["Lv%d" % (built_wagon.wagon_lv + 1), Meta.percent("+", snappedf(built_wagon.beast_max / bare - 1.0, 0.01)), Meta.percent("-", built_wagon.beast_armor), str(built_wagon.cargo_cap), str(built_wagon.slots)], "戰車工坊 Lv%d: 面板寫的和實際套用的一樣" % lv)
	for job: Array in [["伐木場", "伐木工", 0], ["採石場", "採石工", 1]]:
		var made := {"build": {job[0]: 2}, "jobs": {job[1]: 3}}
		check(Meta.build_gives(made, job[0], 2)[1] == ["3 位%s合計" % job[1], str(Meta.haul(made, 0, 0)[job[2]])], "%s: 面板寫的合計和真的帶回的一樣" % job[0])
	check(town.build["城牆"] == D.TOWN_BUILDS["城牆"].cost.size() and Meta.build_cost(town, "城牆").is_empty(), "城牆升到滿級就不能再升")
	for i in 9:
		Meta.build(town, "戰車工坊")
	check(town.build["戰車工坊"] == 4, "戰車最高 Lv5 (戰車工坊升 4 次)")
	var plain := fresh()
	check(plain.slots == 4 and plain.beast_armor == 0.0, "沒蓋戰車工坊: 戰車 Lv1, 4 個塔位, 不減傷")
	var counts := []
	for lv in 5:
		var car := fresh()
		Meta.wagon(car, lv)
		counts.append(car.slots)
	check(counts == [4, 5, 6, 7, 8], "戰車每升一級多一個塔位")
	var big := fresh()
	Meta.wagon(big, 4)
	check(is_equal_approx(big.beast_max, D.BEAST_HP * 1.4) and big.beast_hp == big.beast_max, "戰車 Lv5: 巨獸血量 +40%")
	big.hero = big.slot_pos(7)
	big.stored = 999
	check(big.slot_near_hero() == 7 and big.build("箭塔"), "多出來的塔位可以蓋塔")
	plain.hero = plain.beast + D.WAGON_SLOTS[0][4]
	check(plain.slot_near_hero() == -1, "戰車 Lv1 不能用還沒開的塔位")
	check_wagon_slots()
	var hurt := []
	for lv in [0, 4]:
		var car := fresh()
		Meta.wagon(car, lv)
		car.beast_hp = 1000.0
		car.hero = Vector2(0, 2000)
		add(car, "爬行者", car.beast + Vector2(D.WAGON_BODY[lv].get_center().x, D.WAGON_BODY[lv].end.y + D.ENEMIES["爬行者"].size + 2.0))
		for k in 10:
			car.step(0.1, Vector2.ZERO)
		hurt.append(1000.0 - car.beast_hp)
	check(hurt[0] > 0.0 and is_equal_approx(hurt[1], hurt[0] * 0.8), "戰車 Lv5: 巨獸受到的傷害 -20%")
	var job := fresh()
	job.hero = job.beast + D.WORKBENCH
	job.stored = 999
	job.wood = 40
	job.stone = 30
	job.beast_hp = 100.0
	check(job.build("箭塔") and is_equal_approx(job.beast_hp, 100.0 + D.BEAST_HP * D.REPAIR) and job.wood == 34 and job.towers.is_empty(), "站在馬車的木頭堆旁按 1: 花 6 木頭修車, 不會蓋塔")
	check(job.build("砲塔") and job.rails == 1 and is_equal_approx(job.beast_max, D.BEAST_HP * 1.1) and job.wood == 26 and job.stone == 22, "按 2: 花木頭石頭加護欄, 巨獸血量上限 +10%")
	check(job.build("冰霜塔") and job.slots == 5 and job.wood == 14 and job.stone == 7, "按 3: 加一個塔位")
	check(not job.build("砲塔") and job.rails == 1 and Game.build_block(job, "砲塔").contains("石頭不夠"), "木頭石頭不夠就做不成, 會講還差多少")
	check(not job.build("雷塔") and Game.build_block(job, "雷塔") == "", "4～6 鍵沒有工事")
	job.wood = 999
	job.stone = 999
	for i in 5:
		job.build("砲塔")
	check(job.rails == D.RAIL_MAX, "護欄一局最多加 %d 次" % D.RAIL_MAX)
	job.build("冰霜塔")
	check(job.slots == 5 and not job.build("冰霜塔") and Game.build_block(job, "冰霜塔").contains("最多 5 格"), "戰車 Lv1 甲板小, 加塔位最多到 5 格")
	job.hero = job.slot_pos(4)
	check(job.build("箭塔") and job.towers.size() == 1, "工事加的塔位可以蓋塔")
	job.hero = job.beast + D.WORKBENCH + Vector2(D.WORK_REACH + 5.0, 0)
	check(not job.build("箭塔"), "離木頭堆太遠就不是工事")
	# 新手提示「木頭石頭夠了」: 要真的有一項做得成才講 (錢夠但戰車滿血不用修、護欄加滿、塔位已滿都不算)
	var WorksRules = load("res://logic/works.gd")
	var tip := fresh()
	tip.wood = D.WORKS["修車"].cost[0]
	tip.stone = 0
	check(not WorksRules.affordable(tip), "工事提示: 只夠修車、但戰車沒受傷, 不講")
	tip.beast_hp -= 100.0
	check(WorksRules.affordable(tip), "工事提示: 夠修車、戰車有受傷, 講")
	tip.beast_hp = tip.beast_max
	tip.wood = 60
	tip.stone = 60
	check(WorksRules.affordable(tip), "工事提示: 夠加護欄, 講")
	tip.rails = D.RAIL_MAX
	tip.slots = D.WAGON_SLOTS[tip.wagon_lv].size()
	check(not WorksRules.affordable(tip), "工事提示: 護欄加滿、塔位已滿、戰車滿血, 木頭石頭再多也不講")
	var Gather = load("res://logic/gather.gd")
	var load_up := fresh()
	check(load_up.cargo_cap == 60, "戰車 Lv1 的馬車木頭、石頭各裝 60")
	load_up.wood = 60
	Gather.load_cargo(load_up, D.TREE_WOOD, 0)
	check(load_up.wood == 60 and load_up.alert.contains("裝滿"), "裝不下的木頭丟掉, 提醒馬車滿了")
	load_up.alert = ""
	Gather.load_cargo(load_up, 0, D.ROCK_STONE)
	check(load_up.stone == D.ROCK_STONE and load_up.alert == "", "石頭還沒滿就照撿, 不提醒")
	Meta.wagon(load_up, 4)
	check(load_up.cargo_cap == 180, "戰車 Lv5 的馬車各裝 180")


# 戰車 Lv1～Lv5 由小變大 (D-032 提議中): 每一級的塔位都在那一級的甲板上, 車身跟著車長, 小車塔位上限比較少
func check_wagon_slots() -> void:
	var Sprites = load("res://view/sprites.gd")
	var Enemies = load("res://logic/enemies.gd")
	check(D.WAGON_SLOTS.size() == 5 and D.WAGON_BODY.size() == 5 and Sprites.WAGON_LV_AT.size() == 5, "戰車五級各有一組塔位、車身、圖的位置")
	check(D.WAGON_SLOTS.map(func(row: Array) -> int: return row.size()) == [5, 6, 7, 8, 8], "塔位上限: 每一級比一開始多一格, 最多 8 格")
	# 凱昀 12/23: 畫面上每格像素一樣粗 -> 戰車圖載入時換成一格 2, 畫面上一樣大; 1 格的細線換完還是 1 格
	var px_line := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	px_line.fill(Color(0.8, 0.6, 0.4))
	for y in 4:
		px_line.set_pixel(1, y, Color(0.1, 0.1, 0.1))
	var px_small: Image = Sprites.shrink34(px_line)
	var px_dark := 0
	for x in 3:
		px_dark += 1 if px_small.get_pixel(x, 0).get_luminance() < 0.3 else 0
	check(px_small.get_size() == Vector2i(3, 3) and px_dark == 1, "4×4 縮成 3×3: 1 格寬的深色線還是 1 格寬 (%d)" % px_dark)
	var px_horse: Image = Sprites.regrid(Image.create(16, 16, false, Image.FORMAT_RGBA8), 3.0)
	check(px_horse.get_size() == Vector2i(24, 24), "16 像素放大 3 倍的馬換成 24 像素放大 2 倍 (一樣 48 大)")
	var fronts := []
	for lv in 5:
		var image := Image.load_from_file(ProjectSettings.globalize_path(Sprites.SHEETS["wagon%d" % (lv + 1)]))
		var at: Vector2 = Sprites.WAGON_LV_AT[lv]
		var used := image.get_used_rect()
		fronts.append(at.x + used.end.x * Sprites.WAGON_LV_SCALE)
		var row: Array = D.WAGON_SLOTS[lv]
		var bad := []
		for i in row.size():
			for dx in [-16.0, 0.0, 16.0]:  # 塔位的石座 (寬 42) 左右兩邊和中間都要踩在車上
				var px: Vector2 = ((row[i] + Vector2(dx, 0) - at) / Sprites.WAGON_LV_SCALE).floor()
				if px.x < 0 or px.y < 0 or px.x >= image.get_width() or px.y >= image.get_height() or image.get_pixelv(Vector2i(px)).a < 0.5:
					bad.append(i)
			if not D.WAGON_BODY[lv].has_point(row[i]):
				bad.append(i)
			for k in i:
				if row[i].distance_to(row[k]) < 32.0:
					bad.append(i)
		check(bad.is_empty(), "戰車 Lv%d 的塔位都在車上, 彼此不疊在一起 (有問題的: %s)" % [lv + 1, str(bad)])
		var car := fresh()
		Meta.wagon(car, lv)
		check(car.wagon_lv == lv and car.slots <= row.size() and Enemies.body(car)[0] == D.WAGON_BODY[lv], "戰車 Lv%d: 塔位和車身用這一級的" % (lv + 1))
		car.hero = car.slot_pos(car.slots - 1)
		check(car.slot_near_hero() == car.slots - 1, "戰車 Lv%d: 站在最後一格塔位上選得到那一格" % (lv + 1))
		car.wood = 999
		car.stone = 999
		car.hero = car.beast + D.WORKBENCH
		for k in 3:
			car.build("冰霜塔")
		check(car.slots == row.size(), "戰車 Lv%d: 局內加塔位加到 %d 格就停" % [lv + 1, row.size()])
	check(fronts.all(func(x: float) -> bool: return absf(x - fronts[4]) <= 3.0), "每一級戰車的車頭都對到同一處接馬車: %s" % str(fronts))
	var near := fresh()
	near.hero = near.slot_pos(1).lerp(near.slot_pos(3), 0.6)  # 兩格中間偏 3
	check(near.slot_near_hero() == 3, "小車塔位排得近: 兩格都夠近時選最近的那格")


# 素材圖對照表 (view/sprites.gd): 名字要是遊戲裡真的有的, 圖檔要在, 格子不能超出圖, 怪的圖要蓋得住碰撞大小
# 12/15 試玩: 2 人拉遠、分割畫面時螢火蟲、灰燼亂跑 -> 粒子繞回固定的世界格子, 不管鏡頭看哪裡、看多大都在同一個地方
func check_weather() -> void:
	var W = load("res://view/weather.gd")
	var base := Vector2(0.3, 0.7)
	var vel := Vector2(4.0, -3.0)
	var here: Vector2 = W.loop_in(base, vel, 12.5, Rect2(Vector2.ZERO, W.TILE))
	var next: Vector2 = W.loop_in(base, vel, 12.5, Rect2(Vector2(1, -2) * W.TILE, W.TILE))
	check(next - here == Vector2(1, -2) * W.TILE, "粒子在每塊世界格子裡的位置一樣 (釘在世界上)")
	var one: Array = W.tiles([Rect2(-10, -10, 20, 20)] as Array[Rect2])
	check(one.size() == 4 and one.has(Vector2i(-1, -1)) and one.has(Vector2i(0, 0)), "看得到的範圍跨四塊格子就畫四塊")
	var two: Array = W.tiles([Rect2(10, 10, 100, 100), Rect2(50, 50, 100, 100)] as Array[Rect2])
	check(two == [Vector2i(0, 0)], "兩個畫面重疊的格子只畫一次")
	var Calendar = load("res://logic/calendar.gd")  # 天氣和王城一樣 (D-081 提議中)
	var kinds := {}
	for d in 120:
		var clock := d + 0.69
		W.leave(clock)
		kinds[Calendar.weather(clock)] = true
		check(W.sky_at("王國平原", 1, false, 50.0) == Calendar.sky(clock), "剛出城的天氣和王城一樣 (第 %d 天)" % d)
		check(W.sky_at("灰燼荒原", 1, false, 50.0) == [0.0, 0.0, 0.0, 0.0], "灰燼荒原不下雨雪")
	check(kinds.size() == 5, "四季走一輪, 五種天氣都遇得到 %s" % [kinds.keys()])
	var times := []
	for d in range(2, D.NIGHTS_TO_WIN + 1):
		times.append_array([W.clock_of(d, false, D.DAY_LEN), W.clock_of(d, false, 0.0), W.clock_of(d, true, D.NIGHT_LEN), W.clock_of(d, true, 0.0)])
	check(range(1, times.size()).all(func(i: int) -> bool: return times[i] >= times[i - 1] - 0.001) and times[0] > W.left and floorf(W.clock_of(4, false, 50.0)) == floorf(Calendar.returned(W.left, 4)), "野外的時間一直往前走, 日期和回城時一樣 %s" % [times])
	for left in [26.69, 29.3, 29.69, 36.69, 39.69]:  # 一局打到下一季: 天氣留在草木穿的那一季
		W.leave(left)
		var worn: int = Calendar.worn(left)
		var odd := []
		for d in range(2, 25):
			for t in [0.0, D.DAY_LEN / 2.0, D.DAY_LEN]:
				var sky: Array = W.sky_at("王國平原", d, false, t)
				if worn == 3 and sky[1] > 0.0 or worn != 3 and sky[2] > 0.0:
					odd.append(d)
		check(odd.is_empty(), "野外的天氣和草木同一季 (第 %s 天出城, 不對的日子 %s)" % [left, odd])
	check(Calendar.worn(29.1) == 2 and Calendar.worn(29.9) == 3 and Calendar.worn(39.9) == 0, "換季那天: 王城換了一半以上, 野外就算下一季")
	W.leave(Calendar.START)


func check_sprites() -> void:
	var Sprites = load("res://view/sprites.gd")
	var sizes := {}
	var pixels := {}  # 整張圖幾個像素 (V2 一格一格的動畫圖用)
	for id in Sprites.SHEETS:
		var image := Image.load_from_file(ProjectSettings.globalize_path(Sprites.SHEETS[id]))
		check(image != null and not image.is_empty(), "素材圖檔讀得到 " + id)
		if image != null:
			sizes[id] = image.get_size() / Sprites.CELL
			pixels[id] = image.get_size()
	var names := {"英雄": D.HEROES, "敵人": D.ENEMIES, "採集": D.HEROES, "塔": D.TOWERS, "進化塔": D.TOWERS, "道具": D.PICKUP_WEIGHTS, "射擊": D.WEAPONS.merged(D.TOWERS)}
	var decor := {}
	for i in Sprites.DECOR.size():
		decor[i] = Sprites.DECOR[i]
	var field := {"破屋": Sprites.RUIN_V2, "神龕": Sprites.ODD_SITES["神龕"], "破石像": Sprites.ODD_SITES["破石像"]}  # V2 野外: 每張地圖的樹、裝飾都要在圖裡面
	for m in D.MAPS:
		check(Sprites.TREES.has(m) and Sprites.DECOR_BY_MAP.has(m), "%s有自己的樹和路邊裝飾" % m)
		for i in Sprites.TREES.get(m, []).size():
			field["%s樹%d" % [m, i]] = Sprites.TREES[m][i]
		for i in Sprites.DECOR_BY_MAP.get(m, []).size():
			field["%s裝飾%d" % [m, i]] = Sprites.DECOR_BY_MAP[m][i]
		for i in Sprites.LANDMARKS.get(m, []).size():
			field["%s地標%d" % [m, i]] = Sprites.LANDMARKS[m][i]
	for k in Sprites.RESOURCE_ICONS:
		field[k] = Sprites.RESOURCE_ICONS[k]
	var tables := {"英雄": Sprites.HEROES, "敵人": Sprites.ENEMIES, "塔": Sprites.TOWERS, "道具": Sprites.PICKUPS, "物件": Sprites.ITEMS, "進化塔": Sprites.TOWERS_EVO, "養分包": {"養分包": Sprites.NUTRIENT_PACK}, "射擊": Sprites.SHOTS, "人物": Sprites.PEOPLE, "裝飾": decor, "野外": field, "採集": Sprites.HERO_GATHER, "碎屑": Sprites.CHIPS, "倒下": Sprites.FELL, "樹樁": Sprites.STUMPS}
	for group in tables:
		for id in tables[group]:
			var img: Dictionary = tables[group][id]
			check(not names.has(group) or names[group].has(id), "素材對照表的名字遊戲裡有: %s %s" % [group, id])
			var inside: bool
			if img.has("frame"):  # V2: 一排 frames 格, 每格 frame 大
				var strip := Vector2i(img.frame.x * int(img.get("frames", 1)), img.frame.y)
				inside = pixels.has(img.sheet) and strip.x <= pixels[img.sheet].x and strip.y <= pixels[img.sheet].y
			else:
				inside = sizes.has(img.sheet) and img.cell.x >= 0 and img.cell.y >= 0 and img.cell.x < sizes[img.sheet].x and img.cell.y < sizes[img.sheet].y
			check(inside and int(img.scale) >= 1, "素材對照表的格子在圖裡面: %s %s" % [group, id])
	# 12/15 八格版 (#255): 英雄、怪、人物的格數和圖一樣寬 (舊的 4 格圖配 8 格會播到空白)
	for group in ["英雄", "敵人", "人物"]:
		for id in tables[group]:
			var img: Dictionary = tables[group][id]
			if not img.has("frames"):
				continue  # 籠子不會動
			var want := 10 if group == "英雄" else 4 if group == "人物" and D.JOBS.has(id) else 8  # 王城的工人 (農夫、礦工...) 是 4 格走路
			check(int(img.get("frames", 1)) == want and pixels.get(img.sheet, Vector2i.ZERO) == Vector2i(img.frame.x * want, img.frame.y), "%s %s 是 %d 格、圖剛好 %d 格寬" % [group, id, want, want])
	var lamp: Dictionary = load("res://view/units.gd").LANTERN_IMG["油燈"]
	check(pixels.get(lamp.sheet, Vector2i.ZERO) == Vector2i(lamp.frame.x * lamp.frames, lamp.frame.y) and Sprites.KEEP_FINE.has(lamp.sheet), "手提油燈的圖是 4 格、16 像素高不再粗化")
	for w in D.WEAPONS:
		check(Sprites.WEAPON_ICON_FILES.has(w), "%s有 V2 圖示" % w)
	for w in Sprites.WEAPON_ICON_FILES:
		for end in ["", "_evo"]:
			check(Sprites.SHEETS.has("v2_icon_" + Sprites.WEAPON_ICON_FILES[w] + end), "%s的圖示檔有登記 %s" % [w, end])
	for id in Sprites.ENEMIES:
		var img: Dictionary = Sprites.ENEMIES[id]
		var across: float = Sprites.side(img)
		var most: float = D.ENEMIES[id].size * 2.0 * 1.7 if img.has("frame") else D.ENEMIES[id].size * 2.0 + Sprites.CELL  # V2 的圖畫得比較飽滿, 可以大一點
		check(across >= D.ENEMIES[id].size * 2.0 and across <= most, "%s的圖和碰撞大小相稱" % id)
	var Ground = load("res://view/ground.gd")
	for m in D.MAPS:
		check(Ground.LOOKS.has(m), "%s有自己的地面樣子" % m)
		check(not Ground.WILDS.has(m) or ["ground", "path"].all(func(part: String) -> bool: return ResourceLoader.exists("res://assets/field/%s_%s.png" % [Ground.WILDS[m], part])), "%s的地面和路的圖都在" % m)
	for look in Ground.LOOKS.values():
		for c in look.cells + look.extra:
			check(c[0].x < sizes["town"].x and c[0].y < sizes["town"].y, "地面的格子在圖裡面")
	Sprites.on = true
	check(not Sprites.pick(Sprites.ENEMIES, "爬行者").is_empty(), "素材圖開著時查得到爬行者的圖")
	check(Sprites.pick(Sprites.ENEMIES, "沒有這種怪").is_empty(), "對照表沒有的名字查不到圖 (畫色塊)")
	Sprites.on = false
	check(Sprites.pick(Sprites.ENEMIES, "爬行者").is_empty(), "素材圖關掉時一律查不到圖 (全部畫色塊)")
	Sprites.on = true
	check(is_equal_approx(Ground.wave(0, 37), Ground.wave(Ground.SIZE, 37)) and is_equal_approx(Ground.wave(81, 0), Ground.wave(81, Ground.SIZE)), "草地的深淺一大塊接得起來 (左右、上下邊一樣)")
	check(Ground.slim(Image.create(420, 2400, false, Image.FORMAT_RGBA8)).get_size() == Vector2(210, 1200), "粗化過的水圖邊長是偶數: 存一半大小 (畫的時候放大回去)")
	check(Ground.slim(Image.create(99, 94, false, Image.FORMAT_RGBA8)).get_size() == Vector2(99, 94), "邊長是奇數的照原大小存 (縮一半會差一格)")
	check(Ground.VENT_FIRE.get_size() == Vector2(72 * Ground.VENT_FRAMES, 64) and Ground.VENT_LAVA.get_size() * Ground.SCALE == Ground.VENT_SIZE * Vector2(2, 1), "火裂縫的火和岩漿的圖, 格數和大小對得上")
	var Units = load("res://view/units.gd")
	var BeastView = load("res://view/beast.gd")
	var DrawView = load("res://view/draw.gd")
	var dep_tree := Rect2(-40, -100, 80, 110)  # 大樹的圖佔的方框 (腳底在 y = 10)
	var dep_heroes: Array[Vector2] = [Vector2(0, -40), Vector2(300, 0)]
	var dep_holes: Array[Vector2] = DrawView.holes_for(dep_tree, dep_heroes)
	check(dep_holes.size() == 1 and dep_holes[0].x == 0.0, "英雄走到樹後面: 擋住他的樹要在他身上挖一圈半透明, 離很遠的人不挖 (%s)" % [dep_holes])
	check(DrawView.holes_for(dep_tree, [] as Array[Vector2]).is_empty(), "沒有人被擋住時整棵樹照原樣畫")
	var kicked := Sim.Tower.new()
	kicked.kind = "箭塔"
	kicked.cd = -0.3
	var kicks := [BeastView.kick(kicked, 10.0)]
	kicked.cd = 0.8  # 開火: 冷卻重新算
	kicks.append(BeastView.kick(kicked, 10.0))
	kicked.cd = 0.7
	kicks.append(BeastView.kick(kicked, 10.0 + BeastView.KICK_TIME * 0.5))
	kicks.append(BeastView.kick(kicked, 10.0 + BeastView.KICK_TIME))
	check(kicks[0] == 0.0 and kicks[1] == 1.0 and is_equal_approx(kicks[2], 0.5) and kicks[3] == 0.0, "塔開火時往下頓一下再彈回來 (%s)" % [kicks])
	kicked.kind = "修補塔"
	kicked.cd = 5.0
	check(BeastView.kick(kicked, 50.0) == 0.0, "修補塔補血不頓")
	var turner := RefCounted.new()
	var turns := [Units.facing(turner, -30.0), Units.facing(turner, 3.0), Units.facing(turner, -2.0), Units.facing(turner, Units.TURN_GAP + 1.0), Units.facing(turner, -1.0)]
	check(turns == [true, true, true, false, false], "怪的目標在正上正下時不會左右翻來翻去, 偏到另一邊夠遠才轉身 (%s)" % [turns])
	# 所有的圖合成一大張: 每張各有自己的位置、不重疊, 太大的不放
	var Atlas = load("res://view/sprites.gd")
	var kept := [Atlas.atlas, Atlas.spots]
	Atlas.spots = {}
	var pieces := {"太寬": Image.create(Atlas.ATLAS, 4, false, Image.FORMAT_RGBA8)}
	for i in 40:
		pieces[i] = Image.create(100 + i * 9, 20 + i % 7 * 10, false, Image.FORMAT_RGBA8)
	Atlas.pack(pieces)
	var boxes: Array = Atlas.spots.keys().map(func(k: int) -> Rect2: return Rect2(Atlas.spots[k], pieces[k].get_size() + Vector2i.ONE))
	var fits := func(i: int) -> bool: return Rect2(0, 0, Atlas.ATLAS, Atlas.ATLAS).encloses(boxes[i]) and not range(i).any(func(j: int) -> bool: return boxes[i].intersects(boxes[j]))
	check(boxes.size() == 40 and range(40).all(fits), "合成的大圖: 40 張各有位置、不重疊、不超出去, 太寬的不放 (放了 %d 張)" % boxes.size())
	var off := 0  # 不會動的東西: 左上角一定落在 2×2 的格子上, 而且最多只挪 1 單位
	for i in 200:
		var img := {frame = Vector2i(9 + i % 7, 9 + i % 5), scale = 2, offset = Vector2(i % 3, -i % 4)}
		var from := Vector2(i * 7.37 - 700.0, i * -3.91 + 300.0)
		var to: Vector2 = Atlas.snug(img, from)
		var corner: Vector2 = (to + img.offset).round() - (Atlas.dims(img) / 2.0).round()
		if corner.posmod(2.0) != Vector2.ZERO or (to - from).abs() > Vector2.ONE * 1.01:
			off += 1
	check(Atlas.snug({}, Vector2(3, 5)) == Vector2(3, 5), "像素格子: 沒有素材圖的不挪")
	check(off == 0, "像素格子: 不會動的東西都對齊 2×2 (沒對齊的 %d 個)" % off)
	Atlas.atlas = kept[0]
	Atlas.spots = kept[1]
	var strider = Units.Mind.new()
	var gone := []
	for step: Array in [[1, 0.0], [1, 9.0], [2, 5.0], [3, 500.0], [5, 505.0]]:  # [第幾幀, 走到哪]: 同一幀問兩次、走 5、被傳送、有一幀沒畫到
		Units.tick = step[0]
		gone.append(Units.gone(strider, Vector2(step[1], 0), 7.0))
	check(gone == [7.0, 7.0, 12.0, 52.0, 7.0], "怪走過多遠: 同一幀只算一次, 被傳送最多算 40, 離開畫面再回來重新算 (%s)" % [gone])
	for kind in Units.MOVES:
		check(D.ENEMIES.has(kind), "走路動作表裡的怪存在: " + kind)
		var move: Dictionary = Units.MOVES[kind]
		var l = Units.look(kind)
		check(l.hop == move.hop and l.pace == move.pace and l.sway == move.sway, "畫怪時記下來的走路動作和表上一樣 (跳多高、步伐、左右扭): " + kind)
	# 一天的光線 (view/night.gd): [暗, 橘, 天亮的光]
	var Night = load("res://view/night.gd")
	check(Night.phase(false, D.DAY_LEN * 0.5, 100.0) == [0.0, 0.0, 0.0], "白天中午: 不暗、不橘")
	var dusk: Array = Night.phase(false, 10.0, 100.0)
	check(dusk[1] > 0.3 and dusk[0] == 0.0, "傍晚先偏橘, 還沒變暗")
	check(Night.phase(false, 0.0, 100.0)[0] == 1.0 and Night.phase(true, D.NIGHT_LEN, 0.0)[0] == 1.0, "白天結束時已經全暗, 接上夜晚")
	check(Night.phase(true, D.NIGHT_LEN, 0.0)[1] == 1.0 and Night.phase(true, D.NIGHT_LEN - 10.0, 0.0)[1] == 0.0, "入夜後橘色幾秒內退掉")
	check(Night.phase(false, D.DAY_LEN, 0.0)[0] == 1.0, "天亮的第一瞬間還是暗的 (接著夜晚, 不會跳一下)")
	var dawn: Array = Night.phase(false, D.DAY_LEN - 0.75, Night.DAWN * 0.25)
	check(dawn[2] > 0.9 and dawn[0] < 0.5, "天亮沒多久: 亮一下, 暗的退掉大半")
	check(Night.phase(false, D.DAY_LEN - Night.DAWN, Night.DAWN) == [0.0, 0.0, 0.0], "天亮的過場結束: 回到一般的白天")
	# 天色 (D-067 提議中): 陽光顏色一路連續地變, 夕陽接手時不染; 月亮在天黑、天亮的交界不會跳
	var Skies = Night.Skies
	var worst := 0.0
	for i in 200:
		worst = maxf(worst, (Skies.tone(i / 200.0)[0] - Skies.tone((i + 1) / 200.0)[0]).length())
	check(worst < 0.03 and Skies.tone(1.0)[0] == Vector3.ONE and Skies.tone(0.02)[0].z > Skies.tone(0.02)[0].y + 0.1 and Skies.tone(0.13)[0].x > Skies.tone(0.13)[0].z + 0.15 and absf(Skies.tone(0.45)[0].x - Skies.tone(0.45)[0].z) < 0.05, "天色: 天剛亮偏紫、早上暖、中午不染、天黑前交給夕陽, 中間沒有突然變色 (最大一步 %.3f)" % worst)
	var sky := fresh()
	for day in [1, 3, 5, 7]:
		sky.day = day
		sky.night = false
		sky.clock = 0.0
		var before: Array = Skies.moon(sky)
		sky.night = true
		sky.clock = D.NIGHT_LEN
		var rise: Array = Skies.moon(sky)
		sky.clock = 0.0
		var fall: Array = Skies.moon(sky)
		sky.night = false
		sky.day = day + 1
		sky.clock = D.DAY_LEN
		check(before == rise and fall == Skies.moon(sky) and rise[0] == 0.0 and fall[0] == 1.0, "天色: 第 %d 晚的月亮從頭走到尾, 天黑和天亮的那一刻不會跳" % day)
	# 鏡頭震動 (view/cam.gd): 有上限, 沒震動時不動
	var Cam = load("res://view/cam.gd")
	check(Cam.offset(0.0, 1.23) == Vector2.ZERO, "沒有震動時鏡頭不晃")
	var most := 0.0
	for i in 200:
		most = maxf(most, Cam.offset(12.0, i * 0.016).length())
		most = maxf(most, Cam.offset(999.0, i * 0.016).length())
	check(most > 2.0 and most <= Cam.SHAKE_MAX * 1.3, "震動再大, 鏡頭也只晃幾個像素")
	check_split()


# 2 人的鏡頭 (view/split.gd): 靠近共用一個畫面, 離遠用一條跟著兩人相對位置轉的斜線分成兩塊
func check_split() -> void:
	var Split = load("res://view/split.gd")
	var screen := Vector2(1280, 800)
	var o := Vector2(3000, 200)
	check(Split.ratio(o, o + Vector2(810, 0), screen) < 1.0 and Split.ratio(o, o + Vector2(830, 0), screen) > 1.0, "左右離超過 0.64 個畫面寬才拉遠")
	check(Split.ratio(o, o + Vector2(0, -390), screen) < 1.0 and Split.ratio(o, o + Vector2(0, -410), screen) > 1.0, "上下離超過半個畫面高才拉遠")
	check(is_equal_approx(Split.ratio(o, o + Vector2(700, 300), screen), Split.ratio(o + Vector2(700, 300), o, screen)), "誰在哪一邊門檻都一樣")
	var both: Array = Split.focus(o, o + Vector2(400, 100), screen)
	check(both[0] == o + Vector2(200, 50) and both[1] == both[0], "共用: 兩個鏡頭都看兩人中間")
	# 剛好在門檻上: 分割前後鏡頭是同一個位置, 所以分開、合起來畫面不會跳
	var edge := o + Vector2(640.5, 0)
	both = Split.focus(o, edge, screen)
	check(both[0].distance_to((o + edge) / 2.0) < 1.0 and both[1].distance_to((o + edge) / 2.0) < 1.0, "剛過門檻: 兩個鏡頭還在兩人中間 (%s %s)" % [both[0], both[1]])
	var jump := 0.0
	var was: Array = Split.focus(o, o + Vector2(500, 200), screen)
	for i in 200:
		var now: Array = Split.focus(o, o + Vector2(500 + i * 4.0, 200 + i * 3.0), screen)
		jump = maxf(jump, maxf(was[0].distance_to(now[0]), was[1].distance_to(now[1])))
		was = now
	check(jump < 6.0, "兩人慢慢走遠, 鏡頭不會跳 (一步最多移 %.1f)" % jump)
	# 分割後: 每個人在螢幕上固定離正中間四分之一個畫面, 方向就是他實際的方位
	var cases := [[Vector2(2000, 0), "2P 在右"], [Vector2(-2000, 0), "2P 在左"], [Vector2(0, 1500), "2P 在下"], [Vector2(-1400, -900), "2P 在左上"], [Vector2(1300, 1100), "2P 在右下"]]
	for one: Array in cases:
		var b: Vector2 = o + one[0]
		both = Split.focus(o, b, screen)
		var p1: Vector2 = Split.place(o, both[0], screen)
		var p2: Vector2 = Split.place(b, both[1], screen)
		var toward: Vector2 = Split.normal(o, b, screen)
		check((p1 + p2).distance_to(screen) < 0.01, "%s: 兩人在螢幕上對稱 (%s %s)" % [one[1], p1, p2])
		check((p2 - screen / 2.0).normalized().dot((one[0] as Vector2).normalized()) > 0.85, "%s: 2P 的畫面就在他實際所在的那一側 (%s)" % [one[1], p2])
		check(Split.owns(p2, 1, screen, toward) and Split.owns(p1, 0, screen, toward) and not Split.owns(p1, 1, screen, toward), "%s: 每個人都落在自己那一塊裡" % one[1])
		check(Rect2(Vector2.ZERO, screen).grow(-150.0).has_point(p1) and Rect2(Vector2.ZERO, screen).grow(-150.0).has_point(p2), "%s: 兩人都離螢幕邊緣夠遠 (%s %s)" % [one[1], p1, p2])
	check(Split.normal(o, o + Vector2(2000, 0), screen).distance_to(Vector2.RIGHT) < 0.001 and Split.normal(o, o + Vector2(-2000, 0), screen).distance_to(Vector2.LEFT) < 0.001, "2P 在左邊時他那一塊就在左邊 (不會固定右邊)")
	check(Split.strength(o, o + Vector2(400, 0), screen) == 0.0 and Split.strength(o, o + Vector2(3000, 0), screen) == 1.0, "分隔線: 共用時沒有, 離遠了完全浮現")

	var sp = Split.new()
	var a := o + Vector2(-150, 40)
	var b2 := o + Vector2(150, -40)
	sp.plan(a, b2, screen, 1.0 / 60.0)
	check(not sp.active() and sp.mix() == 0.0, "兩人靠近: 不分割")
	check(sp.eyes()[0] == o and sp.eyes()[1] == o, "兩人靠近: 鏡頭在兩人中間")
	jump = 0.0
	was = sp.eyes()
	for i in 360:
		b2 = b2.move_toward(a + Vector2(1500, 300), 5.0)  # 2P 用走的走遠
		sp.plan(a, b2, screen, 1.0 / 60.0)
		var now: Array = sp.eyes()
		jump = maxf(jump, maxf(was[0].distance_to(now[0]), was[1].distance_to(now[1])))
		was = now
	check(sp.active() and sp.mix() > 0.0, "走遠: 分割")
	check(jump < 60.0, "分開的過程鏡頭是滑過去的 (一幀最多移 %.1f)" % jump)
	check(is_equal_approx(sp.zoom(), Split.ZOOM_OUT), "分割後兩個畫面維持拉遠的倍率")
	check(Split.place(a, was[0], screen, sp.zoom()).distance_to(screen / 2.0 - Split.lean(a, b2, sp.seen()) * sp.zoom()) < 2.0, "分割後 1P 在自己那一塊的中間")
	# 先拉遠再分割: 走到原本的分割門檻時只拉遠不分割, 拉到底才分割; 分割那一刻兩個鏡頭還在兩人中間 (不跳)
	var zp = Split.new()
	zp.plan(o, o + Vector2(900, 0), screen, 1.0 / 60.0)
	check(not zp.active() and zp.zoom() < 1.0 and zp.zoom() > Split.ZOOM_OUT, "走遠一點: 先拉遠, 不分割 (倍率 %.2f)" % zp.zoom())
	var at_edge: float = 2.0 * screen.x * Split.REACH.x / Split.ZOOM_OUT
	zp.plan(o, o + Vector2(at_edge - 2.0, 0), screen, 1.0 / 60.0, true)
	check(not zp.active() and zp.zoom() - Split.ZOOM_OUT < 0.01, "拉到最遠還沒分割 (倍率 %.3f)" % zp.zoom())
	zp.plan(o, o + Vector2(at_edge + 2.0, 0), screen, 1.0 / 60.0, true)
	check(zp.active() and zp.eyes()[0].distance_to(o + Vector2(at_edge / 2.0, 0)) < 3.0, "再遠才分割, 分割那一刻鏡頭還在兩人中間")
	zp.plan(o, o + Vector2(200, 0), screen, 1.0 / 60.0, true)
	check(zp.zoom() == 1.0, "靠近: 倍率回到 1")
	sp.rest()
	check(not sp.active() and sp.mix() == 0.0, "不是 2 人: 關掉")
	sp.plan(a, a + Vector2(2000, 0), screen, 1.0 / 60.0)
	check(sp.active() and sp.mix() == 1.0, "新的一局一開始就離很遠: 直接是分割")


# 共鳴 (實驗): 英雄在巨獸旁時, 塔和配對的武器互相加強
func check_resonance() -> void:
	var Resonance = load("res://logic/resonance.gd")
	var Towers = load("res://logic/towers.gd")
	var Weapons = load("res://logic/weapons.gd")
	var paired := {}
	for kind in D.RESONANCE:
		check(D.TOWERS.has(kind), "共鳴表的塔存在: " + kind)
		for w in D.RESONANCE[kind]:
			check(D.WEAPONS.has(w) and not paired.has(w), "共鳴表的武器存在、只配一種塔: " + w)
			paired[w] = kind
	check(paired.size() == D.WEAPONS.size() and D.RESONANCE.size() == D.TOWERS.size(), "每把武器、每種塔都有共鳴對象")
	var s := fresh()
	s.weapons = {"飛刀": 3, "寒霜": 2}
	s.hero = s.beast + Vector2(100, 0)
	check(is_equal_approx(Resonance.weapon_mul(s, "飛刀"), 1.0) and is_equal_approx(Resonance.tower_mul(s, "箭塔"), 1.0 + D.RESONANCE_TOWER * 3), "沒有箭塔時飛刀不加強; 箭塔照飛刀等級加強")
	var arrow := Sim.Tower.new()
	arrow.kind = "箭塔"
	arrow.slot = 0
	arrow.lv = 2
	s.towers.append(arrow)
	check(is_equal_approx(Resonance.weapon_mul(s, "飛刀"), 1.0 + D.RESONANCE_WEAPON * 2) and is_equal_approx(Resonance.weapon_mul(s, "寒霜"), 1.0), "2 級箭塔讓飛刀變強, 不影響沒配到的寒霜")
	check(is_equal_approx(Weapons.power_of(s, "飛刀"), s.power * (1.0 + D.RESONANCE_WEAPON * 2)), "武器實際用的傷害倍率有算進共鳴")
	check(Resonance.linked(s).size() == 1, "有配到武器的塔算在共鳴中")
	s.hero = s.beast + Vector2(D.RESONANCE_REACH + 50, 0)
	check(is_equal_approx(Resonance.weapon_mul(s, "飛刀"), 1.0) and is_equal_approx(Resonance.tower_mul(s, "箭塔"), 1.0) and Resonance.linked(s).is_empty(), "英雄離巨獸太遠就沒有共鳴")
	s.hero = s.beast + Vector2(100, 0)
	s.down = 2.0
	check(is_equal_approx(Resonance.weapon_mul(s, "飛刀"), 1.0), "英雄倒下時沒有共鳴")
	s.down = 0.0
	for i in 5:
		var more := Sim.Tower.new()
		more.kind = "箭塔"
		more.slot = i + 1
		more.lv = D.TOWER_MAX_LV
		s.towers.append(more)
	check(is_equal_approx(Resonance.weapon_mul(s, "飛刀"), 1.0 + D.RESONANCE_WEAPON_MAX), "武器的共鳴加成有上限")
	s.evolved = {"飛刀": true}
	check(Resonance.weapon_level(s, "箭塔") == D.RESONANCE_EVOLVED_LV, "進化過的武器算比較高的等級")
	# 塔真的打比較痛: 同一隻怪, 有共鳴和沒共鳴各打一發
	var dealt := []
	for near in [true, false]:
		s = fresh()
		s.weapons = {"飛刀": 5}
		s.weapon_cd = {"飛刀": 999.0}
		s.hero = s.beast + (Vector2(0, 120) if near else Vector2(0, D.RESONANCE_REACH + 200))
		var one := Sim.Tower.new()
		one.kind = "箭塔"
		one.slot = 0
		s.towers.append(one)
		var dummy := add(s, "重甲", Towers.slot_pos(s, 0) + Vector2(-60, -60), 9999.0)
		Towers.run(s, 0.1)
		dealt.append(9999.0 - dummy.hp)
	check(dealt[1] > 0.0 and is_equal_approx(dealt[0], dealt[1] * (1.0 + D.RESONANCE_TOWER * 5)), "箭塔在共鳴時打得比較痛")


# 武器合體 (logic/weapons.gd fuse, D-062 提議中): 兩把進化過的武器開寶箱合成一格, 兩把都照常攻擊, 空出一格
func fuse_tests() -> void:
	var Weapons = load("res://logic/weapons.gd")
	var Chest = load("res://logic/chest.gd")
	var s := fresh()
	s.weapons = {"飛刀": 5, "旋斧": 5, "落雷": 5, "長矛": 5}
	s.evolved = {"飛刀": true}
	Chest.open(s)
	check(s.fused.is_empty(), "合體: 只有一把進化過, 開寶箱不合體 %s" % [s.loot])
	s.loot.clear()
	s.passives = {}
	s.evolved = {"飛刀": true, "落雷": true}
	Levelup.roll(s)
	var fresh_guns := func(sim: Sim) -> Array: return Levelup.pool(sim).filter(func(p: String) -> bool: return D.WEAPONS.has(p) and not sim.weapons.has(p))
	check(fresh_guns.call(s).is_empty() and Weapons.cells(s).size() == 4, "合體前: 四格都滿, 升級不會出現新武器")
	s.picks.clear()
	s.passives[D.EVOLVE_WITH["旋斧"]] = 1
	Chest.open(s)
	check(s.evolved.has("旋斧") and s.fused.is_empty(), "合體: 有武器能進化時先進化")
	s.loot.clear()
	Chest.open(s)
	check(s.fused == {"飛刀": "落雷"} and s.loot == ["落雷＋飛刀 合體成 雷刃"], "合體: 最早進化的兩把合成一格 %s %s" % [s.fused, s.loot])
	check(s.weapons.size() == 4 and Weapons.cells(s) == ["落雷＋飛刀", "旋斧", "長矛"] and fresh_guns.call(s).size() > 0, "合體: 兩把都還在, 只佔一格, 升級又會出現新武器 %s" % [Weapons.cells(s)])
	check(Weapons.partner(s, "飛刀") == "落雷" and Weapons.partner(s, "落雷") == "飛刀" and Weapons.partner(s, "旋斧") == "", "合體: 查得到另一把是誰")
	s.loot.clear()
	Chest.open(s)
	check(s.fused.size() == 1, "合體: 合過的不會再和第三把合")
	s.loot.clear()
	s.weapons["毒池"] = 1
	check(fresh_guns.call(s).is_empty(), "合體: 空出的那一格拿了新武器就又滿了")
	# 兩把照常攻擊, 傷害和合體前一樣; 事件帶著另一把的名字給畫面混色
	var dealt := []
	for on in [false, true]:
		s = fresh()
		s.weapons = {"飛刀": 5, "落雷": 5}
		s.evolved = {"飛刀": true, "落雷": true}
		s.fused = {"飛刀": "落雷"} if on else {}
		var dummy := add(s, "重甲", s.hero + Vector2(100, 0), 99999.0)
		Weapons.attack(s, 0.05)
		dealt.append(99999.0 - dummy.hp)
		var looks := s.shots.map(func(shot: Array) -> String: return shot[2])
		check(looks.has("飛刀+&落雷") == on and looks.has("落雷+&飛刀") == on and looks.has("飛刀+") != on, "合體: 攻擊事件的名字 %s" % [looks])
	check(dealt[0] > 0.0 and dealt[0] == dealt[1], "合體: 兩把都照常打, 傷害和分開時一樣 %s" % [dealt])
	# 105 種組合的名字都不一樣, 也不和現有的武器、進化撞名
	var seen := {}
	var order := D.FUSE_NAME.keys()
	check(order.size() == D.WEAPONS.size() and D.WEAPONS.keys().all(func(w: String) -> bool: return D.FUSE_NAME.has(w)), "合體: 每把武器都有字可以拼名字")
	for i in order.size():
		for j in range(i + 1, order.size()):
			var name: String = Weapons.fuse_name(Weapons.fuse_key(order[j], order[i]))
			check(not seen.has(name) and not D.WEAPONS.has(name) and not D.EVOLVED.values().any(func(e: Array) -> bool: return e[0] == name), "合體: 名字不重複 %s" % name)
			seen[name] = true
	# 多人各自算; 新的一局清掉
	s = fresh()
	s.add_mates(2)
	s.mates[1].weapons = {"寒霜": 5, "十字弩": 5}
	s.mates[1].evolved = {"寒霜": true, "十字弩": true}
	s.chests.append(s.mates[1].hero)
	s.hero += Vector2(-900, 0)
	s.mates[0].hero += Vector2(900, 0)
	s.step(0.01, Vector2.ZERO)
	check(s.mates[1].fused == {"寒霜": "十字弩"} and s.fused.is_empty() and s.mates[0].fused.is_empty() and s.loot == ["3P：寒霜＋十字弩 合體成 冰弩"], "合體: 多人只有開箱那位合體 %s" % [s.loot])
	var progress := Meta.clean({})
	var found := Meta.note_codex(progress, s)
	check(progress.codex.fused == ["寒霜＋十字弩"] and found.has("冰弩") and Meta.clean(progress.duplicate(true)).codex == progress.codex, "合體: 記進圖鑑 %s" % [found])
	s.reset(3)
	check(s.fused.is_empty(), "合體: 新的一局清掉")


# 結算畫面的傷害排行 (Sim.dealt): 每位玩家的每把武器、每種塔各記各的, 只算真的打掉的血
func dealt_tests() -> void:
	var Weapons = load("res://logic/weapons.gd")
	var s := fresh()
	s.weapons = {"飛刀": 1}
	var weak := add(s, "重甲", s.hero + Vector2(100, 0), 3.0)
	s.attack(0.1)
	check(weak.hp <= 0.0 and is_equal_approx(s.dealt.get(Sim.dealt_key(0, "飛刀"), 0.0), 3.0), "飛刀打死一隻 3 血的怪, 傷害記 3 (多出來的不算) %s" % [s.dealt])
	check(s.source == "", "打完就清掉「現在是誰在打」, 震波和地形的傷害不會記到武器頭上")
	var tough := add(s, "重甲", s.hero + Vector2(100, 0), 9999.0)
	s.weapon_cd = {}
	s.attack(0.1)
	var knife: float = s.dealt[Sim.dealt_key(0, "飛刀")]
	check(is_equal_approx(knife, 3.0 + 9999.0 - tough.hp), "同一把武器的傷害一直加上去")
	# 塔另外記
	var one := Sim.Tower.new()
	one.kind = "箭塔"
	one.slot = 0
	s.towers.append(one)
	var dummy := add(s, "重甲", s.slot_pos(0) + Vector2(-60, -60), 9999.0)
	s.hero = s.beast + Vector2(0, 4000)  # 英雄離遠, 只有塔打得到
	s.run_towers(0.1)
	check(is_equal_approx(s.dealt.get(Sim.dealt_key(-1, "箭塔"), 0.0), 9999.0 - dummy.hp) and s.dealt[Sim.dealt_key(0, "飛刀")] == knife, "塔的傷害記在塔, 不算到英雄的武器")
	# 毒池: 放下去之後幾秒的傷害也記在毒池
	s = fresh()
	s.weapons = {"毒池": 1}
	var soak := add(s, "重甲", s.hero + Vector2(100, 0), 9999.0)
	s.attack(0.1)
	Weapons.tick_zones(s, 0.1)
	check(soak.hp < 9999.0 and is_equal_approx(s.dealt.get(Sim.dealt_key(0, "毒池"), 0.0), 9999.0 - soak.hp), "毒池之後扣的血也記在毒池")
	# 2 人: 各記各的
	s = fresh()
	s.add_mates(1)
	s.swap(1)
	var mate_weapon: String = s.weapons.keys()[0]
	s.weapon_cd = {}
	var hit_by_mate := add(s, "重甲", s.hero + Vector2(60, 0), 9999.0)
	s.attack(0.1)
	s.swap(1)
	check(s.actor == 0 and s.dealt.has(Sim.dealt_key(1, mate_weapon)) and not s.dealt.has(Sim.dealt_key(0, mate_weapon)) or mate_weapon == "飛刀" and s.dealt.has(Sim.dealt_key(1, mate_weapon)), "2P 的武器傷害記在 2P %s" % [s.dealt])
	check(hit_by_mate.hp < 9999.0, "2P 真的打到了")
	s.reset(99)
	check(s.dealt.is_empty() and s.actor == 0, "新的一局傷害排行重算")


# 圖鑑 (logic/meta.gd note_codex): 這局拿過的武器、進化、被動 (每位玩家都算) 和打倒的怪, 一局結束記進進度
func codex_tests() -> void:
	var s := fresh()
	var foe := add(s, "爬行者", s.hero + Vector2(100, 0), 1.0)
	s.hurt(foe, 5.0)
	s.hurt(foe, 5.0)  # 已經死了: 不要算兩次
	check(s.slain == {"爬行者": 1}, "打死一隻記一隻 %s" % [s.slain])
	s.weapons["毒池"] = 5
	s.evolved["毒池"] = true
	s.passives["回復"] = 1
	s.add_mates(1)
	s.mates[0].weapons["隕石"] = 2
	s.mates[0].passives["築塔"] = 1
	s.dealt[Sim.dealt_key(0, "毒池")] = 1234.4
	s.dealt[Sim.dealt_key(1, "隕石")] = 900.0
	s.dealt[Sim.dealt_key(-1, "砲塔")] = 5000.0  # 塔不算武器
	var progress := Meta.clean({})
	var found := Meta.note_codex(progress, s)
	check(progress.codex.hurt == {"毒池": 1234, "隕石": 900}, "每把武器這局打出的傷害記進圖鑑 %s" % [progress.codex.hurt])
	var book: Dictionary = progress.codex
	check(found.has("隕石") and found.has(D.EVOLVED["毒池"][0]) and found.has("爬行者") and not found.has("毒池" + "★"), "第一次記進圖鑑的名字回傳給結算畫面 (進化寫進化後的名字) %s" % [found])
	var starting: String = D.HEROES[s.mates[0].hero_kind].weapon
	check(book.weapons.has("毒池") and book.weapons.has("隕石") and book.weapons.has(D.HEROES[s.hero_kind].weapon) and book.weapons.has(starting), "1P、2P 拿過的武器都記下 %s" % [book.weapons])
	check(book.evolved == ["毒池"] and book.passives.has("回復") and book.passives.has("築塔"), "進化和被動也記下 %s %s" % [book.evolved, book.passives])
	check(s.actor == 0 and s.weapons.has("毒池") and not s.weapons.has("隕石"), "記完 1P、2P 沒有被換掉")
	s.dealt[Sim.dealt_key(0, "毒池")] = 10.0
	s.dealt[Sim.dealt_key(1, "隕石")] = 2000.0
	check(Meta.note_codex(progress, s).is_empty(), "第二次記同樣的東西: 沒有新收錄")
	check(progress.codex.hurt == {"毒池": 1234, "隕石": 2000}, "武器傷害只留單局最多的 %s" % [progress.codex.hurt])
	check(progress.codex.weapons.count("毒池") == 1 and progress.codex.slain == {"爬行者": 2}, "同一把武器不重複記, 擊殺數往上加 %s" % [progress.codex])
	check(Meta.clean(progress.duplicate(true)).codex == progress.codex, "存檔整理後圖鑑不變")
	var huge := Meta.clean({"bones": 9223372036854775807, "runs": 9223372036854775807, "wood": 1e300, "stone": -5})
	check(huge.bones == Meta.COUNT_MAX and huge.bones + 100000 > 0 and huge.runs + 1 > 0 and huge.wood == Meta.COUNT_MAX and huge.stone == 0, "存檔整理: 天文數字的獸骨、出城次數、木頭拉回上限, 再加也不會溢位成負數 (%s %s %s)" % [huge.bones, huge.runs, huge.wood])
	var early := Meta.clean({"rescued": ["藥師"], "codex": {"slain": {"爬行者": 3}}})
	check(early.codex.slain.get(D.CAPTOR, 0) == 1 and early.codex.slain["爬行者"] == 3, "存檔整理: 圖鑑上線前就救回藥師的舊存檔, 補上擄人怪那一格 %s" % [early.codex.slain])
	check(not Meta.clean({"codex": {"slain": {"爬行者": 3}}}).codex.slain.has(D.CAPTOR) and Meta.clean({"rescued": ["藥師"], "codex": {"slain": {D.CAPTOR: 4}}}).codex.slain[D.CAPTOR] == 4, "存檔整理: 沒救過藥師的不補, 已經記過的不改")
	var odd := Meta.codex({"weapons": ["不存在", "飛刀", "飛刀", 3], "evolved": "飛刀", "passives": ["急速"], "fused": ["飛刀＋毒池", "落雷＋飛刀", "落雷＋飛刀", 5], "slain": {"爬行者": -3, "鐵殼蟲": 4.0, "舊的怪": 9, "重甲": "多"}, "hurt": {"飛刀": -5, "毒池": 30.0, "不存在": 9, "旋斧": "多"}})
	check(odd == {"weapons": ["飛刀"], "evolved": [], "fused": ["落雷＋飛刀"], "passives": ["急速"], "slain": {"鐵殼蟲": 4}, "hurt": {"毒池": 30}}, "圖鑑裡不存在、重複、型別不對的丟掉 %s" % [odd])
	s.reset(5)
	check(s.slain.is_empty(), "新的一局擊殺重算")


# 個人紀錄: 單局最多擊殺、最高等級、最多撐過幾天
func best_tests() -> void:
	var progress := Meta.clean({})
	var broke := Meta.note_best(progress, 300, 12, 2)
	check(broke.is_empty() and progress.best == {"kills": 300, "level": 12, "days": 2}, "第一局只記下來, 不算破紀錄 %s %s" % [broke, progress.best])
	broke = Meta.note_best(progress, 250, 15, 2)
	check(broke == ["英雄等級"] and progress.best == {"kills": 300, "level": 15, "days": 2}, "只有比較高的那項算破紀錄, 一樣的不算 %s %s" % [broke, progress.best])
	broke = Meta.note_best(progress, 900, 20, 5)
	check(broke == ["擊殺", "英雄等級", "撐過幾天"], "三項都破 %s" % [broke])
	check(Meta.best({"kills": -3, "level": "高", "days": 2.0, "舊的": 9}) == {"kills": 0, "level": 0, "days": 2}, "存檔裡長得不對的紀錄當 0")
	# 每張地圖、每個難度最多撐過幾天
	var maps_progress := {}
	check(Meta.map_line(maps_progress, "黑潮沼澤") == "", "沒打過的地圖不寫成績")
	Meta.note_map(maps_progress, "黑潮沼澤", "普通", 0)
	check(maps_progress.maps == {}, "第一天就輸掉不記 %s" % [maps_progress.maps])
	check(not Meta.note_map(maps_progress, "黑潮沼澤", "普通", 2), "第一次打這張圖不算新成績")
	check(Meta.note_map(maps_progress, "黑潮沼澤", "普通", 3), "比以前撐得久算新成績")
	check(not Meta.note_map(maps_progress, "黑潮沼澤", "普通", 2), "比較少天不算新成績")
	check(Meta.map_news("黑潮沼澤", "普通", 3) == "黑潮沼澤（普通）新成績：撐過 3 天" and Meta.map_news(D.MAP, "困難", D.NIGHTS_TO_WIN) == D.MAP + "（困難）新成績：過關", "結算畫面的地圖新成績 %s" % Meta.map_news("黑潮沼澤", "普通", 3))
	check(maps_progress.maps == {"黑潮沼澤": {"普通": 3}}, "只留比較多的天數 %s" % [maps_progress.maps])
	Meta.note_map(maps_progress, "黑潮沼澤", "簡單", 99)
	Meta.note_map(maps_progress, "不存在", "普通", 3)
	Meta.note_map(maps_progress, "黑潮沼澤", "不存在", 3)
	check(maps_progress.maps == {"黑潮沼澤": {"簡單": D.NIGHTS_TO_WIN, "普通": 3}}, "天數拉回上限, 不存在的地圖和難度不記 %s" % [maps_progress.maps])
	check(Meta.map_line(maps_progress, "黑潮沼澤") == "這張地圖的成績：簡單 過關・普通 撐過 3 天" and Meta.map_line(maps_progress, D.MAP) == "", "城門的地圖成績 %s" % Meta.map_line(maps_progress, "黑潮沼澤"))
	check(Meta.maps({"黑潮沼澤": {"普通": -2, "困難": "高", "惡夢": 2.0}, "舊地圖": {"普通": 3}, D.MAP: 5}) == {"黑潮沼澤": {"惡夢": 2}}, "存檔裡長得不對的地圖成績丟掉")


# 存檔整理 (logic/meta.gd clean): 空白、舊版、型別不對、名字已經不存在的存檔都要整理成能用的進度
func save_tests() -> void:
	var blank := Meta.clean({})
	check(blank == {"bones": 0, "lv": {}, "runs": 0, "threat": 0, "unlocked": [], "heroes": [], "hero": "獵人", "wins": 0, "difficulty": "普通", "map": D.MAP, "rescued": [], "perks": [], "cleared": [], "citizens": 0, "jobs": {}, "wood": 0, "stone": 0, "build": {}, "codex": {"weapons": [], "evolved": [], "fused": [], "passives": [], "slain": {}, "hurt": {}}, "best": {"kills": 0, "level": 0, "days": 0}, "maps": {}}, "空白存檔整理成全新的進度 %s" % [blank])
	var old := Meta.clean({"bones": 50, "lv": {"堅韌": 1}, "runs": 3})
	check(old.bones == 50 and old.lv == {"堅韌": 1} and old.runs == 3 and old.hero == "獵人" and old.jobs == {} and old.rescued == [], "舊版存檔少的欄位補預設值")
	# 完整、正常的進度整理後一模一樣
	var full := {"bones": 321, "lv": {"堅韌": 5, "重抽": 3, "利爪": 1}, "runs": 12, "threat": 2, "unlocked": ["毒池", "寒霜"], "heroes": ["術士"], "hero": "術士", "wins": 4, "difficulty": "惡夢", "map": "黑潮沼澤", "rescued": ["獵戶", "老兵"], "perks": ["陷阱"], "cleared": ["普通", "困難"], "citizens": 7, "jobs": {"農夫": 2, "礦工": 3, "伐木工": 2}, "wood": 12, "stone": 7, "build": {"伐木場": 2, "城牆": 3}, "codex": {"weapons": ["飛刀", "毒池"], "evolved": ["飛刀"], "fused": ["毒池＋飛刀"], "passives": ["急速"], "slain": {"爬行者": 120, "角獸王": 1}, "hurt": {"飛刀": 48210}}, "best": {"kills": 812, "level": 23, "days": 4}, "maps": {"黑潮沼澤": {"普通": 5, "困難": 3}}}
	check(Meta.clean(full.duplicate(true)) == full, "正常的存檔整理後不變 %s" % [Meta.clean(full.duplicate(true))])
	# 每一欄都放錯型別: 不能出錯, 當成沒有這一欄
	var wrong := Meta.clean({"bones": "abc", "lv": [1, 2], "runs": [], "threat": null, "unlocked": "飛刀", "heroes": 5, "hero": 5, "wins": {}, "difficulty": 3, "map": ["a"], "rescued": {}, "perks": 7, "cleared": "困難", "citizens": Vector2(1, 2), "jobs": [], "wood": "many", "stone": [], "build": 3, "codex": 3, "best": "很多", "maps": [1]})
	check(wrong == blank, "型別全錯的存檔當成空白 %s" % [wrong])
	# 型別對但內容不合理: 不存在的名字丟掉, 數字拉回範圍, 沒解鎖的選擇退回預設
	var odd := Meta.clean({"bones": -50, "lv": {"堅韌": 99, "舊強化": 3, "利爪": "高", "厚甲": -4, "存糧": 2.0}, "runs": -7, "threat": -2, "unlocked": ["不存在的武器", 5, "毒池", "毒池"], "heroes": ["不存在", 3, "鬥士"], "hero": "術士", "wins": 0, "difficulty": "惡夢", "map": "黑潮沼澤", "rescued": ["不存在", 4, "獵戶", "獵戶"], "perks": ["不存在", "陷阱", "陷阱"], "cleared": ["不存在"], "citizens": 4, "jobs": {"不存在": 2, "農夫": "x", "礦工": 99, "工匠": 40}, "wood": -3, "stone": 5.0, "build": {"伐木場": 99, "不存在": 2, "城牆": "高", "採石場": 1}})
	check(odd.bones == 0 and odd.runs == 0 and odd.threat == 0, "負的獸骨、次數歸零")
	check(odd.lv == {"堅韌": D.META["堅韌"].max, "存糧": 2}, "強化等級拉回 0 到上限, 不存在的強化丟掉 %s" % [odd.lv])
	check(odd.unlocked == ["毒池"] and odd.heroes == ["鬥士"] and odd.rescued == ["獵戶"] and odd.perks == ["陷阱"] and odd.cleared == [], "不存在或重複的名字丟掉 %s %s %s %s" % [odd.unlocked, odd.heroes, odd.rescued, odd.perks])
	check(odd.hero == "獵人" and odd.difficulty == "普通" and odd.map == D.MAP, "沒解鎖的英雄、難度、地圖退回預設")
	check(odd.jobs == {"礦工": 4} and Meta.idle(odd) == 0, "派工不超過每種上限和國民人數 %s" % [odd.jobs])
	check(odd.wood == 0 and odd.stone == 5 and odd.build == {"伐木場": D.TOWN_BUILDS["伐木場"].cost.size(), "採石場": 1}, "木頭、石頭不為負, 建築等級拉回範圍 %s" % [odd.build])
	check(Meta.build_cost(odd, "伐木場").is_empty() and Meta.haul(odd, 1, 1).size() == 2, "整理過的進度可以算建築價格和帶回的木頭石頭")
	# 整理過的進度拿去開一局、逛每個商店都不會出錯
	var s := Sim.new()
	s.reset(1, odd.lv)
	check(s.hero_max == D.HEROES["獵人"].hp + D.META["堅韌"].step * D.META["堅韌"].max and s.beast_max == D.BEAST_HP, "整理過的強化等級可以直接套用")
	check(Meta.cost(odd, "利爪") > 0 and Meta.unlock_cost(odd, "寒霜") > 0 and Meta.farmed(odd, 100) == 100, "整理過的進度可以算價格和獸骨")
	check(Meta.whole(3.9, 0) == 3 and Meta.whole(NAN, 7) == 7 and Meta.whole("12", 7) == 7 and Meta.whole(true, 7) == 7, "存檔裡的數字只收真的數字")
	save_dir_tests()


# 改名 (D-030): 舊名稱資料夾的存檔搬到新資料夾, 新資料夾已有的不覆蓋
func save_dir_tests() -> void:
	var root := OS.get_user_data_dir().path_join("_test_save_dir")
	var old := SaveDir.old_dirs(root)
	check(old.size() == 2 and old[0].ends_with("Godot/app_userdata/巨獸背上（原型）") and old[1].ends_with("godot/app_userdata/巨獸背上（原型）"), "舊存檔資料夾照 Godot 預設的位置找 %s" % [old])
	var new_dir := root.path_join("暗潮紀元")
	DirAccess.make_dir_recursive_absolute(old[1])
	var f := FileAccess.open(old[1].path_join("meta.cfg"), FileAccess.WRITE)
	f.store_string("[meta]\nbones=42\n")
	f.close()
	check(SaveDir.adopt(old, new_dir) == 1 and FileAccess.get_file_as_string(new_dir.path_join("meta.cfg")).contains("bones=42"), "新資料夾沒有存檔時把舊存檔複製過來")
	check(FileAccess.file_exists(old[1].path_join("meta.cfg")), "舊存檔留著不刪")
	f = FileAccess.open(new_dir.path_join("meta.cfg"), FileAccess.WRITE)
	f.store_string("[meta]\nbones=7\n")
	f.close()
	check(SaveDir.adopt(old, new_dir) == 0 and FileAccess.get_file_as_string(new_dir.path_join("meta.cfg")).contains("bones=7"), "新資料夾已經有存檔就不覆蓋")
	check(SaveDir.adopt([root.path_join("沒有這個")], root.path_join("空的")) == 0, "沒有舊存檔時什麼都不做")
	for d: String in [old[1], new_dir]:
		DirAccess.remove_absolute(d.path_join("meta.cfg"))
	# 存檔先寫 .tmp 再換掉正式檔: 正式檔永遠是完整的一份, 不留 .tmp
	var path := new_dir.path_join("meta.cfg")
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "bones", 10)
	cfg.set_value("meta", "wood", 77)
	check(SaveDir.write(cfg, path) == OK, "沒有存檔時寫得進去")
	f = FileAccess.open(path + ".tmp", FileAccess.WRITE)  # 上次存到一半當掉留下的半份暫存檔
	f.store_string("[meta]\nbones=")
	f.close()
	cfg.set_value("meta", "bones", 11)
	var back := ConfigFile.new()
	check(SaveDir.write(cfg, path) == OK and back.load(path) == OK and back.get_value("meta", "bones", 0) == 11 and back.get_value("meta", "wood", 0) == 77, "已經有存檔、旁邊還有半份暫存檔時照樣蓋過去, 讀回來每一欄都在")
	check(not FileAccess.file_exists(path + ".tmp"), "存完不留暫存檔")
	# 檔頭有 UTF-8 BOM (Windows 記事本存過) 的存檔照樣讀得到 [meta]
	f = FileAccess.open(path, FileAccess.WRITE)
	f.store_buffer(PackedByteArray([0xEF, 0xBB, 0xBF]))
	f.store_string("[meta]\nbones=1234\n\n[settings]\nsfx=30\n")
	f.close()
	var plain := ConfigFile.new()
	plain.load(path)
	check(not plain.has_section("meta"), "(前提) 直接 cfg.load 讀 BOM 檔會漏掉 [meta]")
	back = ConfigFile.new()
	check(SaveDir.read(back, path) == OK and back.get_value("meta", "bones", 0) == 1234 and back.get_value("settings", "sfx", 0) == 30 and not SaveDir.lost_progress(back), "檔頭有 BOM 的存檔讀得到獸骨和音量")
	check(SaveDir.lost_progress(plain), "有設定、沒有進度那段的存檔當成壞掉")
	check(SaveDir.read(ConfigFile.new(), path + ".none") == ERR_FILE_NOT_FOUND, "沒有存檔時回報找不到")
	# 壞掉的存檔留備份: 第二次壞不蓋掉第一次的
	for p: String in [path + ".bad", path + ".bad2"]:
		DirAccess.remove_absolute(p)
	f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string("first broken")
	f.close()
	var first := SaveDir.keep_bad(path)
	f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string("second broken")
	f.close()
	var second := SaveDir.keep_bad(path)
	check(first == path + ".bad" and second == path + ".bad2" and FileAccess.get_file_as_string(first) == "first broken" and FileAccess.get_file_as_string(second) == "second broken", "存檔壞兩次: 兩份備份都留著 (%s, %s)" % [first.get_file(), second.get_file()])
	for p: String in [path, path + ".bad", path + ".bad2"]:
		DirAccess.remove_absolute(p)


# 戰鬥的幾個小洞: 落雷不劈屍體、鐵殼蟲被火裂縫燒的量不看幀數、攻城蟲貼著人不出聲、竊食蟲逃跑會被減速
func combat_fix_tests() -> void:
	var Weapons = load("res://logic/weapons.gd")
	var Enemies = load("res://logic/enemies.gd")
	# 落雷 Lv5, 身邊 2 隻一道就死的怪: 每一輪兩隻都要死 (原本一半的機率第二道劈在剛死的那隻身上)
	var wasted := 0
	for seed_value in range(1, 61):
		var s := Sim.new()
		s.reset(seed_value)
		s.crystals = []
		s.weapons = {"落雷": 5}
		s.weapon_cd = {}
		add(s, "爬行者", s.hero + Vector2(100, 0), 1.0)
		add(s, "爬行者", s.hero + Vector2(-100, 0), 1.0)
		Weapons.attack(s, 0.05)
		wasted += s.enemies.size()
	check(wasted == 0, "落雷: 兩隻一道就死的怪, 一輪兩隻都劈死, 不會劈在屍體上 (60 次裡漏了 %d 隻)" % wasted)
	# 鐵殼蟲站在噴火的裂縫上: 不會比沒殼的怪痛, 30 幀和 144 幀燒掉的血一樣多
	var burned := {}
	for fps in [30, 144]:
		for kind in ["鐵殼蟲", "重甲"]:
			var s := fresh()
			s.map = "灰燼荒原"
			s.weapons = {}
			s.vents = [s.beast + Vector2(900, 500)]
			s.vent_clock = D.VENT_EVERY - D.VENT_ON  # 正要開始噴
			var e := add(s, kind, s.vents[0], 100000.0)
			var left := D.VENT_ON - 0.02
			while left > 0.0:
				Terrain.burn(s, 1.0 / fps)
				left -= 1.0 / fps
			burned["%s%d" % [kind, fps]] = 100000.0 - e.hp
	check(burned["鐵殼蟲30"] > 0.0 and is_equal_approx(burned["鐵殼蟲30"], burned["重甲30"]) and is_equal_approx(burned["鐵殼蟲144"], burned["重甲144"]), "火裂縫: 鐵殼蟲和沒殼的怪被燒得一樣痛 (鐵殼蟲 %.1f, 重甲 %.1f)" % [burned["鐵殼蟲30"], burned["重甲30"]])
	check(absf(burned["鐵殼蟲30"] - burned["鐵殼蟲144"]) < burned["鐵殼蟲30"] * 0.1, "火裂縫: 鐵殼蟲被燒掉的血不看幀數 (30 幀 %.1f, 144 幀 %.1f)" % [burned["鐵殼蟲30"], burned["鐵殼蟲144"]])
	var shell := fresh()
	var bug := add(shell, "鐵殼蟲", shell.hero + Vector2(50, 0), 100.0)
	shell.hurt(bug, 3.0)
	check(is_equal_approx(bug.hp, 99.0), "鐵殼蟲: 一般的小傷害照舊最少扣 1")
	shell.hurt(bug, 20.0)
	check(is_equal_approx(bug.hp, 99.0 - (20.0 - D.SHELL_ARMOR)), "鐵殼蟲: 大傷害照舊扣掉殼擋的量")
	# 攻城蟲不咬人: 白天貼著英雄不扣血, 也不播受傷的聲音
	var s := fresh()
	s.weapons = {}
	s.hero = s.beast + Vector2(900, 400)
	var worm := add(s, "攻城蟲", s.hero + Vector2(8, 0))
	worm.awake = true
	var hp := s.hero_hp
	s.sounds = []
	for i in 20:
		Enemies.move(s, 0.05)
	check(s.hero_hp == hp and not s.sounds.has("hurt") and s.hero_hit == 0.0, "攻城蟲貼著英雄: 不扣血, 也不播受傷的聲音 (聲音 %s)" % [s.sounds])
	# 多人: 竊食蟲偷了隊友一樣要逃走 (原本逃離的是「這一群換進來的那位」: 離隊友 170 後改歸 1P 那群, 1P 剛好在牠逃的那一側時就被推回來, 卡在隊友旁邊)
	s = fresh()
	s.add_mates(1)
	s.night = true
	s.clock = 60.0
	s.wave_cd = 999.0
	s.fill_cd = 999.0
	s.elite_done = true
	s.events_done = ["包圍", "衝鋒隊"]
	s.enemies.clear()
	s.weapons = {}
	s.mates[0].weapons = {}
	s.mates[0].hero = s.beast + Vector2(1000, 0)
	s.hero = s.mates[0].hero + Vector2(0, -1500)
	var robber := add(s, "竊食蟲", s.mates[0].hero + Vector2(0, -20), 9999.0)
	robber.loot = 3
	for i in 240:
		s.step(1.0 / 30.0, Vector2.ZERO)
	check(robber.pos.distance_to(s.mates[0].hero) > 600.0, "2 人: 竊食蟲偷了 2P 照樣逃走, 不會卡在 2P 身邊 (8 秒後離 2P %.0f)" % robber.pos.distance_to(s.mates[0].hero))
	# 竊食蟲偷到之後逃跑: 被冰住照樣變慢
	s = fresh()
	s.weapons = {}
	s.hero = s.beast + Vector2(900, 400)
	var thief := add(s, "竊食蟲", s.hero + Vector2(60, 0))
	thief.awake = true
	thief.loot = 3
	var from := thief.pos
	Enemies.move(s, 0.1)
	var free_run := thief.pos.distance_to(from)
	Enemies.apply_slow(thief, 5.0, 0.5)
	from = thief.pos
	Enemies.move(s, 0.1)
	check(free_run > 0.0 and is_equal_approx(thief.pos.distance_to(from), free_run * 0.5), "竊食蟲: 逃跑時被減速就跑得慢 (%.1f → %.1f)" % [free_run, thief.pos.distance_to(from)])


# 多人: 不能只照 1P 算的幾條規則 (塔的共鳴和回血、白天倒下、治療者、怪的上限、飛蝠、天亮清怪、自爆、酸液)
func party_fair_tests() -> void:
	var Resonance = load("res://logic/resonance.gd")
	var Towers = load("res://logic/towers.gd")
	var Enemies = load("res://logic/enemies.gd")
	# 共鳴: 1P 走遠, 2P 帶著配對的武器守在車旁, 塔照樣加強; 換成 2P 的視角算出來也一樣
	var s := fresh()
	s.add_mates(1)
	s.weapons = {"落雷": 1}
	s.hero = s.beast + Vector2(D.RESONANCE_REACH + 300, 0)
	var m: Dictionary = s.mates[0]
	m.weapons = {"飛刀": 4}
	m.hero = s.beast + Vector2(60, 0)
	check(is_equal_approx(Resonance.tower_mul(s, "箭塔"), 1.0 + D.RESONANCE_TOWER * 4), "多人: 隊友帶配對的武器守在車旁, 塔也有共鳴 (%.2f)" % Resonance.tower_mul(s, "箭塔"))
	s.swap(1)
	check(is_equal_approx(Resonance.tower_mul(s, "箭塔"), 1.0 + D.RESONANCE_TOWER * 4), "多人: 換成隊友的視角, 塔的共鳴一樣")
	s.swap(1)
	m.down = 2.0
	check(is_equal_approx(Resonance.tower_mul(s, "箭塔"), 1.0), "多人: 守在車旁的隊友倒下, 塔的共鳴沒了")
	m.down = 0.0
	s.hero = s.beast + Vector2(60, 0)
	s.weapons = {"飛刀": 2}
	check(is_equal_approx(Resonance.tower_mul(s, "箭塔"), 1.0 + D.RESONANCE_TOWER * 4), "多人: 兩人都在車旁, 取比較強的那把")
	# 聖泉塔 (滿級修補塔): 在車旁的每個人都回血
	s = fresh()
	s.add_mates(2)
	var mend := Sim.Tower.new()
	mend.kind = "修補塔"
	mend.slot = 0
	mend.lv = D.TOWER_MAX_LV
	s.towers.append(mend)
	s.hero = s.beast + Vector2(50, 0)
	s.hero_hp = 10.0
	s.mates[0].hero = s.beast + Vector2(-50, 0)
	s.mates[0].hero_hp = 10.0
	s.mates[1].hero = s.beast + Vector2(900, 0)
	s.mates[1].hero_hp = 10.0
	Towers.heal(s, mend, D.TOWERS["修補塔"], s.beast)
	check(s.hero_hp > 10.0 and is_equal_approx(s.mates[0].hero_hp, s.hero_hp) and is_equal_approx(s.mates[1].hero_hp, 10.0), "多人: 聖泉塔幫車旁的每個人回血, 走遠的不回 (%.1f %.1f %.1f)" % [s.hero_hp, s.mates[0].hero_hp, s.mates[1].hero_hp])
	# 白天 1P 倒下、2P 還站著: 咬戰車的怪照咬
	s = fresh()
	s.add_mates(1)
	s.weapons = {}
	s.mates[0].weapons = {}
	s.mates[0].hero = s.beast + Vector2(900, 400)
	s.down = 4.0
	s.hero_hp = 0.0
	var biter := add(s, "重甲", s.beast + Vector2(0, -80))
	biter.awake = true
	var before := s.beast_hp
	for i in 40:
		s.move_enemies(0.05)
	check(s.beast_hp < before, "多人白天: 1P 倒下、隊友還站著, 咬戰車的怪不會停 (戰車 %.1f → %.1f)" % [before, s.beast_hp])
	s.mates[0].down = 4.0
	before = s.beast_hp
	for i in 40:
		s.move_enemies(0.05)
	check(s.beast_hp == before, "多人白天: 全部的人都倒下, 怪原地等")
	# 白天倒下的 1P 不會被追: 怪去咬戰車
	s = fresh()
	s.add_mates(1)
	s.weapons = {}
	s.mates[0].weapons = {}
	s.mates[0].hero = s.beast + Vector2(-900, 0)
	s.hero = s.beast + Vector2(500, 180)  # 在貨台 (CART_BODY) 外面
	s.down = 4.0
	var walker := add(s, "爬行者", s.beast + Vector2(520, 180))
	walker.awake = true
	for i in 20:
		s.move_enemies(0.05)
	check(walker.pos.x < 515.0 + s.beast.x, "多人白天: 倒下的 1P 身邊的怪不守著他, 走去咬戰車 (x %.0f)" % (walker.pos.x - s.beast.x))
	# 治療者: 旁邊追隊友的怪也補得到
	s = fresh()
	s.add_mates(1)
	s.night = true
	s.weapons = {}
	s.mates[0].weapons = {}
	s.hero = s.beast + Vector2(0, 140)
	s.mates[0].hero = s.beast + Vector2(700, 0)
	var healer := add(s, "治療者", s.beast + Vector2(640, 60))
	healer.cd = 0.01
	var hurt_one := add(s, "爬行者", s.beast + Vector2(660, 30), 1000.0)
	hurt_one.hp = 100.0
	check(s.chaser(hurt_one) == 1 and s.chaser(healer) == 0, "(前提) 爬行者追 2P, 治療者去咬車, 兩隻分在不同群")
	s.move_enemies(0.05)
	check(is_equal_approx(hurt_one.hp, 100.0 + 1000.0 * D.HEAL_RATIO), "多人: 治療者補得到旁邊正在追隊友的怪 (%.0f)" % hurt_one.hp)
	check(s.herd.is_empty() and s.elsewhere == 0 and s.enemies.size() == 2, "多人: 分群移動完, 怪一隻都沒少, 暫存的清單清掉")
	# 怪的數量上限算全場: 分群移動時母巢不能多生
	s = fresh()
	s.add_mates(1)
	s.night = true
	s.weapons = {}
	s.mates[0].weapons = {}
	s.mates[0].hero = s.beast + Vector2(900, 0)
	for i in D.ENEMY_CAP - 1:
		add(s, "爬行者", s.mates[0].hero + Vector2(60 + i % 20, i % 30))
	var brood := add(s, "深淵母巢", s.beast + Vector2(0, -400))
	brood.cd = 0.01
	var count := s.enemies.size()
	s.move_enemies(0.02)
	check(s.enemies.size() <= count, "多人: 場上已經滿了, 母巢不會因為怪分成兩群就多生 (%d → %d)" % [count, s.enemies.size()])
	# 飛蝠追隊友的距離和追 1P 一樣
	s = fresh()
	s.add_mates(1)
	s.night = true
	s.hero = s.beast + Vector2(0, 140)
	s.mates[0].hero = s.beast + Vector2(1200, 0)
	var bat := add(s, "飛蝠", s.mates[0].hero + Vector2((D.CHASE_RANGE + D.FLYER_CHASE) / 2.0, 0))
	var crawler := add(s, "爬行者", s.mates[0].hero + Vector2((D.CHASE_RANGE + D.FLYER_CHASE) / 2.0, 0))
	check(s.chaser(bat) == 1 and s.chaser(crawler) == 0, "多人: 飛蝠追隊友用飛蝠的距離 (追 %d), 一般的怪不變 (追 %d)" % [s.chaser(bat), s.chaser(crawler)])
	# 天亮清怪: 每位玩家身邊的都留著
	s = fresh()
	s.add_mates(1)
	s.night = true
	s.hero = s.beast + Vector2(0, 140)
	s.mates[0].hero = s.beast + Vector2(1500, 0)
	add(s, "重甲", s.hero + Vector2(100, 0))
	add(s, "重甲", s.mates[0].hero + Vector2(100, 0))
	add(s, "重甲", s.beast + Vector2(700, 600))
	s.dawn()
	check(s.enemies.size() == 2, "多人: 天亮時每位玩家身邊的怪都留著, 遠的清掉 (剩 %d 隻)" % s.enemies.size())
	# 自爆蟲: 範圍內的人都炸到
	s = fresh()
	s.add_mates(1)
	s.night = true
	s.hero = s.beast + Vector2(800, 0)
	s.mates[0].hero = s.hero + Vector2(20, 0)
	var hp0 := s.hero_hp
	var hp1: float = s.mates[0].hero_hp
	var bomb := add(s, "自爆蟲", s.hero + Vector2(10, 0))
	Enemies.blast(s, bomb)
	check(s.hero_hp < hp0 and s.mates[0].hero_hp < hp1, "多人: 自爆蟲炸到範圍內的每個人 (1P %.0f → %.0f, 2P %.0f → %.0f)" % [hp0, s.hero_hp, hp1, s.mates[0].hero_hp])
	check(s.hero == s.beast + Vector2(800, 0) and s.actor == 0, "多人: 炸完每個人都換回原位")
	s.mates[0].hero = s.hero + Vector2(D.BLAST_REACH + 50, 0)
	hp1 = s.mates[0].hero_hp
	s.mates[0].hero_hit = 0.0
	Enemies.blast(s, add(s, "自爆蟲", s.hero + Vector2(10, 0)))
	check(is_equal_approx(s.mates[0].hero_hp, hp1), "多人: 自爆範圍外的人不受傷")
	# 酸液: 打到隊友的那一顆, 下一步不會再打到 1P
	s = fresh()
	s.add_mates(1)
	s.weapons = {}
	s.mates[0].weapons = {}
	s.hero = s.beast + Vector2(600, 0)
	s.mates[0].hero = s.hero + Vector2(-1.5, 0)  # 兩人幾乎疊在一起: 酸液先進到 2P 的範圍, 下一步才進到 1P 的
	var acid := Sim.Bolt.new()
	acid.pos = s.hero + Vector2(-40, 0)
	acid.vel = Vector2(170, 0)
	s.bolts.append(acid)
	hp0 = s.hero_hp
	hp1 = s.mates[0].hero_hp
	for i in 12:
		s.step(1.0 / 60.0, Vector2.ZERO)
	check(int(s.hero_hp < hp0) + int(s.mates[0].hero_hp < hp1) == 1 and s.bolts.is_empty(), "多人: 一顆酸液只打到一個人 (1P %.0f → %.0f, 2P %.0f → %.0f)" % [hp0, s.hero_hp, hp1, s.mates[0].hero_hp])


# 多人 (D-019 提議中): 地上的道具隊友走到也撿得到, 效果算在撿的人身上
func mate_pickup_tests() -> void:
	var Pickups = load("res://logic/pickups.gd")
	var s := fresh()
	s.add_mates(2)
	var m: Dictionary = s.mates[1]
	m.hero = s.beast + Vector2(600, 300)
	m.hero_hp = 20.0
	s.hero_hp = 50.0
	s.pickups = [{"pos": m.hero + Vector2(5, 0), "kind": "烤肉", "left": D.PICKUP_LIFE}]
	Pickups.run(s, 0.05)
	check(s.pickups.is_empty() and is_equal_approx(m.hero_hp, 20.0 + D.PICKUP_HEAL), "多人: 隊友走到烤肉上會撿起來回自己的血 (剩 %d 個, 血 %.0f)" % [s.pickups.size(), m.hero_hp])
	check(is_equal_approx(s.hero_hp, 50.0) and is_equal_approx(s.mates[0].hero_hp, s.mates[0].hero_max), "多人: 隊友撿烤肉不會補到別人")
	check(s.hero == s.beast + Vector2(0, 140) and s.mates[1] == m, "多人: 撿完道具每個人都換回原位")
	m.down = 3.0
	s.pickups = [{"pos": m.hero, "kind": "烤肉", "left": D.PICKUP_LIFE}]
	Pickups.run(s, 0.05)
	check(s.pickups.size() == 1, "多人: 倒下的隊友撿不到道具")
	m.down = 0.0
	s.pickups = [{"pos": m.hero, "kind": "震波", "left": D.PICKUP_LIFE}]
	var near := add(s, "爬行者", m.hero + Vector2(100, 0))
	var far := add(s, "爬行者", m.hero + Vector2(D.SHOCK_REACH + 200, 0))
	Pickups.run(s, 0.05)
	check(not s.enemies.has(near) and s.enemies.has(far), "多人: 隊友撿的震波以隊友為中心")
	s.pickups = [{"pos": s.hero, "kind": "烤肉", "left": D.PICKUP_LIFE}, {"pos": s.beast + Vector2(0, -900), "kind": "烤肉", "left": 1.0}]
	Pickups.run(s, 0.25)
	check(s.pickups.size() == 1 and is_equal_approx(s.hero_hp, 50.0 + D.PICKUP_HEAL), "多人: 1P 照樣撿得到")
	check(is_equal_approx(s.pickups[0].left, 0.75), "多人: 道具一步只過一次時間 (剩 %.2f 秒)" % s.pickups[0].left)


# 聲音: 程式裡用到的每個聲音都有做出來; 音樂每段都排得出音符; 舊存檔的音量讀得進來
func check_audio() -> void:
	var Ambience = load("res://view/ambience.gd")
	check((Ambience.SHOTS + Ambience.LOOPS.keys()).all(func(id: String) -> bool: return ResourceLoader.exists(Ambience.DIR + id + ".ogg")), "環境聲和腳步的音檔都在")
	var Moon = load("res://logic/calendar.gd")
	check(Moon.phase(Moon.START) == 2 and Moon.phase(1.1) == 2 and range(8).map(func(d: int) -> int: return Moon.phase(d + 0.9)).all(func(p: int) -> bool: return p >= 0 and p <= 4), "月相: 第一晚滿月, 過半夜不換")
	var Sfx = load("res://sfx.gd")
	var Music = load("res://music.gd")
	var defs: Dictionary = Sfx.defs()
	var find := RegEx.new()
	find.compile("(?:sounds\\.append|play)\\(([^)]*)\\)")
	var word := RegEx.new()
	word.compile("\"([a-z_]+)\"")
	var missing: Array = []
	var files := ["res://sim.gd", "res://game.gd", "res://view/menu.gd"]
	for f in DirAccess.get_files_at("res://logic"):
		if f.ends_with(".gd"):
			files.append("res://logic/" + f)
	for path: String in files:
		for call in find.search_all(FileAccess.get_file_as_string(path)):
			for m in word.search_all(call.get_string(1)):
				if not defs.has(m.get_string(1)) and not missing.has(m.get_string(1)):
					missing.append(m.get_string(1))
	check(missing.is_empty(), "程式裡用到的聲音都有做出來: 缺 %s" % str(missing))
	for id: String in Sfx.RULES:
		check(defs.has(id), "混音規則裡的 %s 有這個聲音" % id)
	var built: Dictionary = Sfx.all()
	for id: String in defs:
		if not Sfx.SYNTH_ONLY.has(id):
			check(built[id].resource_path == Sfx.file(id) and built[id].get_length() < 2.5, "音效 %s 有音檔、讀得到 (沒有退回合成音)、不超過 2.5 秒" % id)
	for kind: String in D.TOWERS:
		check(kind == "修補塔" or tower_sound(kind) != "", "%s 開火有自己的聲音" % kind)
	check(tower_sound("箭塔") != tower_sound("砲塔") and tower_sound("冰霜塔") != tower_sound("雷塔") and tower_sound("毒霧塔") != tower_sound("箭塔"), "不同的塔聲音不一樣")
	check_ult_sounds(Sfx)
	var songs: Dictionary = Music.files()
	for id: String in Music.FILES:
		check(Music.ORDER.has(id), "音樂音檔 %s 是有用到的一段" % id)
		check(songs.has(id) and songs[id].get("loop") == true and songs[id].get_length() > 30.0, "音樂音檔 %s 讀得到、會循環、夠長 (不會很快就重複)" % id)
	for id: String in Music.ROOMS:
		check(songs.has(id) and songs[id].get("loop") == true and songs[id].get_length() > 30.0, "屋子的音樂 %s 讀得到、會循環、夠長" % id)
	for id: String in Music.ORDER:
		var t: Dictionary = Music.TRACKS[id]
		var n: int = Music.begin(id).n
		var notes: Array = Music.score(id)
		var ok: bool = t.lead.size() == t.chords.size() * 8 and not notes.is_empty()
		for note in notes:
			ok = ok and note[0] >= 0 and note[0] < n and note[1] > 0 and note[1] < n
		check(ok, "音樂 %s 的音符都排在循環裡" % id)
	var cfg := ConfigFile.new()
	check(Game.read_volumes(cfg) == [80, 60], "沒有存檔: 音效 80、音樂 60")
	check(Game.read_shake(true) == 100 and Game.read_shake(false) == 0 and Game.read_shake(40) == 40 and Game.read_shake(250) == 100 and Game.read_shake("壞掉") == 100, "畫面震動: 舊存檔的開關換成 100 / 0, 數字限在 0～100, 型別不對當 100")
	cfg.set_value("settings", "volume", 35)
	check(Game.read_volumes(cfg) == [35, 35], "舊存檔只有一個音量: 音效和音樂都用它")
	cfg.set_value("settings", "sfx", 90)
	cfg.set_value("settings", "music", 0)
	check(Game.read_volumes(cfg) == [90, 0], "新存檔: 音效和音樂分開")
	check(Game.read_keys(cfg) == Game.DEFAULT_KEYS, "舊存檔沒有改按鍵: 全部用預設鍵 (WASD、1～6)")
	cfg.set_value("keys", "上", KEY_I)
	cfg.set_value("keys", "箭塔", KEY_ESCAPE)
	cfg.set_value("keys", "砲塔", "壞掉")
	var bound := Game.read_keys(cfg)
	check(bound.上 == KEY_I and bound.箭塔 == KEY_1 and bound.砲塔 == KEY_2, "改過的鍵讀得回來; Esc 和型別不對的用預設")
	cfg.set_value("keys", "下", KEY_I)
	check(Game.read_keys(cfg).上 == KEY_W and Game.read_keys(cfg).下 == KEY_S, "兩個動作搶同一個鍵: 兩個都用預設")
	var k2 := Game.DEFAULT_KEYS.duplicate()
	check(k2["2P右"] == KEY_RIGHT and Game.mate_build(k2, KEY_7) == "箭塔" and Game.mate_build(k2, KEY_HOME) == "砲塔" and Game.mate_build(k2, KEY_1) == "", "2P 預設: 方向鍵移動, 7 和 Home 都是蓋塔, 1P 的 1 不算")
	k2["2P箭塔"] = KEY_J
	k2["箭塔"] = KEY_INSERT
	check(Game.mate_build(k2, KEY_J) == "箭塔" and Game.mate_build(k2, KEY_INSERT) == "" and Game.mate_build(k2, KEY_7) == "", "2P 改過的鍵算; 被 1P 拿走的備用鍵不算 2P 的")
	cfg.set_value("keys", "2P上", KEY_I)
	check(Game.read_keys(cfg)["2P上"] == KEY_UP, "1P、2P 搶同一個鍵: 都用預設")
	var Achieve := preload("res://logic/achieve.gd")
	var prog := Meta.clean({})
	check(Achieve.note(prog).is_empty() and prog.achieved.is_empty(), "全新存檔: 沒有成就")
	prog.runs = 1
	prog.best = {"kills": 1200, "level": 1, "days": 1}
	prog.achieved = ["不存在的"]
	var got := Achieve.note(prog)
	check(got == ["第一次出征", "千刃"] and prog.achieved == ["first_run", "kills_1000"], "出城一次、殺 1000: 拿到兩個成就, 不認得的 id 丟掉 (%s)" % [got])
	check(Achieve.note(prog).is_empty(), "已經拿過的不會再寫一次")
	prog.codex.slain = {"角獸王": 1, "深淵母巢": 1, "酸霧女王": 2}
	check(Achieve.note(prog) == ["屠獸者", "三王落幕"], "三隻頭目都打倒過: 屠獸者和三王落幕")
	var s := fresh()
	s.stored = 999
	s.hero = s.slot_pos(0)
	s.build("箭塔")
	var first: Array = s.sounds.duplicate()
	s.clear_events()
	s.build("箭塔")
	check(first.has("build") and s.sounds.has("upgrade") and not s.sounds.has("build"), "蓋塔和升級塔的聲音不一樣")


# 打到不同的怪聲音不同: 每種怪對到哪一個, 三個聲音真的不一樣而且都不比原本的大聲
func check_hit_sounds() -> void:
	var Sfx = load("res://sfx.gd")
	var shells := ["重甲", "鐵殼蟲", "攻城蟲"]
	var wrong: Array = []
	for kind: String in D.ENEMIES:
		for elite: bool in [false, true]:
			var s := fresh()
			var e := add(s, kind, Vector2(300, 0), 9999.0)
			e.elite = elite
			s.clear_events()
			s.hurt(e, 20.0)
			var want: String = "hit_big" if elite or D.ENEMIES[kind].get("boss", false) else "hit_shell" if shells.has(kind) else "hit"
			if s.hits.size() != 1 or s.hits[0][2] != want or s.sounds != ["hit"]:
				wrong.append([kind, elite, s.hits, s.sounds])
	check(wrong.is_empty(), "每種怪、精英、頭目被打的聲音: 軟的、硬殼、大隻 (不對的: %s)" % [wrong])
	var s := fresh()
	var shell := add(s, "鐵殼蟲", Vector2(300, 0), 9999.0)
	s.clear_events()
	s.hurt(shell, 3.0)
	check(s.sounds == ["clank", "hit"], "鐵殼蟲擋掉小傷害照舊「鏗」一聲 (%s)" % [s.sounds])
	for id: String in Sfx.HITS:
		check(Sfx.share(id) == "hit" and Sfx.rule(id) == Sfx.RULES.hit, "%s 和其他受擊聲共用間隔和數量上限" % id)
	var soft := wave_stats(AudioStreamWAV.load_from_file(Sfx.file("hit")))
	var hard := wave_stats(Sfx.build(Sfx.defs().hit_shell))
	var big := wave_stats(Sfx.build(Sfx.defs().hit_big))
	for w: Array in [["硬殼", hard], ["大隻", big]]:
		check(w[1].peak > 0.05 and w[1].peak <= soft.peak and w[1].loud <= soft.loud, "%s的受擊聲聽得到, 但不比原本的大聲 (峰值 %.3f / %.3f, 最響的 30 毫秒 %.3f / %.3f)" % [w[0], w[1].peak, soft.peak, w[1].loud, soft.loud])
	check(big.pitch < 400.0 and hard.pitch > 800.0 and hard.pitch < 1500.0, "大隻的低沉、硬殼的比較高、又比「鏗」低 (約 %d、%d Hz)" % [big.pitch, hard.pitch])


# 16-bit 單聲道波形的 {峰值, 最響的 30 毫秒平均音量, 最響那 30 毫秒裡最強的頻率}
func wave_stats(w: AudioStreamWAV) -> Dictionary:
	check(w.format == AudioStreamWAV.FORMAT_16_BITS and not w.stereo, "量波形: 是 16-bit 單聲道")
	var n := w.data.size() / 2
	var span := mini(n, int(w.mix_rate * 0.03))
	var peak := 0.0
	var loud := 0.0
	var at := 0
	for from in range(0, n - span + 1, maxi(1, span / 6)):
		var sum := 0.0
		for i in range(from, from + span):
			var v := w.data.decode_s16(i * 2) / 32768.0
			peak = maxf(peak, absf(v))
			sum += v * v
		if sqrt(sum / span) > loud:
			loud = sqrt(sum / span)
			at = from
	var pitch := 0.0
	var best := 0.0
	for hz in range(60, 4000, 30):
		var re := 0.0
		var im := 0.0
		for i in span:
			var v := w.data.decode_s16((at + i) * 2) / 32768.0
			re += v * cos(TAU * hz * i / w.mix_rate)
			im += v * sin(TAU * hz * i / w.mix_rate)
		if re * re + im * im > best:
			best = re * re + im * im
			pitch = hz
	return {"peak": peak, "loud": loud, "pitch": pitch}


# 夜裡越危險越緊: 備戰音樂變小, 咬車的怪越多音樂越大聲、咬木頭越密, 頭目在就放滿
func check_night_tension() -> void:
	var Music = load("res://music.gd")
	var Sfx = load("res://sfx.gd")
	var s := fresh()
	check(Music.loudness(s) == 1.0, "白天音樂是原本的音量")
	s.clock = 0.0
	var last := 1.1
	var down := true
	for i in 16:
		s.rest = D.DUSK_REST - i * 0.99
		down = down and Music.loudness(s) < last and Music.loudness(s) >= Music.QUIET
		last = Music.loudness(s)
	check(down and last < Music.QUIET + 0.05, "備戰: 音樂一路慢慢變小, 不會小到沒有 (最後 %.2f)" % last)
	s.rest = 0.0
	s.night = true
	var loud: Array = []
	var gaps: Array = []
	for n in D.BEAST_BITERS + 4:
		s.biters = n
		loud.append(Music.loudness(s))
		gaps.append(Sfx.bite_gap(n))
	var up := true
	for n in range(1, loud.size()):
		up = up and (loud[n] > loud[n - 1] if n <= D.BEAST_BITERS else loud[n] == loud[n - 1]) and gaps[n] <= gaps[n - 1]
	check(up and is_equal_approx(loud[0], Music.QUIET) and is_equal_approx(loud.back(), Music.CROWDED) and Music.QUIET > 0.0 and Music.CROWDED < 1.0, "夜裡音樂: 咬車的怪越多越大聲, 有上下限 (%s)" % [loud])
	check(is_equal_approx(gaps[1], 0.7) and is_equal_approx(gaps.back(), Sfx.RULES.bite[0]), "咬木頭的聲音: 越多隻越密, 有上限 (%s)" % [gaps])
	s.biters = 0
	add(s, "角獸王", s.beast + Vector2(600, 0))
	check(Music.loudness(s) == 1.0, "頭目在場: 音樂放滿")
	for mates in [0, 2]:  # 咬車的怪真的數得到 (多人分群移動時也是)
		s = fresh()
		if mates > 0:
			s.add_mates(mates)
		s.night = true
		for i in 9:
			add(s, "重甲", s.beast + D.WAGON_BODY[0].position + Vector2(-22, 10 + i), 9999.0)
		s.hero = s.beast + Vector2(-3000, 0)
		for m in s.mates:
			m.hero = s.hero
		s.move_enemies(0.01)
		check(s.biters == D.BEAST_BITERS, "%d 人: 數得到幾隻在咬車, 最多 %d (現在 %d)" % [mates + 1, D.BEAST_BITERS, s.biters])
		s.enemies.clear()
		s.move_enemies(0.01)
		check(s.biters == 0, "%d 人: 怪清掉就歸零" % (mates + 1))


# 蓋一座塔讓它打一隻怪, 回傳它開火的聲音
# 一般招和絕招 (武器進化、塔滿級) 的聲音分開
func check_ult_sounds(Sfx) -> void:
	var heard := {}
	for w: String in D.EVOLVED:
		var pair: Array = []
		for big in [false, true]:
			var s := fresh()
			s.weapons = {w: D.WEAPON_MAX_LV}
			s.evolved = {w: true} if big else {}
			var foe := add(s, "爬行者", s.hero + Vector2(80, 0), 99999.0)
			var got: Array = []
			for i in 120:
				foe.pos = s.hero + Vector2(s.axe_reach() if w == "旋斧" else 80.0, 0).rotated(i * 0.05 if w == "旋斧" else 0.0)
				s.clear_events()
				load("res://logic/weapons.gd").attack(s, 0.05)
				got = s.sounds.filter(func(id: String) -> bool: return Sfx.share(id) != "hit" and id != "kill")
				if not got.is_empty():
					break
			pair.append(got[0] if not got.is_empty() else "")
		check(pair[0] != "" and pair[1] == pair[0] + "_ult" and Sfx.ULT.has(pair[0]), "%s: 進化後換成絕招的聲音 (%s)" % [w, pair])
		heard[pair[0]] = true
	for kind: String in D.TOWERS:
		var small := tower_sound(kind)
		check(small != "" and tower_sound(kind, D.TOWER_MAX_LV) == small + "_ult", "%s: 滿級換成絕招的聲音" % kind)
		heard[small] = true
	check(heard.size() == Sfx.ULT.size(), "每個絕招聲音都有招式在用")
	for id: String in Sfx.ULT:
		check(Sfx.RULES.has(id + "_ult") and AudioStreamWAV.load_from_file(Sfx.file(id + "_ult")).data != AudioStreamWAV.load_from_file(Sfx.file(id)).data, "%s 的絕招有自己的音檔和混音規則" % id)
	# 震地錘: 敲下去之後要有碎石和低鳴的餘韻, 不能只有「咚」一聲 (試玩覺得太短)
	check(ring_time(Sfx.file("hammer")) > 0.9 and ring_time(Sfx.file("hammer_ult")) > ring_time(Sfx.file("hammer")) + 0.3, "震地錘夠長, 地裂更長 (%.2f / %.2f 秒)" % [ring_time(Sfx.file("hammer")), ring_time(Sfx.file("hammer_ult"))])


# 音檔從開始到聲音低於 -40 dB 有多久 (每 0.05 秒量一次)
func ring_time(path: String) -> float:
	var w := AudioStreamWAV.load_from_file(path)
	var span := int(w.mix_rate * 0.05)
	var last := 0.0
	for from in range(0, w.data.size() / 2 - span, span):
		var sum := 0.0
		for i in range(from, from + span):
			sum += pow(w.data.decode_s16(i * 2) / 32768.0, 2)
		if sqrt(sum / span) > 0.01:
			last = float(from + span) / w.mix_rate
	return last


func tower_sound(kind: String, lv := 1) -> String:
	var s := fresh()
	s.weapons = {}
	s.stored = 999
	s.hero = s.slot_pos(0)
	s.build(kind)
	if lv > 1:
		s.towers[0].lv = lv
	if kind == "修補塔":
		s.beast_hp = s.beast_max - 50.0
	add(s, "爬行者", s.slot_pos(0) + Vector2(60, 0), 9999.0)
	s.clear_events()
	s.run_towers(0.01)
	for id in s.sounds:
		if id.begins_with("t_"):
			return id
	return ""


# 位置表必須涵蓋既有功能，且每個等級真的有可用、可點的像素圖。
# 12/15 破解版: 資源補滿、花掉再補回來; 不會把已經比較多的數字變少; 正常存檔的路徑不變
func check_cheat() -> void:
	var p: Dictionary = Meta.clean({"bones": 5, "lv": {"堅韌": 2}})
	p = Meta.cheat(p)
	check(p.bones == Meta.CHEAT_BONES and p.wood == Meta.CHEAT_MATERIAL and p.stone == Meta.CHEAT_MATERIAL, "破解版: 獸骨、木頭、石頭補滿")
	check(p.citizens == D.JOBS.size() * D.JOB_MAX and p.rescued.size() == D.NPCS.size() and p.lv["堅韌"] == 2, "破解版: 國民夠派滿所有工作、路邊的人都救回來, 已經買的強化不變")
	check(Meta.buy(p, "堅韌") and p.bones < Meta.CHEAT_BONES, "破解版也照常扣獸骨買東西")
	Meta.cheat(p)
	check(p.bones == Meta.CHEAT_BONES, "破解版: 花掉的獸骨補回來")
	p.bones = Meta.CHEAT_BONES * 2
	check(Meta.cheat(p).bones == Meta.CHEAT_BONES * 2, "破解版: 本來就比較多的不會變少")
	var Game = load("res://game.gd")
	check(Game.CHEAT_SAVE != Game.SAVE, "破解版的存檔和正常版分開")


func check_town_hub() -> void:
	var expected := {"城門": "gate", "鐵匠鋪": "smith", "酒館": "shop", "收容所": "shelter", "城堡": "throne"}
	var ids: Array[String] = []
	var navs: Array[int] = []
	var snowy: Array[String] = ["res://assets/town_hub/hub_land.png", "res://assets/town_hub/hub_side_l.png", "res://assets/town_hub/hub_side_r.png"]
	check(D.TOWN_HUB_LAYOUT.size() == D.TOWN_BUILDS.size() + expected.size(), "王城一覽: 五個選單與所有建造功能各有一個位置")
	for entry: Dictionary in D.TOWN_HUB_LAYOUT:
		var id: String = entry.id
		check(not ids.has(id) and not navs.has(entry.nav), "王城一覽: id、巡覽次序不重複 " + id)
		ids.append(id)
		navs.append(entry.nav)
		check(entry.pos is Vector2 and entry.size is Vector2 and entry.size.x > 0 and entry.size.y > 0, "王城一覽: 有位置和非零尺寸 " + id)
		var rect := Rect2(entry.pos - Vector2(entry.size.x / 2.0, entry.size.y), entry.size)
		check(Rect2(Vector2.ZERO, Vector2(640, 400)).encloses(rect), "王城一覽: 建築完整位於原生畫面內 " + id)
		if D.TOWN_BUILDS.has(id):
			check(entry.levels == D.TOWN_BUILDS[id].cost.size() + 1 and entry.page == "", "王城一覽: 圖張數包含 Lv0 並沿用原本升級上限 " + id)
		else:
			check(expected.get(id, "") == entry.page and entry.levels == (2 if id == "收容所" else 1), "王城一覽: 選單建築沿用原頁面 " + id)
		var files: Array[String] = []
		for lv in (entry.levels if D.TOWN_BUILDS.has(id) else 1):
			files.append("res://assets/town_hub/" + entry.prefix + (str(lv) if D.TOWN_BUILDS.has(id) else "") + ".png")
		if id == "收容所":
			files.append("res://assets/town_hub/" + entry.prefix + "_shut.png")
			files.append("res://assets/town_hub/hub_ruin_shelter_shut.png")
		if D.TOWN_REPAIRS.has(id):  # 還沒修好的樣子: 大小、輪廓和修好的一樣
			files.append("res://assets/town_hub/" + str(entry.prefix).replace("hub_", "hub_ruin_") + ".png")
		for path: String in files:
			if id != "城堡":  # 城堡的雪在底圖那一張裡
				snowy.append(path)
			if not FileAccess.file_exists(path):
				check(false, "王城一覽: 圖檔存在 " + path)
				continue
			var image := Image.load_from_file(ProjectSettings.globalize_path(path))
			if image == null or image.is_empty():
				check(false, "王城一覽: 圖檔可讀取 " + path)
				continue
			check(image.get_size() == Vector2i(entry.size), "王城一覽: 像素圖尺寸與點擊座標相符 " + path)
			var opaque := 0
			var clear := 0
			var fractional := 0
			for y in image.get_height():
				for x in image.get_width():
					var alpha := image.get_pixel(x, y).a
					if alpha == 1.0:
						opaque += 1
					elif alpha == 0.0:
						clear += 1
					else:
						fractional += 1
			check(opaque > 0 and clear > 0 and fractional == 0, "王城一覽: 前景非空、保留透明空白、沒有半透明像素 " + path)
	for path: String in snowy:  # 冬天的雪只疊在圖上有東西的地方, 而且蓋不到一半 (牆要留著原色)
		var snow := path.replace("/hub_", "/hub_snow_")
		var under := Image.load_from_file(ProjectSettings.globalize_path(path))
		var white := Image.load_from_file(ProjectSettings.globalize_path(snow)) if FileAccess.file_exists(snow) else null
		check(white != null and white.get_size() == under.get_size(), "王城的冬天: 有一樣大的雪 " + snow)
		if white == null:
			continue
		var on := 0
		var solid := 0
		var stray := 0
		for y in under.get_height():
			for x in under.get_width():
				solid += int(under.get_pixel(x, y).a > 0.0)
				on += int(white.get_pixel(x, y).a > 0.0)
				stray += int(white.get_pixel(x, y).a > 0.0 and under.get_pixel(x, y).a == 0.0)
		check(on > 0 and stray == 0 and on < solid * 0.6, "王城的冬天: 雪只在屋頂和朝上的地方 %s (%d／%d)" % [snow, on, solid])
	for id: String in D.TOWN_BUILDS:
		check(ids.has(id), "王城一覽: 沿用建築 " + id)
	for id: String in expected:
		check(ids.has(id), "王城一覽: 沿用選單 " + id)
	navs.sort()
	check(navs == range(D.TOWN_HUB_LAYOUT.size()), "王城一覽: 鍵盤／手把巡覽順序連續且完整")


# D-076 提議中: 王城一開始是破的, 救回越多國民修好越多棟
func check_town_repairs() -> void:
	var fixed := func(citizens: int) -> int: return D.TOWN_REPAIRS.keys().filter(func(id: String) -> bool: return Meta.repaired({"citizens": citizens}, id)).size()
	check(fixed.call(0) == 0 and Meta.repaired({}, "酒館") == false, "王城修復: 一開始每一棟都是破的")
	check(fixed.call(0) < fixed.call(2) and fixed.call(2) < fixed.call(5) and fixed.call(5) < fixed.call(10) and fixed.call(10) == D.TOWN_REPAIRS.size(), "王城修復: 0、2、5、10 位國民看起來都不一樣, 10 位全修好")
	check(Meta.repaired({"citizens": 0}, "城門"), "王城修復: 不在修復名單上的建築照舊")
	for id: String in ["cottage0", "cottage1", "cottage2", "cottage3", "market", "stall"]:
		var pair: Array = ["res://assets/town_hub/hub_ruin_%s.png" % id, "res://assets/town_hub/hub_snow_ruin_%s.png" % id]
		check(FileAccess.file_exists(pair[0]) and FileAccess.file_exists(pair[1]), "王城修復: 有破的圖和它的雪 " + id)


# D-077 提議中: 王座廳的主線和國王的話照進度變, 只看資料
func check_story() -> void:
	var Story := preload("res://logic/story.gd")
	var Town := preload("res://view/town.gd")
	var done := func(p: Dictionary) -> int: return Story.steps(p).filter(func(one: Array) -> bool: return one[1]).size()
	var slain := func(names: Array) -> Dictionary: return {"citizens": 6, "wins": 1, "runs": 0, "codex": {"slain": names.reduce(func(all: Dictionary, n: String) -> Dictionary: all[n] = 1; return all, {})}}
	var fresh_save := {"citizens": 0, "wins": 0}
	var whole: Dictionary = slain.call(D.BOSSES)
	var after: Dictionary = slain.call(D.BOSSES + [D.LAST_BOSS])
	check(done.call(fresh_save) == 0 and done.call(slain.call([])) == 2 and done.call(slain.call(["角獸王"])) == 3 and Story.steps({"wins": 0, "codex": {"slain": {"角獸王": 1}}})[1][1] == false and done.call(whole) == 5 and done.call(after) == 6, "王座廳: 主線一步一步打勾")
	check(Story.steps(slain.call([]))[-1][0] == "？？？" and "空王" in Story.steps(whole)[-1][0], "王座廳: 碎片集滿之前不說最後打誰")
	var nexts := [fresh_save, slain.call([]), slain.call(["角獸王"]), whole, after].map(func(p: Dictionary) -> String: return Story.next(p))
	check(nexts.all(func(line: String) -> bool: return nexts.count(line) == 1) and D.BOSSES[1] in nexts[2], "王座廳: 每一步的下一步都不一樣 %s" % [nexts])
	var heard := {}
	for last: Dictionary in [{}, {"won": true, "days": 5}, {"won": false, "days": 1}, {"won": false, "days": 2}, {"won": false, "days": 4}, {"won": false, "days": 4, "boss": true}, {"won": true, "days": 5, "story": "shard"}, {"won": true, "days": 5, "story": "whole"}, {"won": true, "days": 5, "story": "ended"}]:
		heard[Story.king(fresh_save, last)[0]] = true
	check(heard.size() == 9, "王座廳: 國王照上一局的勝敗說不同的話 (%d 種)" % heard.size())
	check(range(0, 12).map(func(n: int) -> String: return Story.king({"citizens": n}, {})[0]).reduce(func(all: Dictionary, line: String) -> Dictionary: all[line] = 1; return all, {}).size() == 4, "王座廳: 國王照救回幾人說不同的話")
	check(Story.steps({"citizens": 0, "rescued": ["獵戶"]})[0][1] and Story.king({"citizens": 2, "rescued": ["獵戶", "藥師", "老兵"]}, {})[0] == Story.king({"citizens": 2}, {})[0], "王座廳: 救回有名字的人也算救到人; 國王講街上的樣子只看國民, 和修房子一樣")
	check(Story.king(fresh_save, {"won": false, "days": 20})[0] != Story.king(fresh_save, {"won": false, "days": 4})[0], "王座廳: 無盡模式走很遠才輸, 不說只差幾個夜晚")
	check(D.BOSSES.all(func(b: String) -> bool: return Story.FALLEN.has(b) and Story.king(slain.call([b]), {})[-1] == Story.FALLEN[b]), "王座廳: 打倒每一隻頭目都有一句")
	check(not "先王" in str([Story.RETURNED, Story.PEOPLE, Story.FALLEN, nexts]), "王座廳: 國王不提先王 (他是誰還沒決定)")
	# 鏡頭: 底圖沒有比畫面寬就不動; 比較寬時最多走到底圖的邊
	check(Town.pan_range(0.0, 640.0, 640.0) == Vector2.ZERO and Town.pan_range(0.0, 640.0, 948.0) == Vector2.ZERO, "王城鏡頭: 底圖不夠寬時不動")
	check(Town.pan_range(-161.0, 801.0, 640.0) == Vector2(-161, 0) and Town.pan_range(-161.0, 801.0, 712.0) == Vector2(-89, 0), "王城鏡頭: 底圖比畫面寬時左右走到底圖的邊")


# 王城的日期、天色、四季 (logic/calendar.gd)
func check_calendar() -> void:
	var C := Calendar
	check(C.sun(0.5).y < 40.0 and C.sun(0.0).y > 150.0 and C.sun(8.0 / 24.0).x > C.sun(16.0 / 24.0).x, "王城的太陽從右邊升起、中午最高、往左邊落下, 半夜看不到")
	check(C.moon(0.0).y < 60.0 and C.moon(0.5).y > 150.0 and C.moon(20.5 / 24.0).x > C.moon(4.0 / 24.0).x, "王城的月亮晚上一樣走一道弧線, 中午看不到")
	check(C.day(C.START) == 1 and C.season(C.START) == 0 and C.part(C.START) == "傍晚", "王城: 新存檔從春季第 1 天傍晚開始")
	check(C.season(9.99) == 0 and C.season(10.0) == 1 and C.season(39.9) == 3 and C.season(40.0) == 0, "王城: 每 10 天換一季, 四季輪完再從春天來")
	var back := C.returned(C.START, 5)
	check(C.day(back) == 6 and C.part(back) == "傍晚" and C.day(C.returned(3.9, 0)) == 5, "王城: 出征撐了幾天, 日期就過幾天, 回來是傍晚")
	var smooth := true
	for k in 2400:
		var now := C.light(k / 2400.0)
		smooth = smooth and now[2] >= 0.0 and now[2] <= 1.0 and absf(C.dark((k + 1) / 2400.0) - C.dark(k / 2400.0)) < 0.02
	check(smooth and C.dark(0.0) == 1.0 and C.dark(0.5) == 0.0, "王城: 天色慢慢換, 不會突然變")
	for junk: Variant in [null, "x", -1.0, NAN, INF, 1e9, []]:
		check(C.clean(junk) == C.START, "王城: 存檔裡壞掉的日期從第 1 天開始 (%s)" % [junk])
	check(C.clean(12) == 12.0 and C.clean(12.25) == 12.25, "王城: 好的日期照舊")
	var seen := {}
	var jump := 0.0
	for k in 80 * 48:  # 兩年, 每半小時看一次
		var at := k / 48.0
		seen[[C.season(at), C.weather(at)]] = true
		var a: Array = C.sky(at)
		var b: Array = C.sky(at + 1.0 / 480.0)
		for i in 4:
			jump = maxf(jump, absf(a[i] - b[i]))
	var kinds := func(s: int) -> Array: return seen.keys().filter(func(one: Array) -> bool: return one[0] == s).map(func(one: Array) -> String: return one[1])
	check(range(3).all(func(s: int) -> bool: return kinds.call(s).has("雨") and not kinds.call(s).has("雪")) and kinds.call(3).has("雪") and not kinds.call(3).has("雨"), "王城: 冬天才下雪, 其他季節下雨")
	check(range(4).all(func(s: int) -> bool: return kinds.call(s).has("晴") and kinds.call(s).has("多雲")) and kinds.call(0).has("霧") and seen.keys().all(func(one: Array) -> bool: return C.WEATHERS.has(one[1])), "王城: 每一季都有晴天和多雲, 天氣只有寫好的那幾種")
	check(C.weather(C.START) == "晴" and C.weather(23.7) == C.weather(23.7), "王城: 第一次進來是晴天; 同一個時間問幾次都一樣")
	check(jump < 0.03, "王城: 天氣慢慢換, 十二秒內最多變一點點 (%.3f)" % jump)
	check(C.seasons(8.5)[2] == 0.0 and C.seasons(9.999)[2] > 0.99 and C.seasons(9.5) == [0, 1, C.seasons(9.5)[2]] and C.seasons(10.0)[0] == 1 and C.seasons(39.9)[1] == 0, "王城: 每季最後一天慢慢變成下一季, 半夜接得起來")


# 王城的居民、水、水車: 路線一點一點對著真的圖查 (不是只對自己寫的範圍)
func check_town_life() -> void:
	var L = load("res://view/town_life.gd")
	var T = load("res://view/town.gd")
	var pic := func(name: String) -> Image: return Image.load_from_file(ProjectSettings.globalize_path("res://assets/town_hub/%s.png" % name))
	for i in L.SIZES.size():
		var cell := Vector2i(L.SIZES[i] * 2 + 8, L.SIZES[i] * 2 + 6)
		check((pic.call("hub_folk%d" % i) as Image).get_size() == Vector2i(cell.x * L.FRAMES, cell.y * 12), "王城居民: 圖的格數和 town_life.gd 寫的一樣 (第 %d 種身高)" % i)
	var naps := {}
	var cut := false
	for seed in 40:
		var last := 0
		for i in 960:  # 兩分鐘, 一秒看 8 次
			var pose: int = L.nap(i / 8.0, seed) / 4
			naps[pose] = true
			cut = cut or (pose == 0 and last not in [0, 1, 3, 5]) or (last == 0 and pose not in [0, 1, 3, 5])  # 睡姿只接最小的動作: 不會做到一半突然躺平
			last = pose
	check(naps.size() == T.BEAST_POSES and not cut and L.nap(0.0, 7) == 0, "王城休息的巨獸: 甩尾巴、踢腳、抬頭、打呵欠、伸懶腰都會出現, 動作做完才回去睡; 減少閃光時不動")
	var resting: Image = pic.call("hub_beast")
	check(resting.get_size() == Vector2i(172 * 4, 154 * T.BEAST_POSES), "王城休息的巨獸: 圖是 4 格呼吸 x 每一種姿勢")
	var stray := []
	for pose: int in T.BEAST_EYES:
		for breath in 4:
			var orange := 0
			for i in 4:
				var eye := resting.get_pixelv(Vector2i(T.BEAST_EYES[pose]) + Vector2i(breath * 172 + i % 2, pose * 154 + i / 2))
				orange += 10 if eye.r > 0.3 and eye.r > eye.g * 1.5 else int(eye.r > 0.8)  # 橘的, 或中間最亮的一點; 骨板全是淺黃, 不算
			if orange < 12:
				stray.append([pose, breath, orange])
	check(stray.is_empty() and T.BEAST_EYES.size() >= 9, "王城休息的巨獸: 夜裡眼睛的光畫在睜開的眼睛上 %s" % [stray])
	var ground: Image = pic.call("hub_backdrop")
	var water: Image = pic.call("hub_water")
	var steady := true
	var bank := 0
	for y in 224:
		for x in 208:
			var wet := water.get_pixel(x, y).a > 0.0
			for f in 24:
				steady = steady and (water.get_pixel(x + f % 6 * 208, y + f / 6 * 224).a > 0.0) == wet
			var under := ground.get_pixel(420 + x, 176 + y)
			if wet and under.b < under.r - 0.05:
				bank += 1
	check(steady and bank == 0, "王城的溪: 每一格只動水的像素, 不碰岸和石頭 (%d 格不是水)" % bank)
	var wheel: Image = pic.call("hub_wheel")
	var turned := 0
	for y in range(12, 49):
		for x in range(12, 36):  # 輪子正面 (底圖 542～566, 198～235)
			if Vector2((x - 23.5) / 13.0, (y - 30.0) / 19.0).length() < 1.0:
				for f in 8:
					var cell := Vector2i(x + f % 4 * 90, y + f / 4 * 60)
					steady = steady and wheel.get_pixelv(cell).a == 1.0
				turned += int(wheel.get_pixel(x, y) != wheel.get_pixel(x + 90, y))
	var fall: Image = pic.call("hub_wheel_water")
	var wet := {}
	for y in 60:
		for x in 90:
			if fall.get_pixel(x, y).a > 0.0:
				wet[Vector2i(530 + x, 186 + y)] = true
	for y in 224:
		for x in 208:
			if water.get_pixel(x, y).a > 0.0 and y < 50:
				wet[Vector2i(420 + x, 176 + y)] = true
	var flood := [Vector2i(546, 242)]  # 從輪子底下的水往回找, 找得到上游
	var been := {flood[0]: true}
	while not flood.is_empty():
		var at: Vector2i = flood.pop_back()
		for dy in range(-3, 4):  # 葉板的邊把水隔成一階一階
			for dx in range(-2, 3):  # 槽上架著一格寬的橫木
				var next := at + Vector2i(dx, dy)
				if wet.has(next) and not been.has(next):
					been[next] = true
					flood.append(next)
	check(been.keys().any(func(p: Vector2i) -> bool: return p.x > 612 and p.y < 186), "水車: 水從上游的溪、引水槽、輪子一路接到底下的溪")
	check(range(549, 558).any(func(x: int) -> bool: return been.has(Vector2i(x, 203))) and not range(560, 575).any(func(x: int) -> bool: return been.has(Vector2i(x, 215))), "水車: 水澆在輪子頂上, 從左邊帶下去")
	check(steady and turned > 60, "水車: 每一格的外框一樣大, 輻條真的有轉 (%d 個像素換了)" % turned)
	var popped := ""
	var most := 0
	var sky := 0
	for day in 6:
		var old := []
		for k in int(Calendar.DAY_SECONDS * 10.0):  # 鳥: 只能在畫面外出現、消失
			var now: Array = L.birds(day + k / (Calendar.DAY_SECONDS * 10.0))
			most = maxi(most, now.size())
			sky += int(not now.is_empty())
			for pair: Array in [[old, now], [now, old]]:
				for bird: Array in pair[0]:
					var half: Vector2 = L.BIRD_CELLS[bird[1]] / 2.0
					if Rect2(-half, Vector2(640, 400) + half * 2.0).has_point(bird[0]) and not pair[1].any(func(other: Array) -> bool: return other[0].distance_to(bird[0]) < 12.0):
						popped += "第 %d 天 %.1f 點 %s；" % [day, k / Calendar.DAY_SECONDS * 2.4, bird[0]]
			old = now
	check(popped == "" and most <= 6 and sky > 0, "王城的鳥: 從畫面外飛進來、飛出去才不見, 同時最多 %d 隻 %s" % [most, popped.left(200)])
	check(L.birds(2.0).is_empty() and L.birds(2.9).is_empty(), "王城的鳥: 晚上沒有鳥")
	for day: String in L.DAYS:
		var plan: Array = L.whole_day(day)
		var slept := 0
		var last := {}
		var earth := 0
		var steps := 0
		var bad := ""
		for k in int(Calendar.DAY_SECONDS * 10.0) + 1:  # 一整天: 出門、上工、晚上、回家
			var one: Dictionary = L.at(day, k * 0.1)
			slept += int(one.hidden and (one.pos == L.HOMES[L.SHIFTS[day][2]]))
			var feet := Vector2i(one.pos)
			if not last.is_empty() and one.pos.distance_to(last.pos) > 3.0:
				bad += "跳位 %s->%s；" % [last.pos, one.pos]
			last = one
			if one.hidden or one.on == "城牆":
				continue
			var hue := ground.get_pixelv(feet)
			if one.on == "":
				var bridge := Geometry2D.is_point_in_polygon(one.pos, L.BRIDGE)
				var spot := feet - Vector2i(420, 176)
				if not bridge and Rect2i(0, 0, 208, 224).has_point(spot) and water.get_pixelv(spot).a > 0.0:
					bad += "踩在水上 %s；" % one.pos
				steps += 1
				earth += int(hue.r > hue.g * 1.16 or bridge or one.cover != "")  # 泥土、石板、木橋偏紅; 草地的紅綠差不多
			else:
				var ladder: Rect2 = L.LADDERS[one.on]
				var held := ladder.has_point(one.pos)
				for roof: Array in L.ROOFS[one.on]:
					held = held or Geometry2D.is_point_in_polygon(one.pos, roof)
				for entry: Dictionary in D.TOWN_HUB_LAYOUT:
					if entry.id == one.on:
						var house: Image = pic.call(entry.prefix)
						var in_pic := feet - Vector2i(entry.pos - Vector2(entry.size.x / 2.0, entry.size.y))
						held = held and (one.climbing or house.get_pixelv(in_pic).a > 0.0)
				if not held:
					bad += "屋頂上踩空 %s；" % one.pos
		check(plan[1][-2][0] < Calendar.DAY_SECONDS * 0.87 and slept > Calendar.DAY_SECONDS * 1.3, "王城居民「%s」會回家睡覺 (%.0f 秒)" % [day, slept * 0.1])
		var hour := 4.0 if day != "守城門" else 12.0  # 守城門的值夜班, 白天睡
		check(L.at(day, hour * Calendar.DAY_SECONDS / 24.0).hidden or day in ["推石車", "敲石頭"], "王城居民「%s」%d 點在睡覺" % [day, hour])
		check(bad == "", "王城居民「%s」的路線: %s" % [day, bad.left(200)])
		check(steps == 0 or earth >= steps * 0.7, "王城居民「%s」走在路上, 不是草上 (%d／%d)" % [day, earth, steps])
	var nine := ["國民", "遊民", "士兵", "國民", "遊民", "士兵", "國民", "遊民", "士兵"]
	var bare: Array = L.assign(nine, {"收容所": 1})
	var full: Array = L.assign(["伐木工", "採石工", "礦工"] + nine.slice(3), {"收容所": 1, "伐木場": 3, "採石場": 3})
	var once := func(days: Array) -> bool: return days.all(func(day: String) -> bool: return days.count(day) == 1)
	check(once.call(bare) and once.call(full), "王城居民: 九個人各做各的 %s %s" % [bare, full])
	check(bare.all(func(day: String) -> bool: return not day in ["鋸木頭", "劈柴", "搬木頭", "敲石頭", "推石車"]), "王城居民: 還沒蓋的地方沒有人去工作 %s" % [bare])
	check(full.slice(0, 3) == ["鋸木頭", "敲石頭", "推石車"], "王城居民: 工人做自己的工作 %s" % [full])
	check(L.at("去城堡", 200.0, true) == L.at("去城堡", 230.0, true) and L.birds(3.4, true) == L.birds(3.8, true), "王城: 減少閃光時人和鳥都不動")


# 特效的像素圓和環: 每一格只畫一次 (半透明疊兩次會變深), 最外圈離真正的範圍不超過一格; 爆炸、毒池的圖大小和檔名一致
func pixel_fx_tests() -> void:
	var F = load("res://view/fx.gd")
	for r: float in [3.0, 9.0, 26.0, 60.0, 151.0, 290.0]:
		for wide: float in [2.0, 6.0]:
			for flat: float in [1.0, 0.5]:
				var n: int = F.cells(r + wide / 2.0)
				var m := maxi(1, roundi(n * flat))
				var rows: PackedInt32Array = F.ring_rows(n, m, roundi(wide / F.PX))
				var seen := {}
				var twice := 0
				var right := 0
				for i in range(0, rows.size(), 3):
					for x in range(rows[i + 1], rows[i + 2]):
						twice += 1 if seen.has(Vector2i(x, rows[i])) else 0
						seen[Vector2i(x, rows[i])] = true
						right = maxi(right, x + 1)
				var what := "半徑 %d、粗 %d、壓扁 %.1f 的像素環" % [r, wide, flat]
				check(not seen.is_empty() and twice == 0, what + ": 每一格只畫一次")
				check(right == n and absf(n * F.PX / 2.0 - r - wide / 2.0) <= F.PX, what + ": 最外圈離範圍不超過一格")
	for shape: Array in [[40, 40, 3, 1.0], [150, 150, 20, 1.0], [60, 30, 4, 0.5]]:  # 一圈切成幾段弧畫, 合起來剛好是一整圈
		for span: int in [1, 5, 32]:
			var ring_cells := 0
			var arc_cells := {}
			var twice := 0
			var whole: PackedInt32Array = F.ring_rows(shape[0], shape[1], shape[2])
			for i in range(0, whole.size(), 3):
				ring_cells += whole[i + 2] - whole[i + 1]
			for from in range(0, F.STEPS, span):
				var rows: PackedInt32Array = F.arc_rows(shape[0], shape[1], shape[2], from, mini(span, F.STEPS - from), shape[3])
				for i in range(0, rows.size(), 3):
					for x in range(rows[i + 1], rows[i + 2]):
						twice += 1 if arc_cells.has(Vector2i(x, rows[i])) else 0
						arc_cells[Vector2i(x, rows[i])] = true
			check(twice == 0 and arc_cells.size() == ring_cells, "像素弧: %d 格寬的環切成 %d 步一段, 合起來不多不少 (%d／%d)" % [shape[0], span, arc_cells.size(), ring_cells])
	var pieces: Dictionary = preload("res://view/fx_atlas.gd").PIECES
	# 集氣: 冷卻快好、附近有怪才開始; 放出去就炸開; 怪跑了就散掉; 不會連兩次同一種; 不改冷卻
	var Charge := preload("res://view/fx_charge.gd")
	var no_art := []
	for spell: String in Charge.SPELLS:
		for id: String in [Charge.SPELLS[spell][0], Charge.SPELLS[spell][1]]:
			if not pieces.has(id):
				no_art.append(id)
	check(no_art.is_empty(), "集氣: 每一招的光球和光點都有圖 %s" % [no_art])
	var cast := fresh()
	cast.weapons = {"寒霜": 3}
	cast.weapon_cd = {"寒霜": 0.4}
	cast.enemies.clear()
	var fx := FakeFx.new()
	Charge.tick(fx, cast, 0.1)
	check(fx.charges.is_empty(), "集氣: 附近沒有怪就不集氣")
	add(cast, "爬行者", cast.hero + Vector2(80, 0), 999.0)
	var ways := []
	for i in 12:
		cast.weapon_cd["寒霜"] = 0.4
		Charge.tick(fx, cast, 0.1)
		ways.append(fx.last_way.get("0|寒霜", -1))
		check(fx.charges.size() == 1 and cast.weapon_cd["寒霜"] == 0.4, "集氣: 冷卻剩 0.4 秒開始, 不改冷卻")
		cast.weapon_cd["寒霜"] = 2.5
		Charge.tick(fx, cast, 0.1)
		check(fx.charges["0|寒霜"].gone >= 0.0, "集氣: 招式放出去, 光球炸開")
		Charge.tick(fx, cast, 0.4)
	check(fx.charges.is_empty() and range(1, 12).all(func(i: int) -> bool: return ways[i] != ways[i - 1]), "集氣: 炸完就收掉, 不會連兩次同一種走法 %s" % [ways])
	cast.weapon_cd["寒霜"] = 0.2
	Charge.tick(fx, cast, 0.1)
	cast.weapon_cd["寒霜"] = -0.1
	for i in 6:
		Charge.tick(fx, cast, 0.1)
	check(fx.charges.is_empty(), "集氣: 招式一直沒放就散掉")
	var spots: Dictionary = preload("res://view/fx_atlas.gd").FRAMES
	var sheets: Array = ["atlas", "ultimate", "ground", "coarse"].map(func(n: String) -> Vector2: return load("res://assets/fx/pixelfx/%s.png" % n).get_size())
	var outside := []
	for id: String in pieces:
		var a: Array = pieces[id]
		var at: Array = spots.get(id, [])
		var good: bool = at.size() == a[1] * a[2] * 6 and a[3] > 0.0
		for i in range(0, at.size(), 6):
			good = good and at[i] + at[i + 2] <= sheets[a[0]].x and at[i + 1] + at[i + 3] <= sheets[a[0]].y
		if not good:
			outside.append(id)
	check(sheets.all(func(v: Vector2) -> bool: return v.x <= 4096 and v.y <= 4096), "特效的圖不超過 4096 (舊顯示卡和網頁版的上限) %s" % [sheets])
	check(outside.is_empty() and pieces.size() > 20, "特效零件: %d 種都在圖裡 %s" % [pieces.size(), outside])
	for size: int in F.POOLS:
		check(F.POOLS[size].get_size() == Vector2(F.POND_GROW + F.POND_LOOP, F.POND_KINDS) * (size + 6), "毒池的圖 %d: 大小和半徑一致, 格數對" % size)
	check(F.nearest(F.POOLS, 60.0) == 55 and F.nearest(F.POOLS, 80.0) == 84 and F.nearest(F.POOLS, 500.0) == 160, "毒池: 挑大小最接近的圖")
	# 毒池是一窪池塘: 站在裡面下半身沉下去, 岸邊淺、中間深, 出來或快乾了就浮上來
	var Wade := preload("res://view/wade.gd")
	Wade.ponds.clear()
	Wade.add_pond(Vector2(500, 500), 100.0, 3.0)
	check(Wade.pond(Vector2(500, 500)) == 1.0 and Wade.pond(Vector2(580, 500)) > 0.2 and Wade.pond(Vector2(580, 500)) < 0.7 and Wade.pond(Vector2(597, 500)) == 0.0, "毒池: 中間深、岸邊淺、外面乾")
	Wade.ponds.clear()
	Wade.add_pond(Vector2(500, 500), 100.0, 0.2)
	check(Wade.pond(Vector2(500, 500)) == 0.0, "毒池: 快乾的時候浮上來")
	# 砲塔: 炸彈落地前, 數字和死掉的怪先壓著; 扣血照舊當下算
	var lob: Object = preload("res://view/fx.gd").new()
	var gun := fresh()
	gun.enemies.clear()
	add(gun, "爬行者", gun.hero, 5.0)
	add(gun, "重甲", gun.hero + Vector2(20, 0), 500.0)
	gun.bursts = [[gun.hero, 60.0, Color.WHITE, 0.25, "砲塔"]]
	gun.shots = [[gun.beast, gun.hero, "砲塔"]]
	gun.hits = []
	gun.deaths = []
	for o: Sim.Enemy in gun.enemies.duplicate():
		Enemies.hurt(gun, o, 20.0)
	var booth := Game.new()
	booth.sim = gun
	lob.take(booth)
	check(gun.enemies.size() == 1 and gun.enemies[0].hp == 480.0 and lob.nums.is_empty() and lob.doomed.size() == 1 and lob.flash_of(gun.enemies[0]) == 0.0, "砲塔: 已經扣血, 但落地前不跳數字、不閃白、怪還站著")
	lob.settle(0.3)
	check(not lob.nums.is_empty() and lob.doomed.is_empty() and lob.late.is_empty(), "砲塔: 落地才跳數字, 怪才倒下")
	# 特效和戰車、巨獸的前後: 後面的被擋住, 前面的蓋上去, 打在車上的留在車上
	var Deep := preload("res://view/fx_depth.gd")
	var body: Rect2 = D.WAGON_BODY[3]
	Deep.beast = Vector2(1000, 1000)
	Deep.wagon = Rect2(body.position + Deep.beast, body.size)
	Deep.cart = Rect2(D.CART_BODY.position + Deep.beast, D.CART_BODY.size)
	var mid: float = Deep.wagon.get_center().x
	check(Deep.behind_wagon(Vector2(mid, Deep.wagon.position.y - 30.0), true), "前後: 戰車後面的特效被車擋住")
	check(not Deep.behind_wagon(Vector2(mid, Deep.wagon.end.y + 10.0), false), "前後: 戰車前面的特效蓋在車上")
	check(not Deep.behind_wagon(Deep.wagon.get_center(), true) and Deep.behind_wagon(Deep.wagon.get_center(), false), "前後: 打在甲板上的看得到, 從地上伸進車底的看不到")
	check(not Deep.behind_wagon(Vector2(Deep.wagon.position.x - 300.0, 900), false), "前後: 離車很遠的不受影響")
	check(Deep.behind_beast(Vector2(1430, 940), true) and not Deep.behind_beast(Vector2(1430, 1150), true), "前後: 巨獸後面的被擋住, 前面的蓋上去")
	check(not Deep.hidden(Vector2(1280, 1050), true) and not Deep.hidden(Vector2(1220, 1020), true), "前後: 巨獸背上和車頭的特效不會被誤判成在後面")
	var sky := preload("res://view/fx.gd").Art
	var bits: Array = sky.outside(Rect2(0, 0, 10, 10), Rect2(4, 4, 20, 20))
	var area := 0.0
	for r: Rect2 in bits:
		area += r.get_area()
	check(is_equal_approx(area, 64.0), "前後: 夜裡只裁掉被擋住的那一塊")
	booth.free()
	# 放招的動作: 冷卻重新開始算才有動作, 大動作不會被丟東西打斷, 不改冷卻; 每位英雄三種動作都有圖
	var Cast := preload("res://view/cast.gd")
	var Pics := preload("res://view/sprites.gd")
	for kind: String in Cast.BEATS:
		for who: String in D.HEROES:
			var pose: Dictionary = Pics.HERO_CAST[kind].get(who, {})
			check(not pose.is_empty() and load(Pics.SHEETS[pose.sheet]).get_size() == Vector2(pose.frame.x * 4 * Cast.LEGS, pose.frame.y), "放招: %s 的 %s 圖" % [who, kind])
	check(D.WEAPONS.keys().all(func(w: String) -> bool: return w == "旋斧" or Cast.KINDS.has(w)), "放招: 每一把武器都有動作 (旋斧自己會轉)")
	Cast.clear()
	cast.weapons = {"寒霜": 3, "飛刀": 1}
	cast.weapon_cd = {"寒霜": 0.1, "飛刀": 0.3}
	Cast.tick(cast, 0.016)
	check(Cast.now(0) == [Cast.SPELL, 0], "放招: 快放出來先蓄力 %s" % [Cast.now(0)])
	cast.weapon_cd["寒霜"] = 2.5
	Cast.tick(cast, 0.016)
	cast.weapon_cd["飛刀"] = 0.05
	Cast.tick(cast, 0.016)
	cast.weapon_cd["飛刀"] = 0.5
	Cast.tick(cast, 0.016)
	check(Cast.now(0)[0] == Cast.SPELL and cast.weapon_cd == {"寒霜": 2.5, "飛刀": 0.5}, "放招: 施法到一半, 丟飛刀不會打斷, 冷卻不變 %s" % [Cast.now(0)])
	for i in 40:
		Cast.tick(cast, 0.016)
	check(Cast.now(0).is_empty(), "放招: 做完就收")
	Cast.clear()


# 多人第二輪: 比較近但吸不到的人不擋住吸得到的人; 撿到、交付的事件記在實際那位玩家的位置
func party_pull_tests() -> void:
	var Gather = load("res://logic/gather.gd")
	var Hero = load("res://logic/hero.gd")
	# 竊食蟲偷養分的光: 只從還站著的玩家身上飛出 (倒下的隊友躺得比較近也不算)
	var FxView = load("res://view/fx.gd")
	var two := fresh()
	two.add_mates(1)
	two.mates[0].hero = two.hero + Vector2(50, 0)
	check(FxView.standing(two) == [two.hero, two.hero + Vector2(50, 0)], "兩個人都站著: 偷養分的光兩位都可以當起點")
	two.mates[0].down = 3.0
	check(FxView.standing(two) == [two.hero], "2P 倒下: 光只會從 1P 身上飛出")
	two.mates[0].down = 0.0
	two.down = 3.0
	check(FxView.standing(two) == [two.hero + Vector2(50, 0)], "1P 倒下: 光只會從 2P 身上飛出")
	# 1P 守在戰車旁 (車附近的經驗會飛過來), 2P 站得離那顆比較近、但沒近到撿得到 → 還是要飛向 1P
	var s := fresh()
	s.add_mates(1)
	var m: Dictionary = s.mates[0]
	s.hero = s.beast + Vector2(D.BEAST_REACH - 10.0, 0)
	var gem := s.beast + Vector2(0, -(D.BEAST_PULL - 20.0))
	m.hero = gem + Vector2(0, -(float(m.magnet) + 30.0))
	s.gems = [gem]
	s.orbs = []
	check(m.hero.distance_to(gem) < s.hero.distance_to(gem) and m.hero.distance_to(s.beast) > D.BEAST_REACH, "多人吸經驗: 測試擺位 (2P 比較近、不在車旁)")
	s.collect(0.1)
	check(s.gems.size() == 1 and s.gems[0].distance_to(s.hero) < gem.distance_to(s.hero) - 1.0, "多人: 2P 比較近但撿不到, 車旁的經驗還是飛向守車的 1P (原本卡在原地)")
	# 養分: 1P 比較近但範圍不夠, 2P 有磁力吸得到
	s = fresh()
	s.add_mates(1)
	m = s.mates[0]
	s.hero = s.beast + Vector2(900, 600)
	var orb := s.hero + Vector2(100, 0)
	m.hero = orb + Vector2(150, 0)
	m.magnet = 190.0
	s.magnet = 70.0
	s.gems = []
	s.orbs = [orb]
	s.swap(1)
	Gather.collect(s, 0.1)
	s.swap(1)
	check(s.orbs.size() == 1 and s.orbs[0].x > orb.x + 1.0, "多人: 1P 比較近但吸不到, 養分飛向吸得到的 2P (原本卡在原地)")
	s.orbs = [orb]
	s.gems = [orb]
	s.collect(0.1)
	check(s.orbs[0] == orb and s.gems[0] == orb, "多人: 吸不到的 1P 自己也不會去吸")
	# 兩人都吸得到: 還是只給比較近的那位 (不在兩人中間來回抖)
	s = fresh()
	s.add_mates(1)
	m = s.mates[0]
	s.hero = s.beast + Vector2(900, 600)
	gem = s.hero + Vector2(50, 0)
	m.hero = gem + Vector2(60, 0)
	s.gems = [gem]
	s.orbs = [gem]
	s.swap(1)
	Gather.collect(s, 0.1)
	s.swap(1)
	check(s.gems[0] == gem and s.orbs[0] == gem, "多人: 兩人都吸得到時, 比較遠的那位不吸")
	s.collect(0.05)
	check(s.gems[0].x < gem.x and s.orbs[0].x < gem.x, "多人: 兩人都吸得到時, 比較近的那位吸")
	# 磁石: 全隊都吸得到, 給比較近的
	s.gems = [gem]
	s.orbs = []
	s.vacuum = 1.0
	m.hero = gem + Vector2(600, 0)
	s.swap(1)
	Gather.collect(s, 0.1)
	s.swap(1)
	check(s.gems[0] == gem, "多人: 磁石生效時, 比較遠的那位不搶")
	# 撿到和交付記在那位玩家的位置 (特效才不會畫在 1P 身上)
	s = fresh()
	s.add_mates(1)
	m = s.mates[0]
	s.hero = s.beast + Vector2(900, 600)
	m.hero = s.beast + Vector2(-900, 500)
	var there: Vector2 = m.hero
	s.gems = [there + Vector2(5, 0)]
	s.orbs = [there + Vector2(-5, 0)]
	s.clear_events()
	s.swap(1)
	Gather.collect(s, 0.016)
	s.swap(1)
	check(s.got.size() == 2 and s.got.all(func(e: Array) -> bool: return e[1] == there) and s.got.any(func(e: Array) -> bool: return e[0] == "gem") and s.got.any(func(e: Array) -> bool: return e[0] == "orb"), "多人: 2P 撿到經驗和養分, 事件記在 2P 的位置 %s" % [s.got])
	m.hero = s.beast + Vector2(40, 0)
	there = m.hero
	s.clear_events()
	check(s.got.is_empty(), "每一步開頭把撿到的事件清掉")
	s.swap(1)
	Hero.move(s, 0.016, Vector2.ZERO)
	s.swap(1)
	check(s.got == [["store", there]] and int(s.mates[0].carried) == 0, "多人: 2P 把養分交給戰車, 事件記在 2P 的位置 %s" % [s.got])


# 攻城蟲從哪一側來都要丟得到石頭 (車身右緣離戰車中心比射程遠, 原本從車頭那一側來的永遠丟不到, 還白佔一個咬車的名額)
func siege_side_tests() -> void:
	var Enemies = load("res://logic/enemies.gd")
	var sides := {"左邊": Vector2(-700, 30), "上面": Vector2(100, -600), "下面": Vector2(100, 600), "右上": Vector2(700, -300), "右下": Vector2(700, 420), "正前方": Vector2(900, 65)}
	for side: String in sides:
		var s := fresh()
		s.crystals = []
		s.weapons = {}
		s.night = true
		s.day = 5
		s.hero = s.beast + Vector2(-3000, 0)  # 英雄走遠, 不干擾
		var e := add(s, "攻城蟲", s.beast + sides[side], 99999.0)
		var before := s.beast_hp
		for i in 60 * 30:
			Enemies.move(s, 1.0 / 30.0)
		check(s.beast_hp < before - D.SIEGE_DAMAGE, "攻城蟲從%s來: 60 秒內丟得到石頭 (戰車扣 %.1f, 牠離戰車中心 %.0f)" % [side, before - s.beast_hp, e.pos.distance_to(s.beast)])
	# 不咬人也不咬車的怪 (攻擊力 0) 貼在車邊不佔咬車的名額
	var s := fresh()
	s.crystals = []
	s.weapons = {}
	s.night = true
	s.day = 5
	s.hero = s.beast + Vector2(-3000, 0)
	for i in D.BEAST_BITERS:
		var worm := add(s, "攻城蟲", s.beast + Vector2(700, -300 + 20 * i), 99999.0)
		worm.cd = 9999.0  # 這幾隻先不丟, 只看牠們會不會擋住後面咬車的
	for i in 30 * 30:
		Enemies.move(s, 1.0 / 30.0)
	var hp := s.beast_hp
	add(s, "爬行者", s.beast + Vector2(-140, 30), 99999.0)
	for i in 10 * 30:
		Enemies.move(s, 1.0 / 30.0)
	check(s.beast_hp < hp - 1.0, "攻城蟲貼在車邊等著丟石頭時, 不佔咬車的名額 (爬行者 10 秒咬了 %.1f)" % (hp - s.beast_hp))
# 頭目加時一打倒就天亮; 破屋牢籠不蓋在水裡; 泥沼、火裂縫不在跑前面的英雄眼前冒出來
func night_and_terrain_tests() -> void:
	var Npc = load("res://logic/npc.gd")
	# 頭目局最後一晚: 時鐘走完頭目還活著 → 加時; 加時中打倒 → 下一步就過關
	var s := Sim.new()
	s.reset(77, {}, true)
	s.crystals = []
	s.weapons = {}
	s.day = D.NIGHTS_TO_WIN
	s.night = true
	s.clock = 0.2
	s.rest = 0.0
	var boss := add(s, s.boss_kind if s.boss_kind != "" else D.BOSS, s.beast + Vector2(900, 0), 99999.0)
	for i in 20:
		s.step(0.05, Vector2.ZERO)
	check(s.state == "play" and s.night and s.late and s.clock > 3.0, "頭目局: 時鐘走完頭目還活著, 天不亮 (加時) (%s 時鐘 %.1f)" % [s.state, s.clock])
	s.enemies.erase(boss)
	s.step(0.05, Vector2.ZERO)
	check(s.state == "won", "頭目局: 加時中打倒頭目, 馬上天亮過關 (原本最多再等 5 秒) (%s 時鐘 %.1f)" % [s.state, s.clock])
	s.reset(78)
	check(not s.late, "reset 把加時的記號清掉")
	# 時鐘還沒走完就打倒頭目: 照舊等時鐘走完
	s = Sim.new()
	s.reset(79, {}, true)
	s.crystals = []
	s.weapons = {}
	s.day = D.NIGHTS_TO_WIN
	s.night = true
	s.clock = 10.0
	s.step(0.05, Vector2.ZERO)
	check(s.state == "play" and not s.late, "頭目局: 時鐘還沒走完, 沒有頭目也不會提早天亮")
	# 破屋、牢籠不蓋在河裡湖裡
	var in_water := 0
	var placed := 0
	for seed_value in range(1, 13):
		s = Sim.new()
		s.reset(seed_value)
		s.npc_on = true
		s.crystals = []
		var seen := {}
		for i in 12:  # 戰車一路往前, 沿路把破屋牢籠生出來 (太後面的會被收掉, 所以每一段都看)
			s.beast.x += 1500.0
			Npc.sites(s, 0.0)
			for site in s.sites:
				if not seen.has(site.pos):
					seen[site.pos] = true
					placed += 1
					if Terrain.wet(s, site.pos, 40.0):
						in_water += 1
	check(placed > 60 and in_water == 0, "破屋和牢籠不蓋在水裡 (%d 處裡有 %d 處在水裡)" % [placed, in_water])
	# 英雄跑在戰車前面很遠: 新的泥沼、火裂縫長在他前方夠遠的地方
	for map_name: String in ["黑潮沼澤", "灰燼荒原"]:
		s = Sim.new()
		s.reset(5, {}, false, 0, [], "獵人", "普通", map_name)
		s.crystals = []
		s.hero = s.beast + Vector2(1200, 0)
		Terrain.grow(s)
		var far: float = s.mud_x if map_name == "黑潮沼澤" else s.vent_x
		check(far >= s.hero.x + Terrain.GROW_PAST, "%s: 英雄跑在前面 1200 時, 地形已經長到他前方 %d 以外 (長到 %.0f)" % [map_name, int(Terrain.GROW_PAST), far - s.hero.x])


# D-055 提議中: 戰車車身擋人, 從樓梯上下
func deck_tests() -> void:
	for lv in D.WAGON_BODY.size():
		var s := fresh()
		s.wagon_lv = lv
		s.slots = D.WAGON_SLOTS[lv].size()
		s.hero_speed = 420.0
		var lane: float = D.WAGON_STAIRS[lv]
		var side: float = lane + (60.0 if lane < 100.0 else -60.0)
		for from: Vector2 in [Vector2(side, 220), Vector2(side, -220), Vector2(-420, 40), Vector2(330, 40)]:  # 四邊直直走都進不去
			s.hero = s.beast + from
			var dir := Vector2(0, -signf(from.y)) if absf(from.x) < 300.0 else Vector2(-signf(from.x), 0)
			var in_body := false
			for i in 40:
				s.hero = Deck.walk(s, dir * s.hero_speed * 0.05)
				in_body = in_body or not Deck.can_stand(s, s.hero + Deck.FEET - s.beast) or Deck.deck(s).has_point(s.hero + Deck.FEET - s.beast)
			check(not in_body, "戰車 Lv%d: 從 %s 直走被車身擋住" % [lv + 1, from])
		for from: float in [220.0, -220.0]:
			s.hero = s.beast + Vector2(lane + 25.0, from)
			for i in 14:
				s.hero = Deck.walk(s, Vector2(0, -signf(from)) * 210.0 * 0.05)
			for i in 30:
				if Deck.deck(s).has_point(s.hero + Deck.FEET - s.beast):
					break
				s.hero = Deck.walk(s, Vector2(0, -signf(from)) * 210.0 * 0.05)
			check(Deck.deck(s).has_point(s.hero + Deck.FEET - s.beast) and Deck.rise(s, s.hero + Deck.FEET - s.beast) == 1.0, "戰車 Lv%d: 對著樓梯走 (偏一點也行) 就上車" % (lv + 1))
		for i in s.slots:  # 每一格塔位都走得到, 也下得來
			s.hero = s.beast + Vector2(-420 if i % 2 else 330, 200 if i % 3 else -200)
			for k in 200:
				if s.slot_near_hero() == i:
					break
				s.hero = Deck.walk(s, s.hero.direction_to(Deck.way(s, s.slot_pos(i))) * 210.0 * 0.05)
			check(s.slot_near_hero() == i, "戰車 Lv%d: 從地面走得到第 %d 格塔位" % [lv + 1, i])
			var out := s.beast + Vector2(-420, -200 if i % 2 else 200)
			for k in 200:
				s.hero = Deck.walk(s, s.hero.direction_to(Deck.way(s, out)) * 210.0 * 0.05)
			check(s.hero.distance_to(out) < 20.0, "戰車 Lv%d: 從第 %d 格塔位下得了車" % [lv + 1, i])
	var r := fresh()
	r.hero = r.slot_pos(1)
	var gap := r.hero - r.beast
	r.crystals.clear()
	for i in 20:
		r.step(0.05, Vector2.ZERO)
	check(r.beast.x > 10.0 and (r.hero - r.beast).distance_to(gap) < 0.01, "站在車上跟著戰車走")
	r.hero = r.beast + Vector2(D.WAGON_BODY[0].end.x + 8.0, 40.0)
	for i in 40:
		r.step(0.05, Vector2.ZERO)
	check(Deck.can_stand(r, r.hero + Deck.FEET - r.beast) and not Deck.aboard(r, r.hero + Deck.FEET - r.beast), "站在車頭前面會被車推著走, 不會卡進車裡")
	r.hero = r.beast + Vector2(60, 80)
	HeroRules.move(r, 0.01, Vector2.ZERO)
	check(Deck.can_stand(r, r.hero + Deck.FEET - r.beast), "出現在車身裡的人會移到旁邊")
	for kind: String in ["爬行者", "飛蝠", "吐酸者"]:  # 地面的怪搆不到車上的人, 改咬車; 會飛的、往上吐的打得到
		for party in [1, 2]:
			for up in [true, false]:
				var n := fresh()
				n.night = true
				n.add_mates(party - 1)
				var at: Vector2 = n.slot_pos(1) if up else n.beast + Vector2(-300, 150)
				n.hero = at
				for m in n.mates:
					m.hero = at
				for i in 5:
					add(n, kind, at + Vector2(-60 + i * 30, 120), 1e6)
				var hp := n.hero_hp
				var cart := n.beast_hp
				for i in 80:
					n.move_enemies(0.05)
					Enemies.move_bolts(n, 0.05)
				var who := "%s, %d 人, %s" % [kind, party, "人在車上" if up else "人在地上"]
				check((n.hero_hp < hp) == (not up or kind != "爬行者"), "%s: 打不打得到人 (%.0f -> %.0f)" % [who, hp, n.hero_hp])
				if up and kind == "爬行者":
					check(n.beast_hp < cart, "%s: 改咬戰車" % who)


# D-063 提議中: 夜裡爬行者從前面的樓梯爬上車。day 第幾晚, party 幾個人, foes 幾隻在樓梯口前面
func climb_night(day: int, party: int, foes: int, lv := 0) -> Sim:
	var s := fresh()
	s.wagon_lv = lv
	s.slots = D.WAGON_SLOTS[lv].size()
	s.night = true
	s.day = day
	s.add_mates(party - 1)
	s.hero = s.slot_pos(0)
	for m in s.mates:
		m.hero = s.slot_pos(0)
	for i in foes:
		add(s, "爬行者", s.beast + Vector2(D.WAGON_STAIRS[lv] - 40.0 + i * 16.0, 190.0), 1e6)
	return s


func climbers(s: Sim) -> int:
	return s.enemies.filter(func(e: Sim.Enemy) -> bool: return e.climb != Climb.NO).size()


func climb_tests() -> void:
	for lv in D.WAGON_BODY.size():
		for party in [1, 2, 4]:
			var s := climb_night(2, party, 6, lv)
			var most := 0
			var lost := false
			var hp := s.hero_hp
			var up_at := -1.0
			for i in 160:
				s.move_enemies(0.05)
				most = maxi(most, climbers(s))
				for e in s.enemies:
					var p := e.pos + Deck.FEET - s.beast
					lost = lost or e.climb >= Climb.STAIRS and not Deck.can_stand(s, p) or e.climb == Climb.NO and Deck.aboard(s, p) and D.WAGON_BODY[lv].has_point(e.pos - s.beast)
					if e.climb == Climb.ON_DECK and up_at < 0.0:
						up_at = i * 0.05
			var hurt: bool = s.hero_hp < hp or s.mates.any(func(m: Dictionary) -> bool: return m.hero_hp < m.hero_max)
			check(most == (3 if party == 4 else 2) and up_at > 2.0 and up_at < 5.0 and hurt and not lost, "爬樓梯: 戰車 Lv%d、%d 人, 最多 %d 隻在爬、%.1f 秒上車、咬得到人、沒有卡進車身" % [lv + 1, party, most, up_at])
	for day in [1, 2]:  # 第 1 晚不爬; 沒人在車上不爬
		for up in [true, false]:
			var s := climb_night(day, 1, 5)
			if not up:
				s.hero = s.beast + Vector2(-600, 0)
			var most := 0
			var cart := s.beast_hp
			for i in 80:
				s.move_enemies(0.05)
				most = maxi(most, climbers(s))
			check((most > 0) == (day == 2 and up) and s.beast_hp < cart, "爬樓梯: 第 %d 晚, %s: %d 隻去爬, 其他的照舊咬車" % [day, "有人在車上" if up else "沒人在車上", most])
	for party in [1, 2]:  # 站在樓梯頂: 一隻都上不來。多人時由 2P 守、1P 倒下
		var s := climb_night(3, party, 5)
		var top := s.beast + Vector2(D.WAGON_STAIRS[0], 30.0 - D.WAGON_TRIM[0]) - Deck.FEET
		if party == 1:
			s.hero = top
		else:
			s.mates[0].hero = top
			s.down = 1e6
		var kicks := 0
		var dizzy := 0
		var aboard := false
		for i in 400:
			s.move_enemies(0.05)
			kicks += int(s.sounds.has("clank"))
			s.sounds.clear()
			for e in s.enemies:
				aboard = aboard or e.climb == Climb.ON_DECK
				if e.dizzy > 0.0:
					dizzy += 1
					aboard = aboard or Deck.block(s).has_point(e.pos + Deck.FEET - s.beast)
		check(kicks >= 3 and dizzy > 20 and not aboard, "爬樓梯: %s站在樓梯頂, 20 秒踢下去 %d 次, 沒有一隻上得來, 都落在車外" % ["" if party == 1 else "2P ", kicks])
	var two := climb_night(2, 2, 4)  # 只有 2P 在車上, 1P 在遠處: 咬的是 2P
	two.hero = two.beast + Vector2(-700, 0)
	var first := two.hero_hp
	var second: float = two.mates[0].hero_hp
	for i in 160:
		two.move_enemies(0.05)
	check(two.hero_hp == first and two.mates[0].hero_hp < second, "爬樓梯: 只有 2P 在車上就爬上去咬 2P")
	var gone := climb_night(2, 1, 2)  # 爬上去以後人走了: 在車上咬車, 不會掉進車身
	for i in 100:
		gone.move_enemies(0.05)
	gone.hero = gone.beast + Vector2(-700, 0)
	var left := gone.beast_hp
	gone.move_enemies(0.05)
	check(climbers(gone) == 2 and gone.beast_hp < left, "爬樓梯: 車上沒人了, 已經上車的就地咬車")
	var moving := climb_night(2, 1, 1)  # 天亮車開了: 爬到一半的跟著車走
	while moving.enemies[0].climb != Climb.STAIRS:
		moving.move_enemies(0.05)
	moving.night = false
	for i in 20:
		moving.beast.x += 5.0
		moving.hero.x += 5.0
		moving.ride = 5.0
		moving.move_enemies(0.05)
	check(moving.enemies[0].climb == Climb.STAIRS and is_equal_approx(moving.enemies[0].pos.x - moving.beast.x, D.WAGON_STAIRS[0]), "爬樓梯: 車開動時爬到一半的跟著車走")
	var shot := climb_night(2, 1, 2)  # 邊爬邊被打: 不會被推進車身
	var inside := false
	for i in 200:
		for e in shot.enemies:
			shot.hurt(e, 20.0, e.pos + Vector2(30 if i % 2 else -30, 25 if i % 3 else -25))
		shot.move_enemies(0.05)
		for e in shot.enemies:
			inside = inside or e.climb >= Climb.STAIRS and not Deck.can_stand(shot, e.pos + Deck.FEET - shot.beast)
	check(not inside, "爬樓梯: 被打退時留在樓梯或甲板上, 不會掉進車身")


# D-063 提議中: 在甲板邊往外推一會兒就跳下車
func jump_tests() -> void:
	const DT := 1.0 / 60.0
	for lv in D.WAGON_BODY.size():
		for out: Vector2 in [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]:
			for party in [1, 2]:  # 2 人時跳的是 2P
				var s := fresh()
				s.wagon_lv = lv
				s.crystals.clear()
				s.add_mates(party - 1)
				s.crystals.clear()
				s.hero = s.beast + Vector2(-700, 0)
				s.swap(party - 1)
				var on := Deck.deck(s)
				var lane: float = D.WAGON_STAIRS[lv]
				var at := on.get_center() if out.x != 0.0 else Vector2(on.position.x + 4.0 if lane > on.get_center().x else on.end.x - 4.0, on.get_center().y)
				s.hero = s.beast + at - Deck.FEET
				var who := "跳下車: 戰車 Lv%d 往 %s, %d 人" % [lv + 1, out, party]
				var pushed := 0
				for i in 200:
					HeroRules.move(s, DT, out)
					if s.air > 0.0:
						break
					pushed += int(s.rail > 0.0)
				check(s.air > 0.0 and absf(pushed * DT - D.JUMP_PUSH) < 0.05, "%s: 推 %.2f 秒跳下去" % [who, pushed * DT])
				check(s.slot_near_hero() == -1, "%s: 空中不能蓋塔" % who)
				var secs := 0.0
				while s.air > 0.0 and secs < 2.0:
					s.beast.x += 0.6  # 車在開也一樣
					s.ride = 0.6
					HeroRules.move(s, DT, -out)
					secs += DT
				var p := s.hero + Deck.FEET - s.beast
				check(secs < D.JUMP_TIME + 0.05 and Deck.can_stand(s, p) and not Deck.aboard(s, p) and not D.CART_BODY.has_point(p), "%s: 落在車外的地上 %s" % [who, p])
				for i in 120:  # 從落地的地方往車子推, 上不去 (樓梯口除外)
					HeroRules.move(s, DT, -out)
				check(not Deck.deck(s).has_point(s.hero + Deck.FEET - s.beast) or absf(p.x - lane) < Deck.CATCH, "%s: 不能從外面跳上來" % who)
				s.swap(party - 1)
	var push := func(s: Sim, dir: Vector2, secs: float) -> void:
		for i in roundi(secs / DT):
			HeroRules.move(s, DT, dir)
	var rail := func() -> Sim:  # 已經貼在前面的欄杆上
		var s := fresh()
		s.crystals.clear()
		s.hero = s.beast + Vector2(180, Deck.DECK_Y.y - D.WAGON_TRIM[0] - 0.5) - Deck.FEET
		return s
	var a: Sim = rail.call()
	for i in 10:  # 碰一下就放開, 碰很多次也不會掉
		push.call(a, Vector2.DOWN, 0.25)
		push.call(a, Vector2.ZERO, 0.05)
	check(a.air <= 0.0 and Deck.aboard(a, a.hero + Deck.FEET - a.beast), "跳下車: 不小心碰到欄杆不會掉下去")
	push.call(a, Vector2(-1, 1).normalized(), 1.0)
	check(a.air <= 0.0 and Deck.aboard(a, a.hero + Deck.FEET - a.beast), "跳下車: 斜著沿欄杆走不會掉下去")
	a = rail.call()
	a.hero.x = a.beast.x + D.WAGON_STAIRS[0] - 30.0
	push.call(a, Vector2.DOWN, 0.5)
	check(a.air <= 0.0 and a.rail == 0.0, "跳下車: 樓梯旁邊往前走是下樓梯, 不是跳")
	for what in ["樹", "晶簇", "河"]:
		var b: Sim = rail.call()
		var straight := Deck.landing(b, b.hero + Deck.FEET - b.beast, Vector2.DOWN)
		if what == "河":
			b.map = D.WATER_MAP
			b.beast.x = D.RIVER_AT + D.RIVER_EVERY - 40.0
			b.hero = b.beast + Vector2(180, Deck.DECK_Y.y - D.WAGON_TRIM[0] - 0.5) - Deck.FEET
		elif what == "樹":
			b.woods[Vector2i(1, 1)] = b.beast + straight - Deck.FEET
		else:
			b.crystals.append({"pos": b.beast + straight - Deck.FEET, "hp": 30.0})
		push.call(b, Vector2.DOWN, 0.4)
		if what == "河":
			check(b.air <= 0.0, "跳下車: 車在河上時不跳")
		else:
			check(b.air > 0.0 and b.air_to.distance_to(straight) >= 20.0 and Deck.clear(b, b.air_to), "跳下車: 正下方有%s就落在旁邊" % what)
	var go: Sim = rail.call()  # 車在開: 量的是真的落地的地方離樹多遠
	var tree := go.hero + Vector2(0, Deck.FRONT + 8.0 - Deck.DECK_Y.y)
	go.woods[Vector2i(1, 1)] = tree
	while go.air <= 0.0:
		go.beast.x += D.BEAST_PACE * DT
		go.ride = D.BEAST_PACE * DT
		tree.x += D.BEAST_PACE * DT  # 起跳前樹一直在前面 40 的地方
		go.woods[Vector2i(1, 1)] = tree
		HeroRules.move(go, DT, Vector2.DOWN)
	while go.air > 0.0:
		go.beast.x += D.BEAST_PACE * DT
		HeroRules.move(go, DT, Vector2.DOWN)
	check(go.hero.distance_to(tree) >= Deck.CLEAR - 1.0, "跳下車: 車在開, 落地的地方離樹 %.0f" % go.hero.distance_to(tree))
	for party in [1, 2]:  # 空中不能攻擊, 落地就能
		var c: Sim = rail.call()
		c.add_mates(party - 1)
		c.crystals.clear()
		c.hero = c.beast + Vector2(-900, 0)
		c.swap(party - 1)
		c.hero = c.beast + Vector2(180, Deck.DECK_Y.y - D.WAGON_TRIM[0] - 0.5) - Deck.FEET
		c.swap(party - 1)
		var foe := add(c, "重甲", c.beast + Vector2(40, 260), 1e6)
		c.night = true
		c.wave_cd = 99.0
		c.fill_cd = 99.0
		for m in c.mates:
			m.weapons = {"飛刀": 1}
		c.weapons = {"飛刀": 1}
		c.mate_moves[0] = Vector2.DOWN
		var air_hit := 0.0
		var flew := 0
		for i in 90:
			var was := foe.hp
			c.step(DT, Vector2.DOWN)
			if (c.air if party == 1 else c.mates[0].air) > 0.0:
				flew += 1
				air_hit += was - foe.hp
		check(flew > 20 and air_hit == 0.0 and foe.hp < 1e6, "跳下車: %d 人, 空中不能攻擊, 落地後可以" % party)


# 救出來跟著走的人: 不管從哪一邊來、帶路的人在哪 (2 人時是 2P 帶)、車有沒有在開, 都在碰到戰車和猛獁之前就坐上馬車
func follow_tests() -> void:
	var inside := 0
	var stuck := 0
	var runs := 0
	for lv in D.WAGON_BODY.size():
		for from in 12:
			for to in 13:  # 最後一個: 帶路的人站在車上
				var s := fresh()
				s.wagon_lv = lv
				s.npc_on = true
				s.site_next = 1e9
				var party := 1 + (from + to) % 2
				s.add_mates(party - 1)
				var mid := Vector2(D.WAGON_BODY[lv].get_center().x, 30)
				var lead := s.beast + (mid if to == 12 else Vector2(120, 30) + Vector2(560, 0).rotated(TAU * to / 12))
				s.hero = lead
				if party == 2:
					s.down = 99.0
					s.mates[0].hero = lead
				s.sites.append({"pos": s.beast + Vector2(120, 30) + Vector2(620, 0).rotated(TAU * from / 12), "kind": "破屋", "who": "遊民", "t": 3.0, "state": "follow", "guarded": false})
				var site: Dictionary = s.sites[0]
				runs += 1
				for i in 120:
					if i % 2:
						s.beast.x += 1.8
					load("res://logic/npc.gd").sites(s, 0.05)
					if s.sites.is_empty():
						break
					var p: Vector2 = site.pos + Deck.FEET - s.beast
					inside += int(Deck.block(s).has_point(p) or D.CART_BODY.has_point(p))
				if not s.sites.is_empty() and site.pos.distance_to(lead) > 60.0:
					stuck += 1
	check(inside == 0 and stuck == 0, "跟著走的人不會穿過戰車和猛獁, 也不會卡住 (%d 趟, 穿過 %d, 卡住 %d)" % [runs, inside, stuck])


# 突變測試 (r5) 補的檢查: 每一條都對應一個「把規則改壞了, 原本的測試卻照樣通過」的改法
# (括號裡是那個改法改的地方。這裡紅燈 = 那條規則被改到了)
func crew_ice_tests() -> void:
	var Enemies = load("res://logic/enemies.gd")
	# D-053 提議中: 親自操塔。箭塔打一隻打不死的怪 10 秒, 數射了幾發。where: 每位玩家站在塔旁邊嗎; down: 第幾位倒下
	var shots := func(where: Array, down: int) -> int:
		var s := fresh()
		s.hero = s.slot_pos(0)
		s.stored = 999
		s.build("箭塔")
		s.weapons = {}
		s.add_mates(where.size() - 1)
		for p in where.size():
			var at: Vector2 = s.slot_pos(0) if where[p] else s.beast + Vector2(0, 400)
			if p == 0:
				s.hero = at
				s.down = 3.0 if down == 0 else 0.0
			else:
				s.mates[p - 1].hero = at
				s.mates[p - 1].down = 3.0 if down == p else 0.0
		add(s, "重甲", s.slot_pos(0) + Vector2(80, 0), 1.0e9)
		for i in 600:
			s.run_towers(1.0 / 60.0)
		return s.shots.size()
	var alone: int = shots.call([false], -1)
	var crewed: int = shots.call([true], -1)
	check(absf(float(crewed) / alone - D.MANNED_TOWER) < 0.1, "親自操塔: 站在塔旁邊 10 秒射 %d 發, 沒人站 %d 發, 約 %.1f 倍" % [crewed, alone, D.MANNED_TOWER])
	check(shots.call([true, true], -1) == crewed, "親自操塔: 兩個人站同一座不疊加")
	check(shots.call([false, true], -1) == crewed and shots.call([false, false], -1) == alone, "親自操塔: 只有隊友站也算, 都沒站就照常")
	check(shots.call([true], 0) == alone and shots.call([false, true], 1) == alone, "親自操塔: 倒下的人站著沒有加成")

	# D-053 提議中: 冰碎。砲塔旁邊兩隻一樣的怪, 只有一隻被冰霜塔凍慢
	var cannon := func(lv: int) -> Sim:
		var s := fresh()
		s.hero = s.slot_pos(1)
		s.stored = 999
		for i in lv:
			s.build("砲塔")
		s.weapons = {}
		s.hero = s.beast + Vector2(0, 400)
		return s
	var breaks := func(s: Sim) -> int:
		return s.bursts.filter(func(b: Array) -> bool: return b.size() > 4 and b[4] == "冰碎").size()
	var s: Sim = cannon.call(1)
	var cold := add(s, "重甲", s.slot_pos(1) + Vector2(100, 0), 999.0)
	var warm := add(s, "重甲", s.slot_pos(1) + Vector2(120, 0), 999.0)
	var frost := Sim.Tower.new()  # 真的用冰霜塔凍, 不是直接改數字
	frost.kind = "冰霜塔"
	frost.slot = 1
	var guns := s.towers.duplicate()
	s.towers.assign([frost])
	s.run_towers(0.1)
	check(cold.slow > 0.0 and warm.slow == 0.0, "冰碎: 冰霜塔只凍到近的那隻")
	s.towers.assign(guns)
	cold.hp = 999.0
	s.run_towers(0.1)
	var plain := 999.0 - warm.hp
	check(plain > 0.0 and is_equal_approx(999.0 - cold.hp, plain * D.ICE_BREAK) and cold.slow == 0.0, "冰碎: 凍慢的那隻掉 %.1f 倍血、減速用掉 (掉 %.1f, 另一隻 %.1f)" % [D.ICE_BREAK, 999.0 - cold.hp, plain])
	check(breaks.call(s) == 1 and s.sounds.has("crack"), "冰碎: 只碎一隻, 有特效和聲音")
	Enemies.apply_slow(cold, 2.4, 0.5)  # 寒霜武器那種減速
	s.towers[0].cd = 0.0
	s.run_towers(0.1)
	check(breaks.call(s) == 1 and cold.slow > 0.0, "冰碎: 不是冰霜塔凍的不會碎, 減速也留著")
	# 滿級的震地砲自己會讓怪變慢: 連打同一隻不能自己連招自己; 被冰霜塔凍過一次就只碎一次
	for iced in [false, true]:
		s = cannon.call(D.TOWER_MAX_LV)
		s.hero = s.slot_pos(1)  # 有人操塔: 射得比減速消失還快
		var wall := add(s, "重甲", s.slot_pos(1) + Vector2(100, 0), 1.0e9)
		if iced:
			Enemies.apply_slow(wall, 1.5, 0.5)
			wall.iced = true
		s.run_towers(0.1)
		check(wall.slow == (0.0 if iced else 1.5), "冰碎: 碎掉的那一發震地砲不再套減速")
		for i in 600:
			s.run_towers(1.0 / 60.0)
		check(s.shots.size() > 5 and breaks.call(s) == int(iced), "冰碎: 震地砲連打 %d 發, 碎 %d 次" % [s.shots.size(), breaks.call(s)])


func tower_fire_tests() -> void:
	var Enemies = load("res://logic/enemies.gd")
	var Towers = load("res://logic/towers.gd")
	const STEP := 1.0 / 60.0
	# D-057 提議中: 塔著火。第 day 晚, 0～n-1 號塔位各一座箭塔, 英雄離得遠遠的, 沒有武器
	var burn_day := func(n: int, day: int) -> Sim:
		var s := fresh()
		s.stored = 999
		for i in n:
			s.hero = s.slot_pos(i)
			s.build("箭塔")
		s.weapons = {}
		s.hero = s.beast + Vector2(0, 400)
		s.night = true
		s.day = day
		s.clear_events()
		return s
	var run := func(s: Sim, secs: float) -> void:
		for i in roundi(secs / STEP):
			s.run_towers(STEP)
	var lit := func(s: Sim) -> int:
		return Towers.burning(s).size()

	var s: Sim = burn_day.call(1, 3)
	add(s, "重甲", s.slot_pos(0) + Vector2(80, 0), 1.0e9)
	Towers.kindle(s, s.towers[0], false)
	run.call(s, 5.0)
	check(s.shots.is_empty() and lit.call(s) == 1, "塔著火: 著火的塔 5 秒都沒有射")
	s.hero = s.slot_pos(0)
	run.call(s, D.FIRE_OUT - 0.1)
	check(lit.call(s) == 1 and s.towers[0].douse > 1.0, "塔著火: 站在旁邊不到 %.0f 秒還沒熄" % D.FIRE_OUT)
	s.hero = s.beast + Vector2(0, 400)
	run.call(s, STEP)
	check(s.towers[0].douse == 0.0, "塔著火: 走開進度歸零")
	s.hero = s.slot_pos(0)
	run.call(s, D.FIRE_OUT - 0.1)
	check(lit.call(s) == 1, "塔著火: 走開再回來要重新站滿")
	s.shots = []
	run.call(s, 0.2)
	check(lit.call(s) == 0 and s.bursts.any(func(b: Array) -> bool: return b.size() > 4 and b[4] == "熄火"), "塔著火: 站滿 %.0f 秒就熄, 冒一股煙" % D.FIRE_OUT)
	run.call(s, 1.0)
	check(not s.shots.is_empty(), "塔著火: 熄了馬上繼續打")

	s = burn_day.call(1, 3)
	s.hero = s.slot_pos(0)
	s.down = 9.0
	Towers.kindle(s, s.towers[0], false)
	run.call(s, 4.0)
	check(lit.call(s) == 1 and s.towers[0].douse == 0.0, "塔著火: 倒下的人躺在旁邊不算")
	s.add_mates(1)
	s.mates[0].hero = s.slot_pos(0)
	s.mates[0].down = 0.0
	run.call(s, D.FIRE_OUT + 0.1)
	check(lit.call(s) == 0, "塔著火: 隊友也能撲滅")

	s = burn_day.call(4, 3)
	Towers.kindle(s, s.towers[0], false)
	run.call(s, D.FIRE_SPREAD - 0.1)
	check(lit.call(s) == 1, "塔著火: 不到 %.0f 秒不會燒到隔壁" % D.FIRE_SPREAD)
	run.call(s, 0.2)
	var near := s.towers.slice(1)
	near.sort_custom(func(a: Sim.Tower, b: Sim.Tower) -> bool: return s.slot_pos(a.slot).distance_to(s.slot_pos(0)) < s.slot_pos(b.slot).distance_to(s.slot_pos(0)))
	check(lit.call(s) == 2 and near[0].fire > 0.0 and near[0].caught, "塔著火: 放著 %.0f 秒燒到最近的另一座" % D.FIRE_SPREAD)
	run.call(s, D.FIRE_SPREAD * 3.0)
	check(lit.call(s) == D.FIRE_MAX, "塔著火: 放再久最多 %d 座" % D.FIRE_MAX)
	s.hero = s.slot_pos(near[0].slot)
	run.call(s, D.FIRE_OUT + 0.1)
	s.hero = s.beast + Vector2(0, 400)
	run.call(s, D.FIRE_SPREAD - 1.0)
	check(lit.call(s) == 1, "塔著火: 兩座熄掉一座, 要再過 %.0f 秒才會燒回來" % D.FIRE_SPREAD)
	Towers.spark(s, s.beast, 1.0)
	check(lit.call(s) == 1, "塔著火: 已經有一座新著火的, 不會再點一座")
	s.towers[0].caught = true
	Towers.spark(s, s.beast, 1.0)
	check(lit.call(s) == 2, "塔著火: 剩下的是蔓延來的, 可以再點一座")

	# 天亮熄滅; 重開一局清掉。血量不受影響
	check(s.beast_hp == s.beast_max, "塔著火: 不另外扣戰車血")
	var hero_boss := add(s, D.BOSS, s.beast + Vector2(900, 0))
	s.day = D.NIGHTS_TO_WIN
	s.dawn()
	check(s.night and lit.call(s) == 2, "塔著火: 頭目還在、天沒亮就不會熄")
	s.enemies.erase(hero_boss)
	s.day = 3
	s.dawn()
	check(not s.night and s.towers.size() == 4 and lit.call(s) == 0, "塔著火: 天亮全部熄滅, 塔都還在")
	Towers.kindle(s, s.towers[0], false)
	s.reset(1234)
	check(lit.call(s) == 0, "塔著火: 重開一局清掉")

	# 真的用自爆蟲、攻城蟲: 第 1、2 晚和白天不會著火, 也不多抽亂數; 第 3 晚起會
	for when in [[1, true], [2, true], [3, false], [3, true]]:
		var may: bool = when[0] >= D.FIRE_FROM_DAY and when[1]
		var fires := {"自爆蟲": 0, "攻城蟲": 0}
		var drew := false
		for kind in fires:
			s = burn_day.call(3, when[0])
			s.night = when[1]
			for i in 150:
				for t in s.towers:
					t.fire = 0.0
				s.enemies = []
				var e := add(s, kind, s.beast + Vector2(100, 150 - D.WAGON_TRIM[0]))
				e.awake = true
				e.cd = 0.0
				var was := s.rng.state
				Enemies.move(s, 0.01)
				drew = drew or s.rng.state != was
				fires[kind] += lit.call(s)
		if may:
			check(fires["自爆蟲"] > 15 and fires["自爆蟲"] < 65 and fires["攻城蟲"] > 0 and fires["攻城蟲"] < 30, "塔著火: 第 3 晚炸 150 次、砸 150 次, 著火 %s" % fires)
		else:
			check(fires.values() == [0, 0] and not drew, "塔著火: 第 %d %s不會著火, 也不多抽亂數" % [when[0], "晚" if when[1] else "天白天"])
	# 炸到馬車、沒炸到戰車的不算; 沒有塔也不抽
	s = burn_day.call(0, 3)
	var bug := add(s, "自爆蟲", s.beast + Vector2(100, 150 - D.WAGON_TRIM[0]))
	var before := s.rng.state
	Enemies.blast(s, bug)
	s.hero = s.beast + Vector2(0, 400)
	check(s.rng.state == before, "塔著火: 沒有塔時不抽亂數")


func mutation_guard_tests() -> void:
	var Npc = load("res://logic/npc.gd")

	# ---- 塔 (logic/towers.gd) ----
	var s := fresh()
	var arrow: int = D.TOWERS["箭塔"].cost
	s.hero = s.slot_pos(0)
	s.stored = arrow
	s.down = 3.0
	check(s.slot_near_hero() == -1 and not s.build("箭塔") and s.towers.is_empty() and s.stored == arrow, "倒下時站在塔位上也不能蓋塔")
	s.down = 0.0
	check(s.build("箭塔") and s.towers.size() == 1 and s.stored == 0, "養分剛好等於價格就蓋得起來, 扣到 0")
	s.stored = 100
	s.build("箭塔")
	check(s.towers[0].lv == 2 and s.stored == 100 - int(arrow * 1.4), "塔 1 升 2 級花價格的 1.4 倍 (箭塔 14), 現在扣了 %d" % (100 - s.stored))
	s.stored = 100
	s.build("箭塔")
	check(s.towers[0].lv == 3 and s.stored == 100 - int(arrow * 2.0), "塔 2 升 3 級花價格的 2 倍 (箭塔 20), 現在扣了 %d" % (100 - s.stored))
	s.stored = 999
	check(not s.build("箭塔") and s.towers[0].lv == D.TOWER_MAX_LV and s.stored == 999, "滿級的塔養分再多也不能再升, 也不扣養分")
	var near := fresh()
	near.hero = near.slot_pos(1).lerp(near.slot_pos(3), 0.4)  # 兩格中間偏 1 (排在前面的那格)
	check(near.hero.distance_to(near.slot_pos(3)) < D.SLOT_REACH and near.slot_near_hero() == 1, "兩格都夠近時選最近的那格 (最近的是排前面的那格也一樣)")
	s = fresh()
	s.hero = s.slot_pos(0)
	s.stored = 999
	for i in 3:
		s.build("修補塔")
	s.hero = s.beast + Vector2(0, 400)
	s.hero_hp = 10.0
	s.run_towers(5.0)
	check(s.towers[0].lv == D.TOWER_MAX_LV and s.hero_hp == 10.0, "聖泉塔: 英雄離戰車 200 以外不回血 (現在 %.1f)" % s.hero_hp)

	# ---- 局內工事 (logic/works.gd) ----
	var job := fresh()
	job.hero = job.beast + D.WORKBENCH
	job.wood = 60
	job.stone = 60
	job.beast_hp = 100.0
	job.down = 3.0
	check(not job.build("箭塔") and job.beast_hp == 100.0 and job.wood == 60, "倒下時不能做工事")
	job.down = 0.0
	job.beast_hp = job.beast_max - 10.0
	check(job.build("箭塔") and job.beast_hp == job.beast_max, "修車不會修超過血量上限")
	job.beast_hp = 300.0
	check(job.build("砲塔") and is_equal_approx(job.beast_hp, 300.0 + D.BEAST_HP * D.RAIL_HP), "加護欄: 現在的血量跟著上限一起加 (現在 %.0f)" % job.beast_hp)
	var thick := Sim.new()
	thick.reset(1234, {"厚甲": 5})
	thick.hero = thick.beast + D.WORKBENCH
	thick.wood = 60
	thick.beast_hp = 100.0
	check(thick.beast_max > D.BEAST_HP and thick.build("箭塔") and is_equal_approx(thick.beast_hp, 100.0 + thick.beast_max * D.REPAIR), "修車修回的是現在血量上限的 20%% (厚甲加的也算; 現在 %.0f)" % thick.beast_hp)

	# ---- 升級 (logic/levelup.gd) ----
	s = fresh()
	s.xp = 1000
	Levelup.gain(s, 0)
	check(s.level == 2 and s.picks.size() == 3 and s.xp == 1000 - 9, "經驗夠就升一級、出三選一, 多的經驗留著")
	Levelup.gain(s, 5)
	check(s.level == 2 and s.xp == 1000 - 9 + 5, "單人: 選項還沒選, 再拿到經驗也先不升 (不然選項被蓋掉, 少選一次)")
	s.pick(0)
	check(s.level == 3 and s.picks.size() == 3, "選完經驗還夠就接著升下一級, 再出一組選項")
	s = fresh()
	for i in 6:
		Levelup.add_passive(s, "護甲")
	check(s.armor < 0.6 + 0.0001, "護甲最多 -60%% (現在 %.2f)" % s.armor)

	# ---- 救 NPC (logic/npc.gd) ----
	s = fresh()
	s.npc_on = true
	s.step(0.1, Vector2.ZERO)
	s.beast.x = 1000.0  # 前方再長出牢籠
	s.step(0.1, Vector2.ZERO)
	s.site_count = 4  # 跳過神龕和破石像, 下一處又是破屋 (第一間還沒被甩掉)
	s.beast.x = 2450.0
	s.step(0.1, Vector2.ZERO)
	check(s.sites.map(func(x: Dictionary) -> String: return x.who) == ["獵戶", "老兵", "遊民"], "獵戶還在第一間破屋等人救時, 後面的破屋住的是遊民 (不會同時有兩位獵戶): %s" % [s.sites.map(func(x: Dictionary) -> String: return x.who)])
	s = fresh()
	s.npc_on = true
	s.step(0.1, Vector2.ZERO)
	var hut: Dictionary = s.sites[0]
	s.down = 100.0
	s.hero = hut.pos
	for i in 10:
		s.enemies.clear()
		s.step(0.1, Vector2.ZERO)
	check(hut.t == 0.0 and hut.state == "closed", "倒下的人站在破屋前也救不了人")
	s.down = 0.0
	for i in 20:
		s.enemies.clear()
		s.hero = hut.pos
		s.step(0.1, Vector2.ZERO)
	check(hut.state == "closed" and absf(hut.t - 2.0) < 0.01, "在破屋前待 2 秒還救不出來 (要 %.0f 秒)" % D.FREE_TIME)
	for i in 10:
		s.enemies.clear()
		s.hero = hut.pos + Vector2(500, 0)
		s.step(0.1, Vector2.ZERO)
	check(absf(hut.t - 1.5) < 0.01, "離開破屋時救人進度慢慢退回 (1 秒退 0.5 秒), 不是直接歸零 (現在 %.2f)" % hut.t)
	s = fresh()
	s.npc_on = true
	s.day = 2
	s.step(0.1, Vector2.ZERO)
	s.enemies.erase(s.captor)  # 沒打倒就不見了 (天亮被黑潮帶走)
	s.step(0.1, Vector2.ZERO)
	check(s.captor == null and not s.rescued.has("藥師") and not s.riders.has("藥師"), "擄人怪沒打倒就不見 (天亮被黑潮帶走) 不算救到藥師")
	s = fresh()
	Npc.apply_perks(s, ["藥草"])
	check(is_equal_approx(s.regen, D.PERK_REGEN), "藥草：英雄每秒回 %.1f 點血" % D.PERK_REGEN)
	s = fresh()
	s.npc_on = true
	s.sites = [{"pos": s.beast + Vector2(300, 700), "kind": "牢籠", "who": "士兵", "t": 0.0, "state": "closed", "guarded": false}]
	s.site_next = s.beast.x + 99999.0
	s.hero = s.sites[0].pos + Vector2(D.GUARD_WAKE - 20.0, 0)
	for i in 3:
		s.step(0.01, Vector2.ZERO)
	check(s.sites[0].guarded and s.enemies.size() == D.GUARD_BASE + s.day, "牢籠看守的怪只出現一批, 之後每一步不會再生 (現在 %d 隻)" % s.enemies.size())

	# ---- 武器 (logic/weapons.gd) ----
	s = fresh()
	s.weapons = {"血鐮": 1}
	s.evolved["血鐮"] = true
	s.hero_hp = 50.0
	add(s, "重甲", s.hero + Vector2(60, 0), 999.0)
	add(s, "重甲", s.hero + Vector2(-60, 0), 999.0)
	s.attack(0.01)
	check(s.hero_hp == 58.0, "血月鐮一整圈都砍到, 每隻回 4 點血 (現在 %.0f)" % s.hero_hp)
	s = fresh()
	s.weapons = {"血鐮": 1}
	s.hero_hp = 0.0
	var reaped := add(s, "重甲", s.hero + Vector2(60, 0), 999.0)
	s.attack(0.01)
	check(reaped.hp < 999.0 and s.hero_hp == 0.0, "血量已經歸零時, 血鐮砍到怪也不會把自己補回來")
	s = fresh()
	s.weapons = {"聖光": 1}
	s.attack(0.01)
	check(s.beast_hp == s.beast_max, "聖光不會把戰車補超過血量上限")
	s = fresh()
	s.weapons = {"十字弩": 1}
	s.evolved["十字弩"] = true
	var ring: Array = []
	for i in 8:
		ring.append(add(s, "重甲", s.hero + Vector2.from_angle(TAU * i / 8.0) * 150.0, 999.0))
	s.attack(0.01)
	check(ring.all(func(e) -> bool: return e.hp < 999.0), "八方弩八個方向都射得到 (沒中的有 %d 個方向)" % ring.filter(func(e) -> bool: return e.hp == 999.0).size())
	s = fresh()
	s.weapons = {"震地錘": 1}
	var king := add(s, D.BOSS, s.hero + Vector2(60, 0), 999.0)
	var pawn := add(s, "重甲", s.hero + Vector2(-60, 0), 999.0)
	s.attack(0.01)
	check(king.hp < 999.0 and king.freeze == 0.0 and pawn.freeze > 0.0, "震地錘打得到頭目, 但頭目不會被定住")
	check(is_equal_approx(s.weapon_cd["震地錘"], 2.6) and is_equal_approx(pawn.freeze, 0.45), "震地錘 1 級: 2.6 秒敲一次, 怪停 0.45 秒")
	s.evolved["震地錘"] = true
	s.weapon_cd["震地錘"] = 0.0
	pawn.freeze = 0.0
	s.attack(0.01)
	check(is_equal_approx(s.weapon_cd["震地錘"], 3.8), "地裂 3.8 秒敲一次 (現在 %.1f)" % s.weapon_cd["震地錘"])
	check(is_equal_approx(pawn.freeze, 1.35), "地裂讓怪停三倍久 (1.35 秒, 現在 %.2f)" % pawn.freeze)
	s = fresh()
	s.weapons = {"旋風": 1}
	var gale_a := add(s, "重甲", s.hero + Vector2(200, 0), 999.0)
	gale_a.elite = true
	var gale_b := add(s, "重甲", s.hero + Vector2(260, 0), 999.0)
	gale_b.elite = true
	var gale_mob := add(s, "重甲", s.hero + Vector2(200, 60), 999.0)
	s.attack(0.01)
	check(gale_a.hp < 999.0 and gale_b.hp < 999.0 and gale_b.kb == Vector2.ZERO and gale_mob.kb != Vector2.ZERO, "旋風: 範圍內的精英只受傷不會被捲走, 一般的怪會被捲")
	s = fresh()
	s.weapons = {"旋風": 1}
	s.evolved["旋風"] = true
	var gale_left := add(s, "重甲", s.hero + Vector2(-300, 0), 999.0)
	var gale_right := add(s, "重甲", s.hero + Vector2(300, 0), 999.0)
	s.attack(0.01)
	check(gale_left.hp < 999.0 and gale_right.hp < 999.0, "龍捲一次颳兩道 (分開的兩群怪各一道)")

	# ---- 採集 (logic/gather.gd) ----
	s = fresh()
	s.stone = s.cargo_cap
	Gather.load_cargo(s, 0, D.ROCK_STONE)
	check(s.stone == s.cargo_cap and s.alert.contains("裝滿"), "裝不下的石頭丟掉 (和木頭一樣有上限), 提醒馬車滿了")
	s = fresh()
	s.add_mates(1)
	s.crystals = []
	s.hero = s.beast + Vector2(0, 600)
	s.mates[0].hero = s.hero + Vector2(250, 0)
	s.magnet = 200.0
	s.vacuum = 3.0
	s.gems = []
	s.orbs = [s.hero + Vector2(150, 0)]  # 離 2P (100) 比離 1P (150) 近, 但 2P 的範圍 (70) 吸不到
	s.collect(0.1)
	check(s.orbs.size() == 1 and s.orbs[0].distance_to(s.hero) < 149.0, "多人: 天亮吸經驗的那幾秒, 養分照樣只看撿東西的範圍 (比較近但吸不到的隊友不會擋住吸得到的人)")

	# ---- 敵人 (logic/enemies.gd) ----
	var Enemies = load("res://logic/enemies.gd")
	s = fresh()
	for i in D.ENEMY_CAP + 5:
		s.add_enemy("爬行者", s.beast + Vector2(3000 + i, 0))
	check(s.enemies.size() == D.ENEMY_CAP, "場上的怪最多 %d 隻" % D.ENEMY_CAP)
	s.add_enemy(D.BOSS, s.beast + Vector2(0, -700))
	check(s.enemies.size() == D.ENEMY_CAP + 1 and s.boss() != null, "怪滿到上限時頭目照樣生得出來 (不然頭目局最後一晚等不到頭目)")
	for night_now: bool in [true, false]:
		s = fresh()
		s.night = night_now
		s.weapons = {}
		s.hero = s.beast + Vector2(0, 2000)
		s.beast_armor = 0.5
		var thrower := add(s, "攻城蟲", s.beast + Vector2(50, 190), 999.0)
		thrower.awake = true
		thrower.cd = 0.0
		Enemies.move(s, 0.1)
		var rock: float = D.SIEGE_DAMAGE * (D.NIGHT_BITE_START if night_now else D.DAY_BEAST_HIT) * 0.5
		check(is_equal_approx(s.beast_max - s.beast_hp, rock), "攻城蟲的石頭 (%s): 照咬戰車的倍率打折, 戰車的減傷也算 (該扣 %.2f, 現在扣 %.2f)" % ["第 1 晚" if night_now else "白天", rock, s.beast_max - s.beast_hp])
	s = fresh()
	s.night = true
	s.weapons = {}
	s.hero = s.beast + Vector2(0, 2000)
	s.beast_armor = 0.5
	add(s, "自爆蟲", s.beast + Vector2(100, 150 - D.WAGON_TRIM[0]))
	Enemies.move(s, 0.1)
	check(s.enemies.is_empty() and is_equal_approx(s.beast_max - s.beast_hp, D.BLAST_BEAST * 0.5), "自爆蟲炸戰車: 戰車的減傷也算 (現在扣 %.1f)" % (s.beast_max - s.beast_hp))
	s = fresh()
	s.add_mates(1)
	s.crystals = []
	s.weapons = {}
	s.mates[0].weapons = {}
	s.hero = s.beast + Vector2(0, 600)
	s.mates[0].hero = s.beast + Vector2(0, -1500)
	s.down = 5.0
	var hp_down := s.hero_hp
	var biter := add(s, "爬行者", s.hero + Vector2(20, 0), 999.0)
	biter.awake = true
	var biter_gap := biter.pos.distance_to(s.beast)
	for i in 5:
		s.step(0.1, Vector2.ZERO)
	check(s.hero_hp == hp_down and biter.pos.distance_to(s.beast) < biter_gap - 20.0, "白天: 1P 倒下、隊友還在時, 1P 身邊的怪改去打戰車, 不會繼續咬倒下的人")
	s = fresh()
	s.night = true
	s.weapons = {}
	s.hero = s.beast + Vector2(0, 900)
	s.carried = 10
	add(s, "爬行者", s.hero + Vector2(10, 0), 999.0)
	Enemies.move(s, 0.1)
	check(s.carried == 10 and s.hero_hp < s.hero_max, "只有竊食蟲會偷養分, 別的怪咬到人不會偷")
	s = fresh()
	s.weapons = {}
	s.spawn_cd = 0.0
	var sleeper := add(s, "爬行者", s.beast + Vector2(-1000, 0), 999.0)
	var waker := add(s, "爬行者", s.beast + Vector2(-1000, 50), 999.0)
	waker.awake = true
	s.step(0.1, Vector2.ZERO)
	check(not s.enemies.has(sleeper) and s.enemies.has(waker), "白天: 被戰車甩在後面 900 以外、還沒醒的怪消失; 已經醒來在追的留著")

	# ---- 局外 (logic/meta.gd) ----
	s = fresh()
	var reward_plain := Meta.reward(s)
	s.boss_killed = true
	check(Meta.reward(s) == reward_plain + D.BONES_BOSS, "打倒頭目多給 %d 獸骨 (現在多 %d)" % [D.BONES_BOSS, Meta.reward(s) - reward_plain])
	var shop := {"bones": 999, "unlocked": ["毒池"]}
	check(not Meta.unlock(shop, "毒池") and shop.bones == 999 and shop.unlocked == ["毒池"], "已經解鎖的武器不能再買一次 (不會再扣獸骨)")
	var roster := {"bones": 999, "heroes": ["鬥士"]}
	check(not Meta.unlock_hero(roster, "鬥士") and not Meta.unlock_hero(roster, "獵人") and roster.bones == 999 and roster.heroes == ["鬥士"], "已經有的英雄不能再買一次 (不會再扣獸骨)")
	var quarry: Array = D.TOWN_BUILDS["採石場"].cost[0]
	var town := {"wood": 100, "stone": 100}
	check(Meta.build(town, "採石場") and town.wood == 100 - quarry[0] and town.stone == 100 - quarry[1], "蓋王城建築: 木頭、石頭都要扣")
	town = {"wood": 999, "stone": quarry[1] - 1}
	check(not Meta.build(town, "採石場") and town.wood == 999 and not town.has("build"), "石頭不夠不能蓋王城建築 (木頭再多也一樣)")

	# ---- 主流程 (sim.gd) ----
	s = fresh()
	s.night = true
	s.clock = 0.01
	s.weapons = {}
	s.add_elite("重甲", s.beast + Vector2(3000, 0))
	var lingering: Sim.Enemy = s.enemies.back()
	var acid := Sim.Bolt.new()
	acid.pos = s.beast + Vector2(0, -2000)
	s.bolts.append(acid)
	s.step(0.1, Vector2.ZERO)
	check(not s.night and s.day == 2 and s.enemies.has(lingering) and lingering.awake, "天亮: 夜裡沒打倒的精英留著, 而且白天繼續追 (不用等人靠近才醒)")
	check(s.bolts.is_empty(), "天亮: 還在飛的酸液全部清掉")
	s = fresh()
	s.elite_done = true  # 白天已經出過精英
	s.dusk()
	s.clock = D.NIGHT_LEN / 2.0 - 1.0
	s.step(0.1, Vector2.ZERO)
	check(s.enemies.filter(func(e: Sim.Enemy) -> bool: return e.elite).size() == 1, "入夜時重新算精英: 白天出過精英, 夜晚過一半還是會再來一隻")
	s = fresh()
	s.add_mates(1)
	s.xp = s.need()
	Levelup.gain(s, 0)
	s.step(0.01, Vector2.ZERO)
	s.pick(7, 1)
	check(s.owed[1] == 1 and s.offer(1).size() == 3, "多人: 按到不存在的選項不算選過 (還欠一次, 選項還在)")
	s = fresh()
	s.add_mates(1)
	s.hero = s.beast + Vector2(-900, 0)
	s.mates[0].hero = s.beast + Vector2(900, 0)
	var nibbler := add(s, "爬行者", s.beast + Vector2(300, 0))
	check(s.chaser(nibbler) == 0, "白天: 離戰車比離隊友近的怪算在打戰車那一群 (1P 那群), 咬戰車的嘴數上限才不會每個人各算一次")
	nibbler.pos = s.beast + Vector2(800, 0)
	check(s.chaser(nibbler) == 1, "白天: 離隊友比離戰車近的怪去追那位隊友")
	s = fresh()
	s.add_mates(1)
	s.weapons = {}
	s.mates[0].weapons = {}
	s.hero = s.beast + Vector2(0, 900)
	s.mates[0].hero = s.beast + Vector2(0, -900)
	s.mates[0].down = 3.0
	var mate_hp: float = s.mates[0].hero_hp
	acid = Sim.Bolt.new()
	acid.pos = s.mates[0].hero
	s.bolts.append(acid)
	s.step(0.1, Vector2.ZERO)
	check(s.mates[0].hero_hp == mate_hp and s.bolts.size() == 1, "多人: 酸液打不到倒下的隊友 (不扣血, 酸液也不會消失)")
	s = fresh()
	Npc.apply_perks(s, ["操練"])
	s.reset(1234)
	check(s.weapon_slots == D.WEAPON_SLOTS, "重新開一局: 上一局操練多的武器欄不會留到下一局")

	# ---- 地形 (logic/terrain.gd) ----
	s = fresh()
	s.weapons = {}
	s.hero = s.beast + Vector2(900, 500)
	s.vents = [s.hero + Vector2(D.VENT_REACH - 8.0, 0)]  # 英雄站在裂縫邊緣內側
	var lava_foe := add(s, "重甲", s.vents[0] + Vector2(0, D.VENT_REACH - 8.0), 999.0)
	var lava_boss := add(s, D.BOSS, s.vents[0], 999.0)
	var lava_hp := s.hero_hp
	s.vent_clock = D.VENT_EVERY - D.VENT_ON - D.VENT_WARN + 0.05
	Terrain.burn(s, 0.1)
	check(Terrain.vent_state(s) == "warn" and s.hero_hp == lava_hp and lava_foe.hp == 999.0, "火裂縫發紅預告的那 %.0f 秒還不會燒傷" % D.VENT_WARN)
	s.vent_clock = D.VENT_EVERY - D.VENT_ON + 0.05
	Terrain.burn(s, 0.1)
	check(Terrain.vent_state(s) == "on" and is_equal_approx(s.hero_hp, lava_hp - D.VENT_HERO * 0.1), "噴火時站在裂縫範圍內 (邊緣內側也算) 的英雄每秒受 %.0f 傷害 (0.1 秒現在扣 %.2f)" % [D.VENT_HERO, lava_hp - s.hero_hp])
	check(is_equal_approx(lava_foe.hp, 999.0 - D.VENT_FOE * 0.1), "噴火時站在裂縫上的怪每秒受 %.0f 傷害 (0.1 秒現在扣 %.2f)" % [D.VENT_FOE, 999.0 - lava_foe.hp])
	check(lava_boss.hp == 999.0, "頭目不怕火裂縫")
	lava_hp = s.hero_hp
	s.hero = s.vents[0] + Vector2(D.VENT_REACH + 8.0, 0)
	Terrain.burn(s, 0.1)
	check(s.hero_hp == lava_hp, "站在裂縫範圍外不會被燒")
	s.hero = s.vents[0]
	s.down = 3.0
	Terrain.burn(s, 0.1)
	check(s.hero_hp == lava_hp, "倒下的英雄不會再被火裂縫燒")
	s.down = 0.0
	s.vent_clock = D.VENT_EVERY - 0.05
	Terrain.burn(s, 0.1)
	check(Terrain.vent_state(s) == "idle" and s.vent_clock < 0.1 and s.hero_hp == lava_hp, "火裂縫噴完一輪就停, 下一輪重新算 (不會一直噴)")
	s = fresh()
	var lake_at = null
	for cx in range(0, 80):
		var found: Array = Terrain.lake(cx, s.beast.y + D.ROAD_MID)
		if not found.is_empty():
			lake_at = found[1]
			break
	check(lake_at != null and Terrain.wet(s, lake_at, 0.0), "王國平原: 湖的正中間算水 (樹、石頭、破屋不會長在湖上)")

	# ---- 說明文字和數值要一樣 (data.gd) ----
	check(D.SNACKS["烤肉"] == "回 %d 點血" % int(D.SNACK_HEAL) and D.SNACKS["養分包"] == "車上養分 +%d" % D.SNACK_FOOD, "升級替代選項 (烤肉、養分包) 的說明和實際數值一樣")
	s = fresh()
	s.hero_hp = 10.0
	s.picks = ["烤肉"]
	s.pick(0)
	check(s.hero_hp == 10.0 + D.SNACK_HEAL, "選烤肉回 %d 點血" % int(D.SNACK_HEAL))
	s.hero_hp = s.hero_max - 5.0
	s.picks = ["烤肉"]
	s.pick(0)
	check(s.hero_hp == s.hero_max, "選烤肉不會補超過血量上限")

	# ======== 以下這幾條規則原本「只有 tests/perf_golden.gd 的指紋」會變, 紅燈時看不出是哪條規則壞了 ========
	var Weapons = load("res://logic/weapons.gd")
	var Resonance = load("res://logic/resonance.gd")
	var Pickups = load("res://logic/pickups.gd")
	# 塔: 每升一級傷害 +50%、射程、修補塔的冷卻
	s = fresh()
	s.hero = s.slot_pos(0)
	s.stored = 999
	s.build("箭塔")
	s.weapons = {}
	s.hero = s.beast + Vector2(0, 900)  # 走遠: 沒有共鳴
	var dummy := add(s, "重甲", s.slot_pos(0) + Vector2(0, -D.TOWERS["箭塔"].reach - 10.0), 999.0)
	s.run_towers(0.1)
	check(dummy.hp == 999.0, "箭塔射程 %.0f: 再遠 10 的怪打不到" % D.TOWERS["箭塔"].reach)
	dummy.pos = s.slot_pos(0) + Vector2(0, -D.TOWERS["箭塔"].reach + 10.0)
	s.run_towers(0.1)
	check(is_equal_approx(dummy.hp, 999.0 - D.TOWERS["箭塔"].power), "箭塔 1 級一箭 %.0f 傷害, 射程內就打得到 (現在扣 %.1f)" % [D.TOWERS["箭塔"].power, 999.0 - dummy.hp])
	dummy.hp = 999.0
	s.towers[0].lv = 2
	s.towers[0].cd = 0.0
	s.run_towers(0.1)
	check(is_equal_approx(dummy.hp, 999.0 - D.TOWERS["箭塔"].power * 1.5), "塔每升一級傷害 +50%% (箭塔 2 級 12, 現在扣 %.1f)" % (999.0 - dummy.hp))
	s = fresh()
	s.hero = s.slot_pos(0)
	s.stored = 999
	s.build("修補塔")
	s.hero = s.beast + Vector2(0, 900)
	s.beast_hp = 100.0
	for i in 5:
		s.run_towers(0.1)
	check(is_equal_approx(s.beast_hp, 100.0 + D.TOWERS["修補塔"].power), "修補塔 %.1f 秒才補一次, 不是每一步都補 (0.5 秒內現在補了 %.0f)" % [D.TOWERS["修補塔"].cd, s.beast_hp - 100.0])
	# 滿級的塔: 雷暴塔跳 6 隻、永凍塔凍 3 隻而且幾乎動不了、瘟疫塔的毒霧更大更久
	s = fresh()
	s.towers = []
	var storm_tower := Sim.Tower.new()
	storm_tower.kind = "雷塔"
	storm_tower.slot = 0
	storm_tower.lv = D.TOWER_MAX_LV
	s.towers.append(storm_tower)
	s.weapons = {}
	s.hero = s.beast + Vector2(0, 900)
	var line: Array = []
	for i in 8:
		line.append(add(s, "重甲", s.slot_pos(0) + Vector2(0, -80.0 - 100.0 * i), 999.0))
	s.run_towers(0.1)
	check(line.filter(func(e) -> bool: return e.hp < 999.0).size() == 6, "雷暴塔 (滿級雷塔) 電流跳 6 隻 (現在 %d 隻)" % line.filter(func(e) -> bool: return e.hp < 999.0).size())
	storm_tower.lv = 1
	storm_tower.cd = 0.0
	for e in line:
		e.hp = 999.0
	s.run_towers(0.1)
	check(line.filter(func(e) -> bool: return e.hp < 999.0).size() == 3, "雷塔沒滿級跳 3 隻")
	s.enemies.clear()
	storm_tower.kind = "冰霜塔"
	storm_tower.lv = D.TOWER_MAX_LV
	storm_tower.cd = 0.0
	line = []
	for i in 4:
		line.append(add(s, "重甲", s.slot_pos(0) + Vector2(0, -60.0 - 30.0 * i), 999.0))
	s.run_towers(0.1)
	check(line.filter(func(e) -> bool: return e.slow > 0.0).size() == 3 and is_equal_approx(line[0].slow_mul, 0.2), "永凍塔 (滿級冰霜塔) 一次凍最近的 3 隻, 速度剩 2 成")
	s.enemies.clear()
	storm_tower.kind = "毒霧塔"
	storm_tower.cd = 0.0
	add(s, "重甲", s.slot_pos(0) + Vector2(0, -80), 999.0)
	s.run_towers(0.1)
	check(s.zones.size() == 1 and is_equal_approx(s.zones[0].r, 90.0) and is_equal_approx(s.zones[0].t, 5.0), "瘟疫塔 (滿級毒霧塔) 的毒霧半徑 90、留 5 秒")
	s.zones = []
	storm_tower.lv = 1
	storm_tower.cd = 0.0
	s.run_towers(0.1)
	check(s.zones.size() == 1 and is_equal_approx(s.zones[0].r, 55.0) and is_equal_approx(s.zones[0].t, 3.0), "毒霧塔沒滿級: 半徑 55、留 3 秒")
	# 毒池: dps 是每秒傷害, 每 0.5 秒扣一半
	s = fresh()
	s.weapons = {}
	s.hero = s.beast + Vector2(0, 900)
	var soaked := add(s, "重甲", s.beast + Vector2(0, -400), 999.0)
	s.zones = [{"pos": soaked.pos, "r": 60.0, "t": 3.0, "dps": 10.0, "tick": 0.0}]
	Weapons.tick_zones(s, 0.1)
	check(is_equal_approx(soaked.hp, 994.0), "毒池每 0.5 秒扣一次, 一次扣每秒傷害的一半 (現在扣 %.1f)" % (999.0 - soaked.hp))
	Weapons.tick_zones(s, 0.1)
	check(is_equal_approx(soaked.hp, 994.0), "毒池兩次扣血中間隔 0.5 秒")
	# 飛刀: 1 級 12、每級 +4; 3 級起一次兩把
	s = fresh()
	s.weapons = {"飛刀": 1}
	s.hero = s.beast + Vector2(0, 900)
	var target := add(s, "重甲", s.hero + Vector2(100, 0), 999.0)
	s.attack(0.01)
	check(is_equal_approx(target.hp, 999.0 - 12.0), "飛刀 1 級一把 12 傷害 (現在扣 %.1f)" % (999.0 - target.hp))
	target.hp = 999.0
	s.weapons["飛刀"] = 3
	s.weapon_cd["飛刀"] = 0.0
	s.attack(0.01)
	check(is_equal_approx(target.hp, 999.0 - 2.0 * 20.0), "飛刀 3 級一次射兩把, 每把 20 (現在扣 %.1f)" % (999.0 - target.hp))
	# 旋斧: 只有刀圈上的怪會中, 貼身的不中; 風暴斧傷害 x1.5
	s = fresh()
	s.weapons = {"旋斧": 1}
	s.hero = s.beast + Vector2(0, 900)
	var hugging := add(s, "重甲", s.hero + Vector2(20, 0), 999.0)
	var on_ring := add(s, "重甲", s.hero + Vector2(-s.axe_reach(), 0), 999.0)
	s.attack(0.01)
	check(hugging.hp == 999.0 and is_equal_approx(on_ring.hp, 999.0 - 7.5), "旋斧只打刀圈上的怪 (1 級 7.5), 貼在身上的打不到")
	s.evolved["旋斧"] = true
	s.weapon_cd["旋斧"] = 0.0
	on_ring.hp = 999.0
	on_ring.pos = s.hero + Vector2(-s.axe_reach(), 0)
	s.attack(0.01)
	check(is_equal_approx(on_ring.hp, 999.0 - 7.5 * 1.5), "風暴斧傷害 x1.5 (現在扣 %.2f)" % (999.0 - on_ring.hp))
	# 萬雷鏈連打 12 隻; 血鐮一次最多回 5 隻份的血
	s = fresh()
	s.weapons = {"連鎖閃電": 1}
	s.evolved["連鎖閃電"] = true
	s.hero = s.beast + Vector2(0, 900)
	line = []
	for i in 14:
		line.append(add(s, "重甲", s.hero + Vector2(100.0 + 150.0 * i, 0), 999.0))
	s.attack(0.01)
	check(line.filter(func(e) -> bool: return e.hp < 999.0).size() == 12, "萬雷鏈連打 12 隻 (現在 %d 隻)" % line.filter(func(e) -> bool: return e.hp < 999.0).size())
	s = fresh()
	s.weapons = {"血鐮": 1}
	s.hero_hp = 50.0
	for i in 7:
		add(s, "重甲", s.hero + Vector2(60, -30 + 10 * i), 999.0)
	s.attack(0.01)
	check(s.hero_hp == 55.0, "血鐮一次砍到 7 隻也只回 5 點血 (現在 %.0f)" % s.hero_hp)
	# 被動: 腳程、磁力、體魄
	s = fresh()
	var speed_was := s.hero_speed
	var magnet_was := s.magnet
	s.hero_hp = 40.0
	Levelup.add_passive(s, "腳程")
	Levelup.add_passive(s, "磁力")
	Levelup.add_passive(s, "體魄")
	check(is_equal_approx(s.hero_speed, speed_was * 1.12), "腳程: 移動速度 +12%")
	check(is_equal_approx(s.magnet, magnet_was + 40.0), "磁力: 撿東西的範圍 +40")
	check(s.hero_hp == 60.0, "體魄: 上限 +20 的同時現在的血量也 +20")
	# 英雄: 斜著走不會比較快、離戰車夠近才卸養分、復活回到戰車旁
	s = fresh()
	s.hero = s.beast + Vector2(0, 900)
	var from_at := s.hero
	HeroRules.move(s, 0.1, Vector2(1, 1))
	check(is_equal_approx(s.hero.distance_to(from_at), s.hero_speed * 0.1), "斜著走和直著走一樣快 (0.1 秒走了 %.1f)" % s.hero.distance_to(from_at))
	s = fresh()
	s.carried = 7
	s.hero = s.beast + Vector2(0, D.BEAST_REACH + 15.0)
	HeroRules.move(s, 0.1, Vector2.ZERO)
	check(s.carried == 7 and s.stored == 0, "離戰車比 %.0f 遠不會卸養分" % D.BEAST_REACH)
	s.hero = s.beast + Vector2(0, D.BEAST_REACH - 15.0)
	HeroRules.move(s, 0.1, Vector2.ZERO)
	check(s.carried == 0 and s.stored == 7, "走到戰車 %.0f 以內, 身上的養分全部交給戰車" % D.BEAST_REACH)
	s = fresh()
	s.hero = s.beast + Vector2(900, 900)
	s.hero_hp = 0.0
	s.down = 0.05
	HeroRules.move(s, 0.1, Vector2.ZERO)
	check(s.hero == s.beast + Vector2(0, 140) and s.hero_hp == s.hero_max and s.guard == D.REVIVE_GUARD, "倒下的時間到: 滿血回到戰車旁, 有幾秒不會受傷")
	# 採集: 晶簇要敲 1 秒
	s = fresh()
	s.hero = s.beast + Vector2(0, 900)
	s.crystals = [{"pos": s.hero + Vector2(20, 0), "hp": D.CRYSTAL_HP}]
	Gather.gather(s, 0.5)
	check(s.crystals.size() == 1 and is_equal_approx(s.crystals[0].hp, D.CRYSTAL_HP - 15.0), "晶簇每秒敲掉 30 (敲 0.5 秒還剩一半)")
	# 震波: 分裂者裂出來的爬行者也一起清掉
	s = fresh()
	s.hero = s.beast + Vector2(0, 900)
	add(s, "分裂者", s.hero + Vector2(100, 0))
	Pickups.use(s, "震波")
	check(s.enemies.is_empty() and s.kills == 3, "震波: 分裂者裂出來的兩隻爬行者也清掉 (場上還剩 %d 隻)" % s.enemies.size())
	# 救 NPC: 擄人怪第 2 天才出現、破屋沒有看守
	s = fresh()
	s.npc_on = true
	s.step(0.1, Vector2.ZERO)
	check(s.captor == null and not s.captor_done, "第 1 天沒有擄人怪")
	s.hero = s.sites[0].pos + Vector2(40, 0)
	s.step(0.01, Vector2.ZERO)
	check(s.enemies.is_empty() and not s.sites[0].guarded, "破屋沒有怪看守 (牢籠才有)")
	# 共鳴: 塔看配對武器裡最強的那把; 隊友走遠就不算
	s = fresh()
	s.hero = s.beast
	s.weapons = {"飛刀": 4, "十字弩": 1}
	check(is_equal_approx(Resonance.tower_mul(s, "箭塔"), 1.0 + D.RESONANCE_TOWER * 4), "塔的共鳴看配對武器裡最強的那把 (飛刀 4 級、十字弩 1 級 → 算 4 級)")
	s.weapons = {}
	s.add_mates(1)
	s.mates[0].weapons = {"飛刀": 5}
	s.mates[0].hero = s.beast + Vector2(0, D.RESONANCE_REACH + 50.0)
	check(is_equal_approx(Resonance.tower_mul(s, "箭塔"), 1.0), "多人: 帶配對武器的隊友走遠了, 塔就沒有共鳴")
	# 修補塔沒滿級不補英雄; 聖光沒進化不補英雄, 進化後補血加倍
	s = fresh()
	s.hero = s.slot_pos(0)
	s.stored = 999
	s.build("修補塔")
	s.hero = s.beast
	s.hero_hp = 10.0
	s.run_towers(0.1)
	check(s.hero_hp == 10.0, "修補塔沒滿級只補戰車, 不補英雄")
	s = fresh()
	s.weapons = {"聖光": 1}
	s.hero = s.beast
	s.hero_hp = 50.0
	s.beast_hp = 100.0
	s.attack(0.01)
	check(s.hero_hp == 50.0 and s.beast_hp == 104.5, "聖光沒進化只補戰車, 不補英雄")
	s.evolved["聖光"] = true
	s.weapon_cd["聖光"] = 0.0
	s.attack(0.01)
	check(s.beast_hp == 104.5 + 18.0 and s.hero_hp == 68.0, "天使庇護補血四倍 (1 級 18 點), 也補在範圍內的英雄")
	# 長矛只刺前面; 寒霜減速幾秒、進化後幾乎動不了; 瘴氣沼、流星雨的範圍
	s = fresh()
	s.weapons = {"長矛": 1}
	s.hero = s.beast + Vector2(0, 900)
	var spear_front := add(s, "重甲", s.hero + Vector2(150, 0), 999.0)
	var spear_back := add(s, "重甲", s.hero + Vector2(-200, 0), 999.0)
	s.attack(0.01)
	check(spear_front.hp < 999.0 and spear_back.hp == 999.0, "長矛只刺前面那一直線, 背後的怪不中")
	s = fresh()
	s.weapons = {"寒霜": 1}
	s.hero = s.beast + Vector2(0, 900)
	var chilly := add(s, "重甲", s.hero + Vector2(100, 0), 999.0)
	s.attack(0.01)
	check(is_equal_approx(chilly.slow, 2.4) and is_equal_approx(chilly.slow_mul, 0.5), "寒霜 1 級: 怪慢一半, 持續 2.4 秒 (每級 +0.4 秒)")
	s.evolved["寒霜"] = true
	s.weapon_cd["寒霜"] = 0.0
	s.attack(0.01)
	check(is_equal_approx(chilly.slow, 7.0) and is_equal_approx(chilly.slow_mul, 0.15), "冰封: 怪的速度剩 15%, 持續 7 秒")
	s = fresh()
	s.weapons = {"毒池": 1}
	s.evolved["毒池"] = true
	s.hero = s.beast + Vector2(0, 900)
	add(s, "重甲", s.hero + Vector2(200, 0), 999.0)
	s.attack(0.01)
	check(s.zones.size() == 1 and is_equal_approx(s.zones[0].r, 68.0 * 1.6) and is_equal_approx(s.zones[0].t, 9.0) and is_equal_approx(s.weapon_cd["毒池"], 6.0), "瘴氣沼: 毒池大 1.6 倍、留 9 秒、6 秒放一次")
	s = fresh()
	s.weapons = {"隕石": 1}
	s.evolved["隕石"] = true
	s.hero = s.beast + Vector2(0, 900)
	add(s, "重甲", s.hero + Vector2(200, 0), 999.0)
	s.attack(0.01)
	check(not s.bursts.is_empty() and is_equal_approx(s.bursts[0][1], 70.0 + 6.0 + 30.0), "流星雨落點半徑比隕石大 30")
	# 寶箱要走到 CHEST_REACH 以內才會打開
	s = fresh()
	s.hero = s.beast + Vector2(0, 900)
	s.chests = [s.hero + Vector2(D.CHEST_REACH + 10.0, 0)]
	s.step(0.01, Vector2.ZERO)
	check(s.chests.size() == 1 and s.loot.is_empty(), "寶箱要走到 %.0f 以內才會打開" % D.CHEST_REACH)
	# 怪: 咬戰車同時最多 6 隻、精英咬人打折、要貼到身上才咬得到、不追人的怪不追人、治療者不補精英
	s = fresh()
	s.night = true
	s.weapons = {}
	s.hero = s.beast + Vector2(0, 2000)
	for i in 10:
		add(s, "爬行者", s.beast + Vector2(20.0 + 20.0 * i, D.WAGON_BODY[0].end.y + D.ENEMIES["爬行者"].size), 999.0)
	add(s, "攻城蟲", s.beast + Vector2(50, 190), 999.0).cd = 0.0  # 丟石頭的也算在同一個上限裡: 嘴都滿了就輪不到牠
	Enemies.move(s, 0.1)
	check(is_equal_approx(s.beast_max - s.beast_hp, D.BEAST_BITERS * D.ENEMIES["爬行者"].hit * 0.1 * D.NIGHT_BITE_START), "10 隻怪貼著戰車、再加一隻攻城蟲, 同時只有 %d 隻打得到 (第 1 晚 0.1 秒該扣 %.2f, 現在扣 %.2f)" % [D.BEAST_BITERS, D.BEAST_BITERS * D.ENEMIES["爬行者"].hit * 0.1 * D.NIGHT_BITE_START, s.beast_max - s.beast_hp])
	# 多人也是同一個上限: 8 隻貼著車頂, 7 隻歸 1P 那群; 1 隻在 2P 的追擊範圍內、但這一步被擊退到範圍外 (改咬車, 卻算在 2P 那群)
	s = fresh()
	s.add_mates(1)
	s.night = true
	s.clock = 60.0
	s.wave_cd = 999.0
	s.fill_cd = 999.0
	s.elite_done = true
	s.events_done = ["包圍", "衝鋒隊"]
	s.enemies.clear()
	s.weapons = {}
	s.mates[0].weapons = {}
	s.hero = s.beast + Vector2(-2500, 0)
	s.mates[0].hero = s.beast + Vector2(120, -82 - 169.5)
	for n in 8:
		var mouth := add(s, "爬行者", s.beast + Vector2(40 + 20 * n, -82), 9999.0)
		mouth.awake = true
		if mouth.pos.distance_to(s.mates[0].hero) < D.CHASE_RANGE:
			mouth.kb = Vector2(0, 90)
	var beast_before := s.beast_hp
	s.step(1.0 / 30.0, Vector2.ZERO)
	var mouths: float = (beast_before - s.beast_hp) / (D.ENEMIES["爬行者"].hit / 30.0 * D.NIGHT_BITE_START)
	check(mouths > D.BEAST_BITERS - 0.01 and mouths < D.BEAST_BITERS + 0.01, "2 人: 有怪這一步被擊退到別群, 咬戰車的還是最多 %d 隻 (咬了 %.2f 口)" % [D.BEAST_BITERS, mouths])
	s = fresh()
	s.night = true
	s.weapons = {}
	s.hero = s.beast + Vector2(0, 900)
	s.add_elite("重甲", s.hero + Vector2(10, 0))
	Enemies.move(s, 0.1)
	check(is_equal_approx(s.hero_max - s.hero_hp, D.ENEMIES["重甲"].hit * D.ELITE_HIT * 0.1), "精英咬人的傷害打 %.1f 折 (0.1 秒該扣 %.2f, 現在扣 %.2f)" % [D.ELITE_HIT * 10.0, D.ENEMIES["重甲"].hit * D.ELITE_HIT * 0.1, s.hero_max - s.hero_hp])
	s = fresh()
	s.night = true
	s.weapons = {}
	s.hero = s.beast + Vector2(0, 900)
	add(s, "爬行者", s.hero + Vector2(60, 0), 999.0)
	var charger := add(s, "衝鋒者", s.hero + Vector2(50, 0), 999.0)
	Enemies.move(s, 0.1)
	check(s.hero_hp == s.hero_max, "怪要貼到身上才咬得到 (隔 60 咬不到)")
	check(charger.pos.distance_to(s.hero) >= 50.0 and charger.pos.distance_to(s.beast) < (s.hero + Vector2(50, 0)).distance_to(s.beast), "夜晚: 衝鋒者不追人, 就算英雄在旁邊也直衝戰車")
	s = fresh()
	s.night = true
	s.weapons = {}
	s.hero = s.beast + Vector2(0, 2000)
	var medic := add(s, "治療者", s.beast + Vector2(0, 700), 999.0)
	medic.cd = 0.0
	var patient := add(s, "重甲", medic.pos + Vector2(40, 0), 100.0)
	patient.hp = 50.0
	s.add_elite("重甲", medic.pos + Vector2(-40, 0))
	var vip: Sim.Enemy = s.enemies.back()
	vip.hp = vip.max_hp * 0.5
	Enemies.move(s, 0.1)
	check(is_equal_approx(patient.hp, 50.0 + 100.0 * D.HEAL_RATIO) and is_equal_approx(vip.hp, vip.max_hp * 0.5), "治療者一次補一般怪最大血量的 %d%%, 不補精英" % roundi(D.HEAL_RATIO * 100.0))
	# 吐酸者: 夠近就停下保持距離; 沒在追英雄 (打戰車) 的時候不吐
	s = fresh()
	s.night = true
	s.weapons = {}
	s.hero = s.beast + Vector2(0, 900)
	var spitter := add(s, "吐酸者", s.hero + Vector2(100, 0), 999.0)
	spitter.cd = 5.0
	Enemies.move(s, 0.1)
	check(spitter.pos == s.hero + Vector2(100, 0), "吐酸者離英雄夠近就停下保持距離, 不會貼上來")
	s.enemies.clear()
	s.hero = s.beast + Vector2(0, 2000)
	spitter = add(s, "吐酸者", s.beast + Vector2(0, 170), 999.0)
	spitter.cd = 0.0
	Enemies.move(s, 0.1)
	check(s.bolts.is_empty(), "吐酸者沒在追英雄 (去打戰車) 的時候不會吐酸液")
	# 酸液: 打到人扣血後消失; 打不到倒下的英雄
	s = fresh()
	s.hero = s.beast + Vector2(0, 900)
	acid = Sim.Bolt.new()
	acid.pos = s.hero
	s.bolts.append(acid)
	Enemies.move_bolts(s, 0.1)
	check(is_equal_approx(s.hero_max - s.hero_hp, D.ENEMIES["吐酸者"].hit) and s.bolts.is_empty(), "酸液打到英雄扣 %.0f 血, 然後消失 (不會連續扣)" % D.ENEMIES["吐酸者"].hit)
	s = fresh()
	s.hero = s.beast + Vector2(0, 900)
	s.down = 3.0
	acid = Sim.Bolt.new()
	acid.pos = s.hero
	s.bolts.append(acid)
	Enemies.move_bolts(s, 0.1)
	check(s.hero_hp == s.hero_max and s.bolts.size() == 1, "酸液打不到倒下的英雄")
	# 擊退: 傷害越高退越遠, 最多 420
	s = fresh()
	var pushed := add(s, "重甲", s.beast + Vector2(0, 900), 999.0)
	s.hurt(pushed, 5.0, pushed.pos + Vector2(-10, 0))
	check(is_equal_approx(pushed.kb.length(), 170.0), "擊退力道 = 120 + 傷害 x 10 (5 傷害 → 170, 現在 %.0f)" % pushed.kb.length())
	s.hurt(pushed, 100.0, pushed.pos + Vector2(-10, 0))
	check(is_equal_approx(pushed.kb.length(), 420.0), "擊退力道最多 420 (現在 %.0f)" % pushed.kb.length())
	# 夜晚的怪: 每波數量、包圍的數量、沒打倒過頭目不會有角獸
	s = fresh()
	s.night = true
	s.day = 3
	s.wave_cd = 0.0
	s.fill_cd = 99.0
	s.events_done = ["包圍", "衝鋒隊"]
	Enemies.spawn(s, 0.1)
	check(s.enemies.size() == D.WAVE_BASE + D.WAVE_GROWTH * 9, "夜晚每波數量 = WAVE_BASE + WAVE_GROWTH x 第幾天的平方 (第 3 晚 %d 隻, 現在 %d 隻)" % [D.WAVE_BASE + D.WAVE_GROWTH * 9, s.enemies.size()])
	s = fresh()
	s.night = true
	s.day = 3
	s.clock = D.NIGHT_LEN * 2.0 / 3.0 - 0.1
	s.wave_cd = 99.0
	s.fill_cd = 99.0
	Enemies.spawn(s, 0.1)
	check(s.events_done == ["包圍"] and s.enemies.size() == D.RING_BASE + D.RING_GROWTH * 3 and s.enemies.all(func(e: Sim.Enemy) -> bool: return e.kind == "爬行者"), "包圍: 夜晚過 1/3 時來一圈爬行者, 數量 = RING_BASE + RING_GROWTH x 第幾天 (第 3 晚 %d 隻, 現在 %d 隻)" % [D.RING_BASE + D.RING_GROWTH * 3, s.enemies.size()])
	s = fresh()
	s.night = true
	s.day = 4
	var horned := 0
	for i in 300:
		horned += int(Enemies.night_kind(s) == D.BOSS_MINION)
	for seed_value in range(1, 21):
		s.reset(seed_value)
		s.night = true
		s.day = 4
		s.clock = D.NIGHT_LEN / 2.0 - 1.0
		Enemies.spawn_elite(s)
		horned += int(s.enemies.back().kind == D.BOSS_MINION)
	check(horned == 0, "沒打倒過頭目 (威脅 0): 夜晚的怪和精英都不會是角獸 (現在出現 %d 次)" % horned)
	# 多人: 怪的血量照人數變多、隊友用自己的速度、怪不追倒下的隊友
	s = fresh()
	s.add_mates(1)
	var crawler_hp := add(s, "爬行者", s.beast + Vector2(0, 900)).max_hp
	var boss_hp := add(s, D.BOSS, s.beast + Vector2(0, -900)).max_hp
	check(is_equal_approx(crawler_hp, D.ENEMIES["爬行者"].hp * (1.0 + Sim.PARTY_HP)) and is_equal_approx(boss_hp, D.ENEMIES[D.BOSS].hp * (1.0 + Sim.PARTY_HP)), "每多一人, 怪和頭目的血量 +%d%% (2 人: 爬行者 %.1f)" % [roundi(Sim.PARTY_HP * 100.0), crawler_hp])
	var mate_kind: String = s.mates[0].hero_kind
	check(mate_kind != s.hero_kind and is_equal_approx(s.mates[0].hero_speed, D.HEROES[mate_kind].speed), "隊友用自己那位英雄的速度 (%s %.0f), 不是 1P 的" % [mate_kind, D.HEROES[mate_kind].speed])
	s.enemies.clear()
	s.night = true
	s.hero = s.beast + Vector2(0, 900)
	s.mates[0].hero = s.beast + Vector2(0, -900)
	var hound := add(s, "爬行者", s.mates[0].hero + Vector2(20, 0))
	check(s.chaser(hound) == 1, "夜晚: 隊友身邊的怪去追隊友")
	s.mates[0].down = 3.0
	check(s.chaser(hound) == 0, "夜晚: 隊友倒下了, 身邊的怪不再追他 (改去打戰車)")
	# 天亮／磁石的吸力幾秒後就停; 泥沼的範圍
	s = fresh()
	s.vacuum = 0.05
	s.step(0.1, Vector2.ZERO)
	check(s.vacuum == 0.0, "天亮／磁石的吸力時間到就停")
	s = fresh()
	s.mud = [s.beast + Vector2(900, 500)]
	check(Terrain.slow_at(s, s.mud[0] + Vector2(D.MUD_REACH - 10.0, 0)) == D.MUD_SLOW and Terrain.slow_at(s, s.mud[0] + Vector2(D.MUD_REACH + 10.0, 0)) == 1.0, "泥沼半徑 %.0f: 邊緣內側會變慢, 外側不會" % D.MUD_REACH)
	# 修補塔也吃共鳴 (配血鐮、聖光); 第 1 天白天沒有吐酸者; 倒下的隊友不會擋住別人吸經驗; 血量歸零那一步回復救不回來
	s = fresh()
	s.hero = s.slot_pos(0)
	s.stored = 999
	s.build("修補塔")
	s.weapons = {"血鐮": 2}
	s.weapon_cd["血鐮"] = 99.0
	s.hero = s.beast
	s.beast_hp = 100.0
	s.run_towers(0.1)
	check(is_equal_approx(s.beast_hp, 100.0 + D.TOWERS["修補塔"].power * (1.0 + D.RESONANCE_TOWER * 2)), "修補塔的回血量也有共鳴加成 (血鐮 2 級 → +6%%, 現在補 %.2f)" % (s.beast_hp - 100.0))
	var day_spitters := 0
	for seed_value in range(1, 61):
		s.reset(seed_value)
		s.spawn_cd = 0.0
		Enemies.spawn(s, 0.1)
		day_spitters += s.enemies.filter(func(e: Sim.Enemy) -> bool: return e.kind == "吐酸者").size()
	check(day_spitters == 0, "第 1 天白天的怪群沒有吐酸者 (第 2 天起才有; 60 群裡現在有 %d 隻)" % day_spitters)
	s = fresh()
	s.add_mates(1)
	s.crystals = []
	s.hero = s.beast + Vector2(0, 600)
	s.magnet = 200.0
	s.mates[0].hero = s.hero + Vector2(200, 0)
	s.mates[0].down = 3.0
	s.orbs = []
	s.gems = [s.hero + Vector2(150, 0)]  # 離倒下的 2P 比較近 (50), 但他倒下了
	s.collect(0.1)
	check(s.gems.size() == 1 and s.gems[0].distance_to(s.hero) < 149.0, "多人: 倒下的隊友不會擋住別人吸經驗")
	s = fresh()
	s.hero = s.beast + Vector2(0, 900)
	s.regen = 5.0
	s.hero_hp = -0.1
	HeroRules.move(s, 0.1, Vector2.ZERO)
	check(s.down == D.HERO_DOWN and s.hero_hp <= 0.0, "血量歸零的那一步, 被動回復不會把人救回來 (照樣倒下)")


# 收容所的人說的話 (logic/talk.gd): 看上一局挑, 還沒打過說平常的; 每句都翻得出英文
func check_talk() -> void:
	var Talk := preload("res://logic/talk.gd")
	check(Talk.line("老兵", {"won": true, "days": 5, "boss": false}, 0).begins_with("五個晚上"), "過關後老兵說過關的話")
	check(Talk.line("獵戶", {"won": false, "days": 1, "boss": false}, 0).begins_with("黑潮來得"), "第 1 天就輸: 獵戶叫你早點回車邊")
	var tale := {"won": true, "days": 5, "boss": true, "story": "shard"}
	check(range(3).all(func(t: int) -> bool: return Talk.line("老兵", tale, t).begins_with("我認得這塊金子")), "剛拿回王冠碎片: 先說碎片的事")
	check(Talk.line("老兵", {"won": true, "days": 5, "boss": true, "story": ""}, 0).begins_with("五個晚上"), "沒有新碎片: 照舊說過關的話")
	var calm := Talk.line("藥師", {}, 0)
	check(calm != "" and Talk.line("藥師", {}, 1) != calm, "還沒打過: 說平常的話, 出征次數不同換一句")
	var Lang := preload("res://view/lang.gd")
	Lang.use(true)
	var missing := []
	for who in Talk.LINES:
		for row: Array in Talk.LINES[who]:
			if TranslationServer.translate(row[1]) == row[1]:
				missing.append(row[1])
	Lang.use(false)
	check(missing.is_empty(), "收容所的台詞都有英文 %s" % [missing])
# 戰績 (logic/records.gd): 過關在前、再比天數、難度、擊殺; 只留 10 名; 存檔壞掉的丟掉
# 角獸王的衝撞 (D-059 提議中)
func rush_sim() -> Sim:
	var s := fresh()
	s.night = true
	s.clock = 60.0
	s.weapons = {}
	s.wave_cd = 999.0
	s.fill_cd = 999.0
	s.elite_done = true
	s.events_done.assign(["包圍", "衝鋒隊"])
	s.hero = s.beast + Vector2(0, 700)
	return s


# 跑到 e.rush 變成 want 為止 (最多 10 秒), 回傳過了幾秒
func until_rush(s: Sim, e: Sim.Enemy, want: int, move := Vector2.ZERO) -> float:
	var t := 0.0
	while e.rush != want and t < 10.0:
		s.step(1.0 / 60.0, move)
		t += 1.0 / 60.0
	return t


func rush_tests() -> void:
	var Enemies = load("res://logic/enemies.gd")
	var Pickups = load("res://logic/pickups.gd")
	var size: float = D.ENEMIES[D.BOSS].size
	# 預告: 停著、不傷人、路線固定; 站著不動被撞一下
	var s := rush_sim()
	var king := add(s, D.BOSS, s.hero + Vector2(40, 0))
	king.cd = 0.0
	s.step(1.0 / 60.0, Vector2.ZERO)
	var from := king.pos
	var aimed := king.rush_dir
	var hp := s.hero_hp
	check(king.rush == Enemies.WINDUP and king.rush_dir.is_equal_approx(Vector2.LEFT), "角獸王: 時間到就停下預告, 朝著英雄")
	var t := until_rush(s, king, Enemies.RUSH)
	check(absf(t - D.RUSH_WARN) < 0.05 and king.pos == from and s.hero_hp == hp, "角獸王: 預告 %.2f 秒, 停在原地, 貼著牠也不傷人" % t)
	until_rush(s, king, 0)
	check(is_equal_approx(s.hero_hp, hp - D.ENEMIES[D.BOSS].hit * (1.0 - s.armor)), "角獸王: 站在路線上被撞, 一次衝撞只扣一下 (%.0f → %.0f)" % [hp, s.hero_hp])
	check(is_equal_approx(king.pos.distance_to(from), D.RUSH_LEN), "角獸王: 衝到路線的盡頭就停")
	# 往旁邊走躲得掉
	s = rush_sim()
	king = add(s, D.BOSS, s.hero + Vector2(120, 0))
	king.cd = 0.0
	hp = s.hero_hp
	s.step(1.0 / 60.0, Vector2.ZERO)
	aimed = king.rush_dir
	until_rush(s, king, Enemies.RUSH, Vector2.DOWN)
	check(king.rush_dir == aimed, "角獸王: 路線畫好就固定, 不會跟著人轉")
	until_rush(s, king, 0, Vector2.DOWN)
	check(s.hero_hp == hp and king.pos.x < s.hero.x, "角獸王: 看到路線往旁邊走就躲得掉 (血 %.0f → %.0f)" % [hp, s.hero_hp])
	# 站在戰車上的人不會被撞到 (D-055)
	s = rush_sim()
	s.hero = s.beast + Deck.deck(s).get_center() - Deck.FEET
	king = add(s, D.BOSS, s.hero + Vector2(100, 0))
	hp = s.hero_hp
	Enemies.trample(s, king, 500.0)
	check(s.hero_hp == hp and king.rush_hit.is_empty(), "角獸王: 站在戰車上的人不會被撞到")
	# 撞戰車: 停在車外、扣 40、暈 1.5 秒
	s = rush_sim()
	king = add(s, D.BOSS, s.beast + Vector2(100, 400))
	king.cd = 0.0
	var wagon := s.beast_hp
	until_rush(s, king, Enemies.DIZZY)
	var at := king.pos
	check(is_equal_approx(s.beast_hp, wagon - D.RUSH_WAGON), "角獸王: 撞到戰車扣 %.0f (%.0f → %.0f)" % [D.RUSH_WAGON, wagon, s.beast_hp])
	check(is_equal_approx(at.y, s.beast.y + D.WAGON_BODY[0].end.y + size) and not Enemies.on_body(s, at), "角獸王: 撞到戰車停在車外 (%s)" % (at - s.beast))
	wagon = s.beast_hp
	t = until_rush(s, king, 0)
	check(absf(t - D.RUSH_DIZZY) < 0.05 and king.pos == at and s.beast_hp == wagon, "角獸王: 撞暈 %.2f 秒, 不動也不咬" % t)
	for i in 480:
		s.step(1.0 / 60.0, Vector2.ZERO)
		if king.rush > 0:
			break
	check(king.rush == 0 and s.beast_hp < wagon, "角獸王: 貼著戰車時照舊咬車, 不衝")
	# 撞到馬車: 停在外面、會暈, 戰車不扣血
	s = rush_sim()
	s.hero = s.beast + Vector2(510, -70)  # 巨獸身上會擋人 (D-089 提議中): 站在牠前面
	king = add(s, D.BOSS, s.beast + Vector2(510, -230))
	king.cd = 0.0
	wagon = s.beast_hp
	until_rush(s, king, Enemies.DIZZY)
	check(king.rush == Enemies.DIZZY and s.beast_hp == wagon and is_equal_approx(king.pos.y, s.beast.y + D.CART_BODY.position.y - size), "角獸王: 撞到前面的馬車也停在外面、會暈, 戰車不扣血 (%s)" % (king.pos - s.beast))
	# 太遠不衝; 繞馬車時不衝
	s = rush_sim()
	king = add(s, D.BOSS, s.beast + Vector2(100, 900))
	s.hero = s.beast + Vector2(-900, 0)
	king.cd = 0.0
	s.step(1.0 / 60.0, Vector2.ZERO)
	check(king.rush == 0, "角獸王: 離目標太遠先不衝")
	king.pos = s.beast + Vector2(700, 60)
	s.step(1.0 / 60.0, Vector2.ZERO)
	check(king.rush == 0, "角獸王: 從車頭來要繞過馬車時先不衝")
	# 沙漏: 真的撿起來用, 預告和衝到一半都停下, 這段時間不衝, 過了又會衝
	for stage in [0, Enemies.WINDUP, Enemies.RUSH]:
		s = rush_sim()
		king = add(s, D.BOSS, s.hero + Vector2(150, 0))
		king.cd = 0.0
		if stage > 0:
			until_rush(s, king, stage)
		Pickups.use(s, "沙漏")
		var charged := king.rush > 0
		t = 0.0
		while t < D.FREEZE_TIME - 0.1:
			s.hero_hp = s.hero_max
			s.hero = king.pos + Vector2(150, 0)
			s.step(1.0 / 60.0, Vector2.ZERO)
			charged = charged or king.rush > 0
			t += 1.0 / 60.0
		check(not charged, "角獸王: 沙漏的時間裡不會衝 (用的時候在第 %d 段)" % stage)
		until_rush(s, king, Enemies.WINDUP)
		check(king.rush == Enemies.WINDUP, "角獸王: 沙漏過了又會衝")
	king.freeze = 1.0
	from = king.pos
	var left := king.rush_t
	s.step(0.5, Vector2.ZERO)
	check(king.rush == Enemies.WINDUP and king.rush_t == left and king.pos == from, "角獸王: 被定住時預告也停著")
	# 血剩一半: 預告變短, 連衝兩次, 每次重新瞄準
	s = rush_sim()
	king = add(s, D.BOSS, s.hero + Vector2(150, 0))
	king.hp = king.max_hp / 2.0
	king.cd = 0.0
	var starts: Array[float] = []
	var warns: Array[float] = []
	var dirs: Array[Vector2] = []
	var was := 0
	for i in 330:  # 5.5 秒: 還沒到下一輪
		s.hero_hp = s.hero_max
		s.step(1.0 / 60.0, Vector2.ZERO)
		if king.rush == Enemies.WINDUP and was != Enemies.WINDUP:
			starts.append(i / 60.0)
			warns.append(king.rush_warn)
			dirs.append(king.rush_dir)
			s.hero = king.pos + (Vector2(-150, 0) if starts.size() == 1 else Vector2(0, 150))
		if king.rush == Enemies.RUSH:
			s.hero = king.pos + Vector2(0, 150)
		was = king.rush
	check(starts.size() == 2 and warns == [D.RUSH_WARN_HALF, D.RUSH_WARN_HALF], "角獸王: 血剩一半後預告 %.1f 秒、連衝兩次 (衝了 %d 次)" % [D.RUSH_WARN_HALF, starts.size()])
	check(dirs.size() == 2 and dirs[0].x < -0.9 and dirs[1].y > 0.9, "角獸王: 第二次重新瞄準 (%s)" % str(dirs))
	# 多人: 路上的每個人都撞得到, 瞄準照追人的規則 (最近的那位)
	s = rush_sim()
	s.add_mates(1)
	s.weapons = {}
	s.mates[0].weapons = {}
	s.mates[0].hero = s.hero + Vector2(-100, 0)
	king = add(s, D.BOSS, s.hero + Vector2(120, 0))
	king.cd = 0.0
	hp = s.hero_hp
	var mate_hp: float = s.mates[0].hero_hp
	until_rush(s, king, Enemies.RUSH)
	until_rush(s, king, 0)
	check(s.hero_hp < hp and is_equal_approx(s.mates[0].hero_hp, mate_hp - D.ENEMIES[D.BOSS].hit * (1.0 - s.mates[0].armor)), "多人: 角獸王瞄準 1P, 路上的 2P 也被撞到一下")
	s = rush_sim()
	s.add_mates(1)
	s.mates[0].weapons = {}
	s.mates[0].hero = s.hero + Vector2(500, 0)
	king = add(s, D.BOSS, s.mates[0].hero + Vector2(0, 150))
	king.cd = 0.0
	s.step(1.0 / 60.0, Vector2.ZERO)
	check(king.rush == Enemies.WINDUP and king.rush_dir.y < -0.9, "多人: 角獸王瞄準離牠最近的那位")


func check_records() -> void:
	var R := preload("res://logic/records.gd")
	var p := {}
	check(R.add(p, R.entry("獵人", D.MAP, "普通", 1, 3, 500, 10, false, "")) == 1, "第一筆戰績排第 1 名")
	check(R.add(p, R.entry("獵人", D.MAP, "普通", 1, 5, 100, 12, true, "")) == 1, "過關的排在沒過關的前面")
	check(R.add(p, R.entry("獵人", D.MAP, "普通", 1, 3, 900, 10, false, "")) == 2, "同樣撐 3 天, 殺比較多的在前")
	for i in 10:
		R.add(p, R.entry("獵人", D.MAP, "普通", 1, 4, i, 10, false, ""))
	check(p.records.size() == 10 and R.add(p, R.entry("獵人", D.MAP, "普通", 1, 1, 0, 1, false, "")) == 0, "只留 10 名, 擠不進去回 0")
	var bad := [{"hero": "不存在", "map": D.MAP, "difficulty": "普通"}, "壞掉", {"hero": "獵人", "map": D.MAP, "difficulty": "普通", "days": "3", "won": 1}]
	var kept := R.clean(bad)
	check(kept.size() == 1 and kept[0].days == 0 and kept[0].won == false and kept[0].party == 1, "存檔裡長得不對的戰績: 名字不存在的丟掉, 型別不對的欄位用預設")
# 設定「減少閃光」: 爆炸、砲彈落地不再照亮周圍 (view/night.gd)
# 多人時腳下的記號: 4 位玩家的形狀都不一樣 (分不清顏色也認得出來)
func check_feet() -> void:
	var Units := preload("res://view/units.gd")
	var sizes := Units.FEET_SHAPES.map(func(shape: Array) -> int: return shape.size())
	check(sizes.size() == 4 and sizes == [0, 4, 3, 4] and Units.FEET_SHAPES[1] != Units.FEET_SHAPES[3], "1P～4P 腳下的形狀都不一樣 (圓、菱形、三角、方形)")


# 出手前的預告圈、自爆蟲越近越亮、碎片的方向
func check_telegraphs() -> void:
	var Units := preload("res://view/units.gd")
	var Fx := preload("res://view/fx.gd")
	var ours: Array = Fx.MUZZLE.values() + [Fx.VENOM, Fx.FIRE, Fx.GOLD, Fx.ICE, Fx.HEAL, Fx.BLOOD, Color("ff6a72")] + preload("res://view/draw.gd").PLAYER_COLORS  # ff6a72: 血鐮的刀光
	var clash := ours.filter(func(c: Color) -> bool: return Vector3(c.r - Units.DANGER.r, c.g - Units.DANGER.g, c.b - Units.DANGER.b).length() < 0.25)
	check(clash.is_empty() and Units.DANGER_CORE.get_luminance() > Units.DANGER.get_luminance() + 0.3 and Units.DANGER_EDGE.get_luminance() < Units.DANGER.get_luminance() - 0.2, "怪的攻擊的顏色不撞自己的武器、塔和玩家的顏色, 深邊和亮芯明暗分得開 %s" % [clash])
	var Enemies := preload("res://logic/enemies.gd")
	var s := fresh()
	s.night = true
	add(s, "攻城蟲", s.beast + Vector2(-150, 0))
	var e: Sim.Enemy = s.enemies.back()
	var ks := [0.7, 0.3, -1.0].map(func(cd: float) -> float:
		e.cd = cd
		return Units.windup(s, e, s.beast))
	check(ks[0] == 0.0 and is_equal_approx(ks[1], 0.5) and ks[2] == 1.0, "攻城蟲出手前 0.6 秒圈才開始長, 等名額時停在滿的 %s" % [ks])
	e.pos = s.beast + Vector2(-D.SIEGE_RANGE - 10.0, 0)
	check(Units.windup(s, e, s.beast) == 0.0, "攻城蟲還沒走到丟得到的地方不畫圈")
	add(s, "深淵母巢", s.beast + Vector2(-500, 0))
	var boss: Sim.Enemy = s.enemies.back()
	boss.cd = 0.0
	check(Units.windup(s, boss, s.beast) == 1.0, "頭目多遠都有預告")
	var car: Rect2 = D.WAGON_BODY[s.wagon_lv]
	var side := s.beast + Vector2(car.position.x, car.get_center().y)
	var size: float = D.ENEMIES["自爆蟲"].size
	check(Units.fuse(s, side - Vector2(400, 0), s.beast, size) == 0.0 and is_equal_approx(Units.fuse(s, side - Vector2(size * 2.0 + 30.0, 0), s.beast, size), 1.0), "自爆蟲衝向戰車: 遠的不亮, 到會爆的地方最亮")
	s = fresh()
	add(s, "爬行者", s.hero + Vector2(50, 0), 1.0)
	Enemies.hurt(s, s.enemies[0], 99.0, s.hero)
	check(s.deaths[0][3].x > 0.0 and s.deaths[0][3].y == 0.0, "死亡事件帶著被打飛的方向")
	var fx := preload("res://view/fx.gd").new()
	seed(1)
	for i in 200:
		fx.die(Vector2.ZERO, "爬行者", false, true, Vector2(300, 0))
	var right := 0
	for i in fx.bit_alive:
		if fx.bit_vel[i].x > 0.0:
			right += 1
	check(fx.bit_alive == 200 and right > 150 and right < 190, "碎片大多往被打飛的方向噴, 數量不變 (200 片裡 %d 片)" % right)


# 特效用小零件隨機拼 (view/fx_art.gd): 每次長得不一樣, 但打得到的範圍一定要準
func check_effects() -> void:
	var Fx := preload("res://view/fx.gd")
	var Art := preload("res://view/fx_art.gd")
	var was: bool = Art.Sprites.on
	Art.Sprites.on = true
	seed(5)
	var fx := Fx.new()
	var empty := []
	for tag in ["火環", "寒霜", "血鐮", "隕石", "砲塔", "自爆蟲", "頭目", "落點", "震地錘", "旋風", "聖光", "修補塔", "治療者", "偷", "鐵殼", "爆囊", "冰碎", "毒地", "升級", "寶箱", "蓋塔", "猛獁", ""]:
		for big in ["", "+"]:
			fx.add_ring(Vector2.ZERO, 120.0, Color.ORANGE, 0.3, tag + big, 0.0)
			var b: Object = fx.rings[-1]
			if b.props.is_empty() or b.life <= 0.0 or b.life > 2.0:
				empty.append("%s%s (%d 個, %.2f 秒)" % [tag, big, b.props.size(), b.life])
	for tag in Art.Ult.JOLT:  # 最終形態: 每一招都有自己的招牌 (u_ 開頭的零件), 和平常的不一樣
		fx.add_ring(Vector2.ZERO, 150.0, Color.ORANGE, 0.3, tag + "+", 0.0)
		var b: Object = fx.rings[-1]
		if not b.props.any(func(p: Object) -> bool: return p.id.begins_with("u_")) or b.life > 2.0 or not Art.Ult.HUE.has(tag):
			empty.append("%s 的最終形態 (%.2f 秒)" % [tag, b.life])
	check(empty.is_empty(), "每種特效都有零件, 兩秒內結束 %s" % [empty])
	var bad := []
	for r in [110.0, 130.0, 210.0]:
		for tag in ["火環", "寒霜", "震地錘"]:
			fx.add_ring(Vector2.ZERO, r, Color.ORANGE, 0.3, tag, 0.0)
			var edge := 0.0
			var sides := {}
			for p: Object in fx.rings[-1].props:
				if p.id in ["flame", "ice", "rock"] and p.run == 0.0:
					edge = maxf(edge, p.at.length())
					if p.at.length() > r * 0.8:
						sides[int(fposmod(p.at.angle(), TAU) / (TAU / 6.0))] = true
			if edge > r or edge < r * 0.9 or sides.size() < 6:
				bad.append("%s %d: 最外 %.0f, %d/6 個方向" % [tag, r, edge, sides.size()])
	check(bad.is_empty(), "最外圈的零件落在真的打得到的範圍上, 每個方向都有 %s" % [bad])
	fx.jolt = 0.0
	fx.jolt_cd = 0.0
	fx.add_ring(Vector2.ZERO, 150.0, Color.ORANGE, 0.3, "火環", 0.0)
	var soft: float = fx.jolt
	fx.add_ring(Vector2.ZERO, 150.0, Color.ORANGE, 0.3, "火環+", 0.0)
	check(soft == 0.0 and fx.jolt > 0.0, "最終形態打下去畫面會震, 平常的不會")
	fx.jolt = 0.0
	fx.add_ring(Vector2.ZERO, 150.0, Color.ORANGE, 0.3, "寒霜+", 0.0)
	check(fx.jolt == 0.0, "兩次震動之間有間隔, 招多的時候不會一直晃")
	var Floor := preload("res://view/fx_ground.gd")
	fx.marks.clear()
	for tag: String in Floor.KINDS.keys() + Floor.PATCHES.keys():
		Floor.plant(fx, tag.trim_suffix("+"), tag.ends_with("+"), Vector2.ZERO, 130.0)
	check(fx.marks.size() > 10, "會裂的招在地上留下裂縫 (%d 處)" % fx.marks.size())
	for i in 200:
		Floor.plant(fx, "落點", false, Vector2.ZERO, 20.0)
	check(fx.marks.size() <= Floor.MOST, "地上的裂縫有上限 (%d)" % fx.marks.size())
	for i in 60:
		Floor.tick(fx, 0.1)
	check(fx.marks.is_empty(), "裂縫幾秒後自己合起來")
	check(Art.hop_at(200.0, 0.0) == 0.0 and Art.hop_at(200.0, 0.3) > 20.0 and Art.hop_at(200.0, Art.hop_time(200.0) + 0.01) == 0.0, "石塊飛起來、彈幾下會停在地上")
	var looks := {}
	var sizes := {}
	for i in 2:
		fx.add_ring(Vector2.ZERO, 150.0, Color.ORANGE, 0.3, "火環", 0.0)
		looks[str(fx.rings[-1].props.map(func(p: Object) -> Array: return [p.v, p.at.round()]))] = true
	for p: Object in fx.rings[-1].props:
		if p.id == "flame" and p.run == 0.0 and p.at.length() > 130.0:
			sizes[p.v % 4] = true
	check(looks.size() == 2 and sizes.size() >= 3, "同一招兩次長得不一樣, 一圈裡的火有大有小 (%d 種大小)" % sizes.size())
	for i in 400:
		fx.spill("hit", Vector2.ZERO)
	check(Art.thin_of(3) == 1.0 and Art.thin_of(12) < 1.0 and Art.thin_of(99) >= 0.6, "招越多, 特效越淡, 但不會看不見")
	fx.add_ring(Vector2.ZERO, 120.0, Color.ORANGE, 0.3, "寒霜", 0.0)
	var pale: float = fx.rings[-1].props.map(func(p: Object) -> float: return p.tint.a if p.id == "ice" else 0.0).max()
	fx.add_ring(Vector2.ZERO, 120.0, Color.ORANGE, 0.3, "寒霜+", 0.0)
	var bold: float = fx.rings[-1].props.map(func(p: Object) -> float: return p.tint.a if p.id == "ice" else 0.0).max()
	check(pale > 0.0 and pale < bold and bold < 0.6, "冰錐是半透明的, 小招比大招更淡 (%.2f／%.2f)" % [pale, bold])
	check(fx.loose.size() == Art.MAX_LOOSE, "打中的火花有上限 (%d)" % fx.loose.size())
	Art.Sprites.on = false
	fx.add_ring(Vector2.ZERO, 120.0, Color.ORANGE, 0.3, "火環", 0.0)
	check(fx.rings[-1].props.is_empty(), "素材圖關掉時照舊用程式畫")
	Art.Sprites.on = was


func check_calm() -> void:
	var Hud := preload("res://view/hud.gd")
	var waves := func(calm: bool) -> Array: return range(20).map(func(i: int) -> float: return Hud.wave(i * 0.13, 9.0, calm))
	check(waves.call(true).min() == waves.call(true).max() and waves.call(false).max() - waves.call(false).min() > 0.8, "減少閃光: 左上戰車血條和「戰車快撐不住了」固定亮度, 沒開時照常閃")
	var fx := preload("res://view/fx.gd").new()
	fx.add_ring(Vector2.ZERO, 60.0, Color.ORANGE, 0.5, "爆炸", 0.0)  # 砲塔的圈會晚一點才出現, 用一般的
	var host := Game.new()
	fx.host = host
	var Night := preload("res://view/night.gd")
	var lit: int = Night.flashes_of(fx).size()
	host.settings.calm = true
	check(lit == 1 and Night.flashes_of(fx).is_empty(), "減少閃光: 爆炸照常會亮 (%d 個), 開了就不亮" % lit)
	host.settings.calm = false
	var before: int = fx.bit_alive
	fx.add_shot(Vector2.ZERO, Vector2(100, 0), "箭塔")
	var sparks: int = fx.bit_alive - before
	fx.add_shot(Vector2.ZERO, Vector2(100, 0), "飛刀")
	var knife: int = fx.bit_alive - before - sparks
	host.settings.calm = true
	fx.add_shot(Vector2.ZERO, Vector2(100, 0), "箭塔")
	check(sparks == 3 and knife == 0 and fx.bit_alive == before + sparks, "塔開火時塔口有火光 (%d 點), 英雄的武器沒有, 減少閃光時也沒有" % sparks)
	var dusty := fresh()
	var puffs: int = fx.bit_alive
	fx.dust(dusty)
	dusty.hero += Vector2(fx.STEP_GAP * 0.5, 0)
	fx.dust(dusty)
	var half: int = fx.bit_alive - puffs
	dusty.hero += Vector2(fx.STEP_GAP, 0)
	fx.dust(dusty)
	var step: int = fx.bit_alive - puffs - half
	dusty.hero += Vector2(500, 0)
	fx.dust(dusty)
	var jump: int = fx.bit_alive - puffs - half - step
	check(half == 0 and step == 2 and jump == 0, "英雄走一步揚一小撮土, 沒走滿一步不揚, 一下跳很遠 (復活、傳送) 不揚 (%d, %d, %d)" % [half, step, jump])
	puffs = fx.bit_alive
	dusty.beast.x += fx.WHEEL_GAP + 1.0
	fx.dust(dusty)
	check(fx.bit_alive - puffs == 4, "戰車在走: 四個輪子後面各揚一撮土 (%d)" % (fx.bit_alive - puffs))
	host.free()


# 圖鑑的怪: 打倒夠多隻才看得到記載 (頭目 1 隻); 每隻怪都有一段
func check_lore() -> void:
	var Codex := preload("res://view/codex.gd")
	check(Codex.LORE.size() == D.ENEMIES.size(), "每隻怪都有一段記載 (%d / %d)" % [Codex.LORE.size(), D.ENEMIES.size()])
	var book := {"slain": {"爬行者": 19, "角獸王": 1}}
	check(Codex.entry(book, "slain", "爬行者", []).body.contains("再打倒 1 隻"), "爬行者打倒 19 隻: 還差 1 隻才解鎖記載")
	book.slain.爬行者 = 20
	check(Codex.entry(book, "slain", "爬行者", []).body.contains(Codex.LORE.爬行者), "打倒 20 隻: 看得到記載")
	check(Codex.entry(book, "slain", "角獸王", []).body.contains(Codex.LORE.角獸王), "頭目打倒 1 次就看得到記載")


# D-070 提議中: 王冠碎片決定路線最後是誰, 空王三段打法
func crown_tests() -> void:
	var book := func(names: Array, runs := 0) -> Dictionary:
		var slain := {}
		for n: String in names:
			slain[n] = 1
		return {"runs": runs, "codex": {"slain": slain}}
	check(Meta.route_boss({}) == D.BOSSES[0] and Meta.shards({}).is_empty() and not Meta.ended({}), "王冠: 新存檔沒有碎片, 先遇到第一隻頭目")
	check(Meta.route_boss(book.call([D.BOSSES[0], D.BOSSES[2]], 9)) == D.BOSSES[1], "王冠: 少哪一塊就遇到哪一隻, 不用等輪到")
	check(Meta.route_boss(book.call(D.BOSSES)) == D.LAST_BOSS and Meta.shards(book.call(D.BOSSES)).size() == 3, "王冠: 三塊集滿, 路線最後是空王")
	var after := range(4).map(func(r: int) -> String: return Meta.route_boss(book.call(D.BOSSES + [D.LAST_BOSS], r)))
	check(after == D.BOSSES + [D.LAST_BOSS], "王冠: 打倒空王以後四隻輪流")
	check(range(12).all(func(r: int) -> bool: return Meta.boss_kind({"runs": r}, 1) != D.LAST_BOSS), "王冠: 平常的頭目局不會遇到空王")
	var Enemies = load("res://logic/enemies.gd")
	var s := rush_sim()
	var king := add(s, D.LAST_BOSS, s.hero + Vector2(100, 0))
	king.cd = 0.0
	s.step(1.0 / 60.0, Vector2.ZERO)
	check(s.boss() == king and king.rush == Enemies.WINDUP and king.stage == 0, "空王第一段: 會衝撞")
	king.rush = 0
	king.hp = king.max_hp * 0.6
	s.step(1.0 / 60.0, Vector2.ZERO)
	check(king.stage == 1 and king.cd > 1.5, "空王第二段: 換打法先停一下, 不會馬上出手")
	king.cd = 0.0
	s.step(1.0 / 60.0, Vector2.ZERO)
	check(s.enemies.filter(func(x: Sim.Enemy) -> bool: return x.kind == "爬行者").size() == D.BROOD_COUNT and king.rush == 0, "空王第二段: 召一圈小怪, 不再衝撞")
	var tower := Sim.Tower.new()
	tower.kind = "箭塔"
	s.towers = [tower]
	king.hp = king.max_hp * 0.2
	s.step(1.0 / 60.0, Vector2.ZERO)
	king.cd = 0.0
	s.step(1.0 / 60.0, Vector2.ZERO)
	check(king.stage == 2 and s.bolts.size() == D.RING_BOLTS and tower.cd > D.LAST_DARK - 0.1, "空王第三段: 放一圈酸液, 熄掉一座塔")
	king.hp = king.max_hp
	s.step(1.0 / 60.0, Vector2.ZERO)
	check(king.stage == 2, "空王: 補血不會退回上一段")
	var Sheets := load("res://view/sprites.gd")
	var Units := load("res://view/units.gd")
	for kind: String in Sheets.BOSS_ACTS:
		for name: String in Sheets.BOSS_ACTS[kind]:
			var img: Dictionary = Sheets.BOSS_ACTS[kind][name]
			var size: Vector2 = load(Sheets.SHEETS[img.sheet]).get_size()
			check(size == Vector2(img.frame.x * img.frames, img.frame.y), "頭目動作: %s %s 的格子大小和圖一樣 (%s)" % [kind, name, size])
	king.rush = 0
	king.cd = D.RING_EVERY - 0.1
	var shown := [Units.acting(king, 0.3, true), Units.acting(king, 0.9, true), Units.acting(king, 0.0, true)]
	king.cd = 1.5
	check(shown == [0, 1, 2] and Units.acting(king, 0.0, true) == -1, "頭目動作: 蓄力、出手、走路各畫對的格子 (%s)" % [shown])


# 測試版 (logic/sandbox.gd): 直接擺成想看的樣子
func sandbox_tests() -> void:
	# 每一天的每個時段都到得了, 接著能照常玩下去
	for routed: bool in [false, true]:
		for day in range(1, D.NIGHTS_TO_WIN + 1):
			for time: String in Sandbox.TIMES:
				var s := Sim.new()
				s.reset(day)
				if routed:
					s.begin_route(D.MAPS.keys())
				s.add_mates(1)
				var p := Sandbox.blank()
				p.day = day
				p.time = time
				p.boss = "酸霧女王"
				Sandbox.usual(p)
				Sandbox.begin(s, p)
				var where := "測試版跳到第 %d 天%s%s" % [day, time, "（遠征）" if routed else ""]
				var got := Sandbox.read(s, p)
				check(got.day == day and got.time == (time if day > 1 or time != "天亮" else "白天"), "%s: 日期和時段對 (第 %d 天 %s)" % [where, got.day, got.time])
				check(got.weapons == p.weapons and got.passives == p.passives and got.level == p.level, "%s: 招式、被動、等級都照設定" % where)
				check(s.mates[0].weapons.size() == p.weapons.size() and s.mates[0].passives == p.passives, "%s: 2P 也一樣" % where)
				check((s.boss() != null) == (day == D.NIGHTS_TO_WIN and time == "夜晚"), "%s: 最後一晚才有頭目" % where)
				if routed:
					check(s.trail.size() == s.route[s.node].layer + 1 and s.trail[-1] == s.node, "%s: 走過的站連得起來 %s" % [where, s.trail])
					check(s.route[s.node].layer == day - (2 if time == "天亮" and day > 1 else 1), "%s: 在路線的第幾站對" % where)
					check(s.fork.is_empty() == (time != "天亮" or day == 1), "%s: 天亮才要選路" % where)
					if not s.fork.is_empty():
						s.go(0)
				for i in 40:
					s.step(0.05, Vector2.RIGHT)
				check(s.state == "play", "%s: 開始後兩秒還在玩" % where)
	# 讀回來再原樣套用: 什麼都不變
	var s := Sim.new()
	s.reset(3, {"堅韌": 2, "利爪": 1})
	Levelup.add_passive(s, "守護")
	Levelup.add_passive(s, "腳程")
	s.beast_hp = 300.0
	s.hero_hp = 50.0
	var keep := ["power", "haste", "hero_speed", "hero_max", "hero_hp", "beast_max", "beast_hp", "beast_armor", "slots", "magnet", "armor", "level", "xp", "day", "clock"]
	var before := keep.map(func(k: String) -> Variant: return s.get(k))
	var now := Sandbox.read(s, Sandbox.blank())
	Sandbox.change(s, now, now.duplicate(true))
	check(keep.all(func(k: String) -> bool: return absf(s.get(k) - before[keep.find(k)]) < 0.001), "測試版: 沒改東西就套用, 什麼都不變")
	# 改了再改回來: 回到原本的數值
	var more := now.duplicate(true)
	more.merge({"power": 300, "haste": 200, "speed": 150, "hp": 200, "wagon": 3, "wagon_hp": 500, "parts": ["鐵皮外殼"], "towers": "雷塔", "tower_lv": 3}, true)
	more.passives = {"力量": 5, "護甲": 2}
	Sandbox.change(s, now, more)
	check(is_equal_approx(s.power, (1.0 + 0.16 + 0.75) * 3.0), "測試版: 傷害 = (強化 + 被動) × 倍率 (%.2f)" % s.power)
	check(s.wagon_lv == 3 and s.towers.size() == s.slots and s.towers.all(func(t: Sim.Tower) -> bool: return t.kind == "雷塔" and t.lv == 3), "測試版: 戰車等級和塔照設定")
	check(is_equal_approx(s.beast_armor, D.WAGON_ARMOR * 3 + D.PART_PLATE) and s.passives == more.passives, "測試版: 車廂件和被動照設定")
	var back := now.duplicate(true)
	Sandbox.change(s, more, back)
	var off := keep.slice(0, 6).filter(func(k: String) -> bool: return k != "hero_hp" and absf(s.get(k) - before[keep.find(k)]) > 0.01)
	check(off.is_empty() and s.towers.size() <= s.slots and is_equal_approx(s.beast_armor, 0.0), "測試版: 改回來就回到原本的數值 (不對的: %s)" % [off])
	# 開關
	Sandbox.jump(s, 4, "夜晚")
	var clock := s.clock
	for i in 200:
		Sandbox.hold(s, {"hero": true, "wagon": true, "clock": true, "quiet": true}, 0.05)
		s.step(0.05, Vector2.ZERO)
	check(s.enemies.is_empty() and absf(s.clock - clock) < 0.01, "測試版: 不出怪、時間停住 (%d 隻, %.2f 秒)" % [s.enemies.size(), clock - s.clock])
	Sandbox.summon(s, "重甲", 50, true)
	check(s.enemies.size() == 50 and s.enemies.all(func(e: Sim.Enemy) -> bool: return e.elite), "測試版: 叫出 50 隻精英")
	s.weapons = {}
	s.towers.clear()
	for i in 400:
		Sandbox.hold(s, {"hero": true, "wagon": true, "quiet": true}, 0.05)
		s.step(0.05, Vector2.ZERO)
	check(s.state == "play" and s.down <= 0.0 and s.hero_hp == s.hero_max, "測試版: 不會死的時候站著被 50 隻精英打 20 秒都沒事")
	# 一直跳時段會走到過關, 有頭目也一樣
	s = Sim.new()
	s.reset(5, {}, true)
	for i in 40:
		Sandbox.skip(s)
	check(s.state == "won", "測試版: 一直跳時段會走到過關 (第 %d 天 %s)" % [s.day, s.state])
	# 走遠征時一直跳: 每過一天路線也往前一站, 最後在頭目那一站
	s = Sim.new()
	s.reset(8)
	s.begin_route(D.MAPS.keys())
	for i in 40:
		Sandbox.skip(s)
		if s.state == "play" and s.fork.is_empty():
			check(s.route[s.node].layer == s.day - 1, "測試版: 遠征跳時段, 第 %d 天在第 %d 站" % [s.day, s.route[s.node].layer + 1])
	check(s.state == "won" and Route.is_boss(s.route, s.node), "測試版: 遠征一直跳會走到頭目過關")
	# 最後一晚換頭目、拿掉頭目
	s = Sim.new()
	s.reset(9)
	var last := Sandbox.blank()
	last.merge({"day": 5, "time": "夜晚", "boss": "角獸王", "towers": "混搭", "tower_lv": 2}, true)
	Sandbox.begin(s, last)
	for other: String in ["深淵母巢", "沒有", "空王"]:
		var is_now := Sandbox.read(s, last)
		var to := is_now.duplicate(true)
		to.boss = other
		Sandbox.change(s, is_now, to)
		var there := s.enemies.filter(func(e: Sim.Enemy) -> bool: return Enemies.is_boss(e.kind)).map(func(e: Sim.Enemy) -> String: return e.kind)
		check(there == ([] if other == "沒有" else [other]) and Sandbox.read(s, last).boss == other, "測試版: 最後一晚頭目換成%s (場上 %s)" % [other, there])
	# 打到一半的樣子拿去重開: 塔、戰車等級一樣; 王城的工坊升過級也選得到 Lv1
	var copy := Sandbox.clean(Sandbox.read(s, last))
	var again := Sim.new()
	again.reset(10)
	Meta.wagon(again, 4)
	Sandbox.begin(again, copy)
	check(again.wagon_lv == 0 and Sandbox.read(again, copy).built == copy.built and copy.built.size() == s.slots, "測試版: 照打到一半的樣子重開, 塔和戰車等級一樣")
	again.reset(11)
	Meta.wagon(again, 4)
	Sandbox.begin(again, Sandbox.blank())
	check(again.wagon_lv == 4, "測試版: 沒指定戰車等級就照王城的")
	# 合體、壞掉的設定
	var p := Sandbox.blank()
	for w: String in D.WEAPONS:
		p.weapons[w] = Sandbox.EVOLVED_LV
	Sandbox.fuse_all(p)
	s.reset(6)
	Sandbox.begin(s, p)
	check(s.weapons.size() == D.WEAPONS.size() and s.evolved.size() == D.WEAPONS.size() and s.fused.size() == D.WEAPONS.size() / 2, "測試版: 全部進化再兩兩合體")
	check(Sandbox.clean(p) == p, "測試版: 好的設定存檔再讀一樣")
	check(Sandbox.clean({"hero": 3, "map": "沒有這張", "day": 99, "weapons": {"飛刀": 99, "沒有": 1}, "passives": [], "power": -5, "fused": {"飛刀": "落雷"}, "parts": "x", "players": 9}) == Sandbox.clean({"day": 5, "weapons": {"飛刀": 6}, "power": 25, "players": 2}), "測試版: 壞掉的設定拉回能用的")
	check(Sandbox.clean(null) == Sandbox.blank(), "測試版: 讀不到設定就用預設")
	s.reset(7, {}, false, 0, [], "工兵")
	Sandbox.begin(s, Sandbox.blank())
	check(s.weapons == {"十字弩": 1} and s.passives == {"築塔": 1}, "測試版: 沒指定招式就照英雄原本的")


# 招式展示場 (logic/showcase.gd): 每把武器輪流打木樁
func showcase_tests() -> void:
	for night: bool in [false, true]:
		var s := Sim.new()
		s.reset(1, {"利爪": 5}, true)
		var show := Showcase.new(s, Showcase.clean({"levels": [1, 5, 6], "secs": 5, "night": night}))
		var count := show.posts.size()
		var at := s.beast
		check(count >= 12, "展示場: 木樁夠多 (%d 根)" % count)
		var seen := {}
		var lazy := []
		for i in 5000:
			var key := "%s%d" % [show.weapon(), show.lv]
			if seen.size() == D.WEAPONS.size() * 3 and not key in seen.keys().slice(1):  # 看完一輪, 回到第一把
				break
			show.hold(0.05)
			s.step(0.05, Vector2.ZERO)
			seen[key] = maxf(seen.get(key, 0.0), show.damage())
			s.clear_events()
		for key: String in seen:
			if seen[key] <= 0.0:
				lazy.append(key)
		check(seen.size() == D.WEAPONS.size() * 3 and lazy.is_empty(), "展示場: 每把武器 1 級、5 級、進化都輪到、都打得到木樁 (輪到 %d 種, 沒打到的 %s)" % [seen.size(), lazy])
		check(show.weapon() == D.WEAPONS.keys()[0] and show.lv == 1, "展示場: 看完一輪從頭再來")
		check(s.enemies.size() == count and s.kills == 0 and s.level == 1 and s.state == "play" and s.night == night and s.beast == at, "展示場: 木樁打不死、不升級、戰車不走、時間停住 (%s)" % ("夜晚" if night else "白天"))
	# 王城的戰車升到最高也一樣: 站的地方不在車裡, 木樁不會少
	var counts := []
	for wagon in D.WAGON_SLOTS.size():
		var big := Sim.new()
		big.reset(3)
		big.wagon_lv = wagon
		var there := Showcase.new(big, Showcase.clean({"night": true}))
		var stood := big.hero
		for i in 20:
			there.hold(0.05)
			big.step(0.05, Vector2.ZERO)
		counts.append(there.posts.size())
		check(big.hero == stood and big.night, "展示場: 戰車 Lv%d 時英雄站得好好的" % (wagon + 1))
	check(counts.min() == counts.max(), "展示場: 戰車幾級木樁都一樣多 (%s)" % [counts])
	# 停在一把、手動換、被打飛會站回來
	var s := Sim.new()
	s.reset(2)
	var show := Showcase.new(s, Showcase.clean(null), "火環")
	check(show.weapon() == "火環" and s.weapons == {"火環": 5}, "展示場: 可以從某一把開始")
	show.paused = true
	var far := 0.0
	for i in 200:
		show.hold(0.05)
		s.step(0.05, Vector2.ZERO)
		for e: Sim.Enemy in show.posts:
			far = maxf(far, e.pos.distance_to(show.posts[e]))
	check(show.weapon() == "火環" and far > 5.0, "展示場: 停住就一直是這一把, 木樁會被打飛 (%.0f)" % far)
	s.weapons = {}
	for i in 40:
		show.hold(0.05)
		s.step(0.05, Vector2.ZERO)
	check(show.posts.keys().all(func(e: Sim.Enemy) -> bool: return e.pos == show.posts[e]), "展示場: 打飛的木樁自己站回原位")
	show.turn(-1)
	check(show.weapon() == "落雷" and show.t == 0.0, "展示場: 換上一把")
	show.wear(0, 99)
	show.turn(-1)
	check(show.weapon() == D.WEAPONS.keys()[-1] and s.zones.is_empty(), "展示場: 第一把往前是最後一把")
	check(Showcase.clean({"levels": [6, "x", 1, 40], "secs": 7, "night": 3}) == {"levels": [1, 6], "secs": 5, "night": false} and Showcase.clean({"levels": []}) == Showcase.clean(null), "展示場: 壞掉的設定用預設")


# 1P、2P 各選各的英雄
func pick_tests() -> void:
	for one: String in D.HEROES:
		for two: String in D.HEROES:
			var s := Sim.new()
			s.reset(1, {"堅韌": 1}, false, 0, [], one)
			s.add_mates(1, [two])
			var alone := Sim.new()  # 2P 要和自己當 1P 時一樣
			alone.reset(1, {"堅韌": 1}, false, 0, [], two)
			var m: Dictionary = s.mates[0]
			check(s.hero_kind == one and m.hero_kind == two and is_equal_approx(m.hero_max, alone.hero_max) and is_equal_approx(m.hero_speed, alone.hero_speed) and m.weapons == alone.weapons and m.passives == alone.passives, "1P %s、2P %s: 各用各的血量、速度、起始武器" % [one, two])
	var p := Meta.clean({"bones": 150})
	check(Meta.mate_hero(p) == "鬥士" and Meta.has_mate(p, "鬥士") and not Meta.has_mate(p, "術士") and p.heroes.is_empty(), "2P 還沒選: 用排在 1P 後面那位, 不用解鎖")
	p.mate = "獵人"
	check(Meta.mate_hero(p) == "獵人", "2P 可以和 1P 選一樣的")
	p.mate = "術士"
	check(Meta.mate_hero(p) == "鬥士", "2P 選的還沒解鎖: 退回排在 1P 後面那位")
	Meta.unlock_hero(p, "術士")
	check(Meta.mate_hero(p) == "術士" and p.bones == 0, "解鎖過就能用")
	check(Meta.clean({"mate": 5}).get("mate", "沒有") == "沒有" and Meta.clean({"mate": "不存在"}).get("mate", "沒有") == "沒有" and Meta.clean({"mate": "工兵"}).mate == "工兵", "存檔裡 2P 的英雄長得不對就丟掉")


func check_english() -> void:
	var Lang := preload("res://view/lang.gd")
	var EN := preload("res://view/en.gd")
	var tr := TranslationServer.translate
	Lang.use(true)
	check(tr.call("暫停") == "Paused", "英文版: 整句查表")
	check(tr.call("第 3 晚") == "Night 3", "英文版: 樣板填回數字")
	check(tr.call("撐過 1 天") == "Days survived: 1", "英文版: 撐過 1 天不會寫成 1 days")
	check(tr.call("飛刀 進化成 千刃") == "Knives evolved into Thousand Blades", "英文版: 樣板裡的名字也翻")
	check(tr.call("倒在第 3 晚，離過關還差 2 晚") == "Fell on night 3, 2 nights short of victory", "英文版: 樣板可以換順序")
	check(tr.call("出征 3 次") == "Set Out 3 次", "英文版: 查不到的詞留中文, 不會壞掉")
	check(tr.call("木頭或石頭不足，無法升級城牆") == "Not enough wood or stone to Level Up City Wall", "英文版: 兩個名字黏在一起也切得開")
	check(tr.call("傷害 +15%") == "Damage +15%" and tr.call("傷害 +12%%" % []) == "Damage +12%", "英文版: 百分比")
	check(tr.call("HP 20") == "HP 20", "英文版: 沒有中文的字不動")
	Lang.use(false)
	check(tr.call("暫停") == "暫停", "切回中文")
	var src := ""
	for dir in ["res://", "res://logic/", "res://view/"]:
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".gd") and f != "en.gd":
				src += FileAccess.get_file_as_string(dir + f)
	var stale: Array = EN.WORDS.keys().filter(func(k: String) -> bool: return not k.c_escape() in src)
	check(stale.is_empty(), "英文對照表的中文在程式裡都找得到 (改了中文要一起改對照表; 單詞只要出現在某句裡): %s" % str(stale.slice(0, 5)))


# 走到 kind 那種節點 (同一張地圖) 剛出發的樣子
func at_kind(kind: String, seed_value := 1) -> Sim:
	var s := fresh()
	s.rng.seed = seed_value
	s.begin_route([D.MAP])
	s.route[1].kind = kind
	s.npc_on = true
	s.dusk()
	s.dawn()
	s.go(0)
	ride_on(s)
	s.rest = 0.0
	return s


# 騎巨獸到下一站 (logic/trip.gd)
func ride_on(s: Sim) -> void:
	s.hurry = true
	for i in 600:
		if s.trip <= 0.0:
			return
		s.step(0.05, Vector2.ZERO)
	check(false, "去下一站的路上走不完")


# 從巨獸背上的每一邊都是推一下才跳下去, 不會一步掉到地上, 也不會下不去
func check_saddle() -> void:
	var held := 0
	for i in 20:  # 戰車在走的時候, 往後推也跳得下去 (人停在離邊不到一步的地方)
		var s := fresh()
		s.crystals = []
		s.woods = {}
		s.hero = s.beast + Vector2(Deck.SADDLE.position.x + 0.05 + i * 0.13, -58) - Deck.FEET
		for k in 60:
			s.ride = D.BEAST_PACE / 60.0
			s.beast.x += s.ride
			HeroRules.move(s, 1.0 / 60.0, Vector2.LEFT)
			if s.air > 0.0:
				break
		held += int(s.air <= 0.0)
	check(held == 0, "巨獸背上: 戰車在走時往後推也跳得下去 (%d 次下不去)" % held)
	for speed in [150.0, 210.0, 300.0]:
		var fell := 0
		var stuck := 0
		for dir in [Vector2.UP, Vector2.LEFT, Vector2.RIGHT]:
			for x in range(306, 424, 13):
				var s := fresh()
				s.crystals = []
				s.woods = {}
				s.hero = s.beast + Vector2(x, -58) - Deck.FEET
				var jumped := false
				for i in 180:
					var was := Deck.on_beast(s.hero + Deck.FEET - s.beast)
					s.hero = Deck.walk(s, dir * speed / 60.0)
					if was and not Deck.on_beast(s.hero + Deck.FEET - s.beast):
						fell += 1
					Deck.lean(s, dir, 1.0 / 60.0)
					if s.air > 0.0:
						jumped = true
						break
				stuck += int(not jumped)
		check(fell == 0 and stuck == 0, "巨獸背上: 往外推會跳下去 (速度 %d, 直接掉下去 %d 次, 下不去 %d 次)" % [speed, fell, stuck])


# 路上的細節 (D-090 提議中): 從哪裡都自己爬得上巨獸, 不瞬移; 按鍵走比較快; 重開清乾淨
func check_trip() -> void:
	var Trip := load("res://logic/trip.gd")
	for lv in [0, 2, D.WAGON_SLOTS.size() - 1]:
		var stuck := []
		for x in range(-520, 640, 90):
			for y in range(-330, 420, 75):
				var s := fresh()
				s.wagon_lv = lv
				s.hero = s.beast + Vector2(x, y)
				s.hero = Deck.settle(s, s.hero + Deck.FEET - s.beast) + s.beast - Deck.FEET
				var from := s.hero
				var up := false
				var leap := 0.0
				s.trip = 0.001
				while not up and s.trip < Trip.CLIMB_MOST:
					var was := s.hero
					s.trip += 1.0 / 30.0
					up = Trip.climb(s, 0, 1.0 / 30.0)
					leap = maxf(leap, was.distance_to(s.hero))
				if leap > 30.0 or not up:
					stuck.append((from - s.beast).round())
		check(stuck.is_empty(), "換地圖: 戰車 %d 級, 從哪裡都走得上巨獸 (卡住的: %s)" % [lv + 1, stuck.slice(0, 6)])
	var steps := []
	for fast in [false, true]:
		var s := fresh()
		s.begin_route([D.MAP])
		s.dusk()
		s.dawn()
		s.go(0)
		s.gems = []
		s.picks = []
		check(Terrain.dry == s.bend and s.resting() == "", "換地圖: 彎路上沒有湖, 路上不算整頓")
		s.hurry = fast
		var n := 0
		while s.trip > 0.0 and n < 2000:
			s.step(1.0 / 30.0, Vector2.ZERO)
			n += 1
		steps.append(n)
		s.trip = 1.0
		s.reset(1)
		check(s.trip == 0.0 and Terrain.dry == Vector2.INF, "換地圖: 重開一局都清掉")
	check(steps[1] < steps[0] * 0.7, "換地圖: 按鍵走得比較快 (%s)" % [steps])


# 只放一處神龕或破石像, 前方不再長別的; 英雄站遠一點
func odd_sim(kind: String, mates := 0) -> Sim:
	var s := fresh()
	s.npc_on = true
	if mates > 0:
		s.add_mates(mates)
		s.crystals = []
	s.spawn_cd = 1e9
	s.elite_done = true
	s.sites = [{"pos": s.beast + Vector2(300, 800), "kind": kind, "who": "", "t": 0.0, "state": "closed", "guarded": false, "boon": "傷害"}]
	s.site_next = 1e9
	s.weapons = {}
	return s


# 走 secs 秒, 1P 站在 at
func stand_at(s: Sim, at: Vector2, secs: float) -> void:
	for i in roundi(secs / 0.1):
		s.hero = at
		s.step(0.1, Vector2.ZERO)


# 路邊的神龕和破石像 (D-058 提議中, logic/npc.gd)
func shrine_tests() -> void:
	# 總數沒增加, 四種輪流, 位置避開水和路邊的樹, 同一個種子每次一樣
	var runs := []
	for again in 2:
		var s := fresh()
		s.npc_on = true
		var kinds := []
		var boons := []
		var wet := 0
		var close := 0
		var seen := {}
		while s.beast.x < D.SITE_GAP * 40.0:
			load("res://logic/npc.gd").sites(s, 0.0)
			for x in s.sites:
				if not seen.has(x.pos):
					seen[x.pos] = true
					kinds.append(x.kind)
					if x.kind == "神龕":
						boons.append(x.boon)
					if x.kind == "神龕" or x.kind == "破石像":
						wet += int(Terrain.wet(s, x.pos, D.SHRINE_REACH))
						close += int(absf(x.pos.y - s.beast.y) < D.ODD_SIDE)
			s.beast.x += 300.0
		runs.append([kinds, boons])
		var gaps := floori((s.beast.x - 300.0 + D.SITE_AHEAD - D.SITE_FIRST) / D.SITE_GAP) + 1
		check(absi(kinds.size() - gaps) <= 1, "神龕和破石像不增加野外的總數 (%d 處, 照間隔算 %d 處)" % [kinds.size(), gaps])
		check(kinds.slice(0, 5) == ["破屋", "牢籠", "神龕", "破石像", "破屋"], "破屋、牢籠、神龕、破石像輪流 %s" % [kinds.slice(0, 5)])
		check(wet == 0 and close == 0, "神龕和破石像的圈不在水裡、離路夠遠 (水裡 %d, 太近 %d)" % [wet, close])
		check(D.SHRINE_BOONS.keys().all(func(k: String) -> bool: return boons.has(k) or boons.size() < 12) and boons.any(func(k: String) -> bool: return k != boons[0]), "神龕的加成有好幾種 %s" % [boons])
	check(runs[0] == runs[1], "神龕的加成由種子決定")

	# 站滿才給, 走開歸零, 只給一次
	var s := odd_sim("神龕")
	var at: Vector2 = s.sites[0].pos
	var far := at + Vector2(-500, 0)
	stand_at(s, at, D.SHRINE_TIME - 0.3)
	check(s.power == 1.0 and s.sites[0].t > 2.0, "神龕: 還沒站滿不給")
	stand_at(s, far, 0.1)
	check(s.sites[0].t == 0.0, "神龕: 走開就歸零")
	stand_at(s, at, D.SHRINE_TIME - 0.3)
	check(s.power == 1.0, "神龕: 回來要從頭站")
	stand_at(s, at, 0.5)
	check(is_equal_approx(s.power, 1.0 + D.SHRINE_BOONS["傷害"].step) and s.sites[0].state == "done", "神龕: 站滿 3 秒拿到傷害")
	stand_at(s, far, 1.0)
	stand_at(s, at, D.SHRINE_TIME * 2.0)
	check(is_equal_approx(s.power, 1.0 + D.SHRINE_BOONS["傷害"].step), "神龕: 只給一次")
	check(s.sites[0].pos == at and s.riders.is_empty() and s.picks.is_empty(), "神龕: 用過留在原地, 不跳選單")
	s.down = 100.0
	s.sites[0].merge({"state": "closed", "t": 0.0}, true)
	stand_at(s, at, D.SHRINE_TIME * 2.0)
	check(s.sites[0].t == 0.0, "神龕: 倒下的人不算站在圈裡")
	s.reset(1234)
	check(s.sites.is_empty() and s.power == 1.0, "重開一局: 神龕和加成都清掉")

	# 每一種全隊都有 (隊友站也算, 倒下的人也拿得到); 戰車只加一次
	for boon: String in D.SHRINE_BOONS:
		s = odd_sim("神龕", 2)
		s.sites[0].boon = boon
		s.beast_hp = s.beast_max - 200.0
		s.mates[1].down = 100.0
		var key: String = {"傷害": "power", "速度": "hero_speed", "回血": "regen", "磁力": "magnet", "戰車": ""}[boon]
		var was := [s.beast_max, s.beast_hp] if key == "" else [s.get(key), s.mates[0][key], s.mates[1][key]]
		for i in 32:
			s.hero = s.beast + Vector2(0, 140)
			s.mates[0].hero = s.sites[0].pos
			s.step(0.1, Vector2.ZERO)
		var step: float = D.SHRINE_BOONS[boon].step
		var want: Array
		if boon == "戰車":
			want = [was[0] + step, was[1] + step + D.SHRINE_BOONS[boon].repair]
		else:
			want = was.map(func(v: float) -> float: return v * (1.0 + step) if boon == "速度" else v + step)
		var now := [s.beast_max, s.beast_hp] if key == "" else [s.get(key), s.mates[0][key], s.mates[1][key]]
		check(range(want.size()).all(func(i: int) -> bool: return is_equal_approx(now[i], want[i])), "神龕〈%s〉: 全隊都拿到一次 (%s, 應該 %s)" % [boon, now, want])
		check(str(D.SHRINE_BOONS[boon].note).contains(str(roundi(step * 100.0)) + "%" if boon in ["傷害", "速度"] else str(step).trim_suffix(".0")), "神龕〈%s〉寫的數字和給的一樣" % boon)

	# 破石像: 碰到才醒, 精英先死不掉寶箱, 全部打完掉一個
	s = odd_sim("破石像")
	at = s.sites[0].pos
	stand_at(s, at + Vector2(D.STATUE_REACH + 20.0, 0), 1.0)
	check(s.enemies.is_empty(), "破石像: 沒碰到不會醒")
	stand_at(s, at, 0.1)
	var foes: Array = s.sites[0].foes.duplicate()
	check(foes.size() == 1 + D.STATUE_BASE + s.day and foes.filter(func(e: Sim.Enemy) -> bool: return e.elite).size() == 1, "破石像: 醒來一隻精英加幾隻")
	stand_at(s, at, 0.1)
	check(s.enemies.size() == foes.size(), "破石像: 只叫醒一次")
	for e: Sim.Enemy in foes:
		check(s.chests.is_empty(), "破石像: 沒打完 (精英先死) 不掉寶箱")
		s.hurt(e, 1e6)
		stand_at(s, far, 0.1)
	check(s.chests.size() == 1 and s.sites[0].state == "done", "破石像: 打完剛好一個寶箱 (%d)" % s.chests.size())
	stand_at(s, far, 1.0)
	check(s.chests.size() == 1, "破石像: 寶箱只掉一次")
	s.add_elite("重甲", s.hero + Vector2(300, 0))
	s.hurt(s.enemies.back(), 1e6)
	check(s.chests.size() == 2, "一般的精英照常掉寶箱")

	# 戰車走遠: 畫面外的收掉, 沒有寶箱; 畫面裡的變回普通的怪, 不會憑空不見
	s = odd_sim("破石像")
	stand_at(s, at, 0.1)
	s.beast.x = at.x + 1600.0
	stand_at(s, s.beast + Vector2(0, 140), 0.1)
	check(s.sites.is_empty() and s.enemies.is_empty() and s.chests.is_empty(), "破石像: 戰車走遠、沒打完就收掉")
	s = odd_sim("破石像")
	stand_at(s, at, 0.1)
	s.beast.x = at.x + 1600.0
	stand_at(s, at, 0.1)
	check(s.sites.is_empty() and s.enemies.size() == foes.size(), "破石像: 正在玩家眼前的怪不會憑空消失")
	for e: Sim.Enemy in s.enemies.duplicate():
		s.hurt(e, 1e6)
	check(s.chests.size() == 1, "破石像: 收掉之後再打倒精英, 還是只有一個寶箱")

	# 天亮帶走小怪: 打倒精英照樣有寶箱, 不會卡住
	s = odd_sim("破石像")
	stand_at(s, at, 0.1)
	s.dusk()
	s.hero = at + Vector2(-3000, 0)
	s.dawn()
	check(s.enemies.size() == 1 and s.enemies[0].elite, "天亮只留下石像的精英")
	s.hurt(s.enemies[0], 1e6)
	stand_at(s, s.hero, 0.1)
	check(s.chests.size() == 1 and s.sites[0].state == "done", "破石像: 天亮後打倒精英照樣掉寶箱, 不會卡住")

	# 換到下一站、重開: 不留東西
	s = at_kind("森林")
	s.sites = [{"pos": s.beast + Vector2(300, 800), "kind": "破石像", "who": "", "t": 0.0, "state": "closed", "guarded": false},
		{"pos": s.beast + Vector2(900, 800), "kind": "神龕", "who": "", "t": 0.0, "state": "done", "guarded": false, "boon": "傷害"}]
	s.site_next = 1e9
	stand_at(s, s.sites[0].pos, 0.1)
	s.hero = s.beast + Vector2(0, -3000)
	s.dusk()
	s.dawn()
	s.go(0)
	check(s.sites.is_empty() and not s.enemies.any(func(e: Sim.Enemy) -> bool: return e.bound), "到了下一站: 神龕、石像和牠的怪留在上一站")
	s = odd_sim("破石像")
	stand_at(s, at, 0.1)
	s.reset(1234)
	check(s.sites.is_empty() and s.enemies.is_empty(), "重開一局: 石像的怪清掉")


# 節點的種類 (D-052 提議中): 選哪條路真的有差; 沒走路線時和原本一樣
func route_kind_tests() -> void:
	var grown := {}  # 種類 -> [路邊的樹, 石頭, 晶簇] 5 個種子加起來
	for kind: String in D.ROUTE_KINDS:
		var sum := [0, 0, 0]
		for seed_value in 5:
			var s := at_kind(kind, seed_value)
			for c in s.crystals:
				sum[["樹", "石", ""].find(c.get("kind", ""))] += 1
			var xs: Array = s.crystals.map(func(c: Dictionary) -> float: return c.pos.x)
			xs.sort()
			var gap := 0.0
			for i in range(1, xs.size()):
				gap = maxf(gap, xs[i] - xs[i - 1])
			if seed_value == 0:
				check(gap < 200.0 / D.ROUTE_KINDS[kind].get("crystals", 1.0) and xs[0] < s.beast.x and xs.back() > s.beast.x + 1400.0, "%s: 到了新的一站, 前後都長好了, 中間沒有空一段 (最大 %d)" % [kind, gap])
		grown[kind] = sum
	var plain: Array = grown[D.ROUTE_START]
	check(grown["森林"][0] > plain[0] * 1.6 and grown["森林"][1] == 0, "森林: 路邊的樹多, 沒有石頭 (%s, 平常 %s)" % [grown["森林"], plain])
	check(grown["山谷"][1] > plain[1] * 2.5 and grown["山谷"][0] == 0 and grown["山谷"][2] > plain[2] * 1.2, "山谷: 石頭和晶簇多, 路邊沒有樹 (%s, 平常 %s)" % [grown["山谷"], plain])
	# 砍一棵樹、敲一塊石頭、打一隻怪拿到多少
	var got := {}
	for kind: String in D.ROUTE_KINDS:
		var s := at_kind(kind)
		s.crystals = [{"pos": s.hero, "hp": 0.1, "kind": "樹"}, {"pos": s.hero, "hp": 0.1, "kind": "石"}]
		s.woods = {Vector2i(s.hero): s.hero}
		s.cut = {Vector2i(s.hero): 0.1}
		Gather.gather(s, 0.1)
		s.gems.clear()
		s.add_enemy("爬行者", s.hero + Vector2(500, 0))
		s.hurt(s.enemies.back(), 1e6)
		var day_xp := s.gems.size()
		s.dusk()
		s.gems.clear()
		s.add_enemy("爬行者", s.hero + Vector2(500, 0))
		s.hurt(s.enemies.back(), 1e6)
		got[kind] = [s.wood, s.stone, day_xp, s.gems.size()]
	plain = got[D.ROUTE_START]
	check(plain == [D.TREE_WOOD * 2, D.ROCK_STONE, D.ENEMIES["爬行者"].xp, D.ENEMIES["爬行者"].xp], "採集地: 一棵樹、一塊石頭、一隻怪給的和平常一樣 %s" % [plain])
	check(got["森林"] == [plain[0] + 2, plain[1], plain[2], plain[3]], "森林: 每棵樹 (路邊和林子裡的都算) 多給 1 個木頭 %s" % [got["森林"]])
	check(got["山谷"] == [plain[0], plain[1] + 1, plain[2], plain[3]], "山谷: 每塊石頭多給 1 個石頭 %s" % [got["山谷"]])
	check(got["獵場"] == [plain[0], plain[1], plain[2] + 1, plain[3]], "獵場: 白天每隻怪多掉 1 顆經驗, 晚上照平常 %s" % [got["獵場"]])
	# 怪和精英多不多、等著救的人和寶箱多不多: 站著不動走完一個白天
	var met := {}
	for kind: String in D.ROUTE_KINDS:
		var s := at_kind(kind)
		s.hero_max = 1e9
		s.hero_hp = 1e9
		var elites := 0
		var packs := 0
		var spots := {}
		while not s.night and s.clock > 1.0:
			var before := s.enemies.duplicate()
			s.step(0.1, Vector2.ZERO)
			s.beast_hp = s.beast_max
			for e in s.enemies:
				if not before.has(e) and e.elite:
					elites += 1
				elif not before.has(e) and not e.elite:
					packs += 1
			for site in s.sites:
				spots[site.pos.x] = true
			s.picks = []
			s.loot = []
		var houses := 0  # 站到第一間破屋前面救人, 多了幾個寶箱
		s = at_kind(kind)
		s.chests.clear()
		s.sites = []
		s.site_count = D.SITE_KINDS.find("破屋")
		s.site_next = s.beast.x + D.SITE_AHEAD - 1.0
		s.step(0.1, Vector2.ZERO)
		var home: Dictionary = s.sites[0]
		for i in 32:
			s.enemies.clear()
			s.hero = home.pos + Vector2(-50, 0) if home.state == "closed" else s.beast
			s.step(0.1, Vector2.ZERO)
			houses = maxi(houses, s.chests.size())
		met[kind] = [packs, elites, spots.size(), houses]
	plain = met[D.ROUTE_START]
	check(met["獵場"][0] > plain[0] * 1.4 and met["獵場"][1] == 2 and plain[1] == 1, "獵場: 怪比較多, 精英 2 隻 (%s, 平常 %s)" % [met["獵場"], plain])
	check(met["森林"][0] < plain[0] * 0.8 and met["山谷"][0] < plain[0] * 0.8, "森林、山谷: 怪比較少 (%s %s, 平常 %s)" % [met["森林"], met["山谷"], plain])
	check(met["遺跡"][2] >= plain[2] * 1.7 and met["遺跡"][3] == 1 and plain[3] == 0, "遺跡: 等著救的人多, 救出破屋裡的人多一個寶箱 (%s, 平常 %s)" % [met["遺跡"], plain])
	check(fresh().here().is_empty(), "沒走路線: 沒有種類, 都照平常")


# D-083 提議中: 紙地圖的排法 (view/route_map.gd)
func route_map_tests() -> void:
	var Map := preload("res://view/route_map.gd")
	var apart := true
	var inside := true
	var seen := true
	var crossed := 0
	for seed_value in 150:
		var r: Array = Route.make(seed_value, D.MAPS.keys())
		var made: Dictionary = Map.plan(r)
		for i in r.size():
			inside = inside and Map.FIELD.grow(1.0).has_point(made.at[i])
			for j in i:
				apart = apart and made.at[i].distance_to(made.at[j]) >= Map.BADGE * 2.0 + 2.0
		var keys: Array = made.roads.keys()
		for i in keys.size():
			seen = seen and made.roads[keys[i]].size() >= 4
			for j in i:
				crossed += int(Map.crosses(made.roads[keys[i]], made.roads[keys[j]], keys[i], keys[j], made.at))
	check(apart and inside, "紙地圖: 站都在紙上, 圓章不會疊在一起")
	check(seen and crossed == 0, "紙地圖: 每條路都看得到, 不會交叉 (交叉 %d 次)" % crossed)
	var r: Array = Route.make(7, D.MAPS.keys())
	check(Map.plan(r).at == Map.plan(r).at, "紙地圖: 同一張路線圖每次排出來一樣")


# 遠征路線 (D-050 提議中): 每張路線圖都走得通, 同一個種子每次一樣
func route_tests() -> void:
	var all_maps := D.MAPS.keys()
	var ok_shape := true
	var ok_reach := true
	var ok_cross := true
	var ok_differ := true
	var ok_fork := true
	var ok_repeat := true
	var ok_uneven := true
	var shapes := {}
	for seed_value in 300:
		var maps: Array = all_maps if seed_value % 2 == 0 else [D.MAP]
		var r := Route.make(seed_value, maps)
		var boss := r.size() - 1
		ok_shape = ok_shape and r[0].layer == 0 and r[0].map == D.MAP and r[0].kind == D.ROUTE_START and r[boss].kind == D.ROUTE_BOSS and r[boss].next.is_empty() and Route.is_boss(r, boss) and not Route.is_boss(r, 0)
		var into := {}
		var ways := {}
		for i in r.size():
			var n: Dictionary = r[i]
			ok_shape = ok_shape and maps.has(n.map) and (i == boss or D.ROUTE_KINDS.has(n.kind)) and (i == 0 or n.kind != D.ROUTE_START)
			if n.layer < D.ROUTE_LAYERS - 1:
				ok_fork = ok_fork and n.next.size() in [1, 2, 3] and (i > 0 or n.next.size() > 1)
				ok_fork = ok_fork and (n.next.size() > 1 or n.layer == D.ROUTE_LAYERS - 2 or r[n.next[0]].next.size() > 1)
				ways[n.next.size()] = true
			ok_reach = ok_reach and (i == boss or not n.next.is_empty())
			for t: int in n.next:
				into[t] = true
				ok_repeat = ok_repeat and r[t].kind != n.kind
				ok_shape = ok_shape and r[t].layer == n.layer + 1  # 只能往下一層走: 每條路都是 ROUTE_LAYERS 個節點再到頭目
			for j in i:
				var o: Dictionary = r[j]
				if o.layer != n.layer:
					continue
				ok_differ = ok_differ and o.kind != n.kind
				for a: int in o.next:  # o 在 n 左邊: o 去的不能在 n 去的右邊
					for b: int in n.next:
						ok_cross = ok_cross and r[a].slot <= r[b].slot
		ok_reach = ok_reach and into.size() == r.size() - 1  # 起點以外每個節點都有路進來
		ok_shape = ok_shape and r[boss].layer == D.ROUTE_LAYERS
		var same := true  # 左右翻過來是不是一樣
		for layer in D.ROUTE_LAYERS - 1:
			var row := r.filter(func(n: Dictionary) -> bool: return n.layer == layer).map(func(n: Dictionary) -> int: return n.next.size())
			var flip := row.duplicate()
			flip.reverse()
			same = same and row == flip
		ok_uneven = ok_uneven and ways.size() > 1 and not same
		shapes[str(r.map(func(n: Dictionary) -> Array: return n.next))] = true
	check(ok_shape, "路線圖: 起點是王國平原的採集地, 最後是頭目, 每一步都往下一層, 只用開放的地圖")
	check(ok_reach, "路線圖: 每個節點都走得到, 也都走得到頭目")
	check(ok_cross, "路線圖: 線不交叉")
	check(ok_differ, "路線圖: 同一層的節點種類都不一樣")
	check(ok_fork, "路線圖: 起點一定有得選, 只有一條路的站不會連著兩個")
	check(ok_uneven and shapes.size() > 20, "路線圖: 岔路不對稱, 每局長得不一樣 (300 局有 %d 種)" % shapes.size())
	check(ok_repeat, "路線圖: 不會連走兩站同一種")
	check(D.ROUTE_KINDS.size() > D.ROUTE_LAYERS, "路線圖: 種類夠排滿最上面那一層")
	check(Route.make(7, all_maps) == Route.make(7, all_maps) and Route.make(7, all_maps) != Route.make(8, all_maps), "路線圖: 同一個種子一樣, 不同種子不一樣")
	var r := Route.make(3, all_maps)
	check(Route.choices(r, 0) == r[0].next and Route.choices(r, r.size() - 1).is_empty() and Route.choices(r, 99).is_empty(), "路線圖: 問得到可以去哪, 頭目之後沒有了")
	check(Route.make(5, []).all(func(n: Dictionary) -> bool: return n.map == D.MAP), "路線圖: 沒給地圖時用預設的")
	# 接進遊戲: 天亮停下來選路, 選了換地圖
	var s := fresh()
	check(s.route.is_empty() and s.fork.is_empty(), "沒開遠征路線: 沒有路線圖")
	s.dusk()
	s.dawn()
	check(s.fork.is_empty() and not s.paused(), "沒開遠征路線: 天亮不用選路")
	s = fresh()
	s.begin_route(all_maps)
	check(s.route.size() > D.ROUTE_LAYERS and s.node == 0 and s.map == D.MAP and s.fork.is_empty(), "遠征路線: 從王國平原的起點出發, 第一天不用選")
	check(s.boss_run and Meta.boss_kind({"runs": 0}, 1) != Meta.boss_kind({"runs": 1}, 1), "遠征路線: 每局最後都有頭目, 每局換一隻")
	var seen := {}
	for night in D.NIGHTS_TO_WIN - 1:
		s.dusk()
		s.dawn()
		var want: Array = s.route[s.node].next
		check(s.fork == want and s.paused() and s.day == night + 2, "遠征路線: 第 %d 天天亮停下來選路" % (night + 2))
		var x0 := s.beast.x
		s.step(0.1, Vector2.ZERO)
		check(s.beast.x == x0, "遠征路線: 還沒選路時遊戲暫停")
		s.go(99)
		check(s.fork == want, "遠征路線: 亂選不算")
		s.mud.append(s.beast + Vector2(300, 300))
		s.vents.append(s.beast + Vector2(300, -300))
		s.cut[Vector2i(5, 5)] = 0.0
		s.woods[Vector2i(6, 6)] = Vector2(6, 6)
		var to: int = want[want.size() - 1]
		s.go(want.size() - 1)
		seen[s.map] = true
		check(s.node == to and s.map == s.route[to].map and s.fork.is_empty() and not s.paused(), "遠征路線: 選了就到那個節點, 地圖跟著換")
		var turned: float = s.road_to - s.was.y
		check(turned == (0.0 if want.size() < 2 else 200.0), "遠征路線: 兩條路時選下面那條, 路往下彎 (%s)" % turned)
		check(s.crystals.all(func(c: Dictionary) -> bool: return c.pos.x < s.bend.x or absf(c.pos.y - s.lane(c.pos.x)) >= 150.0 or c.has("kind")), "遠征路線: 彎過去的路上沒有晶簇擋著")
		var clock0 := s.clock
		var from := s.beast
		ride_on(s)
		check(s.beast.x > from.x + 2000.0 and is_equal_approx(s.beast.y, s.road_to) and s.clock == clock0, "遠征路線: 騎巨獸到下一站, 路上不扣時間")
		check(Deck.on_beast(s.hero + Deck.FEET - s.beast), "遠征路線: 英雄自己爬上巨獸, 到了還在上面")
		check(s.beast.x > s.bend.y and s.mud.all(func(m: Vector2) -> bool: return m.x > s.seam) and s.vents.all(func(m: Vector2) -> bool: return m.x > s.seam), "遠征路線: 上一站的泥沼、火裂縫不帶過來")
		check(s.crystals.all(func(c: Dictionary) -> bool: return not c.has("kind") or not Terrain.wet(s, c.pos)), "遠征路線: 換地圖後樹、石頭不泡在水裡")
		for i in 20:
			s.step(0.1, Vector2.ZERO)
	var two := Sim.new()
	two.reset(1)
	two.add_mates(1)
	two.mates[0].down = 3.0
	var lain: Vector2 = two.mates[0].hero
	var seats: Array[Vector2] = [Vector2(500, 700), Vector2(640, 700)]
	two.gather_at(seats)
	check(two.hero == seats[0] and two.mates[0].hero == lain, "扎營: 站著的人坐到營火旁, 倒下的人不動")
	check(Route.is_boss(s.route, s.node) and s.day == D.NIGHTS_TO_WIN, "遠征路線: 走完 %d 個節點到最後一晚" % D.ROUTE_LAYERS)
	s.dusk()
	s.dawn()
	check(s.state == "play" and s.boss() != null, "遠征路線: 頭目還活著天不會亮")
	s.enemies.clear()
	s.dawn()
	check(s.state == "won" and s.fork.is_empty(), "遠征路線: 打倒頭目就過關, 不再選路")
	shrine_tests()
	route_kind_tests()
	check(Meta.has_map({"wins": 0, "codex": {"slain": {D.BOSS: 1}}}, "黑潮沼澤") and not Meta.has_map({"wins": 0, "codex": {"slain": {"爬行者": 9}}}, "黑潮沼澤"), "打倒過頭目就解開別的地圖")
	check(Meta.has_route({"wins": 1}) and not Meta.has_route({"wins": 0}), "遠征路線: 過關一次 (開了別的地圖) 才能選")


# D-056 提議中: 備戰時全隊站進圖騰的圈加碼, 今晚更難, 天亮多寶箱
func bet_tests() -> void:
	var Bet = load("res://logic/bet.gd")
	var prep := func(day: int, mates: int) -> Sim:  # 剛開始備戰, 人都不在圈裡
		var s := fresh()
		s.weapons = {}
		s.day = day
		s.add_mates(mates)
		s.crystals = []
		s.clock = 0.0
		s.rest = D.DUSK_REST
		s.hero = s.beast + Vector2(40, 200)
		for m in s.mates:
			m.hero = s.hero
		return s
	var wait := func(s: Sim, secs: float) -> void:
		for i in roundi(secs * 10.0):
			s.step(0.1, Vector2.ZERO)

	var s: Sim = prep.call(1, 0)
	wait.call(s, 3.5)
	check(s.bet == 0 and s.bet_t == 0.0, "加碼: 沒站進圈不加")
	s.hero = Bet.spot(s) + Vector2(D.BET_REACH - 5.0, 0)
	wait.call(s, D.BET_TIME - 0.3)
	check(s.bet == 0 and s.bet_t > 0.0, "加碼: 沒站滿還不算")
	s.hero = Bet.spot(s) + Vector2(D.BET_REACH + 5.0, 0)
	wait.call(s, 0.1)
	check(s.bet_t == 0.0, "加碼: 走開計時歸零")
	s.hero = Bet.spot(s)
	wait.call(s, D.BET_TIME - 0.3)
	check(s.bet == 0, "加碼: 走開再回來要從頭站")
	wait.call(s, 0.5)
	check(s.bet == 1 and s.alert.contains("1"), "加碼: 站滿加一級並提示")
	s.rest = D.DUSK_REST
	wait.call(s, D.BET_TIME * 4.0)
	check(s.bet == D.BET_MAX and D.BET_MAX == 3, "加碼: 最多三級 (現在 %d)" % s.bet)
	check(D.BET_TIME * D.BET_MAX < D.DUSK_REST, "加碼: 一次備戰來得及加滿")
	s.reset(1)
	check(s.bet == 0 and s.bet_t == 0.0, "加碼: 重開一局清掉")

	# 白天、天亮整頓、最後一晚都沒有
	s = prep.call(1, 0)
	check(Bet.open(s), "加碼: 備戰時有圖騰")
	s.clock = 50.0
	check(not Bet.open(s), "加碼: 天亮的整頓沒有圖騰")
	s.rest = 0.0
	check(not Bet.open(s), "加碼: 白天沒有圖騰")
	s = prep.call(D.NIGHTS_TO_WIN, 0)
	s.hero = Bet.spot(s)
	wait.call(s, D.BET_TIME + 1.0)
	check(not Bet.open(s) and s.bet == 0, "加碼: 最後一晚沒有圖騰")

	# 多人: 少一個人不算, 倒下的不用等, 全倒不算
	s = prep.call(1, 3)
	s.hero = Bet.spot(s)
	s.mates[0].hero = Bet.spot(s) + Vector2(40, 0)
	s.mates[1].hero = Bet.spot(s) + Vector2(-40, 0)
	wait.call(s, D.BET_TIME + 0.5)
	check(s.bet == 0 and Bet.crowd(s) == [3, 4], "加碼: 四個人少一個不算")
	s.mates[2].down = 99.0
	wait.call(s, D.BET_TIME + 0.2)
	check(s.bet == 1, "加碼: 倒下的人不用等")
	s.down = 99.0
	for m in s.mates:
		m.down = 99.0
	wait.call(s, D.BET_TIME + 0.2)
	check(s.bet == 1 and s.bet_t == 0.0, "加碼: 大家都倒下不會自己加")

	# 圖騰的位置: 每一級戰車都在車尾外側, 圈不碰到車身; 不在河、湖裡
	var ok_side := true
	var ok_dry := true
	for lv in D.WAGON_BODY.size():
		for x in range(0, 24000, 170):
			s = fresh() if x == 0 else s
			s.wagon_lv = lv
			s.beast.x = x
			var at: Vector2 = Bet.spot(s)
			ok_side = ok_side and at.x + D.BET_REACH < s.beast.x + D.WAGON_BODY[lv].position.x
			ok_dry = ok_dry and not Terrain.wet(s, at, D.BET_REACH)
	check(ok_side and ok_dry, "加碼: 圖騰在車尾外側, 整個圈不碰車身、不在水裡")

	# 夜晚: 包圍的怪變多、每級多一隻精英; 天亮每級一個寶箱
	var siege := func(level: int) -> Sim:
		var n: Sim = prep.call(2, 0)
		n.bet = level
		n.dusk()
		n.clock = D.NIGHT_LEN * 0.6
		load("res://logic/enemies.gd").night_events(n)
		return n
	var elites := func(n: Sim) -> int:
		return n.enemies.filter(func(x: Sim.Enemy) -> bool: return x.elite).size()
	var ring := D.RING_BASE + D.RING_GROWTH * 2
	for level in D.BET_MAX + 1:
		s = siege.call(level)
		check(elites.call(s) == level and s.enemies.size() - level == ring + roundi(ring * D.BET_RING * level), "加碼 %d 級: 包圍 %d 隻, 其中精英 %d 隻" % [level, s.enemies.size(), elites.call(s)])
		s.chests.clear()
		s.dawn()
		check(s.chests.size() == level and s.bet == 0, "加碼 %d 級: 天亮掉 %d 個寶箱, 隔天重新算" % [level, s.chests.size()])
	# 沒加碼的晚上: 包圍只抽原本那幾次亂數 (方向一次、每隻怪一次), 整局的指紋另外由 tests/perf_golden.gd 看著
	var plain: Sim = prep.call(2, 0)
	plain.dusk()
	var twin := RandomNumberGenerator.new()
	twin.state = plain.rng.state
	plain.clock = D.NIGHT_LEN * 0.6
	load("res://logic/enemies.gd").night_events(plain)
	twin.randf()
	for i in ring:
		twin.randf_range(0.5, D.SPIT_EVERY)
	check(plain.rng.state == twin.state and plain.enemies.size() == ring, "加碼: 沒加碼的晚上怪數和亂數都和原本一樣")


# D-061 提議中: 備戰時全隊站到巨獸前面的綠圈, 馬上入夜, 剩下的秒數換成養分
func early_tests() -> void:
	var Early = load("res://logic/early.gd")
	var Bet = load("res://logic/bet.gd")
	var Deck = load("res://logic/deck.gd")
	var Alive = load("res://view/alive.gd")
	var prep := func(day: int, mates: int) -> Sim:  # 剛開始備戰, 人都不在圈裡
		var s := fresh()
		s.weapons = {}
		s.day = day
		s.add_mates(mates)
		s.crystals = []
		s.clock = 0.0
		s.rest = D.DUSK_REST
		s.hero = s.beast + Vector2(40, 200)
		for m in s.mates:
			m.hero = s.hero
		return s
	var wait := func(s: Sim, secs: float) -> void:
		for i in roundi(secs * 10.0):
			s.step(0.1, Vector2.ZERO)

	var s: Sim = prep.call(1, 0)
	wait.call(s, 4.0)
	check(not s.night and s.early_t == 0.0, "提早開打: 沒站進圈照常倒數")
	s.hero = Early.spot(s)
	wait.call(s, D.EARLY_TIME - 0.3)
	check(not s.night and s.early_t > 0.0, "提早開打: 沒站滿還不算")
	s.hero = Early.spot(s) + Vector2(D.BET_REACH + 5.0, 0)
	wait.call(s, 0.1)
	check(s.early_t == 0.0, "提早開打: 走開計時歸零")
	s.rest = 9.9
	s.stored = 5
	s.hero = Early.spot(s)
	wait.call(s, D.EARLY_TIME - 0.1)
	check(not s.night and s.bet == 0, "提早開打: 走開再回來要從頭站, 也不會變成加碼")
	wait.call(s, 0.2)
	var food := 7 * D.EARLY_FOOD
	check(s.night and s.rest == 0.0 and s.clock > D.NIGHT_LEN - 1.0 and s.stored == 5 + food and s.alert.contains(str(food)), "提早開打: 站滿馬上入夜, 剩 7 秒換 %d 養分 (拿到 %d)" % [food, s.stored - 5])
	wait.call(s, 4.0)
	check(s.stored == 5 + food and s.day == 1, "提早開打: 一晚只換一次")

	# 白天、天亮的整頓沒有; 加過碼再提早開打, 加的還在; 最後一晚頭目照樣出現
	s = prep.call(1, 0)
	s.clock = 50.0
	check(not Early.open(s), "提早開打: 天亮的整頓沒有")
	s.rest = 0.0
	check(not Early.open(s), "提早開打: 白天沒有")
	s = prep.call(D.NIGHTS_TO_WIN, 0)
	s.boss_run = true
	s.bet = 2
	s.hero = Early.spot(s)
	wait.call(s, D.EARLY_TIME + 0.2)
	check(s.night and s.bet == 2 and s.boss() != null, "提早開打: 加的碼還在, 最後一晚頭目照樣出現")

	# 多人: 少一個人不算, 倒下的不用等, 全倒不算
	s = prep.call(1, 3)
	s.hero = Early.spot(s)
	s.mates[0].hero = s.hero + Vector2(40, 0)
	s.mates[1].hero = s.hero + Vector2(-40, 0)
	wait.call(s, D.EARLY_TIME + 0.5)
	check(not s.night, "提早開打: 四個人少一個不算")
	s.mates[2].down = 99.0
	wait.call(s, D.EARLY_TIME + 0.2)
	check(s.night, "提早開打: 倒下的人不用等")
	s = prep.call(1, 1)
	s.down = 99.0
	s.mates[0].down = 99.0
	wait.call(s, D.EARLY_TIME + 0.2)
	check(not s.night, "提早開打: 大家都倒下不會自己開打")

	# 圈的位置: 不碰到加碼的圈、戰車、樓梯、拉車的巨獸 (畫面最多到 +620)、工事和營火; 不在河、湖裡
	var ok_apart := true
	var ok_dry := true
	for lv in D.WAGON_BODY.size():
		for x in range(0, 24000, 170):
			s = fresh() if x == 0 else s
			s.wagon_lv = lv
			s.beast.x = x
			var at: Vector2 = Early.spot(s) - s.beast
			ok_apart = ok_apart and at.x - D.BET_REACH > 620.0 and at.x - D.BET_REACH > D.WORKBENCH.x + D.WORK_REACH and at.x - D.BET_REACH > Deck.stairs(s).end.x
			ok_apart = ok_apart and (at + s.beast).distance_to(Bet.spot(s)) > D.BET_REACH * 2.0 and Alive.CAMP_X.all(func(c: float) -> bool: return c + Alive.CAMP.end.x < at.x - D.BET_REACH)
			ok_dry = ok_dry and not Terrain.wet(s, at + s.beast, D.BET_REACH)
	check(ok_apart and ok_dry, "提早開打: 圈和加碼、戰車、樓梯、工事、營火都不重疊, 不在水裡")


# D-060 提議中: 天亮三選一裝車廂件
func parts_tests() -> void:
	var Parts = load("res://logic/parts.gd")
	var dawn := func(on: bool, wood: int, stone: int) -> Sim:  # 第一晚剛天亮
		var s := fresh()
		s.weapons = {}
		s.crystals = []
		s.parts_on = on
		s.wood = wood
		s.stone = stone
		s.dusk()
		s.dawn()
		return s
	var with := func(names: Array, day := 2) -> Sim:  # 夜裡, 已經裝好 names
		var s := fresh()
		s.weapons = {}
		s.crystals = []
		s.day = day
		s.parts.assign(names)
		s.night = true
		s.clock = 60.0
		s.wave_cd = 99.0
		s.fill_cd = 99.0
		s.elite_done = true
		s.events_done.assign(["包圍", "衝鋒隊"])
		return s

	# 沒打開 (測試、機器人): 天亮不停、不抽亂數
	var s := fresh()
	s.wood = 60
	s.dusk()
	var before := s.rng.state
	s.dawn()
	check(s.shelf.is_empty() and not s.paused() and s.rng.state == before, "車廂件: 沒打開時天亮和原本一樣")

	# 天亮出三個不一樣的, 停下來等; 選了才扣錢、不會再出現
	s = dawn.call(true, 60, 60)
	check(s.shelf.size() == 3 and s.paused() and s.shelf.all(func(p: String) -> bool: return D.PARTS.has(p) and s.shelf.count(p) == 1), "車廂件: 天亮出三個不一樣的 %s" % [s.shelf])
	check(not Parts.fit(s, 3) and not Parts.fit(s, -1) and s.wood == 60, "車廂件: 亂選不算")
	for night in D.NIGHTS_TO_WIN - 1:  # 一路裝到最後一晚前: 每次都還有三個可以選
		if night > 0:
			s.wood = 60
			s.stone = 60
			s.dusk()
			s.dawn()
		check(s.shelf.size() == 3 and not s.shelf.any(func(p: String) -> bool: return s.parts.has(p)), "車廂件: 第 %d 天還有三個沒裝過的" % s.day)
		var part: String = s.shelf[1]
		var ok: bool = Parts.fit(s, 1)
		check(ok and s.parts[night] == part and s.shelf.is_empty() and not s.paused() and s.wood == 60 - D.PARTS[part].cost[0] and s.stone == 60 - D.PARTS[part].cost[1], "車廂件: 裝上%s, 扣木頭石頭" % part)
	s.dusk()
	s.dawn()
	check(s.state == "won" and s.shelf.is_empty(), "車廂件: 過關那個天亮不用選")
	s.reset(1)
	check(s.parts.is_empty() and s.shelf.is_empty() and not s.parts_on, "車廂件: 重開一局清掉")

	# 木頭石頭不夠: 全部都裝不起就不停; 只夠一部分時, 裝不起的不能選
	s = dawn.call(true, 0, 0)
	check(s.shelf.is_empty() and not s.paused() and s.alert.contains("不夠"), "車廂件: 一個都裝不起就不停下來")
	s.shelf.assign(["瞭望台", "藥草箱"])
	s.wood = 9
	check(not Parts.fit(s, 0) and s.parts.is_empty() and s.wood == 9 and Parts.fit(s, 1) and s.wood == 1, "車廂件: 木頭不夠的裝不上去")

	# 遠征路線: 先挑車廂件再選路, 兩個都選完才繼續
	s = fresh()
	s.parts_on = true
	s.begin_route([D.MAP])
	s.wood = 60
	s.stone = 60
	s.dusk()
	s.dawn()
	check(not s.shelf.is_empty() and not s.fork.is_empty(), "車廂件: 遠征路線天亮兩個都要選")
	Parts.fit(s, 0)
	check(s.paused(), "車廂件: 裝完還要選路")
	s.go(0)
	check(not s.paused() and s.parts.size() == 1, "車廂件: 選完路, 裝好的還在車上")

	# 六種的效果
	s = dawn.call(true, 60, 60)
	s.shelf.assign(["鐵皮外殼"])
	Parts.fit(s, 0)
	check(is_equal_approx(s.beast_armor, D.PART_PLATE), "鐵皮外殼: 戰車受到的傷害變少")

	s = with.call(["寒霧箱"])
	var near := add(s, "重甲", s.beast + Vector2(D.WAGON_BODY[0].end.x, 0) + Vector2(D.PART_MIST_REACH - 5.0, -60), 999.0)
	var far := add(s, "重甲", s.beast + Vector2(D.WAGON_BODY[0].end.x, 0) + Vector2(D.PART_MIST_REACH + 60.0, -60), 999.0)
	Parts.run(s, 0.1)
	check(near.slow > 0.0 and near.slow_mul == D.PART_MIST and far.slow <= 0.0 and not near.iced, "寒霧箱: 靠近車身的變慢, 遠的不會")
	for i in 20:
		near.slow -= 0.1
		Parts.run(s, 0.1)
	check(near.slow > 0.0, "寒霧箱: 待在旁邊一直是慢的")

	s = with.call(["尖刺護板"], 3)
	near = add(s, "重甲", s.beast + Vector2(D.WAGON_BODY[0].position.x - 20.0, 0), 999.0)
	far = add(s, "重甲", s.beast + Vector2(D.WAGON_BODY[0].position.x - 80.0, 0), 999.0)
	Parts.run(s, 0.1)
	check(is_equal_approx(near.hp, 999.0 - D.PART_SPIKE * 3) and far.hp == 999.0, "尖刺護板: 貼著車的扣血, 遠的不會")

	s = with.call(["瞭望台"])
	var arrow := Sim.Tower.new()
	arrow.kind = "箭塔"
	s.towers.append(arrow)
	near = add(s, "重甲", s.slot_pos(0) + Vector2(0, -D.TOWERS["箭塔"].reach - 10.0), 999.0)
	s.run_towers(0.1)
	check(near.hp < 999.0, "瞭望台: 本來打不到的打得到了")

	s = with.call(["藥草箱"])
	s.add_mates(1)
	s.hero = s.beast + Vector2(0, 160)
	s.mates[0].hero = s.beast + Vector2(0, -160)
	s.hero_hp = 10.0
	s.mates[0].hero_hp = 10.0
	Parts.run(s, 1.0)
	check(is_equal_approx(s.hero_hp, 10.0 + D.PART_HEAL) and is_equal_approx(s.mates[0].hero_hp, 10.0 + D.PART_HEAL), "藥草箱: 每位在車旁的都回血")
	s.hero = s.beast + Vector2(0, 400)
	Parts.run(s, 1.0)
	check(is_equal_approx(s.hero_hp, 10.0 + D.PART_HEAL), "藥草箱: 離開車旁不回")

	s = with.call(["磁鐵貨箱"])
	s.hero = s.beast + Vector2(0, 900)
	s.gems.assign([s.beast + Vector2(200, 0), s.beast + Vector2(D.PART_MAGNET + 50.0, 0), s.hero + Vector2(10, 0)])
	s.orbs.assign([s.beast + Vector2(-200, 0)])
	s.stored = 0
	s.xp = 0
	for i in 20:
		Parts.run(s, 0.1)
	check(s.gems.size() == 2 and s.xp == 1 and s.orbs.is_empty() and s.stored == 1, "磁鐵貨箱: 附近的經驗和養分上車, 太遠的不動")
	s.gems.assign([s.beast + Vector2(200, 0)])
	s.hero = s.beast + Vector2(190, 0)
	Parts.run(s, 0.1)
	check(s.gems[0] == s.beast + Vector2(200, 0), "磁鐵貨箱: 英雄正在吸的不搶")


# D-068 提議中: 剛出城有農田和房子, 越遠越少; 走路線時只有遺跡那一站有城池
func settled_tests() -> void:
	var Draw := load("res://view/draw.gd")
	var Sprites := load("res://view/sprites.gd")
	var count := func(from: int, to: int) -> int:
		return range(from, to).filter(func(cx: int) -> bool: return Draw.building_at(cx, 75.0) != Vector2.INF).size()
	Draw.style = ""
	check(count.call(3, 60) == 0 and count.call(-20, 1) > 10, "離王城遠的路旁沒有房子, 剛出城有")
	Draw.style = "遺跡"
	check(count.call(3, 60) > 35, "遺跡那一站, 再遠也有城池的廢墟")
	Draw.style = ""
	check(Draw.settled(0.0) == 1.0 and Draw.settled(Sprites.FARM_END) == 0.0 and Draw.settled(1000.0) > Draw.settled(3000.0), "越往外農田越少")
	var s := fresh()
	check(Draw.style_of(s) == "", "不走路線: 沒有城池")
	s.route = [{"layer": 0, "slot": 0, "map": s.map, "kind": "遺跡", "next": []}]
	s.node = 0
	check(Draw.style_of(s) == "遺跡", "走到遺跡那一站")
	for sheet: String in Sprites.FARM_HOUSES + Sprites.FARM_THINGS + Sprites.CITY_HOUSES + Sprites.CITY_WALLS:
		check(Sprites.LANDMARKS[Sprites.MIX_MAP].any(func(e: Dictionary) -> bool: return e.sheet == sheet), "農田、城池用的圖在地標裡找得到: " + sheet)
