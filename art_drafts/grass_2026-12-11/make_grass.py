# Gemini 草地 12 格 -> 能任意拼接的草地圖塊 (96x96 = 3x3 個 32 格)
# 也產生三組共用的東西: tiles/G_hi.png (無縫基準草地, 288x288) 和 palette.png (共用調色盤)
# 河流 (../river_2026-12-11) 和路 (../road_2026-12-11) 的沒路口邊都融進同一張 G, 所以三組能接在一起
import json
from PIL import Image
import numpy as np
HI=288; D=48; F=3; OUT=HI//F
im=Image.open('source/gemini_grass.jpg').convert('RGB')
xs=[(6,333),(340,668),(676,1003),(1010,1338)]; ys=[(6,250),(256,500),(506,750)]
cut=lambda j,i: np.asarray(im.crop((xs[i][0]+4,ys[j][0]+4,xs[i][1]-4,ys[j][1]-4)).resize((HI,HI),Image.LANCZOS)).astype(float)
# 名稱、出現權重 (一般草最多; 小路那格看起來像岔路, 不用)
NAMES=[('plain',6),('sticks',1),('flowers',1),('dirt_spots',1),('leaves',1),('stones',1),('tall',3),('mossy_roots',0.5),
       ('gravel_patch',0.3),('vines',2),('footpath',0),('sticks_flowers',1)]
raw={NAMES[j*4+i][0]:cut(j,i) for j in range(3) for i in range(4)}
# 無縫基準草地: 一般草那格和自己錯開半格的版本混合, 邊緣用錯開版 (邊緣在錯開版裡是原圖中間, 繞回去是連續的)
A=raw['plain']; B=np.roll(A,(HI//2,HI//2),(0,1))
t=np.abs(np.arange(HI)-(HI-1)/2)/((HI-1)/2)          # 中間 0, 邊 1
w=np.clip(1-np.maximum.outer(t,t)*1.4,0,1); w=(w*w*(3-2*w))[...,None]
G=A*w+B*(1-w)
G=G.mean((0,1))+(G-G.mean((0,1)))*0.6  # 對比降低, 重複的紋路比較不明顯 (變化交給貼片)
ramp=np.clip(1-np.arange(D)/D,0,1); ramp=ramp*ramp*(3-2*ramp)
def to_G(a):  # 四邊都融進 G -> 任兩塊、和河流/路沒路口的邊都接得起來
    a=a.copy()
    a[:D]=a[:D]*(1-ramp[:,None,None])+G[:D]*ramp[:,None,None]
    a[HI-D:]=a[HI-D:]*(1-ramp[::-1,None,None])+G[HI-D:]*ramp[::-1,None,None]
    a[:,:D]=a[:,:D]*(1-ramp[None,:,None])+G[:,:D]*ramp[None,:,None]
    a[:,HI-D:]=a[:,HI-D:]*(1-ramp[None,::-1,None])+G[:,HI-D:]*ramp[None,::-1,None]
    return a
import os; os.makedirs('tiles',exist_ok=True)
Image.fromarray(np.clip(G,0,255).astype(np.uint8)).save('tiles/G_hi.png')
# 共用調色盤: 三張 Gemini 原圖一起取 64 色
srcs=[Image.open(p).convert('RGB').resize((448,252),Image.BOX) for p in ('source/gemini_grass.jpg','../river_2026-12-11/source/gemini_river.png','../road_2026-12-11/source/gemini_road.jpg')]
m=Image.new('RGB',(448,252*3))
for k,s in enumerate(srcs): m.paste(s,(0,252*k))
pal=m.quantize(64,method=Image.Quantize.MEDIANCUT); pal.save('palette.png')
small=lambda a: Image.fromarray(np.clip(a,0,255).astype(np.uint8)).resize((OUT,OUT),Image.BOX).quantize(palette=pal,dither=Image.Dither.NONE).convert('RGB')
# 變化款做成「貼片」: 邊緣不規則、抖動透明 (像素風只有全透明/不透明), 隨機位置疊在 G 上, 不對齊格子 -> 看不出格線
rng=np.random.default_rng(5)
def blob_alpha(seed):
    r=np.random.default_rng(seed); yy,xx=np.mgrid[0:OUT,0:OUT]; c=(OUT-1)/2
    ang=np.arctan2(yy-c,xx-c); k=r.uniform(0,6.28,4)
    rad=0.40+0.06*np.sin(3*ang+k[0])+0.04*np.sin(5*ang+k[1])+0.03*np.sin(2*ang+k[2])   # 不規則的邊
    d=np.hypot(yy-c,xx-c)/OUT
    soft=np.clip((rad-d)/0.12,0,1)                       # 邊緣 0~1
    return (soft>r.random((OUT,OUT))).astype(np.uint8)*255  # 隨機抖動成全透明/不透明
weights={}
for k,(n,wgt) in enumerate(NAMES):
    if wgt==0: continue
    for suf,arr in (('',raw[n]),('_h',raw[n][:,::-1])):
        rgb=np.asarray(small(arr)); al=blob_alpha(k*2+len(suf))
        Image.fromarray(np.dstack([rgb,al]),'RGBA').save(f'tiles/patch_{n}{suf}.png'); weights[f'patch_{n}{suf}']=wgt
small(G).save('tiles/grass_base.png')
# 32x32 版: 基準草地切成 3x3 塊, 地圖第 (x, y) 格放 grass32_r{y%3}c{x%3} 就和 96 的版本一模一樣、無縫
gb=Image.open('tiles/grass_base.png')
for r in range(3):
    for c in range(3): gb.crop((c*32,r*32,c*32+32,r*32+32)).save(f'tiles/grass32_r{r}c{c}.png')
json.dump(weights,open('tiles/weights.json','w'),indent=1)
# 示範: 基準草地鋪滿, 再隨機疊貼片 (平均每塊 1.3 片)
import random
rnd=random.Random(1); names=list(weights); ws=[weights[n] for n in names]
W,H=16*OUT,10*OUT; demo=Image.new('RGBA',(W,H)); base=Image.open('tiles/grass_base.png').convert('RGBA')
for y in range(0,H,OUT):
    for x in range(0,W,OUT): demo.paste(base,(x,y))
for _ in range(int(16*10*1.3)):
    n=rnd.choices(names,ws)[0]; demo.alpha_composite(Image.open(f'tiles/{n}.png'),(rnd.randrange(-OUT//2,W-OUT//2),rnd.randrange(-OUT//2,H-OUT//2)))
demo.convert('RGB').save('grass_demo.png'); print(len(weights),'patches')
