extends CanvasLayer
# 所有選單：城鎮的 Esc 選單、城門、酒館、鐵匠鋪、收容所、說明、設定、暫停、升級三選一、開寶箱、結算。按鈕呼叫 game.gd
# 顏色和按鈕樣式在 view/ui.gd, 升級和寶箱的卡片在 view/cards.gd

const D := preload("res://data.gd")
const Levelup := preload("res://logic/levelup.gd")
const Parts := preload("res://logic/parts.gd")
const Meta := preload("res://logic/meta.gd")
const UI := preload("res://view/ui.gd")
const Sprites := preload("res://view/sprites.gd")
const Sim := preload("res://sim.gd")
const Weapons := preload("res://logic/weapons.gd")
const RouteMap := preload("res://view/routemap.gd")
const Cards := preload("res://view/cards.gd")
const Codex := preload("res://view/codex.gd")
const Achieve := preload("res://logic/achieve.gd")
const Kit := preload("res://view/kit.gd")
const Talk := preload("res://logic/talk.gd")
const Story := preload("res://logic/story.gd")
const Throne := preload("res://view/throne.gd")

const SUB_PAGES := ["help", "settings", "controls", "codex", "records", "keys", "achieve"]  # 從主選單、暫停頁 (或說明頁) 點進去、按返回會回上一層的頁

var g: Node  # game.gd
var pages := {}
var current := "main"
var stack := VBoxContainer.new()
var middle := CenterContainer.new()
var throne := Throne.new()  # 王座廳的背景和國王的話, 只有 throne 那一頁看得到
var veil := ColorRect.new()  # 選單後面壓暗的一層; 結算時贏偏金、輸偏紅
var box_style: StyleBox = UI.flat(Color(UI.BG, 0.95), UI.BRONZE, 24.0)  # 選單外框; 結算時跟著換顏色
var gate_head: Label  # 城門最上面: 獸骨、這次有沒有頭目、威脅等級
var gate_purse := HBoxContainer.new()  # 城門右上角: 獸骨
var gate_note: Label  # 城門最下面: 人數和多人的操作
var hero_row := HBoxContainer.new()  # 城門的選英雄按鈕
var diff_row := HBoxContainer.new()  # 城門的選難度按鈕
var map_row := HBoxContainer.new()  # 城門的選地圖按鈕
var notes := {}  # 城門每一排按鈕底下的說明 (Label)
var waiting := ""  # 改按鍵頁: 等著按新鍵的動作 ("" = 沒在等)
var key_buttons := {}  # 動作 -> 改按鍵頁上那顆按鈕 (手把的蓋塔鈕是 "pad:塔名")
var pad_help: Label  # 操作和按鍵頁: 手把那列的蓋塔鈕 (設定裡改過就跟著換)
var came_from := {}  # 子頁 (說明、設定、圖鑑…) → [從哪一頁進來, 當時選取框在哪顆按鈕]: 返回時回到那一頁的那一顆
var returning := false  # 正在返回 (不是往下一層走): 不要把「從哪來」改掉
var pause_stats := HBoxContainer.new()  # 暫停頁: 戰鬥中不顯示的數字 (擊殺、木頭、石頭、難度)
var quit: Button
var pause_build := VBoxContainer.new()  # 暫停頁: 身上的武器、被動, 每把武器還差什麼才能進化
# 說明: 一段只講一件事。細節 (復活、精英掉寶箱、選單怎麼按) 遇到時畫面上會講, 這裡不重複
const HELP := [
	["目標", "撐過 %d 個夜晚就贏，戰車被攻破就輸。"],
	["白天", "跟著戰車走，敲碎綠色晶簇撿養分，帶回戰車旁邊。"],
	["蓋塔", "站上戰車上的方格，按 1～6 蓋塔，再按一次升級。"],
	["夜晚", "怪會來攻擊戰車，守在旁邊清怪。"],
	["升級", "升級選一張卡。武器滿級加上配對的被動，開寶箱就進化。"],
	["共鳴", "待在金色圈裡，有 ◆ 的塔和武器互相加強。"],
	["按鍵", "每個人的鍵在「操作和按鍵」那一頁。"],
	["王城", "獸骨拿去酒館和鐵匠鋪花。救回的人住進收容所。"],
]


# 操作和按鍵: 一列一種玩法, 每一欄一個動作。要和 game.gd (鍵盤)、logic/pad.gd (手把)、view/hud.gd (畫面上的提示) 寫的一樣
const CONTROLS := [
	["", "移動", "蓋塔、升級塔", "選升級", "重抽"],
	["1 人", "WASD、方向鍵", "1 2 3 4 5 6", "1 2 3", "R"],
	["多人 1P（鍵盤左邊）", "WASD", "1 2 3 4 5 6", "Z X C", "V"],
	["多人 2P（鍵盤右邊）", "方向鍵", "7 8 9 0 - =", ", . /", "右 Shift"],
	["手把", "左搖桿、十字鍵", "A B X Y LB RB", "A B X", "Y"],
]
const CONTROL_NOTES := [
	"蓋塔的六個鍵依序是箭塔、砲塔、冰霜塔、雷塔、毒霧塔、修補塔。要站在塔位上才蓋得了。",
	"站在蓋好的塔上，按任何一個蓋塔鍵都是升級這座塔。",
	"手把有升級還沒選的時候，A B X Y 是選升級，選完才能用來蓋塔。",
	"手把給誰：1 人時直接控制英雄；2 人時給 2P（方向鍵也能用）。",
	"Esc 或手把 Start 暫停。1P、2P 的移動和蓋塔鍵可以在「設定 → 改按鍵」改，表上寫的是預設鍵。",
]


func _init(game: Node) -> void:
	g = game
	layer = 4  # 蓋在城鎮上面


func _ready() -> void:
	add_child(throne)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.color = Color(0.03, 0.02, 0.06, 0.55)
	add_child(veil)
	middle.set_anchors_preset(Control.PRESET_FULL_RECT)
	middle.theme = UI.theme()
	add_child(middle)
	var box := PanelContainer.new()
	box_style.content_margin_top = 16
	box_style.content_margin_bottom = 24
	box.add_theme_stylebox_override("panel", box_style)
	middle.add_child(box)
	box.add_child(stack)

	var main := page("main", "")  # 城鎮裡按 Esc
	main.get_child(0).queue_free()  # 標題換成刻出來的字 (assets/icon/make_icon.py)
	var logo := TextureRect.new()
	logo.texture = preload("res://assets/icon/title.png")
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.custom_minimum_size = logo.texture.get_size() * 2.0
	main.add_child(logo)
	main.move_child(logo, 0)
	UI.primary(button(main, "回到城鎮", back))
	button(main, "圖鑑", show_page.bind("codex"))
	button(main, "成就", show_page.bind("achieve"))
	button(main, "戰績", show_page.bind("records"))
	button(main, "說明", show_page.bind("help"))
	button(main, "操作和按鍵", show_page.bind("controls"))
	button(main, "設定", show_page.bind("settings"))
	if not OS.has_feature("web"):
		Kit.danger(button(main, "離開遊戲", g.get_tree().quit))

	page("shop", "酒館")  # 內容在 refresh() 每次重建

	var help := page("help", "說明")
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 14)
	for part: Array in HELP:
		var head := text(part[0], UI.TEXT)
		head.add_theme_color_override("font_color", UI.GOLD)
		grid.add_child(head)
		var body: String = part[1]
		if part[0] == "目標":
			body = body % D.NIGHTS_TO_WIN
		grid.add_child(text(body, UI.TEXT))
	help.add_child(framed(grid))
	button(help, "操作和按鍵", show_page.bind("controls"))
	button(help, "返回", back)

	var controls := page("controls", "操作和按鍵")
	var table := GridContainer.new()
	table.columns = CONTROLS[0].size()
	table.add_theme_constant_override("h_separation", 26)
	table.add_theme_constant_override("v_separation", 12)
	for r in CONTROLS.size():
		for col in CONTROLS[r].size():
			var cell := text(CONTROLS[r][col], UI.TEXT)
			if CONTROLS[r][0] == "手把" and col == 2:
				pad_help = cell
			if r == 0 or col == 0:
				cell.add_theme_color_override("font_color", UI.GOLD)
			table.add_child(cell)
	controls.add_child(framed(table))
	for note: String in CONTROL_NOTES:
		var row := text(note, UI.SMALL)
		row.add_theme_color_override("font_color", UI.DIM)
		controls.add_child(row)
	button(controls, "返回", back)

	page("codex", "圖鑑")  # 內容在 fill_codex() 每次重建
	page("smith", "鐵匠鋪")  # 內容在 fill_smith() 每次重建
	page("shelter", "收容所")  # D-018 提議中, 內容在 fill_shelter() 每次重建
	page("throne", "王座廳")  # D-077 提議中, 內容在 fill_throne() 每次重建

	var gate := page("gate", "城門")
	gate.add_theme_constant_override("separation", 8)
	var top := HBoxContainer.new()
	gate.add_child(top)
	gate_head = text("", UI.SMALL)
	gate_head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gate_head.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(gate_head)
	top.add_child(gate_purse)
	for part: Array in [["英雄", hero_row], ["難度", diff_row], ["地圖", map_row]]:
		var group := VBoxContainer.new()  # 一排選項卡和它底下的說明靠在一起
		group.add_theme_constant_override("separation", 6)
		gate.add_child(group)
		group.add_child(Kit.section(part[0]))
		part[1].add_theme_constant_override("separation", Kit.GAP)
		group.add_child(part[1])
		var note := text("", UI.SMALL)
		note.add_theme_color_override("font_color", UI.DIM)
		group.add_child(note)
		notes[part[0]] = note
	gate_note = text("", UI.SMALL)
	gate_note.add_theme_color_override("font_color", UI.DIM)
	gate_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gate_note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var go := Kit.hbox(12)  # 左邊幾個人玩、各按什麼; 右邊出城 (多人時說明有好幾行, 上下排會超出畫面)
	gate.add_child(go)
	go.add_child(gate_note)
	var stay := button(go, "留在城裡", back)
	stay.custom_minimum_size.x = 200
	var out := button(go, "出城", g.start_run)
	out.custom_minimum_size.x = 340
	for b: Button in [stay, out]:
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UI.primary(out)
	out.set_meta("first", true)

	var pause := page("pause", "暫停")
	pause_stats.alignment = BoxContainer.ALIGNMENT_CENTER
	pause_stats.add_theme_constant_override("separation", Kit.GAP)
	pause.add_child(pause_stats)
	var split := Kit.hbox(20)  # 左邊是身上的配置, 右邊是按鈕
	pause.add_child(split)
	pause_build.add_theme_constant_override("separation", 6)
	pause_build.custom_minimum_size.x = 640
	split.add_child(pause_build)
	var pause_buttons := Kit.vbox(10)
	split.add_child(pause_buttons)
	UI.primary(button(pause_buttons, "繼續", g.resume_run))
	button(pause_buttons, "操作和按鍵", show_page.bind("controls"))
	button(pause_buttons, "設定", show_page.bind("settings"))
	button(pause_buttons, "說明", show_page.bind("help"))
	button(pause_buttons, "圖鑑", show_page.bind("codex"))
	quit = button(pause_buttons, "放棄這局，回城鎮", g.quit_run)
	Kit.danger(quit)

	var settings := page("settings", "設定")
	var halves := Kit.hbox(24)
	settings.add_child(halves)
	var left := Kit.vbox(8)
	var right := Kit.vbox(8)
	for half: VBoxContainer in [left, right]:
		half.custom_minimum_size.x = 420
		halves.add_child(half)
	left.add_child(Kit.section("聲音"))
	slider(left, "音效", "sfx")
	slider(left, "音樂", "music")
	left.add_child(Kit.section("手感"))
	slider(left, "畫面震動、打擊停頓", "shake")  # 震動拉到 0 也不會打擊停頓
	toggle(left, "傷害數字", "numbers")
	right.add_child(Kit.section("畫面"))
	if not OS.has_feature("web"):
		var full := toggle(right, "全螢幕", "fullscreen", g.apply_settings)
		full.set_meta("fullscreen", true)
	toggle(right, "素材圖", "sprites")  # 關掉就回到全部用色塊畫 (view/sprites.gd 的對照表不查)
	toggle(right, "2.5D 光影", "view3d")
	toggle(right, "減少閃光", "calm")
	right.add_child(Kit.section("遊戲"))
	toggle(right, "English", "english", g.apply_settings)  # 語言: 開了就是英文版 (view/lang.gd)
	var pair := Kit.hbox()
	pair.alignment = BoxContainer.ALIGNMENT_CENTER
	settings.add_child(pair)
	button(pair, "改按鍵", show_page.bind("keys"))
	button(pair, "再看一次開場", func() -> void: g.add_child(g.Opening.new()))
	var again := button(pair, "重置新手提示", func() -> void: pass)
	again.pressed.connect(func() -> void:
		g.tips.reset()
		again.text = "新手提示會重新出現"
		again.disabled = true)
	again.set_meta("reset_tips", true)
	button(settings, "返回", back)

	var key_page := page("keys", "改按鍵")
	key_page.add_child(text("1P、2P 的移動和蓋塔，和手把的蓋塔鈕（所有手把共用）。點一下再按新的鍵，Esc 取消。\n選的鍵別人在用時，兩個互換。", UI.SMALL))
	var key_grid := GridContainer.new()
	key_grid.columns = 4
	key_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for head in ["", "1P", "2P", "手把"]:
		key_grid.add_child(text(head, UI.TEXT))
	for i in g.BINDS.size():
		key_grid.add_child(text(g.BINDS[i], UI.TEXT))
		for action: String in [g.BINDS[i], g.P2_BINDS[i]]:
			key_buttons[action] = button(key_grid, "", start_bind.bind(action))
		if g.pad_keys.has(g.BINDS[i]):
			key_buttons["pad:" + g.BINDS[i]] = button(key_grid, "", start_bind.bind("pad:" + g.BINDS[i]))
		else:  # 移動: 手把固定用左搖桿、十字鍵
			var stick := text("左搖桿" if i == 0 else "", UI.SMALL)
			stick.add_theme_color_override("font_color", UI.DIM)
			key_grid.add_child(stick)
	key_page.add_child(key_grid)
	for b: Button in key_buttons.values():  # 十排要放得下
		b.custom_minimum_size.y = 38
	var foot := Kit.hbox()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	key_page.add_child(foot)
	button(foot, "全部改回預設", func() -> void:
		g.keys = g.DEFAULT_KEYS.duplicate()
		g.pad_keys = g.Pad.DEFAULT_KEYS.duplicate()
		g.save_progress()
		fill_keys())
	button(foot, "返回", back)
	page("achieve", "成就")  # 內容在 fill_achieve() 每次重建
	page("records", "戰績")  # 內容在 fill_records() 每次重建

	page("levelup", "升級！選一張")  # 內容在 show_levelup() 每次重建
	page("loot", "寶箱！")  # 內容在 show_loot() 每次重建
	page("parts", "天亮了・挑一個車廂件裝上戰車")  # D-060 提議中, 內容在 show_parts() 每次重建
	page("route", "遠征路線")  # D-050 提議中, 內容在 show_route() 每次重建
	page("result", "")  # 內容在 show_result() 每次重建
	show_page("main")


# Esc 或「返回」：子頁回主選單／暫停選單；暫停選單回到遊戲
func back() -> void:
	if current == "pause":
		g.resume_run()
	elif current in ["main", "gate", "shop", "smith", "shelter", "throne"]:  # 回到城鎮畫面
		visible = false
		g.town.refresh()
	elif current in SUB_PAGES:
		if current == "settings":  # 用鍵盤調音量不會有 drag_ended, 離開設定頁時存一次
			g.save_progress()
		var top := "pause" if g.started else "main"
		var from: Array = came_from.get(current, [top, null])
		var to: String = from[0] if from[0] == top or (from[0] in ["help", "settings"] and current != from[0]) else top  # 從說明頁進來的 (操作和按鍵) 回說明頁、從設定進來的 (改按鍵) 回設定; 記的是上一局的頁就不管它
		returning = true
		show_page(to)
		returning = false
		var b: Variant = from[1]
		if to == from[0] and is_instance_valid(b) and b.is_visible_in_tree() and not b.disabled:
			b.grab_focus()  # 選取框回到剛才按的那一顆, 不是這頁的第一顆


func fill_keys() -> void:
	waiting = ""
	for action: String in key_buttons:
		key_buttons[action].text = g.Pad.label(g.pad_keys[action.trim_prefix("pad:")]) if action.begins_with("pad:") else g.key_name(g.keys[action])


func start_bind(action: String) -> void:
	fill_keys()
	waiting = action
	key_buttons[action].text = "按手把的鈕…" if action.begins_with("pad:") else "按新的鍵…"


func _input(event: InputEvent) -> void:  # 改按鍵: 在 game.gd 和按鈕之前先把鍵收走
	if waiting.begins_with("pad:"):  # 手把的蓋塔鈕: 按能綁的鈕就換; Start、十字鍵或鍵盤上任何鍵都是取消
		var pressed: bool = (event is InputEventJoypadButton or event is InputEventKey) and event.is_pressed() and not event.is_echo()
		if not pressed:
			return
		get_viewport().set_input_as_handled()
		var jb := event as InputEventJoypadButton
		if jb != null and g.Pad.NAMES.has(jb.button_index):
			g.bind_pad(waiting.trim_prefix("pad:"), jb.button_index)
		var was_pad := waiting
		fill_keys()
		key_buttons[was_pad].grab_focus()
		return
	var key := event as InputEventKey
	if waiting == "" or key == null or not key.pressed or key.echo:
		return
	get_viewport().set_input_as_handled()
	var code := key.physical_keycode
	if code != KEY_ESCAPE and not g.BLOCKED_KEYS.has(code):
		g.bind_key(waiting, code)
	var was := waiting
	fill_keys()
	key_buttons[was].grab_focus()


# 設定頁的一條音量: 名字、滑桿、現在是多少
func slider(parent: Control, label: String, key: String) -> void:
	var made := Kit.card(0)
	parent.add_child(made[0])
	var row: HBoxContainer = made[1]
	var name := text(label, UI.TEXT)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name)
	var volume := HSlider.new()
	volume.min_value = 0
	volume.max_value = 100
	volume.step = 5
	volume.value = g.settings[key]
	volume.custom_minimum_size = Vector2(130, 26)
	volume.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var now := text(str(g.settings[key]), UI.TEXT)
	now.custom_minimum_size.x = 40
	now.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	now.add_theme_color_override("font_color", UI.BRIGHT)
	volume.value_changed.connect(func(v: float) -> void:
		now.text = str(int(v))
		g.settings[key] = int(v)
		g.apply_settings()  # 拖動中只改音量, 不存檔 (網頁版每次存檔都要同步)
		if key == "sfx":
			g.play("pick"))  # 調音效時響一聲, 聽得出現在多大聲
	volume.drag_ended.connect(func(changed: bool) -> void:
		if changed:
			g.save_progress())
	volume.focus_exited.connect(g.save_progress)  # 用鍵盤、手把調不會有 drag_ended: 移開就存 (不然沒按返回就關遊戲, 調的音量不見)
	row.add_child(volume)
	row.add_child(now)


# 設定頁的一個開關
func toggle(parent: Control, label: String, key: String, after := Callable()) -> CheckButton:
	var b := CheckButton.new()
	b.text = label
	b.add_theme_font_size_override("font_size", UI.TEXT)
	b.button_pressed = g.settings[key]
	b.toggled.connect(func(on: bool) -> void:
		g.settings[key] = on
		if after.is_valid():
			after.call()
		g.save_progress())
	parent.add_child(b)
	return b


# 把一塊內容放進卡片裡
func framed(node: Control) -> PanelContainer:
	var made := Kit.card(0)
	made[0].remove_child(made[1])
	made[1].free()
	made[0].add_child(node)
	return made[0]


# 一頁 = 標題、一條細線 (中間一顆菱形)、內容
func page(id: String, title: String) -> VBoxContainer:
	var p := VBoxContainer.new()
	p.add_theme_constant_override("separation", 10)
	var t := text(title, UI.HEAD)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", UI.GOLD)
	p.add_child(t)
	var rule := ColorRect.new()
	rule.color = UI.BRONZE
	rule.custom_minimum_size = Vector2(0, 2)
	rule.draw.connect(func() -> void:
		var mid := (rule.size / 2.0).round()
		for i in 5:  # 菱形
			var w := 2.0 * (3 - absi(i - 2)) * 2.0 - 2.0
			rule.draw_rect(Rect2(mid + Vector2(-w / 2.0, (i - 2) * 2.0 - 1.0), Vector2(w, 2)), UI.GOLD))
	p.add_child(rule)
	stack.add_child(p)
	pages[id] = p
	return p


func text(s: String, size: int) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", UI.INK)
	return l


func button(parent: Control, label: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = label
	b.custom_minimum_size = Vector2(280, 44)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # 頁面很寬時按鈕不要跟著拉到整排
	b.add_theme_font_size_override("font_size", UI.TEXT)
	b.pressed.connect(action)
	parent.add_child(b)
	return b


# 小圖示 (武器、被動、塔), 可以放進選單的任何一排
func icon(id: String, px: int, gold := false) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(px, px)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.draw.connect(func() -> void: UI.icon(c, id, Vector2.ZERO, px, UI.BRIGHT if gold else UI.LINE, gold))
	return c


# 清單每一排右邊的小按鈕 (價格、已解鎖…)
func small(row: Control, label: String, action: Callable, width := 130) -> Button:
	var b := button(row, label, action)
	b.custom_minimum_size = Vector2(width, 40)
	b.add_theme_font_size_override("font_size", UI.TEXT)
	return b


# 走進屋子時 (view/room.gd): 室內打開了, 選單才浮出來; 後面只壓暗一點, 看得到屋子
func fade(seen: float) -> void:
	stack.get_parent().modulate.a = seen
	veil.color.a = 0.3 * seen


func show_page(id: String) -> void:
	if id in SUB_PAGES and id != current and not returning:
		var held := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
		came_from[id] = [current, held if held is Button and pages[current].is_ancestor_of(held) else null]
	current = id
	for key in pages:
		pages[key].visible = key == id
	box_style.border_color = UI.BRONZE
	veil.color = Color(0.03, 0.02, 0.06, 0.62 if g.started else 0.72)
	stack.get_parent().modulate.a = 1.0
	middle.offset_left = 0.0
	if id == "route" and g.Camp.seated():  # 左邊看得到營火, 路線圖靠右
		middle.offset_left = g.get_viewport_rect().size.x * 0.42
		veil.color.a = 0.0
	throne.visible = id == "throne"
	if id == "throne":
		middle.offset_left = g.get_viewport_rect().size.x * 0.44
		veil.color.a = 0.0
		fill_throne()
	if id == "shop":
		refresh()
	if id == "pause":
		quit.text = "看結算" if g.sim.state == "won" else "放棄這局，回城鎮"
		fill_pause_stats()
		fill_build()
	if id == "gate":
		fill_gate_note()
		fill_heroes()
		fill_difficulty()
		fill_map()
	if id == "codex":
		fill_codex()
	if id == "keys":
		fill_keys()
	if id == "controls":
		pad_help.text = " ".join(g.Hud.pad_names(g))
	if id == "achieve":
		fill_achieve()
	if id == "records":
		fill_records()
	if id == "smith":
		fill_smith()
	if id == "shelter":
		fill_shelter()
	if id == "settings":
		for b: Button in pages[id].find_children("*", "Button", true, false):
			if b.has_meta("reset_tips"):  # 每次進設定頁都可以再按一次
				b.text = "重置新手提示"
				b.disabled = false
			if b.has_meta("fullscreen"):  # 用系統按鈕進出全螢幕後, 開關照視窗現在的樣子
				(b as CheckButton).set_pressed_no_signal(g.sync_fullscreen())
	if id in ["levelup", "loot", "parts", "route"]:  # 戰鬥中突然跳出來的頁: 不自動選第一個, 也先鎖一下, 免得正在按的鍵誤選
		g.menu_lock = Time.get_ticks_msec() + (800 if id in ["parts", "route"] else 350)  # 選路、裝車廂件不能反悔, 天亮時又常常正在按 1 蓋塔: 鎖久一點
		var held := get_viewport().gui_get_focus_owner()
		if held != null:
			held.release_focus()
		return
	focus_first()


# 讓鍵盤 (方向鍵 + Enter) 和手把一進來就有按鈕可以按: 先找這頁標成主要的那顆, 沒有就第一顆能按的
func focus_first() -> void:
	var all: Array = pages[current].find_children("*", "Button", true, false)
	for b: Button in all:
		if b.has_meta("first") and not b.disabled and b.is_visible_in_tree():
			b.grab_focus()
			return
	for b: Button in all:
		if not b.disabled and b.is_visible_in_tree():
			b.grab_focus()
			return


# 養成頁每一列：強化名稱、等級、效果、購買按鈕
func refresh() -> void:
	var p := clear("shop")
	p.add_child(Kit.top("花獸骨買永久強化，每一局都有效", g.progress.bones))
	var list := Kit.grid(2)
	p.add_child(list)
	for id in D.META:
		var lv: int = g.progress.lv.get(id, 0)
		var maxed: bool = lv >= D.META[id].max
		var cost := Meta.cost(g.progress, id)
		var body := goods(list, 470, id, id, D.META[id].note, maxed)
		body[0].add_child(Kit.pips(lv, D.META[id].max))
		buy_button(body[1], "已滿級" if maxed else "%d 獸骨" % cost, id, maxed, cost, func() -> void:
			g.buy(id)
			refresh()
			focus_row(p, id))
	link_rows(list, 2)
	button(p, "返回", back)


# 商店的一張卡: 左邊大圖示、中間名字和說明。回傳 [中間那欄, 整排 (右邊接按鈕)]; done: 買過或滿級, 金色邊
func goods(parent: Control, width: float, pic: String, title: String, note: String, done: bool) -> Array:
	var made := Kit.card(width, UI.BRONZE if done else Kit.EDGE)
	parent.add_child(made[0])
	made[1].add_child(icon(pic, 56, false))
	var col := Kit.vbox(4)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	made[1].add_child(col)
	col.add_child(Kit.text(title, UI.TEXT, UI.GOLD))
	col.add_child(Kit.para(note, 150))
	return [col, made[1]]


# 卡片右邊的購買按鈕: 買得起的亮, 買不起的暗、價格標紅
func buy_button(row: Control, label: String, id: String, done: bool, cost: int, action: Callable) -> void:
	var b := small(row, label, action, 128)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.set_meta("row", id)
	b.disabled = done or g.progress.bones < cost
	if not done:  # 價格: 獸骨的圖加數字
		b.text = str(cost)
		b.icon = Kit.mark("獸骨")
		b.tooltip_text = label
	if done:
		b.add_theme_color_override("font_disabled_color", UI.BRIGHT)
	elif b.disabled:
		b.add_theme_color_override("font_disabled_color", Kit.RED)
	else:
		b.add_theme_color_override("font_color", UI.BRIGHT)


# 分欄的頁: 左右鍵走到同一排隔壁的按鈕。不指定的話引擎挑「最近的」, 會跳到下面置中的「返回」
func link_rows(list: Control, across: int) -> void:
	var all: Array = list.find_children("*", "Button", true, false)
	for i in all.size():
		var b: Button = all[i]
		b.focus_neighbor_left = b.get_path_to(all[i - 1] if i % across > 0 else b)
		b.focus_neighbor_right = b.get_path_to(all[i + 1] if i % across < across - 1 and i + 1 < all.size() else b)


# 清單重建後, 把選取框放回原本那一排的按鈕 (買完還能接著按)。
# 那顆不能按了 (滿級、買不起) 也留在那一排: 跳去別排的話, 連按確定會買到沒想買的東西
func focus_row(list: Control, id: String) -> void:
	for b: Button in list.find_children("*", "Button", true, false):
		if b.get_meta("row", "") == id:
			b.grab_focus()
			return
	focus_first()


# 圖鑑: 每區一排小格子 (武器、進化、被動、怪物), 選到哪一格下面就寫那一格的名字和說明
# 戰績: 打得最好的 10 局 (logic/records.gd)
func fill_records() -> void:
	var p := clear("records")
	var best: Dictionary = Meta.best(g.progress.get("best"))
	var line := Kit.hbox()
	p.add_child(line)
	for part: Array in [[g.progress.get("runs", 0), "出征次數"], [g.progress.get("wins", 0), "過關次數"], [best.kills, "單局最多擊殺"], [best.level, "最高等級"], [best.days, "最多撐過幾天"]]:
		line.add_child(Kit.stat(str(part[0]), part[1], 150))
	var list: Array = g.progress.get("records", [])
	p.add_child(Kit.section("最好的 10 局"))
	if list.is_empty():
		var none := Kit.vbox(8)
		none.custom_minimum_size.y = 130
		none.alignment = BoxContainer.ALIGNMENT_CENTER
		var mark := Kit.badge("骷髏", 48, UI.DIM, 4.0)
		mark.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		none.add_child(mark)
		none.add_child(Kit.text("還沒有戰績。出城打一局吧！", UI.TEXT, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER))
		p.add_child(none)
	else:
		var table := GridContainer.new()
		table.columns = 8
		table.add_theme_constant_override("h_separation", 26)
		table.add_theme_constant_override("v_separation", 8)
		for head in ["名次", "結果", "英雄", "地圖", "難度", "擊殺", "等級", "日期"]:
			table.add_child(Kit.text(head, UI.SMALL, UI.DIM))
		for i in list.size():
			var r: Dictionary = list[i]
			var color: Color = UI.BRIGHT if r.won else UI.INK
			table.add_child(Kit.text(str(i + 1), UI.SMALL, UI.GOLD))
			table.add_child(Kit.text("過關" if r.won else "撐過 %d 天" % r.days, UI.SMALL, color))
			table.add_child(Kit.text(r.hero if r.party == 1 else "%s・%d 人" % [r.hero, r.party], UI.SMALL, color))
			for cell in [r.map, r.difficulty, str(r.kills), str(r.level), r.date]:
				table.add_child(Kit.text(cell, UI.SMALL, color))
		p.add_child(framed(table))
	button(p, "返回", back)


func fill_achieve() -> void:
	var p := clear("achieve")
	var have: Array = g.progress.get("achieved", [])
	var line := Kit.hbox(14)
	p.add_child(line)
	line.add_child(Kit.text("拿到 %d／%d" % [have.size(), Achieve.LIST.size()], UI.TEXT, UI.BRIGHT))
	var progress := Kit.bar(200, have.size() / float(Achieve.LIST.size()))
	progress.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(progress)
	var list := Kit.grid(2)
	p.add_child(list)
	for row: Array in Achieve.LIST:
		var got := have.has(row[0])
		var made := Kit.card(460, UI.BRONZE if got else Kit.EDGE, Kit.CARD if got else Kit.CARD_DIM)
		list.add_child(made[0])
		made[1].add_child(Kit.badge("獎牌" if got else "鎖", 44, UI.BRIGHT if got else Color("6b6470"), 3.0 if got else 2.0))
		var col := Kit.vbox(0)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		made[1].add_child(col)
		col.add_child(Kit.text(row[1], UI.TEXT, UI.GOLD if got else UI.DIM))
		col.add_child(Kit.para(row[2], 200, UI.INK if got else UI.DIM))
	button(p, "返回", back)


func fill_codex() -> void:
	var p := clear("codex")
	var book: Dictionary = g.progress.get("codex", {})
	var tally := Codex.count(book)
	var head := text("收集了 %d／%d" % tally + ("　　這局拿到的，打完這局才會記進來" if g.started else ""), UI.SMALL)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_theme_color_override("font_color", UI.DIM)
	p.add_child(head)
	p.add_child(Kit.bar(0, tally[0] / maxf(tally[1], 1.0)))
	var record := text(records_line(g.progress), UI.SMALL)
	record.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	record.add_theme_color_override("font_color", UI.INK)
	p.add_child(record)
	var name_label := text("", UI.TEXT)
	name_label.add_theme_color_override("font_color", UI.GOLD)
	var body := text("", UI.TEXT)
	var note := text("", UI.SMALL)
	note.add_theme_color_override("font_color", UI.DIM)
	var show_entry := func(part: String, id: String) -> void:
		var e := Codex.entry(book, part, id, g.progress.unlocked)
		name_label.text = e.name
		body.text = e.body
		note.text = e.note
	var table := GridContainer.new()
	table.columns = 2
	table.add_theme_constant_override("h_separation", 14)
	table.add_theme_constant_override("v_separation", 8)
	var first: Button = null
	for part: Array in Codex.PARTS:
		var list: Array = Codex.ids(part[0])
		var got := list.filter(func(id: String) -> bool: return Codex.has(book, part[0], id)).size()
		var label := text("%s\n%d／%d" % [part[1], got, list.size()], UI.SMALL)
		label.add_theme_color_override("font_color", UI.GOLD)
		label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		table.add_child(label)
		var cells := GridContainer.new()
		cells.columns = 15
		cells.add_theme_constant_override("h_separation", 4)
		cells.add_theme_constant_override("v_separation", 4)
		for id: String in list:
			var b := codex_cell(part[0], id, Codex.has(book, part[0], id))
			b.focus_entered.connect(show_entry.bind(part[0], id))
			b.mouse_entered.connect(show_entry.bind(part[0], id))
			cells.add_child(b)
			if first == null:
				first = b
		table.add_child(cells)
	p.add_child(table)
	var detail := VBoxContainer.new()  # 固定高度: 換格子時下面的按鈕不要跳來跳去
	detail.custom_minimum_size = Vector2(0, 104)
	detail.add_theme_constant_override("separation", 2)
	for l: Label in [name_label, body, note]:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 760
		detail.add_child(l)
	p.add_child(framed(detail))
	button(p, "返回", back)
	first.set_meta("first", true)
	show_entry.call(Codex.PARTS[0][0], Codex.ids(Codex.PARTS[0][0])[0])


# 圖鑑的一格: 能用方向鍵、手把選的按鈕, 上面畫圖示; 選到時外面一圈金框
func codex_cell(part: String, id: String, seen: bool) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(44, 44)
	b.focus_mode = Control.FOCUS_ALL
	b.set_meta("codex", part + "|" + id)
	b.draw.connect(func() -> void:
		Codex.draw_cell(b, part, id, seen, Rect2(Vector2(3, 3), b.size - Vector2(6, 6)))
		if b.has_focus() or b.is_hovered():
			UI.frame(b, Rect2(Vector2.ZERO, b.size), UI.BRIGHT, 2.0))
	return b


# 清掉一頁除了標題和細線以外的內容
func clear(id: String) -> VBoxContainer:
	var p: VBoxContainer = pages[id]
	for c in p.get_children().slice(2):
		p.remove_child(c)
		c.queue_free()
	return p


# 升級三選一: 三張卡片排一排 (只有單人會用這頁; 多人在角色旁邊選, 見 view/hud.gd offers)
func show_levelup() -> void:
	var p := clear("levelup")
	var sim = g.sim
	var first: String = g.tips.take("升級")  # 第一次升級: 多講一句這是什麼
	if first != "":
		var tip := text(first, UI.TEXT)
		tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tip.add_theme_color_override("font_color", UI.BRIGHT)
		p.add_child(tip)
	var deck := HBoxContainer.new()
	deck.alignment = BoxContainer.ALIGNMENT_CENTER
	deck.add_theme_constant_override("separation", 14)
	for i in sim.picks.size():
		var card := Cards.new(Cards.pick_info(sim, sim.picks[i], str(i + 1), g.progress.get("codex", {})))
		card.pressed.connect(g.choose.bind(i))
		deck.add_child(card)
	p.add_child(deck)
	var again := button(p, "R 重抽（剩 %d 次）" % sim.rerolls, g.reroll)
	again.disabled = not Levelup.can_reroll(sim)  # 重抽出來還是同一組時不能按
	show_page("levelup")


# 開寶箱：拿到的東西一樣一張卡, 按「收下」繼續
func show_loot() -> void:
	var p := clear("loot")
	var deck := GridContainer.new()  # 一排最多 4 張: 兩個寶箱同時打開、各開到 3 樣時有 6 張, 排成一排會超出畫面
	var rows := ceili(g.sim.loot.size() / 4.0)
	deck.columns = maxi(1, ceili(g.sim.loot.size() / float(maxi(1, rows))))
	deck.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	deck.add_theme_constant_override("h_separation", 24)
	deck.add_theme_constant_override("v_separation", 22)
	var evolve := false
	var fuse := false
	for line: String in g.sim.loot:
		var info := Cards.loot_info(line)
		evolve = evolve or info.gold
		fuse = fuse or line.contains(" 合體成 ")
		deck.add_child(Cards.new(info, false))
	p.add_child(deck)
	var title: Label = p.get_child(0)
	title.text = "武器合體了！" if fuse else "武器進化了！" if evolve else "寶箱！一次開到 %d 樣" % g.sim.loot.size() if g.sim.loot.size() > 1 else "寶箱！"
	title.add_theme_color_override("font_color", UI.BRIGHT if evolve else UI.GOLD)
	UI.primary(button(p, "收下", g.take_loot))
	show_page("loot")
	if evolve:
		box_style.border_color = UI.BRIGHT


# 車廂件三選一 (D-060 提議中): 和升級一樣的卡片, 右上角寫價格; 買不起的不能選, 寫還差幾個
func show_parts() -> void:
	var p := clear("parts")
	var sim: Sim = g.sim
	var have := Kit.hbox(20)
	have.alignment = BoxContainer.ALIGNMENT_CENTER
	have.add_child(Kit.amount("木頭", sim.wood))
	have.add_child(Kit.amount("石頭", sim.stone))
	have.add_child(Kit.text("沒用完的會帶回王城", UI.SMALL, UI.DIM))
	p.add_child(have)
	var deck := HBoxContainer.new()
	deck.alignment = BoxContainer.ALIGNMENT_CENTER
	deck.add_theme_constant_override("separation", 14)
	for i in sim.shelf.size():
		var id := sim.shelf[i]
		var part: Dictionary = D.PARTS[id]
		var short := Parts.block(sim, id)
		var info := {"key": str(i + 1), "icon": part.icon, "title": id, "tag": "", "price": part.cost, "new": short == "", "body": part.note, "notes": [], "gold": false}
		if short != "":
			info.notes.append([short, UI.BAD])
		var card := Cards.new(info, short == "")
		card.pressed.connect(g.take_part.bind(i))
		if short != "":  # 買不起: 框和旁邊的一樣, 整張暗一點
			card.add_theme_stylebox_override("disabled", card.get_theme_stylebox("normal"))
			card.modulate = Color(0.7, 0.7, 0.7)
		deck.add_child(card)
	p.add_child(deck)
	button(p, "%d　先不裝" % (sim.shelf.size() + 1), func() -> void: g.take_part(sim.shelf.size()))
	show_page("parts")


# 遠征路線 (D-050 提議中): 守完一晚跳出路線圖, 選下一站。上面是羊皮紙地圖 (view/routemap.gd, 由左往右走), 下面一條路一顆按鈕, 寫著那一站有什麼
const ROUTE_NOTE := "每晚守完選下一站：森林木頭多，山谷石頭多，獵場經驗多，遺跡有人等著救。最後一晚打頭目"
const ROUTE_COLORS := {"王國平原": Color("a9b05c"), "黑潮沼澤": Color("6f9c88"), "灰燼荒原": Color("a87a80")}  # 羊皮紙上那種地貌的顏色


func route_name(n: Dictionary) -> String:
	return "%s・%s" % ([n.kind, g.sim.boss_kind] if n.kind == D.ROUTE_BOSS else [n.kind, n.map])


func show_route() -> void:
	var p := clear("route")
	var sim: Sim = g.sim
	var title: Label = p.get_child(0)
	title.text = "第 %d 天・選下一站" % sim.day
	var map := Control.new()
	var wide := 330 if g.Camp.seated() and g.get_viewport().get_visible_rect().size.x < 1500.0 else 430  # 坐在營火旁: 左邊留給鏡頭
	map.custom_minimum_size = Vector2(wide, RouteMap.TALL) * 2.0
	map.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	map.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	walked()
	var ahead := {sim.node: true}  # 從現在這裡還走得到的節點 (編號小的在前面, 照順序走一遍就好)
	for i in sim.route.size():
		if ahead.has(i):
			for t: int in sim.route[i].next:
				ahead[t] = true
	var names := range(sim.route.size()).map(func(i: int) -> String:
		var n: Dictionary = sim.route[i]
		return "現在" if i == sim.node else ("%d　" % (sim.fork.find(i) + 1) if sim.fork.has(i) else "") + ("舊王座" if n.kind == D.ROUTE_BOSS and sim.boss_kind == D.LAST_BOSS else n.kind))
	var plates: Array = sim.route.map(func(n: Dictionary) -> float: return RouteMap.plate_width("1　" + ("舊王座" if n.kind == D.ROUTE_BOSS else n.kind)))
	var plan := RouteMap.plan(sim.route, sim.boss_kind, wide, plates)
	var tex := RouteMap.bake(sim.route, sim.boss_kind, plan, wide, sim.node, ahead, trail)
	var view := {"route": sim.route, "boss": sim.boss_kind, "plan": plan, "now": sim.node, "fork": sim.fork, "focus": -1, "ahead": ahead, "trail": trail.duplicate(), "names": names, "calm": g.settings.calm}
	map.draw.connect(func() -> void:
		view.focus = route_focus
		RouteMap.paint(map, tex, view))
	if not view.calm:  # 選到的路一段一段往前走
		var beat := Timer.new()
		beat.wait_time = 0.13
		beat.autostart = true
		beat.timeout.connect(map.queue_redraw)
		map.add_child(beat)
	p.add_child(map)
	var key := HBoxContainer.new()  # 顏色是哪張地圖
	key.alignment = BoxContainer.ALIGNMENT_CENTER
	key.add_theme_constant_override("separation", 8)
	for m: String in ROUTE_COLORS:
		if sim.route.any(func(n: Dictionary) -> bool: return n.map == m):
			var patch := ColorRect.new()
			patch.color = ROUTE_COLORS[m]
			patch.custom_minimum_size = Vector2(16, 16)
			patch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			key.add_child(patch)
			key.add_child(text(m + "　", UI.SMALL))
	p.add_child(key)
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	row.add_theme_constant_override("separation", 20)
	p.add_child(row)
	for i in sim.fork.size():
		var n: Dictionary = sim.route[sim.fork[i]]
		var col := VBoxContainer.new()
		row.add_child(col)
		var b := button(col, "%d　%s" % [i + 1, route_name(n)], func() -> void: g.take_route(i))
		b.custom_minimum_size = Vector2(320, 44)
		b.focus_entered.connect(func() -> void:
			route_focus = sim.fork[i]
			map.queue_redraw())
		b.mouse_entered.connect(b.grab_focus)
		var lines: Array = ["打倒牠就過關"] if n.kind == D.ROUTE_BOSS else [D.ROUTE_KINDS[n.kind].note]
		if n.map != D.MAP:  # 王國平原的說明是「原本的地圖」, 選路時沒有用
			lines.append(D.MAPS[n.map].note)
		for line: String in lines:
			var about := text(line, UI.SMALL)
			about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			about.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			about.custom_minimum_size.x = 320
			col.add_child(about)
	route_focus = -1
	show_page("route")


var route_focus := -1  # 選取框在哪個節點的按鈕上 (圖上那一條路畫亮)
var trail := []  # 這局走過的站, 照順序 (路線圖上畫實線)
var trail_of := 0  # trail 是哪一張路線圖的


# 記下走到哪裡。中間漏記 (沒開過路線圖就到了) 的話, 照圖往回找一條走得到的路補上
func walked() -> void:
	var sim: Sim = g.sim
	if trail_of != hash(sim.route) or trail.is_empty():
		trail_of = hash(sim.route)
		trail = [0]
	if trail.back() == sim.node:
		return
	if not sim.route[trail.back()].next.has(sim.node):
		trail = [sim.node]
		while trail[0] != 0:
			for i in sim.route.size():
				if sim.route[i].next.has(trail[0]):
					trail.push_front(i)
					break
		return
	trail.append(sim.node)


# 這局的獸骨是怎麼算出來的 (照 logic/meta.gd 的 reward 和 farmed)。回傳 [[說明, 數字的字], ...], 最後一列是合計
static func bone_lines(sim, farmers: int) -> Array:
	var won: bool = sim.state == "won"
	var days: int = sim.day if won else sim.day - 1
	var out: Array = [["天數", "+%d" % (days * D.BONES_PER_DAY)]]
	out.append(["擊殺", "+%d" % (sim.kills / D.BONES_PER_KILLS)])
	if sim.loot_bones > 0:
		out.append(["寶箱", "+%d" % sim.loot_bones])
	if won:
		out.append(["過關", "+%d" % D.BONES_WIN])
	if sim.boss_killed:
		out.append(["頭目", "+%d" % D.BONES_BOSS])
	var mul: float = D.DIFFICULTIES[sim.difficulty].bones
	if not is_equal_approx(mul, 1.0):
		out.append([sim.difficulty, "×%s" % str(mul)])
	if farmers > 0:  # D-020 提議中: 農夫
		out.append(["農夫", "+%d%%" % roundi(D.FARM_BONUS * farmers * 100)])
	out.append(["這局拿到", "%d" % Meta.farmed({"jobs": {"農夫": farmers}}, Meta.reward(sim))])
	return out


# 結算: 贏和輸的標題、外框、背景顏色都不一樣; 三個大數字、用了什麼、拿到多少獸骨 (怎麼算的縮成一行小字)
func show_result() -> void:
	var p := clear("result")
	var sim = g.sim
	var won: bool = sim.state == "won"
	var days: int = sim.day if won else sim.day - 1
	var tone: Color = UI.BRIGHT if won else UI.BAD
	var title: Label = p.get_child(0)
	title.text = "過關！" if won else "戰車被攻破了"
	title.add_theme_color_override("font_color", tone)
	title.add_theme_font_size_override("font_size", UI.HUGE)
	p.get_child(1).color = tone
	var sub := text("無盡模式：撐過了 %d 個夜晚" % days if sim.endless else "戰車撐過了 %d 個夜晚，天亮了" % D.NIGHTS_TO_WIN if won else "倒在第 %d %s，離過關還差 %d 晚" % [sim.day, "晚" if sim.night else "天的白天", D.NIGHTS_TO_WIN - days], UI.TEXT)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", UI.INK if won else UI.DIM)
	p.add_child(sub)
	var run := text("%s・%s（%s）・%d 人" % [sim.hero_kind, sim.map, sim.difficulty, sim.party()], UI.SMALL)  # 這局的設定 (截圖分享時看得出打的是什麼)
	run.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	run.add_theme_color_override("font_color", UI.DIM)
	p.add_child(run)

	var halves := Kit.hbox(20)  # 左邊: 打得怎樣、拿到什麼; 右邊: 用了什麼、各打出多少傷害
	p.add_child(halves)
	var left := Kit.vbox(10)
	left.custom_minimum_size.x = 440
	halves.add_child(left)
	var right := Kit.vbox(8)
	halves.add_child(right)

	# 三個大數字
	var stats := Kit.hbox()
	for part: Array in [[str(days) if sim.endless else "%d / %d" % [days, D.NIGHTS_TO_WIN], "撐過幾天"], [str(sim.kills), "擊殺"], ["Lv %d" % sim.level, "英雄等級"]]:
		stats.add_child(Kit.stat(part[0], part[1], 130, tone if part[1] == "撐過幾天" else UI.INK, "新紀錄" if part[1] in g.last_best else ""))  # 這局破了以前的個人紀錄
	left.add_child(stats)

	# 獸骨: 一行一項, 最後是合計
	left.add_child(Kit.section("獲得獸骨"))
	var bill := Kit.vbox(4)
	for line: Array in bone_lines(sim, int(g.progress.jobs.get("農夫", 0))).slice(0, -1):
		var entry := Kit.hbox()
		entry.add_child(Kit.text(line[0], UI.SMALL, UI.DIM))
		entry.add_child(Kit.spacer())
		entry.add_child(Kit.text(line[1]))
		bill.add_child(entry)
	var total := Kit.hbox()
	total.add_child(Kit.text("這局拿到", UI.TEXT, UI.BRIGHT))
	total.add_child(Kit.spacer())
	total.add_child(Kit.amount("獸骨", maxi(g.last_reward, 0), UI.HEAD, UI.BRIGHT, 2, "+"))
	bill.add_child(total)
	var owned := Kit.text("共有 %d" % g.progress.bones, UI.SMALL, UI.DIM, HORIZONTAL_ALIGNMENT_RIGHT)
	bill.add_child(owned)
	left.add_child(framed(bill))

	fill_dealt(right, sim)

	# 這局還帶回什麼: 一行一件事
	var more := PackedStringArray()
	if g.last_map != "":  # 這張地圖、這個難度的新成績
		more.append(g.last_map)
	if not g.last_achieved.is_empty():
		more.append("新成就：" + "、".join(PackedStringArray(g.last_achieved)))
	if g.last_rank > 0:
		more.append("戰績第 %d 名" % g.last_rank)
	if g.last_shard > 0:
		more.append("拿回一塊王冠碎片（%d／%d）" % [g.last_shard, D.BOSSES.size()])
	var fresh := more.size()  # 前面這幾行是好消息, 標金色
	if g.last_threat:
		more.append("威脅等級升到 %d：怪變強，夜裡多了%s" % [g.progress.threat, D.BOSS_MINION])
	var saved := PackedStringArray(sim.rescued)  # D-018、D-020 提議中: 救回的人和國民
	if sim.citizens > 0:
		saved.append("國民 %d 位" % sim.citizens)
	if not saved.is_empty():
		more.append("救回" + "、".join(saved))
	if found_line(g.last_found) != "":
		more.append(found_line(g.last_found))
	var haul: bool = g.last_haul[0] + g.last_haul[1] > 0
	if haul or not more.is_empty():
		left.add_child(Kit.section("這局的收穫"))
		var news := Kit.vbox(4)
		for i in more.size():
			news.add_child(Kit.para(more[i], 400, UI.BRIGHT if i < fresh else UI.INK))
		if haul:  # 帶回王城的木頭、石頭
			var load_row := Kit.hbox(20)
			for i in 2:
				load_row.add_child(Kit.amount(["木頭", "石頭"][i], g.last_haul[i], UI.TEXT, UI.INK, 2, "+"))
			news.add_child(load_row)
		left.add_child(framed(news))

	var go := HBoxContainer.new()
	go.alignment = BoxContainer.ALIGNMENT_CENTER
	go.add_theme_constant_override("separation", 12)
	p.add_child(go)
	var home := button(go, "回城鎮", g.enter_town)
	home.custom_minimum_size.x = 200
	var again := button(go, "再來一局", g.start_run)
	again.custom_minimum_size.x = 200
	again.set_meta("first", true)
	UI.primary(again)
	show_page("result")
	# 巨獸倒下的那一刻手指通常還在按 (手把 A 是蓋塔): 先鎖一下再讓按鈕能按, 才不會沒看到結算就跳走
	home.disabled = true
	again.disabled = true
	get_tree().create_timer(0.8).timeout.connect(func() -> void:
		if is_instance_valid(again) and current == "result":
			home.disabled = false
			again.disabled = false
			focus_first())
	box_style.border_color = tone
	veil.color = Color(0.12, 0.09, 0.0, 0.62) if won else Color(0.16, 0.01, 0.03, 0.8)


# 結算右半邊。單人: 武器和塔照傷害排, 一行一條長條, 一眼看出誰打最多; 多人: 每人一排圖示, 底下寫傷害
func fill_dealt(right: Control, sim) -> void:
	var best := 0.0
	for v: float in sim.dealt.values():
		best = maxf(best, v)
	var built: Array = []
	var counted := {}  # 同一種塔蓋了好幾座: 傷害只寫在第一座底下 (記的是那一種塔的總和)
	for t in sim.towers:
		var top: bool = t.lv >= D.TOWER_MAX_LV
		var hurt: float = sim.dealt.get(Sim.dealt_key(-1, t.kind), 0.0)
		var shown := "" if t.kind == "修補塔" or counted.has(t.kind) else short_num(hurt)
		counted[t.kind] = maxi(t.lv, counted.get(t.kind, 0))
		built.append([t.kind, "★" if top else str(t.lv), top, shown, shown != "" and best > 0.0 and hurt >= best])
	right.add_child(Kit.section("造成的傷害"))
	if sim.party() == 1:
		var list: Array = []  # [名字, 傷害, 要不要金框]
		for cell: String in Weapons.cells(sim):
			list.append([cell, cell_hurt(sim, 0, cell), sim.evolved.has(cell.get_slice("＋", 0))])
		for kind: String in counted:
			if kind != "修補塔":
				list.append([kind, float(sim.dealt.get(Sim.dealt_key(-1, kind), 0.0)), counted[kind] >= D.TOWER_MAX_LV])
		list.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
		best = maxf(1.0, list[0][1] if not list.is_empty() else 1.0)
		var bars := Kit.vbox(6)
		for i in list.size():
			var row := Kit.hbox(12)
			row.add_child(icon(list[i][0], 36, list[i][2]))
			var name := Kit.text(Weapons.fuse_name(list[i][0]) if "＋" in list[i][0] else list[i][0], UI.SMALL, UI.BRIGHT if i == 0 else UI.INK)
			name.custom_minimum_size.x = 120
			row.add_child(name)
			row.add_child(Kit.bar(220, list[i][1] / best, UI.GOLD if i == 0 else UI.BRONZE, 14.0))
			var amount := Kit.text(short_num(list[i][1]), UI.SMALL, UI.BRIGHT if i == 0 else UI.INK, HORIZONTAL_ALIGNMENT_RIGHT)
			amount.custom_minimum_size.x = 80
			row.add_child(amount)
			bars.add_child(row)
		right.add_child(framed(bars))
	var team := Kit.vbox(8)
	for who in sim.party():
		sim.swap(who)
		var gear: Array = []
		for cell: String in Weapons.cells(sim):
			var w := cell.get_slice("＋", 0)
			var hurt := cell_hurt(sim, who, cell)
			gear.append([cell, "★" if sim.evolved.has(w) else str(sim.weapons[w]), sim.evolved.has(w), short_num(hurt), best > 0.0 and hurt >= best])
		var skills: Array = []
		for s in sim.passives:
			skills.append([s, str(sim.passives[s]), false])
		var row := Kit.hbox(18)
		if sim.party() > 1:
			row.add_child(strip("%dP 武器" % (who + 1), gear))
		if not skills.is_empty():
			row.add_child(strip("被動", skills))
		if row.get_child_count() > 0:
			team.add_child(row)
		sim.swap(who)
	if team.get_child_count() > 0:
		right.add_child(framed(team))
	if built.is_empty():
		right.add_child(Kit.text("這局沒有蓋塔", UI.SMALL, UI.DIM))
	elif sim.party() > 1:
		right.add_child(framed(strip("車上的塔", built)))


# 圖鑑頁上方的個人紀錄: 出征幾次、過關幾次、總共打倒幾隻, 和單局最好的幾項
static func records_line(progress: Dictionary) -> String:
	var best: Dictionary = Meta.best(progress.get("best"))
	var total := 0
	var slain = progress.get("codex", {}).get("slain", {})
	if slain is Dictionary:
		for n in slain.values():
			total += int(n)
	return "出征 %d 次・過關 %d 次・總共打倒 %d 隻　｜　單局最多擊殺 %d・最高 Lv %d・最多撐過 %d 天" % [progress.get("runs", 0), progress.get("wins", 0), total, best.kills, best.level, best.days]


# 結算畫面: 這局第一次記進圖鑑的東西, 太多就只寫前幾個
static func found_line(found: Array) -> String:
	if found.is_empty():
		return ""
	var shown := "、".join(PackedStringArray(found.slice(0, 5)))
	if found.size() > 5:
		shown += " 等 %d 項" % found.size()
	return "圖鑑新收錄：" + shown


# 暫停頁上面一排: 戰鬥中不顯示的數字
func fill_pause_stats() -> void:
	for old in pause_stats.get_children():
		pause_stats.remove_child(old)
		old.queue_free()
	var sim = g.sim
	for part: Array in [["第 %d 晚" % sim.day if sim.night else "第 %d 天" % sim.day, sim.difficulty], [str(sim.kills), "擊殺"], [str(sim.wood), "木頭"], [str(sim.stone), "石頭"]]:
		pause_stats.add_child(Kit.stat(part[0], part[1], 150))


# 暫停頁的這局配置。單人: 每把武器一行, 寫還差什麼才能進化; 多人: 每人一排圖示, 能進化的另外寫一行
func fill_build() -> void:
	for old in pause_build.get_children():
		pause_build.remove_child(old)
		old.queue_free()
	var sim = g.sim
	if sim == null:
		return
	for who in sim.party():
		sim.swap(who)
		if sim.party() == 1:
			for cell: String in Weapons.cells(sim):
				var w := cell.get_slice("＋", 0)
				var line := evolve_line(sim, w)
				var row := weapon_row(cell, sim.weapons[w], sim.evolved.has(w), line[0], line[1])
				var hurt := text("傷害 " + short_num(cell_hurt(sim, who, cell)), UI.SMALL)  # 這局到現在這把打出多少
				hurt.custom_minimum_size.x = 96
				hurt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				hurt.add_theme_color_override("font_color", UI.DIM)
				row.add_child(hurt)
				row.move_child(hurt, 2)
				pause_build.add_child(framed(row))
			var skills: Array = []
			for s in sim.passives:
				skills.append([s, str(sim.passives[s]), false])
			var last := Kit.vbox(6)
			if not skills.is_empty():
				last.add_child(strip("被動", skills))
			last.add_child(stat_flow(stat_parts(sim)))
			pause_build.add_child(framed(last))
		else:
			var one := Kit.vbox(2)
			pause_build.add_child(framed(one))
			var gear: Array = []
			var ready := PackedStringArray()
			for cell: String in Weapons.cells(sim):
				var w := cell.get_slice("＋", 0)
				gear.append([cell, "★" if sim.evolved.has(w) else str(sim.weapons[w]), sim.evolved.has(w)])
				if Weapons.can_evolve(sim, w):
					ready.append("〈%s〉" % w)
			for s in sim.passives:
				gear.append([s, str(sim.passives[s]), false])
			one.add_child(strip("%dP" % (who + 1), gear))
			var parts := stat_parts(sim, false)  # 塔是大家共用的, 不用每人寫一次
			parts[0] = "%dP %s" % [who + 1, parts[0]]
			if sim.party() <= 2:
				one.add_child(stat_flow(parts))
			else:  # 3、4 人: 每人只佔一行, 太長的尾巴用「…」收掉, 暫停頁才不會超出畫面
				var row := text("・".join(parts), UI.SMALL)
				row.add_theme_color_override("font_color", UI.DIM)
				row.autowrap_mode = TextServer.AUTOWRAP_OFF
				row.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				one.add_child(row)
			if not ready.is_empty():
				var note := text("%dP：%s開寶箱就進化" % [who + 1, "、".join(ready)], UI.SMALL)
				note.add_theme_color_override("font_color", UI.GOLD)
				one.add_child(note)
		sim.swap(who)


# 能力一覽排成一行: 一項一個 Label, 換行只換在項目之間, 不會把「受到的傷害」切成兩半
func stat_flow(parts: PackedStringArray) -> HFlowContainer:
	var stats := HFlowContainer.new()
	stats.add_theme_constant_override("h_separation", 0)
	stats.add_theme_constant_override("v_separation", 0)
	for i in parts.size():
		var bit := text(parts[i] + ("・" if i < parts.size() - 1 else ""), UI.SMALL)
		bit.add_theme_color_override("font_color", UI.DIM)
		stats.add_child(bit)
	return stats


# 暫停頁的能力一覽 (多人每人一行): 血量照寫, 其他只寫和一開始不一樣的 (被動、局外強化、救回的人加的)
static func stat_line(sim) -> String:
	return "・".join(stat_parts(sim))


static func stat_parts(sim, towers := true) -> PackedStringArray:
	var parts := PackedStringArray(["血量 %d／%d" % [ceili(sim.hero_hp), roundi(sim.hero_max)]])
	var pct := func(x: float) -> int: return roundi(x * 100.0)
	if pct.call(sim.power - 1.0) != 0:
		parts.append("傷害 %+d%%" % pct.call(sim.power - 1.0))
	if pct.call(sim.haste - 1.0) != 0:
		parts.append("武器冷卻快 %d%%" % pct.call(sim.haste - 1.0))
	if pct.call(sim.armor) != 0:
		parts.append("受到的傷害 -%d%%" % pct.call(sim.armor))
	if sim.regen > 0.0:
		parts.append("每秒回 %s 點血" % (str(roundi(sim.regen)) if is_equal_approx(sim.regen, roundf(sim.regen)) else "%.1f" % sim.regen))
	var base: float = D.HEROES[sim.hero_kind].speed
	if pct.call(sim.hero_speed / base - 1.0) != 0:
		parts.append("移動速度 %+d%%" % pct.call(sim.hero_speed / base - 1.0))
	if roundi(sim.magnet - D.MAGNET) != 0:
		parts.append("撿東西範圍 %+d" % roundi(sim.magnet - D.MAGNET))
	if towers and pct.call(sim.tower_power) != 0:
		parts.append("塔的傷害 %+d%%" % pct.call(sim.tower_power))
	return parts


# 一把武器還差什麼才能進化。回傳 [文字, 要不要標金色]
static func evolve_line(sim, w: String) -> Array:
	if not D.EVOLVE_WITH.has(w):
		return ["", false]
	var into: String = D.EVOLVED[w][0]
	if sim.evolved.has(w):  # 合體 (D-062 提議中): 合了寫是哪兩把; 還沒合寫還差什麼
		var other := Weapons.partner(sim, w)
		if other != "":
			return ["〈%s〉和〈%s〉合成一格" % [into, D.EVOLVED[other][0]], true]
		var rest := Weapons.loose(sim).filter(func(o: String) -> bool: return o != w)
		return [("已進化成〈%s〉，再進化一把就能合體" % into) if rest.is_empty() else "已進化成〈%s〉，★ 開寶箱就合體" % into, true]
	if Weapons.can_evolve(sim, w):
		return ["★ 開寶箱就進化成〈%s〉" % into, true]
	var need := PackedStringArray()
	if sim.weapons[w] < D.WEAPON_MAX_LV:
		need.append("升到 %d 級" % D.WEAPON_MAX_LV)
	var pair: String = D.EVOLVE_WITH[w]
	if not sim.passives.has(pair):
		if not Levelup.can_take_passive(sim, pair):
			return ["被動欄滿了，這局不能進化成〈%s〉" % into, false]  # 拿不到那個被動了, 不要再叫人去拿
		need.append("拿被動〈%s〉" % pair)
	return ["進化成〈%s〉還要%s" % [into, "、".join(need)], false]


# 這一格這局打出多少傷害 (合體的兩把加起來)
static func cell_hurt(sim, who: int, cell: String) -> float:
	var sum := 0.0
	for w in cell.split("＋"):
		sum += sim.dealt.get(Sim.dealt_key(who, w), 0.0)
	return sum


# 暫停頁一把武器一行: 圖示、名字和等級、進化條件
func weapon_row(w: String, lv: int, evolved: bool, line: String, gold: bool) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.add_child(icon(w, 40, evolved))
	var col := Kit.vbox(4)
	col.custom_minimum_size.x = 130
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(Kit.text(w if not evolved else "%s　★" % (Weapons.fuse_name(w) if "＋" in w else w), UI.SMALL, UI.BRIGHT if evolved else UI.INK))
	col.add_child(Kit.pips(lv, D.WEAPON_MAX_LV))
	row.add_child(col)
	var why := Kit.para(line, 260, UI.GOLD if gold else UI.DIM)
	why.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(why)
	return row


# 一排小圖示, 前面一個小標題。items: [[名字, 右下角的字, 要不要金框, (可省略) 底下的傷害, (可省略) 是不是這局打最多的], ...]
func strip(title: String, items: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var head := text(title, UI.SMALL)
	head.add_theme_color_override("font_color", UI.DIM)
	row.add_child(head)
	var tall := items.any(func(item: Array) -> bool: return item.size() > 3)
	for item: Array in items:
		var c := Control.new()
		c.custom_minimum_size = Vector2(48 if tall else 40, 58 if tall else 40)
		c.tooltip_text = item[0]
		c.draw.connect(func() -> void:
			var left := 4.0 if tall else 0.0
			UI.icon(c, item[0], Vector2(left, 0), 40, UI.BRIGHT if item[2] else UI.LINE, item[2])
			UI.outlined(c, Vector2(left, 37), item[1], UI.SMALL, UI.BRIGHT if item[2] else UI.INK, HORIZONTAL_ALIGNMENT_RIGHT, 38)
			if item.size() > 3 and item[3] != "":
				var top: bool = item.size() > 4 and item[4]
				UI.outlined(c, Vector2(0, 56), item[3], UI.SMALL, UI.GOLD if top else UI.DIM, HORIZONTAL_ALIGNMENT_CENTER, 48))
		if item.size() > 3 and item[3] != "":
			c.tooltip_text = "%s：這局打出 %s 傷害" % [item[0], item[3]]
		row.add_child(c)
	return row


# 結算畫面的傷害: 一萬以下寫整數, 以上寫幾萬 (例: 12345 → 1.2萬)
static func short_num(v: float) -> String:
	return Codex.amount(v)


# 城門最上面和最下面的字
func fill_gate_note() -> void:
	var head := ""
	for old in gate_purse.get_children():
		gate_purse.remove_child(old)
		old.queue_free()
	gate_purse.add_child(Kit.purse(g.progress.bones))
	var boss: bool = g.route_on or Meta.boss_next(g.progress)  # 走遠征路線: 每次最後都有頭目
	if boss:
		head += "這次最後一晚有頭目「%s」，打倒牠才會天亮" % (Meta.route_boss(g.progress) if g.route_on else Meta.boss_kind(g.progress))
	else:
		head += "這次之後再出城 %d 次會遇到頭目" % (D.BOSS_EVERY - 1 - g.progress.runs % D.BOSS_EVERY)  # 數字是「這次不算」: 剩 1 = 下一次出城有頭目
	if g.progress.threat > 0:
		head += "\n威脅等級 %d：怪物血量 +%d%%，夜裡會混進%s" % [g.progress.threat, roundi(D.THREAT_HP * 100 * g.progress.threat), D.BOSS_MINION]
	gate_head.text = head
	gate_head.add_theme_color_override("font_color", UI.DUSK if boss else UI.INK)
	rest_notes()
	gate_note.text = gate_text()


# 城門每一排底下的說明: 平常寫「現在選的那個」
func rest_notes() -> void:
	notes["英雄"].text = D.HEROES[g.progress.hero].note
	notes["難度"].text = D.DIFFICULTIES[g.progress.difficulty].note
	var record := Meta.map_line(g.progress, g.progress.map)
	notes["地圖"].text = ROUTE_NOTE if g.route_on else D.MAPS[g.progress.map].note + ("\n" + record if record != "" else "")


# 選取框 (鍵盤、手把) 移到某個選項上: 那一排底下的說明先換成它的 (還沒開放的寫怎麼開放); 移開就換回現在選的。
# 原本這些只寫在滑鼠移上去的提示裡, 用鍵盤、手把的人選到不能按的選項, 按了沒反應也不知道為什麼
func explain(b: Button, row: String, about: String) -> void:
	b.focus_entered.connect(func() -> void: notes[row].text = about)
	b.focus_exited.connect(rest_notes)
	b.mouse_entered.connect(func() -> void: notes[row].text = about)  # 滑鼠點下去就買了, 移上去就要看得到是誰
	b.mouse_exited.connect(rest_notes)


# 城門最下面: 幾個人玩; 多人才列每個人的鍵 (只列這次有的人)
func gate_text() -> String:
	var t := "%d 人玩，按 F2 換人數" % g.players
	if g.players == 1:
		return t
	var k: Dictionary = g.keys
	var named := func(actions: Array) -> String: return " ".join(actions.map(func(a: String) -> String: return g.key_name(k[a])))
	t += "\n1P：%s 移動，%s 蓋塔\n2P：%s 移動，%s 蓋塔" % [named.call(["上", "左", "下", "右"]), named.call(g.BINDS.slice(4)), named.call(["2P上", "2P左", "2P下", "2P右"]), named.call(g.P2_BINDS.slice(4))]
	if g.players > 2:
		t += "\n3P、4P：手把，%s 蓋塔" % " ".join(g.Hud.pad_names(g))
	return t + "\n" + g.pad_text()


# 鐵匠鋪：每種要解鎖的武器一列
func fill_smith() -> void:
	var p := clear("smith")
	p.add_child(Kit.top("解鎖的武器，之後升級時就會出現", g.progress.bones))
	var list := Kit.grid(2)
	p.add_child(list)
	for w in D.UNLOCKS:
		var owned: bool = g.progress.unlocked.has(w)
		var cost := Meta.unlock_cost(g.progress, w)
		var body := goods(list, 540, w, w, D.WEAPONS[w], owned)
		buy_button(body[1], "已解鎖" if owned else "%d 獸骨" % cost, w, owned, cost, func() -> void:
			g.unlock(w)
			fill_smith()
			focus_row(p, w))
	link_rows(list, 2)
	button(p, "返回", back)


# D-018 提議中 收容所：救回的人各開放一項強化; 還沒救到的只顯示怎麼救
func fill_shelter() -> void:
	var p := clear("shelter")
	p.add_child(Kit.top("救回來的人會住在這裡，教你新本事", g.progress.bones))
	var homes := Kit.hbox()
	p.add_child(homes)
	for n in D.NPCS:
		var info: Dictionary = D.NPCS[n]
		var saved: bool = g.progress.rescued.has(n)
		var owned: bool = g.progress.perks.has(info.perk)
		var made := Kit.card(380, UI.BRONZE if owned else Kit.EDGE, Kit.CARD if saved else Kit.CARD_DIM)
		homes.add_child(made[0])
		var face := Kit.portrait(Sprites.pick(Sprites.PEOPLE, n), Vector2(72, 92), saved)
		face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		made[1].add_child(face)
		var col := Kit.vbox(4)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		made[1].add_child(col)
		col.add_child(Kit.text(n if saved else "？？？", UI.TEXT, UI.GOLD if saved else UI.DIM))
		if not saved:
			col.add_child(Kit.para(info.how, 250, UI.DIM))
			continue
		col.add_child(Kit.para("%s：%s" % [info.perk, info.perk_note], 250))
		var said := Kit.para("「%s」" % Talk.line(n, g.last_run, g.progress.runs), 250, UI.DIM)  # 救回來的人說一句話 (看上一局打得怎樣)
		said.size_flags_vertical = Control.SIZE_EXPAND_FILL
		col.add_child(said)
		buy_button(col, "已學會" if owned else "%d 獸骨" % info.cost, n, owned, info.cost, func() -> void:
			g.buy_perk(n)
			fill_shelter()
			focus_row(p, n))
	link_rows(homes, D.NPCS.size())
	# D-020 提議中: 救回的國民派去工作
	p.add_child(Kit.section("國民 %d 位，%d 位閒著" % [g.progress.citizens, Meta.idle(g.progress)]))
	var jobs := Kit.grid(2)
	p.add_child(jobs)
	for job in D.JOBS:
		var count: int = g.progress.jobs.get(job, 0)
		var made := Kit.card(575)
		jobs.add_child(made[0])
		made[1].add_child(Kit.portrait(Sprites.pick(Sprites.PEOPLE, job), Vector2(56, 72)))
		var col := Kit.vbox(4)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		made[1].add_child(col)
		var line := Kit.hbox(14)
		col.add_child(line)
		line.add_child(Kit.text(job, UI.TEXT, UI.GOLD))
		line.add_child(Kit.pips(count, D.JOB_MAX))
		col.add_child(Kit.para(D.JOBS[job], 230))
		for change in [-1, 1]:
			var b := small(made[1], "－" if change < 0 else "＋", func() -> void:
				g.assign_job(job, change)
				fill_shelter()
				focus_row(p, "%s%d" % [job, change]), 48)
			b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			b.set_meta("row", "%s%d" % [job, change])
			b.disabled = (Meta.idle(g.progress) <= 0 or count >= D.JOB_MAX) if change > 0 else count <= 0
	link_rows(jobs, 4)
	button(p, "返回", back)


# 城堡 (D-077 提議中): 主線走到哪、下一步, 重看打開過的故事。只有字和圖, 沒有獎勵
func fill_throne() -> void:
	var p := clear("throne")
	var lines := Story.king(g.progress, g.last_run)
	throne.say("國王", lines)
	var got := Meta.shards(g.progress)
	var head := text("國民 %d 位　王冠碎片 %d／%d" % [g.progress.citizens, got.size(), D.BOSSES.size()], UI.TEXT)
	head.add_theme_color_override("font_color", UI.BRIGHT)
	p.add_child(head)
	for step: Array in Story.steps(g.progress):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var mark := TextureRect.new()
		mark.texture = UI.CHECK_ON if step[1] else UI.CHECK_OFF
		mark.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		row.add_child(mark)
		var line := text(step[0], UI.TEXT)
		line.add_theme_color_override("font_color", UI.DIM if step[1] or step[0] == "？？？" else UI.INK)
		row.add_child(line)
		p.add_child(row)
	var goal := text("下一步：" + Story.next(g.progress), UI.TEXT)
	goal.add_theme_color_override("font_color", UI.GOLD)
	goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goal.custom_minimum_size.x = 440
	p.add_child(goal)
	var past := text("再聽一次", UI.SMALL)
	past.add_theme_color_override("font_color", UI.DIM)
	p.add_child(past)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	p.add_child(grid)
	small(grid, "開場", func() -> void: g.add_child(g.Opening.new()), 215)
	var ended := Meta.ended(g.progress)
	small(grid, "結局" if ended else "？？？", func() -> void: g.add_child(g.Ending.new(g.progress.rescued, g.progress.citizens)), 215).disabled = not ended
	for b: String in D.BOSSES + [D.LAST_BOSS]:
		var known: bool = got.has(b) or b == D.LAST_BOSS and ended
		small(grid, b if known else "？？？", func() -> void: throne.say(b, [Codex.LORE[b]]), 215).disabled = not known
	button(p, "返回", back).set_meta("first", true)


# 城門的一排選項按鈕: 選中的那顆維持按下去的樣子 (金框)
func option(row: HBoxContainer, id: String, chosen: bool, width: int, action: Callable) -> Button:
	var b := button(row, id, action)
	b.custom_minimum_size = Vector2(width, 44)
	b.set_meta("pick", id)
	b.toggle_mode = true
	b.button_pressed = chosen
	return b


static var faces := {}  # 英雄 -> 頭像


# 英雄的頭像: 戰場上那張圖的上半身放大 2 倍, 後面墊深色
static func portrait(h: String) -> Texture2D:
	if not Sprites.on or not Sprites.textures.has(Sprites.HEROES[h].sheet):
		return null
	if not faces.has(h):
		var all: Image = Sprites.textures[Sprites.HEROES[h].sheet].get_image()
		all.convert(Image.FORMAT_RGBA8)
		var body := all.get_region(Rect2i(Vector2i.ZERO, Sprites.HEROES[h].frame))
		var used := body.get_used_rect()
		var from := Vector2i(used.get_center().x - 13, maxi(0, used.position.y - 2))
		var out := Image.create(26, 26, false, Image.FORMAT_RGBA8)
		out.fill(Color("2b2433"))
		out.blend_rect(body, Rect2i(from, Vector2i(26, 26)), Vector2i.ZERO)
		out.resize(52, 52, Image.INTERPOLATE_NEAREST)
		faces[h] = ImageTexture.create_from_image(out)
	return faces[h]


# 清掉一排按鈕; 回傳選取框原本是不是在這一排 (是的話重建後要放回選中的那顆, 手把才不會跳走)
func empty(row: HBoxContainer) -> bool:
	var held := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	var mine := held != null and row.is_ancestor_of(held)
	for c in row.get_children():
		row.remove_child(c)
		c.queue_free()
	return mine


# 城門的選英雄：選中的亮起來，沒解鎖的顯示價格
func fill_heroes() -> void:
	var refocus := empty(hero_row)
	for h in D.HEROES:
		var has := Meta.has_hero(g.progress, h)
		var b := option(hero_row, h, g.progress.hero == h, 200, func() -> void:
			g.choose_hero(h)
			fill_gate_note()
			fill_heroes())
		Kit.tile(b, Vector2(270, 120), func(c: Button, r: Rect2) -> void:
			var img := Sprites.pick(Sprites.HEROES, h)
			c.draw_rect(r, UI.WELL)
			c.draw_rect(Rect2(r.position.x, r.end.y - 18, r.size.x, 18), Color(0.17, 0.13, 0.2))
			var at := r.get_center() + (Vector2.ZERO if has else Vector2(-56, 0))
			if img.is_empty():
				UI.icon(c, h, at - Vector2(24, 24), 48)
			else:
				Sprites.put(c, img, at - Vector2(0, 2), false, Color.WHITE if has else Color(0.45, 0.42, 0.5), false, 4)
			if not has:  # 價格寫在圖旁邊
				Kit.glyph(c, "鎖", r.get_center() + Vector2(48, -18), Color("a99fb3"), 3.0)
				Kit.draw_amount(c, "獸骨", D.HEROES[h].cost, r.get_center() + Vector2(48, 18), Kit.RED if c.disabled else UI.BRIGHT))
		b.tooltip_text = D.HEROES[h].note
		b.disabled = not has and g.progress.bones < D.HEROES[h].cost
		explain(b, "英雄", D.HEROES[h].note if has else "%s：%s\n要 %d 獸骨解鎖（現在有 %d）%s" % [h, D.HEROES[h].note, D.HEROES[h].cost, g.progress.bones, "" if b.disabled else "，按確定就解鎖"])
		if refocus and g.progress.hero == h:
			b.grab_focus()


# 城門的選地圖：黑潮沼澤要先過關一次
func fill_map() -> void:
	var refocus := empty(map_row)
	for m in D.MAPS:
		var open := Meta.has_map(g.progress, m)
		var b := option(map_row, m, g.progress.map == m and not g.route_on, 228, func() -> void:
			g.choose_map(m)
			fill_gate_note()
			fill_map())
		Kit.tile(b, Vector2(270, 116), func(c: Button, r: Rect2) -> void:
			c.draw_texture_rect(Kit.MAPS[m], r, false, Color.WHITE if open else Color(0.3, 0.28, 0.36))
			if not open:
				Kit.locked(c, r))
		b.disabled = not open
		b.tooltip_text = D.MAPS[m].note
		explain(b, "地圖", D.MAPS[m].note if open else "%s：%s\n過關一次，或打倒一隻頭目後開放" % [m, D.MAPS[m].note])
		if refocus and g.progress.map == m and not g.route_on:
			b.grab_focus()
	var can := Meta.has_route(g.progress)  # D-050 提議中: 第四個選項, 不是一張地圖而是一路選
	var r := option(map_row, "遠征路線", g.route_on, 228, func() -> void:
		g.choose_route()
		fill_gate_note()
		fill_map())
	Kit.tile(r, Vector2(270, 116), func(c: Button, box: Rect2) -> void:
		c.draw_rect(box, Color("2a2230"))
		var stops := ["採集地", "森林", "山谷", "獵場"]
		for i in stops.size():  # 一站一站的小路, 一高一低
			var at := box.position + Vector2(box.size.x * (i + 0.5) / stops.size(), box.size.y * (0.62 if i % 2 == 0 else 0.42))
			if i > 0:
				var from := box.position + Vector2(box.size.x * (i - 0.5) / stops.size(), box.size.y * (0.42 if i % 2 == 0 else 0.62))
				for k in range(1, 6):
					c.draw_rect(Rect2((from.lerp(at, k / 6.0) / 2.0).round() * 2.0 + Vector2(0, 16), Vector2(4, 4)), UI.GOLD if can else UI.LINE)
			Sprites.put(c, Sprites.pick(Sprites.ROUTE, stops[i]), at, false, Color.WHITE if can else Color(0.3, 0.28, 0.36), false, 3)
		if not can:
			Kit.locked(c, box))
	r.disabled = not can
	r.tooltip_text = ROUTE_NOTE
	explain(r, "地圖", ROUTE_NOTE if can else "遠征路線：" + ROUTE_NOTE + "\n過關一次，或打倒一隻頭目後開放")
	if refocus and g.route_on:
		r.grab_focus()


# 城門的選難度：困難要先過關一次, 惡夢要先在困難過關
func fill_difficulty() -> void:
	var refocus := empty(diff_row)
	for d in D.DIFFICULTIES:
		var open := Meta.has_difficulty(g.progress, d)
		var after: String = D.DIFFICULTIES[d].after
		var b := option(diff_row, d, g.progress.difficulty == d, 148, func() -> void:
			g.choose_difficulty(d)
			fill_gate_note()
			fill_difficulty())
		var rank := D.DIFFICULTIES.keys().find(d) + 1
		Kit.tile(b, Vector2(176, 66), func(c: Button, r: Rect2) -> void:  # 越難亮越多格
			var most := D.DIFFICULTIES.size()
			Kit.draw_pips(c, Vector2(r.get_center().x - most * 9 + 2, r.position.y + 2), rank, most, Color("d9574a") if open else Color("4d4751"))
			if not open:
				Kit.glyph(c, "鎖", Vector2(c.size.x - 24, c.size.y - 24), Color("a99fb3")))
		b.disabled = not open
		b.tooltip_text = D.DIFFICULTIES[d].note if open else ("任何難度過關一次後開放" if after == "任一" else "在%s過關後開放" % after)
		explain(b, "難度", D.DIFFICULTIES[d].note if open else "%s：%s\n%s" % [d, D.DIFFICULTIES[d].note, b.tooltip_text])
		if refocus and g.progress.difficulty == d:
			b.grab_focus()
	var open_endless: bool = Meta.has_endless(g.progress)
	var on: bool = g.progress.get("endless", false) == true
	var e := option(diff_row, "無盡", on and open_endless, 120, func() -> void:
		g.toggle_endless()
		fill_gate_note()
		fill_difficulty())
	Kit.tile(e, Vector2(176, 66), func(c: Button, r: Rect2) -> void:
		var shade: Color = UI.NIGHT if open_endless else Color("4d4751")
		c.draw_rect(Rect2(r.get_center().x - 43, r.position.y + 6, 86, 2), shade)  # 一條沒有盡頭的線
		if not open_endless:
			Kit.glyph(c, "鎖", Vector2(c.size.x - 24, c.size.y - 24), Color("a99fb3")))
	e.disabled = not open_endless
	e.tooltip_text = "撐過第 %d 晚也不結束，一直打到戰車被攻破" % D.NIGHTS_TO_WIN if open_endless else "任何難度過關一次後開放"
	explain(e, "難度", e.tooltip_text if open_endless else "無盡：" + e.tooltip_text)
