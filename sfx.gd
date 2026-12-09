extends RefCounted
# 原型用的音效, 用程式合成。正式版會換掉。

const RATE := 22050

# 一段 16-bit 單聲道聲音: wave 是 "noise" 或 "square", 頻率從 f0 滑到 f1
static func tone(length: float, f0: float, f1: float, wave: String, volume: float) -> PackedByteArray:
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
			if fmod(phase, 1.0) < f / RATE:
				hold = randf_range(-1.0, 1.0)
			v = hold
		else:
			v = 1.0 if fmod(phase, 1.0) < 0.5 else -1.0
		v *= volume * pow(1.0 - t, 2)
		data.encode_s16(i * 2, int(v * 32767))
	return data


static func stream(data: PackedByteArray) -> AudioStreamWAV:
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = data
	return s


static func notes(freqs: Array, each: float, volume: float) -> PackedByteArray:
	var data := PackedByteArray()
	for f in freqs:
		data.append_array(tone(each, f, f, "square", volume))
	return data


static func all() -> Dictionary:
	return {
		"hit": stream(tone(0.05, 3200, 1400, "noise", 0.3)),
		"kill": stream(tone(0.12, 520, 90, "square", 0.25)),
		"knife": stream(tone(0.05, 1800, 900, "square", 0.12)),
		"zap": stream(tone(0.25, 6000, 600, "noise", 0.45)),
		"boom": stream(tone(0.3, 900, 120, "noise", 0.5)),
		"hurt": stream(tone(0.1, 220, 110, "square", 0.3)),
		"down": stream(notes([392.0, 330.0, 262.0], 0.12, 0.3)),
		"level": stream(notes([523.0, 659.0, 784.0, 1047.0], 0.07, 0.25)),
		"gem": stream(tone(0.04, 1800, 2400, "square", 0.1)),
		"orb": stream(tone(0.05, 900, 1300, "square", 0.12)),
		"crack": stream(tone(0.15, 2400, 400, "noise", 0.4)),
		"store": stream(notes([659.0, 880.0], 0.06, 0.2)),
		"deny": stream(notes([196.0, 147.0], 0.07, 0.3)),
		"build": stream(notes([330.0, 494.0, 659.0], 0.06, 0.3)),
		"dusk": stream(notes([220.0, 196.0, 165.0], 0.25, 0.3)),
		"dawn": stream(notes([523.0, 659.0, 784.0], 0.18, 0.25)),
		"pickup": stream(notes([784.0, 1047.0], 0.05, 0.22)),
	}
