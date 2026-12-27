extends RefCounted
# 戰車的車身擋人 (D-055 提議中, 凱昀 12/25): 車很高, 不能直接穿過去; 要從車身中間的樓梯上下。後面同一個位置也有一把梯子, 所以可以從車上橫過去
# 只看位置, 不用另外記「在不在車上」: 地面、甲板、樓梯三塊是能走的, 夾在中間的車身不能走。座標都是相對巨獸位置的腳底

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Terrain := preload("res://logic/terrain.gd")

const FEET := Vector2(0, 16)  # 英雄的位置是身體中間, 腳底在下面 16
const BACK := -98.0  # 車後面: 站在這才不會踩在後面的欄杆上
const FRONT := 156.0  # 車前面: 輪子的前面
const DECK_Y := Vector2(-46, 36)  # 甲板上能站的前後範圍; 每一格塔位都搆得到
const EDGE := 14.0  # 甲板左右留給欄杆的
const HALF := 12.0  # 樓梯半寬 (腳底中間可以偏多少)
const FOOT := Vector2(-106, 166)  # 後面梯子、前面樓梯踩到地的地方
const TOP := Vector2(-64, 60)  # 後面、前面的甲板邊
const CATCH := 40.0  # 往車子走、離樓梯這麼近時自己滑過去對準
const SLOW := 0.6  # 爬樓梯的速度
const HIGH := 78.0  # 甲板離地多高 (世界單位)
const CLEAR := 28.0  # 落地的地方離樹、石頭、晶簇至少這麼遠
# 拉車的巨獸也擋人, 從旁邊的梯子爬到背上的平台 (D-072 提議中)。平台、梯子的位置照 assets/voxel/make_voxel.py 的 deck(); 梯子只有前面有, 往其他邊推欄杆可以跳下去
const BULK := Rect2(246, -98, 230, 222)
const SADDLE := Rect2(302, -88, 124, 58)  # 離 BULK 每一邊都要超過 STEP, 不然一步就跨出去掉到地上
const LADDER := 378.0  # 梯子在哪
const LADDER_FOOT := 126.0
const SADDLE_HIGH := 144.0  # 平台離地多高
const STEP := 6.0  # 一次最多走多遠就檢查一次 (跑很快也不會跳過車身)


static func trim(s: Sim) -> float:  # 小車比較窄: 前面的東西都往後這麼多 (上面的數字是大車的)
	return D.WAGON_TRIM[s.wagon_lv]


static func foot(s: Sim) -> float:  # 前面樓梯踩到地的地方
	return FOOT.y - trim(s)


static func block(s: Sim) -> Rect2:
	var r: Rect2 = D.WAGON_BODY[s.wagon_lv]
	return Rect2(r.position.x - 6.0, BACK, r.size.x + 12.0, FRONT - trim(s) - BACK)


static func deck(s: Sim) -> Rect2:
	var r: Rect2 = D.WAGON_BODY[s.wagon_lv]
	return Rect2(r.position.x + EDGE, DECK_Y.x, r.size.x - EDGE * 2.0, DECK_Y.y - trim(s) - DECK_Y.x)


static func stairs(s: Sim) -> Rect2:
	return Rect2(D.WAGON_STAIRS[s.wagon_lv] - HALF, FOOT.x, HALF * 2.0, foot(s) - FOOT.x)


# 在車上 (甲板或樓梯)
static func aboard(s: Sim, p: Vector2) -> bool:
	return deck(s).has_point(p) or stairs(s).has_point(p) or on_beast(p)


static func on_beast(p: Vector2) -> bool:  # 在巨獸背上或梯子上
	return SADDLE.has_point(p) or p.y >= SADDLE.end.y and p.y < LADDER_FOOT and absf(p.x - LADDER) <= HALF


static func on_top(s: Sim, p: Vector2) -> bool:  # 甲板或巨獸背上 (不算樓梯)
	return deck(s).has_point(p) or SADDLE.has_point(p)


static func lane_of(s: Sim, p: Vector2) -> float:  # 離哪一道樓梯近
	return LADDER if p.x >= BULK.position.x else D.WAGON_STAIRS[s.wagon_lv]


static func can_stand(s: Sim, p: Vector2) -> bool:
	return not block(s).has_point(p) and not BULK.has_point(p) or aboard(s, p)


# 站的地方離地多高: 0 地面 ～ 1 甲板 (巨獸背上比甲板高, 大於 1)
static func rise(s: Sim, p: Vector2) -> float:
	if on_beast(p):
		return clampf((LADDER_FOOT - p.y) / (LADDER_FOOT - SADDLE.end.y), 0.0, 1.0) * SADDLE_HIGH / HIGH
	var r: Rect2 = D.WAGON_BODY[s.wagon_lv]
	if p.y >= TOP.x and p.y <= DECK_Y.y - trim(s) and p.x >= r.position.x and p.x <= r.end.x:
		return 1.0
	if absf(p.x - D.WAGON_STAIRS[s.wagon_lv]) > HALF:
		return 0.0
	return clampf(minf((p.y - FOOT.x) / (TOP.x - FOOT.x), (foot(s) - p.y) / (FOOT.y - TOP.y)), 0.0, 1.0)


# 站在甲板上的人, 地面的怪搆不到, 改去咬車; 會飛的、會往上吐的才打得到。at: 英雄的位置。樓梯上還是搆得到
static func out_of_reach(s: Sim, at: Vector2, kind: String) -> bool:
	return kind != "飛蝠" and kind != "吐酸者" and on_top(s, at + FEET - s.beast)


# 英雄從現在的位置走 by 這麼遠, 回傳走到哪。ride: 這一步戰車往右走了多少 (站在車上的人跟著走)
static func walk(s: Sim, by: Vector2, ride := 0.0) -> Vector2:
	var p := s.hero + FEET - s.beast
	if aboard(s, p + Vector2(ride, 0)):
		p.x += ride
	p = settle(s, p)
	var lane := lane_of(s, p)
	if aboard(s, p) and not on_top(s, p):
		by *= SLOW
	var n := maxi(1, ceili(by.length() / STEP))
	var d := by / n
	for i in n:
		if can_stand(s, p + d):
			p += d
			continue
		if can_stand(s, p + Vector2(d.x, 0)):
			p.x += d.x
		elif can_stand(s, p + Vector2(0, d.y)):
			p.y += d.y
		if absf(d.y) > absf(d.x) and absf(p.x - lane) < CATCH:
			var q := Vector2(move_toward(p.x, lane, d.length()), p.y)
			if can_stand(s, q):
				p = q
	return p + s.beast - FEET


# 人在車身裡 (車開過來、復活、隊友出場): 移到最近的甲板或車外
static func settle(s: Sim, p: Vector2) -> Vector2:
	if can_stand(s, p):
		return p
	var r := BULK if BULK.has_point(p) else block(s)
	var on := SADDLE if BULK.has_point(p) else deck(s)
	var best := p.clamp(on.position, on.end - Vector2(0.1, 0.1))
	for q: Vector2 in [Vector2(r.position.x - 0.1, p.y), Vector2(r.end.x, p.y), Vector2(p.x, r.position.y - 0.1), Vector2(p.x, r.end.y)]:
		if can_stand(s, q) and p.distance_squared_to(q) < p.distance_squared_to(best):
			best = q
	return best


# D-063 提議中: 在甲板邊一直往欄杆外推, 推滿 JUMP_PUSH 秒就跳下去。斜著推 (沿著欄杆走)、放開、換地方都重新算;
# 樓梯附近往前往後推是滑過去對準樓梯, 不是跳
static func lean(s: Sim, dir: Vector2, delta: float) -> void:
	var p := s.hero + FEET - s.beast
	if aboard(s, p + Vector2(s.ride, 0)):  # 戰車這一步已經往前走了, 人還沒跟上 (walk() 才會補)
		p.x += s.ride
	var side := absf(dir.x) > absf(dir.y)
	var out := Vector2(signf(dir.x), 0) if side else Vector2(0, signf(dir.y))
	if not on_top(s, p) or dir.length() < 0.5 or dir.dot(out) < dir.length() * 0.8 or can_stand(s, p + out * STEP) or not side and absf(p.x - lane_of(s, p)) < CATCH and (out.y > 0.0 or not SADDLE.has_point(p)):
		s.rail = 0.0
		return
	s.rail += delta
	if s.rail < D.JUMP_PUSH:
		return
	var to := landing(s, p, out)
	if to == Vector2.INF:
		return
	s.rail = 0.0
	s.air = D.JUMP_TIME
	s.air_from = p
	s.air_to = to
	s.sounds.append("axe")


# 往 out 那一邊跳會落在哪 (腳底, 相對巨獸); 正對面不行就沿著車邊往兩旁找, 都不行回傳 INF (例如車在河上: 不跳)
static func landing(s: Sim, p: Vector2, out: Vector2) -> Vector2:
	var r := (BULK if SADDLE.has_point(p) else block(s)).grow(8.0)
	var at := Vector2(r.position.x if out.x < 0.0 else r.end.x, p.y + HIGH) if out.x != 0.0 else Vector2(p.x, r.position.y if out.y < 0.0 else r.end.y)
	for i in 7:
		for turn: float in [1.0, -1.0]:
			var q := at + out.orthogonal().abs() * turn * i * 24.0
			if clear(s, q):
				return q
	return Vector2.INF


# 可以落地: 不在車、猛獁、水裡, 也不貼著樹、石頭、晶簇
static func clear(s: Sim, q: Vector2) -> bool:
	var land := q + s.beast + Vector2(D.BEAST_PACE * D.JUMP_TIME if s.ride > 0.0 else 0.0, 0)  # 車在開: 落地時車已經往前走了一段
	if block(s).has_point(q) or BULK.grow(6.0).has_point(q) or Terrain.wet(s, land, 0.0):
		return false
	for r: Rect2 in s.solids():
		if r.grow(8.0).has_point(land):
			return false
	var at := land - FEET
	for c in s.crystals:
		if at.distance_to(c.pos) < CLEAR:
			return false
	for k: Vector2i in s.woods:
		if at.distance_to(s.woods[k]) < CLEAR and s.cut.get(k, 1.0) > 0.0:
			return false
	return true


# 在空中: 跟著車算位置 (車在開也不會被車身撞進去), 落地前不聽按鍵
static func fly(s: Sim, delta: float) -> void:
	s.air = maxf(0.0, s.air - delta)
	s.hero = s.beast + s.air_from.lerp(s.air_to, 1.0 - s.air / D.JUMP_TIME) - FEET
	if s.air <= 0.0:
		s.sounds.append("chop")


# 現在這位英雄的腳離地多高 (0 地面 ～ 1 甲板; 跳下車時一路降到 0)
static func height(s: Sim) -> float:
	return s.air / D.JUMP_TIME * rise(s, s.air_from) if s.air > 0.0 else rise(s, s.hero + FEET - s.beast)


# 要去的地方在車上、或隔著車 (D-055 提議中): 先走到樓梯口, 再上下車。回傳現在該往哪走
static func way(s: Sim, goal: Vector2) -> Vector2:
	var a := s.hero + FEET - s.beast
	var b := goal + FEET - s.beast
	var on := deck(s)
	if block(s).has_point(b) and not stairs(s).has_point(b):  # 塔位在甲板邊: 站得到的最近那一點
		b = b.clamp(on.position, on.end - Vector2(0.1, 0.1))
	if BULK.has_point(b):
		b = settle(s, b) if not SADDLE.has_point(b) else Vector2(b.x, BULK.end.y + 2.0)
	var up := on.has_point(b)
	var round_it := false  # 隔著拉車的巨獸: 從牠前面繞
	for k in 9:
		round_it = round_it or BULK.grow(-2.0).has_point(a.lerp(b, k / 8.0))
	var nose := BULK.end.x + 14.0
	if round_it and up and a.x > BULK.position.x and a.y > BULK.position.y and a.y < BULK.end.y:  # 在巨獸前面要上車: 先走到路的下緣
		return Vector2(nose, BULK.end.y + 12.0) + s.beast - FEET
	if round_it and not aboard(s, a) and not up:
		return Vector2(nose, a.y if a.x < nose - 6.0 else b.y) + s.beast - FEET
	var body := block(s)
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
	if aboard(s, a):
		if not up:  # 下車: 先對準樓梯
			at = Vector2(lane, foot(s) + 12.0 if b.y > mid else FOOT.x - 12.0) if absf(a.x - lane) < HALF - 1.0 else Vector2(lane, a.y)
			if absf(a.x - lane) >= HALF - 1.0 and not on.has_point(a):
				at.y = mid
	elif absf(a.x - lane) > HALF - 1.0:  # 上車: 先走到自己這一側的樓梯口
		at.y = foot(s) + 2.0 if a.y > mid else FOOT.x - 2.0
	return at + s.beast - FEET
