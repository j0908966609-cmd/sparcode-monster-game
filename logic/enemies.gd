extends RefCounted
# 敵人：生成、移動、吐酸、受傷與死亡

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Hero := preload("res://logic/hero.gd")
const Deck := preload("res://logic/deck.gd")
const Terrain := preload("res://logic/terrain.gd")
const Pickups := preload("res://logic/pickups.gd")
const Trig := preload("res://logic/trig.gd")
const Towers := preload("res://logic/towers.gd")
const Climb := preload("res://logic/climb.gd")

const TOUCH := 14.0  # 怪的身體離英雄多近算碰到
enum {WINDUP = 1, RUSH, DIZZY}  # 角獸王的衝撞 (Enemy.rush): 停下預告、衝、撞暈


static func is_boss(kind: String) -> bool:
	return D.ENEMIES[kind].get("boss", false)


static func scale(s: Sim) -> float:
	return day_mul(s.day) * (1.0 + D.THREAT_HP * s.threat) * D.DIFFICULTIES[s.difficulty].hp * s.party_hp


# 第 day 天的血量倍率: HP_DAY_MUL 的 (day - 1) 次方, 用連乘算。
# 不用 pow(): 那是作業系統的函式, Windows 和 Linux、Mac 的結果會差最後一個位元 (第 4 天就差了), 同一個種子的模擬就走不出一樣的結果。
static func day_mul(day: int) -> float:
	var mul := 1.0
	for i in day - 1:
		mul *= D.HP_DAY_MUL
	return mul


static func add(s: Sim, kind: String, pos: Vector2, force := false) -> void:  # force: 不受怪物上限限制 (精英)
	if s.enemies.size() + s.elsewhere >= D.ENEMY_CAP and not is_boss(kind) and not force:  # elsewhere: 多人分群移動時不在這一群的 (sim.move_enemies)
		return
	var e := Sim.Enemy.new()
	e.kind = kind
	e.pos = pos
	e.max_hp = D.ENEMIES[kind].hp * ((1.0 + D.THREAT_HP * s.threat) * D.DIFFICULTIES[s.difficulty].hp * s.party_hp if is_boss(kind) else scale(s))  # 頭目不隨天數變強
	e.hp = e.max_hp
	e.cd = s.rng.randf_range(0.5, D.SPIT_EVERY)
	s.enemies.append(e)


# 精英: 血量 ×ELITE_HP、不會被擊退, 死掉掉寶箱和額外經驗
static func add_elite(s: Sim, kind: String, pos: Vector2) -> void:
	add(s, kind, pos, true)
	var e: Sim.Enemy = s.enemies.back()
	e.elite = true
	e.max_hp *= D.ELITE_HP
	e.hp = e.max_hp
	s.sounds.append("elite")


# 每個夜晚過一半時從隨機方向來一隻精英; 第 2 天起白天開始後不久在巨獸前方路上放一隻 (靠近才醒)
static func spawn_elite(s: Sim) -> void:
	if s.elite_done:
		return
	var kind := "重甲" if s.day <= 2 or s.threat <= 0 or s.rng.randf() < 0.5 else D.BOSS_MINION  # 角獸要打倒過頭目才會出現
	if s.night:
		if s.clock > D.NIGHT_LEN / 2.0:
			return
		add_elite(s, kind, unseen(s, s.beast + Trig.from_angle(s.rng.randf() * TAU) * 700))
	else:
		if s.day < 2 or s.rest > 0.0 or s.clock > D.DAY_LEN - D.ELITE_DAY_AFTER:
			return
		for i in s.here().get("elites", 1):
			add_elite(s, kind, unseen(s, Vector2(s.beast.x + s.rng.randf_range(D.DAY_SPAWN_AHEAD.x, D.DAY_SPAWN_AHEAD.y), s.beast.y + s.rng.randf_range(-100, 100))))
	s.elite_done = true


static func spawn(s: Sim, delta: float) -> void:
	if s.night:
		night_events(s)
		fill(s, delta)
		s.wave_cd -= delta
		if s.wave_cd > 0.0:
			return
		s.wave_cd = D.WAVE_EVERY
		var side := s.rng.randf() * TAU  # 每一波從一個方向湧來
		var count := roundi((D.WAVE_BASE + s.day * s.day * D.WAVE_GROWTH) * D.DIFFICULTIES[s.difficulty].count * s.party_count)
		for i in count:
			var at := unseen(s, s.beast + Trig.from_angle(side + s.rng.randf_range(-0.6, 0.6)) * s.rng.randf_range(650, 800))
			add(s, night_kind(s), at)
	else:
		if s.rest > 0.0:  # D-038 休整時不生新怪
			return
		s.spawn_cd -= delta
		if s.spawn_cd > 0.0:
			return
		s.spawn_cd = maxf(1.5, 4.0 - s.day * 0.4) * s.here().get("packs", 1.0)
		# 白天的怪一小群一小群, 散在巨獸前方的路上等著; 被巨獸甩在後面還沒醒的就消失
		s.enemies = s.enemies.filter(func(e: Sim.Enemy) -> bool: return e.awake or e.pos.x > s.beast.x - maxf(900.0, s.sight.x + 300.0))
		var at := unseen(s, Vector2(s.beast.x + s.rng.randf_range(D.DAY_SPAWN_AHEAD.x, D.DAY_SPAWN_AHEAD.y), s.beast.y + s.rng.randf_range(-D.DAY_SPAWN_WIDTH, D.DAY_SPAWN_WIDTH)))
		var spitter := s.rng.randf() < 0.2 and s.day >= 2  # 每群最多 1 隻吐酸者
		for i in D.DAY_PACK_BASE + s.day:
			var off := Trig.from_angle(s.rng.randf() * TAU) * s.rng.randf_range(0.0, D.DAY_PACK_SPREAD) if i > 0 else Vector2.ZERO
			add(s, "吐酸者" if spitter and i == 0 else "爬行者", at + off)


# 怪要生的位置如果落在某位玩家的畫面裡, 就沿著「離巨獸越來越遠」的方向往外推到畫面外 (不然會憑空出現在眼前)。
# 玩家跑離巨獸越遠, 畫面就離巨獸越遠, 所以只看巨獸的距離不夠。不抽亂數, 位置在畫面外的話原樣回傳
static func unseen(s: Sim, at: Vector2) -> Vector2:
	var out := (at - s.beast).normalized()
	if out == Vector2.ZERO:
		out = Vector2.RIGHT
	for i in D.SPAWN_PUSH_TRIES:
		if not seen_by_someone(s, at):
			break
		at += out * D.SPAWN_PUSH
	return at


static func seen_by_someone(s: Sim, at: Vector2) -> bool:
	if s.down <= 0.0 and close(s, at, s.hero):
		return true
	for m in s.mates:
		if m.down <= 0.0 and close(s, at, m.hero):
			return true
	return false


static func close(s: Sim, at: Vector2, hero: Vector2) -> bool:
	if absf(at.x - hero.x) < D.SPAWN_CLEAR.x and absf(at.y - hero.y) < D.SPAWN_CLEAR.y:
		return true
	var gap := (at - hero.lerp(s.beast, D.CAM_LEAN)).abs()
	return gap.x < s.sight.x and gap.y < s.sight.y


# 夜晚的怪是哪一種 (每波的怪和補進來的怪共用)
static func night_kind(s: Sim) -> String:
	var roll := s.rng.randf()
	var kind := "爬行者"
	if roll < 0.12 + 0.03 * s.day:
		kind = "重甲"
	elif roll < 0.35:
		kind = "衝鋒者"
	elif roll < 0.5 and s.day >= 2:
		kind = "吐酸者"
	elif roll < 0.58 and s.day >= 2:
		kind = "分裂者"
	elif roll < 0.65 and s.day >= 3:
		kind = "自爆蟲"
	elif roll < 0.70 and s.day >= 3:
		kind = "治療者"
	elif roll < 0.75 and s.day >= 2:
		kind = "飛蝠"
	elif roll < 0.79 and s.day >= 3:
		kind = "鑽地蟲"
	elif roll < 0.82 and s.day >= 4:
		kind = "攻城蟲"
	elif roll < 0.86 and s.day >= 2:
		kind = "竊食蟲"
	elif roll < 0.90 and s.day >= 3:
		kind = "爆囊蟲"
	elif roll < 0.94 and s.day >= 4:
		kind = "鐵殼蟲"
	if s.threat > 0 and s.rng.randf() < D.BOSS_MINION_CHANCE:
		kind = D.BOSS_MINION
	return kind


# 夜晚場上的怪數下限
static func night_min(s: Sim) -> int:
	return roundi((D.NIGHT_MIN_BASE + D.NIGHT_MIN_GROWTH * s.day) * D.DIFFICULTIES[s.difficulty].count * s.party_count)


# 夜晚場上的怪低於下限時, 每隔一下從隨機方向補一隻, 不讓場面空掉
static func fill(s: Sim, delta: float) -> void:
	s.fill_cd -= delta
	if s.fill_cd > 0.0 or s.enemies.size() >= night_min(s):
		return
	s.fill_cd = D.NIGHT_FILL_EVERY
	add(s, night_kind(s), unseen(s, s.beast + Trig.from_angle(s.rng.randf() * TAU) * s.rng.randf_range(650, 800)))


# 夜晚事件, 每晚各一次: 過 1/3 時「包圍」, 第 CHARGE_FROM_DAY 天起過 2/3 時再加「衝鋒隊」
static func night_events(s: Sim) -> void:
	var passed := D.NIGHT_LEN - s.clock
	if passed >= D.NIGHT_LEN / 3.0 and not s.events_done.has("包圍"):
		s.events_done.append("包圍")
		var count: int = D.RING_BASE + D.RING_GROWTH * s.day
		count += roundi(count * D.BET_RING * s.bet)
		var turn := s.rng.randf() * TAU
		for i in count:  # 一圈爬行者同時從四面八方出現
			add(s, "爬行者", unseen(s, s.beast + Trig.from_angle(turn + TAU * i / count) * D.RING_REACH))
		for i in s.bet:  # D-056 提議中: 加碼幾級就多幾隻精英, 平均分在包圍圈上
			add_elite(s, "重甲", unseen(s, s.beast + Trig.from_angle(turn + TAU * i / s.bet) * D.RING_REACH))
		announce(s, "包圍！")
	if s.day >= D.CHARGE_FROM_DAY and passed >= D.NIGHT_LEN * 2.0 / 3.0 and not s.events_done.has("衝鋒隊"):
		s.events_done.append("衝鋒隊")
		var count: int = D.CHARGE_BASE + D.CHARGE_GROWTH * s.day
		var side := Trig.from_angle(s.rng.randf() * TAU)
		var before := s.enemies.size()
		for i in count:  # 一排衝鋒者從同一側衝過來
			add(s, "衝鋒者", unseen(s, s.beast + side * D.RING_REACH + side.orthogonal() * (i - (count - 1) / 2.0) * 36.0))
		s.squad = s.enemies.slice(before)
		announce(s, "衝鋒隊！")


static func announce(s: Sim, text: String, sound := "alert") -> void:  # sound: 好消息 (救到人) 換一個聲音
	s.alert = text
	s.alert_t = D.ALERT_TIME
	s.sounds.append(sound)


# bitten: 這一步前面已經有幾隻在咬巨獸 (多人分群各跑一次, sim.gd move_enemies); 回傳跑完後總共幾隻
static func move(s: Sim, delta: float, bitten := 0) -> int:
	var biting := bitten  # 這一幀已經有幾隻在咬巨獸
	var bite := bite_body(s)  # 這一步車身不會變: 先問一次, 不用每隻怪都重新做一份清單
	var up := Deck.out_of_reach(s, s.hero, "")  # 英雄站在戰車上
	var muddy := not s.mud.is_empty()  # 沒有泥沼的地圖不用每隻怪都去問一次「這裡會不會陷住」
	for e: Sim.Enemy in s.enemies.duplicate():  # 自爆蟲會在迴圈中消失
		var kind := e.kind  # 下面要比十次種類: 先拿出來放著, 比每次都回去跟怪要快
		var info: Dictionary = D.ENEMIES[kind]
		e.flash = maxf(0.0, e.flash - delta)
		e.slow = maxf(0.0, e.slow - delta)
		if e.kb != Vector2.ZERO:
			if e.climb != 0:
				Climb.shove(s, e, e.kb * delta)
			else:
				e.pos += e.kb * delta
			e.kb = e.kb.move_toward(Vector2.ZERO, 1400 * delta)
		if e.freeze > 0.0:  # 被沙漏停住: 什麼都不能做
			e.freeze -= delta
			continue
		if e.rush > 0:  # 預告、衝、撞暈: 不走路也不咬人咬車
			e.cd -= delta
			rush(s, e, delta)
			continue
		if e.climb != 0:  # 正在爬樓梯、在車上: 走路和咬人在 logic/climb.gd
			continue
		if e.dizzy > 0.0:  # 剛被踢下樓梯
			e.dizzy -= delta
			continue
		if not s.night and not e.awake:
			if e.pos.distance_to(s.hero) < D.DAY_AGGRO or e.pos.distance_to(s.beast) < D.DAY_AGGRO:
				e.awake = true
			else:
				continue  # 白天的怪在路上等, 有人靠近才醒; 晚上全部衝向巨獸
		if not s.night and s.down > 0.0 and s.mates.all(func(m: Dictionary) -> bool: return m.down > 0.0):
			continue  # 英雄倒下時白天的怪原地等 (多人: 全部的人都倒下才等; 咬戰車的怪都算在 1P 這群, 不能 1P 一倒就全部停住)
		var chase: bool
		if s.night:
			chase = info.chase and s.down <= 0.0 and e.pos.distance_to(s.hero) < (D.FLYER_CHASE if kind == "飛蝠" else D.CHASE_RANGE)
		else:
			chase = s.down <= 0.0 and e.pos.distance_to(s.hero) < e.pos.distance_to(s.beast)  # 白天醒來的怪打比較近的那個 (倒下的人不追)
		if chase and up and Deck.out_of_reach(s, s.hero, kind):
			chase = false
		if kind == "竊食蟲" and e.loot > 0:  # 偷到了: 往英雄的反方向逃
			e.pos += nearest_player(s, e.pos).direction_to(e.pos) * info.speed * (e.slow_mul if e.slow > 0.0 else 1.0) * Terrain.slow_at(s, e.pos) * delta  # 逃跑時照樣會被減速、陷在泥沼裡。多人: 逃離最近的那一位 (原本只逃離換進來的這位, 偷了隊友就卡在隊友身邊不走)
			continue
		var target := s.hero if chase else s.beast
		var dist := e.pos.distance_to(target)
		var aim := target if chase else bite_aim(s, e.pos, info.size, bite)  # 打巨獸的怪走到戰車邊緣就停 (前面的馬車不咬)
		if kind == "吐酸者" and chase:
			e.cd -= delta
			if dist < D.SPIT_RANGE and e.cd <= 0.0:
				e.cd = D.SPIT_EVERY
				var b := Sim.Bolt.new()
				b.pos = e.pos
				b.vel = e.pos.direction_to(s.hero) * 170
				s.bolts.append(b)
			if dist < D.SPIT_RANGE * 0.8:
				continue  # 保持距離
		if kind == "治療者":
			e.cd -= delta
			if e.cd <= 0.0:
				e.cd = D.HEAL_EVERY
				s.bursts.append([e.pos, D.HEAL_REACH, Color(0.5, 1.0, 0.6), 0.25, "治療者"])
				for o in (s.enemies if s.herd.is_empty() else s.herd):  # 多人分群移動時 s.enemies 只有一群, 旁邊追別人的怪也要補
					if o.hp > 0.0 and o.pos.distance_to(e.pos) < D.HEAL_REACH and not o.elite and not is_boss(o.kind):  # 精英和頭目血太多, 照比例補會打不死
						o.hp = minf(o.max_hp, o.hp + o.max_hp * D.HEAL_RATIO)
		if kind == D.LAST_BOSS:
			next_stage(s, e)
		if kind == "深淵母巢" or kind == "酸霧女王" or kind == D.LAST_BOSS and e.stage > 0:
			e.cd -= delta
			if e.cd <= 0.0:
				boss_skill(s, e)
		if kind == D.BOSS or kind == D.LAST_BOSS and e.stage == 0:
			e.cd -= delta
			if e.cd <= 0.0 or e.rush_left > 0:
				var near := (dist if chase else e.pos.distance_to(aim)) < D.RUSH_LEN
				var straight := chase or aim == body_point(s, e.pos, info.size, bite)  # 正在繞過馬車時先不衝
				if near and straight and start_rush(s, e, aim):
					continue
				e.rush_left = 0
		if kind == "自爆蟲" and (dist if chase else e.pos.distance_to(aim)) < info.size + 30:
			blast(s, e)
			continue
		if e.kind == "攻城蟲" and target == s.beast and (dist < D.SIEGE_RANGE or e.pos.distance_to(aim) <= D.BEAST_BITE_GAP):  # 從車頭那一側來的: 車身比射程長, 走到車邊離中心還是太遠, 貼到車邊也算到了
			e.cd -= delta
			if e.cd <= 0.0 and biting < D.BEAST_BITERS:  # 和咬巨獸的怪共用同時攻擊的上限
				biting += 1
				e.cd = D.SIEGE_EVERY
				s.shots.append([e.pos, s.beast, "攻城蟲"])
				Towers.spark(s, e.pos, D.FIRE_ROCK)
				bite_beast(s, D.SIEGE_DAMAGE)
			continue  # 站在遠處丟, 不靠近
		var speed: float = info.speed * (e.slow_mul if e.slow > 0.0 else 1.0) * (1.0 if kind == "飛蝠" or not muddy else Terrain.slow_at(s, e.pos))  # 飛蝠用飛的, 不怕泥沼
		if kind == "鑽地蟲" and burrowed(s, e):  # 先看是不是鑽地蟲再問: 其他的怪不用白白多呼叫一次
			speed = D.BURROW_SPEED
			e.slow = 0.0
			e.kb = Vector2.ZERO
		var dir := e.pos.direction_to(aim)
		if kind == "飛蝠":
			e.cd += delta
			dir = Trig.rotated(dir, Trig.from_angle(e.cd * 5.0).y * 0.6)  # 左右晃著飛 (sin 用 trig.gd 的: 引擎的 sin() 是作業系統的, 各平台可能差最後一位)
		if not chase and e.pos.distance_to(aim) <= speed * delta:
			e.pos = aim  # 貼到車身邊緣就停, 不走進去
		else:
			e.pos += dir * speed * delta
		if kind != "飛蝠":
			e.pos = off_cart(s, e.pos, info.size)  # 不咬馬車, 但也不踩過去
		var hit: float = info.hit * (D.ELITE_HIT if e.elite else 1.0)
		if target == s.hero and hit > 0.0 and dist < info.size + TOUCH:  # 攻城蟲不咬人 (hit 0): 貼著英雄不扣血, 也不要一直播受傷的聲音、震畫面
			Hero.hurt(s, hit * delta)
			if e.kind == "竊食蟲" and s.carried > 0:
				e.loot = mini(s.carried, D.THIEF_TAKE)
				s.carried -= e.loot
				s.bursts.append([e.pos, 40.0, Color(0.55, 1.0, 0.6), 0.5, "偷"])  # 畫面: 養分從英雄身上飛到牠身上
				s.sounds.append("steal")
		elif target == s.beast and hit > 0.0 and e.pos.distance_to(body_point(s, e.pos, info.size, bite_body(s))) < D.BEAST_BITE_GAP and biting < D.BEAST_BITERS:  # 戰車身邊擠不下那麼多張嘴; 繞馬車的路上還咬不到
			biting += 1
			bite_beast(s, hit * delta)
	return biting


# 離 at 最近、沒倒下的玩家站在哪 (多人分群時 s.hero 是現在換進來的那位, s.mates 是其他人); 都倒下就是 s.hero
static func nearest_player(s: Sim, at: Vector2) -> Vector2:
	var best := s.hero
	var best_d := INF if s.down > 0.0 else at.distance_squared_to(s.hero)
	for m: Dictionary in s.mates:
		var d := at.distance_squared_to(m.hero)
		if m.down <= 0.0 and d < best_d:
			best = m.hero
			best_d = d
	return best


# 戰車被咬、被砸: 前幾晚比較輕, 白天更輕, 再扣掉護甲
static func bite_beast(s: Sim, amount: float) -> void:
	s.beast_hp -= amount * (minf(1.0, D.NIGHT_BITE_START + D.NIGHT_BITE_STEP * (s.day - 1)) if s.night else D.DAY_BEAST_HIT) * (1.0 - s.beast_armor)


# 車身的每一塊 (相對巨獸位置): 這一級的戰車和車頭的馬車
static func body(s: Sim) -> Array[Rect2]:
	return [D.WAGON_BODY[s.wagon_lv], D.CART_BODY]


# 會被怪咬的車身: 只有蓋塔的戰車本體, 前面的馬車和拉車的動物不算 (D-036 提議中)
static func bite_body(s: Sim) -> Array[Rect2]:
	return [D.WAGON_BODY[s.wagon_lv]]


# 打車的怪往哪走: 戰車邊緣上最近的一點。怪在馬車那一側 (直走會穿過馬車) 時, 先繞到馬車靠戰車那頭的上角或下角
# parts: 已經問好的 bite_body(s) (一次要算很多隻怪時傳進來, 不用每隻都重做一份; 不給就自己問)
static func bite_aim(s: Sim, p: Vector2, pad: float, parts: Array[Rect2] = []) -> Vector2:
	var cart := D.CART_BODY.grow(pad)
	cart.position += s.beast
	var at := body_point(s, p, pad, parts if not parts.is_empty() else bite_body(s))
	if p.x > cart.position.x and p.y > cart.position.y and minf(p.y, at.y) < cart.end.y:  # 小車的前緣比馬車靠後: 從下面過來也要先繞到角
		var top := p.y < cart.get_center().y
		return Vector2(cart.position.x - 1.0, (cart.position.y - 1.0) if top else (cart.end.y + 1.0))
	return at


# p 走進馬車 (放寬 pad) 裡面時推到最近的邊; 不在裡面就原樣
static func off_cart(s: Sim, p: Vector2, pad: float) -> Vector2:
	var cart := D.CART_BODY.grow(pad)
	cart.position += s.beast
	if not cart.has_point(p):
		return p
	return body_point(s, p, pad, [D.CART_BODY])


# 車身 (parts 的每一塊往外放寬 pad, 不給就是 body()) 上離 p 最近的一點; p 在某一塊裡面時推到那一塊最近的邊
static func body_point(s: Sim, p: Vector2, pad: float, parts: Array[Rect2] = []) -> Vector2:
	var best := Vector2(INF, INF)
	for part in parts if not parts.is_empty() else body(s):
		var r := part.grow(pad)
		r.position += s.beast
		var q := p.clamp(r.position, r.end)
		if q == p:
			var gaps := [p.x - r.position.x, r.end.x - p.x, p.y - r.position.y, r.end.y - p.y]
			match gaps.find(gaps.min()):
				0: q.x = r.position.x
				1: q.x = r.end.x
				2: q.y = r.position.y
				_: q.y = r.end.y
			return q
		if p.distance_to(q) < p.distance_to(best):
			best = q
	return best


# p 在不在車身 (戰車或馬車) 裡面
static func on_body(s: Sim, p: Vector2) -> bool:
	return body(s).any(func(part: Rect2) -> bool: return part.has_point(p - s.beast))


# 深淵母巢: 在身邊生一圈爬行者; 酸霧女王: 向四周放一圈酸液 (只打英雄, 要閃)
static func boss_skill(s: Sim, e: Sim.Enemy) -> void:
	if e.kind == "深淵母巢" or e.stage == 1:
		e.cd = D.BROOD_EVERY
		for i in D.BROOD_COUNT:
			add(s, "爬行者", e.pos + Trig.from_angle(TAU * i / D.BROOD_COUNT) * 50.0)
		s.bursts.append([e.pos, 70.0, Color(0.5, 0.3, 0.6)])
	else:
		e.cd = D.RING_EVERY
		for i in D.RING_BOLTS:
			var b := Sim.Bolt.new()
			b.pos = e.pos
			b.vel = Trig.from_angle(TAU * i / D.RING_BOLTS + s.rng.randf()) * 170.0
			s.bolts.append(b)
		if e.stage == 2 and not s.towers.is_empty():  # 空王: 順便熄掉一座塔
			var t: Sim.Tower = s.towers[s.rng.randi() % s.towers.size()]
			t.cd = maxf(t.cd, D.LAST_DARK)
			s.bursts.append([Towers.slot_pos(s, t.slot), 34.0, Color(0.45, 0.3, 0.7), 0.5])
	s.sounds.append("ring")


# 空王: 血每少三分之一換下一段, 換的時候停兩秒才出手
static func next_stage(s: Sim, e: Sim.Enemy) -> void:
	var now := clampi(floori((1.0 - e.hp / e.max_hp) * 3.0), 0, 2)
	if now <= e.stage:
		return
	e.stage = now
	e.rush_left = 0
	e.cd = 2.0
	s.bursts.append([e.pos, 150.0, Color(1.0, 0.8, 0.35), 0.4, "頭目"])
	s.quake = maxf(s.quake, 10.0)
	s.sounds.append("boss")


# 角獸王開始預告: 方向和長度在這裡就決定好, 之後不再瞄準。路上馬上就會碰到車就不衝 (回傳 false)
static func start_rush(s: Sim, e: Sim.Enemy, at: Vector2) -> bool:
	var dir := e.pos.direction_to(at)
	var far := 0.0
	while far < D.RUSH_LEN and not rams(s, e.pos + dir * far, D.ENEMIES[e.kind].size):
		far += 10.0
	if dir == Vector2.ZERO or far < D.RUSH_MIN:
		return false
	var half := e.hp <= e.max_hp / 2.0
	if e.rush_left > 0:  # 連衝的第二次
		e.rush_left -= 1
	else:
		e.cd = D.RUSH_EVERY
		e.rush_left = 1 if half else 0
	e.rush = WINDUP
	e.rush_warn = D.RUSH_WARN_HALF if half else D.RUSH_WARN
	e.rush_t = e.rush_warn
	e.rush_from = e.pos
	e.rush_dir = dir
	e.rush_len = far
	e.rush_gone = 0.0
	e.rush_hit.clear()
	s.sounds.append("vent_warn")
	return true


static func rush(s: Sim, e: Sim.Enemy, delta: float) -> void:
	if e.rush != RUSH:
		e.rush_t -= delta
		if e.rush_t <= 0.0:
			e.rush = RUSH if e.rush == WINDUP else 0
		return
	var size: float = D.ENEMIES[e.kind].size
	e.rush_gone = minf(e.rush_len, e.rush_gone + D.RUSH_SPEED * delta)  # 照距離算, 不受減速和泥沼影響: 一定衝到畫好的地方
	e.pos = e.rush_from + e.rush_dir * e.rush_gone
	trample(s, e, size)
	for i in s.mates.size():  # 多人: 路上的每個人都會被撞到, 不只牠瞄準的那位 (和 blast 一樣換進來算)
		s.swap(i + 1)
		trample(s, e, size)
		s.swap(i + 1)
	if rams(s, e.pos, size):
		if rams(s, e.pos, size, bite_body(s)):  # 撞到馬車也會停、會暈, 但馬車不扣血 (和自爆蟲一樣)
			s.beast_hp -= D.RUSH_WAGON * (1.0 - s.beast_armor)
		e.pos = off_cart(s, body_point(s, e.pos, size), size)
		e.rush = DIZZY
		e.rush_t = D.RUSH_DIZZY
		e.rush_left = 0
		s.bursts.append([e.pos, 70.0, Color(0.6, 0.52, 0.42), 0.4, "震地錘"])
		s.sounds.append("blast")
		s.quake = maxf(s.quake, 8.0)
	elif e.rush_gone >= e.rush_len:
		e.rush = 0


# 衝過去時撞到現在換進來的這位玩家: 一次衝撞每人只撞一下
static func trample(s: Sim, e: Sim.Enemy, size: float) -> void:
	if s.down <= 0.0 and not Deck.out_of_reach(s, s.hero, e.kind) and not e.rush_hit.has(s.actor) and e.pos.distance_to(s.hero) < size + TOUCH:
		e.rush_hit.append(s.actor)
		Hero.hurt(s, D.ENEMIES[e.kind].hit)


# 半徑 size 的身體在 p 會不會撞進車身。少算半格: 本來就貼著車邊的不算撞到
static func rams(s: Sim, p: Vector2, size: float, parts: Array[Rect2] = []) -> bool:
	for part in parts if not parts.is_empty() else body(s):
		if part.grow(size - 0.5).has_point(p - s.beast):
			return true
	return false


# 沙漏: 頭目不會停住, 但這段時間不衝; 正在預告或衝的馬上停下 (撞暈的繼續暈)
static func hold_rush(e: Sim.Enemy, secs: float) -> void:
	if e.rush != DIZZY:
		e.rush = 0
	e.rush_left = 0
	e.cd = maxf(e.cd, secs)


# 鑽地蟲離巨獸還遠時在地下: 跑得快、不會被減速和擊退
static func burrowed(s: Sim, e: Sim.Enemy) -> bool:
	return e.kind == "鑽地蟲" and dig_gap(s, e.pos) > D.BURROW_OUT


# p 離戰車車身邊緣多遠 (鑽地蟲看這個決定鑽不鑽出來; 畫面也用同一個, 才不會「已經出來咬車, 畫面還只畫土堆」)
static func dig_gap(s: Sim, p: Vector2) -> float:
	return p.distance_to(body_point(s, p, 0.0, bite_body(s)))


static func move_bolts(s: Sim, delta: float) -> void:
	for b in s.bolts:
		b.pos += b.vel * delta
		b.t -= delta
		if s.down <= 0.0 and b.pos.distance_to(s.hero) < 16:
			Hero.hurt(s, D.ENEMIES["吐酸者"].hit)
			b.t = 0.0
	s.bolts = s.bolts.filter(func(b: Sim.Bolt) -> bool: return b.t > 0.0)


# 減速: 所有會讓怪變慢的東西都走這裡, 比較弱的減速不會蓋掉還沒結束的強減速
# mul 是速度倍率, 越小越慢。比現在強就換成新的; 一樣強取比較久的; 比較弱就不理它
static func apply_slow(e: Sim.Enemy, secs: float, mul: float) -> void:
	if e.slow <= 0.0 or mul < e.slow_mul:
		e.slow = secs
		e.slow_mul = mul
		e.iced = false  # 冰霜塔打到的由 logic/towers.gd 另外記
	elif is_equal_approx(mul, e.slow_mul):
		e.slow = maxf(e.slow, secs)


# 打到這隻要播哪個聲音: 精英和頭目低沉、有硬殼的喀喀響、其他的軟軟一聲
static func hit_sound(e: Sim.Enemy) -> String:
	if e.elite or is_boss(e.kind):
		return "hit_big"
	return "hit_shell" if e.kind in ["重甲", "鐵殼蟲", "攻城蟲"] else "hit"


# from: 攻擊從哪裡來, 怪會往反方向退; 不給就不退
# steady: 每幀燒一點的持續傷害 (火裂縫), 不是一下一下打的: 鐵殼蟲的殼不算 (殼是每一下扣固定的量, 每幀都扣的話幀數越高越痛)
static func hurt(s: Sim, e: Sim.Enemy, amount: float, from = null, steady := false) -> void:
	if e.hp <= 0.0:
		return  # 已經死了 (同一次攻擊打到兩次), 不要再算一次擊殺和掉落
	if e.kind == "鐵殼蟲" and not steady:
		if amount < D.SHELL_ARMOR * 1.5 and e.flash <= 0.0:  # 小傷害被殼擋掉: 冒火花、鏗一聲 (同一隻剛被打過就不再冒)
			s.bursts.append([e.pos, 18.0, Color(0.9, 0.9, 1.0), 0.2, "鐵殼"])
			s.sounds.append("clank")
		amount = maxf(1.0, amount - D.SHELL_ARMOR)
	if s.source != "":  # 結算畫面的傷害排行: 只算真的打掉的血 (打死時溢出的不算)
		s.dealt[s.source] = s.dealt.get(s.source, 0.0) + minf(amount, e.hp)
	e.hp -= amount
	e.flash = 0.1
	if s.hits.size() < 80:
		s.hits.append([e.pos, amount, hit_sound(e)])
	s.sounds.append("hit")
	if from != null and from != e.pos and not is_boss(e.kind) and not e.elite and not burrowed(s, e):  # 頭目、精英、在地下的鑽地蟲不會被擊退
		e.kb = (e.pos - from).normalized() * minf(120.0 + amount * 10.0, 420.0)
	if e.hp <= 0.0:
		s.enemies.erase(e)
		s.kills += 1
		s.slain[e.kind] = s.slain.get(e.kind, 0) + 1
		if e.kind == "分裂者":
			for side in [-1.0, 1.0]:
				add(s, "爬行者", e.pos + Vector2(side * 14, 0))
		for i in e.loot:  # 竊食蟲偷的養分掉回地上
			s.orbs.append(e.pos + Vector2(s.rng.randf_range(-16, 16), s.rng.randf_range(-16, 16)))
		if e.kind == "爆囊蟲":
			s.bursts.append([e.pos, 60.0, Color(0.6, 0.9, 0.3), 0.4, "爆囊"])
			s.sounds.append("splat")
			for i in D.POD_BOLTS:
				var b := Sim.Bolt.new()
				b.pos = e.pos
				b.vel = Trig.from_angle(TAU * i / D.POD_BOLTS) * 150.0
				s.bolts.append(b)
		if is_boss(e.kind):
			s.boss_killed = true
			var wide: float = D.ENEMIES[e.kind].size * 1.3
			s.bodies.append(Rect2(e.pos.x - wide, e.pos.y + D.ENEMIES[e.kind].size * 1.3 - 40.0, wide * 2.0, 40.0))
			s.bursts.append([e.pos, 160.0, Color(1.0, 0.6, 0.2), 0.25, "頭目"])
			s.quake = 12.0
		if (e.elite and not e.bound) or is_boss(e.kind):  # 精英和頭目死掉留下寶箱
			s.chests.append(e.pos)
		for i in D.ENEMIES[e.kind].xp + (D.ELITE_XP if e.elite else 0) + (0 if s.night else s.here().get("xp", 0)):
			s.gems.append(e.pos + Vector2(s.rng.randf_range(-10, 10), s.rng.randf_range(-10, 10)))
		s.pops.append(e.pos)
		s.deaths.append([e.pos, e.kind, e.elite, e.kb])
		s.sounds.append("boss_die" if is_boss(e.kind) else "elite_die" if e.elite else "kill")
		Pickups.drop(s, e.pos, D.PICKUP_FROM_KILL)
		if e.pos.distance_to(s.hero) < 320:
			s.quake = maxf(s.quake, 1.5)


static func nearest(s: Sim, from: Vector2, reach: float) -> Sim.Enemy:
	var best: Sim.Enemy = null
	var best_d := reach
	for e in s.enemies:
		var d := from.distance_to(e.pos)
		if d < best_d:
			best = e
			best_d = d
	return best


# reach 內離 from 最近的 many 隻, 由近到遠 (滿級的箭塔、冰霜塔一次打好幾隻)。
# 結果和「reach 內的全部照距離排序, 再取前 many 隻」一樣, 只是掃一遍就好, 不用每次排 300 隻
static func nearest_few(s: Sim, from: Vector2, reach: float, many: int) -> Array:
	var found: Array = []  # 目前最近的 many + 1 隻, 由近到遠 (多留一隻是為了看有沒有距離一樣的)
	var dist: Array[float] = []
	for o in s.enemies:
		var d := o.pos.distance_to(from)
		if d < reach and (found.size() <= many or d < dist[many]):
			var at := found.size()
			while at > 0 and d < dist[at - 1]:
				at -= 1
			found.insert(at, o)
			dist.insert(at, d)
			if found.size() > many + 1:
				found.pop_back()
				dist.pop_back()
	for i in range(1, dist.size()):
		if dist[i] == dist[i - 1]:  # 有兩隻距離完全一樣: 誰先誰後要看排序怎麼排, 照原本的做法才會一樣
			var all := s.enemies.filter(func(o: Sim.Enemy) -> bool: return o.pos.distance_to(from) < reach)
			all.sort_custom(func(a: Sim.Enemy, b: Sim.Enemy) -> bool: return a.pos.distance_to(from) < b.pos.distance_to(from))
			return all.slice(0, many)
	return found.slice(0, many)


# 從 first 開始打, 再跳到 jump 距離內最近、還沒打過的怪, 共 hops 隻。連鎖閃電和雷塔共用
static func chain(s: Sim, first: Sim.Enemy, from: Vector2, hops: int, jump: float, amount: float, look := "") -> void:  # look: 給畫面挑特效用的名字
	var e := first
	var hit: Array = []
	while e != null and hit.size() < hops:
		hit.append(e)
		s.shots.append([from, e.pos, look])
		from = e.pos
		hurt(s, e, amount)
		var next: Sim.Enemy = null
		var next_d := jump
		for o in s.enemies:
			var d := o.pos.distance_to(from)  # 每隻只量一次距離, 比現在最近的還近才去查打過沒
			if d < next_d and not hit.has(o):
				next = o
				next_d = d
		e = next


# 自爆蟲爆炸: 炸到範圍內的英雄和巨獸, 自己消失 (不算擊殺、不掉經驗)
static func blast(s: Sim, e: Sim.Enemy) -> void:
	s.enemies.erase(e)
	s.bursts.append([e.pos, D.BLAST_REACH, Color(1.0, 0.35, 0.25), 0.25, "自爆蟲"])
	s.sounds.append("blast")
	s.quake = maxf(s.quake, 5.0)
	if s.down <= 0.0 and e.pos.distance_to(s.hero) < D.BLAST_REACH:
		Hero.hurt(s, D.BLAST_HERO)
	for i in s.mates.size():  # 多人: 範圍內的其他玩家也炸到 (s.mates 放的是現在沒被換進來的那幾位)
		s.swap(i + 1)
		if s.down <= 0.0 and e.pos.distance_to(s.hero) < D.BLAST_REACH:
			Hero.hurt(s, D.BLAST_HERO)
		s.swap(i + 1)
	if e.pos.distance_to(body_point(s, e.pos, 0.0, bite_body(s))) < D.BLAST_REACH or bite_body(s)[0].has_point(e.pos - s.beast):  # 炸到戰車 (馬車不算)
		s.beast_hp -= D.BLAST_BEAST * (1.0 - s.beast_armor)
		Towers.spark(s, e.pos, D.FIRE_BLAST)
