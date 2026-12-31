class_name Ads
extends RefCounted
## Second-hand things. The Weymouth Echo's small ads: dearer, checked, safe. SwapShop on a smartphone: cheaper, more of it, and now and then somebody who isn't selling anything.
const FOR_SALE := [ # name, usual price, what it is, words
	["Ladies' bicycle, one careful owner", 45, "ride:bike", "Basket included. Bell works. Brakes mostly."], ["Mountain bike, some rust", 35, "ride:bike", "Been in the shed since 2019."], ["Racing bike", 160, "ride:bike2", "Bought it, rode it twice, sold my knees."], ["Electric scooter", 190, "ride:scoot", "Charger included. Private land only, obviously."],
	["Single bed frame", 40, "furn:bed1", "Buyer collects. Bring a friend."], ["Two-seat sofa, no stains", 70, "furn:sofa", "Very few stains."], ["24-inch telly, works", 30, "tv", "Remote included, back missing."], ["Desk and old laptop", 120, "furn:desk", "Boots up if you're patient."], ["Acoustic guitar", 55, "furn:guitar", "Five strings. The sixth is a journey."], ["Bookshelf", 25, "furn:shelf", "Solid. Heavy. Third floor."], ["Weights bench", 90, "furn:weights", "Hardly used. You can guess why."], ["Exercise bike", 60, "furn:bike_x", "Excellent clothes rail."], ["Big plant", 12, "furn:plant", "Thrives on neglect."],
	["Smartphone, cracked corner", 85, "phone", "Unlocked. Honest."], ["Rare trading card, near mint", 40, "flip", "My mum nearly binned it."], ["Box of old trading cards", 25, "flip", "Haven't checked them. Not my thing."], ["Vintage games console", 60, "flip", "Tested and working."], ["Pip console, one sticky button", 75, "furn:gb_pip", "It's jam. It's definitely jam."], ["Tidebox 3, boxed", 240, "furn:gb_tide", "Girlfriend says it's her or this. Quick sale."], ["Old watch", 50, "flip", "It was my grandad's. I need the money."]]
const CARS := [["Corsair Nipper, runs", 620, "car:hatch", "Runs. That's the advert."], ["Pixie 1.0, one lady owner", 480, "car:city", "She was ninety. It has only seen the post office."], ["Baxter estate, dog included or not", 1150, "car:estate", "The dog is lovely. The boot smells of dog."], ["Tradesman 90, ladder rack", 1700, "car:van", "Ply lined. Some paint. All right, a lot of paint."], ["Baxter 320, spares or repair", 1400, "car:saloon", "Selling for my son. He doesn't know yet."]]
const CODED := [["'Gardening supplies', fast service", 55, "stash:green", "Very green. Smells of summer."], ["Cricket bat, for 'cricket'", 18, "gear:bat", "No questions. Good swing."], ["Phones 'repaired', evenings only", 0, "fixer", "From a van. Any phone, any lock. Tap for tonight's street."], ["Set of 'hobby' keys", 25, "gear:lockpick", "Opens things. For your hobby."]]
static func today(app: bool) -> Array:
	var key := "ads_app" if app else "ads_paper"; var a: Dictionary = G.s.get(key, {})
	if int(a.get("day", -1)) != int(G.s.day):
		var pool := FOR_SALE.duplicate()
		if app: pool = pool + CODED + CARS
		pool.shuffle(); var l := []
		if not app and G.s.ride.get("k", "") in ["", "wreck"]: l.append([FOR_SALE[0][0], 45, FOR_SALE[0][2], FOR_SALE[0][3]]) # there is always a bike in the paper until he has one
		for q in pool: if l.size() < (6 + 2 * Bills.grade() if app else 5) and not l.any(func(x): return x[0] == q[0]): l.append([q[0], snappedf(q[1] * randf_range(.7, 1.05) if app else q[1] * randf_range(.95, 1.25), 1), q[2], q[3]])
		a = {day = int(G.s.day), l = l}; G.s[key] = a
	return a.l
static func open(w: World, app: bool) -> void:
	while true:
		var l := today(app); var it := []
		for q in l: it.append({t = (q[0] as String).to_upper(), sub = q[3], right = G.gbp(q[1]) if q[1] > 0 else "", off = not G.can_pay(q[1])})
		if l.is_empty(): it.append({t = "NOTHING LEFT TODAY", off = true})
		var i := await UI.menu("SwapShop" if app else "Weymouth Echo", it, {hue = UI.TEAL if app else UI.NAVY.lightened(.2), sub = "Second-hand, near you. Meet in person, bring cash." if app else "Small ads. Every seller is checked by the paper.", w = .66})
		if i < 0 or l.is_empty(): return
		if l[i][2] == "fixer": var fp := w.fixer.spot(); G.s.flags.wp = [fp.x, fp.z]; G.s.flags.gps = "own"; await UI.note("Tonight", "%s, from five o'clock. It's marked on your map." % w.town.street_at(fp), UI.TEAL); continue
		if (l[i][2] as String).begins_with("car:") and not G.s.car.is_empty() and G.s.get("garage", []).size() >= 3: UI.toast("Nowhere left to keep another car.", UI.CORAL); continue
		if not await UI.yes(l[i][0], "%s\n%s. You'll meet the seller in town." % [l[i][3], G.gbp(l[i][1])], "ARRANGE TO MEET", "LEAVE IT"): continue
		var q: Array = l[i]; await UI.pass_time("Meeting the seller", 45)
		if randf() < (.13 if app else .015): # not a seller at all
			var j := await UI.talk("SELLER", ["Yeah, there's no %s, mate. Hand over the cash." % ("bike" if (q[2] as String).begins_with("ride") else "sale")], {look = Look.random(RandomNumberGenerator.new()), col = UI.CORAL, choices = ["Hand it over", "Fight back", "Run"]}); l.remove_at(i)
			if j == 0: var lost: float = minf(G.s.cash, q[1]); G.s.cash -= lost; UI.toast("Lost %s" % G.gbp(lost), UI.CORAL)
			elif j == 1 and randf() < .35 + G.lvl("brawling") * .015 + Perk.p("br_name", .15): UI.toast("They thought better of it.", UI.TEAL); G.add_xp("brawling", 40)
			elif j == 2 and randf() < .5 + G.lvl("fitness") * .012: UI.toast("You got away.", UI.TEAL); G.add_xp("fitness", 30)
			else: G.s.hp = maxf(12, G.s.hp - 30); var lost: float = minf(G.s.cash, q[1]); G.s.cash -= lost; UI.toast("They took %s and left you on the pavement." % G.gbp(lost), UI.CORAL)
			return
		if not G.pay(q[1]): continue
		l.remove_at(i); await got(w, q)
static func got(w: World, q: Array) -> void:
	var p := (q[2] as String).split(":"); Au.play("good")
	match p[0]:
		"ride": var at := w.outside_pos() + Vector3(1.2, 0, .6); Rides.give(p[1], at); w.rides.refresh(); await UI.note("Yours", "The %s is just outside. Walk up to it and tap GET ON." % (Rides.KIND[p[1]][0] as String).to_lower())
		"furn": var o: Dictionary = G.s.get("boxed", {}); o[p[1]] = int(o.get(p[1], 0)) + 1; G.s.boxed = o; await UI.note("Delivered", "It's waiting at your place. Tap DECORATE at home to put it where you want.")
		"tv": G.s.flags.telly = 1; UI.toast("A telly that works. Imagine that.", UI.TEAL)
		"phone": G.s.phone = maxi(int(G.s.get("phone", 0)), 1); G.s.crack = 1; G.s.crack_at = randi() % 1000; UI.toast("You've got a smartphone. New apps on your phone.", UI.TEAL)
		"flip": var v := snappedf(q[1] * [.4, .8, 1.3, 1.7, 2.6].pick_random(), 1); G.s.flips = G.s.get("flips", []) + [[q[0], v]]; UI.toast("Sell it at the pawnbroker's or on SwapShop. Could be worth more.", UI.ACID)
		"car":
			var c := Dealers.make("private", p[1], Car.COLS.pick_random(), randi()); c.faults = c.faults if c.faults.size() else (["damp"] if randf() < .5 else [])
			if not G.s.car.is_empty(): G.s.garage = G.s.get("garage", []) + [G.s.car]
			Dealers.own(w, c); await UI.note("Yours", "It's outside your place. The seller said it runs \"like it always has\".")
		"stash": G.s.stash[p[1]] += 4; UI.toast("Four bags. Keep them out of sight.")
		"gear": G.s.inv[p[1]] = 1; UI.toast("Bought: " + DB.GEAR[p[1]][0])
static func sell(k: float) -> void: ## things bought to sell on
	k *= Perk.w("ch_seller", 1.1)
	while not (G.s.flips as Array).is_empty():
		var it := []
		for f in G.s.flips: it.append({t = (f[0] as String).to_upper(), sub = "Offers in", right = G.gbp(f[1] * k)})
		var i := await UI.menu("Sell something", it, {hue = UI.TEAL})
		if i < 0: return
		G.earn(snappedf(G.s.flips[i][1] * k, 1)); G.s.flips.remove_at(i); G.add_xp("business", 25)
