"""Every painted board on the street, drawn onto one sheet: fascias, hanging signs, posters, plates. python signs.py -> assets/street/signs.png + signs.json"""
import json, math, sys, os, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
FD = os.environ.get('SIGN_FONTS', '/home/user/art/f2/ttf/'); OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../../assets/street/'
F = dict(slab='bitter-800', cond='oswald-500', deco='josefin-sans-600', serif='playfair-display-sc-700', script='lobster-400', patua='patua-one-400', bree='bree-serif-400', sans='roboto-condensed-700', thin='roboto-condensed-500')
h = lambda c: tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)); mix = lambda a, b, t: tuple(int(x + (y - x) * t) for x, y in zip(a, b))
SS = 2; R = {}; rng = np.random.default_rng(4)
class B: # a board, w x h metres at `d` pixels a metre
    def __init__(s, w, ht, bg, d=170, wear=.5):
        s.w, s.h, s.d = w, ht, d * SS; s.W, s.H = round(w * d) * SS, round(ht * d) * SS; s.bg = h(bg); s.im = Image.new('RGB', (s.W, s.H), s.bg); s.g = ImageDraw.Draw(s.im); s.wear = wear
    def font(s, f, sz): return ImageFont.truetype(FD + F[f] + '.ttf', max(4, int(sz * s.d)))
    def text(s, t, x, y, sz, f='sans', c='ffffff', maxw=None, track=0., shade=None, anchor='mm'):
        q = s.font(f, sz); w = s.g.textlength(t, q) + track * s.d * (len(t) - 1)
        if maxw and w > maxw * s.d: k = maxw * s.d / w; return s.text(t, x, y, sz * k, f, c, None, track * k, shade, anchor)
        X = x * s.d - (w / 2 if anchor[0] == 'm' else 0); Y = y * s.d
        for dx, dy, cc in ([(.012, .014, shade)] if shade else []) + [(0, 0, c)]:
            px = X + dx * s.d
            for ch in (t if track else [t]): s.g.text((px, Y + dy * s.d), ch, h(cc), q, anchor='l' + anchor[1]); px += s.g.textlength(ch, q) + track * s.d
        return w / s.d
    def rect(s, x0, y0, x1, y1, c, w=0, r=0): a = [v * s.d for v in (x0, y0, x1, y1)]; s.g.rounded_rectangle(a, r * s.d, fill=None if w else h(c), outline=h(c) if w else None, width=max(1, int(w * s.d)))
    def line(s, P, c, w): s.g.line([(x * s.d, y * s.d) for x, y in P], h(c), max(1, int(w * s.d)), 'curve')
    def disc(s, x, y, r, c, w=0, ry=None): ry = ry or r; a = [(x - r) * s.d, (y - ry) * s.d, (x + r) * s.d, (y + ry) * s.d]; s.g.ellipse(a, fill=None if w else h(c), outline=h(c) if w else None, width=max(1, int(w * s.d)))
    def poly(s, P, c): s.g.polygon([(x * s.d, y * s.d) for x, y in P], h(c))
    def border(s, m, c, w): s.rect(m, m, s.w - m, s.h - m, c, w)
    def save(s, n, paint=True):
        im = s.im.resize((s.W // SS, s.H // SS), Image.LANCZOS)
        if paint: # soft hand-painted tone: light at the top, faint streaks, worn edges
            a = np.asarray(im).astype(float); H, W = a.shape[:2]; y = np.linspace(0, 1, H)[:, None]; st = np.repeat(rng.normal(0, 1, W)[None], H, 0); k = np.ones(9) / 9; st = np.apply_along_axis(lambda v: np.convolve(v, k, 'same'), 1, st); t = 1.045 - .09 * y + st * .018 * s.wear
            a *= t[..., None]; im = Image.fromarray(np.clip(a, 0, 255).astype('u1'))
        R[n] = im
# ---------------------------------------------------------------- fascias
FAS = { # id: (width, text, font, letter colour, board colour, small text)
 'pub': (6.6, 'THE HARBOUR INN', 'slab', 'd9b25c', '2b2622', ''), 'chippy': (4.5, 'FISH & CHIPS', 'cond', 'f2f5f6', '2f5f97', ''), 'cafe': (5.0, 'Bean Machine', 'script', 'f3e6cf', '4c3a2f', ''), 'pawn': (4.8, 'CASH COW', 'slab', 'f0e3b4', '2f4a3c', 'PAWNBROKERS & JEWELLERS'),
 'vape': (4.4, 'VAPE ESCAPE', 'deco', 'e8edf4', '564a6e', ''), 'offie': (5.0, 'BOOZE BROTHERS', 'cond', 'f3e9d6', '7c3233', 'WINES  BEERS  SPIRITS'), 'hardware': (5.6, "GALE'S HARDWARE", 'slab', 'f1ead7', '3d5f4d', 'EST. 1931'), 'kebab': (4.6, 'KEBABYLON', 'patua', 'f5ecd8', '9a3f35', 'CHARCOAL GRILL'),
 'launderette': (5.2, 'Spin Cycle', 'script', 'ffffff', '4f7f9c', 'LAUNDERETTE'), 'estate': (5.6, 'HARTLEY & CRUMB', 'serif', 'f0ead9', '2f5547', 'ESTATE AGENTS & LETTINGS'), 'bank': (6.2, 'WEYMOUTH SAVINGS', 'deco', 'f4f6f8', '26405f', ''), 'jobs': (5.4, 'JOB CENTRE', 'sans', 'ffffff', '3a6f7d', ''),
 'clothes': (5.2, 'THREADBARE', 'deco', 'f4f0ea', '2c2d33', ''), 'barber': (4.6, 'FADE AWAY', 'cond', 'f4efe6', '37475c', 'BARBERS'), 'furniture': (6.4, 'HOME TRUTHS', 'bree', 'f7efe2', 'a4623f', 'FURNITURE'), 'law': (5.4, 'PIKE & DAUGHTERS', 'serif', 'd8b978', '30292a', 'SOLICITORS'), 'tech': (5.4, 'SALTWIRE', 'deco', 'dff2f5', '253a4a', 'DIGITAL'),
 'gym': (6.4, 'THE IRON KIPPER', 'cond', 'f2f2ee', '2b2c31', 'GYM'), 'books': (5.2, 'THE DOG-EARED PAGE', 'serif', 'f2e8d2', '3f5a6b', 'BOOKS OLD & NEW'), 'bakery': (5.0, 'Bread Pitt', 'script', 'fff6e6', 'b9875a', 'BAKERY'), 'charity': (5.2, "NAN'S ATTIC", 'bree', 'f8f2ea', '7d5a78', 'CHARITY SHOP'),
 'hair': (4.6, 'CURL UP & DYE', 'deco', '3b3436', 'd9b9b4', ''), 'flowers': (4.6, 'Floral & Hardy', 'script', 'f6f3e6', '55755a', ''), 'music': (4.8, 'VINYL COUNTDOWN', 'cond', 'f3e7cf', '3b3140', 'RECORDS'), 'toys': (5.0, 'JOLLY ROGER TOYS', 'patua', 'fdf6e4', '3f7a86', ''), 'antiques': (5.2, 'CODSWALLOP', 'serif', 'e9d9b0', '4a4038', 'ANTIQUES'),
 'optician': (4.8, 'SPEX IN THE CITY', 'deco', '20303c', 'c9d5d8', ''), 'phones': (4.4, 'PHONE HOME', 'sans', 'ffffff', '4b5f86', 'REPAIRS'), 'shoes': (4.8, 'SOLE TRADER', 'slab', 'f3ead8', '6b4a35', 'SHOES'), 'grocer': (5.0, 'MELON CAULI', 'bree', 'fbf6e3', '4e7a4a', 'GREENGROCER'), 'butcher': (5.0, 'THE MERCHANT OF VENISON', 'slab', 'f5efe2', '7a3a3a', 'BUTCHER'),
 'icecream': (4.4, 'Cone Heads', 'script', 'ffffff', '86b3bd', 'GELATO'), 'pizza': (4.6, 'LITTLE ITALY', 'cond', 'f7f1e2', '476a50', 'PIZZA & PASTA'), 'sweets': (4.4, 'SHIP SHAPE SWEETS', 'bree', '5a2f3c', 'e6cdc7', 'SEASIDE ROCK'), 'surf': (5.0, 'SWELL TIMES', 'cond', 'f5f1e4', '3b7f93', 'SURF & SAIL'), 'tattoo': (4.4, 'INK SPOTS', 'slab', 'e9e4d8', '2d2b2f', 'TATTOO STUDIO'),
 'travel': (4.8, 'GULL WINGS', 'deco', 'ffffff', '5c86a8', 'TRAVEL'), 'news': (4.6, 'CORNER STORES', 'sans', 'fff8e8', '3f6f9e', 'NEWS  SWEETS  POST'), 'curry': (5.0, 'THE BENGAL BAY', 'serif', 'eed8a0', '5b2f3b', 'RESTAURANT'), 'cycles': (5.0, 'TYRED & EMOTIONAL', 'cond', 'f4f1e6', '53605c', 'CYCLES'), 'empty': (5.0, '', 'sans', 'ffffff', '8d9290', ''),
 'library': (9.8, 'WEYMOUTH LIBRARY', 'serif', 'f4efe2', '3f5f7a', ''), 'club': (5.8, 'NEON HERRING', 'deco', 'f08fb8', '2b2433', ''),
 'gallery': (5.0, 'THE SLIPWAY GALLERY', 'deco', '2e3a42', 'dfe0da', ''), 'chandler': (5.4, 'TOPSAIL & SONS', 'slab', 'ecdcb2', '27384c', 'SHIP CHANDLERS'), 'chemist': (5.0, 'BELL & WEATHERBY', 'serif', 'f5f5ee', '3e6e62', 'DISPENSING CHEMIST'), 'kipper': (5.0, 'THE DROWNED RAT', 'slab', 'dcb866', '2e3b3a', ''),
 'white': (5.4, 'FRIDGE MAGNATE', 'cond', 'f4f8fa', '3f7f9c', 'WASHERS  COOKERS  FRIDGES'), 'brown': (5.2, 'REMOTE CHANCE', 'deco', 'f6e7c4', '2f3f58', 'TELEVISION & HI-FI'), 'secondhand': (5.4, 'SECOND WIND', 'slab', 'f6ead0', '7a5a36', 'USED FURNITURE BOUGHT & SOLD'),
 'bookies': (4.8, 'DEAD CERT', 'cond', 'f7f3da', '2f6a4c', 'BOOKMAKERS'), 'pets': (4.8, 'Paws For Thought', 'script', 'fbf3e2', '6a7a4a', 'PET SUPPLIES'), 'cards': (4.6, 'FOIL PLAY', 'patua', 'f6e6a8', '4a4470', 'TRADING CARDS & GAMES')}
ALT = { # what the second and third shop of a kind in town is called: (text, small text); same board, so the letters can be swapped as the town is built
 'bakery': [('Loaf Story', 'BAKERY'), ('The Upper Crust', 'BAKERY')], 'charity': [('THE LIFEBOAT SHOP', 'CHARITY SHOP'), ('SECOND HELPING', 'CHARITY SHOP')], 'shoes': [('HEEL & TOE', 'SHOES & REPAIRS'), ('BEST FOOT FORWARD', 'SHOES')], 'music': [('SPIN DOCTOR', 'RECORDS'), ('THE B SIDE', 'RECORDS')],
 'hair': [('THE MANE EVENT', ''), ('HAIR AFFAIR', '')], 'toys': [('BRICKS & BEARS', ''), ('THE ROCKING HORSE', '')], 'antiques': [('PAST CARING', 'ANTIQUES'), ('OLD HAT', 'ANTIQUES')], 'pizza': [('SLICE OF LIFE', 'PIZZA & PASTA'), ('PIZZA THE ACTION', 'PIZZA & PASTA')],
 'optician': [('EYE EYE, CAPTAIN', ''), ('CLEAR VIEW', '')], 'travel': [('FAR & AWAY', 'TRAVEL'), ('PLANE SAILING', 'TRAVEL')], 'sweets': [('SUGAR & SPICE', 'SEASIDE ROCK'), ('THE ROCK SHOP', 'SEASIDE ROCK')], 'cycles': [('SPOKE TOO SOON', 'CYCLES'), ('WHEELIE GOOD', 'CYCLES')],
 'flowers': [('Petal Pushers', ''), ('Budding Genius', '')], 'surf': [('BOARD STIFF', 'SURF & SAIL'), ('DRY RUN', 'SURF & SAIL')], 'butcher': [('CHOP & CHANGE', 'BUTCHER'), ('PRIME TIME', 'BUTCHER')], 'phones': [('RING THE CHANGES', 'REPAIRS'), ('CRACKING PHONES', 'REPAIRS')],
 'tattoo': [('THICK SKIN', 'TATTOO STUDIO'), ('NEEDLE POINT', 'TATTOO STUDIO')], 'chemist': [('HARBOUR PHARMACY', 'DISPENSING CHEMIST'), ('DOSE & SONS', 'DISPENSING CHEMIST')], 'icecream': [('The Big Chill', 'GELATO'), ('Scoop Dreams', 'GELATO')], 'curry': [('NAAN THE WISER', 'RESTAURANT'), ('SPICE HARBOUR', 'RESTAURANT')],
 'news': [('THE PAPER ROUND', 'NEWS  SWEETS  POST'), ("PENNY'S", 'NEWS  SWEETS  POST')], 'books': [('NOVEL IDEA', 'BOOKS OLD & NEW'), ('CHAPTER & VERSE', 'BOOKS OLD & NEW')], 'gallery': [('EASEL DOES IT', ''), ('THE WHITE ROOM', '')], 'chandler': [('KNOTS & FATHOMS', 'SHIP CHANDLERS'), ('THE BOSUN', 'SHIP CHANDLERS')],
 'kipper': [('THE LOBSTER POT', ''), ('THE OLD SMUGGLER', '')], 'grocer': [('PEAS IN A POD', 'GREENGROCER'), ('GRAPE EXPECTATIONS', 'GREENGROCER')], 'white': [('SPIN & CHILL', 'WASHERS  COOKERS  FRIDGES')], 'brown': [('SQUARE EYES', 'TELEVISION & HI-FI')], 'secondhand': [('NEARLY NEW', 'USED FURNITURE BOUGHT & SOLD')],
 'bookies': [('SAFE BET', 'BOOKMAKERS')], 'pets': [('Bark & Ride', 'PET SUPPLIES')], 'cards': [('FULL DECK', 'TRADING CARDS & GAMES')]}
for k_, l_ in ALT.items():
    for i_, (t_, sm_) in enumerate(l_): w_, _, f_, c_, bg_, _ = FAS[k_]; FAS['%s_%d' % (k_, i_ + 2)] = (w_, t_, f_, c_, bg_, sm_)
def fascias():
    for k, (w, t, f, c, bg, sm) in FAS.items():
        b = B(w, .56, bg, 118 if k[-2:] in ('_2', '_3') else 170); shade = '%02x%02x%02x' % mix(h(bg), (0, 0, 0), .45); b.border(.045, '%02x%02x%02x' % mix(h(bg), h(c), .28), .009)
        if t and sm: b.text(t, w / 2, .235, .30, f, c, w - .7, .012, shade); b.text(sm, w / 2, .44, .105, 'thin', c, w - .8, .022)
        elif t: b.text(t, w / 2, .285, .37 if f != 'script' else .42, f, c, w - .6, .014 if f != 'script' else 0, shade)
        b.save('f_' + k)
def pic(b, k, x, y, r, c, bg): # small emblems for hanging signs
    k = k.split('_')[0]
    if k in ('pub', 'chandler', 'kipper'): # anchor in a rope ring
        b.disc(x, y, r, c, r * .10); b.disc(x, y, r * .82, c, r * .04); b.line([(x, y - r * .45), (x, y + r * .55)], c, r * .11); b.disc(x, y - r * .52, r * .12, c, r * .07); b.line([(x - r * .28, y - r * .25), (x + r * .28, y - r * .25)], c, r * .09); b.line([(x + math.cos(a) * r * .5, y + r * .08 + math.sin(a) * r * .5) for a in np.linspace(.25, math.pi - .25, 14)], c, r * .10)
    elif k in ('chippy',): b.g.ellipse([(x - r) * b.d, (y - r * .42) * b.d, (x + r * .55) * b.d, (y + r * .42) * b.d], h(c)); b.poly([(x + r * .4, y), (x + r, y - r * .5), (x + r, y + r * .5)], c); b.disc(x - r * .62, y - r * .1, r * .09, bg); b.line([(x - r * .3, y - r * .3), (x - r * .22, y), (x - r * .3, y + r * .3)], bg, r * .05)
    elif k in ('barber', 'hair'): b.line([(x - r * .6, y - r * .8), (x + r * .45, y + r * .45)], c, r * .13); b.line([(x + r * .6, y - r * .8), (x - r * .45, y + r * .45)], c, r * .13); b.disc(x + r * .55, y + r * .62, r * .24, c, r * .11); b.disc(x - r * .55, y + r * .62, r * .24, c, r * .11)
    elif k in ('cafe', 'bakery'): b.poly([(x - r * .7, y - r * .1), (x + r * .5, y - r * .1), (x + r * .3, y + r * .7), (x - r * .5, y + r * .7)], c); b.disc(x + r * .55, y + r * .2, r * .26, c, r * .1); [b.line([(x + q * r, y - r * .25), (x + q * r + r * .1, y - r * .5), (x + q * r, y - r * .8)], c, r * .08) for q in (-.4, -.1, .2)]
    elif k in ('books', 'law'): b.poly([(x, y - r * .5), (x - r * .9, y - r * .7), (x - r * .9, y + r * .55), (x, y + r * .75)], c); b.poly([(x, y - r * .5), (x + r * .9, y - r * .7), (x + r * .9, y + r * .55), (x, y + r * .75)], c); b.line([(x, y - r * .5), (x, y + r * .75)], bg, r * .08)
    elif k in ('music',): b.disc(x, y, r * .9, c); b.disc(x, y, r * .62, bg, r * .03); b.disc(x, y, r * .45, bg, r * .03); b.disc(x, y, r * .3, bg); b.disc(x, y, r * .08, c)
    elif k in ('flowers',): [b.disc(x + math.cos(a) * r * .5, y + math.sin(a) * r * .5, r * .32, c) for a in np.linspace(0, 6.283, 7)[:-1]]; b.disc(x, y, r * .28, bg)
    elif k in ('tattoo', 'pawn'): [b.disc(x + q * r * .55, y + (r * .35 if q else -r * .35), r * .36, c) for q in (-1, 0, 1)]
    elif k in ('optician',): [b.disc(x + q * r * .5, y, r * .4, c, r * .12) for q in (-1, 1)]; b.line([(x - r * .12, y), (x + r * .12, y)], c, r * .1)
    else: b.poly([(x + math.cos(a) * r * (1 if i % 2 == 0 else .42), y + math.sin(a) * r * (1 if i % 2 == 0 else .42)) for i, a in enumerate(np.linspace(-math.pi / 2, 1.5 * math.pi, 11)[:-1])], c)
def hanging():
    b = B(.86, 1.20, '1e1d1c', 330); b.border(.035, 'c9a350', .014); b.border(.062, 'c9a350', .005); b.text('THE', .43, .16, .10, 'slab', 'dcb660'); b.text('HARBOUR', .43, .285, .145, 'slab', 'dcb660', .70); b.text('INN', .43, .425, .145, 'slab', 'dcb660'); pic(b, 'pub', .43, .72, .19, 'dcb660', '1e1d1c'); b.text('EST. 1782', .43, 1.04, .095, 'slab', 'dcb660', .66); b.save('h_pub')
    for k in ('chippy', 'barber', 'books', 'cafe', 'music', 'flowers', 'tattoo', 'antiques', 'hair', 'bakery', 'optician', 'chandler', 'pawn', 'law', 'curry', 'sweets', 'kipper'):
      for k in [k] + [q for q in FAS if q.startswith(k + '_')]:
        w, t, f, c, bg, sm = FAS[k]; b = B(.80, .62, bg, 130 if k[-2:] in ('_2', '_3') else 220); b.border(.03, c, .010); pic(b, k, .40, .235, .13, c, bg); b.text(t, .40, .47, .15, f, c, .66); b.save('h_' + k)
    b = B(1.0, .98, '3a4d60', 300); b.text('WEYMOUTH', .5, .235, .135, 'sans', 'e9eef2', .8, .006); b.text('FRESH', .5, .455, .24, 'sans', 'ffffff', .8, .006); b.text('& SAVE', .5, .70, .24, 'sans', 'ffffff', .8, .006); b.save('h_super')
def supermarket():
    w = 14.4; b = B(w, 1.55, '3a4d60', 141); c = 'e8edf1'; x = 6.3
    b.text('WEYMOUTH', x, .27, .30, 'sans', c, None, .02); b.text('FRESH & SAVE', x, .74, .60, 'sans', 'f6f9fb', None, .02); b.text('LOCAL SUPERMARKET', x, 1.24, .25, 'sans', c, None, .016)
    b.text('OPEN 7 AM - 11 PM', .45, 1.28, .20, 'sans', c, None, .008, None, 'lm'); b.text('LOCAL PRODUCE', 10.2, .80, .36, 'sans', c, None, .016, None, 'lm'); b.save('f_super')
    # lower window film: teal with a lime sweep
    b = B(4.0, .82, '3e97a2', 120); b.poly([(0, .10), (1.2, .02), (2.6, .16), (4.0, .04), (4.0, 0), (0, 0)], 'a9c94d'); b.poly([(0, .21), (1.3, .10), (2.7, .25), (4.0, .13), (4.0, .05), (2.6, .17), (1.2, .03), (0, .11)], '6cb7a0'); b.save('film')
def veg(b, x, y, k): # a pile of painted produce
    b.disc(x - .10 * k, y, .105 * k, 'c8553d'); b.disc(x - .13 * k, y - .03 * k, .03 * k, 'e08a70'); b.line([(x - .10 * k, y - .10 * k), (x - .07 * k, y - .15 * k)], '5b7a3c', .02 * k); b.disc(x + .06 * k, y + .015 * k, .09 * k, 'd99a3e'); b.disc(x + .035 * k, y - .015 * k, .025 * k, 'ecc27d'); b.rect(x + .13 * k, y - .17 * k, x + .25 * k, y + .10 * k, 'd8b56a', 0, .03 * k); b.rect(x + .13 * k, y - .06 * k, x + .25 * k, y + .03 * k, 'f3e9d2'); b.disc(x - .23 * k, y + .03 * k, .07 * k, '7f9f4a'); b.disc(x, y + .07 * k, .055 * k, '9ab157')
def posters():
    b = B(.62, .86, 'f3f1ea', 340); b.poly([(0, 0), (.62, 0), (.62, .20), (0, .34)], '3f9a98'); b.text('FRESH', .31, .11, .11, 'sans', 'ffffff'); b.text('TODAY', .24, .20, .07, 'thin', 'ffffff'); veg(b, .31, .55, 1.0); b.text('GROWN IN DORSET', .31, .77, .055, 'sans', '3b4a50', .5); b.save('p_veg')
    b = B(.50, .74, 'f1f3f4', 340); b.rect(.0, .07, .50, .20, '3c6f9f'); b.text('HOT DEALS', .25, .135, .10, 'sans', 'ffffff', .42); [(b.rect(.06, .26 + i * .062, .06 + q, .28 + i * .062, '7f8a92'), b.rect(.37, .255 + i * .062, .44, .285 + i * .062, 'b8504a')) for i, q in enumerate((.24, .20, .26, .17, .23, .21, .15))]; b.save('p_deals')
    b = B(.42, .60, 'fbf6ea', 340); b.rect(.04, .05, .38, .15, 'b8504a'); b.text('2 FOR £3', .21, .10, .075, 'sans', 'ffffff', .3); veg(b, .20, .33, .62); [b.rect(.07, .45 + i * .04, .07 + q, .463 + i * .04, '9aa2a6') for i, q in enumerate((.27, .22, .25))]; b.save('p_two')
    b = B(.42, .60, 'e9eef0', 340); b.text('STAFF', .21, .10, .10, 'sans', '3a4d60'); b.text('WANTED', .21, .20, .10, 'sans', '3a4d60', .34); [b.rect(.06, .29 + i * .042, .06 + q, .303 + i * .042, '8b969c') for i, q in enumerate((.29, .25, .30, .20))]; b.rect(.06, .49, .36, .55, 'a9c94d'); b.text('£10.42 / HR', .21, .52, .045, 'sans', '20303c'); b.save('p_staff')
    b = B(.17, .20, 'f1f4f5', 340); b.line([(.035, .10), (.135, .10)], '2b3036', .018); b.line([(.075, .06), (.035, .10), (.075, .14)], '2b3036', .018); b.save('p_arrow')
    b = B(.30, .42, 'f7f4ec', 340); b.rect(.03, .04, .27, .22, '9fb4b9'); b.poly([(.06, .20), (.06, .13), (.13, .08), (.20, .13), (.20, .20)], 'b0694f'); b.rect(.11, .15, .15, .20, 'f3efe4'); [b.rect(.03, .25 + i * .032, .03 + q, .262 + i * .032, '858f94') for i, q in enumerate((.20, .16, .22))]; b.rect(.03, .36, .15, .395, '2f5547'); b.save('p_house')
    b = B(.60, .84, 'e4e8ea', 300); b.poly([(0, .84), (0, .42), (.25, .30), (.60, .52), (.60, .84)], '4d8ea3'); b.disc(.42, .20, .09, 'eec56b'); b.poly([(.20, .62), (.34, .28), (.34, .62)], 'fbfbf8'); b.poly([(.15, .64), (.46, .64), (.40, .71), (.20, .71)], '9c4a3f'); b.text('WEYMOUTH', .30, .10, .085, 'deco', '3a4d60', .5); b.text('BY THE SEA', .30, .78, .06, 'deco', 'ffffff', .5); b.save('p_sea')
    b = B(.60, .84, '26364a', 300); [b.line([(.30, .42), (.30 + math.cos(a) * .6, .42 + math.sin(a) * .6)], '35506a', .03) for a in np.linspace(0, 6.283, 13)]; b.text('LIVE', .30, .22, .17, 'cond', 'f0ddae'); b.text('MUSIC', .30, .40, .17, 'cond', 'f0ddae', .5); b.text('FRIDAYS 8PM', .30, .60, .07, 'thin', 'ffffff'); b.text('ON THE QUAY', .30, .70, .07, 'thin', '8fcbd6'); b.save('p_live')
    b = B(.58, .92, '26282a', 340); c = 'e9e6dc'; b.text("TODAY'S", .29, .10, .10, 'patua', c); b.text('TABLE', .29, .205, .10, 'patua', c); [b.text(t, .29, .33 + i * .083, .062, 'thin', q, .48) for i, (t, q) in enumerate((('Crab sandwich', c), ('Leek & potato soup', c), ('Fish pie of the day', c), ('Sticky toffee pud', 'e8c874'), ('Mug of tea  £1.80', '9fd0c9')))]; b.line([(.08, .78), (.50, .78)], c, .006); b.text('TILL THREE', .29, .85, .07, 'patua', 'e8a08f'); b.save('p_chalk')
    b = B(.36, .50, 'f4efe2', 340); b.text('MENU', .18, .06, .06, 'serif', '3a3431'); [b.rect(.05, .11 + i * .034, .05 + q, .119 + i * .034, '8d877d') for i, q in enumerate((.2, .24, .17, .22, .25, .19, .23, .16, .21, .24, .18))]; b.save('p_menu')
    b = B(.36, .14, 'f6f4ec', 340); b.border(.012, '2c4a68', .006); b.text('OPEN', .18, .072, .10, 'sans', '2c4a68'); b.save('p_open')
    b = B(1.6, .60, '23262a', 260); [(b.rect(.06 + i * .50, .06, .50 + i * .50, .54, '33383d'), b.text(t, .28 + i * .50, .12, .055, 'sans', 'e6c468'), [(b.rect(.10 + i * .50, .20 + j * .06, .10 + i * .50 + q, .215 + j * .06, 'cfd2cf'), b.rect(.41 + i * .50, .20 + j * .06, .46 + i * .50, .215 + j * .06, 'e6c468')) for j, q in enumerate((.22, .18, .25, .2, .15))]) for i, t in enumerate(('COD', 'CHIPS', 'EXTRAS'))]; b.save('p_board')
def plates():
    for k, t in (('mary', 'ST. MARY STREET'), ('market', 'MARKET STREET'), ('king', 'KING STREET'), ('quay', 'CUSTOM HOUSE QUAY')): b = B(1.36, .25, 'eceae3', 340); b.border(.014, '2a2c2f', .008); b.text(t, .68, .131, .155, 'sans', '26282b', 1.2, .004); b.save('n_' + k)
    b = B(.60, .84, 'f0f1ef', 340); b.border(.012, '2a2c2f', .006); b.text('PEDESTRIAN', .30, .085, .075, 'sans', '26282b', .52); b.text('ZONE', .30, .19, .13, 'sans', '26282b'); b.disc(.30, .47, .185, 'c43f3c'); b.disc(.30, .47, .137, 'f4f4f1'); b.disc(.222, .52, .040, '26282b', .014); b.disc(.378, .52, .040, '26282b', .014); b.line([(.222, .52), (.27, .46), (.35, .46), (.378, .52)], '26282b', .016); b.disc(.30, .385, .024, '26282b'); b.line([(.30, .405), (.29, .455), (.33, .47)], '26282b', .020); b.text('EXCEPT ACCESS', .30, .73, .060, 'sans', '26282b', .5); b.save('s_ped')
    b = B(.60, .30, 'd9a53a', 340); b.border(.012, '3a2f18', .006); b.rect(.05, .06, .20, .24, '26405f'); b.text('P', .125, .152, .14, 'sans', 'ffffff'); b.text('No loading', .39, .10, .07, 'sans', '2b2518', .34); b.text('at any time', .39, .19, .07, 'sans', '2b2518', .34); b.save('s_load')
    b = B(.56, .22, '1d2024', 340); b.text('LITTER', .28, .115, .15, 'slab', 'b98f45', .48, .008); b.save('l_text', False)
    b = B(.20, .26, '1d2024', 340); b.rect(.02, .02, .18, .24, 'b98f45', .008, .02); b.disc(.085, .075, .020, 'b98f45'); b.line([(.085, .10), (.085, .16), (.065, .215)], 'b98f45', .018); b.line([(.085, .115), (.125, .125)], 'b98f45', .014); b.line([(.115, .155), (.12, .215), (.155, .215), (.16, .155)], 'b98f45', .010); b.save('l_icon', False)
    b = B(.26, .36, 'f2f0e8', 340); b.border(.008, '3a3a3a', .004); b.text('POST', .13, .05, .055, 'sans', 'a03230'); [b.rect(.03, .10 + i * .035, .03 + q, .11 + i * .035, '6d7276') for i, q in enumerate((.18, .20, .14, .19, .16, .20))]; b.save('l_post')
    b = B(.62, .16, 'b03a36', 420, 0); b.text('POST OFFICE', .31, .08, .095, 'slab', 'e8b9a8', .56); b.save('l_box', False)
    b = B(.80, .40, '3f6a8d', 260); b.text('TAXIS', .4, .2, .2, 'sans', 'ffffff'); b.save('s_taxi')
    b = B(2.6, .5, '3f5f7a', 200); b.text('WEYMOUTH LIBRARY', 1.3, .25, .30, 'serif', 'f4efe2', 2.4); b.save('f_library')
# ---------------------------------------------------------------- railway, car parks, the square, painted walls
def railway():
    b = B(2.4, .52, '1f3a5c', 240); b.rect(.05, .05, 2.35, .47, 'e9eef0', .012); b.text('WEYMOUTH', 1.2, .265, .30, 'sans', 'f4f7f8', 2.0, .012); b.save('r_name')
    b = B(1.9, .95, '14181e', 260); b.rect(0, 0, 1.9, .15, '1f3a5c'); b.text('DEPARTURES', .10, .078, .085, 'sans', 'f4f7f8', None, .003, None, 'lm')
    for i, (t, d, pf, e) in enumerate((('14:07', 'Dorchester', '1', 'On time'), ('14:20', 'London', '2', 'On time'), ('14:38', 'Southampton', '1', 'Exp 14:51'), ('14:52', 'Yeovil', '3', 'Cancelled'), ('15:07', 'Dorchester', '1', 'On time'))):
        y = .235 + i * .125; c = 'ffb545' if e != 'Cancelled' else 'ff7a5c'; b.text(t, .08, y, .085, 'thin', c, None, 0, None, 'lm'); b.text(d, .42, y, .085, 'thin', c, None, 0, None, 'lm'); b.text(pf, 1.22, y, .085, 'thin', c); b.text(e, 1.36, y, .085, 'thin', c, .48, 0, None, 'lm')
    b.text('Badger on the line at Upwey', .95, .885, .065, 'thin', 'ffd9a0', 1.7); b.save('r_dep', False)
    for i in (1, 2, 3): b = B(.42, .42, '1f3a5c', 240); b.border(.02, 'e9eef0', .01); b.text(str(i), .21, .225, .30, 'sans', 'f4f7f8'); b.save('r_p%d' % i)
    b = B(1.3, .30, 'e8b43a', 240); b.text('Way out', .10, .155, .19, 'sans', '20242a', None, 0, None, 'lm'); b.line([(.92, .15), (1.18, .15)], '20242a', .03); b.line([(1.08, .07), (1.19, .15), (1.08, .23)], '20242a', .03); b.save('r_way')
    b = B(1.3, .30, '1f3a5c', 240); b.text('TICKETS', .65, .155, .19, 'sans', 'f4f7f8', None, .01); b.save('r_tix')
    b = B(1.1, .20, '14181e', 260); b.text('LONDON', .55, .105, .15, 'thin', 'ffb545', None, .012); b.save('r_dest', False)
    b = B(2.6, .34, '27476e', 220, .2); b.text('Jurassic Coastway', 1.3, .17, .25, 'script', 'eaf3f6', 2.4); b.save('r_co', False)
    b = B(.62, .92, '9fd0dc', 300); b.poly([(0, .58), (.62, .50), (.62, .92), (0, .92)], '2f6f94'); b.poly([(0, .70), (.62, .64), (.62, .92), (0, .92)], 'e6cf9a'); b.disc(.47, .16, .075, 'f6e2a0'); b.poly([(.10, .60), (.40, .58), (.34, .66), (.14, .66)], 'f3f1e8'); b.line([(.24, .60), (.24, .34)], '3a4a55', .010); b.poly([(.25, .35), (.25, .57), (.41, .57)], 'd9574a'); b.poly([(.23, .38), (.23, .57), (.12, .57)], 'f3f1e8'); b.text('WEYMOUTH', .31, .76, .10, 'deco', '1f3a5c', .56); b.text('by train, mostly', .31, .845, .055, 'script', '1f3a5c', .5); b.save('r_post1')
    b = B(.62, .92, '1f3150', 300); [b.line([(.62 * i / 7, 0), (.31 + (i - 3.5) * .02, .55)], '2f5578', .012) for i in range(8)]; b.poly([(.05, .92), (.18, .46), (.44, .46), (.57, .92)], 'e9eef0'); b.poly([(.20, .50), (.42, .50), (.45, .66), (.17, .66)], '14202e'); b.rect(.12, .70, .50, .74, '49b4cc'); b.disc(.17, .82, .03, 'ffe9a8'); b.disc(.45, .82, .03, 'ffe9a8'); b.text('LONDON', .31, .13, .13, 'cond', 'ffffff', .54); b.text('UPPER TIERS  2H 41', .31, .25, .06, 'cond', '7fd0e2', .54); b.save('r_post2')
def carparks():
    b = B(.56, .56, '2f63a8', 240); b.border(.02, 'f4f7f8', .012); b.text('P', .28, .30, .42, 'sans', 'ffffff'); b.save('c_p')
    b = B(.9, 1.2, '26415f', 240); b.rect(.05, .05, .25, .25, '2f63a8'); b.text('P', .15, .158, .17, 'sans', 'ffffff'); b.text('PAY & DISPLAY', .58, .15, .09, 'sans', 'ffffff', .56)
    [(b.text(a, .07, .37 + i * .105, .075, 'thin', 'dfe8ee', None, 0, None, 'lm'), b.text(c, .83, .37 + i * .105, .075, 'sans', 'ffffff', None, 0, None, 'rm') if False else b.text(c, .74, .37 + i * .105, .075, 'sans', 'ffffff')) for i, (a, c) in enumerate((('Up to 1 hour', '£2.60'), ('Up to 3 hours', '£6.90'), ('All day', '£14.00'), ('Blue badge', 'Free'), ('Lost ticket', 'Soul')))]
    b.rect(.05, .94, .85, 1.14, 'e8b43a'); b.text('CAMERAS IN USE', .45, 1.045, .085, 'sans', '20242a', .74); b.save('c_tariff')
    b = B(.40, .20, '1f8f6a', 300); b.text('EV', .2, .105, .15, 'sans', 'ffffff'); b.save('c_ev')
    b = B(1.6, .34, 'd8453f', 220); b.text('TROLLEYS', .8, .175, .24, 'sans', 'ffffff', 1.4, .01); b.save('c_trol')
    b = B(3.0, .5, '3f6b4a', 200); b.text('Garden Centre', 1.5, .25, .36, 'bree', 'f4efdc', 2.8); b.save('c_garden')
    for i, (a, c) in enumerate((('£1,495', '2f63a8'), ('£5,250', 'd8453f'), ('£17,900', '2a2d33'), ('£899', '1f8f6a'))): b = B(.70, .24, c, 280); b.text(a, .35, .125, .19, 'cond', 'ffffff', .62); b.save('c_price%d' % i)
    b = B(1.5, .9, 'f0b84a', 200); b.text('ONE CAREFUL', .75, .25, .22, 'cond', '20242a', 1.34); b.text('OWNER', .75, .50, .26, 'cond', '20242a', 1.34); b.text('(and nine others)', .75, .75, .11, 'script', '20242a', 1.2); b.save('c_dealer')
    b = B(3.0, .5, '2a3560', 200); b.text('DRIVE AWAY TODAY', 1.5, .25, .34, 'cond', 'ffffff', 2.8, .01); b.save('c_drive')
def square():
    for k, t, f, bg, c, sub in (('crepe', 'Crepe Expectations', 'script', '2f6f8f', 'f6efdc', ''), ('bao', 'BAO DOWN', 'cond', '26292f', 'f0b84a', 'STEAMED BUNS'), ('burg', 'BUN INTENDED', 'patua', 'b8503f', 'fbf1dc', 'SMASH BURGERS')): b = B(2.6, .55, bg, 220); b.text(t, 1.3, .27 if not sub else .22, .34 if not sub else .28, f, c, 2.4); (b.text(sub, 1.3, .44, .09, 'cond', c, 2.0, .03) if sub else 0); b.save('q_' + k)
    b = B(1.7, .46, 'f6d9dc', 240); b.text('Mr Slippy', .85, .22, .32, 'script', '2f6f9a', 1.5); b.save('q_ice')
    b = B(.62, .92, 'f4f1e8', 280); [(b.disc(.20, .20 + i * .115, .036, c), b.text(t, .27, .20 + i * .115, .055, 'sans', '2a2d33', .30, 0, None, 'lm')) for i, (t, c) in enumerate((('99 Flake £4', 'f3e2c4'), ('Rocket £2.50', 'd8453f'), ('Twister £3', '6fae5a'), ('Fab £2.80', 'e07aa0'), ('Lolly £1.50', '4fa8c8')))]; b.text('ICES', .31, .085, .12, 'patua', '2f6f9a'); b.text('mind that child', .31, .855, .06, 'script', 'd8453f'); b.save('q_menu')
    b = B(2.0, .5, '1f3150', 200); b.text('LIVE ON THE SQUARE', 1.0, .19, .20, 'cond', 'ffffff', 1.84, .008); b.text('SATURDAYS, WEATHER PERMITTING (IT WON\'T)', 1.0, .39, .075, 'cond', '7fd0e2', 1.84); b.save('q_live')
def _aged(b, n, seed): # an old painted advert: brick showing through
    im = b.im.resize((b.W // SS, b.H // SS), Image.LANCZOS); a = np.asarray(im).astype(float); H, W = a.shape[:2]; q = np.random.default_rng(seed); br = np.array(h('a5664e'), float)
    f = np.asarray(Image.fromarray((q.random((H // 14 + 2, W // 20 + 2)) * 255).astype('u1')).resize((W, H), Image.BICUBIC)).astype(float) / 255; g = np.asarray(Image.fromarray((q.random((H // 4 + 2, W // 5 + 2)) * 255).astype('u1')).resize((W, H), Image.BICUBIC)).astype(float) / 255
    yy, xx = np.mgrid[0:H, 0:W]; ch = b.d / SS * .075; row = (yy // ch).astype(int); joint = (yy % ch < 1.2) | (((xx + (row % 2) * b.d / SS * .11) % (b.d / SS * .22)) < 1.2); k = np.clip((f * .65 + g * .35 - .34) * 3.0, .10, .90); k[joint] *= .55; tone = br * (.9 + .2 * q.random(int(row.max()) + 1)[row][..., None]); tone[joint] = np.array(h('b9a48c'))
    o = a * k[..., None] + tone * (1 - k[..., None]); im = Image.fromarray(np.clip(o, 0, 255).astype('u1')); R[n] = im
def walls():
    b = B(4.6, 3.4, 'e6d9b8', 95); b.border(.10, '2f4a63', .05); b.text("HOVELL'S", 2.3, .72, .85, 'slab', '2f4a63', 4.0); b.text('CUSTARD', 2.3, 1.62, .95, 'slab', 'b8503f', 4.1); b.text('POWDER', 2.3, 2.42, .62, 'slab', '2f4a63', 3.4); b.text('NOURISHES THE NERVES', 2.3, 2.98, .24, 'cond', '2f4a63', 3.8, .02); _aged(b, 'm_ghost1', 3)
    b = B(4.6, 3.0, '2c4a60', 95); b.text('BRINE & SON', 2.3, .62, .72, 'serif', 'ecdfc0', 4.2); b.line([(.5, 1.08), (4.1, 1.08)], 'ecdfc0', .04); b.text('COAL  COKE  ICE', 2.3, 1.52, .55, 'cond', 'ecdfc0', 4.0, .03); b.text('& FUNERALS', 2.3, 2.22, .60, 'serif', 'ecdfc0', 3.6); b.text('EST. 1874', 2.3, 2.70, .22, 'cond', 'ecdfc0', None, .02); _aged(b, 'm_ghost2', 5)
    b = B(4.6, 3.0, '6b3a34', 95); b.text("TIDEWELL'S", 2.3, .70, .80, 'script', 'f0ddb0', 4.2); b.text('PALE ALE', 2.3, 1.62, .90, 'slab', 'f0ddb0', 4.0); b.text('A MEAL IN ITSELF', 2.3, 2.44, .34, 'cond', 'f0ddb0', 3.6, .03); _aged(b, 'm_ghost3', 8)
    # the big wave: flat blues, halftone sky, one gull
    b = B(6.4, 4.8, '8fd0de', 100, .2); q = np.random.default_rng(12)
    for j in range(26):
        for i in range(34): r = .075 * (1 - j / 26); b.disc(.1 + i * .19 + (j % 2) * .095, .1 + j * .095, r, 'e8f5f4') if r > .012 else 0
    b.disc(4.9, 1.25, .62, 'f6f2e2'); X = np.linspace(-.2, 6.6, 60)
    for k, (y, a, c) in enumerate(((2.6, .34, '3f93b0'), (3.05, .30, '2b6f97'), (3.55, .26, '1f4f7c'), (4.05, .22, '173a60'), (4.45, .16, '10263f'))): b.poly([(x, y + a * np.sin(x * 1.5 + k * 1.3) + a * .35 * np.sin(x * 3.7 + k)) for x in X] + [(6.6, 5), (-.2, 5)], c); b.line([(x, y + a * np.sin(x * 1.5 + k * 1.3) + a * .35 * np.sin(x * 3.7 + k)) for x in X], 'eaf6f5', .045)
    cr = lambda P, n=14: [tuple(.5 * (2 * np.array(P[i]) + (np.array(P[i + 1]) - P[i - 1]) * t + (2 * np.array(P[i - 1]) - 5 * np.array(P[i]) + 4 * np.array(P[i + 1]) - P[i + 2]) * t * t + (3 * np.array(P[i]) - P[i - 1] - 3 * np.array(P[i + 1]) + P[i + 2]) * t ** 3)) for i in range(1, len(P) - 2) for t in np.linspace(0, 1, n)[:-1]]
    back = cr([(-.6, 3.6), (-.3, 3.5), (.7, 2.75), (1.5, 1.75), (2.5, .98), (3.35, .95), (3.95, 1.35), (4.12, 1.95), (4.0, 2.4)]); curl = cr([(4.0, 1.6), (4.10, 1.95), (3.72, 1.86), (3.25, 1.72), (2.75, 1.95), (2.45, 2.55), (2.55, 3.25), (3.1, 3.85), (4.0, 4.2), (5, 4.3)]); sh_ = back + curl; b.poly(sh_ + [(-.3, 4.4)], '1f4f7c')
    for k, c in ((.86, '2f7fa8'), (.70, '3f9ab8'), (.52, '6fbccd')): b.poly(cr([(-.4, 3.9), (-.2, 3.8), (1.0 * 1, 3.05), (1.0 + 1.0 * k, 2.45 - .62 * k), (1.6 + 1.25 * k, 2.35 - 1.12 * k), (2.55 + .5 * k, 2.15 - .95 * k), (2.55, 2.0), (2.2 + .1 * k, 2.75), (2.2, 3.6), (2.6, 4.2), (3, 4.4)]) + [(-.2, 4.4)], c)
    [b.line(cr([(.2 + i * .28, 4.3 - i * .1), (.5 + i * .26, 3.75 - i * .12), (1.25 + i * .22, 2.75 - i * .13), (2.0 + i * .16, 1.95 - i * .11), (2.9 + i * .1, 1.45 - i * .05), (3.6, 1.4)]), 'dff3f3', .035) for i in range(4)]
    b.line(back, 'f4fbfa', .13)
    for i, (x, y) in enumerate(back[44:] + curl[:16]): b.disc(x, y, .085 + .05 * (i % 3), 'f4fbfa'); (b.line([(x, y), (x + .16 + .10 * (i % 2), y + .20 + .08 * (i % 3))], 'f4fbfa', .075), b.disc(x + .17 + .10 * (i % 2), y + .22 + .08 * (i % 3), .05, 'f4fbfa')) if i % 3 == 0 else 0
    [b.disc(3.9 + q.normal(0, .55), 1.1 + q.normal(0, .5), q.uniform(.015, .045), 'f4fbfa') for _ in range(40)]
    for k, (y, a, c) in enumerate(((3.75, .22, '1f4f7c'), (4.15, .16, '173a60'), (4.42, .10, '10263f'))): b.poly([(x, y + a * np.sin(x * 1.5 + k * 1.3 + 2) + a * .35 * np.sin(x * 3.7 + k)) for x in X] + [(6.6, 5), (-.2, 5)], c); b.line([(x, y + a * np.sin(x * 1.5 + k * 1.3 + 2) + a * .35 * np.sin(x * 3.7 + k)) for x in X], 'eaf6f5', .04)
    b.line([(4.35, .95), (4.62, .80), (4.85, .97), (5.08, .80), (5.35, .95)], '1a2c40', .06); b.text('KEEP YOUR HEAD UP', 3.2, 4.62, .30, 'cond', 'f4fbfa', 5.6, .03); b.save('m_wave')
    # the herring with a crown, in slashes
    b = B(5.4, 4.0, '14202e', 100, .2); b.poly([(0, 4), (0, 2.6), (5.4, .5), (5.4, 1.9)], '2f8fb0'); b.poly([(0, 4), (0, 3.5), (5.4, 1.5), (5.4, 1.75)], 'eaf6f5'); top = cr([(.7, 2.5), (.85, 2.22), (1.25, 1.72), (1.95, 1.38), (2.75, 1.32), (3.45, 1.58), (3.95, 1.98), (4.45, 1.50), (4.85, 1.35), (5, 1.3)]); bot = cr([(5, 1.4), (4.85, 1.35), (4.62, 1.95), (4.68, 2.45), (4.95, 3.0), (4.45, 2.85), (3.95, 2.38), (3.3, 2.78), (2.5, 2.98), (1.7, 2.85), (1.15, 2.58), (.85, 2.22), (.8, 2.1)]); F = top + bot; b.poly([(x + .10, y + .12) for x, y in F], '0b121b'); b.poly(F, 'e6eff1'); b.poly([p_ for p_ in top if p_[0] < 3.95] + cr([(4.2, 1.9), (3.95, 1.98), (3.2, 1.92), (2.4, 1.72), (1.7, 1.78), (.95, 2.12), (.8, 2.2)]), '4fa3c4'); b.line(cr([(1.7, 1.2), (1.95, 1.55), (1.82, 2.1), (1.95, 2.65), (2.1, 2.9)]), '9fb7c0', .05); b.line([(.88, 2.34), (1.22, 2.36)], '14202e', .035); b.poly([(2.2, 1.40), (2.75, .98), (3.2, 1.45)], '2f7fa8'); b.disc(1.42, 2.06, .15, '14202e'); b.disc(1.38, 2.02, .05, 'ffffff'); [b.line([(2.2 + i * .30 + (j % 2) * .15, 2.05 + j * .18), (2.30 + i * .30 + (j % 2) * .15, 2.14 + j * .18), (2.2 + i * .30 + (j % 2) * .15, 2.23 + j * .18)], '9fb7c0', .03) for i in range(5 - (j == 3)) for j in range(4)]; b.poly([(1.22, 1.66), (.92, 1.02), (1.32, 1.20), (1.42, .72), (1.74, 1.06), (2.05, .68), (2.12, 1.36)], 'f0b84a'); b.text('NO GODS', 3.55, 3.22, .40, 'cond', 'f0b84a', 3, .02); b.text('NO MACKEREL', 3.95, 3.66, .34, 'cond', 'f4fbfa', 3, .02); b.save('m_fish')
    b = B(6.0, 3.0, '1f3150', 100, .2); b.poly([(0, 3), (2.6, 0), (6, 0), (6, 3)], '49b4cc'); b.poly([(0, 3), (2.4, 0), (2.7, 0), (.4, 3)], 'f4fbfa'); b.text('LIFTED A CAR', 4.0, .62, .55, 'cond', '10202f', 3.6); b.text('LATELY?', 4.0, 1.25, .62, 'cond', 'ffffff', 3.4); b.text('Report unusual strength. Guardians Hotline 0800 000 NEO', 4.05, 2.0, .16, 'sans', '10202f', 3.5); b.text('Your neighbours already have.', 4.05, 2.35, .20, 'script', '10202f', 3.4); b.disc(1.05, 1.0, .55, 'f4fbfa', .07); b.line([(.72, 1.05), (.98, 1.30), (1.42, .70)], 'f4fbfa', .12); b.save('m_bill1')
    b = B(6.0, 3.0, 'eef2f1', 100, .2); b.rect(0, 2.2, 6, 3, '2f5547'); b.poly([(.5, 2.2), (.5, 1.1), (1.5, .45), (2.5, 1.1), (2.5, 2.2)], 'c9835f'); b.poly([(.3, 1.15), (1.5, .30), (2.7, 1.15), (2.55, 1.25), (1.5, .52), (.45, 1.25)], '3f4a52'); b.rect(1.25, 1.5, 1.75, 2.2, '2f5f97'); b.rect(.7, 1.35, 1.1, 1.75, 'bfe0ea'); b.rect(1.9, 1.35, 2.3, 1.75, 'bfe0ea'); b.text('A STUDIO FLAT', 4.2, .55, .50, 'cond', '20242a', 3.1); b.text('WITH REAL WALLS', 4.2, 1.10, .46, 'cond', 'b8503f', 3.1); b.text('Only £1,450 a month', 4.2, 1.65, .26, 'script', '20242a', 3.0); b.text('HARTLEY & CRUMB', 3.0, 2.62, .36, 'serif', 'f0ead9', 5.2, .02); b.save('m_bill2')
    b = B(6.0, 3.0, 'd8453f', 100, .2); [b.poly([(3 , 1.5), (3 + 5 * np.cos(a), 1.5 + 5 * np.sin(a)), (3 + 5 * np.cos(a + .13), 1.5 + 5 * np.sin(a + .13))], 'e8685c') for a in np.arange(0, 6.28, .2618)]; b.text('3 FOR 2', 3.0, .95, 1.15, 'cond', 'ffffff', 5.4, 0, '7a1f1f'); b.text('ON REGRET', 3.0, 1.95, .75, 'cond', 'f6e2a0', 5.0); b.text('FRESH & SAVE', 3.0, 2.65, .34, 'sans', 'ffffff', 4.0, .02); b.save('m_bill3')
def pack():
    import rectpack; W = 2048; P = 6; items = {}
    for n, im in R.items():
        w, ht = im.size
        if w + P * 2 > W: im = im.resize((W - P * 2, round(ht * (W - P * 2) / w)), Image.LANCZOS)
        items[n] = im
    for H in range(1536, 8200, 256):
        k = rectpack.newPacker(rotation=False, sort_algo=rectpack.SORT_AREA, pack_algo=rectpack.MaxRectsBssf); k.add_bin(W, H); [k.add_rect(im.size[0] + P * 2, im.size[1] + P * 2, n) for n, im in items.items()]; k.pack(); L = k.rect_list()
        if len(L) == len(items): break
    A = Image.new('RGB', (W, H), (90, 90, 90)); J = {}
    for _, x, y, w, ht, n in L: im = items[n]; A.paste(Image.fromarray(np.pad(np.asarray(im), ((P, P), (P, P), (0, 0)), 'edge')), (x, y)); J[n] = [(x + P) / W, (y + P) / H, (x + w - P) / W, (y + ht - P) / H, im.size[0] / im.size[1]]
    os.makedirs(OUT, exist_ok=True); A.save(OUT + 'signs.png'); json.dump(J, open(os.path.dirname(os.path.abspath(__file__)) + '/signs.json', 'w')); print('signs', A.size, len(J)); alt = {k: [dict(n=t, m=[[J[p + k][:4], J['%s%s_%d' % (p, k, i + 2)][:4]] for p in ('f_', 'h_') if p + k in J]) for i, (t, _) in enumerate(l)] for k, l in ALT.items()}; json.dump(alt, open(OUT + 'names.json', 'w'))
if __name__ == '__main__': fascias(); hanging(); supermarket(); posters(); plates(); railway(); carparks(); square(); walls(); pack()
