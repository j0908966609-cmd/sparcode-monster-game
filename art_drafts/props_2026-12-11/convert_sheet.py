# 洋紅背景的 Gemini 圖 -> 32x32 粗細的像素物件 (和 ruins 同一套: 3x3 合 1, 減色, 去洋紅邊)
import sys
from PIL import Image
import numpy as np
from scipy import ndimage
F=3
def convert(path,names,rows=1,dil=30,colors=24,F=F):  # F: 幾乘幾合成 1 像素 (原圖畫得大就用大一點)
    a=np.asarray(Image.open(path).convert('RGB')).astype(int)
    r,g,b=a[...,0],a[...,1],a[...,2]
    fg=~((r-g>90)&(b-g>90))
    fg=ndimage.binary_opening(fg,iterations=1)
    grp,n=ndimage.label(ndimage.binary_dilation(fg,iterations=dil))  # 靠很近的小石子算同一個
    boxes=ndimage.find_objects(grp)
    items=[(s,i+1) for i,s in enumerate(boxes) if (fg[s]&(grp[s]==i+1)).sum()>300]
    rowh=a.shape[0]/rows
    items.sort(key=lambda t:(int(((t[0][0].start+t[0][0].stop)/2)//rowh),t[0][1].start))
    assert len(items)==len(names),(path,len(items))
    for (sl,lab),name in zip(items,names):
        if name is None: continue   # 不要的 (例如凱昀不要的房子)
        m=fg&(grp==lab); ys,xs=np.where(m)
        y1,y2,x1,x2=ys.min(),ys.max()+1,xs.min(),xs.max()+1
        c=a[y1:y2,x1:x2]; mm=m[y1:y2,x1:x2]
        h,w=c.shape[0]//F,c.shape[1]//F; c=c[:h*F,:w*F]; mm=mm[:h*F,:w*F]
        blk=c.reshape(h,F,w,F,3).transpose(0,2,1,3,4).reshape(h,w,F*F,3)
        bm=mm.reshape(h,F,w,F).transpose(0,2,1,3).reshape(h,w,F*F)
        alpha=bm.mean(2)>0.5
        col=(blk*bm[...,None]).sum(2)/np.maximum(bm.sum(2,keepdims=True),1)
        rgba=np.zeros((h,w,4),np.uint8); rgba[...,:3]=np.clip(col,0,255); rgba[...,3]=alpha*255
        c3=rgba[...,:3].astype(int); tint=(c3[...,0]-c3[...,1]>25)&(c3[...,2]-c3[...,1]>25)&alpha
        rgba[tint&alpha&~ndimage.binary_erosion(alpha),3]=0
        alpha=rgba[...,3]>0; c3=rgba[...,:3].astype(int); tint=(c3[...,0]-c3[...,1]>25)&(c3[...,2]-c3[...,1]>25)&alpha
        rgba[tint,2]=np.minimum(rgba[tint,1]+5,255)
        q=Image.fromarray(rgba,'RGBA').convert('RGB').quantize(colors,method=Image.Quantize.MEDIANCUT).convert('RGB')
        out=Image.fromarray(np.dstack([np.asarray(q),rgba[...,3]]),'RGBA')
        bb=out.getbbox(); out=out.crop(bb) if bb else out
        out.save(name+'.png'); print(name,out.size)
convert('source/gemini_trees.jpg',['tree_s','tree_tall','tree_m','tree_l'],dil=4)
convert('source/gemini_props.jpg',['stones_s','stones_m','flagstones','pillar_broken','daisies','poppies','lavender','buttercups','clover','amphora','wildflowers','mossy_rock'],rows=3)
convert('source/gemini_grass.jpg',['grass_xs','grass_s','grass_low','grass_flower','grass_big','grass_patch','grass_tall','grass_weeds','bush_leafy','bush_round','bush_wide','bush_big'],rows=3)
# 光源: 原圖畫得大, 6x6 合 1 才是 32 格的粗細 (營火約一格寬)
convert('source/gemini_lights.jpg',['campfire_lit','campfire_out','torch_stand','torch_wall','lantern_post','oil_lamp','brazier','candles'],rows=2,F=6)
# 12/11 第二批 (凱昀: 房子不要, 其他導入). 原圖每格約 4~5 像素合 1
convert('source/gemini_village.webp',[None,None,'well','cart_broken'],rows=2,F=4,dil=10)
convert('source/gemini_nature.webp',['tree_pine','tree_dead','stump','bush_berry','mushrooms','herb'],rows=2,F=5,dil=10)
convert('source/gemini_misc.webp',['barrels','crates','fence_broken','signpost','ore_node'],rows=2,F=5,dil=10)
# 12/11 第三批: 荒野地標、資源、暗潮侵蝕 (大小之後在 compose.py 的 SIZE 統一)
convert('source/gemini_landmarks.webp',['beast_bones','camp_abandoned','shrine','statue_broken','graves','scarecrow'],rows=2,F=3,dil=10)
convert('source/gemini_resources.webp',['woodpile','stone_node','crystal_node','haystack','berry_basket','gold_node'],rows=2,F=4,dil=10)
convert('source/gemini_corrupt.webp',['corrupt_tree','corrupt_crystal','corrupt_pool','corrupt_rock','corrupt_bush','corrupt_totem'],rows=2,F=4,dil=10)
