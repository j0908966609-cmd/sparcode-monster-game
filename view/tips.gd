extends RefCounted
# 新手提示: 第一次遇到某件事時, 畫面下方出現一句話 (不暫停遊戲)。每句只出現一次, 記在存檔裡; 設定頁可以重置
# 只管畫面上的字, 不影響玩法

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const SAVE := "user://meta.cfg"  # 和 game.gd 同一個檔, 自己用 [tips] 這一段

# 提示的句子。順序就是優先順序: 同時符合好幾個時先講前面的
const ALL := {
	"夜晚": "夜晚：怪會一直來咬巨獸，牠倒下就輸了。守在牠身邊，撐到天亮",
	"黃昏": "快天黑了！回到巨獸身邊，身上的養分記得先存回去",
	"移動": "用 WASD 或方向鍵移動，武器會自己攻擊。白天先跟著巨獸往前走",
	"晶簇": "看到發光的綠色晶簇了嗎？走到它旁邊，英雄會自己把它敲碎",
	"身上養分": "撿到養分了。帶回巨獸身邊，會自動存到牠背上",
	"蓋塔": "背上有養分了：走到巨獸背上的方格，按 1～6 蓋塔，晚上塔會幫你守",
	"共鳴": "巨獸周圍的金色圈是共鳴範圍：待在圈裡，塔和配對的武器會互相加強",
	"升級": "升級了：三張卡選一張。可以拿新武器、把手上的武器升級，或拿被動能力",
	"多人升級": "升級了：看自己角色旁邊的小框，用框裡寫的鍵選一個",
}
const URGENT := ["夜晚", "黃昏"]  # 這兩句等不得: 別的句子講到一半也直接換過去
const SHOW := 8.0  # 一句話顯示幾秒
const GAP := 1.5  # 兩句話之間隔幾秒
const SEE := 380.0  # 晶簇離英雄多近算「看到了」

var seen: Array = []  # 已經講過的
var showing := ""  # 現在顯示的是哪一句 (ALL 的鍵)
var left := 0.0  # 還要顯示幾秒
var wait := 2.0  # 還要等幾秒才講下一句
var keep := true  # 講過的要不要寫進存檔 (測試關掉)


func _init() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE) == OK:
		var got = cfg.get_value("tips", "seen", [])
		if got is Array:
			seen = got


func save() -> void:
	if not keep:
		return
	var cfg := ConfigFile.new()
	cfg.load(SAVE)  # 保留檔案裡其他段落
	cfg.set_value("tips", "seen", seen)
	cfg.save(SAVE)


# 設定頁的「重置新手提示」
func reset() -> void:
	seen = []
	showing = ""
	left = 0.0
	wait = 2.0
	save()


# 現在該講哪一句 (還沒講過、而且條件符合的第一句); 沒有就回傳 ""。升級那兩句由選單和多人的小框自己問 (take)
static func due(s: Sim, seen_ids: Array) -> String:
	if s.state != "play":
		return ""
	for id in ALL:
		if not seen_ids.has(id) and fits(s, id):
			return id
	return ""


static func fits(s: Sim, id: String) -> bool:
	match id:
		"移動":
			return not s.night and s.day == 1
		"晶簇":
			return not s.night and s.crystals.any(func(c: Dictionary) -> bool: return c.pos.distance_to(s.hero) < SEE)
		"身上養分":
			return s.carried > 0
		"蓋塔":
			return s.stored >= cheapest() and s.towers.size() < D.SLOTS.size()
		"共鳴":
			return not s.towers.is_empty()
		"黃昏":
			return not s.night and s.clock < DUSK_WARN
		"夜晚":
			return s.night
		"多人升級":
			return s.party() > 1 and not s.picks.is_empty()
	return false


const DUSK_WARN := 15.0  # 白天剩幾秒開始提醒快天黑 (HUD 的提醒也用這個)


static func cheapest() -> int:
	var low := 9999
	for kind in D.TOWERS:
		low = mini(low, int(D.TOWERS[kind].cost))
	return low


# 每幀呼叫 (只在遊戲真的在跑的時候): 倒數現在這句, 講完隔一下再講下一句
func step(s: Sim, delta: float) -> void:
	var id := due(s, seen)
	if showing != "" and not (URGENT.has(id) and not URGENT.has(showing)):
		left -= delta
		if left <= 0.0:
			showing = ""
			wait = GAP
		return
	wait -= delta
	if wait > 0.0 and showing == "":
		return
	if id != "":
		showing = id
		left = SHOW
		seen.append(id)
		save()


# 這句還沒講過就回傳句子並記成講過 (升級畫面用: 那時遊戲是暫停的, 句子直接寫在畫面上); 講過了回傳 ""
func take(id: String) -> String:
	if seen.has(id):
		return ""
	seen.append(id)
	save()
	return ALL[id]


func text() -> String:
	return ALL.get(showing, "")
