extends RefCounted
# D-056 提議中：今晚自己加碼。入夜前的備戰時, 車尾外側冒出暗潮圖騰; 沒倒下的人全部站進圈裡, 滿 BET_TIME 秒加一級, 最多 BET_MAX 級
# 每級: 今晚的包圍多一些怪、多一隻精英 (logic/enemies.gd night_events), 撐到天亮多掉一個寶箱。沒加碼的晚上不抽任何亂數, 和原本完全一樣

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Terrain := preload("res://logic/terrain.gd")
const Enemies := preload("res://logic/enemies.gd")


# 現在能不能加碼: 只有備戰時; 最後一晚 (頭目) 不開放
static func open(s: Sim) -> bool:
	return s.resting() == "dusk" and s.day < D.NIGHTS_TO_WIN


# 圖騰 (圈的中心) 在哪: 車尾外側的路上, 跟著戰車等級的車長往後挪; 碰到河、湖就再往後
static func spot(s: Sim) -> Vector2:
	return dry(s, s.beast + Vector2(D.WAGON_BODY[s.wagon_lv].position.x, 0) + D.BET_AT, -40.0)


# at 這個圈碰到河、湖就沿著路一次挪 by, 挪到乾的地方 (提早開打的圈也用)
static func dry(s: Sim, at: Vector2, by: float) -> Vector2:
	while Terrain.wet(s, at, D.BET_REACH):
		at.x += by
	return at


# [站在圈裡的幾位, 沒倒下的幾位]。at: 圈的中心
static func crowd(s: Sim, at := spot(s)) -> Array[int]:
	var up: Array[Vector2] = []
	if s.down <= 0.0:
		up.append(s.hero)
	for m: Dictionary in s.mates:
		if m.down <= 0.0:
			up.append(m.hero)
	return [up.filter(func(p: Vector2) -> bool: return p.distance_to(at) < D.BET_REACH).size(), up.size()]


static func run(s: Sim, delta: float) -> void:
	if not open(s) or s.bet >= D.BET_MAX:
		s.bet_t = 0.0
		return
	var here := crowd(s)
	if here[0] == 0 or here[0] < here[1]:  # 要全隊同意: 有一位不在圈裡就從頭算
		s.bet_t = 0.0
		return
	s.bet_t += delta
	if s.bet_t >= D.BET_TIME:
		s.bet_t = 0.0
		s.bet += 1
		Enemies.announce(s, "加碼 %d 級！今晚更難" % s.bet)


# 天亮: 每級一個寶箱, 在圖騰原本的地方排成一排
static func pay(s: Sim) -> void:
	if s.bet == 0:
		return
	for i in s.bet:
		s.chests.append(spot(s) + Vector2((i - (s.bet - 1) / 2.0) * 50.0, 0))
	Enemies.announce(s, "撐過加碼了！寶箱 ×%d" % s.bet, "rescue")
	s.bet = 0
