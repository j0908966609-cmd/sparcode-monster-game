# 用 32x32 地板 + 轉好的物件拼一張示範地圖。前後關係: 依腳底 y 由上往下畫 (腳底越下面越前面)
import random
from PIL import Image
import numpy as np
from scipy import ndimage
random.seed(7)
T=32
grid=[l[5:] for l in open('source/grid.txt',encoding='utf-8').read().splitlines() if len(l)>5 and l[:5].strip().isdigit()]
W,H=48,32
def cell(px,py):
    x,y=int(px//T),int(py//T)
    return grid[y][x] if 0<=x<W and 0<=y<H else '.'
RETRO=('rocks_small','log_fallen','grass_tuft','reeds','lilypad')   # ../retro_test: PixelLab / Retro Diffusion 生的小物件 (凱昀 12/11 留下的)
img=lambda n:Image.open('../retro_test/'+n+'.png') if n in RETRO else Image.open('../ruins_2026-12-11/'+n+'.png') if n.startswith('ruin_') else Image.open('../floor_2026-12-11/tiles/'+n+'.png') if n.startswith('floor_') else Image.open(n+'.png')
# 比房子大太多的東西縮小 (凱昀 12/11: 碎瓶罐、倒塌的柱子太大)。縮完顏色用原圖自己的色, 邊緣不半透明, 保持像素風
# 統一大小 (凱昀 12/11: 草叢、推車、桶子太大, 全部對齊)。比例尺: 廢墟房子約 120 像素寬 = 6 公尺, 所以 1 公尺約 20 像素。
# 數字是目標寬度 (像素); 只縮不放大。樹和廢墟維持原大。
SIZE={'grass_xs':16,'grass_s':24,'grass_low':28,'grass_flower':24,'grass_big':40,'grass_patch':48,'grass_tall':40,'grass_weeds':44,'grass_tuft':16,
      'daisies':26,'poppies':26,'lavender':24,'buttercups':26,'wildflowers':28,'clover':30,
      'bush_round':40,'bush_big':46,'bush_leafy':34,'bush_wide':48,'bush_berry':32,
      'stones_s':22,'stones_m':28,'mossy_rock':32,'rocks_small':22,'amphora':18,'pillar_broken':22,'reeds':22,'lilypad':18,
      'barrels':26,'crates':28,'cart_broken':56,'well':34,'signpost':20,'fence_broken':48,'ore_node':32,'stump':20,'log_fallen':44,
      'mushrooms':12,'herb':12,'campfire_lit':26,'campfire_out':26,'brazier':20,'candles':14,'oil_lamp':14,'lantern_post':22,'torch_stand':10,
      'beast_bones':110,'camp_abandoned':64,'shrine':30,'statue_broken':26,'graves':50,'scarecrow':34,
      'woodpile':38,'stone_node':34,'crystal_node':26,'haystack':40,'berry_basket':14,'gold_node':30,
      'corrupt_tree':60,'corrupt_crystal':28,'corrupt_pool':44,'corrupt_rock':36,'corrupt_bush':30,'corrupt_totem':18}
def load(n):
    return blend_in(n,_load(n))
def blend_in(n,im):  # 讓物件融進場景 (凱昀 12/11: 很多物件很突兀、邊緣太銳利)
    a=np.asarray(im).astype(float); al=a[...,3]>0
    r,g,b=a[...,0],a[...,1],a[...,2]
    edge=al&~ndimage.binary_erosion(al)
    pink=edge&(r-g>12)&(b-g>12); a[pink,3]=0; al=a[...,3]>0      # 洋紅底沒去乾淨的粉紅邊
    if n=='camp_abandoned':                                        # 帳篷裡面是空的 (露出草地): 補成帳篷內的暗色
        hole=ndimage.binary_fill_holes(ndimage.binary_closing(al,iterations=6))&~al; a[hole,:3]=[46,38,30]; a[hole,3]=255; al=a[...,3]>0
    if not n.startswith(('ruin_','floor_')):
        a[al,:3]=a[al,:3]*0.88+np.array([86,100,60])*0.12          # 顏色往場景的綠褐色靠一點
    edge=al&~ndimage.binary_erosion(al); a[edge,3]=165            # 最外一圈外框半透明, 和地面混一點
    return Image.fromarray(a.clip(0,255).astype(np.uint8),'RGBA')
def _load(n):
    im=img(n).convert('RGBA'); im=im.crop(im.getbbox())
    if n not in SIZE or SIZE[n]>=im.width: return im
    k=SIZE[n]/im.width; w,h=max(1,round(im.width*k)),max(1,round(im.height*k))
    sm=im.resize((w,h),Image.BOX); pal=im.convert('RGB').quantize(32)
    rgb=sm.convert('RGB').quantize(palette=pal,dither=Image.Dither.NONE).convert('RGB')
    al=sm.split()[3].point(lambda v:255 if v>110 else 0)
    rgb.putalpha(al); return rgb
S={}
def spr(n):
    if n not in S: S[n]=load(n)
    return S[n]
placed=[]   # (name, foot_x, foot_y, flat)
houses=[]   # 房子畫出來的範圍, 樹和草叢的腳不能落在裡面
def rect(n,fx,fy,pad=0):
    s=spr(n); return (fx-s.width/2-pad, fy-s.height-pad, fx+s.width/2+pad, fy+pad)
def inside(px,py,r): return r[0]<=px<=r[2] and r[1]<=py<=r[3]
def ok_ground(n,fx,fy,allowed,margin=8):
    s=spr(n)
    for dx in (-s.width/2+margin,0,s.width/2-margin):
        if cell(fx+dx,fy-2) not in allowed: return False
    return True
def free(fx,fy,mind,kinds=None):
    for n,x,y,flat in placed:
        if flat: continue
        if kinds and not any(n.startswith(k) for k in kinds): continue
        if (x-fx)**2+(y-fy)**2<mind*mind: return False
    return True
def over_water(n,fx,fy):  # 圖往上長會蓋到水 (例如湖岸下緣的高草看起來像長在湖裡)
    s=spr(n); return any(cell(fx+dx,fy-s.height*k) in 't' for dx in (-s.width/2+4,0,s.width/2-4) for k in (0.3,0.7))
def add(n,fx,fy,flat=False):
    if not flat and not n.startswith('ruin_') and over_water(n,fx,fy): return
    placed.append((n,fx,fy,flat))
# 1. 廢墟村落: 路南邊, 石板地上和旁邊
for n,cx,cy in [('ruin_chapel',9.5,23.6),('ruin_hut',18.5,27.0),('ruin_gatehouse',43.0,26.6)]:   # 房子少一點 (凱昀 12/11)
    fx,fy=cx*T,cy*T; add(n,fx,fy); houses.append(rect(n,fx,fy,6))
def in_house(fx,fy): return any(inside(fx,fy,r) for r in houses)
def in_tree(fx,fy):  # 草、花、石頭的腳不能落在樹畫出來的範圍裡, 不然會像長在樹冠上
    return any(n.startswith(('tree','bush')) and inside(fx,fy,rect(n,x,y,4)) for n,x,y,f in placed)
# 2. 森林: 森林地上密集的樹, 邊緣零星
trees=['tree_m','tree_l','tree_m','tree_tall','tree_s','tree_pine','tree_pine']
for _ in range(4000):
    fx,fy=random.uniform(0,W*T),random.uniform(0,H*T)
    c=cell(fx,fy-4)
    if c=='f': p=0.8; mind=60
    elif c=='m' and any(cell(fx+dx*T,fy+dy*T)=='f' for dx in (-2,0,2) for dy in (-2,0,2)): p=0.18; mind=70
    elif c=='m': p=0.006; mind=110
    else: continue
    if random.random()>p: continue
    n=random.choice(trees)
    if in_house(fx,fy) or not ok_ground(n,fx,fy,'fm',14): continue
    if any(cell(fx+dx,fy) in 'tp' for dx in (-20,20)): continue
    if not free(fx,fy,mind,['tree']): continue
    if not free(fx,fy,34): continue
    add(n,fx,fy)
# 3. 灌木: 林邊和廢墟旁
for _ in range(1500):
    fx,fy=random.uniform(0,W*T),random.uniform(0,H*T)
    c=cell(fx,fy-4)
    near_f=any(cell(fx+dx*T,fy+dy*T)=='f' for dx in (-2,0,2) for dy in (-2,0,2))
    near_h=any(inside(fx,fy,(r[0]-50,r[1]-20,r[2]+50,r[3]+40)) for r in houses)
    if c not in 'fm' or not (near_f or near_h or random.random()<0.05) or random.random()<0.8: continue
    n=random.choice(['bush_leafy','bush_round','bush_wide','bush_big','bush_berry'])   # Retro Diffusion 的圓灌木太亮、太突兀, 不放
    if in_house(fx,fy) or not ok_ground(n,fx,fy,'fm',10) or not free(fx,fy,38): continue
    add(n,fx,fy)
# 4. 石頭和廢墟雜物
for _ in range(600):
    fx,fy=random.uniform(0,W*T),random.uniform(0,H*T); c=cell(fx,fy-4)
    near_h=any(inside(fx,fy,(r[0]-60,r[1],r[2]+60,r[3]+50)) for r in houses)
    near_p=any(cell(fx,fy+dy*T)=='p' for dy in (-1,1))
    if c not in 'mo' or not (near_h or near_p or random.random()<0.03) or random.random()<0.8: continue
    n=random.choice(['stones_s','stones_m','mossy_rock','rocks_small']+(['pillar_broken','amphora','stones_m'] if near_h else []))
    if in_house(fx,fy) or in_tree(fx,fy) or not ok_ground(n,fx,fy,'mo',6) or not free(fx,fy,60,['stones','mossy','pillar','amphora']) or not free(fx,fy,30): continue
    add(n,fx,fy)
# 4b. 第二批物件 (gemini_village / nature / misc, 12/11): 指定位置附近找空地放
def put(n,cx,cy,r=2.0,allowed='mo',mind=40):
    for i in range(900):
        r_=r*(1+i//150)   # 找不到就慢慢擴大範圍
        fx,fy=(cx+random.uniform(-r_,r_))*T,(cy+random.uniform(-r_,r_))*T
        if cell(fx,fy-4) in allowed and not in_house(fx,fy) and not in_tree(fx,fy) and ok_ground(n,fx,fy,allowed,6) and free(fx,fy,mind):
            if over_water(n,fx,fy) or any(cell(fx+dx,fy) in 'tp' for dx in (-spr(n).width/2,spr(n).width/2)): continue
            add(n,fx,fy); return
    print('put: no spot for',n,cx,cy)
for n,cx,cy in [('well',24.0,26.0),('cart_broken',13.0,22.5),('signpost',26.0,22.0),('barrels',21.0,28.5),
                ('ore_node',38.0,12.0),('tree_dead',20.0,9.0),('stump',8.0,12.0),('log_fallen',15.0,13.0),
                ('graves',5.0,27.5),('statue_broken',14.0,25.5),('woodpile',21.5,25.0),('haystack',33.0,27.0),('scarecrow',35.5,25.5),
                ('shrine',31.0,17.0),('camp_abandoned',6.0,10.5),('beast_bones',18.0,15.5),('stone_node',41.0,9.0),('crystal_node',45.5,13.0),
                ('corrupt_tree',42.5,19.5),('corrupt_rock',45.0,21.0),('corrupt_crystal',40.0,21.5),('corrupt_bush',44.0,23.0)]: put(n,cx,cy)
TREES_AT=[(x,y) for n,x,y,f in placed if n.startswith('tree')]
for _ in range(2000):   # 樹腳邊的蘑菇、草藥 (在樹冠範圍外)
    fx,fy=random.uniform(0,W*T),random.uniform(0,H*T)
    if cell(fx,fy-3) not in 'mf' or not any((x-fx)**2+(y-fy)**2<75**2 for x,y in TREES_AT) or random.random()<0.5: continue
    n=random.choice(['mushrooms','mushrooms','herb'])
    if not in_house(fx,fy) and not in_tree(fx,fy) and ok_ground(n,fx,fy,'mf',4) and free(fx,fy,220,['mushrooms','herb']) and free(fx,fy,26): add(n,fx,fy)
for _ in range(1500):  # 水邊的蘆葦; 水上的睡蓮 (平的)
    fx,fy=random.uniform(0,W*T),random.uniform(0,H*T)
    on_w=all(cell(fx+dx*T,fy+dy*T)=='t' for dx in (-0.6,0,0.6) for dy in (-0.5,0,0.5))
    if on_w and random.random()<0.15 and free(fx,fy,160,['lilypad']): placed.append(('lilypad',fx,fy,True)); continue
    if cell(fx,fy-3)=='m' and any(cell(fx+dx*T,fy+dy*T)=='t' for dx in (-1,0,1) for dy in (-1,0,1)) and random.random()<0.08:
        if free(fx,fy,50,['reeds']) and free(fx,fy,24) and not in_tree(fx,fy): add('reeds',fx,fy)
# 廢墟腳下和旁邊的石板地 (../floor_2026-12-11, 平的, 先畫)
for n,cx,cy in [('floor_square',9.5,24.4),('floor_cracked',7.2,25.2),('floor_broken',18.6,27.7),
                ('floor_rubble',43.0,27.4),('floor_steps',45.6,28.3)]: add(n,cx*T,cy*T,True)
# 5. 草叢: 不要太密 (凱昀 12/11: 東西太雜)。草地上到處都有, 林邊、水邊、廢墟旁更密
grass=['grass_xs','grass_s','grass_low','grass_xs','grass_s','grass_tuft']  # 小草 (不含帶花的)
big_grass=['grass_big','grass_patch','grass_tall','grass_weeds']  # 大草叢: 少量
flowers=['daisies','poppies','lavender','buttercups','wildflowers','clover']
for _ in range(30000):
    fx,fy=random.uniform(0,W*T),random.uniform(0,H*T); c=cell(fx,fy-3)
    if c not in 'mfo': continue
    near_w=any(cell(fx+dx*T,fy+dy*T)=='t' for dx in (-1,0,1) for dy in (-1,0,1))
    near_f=any(cell(fx+dx*T,fy+dy*T)=='f' for dx in (-1,0,1) for dy in (-1,0,1))
    near_h=any(inside(fx,fy,(r[0]-40,r[1]+r[3]-r[1],r[2]+40,r[3]+40)) or inside(fx,fy,(r[0]-40,r[1],r[2]+40,r[3])) for r in houses)
    dens=0.025 if c=='m' else (0.02 if c=='f' else 0.015)
    if near_w or near_f or near_h: dens*=2
    if random.random()>dens: continue
    if random.random()<0.12: n=random.choice(big_grass)
    elif near_w: n=random.choice(['grass_s','grass_xs','grass_flower'])
    elif c=='o' or near_h: n=random.choice(['grass_s','grass_xs','grass_xs','clover'])
    elif random.random()<0.02:
        n=random.choice(flowers)
    else: n=random.choice(grass)
    if in_house(fx,fy) or in_tree(fx,fy) or not ok_ground(n,fx,fy,'mfo',4): continue
    if any(cell(fx+dx,fy-2) in 'tp' for dx in (-spr(n).width/2,spr(n).width/2)): continue
    if not free(fx,fy,30): continue
    add(n,fx,fy, n in ('grass_low','grass_patch','clover'))
# 花叢成片: 幾個草原上的小花圃
for cx,cy in [(6,7),(36,21)]:  # 只留兩片花圃
    k=random.choice(flowers[:5])
    for _ in range(7):
        fx,fy=(cx+random.uniform(-1.6,1.6))*T,(cy+random.uniform(-1.2,1.2))*T
        if cell(fx,fy-3)=='m' and not in_house(fx,fy) and not in_tree(fx,fy) and free(fx,fy,20): add(k,fx,fy)
# 大一點的物件腳邊補 1~3 叢小草, 底部才不會像貼在地上 (凱昀 12/11: 物件沒融入場景)
for n,fx,fy,flat in list(placed):
    if flat or n.startswith(('grass','tree','bush','daisies','poppies','lavender','buttercups','wildflowers','clover','mushrooms','herb','reeds','lilypad')): continue
    w=spr(n).width
    if w<24: continue
    for k in range(random.randint(1,3)):
        gx=fx+random.uniform(-0.5,0.5)*w; gy=fy+random.uniform(1,4)
        if cell(gx,gy-2) in 'mfo' and not any(cell(gx+dx,gy) in 'tp' for dx in (-8,8)): add(random.choice(['grass_xs','grass_s','grass_tuft']),gx,gy)
# 光源 (../props_2026-12-11/source/gemini_lights.jpg 轉的): (名稱, 格 x, 格 y, 光的半徑, 光從圖上多高發出 0~1)
LIGHTS=[('campfire_lit',17.2,29.3,170,0.35),('brazier',41.0,27.4,150,0.8),('torch_stand',7.6,24.9,110,0.9),
        ('lantern_post',24.6,21.4,100,0.55)]
FIRES=[(cx*T,cy*T) for n,cx,cy,r,h in LIGHTS if n in ('campfire_lit','brazier')]   # 大的火: 夜晚的影子和受光邊看它們
for n,cx,cy,r,h in LIGHTS+[('campfire_out',35.0,22.4,0,0)]:
    fx,fy=cx*T,cy*T; rc_=rect(n,fx,fy,6)
    placed[:]=[p for p in placed if p[3] or not inside(p[1],p[2],rc_)]   # 先清掉擋在那裡的草和灌木
    add(n,fx,fy)
# 光影 (只改示範圖的畫法, 遊戲裡的打光在 view/)
import numpy as np
from PIL import ImageFilter
SUN_DX,SUN_DY=0.55,0.28        # 太陽在左上後方: 每高 1 像素, 影子往右 0.55、往下 0.28
def band(m,steps=4): return np.ceil(np.clip(m,0,1)*steps-0.15).clip(0,steps)/steps  # 分成幾階, 像素風不要平滑漸層
SMALL=('grass','mushrooms','herb','lilypad','rocks_small','daisies','poppies','buttercups','wildflowers','clover','lavender','campfire','candles','oil_lamp')
def cast_dir(fx,fy,mode):  # 回傳 (每高 1 像素往 x、y 投多少, 濃淡); 夜晚只有營火附近有影子, 往火的反方向
    if mode=='day': return SUN_DX,SUN_DY,0.85
    fx_,fy_=min(FIRES,key=lambda f:(f[0]-fx)**2+(f[1]-fy)**2); d=np.hypot(fx-fx_,fy-fy_)
    if d>230 or d<8: return None
    ux,uy=(fx-fx_)/d,(fy-fy_)/d; L=0.9
    dy=uy*L*0.5; dy=np.sign(dy or 1)*max(abs(dy),0.15)
    return ux*L,dy,0.9*(1-d/230)**0.6
# 矮的、鋪在地上的物件: 圖的高度大多是「往後延伸的地面」不是真的高, 影子長度要乘這個比例 (凱昀 12/11: 帳篷的影子怪)
LOW={'camp_abandoned':0.3,'beast_bones':0.3,'graves':0.45,'cart_broken':0.45,'fence_broken':0.6,'woodpile':0.55,'log_fallen':0.25,
     'stump':0.5,'stone_node':0.55,'gold_node':0.55,'ore_node':0.55,'corrupt_pool':0,'corrupt_rock':0.6,'haystack':0.75,'barrels':0.7,'crates':0.7,
     'mossy_rock':0.5,'stones_m':0.4,'stones_s':0.4,'pillar_broken':0.3,'amphora':0.4}
def shadow_mask(Wd,Hd,mode):
    m=np.zeros((Hd,Wd)); yy,xx=np.mgrid[0:Hd,0:Wd]
    for n,fx,fy,flat in placed:
        sp=spr(n); a=np.asarray(sp.split()[3]).astype(float)/255
        h,w=a.shape
        if flat or h<22 or n.startswith(SMALL): continue
        c=cast_dir(fx,fy,mode)
        if c and n in LOW: c=(c[0]*LOW[n],c[1]*LOW[n],c[2])
        if c and n in LOW and LOW[n]==0: c=None
        if c:  # 投影: 圖上第 y 列的高度 h-y, 投到 (x+DX*高, 腳底+DY*高)
            DX,DY,k=c
            u0,u1=int(min(0,DX*h))-1,int(w+max(0,DX*h))+1; v0,v1=int(min(0,DY*h))-1,int(max(0,DY*h))+1   # v 從腳底算
            sh=Image.fromarray((a*255).astype(np.uint8)).transform((u1-u0,v1-v0),Image.AFFINE,
                (1,-DX/DY,u0-DX*v0/DY, 0,-1/DY,h-v0/DY),resample=Image.BILINEAR)
            sh=np.asarray(sh).astype(float)/255*k
            ox,oy=int(fx-w/2)+u0,int(fy)+v0
            x0,y0=max(ox,0),max(oy,0); x1,y1=min(ox+u1-u0,Wd),min(oy+v1-v0,Hd)
            if x1>x0 and y1>y0: m[y0:y1,x0:x1]=np.maximum(m[y0:y1,x0:x1],sh[y0-oy:y1-oy,x0-ox:x1-ox])
        # 接地陰影: 腳下的扁橢圓, 寬度看底部 25% 的實心寬度 (白天、夜晚都有)
        cols=np.where(a[int(h*0.75):].max(0)>0.5)[0]; bw=max(10,(cols[-1]-cols[0]) if len(cols) else w*0.5)
        cx=fx+(cols[0]+cols[-1])/2-w/2 if len(cols) else fx
        e=((xx-cx)/(bw*0.62))**2+((yy-fy+1)/(bw*0.2+2))**2
        m=np.maximum(m,np.clip(1.15-e,0,1)*(1 if mode=='day' else 0.7)*(0.45 if n in LOW else 1))   # 矮的東西接地陰影淡一點
    m=np.asarray(Image.fromarray((m*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(2.2))).astype(float)/255
    return band(m)
RIM={}
def rim(n,ox,oy,col,k):  # 物件受光邊: 朝光那一側的外緣 1~2 像素提亮, 背光那側外緣壓暗 (像素風的邊光)
    key=(n,ox,oy,col,round(k,2))
    if key not in RIM:
        a=np.asarray(spr(n)).astype(float); op=a[...,3]>40
        def edge(dx,dy):  # 往 (dx,dy) 方向的鄰居是透明的像素
            nb=np.zeros_like(op); h,w=op.shape
            nb[max(dy,0):h+min(dy,0),max(dx,0):w+min(dx,0)]=op[max(-dy,0):h+min(-dy,0),max(-dx,0):w+min(-dx,0)]
            return op&~nb
        e1=edge(ox,oy); e2=edge(2*ox,2*oy)&~e1; dark=edge(-ox,-oy)&~e1
        out=a.copy()
        for e,f in ((e1,k),(e2,k*0.45)): out[e,:3]=out[e,:3]*(1-f)+np.array(col)*f
        out[dark,:3]*=1-k*0.6
        RIM[key]=Image.fromarray(out.astype(np.uint8),'RGBA')
    return RIM[key]
def noise(w,h,cells,seed):  # 平滑雜訊 0~1
    r=np.random.default_rng(seed).random((cells[1],cells[0]))
    return np.asarray(Image.fromarray((r*255).astype(np.uint8)).resize((w,h),Image.BICUBIC)).astype(float)/255
def draw(mode):
    ground=Image.open('source/terrain.png').convert('RGBA')
    for n,fx,fy,flat in placed:
        if flat: s_=spr(n); ground.alpha_composite(s_,(int(fx-s_.width/2),int(fy-s_.height)))
    g=np.asarray(ground).astype(float); Hg,Wg=g.shape[:2]
    rgb=g[...,:3]; r_,g_,b_=rgb[...,0],rgb[...,1],rgb[...,2]
    water=(b_>r_+30)&(b_>g_-5)
    yy,xx=np.mgrid[0:Hg,0:Wg]
    forest=np.vectorize(lambda x,y: cell(x,y)=='f')(xx[::8,::8]*1.0,yy[::8,::8]*1.0).repeat(8,0).repeat(8,1)[:Hg,:Wg]
    forest=np.asarray(Image.fromarray((forest*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(24))).astype(float)/255
    rng=np.random.default_rng(9)
    if mode=='day':
        rgb*=(1-0.16*forest)[...,None]                                   # 林下比較暗
        fleck=band(np.clip((noise(Wg,Hg,(Wg//14,Hg//14),4)-0.70)/0.12,0,1),2)*forest   # 林下光斑: 葉縫透下來的陽光
        rgb[:]=rgb*(1+0.38*fleck[...,None])+np.array([40,30,0])*fleck[...,None]
        sp=water&(rng.random((Hg,Wg))<0.006)&(noise(Wg,Hg,(Wg//40,Hg//40),6)>0.5)    # 水面亮點 (橫向 3 像素)
        for dx in (0,1,2): rgb[np.roll(sp,dx,1)&water]=rgb[np.roll(sp,dx,1)&water]*0.3+np.array([235,248,255])*0.7
    else:
        sp=water&(rng.random((Hg,Wg))<0.004)                             # 水面月光碎點
        for dx in (0,1): rgb[np.roll(sp,dx,1)&water]=rgb[np.roll(sp,dx,1)&water]*0.4+np.array([200,220,255])*0.6
    m=SHADOW[mode][...,None]*0.55
    rgb[:]=rgb*(1-m)+np.array([30,38,72])*m          # 影子偏冷藍, 不是純黑
    img=Image.fromarray(np.clip(g,0,255).astype(np.uint8),'RGBA')
    for n,fx,fy,flat in sorted(placed,key=lambda p:(p[2],p[1])):
        if flat: continue
        s_=spr(n)
        if s_.height>=22 and not n.startswith(SMALL):   # 草和花不描邊, 不然像框了一圈
            if mode=='day': s_=rim(n,-1,-1,(255,244,200),0.30)          # 太陽在左上
            else:
                fx_,fy_=min(FIRES,key=lambda f:(f[0]-fx)**2+(f[1]-fy)**2); d=np.hypot(fx_-fx,fy_-fy)
                if d<230:                                                 # 營火附近: 朝火那側被照亮
                    ox,oy=int(np.sign(round((fx_-fx)/max(d,1)*1.4))),int(np.sign(round((fy_-fy+s_.height/2)/max(d,1)*1.4)))
                    if ox or oy: s_=rim(n,ox,oy,(255,170,70),0.55*(1-d/230)**0.7)
                else: s_=rim(n,0,-1,(150,175,255),0.18)                   # 其他: 月光從上面
        img.alpha_composite(s_,(int(fx-s_.width/2),int(fy-s_.height)))
    return np.asarray(img.convert('RGB')).astype(float)
from scipy import ndimage
def water_info(a):  # 畫好的圖上還看得到水的地方 (被樹、橋擋住的不算), 和離岸距離
    r,g,b=a[...,0],a[...,1],a[...,2]
    W=(b>r+30)&(b>g-5); W=ndimage.binary_opening(W,iterations=1)
    return W,ndimage.distance_transform_edt(W),ndimage.distance_transform_edt(~W)
def caustic(Wd,Hd,seed,cells=16,thr=0.80):  # 水紋: 兩層雜訊等高線交織成的細網, 分 3 階
    n1=noise(Wd,Hd,(Wd//cells,Hd//cells),seed); n2=noise(Wd,Hd,(Wd//(cells+7),Hd//(cells+7)),seed+1)
    r1=1-np.abs(n1-0.5)*2; r2=1-np.abs(n2-0.5)*2
    return band(np.clip((np.maximum(r1,r2)-thr)/(1-thr),0,1),3)
def bloom(a,thr,k,col=None):  # 泛光: 亮的地方往外暈開 (分 4 階, 保持像素風)
    br=np.clip(a.max(2)-thr,0,255)/(255-thr)
    out=np.zeros_like(a)
    for sg,w in ((3,0.6),(10,0.4)):
        b_=ndimage.gaussian_filter(br,sg); b_=band(np.clip(b_*2.2,0,1),4)
        src=ndimage.gaussian_filter(a*(br>0)[...,None],(sg,sg,0))/np.maximum(ndimage.gaussian_filter((br>0).astype(float),sg),1e-3)[...,None]
        out+=b_[...,None]*(src if col is None else np.array(col))*w
    return a+out*k
def grade_day(a):
    Hd,Wd=a.shape[:2]; yy,xx=np.mgrid[0:Hd,0:Wd]
    cloud=band(np.clip((noise(Wd,Hd,(7,5),21)-0.58)/0.14,0,1),3)           # 雲影: 大片、淡、分 3 階
    a=a*(1-0.20*cloud[...,None])+np.array([30,40,80])*0.20*cloud[...,None]
    t=(xx*0.8-yy*0.6)/Wd                                                  # 光束: 從左上斜下來的幾道暖光
    rays=np.clip(np.sin(t*38+noise(Wd,Hd,(4,3),22)*3)*1.4-0.6,0,1)*np.clip(1.1-(xx/Wd*0.7+yy/Hd*0.9),0,1)
    a=a+band(rays,3)[...,None]*np.array([11,8,2])   # 光束淡一點 (凱昀 12/11: 太明顯)
    W,din,dout=water_info(a)                                              # 水: 水面光紋、岸邊白浪、岸上濕痕
    # 水紋用原圖水面本身的橫向波紋 (凱昀 12/11 選的這版); 白天波紋亮處是太陽的反光
    lum0=a.mean(2); hp=lum0-ndimage.uniform_filter1d(lum0,7,axis=0)
    glint=band(np.clip((hp-2)/8,0,1),3)*W*(din>1.5)
    a=a*(1-glint[...,None]*0.55)+glint[...,None]*np.array([255,248,220])*0.55
    foam=W&(din<=1.5); a[foam]=a[foam]*0.55+np.array([215,235,235])*0.45
    wet=(~W)&(dout<=3); a[wet]*=0.82
    a=bloom(a,225,0.35)                                                   # 水面亮點、高光微微暈開
    lum=a.mean(2,keepdims=True)/255
    a=a*(1+0.10*(lum-0.45)[...,:]*np.array([1.2,1.0,0.6]))           # 亮的地方偏暖、暗的地方偏冷
    a=lum*255+(a-lum*255)*1.12                                           # 飽和度 +12%
    sun=1.06-0.10*band((xx/Wd)*0.6+(yy/Hd)*0.4,5)                        # 左上的陽光 (分 5 階)
    vig=1-0.22*band(np.clip(((xx/Wd-0.5)**2+(yy/Hd-0.5)**2)*2.6-0.25,0,1),5)   # 暗角
    a=a*(sun*vig)[...,None]
    a=a*(1-0.25*(1-vig))[...,None]+np.array([20,28,60])*0.25*(1-vig)[...,None]
    return a
def grade_night(a):
    Hd,Wd=a.shape[:2]; yy,xx=np.mgrid[0:Hd,0:Wd]
    W,din,dout=water_info(a)
    light=np.zeros((Hd,Wd,3))+np.array([0.24,0.29,0.50])                 # 月光: 很暗的藍
    light[W]=[0.26,0.33,0.52]                                           # 水面: 和地面一樣的月光, 稍微偏藍, 不發光
    lights=[(cx*T+(6 if n=='lantern_post' else 0),cy*T-spr(n).height*h,r,(1.25,0.78,0.42) if n!='lantern_post' else (1.15,0.85,0.5)) for n,cx,cy,r,h in LIGHTS]
    rnd=random.Random(5); flies=[]
    while len(flies)<30:                                                 # 螢火蟲: 河邊和林邊
        fx,fy=rnd.uniform(0,Wd),rnd.uniform(0,Hd)
        if any(cell(fx+dx*T,fy+dy*T) in 'tf' for dx in (-1,1) for dy in (-1,1)) and cell(fx,fy) not in 't': flies.append((fx,fy))
    lights+=[(fx,fy,26,(0.55,0.75,0.25)) for fx,fy in flies]
    for lx,ly,r,c in lights:
        d=np.hypot(xx-lx,(yy-ly)*1.15)/r
        f=np.clip(1-d,0,1)**1.8
        light+=band(f,10)[...,None]*np.array(c)   # 分 10 階 (像素風)
    for lx,ly,r,c in lights[:len(LIGHTS)]:                               # 火光倒映在水面: 拉長的直條光, 只在水上
        d=np.hypot((xx-lx)/0.35,(yy-ly-60)/1.3)/r
        a_=band(np.clip(1-d,0,1)**1.5,5)*(W&(np.abs(yy-ly)<r*1.4))
        a_*=(0.6+0.4*(noise(Wd,Hd,(Wd//6,Hd//2),7)>0.5))                  # 倒影被水波切成一段一段
        light+=a_[...,None]*np.array(c)*0.9
    a=a*light
    # 晚上的水不發光 (凱昀 12/11): 只看得到原圖的橫向波紋被月光照到的淡淡亮線, 離岸越遠越深
    lum0=BASE_N.mean(2); hp=lum0-ndimage.uniform_filter1d(lum0,7,axis=0)
    wave=band(np.clip((hp-2)/8,0,1),3)*W
    depth=band(np.clip(din/18,0,1),3)
    a[W]=a[W]*(1-0.22*depth[W,None])
    a+=wave[...,None]*np.array([22,30,40])
    for fx,fy in flies:                                                  # 螢火蟲本體: 2 像素亮點
        x,y=int(fx),int(fy); a[y:y+2,x:x+2]=[235,255,150]
    glow=np.zeros((Hd,Wd,3))                                             # 火光的柔光 (疊加)
    for lx,ly,r,c in lights[:len(LIGHTS)]:
        d=np.hypot(xx-lx,(yy-ly)*1.15)/60; glow+=band(np.clip(1-d,0,1)**2,4)[...,None]*np.array([90,48,14])
    a=a+glow
    a=bloom(a,215,0.45)                                                   # 泛光: 火、燈、磷光往外暈
    for n,cx,cy,r,hh in LIGHTS:                                          # 火焰、燈本身最後蓋回去 (不受月光影響, 也不被泛光糊掉)
        fx,fy=cx*T,cy*T; s_=np.asarray(spr(n)).astype(float); h,w=s_.shape[:2]; x0,y0=int(fx-w/2),int(fy-h)
        hot=(s_[...,0]>190)&(s_[...,0]-s_[...,2]>60)&(s_[...,3]>0); a[y0:y0+h,x0:x0+w][hot]=s_[...,:3][hot]
    vig=1-0.45*band(np.clip(((xx/Wd-0.5)**2+(yy/Hd-0.5)**2)*2.6-0.2,0,1),5)
    return a*vig[...,None]
TW,TH=Image.open('source/terrain.png').size
SHADOW={k:shadow_mask(TW,TH,k) for k in ('day','night')}
Wd,Hd=1520,1024
# 全圖減成固定色數試過: 營火、廢墟的顏色會跑掉, 所以不減色; 改成每一層光影都分階 (沒有平滑漸層), 像素風靠這個
def pixel(a): return Image.fromarray(np.clip(a,0,255).astype(np.uint8))
pixel(grade_day(draw('day')[:Hd,:Wd])).save('village_map.png')   # 和之前的示範圖一樣大
BASE_N=draw('night')[:Hd,:Wd]
pixel(grade_night(BASE_N)).save('village_map_night.png')
from collections import Counter
print(len(placed),Counter(n.split('_')[0] for n,*_ in placed))
# 自我檢查: 沒有樹的腳落在房子畫出來的範圍裡
assert not any(n.startswith(('tree','bush')) and in_house(x,y) for n,x,y,f in placed)
