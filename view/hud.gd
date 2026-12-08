extends RefCounted
# 畫面上的文字：左上狀態、左下提示、中間選單

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Game := preload("res://game.gd")
const Meta := preload("res://logic/meta.gd")


static func update(g: Game) -> void:
	var sim := g.sim
	var phase := "夜晚 %d/%d" % [sim.day, D.NIGHTS_TO_WIN] if sim.night else "白天 %d" % sim.day
	var text := "%s  剩 %d 秒\n巨獸 %d/%d   背上養分 %d\n英雄 %d/%d   身上養分 %d\n等級 %d（%d/%d）" % [
		phase, ceili(sim.clock), ceili(maxf(sim.beast_hp, 0.0)), sim.beast_max, sim.stored,
		ceili(maxf(sim.hero_hp, 0.0)), sim.hero_max, sim.carried, sim.level, sim.xp, sim.need()]
	var gear := PackedStringArray()
	for w in sim.weapons:
		gear.append("%s Lv%d" % [w, sim.weapons[w]])
	text += "\n" + "  ".join(gear)
	g.hud.text = text

	var tips := ""
	var slot := sim.slot_near_hero()
	if slot >= 0:
		var t: Sim.Tower = sim.tower_at(slot)
		if t == null:
			tips = "塔位：1 箭塔（%d）  2 砲塔（%d）" % [D.TOWERS["箭塔"].cost, D.TOWERS["砲塔"].cost]
		elif t.lv < D.TOWER_MAX_LV:
			tips = "%s Lv%d：按 1 或 2 升級（%d）" % [t.kind, t.lv, sim.upgrade_cost(t)]
		else:
			tips = "%s 已經滿級" % t.kind
	elif sim.down > 0.0:
		tips = "倒下了，%d 秒後在巨獸旁復活" % ceili(sim.down)
	elif sim.night:
		tips = "黑潮來了！守住巨獸。走到巨獸背上的塔位可以蓋塔"
	elif sim.clock < 10.0:
		tips = "快天黑了，回巨獸身邊！"
	else:
		tips = "WASD 移動，武器自動攻擊。靠近發光的晶簇會敲碎它，養分帶回巨獸身邊會自動存進去"
	g.hint.text = tips

	var popup := ""
	if not g.started:
		popup = "巨獸背上（原型）\n\n白天跟著巨獸出去打怪、敲晶簇收集養分\n回到巨獸身邊存養分，走到背上的塔位蓋塔\n晚上黑潮來襲，撐過 %d 個夜晚就贏" % D.NIGHTS_TO_WIN + shop(g)
	elif not sim.picks.is_empty():
		popup = "升級！按數字選一個"
		for i in sim.picks.size():
			var p: String = sim.picks[i]
			var note: String = D.PASSIVES[p] if D.PASSIVES.has(p) else "%s（Lv%d）" % [D.WEAPONS[p], sim.weapons.get(p, 0) + 1]
			popup += "\n%d  %s：%s" % [i + 1, p, note]
	elif sim.state == "won":
		popup = "撐過 %d 個夜晚，過關！" % D.NIGHTS_TO_WIN + result(g)
	elif sim.state == "lost":
		popup = "巨獸倒下了，撐到第 %d 天" % sim.day + result(g)
	g.menu.text = popup
	g.menu_box.visible = popup != ""


static func result(g: Game) -> String:
	return "\n獲得獸骨 %d，共有 %d\n\n按 Enter 回到養成" % [maxi(g.last_reward, 0), g.progress.bones]


# 開場的養成選單：買永久強化、開始戰役
static func shop(g: Game) -> String:
	var text := "\n\n獸骨 %d\n永久強化（按數字購買）" % g.progress.bones
	var i := 1
	for id in D.META:
		var lv: int = g.progress.lv.get(id, 0)
		var price := "已滿級" if lv >= D.META[id].max else "%d 獸骨" % Meta.cost(g.progress, id)
		text += "\n%d  %s Lv%d/%d：%s（%s）" % [i, id, lv, D.META[id].max, D.META[id].note, price]
		i += 1
	return text + "\n\n按 Enter 開始戰役"
