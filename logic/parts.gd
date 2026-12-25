extends RefCounted
# D-060 提議中：車廂件三選一。每次天亮拿出三個還沒裝過的部件, 花這局的木頭、石頭挑一個裝上戰車 (也可以不裝), 只有這一局有效。價格和說明在 data.gd 的 PARTS
# 全隊共用一次選擇, 誰按都算 (和選路一樣)。parts_on 沒開 (測試、機器人) 時不抽亂數, 和原本完全一樣

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Enemies := preload("res://logic/enemies.gd")
const Gather := preload("res://logic/gather.gd")
const Levelup := preload("res://logic/levelup.gd")
const Works := preload("res://logic/works.gd")


# 天亮: 抽三個。一個都裝不起就不停下來, 只提醒一句
static func offer(s: Sim) -> void:
	if not s.parts_on:
		return
	var left: Array[String] = []
	left.assign(D.PARTS.keys().filter(func(p: String) -> bool: return not s.parts.has(p)))
	while left.size() > 3:
		left.remove_at(s.rng.randi() % left.size())
	if left.any(func(p: String) -> bool: return block(s, p) == ""):
		s.shelf = left
	elif not left.is_empty():
		Enemies.announce(s, "木頭石頭不夠，這次沒裝車廂件")


# 現在為什麼裝不起; 裝得起回傳 ""
static func block(s: Sim, part: String) -> String:
	return Works.lacks(s, part, D.PARTS[part].cost)


# 裝上架上的第 i 個。成功回傳 true
static func fit(s: Sim, i: int) -> bool:
	if i < 0 or i >= s.shelf.size() or block(s, s.shelf[i]) != "":
		return false
	var part := s.shelf[i]
	s.wood -= D.PARTS[part].cost[0]
	s.stone -= D.PARTS[part].cost[1]
	s.parts.append(part)
	s.shelf = []
	if part == "鐵皮外殼":
		s.beast_armor += D.PART_PLATE
	s.sounds.append("build")
	return true


static func run(s: Sim, delta: float) -> void:
	if s.parts.is_empty():
		return
	if s.parts.has("藥草箱"):
		for p in s.party():
			s.swap(p)
			if s.down <= 0.0 and s.hero_hp > 0.0 and s.hero.distance_to(s.beast) < D.BEAST_REACH:
				s.hero_hp = minf(s.hero_max, s.hero_hp + D.PART_HEAL * delta)
			s.swap(p)
	if s.parts.has("磁鐵貨箱"):
		haul(s, delta)
	s.part_t -= delta
	if s.part_t > 0.0:
		return
	s.part_t = D.PART_TICK
	var mist := s.parts.has("寒霧箱")
	var spikes := s.parts.has("尖刺護板")
	if not mist and not spikes:
		return
	var body := Enemies.bite_body(s)
	for e: Sim.Enemy in s.enemies.duplicate():
		var gap := e.pos.distance_to(Enemies.body_point(s, e.pos, 0.0, body))
		if mist and gap < D.PART_MIST_REACH:
			Enemies.apply_slow(e, D.PART_TICK * 1.5, D.PART_MIST)
		if spikes and gap < D.ENEMIES[e.kind].size + D.BEAST_BITE_GAP and not Enemies.burrowed(s, e):
			Enemies.hurt(s, e, D.PART_SPIKE * s.day)


# 磁鐵貨箱: 附近的經驗和養分飛上車。英雄正在吸的那幾顆不搶, 不然會在兩邊中間抖
static func haul(s: Sim, delta: float) -> void:
	var heroes: Array = [[s.hero, s.magnet]] if s.down <= 0.0 else []
	for m: Dictionary in s.mates:
		if m.down <= 0.0:
			heroes.append([m.hero, m.magnet])
	s.gems = pull(s, s.gems, heroes, true, delta)
	s.orbs = pull(s, s.orbs, heroes, false, delta)


static func pull(s: Sim, list: Array[Vector2], heroes: Array, gem: bool, delta: float) -> Array[Vector2]:
	var keep: Array[Vector2] = []
	var got := 0
	for p in list:
		if p.distance_to(s.beast) > D.PART_MAGNET or heroes.any(func(h: Array) -> bool: return Gather.pulls(s, h[0], h[1], p, gem)):
			keep.append(p)
			continue
		p = p.move_toward(s.beast, 420.0 * delta)
		if p.distance_to(s.beast) < 30.0:
			got += 1
		else:
			keep.append(p)
	if got > 0 and gem:
		s.sounds.append("gem")
		Levelup.gain(s, got)
	elif got > 0:
		s.sounds.append("orb")
		s.stored += got
	return keep
