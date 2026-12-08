extends RefCounted
# 原創音效, 用程式合成。
# shortcut: 之後有正式音效檔就整個換掉

const RATE := 22050

# 產生一段 16-bit 單聲道聲音: wave 是 "noise" 或 "square", 頻率從 f0 滑到 f1
static func tone(length: float, f0: float, f1: float, wave: String, volume := 0.5) -> AudioStreamWAV:
	var n := int(length * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	var hold := 0.0
	for i in n:
		var t := float(i) / n
		var f := lerpf(f0, f1, t)
		phase += f / RATE
		var v := 0.0
		if wave == "noise":
			if fmod(phase, 1.0) < f / RATE:  # 每個週期換一次值, 頻率越低越悶
				hold = randf_range(-1.0, 1.0)
			v = hold
		else:
			v = 1.0 if fmod(phase, 1.0) < 0.5 else -1.0
		v *= volume * pow(1.0 - t, 2)  # 快速衰減
		data.encode_s16(i * 2, int(v * 32767))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = data
	return s

static func arpeggio(notes: Array, each: float) -> AudioStreamWAV:
	var data := PackedByteArray()
	for f in notes:
		data.append_array(tone(each, f, f, "square", 0.3).data)
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = data
	return s

static func all() -> Dictionary:
	return {
		"hit": tone(0.05, 3200, 1400, "noise", 0.35),
		"kill": tone(0.12, 520, 90, "square", 0.3),
		"zap": tone(0.25, 6000, 600, "noise", 0.5),
		"boom": tone(0.3, 900, 120, "noise", 0.6),
		"hurt": tone(0.1, 220, 110, "square", 0.35),
		"level": arpeggio([523.0, 659.0, 784.0, 1047.0], 0.07),
		"gem": tone(0.04, 1800, 2400, "square", 0.12),
	}
