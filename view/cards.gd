extends Button
# 升級三選一和開寶箱的卡片: 一張卡 = 圖示、名稱、是新的還是升級、這一級會變什麼、和哪種塔共鳴
# 卡片是按鈕: 滑鼠點、鍵盤和手把移過去按確定都可以; 選到的那張邊框變亮、上面多一條金色

const D := preload("res://data.gd")
const UI := preload("res://view/ui.gd")
const Resonance := preload("res://logic/resonance.gd")

const SIZE := Vector2(272, 376)
const SHORT := 268.0  # 開寶箱的卡沒有底下那幾行小字, 矮一點
# 武器每升一級會變什麼 (照 logic/weapons.gd 寫的白話; 沒列到的武器寫「傷害變高」)
const STEP := {
	"飛刀": "傷害變高",
	"旋斧": "傷害變高，斧頭轉的圈變大",
	"落雷": "一次多劈 1 道",
	"火環": "傷害變高，爆開的範圍變大",
	"長矛": "傷害變高，刺得更遠",
	"連鎖閃電": "傷害變高，多跳 1 隻怪",
	"毒池": "毒更痛，毒池變大",
	"寒霜": "傷害變高，範圍變大、怪慢更久",
	"迴旋鏢": "傷害變高，飛得更遠",
	"血鐮": "傷害變高，砍得更遠",
	"隕石": "傷害變高，落點變大",
	"聖光": "傷害變高，範圍變大、幫巨獸補更多血",
}

var info := {}  # 這張卡要畫的內容, 見 pick_info / loot_info
var choosable := true  # 開寶箱的卡只是給人看, 不能選


func _init(card: Dictionary, can_choose := true) -> void:
	info = card
	choosable = can_choose
	custom_minimum_size = SIZE
	if not choosable:
		custom_minimum_size.y = SHORT
		disabled = true  # 手把找「第一顆能按的」時才會跳過卡片, 選到「收下」
		add_theme_stylebox_override("disabled", UI.flat(Color("1d1826"), UI.LINE))
		focus_mode = Control.FOCUS_NONE
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		mouse_entered.connect(grab_focus)  # 滑鼠移上去就等於選到這張: 畫面上永遠只有一張是亮的


# 升級選項 id 的卡片內容。s: sim (已經換成要選的那位玩家), key: 卡片左上角寫的按鍵
static func pick_info(s, id: String, key: String) -> Dictionary:
	var card := {"key": key, "icon": id, "title": id, "notes": [], "gold": false}
	if D.SNACKS.has(id):
		card.kind = "補給"
		card.tag = ""
		card.body = D.SNACKS[id]
		return card
	var weapon: bool = D.WEAPONS.has(id)
	var lv: int = s.weapons.get(id, 0) if weapon else s.passives.get(id, 0)
	var top: int = D.WEAPON_MAX_LV if weapon else D.PASSIVE_MAX_LV
	card.kind = "武器" if weapon else "被動"
	card.new = lv == 0
	card.tag = "新！" if lv == 0 else "Lv%d → %s" % [lv, "滿級" if lv + 1 >= top else "Lv%d" % (lv + 1)]
	if weapon:
		card.body = D.WEAPONS[id] if lv == 0 else step_text(id, lv + 1)
	else:
		card.body = D.PASSIVES[id]
	var kind := Resonance.tower_for(id)  # 共鳴 (實驗): 這把武器配哪種塔
	if kind != "":
		var levels := Resonance.tower_levels(s, id)
		if levels > 0:
			card.notes.append(["◆ 和%s共鳴：巨獸旁傷害 +%d%%" % [kind, roundi(minf(D.RESONANCE_WEAPON_MAX, D.RESONANCE_WEAPON * levels) * 100)], UI.BRIGHT])
		else:
			card.notes.append(["◆ 和%s共鳴（背上還沒蓋）" % kind, UI.DIM])
	var pair := pair_note(s, id)
	if pair[0] != "":
		card.notes.append([pair[0], UI.BRIGHT if pair[1] else UI.DIM])
	return card


# 武器升到 next 級會變什麼
static func step_text(id: String, next: int) -> String:
	if id == "飛刀" and next == 3:
		return "傷害變高，變成一次射 2 把"
	return STEP.get(id, "傷害變高")


# 卡片底下的小字: 這把武器配哪個被動可以進化; 選了就湊齊條件的標出來。回傳 [文字, 要不要標亮]
static func pair_note(s, id: String) -> Array:
	if D.EVOLVE_WITH.has(id) and not s.evolved.has(id):
		var need: String = D.EVOLVE_WITH[id]
		var line := "配〈%s〉可進化成〈%s〉" % [need, D.EVOLVED[id][0]]
		if not s.passives.has(need):
			return [line, false]
		if s.weapons.get(id, 0) + 1 >= D.WEAPON_MAX_LV:
			return ["★ 選了就湊齊：開寶箱進化成〈%s〉" % D.EVOLVED[id][0], true]
		return [line + "（已有〈%s〉，再升到滿級）" % need, false]
	if D.PASSIVES.has(id) and not s.passives.has(id):
		var wants := PackedStringArray()  # 身上哪些武器在等這個被動
		var ready := false
		for w in s.weapons:
			if D.EVOLVE_WITH.get(w, "") == id and not s.evolved.has(w):
				wants.append("〈%s〉" % w)
				ready = ready or s.weapons[w] >= D.WEAPON_MAX_LV
		if not wants.is_empty():
			return ["★ %s進化需要這個%s" % ["、".join(wants), "：選了就湊齊，開寶箱進化！" if ready else ""], true]
	return ["", false]


# 開寶箱拿到的一行 (logic/chest.gd 寫的字: 「飛刀 Lv3」「飛刀 進化成 千刃」「獸骨 +3（帶回城鎮）」, 多人時前面有「2P：」) 的卡片內容
static func loot_info(line: String) -> Dictionary:
	var card := {"key": "", "icon": "", "title": line, "kind": "寶箱", "tag": "", "body": "", "notes": [], "gold": false}
	if line.contains("P："):
		card.key = line.get_slice("：", 0)
		line = line.get_slice("：", 1)
		card.title = line
	if line.contains(" 進化成 "):
		var w := line.get_slice(" 進化成 ", 0)
		card.icon = w
		card.gold = true
		card.title = D.EVOLVED[w][0] if D.EVOLVED.has(w) else line.get_slice(" 進化成 ", 1)
		card.kind = "%s進化了" % w
		card.tag = "進化！"
		card.body = D.EVOLVED[w][1] if D.EVOLVED.has(w) else ""
	elif line.contains(" Lv"):
		var id := line.get_slice(" Lv", 0)
		var lv := int(line.get_slice(" Lv", 1))
		card.icon = id
		card.title = id
		card.kind = "武器" if D.WEAPONS.has(id) else "被動"
		card.tag = "升到 Lv%d" % lv
		card.body = step_text(id, lv) if D.WEAPONS.has(id) else D.PASSIVES.get(id, "")
	elif line.begins_with("獸骨"):
		card.icon = "獸骨"
		card.title = line.get_slice("（", 0)
		card.kind = "武器和被動都滿了"
		card.body = "帶回城鎮，可以在酒館和鐵匠鋪花掉"
	return card


func _draw() -> void:
	var w := size.x
	var lit := choosable and (has_focus() or is_hovered())
	var accent: Color = UI.BRIGHT if info.get("gold", false) else UI.GOLD
	if info.get("gold", false):  # 進化: 整張卡偏金色
		draw_rect(Rect2(Vector2(1, 1), size - Vector2(2, 2)), Color(UI.BRIGHT, 0.10))
		UI.frame(self, Rect2(Vector2.ZERO, size), UI.BRIGHT, 2.0)
	if lit:
		draw_rect(Rect2(Vector2(1, 1), size - Vector2(2, 2)), Color(UI.BRIGHT, 0.06))
		draw_rect(Rect2(2, 2, w - 4, 5), UI.BRIGHT)
	# 左上: 按鍵; 右上: 新的還是升到幾級
	var key: String = info.get("key", "")
	if key != "":
		var box := Rect2(12, 14, maxf(28.0, UI.font().get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 14.0), 28)
		draw_rect(box, UI.WELL)
		UI.frame(self, box, UI.BRIGHT if lit else UI.BRONZE)
		UI.label(self, box.position + Vector2(0, 21), key, 18, UI.BRIGHT if lit else UI.INK, HORIZONTAL_ALIGNMENT_CENTER, box.size.x)
	var tag: String = info.get("tag", "")
	if tag != "":
		var fresh: bool = info.get("new", false) or info.get("gold", false)
		var tw := UI.font().get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 16.0
		var chip := Rect2(w - 12 - tw, 14, tw, 28)
		draw_rect(chip, Color("3a2c14") if fresh else UI.WELL)
		UI.frame(self, chip, UI.BRIGHT if fresh else UI.LINE)
		UI.label(self, chip.position + Vector2(0, 20), tag, 16, UI.BRIGHT if fresh else UI.INK, HORIZONTAL_ALIGNMENT_CENTER, tw)
	# 圖示、名稱、種類
	UI.icon(self, info.get("icon", ""), Vector2(w / 2 - 36, 54), 72, accent if lit or info.get("gold", false) else UI.LINE, info.get("gold", false))
	UI.label(self, Vector2(0, 160), info.get("title", ""), 24, accent if lit or info.get("gold", false) else UI.INK, HORIZONTAL_ALIGNMENT_CENTER, w)
	UI.label(self, Vector2(0, 182), info.get("kind", ""), 14, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER, w)
	# 這一級會變什麼
	draw_multiline_string(UI.font(), Vector2(18, 214), info.get("body", ""), HORIZONTAL_ALIGNMENT_CENTER, w - 36, 17, 3, UI.INK)
	# 底下: 共鳴、進化配對
	var notes: Array = info.get("notes", [])
	if not notes.is_empty():
		draw_rect(Rect2(18, 274, w - 36, 1), UI.LINE)
	var y := 296.0
	for note: Array in notes:
		draw_multiline_string(UI.font(), Vector2(16, y), note[0], HORIZONTAL_ALIGNMENT_LEFT, w - 32, 14, 2, note[1])
		y += UI.font().get_multiline_string_size(note[0], HORIZONTAL_ALIGNMENT_LEFT, w - 32, 14, 2).y + 3.0
