// 用 pixelfx (https://github.com/patch-gg/pixelfx, 提交 5294518, MIT) 的畫法元件烤出特效的小零件。
// 重做: git clone 那個提交, 然後 node assets/fx/pixelfx/bake.mjs <pixelfx 資料夾>
// 產出 atlas.png (一格 1 個美術像素 = 遊戲裡 2) 和 view/fx_atlas.gd (每種零件在圖的哪裡)。同樣的程式每次烤出來都一樣。
// 每種零件: 直的是不同長相 (高矮胖瘦), 橫的是動畫。遊戲裡每次隨機挑、隨機擺 (view/fx_art.gd), 所以不會每個方位都一樣。
import { writeFileSync } from "node:fs";
import { resolve, dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
const HERE = dirname(fileURLToPath(import.meta.url)), SRC = resolve(process.argv[2] ?? ".");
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

// 一叢火: 一到三根火舌, 高矮差很多; 竄起來、燒、縮回去, 最後剩一兩顆火星
const flame = (H) => (R, v) => {
  const big = v % 4 === 0 ? R.range(24, 32) : v % 4 === 1 ? R.range(15, 21) : v % 4 === 2 ? R.range(9, 13) : R.range(5, 8);
  const n = big > 20 ? R.int(2, 3) : R.int(1, 3), lean = R.range(-4, 4);
  const tongues = Array.from({ length: n }, (_, i) => ({ x: i === 0 ? 0 : R.sign() * R.range(2.5, 6), h: big * (i === 0 ? 1 : R.range(0.35, 0.75)), w: clamp(big * R.range(0.13, 0.22), 1.4, 5.5), at: i * R.range(0, 0.06), n: R.int(0, 9999) }));
  const embers = Array.from({ length: big > 12 ? 4 : 2 }, () => ({ at: R.range(0.2, 0.55), x: R.range(-5, 5), vx: R.range(-10, 10), vy: -R.range(18, 42), life: R.range(0.25, 0.4), size: R.range(1, 2) }));
  return (p, t, D) => {
    for (const q of [...tongues].reverse()) {
      const age = t - q.at, u = age / (D * 0.82);
      if (age < 0 || u >= 1) continue;
      const h = q.h * ease.outBack(clamp((age + 0.04) / 0.13), 1.6) * (1 - Math.pow(u, 2.2)) * (0.86 + 0.18 * noise(t * 7, q.n));
      F.flameTongue(p, q.x, 0, h, q.w * (0.6 + 0.4 * (1 - u)), lean + noise(t * 3, q.n) * 3, NZ(t), q.n, H, u > 0.72 ? [[1, 1, 7], [0.6, 0.7, 6]] : u > 0.5 ? F.BACK_LAYERS : big > 20 ? F.BIG_LAYERS : F.LAYERS, 0.6, 1.5);
    }
    for (const e of embers) {
      const a = t - e.at;
      if (a > 0 && a < e.life) F.ember(p, e.x + e.vx * a, -big * 0.6 + e.vy * a, 1 - a / e.life, e.size, [H[1], H[3], H[5], H[6]], a * 40);
    }
  };
};
// 一小口往後飄的火 (拖尾)
const lick = (H) => (R) => { const s = R.range(1.4, 4.2), n = R.int(0, 999), f = R.next(), dx = R.range(-3, 3); return (p, t, D) => F.firePuff(p, dx * t * 4, -t * 14 + noise(t * 5, n), 1 - t / D, s, f, H, 0.12); };

// 一團爆炸: 白一下 -> 幾顆火球往外擠 -> 變煙。遊戲裡拿好幾團拼成一次爆炸
const blast = (H) => (R, v) => {
  const S = [15, 12, 9, 7][v % 4], balls = Array.from({ length: R.int(6, 9) }, () => ({ a: R.range(0, TAU), d: S * R.range(0.1, 0.75), s: S * R.range(0.28, 0.55), at: R.range(0, 0.1), f: R.next(), k: R.range(0.7, 1) }));
  const smokes = Array.from({ length: 4 }, () => ({ a: R.range(0, TAU), d: S * R.range(0, 0.55), s: S * R.range(0.4, 0.65), at: R.range(0.1, 0.2) }));
  const bits = Array.from({ length: 5 }, () => ({ a: R.range(0, TAU), v: R.range(60, 130), life: R.range(0.2, 0.4) }));
  return (p, t, D) => {
    for (const q of smokes) { const a = t - q.at, k = 1 - a / (D - q.at); if (a > 0 && k > 0) F.smokePuff(p, Math.cos(q.a) * q.d, Math.sin(q.a) * q.d - a * 16, k, q.s, 0, false, 0.75); }
    if (t < 0.045) { for (const q of balls) F.solid(p, Math.cos(q.a) * q.d * 0.45, Math.sin(q.a) * q.d * 0.45, q.s * 0.8 + 1, H[2]); for (const q of balls) F.solid(p, Math.cos(q.a) * q.d * 0.45, Math.sin(q.a) * q.d * 0.45, q.s * 0.8, H[v % 4 ? 1 : 0]); return; }
    for (const q of balls) {
      const a = t - q.at, life = D * 0.62 * q.k; if (a < 0 || a > life) continue;
      const r = q.d * ease.outCubic(clamp(a / 0.14));
      F.firePuff(p, Math.cos(q.a) * r, Math.sin(q.a) * r * 0.9 - a * 10, 1 - a / life, q.s, q.f, H, 0.12);
    }
    for (const b of bits) if (t < b.life) { const [x, y] = fly(0, 0, Math.cos(b.a) * b.v, Math.sin(b.a) * b.v - 30, t, 220, 2), [vx, vy] = flyV(Math.cos(b.a) * b.v, Math.sin(b.a) * b.v - 30, t, 220, 2); F.spark(p, x, y, vx, vy, 1 - t / b.life, [H[0], H[2], H[4], H[5]]); }
  };
};

// 從地上刺出來的一叢 (冰 / 石頭): 高矮、歪的方向、幾根都不同; 刺出來、停一下、碎掉
const spikes = (K, soft) => (R, v) => {
  const big = [R.range(24, 31), R.range(15, 21), R.range(9, 13), R.range(5, 8)][v % 4] * (soft ? 0.68 : 1), n = big > 14 ? R.int(2, 4) : R.int(1, 3), lean = R.range(-0.35, 0.35);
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
// 冰霧 / 塵土: 白的, 進遊戲再染色
const puff = (R, v) => { const S = [9, 7, 5, 3.5][v % 4], q = Array.from({ length: R.int(2, 5) }, () => ({ x: R.range(-S, S) * 0.7, y: R.range(-S, S) * 0.4, s: S * R.range(0.4, 0.75), vx: R.range(-8, 8), vy: -R.range(3, 14), at: R.range(0, 0.08) }));
  return (p, t, D) => { for (const a of q) { const k = 1 - (t - a.at) / (D - a.at); if (t >= a.at) { const r = a.s * (0.6 + 0.6 * (1 - k)); F.soft(p, a.x + a.vx * t, a.y + a.vy * t, r, WHITE[4], 0.6 * Math.min(1, k * 1.5)); F.soft(p, a.x + a.vx * t - r * 0.25, a.y + a.vy * t - r * 0.3, r * 0.6, WHITE[6], 0.5 * Math.min(1, k * 1.5)); } } }; };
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
// 閃一下的星芒 (白的)
const star = (R, v) => { const S = [6, 4, 3, 2][v % 4], at = R.range(0, 0.1), tw = R.range(0.8, 1.2); return (p, t, D) => { const u = (t - at) / (D - at); if (u < 0) return; const r = S * Math.sin(Math.PI * Math.pow(u, 0.8)) * tw; for (const [x, y] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) for (let i = 1; i <= r; i++) p.dot(x * i, y * i, WHITE[i > r * 0.6 ? 5 : 7], i > r * 0.7 ? 0.7 : 1); if (r > 3) for (const [x, y] of [[1, 1], [-1, 1], [1, -1], [-1, -1]]) p.px(x, y, WHITE[6]); if (r > 0.3) p.px(0, 0, WHITE[7]); }; };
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
  blast: [48, 52, 24, 32, 8, 12, 20, blast(FIRE), 0.35], blast_blue: [48, 52, 24, 32, 8, 12, 20, blast(BLUE), 0.35], blast_pink: [48, 52, 24, 32, 8, 12, 20, blast(PINK), 0.35],
  ice: [36, 42, 18, 36, 12, 14, 20, spikes(ICE), 0.3], rock: [36, 42, 18, 36, 12, 12, 22, spikes(ROCK, true), 0],
  puff: [32, 30, 16, 18, 8, 10, 16, puff, 0], stone: [14, 14, 7, 7, 8, 8, 16, rock, 0],
  hit: [32, 32, 16, 16, 12, 5, 24, hit(GOLDV), 0.4], hit_ice: [32, 32, 16, 16, 8, 5, 24, hit(ICE), 0.4],
  zap: [40, 40, 20, 20, 8, 6, 20, zap(VOLT), 0.5], zap_gold: [40, 40, 20, 20, 8, 6, 20, zap(GOLDV), 0.5],
  beam: [24, 84, 12, 80, 8, 12, 20, beam, 0], star: [15, 15, 7, 7, 8, 8, 16, star, 0], plus: [14, 26, 7, 21, 8, 10, 16, plus, 0],
  acid: [48, 36, 24, 28, 8, 10, 18, splash(ACID), 0], pink: [48, 36, 24, 28, 8, 10, 18, splash(PINKA), 0], blood: [44, 36, 22, 28, 8, 8, 20, splash(BLOOD), 0],
  bubble: [18, 26, 9, 20, 8, 10, 12, bubble, 0], vapour: [32, 40, 16, 30, 8, 12, 9, vapour, 0], blob: [14, 14, 7, 7, 4, 6, 12, blob, 0], leaf: [8, 8, 4, 4, 8, 8, 14, leaf, 0],
  wind: [104, 108, 52, 96, 2, 12, 15, wind(62), 0], wind_big: [112, 142, 56, 130, 2, 12, 15, wind(90), 0],
};

const W = 1536; let x = 0, y = 0, shelf = 0; const spots = {};
for (const [name, [w, h, , , vs, fs]] of Object.entries(PIECES).sort((a, b) => b[1][1] * b[1][4] - a[1][1] * a[1][4])) { const bw = w * fs, bh = h * vs; if (x + bw > W) { x = 0; y += shelf; shelf = 0; } spots[name] = [x, y]; x += bw; shelf = Math.max(shelf, bh); }
const H = y + shelf, out = new Uint8ClampedArray(W * H * 4);
let i = 0; const rows = [];
for (const [name, [w, h, ox, oy, vs, fs, fps, make, light]] of Object.entries(PIECES)) {
  const [X, Y] = spots[name]; i++;
  for (let v = 0; v < vs; v++) { const draw = make(new Rng(i * 1000 + v * 17 + 5), v), D = fs / fps;
    for (let f = 0; f < fs; f++) { const fr = C.createFrame(w, h, -ox, -oy), p = C.painterFor(fr).reset().place(0, 0); p.lightK = light; draw(p, f / fps, D, fr); if (!light) fr.light.fill(0);
      const px = C.composite(fr, new Uint8ClampedArray(w * h * 4), null); let edge = 0;
      for (let r = 0; r < h; r++) for (let c = 0; c < w; c++) { const s = (r * w + c) * 4; if (px[s + 3] < 20) px.fill(0, s, s + 4); if ((r === 0 || c === 0 || r === h - 1 || c === w - 1) && px[s + 3] > 120) edge++; }
      if (edge > 3) console.log(`碰到格子邊 ${name} 第 ${v} 種 第 ${f} 格: ${edge}`);
      for (let r = 0; r < h; r++) out.set(px.subarray(r * w * 4, (r + 1) * w * 4), ((Y + v * h + r) * W + X + f * w) * 4); } }
  rows.push(`\t"${name}": [${X}, ${Y}, ${w}, ${h}, ${ox}, ${oy}, ${vs}, ${fs}, ${fps}.0],`);
}
writeFileSync(join(HERE, "atlas.png"), encodePNG(W, H, out));
writeFileSync(join(HERE, "../../../view/fx_atlas.gd"), `# assets/fx/pixelfx/bake.mjs 產生的, 不要手改。零件 -> [圖上 x, y, 格寬, 格高, 原點 x, y, 幾種長相, 幾格動畫, 一秒幾格]\nconst PIECES := {\n${rows.join("\n")}\n}\n`);
console.log(W, H);
