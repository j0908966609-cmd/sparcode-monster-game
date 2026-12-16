extends RefCounted
# 每台電腦算出來都一樣的 sin/cos。模擬 (sim.gd、logic/) 要轉角度時用這裡的, 不要用 Vector2.from_angle() / .rotated()。
# 為什麼: 引擎的 from_angle / rotated 用的是作業系統的 sinf/cosf, macOS、Windows、Linux 的結果大約每 80 次有 1 次差最後一個位元,
# 同一個種子在不同電腦就跑出不一樣的模擬 (tests/perf_golden.gd 的指紋對不起來)。
# 這裡只用加減乘和整數運算 (IEEE 754 規定結果一定一樣), 算法照 glibc 2.39 的 sinf/cosf (sysdeps/ieee754/flt-32/s_sincosf.h),
# 所以結果和 Linux 上引擎原本算的一模一樣。改這個檔案會改到模擬結果。

const P52 := float(1 << 52)
const HPI_INV := 0x145F306DC9C883 / float(1 << 29)  # 2/PI * 2^24
const HPI := 0x1921FB54442D18 / P52  # PI/2
const PI63 := HPI / float(1 << 62)  # 2PI * 2^-64
const C1 := -0x1FFFFFFD0C621C / float(1 << 54)  # cos 多項式 (常數項是 1)
const C2 := 0x155553E1068F19 / float(1 << 57)
const C3 := -0x16C087E89A359D / float(1 << 62)
const C4 := 0x199343027BF8C3 / P52 / float(1 << 16)
const S1 := -0x1555545995A603 / float(1 << 55)  # sin 多項式
const S2 := 0x11107605230BC4 / float(1 << 59)
const S3 := -0x1994EB3774CF24 / P52 / float(1 << 13)
const SIGN: Array[float] = [1.0, -1.0, -1.0, 1.0]
# 4/PI 的前 192 位元, 角度很大 (>= 120) 時用
const INV_PIO4: Array[int] = [0xa2, 0xa2f9, 0xa2f983, 0xa2f9836e, 0xf9836e4e, 0x836e4e44, 0x6e4e4415, 0x4e441529,
	0x441529fc, 0x1529fc27, 0x29fc2757, 0xfc2757d1, 0x2757d1f5, 0x57d1f534, 0xd1f534dd, 0xf534ddc0,
	0x34ddc0db, 0xddc0db62, 0xc0db6295, 0xdb629599, 0x6295993c, 0x95993c43, 0x993c4390, 0x3c439041]


# 和 Vector2.from_angle(angle) 一樣: (cos, sin)
static func from_angle(angle: float) -> Vector2:
	var y := Vector2(angle, 0.0).x  # 先收成 32 位元浮點數, 和引擎一樣
	var ay := absf(y)
	if ay < 0.75:
		if ay < 0.000244140625:  # 2^-12
			return Vector2(1.0, y)
		return Vector2(_cos(y * y, 1.0), _sin(y, y * y))
	if not is_finite(y):
		return Vector2(NAN, NAN)
	var x: float
	var n: int  # 第幾個象限 (奇數時 sin、cos 對調)
	var q: int  # 決定正負號
	if ay < 120.0:
		n = (int(y * HPI_INV) + 0x800000) >> 24
		x = y - n * HPI
		q = n
	else:
		var b := PackedByteArray([0, 0, 0, 0])
		b.encode_float(0, y)
		var xi := b.decode_u32(0)
		var at := (xi >> 26) & 15
		var m := (((xi & 0xffffff) | 0x800000) << ((xi >> 23) & 7)) & 0xffffffff
		var r := ((m * INV_PIO4[at + 8]) >> 32) & 0xffffffff | ((m * INV_PIO4[at]) & 0xffffffff) << 32
		r += m * INV_PIO4[at + 4]
		n = ((r + (1 << 61)) >> 62) & 3
		x = float(r - (n << 62)) * PI63
		q = n + (xi >> 31)
	var a := _sin(x * SIGN[q & 3], x * x)
	var b2 := _cos(x * x, -1.0 if q & 2 else 1.0)
	return Vector2(a, b2) if n & 1 else Vector2(b2, a)


# 和 v.rotated(angle) 一樣
static func rotated(v: Vector2, angle: float) -> Vector2:
	var t := from_angle(angle)
	var a := Vector2(v.x * t.x, v.y * t.y)  # 每一步都先收成 32 位元, 和引擎一樣
	var b := Vector2(v.x * t.y, v.y * t.x)
	return Vector2(a.x - a.y, b.x + b.y)


static func _sin(x: float, x2: float) -> float:
	var x3 := x * x2
	return (x + x3 * S1) + (x3 * x2) * (S2 + x2 * S3)


static func _cos(x2: float, k: float) -> float:
	var x4 := x2 * x2
	return ((k + x2 * (k * C1)) + x4 * (k * C2)) + (x4 * x2) * (k * C3 + x2 * (k * C4))
