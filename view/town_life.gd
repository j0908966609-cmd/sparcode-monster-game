extends RefCounted
# 王城裡的居民、鳥、煙、水 (view/town.gd 畫)。全部是「第幾秒 -> 在哪裡、做什麼」的算式, 不用記狀態。
# 居民照王城的時鐘過日子 (logic/calendar.gd): 起床、走去上工、做幾輪 DAYS 的工作、晚上去坐坐、回家睡覺。
# 座標是底圖的原生像素 (640×400), 對著 assets/town_hub 的圖一點一點量的: 換底圖要重量。圖由 assets/town_hub/make_life.py 產生。

const Calendar := preload("res://logic/calendar.gd")
const SIZES := [17, 15, 13, 10, 8]  # 五種身高各有一張圖 (hub_folk0～4): 遠的人換小張的, 不縮放, 像素才一樣大
const SIZE_FROM := [265.0, 222.0, 196.0, 172.0, 0.0]  # 站在 y 多低的地方用哪一張
const ROLES := {"國民": 0, "遊民": 2, "士兵": 3, "獵戶": 4, "藥師": 5, "老兵": 6, "農夫": 7, "礦工": 8, "工匠": 9, "伐木工": 10, "採石工": 11}  # 圖上第幾排 (第 1 排是換了衣服的國民)
const FRAMES := 66  # 圖上一排幾格
const POSES := {  # 動作: [從第幾格開始, 幾格, 一秒換幾格 (走路類是照走的距離換, 這裡寫 0)]
	"walk": [0, 4, 0.0], "log": [4, 4, 0.0], "bucket": [8, 4, 0.0], "basket": [12, 4, 0.0], "barrow": [16, 4, 0.0], "march": [20, 4, 0.0],
	"stand": [24, 2, 0.5], "guard": [26, 2, 0.4], "talk": [28, 4, 1.6], "drink": [32, 4, 1.1], "hammer": [36, 4, 5.0], "swing": [40, 4, 4.0],
	"saw": [44, 4, 5.0], "rope": [48, 4, 3.0], "climb": [52, 4, 0.0], "mend": [56, 4, 5.0], "sit": [60, 2, 0.4], "sweep": [62, 4, 4.0],
}
const SPEED := {"climb": 6.0, "log": 8.0, "bucket": 9.0, "barrow": 8.0}  # 原生像素／秒 (近處); 其他 11
const DEPTH := {"酒館": 290.0, "收容所": 233.0, "城牆": 290.0}  # 人在屋頂、牆上時算站在多遠: 房子腳下的 y, 不然爬高會變小
const FRONT := {"城堡": 132.0, "城牆": 268.0, "收容所": 231.0, "伐木場": 215.0, "城門": 292.0, "酒館": 285.0, "戰車工坊": 325.0, "鐵匠鋪": 340.0, "採石場": 345.0}  # 腳比這低的人站在房子前面, 其他的被房子擋住

# 每個人的一天: 沿著點走, 走到就做事。
#   at 走到哪; go 這一段怎麼走 (沒寫 = walk); on 這一段在誰的屋頂或牆上; do 到了做什麼、sec 幾秒、face 面向 (1 右、-1 左); in 進到屋裡看不見; cover 前面有東西擋著 (hub_stall 攤子、hub_rail 木橋的欄杆)
#   back: 走到底之後原路走回來 (路上不再停); home: 回程怎麼走 (去的時候扛東西, 回來空手)
#   need: 建築要幾級才有這份工作
const DAYS := {
	"打鐵": {"stops": [
		{"at": Vector2(317, 363), "do": "hammer", "sec": 13.0, "face": -1},
		{"at": Vector2(287, 364), "do": "saw", "sec": 5.0, "face": -1},  # 夾著鐵條伸進爐子
		{"at": Vector2(256, 368), "do": "talk", "sec": 3.0, "face": -1},  # 水桶邊淬火
	]},
	"掃煙囪": {"back": true, "stops": [
		{"at": Vector2(206, 290), "do": "stand", "sec": 7.0, "face": 1, "in": true},
		{"at": Vector2(223, 291), "do": "stand", "sec": 1.5, "face": 1},
		{"at": Vector2(223, 259), "go": "climb", "on": "酒館"},  # 梯子
		{"at": Vector2(223, 251), "go": "climb", "on": "酒館"},  # 從門前的雨棚跨上大屋頂
		{"at": Vector2(198, 250), "on": "酒館"},  # 沿屋簷走, 繞過小閣樓的窗
		{"at": Vector2(195, 240), "on": "酒館", "do": "sweep", "sec": 12.0, "face": -1},
		{"at": Vector2(200, 229), "on": "酒館", "do": "sit", "sec": 16.0, "face": -1},  # 坐在屋脊看夕陽
	]},
	"修屋瓦": {"back": true, "need": {"收容所": 1}, "stops": [
		{"at": Vector2(251, 232), "do": "stand", "sec": 6.0, "face": 1, "in": true},
		{"at": Vector2(264, 234), "do": "stand", "sec": 1.5, "face": 1},
		{"at": Vector2(264, 202), "go": "climb", "on": "收容所"},
		{"at": Vector2(250, 197), "on": "收容所", "do": "mend", "sec": 9.0, "face": -1},
		{"at": Vector2(232, 188), "on": "收容所", "do": "mend", "sec": 11.0, "face": -1},
	]},
	"擺攤": {"stops": [
		{"at": Vector2(283, 256), "do": "talk", "sec": 11.0, "face": -1, "cover": "hub_stall"},
		{"at": Vector2(291, 256), "do": "stand", "sec": 6.0, "face": 1, "cover": "hub_stall"},
	]},
	"打水": {"stops": [
		{"at": Vector2(344, 263), "do": "rope", "sec": 9.0, "face": -1},
		{"at": Vector2(338, 273), "go": "bucket"},
		{"at": Vector2(300, 272), "go": "bucket"},
		{"at": Vector2(262, 268), "go": "bucket"},
		{"at": Vector2(246, 280), "go": "bucket"},
		{"at": Vector2(226, 291), "go": "bucket"},
		{"at": Vector2(207, 290), "go": "bucket", "do": "stand", "sec": 5.0, "face": 1, "in": true},
		{"at": Vector2(226, 291)},
		{"at": Vector2(246, 280)},
		{"at": Vector2(262, 268)},
		{"at": Vector2(300, 272)},
		{"at": Vector2(338, 273)},
	]},
	"巡牆": {"back": true, "stops": [  # 在垛口後面走, 只露出上半身; 兩頭走進塔裡
		{"at": Vector2(52, 215), "go": "march", "on": "城牆", "do": "guard", "sec": 5.0, "face": 1},
		{"at": Vector2(89, 215), "go": "march", "on": "城牆", "do": "guard", "sec": 8.0, "face": -1},
		{"at": Vector2(131, 215), "go": "march", "on": "城牆", "do": "guard", "sec": 5.0, "face": 1},
	]},
	"守城門": {"back": true, "stops": [
		{"at": Vector2(112, 303), "do": "guard", "sec": 22.0, "face": -1},
		{"at": Vector2(98, 303), "go": "march", "do": "talk", "sec": 5.0, "face": -1},
		{"at": Vector2(126, 312), "go": "march"},
		{"at": Vector2(160, 310), "go": "march", "do": "guard", "sec": 6.0, "face": 1},
	]},
	"去城堡": {"back": true, "stops": [
		{"at": Vector2(306, 269), "do": "talk", "sec": 6.0, "face": -1},
		{"at": Vector2(338, 272)},
		{"at": Vector2(345, 258)},
		{"at": Vector2(345, 236)},
		{"at": Vector2(358, 224)},
		{"at": Vector2(388, 219)},
		{"at": Vector2(414, 211)},
		{"at": Vector2(436, 203)},
		{"at": Vector2(453, 194)},
		{"at": Vector2(461, 184)},
		{"at": Vector2(462, 172)},
		{"at": Vector2(484, 164)},
		{"at": Vector2(514, 157)},
		{"at": Vector2(534, 151)},
		{"at": Vector2(533, 145)},
		{"at": Vector2(514, 139), "do": "stand", "sec": 6.0, "face": 1},
	]},
	"獵人回城": {"stops": [
		{"at": Vector2(112, 269), "do": "stand", "sec": 9.0, "face": -1, "in": true},  # 城門右邊的柱子後面 (出城去了)
		{"at": Vector2(98, 271)},
		{"at": Vector2(84, 278)},
		{"at": Vector2(77, 286)},
		{"at": Vector2(86, 296)},
		{"at": Vector2(104, 305)},
		{"at": Vector2(130, 312)},
		{"at": Vector2(170, 307)},
		{"at": Vector2(210, 296)},
		{"at": Vector2(240, 284)},
		{"at": Vector2(256, 272)},
		{"at": Vector2(271, 265), "go": "basket", "do": "talk", "sec": 9.0, "face": 1},  # 賣皮毛
		{"at": Vector2(256, 272)},
		{"at": Vector2(236, 287)},
		{"at": Vector2(207, 292), "do": "stand", "sec": 10.0, "face": -1, "in": true},  # 酒館
		{"at": Vector2(196, 299)},
		{"at": Vector2(170, 307)},
		{"at": Vector2(130, 312)},
		{"at": Vector2(104, 305)},
		{"at": Vector2(86, 296)},
		{"at": Vector2(77, 286)},
		{"at": Vector2(84, 278)},
		{"at": Vector2(98, 271)},
	]},
	"送藥草": {"back": true, "home": "walk", "stops": [
		{"at": Vector2(316, 181), "do": "stand", "sec": 7.0, "face": -1, "in": true},  # 村子裡的家
		{"at": Vector2(326, 190), "go": "basket"},
		{"at": Vector2(335, 202), "go": "basket"},
		{"at": Vector2(341, 214), "go": "basket"},
		{"at": Vector2(345, 230), "go": "basket", "do": "talk", "sec": 4.0, "face": -1},
		{"at": Vector2(345, 258), "go": "basket"},
		{"at": Vector2(336, 272), "go": "basket"},
		{"at": Vector2(294, 264), "go": "basket", "do": "talk", "sec": 9.0, "face": -1},
	]},
	"種菜": {"stops": [
		{"at": Vector2(314, 228), "do": "swing", "sec": 12.0, "face": 1},
		{"at": Vector2(324, 226), "do": "swing", "sec": 9.0, "face": 1},
		{"at": Vector2(308, 236), "go": "basket"},
		{"at": Vector2(307, 258), "go": "basket"},
		{"at": Vector2(300, 265), "go": "basket", "do": "talk", "sec": 6.0, "face": -1},
		{"at": Vector2(307, 258)},
		{"at": Vector2(308, 236)},
	]},
	"喝酒": {"back": true, "stops": [
		{"at": Vector2(206, 291), "do": "stand", "sec": 6.0, "face": 1, "in": true},
		{"at": Vector2(215, 294), "do": "drink", "sec": 26.0, "face": -1},
	]},
	"聊天": {"back": true, "stops": [
		{"at": Vector2(205, 291), "do": "stand", "sec": 9.0, "face": -1, "in": true},
		{"at": Vector2(200, 297), "do": "talk", "sec": 24.0, "face": 1},
	]},
	"鋸木頭": {"need": {"伐木場": 2}, "stops": [
		{"at": Vector2(462, 231), "do": "stand", "sec": 2.0, "face": -1},
		{"at": Vector2(471, 227), "go": "log"},
		{"at": Vector2(500, 227), "go": "log"},
		{"at": Vector2(522, 227), "go": "log", "do": "saw", "sec": 15.0, "face": -1},
		{"at": Vector2(500, 227), "go": "log"},
		{"at": Vector2(471, 227), "go": "log"},
	]},
	"劈柴": {"need": {"伐木場": 1}, "stops": [
		{"at": Vector2(463, 230), "do": "swing", "sec": 13.0, "face": -1},
		{"at": Vector2(452, 238), "do": "stand", "sec": 4.0, "face": -1},
	]},
	"搬木頭": {"back": true, "home": "walk", "need": {"伐木場": 1}, "stops": [
		{"at": Vector2(458, 234), "do": "stand", "sec": 3.0, "face": -1},
		{"at": Vector2(448, 242), "go": "log"},
		{"at": Vector2(436, 249), "go": "log"},
		{"at": Vector2(414, 253), "go": "log"},
		{"at": Vector2(392, 256), "go": "log"},
		{"at": Vector2(370, 262), "go": "log"},
		{"at": Vector2(356, 260), "go": "log", "do": "hammer", "sec": 10.0, "face": 1},  # 廣場的工棚
	]},
	"敲石頭": {"need": {"採石場": 1}, "stops": [
		{"at": Vector2(584, 367), "do": "swing", "sec": 14.0, "face": 1},
		{"at": Vector2(556, 369), "do": "stand", "sec": 2.0, "face": -1},
		{"at": Vector2(528, 366), "do": "swing", "sec": 10.0, "face": -1},
	]},
	"推石車": {"back": true, "need": {"採石場": 1}, "stops": [
		{"at": Vector2(530, 357), "do": "stand", "sec": 5.0, "face": 1},
		{"at": Vector2(500, 362), "go": "barrow"},
		{"at": Vector2(484, 361), "go": "barrow"},
		{"at": Vector2(466, 364), "go": "barrow", "cover": "hub_rail"},
		{"at": Vector2(448, 366), "go": "barrow", "cover": "hub_rail"},
		{"at": Vector2(428, 369), "go": "barrow", "cover": "hub_rail"},
		{"at": Vector2(411, 366), "go": "barrow"},
		{"at": Vector2(402, 354), "go": "barrow"},
		{"at": Vector2(396, 340), "go": "barrow", "do": "stand", "sec": 6.0, "face": -1},  # 戰車工坊門口
	]},
}
const HOMES := {"酒館": Vector2(206, 291), "村子": Vector2(316, 181), "收容所": Vector2(251, 232), "城堡": Vector2(514, 139), "鐵匠鋪": Vector2(287, 356), "城牆": Vector2(131, 215)}  # 睡在哪 (走到門口就進屋看不見)
const SHIFTS := {  # 每份工作: [幾點上工, 幾點下工 (做完手上那一輪才走), 睡在哪, 下工後去哪 (沒有 = 直接回家), 幾點離開]
	"打鐵": [7.0, 17.0, "鐵匠鋪"], "掃煙囪": [9.0, 16.0, "酒館", "酒館門口", 22.0], "修屋瓦": [8.0, 16.0, "收容所"],
	"擺攤": [8.0, 17.5, "村子"], "打水": [6.5, 15.0, "酒館", "井邊", 20.0], "巡牆": [6.0, 18.5, "城牆"],
	"守城門": [18.0, 30.0, "酒館"], "去城堡": [8.0, 17.0, "城堡"], "獵人回城": [6.0, 18.0, "酒館"], "送藥草": [8.0, 17.0, "村子"],
	"種菜": [6.0, 16.5, "村子"], "喝酒": [14.0, 23.0, "酒館"], "聊天": [12.0, 21.5, "酒館"],
	"鋸木頭": [7.0, 16.0, "村子", "廣場", 20.0], "劈柴": [7.0, 16.0, "村子", "工棚", 19.5], "搬木頭": [7.0, 16.5, "酒館"],
	"敲石頭": [8.0, 15.5, "村子"], "推石車": [8.0, 16.0, "酒館"],
}
const EVENINGS := {"酒館門口": [Vector2(194, 300), "talk", 1], "井邊": [Vector2(330, 272), "talk", 1], "廣場": [Vector2(318, 274), "sit", 1], "工棚": [Vector2(356, 260), "drink", 1]}
const ROADS := [  # DAYS 沒走過、上下班要走的路
	[Vector2(396, 340), Vector2(412, 338), Vector2(430, 328), Vector2(455, 319), Vector2(478, 310), Vector2(492, 296), Vector2(499, 280), Vector2(504, 268), Vector2(494, 260), Vector2(472, 250), Vector2(452, 252), Vector2(436, 249)],  # 石橋那條
	[Vector2(287, 364), Vector2(287, 356)], [Vector2(303, 256), Vector2(307, 258)], [Vector2(291, 256), Vector2(303, 256)], [Vector2(194, 300), Vector2(196, 299)],
	[Vector2(251, 232), Vector2(264, 234)], [Vector2(300, 272), Vector2(318, 274), Vector2(330, 272), Vector2(338, 272)], [Vector2(338, 272), Vector2(356, 260)],
]
const LINK := 14.0  # 兩條路的點離這麼近就算接在一起
const WANTS := {  # 誰先挑哪份工作; 都被挑走就照上面的順序拿剩下的
	"國民": ["掃煙囪", "擺攤", "打鐵"], "遊民": ["打水", "喝酒", "搬木頭"], "士兵": ["巡牆", "去城堡", "守城門"],
	"獵戶": ["獵人回城"], "藥師": ["送藥草"], "老兵": ["守城門", "巡牆"], "農夫": ["種菜", "擺攤"], "工匠": ["打鐵", "修屋瓦", "鋸木頭"],
	"伐木工": ["鋸木頭", "搬木頭", "劈柴"], "採石工": ["敲石頭", "推石車"], "礦工": ["推石車", "敲石頭"],
}
const ROOFS := {  # 屋頂上站得住的範圍 (多邊形), 梯子的範圍; tests/run_tests.gd 拿來檢查路線
	"酒館": [[Vector2(163, 226), Vector2(212, 226), Vector2(236, 255), Vector2(187, 255)], [Vector2(190, 256), Vector2(230, 256), Vector2(233, 262), Vector2(196, 262)]],
	"收容所": [[Vector2(212, 180), Vector2(250, 180), Vector2(270, 204), Vector2(230, 204)]],
}
const LADDERS := {"酒館": Rect2(219, 255, 9, 37), "收容所": Rect2(260, 199, 9, 36)}  # 靠在屋簷上的梯子 (hub_ladder)
const BRIDGE := [Vector2(424, 364), Vector2(483, 357), Vector2(486, 364), Vector2(426, 371)]  # 木橋的橋面
const COVERS := {"hub_stall": Vector2(262, 233), "hub_rail": Vector2(437, 355)}

const SMOKE_BIG := Vector2(40, 64)  # 煙囪口在圖的 (6, 底)
const SMOKE_SMALL := Vector2(20, 32)
const SMOKE_FRAMES := 48
const CHIMNEYS := {  # 哪棟的哪根煙囪 (底圖座標): [位置, 大煙小煙, 這棟幾級才有這根 (最低、最高)]
	"鐵匠鋪": [[Vector2(264, 272), true, 0, 9]],
	"酒館": [[Vector2(184, 219), true, 0, 9]],
	"收容所": [[Vector2(242, 156), true, 1, 1], [Vector2(265, 159), false, 1, 1]],
	"戰車工坊": [[Vector2(361, 285), false, 2, 2], [Vector2(423, 236), true, 4, 4]],
}
const COTTAGES := [Vector2(343, 146), Vector2(424, 158), Vector2(352, 159), Vector2(392, 173)]  # 村子的煙囪: 每救回兩個國民多一戶生火
const PERCHES := [[Vector2(238, 291), [[7.2, 10.6], [13.0, 17.9]]], [Vector2(330, 234), [[8.8, 15.2]]]]  # 鳥停的地方 (鐵匠鋪屋脊、水井頂)、一天停幾點到幾點
const FLOCKS := [  # 飛過天空的: [幾點, 幾隻, 一秒飛多遠, 從畫面外哪裡進來, 往前一格高低差多少, 圖]
	[8.2, 4, 15.0, Vector2(-18, 112), -0.09, "hub_bird_small"], [12.0, 2, 22.0, Vector2(660, 26), 0.07, "hub_bird_big"], [16.8, 3, 17.0, Vector2(660, 66), 0.05, "hub_bird_small"],
]
const BIRD_CELLS := {"hub_bird_perch": Vector2(7, 7), "hub_bird_small": Vector2(7, 6), "hub_bird_big": Vector2(13, 10)}

static var _legs := {}  # 工作 -> [一輪幾秒, 每一段]
static var _whole := {}  # 工作 -> [起床是幾秒, 一整天的每一段]
static var _map: AStar2D
static var _spots := {}  # [哪一點, 在城牆上還是地面] -> 路網的第幾點
static var _ways := {}  # 路網: Vector2i(從哪點, 到哪點) -> [走法, 在哪, 前面擋著什麼]


# 路網: 把每份工作走過的路接起來, 上下班沿著走
static func _roads() -> void:
	_map = AStar2D.new()
	var open := {}  # 在地面上的點 (屋頂和牆上的不能抄近路)
	var node := func(p: Vector2, on: String) -> int:
		var key := [p, on]
		if not _spots.has(key):
			_spots[key] = _spots.size()
			_map.add_point(_spots[key], p)
			if on == "":
				open[_spots[key]] = p
		return _spots[key]
	for day: String in DAYS:
		for leg: Array in legs(day)[1]:
			if leg[8] > 0.0 and leg[3] != "climb":  # 梯子只有屋頂上的人用
				var a: int = node.call(leg[1], leg[4])
				var b: int = node.call(leg[2], leg[4])
				_map.connect_points(a, b)
				var way := ["march" if leg[3] == "march" else "walk", leg[4], leg[7]]
				_ways[Vector2i(a, b)] = way
				_ways[Vector2i(b, a)] = way
	for road: Array in ROADS:
		for k in road.size() - 1:
			_map.connect_points(node.call(road[k], ""), node.call(road[k + 1], ""))
	for a: int in open:
		for b: int in open:
			if a < b and open[a].distance_to(open[b]) <= LINK:
				_map.connect_points(a, b)


# 從 a 走到 b 的每一段 (格式同 legs), 從第 clock 秒開始
static func walk(a: Vector2, b: Vector2, clock: float, on := "") -> Array:
	if _map == null:
		_roads()
	var out: Array = []
	var ids := _map.get_id_path(_spots.get([a, on], -1), _spots.get([b, on], -1))
	for k in ids.size() - 1:
		var from := _map.get_point_position(ids[k])
		var to := _map.get_point_position(ids[k + 1])
		var way: Array = _ways.get(Vector2i(ids[k], ids[k + 1]), ["walk", "", "hub_stall" if from.y == 256.0 and to.y == 256.0 else ""])
		var far := from.distance_to(to)
		clock += far / (11.0 * float(SIZES[size_of(DEPTH.get(way[1], (from.y + to.y) / 2.0))]) / SIZES[0])
		out.append([clock, from, to, way[0], way[1], 1 if to.x >= from.x else -1, false, way[2], far])
	return out


# 一整天: [起床是半夜過後幾秒, 每一段 (時間從起床算)]。最後一段是在家睡覺, 睡到隔天起床
static func whole_day(day: String) -> Array:
	if _whole.has(day):
		return _whole[day]
	var hour := Calendar.DAY_SECONDS / 24.0
	var shift: Array = SHIFTS[day]
	var on := "城牆" if shift[2] == "城牆" else ""
	var home: Vector2 = HOMES[shift[2]]
	var round_trip := legs(day)
	var post: Vector2 = round_trip[1][0][1]
	var out := walk(home, post, 0.0, on)
	var clock: float = out[-1][0] if not out.is_empty() else 0.0
	var wake: float = shift[0] * hour - clock
	for k in maxi(1, roundi((shift[1] - shift[0]) * hour / round_trip[0])):
		for leg: Array in round_trip[1]:
			var one := leg.duplicate()
			one[0] += clock
			out.append(one)
		clock += round_trip[0]
	var at_now := post
	if shift.size() > 3:
		var spot: Array = EVENINGS[shift[3]]
		out.append_array(walk(at_now, spot[0], clock))
		clock = maxf(out[-1][0] + 5.0, shift[4] * hour - wake)
		out.append([clock, spot[0], spot[0], spot[1], "", spot[2], false, "", -1.0])
		at_now = spot[0]
	out.append_array(walk(at_now, home, clock, on))
	out.append([Calendar.DAY_SECONDS, home, home, "stand", on, 1, true, "", -1.0])
	_whole[day] = [wake, out]
	return _whole[day]


# 一輪走完的每一段: [幾秒結束, 起點, 終點, 動作, 在哪, 面向, 看不見, 前面擋著什麼, 這一段走多長 (-1 = 站著做事)]
static func legs(day: String) -> Array:
	if _legs.has(day):
		return _legs[day]
	var plan: Dictionary = DAYS[day]
	var stops: Array = plan.stops.duplicate()
	if plan.get("back", false):
		for k in range(plan.stops.size() - 2, 0, -1):  # 回程走的是去程的下一段, 所以屋頂、梯子、欄杆都看下一站
			stops.append(_return(plan, k))
	var out: Array = []
	var clock := 0.0
	var from: Vector2 = stops[-1].at
	for k in stops.size():
		var stop: Dictionary = stops[k]
		var way: Dictionary = _return(plan, 0) if k == 0 and plan.get("back", false) else stop
		var to: Vector2 = stop.at
		var pose: String = way.get("go", "walk")
		var on: String = way.get("on", "")
		var far := from.distance_to(to)
		if far > 0.0:
			clock += far / (float(SPEED.get(pose, 11.0)) * float(SIZES[size_of(DEPTH.get(on, (from.y + to.y) / 2.0))]) / SIZES[0])
			out.append([clock, from, to, pose, on, 1 if to.x >= from.x else -1, false, way.get("cover", ""), far])
		if stop.has("do"):
			clock += float(stop.sec)
			out.append([clock, to, to, stop.do, stop.get("on", ""), stop.face, stop.get("in", false), stop.get("cover", ""), -1.0])
		from = to
	_legs[day] = [clock, out]
	return _legs[day]


static func _return(plan: Dictionary, k: int) -> Dictionary:
	var ahead: Dictionary = plan.stops[k + 1].duplicate()
	for key: String in ["do", "sec", "face", "in"]:
		ahead.erase(key)
	ahead.at = plan.stops[k].at
	if plan.has("home") and not ahead.get("go", "walk") == "climb":
		ahead.go = plan.home
	return ahead


static func size_of(y: float) -> int:
	for i in SIZE_FROM.size():
		if y >= SIZE_FROM[i]:
			return i
	return SIZE_FROM.size() - 1


# 這些人今天各做什麼。built: 建築 -> 等級 (收容所開放 = 1)
static func assign(names: Array, built: Dictionary) -> Array:
	var free: Array = DAYS.keys().filter(func(day: String) -> bool:
		var need: Dictionary = DAYS[day].get("need", {})
		return need.keys().all(func(id: String) -> bool: return int(built.get(id, 0)) >= int(need[id])))
	var out: Array = []
	for name: String in names:
		var day: String = free[0] if not free.is_empty() else "聊天"
		for want: String in WANTS.get(name, []):
			if free.has(want):
				day = want
				break
		free.erase(day)
		out.append(day)
	return out


# 做 day 這份工作的人現在在哪。time: 王城的半夜過後幾秒 (一天 Calendar.DAY_SECONDS 秒)。calm (減少閃光): 醒著就站在自己的崗位上不動
static func at(day: String, time: float, calm := false) -> Dictionary:
	var plan := whole_day(day)
	var clock := fposmod(time - plan[0], Calendar.DAY_SECONDS)
	if calm and clock < plan[1][-2][0]:
		for leg: Array in plan[1]:
			if leg[8] < 0.0 and not leg[6]:
				clock = leg[0] - 0.01
				break
	var start := 0.0
	for leg: Array in plan[1]:
		if clock < leg[0]:
			var part: float = (clock - start) / (leg[0] - start)
			var pos: Vector2 = leg[1].lerp(leg[2], part)
			var depth := float(DEPTH.get(leg[4], pos.y))
			var pose: Array = POSES[leg[3]]
			var size := size_of(depth)
			var beat: float = part * leg[8] * 4.0 / (0.62 * SIZES[size]) if leg[8] >= 0.0 else (clock - start) * pose[2]
			if leg[3] == "climb":
				beat = part * leg[8] / 2.0
			elif leg[3] in ["hammer", "swing", "mend"] and fmod(clock - start, 5.0) > 3.9:
				beat = 3.0  # 敲幾下喘口氣
			return {"pos": pos.round(), "depth": depth, "on": leg[4], "left": leg[5] < 0, "hidden": leg[6], "cover": leg[7], "size": size, "climbing": leg[3] == "climb",
				"frame": int(pose[0]) + (0 if calm else posmod(floori(beat), int(pose[1])))}
		start = leg[0]
	return {}


# 休息的巨獸 (hub_beast, 圖由 make_rest.py 產生): 一直在呼吸, 每 NAP_EVERY 秒抽一次要不要做小動作。回傳第幾格 = 姿勢 * 4 + 呼吸
const NAP_EVERY := 10.0
const NAP_MOVES := [  # 一秒 8 格, 數字是 make_rest.py 的 POSES 第幾個; 最長 (NAP_EVERY - 3) * 8 格, 再長會被切斷
	[], [],  # 繼續睡
	[1, 2, 2, 1, 0, 1, 2, 2, 1],  # 甩兩下尾巴
	[3, 4, 3, 0, 3, 4, 4, 3, 0, 0, 3, 4, 3],  # 作夢踢腳
	[5, 5, 6, 7, 7, 7, 8, 9, 10, 11, 11, 11, 11, 11, 11, 11, 11, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 11, 11, 11, 9, 8, 13, 13, 13, 6, 5, 5],  # 抬頭看四周
	[5, 5, 6, 7, 7, 14, 14, 14, 15, 15, 15, 15, 15, 15, 15, 15, 15, 14, 14, 14, 16, 16, 17, 17, 16, 16, 17, 17, 13, 13, 13, 6, 5, 5],  # 打呵欠, 抖抖毛
	[5, 5, 6, 7, 7, 18, 18, 18, 19, 19, 19, 20, 20, 20, 20, 20, 20, 20, 21, 21, 21, 21, 21, 21, 21, 21, 21, 21, 20, 20, 20, 22, 22, 22, 22, 18, 18, 18, 7, 7, 13, 13, 6, 5, 5]]  # 站起來伸懶腰
static func nap(t: float, seed: int) -> int:
	var turn := int(t / NAP_EVERY)
	var dice := hash(Vector2i(turn, seed))
	var step := floori((t - turn * NAP_EVERY - 1.0 - dice % 20 / 10.0) * 8.0)  # 每次晚一點點開始, 不要固定拍子
	var move: Array = NAP_MOVES[dice / 20 % NAP_MOVES.size()]
	return (move[step] if step >= 0 and step < move.size() else 0) * 4 + [0, 3, 1, 2, 1, 3][int(t * 1.2) % 6]


# 天上的鳥, 照王城的時鐘飛, 所以一天就那幾隻: 都從畫面外飛進來、飛出畫面外, 天黑前走光。每隻: [位置 (圖的正中間), 圖, 第幾格, 朝左]
static func birds(clock: float, calm := false, seen := Rect2(0, 0, 640, 400)) -> Array:
	var out: Array = []
	var hour := Calendar.DAY_SECONDS / 24.0
	var time := Calendar.hour(clock) * hour
	for i in PERCHES.size():
		var spot: Vector2 = PERCHES[i][0]
		var side := 1.0 if i % 2 == 0 else -1.0
		if calm:
			out.append([spot + Vector2(0, -3), "hub_bird_perch", 0, i % 2 == 1])
		for stay: Array in PERCHES[i][1] if not calm else []:
			var away: float = time - stay[1] * hour
			var left: float = stay[0] * hour - time
			if away < 0.0 and left < 0.0:  # 停著: 偶爾低頭啄、回頭看
				out.append([spot + Vector2(0, -3), "hub_bird_perch", [0, 0, 0, 1, 0, 1, 0, 0, 2, 2, 0, 0, 0][int(time * 1.7 + i * 5) % 13], i % 2 == 1])
			elif away >= 0.0 and away < 9.0:  # 飛走: 先跳起來再越飛越快
				out.append([spot + Vector2(side * (away * 14.0 + away * away * 5.0), -6.0 - away * 16.0 - away * away * 6.0), "hub_bird_small", int(away * 12.0) % 6, side < 0.0])
			elif left >= 0.0 and left < 9.5:  # 從天上飛回來: 滑翔下來, 最後拍幾下
				out.append([spot + Vector2(-side * (left * 14.0 + left * left * 1.5), -5.0 - left * left * 3.7), "hub_bird_small", int(left * 11.0) % 6 if left < 1.3 or fmod(left, 3.1) > 2.0 else 6, side < 0.0])
	for i in FLOCKS.size() if not calm else 0:
		var flock: Array = FLOCKS[i]
		if (Calendar.day(clock) + i) % 3 == 0 or Calendar.weather(floorf(clock) + flock[0] / 24.0) in ["雨", "雪"]:  # 不是每天都來; 下雨下雪不飛
			continue
		var t: float = time - flock[0] * hour
		var left: bool = flock[3].x > 320.0
		var extra := maxf(0.0, seen.end.x - 640.0 if left else -seen.position.x)  # 畫面更寬: 從更外面進來
		var wide := extra + maxf(0.0, -seen.position.x if left else seen.end.x - 640.0)
		for k: int in flock[1]:
			var seed := float(k * k * 7 + k * 3)
			var x: float = t * flock[2] - fmod(seed * 5.3, 31.0) - k * 9.0
			if x < 0.0 or x > 680.0 + wide:
				continue
			var y: float = flock[3].y + (x - extra) * flock[4] + (fmod(seed * 3.7, 17.0) - 8.0) + 2.5 * sin(t * 0.7 + seed * 1.3)
			var flaps := sin(t * 1.9 + seed) + sin(t * 1.13 + seed * 2.1) > -0.35  # 拍一陣、滑翔一陣, 每隻不一樣
			out.append([Vector2(flock[3].x + (extra - x if left else x - extra), y), flock[5], int(t * 9.0 + seed) % 6 if flaps else 6, left])
	return out
