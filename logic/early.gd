extends RefCounted
# D-061 提議中：提早開打。入夜前的備戰時, 巨獸前面的路上有一個綠圈; 沒倒下的人全部站進去, 滿 EARLY_TIME 秒就馬上入夜, 剩下的秒數換成車上的養分
# 和加碼 (logic/bet.gd) 分得開: 加碼在車尾、紫色、讓今晚變難; 這個在車頭、綠色、只是早一點開始

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Bet := preload("res://logic/bet.gd")
const Enemies := preload("res://logic/enemies.gd")


static func open(s: Sim) -> bool:
	return s.resting() == "dusk"


static func spot(s: Sim) -> Vector2:
	return Bet.dry(s, s.beast + D.EARLY_AT, 40.0)


# 現在開打可以拿多少養分
static func pay(s: Sim) -> int:
	return ceili(s.rest) * D.EARLY_FOOD


static func run(s: Sim, delta: float) -> void:
	if not open(s):
		s.early_t = 0.0
		return
	var here := Bet.crowd(s, spot(s))
	if here[0] == 0 or here[0] < here[1]:  # 和加碼一樣要全隊同意: 有一位不在圈裡就從頭算
		s.early_t = 0.0
		return
	s.early_t += delta
	if s.early_t < D.EARLY_TIME:
		return
	s.early_t = 0.0
	var food := pay(s)
	s.stored += food
	Enemies.announce(s, "提早開打！養分 +%d" % food, "rescue")
	s.rest = 0.0
	s.dusk()
