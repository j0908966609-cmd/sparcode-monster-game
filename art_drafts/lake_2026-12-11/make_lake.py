# Gemini 湖岸 16 格 -> 能畫任何形狀的湖 (不用拼格子, 照湖的形狀算離岸多遠, 套上拉直的湖岸) + 小水塘貼片
# 用法: from make_lake import lake_layer, POND  (../props_2026-12-11/make_ground.py 用)
import os
from PIL import Image
import numpy as np
from scipy import ndimage
HERE=os.path.dirname(os.path.abspath(__file__))+'/'
HI=288; F=3
im=Image.open(HERE+'source/gemini_lake.jpg').convert('RGB')
B=[(3,253),(259,509),(514,764),(770,1020)]
cut=lambda j,i: np.asarray(im.crop((B[i][0]+4,B[j][0]+4,B[i][1]-4,B[j][1]-4)).resize((HI,HI),Image.LANCZOS)).astype(float)
def seamless(a,axes=(0,1)):  # 和自己錯開半格的版本混合, 邊緣接得起來
    t=np.abs(np.arange(HI)-(HI-1)/2)/((HI-1)/2); w=np.clip(1.4-1.4*t,0,1); w=w*w*(3-2*w)
    if axes==(0,1): W=np.multiply.outer(w,w)[...,None]; return a*W+np.roll(a,(HI//2,HI//2),(0,1))*(1-W)
    W=w[None,:,None]; return a*W+np.roll(a,HI//2,1)*(1-W)
WATER=seamless(cut(0,3))                       # 開闊的湖水
Y0,Y1=100,145                                  # 拉直後: 草->泥岸 在 Y0, 泥岸->水 在 Y1
def straight_shore():  # 上草下水那格, 每一欄的岸邊拉到固定位置; 橫向頭尾接得起來
    a=cut(0,1); r,g,b=a[...,0],a[...,1],a[...,2]
    def first(m): return np.array([np.argmax(np.convolve(m[:,x],np.ones(5),'same')>=5) for x in range(HI)],float)
    yd=ndimage.uniform_filter1d(first((r>g+8)&(r>b+25)),21,mode='wrap'); yw=ndimage.uniform_filter1d(first(b>r+15),21,mode='wrap')
    y=np.arange(HI,dtype=float); out=np.zeros_like(a)
    for x in range(HI):
        src=np.interp(y,[0,Y0,Y1,HI-1],[0,yd[x],max(yw[x],yd[x]+8),HI-1])
        for c in range(3): out[:,x,c]=np.interp(src,y,a[:,x,c])
    return seamless(out,(1,))
SHORE=straight_shore()
def lake_layer(mask):
    """mask: 高解析度 (地圖 3 倍) 的湖範圍 (True=水)。回傳同大小 RGBA 浮點 (草的部分透明)"""
    mask=ndimage.gaussian_filter(mask.astype(float),6)>0.5          # 岸邊圓滑, 不要鋸齒
    din=ndimage.distance_transform_edt(mask); dout=ndimage.distance_transform_edt(~mask)
    p=np.where(mask,Y1+din,Y1-dout)                                  # 在拉直湖岸上的位置 (往下是水)
    ys,xs=np.where(mask); cy,cx=ys.mean(),xs.mean()
    yy,xx=np.mgrid[0:mask.shape[0],0:mask.shape[1]]
    R=np.sqrt(mask.sum()/np.pi); k=max(1,round(2*np.pi*R/HI))        # 沿岸方向: 繞一圈剛好 k 個週期, 不會有接縫
    along=(np.arctan2(yy-cy,xx-cx)+np.pi)/(2*np.pi)*k*HI
    sh=np.dstack([ndimage.map_coordinates(SHORE[...,c],[np.clip(p,0,HI-1),along%HI],order=1,mode='grid-wrap') for c in range(3)])
    wa=WATER[yy%HI,xx%HI]
    t=np.clip((p-(Y1+30))/40,0,1); t=t*t*(3-2*t)                     # 離岸 30 像素以上慢慢換成開闊湖水
    rgb=sh*(1-t[...,None])+wa*t[...,None]
    al=np.clip((p-(Y0-14))/14,0,1); al=al*al*(3-2*al)                 # 泥岸外 14 像素淡進草地
    return np.dstack([rgb,al])
def pond():  # 「草地上一個完整的小水塘」那格 -> 挖掉四周的草, 當貼片
    a=cut(2,3).astype(int); r,g,b=a[...,0],a[...,1],a[...,2]
    m=~((g>r+6)&(g>b+18)); m=ndimage.binary_opening(m,iterations=4); m=ndimage.binary_fill_holes(ndimage.binary_closing(m,iterations=4))
    lab,n=ndimage.label(m); m=lab==(1+np.argmax(ndimage.sum(m,lab,range(1,n+1))))
    h=w=HI//F; blk=a.reshape(h,F,w,F,3).mean((1,3)); al=m.reshape(h,F,w,F).mean((1,3))>0.5
    pal=Image.open(HERE+'../grass_2026-12-11/palette.png')            # 減色: 和河、路、草地同一組調色盤
    rgb=np.asarray(Image.fromarray(blk.astype(np.uint8)).quantize(palette=pal,dither=Image.Dither.NONE).convert('RGB'))
    out=Image.fromarray(np.dstack([rgb,al*255]).astype(np.uint8),'RGBA'); return out.crop(out.getbbox())
POND=pond()
if __name__=='__main__':   # 示範: 一個隨機形狀的湖
    os.makedirs('tiles',exist_ok=True); POND.save('tiles/pond.png')
    H,W=200*F,320*F; yy,xx=np.mgrid[0:H,0:W]
    rnd=np.random.default_rng(2); ang=np.arctan2(yy-H/2,xx-W/2)
    rad=1+0.12*np.sin(3*ang+1)+0.08*np.sin(5*ang+2)
    mask=((xx-W/2)/(W*0.36))**2+((yy-H/2)/(H*0.34))**2<rad**2
    G=np.asarray(Image.open(HERE+'../grass_2026-12-11/tiles/G_hi.png').convert('RGB')).astype(float)
    L=lake_layer(mask); bg=G[yy%HI,xx%HI]; rgb=L[...,:3]*L[...,3:]+bg*(1-L[...,3:])
    pal=Image.open(HERE+'../grass_2026-12-11/palette.png')
    Image.fromarray(np.clip(rgb,0,255).astype(np.uint8)).resize((W//F,H//F),Image.BOX).quantize(palette=pal,dither=Image.Dither.NONE).convert('RGB').save('lake_demo.png')
    print('ok',POND.size)
