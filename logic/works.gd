extends RefCounted
# 局內工事 (D-028／D-033 提議中): 站在馬車上的木頭石頭堆旁, 按蓋塔的前三個鍵花木頭、石頭修車、加護欄、加塔位。價格和效果在 data.gd 的 WORKS

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")


static func near(s: Sim) -> bool:
	return s.state == "play" and s.down <= 0.0 and s.hero.distance_to(s.beast + D.WORKBENCH) < D.WORK_REACH


# 按了 kind 那座塔的鍵, 現在為什麼做不成; 做得成或這個鍵沒有工事回傳 ""
static func block(s: Sim, kind: String) -> String:
	var work: String = D.WORK_KEYS.get(kind, "")
	if work == "":
		return ""
	if work == "修車" and s.beast_hp >= s.beast_max:
		return "戰車沒有損傷，不用修"
	if work == "護欄" and s.rails >= D.RAIL_MAX:
		return "護欄這局已經加滿 %d 次" % D.RAIL_MAX
	if work == "加塔位" and s.slots >= D.WAGON_SLOTS[s.wagon_lv].size():
		return "塔位已經滿了（戰車 Lv%d 最多 %d 格）" % [s.wagon_lv + 1, s.slots]
	var cost: Array = D.WORKS[work].cost
	return lacks(s, work, cost)


# 木頭、石頭夠不夠付 cost; 夠就回傳 "" (車廂件也用)
static func lacks(s: Sim, what: String, cost: Array) -> String:
	if s.wood < cost[0]:
		return "木頭不夠，%s還差 %d" % [what, cost[0] - s.wood]
	if s.stone < cost[1]:
		return "石頭不夠，%s還差 %d" % [what, cost[1] - s.stone]
	return ""


static func use(s: Sim, kind: String) -> bool:
	var work: String = D.WORK_KEYS.get(kind, "")
	if work == "" or block(s, kind) != "":
		return false
	var cost: Array = D.WORKS[work].cost
	s.wood -= cost[0]
	s.stone -= cost[1]
	match work:
		"修車":
			s.beast_hp = minf(s.beast_max, s.beast_hp + s.beast_max * D.REPAIR)
		"護欄":
			s.rails += 1
			s.beast_max += D.BEAST_HP * D.RAIL_HP
			s.beast_hp += D.BEAST_HP * D.RAIL_HP
		"加塔位":
			s.slots += 1
	s.sounds.append("build")
	return true


# 現在的木頭、石頭夠做至少一項 (新手提示用)
static func affordable(s: Sim) -> bool:
	return D.WORK_KEYS.keys().any(func(kind: String) -> bool: return block(s, kind) == "")  # 光看錢夠不夠的話, 戰車滿血、只夠修車時也會叫人去修
