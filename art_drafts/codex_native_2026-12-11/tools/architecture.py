"""Architecture and crafted props drawn with native pixel geometry.

The roofs, masonry and woodwork share material construction, while each subject
has its own silhouette and defining details. There is no image resampling.
"""
import math
from pixel_core import Canvas, rng, stone, wood, rgba

NAMES = set('''ruin_chapel ruin_hut ruin_barn ruin_burnt ruin_forge
ruin_gatehouse ruin_manor ruin_twostory ruin_windmill ruin_wall_arch
ruin_wall_window ruin_wall_barrels house_small house_stone well
campfire_lit campfire_out brazier torch_stand lantern_post candles
amphora_broken pillar_broken barrels crates cart_broken fence_broken
signpost beast_bones camp_abandoned shrine statue_broken graves scarecrow
woodpile haystack berry_basket cage chest'''.split())


def masonry(c, box, seed, charred=False):
    x0,y0,x1,y1 = map(round, box)
    rr=rng(seed)
    c.r(box, 'stone_d', 'ink')
    for row,y in enumerate(range(y0+1,y1-1,7)):
        start=x0-5 if row%2 else x0+1
        for x in range(start,x1-1,13):
            a,b=max(x0+1,x),min(x1-1,x+11)
            color=rr.choice(['stone','stone','stone_d'] if not charred else ['stone_d','night','stone_d'])
            c.r((a,y,b,min(y+5,y1-1)),color)
            if not charred and rr.random()<.65:
                c.l([(a,y),(b,y)],'stone_l')
    c.l([(x0,y0),(x0,y1)],'ink')


def ivy(c, x, y, length, seed):
    rr=rng(seed)
    for j in range(0,int(length),3):
        xx=round(x)+rr.choice([-2,-1,0,1,2])
        yy=round(y)+j
        c.l([(xx,yy),(xx+1,yy+4)],'green_d')
        c.p([(xx-3,yy),(xx,yy-1),(xx+1,yy+2),(xx-2,yy+3)],'green',None)
        if j%6==0: c.l([(xx-2,yy),(xx,yy)],'green_l')


def debris(c, w, h, seed, count=10):
    rr=rng(seed)
    for i in range(count):
        x=rr.randint(6,w-7); y=rr.randint(h-11,h-5)
        if i%3:
            stone(c,x,y,rr.randint(4,8),rr.randint(3,5))
        else:
            c.l([(x-2,y),(x+5,y-2)],'wood_d',2)
            c.l([(x-2,y-1),(x+3,y-3)],'wood_l')


def roof(c, x0, y0, x1, y1, material='slate', damage=False, seed='roof'):
    """Broad roof plane viewed from above; stepped individual shingles."""
    x0,y0,x1,y1=map(round,(x0,y0,x1,y1))
    inset=max(7,(x1-x0)//8)
    outer=[(x0+inset,y0),(x1-inset,y0),(x1,y1),(x0,y1)]
    base={'slate':'blue_d','thatch':'wood','wood':'wood_d'}[material]
    c.p(outer,base)
    rr=rng(seed)
    # Every tile is placed at final output resolution, inset within the roof.
    for row,y in enumerate(range(y0+3,y1-3,7)):
        f=(y-y0)/max(1,y1-y0)
        left=x0+round(inset*(1-f))+2
        right=x1-round(inset*(1-f))-2
        tile=9 if material!='thatch' else 4
        xx=left
        while xx<right-3:
            end=min(right,xx+tile)
            if material=='slate':
                fill=rr.choice(['blue_d','stone_d','stone','blue_d'])
                c.p([(xx,y),(end-1,y),(end-2,y+5),(xx+1,y+5)],fill,None)
                c.l([(xx+1,y),(end-2,y)],'blue' if xx<(x0+x1)//2 else 'stone')
                c.l([(xx+1,y+6),(end-2,y+6)],'night')
            elif material=='wood':
                c.r((xx,y,end-1,y+5),rr.choice(['wood','wood_d','wood']))
                c.l([(xx,y),(end-2,y)],'wood_l')
            else:
                c.l([(xx,y),(xx-1,y+6)],rr.choice(['sand','wood_l','gold']))
                c.dot(xx+1,y+3,'wood_d')
            xx+=tile+1
    c.l([(x0+inset,y0+1),(x1-inset,y0+1)],'stone_l' if material=='slate' else 'sand')
    c.l([(x0+1,y1-2),(x1-1,y1-2)],'wood_d',2)
    c.l([(x0,y1),(x1,y1)],'ink')
    if damage:
        px=x0+round((x1-x0)*.59); py=y0+round((y1-y0)*.30)
        hole=[(px,py),(px+13,py+5),(px+17,py-2),(x1-11,y1-16),
              (x1-3,y1-6),(px+2,y1-5),(px-7,y1-19),(px+2,y1-24)]
        c.p(hole,'night')
        c.l([(px+3,py+6),(x1-11,y1-8)],'wood',3)
        c.l([(px+3,py+5),(x1-11,y1-9)],'wood_l')
        c.l([(px-1,y1-19),(x1-16,y1-21)],'wood',3)
        c.l([(px-1,y1-20),(x1-16,y1-22)],'wood_l')
        c.l([(px+12,py+9),(px+12,y1-7)],'wood_d',2)
        c.l([(px+11,py+9),(px+11,y1-7)],'wood')
    # Small moss clusters with deliberately hard edges.
    if material=='slate' and y1-y0 > 30:
        for x,y in [(x0+inset+7,y0+9),(x0+12,y1-17)]:
            c.p([(x,y),(x+8,y-2),(x+6,y+2),(x+2,y+4),(x-1,y+3)],'green',None)
            c.l([(x,y),(x+6,y-1)],'green_l')


def door(c,x,y,w,h,pointed=False,double=False,broken=False):
    x,y,w,h=map(round,(x,y,w,h))
    if pointed:
        c.p([(x,y+6),(x+w//2,y),(x+w,y+6),(x+w,y+h),(x,y+h)],'stone_l')
        c.p([(x+2,y+7),(x+w//2,y+3),(x+w-2,y+7),(x+w-2,y+h),(x+2,y+h)],'wood_d')
    else:
        c.r((x-2,y-2,x+w+2,y+h),'stone_d','ink')
        wood(c,(x,y,x+w,y+h),True)
    for xx in range(x+3,x+w-1,4): c.l([(xx,y+7 if pointed else y+1),(xx,y+h-1)],'wood')
    c.l([(x+2,y+h//2),(x+w-2,y+h//2)],'ink')
    if double: c.l([(x+w//2,y+2),(x+w//2,y+h)],'ink',2)
    c.r((x+w-5,y+h//2-2,x+w-3,y+h//2),'gold')
    if broken:
        c.p([(x+2,y+3),(x+w//2,y+5),(x+w//2-3,y+h-3),(x-1,y+h-5)],'wood')
        c.l([(x+2,y+5),(x+1,y+h-6)],'wood_l')
    c.r((x-4,y+h+1,x+w+4,y+h+3),'stone','ink')
    c.l([(x-3,y+h+1),(x+w+3,y+h+1)],'stone_l')


def window(c,x,y,w=10,h=10,lit=False,shutter=False,broken=False):
    x,y,w,h=map(round,(x,y,w,h))
    c.r((x-1,y-1,x+w+1,y+h+1),'wood_d','ink')
    c.r((x,y,x+w,y+h),'night')
    if lit:
        c.r((x+1,y+1,x+w-1,y+h-1),'gold')
        c.r((x+1,y+1,x+w//2-1,y+h//2-1),'yellow')
    c.l([(x+w//2,y),(x+w//2,y+h)],'wood')
    c.l([(x,y+h//2),(x+w,y+h//2)],'wood')
    if shutter:
        wood(c,(x-3,y-1,x+2,y+h),True)
    if broken:
        c.l([(x+1,y+1),(x+4,y+4),(x+1,y+8)],'stone')
    c.r((x-2,y+h+1,x+w+2,y+h+2),'stone_l')


def chimney(c,x,y,h=24):
    masonry(c,(x,y,x+12,y+h),'chimney')
    c.p([(x-2,y-3),(x+10,y-5),(x+15,y-1),(x+2,y+1)],'stone_l')
    c.r((x+2,y-3,x+9,y-1),'night')
    c.l([(x+7,y+7),(x+4,y+11),(x+7,y+14)],'ink')


def building(name,w,h):
    c=Canvas(w,h)
    ruin=name.startswith('ruin_')
    if name=='ruin_gatehouse': return gatehouse(c)
    if name=='ruin_windmill': return windmill(c)
    if name.startswith('ruin_wall_'): return ruined_wall(c,name)
    if name=='ruin_burnt': return burnt(c)
    x0,x1=9,w-10; ye=round(h*.67); bottom=h-12
    if name=='ruin_twostory': ye=round(h*.51)
    if name=='ruin_manor': x0,x1=8,w-9
    if name in ('ruin_hut','house_small','ruin_barn','ruin_forge'):
        wood(c,(x0+5,ye-4,x1-5,bottom),True)
        c.l([(x0+6,ye+1),(x1-6,ye+1)],'wood_l')
    else: masonry(c,(x0+5,ye-5,x1-5,bottom),name)
    if name=='ruin_twostory':
        c.r((x0+7,ye+1,x1-7,ye+34),'cream','ink')
        for xx in (x0+8,(x0+x1)//2,x1-8): c.l([(xx,ye),(xx,ye+35)],'wood_d',3)
        c.l([(x0+8,ye+2),(w//2,ye+33),(x1-8,ye+2)],'wood',2)
        c.l([(x0+8,ye+35),(x1-8,ye+35)],'wood_d',3)
        window(c,24,ye+10,12,14,broken=True)
        window(c,w-38,ye+10,12,14,shutter=True)
    material='slate'
    if name in ('house_small','ruin_hut'): material='thatch'
    if name in ('ruin_barn','ruin_forge','house_stone'): material='wood'
    roof(c,x0,12 if h<120 else 14,x1,ye,material,ruin,name)
    if name=='ruin_manor':
        # Side wings have their own ridgelines, without exposed side walls.
        roof(c,8,30,43,ye+1,'slate',False,name+'west')
        roof(c,w-46,31,w-9,ye+2,'slate',True,name+'east')
        c.p([(w-44,19),(w-23,24),(w-25,32),(w-46,26)],'stone','ink')
        c.l([(w-43,20),(w-23,25)],'stone_l')
    elif name in ('house_small','house_stone','ruin_twostory'):
        chimney(c,w-35,12,21 if name!='ruin_twostory' else 27)
    if name=='ruin_chapel':
        door(c,w//2-12,ye+7,24,bottom-ye-9,True)
        window(c,w-33,ye+9,9,15,broken=True)
        # Cracked bell tower on the left: top and front, distinct from nave.
        tx=12; ty=40
        masonry(c,(tx,ty+13,tx+26,bottom-2),'bell')
        c.p([(tx-3,ty+13),(tx+13,ty-6),(tx+29,ty+13)],'blue_d')
        c.l([(tx-1,ty+12),(tx+13,ty-4)],'blue')
        c.r((tx+6,ty+24,tx+20,ty+43),'night','ink')
        c.p([(tx+13,ty+29),(tx+9,ty+34),(tx+8,ty+40),(tx+18,ty+40),(tx+17,ty+34)],'gold')
        c.l([(tx+13,ty+23),(tx+13,ty+30)],'wood')
        c.l([(tx+18,ty+49),(tx+15,ty+57),(tx+20,ty+64),(tx+15,ty+74)],'ink')
        ivy(c,tx+2,ty+49,38,name)
    elif name=='ruin_forge':
        # Open workshop bay; visible anvil and an extinguished stone furnace.
        c.r((x0+11,ye+1,x1-11,bottom-2),'night')
        for xx in (x0+8,x1-10): wood(c,(xx,ye,xx+4,bottom),True)
        masonry(c,(w-43,ye+4,w-22,bottom-2),'furnace',True)
        c.e((w-40,ye+9,w-25,ye+21),'ink',None)
        c.p([(31,bottom-17),(48,bottom-17),(52,bottom-21),(56,bottom-21),(53,bottom-12),(40,bottom-12),(39,bottom-5),(30,bottom-5),(34,bottom-13),(26,bottom-14)],'stone','ink')
        c.l([(31,bottom-17),(48,bottom-17)],'stone_l')
        c.r((w-39,13,w-25,ye+11),'stone_d','ink')
        chimney(c,w-40,11,41)
        c.l([(21,bottom+5),(34,bottom+1)],'wood_l',2)
        c.r((28,bottom,34,bottom+3),'stone_d','ink')
    elif name=='ruin_barn':
        door(c,w//2-24,ye+2,48,bottom-ye-3,False,True,True)
        c.l([(w//2+2,ye+4),(w//2+20,bottom-3)],'wood_l')
        for x in range(w//2+17,w-15,4): c.l([(x,ye-5),(x-3,ye+2)],'sand')
    elif name=='ruin_manor':
        door(c,w//2-14,ye+4,28,bottom-ye-5,False,True)
        for x in [21,40,w-53,w-34]: window(c,x,ye+6,9,12,broken=True)
    elif name=='ruin_twostory':
        door(c,w//2-10,ye+39,20,bottom-ye-41)
    else:
        door(c,w//2-10,ye+4,20,bottom-ye-5,False,False,ruin)
        window(c,x0+14,ye+7,11,10,lit=not ruin,shutter=ruin)
        if not ruin: window(c,x1-25,ye+7,11,10,lit=True)
        if name=='house_stone': lantern(c,w//2+18,ye+6,8,12)
    if ruin:
        ivy(c,x1-9,ye+1,bottom-ye-3,name+'ivy')
        debris(c,w,h,name,10)
    else:
        c.p([(x0+5,bottom+3),(x0+10,bottom-1),(x0+14,bottom+3)],'green',None)
        c.p([(x1-12,bottom+3),(x1-8,bottom-3),(x1-4,bottom+3)],'green',None)
    return c.im


def gatehouse(c):
    w,h=c.w,c.h
    # Upper connecting wall walk has top-facing paving and ragged parapets.
    masonry(c,(16,50,w-17,h-16),'gate facade')
    c.p([(14,43),(w-16,43),(w-12,60),(11,60)],'stone_l')
    for x in range(16,w-15,12):
        c.r((x,45,x+8,55),'stone','ink')
        c.l([(x+1,45),(x+7,45)],'stone_l')
    for tx in (9,w-43):
        masonry(c,(tx,27,tx+32,h-16),'tower'+str(tx))
        c.p([(tx-2,19),(tx+29,19),(tx+35,30),(tx-3,30)],'stone_l')
        c.r((tx+3,25,tx+26,39),'stone_d','ink')
        for xx in (tx-2,tx+10,tx+24):
            c.r((xx,17,xx+9,29),'stone','ink')
            c.l([(xx+1,18),(xx+7,18)],'stone_l')
        c.r((tx+13,58,tx+17,77),'night','ink')
        c.l([(tx+3,87),(tx+8,92),(tx+5,99)],'ink')
    x=w//2-22;y=75;b=h-17
    c.p([(x,y+18),(x+4,y+6),(x+14,y),(x+30,y),(x+40,y+7),(x+44,y+18),(x+44,b),(x,b)],'night')
    # Arch voussoirs frame the transparent gateway interior.
    c.l([(x-2,b),(x-2,y+17),(x+3,y+5),(x+13,y-2),(x+31,y-2),(x+42,y+6),(x+46,y+17),(x+46,b)],'stone_l',3)
    for xx,yy in [(x+2,y+6),(x+13,y-1),(x+26,y-1),(x+39,y+6)]:
        c.l([(xx,yy),(xx+2,yy+4)],'stone_d')
    wood(c,(x+2,y+20,x+17,b),True)
    c.p([(x+29,y+19),(x+42,y+23),(x+38,b),(x+27,b-5)],'wood')
    c.l([(x+4,y+24),(x+15,b-5)],'wood_l')
    ivy(c,19,34,75,'gateivy')
    debris(c,w,h,'gatedebris',13)
    return c.im


def burnt(c):
    w,h=c.w,c.h
    x0,x1=12,w-13; top=24; floor=h-28
    # Interior floor is exposed; broken perimeter walls visibly encircle it.
    c.p([(x0+4,top),(x1-7,top),(x1,floor),(x0,floor)],'night')
    for y in range(top+6,floor,6): c.l([(x0+6,y),(x1-5,y)],'wood_d')
    masonry(c,(x0+3,top,x1-3,top+13),'burntback',True)
    masonry(c,(x0,floor-6,x1,h-13),'burntfront',True)
    for xx,yy in [(x0,top+7),(x1-9,top+3)]:
        masonry(c,(xx,yy,xx+9,floor),'burntside',True)
    c.p([(x0+4,top+13),(x0+12,top+17),(x0+16,floor-10),(x0+8,floor-7)],'wood_d')
    c.l([(x0+7,top+16),(x0+11,floor-11)],'stone_d')
    c.l([(x0+16,top+20),(x1-7,floor-10)],'ink',5)
    c.l([(x0+16,top+19),(x1-7,floor-11)],'wood_d')
    c.l([(x1-5,top+17),(x0+18,floor-2)],'ink',4)
    rr=rng('ashfloor')
    for _ in range(28):
        x=rr.randrange(x0+19,x1-12);y=rr.randrange(top+17,floor-7)
        c.r((x,y,x+3,y+1),rr.choice(['stone_d','soil','wood_d']))
    c.r((w//2-10,floor-3,w//2+10,h-13),'night','ink')
    c.l([(w//2-13,floor-4),(w//2-13,h-13)],'stone',2)
    c.l([(w//2+13,floor-4),(w//2+13,h-13)],'stone_d',2)
    # Sparse opaque smoke segments, not blurred/semitransparent smoke.
    c.l([(w//2+16,24),(w//2+12,20),(w//2+17,15),(w//2+16,10)],'stone_d')
    c.l([(w//2+19,19),(w//2+21,16)],'stone')
    debris(c,w,h,'burnt',13)
    return c.im


def windmill(c):
    w,h=c.w,c.h;cx=w//2
    c.p([(cx-20,55),(cx+20,55),(cx+27,h-18),(cx+13,h-11),(cx-17,h-11),(cx-26,h-18)],'stone_d')
    masonry(c,(cx-18,65,cx+19,h-15),'mill')
    c.p([(cx-28,64),(cx-12,26),(cx,20),(cx+12,28),(cx+27,64)],'wood_d')
    for y in range(32,64,6):
        xx=max(4,(y-22)//2)
        c.l([(cx-xx,y),(cx+xx,y)],'wood')
        c.l([(cx-xx+1,y-1),(cx-1,y-1)],'wood_l')
    c.l([(cx,23),(cx,61)],'wood_l')
    door(c,cx-8,h-40,16,24,True)
    # Four lattice sails, with the lower-right one snapped short.
    hub=(cx,65)
    for dx,dy,length in [(-1,-1,44),(1,-1,43),(-1,1,42),(1,1,25)]:
        ex,ey=cx+dx*length,65+dy*length
        c.l([hub,(ex,ey)],'ink',5)
        c.l([(cx+dx*5,65+dy*5),(ex,ey)],'wood_l',3)
        for step in range(11,length-1,7):
            x,y=cx+dx*step,65+dy*step
            c.l([(x-dy*5,y+dx*5),(x+dy*5,y-dx*5)],'wood',2)
            if step+7<length:
                c.l([(x-dy*5,y+dx*5),(x+dx*7-dy*5,y+dy*7+dx*5)],'wood_d')
                c.l([(x+dy*5,y-dx*5),(x+dx*7+dy*5,y+dy*7-dx*5)],'wood_d')
    c.e((cx-5,60,cx+5,70),'wood_d')
    c.e((cx-2,62,cx+2,66),'gold')
    c.l([(cx+25,90),(cx+34,99),(cx+31,112)],'wood',3)
    ivy(c,cx-17,h-45,26,'millivy')
    debris(c,w,h,'millrubble',8)
    return c.im


def ruined_wall(c,name):
    w,h=c.w,c.h; x0,x1=7,w-8; y0=round(h*.32); y1=h-13
    masonry(c,(x0,y0+9,x1,y1),name)
    c.p([(x0-1,y0+8),(x0+5,y0-4),(x0+18,y0-3),(x0+23,y0+2),
         (x0+42,y0-1),(x0+47,y0+4),(x1-8,y0-1),(x1+1,y0+7)],'stone_l')
    for xx in range(x0+7,x1-3,15): c.l([(xx,y0+1),(xx-3,y0+8)],'stone')
    if name=='ruin_wall_arch':
        x=w//2-14;y=y0+13
        c.p([(x,y1),(x,y+7),(x+4,y),(x+13,y-4),(x+23,y),(x+28,y+7),(x+28,y1)],None,None)
        c.l([(x-2,y1),(x-2,y+7),(x+3,y-2),(x+13,y-6),(x+25,y-2),(x+30,y+7),(x+30,y1)],'ink',2)
        c.l([(x-3,y+5),(x+1,y-3),(x+12,y-8)],'stone_l',2)
    elif name=='ruin_wall_window':
        c.r((w//2-12,y0+14,w//2+12,y1-7),'night','ink')
        c.r((w//2-9,y0+16,w//2+9,y1-10),None)
        c.r((w//2-15,y1-8,w//2+15,y1-5),'stone_l','ink')
        ivy(c,x1-5,y0+6,33,'wallivy')
    else:
        barrel(c,23,h-31,18,24)
        barrel(c,43,h-27,16,20,True)
        crate(c,62,h-25,20,19)
    debris(c,w,h,name,7)
    return c.im


def flame(c,x,y,w,h):
    c.p([(x-w//2,y),(x-w//2+1,y-h//3),(x-w//4,y-h//2),
         (x-1,y-h),(x+2,y-h*2//3),(x+w//3,y-h*3//4),
         (x+w//2,y-h//3),(x+w//2-2,y)],'orange')
    c.p([(x-w//3,y-1),(x-1,y-h*2//3),(x+1,y-h//3),(x+w//4,y-2)],'yellow',None)
    c.p([(x-2,y-1),(x,y-h//3),(x+2,y-1)],'white',None)


def lantern(c,x,y,w,h):
    c.r((x+1,y+3,x+w-1,y+h-2),'gold','ink')
    c.r((x+3,y+4,x+w-3,y+h-3),'yellow')
    c.l([(x+w//2,y+3),(x+w//2,y+h-2)],'wood_d')
    c.p([(x-1,y+3),(x+w//2,y),(x+w+1,y+3)],'stone_d')
    c.l([(x+1,y+h-1),(x+w-1,y+h-1)],'stone')


def barrel(c,x,y,w,h,broken=False):
    """x,y = centre of top ellipse."""
    x,y,w,h=map(round,(x,y,w,h));r=w//2
    c.p([(x-r,y),(x-r-1,y+h//2),(x-r+2,y+h-3),
         (x,y+h),(x+r-2,y+h-3),(x+r+1,y+h//2),(x+r,y)],'wood')
    for xx in range(x-r+3,x+r,4): c.l([(xx,y+3),(xx,y+h-3)],'wood_d')
    c.l([(x-r+2,y+4),(x-r+2,y+h-4)],'wood_l')
    for yy in [y+h//3,y+h*3//4]:
        c.l([(x-r,yy),(x+r,yy)],'ink',3)
        c.l([(x-r+2,yy-1),(x+r-2,yy-1)],'stone')
    c.e((x-r,y-5,x+r,y+5),'wood_l')
    for yy in (y-2,y+1): c.l([(x-r+3,yy),(x+r-3,yy)],'wood')
    c.e((x-2,y-1,x+1,y+1),'wood_d')
    if broken:
        c.l([(x+1,y+4),(x+3,y+9),(x,y+15)],'ink',2)
        c.p([(x+r-5,y-4),(x+r+1,y-3),(x+r-1,y+2)],'night',None)


def crate(c,x,y,w,h):
    x,y,w,h=map(round,(x,y,w,h))
    wood(c,(x,y,x+w,y+h))
    c.p([(x,y),(x+4,y-6),(x+w-2,y-6),(x+w,y)],'wood_l')
    for xx in range(x+4,x+w,5): c.l([(xx,y-4),(xx,y-1)],'wood')
    c.l([(x+2,y+2),(x+w-2,y+h-2)],'wood_l',3)
    c.l([(x+w-2,y+2),(x+2,y+h-2)],'wood_l',3)
    for xx,yy in [(x+2,y+2),(x+w-2,y+2),(x+2,y+h-2),(x+w-2,y+h-2)]: c.dot(xx,yy,'ink')


def campfire(c,lit,cx=None,cy=None,radius=None):
    cx=c.w//2 if cx is None else cx;cy=c.h*2//3 if cy is None else cy
    radius=min(c.w//3,16) if radius is None else radius
    c.e((cx-radius,cy-radius//2,cx+radius,cy+radius//2),'soil')
    for i in range(8):
        a=i*math.tau/8
        x=cx+round(math.cos(a)*radius);y=cy+round(math.sin(a)*radius*.55)
        stone(c,x,y,6,4)
    c.l([(cx-radius+4,cy-4),(cx+radius-4,cy+5)],'ink',5)
    c.l([(cx-radius+4,cy-5),(cx+radius-4,cy+4)],'wood' if lit else 'stone_d',3)
    c.l([(cx-radius+4,cy+5),(cx+radius-4,cy-4)],'ink',5)
    c.l([(cx-radius+4,cy+4),(cx+radius-4,cy-5)],'wood_l' if lit else 'stone',2)
    if lit:
        flame(c,cx,cy-2,16,23)
        c.dot(cx-4,cy-29,'orange');c.dot(cx+8,cy-23,'yellow')


def props(name,w,h):
    c=Canvas(w,h);cx=w//2;cy=h//2
    if name=='well':
        c.e((11,45,w-12,h-7),'stone_d')
        for x in range(14,w-13,9): c.l([(x,56),(x+1,h-11)],'ink')
        c.e((10,42,w-11,64),'stone_l')
        c.e((15,46,w-16,59),'night')
        c.l([(14,59),(23,62),(40,62),(49,58)],'stone')
        wood(c,(13,22,17,60),True);wood(c,(47,22,51,60),True)
        roof(c,5,7,w-6,33,'wood',False,name)
        c.l([(18,38),(46,38)],'wood_l',3)
        c.l([(37,38),(37,52)],'sand')
        c.r((32,52,41,60),'wood','ink');c.e((32,50,41,54),'wood_l')
        c.l([(46,37),(54,37),(54,43)],'stone_d',2)
        ivy(c,14,58,12,'wellmoss')
    elif name.startswith('campfire_'):
        campfire(c,name.endswith('lit'))
    elif name=='brazier':
        for dx in [-8,0,8]: c.l([(cx+dx//2,30),(cx+dx,44)],'ink',3)
        c.e((5,22,27,34),'stone_d')
        c.e((5,18,27,27),'ink')
        c.l([(7,26),(12,29),(23,27)],'stone')
        flame(c,cx,24,17,21)
        c.l([(8,24),(12,32),(22,32),(25,24)],'stone_d',2)
    elif name=='torch_stand':
        wood(c,(6,16,9,h-5),True)
        c.r((4,16,11,24),'sand','ink')
        for y in (17,20,23): c.l([(5,y),(10,y)],'wood_d')
        flame(c,8,18,11,15)
        c.l([(4,h-5),(11,h-5)],'soil')
    elif name=='lantern_post':
        wood(c,(7,8,11,h-5),True);wood(c,(7,8,26,12))
        c.p([(11,22),(11,13),(21,13)],'wood_d')
        c.l([(23,12),(23,20)],'ink')
        lantern(c,17,20,12,20)
        c.r((5,h-7,13,h-4),'stone','ink')
    elif name=='candles':
        c.e((3,18,29,28),'stone_d')
        c.l([(6,20),(14,18),(26,21)],'stone')
        for x,y,hh in [(6,10,13),(13,8,16),(21,13,12),(25,17,8)]:
            c.r((x,y,x+3,y+hh),'cream','ink')
            c.l([(x+1,y+1),(x+1,y+hh-1)],'white')
            c.l([(x+3,y+3),(x+4,y+6)],'cream')
            flame(c,x+1,y-1,3,5)
    elif name=='amphora_broken':
        c.p([(7,10),(14,7),(22,10),(24,17),(21,23),(13,25),(6,20)],'wood_l')
        c.p([(7,10),(12,12),(12,20),(7,19)],'sand',None)
        c.p([(19,8),(24,9),(21,12),(24,15),(20,18),(17,13)],'wood_d')
        c.l([(8,11),(5,8),(2,11),(5,16)],'wood',2)
        c.p([(24,23),(29,24),(26,28)],'wood_l')
        c.p([(5,25),(9,26),(7,29)],'wood')
    elif name=='pillar_broken':
        c.p([(8,12),(26,10),(30,16),(26,25),(8,27)],'stone')
        c.p([(32,11),(54,10),(58,15),(54,24),(32,25),(35,19)],'stone_d')
        for y in (14,19):
            c.l([(10,y),(26,y-1)],'stone_l')
            c.l([(36,y),(53,y-1)],'stone')
        c.r((4,10,10,29),'stone_d','ink');c.r((3,8,11,13),'stone_l','ink')
        c.r((53,8,60,27),'stone','ink');c.r((51,7,61,11),'stone_l','ink')
        ivy(c,31,17,10,name)
    elif name=='barrels':
        barrel(c,15,16,20,26);barrel(c,34,24,17,18)
    elif name=='crates':
        crate(c,4,26,20,17);crate(c,25,27,18,16);crate(c,16,11,19,16)
    elif name=='cart_broken':
        c.e((9,26,29,49),'wood_d');c.e((13,30,25,45),'night')
        c.l([(14,29),(25,46)],'wood_l',2);c.l([(13,44),(25,31)],'wood',2)
        c.p([(17,14),(59,10),(69,33),(24,41)],'wood_d')
        for y in range(16,35,5): c.l([(23,y),(59,y-4)],'wood_l')
        c.l([(18,14),(24,40),(68,32),(62,16)],'ink',3)
        c.l([(20,13),(25,37),(65,30)],'wood_l',2)
        c.p([(21,14),(17,6),(38,4),(46,7),(58,2),(61,10)],'wood')
        c.l([(22,9),(37,7)],'wood_l')
        c.l([(54,34),(69,46)],'wood_d',4);c.l([(53,33),(70,45)],'wood_l')
        c.l([(67,47),(74,44)],'wood',3)
    elif name=='fence_broken':
        for x in [7,29,54]:
            wood(c,(x,10,x+4,34),True)
            c.p([(x,10),(x+2,7),(x+5,10)],'wood_l')
        wood(c,(7,14,56,18))
        c.p([(10,25),(30,23),(29,27),(10,29)],'wood')
        c.p([(36,23),(55,27),(55,31),(38,29),(33,31)],'wood')
        c.l([(38,24),(54,28)],'wood_l')
    elif name=='signpost':
        wood(c,(14,8,18,44),True)
        c.p([(3,9),(23,9),(28,13),(23,17),(3,17)],'wood')
        c.p([(3,9),(23,9),(26,12),(3,12)],'wood_l',None)
        c.p([(4,23),(9,19),(28,19),(28,27),(9,27)],'wood_d')
        c.l([(8,20),(27,20)],'wood_l')
        c.dot(16,13,'ink');c.dot(16,24,'ink')
    elif name=='beast_bones':
        # A rib cage recedes along the horizontal spine toward a horned skull.
        c.l([(20,43),(75,31),(87,35)],'ink',6)
        c.l([(20,42),(75,30),(87,34)],'cream',4)
        for i in range(7):
            x=28+i*7;y=42-i*2;span=13+(5-abs(i-3))*2
            c.l([(x,y),(x-6,y-span//2),(x-8,y-span),(x-3,y-span-4)],'ink',5)
            c.l([(x,y),(x-6,y-span//2),(x-8,y-span),(x-3,y-span-4)],'stone_l',3)
            c.l([(x,y+2),(x-2,y+14),(x-8,y+19),(x-12,y+16)],'ink',5)
            c.l([(x,y+2),(x-2,y+14),(x-8,y+19),(x-12,y+16)],'cream',3)
            c.r((x-1,y-2,x+2,y+2),'white')
        c.p([(83,25),(96,24),(104,32),(103,43),(95,48),(83,42),(79,34)],'stone_l')
        c.p([(83,26),(91,26),(96,33),(94,39),(84,37)],'cream',None)
        c.e((91,29,97,35),'night')
        c.r((98,39,103,42),'night')
        for yy,dy in [(27,-1),(43,1)]:
            c.l([(84,yy),(77,yy+dy*8),(69,yy+dy*10),(64,yy+dy*5)],'ink',6)
            c.l([(84,yy-1),(77,yy+dy*8-1),(69,yy+dy*10-1),(64,yy+dy*5-1)],'cream',4)
        for x,y in [(21,58),(41,67),(60,63)]:
            c.l([(x,y),(x-2,y-7),(x+1,y-2),(x+5,y-8)],'green',2)
    elif name=='camp_abandoned':
        c.p([(5,35),(18,9),(35,14),(44,39),(25,46)],'wood_d')
        c.p([(5,35),(18,9),(25,39),(25,46)],'sand')
        c.p([(18,9),(35,14),(44,39),(25,39)],'wood_l')
        c.p([(12,32),(18,19),(22,40),(14,41)],'night')
        c.p([(32,20),(36,28),(31,31),(36,34),(28,32)],'night',None)
        c.l([(17,9),(25,42)],'cream')
        c.l([(6,34),(2,43)],'sand');c.l([(44,39),(52,44)],'sand')
        c.e((34,43,55,54),'soil')
        for x,y in [(36,46),(40,43),(48,43),(54,47),(49,53),(39,53)]: stone(c,x,y,5,3)
        c.l([(39,46),(49,50)],'ink',3);c.l([(39,51),(49,46)],'stone_d',2)
        c.r((6,48,25,57),'green_d','ink');c.e((5,48,12,58),'green')
        c.l([(13,49),(24,49)],'green_l')
    elif name=='shrine':
        masonry(c,(7,17,25,40),'shrine')
        c.r((11,22,21,34),'night','ink')
        roof(c,3,4,29,19,'slate',False,name)
        c.r((4,40,28,44),'stone_d','ink');c.l([(5,40),(26,40)],'stone_l')
        c.e((10,33,23,39),'stone_l');c.e((12,33,21,36),'wood_d')
        c.dot(16,35,'gold');ivy(c,8,24,15,name)
    elif name=='statue_broken':
        c.r((5,39,27,44),'stone_d','ink');c.r((7,36,25,40),'stone_l','ink')
        c.p([(11,17),(20,17),(24,35),(9,35)],'stone')
        c.p([(11,19),(15,20),(13,34),(9,35)],'stone_l',None)
        c.l([(18,21),(19,33)],'stone_d',2)
        c.p([(10,17),(8,23),(4,24),(5,28),(11,27)],'stone')
        c.p([(20,17),(25,22),(26,29),(22,29)],'stone_d')
        c.r((13,12,19,18),'stone','ink')
        c.p([(12,12),(15,10),(18,12),(20,11),(20,14),(12,14)],'stone_l')
        c.l([(19,25),(15,28),(18,31)],'ink')
        ivy(c,10,26,9,name)
        stone(c,27,40,5,4)
    elif name=='graves':
        for x,y,ww,hh in [(8,14,13,18),(26,7,14,21),(41,22,16,18)]:
            c.e((x-2,y+hh-2,x+ww+3,y+hh+4),'soil',None)
            c.p([(x,y+4),(x+3,y),(x+ww-3,y),(x+ww,y+4),(x+ww,y+hh),(x,y+hh)],'stone')
            c.l([(x+2,y+4),(x+2,y+hh-2)],'stone_l')
            c.l([(x+ww//2,y+5),(x+ww//2,y+13)],'stone_d')
            c.l([(x+4,y+8),(x+ww-4,y+8)],'stone_d')
        wood(c,(11,30,14,44),True);wood(c,(6,33,20,36))
    elif name=='scarecrow':
        wood(c,(15,8,17,45),True);wood(c,(4,19,29,22))
        c.p([(10,16),(21,16),(24,22),(27,25),(23,28),(20,24),(22,36),(18,34),(14,37),(11,33),(8,35),(11,24),(7,27),(4,23)],'red_d')
        c.l([(11,18),(8,23),(6,23)],'red')
        c.p([(11,6),(20,6),(22,14),(17,18),(11,14)],'sand')
        c.r((9,8,23,11),'gold','ink')
        c.p([(7,8),(13,4),(20,4),(26,8)],'sand')
        c.dot(14,12,'ink');c.dot(19,12,'ink')
        c.l([(13,15),(18,15)],'wood_d')
        for x in [10,14,19,22]: c.l([(x,33),(x-2,38)],'sand')
    elif name=='woodpile':
        for row in range(3):
            for col in range(3-row):
                x=9+col*13+row*6;y=26-row*6
                c.p([(x-5,y-3),(x+2,y-11),(x+11,y-10),(x+5,y+2)],'wood_d')
                c.l([(x-3,y-4),(x+4,y-10)],'wood_l')
                c.e((x-6,y-3,x+5,y+4),'wood_l');c.e((x-3,y-1,x+2,y+2),'wood')
                c.dot(x,y,'sand')
    elif name=='haystack':
        c.p([(5,37),(8,19),(16,9),(27,7),(37,16),(40,28),(44,35),(38,41),(15,43)],'wood_l')
        rr=rng(name)
        for _ in range(90):
            x=rr.randrange(10,38);y=rr.randrange(17,38)
            if (x-24)**2/240+(y-27)**2/280<1:
                c.l([(x,y),(x-2,y+4)],rr.choice(['sand','gold','wood','wood_l']))
        c.l([(10,30),(20,33),(35,32),(39,29)],'wood_d',2)
        c.l([(9,15),(17,9),(27,8)],'sand')
    elif name=='berry_basket':
        c.p([(2,7),(13,7),(12,13),(4,14)],'wood')
        for y in (9,11): c.l([(4,y),(12,y)],'wood_l')
        for x in (5,8,11): c.l([(x,8),(x,12)],'wood_d')
        c.e((2,4,13,9),'wood_d')
        c.l([(4,5),(5,2),(11,2),(12,5)],'sand')
        for x,y in [(4,6),(7,5),(10,6),(6,7),(9,7)]:
            c.r((x,y,x+1,y+1),'red');c.dot(x,y,'pink')
    elif name=='cage':
        # Empty alpha interior: a character can be rendered behind these bars.
        c.p([(5,19),(13,8),(36,8),(43,19),(37,25),(11,25)],None,'stone_d')
        c.e((6,8,42,25),None,'stone')
        c.l([(6,17),(6,52),(13,57),(37,57),(42,52),(42,17)],'ink',3)
        c.l([(7,17),(7,51),(13,56),(37,56),(41,51),(41,17)],'stone')
        for x in range(12,40,6):
            c.l([(x,23),(x,54)],'ink',3)
            c.l([(x,23),(x,54)],'stone')
            c.l([(x,22),(24,8)],'stone_d')
        c.l([(10,24),(38,24)],'stone',2)
        c.l([(8,49),(40,49)],'stone',2)
        c.l([(17,25),(17,53),(33,53),(33,25)],'stone_l')
        c.e((27,35,33,41),'gold');c.r((27,38,33,44),'gold','ink');c.dot(30,40,'ink')
    elif name=='chest':
        c.r((4,15,28,27),'wood','ink')
        c.p([(4,15),(5,9),(10,5),(23,5),(28,10),(28,15)],'wood_l')
        for x in (8,13,18,23): c.l([(x,7),(x,14)],'wood')
        for y in (19,23):c.l([(6,y),(26,y)],'wood_d')
        for x in (8,23):
            c.r((x,9,x+2,26),'stone_d','ink');c.l([(x,9),(x,24)],'stone')
        c.l([(5,15),(27,15)],'ink',2)
        c.r((14,14,19,21),'gold','ink');c.dot(16,17,'ink')
    else:
        raise ValueError(name)
    return c.im


def render(name,w,h,frame=0):
    if name not in NAMES: raise ValueError(name)
    if name.startswith(('ruin_','house_')): return building(name,w,h)
    return props(name,w,h)
