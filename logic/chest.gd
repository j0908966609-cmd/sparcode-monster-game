extends RefCounted
# 寶箱：精英和頭目死掉留在地上, 英雄走過去打開。內容在打開當下套用, s.loot 給畫面顯示
const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Weapons := preload("res://logic/weapons.gd")
const Levelup := preload("res://logic/levelup.gd")
const CHEST_GOLD := Color(1.0, 0.83, 0.37)  # 開寶箱光柱的顏色 (view/fx.gd)
const CHEST_BRONZE := Color(0.86, 0.58, 0.34)


# 英雄走到寶箱旁邊就打開
static func open_near(s: Sim) -> void:
	for c in s.chests.duplicate():
		if s.hero.distance_to(c) < D.CHEST_REACH:
			s.chests.erase(c)
			open(s)


# 有湊齊條件的武器就進化一把; 有兩把進化過的就合成一格 (D-062 提議中); 都沒有就隨機升級身上已有的武器或被動 (有機率一次 3 個); 都滿了給獸骨
static func open(s: Sim) -> void:
	s.sounds.append("chest")
	var ready: Array = s.weapons.keys().filter(func(w: String) -> bool: return Weapons.can_evolve(s, w))
	if not ready.is_empty():
		var w: String = ready[s.rng.randi() % ready.size()]
		Weapons.evolve(s, w)
		s.bursts.append([s.hero, 320.0, CHEST_GOLD, 0.7, "寶箱+"])  # 寶箱+: 進化, 畫面上光柱最亮 (view/fx.gd)
		s.quake = maxf(s.quake, 10.0)
		s.sounds.append("evolve")
		s.loot.append("%s 進化成 %s" % [w, D.EVOLVED[w][0]])
		return
	var two := Weapons.fuse(s)
	if two != "":
		s.bursts.append([s.hero, 320.0, CHEST_GOLD, 0.7, "寶箱+"])
		s.quake = maxf(s.quake, 10.0)
		s.sounds.append("evolve")
		s.loot.append("%s 合體成 %s" % [two, Weapons.fuse_name(two)])
		return
	s.quake = maxf(s.quake, 4.0)
	var count := 3 if s.rng.randf() < D.CHEST_BIG_CHANCE else 1
	s.bursts.append([s.hero, 160.0, CHEST_GOLD if count == 3 else CHEST_BRONZE, 0.5, "寶箱"])  # 一次開到 3 樣是金色光柱, 1 樣是銅色
	var got := 0
	for i in count:
		var pool := upgradable(s)
		if pool.is_empty():
			break
		got += 1
		var id: String = pool[s.rng.randi() % pool.size()]
		if D.WEAPONS.has(id):
			s.weapons[id] += 1
			s.loot.append("%s Lv%d" % [id, s.weapons[id]])
		else:
			Levelup.add_passive(s, id)
			s.loot.append("%s Lv%d" % [id, s.passives[id]])
	if got == 0:
		s.loot_bones += D.CHEST_BONES
		s.loot.append("獸骨 +%d（帶回城鎮）" % D.CHEST_BONES)
	if not s.picks.is_empty():
		Levelup.roll(s)  # 正在等升級三選一: 寶箱可能把選項裡的東西升滿了, 重新出一次 (不算重抽次數)


# 身上已有、還沒滿級的武器和被動
static func upgradable(s: Sim) -> Array:
	var pool: Array = []
	for w in s.weapons:
		if s.weapons[w] < D.WEAPON_MAX_LV:
			pool.append(w)
	for p in s.passives:
		if s.passives[p] < D.PASSIVE_MAX_LV:
			pool.append(p)
	return pool
