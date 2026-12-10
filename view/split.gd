extends RefCounted
# 2 人的鏡頭 (D-019 提議中): 兩人靠近時共用一個畫面 (鏡頭在兩人中間, 不拉遠);
# 離太遠就把螢幕切成左右兩半, 左半跟著 1P、右半跟著 2P; 再靠近就合回來。1 人和 3～4 人不走這裡 (view/cam.gd)。
# 做法: 左半就是原本的主畫面 (主鏡頭往右偏半個半邊, 讓 1P 落在左半的正中間);
# 右半是另一個小畫面 (SubViewport) 用自己的鏡頭看同一個世界, 貼在螢幕右半。世界只畫一次, 兩個畫面各看各的。
# 倒下的人那一半改看巨獸 (他會在那裡復活, 也看得到巨獸有沒有危險); 另一個人就在巨獸旁邊的話自然會合回共用畫面。
# 只管畫面, 不影響玩法

const Game := preload("res://game.gd")
const Cam := preload("res://view/cam.gd")
const UI := preload("res://view/ui.gd")

# 分割和合併的門檻 (兩人的左右距離、上下距離, 佔畫面寬高的比例; 1280×800 時是 640、500 和 512、400)。
# 分割的比合併的大一截, 在門檻附近走來走去才不會一直切。
# 左右取半個畫面寬: 共用時每個人離畫面邊緣至少還有四分之一個畫面, 和分割後自己那一半看得到的一樣遠
const APART := Vector2(0.5, 0.625)
const TOGETHER := Vector2(0.4, 0.5)
const SLIDE := 0.45  # 分開、合起來的過場幾秒
const FAR := Vector2(2400, 1800)  # 兩半的鏡頭離這麼遠 (左右或上下): 地面分兩次各鋪各的, 不鋪中間那一大片

var live := false  # 這一幀之前就在管鏡頭了 (false = 剛接手, 直接切到位, 不要慢慢滑)
var on := false  # 現在算分割還是共用 (過場還沒跑完也算)
var blend := 0.0  # 過場跑到哪: 0 = 共用, 1 = 分割
var mid := Vector2.ZERO  # 平順跟著的三個點: 兩人中間、1P、2P
var spots: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]

var view := SubViewport.new()  # 右半的畫面
var cam := Camera2D.new()  # 右半的鏡頭
var probe := Camera2D.new()  # 不拍東西的假鏡頭: 分割時繪圖程式用它判斷「畫面外不畫」, 範圍涵蓋兩半 (見 eye)
var shown := TextureRect.new()  # 把右半的畫面貼到螢幕上
var line := Control.new()  # 中間的分隔線


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:  # 沒接到畫面上就丟掉的 (測試): 節點要自己收掉
		var nodes: Array = [cam, view, probe, shown, line]
		for node in nodes:
			if is_instance_valid(node) and node.get_parent() == null:
				node.free()


# ---- 純計算 (tests/run_tests.gd 有測) ----

# 該不該分割。was: 現在是不是分割; a、b: 兩人的位置; size: 畫面大小
static func apart(was: bool, a: Vector2, b: Vector2, size: Vector2) -> bool:
	var gap := (b - a).abs()
	var limit := size * (TOGETHER if was else APART)
	return gap.x > limit.x or gap.y > limit.y


# 左右兩半在螢幕上的位置
static func panes(size: Vector2) -> Array[Rect2]:
	return [Rect2(0, 0, size.x / 2.0, size.y), Rect2(size.x / 2.0, 0, size.x / 2.0, size.y)]


# 兩半各自的正中間要看世界的哪裡 [左, 右]。k = 0: 兩半拼起來剛好是以 middle 為中心的一個畫面; k = 1: 左半看 a, 右半看 b
static func focus(middle: Vector2, a: Vector2, b: Vector2, size: Vector2, k: float) -> Array[Vector2]:
	var quarter := Vector2(size.x / 4.0, 0)
	return [(middle - quarter).lerp(a, k), (middle + quarter).lerp(b, k)]


# 世界座標 → 螢幕座標: pane 這一塊的正中間看著世界的 eye (不縮放)
static func place(world: Vector2, eye: Vector2, pane: Rect2) -> Vector2:
	return pane.get_center() + world - eye


# 每幀更新要不要分割、過場、三個平順跟著的點。a、b: 兩人要看的位置; cut: 直接切到位
func plan(a: Vector2, b: Vector2, size: Vector2, delta: float, cut := false) -> void:
	cut = cut or not live
	on = apart(on and live, a, b, size)
	live = true
	var goal := 1.0 if on else 0.0
	blend = goal if cut else move_toward(blend, goal, delta / SLIDE)
	var pace := 1.0 - exp(-Cam.FOLLOW * delta)
	mid = glide(mid, (a + b) / 2.0, pace, cut)
	spots[0] = glide(spots[0], a, pace, cut)
	spots[1] = glide(spots[1], b, pace, cut)


static func glide(from: Vector2, to: Vector2, pace: float, cut: bool) -> Vector2:
	return to if cut or from.distance_to(to) > Cam.SNAP else from.lerp(to, pace)


# 過場的進度 (慢進慢出): 0 = 完全共用, 1 = 完全分割
func mix() -> float:
	return smoothstep(0.0, 1.0, blend)


func eyes(size: Vector2) -> Array[Vector2]:
	return focus(mid, spots[0], spots[1], size, mix())


# ---- 接到畫面上 ----

# 在 game._ready 呼叫一次。back: 夜晚暗幕那一層 (右半的畫面要在暗幕下面, 分隔線在暗幕上面)
func setup(g: Game, back: CanvasLayer) -> void:
	view.disable_3d = true
	view.gui_disable_input = true
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	view.size_2d_override_stretch = true
	g.add_child(view)
	view.world_2d = g.get_viewport().world_2d  # 和主畫面看同一個世界
	view.add_child(cam)
	probe.enabled = false
	g.add_child(probe)
	shown.texture = view.get_texture()
	shown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shown.stretch_mode = TextureRect.STRETCH_SCALE
	shown.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shown.visible = false
	back.add_child(shown)
	back.move_child(shown, 0)
	line.set_anchors_preset(Control.PRESET_FULL_RECT)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.draw.connect(draw_line)
	back.add_child(line)


# 每幀由 view/cam.gd 呼叫。回傳 true: 這一局是 2 人, 鏡頭已經擺好; false: 不是 2 人 (或在城鎮), 照原本的鏡頭
func follow(g: Game, delta: float, quake: Vector2) -> bool:
	var sim := g.sim
	if sim.party() != 2 or g.town.visible:
		rest()
		return false
	var size := g.get_viewport_rect().size
	var mate: Dictionary = sim.mates[0]
	plan(sim.beast if sim.down > 0.0 else sim.hero, sim.beast if mate.down > 0.0 else mate.hero, size, delta, not g.started)
	var eye := eyes(size)
	var right := panes(size)[1]
	g.camera.zoom = Vector2.ONE
	g.camera.offset = quake
	g.camera.position = (eye[0] + Vector2(size.x / 4.0, 0)).round()  # 左半的正中間在主畫面正中間往左四分之一個畫面
	cam.position = eye[1].round()
	cam.offset = quake
	var active := blend > 0.0
	if active:
		var dots := Vector2i((right.size * g.get_viewport().get_stretch_transform().get_scale()).round())  # 照視窗實際的像素, 視窗放大縮小時右半才和左半一樣清楚
		if view.size != dots:
			view.size = dots
		view.size_2d_override = Vector2i(right.size)
		shown.position = right.position
		shown.size = right.size
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if active else SubViewport.UPDATE_DISABLED
	if active != shown.visible or active:
		line.queue_redraw()
	shown.visible = active
	return true


# 不是 2 人: 關掉右半的畫面
func rest() -> void:
	if not live:
		return
	live = false
	on = false
	blend = 0.0
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	shown.visible = false
	line.queue_redraw()


func active() -> bool:  # 現在螢幕是不是切成兩半 (包含正在分開、正在合起來)
	return blend > 0.0


# 分隔線: 細細一條, 跟著過場淡入淡出
func draw_line() -> void:
	if not active():
		return
	var k := mix()
	var x := roundf(line.size.x / 2.0)
	line.draw_rect(Rect2(x - 3, 0, 6, line.size.y), Color(UI.WELL, 0.9 * k))
	line.draw_rect(Rect2(x - 1, 0, 2, line.size.y), Color(UI.BRONZE, k))


# ---- 給其他畫面程式問的 ----

# 第 who 位玩家 (0 = 1P) 的畫面佔螢幕的哪一塊。沒分割就是整個螢幕
func pane(g: Game, who: int) -> Rect2:
	var size := g.get_viewport_rect().size
	return panes(size)[mini(who, 1)] if active() else Rect2(Vector2.ZERO, size)


# 世界座標 → 螢幕座標, 照第 who 位玩家那一半的鏡頭。跟著角色走的介面 (升級小框) 用這個才會落在自己那半邊
func to_screen(g: Game, world: Vector2, who: int) -> Vector2:
	if not active():
		return g.get_viewport().get_canvas_transform() * world
	var size := g.get_viewport_rect().size
	if who == 0:
		return place(world, g.camera.position + g.camera.offset, Rect2(Vector2.ZERO, size))
	return place(world, cam.position + cam.offset, panes(size)[1])


# 螢幕上的每一塊畫面 [螢幕上的範圍, 正中間看著世界的哪裡]: 平常一塊, 分割時左右各一塊。畫面外的東西指方向用
func sights(g: Game) -> Array:
	var size := g.get_viewport_rect().size
	if not active():
		return [[Rect2(Vector2.ZERO, size), g.camera.position]]
	var both := panes(size)
	return [[both[0], g.camera.position - Vector2(size.x / 4.0, 0)], [both[1], cam.position]]


# 繪圖程式判斷「畫面外不畫」時要看的鏡頭。平常就是主鏡頭;
# 分割時世界只畫一次、兩半都要看得到, 所以換成一台範圍涵蓋兩半的假鏡頭 (位置在兩半中間, 倍率縮到兩半都裝得下)
func eye(g: Game) -> Camera2D:
	if not active():
		return g.camera
	var size := g.get_viewport_rect().size
	var half := Vector2(size.x / 4.0, size.y / 2.0)
	var left := g.camera.position - Vector2(size.x / 4.0, 0)
	var all := Rect2(left - half, half * 2.0).merge(Rect2(cam.position - half, half * 2.0))
	probe.position = all.get_center()
	var fit := minf(1.0, minf(size.x / all.size.x, size.y / all.size.y))
	probe.zoom = Vector2(fit, fit)
	probe.offset = g.camera.offset
	return probe


# 鋪地面時要看的鏡頭: 地面是照範圍一格一格鋪的, 兩半離很遠時涵蓋兩半的範圍會很大, 改成一半鋪一次
func grounds(g: Game) -> Array[Camera2D]:
	if active():
		var gap := (cam.position - g.camera.position).abs()
		if gap.x >= FAR.x or gap.y >= FAR.y:
			return [g.camera, cam]
	return [eye(g)]
