"""Six wagon towers, their evolved forms, and three frontier-building levels.

Every primitive is rasterized at the delivery resolution.  No image resizing,
anti-aliasing, post-quantization, or external source art is used.
"""
from pixel_core import Canvas, crystal, stone, wood

NAMES = {
    'tower_arrow', 'tower_arrow_evo', 'tower_cannon', 'tower_cannon_evo',
    'tower_frost', 'tower_frost_evo', 'tower_lightning', 'tower_lightning_evo',
    'tower_poison', 'tower_poison_evo', 'tower_repair', 'tower_repair_evo',
    'town_lumberyard', 'town_quarry', 'town_workshop', 'town_wall',
}


def masonry(c, x0, y0, x1, y1, fill='stone'):
    c.r((x0, y0, x1, y1), fill, 'ink')
    for row, y in enumerate(range(y0 + 5, y1, 6)):
        c.l([(x0 + 1, y), (x1 - 1, y)], 'stone_d')
        for x in range(x0 + 4 + (row % 2) * 5, x1, 10):
            c.l([(x, y - 4), (x, y - 1)], 'stone_d')
    c.l([(x0 + 1, y0 + 1), (x1 - 1, y0 + 1)], 'stone_l')


def roof(c, x0, y0, x1, y1, shade='wood', highlight='wood_l'):
    """Front-facing shed roof, broad sloping surface; no side elevation."""
    x0,y0,x1,y1=map(round,(x0,y0,x1,y1))
    mid = (x0 + x1) // 2
    c.p([(x0, y1), (x0 + 6, y0 + 6), (mid, y0), (x1 - 6, y0 + 6), (x1, y1)], shade)
    for y in range(y0 + 9, y1 - 2, 6):
        left = x0 + max(2, (y1 - y) // 3)
        right = x1 - max(2, (y1 - y) // 3)
        c.l([(left, y), (right, y)], 'wood_d' if shade == 'wood' else 'blue_d')
        c.l([(left + 1, y - 1), (right - 1, y - 1)], highlight)
        for x in range(left + 5 + ((y // 6) % 2) * 3, right, 13):
            c.l([(x, y - 4), (x, y - 1)], 'wood_d' if shade == 'wood' else 'blue_d')
    c.l([(x0 + 2, y1 - 1), (x1 - 2, y1 - 1)], highlight)
    c.l([(x0 + 6, y0 + 6), (mid, y0 + 1), (x1 - 6, y0 + 6)], highlight)


def log(c, x, y, length=28, radius=5):
    c.r((x, y - radius, x + length, y + radius), 'wood_d', 'ink')
    c.l([(x + 2, y - radius + 1), (x + length - 2, y - radius + 1)], 'wood_l')
    c.l([(x + 2, y + 1), (x + length - 2, y + 1)], 'wood')
    c.e((x + length - radius, y - radius, x + length + radius, y + radius), 'sand')
    c.e((x + length - radius + 2, y - radius + 2, x + length + radius - 2, y + radius - 2), 'wood_l', 'wood')
    c.dot(x + length, y, 'wood_d')


def wheel(c, x, y, radius=10):
    c.e((x-radius, y-radius, x+radius, y+radius), 'wood_d')
    c.e((x-radius+2, y-radius+2, x+radius-2, y+radius-2), 'night', 'wood_l')
    for dx, dy in ((radius-2, 0), (0, radius-2), (radius-3, radius-3), (radius-3, -radius+3)):
        c.l([(x-dx, y-dy), (x+dx, y+dy)], 'wood_l')
    c.e((x-2, y-2, x+2, y+2), 'gold')


def lantern(c, x, y, color='teal_l'):
    c.r((x-3, y-5, x+3, y+4), 'wood_d', 'ink')
    c.r((x-2, y-3, x+2, y+2), color, 'gold')
    c.r((x-1, y-2, x, y+1), 'white')
    c.l([(x-2, y-6), (x, y-8), (x+2, y-6)], 'ink')


def tower(c, name):
    evo = name.endswith('_evo')
    kind = name.removeprefix('tower_').removesuffix('_evo')
    # Consistent mounting foot: central bottom pixel y=46 for every tower.
    c.p([(5, 41), (15, 37), (26, 41), (26, 43), (16, 46), (5, 43)], 'wood_d')
    c.p([(6, 40), (15, 36), (25, 40), (16, 43)], 'wood_l')
    c.l([(7, 41), (16, 44), (24, 41)], 'wood')
    if kind in ('arrow', 'repair'):
        wood(c, (9, 24, 22, 39), True)
        c.r((8, 28, 23, 30), 'wood_d', 'ink')
        c.l([(10, 29), (21, 29)], 'gold' if evo else 'wood_l')
        c.r((9, 36, 22, 38), 'wood_d')
        c.l([(9, 38), (22, 38)], 'wood_l')
    else:
        masonry(c, 8, 25, 23, 39, 'stone_l' if kind == 'frost' else 'stone')
        c.r((7, 36, 24, 39), 'stone_d', 'ink')
        c.l([(8, 37), (23, 37)], 'stone_l')
    if evo:
        c.l([(8, 40), (16, 43), (24, 40)], 'gold')
        c.dot(16, 44, 'yellow')
        c.dot(10, 33, 'gold')
        c.dot(21, 33, 'gold')
    if kind == 'arrow':
        c.r((14, 30, 17, 35), 'ink')
        c.p([(6, 23), (6, 19), (15, 15), (25, 19), (25, 23), (16, 27)], 'wood')
        c.p([(7, 19), (15, 15), (24, 19), (16, 23)], 'wood_l')
        for off in ((-3, 3) if evo else (0,)):
            y = 13 + off
            c.l([(6, y+3), (8, y), (12, y-2), (17, y-2), (22, y), (25, y+3)], 'ink', 3)
            c.l([(6, y+3), (8, y), (12, y-2), (17, y-2), (22, y), (25, y+3)], 'gold' if evo else 'wood_l')
            c.l([(6, y+3), (25, y+3)], 'cream')
            c.r((14, y-5, 16, y+9), 'wood_d', 'ink')
            c.l([(15, y+8), (15, y-4)], 'stone_l')
            c.p([(13, y-4), (15, y-8), (17, y-4)], 'stone_l')
        if evo:
            c.r((11, 23, 20, 25), 'gold', 'ink')
    elif kind == 'cannon':
        c.e((5, 20, 26, 31), 'stone_d')
        c.e((6, 18, 25, 28), 'stone', 'stone_l')
        if evo:
            c.p([(9, 25), (8, 12), (12, 7), (22, 10), (24, 23), (19, 28)], 'stone_d')
            c.e((8, 7, 22, 17), 'ink', 'gold')
            c.e((10, 9, 20, 15), 'night', 'stone')
            c.l([(10, 20), (22, 23)], 'gold', 2)
            c.l([(10, 24), (21, 27)], 'stone_l')
        else:
            c.p([(11, 25), (10, 12), (20, 10), (24, 24)], 'stone_d')
            c.l([(12, 13), (14, 22)], 'stone')
            c.e((9, 8, 21, 16), 'ink', 'stone_l')
            c.e((12, 10, 18, 14), 'night', 'ink')
            c.l([(12, 22), (23, 21)], 'stone')
        c.dot(24, 29, 'gold')
    elif kind == 'frost':
        c.p([(5, 26), (6, 21), (15, 17), (25, 21), (26, 26), (16, 30)], 'stone_l')
        c.p([(7, 21), (15, 18), (24, 21), (16, 25)], 'ice')
        if evo:
            crystal(c, 8, 24, 7, 13, 'blue_d', 'blue', 'ice')
            crystal(c, 24, 24, 7, 12, 'blue_d', 'blue', 'ice')
            crystal(c, 16, 26, 12, 23, 'blue_d', 'ice', 'white')
            c.l([(8, 27), (16, 31), (24, 27)], 'gold')
        else:
            crystal(c, 16, 25, 11, 18, 'blue_d', 'blue', 'ice')
        c.l([(11, 32), (12, 34), (11, 36)], 'ice')
        c.dot(20, 31, 'ice')
    elif kind == 'lightning':
        c.e((6, 22, 25, 30), 'stone_d')
        c.e((7, 21, 24, 28), 'gold')
        c.r((12, 11, 19, 25), 'wood_d', 'ink')
        for y in range(12, 25, 3):
            c.e((10 if evo else 11, y, 21 if evo else 20, y+4), 'orange', 'wood_d')
            c.l([(12, y+1), (18, y+1)], 'sand')
        c.l([(15, 7), (15, 24)], 'stone_d', 3)
        c.l([(14, 7), (14, 21)], 'stone_l')
        c.e((12, 4, 18, 9), 'gold')
        c.dot(14, 5, 'yellow')
        if evo:
            c.l([(7, 7), (4, 13), (8, 14), (4, 21)], 'teal_l')
            c.l([(23, 5), (26, 11), (22, 12), (27, 20)], 'ice')
            c.dot(7, 5, 'yellow')
            c.dot(25, 24, 'teal_l')
    elif kind == 'poison':
        c.p([(6, 17), (25, 17), (23, 27), (19, 30), (11, 29), (7, 25)], 'night')
        c.e((5, 12, 26, 22), 'stone_d')
        c.e((7, 14, 24, 20), 'green_l', 'green_d')
        c.e((10, 15, 15, 18), 'lime', None)
        c.e((19, 13, 22, 16), 'teal_l', 'green')
        c.l([(8, 22), (9, 25), (11, 27)], 'stone')
        if evo:
            for x, y in ((9, 7), (17, 4), (23, 9)):
                c.e((x-2, y-2, x+2, y+2), 'green_l', 'green')
                c.dot(x-1, y-1, 'lime')
            c.l([(21, 19), (21, 24), (23, 25), (23, 28)], 'lime', 2)
            c.r((12, 23, 18, 27), 'cream', 'ink')
            c.r((13, 22, 17, 28), 'cream')
            c.dot(13, 24, 'ink')
            c.dot(17, 24, 'ink')
            c.r((14, 27, 16, 28), 'ink')
            c.l([(7, 28), (12, 30), (22, 29)], 'gold')
        else:
            c.e((12, 8, 15, 11), 'green_l', 'green')
            c.dot(20, 8, 'lime')
    elif kind == 'repair':
        if evo:
            c.e((4, 21, 27, 31), 'stone_l', 'gold')
            c.e((6, 21, 25, 27), 'yellow', 'wood_d')
            c.e((9, 22, 22, 25), 'cream', None)
            c.p([(14, 24), (13, 16), (15, 10), (18, 16), (18, 24)], 'yellow', 'gold')
            c.l([(15, 23), (15, 14)], 'white')
            c.e((10, 7, 21, 13), 'gold')
            c.e((12, 8, 19, 11), 'cream', 'yellow')
            c.l([(8, 20), (8, 15), (10, 12)], 'yellow')
            c.l([(24, 21), (24, 17), (22, 14)], 'yellow')
            c.dot(7, 12, 'cream')
            c.dot(24, 11, 'cream')
        else:
            c.p([(7, 26), (6, 20), (16, 16), (25, 20), (25, 25), (16, 29)], 'wood')
            c.p([(7, 20), (16, 16), (24, 20), (16, 24)], 'wood_l')
            c.l([(9, 22), (9, 13), (14, 9), (23, 9)], 'ink', 3)
            c.l([(9, 22), (9, 13), (14, 9), (23, 9)], 'wood_l')
            lantern(c, 21, 17)
            c.l([(10, 28), (17, 19)], 'ink', 3)
            c.l([(10, 28), (17, 19)], 'wood_l')
            c.p([(12, 17), (15, 14), (22, 19), (19, 22)], 'stone_l')
    return c.im


def saw(c, x, y):
    c.p([(x, y+9), (x+6, y+1), (x+35, y+1), (x+40, y+8), (x+30, y+11)], 'stone')
    c.l([(x+4, y+8), (x+7, y+9), (x+10, y+7), (x+13, y+9), (x+16, y+7), (x+19, y+9), (x+22, y+7), (x+25, y+9)], 'ink')
    c.r((x+30,y+2,x+38,y+6), 'wood_l', 'wood_d')


def sawhorse(c, x, y):
    c.l([(x+4,y+3),(x,y+17)],'ink',4)
    c.l([(x+4,y+3),(x+12,y+17)],'ink',4)
    c.l([(x+30,y+3),(x+24,y+17)],'ink',4)
    c.l([(x+30,y+3),(x+36,y+17)],'ink',4)
    c.l([(x+4,y+3),(x,y+16)],'wood_l',2)
    c.l([(x+30,y+3),(x+35,y+16)],'wood',2)
    wood(c,(x+1,y,x+33,y+6))
    log(c,x-3,y-1,39,4)


def shed(c, x0, y0, x1, y1, level=0):
    # Deep open front below a foreshortened roof.
    c.r((x0+6,y0+18,x1-6,y1-3),'wood_d','ink')
    wood(c,(x0+6,y0+18,x0+10,y1),True)
    wood(c,(x1-10,y0+18,x1-6,y1),True)
    roof(c,x0,y0,x1,y0+(y1-y0)*.62,
         'wood' if level<2 else 'blue_d', 'wood_l' if level<2 else 'blue')
    c.r((x0+5,y1-3,x1-5,y1),'wood','ink')
    c.l([(x0+7,y1-2),(x1-7,y1-2)],'wood_l')


def lumberyard(c, level):
    # Aligned dirt-free apron and south-most log stack in all levels.
    sx = 15 if level < 2 else 8
    sy = 25 if level == 0 else 15
    ex = 84 if level == 0 else 94
    shed(c,sx,sy,ex,78,level)
    for x in range(sx+16,ex-10,11):
        log(c,x,72,12,3)
    if level >= 1:
        c.p([(54,76),(105,76),(111,90),(48,90)],'wood_d')
        c.p([(59,79),(100,79),(104,87),(54,87)],'ink')
        c.l([(55,78),(104,78)],'wood_l')
        c.l([(54,86),(104,86)],'wood_l')
        c.l([(77,73),(84,91)],'stone_l',2)
        for y in range(75,90,3): c.dot(80+(y-81)//3,y,'stone_d')
    else:
        sawhorse(c,19,80)
        saw(c,49,82)
    # Pyramidal rack of exposed log ends.
    for i in range(3): log(c,75+i*3,99-i*9,25-i*3,5)
    if level == 2:
        # Vertical waterwheel attached at the right of a taller sawmill.
        c.r((101,39,118,81),'wood_d','ink')
        c.e((94,37,122,83),'wood','ink')
        c.e((98,41,118,79),'night','wood_l')
        for dy in range(-16,17,8):
            c.l([(99,60+dy),(118,60-dy)],'wood_l',2)
        c.l([(108,40),(108,80)],'wood_l',2)
        for yy in (39,47,57,67,77):
            c.r((97,yy,101,yy+3),'wood_l','ink')
            c.r((116,yy,121,yy+3),'wood','ink')
        c.e((104,56,112,64),'gold')
        # Opaque pixel stream, not a translucent shadow.
        c.p([(97,85),(123,85),(119,91),(97,91)],'teal_d')
        c.l([(101,86),(117,86)],'blue')
        c.l([(105,89),(121,89)],'ice')
        saw(c,21,82)
    return c.im


def quarry(c, level):
    # Tiered exposed rock strata are seen from above, front cut faces down.
    c.p([(8,72),(7,38),(20,24),(43,17),(70,20),(90,31),(102,65),(95,79)],'stone_d')
    c.p([(8,38),(20,24),(43,17),(70,20),(90,31),(90,43),(69,38),(42,33),(24,40)],'stone')
    c.p([(24,40),(42,33),(69,38),(90,43),(84,53),(61,49),(40,48),(24,55)],'stone_l')
    c.p([(24,55),(40,48),(61,49),(84,53),(80,62),(54,58),(35,61)],'stone')
    c.l([(25,42),(42,36),(60,40)],'cream')
    c.l([(9,59),(23,62),(24,74)],'ink')
    c.l([(62,24),(56,34),(65,38)],'stone_d')
    c.l([(74,40),(67,46),(74,51)],'stone_d')
    for y, start in ((88,16),(77,23)):
        for i in range(3):
            x=start+i*19
            c.r((x,y-8,x+16,y+7),'stone','ink')
            c.p([(x,y-8),(x+5,y-13),(x+20,y-13),(x+16,y-8)],'stone_l')
            c.l([(x+1,y-7),(x+15,y-7)],'cream')
            c.l([(x+3,y+5),(x+13,y+5)],'stone_d')
    if level>=1:
        # Timber tripod crane, beam, pulley, hook and suspended dressed block.
        c.l([(83,34),(69,99)],'ink',7)
        c.l([(83,34),(98,99)],'ink',7)
        c.l([(83,34),(70,98)],'wood_l',3)
        c.l([(83,34),(97,98)],'wood',3)
        wood(c,(56,29,114,35))
        c.l([(65,31),(83,20),(105,31)],'ink',3)
        c.l([(65,31),(83,20),(105,31)],'wood_l')
        c.e((106,28,114,36),'gold')
        c.l([(110,36),(110,65),(106,69),(104,65)],'stone_l')
        c.r((98,72,119,85),'stone','ink')
        c.p([(98,72),(103,68),(120,68),(119,72)],'stone_l')
        c.l([(100,72),(108,62),(117,72)],'wood_d')
    else:
        c.l([(89,80),(101,93)],'wood_l',3)
        c.p([(82,79),(90,73),(100,79),(98,82),(90,78),(84,82)],'stone_l')
    if level==2:
        # Quarry cart on a short wooden rail at front right.
        c.l([(64,102),(120,102)],'wood_d',3)
        wheel(c,84,99,6)
        wheel(c,111,99,6)
        wood(c,(78,84,117,97))
        c.p([(78,84),(84,78),(120,78),(117,84)],'wood_l')
        for x,y in ((88,83),(101,81),(111,84)):
            stone(c,x,y,13,10)
        c.l([(79,92),(116,92)],'gold')
        c.r((11,99,57,104),'stone_d','ink')
        c.l([(13,100),(55,100)],'stone_l')
    return c.im


def workshop(c,level):
    x0 = (26,17,8)[level]
    x1 = (117,127,135)[level]
    y0 = (31,22,10)[level]
    shed(c,x0,y0,x1,105,level)
    # Inset interior bench and clearly recognizable spoked wagon wheel.
    wood(c,(x0+17,91,x0+53,99))
    c.l([(x0+20,99),(x0+20,108)],'wood_d',3)
    c.l([(x0+50,99),(x0+50,108)],'wood_d',3)
    wheel(c,x0+29,87,12)
    c.r((x0+45,80,x0+50,89),'stone_l','ink')
    c.l([(x0+47,87),(x0+42,99)],'wood_l',2)
    c.l([(x0+12,73),(x0+12,87)],'stone_l')
    c.l([(x0+7,74),(x0+17,74)],'stone_l',3)
    if level>=1:
        # Roof chimney and forge at the open right-front bay.
        masonry(c,x1-30,y0+4,x1-19,y0+22)
        c.p([(x1-32,y0+4),(x1-28,y0),(x1-17,y0),(x1-17,y0+4)],'stone_l')
        c.r((x1-27,80,x1-9,104),'stone_d','ink')
        c.e((x1-25,82,x1-11,94),'ink')
        c.p([(x1-23,92),(x1-22,87),(x1-19,89),(x1-17,84),(x1-13,92)],'orange','red_d')
        c.dot(x1-18,90,'yellow')
        c.p([(x1-24,76),(x1-10,76),(x1-11,80),(x1-19,80),(x1-20,84),(x1-24,84)],'stone_l')
    if level==2:
        # A visible armored wagon-in-progress sits on trestles in the open bay.
        c.r((56,75,95,92),'wood_d','ink')
        c.p([(55,75),(63,67),(101,67),(95,75)],'wood_l')
        for x in range(59,95,7):
            c.l([(x,75),(x+7,68)],'wood_d')
        c.r((58,80,94,92),'stone','ink')
        c.l([(59,81),(93,81)],'stone_l')
        for x in (62,76,90):
            c.l([(x,82),(x,91)],'stone_d')
            c.dot(x+2,83,'gold')
            c.dot(x+2,89,'gold')
        wheel(c,64,99,8)
        wheel(c,91,99,8)
        # Reinforced king-post truss ornament above entrance.
        c.l([(47,64),(72,54),(99,64)],'gold')
        c.l([(72,55),(72,64)],'gold')
    log(c,11,116,30,4)
    c.r((107,111,126,120),'wood','ink')
    c.l([(109,112),(124,119)],'wood_l')
    c.l([(124,112),(109,119)],'wood_l')
    return c.im


def town_wall(c,level):
    if level==0:
        # Differently sharpened palisade stakes and their upper surfaces.
        for i,x in enumerate(range(6,122,9)):
            top=31+(i%3)*3
            c.p([(x,82),(x,top+7),(x+4,top),(x+8,top+7),(x+8,82)],'wood')
            c.l([(x+1,top+8),(x+1,80)],'wood_l')
            c.l([(x+6,top+8),(x+6,80)],'wood_d')
            c.p([(x+1,top+7),(x+4,top+1),(x+6,top+7)],'sand',None)
        for y in (52,72):
            wood(c,(5,y,121,y+4))
            for x in range(10,120,18):c.dot(x,y+2,'stone_l')
    else:
        masonry(c,5,45,122,82)
        c.p([(5,45),(15,31),(114,31),(122,45)],'stone_l')
        for x in range(17,114,12):c.l([(x,32),(x-8,43)],'stone')
        c.l([(7,44),(120,44)],'cream')
        c.r((5,79,122,84),'stone_d','ink')
        c.l([(6,80),(121,80)],'stone_l')
        if level==2:
            # Raised parapet and crenellations; small gate tower is frontal.
            c.r((6,35,121,46),'stone','ink')
            for x in range(6,122,14):
                c.r((x,29,min(x+7,121),40),'stone','ink')
                c.r((x+1,30,min(x+6,120),32),'stone_l')
            masonry(c,44,24,83,84)
            c.p([(44,24),(51,13),(77,13),(83,24)],'stone_l')
            c.r((43,23,84,29),'stone','ink')
            for x in range(44,84,12):
                c.r((x,10,x+6,24),'stone','ink')
                c.r((x+1,11,x+5,14),'stone_l')
            c.p([(57,81),(57,56),(61,50),(67,50),(72,56),(72,81)],'ink')
            c.p([(59,80),(59,57),(62,53),(66,53),(70,57),(70,80)],'wood')
            for x in range(60,70,3):c.l([(x,58),(x,79)],'wood_d')
            c.l([(59,66),(70,66)],'stone_d',2)
            c.r((61,35,66,43),'ink')
            c.dot(66,70,'gold')
            c.l([(85,13),(85,40)],'wood_d',2)
            c.p([(86,14),(98,17),(95,23),(86,21)],'red')
            c.l([(87,15),(95,17)],'orange')
    # Same ground baseline in all three upgrades.
    c.r((8,85,119,87),'stone_d','ink')
    c.l([(10,85),(116,85)],'stone_l')
    return c.im


def render(name,w,h,frame=0):
    if name not in NAMES:
        raise KeyError(name)
    c=Canvas(w,h)
    if name.startswith('tower_'):
        assert (w,h)==(32,48)
        return tower(c,name)
    assert 0<=frame<=2
    if name=='town_lumberyard':return lumberyard(c,frame)
    if name=='town_quarry':return quarry(c,frame)
    if name=='town_workshop':return workshop(c,frame)
    if name=='town_wall':return town_wall(c,frame)
    raise AssertionError(name)
