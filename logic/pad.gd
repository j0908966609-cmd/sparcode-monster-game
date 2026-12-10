extends RefCounted
# 手把：把搖桿、十字鍵、按鈕換成遊戲裡的動作。這裡只做計算, 讀手把在 game.gd
# 每個函式吃的都是「某一支手把」的數值, 之後多人 (D-019 提議中) 可以一人一支分開算

const DEADZONE := 0.25  # 搖桿推不到這個程度當作沒推 (舊手把放開後不會剛好回到正中間)
const BUILD := {JOY_BUTTON_A: "箭塔", JOY_BUTTON_B: "砲塔", JOY_BUTTON_X: "冰霜塔", JOY_BUTTON_Y: "雷塔", JOY_BUTTON_LEFT_SHOULDER: "毒霧塔", JOY_BUTTON_RIGHT_SHOULDER: "修補塔"}
const DPAD := [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]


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
static func action(button: int, where: String) -> String:
	if where == "play":
		if button == JOY_BUTTON_START:
			return "pause"
		return "build:" + BUILD[button] if BUILD.has(button) else ""
	if button == JOY_BUTTON_A or button in DPAD:  # 目前沒有按鈕被選中, 先選一個, 再按一次才確定
		return "focus"
	if where == "town":
		return "menu" if button == JOY_BUTTON_START else ""
	if where == "levelup":
		return "reroll" if button == JOY_BUTTON_Y else ""
	return "back" if button in [JOY_BUTTON_B, JOY_BUTTON_START] else ""
