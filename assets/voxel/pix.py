# 把 Blender 拍的 (kit.py 存的 npz) 變成像素圖: 只用王城圖裡的顏色、描邊、每個像素朝哪裡和在哪
import numpy as np
hx = lambda c: np.array([int(c[i:i + 2], 16) for i in (0, 2, 4)], np.float32) / 255
TOWN = np.array([hx(c) for c in '''1e1914 2b241b 3c2b1d 342d23 453221 4a3522 543a24 5a4029 65482d 6b4b2d 79522f 7d5431 885d36 8c6541 946c4a 9e7249 a17958 a68155 b98f60 c9a878
3a332e 443c36 544e49 5a5042 5f5955 6b5c50 726051 7e6a5c 836951 8d7d72 98887b a89a8c b8aca0 3a3633 4a4642 56524d 615c57 6d6762 5a241c 73291f 8a3226 9c4030 af8b46 3c3a1c 4d4a22 5d5829 6f7230'''.split()])
LINE = hx('1a1721')
MORE = np.concatenate([TOWN, np.array([hx(c) for c in '3d5260 56707e 7d9aa6 a9c2c8 d2dfdc 39481f 4f6330 6b8240 8a9c52'.split()])])  # 車廂件多的顏色: 冰、藥草
BRASS = np.array([hx(c) for c in '4a3a22 6b5430 8c6e3a af8b46 c4a05a'.split()])  # 黃銅的柱頭、鐵片
ROCK = np.array([hx(c) for c in '1e1914 2d271e 3a332e 443c36 544e49 5f5955 6b5c50 726051 7e6a5c 8d7d72 98887b 33391a 4c5825 5e682a 707830 777d38'.split()])  # 岩壁: 採石場的石頭、草地的草
def snap(c, pal=TOWN):  # 金色、紅色只給真的金的、紅的東西, 不然木板上會有一條一條橘色
    far = ((c[:, None] - pal) ** 2 * [.9, 1.4, .7]).sum(-1); r = np.maximum(c[:, 0], .01); far += (np.abs(pal - hx('af8b46')).sum(-1) < .01) * (((r - c[:, 2]) / r < .54) | (c[:, 1] / r < .755))[:, None] * 9; far += ((pal[:, 0] - pal[:, 1] > .2) & (pal[:, 1] < .3)) * ((r - c[:, 1]) / r < .5)[:, None] * 9; return pal[far.argmin(1)]
def load(path):
    d = np.load(path); return {k: d[k] for k in d}
def pixels(d, edge=5., pal=TOWN, gain=1.04):
    """回傳 rgb (X, 排, 4)、法線、種類 (0 朝上 1 朝前)、y、z (世界的格子)、深度 y + z (沒東西是 nan)"""
    d = {k: np.pad(v, [(1, 1), (1, 1)] + [(0, 0)] * (v.ndim - 2)) if v.ndim > 1 else v for k, v in d.items()}  # 四周留一格, 描邊才不會從另一頭繞回來
    on = d['cov'] > .5; col = d['col'] * gain; X, H = on.shape
    # 縮小後變糊: 和附近比, 差別拉大一點
    w = on * 1.; s = np.zeros_like(col); n = np.zeros((X, H))
    for i in (-1, 0, 1):
        for j in (-1, 0, 1): r = np.roll(np.roll(w, i, 0), j, 1); s += np.roll(np.roll(col * w[..., None], i, 0), j, 1); n += r
    col = np.clip(np.where(on[..., None], col + .55 * (col - s / np.maximum(n, 1)[..., None]), 0), 0, 1); P, N = d['pos'], d['nor']; deep = np.where(on, P[..., 1] + P[..., 2], np.nan)
    kind = np.where(N[..., 1] >= N[..., 2], 0, 1); rgb = np.zeros((X, H, 4), np.float32); rgb[on, :3] = snap(col[on], pal); g = on & d['brass']; rgb[g, :3] = snap(col[g], BRASS); D = np.where(on, deep, -1e4)
    rim = np.zeros((X, H), bool); y, z = P[..., 1].copy(), P[..., 2].copy(); q = D.copy()
    for ax in (0, 1):
        for sg in (1, -1):
            nb = np.roll(D, sg, ax); inner = on & (nb - D > edge) & (nb > -9e3); rgb[inner, :3] = snap(col[inner] * .55, pal)
            hit = ~on & (nb > -9e3) & (q < -9e3); q[hit] = nb[hit]; rim |= hit; z[hit] = np.roll(P[..., 2], sg, ax)[hit]; kind[hit] = 1
    rgb[on, 3] = np.where(d['glow'][on], 200 / 255, 1); g = on & d['glow']; rgb[g, :3] = np.clip(d['col'][g], 0, 1)
    light = np.zeros((X, H))
    for ax in (0, 1):
        for sg in (1, -1): light = np.maximum(light, np.roll(np.where(on, rgb[..., :3].mean(-1), 0), sg, ax))
    rgb[rim, :3] = np.where((light > .36)[rim][:, None], hx('3a2c29'), hx('2b2422')); rgb[rim, 3] = 150 / 255; N = np.where(rim[..., None], [0, 0, 1], N)
    return tuple(v[1:-1, 1:-1] for v in (rgb, N, kind, y, z, np.where(q < -9e3, np.nan, q)))
if __name__ == '__main__':
    import sys; from PIL import Image
    im = []
    for p in sys.argv[2:]:
        a = pixels(load(p))[0]; r = a.transpose(1, 0, 2).copy(); al = (r[..., 3:] > 0) * 1.; im.append(Image.fromarray(((r[..., :3] * al + hx('5b6b3c') * (1 - al)) * 255).astype(np.uint8)))
    Z = int(sys.argv[1]); o = Image.new('RGB', (sum(i.width for i in im) * Z, max(i.height for i in im) * Z)); x = 0
    for i in im: o.paste(i.resize((i.width * Z, i.height * Z), 0), (x, 0)); x += i.width * Z
    o.save('pv.png'); print(o.size)
