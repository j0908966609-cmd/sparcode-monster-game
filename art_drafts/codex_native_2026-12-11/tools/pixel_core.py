"""Native-resolution, integer-coordinate drawing; never resize production sprites."""
from PIL import Image, ImageDraw
import hashlib
import random

# 31 opaque colours + transparent. One shared palette for the entire collection.
PALETTE = {
    'ink': '#201f2c', 'night': '#302b40', 'purple': '#51415b',
    'stone_d': '#494a50', 'stone': '#73716b', 'stone_l': '#aaa28d',
    'cream': '#d8c9a3', 'white': '#f0dfb1',
    'wood_d': '#48352e', 'wood': '#75503a', 'wood_l': '#a87a4c',
    'sand': '#c09d68', 'soil': '#655442',
    'green_d': '#354439', 'green': '#526447', 'green_l': '#81905a',
    'lime': '#b1b971', 'teal_d': '#284d50', 'teal': '#427c77',
    'teal_l': '#79b8a0', 'blue_d': '#374b65', 'blue': '#607d92',
    'ice': '#a5c4c0', 'red_d': '#653f43', 'red': '#a45a4c',
    'orange': '#d18a4d', 'yellow': '#e4bb69', 'gold': '#af8b46',
    'skin_d': '#986b54', 'skin': '#c29673', 'pink': '#bf8590',
}


def rgba(color):
    if color is None:
        return (0, 0, 0, 0)
    color = PALETTE.get(color, color)
    if isinstance(color, tuple):
        return color
    return tuple(int(color[i:i + 2], 16) for i in (1, 3, 5)) + (255,)


def rng(name):
    return random.Random(int.from_bytes(hashlib.sha256(name.encode()).digest()[:8], 'big'))


class Canvas:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    def p(self, points, fill, outline='ink'):
        self.d.polygon([(round(x), round(y)) for x, y in points],
                       fill=rgba(fill), outline=rgba(outline) if outline else None)

    def r(self, box, fill, outline=None):
        box = tuple(round(v) for v in box)
        if box[2] < box[0] or box[3] < box[1]:
            return
        self.d.rectangle(box, fill=rgba(fill), outline=rgba(outline) if outline else None)

    def e(self, box, fill, outline='ink'):
        box = tuple(round(v) for v in box)
        if box[2] < box[0] or box[3] < box[1]:
            return
        self.d.ellipse(box, fill=rgba(fill), outline=rgba(outline) if outline else None)

    def l(self, points, fill, width=1):
        self.d.line([(round(x), round(y)) for x, y in points], fill=rgba(fill), width=width)

    def dot(self, x, y, fill):
        if 0 <= round(x) < self.w and 0 <= round(y) < self.h:
            self.d.point((round(x), round(y)), fill=rgba(fill))

    def paste(self, image, x=0, y=0):
        self.im.alpha_composite(image, (round(x), round(y)))


def crystal(c, x, y, w, h, dark='teal_d', mid='teal', light='teal_l'):
    c.p([(x, y-h), (x+w//2, y-h*3//4), (x+w//2, y-3),
         (x, y), (x-w//2, y-4), (x-w//2, y-h*3//4)], dark)
    c.p([(x, y-h+1), (x+w//2-1, y-h*3//4), (x, y-3)], mid, None)
    c.p([(x, y-h+1), (x-w//2+1, y-h*3//4), (x-1, y-4)], light, None)


def stone(c, x, y, w, h, moss=False):
    c.p([(x-w//2, y-h//3), (x-w//3, y-h), (x+w//5, y-h-2),
         (x+w//2, y-h//2), (x+w//2-1, y-1), (x, y+2), (x-w//2, y)], 'stone_d')
    c.p([(x-w//2+2, y-h//3-1), (x-w//3+1, y-h+1),
         (x+w//5, y-h), (x+w//3, y-h//2), (x, y-h//3)], 'stone', None)
    c.l([(x-w//3+2,y-h+2),(x-2,y-h+1)],'stone_l')
    if moss:
        c.l([(x-w//3,y-h+3),(x-2,y-h+2),(x+2,y-h+5)],'green_l',2)


def wood(c, box, vertical=False):
    x0,y0,x1,y1=map(round,box)
    c.r(box,'wood','ink')
    if vertical:
        for x in range(x0+3,x1,5):
            c.l([(x,y0+1),(x,y1-1)],'wood_d')
        c.l([(x0+1,y0+1),(x0+1,y1-1)],'wood_l')
    else:
        for y in range(y0+3,y1,5):
            c.l([(x0+1,y),(x1-1,y)],'wood_d')
        c.l([(x0+1,y0+1),(x1-1,y0+1)],'wood_l')
