extends Button
# 升級三選一和開寶箱的卡片: 一張卡 = 圖示、名稱、是新的還是升級、這一級會變什麼; 有共鳴或進化配對才多一兩行
# 卡片是按鈕: 滑鼠點、鍵盤和手把移過去按確定都可以; 選到的那張邊框變亮、上面多一條金色

const D := preload("res://data.gd")
const UI := preload("res://view/ui.gd")
const Kit := preload("res://view/kit.gd")
const Resonance := preload("res://logic/resonance.gd")
const LevelUp := preload("res://logic/levelup.gd")
const Weapons := preload("res://logic/weapons.gd")

const SIZE := Vector2(272, 376)  # 寬度固定; 高度照內容算 (min_height), 同一排的卡會被撐成一樣高
const SHORT := 272.0  # 最矮多高 (只有圖示、名稱、一行字的卡)
const BODY_Y := 198.0  # 「這一級會變什麼」第一行的位置
const PIXEL := preload("res://view/pixelbox.gd")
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
	"聖光": "傷害變高，範圍變大、幫戰車回更多血",
	"十字弩": "傷害變高，射得更遠",
	"震地錘": "傷害變高，範圍變大、怪停更久",
	"旋風": "傷害變高，範圍變大",
}

var info := {}  # 這張卡要畫的內容, 見 pick_info / loot_info
var choosable := true  # 開寶箱的卡只是給人看, 不能選


func _init(card: Dictionary, can_choose := true) -> void:
	info = card
	choosable = can_choose
	custom_minimum_size = Vector2(SIZE.x, min_height(info, SIZE.x))
	if not choosable:
		disabled = true  # 手把找「第一顆能按的」時才會跳過卡片, 選到「收下」
		add_theme_stylebox_override("disabled", UI.flat(Color("1d1826"), UI.LINE))
		focus_mode = Control.FOCUS_NONE
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		mouse_entered.connect(grab_focus)  # 滑鼠移上去就等於選到這張: 畫面上永遠只有一張是亮的


# 升級選項 id 的卡片內容。s: sim (已經換成要選的那位玩家), key: 卡片左上角寫的按鍵
# book: 圖鑑 (progress.codex); 給了的話, 以前從沒拿過的武器、被動標「第一次拿到」
static func pick_info(s, id: String, key: String, book := {}) -> Dictionary:
	var card := {"key": key, "icon": id, "title": id, "notes": [], "gold": false}
	if D.SNACKS.has(id):
		card.tag = ""
		card.body = D.SNACKS[id]
		return card
	var weapon: bool = D.WEAPONS.has(id)
	var lv: int = s.weapons.get(id, 0) if weapon else s.passives.get(id, 0)
	var top: int = D.WEAPON_MAX_LV if weapon else D.PASSIVE_MAX_LV
	card.new = lv == 0
	card.first = lv == 0 and first_time(book, id)
	card.tag = ("第一次拿到" if card.first else "新武器" if weapon else "新被動") if lv == 0 else "Lv%d → %s" % [lv, "滿級" if lv + 1 >= top else "Lv%d" % (lv + 1)]
	if weapon:
		card.body = D.WEAPONS[id] if lv == 0 else step_text(id, lv + 1)
	else:
		card.body = D.PASSIVES[id]
		var change := passive_change(s, id)
		if change != "":
			card.notes.append([change, UI.INK])
	var kind := Resonance.tower_for(id)  # 共鳴 (實驗): 這把武器配哪種塔
	if kind != "":
		var levels := Resonance.tower_levels(s, id)
		if levels > 0:
			card.notes.append(["◆ 和%s共鳴，傷害 +%d%%" % [kind, roundi(minf(D.RESONANCE_WEAPON_MAX, D.RESONANCE_WEAPON * levels) * 100)], UI.BRIGHT])
		else:
			card.notes.append(["◆ 蓋%s可以共鳴" % kind, UI.DIM])
	var pair := pair_note(s, id)
	if pair[0] != "":
		card.notes.append([pair[0], UI.BRIGHT if pair[1] else UI.DIM])
	var into := fuse_into(s, id)
	if into != "":
		card.notes.append([into, UI.DIM])
	return card


# 合體 (D-062 提議中): 身上有一把進化過的在等另一把, 這把武器進化後能和它合成什麼; 不能就是 ""
static func fuse_into(s, id: String) -> String:
	var waiting := Weapons.loose(s)
	if not D.WEAPONS.has(id) or waiting.size() != 1 or s.evolved.has(id) or not (s.passives.has(D.EVOLVE_WITH[id]) or LevelUp.can_take_passive(s, D.EVOLVE_WITH[id])):
		return ""
	return "進化後和〈%s〉合成〈%s〉，空出一格" % [D.EVOLVED[waiting[0]][0], Weapons.fuse_name(Weapons.fuse_key(id, waiting[0]))]


# 被動卡片多一行「現在 → 選了之後」, 例如「傷害 +15% → +30%」。
# 真的套一次 LevelUp.add_passive 再還原, 數字和實際效果一定一樣 (局外強化、救回的人加的都算進去)
const CHANGE_KEYS := ["passives", "power", "hero_speed", "magnet", "armor", "haste", "regen", "hero_max", "hero_hp", "rerolls", "tower_power", "beast_max", "beast_hp"]


static func passive_change(s, id: String) -> String:
	if not D.PASSIVES.has(id):
		return ""
	var keep := {}
	for k in CHANGE_KEYS:
		keep[k] = s.get(k).duplicate() if k == "passives" else s.get(k)
	var before := stat_of(s, id)
	LevelUp.add_passive(s, id)
	var after := stat_of(s, id)
	for k in CHANGE_KEYS:
		if k == "passives":  # 同一個字典改回原樣 (多人時 swap 換的是這個字典本身)
			s.passives.clear()
			s.passives.merge(keep[k])
		else:
			s.set(k, keep[k])
	if before.is_empty():
		return ""
	return "%s %s → %s" % [before[0], before[1], after[1]]


# 一個被動管的那項能力現在是多少: [名字, 數值的寫法]
static func stat_of(s, id: String) -> Array:
	var pct := func(x: float) -> int: return roundi(x * 100.0)
	match id:
		"力量":
			return ["傷害", "%+d%%" % pct.call(s.power - 1.0)]
		"腳程":
			return ["移動速度", "%+d%%" % pct.call(s.hero_speed / D.HEROES[s.hero_kind].speed - 1.0)]
		"磁力":
			return ["撿東西範圍", "%+d" % roundi(s.magnet - D.MAGNET)]
		"護甲":
			return ["受到的傷害", "-%d%%" % pct.call(s.armor)]
		"急速":
			return ["武器冷卻快", "%d%%" % pct.call(s.haste - 1.0)]
		"回復":
			return ["每秒回血", "%s" % (str(roundi(s.regen)) if is_equal_approx(s.regen, roundf(s.regen)) else "%.1f" % s.regen)]
		"體魄":
			return ["血量上限", str(roundi(s.hero_max))]
		"專注":
			return ["這局還能重抽", "%d 次" % s.rerolls]
		"築塔":
			return ["塔的傷害", "%+d%%" % pct.call(s.tower_power)]
		"守護":
			return ["戰車血量上限", str(roundi(s.beast_max))]
	return []


# 圖鑑裡從來沒記過這把武器或這個被動 (沒給圖鑑就當成不知道, 不標)
static func first_time(book: Dictionary, id: String) -> bool:
	if book.is_empty():
		return false
	var part := "weapons" if D.WEAPONS.has(id) else "passives"
	return not book.get(part, []).has(id)


# 武器升到 next 級會變什麼
static func step_text(id: String, next: int) -> String:
	if id == "飛刀" and next == 3:
		return "傷害變高，一次射 2 把"
	return STEP.get(id, "傷害變高")


# 卡片底下那一行: 這把武器配哪個被動可以進化; 選了就湊齊條件的標出來。回傳 [文字, 要不要標亮]
static func pair_note(s, id: String) -> Array:
	if D.EVOLVE_WITH.has(id) and not s.evolved.has(id):
		var need: String = D.EVOLVE_WITH[id]
		if not s.passives.has(need):
			if not LevelUp.can_take_passive(s, need):
				return ["被動欄滿了，這局不能進化", false]  # 拿不到那個被動了, 不要再叫人去配
			return ["配〈%s〉可以進化" % need, false]
		if s.weapons.get(id, 0) + 1 >= D.WEAPON_MAX_LV:
			return ["★ 選它，開寶箱就進化", true]
		return ["升到滿級就能進化", false]
	if D.PASSIVES.has(id) and not s.passives.has(id):
		var wants := PackedStringArray()  # 身上哪些武器在等這個被動
		var ready := false
		for w in s.weapons:
			if D.EVOLVE_WITH.get(w, "") == id and not s.evolved.has(w):
				wants.append("〈%s〉" % w)
				ready = ready or s.weapons[w] >= D.WEAPON_MAX_LV
		if not wants.is_empty():
			return ["★ 選它，%s開寶箱就進化" % "、".join(wants) if ready else "★ %s進化要靠它" % "、".join(wants), true]
	return ["", false]


# 開寶箱拿到的一行 (logic/chest.gd 寫的字: 「飛刀 Lv3」「飛刀 進化成 千刃」「落雷＋飛刀 合體成 雷刃」「獸骨 +3（帶回城鎮）」, 多人時前面有「2P：」) 的卡片內容
static func loot_info(line: String) -> Dictionary:
	var card := {"key": "", "icon": "", "title": line, "tag": "", "body": "", "notes": [], "gold": false}
	if line.contains("P："):
		card.key = line.get_slice("：", 0)
		line = line.get_slice("：", 1)
		card.title = line
	if line.contains(" 合體成 "):
		card.icon = line.get_slice(" 合體成 ", 0)
		card.gold = true
		card.title = line.get_slice(" 合體成 ", 1)
		card.tag = "合體！"
		card.body = "〈%s〉和〈%s〉合成一格，兩種攻擊都留著" % Array(card.icon.split("＋")).map(func(w: String) -> String: return D.EVOLVED[w][0])
		card.notes.append(["★ 空出一格，升級時可以再拿一把新武器", UI.BRIGHT])
	elif line.contains(" 進化成 "):
		var w := line.get_slice(" 進化成 ", 0)
		card.icon = w
		card.gold = true
		card.title = D.EVOLVED[w][0] if D.EVOLVED.has(w) else line.get_slice(" 進化成 ", 1)
		card.tag = "進化！"
		card.body = D.EVOLVED[w][1] if D.EVOLVED.has(w) else ""
	elif line.contains(" Lv"):
		var id := line.get_slice(" Lv", 0)
		var lv := int(line.get_slice(" Lv", 1))
		card.icon = id
		card.title = id
		card.tag = "升到 Lv%d" % lv
		card.body = step_text(id, lv) if D.WEAPONS.has(id) else D.PASSIVES.get(id, "")
	elif line.begins_with("獸骨"):
		card.icon = "獸骨"
		card.title = line.get_slice("（", 0)
		card.body = "武器和被動都滿了，改拿獸骨"
	return card


# 內容要多高: 名稱下面那段字有幾行、底下有沒有共鳴或進化配對。沒有配對的卡不再留一大段空白
static func min_height(card: Dictionary, w: float) -> float:
	var y := notes_top(card, w)
	var notes: Array = card.get("notes", [])
	if notes.is_empty():
		return maxf(SHORT, y)
	y += 24.0
	for note: Array in notes:
		y += UI.font().get_multiline_string_size(TranslationServer.translate(note[0]), HORIZONTAL_ALIGNMENT_LEFT, w - 32, UI.SMALL, 2).y + 4.0
	return maxf(SHORT, ceilf(y / 4.0) * 4.0 + 12.0)


# 分隔線的位置 (說明字的最後一行下面)
static func notes_top(card: Dictionary, w: float) -> float:
	var body: String = TranslationServer.translate(card.get("body", ""))  # 畫的是翻譯過的字, 大小也要照它算
	var h := 0.0
	if body != "":
		h = UI.font().get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_CENTER, w - 32, UI.TEXT, 3).y
	return BODY_Y + h - 6.0


func _draw() -> void:
	var w := size.x
	var lit := choosable and (has_focus() or is_hovered())
	var accent: Color = UI.BRIGHT if info.get("gold", false) else UI.GOLD
	var p := PIXEL.P
	if info.get("gold", false):  # 進化: 整張卡偏金色
		draw_rect(Rect2(Vector2(p * 2, p * 2), size - Vector2(p * 4, p * 4)), Color(UI.BRIGHT, 0.10))
		PIXEL.notched(get_canvas_item(), Rect2(Vector2.ZERO, size), UI.BRIGHT, p)
	if lit:  # 選到的卡: 框裡面上緣一條兩格高的金邊
		draw_rect(Rect2(Vector2(p * 2, p * 2), size - Vector2(p * 4, p * 4)), Color(UI.BRIGHT, 0.06))
		draw_rect(Rect2(p * 2, p * 2, w - p * 4, p * 2), UI.BRIGHT)
	# 左上: 按鍵; 右上: 新的還是升到幾級
	var key: String = info.get("key", "")
	if key != "":
		var box := Rect2(12, 12, maxf(30.0, UI.font().get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.TEXT).x + 14.0), 30)
		PIXEL.paint(get_canvas_item(), box, UI.WELL, UI.BRIGHT if lit else UI.BRONZE)
		UI.label(self, box.position + Vector2(0, 22), key, UI.TEXT, UI.BRIGHT if lit else UI.INK, HORIZONTAL_ALIGNMENT_CENTER, box.size.x)
	var right := size.x - 12.0
	var cost: Array = info.get("price", [])  # 車廂件: 右上角是木頭、石頭各要幾個
	for i in range(cost.size() - 1, -1, -1):
		if cost[i] > 0:
			right -= Kit.draw_amount(self, ["木頭", "石頭"][i], cost[i], Vector2(right, 24), UI.BRIGHT, true) + 14.0
	var tag: String = TranslationServer.translate(info.get("tag", ""))
	if tag != "":
		var fresh: bool = info.get("new", false) or info.get("gold", false)
		var tw := UI.font().get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x + 16.0
		var chip := Rect2(w - 12 - tw, 12, tw, 30)
		PIXEL.paint(get_canvas_item(), chip, Color("3a2c14") if fresh else UI.WELL, UI.BRIGHT if fresh else UI.LINE)
		UI.label(self, chip.position + Vector2(0, 21), tag, UI.SMALL, UI.BRIGHT if fresh else UI.INK, HORIZONTAL_ALIGNMENT_CENTER, tw)
	# 圖示、名稱
	var icon: String = info.get("icon", "")
	if "＋" in icon:  # 合體: 哪兩把 → 合成的那一格
		for i in 2:
			UI.icon(self, icon.get_slice("＋", i), Vector2(w / 2 - 114 + i * 64, 68), 40, UI.GOLD, true)
			UI.label(self, Vector2(w / 2 - 82 + i * 64, 96), "＋" if i == 0 else "→", UI.TEXT, UI.INK, HORIZONTAL_ALIGNMENT_CENTER, 40)
		UI.icon(self, icon, Vector2(w / 2 + 16, 52), 72, UI.BRIGHT)
	else:
		UI.icon(self, icon, Vector2(w / 2 - 36, 52), 72, accent if lit or info.get("gold", false) else UI.LINE, info.get("gold", false))
	UI.label(self, Vector2(0, 162), info.get("title", ""), UI.HEAD, accent if lit or info.get("gold", false) else UI.INK, HORIZONTAL_ALIGNMENT_CENTER, w)
	# 這一級會變什麼
	draw_multiline_string(UI.font(), Vector2(16, BODY_Y), TranslationServer.translate(info.get("body", "")), HORIZONTAL_ALIGNMENT_CENTER, w - 32, UI.TEXT, 3, UI.INK)
	# 底下: 共鳴、進化配對 (有才畫), 緊接在說明字下面
	var notes: Array = info.get("notes", [])
	var top := notes_top(info, w)
	if not notes.is_empty():
		draw_rect(Rect2(16, top, w - 32, p), UI.LINE)
	var y := top + 24.0
	for note: Array in notes:
		draw_multiline_string(UI.font(), Vector2(16, y), TranslationServer.translate(note[0]), HORIZONTAL_ALIGNMENT_LEFT, w - 32, UI.SMALL, 2, note[1])
		y += UI.font().get_multiline_string_size(TranslationServer.translate(note[0]), HORIZONTAL_ALIGNMENT_LEFT, w - 32, UI.SMALL, 2).y + 4.0
