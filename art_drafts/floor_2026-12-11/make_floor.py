# Gemini 廢墟石板地 12 格 -> 32x32 粗細的「地板貼片」(把四周的草挖掉, 只留石板, 疊在草地上用)
import os
from PIL import Image
import numpy as np
from scipy import ndimage
im=np.asarray(Image.open('source/gemini_ruin_floor.jpg').convert('RGB')).astype(int)
xs=[(4,286),(291,573),(578,860),(865,1147)]; ys=[(4,285),(291,572),(578,859)]
NAMES=['square','cracked','mossy','grassy','broken','round_plaza','cobble','rubble','column','steps','leaves',None]  # 最後一格只有幾顆石頭, 和草分不乾淨, 不用
F=3; os.makedirs('tiles',exist_ok=True)
for k,n in enumerate(NAMES):
    if n is None: continue
    j,i=divmod(k,4); a=im[ys[j][0]+6:ys[j][1]-6,xs[i][0]+6:xs[i][1]-6]
    r,g,b=a[...,0],a[...,1],a[...,2]
    grass=(g>r+6)&(g>b+18)                                   # 草: 綠色 (青苔石板算石板)
    m=~grass
    m=ndimage.binary_opening(m,iterations=4)                  # 去掉細細的草葉和零星雜點 (石板塊比較粗)
    m=ndimage.binary_closing(m,iterations=4); m=ndimage.binary_fill_holes(m)   # 石縫裡的草也算石板
    lab,nl=ndimage.label(m); sizes=ndimage.sum(m,lab,range(1,nl+1))
    m=np.isin(lab,1+np.where(sizes>=max(60,sizes.max()*0.02))[0])  # 留大塊和散落的石頭, 去掉小雜點
    h,w=a.shape[0]//F,a.shape[1]//F; a=a[:h*F,:w*F]; mm=m[:h*F,:w*F]
    blk=a.reshape(h,F,w,F,3).transpose(0,2,1,3,4).reshape(h,w,F*F,3); bm=mm.reshape(h,F,w,F).transpose(0,2,1,3).reshape(h,w,F*F)
    al=bm.mean(2)>0.5; col=blk.mean(2)
    q=Image.fromarray(np.clip(col,0,255).astype(np.uint8)).quantize(28,method=Image.Quantize.MEDIANCUT).convert('RGB')
    out=Image.fromarray(np.dstack([np.asarray(q),al*255]).astype(np.uint8),'RGBA'); out=out.crop(out.getbbox())
    out.save(f'tiles/floor_{n}.png'); print(n,out.size)
