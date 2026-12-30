"""Printed labels for things in shops: every product its own design, wrapped round the shape it is really on. All brands ours.
   PYTHONPATH=/home/user/art/pylib /home/user/art/venv/bin/python labels.py [sheet.jpg]  -> assets/street/labels.webp, labels.json (after goods_kit.py)"""
import sys, os, json, math, numpy as np
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H); sys.path.insert(0, H + '/..')
import goods_kit as GK, skia, slots as S
from slots import sv, E, B, P, star, col, dk, lt, INK
os.chdir(H + '/../../..'); S.FONT = {n: S.woff(n) for n in ('anton', 'barlow_xb', 'marker', 'barlow')}
from parts import Mesh
W = 'ffffff'; N = '14203a'; FS = 'FRESH & SAVE'
# how it sits: ('c', y0, y1[, x, z, r]) round the middle, twice; ('p', wide, high) on the biggest flat face; ('t', ...) the biggest one looking up; ('r', x half, y0, y1) laid on a soft front
D = dict(
 beans=(('c', .08, .92), 'classic', "NAN BIDDLE'S", 'BAKED BEANS', 'IN A TOMATO SAUCE', '1f8a94', 'ffd23c', 'beans_'), tomtin=(('c', .08, .92), 'heritage', 'PARGETER & SONS', 'CHOPPED TOMATOES', '400g', 'c8342c', '2f7a3c', 'tomato'),
 soup=(('c', .08, .92), 'burst', 'OLD HARRY', 'TOMATO SOUP', 'JUST LIKE IT USED TO BE', 'b8202c', 'fff0c8', 'tomato'), tuna=(('c', .12, .88), 'modern', 'TIDEWELL', 'TUNA', 'IN BRINE', '1f5f9a', 'ffd23c', 'cod'),
 rice=(('r', .82, .12, .86), 'modern', 'LONGSHORE', 'RICE', 'LONG GRAIN', '2f5fa8', 'ffffff', 'ricebowl'), crisps=(('r', .84, .10, .88), 'burst', 'BRINEY', 'CHEESE & ONION', 'HAND-COOKED, ALLEGEDLY', '2f9a5a', 'ffe04a', 'crisp'), crispsv=(('r', .84, .10, .88), 'burst', 'BRINEY', 'SALT & VINEGAR', 'HAND-COOKED, ALLEGEDLY', '2f78c8', 'ffffff', 'crisp'),
 nuts=(('r', .84, .12, .86), 'heritage', 'THE SNUG', 'DRY ROASTED', 'PEANUTS', 'a8541c', '6a2a10', 'nut'), peasf=(('r', .84, .12, .86), 'burst', 'NIPPERS', 'GARDEN PEAS', 'FROZEN BY TEATIME', '3f9a3a', 'f4ffb0', 'peas'),
 flour=(('p', .94, .80), 'heritage', "MILLER'S BRIDGE", 'PLAIN FLOUR', '1kg', '2f6f9a', '2f6f9a', 'wheat'), sugar=(('p', .94, .80), 'modern', 'SWEETWATER', 'SUGAR', 'GRANULATED', 'e0507a', 'ffffff', 'cube'), milk=(('c', .15, .60), 'classic', 'PURBECK DAIRY', 'SEMI', 'SKIMMED, MOSTLY', '2f9a5a', 'ffffff', 'cow'),
 butter=(('t', .96, .92), 'heritage', 'PURBECK DAIRY', 'SALTED BUTTER', '250g', 'd89a1c', '1f5f3a', 'cow'), cheese=(('t', .66, .80), 'classic', 'CHESIL', 'MATURE', 'CHEDDAR', 'c8342c', 'ffe48a', None), cream=(('k', .16, .78), 'modern', 'PURBECK DAIRY', 'CREAM', 'DOUBLE', '3a86c8', 'ffffff', 'cow'),
 stock=(('p', .97, .94), 'classic', 'COPPERPOT', 'STOCK', '8 CUBES', '8a3a1c', 'ffd23c', 'cow'), teabag=(('p', .97, .96), 'heritage', "BOSUN'S", 'PROPER TEA', '40 BAGS', '2f7a4a', 'b8302c', 'teacup'), yeast=(('p', .97, .96), 'value', FS, 'DRIED YEAST', '', '1f4f9c', '1f4f9c', None),
 curryp=(('c', .16, .64), 'burst', 'CURRY MILE', 'BALTI PASTE', 'MEDIUM', 'c8501c', 'ffe04a', 'chilli'), jam=(('c', .16, .64), 'heritage', "MRS TUPP'S", 'STRAWBERRY JAM', 'MOSTLY FRUIT', 'b8243c', 'b8243c', 'strawb'), coffeej=(('c', .16, .64), 'classic', 'NIGHT WATCH', 'INSTANT', 'COFFEE', '2a1c18', 'e0a84a', 'teacup'),
 oil=(('c', .14, .52), 'value', FS, 'COOKING OIL', '1 litre', '1f4f9c', '1f4f9c', None), noodles=(('k', .10, .88), 'burst', 'KO!', 'POT NOODLES', 'CHICKEN, IN SPIRIT', 'd8302c', 'ffe04a', 'noodle'), bread=(('s', .0600, .062, -.004, .160, .066), 'classic', 'PORTLAND BAKES', 'WHITE', 'MEDIUM SLICED', 'e08a1c', 'ffffff', 'toast'),
 mince=(('q', .040, 0.05, -.022, .092, .062), 'value', FS, 'BEEF MINCE', '500g', 'c8242c', 'c8242c', None), chicken=(('q', .040, 0.056, -.022, .092, .062), 'value', FS, 'CHICKEN', '2 breasts', 'c8821c', 'c8821c', None), steak=(('q', .040, 0.05, -.022, .092, .062), 'classic', 'BLACKDOWN FARM', 'RUMP', 'STEAK', '20242e', 'ffd23c', None), bacon=(('q', .040, 0.048, -.022, .092, .062), 'classic', 'SMOKEHOUSE NO. 9', 'SMOKED', 'BACK BACON', '2f6a4a', 'ffffff', None), sausages=(('q', .040, 0.054, -.022, .092, .062), 'burst', "PARSLOE'S", 'BANGERS', '8 PORK', 'e07a1c', 'ffffff', 'sausage'), fish=(('q', .040, 0.044, -.022, .092, .062), 'modern', 'TIDEWELL', 'WHITE FISH', '2 FILLETS', '2f7ab8', 'ffffff', None),
 pizzabox=(('t', .97, .97), 'burst', 'BIG VINNIE', 'PEPPERONI', 'STONE BAKED. WHICH STONE, WE DON\'T SAY', 'c8302c', 'fff0b0', 'pizza_'), spag=(('c1', .3, .7), 'modern', 'NONNA PIA', 'SPAGHETTI', '', '2f5fa8', 'ffffff', None),
 energy=(('c', .08, .88), 'can', 'VOLTAGE', 'VOLTAGE', 'SLEEP IS FOR LATER', '10141e', '3fe0f0', 'bolt'), pop=(('c', .08, .88), 'can', 'SQUIFF', 'SQUIFF', 'FIZZY ORANGE', 'ff8a1c', 'ffffff', 'orange'), cola=(('c', .08, .88), 'can', 'KOBO', 'KOBO COLA', 'THE OTHER ONE', '8a1420', 'ffffff', 'star'), cherry=(('c', .08, .88), 'can', 'KOBO', 'CHERRY', 'KOBO COLA', 'c02058', 'ffffff', 'cherry'), sp_cola=(('c', .14, .50), 'classic', 'KOBO', 'COLA', '', '8a1420', 'ffffff', None),
 gbeer=(('c', .14, .52), 'heritage', 'LANTERN HILL', 'GINGER BEER', 'FIERY', 'c8701c', '7a2a10', 'chilli'), wine=(('c', .14, .50), 'heritage', 'CHÂTEAU SWANNERY', 'RED', '13.5%', '7a1c30', '7a1c30', 'grape'), sp_red=(('c', .14, .50), 'heritage', 'CHÂTEAU SWANNERY', 'MERLOT', '13.5%', '7a1c30', '7a1c30', 'grape'), sp_white=(('c', .14, .50), 'heritage', 'NOTHE POINT', 'DRY WHITE', '12%', '6a8a3a', '3f5a20', 'grape'),
 whisky=(('c', .14, .50), 'heritage', 'THE LONG BARROW', 'BLENDED WHISKY', '40%', 'a8681c', '4a2410', 'stag'), sp_malt=(('c', .14, .50), 'heritage', 'THE LONG BARROW', 'SINGLE MALT', 'AGED 12 YEARS', '8a5a1c', '4a2410', 'stag'), sp_rum=(('c', .14, .50), 'classic', 'DEAD RECKONING', 'DARK RUM', '40%', '3a1c14', 'ffc04a', 'skull_'), sp_gin=(('c', .14, .50), 'modern', 'JURASSIC', 'GIN', 'SEAWEED & LEMON', '1f7a78', 'ffffff', 'lemon'), sp_vod=(('c', .14, .50), 'modern', 'NORTH QUAY', 'VODKA', 'FILTERED TWICE', '2f4f8a', 'ffffff', 'star'), sp_free=(('c', .14, .50), 'modern', 'DRY DOCK', '0.0%', 'ALL THE TASTE', '3a9ac8', 'ffffff', None),
 cans4=(('4', .10, .86), 'can', 'BREAKWATER', 'LAGER', '4 x 440ml', '1f4f9c', 'ffd23c', 'boat'), clay=(('t', .74, .74), 'round', 'MAYBE', 'MATT CLAY', 'STRONG HOLD', '1c2434', 'e8a85a', None), wax=(('t', .80, .80), 'round', 'SWELL', 'BOARD WAX', 'COLD WATER', '2f8ac8', 'ffffff', None), polish=(('q', 0, .0292, 0, .064, .064), 'round', 'DRILL HALL', 'BLACK', 'BOOT POLISH', 'a81c24', 'ffe48a', None),
 pills=(('p', .97, .92), 'pharm', 'NUMBWELL', 'PAINKILLERS', '16 TABLETS', '2f78c8', '2f78c8', None), plasters=(('p', .97, .92), 'pharm', 'PATCHUP', 'PLASTERS', '40 ASSORTED', 'd8342c', 'd8342c', None), bandage=(('p', .97, .92), 'pharm', 'PATCHUP', 'BANDAGE', 'ELASTIC', '2f9a6a', '2f9a6a', None), vitamins=(('c', .16, .62, 0, 0, .0302), 'burst', 'TIPTOP', 'MULTI-VITS', '60 CHEWS', 'f08a1c', 'ffffff', 'orange'), sleept=(('p', .97, .92), 'modern', 'NODWELL', 'SLEEP', 'HERBAL', '2a3a7a', 'e8e0ff', 'moon_'), herbal=(('p', .97, .92), 'heritage', 'HEDGEROW', 'CALM', '30 CAPSULES', '4a8a4a', '2f6a3a', 'leaf_'),
 jigsaw=(('p', .97, .95), 'scene', 'RAINY DAY', '1000 PIECES', 'WEYMOUTH HARBOUR', '2f8ac8', 'ffffff', 'boat'), robotb=(('p', .97, .95), 'burst', 'TICK TOCK TOYS', 'TIN ROBOT', 'HE WALKS! SPARKS!', 'd8302c', 'ffe04a', 'robot_'), treats=(('r', .80, .14, .84, .065), 'burst', 'GOOD BOY', 'DOG TREATS', 'WHO\'S A GOOD BOY?', 'e09a1c', 'ffffff', 'dog'), seed=(('p', .94, .80), 'heritage', 'DAWN CHORUS', 'BIRD SEED', 'NOT FOR GULLS', '5a8a3a', '3f6a24', 'gullboss'),
 aniseed=(('c', .16, .64), 'classic', "GRIGG'S", 'ANISEED BALLS', 'A QUARTER', '7a1c3a', 'ffe48a', None), choc=(('t', .94, .90), 'classic', 'DUSKY', 'MILK CHOCOLATE', '', '5a2a8a', 'ffd23c', None), paintt=(('c', .22, .72), 'modern', 'HARBOURMASTER', 'HARBOUR BLUE', 'EXTERIOR GLOSS', '2f78a8', 'ffffff', 'boat'), tub2=(('t', .92, .86), 'burst', "MARGE'S", 'SEA-SALT CARAMEL', 'ICE CREAM', 'd8802c', 'ffffff', 'cone'),
 paper=(('t', .97, .96), 'news', 'WEYMOUTH ECHO', 'GULL STEALS PASTY, SHOWS NO REMORSE', '', 'f4f0e4', '14161e', 'gullboss'), magazine=(('t', .97, .97), 'mag', 'TIDE', 'WHO WORE IT WETTER?', '', 'e84a8a', 'ffffff', 'marge'), tide=(('p', .97, .97), 'book', 'HARBOUR OFFICE', 'TIDE TABLES', 'WEYMOUTH & PORTLAND', '1f6a9a', 'ffffff', 'boat'),
 book1=(('p', .96, .97), 'book', 'H. PEMBROKE', 'THE LAW AND YOU', 'WHAT THEY CAN AND CAN\'T DO', '2a3a6a', 'ffd23c', 'lawstar'), book2=(('p', .96, .97), 'book', 'ADA QUILL', 'CODING FOR THE CURIOUS', '', '1c7a6a', 'd0ffe0', 'px_rat'), book3=(('p', .96, .97), 'book', 'R. LEDGERWOOD', 'BOOKS THAT BALANCE', 'ACCOUNTS WITHOUT TEARS', '7a5a1c', 'fff0c0', 'moneybag'), book4=(('p', .96, .97), 'book', 'DR S. MARLOW', 'FIRST AID AT SEA', '', 'c8302c', 'ffffff', 'ring'),
 book5=(('p', .96, .97), 'book', 'DEREK SPANNER', 'FIX IT YOURSELF', 'BEFORE YOU MAKE IT WORSE', 'e0a01c', '2a1c10', 'boot'), book6=(('p', .96, .97), 'book', 'JOY ACHEBE', 'HOW TO LISTEN', '', '6a4a9a', 'ffe8ff', 'moggy'), book7=(('p', .96, .97), 'book', 'CLAIRE VOSS', 'THE DROWNED LIST', 'A DI HOLLIS MYSTERY', '141c2a', 'e8f4ff', 'moon_'), book8=(('p', .96, .97), 'book', 'NICK FALLOW', 'NO GOOD DEED', '', '1a1418', 'ff4a4a', 'dart'),
 cookbook1=(('p', .96, .97), 'book', 'TESS OKORO', 'ONE PAN, SIX SUPPERS', '', 'e0603c', 'ffffff', 'friedegg'), cookbook2=(('p', .96, .97), 'book', 'M. HARGREAVE', 'THE SUNDAY TABLE', '', '6a2a2c', 'ffe8b0', 'pie'), cookbook3=(('p', .96, .97), 'book', 'OLLIE CRUMB', 'RISE', 'BREAD, CAKES, SCONES', 'd8a04a', '3a1c10', 'toast'), cookbook4=(('p', .96, .97), 'book', 'PRIYA NAIR', 'CURRY NIGHTS', '', 'c8501c', 'ffe48a', 'chilli'), cookbook5=(('p', .96, .97), 'book', 'FERN WILDE', 'MORE GREENS', '', '3f8a4a', 'f4ffd0', 'mushroom'), cookbook6=(('p', .96, .97), 'book', 'NONNA PIA', 'PASTA, PROPERLY', 'SIX SAUCES, NO JARS', '2f6a3a', 'ffffff', 'tomato'))
K = S.K
def pic(f): K[f.__name__] = f; return f
@pic
def beans_(c): [c.b(E(x, y, 13, 9, a), 'ff9a4a', 'c8501c', w=2.6, sh=(2, 3)) or c.gloss(x - 4, y - 3, 3, 1.6, a) for x, y, a in ((28, 34, -20), (56, 26, 15), (76, 46, 40), (44, 52, -5), (22, 62, 25), (64, 70, -15), (40, 78, 10))]
@pic
def ricebowl(c): c.b(E(50, 46, 40, 24), 'ffffff', 'dfe4ee', w=3); [c.f(E(20 + (i * 37) % 62, 30 + (i * 23) % 22, 4, 1.8, i * 40), 'c8d0e0') for i in range(16)]; c.b(sv('M 8 48 L 92 48 Q 86 86 62 90 L 38 90 Q 14 86 8 48 Z'), '3f8fd8', '1c4a8c')
@pic
def crisp(c): [c.b(S.rot(sv('M 12 50 Q 20 22 52 20 Q 86 22 90 50 Q 82 74 50 76 Q 20 74 12 50 Z'), a, 50, 50) if 0 else S.mv(S.rot(sv('M 12 50 Q 20 22 52 20 Q 86 22 90 50 Q 82 74 50 76 Q 20 74 12 50 Z'), a, 50, 50), x, y, .62), 'ffd86a', 'e09a24', sh=(3, 4)) for a, x, y in ((-24, -4, 0), (30, 40, 6), (8, 16, 38))]
@pic
def nut(c): [c.b(S.mv(S.rot(sv('M 50 8 Q 70 10 66 34 Q 62 46 70 60 Q 76 88 50 92 Q 24 88 30 60 Q 38 46 34 34 Q 30 10 50 8 Z'), a, 50, 50), x, y, .72), 'e0a860', '9a5a24') for a, x, y in ((28, -4, 4), (-30, 32, 18))]
@pic
def peas(c): c.b(sv('M 4 40 Q 30 86 96 60 Q 66 100 28 82 Q 6 68 4 40 Z'), '6ac04a', '2f7a2c'); [c.b(E(x, y, 14), '9ae06a', '4a9a34', w=2.8) or c.gloss(x - 5, y - 5, 4, 2.4, -30) for x, y in ((24, 50), (47, 60), (71, 58))]
@pic
def wheat(c): c.l(sv('M 50 96 Q 48 60 52 14'), INK, 7); c.l(sv('M 50 96 Q 48 60 52 14'), 'c8963a', 3.4); [c.b(E(50 + s * 14, 20 + i * 14, 6, 12, s * 34), 'f0c45a', 'c08a24', w=2.4, sh=None) for i in range(4) for s in (-1, 1)]; c.b(E(52, 12, 6, 11), 'f0c45a', 'c08a24', w=2.4, sh=None)
@pic
def cube(c): [(c.b(P((x, y), (x + 20, y - 10), (x + 40, y), (x + 20, y + 10)), 'ffffff', w=2.6, sh=None), c.b(P((x, y), (x + 20, y + 10), (x + 20, y + 34), (x, y + 24)), 'e8ecf6', 'c8d0e4', w=2.6, sh=None), c.b(P((x + 20, y + 10), (x + 40, y), (x + 40, y + 24), (x + 20, y + 34)), 'c4cce0', 'a4b0cc', w=2.6, sh=None)) for x, y in ((8, 56), (52, 56), (30, 24))]
@pic
def cow(c): [c.b(E(50 + s * 38, 34, 14, 8, s * -20), 'ffffff', 'c8d0de', w=2.8) for s in (-1, 1)]; [c.b(P((50 + s * 20, 22), (50 + s * 30, 4), (50 + s * 32, 24)), 'f0dcb0', w=2.6) for s in (-1, 1)]; c.b(sv('M 24 30 Q 50 10 76 30 Q 78 60 68 80 Q 50 94 32 80 Q 22 60 24 30 Z'), 'ffffff', 'd0d8e6'); c.f(sv('M 24 30 Q 36 18 46 20 Q 48 44 34 52 Q 24 50 24 30 Z'), '2a2c3a'); c.b(E(50, 78, 21, 13), 'ffb8b0', 'e08a88', w=2.8); [c.f(E(50 + s * 8, 78, 2.6, 3.6), '8a3a48') for s in (-1, 1)]; [c.f(E(50 + s * 13, 46, 3.6, 4.6), INK if s > 0 else 'ffffff') for s in (-1, 1)]
@pic
def chilli(c): c.b(sv('M 26 26 Q 42 14 54 28 Q 86 46 92 92 Q 60 88 36 60 Q 22 44 26 26 Z'), 'ff4a30', 'a81418'); c.b(sv('M 20 30 Q 30 12 52 24 Q 44 34 34 34 Z'), '5ab04a', '2a6a30', w=2.8); c.l(sv('M 28 22 Q 22 12 26 4'), INK, 8); c.l(sv('M 28 22 Q 22 12 26 4'), '4a9a40', 4); c.gloss(50, 44, 4, 12, -46)
@pic
def strawb(c): c.b(sv('M 50 94 Q 12 66 14 36 Q 22 22 50 26 Q 78 22 86 36 Q 88 66 50 94 Z'), 'ff4458', 'b01430'); [c.f(E(x, y, 1.9, 3), 'ffe48a') for x, y in ((32, 44), (50, 40), (68, 44), (40, 58), (60, 58), (50, 72), (28, 56), (72, 56))]; [c.b(S.rot(sv('M 50 28 Q 42 12 50 4 Q 58 12 50 28 Z'), a, 50, 28), '5ab04a', '2a7a34', w=2.2, sh=None) for a in (-90, -45, 45, 90, 0)]
@pic
def noodle(c): [c.l(sv('M %d 14 Q %d 40 %d 60 Q %d 78 %d 92' % (x, x + 14, x - 4, x + 12, x + 2)), INK, 9) for x in (26, 42, 58, 72)]; [c.l(sv('M %d 14 Q %d 40 %d 60 Q %d 78 %d 92' % (x, x + 14, x - 4, x + 12, x + 2)), 'ffe08a', 5) for x in (26, 42, 58, 72)]; [c.l(P((8, y), (92, y - 14)), INK, 8) or c.l(P((8, y), (92, y - 14)), 'c8743a', 4.4) for y in (28, 42)]
@pic
def pizza_(c): c.b(E(50, 50, 46), 'e8b050', 'b0702a'); c.b(E(50, 50, 38), 'ffd868', 'f0a838', w=0, sh=None); [c.b(E(x, y, 8.4), 'd8402c', '9a1c18', w=2, sh=(2, 2)) for x, y in ((38, 32), (64, 34), (72, 58), (50, 54), (30, 58), (52, 76))]
@pic
def bolt(c): c.b(P((60, 2), (18, 56), (44, 56), (34, 98), (84, 38), (56, 38)), '6af0ff', '1c9ac8')
@pic
def stag(c): [c.l(sv(q), INK, 7) or c.l(sv(q), 'c8a060', 3.2) for q in ('M 42 50 Q 26 40 24 10', 'M 27 30 Q 14 28 10 14', 'M 58 50 Q 74 40 76 10', 'M 73 30 Q 86 28 90 14')]; c.b(sv('M 36 46 Q 50 38 64 46 L 60 74 Q 50 96 40 74 Z'), 'a8683a', '5a2c18'); c.f(E(50, 85, 5, 3.6), INK); [c.f(E(50 + s * 7, 60, 2.2, 3), INK) for s in (-1, 1)]; [c.b(E(50 + s * 22, 50, 10, 5, s * 14), 'a8683a', '6a3a20', w=2.4, sh=None) for s in (-1, 1)]
@pic
def skull_(c): c.b(sv('M 50 8 Q 90 8 88 48 Q 86 62 72 68 L 70 88 L 30 88 L 28 68 Q 14 62 12 48 Q 10 8 50 8 Z'), 'fff8ea', 'c8bca4'); [c.f(E(50 + s * 17, 46, 11, 12), INK) for s in (-1, 1)]; c.f(P((50, 58), (44, 68), (56, 68)), INK); [c.l(P((x, 76), (x, 88)), INK, 3) for x in (40, 50, 60)]
@pic
def moon_(c): c.b(S.cut(E(48, 50, 42), E(66, 40, 36)), 'fff0b0', 'e0b04a'); [c.f(star(x, y, r, 4, .3), 'ffffff') for x, y, r in ((72, 30, 9), (84, 56, 6), (62, 58, 5))]
@pic
def leaf_(c): c.b(sv('M 14 86 Q 4 30 50 16 Q 78 8 92 10 Q 96 70 56 84 Q 34 92 14 86 Z'), '6ac05a', '2f7a3c'); c.l(sv('M 14 86 Q 40 50 80 24'), '1c5a2c', 3)
@pic
def robot_(c): c.b(B(26, 44, 48, 40, 5), 'aab8cc', '5a6a88'); c.b(B(30, 10, 40, 32, 5), 'c8d4e4', '7a8aa8'); [c.b(E(50 + s * 10, 26, 6.4), 'ffe04a', 'f0901a', w=2.4, sh=None) for s in (-1, 1)]; c.b(B(38, 52, 24, 16, 2), 'ff5a4a', 'b01c28', w=2.4, sh=None); [c.b(B(50 + s * 32 - 6, 46, 12, 32, 5), '8a9ab4', '4a5a78', w=2.8) for s in (-1, 1)]; [c.b(B(50 + s * 13 - 7, 84, 14, 14, 3), '8a9ab4', '4a5a78', w=2.8) for s in (-1, 1)]; c.l(P((50, 10), (50, 2)), INK, 5)
class L(S.C): # one label: a hundred high, as wide as it is
    def t(s, tx, *a, **k): # the slot pictures' WILD tags stay off the shelves
        if tx != 'WILD': S.C.t(s, tx, *a, **k)
    def __init__(s, w, h): s.S = skia.Surface(w, h); s.c = s.S.getCanvas(); s.c.scale(h / 100, h / 100); s.w = 100. * w / h
    def wide(s, tx, z, f): return skia.Font(S.FONT[f], z).measureText(tx)
    def tx(s, tx, x, y, z, c, f='anton', most=1e9, ink=None, iw=0):
        w = s.wide(tx, z, f); z = z * min(1, most / max(w, 1e-6)); ft = skia.Font(S.FONT[f], z); b = ft.measureText(tx); p = skia.Path()
        for g, px in zip(ft.textToGlyphs(tx), ft.getXPos(ft.textToGlyphs(tx), x - b / 2)): q = ft.getPath(g); q and p.addPath(S.mv(q, px, y))
        ink and s.f(p, ink, 1, iw * 2); s.f(p, c); return z
    def block(s, tx, x, y0, y1, most, c, f='anton', ink=None, iw=0): # as big as it goes, on as many lines as suits
        ws = tx.split(); best = None
        for n in range(1, min(4, len(ws)) + 1):
            ls = [[]]; tot = s.wide(tx, 10, f) / n
            for w in ws:
                if ls[-1] and s.wide(' '.join(ls[-1] + [w]), 10, f) > tot * 1.18 and len(ls) < n: ls.append([])
                ls[-1].append(w)
            ls = [' '.join(q) for q in ls]; z = min(most * 40 / max(s.wide(q, 40, f) for q in ls), (y1 - y0) / len(ls) / 1.02)
            if best is None or z > best[0] * 1.04: best = (z, ls)
        z, ls = best; h = z * 1.02; y = (y0 + y1) / 2 - h * len(ls) / 2 + z * .89
        for q in ls: s.tx(q, x, y, z, c, f, 1e9, ink, iw); y += h
    def sy(s, k, x, y, z, a=0): s.c.save(); s.c.translate(x, y); s.c.rotate(a); s.c.scale(z / 100, z / 100); s.c.translate(-50, -50); K[k](s); s.c.restore()
    def rays(s, x, y, c, a, n=14): [s.f(P((x, y), (x + 400 * math.cos(t), y + 400 * math.sin(t)), (x + 400 * math.cos(t + math.pi / n), y + 400 * math.sin(t + math.pi / n))), c, a) for t in (i * 2 * math.pi / n for i in range(n))]
def full(d, a, b): d.g(B(-1, -1, d.w + 2, 102), a, b)
def value(d, br, nm, sb, a, b, k): full(d, 'ffffff', 'f0f2f4'); [d.f(B(0, y, d.w, h), a) for y, h in ((0, 9), (12, 3.4), (17.5, 1.6), (91, 9))]; d.tx(br, d.w / 2, 30, 9, a, 'barlow_xb', d.w * .86); d.block(nm, d.w / 2, 33, 76 if sb else 84, d.w * .88, N, 'barlow_xb'); sb and d.tx(sb, d.w / 2, 87, 9, a, 'barlow_xb', d.w * .8); d.f(B(d.w * .05, 93.5, d.w * .2, 5), 'ffffff')
def classic(d, br, nm, sb, a, b, k):
    full(d, lt(a, .10), dk(a, .30)); tall = d.w < 105; [d.f(B(0, y, d.w, 2.6), b) for y in (5, 92.4)]; d.tx(br, d.w / 2, 21, 12, b, 'barlow_xb', d.w * .88)
    y1 = (62 if k and tall else 76 if sb else 86); x = d.w / 2 if tall or not k else d.w * .62; m = d.w * .88 if tall or not k else d.w * .66
    if k: d.sy(k, d.w / 2, 77, 34) if tall else d.sy(k, d.w * .17, 56, min(52, d.w * .30), -6)
    d.block(nm, x, 25, y1 - (0 if not (tall and k and sb) else 6), m, W, 'anton', dk(a, .55), 2.2)
    sb and d.tx(sb, x, (y1 + 4 if tall and k else 87), 8.6, b, 'barlow_xb', m)
def heritage(d, br, nm, sb, a, b, k):
    full(d, 'fbf4e0', 'efe2c4'); w = d.w; d.f(B(3, 3, w - 6, 94, 3), a, 1, 2.4); d.f(B(6, 6, w - 12, 88, 2), a, 1, .8); d.tx(br, w / 2, 20, 10.5, a, 'barlow_xb', w * .78); d.f(B(w * .2, 23.5, w * .6, 1), a); big = w > 125
    if k: d.sy(k, w * (.17 if big else .5), 56 if big else 42, 36 if not big else 42)
    d.block(nm, w * (.61 if big and k else .5), 27 if big or not k else 60, 80 if sb else 90, w * (.60 if big and k else .80), b, 'anton'); sb and d.tx(sb, w * (.61 if big and k else .5), 91, 8, a, 'barlow_xb', w * .7)
def modern(d, br, nm, sb, a, b, k):
    full(d, a, a); w = d.w; tall = w < 105; wide = w > 170; d.g(P((0, 66 if not wide else 101), (w * (0 if not wide else .5), 66 if not wide else 101), (w, 48 if not wide else -1), (w, 101), (0, 101)), lt(a, .84), lt(a, .60))
    if wide: k and d.sy(k, w * .84, 54, 74, -8); d.tx(br, w * .33, 20, 12, lt(a, .75), 'barlow_xb', w * .5); d.block(nm, w * .33, 24, 76, w * .54, b, 'anton'); sb and d.tx(sb, w * .27, 91, 11, lt(a, .8), 'barlow_xb', w * .4); return
    if k: d.sy(k, w * (.72 if not tall else .5), 73, min(44, w * .5), -8)
    d.block(nm, w / 2, 16, 48, w * .88, b, 'anton'); d.tx(br, w * .5, 13, 9, lt(a, .75), 'barlow_xb', w * .86); sb and d.tx(sb, w * (.5 if tall else .27), 97 if tall and k else 84, 8, dk(a, .4), 'barlow_xb', w * (.86 if tall else .42))
def burst(d, br, nm, sb, a, b, k):
    w = d.w; full(d, lt(a, .15), dk(a, .25)); d.rays(w / 2, 62, lt(a, .55), .45); k and d.f(E(w / 2, 66, min(w * .44, 36), min(w * .44, 31)), lt(b, .5), .9); k and d.sy(k, w / 2, 67, min(w * .80, 58), -5)
    d.tx(br, w / 2, 13, 11, b, 'barlow_xb', w * .84, dk(a, .5), 1.4); d.block(nm, w / 2, 15, 40 if k else 74, w * .90, W, 'anton', dk(a, .55), 2.4)
    if sb: d.f(B(0, 88, w, 12), dk(a, .5)); d.tx(sb, w / 2, 97, 8, b, 'barlow_xb', w * .92)
def can(d, br, nm, sb, a, b, k): # reads up the side, the way cans do
    w = d.w; full(d, lt(a, .12), dk(a, .22)); d.g(P((0, 100), (w * .55, 0), (w * .85, 0), (w * .30, 100)), lt(a, .42), a); d.sy(k, w * .24, 24, 36); d.c.save(); d.c.translate(w * .70, 50); d.c.rotate(-90); L.block(d, nm, 0, -w * .24, w * .24, 88, b, 'anton', dk(a, .6), 2.4); d.c.restore(); d.tx(sb, w * .23, 92, 6.4, W, 'barlow_xb', w * .40); [d.f(E(8 + (i * 31) % (w * .4), 46 + (i * 17) % 38, .9 + i % 3 * .5), W, .5) for i in range(12)]
def roundl(d, br, nm, sb, a, b, k): w = d.w; d.c.save(); d.c.clipPath(E(w / 2, 50, 50), True); full(d, lt(a, .1), dk(a, .2)); d.f(E(w / 2, 50, 45), b, 1, 2.4); d.f(E(w / 2, 50, 41), b, 1, .8); d.tx(br, w / 2, 30, 12, b, 'barlow_xb', 52); d.block(nm, w / 2, 34, 68, 72, W); d.tx(sb, w / 2, 80, 8.4, b, 'barlow_xb', 50); d.c.restore()
def pharm(d, br, nm, sb, a, b, k): w = d.w; full(d, 'ffffff', 'eef2f6'); d.f(B(0, 0, w * .26, 100), a); x = w * .13; z = min(w * .08, 22); d.f(B(x - z, 50 - z * .34, z * 2, z * .68, 2), W); d.f(B(x - z * .34, 50 - z, z * .68, z * 2, 2), W); d.tx(br, w * .62, 26, 15, a, 'barlow_xb', w * .66); d.block(nm, w * .62, 30, 72, w * .68, N, 'barlow_xb'); d.f(B(w * .30, 77, w * .66, 2), a); d.tx(sb, w * .62, 94, 12, a, 'barlow_xb', w * .62)
def scene(d, br, nm, sb, a, b, k):
    w = d.w; full(d, '8ad0f4', 'e4f4e0'); [d.b(B(w * i / 9 - 1, 34 + (i * 7) % 9, w / 9 + 1.5, 40), c, w=1.2, sh=None) or d.b(P((w * i / 9 - 2, 35 + (i * 7) % 9), (w * (i + .5) / 9, 26 + (i * 7) % 9), (w * (i + 1) / 9 + 1, 35 + (i * 7) % 9)), '8a5a5a', w=1.2, sh=None) or [d.f(B(w * i / 9 + 2 + q * 5, 42 + (i * 7) % 9 + r * 11, 3, 5), '3a5a80') for q in (0, 1) for r in (0, 1)] for i, c in enumerate(['ffd0a0', 'f4a0a0', 'fff0c0', 'a0d0e0', 'ffc0c8', 'e8e0b0', 'b0e0c0', 'ffd8b0', 'c8c0f0'])]
    d.g(B(-1, 68, w + 2, 34), '3a9ac8', '1c5a8c'); [d.sy(k, x, 70, z) for x, z in ((w * .25, 34), (w * .72, 42))]; [d.l(P((w * .1 + (i * 29) % (w * .8), 74 + i * 2.2), (w * .1 + (i * 29) % (w * .8) + 9, 74 + i * 2.2)), W, .9, .7) for i in range(9)]; [d.l(sv('M %f 0 Q %f 50 %f 100' % (x, x + (7 if i % 2 else -7), x)), INK, .5, .30) for i, x in enumerate(np.arange(1, 9) * w / 9)]; [d.l(P((0, y), (w, y)), INK, .5, .22) for y in range(14, 100, 14)]
    d.f(B(0, 0, w, 20), a); d.tx(nm, w * .30, 16, 17, W, 'anton', w * .5); d.tx(br, w * .78, 14, 10, 'ffe04a', 'barlow_xb', w * .36); d.f(B(0, 91, w, 9), 'ffffff'); d.tx(sb, w / 2, 98.4, 8, N, 'barlow_xb', w * .8)
def news(d, br, nm, sb, a, b, k):
    w = d.w; full(d, 'faf6ea', 'ece6d4'); d.tx(br, w / 2, 18, 17, b, 'anton', w * .9); d.f(B(3, 20, w - 6, .9), b); d.tx('MORNING EDITION            £1.20            SEA FOG LATER', w / 2, 25.4, 4, b, 'barlow_xb', w * .9); d.f(B(3, 27, w - 6, .9), b); d.block(nm, w * .32, 29, 66, w * .56, b, 'anton'); d.g(B(w * .63, 31, w * .33, 38), '8ad0f4', '3a7aa8'); d.sy(k, w * .795, 51, 34); [d.f(B(w * .04 + c * w * .235, 70 + r * 3.6, w * .21 * (1 if r % 5 < 4 else .6), 1.5), '4a4c56', .75) for c in range(4) for r in range(7)]; d.f(B(3, 96, w - 6, 2.2), 'b8302c')
def mag(d, br, nm, sb, a, b, k): w = d.w; full(d, 'ff9ac0', 'e0408a'); d.rays(w / 2, 60, 'ffffff', .22); d.tx(br, w / 2, 31, 30, W, 'anton', w * .8, 'a01858', 1.4); d.sy(k, w / 2, 56, 50); d.f(B(0, 74, w, 13), 'ffe04a'); d.block(nm, w / 2, 75, 86, w * .92, '2a1030'); d.tx('CRAB OR CRAP? TAKE OUR QUIZ', w / 2, 95, 7, W, 'barlow_xb', w * .9)
def book(d, br, nm, sb, a, b, k): w = d.w; full(d, lt(a, .12), dk(a, .30)); d.f(B(3, 3, w - 6, 94, 2), b, .55, .9); k and d.f(E(w / 2, 66, 24), lt(a, .3), .55); k and d.sy(k, w / 2, 66, 42, -4); d.block(nm, w / 2, 7, 41, w * .84, b, 'anton'); d.tx(br, w / 2, 94, 7.4, b, 'barlow_xb', w * .8)
ST = dict(value=value, classic=classic, heritage=heritage, modern=modern, burst=burst, can=can, round=roundl, pharm=pharm, scene=scene, news=news, mag=mag, book=book)
# ---------------------------------------------------------------- where it goes on
def flat(V, F, top): # the biggest flat face looking this way: its corner, across, down, outwards
    a, b, c = V[F[:, 0]], V[F[:, 1]], V[F[:, 2]]; n = np.cross(c - a, b - a); ar = np.linalg.norm(n, axis=1); n = n / np.maximum(ar, 1e-12)[:, None]; up = n[:, 1]; ok = (up > .55) if top else (np.abs(up) < .9) & (n[:, 2] < -.25); best = None
    q = np.round(np.c_[n * 14, (n * a).sum(1)[:, None] * 160]).astype(int); q[~ok] = 9999
    for g in np.unique(q[ok], axis=0): s = ar[(q == g).all(1)].sum(); best = (s, g) if best is None or s > best[0] else best
    m = (q == best[1]).all(1); nn = (n[m] * ar[m][:, None]).sum(0); nn /= np.linalg.norm(nn); u = np.array([0, 0, 1.]) if nn[1] > .9 else np.array([0, 1., 0]); v = u - nn * (u @ nn); v /= np.linalg.norm(v); r = np.cross(-nn, v)
    pts = V[F[m]].reshape(-1, 3)
    if nn[1] > .9: # lying down, perhaps at an angle: turn with it
        e = max(range(-45, 45, 3), key=lambda t: -np.ptp(pts @ (r * math.cos(math.radians(t)) + v * math.sin(math.radians(t)))) * np.ptp(pts @ (v * math.cos(math.radians(t)) - r * math.sin(math.radians(t))))); e = math.radians(e); r, v = r * math.cos(e) + v * math.sin(e), v * math.cos(e) - r * math.sin(e)
    x, y, z = pts @ r, pts @ v, (V[F[m]].reshape(-1, 3) @ nn).max(); return nn, r, v, (x.min() + x.max()) / 2, (y.min() + y.max()) / 2, np.ptp(x), np.ptp(y), z
def rays_(V, F, xs, ys): # how far back the front of it is, at every point
    A, B_, C = V[F[:, 0]], V[F[:, 1]], V[F[:, 2]]; o = np.full((len(ys), len(xs)), np.nan)
    for j, y in enumerate(ys):
        for i, x in enumerate(xs):
            d = (B_[:, 1] - C[:, 1]) * (A[:, 0] - C[:, 0]) + (C[:, 0] - B_[:, 0]) * (A[:, 1] - C[:, 1]); d = np.where(abs(d) < 1e-14, 1e9, d); a = ((B_[:, 1] - C[:, 1]) * (x - C[:, 0]) + (C[:, 0] - B_[:, 0]) * (y - C[:, 1])) / d; b = ((C[:, 1] - A[:, 1]) * (x - C[:, 0]) + (A[:, 0] - C[:, 0]) * (y - C[:, 1])) / d; c = 1 - a - b; k = (a >= -1e-6) & (b >= -1e-6) & (c >= -1e-6)
            if k.any(): o[j, i] = (a * A[:, 2] + b * B_[:, 2] + c * C[:, 2])[k].min()
    return o
def place(n, how): # -> patches [(grid of points rows x cols, normals)], width, height in metres
    m = Mesh(); GK.K[n](m); V, _, _, _, _, F = m.arrays(); V = np.asarray(V); F = np.asarray(F).reshape(-1, 3); lo, hi = V.min(0), V.max(0); k = how[0]; out = []
    if k in 'c4':
        y0, y1 = how[1] * hi[1], how[2] * hi[1]; cs = [how[3:6]] if len(how) > 3 else [(None, None, None)]
        if k == '4': cs = [(sx * .0345, sz * .0345, .0340) for sx in (-1, 1) for sz in (-1,)]
        for x, z, r in cs:
            if r is None: mid = V[(V[:, 1] > y0) & (V[:, 1] < y1) & (abs(V[:, 2]) < 1)]; r = min(-V[:, 2].min(), V[:, 2].max(), hi[0] if n != 'milk' else 9) ; x = z = 0.
            r += .0016
            for s in (0, 1): a = np.linspace(-90, 90, 17) + s * 180; P_ = np.array([[(x - r * math.sin(math.radians(t)), y, z - r * math.cos(math.radians(t))) for t in a] for y in (y1, y0)]); N_ = np.array([[(-math.sin(math.radians(t)), 0, -math.cos(math.radians(t))) for t in a]] * 2); out.append((P_, N_))
        return out, math.pi * r, y1 - y0
    if k == 'c1': # a sleeve round a bundle lying down
        r = (hi[1] - lo[1]) / 2 + .0016; cy = (hi[1] + lo[1]) / 2; z0, z1 = lo[2] + (hi[2] - lo[2]) * how[1], lo[2] + (hi[2] - lo[2]) * how[2]; a = np.linspace(-90, 90, 13); return [(np.array([[(r * -math.cos(math.radians(t)) * 0 - r * math.sin(math.radians(t)), cy + r * math.cos(math.radians(t)), z) for t in a] for z in (z1, z0)]), np.array([[(-math.sin(math.radians(t)), math.cos(math.radians(t)), 0) for t in a]] * 2))], math.pi * r, z1 - z0
    if k == 'k': # round something that tapers
        ry = np.hypot(V[:, 0], V[:, 2]); lv = sorted({round(float(y), 3) for y in V[:, 1]}); pr = [(y, ry[abs(V[:, 1] - y) < .0008].max()) for y in lv]; pr = [q for q in pr if q[1] > .012]; ys = np.linspace(how[2] * hi[1], how[1] * hi[1], 5); rs = np.interp(ys, [q[0] for q in pr], [q[1] for q in pr]) + .0014
        for s in (0, 1): a = np.radians(np.linspace(-90, 90, 17) + s * 180); out.append((np.array([[(-r * math.sin(t), y, -r * math.cos(t)) for t in a] for y, r in zip(ys, rs)]), np.array([[(-math.sin(t), 0, -math.cos(t)) for t in a]] * 5)))
        return out, math.pi * rs.mean(), ys[0] - ys[-1]
    if k == 's': # down both sides
        _, x, y, z, w, h = how; return [(np.array([[(q * x, y + sy * h / 2, z - q * sx * w / 2) for sx in (-1, 1)] for sy in (1, -1)]), np.tile((q, 0, 0.), (2, 2, 1))) for q in (1, -1)], w, h
    if k == 'q': _, x, y, z, w, h = how; return [(np.array([[(x - sx * w / 2, y, z + sy * h / 2) for sx in (-1, 1)] for sy in (1, -1)]), np.tile((0, 1., 0), (2, 2, 1)))], w, h
    if k == 'd': # draped over a soft top, like a loaf bag: half wide, from z to z, height it starts looking from
        xs = np.linspace(how[1], -how[1], 13); zs = np.linspace(how[3], -how[3], 15); W_ = V[:, [0, 2, 1]] * (1, 1, -1); Y = -rays_(W_, F, xs, zs); Y = np.where(np.isnan(Y), np.nanmin(Y), Y) + .0018; P_ = np.stack([np.tile(xs, (15, 1)), Y, np.tile(zs[:, None], (1, 13))], -1); gx = np.gradient(Y, axis=1) / np.gradient(xs); gz = np.gradient(Y, axis=0) / np.gradient(zs)[:, None]; N_ = np.stack([-gx, np.ones_like(Y), -gz], -1); N_ /= np.linalg.norm(N_, axis=-1, keepdims=True); return [(P_, N_)], how[1] * 2.1, how[3] * 2
    if k == 'r':
        xm = how[4] if len(how) > 4 else min(-lo[0], hi[0]); xs = np.linspace(xm * how[1], -xm * how[1], 13); ys = np.linspace(hi[1] * how[3], hi[1] * how[2], 13); Z = rays_(V, F, xs, ys); Z = np.where(np.isnan(Z), np.nanmax(Z), Z)
        for _ in range(3): q = np.pad(Z, 1, mode='edge'); Z = np.minimum(Z, (q[:-2, 1:-1] + q[2:, 1:-1] + q[1:-1, :-2] + q[1:-1, 2:]) / 4)
        Z -= .0018; P_ = np.stack([np.tile(xs, (13, 1)), np.tile(ys[:, None], (1, 13)), Z], -1); gx = np.gradient(Z, axis=1) / np.gradient(xs); gy = np.gradient(Z, axis=0) / np.gradient(ys)[:, None]; N_ = np.stack([gx, gy, -np.ones_like(Z)], -1); N_ /= np.linalg.norm(N_, axis=-1, keepdims=True); return [(P_, N_)], abs(np.ptp(xs)) * 1.08, abs(np.ptp(ys))
    nn, r, v, cx, cy, w, h, z = flat(V, F, k == 't'); w *= how[1]; h *= how[2]
    near = V[(abs(V @ r - cx) < w / 2) & (abs(V @ v - cy) < h / 2)] @ nn; near = near[near < z + .008]; z = max([z, *near]) + .0010 # over whatever sticks up a little: dots, stripes, slices of pepperoni
    P_ = np.array([[r * (cx + sx * w / 2) + v * (cy + sy * h / 2) + nn * z for sx in (-1, 1)] for sy in (1, -1)]); return [(P_, np.tile(nn, (2, 2, 1)))], w, h
def main():
    G = {n: place(n, q[0]) for n, q in D.items()}; Z = 2048; area = 60000.
    while True: # as big as will all go on one sheet
        sz = {}
        for n, (_, w, h) in G.items(): a = min(max(w / h, .4), 3.2); px = math.sqrt(area * a); sz[n] = (int(px), int(px / a))
        x = y = 2; row = 0; at = {}; ok = True
        for n in sorted(sz, key=lambda n: -sz[n][1]):
            w, h = sz[n]
            if x + w + 2 > Z: x = 2; y += row + 4; row = 0
            at[n] = (x, y); x += w + 4; row = max(row, h); ok = ok and y + h + 2 <= Z
        if ok: break
        area *= .97
    A = skia.Surface(Z, Z); ac = A.getCanvas(); o = {}
    for n, q in D.items():
        w, h = sz[n]; d = L(w, h); ST[q[1]](d, *q[2:]); im = d.S.makeImageSnapshot(); x, y = at[n]; ac.drawImageRect(im, skia.Rect.MakeXYWH(x - 2, y - 2, w + 4, h + 4)); ac.drawImage(im, x, y)
        V, N_, U, I = [], [], [], []
        for P_, Q in G[n][0]:
            R, C_ = P_.shape[:2]; b = len(V)
            for j in range(R):
                for i in range(C_): V.append([round(float(t), 5) for t in P_[j, i]]); N_.append([round(float(t), 3) for t in Q[j, i]]); U.append([round((x + 1 + (w - 2) * i / (C_ - 1)) / Z, 5), round((y + 1 + (h - 2) * j / (R - 1)) / Z, 5)])
            for j in range(R - 1):
                for i in range(C_ - 1): a = b + j * C_ + i; I += [a, a + 1, a + C_ + 1, a, a + C_ + 1, a + C_]
        o[n] = [sum(V, []), sum(N_, []), sum(U, []), I]
    A.makeImageSnapshot().save('/tmp/labels.png', skia.kPNG); from PIL import Image; im = Image.open('/tmp/labels.png').convert('RGBA'); im.save('assets/street/labels.webp', quality=88, method=6); json.dump(o, open('assets/street/labels.json', 'w'), separators=(',', ':'))
    print(len(o), 'labels', int(area), 'px each', os.path.getsize('assets/street/labels.webp') // 1024, 'KB', os.path.getsize('assets/street/labels.json') // 1024, 'KB')
    if len(sys.argv) > 1: b = Image.new('RGB', im.size, '#889'); b.paste(im, (0, 0), im); b.save(sys.argv[1], quality=86)
main()
