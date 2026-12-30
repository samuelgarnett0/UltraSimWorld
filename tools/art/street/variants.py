"""No two independent shops alike: every further shop of a kind gets its own name, lettering, board, paintwork and wall. Only chains share a sign.
Paints the boards into spare room at the foot of the sign sheet and writes names.json.   python variants.py  (after signs.py; safe to run again)"""
import json, numpy as np, signs as S, shops as SH
from PIL import Image
OLD, NEW, P = 7168, 8192, 6
SPEC = {q['id']: q for q in SH.S_}
# kind: [(name, small line, font, letters, board, wall)]; a name starting "=" is a chain's branch with the sign the first one has
V = {
 'bakery': [('Loaf Story', 'BAKERY', 'script', '3a2a20', 'e4c77f', 'c8d3cf'), ('THE UPPER CRUST', 'BAKERY', 'deco', 'f3e3bd', '34465a', 'e8cfa8'), ('KNEAD TO KNOW', 'BAKERY & TEAROOM', 'patua', 'fff4e2', 'a8503f', 'dfe3e0'), ('Dough Your Worst', 'BAKERY', 'bree', '2f3a34', 'b9cbb0', 'cfae9c')],
 'charity': [('THE LIFEBOAT SHOP', 'CHARITY SHOP', 'slab', 'f6f1e2', '274b78', 'b98a66'), ('SECOND HELPING', 'CHARITY SHOP', 'cond', '2a2d33', 'e8c04c', '8f5a48'), ('PAWS & PRAY', 'FOR DOGS NOBODY PICKED', 'patua', 'fdf6e6', '3f7f6a', 'c08a6c'), ('OLD GLORY', "THE VETERANS' SHOP", 'serif', 'efe3c4', '6a2f35', 'a87458')],
 'shoes': [('HEEL & TOE', 'SHOES & REPAIRS', 'deco', '2c2a2c', 'cdbfa6', '9c5f4a'), ('BEST FOOT FORWARD', 'SHOES', 'cond', 'f4f6f2', '2f5f6e', 'b78a68')],
 'music': [('SPIN DOCTOR', 'RECORDS', 'patua', '1f2630', '58b6bd', 'a8674e'), ('THE B SIDE', 'RECORDS & TAPES', 'slab', 'f6e4b4', 'a8452f', '7d5a4c'), ('NEEDLESS TO SAY', 'VINYL, BOUGHT & SOLD', 'deco', 'f2f0ea', '27382f', 'bf936f')],
 'hair': [('THE MANE EVENT', '', 'cond', 'f5dfe4', '6a2f52', 'dcd8cc'), ('HAIR AFFAIR', '', 'script', 'fbfaf6', '6f98a4', 'efd9cc'), ('SHEAR DELIGHT', 'CUTS FROM A TENNER', 'patua', '2c2a30', 'e9b84a', 'c98f76'), ('A SNIP AHEAD', 'HAIR & BEAUTY', 'deco', 'f1e6cf', '2f4f4a', 'e3d8c6'),
  ('NAILED IT', 'NAILS  HANDS  FEET', 'bree', 'fff3f1', 'b8405a', 'e6d8d0'), ('Tips & Toes', 'NAIL LOUNGE', 'script', '3a2f3c', 'dcc3d8', 'd9dfe0'), ('HARD AS NAILS', 'WALK RIGHT IN', 'cond', 'f7f2dc', '2f7f86', 'c99a80')],
 'toys': [('BRICKS & BEARS', '', 'bree', '2a3350', 'f0b73f', 'cfdde2'), ('THE ROCKING HORSE', '', 'serif', 'f7e9cc', '8a3a3a', 'e9dfc6')],
 'antiques': [('PAST CARING', 'ANTIQUES', 'deco', 'eadfbe', '2f4a44', 'd9cdb2'), ('OLD HAT', 'ANTIQUES & CURIOS', 'slab', '2c2622', 'b9a27a', 'c5cfca'), ('THE LONG GONE', 'HOUSE CLEARANCES', 'serif', 'e8e0cc', '5b2f38', 'e6dcc4'), ('DUST TO DUST', 'ANTIQUES', 'cond', 'f0c46a', '272a35', 'cdbfae')],
 'pizza': [('SLICE OF LIFE', 'PIZZA & PASTA', 'bree', 'fff3dc', 'b8432f', 'c79a72'), ('PIZZA THE ACTION', 'WOOD FIRED', 'patua', '1f2428', 'e6a83c', '8a5a4a')],
 'optician': [('EYE EYE, CAPTAIN', '', 'patua', 'f3f0e2', '274a66', 'c0906a'), ('CLEAR VIEW', '', 'sans', 'ffffff', '3f8a86', '8d5847'), ('A SIGHT FOR SORE EYES', '', 'serif', '2f2a38', 'cbb6cf', 'b27a5c')],
 'travel': [('FAR & AWAY', 'TRAVEL', 'script', '27343c', 'f0c458', 'dfe4e2'), ('PLANE SAILING', 'TRAVEL', 'cond', 'fdf3e4', 'c4573a', 'cddbe0'), ('GO AWAY', 'PACKAGE HOLIDAYS', 'slab', 'ffffff', '2f4f7f', 'e8d6b0')],
 'sweets': [('SUGAR & SPICE', 'SEASIDE ROCK', 'script', 'fff8ee', 'a8436a', 'dbe6df'), ('THE ROCK SHOP', 'LETTERED ALL THROUGH', 'cond', '8a2f4a', 'c9e0dd', 'f0dccb')],
 'cycles': [('SPOKE TOO SOON', 'CYCLES', 'patua', '20262a', 'd9a63a', '9a6650'), ('WHEELIE GOOD', 'BIKES & REPAIRS', 'bree', 'f4f6f3', '2f5f8a', 'bd8f6c')],
 'flowers': [('Petal Pushers', '', 'script', '4a2f3f', 'e6bccb', 'cfd9d2'), ('Budding Genius', '', 'bree', 'f4efd8', '2f4638', 'ead8b6')],
 'surf': [('BOARD STIFF', 'SURF & SAIL', 'patua', '1f3340', 'f0b04a', 'cfe0e2'), ('GUY ROPES', 'CAMPING & TRAIL', 'cond', 'f3ecd6', '4d6240', 'dcd3bd'), ('WIPE OUT', 'SURF SCHOOL & HIRE', 'slab', 'fdf8ec', 'c0503f', 'ece4d0'), ('TIDE & SEEK', 'DIVING & KAYAKS', 'bree', '20303f', '8fc7bd', 'e6cdb4')],
 'butcher': [('CHOP & CHANGE', 'BUTCHER', 'cond', 'f6efe0', '2f4a5c', 'c08e6a'), ('PRIME TIME', 'BUTCHER', 'patua', '3a1f20', 'e2c9a0', '94604c'), ('NICE TO MEAT YOU', 'BUTCHER & GRILL', 'bree', 'f8f1dd', '3a5640', 'aa7458')],
 'phones': [('RING THE CHANGES', 'REPAIRS & UNLOCKING', 'cond', 'f4f0ff', '7a3f7f', 'd3dcdf'), ('CRACKING PHONES', 'SCREENS WHILE YOU WAIT', 'patua', '1f262c', '8fc64a', 'e6dcc6')],
 'tattoo': [('THICK SKIN', 'TATTOO STUDIO', 'cond', 'f2e9d9', '7f2f2f', '8a6a5a'), ('NEEDLE POINT', 'TATTOO STUDIO', 'deco', '23262b', 'a9bdb8', 'b98a6a')],
 'chemist': [('HARBOUR PHARMACY', 'DISPENSING CHEMIST', 'sans', 'ffffff', '2f6f9a', 'e4d9bf'), ('DOSE & SONS', 'DISPENSING CHEMIST', 'slab', 'f2e6c6', '4a2f3f', 'cfd8d4'), ("ST. ALDHELM'S", 'PHARMACY', 'serif', '26382f', 'c4d2b4', 'e9e4d8')],
 'icecream': [('The Big Chill', 'GELATO', 'script', 'fff7f0', 'd9698a', 'e6eef0'), ('Scoop Dreams', 'GELATO', 'bree', '4a3a5f', 'cbbfe6', 'f3e2bd'), ('SUNDAE BEST', 'ICES & SHAKES', 'patua', 'fff8e4', '3f9a8c', 'f0d4cc')],
 'curry': [('NAAN THE WISER', 'RESTAURANT', 'bree', '2f2320', 'e0a53c', 'd8cdb8'), ('SPICE HARBOUR', 'RESTAURANT', 'deco', 'f0dca4', '24504f', 'ecd9b4')],
 'news': [('THE PAPER ROUND', 'NEWS  SWEETS  POST', 'slab', '20262c', 'e9e2cc', 'a86f54'), ("PENNY'S", 'NEWS  SWEETS  POST', 'script', 'fff4e4', 'b0453c', '8f5b4a'), ('=CORNER STORES',), ('FRESH & SAVE LOCAL', 'GROCERIES  NEWS  TOP-UP', 'sans', 'f6f9fb', '3a4d60', 'bfa284'), ('THE EARLY EDITION', 'NEWS & TOBACCO', 'serif', 'f0e6cc', '2f4a3a', 'b88664'), ('=CORNER STORES',), ('STOP PRESS', 'NEWS  SWEETS  CARDS', 'cond', '1f2226', 'f0c23c', '96604a'), ('QUAY NEWS', 'PAPERS & POST', 'patua', 'eaf4f6', '2f7f92', 'c69a78')],
 'books': [('NOVEL IDEA', 'BOOKS OLD & NEW', 'deco', 'f6ecd4', '8a4a2f', 'c9d8da'), ('CHAPTER & VERSE', 'BOOKS OLD & NEW', 'serif', '2a2f3c', 'cfc09a', 'e4c8bc')],
 'gallery': [('EASEL DOES IT', '', 'bree', 'f4f2ea', '3f4f6a', 'e8e2d0'), ('THE WHITE ROOM', '', 'thin', '20242a', 'f2f1ec', 'c8d0d2'), ('STILL LIFE', '', 'serif', 'e9d6a4', '3a2f38', 'dcc9b2')],
 'chandler': [('KNOTS & FATHOMS', 'SHIP CHANDLERS', 'serif', 'f0e6cc', '2f5f58', 'b07c5c'), ('THE BOSUN', 'SHIP CHANDLERS', 'patua', '22303c', 'd9b45c', '87564a'), ('ALL ABOARD', 'ROPE, PAINT & OILSKINS', 'cond', 'f7f1e2', '9a3a34', 'c29470')],
 'kipper': [('THE LOBSTER POT', '', 'slab', 'f3e2b4', '7a2f2c', 'd9d2c0'), ('THE OLD SMUGGLER', '', 'serif', 'd9c48a', '20283a', 'c9b89c'), ('THE SALT CELLAR', '', 'deco', '2b2a30', 'd8c7a2', 'b7c4c4')],
 'grocer': [('PEAS IN A POD', 'GREENGROCER', 'patua', '26402c', 'cfe08a', 'a66c52'), ('GRAPE EXPECTATIONS', 'GREENGROCER', 'serif', 'f2e8d8', '4f2f5a', 'be8e6a')],
 'white': [('SPIN & CHILL', 'WASHERS  COOKERS  FRIDGES', 'bree', 'ffffff', '2f8a7a', 'b48060')], 'brown': [('SQUARE EYES', 'TELEVISION & HI-FI', 'cond', '1f2430', 'e6923c', 'd8dcd6')], 'secondhand': [('NEARLY NEW', 'WE BUY & SELL NEARLY ANYTHING', 'patua', 'f8f2e0', '3f6a86', '9d6a50')],
 'arcade': [('THE LUCKY LOBSTER', 'AMUSEMENTS', 'patua', 'fff0c8', 'b8382f', 'cfe0e0'), ('FULL TILT', 'AMUSEMENTS', 'cond', '1c2238', 'f2b93a', 'd9c8dc')], 'bookies': [('SAFE BET', 'BOOKMAKERS', 'sans', 'f7f8f4', '7a2f3a', 'd2dad8')], 'pets': [('Bark & Ride', 'PET SUPPLIES', 'bree', '2a2f38', 'e8a86a', 'b08262')], 'cards': [('FULL DECK', 'TRADING CARDS & GAMES', 'slab', 'f6f0e4', '8a3038', 'd5dfe0')]}
HANG = ('barber', 'books', 'cafe', 'music', 'flowers', 'tattoo', 'antiques', 'hair', 'bakery', 'optician', 'chandler', 'curry', 'sweets', 'kipper')
def calm(c): v = S.h(c); l = .3 * v[0] + .55 * v[1] + .15 * v[2]; m = max(v) - min(v); k = 1 - .30 * max(0, min(1, (m - 60) / 90)); return '%02x%02x%02x' % tuple(int(max(0, min(255, (l + (x - l) * k) * (.96 if m > 90 else 1)))) for x in v) # town paint has weathered
if __name__ == '__main__':
    J = json.load(open(S.os.path.dirname(S.os.path.abspath(__file__)) + '/signs.json')); src = Image.open(S.OUT + 'signs.png').convert('RGB').crop((0, 0, 2048, OLD)); A = Image.new('RGB', (2048, NEW), (90, 90, 90)); A.paste(src, (0, 0)); at = [0, OLD, 0]; names = {}
    def put(key, b): # over the old board of that name if there is one, else into the new room
        S.R.clear(); b.save('x'); im = S.R['x']
        if key in J: a = J[key]; x, y, w, ht = round(a[0] * 2048), round(a[1] * OLD), round((a[2] - a[0]) * 2048), round((a[3] - a[1]) * OLD); im = im.resize((w, ht), Image.LANCZOS)
        else:
            w, ht = im.size
            if at[0] + w + 2 * P > 2048: at[0] = 0; at[1] += at[2]; at[2] = 0
            x, y = at[0] + P, at[1] + P; at[0] += w + 2 * P; at[2] = max(at[2], ht + 2 * P); assert y + ht + P <= NEW, key
        q = 3 if key in J else P; A.paste(Image.fromarray(np.pad(np.asarray(im), ((q, q), (q, q), (0, 0)), 'edge')), (x - q, y - q)); return [x / 2048, y / OLD, (x + w) / 2048, (y + ht) / OLD]
    for k, l in V.items():
        w, _, _, _, bg0, _ = S.FAS[k]; o = []; sp = SPEC[k]
        for i, e in enumerate(l):
            if e[0][0] == '=': o.append(dict(n=e[0][1:], m=[])); continue
            t, sm, f, c, bg, wall = e; bg = calm(bg); b = S.B(w, .56, bg, 118); shade = '%02x%02x%02x' % S.mix(S.h(bg), (0, 0, 0), .45); b.border(.045, '%02x%02x%02x' % S.mix(S.h(bg), S.h(c), .28), .009); scr = f == 'script'; dark = sum(S.h(c)) < sum(S.h(bg)); shade = None if dark else shade
            if sm: b.text(t, w / 2, .235, .30 if not scr else .34, f, c, w - .7, 0 if scr else .012, shade); b.text(sm, w / 2, .44, .105, 'thin', c, w - .8, .022)
            else: b.text(t, w / 2, .285, .37 if not scr else .42, f, c, w - .6, 0 if scr else .014, shade)
            m = [[J['f_' + k][:4], put('f_%s_%d' % (k, i + 2), b)]]
            if k in HANG and 'h_' + k in J:
                b = S.B(.80, .62, bg, 130); b.border(.03, c, .010); S.pic(b, k, .40, .235, .13, c, bg); b.text(t, .40, .47, .15, f, c, .66); m.append([J['h_' + k][:4], put('h_%s_%d' % (k, i + 2), b)])
            o.append(dict(n=t, m=m, col=[sp['col'], bg], wall=[sp['wall'], wall]))
        names[k] = o
    A.save(S.OUT + 'signs.png'); json.dump(names, open(S.OUT + 'names.json', 'w')); print('foot used to', at[1] + at[2], 'of', NEW, sum(map(len, names.values())), 'names'); A.crop((0, OLD, 2048, at[1] + at[2])).save('/tmp/claude-0/s/214582476751/scratchpad/foot.png')
