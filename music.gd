extends Node
# 背景音樂: assets/music 有音檔就用音檔 (FILES), 沒有才用程式算出來。城鎮 town、白天 day、夜晚 night、頭目 boss 四段, 每段 8 小節, 頭尾接得起來。
# 算一段要一兩秒, 所以每幀只算幾毫秒 (網頁版沒有執行緒), 算好才播。
# 換曲用兩個播放器交叉淡入淡出; 音量用 bus 調, 因為網頁版播放中改播放器的音量不一定有反應。

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const RATE := 22050
const WORK_USEC := 4000  # 每幀最多花這麼久算音樂
const FADE := 1.5  # 淡入淡出秒數
const PEAK := 0.7  # 每段算完後把最大音量調到這裡
const PLAYER_DB := -11.0  # 音樂比音效小聲
const QUIET := 0.4  # 入夜沒有怪在咬車時的音量 (1 = 原本的音量)
const CROWDED := 0.9  # 咬車的怪滿了的音量; 頭目出現才放滿 1
const LEVEL_SPEED := 0.25  # 音量一秒最多變多少: 怪一下多一下少也不會忽大忽小
const ORDER := ["town", "day", "night", "boss"]

# 樂器
const PAD := 0  # 長音和弦
const PLUCK := 1  # 撥弦 (主旋律)
const BASS := 2
const LEAD := 3  # 比較亮的撥弦 (頭目曲)
const KICK := 4
const SNARE := 5
const HAT := 6
const HARMONICS := [[1.0, 0.35, 0.12, 0.05], [1.0, 0.5, 0.25, 0.12, 0.06], [1.0, 0.5, 0.15], [1.0, 0.6, 0.45, 0.3, 0.2, 0.12]]  # 前四種樂器的泛音比例

const R := -99  # 休止
# chords: 每小節 [根音 MIDI, 大調 M / 小調 m]。lead: 每小節 8 格的主旋律 (MIDI, 0 = 休止)。
# bass: 一小節的低音 (相對根音的半音, R = 休止)。kick / snare / hat: 一小節的鼓 (0 = 不打)。arp: 一小節的分解和弦 (第幾個和弦音)
const TRACKS := {
	"town": {
		"bpm": 80, "pad": 0.1, "lead_inst": PLUCK, "lead_vol": 0.2,
		"chords": [[48, "M"], [45, "m"], [41, "M"], [43, "M"], [48, "M"], [40, "m"], [41, "M"], [43, "M"]],
		"bass": [0, R, R, R, 7, R, R, R], "bass_vol": 0.2,
		"arp": [0, 1, 2, 1, 0, 1, 2, 1], "arp_vol": 0.05,
		"lead": [
			76, 0, 79, 0, 76, 0, 72, 0, 69, 0, 72, 0, 76, 0, 0, 0, 77, 0, 76, 0, 72, 0, 69, 0, 67, 0, 71, 0, 74, 0, 0, 0,
			76, 0, 79, 0, 84, 0, 79, 0, 71, 0, 76, 0, 79, 0, 0, 0, 81, 0, 79, 0, 77, 0, 76, 0, 74, 0, 0, 0, 67, 0, 71, 0],
	},
	"day": {
		"bpm": 104, "pad": 0.07, "lead_inst": PLUCK, "lead_vol": 0.2,
		"chords": [[43, "M"], [50, "M"], [52, "m"], [48, "M"], [43, "M"], [50, "M"], [48, "M"], [50, "M"]],
		"bass": [0, R, 0, R, 7, R, 0, R], "bass_vol": 0.22,
		"kick": [1, 0, 0, 0, 1, 0, 0, 0], "kick_vol": 0.28, "hat": [0, 0, 1, 0, 0, 0, 1, 0], "hat_vol": 0.04,
		"lead": [
			74, 0, 79, 81, 83, 0, 81, 79, 81, 0, 78, 0, 74, 0, 76, 78, 79, 0, 76, 0, 71, 0, 76, 0, 76, 0, 79, 0, 76, 74, 72, 0,
			74, 0, 79, 81, 83, 0, 86, 0, 81, 0, 78, 0, 81, 0, 78, 76, 76, 0, 79, 0, 84, 0, 83, 81, 81, 0, 0, 0, 78, 0, 74, 0],
	},
	"night": {
		"bpm": 126, "pad": 0.08, "lead_inst": PLUCK, "lead_vol": 0.17,
		"chords": [[45, "m"], [45, "m"], [41, "M"], [43, "M"], [45, "m"], [45, "m"], [41, "M"], [40, "M"]],
		"bass": [0, 0, 12, 0, 0, 0, 12, 0], "bass_vol": 0.24,
		"kick": [1, 0, 1, 0, 1, 0, 1, 0], "kick_vol": 0.32, "snare": [0, 0, 1, 0, 0, 0, 1, 0], "snare_vol": 0.12,
		"hat": [1, 1, 1, 1, 1, 1, 1, 1], "hat_vol": 0.03,
		"lead": [
			69, 0, 0, 72, 0, 0, 76, 0, 74, 0, 72, 0, 71, 0, 0, 0, 69, 0, 0, 72, 0, 0, 77, 0, 76, 0, 74, 0, 71, 0, 0, 0,
			69, 0, 0, 72, 0, 0, 76, 0, 81, 0, 79, 0, 76, 0, 0, 0, 77, 0, 76, 0, 72, 0, 69, 0, 71, 0, 0, 0, 68, 0, 71, 0],
	},
	"boss": {
		"bpm": 144, "pad": 0.07, "lead_inst": LEAD, "lead_vol": 0.14,
		"chords": [[45, "m"], [41, "M"], [50, "m"], [40, "M"], [45, "m"], [41, "M"], [50, "m"], [40, "M"]],
		"bass": [0, 0, 12, 0, 0, 0, 12, 0, 0, 0, 12, 0, 0, 12, 0, 12], "bass_vol": 0.22,
		"kick": [1, 0, 1, 0, 1, 0, 1, 1], "kick_vol": 0.34, "snare": [0, 0, 1, 0, 0, 0, 1, 0], "snare_vol": 0.15,
		"hat": [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], "hat_vol": 0.025,
		"lead": [
			69, 69, 72, 69, 76, 0, 72, 0, 69, 69, 72, 69, 77, 0, 72, 0, 69, 69, 74, 69, 77, 0, 74, 0, 68, 68, 71, 68, 76, 0, 80, 0,
			69, 69, 72, 69, 81, 0, 76, 0, 69, 69, 72, 69, 84, 0, 77, 0, 74, 74, 77, 74, 81, 0, 77, 0, 76, 0, 80, 0, 83, 0, 80, 76],
	},
}

# 換成音檔的曲子 (ElevenLabs 生成, 尾巴已經和開頭交叉淡接, 頭尾接得起來)。音檔讀不到時照舊用上面的 TRACKS 算。
const FILES := {
	"town": "res://assets/music/town.ogg",
	"day": "res://assets/music/day.ogg",
	"night": "res://assets/music/night.ogg",
	"boss": "res://assets/music/boss.ogg",
}

# 王城每間屋子裡的音樂 (檔名和 view/room.gd 的 PICS 一樣)。沒有音檔就繼續放王城的曲子, 不用程式算
const ROOMS := ["tavern", "smith", "shelter", "gate", "workshop", "wall", "lumber", "quarry"]

static var tables: Array = []  # 每種樂器一個週期的波形, 算音符時查表比較快

var streams := {}  # 算好的曲子: 名字 -> AudioStreamWAV
var job := {}  # 正在算的那一段
var players: Array[AudioStreamPlayer] = []
var gain := [0.0, 0.0]  # 兩個播放器現在的音量 (0–1)
var on_air := ["", ""]  # 兩個播放器各在播哪一段
var spots := {}  # 王城和屋子的曲子上次放到第幾秒: 進出屋子時接著放, 不從頭來
var live := 0  # 現在的主角是哪個播放器
var level := 1.0  # 現在的緊張程度音量, 慢慢追上 loudness(); 乘在上面的 gain 後面, 不動玩家在設定裡調的音量


# 戰況該放多大聲: 備戰慢慢變小, 夜裡看有幾隻在咬車, 頭目在就放滿
static func loudness(s: Sim) -> float:
	if s.resting() == "dusk":
		return lerpf(QUIET, 1.0, clampf(s.rest / D.DUSK_REST, 0.0, 1.0))
	if not s.night or s.boss() != null:
		return 1.0
	return lerpf(QUIET, CROWDED, clampf(float(s.biters) / D.BEAST_BITERS, 0.0, 1.0))


func _ready() -> void:
	bus("Music", "Master")
	for i in 2:
		bus("Music%d" % i, "Music")
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music%d" % i), -60.0)
		var p := AudioStreamPlayer.new()
		p.bus = "Music%d" % i
		p.volume_db = PLAYER_DB
		add_child(p)
		players.append(p)
	streams.merge(files())


# 讀得到的音檔曲子 (設成循環播放); 讀到的就不用再算
static func files() -> Dictionary:
	var out := {}
	for id: String in FILES.keys() + ROOMS:
		var path: String = FILES.get(id, "res://assets/music/room_%s.ogg" % id)
		if ResourceLoader.exists(path):
			var s: AudioStream = load(path)
			if s == null:  # 音檔在、但還沒匯入 (拉到新音樂後沒跑過匯入): 這首先用程式算的, 不要整個中斷
				continue
			s.set("loop", true)
			out[id] = s
	return out


# 沒有這個 bus 就加一個
static func bus(id: String, send: String) -> void:
	if AudioServer.get_bus_index(id) >= 0:
		return
	AudioServer.add_bus()
	var i := AudioServer.bus_count - 1
	AudioServer.set_bus_name(i, id)
	AudioServer.set_bus_send(i, send)


# 每幀呼叫: want 是現在該播哪一段 ("" = 不播); ok = 可以出聲了 (網頁版要等玩家第一次按鍵或點擊); loud = 戰況該放多大聲
func tick(delta: float, want: String, ok: bool, loud := 1.0) -> void:
	if job.is_empty():
		for id: String in ([want] if TRACKS.has(want) else []) + ORDER:  # 先算現在要用的
			if not streams.has(id):
				job = begin(id)
				break
	elif work(job, WORK_USEC):
		streams[job.id] = job.stream
		job = {}
	if not ok:
		return
	var other := 1 - live
	if want == "" and on_air[live] != "":
		on_air[live] = ""  # 要安靜: 現在這首直接開始淡出。原本要等另一個播放器淡完才換, 剛換曲就結算的話這首會先從頭淡入到最大聲再淡出 (多響 1.5 秒)
	if on_air[live] != want and gain[other] <= 0.0 and (want == "" or streams.has(want)):  # 另一個播放器淡出完才換, 不會喀一聲
		live = other
		on_air[live] = want
		if want != "":
			players[live].stream = streams[want]
			players[live].play(spots.get(want, 0.0))
	if want != "":  # 要安靜時照現在的音量淡出, 不要邊淡出邊變大聲
		level = move_toward(level, loud, LEVEL_SPEED * delta)
	for i in 2:
		var target := 1.0 if i == live and on_air[i] != "" else 0.0
		var moving: bool = gain[i] != target
		gain[i] = move_toward(gain[i], target, delta / FADE)
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music%d" % i), maxf(-60.0, linear_to_db(gain[i] * gain[i] * level)))
		if not moving:
			continue
		if gain[i] <= 0.0:
			if on_air[i] == "town" or ROOMS.has(on_air[i]):
				spots[on_air[i]] = players[i].get_playback_position()
			players[i].stop()
			if i != live:
				on_air[i] = ""


static func hz(midi: int) -> float:
	return 440.0 * pow(2.0, (midi - 69) / 12.0)


# 一段曲子的所有音符: [第幾個樣本開始, 幾個樣本長, 頻率, 樂器, 音量]
static func score(id: String) -> Array:
	var t: Dictionary = TRACKS[id]
	var bar: float = 4.0 * 60.0 / t.bpm * RATE  # 一小節幾個樣本
	var out: Array = []
	for b in t.chords.size():
		var root: int = t.chords[b][0]
		var tones: Array = [0, 4, 7] if t.chords[b][1] == "M" else [0, 3, 7]
		for semi: int in tones:
			out.append([b * bar, bar * 1.08, hz(root + 12 + semi), PAD, t.pad])
		var bass: Array = t.bass
		for i in bass.size():
			if bass[i] != R:
				var slots := 1  # 後面是休止就拖長
				while i + slots < bass.size() and bass[i + slots] == R:
					slots += 1
				out.append([(b + float(i) / bass.size()) * bar, bar / bass.size() * (slots - 0.05), hz(root + int(bass[i])), BASS, t.bass_vol])
		for kind: Array in [["kick", KICK, 0.2], ["snare", SNARE, 0.16], ["hat", HAT, 0.05]]:
			var hits: Array = t.get(kind[0], [])
			for i in hits.size():
				if hits[i] > 0:
					out.append([(b + float(i) / hits.size()) * bar, kind[2] * RATE, 0.0, kind[1], t[kind[0] + "_vol"] * (1.0 if i % 2 == 0 else 0.7)])
		var arp: Array = t.get("arp", [])
		for i in arp.size():
			out.append([(b + float(i) / arp.size()) * bar, bar / 4.0, hz(root + 24 + int(tones[arp[i]])), PLUCK, t.arp_vol])
		for i in 8:
			var m: int = t.lead[b * 8 + i]
			if m > 0:
				out.append([(b + i / 8.0) * bar, bar * 0.45, hz(m), t.lead_inst, t.lead_vol])
	return out


static func begin(id: String) -> Dictionary:
	if tables.is_empty():
		for h: Array in HARMONICS:
			var tab := PackedFloat32Array()
			tab.resize(1024)
			for i in 1024:
				for k in h.size():
					tab[i] += h[k] * sin(TAU * (k + 1) * i / 1024.0)
			tables.append(tab)
	var t: Dictionary = TRACKS[id]
	var n := int(t.chords.size() * 4.0 * 60.0 / t.bpm * RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	return {"id": id, "n": n, "buf": buf, "notes": score(id), "k": 0, "i": 0, "stage": 0, "peak": 0.0, "data": PackedByteArray()}


# 接著算一段時間 (微秒); 整段算完回傳 true, 結果在 j.stream
static func work(j: Dictionary, usec: int) -> bool:
	var until := Time.get_ticks_usec() + usec
	var buf: PackedFloat32Array = j.buf
	var n: int = j.n
	while Time.get_ticks_usec() < until:
		if j.stage == 0:  # 把音符一個一個疊上去
			if j.k >= j.notes.size():
				j.stage = 1
				j.i = 0
				continue
			var note: Array = j.notes[j.k]
			var to := mini(int(note[1]), j.i + 2048)
			voice(buf, n, note, j.i, to)
			j.i = to
			if to >= int(note[1]):
				j.k += 1
				j.i = 0
		elif j.stage == 1:  # 找最大音量
			var to := mini(n, j.i + 8192)
			var peak: float = j.peak
			for i in range(j.i, to):
				peak = maxf(peak, absf(buf[i]))
			j.peak = peak
			j.i = to
			if to >= n:
				j.stage = 2
				j.i = 0
				j.data.resize(n * 2)
		else:  # 轉成 16-bit
			var to := mini(n, j.i + 8192)
			var data: PackedByteArray = j.data
			var mul: float = PEAK / maxf(j.peak, 0.001) * 32767.0
			for i in range(j.i, to):
				data.encode_s16(i * 2, int(buf[i] * mul))
			j.i = to
			if to >= n:
				var s := AudioStreamWAV.new()
				s.format = AudioStreamWAV.FORMAT_16_BITS
				s.mix_rate = RATE
				s.data = data
				s.loop_mode = AudioStreamWAV.LOOP_FORWARD
				s.loop_begin = 0
				s.loop_end = n
				j.stream = s
				j.buf = PackedFloat32Array()
				return true
	return false


# 把一個音符的第 a 到 b 個樣本加進 buf; 超過曲子尾巴的部分繞回開頭, 循環才接得起來
static func voice(buf: PackedFloat32Array, n: int, note: Array, a: int, b: int) -> void:
	var first := int(note[0])
	var length := int(note[1])
	var freq: float = note[2]
	var inst: int = note[3]
	var vol: float = note[4]
	if inst == KICK:
		for i in range(a, b):
			var t := float(i) / RATE
			buf[(first + i) % n] += sin(TAU * (45.0 * t + 3.0 * (1.0 - exp(-30.0 * t)))) * exp(-16.0 * t) * minf(1.0, i / 40.0) * vol  # 頻率從 135 很快掉到 45
	elif inst == SNARE:
		for i in range(a, b):
			var t := float(i) / RATE
			buf[(first + i) % n] += (randf_range(-1.0, 1.0) * 0.8 + sin(TAU * 190.0 * t) * 0.5) * exp(-26.0 * t) * vol
	elif inst == HAT:
		for i in range(a, b):
			buf[(first + i) % n] += (randf() - randf()) * exp(-90.0 * i / RATE) * vol
	else:
		var tab: PackedFloat32Array = tables[inst]
		var inc := freq * 1024.0 / RATE
		var attack := RATE * (0.12 if inst == PAD else 0.004)
		var release := RATE * (0.2 if inst == PAD else 0.02)
		var fall := exp(-([0.0, 5.0, 2.5, 6.0][inst]) / RATE)  # 撥弦和低音: 每個樣本衰減一點
		var e := pow(fall, a) * vol
		for i in range(a, b):
			buf[(first + i) % n] += tab[int(i * inc) & 1023] * e * minf(1.0, i / attack) * minf(1.0, (length - i) / release)
			e *= fall
