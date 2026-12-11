# Gemini 泥土路 12 格 -> 邊緣統一、32x32 粗細 (96x96 = 3x3 格) 的路圖塊 + 隨機道路示範圖
# 做法和 ../river_2026-12-11/make_river.py 一樣
import json, random
from PIL import Image
import numpy as np
SRC='source/gemini_road.jpg'; HI=288; D=48; F=3; OUT=HI//F
im=Image.open(SRC).convert('RGB')
xs=[(6,333),(340,668),(676,1003),(1010,1338)]; ys=[(6,249),(257,500),(507,750)]
def cut(j,i):
    return np.asarray(im.crop((xs[i][0]+4,ys[j][0]+4,xs[i][1]-4,ys[j][1]-4)).resize((HI,HI),Image.LANCZOS)).astype(float)
raw={(j,i):cut(j,i) for j in range(3) for i in range(4)}
TILES={'v_plain':((0,0),'NS'),'h_plain':((0,1),'EW'),'c_ws_a':((0,2),'SW'),'c_es_a':((0,3),'ES'),'c_es_b':((1,0),'ES'),
       'c_ws_b':((1,1),'SW'),'t_nes':((1,2),'NES'),'x_ruts':((1,3),'NESW'),'x_gravel':((2,0),'NESW'),'x_island':((2,1),'NESW'),
       'x_cobble':((2,2),'NESW'),'x_plain':((2,3),'NESW')}
GRASS_SRC=raw
# 無縫草地 G (週期 HI): 用 Gemini 圖裡草的顏色, 生成能無縫重複的草地 (週期雜訊 + 小草葉)
def make_grass(seed=3):
    rnd=np.random.default_rng(seed)
    px=np.concatenate([GRASS_SRC[k].reshape(-1,3) for k in GRASS_SRC]); 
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
V=raw[(0,0)][HI//2-D:HI//2+D]; H=raw[(0,1)][:,HI//2-D:HI//2+D]
ramp=np.clip(1-np.arange(D)/D,0,1); ramp=ramp*ramp*(3-2*ramp)
def fix(a,conn,dc=D):
    # dc: 沒路口那一邊蓋成草地的深度。十字路口改成直路時用深一點, 把岔出去的路整段蓋掉
    a=a.copy()
    def side(n,edge_strip,grass_strip,flip,axis):
        d=D if n else dc
        r=np.clip(1-np.arange(d)/d,0,1); r=r*r*(3-2*r)
        if flip: r=r[::-1]
        w=r[:,None,None] if axis==0 else r[None,:,None]
        return w,(edge_strip if n else grass_strip)
    w,t=side('N' in conn,V[D:],G[0:dc],False,0); a[:t.shape[0]]=a[:t.shape[0]]*(1-w)+t*w
    w,t=side('S' in conn,V[:D],G[HI-dc:],True,0); a[HI-t.shape[0]:]=a[HI-t.shape[0]:]*(1-w)+t*w
    w,t=side('W' in conn,H[:,D:],G[:,0:dc],False,1); a[:,:t.shape[1]]=a[:,:t.shape[1]]*(1-w)+t*w
    w,t=side('E' in conn,H[:,:D],G[:,HI-dc:],True,1); a[:,HI-t.shape[1]:]=a[:,HI-t.shape[1]:]*(1-w)+t*w
    return a
order=lambda c:''.join(sorted(set(c),key='NESW'.index))
fh=lambda c:order(c.translate(str.maketrans('EW','WE')))   # 左右翻
fv=lambda c:order(c.translate(str.maketrans('NS','SN')))   # 上下翻 (路是平的, 上下翻看不太出來)
fixed={}
for n,(k,conn) in TILES.items():
    a=raw[k]
    fixed[n]=(a,conn); fixed[n+'_h']=(a[:,::-1],fh(conn))
    if conn not in ('NESW',): fixed[n+'_v']=(a[::-1],fv(conn))
    if n.startswith('c_'): fixed[n+'_hv']=(a[::-1,::-1],fv(fh(conn)))  # 轉角上下左右都翻
fixed={n:(fix(a,c),c) for n,(a,c) in fixed.items() if not n.startswith(('x_','t_'))}
# 直路變化款 (凱昀 12/11 第二張 Gemini 圖): 路寬、位置和原本的直路不一樣 -> 每一列找路邊, 拉到原本直路的位置, 頭尾再融進一般直路
from scipy.ndimage import uniform_filter1d
im2=Image.open('source/gemini_road_variants.jpg').convert('RGB')
xs2=[(4,286),(291,573),(578,860),(865,1147)]; ys2=[(4,285),(291,572),(578,859)]
cut2=lambda j,i: np.asarray(im2.crop((xs2[i][0]+4,ys2[j][0]+4,xs2[i][1]-4,ys2[j][1]-4)).resize((HI,HI),Image.LANCZOS)).astype(float)
VARS=['h_dirt','h_ruts',None,'h_puddle',None,'h_grass_mid','h_plank','h_cracked','v_dirt','v_ruts','v_puddle','v_gravel']  # 3 碎石和 5 石板看起來是直的穿過橫路, 不用
def align(a,L0,R0):  # a: [沿路, 橫跨]
    r,g,b=a[...,0],a[...,1],a[...,2]; dirt=(r>g+8)&(r>b+25)
    L=[];R=[]
    for row in dirt:
        i=np.where(np.convolve(row,np.ones(7),'same')>=7)[0]; L.append(i[0] if len(i) else np.nan); R.append(i[-1] if len(i) else np.nan)
    L,R=np.array(L),np.array(R); ok=~np.isnan(L); y=np.arange(HI)
    L,R=[uniform_filter1d(np.interp(y,y[ok],v[ok]),31,mode='nearest') for v in (L,R)]
    x=np.arange(HI,dtype=float); out=np.zeros_like(a)
    for k in range(HI):
        src=np.interp(x,[0,L0,R0,HI-1],[0,L[k],R[k],HI-1])
        for c in range(3): out[k,:,c]=np.interp(src,x,a[k,:,c])
    return out
for k,n in enumerate(VARS):
    if n is None: continue
    a=cut2(*divmod(k,4))
    if n.startswith('h_'): fixed[n]=(fix(align(a.transpose(1,0,2),36,256).transpose(1,0,2),'EW'),'EW')
    else: fixed[n]=(fix(align(a,38,244),'NS'),'NS')
# 十字、T 字改成直路的做法試過: 弧線被切一半、路寬不一樣, 接起來像破圖, 所以不用 (凱昀 12/11)
fixed['grass']=(G,'')
small={n:Image.fromarray(np.clip(a,0,255).astype(np.uint8)).resize((OUT,OUT),Image.BOX) for n,(a,c) in fixed.items()}
mosaic=Image.new('RGB',(OUT*len(small),OUT))
for k,(n,s) in enumerate(small.items()): mosaic.paste(s,(k*OUT,0))
pal=Image.open(GROUND+'palette.png')  # 三組共用調色盤
tiles={n:s.quantize(palette=pal,dither=Image.Dither.NONE).convert('RGB') for n,s in small.items()}
conns={n:order(fixed[n][1]) for n in tiles}
import os; os.makedirs('tiles',exist_ok=True)
for n,t in tiles.items(): t.save(f'tiles/{n}.png')
json.dump(conns,open('tiles/connections.json','w'),indent=1,ensure_ascii=False)
def road_map(seed,cols=16,rows=10):
    # 主路從左往右, 中間隨機上下彎; 之後加 1~2 條上下貫穿的岔路, 交會處變十字路口
    rnd=random.Random(seed); cells={}
    def link(a,b,d1,d2): cells[a]=cells.get(a,'')+d1; cells[b]=cells.get(b,'')+d2
    x,y=0,rnd.randrange(3,rows-3); cells[(x,y)]='W'; first=True
    while True:
        for _ in range(rnd.randint(1,3) if first else rnd.randint(3,5)):  # 直線長一點, 彎少一點
            if x+1>=cols: cells[(x,y)]+='E'; return cells,rnd
            link((x,y),(x+1,y),'E','W'); x+=1
        first=False
        d=rnd.choice([-1,1]); 
        for _ in range(1 if rnd.random()<0.7 else 2):  # 大多只錯開一格, 彎得緩
            if not (1<=y+d<rows-1): break
            link((x,y),(x,y+d),'S' if d>0 else 'N','N' if d>0 else 'S'); y+=d
def add_branches(cells,rnd,cols,rows):
    for _ in range(2):
        cand=[c for c,v in cells.items() if order(v)=='EW' and 2<c[0]<cols-2 and all((c[0],yy) not in cells or yy==c[1] for yy in range(rows))
              and all((c[0]+dx,yy) not in cells for dx in (-1,1) for yy in range(rows) if abs(yy-c[1])>1)]
        if not cand: return
        cx,cy=rnd.choice(cand)
        for yy in range(rows):
            if yy==cy: cells[(cx,yy)]+='NS'
            else: cells[(cx,yy)]=('N' if yy>0 else 'N')+('S' if yy<rows-1 else 'S')
def render(seed,cols=16,rows=10):
    cells,rnd=road_map(seed,cols,rows)  # 只有一條路給戰車走, 不加岔路
    rnd=random.Random(seed+100); out=Image.new('RGB',(cols*OUT,rows*OUT)); byc={}
    for n,c in conns.items(): byc.setdefault(c,[]).append(n)
    for yy in range(rows):
        for xx in range(cols):
            c=order(cells.get((xx,yy),''))
            ch=byc.get(c,['grass'])
            out.paste(tiles[rnd.choices(ch,[3 if ('plain' in n or 'dirt' in n) else 1 for n in ch])[0]],(xx*OUT,yy*OUT))  # 一般的路多, 水坑、車轍這些少
    # 空地: 疊草地貼片 (隨機位置, 不壓到河/路的格子)
    pw=json.load(open(GROUND+'tiles/weights.json')); pn=list(pw); pws=[pw[n] for n in pn]
    outa=out.convert('RGBA')
    for _ in range(int(cols*rows*1.3)):
        px,py=rnd.randrange(-OUT//2,cols*OUT-OUT//2),rnd.randrange(-OUT//2,rows*OUT-OUT//2)
        if any((cx*OUT-OUT<px<cx*OUT+OUT) and (cy*OUT-OUT<py<cy*OUT+OUT) for cx,cy in cells): continue
        pt=Image.open(GROUND+'tiles/'+rnd.choices(pn,pws)[0]+'.png'); outa.paste(pt,(px,py),pt)  # paste 可以超出左上邊界
    out=outa.convert('RGB')
    P='../props_2026-12-11/'; deco=[]
    road=[]
    for (cx,cy),v in cells.items():
        for _ in range(rnd.randint(0,3)):
            fx=(cx+rnd.uniform(0.2,0.8))*OUT; fy=(cy+rnd.uniform(0.45,0.62))*OUT
            road.append(('stones_s' if rnd.random()<0.6 else 'stones_m',fx,fy) if rnd.random()<0.55 else ('grass_xs',fx,(cy+rnd.choice([0.33,0.75]))*OUT))
    for n,fx,fy in sorted(road,key=lambda d:d[2]):
        sp=Image.open(P+n+'.png')
        if n.startswith('stones'): sp=sp.resize((sp.width*2//3,sp.height*2//3),Image.NEAREST)  # 路上的石子小一點
        out.paste(sp,(int(fx-sp.width/2),int(fy-sp.height)),sp)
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
        m,cells=render(s,24,8); m.save(f'road_demo_{s}.png')  # 橫長條, 像戰車往右一路走
        missing={order(v) for v in cells.values()}-set(conns.values()); assert not missing,missing
    print(sorted(set(conns.values())))
