extends PanelContainer
# 招式展示場畫面下方的牌子: 現在是哪一把、幾級、打出多少傷害、下一把是什麼 (規則在 logic/showcase.gd)

const D := preload("res://data.gd")
const Kit := preload("res://view/kit.gd")
const UI := preload("res://view/ui.gd")
const Showcase := preload("res://logic/showcase.gd")
const Sandbox := preload("res://logic/sandbox.gd")

const WIDE := 640.0

var show: Showcase
var pic: Control
var title := Kit.text("", UI.TEXT, UI.GOLD)
var level := Kit.text("", UI.SMALL, UI.BRIGHT)
var about := Kit.text("", UI.SMALL)
var hurt := Kit.text("", UI.SMALL, UI.BRIGHT)
var next := Kit.text("", UI.SMALL, UI.DIM)
var line: Control


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	theme = UI.theme()
	add_theme_stylebox_override("panel", Kit.box(Color(UI.BG, 0.92), UI.BRONZE, 10.0))
	var row := Kit.hbox(14)
	add_child(row)
	pic = Kit.paint(Vector2(64, 64), func(c: Control) -> void:
		if show != null:
			UI.icon(c, show.weapon(), Vector2.ZERO, 64, UI.BRIGHT if show.lv > D.WEAPON_MAX_LV else UI.LINE, show.lv > D.WEAPON_MAX_LV))
	pic.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(pic)
	var col := Kit.vbox(4)
	col.custom_minimum_size.x = WIDE
	row.add_child(col)
	for pair: Array in [[title, level], [about, null], [hurt, next]]:
		var r := Kit.hbox(12)
		r.add_child(pair[0])
		if pair[1] != null:
			r.add_child(Kit.spacer())
			r.add_child(pair[1])
		col.add_child(r)
	line = Kit.paint(Vector2(WIDE, 6), func(c: Control) -> void:
		c.draw_rect(Rect2(0, 0, WIDE, 6), UI.WELL)
		if show != null:
			c.draw_rect(Rect2(0, 0, WIDE * (1.0 if show.paused else clampf(show.t / show.secs, 0.0, 1.0)), 6), UI.DIM if show.paused else UI.GOLD))
	col.add_child(line)


static func label_of(w: String, lv: int) -> String:
	return "%s（%s）" % [D.EVOLVED[w][0], w] if lv > D.WEAPON_MAX_LV else w


static func level_name(lv: int) -> String:
	return "進化" if lv > D.WEAPON_MAX_LV else "%d 級" % lv


func update(room: Vector2) -> void:
	var w := show.weapon()
	title.text = label_of(w, show.lv)
	level.text = "%s　第 %d 把，共 %d 把" % [level_name(show.lv), show.which + 1, D.WEAPONS.size()]
	about.text = D.EVOLVED[w][1] if show.lv > D.WEAPON_MAX_LV else D.WEAPONS[w]
	hurt.text = "傷害 %d，每秒約 %d" % [roundi(show.damage()), roundi(show.damage() / maxf(show.t, 1.0))]
	var to := show.after()
	next.text = "停在這一把" if show.paused else "接著：%s %s" % [D.WEAPONS.keys()[to[0]], level_name(to[1])]
	pic.queue_redraw()
	line.queue_redraw()
	reset_size()
	position = Vector2((room.x - size.x) / 2.0, room.y - size.y - 12.0).round()
