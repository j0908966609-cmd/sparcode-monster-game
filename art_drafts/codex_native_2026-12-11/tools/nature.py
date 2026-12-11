"""Hand-directed native pixel drawings for vegetation, minerals and terrain.

All geometry is rasterised at its final size. Ground variants use frame=0..3.
Seams: ground_* all four sides (also across variants), road_dirt left/right,
river_v top/bottom. Every other object is an isolated transparent sprite.
"""
import math
from pixel_core import Canvas, PALETTE, rgba, rng, stone, crystal, wood

NAMES = set('''tree_round tree_pine tree_dead stump log_fallen bush_round bush_berry
grass_tuft flowers_red flowers_yellow mushrooms reeds rocks_small rock_big ore_node herb
grass_s grass_big grass_tall grass_weeds grass_flower grass_low grass_patch
bush_leafy bush_big bush_wide daisies wildflowers clover lavender lilypad stones_s stones_m
mossy_rock tree_m tree_l tree_tall tree_s stone_node crystal_node gold_node corrupt_tree
corrupt_crystal corrupt_rock corrupt_bush corrupt_totem corrupt_pool ground_plains ground_swamp
ground_ash road_dirt river_v bridge pond mud_pool ash_vent'''.split())


def leaf(c, x, y, rx, ry, light=True, corrupt=False):
    """A pointed leaf cluster, with a single stepped lit edge."""
    dark, mid, hi = ('night','purple','teal') if corrupt else ('green_d','green','green_l')
    c.p([(x-rx,y),(x-rx+2,y-ry//2),(x-2,y-ry),(x+rx//2,y-ry+1),
         (x+rx,y-ry//3),(x+rx-1,y+ry//3),(x+2,y+ry),(x-rx//2,y+ry-1)],dark)
    c.p([(x-rx+2,y-1),(x-rx+3,y-ry//2),(x-1,y-ry+2),(x+rx//2,y-ry+3),
         (x+rx-2,y-ry//3),(x+1,y+ry-2),(x-rx//2,y+ry-3)],mid,None)
    if light:
        c.l([(x-rx+3,y-2),(x-rx+4,y-ry//2),(x-1,y-ry+3),(x+rx//2-1,y-ry+4)],hi)


def trunk(c, x, y, width, height, dead=False, corrupt=False):
    d, m, hi = ('ink','night','purple') if corrupt else ('wood_d','wood','wood_l')
    c.p([(x-width//2,y-height),(x+width//2,y-height+2),(x+width//2,y-7),
         (x+width,y),(x+width//3,y-1),(x+1,y-5),(x-width//2,y+1),
         (x-width-3,y+1),(x-width//2,y-5)],d)
    c.p([(x-width//2+1,y-height+2),(x,y-height+1),(x-1,y-7),(x-width//2+1,y-2)],m,None)
    c.l([(x-width//2+2,y-height+4),(x-width//2+2,y-7),(x-width+1,y-1)],hi)
    c.l([(x+2,y-height+10),(x,y-height+17),(x+2,y-8)],d)
    if dead:
        c.e((x-1,y-height//2-5,x+width//2-1,y-height//2+4),'ink',None)
    if corrupt:
        c.l([(x,y-height+5),(x-2,y-height//2),(x+2,y-11)],'teal')
        c.dot(x-1,y-9,'teal_l')


def tree(c, name):
    w,h=c.w,c.h
    if name in ('tree_dead','corrupt_tree'):
        dead_tree(c,name=='corrupt_tree')
        return
    if name=='tree_pine':
        trunk(c,w//2,h-5,9,35)
        for base, radius in [(h-23,w//2-5),(h-43,w//2-10),(h-61,w//2-15),(h-79,w//2-20)]:
            top=max(4,base-29)
            x=w//2
            c.p([(x,top),(x+radius-3,base-6),(x+radius,base),(x+radius//2,base-2),
                 (x+radius//3,base+3),(x,base+1),(x-radius//2,base+4),(x-radius,base)],'green_d')
            c.p([(x,top+2),(x+radius-6,base-6),(x,base-3),(x-radius+4,base-1)],'green',None)
            c.l([(x-1,top+5),(x-radius+7,base-4),(x-radius//2,base-3)],'green_l')
        return
    r=rng(name)
    thick=max(6,w//9)
    trunk(c,w//2,h-5,thick,h//2)
    # Wide oak crowns have a low, irregular scalloped outline; the tall tree
    # has a longer, narrower crown and the sapling a visibly thinner trunk.
    cy=h*(.44 if name=='tree_tall' else .39)
    rx=w*.43
    ry=h*(.32 if name!='tree_tall' else .33)
    lobes=[]
    for i in range(13 if w>100 else 9):
        a=2*math.pi*i/(13 if w>100 else 9)
        x=w/2+math.cos(a)*rx*.66
        y=cy+math.sin(a)*ry*.65
        sr=rx*r.uniform(.28,.39)
        sh=ry*r.uniform(.30,.44)
        lobes.append((x,y,sr,sh))
    for x,y,sr,sh in lobes:
        c.e((x-sr,y-sh,x+sr,y+sh),'green_d')
    c.e((w/2-rx*.72,cy-ry*.73,w/2+rx*.72,cy+ry*.75),'green_d',None)
    mask=c.im.getchannel('A').copy()
    # Chunky leaf masses, not photographic noise or per-pixel random colour.
    spots=[]
    for row in range(6):
        for col in range(6):
            x=w/2-rx*.85+col*rx*.32+r.randint(-3,3)
            y=cy-ry*.85+row*ry*.32+r.randint(-2,2)
            if ((x-w/2)/rx)**2+((y-cy)/ry)**2 < .80:
                spots.append((x,y))
    for x,y in sorted(spots,key=lambda a:a[1]):
        leaf(c,x,y,max(5,int(rx*.22)),max(5,int(ry*.21)),x+y<w/2+cy+8)
    # Keep the clean silhouette, but preserve the trunk drawn below it.
    for y in range(h):
        for x in range(w):
            if mask.getpixel((x,y))==0:
                c.im.putpixel((x,y),(0,0,0,0))


def dead_tree(c, corrupt=False):
    w,h=c.w,c.h
    x=w//2
    trunk(c,x,h-5,max(7,w//7),h*3//4,True,corrupt)
    dark,mid,hi=('ink','night','purple') if corrupt else ('ink','wood_d','wood_l')
    # Angular tapering branches grow out of the twisted stem.
    paths=[[(x,h*.65),(w*.25,h*.47),(w*.17,h*.20),(w*.13,h*.13)],
           [(x,h*.56),(w*.67,h*.39),(w*.77,h*.14),(w*.84,h*.10)],
           [(x,h*.40),(w*.42,h*.21),(w*.51,h*.05)],
           [(x,h*.74),(w*.75,h*.64),(w*.91,h*.38)],
           [(w*.26,h*.47),(w*.09,h*.40),(w*.06,h*.27)],
           [(w*.68,h*.39),(w*.93,h*.27),(w*.92,h*.18)]]
    for path in paths:
        for i in range(len(path)-1):
            c.l(path[i:i+2],dark,max(2,7-i*2))
            c.l(path[i:i+2],mid,max(1,5-i*2))
        c.l([(a-1,b-1) for a,b in path],hi)
    if corrupt:
        c.l([(x,h*.63),(x+2,h*.50),(x-2,h*.35),(x+1,h*.23)],'teal')
        for a,b in [(w*.24,h*.49),(w*.7,h*.43),(x,h*.35)]:
            c.p([(a,b),(a+4,b+2),(a+3,b+10),(a+1,b+12)],'purple',None)
            c.dot(a+2,b+1,'teal_l')


def bush(c,name):
    r=rng(name)
    w,h=c.w,c.h
    corrupt=name=='corrupt_bush'
    if corrupt:
        for x,y in [(5,10),(14,7),(24,10),(26,16)]:
            c.l([(w/2,h-6),(x,y)],'ink',3)
            c.l([(w/2,h-8),(x,y)],'purple')
            c.p([(x,y),(x-1,y-4),(x+3,y-1)],'purple')
    broad=name=='bush_leafy'
    cx,cy=w/2,h*.55
    rx=w*.43
    ry=h*(.25 if name=='bush_wide' else .37)
    for x,y in [(cx-rx*.48,cy+2),(cx,cy-ry*.4),(cx+rx*.49,cy+ry*.10)]:
        c.e((x-rx*.53,y-ry*.68,x+rx*.53,y+ry*.68),'night' if corrupt else 'green_d')
    for row in range(3):
        for col in range(4 if w<50 else 5):
            x=cx-rx*.7+col*rx*.34+r.randint(-2,2)
            y=cy-ry*.65+row*ry*.58+r.randint(-2,2)
            if ((x-cx)/rx)**2+((y-cy)/ry)**2<.87:
                leaf(c,x,y,max(4,int(rx*.27)),max(4,int(ry*.35)),row<2,corrupt)
    if name=='bush_berry':
        for x,y in [(16,18),(30,25),(43,18),(23,36),(49,34)]:
            c.e((x-2,y-1,x+2,y+3),'red_d')
            c.dot(x-1,y,'red');c.dot(x,y,'red');c.dot(x-1,y-1,'pink')
    if broad:
        c.l([(w*.25,h*.35),(w*.34,h*.45)],'lime')
        c.l([(w*.60,h*.25),(w*.64,h*.41)],'lime')


def blade(c, x, y, dx, height, colour='green', tip='green_l'):
    c.p([(x-2,y),(x-1,y-height//3),(x+dx,y-height),
         (x+dx+1,y-height+2),(x+2,y-height//3),(x+2,y)],colour,'green_d')
    c.l([(x,y-2),(x+dx,y-height+2)],tip)


def flower(c,x,y,color='white',small=False):
    c.l([(x,y+1),(x-1,y+7)],'green_d')
    if small:
        c.p([(x-2,y),(x,y-2),(x+2,y),(x,y+2)],color,None)
    else:
        c.e((x-3,y-1,x-1,y+1),color,None)
        c.e((x-1,y-3,x+1,y-1),color,None)
        c.e((x+1,y-1,x+3,y+1),color,None)
        c.e((x-1,y+1,x+1,y+3),color,None)
    c.dot(x,y,'yellow')


def grass(c,name):
    w,h=c.w,c.h
    r=rng(name)
    low=name in ('grass_low','grass_patch','clover')
    tall=name in ('grass_big','grass_tall','grass_tuft','reeds','lavender')
    if name=='lilypad':
        for x,y,rx,ry in [(11,13,9,6),(22,21,7,5)]:
            c.e((x-rx,y-ry,x+rx,y+ry),'green_d')
            c.e((x-rx+1,y-ry+1,x+rx-1,y+ry-2),'green',None)
            c.l([(x-rx+3,y-ry+2),(x-1,y-ry+1)],'green_l')
            c.p([(x+1,y),(x+rx,y-2),(x+rx,y+3)],None,None)
        flower(c,10,12,'pink')
        return
    bottom=h-5
    if name in ('herb','grass_weeds','clover','grass_patch'):
        count=9 if w>32 else 6
        for i in range(count):
            ang=i*math.pi*2/count
            x=w/2+math.cos(ang)*w*.23
            y=h*.63+math.sin(ang)*h*.16
            leaf(c,x,y,4 if w==32 else 6,3 if w==32 else 4,True)
        if name=='herb':
            for x,y in [(14,8),(19,12),(11,13)]:flower(c,x,y,'ice',True)
            return
    if name=='clover':
        for x,y in [(9,17),(19,18),(14,25),(24,24)]:
            for dx,dy in [(-2,-1),(2,-1),(0,2)]:
                c.e((x+dx-2,y+dy-2,x+dx+2,y+dy+1),'green_l',None)
            c.dot(x,y,'green_d')
        flower(c,10,11,'pink',True);flower(c,22,16,'pink',True)
        return
    count=12 if w>=48 else 8
    for i in range(count):
        x=w*.2+(w*.6)*i/max(1,count-1)
        y=bottom-r.randint(0,max(1,h//6))
        height=r.randint(h//5,h//2) if not low else r.randint(4,h//4)
        if tall:height=r.randint(h//2,h*3//4)
        dx=r.randint(-w//6,w//6)
        height=min(height,y-7)
        dx=max(4-x,min(w-5-x,dx))
        blade(c,x,y,dx,height,tip='sand' if name=='grass_tall' else 'green_l')
        if name=='grass_big' and i%4==0:
            c.l([(x+dx-1,y-height),(x+dx-1,y-height+5)],'sand',2)
        if name=='reeds' and i in (1,4,6):
            c.l([(x+dx,y-height-3),(x+dx,y-height+5)],'wood_d',3)
            c.l([(x+dx-1,y-height-3),(x+dx-1,y-height+3)],'wood_l')
        if name=='lavender' and i%2==0:
            for yy in range(int(y-height),int(y-height+8),2):
                c.r((x+dx-1,yy,x+dx+1,yy+1),'purple')
            c.dot(x+dx-1,y-height,'pink')
    if name in ('flowers_red','flowers_yellow','daisies','wildflowers','grass_flower'):
        colors={'flowers_red':['red'],'flowers_yellow':['yellow'],'daisies':['white'],
                'wildflowers':['purple','white','yellow'],'grass_flower':['white']}[name]
        pts=[(7,13),(14,8),(23,13),(10,22),(22,22)] if name!='grass_flower' else [(9,12),(18,9),(23,19)]
        for i,(x,y) in enumerate(pts):flower(c,x,y,colors[i%len(colors)],name=='grass_flower')


def minerals(c,name):
    w,h=c.w,c.h
    if name in ('rocks_small','stones_s','stones_m'):
        for x,y,sz in [(w*.31,h*.51,9),(w*.65,h*.47,13),(w*.61,h*.77,10)]:
            if name=='stones_s':sz-=2
            stone(c,x,y,sz,int(sz*.7),name=='stones_m')
        return
    if name in ('crystal_node','corrupt_crystal'):
        stone(c,w*.52,h*.84,w*.68,h*.22)
        dark,mid,light=('purple','teal','teal_l') if name=='corrupt_crystal' else ('green_d','green_l','lime')
        crystal(c,w*.28,h*.79,max(5,w*.24),h*.48,dark,mid,light)
        crystal(c,w*.60,h*.86,max(7,w*.35),h*.72,dark,mid,light)
        crystal(c,w*.81,h*.81,max(5,w*.20),h*.33,dark,mid,light)
        return
    stone(c,w*.48,h*.77,w*.77,h*.58,name in ('mossy_rock','rock_big'))
    if name in ('mossy_rock','rock_big'):
        c.p([(w*.22,h*.36),(w*.27,h*.24),(w*.42,h*.23),(w*.50,h*.31),
             (w*.65,h*.31),(w*.63,h*.42),(w*.52,h*.45),(w*.42,h*.38),
             (w*.31,h*.43)],'green',None)
        c.l([(w*.26,h*.31),(w*.30,h*.27),(w*.40,h*.26)],'green_l')
    if name=='stone_node':
        stone(c,w*.75,h*.80,w*.29,h*.31)
        c.l([(w*.43,h*.24),(w*.50,h*.41),(w*.45,h*.50),(w*.51,h*.68)],'ink')
        c.l([(w*.49,h*.44),(w*.65,h*.37)],'ink')
    if name in ('gold_node','ore_node'):
        hi='yellow' if name=='gold_node' else 'orange'
        mid='gold' if name=='gold_node' else 'wood_l'
        for path in [[(w*.26,h*.31),(w*.4,h*.44),(w*.54,h*.35),(w*.68,h*.45)],
                     [(w*.39,h*.45),(w*.46,h*.62),(w*.57,h*.72)]]:
            c.l(path,mid,3);c.l([(x-1,y-1) for x,y in path],hi)
        stone(c,w*.81,h*.83,9,7)
        c.dot(w*.82,h*.78,hi)
    if name=='corrupt_rock':
        c.p([(w*.15,h*.59),(w*.32,h*.55),(w*.45,h*.72),(w*.7,h*.62),
             (w*.86,h*.72),(w*.87,h*.88),(w*.6,h*.92),(w*.27,h*.86)],'night')
        c.l([(w*.22,h*.66),(w*.42,h*.76),(w*.58,h*.72),(w*.74,h*.8)],'purple',2)
        c.l([(w*.35,h*.3),(w*.47,h*.4),(w*.43,h*.57)],'purple')


def wood_nature(c,name):
    w,h=c.w,c.h
    if name=='stump':
        trunk(c,w//2,h-7,w//3,h//2)
        c.e((w*.22,h*.25,w*.75,h*.60),'wood_l')
        c.e((w*.29,h*.30,w*.67,h*.52),'sand','wood_d')
        c.e((w*.36,h*.35,w*.59,h*.46),'wood_l','wood')
        c.l([(w*.52,h*.40),(w*.69,h*.30)],'wood_d')
        c.p([(w*.24,h*.55),(w*.31,h*.51),(w*.36,h*.60),(w*.27,h*.68)],'green',None)
    else:
        c.p([(7,h*.43),(w*.78,h*.29),(w*.91,h*.43),(w*.85,h*.64),(12,h*.76),(6,h*.64)],'wood_d')
        c.p([(9,h*.45),(w*.77,h*.32),(w*.86,h*.42),(14,h*.56)],'wood',None)
        c.l([(12,h*.47),(w*.75,h*.35)],'wood_l')
        c.l([(w*.28,h*.54),(w*.56,h*.49),(w*.65,h*.53)],'ink')
        c.e((5,h*.44,21,h*.75),'wood_l')
        c.e((8,h*.49,18,h*.69),'sand','wood_d')
        c.e((11,h*.54,16,h*.65),'wood','wood_d')
        c.p([(w*.38,h*.40),(w*.48,h*.37),(w*.58,h*.38),(w*.55,h*.47),
             (w*.43,h*.51)],'green',None)
        c.l([(w*.40,h*.41),(w*.51,h*.39)],'green_l')
        mushroom(c,w*.67,h*.35,7)


def mushroom(c,x,y,size):
    c.r((x-1,y,x+1,y+size*.45),'cream','ink')
    c.p([(x-size*.6,y),(x-size*.5,y-size*.35),(x-1,y-size*.65),
         (x+size*.4,y-size*.5),(x+size*.6,y-1),(x+size*.3,y+1)],'wood')
    c.l([(x-size*.3,y-size*.34),(x-1,y-size*.48),(x+2,y-size*.33)],'wood_l')
    c.dot(x-2,y-2,'cream')


def pool(c,name):
    w,h=c.w,c.h
    r=rng(name)
    if name=='corrupt_pool':
        dark,water,hi='ink','night','purple'
    elif name=='mud_pool':dark,water,hi='wood_d','soil','stone'
    else:dark,water,hi='soil','teal_d','teal'
    points=[]
    for i in range(24):
        a=i*2*math.pi/24
        rx=w*(.42+r.random()*.035)
        ry=h*(.31+r.random()*.04)
        points.append((w/2+math.cos(a)*rx,h*.55+math.sin(a)*ry))
    c.p(points,dark,None)
    inner=[(w/2+(x-w/2)*.9,h*.55+(y-h*.55)*.83) for x,y in points]
    c.p(inner,water,None)
    c.l(inner[13:23],hi,2)
    for x,y,sz in [(w*.33,h*.43,10),(w*.60,h*.60,15),(w*.73,h*.44,8)]:
        c.l([(x-sz/2,y),(x-2,y+1),(x+sz/2,y)],hi)
    if name=='corrupt_pool':
        for x,y in [(w*.38,h*.53),(w*.67,h*.42)]:
            c.e((x-3,y-2,x+3,y+2),'purple',None)
            c.l([(x-1,y-2),(x+1,y-2)],'teal')
    if name=='mud_pool':
        for x,y in [(w*.3,h*.49),(w*.38,h*.52),(w*.7,h*.4),(w*.65,h*.43)]:
            c.e((x-2,y-1,x+2,y+1),'green',None)
            c.dot(x-1,y-1,'green_l')
    if name=='pond':
        for x,y,ht in [(w*.18,h*.48,14),(w*.21,h*.47,18),(w*.24,h*.46,12)]:
            blade(c,x,y,-2,ht)
        for x,y in [(w*.76,h*.75),(w*.18,h*.69)]:
            stone(c,x,y,7,4,True)


def seamless(c,name,frame):
    w,h=c.w,c.h
    r=rng(name+str(frame))
    if name.startswith('ground_'):
        base,light,shade={'ground_plains':('green','green_l','green_d'),
                          'ground_swamp':('teal_d','green','green_d'),
                          'ground_ash':('stone_d','stone','night')}[name]
        c.r((0,0,w-1,h-1),base)
        # Sparse pixel clusters; quiet fixed boundary prevents visible tile seams.
        for i in range(20):
            x=r.randint(3,w-5);y=r.randint(3,h-5)
            if i%3==0:
                c.l([(x,y+1),(x+1,y-1),(x+2,y)],light)
            else:
                c.l([(x,y),(x+2,y),(x+3,y+1)],shade)
        edge=rng(name+'shared-edge')
        for i in range(4):
            x=edge.randint(3,w-5)
            c.dot(x,0,shade);c.dot(x,h-1,shade)
            y=edge.randint(3,h-5)
            c.dot(0,y,shade);c.dot(w-1,y,shade)
        if name=='ground_ash':
            for x,y in [(6+frame*3,12),(21,22-frame*2)]:
                c.dot(x,y,'red');c.dot(x+1,y,'orange')
        return
    if name=='road_dirt':
        c.r((0,0,w-1,h-1),'green')
        # Horizontal road, with two horizontal wheel tracks and tufts on banks.
        for x in range(w):
            u=x if x<w-1 else 0
            top=12+int(2*math.sin(u*2*math.pi/(w-1)))
            bot=h-13+int(2*math.cos(u*2*math.pi/(w-1)))
            c.l([(x,top),(x,bot)],'soil')
            c.dot(x,top,'green_d');c.dot(x,bot,'green_d')
            for yy in (h//2-10,h//2+9):
                c.dot(x,yy,'wood_d');c.dot(x,yy+1,'wood_d');c.dot(x,yy+2,'sand')
        for i in range(22):
            x=r.randint(3,w-4);y=r.randint(4,h-5)
            if y<11 or y>h-10:
                c.l([(x,y+1),(x+1,y-1)],'green_l')
            elif abs(y-h//2)>12 or abs(y-h//2)<6:
                c.l([(x,y),(x+1,y)],'wood_l' if i%2 else 'stone')
        for y in range(h):c.im.putpixel((w-1,y),c.im.getpixel((0,y)))
        return
    # Vertical river: grass banks left and right; water runs top-to-bottom.
    c.r((0,0,w-1,h-1),'green')
    for y in range(h):
        u=y if y<h-1 else 0
        left=16+int(2*math.sin(u*2*math.pi/(h-1)))
        right=w-17+int(2*math.cos(u*2*math.pi/(h-1)))
        c.l([(left-4,y),(right+4,y)],'soil')
        c.l([(left,y),(right,y)],'teal_d')
        c.dot(left,y,'teal');c.dot(right,y,'blue_d')
    for i in range(22):
        x=r.randint(24,w-25);y=r.randint(3,h-4)
        c.l([(x,y),(x+3,y),(x+4,y-1)],'teal' if i%3 else 'blue')
    for i in range(7):
        x=r.choice([r.randint(3,10),r.randint(w-11,w-4)])
        y=r.randint(3,h-4)
        c.l([(x,y),(x+1,y-2)],'green_l')
    for x in range(w):c.im.putpixel((x,h-1),c.im.getpixel((x,0)))


def bridge(c):
    w,h=c.w,c.h
    c.p([(5,h*.25),(w-6,h*.25),(w-3,h*.78),(3,h*.78)],'wood_d')
    for x in range(7,w-5,7):
        wood(c,(x,h*.3,min(x+5,w-5),h*.74),True)
        c.dot(x+2,h*.38,'stone_d');c.dot(x+2,h*.65,'stone_d')
    for y in (h*.2,h*.72):
        for x in (7,w*.34,w*.66,w-8):
            wood(c,(x-2,y-4,x+2,y+10),True)
            c.e((x-2,y-6,x+2,y-3),'wood_l')
        wood(c,(4,y-3,w-5,y+1))
        c.l([(5,y-2),(w-6,y-2)],'sand')


def ash_crack(c):
    w,h=c.w,c.h
    c.p([(6,h*.47),(16,h*.25),(w*.43,h*.16),(w*.72,h*.22),(w-7,h*.44),
         (w*.84,h*.72),(w*.62,h*.84),(w*.25,h*.77),(4,h*.61)],'stone_d',None)
    paths=[[(10,h*.52),(w*.25,h*.40),(w*.39,h*.51),(w*.55,h*.33),(w*.72,h*.51),(w-10,h*.48)],
           [(w*.40,h*.5),(w*.39,h*.70),(w*.25,h*.72)],
           [(w*.56,h*.34),(w*.68,h*.2)],
           [(w*.72,h*.51),(w*.78,h*.72)]]
    for p in paths:
        c.l(p,'ink',7);c.l(p,'red_d',5);c.l(p,'red',3);c.l(p,'orange')
    c.l([(w*.45,h*.45),(w*.54,h*.36),(w*.57,h*.37)],'yellow')
    for x,y in [(15,27),(79,37),(24,42),(67,18)]:
        c.dot(x,y,'stone');c.dot(x+2,y+2,'night')


def render(name,w,h,frame=0):
    if name not in NAMES:raise ValueError(name)
    c=Canvas(w,h)
    if name.startswith('ground_') or name in ('road_dirt','river_v'):
        seamless(c,name,frame)
    elif name.startswith('tree_') or name=='corrupt_tree':tree(c,name)
    elif name.startswith('bush_') or name=='corrupt_bush':bush(c,name)
    elif name in ('stump','log_fallen'):wood_nature(c,name)
    elif name in ('rocks_small','stones_s','stones_m','mossy_rock','stone_node',
                  'rock_big','ore_node','gold_node','crystal_node','corrupt_crystal','corrupt_rock'):
        minerals(c,name)
    elif name=='mushrooms':
        for x,y,s in [(10,13,10),(21,21,12),(9,26,7)]:mushroom(c,x,y,s)
    elif name in ('pond','mud_pool','corrupt_pool'):pool(c,name)
    elif name=='bridge':bridge(c)
    elif name=='ash_vent':ash_crack(c)
    elif name=='corrupt_totem':
        c.p([(6,28),(5,6),(8,3),(11,6),(10,29)],'night')
        c.p([(2,8),(7,6),(13,9),(11,12),(3,10)],'cream')
        c.dot(5,9,'ink');c.dot(10,9,'ink')
        c.p([(7,13),(13,14),(11,20),(7,18)],'purple')
        c.l([(7,21),(9,23),(7,26)],'teal')
    else:grass(c,name)
    return c.im
