extends CanvasLayer
# 所有選單：城鎮的 Esc 選單、城門、酒館、說明、設定、暫停、升級三選一、結算。按鈕呼叫 game.gd

const D := preload("res://data.gd")
const Resonance := preload("res://logic/resonance.gd")
const Meta := preload("res://logic/meta.gd")

var g: Node  # game.gd
var pages := {}
var current := "main"
var stack := VBoxContainer.new()
var bones := Label.new()
var rows := VBoxContainer.new()
var gate_note: Label
var hero_row := HBoxContainer.new()  # 城門的選英雄按鈕
var diff_row := HBoxContainer.new()  # 城門的選難度按鈕
var map_row := HBoxContainer.new()  # 城門的選地圖按鈕
const GATE_NOTE_HEIGHT := 360.0  # 城門說明文字最多佔多高 (800 高的畫面扣掉標題、三排按鈕、出城)


func _init(game: Node) -> void:
	g = game
	layer = 4  # 蓋在城鎮上面


func _ready() -> void:
	var middle := CenterContainer.new()
	middle.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(middle)
	var box := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.06, 0.11, 0.92)
	style.border_color = Color("e0a84e")
	style.set_border_width_all(2)
	style.set_content_margin_all(24)
	box.add_theme_stylebox_override("panel", style)
	middle.add_child(box)
	box.add_child(stack)

	var main := page("main", "巨獸背上")  # 城鎮裡按 Esc
	button(main, "回到城鎮", back)
	button(main, "說明", show_page.bind("help"))
	button(main, "設定", show_page.bind("settings"))
	if not OS.has_feature("web"):
		button(main, "離開遊戲", g.get_tree().quit)

	var shop := page("shop", "酒館：永久強化")
	shop.add_child(bones)
	rows.add_theme_constant_override("separation", 6)
	shop.add_child(rows)
	button(shop, "返回", back)

	var help := page("help", "說明")
	help.add_child(text("白天跟著巨獸出去打怪、敲晶簇收集養分\n回到巨獸身邊存養分，走到背上的塔位蓋塔\n晚上黑潮來襲，撐過 %d 個夜晚就贏，巨獸倒下就輸\n\nWASD 移動，武器自動攻擊\n塔位上按 1 箭塔、2 砲塔、3 冰霜塔、4 雷塔、5 毒霧塔、6 修補塔，再按一次升級\n共鳴：英雄待在巨獸旁（金色圈內）時，塔和配對的武器互相加強\n升級時點選或按 1、2、3\n手把：左搖桿或十字鍵移動，塔位上 A 箭塔、B 砲塔、X 冰霜塔、Y 雷塔、LB 毒霧塔、RB 修補塔\n選單用十字鍵選、A 確定、B 返回，升級時 Y 重抽，Start 暫停\n從城鎮的城門出城；每局結束拿獸骨，回城鎮在酒館買永久強化\n白天路邊被困的人走過去救、帶回巨獸身邊；救回的人住進收容所，國民可以派工" % D.NIGHTS_TO_WIN, 18))
	button(help, "返回", back)

	page("smith", "鐵匠鋪：解鎖武器")  # 內容在 show_smith() 每次重建
	page("shelter", "收容所：救回的人")  # D-018 提議中, 內容在 fill_shelter() 每次重建

	var gate := page("gate", "城門")
	gate_note = text("", 20)
	gate.add_child(gate_note)
	hero_row.add_theme_constant_override("separation", 8)
	gate.add_child(hero_row)
	diff_row.add_theme_constant_override("separation", 8)
	gate.add_child(diff_row)
	map_row.add_theme_constant_override("separation", 8)
	gate.add_child(map_row)
	button(gate, "出城", g.start_run)
	button(gate, "留在城裡", back)

	var pause := page("pause", "暫停")
	button(pause, "繼續", g.resume_run)
	button(pause, "設定", show_page.bind("settings"))
	button(pause, "說明", show_page.bind("help"))
	button(pause, "放棄這局，回城鎮", g.quit_run)

	var settings := page("settings", "設定")
	for pair: Array in [["音效", "sfx"], ["音樂", "music"]]:
		var volume_row := HBoxContainer.new()
		volume_row.add_child(text(pair[0], 20))
		var volume := HSlider.new()
		volume.min_value = 0
		volume.max_value = 100
		volume.step = 5
		volume.value = g.settings[pair[1]]
		volume.custom_minimum_size = Vector2(240, 30)
		volume.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		volume.value_changed.connect(func(v: float) -> void:
			g.settings[pair[1]] = int(v)
			g.apply_settings()  # 拖動中只改音量, 不存檔 (網頁版每次存檔都要同步)
			if pair[1] == "sfx":
				g.play("pick"))  # 調音效時響一聲, 聽得出現在多大聲
		volume.drag_ended.connect(func(changed: bool) -> void:
			if changed:
				g.save_progress())
		volume_row.add_child(volume)
		settings.add_child(volume_row)
	if not OS.has_feature("web"):
		var full := CheckButton.new()
		full.text = "全螢幕"
		full.add_theme_font_size_override("font_size", 20)
		full.button_pressed = g.settings.fullscreen
		full.toggled.connect(func(on: bool) -> void:
			g.settings.fullscreen = on
			g.apply_settings()
			g.save_progress())
		settings.add_child(full)
	var art := CheckButton.new()  # 關掉就回到全部用色塊畫 (view/sprites.gd 的對照表不查)
	art.text = "素材圖"
	art.add_theme_font_size_override("font_size", 20)
	art.button_pressed = g.settings.sprites
	art.toggled.connect(func(on: bool) -> void:
		g.settings.sprites = on
		g.save_progress())
	settings.add_child(art)
	button(settings, "返回", back)

	page("levelup", "升級！選一個")  # 內容在 show_levelup() 每次重建
	page("loot", "寶箱！")  # 內容在 show_loot() 每次重建
	page("result", "")  # 內容在 show_result() 每次重建
	show_page("main")


# Esc 或「返回」：子頁回主選單／暫停選單；暫停選單回到遊戲
func back() -> void:
	if current == "pause":
		g.resume_run()
	elif current in ["main", "gate", "shop", "smith", "shelter"]:  # 回到城鎮畫面
		visible = false
		g.town.refresh()
	elif current in ["help", "settings"]:
		if current == "settings":  # 用鍵盤調音量不會有 drag_ended, 離開設定頁時存一次
			g.save_progress()
		show_page("pause" if g.started else "main")


func page(id: String, title: String) -> VBoxContainer:
	var p := VBoxContainer.new()
	p.add_theme_constant_override("separation", 12)
	var t := text(title, 32)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", Color("e0a84e"))
	p.add_child(t)
	stack.add_child(p)
	pages[id] = p
	return p


func text(s: String, size: int) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color("f4ecd8"))
	return l


func button(parent: Control, label: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = label
	b.custom_minimum_size = Vector2(280, 46)
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(action)
	parent.add_child(b)
	return b


func show_page(id: String) -> void:
	current = id
	for key in pages:
		pages[key].visible = key == id
	if id == "shop":
		refresh()
	if id == "gate":
		fill_gate_note()
		fill_heroes()
		fill_difficulty()
		fill_map()
	if id == "smith":
		fill_smith()
	if id == "shelter":
		fill_shelter()
	if id in ["levelup", "loot"]:  # 戰鬥中突然跳出來的頁: 不自動選第一個, 也先鎖一下, 免得正在按的鍵誤選
		g.menu_lock = Time.get_ticks_msec() + 350
		var held := get_viewport().gui_get_focus_owner()
		if held != null:
			held.release_focus()
		return
	for c in pages[id].get_children():  # 讓鍵盤 (方向鍵 + Enter) 也能操作
		if c is Button:
			c.grab_focus()
			return


# 養成頁每一列：強化名稱、等級、效果、購買按鈕
func refresh() -> void:
	bones.text = "獸骨 %d" % g.progress.bones
	bones.add_theme_font_size_override("font_size", 20)
	for c in rows.get_children():
		c.queue_free()
	for id in D.META:
		var lv: int = g.progress.lv.get(id, 0)
		var row := HBoxContainer.new()
		var info := text("%s  Lv%d/%d  %s" % [id, lv, D.META[id].max, D.META[id].note], 18)
		info.custom_minimum_size.x = 380
		row.add_child(info)
		var maxed: bool = lv >= D.META[id].max
		var b := button(row, "已滿級" if maxed else "%d 獸骨" % Meta.cost(g.progress, id), func() -> void:
			g.buy(id)
			refresh())
		b.custom_minimum_size.x = 140
		b.disabled = maxed or g.progress.bones < Meta.cost(g.progress, id)
		rows.add_child(row)


# 清掉一頁除了標題以外的內容
func clear(id: String) -> VBoxContainer:
	var p: VBoxContainer = pages[id]
	for c in p.get_children().slice(1):
		p.remove_child(c)
		c.queue_free()
	return p


func show_levelup() -> void:
	var p := clear("levelup")
	var sim = g.sim  # 只有單人會用這頁; 多人在角色旁邊選 (view/hud.gd offers)
	for i in sim.picks.size():
		var id: String = sim.picks[i]
		var note: String = D.SNACKS[id] if D.SNACKS.has(id) else D.PASSIVES[id] if D.PASSIVES.has(id) else D.WEAPONS[id]
		var tag := ""  # 新的還是升到幾級
		if not D.SNACKS.has(id):
			var lv: int = sim.weapons.get(id, 0) if D.WEAPONS.has(id) else sim.passives.get(id, 0)
			tag = "新！" if lv == 0 else "Lv%d → Lv%d" % [lv, lv + 1]
		var b := button(p, "%d  %s%s：%s" % [i + 1, id, "　" + tag if tag != "" else "", note], g.choose.bind(i))
		b.custom_minimum_size.x = 520
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var pair := pair_note(sim, id)  # [文字, 要不要標出來]
		var kind := Resonance.tower_for(id)  # 共鳴 (實驗): 這把武器配哪種塔
		if kind != "":
			var lv := Resonance.tower_levels(sim, id)
			var tune := text("　　◆ 和〈%s〉共鳴%s" % [kind, "：背上已有，在巨獸旁傷害 +%d%%" % roundi(minf(D.RESONANCE_WEAPON_MAX, D.RESONANCE_WEAPON * lv) * 100) if lv > 0 else "（背上還沒有這種塔）"], 14)
			tune.add_theme_color_override("font_color", Color("ffd45e") if lv > 0 else Color("a89f8c"))
			p.add_child(tune)
		if pair[0] != "":
			var small := text("　　" + pair[0], 14)
			small.add_theme_color_override("font_color", Color("ffd45e") if pair[1] else Color("a89f8c"))
			p.add_child(small)
	var again := button(p, "R  重抽（這局還剩 %d 次）" % sim.rerolls, g.reroll)
	again.custom_minimum_size.x = 520
	again.disabled = sim.rerolls <= 0 or sim.picks.all(func(x: String) -> bool: return D.SNACKS.has(x))  # 只剩烤肉和養分包時重抽也一樣
	show_page("levelup")


# 升級選項底下的小字：這把武器配哪個被動可以進化；選了就湊齊條件的標出來
func pair_note(sim, id: String) -> Array:
	if D.EVOLVE_WITH.has(id) and not sim.evolved.has(id):
		var need: String = D.EVOLVE_WITH[id]
		var line := "配〈%s〉可進化成〈%s〉" % [need, D.EVOLVED[id][0]]
		if not sim.passives.has(need):
			return [line, false]
		if sim.weapons.get(id, 0) + 1 >= D.WEAPON_MAX_LV:
			return ["★ " + line + "：選了就湊齊，開寶箱進化！", true]
		return [line + "（已有〈%s〉，再升到滿級）" % need, false]
	if D.PASSIVES.has(id) and not sim.passives.has(id):
		var wants := PackedStringArray()  # 身上哪些武器在等這個被動
		var ready := false
		for w in sim.weapons:
			if D.EVOLVE_WITH.get(w, "") == id and not sim.evolved.has(w):
				wants.append("〈%s〉" % w)
				ready = ready or sim.weapons[w] >= D.WEAPON_MAX_LV
		if not wants.is_empty():
			return ["★ %s進化需要這個%s" % ["、".join(wants), "：選了就湊齊，開寶箱進化！" if ready else ""], true]
	return ["", false]


# 開寶箱：列出拿到的東西，按「收下」繼續
func show_loot() -> void:
	var p := clear("loot")
	for line: String in g.sim.loot:
		var evolve := line.contains(" 進化成 ")  # 進化要比普通升級顯眼: 金色大字加效果說明
		var t := text("★ %s ★" % line if evolve else line, 34 if evolve else 24)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if evolve:
			t.add_theme_color_override("font_color", Color("ffd45e"))
		p.add_child(t)
		if evolve:
			var w := line.get_slice(" 進化成 ", 0)
			var note := text(D.EVOLVED[w][1], 18)
			note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			p.add_child(note)
	button(p, "收下（Enter）", g.take_loot)
	show_page("loot")


func show_result() -> void:
	var p := clear("result")
	var sim = g.sim
	var won: bool = sim.state == "won"
	p.get_child(0).text = "過關！" if won else "巨獸倒下了"
	var days: int = sim.day if won else sim.day - 1
	var lines := "撐過 %d 天（目標 %d 天）\n殺了 %d 隻怪\n英雄等級 %d" % [days, D.NIGHTS_TO_WIN, sim.kills, sim.level]
	if sim.boss_killed:
		lines += "\n\n打倒頭目%s！威脅等級升到 %d
之後夜裡會混進%s，怪物也會更強" % [sim.boss_kind, g.progress.threat, D.BOSS_MINION]
	if not sim.rescued.is_empty():  # D-018 提議中
		lines += "\n\n救回了：%s（回城鎮後住進收容所）" % "、".join(PackedStringArray(sim.rescued))
	if sim.citizens > 0:  # D-020 提議中
		lines += "\n救回國民 %d 位，可以在收容所派工" % sim.citizens
	p.add_child(text(lines + "\n\n獲得獸骨 %d，共有 %d\n帶回木頭 %d、石頭 %d（含伐木工、採石工）" % [maxi(g.last_reward, 0), g.progress.bones, g.last_haul[0], g.last_haul[1]], 20))
	button(p, "回城鎮", g.enter_town)
	show_page("result")


# 城門說明: 行數多 (多人操作、頭目警告、威脅等級) 時字縮小, 城門頁才不會超出畫面
func fill_gate_note() -> void:
	gate_note.text = gate_text()
	var lines := gate_note.text.count("\n") + 1
	gate_note.add_theme_font_size_override("font_size", clampi(floori(GATE_NOTE_HEIGHT / (lines * 1.55)), 13, 20))


func gate_text() -> String:
	var t := "英雄：%s（%s）\n難度：%s（%s）\n地圖：%s（%s）\n\n" % [g.progress.hero, D.HEROES[g.progress.hero].note, g.progress.difficulty, D.DIFFICULTIES[g.progress.difficulty].note, g.progress.map, D.MAPS[g.progress.map].note] + "國王，要派英雄出征嗎？\n跟著巨獸上路，撐過 %d 個夜晚就贏\n路上救回流落的國民；巨獸倒下就回到王城" % D.NIGHTS_TO_WIN
	if Meta.boss_next(g.progress):
		t += "\n\n！這次最後一晚會遇到頭目「%s」\n不打倒牠天不會亮" % Meta.boss_kind(g.progress)
	else:
		t += "\n\n再出城 %d 次會遇到頭目" % (D.BOSS_EVERY - 1 - g.progress.runs % D.BOSS_EVERY)
	if g.progress.threat > 0:
		t += "\n威脅等級 %d：怪物血量 +%d%%，夜裡會混進%s" % [g.progress.threat, roundi(D.THREAT_HP * 100 * g.progress.threat), D.BOSS_MINION]
	t += "\n\n人數：%d（按 F2 切換 1～4 人）" % g.players
	if g.players == 1:  # 單人不用看多人操作, 城門頁才不會太高
		return t
	t += "\n1P：WASD、數字 1–6 蓋塔\n2P：方向鍵，Insert Home PageUp / Delete End PageDown 蓋塔（或 7 8 9 0 - =）\n手把：A B X Y LB RB 蓋塔、Start 暫停；手把先給 3P、4P，多的才給 2P\n%s\n隊友自動用和 1P 不同的英雄" % g.pad_text()
	return t


# 鐵匠鋪：每種要解鎖的武器一列
func fill_smith() -> void:
	var p := clear("smith")
	p.add_child(text("獸骨 %d　解鎖後，升級時才會出現這種武器" % g.progress.bones, 18))
	for w in D.UNLOCKS:
		var row := HBoxContainer.new()
		var info := text("%s：%s" % [w, D.WEAPONS[w]], 18)
		info.custom_minimum_size.x = 440
		row.add_child(info)
		var owned: bool = g.progress.unlocked.has(w)
		var b := button(row, "已解鎖" if owned else "%d 獸骨" % Meta.unlock_cost(g.progress, w), func() -> void:
			g.unlock(w)
			fill_smith())
		b.custom_minimum_size.x = 140
		b.disabled = owned or g.progress.bones < Meta.unlock_cost(g.progress, w)
		p.add_child(row)
	button(p, "返回", back)


# D-018 提議中 收容所：救回的人各開放一項強化; 還沒救到的只顯示怎麼救
func fill_shelter() -> void:
	var p := clear("shelter")
	p.add_child(text("獸骨 %d　在野外救回的人會住在這裡，各自教你一招" % g.progress.bones, 18))
	for n in D.NPCS:
		var info: Dictionary = D.NPCS[n]
		var row := HBoxContainer.new()
		var saved: bool = g.progress.rescued.has(n)
		var label := text("%s　%s：%s" % [n, info.perk, info.perk_note] if saved else "？？？　%s" % info.how, 18)
		label.custom_minimum_size.x = 520
		row.add_child(label)
		if saved:
			var owned: bool = g.progress.perks.has(info.perk)
			var b := button(row, "已學會" if owned else "%d 獸骨" % info.cost, func() -> void:
				g.buy_perk(n)
				fill_shelter())
			b.custom_minimum_size.x = 140
			b.disabled = owned or g.progress.bones < info.cost
		p.add_child(row)
	# D-020 提議中: 救回的國民派去工作
	p.add_child(text("國民 %d 位（閒著 %d 位）　白天路邊被困的國民救回巨獸身邊就會來王城" % [g.progress.citizens, Meta.idle(g.progress)], 18))
	for job in D.JOBS:
		var row := HBoxContainer.new()
		var label := text("%s %d/%d：%s" % [job, g.progress.jobs.get(job, 0), D.JOB_MAX, D.JOBS[job]], 18)
		label.custom_minimum_size.x = 520
		row.add_child(label)
		for change in [-1, 1]:
			var b := button(row, "－" if change < 0 else "＋", func() -> void:
				g.assign_job(job, change)
				fill_shelter())
			b.custom_minimum_size.x = 60
			b.disabled = (Meta.idle(g.progress) <= 0 or g.progress.jobs.get(job, 0) >= D.JOB_MAX) if change > 0 else g.progress.jobs.get(job, 0) <= 0
		p.add_child(row)
	button(p, "返回", back)


# 城門的選英雄：選中的打勾，沒解鎖的顯示價格
func fill_heroes() -> void:
	for c in hero_row.get_children():
		hero_row.remove_child(c)
		c.queue_free()
	for h in D.HEROES:
		var label: String = "● " + h if g.progress.hero == h else h
		if not Meta.has_hero(g.progress, h):
			label = "%s（解鎖 %d 獸骨）" % [h, D.HEROES[h].cost]
		var b := button(hero_row, label, func() -> void:
			g.choose_hero(h)
			fill_gate_note()
			fill_heroes())
		b.custom_minimum_size.x = 200
		b.tooltip_text = D.HEROES[h].note
		b.disabled = not Meta.has_hero(g.progress, h) and g.progress.bones < D.HEROES[h].cost


# 城門的選難度：困難要先過關一次
func fill_map() -> void:
	for c in map_row.get_children():
		map_row.remove_child(c)
		c.queue_free()
	for m in D.MAPS:
		var open := Meta.has_map(g.progress, m)
		var label: String = ("● " + m if g.progress.map == m else m) if open else m + "（過關一次後開放）"
		var b := button(map_row, label, func() -> void:
			g.choose_map(m)
			fill_gate_note()
			fill_map())
		b.custom_minimum_size.x = 300
		b.disabled = not open
		b.tooltip_text = D.MAPS[m].note


func fill_difficulty() -> void:
	for c in diff_row.get_children():
		diff_row.remove_child(c)
		c.queue_free()
	for d in D.DIFFICULTIES:
		var open := Meta.has_difficulty(g.progress, d)
		var label: String = ("● " + d if g.progress.difficulty == d else d) if open else d + "（未開放）"
		var b := button(diff_row, label, func() -> void:
			g.choose_difficulty(d)
			fill_gate_note()
			fill_difficulty())
		b.custom_minimum_size.x = 150
		b.disabled = not open
		var after: String = D.DIFFICULTIES[d].after
		b.tooltip_text = D.DIFFICULTIES[d].note if open else ("任何難度過關一次後開放" if after == "任一" else "在%s過關後開放" % after)
