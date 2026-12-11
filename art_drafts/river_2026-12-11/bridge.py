# 橋: 從 Gemini 河流變化款第 11 格 (橫河上的直橋) 挖出來, 可以拉長、加寬成任意大小 (重複中間的木板, 不是放大, 像素不變形)
# 用法: from bridge import make_bridge; make_bridge(寬, 長)  -> RGBA, 32x32 粗細
import os
import numpy as np
from PIL import Image
HERE=os.path.dirname(os.path.abspath(__file__))+'/'
F=3
def _base():
    a=np.asarray(Image.open(HERE+'source/gemini_river_variants.jpg').convert('RGB').crop((669,635,771,807))).astype(int)
    r,g,b=a[...,0],a[...,1],a[...,2]
    keep=~((b>r+15)|((g>r+6)&(g>b+18)))                         # 去掉橋旁邊露出來的水和草
    h,w=a.shape[0]//F,a.shape[1]//F; a=a[:h*F,:w*F]; keep=keep[:h*F,:w*F]
    rgb=a.reshape(h,F,w,F,3).mean((1,3)); al=keep.reshape(h,F,w,F).mean((1,3))>0.5
    pal=Image.open(HERE+'../grass_2026-12-11/palette.png')
    rgb=np.asarray(Image.fromarray(rgb.astype(np.uint8)).quantize(palette=pal,dither=Image.Dither.NONE).convert('RGB'))
    return np.dstack([rgb,al*255]).astype(np.uint8)
BASE=_base()
def _period(prof,lo=6,hi=13):  # 木板的重複間距 (亮度的自相關最大; 一片木板約 9~10 像素)
    p=prof-prof.mean(); best=max(range(lo,hi),key=lambda k:(p[:-k]*p[k:]).mean()); return best
def _stretch(a,n,axis):  # 把中間一段 (剛好一個週期) 重複, 長度變成 n
    L=a.shape[axis]
    if n<=L: return a
    prof=a[...,:3].mean(2).mean(1-axis) if axis==0 else a[...,:3].mean(2).mean(0)
    P=_period(prof); m=L//2-P//2
    head,mid,tail=np.split(a,[m,m+P],axis=axis)
    reps=int(np.ceil((n-L)/P))+1
    out=np.concatenate([head]+[mid]*reps+[tail],axis=axis)
    cut=out.shape[axis]-n; s=out.shape[axis]//2
    return np.delete(out,range(s,s+cut),axis=axis)
def make_bridge(width,length):
    return Image.fromarray(_stretch(_stretch(BASE,int(length),0),int(width),1),'RGBA')
if __name__=='__main__':
    print(BASE.shape); make_bridge(70,96).save(HERE+'tiles/bridge_demo.png')
