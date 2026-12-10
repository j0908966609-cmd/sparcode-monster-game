extends RefCounted
# 畫面上的資訊：左上血條、上方計時、右下小地圖、左下提示（選單在 view/menu.gd）

const D := preload("res://data.gd")
const Resonance := preload("res://logic/resonance.gd")
const Sim := preload("res://sim.gd")
const Game := preload("res://game.gd")
const Draw := preload("res://view/draw.gd")


static func update(g: Game) -> void:
	var sim := g.sim
	g.hud.visible = g.started
	g.hint.get_parent().visible = g.started

	var tips := ""
	var slot := sim.slot_near_hero()
	if slot >= 0:
		var t: Sim.Tower = sim.tower_at(slot)
		if t == null:
			tips = "塔位：1 箭塔（%d）  2 砲塔（%d）  3 冰霜塔（%d）  4 雷塔（%d）  5 毒霧塔（%d）  6 修補塔（%d）" % [D.TOWERS["箭塔"].cost, D.TOWERS["砲塔"].cost, D.TOWERS["冰霜塔"].cost, D.TOWERS["雷塔"].cost, D.TOWERS["毒霧塔"].cost, D.TOWERS["修補塔"].cost]
		elif t.lv < D.TOWER_MAX_LV:
			tips = "%s Lv%d：按 1～4 升級（%d）" % [t.kind, t.lv, sim.upgrade_cost(t)]
			if t.lv + 1 >= D.TOWER_MAX_LV:
				tips = "%s Lv%d：按 1～4 進化成%s（%d）：%s" % [t.kind, t.lv, D.TOWER_EVOLVED[t.kind][0], sim.upgrade_cost(t), D.TOWER_EVOLVED[t.kind][1]]
		else:
			tips = "%s：%s" % D.TOWER_EVOLVED[t.kind]
		tips += resonance_tip(sim, t)
	elif sim.beast_hp < sim.beast_max * 0.35:
		tips = "巨獸快撐不住了！回牠身邊清怪，有養分就蓋塔"
	elif sim.down > 0.0:
		tips = "倒下了，%d 秒後在巨獸旁復活" % ceili(sim.down)
	elif sim.night and sim.boss() != null:
		tips = "頭目%s來了！打倒牠天才會亮" % sim.boss().kind
	elif sim.night:
		tips = "黑潮來了！守住巨獸。走到巨獸背上的塔位可以蓋塔"
	elif sim.clock < 10.0:
		tips = "快天黑了，回巨獸身邊！"
	else:
		tips = "WASD 移動，武器自動攻擊。靠近發光的晶簇會敲碎它，養分帶回巨獸身邊會自動存進去"
	for who in range(1, sim.party()):  # D-019 提議中: 隊友的提示接在後面
		var m: Dictionary = sim.mates[who - 1]
		var keys := "Insert Home PageUp / Delete End PageDown（或 7 8 9 0 - =）" if who == 1 else "手把 A B X Y LB RB"
		var extra := ""
		if m.down > 0.0:
			extra = "%dP 倒下了，%d 秒後在巨獸旁復活" % [who + 1, ceili(m.down)]
		elif sim.slot_near(who) >= 0:
			var t2: Sim.Tower = sim.tower_at(sim.slot_near(who))
			extra = "%dP 塔位：%s 蓋塔" % [who + 1, keys] if t2 == null else "%dP：按同一組鍵升級 %s（%d）" % [who + 1, t2.kind, sim.upgrade_cost(t2)] if t2.lv < D.TOWER_MAX_LV else ""
		if extra != "":
			tips = extra if tips == "" else tips + "\n" + extra
	g.hint.text = tips


# ---- 戰鬥時常駐的資訊 ----

static func overlay(g: Game) -> void:
	var c := g.hud
	var sim := g.sim
	var font := ThemeDB.fallback_font
	var size := c.size

	# 左上：英雄、巨獸、經驗
	panel(c, Rect2(10, 10, 340, 190))
	meter(c, font, Vector2(22, 22), "英雄", sim.hero_hp, sim.hero_max, Color("7dff6a"))
	meter(c, font, Vector2(22, 52), "巨獸", sim.beast_hp, sim.beast_max, Color("ffb347"))
	meter(c, font, Vector2(22, 82), "Lv%d" % sim.level, sim.xp, sim.need(), Color("6ab8ff"))
	c.draw_string(font, Vector2(22, 128), "身上養分 %d　背上養分 %d" % [sim.carried, sim.stored], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("f4ecd8"))
	c.draw_string(font, Vector2(22, 188), "擊殺 %d　重抽 %d　木頭 %d　石頭 %d" % [sim.kills, sim.rerolls, sim.wood, sim.stone], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("f4ecd8"))
	var gear := PackedStringArray()
	for w in sim.weapons:
		var mark := "◆" if Resonance.weapon_mul(sim, w) > 1.0 else ""  # 正在和塔共鳴
		gear.append(mark + (D.EVOLVED[w][0] + "★" if sim.evolved.has(w) else "%s %d" % [w, sim.weapons[w]]))
	c.draw_string(font, Vector2(22, 150), "武器 %d/%d　" % [sim.weapons.size(), sim.weapon_slots] + "  ".join(gear), HORIZONTAL_ALIGNMENT_LEFT, 320, 14, Color("e0a84e"))
	var skills := PackedStringArray()
	for p in sim.passives:
		skills.append("%s %d" % [p, sim.passives[p]])
	c.draw_string(font, Vector2(22, 169), "被動 %d/%d　" % [sim.passives.size(), D.PASSIVE_SLOTS] + "  ".join(skills), HORIZONTAL_ALIGNMENT_LEFT, 320, 14, Color("9fd0ff"))

	for who in range(1, sim.party()):  # D-019 提議中: 右上依序是 2P～4P 的血量、養分、武器
		var box := Rect2(size.x - 350, 10 + 118 * (who - 1), 340, 112)
		panel(c, box)
		sim.swap(who)
		meter(c, font, box.position + Vector2(12, 12), "%dP" % (who + 1), sim.hero_hp, sim.hero_max, Draw.PLAYER_COLORS[who])
		c.draw_string(font, box.position + Vector2(12, 56), "%s　身上養分 %d" % [sim.hero_kind, sim.carried], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("f4ecd8"))
		var gear2 := PackedStringArray()
		for w in sim.weapons:
			gear2.append(D.EVOLVED[w][0] + "★" if sim.evolved.has(w) else "%s %d" % [w, sim.weapons[w]])
		c.draw_string(font, box.position + Vector2(12, 78), "武器 " + "  ".join(gear2), HORIZONTAL_ALIGNMENT_LEFT, 320, 14, Color("e0a84e"))
		var skills2 := PackedStringArray()
		for s2 in sim.passives:
			skills2.append("%s %d" % [s2, sim.passives[s2]])
		c.draw_string(font, box.position + Vector2(12, 98), "被動 " + "  ".join(skills2), HORIZONTAL_ALIGNMENT_LEFT, 320, 14, Color("9fd0ff"))
		sim.swap(who)
	# 巨獸血量低於 35%: 畫面邊緣紅框閃爍 (輸贏看巨獸, 不能只靠左上角的小血條)
	if sim.state == "play" and sim.beast_hp < sim.beast_max * 0.35:
		var pulse := 0.6 + 0.3 * sin(Time.get_ticks_msec() / 150.0)
		for i in 5:  # 往內漸淡的幾圈, 怪滿場時也看得到
			c.draw_rect(Rect2(Vector2.ONE * (4 + i * 8), size - Vector2.ONE * (8 + i * 16)), Color(1.0, 0.15, 0.15, pulse * (1.0 - i / 5.0)), false, 8.0)

	# 最上面一整條：經驗 (這類遊戲的習慣: 一眼看得到離下次升級多遠)
	c.draw_rect(Rect2(0, 0, size.x, 7), Color("14101c"))
	c.draw_rect(Rect2(0, 0, size.x * clampf(float(sim.xp) / maxf(sim.need(), 1.0), 0.0, 1.0), 7), Color("6ab8ff"))

	# 寶箱、可以救的人在畫面外時, 在畫面邊緣指出方向
	var half := size / 2.0 - Vector2(40, 40)
	var marks := sim.chests.map(func(at: Vector2) -> Array: return [at, "寶箱", Color("ffd45e")])
	if not sim.trapped.is_empty():  # D-018 提議中
		marks.append([sim.trapped.pos, sim.trapped.who, Color("7fe0ff")])
	if sim.captor != null:
		marks.append([sim.captor.pos, "藥師", Color("7fe0ff")])
	for mark: Array in marks:
		var off: Vector2 = mark[0] - g.camera.position
		if absf(off.x) < half.x and absf(off.y) < half.y:
			continue
		var at: Vector2 = size / 2.0 + off * minf(half.x / maxf(absf(off.x), 1.0), half.y / maxf(absf(off.y), 1.0))
		for box: Rect2 in [Rect2(0, 0, 370, 220), Rect2(size.x / 2 - 280, 0, 560, 130), Rect2(size.x - 250, size.y - 170, 250, 170), Rect2(size.x - 370, 0, 370, 20 + 118 * sim.mates.size())]:
			for i in 40:  # 會壓到左上面板、計時、小地圖的話往畫面中間退
				if not box.has_point(at):
					break
				at = at.move_toward(size / 2.0, 12.0)
		var dir := off.normalized()
		c.draw_colored_polygon(PackedVector2Array([at + dir * 16, at + dir.orthogonal() * 9, at - dir.orthogonal() * 9]), mark[2])
		c.draw_string(font, at - dir * 22 + Vector2(-16, 5), mark[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, mark[2])

	# 上方中間：白天/夜晚與倒數
	var phase := "夜晚 %d/%d" % [sim.day, D.NIGHTS_TO_WIN] if sim.night else "白天 %d" % sim.day
	if sim.difficulty != "普通":
		phase += "（%s）" % sim.difficulty
	var top := Rect2(size.x / 2 - 110, 10, 220, 52)
	panel(c, top)
	c.draw_string(font, Vector2(top.position.x, 34), "%s　%d 秒" % [phase, ceili(sim.clock)], HORIZONTAL_ALIGNMENT_CENTER, top.size.x, 18, Color("ffd27a") if not sim.night else Color("b9a4ff"))
	var total := D.NIGHT_LEN if sim.night else D.DAY_LEN
	c.draw_rect(Rect2(top.position.x + 12, 44, top.size.x - 24, 6), Color("14101c"))
	c.draw_rect(Rect2(top.position.x + 12, 44, (top.size.x - 24) * clampf(sim.clock / total, 0.0, 1.0), 6), Color("b9a4ff") if sim.night else Color("ffd27a"))

	# 上方：頭目血條
	var boss := sim.boss()
	if boss != null:
		var bar_box := Rect2(size.x / 2 - 260, 70, 520, 40)
		panel(c, bar_box)
		c.draw_string(font, bar_box.position + Vector2(12, 26), boss.kind, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("ff8a8a"))
		var fill := Rect2(bar_box.position + Vector2(90, 13), Vector2(bar_box.size.x - 104, 14))
		c.draw_rect(fill, Color("14101c"))
		c.draw_rect(Rect2(fill.position, Vector2(fill.size.x * clampf(boss.hp / boss.max_hp, 0.0, 1.0), fill.size.y)), Color("d94a4a"))

	# 上方中間：夜晚事件提示 (在計時和頭目血條下面)
	if sim.alert_t > 0.0:
		var fade := clampf(sim.alert_t / 0.5, 0.0, 1.0)
		c.draw_string_outline(font, Vector2(0, 160), sim.alert, HORIZONTAL_ALIGNMENT_CENTER, size.x, 40, 8, Color(0.07, 0.05, 0.1, fade))
		c.draw_string(font, Vector2(0, 160), sim.alert, HORIZONTAL_ALIGNMENT_CENTER, size.x, 40, Color(1.0, 0.45, 0.4, fade))

	# 右下：小地圖, 以巨獸為中心
	var map := Rect2(size.x - 230, size.y - 150, 220, 140)
	panel(c, map)
	var span := Vector2(2400, 1520)  # 小地圖涵蓋的世界範圍
	var to_map := func(p: Vector2) -> Vector2:
		var v: Vector2 = (p - sim.beast) / span * map.size + map.get_center()
		return v.clamp(map.position + Vector2(3, 3), map.end - Vector2(3, 3))
	for cr in sim.crystals:
		c.draw_rect(Rect2(to_map.call(cr.pos) - Vector2(1.5, 1.5), Vector2(3, 3)), Color("5dffa0"))
	for chest in sim.chests:
		c.draw_rect(Rect2(to_map.call(chest) - Vector2(4, 4), Vector2(8, 8)), Color("ffd45e"), false, 2.0)  # 空心框, 和實心的精英分開
	if not sim.trapped.is_empty():  # D-018 提議中: 可以救的人
		c.draw_circle(to_map.call(sim.trapped.pos), 4.5, Color("7fe0ff"))
	if sim.captor != null:
		c.draw_circle(to_map.call(sim.captor.pos), 4.5, Color("7fe0ff"))
	var center := map.get_center()  # 怪最多: 不經過 to_map, 同一個算式直接寫在迴圈裡
	var low := map.position + Vector2(3, 3)
	var high := map.end - Vector2(3, 3)
	var beast := sim.beast
	for e in sim.enemies:
		var dot := 4.0 if D.ENEMIES[e.kind].get("boss", false) else 2.5 if e.elite else 1.0
		var at: Vector2 = ((e.pos - beast) / span * map.size + center).clamp(low, high)
		c.draw_rect(Rect2(at - Vector2(dot, dot), Vector2(dot, dot) * 2), Color("ffd45e") if e.elite else Color("ff5a5a"))
	for item in sim.pickups:  # 地上道具
		c.draw_circle(to_map.call(item.pos), 2.0, Color.WHITE)
	c.draw_circle(to_map.call(sim.beast), 6, Color("ffb347"))
	c.draw_circle(to_map.call(sim.hero), 3.5, Color("7dff6a"))
	for who in range(1, sim.party()):
		c.draw_circle(to_map.call(sim.mates[who - 1].hero), 3.5, Draw.PLAYER_COLORS[who])
	offers(g)


# 多人升級 (D-019 提議中): 有選項在等的人, 角色右上方跟著一個小框, 邊打邊用自己的鍵選, 遊戲不暫停
const PICK_KEYS := [["Z", "X", "C", "V"], [",", ".", "/", "右Shift"], ["A", "B", "X", "Y"], ["A", "B", "X", "Y"]]


static func offers(g: Game) -> void:
	var sim := g.sim
	if sim.party() == 1:
		return
	var c := g.hud
	var font := ThemeDB.fallback_font
	var view := g.get_viewport().get_canvas_transform()  # 世界座標 → 畫面座標 (多人時鏡頭會拉遠)
	for who in sim.party():
		var opts := sim.offer(who)
		if opts.is_empty():
			continue
		var keys: Array = PICK_KEYS[who]
		var lines := PackedStringArray()
		sim.swap(who)
		for i in opts.size():
			var id: String = opts[i]
			var tag := ""
			if not D.SNACKS.has(id):
				var lv: int = sim.weapons.get(id, 0) if D.WEAPONS.has(id) else sim.passives.get(id, 0)
				tag = "  新" if lv == 0 else "  Lv%d" % (lv + 1)
			lines.append("%s  %s%s" % [keys[i], id, tag])
		if sim.rerolls > 0 and not opts.all(func(x: String) -> bool: return D.SNACKS.has(x)):
			lines.append("%s  重抽（%d）" % [keys[3], sim.rerolls])
		sim.swap(who)
		var more: int = sim.owed[who] - 1
		var title := "%dP 升級" % (who + 1) + ("（再 %d 次）" % more if more > 0 else "")
		var box := Rect2(Vector2.ZERO, Vector2(150, 24 + 17 * lines.size()))
		var at: Vector2 = view * (sim.hero if who == 0 else sim.mates[who - 1].hero)
		box.position = (at + Vector2(20, -box.size.y - 26)).clamp(Vector2(4, 4), c.size - box.size - Vector2(4, 4))
		c.draw_rect(box, Color(0.08, 0.06, 0.11, 0.8))
		c.draw_rect(box, Draw.PLAYER_COLORS[who], false, 2.0)
		c.draw_string(font, box.position + Vector2(8, 16), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Draw.PLAYER_COLORS[who])
		for i in lines.size():
			c.draw_string(font, box.position + Vector2(8, 34 + 17 * i), lines[i], HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 12, 13, Color("f4ecd8"))


static func panel(c: Control, r: Rect2) -> void:
	c.draw_rect(r, Color(0.08, 0.06, 0.11, 0.85))
	c.draw_rect(r, Color("e0a84e"), false, 2.0)


# 名稱 + 條 + 數字
static func meter(c: Control, font: Font, at: Vector2, label: String, value: float, top: float, color: Color) -> void:
	c.draw_string(font, at + Vector2(0, 15), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("f4ecd8"))
	var r := Rect2(at + Vector2(48, 3), Vector2(176, 14))
	c.draw_rect(r, Color("14101c"))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(value / maxf(top, 1.0), 0.0, 1.0), r.size.y)), color)
	c.draw_string(font, at + Vector2(232, 15), "%d/%d" % [ceili(maxf(value, 0.0)), int(top)], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("f4ecd8"))


# 塔位提示後面接的共鳴說明 (實驗): 空塔位列出和身上武器有配的塔; 有塔就說它配什麼
static func resonance_tip(sim, t) -> String:
	if t != null:
		var has := Resonance.weapon_level(sim, t.kind) > 0
		return "　｜共鳴：%s%s" % ["、".join(D.RESONANCE[t.kind]), "（你有，待在巨獸旁互相加強）" if has else "（你還沒有這些武器）"]
	var pairs := PackedStringArray()
	for kind in D.RESONANCE:
		for w in sim.weapons:
			if D.RESONANCE[kind].has(w):
				pairs.append("%s↔%s" % [kind, w])
	return "\n和你的武器共鳴：" + "　".join(pairs) if not pairs.is_empty() else ""
