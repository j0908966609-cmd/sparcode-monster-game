# 用 32x32 地板 + 轉好的物件拼一張示範地圖。前後關係: 依腳底 y 由上往下畫 (腳底越下面越前面)
import random
from PIL import Image
random.seed(7)
T=32
grid=[l[5:] for l in open('source/grid.txt',encoding='utf-8').read().splitlines() if len(l)>5 and l[:5].strip().isdigit()]
W,H=48,32
def cell(px,py):
    x,y=int(px//T),int(py//T)
    return grid[y][x] if 0<=x<W and 0<=y<H else '.'
img=lambda n:Image.open(n+'.png') if not n.startswith('ruin_') else Image.open('../ruins_2026-12-11/'+n+'.png')
S={}
def spr(n):
    if n not in S: S[n]=img(n)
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
def add(n,fx,fy,flat=False):
    placed.append((n,fx,fy,flat))
# 1. 廢墟村落: 路南邊, 石板地上和旁邊
for n,cx,cy in [('ruin_chapel',9.5,23.6),('ruin_hut',18.5,27.0),('ruin_windmill',27.0,23.6),('ruin_wall_window',31.0,30.4),('ruin_gatehouse',43.0,26.6)]:
    fx,fy=cx*T,cy*T; add(n,fx,fy); houses.append(rect(n,fx,fy,6))
def in_house(fx,fy): return any(inside(fx,fy,r) for r in houses)
def in_tree(fx,fy):  # 草、花、石頭的腳不能落在樹畫出來的範圍裡, 不然會像長在樹冠上
    return any(n.startswith(('tree','bush')) and inside(fx,fy,rect(n,x,y,4)) for n,x,y,f in placed)
# 2. 森林: 森林地上密集的樹, 邊緣零星
trees=['tree_m','tree_l','tree_m','tree_tall','tree_s']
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
    if c not in 'fm' or not (near_f or near_h or random.random()<0.08) or random.random()<0.5: continue
    n=random.choice(['bush_leafy','bush_round','bush_wide','bush_big'])
    if in_house(fx,fy) or not ok_ground(n,fx,fy,'fm',10) or not free(fx,fy,38): continue
    add(n,fx,fy)
# 4. 石頭和廢墟雜物
for _ in range(600):
    fx,fy=random.uniform(0,W*T),random.uniform(0,H*T); c=cell(fx,fy-4)
    near_h=any(inside(fx,fy,(r[0]-60,r[1],r[2]+60,r[3]+50)) for r in houses)
    near_p=any(cell(fx,fy+dy*T)=='p' for dy in (-1,1))
    if c not in 'mo' or not (near_h or near_p or random.random()<0.05) or random.random()<0.5: continue
    n=random.choice(['stones_s','stones_m','mossy_rock']+(['pillar_broken','amphora','stones_m'] if near_h else []))
    if in_house(fx,fy) or in_tree(fx,fy) or not ok_ground(n,fx,fy,'mo',6) or not free(fx,fy,60,['stones','mossy','pillar','amphora']) or not free(fx,fy,30): continue
    add(n,fx,fy)
for fx,fy in [(8*T,21.5*T),(12*T,22.3*T),(7*T,24.6*T)]: add('flagstones',fx,fy,True)
# 5. 草叢: 能多就多。草地上到處都有, 林邊、水邊、廢墟旁更密
grass=['grass_xs','grass_s','grass_low','grass_xs','grass_s']  # 小草 (不含帶花的)
big_grass=['grass_big','grass_patch','grass_tall','grass_weeds']  # 大草叢: 少量
flowers=['daisies','poppies','lavender','buttercups','wildflowers','clover']
for _ in range(30000):
    fx,fy=random.uniform(0,W*T),random.uniform(0,H*T); c=cell(fx,fy-3)
    if c not in 'mfo': continue
    near_w=any(cell(fx+dx*T,fy+dy*T)=='t' for dx in (-1,0,1) for dy in (-1,0,1))
    near_f=any(cell(fx+dx*T,fy+dy*T)=='f' for dx in (-1,0,1) for dy in (-1,0,1))
    near_h=any(inside(fx,fy,(r[0]-40,r[1]+r[3]-r[1],r[2]+40,r[3]+40)) or inside(fx,fy,(r[0]-40,r[1],r[2]+40,r[3])) for r in houses)
    dens=0.06 if c=='m' else (0.04 if c=='f' else 0.03)
    if near_w or near_f or near_h: dens*=2.5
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
        if cell(fx,fy-3)=='m' and not in_house(fx,fy) or in_tree(fx,fy) and free(fx,fy,20): add(k,fx,fy)
# 畫: 先平的 (貼地), 再其他依腳底 y 排序
base=Image.open('source/terrain.png').convert('RGBA')
for n,fx,fy,flat in sorted(placed,key=lambda p:(not p[3],p[2],p[1])):
    s=spr(n); base.alpha_composite(s,(int(fx-s.width/2),int(fy-s.height)))
base=base.crop((0,0,1520,1024))  # 最右半格是地圖外的空白
base.save('village_map.png')
from collections import Counter
print(len(placed),Counter(n.split('_')[0] for n,*_ in placed))
# 自我檢查: 沒有樹的腳落在房子畫出來的範圍裡
assert not any(n.startswith(('tree','bush')) and in_house(x,y) for n,x,y,f in placed)
