extends RefCounted
# 平衡模擬用的機器人：大約是「會躲怪、會蓋塔、升級會挑」的新手。給 tests/balance.gd 用。
# 白天敲晶簇，快天黑或身上滿了就回去蓋塔／升級塔，晚上守在巨獸旁；附近有怪就往反方向閃。

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Enemies := preload("res://logic/enemies.gd")
const Deck := preload("res://logic/deck.gd")

const BUILD_ORDER := ["箭塔", "砲塔", "冰霜塔", "雷塔", "箭塔", "砲塔"]
const DODGE := 110.0

var build_order: Array = BUILD_ORDER  # 蓋塔順序; tests/balance.gd 可以換一組來比較
var rescue := false  # D-018 提議中: 白天去救路邊的人、打擄人怪 (預設不救, 平衡數字照舊)
const PASSIVE_SCORE := {"力量": 45, "急速": 42, "護甲": 35, "回復": 30, "磁力": 25, "腳程": 20}


# 下一個要花養分的塔位：先蓋滿空位，再升級等級最低的塔。回傳 [塔位, 塔種, 價格]，沒有就 [-1, "", 0]
func next_build(s: Sim) -> Array:
	for i in s.slots:
		if s.tower_at(i) == null:
			var kind: String = build_order[i % build_order.size()]
			return [i, kind, D.TOWERS[kind].cost]
	var best: Sim.Tower = null
	for t in s.towers:
		if t.lv < D.TOWER_MAX_LV and (best == null or t.lv < best.lv):
			best = t
	if best == null:
		return [-1, "", 0]
	return [best.slot, best.kind, s.upgrade_cost(best)]


func move(s: Sim) -> Vector2:
	var goal: Vector2 = s.beast + Vector2(40, 120)
	var plan := next_build(s)
	if not s.night and s.clock > 12.0 and s.carried < 20:
		var best = null
		for c in s.crystals:
			if not c.has("kind") and c.pos.distance_to(s.beast) < 700 and (best == null or s.hero.distance_to(c.pos) < s.hero.distance_to(best.pos)):
				best = c
		if best != null:
			goal = best.pos
	elif plan[0] >= 0 and s.stored >= plan[2]:
		goal = s.slot_pos(plan[0])
		if s.slot_near_hero() == plan[0]:
			s.build(plan[1])
	# 晚上沒事做就去擋咬巨獸的怪; 白天有一群怪在咬巨獸也先回去清掉
	var biter: Sim.Enemy = null
	var biters := 0
	for e in s.enemies:
		if Enemies.dig_gap(s, e.pos) < 60.0:  # 量到車身邊緣, 不是量到戰車中心: 怪停在車身外緣咬 (#119), 角落離中心約 290, 原本的 220 看不到
			biters += 1
			if biter == null or s.hero.distance_to(e.pos) < s.hero.distance_to(biter.pos):
				biter = e
	if biter != null and ((s.night and goal == s.beast + Vector2(40, 120)) or (not s.night and biters >= 4)):
		goal = biter.pos
	if rescue and not s.night:  # D-018／D-029 提議中: 救出來的人帶回馬車, 還關著的就去開, 擄人怪就去打
		var site = null
		for x in s.sites:
			if x.kind != "破屋" and x.kind != "牢籠":  # 神龕、破石像 (D-058 提議中) 機器人不去
				continue
			if x.state == "follow" or site == null or s.hero.distance_to(x.pos) < s.hero.distance_to(site.pos):
				site = x
			if x.state == "follow":
				break
		if site != null and (site.state == "follow" or site.pos.distance_to(s.beast) < 1300):
			goal = s.beast + Vector2(360, 60) if site.state == "follow" else site.pos
		elif s.captor != null and s.captor.pos.distance_to(s.beast) < 1000:
			goal = s.captor.pos
	var chest = null  # 地上有寶箱而且離巨獸不遠就去撿
	for c in s.chests:
		if c.distance_to(s.beast) < 700 and (chest == null or s.hero.distance_to(c) < s.hero.distance_to(chest)):
			chest = c
	if chest != null:
		goal = chest
	for p in s.pickups:  # 附近有道具就順路去撿
		if s.hero.distance_to(p.pos) < 200:
			goal = p.pos
	goal = way(s, goal)
	var dir := s.hero.direction_to(goal) if s.hero.distance_to(goal) > 10 else Vector2.ZERO
	var push := Vector2.ZERO
	var dodge := 75.0 if s.weapons.has("旋斧") else DODGE  # 拿旋斧要貼近才打得到
	for e in s.enemies:
		var d := s.hero.distance_to(e.pos)
		if d < dodge and d > 0.1:
			push += (s.hero - e.pos) / d * (dodge - d) / dodge
	if push.length() > 0.3:
		dir = (dir + push * 1.5).normalized()
	return dir


# 要去的地方在車上、或隔著車 (D-055 提議中): 先走到樓梯口, 再上下車。回傳現在該往哪走
static func way(s: Sim, goal: Vector2) -> Vector2:
	var a := s.hero + Deck.FEET - s.beast
	var b := goal + Deck.FEET - s.beast
	var on := Deck.deck(s)
	if Deck.block(s).has_point(b) and not Deck.stairs(s).has_point(b):  # 塔位在甲板邊: 站得到的最近那一點
		b = b.clamp(on.position, on.end - Vector2(0.1, 0.1))
	if Deck.BULK.has_point(b):
		b = Deck.settle(s, b) if not Deck.SADDLE.has_point(b) else Vector2(b.x, Deck.BULK.end.y + 2.0)
	var up := on.has_point(b)
	var round_it := false  # 隔著拉車的巨獸: 從牠前面繞
	for k in 9:
		round_it = round_it or Deck.BULK.grow(-2.0).has_point(a.lerp(b, k / 8.0))
	var nose := Deck.BULK.end.x + 14.0
	if round_it and up and a.x > Deck.BULK.position.x and a.y > Deck.BULK.position.y and a.y < Deck.BULK.end.y:  # 在巨獸前面要上車: 先走到路的下緣
		return Vector2(nose, Deck.BULK.end.y + 12.0) + s.beast - Deck.FEET
	if round_it and not Deck.aboard(s, a) and not up:
		return Vector2(nose, a.y if a.x < nose - 6.0 else b.y) + s.beast - Deck.FEET
	var body := Deck.block(s)
	if on.has_point(a) and up:
		return goal
	var across := false
	for k in 9:
		across = across or body.has_point(a.lerp(b, k / 8.0))
	if not across:
		return goal
	var lane: float = D.WAGON_STAIRS[s.wagon_lv]
	var mid := on.get_center().y
	var at := Vector2(lane, mid)
	if Deck.aboard(s, a):
		if not up:  # 下車: 先對準樓梯
			at = Vector2(lane, Deck.foot(s) + 12.0 if b.y > mid else Deck.FOOT.x - 12.0) if absf(a.x - lane) < Deck.HALF - 1.0 else Vector2(lane, a.y)
			if absf(a.x - lane) >= Deck.HALF - 1.0 and not on.has_point(a):
				at.y = mid
	elif absf(a.x - lane) > Deck.HALF - 1.0:  # 上車: 先走到自己這一側的樓梯口
		at.y = Deck.foot(s) + 2.0 if a.y > mid else Deck.FOOT.x - 2.0
	return at + s.beast - Deck.FEET


# 升級三選一：先湊到 3 把武器，之後優先把已經有的武器升上去、拿進化要配的被動，再來是其他被動
func choose(s: Sim) -> int:
	var best := 0
	var best_score := -1
	for i in s.picks.size():
		var p: String = s.picks[i]
		var score := 0
		if D.WEAPONS.has(p):
			score = 50 + 10 * s.weapons[p] if s.weapons.has(p) else (70 if s.weapons.size() < 3 else 40)
		else:
			score = PASSIVE_SCORE.get(p, 10)
			if not s.passives.has(p):
				for w in s.weapons:
					if D.EVOLVE_WITH.get(w, "") == p:
						score += 30  # 身上武器進化要配的被動, 優先拿
						break
		if score > best_score:
			best_score = score
			best = i
	return best
