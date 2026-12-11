"""Native integer-pixel character animation. No image resampling or rotations."""
from pixel_core import Canvas, crystal, stone
import math

HEROES = {'hero_hunter', 'hero_warrior', 'hero_warlock', 'hero_engineer'}
NPCS = {'npc_trapper', 'npc_herbalist', 'npc_veteran', 'npc_wanderer', 'npc_soldier', 'npc_villager'}
ENEMIES = {'enemy_crawler', 'enemy_armored', 'enemy_charger', 'enemy_spitter', 'enemy_splitter', 'enemy_bomber', 'enemy_healer', 'enemy_bat', 'enemy_burrower', 'enemy_siege', 'enemy_horned', 'enemy_thief', 'enemy_pod', 'enemy_shell', 'enemy_kidnapper'}
BOSSES = {'boss_hornking', 'boss_broodmother', 'boss_acidqueen'}
NAMES = HEROES | NPCS | ENEMIES | BOSSES


def human(name, frame):
    c = Canvas(32, 48)
    is_hero = name in HEROES
    kind = name.split('_', 1)[1]
    walk = [0, -2, -1, 2, 1][frame] if is_hero and frame < 5 else [-2, -1, 2, 1][frame % 4]
    if is_hero and frame == 5:
        # Deliberately drawn prone pose, not a rotated upright sprite.
        c.p([(4,36),(12,32),(22,34),(27,40),(22,44),(9,44),(3,41)], 'wood_d')
        color = {'hunter':'green','warrior':'stone','warlock':'blue_d','engineer':'wood'}[kind]
        c.p([(9,35),(20,34),(21,42),(9,43),(6,40)], color)
        c.e((21,34,28,41),'skin','ink')
        c.r((24,35,28,38),'skin')
        c.l([(5,37),(2,36),(2,40),(7,42)],'ink',2)
        c.l([(13,39),(18,40),(23,42)],'skin_d',2)
        c.l([(7,35),(14,34),(20,35)],'stone_l' if kind=='warrior' else 'wood_l')
        c.dot(27,37,'ink')
        return c.im
    cloth = {'hunter':'green','warrior':'stone','warlock':'blue_d','engineer':'wood',
             'trapper':'wood_l','herbalist':'green_d','veteran':'stone_d',
             'wanderer':'soil','soldier':'blue','villager':'cream'}[kind]
    light = {'hunter':'green_l','warrior':'stone_l','warlock':'blue','engineer':'wood_l',
             'trapper':'cream','herbalist':'green','veteran':'stone','wanderer':'wood_l',
             'soldier':'ice','villager':'white'}[kind]
    # Far leg, separately jointed; feet stay on the common y=45 baseline.
    c.p([(13,32),(18,32),(18+walk,39),(17+walk,42),(20+walk,44),(19+walk,45),(13+walk,45),(12+walk,41)],'wood_d')
    c.l([(15,34),(15+walk,40),(16+walk,43)],'wood')
    # Weapon or pack behind the torso.
    if kind in ('trapper','hunter'):
        c.l([(7,18),(3,24),(3,34),(7,39)],'ink',3)
        c.l([(7,18),(4,24),(4,33),(7,38)],'wood_l')
        c.l([(7,18),(7,38)],'cream')
    if kind == 'engineer':
        c.l([(7,16),(5,32)],'ink',3)
        c.l([(7,16),(5,32)],'wood_l')
        c.l([(2,23),(11,27)],'stone',2)
        c.l([(3,23),(7,20),(11,26)],'ink')
    # Shadow side of body and far sleeve.
    c.p([(12,19),(21,19),(25,25),(24,31),(19,30),(18,37),(8,36),(9,24)],cloth)
    c.p([(11,22),(18,22),(18,34),(10,33),(8,29)],light,None)
    c.p([(11,33),(18,33),(16,39),(14-walk,42),(15-walk,44),(20-walk,44),(20-walk,45),(12-walk,45),(10-walk,41)],'wood_d')
    c.l([(12,35),(13,39),(13-walk,42)],'wood_l')
    if kind in ('warlock','wanderer'):
        c.p([(11,25),(20,24),(23,42),(18,43),(16,40),(13,43),(8,42)],cloth)
        c.l([(11,26),(10,39),(13,41)],light)
        c.l([(17,30),(18,40)],'night')
    # Belt and separate free arm swing.
    c.r((9,29,20,31),'wood_d')
    c.r((15,29,17,31),'gold','ink')
    c.p([(11,21),(15,22),(16+walk,29),(20+walk,31),(19+walk,34),(13+walk,32),(10,27)],cloth)
    c.l([(11,22),(12,27),(15+walk,30)],light)
    c.e((17+walk,30,21+walk,34),'skin','ink')
    # Head: upper scalp visible, profile face and nose towards the right.
    c.p([(12,9),(19,7),(24,11),(25,16),(28,18),(25,20),(24,23),(18,24),(13,20)],'skin_d')
    c.p([(18,11),(23,11),(24,16),(27,18),(24,18),(23,21),(20,21),(17,17)],'skin',None)
    c.dot(24,16,'ink')
    c.l([(23,20),(25,20)],'wood_d')
    if kind in ('hunter','warlock','wanderer'):
        c.p([(11,12),(13,7),(20,5),(24,8),(26,13),(22,12),(18,13),(17,20),(13,22),(10,18)],cloth)
        c.l([(13,11),(16,8),(20,7),(23,9)],light)
        c.l([(13,13),(12,18),(14,20)],light)
    elif kind in ('warrior','soldier','veteran'):
        c.p([(11,12),(13,7),(19,6),(24,9),(25,14),(22,15),(20,13),(15,14),(15,19),(12,19)],'stone_d')
        c.p([(12,11),(15,8),(20,8),(23,10),(23,12),(14,13)],'stone',None)
        c.l([(14,9),(19,8),(22,9)],'stone_l')
        c.r((13,14,15,19),'stone')
        if kind=='warrior':
            c.p([(11,20),(17,19),(20,23),(17,25),(12,24),(8,26),(8,22)],'cream')
            c.r((16,24,20,28),'stone_d','ink')
            c.l([(17,24),(19,24)],'stone_l')
        if kind=='veteran': c.l([(21,17),(22,19)],'red_d')
    elif kind == 'herbalist':
        c.p([(11,12),(12,8),(19,6),(23,8),(24,12),(19,10),(16,13),(15,19),(11,17)],'stone_l')
        c.l([(13,9),(18,8),(21,8)],'white')
        c.p([(20,20),(24,21),(22,27),(18,25),(17,21)],'stone_l')
    elif kind=='engineer':
        c.p([(11,12),(12,8),(19,6),(23,8),(25,11),(20,10),(16,13),(15,18),(11,16)],'wood_d')
        c.l([(11,12),(22,10)],'gold',2)
        c.e((14,9,18,13),'teal_d','gold')
        c.e((20,8,24,12),'teal_d','gold')
        c.dot(15,10,'ice'); c.dot(21,9,'ice')
    else:
        c.p([(12,12),(13,8),(20,7),(24,10),(23,12),(18,11),(16,15),(12,16)],'wood_d')
    if kind == 'trapper':
        c.p([(19,20),(24,20),(24,24),(20,28),(17,24)],'wood_d')
        c.l([(19,22),(20,25),(22,22)],'wood_l')
        c.p([(9,20),(13,20),(15,24),(11,25),(7,23)],'cream')
    if kind == 'hunter':
        c.l([(12,20),(20,29)],'wood_d',2)
        for x,y in [(13,23),(15,25),(17,27)]:
            c.p([(x,y-2),(x+3,y-1),(x+1,y+2)],'stone_l')
    elif kind == 'warrior':
        ax=24+walk//2
        c.l([(ax,21),(ax-2,38)],'ink',3)
        c.l([(ax,21),(ax-2,38)],'wood_l')
        c.p([(ax-2,20),(ax+3,17),(ax+5,18),(ax+5,26),(ax+2,28),(ax-2,25)],'stone')
        c.l([(ax+4,19),(ax+4,25)],'stone_l')
    elif kind == 'warlock':
        c.l([(27,17),(25,42)],'ink',3)
        c.l([(27,17),(25,42)],'wood_l')
        crystal(c,27,19,6,12,'blue_d','blue','ice')
        c.l([(27,8),(29,10),(26,12),(28,14)],'yellow')
    elif kind == 'engineer':
        c.p([(10,24),(17,24),(19,37),(10,37)],'wood_d')
        c.r((11,30,17,34),'wood')
        c.l([(12,26),(12,32)],'stone_l')
        c.l([(15,27),(16,31)],'stone')
        c.l([(11,36),(17,36)],'wood_l')
    elif kind in ('herbalist','villager'):
        c.l([(20,23),(9,32)],'wood_d',2)
        c.p([(6,30),(12,30),(14,37),(8,39),(5,35)],'wood')
        c.l([(7,31),(11,31)],'wood_l')
        if kind=='herbalist':
            c.l([(7,31),(5,26)],'green_l')
            c.l([(8,31),(9,25)],'green')
            c.p([(8,26),(11,24),(12,27),(9,28)],'green_l')
    elif kind=='veteran':
        c.p([(7,27),(14,26),(17,30),(16,38),(12,41),(7,37)],'stone')
        c.p([(9,28),(13,28),(15,31),(14,36),(12,38),(9,35)],'wood_d')
        c.l([(8,30),(15,35)],'stone_l')
    elif kind=='soldier':
        c.l([(27,17),(25,43)],'ink',3)
        c.l([(27,17),(25,43)],'wood_l')
        c.p([(27,6),(29,15),(26,18),(25,14)],'stone_l')
    return c.im


class G:
    """Map design coordinates to integer positions at the actual canvas size."""
    def __init__(self,w,h): self.c=Canvas(w,h);self.w=w;self.h=h
    def pt(self,x,y):return (2+round(x*(self.w-5)/100),2+round(y*(self.h-5)/100))
    def p(self,pts,fill,outline='ink'):self.c.p([self.pt(x,y) for x,y in pts],fill,outline)
    def e(self,box,fill,outline='ink'):
        self.c.e((*self.pt(*box[:2]),*self.pt(*box[2:])),fill,outline)
    def l(self,pts,fill,width=1):self.c.l([self.pt(x,y) for x,y in pts],fill,width)
    def dot(self,x,y,fill):self.c.dot(*self.pt(x,y),fill)


def bug(g,x,y,s,frame,glow='teal',shell='purple'):
    # Independent thorax, head, mandibles and articulated alternating legs.
    spread=[-6,-2,6,2][frame%4]
    for i in range(3):
        a=x-20*s+i*15*s
        g.l([(a,y+2*s),(a-8*s,y+18*s),(a+spread*s,y+29*s)],'ink',2)
        g.l([(a,y+2*s),(a-8*s,y+18*s),(a+spread*s,y+27*s)],shell)
        g.l([(a,y-9*s),(a-8*s,y-22*s),(a-spread*s,y-29*s)],'ink',2)
        g.l([(a,y-9*s),(a-8*s,y-22*s),(a-spread*s,y-27*s)],shell)
    g.e((x-31*s,y-19*s,x+19*s,y+18*s),shell)
    g.e((x-28*s,y-17*s,x+9*s,y+10*s),'night',None)
    g.p([(x-20*s,y-13*s),(x+2*s,y-16*s),(x+13*s,y-5*s),(x-5*s,y+10*s),(x-24*s,y+3*s)],shell,None)
    g.l([(x-18*s,y-14*s),(x-5*s,y-16*s),(x+6*s,y-11*s)],glow)
    g.l([(x-5*s,y-12*s),(x-2*s,y+12*s)],'ink')
    g.e((x+12*s,y-11*s,x+36*s,y+8*s),'night')
    g.p([(x+31*s,y-8*s),(x+42*s,y-12*s),(x+37*s,y-2*s),(x+42*s,y+6*s),(x+32*s,y+3*s)],shell)
    g.dot(x+29*s,y-6*s,'teal_l')


def monster(name,w,h,frame):
    g=G(w,h); t=frame%4; a=[-4,-1,4,1][t]
    if name in ('enemy_crawler','enemy_bomber','enemy_pod','enemy_shell','enemy_siege'):
        bug(g,47,60,.92,t)
        if name=='enemy_crawler':
            g.p([(21,48),(38,42),(51,47),(45,58),(31,63)],'teal_d')
            g.l([(26,49),(38,46),(45,49)],'teal_l')
        elif name=='enemy_bomber':
            g.e((15,31,62,72),'red_d')
            g.e((19,32,54,63),'red',None)
            for x,y in [(29,43),(43,41),(37,55)]: g.e((x-3,y-3,x+3,y+3),'orange','yellow')
            g.l([(27,34),(40,32),(49,37)],'yellow')
        elif name=='enemy_pod':
            for x,y,s in [(25,42,10),(43,35,12),(53,53,10),(31,60,11)]:
                g.e((x-s,y-s,x+s,y+s),'green_d')
                g.e((x-s+3,y-s+2,x+s-5,y+s-6),'green',None)
                g.dot(x-2,y-4,'lime' if t%2 else 'teal_l')
        elif name=='enemy_shell':
            g.p([(13,41),(28,26),(49,28),(64,39),(61,67),(41,76),(18,64)],'stone_d')
            g.p([(17,41),(29,30),(46,31),(48,65),(39,71),(21,62)],'purple',None)
            g.l([(19,41),(30,33),(44,34)],'stone')
            for x,y in [(20,46),(26,59),(40,63),(54,46),(52,60)]:g.e((x-1,y-1,x+1,y+1),'stone_l',None)
            g.l([(47,31),(49,68)],'ink')
            g.l([(25,40),(40,38),(45,44)],'teal')
        else:
            g.p([(13,51),(20,34),(55,29),(66,49),(59,67),(20,73)],'wood_d')
            for x,y in [(29,48),(48,45),(40,58)]:
                xx,yy=g.pt(x,y);stone(g.c,xx,yy,max(8,w//4),max(6,h//5))
            g.l([(17,55),(61,54)],'wood_l',2)
            g.l([(22,36),(20,66)],'wood_l')
    elif name=='enemy_splitter':
        bug(g,40,43,.68,t)
        bug(g,48,71,.72,(t+2)%4)
        g.p([(24,48),(52,40),(63,54),(47,64),(27,59)],'purple')
        g.l([(30,50),(42,48),(49,54),(45,59)],'teal')
    elif name in ('enemy_charger','enemy_horned','boss_hornking'):
        king=name=='boss_hornking'
        # Quadruped legs, anchored to the same lower baseline.
        for x,front in [(27,False),(58,False),(36,True),(70,True)]:
            k=a if front else -a
            g.p([(x,61),(x+10,60),(x+8+k,82),(x+12+k,91),(x+2+k,96),(x-3+k,94),(x+1,78)],'purple' if front else 'night')
            g.l([(x+3,65),(x+3+k,82)],'stone_d')
            g.l([(x+1+k,93),(x+9+k,93)],'stone')
        g.p([(10,40),(20,27),(48,23),(68,30),(77,46),(71,66),(53,75),(22,70),(11,57)],'night')
        g.p([(14,40),(25,31),(48,28),(63,33),(64,53),(43,63),(20,59)],'purple',None)
        g.l([(22,33),(40,29),(52,31)],'stone_d',2)
        # Forward neck and squared head.
        g.p([(60,35),(74,31),(84,41),(91,48),(94,65),(85,74),(72,72),(63,58)],'night')
        g.p([(69,38),(76,36),(82,43),(86,54),(80,62),(71,57)],'purple',None)
        g.l([(89,62),(93,64),(90,67)],'stone_d')
        g.dot(83,48,'teal_l')
        if name=='enemy_charger':
            g.p([(81,39),(98,26),(94,47),(88,51)],'stone_l')
            g.p([(79,39),(80,30),(88,24),(87,40)],'stone')
        else:
            g.p([(69,38),(60,24),(60,12),(67,5),(65,20),(75,30),(80,35)],'stone')
            g.p([(77,36),(81,23),(91,19),(96,9),(95,27),(88,40),(82,45)],'stone_l')
            g.l([(63,13),(65,23),(72,31)],'cream')
        g.p([(12,44),(4,37),(2,28),(8,35),(16,37)],'night')
        for pts in [[(27,37),(35,43),(32,53),(43,57)],[(50,34),(48,44),(58,49)],[(69,50),(75,57),(72,64)]]:
            g.l(pts,'teal_l' if king else 'teal')
        if king:
            for x,y in [(29,43),(46,50),(60,42),(79,61)]:
                g.l([(x-2,y-3),(x+1,y),(x-1,y+5)],'teal_l',2)
            g.p([(32,27),(34,13),(41,23),(46,11),(49,24),(56,19),(57,29)],'night')
            g.l([(28,64),(45,67),(59,61)],'stone_d',2)
    elif name=='enemy_spitter':
        g.p([(8,73),(12,53),(23,39),(44,31),(65,37),(71,53),(87,54),(95,65),(91,80),(61,88),(21,84)],'night')
        g.e((17,37,67,77),'purple')
        g.e((20,35,55,68),'teal_d')
        g.e((25,39,47,59),'green',None)
        g.l([(28,42),(37,39),(45,42)],'lime')
        g.e((69,57,94,77),'ink')
        g.l([(74,59),(86,59)],'teal')
        g.dot(82,71,'green_l')
        g.l([(13,78),(28,82),(50,83),(74,81)],'purple',2)
        g.p([(75,50),(81,38+a),(84,50)],'purple')
        g.dot(82,43+a,'teal_l')
    elif name=='enemy_healer':
        for x,k in [(39,a),(64,-a)]:
            g.l([(x,66),(x-7+k,81),(x-4+k,96),(x+8+k,96)],'ink',3)
            g.l([(x,66),(x-7+k,81),(x-4+k,94)],'purple')
        g.p([(28,55),(37,37),(59,38),(75,62),(67,77),(43,76)],'purple')
        g.e((24,12,65,50),'teal_d')
        g.e((29,15,59,42),'green')
        g.e((34,18,50,30),'lime',None)
        g.p([(64,46),(78,46),(87,57),(82,67),(72,62)],'night')
        g.dot(81,54,'teal_l')
        for pts in [[(70,64),(85,76+a),(94,78+a)],[(47,67),(53,85),(63,87)]]:
            g.l(pts,'ink',3); g.l(pts,'purple')
        g.l([(36,49),(47,55),(57,51)],'teal')
    elif name=='enemy_bat':
        up=[-10,-2,9,1][t]
        # Ragged four-pronged membranes rather than a translated silhouette.
        g.p([(47,45),(23,18+up),(4,9+up),(10,33),(3,46),(19,43),(28,62),(40,56)],'night')
        g.p([(45,48),(25,28+up),(12,22+up),(17,37),(10,41),(23,40),(29,54)],'purple',None)
        g.p([(54,43),(73,19+up),(96,11+up),(90,34),(98,49),(81,44),(73,62),(62,57)],'night')
        g.p([(58,45),(76,28+up),(89,21+up),(84,37),(91,43),(79,41),(73,54)],'purple',None)
        g.l([(27,29+up),(33,45),(28,57)],'stone_d')
        g.l([(76,29+up),(69,45),(73,57)],'stone_d')
        g.e((39,34,64,72),'night')
        g.p([(46,37),(45,23),(52,32),(60,29),(66,40),(70,46),(62,55),(50,53)],'purple')
        g.dot(62,42,'teal_l')
        g.l([(47,68),(47+a,77),(52+a,79)],'purple',2)
        g.l([(59,68),(62-a,77),(67-a,79)],'purple',2)
        g.e((34,89,72,96),'night',None)
    elif name=='enemy_burrower':
        g.e((10,76,74,96),'wood_d')
        g.e((16,79,70,91),'ink')
        for i in range(5):
            x=31+i*7+a*i/3; y=76-i*8
            g.e((x-14,y-12,x+13,y+11),'night')
            g.p([(x-12,y-5),(x-7,y-10),(x+5,y-9),(x+9,y),(x-4,y+4)],'purple',None)
            g.l([(x-7,y-8),(x+2,y-8)],'teal')
        g.p([(61,30),(69,20),(96,27),(82,40),(65,47)],'stone_d')
        for i in range(3):g.l([(66+i*7,25),(72+i*6,35)],'stone_l')
        g.dot(69,37,'teal_l')
        for x in (15,64,75):g.p([(x,88),(x+2,84-t),(x+7,90)],'soil')
    elif name=='enemy_thief':
        for x,k in [(31,a),(57,-a)]:
            g.l([(x,65),(x-7+k,83),(x+2+k,95),(x+12+k,95)],'ink',3)
            g.l([(x,65),(x-7+k,83),(x+2+k,93)],'purple')
        g.l([(26,64),(13,65),(6,56),(9,42),(16,39)],'ink',3)
        g.l([(26,64),(13,64),(7,56),(10,43),(16,40)],'purple')
        g.e((24,40,62,76),'night')
        g.p([(39,48),(55,38),(63,23),(74,22),(81,35),(94,44),(87,55),(66,59),(58,69)],'purple')
        g.e((60,12,72,32),'night')
        g.e((63,17,69,29),'red_d',None)
        g.dot(80,38,'teal_l')
        g.l([(52,64),(70+a,72),(85+a,64)],'ink',3)
        g.l([(52,64),(70+a,72),(85+a,64)],'purple')
        for yy in (62,66,70):g.l([(82+a,66),(94,yy)],'stone')
        g.e((70,66,80,77),'teal')
    elif name=='enemy_armored':
        for x,k in [(31,a),(60,-a)]:
            g.p([(x,67),(x+15,68),(x+14+k,88),(x+20+k,94),(x+17+k,97),(x-2+k,97),(x-3+k,87)],'night')
            g.p([(x+2,72),(x+12,73),(x+10+k,85),(x+1+k,87)],'purple',None)
            g.l([(x+1+k,94),(x+15+k,94)],'stone_d')
        g.p([(17,39),(30,25),(61,27),(76,40),(79,69),(62,80),(31,76),(19,63)],'night')
        for y,xa,xb in [(30,31,58),(41,24,66),(53,26,68),(65,34,61)]:
            g.p([(xa,y),(xb,y),(xb+2,y+7),(xb-5,y+12),(xa+2,y+9)],'purple')
            g.l([(xa+2,y+1),(xb-2,y+1)],'stone_d')
        g.p([(63,25),(76,22),(86,29),(90,44),(80,51),(68,44)],'night')
        g.l([(73,29),(84,32)],'teal_l')
        for x,k in [(19,-a),(77,a)]:
            g.p([(x,41),(x+9,44),(x+13+k,66),(x+7+k,76),(x-2+k,71)],'purple')
            g.l([(x+1,43),(x+3+k,64)],'stone_d')
        g.p([(26,30),(21,15),(34,24),(43,12),(47,26),(57,16),(63,29)],'night')
    elif name=='enemy_kidnapper':
        for x,k in [(37,a),(63,-a)]:
            g.p([(x,62),(x+8,62),(x+5+k,83),(x+11+k,95),(x+8+k,97),(x-2+k,96),(x-3+k,84)],'night')
            g.l([(x+2,64),(x+1+k,84),(x+4+k,93)],'purple')
        g.p([(29,29),(53,25),(70,34),(72,56),(65,75),(35,72),(26,49)],'purple')
        g.l([(34,33),(33,50),(39,64)],'stone_d')
        g.p([(60,17),(67,9),(77,13),(82,24),(89,29),(83,37),(74,34),(66,27)],'night')
        g.dot(80,23,'teal_l')
        # Captured herbalist draped across the shoulder, separate head and dangling limbs.
        g.p([(14,22),(26,18),(48,19),(60,28),(54,34),(29,29),(18,31)],'green_d')
        g.e((7,18,23,31),'skin')
        g.p([(7,22),(8,17),(14,14),(22,17),(23,21),(17,20),(12,24)],'stone_l')
        g.l([(29,24),(30,39),(25,46)],'ink',3)
        g.l([(29,24),(30,39),(25,45)],'cream')
        g.l([(45,25),(55,40),(61,40)],'wood_d',3)
        g.l([(45,25),(55,38),(61,39)],'green')
        g.p([(64,35),(76,37),(74,56),(61,58),(49,38),(50,33),(55,34),(65,46)],'night')
        g.l([(68,38),(68,50),(63,52),(55,38)],'purple',2)
    elif name=='boss_broodmother':
        # Rooted nest with four independently pulsing egg clusters, exposed maw and hatchlings.
        for i in range(7):
            x=10+i*13
            g.p([(48,69),(x+8,80),(x+12,94),(x+3,97),(x+1,91),(x-3,95),(x-7,93),(x-2,86)],'night')
            g.l([(48,71),(x+7,83),(x+7,91)],'purple',2)
        g.p([(17,64),(19,38),(29,20),(54,13),(75,22),(88,47),(82,76),(60,87),(30,83)],'night')
        g.p([(22,54),(30,27),(52,19),(72,27),(78,51),(65,73),(36,71)],'purple',None)
        for i,(x,y,r) in enumerate([(29,41,13),(44,28,15),(65,36,14),(73,58,15),(31,63,14),(49,58,12)]):
            pulse = 1 if (t+i)%4==0 else 0
            g.e((x-r-pulse,y-r-pulse,x+r+pulse,y+r+pulse),'teal_d')
            g.e((x-r+3,y-r+2,x+r-6,y+r-7),'green_d',None)
            g.l([(x-r+4,y-3),(x-2,y-r+4),(x+5,y-r+5)],'teal',2)
            g.dot(x-3,y-6,'teal_l')
        g.e((39,64,67,83),'ink')
        for x in range(42,65,6):g.p([(x,66),(x+3,66),(x+1,73)],'stone_l')
        for x in range(44,65,6):g.p([(x,81),(x+3,80),(x+2,75)],'stone')
        for x,y in [(17,84),(70,86)]:
            g.e((x,y,x+12,y+7),'purple')
            g.dot(x+10,y+3,'teal_l')
            for dx in (2,6,10):g.l([(x+dx,y+5),(x+dx+(t%2*2-1),y+10)],'ink')
        for x,y in [(48,12),(25,29),(81,43)]:g.p([(x,y+4),(x-3,y-7),(x+4,y+1),(x+6,y-5),(x+7,y+8)],'night')
    elif name=='boss_acidqueen':
        # Wings remain opaque with sparse pixel lattice, as required by binary alpha.
        flap=[-3,3,8,2][t]
        for mirror in (-1,1):
            sx=lambda x:50+mirror*x
            g.p([(sx(6),43),(sx(24),14+flap),(sx(42),7+flap),(sx(44),24+flap),(sx(28),53),(sx(10),62)],'teal_d')
            g.p([(sx(9),43),(sx(26),21+flap),(sx(39),15+flap),(sx(36),29+flap),(sx(22),48)],'blue',None)
            g.l([(sx(10),44),(sx(37),17+flap)],'ice')
            for j in range(3):g.l([(sx(17+j*6),33-j*5+flap),(sx(20+j*6),44-j*5+flap)],'teal_l')
        for x,k in [(37,a),(58,-a)]:
            g.l([(x,68),(x-5+k,87),(x+1+k,96)],'ink',3)
            g.l([(x,68),(x-5+k,87),(x+1+k,94)],'purple')
        g.e((30,42,72,81),'night')
        g.e((34,43,68,74),'green_d')
        for y in (50,59,68):g.l([(37,y),(48,y+3),(63,y-1)],'teal',2)
        g.e((42,45,58,66),'green',None)
        g.l([(43,48),(47,46),(51,47)],'lime',2)
        g.p([(39,32),(48,24),(61,29),(65,42),(56,51),(41,47)],'purple')
        g.p([(47,12),(54,9),(62,14),(64,25),(69,28),(60,32),(51,27)],'night')
        g.l([(57,17),(61,18)],'teal_l',2)
        g.p([(49,16),(44,3),(52,10),(58,2),(61,12),(68,7),(65,20)],'purple')
        for pts in [[(40,38),(23,52+a),(13,63+a),(20,67+a)],[(62,38),(79,45-a),(89,57-a),(87,65-a)]]:
            g.l(pts,'ink',3);g.l(pts,'purple')
        for x,y in [(32,70),(67,73)]:g.p([(x,y),(x-2,y+7),(x+1,y+10),(x+4,y+7)],'teal_l')
    else:
        raise KeyError(name)
    return g.c.im


def render(name,w,h,frame=0):
    if name not in NAMES: raise KeyError(name)
    if name in HEROES|NPCS:
        if (w,h)!=(32,48):raise ValueError('Human frames must be 32x48')
        return human(name,frame)
    return monster(name,w,h,frame)
