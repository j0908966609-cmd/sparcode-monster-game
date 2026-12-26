# 王城的天空: 把 hub_backdrop 的夕陽天空切掉 (hub_land.png), 照同一片雲的形狀另外上色成早晨、白天、晚上 (hub_sky_*.png)。
# 太陽、月亮不畫在天空上: 另外各一張小圖, 照時間沿著弧線走。
# 用法 (在專案資料夾, 要 Pillow、numpy、scipy): python assets/town_hub/make_sky.py
import os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
hx = lambda s: np.array([int(s[i:i+2], 16) for i in (0, 2, 4)]) / 255
SUN, SUN_R, TALL = (107, 115), 28, 150  # 太陽在哪、多大; 天空最低到哪
src = np.asarray(Image.open(HERE + 'hub_backdrop.png').convert('RGB')).astype(float) / 255
r, g, b = src[..., 0], src[..., 1], src[..., 2]
lum = src @ [.3, .59, .11]
yy, xx = np.mgrid[:400, :640]
# 山的稜線和城堡的外框是對著原圖量的 (石頭和傍晚的雲顏色太像, 用算的會切壞); 樹用顏色分
RIDGE = [(0, 127), (10, 128), (20, 129), (35, 127), (52, 125), (62, 128), (75, 132), (85, 133), (95, 135), (107, 137), (118, 136), (130, 132), (142, 129), (158, 127), (170, 130), (182, 133), (200, 137), (212, 138), (222, 135), (232, 132), (245, 135), (262, 139), (278, 142), (296, 142)]
CASTLE = [(441, 150), (441, 99), (443, 98), (458, 98), (458, 105), (461, 102), (466, 102), (466, 95), (465, 90), (462, 90), (462, 88), (465, 86), (470, 81), (473, 78), (473, 70), (474, 70), (474, 79), (479, 82), (483, 88), (483, 90), (482, 95), (481, 98), (484, 98), (484, 95), (488, 92), (491, 92), (491, 84), (488, 83), (488, 79), (493, 78), (501, 77), (501, 71), (500, 66), (503, 64), (509, 64), (511, 66), (511, 70), (519, 70), (519, 66), (518, 61), (516, 60), (518, 58), (525, 52), (525, 42), (526, 42), (526, 51), (531, 54), (536, 60), (535, 66), (534, 70), (540, 69), (549, 71), (549, 76), (548, 78), (548, 90), (552, 89), (552, 87), (558, 82), (563, 78), (563, 68), (564, 68), (564, 77), (570, 81), (576, 87), (575, 92), (573, 97), (578, 95), (586, 94), (594, 97), (594, 104), (600, 150)]
m = Image.new('L', (640, 400)); d = ImageDraw.Draw(m)
d.polygon([(0, 399)] + RIDGE + [(296, 399)], fill=1); d.polygon(CASTLE, fill=1)
sky = (np.asarray(m) == 0) & (yy < TALL) & ((b > g * .82) | (r > g * 1.3) | (xx < 296))
lab, _ = nd.label(sky); sky = lab == lab[2, 2]
sky |= nd.binary_fill_holes(sky) & (nd.uniform_filter(sky.astype(float), 3) > .7) & (np.asarray(m) == 0)

land = np.dstack([src, ~sky])
Image.fromarray((land * 255).round().astype(np.uint8)).save(HERE + 'hub_land.png')

# 雲的形狀: 每個點比附近亮多少。太陽那一塊拿旁邊的雲補上
part = lum[:TALL].copy()
halo = np.hypot(xx - SUN[0], yy - SUN[1])[:TALL]
solid = ~sky[:TALL] | (halo < SUN_R)
soft = lambda a, s: nd.gaussian_filter(np.where(solid, 0, a), s) / (nd.gaussian_filter((~solid).astype(float), s) + 1e-3)
puff = np.where(solid, 0, np.clip((part - soft(part, 22)) * 5.5 + .12, -.5, 1))
fade = np.clip((SUN_R + 14 - halo) / 14, 0, 1)
puff = puff * (1 - fade) + np.roll(puff, -80, 1) * fade
up = (yy[:TALL] / 140.0).clip(0, 1)[..., None]
rnd = np.random.default_rng(7)
for name, top, low, cloud, shade in (('dawn', '5d6690', 'e3b394', 'f3cfae', '78708f'), ('day', '5f93b8', 'b4d0d2', 'eef0e6', '7fa5bd'), ('night', '10152e', '2c3558', '3d4668', '0c1026')):
    base = hx(top) * (1 - up) + hx(low) * up
    k = puff[..., None]
    out = np.where(k > 0, base * (1 - k) + hx(cloud) * k, base * (1 + k * .8) + hx(shade) * -k * .8)
    pic = Image.fromarray((out.clip(0, 1) * 255).astype(np.uint8)).quantize(28, dither=0).convert('RGB')
    if name == 'night':  # 星星 (不閃)
        a = np.asarray(pic).copy()
        for _ in range(95):
            x, y = int(rnd.integers(0, 640)), int(125 * rnd.random() ** 1.4)
            if puff[y, x] < .22:
                a[y, x] = (hx(('5c678f', '8b97b8', 'd5dcea')[rnd.choice(3, p=[.5, .35, .15])]) * 255).astype(int)
        pic = Image.fromarray(a)
    pic.save(HERE + 'hub_sky_%s.png' % name)

# 傍晚: 原圖把太陽塗掉 (拿右邊同樣高的天空補, 一排一排調成一樣的顏色), 太陽自己會走 (view/town.gd 的 paint_sky)
dusk = src[:TALL].copy()
side = np.roll(dusk, -72, 1)
for y in range(TALL):
    near = (halo[y] > SUN_R + 2) & (halo[y] < SUN_R + 14)
    far = np.roll(near, 72)
    if near.any():
        side[y] += dusk[y][near & sky[y]].mean(0) - dusk[y][far & sky[y]].mean(0) if (near & sky[y]).any() and (far & sky[y]).any() else 0
hide = np.clip((SUN_R + 5 - halo) / 4, 0, 1)[..., None]
dusk = (dusk * (1 - hide) + side * hide).clip(0, 1)
Image.fromarray((dusk * 255).astype(np.uint8)).save(HERE + 'hub_sky_dusk.png')

# 雲有多厚 (太陽、月亮走到雲後面會被遮住), 分四階
thick = (np.clip((puff - .2) / .6, 0, 1) * 3).round() / 3 * .9
Image.fromarray((thick * 255).astype(np.uint8)).save(HERE + 'hub_clouds.png')

# 太陽、月亮各一張小圖, 中心在圖的正中間
def ball(n, rad, bands):  # bands: [離左上受光處多遠以內, 顏色]
    y, x = np.mgrid[:n, :n] - (n - 1) / 2
    out = np.zeros((n, n, 4))
    for reach, color in reversed(bands):
        out[np.hypot(x, y - .15 * rad) < reach * rad] = [*hx(color), 1]
    out[np.hypot(x, y) > rad] = 0
    return out, x, y
sun, _, _ = ball(52, 25, [(.5, 'fff4c4'), (.8, 'ffe59a'), (1.0, 'ffd272'), (1.2, 'f7bc58')])
Image.fromarray((sun * 255).astype(np.uint8)).save(HERE + 'hub_sun.png')
# 月亮: 沙子軒 #433 的五個月相 (八倍大, 縮回 1/8 就是原本的格子), 壓暗一點配夜空
discs = np.asarray(Image.open(HERE + '../../art_drafts/split_2026-12-27/source/hub_moon_disc.png').convert('RGB').resize((320, 64), 0)).astype(float)
solid = np.minimum(discs[..., 0], discs[..., 2]) - discs[..., 1] < 90
discs = np.dstack([discs * (.86, .88, .94), solid * 255]).astype(np.uint8)
for i in range(5):
    Image.fromarray(discs[8:56, 64 * i + 8:64 * i + 56]).save(HERE + f'hub_moon_{i}.png')
