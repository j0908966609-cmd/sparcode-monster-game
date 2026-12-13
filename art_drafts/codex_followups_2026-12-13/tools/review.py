"""Build labelled pixel previews, worker GIFs and existing-tower comparisons."""
import argparse
import importlib.util
import json
import math
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from check import ROOT, REPO, sha, validate

PLAN = json.loads((ROOT / 'plan.json').read_text())
OUT = ROOT / 'preview'
FONT = REPO / 'assets/fonts/cubic_11/Cubic_11.ttf'
BG = (28, 26, 34, 255)
INK = (236, 220, 185)
DIM = (166, 158, 148)
spec = importlib.util.spec_from_file_location('coarse_preview', REPO / 'assets/coarse/make_coarse.py')
coarse = importlib.util.module_from_spec(spec)
spec.loader.exec_module(coarse)

def font(size=16):
    return ImageFont.truetype(str(FONT), size)

def label(im, xy, text, size=16, color=INK):
    ImageDraw.Draw(im).text(xy, text, fill=color, font=font(size))

def pixels(row):
    path = ROOT / row['pack'] / 'pixel' / (row['id'] + '.png')
    return Image.open(path).convert('RGBA') if path.exists() else None

def checker(im, box):
    draw = ImageDraw.Draw(im)
    x, y, w, h = box
    for yy in range(y, y+h, 8):
        for xx in range(x, x+w, 8):
            color = (45, 42, 50) if ((xx-x)//8 + (yy-y)//8) % 2 else (39, 37, 44)
            draw.rectangle((xx, yy, min(x+w-1, xx+7), min(y+h-1, yy+7)), fill=color)

def put(im, sprite, box, scale=None):
    x, y, w, h = box
    checker(im, box)
    if sprite is None:
        label(im, (x+8, y+8), '生成中', color=DIM)
        return
    factor = scale or max(1, min(w // sprite.width, h // sprite.height))
    sprite = sprite.resize((sprite.width*factor, sprite.height*factor), Image.Resampling.NEAREST)
    im.alpha_composite(sprite, (x+(w-sprite.width)//2, y+(h-sprite.height)//2))

def contact(rows, title, filename, cols=4, tw=204, th=194):
    im = Image.new('RGBA', (cols*tw+24, math.ceil(len(rows)/cols)*th+76), BG)
    label(im, (16, 12), title, 24)
    label(im, (16, 44), '原生像素以整數最近鄰放大 · 棋盤表示透明', 14, DIM)
    for i, row in enumerate(rows):
        x, y = 12+(i%cols)*tw, 76+(i//cols)*th
        put(im, pixels(row), (x+4, y+4, tw-12, th-62))
        caption = {'shot_poison':'毒霧塔・毒雲', 'shot_heal':'修補塔・回血',
            'enemy_acid':'吐酸者／女王・酸液', 'enemy_rock':'攻城蟲・石頭'}.get(row['id'], row['label'].split('（')[0])
        label(im, (x+4, y+th-54), caption, 18)
        label(im, (x+4, y+th-31), row['id'], 13, DIM)
        label(im, (x+4, y+th-15), f"{row['width']}×{row['height']}", 12, DIM)
    im.convert('RGB').save(OUT / filename)

def totems(game_style=False):
    kinds = ['arrow', 'cannon', 'frost', 'lightning', 'poison', 'repair']
    names = ['鷹／箭塔', '野豬／砲塔', '貓頭鷹／冰霜塔', '鹿／雷塔', '蟾蜍／毒霧塔', '龜／修補塔']
    im = Image.new('RGBA', (800, 1228), BG)
    label(im, (16, 12), '圖騰與既有塔比較' + (' · 遊戲粗像素預覽' if game_style else ' · 原轉換像素'), 24)
    label(im, (16, 46), '獨立候選稿，尚未替換遊戲；普通／進化同一列比較', 15, DIM)
    for i, text in enumerate(['現有普通', '現有進化', '圖騰普通', '圖騰進化']):
        label(im, (146+i*160, 80), text, 18)
    for y, (kind, name) in enumerate(zip(kinds, names)):
        top = 112+y*184
        label(im, (10, top+64), name, 14)
        for col, (candidate, evo) in enumerate([(False, False), (False, True), (True, False), (True, True)]):
            key = 'tower_' + kind + ('_evo' if evo else '')
            path = ROOT / 'totem/pixel' / (key+'.png') if candidate else REPO / 'assets/v2' / (key+'.png')
            if not candidate and game_style:
                path = REPO / 'assets/coarse' / ('v2_'+key+'.png')
            sprite = Image.open(path).convert('RGBA') if path.exists() else None
            if sprite is not None and candidate and game_style:
                sprite = Image.fromarray(coarse.rim(coarse.coarse(np.asarray(sprite))))
            put(im, sprite, (136+col*160, top, 148, 158), 3)
    im.convert('RGB').save(OUT / ('totem_coarse_comparison.png' if game_style else 'totem_comparison.png'))

def workers(rows):
    im = Image.new('RGBA', (704, 1328), BG)
    label(im, (16, 12), '工人 · 四格走路原生像素', 24)
    label(im, (16, 46), '朝右，4 格 × 32×48；全圖最近鄰放大 4 倍', 16, DIM)
    animation = []
    for pose in range(4):
        frame = Image.new('RGBA', (704, 246), BG)
        label(frame, (12, 10), '工人走路預覽 · 四格循環', 20)
        animation.append(frame)
    for i, row in enumerate(rows):
        sprite = pixels(row)
        top = 88+i*244
        label(im, (16, top), row['label'], 20)
        put(im, sprite, (48, top+32, 608, 192), 4)
        if sprite is None:
            continue
        poses = [sprite.crop((j*32, 0, (j+1)*32, 48)) for j in range(4)]
        gifs = []
        for j, pose in enumerate(poses):
            individual = Image.new('RGBA', (160, 220), BG)
            label(individual, (12, 8), row['label'], 18)
            put(individual, pose, (16, 44, 128, 168), 3)
            gifs.append(individual.convert('RGB'))
            label(animation[j], (18+i*138, 50), row['label'], 18)
            put(animation[j], pose, (12+i*138, 86, 128, 152), 3)
        gifs[0].save(OUT/(row['id']+'.gif'), save_all=True, append_images=gifs[1:], duration=150, loop=0, disposal=2)
    im.convert('RGB').save(OUT/'workers_sheet.png')
    animation = [frame.convert('RGB') for frame in animation]
    animation[0].save(OUT/'workers.gif', save_all=True, append_images=animation[1:], duration=150, loop=0, disposal=2)

def build(partial=False):
    # Completeness is enforced below after creating the manifest on the first run.
    done, frames, colors = validate(partial=True)
    if not partial and done != 44:
        raise ValueError(f'Cannot finalize previews: only {done}/44 assets')
    OUT.mkdir(exist_ok=True)
    extra = [r for r in PLAN if r['pack'] == 'extra']
    contact(extra[:19], '補充圖示 · 被動、局外強化與工事', 'icons.png')
    contact(extra[24:], '塔與怪物投射物 · 原生尺寸各自轉換', 'projectiles.png', th=174)
    contact([r for r in PLAN if r['pack']=='totem'], '圖騰候選 · 普通與進化', 'totems.png', cols=6, tw=154, th=224)
    totems()
    totems(game_style=True)
    workers(extra[19:24])
    if not partial:
        records = [json.loads((ROOT/r['pack']/'provenance'/(r['id']+'.json')).read_text()) for r in PLAN]
        manifest = {'date':'2026-12-13', 'assets':done, 'frames':frames, 'colors':colors,
            'converter':'art_drafts/codex_convert.py', 'converter_sha256':sha(ROOT.parent/'codex_convert.py'),
            'runtime_replacement':False, 'totem_status':'independent candidates; decision pending',
            'items':[{'pack':r['pack'], 'id':r['id'], 'raw_sha256':r['raw_sha256'], 'pixel_sha256':r['pixel_sha256']} for r in records]}
        (ROOT/'manifest.json').write_text(json.dumps(manifest, ensure_ascii=False, indent=2)+'\n')
        validate()
    print(f'Built labelled previews and worker animations ({done}/44 assets, {frames}/59 frames)')

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--partial', action='store_true')
    build(parser.parse_args().partial)
