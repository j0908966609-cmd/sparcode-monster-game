extends RefCounted
# 城堡王座廳的文字 (D-077 提議中): 國王照進度說的話、主線走到哪、下一步做什麼。只看資料, 不碰節點、不給獎勵。
# 台詞是 AI 先寫的草稿。國王是誰還沒決定: 不要寫他和先王的關係

const D := preload("res://data.gd")
const Meta := preload("res://logic/meta.gd")
const Talk := preload("res://logic/talk.gd")

const RETURNED := [  # 剛打完一局回來: [條件 (logic/talk.gd 的 matches), 台詞], 從上面開始找第一個符合的
	["ended", "天亮了。今晚讓大家點著燈睡。"],
	["whole", "碎片齊了。王冠是完整的，只剩最後一段路。"],
	["shard", "又一塊碎片回來了。收好它，別讓黑潮聞到。"],
	["won", "你們撐到天亮了。去睡一會，城門我看著。"],
	["boss", "我聽見頭目倒下的聲音了。可惜天還沒亮。"],
	["early", "第一天就折回來不丟臉。人還在，車還能修。"],
	["late", "只差幾個夜晚。下次早一點蓋塔，別等天黑。"],
	["lost", "先把傷養好。黑潮不會走，路也不會。"],
]
const PEOPLE := [  # 救回幾位國民以上說哪一句 (多的先看)
	[10, "每一間屋子都有人住了。這才像一座城。"],
	[5, "廣場上又有人擺攤了。我在這裡聽得到。"],
	[1, "有人回來，就有人修屋頂。再多帶幾個回來。"],
	[0, "屋頂是破的，街上沒有人。先把人帶回來。"],
]
const FALLEN := {  # 打倒過的頭目
	"角獸王": "撞開王城大門的那對角，再也不會動了。",
	"深淵母巢": "深淵母巢倒下以後，地底安靜多了。",
	"酸霧女王": "霧散了。那片田，明年也許種得出東西。",
}


static func saved(progress: Dictionary) -> int:  # 救回幾個人: 一般國民加上有名字的 (獵戶、藥師、老兵…)
	return int(progress.get("citizens", 0)) + progress.get("rescued", []).size()


static func king(progress: Dictionary, last: Dictionary) -> Array:
	var out: Array = []
	for one: Array in RETURNED if not last.is_empty() else []:
		if Talk.matches(one[0], last):
			out.append(one[1])
			break
	for one: Array in PEOPLE:
		if int(progress.get("citizens", 0)) >= one[0]:  # 講的是街上修好多少, 和 D.TOWN_REPAIRS 一樣只算國民
			out.append(one[1])
			break
	var got := Meta.shards(progress)
	if Meta.ended(progress):
		out.append("黑潮退了。其他地方還有人在等戰車。")
	elif got.size() == D.BOSSES.size():
		out.append("遠征路線的盡頭是舊王座。準備好再去。")
	elif got.is_empty():
		out.append("王冠碎成三塊，落在怪物手裡。去拿回來。")
	else:
		out.append(FALLEN[got[int(progress.get("runs", 0)) % got.size()]])  # 打倒過好幾隻: 輪流提
	return out


# 主線的每一步: [文字, 做到了沒]。最後一步等碎片集滿才寫出來
static func steps(progress: Dictionary) -> Array:
	var got := Meta.shards(progress)
	var out: Array = [
		["救回第一位國民", saved(progress) > 0],
		["撐過 %d 個晚上，過關一次" % D.NIGHTS_TO_WIN, int(progress.get("wins", 0)) > 0],
	]
	for b: String in D.BOSSES:
		out.append(["打倒%s，拿回王冠碎片" % b, got.has(b)])
	out.append(["在舊王座打倒空王" if got.size() == D.BOSSES.size() else "？？？", Meta.ended(progress)])
	return out


static func next(progress: Dictionary) -> String:
	if Meta.ended(progress):
		return "主線完成了。想去哪裡就去哪裡"
	if not Meta.has_route(progress):
		return "從城門出城，路上救人，守完 %d 個晚上" % D.NIGHTS_TO_WIN
	if Meta.shards(progress).size() == D.BOSSES.size():
		return "城門選「遠征路線」，一路走到舊王座"
	return "城門選「遠征路線」，走到最後打倒%s" % Meta.route_boss(progress)
