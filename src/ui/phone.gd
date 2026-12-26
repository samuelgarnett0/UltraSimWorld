class_name Phone
extends RefCounted
## The phone doubles as the pause menu.
static func open(a: Acts) -> void:
	var w := a.w
	while true:
		var it := [{t = "MAP", sub = "Set a marker"}, {t = "GOALS", sub = "%d of %d done" % [G.s.goals.size(), DB.GOALS.size()]}, {t = "SKILLS", sub = "Total level %d" % G.total_level()}, {t = "PEOPLE", sub = "Who still picks up"}, {t = "PROPERTY", sub = "%d owned" % G.s.props.size()}, {t = "BUSINESS", sub = "%d running" % G.s.biz.size()}, {t = "BAG", sub = "Kit, stash and swag"}, {t = "WORK & RECORD", sub = "Job, quals, rap sheet"}, {t = "FREELANCE", sub = "Tech gigs from your sofa", off = G.lvl("tech") < 20}, {t = "SAVE & SETTINGS"}]
		var d: Array = G.date(); var i := await UI.menu("%s %d %s" % [d[2], d[0], d[1]], it, {cols = 2, hue = UI.BLUE, look = G.s.look, anim = "phone", sub = "%s   Cash %s   Bank %s   Mood: %s" % [G.clock(), G.gbp(G.s.cash), G.gbp(G.s.bank), G.mood_word()], w = .60})
		match i:
			-1: return
			0: await MapView.open(w)
			1: await goals()
			2: await skills()
			3: await people()
			4: await a.portfolio()
			5: await business(a)
			6: await bag(a)
			7: await record()
			8: await freelance()
			9: if await settings(w): return
static func goals() -> void:
	while true:
		var it := []
		for g in DB.GOALS: var dn: bool = g[0] in G.s.goals; it.append({t = g[2].to_upper(), sub = "%s   %s" % [g[1], g[3]], right = "DONE" if dn else "+" + G.gbp(g[5]), off = dn, tick = G.s.track == g[0], col = {STORY = UI.PAPER, MIND = Color("b9f2ec"), STREET = Color("ffc4c9"), MONEY = Color("fff2a0")}[g[1]]})
		var i := await UI.menu("Goals", it, {w = .68, sub = "Tap one to track it. Nobody's making you do any of them."})
		if i < 0: return
		G.s.track = DB.GOALS[i][0]; G.s.flags.erase("wp"); UI.toast("Tracking: " + DB.GOALS[i][2])
static func skills() -> void:
	while true:
		var ks := DB.SKILLS.keys(); var it := []
		for k in ks: var l: int = G.lvl(k); var x: float = G.xp_for(l); it.append({t = DB.SKILLS[k][0].to_upper(), right = str(l), bar = (G.s.xp.get(k, 0.0) - x) / maxf(1, G.xp_for(l + 1) - x), hot = Color(DB.SKILLS[k][2])})
		var i := await UI.menu("Skills", it, {cols = 3, w = .93, sub = "Total level %d. Tap a skill to see what it unlocks." % G.total_level(), hue = Color("3a2f8a")})
		if i < 0: return
		var k: String = ks[i]; var un := []
		for u in DB.UNLOCKS[k]: un.append({t = u[1], right = str(u[0]), off = G.lvl(k) < u[0], tick = G.lvl(k) >= u[0]})
		await UI.menu("%s  %d" % [DB.SKILLS[k][0], G.lvl(k)], un, {hue = Color(DB.SKILLS[k][2]).darkened(.2), w = .62, sub = "%d xp. Next level in %d." % [int(G.s.xp.get(k, 0.0)), maxi(0, int(G.xp_for(G.lvl(k) + 1) - G.s.xp.get(k, 0.0)))]})
static func people() -> void:
	while true:
		var ks := DB.FRIENDS.keys(); var it := []
		for k in ks: var f: Array = G.s.friends[k]; var F: Dictionary = DB.FRIENDS[k]; it.append({t = "%s  %s" % [F.arc, F.name.to_upper()], sub = F.role, right = "MAX" if f[0] >= 5 else "RANK %d" % f[0], bar = f[0] / 5.0, hot = Color(F.col)})
		var i := await UI.menu("People", it, {hue = UI.TEAL, w = .62})
		if i < 0: return
		var F: Dictionary = DB.FRIENDS[ks[i]]; var pk := []
		for n in F.perk.size(): pk.append({t = F.perk[n] if F.perk[n] != "" else "They know your name", right = str(n + 1), off = G.s.friends[ks[i]][0] < n + 1, tick = G.s.friends[ks[i]][0] >= n + 1})
		pk.append({t = "TAKE ME TO THEM", col = UI.ACID})
		if await UI.menu(F.name, pk, {hue = Color(F.col).darkened(.2), look = Interior.friend_look(ks[i]), sub = F.role, w = .56}) == pk.size() - 1: var p: Vector3 = G.town.places[F.place].pos; G.s.flags.wp = [p.x, p.z]; UI.toast("Marked on your map")
static func business(a: Acts) -> void:
	var ks: Array = G.s.biz.keys()
	if ks.is_empty(): await UI.note("Business", "You don't own one yet. Weymouth Savings on the St. Mary Street lists everything for sale. A burger van starts at %s." % G.gbp(DB.BIZ.van.price)); return
	var it := []
	for k in ks: it.append({t = DB.BIZ[k].name.to_upper(), right = G.gbp(G.s.biz[k].last), sub = "Yesterday's profit"})
	var i := await UI.menu("Business", it, {hue = UI.ACID})
	if i >= 0: await a.biz(ks[i])
static func bag(a: Acts) -> void:
	while true:
		var it := [{t = "WEAPON: " + (DB.GEAR[G.s.weapon][0].to_upper() if G.s.weapon != "" else "FISTS"), sub = "Tap to swap"}, {t = "DIRTY CASH", right = G.gbp(G.s.dirty), sub = "Spends with Dazza. Wash it to buy anything real."}]
		for k in G.s.inv: it.append({t = DB.GEAR[k][0].to_upper()})
		for k in G.s.stash: if G.s.stash[k] > 0: it.append({t = DB.DRUGS[k][0].to_upper(), right = "x%d" % G.s.stash[k], col = Color("bff0bf")})
		for k in G.s.loot: if G.s.loot[k] > 0: it.append({t = DB.LOOT[k][0].to_upper(), right = "x%d" % G.s.loot[k], sub = "Pawn it", col = Color("ffd9a8")})
		it.append({t = "KITCHEN MEALS", right = str(int(G.s.food))})
		var i := await UI.menu("Bag", it)
		if i < 0: return
		if i == 0: a.swap()
static func record() -> void:
	var j: Dictionary = G.s.job; var r := [["Name", G.s.name], ["Job", "Unemployed" if j.id == "" else "%s, %s" % [DB.CAREERS[j.id].ranks[j.rank][0], DB.CAREERS[j.id].name]]]
	if j.id != "": r.append(["Boss's opinion", "%d%%" % int(j.perf)])
	if G.s.course.id != "": r.append(["Studying", "%s (%d/%d)" % [DB.COURSES[G.s.course.id].name, G.s.course.done, DB.COURSES[G.s.course.id].classes]])
	for q in G.s.quals: r.append(["Passed", DB.COURSES[q].name])
	var st: Dictionary = G.s.stats; r.append_array([["College ranking", "#%d" % G.college_rank()], ["Criminal record", "%.1f" % G.s.record], ["Arrests", str(int(st.arrests))], ["Days inside", str(int(st.days_inside))], ["Shifts worked", str(int(st.shifts))], ["Deals", str(int(st.deals))], ["Burglaries", str(int(st.burgles))], ["Lifetime earnings", G.gbp(st.earned)]]); await UI.report("Your life so far", r, UI.TEAL)
static func freelance() -> void:
	if G.s.flags.get("free_day", -1) == G.s.day: await UI.note("No more tickets", "You've cleared the queue. New gigs tomorrow."); return
	var sc := await Mini.play("memory", {title = "Freelance"}); G.s.flags.free_day = G.s.day; await UI.pass_time("Fixing somebody's website", 150, {energy = -5.0, fun = -3.0}); G.earn(snappedf((40 + G.lvl("tech") * 3.2) * (.4 + sc * .7), .01), false, true); G.add_xp("tech", 90 + sc * 90)
static func settings(w: World) -> bool:
	while true:
		var S: Dictionary = G.settings; var q := ["LOW", "MEDIUM", "HIGH"]
		var i := await UI.menu("Settings", [{t = "SAVE NOW", sub = "Also saves by itself whenever you leave a building or sleep", col = UI.ACID}, {t = "MUSIC", right = "%d%%" % int(S.music * 100), bar = S.music}, {t = "SOUND", right = "%d%%" % int(S.sfx * 100), bar = S.sfx}, {t = "CAMERA SPEED", right = "%.1f" % S.sens}, {t = "GRAPHICS", right = q[S.quality], sub = "Crowds change next time you load"}, {t = "SCREEN SHAKE & BUZZ", right = "ON" if S.shake else "OFF"}, {t = "QUIT TO TITLE", col = Color("ffc4c4")}], {hue = Color("3a2f8a")})
		match i:
			-1: return false
			0:
				if G.stars() > 0: UI.toast("Not with the police after you.", UI.CORAL)
				else: G.save(); UI.toast("Saved.")
			1: S.music = 0.0 if S.music >= .99 else minf(1, snappedf(S.music + .2, .1))
			2: S.sfx = 0.0 if S.sfx >= .99 else minf(1, snappedf(S.sfx + .2, .1))
			3: S.sens = .5 if S.sens >= 1.9 else S.sens + .25
			4: S.quality = (S.quality + 1) % 3; w.quality()
			5: S.shake = not S.shake
			6:
				if await UI.yes("Quit?", "Your game saves first, unless the police are after you.", "QUIT", "STAY"):
					if G.stars() == 0: G.save()
					w.live = false; Main.quit_to_title.call_deferred(); return true
		G.save_settings(); Au.vol()
	return false
