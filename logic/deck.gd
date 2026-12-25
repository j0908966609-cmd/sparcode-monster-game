extends RefCounted
# 戰車的車身擋人 (D-055 提議中, 凱昀 12/25): 車很高, 不能直接穿過去; 要從車身中間的樓梯上下。後面同一個位置也有一把梯子, 所以可以從車上橫過去
# 只看位置, 不用另外記「在不在車上」: 地面、甲板、樓梯三塊是能走的, 夾在中間的車身不能走。座標都是相對巨獸位置的腳底

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")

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
const STEP := 6.0  # 一次最多走多遠就檢查一次 (跑很快也不會跳過車身)


static func block(s: Sim) -> Rect2:
	var r: Rect2 = D.WAGON_BODY[s.wagon_lv]
	return Rect2(r.position.x - 6.0, BACK, r.size.x + 12.0, FRONT - BACK)


static func deck(s: Sim) -> Rect2:
	var r: Rect2 = D.WAGON_BODY[s.wagon_lv]
	return Rect2(r.position.x + EDGE, DECK_Y.x, r.size.x - EDGE * 2.0, DECK_Y.y - DECK_Y.x)


static func stairs(s: Sim) -> Rect2:
	return Rect2(D.WAGON_STAIRS[s.wagon_lv] - HALF, FOOT.x, HALF * 2.0, FOOT.y - FOOT.x)


# 在車上 (甲板或樓梯)
static func aboard(s: Sim, p: Vector2) -> bool:
	return deck(s).has_point(p) or stairs(s).has_point(p)


static func can_stand(s: Sim, p: Vector2) -> bool:
	return not block(s).has_point(p) or aboard(s, p)


# 站的地方離地多高: 0 地面 ～ 1 甲板
static func rise(s: Sim, p: Vector2) -> float:
	var r: Rect2 = D.WAGON_BODY[s.wagon_lv]
	if p.y >= TOP.x and p.y <= 36.0 and p.x >= r.position.x and p.x <= r.end.x:
		return 1.0
	if absf(p.x - D.WAGON_STAIRS[s.wagon_lv]) > HALF:
		return 0.0
	return clampf(minf((p.y - FOOT.x) / (TOP.x - FOOT.x), (FOOT.y - p.y) / (FOOT.y - TOP.y)), 0.0, 1.0)


# 站在甲板上的人, 地面的怪搆不到, 改去咬車; 會飛的、會往上吐的才打得到。at: 英雄的位置。樓梯上還是搆得到
static func out_of_reach(s: Sim, at: Vector2, kind: String) -> bool:
	return kind != "飛蝠" and kind != "吐酸者" and deck(s).has_point(at + FEET - s.beast)


# 英雄從現在的位置走 by 這麼遠, 回傳走到哪。ride: 這一步戰車往右走了多少 (站在車上的人跟著走)
static func walk(s: Sim, by: Vector2, ride := 0.0) -> Vector2:
	var p := s.hero + FEET - s.beast
	if aboard(s, p + Vector2(ride, 0)):
		p.x += ride
	p = settle(s, p)
	var lane: float = D.WAGON_STAIRS[s.wagon_lv]
	if aboard(s, p) and not deck(s).has_point(p):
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
	var r := block(s)
	var on := deck(s)
	var best := p.clamp(on.position, on.end - Vector2(0.1, 0.1))
	for q: Vector2 in [Vector2(r.position.x - 0.1, p.y), Vector2(r.end.x, p.y), Vector2(p.x, r.position.y - 0.1), Vector2(p.x, r.end.y)]:
		if p.distance_squared_to(q) < p.distance_squared_to(best):
			best = q
	return best
