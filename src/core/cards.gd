class_name Cards
extends RefCounted
## Tidefall, the trading card game everybody at Critical Hit plays. G.s.cards = [[card number, foil 0/1, condition 1..10, grade 0 or 1..10], ...]
const KINDS := {tide = ["TIDE", "2f8fb8", "9fe3ee"], ember = ["EMBER", "c8562e", "ffd08a"], moss = ["MOSS", "4c8a4a", "cfe59a"], gale = ["GALE", "7a78b8", "e3def8"], hollow = ["HOLLOW", "3a3550", "c9a8e8"]}
const BEATS := {tide = "ember", ember = "moss", moss = "gale", gale = "tide", hollow = ""}
const RARE := {c = ["COMMON", .15, "8a97a5"], u = ["UNCOMMON", .5, "5fb0c4"], r = ["RARE", 3.0, "e0b04a"], h = ["EPIC", 14.0, "c87ae0"], s = ["SECRET", 85.0, "ff7f9a"]}
## name, kind, rarity, picture, power
const ALL := [["Rockpool Crab", "tide", "c", "crab", 2], ["Bold Gull", "gale", "c", "gull", 2], ["Driftwood Imp", "moss", "c", "imp", 2], ["Beach Fire", "ember", "c", "flame", 3], ["Tin Buoy", "tide", "c", "buoy", 1], ["Kelp Lurker", "moss", "c", "weed", 3], ["Harbour Cat", "hollow", "c", "cat", 2], ["Paper Boat", "gale", "c", "boat", 1], ["Lantern Fry", "ember", "c", "fish", 2], ["Sand Sprite", "ember", "c", "imp", 2], ["Marsh Heron", "moss", "c", "gull", 3], ["Sea Fret", "gale", "c", "cloud", 2], ["Old Boot", "hollow", "c", "boot", 1], ["Pebble Knight", "moss", "c", "shield", 3], ["Salt Moth", "gale", "c", "moth", 2], ["Mackerel Shoal", "tide", "c", "fish", 3], ["Net Mender", "tide", "c", "anchor", 2], ["Chip Thief", "gale", "c", "gull", 3], ["Coal Newt", "ember", "c", "newt", 2], ["Foghorn", "hollow", "c", "horn", 2],
	["Limpet Guard", "tide", "u", "shield", 4], ["Cinder Fox", "ember", "u", "cat", 4], ["Thunder Kite", "gale", "u", "kite", 4], ["Ivy Warden", "moss", "u", "weed", 5], ["Drowned Bell", "hollow", "u", "bell", 4], ["Tide Clock", "tide", "u", "moon", 4], ["Smuggler's Lamp", "ember", "u", "lamp", 4], ["Chalk Horse", "gale", "u", "horse", 5], ["Mossback Toad", "moss", "u", "newt", 4], ["Ghost Trawler", "hollow", "u", "boat", 5], ["Squall Dancer", "gale", "u", "cloud", 4], ["Ember Eel", "ember", "u", "eel", 5], ["Pearl Diver", "tide", "u", "shell", 4], ["Hedge Witch", "moss", "u", "moth", 5],
	["Lighthouse Golem", "ember", "r", "tower", 7], ["Storm Petrel King", "gale", "r", "gull", 6], ["Queen Conger", "tide", "r", "eel", 7], ["The Green Man", "moss", "r", "imp", 7], ["Wreck Collector", "hollow", "r", "anchor", 6], ["Moonlit Manta", "tide", "r", "manta", 6], ["Bonfire Stag", "ember", "r", "horse", 7], ["Cliff Giant", "moss", "r", "tower", 8], ["Weathercock", "gale", "r", "kite", 6], ["Mirror Seal", "hollow", "r", "fish", 6],
	["Leviathan of the Race", "tide", "h", "whale", 9], ["Phoenix over Portland", "ember", "h", "gull", 9], ["Oak That Walks", "moss", "h", "tree", 9], ["Eye of the Gale", "gale", "h", "moon", 9], ["The Hollow Tide", "hollow", "h", "whale", 9], ["Captain Nobody", "hollow", "h", "boat", 8],
	["Aurora Kraken", "tide", "s", "kraken", 11], ["First Flame", "ember", "s", "flame", 11], ["Rootmother", "moss", "s", "tree", 11], ["The Last Wind", "gale", "s", "manta", 11], ["Keeper of the Light", "hollow", "s", "lamp", 12]]
const COND := [[9.5, "MINT", 1.35], [8.0, "NEAR MINT", 1.0], [6.0, "GOOD", .65], [3.5, "PLAYED", .35], [0.0, "WORN", .15]]
const GRADE := {10: 7.0, 9: 2.6, 8: 1.5, 7: 1.05}

static func mine() -> Array:
	if not G.s.has("cards"): G.s.cards = []
	return G.s.cards
static func cond(c: float) -> Array:
	for q in COND: if c >= q[0]: return q
	return COND[-1]
static func market(i: int) -> float: ## prices drift from week to week, some cards more than others
	var r := RandomNumberGenerator.new(); r.seed = hash([i, 7]); var ph := r.randf() * TAU; var am := r.randf_range(.10, .38); return 1.0 + am * sin(float(G.s.day) * TAU / r.randf_range(17.0, 41.0) + ph)
static func worth(q: Array) -> float:
	var c: Array = ALL[int(q[0])]; var v: float = RARE[c[2]][1] * (1.0 + (float(c[4]) - 3.0) * .03) * market(int(q[0])) * (4.5 if int(q[1]) else 1.0)
	v *= float(GRADE.get(int(q[3]), .8)) if int(q[3]) > 0 else float(cond(float(q[2]))[2]); return maxf(.05, snappedf(v, .05 if v < 5 else 1.0))
static func total() -> float:
	var t := 0.0
	for q in mine(): t += worth(q)
	return t
static func kinds_owned() -> int:
	var d := {}
	for q in mine(): d[int(q[0])] = 1
	return d.size()
static func draw(tier: String) -> Array:
	var l := []
	for i in ALL.size(): if ALL[i][2] == tier: l.append(i)
	return [l[randi() % l.size()], 1 if randf() < .055 else 0, snappedf(clampf(randfn(8.7, 1.1), 3.0, 10.0), .1), 0]
static func pack() -> Array: ## five commons, two uncommons, one rare or better
	var o := []
	for i in 5: o.append(draw("c"))
	for i in 2: o.append(draw("u"))
	var x := randf() * Feats.with("cards", .8); o.append(draw("s" if x < .012 else ("h" if x < .10 else ("r" if x < .75 else "u")))); return o

static func shop(tr: Trading) -> void:
	_back(); var s := Store.open(str(tr.w.in_place.get("name", "Critical Hit")), "Tidefall, the whole of it. %d of %d in your album" % [kinds_owned(), ALL.size()], Color("5a4a9a")); var at := 0
	while true:
		var r := RandomNumberGenerator.new(); r.seed = hash([G.s.day, "case"]); var it := [{t = "Tidefall booster", sub = "Eight cards. One of them rare, usually", m = "pack", price = 4.5}, {t = "Booster box", sub = "Twenty-four packs. A whole evening gone", m = "packbox", price = 94.0}, {t = "Starter deck", sub = "Twenty cards to play with straight away", m = "deck", price = 14.0}, {t = "Card album", sub = "Your collection, sorted, with prices", m = "cardalbum", price = 0.0 if G.s.flags.has("binder") else 9.0, own = false, verb = "OPEN IT" if G.s.flags.has("binder") else "BUY"}]
		var single := []
		for i in 5:
			var tier: String = ["u", "r", "r", "h", "s"][i]; var ids := range(ALL.size()).filter(func(j): return ALL[j][2] == tier); var c: Array = [ids[r.randi() % ids.size()], 1 if r.randf() < .3 else 0, 8.6, [0, 0, 9, 8, 0][i]]; single.append(c)
			it.append({t = ALL[c[0]][0] + (", foil" if c[1] else ""), sub = "%s, %s" % [(RARE[tier][0] as String).capitalize(), "graded %d" % c[3] if c[3] else "near mint"], m = "card:%d:%d:%d" % [c[0], c[1], c[3]], price = snappedf(worth(c) * 1.25, .5), off = G.s.flags.get("case%d" % i, -1) == int(G.s.day)})
		var i := await s.pick(it.map(func(q): q.right = "YOURS" if q.price <= 0 else ("SOLD" if q.get("off", false) else G.gbp(q.price)); return q), {at = at, buy = true, more = ["SELL CARDS", "GRADING"]})
		if i == -1: break
		if i == -2: s.shut(); await Album.open("sell"); await shop(tr); return
		if i == -3: s.shut(); await Album.open("grade"); await shop(tr); return
		at = i
		if i == 3 and G.s.flags.has("binder"): s.shut(); await Album.open(); await shop(tr); return
		if not G.pay(it[i].price): Au.play("no"); continue
		Au.play("till")
		match i:
			0: s.shut(); await Album.unwrap(pack()); await shop(tr); return
			1:
				var all := []
				for q in 24: all.append_array(pack())
				all.sort_custom(func(a, b): return worth(a) > worth(b)); mine().append_array(all.slice(8)); s.shut(); await UI.pass_time("Twenty-four packs, one after another", 70, {social = 2.0}); await Album.unwrap(all.slice(0, 8), "The best of the box"); await shop(tr); return
			2: for q in 20: mine().append(draw("c" if q < 13 else ("u" if q < 19 else "r")))
			3: G.s.flags.binder = 1; UI.toast("An album for your collection. It's in your bag.", UI.TEAL)
			_: mine().append(single[i - 4]); G.s.flags["case%d" % (i - 4)] = int(G.s.day); UI.toast("%s: in the album" % ALL[single[i - 4][0]][0], UI.TEAL)
		if i == 2: UI.toast("Twenty cards in the album", UI.TEAL)
	s.shut()
static func _back() -> void: ## anything back from the graders?
	var l: Array = G.s.get("grading", []); var home := l.filter(func(q): return int(q[1]) <= int(G.s.day)); if home.is_empty(): return
	G.s.grading = l.filter(func(q): return int(q[1]) > int(G.s.day)); var best := 0
	for q in home:
		var c: Array = q[0]; c[3] = clampi(int(round(float(c[2]) + randf_range(-.6, .45))), 1, 10); best = maxi(best, int(c[3])); mine().append(c)
	UI.toast("%d back from grading. Best of them: a %d" % [home.size(), best], UI.TEAL)
static func table(tr: Trading) -> void:
	if mine().size() < 5: await UI.talk("PLAYER", ["You'll need at least five cards to sit down. A starter deck'll do it."], {col = UI.BLUE}); return
	var r := await Album.duel(); G.advance(25); G.s.needs.social = minf(100, G.s.needs.social + 14); G.add_xp("academics", 18); G.add_xp("gambling", 10)
	if r > 0: mine().append(draw("u" if randf() < .7 else "r")); UI.toast("You win. They give you a card for it.", UI.TEAL)
	elif r == 0: UI.toast("A draw. Same time next week?", UI.TEAL)
	else: UI.toast("Beaten, politely. \"Good game.\"", UI.CORAL)
