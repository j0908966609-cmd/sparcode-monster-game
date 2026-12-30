extends RefCounted
# 英雄的武器 (自動攻擊)。新增武器: data.gd 的 WEAPONS 加一筆, 這裡加一段 elif; 進化寫在 EVOLVED, 配對的被動寫在 EVOLVE_WITH

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Enemies := preload("res://logic/enemies.gd")
const Resonance := preload("res://logic/resonance.gd")
const Trig := preload("res://logic/trig.gd")


static func evolved(s: Sim, w: String) -> bool:
	return s.evolved.has(w)


# 進化的條件湊齊了沒: 滿級、還沒進化、身上有配對的被動 (還要開一個寶箱, 見 logic/chest.gd)
static func can_evolve(s: Sim, w: String) -> bool:
	return s.weapons.get(w, 0) >= D.WEAPON_MAX_LV and not evolved(s, w) and D.EVOLVE_WITH.has(w) and s.passives.has(D.EVOLVE_WITH[w])


static func evolve(s: Sim, w: String) -> bool:
	if not can_evolve(s, w):
		return false
	s.evolved[w] = true
	return true


# ---- 合體 (D-062 提議中): 兩把進化過的武器合成一格, 兩把都照常攻擊, 空出來的格子可以再拿新的 ----
# 進化過、還沒和別把合體的武器, 照進化的先後
static func loose(s: Sim) -> Array:
	return s.evolved.keys().filter(func(w: String) -> bool: return s.weapons.has(w) and partner(s, w) == "")


# 最早進化的兩把合成一格; 湊不到兩把回傳 ""
static func fuse(s: Sim) -> String:
	var two := loose(s)
	if two.size() < 2:
		return ""
	s.fused[two[0]] = two[1]
	return fuse_key(two[0], two[1])


# 和這把合在同一格的另一把; 沒有合體是 ""
static func partner(s: Sim, w: String) -> String:
	if s.fused.has(w):
		return s.fused[w]
	var first = s.fused.find_key(w)
	return first if first != null else ""


# 兩把合體的寫法「落雷＋飛刀」: 誰先誰後都一樣 (照 D.FUSE_NAME 的順序)
static func fuse_key(a: String, b: String) -> String:
	var order := D.FUSE_NAME.keys()
	return "%s＋%s" % ([a, b] if order.find(a) < order.find(b) else [b, a])


static func fuse_name(key: String) -> String:
	return D.FUSE_NAME[key.get_slice("＋", 0)][0] + D.FUSE_NAME[key.get_slice("＋", 1)][1]


# 給畫面用: 身上每一格裝了什麼, 一格一個; 合體的那格寫成「落雷＋飛刀」(view/ui.gd 的 icon 認得)
static func cells(s: Sim) -> Array:
	var out: Array = []
	for w: String in s.weapons:
		if s.fused.has(w):
			out.append(fuse_key(w, s.fused[w]))
		elif s.fused.find_key(w) == null:
			out.append(w)
	return out


static func axe_reach(s: Sim) -> float:
	return 60.0 + s.weapons.get("旋斧", 0) * 8.0 + (40.0 if evolved(s, "旋斧") else 0.0)


static func nova_reach(s: Sim) -> float:
	return 110.0 + s.weapons.get("火環", 0) * 20.0


# 這把武器的傷害倍率: 全身的力量 × 和塔的共鳴 × 大招 (進化後) 的倍率
static func power_of(s: Sim, w: String) -> float:
	return s.power * Resonance.weapon_mul(s, w) * (D.ULT[w][1] if evolved(s, w) and D.ULT.has(w) else 1.0)


# 放完一次要等幾秒: 小招照 small, 大招 (進化後) 照 D.ULT
static func wait(s: Sim, w: String, small: float) -> float:
	return D.ULT[w][0] if evolved(s, w) else small


# 給畫面認的名字: 武器名, 進化後多一個「+」, 合體後再接「&另一把」(只給畫面挑特效用, 不影響結果)
static func look(s: Sim, w: String) -> String:
	if not evolved(s, w):
		return w
	var other := partner(s, w)
	return w + "+" if other == "" else "%s+&%s" % [w, other]


# 這一招要播的聲音: 進化後 (絕招) 換成另一個, 名字後面加 _ult
static func cry(s: Sim, w: String, id: String) -> String:
	return id + "_ult" if evolved(s, w) else id


static func attack(s: Sim, delta: float) -> void:
	fire_all(s, delta)
	s.source = ""


static func fire_all(s: Sim, delta: float) -> void:
	for w in s.weapons:
		s.source = Sim.dealt_key(s.actor, w)
		var lv: int = s.weapons[w]
		s.weapon_cd[w] = s.weapon_cd.get(w, 0.0) - delta * s.haste
		if s.weapon_cd[w] > 0.0:
			continue
		if w == "飛刀":
			var shots_left := 5 if evolved(s, w) else 1 + int(lv >= 3)
			var done := false
			for i in shots_left:
				var e := Enemies.nearest(s, s.hero, 280)
				if e == null:
					break
				s.shots.append([s.hero, e.pos, look(s, w)])
				Enemies.hurt(s, e, (12.0 + 4.0 * (lv - 1)) * power_of(s, w), s.hero)
				done = true
			if done:
				s.weapon_cd[w] = wait(s, w, 0.5)
				s.sounds.append(cry(s, w, "knife"))
		elif w == "連鎖閃電":
			chain(s, w, lv)
		elif w == "毒池":
			poison(s, w, lv)
		elif w == "寒霜":
			frost(s, w, lv)
		elif w == "迴旋鏢":
			boomerang(s, w, lv)
		elif w == "血鐮":
			scythe(s, w, lv)
		elif w == "隕石":
			meteor(s, w, lv)
		elif w == "聖光":
			holy(s, w, lv)
		elif w == "十字弩":
			crossbow(s, w, lv)
		elif w == "震地錘":
			hammer(s, w, lv)
		elif w == "旋風":
			whirlwind(s, w, lv)
		elif w == "旋斧":
			s.weapon_cd[w] = 0.35
			var reach := axe_reach(s)
			var cut := false  # 只給聲音用: 砍到才響
			for e in s.enemies.duplicate():
				var d := s.hero.distance_to(e.pos)
				if d < reach + 18 and d > reach - 30:
					Enemies.hurt(s, e, (5.0 + 2.5 * lv) * (1.5 if evolved(s, w) else 1.0) * power_of(s, w), s.hero)
					cut = true
			if cut:
				s.sounds.append(cry(s, w, "axe"))
		elif w == "落雷":
			var near := s.enemies.filter(func(e: Sim.Enemy) -> bool: return s.hero.distance_to(e.pos) < 420)
			if near.is_empty():
				continue
			s.weapon_cd[w] = wait(s, w, 2.2)
			var storm := evolved(s, w)
			for i in mini(8 if storm else lv, near.size()):
				near = near.filter(func(o: Sim.Enemy) -> bool: return o.hp > 0.0)  # 這一輪前幾道已經劈死的不再選, 才不會劈在屍體上 (活著的還是可能被劈兩道)
				if near.is_empty():
					break
				var e: Sim.Enemy = near[s.rng.randi() % near.size()]
				var at := e.pos
				s.shots.append([at + Vector2(0, -320), at, look(s, w)])
				Enemies.hurt(s, e, 26.0 * power_of(s, w))
				if storm:  # 落點爆開
					s.bursts.append([at, 50.0, Color(1.0, 0.6, 0.2), 0.25, look(s, w)])
					for o in s.enemies.duplicate():
						if o != e and o.pos.distance_to(at) < 50.0:
							Enemies.hurt(s, o, 13.0 * power_of(s, w))
			s.quake = maxf(s.quake, 3.0)
			s.sounds.append(cry(s, w, "thunder"))
		elif w == "火環":
			s.weapon_cd[w] = wait(s, w, 3.0)
			s.bursts.append([s.hero, nova_reach(s), Color(1.0, 0.6, 0.2), 0.25, look(s, w)])
			for e in s.enemies.duplicate():
				if s.hero.distance_to(e.pos) < nova_reach(s):
					Enemies.hurt(s, e, (10.0 + 5.0 * lv) * power_of(s, w), s.hero)
			s.sounds.append(cry(s, w, "nova"))
		elif w == "長矛":
			var first := Enemies.nearest(s, s.hero, 320)
			if first == null:
				continue
			s.weapon_cd[w] = wait(s, w, 1.3)
			var aim := s.hero.direction_to(first.pos)
			var length := 320.0 + 30.0 * lv
			var dirs := [Trig.rotated(aim, -0.45), aim, Trig.rotated(aim, 0.45)] if evolved(s, w) else [aim]
			for dir: Vector2 in dirs:
				s.shots.append([s.hero, s.hero + dir * length, look(s, w)])
				for e in s.enemies.duplicate():
					var off: Vector2 = e.pos - s.hero
					var along := off.dot(dir)
					if along > 0.0 and along < length and absf(off.cross(dir)) < 24.0:
						Enemies.hurt(s, e, (14.0 + 5.0 * (lv - 1)) * power_of(s, w), s.hero)
			s.sounds.append(cry(s, w, "spear"))


# 打最近的怪, 再跳到附近還沒打過的怪
static func chain(s: Sim, w: String, lv: int) -> void:
	var e := Enemies.nearest(s, s.hero, 300)
	if e == null:
		return
	var big := evolved(s, w)
	s.weapon_cd[w] = wait(s, w, 1.6)
	Enemies.chain(s, e, s.hero, 12 if big else 2 + lv, 200.0 if big else 140.0, (10.0 + 3.0 * lv) * power_of(s, w), look(s, w))
	s.sounds.append(cry(s, w, "zap"))


# 在附近隨機一隻怪腳下留一灘毒
static func poison(s: Sim, w: String, lv: int) -> void:
	var near := s.enemies.filter(func(e: Sim.Enemy) -> bool: return s.hero.distance_to(e.pos) < 360)
	if near.is_empty():
		return
	var big := evolved(s, w)
	s.weapon_cd[w] = wait(s, w, 3.0)
	var e: Sim.Enemy = near[s.rng.randi() % near.size()]
	s.zones.append({"pos": e.pos, "r": (60.0 + 8.0 * lv) * (1.6 if big else 1.0), "t": D.ULT_POOL if big else 3.0, "dps": (6.0 + 3.0 * lv) * power_of(s, w), "tick": 0.0, "src": s.source, "look": look(s, w)})
	s.sounds.append(cry(s, w, "poison"))


# 毒池每 0.5 秒傷一次裡面的怪, 時間到消失
static func tick_zones(s: Sim, delta: float) -> void:
	for z in s.zones:
		z.t -= delta
		z.tick -= delta
		if z.tick > 0.0:
			continue
		z.tick = 0.5
		s.source = z.get("src", "")
		for e in s.enemies.duplicate():
			if e.pos.distance_to(z.pos) < z.r:
				Enemies.hurt(s, e, z.dps * 0.5)
	s.source = ""
	s.zones = s.zones.filter(func(z: Dictionary) -> bool: return z.t > 0.0)


# 寒氣: 小傷害並減速
static func frost(s: Sim, w: String, lv: int) -> void:
	var big := evolved(s, w)
	var reach := 130.0 + 10.0 * lv
	var any := false
	for e in s.enemies.duplicate():
		if s.hero.distance_to(e.pos) < reach:
			any = true
			Enemies.apply_slow(e, 7.0 if big else 2.0 + 0.4 * lv, 0.15 if big else 0.5)
			Enemies.hurt(s, e, (4.0 + 2.0 * lv) * power_of(s, w))
	if not any:
		return
	s.weapon_cd[w] = wait(s, w, 2.5)
	s.bursts.append([s.hero, reach, Color(0.55, 0.85, 1.0), 0.25, look(s, w)])
	s.sounds.append(cry(s, w, "frost"))


# 迴旋鏢: 一直線飛出去再飛回來, 線上的怪來回各中一次; 進化 (雙月刃) 前後各丟一支
static func boomerang(s: Sim, w: String, lv: int) -> void:
	var first := Enemies.nearest(s, s.hero, 300)
	if first == null:
		return
	var big := evolved(s, w)
	s.weapon_cd[w] = wait(s, w, 1.4)
	var aim := s.hero.direction_to(first.pos)
	var length := 240.0 + 20.0 * lv + (80.0 if big else 0.0)
	for dir: Vector2 in ([aim, -aim] if big else [aim]):
		s.shots.append([s.hero, s.hero + dir * length, look(s, w)])
		for e in s.enemies.duplicate():
			var off: Vector2 = e.pos - s.hero
			var along := off.dot(dir)
			if along > 0.0 and along < length and absf(off.cross(dir)) < 26.0:
				for pass_ in 2:  # 去一次、回一次
					Enemies.hurt(s, e, (9.0 + 3.0 * (lv - 1)) * power_of(s, w))
	s.sounds.append(cry(s, w, "boomerang"))


# 血鐮: 朝最近的怪揮出 120 度扇形, 每砍中一隻回血 (每次最多回 5 隻份); 進化 (血月鐮) 變一整圈、每隻回 4
static func scythe(s: Sim, w: String, lv: int) -> void:
	var reach := 110.0 + 10.0 * lv
	var first := Enemies.nearest(s, s.hero, reach)
	if first == null:
		return
	var big := evolved(s, w)
	s.weapon_cd[w] = wait(s, w, 1.0)
	var aim := s.hero.direction_to(first.pos)
	var hit := 0
	for e in s.enemies.duplicate():
		var off: Vector2 = e.pos - s.hero
		if off.length() < reach and (big or aim == Vector2.ZERO or aim.dot(off) >= off.length() * 0.5):  # 前方左右各 60 度 (cos 60° = 0.5)。用內積比, 不用 angle_to(): 那是作業系統的 atan2, 各平台可能差最後一位
			Enemies.hurt(s, e, (8.0 + 3.0 * (lv - 1)) * power_of(s, w), s.hero)
			hit += 1
	if s.hero_hp > 0.0:
		s.hero_hp = minf(s.hero_max, s.hero_hp + mini(hit, 5) * (4.0 if big else 1.0))
	s.bursts.append([s.hero, reach, Color(0.85, 0.2, 0.3), 0.25, look(s, w), aim.angle()])  # 最後一格: 揮的方向
	s.sounds.append(cry(s, w, "scythe"))


# 隕石: 砸向英雄附近 (450 以內) 怪最密集的地方, 落點範圍傷害; 進化 (流星雨) 一次 3 顆、落點更大
static func meteor(s: Sim, w: String, lv: int) -> void:
	var near := s.enemies.filter(func(e: Sim.Enemy) -> bool: return s.hero.distance_to(e.pos) < 450.0)
	if near.is_empty():
		return
	var big := evolved(s, w)
	var reach := 70.0 + 6.0 * lv + (30.0 if big else 0.0)
	s.weapon_cd[w] = wait(s, w, 3.0)
	var picked: Array = []
	var crowd := Crowd.new(near, reach)
	for i in (3 if big else 1):
		var best: Sim.Enemy = crowd.densest(near, picked)  # reach 內怪最多的那隻, 每顆砸不同的地方
		if best == null:
			break
		var at := best.pos
		picked.append(at)
		s.shots.append([at + Vector2(-120, -320), at, look(s, w)])
		s.bursts.append([at, reach, Color(1.0, 0.55, 0.2), 0.25, look(s, w)])
		for e in s.enemies.duplicate():
			if e.pos.distance_to(at) < reach:
				Enemies.hurt(s, e, (22.0 + 7.0 * (lv - 1)) * power_of(s, w))
	s.quake = maxf(s.quake, 4.0)
	s.sounds.append(cry(s, w, "meteor"))


# 幫隕石找「reach 內怪最多」的那隻怪。
# 原本是兩兩全比 (300 隻怪 = 9 萬次距離, 這一步會卡 20～40 毫秒); 這裡先用格子估每隻怪「最多可能有幾隻」,
# 從最有希望的開始算真的數量, 不可能贏的就不算。挑出來的那隻和全部算完再挑一模一樣 (數量一樣多時, 都是清單裡排前面的贏)
class Crowd:
	var reach: float
	var pos := PackedVector2Array()
	var cell_of: Array[Vector2i] = []  # 每隻怪在哪一格
	var hood := {}  # 格子 -> 這格和相鄰八格裡所有怪的位置 (這格的怪 reach 內最多就這些)
	var order: Array[int] = []  # 照「最多可能幾隻」由多到少排, 一樣多的照清單順序; 編碼成 (n - 上限) * n + 第幾隻
	var counts := PackedInt32Array()  # 算過的真正數量, -1 = 還沒算

	func _init(near: Array, reach_: float) -> void:
		reach = reach_
		var size := reach + 1.0  # 格子比 reach 大一點, reach 內的怪一定落在自己這格或相鄰的八格
		var n := near.size()
		var cells := {}  # 格子 -> 裡面的怪的位置
		for e: Sim.Enemy in near:
			var key := Vector2i(floori(e.pos.x / size), floori(e.pos.y / size))
			if not cells.has(key):
				cells[key] = PackedVector2Array()
			cells[key].append(e.pos)
			pos.append(e.pos)
			cell_of.append(key)
		for key: Vector2i in cells:
			var all := PackedVector2Array()
			for dx in range(-1, 2):
				for dy in range(-1, 2):
					all.append_array(cells.get(key + Vector2i(dx, dy), PackedVector2Array()))
			hood[key] = all
		for i in n:
			order.append((n - hood[cell_of[i]].size()) * n + i)
			counts.append(-1)
		order.sort()

	# 第 i 隻怪 reach 內有幾隻怪 (含自己)
	func count(i: int) -> int:
		if counts[i] < 0:
			var at := pos[i]
			var total := 0
			for p: Vector2 in hood[cell_of[i]]:
				if p.distance_to(at) < reach:
					total += 1
			counts[i] = total
		return counts[i]

	# 不在 picked (已經砸過的落點) reach 內的怪裡, reach 內怪最多的那隻; 沒有回傳 null
	func densest(near: Array, picked: Array) -> Sim.Enemy:
		var n := pos.size()
		var best := -1
		var best_count := -1
		for code in order:
			var i := code % n
			var most := n - code / n  # 這隻最多可能有幾隻
			if most < best_count:
				break  # 後面的上限只會更低
			if most == best_count and i > best:
				continue  # 最多打平, 但排在後面, 贏不了
			var taken := false
			for at: Vector2 in picked:
				if at.distance_to(pos[i]) < reach:
					taken = true
					break
			if taken:
				continue
			var c := count(i)
			if c > best_count or (c == best_count and i < best):
				best = i
				best_count = c
		return near[best] if best >= 0 else null


# 聖光: 以巨獸為中心打傷周圍的怪、幫巨獸補血 (不管英雄在哪); 進化 (天使庇護) 範圍更大、補血四倍, 英雄在範圍內也補
static func holy(s: Sim, w: String, lv: int) -> void:
	var big := evolved(s, w)
	var reach := 180.0 + 10.0 * lv + (60.0 if big else 0.0)
	s.weapon_cd[w] = wait(s, w, 2.5)
	var heal := (3.0 + 1.5 * lv) * (4.0 if big else 1.0)
	s.beast_hp = minf(s.beast_max, s.beast_hp + heal)
	if big and s.hero_hp > 0.0 and s.hero.distance_to(s.beast) < reach:
		s.hero_hp = minf(s.hero_max, s.hero_hp + heal)
	for e in s.enemies.duplicate():
		if e.pos.distance_to(s.beast) < reach:
			Enemies.hurt(s, e, (14.0 + 5.0 * (lv - 1)) * power_of(s, w))
	s.bursts.append([s.beast, reach, Color(1.0, 0.95, 0.6), 0.25, look(s, w)])
	s.sounds.append(cry(s, w, "holy"))


# 十字弩: 朝上下左右 (不用瞄準) 射穿透的弩箭, 線上的怪全中; 進化 (八方弩) 八個方向
static func crossbow(s: Sim, w: String, lv: int) -> void:
	var length := 260.0 + 20.0 * lv
	if Enemies.nearest(s, s.hero, length) == null:
		return
	s.weapon_cd[w] = wait(s, w, 1.1)
	for i in (8 if evolved(s, w) else 4):
		var dir := Trig.rotated(Vector2.RIGHT, TAU * i / (8.0 if evolved(s, w) else 4.0))
		s.shots.append([s.hero, s.hero + dir * length, look(s, w)])
		for e in s.enemies.duplicate():
			var off: Vector2 = e.pos - s.hero
			var along := off.dot(dir)
			if along > 0.0 and along < length and absf(off.cross(dir)) < 22.0:
				Enemies.hurt(s, e, (10.0 + 3.0 * (lv - 1)) * power_of(s, w), s.hero)
	s.sounds.append(cry(s, w, "crossbow"))


# 震地錘: 打身邊的怪並讓牠們停住一下 (頭目不會停); 進化 (地裂) 範圍更大、停更久、敲更重
static func hammer(s: Sim, w: String, lv: int) -> void:
	var big := evolved(s, w)
	var reach := 90.0 + 8.0 * lv + (50.0 if big else 0.0)
	if Enemies.nearest(s, s.hero, reach) == null:
		return
	s.weapon_cd[w] = wait(s, w, 2.6)
	var stop := (0.4 + 0.05 * lv) * (3.0 if big else 1.0)
	for e in s.enemies.duplicate():
		if s.hero.distance_to(e.pos) < reach:
			Enemies.hurt(s, e, (12.0 + 4.0 * (lv - 1)) * power_of(s, w))
			if not Enemies.is_boss(e.kind):
				e.freeze = maxf(e.freeze, stop)
	s.bursts.append([s.hero, reach, Color(0.85, 0.75, 0.55), 0.25, look(s, w)])
	s.quake = maxf(s.quake, 3.0)
	s.sounds.append(cry(s, w, "hammer"))


# 旋風: 在英雄附近 (380 以內) 有精英或頭目就颳在牠身上, 沒有就颳在怪最密集的地方, 把範圍內的怪往中間捲 (精英、頭目不會被捲) 並打傷; 進化 (龍捲) 兩道、範圍更大
static func whirlwind(s: Sim, w: String, lv: int) -> void:
	var near := s.enemies.filter(func(e: Sim.Enemy) -> bool: return s.hero.distance_to(e.pos) < 380.0)
	if near.is_empty():
		return
	var big := evolved(s, w)
	var reach := 110.0 + 8.0 * lv + (40.0 if big else 0.0)
	s.weapon_cd[w] = wait(s, w, 3.0)
	var picked: Array = []
	var crowd := Crowd.new(near, reach)
	var champ: Sim.Enemy = null  # 附近有精英或頭目: 第一道旋風颳在牠身上 (不然牠通常不在怪最密的地方, 一直打不到)
	for e: Sim.Enemy in near:
		if (e.elite or Enemies.is_boss(e.kind)) and (champ == null or s.hero.distance_to(e.pos) < s.hero.distance_to(champ.pos)):
			champ = e
	for i in (2 if big else 1):
		var best: Sim.Enemy = champ if i == 0 and champ != null else crowd.densest(near, picked)
		if best == null:
			break
		var at := best.pos
		picked.append(at)
		s.bursts.append([at, reach, Color(0.75, 0.9, 0.85), 0.35, look(s, w)])
		for e in s.enemies.duplicate():
			if e.pos.distance_to(at) < reach:
				Enemies.hurt(s, e, (6.0 + 2.0 * (lv - 1)) * power_of(s, w))
				if not e.elite and not Enemies.is_boss(e.kind) and e.pos.distance_to(at) > 8.0:
					e.kb = e.pos.direction_to(at) * minf(260.0, e.pos.distance_to(at) * 4.0)
	s.sounds.append(cry(s, w, "wind"))
