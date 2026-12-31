class_name Trading
extends RefCounted
## Buying, in every shop there is: what is on the shelves, the supermarket basket, the till, the kitchen, and all the small things you can do at a counter.
var w: World; var acts: Acts
var basket := {}                  # {"i:eggs": 2, "k:pan": 1, "x:crisps": 1}: picked up in the supermarket and not paid for yet
var coat := 0                     # how many things are up his sleeve
const HUES := {bakery = "c98a4a", butcher = "a84a4a", chemist = "4a9a78", flowers = "6a9a58", sweets = "c86a92", books = "7a6248", music = "6a5a9a", surf = "3a8aa8", curry = "b86a34", pizza = "a8503a", icecream = "d08aa0", grocer = "5a9a50"}
static func hue(k: String) -> Color: return Color(HUES[k]) if HUES.has(k) else UI.TEAL

func run(act: String, a: String, d) -> bool: ## true if it was one of ours
	match act:
		"buy": await buy(a)
		"shop": await shop(a)
		"aisle": await aisle(a)
		"rack": await rack(a)
		"till": await till()
		"goods": await goods(a)
		"phoneshop": await phones()
		"bikeshop": await bikes()
		"furnhelp": await goods("furniture")
		"donate": await donate()
		"value": await value()
		"eyetest": await eyetest()
		"trips", "platform": await UI.note("Weymouth station", "Trains to Dorchester, Poole, Bournemouth and Southampton stop here. Tickets go on sale when the line reopens after the engineering works.")
		"surf": await lesson("Surf lesson", "Two hours in the bay with Kit. Board and wetsuit thrown in.", 35.0, 120, {fitness = 70, strength = 30}, "Up on two feet. Once.", {energy = -14.0, hygiene = -4.0})
		"ink": await lesson("Tattoo", "A small wave on the shoulder. About an hour, and it stings.", 80.0, 60, {charisma = 90}, "Keep it clean, keep it dry, don't pick it.", {energy = -3.0})
		"ache": await ache()
		"readon": await sit("In the armchair with a good book", 45, {academics = 45}, {energy = 6.0})
		"look": await sit("Looking, properly looking", 25, {academics = 20, charisma = 12}, {energy = 2.0})
		"catch": await Angling.sell("CHANDLER" if w.in_place.get("k", "") == "chandler" or (w.inside and w.inside.key == "chandler") else "CHIPPY")
		"rec": await Gameday.room(w)
		"hope": await Rugger.club(w)
		"links": await Golf.room(w)
		"gig": await Gig.night(w)
		"seaspray": await Seaspray.desk(w)
		"busk": await Gig.busk(w)
		"darts": await darts()
		"ghost": await UI.talk("LANDLORD", [["A smuggler, they say. Drowned in 1784, still comes in for a half.", "He's never paid. Two hundred and forty years, never once paid."], ["You hear a boot on the cellar steps, about closing time.", "We used to go and look. We don't go and look any more."]].pick_random(), {col = UI.BLUE})
		"sellfurn": await sellfurn()
		"bets":
			var q := await UI.menu("Place a bet", [{t = "THE RACES", sub = "One every ten minutes, five runners"}, {t = "THE MATCHES", sub = "Football, rugby, cricket and eSports. %d slips in your pocket" % (G.s.get("slips", []) as Array).size()}], {hue = UI.BLUE, w = .56})
			if q == 0: await bets()
			elif q == 1: await League.bet(w)
		"cordelia": await Easel.show_her()
		"shopcat": G.s.needs.social = minf(100, G.s.needs.social + 6); w.player.h.play("pet", 1.0, true); Au.play("good"); UI.toast("The cat allows it, for eleven seconds.", UI.TEAL); await w.get_tree().create_timer(1.4).timeout
		"cards": await Cards.shop(self)
		"cardgame": await Cards.table(self)
		"newbiz": await newbiz()
		"scrabble": await scrabble()
		"auction": await auction()
		"unit31": await unit31()
		"vans": await Haul.depot(w)
		"vanwork": await vanwork()
		"light": await UI.note("The light", "One flash every ten seconds, seen for twenty-five miles. It used to take three keepers and a clockwork. Now it takes a box the size of a kettle.")
		"climbtower": await climbtower()
		"fridge": await fridge()
		"cook": await kitchen(a)
		_: return false
	return true

# ---------------------------------------------------------------- what a purchase does
func have(e: Dictionary, nm: String, model: String) -> bool: ## true if it was eaten, drunk or used on the spot (so the shop screen closes for it)
	var n: Dictionary = G.s.needs; var now: bool = e.has("h") or (e.has("e") and not e.has("hp")) or e.has("mins")
	if Wares.PACK.has(nm): Pantry.give(Wares.PACK[nm]); G.s.flags.shopped = 1; UI.toast("In the bag for home", UI.TEAL); return false
	if e.has("meals"): Pantry.tub("chcurry", int(e.meals)); UI.toast("%d portions for your fridge" % int(e.meals), UI.TEAL); return false
	n.hunger = minf(100, n.hunger + e.get("h", 0)); n.energy = clampf(n.energy + e.get("e", 0), 0, 100); n.hygiene = minf(100, n.hygiene + e.get("y", 0)); n.social = minf(100, n.social + e.get("so", 0)); G.s.hp = minf(100, G.s.hp + e.get("hp", 0) + e.get("h", 0) * .15)
	if float(e.get("h", 0)) > 15: G.s.stats.meals += 1
	for k in e.get("xp", {}): G.add_xp(k, e.xp[k])
	if e.has("flag"):
		G.s.flags[e.flag] = 1
		if e.flag == "roadmap": for id in w.town.places: TownMap.mark(w.town.places[id].pos, 70.0)
	if e.has("inv"): G.s.inv[e.inv] = 1; if e.inv == "pbank": G.s.pbank = 160.0
	if e.has("gift"): var g: Dictionary = G.s.get("gifts", {}); g[e.gift] = int(g.get(e.gift, 0)) + 1; G.s.gifts = g
	if e.has("flip"): G.s.flips = G.s.get("flips", []) + [[nm, snappedf(e.flip * randf_range(.55, 1.5), 1)]]
	return now
func eat(model: String, nm: String, mins := 8) -> void:
	Au.play("good" if randf() < .3 else "tick"); await Bite.play(w, model); G.advance(maxf(4, mins))

const HATCH := ["chippy", "cafe", "kebab", "pub", "kiosk", "takeaway", "restaurant", "hotel", "club", "links", "hope"] # handed over the counter: nothing to pocket
## One shop's shelves. items: {t, sub, m, price, e effects, info, own already have it, gear key, book key, kit key, furn key}
func sell(title: String, sub: String, h: Color, make: Callable, o := {}) -> void:
	var s := Store.open(title, sub, h); var at := 0; var ks := []
	while true:
		var raw: Array = make.call(); var it := []
		for r in raw:
			var p: float = r.price; it.append({open = r.has("furn") or r.has("ov") or (r.m as String).contains(":") or p <= 0 or (r.get("e", {}).has("h") and w.in_key.get_slice(":", 0) in HATCH), t = r.t, sub = r.get("sub", ""), info = r.get("info", r.get("sub", "")), m = r.m, right = "YOURS" if r.get("own", false) else ("FREE" if p <= 0 else G.gbp(p)), tags = r.get("tags", Wares.tags(r.get("e", {}))), off = r.get("own", false) or r.get("off", false), tick = r.get("own", false), cost = 0.0 if r.get("own", false) else p, verb = r.get("verb", "BUY" if p > 0 else "GO ON, THEN")})
		var more: Array = ["SLIP IT IN YOUR COAT"] if o.get("nick", true) and raw.any(func(r): return not (r.m as String).contains(":")) else []
		var i := await s.pick(it, {at = at, more = more})
		if i == -1: break
		if i == -2:
			at = s.at; var r: Dictionary = raw[mini(at, raw.size() - 1)]
			if r.get("own", false) or (r.m as String).contains(":") or float(r.price) <= 0: UI.toast("That won't fit in a coat.", UI.MUTE); continue
			var res := nick(r.t, r.price)
			if res == 0: take(r); continue
			if res == 1: continue
			s.shut(); await caught(r.price); return
		if i < 0 or i >= raw.size(): continue
		at = i; var r: Dictionary = raw[i]
		if not G.pay(r.price): Au.play("no"); continue
		Au.play("till")
		if r.has("furn"): ks.append(r.furn); UI.toast("%s: paid for" % r.t, UI.TEAL); continue
		if r.has("kit") or r.has("book") or r.has("ing") or r.get("e", {}).has("gift") or r.get("e", {}).has("inv") or r.get("e", {}).has("flip"): Carry.got(w.in_key, [["i:" + r.ing, 1]] if r.has("ing") else ([["k:" + r.kit, 1]] if r.has("kit") else [["-", 1]]), r.price)
		if take(r):
			s.shut(); await eat(r.m, r.t, int(r.get("e", {}).get("mins", 8)))
			if not ks.is_empty(): await Haul.take(w, ks)
			return
	s.shut()
	if not ks.is_empty(): await Haul.take(w, ks)
func take(r: Dictionary) -> bool:
	if r.has("game"): Rigs.rec().games.append(r.game); UI.toast("%s: goes in the box at home" % r.t, UI.TEAL); return false
	if r.has("gear"): G.s.inv[r.gear] = 1; UI.toast("Bought: " + str(r.t)); return false
	if r.has("kit"): Pantry.kit().append(r.kit); UI.toast("%s: straight into the kitchen" % r.t, UI.TEAL); return false
	if r.has("book"): var b: Array = G.s.get("books", []); b.append(r.book); G.s.books = b; UI.toast("New recipes for your kitchen", UI.TEAL); G.add_xp("cooking", 30); return false
	if r.has("ing"): Pantry.add(r.ing); G.s.flags.shopped = 1; UI.toast("In the bag for home", UI.TEAL); return false
	return have(r.get("e", {}), r.t, r.m) if r.has("e") else false
func _good(g: Array) -> Dictionary: ## a line from Trades
	var e: Dictionary = g[2]; var r := {t = g[0], price = g[1], sub = g[3], m = Wares.model(g[0], e), e = e}
	if e.has("furn"): r.furn = e.furn; r.erase("e"); r.tags = Wares.ftags(g[2].furn)
	if e.has("flag") and G.s.flags.has(e.flag) and e.flag != "sleepwell": r.own = true
	if e.has("inv") and G.s.inv.has(e.inv): r.own = true
	return r
static func _kit(k: String, mul := 1.0) -> Dictionary: var q: Array = Pantry.KIT[k]; return {t = q[0], price = snappedf(q[1] * mul, .5), sub = q[3], m = q[2], kit = k, own = k in Pantry.kit(), tags = ["for the kitchen"]}
static func _furn(k: String, mul := 1.0, note := "") -> Dictionary: return {t = DB.FURN[k][0], price = snappedf(DB.FURN[k][1] * mul, 1), sub = Rigs.plays(k) + ("" if note == "" else ". " + note) if Rigs.BOX.has(k) else note, m = "f:" + k, furn = k, tags = Wares.ftags(k)}
static func _disc(g: String, mul: float) -> Dictionary: ## a game in a box
	var on: Array = Rigs.BOX.keys().filter(func(q): return g in Rigs.BOX[q].games).map(func(q): return str(Rigs.BOX[q].n)); return {t = Rigs.GAME[g][0], price = snappedf(Rigs.GAME[g][1] * mul, 1), sub = "For the %s. %s" % [" and the ".join(on), Rigs.GAME[g][2]], m = "box:" + g, game = g, own = Rigs.own(g), tags = on}
static func _book(k: String) -> Dictionary: var q: Array = Pantry.BOOKS[k]; var n := Pantry.R.values().filter(func(r): return r[8] == k).size(); return {t = q[0], price = q[1], sub = q[3], m = q[2], book = k, own = k in G.s.get("books", []), tags = ["%d recipes" % n]}
func _here(k: String) -> String: return str(w.in_place.get("name", k.capitalize()))
func buy(k: String) -> void:
	if k == "charity": await goods("charity"); return
	if k == "kipper" and Round.can(w) and await Round.open(w, true) != "food": return
	if count() > 0: await till(); return
	var src := "station" if k == "kiosk" else k; if not Trades.has(src): return
	await sell("Platform kiosk" if k == "kiosk" else _here(k), G.s.flags.get("line_" + k, Trades.BLURB.get(src, "")), hue(k), _stock.bind(k))
## Everything a shop has for sale, as lines for the shop screen
func _stock(k: String) -> Array:
	if Trades.has("station" if k == "kiosk" else k):
		var src := "station" if k == "kiosk" else k; var l: Array = (Trades.T[src].get("goods", []) as Array).filter(func(g): return g[0] != "One Pan, Six Suppers").map(_good)
		if k == "books":
			for b in Pantry.BOOKS: l.append(_book(b))
		elif Pantry.SOLD.has(k):
			for q in Pantry.SOLD[k]: l.append(_kit(q))
		return l
	return _first(k)
## The first shops on the street: chippy, café, kebab shop, pub, off-licence, vape shop, newsagent, tool shop
func shop(k: String) -> void:
	if k == "costless": await aisle("ready"); return
	if k in ["club", "clubhouse"]:
		if Round.can(w): await Round.open(w)
		return
	if k == "pub" and Round.can(w) and await Round.open(w, true) != "food": return
	if count() > 0: await till(); return
	await sell(_here(k), {chippy = "Fried to order. Mind the vinegar.", cafe = "Sit in or take away.", kebab = "Open till the last taxi goes.", pub = "What can I get you?", offie = "Think of your neighbours.", vape = "Over eighteens only.", hardware = "If we haven't got it, you don't need it.", news = "Papers, sweets, and a bit of everything."}.get(k, ""), UI.TEAL if k in ["cafe", "news"] else UI.BLUE, _stock.bind(k))
func _first(k: String) -> Array:
		var l := []
		for f in DB.FOOD: var q: Array = DB.FOOD[f]; if q[4] == k: l.append({t = q[0], price = q[1], sub = _say(f), m = Wares.FOOD.get(f, "takeaway"), e = _eff(f)})
		for g in DB.GEAR: var q: Array = DB.GEAR[g]; if q[2] == k: l.append({t = q[0], price = q[1], sub = "Needs Weapons level %d to swing it well" % q[3] if q[4] > 0 else "Harder to recognise, harder to explain", m = Wares.GEAR.get(g, "fixit"), gear = g, own = G.s.inv.has(g), tags = ["to keep"]})
		if k == "news": l.push_front({t = "Weymouth Echo", price = 1.2, sub = "News, crossword, and small ads for second-hand things", m = "paper", paper = 1, e = {}, tags = ["small ads"]})
		if Pantry.SOLD.has(k):
			for q in Pantry.SOLD[k]: l.append(_kit(q))
		if k == "hardware": l.append({t = "Repair kit", price = 14.0, sub = "Tape, glue, screws, a spanner that fits most things", m = "fixit", e = {inv = "fixit"}, own = G.s.inv.has("fixit"), tags = ["to keep"]})
		return l
static func _say(f: String) -> String: return {chips = "Cod, golden, hanging over the edge of the box", chips_s = "A bag of hot chips. Salt and vinegar on everything", sausage = "Nobody ever regretted one", scampi = "Little and crisp, with a wedge of lemon", peas = "Green. Very green", curry = "For dipping, or for drinking, nobody's judging", kebab = "Half a foot long and leaning", falafel = "Crisp outside, soft inside", pint = "Cold, brown, and local", half = "Cloudy, from up the road", pie = "Gravy to the edges", v_mint = "Like brushing your teeth in a hurry", v_blue = "Tastes blue", v_kit = "Charger, spare coil, a bottle of mango", coffee = "Two shots, warm milk", teac = "Strong enough to stand up in", fry = "Two of everything", toastie = "Burnt cheese is the best bit", energy = "Tastes of batteries"}.get(f, "Hits the spot")
static func _eff(f: String) -> Dictionary:
	var q: Array = DB.FOOD[f]; var e := {h = q[2]}
	if f in ["coffee", "energy", "teac", "ntea"]: e.e = 14
	if f in ["pint", "half", "cans", "wine"]: e.so = 10; e.e = -4
	if f.begins_with("v_") and f != "v_pop": e = {so = 2, hp = -1, mins = 5}
	return e

# ---------------------------------------------------------------- shoplifting
## Who could see him right now: staff first, then anybody with a line to him
func eyes() -> float:
	if w.inside == null: return 0.0
	var me := w.player.global_position + Vector3(0, 1.3, 0); var s := 0.0
	for h: Human in w.inside.people:
		if not is_instance_valid(h): continue
		var to := me - (h.global_position + Vector3(0, 1.5, 0)); to.y = 0; var d := to.length(); if d > 9.0 or d < .1: continue
		if (-h.global_basis.z).dot(to / d) < .25 and d > 1.2: continue
		if w.wall_between(h.global_position + Vector3(0, 1.5, 0), me): continue
		var staff: bool = h.has_meta("who") and (h.get_meta("who") as Dictionary).get("on", false); s += (1.0 if staff else .35) * (1.0 - d / 12.0)
	return clampf(s, 0.0, 1.6)
## 0 got it, 1 thought better of it, 2 caught
func nick(nm: String, price: float) -> int:
	var seen := eyes(); var p := clampf(.06 + seen * .42 + price * .006 + coat * .05 - (G.lvl("stealth") + G.lvl("pickpocket")) * .006 - Perk.p("pi_sleeve", .08), .02, .95); G.add_xp("stealth", 14 + price * .4)
	if randf() >= p:
		coat += 1; UI.toast("%s: up your sleeve" % nm, UI.TEAL); Au.play("whoosh")
		if w.in_key in ["costless", "phones", "brown", "clothes"] and randf() < .25: G.commit("Shoplifting", .4, false)
	elif seen > .5 or randf() < .6: return 2
	else: UI.toast("Somebody looked round. You put it back.", UI.MUTE); return 1
	return 0
func caught(price: float) -> void:
	Au.play("no"); var i := await UI.talk("STAFF", [["Excuse me. That isn't yours.", "Are you going to pay for that?", "Turn your pockets out, please."].pick_random()], {col = UI.CORAL, choices = ["Pay for it, and say sorry", "Talk your way out", "Run"]})
	coat = 0
	match i:
		0: if G.pay(price * 1.0): UI.toast("Paid. Barely looked you in the eye.", UI.MUTE)
		1:
			if randf() < .30 + G.lvl("charisma") * .015: G.add_xp("charisma", 40); UI.toast("They let it go. This once.", UI.TEAL)
			else: basket = {}; w.report("Shoplifting", 1.0, 9.0); await w.go_out()
		_: basket = {}; G.add_xp("fitness", 20); await w.go_out() # the basket hits the floor; w.report("Shoplifting", 1.2, 7.0)

# ---------------------------------------------------------------- the supermarket: aisle by aisle, then the till
func _key(k: String) -> Dictionary: ## what a basket line is
	if k.begins_with("g:"): return picked[k]
	var a := k.get_slice(":", 0); var b := k.get_slice(":", 1)
	if a == "i": var q: Array = Pantry.ING[b]; return {t = q[0], price = q[1], m = q[4], n = q[2]}
	if a == "k": var q: Array = Pantry.KIT[b]; return {t = q[0], price = q[1], m = q[2], n = 1}
	if a == "b": var q: Array = Pantry.BOOKS[b]; return {t = q[0], price = q[1], m = q[2], n = 1}
	var q: Array = Wares.EXTRA[b]; return {t = q[0], price = q[1], m = q[2], n = 1}
func total() -> float:
	var s := 0.0
	for k in basket: s += float(_key(k).price) * int(basket[k])
	return snappedf(s * (.75 if G.s.friends.priya[0] >= 4 and w.in_key == "costless" else 1.0), .01)
func count() -> int:
	var n := 0
	for k in basket: n += int(basket[k])
	return n
func aisle(a: String) -> void:
	var s := Store.open(Pantry.AISLES.get(a, a), "Tap once to look, twice for the basket", UI.TEAL); var at := 0; var ks := []
	for k in Pantry.ING: if Pantry.ING[k][3] == a: ks.append("i:" + k)
	for k in Wares.EXTRA: if Wares.EXTRA[k][4] == a: ks.append("x:" + k)
	if a == "home":
		for k in Pantry.SOLD.costless: ks.append("k:" + k)
		ks.append("b:pan6")
	while true:
		var it := []
		for k: String in ks:
			var q := _key(k); var id := k.get_slice(":", 1); var kind := k[0]; var got: int = int(Pantry.box().get(id, 0)) if kind == "i" else 0; var own: bool = (kind == "k" and id in Pantry.kit()) or (kind == "b" and id in G.s.get("books", []))
			var tg: Array = ["%d goes" % q.n if q.n > 1 else "one go"] if kind == "i" else (Wares.tags(Wares.EXTRA[id][3]) if kind == "x" else ["for the kitchen"]); if got > 0: tg.append("%d at home" % got)
			it.append({t = q.t, sub = _uses(id) if kind == "i" else (Pantry.KIT[id][3] if kind == "k" else (Pantry.BOOKS[id][3] if kind == "b" else "")), info = _uses(id, 4) if kind == "i" else "", m = q.m, right = "YOURS" if own else G.gbp(q.price), n = int(basket.get(k, 0)), tags = tg, off = own})
		var i := await s.pick(it, {at = at, verb = "INTO THE BASKET", leave = "BACK", foot = "Basket: %d things, %s" % [count(), G.gbp(total())] if count() > 0 else "Your basket is empty", more = ["PUT ONE BACK", "UP YOUR SLEEVE"]})
		if i == -1: break
		at = s.at if i < 0 else i; var k: String = ks[clampi(at, 0, ks.size() - 1)]
		if i == -2:
			if int(basket.get(k, 0)) > 0: basket[k] -= 1; Au.play("tick")
			if int(basket.get(k, 0)) <= 0: basket.erase(k)
		elif i == -3:
			var q := _key(k); var r := nick(q.t, q.price)
			if r == 0: _bag(k, 1)
			elif r == 2: s.shut(); await caught(q.price); return
		else: basket[k] = int(basket.get(k, 0)) + 1; Au.play("tick")
	s.shut()
static func _cap(q: String) -> String: return q.left(1).to_upper() + q.substr(1)
static func _uses(id: String, n := 2) -> String: ## which dishes he knows it goes in
	var l := []
	for r in Pantry.R: if Pantry.known(r) and Pantry.R[r][1].has(id): l.append((Pantry.R[r][0] as String).to_lower())
	return "" if l.is_empty() else "For " + ", ".join(l.slice(0, n)) + (" and more" if l.size() > n else "")
func _bag(k: String, n: int) -> void:
	if k.begins_with("g:"):
		for i in n: _keep(picked[k])
		return
	var id := k.get_slice(":", 1)
	match k[0]:
		"i": Pantry.add(id, n); G.s.flags.shopped = 1
		"k": if not id in Pantry.kit(): Pantry.kit().append(id)
		"b":
			var b: Array = G.s.get("books", []); G.s.books = b
			if not id in b: b.append(id)
		"x": var q: Dictionary = G.s.get("snacks", {}); q[id] = int(q.get(id, 0)) + n; G.s.snacks = q
func till() -> void:
	if count() == 0: await UI.note("The till", "Your basket's empty. Walk up to a shelf and pick what you need: dairy is at the back, tins and baking are in the middle aisles, fruit and veg is by the window."); return
	while true:
		var it := []; var ks := basket.keys()
		for k in ks: var q := _key(k); it.append({t = q.t, sub = "", right = G.gbp(q.price * basket[k]), m = q.m, n = int(basket[k]), verb = "PUT ONE BACK"})
		var s := Store.open("The till", "%d things in the basket" % count(), UI.TEAL); var i := await s.pick(it, {rack = false, leave = "KEEP SHOPPING", foot = "To pay: " + G.gbp(total()), more = ["PAY " + G.gbp(total())]}); s.shut()
		if i == -1: return
		if i == -2:
			if await pay_up(): return
		elif i >= 0 and i < ks.size():
			basket[ks[i]] -= 1; if basket[ks[i]] <= 0: basket.erase(ks[i])
			if count() == 0: return
func pay_up() -> bool:
	var t := total(); if not G.pay(t): Au.play("no"); return false
	Au.play("beep")
	if count() == 1 and w.in_key != "costless": # one thing: no bag, thanks. Food goes straight down
		var one: Dictionary = picked[basket.keys()[0]]; basket = {}
		if _food(one): take(one); await eat(one.m, one.t, 8)
		else: _home([["-", 1]], t); _keep(one)
		G.check_goals(); return true
	_home(_lines(), t)
	for k in basket: _bag(k, int(basket[k]))
	basket = {}; G.advance(6); G.add_xp("retail", 5); UI.toast("Paid %s. It's all in the bag for home." % G.gbp(t), UI.TEAL); G.check_goals(); return true
## Heading for the door with things he has not paid for. True if he can go.
func at_door() -> bool:
	if count() == 0: coat = 0; return true
	var i := await UI.menu("You haven't paid", [{t = "GO TO THE TILL", sub = "%s for %d things" % [G.gbp(total()), count()]}, {t = "PUT IT ALL BACK", sub = "Leave with nothing"}, {t = "WALK OUT WITH IT", sub = "The more you take, the more it shows", col = UI.CORAL}], {hue = UI.TEAL})
	match i:
		0: await till(); return false
		1: basket = {}; return true
		2:
			var seen := eyes(); var n := count(); var p := clampf(.14 + n * .05 + seen * .30 - G.lvl("stealth") * .010 - Perk.p("pi_sleeve", .08), .05, .96); var t := total(); G.add_xp("stealth", 20 + n * 4)
			if randf() < p: basket = {}; await caught(t); return false
			_home(_lines(), t)
			for k in basket: _bag(k, int(basket[k]))
			basket = {}; G.commit("Shoplifting", .6, false); UI.toast("Out of the door. Keep walking.", UI.TEAL); return true
	return false

# ---------------------------------------------------------------- shelves you can walk up to, in every shop that has them
const SELF := ["offie", "vape", "hardware", "news", "books", "music", "toys", "sweets", "antiques", "surf", "camping", "chemist", "grocer", "flowers", "pets", "chandler", "shoes", "bakery"]
var picked := {} ## "g:Name" -> the line it came from
static func _food(r: Dictionary) -> bool: var e: Dictionary = r.get("e", {}); return e.has("h") and not e.has("meals") and not Wares.PACK.has(r.t)
static func shelved(r: Dictionary) -> bool: return float(r.price) > 0.0 and not r.has("furn") and not r.get("own", false) and not (r.m as String).contains(":") and not r.get("e", {}).has("mins")
func rows(k: String) -> Array: return _stock(k).filter(Trading.shelved)
func _lines() -> Array: return basket.keys().map(func(k): return [k if not (k as String).begins_with("g:") else "-", int(basket[k])])
func _home(l: Array, t: float) -> void: Carry.got(w.in_key, l, t)
func _keep(r: Dictionary) -> void: ## his now. Food waits in his bag until he fancies it; everything else goes where it always goes
	if _food(r): var b: Array = G.s.get("treats", []); b.append([r.t, r.m, r.e]); G.s.treats = b
	else: take(r)
## a = "2/3": the second shelf of three
func rack(a: String) -> void:
	var k := w.in_key; var all := rows(k); var i0 := int(a.get_slice("/", 0)); var of := maxi(1, int(a.get_slice("/", 1))); var l := []
	for j in all.size(): if j % of == i0: l.append(all[j])
	if l.is_empty(): UI.toast("You've had the last of what was on here.", UI.MUTE); return
	var s := Store.open(_here(k), "Tap once to look, twice for the basket", hue(k)); var at := 0
	while true:
		var it := []
		for r in l: it.append({t = r.t, sub = r.get("sub", ""), info = r.get("info", ""), m = r.m, right = G.gbp(r.price), n = int(basket.get("g:" + str(r.t), 0)), tags = r.get("tags", Wares.tags(r.get("e", {})))})
		var i := await s.pick(it, {at = at, verb = "INTO THE BASKET", leave = "BACK", foot = "Basket: %d things, %s. Pay at the counter" % [count(), G.gbp(total())] if count() > 0 else "Your basket is empty", more = ["PUT ONE BACK", "UP YOUR SLEEVE"]})
		if i == -1: break
		at = clampi(s.at if i < 0 else i, 0, l.size() - 1); var r: Dictionary = l[at]; var id := "g:" + str(r.t); picked[id] = r; var one: bool = r.has("gear") or r.has("kit") or r.has("book") or r.get("e", {}).has("inv") or r.get("e", {}).has("flag")
		if i == -2:
			if int(basket.get(id, 0)) > 0: basket[id] -= 1; Au.play("tick")
			if int(basket.get(id, 0)) <= 0: basket.erase(id)
		elif i == -3:
			var res := nick(r.t, r.price)
			if res == 0:
				_keep(r)
				if one: l.erase(r)
			elif res == 2: s.shut(); await caught(r.price); return
			if l.is_empty(): break
		elif one and int(basket.get(id, 0)) > 0: UI.toast("One of those will do you.", UI.MUTE)
		elif count() >= 20: UI.toast("The basket's full. So are your arms.", UI.MUTE)
		else: basket[id] = int(basket.get(id, 0)) + 1; Au.play("tick")
	s.shut()

# ---------------------------------------------------------------- big things for the house
const STOCK := {white = [["ck_new", "wm_new", "td_new", "dw_new", "ff_new", "ff_us"], "Cookers, washers, fridges, and small things with plugs"], brown = [["tv_unit", "tvstage", "tv2", "gb_pip", "gb_tide", "gb_loom", "hifi", "record", "console"], "Tellies, sound, and leads for all of it"], diy = [["shelf_cu", "ladders", "airer", "ironb", "coffee_c", "table_s", "lamp", "lamp_c", "shelf", "hoover"], "Flat-packed. The missing screw is extra"]}
const USED := ["gb_pip", "gb_tide", "sofa", "sofa_3", "arm", "arm_w", "bean", "bed1", "bed2", "bed_iron", "coffee_w", "table", "table_s", "drawers", "wardrobe", "shelf", "tv1", "tv_unit", "record", "guitar", "desk", "rug", "rug_r", "lamp", "hallt", "trunk", "ck_new", "wm_new", "td_new", "ff_new", "sidet", "pouffe", "hoover"]
const WORN := ["One owner, no pets", "Bit of a wobble", "Smells faintly of toast", "Scratch on the back, nobody will see", "Works, we plugged it in", "Barely used", "Older than you are", "Somebody loved this"]
func goods(k: String) -> void:
	if count() > 0: await till(); return
	if k == "furniture": await showroom(); return
	if k == "secondhand":
		var wy := await UI.menu(_here(k), [{t = "BUY", sub = "What's on the floor today"}, {t = "SELL", sub = "Cash for nearly anything that works"}], {hue = UI.TEAL}); if wy < 0: return
		if wy == 1: await Goods.counter(w, "Cash for goods", .68, false, UI.TEAL); return
	if k in ["secondhand", "charity"]:
		var r := RandomNumberGenerator.new(); r.seed = hash([k, w.in_place.get("n", 0), G.s.day]); var l := []; var pool := USED.duplicate(); if k == "charity": pool = pool.filter(func(q): return DB.FURN[q][1] < 260)
		for i in (9 if k == "secondhand" else 4): var q: String = pool.pop_at(r.randi() % pool.size()); l.append(["f", q, r.randf_range(.28, .48) if k == "secondhand" else r.randf_range(.18, .32), WORN[r.randi() % WORN.size()]])
		if k == "charity":
			var ck: Array = Pantry.SOLD.charity.duplicate()
			for i in 3: l.append(["k", ck.pop_at(r.randi() % ck.size()), .4, ""])
			var bk: Array = Pantry.BOOKS.keys(); l.append(["b", bk[r.randi() % bk.size()], .3, ""])
			for q in [["Jigsaw, one piece missing", 2.0, "jigsaw", {mins = 60, so = 1, e = 4}], ["Box of odds and ends", 6.0, "odds", {flip = 9}], ["Paperback, creased", 1.0, "book7", {mins = 60, e = 4, xp = {academics = 15}}], ["Somebody's old records", 4.0, "lp5", {flip = 7}]]: l.append(["g", q])
		if k == "secondhand": for q in Rigs.GAME: if int(Rigs.GAME[q][1]) > 0 and r.randf() < .5: l.append(["d", q, r.randf_range(.35, .6)])
		await sell(_here(k), "New in today. Gone tomorrow." if k == "secondhand" else "Every penny helps somebody.", UI.TEAL, func() -> Array:
			var o := []
			for q in l:
				match q[0]:
					"f": o.append(_furn(q[1], q[2], q[3]))
					"d": var x := _disc(q[1], q[2]); x.sub = "Second-hand. " + x.sub; o.append(x)
					"k": var x := _kit(q[1], q[2]); x.sub = "Second-hand. Washed, twice"; o.append(x)
					"b": var x := _book(q[1]); x.price = snappedf(x.price * q[2], .5); x.sub = "A few gravy stains on the good pages"; o.append(x)
					"g": o.append({t = q[1][0], price = q[1][1], sub = "", m = q[1][2], e = q[1][3]})
			return o)
		return
	var st: Array = STOCK.get(k, STOCK.diy)
	await sell(_here(k), st[1], UI.BLUE, func() -> Array:
		var o: Array = (st[0] as Array).map(func(q): return _furn(q, 1.0, ""))
		if Pantry.SOLD.has(k):
			for q in Pantry.SOLD[k]: o.append(_kit(q))
		if k == "brown": for q in Rigs.GAME: if int(Rigs.GAME[q][1]) > 0: o.append(_disc(q, 1.0))
		if k == "brown": o.append({t = "Headphones", price = 45.0, sub = "The world goes quiet", m = "headphones", e = {inv = "headphones"}, own = G.s.inv.has("headphones")})
		if k == "diy": o.append({t = DB.GEAR.crowbar[0], price = DB.GEAR.crowbar[1], sub = "For crates. Mostly crates", m = "crowbar", gear = "crowbar", own = G.s.inv.has("crowbar"), tags = ["to keep"]})
		if k == "diy": o.append({t = "Toolbox", price = 32.0, sub = "Repairs go better with the right spanner", m = "toolbox", e = {inv = "toolbox"}, own = G.s.inv.has("toolbox")}); o.append({t = "Tin of paint", price = 18.0, sub = "Harbour blue. Goes on grey, dries blue", m = "paintt", e = {xp = {repair = 25}, mins = 40}})
		return o)
func showroom() -> void:
	while true:
		var it := Deco.CATS.map(func(q): return {t = q[0], sub = q[1]}); var i := await UI.menu("Beds & Beyond Repair" if w.in_place.get("name", "") == "" else str(w.in_place.name), it, {hue = UI.BLUE, sub = "Pick a corner of the showroom. We deliver, or you carry"}); if i < 0: return
		var ks: Array = Deco.keys_in(i); await sell(it[i].t, it[i].sub, UI.BLUE, func() -> Array: return ks.map(func(q): return _furn(q)), {nick = false})
func donate() -> void:
	var it := []; var ks := []
	for k in G.s.boxed: if int(G.s.boxed[k]) > 0: ks.append(["b", k]); it.append({t = DB.FURN[k][0], sub = "In a box at home"})
	for k in Wares.EXTRA: if int(G.s.get("snacks", {}).get(k, 0)) > 0: ks.append(["s", k]); it.append({t = Wares.EXTRA[k][0], sub = "In your bag"})
	it.append({t = "FIVE POUNDS IN THE TIN", right = "£5"}); ks.append(["m", ""])
	var i := await UI.menu("Donate", it, {hue = UI.TEAL, sub = "Good for the town, and people notice"}); if i < 0: return
	match ks[i][0]:
		"b": G.s.boxed[ks[i][1]] -= 1; if G.s.boxed[ks[i][1]] <= 0: G.s.boxed.erase(ks[i][1])
		"s": G.s.snacks[ks[i][1]] -= 1
		"m": if not G.pay(5): return
	G.add_xp("charisma", 35); G.s.needs.social = minf(100, G.s.needs.social + 8); UI.toast("\"Oh, that's lovely. Thank you.\"", UI.TEAL)
func value() -> void:
	if (G.s.flips as Array).is_empty(): await UI.talk("DEALER", ["Bring me something old, or odd, or both, and I'll tell you what it's worth.", "Charity shops, car boots, dead people's lofts. That's where it all comes from."], {col = UI.BLUE}); return
	await Ads.sell(1.12)
func sellfurn() -> void:
	while true:
		var ks: Array = G.s.boxed.keys().filter(func(k): return int(G.s.boxed[k]) > 0)
		if ks.is_empty(): await UI.note("Nothing to sell", "Put something away at home first: tap DECORATE, pick it, then PUT AWAY. Boxed things can be sold here."); return
		var i := await UI.menu("What have you got?", ks.map(func(k): return {t = DB.FURN[k][0], sub = "%d boxed up at home" % int(G.s.boxed[k]), right = G.gbp(snappedf(DB.FURN[k][1] * .38, 1))}), {hue = UI.TEAL, sub = "We collect."}); if i < 0: return
		G.earn(snappedf(DB.FURN[ks[i]][1] * .38, 1)); G.s.boxed[ks[i]] -= 1; if G.s.boxed[ks[i]] <= 0: G.s.boxed.erase(ks[i])
		G.add_xp("business", 20)
func phones() -> void:
	var P := Bills.PHONES; var s := Store.open("Phone Home", "New, used, and dropped in a toilet once", UI.BLUE)
	while true:
		var it := []; var ks := []; var mine: Array = G.s.get("phones", [int(G.s.phone)])
		for n in P.size():
			var got := n in mine or n == 0; it.append({t = P[n][0], sub = P[n][1], m = P[n][3], right = ("IN YOUR HAND" if n == int(G.s.phone) else "YOURS") if got else G.gbp(P[n][2]), off = n == int(G.s.phone), tick = n == int(G.s.phone), tags = ["%d hours" % int(P[n][4]) if P[n][4] < 100 else "a week's battery"] + ([["brick"], ["smartphone"], ["smartphone", "good camera"], ["smartphone", "folds open"]][P[n][7]] as Array)}); ks.append(n)
		var ck: int = G.s.get("crack", 0); var fx := 30.0 + float(Bills.phone()[2]) * .08; if Bills.smart(): it.append({t = "New screen", sub = "Twenty minutes while you wait" if ck > 0 else "Yours hasn't got a mark on it", m = Bills.phone()[3], right = G.gbp(snappedf(fx, 1)) if ck > 0 else "", off = ck == 0, tags = ["repair"]}); ks.append(-1)
		var lk := int(G.s.loot.get("phone", 0)); if lk > 0: it.append({t = "Take a lock off", sub = "%d to do. Done properly, and nobody rings anybody" % lk, m = "phone2", right = G.gbp(60), tags = ["safe", "twenty minutes"]}); ks.append(-2)
		var i := await s.pick(it, {buy = true, at = ks.find(-1) if ck > 0 else mini(int(G.s.phone) + 1, P.size() - 1)}); if i < 0: break
		match ks[i]:
			-2: if G.pay(60): Goods.opened(); Au.play("good"); G.advance(20); UI.toast("\"Forgot your PIN, did you? Happens a lot.\"", UI.TEAL); await Goods.keep()
			-1: if G.pay(snappedf(fx, 1)): G.s.crack = 0; Au.play("good"); G.advance(20); UI.toast("Good as new. Don't drop it on the way out", UI.TEAL)
			_:
				var n: int = ks[i]; var had: bool = n in mine or n == 0; if not had and not G.pay(P[n][2]): continue
				if not had: mine.append(n)
				if not int(G.s.phone) in mine: mine.append(int(G.s.phone))
				G.s.phones = mine; G.s.phone = n; G.s.crack = 0; G.s.batt = 100.0; Au.play("good"); s.shut(); await UI.splash("New phone" if not had else "Swapped over", P[n][0], UI.TEAL, 2.0); return
	s.shut()
func bikes() -> void:
	const P := [["bike", 125, "Steady, quiet, never needs charging"], ["scoot", 330, "No pedalling. Quick off the mark"], ["bike2", 480, "The fastest thing here without a number plate"]]
	var s := Store.open(_here("cycles"), "We take your old one in part exchange", UI.TEAL)
	while true:
		var own: Dictionary = G.s.ride; var off := 0.0; var it := []
		for q in P: if q[0] == own.get("k", ""): off = q[1] * .4
		for q in P: it.append({t = Rides.KIND[q[0]][0], sub = q[2], m = "bike:" + str(q[0]), right = "YOURS" if own.get("k", "") == q[0] else G.gbp(q[1] - off), off = own.get("k", "") == q[0], tags = ["%d mph flat out" % int(Rides.KIND[q[0]][2] * 2.24)]})
		var hm: bool = G.s.inv.has("helmet"); it.append({t = "Helmet", sub = "For the inside of your head", m = "helmet", right = "YOURS" if hm else G.gbp(28), off = hm, tags = ["softer landings"]})
		var lk: bool = G.s.inv.has("bikelock"); it.append({t = "D-lock", sub = "Goes on by itself when you park", m = "fixit", right = "YOURS" if lk else G.gbp(32), off = lk, tags = ["keeps thieves off"]})
		var ok: String = own.get("k", ""); var fee: float = {bike = 15.0, bike2 = 28.0, scoot = 34.0}.get(ok, 0.0); it.append({t = "Service", sub = "New cables, true wheels, a drop of oil" if fee > 0 else ("They looked at yours and shook their heads" if ok == "wreck" else "Bring a bike, and they'll look after it"), m = "bike:" + (ok if fee > 0 else "bike"), right = G.gbp(fee) if fee > 0 else "-", off = fee <= 0.0 or w.rides.cond() > .97, tags = ["%d%% wear" % int((1.0 - w.rides.cond()) * 100)] if fee > 0 else []})
		var i := await s.pick(it, {buy = true}); if i < 0: break
		if i == P.size() + 1:
			if G.pay(32): G.s.inv.bikelock = 1; Au.play("tick"); UI.toast("It goes on by itself whenever you park.", UI.TEAL)
		elif i == P.size() + 2:
			if G.pay(fee): own.m = 0.0; own.st = 0; own.erase("broke"); w.rides.refresh(); Au.play("good"); G.advance(30); UI.toast("Quiet as a mouse.", UI.TEAL)
		elif i == P.size():
			if G.pay(28): G.s.inv.helmet = 1
		elif i < P.size() and G.pay(P[i][1] - off):
			s.shut(); var o: Vector3 = w.in_place.get("out", Vector3.FORWARD); var p: Vector3 = w.in_place.pos + o * 1.5 + Vector3(-o.z, 0, o.x) * 1.4; Rides.give(P[i][0], p); w.rides.refresh(); G.check_goals()
			await UI.note("It's yours", "The %s is parked outside. Walk up to it and tap GET ON. It stays wherever you leave it." % (Rides.KIND[P[i][0]][0] as String).to_lower()); return
	s.shut()

# ---------------------------------------------------------------- small things to do at a counter
func lesson(title: String, info: String, price: float, mins: float, xp: Dictionary, after: String, needs := {}) -> void:
	var key := "did_" + title.to_lower().replace(" ", "_"); if int(G.s.flags.get(key, -9)) == int(G.s.day): UI.toast("Once a day is plenty.", UI.MUTE); return
	if not await UI.yes(title, info, "%s, GO ON" % G.gbp(price), "ANOTHER TIME") or not G.pay(price): return
	G.s.flags[key] = int(G.s.day); await UI.pass_time(title, mins, needs)
	for k in xp: G.add_xp(k, xp[k])
	UI.toast(after, UI.TEAL)
func sit(t: String, mins: float, xp: Dictionary, needs := {}) -> void:
	if int(G.s.flags.get("sat", -9)) == int(G.s.day) * 24 + int(G.h()): UI.toast("Your legs have gone to sleep. Walk about a bit.", UI.MUTE); return
	G.s.flags.sat = int(G.s.day) * 24 + int(G.h()); await UI.pass_time(t, mins, needs)
	for k in xp: G.add_xp(k, xp[k])
func eyetest() -> void:
	if G.s.flags.has("specs"): UI.toast("Nothing's changed since last time. Good.", UI.TEAL); return
	if not await UI.yes("Eye test", "Twenty minutes. Reading glasses would be £45 if you need them, less today.", "£15, SIT DOWN", "NOT TODAY") or not G.pay(15): return
	var sc := await Mini.play("memory", {title = "Read the letters"}); await UI.pass_time("Is it better with one, or with two?", 20)
	if await UI.yes("Reading glasses", "\"A little help for close work. You'll find studying easier.\"", "£25, YES PLEASE", "NO THANKS") and G.pay(25): G.s.flags.specs = 1; UI.toast("Reading glasses: study counts for more", UI.TEAL)
	elif sc > .7: UI.toast("Better than most pilots.", UI.TEAL)
func ache() -> void:
	if int(G.s.flags.get("ached", -9)) == int(G.s.day): await UI.talk("CHEMIST", ["I'd give it a day, then come back and tell me."], {col = UI.TEAL}); return
	G.s.flags.ached = int(G.s.day); G.add_xp("medicine", 25)
	if G.s.hp > 90: await UI.talk("CHEMIST", ["There's nothing wrong with you that a good night's sleep won't fix."], {col = UI.TEAL}); return
	await UI.talk("CHEMIST", ["Does it hurt when I do this? Then I won't do that.", "Rub this in twice a day. No charge, it's a sample."], {col = UI.TEAL}); G.s.hp = minf(100, G.s.hp + 14); UI.toast("A bit better already.", UI.TEAL)
func darts() -> void:
	var i := await UI.menu("Darts", [{t = "FOR FUN", sub = "Nobody's keeping score. Everybody's keeping score"}, {t = "LOSER BUYS THE ROUND", sub = "Win £10 or lose £10", right = "£10", off = not G.can_pay(10)}], {hue = UI.BLUE}); if i < 0: return
	var sc := await Mini.play("lock", {rounds = 3, title = "Three darts", zone = .30}); G.advance(20); G.s.needs.social = minf(100, G.s.needs.social + 12); G.add_xp("gambling", 12)
	if i == 1:
		if sc > .5: G.earn(10); UI.toast("Double top. Drinks are on them.", UI.TEAL)
		else: G.pay(10); UI.toast("The wall counts as nothing, apparently.", UI.CORAL)
const RUNNERS := ["Mother's Kettle", "Low Tide", "Bin Day", "Second Helping", "Grey Heron", "Nine Lives", "Whistling Kate", "Slow News", "Copper Beech", "Mind The Step", "Late Again", "Harbour Master"]
func bets() -> void:
	while true:
		var r := RandomNumberGenerator.new(); r.seed = hash([G.s.day, int(G.s.min / 10)]); var nm := RUNNERS.duplicate(); var l := []; var od := [2.0, 3.0, 5.0, 8.0, 14.0]
		for q in od: l.append([nm.pop_at(r.randi() % nm.size()), q])
		var i := await UI.menu("The %s at Chepstow" % G.clock(), l.map(func(q): return {t = q[0], sub = "Favourite" if q[1] < 2.5 else "", right = "%d to 1" % int(q[1] - 1) if q[1] > 2 else "Evens"}), {hue = UI.BLUE, sub = "Five runners. Cash %s" % G.gbp(G.s.cash)}); if i < 0: return
		var st := [2, 5, 20, 50]; var j := await UI.menu("How much on %s?" % l[i][0], st.map(func(q): return {t = "£%d" % q, right = "wins " + G.gbp(q * l[i][1]), off = not G.can_pay(q)}), {hue = UI.BLUE, w = .5}); if j < 0: continue
		if not G.pay(st[j]): continue
		var x := randf() * 1.10; var win := -1; var acc := 0.0 # the shop keeps about a tenth
		for q in 5:
			acc += 1.0 / l[q][1] * .92
			if x < acc: win = q; break
		if win < 0: win = (i + 1 + randi() % 4) % 5
		await UI.pass_time("They're off", 8, {}); G.add_xp("gambling", 10 + st[j] * .5); G.s.stats.casino = float(G.s.stats.get("casino", 0.0)) + (st[j] * l[i][1] - st[j] if win == i else -st[j])
		if win == i: G.earn(st[j] * l[i][1]); Au.play("good"); await UI.splash(l[i][0], "Wins by a nose. %s back" % G.gbp(st[j] * l[i][1]), UI.TEAL, 1.8)
		else: UI.toast("%s wins it. Yours is still thinking about the first fence." % l[win][0], UI.CORAL)
func scrabble() -> void:
	if int(G.s.flags.get("scrab", -9)) == int(G.s.day): await UI.pass_time("Another look behind the boxes", 5); UI.toast(["Dust, and a spider who pays no rent.", "A pen. It doesn't work. You put it back.", "Nothing new since this morning.", "One glove. Always the one."].pick_random(), UI.MUTE); return
	G.s.flags.scrab = int(G.s.day); await UI.pass_time("Looking behind the boxes", 10)
	match randi() % 5:
		0: G.earn(randi_range(2, 14)); UI.toast("Loose change down the skirting board.", UI.TEAL)
		1: G.s.flips = G.s.get("flips", []) + [["Dusty old shop sign", float(randi_range(8, 60))]]; UI.toast("An old enamel sign. Somebody will want that.", UI.ACID)
		2: Pantry.kit(); Pantry.give({tea = 10}); UI.toast("Half a box of tea bags. Still good.", UI.TEAL)
		_: UI.toast("A mouse, and the mouse's opinion of you.", UI.MUTE)
func vanwork() -> void:
	if int(G.s.flags.get("vanned", -9)) == int(G.s.day): UI.toast("Back tomorrow. Your arms agree.", UI.MUTE); return
	if G.h() > 11: UI.toast("The vans go out before eleven.", UI.MUTE); return
	if not await UI.yes("A day on the vans", "Carrying other people's sofas until five. £78, cash, and your back will know about it.", "I'M IN", "NOT TODAY"): return
	G.s.flags.vanned = int(G.s.day); var sc := await Mini.play("lock", {rounds = 4, title = "Round the bend in the stairs", zone = .28}); await UI.pass_time("Up the stairs, down the stairs", maxf(120, 17 * 60 - G.s.min), {energy = -7.0, hunger = -5.0, hygiene = -5.0}); G.earn(78 + int(sc * 22)); G.add_xp("strength", 120); G.add_xp("driving", 40); UI.toast("Paid, and a tenner's tip." if sc > .6 else "Paid. One lamp short.", UI.TEAL)
func auction() -> void:
	if G.weekday() != 5 and int(G.s.flags.get("auct", -9)) == int(G.s.day): UI.toast("Nothing else under the hammer today.", UI.MUTE); return
	var bid := float(randi_range(4, 14) * 10); var worth: float = bid * [.3, .5, .9, 1.4, 2.2, 3.4].pick_random(); G.s.flags.auct = int(G.s.day)
	await UI.talk("AUCTIONEER", ["Unit %d. The rent's not been paid since spring. What you can see is a mattress, a lamp and a lot of boxes." % randi_range(4, 190), "You can look from the door. You can't go in, and you can't touch."], {col = UI.BLUE})
	while true:
		var i := await UI.menu("The bidding's at %s" % G.gbp(bid), [{t = "BID " + G.gbp(bid + 10), off = not G.can_pay(bid + 10)}, {t = "WALK AWAY"}], {hue = UI.BLUE, w = .5}); if i != 0: UI.toast("Sold to the man in the hat.", UI.MUTE); return
		bid += 10
		if randf() < .42: break
		bid += 10 * randi_range(1, 2); UI.toast("%s from the back" % G.gbp(bid), UI.CORAL)
	if not G.pay(bid): return
	await UI.pass_time("Opening the boxes", 40); var n := randi_range(2, 4); var nms := ["Box of comics", "Old camera", "Silver teapot", "Brass telescope", "Case of vinyl", "Model railway", "Wedding china", "Signed cricket ball", "Mystery key, labelled 'no'"]; nms.shuffle()
	for q in n: G.s.flips = G.s.get("flips", []) + [[nms[q], snappedf(worth / n * randf_range(.6, 1.4), 1)]]
	if randf() < .5: Haul.home(USED[randi() % USED.size()]); UI.toast("And something for the house", UI.TEAL)
	await UI.note("Under the dust sheet", "%d things worth selling on. Try the antiques shop, the pawnbroker's, or SwapShop." % n, UI.TEAL)
func unit31() -> void:
	await UI.talk("CLERK", ["Unit 31? Paid up until 2040, in cash, by nobody I ever met.", "Hums a bit, at night. I don't go down that corridor at night."], {col = UI.BLUE}); G.s.flags.unit31 = 1
func climbtower() -> void:
	await UI.pass_time("A hundred and fifty-three steps", 15, {energy = -10.0}); G.add_xp("fitness", 35); TownMap.mark(Vector3.ZERO, 900.0)
	await UI.splash("The top", "You can see the whole of Weymouth from up here", UI.TEAL, 2.4); UI.toast("Your map of the town is filled in", UI.TEAL)
## Any empty shop, any kind of business
func newbiz() -> void:
	var key := str(w.in_place.get("uid", "empty#0")); if G.s.biz.has(key): await acts.biz(key); return
	var ks: Array = Trades.T.keys().filter(func(k): return Trades.T[k].has("own") and not k in ["empty", "station", "lighthouse", "storage", "haulage"] and not (Trades.T[k].own as Array).is_empty()); var rent: float = Trades.T.empty.own[0]; ks.sort_custom(func(a, b): return Trades.T[a].own[1] < Trades.T[b].own[1])
	var i := await UI.menu("Open a business here", ks.map(func(k): var o: Array = Trades.T[k].own; return {t = Trades.label(k), sub = Trades.BLURB.get(k, "") if G.lvl("business") >= o[1] else "Needs Business level %d" % o[1], right = G.gbp(snappedf(rent + o[0] * .35, 50)), off = G.lvl("business") < o[1]}), {hue = UI.ACID, w = .66, sub = "Lease, fittings and first stock. Shut since spring, ready when you are"}); if i < 0: return
	var cost := snappedf(rent + Trades.T[ks[i]].own[0] * .35, 50); if not await UI.yes(Trades.label(ks[i]), "%s opens the doors. What it takes in a day is up to you." % G.gbp(cost), "SIGN THE LEASE", "NOT YET", UI.ACID) or not G.pay(cost): return
	G.s.biz[key] = {price = 1.0, staff = 1, ads = 0, upg = 0, launder = false, last = 0.0, total = 0.0, what = ks[i], name = "%s's %s" % [G.s.name, Trades.label(ks[i])]}; G.add_xp("business", 200); await UI.splash("Open for business", G.s.biz[key].name, UI.ACID, 2.2)

# ---------------------------------------------------------------- the kitchen
func fridge() -> void:
	while true:
		var it := []; var id := []; var b := Pantry.box(); var ks: Array = b.keys().filter(func(k): return int(b[k]) > 0 and Pantry.ING.has(k)); ks.sort_custom(func(a, c): return Pantry.AISLES.keys().find(Pantry.ING[a][3]) < Pantry.AISLES.keys().find(Pantry.ING[c][3]))
		if int(G.s.beer) > 0: it.append({t = "One beer", sub = "The only thing in there" if ks.is_empty() else "Still in there", m = "cola", verb = "DRINK IT", info = "Warm. The fridge might be on its way out too."}); id.append("beer")
		for k in G.s.get("tubs", {}): if int(G.s.tubs[k]) > 0: it.append({t = Pantry.R[k][0], sub = "Yesterday's, in a tub", m = "tub2", right = "x%d" % int(G.s.tubs[k]), verb = "WARM IT UP", tags = ["+%d food" % int(Pantry.R[k][4] * .9)]}); id.append("t:" + k)
		for k in G.s.get("snacks", {}): if int(G.s.snacks[k]) > 0 and Wares.EXTRA.has(k) and Wares.EXTRA[k][4] != "home": it.append({t = Wares.EXTRA[k][0], m = Wares.EXTRA[k][2], right = "x%d" % int(G.s.snacks[k]), verb = "HAVE IT", tags = Wares.tags(Wares.EXTRA[k][3])}); id.append("s:" + k)
		var tr: Array = G.s.get("treats", []); for j in tr.size(): it.append({t = tr[j][0], sub = "In your bag", m = tr[j][1], verb = "HAVE IT", tags = Wares.tags(tr[j][2])}); id.append("r:%d" % j)
		for k in ks: it.append({t = Pantry.ING[k][0], sub = _uses(k), info = _uses(k, 4), m = Pantry.ING[k][4], right = "%d left" % int(b[k]), verb = "COOK WITH IT"}); id.append("i:" + k)
		if it.is_empty(): it.append({t = "Nothing at all", sub = "One light bulb", m = "f:fridge_o", verb = "OH DEAR", info = "You need to do a food shop. Fresh & Save has everything."}); id.append("none")
		var s := Store.open("Fridge and cupboards", "You need to do a food shop." if ks.is_empty() else "%d kinds of thing to cook with" % ks.size(), UI.TEAL); var i := await s.pick(it, {fin = "fridge", foot = " ", leave = "CLOSE IT", more = ["COOK", "SHOP: MAP"]}); s.shut()
		if i == -1: return
		if i == -2: await kitchen(""); return
		if i == -3: var p: Vector3 = w.town.places.costless.pos; G.s.flags.wp = [p.x, p.z]; G.s.flags.gps = "own"; UI.toast("Fresh & Save is on your map", UI.TEAL); return
		var q: String = id[i]
		if q == "beer": G.s.beer = 0; await eat("cola", "beer", 12); UI.toast("Warm. The fridge might be on its way out too."); return
		if q.begins_with("t:"): await warm(q.substr(2)); return
		if q.begins_with("s:"): await snack(q.substr(2)); return
		if q.begins_with("r:"): var tr2: Array = G.s.treats[int(q.substr(2))]; G.s.treats.remove_at(int(q.substr(2))); have(tr2[2], tr2[0], tr2[1]); await eat(tr2[1], tr2[0]); return
		if q == "none": continue
		await kitchen(""); return
func snack(k: String) -> void:
	if int(G.s.get("snacks", {}).get(k, 0)) <= 0: return
	G.s.snacks[k] -= 1; have(Wares.EXTRA[k][3], Wares.EXTRA[k][0], Wares.EXTRA[k][2]); if Wares.EXTRA[k][3].has("h") or Wares.EXTRA[k][3].has("e"): await eat(Wares.EXTRA[k][2], k)
func warm(k: String) -> void: G.s.tubs[k] -= 1; Au.play("beep"); G.s.needs.hunger = minf(100, G.s.needs.hunger + Pantry.R[k][4] * .9); G.s.stats.meals += 1; await eat(Pantry.R[k][7], k, 10); UI.toast("Better the second day.", UI.TEAL)
func kitchen(_item: String) -> void:
	var f := Pantry.furn(); var at := 0
	while true:
		var ids: Array = Pantry.R.keys().filter(func(k): return Pantry.known(k)); var miss := {}; for k in ids: miss[k] = Pantry.lack(k, f)
		ids.sort_custom(func(a, b): var x: int = miss[a].size() + (50 if G.lvl("cooking") < Pantry.R[a][6] else 0); var y: int = miss[b].size() + (50 if G.lvl("cooking") < Pantry.R[b][6] else 0); return x < y if x != y else Pantry.R[a][4] > Pantry.R[b][4])
		var it := []
		for k in ids:
			var r: Array = Pantry.R[k]; var lo: bool = G.lvl("cooking") < r[6]; var need: Array = []
			for q in r[1]: need.append("%s%s" % ["%d " % r[1][q] if r[1][q] > 1 else "", (Pantry.ING[q][0] as String).to_lower()])
			it.append({t = r[0], sub = "Needs Cooking level %d" % r[6] if lo else ("Ready to cook" if miss[k].is_empty() else "Missing: " + ", ".join((miss[k] as Array).slice(0, 2)) + (" and %d more" % (miss[k].size() - 2) if miss[k].size() > 2 else "")), info = _cap(", ".join(need)) + ".", m = r[7], right = "%d min" % r[3], off = lo or not miss[k].is_empty(), tags = (["+%d food" % r[4]] if r[4] > 0 else ["for the cupboard"]) + (["%d for later" % r[9].left] if r.size() > 9 and r[9].has("left") else []) + (["a present"] if r.size() > 9 and r[9].has("gift") else [])})
		var got := Pantry.kit().map(func(k): return (Pantry.KIT[k][0] as String).to_lower()); var s := Store.open("Kitchen", "You've got: " + ", ".join(got.slice(0, 5)) + ("..." if got.size() > 5 else ""), UI.TEAL); var i := await s.pick(it, {at = at, verb = "COOK IT", foot = "Cooking level %d" % G.lvl("cooking"), more = ["TRY SOMETHING"]}); s.shut()
		if i == -1: return
		if i == -2:
			if await experiment(f): return
		elif i >= 0 and i < ids.size(): at = i; await cook(ids[i], f); return
func cook(id: String, f: Array, first := false) -> void:
	var r: Array = Pantry.R[id]; var x: Dictionary = r[9] if r.size() > 9 else {}
	for k in r[1]: Pantry.box()[k] = maxi(0, int(Pantry.box().get(k, 0)) - int(r[1][k]))
	var easy: bool = r[3] <= 6 or (r[2] as Array).is_empty(); var good := 0.0
	for k in f: if DB.FURN.has(k) and DB.FURN[k][4] == "cook": good = maxf(good, DB.FURN[k][5])
	var sc := 1.0 if easy else await Mini.play("fry", {rounds = 2 + int(r[6] > 10) + int(r[6] > 25), title = r[0], zone = clampf(.30 + good * .003 + (G.lvl("cooking") - r[6]) * .004 + Perk.p("ck_heat", .06), .16, .5)}); var k := .55 + sc * .5
	Bills.use("gas" if (r[2] as Array).any(func(q): return q in ["hob", "oven"]) else "electric", .05 + r[3] * .006)
	if not easy: await UI.pass_time("Cooking " + (r[0] as String).to_lower(), r[3])
	else: G.advance(r[3])
	G.add_xp("cooking", (12 + r[6] * 3 + r[1].size() * 6) * (.5 + sc * .8) * (1.6 if first else 1.0))
	if x.has("give"): Pantry.give(x.give); UI.toast("A loaf of your own. Eight slices for the cupboard.", UI.TEAL); return
	if x.has("gift") and await UI.yes(r[0], "It looks like something from a shop window. Keep it for somebody, or cut a slice?", "BOX IT UP", "CUT A SLICE"):
		var g: Dictionary = G.s.get("gifts", {}); g[x.gift] = int(g.get(x.gift, 0)) + 1; G.s.gifts = g; return
	if x.has("left"): Pantry.tub(id, int(x.left) + int(Perk.on("ck_batch")))
	G.s.needs.hunger = minf(100, G.s.needs.hunger + r[4] * k * Perk.w("ck_big", 1.2)); G.s.needs.energy = minf(100, G.s.needs.energy + x.get("e", 0)); G.s.hp = minf(100, G.s.hp + x.get("hp", 0) + r[4] * .1)
	if r[4] > 15: G.s.stats.meals += 1
	await eat(r[7], r[0], 10); UI.toast("%s. %s" % [r[0], ["A bit burnt at the edges.", "Not bad at all.", "You could charge for that."][clampi(int(sc * 3), 0, 2)]] + (" %d in the fridge for later." % x.left if x.has("left") else ""), UI.TEAL)
## Two to five things from the cupboard, one way of cooking them, and see
func experiment(f: Array) -> bool:
	var b := Pantry.box(); var ks: Array = b.keys().filter(func(k): return int(b[k]) > 0 and Pantry.ING.has(k)); if ks.size() < 2: await UI.note("Not much to try", "You need at least two different things in the cupboard."); return false
	var on := []; var s := Store.open("Try something", "Pick two to six things, then cook them and see", UI.TEAL); var at := 0
	while true:
		var i := await s.pick(ks.map(func(k): return {t = Pantry.ING[k][0], m = Pantry.ING[k][4], right = "%d left" % int(b[k]), tick = k in on, verb = "TAKE IT OUT" if k in on else "IN IT GOES"}), {at = at, foot = "In the pan: %d" % on.size(), more = ["COOK IT"]})
		if i == -1: s.shut(); return false
		if i == -2:
			if on.size() < 2: UI.toast("One thing isn't a recipe.", UI.MUTE); continue
			break
		at = i; if ks[i] in on: on.erase(ks[i])
		elif on.size() < 6: on.append(ks[i])
	s.shut(); var g := Pantry.guess(on, f); var id: String = g[0]
	if g[1] > .99 and not Pantry.known(id):
		var no: Array = []
		for t in Pantry.R[id][2]: if not Pantry.has(t, f): no.append(Pantry.tool_name(t))
		if not no.is_empty(): await UI.note("So close", "You're on to something. It wants %s, though." % " and ".join(no), UI.TEAL); return false
		if G.lvl("cooking") + 6 >= Pantry.R[id][6]:
			G.s.recipes = G.s.get("recipes", []) + [id]; await UI.splash("New recipe", Pantry.R[id][0], UI.TEAL, 2.0)
			if Pantry.lack(id, f).is_empty(): await cook(id, f, true); return true
			return false
	for k in on: b[k] = maxi(0, int(b[k]) - 1)
	await UI.pass_time("Seeing what happens", 25); G.add_xp("cooking", 18 + on.size() * 6); G.s.needs.hunger = minf(100, G.s.needs.hunger + 6 + on.size() * 3); await eat("mess", "that", 8)
	if g[1] >= .5 and not Pantry.known(id):
		var want: Array = Pantry.R[id][1].keys().filter(func(k): return not k in on); var ex := on.filter(func(k): return not Pantry.R[id][1].has(k)); UI.toast("Nearly something. " + ("It wanted %s." % (Pantry.ING[want[0]][0] as String).to_lower() if not want.is_empty() else "Less %s, maybe." % (Pantry.ING[ex[0]][0] as String).to_lower()), UI.TEAL)
	else: UI.toast(["It's food. Legally.", "Grey, but filling.", "You won't be writing that one down."].pick_random(), UI.MUTE)
	return true
