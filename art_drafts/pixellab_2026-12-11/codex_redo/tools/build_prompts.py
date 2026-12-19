"""把 codex_native_2026-12-11/manifest.json 的 209 條提示詞統一成 PixelLab 用的提示詞。

舊提示詞的主體描述（畫什麼）保留，鏡頭、風格、背景、圖集格式這些套話拿掉，
改用 PixelLab實測計畫 §0 的風格字串，並修掉三個矛盾：
1. 地面：標頭 32×32、內文要 128×32 四格 → 統一生 128×32 四格圖集，再切成 4 張 32×32。
2. 舊 44 條寫白底 → 全部透明（地面圖塊除外，地面完全不透明）。
3. 人物「俯視 3/4」又「朝右」→ 統一成「從上方 3/4 俯視、身體朝右」。

輸出 plan.json（每項的工具、尺寸、提示詞、預估額度）和 prompts.md。
在 repo 根目錄執行：python3 art_drafts/pixellab_2026-12-11/codex_redo/tools/build_prompts.py
"""
import json
import math
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
OUT = HERE.parent
SRC = HERE.parents[2] / 'codex_native_2026-12-11' / 'manifest.json'

# PixelLab實測計畫 §0 的風格字串（逐字）
STYLE = ('top-down view with slight front angle (top and front faces visible), detailed pixel art, '
         'rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, '
         'clear light and shadow with light coming from the top-left, warm saturated colors, '
         'dark (not pure black) outline, transparent background, no ground shadow')
# 地面圖塊：不透明、無外框、要能拼接，所以拿掉 §0 的 outline / transparent 兩句
GROUND_STYLE = ('seen from straight above, detailed pixel art, rich material detail, '
                'clear light and shadow with light coming from the top-left, warm saturated colors, '
                'no outline, fully opaque, seamless tileable texture with no border')
CAMERA_CHAR = 'seen from above in 3/4 top-down view, body turned to face right (east)'
CAMERA_OBJ = 'seen from above in 3/4 top-down view, front face toward the bottom of the image'
TIDE = 'creature of the dark tide: black and dark purple body with sickly teal glow'

# 舊提示詞裡要拿掉的套話（只拿鏡頭、風格、背景、圖集格式，不動主體描述）
DROP = [
    r'High top-down 3/4 view, camera looking down at about 45 degrees(, the top[^.:]*)?[.:]',
    r'(the body faces right|it moves to the right|it faces right)\.',
    r'Dark fantasy[^.]*\.',
    r'Muted earthy[^.]*\.',
    r'Single isolated[^.]*\.',
    r'Nothing else in the image[^.]*\.',
    r'Sprite sheet:[^.]*\.',
    r'Each frame is exactly[^.]*\.',
    r'No side walls visible\.',
    r'The tile must repeat[^.]*\.',
    r'Make 4 variants in one row \(128×32\)[^.]*\.',
    r'Tiny 16×16 game pickup,[^.]*\.',
    r'Game inventory icon,[^.]*\.',
    r',? ?a creature of the dark tide(: [^.]*)?',
    r'transparent background',
    r'plain white background',
]


def subject(prompt: str) -> str:
    s = prompt
    for pat in DROP:
        s = re.sub(pat, '', s)
    s = re.sub(r'^(Character|Monster|Boss monster) sprite of ', '', s.strip())
    s = re.sub(r'\s+', ' ', s).strip(' ,.')
    return s


def kind_of(item) -> str:
    f = item['filename']
    if f.startswith('hero_'):
        return 'hero'
    if f.startswith('npc_'):
        return 'npc'
    if f.startswith('enemy_'):
        return 'enemy'
    if f.startswith('boss_'):
        return 'boss'
    if f.startswith('town_'):
        return 'town'
    if f.startswith('ground_'):
        return 'ground'
    if f in ('road_dirt.png', 'river_v.png'):
        return 'ground_strip'
    if f.startswith('icon_') or f.startswith('pickup_') or f.startswith('orb_') or f == 'berry_basket.png':
        return 'icon'
    if f.startswith('fx_'):
        return 'fx'
    if f.startswith('tower_'):
        return 'tower'
    return 'object'


def frame_size(item):
    m = re.search(r'每格 (\d+)×(\d+)', item['description'])
    if m:
        return int(m.group(1)), int(m.group(2))
    return item['width'], item['height']


def anim_cost(w, h, frames):
    return max(1, math.ceil(w * h * frames / 65536))


def plan(item):
    k = kind_of(item)
    subj = subject(item['prompt'])
    w, h = frame_size(item)
    p = {'filename': item['filename'], 'name': item['description'], 'kind': k,
         'out_size': [item['width'], item['height']], 'frame_size': [w, h]}
    pix_tool = 'create_image_pixen' if w * h < 1024 else 'create_image_pixflux'
    if k in ('hero', 'npc', 'enemy', 'boss'):
        extra = f', {TIDE}' if k in ('enemy', 'boss') else ''
        p['prompt'] = f'{subj}{extra}, {CAMERA_CHAR}, {STYLE}'
        frames = 4
        steps = [
            {'tool': 'create_image_pixflux', 'what': '第 1 格：站姿／移動起始', 'size': [w, h], 'cost': 1},
            {'tool': 'animate_image', 'what': f'{frames} 格移動動畫（走路／爬行）', 'frames': frames,
             'cost': anim_cost(w, h, frames)},
        ]
        if k == 'hero':
            steps.append({'tool': 'create_image_pixflux', 'what': '倒地那格（以站姿做 img2img）',
                          'size': [w, h], 'cost': 1})
            p['layout'] = '6 格橫排：站著、走路 4 格、倒地'
        else:
            p['layout'] = '4 格橫排移動'
        p['steps'] = steps
    elif k == 'town':
        p['prompt'] = f'{subj}, {CAMERA_OBJ}, {STYLE}'
        p['layout'] = '3 格橫排：等級 1、2、3；等級 2、3 以等級 1 做 img2img，外觀才會連貫'
        p['steps'] = [{'tool': 'create_image_pixflux', 'what': f'等級 {i}', 'size': [w, h], 'cost': 1}
                      for i in (1, 2, 3)]
    elif k == 'ground':
        p['prompt'] = (f'{subj}. Four different variants of the same ground tile side by side, '
                       f'each 32x32 and tiling with the others, {GROUND_STYLE}')
        p['layout'] = '一次生 128×32 四格，再切成 4 張 32×32；接縫不合時用 pixelart_workbench（免費）修'
        p['out_size'] = [128, 32]
        p['steps'] = [{'tool': 'create_image_pixflux', 'what': '128×32 四格', 'size': [128, 32],
                       'cost': 1, 'no_background': False}]
    elif k == 'ground_strip':
        p['prompt'] = f'{subj}, {GROUND_STYLE}'
        p['steps'] = [{'tool': 'create_image_pixflux', 'what': '整張', 'size': [w, h], 'cost': 1,
                       'no_background': False}]
    else:
        lead = {'icon': 'game item icon, the item lies diagonally, chunky readable shape',
                'fx': 'game weapon projectile or effect sprite, pointing to the right',
                'tower': 'small defense tower standing on a wooden wagon deck, its base at the bottom center',
                }.get(k, '')
        p['prompt'] = ', '.join(x for x in (subj, lead, CAMERA_OBJ, STYLE) if x)
        p['steps'] = [{'tool': pix_tool, 'what': '整張', 'size': [w, h], 'cost': 1}]
    p['cost'] = sum(s['cost'] for s in p['steps'])
    return p


def main():
    items = json.loads(SRC.read_text())['assets']
    plans = [plan(i) for i in items]
    total = sum(p['cost'] for p in plans)
    (OUT / 'plan.json').write_text(json.dumps({'style': STYLE, 'ground_style': GROUND_STYLE,
                                               'count': len(plans), 'estimated_generations': total,
                                               'items': plans}, ensure_ascii=False, indent=1))
    lines = ['# PixelLab 提示詞（重生 codex_native_2026-12-11 的 209 項）', '',
             '由 `tools/build_prompts.py` 從 `../../codex_native_2026-12-11/manifest.json` 產生，不要手改；',
             '要改規則就改程式再跑一次。原本的 `codex_native_2026-12-11/prompts.md` 不動（它的檢查程式會讀它）。', '',
             '## 共同規則（修掉舊提示詞的三個矛盾）', '',
             '- 風格：`docs/評估/PixelLab實測計畫.md` §0 的字串，原樣接在每條後面：', '',
             f'  ```\n  {STYLE}\n  ```', '',
             '- 鏡頭：全部「從上方 3/4 俯視」。人物、怪、頭目再加「身體朝右」（遊戲往左走時翻轉）。',
             '- 背景：全部透明（舊 44 條寫的白底一律改透明）。只有地面圖塊不透明、無外框。',
             '- 地面：舊標頭寫 32×32、內文要 128×32 四格 → 一次生 128×32 四格，再切成 4 張 32×32。',
             '- 動畫：先生第 1 格，再用 `animate_image` 生 4 格移動；英雄多一張倒地（以站姿做 img2img）。',
             '  王城建築 3 個等級：等級 2、3 用等級 1 做 img2img，外觀才連貫。',
             '- 光從左上、不畫地面陰影（陰影由遊戲畫）。提示詞不寫任何其他遊戲名稱，不拿其他遊戲的圖當參考。',
             '- 戰車 Lv1～5 和拉車動物不在這份裡（已另外生成／還沒定案）。', '',
             f'## 預估額度：{total} 次（不含重生）', '']
    by = {}
    for p in plans:
        by.setdefault(p['kind'], []).append(p)
    for k, ps in by.items():
        lines.append(f'- {k}：{len(ps)} 項，{sum(p["cost"] for p in ps)} 次')
    lines.append('')
    for k, ps in by.items():
        lines += [f'## {k}', '']
        for p in ps:
            lines.append(f'### {p["filename"]}｜{p["name"]}｜{p["cost"]} 次')
            if p.get('layout'):
                lines.append(f'- 排法：{p["layout"]}')
            lines += ['```', p['prompt'], '```', '']
    (OUT / 'prompts.md').write_text('\n'.join(lines))
    print(total, {k: (len(ps), sum(p['cost'] for p in ps)) for k, ps in by.items()})


if __name__ == '__main__':
    main()
