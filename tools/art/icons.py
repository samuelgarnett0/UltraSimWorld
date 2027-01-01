"""Every button and prompt icon, drawn here as bold cut-out shapes on a 100 x 100 card and packed into one sheet (assets/ui/icons.png + src/ui/icons.gd table)."""
import math, os, sys
from PIL import Image, ImageDraw, ImageFilter
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'); K = 10; N = 100 * K
class Card:
    def __init__(s): s.im = Image.new('L', (N, N), 0); s.d = ImageDraw.Draw(s.im)
    def p(s, q): return [(x * K, y * K) for x, y in q]
    def line(s, q, w=11, f=255):
        q = s.p(q); s.d.line(q, fill=f, width=int(w * K), joint='curve')
        for x, y in q: r = w * K / 2; s.d.ellipse((x - r, y - r, x + r, y + r), fill=f)
        return s
    def poly(s, q, f=255, r=0):
        q = s.p(q); s.d.polygon(q, fill=f)
        if r: s.d.line(q + [q[0], q[1]], fill=f, width=int(r * 2 * K), joint='curve'); [s.d.ellipse((x - r * K, y - r * K, x + r * K, y + r * K), fill=f) for x, y in q]
        return s
    def dot(s, x, y, r, f=255): s.d.ellipse(((x - r) * K, (y - r) * K, (x + r) * K, (y + r) * K), fill=f); return s
    def ring(s, x, y, r, w, f=255): s.dot(x, y, r, f); return s.dot(x, y, r - w, 255 - f)
    def box(s, x0, y0, x1, y1, r=3, f=255): s.d.rounded_rectangle((x0 * K, y0 * K, x1 * K, y1 * K), radius=r * K, fill=f); return s
    def arc(s, x, y, r, a, b, w=9, f=255): return s.line([(x + r * math.cos(math.radians(t)), y + r * math.sin(math.radians(t))) for t in [a + (b - a) * i / 28 for i in range(29)]], w, f)
    def turn(s, a): s.im = s.im.rotate(a, resample=Image.BICUBIC); s.d = ImageDraw.Draw(s.im); return s
    def figure(s, head, body, near, far, w=11.5, tw=15, hr=9.2): # head, then neck-hip line, limbs in front and limbs behind; a gap is cut round whatever is in front
        for q in far: s.line(q, w)
        s.line(body, tw + 6, 0) if near else None; s.line(body, tw)
        for q in near: s.line(q[:], w + 6, 0); s.line(q, w); s.line(body[:1] + [q[0]], tw - 2) if q[0] != body[-1] else s.line([body[-1], q[0]], tw - 2)
        s.dot(head[0], head[1], hr + 3, 0); return s.dot(head[0], head[1], hr)
    def text(s, t, x, y, z, f=255):
        from PIL import ImageFont; g = ImageFont.truetype(os.environ.get('FONT', '/home/user/art/barlow_xb.ttf'), int(z * K)); s.d.text((x * K, y * K), t, font=g, fill=f, anchor='mm'); return s
C = Card
def door(c, out=False):
    c.box(40, 10, 88, 90, 4); c.box(49, 19, 79, 90, 1, 0); c.poly([(49, 19), (72, 27), (72, 95), (49, 88)], 255); c.dot(65, 60, 3.4, 0)
    a = [(6, 50), (34, 50)]; c.line(a, 10); c.line([(24, 36), (37, 50), (24, 64)] if not out else [(17, 36), (4, 50), (17, 64)], 10); return c
def hand(c, x=0, y=0): # a hand reaching down to take something
    for i, (dx, l) in enumerate([(34, 30), (46, 36), (58, 34), (70, 26)]): c.line([(dx + x, 32 + y), (dx + x + (i - 1.5) * 1.5, 32 + l + y)], 9.6)
    c.box(28 + x, 10 + y, 76 + x, 42 + y, 11); c.line([(31 + x, 30 + y), (18 + x, 44 + y), (22 + x, 54 + y)], 10); return c
def fist(c, x=0, y=0, k=1.0):
    q = lambda a, b: (50 + (a - 50) * k + x, 50 + (b - 50) * k + y)
    for i in range(4): a = q(20 + i * 15.6, 24 + (3 if i in (0, 3) else 0)); b = q(33.6 + i * 15.6, 56); c.box(a[0], a[1], b[0], b[1], 6 * k)
    a = q(20, 52); b = q(82, 84); c.box(a[0], a[1], b[0], b[1], 13 * k); c.line([q(24, 56), q(56, 56)], 18 * k, 0); c.line([q(26, 57), q(54, 57)], 12 * k); return c
def bubble(c): c.box(8, 14, 92, 70, 15); c.poly([(24, 64), (48, 64), (22, 92)]); [c.dot(x, 42, 6.4, 0) for x in (30, 50, 70)]; return c
def pad(c, open_=False): c.arc(50, 42, 19, 180, 360 if not open_ else 330, 10); c.line([(31, 42), (31, 52)], 10); c.line([(69, 42), (69, 52)], 10) if not open_ else 0; c.box(18, 46, 82, 90, 7); c.dot(50, 63, 6.5, 0); c.line([(50, 63), (50, 76)], 6, 0); return c
def key(c): c.ring(30, 34, 21, 10); c.line([(44, 48), (84, 88)], 11); c.line([(68, 72), (79, 61)], 10); c.line([(80, 84), (90, 74)], 10); return c
def car(c): c.poly([(14, 56), (24, 26), (76, 26), (86, 56)], 255, 4); c.poly([(25, 51), (32, 34), (68, 34), (75, 51)], 0); c.box(8, 52, 92, 78, 7); c.box(13, 74, 28, 90, 4); c.box(72, 74, 87, 90, 4); c.dot(24, 65, 5.6, 0); c.dot(76, 65, 5.6, 0); c.box(40, 62, 60, 68, 2, 0); return c
def house(c): c.poly([(50, 10), (94, 48), (6, 48)], 255, 2); c.box(18, 44, 82, 90, 3); c.box(42, 58, 58, 91, 1, 0); return c
def shop(c): c.box(14, 40, 86, 90, 3); c.poly([(16, 12), (84, 12), (94, 40), (6, 40)], 255, 2); [c.poly([(x, 12), (x + 9, 12), (x + 9 + (x - 45) * .24 + 1, 44), (x + (x - 45) * .24 - 1, 44)], 0) for x in (27, 45.5, 64)]; c.box(6, 40, 94, 50, 5); c.box(24, 58, 46, 90, 1, 0); c.box(54, 58, 77, 76, 1, 0); return c
def cup(c): c.poly([(24, 18), (70, 18), (65, 90), (29, 90)], 255, 3); c.box(29, 32, 65, 37, 1, 0); c.arc(70, 50, 15, -90, 90, 8); return c
def shirt(c): c.poly([(34, 12), (66, 12), (95, 32), (82, 52), (72, 46), (72, 90), (28, 90), (28, 46), (18, 52), (5, 32)], 255, 2); c.dot(50, 9, 14, 0); return c
def book(c): c.poly([(8, 20), (46, 28), (46, 88), (8, 80)], 255, 2); c.poly([(92, 20), (54, 28), (54, 88), (92, 80)], 255, 2); [(c.line([(17, 38 + i * 13), (37, 42 + i * 13)], 4, 0), c.line([(83, 38 + i * 13), (63, 42 + i * 13)], 4, 0)) for i in range(3)]; return c
def bell(c): [c.box(a, b, x, y, 4) for a, b, x, y in ((4, 38, 14, 62), (15, 26, 28, 74), (72, 26, 85, 74), (86, 38, 96, 62))]; return c.line([(24, 50), (76, 50)], 11)
def card(c): c.box(38, 14, 90, 88, 7); c.im = c.im.rotate(-10, center=(50 * K, 50 * K)); c.d = ImageDraw.Draw(c.im); c.box(8, 10, 64, 88, 9, 0); c.box(12, 14, 60, 84, 7); c.poly([(36, 30), (52, 51), (20, 51)], 0, 2); c.dot(27, 53, 8.5, 0); c.dot(45, 53, 8.5, 0); c.poly([(36, 50), (43, 68), (29, 68)], 0); return c
def note(c): c.line([(36, 74), (36, 20), (80, 12), (80, 64)], 9); c.line([(36, 32), (80, 24)], 9); c.dot(26, 76, 14); c.dot(70, 66, 14); return c
def clock(c): c.ring(50, 50, 42, 10); return c.line([(50, 24), (50, 52), (68, 62)], 9)
def list_(c): c.box(16, 12, 84, 92, 7); c.box(34, 5, 66, 22, 5); c.box(38, 16, 62, 20, 1, 0); [(c.line([(42, 38 + i * 17), (72, 38 + i * 17)], 5.5, 0), c.dot(29, 38 + i * 17, 4.2, 0)) for i in range(3)]; return c
def paw(c): c.poly([(50, 48), (72, 70), (64, 88), (50, 82), (36, 88), (28, 70)], 255, 7); [c.dot(x, y, r) for x, y, r in ((18, 48, 10), (38, 26, 11), (62, 26, 11), (82, 48, 10))]; return c
def bag(c): c.poly([(18, 34), (82, 34), (88, 92), (12, 92)], 255, 2); return c.arc(50, 36, 17, 180, 360, 8)
def basket(c): c.poly([(8, 44), (92, 44), (82, 90), (18, 90)], 255, 2); c.line([(26, 42), (42, 14)], 8); c.line([(74, 42), (58, 14)], 8); [c.line([(x, 56), (x + (50 - x) * .12, 79)], 6, 0) for x in (30, 43.5, 56.5, 70)]; return c
def quid(c): c.dot(50, 50, 43); return c.text('£', 50, 48, 58, 0)
def dumb_moon(c): c.dot(46, 52, 38); c.dot(62, 40, 33, 0); return c.text('Z', 76, 26, 30)
def drops(c): c.box(14, 12, 64, 26, 7); [c.line([(x, y), (x - 5, y + 13)], 7.5) for x, y in ((24, 38), (42, 38), (60, 38), (18, 62), (36, 62), (54, 62))]; c.line([(60, 18), (82, 18), (82, 90)], 8); return c
def pan(c): c.dot(36, 52, 31); c.dot(36, 52, 22, 0); c.dot(36, 52, 15); c.line([(66, 52), (94, 52)], 11); return c
def fork(c): [c.line([(x, 10), (x, 32)], 5.4) for x in (20, 30, 40)]; c.line([(20, 34), (30, 42), (40, 34)], 6.5); c.line([(30, 40), (30, 90)], 9.5); c.poly([(64, 10), (78, 16), (80, 52), (64, 52)], 255, 3); c.line([(66, 50), (66, 90)], 9.5); return c
def brief(c): c.arc(50, 30, 14, 180, 360, 8); c.box(8, 30, 92, 86, 7); c.line([(8, 56), (92, 56)], 4.5, 0); c.box(43, 50, 57, 64, 2, 0); c.box(46, 52, 54, 62, 1); return c
def scis(c): c.ring(26, 76, 16, 8); c.ring(74, 76, 16, 8); c.line([(34, 62), (70, 10)], 9); return c.line([(66, 62), (30, 10)], 9)
def cross(c): c.box(36, 8, 64, 92, 5); return c.box(8, 36, 92, 64, 5)
def cupwin(c): c.poly([(26, 12), (74, 12), (70, 46), (50, 60), (30, 46)], 255, 2); c.arc(26, 26, 13, 90, 270, 7); c.arc(74, 26, 13, -90, 90, 7); c.line([(50, 56), (50, 80)], 10); return c.box(28, 78, 72, 92, 4)
def sofa(c): c.box(18, 24, 82, 62, 10); c.box(4, 42, 24, 80, 8); c.box(76, 42, 96, 80, 8); c.box(24, 56, 76, 80, 4); c.line([(24, 56), (76, 56)], 4, 0); c.line([(24, 58), (24, 74)], 4, 0); c.line([(76, 58), (76, 74)], 4, 0); c.box(14, 78, 22, 90, 2); return c.box(78, 78, 86, 90, 2)
def roller(c): c.box(10, 12, 74, 38, 6); c.line([(74, 25), (90, 25), (90, 50), (48, 54), (48, 64)], 7); return c.box(41, 62, 55, 94, 5)
def window(c): c.box(12, 8, 88, 80, 3); [c.box(*q, 1, 0) for q in ((21, 17, 46, 40), (54, 17, 79, 40), (21, 54, 79, 72))]; return c.box(6, 78, 94, 90, 3)
def safe(c): c.box(8, 10, 92, 84, 6); c.box(18, 20, 82, 74, 3, 0); c.box(22, 24, 78, 70, 2); c.ring(50, 47, 17, 7, 0); c.dot(50, 47, 10); [c.line([(50 + 17 * math.cos(a), 47 + 17 * math.sin(a)), (50 + 24 * math.cos(a), 47 + 24 * math.sin(a))], 5, 0) for a in (0, 2.09, 4.19)]; c.box(14, 82, 28, 94, 2); return c.box(72, 82, 86, 94, 2)
def dice(c): c.box(12, 12, 88, 88, 14); [c.dot(x, y, 8, 0) for x, y in ((32, 32), (68, 32), (50, 50), (32, 68), (68, 68))]; return c
def wheel(c): c.ring(50, 50, 43, 9); c.ring(50, 50, 15, 8); [c.line([(50 + 14 * math.cos(a), 50 + 14 * math.sin(a)), (50 + 36 * math.cos(a), 50 + 36 * math.sin(a))], 7) for a in [i * math.pi / 4 for i in range(8)]]; return c
def swap(c): c.arc(50, 50, 33, 200, 330, 11); c.arc(50, 50, 33, 20, 150, 11); c.poly([(66, 42), (96, 44), (84, 18)], 255, 1); return c.poly([(34, 58), (4, 56), (16, 82)], 255, 1)
def phone(c): c.box(24, 4, 76, 96, 10); c.box(31, 15, 69, 77, 2, 0); return c.dot(50, 86, 4.4, 0)
def horn(c): c.poly([(10, 38), (30, 38), (58, 14), (58, 86), (30, 62), (10, 62)], 255, 2); c.arc(58, 50, 18, -42, 42, 8); return c.arc(58, 50, 34, -42, 42, 8)
def go(c): [c.line([(20, 60 - i * 26 + 18), (50, 34 - i * 26 + 18), (80, 60 - i * 26 + 18)], 13) for i in (0, 1)]; return c
def stop(c): c.poly([(30, 8), (70, 8), (92, 30), (92, 70), (70, 92), (30, 92), (8, 70), (8, 30)], 255, 1); return c.line([(28, 50), (72, 50)], 13, 0)
def hb(c): c.ring(50, 50, 30, 9); c.text('P', 50, 48, 38); c.arc(50, 50, 43, 145, 215, 7); return c.arc(50, 50, 43, -35, 35, 7)
def drift(c): c.box(30, 14, 62, 60, 9); [c.box(x, y, x + 9, y + 15, 3) for x, y in ((20, 20), (63, 20), (20, 42), (63, 42))]; c.im = c.im.rotate(28, center=(50 * K, 42 * K)); c.d = ImageDraw.Draw(c.im); c.arc(20, 118, 50, -92, -40, 6); return c.arc(38, 122, 50, -92, -40, 6)
def gun(c): c.poly([(8, 24), (90, 24), (90, 44), (52, 44), (50, 54), (38, 56), (32, 86), (12, 86), (20, 46), (8, 44)], 255, 2); return c.ring(46, 50, 9, 4)
def knife(c): c.poly([(44, 56), (86, 8), (92, 14), (66, 72), (54, 68)], 255, 2); return c.line([(48, 60), (16, 92)], 15)
def bat(c): c.line([(14, 88), (44, 54)], 8); c.poly([(40, 52), (72, 14), (88, 30), (48, 60)], 255, 6); return c.dot(13, 89, 7)
def bar(c): c.line([(18, 88), (72, 24), (84, 20), (90, 32)], 10); return c.line([(12, 86), (24, 94)], 8)
def hanger(c): c.arc(50, 22, 11, 180, 400, 7); c.line([(50, 34), (50, 42)], 7); return c.line([(50, 42), (92, 72), (90, 80), (10, 80), (8, 72), (50, 42)], 8)
def bike(c): c.ring(22, 64, 19, 7); c.ring(78, 64, 19, 7); c.line([(22, 64), (38, 34), (66, 34), (78, 64)], 7); c.line([(38, 34), (50, 64), (66, 34)], 7); c.line([(22, 64), (50, 64)], 7); c.line([(32, 26), (46, 26)], 8); c.line([(66, 34), (62, 20), (76, 18)], 7); return c
def bikebell(c): c.poly([(14, 70), (18, 46), (32, 28), (50, 22), (68, 28), (82, 46), (86, 70)], 255, 2); c.box(10, 74, 90, 84, 5); c.dot(50, 16, 8); return c.line([(30, 56), (38, 40)], 6, 0)
def boot(c): c.box(8, 52, 92, 82, 7); c.box(16, 58, 84, 74, 2, 0); c.line([(14, 50), (22, 14), (84, 8)], 9); c.box(30, 40, 62, 70, 3); c.line([(30, 50), (62, 50)], 4, 0); return c.dot(84, 78, 5, 0)
def smash(c): c.box(10, 10, 90, 90, 6); c.box(20, 20, 80, 80, 2, 0); [c.line([(48, 50), q], 5) for q in ((24, 24), (78, 30), (74, 76), (30, 78), (22, 52))]; c.poly([(40, 42), (58, 40), (60, 58), (44, 60)], 255, 1); return c
def wrench(c): c.line([(28, 72), (62, 38)], 15); c.ring(70, 30, 21, 11); c.poly([(70, 30), (84, 4), (98, 16)], 0, 4); c.dot(26, 74, 13); return c.dot(26, 74, 5, 0)
def busi(c): c.box(12, 12, 88, 80, 9); c.box(20, 22, 80, 48, 3, 0); c.line([(50, 22), (50, 48)], 5); c.dot(27, 64, 6, 0); c.dot(73, 64, 6, 0); c.box(20, 76, 34, 92, 4); return c.box(66, 76, 80, 92, 4)
def paperi(c): c.box(12, 14, 80, 88, 5); c.box(80, 34, 92, 88, 4); c.box(20, 22, 72, 36, 2, 0); [c.line([(24, y), (44, y)], 5, 0) for y in (48, 60, 72)]; return c.box(52, 46, 72, 74, 2, 0)
def fuel(c): c.box(18, 10, 60, 90, 6); c.box(26, 20, 52, 40, 2, 0); c.line([(60, 44), (74, 50), (74, 74), (86, 74), (86, 34), (72, 20)], 7); return c
def plate(c): c.box(6, 30, 94, 72, 7); c.box(12, 36, 88, 66, 3, 0); return c.text('MOT', 50, 51, 28)
def stats(c): c.box(12, 56, 32, 90, 3); c.box(40, 34, 60, 90, 3); return c.box(68, 12, 88, 90, 3)
def eye(c): c.poly([(6, 50), (28, 28), (50, 20), (72, 28), (94, 50), (72, 72), (50, 80), (28, 72)], 255, 2); c.dot(50, 50, 19, 0); return c.dot(50, 50, 10)
def mapi(c): c.poly([(8, 22), (36, 12), (36, 78), (8, 88)]); c.poly([(40, 12), (62, 22), (62, 88), (40, 78)]); c.poly([(66, 22), (92, 12), (92, 78), (66, 88)]); c.dot(64, 40, 17, 0); c.poly([(48, 46), (80, 46), (64, 76)], 0); c.dot(64, 40, 12); c.poly([(53, 45), (75, 45), (64, 66)]); return c.dot(64, 40, 5, 0)
def person(c): c.dot(50, 30, 19); return c.box(16, 56, 84, 120, 30)
def people2(c): c.dot(70, 32, 14); c.box(48, 54, 98, 110, 22); c.dot(36, 30, 21, 0); c.box(2, 52, 72, 120, 30, 0); c.dot(36, 32, 16); return c.box(8, 56, 66, 120, 26)
def cog(c): [c.line([(50, 50), (50 + 42 * math.cos(a * math.pi / 4), 50 + 42 * math.sin(a * math.pi / 4))], 15) for a in range(8)]; c.dot(50, 50, 31); return c.dot(50, 50, 13, 0)
def pack2(c): c.arc(50, 22, 14, 180, 360, 8); c.box(20, 20, 80, 92, 16); c.box(30, 52, 70, 80, 5, 0); c.box(36, 58, 64, 74, 2); return c.box(34, 32, 66, 39, 3, 0)
def hood_(c): # up over the head, face in the dark of it
    c.poly([(50, 6), (74, 16), (86, 44), (84, 66), (96, 94), (4, 94), (16, 66), (14, 44), (26, 16)], 255, 2); c.poly([(50, 24), (66, 32), (71, 50), (64, 68), (50, 76), (36, 68), (29, 50), (34, 32)], 0, 3); c.line([(40, 82), (38, 94)], 4, 0); return c.line([(60, 82), (62, 94)], 4, 0)
def coat_(c): # long sleeves, collar, a zip down the front
    c.poly([(32, 14), (68, 14), (84, 24), (97, 74), (81, 80), (74, 52), (74, 94), (26, 94), (26, 52), (19, 80), (3, 74), (16, 24)], 255, 2); c.poly([(38, 10), (62, 10), (50, 34)], 0, 1); c.line([(50, 32), (50, 98)], 4.5, 0); c.line([(34, 70), (42, 70)], 4, 0); return c.line([(58, 70), (66, 70)], 4, 0)
def free_(c): # hemmed in, and the way out
    c.line([(16, 20), (16, 90), (84, 90), (84, 20)], 11); c.line([(50, 72), (50, 18)], 11); return c.line([(30, 36), (50, 14), (70, 36)], 11)
def flag(c): c.line([(22, 10), (22, 92)], 9); c.poly([(28, 12), (88, 22), (66, 38), (86, 56), (28, 58)], 255, 2); return c
def star(c): return c.poly([(50 + (44 if i % 2 == 0 else 19) * math.sin(i * math.pi / 5), 54 - (44 if i % 2 == 0 else 19) * math.cos(i * math.pi / 5)) for i in range(10)], 255, 2)
def joypad(c): c.poly([(27, 32), (73, 32), (88, 52), (90, 74), (80, 80), (66, 66), (34, 66), (20, 80), (10, 74), (12, 52)], 255, 5); c.line([(24, 48), (40, 48)], 6, 0); c.line([(32, 40), (32, 56)], 6, 0); c.dot(62, 52, 4.4, 0); c.dot(73, 44, 4.4, 0); c.dot(73, 58, 0.1, 0); return c
def laptop(c): c.box(16, 18, 84, 68, 6); c.box(24, 26, 76, 60, 2, 0); c.line([(40, 34), (32, 43), (40, 52)], 5); c.line([(60, 34), (68, 43), (60, 52)], 5); return c.box(4, 74, 96, 86, 5)
def bagshop(c): c.arc(50, 34, 16, 180, 360, 8); c.box(16, 32, 84, 92, 8); return c.poly([(42, 48), (42, 78), (68, 63)], 0, 2)
def sun(c): [c.line([(50 + 32 * math.cos(a * math.pi / 4), 50 + 32 * math.sin(a * math.pi / 4)), (50 + 42 * math.cos(a * math.pi / 4), 50 + 42 * math.sin(a * math.pi / 4))], 9) for a in range(8)]; return c.dot(50, 50, 23)
def worm(c): c.line([(14, 76), (40, 76), (40, 50), (66, 50), (66, 24), (82, 24)], 15); c.dot(82, 22, 3, 0); return c.dot(86, 80, 8)
F = {
 'run': lambda c: c.figure((66, 13), [(58, 29), (46, 54)], [[(57, 31), (40, 38), (30, 26)], [(46, 55), (66, 62), (60, 84)]], [[(57, 31), (72, 44), (88, 36)], [(46, 55), (32, 72), (10, 74)]]),
 'jump': lambda c: c.figure((50, 27), [(50, 43), (50, 62)], [], [[(50, 43), (34, 38), (24, 20)], [(50, 43), (66, 38), (76, 20)], [(50, 62), (32, 66), (26, 86)], [(50, 62), (70, 62), (70, 82)]], 10.5, 15, 9).line([(38, 98), (62, 98)], 4) if False else c.figure((52, 14), [(50, 31), (47, 52)], [[(50, 33), (68, 30), (78, 14)], [(47, 53), (68, 55), (62, 74)]], [[(50, 33), (32, 34), (20, 20)], [(47, 53), (34, 66), (16, 66)]]).line([(26, 94), (74, 94)], 6),
 'sneak': lambda c: c.figure((74, 34), [(62, 46), (36, 56)], [[(61, 48), (66, 66), (82, 66)], [(36, 57), (58, 68), (50, 90)]], [[(36, 57), (30, 76), (10, 88)]]).line([(62, 90), (50, 90)], 11),
 'climb': lambda c: c.poly([(64, 34), (96, 34), (96, 96), (64, 96)]).figure((46, 22), [(40, 38), (34, 60)], [[(40, 39), (54, 40), (68, 26)], [(34, 61), (52, 60), (54, 78)]], [[(34, 61), (28, 78), (32, 95)]]),
 'dodge': lambda c: c.figure((66, 20), [(58, 35), (50, 58)], [[(57, 37), (70, 48), (84, 42)], [(50, 59), (70, 68), (66, 90)]], [[(50, 59), (38, 76), (40, 94)]]).line([(6, 34), (36, 34)], 7).line([(12, 52), (32, 52)], 7).line([(4, 70), (24, 70)], 7),
 'hit': fist, 'fight': fist, 'swap': swap, 'phone': phone, 'enter': door, 'exit': lambda c: door(c, True), 'shut': pad, 'talk': bubble, 'pick': lambda c: hand(c, 0, -4).box(20, 70, 84, 96, 5).box(62, 78, 84, 88, 2, 0),
 'rob': lambda c: hand(c, 0, -6).dot(50, 80, 18).text('£', 50, 79, 25, 0), 'window': window, 'key': key, 'lockpick': lambda c: pad(c, True), 'knock': lambda c: fist(c, 10, 10, .74).line([(8, 30), (18, 38)], 6).line([(26, 8), (32, 20)], 6).line([(6, 54), (16, 54)], 6),
 'car': car, 'pet': paw, 'deal': lambda c: bag(c).text('£', 50, 64, 40, 0), 'shop': basket, 'food': fork, 'drink': cup, 'work': brief, 'clock': clock, 'study': book, 'list': list_, 'sleep': dumb_moon, 'wash': drops, 'gym': bell, 'cards': card, 'dice': dice, 'wheel': wheel,
 'relax': sofa, 'cook': pan, 'cash': quid, 'style': shirt, 'hair': scis, 'heal': cross, 'trophy': cupwin, 'home': house, 'deco': roller, 'biz': shop, 'music': note, 'safe': safe, 'gas': go, 'brake': stop, 'hand': hb, 'horn': horn, 'drift': drift, 'gun': gun, 'knife': knife, 'bat': bat, 'bar': bar, 'hanger': hanger, 'bike': bike, 'bell': bikebell, 'boot': boot, 'smash': smash, 'wrench': wrench, 'bus': busi, 'paper': paperi, 'fuel': fuel, 'mot': plate, 'stats': stats, 'eye': eye,
 'map': mapi, 'person': person, 'people': people2, 'cog': cog, 'pack': pack2, 'flag': flag, 'star': star, 'laptop': laptop, 'store': bagshop, 'today': sun, 'worm': worm,
 'bolt': lambda c: c.poly([(58, 4), (18, 56), (46, 56), (38, 96), (82, 40), (54, 40)], 255, 2), 'batt': lambda c: c.box(8, 28, 84, 72, 8).box(16, 36, 76, 64, 3, 0).box(84, 40, 94, 60, 3).box(20, 40, 58, 60, 2), 'tent': lambda c: c.poly([(50, 12), (96, 86), (4, 86)], 255, 2).poly([(50, 40), (66, 86), (34, 86)], 0, 1).line([(50, 14), (42, 4)], 5).line([(50, 14), (58, 4)], 5),
 'mic': lambda c: c.line([(20, 84), (54, 50)], 13).dot(66, 36, 22).line([(47, 40), (62, 55)], 5, 0), 'laugh': lambda c: c.dot(50, 50, 44).arc(33, 42, 8, 180, 360, 6, 0).arc(67, 42, 8, 180, 360, 6, 0).poly([(26, 56), (74, 56), (66, 74), (50, 80), (34, 74)], 0, 2),
 'hands': lambda c: c.figure((50, 24), [(50, 42), (50, 68)], [], [[(50, 44), (28, 44), (22, 16)], [(50, 44), (72, 44), (78, 16)], [(50, 68), (40, 96)], [(50, 68), (60, 96)]]), 'pad': joypad, 'hood': hood_, 'coat': coat_, 'free': free_,
}
def leaf(c): c.poly([(14, 86), (10, 52), (28, 24), (60, 10), (90, 10), (90, 42), (76, 72), (48, 88)], 255, 2); c.line([(18, 82), (66, 34)], 6, 0); c.line([(42, 58), (40, 36)], 4.5, 0); c.line([(42, 58), (64, 60)], 4.5, 0); return c.line([(8, 94), (20, 80)], 8)
def ammonite(c):
    c.dot(50, 50, 44); q = [(50 + (7 + t * 5.4) * math.cos(t), 50 + (7 + t * 5.4) * math.sin(t)) for t in [i * .12 for i in range(50)]]; c.line(q, 5, 0)
    for i in range(10): a = i * .628 + .2; c.line([(50 + 33 * math.cos(a), 50 + 33 * math.sin(a)), (50 + 42 * math.cos(a + .1), 50 + 42 * math.sin(a + .1))], 4, 0)
    return c
def engine(c): c.box(22, 30, 78, 78, 5); c.box(34, 16, 66, 24, 3); c.box(44, 20, 56, 34, 1); c.box(4, 42, 14, 68, 3); c.box(10, 50, 26, 60, 1); c.box(84, 38, 95, 74, 3); c.box(74, 50, 88, 60, 1); return c.poly([(54, 36), (38, 58), (50, 58), (46, 73), (63, 50), (51, 50)], 0)
def swimmer(c): c.dot(72, 34, 11); c.line([(16, 56), (40, 40), (58, 52)], 13); c.line([(40, 40), (52, 20), (68, 16)], 9); [c.line([(8 + i * 21, y + (i % 2) * 8) for i in range(5)], 7) for y in (68, 84)]; return c
def sights(c): c.ring(50, 50, 34, 9); [c.line(q, 9) for q in ([(50, 4), (50, 30)], [(50, 70), (50, 96)], [(4, 50), (30, 50)], [(70, 50), (96, 50)])]; return c.dot(50, 50, 6)
F.update({'leaf': leaf, 'ammonite': ammonite, 'engine': engine, 'swimmer': swimmer, 'sights': sights})
S = 128; cols = 8; rows = -(-len(F) // cols); sheet = Image.new('L', (cols * S, rows * S), 0)
for i, (n, f) in enumerate(F.items()):
    c = Card(); c = f(c) or c; sheet.paste(c.im.resize((S - 12, S - 12), Image.LANCZOS), (i % cols * S + 6, i // cols * S + 6))
out = Image.merge('LA', (Image.new('L', sheet.size, 255), sheet)); out.save(os.path.join(R, 'assets/ui/icons.png'))
open(os.path.join(R, 'src/ui/icons.gd'), 'w').write('class_name Icons\nextends RefCounted\n## Made by tools/art/icons.py. Where each icon sits on the sheet, and how to draw one.\nconst AT := {%s}\nconst COLS := %d\nconst ROWS := %d\nstatic func put(ci: CanvasItem, nm: String, c: Vector2, r: float, col := Color.WHITE) -> void:\n\tvar i: int = AT.get(nm, 0); var t: Texture2D = preload("res://assets/ui/icons.png"); var s := 128.0\n\tci.draw_texture_rect_region(t, Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), Rect2((i %% COLS) * s, (i / COLS) * s, s, s), col)\n' % (', '.join('%s = %d' % (n, i) for i, n in enumerate(F)), cols, rows))
print(len(F), 'icons', sheet.size)
if len(sys.argv) > 1: b = Image.new('RGB', sheet.size, (12, 16, 28)); b.paste((235, 240, 246), mask=sheet); b.save(sys.argv[1])
