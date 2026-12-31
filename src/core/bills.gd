class_name Bills
extends RefCounted
## What it costs to stay alive with a roof on: rent, the gas and electric meters, the phone's battery, and what happens when they run out.
## G.s.util = {e, g: pounds on the two meters, dd: paid by the bank instead, used: owed to the bank run}   G.s.flat = {owed, weeks, out}   G.s.batt 0 to 100
const PHONES := [ # name, blurb, price, model, hours it lasts, casing, wallpaper x4, how good it is
	["Pebble 1", "Calls, texts, a map, and a battery that lasts a week", 0, "phone1", 170.0, "39414e", ["15335c", "1d5a8a", "0a1730", "0c1d3a"], 0],
	["Gull 5, refurbished", "Apps. The battery has seen better days: about 14 hours", 95, "phone2", 14.0, "39414e", ["15335c", "1d5a8a", "0a1730", "0c1d3a"], 1],
	["Kittiwake Tough", "Rubber corners and a huge battery. Lasts three days, and won't crack", 240, "phone2", 74.0, "c9782f", ["3a3f36", "6f7a4a", "171b14", "22281c"], 1],
	["Gull 12 Pro", "Twice the small ads, better pay from gigs. Lasts a day and a bit", 540, "phone3", 30.0, "9aa7b4", ["1b4a6e", "2f8fae", "0b2036", "123150"], 2],
	["Auk Flip", "Folds in half with a lovely snap. Lasts a day", 760, "phone3", 24.0, "a88fb8", ["4a2f5e", "8a5a94", "1c1230", "2c1c44"], 2],
	["Albatross Fold", "Opens out like a book. Two pages of everything. Lasts a day and a half", 1650, "phone3", 36.0, "26303c", ["0f3f4a", "2a8f94", "06191f", "0c2a34"], 3]]
const OLD := {0: 0, 1: 1, 2: 3} # the numbers used by older saves
static func phone() -> Array: return PHONES[clampi(int(G.s.phone), 0, PHONES.size() - 1)]
static func grade() -> int: return phone()[7]
static func smart() -> bool: return int(G.s.phone) > 0
static func tough() -> bool: return int(G.s.phone) in [0, 2]
static func fold() -> bool: return int(G.s.phone) == 5

# ---------------------------------------------------------------- the battery
static func batt() -> float: return float(G.s.get("batt", 100.0))
static func flat_out() -> bool: return batt() <= 0.0
static func saver() -> bool: return bool(G.s.get("saver", false)) and smart()
static func bars() -> float: return clampf(batt() / 100.0, 0.0, 1.0)
static func charge(n: float) -> void: _alive(); G.s.batt = clampf(batt() + n, 0.0, 100.0)
static func charge_note() -> String: return "%d%%" % ceili(batt())
## The screen goes black. He knows the way home without it, or to somewhere with a socket
const FAR := 420.0
static func died() -> void:
	var w: World = G.world; if w == null: G.say("Your phone's died. No map until it's charged.", UI.CORAL); return
	var q := refuge(w); if q.is_empty(): G.say("Your phone's died. Charge it in your room.", UI.CORAL); return
	var f: Dictionary = G.s.flags; if f.has("wp") and not f.has("wpc"): f.wp0 = f.wp
	f.wp = [q[0].x, q[0].z]; f.wpc = true; f.gps = "wp"; G.say("Your phone's died. %s" % q[1], UI.CORAL)
## [where, what to say]. Home if it's near enough, then somewhere to eat that never shuts, then whichever socket is closest
static func refuge(w: World) -> Array:
	var p := w.outside_pos(); var home := Vector3.INF
	if not homeless() and power(): home = w.town.places.flat.pos if int(G.s.home) < 0 else w.town.buildings[int(G.s.home)].door
	if home != Vector3.INF and w.inside and w.in_key == "home" and home.distance_to(p) < 20.0: return []
	if home != Vector3.INF and home.distance_to(p) < FAR: return [home, "The way home's marked: charge it by the bed"]
	var eat := Vector3.INF; var any := Vector3.INF; var en := ""; var an := ""; var spots: Array = w.town.shops.filter(func(s): return s.k in Interior.SOCKET and Hours.open(s.k, s))
	for k in ["station", "hosp", "library", "college"]: if w.town.places.has(k) and Hours.open(k, w.town.places[k]): spots.append({k = k, pos = w.town.places[k].pos, name = w.town.places[k].name})
	for s in spots:
		if s.k == "kebab" and (eat == Vector3.INF or s.pos.distance_to(p) < eat.distance_to(p)): eat = s.pos; en = s.name
		if any == Vector3.INF or s.pos.distance_to(p) < any.distance_to(p): any = s.pos; an = s.name
	if eat != Vector3.INF and eat.distance_to(p) < FAR: return [eat, "%s never shuts and has a socket. It's marked" % en]
	if any != Vector3.INF and (home == Vector3.INF or any.distance_to(p) < home.distance_to(p)): return [any, "The nearest socket's at %s. It's marked" % an]
	return [home, "It's a long way, but home's marked"] if home != Vector3.INF else []
static func _alive() -> void: # on again: the marker he had set comes back
	var f: Dictionary = G.s.flags; if not f.has("wpc"): return
	f.erase("wpc"); f.erase("wp"); if f.has("wp0"): f.wp = f.wp0; f.erase("wp0")
	else: f.erase("gps")
## A socket in a cafe, the library, the station: what most people do about it
static func socket() -> void:
	if batt() > 97.0: UI.toast("It's full."); return
	var have := batt(); var i := await UI.menu("A socket by the wall", [{t = "HALF AN HOUR", sub = "Back up to %d%%" % int(minf(100.0, have + 45.0))}, {t = "UNTIL IT'S FULL", sub = "About %s" % _mins((100.0 - have) / 1.5)}], {hue = UI.TEAL, sub = "Your phone's on %s. Nobody minds." % charge_note()})
	if i < 0: return
	var m := 30.0 if i == 0 else (100.0 - have) / 1.5; await UI.pass_time("Sitting by the socket", m); charge(m * 1.5); UI.toast("Phone on %s" % charge_note(), UI.TEAL)
static func bank_use() -> void:
	var p: float = G.s.get("pbank", 0.0); if p < 1.0: UI.toast("The power bank's empty. Charge it at home."); return
	var n := minf(p, 100.0 - batt()); if n < 1.0: UI.toast("The phone's already full."); return
	G.s.pbank = p - n; charge(n); Au.play("good"); UI.toast("Phone on %s. Power bank on %d%%." % [charge_note(), int(G.s.pbank)], UI.TEAL)
static func _mins(m: float) -> String: return "%d minutes" % int(ceilf(m / 5.0) * 5.0) if m < 90.0 else "%.1f hours" % (m / 60.0)

# ---------------------------------------------------------------- the meters
static func util() -> Dictionary:
	if not G.s.has("util"): G.s.util = {e = 9.0, g = 8.0, dd = false, used = 0.0}
	return G.s.util
static func flat() -> Dictionary:
	if not G.s.has("flat"): G.s.flat = {owed = 0.0, weeks = 0, out = false}
	return G.s.flat
static func homeless() -> bool: return int(G.s.home) < 0 and bool(flat().out)
static func cold() -> bool: return G.MONTHS.find(G.date()[1]) in [0, 1, 2, 10, 11]
const EMERGENCY := -5.0 # five pounds on tick, then it goes off
static var van := false # he is in the camper, which has its own battery and bottle
static func power() -> bool: return van or util().dd or util().e > EMERGENCY
static func gas() -> bool: return van or util().dd or util().g > EMERGENCY
static func use(what: String, a: float) -> void: ## something was switched on
	if homeless() or van: return
	var u := util(); if u.dd: u.used += a; return
	var k := "e" if what == "electric" else "g"; var was: float = u[k]; u[k] = maxf(EMERGENCY, was - a)
	if was > 0.0 and u[k] <= 0.0: G.say("The %s meter's on emergency credit. £5, then it goes off." % what, UI.CORAL)
	elif was > EMERGENCY and u[k] <= EMERGENCY: _off(what)
	elif was > 2.0 and u[k] <= 2.0: G.say("The %s meter's down to %s." % [what, G.gbp(2.0)], UI.ACID)
static func _off(what: String) -> void:
	Au.play("no", .7); G.say("The electric's gone off at home." if what == "electric" else "The gas has gone off at home.", UI.CORAL); dim()
## Lamps out, telly dead: the rooms he is standing in
static func dim() -> void:
	var w: World = G.world; if w and w.inside and w.in_key == "home" and w.burgle.is_empty(): w.inside.mains(power())
## Called with every bit of time that goes by
static func passed(hr: float) -> void:
	var plugged := bool(G.s.get("plug", false)); if plugged and G.world and (G.world.inside == null or G.world.in_key != "home"): G.s.plug = false; plugged = false
	if plugged and power():
		var b0 := batt(); charge(Charger.RATE * 60.0 * hr); use("electric", .01 * hr)
		if b0 < 100.0 and batt() >= 100.0 and not asleep: G.say("Your phone's fully charged. It's by the bed.", UI.TEAL)
	elif not asleep and not flat_out():
		var was := batt(); G.s.batt = maxf(0.0, was - 100.0 / float(phone()[4]) * hr * (.42 if saver() else 1.0))
		if was > 15.0 and batt() <= 15.0: G.say("Phone battery: 15%. There's a charger by your bed" if not homeless() else "Phone battery: 15%", UI.CORAL)
		elif flat_out(): Au.play("no", .6); died()
	if not homeless(): use("electric", .052 * hr); use("gas", (.060 if cold() else .028) * hr)
static var asleep := false
## A night's sleep in his own bed: everything on the bedside table fills up, if there's any electric
static func night() -> void:
	if not power():
		if batt() < 60.0: G.say("Nothing charged overnight. The electric's off.", UI.CORAL)
	else: use("electric", .08); if G.s.inv.has("pbank"): G.s.pbank = 160.0
static func top_up(what: String, cash_only := false) -> bool:
	var k := "e" if what == "electric" else "g"; var u := util(); var i := await UI.menu("Top up the %s" % what, [5.0, 10.0, 20.0, 50.0].map(func(a): return {t = G.gbp(a), sub = "About %d days" % int(maxf(0.0, a + minf(0.0, u[k])) / (24.0 * (.052 if k == "e" else (.060 if cold() else .028)) + .25)), off = not G.can_pay(a)}), {hue = UI.TEAL, sub = "On the meter now: %s%s" % [G.gbp(u[k]), ". Emergency credit comes off first." if u[k] < 0 else ""]})
	if i < 0: return false
	var a: float = [5.0, 10.0, 20.0, 50.0][i]; if not G.pay(a): return false
	var was: bool = u[k] > EMERGENCY; u[k] += a; Au.play("beep"); UI.toast("%s on the %s meter%s" % [G.gbp(u[k]), what, "" if was else ". It's back on"], UI.TEAL); dim(); return true

# ---------------------------------------------------------------- rent
## Monday morning. What he hasn't got is owed to the landlord, not to the bank, and the landlord counts weeks
static func rent(rep: Dictionary) -> void:
	var f := flat(); if f.out: return
	var r: float = G.s.rent_due
	if G.s.cash + maxf(0.0, G.s.bank) >= r + f.owed:
		G._bill(rep, "Rent, Flat 2B" + (", and what you owed" if f.owed > 0 else ""), r + f.owed); f.owed = 0.0; f.weeks = 0; return
	f.owed += r; f.weeks = int(f.weeks) + 1
	match int(f.weeks):
		1: rep.lines.append(["Rent not paid. You owe %s. There's a polite letter" % G.gbp(f.owed), 0.0])
		2: rep.lines.append(["Rent not paid again. You owe %s. The letter isn't polite" % G.gbp(f.owed), 0.0]); G.s.flags.notice = 1
		3: rep.lines.append(["FINAL NOTICE. Pay %s by Monday or the locks get changed" % G.gbp(f.owed), 0.0])
		_:
			f.out = true; G.s.flags.erase("notice"); rep.lines.append(["EVICTED. The locks have been changed. Your things are in the landlord's garage", 0.0])
static func pay_rent() -> void:
	var f := flat(); if G.pay(f.owed): f.owed = 0.0; f.weeks = 0; G.s.flags.erase("notice"); Au.play("good"); UI.toast("Rent's up to date.", UI.TEAL)
static func deposit() -> float: return 170.0
## The bank run: on Mondays, for a home of his own
static func run(rep: Dictionary) -> void:
	var u := util(); if not u.dd or homeless(): return
	if u.used > 0.0: G._bill(rep, "Gas and electric", snappedf(u.used, .01)); u.used = 0.0
	if G.s.bank < -200.0: u.dd = false; u.e = EMERGENCY; u.g = EMERGENCY; rep.lines.append(["The bank stopped your gas and electric payments. They've gone off", 0.0])
## At a door that isn't his any more
static func locked_out() -> bool: ## true once he's back in
	var f := flat(); var c: float = f.owed + deposit(); var i := await UI.menu("The locks have been changed", [{t = "PAY WHAT YOU OWE", sub = "%s rent and a %s deposit. The landlord brings your things back" % [G.gbp(f.owed), G.gbp(deposit())], right = G.gbp(c), off = not G.can_pay(c)}, {t = "WALK AWAY"}], {hue = UI.CORAL, sub = "There's a new brass cylinder in the old door, and a note with a phone number on it."})
	if i != 0 or not G.pay(c): return false
	f.owed = 0.0; f.weeks = 0; f.out = false; var u := util(); u.e = maxf(u.e, 0.0); u.g = maxf(u.g, 0.0); Au.play("door"); await UI.splash("Back in", "New key, same damp", UI.TEAL, 2.0); G.save(); return true
## The app, and the box by the front door
static func open(at_meter := false) -> void:
	while true:
		var u := util(); var f := flat(); var it := []; var ks := []; var own: bool = int(G.s.home) >= 0
		if homeless(): await UI.note("Bills", "You haven't got a home to pay for. The landlord wants %s to let you back into Flat 2B." % G.gbp(f.owed + deposit())); return
		if not at_meter and not own: it.append({t = "RENT, FLAT 2B", sub = "Taken on Mondays" if f.owed <= 0 else "You're %d week%s behind. They change the locks after four" % [f.weeks, "" if f.weeks == 1 else "s"], right = G.gbp(f.owed if f.owed > 0 else G.s.rent_due), off = f.owed <= 0 or not G.can_pay(f.owed), hot = UI.CORAL}); ks.append("rent")
		for q in [["e", "ELECTRIC", power()], ["g", "GAS", gas()]]:
			if u.dd: it.append({t = q[1], sub = "The bank pays it on Mondays", off = true})
			else: it.append({t = q[1] + ("" if q[2] else ": OFF"), sub = "Tap to top up" if q[2] else ("No lights, no telly, nothing charges" if q[0] == "e" else "Cold water, cold hob"), right = G.gbp(u[q[0]]), bar = clampf(u[q[0]] / 20.0, 0.0, 1.0), hot = UI.CORAL if u[q[0]] < 2.0 else UI.TEAL})
			ks.append(q[0])
		if own: it.append({t = "LET THE BANK PAY IT", sub = "One bill on Mondays instead of topping up", tick = u.dd, off = G.s.bank < 0 and not u.dd}); ks.append("dd")
		var i := await UI.menu("The meters" if at_meter else "Bills", it, {hue = UI.TEAL, w = .6, sub = "Two grey boxes in the cupboard by the door. One ticks." if at_meter else "%s in the bank, %s on you" % [G.gbp(G.s.bank), G.gbp(G.s.cash)]})
		if i < 0: return
		match ks[i]:
			"rent": pay_rent()
			"e": await top_up("electric")
			"g": await top_up("gas")
			"dd": u.dd = not u.dd; if u.dd: u.used = -maxf(-5.0, u.e + u.g); u.e = 0.0; u.g = 0.0; dim()

# ---------------------------------------------------------------- nowhere to go
## A night outdoors. `where`: bench, tent or van
static func _drowned(w: World, m: float, snug: float) -> void: ## nobody sleeps through that
	asleep = true; await UI.pass_time("Trying to sleep", m, {energy = snug * .3, hunger = -2.6, hygiene = -1.0, social = -4.0}); asleep = false; Harm.treat()
	w.dn.rainy = maxf(w.dn.rainy, .9); w.dn.wet = 1.0; w.weather_t = 90.0; Weather.soaked(); G.s.hp = maxf(12.0, G.s.hp - (14.0 if cold() else 8.0)); G.s.flags.rough = int(G.s.flags.get("rough", 0)) + 1
	if not Settle.on.is_empty(): await Settle.up(w)
	var q := Weather.dry_spot(w, w.outside_pos()); G.s.flags.wp = [q.x, q.z]; G.s.flags.gps = "own"; G.save()
	await UI.note("Soaked through", "It's in your shoes, your collar and your pockets. You can't stay out in this.\n\nThe bus shelter on %s has a roof. It's marked on your map." % w.town.street_at(q) + ("" if G.s.inv.has("tent") else " A tent would sort this for good. The camping shop has one for £65."), UI.CORAL)
static func rough(w: World, where: String) -> void:
	if G.stars() > 0: UI.toast("Not with sirens about.", UI.CORAL); return
	var bag: bool = G.s.inv.has("sleepbag"); var rain := Weather.raining(w); var ops := [{t = "UNTIL 7:00"}, {t = "A COUPLE OF HOURS"}]; if rain and where == "bench": ops.append({t = "FIND SOMEWHERE DRY", sub = "There'll be a bus shelter about", col = UI.ACID})
	var i := await UI.menu({bench = "Sleep here", shelter = "Under the shelter", tent = "In the tent", van = "In the back"}[where], ops, {hue = UI.NAVY.lightened(.25), sub = {bench = "It's raining. You won't last an hour out in this." if rain else ("It's hard, it's cold, and anybody could walk past." if not bag else "The sleeping bag helps. It's still a bench."), shelter = "Three walls and a roof. The seat's sloped so you can't get comfy, on purpose.", tent = "Canvas, a groundsheet and the sound of the sea.", van = "A mattress on a board. There's room to sit up, nearly."}[where]})
	if i < 0: return
	if i == 2: var q := Weather.dry_spot(w, w.outside_pos()); G.s.flags.wp = [q.x, q.z]; G.s.flags.gps = "own"; UI.toast("There's a bus shelter on %s. It's on your map." % w.town.street_at(q), UI.TEAL); return
	var m := 120.0 if i == 1 else fposmod(420.0 - G.s.min, 1440.0); if m < 60.0: m += 1440.0
	m = minf(m, 720.0); var snug: float = {bench = 5.2, shelter = 5.6, tent = 8.0, van = 10.0}[where] + (1.6 if bag and where != "van" else 0.0) - (1.2 if cold() and not bag else 0.0); var night_ := G.is_night() or G.h() > 19.0; var ev := ""
	if where == "bench" and (rain or (m > 200.0 and randf() < .12)): await _drowned(w, minf(m, randf_range(35, 55) if rain else randf_range(90, 170)), snug); return
	if where in ["bench", "shelter"] and m > 150.0:
		var x := randf(); if x < .20 and G.s.cash > 8.0: ev = "robbed"
		elif x < .40: ev = "moved"; m *= randf_range(.3, .6)
		elif x < .56: ev = "kind"
	elif where == "tent" and m > 150.0 and randf() < .16: ev = "sheep"
	asleep = true; await UI.pass_time({bench = "Sleeping rough", shelter = "Sleeping in the bus shelter", tent = "Under canvas", van = "Asleep in the van"}[where], m, {energy = snug, hunger = -2.6, hygiene = -4.4 if where in ["bench", "shelter"] else -2.2, social = -2.0}); asleep = false; Harm.treat(); Groom.slept(G.s.hair, m)
	if where in ["bench", "shelter"]: G.s.hp = maxf(20.0, G.s.hp - (3.0 if bag else 9.0) * (1.8 if cold() and night_ else 1.0)); G.s.flags.rough = int(G.s.flags.get("rough", 0)) + 1
	match ev:
		"robbed": var c := snappedf(G.s.cash * randf_range(.35, .8), .01); G.s.cash -= c; await UI.note("Your pocket's inside out", "Somebody was here while you slept. They took %s and left you your shoes." % G.gbp(c), UI.CORAL)
		"moved": await UI.talk("PC OKAFOR" if randf() < .5 else "OFFICER", ["You can't sleep there, mate. Come on. Up.", "The hall on Queen Street does breakfast at eight. Nobody asks you anything."], {col = UI.BLUE})
		"kind": var c := randi_range(5, 20); G.s.cash += c; G.s.needs.hunger = minf(100.0, G.s.needs.hunger + 24.0); await UI.note("Somebody's been", "There's a warm sausage roll in a paper bag by your head, and £%d folded very small. No note." % c, UI.TEAL)
		"sheep": G.s.needs.social = minf(100.0, G.s.needs.social + 6.0); UI.toast("Something large breathed on the tent all night. It was a badger.")
	G.save(); UI.toast("%s   Mood: %s" % [G.clock(), G.mood_word()])
