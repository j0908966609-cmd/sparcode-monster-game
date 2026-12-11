# 示範地圖的地板: 換成 Gemini 那三組 (草地 ../grass_2026-12-11、河 ../river_2026-12-11、路 ../road_2026-12-11)
# 輸出 source/terrain.png (地板圖) 和 source/grid.txt (每個 32 格是什麼地形, compose.py 用來決定東西放哪)
import json, random
from PIL import Image
B=96; BW,BH=16,11; C=B//32                    # 一塊 96 = 3x3 個 32 格
rnd=random.Random(11)
GR='../grass_2026-12-11/tiles/'
def kit(d):
    conns=json.load(open(d+'tiles/connections.json')); return {n:(Image.open(d+'tiles/'+n+'.png'),c) for n,c in conns.items() if c}
RIV,ROAD=kit('../river_2026-12-11/'),kit('../road_2026-12-11/')
# 河: 從上面流進來, 往右流出去; 路: 從左到右給戰車走 (塊座標)
river=[(1,0),(1,1),(1,2),(2,2),(3,2),(4,2),(5,2),(5,3),(6,3),(7,3),(8,3),(9,3),(10,3),(11,3),(12,3),(13,3),(14,3),(15,3)]
# 路從左邊進來, 往北穿過河 (過河的地方自動放橋), 從上面出去 (凱昀 12/11: 戰車要過河就要有橋)
road=[(0,5),(1,5),(2,5),(3,5),(4,5),(4,6),(5,6),(6,6),(7,6),(8,6),(8,5),(9,5),(9,4),(9,3),(9,2),(9,1),(9,0)]
def conns_of(path,first,last):
    out={}
    for k,(x,y) in enumerate(path):
        s=set()
        for nb in ([path[k-1]] if k else [])+([path[k+1]] if k+1<len(path) else []):
            dx,dy=nb[0]-x,nb[1]-y; s.add({(0,-1):'N',(1,0):'E',(0,1):'S',(-1,0):'W'}[(dx,dy)])
        if k==0: s.add(first)
        if k==len(path)-1: s.add(last)
        out[(x,y)]=''.join(sorted(s,key='NESW'.index))
    return out
rc,pc=conns_of(river,'N','E'),conns_of(road,'W','N')
forest=lambda bx,by: 10<=bx<=14 and by<=1  # 樹不要太密 (凱昀 12/11)
img=Image.new('RGBA',(BW*B,BH*B)); base=Image.open(GR+'grass_base.png').convert('RGBA')
for y in range(BH):
    for x in range(BW): img.paste(base,(x*B,y*B))
pw=json.load(open(GR+'weights.json')); pn=list(pw)
busy=set(pc)   # 河不在格子上了 (見下面), 草地貼片照樣鋪, 會被河蓋掉
def near_busy(px,py): return any(bx*B-B<px<bx*B+B and by*B-B<py<by*B+B for bx,by in busy)
for _ in range(int(BW*BH*1.3)):   # 草地貼片
    px,py=rnd.randrange(-B//2,BW*B-B//2),rnd.randrange(-B//2,BH*B-B//2)
    if near_busy(px,py): continue
    n=rnd.choices(pn,[pw[k] for k in pn])[0]; p=Image.open(GR+n+'.png'); img.paste(p,(px,py),p)
for _ in range(60):                 # 森林地上多鋪落葉、青苔樹根、樹枝
    px,py=rnd.randrange(10*B-B//2,15*B-B//2),rnd.randrange(-B//2,2*B-B//2)
    if near_busy(px,py): continue
    n=rnd.choice(['patch_mossy_roots','patch_mossy_roots_h','patch_leaves','patch_leaves_h','patch_sticks']); p=Image.open(GR+n+'.png'); img.paste(p,(px,py),p)
USED=set()
def pick(kitd,c,prefer):  # 一般的河/路多; 橋、淺灘、水坑這些變化款偶爾出現, 同一種不重複
    ch=[n for n,(im,cc) in kitd.items() if cc==c and n not in USED]
    plain=lambda n: any(n.startswith(p) for p in prefer)
    n=rnd.choices(ch,[3 if plain(n) else 1 for n in ch])[0]
    if not plain(n): USED.add(n)
    return kitd[n][0]
for (x,y),c in pc.items(): img.paste(pick(ROAD,c,['h_plain','v_plain','h_dirt','v_dirt','c_']),(x*B,y*B))
# 河: 不拼格子, 沿平滑曲線蜿蜒、河寬慢慢變 (凱昀 12/11: 河流自然一點) -> ../river_2026-12-11/natural.py
import sys; sys.path.insert(0,'../river_2026-12-11'); import numpy as np; from natural import river_layer
RH=460                                          # 河所在的高度範圍 (地圖上方 0~460)
RIVER=[(150,-40),(130,70),(190,190),(340,250),(520,238),(700,290),(880,310),(1060,275),(1260,300),(1420,330),(1580,310)]
L,rw=river_layer(RIVER,BW*B,RH)
reg=np.asarray(img.crop((0,0,BW*B,RH)).convert('RGB').resize((BW*B*3,RH*3),Image.NEAREST)).astype(float)
reg=L[...,:3]*L[...,3:]+reg*(1-L[...,3:])
pal=Image.open(GR+'../palette.png')
img.paste(Image.fromarray(np.clip(reg,0,255).astype(np.uint8)).resize((BW*B,RH),Image.BOX).quantize(palette=pal,dither=Image.Dither.NONE).convert('RGBA'),(0,0))
water=np.zeros((BH*B,BW*B),bool); water[:RH]=np.asarray(Image.fromarray(rw).resize((BW*B,RH),Image.BOX))
# 橋: 路和河交會的每一格, 沿路的方向放一座, 長度蓋過整條河 (含泥岸)
from bridge import make_bridge
BRIDGES=[]
for (bx,by),c in pc.items():
    if not water[by*B:by*B+B,bx*B:bx*B+B].any(): continue
    assert c in ('NS','EW'),('橋只能放在直路上, 河不要從路的轉角過',bx,by,c)
    if c=='NS':
        col=L[:,int((bx*B+B/2)*3),3]; ys=np.where(col>0.5)[0]/3; ys=ys[(ys>by*B-B)&(ys<by*B+2*B)]
        y0,y1=int(ys.min())-6,int(ys.max())+6; br=make_bridge(72,y1-y0); pos=(bx*B+B//2-36,y0)
    else:
        row=L[int((by*B+B/2)*3),:,3]; xs=np.where(row>0.5)[0]/3; xs=xs[(xs>bx*B-B)&(xs<bx*B+2*B)]
        x0,x1=int(xs.min())-6,int(xs.max())+6; br=make_bridge(72,x1-x0).transpose(Image.Transpose.ROTATE_90); pos=(x0,by*B+B//2-36)
    if any(q==pos for q,_ in BRIDGES): continue          # 河橫跨兩格路時兩格算出同一座橋, 只放一次
    sh=Image.new('RGBA',br.size,(20,30,50,0)); sh.putalpha(br.split()[3].point(lambda v:90 if v else 0))   # 橋在水上的影子 (右下)
    img.alpha_composite(sh,(pos[0]+4,pos[1]+3)); img.alpha_composite(br,pos); BRIDGES.append((pos,br.size))
print('bridges',BRIDGES)
# 湖 (左上, 河和森林中間) 和一個小水塘 (河和路中間): ../lake_2026-12-11/make_lake.py
import sys; sys.path.insert(0,'../lake_2026-12-11'); import numpy as np; from make_lake import lake_layer, POND
from PIL import ImageFilter
LX0,LY0,LX1,LY1=230,0,880,200                 # 湖所在的範圍 (地圖像素)
H3,W3=(LY1-LY0)*3,(LX1-LX0)*3; yy,xx=np.mgrid[0:H3,0:W3]
ang=np.arctan2(yy-H3*0.5,xx-W3*0.5); rad=1+0.10*np.sin(3*ang+0.7)+0.07*np.sin(5*ang+2.1)
lake=((xx-W3*0.5)/(W3*0.36))**2+((yy-H3*0.5)/(H3*0.34))**2<rad**2
L=lake_layer(lake)
reg=np.asarray(img.crop((LX0,LY0,LX1,LY1)).convert('RGB').resize((W3,H3),Image.NEAREST)).astype(float)
reg=L[...,:3]*L[...,3:]+reg*(1-L[...,3:])
pal=Image.open(GR+'../palette.png')
img.paste(Image.fromarray(np.clip(reg,0,255).astype(np.uint8)).resize((LX1-LX0,LY1-LY0),Image.BOX).quantize(palette=pal,dither=Image.Dither.NONE).convert('RGBA'),(LX0,LY0))
water[LY0:LY1,LX0:LX1]|=np.asarray(Image.fromarray(lake).resize((LX1-LX0,LY1-LY0),Image.BOX))
PX,PY=1270,395                                # 小水塘 (中心)
img.alpha_composite(POND,(PX-POND.width//2,PY-POND.height//2))
water[PY-POND.height//2:PY+POND.height//2,PX-POND.width//2:PX+POND.width//2]|=np.asarray(POND.split()[3])[:POND.height//2*2,:POND.width//2*2]>0
img.convert('RGB').save('source/terrain.png')
# 每個 32 格的地形: t 水 (整塊河都算, 岸邊不放東西)、p 路、f 森林、m 草地
rows=[]
for cy in range(BH*C):
    line=''
    for cx in range(BW*C):
        b=(cx//C,cy//C)
        line+='t' if (water[cy*32:cy*32+32,cx*32:cx*32+32].mean()>0.25) else 'p' if b in pc else 'f' if (forest(*b) or (cx<=5 and 25<=cy<=31)) else 'm'
    rows.append(f'{cy:4d} '+line)
open('source/grid.txt','w',encoding='utf-8').write('\n'.join(rows)+'\n')
print('ok')
