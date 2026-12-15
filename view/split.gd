extends RefCounted
# 2 人的鏡頭 (D-019 提議中): 兩人靠近時共用一個畫面 (鏡頭在兩人中間);
# 走遠一點先把鏡頭拉遠 (最遠 ZOOM_OUT 倍), 拉到底還裝不下才用一條斜線把螢幕切成兩塊, 線的方向跟著兩人的相對位置轉: 誰在左上, 他那一塊就在左上。
# 所以每個人的畫面永遠在「他實際所在的那一側」, 不會出現人在右邊、畫面卻在左邊。1 人和 3～4 人不走這裡 (view/cam.gd)。
# 做法: 兩個鏡頭都是整個螢幕大。1P 的是原本的主畫面; 2P 的是另一個小畫面 (SubViewport) 用自己的鏡頭看同一個世界,
# 蓋在主畫面上, 只露出分割線靠 2P 那一側。世界只畫一次, 兩個畫面各看各的。
# 剛好到分割門檻時兩個鏡頭看的是同一個地方, 所以分開、合起來都是連續的, 不用過場。
# 分割後兩個畫面維持拉遠的倍率 (分割當下不用再縮放, 畫面才不會跳)。
# 倒下的人那一塊改看巨獸 (他會在那裡復活, 也看得到巨獸有沒有危險)。
# 只管畫面, 不影響玩法

const Game := preload("res://game.gd")
const Cam := preload("res://view/cam.gd")
const UI := preload("res://view/ui.gd")

const REACH := Vector2(0.32, 0.25)  # 凱昀 12/15: 太早分割, 影響操作 -> 左右 0.25 改 0.32 (上下畫面矮, 再大人會貼邊), 加上 ZOOM_OUT 0.7 改 0.6: 左右約離一個畫面寬才分; 分割後每個人離螢幕正中間多遠 (佔畫面寬高的比例): 兩人的距離超過這個的兩倍就分割
const ZOOM_OUT := 0.6  # 共用畫面最多拉遠到這個倍率, 再遠才分割 (分割後兩個畫面也是這個倍率)
const FADE := 0.15  # 超過門檻這麼多 (比例) 分隔線才完全浮現
const FAR := Vector2(2400, 1800)  # 兩個鏡頭離這麼遠 (左右或上下): 地面分兩次各鋪各的, 不鋪中間那一大片
const MASK := """
shader_type canvas_item;
uniform vec2 view_size = vec2(1280.0, 800.0);
uniform vec2 normal = vec2(1.0, 0.0);
void fragment() {
	if (dot(UV * view_size - view_size * 0.5, normal) < 0.0) {
		discard;
	}
	COLOR = texture(TEXTURE, UV);
}
"""

var live := false  # 這一幀之前就在管鏡頭了 (false = 剛接手, 直接切到位, 不要慢慢滑)
var spots: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]  # 平順跟著 1P、2P 的兩個點
var screen := Vector2(1280, 800)  # 上一次算的時候畫面多大

var view := SubViewport.new()  # 2P 的畫面
var cam := Camera2D.new()  # 2P 的鏡頭
var probe := Camera2D.new()  # 不拍東西的假鏡頭: 分割時繪圖程式用它判斷「畫面外不畫」, 範圍涵蓋兩個畫面 (見 eye)
var shown := TextureRect.new()  # 把 2P 的畫面貼到螢幕上 (只露出分割線靠 2P 那一側)
var line := Control.new()  # 分隔線


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:  # 沒接到畫面上就丟掉的 (測試): 節點要自己收掉
		var nodes: Array = [cam, view, probe, shown, line]
		for node in nodes:
			if is_instance_valid(node) and node.get_parent() == null:
				node.free()


# ---- 純計算 (tests/run_tests.gd 有測) ----

# 兩人離多遠, 用分割門檻當單位: 1 以下共用, 超過 1 分割。上下比左右早分 (畫面比較矮)
static func ratio(a: Vector2, b: Vector2, size: Vector2) -> float:
	return ((b - a) / 2.0 / (size * REACH)).length()


# 分割後 2P 在螢幕上離正中間的位移 (1P 是反方向): 朝著「1P → 2P」的方向。兩人疊在一起時回傳零
static func lean(a: Vector2, b: Vector2, size: Vector2) -> Vector2:
	var n := ratio(a, b, size)
	return (b - a) / 2.0 / n if n > 0.0 else Vector2.ZERO


# 兩個鏡頭的正中間要看世界的哪裡 [1P 的, 2P 的]。共用時兩個都看兩人中間; 分割時各自把自己的人放在離正中間 lean 的地方
static func focus(a: Vector2, b: Vector2, size: Vector2) -> Array[Vector2]:
	if ratio(a, b, size) <= 1.0:
		return [(a + b) / 2.0, (a + b) / 2.0]
	var off := lean(a, b, size)
	return [a + off, b - off]


# 分隔線 (過螢幕正中間) 的法線, 指向 2P 那一側
static func normal(a: Vector2, b: Vector2, size: Vector2) -> Vector2:
	var off := lean(a, b, size)
	return off.normalized() if off != Vector2.ZERO else Vector2.RIGHT


# 分隔線浮現的程度: 0 = 共用, 1 = 完全分割
static func strength(a: Vector2, b: Vector2, size: Vector2) -> float:
	return clampf((ratio(a, b, size) - 1.0) / FADE, 0.0, 1.0)


# 螢幕上的點 at 是不是在第 who 位玩家 (0 = 1P) 那一側
static func owns(at: Vector2, who: int, size: Vector2, toward: Vector2) -> bool:
	var d := (at - size / 2.0).dot(toward)
	return d >= 0.0 if who > 0 else d < 0.0


# 世界座標 → 螢幕座標: 整個螢幕的正中間看著世界的 eye, 倍率 z
static func place(world: Vector2, eye: Vector2, size: Vector2, z := 1.0) -> Vector2:
	return size / 2.0 + (world - eye) * z


# 鏡頭倍率: 兩人在原本的畫面裝得下就是 1; 裝不下就拉遠到剛好裝得下, 最遠 ZOOM_OUT (再遠就分割)
static func zoom_for(a: Vector2, b: Vector2, size: Vector2) -> float:
	var n := ratio(a, b, size)
	return clampf(1.0 / n, ZOOM_OUT, 1.0) if n > 0.0 else 1.0


# 每幀更新兩個平順跟著的點。a、b: 兩人要看的位置; cut: 直接切到位
func plan(a: Vector2, b: Vector2, size: Vector2, delta: float, cut := false) -> void:
	cut = cut or not live
	live = true
	screen = size
	var pace := 1.0 - exp(-Cam.FOLLOW * delta)
	spots[0] = glide(spots[0], a, pace, cut)
	spots[1] = glide(spots[1], b, pace, cut)


static func glide(from: Vector2, to: Vector2, pace: float, cut: bool) -> Vector2:
	return to if cut or from.distance_to(to) > Cam.SNAP else from.lerp(to, pace)


func zoom() -> float:  # 現在兩個鏡頭的倍率
	return zoom_for(spots[0], spots[1], screen) if live else 1.0


func seen() -> Vector2:  # 一個畫面看得到世界多大 (拉遠時比螢幕大)
	return screen / zoom()


func mix() -> float:  # 分隔線浮現的程度
	return strength(spots[0], spots[1], seen()) if live else 0.0


func eyes() -> Array[Vector2]:
	return focus(spots[0], spots[1], seen())


func toward() -> Vector2:  # 分隔線的法線, 指向 2P 那一側
	return normal(spots[0], spots[1], seen())


func active() -> bool:  # 現在螢幕是不是切成兩塊
	return live and ratio(spots[0], spots[1], screen) * ZOOM_OUT > 1.0  # 拉到最遠還裝不下 (不用 seen(): 還在拉遠時它剛好等於門檻, 浮點誤差會亂跳)


# ---- 接到畫面上 ----

# 在 game._ready 呼叫一次。back: 夜晚暗幕那一層 (2P 的畫面要在暗幕下面, 分隔線在暗幕上面)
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
	var shader := Shader.new()
	shader.code = MASK
	var mat := ShaderMaterial.new()
	mat.shader = shader
	shown.material = mat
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
	var eye := eyes()
	var z := Vector2(zoom(), zoom())
	g.camera.zoom = z
	cam.zoom = z
	g.camera.offset = quake
	g.camera.position = eye[0].round()
	cam.position = eye[1].round()
	cam.offset = quake
	var on := active()
	if on:
		var dots := Vector2i((size * g.get_viewport().get_stretch_transform().get_scale()).round())  # 照視窗實際的像素, 視窗放大縮小時 2P 的畫面才和 1P 的一樣清楚
		if view.size != dots:
			view.size = dots
		view.size_2d_override = Vector2i(size)
		shown.position = Vector2.ZERO
		shown.size = size
		var mat := shown.material as ShaderMaterial
		mat.set_shader_parameter("view_size", size)
		mat.set_shader_parameter("normal", toward())
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	if on or shown.visible:
		line.queue_redraw()
	shown.visible = on
	return true


# 不是 2 人: 關掉 2P 的畫面
func rest() -> void:
	if not live:
		return
	live = false
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	shown.visible = false
	line.queue_redraw()


# 分隔線: 細細一條過螢幕正中間, 剛分開時淡淡的, 離越遠越清楚
func draw_line() -> void:
	if not active():
		return
	var k := mix()
	var along := toward().orthogonal() * (line.size.length() / 2.0 + 8.0)
	var mid := line.size / 2.0
	line.draw_line(mid - along, mid + along, Color(UI.WELL, 0.9 * k), 6.0)
	line.draw_line(mid - along, mid + along, Color(UI.BRONZE, k), 2.0)


# ---- 給其他畫面程式問的 ----

# 世界座標 → 螢幕座標, 照第 who 位玩家的鏡頭。跟著角色走的介面 (升級小框) 用這個才會落在自己那一側
func to_screen(g: Game, world: Vector2, who: int) -> Vector2:
	if not active():
		return g.get_viewport().get_canvas_transform() * world
	var size := g.get_viewport_rect().size
	if who == 0:
		return place(world, g.camera.position + g.camera.offset, size, zoom())
	return place(world, cam.position + cam.offset, size, zoom())


# 世界上的點, 第 who 位玩家現在看不看得到 (在螢幕內, 分割時還要在他那一側)。margin: 離螢幕邊緣多近就不算
func sees(g: Game, world: Vector2, who: int, margin := 0.0) -> bool:
	var size := g.get_viewport_rect().size
	var at := to_screen(g, world, who)
	if not Rect2(Vector2.ZERO, size).grow(-margin).has_point(at):
		return false
	return not active() or owns(at, who, size, toward())


# 螢幕上的每一個畫面 [螢幕上的範圍, 正中間看著世界的哪裡]: 平常一個, 分割時 1P、2P 各一個 (都是整個螢幕大, 各露出自己那一側)
func sights(g: Game) -> Array:
	var all := Rect2(Vector2.ZERO, g.get_viewport_rect().size)
	if not active():
		return [[all, g.camera.position]]
	return [[all, g.camera.position], [all, cam.position]]


# 繪圖程式判斷「畫面外不畫」時要看的鏡頭。平常就是主鏡頭;
# 分割時世界只畫一次、兩個畫面都要看得到, 所以換成一台範圍涵蓋兩個畫面的假鏡頭 (位置在兩個鏡頭中間, 倍率縮到都裝得下)
func eye(g: Game) -> Camera2D:
	if not active():
		return g.camera
	var size := g.get_viewport_rect().size
	var seen := size / zoom()
	var all := Rect2(g.camera.position - seen / 2.0, seen).merge(Rect2(cam.position - seen / 2.0, seen))
	probe.position = all.get_center()
	var fit := minf(zoom(), minf(size.x / all.size.x, size.y / all.size.y))
	probe.zoom = Vector2(fit, fit)
	probe.offset = g.camera.offset
	return probe


# 鋪地面時要看的鏡頭: 地面是照範圍一格一格鋪的, 兩個鏡頭離很遠時涵蓋兩個的範圍會很大, 改成一個鋪一次
func grounds(g: Game) -> Array[Camera2D]:
	if active():
		var gap := (cam.position - g.camera.position).abs()
		if gap.x >= FAR.x or gap.y >= FAR.y:
			return [g.camera, cam]
	return [eye(g)]
