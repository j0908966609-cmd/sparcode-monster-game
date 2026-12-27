# 把 Codex 畫的圖層 (art_drafts/camp_map_pixel_2026-12-28/layers) 收成遊戲用的小圖。一格在畫面上是 2 個單位 (畫面高 800 = 400 格)
# 要 pillow 和 numpy: python3 assets/camp_scene/make_camp_scene.py
from pathlib import Path
from PIL import Image
import numpy as np

HERE = Path(__file__).parent
SRC = HERE.parent.parent / "art_drafts/camp_map_pixel_2026-12-28/layers"
PAPER = 360  # 地圖紙多高


def shrink(img, size):
    """每格取裡面最有代表性的一點, 不混色; 透明的邊只有全有或全無"""
    w, h = size
    a = np.asarray(img.convert("RGBA").resize((w * 4, h * 4), Image.NEAREST)).astype(int)
    a = a.reshape(h, 4, w, 4, 4).transpose(0, 2, 1, 3, 4).reshape(h * w, 16, 4)
    solid = a[:, :, 3] >= 128
    d = np.abs(a[:, :, None, :3] - a[:, None, :, :3]).sum(3) * solid[:, None, :]
    cost = d.sum(2) + (~solid) * 10**6
    out = a[np.arange(h * w), cost.argmin(1)]
    out[:, 3] = np.where(solid.mean(1) >= 0.5, 255, 0)
    out[out[:, 3] == 0] = 0
    return out.reshape(h, w, 4).astype("uint8")


def frames(name, cols, rows, scale):
    """切格、對齊 (用下半身)、把幾乎沒變的點換回第一格: 播放時只有真的在動的地方會變"""
    img = Image.open(SRC / f"{name}.png").convert("RGBA")
    cw, ch = img.width // cols, img.height // rows
    cells = [shrink(img.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch)), (round(cw * scale), round(ch * scale))) for r in range(rows) for c in range(cols)]
    base = cells[0]
    ys = np.nonzero(base[:, :, 3].any(1))[0]
    low = ys[0] + (ys[-1] - ys[0]) * 2 // 3
    done = [base]
    for f in cells[1:]:
        best = min(((np.abs(np.roll(f, (dy, dx), (0, 1))[low:].astype(int) - base[low:]).sum(), dy, dx) for dy in range(-8, 9) for dx in range(-8, 9)))
        done.append(np.roll(f, best[1:], (0, 1)))
    return done


def settle(done, limit=70):
    base = done[0].astype(int)
    out = [done[0]]
    for f in done[1:]:
        diff = np.abs(f.astype(int) - base).sum(2)
        moved = diff > limit
        p = np.pad(moved, 1).astype(int)  # 附近 3x3 有 4 點以上在動才算真的在動
        near = sum(p[1 + y:p.shape[0] - 1 + y, 1 + x:p.shape[1] - 1 + x] for y in (-1, 0, 1) for x in (-1, 0, 1))
        keep = near >= 4
        out.append(np.where(keep[..., None], f, done[0]))
    return out


def strip(name, done):
    alpha = np.any([f[:, :, 3] > 0 for f in done], 0)
    ys, xs = np.nonzero(alpha.any(1))[0], np.nonzero(alpha.any(0))[0]
    box = slice(ys[0], ys[-1] + 1), slice(xs[0], xs[-1] + 1)
    img = Image.fromarray(np.concatenate([f[box] for f in done], 1))
    save(img, name)
    print(name, "一格", (img.width // len(done), img.height), "共", len(done))


def save(img, name):
    img.save(HERE / f"{name}.png", optimize=True)


def windy(img):
    """樹和草拆成另外一張, 遊戲裡才能被風吹 (view/camp_scene.gd)。樹後面用旁邊的山或天補幾格, 樹擺動時不會露出原本的樹邊"""
    r, g, b, a = (img[:, :, i].astype(int) for i in range(4))
    y = np.arange(img.shape[0])[:, None]
    hill = (b > g + 14) & (b > r)  # 山是藍紫色
    tree = (a > 0) & ~hill & (y < 236)
    trees = np.where(tree[..., None], img, 0)
    back, left = img.copy(), tree.copy()
    for _ in range(4):
        for dy, dx in ((0, 1), (0, -1), (-1, 0)):
            near, clear = np.roll(back, (dy, dx), (0, 1)), ~np.roll(left, (dy, dx), (0, 1))
            edge = left & clear & (y > 0)
            back[edge] = near[edge]
            left = left & ~edge
    blade = (a > 0) & (y > 236) & (g > r + 4) & (g >= b)
    return back, trees, np.where(blade[..., None], img, 0)


def loop(img, lap=60):
    """左右接起來: 頭尾疊 60 格, 沿著差最少的一條線剪開"""
    w = img.shape[1] - lap
    head, tail = img[:, :lap], img[:, w:]
    cost = np.abs(head[:, :, :3].astype(int) - tail[:, :, :3]).sum(2).astype(float)
    for i in range(1, len(cost)):
        p = np.pad(cost[i - 1], 1, constant_values=1e9)
        cost[i] += np.minimum(np.minimum(p[:-2], p[1:-1]), p[2:])
    out, x = img[:, :w].copy(), int(cost[-1].argmin())
    for i in range(len(cost) - 1, -1, -1):
        out[i, :x] = tail[i, :x]
        if i:
            lo = max(0, x - 1)
            x = lo + int(cost[i - 1][lo:x + 2].argmin())
    return out


def main():
    ground, trees, grass = windy(shrink(Image.open(SRC / "ground.png"), (711, 400)))
    save(Image.fromarray(ground), "ground")
    save(Image.fromarray(trees), "trees")
    save(Image.fromarray(grass), "grass")
    save(Image.fromarray(loop(shrink(Image.open(SRC / "sky.png").crop((0, 330, 1672, 810)), (711, 204)))).convert("RGB"), "sky")
    paper = Image.open(SRC / "paper.png")
    paper = paper.crop(paper.getchannel("A").point(lambda v: 255 * (v > 127)).getbbox())
    save(Image.fromarray(shrink(paper, (round(paper.width * PAPER / paper.height), PAPER))), "paper")
    strip("beast", settle(frames("beast", 2, 2, 0.435)))
    strip("fire", frames("fire", 4, 2, 0.235))
    for h in ("warrior", "hunter", "warlock", "engineer"):
        strip(h, settle(frames(h, 2, 2, 0.26)))
    full = Image.open(SRC / "full.png").convert("RGB")
    seals = {"start": (972, 766), "forest": (1112, 386), "valley": (1461, 647), "hunt": (1529, 431), "ruins": (1309, 532)}
    out = []
    for at in seals.values():  # 圓章: 圓形剪下來, 裡面留著紙
        s = np.asarray(Image.fromarray(shrink(full.crop((at[0] - 57, at[1] - 57, at[0] + 57, at[1] + 57)), (42, 42)))).copy()
        y, x = np.mgrid[:42, :42]
        s[np.hypot(x - 20.5, y - 20.5) > 20.8] = 0
        out.append(s)
    skull = shrink(full.crop((1420, 130, 1556, 286)), (52, 60))
    red = (skull[:, :, 0].astype(int) - skull[:, :, 1] > 45) & (skull[:, :, 0] < 150)
    skull[~red] = 0
    save(Image.fromarray(np.concatenate(out, 1)), "seals")
    y, x = np.mgrid[:52, :52]
    far = np.hypot(x - 25.5, y - 25.5)
    ring = np.zeros((52, 52, 4), "uint8")  # 圓章外圈, 遊戲裡染成地圖的顏色
    ring[(far > 20.5) & (far < 24.6)] = 255
    save(Image.fromarray(ring), "ring")
    y, x = np.mgrid[:240, :240]
    far = np.hypot(x - 119.5, (y - 119.5) * 1.35) / 120
    glow = np.zeros((240, 240, 4), "uint8")  # 火光: 一圈一圈的, 不是漸層
    glow[:, :, :3] = 255
    glow[:, :, 3] = np.floor(np.clip(1 - far, 0, 1) * 8 + ((x + y) % 2) * 0.4) / 8 * 255 * (far < 1)
    save(Image.fromarray(glow), "glow")
    save(Image.fromarray(skull), "boss")


main()
