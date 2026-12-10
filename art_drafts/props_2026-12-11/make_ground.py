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
road=[(0,5),(1,5),(2,5),(3,5),(4,5),(4,6),(5,6),(6,6),(7,6),(8,6),(8,5),(9,5),(10,5),(11,5),(12,5),(12,6),(13,6),(14,6),(15,6)]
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
rc,pc=conns_of(river,'N','E'),conns_of(road,'W','E')
forest=lambda bx,by: 10<=bx<=14 and by<=1  # 樹不要太密 (凱昀 12/11)
img=Image.new('RGBA',(BW*B,BH*B)); base=Image.open(GR+'grass_base.png').convert('RGBA')
for y in range(BH):
    for x in range(BW): img.paste(base,(x*B,y*B))
pw=json.load(open(GR+'weights.json')); pn=list(pw)
busy=set(rc)|set(pc)
def near_busy(px,py): return any(bx*B-B<px<bx*B+B and by*B-B<py<by*B+B for bx,by in busy)
for _ in range(int(BW*BH*1.3)):   # 草地貼片
    px,py=rnd.randrange(-B//2,BW*B-B//2),rnd.randrange(-B//2,BH*B-B//2)
    if near_busy(px,py): continue
    n=rnd.choices(pn,[pw[k] for k in pn])[0]; p=Image.open(GR+n+'.png'); img.paste(p,(px,py),p)
for _ in range(60):                 # 森林地上多鋪落葉、青苔樹根、樹枝
    px,py=rnd.randrange(10*B-B//2,15*B-B//2),rnd.randrange(-B//2,2*B-B//2)
    if near_busy(px,py): continue
    n=rnd.choice(['patch_mossy_roots','patch_mossy_roots_h','patch_leaves','patch_leaves_h','patch_sticks']); p=Image.open(GR+n+'.png'); img.paste(p,(px,py),p)
def pick(kitd,c,prefer):
    ch=[n for n,(im,cc) in kitd.items() if cc==c]
    if c in ('NS','EW'): ch+= [n for n in ch if any(n.startswith(p) for p in prefer)]*3
    return kitd[rnd.choice(ch)][0]
for (x,y),c in rc.items(): img.paste(pick(RIV,c,['v_plain','h_plain']),(x*B,y*B))
for (x,y),c in pc.items(): img.paste(pick(ROAD,c,['h_plain','v_plain']),(x*B,y*B))
img.convert('RGB').save('source/terrain.png')
# 每個 32 格的地形: t 水 (整塊河都算, 岸邊不放東西)、p 路、f 森林、m 草地
rows=[]
for cy in range(BH*C):
    line=''
    for cx in range(BW*C):
        b=(cx//C,cy//C)
        line+='t' if b in rc else 'p' if b in pc else 'f' if (forest(*b) or (cx<=5 and 25<=cy<=31)) else 'm'
    rows.append(f'{cy:4d} '+line)
open('source/grid.txt','w',encoding='utf-8').write('\n'.join(rows)+'\n')
print('ok')
