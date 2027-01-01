class_name Haul
extends RefCounted
## Getting big things home. Small things go under one arm. Anything bigger needs a delivery slot, a hired van, a friend, or a strong back.
## G.s.boxed = things at home waiting to be put somewhere {key: how many}; G.s.due = [{k, day, from, to, at, what, tries}]; G.s.mend = [[key, hours of work, skill it wants]]
const SLOTS := [["MORNING", 8, 12], ["AFTERNOON", 12, 17], ["EVENING", 17, 21]]
static func area(k: String) -> float: return DB.FURN[k][2] * DB.FURN[k][3] if DB.FURN.has(k) else .2
static func big(k: String) -> bool: return area(k) > .5 or k in ["wm_new", "td_new", "dw_new", "ck_new", "ff_new", "ff_us", "gclock", "safe", "tv_unit", "bust", "armour", "bed_mat", "wardrobe", "hifi", "guitar_amp"]
static func heavy(k: String) -> float: ## how strong you need to be to carry it on your own
	return {bed_mat = 1.0, arm = 4.0, bean = 1.0, table_s = 6.0, coffee_w = 2.0, rug = 1.0, rug_r = 1.0, shelf_cu = 5.0, tv_unit = 8.0, bed1 = 8.0, sofa_tat = 14.0, sofa = 18.0, drawers = 14.0, wm_new = 34.0, td_new = 20.0, dw_new = 26.0, ck_new = 28.0, ff_new = 40.0, ff_us = 65.0, wardrobe = 30.0, hifi = 6.0, bust = 24.0, piano = 90.0, pool = 99.0}.get(k, clampf(area(k) * 14.0, 3.0, 95.0))
static func home(k: String, n := 1) -> void: var o: Dictionary = G.s.get("boxed", {}); o[k] = int(o.get(k, 0)) + n; G.s.boxed = o
static func where() -> String: return "Flat 2B, two floors up" if int(G.s.home) < 0 else str(G.s.props.get(str(G.s.home), {}).get("addr", "home"))
static func due() -> Array:
	if not G.s.has("due"): G.s.due = []
	return G.s.due
## You have just paid for something. How does it get home?
static func take(w: World, ks: Array, free := false) -> void:
	var large := ks.filter(func(k): return big(k)); for k in ks: if not big(k): home(k)
	if large.is_empty():
		if ks.size() > 0: UI.toast("%s: light enough to carry. It's at your place." % DB.FURN[ks[0]][0], UI.TEAL); G.advance(12)
		return
	var nm: String = (DB.FURN[large[0]][0] as String).to_lower() + ("" if large.size() == 1 else " and the rest"); var need := 0.0; for k in large: need = maxf(need, heavy(k))
	while true:
		var it := [{t = "BOOK A DELIVERY SLOT", sub = "Tidewell Haulage, two people and a van. You need to be in", right = "FREE" if free else "£18"}, {t = "MAN WITH A VAN, TODAY", sub = "Arrives in about two hours", right = "£40"}, {t = "RING A FRIEND TO HELP", sub = "Two of you, an hour, and you owe them one"}, {t = "CARRY IT YOURSELF", sub = "Strength %d would do it. Yours is %d" % [int(need), G.lvl("strength")]}]
		var car: bool = w.my_car != null and w.my_car.global_position.distance_to(w.outside_pos()) < 70.0 and large.all(func(k): return area(k) < 1.3)
		if car: it.append({t = "PUT IT IN YOUR CAR", sub = "Seats down, boot tied with string"})
		var i := await UI.menu("Getting it home", it, {hue = UI.TEAL, back = false, w = .58, info = "The %s is yours. It has to get to %s." % [nm, where()]})
		if i < 0: _add(large, int(G.s.day) + 1, 11 * 60.0, "Tidewell Haulage", "10:00 to 12:00"); return
		if i == 0:
			if await _slot(large, free): return
		elif i == 1:
			if G.pay(40): _add(large, int(G.s.day) + int((G.s.min + 120.0) / 1440.0), fmod(G.s.min + randf_range(95, 135), 1440.0), "Man with a van"); UI.toast("Lenny will ring your bell in about two hours.", UI.TEAL); return
		elif i == 2:
			if await _friend(large): return
		elif i == 3:
			if await _carry(large, need): return
		elif i == 4: await UI.pass_time("Driving it home with the boot open", 30, {energy = -8.0}); for k in large: home(k)
			
		if i == 4: UI.toast("In through the door. Decorate to put it in place.", UI.TEAL); return
static func _add(ks: Array, day: int, at: float, who: String, span := "") -> void: due().append({k = ks, day = day, at = at, who = who, span = span, tries = 0})
static func _slot(ks: Array, free: bool) -> bool:
	var it := []; var opt := []
	for d in range(1, 4):
		for s in 3:
			if G.weekday(int(G.s.day) + d) == 6 and s == 2: continue
			opt.append([int(G.s.day) + d, s]); it.append({t = "%s, %s" % ["TOMORROW" if d == 1 else (G.date(int(G.s.day) + d)[2] as String), SLOTS[s][0]], sub = "Between %d:00 and %d:00" % [SLOTS[s][1], SLOTS[s][2]], right = "" if s < 2 else "+£5"})
	var i := await UI.menu("Pick a slot", it, {hue = UI.TEAL, sub = "Somebody has to be in to open the door"}); if i < 0: return false
	var q: Array = SLOTS[opt[i][1]]; var cost := (0.0 if free else 18.0) + (5.0 if opt[i][1] == 2 else 0.0)
	if cost > 0 and not G.pay(cost): return false
	_add(ks, opt[i][0], randf_range(q[1] * 60.0 + 10, q[2] * 60.0 - 10), "Tidewell Haulage", "%d:00 to %d:00" % [q[1], q[2]]); await UI.note("Booked", "%s, between %d:00 and %d:00. Be at home, or they'll leave a card and try again the next day." % [G.date(opt[i][0])[2], q[1], q[2]]); return true
static func _friend(ks: Array) -> bool:
	var l := []; for id in G.s.known: var p: Dictionary = G.s.known[id]; if p.get("num", false) and p.rel >= 12: l.append([p.name, id, Folk.looks(p)])
	for f in G.s.friends: if int(G.s.friends[f][0]) >= 1: l.append([DB.FRIENDS[f].name, f, Interior.friend_look(f)])
	if l.is_empty(): await UI.note("Nobody to ring", "You need a friend whose number you have. Talk to people, get to know them, swap numbers."); return false
	var i := await UI.menu("Who's strong and free?", l.map(func(q): return {t = (q[0] as String).to_upper()}), {hue = UI.TEAL}); if i < 0: return false
	var nm: String = (l[i][0] as String).split(" ")[0]; await UI.talk(nm.to_upper(), [["Give me ten minutes. And you're buying the tea.", "Which end do I want? I want the light end.", "Lift with your legs. No, YOUR legs."].pick_random()], {look = l[i][2], col = UI.TEAL}); await UI.pass_time("Two of you, one %s, a lot of stairs" % (DB.FURN[ks[0]][0] as String).to_lower(), 70, {energy = -12.0, social = 14.0, fun = 6.0})
	for k in ks: home(k)
	if G.s.known.has(l[i][1]): Folk.like(G.s.known[l[i][1]], 5.0)
	else: G.bond(l[i][1], 2.0)
	G.add_xp("strength", 30); UI.toast("It's in. Decorate to put it in place.", UI.TEAL); return true
static func _carry(ks: Array, need: float) -> bool:
	var s := float(G.lvl("strength")) + Perk.p("sg_lift", 10.0); var kerb := clampf(1.0 - (need - s) / 30.0, .05, 1.0)
	if need > s + 25.0: await UI.note("Not a chance", "You get one corner of it off the floor. Strength %d, or some help." % int(need)); return false
	if G.s.needs.energy < 22: await UI.note("Too tired", "Your arms say no. Rest first, or book a van."); return false
	var secs := 45.0 + need * 2.2 - s * .5; await UI.pass_time("Carrying it home. Rest. Lift. Rest.", clampf(secs, 25, 160), {energy = -clampf(16.0 + need * .4 - s * .2, 6.0, 40.0), hygiene = -10.0}); G.add_xp("strength", 60 + need * 2.0)
	if randf() > kerb * .55 + .45: G.s.hp = maxf(10, G.s.hp - 9); UI.toast("You've done something to your back.", UI.CORAL)
	for k in ks: home(k)
	UI.toast("Home, in one piece. Decorate to put it in place.", UI.TEAL); return true
## Called as the day goes by. The van turns up at its time: at home, somebody has to let them in; not at home, there is a card on the mat.
static func tick(w: World) -> void:
	if due().is_empty() or w.busyact or UI.depth > 0: return
	var at_home: bool = w.inside != null and w.in_key == "home" and w.in_home == (-2 if int(G.s.home) < 0 else int(G.s.home)) and w.burgle.is_empty()
	for d: Dictionary in due():
		var late: float = (int(G.s.day) - int(d.day)) * 1440.0 + G.s.min - float(d.at); if late < 0: continue
		if at_home: due().erase(d); await arrive(w, d); return
		if late < 28.0:
			if not d.get("rung", false): d.rung = true; UI.toast("%s: \"We're outside yours with your %s. Are you in?\"" % [d.who, (DB.FURN[d.k[0]][0] as String).to_lower()], UI.ACID); Au.play("chime")
			continue
		d.rung = false; d.tries = int(d.tries) + 1; d.day = int(G.s.day) + 1
		if d.tries == 1: UI.toast("You missed the van. They'll try again tomorrow at the same time.", UI.CORAL)
		else: d.day = 99999; UI.toast("Missed again. It's gone back to the depot. Collect it from Tidewell Haulage.", UI.CORAL)
static func arrive(w: World, d: Dictionary) -> void:
	w.busyact = true; Au.play("knock"); var lk := CastLooks.of("robyn" if hash(d.day) % 2 else "lenny"); var nm := "ROBYN" if hash(d.day) % 2 else "LENNY"; var flat: bool = int(G.s.home) < 0
	var i := await UI.talk(nm, ["%s for %s. %s" % [DB.FURN[d.k[0]][0], G.s.name, "Two floors up and no lift. Course there isn't." if flat else "Nice wide door. You've no idea how rare that is."]], {look = lk, col = UI.TEAL, choices = ["Bring it in, please", "I'll give you a hand", "Here's a tenner for the stairs" if flat else "Here's a tenner for your trouble"]})
	if i == 1: G.add_xp("strength", 25); G.s.needs.energy = maxf(0, G.s.needs.energy - 6); await UI.talk(nm, ["You've done this before. Mind your fingers on the banister."], {look = lk, col = UI.TEAL})
	elif i == 2 and G.pay(10): await UI.talk(nm, ["That's very decent. We'll put it exactly where you want it, then."], {look = lk, col = UI.TEAL}); G.add_xp("charisma", 15)
	await UI.pass_time("In through the door, an inch at a time", 18)
	for k in d.k: home(k)
	w.busyact = false; UI.toast("Delivered. Tap DECORATE to put it in place.", UI.TEAL)
## The depot: change a slot or collect something you kept missing
static func depot(w: World) -> void:
	while true:
		var it := []
		for d in due(): it.append({t = (DB.FURN[d.k[0]][0] as String).to_upper() + ("" if d.k.size() == 1 else " +%d" % (d.k.size() - 1)), sub = "Waiting here for you. £10 to send it out again" if int(d.day) > 9999 else "%s %s" % [G.date(int(d.day))[2], d.get("span", "")]})
		if it.is_empty(): await UI.note("Tidewell Haulage", "\"Nothing booked for you. Buy something heavy and we'll bring it round. Slots every day, two people, one van, mind the paintwork.\""); return
		var i := await UI.menu("Tidewell Haulage", it, {hue = UI.TEAL, sub = "Your deliveries. Tap one to change its slot"}); if i < 0: return
		var d: Dictionary = due()[i]; var late: bool = int(d.day) > 9999
		if late and not G.pay(10): continue
		if await _slot(d.k, true): due().erase(d)
## Broken things you own: fix them yourself or pay somebody.
static func mend() -> void:
	while true:
		var l: Array = G.s.get("mend", []); if l.is_empty(): await UI.note("Nothing to mend", "Everything you own works. Enjoy it while it lasts."); return
		var i := await UI.menu("Things to mend", l.map(func(q): return {t = (DB.FURN[q[0]][0] as String).to_upper(), sub = "Repair level %d would do it. Yours is %d" % [int(q[2]), G.lvl("repair")]}), {hue = UI.TEAL, w = .56}); if i < 0: return
		var q: Array = l[i]; var fee := snappedf(DB.FURN[q[0]][1] * .22 + 25.0, 1); var c := await UI.menu(DB.FURN[q[0]][0], [{t = "HAVE A GO YOURSELF", sub = "About %d minutes" % int(q[1] * 60)}, {t = "PAY SOMEBODY", sub = "Done by tomorrow, no lessons learnt", right = G.gbp(fee)}, {t = "SELL IT FOR PARTS", right = G.gbp(snappedf(DB.FURN[q[0]][1] * .06 + 2, 1))}], {hue = UI.TEAL, w = .5})
		if c == 1 and G.pay(fee): l.remove_at(i); home(q[0]); UI.toast("Mended. It's boxed up, ready to place.", UI.TEAL)
		elif c == 2: G.earn(snappedf(DB.FURN[q[0]][1] * .06 + 2, 1)); l.remove_at(i)
		elif c == 0:
			var sc := await Mini.play("mend", {title = DB.FURN[q[0]][0], who = "", level = clampi(int(float(q[2]) / 8.0), 0, 4), slack = Job.knack("repair") + Perk.p("re_hands", .05)}); var ok: bool = randf() < .30 + Perk.p("re_hands", .1) + sc * .5 + (G.lvl("repair") - float(q[2])) * .03 + (.12 if G.s.inv.has("toolbox") else 0.0); await UI.pass_time("Screwdriver, torch, one screw left over", q[1] * 60.0 * Perk.w("re_time", .75), {energy = -6.0}); G.add_xp("repair", 70 + float(q[2]) * 6.0)
			if ok: l.remove_at(i); home(q[0]); UI.toast("It works. You did that.", UI.TEAL); Au.play("good")
			else: UI.toast(["Not yet. You know what's wrong with it now, though.", "It hums. It didn't hum before.", "One step forward."].pick_random(), UI.CORAL); q[2] = maxf(1.0, float(q[2]) - 2.0)
