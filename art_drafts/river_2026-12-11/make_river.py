# Gemini 河流 12 格 -> 邊緣統一、32x32 粗細 (96x96 = 3x3 格) 的河流圖塊 + 隨機河流示範圖
import json, random
from PIL import Image
import numpy as np
SRC='source/gemini_river.png'; HI=288; D=48; F=3; OUT=HI//F  # 先在 288 上處理, 最後 3x3 合 1 -> 96
im=Image.open(SRC).convert('RGB')
xs=[(5,333),(340,668),(675,1003),(1009,1338)]; ys=[(5,249),(256,500),(506,750)]
def cut(j,i):  # 往內縮 4 像素避開洋紅格線, 拉成正方形
    return np.asarray(im.crop((xs[i][0]+4,ys[j][0]+4,xs[i][1]-4,ys[j][1]-4)).resize((HI,HI),Image.LANCZOS)).astype(float)
raw={(j,i):cut(j,i) for j in range(3) for i in range(4)}
# 連通: 上右下左 (N E S W)
TILES={'v_plain':((0,0),'NS'),'h_plain':((0,1),'EW'),'c_ws_a':((0,2),'SW'),'c_ne':((0,3),'NE'),'c_es_a':((1,0),'ES'),
       'c_ws_b':((1,1),'SW'),'t_new':((1,2),'NEW'),'t_esw':((1,3),'ESW'),'v_ford':((2,0),'NS'),'v_island':((2,1),'NS'),
       'v_bridge':((2,2),'NS'),'x_cross':((2,3),'NESW')}
# 無縫草地 G (週期 HI): 用 Gemini 圖裡草的顏色, 生成能無縫重複的草地 (週期雜訊 + 小草葉)
def make_grass(seed=3):
    rnd=np.random.default_rng(seed)
    px=np.concatenate([raw[k].reshape(-1,3) for k in raw]); 
    g=px[(px[:,1]>px[:,0]+18)&(px[:,1]>px[:,2]+35)]          # 草的像素
    g=g[np.argsort(g.sum(1))]; shades=[g[int(len(g)*q)] for q in (0.15,0.35,0.55,0.75,0.92)]
    def pnoise(cells):  # 週期性的平滑雜訊
        n=rnd.random((cells,cells)); n=np.tile(n,(3,3))
        im_=Image.fromarray((n*255).astype(np.uint8)).resize((HI*3,HI*3),Image.BICUBIC)
        return np.asarray(im_)[HI:2*HI,HI:2*HI]/255.0
    v=0.6*pnoise(6)+0.4*pnoise(18)
    idx=np.clip((v-v.min())/(v.max()-v.min())*2.2+1.0,0,4).astype(int)  # 中間三種草色, 紋路淡一點
    G=np.array(shades)[np.clip(idx,0,4)].astype(float)
    for _ in range(900):  # 小草葉: 2~3 像素寬的短斜線, 超出邊界就繞回另一邊
        x,y=rnd.integers(0,HI,2); L=rnd.integers(6,13); c=shades[4] if rnd.random()<0.5 else shades[0]; dx=rnd.choice([-1,0,1])
        for t in range(L):
            for w in range(2):
                G[(y-t)%HI,(x+w+dx*t//4)%HI]=c
    return G
G=make_grass()
# 三組共用同一張無縫基準草地 (../grass_2026-12-11/make_grass.py 產生), 河/路沒開口的邊融進它, 才接得起來
GROUND='../grass_2026-12-11/'
G=np.asarray(Image.open(GROUND+'tiles/G_hi.png').convert('RGB')).astype(float)
# 河口邊條: 直河中間 96 列 / 橫河中間 96 欄, 下(右)邊用前半, 上(左)邊用後半 -> 相鄰兩格接縫處剛好是原圖連續的兩列
V=raw[(0,0)][HI//2-D:HI//2+D]; H=raw[(0,1)][:,HI//2-D:HI//2+D]
ramp=np.clip(1-np.arange(D)/D,0,1); ramp=ramp*ramp*(3-2*ramp)  # 邊上 1, 往內 0
def fix(a,conn):
    a=a.copy()
    top=V[D:] if 'N' in conn else G[0:D]; bot=V[:D] if 'S' in conn else G[HI-D:]
    a[:D]=a[:D]*(1-ramp[:,None,None])+top*ramp[:,None,None]
    a[HI-D:]=a[HI-D:]*(1-ramp[::-1,None,None])+bot*ramp[::-1,None,None]
    lef=H[:,D:] if 'W' in conn else G[:,0:D]; rig=H[:,:D] if 'E' in conn else G[:,HI-D:]
    a[:,:D]=a[:,:D]*(1-ramp[None,:,None])+lef*ramp[None,:,None]
    a[:,HI-D:]=a[:,HI-D:]*(1-ramp[None,::-1,None])+rig*ramp[None,::-1,None]
    return a
fixed={}
for n,(k,conn) in TILES.items(): fixed[n]=(fix(raw[k],conn),conn)
# 左右翻: 補左上轉角, 也多幾種變化 (光從左上會變右上, 差異小)
flipc=lambda c:c.translate(str.maketrans('EW','WE'))
for n,(k,conn) in list(TILES.items()):
    if n in ('t_new','t_esw','x_cross'): continue
    fixed[n+'_f']=(fix(raw[k][:,::-1],flipc(conn)),''.join(sorted(flipc(conn),key='NESW'.index)))
fixed['grass']=(G,'')
# 縮成 96 + 全部共用一組調色盤
small={n:Image.fromarray(np.clip(a,0,255).astype(np.uint8)).resize((OUT,OUT),Image.BOX) for n,(a,c) in fixed.items()}
mosaic=Image.new('RGB',(OUT*len(small),OUT))
for k,(n,s) in enumerate(small.items()): mosaic.paste(s,(k*OUT,0))
pal=Image.open(GROUND+'palette.png')  # 三組共用調色盤
tiles={n:s.quantize(palette=pal,dither=Image.Dither.NONE).convert('RGB') for n,s in small.items()}
conns={n:''.join(sorted(fixed[n][1],key='NESW'.index)) for n in tiles}
for n,t in tiles.items(): t.save(f'tiles/{n}.png')
json.dump(conns,open('tiles/connections.json','w'),indent=1,ensure_ascii=False)
# 隨機河流: 從上往下流, 中間隨機左右彎; 每格從同樣連通的幾種裡隨機挑
def river_map(seed,cols=16,rows=10):
    rnd=random.Random(seed); c=rnd.randrange(3,cols-3); path=[(c,0,'N')]  # (x,y,從哪邊進來)
    cells={}; x,y=c,0; came='N'
    while True:
        k=rnd.randint(2,3) if len(cells) else rnd.randint(1,3)  # 橫向之後至少往下 2 格, 不會兩段河貼在一起
        for _ in range(k):
            cells[(x,y)]=cells.get((x,y),'')+came+'S'; y+=1; came='N'
            if y>=rows: return cells
        d=rnd.choice([-1,1]); n=rnd.randint(1,4)
        for _ in range(n):
            if not (1<=x+d<cols-1): break
            cells[(x,y)]=cells.get((x,y),'')+came+('E' if d>0 else 'W'); x+=d; came='W' if d>0 else 'E'
def render(seed,cols=16,rows=10):
    rnd=random.Random(seed+100); cells=river_map(seed,cols,rows)
    out=Image.new('RGB',(cols*OUT,rows*OUT))
    byc={}
    for n,c in conns.items(): byc.setdefault(c,[]).append(n)
    for yy in range(rows):
        for xx in range(cols):
            c=''.join(sorted(set(cells.get((xx,yy),'')),key='NESW'.index))
            choices=byc.get(c,['grass'])
            if c=='NS': choices=choices+['v_plain','v_plain_f']*2  # 一般的直河出現多一點
            out.paste(tiles[rnd.choice(choices)],(xx*OUT,yy*OUT))
    # 少量點綴: 小草、偶爾一棵樹或灌木, 不放在河的格子上 (前後關係: 依腳底 y 畫)
    # 空地: 疊草地貼片 (隨機位置, 不壓到河/路的格子)
    pw=json.load(open(GROUND+'tiles/weights.json')); pn=list(pw); pws=[pw[n] for n in pn]
    outa=out.convert('RGBA')
    for _ in range(int(cols*rows*1.3)):
        px,py=rnd.randrange(-OUT//2,cols*OUT-OUT//2),rnd.randrange(-OUT//2,rows*OUT-OUT//2)
        if any((cx*OUT-OUT<px<cx*OUT+OUT) and (cy*OUT-OUT<py<cy*OUT+OUT) for cx,cy in cells): continue
        pt=Image.open(GROUND+'tiles/'+rnd.choices(pn,pws)[0]+'.png'); outa.paste(pt,(px,py),pt)  # paste 可以超出左上邊界
    out=outa.convert('RGB')
    P='../props_2026-12-11/'; deco=[]
    for _ in range(int(cols*rows*0.9)):
        fx,fy=rnd.uniform(0,cols*OUT),rnd.uniform(0,rows*OUT)
        if any(abs(fx-(cx+0.5)*OUT)<OUT*0.95 and abs(fy-(cy+0.5)*OUT)<OUT*0.8 for cx,cy in cells): continue
        r=rnd.random(); n='grass_xs' if r<0.55 else 'grass_s' if r<0.85 else 'bush_leafy' if r<0.92 else rnd.choice(['tree_m','tree_s','tree_tall'])
        if n.startswith('tree') and any(abs(fx-x)<90 and abs(fy-y)<60 for m_,x,y in deco if m_.startswith('tree')): continue
        deco.append((n,fx,fy))
    for n,fx,fy in sorted(deco,key=lambda d:d[2]):
        sp=Image.open(P+n+'.png'); out.paste(sp,(int(fx-sp.width/2),int(fy-sp.height)),sp)
    return out,cells
if __name__=='__main__':
    for s in (1,2):
        m,cells=render(s); m.save(f'river_demo_{s}.png')
        assert all(len(set(v))==2 for v in cells.values())  # 每格剛好兩個河口 (沒有交叉自己)
    print({k:v for k,v in conns.items()})
