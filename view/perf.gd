extends CanvasLayer
# 效能量測模式：雙擊「量效能」(或 godot --path . -- perf) 會進來。一般啟動不會建立這個節點。
# 固定亂數種子直接開一局, 把場上的怪依序補到怪物上限的 1/3、2/3、全滿, 每段先暖機再量,
# 量完在畫面上顯示結果表, 同時寫到 user://perf_result.txt。
# 走的是真正的 sim.step 和真正的繪圖; 只是把條件固定住 (停在後期的夜晚、英雄和巨獸不會死、不跳升級和開箱)。

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Enemies := preload("res://logic/enemies.gd")

const SEED := 20260
const WARM := 2.0  # 每段先跑幾秒不記 (等怪走進來、畫面穩定)
const MEASURE := 8.0  # 每段量幾秒
const TARGET_MS := 1000.0 / 60.0  # 60 FPS 的一幀
const LOADOUT := ["飛刀", "旋斧", "落雷", "毒池"]  # 英雄帶的武器, 全部滿級進化
const ORBIT := 150.0  # 英雄繞著巨獸走的半徑 (不用人操作)
const SPAWN_REACH := Vector2(250, 700)  # 補怪的位置離巨獸多遠 (最近, 最遠), 大多在畫面內
const GEM_CAP := 400  # 地上的經驗寶石最多留幾顆, 不然每段的條件會越來越重
const OUT := "user://perf_result.txt"

var g: Node  # game.gd
var counts: Array[int] = []
var stage := -1  # 現在量第幾段; -1 = 還沒開始
var stage_at := 0  # 這一段開始的時間 (微秒)
var measuring := false
var last_frame := 0  # 上一幀開始的時間 (微秒)
var last_step := 0.0  # 上一幀 sim.step 花的毫秒
var frames := PackedFloat32Array()  # 這一段每一幀的毫秒
var steps := PackedFloat32Array()  # 這一段每一幀 sim.step 的毫秒
var enemy_sum := 0
var rows: Array[Dictionary] = []
var done := false
var done_at := 0
var headless := false
var vsync_was := DisplayServer.VSYNC_ENABLED
var status := Label.new()


# ---- 純計算 (tests/run_tests.gd 有測) ----

# 要量的幾段怪數: 怪物上限的 1/3、2/3、全滿
static func stages(cap: int) -> Array[int]:
	var out: Array[int] = []
	for i in [1, 2, 3]:
		var n: int = cap * i / 3
		if n > 0 and not out.has(n):
			out.append(n)
	return out


# 從一串幀時間 (毫秒) 算出平均、最慢 1% 的平均、最慢的一幀; step_ms 是同一批幀裡 sim.step 花的時間
static func stats(frame_ms: PackedFloat32Array, step_ms := PackedFloat32Array()) -> Dictionary:
	var out := {"frames": frame_ms.size(), "avg_ms": 0.0, "fps": 0.0, "low_ms": 0.0, "max_ms": 0.0, "step_ms": 0.0, "rest_ms": 0.0}
	if frame_ms.is_empty():
		return out
	var sum := 0.0
	for v in frame_ms:
		sum += v
	out.avg_ms = sum / frame_ms.size()
	out.fps = 1000.0 / out.avg_ms if out.avg_ms > 0.0 else 0.0
	var sorted := frame_ms.duplicate()
	sorted.sort()
	out.max_ms = sorted[sorted.size() - 1]
	var worst := maxi(1, ceili(sorted.size() * 0.01))  # 最慢的 1%, 至少 1 幀
	var low := 0.0
	for i in worst:
		low += sorted[sorted.size() - 1 - i]
	out.low_ms = low / worst
	if not step_ms.is_empty():
		var step_sum := 0.0
		for v in step_ms:
			step_sum += v
		out.step_ms = step_sum / step_ms.size()
	out.rest_ms = maxf(0.0, out.avg_ms - out.step_ms)
	return out


# 白話判讀: 怪最多那一段最慢 1% 的幀, 有沒有在 60 FPS 的 16.7 毫秒以內
static func verdict(count: int, low_ms: float) -> String:
	if low_ms <= TARGET_MS:
		return "判讀：%d 隻怪時，最慢 1%% 的幀是 %.1f 毫秒，有達到 60 FPS（16.7 毫秒以內）。" % [count, low_ms]
	return "判讀：%d 隻怪時，最慢 1%% 的幀是 %.1f 毫秒，沒有達到 60 FPS（要在 16.7 毫秒以內），最慢的時候大約 %d FPS。" % [count, low_ms, roundi(1000.0 / low_ms)]


# 平均 FPS 每一段都貼著螢幕更新率: 多半是垂直同步沒關掉, 量到的是螢幕的上限不是遊戲的上限
static func capped(list: Array, refresh: float) -> bool:
	if not refresh > 0.0 or list.is_empty():
		return false
	for r in list:
		if absf(r.fps - refresh) > refresh * 0.03:
			return false
	return true


static func row_text(r: Dictionary) -> String:
	return "%d 隻怪：平均 %.1f FPS（每幀 %.2f 毫秒）　最慢 1%% %.2f 毫秒　最慢一幀 %.2f 毫秒　遊戲邏輯 %.2f 毫秒　繪圖和其他 %.2f 毫秒　（量了 %d 幀，場上平均 %d 隻）" % [r.count, r.fps, r.avg_ms, r.low_ms, r.max_ms, r.step_ms, r.rest_ms, r.frames, r.enemies]


# ---- 量測流程 ----

func _init(game: Node) -> void:
	g = game
	layer = 10  # 蓋在所有畫面上面


func _ready() -> void:
	headless = DisplayServer.get_name() == "headless"
	counts = stages(D.ENEMY_CAP)
	status.add_theme_font_size_override("font_size", 18)
	status.add_theme_color_override("font_color", Color("f4ecd8"))
	status.add_theme_color_override("font_outline_color", Color(0.07, 0.05, 0.1))
	status.add_theme_constant_override("outline_size", 6)
	status.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 12)
	status.grow_horizontal = Control.GROW_DIRECTION_BOTH
	status.position.y = 64  # 上方中間是日夜計時, 放在它下面
	add_child(status)


# 固定條件開一局: 最後一天的夜晚 (怪的血量是後期的), 6 個塔位各一種滿級塔, 4 把進化武器
func begin() -> void:
	seed(SEED)
	var sim: Sim = g.sim
	sim.reset(SEED, {}, false, 0, [], "獵人", "普通")
	sim.night = true
	sim.day = D.NIGHTS_TO_WIN
	sim.events_done = ["包圍", "衝鋒隊"]  # 夜晚事件不要自己冒出來, 怪數由這裡控制
	sim.armor = 1.0  # 英雄不會受傷
	sim.weapons = {}
	for w in LOADOUT:
		if D.WEAPONS.has(w):
			sim.weapons[w] = D.WEAPON_MAX_LV
			sim.evolved[w] = true
	var kinds: Array = D.TOWERS.keys()
	for i in sim.slots:
		var t := Sim.Tower.new()
		t.kind = kinds[i % kinds.size()]
		t.slot = i
		t.lv = D.TOWER_MAX_LV
		sim.towers.append(t)
	g.last_reward = -1
	g.was_night = true
	g.clear_fx()
	if not headless:
		vsync_was = DisplayServer.window_get_vsync_mode()
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)  # 不關的話 FPS 會被螢幕更新率鎖住
	print("效能量測開始：共 %d 段，每段暖機 %d 秒、量 %d 秒" % [counts.size(), roundi(WARM), roundi(MEASURE)])
	next_stage()


func next_stage() -> void:
	stage += 1
	stage_at = Time.get_ticks_usec()
	measuring = false
	frames = PackedFloat32Array()
	steps = PackedFloat32Array()
	enemy_sum = 0
	status.text = "效能量測中（第 %d／%d 段：%d 隻怪）請不要切換視窗，大約還要 %d 秒" % [stage + 1, counts.size(), counts[stage], roundi((counts.size() - stage) * (WARM + MEASURE))]


# 每幀把條件固定住: 時間停在夜晚中段、不出波次和精英、英雄和巨獸滿血、怪補到這一段的數量
func hold(sim: Sim) -> void:
	sim.clock = D.NIGHT_LEN * 0.5
	sim.wave_cd = 999.0
	sim.fill_cd = 999.0
	sim.elite_done = true
	sim.beast_hp = sim.beast_max
	sim.hero_hp = sim.hero_max
	sim.down = 0.0
	sim.chests = []
	sim.pickups = []  # 震波、沙漏會讓怪數忽多忽少
	if sim.gems.size() > GEM_CAP:
		sim.gems = sim.gems.slice(sim.gems.size() - GEM_CAP)
	for i in counts[stage] - sim.enemies.size():
		sim.add_enemy(Enemies.night_kind(sim), sim.beast + Vector2.from_angle(sim.rng.randf() * TAU) * sim.rng.randf_range(SPAWN_REACH.x, SPAWN_REACH.y))


# 英雄繞著巨獸走, 不用人操作
func move(sim: Sim) -> Vector2:
	var off := sim.hero - sim.beast
	if off.length() < 1.0:
		return Vector2.RIGHT
	return (off.orthogonal().normalized() + off.normalized() * (ORBIT - off.length()) / ORBIT).normalized()


# game.gd 的 _process 每幀呼叫這裡, 代替它自己的 sim.step
func step(delta: float) -> void:
	if done:
		return
	var now := Time.get_ticks_usec()
	if stage < 0:
		begin()
		last_frame = now
		return
	g.started = true
	g.town.visible = false
	g.main_menu.visible = false  # 視窗失去焦點時遊戲會自動暫停, 量測中不要停
	var elapsed := (now - stage_at) / 1000000.0
	if measuring:  # 上一幀從開始到現在 = 上一幀完整的時間 (邏輯 + 繪圖 + 等顯示卡)
		frames.append((now - last_frame) / 1000.0)
		steps.append(last_step)
		enemy_sum += g.sim.enemies.size()
		if elapsed >= WARM + MEASURE:
			finish_stage()
			if done:
				return
	elif elapsed >= WARM:
		measuring = true
	last_frame = now
	var sim: Sim = g.sim
	hold(sim)
	var before := Time.get_ticks_usec()
	sim.step(delta, move(sim))
	last_step = (Time.get_ticks_usec() - before) / 1000.0
	sim.picks = []  # 升級三選一和開箱畫面不要跳出來
	sim.loot = []
	sim.shelf = []


func finish_stage() -> void:
	var r := stats(frames, steps)
	r.count = counts[stage]
	r.enemies = roundi(float(enemy_sum) / maxi(1, frames.size()))
	rows.append(r)
	print(row_text(r))
	if stage + 1 < counts.size():
		next_stage()
	else:
		finish()


func finish() -> void:
	done = true
	done_at = Time.get_ticks_msec()
	var refresh := 0.0 if headless else DisplayServer.screen_get_refresh_rate()
	if not refresh > 0.0:  # 查不到時是負數或不是數字
		refresh = 0.0
	var size := DisplayServer.window_get_size()
	var card := RenderingServer.get_video_adapter_name()
	var head := PackedStringArray([
		"暗潮紀元：效能量測結果（%s）" % Time.get_datetime_string_from_system(false, true),
		"Godot %s　%s %s" % [Engine.get_version_info().string, OS.get_name(), OS.get_version()],
		"處理器：%s" % OS.get_processor_name(),
		"顯示卡：%s（%s）" % [card if card != "" else "無", RenderingServer.get_current_rendering_method() if not headless else "無畫面模式"],
		"解析度：%d × %d　螢幕更新率：%s" % [size.x, size.y, "%d Hz" % roundi(refresh) if refresh > 0.0 else "不明"],
		"條件：第 %d 天夜晚的怪、%d 座滿級塔、%d 把進化武器，每段暖機 %d 秒、量 %d 秒" % [D.NIGHTS_TO_WIN, g.sim.towers.size(), g.sim.weapons.size(), roundi(WARM), roundi(MEASURE)],
	])
	var tail := PackedStringArray([verdict(rows.back().count, rows.back().low_ms)])
	if headless:
		tail.append("注意：這次是無畫面模式，沒有真的繪圖，數字只能確認流程跑得完。")
	elif capped(rows, refresh):
		tail.append("注意：每一段的平均 FPS 都貼著螢幕更新率（%d Hz），可能是垂直同步沒有關掉，遊戲實際上可能跑得更快。" % roundi(refresh))
	var path := ProjectSettings.globalize_path(OUT)
	var body := PackedStringArray()
	for r in rows:
		body.append(row_text(r))
	var text := "\n".join(head) + "\n\n" + "\n".join(body) + "\n\n" + "\n".join(tail) + "\n"
	var file := FileAccess.open(OUT, FileAccess.WRITE)
	var saved := "結果已存到：%s" % path
	if file == null:
		saved = "結果檔寫不進去：%s" % path
	else:
		file.store_string(text)
		file.close()
	print("\n" + text + saved)
	if headless:
		get_tree().quit()
		return
	DisplayServer.window_set_vsync_mode(vsync_was)
	status.visible = false
	show_table(head, tail, saved)


# 結果畫面: 上面是電腦資訊, 中間是表, 下面是判讀和檔案位置
func show_table(head: PackedStringArray, tail: PackedStringArray, saved: String) -> void:
	var middle := CenterContainer.new()
	middle.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(middle)
	var box := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.06, 0.11, 0.94)
	style.border_color = Color("e0a84e")
	style.set_border_width_all(2)
	style.set_content_margin_all(24)
	box.add_theme_stylebox_override("panel", style)
	middle.add_child(box)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 14)
	box.add_child(stack)
	stack.add_child(label("\n".join(head), 16, Color("f4ecd8")))
	var grid := GridContainer.new()
	grid.columns = 7
	grid.add_theme_constant_override("h_separation", 26)
	grid.add_theme_constant_override("v_separation", 6)
	for title in ["怪數", "平均 FPS", "每幀毫秒", "最慢 1%", "最慢一幀", "遊戲邏輯", "繪圖和其他"]:
		grid.add_child(label(title, 17, Color("e0a84e")))
	for r in rows:
		for cell in ["%d 隻" % r.count, "%.1f" % r.fps, "%.2f" % r.avg_ms, "%.2f" % r.low_ms, "%.2f" % r.max_ms, "%.2f" % r.step_ms, "%.2f" % r.rest_ms]:
			grid.add_child(label(cell, 20, Color("f4ecd8")))
	stack.add_child(grid)
	stack.add_child(label("（後面五欄的單位是毫秒，越小越好；60 FPS 是每幀 16.7 毫秒）", 14, Color("b8b0c8")))
	stack.add_child(label("\n".join(tail), 18, Color("7dff6a") if rows.back().low_ms <= TARGET_MS else Color("ffb347")))
	stack.add_child(label(saved + "\n按任意鍵結束", 15, Color("f4ecd8")))


func label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


# 量測中按鍵都不交給遊戲 (不暫停、不蓋塔); 量完按任意鍵結束
func _input(event: InputEvent) -> void:
	if not (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton):
		return
	get_viewport().set_input_as_handled()
	if done and event.is_pressed() and not event.is_echo() and Time.get_ticks_msec() > done_at + 800:
		get_tree().quit()
