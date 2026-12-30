# 收容所裡救回來的人說的一句話: 看上一局打得怎樣挑 (像 Hades 的對話, 但每人只說一句)。只看資料, 不碰節點
# 台詞是 AI 先寫的草稿, 兩位成員想改直接改 LINES

const D := preload("res://data.gd")
# 每人一串 [條件, 台詞]。條件看上一局 (last): won 過關、boss 打倒頭目、early 第 1 天就輸、late 撐過 3 天以上才輸、lost 輸了; "" 是平常說的。
# shard 剛拿回一塊王冠碎片、whole 剛集滿三塊、ended 剛打倒空王 (D-070 提議中): 這三種只說一次, 有的話先說
const LINES := {
	"獵戶": [
		["shard", "這塊金子上有獸血的味道。牠一直把它藏在身上。"],
		["whole", "碎片拼起來的那一刻，林子裡所有的狼都不叫了。"],
		["ended", "今天早上有鹿走到城門口。牠們不怕了。"],
		["won", "天亮的時候，林子裡的鳥又叫了。好久沒聽到了。"],
		["boss", "那隻大傢伙倒下的聲音，我在破屋裡都聽得到。"],
		["early", "黑潮來得比狼群還快。下次早點回車邊，別貪那幾塊木頭。"],
		["late", "差一點就撐到天亮。我在林子裡等過更長的夜。"],
		["", "我在野外住慣了。破屋擋不住黑潮，但我認得每一條獸徑。"],
		["", "戰車走過的路，草要好幾年才長得回來。"],
		["", "陷阱要放在牠們一定會經過的地方。塔也一樣。"],
	],
	"藥師": [
		["shard", "王冠的碎片……放在藥草旁邊，藥草居然沒有枯。"],
		["whole", "三塊都回來了。那個還沒回來的人，也該回來了。"],
		["ended", "他的手是冷的，但是放開了。這樣就好。"],
		["won", "大家都平安回來了？……那這些藥草就留到下次。"],
		["boss", "頭目身上的傷口，和擄人怪爪子上的毒是同一種顏色。"],
		["lost", "傷口我能治。王國的傷，要靠你們一趟一趟走出去。"],
		["", "多救一個人回來，王城就多點一盞燈。"],
		["", "受了傷別硬撐，退到戰車邊。燈火照得到的地方，比較安全。"],
		["", "被抓走的那幾天，我一直在數夜晚。數到第五個，就不敢再數了。"],
	],
	"老兵": [
		["shard", "我認得這塊金子。加冕那天，我就站在台階下面。"],
		["whole", "那一夜我們都跑了，只有先王沒有出來。陛下，請帶他回家。"],
		["ended", "換班了，老頭子。剩下的夜，我們來守。"],
		["won", "五個晚上。當年王城失守的時候，我們連一晚都沒撐過。"],
		["boss", "砍倒頭目了？好！當年要是有你們，城牆就不會倒。"],
		["lost", "輸一場不算什麼。我們當年輸掉的，是整個王國。"],
		["", "牢籠關不住老骨頭。只是沒想到，救我出來的是一台戰車。"],
		["", "英雄待在戰車旁邊，塔會打得更兇。這是老規矩。"],
		["", "陛下，城牆的每一塊石頭，我都記得原本在哪裡。"],
	],
}


static func matches(cond: String, last: Dictionary) -> bool:
	var won: bool = last.get("won", false)
	var days: int = last.get("days", 0)
	match cond:
		"shard", "whole", "ended":
			return last.get("story", "") == cond
		"won":
			return won
		"boss":
			return last.get("boss", false)
		"early":
			return not won and days <= 1
		"late":
			return not won and days >= 3 and days <= D.NIGHTS_TO_WIN  # 無盡模式走得更遠: 不能說「只差幾個夜晚」
		"lost":
			return not won
	return false


# who 這次要說的話。last 是上一局 ({} = 這次開遊戲還沒打過), turn 用來輪流換句 (出征次數)
static func line(who: String, last: Dictionary, turn: int) -> String:
	var lines: Array = LINES.get(who, [])
	var pool: Array = []
	if last.get("story", "") != "":
		pool = lines.filter(func(row: Array) -> bool: return row[0] == last.story)
	elif not last.is_empty():
		pool = lines.filter(func(row: Array) -> bool: return matches(row[0], last))
	if pool.is_empty():
		pool = lines.filter(func(row: Array) -> bool: return row[0] == "")
	return "" if pool.is_empty() else pool[posmod(turn, pool.size())][1]
