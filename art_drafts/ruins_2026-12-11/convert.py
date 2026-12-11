from PIL import Image
import numpy as np
from scipy import ndimage
F=3  # 原圖 3 像素 -> 1 像素, 房子寬約 110, 和 96 寬的樹同一個像素大小
names={'g1':['forge','windmill','barn','chapel','gatehouse','manor'],'g2':['hut','twostory','burnt','wall_window','wall_barrels','wall_arch']}
out=[]
for f,ns in names.items():
    im=Image.open('source/gemini_ruins_'+f[1]+'.jpg').convert('RGB'); a=np.asarray(im).astype(int)
    r,g,b=a[...,0],a[...,1],a[...,2]
    mag=(r-g>90)&(b-g>90)   # 洋紅背景(含 jpg 邊緣的粉色)
    H,W=mag.shape; ch,cw=H//2,W//3
    for k,n in enumerate(ns):
        y0,x0=(k//3)*ch,(k%3)*cw
        cell=a[y0:y0+ch,x0:x0+cw]; m=~mag[y0:y0+ch,x0:x0+cw]
        m=ndimage.binary_opening(m,iterations=1)
        lab,nl=ndimage.label(m); s=ndimage.sum(m,lab,range(1,nl+1)); keep=np.isin(lab,[i+1 for i,v in enumerate(s) if v>=40]); m=keep
        ys,xs=np.where(m); y1,y2,x1,x2=ys.min(),ys.max()+1,xs.min(),xs.max()+1
        y1-=y1%F; x1-=x1%F
        c=cell[y1:y2,x1:x2]; mm=m[y1:y2,x1:x2]
        h,w=(c.shape[0]//F),(c.shape[1]//F); c=c[:h*F,:w*F]; mm=mm[:h*F,:w*F]
        blk=c.reshape(h,F,w,F,3).transpose(0,2,1,3,4).reshape(h,w,F*F,3)
        bm=mm.reshape(h,F,w,F).transpose(0,2,1,3).reshape(h,w,F*F)
        alpha=bm.mean(2)>0.5
        cnt=np.maximum(bm.sum(2,keepdims=True),1)
        col=(blk*bm[...,None]).sum(2)/cnt   # 只平均前景像素, 不混到洋紅
        rgba=np.zeros((h,w,4),np.uint8); rgba[...,:3]=np.clip(col,0,255); rgba[...,3]=alpha*255
        c3=rgba[...,:3].astype(int); tint=(c3[...,0]-c3[...,1]>25)&(c3[...,2]-c3[...,1]>25)&alpha
        edge=alpha&~ndimage.binary_erosion(alpha)
        rgba[tint&edge,3]=0  # 邊上帶洋紅的像素去掉
        alpha=rgba[...,3]>0
        c3=rgba[...,:3].astype(int); tint=(c3[...,0]-c3[...,1]>25)&(c3[...,2]-c3[...,1]>25)&alpha
        rgba[tint,2]=np.minimum(rgba[tint,1]+5,255)  # 裡面殘留的洋紅色偏拿掉
        img=Image.fromarray(rgba,'RGBA')
        q=img.convert('RGB').quantize(28,method=Image.Quantize.MEDIANCUT).convert('RGB')
        res=Image.fromarray(np.dstack([np.asarray(q),rgba[...,3]]),'RGBA')
        res.save(f'ruin_{n}.png'); out.append((n,res.size))
print(out)
