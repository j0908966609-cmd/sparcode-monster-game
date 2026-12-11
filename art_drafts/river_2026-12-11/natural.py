# 自然的河: 不拼格子, 沿一條平滑彎曲的中心線, 把拉直的河道 (make_river.py 存的 straight_*_hi.png) 彎過去
# 河寬沿路慢慢變寬變窄; 偏橫的地方用橫河 (上岸看得到岸壁), 偏直的地方用直河, 中間慢慢換
import os
import numpy as np
from PIL import Image
from scipy import ndimage
HERE=os.path.dirname(os.path.abspath(__file__))+'/'
HI=288; F=3
def _load(n): return np.asarray(Image.open(HERE+'tiles/'+n+'.png')).astype(float)/np.array([1,1,1,255.])
def spline(pts,step=1.0):  # Catmull-Rom 曲線, 每 step 像素一點
    P=np.array(pts,float); P=np.vstack([2*P[0]-P[1],P,2*P[-1]-P[-2]]); out=[]
    for i in range(1,len(P)-2):
        p0,p1,p2,p3=P[i-1:i+3]; n=max(2,int(np.hypot(*(p2-p1))/step))
        t=np.linspace(0,1,n,endpoint=False)[:,None]
        out.append(0.5*((2*p1)+(-p0+p2)*t+(2*p0-5*p1+4*p2-p3)*t**2+(-p0+3*p1-3*p2+p3)*t**3))
    return np.vstack(out+[P[-2][None]])
def river_layer(pts,W,H,seed=1):
    """pts: 中心線控制點 (地圖像素)。回傳 (地圖 3 倍大的 RGBA 浮點, 水的範圍)"""
    Vt,Ht=_load('straight_v_hi'),_load('straight_h_hi')
    C=spline([(x*F,y*F) for x,y in pts])
    seg=np.diff(C,axis=0); s=np.concatenate([[0],np.cumsum(np.hypot(*seg.T))])   # 沿河距離
    tan=np.vstack([seg,seg[-1:]]); tan/=np.hypot(*tan.T)[:,None]
    rng=np.random.default_rng(seed); ph=rng.uniform(0,6.28,3)
    wf=1+0.10*np.sin(s/420+ph[0])+0.06*np.sin(s/170+ph[1])                         # 河寬 0.84~1.16 倍
    H3,W3=H*F,W*F
    lab=np.zeros((H3,W3),np.int32)
    ix=np.clip(C[:,0].round().astype(int),0,W3-1); iy=np.clip(C[:,1].round().astype(int),0,H3-1)
    ok=(C[:,0]>=0)&(C[:,0]<W3)&(C[:,1]>=0)&(C[:,1]<H3)
    lab[iy[ok],ix[ok]]=np.arange(len(C))[ok]+1
    dist,(ny,nx)=ndimage.distance_transform_edt(lab==0,return_indices=True)
    k=lab[ny,nx]-1                                                                  # 最近的中心線點
    yy,xx=np.mgrid[0:H3,0:W3]
    tx,ty=tan[k,0],tan[k,1]; dx,dy=xx-C[k,0],yy-C[k,1]
    off=(dx*(-ty)+dy*tx)/wf[k]                                                      # 往河右手邊是正 (往東流時 = 南岸)
    al=s[k]%HI
    v=np.dstack([ndimage.map_coordinates(Vt[...,c],[al,np.clip(HI/2-off*np.sign(ty+1e-9),0,HI-1)],order=1,mode='grid-wrap') for c in range(4)])
    h=np.dstack([ndimage.map_coordinates(Ht[...,c],[al,np.clip(HI/2+off,0,HI-1)],order=1,mode='grid-wrap') for c in range(4)])
    wh=np.clip((np.abs(tx)-0.35)/0.4,0,1); wh=(wh*wh*(3-2*wh))[...,None]             # 偏橫用橫河, 偏直用直河
    L=v*(1-wh)+h*wh
    L[...,3]*=np.abs(off)<HI/2                                                      # 河道層以外透明
    water=np.abs(off)<(202-88)/2
    return L,water
if __name__=='__main__':
    G=np.asarray(Image.open(HERE+'../grass_2026-12-11/tiles/G_hi.png').convert('RGB')).astype(float)
    W,H=900,420
    L,water=river_layer([(-30,80),(140,60),(300,150),(420,300),(600,330),(760,240),(930,220)],W,H)
    yy,xx=np.mgrid[0:H*F,0:W*F]; bg=G[yy%HI,xx%HI]
    rgb=L[...,:3]*L[...,3:]+bg*(1-L[...,3:])
    pal=Image.open(HERE+'../grass_2026-12-11/palette.png')
    Image.fromarray(np.clip(rgb,0,255).astype(np.uint8)).resize((W,H),Image.BOX).quantize(palette=pal,dither=Image.Dither.NONE).convert('RGB').save(HERE+'river_natural_demo.png')
    print('ok')
