# 王國平原的地面和野外小物件 (凱昀 12/11: 把示範地圖的美術接進遊戲)
# 來源是 PR #149 的 art_drafts/ (Gemini 草地、泥土路、物件, 已轉成像素圖)。用法:
#   python make_plains.py <有 art_drafts 的那份專案資料夾>
# 產生:
#   plains_grass.png  512x512, 上下左右接得起來 (view/ground.gd 的 SIZE)
#   plains_path.png   512x54, 左右接得起來, 上下是透明的 (view/ground.gd 的 PATH_H)
#   wild/*.png        野外的草叢、灌木、花、石頭… (大小、顏色已和示範地圖一樣對齊)
import os,sys,json,random
from PIL import Image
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
# 野外小物件: 用示範地圖同一套 (props_2026-12-11/compose.py 的大小和融色)
os.chdir(ART+'props_2026-12-11'); os.makedirs(HERE+'wild',exist_ok=True)
src=open('compose.py',encoding='utf-8').read().split('placed=[]')[0]
exec(src)
WILD=['grass_s','grass_big','grass_tall','grass_weeds','grass_flower','bush_round','bush_leafy','bush_berry','daisies','poppies','buttercups',
      'stones_s','stones_m','mossy_rock','stump','log_fallen','mushrooms','rocks_small']
for n in WILD: spr(n).save(HERE+'wild/'+n+'.png')
assert Image.open(HERE+'plains_grass.png').size==(N,N) and Image.open(HERE+'plains_path.png').size==(N,54)
print('ok',len(WILD))
