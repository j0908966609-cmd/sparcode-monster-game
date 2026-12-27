# 在 Blender 裡蓋王城風格的木石物件, 再拍成遊戲要的樣子 (顏色、法線、每個像素在哪)。由 blend.py 叫用, 要用 Blender 的 Python 跑
# 座標和 make_voxel.py 一樣: x 往右、y 往上、z 往鏡頭, 一格 = 一個像素。鏡頭固定往下看 45 度, 畫面第幾排 = z - y
import bpy, math, os
import numpy as np
hx = lambda c: np.array([int(c[i:i + 2], 16) for i in (0, 2, 4)]) / 255
def h(*a):  # 固定的亂數 0..1, 和 make_voxel.py 同一個算法
    s = 0.
    for i, v in enumerate(a): s = s + np.asarray(v, float) * (12.9898, 78.233, 37.719, 9.151)[i]
    return float(np.mod(np.sin(s) * 43758.5453, 1.))
OAK = [hx(c) for c in '6b4b2d 7d5431 885d36 7a5533'.split()]      # 橫板
BEAM = [hx(c) for c in '8c6541 9e7249 946c4a'.split()]            # 粗樑、柱子
PALE, DARK, INK = hx('b98f60'), hx('4a3522'), hx('1e1914')
IRON, STUD = hx('524a46'), hx('9a8e88')
STONE = [hx(c) for c in '7e6f66 8d7d72 72655f 98887b'.split()]
SLATE = [hx(c) for c in '56524d 615c57 4a4642 6d6762'.split()]
RED, GOLD, ROPE = hx('8a3226'), hx('af8b46'), hx('b98f60')

class Kit:
    def __init__(s): s.v, s.f, s.pt, s.fa = [], [], [], []
    def add(s, v, f, grain, col, edge=None, rough=.2, glow=0., moss=1.):
        n = len(s.v); s.v += [tuple(p) for p in v]; s.f += [tuple(i + n for i in q) for q in f]
        s.pt += [(*g, rough, glow, moss) for g in grain]
        for k in range(len(f)): s.fa.append((*(col[k] if isinstance(col, list) else col), 0. if edge is None else edge[k]))
    # moss: 多容易長青苔 (0..1); -1 = 黃銅, 只用 pix.py 的 BRASS 那組顏色
    def beam(s, a, b, w, t, col, seed=0., bev=.7, wob=.25, up=(0, 1, 0), end=None, rough=.22, taper=1., glow=0., moss=1., iso=False):
        """一根方木 (或鐵條; 石塊、草 iso=True, 沒有木紋): 從 a 到 b, 寬 w、高 t, 稜邊削掉一點, 手工鋸的有一點歪"""
        a, b, up = (np.array(q, float) for q in (a, b, up)); d = b - a; L = np.linalg.norm(d); d /= L; r = np.cross(d, up)
        if np.linalg.norm(r) < 1e-3: up = np.array([0., 0, 1]); r = np.cross(d, up)
        r /= np.linalg.norm(r); u = np.cross(r, d); bev = min(bev, w * .35, t * .35); W, T = w / 2, t / 2
        ring = [(-W + bev, -T), (W - bev, -T), (W, -T + bev), (W, T - bev), (W - bev, T), (-W + bev, T), (-W, T - bev), (-W, -T + bev)]
        n = max(1, int(L / 7)); long = 9. if iso else 1.; V, G, F, E = [], [], [], []; around = np.cumsum([0] + [math.dist(ring[i], ring[(i + 1) % 8]) for i in range(8)])
        for i in range(n + 1):
            q = i / n; k = 1 + (taper - 1) * q; off = ((h(seed, i, 1.) - .5) * wob * 2, (h(seed, i, 2.) - .5) * wob * 2) if 0 < i < n else (0, 0)
            for j, (p, o) in enumerate(ring): V.append(a + d * L * q + r * (p * k + off[0]) + u * (o * k + off[1])); G.append((L * q * long + seed * 31.7, around[j] + seed * 17.3, seed * 7.1))
        for i in range(n):
            for j in range(8): F.append((i * 8 + j, i * 8 + (j + 1) % 8, i * 8 + 8 + (j + 1) % 8, i * 8 + 8 + j)); E.append(float(j % 2 == 1))
        m = len(V); V += V[:8] + V[-8:] if n else []; G += [(((p + W) * (9. if iso else 1.) + seed * 3), o + seed * 17.3, seed * 7.1) for p, o in ring * 2]
        F += [tuple(range(m + 7, m - 1, -1)), tuple(range(m + 8, m + 16))]; E += [0., 0.]; c = np.array(col, float); cap = c * 1.12 if end is None else end
        s.add(V, F, G, [c] * (len(F) - 2) + [cap] * 2, E, rough, glow, moss)
    def box(s, x0, x1, y0, y1, z0, z1, col, seed=0., **k):  # 沿著最長的那邊當木紋
        d = (x1 - x0, y1 - y0, z1 - z0); c = ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2); i = k.pop('along', int(np.argmax(d)))
        if i == 0: s.beam((x0, c[1], c[2]), (x1, c[1], c[2]), d[2], d[1], col, seed, **k)
        elif i == 1: s.beam((c[0], y0, c[2]), (c[0], y1, c[2]), d[0], d[2], col, seed, up=(0, 0, 1), **k)
        else: s.beam((c[0], c[1], z0), (c[0], c[1], z1), d[0], d[1], col, seed, **k)
    def tube(s, pts, r, col, seed=0., sides=8, rough=.2, ring=None, glow=0., moss=.4):
        """圓的: 繩子、捲毯、木桶。pts: 一串點; r: 半徑 (可以每點不同); ring: 每段輪流的顏色"""
        P = [np.array(p, float) for p in pts]; R = r if hasattr(r, '__len__') else [r] * len(P); V, G, F, C = [], [], [], []
        for i, p in enumerate(P):
            d = P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]; d /= np.linalg.norm(d) + 1e-9; u = np.cross(d, (0, 0, 1.) if abs(d[2]) < .9 else (0, 1., 0)); u /= np.linalg.norm(u); w = np.cross(d, u)
            for j in range(sides): t = 2 * math.pi * j / sides; V.append(p + (u * math.cos(t) + w * math.sin(t)) * R[i]); G.append((i * 3 + seed * 13, j * R[i] * 6.3 / sides, seed * 5))
        for i in range(len(P) - 1):
            for j in range(sides): F.append((i * sides + j, i * sides + (j + 1) % sides, (i + 1) * sides + (j + 1) % sides, (i + 1) * sides + j)); C.append(np.array(col if ring is None else ring[i % len(ring)], float))
        F += [tuple(range(sides - 1, -1, -1)), tuple(range((len(P) - 1) * sides, len(P) * sides))]; C += [np.array(col, float) * .8] * 2
        s.add(V, F, G, C, None, rough, glow, moss)
    def stud(s, x, y, z, r=.9, col=STUD): s.box(x - r, x + r, y - r, y + r, z - .6, z + .7, col, x + y, wob=0, rough=.05, moss=0)
    def strap(s, x0, x1, y0, y1, z, t=.8, col=IRON, studs=True):  # 貼在前面的鐵片, 兩頭有鉚釘
        s.box(x0, x1, y0, y1, z, z + t, col, x0 + y0, wob=0, rough=.12, moss=-(col is GOLD))
        if studs:
            m = ((x0 + x1) / 2, (y0 + y1) / 2)
            for p in ([(x0 + 1.5, m[1]), (x1 - 1.5, m[1])] if x1 - x0 > y1 - y0 else [(m[0], y0 + 1.5), (m[0], y1 - 1.5)]): s.stud(*p, z + t, .7)
    def flag(s, x, y0, y1, z, w=7, torn=0., seed=0.):  # 王城的旗: 紅底金邊, 下面剪成燕尾
        n = 8; V, F, G, C = [], [], [], []; cols = [-w, -w + 1.4, 0, w - 1.4, w]
        for i in range(n + 1):
            for c in cols:
                low = y0 + (1 - abs(c) / w) * 4 + (torn * (6 + 7 * h(c, seed)) if torn else 0); y = y1 + (min(low, y1 - 5) - y1) * i / n
                V.append((x + c, y, z + .7 * math.sin(i * .9 + c * .35 + seed))); G.append((y, c, seed))
        for i in range(n):
            for j in range(4): a = i * 5 + j; F.append((a, a + 5, a + 6, a + 1)); C.append(GOLD if j in (0, 3) or (i == n - 1 and not torn) else RED)
        s.add(V, F, G, C, None, .16, 0., .2); s.box(x - w - 1, x + w + 1, y1 - 1, y1 + 1, z - 1, z + 1.4, BEAM[0], seed)
    def crystal(s, a, b, r, col, glow=0.):
        s.tube([a, np.array(a) + (np.array(b) - a) * .65, b], [r, r * .8, .15], col, r, 6, .12, glow=glow, moss=0)

    # ── 拍成圖 ──
    def shoot(s, X, H, x0, top, out, mossy=.0, mud=0., AO=9.):
        """X, H: 圖多大; x0: 最左邊的 x; top: 第一排是 z - y = 多少。存 npz: col、cov (蓋住幾成)、glow、nor、pos"""
        bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
        me = bpy.data.meshes.new('m'); me.from_pydata([(x, -z, y) for x, y, z in s.v], [], s.f); me.update()
        pt = np.array(s.pt, np.float32); fa = np.array(s.fa, np.float32)
        def attr(name, kind, dom, data): a = me.attributes.new(name, kind, dom); a.data.foreach_set('vector' if kind == 'FLOAT_VECTOR' else 'value', data.ravel())
        attr('grain', 'FLOAT_VECTOR', 'POINT', pt[:, :3]); attr('more', 'FLOAT_VECTOR', 'POINT', pt[:, 3:6]); attr('ink', 'FLOAT_VECTOR', 'FACE', fa[:, :3]); attr('edge', 'FLOAT', 'FACE', fa[:, 3])
        ob = bpy.data.objects.new('m', me); sc.collection.objects.link(ob); mat = bpy.data.materials.new('m'); mat.use_nodes = True; me.materials.append(mat)
        T = mat.node_tree; T.nodes.clear(); N = lambda k, **p: [n := T.nodes.new('ShaderNode' + k), [setattr(n, a, b) for a, b in p.items()]][0]; J = T.links.new
        def mathn(op, a, b=None, c=None, vec=False):
            n = N('VectorMath' if vec else 'Math', operation=op)
            for i, q in enumerate((a, b, c)):
                if q is None: continue
                if hasattr(q, 'node'): J(q, n.inputs[3 if vec and op == 'SCALE' and i == 1 else i])
                else: n.inputs[3 if vec and op == 'SCALE' and i == 1 else i].default_value = q
            return n.outputs[0]
        at = lambda k: N('Attribute', attribute_name=k); gr, more, ink, edge = at('grain').outputs['Vector'], at('more').outputs['Vector'], at('ink').outputs['Vector'], at('edge').outputs['Fac']
        sep = N('SeparateXYZ'); J(more, sep.inputs[0]); rough, glow, moss = sep.outputs
        geo = N('NewGeometry'); pos, nor = geo.outputs['Position'], geo.outputs['True Normal']
        def noise(vec, scale, detail=2.): n = N('TexNoise'); J(mathn('MULTIPLY', vec, scale, vec=True), n.inputs['Vector']); n.inputs['Scale'].default_value = 1.; n.inputs['Detail'].default_value = detail; return n.outputs[0]
        g1, g2 = noise(gr, (.07, .8, 1.)), noise(gr, (.25, .33, 1.), 3.)  # 木紋、一塊一塊的深淺
        t = mathn('ADD', mathn('MULTIPLY', mathn('SUBTRACT', g1, .5), 3.6), mathn('MULTIPLY', mathn('SUBTRACT', g2, .5), 2.2)); t = mathn('ADD', 1., mathn('MULTIPLY', t, rough)); t = mathn('MULTIPLY', t, mathn('ADD', 1., mathn("MULTIPLY", edge, .16)))
        nz = N('SeparateXYZ'); J(nor, nz.inputs[0])
        ao = N('AmbientOcclusion', samples=8); ao.inputs['Distance'].default_value = AO; t = mathn('MULTIPLY', t, mathn('ADD', .34, mathn('MULTIPLY', mathn('POWER', ao.outputs['AO'], 1.1), .74)))
        t = mathn('MULTIPLY', t, mathn('ADD', .8, mathn('MULTIPLY', mathn('MAXIMUM', nz.outputs[2], 0.), .24)))  # 朝前的面比朝上的暗一階, 王城的圖就是這樣
        c = mathn('SCALE', ink, t, vec=True)
        def mix(f, a, b): n = N('Mix', data_type='RGBA'); J(f, n.inputs['Factor']); [J(q, n.inputs[k]) if hasattr(q, 'node') else setattr(n.inputs[k], 'default_value', (*q, 1)) for k, q in ((6, a), (7, b))]; return n.outputs[2]
        ps = N('SeparateXYZ'); J(pos, ps.inputs[0])
        blot = noise(pos, (.13, .13, .13), 3.); green = mathn('MULTIPLY', mathn('GREATER_THAN', mathn('MULTIPLY', blot, moss), .655 - mossy * .02 if mossy else 9.), .85); fleck = noise(pos, (.9, .9, .9), 1.)
        c = mix(green, c, mix(mathn('GREATER_THAN', fleck, .5), hx('4d4a22'), hx('6a6a2e')))
        dirt = mathn('MULTIPLY', mathn('LESS_THAN', ps.outputs[2], mathn('MULTIPLY', noise(pos, (.35, .35, .02)), mud * 2.)), .6 if mud else 0.); c = mix(dirt, c, hx('4a3a2a')); c = mix(glow, c, ink)
        em = N('Emission'); mo = N('OutputMaterial'); J(em.outputs[0], mo.inputs[0])
        cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co; cam.clip_end = 2000
        SS = 4; sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.render.threads_mode = 'FIXED'; sc.render.threads = 3; sc.render.resolution_x, sc.render.resolution_y = X * SS, H * SS; sc.render.pixel_aspect_x = math.sqrt(2); sc.render.pixel_aspect_y = 1
        q = math.sqrt(.5); mid = top + H / 2  # 畫面中間那一排; 對著 z = mid, y = 0 的地方看
        co.rotation_euler = (math.radians(45), 0, 0); co.location = (x0 + X / 2, -mid - 500 * q, 500 * q); cam.sensor_fit = 'HORIZONTAL'; cam.ortho_scale = X
        sc.render.film_transparent = True; sc.cycles.use_denoising = False; sc.view_settings.view_transform = 'Raw'; im = sc.render.image_settings; im.file_format = 'OPEN_EXR'; im.color_mode = 'RGBA'; im.color_depth = '32'
        def go(src, n, width):
            for l in list(em.inputs[0].links): T.links.remove(l)
            J(src, em.inputs[0]); sc.cycles.samples = n; sc.cycles.use_adaptive_sampling = False; sc.cycles.filter_width = width; sc.render.filepath = out + '.exr'; bpy.ops.render.render(write_still=True)
            i = bpy.data.images.load(out + '.exr', check_existing=False); i.colorspace_settings.name = 'Non-Color'; a = np.empty(X * SS * H * SS * 4, np.float32); i.pixels.foreach_get(a); bpy.data.images.remove(i)
            return a.reshape(H * SS, X * SS, 4)[::-1].reshape(H, SS, X, SS, 4).transpose(2, 0, 3, 1, 4)  # [x, 排, 小格, 小格, 色]
        A = go(c, 12, 1.); cov = A[..., 3].mean((2, 3)); col = A[..., :3].sum((2, 3)) / (A[..., 3].sum((2, 3))[..., None] + 1e-6)
        M = lambda a: a[:, :, SS // 2, SS // 2]; half = mathn('ADD', mathn('SCALE', nor, .5, vec=True), (.5, .5, .5), vec=True)
        nn, pp, gg = (go(q_, 1, .01) for q_ in (half, mathn('ADD', mathn('SCALE', pos, 1 / 1024, vec=True), (.5, .5, .5), vec=True), more))
        ok = pp[..., 3] > .5
        def pickc(a):  # 正中間沒打到東西的格子, 用格子裡任何一個打到的
            i = np.argmax(ok.reshape(X, H, -1) * (1 + np.eye(SS * SS)[SS * SS // 2 + SS // 2]), -1); return np.take_along_axis(a.reshape(X, H, -1, 4), i[..., None, None], 2)[:, :, 0, :3]
        P = (pickc(pp) - .5) * 1024; Q = pickc(nn) * 2 - 1; os.remove(out + '.exr')
        np.savez_compressed(out, col=col, cov=cov, glow=pickc(gg)[..., 1] > .5, brass=pickc(gg)[..., 2] < -.5, nor=Q[..., [0, 2, 1]] * [1, 1, -1], pos=P[..., [0, 2, 1]] * [1, 1, -1], frame=[x0, top])
