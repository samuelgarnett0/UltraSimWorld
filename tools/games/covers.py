"""Puts the name on each game's box. python covers.py dir_with_png out_dir   (pictures from tests/covers.tscn; the card game's comes from its own card art)"""
import sys, os, io; from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops; from fontTools.ttLib import TTFont
src, out = sys.argv[1:3]; W, H = 480, 640; F = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/fonts/'
def font(n, s): f = TTFont(F + n + '.woff2'); f.flavor = None; b = io.BytesIO(); f.save(b); b.seek(0); return ImageFont.truetype(b, s)
def fit(tx, n, w, s=200):
    while font_len(font(n, s), tx) > w: s -= 4
    return font(n, s)
def font_len(f, t): b = f.getbbox(t); return b[2] - b[0]
def lines(im, L, n, y, fill, edge, w=430, gap=.98, skew=0, glow=None, sw=7):
    lay = Image.new('RGBA', im.size); d = ImageDraw.Draw(lay)
    for tx in L:
        f = fit(tx, n, w); b = f.getbbox(tx); x = (W - (b[2] - b[0])) / 2 - b[0]; d.text((x, y - b[1]), tx, font=f, fill=fill, stroke_width=sw, stroke_fill=edge); y += (b[3] - b[1]) * gap + 16
    if skew: lay = lay.transform(lay.size, Image.AFFINE, (1, skew, -skew * y / 2, 0, 1, 0), Image.BICUBIC)
    if isinstance(glow, str): g = Image.new('RGBA', im.size, glow); g.putalpha(lay.getchannel('A').filter(ImageFilter.GaussianBlur(16)).point(lambda v: min(255, int(v * 1.5)))); im.alpha_composite(g)
    im.alpha_composite(lay); return y
def shade(im, c, a, top=True, h=.45):
    g = Image.linear_gradient('L').resize((W, int(H * h))); g = g.transpose(Image.FLIP_TOP_BOTTOM) if top else g; m = Image.new('L', (W, H)); m.paste(g.point(lambda v: int(v * a)), (0, 0 if top else H - g.height)); im.paste(Image.new('RGBA', im.size, c), (0, 0), m)
def tag(im, tx, c, ink, y=H - 46): d = ImageDraw.Draw(im); f = font('barlow_xb', 21); w = f.getlength(tx); d.rectangle((W / 2 - w / 2 - 14, y, W / 2 + w / 2 + 14, y + 30), fill=c); d.text((W / 2 - w / 2, y + 2), tx, font=f, fill=ink)
def load(k): return Image.open(f'{src}/{k}.png').convert('RGBA').resize((W, H), Image.LANCZOS)
im = load('tl'); shade(im, '#1a1f5c', .75); shade(im, '#0f2440', .8, False, .3); lines(im, ['TOWERLINE'], 'marker', 44, '#ffe9a8', '#3a1f5c', 420, sw=8, glow='#ff9ad0'); tag(im, 'THREE LANES. TWO KEEPS. NO MERCY.', '#ffe9a8', '#3a1f5c'); im.convert('RGB').save(out + '/box_tl.webp', quality=88)
im = load('hc'); shade(im, '#0c0f14', .85, True, .4); shade(im, '#0c0f14', .9, False, .4); lines(im, ['HARD', 'CONTACT'], 'anton', 420, '#f2ede2', '#0c0f14', 400, .9, sw=0) if False else None
d = ImageDraw.Draw(im); f = fit('HARD CONTACT', 'anton', 430); b = f.getbbox('HARD CONTACT'); d.text((25 - b[0], 520 - b[1]), 'HARD CONTACT', font=f, fill='#f2ede2'); d.rectangle((25, 508, 455, 511), fill='#e07a2a'); tag(im, 'SPEAK SOFTLY. RELOAD OFTEN.', '#e07a2a', '#0c0f14', 594); im.convert('RGB').save(out + '/box_hc.webp', quality=88)
im = load('bb'); shade(im, '#120a34', .8); lines(im, ['BOOSTBALL'], 'anton', 36, '#fff3ff', '#ff3f9e', 420, skew=.18, glow='#ff4fd0', sw=5); tag(im, 'CARS. A BALL. NO QUESTIONS.', '#5fe8ff', '#120a34'); im.convert('RGB').save(out + '/box_bb.webp', quality=88)
im = load('tc'); d = ImageDraw.Draw(im); d.polygon([(0, 0), (W, 0), (W, 92), (0, 140)], fill='#0d1f45'); d.polygon([(0, 140), (W, 92), (W, 100), (0, 150)], fill='#e8c23a'); lines(im, ['TOP CORNER'], 'barlow_xb', 30, '#ffffff', '#0d1f45', 430, sw=0, skew=.12); shade(im, '#0d1f45', .8, False, .25); tag(im, 'ELEVEN A SIDE. ONE POSTAGE STAMP.', '#e8c23a', '#0d1f45'); im.convert('RGB').save(out + '/box_tc.webp', quality=88)
A = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/games/c/'; im = Image.new('RGBA', (W, H), '#efe3c4'); a = Image.open(A + 'coven.webp').convert('RGB').resize((400, 400), Image.LANCZOS); im.paste(a, (40, 150)); d = ImageDraw.Draw(im)
for i, c in ((14, '#2a1c16'), (22, '#a8322a')): d.rectangle((i, i, W - i, H - i), outline=c, width=5 if i == 14 else 2)
d.rectangle((40, 150, 440, 550), outline='#2a1c16', width=5); lines(im, ['CAULDRON', '& CROWN'], 'marker', 34, '#a8322a', '#efe3c4', 300, .84, sw=2); tag(im, 'A CARD GAME FOR SORE LOSERS', '#2a1c16', '#efe3c4', 568); im.convert('RGB').save(out + '/box_cc.webp', quality=90)
m = Image.new('RGB', (W * 5, H)); [m.paste(Image.open(f'{out}/box_{k}.webp'), (i * W, 0)) for i, k in enumerate(('tl', 'hc', 'bb', 'tc', 'cc'))]; m.resize((W * 5 * 3 // 4, H * 3 // 4)).save(src + '/all.jpg')
