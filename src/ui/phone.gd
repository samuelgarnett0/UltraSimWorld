class_name Phone
extends RefCounted
## The phone doubles as the pause menu.
const STORE := [["swap", "SWAPSHOP", "Second-hand anything. Cheaper than the paper, less careful"], ["home", "HOMEFINDER", "Your properties, rent and tenants"], ["biz", "TILLROLL", "Run a business from your pocket"], ["gigs", "SIDE GIG", "Freelance work by the hour"]]
static func open(a: Acts) -> void:
	var w := a.w
	while true:
		var smart: bool = int(G.s.phone) > 0; var kn := 0
		for k in G.s.known: kn += int(G.s.known[k].look != "")
		var it := [{t = "MAP", sub = "Set a marker"}, {t = "PEOPLE", sub = "%d you know, and how they fit together" % (kn + G.s.friends.values().filter(func(f): return f[0] > 0).size())}, {t = "GOALS", sub = "Optional. %d of %d done" % [G.s.goals.size(), DB.GOALS.size()]}, {t = "SKILLS", sub = "Total level %d" % G.total_level()}, {t = "BAG", sub = "Kit, stash and swag"}, {t = "WORK & RECORD", sub = "Job, exams, police"}]
		if smart:
			for q in STORE: if q[0] in G.s.apps: it.append({t = q[1], sub = {swap = "Second-hand, near you", home = "%d owned" % G.s.props.size(), biz = "%d running" % G.s.biz.size(), gigs = "One a day"}[q[0]], col = Color("bfeaf2")})
			it.append({t = "APP STORE", sub = "%d apps to get" % (STORE.size() - G.s.apps.size()), col = Color("bfeaf2")})
		it.append({t = "SAVE & SETTINGS", sub = "" if smart else "Brick phone. Phone Home sells better ones"})
		var d: Array = G.date(); var i := await UI.menu("%s %d %s" % [d[2], d[0], d[1]], it, {cols = 2, hue = UI.BLUE, look = G.s.look, anim = "phone", sub = "%s   Cash %s   Bank %s   Mood: %s" % [G.clock(), G.gbp(G.s.cash), G.gbp(G.s.bank), G.mood_word()], w = .60})
		if i < 0: return
		match it[i].t:
			"MAP": await MapView.open(w)
			"PEOPLE": await people(w)
			"GOALS": await goals()
			"SKILLS": await skills()
			"BAG": await bag(a)
			"WORK & RECORD": await record()
			"SWAPSHOP": await swapshop(w)
			"HOMEFINDER": await a.portfolio()
			"TILLROLL": await business(a)
			"SIDE GIG": await freelance()
			"APP STORE": await store()
			"SAVE & SETTINGS": if await settings(w): return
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
static func goals() -> void:
	while true:
		var it := []
		for g in DB.GOALS: var dn: bool = g[0] in G.s.goals; it.append({t = g[2].to_upper(), sub = "%s   %s" % [g[1], g[3]], right = "DONE" if dn else "+" + G.gbp(g[5]), off = dn, tick = G.s.track == g[0], col = {STORY = UI.PAPER, MIND = Color("b9f2ec"), STREET = Color("ffc4c9"), MONEY = Color("fff2a0")}[g[1]]})
		var i := await UI.menu("Goals", it, {w = .68, sub = "All optional, in any order. Tap one to put its marker on your map."})
		if i < 0: return
		G.s.track = DB.GOALS[i][0]; G.s.flags.erase("wp"); UI.toast("Tracking: " + DB.GOALS[i][2])
static func skills() -> void:
	while true:
		var ks := DB.SKILLS.keys(); var it := []
		for k in ks: var l: int = G.lvl(k); var x: float = G.xp_for(l); it.append({t = DB.SKILLS[k][0].to_upper(), right = str(l), bar = (G.s.xp.get(k, 0.0) - x) / maxf(1, G.xp_for(l + 1) - x), hot = Color(DB.SKILLS[k][2])})
		var i := await UI.menu("Skills", it, {cols = 3, w = .93, sub = "Total level %d. Tap a skill to see what it unlocks." % G.total_level(), hue = UI.BLUE})
		if i < 0: return
		var k: String = ks[i]; var un := []
		for u in DB.UNLOCKS[k]: un.append({t = u[1], right = str(u[0]), off = G.lvl(k) < u[0], tick = G.lvl(k) >= u[0]})
		await UI.menu("%s  %d" % [DB.SKILLS[k][0], G.lvl(k)], un, {hue = Color(DB.SKILLS[k][2]).darkened(.2), w = .62, sub = "%d xp. Next level in %d." % [int(G.s.xp.get(k, 0.0)), maxi(0, int(G.xp_for(G.lvl(k) + 1) - G.s.xp.get(k, 0.0)))]})
static func people(w: World) -> void:
	while true:
		var id := await Web.open()
		if id == "": return
		if id.begins_with("f:"): await friend(id.substr(2)); continue
		var p: Dictionary = G.s.known[id]
		if p.look == "" and not p.kin.is_empty(): var o: String = p.kin.keys()[0]; await UI.note(p.name, "You haven't met yet. %s is their %s. You might run into them about town." % [G.s.known[o].name, p.kin[o]], UI.BLUE); continue
		await Folk.call_up(id, w)
static func friend(k: String) -> void:
	var F: Dictionary = DB.FRIENDS[k]; var pk := []
	for n in F.perk.size(): pk.append({t = F.perk[n] if F.perk[n] != "" else "They know your name", right = str(n + 1), off = G.s.friends[k][0] < n + 1, tick = G.s.friends[k][0] >= n + 1})
	pk.append({t = "SHOW ME WHERE THEY ARE", col = UI.ACID})
	if await UI.menu(F.name, pk, {hue = Color(F.col).darkened(.2), look = Interior.friend_look(k), sub = F.role, w = .56}) == pk.size() - 1: var p: Vector3 = G.town.places[F.place].pos; G.s.flags.wp = [p.x, p.z]; UI.toast("Marked on your map")
static func business(a: Acts) -> void:
	var ks: Array = G.s.biz.keys()
	if ks.is_empty(): await UI.note("Business", "You don't own one yet. Weymouth Savings on the St. Mary Street lists everything for sale. A burger van starts at %s." % G.gbp(DB.BIZ.van.price)); return
	var it := []
	for k in ks: it.append({t = str(Trades.deal(k).get("name", k)).to_upper(), right = G.gbp(G.s.biz[k].last), sub = "Yesterday's profit"})
	var i := await UI.menu("Business", it, {hue = UI.ACID})
	if i >= 0: await a.biz(ks[i])
static func bag(a: Acts) -> void:
	while true:
		var it := [{t = "WEAPON: " + (DB.GEAR[G.s.weapon][0].to_upper() if G.s.weapon != "" else "FISTS"), sub = "Tap to swap"}, {t = "DIRTY CASH", right = G.gbp(G.s.dirty), sub = "Spends with Dazza. Wash it to buy anything real."}]
		for k in G.s.inv: it.append({t = DB.GEAR[k][0].to_upper()})
		for k in G.s.stash: if G.s.stash[k] > 0: it.append({t = DB.DRUGS[k][0].to_upper(), right = "x%d" % G.s.stash[k], col = Color("bff0bf")})
		for k in G.s.loot: if G.s.loot[k] > 0: it.append({t = DB.LOOT[k][0].to_upper(), right = "x%d" % G.s.loot[k], sub = "Pawn it", col = Color("ffd9a8")})
		it.append({t = "FOOD AT HOME", right = "%d things" % Pantry.stocked()})
		if G.s.flags.has("binder") or not Cards.mine().is_empty(): it.append({t = "CARD ALBUM", right = "%d cards" % Cards.mine().size(), sub = "Worth about " + G.gbp(Cards.total()), col = Color("d8c8ff")})
		var i := await UI.menu("Bag", it)
		if i < 0: return
		if i == 0: a.swap()
		elif it[i].t == "CARD ALBUM": await Album.open()
static func record() -> void:
	var j: Dictionary = G.s.job; var r := [["Name", G.s.name], ["Job", "Unemployed" if j.id == "" else "%s, %s" % [DB.CAREERS[j.id].ranks[j.rank][0], DB.CAREERS[j.id].name]]]
	if j.id != "": r.append(["Boss's opinion", "%d%%" % int(j.perf)])
	if G.s.course.id != "": r.append(["Studying", "%s (%d/%d)" % [DB.COURSES[G.s.course.id].name, G.s.course.done, DB.COURSES[G.s.course.id].classes]])
	for q in G.s.quals: r.append(["Passed", DB.COURSES[q].name])
	var st: Dictionary = G.s.stats; r.append_array([["College ranking", "#%d" % G.college_rank()], ["Criminal record", "%.1f" % G.s.record], ["Arrests", str(int(st.arrests))], ["Days inside", str(int(st.days_inside))], ["Shifts worked", str(int(st.shifts))], ["Deals", str(int(st.deals))], ["Burglaries", str(int(st.burgles))], ["Lifetime earnings", G.gbp(st.earned)]]); await UI.report("Your life so far", r, UI.TEAL)
static func freelance() -> void:
	if G.s.flags.get("free_day", -1) == G.s.day: await UI.note("No more tickets", "You've cleared the queue. New gigs tomorrow."); return
	var sc := await Mini.play("memory", {title = "Freelance"}); G.s.flags.free_day = G.s.day; await UI.pass_time("Fixing somebody's website", 150, {energy = -5.0, fun = -3.0}); G.earn(snappedf((40 + G.lvl("tech") * 3.2) * (.4 + sc * .7) * (1.2 if int(G.s.phone) > 1 else 1.0), .01), false, true); G.add_xp("tech", 90 + sc * 90)
static func settings(w: World) -> bool: return await Prefs.run(w)
