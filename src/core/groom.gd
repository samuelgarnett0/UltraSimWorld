class_name Groom
## Hair and beard: how long they are, how they grow, and what a barber can do with them. Nothing here ever makes hair longer except time.
## State lives in G.s.hair: c which cut, cm how long the top is, b which beard, mm how long it is, rest how long the bare parts have gone without a razor, cutday when he was last in the chair.

const PER_DAY := .35 # centimetres of hair a day
const BEARD_DAY := 1.0 # millimetres of beard a day
const CUTS := [ # name, what the barber says, price, centimetres on top needed for the short, medium and long version
	["Feathered", "That's the one you came in with. Suits you.", 24, [4.0, 9.0, 17.0]],
	["Tousled", "Takes an hour to look like you just got up.", 22, [5.0, 10.0, 17.0]],
	["Side sweep", "One eye out. Mind the kerbs.", 24, [6.0, 11.0, 18.0]],
	["Rounded", "Neat all round. Your gran will approve.", 20, [4.0, 8.0, 15.0]],
	["Spikes", "That's half a tub of wax, that.", 26, [5.0, 9.0, 15.0]],
	["Flicked layers", "Plenty of movement in it.", 26, [6.0, 11.0, 19.0]],
	["Slicked back", "Very smart. Going anywhere nice?", 24, [6.0, 11.0, 19.0]],
	["Undercut", "Clippers on the sides, all of it up top.", 25, [5.0, 9.0, 15.0]],
	["Shag", "Bit of a front man look.", 24, [6.0, 11.0, 19.0]],
	["Tied back", "Out of your face, that's the main thing.", 20, [13.0, 17.0, 23.0]],
	["Curtains", "They came back round in the end.", 22, [6.0, 11.0, 18.0]],
	["Crop", "Can't go wrong with a crop.", 15, [.4, 3.0, 6.0]],
	["Overgrown", "", 0, [32.0, 32.0, 32.0]], # what is left when nobody cuts it; never sold
	["Feathered, classic", "The old version of it. Finer, lies closer.", 24, [4.0, 9.0, 17.0]],
	["Long layers", "Loads of life in this. Wouldn't touch the length.", 32, [13.0, 26.0, 36.0]],
	["High ponytail", "Up and out of the way. Swings nicely.", 28, [24.0, 34.0, 44.0]]]
const LONG := ["SHORT", "MEDIUM", "LONG"]
const BEARDS := [["Clean shave", "Smooth as you like.", 7, 0.0], ["Stubble", "Just tidied the edges.", 6, 2.0], ["Goatee", "Bold. I like bold.", 9, 6.0], ["Full beard", "Shaped it up nicely for you.", 10, 9.0], ["Moustache", "It's a commitment, that.", 9, 6.0]] # name, line, price, millimetres needed

static func fresh(sex := 0) -> Dictionary: return {c = 15 if sex == 1 else 0, cm = 48.0 if sex == 1 else 9.0, b = 0, mm = 0.0, rest = 0.0, cutday = -9}
static func level(c: int, cm: float) -> int: ## which length of a cut this much hair makes; -1 too short for any
	var l := -1
	for i in 3: if cm + .01 >= CUTS[c][3][i]: l = i
	return l
static func file(g: Dictionary) -> String:
	var c := int(g.c); return "12_0" if c == 12 or g.cm >= CUTS[c][3][2] + 12.0 else "%d_%d" % [c, maxi(0, level(c, g.cm))]
static func days(g: Dictionary, c: int, l: int) -> int: return maxi(0, ceili((CUTS[c][3][l] - .01 - g.cm) / PER_DAY)) ## how many more days before there is enough to cut
static func whiskers(g: Dictionary) -> float: return maxf(g.mm, g.rest) ## the longest beard hair he has
static func beard_days(g: Dictionary, b: int) -> int: return 0 if b == int(g.b) else maxi(0, ceili((BEARDS[b][3] - .01 - whiskers(g)) / BEARD_DAY))

## What he looks like now, written into a look.
static func wear(l: Dictionary, g: Dictionary) -> Dictionary:
	l.cut = file(g); if l.get("sex", 0) == 1: l.hbeard = 0; l.grown = 0.0; return l
	var b := int(g.b); l.hbeard = 3 if g.rest >= 9.0 or b == 3 else (1 if b < 2 and g.rest >= 2.0 else b); l.grown = clampf(g.rest / 6.0, 0.0, 1.0) if l.hbeard != 1 else clampf(.45 + g.rest / 9.0, 0.0, 1.0); return l
static func cut(g: Dictionary, c: int, l: int, day: int) -> void: g.c = c; g.cm = minf(g.cm, CUTS[c][3][l]); g.cutday = day
static func shave(g: Dictionary, b: int) -> void:
	var w := whiskers(g); g.b = b; g.mm = 0.0 if b == 0 else minf(w, [0.0, 2.0, 10.0, 14.0, 10.0][b]); g.rest = g.mm if b in [1, 3] else 0.0
static func grow(g: Dictionary) -> void:
	g.cm = minf(g.cm + PER_DAY, 60.0); g.rest = minf(g.rest + BEARD_DAY, 90.0)
	if int(g.b) > 1: g.mm = minf(g.mm + BEARD_DAY * .3, 60.0) # he keeps a styled one in check himself
## 0 just out of the chair, 1 as if he sleeps outdoors
static func scruff(g: Dictionary) -> float:
	var h := clampf((g.cm - CUTS[int(g.c)][3][2] - 3.0) / 9.0, 0.0, 1.0); var b := clampf((g.rest - 12.0) / 18.0, 0.0, 1.0) if int(G.s.look.get("sex", 0)) == 0 else 0.0; return clampf(h * .7 + b * .5 + float(g.get("mess", 0.0)) * .62 + (.12 if float(g.get("wet", 0.0)) > .6 else 0.0), 0.0, 1.0)
# ---- how it is today: wet 0..1 (dries in about three quarters of an hour, and dries as it likes), mess 0..1 (slept on, sweated through, blown about)
static func untidy(g: Dictionary) -> bool: return float(g.get("mess", 0.0)) > .15 or float(g.get("wet", 0.0)) > .15
static func neat(g: Dictionary) -> bool: return int(g.get("combed", -9)) == int(G.s.day) and not untidy(g)
static func word(g: Dictionary) -> String: return "dripping wet" if float(g.get("wet", 0.0)) > .6 else ("damp" if float(g.get("wet", 0.0)) > .15 else ("all over the place" if float(g.get("mess", 0.0)) > .55 else "a bit of a mess"))
static func soak(g: Dictionary) -> void: g.wet = 1.0; g.mess = 0.0
static func comb(g: Dictionary) -> void: g.wet = 0.0; g.mess = 0.0; g.combed = int(G.s.day)
static func slept(g: Dictionary, mins: float) -> void: g.mess = maxf(float(g.get("mess", 0.0)), clampf(mins / 300.0, .25, .9))
static func pass_(g: Dictionary, mins: float) -> void:
	var wt := float(g.get("wet", 0.0))
	if wt > 0.0: var to := maxf(0.0, wt - mins / 45.0); g.wet = to; g.mess = minf(1.0, float(g.get("mess", 0.0)) + (wt - to) * .34)
## Twice a second while he is up and about: rain, being run ragged, and showing it on his head.
static func live(w: World, p: Player) -> void:
	var g: Dictionary = G.s.hair
	if w.inside == null and w.dn.rainy > .4 and p.car == null and not Coat.hood(): g.wet = minf(1.0, float(g.get("wet", 0.0)) + .02 * w.dn.rainy)
	if G.s.stam < 2.0: # run into the ground: once is nothing, all day long shows
		if not g.get("puffed", false): g.puffed = true; g.mess = minf(.8, float(g.get("mess", 0.0)) + .14)
	elif G.s.stam > 60.0: g.puffed = false
	(p.h as Hero).tousle(float(g.get("mess", 0.0)), float(g.get("wet", 0.0)))
static func sharp(g: Dictionary, day: int) -> bool: return day - int(g.cutday) <= 3 # a new haircut is noticed for a few days
