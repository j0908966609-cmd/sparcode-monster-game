extends RefCounted
# 圖鑑頁 (城鎮 Esc 選單): 拿過的武器、進化過的武器、拿過的被動、打倒過的怪。版面在 view/menu.gd fill_codex
# 記錄在 progress.codex (logic/meta.gd note_codex), 這裡只管每一格寫什麼、畫什麼

const D := preload("res://data.gd")
const UI := preload("res://view/ui.gd")
const Sprites := preload("res://view/sprites.gd")
const Weapons := preload("res://logic/weapons.gd")

const PARTS := [["weapons", "武器"], ["evolved", "進化"], ["passives", "被動"], ["slain", "怪物"]]
# 怪物的說明 (照 logic/enemies.gd 寫的行為)
# 打倒夠多隻 (頭目 1 隻) 才看得到的一段記載: 世界觀的小碎片。AI 先寫的草稿, 想改直接改
const LORE_KILLS := 20
const LORE := {
	"爬行者": "王城陷落那一夜，城牆下爬滿的就是牠們。",
	"重甲": "甲殼上嵌著舊王國士兵的盾牌碎片。",
	"衝鋒者": "只會往前衝。老兵說，閃開比擋住容易。",
	"吐酸者": "酸液燒過的痕跡，至今還留在王城的石階上。",
	"分裂者": "砍成兩半不會死，只會變成兩隻。",
	"自爆蟲": "獵戶說，聽到嘶嘶聲就該跑了。",
	"治療者": "牠們會舔同伴的傷口。黑潮也懂得照顧自己人。",
	"飛蝠": "天一黑就從林子裡湧出來，像一片會動的影子。",
	"鑽地蟲": "戰車的輪子一停，地底就開始震動。",
	"攻城蟲": "牠們丟的不是石頭，是王城倒塌時的碎磚。",
	"角獸王": "黑潮的先鋒。第一個撞開王城大門的，就是那對角。",
	"深淵母巢": "沒人知道牠從哪裡來。只知道牠在，黑潮就不會停。",
	"酸霧女王": "霧散之後，整片田地寸草不生。",
	"空王": "那一夜沒有逃走的先王。王冠碎了，他還坐在王座上等天亮。",
	"角獸": "角獸王倒下後，牠的子嗣混進了黑潮。",
	"竊食蟲": "專偷養分。牠們知道什麼東西能讓戰車繼續走。",
	"爆囊蟲": "囊袋裡的酸，和吐酸者是同一種。",
	"鐵殼蟲": "殼硬到連老兵的劍都會捲刃。",
	"擄人怪": "牠不吃人，只把人帶走。",
}

const NOTES := {
	"爬行者": "最常見的小怪，數量多，會追英雄。",
	"重甲": "血很厚、走得慢，撞到很痛。",
	"衝鋒者": "跑很快，直接衝去咬戰車。",
	"吐酸者": "站在遠處吐酸液。",
	"分裂者": "打死會裂成兩隻爬行者。",
	"自爆蟲": "衝到身邊爆炸。",
	"治療者": "幫附近的怪回血，看到先打牠。",
	"飛蝠": "飛的時候左右晃，夜裡英雄離比較遠也會追過來。",
	"鑽地蟲": "離戰車遠時鑽在地下跑，這時不會被減速和擊退。",
	"攻城蟲": "停在遠處丟石頭砸戰車。",
	"角獸王": "頭目。會沿地上的路線衝撞，撞車會暈；倒下後夜裡混進角獸。",
	"深淵母巢": "頭目。一直生出爬行者。",
	"酸霧女王": "頭目。向四周放一圈酸液。",
	"空王": "最終頭目。血越少，換一種打法。",
	"角獸": "打倒頭目後混進怪群的小型角獸王。",
	"竊食蟲": "摸到英雄就偷走身上的養分，打死會掉回來。",
	"爆囊蟲": "死掉時向四周噴酸液。",
	"鐵殼蟲": "硬殼會擋掉每一下的一部分傷害，小傷害打不痛。",
	"擄人怪": "抓著被擄走的人，打倒就能救回來。",
}


# 這一區有哪些 (照 data.gd 的順序)
static func ids(part: String) -> Array:
	match part:
		"weapons":
			return D.WEAPONS.keys()
		"evolved":
			return D.EVOLVED.keys()
		"passives":
			return D.PASSIVES.keys()
	return D.ENEMIES.keys()


static func has(book: Dictionary, part: String, id: String) -> bool:
	return book.get(part, {}).has(id)


# [收集到幾個, 全部幾個]
static func count(book: Dictionary) -> Array:
	var got := 0
	var all := 0
	for part: Array in PARTS:
		for id in ids(part[0]):
			all += 1
			if has(book, part[0], id):
				got += 1
	return [got, all]


# 選到一格時下面顯示的: {"name": 名字, "body": 說明, "note": 補充 (配對、擊殺數、怎麼拿到)}
# unlocked: 鐵匠鋪解鎖過的武器 (還沒解鎖的不會出現在升級選項, 提示要先去解鎖)
static func entry(book: Dictionary, part: String, id: String, unlocked: Array) -> Dictionary:
	var seen := has(book, part, id)
	match part:
		"weapons":
			if not seen:
				return {"name": "？？？", "body": "還沒拿過的武器。", "note": "先在鐵匠鋪解鎖，升級時才會出現。" if D.UNLOCKS.has(id) and not unlocked.has(id) else "升級時選到就會記下來。"}
			var note := "升到 %d 級、拿被動〈%s〉，開寶箱就進化成〈%s〉。" % [D.WEAPON_MAX_LV, D.EVOLVE_WITH[id], D.EVOLVED[id][0]]
			if int(book.get("hurt", {}).get(id, 0)) > 0:
				note += "　單局最多打出 %s 傷害。" % amount(book.hurt[id])
			return {"name": id, "body": D.WEAPONS[id] + "。", "note": note}
		"evolved":
			var how := "把〈%s〉升到 %d 級、拿被動〈%s〉，再開寶箱。" % [id, D.WEAPON_MAX_LV, D.EVOLVE_WITH[id]]
			if not seen:
				return {"name": "？？？", "body": "還沒進化過的武器。", "note": how if has(book, "weapons", id) else "先拿到對應的武器。"}
			var mixes: Array = book.get("fused", []).filter(func(key: String) -> bool: return id in key.split("＋")).map(func(key: String) -> String: return "〈%s〉" % Weapons.fuse_name(key))  # 合體 (D-062 提議中)
			how += "　合體過：" + "、".join(mixes.slice(0, 5)) + (" 等 %d 種" % mixes.size() if mixes.size() > 5 else "") if not mixes.is_empty() else "　兩把進化武器再開一個寶箱，會合成一格。"
			return {"name": D.EVOLVED[id][0], "body": D.EVOLVED[id][1] + "。", "note": how}
		"passives":
			if not seen:
				return {"name": "？？？", "body": "還沒拿過的被動。", "note": "升級時選到就會記下來。"}
			var pairs := D.EVOLVE_WITH.keys().filter(func(w: String) -> bool: return D.EVOLVE_WITH[w] == id)
			var note := "最多 %d 級。" % D.PASSIVE_MAX_LV
			if not pairs.is_empty():
				note = "能讓" + "".join(pairs.map(func(w: String) -> String: return "〈%s〉" % w)) + "進化。" + note
			return {"name": id, "body": D.PASSIVES[id] + "。", "note": note}
	if not seen:
		return {"name": "？？？", "body": "還沒打倒過的怪。", "note": ""}
	var slain := int(book.slain[id])
	var need: int = 1 if D.ENEMIES[id].get("boss", false) else LORE_KILLS
	var lore: String = LORE.get(id, "") if slain >= need else "（再打倒 %d 隻，解鎖一段記載）" % (need - slain)
	return {"name": id, "body": NOTES.get(id, "") + "\n" + lore, "note": "%s　打倒過 %d 隻。" % [traits(id), slain]}


# 大數字寫成「1.2萬」(結算畫面的傷害也用這個)
static func amount(v: float) -> String:
	if v < 10000.0:
		return str(int(round(v)))
	return "%.1f萬" % (v / 10000.0)


# 怪的血量、速度、咬人多痛, 寫成三級的白話 (實際數字每天會變強, 寫數字反而會誤會)。頭目另外寫
static func traits(id: String) -> String:
	var e: Dictionary = D.ENEMIES[id]
	if e.get("boss", false):
		return "頭目：血量非常多。"
	var hp: float = e.hp
	var speed: float = e.speed
	var hit: float = e.hit
	var parts := PackedStringArray([
		"血量" + ("少" if hp < 20.0 else "中" if hp < 50.0 else "多"),
		"速度" + ("慢" if speed < 50.0 else "中" if speed < 90.0 else "快"),
		"不直接咬人" if hit <= 0.0 else "咬人" + ("輕" if hit < 10.0 else "中" if hit < 18.0 else "重"),
	])
	return "・".join(parts) + "。"


# 一格的圖: 有記錄的照原本的圖示畫, 沒有的畫成暗暗的剪影 (沒有素材圖就畫問號)
static func draw_cell(c: CanvasItem, part: String, id: String, seen: bool, r: Rect2) -> void:
	c.draw_rect(r, UI.WELL)
	var img: Dictionary
	if part == "slain":
		img = Sprites.pick(Sprites.ENEMIES, id)
	elif part == "evolved":
		img = UI.sprite_of(id + "★")
		if img.is_empty():
			img = UI.sprite_of(id)
	else:
		img = UI.sprite_of(id)
	if seen and part != "slain":
		UI.icon(c, id, r.position, r.size.x, UI.LINE, part == "evolved")
		return
	var scale := maxi(1, int((r.size.x - 4.0) / Sprites.CELL))
	if img.is_empty():
		var mark := "？"
		if seen:  # 怪物沒有素材圖 (設定關掉素材圖): 寫名字的第一個字
			mark = id.left(1)
		var size := int(r.size.x * 0.56)
		c.draw_string(UI.font(), r.position + Vector2(0, r.size.y * 0.5 + size * 0.36).round(), TranslationServer.translate(mark), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, size, UI.INK if seen else UI.DIM)
	elif seen:
		Sprites.put(c, img, r.get_center(), false, Color.WHITE, false, scale)
	else:
		Sprites.put(c, img, r.get_center(), false, Color(0.2, 0.17, 0.26), true, scale)
	UI.frame(c, r, UI.LINE, 2.0)
