"""The names lit up over the machines in the arcade. R the letters, G the dark round them. python cabsigns.py -> assets/slots/signs.png; same order as Fronts.SIGN"""
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
FD = '/home/user/art/f2/ttf/'
L = [('TUPPENNY FALLS', 7.9, 'patua-one-400'), ('SILVER FALLS', 7.9, 'patua-one-400'), ('THREE FROM\nTHE PIER', 3.6, 'bree-serif-400'), ('HARD AS NAILS', 3.2, 'oswald-500'), ('LANE ROLLER', 3.8, 'lobster-400'), ('TWO LEFT FEET', 5.2, 'oswald-500'), ('NIGHT COAST', 4.4, 'oswald-500'), ('PIER PRESSURE', 5.2, 'bitter-800'), ('LAST BUS TO WYKE', 4.9, 'oswald-500'), ('WHACK-A-CRAB', 3.33, 'patua-one-400'), ('GRAB A GULL', 5.3, 'patua-one-400'), ('AIR HOCKEY', 5.6, 'oswald-500'), ('QUIZ', 4.1, 'patua-one-400'), ('CHANGE', 3.25, 'oswald-500')] + [(t, 4.07, f) for t, f in (('GULL & CHIPS', 'patua-one-400'), ('CARGO', 'bitter-800'), ('GULL SQUADRON', 'oswald-500'), ('BAT AND BALL', 'oswald-500'), ('SEA WALL', 'bitter-800'), ('CONGER', 'lobster-400'))]
H = 96; A = Image.new('RGB', (768, H * len(L)))
for i, (t, asp, f) in enumerate(L):
    h = 240; w = int(h * asp); s = 210
    while True:
        q = ImageFont.truetype(FD + f + '.ttf', s); b = ImageDraw.Draw(Image.new('L', (1, 1))).textbbox((0, 0), t, q, 'mm', align='center', spacing=2)
        if b[2] - b[0] < w * .84 and b[3] - b[1] < h * (.82 if '\n' in t else .62): break
        s -= 4
    im = Image.new('L', (w, h)); ImageDraw.Draw(im).text((w / 2, h / 2 - (b[1] + b[3]) / 2 + 0), t, 255, q, 'mm', align='center', spacing=2); o = im.filter(ImageFilter.MaxFilter(17)); o = Image.fromarray(np.maximum(np.asarray(o), np.roll(np.asarray(o), (10, 6), (0, 1))))
    A.paste(Image.merge('RGB', [z.resize((768, H), Image.LANCZOS) for z in (im, o, im)]), (0, i * H))
A.save('../../../assets/slots/signs.png')
