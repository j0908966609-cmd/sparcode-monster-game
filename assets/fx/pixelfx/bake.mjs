// 用 pixelfx (https://github.com/patch-gg/pixelfx, 提交 5294518, MIT) 的畫法元件烤出特效的小零件。
// 重做: git clone 那個提交, 然後 node assets/fx/pixelfx/bake.mjs <pixelfx 資料夾>
// 烤完一定要再跑一次 coarsen.py: 遊戲裡的零件一律一點 = 2 (和角色、地面一樣粗)
// 產出 atlas.png (小零件)、ultimate.png (最終形態的大招)、ground.png (地上的裂縫、焦痕、冰霜、水漬)、coarse.png (一點 = 2 的: 翅膀、手、水柱、魔法陣、集氣的光球) 和 view/fx_atlas.gd (每種零件在圖的哪裡)。同樣的程式每次烤出來都一樣。
// 下面的長度都是「美術單位」(遊戲裡 2), 但一個單位用 2×2 個點畫 (K), 所以遊戲裡一點 = 1, 顆粒是角色的一半。
// 每種零件: 直的是不同長相 (高矮胖瘦), 橫的是動畫。遊戲裡每次隨機挑、隨機擺 (view/fx_art.gd), 所以不會每個方位都一樣。
import { writeFileSync, readFileSync, mkdtempSync, cpSync, symlinkSync } from "node:fs";
import { tmpdir } from "node:os";
import { resolve, dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
const HERE = dirname(fileURLToPath(import.meta.url)), ORIG = resolve(process.argv[2] ?? "."), K = 2;
// pixelfx 的畫筆一個單位只畫一點。複製一份到暫存資料夾, 把畫筆改成一個單位 K×K 點 (原本的資料夾不動):
// 圓、多邊形、光暈照新的密度重算; 自己一格一格畫的形狀 (岩石、火舌、閃電) 改用兩倍的尺寸算
const SRC = mkdtempSync(join(tmpdir(), "pixelfx-")); cpSync(join(ORIG, "src"), join(SRC, "src"), { recursive: true }); cpSync(join(ORIG, "tools"), join(SRC, "tools"), { recursive: true }); cpSync(join(ORIG, "package.json"), join(SRC, "package.json"));
const patch = (f, ...pairs) => { const q = join(SRC, "src", f); let s = readFileSync(q, "utf8"); for (const [a, b, n = 1] of pairs) { if (s.split(a).length - 1 !== n) throw new Error(`${f} 對不上: ${a}`); s = s.split(a).join(b); } writeFileSync(q, s); };
const twice = (head, args) => [head, `${head}\n  if (p.K > 1) { const k = p.K; p.K = 1; try { return ${args}; } finally { p.K = k; } }`];
const TORN = "* (1 + 0.42 * noise2(sx * 0.17, sy * 0.17, 3) + 0.2 * noise2(sx * 0.41, sy * 0.41, 4))";  // 圓的煙、火球: 邊緣用雜訊咬一咬, 不是一顆一顆的球
patch("core/painter.js",
  ["import { clamp } from", "import { clamp, noise2 } from"], ["if (d2 > r * r) return;\n      const d = Math.sqrt(d2) / r, ang = Math.atan2(dy, dx);\n      this", `if (d2 > r * r ${TORN}) return;\n      const d = Math.min(1, Math.sqrt(d2) / r), ang = Math.atan2(dy, dx);\n      this`],
  ["this.fade = 1; this.lightK = 1; this.layer = \"front\";", "this.fade = 1; this.lightK = 1; this.layer = \"front\"; this.K = globalThis.PEN ?? 2; this.B = 0;"],
  ["return this.tx + x * this.fx * this.cs - y * this.sn;", "return this.tx + (x * this.fx * this.cs - y * this.sn) * this.K;"], ["return this.ty + x * this.fx * this.sn + y * this.cs;", "return this.ty + (x * this.fx * this.sn + y * this.cs) * this.K;"],
  ["const dx = sx - this.tx, dy = sy - this.ty; return (dx", "const dx = (sx - this.tx) / this.K, dy = (sy - this.ty) / this.K; return (dx"], ["const dx = sx - this.tx, dy = sy - this.ty; return -dx", "const dx = (sx - this.tx) / this.K, dy = (sy - this.ty) / this.K; return -dx"],
  ["cellX(x, y) { return Math.floor(this.toX(Math.floor(x) + 0.5, Math.floor(y) + 0.5)); }", "cellX(x, y) { return Math.floor(this.toX(x, y) + 1e-6); }"], ["cellY(x, y) { return Math.floor(this.toY(Math.floor(x) + 0.5, Math.floor(y) + 0.5)); }", "cellY(x, y) { return Math.floor(this.toY(x, y) + 1e-6); }\n  block(x, y, fn) { const n = this.B || this.K, X = this.cellX(x, y), Y = this.cellY(x, y); for (let j = 0; j < n; j++) for (let i = 0; i < n; i++) fn(X + i, Y + j); }"],
  ["blend(x, y, c, a) { this.blendPx(this.cellX(x, y), this.cellY(x, y), c, a); }", "blend(x, y, c, a) { this.block(x, y, (X, Y) => this.blendPx(X, Y, c, a)); }"],
  ["px(x, y, c) { this.put(this.cellX(x, y), this.cellY(x, y), c, 1); }", "px(x, y, c) { this.block(x, y, (X, Y) => this.put(X, Y, c, 1)); }"], ["if (a > 0) this.put(this.cellX(x, y), this.cellY(x, y), c, a); }", "if (a > 0) this.block(x, y, (X, Y) => this.put(X, Y, c, a)); }"],
  ["light(x, y, c, k = 1) { this.add(this.cellX(x, y), this.cellY(x, y), c, k); }", "light(x, y, c, k = 1) { this.block(x, y, (X, Y) => this.add(X, Y, c, k)); }"],
  ["for (let xx = X0; xx < X1; xx++) this.put(this.cellX(xx, yy), this.cellY(xx, yy), c, a);", "for (let xx = X0; xx < X1; xx++) this.dot(xx, yy, c, a);"],
  ["if (r < 1 || k <= 0.004) return;", "if (r < 1 || k <= 0.004) return;\n    r *= this.K;", 3], ["E = R + r;", "E = (R *= this.K) + r;"]);
patch("fx/fire/_lib.js", ['from "../../core/index.js";', 'from "../../core/index.js"; import { noise2 } from "../../core/math.js";'], ["const cx = p.toX(x, y), cy = p.toY(x, y), r2 = r * r;", "r *= p.K; const cx = p.toX(x, y), cy = p.toY(x, y), r2 = r * r;", 2],
  ["sx <= Math.floor(cx + s - 0.5); sx++) p.put(sx, sy, c, 1);", `sx <= Math.floor(cx + s - 0.5); sx++) if (r < 5 || (sx + 0.5 - cx) ** 2 + dy * dy < r2 * 0.8 ${TORN}) p.put(sx, sy, c, 1);`], ["sx <= Math.floor(cx + s - 0.5); sx++) p.blendPx(sx, sy, c, a);", `sx <= Math.floor(cx + s - 0.5); sx++) if ((sx + 0.5 - cx) ** 2 + dy * dy < r2 * 0.75 ${TORN}) p.blendPx(sx, sy, c, a * (1 + 0.5 * noise2(sx * 0.3, sy * 0.3, 8)));`], twice("export function flameTongue(p, x, y, h, w, sx, N, n, H, layers = LAYERS, jit = 0.5, wob = 1.1) {", "flameTongue(p, x * k, y * k, h * k, w * k, sx * k, (a, b, c = 0) => N(a, b, c / k), n, H, layers, jit * k, wob * k)"));
patch("fx/explosions/_lib.js", ["if (p.sn !== 0 || p.cs !== 1) return", "return"]);
patch("fx/nature/_lib.js", twice("export function drawRock(p, x, y, s, a, pts, S, alpha = 1, white = false) {", "drawRock(p, x * k, y * k, s * k, a, pts, S, alpha, white)"), twice("export function drawSpike(p, x, base, h, w, lean, sp, S, opts = {}) {", "drawSpike(p, x * k, base * k, h * k, w * k, lean * k, sp, S, { ...opts, floor: (opts.floor ?? Infinity) * k })"));
patch("core/sim.js", twice("export function crystal(p, x, base, h, w, lean, ramp, opts = {}) {", "crystal(p, x * k, base * k, h * k, w * k, lean * k, ramp, opts)"),
  ["const k = q.life / q.max, x = q.x, y = q.y, sp", "p.B = q.size > 1.5 ? 0 : 1;\n      const k = q.life / q.max, x = q.x, y = q.y, sp"], ["draw(p, layer) {", "draw(p, layer) { this.draw0(p, layer); p.B = 0; }\n  draw0(p, layer) {"]);
const big2 = "{ paths: b.paths.map((q) => ({ ...q, pts: q.pts.map(([x, y]) => [x * k, y * k]) })) }";
patch("fx/lightning/_lib.js", twice("export function stroke(p, b, k, C, s = 1, o = {}) {", `stroke(p, ${big2.replaceAll("* k", "* p.S")}, B0, C, s * 1.45, { ...o, core: o.core && o.core * 1.5, minY: o.minY === undefined ? undefined : o.minY * 2 })`).map((x) => x.replace("const k = p.K;", "const B0 = k, K0 = p.K; p.S = K0;").replace("p.K = k; }", "p.K = K0; }")),
  twice("export function crackle(p, b, k, C, glowK = 0.5, a = 1) {", `crackle(p, ${big2.replaceAll("* k", "* p.S")}, B0, C, glowK, a)`).map((x) => x.replace("const k = p.K;", "const B0 = k, K0 = p.K; p.S = K0;").replace("p.K = k; }", "p.K = K0; }")));
patch("fx/fire/flame-pillar.js", ["for (let y = 0; y >= -h; y--) {", "p.B = 1;\n    for (let y = 0; y >= -h; y -= 0.5) {"], ["x <= Math.ceil(cx + wr * 1.15); x++) {", "x <= Math.ceil(cx + wr * 1.15); x += 0.5) {"], ["const dx = x + 0.5 - cx, q = Math.abs(dx)", "const dx = x + 0.25 - cx, q = Math.abs(dx)"], ["p.glow(0, -h * 0.45, 92, GLOW, 0.3 * clamp(w0 / 12));", "p.B = 0;\n    p.glow(0, -h * 0.45, 92, GLOW, 0.3 * clamp(w0 / 12));"], ["if (lvl === 7 && rand(x, y,", "if (lvl === 7 && rand(x * 2, y * 2,"]);
// 這些特效是側面看的, 遊戲是從上面看: 碎屑各落在前後不同的地方 (不要全部排成一條橫線), 自己畫的地面線、壓扁的水盤和圈都拿掉 (地面交給遊戲裡的裂縫、水漬)
patch("core/sim.js", ["this.list.push({ kind: B.SHARD,", "const gy = (((this.n = (this.n ?? 0) + 1) * 0.618) % 1 - 0.55) * 26; b.vx = (b.vx ?? 0) * 0.62; this.list.push({ gy, kind: B.SHARD,"], ["const floor = this.ground(b.x), sp", "const floor = this.ground(b.x) + b.gy, sp"],
  ["this.list.push({ k, x, y, vx,", "this.list.push({ gy: (((this.n = (this.n ?? 0) + 1) * 0.618) % 1 - 0.55) * 26, k, x, y, vx,"], ["const g = this.ground(p.x), ny", "const g = this.ground(p.x) + p.gy, ny", 3]);
patch("fx/nature/earth-spike.js", ["for (const c of cracks) {\n        const m", "for (const c of []) {\n        const m"]);
patch("fx/fire/flame-pillar.js", ["      cracksDraw(p);\n", ""], ["if (k > 0 && k < 1) band(", "if (false) band(", 2]);
patch("fx/lightning/thunderclap.js", ["if (b.down && t >= b.t0) scorch(", "if (false) scorch("], ["if (u > 0 && u < 1) band(", "if (false) band("], ["        band(p, 0, 0.5, front(t)", "        if (false) band(p, 0, 0.5, front(t)"], ["if (ua < 1) p.ring(", "if (false) p.ring("]);
patch("fx/shadow/dark-explosion.js", ["for (const r of rings) floorRing(", "for (const r of []) floorRing(", 2], ["const Y = -54,", "const Y = -14,"], ["b.y = -1;", ""], ["        if (r.delay > 0) continue;\n        const q", "        if (r) continue;\n        const q"]);
patch("fx/water/geyser.js", ["if (pk > 0)\n        p.each(", "if (false)\n        p.each("], ["      rings.draw(p, C, -1);\n", ""], ["      rings.draw(p, C, 1);\n", ""], ["if (u > 0 && u < 1) ring(p,", "if (false) ring(p,", 2]);
patch("fx/shadow/grasping-hands.js", ["      floorPool(p, C, r, t, ripples);\n", ""]);
patch("fx/holy/resurrection.js", ["for (const r of cores) {", "for (const r of []) {"], ["      pool(p, false);\n", ""], ["if (t > B2 - 0.03 && t < B2 + 0.45) {", "if (false) {"], ["p.glow(0, -34, 76, C[4], 0.14 * wk);", ""], ["I * 0.24", "I * 0.1"], ["I * 0.3)", "I * 0.12)"]);
patch("fx/explosions/plasma-explosion.js", ["        p.ring(0, 0, 8 + 84", "        if (false) p.ring(0, 0, 8 + 84"], ["if (u2 > 0 && u2 < 1) p.ring(", "if (false) p.ring("], ["if (u <= 0 || u >= 1) return;\n  band(", "return;\n  band("]);
patch("fx/water/geyser.js", ["if (fk > 0) lace(", "if (false) lace("]);
patch("fx/holy/resurrection.js", ["      body(p);\n", ""], ["if (y < -8) p.light(", "if (false) p.light("]);
patch("fx/shadow/eclipse.js", ["for (const s of STREAMS) {", "for (const s of []) {"]);
patch("fx/nature/earth-spike.js", ["if (t < UP + 0.02) {", "if (false) {"]);
patch("fx/impacts/crit-hit.js", ["if (t >= 0.03 && u < 1) {", "if (!globalThis.BARE && t >= 0.03 && u < 1) {"]);
const load = (f) => import(pathToFileURL(join(SRC, f)).href);
const C = await load("src/core/index.js"), F = await load("src/fx/fire/_lib.js"), I = await load("src/fx/ice/_lib.js"), L = await load("src/fx/lightning/_lib.js"), N = await load("src/fx/nature/_lib.js");
const { encodePNG } = await load("tools/lib/png.mjs");
const { Rng, TAU, clamp, ease, noise, rand, hex, fly, flyV, ramp } = C;

const FIRE = F.hotFirst(ramp(["#3a1210", "#7a1c14", "#c2361c", "#e8551f", "#ff8a2a", "#ffb53d", "#ffd86b", "#fff2b0", "#fffbe6"]));
const BLUE = F.hotFirst(ramp(["#101a3d", "#1c2f78", "#2a55b8", "#3f8cff", "#62b4ff", "#8fd0ff", "#bfe6ff", "#e6f6ff", "#ffffff"]));
const PINK = F.hotFirst(ramp(["#2a0a22", "#5c1244", "#a01a66", "#e02a84", "#ff4a9a", "#ff7ab4", "#ffa8cc", "#ffd6e6", "#ffffff"]));  // 怪的攻擊 (Units.DANGER)
const ICE = ramp(["#24407e", "#2a4f9a", "#2c58aa", "#3a8bd8", "#62c8f4", "#a6ecff", "#dcfbff", "#ffffff"]);
const ROCK = ramp(["#3a2c22", "#4a3a2e", "#5e4c3c", "#75614e", "#8d7862", "#a8937a", "#c4b196", "#ddceb4"]);
const VOLT = ramp(L.VOLT), GOLDV = ramp(["#3a1a08", "#7a3a10", "#c86a18", "#ff9a2a", "#ffc23a", "#ffe27a", "#fff6c0", "#ffffff"]);
const ACID = ramp(["#0c1a0c", "#173a14", "#2f6a1c", "#58a024", "#8ee03a", "#c0ff62", "#ecffb0", "#ffffff"]);
const PINKA = [...PINK].reverse().slice(1);
const BLOOD = ramp(["#1c0408", "#3c0810", "#6e0e1c", "#a3102e", "#e0304a", "#ff6a72", "#ffb0b0", "#ffffff"]);
const WHITE = ramp(["#3a3a44", "#5a5a66", "#7c7c88", "#9c9ca8", "#bcbcc6", "#d8d8de", "#f0f0f4", "#ffffff"]);  // 進遊戲再染色
const NZ = (t) => (rate, seed = 0, off = 0) => noise(t * rate + off, seed);

// 有序抖動: 色階之間不要一條硬邊
const DITHER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5].map((v) => (v + 0.5) / 16 - 0.5), grain = (x, y) => DITHER[((Math.floor(y * K) & 3) << 2) | (Math.floor(x * K) & 3)];
const step = (H, v, x, y, d = 0.06) => H[clamp(Math.floor((1 - v - grain(x, y) * d) * (H.length - 1)), 0, H.length - 1)];  // v 1 最燙 -> H[0]
// 一叢火: 一到三根火舌, 高矮差很多; 用往上捲的雜訊燒出邊緣, 會分岔、會斷開, 最後剩幾顆往上飄的火星
const flame = (H) => (R, v) => {
  const big = v % 4 === 0 ? R.range(25, 33) : v % 4 === 1 ? R.range(15, 21) : v % 4 === 2 ? R.range(9, 13) : R.range(5, 8);
  const n = big > 20 ? R.int(2, 3) : R.int(1, 3), lean = R.range(-3, 3), seed = R.int(0, 9999);
  const tongues = Array.from({ length: n }, (_, i) => ({ x: i === 0 ? 0 : R.sign() * R.range(2.5, 6), h: big * (i === 0 ? 1 : R.range(0.35, 0.75)), w: clamp(big * R.range(0.17, 0.25), 1.8, 6.4), at: i * R.range(0, 0.06), n: R.int(0, 9999) }));
  const embers = Array.from({ length: big > 12 ? 9 : 4 }, () => ({ at: R.range(0.08, 0.5), x: R.range(-5, 5), vx: R.range(-9, 9), vy: -R.range(18, 48), life: R.range(0.2, 0.42), n: R.int(0, 999) }));
  return (p, t, D) => {
    const live = tongues.map((q) => { const age = t - q.at, u = age / (D * 0.86); return age < 0 || u >= 1 ? null : { ...q, u, h: q.h * ease.outBack(clamp((age + 0.04) / 0.13), 1.6) * (1 - Math.pow(u, 2.6) * 0.8) * (0.86 + 0.18 * noise(t * 7, q.n)) }; }).filter(Boolean);
    const f = 1.5 / Math.sqrt(big), top = big * 1.25;
    p.shade(-14, -top, 14, 2, (x, y, o) => {
      let best = 0;
      for (const q of live) {
        const k = -y / q.h; if (k > 1.12 || k < -0.1) continue;
        const cx = q.x + lean * k * k + noise(k * 2.4 - t * 6, q.n) * q.w * 0.75 * k, hw = q.w * Math.pow(Math.max(0, 1.1 - k), 0.8) * Math.min(1, (k * q.h + 2) / 4);
        if (hw < 0.2) continue;
        const e = 1 - Math.abs(x - cx) / hw, burn = C.fbm(x * f * 0.42 + q.n, y * f * 0.26 + t * 9, seed, 3);
        best = Math.max(best, e * 0.95 + burn * (0.25 + 0.55 * k) + 0.12 - k * 0.42 - Math.pow(q.u, 2) * 0.55);
      }
      if (best > 0.06) o.c = step(H, Math.min(0.98, best * 1.02 + 0.1), x, y);
    });
    if (t < D * 0.6) p.glow(0, -big * 0.3, big * 0.7, H[4], 0.22);
    for (const e of embers) { const a = t - e.at, k = 1 - a / e.life; if (a > 0 && k > 0 && (k > 0.3 || Math.floor(a * 40) % 2)) { p.B = 1; const x = e.x + e.vx * a + noise(a * 6, e.n) * 2, y = -big * 0.5 + e.vy * a; p.px(x, y, H[k > 0.6 ? 1 : k > 0.3 ? 3 : 5]); if (k > 0.55) p.px(x, y + 0.5, H[4]); p.B = 0; p.glow(x, y, 2.4, H[3], 0.4 * k); } }
  };
};
// 一小口往後飄的火 (拖尾)
const lick = (H) => (R) => { const L = lick0(H)(R), sp = Array.from({ length: 3 }, () => [R.range(-4, 4), R.range(-4, 3), R.range(-12, 12), R.range(0.4, 1)]); return (p, t, D) => { L(p, t, D); p.B = 1; for (const [x, y, v, q] of sp) if (t / D < q) p.px(x + v * t, y - 22 * t, H[t / D < q * 0.5 ? 1 : 4]); p.B = 0; }; };
const lick0 = (H) => (R) => { const s = R.range(1.4, 4.2), n = R.int(0, 999), f = R.next(), dx = R.range(-3, 3); return (p, t, D) => F.firePuff(p, dx * t * 4, -t * 14 + noise(t * 5, n), 1 - t / D, s, f, H, 0.12); };

// 一團爆炸: 白一下 -> 翻滾的火雲 (雜訊當高低, 左上受光) -> 從裡面破洞變煙。遊戲裡拿好幾團拼成一次爆炸
const blast = (H) => (R, v) => {
  const S = [17, 13, 9.5, 7][v % 4], seed = R.int(0, 9999), lobes = Array.from({ length: R.int(5, 8) }, () => ({ a: R.range(0, TAU), d: S * R.range(0.25, 0.7), s: S * R.range(0.38, 0.6) }));
  const bits = Array.from({ length: 12 }, () => ({ a: R.range(0, TAU), v: R.range(50, 150), life: R.range(0.18, 0.5) })), f = 2.1 / S;
  const SM = ramp(["#2a252e", "#3a343e", "#4e464f", "#675d64", "#857a7e"]);
  return (p, t, D) => {
    const u = t / D, g = ease.outCubic(clamp((t + 0.02) / 0.2)), up = 13 * u;
    const field = (x, y) => { let m = -1; for (const q of lobes) { const dx = x - Math.cos(q.a) * q.d * g, dy = y + up - Math.sin(q.a) * q.d * g * 0.9; m = Math.max(m, 1 - Math.hypot(dx, dy) / (q.s * (0.6 + 0.6 * g))); } m = Math.max(m, 1 - Math.hypot(x, y + up) / (S * 0.75 * (0.5 + 0.5 * g))); return m + 0.42 * C.fbm(x * f + seed, (y + up * 2.2) * f - t, seed, 4); };
    p.shade(-S * 1.4, -S * 1.5 - 13, S * 1.4, S * 1.4, (x, y, o) => {
      const h = field(x, y); if (h < 0.05) return;
      if (t < 0.045) { o.c = h > 0.16 ? H[v % 4 ? 1 : 0] : H[2]; return; }
      const lit = clamp((field(x + 0.9, y + 1.1) - h) * 1.6, -0.3, 0.3), heat = Math.min(1, h * 1.5) * 0.75 + 0.42 + lit - u * 1.55;
      if (heat > 0.14) { o.c = step(H, Math.min(0.97, heat), x, y, 0.09); return; }
      const gone = clamp((u - 0.5) * 2.2) * 0.75; if (h < 0.05 + gone * (0.6 + 0.5 * C.fbm(x * f * 1.6, y * f * 1.6, seed + 5, 2))) return;
      o.c = SM[clamp(Math.floor((0.42 + lit * 2 + grain(x, y) * 0.16) * 5), 0, 4)]; o.a = 1;
    });
    if (u < 0.5) p.glow(0, -up, S * 1.5, H[3], 0.3 * (1 - u * 2));
    for (const b of bits) if (t < b.life) { const [x, y] = fly(0, 0, Math.cos(b.a) * b.v, Math.sin(b.a) * b.v - 30, t, 220, 2), [vx, vy] = flyV(Math.cos(b.a) * b.v, Math.sin(b.a) * b.v - 30, t, 220, 2); F.spark(p, x, y, vx * 0.7, vy * 0.7, 1 - t / b.life, [H[0], H[2], H[4], H[5]]); }
  };
};

// 從地上刺出來的一叢 (冰 / 石頭): 高矮、歪的方向、幾根都不同; 刺出來、停一下、碎掉
const spikes = (K, soft, tilt) => (R, v) => {
  const big = [R.range(24, 31), R.range(15, 21), R.range(9, 13), R.range(5, 8)][v % 4] * (soft ? 0.68 : 1), n = big > 14 ? R.int(2, 4) : R.int(1, 3), lean = tilt ? R.range(0.55, 0.95) : R.range(-0.35, 0.35);
  const bl = Array.from({ length: n }, (_, i) => ({ x: i === 0 ? 0 : R.sign() * R.range(3, 7), h: big * (i === 0 ? 1 : R.range(0.3, 0.7)), w: soft ? clamp(big * R.range(0.5, 0.8), 4, 15) : clamp(big * R.range(0.24, 0.36), 2.6, 9), l: lean + R.range(-0.25, 0.25), at: i * 0.03, jag: R.chance(0.6) ? R.range(0.3, 0.7) : -1 })).sort((a, b) => a.h - b.h);
  const bits = Array.from({ length: Math.round(big / 2.5) }, () => ({ h: R.next(), vx: R.range(-45, 45), vy: -R.range(10, 70), s: R.range(1, 2.6) }));
  return (p, t, D) => {
    const br = D * 0.62;
    if (t < br) for (const q of bl) {
      const g = ease.outBack(clamp((t - q.at + 0.05) / 0.12), 1.4), h = q.h * g; if (t < q.at) continue;
      I.blade(p, q.x, 0, q.x + Math.sin(q.l) * h, -Math.cos(q.l) * h, q.w, K, { jag: q.jag, glint: clamp((t - 0.12) / 0.25) < 1 && t > 0.12 && !soft ? clamp((t - 0.12) / 0.25) : -1, white: !soft && t < 0.04 });
    }
    else for (const b of bits) {
      const a = t - br, k = 1 - a / (D - br), y = Math.min(0, -b.h * big * 0.8 + b.vy * a + 210 * a * a), x = Math.sin(lean) * b.h * big + b.vx * a;
      const c = K[b.s > 2 ? 6 : b.s > 1.5 ? 5 : 4]; p.dot(x, y, c, k * 1.6); if (b.s > 1.4) { p.dot(x + 1, y, K[4], k * 1.6); p.dot(x, y - 1, K[6], k * 1.6); } if (b.s > 2.1) p.dot(x + 1, y - 1, K[3], k * 1.6);
    }
  };
};
// 冰霧 / 塵土: 白的, 進遊戲再染色。邊緣是翻捲的雜訊, 帶著幾顆細沙
const puff = (R, v) => { const S = [9, 7, 5, 3.5][v % 4], seed = R.int(0, 9999), q = Array.from({ length: R.int(3, 5) }, () => ({ x: R.range(-S, S) * 0.7, y: R.range(-S, S) * 0.35, s: S * R.range(0.5, 0.85), vx: R.range(-8, 8), vy: -R.range(3, 14) })), dust = Array.from({ length: 6 }, () => [R.range(-S, S), R.range(-S, S) * 0.5, R.range(-26, 26), -R.range(8, 34), R.range(0.35, 0.9)]);
  return (p, t, D) => { const u = t / D, grow = 0.6 + 0.6 * ease.outCubic(u), at = (x, y) => { let m = -1; for (const a of q) m = Math.max(m, 1 - Math.hypot(x - a.x - a.vx * t, y - a.y - a.vy * t) / (a.s * grow)); return m + 0.4 * C.fbm(x * 0.24 + seed, y * 0.24 - t * 1.5, seed, 3); };
    p.B = 1; p.shade(-15, -17, 15, 11, (x, y) => { const h = at(x, y) - u * 0.5; if (h < 0.08) return; const lit = at(x + 1, y + 1.2) - u * 0.5 - h; p.blend(x, y, WHITE[lit > 0.07 ? 7 : lit > -0.05 ? 5 : 3], Math.min(0.62, 0.16 + h * 0.9) * Math.min(1, (1 - u) * 1.7)); });
    p.B = 1; for (const [x, y, vx, vy, l] of dust) if (u < l) p.dot(x + vx * t, y + vy * t + 60 * t * t, WHITE[6], 1.3 - u / l); p.B = 0; }; };
// 飛起來翻滾的石塊
const rock = (R, v) => { const s = [4.6, 3.4, 2.4, 1.8][v % 4], pts = N.stoneShape(R), va = R.sign() * R.range(0.5, 0.9); return (p, t, D) => N.drawRock(p, 0, 0, s, Math.round((t / D) * 8) * va, pts, ROCK); };
// 往外噴的火花: 打中、開火
const hit = (K) => (R, v) => {
  const S = [11, 9, 7, 5][v % 4], rays = Array.from({ length: R.int(4, 8) }, () => ({ a: R.range(0, TAU), l: S * R.range(0.5, 1.2), w: R.next() }));
  return (p, t, D) => { const u = t / D, r0 = ease.outCubic(u);
    if (u < 0.35) { p.circle(0, 0, S * 0.32 * (1 - u), K[7]); p.glow(0, 0, S, K[4], 0.25); }
    for (const q of rays) { const a = q.l * r0, b = q.l * clamp(r0 * 1.5 - 0.75 * u - 0.35); if (u < 0.9) p.line(Math.cos(q.a) * b, Math.sin(q.a) * b, Math.cos(q.a) * a, Math.sin(q.a) * a, (k) => K[k > 0.6 ? 7 : 5], 1.3 - u); if (q.w > 0.5) p.dot(Math.cos(q.a) * q.l * r0 * 1.25, Math.sin(q.a) * q.l * r0 * 1.25, K[5], 1.2 - u); } };
};
// 電在地上亂竄的一小團
const zap = (K) => (R, v) => { const S = [17, 14, 11, 8][v % 4], n = R.int(3, 6), seed = R.int(0, 9999), base = R.range(0, TAU);
  return (p, t, D) => { const u = t / D, f = Math.floor(t * 20), Q = C.rng(seed, f); if (u < 0.4) p.circle(0, 0, S * 0.24 * (1 - u), K[7]);
    for (let i = 0; i < n; i++) { if (Q.chance(u * 0.7)) continue; const a = base + ((i + Q.range(-0.35, 0.35)) / n) * TAU, l = S * Q.range(0.45, 1); L.crackle(p, L.zigzag(Q, 0, 0, Math.cos(a) * l, Math.sin(a) * l * 0.8, 0.4, 0.4, i % 2 ? 0.8 : 1), 1 - u * 0.7, K, 0.18); } }; };
// 從下往上亮起來的光柱 (白的, 進遊戲染色): 粗細、高矮不同, 裡面有往上跑的亮點
const beam = (R, v) => { const w = [7, 4.5, 3, 1.8][v % 4], h = [74, 58, 44, 30][v % 4] * R.range(0.85, 1.05), m = Array.from({ length: 5 }, () => ({ x: R.range(-w - 2, w + 2), at: R.next(), v: R.range(0.8, 1.5) }));
  return (p, t, D) => { const u = t / D, on = Math.sin(Math.PI * Math.pow(u, 0.7)), ww = w * on, hh = h * ease.outCubic(clamp(u * 2.6));
    for (let y = 0; y < hh; y++) { const k = y / hh, a = (1 - k) * (0.4 + 0.6 * on); for (let x = -Math.ceil(ww); x < ww; x++) { const d = Math.abs(x + 0.5) / Math.max(0.5, ww); if (d > 1) continue; p.blend(x, -y, d < 0.35 ? WHITE[7] : WHITE[5], a * (d < 0.35 ? 0.85 : 0.38)); } }
    for (const q of m) { const k = (u * q.v + q.at) % 1; p.dot(q.x, -k * hh, WHITE[7], on * (1 - k) * 1.5); } }; };
// 閃一下的星芒 (白的): 細細的十字, 中間亮, 尖端淡; 轉一點點、縮回去
const star = (R, v) => { const S = [6.5, 4.5, 3, 2][v % 4], at = R.range(0, 0.1), tw = R.range(0.8, 1.2); return (p, t, D) => { const u = (t - at) / (D - at); if (u < 0) return; const r = S * Math.sin(Math.PI * Math.pow(u, 0.8)) * tw * (0.86 + 0.14 * Math.cos(u * 30)); p.B = 1;
  for (const [x, y] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) for (let i = 0.5; i <= r; i += 0.5) p.dot(x * i, y * i, WHITE[i > r * 0.6 ? 5 : 7], i > r * 0.75 ? 0.6 : 1); for (const [x, y] of [[1, 1], [-1, 1], [1, -1], [-1, -1]]) for (let i = 0.5; i <= r * 0.32; i += 0.5) p.dot(x * i, y * i, WHITE[6], 1.2 - i / r); if (r > 0.3) p.px(0, 0, WHITE[7]); if (r > 3) for (const [x, y] of [[0.5, 0], [0, 0.5], [0.5, 0.5]]) p.px(x, y, WHITE[7]); p.B = 0; if (r > 1.5) p.glow(0.25, 0.25, r * 0.9, WHITE[6], 0.35); }; };
// 毒 / 酸 / 血: 噴起來的一灘
const splash = (K) => (R, v) => { const S = [13, 10, 7, 5][v % 4], d = Array.from({ length: S + 3 }, () => ({ vx: R.range(-S, S) * 5, vy: -R.range(6, 24) * Math.sqrt(S) * 1.1, s: R.range(0.8, S * 0.2), x: R.range(-S, S) * 0.3 }));
  return (p, t, D) => { const u = t / D, r = S * ease.outCubic(clamp(u * 2.5)); p.ellipse(0, 0, r, r * 0.42, (q) => K[q > 0.8 ? 5 : q > 0.45 ? 3 : 4], 1.25 - u * 1.2); p.ellipse(-r * 0.25, -r * 0.1, r * 0.3, r * 0.12, K[6], 0.9 - u);
    for (const q of d) { const x = q.x + q.vx * t, y = q.vy * t + 190 * t * t; if (y > 1) continue; F.solid(p, x, y, q.s * (1 - u * 0.5) + 0.5, K[3]); F.solid(p, x, y, q.s * (1 - u * 0.5), K[5]); } }; };
const bubble = (R, v) => { const S = [4.5, 3.5, 2.5, 1.8][v % 4], dx = R.range(-2, 2); return (p, t, D) => { const u = t / D, y = -u * 9; if (u < 0.72) { const r = S * ease.outCubic(clamp(u * 1.8)); p.circle(dx * u, y, r, (d) => ACID[d > 0.72 ? 5 : 3], 0.95); p.px(dx * u - r * 0.4, y - r * 0.5, ACID[7]); } else for (let i = 0; i < 6; i++) { const a = (i * TAU) / 6 + S, r = S + (u - 0.72) * 14; p.dot(dx * u + Math.cos(a) * r, y + Math.sin(a) * r, ACID[5], 1.6 - u); } }; };
const vapour = (R, v) => { const S = [8, 6.5, 5, 4][v % 4], q = Array.from({ length: R.int(3, 5) }, () => ({ x: R.range(-S, S) * 0.7, s: S * R.range(0.4, 0.7), v: R.range(0.6, 1.1), n: R.int(0, 999) })); return (p, t, D) => { const u = t / D, a = Math.sin(Math.PI * u); for (const b of q) { const x = b.x + noise(t * 1.5, b.n) * 4, y = -u * 20 * b.v; F.soft(p, x, y, b.s * (0.7 + u * 0.5), ACID[3], 0.24 * a); F.soft(p, x - 1, y - 1, b.s * 0.55, ACID[5], 0.2 * a); } }; };
// 怪吐的酸球: 抖動的一團, 頭尾接得起來
const blob = (R, v) => { const S = [4.6, 4, 3.5, 4.2][v % 4], n = R.int(0, 999); return (p, t, D) => { const ph = (t / D) * TAU; p.circle(0, 0, S + 1, PINKA[1]); p.shade(-7, -7, 7, 7, (x, y, o) => { const a = Math.atan2(y, x), r = S * (1 + 0.13 * Math.sin(3 * a + ph + n) + 0.08 * Math.sin(2 * a - ph)); const d = Math.hypot(x, y); if (d < r) o.c = PINKA[d > r * 0.72 ? 3 : 4]; }); p.circle(-S * 0.25, -S * 0.3, S * 0.36, PINKA[7]); }; };
const plus = (R, v) => { const s = [3, 2, 2, 1][v % 4], dx = R.range(-3, 3); return (p, t, D) => { const u = t / D, y = -u * 16, x = dx * u, a = 1.7 - u * 1.7, k = u < 0.12 ? 7 : 5; for (let i = -s; i <= s; i++) for (const w of s > 1 ? [0, 1] : [0]) { p.dot(x + i, y + w, WHITE[k], a); p.dot(x + w, y + i, WHITE[k], a); } p.dot(x, y, WHITE[7], a); }; };
const leaf = (R) => { const c = R.pick([["#2f7a2a", "#6cb83a"], ["#a8541c", "#e8962e"], ["#5a7a2a", "#b8d060"]]).map(hex), k = R.range(0, TAU), s = R.range(1.6, 3); return (p, t, D) => { const a = k + (t / D) * TAU, w = Math.abs(Math.sin(a * 1)) * s * 0.7 + 0.6; for (let i = -s; i <= s; i += 0.5) { const h = w * (1 - Math.abs(i) / (s + 0.5)); for (let j = -h; j <= h; j += 0.5) p.px(Math.cos(a) * i - Math.sin(a) * j, Math.sin(a) * i + Math.cos(a) * j, c[j < 0 ? 1 : 0]); } }; };

// 龍捲風: pixelfx 的 tornado, 換成淡綠的風色
const twister = await load("src/fx/nature/tornado.js");
const wind = (h) => (R, v) => { const o = { ...twister.meta.options, height: h, seed: 4 + v * 7, palette: ["#24443e", "#2f5a50", "#4a7d70", "#68a08f", "#8fc9b4", "#b4e0d0", "#dff5ec", "#ffffff"] }; const inst = (q) => { const fx = C.createFx(twister, { x: 0, y: 0, ...o }); return { fx, q }; };
  return (p, t, D, frame) => { const { fx } = inst(); const at = (t / D) * twister.meta.duration; if (at > 0) fx.update(at); fx.draw(frame); C.painterFor(frame).reset().place(0, 0); }; };

// 名字: [格寬, 格高, 原點 x, 原點 y, 幾種, 幾格, 一秒幾格, 畫法, 亮光多強]
const PIECES = {
  flame: [30, 46, 15, 42, 12, 14, 18, flame(FIRE), 0.35], flame_blue: [30, 46, 15, 42, 8, 14, 18, flame(BLUE), 0.35],
  lick: [16, 18, 8, 12, 8, 7, 20, lick(FIRE), 0.4], lick_blue: [16, 18, 8, 12, 8, 7, 20, lick(BLUE), 0.4],
  blast: [68, 70, 34, 44, 8, 12, 20, blast(FIRE), 0.35], blast_blue: [68, 70, 34, 44, 8, 12, 20, blast(BLUE), 0.35], blast_pink: [68, 70, 34, 44, 8, 12, 20, blast(PINK), 0.35],
  ice: [36, 42, 18, 36, 12, 14, 20, spikes(ICE), 0.3], rock: [36, 42, 18, 36, 12, 12, 22, spikes(ROCK, true), 0],
  puff: [32, 30, 16, 18, 8, 10, 16, puff, 0], stone: [14, 14, 7, 7, 8, 8, 16, rock, 0],
  hit: [32, 32, 16, 16, 12, 5, 24, hit(GOLDV), 0.4], hit_ice: [32, 32, 16, 16, 8, 5, 24, hit(ICE), 0.4],
  zap: [40, 40, 20, 20, 8, 6, 20, zap(VOLT), 0.5], zap_gold: [40, 40, 20, 20, 8, 6, 20, zap(GOLDV), 0.5],
  beam: [24, 84, 12, 80, 8, 12, 20, beam, 0], star: [17, 17, 8, 8, 8, 9, 18, star, 0.4], plus: [14, 26, 7, 21, 8, 10, 16, plus, 0],
  acid: [48, 36, 24, 28, 8, 10, 18, splash(ACID), 0], pink: [48, 36, 24, 28, 8, 10, 18, splash(PINKA), 0], blood: [44, 36, 22, 28, 8, 8, 20, splash(BLOOD), 0],
  bubble: [18, 26, 9, 20, 8, 10, 12, bubble, 0], vapour: [32, 40, 16, 30, 8, 12, 9, vapour, 0], blob: [14, 14, 7, 7, 4, 6, 12, blob, 0], leaf: [8, 8, 4, 4, 8, 8, 14, leaf, 0],
  wind: [104, 108, 52, 96, 2, 12, 15, wind(62), 0], wind_big: [112, 142, 56, 130, 2, 12, 15, wind(90), 0],
};

const VIOLETF = ramp(["#1a0830", "#3a1270", "#5f1fb8", "#8a35ea", "#ab5cff", "#c78cff", "#e0bcff", "#f6e8ff", "#ffffff"]), VIOLETH = F.hotFirst(VIOLETF);
PIECES.flame_violet = [30, 46, 15, 42, 8, 14, 18, flame(VIOLETH), 0.35];
// 雙月刃: 會轉的彎月 (24 格一圈), 外緣是亮刃, 裡面有刻紋, 兩端收尖
const LUNA = ramp(["#1c1a3a", "#3a3570", "#5a56a8", "#8a86d8", "#b4b0f4", "#d4d2ff", "#eeeeff", "#ffffff"]);
PIECES.crescent = [60, 60, 30, 30, 1, 24, 24, (R, v) => (p, t, D) => { const turn = Math.round((t / D) * 24) / 24 * TAU, cs = Math.cos(turn), sn = Math.sin(turn);
  p.shade(-28, -28, 28, 28, (x, y, o) => { const X = x * cs + y * sn, Y = -x * sn + y * cs, a = 25 - Math.hypot(X, Y), b = Math.hypot(X + 10, Y) - 19.5; if (a < 0 || b < 0) return; const m = a / (a + b), ang = Math.atan2(Y, X); if (a + b < 1) { o.c = LUNA[7]; return; }
    let k = a < 1 ? 7 : a < 2 ? 6 : b < 0.9 ? 1 : 5.2 - m * 3.6 + grain(x, y) * 0.7; if (Math.abs(m - 0.5) < 0.09 && Math.abs(ang) < 1.15) k = Math.floor(ang * 9 + 90) % 3 === 0 ? 7 : 2; o.c = LUNA[clamp(Math.round(k), 0, 7)]; });
  for (const q of [-1, 1]) { const X = 14.5, Y = q * 20.3; p.dot(X * cs - Y * sn, X * sn + Y * cs, LUNA[7], 1); } }, 0];
// 龍捲上面的雲盤: 斜斜看下去、往中心捲進去的一圈烏雲, 邊緣是碎的, 裡面偶爾亮一下
const STORM = ramp(["#101826", "#1a2738", "#27394d", "#395066", "#527083", "#789aa3", "#a8c8c8", "#dcf2ea"]);
PIECES.u_cloud = [184, 84, 92, 42, 1, 16, 15, (R, v) => { const seed = R.int(0, 9999), flash = [[0.16, -40, -4], [0.5, 34, 6], [0.72, -8, 12]];
  return (p, t, D) => { const den = (x, y) => { const X = x / 84, Y = y / 33, d = Math.hypot(X, Y), a = Math.atan2(Y, X), w = a - t * 3.4 + 3.2 * Math.log(d + 0.14), q = 1.5 + d * 2.2; return 0.62 - Math.abs(d - 0.58) * 1.75 + 0.85 * C.fbm(Math.cos(w) * q + 7, Math.sin(w) * q, seed, 5) + 0.12 * Math.cos(w * 3); };
    p.shade(-90, -40, 90, 40, (x, y, o) => { const m = den(x, y); if (m < 0.16) return; const lit = (den(x + 2.2, y + 2.8) - m) * 1.5; let k = 2.2 - y / 22 + lit * 5 + m * 1.3 + grain(x, y) * 0.8; for (const [at, fx, fy] of flash) { const u = t / D - at; if (u > 0 && u < 0.12) k += 5 * (1 - u / 0.12) * Math.exp(-(((x - fx) / 24) ** 2 + ((y - fy) / 13) ** 2)); } o.c = STORM[clamp(Math.round(k), 0, 7)]; o.a = clamp((m - 0.16) * 5 + grain(x, y) * 0.4 + 0.1, 0, 0.94); }); }; }, 0];
PIECES.ice_lean = [64, 42, 18, 36, 12, 14, 20, spikes(ICE, false, true), 0.3];  // 往右斜的冰刺
PIECES.lick_violet = [16, 18, 8, 12, 8, 7, 20, lick(VIOLETH), 0.4];

// 最終形態的招牌畫面: pixelfx 整套的特效換色, 只取最精彩的那一段。名字: [哪個特效, 從第幾秒, 到第幾秒, 幾格, 一秒幾格, 選項, 幾種]
const big = (K, tilt = 0) => (R, v) => { const n = R.int(4, 6), bl = Array.from({ length: n }, (_, i) => ({ x: i ? (i % 2 ? 1 : -1) * R.range(5, 14) : 0, h: i ? R.range(26, 50) : R.range(62, 76), w: i ? R.range(9, 13) : R.range(15, 19), l: tilt + (i ? (i % 2 ? 1 : -1) * R.range(0.12, 0.42) : R.range(-0.08, 0.08)), at: i * 0.025, jag: R.range(0.35, 0.7) })).sort((a, b) => a.h < b.h ? 1 : -1);
  const bits = Array.from({ length: 46 }, () => ({ h: R.next(), x: R.range(-9, 9), vx: R.range(-90, 90), vy: -R.range(20, 110), s: R.range(1, 3.4) }));
  const heap = Array.from({ length: 22 }, () => ({ x: R.range(-20, 20), y: R.range(-3, 5), s: R.range(1.4, 4.2), k: R.int(3, 6) })).sort((a, b) => a.y - b.y);  // 底下頂起來的碎冰和霜
  const foot = (p, k) => { p.shade(-26, -5, 26, 9, (x, y, o) => { const d = Math.hypot(x / 25, (y - 1.5) / 6.5) + C.fbm(x * 0.2, y * 0.2, 5, 3) * 0.45; if (d > k) return; o.c = K[7]; o.a = clamp((k - d) * 1.6, 0, 0.6); }); for (const q of heap) { const s = q.s * k, x = q.x * (0.6 + 0.4 * k); p.poly([[x - s, q.y], [x - s * 0.3, q.y - s * 1.5], [x + s * 0.5, q.y - s * 1.1], [x + s, q.y]], K[q.k]); p.line(x - s, q.y, x - s * 0.3, q.y - s * 1.5, K[7]); p.line(x - s, q.y + 0.5, x + s, q.y + 0.5, K[0]); } };
  return (p, t, D) => { const br = D * 0.66; if (t < br) { for (const q of bl) { if (t < q.at) continue; const h = q.h * ease.outBack(clamp((t - q.at + 0.05) / 0.13), 1.5); I.blade(p, q.x, 0, q.x + Math.sin(q.l) * h, -Math.cos(q.l) * h, q.w, K, { jag: q.jag, glint: t > 0.16 && t < 0.45 ? (t - 0.16) / 0.29 : -1, white: false }); } foot(p, clamp((t + 0.03) / 0.12)); }
    else for (const b of bits) { const a = t - br, k = 1 - a / (D - br), x = b.x + b.vx * a, y = Math.min(0, -b.h * 62 + b.vy * a + 260 * a * a); const w = b.vx * 0.12 * a * 6 + b.h * 9, q = b.s * (0.7 + 0.5 * k), P = (e, l) => [x + Math.cos(w + e) * q * l, y + Math.sin(w + e) * q * l]; p.poly([P(0, 1.6), P(1.9, 0.8), P(3.3, 1.1), P(4.6, 0.7)], K[Math.sin(w) > 0 ? 6 : 4]); p.line(...P(0, 1.6), ...P(1.9, 0.8), K[7]); } }; };
const ULT = {
  u_pillar: ["fire/flame-pillar", 0.78, 2.7, 15, 19, { height: 78, light: 0.3, palette: ["#1a0830", "#2c0e5a", "#4a1896", "#6c24cc", "#8a35ea", "#a452ff", "#bd7cff", "#d8b0ff", "#f4e4ff"] }, 3],
  u_void: ["shadow/dark-explosion", 0.45, 2.3, 15, 17, { palette: ["#050a24", "#0c1c52", "#17389a", "#2a63dc", "#4a96ff", "#86c4ff", "#c8e8ff", "#ffffff"] }, 2],
  u_clap: ["lightning/thunderclap", 0.12, 0.95, 12, 20, { reach: 34, light: 0.5, palette: ["#1a0a33", "#3a1b78", "#6a30c0", "#8f5af0", "#b98cff", "#d8c0ff", "#f2e6ff", "#ffffff"] }, 3],
  u_clap_gold: ["lightning/thunderclap", 0.12, 0.95, 12, 20, { reach: 34, light: 0.5, palette: ["#3a1a08", "#7a3a10", "#c86a18", "#ff9a2a", "#ffc23a", "#ffe27a", "#fff6c0", "#ffffff"] }, 3],
  u_plasma: ["explosions/plasma-explosion", 0.02, 0.44, 9, 22, { light: 0.6 }, 3],
  u_wings: ["holy/resurrection", 1.75, 4.2, 20, 19, {}, 3],
  u_earth: ["nature/earth-spike", 0.3, 2.9, 14, 16, {}, 2],
  u_skull: ["critters/flying-skull", 0, 2.4, 20, 12, { floor: false, palette: ["#0c1a0c", "#173a14", "#2f6a1c", "#4c9020", "#6cb428", "#8ee03a", "#c0ff62", "#ecffb0", "#ffffff"] }, 2],
  u_blood: ["shadow/eclipse", 0, 4, 10, 14, { palette: ["#14020a", "#3c0810", "#7a0e1c", "#b8142e", "#ec2c48", "#ff6a72", "#ffb0b0", "#ffffff"] }, 2],
  u_moon: ["shadow/eclipse", 0, 4, 10, 14, { palette: ["#1c1a3a", "#3a3570", "#5a56a8", "#8a86d8", "#b4b0f4", "#d4d2ff", "#eeeeff", "#ffffff"] }, 2],
  u_flake: ["ice/snowflake-burst", 0.22, 2.7, 15, 17, {}, 3],
  u_geyser: ["water/geyser", 1.45, 3.7, 15, 20, { height: 80, light: 0.4, palette: ["#04203a", "#07406a", "#0a6a9c", "#1298c4", "#30c8e0", "#7ceaf0", "#c8fbff", "#ffffff"] }, 4],
  u_spring: ["water/geyser", 1.45, 3.7, 15, 18, { height: 52, light: 0.35, palette: ["#0c3a2a", "#12603c", "#1e9058", "#34a868", "#5cd084", "#96ee9c", "#d2ffc4", "#eaffe0"] }, 3],
  u_crit: ["impacts/crit-hit", 0.0, 0.5, 9, 22, { light: 0.35, height: 46 }, 4],
  u_crit_ice: ["impacts/crit-hit", 0.0, 0.5, 9, 22, { light: 0.35, height: 46, palette: ["#0a1a4a", "#163c8c", "#2a6cd0", "#4aa4f4", "#86d4ff", "#c0f0ff", "#ecfcff", "#ffffff"] }, 4],
};
// 蘑菇雲: 白一下, 火球往上滾、帽子攤開, 底下一根柱子, 地上一圈往外推的塵土; 從裡面冷掉變成煙
const nuke = (R, v) => { const seed = R.int(0, 9999), H = FIRE, SM = ramp(["#2a252e", "#3a343e", "#4e464f", "#675d64", "#857a7e"]), DU = ramp(["#4a3a30", "#6a5442", "#8a7058", "#a88d70", "#c4aa8a"]), lob = Array.from({ length: 11 }, (_, i) => ({ a: i / 11 * TAU + R.range(-0.2, 0.2), s: R.range(0.75, 1.2) })), bits = Array.from({ length: 34 }, () => ({ a: R.range(-Math.PI, 0), v: R.range(90, 260), life: R.range(0.25, 0.7) }));
  return (p, t, D) => { const u = t / D, up = 74 * ease.outCubic(clamp(u * 1.25)), rx = 15 + 33 * ease.outCubic(clamp(u * 1.5)), ry = 15 + 13 * ease.outCubic(clamp(u * 1.4)), skirt = 18 + 62 * ease.outCubic(u);
    const at = (x, y) => { let m = 1 - Math.hypot(x / rx, (y + up) / ry), roll = t * 5; for (const q of lob) { const g = q.a + roll * 0.25, cx = Math.cos(g) * rx * 0.72, cy = -up + Math.sin(g) * ry * 0.66; m = Math.max(m, 0.75 - Math.hypot(x - cx, y - cy) / (ry * 0.62 * q.s)); }
      const h = clamp(-y / Math.max(8, up)); if (y < 2 && y > -up) m = Math.max(m, 0.62 - Math.abs(x + noise(y * 0.06 + t * 3, seed) * 3) / (7 + 16 * Math.pow(1 - h, 4) + 5 * h * h)); return m + 0.4 * C.fbm(x * 0.075 + seed, (y + up * 0.8) * 0.075, seed, 4); };
    const dust = (x, y) => 0.5 - Math.abs(Math.hypot(x / skirt, (y + 3) / (skirt * 0.24)) - 0.8) * 2.2 - u * 0.4 + 0.6 * C.fbm(x * 0.09 + seed, y * 0.12 - t * 2, seed + 9, 3);
    p.shade(-86, -26, 86, 20, (x, y, o) => { const d = dust(x, y); if (d < 0.1) return; const l = clamp(0.45 + (dust(x + 1.2, y + 1.6) - d) * 1.5 + grain(x, y) * 0.18, 0, 0.99); o.c = DU[Math.floor(l * 5)]; o.a = clamp((1 - u) * 2.4 * (0.3 + d * 2)); });
    p.shade(-62, -122, 62, 8, (x, y, o) => { const h = at(x, y); if (h < 0.07) return; if (t < 0.05) { o.c = H[h > 0.3 ? 0 : 1]; return; }
      const lit = clamp((at(x + 1, y + 1.3) - h) * 1.9, -0.32, 0.32), heat = Math.min(1, h * 1.4) * 0.8 + 0.5 + lit - u * 1.5 - (y > -up * 0.6 ? 0.1 : 0); if (heat > 0.14) { o.c = step(H, Math.min(0.96, heat), x, y, 0.09); return; }
      if (h < 0.07 + clamp((u - 0.62) * 2.6) * (0.55 + 0.5 * C.fbm(x * 0.13, y * 0.13, seed + 5, 2))) return; o.c = SM[clamp(Math.floor((0.45 + lit * 1.9 + grain(x, y) * 0.16) * 5), 0, 4)]; });
    if (u < 0.45) { p.glow(0, -up * 0.8, 58, H[3], 0.34 * (1 - u * 2.2)); }
    for (const b of bits) if (t < b.life) { const [x, y] = fly(0, -8, Math.cos(b.a) * b.v, Math.sin(b.a) * b.v, t, 260, 1.8), [vx, vy] = flyV(Math.cos(b.a) * b.v, Math.sin(b.a) * b.v, t, 260, 1.8); if (y < 4) F.spark(p, x, y, vx, vy, 1 - t / b.life, [H[0], H[2], H[4], H[5]]); } }; };
const mods = {}; for (const u of Object.values(ULT)) mods[u[0]] ??= await load(`src/fx/${u[0]}.js`);
// 有手、羽毛、水花這種一筆一筆描邊的: 畫細一倍筆畫就變成一條條細線, 不像像素。用原本的密度烤, 遊戲裡放大兩倍 (一點 = 2, 跟角色一樣)
const COARSE = ["u_wings", "u_geyser", "u_spring", "u_blood", "u_moon", "u_plasma", "u_clap", "u_clap_gold", "u_flake", "u_crit", "u_crit_ice", "u_skull"];
const shot = (u, v, K = 2) => { globalThis.PEN = K; globalThis.BARE = true; const m = mods[u[0]], fx = C.createFx(m, { x: 0, y: 0, ...u[5], seed: (m.meta.options.seed ?? 1) + v * 7 }), [w, h] = m.meta.size.map((q) => q * K), o = (m.meta.origin ?? m.meta.size.map((q) => q / 2)).map((q) => q * K), out = []; let t = 0;
  for (let f = 0; f < u[3]; f++) { const want = u[1] + ((u[2] - u[1]) * f) / u[3]; while (t < want) { fx.update(1 / 60); t += 1 / 60; }
    const fr = C.createFrame(w, h, -o[0], -o[1]); fx.draw(fr); const px = C.composite(fr, new Uint8ClampedArray(w * h * 4), null);
    if (u[0].endsWith("geyser")) for (let y = o[1] - 1; y <= o[1] + 1; y++) for (let x = 0; x < w; x++) if (Math.abs(x - o[0]) > 7 * K) px.fill(0, (y * w + x) * 4, (y * w + x) * 4 + 4);  // 水面那條橫線不要
    if (u[0].endsWith("eclipse")) { const MOON = ramp(u[5].palette), cx = o[0], cy = o[1];  // 中間黑的那塊換成有坑洞的月亮
      const pits = [[-7, -5, 5], [6, 3, 6], [-4, 9, 3.5], [8, -9, 3], [-12, 5, 2.5], [1, -13, 2.5]];
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const s = (y * w + x) * 4, dx = (x + 0.5 - cx) / K, dy = (y + 0.5 - cy) / K, d = Math.hypot(dx, dy); if (d > 21.2 && (d > 22.5 || px[s] + px[s + 1] + px[s + 2] > 130)) continue;
        let k = 5 - Math.round((d / 21) * 0.8 + (dx + dy) / 24 + C.fbm(dx * 0.22, dy * 0.22, 5, 3) * 1.1 + grain(dx, dy) * 0.5); for (const [a, b, r] of pits) { const q = Math.hypot(dx - a, dy - b); if (q < r) k -= q > r - 1.2 && dx - a + dy - b > 0 ? 0 : 1; }
        const c = MOON[clamp(k, 2, 6)]; px[s] = c & 255; px[s + 1] = (c >> 8) & 255; px[s + 2] = (c >> 16) & 255; px[s + 3] = 255; } }
    if (u[0].endsWith("dark-explosion")) { const NIGHT = ramp(["#02030c", "#050a24", "#0a1644", "#17389a", "#2a63dc", "#86c4ff"]), cx = o[0], cy = o[1] - 14 * K;  // 黑洞裡面: 往中心捲的藍色旋臂
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const s = (y * w + x) * 4, dx = (x + 0.5 - cx) / K, dy = (y + 0.5 - cy) / K, d = Math.hypot(dx, dy); if (d > 17 || px[s + 3] < 200 || px[s] + px[s + 1] + px[s + 2] > 140) continue;
        const arm = Math.sin(Math.atan2(dy, dx) * 2 + Math.log(d + 1.5) * 5 + f * 1.1 + C.fbm(dx * 0.2, dy * 0.2, 7, 2) * 2), k = clamp((d / 16) * (0.35 + 0.75 * arm) + grain(dx, dy) * 0.12), c = NIGHT[Math.min(5, Math.floor(k * 6))]; px[s] = c & 255; px[s + 1] = (c >> 8) & 255; px[s + 2] = (c >> 16) & 255; } }
    out.push(fewer(px, 72)); }
  globalThis.PEN = 2; return { w, h, o, out }; };


// ---- 地上的痕跡: 只有黑、白和透明度, 疊在草地、泥土上顏色就跟著地面走。光從左上來 ----
const BLACK = hex("#0a0706"), LIGHT = hex("#fff3d8");
const blank = (w, h) => ({ w, h, px: new Uint8ClampedArray(w * h * 4) });
const set = (m, x, y, c, a) => { if (x < 0 || y < 0 || x >= m.w || y >= m.h || a <= 0) return; const i = (y * m.w + x) * 4; m.px[i] = c & 255; m.px[i + 1] = (c >> 8) & 255; m.px[i + 2] = (c >> 16) & 255; m.px[i + 3] = Math.min(255, Math.round(a * 15) * 17); };
// 裂開的地面: 碎成一塊一塊的板子 (越靠中間越碎), 每塊有自己的高低和傾斜, 板子之間是縫。縫的上緣看得到土壁, 越往下越黑;
// 迎光的邊亮、背光的邊暗, 縫邊的草皮被掀掉露出土, 旁邊有崩下來的碎土。越外面縫越細, 最後只剩幾條往外跑。
// 回傳三張: 明暗 (黑、白)、土 (灰階, 進遊戲再染成那張地圖的土色)、縫裡的光 (白的, 岩漿 / 藍火 / 紫電用)
const GROW = 5, FLAT = 0.88;
function crack(R, r) {
  const n = Math.ceil(r) * 2 + 10, c = n / 2, seed = R.int(0, 9999), wide = clamp(r / 11, 4, 13), pts = [], big = r > 70;
  for (const [q, k] of big ? [[0.1, 3], [0.29, 6], [0.5, 9], [0.76, 11], [1.08, 13], [1.4, 14]] : [[0.12, 2], [0.42, 5], [0.8, 8], [1.25, 10]]) { const a = R.range(0, TAU); for (let i = 0; i < k; i++) { const g = a + (i + R.range(-0.3, 0.3)) / k * TAU, d = q * r * R.range(0.86, 1.14); pts.push({ x: Math.cos(g) * d, y: Math.sin(g) * d, d: d / r, h: R.range(-1, 1), tx: R.range(-1, 1), ty: R.range(-1, 1), out: R.range(0.55, 1) }); } }
  const pair = new Map(), edge = (i, j) => { const k = i < j ? i * 999 + j : j * 999 + i; let e = pair.get(k); if (!e) { const a = pts[i], b = pts[j], mx = (a.x + b.x) / 2, my = (a.y + b.y) / 2, l = Math.hypot(b.x - a.x, b.y - a.y) || 1, m = Math.hypot(mx, my) || 1, along = Math.abs((-(b.y - a.y) * mx + (b.x - a.x) * my) / (l * m)), far = m / r;
      const keep = far < 0.42 ? 1 : along > 0.75 ? 0.92 - far * 0.35 : 0.74 - far * 0.6; e = { l, on: R.next() < keep, w: R.range(0.55, 1.15), end: far < 0.42 ? R.range(0.75, 1) : R.range(0.72, 1) }; pair.set(k, e); } return e; };
  const W = new Float32Array(n * n), A = new Float32Array(n * n), G = new Int16Array(n * n);  // W: 離縫邊多遠 (負的 = 在縫裡), A: 離中心多遠, G: 哪一塊板子
  for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) { const X0 = x + 0.5 - c, Y0 = (y + 0.5 - c) / FLAT, X = X0 + noise(X0 * 0.13 + 7, seed + Math.round(Y0 / 9)) * 1.2 + C.fbm(X0 * 0.09, Y0 * 0.09, seed, 3) * 9, Y = Y0 + C.fbm(X0 * 0.09 + 40, Y0 * 0.09, seed + 1, 3) * 9;
    let a = 0, b = 0, da = 1e9, db = 1e9; for (let i = 0; i < pts.length; i++) { const d = (X - pts[i].x) ** 2 + (Y - pts[i].y) ** 2; if (d < da) { db = da; b = a; da = d; a = i; } else if (d < db) { db = d; b = i; } }
    const e = edge(a, b), i = y * n + x, d = Math.hypot(X0, Y0) / r; A[i] = d; G[i] = a; const taper = Math.pow(clamp(1 - d / e.end), 0.75); W[i] = e.on && taper > 0 ? (db - da) / (2 * e.l) - wide * 0.5 * e.w * taper * (0.75 + 0.5 * noise(X0 * 0.21 + Y0 * 0.17, seed + 3)) - 0.15 : 99; }
  const crumbs = Array.from({ length: Math.round(r * 0.5) }, () => { const g = R.range(0, TAU), d = r * R.range(0.12, 0.85); return { x: Math.floor(Math.cos(g) * d + c), y: Math.floor(Math.sin(g) * d * FLAT + c), s: R.chance(0.25) && big ? 3 : R.chance(0.5) ? 2 : 1, d: d / r }; });
  const out = [], spots = [], EARTH = (v) => { const q = clamp(Math.round(v * 255), 0, 255); return (255 << 24) | (q << 16) | (q << 8) | q; };
  for (let f = 0; f < GROW; f++) { const reach = 0.3 + 0.75 * ease.outCubic((f + 1) / GROW), shut = (1 - (f + 1) / GROW) * wide * 0.3, m = blank(n, n), u = blank(n, n), g = blank(n, n);
    const inn = (x, y) => { if (x < 0 || y < 0 || x >= n || y >= n) return false; const i = y * n + x; return W[i] < -shut * (1 - A[i]) && A[i] < reach; };
    for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) { const i = y * n + x, X = x + 0.5 - c, Y = y + 0.5 - c, gr = grain(X / 2, Y / 2);
      if (inn(x, y)) { let k = 1; while (k < 9 && inn(x, y - k)) k++; let down = 1; while (down < 9 && inn(x, y + down)) down++; const wall = Math.min(5, Math.ceil((k + down) * 0.5)) * clamp(1.15 - A[i]);
        if (k <= wall) set(u, x, y, EARTH(0.62 - 0.36 * (k - 1) / Math.max(1, wall) + gr * 0.12 + 0.12 * noise(X * 0.6, seed + 9)), 1); else set(m, x, y, BLACK, 0.86);
        const deep = Math.min(k, down) + (-W[i] - shut) * 0.4; if (k > Math.min(2, wall * 0.5) && deep > 1.1) { set(g, x, y, C.WHITE, clamp(0.3 + deep * 0.16) * (1 - 0.55 * A[i])); if (f === GROW - 1 && deep > 3 && R.chance(0.02)) spots.push([Math.round(X), Math.round(Y)]); } continue; }
      if (A[i] > reach) continue;
      const q = pts[G[i]], near = clamp((Math.min(reach * 0.8, 0.62) - A[i]) / 0.22);
      if (inn(x, y - 1) || (inn(x - 1, y) && !inn(x + 1, y))) { set(m, x, y, LIGHT, 0.3 * clamp(1.25 - A[i])); continue; }  // 迎光的邊
      if (inn(x, y + 1)) { set(m, x, y, LIGHT, 0.16 * clamp(1.25 - A[i])); continue; }
      if (inn(x + 1, y)) { set(m, x, y, BLACK, 0.36); continue; }
      const torn = 0.3 + 3.4 * clamp(1 - A[i]) * (0.5 + noise(X * 0.5 + Y * 0.37, seed + 5)); if (W[i] < torn) { set(u, x, y, EARTH(0.56 + 0.16 * noise(X * 0.9, seed + Math.floor(Y)) + gr * 0.12), 0.86); continue; }  // 草皮掀掉露出土
      const tilt = q.h * 0.09 + ((X - q.x) * q.tx + (Y - q.y * FLAT) * q.ty) / r * 0.55; const v = clamp(tilt * 1.3, -0.3, 0.22) * near + gr * 0.05 * near; if (Math.abs(v) > 0.03) set(m, x, y, v > 0 ? LIGHT : BLACK, Math.abs(v)); }
    for (const q of crumbs) if (q.d < reach) for (let j = 0; j <= q.s; j++) for (let i = 0; i < q.s; i++) { if (inn(q.x + i, q.y + j)) continue; if (j < q.s) { set(m, q.x + i, q.y + j, BLACK, 0.001); set(u, q.x + i, q.y + j, EARTH(j === 0 ? 0.92 : 0.6), 1); } else set(m, q.x + i + (q.s > 1 ? 1 : 0), q.y + j, BLACK, 0.4); }
    out.push([m, u, g]); }
  return { n, out, spots: spots.slice(0, 24) }; }
// 一小片痕跡 (邊緣破碎): 焦痕是黑的加灰白的灰燼, 冰霜是白的加結晶紋, 水漬是暗的加反光
const patch0 = (kind) => (R, r) => { const n = Math.ceil(r) * 2 + 4, c = n / 2, m = blank(n, n), seed = R.int(0, 9999), arms = Array.from({ length: 9 }, () => [R.range(0, TAU), R.range(0.5, 1)]);
  for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) { const X = x + 0.5 - c, Y = (y + 0.5 - c) / (kind === "haze" ? 1 : 0.86), d = Math.hypot(X, Y) / r, f = C.fbm(X * 3.4 / r + 9, Y * 3.4 / r, seed, 4), e = 1 - d + f * (kind === "haze" ? 0.22 : 0.5); if (e < 0.08 || d > 1) continue; const g = grain(X / 2, Y / 2), fine = C.fbm(X * 0.35, Y * 0.35, seed + 3, 2);
    if (kind === "haze") { const a = clamp(0.55 + 0.45 * C.fbm(X * 0.035, Y * 0.035, seed + 5, 4) + g * 0.12) * clamp(e * 5); set(m, x, y, C.WHITE, a); }
    else if (kind === "scorch") { if (fine > 0.6 && e > 0.25) set(m, x, y, LIGHT, 0.2); else set(m, x, y, BLACK, clamp(e * 0.85 + g * 0.22 + fine * 0.15, 0, 0.6)); }
    else if (kind === "frost") { let a = clamp(e * 0.42 + g * 0.2, 0, 0.34); const an = Math.atan2(Y, X); for (const [q, l] of arms) { let t = Math.abs(((an - q + Math.PI * 3) % TAU) - Math.PI) * d * r; if (d < l && (t < 0.7 || (Math.floor(d * r) % 5 === 0 && t < 3.2 * (1 - d)))) a = 0.42; } set(m, x, y, C.WHITE, a); }
    else { const s = C.fbm(X * 0.09, Y * 0.3, seed + 7, 2); set(m, x, y, s > 0.34 && e > 0.3 ? C.WHITE : BLACK, s > 0.34 && e > 0.3 ? 0.42 : clamp(e * 0.7 + g * 0.1, 0, 0.36)); } }
  return m; };

// ---- 魔法陣: 一點 = 遊戲裡 2。前 IN 格從一個方向一路刻出來, 後面 8 格一直循環 (星形轉到下一個角、符文輪流亮) ----
const IN = 8, RUNES = ["01110100010011000100", "10001010100010001110", "00100011101010100100", "11111000010011111000", "10001110111010110001", "01010111110101011111", "00100010101000111111", "11100100101110010010", "10101101010111000100", "01110101011111101010"];
const EMBLEM = {
  sun: (x, y, t) => { const d = Math.hypot(x, y), a = Math.atan2(y, x); return d < 0.34 ? (d > 0.24 ? 4 : d < 0.12 ? 5 : 2) : d < 0.44 ? 0 : d < 0.62 + 0.36 * Math.pow(Math.abs(Math.cos(a * 4 + t)), 5) && Math.abs(Math.cos(a * 4 + t)) > 0.72 ? 4 : 0; },
  eye: (x, y, t) => { const e = Math.abs(y) - 0.5 * (1 - x * x); if (Math.abs(x) > 1 || e > 0.08) return 0; if (e > -0.08) return 4; const d = Math.hypot(x, y); return Math.abs(x) < 0.07 && Math.abs(y) < 0.3 ? 1 : d < 0.34 ? (d > 0.24 ? 5 : 3) : 0; },
  flame: (x, y, t) => { const w = 0.62 * Math.pow(clamp((y + 1) / 1.5), 0.8) * (y > 0.5 ? Math.sqrt(clamp((1 - y) * 2)) : 1), q = Math.abs(x + 0.13 * Math.sin(y * 5 + t)); return y < -1 || y > 0.98 || q > w ? 0 : q > w - 0.13 ? 4 : q < w * 0.4 && y > 0.1 ? 5 : 2; },
  flake: (x, y, t) => { const d = Math.hypot(x, y), k = ((Math.atan2(y, x) / TAU * 6 + 6.5) % 1 - 0.5) / 6 * TAU, along = d * Math.cos(k), off = Math.abs(d * Math.sin(k)); return d > 1 ? 0 : off < 0.09 ? 4 : (Math.abs(along - off - 0.45) < 0.09 && off < 0.32) || (Math.abs(along - off - 0.1) < 0.09 && off < 0.2) ? 3 : 0; },
  compass: (x, y, t) => { const d = Math.hypot(x, y), a = Math.atan2(y, x), k = Math.abs(((a / TAU * 8 + 8.5) % 1) - 0.5), odd = Math.round(a / TAU * 8) & 1, far = odd ? 0.6 : 1; if (d < 0.14) return 5; const w = (1 - d / far) * 0.2; return d < far && k * d * 0.8 < w ? ((a / TAU * 8 + 8.5) % 1 < 0.5 ? 4 : 2) : 0; } };
const sigil = (pal, n, skip, emblem, r, v, way) => { const c = r + 3, size = c * 2, out = [], R = new Rng(r * 31 + v * 7 + n), S = ramp(pal), Z = r > 60 ? 2 : 1, nr = Math.max(8, Math.round(TAU * r / (Z * 8.5))), glyph = Array.from({ length: nr }, () => R.pick(RUNES)), start = R.range(0, TAU), inner = r - 7 - 4 * Z, core = inner * 0.36;
  for (let f = 0; f < IN + 8; f++) { const m = blank(size, size), lay = new Uint8Array(size * size), k = f < IN ? (f + 1) / IN : 1, spin = way * (f < IN ? f - IN : f - IN) / 8 * TAU / n, dot = (x, y, q) => { x = Math.floor(x + c); y = Math.floor(y + c); if (x >= 0 && y >= 0 && x < size && y < size && lay[y * size + x] < q) lay[y * size + x] = q; };
    const line = (x0, y0, x1, y1, q, wide) => { const l = Math.hypot(x1 - x0, y1 - y0), nx = -(y1 - y0) / l, ny = (x1 - x0) / l; for (let i = 0; i <= l; i += 0.5) for (let w = 0; w < wide; w += 0.5) dot(x0 + (x1 - x0) * i / l + nx * (w - wide / 2), y0 + (y1 - y0) * i / l + ny * (w - wide / 2), q); };
    // 刻在地上的線: 粗細一直變、有些地方斷掉、隔一段有一顆菱形的釘子, 不是一條等寬的直線
    const carved = (x0, y0, x1, y1, grow, i) => { const l = Math.hypot(x1 - x0, y1 - y0), nx = -(y1 - y0) / l, ny = (x1 - x0) / l, step = l / Math.max(2, Math.round(l / 17)); for (let q = 0; q <= l * grow; q += 0.5) { const u = q / l, rough = C.fbm(q * 0.13 + i * 5, v * 3 + r, 71, 3), W = (Z + 1.1) * (0.55 + 0.75 * Math.abs(Math.cos(q / step * Math.PI))) + rough * 2.2, x = x0 + (x1 - x0) * u, y = y0 + (y1 - y0) * u; if (rough < -0.3) continue;
        for (let w = -W / 2 - 0.8; w <= W / 2 + 0.8; w += 0.5) dot(x + nx * w, y + ny * w, Math.abs(w) > W / 2 ? 1 : w * (nx + ny) < -W * 0.16 ? 4 : rough > 0.12 ? 3 : 2);
        if (Z > 1 && q > step * 0.4 && q % step < 0.5) for (let Y = -3; Y <= 3; Y++) for (let X = -3; X <= 3; X++) { const d = Math.abs(X) + Math.abs(Y); if (d <= 3) dot(x + X, y + Y, d === 3 ? 1 : d < 1 ? 5 : X + Y < 0 ? 4 : 3); } } };
    const grow = clamp((k - 0.3) / 0.6);  // 星形的每一邊從角上長出來
    if (grow > 0 && skip > 0) for (let i = 0; i < n; i++) { const a = spin + i / n * TAU, e = a + skip / n * TAU, x0 = Math.cos(a) * (inner - 1), y0 = Math.sin(a) * (inner - 1), x1 = Math.cos(e) * (inner - 1), y1 = Math.sin(e) * (inner - 1); carved(x0, y0, x1, y1, grow, i); if (grow > 0.9) { const s = 2.5; for (let y = -s; y <= s; y++) for (let x = -s; x <= s; x++) if (Math.abs(x) + Math.abs(y) <= s) dot(x0 + x, y0 + y, Math.abs(x) + Math.abs(y) < 1.5 ? 5 : 4); } }
    for (let y = 0; y < size; y++) for (let x = 0; x < size; x++) { const X = x + 0.5 - c, Y = y + 0.5 - c, d = Math.hypot(X, Y), a = Math.atan2(Y, X), at = y * size + x, worn = C.fbm(X * 0.09 + v * 9, Y * 0.09, r, 3), lamp = (X + Y) / d < -0.5; let q = 0;
      if (d <= r && d > r - 3) q = d > r - 1 ? 1 : lamp ? 4 : 3;
      else if (d <= inner + 1.5 && d > inner - 1) q = d < inner ? 1 : 3;
      else if (d < core + 1 && d > core - 1) q = 3;
      else if (d <= core - 1) { lay[at] = 0; if (k > 0.75) q = EMBLEM[emblem](X / (core - 3), Y / (core - 3), f * 0.8); }
      else if (skip <= 0 && skip > -9 && d >= core + 2 && d < inner - 2) {  // 實心的光芒, 從中間往外長: 0 長短相間的刀形、-1 彎的火舌、-2 花瓣 (中間暗一階)
        const wave = skip === -1 ? Math.sin((d - core) * 0.2 - f / 8 * TAU) * 0.13 : 0, g = ((a - start + wave + TAU * 2) / TAU * n) % n, i = Math.floor(g), s = g - i - 0.5, long = (i & 1 ? 0.58 : 0.96) * clamp(k * 1.25) * (0.95 + 0.05 * Math.sin(f / 8 * TAU + i * 2.4)), u = (d - core - 2) / ((inner - core - 4) * long);
        if (u >= 0 && u < 1) { const half = skip === -2 ? Math.sin(Math.PI * Math.min(1, u * 0.92 + 0.08)) ** 0.8 * 0.34 : (1 - u) ** 0.85 * (i & 1 ? 0.24 : 0.36) * (core / d) ** 0.35, e = half - Math.abs(s), px = e * TAU / n * d;
          if (px > 0) q = px < 1.2 ? 1 : skip === -2 && px > 4 ? (px > 8 && worn > 0 ? 3 : 2) : px > 1.2 && u < 0.3 && Math.abs(s) < half * 0.3 ? 5 : (s < 0) === (way > 0) ? 4 : worn > 0.22 ? 2 : 3; } }
      else if (d > inner + 2 && d < r - 3) { const g = ((a - start + TAU * 2) / TAU * nr) % nr, i = Math.floor(g), u = Math.floor((g - i - 0.5) * TAU / nr * (r - 4 - 2 * Z) / Z + 2.5), w = Math.floor((r - 4 - d) / Z); if (u >= 0 && u < 5 && w >= 0 && w < 4 && glyph[i][w * 5 + u] === "1") q = (i + f * way + nr * 9) % 4 < 1 ? 5 : 3; }
      if (q && q < 5 && d > (skip > 0 ? core : inner - 2) && worn < -0.34) q = q > 2 ? 1 : 0;  // 有些地方磨掉了
      lay[at] = Math.max(lay[at], q);
      const turn = way * (a - start); const sweep = ((turn % TAU) + TAU) % TAU / TAU; if (f < IN && d > core) { const head = k * 1.15; if (sweep > head && lay[at] && d > inner - 2) lay[at] = 0; else if (sweep > head - 0.1 && lay[at] && d > inner - 2) lay[at] = 5; } }
    for (let y = 0; y < size; y++) for (let x = 0; x < size; x++) { const q = lay[y * size + x]; if (q) set(m, x, y, S[q], q === 1 ? 0.6 : q === 2 ? 0.8 : 1); else { const near = (y > 0 && lay[(y - 1) * size + x] > 1) || (x > 0 && lay[y * size + x - 1] > 1); if (near) set(m, x, y, S[0], 0.45); } }
    out.push(m); }
  return out; };
const sigils = (list, meta) => { for (const [name, pal, r, kinds] of [
  ["s_holy", ["#5a3208", "#a8661a", "#d8922a", "#ffc93a", "#ffe98a", "#fffff0"], 108, [[16, 0, "sun"], [12, -1, "compass"], [12, -2, "eye"]]],
  ["s_fire", ["#1a0830", "#4a1896", "#7a2cd8", "#a452ff", "#d8b0ff", "#ffffff"], 75, [[12, -1, "flame"], [14, 0, "flame"], [10, -1, "eye"]]],
  ["s_frost", ["#2a6cb0", "#5aa8e0", "#8cd0f8", "#b8ecff", "#e4fbff", "#ffffff"], 72, [[12, 0, "flake"], [10, -2, "flake"], [16, 0, "flake"]]],
  ["s_pool", ["#08140a", "#1f5216", "#3a8a1e", "#6cc42c", "#b4f45a", "#f4ffd0"], 72, [[5, -9, "eye"], [6, -9, "eye"], [7, -9, "eye"]]],
  ["s_plague", ["#08140a", "#1f5216", "#3a8a1e", "#6cc42c", "#b4f45a", "#f4ffd0"], 40, [[5, -9, "eye"], [6, -9, "eye"]]],
  ["s_bolt", ["#5a3208", "#b8641a", "#e8921a", "#ffb020", "#ffe27a", "#ffffff"], 46, [[16, 0, "compass"], [8, -1, "compass"]]]]) {
  meta[name] = [kinds.length, IN + 8, 15]; kinds.forEach(([n, skip, e], v) => sigil(pal, n, skip, e, r, v, v % 2 ? -1 : 1).forEach((m, f) => trim(list, name, v, f, m.px, m.w, m.h, m.w / 2, m.h / 2))); } };
// ---- 集滿放出去的那一下: 白心、本色、深色破邊三層, 每種屬性外形不同 (火舌、冰刺、毒液滴、石塊、風的彎刃、星芒), 各 4 種 (小 2、大 2) ----
const POPS = { fire: "fire", violet: "fire", blue: "fire", ice: "ice", venom: "drop", blood: "drop", earth: "rock", wind: "wind", gold: "star", storm: "star" };
const pops = (list, meta) => { let seed = 700; for (const [name, kind] of Object.entries(POPS)) { const S = ramp(ORB[name]), id = `pop_${name}`; meta[id] = [4, 6, 22]; for (let w = 0; w < 4; w++) { const Q = w > 1 ? 1.25 : 0.85, n = Math.ceil(34 * Q) * 2 + 1, c = n / 2, R = new Rng(seed++), k = { fire: 9, ice: 8, drop: 7, rock: 7, wind: 5, star: 8 }[kind] + (w & 1) * 2, spike = Array.from({ length: k }, () => R.range(0.6, 1.1)), off = R.range(0, TAU), way = R.sign();
  for (let f = 0; f < 6; f++) { const m = blank(n, n), out = [0.6, 1, 1.04, 1.08, 1.12, 1.16][f] * 22 * Q, hole = [0, 0, 0.32, 0.6, 0.8, 0.94][f];
    for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) { const X = x + 0.5 - c, Y = y + 0.5 - c, d = Math.hypot(X, Y), bend = kind === "wind" ? way * d * 0.055 : kind === "fire" ? Math.sin(d * 0.35 + f) * 0.16 : 0, g = ((Math.atan2(Y, X) + off + bend + TAU * 2) / TAU * k) % k, i = Math.floor(g), s = 1 - Math.abs(g - i - 0.5) * 2, L = out * spike[i], rough = C.fbm(X * 0.28 + w * 9, Y * 0.28, 11, 2); let e;
      if (kind === "drop" || kind === "rock") { const a = (i + 0.5) / k * TAU - off, far = L * (0.5 + 0.1 * f), r = (kind === "rock" ? 4.6 : 4.2) * Q * spike[i] * (1 - f * 0.1), dx = X - Math.cos(a) * far, dy = Y - Math.sin(a) * far, ball = kind === "rock" ? r - Math.max(Math.abs(dx) * 0.9 + Math.abs(dy) * 0.45, Math.abs(dy)) : r - Math.hypot(dx, dy), body = out * (0.5 + 0.1 * s) * (1 - hole * 0.4) + rough * 6 - d; e = Math.max(ball, d < out * hole * 0.62 ? -1 : body); }
      else { const sharp = kind === "ice" ? s ** 1.3 : kind === "star" ? s ** 2.6 : s ** 1.1; e = L * (kind === "star" ? 0.34 : 0.4) + L * (kind === "star" ? 0.66 : 0.6) * sharp + (kind === "ice" ? 0 : rough * 5) - d; if (d < out * hole * (0.35 + 0.4 * s) + rough * 6 * hole) continue; }
      if (e < 0) continue; if (f > 3 && rough > 0.62 - f * 0.1) continue;
      const heat = e / (out * 0.5) * 4.2 + (kind === "ice" && g - i > 0.5 ? -0.9 : 0) + (kind === "rock" ? (-X - Y) / out * 0.8 : 0) - f * 0.55 + 1.5 + rough * 0.8; set(m, x, y, S[e < 1.1 ? (f > 2 ? 0 : 1) : clamp(Math.round(heat), 1, 5)], f > 4 && (x + y) & 1 ? 0.5 : 1); }
    trim(list, id, w, f, m.px, n, n, n >> 1, n >> 1); } } } };
// ---- 毒池裡伸出來的手: 爛掉的綠皮、看得到骨頭, 頂開水面伸上來 (手腕邊一圈水波)、抓一抓、再沉下去。4 種: 高矮、往哪邊歪、指頭怎麼張 ----
const hands = (list, meta) => { const S = ramp(["#0b1a0c", "#1c3a18", "#345c20", "#54862a", "#7fb23a", "#b4dc62"]), B = ramp(["#5a5a3a", "#9a9a68", "#d8dca8"]), D = ramp(["#0c4c24", "#2c7624", "#4e922a", "#c8f078"]), w = 48, h = 64, ox = 24, oy = 54, fs = 22; meta.u_hands = [4, fs, 11];
  for (let v = 0; v < 4; v++) { const R = new Rng(4100 + v * 37), tall = [38, 30, 34, 25][v], lean = [7, -9, -4, 10][v], fat = [4.6, 4.2, 5, 4.4][v], turn = v & 1 ? -1 : 1, clod = Array.from({ length: 13 }, () => [R.range(-11, 11), R.range(-2, 4), R.range(1.4, 3.2), R.int(1, 3)]).sort((a, b) => a[1] - b[1]);
    for (let f = 0; f < fs; f++) { const m = blank(w, h), t = f / fs, up = f < 6 ? ease.outCubic((f + 1) / 6) * (f === 5 ? 1.06 : 1) : f > 16 ? 1 - ((f - 16) / 5.6) ** 1.6 : 1, grip = f < 6 ? 0.1 : clamp(Math.sin((f - 6) / 11 * Math.PI * 2 - 0.8) * 0.5 + 0.5), sway = Math.sin(f * 0.62 + v) * 2.6, H = tall * up, bones = [];
      const wx = lean * up + sway, wy = -H, ex = lean * 0.1 - turn * 4 * up + sway * 0.3, ey = -H * 0.5, base = (H - tall) * -0.2;
      bones.push([0, 4 + base, ex, ey, fat + 1, fat * 0.8, 0], [ex, ey, wx, wy + 5, fat * 0.85, fat * 0.62, 0], [wx, wy + 5, wx + turn * 0.6, wy - 1, fat * 0.95, fat * 1.05, 0]);
      for (let i = 0; i < 4; i++) { const a = -Math.PI / 2 + (i - 1.5) * (0.42 - grip * 0.2) + lean * 0.012, x = wx + (i - 1.5) * 2.5, y = wy - 3, l = [5, 6.4, 6, 4.6][i], x1 = x + Math.cos(a) * l, y1 = y + Math.sin(a) * l, b = a + turn * (0.25 + grip * 2.0), x2 = x1 + Math.cos(b) * l * 0.85, y2 = y1 + Math.sin(b) * l * 0.85; bones.push([x, y, x1, y1, 1.6, 1.45, 1 + i], [x1, y1, x2, y2, 1.5, 0.9, 1 + i]); }
      { const a = -Math.PI / 2 - turn * (1.15 - grip * 0.6), x = wx - turn * 3, y = wy + 1, x1 = x + Math.cos(a) * 5, y1 = y + Math.sin(a) * 5, b = a + turn * (0.5 + grip); bones.push([x, y, x1, y1, 1.8, 1.6, 6], [x1, y1, x1 + Math.cos(b) * 4, y1 + Math.sin(b) * 4, 1.6, 1, 6]); }
      const at = (X, Y) => { let best = null; for (const q of bones) { const dx = q[2] - q[0], dy = q[3] - q[1], k = clamp(((X - q[0]) * dx + (Y - q[1]) * dy) / (dx * dx + dy * dy)), px = X - q[0] - dx * k, py = Y - q[1] - dy * k, r = q[4] + (q[5] - q[4]) * k, d = Math.hypot(px, py); if (d < r) { const n = (px * -0.75 + py * -0.5) / r; if (!best || q[6] >= best.id) best = { id: q[6], n, e: r - d, k, px }; } } return best; };
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const X = x + 0.5 - ox, Y = y + 0.5 - oy; if (Y > 3 - Math.abs(X) * 0.12) continue; const q = at(X, Y); if (!q) { if ([[1, 0], [-1, 0], [0, 1], [0, -1]].some(([a, b]) => at(X + a, Y + b))) set(m, x, y, S[0], 1); continue; }
        const rot = C.fbm(X * 0.22 - lean, (Y + H) * 0.16, 40 + v, 3); let k = 2.6 + q.n * 1.9 + rot * 1.1; if (q.id === 0 && rot < -0.36 && q.e > 1.2) { set(m, x, y, B[q.n > 0.1 ? 2 : q.n > -0.3 ? 1 : 0], 1); continue; } if (q.id > 0 && q.e < 0.7 && q.n < 0) k = 1; if (q.id === 0 && Math.floor(Y + H) % 7 === 0 && q.n < 0.2) k -= 1; if (Y > -4) k -= 1; set(m, x, y, S[clamp(Math.round(k), 1, 5)], 1); }
      const wide = 8 + clamp(up) * 4 + ((f >> 2) & 1);  // 水波: 前面亮、後面暗, 斷斷續續
      for (let i = 0; i < 40; i++) { const a = i / 40 * Math.PI * 2, front = Math.sin(a) > 0; if ((i * 7 + v * 5 + (f >> 2) * 3) % 10 < (front ? 2 : 5)) continue; set(m, Math.floor(ox + Math.cos(a) * wide), Math.floor(oy + 2 + Math.sin(a) * wide * 0.34), D[front ? 3 : 0], 1); }
      if (f < 7) for (let i = 0; i < 9; i++) { const a = -Math.PI * (0.15 + 0.7 * ((i * 0.618 + v * 0.3) % 1)), l = 5 + f * (2 + (i % 3)); const X = Math.cos(a) * l, Y = Math.sin(a) * l + f * f * 0.5; if (Y < 5) { set(m, Math.floor(ox + X), Math.floor(oy + Y), D[2 + (i & 1)], 1); if (i % 3 === 0) set(m, Math.floor(ox + X) + 1, Math.floor(oy + Y), D[1], 1); } }
      if (f > 6 && f < 17 && f % 3 !== 0) { const y = wy + 8 + (f % 3) * 5; set(m, Math.floor(ox + wx * 0.8), Math.floor(oy + y), S[5], 1); set(m, Math.floor(ox + wx * 0.8), Math.floor(oy + y) + 1, S[4], 1); }
      trim(list, "u_hands", v, f, m.px, w, h, ox, oy); } } };
// ---- 集氣的光球: 由小變大 (前 6 格), 滿了一直翻滾 (後 6 格)。3 種: 漩渦、火苗邊、裂開的晶核 ----
const ORB = { fire: ["#5a1408", "#b8300e", "#ff6a1a", "#ffb03a", "#fff0a0", "#ffffff"], violet: ["#1a0830", "#4a1896", "#8a35ea", "#bd7cff", "#ecd4ff", "#ffffff"], ice: ["#123a7a", "#2a6cd0", "#4aa4f4", "#86d4ff", "#d8f6ff", "#ffffff"], gold: ["#7a3a10", "#c87a1a", "#ffb02a", "#ffd45e", "#fff2b0", "#ffffff"], storm: ["#1a1a5a", "#3a38b8", "#6a7cff", "#9cc4ff", "#e4f2ff", "#ffffff"], venom: ["#12300f", "#2c6a18", "#5aac28", "#94e044", "#dcff9a", "#ffffff"], blood: ["#2a0410", "#6a0c1c", "#b8142e", "#f03a50", "#ff9a9a", "#ffffff"], earth: ["#2c1c10", "#5a3c22", "#8a6236", "#c49052", "#ffd45e", "#fff6c0"], wind: ["#1c4a44", "#2e7c6c", "#4cb498", "#8ae0c4", "#dff5ec", "#ffffff"], blue: ["#050a24", "#17389a", "#2a63dc", "#5aa4ff", "#c8e8ff", "#ffffff"] };
const orbs = (list, meta) => { for (const [name, pal] of Object.entries(ORB)) {
  const S = ramp(pal), id = `orb_${name}`; meta[id] = [6, 12, 16];  // 後 3 種是最終形態用的大顆
  for (let w = 0; w < 6; w++) for (let f = 0; f < 12; f++) { const v = w % 3, Q = w > 2 ? 1.6 : 1, n = Q > 1 ? 43 : 27, c = n / 2, m = blank(n, n), big = f < 6 ? 0.25 + 0.75 * ((f + 1) / 6) ** 0.8 : 1 + 0.06 * Math.sin(f * 2.1), r = 7.5 * Q * big, T = f / 6 * TAU;
    for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) { const X = x + 0.5 - c, Y = y + 0.5 - c, d = Math.hypot(X, Y), a = Math.atan2(Y, X); let e, k;
      if (v === 0) { const arm = Math.cos(a * 2 - T + d * 0.75); e = r + 2.6 * Q * Math.max(0, arm) - d; k = 4.6 - d / r * 3.2 + arm * 0.9; }
      else if (v === 1) { const tongue = C.fbm(Math.cos(a) * 2 + f * 0.55, Math.sin(a) * 2 + f * 0.4, 5, 2) * 6 + Math.max(0, -Y / (d + 1)) * 2.5; e = r + tongue * Q * big - d; k = 1.3 + e * 0.62 / Q; }
      else { const g = Math.round(a / TAU * 6) / 6 * TAU, facet = Math.cos(a - g) * d, lit = Math.cos(g + 2.36 + T / 6); e = r * 0.95 - facet; k = 2.8 + lit * 1.4 + (facet < r * 0.35 ? 1.4 : 0); if (Math.abs(((a / TAU * 6 + 6.5) % 1) - 0.5) > 0.46) k = 5; }
      if (e < 0) { const h = Math.exp(e / 2.2); if (h > 0.3 && ((x + y) & 1)) set(m, x, y, S[2], h * 0.6); continue; } set(m, x, y, S[e < 1 ? 1 : clamp(Math.round(k + grain(X, Y) * 0.5), 1, 5)], 1); }
    trim(list, id, w, f, m.px, n, n, n >> 1, n >> 1); } } };

// ---- 打包: 每一格都裁掉空白再排 ----
const rows = [], frames = [], spots = [];
const trim = (list, name, v, f, px, w, h, ox, oy) => { let x0 = w, y0 = h, x1 = 0, y1 = 0; for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (px[(y * w + x) * 4 + 3] > 20) { x0 = Math.min(x0, x); x1 = Math.max(x1, x + 1); y0 = Math.min(y0, y); y1 = Math.max(y1, y + 1); } if (x1 <= x0) x0 = y0 = 0, x1 = y1 = 1; list.push({ name, v, f, px, w, x0, y0, cw: x1 - x0, ch: y1 - y0, dx: x0 - ox, dy: y0 - oy }); };
function pack(file, sheet, list, meta) {
  const W = 4096, shelves = []; let y = 0;  // 一排一排擺, 矮的塞進前面還有空位的那一排
  for (const c of [...list].sort((a, b) => b.ch - a.ch || b.cw - a.cw)) { let q = shelves.find((q) => q.x + c.cw <= W && q.h >= c.ch); if (!q) { shelves.push((q = { x: 0, y, h: c.ch })); y += c.ch + 1; } c.x = q.x; c.y = q.y; q.x += c.cw + 1; }
  const H = y, out = new Uint8ClampedArray(W * H * 4);
  for (const c of list) for (let r = 0; r < c.ch; r++) out.set(c.px.subarray(((c.y0 + r) * c.w + c.x0) * 4, ((c.y0 + r) * c.w + c.x0 + c.cw) * 4), ((c.y + r) * W + c.x) * 4);
  for (const [name, [vs, fs, fps]] of Object.entries(meta)) { rows.push(`\t"${name}": [${sheet}, ${vs}, ${fs}, ${fps}.0],`); frames.push(`\t"${name}": [${list.filter((c) => c.name === name).map((c) => [c.x, c.y, c.cw, c.ch, c.dx, c.dy].join(", ")).join(", ")}],`); }
  writeFileSync(join(HERE, file), encodePNG(W, H, out)); console.log(file, W, H, H > 4096 ? "太高!" : ""); }
// 顏色併成少一點, 檔案小很多
const fewer = (px, cutoff) => { for (let i = 3; i < px.length; i += 4) { px[i] = px[i] < cutoff ? 0 : px[i] > 244 ? 255 : (px[i] >> 4) * 17; if (!px[i]) px.fill(0, i - 3, i); else for (let c = 1; c < 4; c++) px[i - c] = Math.min(255, (px[i - c] >> 3) * 8 + (px[i - c] >> 5)); } return px; };
const small = [], smallMeta = {}, large = [], largeMeta = {}, thick = [], thickMeta = {};
{ let i = 0; for (const [name, q] of Object.entries(PIECES)) { const [w, h, ox, oy, vs, fs, fps] = q; smallMeta[name] = [vs, fs, fps]; cook(name, q, ++i, (v, f, px) => trim(small, name, v, f, fewer(px, 24), w * K, h * K, ox * K, oy * K)); }
  for (let f = 0; f < 5; f++) { const w = 9 - f, h = 3, m = blank(w, h); for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (((x + 0.5 - w / 2) / (w / 2)) ** 2 + ((y - 1) / 1.6) ** 2 < 1) set(m, x, y, C.WHITE, 1); trim(small, "shade", 0, f, m.px, w, h, w >> 1, 1); } smallMeta.shade = [1, 5, 1];  // 石塊的影子, 越高越小
  { const w = 512, h = 72, m = blank(w, h);  // 刀光攤平的樣子: 左邊刀頭、右邊刀尾, 上緣是刀刃; 遊戲裡沿著弧貼上去
    for (let x = 0; x < w; x++) { const u = x / w, wide = h * Math.min(1, Math.pow(u * 9 + 0.03, 0.55)) * Math.pow(1 - u, 0.75); for (let y = 0; y < h; y++) { const q = y / Math.max(1, wide), g = grain(x / 2, y / 2), line = C.fbm(x * 0.012, y * 0.32, 4, 3), torn = C.fbm(x * 0.035, y * 0.12, 11, 3); if (y > 1 && q > 1 + torn * 0.5) continue; if (y > 1 && u > 0.35 && line + torn * 0.4 < (u - 0.62) * 1.1 - (1 - q) * 0.25) continue;
      const k = y < 2.5 * (1 - u) + 0.6 ? 7 : 6.4 - q * 4.6 - u * 1.6 + line * 2.4 + g * 0.8; set(m, x, y, BLOOD[clamp(Math.round(k), 1, 7)], clamp((1 - u) * 1.7) * clamp(1.25 - q * 0.6)); } } trim(small, "slash", 0, 0, m.px, w, h, 0, 0); smallMeta.slash = [1, 1, 1]; }
  const crystal = [64, 88, 32, 82, 4, 17, 20, big(ICE), 0.3]; smallMeta.u_crystal = crystal.slice(4, 7); { const shard = [112, 88, 30, 80, 4, 17, 20, big(ICE, 0.62), 0.3]; smallMeta.u_shard = shard.slice(4, 7); cook("u_shard", shard, 98, (v, f, px) => trim(small, "u_shard", v, f, fewer(px, 24), 112 * K, 88 * K, 30 * K, 80 * K)); }  // 往右斜著刺出去的 (左邊的在遊戲裡翻過來)
  cook("u_crystal", crystal, 99, (v, f, px) => trim(small, "u_crystal", v, f, fewer(px, 24), 64 * K, 88 * K, 32 * K, 82 * K));
  for (const [name, u] of Object.entries(ULT)) { const [list, meta] = COARSE.includes(name) ? [thick, thickMeta] : [large, largeMeta]; meta[name] = [u[6], u[3], u[4]]; for (let v = 0; v < u[6]; v++) { const { w, h, o, out } = shot(u, v, COARSE.includes(name) ? 1 : 2); out.forEach((px, f) => trim(list, name, v, f, px, w, h, Math.round(o[0]), Math.round(o[1]))); } }
  const cloud = [240, 170, 120, 146, 1, 17, 18, nuke, 0.35]; largeMeta.u_nuke = cloud.slice(4, 7); cook("u_nuke", cloud, 77, (v, f, px) => trim(large, "u_nuke", v, f, fewer(px, 40), 240 * K, 170 * K, 120 * K, 146 * K));
  pack("atlas.png", 0, small, smallMeta); pack("ultimate.png", 1, large, largeMeta);
  sigils(thick, thickMeta); orbs(thick, thickMeta); hands(thick, thickMeta); pops(thick, thickMeta); pack("coarse.png", 3, thick, thickMeta); }
{ const list = [], meta = {};
  for (const [size, r] of [[0, 46], [1, 96], [2, 126], [3, 172]]) { const name = `crack${size}`, all = []; meta[name] = meta[name + "_soil"] = meta[name + "_lit"] = [3, GROW, 24];
    for (let v = 0; v < 3; v++) { const q = crack(new Rng(size * 100 + v * 7 + 3), r); all.push(q.spots); q.out.forEach(([m, u, g], f) => { trim(list, name, v, f, m.px, q.n, q.n, q.n / 2, q.n / 2); trim(list, name + "_soil", v, f, u.px, q.n, q.n, q.n / 2, q.n / 2); trim(list, name + "_lit", v, f, g.px, q.n, q.n, q.n / 2, q.n / 2); }); }
    spots.push(`\t"${name}": [${all.map((q) => `[${q.flat().join(", ")}]`).join(", ")}],`); }
  for (const [name, k, sizes] of [["scorch", "scorch", [26, 20, 34, 15]], ["frost", "frost", [24, 18, 30, 14]], ["wet", "wet", [30, 22, 38, 17]], ["haze", "haze", [128, 128]]]) { meta[name] = [sizes.length, 1, 1]; sizes.forEach((r, v) => { const m = patch0(k)(new Rng(900 + v * 13 + name.length), r); trim(list, name, v, 0, m.px, m.w, m.h, m.w / 2, m.h / 2); }); }
  pack("ground.png", 2, list, meta); }
writeFileSync(join(HERE, "../../../view/fx_atlas.gd"), `# assets/fx/pixelfx/bake.mjs 產生的, 不要手改。零件 -> [在哪張圖 (0 atlas、1 ultimate、2 ground、3 coarse: 畫的時候放大兩倍), 幾種長相, 幾格動畫, 一秒幾格]\nconst PIECES := {\n${rows.join("\n")}\n}\n# 每一格裁過的位置, 六個一組: 圖上 x, y, 寬, 高, 左上角離原點多遠 x, y (先排第 0 種長相的每一格, 再排第 1 種…)\nconst FRAMES := {\n${frames.join("\n")}\n}\n# 裂縫上的點 (每種長相一串 x, y, 離中心多遠): 火星、熱氣從這裡冒出來\nconst SPOTS := {\n${spots.join("\n")}\n}\n`);

function cook(name, [w, h, ox, oy, vs, fs, fps, make, light], i, give) {
  for (let v = 0; v < vs; v++) { const draw = make(new Rng(i * 1000 + v * 17 + 5), v), D = fs / fps;
    for (let f = 0; f < fs; f++) { const fr = C.createFrame(w * K, h * K, -ox * K, -oy * K), p = C.painterFor(fr).reset().place(0, 0); p.lightK = light; draw(p, f / fps, D, fr); if (!light) fr.light.fill(0);
      const px = C.composite(fr, new Uint8ClampedArray(w * h * K * K * 4), null), X = w * K, Y = h * K; let edge = 0;
      for (let r = 0; r < Y; r++) for (let c = 0; c < X; c++) if ((r === 0 || c === 0 || r === Y - 1 || c === X - 1) && px[(r * X + c) * 4 + 3] > 120) edge++;
      if (edge > 14) console.log(`碰到格子邊 ${name} 第 ${v} 種 第 ${f} 格: ${edge}`);
      give(v, f, px); } }
}
