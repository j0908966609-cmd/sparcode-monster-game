extends CanvasLayer
# 測試面板 (雙擊「測試版」才有; game.gd 的 lab)。規則在 logic/sandbox.gd, 這裡只管畫面和按鍵
# T 開關面板、N 跳到下一個時段、B 照上次的設定重開一局、G 不會死、F 換遊戲速度。面板開著時遊戲停住
# 設定存在 user://lab.cfg: 上次開局的設定、三格常用設定。和正常遊玩、破解版的存檔都分開

const D := preload("res://data.gd")
const Kit := preload("res://view/kit.gd")
const UI := preload("res://view/ui.gd")
const Sandbox := preload("res://logic/sandbox.gd")
const Meta := preload("res://logic/meta.gd")
const Camp := preload("res://view/camp.gd")
const Enemies := preload("res://logic/enemies.gd")
const Showcase := preload("res://logic/showcase.gd")
const Plate := preload("res://view/showplate.gd")
const Units := preload("res://view/units.gd")
const Alive := preload("res://view/alive.gd")
const Cinema := preload("res://view/cinema.gd")
const Burn := preload("res://view/burn.gd")

const FILE := "user://lab.cfg"
const TABS := ["進度", "招式", "數值", "場上", "王城", "展示"]
const SLOTS := 3
const SPEEDS := [0.25, 0.5, 1.0, 2.0, 4.0]
const PERCENTS := [25, 50, 75, 100, 125, 150, 200, 300, 500, 1000]
const AMOUNTS := [0, 10, 20, 50, 100, 200, 500, 1000, 5000, 9999]
const COUNTS := [1, 5, 10, 20, 50]
const TAG_AT := Vector2(14, 250)  # 戰鬥中的提示放左邊, 武器和被動的小圖底下: 上面中間是倒數和頭目的血條

var g: Node
var file := FILE  # 測試換成別的檔
var root := Control.new()
var body := VBoxContainer.new()
var foot := HBoxContainer.new()
var tabs := HBoxContainer.new()
var tag := Label.new()
var tab := 0
var plan := Sandbox.blank()  # 面板上正在改的設定
var was := Sandbox.blank()  # 打到一半打開面板時的樣子
var last := Sandbox.blank()  # 這一局現在套用的倍率 (從數字看不出來, 要記著)
var start := {}  # 上次開局的設定, 按 B 用這份重來
var slots: Array = []
var on := {"hero": false, "wagon": false, "clock": false, "quiet": false}
var speed := 1.0
var foe := "爬行者"
var foes := 10
var elite := false
var live: Array[Callable] = []  # 每個數字、按鈕怎麼照現在的設定更新
var held: Button  # 按住不放的 −／＋
var held_at := 0
const ASK := 1500  # 打到一半按 B, 幾毫秒內再按一次才重開
var ask_at := -ASK
var focus_was: Control
var demo: Showcase  # 正在招式展示場; 平常是 null
var demo_at := 0  # 開場的紙燒完、看得到畫面的時間: 這之後第一把才開始計時
var demo_set := Showcase.clean(null)  # 展示場的設定: 看哪幾級、每把幾秒、白天還是夜晚
var plate := Plate.new()


func _init(game: Node) -> void:
	g = game
	layer = 8


func _ready() -> void:
	load_file()
	if not FileAccess.file_exists(g.save_path):
		grant()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = UI.theme()
	root.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED  # 開發用的, 英文版也照樣寫中文 (不然會中英混在一起)
	tag.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	root.visible = false
	add_child(root)
	var veil := ColorRect.new()
	veil.color = Color(0.03, 0.02, 0.06, 0.6)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(veil)
	var middle := CenterContainer.new()
	middle.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(middle)
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", Kit.box(UI.BG, UI.BRONZE, 16.0))
	middle.add_child(box)
	var col := Kit.vbox(10)
	col.custom_minimum_size = Vector2(1180, 720)
	box.add_child(col)
	tabs.add_theme_constant_override("separation", 8)
	col.add_child(tabs)
	col.add_child(Kit.rule())
	body.add_theme_constant_override("separation", 10)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(body)
	foot.add_theme_constant_override("separation", 12)
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(foot)
	tag.add_theme_font_size_override("font_size", UI.SMALL)
	tag.add_theme_color_override("font_color", UI.BRIGHT)
	tag.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	tag.add_theme_constant_override("outline_size", 4)
	tag.add_theme_stylebox_override("normal", Kit.box(Color(0.05, 0.04, 0.08, 0.72), Color(UI.BRONZE, 0.7), 6.0))
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tag)
	plate.visible = false
	add_child(plate)


func _exit_tree() -> void:
	end_show()
	Engine.time_scale = 1.0


func opened() -> bool:
	return root.visible


func _process(_delta: float) -> void:
	if demo != null and not g.started:  # 從暫停頁放棄、回王城了
		end_show()
	plate.visible = demo != null and not opened() and not g.main_menu.visible
	if plate.visible:
		plate.update(root.size)
	tag.visible = not opened() and Camp.stage == "" and (g.started or not g.main_menu.visible)
	var more := PackedStringArray()
	for part: Array in [["hero", "英雄不會受傷"], ["wagon", "戰車不會壞"], ["clock", "時間停住"], ["quiet", "不出怪"]]:
		if on[part[0]]:
			more.append(part[1])
	if demo != null:
		more.clear()
	if speed != 1.0:
		more.append("速度 ×%s" % String.num(speed))
	tag.text = "測試版\nT 面板\nN 下一個時段\nG 不會死\nF 速度\n%s" % ("再按一次 B 重開" if asked() else "B 重開") if g.started else "測試版　T 測試面板　B 照上次的設定開局"
	if demo != null:
		tag.text = "招式展示場\n← → 換武器\n↑ ↓ 換等級\n空白鍵 %s\nN 換%s\nF 速度\nT 設定\n%s\nEsc 離開" % ["繼續輪流" if demo.paused else "停在這把", "白天" if demo.night else "夜晚", "再按一次 B 開局" if asked() else "B 離開並開局"]
	if not more.is_empty():
		tag.text += "\n\n" + "\n".join(more) if g.started else "　（" + "、".join(more) + "）"
	tag.reset_size()
	tag.position = Vector2(14, 14) if demo != null else TAG_AT if g.started else Vector2(14, root.size.y - 78.0)
	if is_instance_valid(held) and held.is_pressed() and Time.get_ticks_msec() > held_at:
		held_at = Time.get_ticks_msec() + 70
		held.pressed.emit()


# ---- 按鍵 ----

func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null:
		return
	if opened():
		get_viewport().set_input_as_handled()  # 後面的遊戲、選單收不到
	if not key.pressed or key.echo:
		return
	var code := key.physical_keycode
	if code == KEY_T or code == KEY_ESCAPE and opened():
		if opened():
			shut()
		else:
			show_panel()
	elif opened():
		return
	elif demo != null and not g.main_menu.visible and demo_key(code):
		pass
	elif code == KEY_F and (g.started or not g.main_menu.visible):
		set_speed(SPEEDS[(SPEEDS.find(speed) + 1) % SPEEDS.size()])
	elif code == KEY_B:
		if g.started and not asked():  # 打到一半: 連按兩下才重開, 免得不小心按到
			ask_at = Time.get_ticks_msec()
		elif g.started or not g.main_menu.visible or g.main_menu.current == "result":
			ask_at = -ASK
			restart()
	elif not g.started:
		return
	elif code == KEY_N:
		skip()
	elif code == KEY_G:
		var safe: bool = on.hero and on.wagon
		on.hero = not safe
		on.wagon = not safe
	else:
		return
	get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if not opened() or event is InputEventKey:
		return
	if event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B:
		shut()
	get_viewport().set_input_as_handled()


func asked() -> bool:
	return Time.get_ticks_msec() < ask_at + ASK


# ---- 開關 ----

func show_panel() -> void:
	focus_was = g.get_viewport().gui_get_focus_owner()
	if running():
		was = Sandbox.read(g.sim, last)
		plan = was.duplicate(true)
	else:
		plan = start.duplicate(true) if not start.is_empty() else Sandbox.blank()
	root.visible = true
	show_tab(tab)


func shut() -> void:
	root.visible = false
	held = null
	if is_instance_valid(focus_was) and focus_was.is_visible_in_tree():
		focus_was.grab_focus()


func running() -> bool:
	return g.started and g.sim.state == "play" and demo == null


func hold(delta: float) -> void:
	if demo != null:
		if Time.get_ticks_msec() < demo_at:
			demo.wear(demo.which, demo.lv)
		demo.hold(delta)
		if demo.changed:
			demo.changed = false
			g.clear_fx()
			Alive.marks.clear()  # 地上的焦痕
		return
	Sandbox.hold(g.sim, on, delta)


func fresh_run() -> void:  # 每開新的一局 (game.gd start_run) 叫一次: 倍率從頭算
	last = Sandbox.blank()
	end_show()


# ---- 招式展示場 ----

# 從 from 這把開始輪流。英雄、地圖照王城現在選的; 只有一個人
func begin_show(from := "") -> void:
	save_file()
	shut()
	var many: int = g.players
	var routed: bool = g.route_on
	g.players = 1
	g.route_on = false
	g.start_run()
	g.players = many
	g.route_on = routed
	g.sim.clear_events()
	demo = Showcase.new(g.sim, demo_set, from)
	Units.posts = demo.posts
	plate.show = demo
	demo_at = 0 if DisplayServer.get_name() == "headless" or g.settings.calm else Time.get_ticks_msec() + int(Burn.TRAVEL * 1000.0)
	settle()


func end_show() -> void:
	if demo != null:  # 焦痕、「天黑了」的字卡不要留到下一局
		Alive.marks.clear()
		Cinema.reset()
	demo = null
	Units.posts = {}
	plate.show = null
	plate.visible = false


func demo_key(code: int) -> bool:  # 展示場裡的按鍵; 不是這裡的鍵回傳 false
	match code:
		KEY_LEFT: demo.turn(-1)
		KEY_RIGHT: demo.turn(1)
		KEY_UP: demo.wear(demo.which, demo.lv + 1)
		KEY_DOWN: demo.wear(demo.which, demo.lv - 1)
		KEY_SPACE: demo.paused = not demo.paused
		KEY_N:
			demo.night = not demo.night
			demo_set.night = demo.night
			g.was_night = demo.night  # 不要播天黑、天亮的音效
		KEY_G: pass
		KEY_ESCAPE:
			end_show()
			g.enter_town()
		_: return false
	return true


# 照 p 開新的一局。英雄、地圖這些寫進測試版自己的存檔, 再照平常出城, 最後擺成想要的樣子
func begin(p: Dictionary) -> void:
	start = Sandbox.clean(p)
	save_file()
	var pr: Dictionary = g.progress
	pr.wins = maxi(int(pr.wins), 1)  # 地圖、遠征路線、無盡模式都要過關一次才開
	pr.hero = start.hero
	pr.map = start.map
	pr.difficulty = start.difficulty
	pr.endless = start.endless
	pr.mate = start.mate
	for h: String in [start.hero, start.mate]:
		if h != "" and not Meta.has_hero(pr, h):
			pr.heroes.append(h)
	g.players = start.players
	g.route_on = start.routed
	shut()
	g.start_run()
	Sandbox.begin(g.sim, start)
	last = start.duplicate(true)
	settle()


func restart() -> void:
	begin(start if not start.is_empty() else Sandbox.blank())


func apply() -> void:  # 套用到打到一半的這一局
	plan = Sandbox.clean(plan)
	shut()
	Sandbox.change(g.sim, was, plan)
	last = plan.duplicate(true)
	settle()


func skip() -> void:
	if not running():
		return
	Sandbox.skip(g.sim)
	settle()


# 場上被換掉以後, 畫面記著的上一刻也要跟著換: 等選的頁、扎營、天黑天亮的音效
func settle() -> void:
	Camp.stage = ""
	Camp.sat = false
	g.loot_at = 0
	g.main_menu.visible = false
	g.was_night = g.sim.night
	g.beast_was = g.sim.beast_hp


func set_speed(v: float) -> void:
	speed = v
	Engine.time_scale = v


# ---- 存檔 ----

func load_file() -> void:
	var cfg := ConfigFile.new()
	var ok := cfg.load(file) == OK
	start = Sandbox.clean(cfg.get_value("lab", "start")) if ok and cfg.has_section_key("lab", "start") else {}
	demo_set = Showcase.clean(cfg.get_value("lab", "show") if ok and cfg.has_section_key("lab", "show") else null)
	slots = []
	for i in SLOTS:
		slots.append(Sandbox.clean(cfg.get_value("lab", "slot%d" % i)) if ok and cfg.has_section_key("lab", "slot%d" % i) else {})


func save_file() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("lab", "show", demo_set)
	if not start.is_empty():
		cfg.set_value("lab", "start", start)
	for i in SLOTS:
		if not slots[i].is_empty():
			cfg.set_value("lab", "slot%d" % i, slots[i])
	cfg.save(file)


# ---- 王城的進度 ----

func grant() -> void:  # 第一次開測試版: 什麼都能選, 材料很多, 建築還沒蓋
	var pr: Dictionary = g.progress
	pr.wins = maxi(int(pr.wins), 1)
	pr.heroes = D.HEROES.keys()
	pr.unlocked = D.UNLOCKS.keys()
	pr.bones = Sandbox.RICH
	pr.wood = Sandbox.RICH
	pr.stone = Sandbox.RICH
	g.save_progress()


func keep_town(pr: Dictionary) -> void:
	g.progress = Meta.clean(pr)
	g.save_progress()
	g.town.refresh()
	refresh()


func town_new() -> void:
	keep_town({"clock": g.progress.clock})


func town_full() -> void:
	var pr: Dictionary = g.progress.duplicate(true)
	pr.build = {}
	for id: String in D.TOWN_BUILDS:
		pr.build[id] = D.TOWN_BUILDS[id].cost.size()
	pr.lv = {}
	for id: String in D.META:
		pr.lv[id] = D.META[id].max
	pr.rescued = D.NPCS.keys()
	pr.perks = D.NPCS.values().map(func(n: Dictionary) -> String: return n.perk)
	pr.citizens = D.JOBS.size() * D.JOB_MAX
	pr.jobs = {}
	for job: String in D.JOBS:
		pr.jobs[job] = D.JOB_MAX
	pr.heroes = D.HEROES.keys()
	pr.unlocked = D.UNLOCKS.keys()
	pr.cleared = D.DIFFICULTIES.keys()
	pr.wins = maxi(int(pr.wins), 1)
	for id: String in ["bones", "wood", "stone"]:
		pr[id] = Sandbox.RICH
	keep_town(pr)


func set_shards(n: int) -> void:  # 打倒過前 n 隻頭目
	var pr: Dictionary = g.progress.duplicate(true)
	var slain: Dictionary = pr.codex.slain
	for i in D.BOSSES.size():
		if i < n:
			slain[D.BOSSES[i]] = maxi(int(slain.get(D.BOSSES[i], 0)), 1)
		else:
			slain.erase(D.BOSSES[i])
	slain.erase(D.LAST_BOSS)
	keep_town(pr)


# ---- 畫面零件 ----

func refresh() -> void:
	for c in live:
		c.call()


func wipe(node: Control) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()


func press(parent: Control, label: String, action: Callable, width := 0.0, size := UI.SMALL) -> Button:
	var b := Button.new()
	b.text = label
	b.custom_minimum_size = Vector2(width, 32 if size == UI.SMALL else 44)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", size)
	b.pressed.connect(action)
	parent.add_child(b)
	return b


func row(parent: Control, label: String) -> HBoxContainer:
	var r := Kit.hbox(8)
	parent.add_child(r)
	if label != "":
		var l := Kit.text(label, UI.SMALL, UI.INK)
		l.custom_minimum_size.x = 150
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(l)
	return r


# 一排選一個
func pick(parent: Control, label: String, options: Array, read: Callable, write: Callable, can := func(_o: Variant) -> bool: return true) -> void:
	var r := row(parent, label)
	for o in options:
		var b := press(r, str(o), func() -> void:
			write.call(o)
			refresh())
		b.toggle_mode = true
		live.append(func() -> void:
			b.set_pressed_no_signal(read.call() == o)
			b.disabled = not can.call(o))


func flag(parent: Control, label: String, read: Callable, write: Callable) -> void:
	pick(parent, label, ["關", "開"], func() -> String: return "開" if read.call() else "關", func(o: String) -> void: write.call(o == "開"))


# − 數字 ＋: steps 是照順序的可選數字, 按住會一直跳
func dial(r: Control, steps: Callable, read: Callable, write: Callable, show := "%d", width := 64.0) -> void:
	var move := func(way: int) -> void:
		var list: Array = steps.call()
		var now: int = read.call()
		var next := now
		if way > 0:
			for v: int in list:
				if v > now:
					next = v
					break
		else:
			for v: int in list:
				if v < now:
					next = v
		if next != now:
			write.call(next)
			refresh()
	var less := press(r, "−", move.bind(-1), 32)
	var value := Kit.text("", UI.SMALL, UI.BRIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	value.custom_minimum_size.x = width
	value.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.add_child(value)
	var more := press(r, "＋", move.bind(1), 32)
	for b: Button in [less, more]:
		b.button_down.connect(func() -> void:
			held = b
			held_at = Time.get_ticks_msec() + 400)
	live.append(func() -> void:
		value.text = show % read.call()
		var list: Array = steps.call()
		less.disabled = read.call() <= list[0]
		more.disabled = read.call() >= list[-1])


func number(parent: Control, label: String, key: String, steps: Array, show := "%d") -> void:
	dial(row(parent, label), func() -> Array: return steps, func() -> int: return plan[key], func(v: int) -> void: plan[key] = v, show)


func choose(parent: Control, label: String, key: String, options: Array, can := func(_o: Variant) -> bool: return true) -> void:
	pick(parent, label, options, func() -> Variant: return plan[key], func(o: Variant) -> void: plan[key] = o, can)


func halves() -> Array:
	var r := Kit.hbox(28)
	body.add_child(r)
	var out := []
	for i in 2:
		var c := Kit.vbox(8)
		c.custom_minimum_size.x = 570
		r.add_child(c)
		out.append(c)
	return out


func note(parent: Control, s: String) -> void:
	parent.add_child(Kit.para(s, 0, UI.DIM))


# ---- 每一頁 ----

func show_tab(i: int) -> void:
	tab = i
	live.clear()
	held = null
	for box: Control in [tabs, body, foot]:
		wipe(box)
	for n in TABS.size():
		var b := press(tabs, TABS[n], show_tab.bind(n), 130, UI.TEXT)
		b.toggle_mode = true
		b.set_pressed_no_signal(n == i)
		if n == i:
			b.grab_focus()
	tabs.add_child(Kit.spacer())
	var state := Kit.text("", UI.SMALL, UI.DIM)
	state.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tabs.add_child(state)
	state.text = "這一局：第 %d 天・%s・Lv%d" % [was.day, was.time, was.level] if running() else "正在展示招式" if demo != null else "還沒開局"
	[tab_progress, tab_arms, tab_numbers, tab_field, tab_town, tab_show][i].call()
	if i == 4:  # 王城那頁按了就存, 不用再套用
		pass
	elif i == 5:
		UI.primary(press(foot, "從頭開始展示", begin_show, 300, UI.TEXT))
	elif running():
		if i < 3:
			UI.primary(press(foot, "套用到這一局", apply, 260, UI.TEXT))
		press(foot, "用這些設定重開一局", func() -> void: begin(plan), 280, UI.TEXT)
	else:
		UI.primary(press(foot, "用這些設定開局", func() -> void: begin(plan), 300, UI.TEXT))
	press(foot, "關閉", shut, 140, UI.TEXT)
	refresh()


func tab_progress() -> void:
	var two := halves()
	var left: Control = two[0]
	var right: Control = two[1]
	left.add_child(Kit.section("從哪裡開始"))
	dial(row(left, "第幾天"), func() -> Array: return range(1, Sandbox.last_day(plan) + 1), func() -> int: return plan.day, func(v: int) -> void:
		plan.day = v
		if v == 1 and plan.time == Sandbox.TIMES[3]:
			plan.time = Sandbox.TIMES[0])
	choose(left, "時段", "time", Sandbox.TIMES, func(o: String) -> bool: return plan.day > 1 or o != Sandbox.TIMES[3])
	note(left, "「天亮」是剛撐過前一晚：會先挑車廂件，走遠征的話接著選路。")
	choose(left, "最後一晚的頭目", "boss", Sandbox.bosses(), func(o: String) -> bool: return not plan.routed or o != Sandbox.NO_BOSS)
	press(row(left, "身上的東西"), "配成這一天通常的強度", func() -> void:
		Sandbox.usual(plan)
		refresh())
	note(left, "只改天數的話，身上還是原來的東西，後面幾天會打不過。按上面這顆，等級、招式、被動、塔會照機器人玩到那天的平均配好。")
	left.add_child(Kit.section("重開一局才會換的" + ("（按「套用」不會變）" if running() else "")))
	choose(left, "人數", "players", [1, 2])
	choose(left, "1P 英雄", "hero", D.HEROES.keys())
	pick(left, "2P 英雄", D.HEROES.keys(), func() -> String: return "" if plan.players == 1 else plan.mate if plan.mate != "" else Meta.next_hero(plan.hero), func(o: String) -> void: plan.mate = o, func(_o: String) -> bool: return plan.players > 1)
	choose(left, "地圖", "map", D.MAPS.keys())
	choose(left, "難度", "difficulty", D.DIFFICULTIES.keys())
	flag(left, "遠征路線", func() -> bool: return plan.routed, func(v: bool) -> void:
		plan.routed = v
		if v and plan.boss == Sandbox.NO_BOSS:
			plan.boss = D.BOSS
		plan.endless = plan.endless and not v
		plan.day = mini(plan.day, Sandbox.last_day(plan)))
	flag(left, "無盡模式", func() -> bool: return plan.endless, func(v: bool) -> void:
		plan.endless = v
		plan.routed = plan.routed and not v
		plan.day = mini(plan.day, Sandbox.last_day(plan)))
	right.add_child(Kit.section("一鍵開局"))
	for part: Array in [["第 3 天早上，一般強度", ready_day.bind(3, Sandbox.TIMES[0], false)], ["第 4 天夜晚，一般強度", ready_day.bind(4, Sandbox.TIMES[2], false)], ["直接打頭目（第 5 晚）", ready_day.bind(5, Sandbox.TIMES[2], false)], ["遠征：第 3 天天亮，正要選路", ready_day.bind(3, Sandbox.TIMES[3], true)], ["從頭開始", func() -> void: begin(Sandbox.blank())]]:
		press(right, part[0], part[1], 0, UI.TEXT).alignment = HORIZONTAL_ALIGNMENT_LEFT
	right.add_child(Kit.section("常用設定"))
	note(right, "把現在面板上的整份設定存起來，下次一按就讀回來。")
	for i in SLOTS:
		var r := row(right, "")
		var name := Kit.text("", UI.SMALL)
		name.custom_minimum_size.x = 380
		name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(name)
		var use := press(r, "讀取", func() -> void:
			plan = slots[i].duplicate(true)
			refresh(), 80)
		press(r, "存這裡", func() -> void:
			slots[i] = Sandbox.clean(plan)
			save_file()
			refresh(), 80)
		live.append(func() -> void:
			name.text = "%d. " % (i + 1) + (brief(slots[i]) if not slots[i].is_empty() else "空的")
			use.disabled = slots[i].is_empty())


# 一份設定用一行寫完
static func brief(p: Dictionary) -> String:
	return "%s・第 %d 天%s・Lv%d・%d 把招式" % [p.hero if p.players == 1 else "%s＋%s" % [p.hero, p.mate if p.mate != "" else Meta.next_hero(p.hero)], p.day, p.time, p.level, maxi(p.weapons.size(), 1)]


func ready_day(day: int, time: String, routed: bool) -> void:  # 英雄、地圖、難度、人數照面板上選的
	plan.day = day
	plan.time = time
	plan.routed = routed
	plan.endless = false
	Sandbox.usual(plan)
	if day == D.NIGHTS_TO_WIN and plan.boss == Sandbox.NO_BOSS:
		plan.boss = D.BOSS
	begin(plan)


func tab_arms() -> void:
	var top := Kit.hbox(8)
	body.add_child(top)
	top.add_child(Kit.text("招式", UI.TEXT, UI.GOLD))
	top.add_child(Kit.text("1～5 級，再加一級就是進化", UI.SMALL, UI.DIM))
	top.add_child(Kit.spacer())
	for part: Array in [["全部進化", all_arms.bind(D.WEAPONS.keys(), Sandbox.EVOLVED_LV)], ["隨機 4 招", random_arms], ["進化的兩兩合體", func() -> void: Sandbox.fuse_all(plan)], ["拆開合體", func() -> void: plan.fused = {}], ["清空", all_arms.bind([], 0)]]:
		press(top, part[0], func() -> void:
			part[1].call()
			refresh())
	var grid := Kit.grid(5, 8)
	body.add_child(grid)
	for w: String in D.WEAPONS:
		cell(grid, w, "weapons", Sandbox.EVOLVED_LV)
	var mid := Kit.hbox(8)
	body.add_child(mid)
	mid.add_child(Kit.text("被動", UI.TEXT, UI.GOLD))
	mid.add_child(Kit.spacer())
	for part: Array in [["全部滿級", func() -> void: plan.passives = Sandbox.deal(D.PASSIVES.keys(), D.PASSIVES.size() * D.PASSIVE_MAX_LV, D.PASSIVE_MAX_LV)], ["清空", func() -> void: plan.passives = {}]]:
		press(mid, part[0], func() -> void:
			part[1].call()
			refresh())
	var small := Kit.grid(5, 8)
	body.add_child(small)
	for id: String in D.PASSIVES:
		cell(small, id, "passives", D.PASSIVE_MAX_LV)
	note(body, "招式全部清空的話，照英雄原本的起始招式。2 人時兩個人都會換成一樣的。")


func all_arms(ids: Array, lv: int) -> void:
	plan.weapons = {}
	plan.fused = {}
	for w: String in ids:
		plan.weapons[w] = lv


func random_arms() -> void:
	var ids := D.WEAPONS.keys()
	ids.shuffle()
	all_arms(ids.slice(0, 4), D.WEAPON_MAX_LV)


func cell(parent: Control, id: String, key: String, most: int) -> void:
	var made := Kit.card(224)
	(made[0] as Control).add_theme_stylebox_override("panel", Kit.box(Kit.CARD, Kit.EDGE, 6.0))
	parent.add_child(made[0])
	var pic := Kit.paint(Vector2(40, 40), func(c: Control) -> void: UI.icon(c, id, Vector2.ZERO, 40, UI.BRIGHT if plan[key].get(id, 0) >= most else UI.LINE, plan[key].get(id, 0) >= most))
	made[1].add_child(pic)
	var col := Kit.vbox(2)
	made[1].add_child(col)
	var name := Kit.text(id, UI.SMALL)
	name.tooltip_text = D.WEAPONS.get(id, D.PASSIVES.get(id, ""))
	name.mouse_filter = Control.MOUSE_FILTER_PASS
	col.add_child(name)
	var r := Kit.hbox(4)
	col.add_child(r)
	dial(r, func() -> Array: return range(0, most + 1), func() -> int: return plan[key].get(id, 0), func(v: int) -> void:
		if v > 0:
			plan[key][id] = v
		else:
			plan[key].erase(id)
		if key == "weapons":
			plan.fused = Sandbox.pairs(plan.weapons, plan.fused), "%d", 60)
	var value: Label = r.get_child(1)
	live.append(func() -> void:
		var lv: int = plan[key].get(id, 0)
		value.text = "沒有" if lv == 0 else "進化" if lv > D.WEAPON_MAX_LV else "Lv%d" % lv
		if key == "weapons" and lv > D.WEAPON_MAX_LV and (plan.fused.has(id) or plan.fused.find_key(id) != null):
			value.text = "合體"
		name.add_theme_color_override("font_color", UI.BRIGHT if lv >= most else UI.INK if lv > 0 else UI.DIM)
		value.add_theme_color_override("font_color", UI.BRIGHT if lv > 0 else UI.DIM)
		pic.queue_redraw())


func tab_numbers() -> void:
	var two := halves()
	var left: Control = two[0]
	var right: Control = two[1]
	left.add_child(Kit.section("英雄"))
	number(left, "等級", "level", range(1, 100))
	number(left, "傷害", "power", PERCENTS, "%d%%")
	number(left, "出招速度", "haste", PERCENTS, "%d%%")
	number(left, "移動速度", "speed", PERCENTS, "%d%%")
	number(left, "血量上限", "hp", PERCENTS, "%d%%")
	note(left, "100% 是原本的數值，乘在強化和被動算完之後。2 人時兩個人都會改。")
	right.add_child(Kit.section("戰車"))
	dial(row(right, "戰車等級"), func() -> Array: return range(0 if running() else Sandbox.BY_TOWN, Sandbox.wagon_max() + 1), func() -> int: return plan.wagon, func(v: int) -> void: plan.wagon = v, "%d", 64)
	var value: Label = right.get_child(-1).get_child(2)
	live.append(func() -> void: value.text = "照王城" if plan.wagon == Sandbox.BY_TOWN else "Lv%d" % (plan.wagon + 1))
	number(right, "戰車血量上限", "wagon_hp", PERCENTS, "%d%%")
	choose(right, "塔", "towers", Sandbox.TOWERS.slice(0, 3))
	choose(right, "　全部換成", "towers", Sandbox.TOWERS.slice(3))
	number(right, "塔的等級", "tower_lv", range(1, D.TOWER_MAX_LV + 1), "Lv%d")
	right.add_child(Kit.section("材料"))
	for part: Array in [["養分", "stored"], ["木頭", "wood"], ["石頭", "stone"]]:
		number(right, part[0], part[1], AMOUNTS)
	note(right, "木頭、石頭最多裝到馬車的上限。")
	right.add_child(Kit.section("車廂件"))
	var grid := Kit.grid(3, 8)
	right.add_child(grid)
	for id: String in D.PARTS:
		var b := press(grid, id, func() -> void:
			if plan.parts.has(id):
				plan.parts.erase(id)
			else:
				plan.parts.append(id)
			refresh(), 180)
		b.toggle_mode = true
		b.tooltip_text = D.PARTS[id].note
		live.append(func() -> void: b.set_pressed_no_signal(plan.parts.has(id)))


func tab_field() -> void:
	var two := halves()
	var left: Control = two[0]
	var right: Control = two[1]
	left.add_child(Kit.section("開關（按了馬上有效）"))
	for part: Array in [["hero", "英雄不會受傷"], ["wagon", "戰車不會壞"], ["clock", "時間停住"], ["quiet", "不出怪"]]:
		flag(left, part[1], func() -> bool: return on[part[0]], func(v: bool) -> void:
			on[part[0]] = v
			if part[0] == "quiet" and not v:
				Sandbox.unhold(g.sim))
	pick(left, "遊戲速度", SPEEDS.map(func(v: float) -> String: return "×" + String.num(v)), func() -> String: return "×" + String.num(speed), func(o: String) -> void: set_speed(float(o.trim_prefix("×"))))
	left.add_child(Kit.section("快捷鍵"))
	note(left, "T 開關這個面板　N 跳到下一個時段\nG 英雄和戰車都不會死　F 換遊戲速度\nB 照上次的設定重開一局")
	if not running():
		right.add_child(Kit.section("叫怪、馬上發生的事"))
		note(right, "開局以後才能用。")
		return
	right.add_child(Kit.section("叫怪出來"))
	var grid := Kit.grid(5, 6)
	right.add_child(grid)
	for kind: String in D.ENEMIES:
		if kind == D.CAPTOR:
			continue
		var b := press(grid, kind, func() -> void:
			foe = kind
			refresh(), 106)
		b.toggle_mode = true
		live.append(func() -> void: b.set_pressed_no_signal(foe == kind))
	dial(row(right, "幾隻"), func() -> Array: return COUNTS, func() -> int: return foes, func(v: int) -> void: foes = v)
	flag(right, "精英", func() -> bool: return elite, func(v: bool) -> void: elite = v)
	var r := row(right, "")
	press(r, "叫出來", act.bind(func() -> void: Sandbox.summon(g.sim, foe, 1 if Enemies.is_boss(foe) else foes, elite)), 160)
	press(r, "清掉所有怪", act.bind(func() -> void: Sandbox.clear_foes(g.sim)), 160)
	right.add_child(Kit.section("馬上發生"))
	var now := Kit.grid(3, 8)
	right.add_child(now)
	press(now, "升一級，跳出三選一", act.bind(func() -> void: Sandbox.level_up(g.sim)), 184)
	press(now, "腳邊放一個寶箱", act.bind(func() -> void: g.sim.chests.append(g.sim.hero)), 184)
	press(now, "全部補滿血", act.bind(func() -> void: Sandbox.heal(g.sim)), 184)
	press(now, "跳到下一個時段", act.bind(skip), 184)
	press(now, "直接過關", act.bind(func() -> void: g.sim.state = "won"), 184)
	press(now, "直接輸掉", act.bind(func() -> void: g.sim.state = "lost"), 184)


func act(what: Callable) -> void:  # 做完就關面板, 馬上看得到
	shut()
	what.call()


func tab_town() -> void:
	var two := halves()
	var left: Control = two[0]
	var right: Control = two[1]
	left.add_child(Kit.section("一次改好（按了馬上存）"))
	var r := row(left, "")
	press(r, "全新的存檔", town_new, 180)
	press(r, "全部升滿", town_full, 180)
	left.add_child(Kit.section("建築等級"))
	for id: String in D.TOWN_BUILDS:
		town_dial(left, id, "build", id, range(0, D.TOWN_BUILDS[id].cost.size() + 1))
	left.add_child(Kit.section("材料"))
	for part: Array in [["獸骨", "bones"], ["木頭", "wood"], ["石頭", "stone"]]:
		town_dial(left, part[0], "", part[1], AMOUNTS)
	town_dial(left, "救回的國民", "", "citizens", range(0, D.JOBS.size() * D.JOB_MAX + 1))
	right.add_child(Kit.section("酒館強化"))
	for id: String in D.META:
		town_dial(right, id, "lv", id, range(0, D.META[id].max + 1))
	right.add_child(Kit.section("其他"))
	town_dial(right, "怪的威脅等級", "", "threat", range(0, 21))
	pick(right, "王冠碎片", range(0, D.BOSSES.size() + 1), func() -> int: return Meta.shards(g.progress).size(), set_shards)
	for part: Array in [["鐵匠鋪的武器", "unlocked", D.UNLOCKS.keys()], ["英雄", "heroes", D.HEROES.keys()], ["收容所的人", "rescued", D.NPCS.keys()], ["難度", "cleared", D.DIFFICULTIES.keys()]]:
		pick(right, part[0], ["還沒開", "全開"], func() -> String: return "全開" if g.progress[part[1]].size() >= part[2].size() else "還沒開" if g.progress[part[1]].is_empty() else "", func(o: String) -> void:
			var pr: Dictionary = g.progress.duplicate(true)
			pr[part[1]] = part[2].duplicate() if o == "全開" else []
			keep_town(pr))
	note(right, "只改測試版自己的存檔，不會動到正常遊玩的進度。酒館強化、威脅等級下一局才有效。")


func tab_show() -> void:
	note(body, "英雄站著不動，每把武器自動輪流打木樁。不用開局、不會升級，也不會被打。")
	var r := row(body, "看哪幾級")
	for n: int in Showcase.LEVELS:
		var b := press(r, Plate.level_name(n), func() -> void:
			var list: Array = demo_set.levels.duplicate()
			if list.has(n):
				list.erase(n)
			else:
				list.append(n)
			demo_set = Showcase.clean({"levels": list, "secs": demo_set.secs, "night": demo_set.night})
			refresh())
		b.toggle_mode = true
		live.append(func() -> void: b.set_pressed_no_signal(demo_set.levels.has(n)))
	pick(body, "每一級看幾秒", Showcase.SECONDS, func() -> int: return demo_set.secs, func(v: int) -> void: demo_set.secs = v)
	pick(body, "時間", ["白天", "夜晚"], func() -> String: return "夜晚" if demo_set.night else "白天", func(o: String) -> void: demo_set.night = o == "夜晚")
	var total := Kit.text("", UI.SMALL, UI.DIM)
	body.add_child(total)
	live.append(func() -> void:
		var all: int = D.WEAPONS.size() * demo_set.levels.size() * demo_set.secs
		total.text = "全部看一輪約 %d 分 %d 秒" % [all / 60, all % 60])
	body.add_child(Kit.section("或者按一把，從它開始"))
	var grid := Kit.grid(5, 8)
	body.add_child(grid)
	for w: String in D.WEAPONS:
		var b := press(grid, w, begin_show.bind(w), 224, UI.TEXT)
		b.tooltip_text = D.WEAPONS[w]
	note(body, "傷害照王城沒有強化、身上沒有被動算，方便互相比較。英雄外觀照城門選的。")


func town_dial(parent: Control, label: String, group: String, key: String, steps: Array) -> void:
	dial(row(parent, label), func() -> Array: return steps, func() -> int: return int((g.progress[group] if group != "" else g.progress).get(key, 0)), func(v: int) -> void:
		var pr: Dictionary = g.progress.duplicate(true)
		(pr[group] if group != "" else pr)[key] = v
		keep_town(pr))
