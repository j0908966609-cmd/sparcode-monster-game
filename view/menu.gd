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
var bones := Label.new()
var rows := VBoxContainer.new()
var gate_head: Label  # 城門最上面: 獸骨、這次有沒有頭目、威脅等級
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
var pause_note: Label  # 暫停頁: 戰鬥中不顯示的數字 (擊殺、木頭、石頭、難度)
var quit: Button
var pause_build := VBoxContainer.new()  # 暫停頁: 身上的武器、被動, 每把武器還差什麼才能進化
var pause_buttons := GridContainer.new()  # 暫停頁的按鈕: 平常一排直的; 3、4 人時配置佔掉很多高度, 改成兩欄才不會超出畫面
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
	"手把給誰：1 人時直接控制英雄；2 人時給 2P（方向鍵也能用）；3、4 人時先給 3P、4P。",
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
	button(main, "回到城鎮", back)
	button(main, "圖鑑", show_page.bind("codex"))
	button(main, "成就", show_page.bind("achieve"))
	button(main, "戰績", show_page.bind("records"))
	button(main, "說明", show_page.bind("help"))
	button(main, "操作和按鍵", show_page.bind("controls"))
	button(main, "設定", show_page.bind("settings"))
	if not OS.has_feature("web"):
		button(main, "離開遊戲", g.get_tree().quit)

	var shop := page("shop", "酒館")
	bones.add_theme_font_size_override("font_size", UI.TEXT)
	bones.add_theme_color_override("font_color", UI.BRIGHT)
	shop.add_child(bones)
	rows.add_theme_constant_override("separation", 6)
	shop.add_child(rows)
	button(shop, "返回", back)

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
	help.add_child(grid)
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
	controls.add_child(table)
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
	gate_head = text("", UI.SMALL)
	gate.add_child(gate_head)
	for part: Array in [["英雄", hero_row], ["難度", diff_row], ["地圖", map_row]]:
		var group := VBoxContainer.new()  # 一排按鈕和它底下的說明靠在一起
		group.add_theme_constant_override("separation", 3)
		gate.add_child(group)
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 12)
		var name := text(part[0], UI.TEXT)
		name.add_theme_color_override("font_color", UI.GOLD)
		name.custom_minimum_size.x = 48
		line.add_child(name)
		part[1].add_theme_constant_override("separation", 8)
		line.add_child(part[1])
		group.add_child(line)
		var note := text("", UI.SMALL)
		note.add_theme_color_override("font_color", UI.DIM)
		note.custom_minimum_size.y = 2.0 * UI.font().get_height(UI.SMALL)  # 說明一行變兩行時, 視窗不要跟著跳
		group.add_child(indent(note, 60))
		notes[part[0]] = note
	gate_note = text("", UI.SMALL)
	gate_note.add_theme_color_override("font_color", UI.DIM)
	gate.add_child(gate_note)
	var go := HBoxContainer.new()
	go.alignment = BoxContainer.ALIGNMENT_CENTER
	go.add_theme_constant_override("separation", 12)
	gate.add_child(go)
	button(go, "留在城裡", back)
	var out := button(go, "出城", g.start_run)
	UI.primary(out)
	out.set_meta("first", true)

	var pause := page("pause", "暫停")
	pause_note = text("", UI.SMALL)
	pause_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_note.add_theme_color_override("font_color", UI.DIM)
	pause.add_child(pause_note)
	pause_build.add_theme_constant_override("separation", 4)
	pause.add_child(pause_build)
	pause_buttons.add_theme_constant_override("h_separation", 12)
	pause_buttons.add_theme_constant_override("v_separation", 10)
	pause_buttons.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pause.add_child(pause_buttons)
	UI.primary(button(pause_buttons, "繼續", g.resume_run))
	button(pause_buttons, "操作和按鍵", show_page.bind("controls"))
	button(pause_buttons, "設定", show_page.bind("settings"))
	button(pause_buttons, "說明", show_page.bind("help"))
	button(pause_buttons, "圖鑑", show_page.bind("codex"))
	quit = button(pause_buttons, "放棄這局，回城鎮", g.quit_run)

	var settings := page("settings", "設定")
	for pair: Array in [["音效", "sfx"], ["音樂", "music"], ["畫面震動、打擊停頓", "shake"]]:  # 震動拉到 0 也不會打擊停頓
		var volume_row := HBoxContainer.new()
		volume_row.add_child(text(pair[0], UI.TEXT))
		var volume := HSlider.new()
		volume.min_value = 0
		volume.max_value = 100
		volume.step = 5
		volume.value = g.settings[pair[1]]
		volume.custom_minimum_size = Vector2(240, 30)
		volume.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END  # 三條一樣長、靠右對齊
		volume.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		volume.value_changed.connect(func(v: float) -> void:
			g.settings[pair[1]] = int(v)
			g.apply_settings()  # 拖動中只改音量, 不存檔 (網頁版每次存檔都要同步)
			if pair[1] == "sfx":
				g.play("pick"))  # 調音效時響一聲, 聽得出現在多大聲
		volume.drag_ended.connect(func(changed: bool) -> void:
			if changed:
				g.save_progress())
		volume.focus_exited.connect(g.save_progress)  # 用鍵盤、手把調不會有 drag_ended: 移開就存 (不然沒按返回就關遊戲, 調的音量不見)
		volume_row.add_child(volume)
		settings.add_child(volume_row)
	if not OS.has_feature("web"):
		var full := CheckButton.new()
		full.text = "全螢幕"
		full.add_theme_font_size_override("font_size", UI.TEXT)
		full.button_pressed = g.settings.fullscreen
		full.set_meta("fullscreen", true)
		full.toggled.connect(func(on: bool) -> void:
			g.settings.fullscreen = on
			g.apply_settings()
			g.save_progress())
		settings.add_child(full)
	var art := CheckButton.new()  # 關掉就回到全部用色塊畫 (view/sprites.gd 的對照表不查)
	art.text = "素材圖"
	art.add_theme_font_size_override("font_size", UI.TEXT)
	art.button_pressed = g.settings.sprites
	art.toggled.connect(func(on: bool) -> void:
		g.settings.sprites = on
		g.save_progress())
	settings.add_child(art)
	for pair: Array in [["2.5D 光影", "view3d"], ["傷害數字", "numbers"], ["減少閃光", "calm"]]:
		var toggle := CheckButton.new()
		toggle.text = pair[0]
		toggle.add_theme_font_size_override("font_size", UI.TEXT)
		toggle.button_pressed = g.settings[pair[1]]
		toggle.toggled.connect(func(on: bool) -> void:
			g.settings[pair[1]] = on
			g.save_progress())
		settings.add_child(toggle)
	var english := CheckButton.new()  # 語言: 開了就是英文版 (view/lang.gd)
	english.text = "English"
	english.add_theme_font_size_override("font_size", UI.TEXT)
	english.button_pressed = g.settings.english
	english.toggled.connect(func(on: bool) -> void:
		g.settings.english = on
		g.apply_settings()
		g.save_progress())
	settings.add_child(english)
	button(settings, "改按鍵", show_page.bind("keys"))
	button(settings, "再看一次開場", func() -> void: g.add_child(g.Opening.new()))
	var again := button(settings, "重置新手提示", func() -> void: pass)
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
	button(key_page, "全部改回預設", func() -> void:
		g.keys = g.DEFAULT_KEYS.duplicate()
		g.pad_keys = g.Pad.DEFAULT_KEYS.duplicate()
		g.save_progress()
		fill_keys())
	button(key_page, "返回", back)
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


# 一頁 = 標題、一條細線、內容
func page(id: String, title: String) -> VBoxContainer:
	var p := VBoxContainer.new()
	p.add_theme_constant_override("separation", 10)
	var t := text(title, UI.HEAD)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", UI.GOLD)
	p.add_child(t)
	var rule := ColorRect.new()
	rule.color = UI.BRONZE
	rule.custom_minimum_size = Vector2(0, 1)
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


# 左邊空一段再放 node (對齊上一排按鈕)
func indent(node: Control, px: int) -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", px)
	m.add_child(node)
	return m


# 小圖示 (武器、被動、塔), 可以放進選單的任何一排
func icon(id: String, px: int, gold := false) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(px, px)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.draw.connect(func() -> void: UI.icon(c, id, Vector2.ZERO, px, UI.BRIGHT if gold else UI.LINE, gold))
	return c


# 清單的一排: 幾段固定寬度的字, 最後由呼叫的人接按鈕。cols: [[字, 寬度, 顏色], ...]
func line_of(cols: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	for col: Array in cols:
		var l := text(col[0], UI.TEXT)
		l.custom_minimum_size.x = col[1]
		l.add_theme_color_override("font_color", col[2])
		row.add_child(l)
	row.get_child(-1).size_flags_horizontal = Control.SIZE_EXPAND_FILL  # 右邊的按鈕才會排成一直線
	return row


# 清單每一排右邊的小按鈕 (價格、已解鎖…)
func small(row: Control, label: String, action: Callable, width := 130) -> Button:
	var b := button(row, label, action)
	b.custom_minimum_size = Vector2(width, 40)
	b.add_theme_font_size_override("font_size", UI.TEXT)
	return b


func show_page(id: String) -> void:
	if id in SUB_PAGES and id != current and not returning:
		var held := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
		came_from[id] = [current, held if held is Button and pages[current].is_ancestor_of(held) else null]
	current = id
	for key in pages:
		pages[key].visible = key == id
	box_style.border_color = UI.BRONZE
	veil.color = Color(0.03, 0.02, 0.06, 0.55)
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
		pause_note.text = "擊殺 %d　　木頭 %d　　石頭 %d　　難度 %s" % [g.sim.kills, g.sim.wood, g.sim.stone, g.sim.difficulty]
		fill_build()
		pause_buttons.columns = 2 if g.sim.party() >= 3 else 1  # 4 人時直排會到 823 高, 最下面的「放棄這局」被切掉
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
	bones.text = "獸骨 %d" % g.progress.bones
	for c in rows.get_children():
		rows.remove_child(c)
		c.queue_free()
	for id in D.META:
		var lv: int = g.progress.lv.get(id, 0)
		var maxed: bool = lv >= D.META[id].max
		var row := line_of([[id, 56, UI.GOLD], ["%d/%d" % [lv, D.META[id].max], 48, UI.BRIGHT if maxed else UI.INK], [D.META[id].note, 290, UI.INK]])
		row.add_child(icon(id, 32))
		row.move_child(row.get_child(-1), 0)  # 圖示放在最前面
		var b := small(row, "已滿級" if maxed else bone_price(Meta.cost(g.progress, id)), func() -> void:
			g.buy(id)
			refresh()
			focus_row(rows, id), PRICE_WIDE)
		b.set_meta("row", id)
		b.disabled = maxed or g.progress.bones < Meta.cost(g.progress, id)
		rows.add_child(row)


const PRICE_WIDE := 190  # 「還差 120 獸骨」要這麼寬


# 價格鈕上的字: 買得起寫價格, 買不起寫還差多少
func bone_price(cost: int) -> String:
	var short: int = cost - g.progress.bones
	return "還差 %d 獸骨" % short if short > 0 else "%d 獸骨" % cost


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
	var list: Array = g.progress.get("records", [])
	if list.is_empty():
		p.add_child(text("還沒有戰績。出城打一局吧！", UI.TEXT))
	for i in list.size():
		var r: Dictionary = list[i]
		var line := text("%d. %s　%s　%s（%s）　%d 人　擊殺 %d　等級 %d　%s" % [i + 1, "過關" if r.won else "撐過 %d 天" % r.days, r.hero, r.map, r.difficulty, r.party, r.kills, r.level, r.date], UI.SMALL)  # 一局一行: 十行才放得下
		line.add_theme_color_override("font_color", UI.BRIGHT if r.won else UI.INK)
		p.add_child(line)
	button(p, "返回", back)


func fill_achieve() -> void:
	var p := clear("achieve")
	var have: Array = g.progress.get("achieved", [])
	var head := text("拿到 %d／%d" % [have.size(), Achieve.LIST.size()], UI.SMALL)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_theme_color_override("font_color", UI.DIM)
	p.add_child(head)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for row: Array in Achieve.LIST:
		var got := have.has(row[0])
		var line := text(("✔ " if got else "　 ") + "%s：%s" % [row[1], row[2]], UI.SMALL)
		line.add_theme_color_override("font_color", UI.BRIGHT if got else UI.DIM)
		grid.add_child(line)
	p.add_child(grid)
	button(p, "返回", back)


func fill_codex() -> void:
	var p := clear("codex")
	var book: Dictionary = g.progress.get("codex", {})
	var tally := Codex.count(book)
	var head := text("收集了 %d／%d" % tally + ("　　這局拿到的，打完這局才會記進來" if g.started else ""), UI.SMALL)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_theme_color_override("font_color", UI.DIM)
	p.add_child(head)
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
	p.add_child(detail)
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
	deck.add_theme_constant_override("h_separation", 14)
	deck.add_theme_constant_override("v_separation", 10)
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
	var have := text("車上有 木頭 %d、石頭 %d（沒用完的會帶回王城）" % [sim.wood, sim.stone], UI.TEXT)
	have.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(have)
	var deck := HBoxContainer.new()
	deck.alignment = BoxContainer.ALIGNMENT_CENTER
	deck.add_theme_constant_override("separation", 14)
	for i in sim.shelf.size():
		var id := sim.shelf[i]
		var part: Dictionary = D.PARTS[id]
		var short := Parts.block(sim, id)
		var info := {"key": str(i + 1), "icon": part.icon, "title": id, "tag": price(part.cost), "new": short == "", "body": part.note, "notes": [], "gold": false}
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


static func price(cost: Array) -> String:
	return "木 %d、石 %d" % cost if cost[1] > 0 else "木 %d" % cost[0]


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
# 結算頁的一欄: 標題、一條線, 內容往下排
func half(row: Control, title: String, width: int) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UI.flat(Color("17131f"), UI.LINE, 18.0))
	panel.custom_minimum_size.x = width
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 5)
	var head := text(title, UI.TEXT)
	head.add_theme_color_override("font_color", UI.GOLD)
	col.add_child(head)
	col.add_child(gap_line())
	panel.add_child(col)
	row.add_child(panel)
	return col


func gap_line() -> ColorRect:
	var line := ColorRect.new()
	line.color = UI.LINE
	line.custom_minimum_size.y = 2
	return line


func wrapped(s: String, color: Color, width: int) -> Label:
	var l := text(s, UI.SMALL)
	l.custom_minimum_size.x = width  # 沒有給寬度, 第一次排版會當成一個字一行, 整頁變超高
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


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

	# 左欄「這局表現」、右欄「帶回什麼」
	var both := HBoxContainer.new()
	both.alignment = BoxContainer.ALIGNMENT_CENTER
	both.add_theme_constant_override("separation", 20)
	p.add_child(both)
	var fight := half(both, "這局表現", 480)
	var home_side := half(both, "帶回什麼", 470)

	# 三個大數字
	var stats := HBoxContainer.new()
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	stats.add_theme_constant_override("separation", 12)
	for part: Array in [[str(days) if sim.endless else "%d / %d" % [days, D.NIGHTS_TO_WIN], "撐過幾天"], [str(sim.kills), "擊殺"], ["Lv %d" % sim.level, "英雄等級"]]:
		var cell := PanelContainer.new()
		cell.add_theme_stylebox_override("panel", UI.flat(Color("1d1826"), UI.LINE, 12.0))
		cell.custom_minimum_size.x = 146
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 0)
		var big := text(part[0], UI.HEAD)
		big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		big.add_theme_color_override("font_color", tone if part[1] == "撐過幾天" else UI.INK)
		col.add_child(big)
		var cap := text(part[1], UI.SMALL)
		cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cap.add_theme_color_override("font_color", UI.DIM)
		col.add_child(cap)
		if part[1] in g.last_best:  # 這局破了以前的個人紀錄
			cell.add_theme_stylebox_override("panel", UI.flat(Color("1d1826"), UI.GOLD, 12.0))
			var mark := text("新紀錄", UI.SMALL)
			mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			mark.add_theme_color_override("font_color", UI.GOLD)
			col.add_child(mark)
		cell.add_child(col)
		stats.add_child(cell)
	fight.add_child(stats)

	# 這局用了什麼, 每把武器、每座塔底下是這局打出的傷害 (打最多的那個標金色)
	var best := 0.0
	for v: float in sim.dealt.values():
		best = maxf(best, v)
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
		var tag := "%dP " % (who + 1) if sim.party() > 1 else ""
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 18)
		row.add_child(strip(tag + "武器", gear))
		if not skills.is_empty():
			row.add_child(strip("被動", skills))
		fight.add_child(row)
		sim.swap(who)
	var built: Array = []
	var counted := {}  # 同一種塔蓋了好幾座: 傷害只寫在第一座底下 (記的是那一種塔的總和)
	for t in sim.towers:
		var top: bool = t.lv >= D.TOWER_MAX_LV
		var hurt: float = sim.dealt.get(Sim.dealt_key(-1, t.kind), 0.0)
		var shown := "" if t.kind == "修補塔" or counted.has(t.kind) else short_num(hurt)
		counted[t.kind] = true
		built.append([t.kind, "★" if top else str(t.lv), top, shown, shown != "" and best > 0.0 and hurt >= best])
	if built.is_empty():
		var none := text("這局沒有蓋塔", UI.SMALL)
		none.add_theme_color_override("font_color", UI.DIM)
		fight.add_child(none)
	else:
		fight.add_child(strip("車上的塔", built))

	# 右欄: 獸骨和怎麼算的 (一行一項, 數字靠右), 再來是這局還帶回什麼
	var lines := bone_lines(sim, int(g.progress.jobs.get("農夫", 0)))
	var got := text("獲得獸骨 +%d" % maxi(g.last_reward, 0), UI.TEXT)
	got.add_theme_color_override("font_color", UI.BRIGHT)
	home_side.add_child(got)
	for line: Array in lines.slice(0, lines.size() - 1) + [["共有", str(g.progress.bones)]]:
		var item := HBoxContainer.new()
		var what := text(line[0], UI.SMALL)
		what.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item.add_child(what)
		item.add_child(text(line[1], UI.SMALL))
		for part: Label in item.get_children():
			part.add_theme_color_override("font_color", UI.INK if line[0] == "共有" else UI.DIM)
		home_side.add_child(item)
	var more := PackedStringArray()  # 一行一件事
	if g.last_shard > 0:
		more.append("拿回一塊王冠碎片（%d／%d）" % [g.last_shard, D.BOSSES.size()])
	var saved := PackedStringArray(sim.rescued)  # D-018、D-020 提議中: 救回的人和國民
	if sim.citizens > 0:
		saved.append("國民 %d 位" % sim.citizens)
	if not saved.is_empty():
		more.append("救回" + "、".join(saved))
	if g.last_haul[0] + g.last_haul[1] > 0:
		more.append("帶回木頭 %d、石頭 %d" % [g.last_haul[0], g.last_haul[1]])
	if g.last_threat:
		more.append("威脅等級升到 %d：怪變強，夜裡多了%s" % [g.progress.threat, D.BOSS_MINION])
	if not more.is_empty():
		home_side.add_child(gap_line())
		home_side.add_child(wrapped("\n".join(more), UI.INK, 430))
	var found := PackedStringArray()
	if g.last_map != "":  # 這張地圖、這個難度的新成績
		found.append(g.last_map)
	if not g.last_achieved.is_empty():
		found.append("新成就：" + "、".join(PackedStringArray(g.last_achieved)))
	if g.last_rank > 0:
		found.append("戰績第 %d 名" % g.last_rank)
	if found_line(g.last_found) != "":
		found.append(found_line(g.last_found))
	if not found.is_empty():
		home_side.add_child(gap_line())
		home_side.add_child(wrapped("\n".join(found), UI.BRIGHT, 430))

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
	veil.color = Color(0.12, 0.09, 0.0, 0.62) if won else Color(0.30, 0.0, 0.03, 0.78)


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
				pause_build.add_child(row)
			var skills: Array = []
			for s in sim.passives:
				skills.append([s, str(sim.passives[s]), false])
			if not skills.is_empty():
				pause_build.add_child(strip("被動", skills))
			pause_build.add_child(stat_flow(stat_parts(sim)))
		else:
			var gear: Array = []
			var ready := PackedStringArray()
			for cell: String in Weapons.cells(sim):
				var w := cell.get_slice("＋", 0)
				gear.append([cell, "★" if sim.evolved.has(w) else str(sim.weapons[w]), sim.evolved.has(w)])
				if Weapons.can_evolve(sim, w):
					ready.append("〈%s〉" % w)
			for s in sim.passives:
				gear.append([s, str(sim.passives[s]), false])
			pause_build.add_child(strip("%dP" % (who + 1), gear))
			var parts := stat_parts(sim, false)  # 塔是大家共用的, 不用每人寫一次
			parts[0] = "%dP %s" % [who + 1, parts[0]]
			if sim.party() <= 2:
				pause_build.add_child(stat_flow(parts))
			else:  # 3、4 人: 每人只佔一行, 太長的尾巴用「…」收掉, 暫停頁才不會超出畫面
				var row := text("・".join(parts), UI.SMALL)
				row.add_theme_color_override("font_color", UI.DIM)
				row.autowrap_mode = TextServer.AUTOWRAP_OFF
				row.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				pause_build.add_child(row)
			if not ready.is_empty():
				var note := text("%dP：%s開寶箱就進化" % [who + 1, "、".join(ready)], UI.SMALL)
				note.add_theme_color_override("font_color", UI.GOLD)
				pause_build.add_child(note)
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
	row.add_theme_constant_override("separation", 10)
	var c := Control.new()
	c.custom_minimum_size = Vector2(32, 32)
	c.draw.connect(func() -> void:
		UI.icon(c, w, Vector2.ZERO, 32, UI.BRIGHT if evolved else UI.LINE, evolved))
	row.add_child(c)
	var label := text("%s　Lv %d" % [w, lv] if not evolved else "%s　★" % (Weapons.fuse_name(w) if "＋" in w else w), UI.SMALL)
	label.custom_minimum_size.x = 110
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	var why := text(line, UI.SMALL)
	why.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	why.add_theme_color_override("font_color", UI.GOLD if gold else UI.DIM)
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
	var head := "獸骨 %d　　" % g.progress.bones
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
	var head := text("獸骨 %d" % g.progress.bones, UI.TEXT)
	head.add_theme_color_override("font_color", UI.BRIGHT)
	p.add_child(head)
	for w in D.UNLOCKS:
		var owned: bool = g.progress.unlocked.has(w)
		var row := line_of([[w, 100, UI.GOLD], [D.WEAPONS[w], 500, UI.INK]])
		row.add_child(icon(w, 40))
		row.move_child(row.get_child(row.get_child_count() - 1), 0)
		var b := small(row, "已解鎖" if owned else bone_price(Meta.unlock_cost(g.progress, w)), func() -> void:
			g.unlock(w)
			fill_smith()
			focus_row(p, w), PRICE_WIDE)
		b.set_meta("row", w)
		b.disabled = owned or g.progress.bones < Meta.unlock_cost(g.progress, w)
		p.add_child(row)
	button(p, "返回", back)


# D-018 提議中 收容所：救回的人各開放一項強化; 還沒救到的只顯示怎麼救
func fill_shelter() -> void:
	var p := clear("shelter")
	var head := text("獸骨 %d" % g.progress.bones, UI.TEXT)
	head.add_theme_color_override("font_color", UI.BRIGHT)
	p.add_child(head)
	for n in D.NPCS:
		var info: Dictionary = D.NPCS[n]
		var saved: bool = g.progress.rescued.has(n)
		var row := line_of([[n, 56, UI.GOLD], ["%s：%s" % [info.perk, info.perk_note], 480, UI.INK]] if saved else [["？？？", 56, UI.DIM], [info.how, 480, UI.DIM]])
		if saved:
			var owned: bool = g.progress.perks.has(info.perk)
			var b := small(row, "已學會" if owned else bone_price(info.cost), func() -> void:
				g.buy_perk(n)
				fill_shelter()
				focus_row(p, n), PRICE_WIDE)
			b.set_meta("row", n)
			b.disabled = owned or g.progress.bones < info.cost
		p.add_child(row)
		if saved:  # 救回來的人說一句話 (看上一局打得怎樣)
			var said := text("「%s」" % Talk.line(n, g.last_run, g.progress.runs), UI.SMALL)
			said.add_theme_color_override("font_color", UI.DIM)
			p.add_child(said)
	# D-020 提議中: 救回的國民派去工作
	var folk := text("國民 %d 位，%d 位閒著" % [g.progress.citizens, Meta.idle(g.progress)], UI.TEXT)
	folk.add_theme_color_override("font_color", UI.BRIGHT)
	p.add_child(folk)
	for job in D.JOBS:
		var row := line_of([[job, 64, UI.GOLD], ["%d/%d" % [g.progress.jobs.get(job, 0), D.JOB_MAX], 48, UI.INK], [D.JOBS[job], 300, UI.INK]])
		for change in [-1, 1]:
			var b := small(row, "－" if change < 0 else "＋", func() -> void:
				g.assign_job(job, change)
				fill_shelter()
				focus_row(p, "%s%d" % [job, change]), 60)
			b.set_meta("row", "%s%d" % [job, change])
			b.disabled = (Meta.idle(g.progress) <= 0 or g.progress.jobs.get(job, 0) >= D.JOB_MAX) if change > 0 else g.progress.jobs.get(job, 0) <= 0
		p.add_child(row)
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
# id: 選的是什麼; 還沒開放的 (locked) 只畫一把鎖和條件, 名字和說明在選取框移過去時寫在下面。pic: 開放的左邊放的圖
func option(row: HBoxContainer, id: String, chosen: bool, width: int, action: Callable, locked := "", pic: Texture2D = null) -> Button:
	var b := button(row, id if locked == "" else locked, action)
	b.custom_minimum_size = Vector2(width, 44)
	b.set_meta("pick", id)
	b.icon = pic if locked == "" else UI.lock()
	b.add_theme_constant_override("h_separation", 10)
	b.add_theme_color_override("icon_disabled_color", Color(0.75, 0.75, 0.8))
	var long := pic != null and UI.font().get_string_size(TranslationServer.translate(id), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.TEXT).x > width - pic.get_width() - 44  # 英文的地圖名字比較長
	if locked != "" or long:
		b.add_theme_font_size_override("font_size", UI.SMALL)
	if locked != "":
		b.add_theme_color_override("font_disabled_color", UI.DIM)
	b.toggle_mode = true
	b.button_pressed = chosen
	return b


const BOSS_OPENS := "過關一次，或打倒\n一隻頭目後開放"  # 地圖和遠征路線的條件 (D-074), 寫成兩行才放得進按鈕
const THUMBS := {"王國平原": preload("res://assets/ui/thumb_plains.png"), "黑潮沼澤": preload("res://assets/ui/thumb_swamp.png"), "灰燼荒原": preload("res://assets/ui/thumb_ash.png"), "遠征路線": preload("res://assets/ui/thumb_route.png")}  # assets/ui/make_thumbs.py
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
		var b := option(hero_row, h, g.progress.hero == h, 208, func() -> void:
			g.choose_hero(h)
			fill_gate_note()
			fill_heroes(), "" if has else "%s\n%d 獸骨" % [TranslationServer.translate(h), D.HEROES[h].cost], portrait(h))
		b.custom_minimum_size.y = 72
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
		var b := option(map_row, m, g.progress.map == m and not g.route_on, 244, func() -> void:
			g.choose_map(m)
			fill_gate_note()
			fill_map(), "" if open else BOSS_OPENS, THUMBS[m])
		b.custom_minimum_size.y = 92
		b.disabled = not open
		b.tooltip_text = D.MAPS[m].note
		explain(b, "地圖", D.MAPS[m].note if open else "%s：%s\n過關一次，或打倒一隻頭目後開放" % [m, D.MAPS[m].note])
		if refocus and g.progress.map == m and not g.route_on:
			b.grab_focus()
	var can := Meta.has_route(g.progress)  # D-050 提議中: 第四個選項, 不是一張地圖而是一路選
	var r := option(map_row, "遠征路線", g.route_on, 244, func() -> void:
		g.choose_route()
		fill_gate_note()
		fill_map(), "" if can else BOSS_OPENS, THUMBS["遠征路線"])
	r.custom_minimum_size.y = 92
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
		var b := option(diff_row, d, g.progress.difficulty == d, 160, func() -> void:
			g.choose_difficulty(d)
			fill_gate_note()
			fill_difficulty(), "" if open else "過關後開放" if after == "任一" else "%s過關後開放" % after)
		b.disabled = not open
		b.tooltip_text = D.DIFFICULTIES[d].note if open else ("任何難度過關一次後開放" if after == "任一" else "在%s過關後開放" % after)
		explain(b, "難度", D.DIFFICULTIES[d].note if open else "%s：%s\n%s" % [d, D.DIFFICULTIES[d].note, b.tooltip_text])
		if refocus and g.progress.difficulty == d:
			b.grab_focus()
	var open_endless: bool = Meta.has_endless(g.progress)
	var on: bool = g.progress.get("endless", false) == true
	var e := option(diff_row, "無盡", on and open_endless, 160, func() -> void:
		g.toggle_endless()
		fill_gate_note()
		fill_difficulty(), "" if open_endless else "過關後開放")
	e.disabled = not open_endless
	e.tooltip_text = "撐過第 %d 晚也不結束，一直打到戰車被攻破" % D.NIGHTS_TO_WIN if open_endless else "任何難度過關一次後開放"
	explain(e, "難度", e.tooltip_text if open_endless else "無盡：" + e.tooltip_text)
