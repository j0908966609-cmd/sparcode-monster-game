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
# 河道拉直: Gemini 直河那格本身寬窄不一, 一直重複會變成波浪 (凱昀 12/11)
# -> 每一列找出水邊和岸邊, 拉到固定位置, 河寬、岸寬全程一樣; 轉角用同一條拉直的河彎成四分之一圓
from scipy.ndimage import map_coordinates, uniform_filter1d
GROUND='../grass_2026-12-11/'
G=np.asarray(Image.open(GROUND+'tiles/G_hi.png').convert('RGB')).astype(float)  # 三組共用的無縫基準草地
BL0,WL0,WR0,BR0=42,88,202,250        # 拉直後: 左岸外緣、左水邊、右水邊、右岸外緣 (288 上的位置)
def edges(m,robust=False):
    L=[];R=[]
    for row in m:
        i=np.where(np.convolve(row,np.ones(5),'same')>=5)[0]
        L.append(i[0] if len(i) else np.nan); R.append(i[-1] if len(i) else np.nan)
    L,R=np.array(L,float),np.array(R,float)
    if not robust: return [uniform_filter1d(v,21,mode='wrap') for v in (L,R)]
    # 變化款: 橋、淺灘那幾列找不到水邊或寬度差太多, 用上下的列補
    wd=R-L; ok=~np.isnan(wd); med=np.median(wd[ok]); ok&=np.abs(wd-med)<med*0.2
    ok&=np.abs(L-np.median(L[ok]))<med*0.25
    y=np.arange(len(L)); L,R=[np.interp(y,y[ok],v[ok]) for v in (L,R)]
    return [uniform_filter1d(v,21,mode='nearest') for v in (L,R)]
def straighten(a,variant=False):  # a: [沿河, 橫跨] -> 拉直、沿河方向無縫的 RGBA 河道層 (草的部分透明)
    r,g,b=a[...,0],a[...,1],a[...,2]
    wl,wr=edges(b>r+15,variant); bl,br=edges((r>g+12)&(r>b+30),variant)
    x=np.arange(HI,dtype=float); out=np.zeros_like(a)
    for y in range(HI):
        src=np.interp(x,[0,BL0,WL0,WR0,BR0,HI-1],[0,min(bl[y],wl[y]-8),wl[y],wr[y],max(br[y],wr[y]+8),HI-1])
        for c in range(3): out[y,:,c]=np.interp(src,x,a[y,:,c])
    if not variant:
        t=np.abs(np.arange(HI)-(HI-1)/2)/((HI-1)/2); w=np.clip(1.4-1.4*t,0,1); w=(w*w*(3-2*w))[:,None,None]
        out=out*w+np.roll(out,HI//2,0)*(1-w)   # 沿河方向頭尾接得起來 (邊緣用錯開半格的版本)
    al=np.clip(np.minimum(x-(BL0-14),(BR0+14)-x)/14,0,1); al=al*al*(3-2*al)   # 岸外 14 像素淡進草地
    return np.dstack([out,np.broadcast_to(al,(HI,HI))])
Vt=straighten(raw[(0,0)])                   # 直河 [沿 y, 橫 x]
Ht=straighten(raw[(0,1)].transpose(1,0,2))  # 橫河 [沿 x, 橫 y] (保留原圖上岸看得到岸壁的透視)
def over(layer): return layer[...,:3]*layer[...,3:]+G*(1-layer[...,3:])
def samp(T,along,acr):
    ok=(acr>=0)&(acr<=HI-1)
    ch=[map_coordinates(T[...,c],[along%HI,np.clip(acr,0,HI-1)],order=1,mode='grid-wrap') for c in range(4)]
    out=np.dstack(ch); out[...,3]*=ok; return out
def corner(ev,eh):  # ev: N/S, eh: E/W; 圓心在兩個河口共用的那個角, 半徑半格
    Cx=HI if eh=='E' else 0; Cy=0 if ev=='N' else HI
    yy,xx=np.mgrid[0:HI,0:HI]+0.5
    dx,dy=np.abs(xx-Cx),np.abs(yy-Cy); th=np.arctan2(dy,dx); off=np.hypot(dx,dy)-HI/2
    sv=th*HI/2; sh=(np.pi/2-th)*HI/2
    v=samp(Vt,(sv if ev=='N' else HI-sv)-0.5,HI/2+off*(1 if Cx==0 else -1)-0.5)
    h=samp(Ht,(sh if eh=='W' else HI-sh)-0.5,HI/2+off*(1 if Cy==0 else -1)-0.5)
    u=np.clip((th/(np.pi/2)-0.25)/0.5,0,1); wh=(u*u*(3-2*u))[...,None]
    return over(v*(1-wh)+h*wh)
# 拉直的河道層另外存一份 (natural.py 畫彎曲的河用)
for nm,T in (('straight_v_hi',Vt),('straight_h_hi',Ht)):
    Image.fromarray(np.clip(np.dstack([T[...,:3],T[...,3:]*255]),0,255).astype(np.uint8),'RGBA').save(f'tiles/{nm}.png')
fixed={'v_plain':(over(Vt),'NS'),'h_plain':(over(Ht.transpose(1,0,2)),'EW'),'grass':(G,'')}
# 變化款 (凱昀 12/11 第二張 Gemini 圖): 每格一樣拉直, 頭尾 48 像素融進一般直河的頭尾, 所以和一般河接得起來
im2=Image.open('source/gemini_river_variants.jpg').convert('RGB')
xs2=[(4,286),(291,573),(578,860),(865,1147)]; ys2=[(4,285),(291,572),(578,859)]
cut2=lambda j,i: np.asarray(im2.crop((xs2[i][0]+4,ys2[j][0]+4,xs2[i][1]-4,ys2[j][1]-4)).resize((HI,HI),Image.LANCZOS)).astype(float)
VARS=['v_plain2','v_ford','v_island','v_bridge','v_reeds','v_rocks','v_plain3','v_log','h_plain2',None,'h_bridge','h_reeds']  # 橫的淺灘會切進岸上的草, 不用
ramp=np.clip(1-np.arange(D)/D,0,1); ramp=(ramp*ramp*(3-2*ramp))[:,None,None]   # 邊上 1, 往內 0
for k,n in enumerate(VARS):
    if n is None: continue
    a=cut2(*divmod(k,4)); hor=n.startswith('h_')
    T=Vt if not hor else Ht
    L=straighten(a.transpose(1,0,2) if hor else a,True)
    L[:D]=L[:D]*(1-ramp)+T[:D]*ramp; L[HI-D:]=L[HI-D:]*(1-ramp[::-1])+T[HI-D:]*ramp[::-1]
    fixed[n]=(over(L.transpose(1,0,2) if hor else L),'EW' if hor else 'NS')
for ev in 'NS':
    for eh in 'EW': fixed['c_'+ev.lower()+eh.lower()]=(corner(ev,eh),ev+eh)
# 縮成 96 + 三組共用調色盤
pal=Image.open(GROUND+'palette.png')
tiles={n:Image.fromarray(np.clip(a,0,255).astype(np.uint8)).resize((OUT,OUT),Image.BOX).quantize(palette=pal,dither=Image.Dither.NONE).convert('RGB') for n,(a,c) in fixed.items()}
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
            out.paste(tiles[rnd.choices(choices,[6 if 'plain' in n else 1 for n in choices])[0]],(xx*OUT,yy*OUT))  # 一般的河多, 淺灘、橋這些偶爾出現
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
