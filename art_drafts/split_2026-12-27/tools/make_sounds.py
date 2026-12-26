# 程式合成 #432 F 的聲音，不用外部素材。需要 numpy、scipy、soundfile。
# 用法：python make_sounds.py <輸出資料夾>
# 循環檔：尾巴淡接回開頭，首尾直接相連。
import sys
from pathlib import Path
import numpy as np
import soundfile as sf
from scipy.signal import butter, sosfilt

SR = 44100
OUT = Path(sys.argv[1])
rng = np.random.default_rng(432)


def n(sec): return int(sec * SR)
def noise(sec): return rng.standard_normal(n(sec))
def band(x, lo, hi, order=2): return sosfilt(butter(order, [lo, hi], "band", fs=SR, output="sos"), x)
def low(x, hz, order=2): return sosfilt(butter(order, hz, "low", fs=SR, output="sos"), x)
def lowc(x, hz): return low(np.concatenate([x, x]), hz)[len(x):]  # 循環檔用：濾波後首尾仍相連
def norm(x): return x / (np.max(np.abs(x)) + 1e-9)


def env(sec, decay, attack=0.002):
    t = np.arange(n(sec)) / SR
    return np.minimum(1, t / attack) * np.exp(-t / decay)


def put(buf, x, at, vol=1.0, wrap=False):
    i = n(at)
    if wrap:  # 超出結尾的部分繞回開頭，循環才不會斷
        np.add.at(buf, (np.arange(len(x)) + i) % len(buf), x * vol)
    else:
        x = x[: max(0, len(buf) - i)]
        buf[i:i + len(x)] += x * vol


def wood(f, decay=0.05, sec=0.3, click=0.5):
    """敲木頭：幾個不成倍數的共振，加一點悶的敲擊聲"""
    t = np.arange(n(sec)) / SR
    x = sum(a * np.sin(2 * np.pi * f * r * t + p) * np.exp(-t / (decay / r ** 0.6))
            for r, a, p in [(1, 1, 0), (2.36, .5, 1), (3.9, .25, 2), (5.6, .12, .5)])
    return norm(x * np.minimum(1, t / 0.0015) + click * norm(low(noise(sec), 2200)) * env(sec, 0.012))


def thud(f, decay=0.12, sec=0.5):
    """重腳步：往下掉的低音，加泥土聲"""
    t = np.arange(n(sec)) / SR
    ph = 2 * np.pi * np.cumsum(f * (1 + 0.8 * np.exp(-t / 0.03))) / SR
    dirt = norm(band(noise(sec), 120, 900)) * env(sec, 0.07, 0.006)
    end = np.minimum(1, (sec - t) / 0.1)  # 尾巴收乾淨
    return norm(np.sin(ph) * env(sec, decay, 0.005) + 0.45 * dirt) * end


def creak(sec, f0, f1, rate=38):
    """木頭被扭的吱嘎：一連串很密、不太規則的小敲擊，通過木頭的共振"""
    x = np.zeros(n(sec)); t = 0.0
    while t < sec:
        x[min(len(x) - 1, n(t))] += rng.uniform(.4, 1)
        t += rng.uniform(.75, 1.25) / (rate * (0.7 + 0.8 * t / sec))
    y = sum(band(x, f * .93, f * 1.07, 1) * a for f, a in [(f0, 1), (f1, .7), (f1 * 1.9, .3)])
    return norm(y) * np.sin(np.pi * np.linspace(0, 1, len(y))) ** .7


def loop(x, fade):
    """x 比成品長 fade 秒；多出來的尾巴等功率淡接到開頭"""
    f = n(fade); body = x[:-f].copy(); a = np.linspace(0, np.pi / 2, f)
    body[:f] = body[:f] * np.sin(a) + x[-f:] * np.cos(a)
    return body


def slow(sec, lo, hi, knots):
    """慢慢起伏的音量，首尾同值"""
    k = rng.uniform(lo, hi, knots); k = np.append(k, k[0])
    p = np.linspace(0, knots, n(sec), endpoint=False); i = p.astype(int); f = (1 - np.cos((p - i) * np.pi)) / 2
    return k[i] * (1 - f) + k[i + 1] * f


# ---- 短聲 ----
def ladder():
    x = np.zeros(n(.42)); put(x, wood(230, .05), 0); put(x, wood(300, .035), .13, .45)
    put(x, creak(.2, 520, 900, 60), .17, .12); return x

def deck():
    x = np.zeros(n(.42)); put(x, wood(125, .085, .4, .35), 0); put(x, wood(180, .05), .035, .4); return x

def crack(size):
    sec, f, snaps = [(.45, 420, 4), (.8, 290, 8), (1.4, 180, 15)][size]
    x = np.zeros(n(sec))
    put(x, creak(sec * .4, f * 1.6, f * 2.7, 50), 0, .25)
    for i in range(snaps):
        at = sec * (.18 + .5 * (i / snaps) ** 1.3) + rng.uniform(0, .015)
        s = norm(band(noise(.08), 500, 3600)) * env(.08, .009)
        put(x, s, at, rng.uniform(.25, .6)); put(x, wood(f * rng.uniform(.8, 1.7), .04), at, rng.uniform(.3, .7))
    if size: put(x, thud([0, 95, 62][size], .1 + .08 * size, .6), sec * .5, .5 + .3 * size)
    return x

# ---- 循環 ----
def beast(steps, sec, f, start=False):
    x = np.zeros(n(sec))
    for i, at in enumerate(steps):
        g = rng.uniform(.8, 1) * (.55 + .45 * i / max(1, len(steps) - 1) if start else 1)
        put(x, thud(f * rng.uniform(.92, 1.08)), at, g, not start)
        put(x, thud(f * 1.25), at + .11, g * .4, not start)  # 後腳跟著落地
        put(x, creak(.35, 420, 760, 30), at + .2, .06, not start)  # 背上木平台晃
    return x

def rain():
    s = 10; x = loop(.5 * norm(band(noise(s + 1), 500, 5200)) + .35 * norm(low(noise(s + 1), 500)), 1) * slow(s, .8, 1, 5)
    for _ in range(420):  # 近處的雨滴
        f = rng.uniform(900, 2600); t = np.arange(n(.03)) / SR
        put(x, np.sin(2 * np.pi * f * t * (1 + 4 * t)) * np.exp(-t / .006) * np.minimum(1, t / .001), rng.uniform(0, s), rng.uniform(.03, .12), True)
    return x

def snow_wind():
    s = 10; x = np.zeros(n(s))
    for lo, hi, v in [(90, 260, 1), (260, 520, .7), (520, 900, .28)]:
        x += loop(norm(band(noise(s + 1.5), lo, hi)), 1.5) * slow(s, .15, 1, 5) * v
    return x

def waterwheel():
    s = 10; x = loop(norm(band(noise(s + 1), 250, 1800)) * .11 + norm(low(noise(s + 1), 350)) * .1, 1) * slow(s, .8, 1, 6)
    for i in range(10):  # 每秒一片槳：入水、木軸吱嘎
        sp = norm(band(noise(.5), 300, 1900)) * env(.5, .13, .05)
        put(x, sp, i + .1, rng.uniform(.4, .55), True); put(x, wood(110, .07, .4, .1), i + .06, .3, True)
        if i % 2 == 0: put(x, creak(.6, 340, 610, 26), i + .45, .13, True)
    return x

def murmur(sec, people):
    """聽不出字的人聲：每個人是帶嗓音共振、一個音節一個音節的聲音，疊在一起"""
    x = np.zeros(n(sec)); V = [(700, 1150), (450, 1900), (330, 2200), (500, 900), (600, 1700)]
    for _ in range(people):
        f0 = rng.uniform(95, 215); at = rng.uniform(0, sec); end = at + sec; vol = rng.uniform(.25, 1)
        while at < end - .3:
            for _ in range(rng.integers(3, 9)):
                d = rng.uniform(.11, .24); t = np.arange(n(d)) / SR; f = f0 * rng.uniform(.88, 1.18)
                saw = 2 * ((f * t * (1 - .08 * t / d)) % 1) - 1; a, b = V[rng.integers(len(V))]
                v = (band(saw, a * .85, a * 1.15, 1) + .5 * band(saw, b * .9, b * 1.1, 1)) * np.sin(np.pi * t / d) ** .8
                put(x, v, at % sec, vol, True); at += d * rng.uniform(.85, 1.1)
            at += rng.uniform(.3, 1.5)
    return norm(lowc(x, 2600))

def market():
    s = 10; x = murmur(s, 16) * .7 + loop(norm(band(noise(s + 1), 150, 900)), 1) * .06
    for _ in range(9): put(x, wood(rng.uniform(180, 520), .04), rng.uniform(0, s), rng.uniform(.08, .2), True)
    return x

def echo(x):
    y = x.copy()
    for d, g in [(.083, .4), (.137, .32), (.211, .25), (.317, .18), (.463, .12), (.71, .07)]: y += np.roll(lowc(x, 1800), n(d)) * g
    return y

def throne():
    s = 10; x = loop(norm(low(noise(s + 1.5), 170)), 1.5) * slow(s, .5, .9, 4) * .5
    x += loop(norm(band(noise(s + 1.5), 260, 480)), 1.5) * slow(s, .05, .4, 4) * .3  # 破屋頂的風
    for _ in range(70):  # 火盆
        put(x, norm(band(noise(.03), 700, 3800)) * env(.03, rng.uniform(.002, .006)), rng.uniform(0, s), rng.uniform(.04, .2), True)
    for at in (2.3, 7.1): put(x, wood(700, .06, .3, .1), at, .12, True)  # 屋頂掉下來的水滴
    return echo(x)

def gate():
    x = np.zeros(n(2.4))
    put(x, wood(95, .1, .4), 0, .5); put(x, creak(1.4, 210, 390, 24), .12, .5)
    put(x, low(noise(1.5), 220) * np.sin(np.pi * np.linspace(0, 1, n(1.5))) * 1.2, .15, .5)
    put(x, thud(58, .28, .9), 1.5, 1); y = echo(np.append(x, np.zeros(n(.8)))); y[-n(.5):] *= np.linspace(1, 0, n(.5)); return y


# 檔名: (做法, 是不是循環, 目標 RMS dB)
SOUNDS = {
    "climb_ladder": (ladder, 0, -24), "step_deck": (deck, 0, -24),
    "beast_start": (lambda: beast([.15, 1.15, 1.95, 2.65, 3.3], 4, 62, True), 0, -23),
    "beast_walk_loop": (lambda: beast([.1, 1.1, 2.1, 3.1], 4, 62), 1, -25),
    "wagon_crack_s": (lambda: crack(0), 0, -23), "wagon_crack_m": (lambda: crack(1), 0, -22), "wagon_crack_l": (lambda: crack(2), 0, -21),
    "town_rain_loop": (rain, 1, -30), "town_snowwind_loop": (snow_wind, 1, -28),
    "town_waterwheel_loop": (waterwheel, 1, -29), "town_market_loop": (market, 1, -29),
    "castle_gate_open": (gate, 0, -23), "throne_room_loop": (throne, 1, -30),
}

if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name, (make, is_loop, db) in SOUNDS.items():
        x = make(); x = x - x.mean()
        x = x * 10 ** (db / 20) / np.sqrt(np.mean(x ** 2))
        x = np.tanh(x / .5) * .5  # 尖峰壓在 -6 dB 以下
        if not is_loop: x[-n(.01):] *= np.linspace(1, 0, n(.01))
        with sf.SoundFile(OUT / (name + ".ogg"), "w", SR, 1, format="OGG", subtype="VORBIS") as f:
            for i in range(0, len(x), 4096): f.write(x[i:i + 4096])  # 一次寫太長 libsndfile 會當掉
