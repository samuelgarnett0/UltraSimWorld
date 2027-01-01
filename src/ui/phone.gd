class_name Phone
extends RefCounted
## The phone doubles as the pause menu.
const STORE := [["swap", "SWAPSHOP", "Second-hand anything. Cheaper than the paper, less careful"], ["home", "HOMEFINDER", "Your properties, rent and tenants"], ["kip", "KIPSTER", "Somebody's spare room for the night, wherever you've ended up"], ["biz", "TILLROLL", "Run a business from your pocket"], ["two", "TWO'S COMPANY", "Meet somebody. Properly, in a place, at a time"], ["gigs", "SIDE GIG", "Freelance work by the hour"], ["bus", "GULL LINE", "When the next bus is, from wherever you are"], ["shift", "SHIFTWORK", "Jobs going, and shifts to cover today"], ["ball", "FULL TIME", "Football, rugby, cricket and eSports: scores and tables"], ["wall", "WALLFLOWER", "Sell your paintings to people with bare walls"]]
static func open(a: Acts) -> void:
	var w := a.w
	Charger.unplug(true)
	if Bills.flat_out(): await dead(w); return
	var h := await Handset.open(w)
	while true:
		var smart: bool = int(G.s.phone) > 0; var kn := 0
		for k in G.s.known: kn += int(G.s.known[k].look != "")
		var it := [{t = "STATS", sub = "Mood: %s" % G.mood_word().capitalize()}, {t = "MAP", sub = "Set a marker"}, {t = "PEOPLE", sub = "%d you know" % (kn + G.s.friends.values().filter(func(f): return f[0] > 0).size())}, {t = "GOALS", sub = "%d of %d done" % [G.s.goals.size(), DB.GOALS.size()]}, {t = "HELP", sub = "How do I...?"}, {t = "STORIES", sub = "%d on the go" % Tales.going().size() if not Tales.going().is_empty() else "Other people's"}, {t = "TAXI", sub = "Harbour Cars"}, {t = "BAG", sub = "What's in your pockets"}, {t = "SKILLS", sub = "Total level %d" % G.total_level()}, {t = "WORK", sub = "Job, course, and your record"}]
		if not Dates.all().is_empty(): it.insert(3, {t = "PLANS", sub = "%d in the diary" % Dates.all().size()})
		it.append({t = "BILLS", sub = "Rent %s. %s" % [G.gbp(Bills.flat().owed), "Overdue"] if Bills.flat().owed > 0 else ("Rent, gas, electric" if not Bills.util().dd else "Paid by the bank")})
		it.append({t = "FROM HOME", sub = "Start something at your kitchen table" if Side.all().is_empty() else "%d jobs waiting" % Side.jobs().size()})
		if Row.can_claim(): it.insert(3, {t = "INJURY LINE", sub = "Been knocked down? Claim"})
		if smart:
			for q in STORE: if q[0] in G.s.apps: it.append({t = q[1], sub = {swap = "Second-hand, near you", home = "%d owned" % G.s.props.size(), biz = "%d running" % G.s.biz.size(), gigs = "One a day", bus = w.buses.next_word() if w.buses else "", shift = "%d going today" % Shifts.today().size(), ball = "Something's on" if League.S.keys().any(func(k): return League.live(k) >= 0) else "Scores and tables", wall = "%d for sale" % Easel.mine().filter(func(p): return float(p.ask) > 0.0).size()}[q[0]], col = Color("bfeaf2")})
			it.append({t = "APP STORE", sub = "%d apps to get" % (STORE.size() - G.s.apps.size()), col = Color("bfeaf2")})
		else: it.append({t = "WORM", sub = "Best: %d" % int(G.s.flags.get("worm", 0))})
		it.append({t = "BATTERY", sub = Bills.charge_note() + (", saver on" if Bills.saver() else "")})
		it.append({t = "SETTINGS", sub = "Save, sound, picture"})
		var i: int
		if h: i = await h.home(it)
		else: i = await UI.menu("Phone", it, {cols = 2, hue = UI.BLUE, sub = "%s   Cash %s   Bank %s" % [G.clock(), G.gbp(G.s.cash), G.gbp(G.s.bank)], w = .60})
		if i < 0: break
		match it[i].t:
			"STATS": await stats()
			"MAP": await MapView.open(w)
			"PEOPLE": if await contacts(w): break
			"INJURY LINE": await w.row.claim()
			"TAXI": if await w.cabs.ring(): break
			"GOALS": await goals()
			"HELP": if await Guide.open(w): break
			"STORIES": await Tales.open(w)
			"SKILLS": await skills()
			"BAG":
				await bag(a); if bagged == "tent": break
			"WORK": await record()
			"SWAPSHOP": await swapshop(w)
			"HOMEFINDER": await a.portfolio()
			"KIPSTER": await Stays.open(w)
			"TILLROLL": await business(a)
			"SIDE GIG": await freelance()
			"TWO'S COMPANY": await Dates.company(w)
			"GULL LINE": await w.buses.app()
			"SHIFTWORK": await Shifts.open(a)
			"FULL TIME": await League.open(w)
			"WALLFLOWER": await Easel.shop()
			"PLANS": await Dates.diary(w)
			"FROM HOME": await Side.open(w)
			"BILLS": await Bills.open()
			"BATTERY": await battery()
			"APP STORE": await store()
			"WORM": if h: await h.worm()
			"SETTINGS": if await settings(w): break
	if h: await h.shut()
	if bagged == "tent": bagged = ""; await w.camp.pitch()
## A black screen: no map, no apps, only the things that belong to you and not to the phone
static func dead(w: World) -> void:
	while true:
		var pb: float = G.s.get("pbank", 0.0); var it := [{t = "SETTINGS", sub = "Save, sound, picture"}, {t = "PLUG IN THE POWER BANK", sub = "%d%% left in it" % int(pb) if G.s.inv.has("pbank") else "You haven't got one. The camping shop sells them", off = not G.s.inv.has("pbank") or pb < 1.0}]
		var i := await UI.menu("No battery", it, {hue = UI.NAVY.lightened(.2), w = .5, gauges = true, sub = "Charge it by the bed, or at a cafe, library or station."}); if i < 0: return
		if i == 0:
			if await settings(w): return
		else: Bills.bank_use(); if not Bills.flat_out(): return
static func battery() -> void:
	while true:
		var P := Bills.phone(); var left: float = Bills.batt() / 100.0 * float(P[4]) / (.42 if Bills.saver() else 1.0); var it := [{t = "BATTERY", right = Bills.charge_note(), bar = Bills.bars(), hot = UI.CORAL if Bills.batt() < 20 else Color("7fe0a0"), sub = "About %s left" % ("%d hours" % int(left) if left < 60 else "%d days" % int(left / 24.0)), off = true}]
		if Bills.smart(): it.append({t = "BATTERY SAVER", sub = "Lasts more than twice as long. The map in the corner goes away, the screen dims and nothing slides about", tick = Bills.saver()})
		if G.s.inv.has("pbank"): it.append({t = "PLUG IN THE POWER BANK", sub = "%d%% left in it" % int(G.s.get("pbank", 0.0)), off = float(G.s.get("pbank", 0.0)) < 1.0})
		var i := await UI.menu("Battery", it, {hue = UI.TEAL, sub = "%s. It charges by the bed while you sleep, if the electric's on." % P[0]}); if i < 0: return
		if it[i].t == "BATTERY SAVER": G.s.saver = not Bills.saver(); Au.play("tick")
		elif it[i].t != "BATTERY": Bills.bank_use()
## How you are, in full
static func stats() -> void:
	var it := []; const SAY := {hp = ["Get to a hospital", "Sore", "Fine"], hunger = ["Eat something, soon", "Peckish", "Full"], energy = ["Go to bed", "Flagging", "Rested"], hygiene = ["People have noticed", "Could do with a wash", "Clean"], social = ["Lonely. Go and talk to somebody", "Quiet lately", "Good company"], stam = ["Out of breath", "Catching your breath", "Ready to run"]}
	for q in Handset.NEED: if q[0] != "temp": var v := Handset.level(q[0]); it.append({t = q[1], right = "%d" % roundi(v * 100), bar = v, sub = SAY[q[0]][0 if v < .25 else (1 if v < .6 else 2)], hot = Color(q[2])})
	it.append({t = "STAMINA", right = "%d" % int(G.s.stam), bar = G.s.stam / 100.0, sub = "Comes back when you stop running", hot = Color("6fdc9a")}); var ti := it.size(); it.append({t = "TEMPERATURE", right = Coat.word(), bar = Coat.now() / 100.0, sub = "Coat and hood", hot = Coat.colour()})
	it.append({t = "CASH", right = G.gbp(G.s.cash)}); it.append({t = "BANK", right = G.gbp(G.s.bank)}); if G.s.dirty > 0.0: it.append({t = "DIRTY CASH", right = G.gbp(G.s.dirty), sub = "Can't go in the bank as it is"})
	for h in Harm.all(): it.append({t = (Harm.PART[h.p][h.sev - 1] as String).to_upper(), sub = Harm.left(h)})
	it.append({t = "MOOD", right = G.mood_word()}); it.append({t = "WANTED", right = "%d OF 5" % G.stars() if G.stars() > 0 else "NO"})
	if Rides.has(): it.append({t = (Rides.KIND[G.s.ride.k][0] as String).to_upper(), sub = "Condition", bar = G.world.rides.cond(), right = "%d%%" % roundi(G.world.rides.cond() * 100), hot = Color("7fb2c4")})
	while true:
		var pick := await UI.menu("Stats", it, {sub = "%s, %s" % [G.s.name, "unemployed" if G.s.job.id == "" else (DB.CAREERS[G.s.job.id].ranks[G.s.job.rank][0] as String).to_lower()], hue = UI.TEAL}); if pick < 0 or not UI.auto.is_empty(): return
		if pick == ti: await Coat.page(G.world); it[ti].right = Coat.word()
## What's coming up: [icon, heading, line]
static func today() -> Array:
	var l := []; var g: Array = G.goal(G.s.track)
	for q in Dates.all(): l.append(["PLANS", "%s, %s" % [Dates.first(q.who), Dates.what(q).to_lower()], "%s, %s" % [G.world.town.places[q.place].name, Dates.when(q.at)]])
	for q in Side.jobs(): if int(q[1].day) <= int(G.s.day): l.append(["FROM HOME", "%s, for %s" % [str(q[1].what).left(1).to_upper() + str(q[1].what).substr(1), q[1].who], "Due today"])
	for c in Row.cases(): l.append(["PLANS", "Court: you and " + str(c.nm), "%s, at %s." % [Row.when(c), G.world.town.places.law.name]])
	if not g.is_empty(): l.append(["GOALS", g[2], g[3]])
	for h in Harm.all(): l.append(["STATS", (Harm.PART[h.p][h.sev - 1] as String).capitalize(), Harm.left(h)])
	if G.s.job.id != "": var wk: int = G.weekday(); var off: bool = wk >= 5; l.append(["WORK", "Day off" if off else ("Work done for today" if int(G.s.job.worked) == int(G.s.day) else "Work today"), "Your next shift is on Monday." if off else ("Next shift tomorrow." if wk < 4 and int(G.s.job.worked) == int(G.s.day) else DB.CAREERS[G.s.job.id].name)])
	for v in G.s.get("due", []): if v is Dictionary and v.has("nm"): l.append(["HOMEFINDER", "Delivery", str(v.nm)])
	if Pantry.stocked() == 0: l.append(["BAG", "Nothing to eat at home", "The fridge is empty. Fresh & Save has the basics."])
	if Rides.has() and G.world.rides.cond() < .5: l.append(["SETTINGS", "Your bike", "It needs looking at." if G.s.ride.k != "wreck" else "It won't last much longer. Try the small ads in the paper."])
	if int(G.s.home) < 0 and not Bills.homeless(): l.append(["BILLS", "Rent", "%s, taken on Mondays." % G.gbp(G.s.rent_due) if Bills.flat().owed <= 0 else "You owe %s, %d weeks behind." % [G.gbp(Bills.flat().owed), Bills.flat().weeks]])
	if Bills.homeless(): l.append(["BILLS", "No fixed address", "%s gets you back into Flat 2B." % G.gbp(Bills.flat().owed + Bills.deposit())])
	elif not Bills.power() or not Bills.gas(): l.append(["BILLS", "Cut off", "The %s has gone off at home." % ("gas and electric" if not Bills.power() and not Bills.gas() else ("gas" if Bills.power() else "electric"))])
	return l
## Everybody you know, nearest friends first
static func contacts(w: World) -> bool:
	if not Handset.on: await people(w); return false
	while true:
		var ids: Array = G.s.known.keys().filter(func(k): return G.s.known[k].look != "" and G.s.known[k].get("met", -1) >= 0); ids.sort_custom(func(x, y): return float(G.s.known[x].rel) > float(G.s.known[y].rel)); var fr: Array = G.s.friends.keys().filter(func(f): return G.s.friends[f][0] > 0); var it := [{t = "HOW THEY FIT TOGETHER", sub = "Family, friends, partners, rivals", col = UI.ACID}]
		for f in fr: it.append({face = Interior.friend_look(f), t = DB.FRIENDS[f].name, sub = DB.FRIENDS[f].role, bar = G.s.friends[f][0] / 5.0, hot = Color(DB.FRIENDS[f].col)})
		for id in ids: var p: Dictionary = G.s.known[id]; it.append({face = Folk.looks(p), t = p.name if p.get("named", false) or p.num else str(Folk.kd_of(p).job), sub = ("%s. %s" % [Folk.kd_of(p).job, Folk.rank(p).capitalize()] if p.get("named", false) or p.num else "You never got their name. %s" % Folk.rank(p).capitalize()) + ("" if p.num else ". No number yet"), bar = clampf(p.rel / 100.0, 0.0, 1.0), hot = Folk.col(p)})
		var i := await UI.menu("People", it, {sub = "You don't know anybody yet. Tap somebody in the street to talk." if ids.is_empty() and fr.is_empty() else "Tap a name to ring, text or meet them."}); if i < 0: return false
		if i == 0: await people(w)
		elif i <= fr.size():
			if await friend(fr[i - 1]): return true
		elif await Folk.call_up(ids[i - 1 - fr.size()], w): return true
	return false
static func store() -> void:
	while true:
		var it := []
		for q in STORE: it.append({t = q[1], sub = q[2], right = "INSTALLED" if q[0] in G.s.apps else "GET", tick = q[0] in G.s.apps})
		var i := await UI.menu("App store", it, {hue = UI.TEAL, w = .62, look = G.s.look, anim = "phone", sub = "Tap to add or remove. Everything here is free"})
		if i < 0: return
		var k: String = STORE[i][0]
		if k in G.s.apps: G.s.apps.erase(k)
		else: G.s.apps.append(k); Au.play("good")
static func swapshop(w: World) -> void:
	if (G.s.flips as Array).is_empty(): await Ads.open(w, true); return
	var i := await UI.menu("SwapShop", [{t = "BUY", sub = "Today's ads"}, {t = "SELL", sub = "%d things to sell on" % G.s.flips.size()}], {hue = UI.TEAL, w = .5})
	if i == 0: await Ads.open(w, true)
	elif i == 1: await Ads.sell(1.0)
## Everything there is to be getting on with, on one page: what he's doing, stories to follow, then the tutorial goals
static func missions(w: World) -> void:
	var it := []; var go := []; var cur := str(G.s.track)
	for i in Tales.going(): var g := Tales.goal(i); it.append({t = g[2].to_upper(), sub = g[3], tick = Tales.tracked() == i, right = "STORY"}); go.append("@" + i)
	for i in Yarns.Y: if Tales.ready(i) and Tales.of(i).get("heard", false): it.append({t = str(Yarns.Y[i].t).to_upper(), sub = str(Yarns.Y[i].hook), right = "NEW STORY", col = Color("bfeaf2"), tick = Tales.tracked() == i}); go.append("@" + i)
	for g in DB.GOALS: if not g[0] in G.s.goals: it.append({t = g[2].to_upper(), sub = g[3], right = g[1] + ("  +" + G.gbp(g[5]) if g[5] > 0 else ""), tick = cur == g[0]}); go.append(g[0])
	var at := maxi(0, go.find(cur)); if at > 0: it.push_front(it.pop_at(at)); go.push_front(go.pop_at(at)) # what he's on is at the top
	var i := await UI.menu("Missions", it, {w = .68, hue = UI.BLUE, sub = "Do them in any order, or don't. Tap one to put it on your map."}); if i < 0 or i >= go.size(): return
	if str(go[i]).begins_with("@"): Tales.track(str(go[i]).substr(1))
	else: G.s.track = go[i]; G.s.flags.gps = "goal"
	UI.toast("On your map: " + str(it[i].t).capitalize(), UI.TEAL)
static func goals() -> void:
	while true:
		var it := []
		for g in DB.GOALS: var dn: bool = g[0] in G.s.goals; it.append({t = g[2].to_upper(), sub = "%s   %s" % [g[1], g[3]], right = "DONE" if dn else ("+" + G.gbp(g[5]) if g[5] > 0 else ""), off = dn, tick = G.s.track == g[0], col = {STORY = UI.PAPER, MIND = Color("b9f2ec"), STREET = Color("ffc4c9"), MONEY = Color("fff2a0")}[g[1]]})
		var i := await UI.menu("Goals", it, {w = .68, sub = "An optional tutorial, in any order. Tap one to put its marker on your map."})
		if i < 0: return
		G.s.track = DB.GOALS[i][0]; G.s.flags.gps = "goal"; UI.toast("On your map: " + DB.GOALS[i][2])
static func skills() -> void: await SkillSheet.open()
static func people(w: World) -> void:
	while true:
		var id := await Web.open()
		if id == "": return
		if id.begins_with("f:"): await friend(id.substr(2)); continue
		if id.begins_with("w:"): await _rumour(id.substr(2)); continue
		var p: Dictionary = G.s.known[id]
		if p.look == "" and not p.kin.is_empty(): var o: String = p.kin.keys()[0]; await UI.note(p.name, "You haven't met yet. %s is their %s. You might run into them about town." % [G.s.known[o].name, p.kin[o]], UI.BLUE); continue
		if await Folk.call_up(id, w): return
## Somebody you know only by name: what they do, whose they are, and what has been said behind their back
static func _rumour(c: String) -> void:
	var P: Array = Cast.P[c]; var l := [{t = P[3], sub = "%d years old. %s." % [P[2], P[5]], off = true}]
	for o in Cast.P:
		var known_: bool = G.s.known.has("c_" + str(o)) or (G.s.friends.has(o) and G.s.friends[o][0] > 0); if not known_: continue
		if P[7].has(o): l.append({face = CastLooks.of(o), t = Cast.P[o][0], sub = "Their %s" % P[7][o] if not " " in str(P[7][o]) else str(P[7][o]).capitalize(), off = true})
		for g in Cast.P[o][10]: if g[0] == c: l.append({face = CastLooks.of(o), t = "%s says" % Cast.first(o), sub = "\"%s\"" % g[1], off = true})
	await UI.menu(P[0], l, {hue = UI.MUTE.darkened(.4), look = CastLooks.of(c), sub = "You haven't met yet. They're about town somewhere.", w = .6})
static func friend(k: String) -> bool:
	var F: Dictionary = DB.FRIENDS[k]; var pk := []
	for n in F.perk.size(): pk.append({t = F.perk[n] if F.perk[n] != "" else "They know your name", right = str(n + 1), off = G.s.friends[k][0] < n + 1, tick = G.s.friends[k][0] >= n + 1})
	pk.append({t = "SHOW ME WHERE THEY ARE", col = UI.ACID})
	if G.s.friends[k][0] >= 1: pk.append({t = "ARRANGE TO MEET", sub = "Pick a place and a time", col = UI.ACID, off = Dates.has("f:" + k)})
	if G.s.friends[k][0] >= 2: pk.append({t = "ASK FOR A LIFT", sub = "To anywhere in town", col = UI.ACID})
	if G.s.friends[k][0] >= 2 and Cabs.works_with("f:" + k): pk.append({t = "SHARE LIFTS TO WORK", sub = "They pick you up on work days", tick = G.s.flags.get("pool", "") == "f:" + k, col = UI.ACID})
	var pi := await UI.menu(F.name, pk, {hue = Color(F.col).darkened(.2), look = Interior.friend_look(k), sub = F.role, w = .56}); if pi < 0: return false
	match str(pk[pi].t):
		"ARRANGE TO MEET": await Dates.arrange(G.world, "f:" + k); return false
		"ASK FOR A LIFT": return await G.world.cabs.ask("f:" + k)
		"SHARE LIFTS TO WORK": G.world.cabs.pool("f:" + k); return false
	if pk[pi].t == "SHOW ME WHERE THEY ARE": var p: Vector3 = G.town.places[F.place].pos; G.s.flags.wp = [p.x, p.z]; G.s.flags.gps = "own"; UI.toast("Marked on your map")
	return false
static func business(a: Acts) -> void:
	var ks: Array = G.s.biz.keys()
	if ks.is_empty(): await UI.note("Business", "You don't own one yet. Weymouth Savings on the St. Mary Street lists everything for sale. A burger van starts at %s." % G.gbp(DB.BIZ.van.price)); return
	var it := []
	for k in ks: it.append({t = str(Trades.deal(k).get("name", k)).to_upper(), right = G.gbp(G.s.biz[k].last), sub = "Yesterday's profit"})
	var i := await UI.menu("Business", it, {hue = UI.ACID})
	if i >= 0: await a.biz(ks[i])
static var bagged := ""
static func bag(a: Acts) -> void:
	while true:
		var it := [{t = "WEAPON: " + (DB.GEAR[G.s.weapon][0].to_upper() if G.s.weapon != "" else "FISTS"), sub = "Tap to swap"}, {t = "DIRTY CASH", right = G.gbp(G.s.dirty), sub = "Most places won't take it. Tap for ways to get it clean"}]
		for k in G.s.inv: it.append({t = (DB.GEAR[k][0] if DB.GEAR.has(k) else {rod = "Fishing rod", tent = "Tent", sleepbag = "Sleeping bag", pbank = "Power bank", stool = "Folding stool", guitar = "Guitar in a gig bag"}.get(k, str(k))).to_upper()})
		if not Angling.mine().is_empty(): it.append({t = "COOL BAG", right = "%d fish" % Angling.mine().size(), sub = "Worth about " + G.gbp(Angling.total()), col = Color("bfe6f2")})
		if G.s.has("fishbook"): it.append({t = "FISH BOOK", right = "%d of %d" % [G.s.fishbook.size(), Angling.SEA.size()], col = Color("bfe6f2")})
		for k in G.s.stash: if G.s.stash[k] > 0: it.append({t = DB.DRUGS[k][0].to_upper(), right = "x%d" % G.s.stash[k], col = Color("bff0bf")})
		for k in G.s.loot: if G.s.loot[k] > 0: it.append({t = DB.LOOT[k][0].to_upper(), right = "x%d" % G.s.loot[k], sub = "Pawn it", col = Color("ffd9a8")})
		it.append({t = "COAT AND HOOD", right = "ON" if Coat.on() else "OFF", sub = Coat.word()})
		it.append({t = "FOOD AT HOME", right = "%d things" % Pantry.stocked()})
		if G.s.flags.has("binder") or not Cards.mine().is_empty(): it.append({t = "CARD ALBUM", right = "%d cards" % Cards.mine().size(), sub = "Worth about " + G.gbp(Cards.total()), col = Color("d8c8ff")})
		var i := await UI.menu("Bag", it)
		if i < 0: return
		if i == 0: a.swap()
		elif i == 1:
			if await Wash.guide(a.w): return
		elif it[i].t == "TENT": 
			if G.world.camp.pitched(): UI.toast("It's already up, somewhere else.")
			else: bagged = "tent"; return
		elif it[i].t == "POWER BANK": Bills.bank_use()
		elif it[i].t == "CARD ALBUM": await Album.open()
		elif it[i].t == "COAT AND HOOD": await Coat.page(a.w)
		elif it[i].t == "COOL BAG": await Angling.bag()
		elif it[i].t == "FISH BOOK": await Angling.book()
static func record() -> void:
	var j: Dictionary = G.s.job; var r := [["Name", G.s.name], ["Job", "Unemployed" if j.id == "" else "%s, %s" % [DB.CAREERS[j.id].ranks[j.rank][0], DB.CAREERS[j.id].name]]]
	if j.id != "": r.append(["Boss's opinion", "%d%%" % int(j.perf)])
	if G.s.course.id != "": r.append(["Studying", "%s (%d/%d)" % [DB.COURSES[G.s.course.id].name, G.s.course.done, DB.COURSES[G.s.course.id].classes]])
	for q in G.s.quals: r.append(["Passed", DB.COURSES[q].name])
	var st: Dictionary = G.s.stats; r.append_array([["College ranking", "#%d" % G.college_rank()], ["Criminal record", "%.1f" % G.s.record], ["Arrests", str(int(st.arrests))], ["Days inside", str(int(st.days_inside))], ["Shifts worked", str(int(st.shifts))], ["Deals", str(int(st.deals))], ["Burglaries", str(int(st.burgles))], ["Lifetime earnings", G.gbp(st.earned)]])
	if j.id == "": await UI.report("Your life so far", r, UI.TEAL); return
	var i := await UI.menu("Work", [{t = "YOUR JOB", sub = "%s. Promotion, pay, days off" % Career.title()}, {t = "YOUR LIFE SO FAR", sub = "Everything on file"}], {hue = UI.TEAL}); if i == 0: await Career.ladder()
	elif i == 1: await UI.report("Your life so far", r, UI.TEAL)
static func freelance() -> void:
	if G.s.flags.get("free_day", -1) == G.s.day: await UI.note("No more tickets", "You've cleared the queue. New gigs tomorrow."); return
	var sc := await Mini.play("debug", {title = "Freelance", level = mini(4, int(G.lvl("tech") / 18.0)), slack = Job.knack("tech")}); G.s.flags.free_day = G.s.day; await UI.pass_time("Fixing somebody's website", 150.0 - Perk.p("te_fast", 60.0), {energy = -5.0, fun = -3.0}); G.earn(snappedf((40 + G.lvl("tech") * 3.2) * (.4 + sc * .7) * (1.2 if Bills.grade() > 1 else 1.0) * Perk.w("te_clean", 1.15), .01), false, true); G.add_xp("tech", 90 + sc * 90)
static func settings(w: World) -> bool: return await Prefs.run(w)
