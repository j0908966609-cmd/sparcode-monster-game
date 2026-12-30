extends RefCounted
# 鏡頭: 平順地跟著英雄 (偏向巨獸一點); 3～4 人時放在所有人中間、拉遠到大家都裝得下; 2 人另外在 view/split.gd。
# 震動是來回晃幾下再停, 幅度有上限, 不是每幀亂跳 (那樣看久了會頭暈)。只管畫面, 不影響玩法

const Game := preload("res://game.gd")
const D := preload("res://data.gd")
const Cinema := preload("res://view/cinema.gd")
const Camp := preload("res://view/camp.gd")

const FOLLOW := 10.0  # 跟上目標的快慢 (越大越貼)
const ZOOM_PACE := 4.0
const SNAP := 600.0  # 目標一下子跳這麼遠 (新的一局、回城) 就直接切過去, 不要慢慢滑
const SHAKE_MAX := 5.0  # 最多晃幾個像素

static var at := Vector2.ZERO  # 鏡頭實際的位置 (還沒取整數)
static var zoom := 1.0
static var shake := 0.0  # 震動的相位


# 鏡頭該看哪裡、拉多遠 [位置, 倍率]
static func goal(g: Game) -> Array:
	var sim := g.sim
	if sim.party() == 1:
		var boss = Cinema.look_at(g, Time.get_ticks_msec() / 1000.0)
		if boss != null:  # 頭目剛出現: 拉遠, 把英雄和頭目一起框進來
			var gap: Vector2 = ((boss as Vector2) - sim.hero).abs() + Vector2(360, 300)
			var screen := g.get_viewport_rect().size
			return [sim.hero.lerp(boss, 0.5), clampf(minf(screen.x / gap.x, screen.y / gap.y), 0.55, 1.0)]
		return [sim.hero.lerp(sim.beast, D.CAM_LEAN), 1.0]
	# D-019 提議中: 鏡頭放在所有人中間, 拉遠到大家都裝得下 (最遠 0.5 倍); 倒下的人改看巨獸
	var box := Rect2(sim.beast if sim.down > 0.0 else sim.hero, Vector2.ZERO)
	for m in sim.mates:
		box = box.expand(sim.beast if m.down > 0.0 else m.hero)
	var span := box.size + Vector2(240, 240)
	var size := g.get_viewport_rect().size
	return [box.get_center(), clampf(minf(size.x / span.x, size.y / span.y), 0.5, 1.0)]


# 震動的位移。quake: sim.quake (0～12 左右); 回傳的位移不會超過 SHAKE_MAX
static func offset(quake: float, phase: float) -> Vector2:
	var reach := minf(quake * 0.45, SHAKE_MAX)
	return (Vector2(sin(phase * 43.0) * 0.6, sin(phase * 57.0 + 1.0)) * reach).round()


static func follow(g: Game, delta: float) -> void:
	shake += delta
	if Camp.seated():  # 選路前扎營: 鏡頭靠近營火 (營火在左邊, 右邊留給路線圖)
		g.split.rest()
		at = Camp.eye(g)
		zoom = Camp.ZOOM
		g.camera.position = at.round()
		g.camera.zoom = Vector2(zoom, zoom)
		g.camera.offset = Vector2.ZERO
		return
	if g.split.follow(g, delta, offset(maxf(g.sim.quake, g.fx.jolt) * g.settings.shake / 100.0, shake)):  # 2 人: 靠近共用一個畫面、走遠先拉遠、再遠切成兩半 (view/split.gd)
		at = g.camera.position
		zoom = g.camera.zoom.x
		return
	var want := goal(g)
	var target: Vector2 = want[0]
	if not g.started or at.distance_to(target) > SNAP:
		at = target
		zoom = want[1]
	else:
		at = at.lerp(target, 1.0 - exp(-FOLLOW * delta))
		zoom = lerpf(zoom, want[1], 1.0 - exp(-ZOOM_PACE * delta))
	g.camera.position = at.round()
	g.camera.zoom = Vector2(zoom, zoom)
	g.camera.offset = offset(maxf(g.sim.quake, g.fx.jolt) * g.settings.shake / 100.0, shake)
