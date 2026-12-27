extends VBoxContainer
# 升級三選一的內容 (view/menu.gd 的 levelup 頁): 單人三張大卡排一排; 多人每人一欄, 各用自己的鍵選。大家都一樣: 遊戲暫停、先跑抽獎動畫再停下來

const D := preload("res://data.gd")
const UI := preload("res://view/ui.gd")
const Kit := preload("res://view/kit.gd")
const Cards := preload("res://view/cards.gd")
const Hud := preload("res://view/hud.gd")
const Draw := preload("res://view/draw.gd")
const Levelup := preload("res://logic/levelup.gd")

const STOPS := [0.45, 0.6, 0.75]  # 三張卡各在第幾秒停下來
const REEL := 12  # 每張卡轉過幾個圖
const WIDTHS := [0.0, 0.0, 400.0, 360.0, 284.0]  # 幾個人玩 → 每一欄的卡片多寬

var g
var cols: Array[VBoxContainer] = []  # 每位玩家一欄
var cards: Array = []  # 每位玩家的三張卡 (選好的人是空的)
var tall := {}  # 第幾位 → 他的卡片疊起來多高 (選好之後這一欄不要縮掉)


func _init(game) -> void:
	g = game
	add_theme_constant_override("separation", 12)
	var row := Kit.hbox(14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(row)
	for who in g.sim.party():
		var col := Kit.vbox(8)
		row.add_child(col)
		cols.append(col)
		cards.append([])
		deal(who)
	level_rows()


# 重發第 who 位玩家的三張卡; 沒有要選的 (選好了) 就寫「選好了」
func deal(who: int) -> void:
	var sim = g.sim
	var col := cols[who]
	for old in col.get_children():
		col.remove_child(old)
		old.queue_free()
	cards[who] = []
	var many: bool = sim.party() > 1
	var keys: Array = Hud.pick_keys(g, 0 if g.no_pad(who) else who)  # 沒手把的由 1P 代選: 寫 1P 的鍵
	if many:
		col.add_child(head(who))
	var opts: Array[String] = sim.offer(who)
	if opts.is_empty():
		var done := Kit.text("選好了", UI.TEXT, UI.DIM)
		done.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		done.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		done.custom_minimum_size = Vector2(WIDTHS[sim.party()], tall.get(who, 300.0))
		col.add_child(done)
		return
	var deck: BoxContainer = Kit.vbox(8) if many else Kit.hbox(14)
	deck.size_flags_vertical = Control.SIZE_EXPAND_FILL  # 每個人的卡片一樣高
	deck.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(deck)
	sim.swap(who)
	var reel: Array = Levelup.pool(sim)
	for i in opts.size():
		var info := Cards.pick_info(sim, opts[i], keys[i], g.progress.get("codex", {}))
		if many:
			info.width = WIDTHS[sim.party()]
		var card := Cards.new(info)
		card.pressed.connect(func() -> void: g.choose_for(who, i))
		if many:
			card.size_flags_vertical = Control.SIZE_EXPAND_FILL
			card.focus_mode = Control.FOCUS_NONE  # 大家同時選: 不用選取框, 各按各的鍵 (滑鼠照樣能點)
		deck.add_child(card)
		cards[who].append(card)
		var ids := []
		for k in REEL:
			ids.append(reel[randi() % reel.size()] if not reel.is_empty() else opts[i])
		card.landed.connect(func() -> void: g.play("reel"))
		card.roll(ids, STOPS[i], g.settings.calm)
	var can := Levelup.can_reroll(sim)
	var left: int = sim.rerolls
	sim.swap(who)
	var again := Button.new()
	again.text = "%s　重抽（剩 %d 次）" % [keys[3], left]
	again.add_theme_font_size_override("font_size", UI.SMALL if many else UI.TEXT)
	again.focus_mode = Control.FOCUS_NONE if many else Control.FOCUS_ALL
	again.disabled = not can  # 重抽出來還是同一組時不能按
	again.pressed.connect(func() -> void: g.choose_for(who, -1))
	col.add_child(again)
	level_rows()
	tall[who] = deck.get_combined_minimum_size().y + 8.0 + again.get_combined_minimum_size().y


# 每個人的第幾張卡都一樣高, 橫著看對得齊
func level_rows() -> void:
	for i in 3:
		var row: Array = cards.filter(func(mine: Array) -> bool: return mine.size() > i).map(func(mine: Array) -> Control: return mine[i])
		var high := 0.0
		for c: Control in row:
			high = maxf(high, Cards.min_height(c.info, c.custom_minimum_size.x))
		for c: Control in row:
			c.custom_minimum_size.y = high


# 每一欄上面: 誰的、還有幾次、沒手把的由誰代選
func head(who: int) -> Label:
	var more: int = g.sim.owed[who] - 1
	var name := "%dP" % (who + 1)
	if g.no_pad(who):
		name = "%dP（1P 代選）" % (who + 1)
	elif more > 0:
		name = "%dP（還有 %d 次）" % [who + 1, more]
	var l := Kit.text(name, UI.TEXT, Draw.PLAYER_COLORS[who])
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func rolling(who: int) -> bool:
	return cards[who].any(func(c) -> bool: return c.rolling())


# 動畫還在跑就按了鍵: 馬上全部停下來給他看
func stop(who: int) -> void:
	for c in cards[who]:
		if c.rolling():
			c.stop()
