"""坐在巨獸背上的人 (npc_sit.png): 上半身用同一個人站著那張圖的第一格, 下半身改成坐在木箱上、小腿垂下來。
輸出六格左右排, 每格 32×48, 順序照 WHO (view/sprites.gd 的 SITTING 一樣)。要 Pillow、numpy
用法: python make_sit.py
"""
import os
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
WHO = {'trapper': (5, 13), 'villager': (5, 13), 'wanderer': (5, 13), 'soldier': (5, 13), 'veteran': (5, 13), 'herbalist': (5, 13)}  # 腰的左緣在第幾格、上半身留幾列
LEGS = {'trapper': ('5c4a2c', '7a6238'), 'villager': ('54402a', '755c39'), 'wanderer': ('5a4a30', '8a7240'), 'soldier': ('4d4230', '7d6a3e'), 'veteran': ('4a3c2a', '78602f'), 'herbalist': ('5a3a34', '85584a')}
LINE, BOOT, SHINE = '1f1f2b', '38302e', '5a4a40'
WOOD = ['4a3322', '6b4a2e', '8a6239']
DOWN = 4  # 坐下後上半身低幾格


def rgb(h):
    return [int(h[i:i + 2], 16) for i in (0, 2, 4)] + [255]


def seat(name):
    hip, keep = WHO[name]
    im = Image.open(HERE + '../coarse/v2_npc_%s.png' % name).convert('RGBA').crop((0, 0, 32, 48))
    a = np.asarray(im.resize((16, 24), Image.NEAREST))
    out = np.zeros_like(a)
    dark, lit = LEGS[name]

    def box(x, y, w, h, c):
        out[y:y + h, x:x + w] = rgb(c)
    box(hip - 2, 19, 7, 5, '3b291d')  # 木箱
    box(hip - 1, 19, 5, 4, WOOD[1])
    box(hip - 1, 19, 5, 1, WOOD[2])
    box(hip - 1, 21, 5, 1, WOOD[0])
    torso = a[:keep].copy()
    where = torso[..., 3] > 0
    out[DOWN:DOWN + keep][where] = torso[where]
    box(hip - 1, 17, 8, 2, dark)  # 大腿往前
    box(hip, 17, 7, 1, lit)
    box(hip + 6, 18, 2, 4, dark)  # 小腿垂下
    box(hip + 6, 18, 1, 3, lit)
    box(hip + 4, 19, 1, 1, LINE)
    box(hip + 6, 22, 4, 2, BOOT)
    box(hip + 6, 22, 2, 1, SHINE)
    return Image.fromarray(out, 'RGBA').resize((32, 48), Image.NEAREST)


sheet = Image.new('RGBA', (32 * len(WHO), 48))
for i, name in enumerate(WHO):
    sheet.paste(seat(name), (32 * i, 0))
sheet.save(HERE + 'npc_sit.png')
