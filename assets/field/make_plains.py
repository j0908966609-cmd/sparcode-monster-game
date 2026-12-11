# 王國平原的地面和野外小物件 (凱昀 12/11: 把示範地圖的美術接進遊戲)
# 來源是 PR #149 的 art_drafts/ (Gemini 草地、泥土路、物件, 已轉成像素圖)。用法:
#   python make_plains.py <有 art_drafts 的那份專案資料夾>
# 產生:
#   plains_grass.png  512x512, 上下左右接得起來 (view/ground.gd 的 SIZE)
#   plains_path.png   512x54, 左右接得起來, 上下是透明的 (view/ground.gd 的 PATH_H)
#   plains_river.png  96x480 直的河, 上下接得起來; plains_bridge.png 東西向的木橋; plains_pond.png 小水塘
#   wild/*.png        野外的草叢、花、石頭、地標、樹、破屋 (大小和示範地圖一樣; 圖的正中央是腳底, 影子已畫在圖裡)
import os,sys,json,random
from PIL import Image,ImageFilter
import numpy as np
ART=os.path.join(sys.argv[1],'art_drafts')+'/'
HERE=os.path.dirname(os.path.abspath(__file__))+'/'
N=512
GR=ART+'grass_2026-12-11/tiles/'
pal=Image.open(ART+'grass_2026-12-11/palette.png')
def q(im):  # 共用調色盤, 不抖色
    return im.convert('RGB').quantize(palette=pal,dither=Image.Dither.NONE).convert('RGB')
# 草地: 96 的無縫底圖鋪 5x5 = 480, 最近點拉成 512 (每 15 像素多一列, 看不出來), 再撒不規則的草塊 (超出邊就繞到另一邊)
base=Image.open(GR+'grass_base.png').convert('RGB')
big=Image.new('RGB',(480,480))
for y in range(5):
    for x in range(5): big.paste(base,(x*96,y*96))
g=big.resize((N,N),Image.NEAREST).convert('RGBA')
W=json.load(open(GR+'weights.json',encoding='utf-8')); names=list(W); rnd=random.Random(3)
for i in range(60):
    p=Image.open(GR+rnd.choices(names,[W[n] for n in names])[0]+'.png').convert('RGBA')
    x,y=rnd.randrange(N),rnd.randrange(N)
    for dx in (-N,0):
        for dy in (-N,0): g.alpha_composite(p,(x+dx,y+dy)) if x+dx>=0 and y+dy>=0 else g.paste(p,(x+dx,y+dy),p)
q(g).save(HERE+'plains_grass.png')
# 路: 直的泥土路 5 種接成 480, 拉成 512; 只留中間的土 (上 28 列 + 下 26 列, 把路寬壓成 54), 草的地方透明
RD=ART+'road_2026-12-11/tiles/'
strip=Image.new('RGB',(480,96))
for i,n in enumerate(['h_plain','h_dirt','h_ruts','h_plain','h_cracked']): strip.paste(Image.open(RD+n+'.png').convert('RGB'),(i*96,0))
a=np.asarray(q(strip.resize((N,96),Image.NEAREST))).astype(int)
a=np.concatenate([a[6:34],a[62:88]])
r,gg,b=a[...,0],a[...,1],a[...,2]
grass=(gg>r+4)&(gg>b)
al=np.where(grass,0,255); al[:4][grass[:4]]=0; al[-4:][grass[-4:]]=0
Image.fromarray(np.dstack([a,al]).astype(np.uint8),'RGBA').save(HERE+'plains_path.png')
# 河 (直的, 上下接得起來): 五種直河段疊成 96x480; 橋: 從 Gemini 河流圖挖出來的木橋, 轉成東西向, 寬度蓋過路
RV=ART+'river_2026-12-11/'
river=Image.new('RGBA',(96,480))
for i,n in enumerate(['v_plain','v_plain2','v_reeds','v_plain3','v_rocks']): river.paste(Image.open(RV+'tiles/'+n+'.png').convert('RGBA'),(0,i*96))
river.save(HERE+'plains_river.png')
sys.path.insert(0,RV); cwd=os.getcwd(); os.chdir(RV)
from bridge import make_bridge
make_bridge(62,104).rotate(90,expand=True).save(HERE+'plains_bridge.png'); os.chdir(cwd)
Image.open(ART+'lake_2026-12-11/tiles/pond.png').save(HERE+'plains_pond.png')
# 野外物件: 用示範地圖同一套 (props_2026-12-11/compose.py 的大小、融色、白天的影子和受光邊)。
# 每張圖的正中央是物件的腳底 (遊戲照這個對齊), 影子 (偏冷藍、半透明) 直接畫在圖裡
os.chdir(ART+'props_2026-12-11'); os.makedirs(HERE+'wild',exist_ok=True)
full=open('compose.py',encoding='utf-8').read()
exec(full.split('placed=[]')[0])
exec(full[full.index('SUN_DX,SUN_DY='):full.index('def noise(')])
WILD=['grass_s','grass_big','grass_tall','grass_weeds','grass_flower','grass_low','grass_patch','bush_round','bush_leafy','bush_berry','bush_big','bush_wide',
      'daisies','poppies','buttercups','wildflowers','clover','lavender','herb','stones_s','stones_m','mossy_rock','stump','log_fallen','mushrooms','rocks_small']
LANDMARKS=['well','cart_broken','signpost','barrels','crates','fence_broken','ore_node','tree_dead','graves','statue_broken','woodpile','haystack','scarecrow',
      'shrine','camp_abandoned','beast_bones','gold_node','crystal_node','berry_basket','campfire_out','pillar_broken','amphora',
      'corrupt_tree','corrupt_rock','corrupt_crystal','corrupt_bush','corrupt_totem','corrupt_pool']
TREES=['tree_m','tree_l','tree_tall','tree_s','tree_pine']
RUINS=['ruin_hut','ruin_chapel','ruin_gatehouse']
def bake(n):
    global placed
    sp=spr(n); w,h=sp.size
    W=2*(w//2+int(SUN_DX*h)+6); H=2*(h+6); fx,fy=W//2,H//2
    placed=[(n,fx,fy,False)]
    m=shadow_mask(W,H,'day')*0.55
    out=Image.fromarray(np.dstack([np.full((H,W,3),[30,38,72]),m*255]).astype(np.uint8),'RGBA')
    if h>=22 and not n.startswith(SMALL): sp=rim(n,-1,-1,(255,244,200),0.30)
    out.alpha_composite(sp,(fx-w//2,fy-h))
    out.save(HERE+'wild/'+n+'.png')
for n in WILD+LANDMARKS+TREES+RUINS+['stone_node']: bake(n)  # stone_node: 可以敲的石頭
assert Image.open(HERE+'plains_grass.png').size==(N,N) and Image.open(HERE+'plains_path.png').size==(N,54)
assert all(Image.open(HERE+'wild/'+n+'.png').size[0]%2==0 for n in WILD+TREES)  # 腳底在正中央
print('ok',len(WILD),len(LANDMARKS),len(TREES),len(RUINS))
