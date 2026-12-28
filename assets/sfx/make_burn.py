# 紙燒起來的聲音 (過場, view/burn.gd): 低低的火聲加上零星的劈啪。自己算的波形, 沒有用別人的聲音。
# 用法: python3 assets/sfx/make_burn.py  (要 numpy)
import os, wave
import numpy as np

RATE = 22050
N = int(RATE * 1.6)
rng = np.random.default_rng(12)
t = np.arange(N) / RATE


def low(x, hz):  # 一階低通
    k = 1 - np.exp(-2 * np.pi * hz / RATE)
    y = np.empty_like(x)
    s = 0.0
    for i, v in enumerate(x):
        s += k * (v - s)
        y[i] = s
    return y


noise = rng.standard_normal(N)
roar = low(low(noise, 420), 700) * (1 + 0.5 * low(rng.standard_normal(N), 6) * 40)
hiss = (low(noise, 5200) - low(noise, 1800)) * 0.16
crackle = np.zeros(N)
for _ in range(46):
    at = int(rng.uniform(0.04, 1.35) * RATE)
    size = int(rng.uniform(0.002, 0.011) * RATE)
    pop = rng.standard_normal(size) * np.exp(-np.linspace(0, 6, size)) * rng.uniform(0.15, 0.8)
    crackle[at:at + size] += pop[:max(0, N - at)]
crackle = low(crackle, 5000)
shape = np.minimum(t / 0.22, 1) * np.clip((1.6 - t) / 0.75, 0, 1) ** 1.3
out = (roar / np.abs(roar).max() * 0.5 + hiss + crackle * 0.55) * shape
out = out / np.abs(out).max() * 0.42
with wave.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "burn.wav"), "wb") as f:
    f.setnchannels(1); f.setsampwidth(2); f.setframerate(RATE)
    f.writeframes((out * 32767).astype("<i2").tobytes())
