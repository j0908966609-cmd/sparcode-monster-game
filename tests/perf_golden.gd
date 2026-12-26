extends RefCounted
# 效能優化的保險, tests/run_tests.gd 會跑。兩件事:
# 1. 幾種固定情境各跑固定步數, 把每一步的狀態 (每隻怪的位置、血量、亂數狀態……) 壓成一串指紋, 和 GOLDEN 比。
#    不一樣就代表改到了模擬結果 (怪的順序、亂數呼叫次數、浮點運算順序都算)。只想讓程式跑快一點的改動, 指紋不能變。
#    故意改玩法或數值時指紋一定會變: 確認是預期的之後, 把測試失敗訊息裡「現在」的那串貼回 GOLDEN 就好。
#    指紋在 Mac、Windows、Linux 都要一樣: 模擬和這裡轉角度都用 logic/trig.gd, 不要用 Vector2.from_angle() / .rotated() (各作業系統的 sinf/cosf 最後一個位元不一樣)。
# 2. queries_differ(): 加速過的查詢和原本的寫法直接比, 這個不受玩法和數值影響。

const Sim := preload("res://sim.gd")
const D := preload("res://data.gd")
const Bot := preload("res://tests/bot.gd")
const Enemies := preload("res://logic/enemies.gd")
const Weapons := preload("res://logic/weapons.gd")
const Trig := preload("res://logic/trig.gd")

const ALL_WEAPONS := {"飛刀": 5, "旋斧": 5, "落雷": 5, "火環": 5, "長矛": 5, "連鎖閃電": 5, "毒池": 5, "寒霜": 5, "迴旋鏢": 5, "血鐮": 5, "隕石": 5, "聖光": 5}
const KINDS := ["爬行者", "重甲", "衝鋒者", "吐酸者", "分裂者", "自爆蟲", "治療者", "飛蝠", "鑽地蟲", "攻城蟲", "角獸", "爬行者", "爬行者"]

# 每個情境: seed 種子; day/night/clock 從哪裡開始; fill 每 10 步把怪補到幾隻 (0 = 不補, 照遊戲自己生);
# weapons/evolved/power 英雄的武器和傷害倍率 (第 5 晚的怪血很厚, 倍率調高才看得到怪死掉那段); towers [塔種, 等級]…; mates 隊友人數; steps 跑幾步; dt 每步幾秒
const CASES := {
	"白天開局": {"seed": 11, "steps": 700, "dt": 0.05},
	"白天術士困難": {"seed": 12, "hero": "術士", "difficulty": "困難", "day": 3, "steps": 500, "dt": 0.05, "npc": true, "map": "黑潮沼澤",
		"towers": [["箭塔", 1], ["砲塔", 2]]},
	"入夜到天亮": {"seed": 13, "hero": "鬥士", "day": 2, "night": true, "clock": 12.0, "steps": 400, "dt": 0.05, "fill": 120,
		"weapons": {"旋斧": 3, "長矛": 2, "毒池": 2}, "towers": [["箭塔", 2], ["冰霜塔", 1], ["雷塔", 1], ["修補塔", 1]]},
	"第5晚全武器": {"seed": 14, "day": 5, "night": true, "steps": 260, "dt": 0.05, "fill": 300, "weapons": ALL_WEAPONS, "power": 12.0,
		"towers": [["箭塔", 1], ["砲塔", 1], ["冰霜塔", 1], ["雷塔", 1], ["修補塔", 1], ["毒霧塔", 1]]},
	"第5晚全進化": {"seed": 15, "day": 5, "night": true, "clock": 50.0, "steps": 220, "dt": 0.05, "fill": 300, "weapons": ALL_WEAPONS, "evolved": true, "power": 4.0, "threat": 2, "map": "黑潮沼澤",
		"towers": [["箭塔", 3], ["砲塔", 3], ["冰霜塔", 3], ["雷塔", 3], ["修補塔", 3], ["毒霧塔", 3]]},
	"四人第4晚": {"seed": 16, "day": 4, "night": true, "clock": 60.0, "steps": 220, "dt": 0.05, "fill": 260, "mates": 3, "difficulty": "惡夢", "power": 25.0,
		"weapons": {"飛刀": 4, "火環": 3, "寒霜": 3, "隕石": 2}, "towers": [["箭塔", 2], ["砲塔", 3], ["冰霜塔", 2], ["雷塔", 2]]},
	"四人白天": {"seed": 17, "day": 2, "steps": 400, "dt": 0.05, "mates": 3, "npc": true, "weapons": {"飛刀": 3, "血鐮": 2}},
	"母巢頭目": {"seed": 18, "day": 5, "night": true, "steps": 200, "dt": 1.0 / 60.0, "fill": 200, "boss": "深淵母巢", "threat": 1, "power": 8.0,
		"weapons": {"落雷": 5, "連鎖閃電": 4, "迴旋鏢": 3, "聖光": 3}, "towers": [["雷塔", 3], ["冰霜塔", 3], ["箭塔", 3]]},
	"角獸王頭目兩人": {"seed": 20, "day": 5, "night": true, "steps": 400, "dt": 0.05, "fill": 60, "boss": "角獸王", "mates": 1, "power": 6.0,
		"weapons": {"飛刀": 5, "火環": 4}, "towers": [["箭塔", 3], ["冰霜塔", 3]]},
	"女王頭目兩人": {"seed": 19, "day": 5, "night": true, "steps": 200, "dt": 1.0 / 60.0, "fill": 200, "boss": "酸霧女王", "mates": 1, "power": 6.0,
		"weapons": {"飛刀": 5, "毒池": 5, "隕石": 5}, "evolved": true, "towers": [["砲塔", 3], ["毒霧塔", 3]]},
}

# 還沒優化的程式 (PR #104 合併後的 main) 算出來的指紋
const GOLDEN := {
	"白天開局": "bcbbae534a2a89ce12b2189565009b41 12隻 殺18 Lv2",
	"白天術士困難": "195a6da40443c8bb72eb916cd377a850 36隻 殺10 Lv2",
	"入夜到天亮": "936c02a672464f41fec8847762ea4c0c 117隻 殺280 Lv12",
	"第5晚全武器": "99d6ca209ca704849478b94f88b310cd 279隻 殺601 Lv17",
	"第5晚全進化": "f2296ebc0d76d330ec0ed9b9fc1ae689 284隻 殺374 Lv13",
	"四人第4晚": "9837cb148b662ca9e12774fc5ec852e0 288隻 殺341 Lv13",
	"四人白天": "24839c7a240f0ffc85acf6abcc7b1b47 13隻 殺13 Lv2",
	"母巢頭目": "1ca0cf0ae71edb4677151b08740eeb3c 272隻 殺5 Lv1",
	"女王頭目兩人": "e492f2ff630b940d14eafcbd908eaccb 238隻 殺67 Lv5",
	"角獸王頭目兩人": "6883dffd024c24b0745f2c32ccb6a92a 252隻 殺40 Lv4",
}


static func build(c: Dictionary) -> Sim:
	var s := Sim.new()
	s.reset(c.seed, {}, false, c.get("threat", 0), [], c.get("hero", "獵人"), c.get("difficulty", "普通"))
	s.npc_on = c.get("npc", false)
	s.map = c.get("map", D.MAP)
	s.day = c.get("day", 1)
	if c.get("night", false):
		s.night = true
		s.clock = D.NIGHT_LEN
		s.wave_cd = 1.0
	s.clock = c.get("clock", s.clock)
	if c.has("fill"):  # 補怪的情境要跑滿步數, 巨獸不能先死
		s.beast_max = 1.0e7
		s.beast_hp = 0.9e7
	s.power = c.get("power", s.power)
	if c.has("weapons"):
		s.weapons = c.weapons.duplicate()
		if c.get("evolved", false):
			for w in s.weapons:
				s.evolved[w] = true
	if c.get("towers", []).size() > s.slots:
		s.wagon_lv = 4  # 塔多的情境要用大車
	var slot := 0
	for t in c.get("towers", []):
		var tower := Sim.Tower.new()
		tower.kind = t[0]
		tower.lv = t[1]
		tower.slot = slot
		slot += 1
		s.towers.append(tower)
	if c.get("mates", 0) > 0:
		s.add_mates(c.mates)
		var spare: Array = ALL_WEAPONS.keys()
		for p in s.mates.size():  # 隊友各帶幾把不一樣的武器
			for k in 3:
				s.mates[p].weapons[spare[(p * 3 + k + 2) % spare.size()]] = 2 + k
	if c.has("boss"):
		s.boss_run = true
		s.boss_kind = c.boss
		s.add_enemy(c.boss, s.beast + Vector2(260, -120))
	top_up(s, c, 0)
	return s


# 把怪補到 fill 隻 (位置和種類照步數算, 不用亂數)
static func top_up(s: Sim, c: Dictionary, step: int) -> void:
	var want: int = c.get("fill", 0)
	var i := 0
	while s.enemies.size() < want and i < want:
		var n := step * 7 + i
		var at := s.beast + Trig.from_angle(n * 2.399963) * (70.0 + fmod(n * 53.0, 520.0))
		s.add_enemy(KINDS[n % KINDS.size()], at)
		if n % 97 == 0:
			s.enemies.back().elite = true
		i += 1


# 跑一步 (機器人操作 1P, 隊友繞圈走; 開箱和升級都馬上選)
static func advance(s: Sim, c: Dictionary, bot: Bot, step: int) -> void:
	if step % 10 == 0:
		top_up(s, c, step)
	for p in s.mates.size():
		s.mate_moves[p] = Trig.from_angle(step * 0.02 + p * 2.0)
	s.step(c.dt, bot.move(s))
	if not s.loot.is_empty():
		s.take_loot()
	if not s.picks.is_empty():
		s.pick(bot.choose(s))
	for p in range(1, s.party()):
		if not s.offer(p).is_empty():
			s.pick(step % 3, p)


# 這一步的完整狀態, 塞進雜湊
static func feed(h: HashingContext, s: Sim) -> void:
	var f := PackedFloat64Array()
	var n := PackedInt64Array([s.rng.state, s.enemies.size(), s.kills, s.level, s.xp, s.stored, s.carried, s.day, int(s.night),
		s.gems.size(), s.orbs.size(), s.bolts.size(), s.zones.size(), s.chests.size(), s.pickups.size(), s.crystals.size(), s.towers.size(),
		s.shots.size(), s.hits.size(), s.pops.size(), s.bursts.size(), s.sounds.size(), s.loot_bones, s.rerolls, s.citizens, s.rescued.size()])
	f.append_array([s.clock, s.beast.x, s.beast_hp, s.hero.x, s.hero.y, s.hero_hp, s.hero_max, s.down, s.quake, s.hero_hit, s.vacuum, s.power, s.haste, s.wave_cd, s.spawn_cd, s.fill_cd])
	for e in s.enemies:
		f.append_array([e.pos.x, e.pos.y, e.hp, e.max_hp, e.kb.x, e.kb.y, e.cd, e.slow, e.slow_mul, e.freeze, e.flash, float(e.awake), float(e.elite), float(e.kind.hash())])
	for g in s.gems:
		f.append_array([g.x, g.y])
	for o in s.orbs:
		f.append_array([o.x, o.y])
	for b in s.bolts:
		f.append_array([b.pos.x, b.pos.y, b.vel.x, b.vel.y, b.t])
	for z in s.zones:
		f.append_array([z.pos.x, z.pos.y, z.r, z.t, z.dps, z.tick])
	for c in s.crystals:
		f.append_array([c.pos.x, c.pos.y, c.hp])
	for p in s.pickups:
		f.append_array([p.pos.x, p.pos.y, p.left, float(p.kind.hash())])
	for t in s.towers:
		f.append_array([t.cd, float(t.lv)])
	for shot in s.shots:
		f.append_array([shot[0].x, shot[0].y, shot[1].x, shot[1].y])
	for hit in s.hits:
		f.append_array([hit[0].x, hit[0].y, hit[1]])
	for w in s.weapons:
		f.append_array([float(w.hash()), float(s.weapons[w]), s.weapon_cd.get(w, 0.0)])
	for m in s.mates:
		f.append_array([m.hero.x, m.hero.y, m.hero_hp, m.down, m.power, float(m.carried)])
		for w in m.weapons:
			f.append_array([float(w.hash()), float(m.weapons[w]), m.weapon_cd.get(w, 0.0)])
	h.update(n.to_byte_array())
	h.update(f.to_byte_array())
	h.update(("|".join(s.sounds) + s.state + s.alert).to_utf8_buffer())


# 跑完一個情境, 回傳指紋 (每一步的狀態都算進去)
static func run(name: String) -> String:
	var c: Dictionary = CASES[name]
	var s := build(c)
	var bot := Bot.new()
	var h := HashingContext.new()
	h.start(HashingContext.HASH_MD5)
	for step in c.steps:
		advance(s, c, bot, step)
		feed(h, s)
		s.clear_events()
	return "%s %d隻 殺%d Lv%d" % [h.finish().hex_encode(), s.enemies.size(), s.kills, s.level]


# 指紋和 GOLDEN 不一樣的情境 (空 = 全部一樣)
static func mismatches() -> Array:
	var out: Array = []
	for name in CASES:
		var got := run(name)
		if got != GOLDEN.get(name, ""):
			out.append("\"%s\": 現在 \"%s\", 原本 \"%s\"" % [name, got, GOLDEN.get(name, "")])
	return out


# 加速過的兩個查詢, 和原本的寫法 (留在這裡當對照) 用亂數擺的怪比對。
# 一部分的怪擺在整數格點上, 故意製造「距離一樣」「數量一樣多」的情況。回傳不一樣的地方 (空 = 全部一樣)
static func queries_differ() -> Array:
	var out: Array = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for round in 60:
		var s := Sim.new()
		s.reset(100 + round)
		var lattice := round % 3 == 0
		for i in rng.randi_range(0, 120) if round % 12 else 300:
			var at := Vector2(rng.randf_range(-300, 300), rng.randf_range(-300, 300))
			Enemies.add(s, "爬行者", (at / 40.0).round() * 40.0 if lattice or i % 5 == 0 else at, true)
		# 滿級塔: 最近的幾隻
		for many in [1, 2, 3]:
			var from := Vector2(rng.randi_range(-3, 3) * 20.0, rng.randi_range(-3, 3) * 20.0)
			var far := rng.randf_range(60.0, 400.0)
			var want := s.enemies.filter(func(o: Sim.Enemy) -> bool: return o.pos.distance_to(from) < far)
			want.sort_custom(func(a: Sim.Enemy, b: Sim.Enemy) -> bool: return a.pos.distance_to(from) < b.pos.distance_to(from))
			want = want.slice(0, many)
			if Enemies.nearest_few(s, from, far, many) != want:
				out.append("nearest_few 第 %d 輪, 取 %d 隻" % [round, many])
		# 隕石: 怪最密集的地方, 連挑 3 次
		var reach: float = [76.0, 100.0, 130.0, 40.0][round % 4]
		var near: Array = s.enemies.filter(func(e: Sim.Enemy) -> bool: return e.pos.length() < 250.0)
		var crowd := Weapons.Crowd.new(near, reach)
		var picked: Array = []
		for i in 3:
			var best: Sim.Enemy = null
			var best_count := -1
			for e: Sim.Enemy in near:
				if picked.any(func(at: Vector2) -> bool: return at.distance_to(e.pos) < reach):
					continue
				var count := near.filter(func(o: Sim.Enemy) -> bool: return o.pos.distance_to(e.pos) < reach).size()
				if count > best_count:
					best = e
					best_count = count
			if crowd.densest(near, picked) != best:
				out.append("Crowd.densest 第 %d 輪第 %d 顆" % [round, i + 1])
			if best == null:
				break
			picked.append(best.pos)
	return out


static func print_all() -> void:
	for name in CASES:
		print("\t\"%s\": \"%s\"," % [name, run(name)])
