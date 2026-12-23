extends RefCounted
# 手把：把搖桿、十字鍵、按鈕換成遊戲裡的動作。這裡只做計算, 讀手把在 game.gd
# 每個函式吃的都是「某一支手把」的數值, 之後多人 (D-019 提議中) 可以一人一支分開算

const DEADZONE := 0.25  # 搖桿推不到這個程度當作沒推 (舊手把放開後不會剛好回到正中間)
const BUILD := {JOY_BUTTON_A: "箭塔", JOY_BUTTON_B: "砲塔", JOY_BUTTON_X: "冰霜塔", JOY_BUTTON_Y: "雷塔", JOY_BUTTON_LEFT_SHOULDER: "毒霧塔", JOY_BUTTON_RIGHT_SHOULDER: "修補塔"}
const DPAD := [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]
# 設定裡可以改蓋塔鈕 (所有手把共用一組): 塔 → 按鈕。Start 和十字鍵不能拿去綁 (暫停、選單要用)
const DEFAULT_KEYS := {"箭塔": JOY_BUTTON_A, "砲塔": JOY_BUTTON_B, "冰霜塔": JOY_BUTTON_X, "雷塔": JOY_BUTTON_Y, "毒霧塔": JOY_BUTTON_LEFT_SHOULDER, "修補塔": JOY_BUTTON_RIGHT_SHOULDER}
const NAMES := {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3", JOY_BUTTON_BACK: "Back"}  # 能綁的鈕和畫面上寫的名字


static func label(button: int) -> String:
	return NAMES.get(button, "?")


# 存檔裡的蓋塔鈕: 不認得的、不能綁的、兩種塔搶同一顆的, 都用預設
static func clean(raw: Variant) -> Dictionary:
	var out := DEFAULT_KEYS.duplicate()
	if raw is Dictionary:
		for tower: String in DEFAULT_KEYS:
			var b = raw.get(tower)
			if b is int and NAMES.has(b):
				out[tower] = b
	var taken := out.values()
	for tower: String in out:
		if taken.count(out[tower]) > 1:
			out[tower] = DEFAULT_KEYS[tower]
	return out


# 把 tower 改成 button; 別的塔正在用這顆的話, 兩個互換 (和鍵盤改鍵一樣)
static func bind(keys: Dictionary, tower: String, button: int) -> void:
	for other: String in keys:
		if other != tower and keys[other] == button:
			keys[other] = keys[tower]
	keys[tower] = button


# 塔 → 按鈕 換成 按鈕 → 塔 (action 用)
static func towers(keys: Dictionary) -> Dictionary:
	var out := {}
	for tower: String in keys:
		out[keys[tower]] = tower
	return out


# 多人這一局的手把座位 (哪支手把 device → 第幾位玩家)。owners 是發手把的順序 (game.gd pad_owners)。
# 已經有座位的手把不動: 別人的手把拔掉, 自己的還是自己的 (不能照「接著的手把裡排第幾支」算, 前面的一拔後面的全部換人)。
# 拔掉的手把座位先留著, 插回來還是同一個人; 新接上的手把補給現在沒有手把的人 (照 owners 的順序)
static func seat(seats: Dictionary, pads: Array, owners: Array) -> Dictionary:
	var out := {}
	for d in seats:
		if owners.has(seats[d]):
			out[d] = seats[d]
	for d in pads:
		if out.has(d):
			continue
		var held: Array = []  # 現在手上有手把的人
		for k in out:
			if pads.has(k):
				held.append(out[k])
		for who in owners:
			if held.has(who):
				continue
			for k in out.keys():  # 他原本那支拔掉了: 座位讓給新的這支
				if out[k] == who:
					out.erase(k)
			out[d] = who
			break
	return out


# 搖桿: 死區以內算 0, 以外從 0 平滑到 1 (輕推慢走, 推到底全速)
static func stick(raw: Vector2, dead := DEADZONE) -> Vector2:
	var amount := raw.length()
	if amount <= dead:
		return Vector2.ZERO
	return raw / amount * minf((amount - dead) / (1.0 - dead), 1.0)


# 一支手把的移動方向: 搖桿加十字鍵
static func move(raw: Vector2, dpad: Vector2) -> Vector2:
	return (stick(raw) + dpad).limit_length(1.0)


# 鍵盤和手把合起來的移動方向, 長度最多 1 (斜走不會比較快)
static func merge(keys: Vector2, pads: Array) -> Vector2:
	var total := keys.normalized()
	for p: Vector2 in pads:
		total += p
	return total.limit_length(1.0)


const NO_PICK := -2


# 多人升級時 (D-019 提議中) 這顆按鈕選第幾個選項: A B X = 0 1 2, Y = -1 重抽, 其他 = NO_PICK
static func pick(button: int) -> int:
	return {JOY_BUTTON_A: 0, JOY_BUTTON_B: 1, JOY_BUTTON_X: 2, JOY_BUTTON_Y: -1}.get(button, NO_PICK)


# 沒被選單按鈕吃掉的手把按鈕要做什麼。where: "play" 戰鬥中、"town" 城鎮、"levelup" 升級三選一、其他 = 一般選單頁
# 回傳 "pause" 暫停、"menu" 開城鎮選單、"back" 返回、"reroll" 重抽、"focus" 選到第一個按鈕、"build:塔名"、"" 不做事
static func action(button: int, where: String, build := BUILD) -> String:
	if where == "play":
		if button == JOY_BUTTON_START:
			return "pause"
		return "build:" + build[button] if build.has(button) else ""
	if button == JOY_BUTTON_A or button in DPAD:  # 目前沒有按鈕被選中, 先選一個, 再按一次才確定
		return "focus"
	if where == "town":
		return "menu" if button == JOY_BUTTON_START else ""
	if where == "levelup":
		return "reroll" if button == JOY_BUTTON_Y else ""
	return "back" if button in [JOY_BUTTON_B, JOY_BUTTON_START] else ""
