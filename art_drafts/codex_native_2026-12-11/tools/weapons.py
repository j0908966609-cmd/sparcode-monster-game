"""Native pixel drawings for 60 weapon sprites and 10 pickups.

All geometry is drawn directly on the requested canvas. No raster resizing,
anti-aliasing, quantization, gradients, or borrowed art is involved.
"""
import math
from pixel_core import Canvas, rng, crystal, stone, rgba

WEAPONS = ('knife axe thunder firering spear chain poison frost boomerang scythe '
           'meteor holy crossbow hammer whirlwind').split()
PICKUPS = ('pickup_meat pickup_magnet pickup_shockwave pickup_hourglass '
           'orb_nutrient orb_xp icon_bone icon_wood icon_stone icon_nutrient_pack').split()
NAMES = set(PICKUPS) | {prefix + key + suffix for key in WEAPONS
                                      for prefix in ('icon_', 'fx_')
                                      for suffix in ('', '_evo')}


def polygon(c, pts, color, outline='ink'):
    """Coordinates in the native image as fractions; rasterize just once."""
    c.p([(round(x * (c.w-1)), round(y * (c.h-1))) for x,y in pts], color, outline)


def line(c, pts, color, width=1):
    c.l([(round(x*(c.w-1)), round(y*(c.h-1))) for x,y in pts], color, width)


def ellipse(c, box, color, outline='ink'):
    c.e(tuple(round(v*((c.w-1) if i%2==0 else (c.h-1))) for i,v in enumerate(box)),color,outline)


def arc(c, cx, cy, rx, ry, a0, a1, color, width=1):
    steps=max(6,round(abs(a1-a0)*max(rx,ry)*max(c.w,c.h)))
    pts=[(cx+rx*math.cos(a0+(a1-a0)*j/steps),
          cy+ry*math.sin(a0+(a1-a0)*j/steps)) for j in range(steps+1)]
    line(c,pts,color,width)


def sparkle(c,x,y,r=2,color='white'):
    x,y=round(x),round(y)
    c.l([(x-r,y),(x+r,y)],color)
    c.l([(x,y-r),(x,y+r)],color)


def blade(c,cx,cy,length,thick,angle=0,evo=False,bolt=False):
    """A rightward knife/bolt; angle rotates geometry before native drawing."""
    cs,sn=math.cos(angle),math.sin(angle)
    def pts(points):
        return [(round(cx+x*cs-y*sn),round(cy+x*sn+y*cs)) for x,y in points]
    # Shaft and squared fletching are different from the broad forged knife.
    if bolt:
        c.p(pts([(-length*.44,-1), (length*.25,-1),(length*.25,2),(-length*.44,2)]),'wood')
        c.p(pts([(-length*.48,-thick*.55),(-length*.23,-2),(-length*.23,2),(-length*.48,thick*.55),(-length*.42,0)]),'cream')
        c.p(pts([(length*.16,-thick*.4),(length*.5,0),(length*.16,thick*.4),(length*.23,0)]),'stone_l')
        c.l(pts([(length*.2,-1),(length*.41,0)]),'white')
    else:
        c.p(pts([(-length*.48,-thick*.28),(-length*.16,-thick*.28),(-length*.12,thick*.28),(-length*.48,thick*.28)]),'wood_d')
        for a in (-.42,-.32,-.23):
            c.l(pts([(length*a,-thick*.18),(length*(a+.04),thick*.2)]),'wood_l')
        c.p(pts([(-length*.16,-thick*.5),(-length*.08,-thick*.5),(-length*.08,thick*.5),(-length*.16,thick*.5)]),'gold' if evo else 'stone')
        c.p(pts([(-length*.08,-thick*.34),(length*.19,-thick*.43),(length*.5,0),(length*.18,thick*.39),(-length*.08,thick*.29)]),'stone')
        c.p(pts([(-length*.04,-thick*.24),(length*.19,-thick*.31),(length*.43,0),(-length*.04,0)]),'ice' if evo else 'stone_l',None)
        c.l(pts([(-length*.02,0),(length*.43,0)]),'white')
        if evo:
            c.l(pts([(-length*.04,thick*.2),(length*.18,thick*.28),(length*.43,0)]),'gold')


def axe(c,evo=False,icon=False):
    if not icon:
        # Horizontal spinning projectile: haft to the left, cutting face right.
        polygon(c,[(.1,.46),(.67,.46),(.67,.56),(.1,.56)],'wood')
        line(c,[(.14,.48),(.64,.48)],'wood_l')
        for x in (.18,.28,.38):
            line(c,[(x,.46),(x+.03,.55)],'wood_d')
        polygon(c,[(.6,.32),(.75,.12),(.88,.15),(.94,.35),(.94,.65),
                   (.84,.84),(.71,.87),(.59,.68),(.68,.53)],'stone')
        polygon(c,[(.7,.32),(.77,.18),(.85,.2),(.89,.39),(.88,.62),
                   (.8,.77),(.73,.77),(.69,.61)],'stone_l',None)
        line(c,[(.87,.21),(.92,.38),(.92,.63),(.83,.81)],'ice' if evo else 'white')
        polygon(c,[(.6,.32),(.55,.2),(.42,.25),(.51,.43)],'stone_d')
        if evo:
            line(c,[(.69,.29),(.76,.4),(.76,.63),(.7,.74)],'gold',2)
            arc(c,.48,.5,.4,.4,2.0,4.7,'teal_l')
            arc(c,.48,.5,.43,.43,.7,1.9,'ice')
        return
    # Diagonal carved haft, broad single steel blade, hooked rear butt.
    polygon(c,[(.19,.83),(.25,.88),(.72,.22),(.67,.17)],'wood')
    line(c,[(.24,.8),(.65,.23)],'wood_l')
    polygon(c,[(.43,.2),(.58,.11),(.83,.17),(.91,.38),(.86,.54),(.69,.5),(.61,.34)],'stone')
    polygon(c,[(.61,.17),(.8,.2),(.85,.37),(.82,.46),(.7,.43),(.65,.3)],'stone_l',None)
    line(c,[(.82,.2),(.89,.38),(.85,.5)],'ice' if evo else 'white')
    polygon(c,[(.5,.23),(.38,.3),(.28,.29),(.41,.12),(.54,.11)],'stone_d')
    if evo:
        line(c,[(.57,.15),(.67,.23),(.73,.44)],'gold',2)
        arc(c,.48,.5,.38,.34,2.6,5.3,'teal_l')
        arc(c,.48,.5,.44,.4,.2,1.4,'ice')
        sparkle(c,c.w*.72,c.h*.1,1,'yellow')


def spear(c,evo=False,icon=False):
    # Geometry is directed right on FX, diagonal up-right in inventory.
    if icon:
        polygon(c,[(.12,.86),(.18,.91),(.78,.26),(.72,.2)],'wood')
        line(c,[(.16,.84),(.72,.25)],'wood_l')
        polygon(c,[(.55,.24),(.9,.07),(.78,.43),(.73,.3)],'stone')
        polygon(c,[(.61,.24),(.85,.12),(.73,.3)],'ice',None)
        if evo:
            polygon(c,[(.54,.2),(.6,.08),(.67,.16),(.8,.2),(.83,.33),(.91,.39),(.77,.44),(.73,.32)],'gold')
            line(c,[(.59,.12),(.62,.2),(.76,.25),(.8,.39)],'teal_l')
    else:
        polygon(c,[(.13,.45),(.78,.45),(.78,.62),(.13,.62)],'wood')
        line(c,[(.16,.47),(.77,.47)],'wood_l')
        polygon(c,[(.74,.26),(.96,.52),(.73,.75),(.79,.51)],'stone_l')
        line(c,[(.78,.48),(.91,.51)],'white')
        line(c,[(.06,.32),(.33,.32)],'stone')
        line(c,[(.08,.77),(.35,.77)],'stone_l')
        if evo:
            polygon(c,[(.66,.18),(.86,.18),(.9,.1),(.94,.29),(.68,.36)],'gold')
            polygon(c,[(.66,.85),(.86,.85),(.9,.94),(.94,.73),(.68,.66)],'gold')
            line(c,[(.69,.22),(.85,.22)],'teal_l')
            line(c,[(.69,.8),(.85,.8)],'teal_l')


def bolt_path(c,pts,evo=False):
    # Layered discrete strokes preserve the lightning silhouette, no glow blur.
    line(c,pts,'ink',5 if evo else 4)
    line(c,pts,'blue',3)
    line(c,pts,'ice',2)
    line(c,pts,'white')


def lightning(c,evo=False,chain=False,icon=False):
    if icon:
        polygon(c,[(.73,.08),(.37,.39),(.58,.43),(.19,.87),(.67,.55),(.47,.52),(.9,.13)],'gold' if evo else 'blue_d')
        polygon(c,[(.72,.14),(.46,.39),(.65,.42),(.32,.75),(.64,.54),(.51,.51),(.83,.17)],'white' if evo else 'ice',None)
        if chain:
            bolt_path(c,[(.13,.6),(.26,.44),(.36,.5),(.54,.25)],evo)
        if evo:
            sparkle(c,c.w*.23,c.h*.25,2,'yellow')
            sparkle(c,c.w*.77,c.h*.77,2,'ice')
        return
    if chain:
        pts=[(.06,.5),(.2,.22),(.29,.56),(.44,.32),(.51,.66),(.68,.39),(.78,.6),(.94,.37)]
        bolt_path(c,pts,evo)
        if evo:
            line(c,[(.12,.7),(.26,.42),(.35,.77),(.56,.47),(.73,.8),(.91,.57)],'teal_l')
            line(c,[(.29,.55),(.39,.15),(.47,.24)],'ice')
            sparkle(c,c.w*.83,c.h*.43,2,'white')
    else:
        pts=[(.63,.04),(.4,.26),(.64,.25),(.36,.51),(.6,.48),(.43,.75),(.5,.88)]
        bolt_path(c,pts,evo)
        if evo:
            line(c,[(.43,.23),(.22,.3),(.33,.5),(.15,.6)],'ice',2)
            line(c,[(.48,.5),(.78,.64),(.66,.75),(.85,.8)],'teal_l',2)
        # Fractured ground corona.
        arc(c,.5,.91,.37,.055,0,6.28,'blue',2)
        for j in range(6 if evo else 4):
            a=2*math.pi*j/(6 if evo else 4)
            line(c,[(.5+math.cos(a)*.2,.91+math.sin(a)*.03),(.5+math.cos(a)*.35,.91+math.sin(a)*.07)],'ice')


def flame(c,x,y,s,evo=False):
    # Pointed tongue with an asymmetrical cool lower rim and opaque hot core.
    c.p([(x-s*.45,y),(x-s*.6,y-s*.6),(x-s*.26,y-s*.94),(x-s*.17,y-s*1.47),
         (x+s*.08,y-s*1.04),(x+s*.39,y-s*1.28),(x+s*.53,y-s*.43),(x+s*.37,y)],'red_d')
    c.p([(x-s*.28,y-1),(x-s*.37,y-s*.55),(x-s*.12,y-s*.99),(x+s*.07,y-s*.67),
         (x+s*.27,y-s*.94),(x+s*.35,y-s*.31),(x+s*.23,y-1)],'orange',None)
    c.p([(x-s*.15,y-2),(x-s*.19,y-s*.37),(x+s*.02,y-s*.76),(x+s*.2,y-s*.27),(x+s*.1,y-2)],'white' if evo else 'yellow',None)


def ring(c,kind,evo=False,icon=False):
    cx,cy=.5,.58
    rx=.41 if not icon else .34
    ry=.25 if not icon else .23
    if icon and kind=='frost':
        cy,ry=.67,.18
    if kind=='firering':
        arc(c,cx,cy,rx,ry,0,2*math.pi,'red_d',3 if not icon else 2)
        arc(c,cx,cy,rx-.02,ry-.015,0,2*math.pi,'orange',2)
        for j in range(18 if not icon else 9):
            a=j*2*math.pi/(18 if not icon else 9)
            x=(cx+rx*math.cos(a))*(c.w-1)
            y=(cy+ry*math.sin(a))*(c.h-1)
            s=(4 if icon else 7)*(1.45 if evo else 1)
            flame(c,x,y,s,evo)
    elif kind=='frost':
        arc(c,cx,cy,rx,ry,0,2*math.pi,'blue_d',2)
        arc(c,cx,cy,rx-.025,ry-.02,0,2*math.pi,'ice')
        for j in range(12 if not icon else 6):
            a=j*2*math.pi/(12 if not icon else 6)
            x=(cx+rx*math.cos(a))*(c.w-1)
            y=(cy+ry*math.sin(a))*(c.h-1)
            s=(5 if icon else 9)*(1.4 if evo else 1)
            crystal(c,round(x),round(y),max(3,round(s*.7)),round(s*1.8),'blue_d','blue','ice')
            if evo and j%2==0:
                sparkle(c,x,y-s*1.3,1,'white')
    elif kind=='holy':
        arc(c,cx,.77,rx,.15,0,2*math.pi,'gold',2)
        arc(c,cx,.77,rx-.04,.12,0,2*math.pi,'yellow')
        # Shaft is a sparse lattice of golden rays so actors remain visible.
        for x in (.33,.5,.67):
            line(c,[(x,.67),(x,.2 if evo else .29)],'cream')
        for j in range(6 if evo else 3):
            a=j*2*math.pi/(6 if evo else 3)
            x=.5+.3*math.cos(a)
            y=.5+.16*math.sin(a)
            if evo:
                polygon(c,[(x-.03,y+.1),(x+.02,y-.14),(x+.08,y-.23),(x+.1,y-.12),(x+.04,y+.05)],'cream','gold')
                line(c,[(x,y+.06),(x+.07,y-.17)],'white')
            else:
                sparkle(c,(c.w-1)*x,(c.h-1)*y,2,'yellow')
        if icon:
            polygon(c,[(.43,.21),(.57,.21),(.57,.34),(.72,.34),(.72,.45),(.57,.45),(.57,.65),(.43,.65),(.43,.45),(.28,.45),(.28,.34),(.43,.34)],'white','gold')


def poison(c,evo=False):
    ellipse(c,(.08,.42,.93,.87),'green_d')
    ellipse(c,(.12,.45,.87,.81),'green',None)
    polygon(c,[(.15,.62),(.25,.51),(.5,.49),(.67,.51),(.84,.63),(.73,.69),(.52,.65),(.28,.7)],'green_l',None)
    bubbles=[(.25,.49,.12),(.6,.55,.1),(.73,.4,.08),(.45,.7,.08)]
    for x,y,r in bubbles:
        ellipse(c,(x-r,y-r*.7,x+r,y+r*.7),'lime','green_d')
        line(c,[(x-r*.5,y-r*.4),(x,y-r*.5)],'cream')
    if evo:
        for x,y in ((.24,.37),(.53,.25),(.75,.33)):
            arc(c,x,y,.065,.11,1.9,5.5,'green_l',2)
            arc(c,x+.02,y-.13,.055,.07,-1.5,1,'lime')


def crescent(c,cx,cy,rx,ry,angle=0,red=False):
    # Polygon bounded by two separate arcs; transparent center is never painted.
    pts=[]
    for j in range(17):
        a=-1.5+j*3/16
        pts.append((cx+rx*math.cos(a),cy+ry*math.sin(a)))
    for j in range(17):
        a=1.5-j*3/16
        pts.append((cx+rx*.55*math.cos(a),cy+ry*.8*math.sin(a)))
    polygon(c,pts,'red' if red else 'stone_l')
    arc(c,cx,cy,rx*.9,ry*.94,-1.3,1.1,'pink' if red else 'ice')


def boomerang(c,evo=False,icon=False):
    def oriented(points):
        if not icon:
            return points
        # Native geometry rotated 45 degrees counterclockwise. The long axis
        # runs bottom-left to top-right as requested for inventory artwork.
        cs=math.sqrt(.5)
        return [(.5+.82*((x-.5)*cs+(y-.5)*cs),
                 .5+.82*(-(x-.5)*cs+(y-.5)*cs)) for x,y in points]
    if icon or not evo:
        # Carved bent wooden arm: its open mouth faces right in flight.
        # Inventory evolution is ONE ornate boomerang, not the twin FX blades.
        shape=[(.13,.12),(.28,.14),(.84,.49),(.28,.86),(.13,.88),(.49,.5)]
        polygon(c,oriented(shape),'stone_l' if evo else 'wood')
        line(c,oriented([(.23,.2),(.7,.49),(.23,.8)]),'gold' if evo else 'wood_l',2)
        line(c,oriented([(.38,.24),(.33,.32)]),'gold',2)
        line(c,oriented([(.39,.69),(.33,.62)]),'gold',2)
        if evo:
            polygon(c,oriented([(.54,.43),(.65,.49),(.54,.57),(.48,.5)]),'teal','gold')
            line(c,oriented([(.53,.46),(.59,.49)]),'ice')
    else:
        # TWO separate crescent blades, silver above and pale blue below.
        # Both are native polygons with a transparent opening toward the right.
        polygon(c,[(.48,.1),(.3,.11),(.15,.24),(.1,.42),(.16,.53),
                   (.33,.58),(.49,.52),(.32,.48),(.25,.38),(.29,.25)],'stone_l')
        line(c,[(.35,.15),(.21,.26),(.17,.4),(.23,.49)],'white')
        polygon(c,[(.72,.44),(.55,.49),(.46,.62),(.48,.79),(.61,.9),
                   (.8,.89),(.91,.77),(.74,.81),(.64,.76),(.62,.63)],'blue','ink')
        line(c,[(.66,.49),(.53,.63),(.55,.77),(.64,.84),(.79,.84)],'ice')
        # Small native motion strokes indicate opposing rotation.
        arc(c,.39,.31,.31,.26,3.3,4.6,'ice')
        arc(c,.69,.69,.27,.25,.2,1.4,'stone_l')


def scythe(c,evo=False,icon=False):
    if icon:
        polygon(c,[(.21,.87),(.28,.9),(.7,.23),(.63,.19)],'wood_d')
        line(c,[(.26,.8),(.64,.22)],'red')
        polygon(c,[(.26,.24),(.46,.1),(.72,.14),(.9,.35),(.88,.58),(.75,.4),(.59,.29),(.44,.28)],'red_d')
        line(c,[(.31,.22),(.5,.16),(.69,.2),(.81,.35)],'pink')
        if evo:
            line(c,[(.54,.2),(.65,.27),(.69,.34)],'gold',2)
            sparkle(c,c.w*.27,c.h*.18,1,'yellow')
    elif evo:
        arc(c,.5,.55,.42,.31,0,6.28,'red_d',4)
        arc(c,.5,.55,.4,.29,.05,3,'red',3)
        arc(c,.5,.55,.44,.33,3.3,6,'pink')
        for a in (.1,2.2,4.3):
            x=.5+.4*math.cos(a)
            y=.55+.29*math.sin(a)
            polygon(c,[(x,y),(x+.05*math.cos(a-1),y+.08*math.sin(a-1)),(x-.13*math.cos(a),y-.08*math.sin(a))],'red')
    else:
        crescent(c,.13,.5,.78,.4,red=True)
        arc(c,.13,.5,.85,.43,-1.25,1.1,'red_d')


def meteor(c,evo=False):
    def one(x,y,s):
        polygon(c,[(x-s*.25,y+s*.23),(x-s*.56,y-s*.28),(x-s*.66,y-s*.8),
                   (x-s*.25,y-s*.49),(x-s*.16,y-s*.97),(x+s*.1,y-s*.44),
                   (x+s*.32,y-s*.62),(x+s*.42,y+s*.05)],'red_d')
        polygon(c,[(x-s*.22,y+s*.1),(x-s*.4,y-s*.22),(x-s*.39,y-s*.53),
                   (x-s*.06,y-s*.2),(x+s*.02,y-s*.55),(x+s*.26,y+s*.04)],'orange',None)
        ellipse(c,(x-s*.29,y-s*.1,x+s*.3,y+s*.37),'stone_d')
        polygon(c,[(x-s*.25,y-s*.04),(x-s*.07,y-s*.15),(x+s*.15,y-s*.01),
                   (x+s*.08,y+s*.15),(x-s*.11,y+s*.18)],'stone',None)
        line(c,[(x-s*.22,y),(x-s*.03,y-s*.05),(x+s*.02,y+s*.13)],'orange')
        line(c,[(x-s*.3,y-s*.32),(x-s*.1,y-s*.1)],'yellow')
    if evo:
        one(.27,.42,.32)
        one(.7,.57,.4)
        one(.4,.78,.31)
    else:
        one(.57,.66,.61)


def hammer(c,evo=False,icon=False):
    if icon:
        polygon(c,[(.16,.85),(.24,.92),(.7,.35),(.62,.26)],'wood')
        line(c,[(.22,.82),(.63,.31)],'wood_l')
        polygon(c,[(.37,.21),(.58,.08),(.87,.31),(.88,.47),(.67,.61),(.35,.36)],'stone_d')
        polygon(c,[(.4,.22),(.58,.13),(.82,.33),(.65,.44)],'stone_l',None)
        line(c,[(.41,.24),(.65,.43)],'cream')
        if evo:
            line(c,[(.53,.18),(.49,.3),(.72,.5)],'gold',2)
            line(c,[(.72,.58),(.84,.72),(.73,.79),(.85,.91)],'orange')
    else:
        rr=rng('hammer_evo' if evo else 'hammer')
        count=9 if evo else 6
        for j in range(count):
            a=j*2*math.pi/count
            start=(.5+.08*math.cos(a),.57+.04*math.sin(a))
            mid=(.5+.22*math.cos(a+.13),.57+.16*math.sin(a+.13))
            end=(.5+.42*math.cos(a),.57+.32*math.sin(a))
            line(c,[start,mid,end],'ink',3 if evo else 2)
            line(c,[(mid[0]+.015,mid[1]+.02),(end[0]+.015,end[1]+.02)],'wood_l')
            if evo:
                line(c,[start,mid],'orange')
            x=(.5+.33*math.cos(a))*(c.w-1)
            y=(.55+.21*math.sin(a))*(c.h-1)-rr.randrange(3,10)
            stone(c,round(x),round(y),rr.randrange(4,8),rr.randrange(3,6))
        ellipse(c,(.41,.5,.59,.65),'soil','ink')
        if evo:
            line(c,[(.14,.28),(.38,.46),(.49,.55),(.68,.71),(.87,.81)],'ink',5)
            line(c,[(.17,.28),(.39,.46),(.5,.55),(.69,.71),(.86,.8)],'orange')


def whirlwind(c,evo=False):
    # Tornado is a stack of broken spiral bands tapering to a displaced foot.
    n=7 if evo else 5
    for j in range(n):
        t=j/(n-1)
        cy=.84-.61*t
        cx=.5+.065*math.sin(t*7)
        rx=.07+.33*t
        ry=.025+.09*t
        arc(c,cx,cy,rx,ry,.2,3.9,'stone_d',3)
        arc(c,cx,cy,rx,ry,3.1,6.0,'stone_l',2)
        arc(c,cx,cy-.015,rx*.88,ry*.6,3.7,5.9,'ice')
        if j%2==0:
            polygon(c,[(cx-rx*.6,cy-.02),(cx-rx*.6-.035,cy-.09),
                       (cx-rx*.6+.04,cy-.07)],'green_l','green_d')
    line(c,[(.52,.87),(.42,.91),(.33,.89)],'stone')
    if evo:
        arc(c,.5,.16,.39,.11,2.6,6,'ice',2)
        sparkle(c,c.w*.8,c.h*.39,1,'white')


def pickup(c,name):
    # All pickup positions use exact integer pixels on the requested 16x16 grid.
    if name=='pickup_meat':
        c.p([(3,10),(4,8),(9,10),(12,12),(11,14),(8,12)],'cream')
        c.e((1,2,11,11),'red_d')
        c.e((2,2,10,9),'red',None)
        c.l([(3,4),(7,3),(9,5)],'orange',2)
        c.l([(4,7),(6,8)],'skin_d')
        c.e((11,11,14,14),'white')
    elif name=='pickup_magnet':
        c.p([(2,2),(6,2),(6,9),(7,10),(9,10),(10,8),(10,2),(14,2),(14,10),(11,14),(5,14),(2,11)],'red_d')
        c.p([(3,3),(5,3),(5,10),(7,12),(10,11),(11,9),(11,3),(13,3),(13,10),(10,13),(5,13),(3,10)],'red',None)
        c.r((2,2,6,5),'stone_l','ink'); c.r((10,2,14,5),'stone_l','ink')
        c.l([(3,3),(5,3)],'white'); c.l([(11,3),(13,3)],'white')
    elif name=='pickup_shockwave':
        c.l([(9,5),(11,2),(13,3)],'wood_l',2)
        c.e((2,5,13,14),'night'); c.e((4,6,10,10),'stone_d',None)
        c.r((5,4,9,6),'stone','ink')
        sparkle(c,13,2,1,'yellow')
    elif name=='pickup_hourglass':
        c.p([(3,2),(12,2),(11,6),(9,8),(11,10),(12,13),(3,13),(4,10),(6,8),(4,6)],'blue_d')
        c.p([(5,4),(10,4),(9,6),(7,8),(6,6)],'ice',None)
        c.p([(4,12),(7,9),(10,12)],'blue',None)
        c.r((2,1,13,3),'gold','ink');c.r((2,12,13,14),'gold','ink')
        c.l([(3,2),(11,2)],'yellow');c.l([(3,13),(11,13)],'yellow')
    elif name.startswith('orb_'):
        nutrient=name=='orb_nutrient'
        c.p([(8,1),(10,5),(13,8),(13,11),(10,14),(5,14),(2,11),(3,7),(6,5)],'green_d' if nutrient else 'blue_d')
        c.p([(7,4),(8,7),(11,9),(10,12),(6,13),(4,10),(5,7)],'green_l' if nutrient else 'blue',None)
        c.l([(6,7),(5,9),(6,10)],'lime' if nutrient else 'ice',2)
        c.dot(8,5,'white')
    elif name=='icon_bone':
        c.p([(2,3),(4,1),(6,3),(6,5),(10,9),(12,9),(14,11),(13,14),(10,14),(8,12),(8,10),(4,6),(2,6),(1,4)],'stone_l')
        c.l([(3,3),(5,4),(5,5),(10,10),(12,11)],'white',2)
    elif name=='icon_wood':
        c.p([(2,4),(8,2),(12,6),(6,9),(2,8)],'wood')
        c.e((1,4,6,9),'wood_l');c.e((2,5,5,8),'wood',None)
        c.p([(5,9),(10,6),(14,10),(9,14),(5,13)],'wood')
        c.e((4,9,9,14),'wood_l');c.e((5,10,8,13),'wood',None)
        c.l([(8,4),(10,5)],'wood_l');c.l([(10,8),(12,10)],'wood_l')
    elif name=='icon_stone':
        stone(c,6,9,8,6);stone(c,10,12,8,6)
    elif name=='icon_nutrient_pack':
        c.p([(5,3),(10,3),(9,6),(13,10),(13,13),(10,14),(4,14),(2,11),(3,8),(6,6)],'wood')
        c.p([(5,7),(7,7),(6,12),(4,12),(4,10)],'wood_l',None)
        c.r((5,5,10,6),'wood_d')
        c.e((5,1,10,4),'green_d');c.l([(6,2),(9,2)],'lime')


def render(name,w,h,frame=0):
    if name not in NAMES:
        raise ValueError(name)
    c=Canvas(w,h)
    if name in PICKUPS:
        pickup(c,name)
        return c.im
    icon=name.startswith('icon_')
    key=name[5:] if icon else name[3:]
    evo=key.endswith('_evo')
    key=key.removesuffix('_evo')
    if key=='knife':
        if not icon and evo:
            for j in range(5):
                a=(j-2)*.28
                cx=w*(.45+.09*abs(j-2));cy=h*(.2+.15*j)
                blade(c,cx,cy,w*.48,h*.12,a,evo=True)
        else:
            blade(c,(w-1)*.5,(h-1)*.5,min(w,h)*.8,min(w,h)*.26,-.78 if icon else 0,evo)
    elif key=='axe': axe(c,evo,icon)
    elif key=='spear': spear(c,evo,icon)
    elif key in ('thunder','chain'): lightning(c,evo,key=='chain',icon)
    elif key in ('firering','frost','holy'): ring(c,key,evo,icon)
    elif key=='poison': poison(c,evo)
    elif key=='boomerang': boomerang(c,evo,icon)
    elif key=='scythe': scythe(c,evo,icon)
    elif key=='meteor': meteor(c,evo)
    elif key=='hammer': hammer(c,evo,icon)
    elif key=='whirlwind': whirlwind(c,evo)
    elif key=='crossbow':
        if evo and not icon:
            for j in range(8):
                a=math.pi*j/4
                blade(c,w*.5+w*.26*math.cos(a),h*.5+h*.26*math.sin(a),w*.34,h*.13,a,True,True)
        else:
            blade(c,w*.5,h*.5,w*.83,min(w,h)*.27,-.78 if icon else 0,evo,True)
            if evo:
                sparkle(c,w*.72,h*.16,1,'yellow')
    return c.im
