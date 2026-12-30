extends RefCounted
# D-063 提議中: 夜裡有人站在戰車上時, 爬行者從前面的樓梯排隊爬上來咬人; 有人站在樓梯頂, 爬到一半的就被踢下去
# 牠們的走路和咬都在這裡算 (不照 enemies.gd move() 的「打巨獸的停在車外」), 每一步先算牠們, 再把其他怪照追誰分群

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Hero := preload("res://logic/hero.gd")
const Deck := preload("res://logic/deck.gd")
const Enemies := preload("res://logic/enemies.gd")
const Terrain := preload("res://logic/terrain.gd")

enum {NO, WALK, STAIRS, ON_DECK, FALL}  # Enemy.climb: 沒在爬、走向樓梯口、在樓梯上、上車了、被踢下去
const FALL_SPEED := 260.0
const FALL_PAST := 24.0  # 被踢下去落在樓梯口外面多遠


# 沒倒下、在車上 (甲板或樓梯) 的人: [第幾位, 腳底 (相對巨獸)]
static func riders(s: Sim) -> Array:
	var out: Array = []
	for who in s.party():
		var m: Dictionary = {} if who == 0 else s.mates[who - 1]
		var at: Vector2 = (s.hero if who == 0 else m.hero) + Deck.FEET - s.beast
		if (s.down if who == 0 else m.down) <= 0.0 and (s.air if who == 0 else m.air) <= 0.0 and Deck.aboard(s, at) and not Deck.on_beast(at):  # 怪只爬戰車的樓梯
			out.append([who, at])
	return out


# 樓梯和甲板上離 p 最近的人, 沒有就是空的
static func prey(up: Array, p: Vector2) -> Array:
	var best: Array = []
	for r: Array in up:
		if best.is_empty() or p.distance_to(r[1]) < p.distance_to(best[1]):
			best = r
	return best


# 站在前面樓梯頂: 這個人會把爬上來的踢下去
static func guards(s: Sim, p: Vector2) -> bool:
	return absf(p.x - D.WAGON_STAIRS[s.wagon_lv]) <= Deck.HALF + 14.0 and p.y >= (Deck.DECK_Y.y - Deck.trim(s)) - 24.0 and p.y <= (Deck.TOP.y - Deck.trim(s))


# 每步在分群之前叫一次。回傳有幾隻在咬戰車 (和其他的怪共用 BEAST_BITERS 的上限)
static func run(s: Sim, delta: float) -> int:
	var crew: Array[Sim.Enemy] = []
	for e in s.enemies:
		if e.climb != NO:
			crew.append(e)
	var open := s.night and s.day >= D.CLIMB_FROM_DAY
	if crew.is_empty() and not open:
		return 0
	var up := riders(s)
	if open and not up.is_empty():
		claim(s, crew)
	var guarded := up.any(func(r: Array) -> bool: return guards(s, r[1]))
	var lane: float = D.WAGON_STAIRS[s.wagon_lv]
	var biting := 0
	for e in crew:
		if e.climb == STAIRS or e.climb == ON_DECK:
			e.pos.x += s.ride
		var p := e.pos + Deck.FEET - s.beast
		if e.climb == FALL:  # 掉下去的路上不管被打、被定住, 一定落在車外
			p.y += FALL_SPEED * delta
			if p.y >= Deck.foot(s) + FALL_PAST:
				p.y = Deck.foot(s) + FALL_PAST
				e.climb = NO
				e.dizzy = D.CLIMB_DIZZY
			e.pos = p + s.beast - Deck.FEET
			continue
		if e.freeze > 0.0:
			continue
		var info: Dictionary = D.ENEMIES[e.kind]
		var step: float = info.speed * (e.slow_mul if e.slow > 0.0 else 1.0) * delta
		var foe := prey(up, p)
		match e.climb:
			WALK:
				if not open or up.is_empty():  # 還沒踏上樓梯就沒人在車上了: 照舊去咬車
					e.climb = NO
					continue
				var foot := Vector2(lane, Deck.foot(s))
				p = p.move_toward(foot, step * Terrain.slow_at(s, e.pos))
				if p == foot and not crew.any(func(o: Sim.Enemy) -> bool: return o != e and o.climb == STAIRS and o.pos.y + Deck.FEET.y - s.beast.y > foot.y - D.CLIMB_GAP):
					e.climb = STAIRS
			STAIRS:
				if guarded and Deck.rise(s, p) >= 0.5:
					e.climb = FALL
					e.kb = Vector2.ZERO
					s.bursts.append([e.pos, 18.0, Color(0.9, 0.9, 1.0), 0.2, "鐵殼"])
					s.sounds.append("clank")
					continue
				p.y -= step * Deck.SLOW
				if p.y < (Deck.DECK_Y.y - Deck.trim(s)):
					e.climb = ON_DECK
			ON_DECK:
				if not foe.is_empty():
					p = p.move_toward(foe[1], step)
				p = on_deck(s, p)
		e.pos = p + s.beast - Deck.FEET
		if e.climb < STAIRS:
			continue
		if not foe.is_empty():
			if p.distance_to(foe[1]) < info.size + 14.0:
				s.swap(foe[0])
				Hero.hurt(s, info.hit * delta)
				s.swap(foe[0])
		elif e.climb == ON_DECK and biting < D.BEAST_BITERS and (s.night or s.down <= 0.0 or s.mates.any(func(m: Dictionary) -> bool: return m.down <= 0.0)):  # 車上沒人了: 就地咬車
			biting += 1
			Enemies.bite_beast(s, info.hit * delta)
	return biting


# 還有名額就叫車前面離樓梯口最近的爬行者去爬 (後面的不繞過來: 後面的梯子留給人當退路)
static func claim(s: Sim, crew: Array[Sim.Enemy]) -> void:
	var foot := s.beast + Vector2(D.WAGON_STAIRS[s.wagon_lv], Deck.foot(s)) - Deck.FEET
	var edge: float = s.beast.y + D.WAGON_BODY[s.wagon_lv].end.y
	while crew.size() < D.CLIMBERS + int(s.party() > 3):
		var best: Sim.Enemy = null
		var gap := D.CLIMB_REACH
		for e in s.enemies:
			if e.kind == "爬行者" and e.climb == NO and not e.elite and e.dizzy <= 0.0 and e.pos.y > edge and e.pos.distance_to(foot) < gap and not chasing(s, e):
				best = e
				gap = e.pos.distance_to(foot)
		if best == null:
			return
		best.climb = WALK
		crew.append(best)


# 旁邊有搆得到的人在地上: 牠會去追, 不爬
static func chasing(s: Sim, e: Sim.Enemy) -> bool:
	for who in s.party():
		var at: Vector2 = s.hero if who == 0 else s.mates[who - 1].hero
		if (s.down if who == 0 else s.mates[who - 1].down) <= 0.0 and e.pos.distance_to(at) < D.CHASE_RANGE and not Deck.out_of_reach(s, at, e.kind):
			return true
	return false


static func on_deck(s: Sim, p: Vector2) -> Vector2:
	var r := Deck.deck(s)
	return p.clamp(r.position, r.end - Vector2(0.1, 0.1))


# 被武器打退: 在樓梯上只會往下滑, 在甲板上不會被推出欄杆, 都不會掉進車身裡
static func shove(s: Sim, e: Sim.Enemy, by: Vector2) -> void:
	var p := e.pos + Deck.FEET - s.beast
	match e.climb:
		WALK: p = Vector2(p.x + by.x, maxf(p.y + by.y, minf(p.y, Deck.foot(s))))
		STAIRS: p.y = clampf(p.y + by.y, p.y, Deck.foot(s))
		ON_DECK: p = on_deck(s, p + by)
	e.pos = p + s.beast - Deck.FEET
