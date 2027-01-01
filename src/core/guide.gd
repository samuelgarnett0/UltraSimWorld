class_name Guide
extends RefCounted
## "How do I...?" on the phone, and the odd word in his ear the first time something matters. Every answer can put itself on the map.
const Q := [ # group, question, answer, where
	["MONEY", "How do I earn some money?", "Your shift at Fresh & Save starts at nine, Monday to Friday. The Jobcentre has the rest: chip shop, docks, hospital, garage, college lecturer. SHIFTWORK, in your phone's app store, has one-off shifts you can do today.", "jobs"],
	["MONEY", "Where do I sell things I've nicked?", "", "sell"],
	["MONEY", "What do I do with dirty cash?", "", "wash"],
	["MONEY", "How do I own a house or a business?", "Hartley & Crumb sell every home in Weymouth. Tap one on their map, book a viewing, find what's wrong with it and knock the price down. Weymouth Savings lists the businesses.", "estate"],
	["MONEY", "I'm skint. Now what?", "FROM HOME on your phone starts something at your kitchen table for next to nothing. There's fishing off the pier, busking by the clock, and coins in trays all over town that nobody checked.", ""],
	["LIVING", "I'm hungry", "Cheapest is to fill a basket at Fresh & Save and cook at home. Quickest is the Salty Plaice.", "chippy"],
	["LIVING", "I'm knackered, or I smell", "Home. Gull Court, second floor. The bed fixes one and the shower fixes the other. Clothes go in the machine, or to the Spin Cycle.", "flat"],
	["LIVING", "I'm hurt", "Weymouth General patches you up for free, eventually. Painkillers from any shop get you there.", "hospital"],
	["LIVING", "The lights have gone off", "The meter's run out. Top it up at any corner shop, or at the meter itself. BILLS on your phone shows what's left, and lets you pay by the month.", "news"],
	["LIVING", "How do I get about?", "Buses stop where the blue signs are. TAXI is on your phone. You've a bike, technically. Kingfisher Motors sells cars, and the paper has cheaper ones.", ""],
	["GETTING ON", "How do I get cleverer?", "Read at the library, enrol at the college, turn up, pass the exam. The good careers all ask for a certificate.", "library"],
	["GETTING ON", "How do skills work?", "Do the thing and you get better at it. SKILLS on your phone shows what each one opens up, and there's an ability to pick at levels 5, 15, 30 and 50.", ""],
	["GETTING ON", "How do I fight well?", "Tap to hit, and it picks who. Hold to send them up, then keep tapping. Run in for a charge. Dodge when you see the ! and hit back. Mix it up and the letter climbs.", ""],
	["GETTING ON", "How do I aim a gun?", "Tap to shoot and it finds the nearest one. Or press AIM and look for yourself: heads count for more than double.", ""],
	["GETTING ON", "How do I get fit, or learn to fight?", "The Iron Kipper, £3.50 a go. Bench, treadmill and a heavy bag.", "gym"],
	["GETTING ON", "How do I get famous?", "Open mic is at the holiday park, half six till eleven, every night. Do three good ones and Des will pay you. Then it's The Harbour Inn, and then the Neon Herring.", "clubhouse"],
	["GETTING ON", "How do I make friends?", "Tap anybody and talk to them. Remember what they told you, don't be rude, and ask for a number once they like you. Then ring them.", ""],
	["TROUBLE", "How do I break in somewhere?", "Crouch. Try the back: some windows are open. Otherwise it's lockpicks, from Dazza, outside your flat. If somebody's home, stay out of the wedge on the floor. If the house is empty, you've ages.", "dazza"],
	["TROUBLE", "How do I nick a car?", "Older ones hotwire: tap it and look at the choices. New ones need the key, so look for one. Lenny's yard buys them, one a day, no questions.", "yard"],
	["TROUBLE", "The police are after me", "They only know what they can see. Get out of sight, stay there, and the stars fade. Change your clothes or cover your face before you do anything, not after.", ""],
	["TROUBLE", "I've been arrested. What did I lose?", "Dirty cash, drugs, weapons and anything stolen. Clean money and the bank are safe. Keep the rest in a floor safe at home. A solicitor can shrink your record.", "law"]]
static func buyers() -> Array: ## who buys what: [name, line, right, where]
	var n := 0; var v := 0.0; var phones := 0
	for k in G.s.loot: n += int(G.s.loot[k]); v += float(DB.LOOT[k][1]) * int(G.s.loot[k]) if DB.LOOT.has(k) else 0.0; phones += int(G.s.loot[k]) if Goods.locked(k) else 0
	var fr := int(G.s.friends.dazza[0]); var o := []
	o.append(["DAZZA PIKE", "Outside Gull Court. Takes anything, asks nothing. Pays in dirty cash", "ABOUT %d%%" % int((.52 + .03 * fr) * 100.0), "dazza"])
	o.append(["CASH COW", "Clean money, but they check the police list. Leave things five days first", G.world.hours("pawn") if G.world else "", "pawn"])
	o.append(["THE CAR BOOT", "Sunday mornings, £8 a pitch. Best price, if nobody spots their own telly", "TODAY" if G.weekday() == 6 else "SUNDAY", "boot"])
	o.append(["THE MAN WITH THE VAN", "Unlocks a phone for £15, so it's worth double. A different street each evening, from five", "OUT NOW" if Fixer.out_now() else "FROM 17:00", "fixer"])
	o.append(["LENNY'S YARD", "Whole cars. One a day, straight off the road", "CARS ONLY", "yard"]); return o
static func at(w: World, k: String) -> Vector3:
	match k:
		"": return Vector3.INF
		"dazza": return w.dazza.global_position if w.dazza else w.town.places.flat.pos
		"boot": return Bend.at(Vector3(-61, 0, 16))
		"fixer": return w.fixer.spot() if Fixer.out_now() else Vector3.INF
		"yard": return Motors.yard(w)
	if w.town.places.has(k): return w.town.places[k].pos
	return w.nearest_shop(k)
static func mark(w: World, k: String, nm: String) -> bool:
	var p := at(w, k); if p == Vector3.INF: UI.toast("They're not about at the moment."); return false
	G.s.flags.wp = [p.x, p.z]; G.s.flags.gps = "own"; Au.play("tick"); UI.toast("%s is on your map." % nm, UI.TEAL); return true
static func open(w: World) -> bool: ## true if there is somewhere to go
	while true:
		var i := await UI.menu("How do I...?", Q.map(func(q): return {t = q[1], sub = q[0], col = {MONEY = Color("fff2a0"), LIVING = UI.PAPER, TROUBLE = Color("ffc4c9")}.get(q[0], Color("b9f2ec"))}), {hue = UI.TEAL, w = .62}); if i < 0: return false
		var q: Array = Q[i]
		if q[3] == "wash":
			if await Wash.guide(w): return true
			continue
		if q[3] == "sell":
			if await sell(w): return true
			continue
		if q[3] == "": await UI.note(q[1], q[2], UI.TEAL); continue
		if await UI.yes(q[1], q[2], "SHOW ME WHERE", "GOT IT", UI.TEAL) and mark(w, q[3], _name(w, q[3])): return true
	return false
static func _name(w: World, k: String) -> String: return {dazza = "Dazza", yard = "Lenny's yard", flat = "Home", news = "The corner shop"}.get(k, str(w.town.places[k].name) if w.town.places.has(k) else "It")
static func sell(w: World) -> bool:
	var l := buyers(); var n := 0; for k in G.s.loot: n += int(G.s.loot[k])
	var i := await UI.menu("Who's buying?", l.map(func(q): return {t = q[0], sub = q[1], right = q[2]}), {hue = UI.TEAL, w = .68, sub = "%d things in your bag to sell. Tap somebody to put them on your map" % n if n > 0 else "Nothing in your bag to sell yet"})
	return i >= 0 and mark(w, l[i][3], str(l[i][0]).capitalize())
## Pound signs on the map while there is something to get rid of
static func pounds(w: World) -> Array:
	var o := []; var loot := false; for k in G.s.loot: if int(G.s.loot[k]) > 0: loot = true; break
	if loot or G.s.dirty >= 20.0 and w.dazza: o.append(at(w, "dazza"))
	if loot: o.append(at(w, "pawn")); if Fixer.out_now() and G.s.loot.keys().any(func(k): return int(G.s.loot[k]) > 0 and Goods.locked(k)): o.append(at(w, "fixer"))
	if loot and G.weekday() == 6 and G.h() >= 8.0 and G.h() < 13.0: o.append(at(w, "boot"))
	if w.player.car and w.player.car != w.my_car and w.player.car.get_meta("hot", true): o.append(at(w, "yard"))
	return o.filter(func(p): return p != Vector3.INF)
## The first time it matters
static var _t := 0.0
static func tick(w: World, dt: float) -> void:
	_t -= dt; if _t > 0.0: return
	_t = 1.5; if w.blocked() or w.busyact or G.stars() > 0 or not UI.auto.is_empty() or not w.burgle.is_empty(): return
	var F: Dictionary = G.s.flags.get_or_add("told", {}); var N: Dictionary = G.s.needs; var l := [
		["loot", G.s.loot.values().any(func(v): return int(v) > 0), "Something to sell. The pound signs on your map are people who'll buy it"],
		["dirty", G.s.dirty >= 20.0, "That's dirty cash. Shops and the bank won't take it. HELP, on your phone, has eight ways to clean it"],
		["hungry", float(N.hunger) < 30.0, "You're getting hungry. Chippy, or cook something at home"],
		["tired", float(N.energy) < 25.0, "You're flagging. Your bed's at Gull Court"],
		["dirtyme", float(N.hygiene) < 25.0, "People have started standing further away. Have a wash at home"],
		["skint", G.s.cash + G.s.bank < 5.0 and G.s.day > 1, "Skint. HELP, on your phone, has a few ways out of that"],
		["lonely", float(N.social) < 20.0, "It's been a while since you talked to anybody. Tap somebody"],
		["stuck", G.s.day >= 3 and G.s.goals.size() < 3, "Not sure what's next? MISSIONS and HELP on your phone both have ideas"]]
	for q in l: if q[1] and not F.has(q[0]): F[q[0]] = true; UI.pad.tip(q[2], 7.0); _t = 40.0; return
static func pound(o: CanvasItem, v: Vector2, r: float) -> void:
	o.draw_circle(v, r * 1.2, Color.WHITE, true, -1, true); o.draw_circle(v, r, Color("2f8a4a"), true, -1, true); var z := int(r * 1.55); o.draw_string(UI.F_TITLE, v + Vector2(-UI.F_TITLE.get_string_size("£", HORIZONTAL_ALIGNMENT_LEFT, -1, z).x * .5, z * .36), "£", HORIZONTAL_ALIGNMENT_LEFT, -1, z, Color.WHITE)
