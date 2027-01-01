class_name Nosy
extends RefCounted
## What he keeps at home that isn't his. A few bits nobody minds. A front room like a branch of Comet, and somebody over the road starts counting tellies.
## In a home's layout a stolen thing is "l_" and its name. G.s.watch = {home: {stage 1 a remark, 2 they've rung, day the search}}
const FREE := 3
static func is_(k: String) -> bool: return k.begins_with("l_") and DB.LOOT.has(k.substr(2))
static func name_(k: String) -> String: return str(DB.LOOT[k.substr(2)][0]) if is_(k) else str(DB.FURN[k][0]) if DB.FURN.has(k) else k.capitalize()
static func out(home: String) -> Array: return (G.s.furn.get(home, []) as Array).filter(func(it): return is_(it[0]))
static func watch() -> Dictionary:
	if not G.s.has("watch"): G.s.watch = {}
	return G.s.watch
static func chance(n: int) -> float: return clampf((n - FREE) * .085, 0.0, .7) * Perk.fx("crime")
static func word(n: int) -> String: return "Nobody would look twice" if n <= FREE else ("The woman over the road has slowed down twice" if n <= FREE + 3 else "It looks like the back of a lorry in here")
static func day() -> void: ## at midnight
	for h in G.s.furn:
		var n := out(h).size(); var q: Dictionary = watch().get(h, {}); if int(q.get("stage", 0)) >= 2: continue
		if n <= FREE: watch().erase(h); continue
		if randf() > chance(n) * (1.0 if q.is_empty() else 1.5): continue
		if q.is_empty(): watch()[h] = {stage = 1}; UI.toast("A note through the door: \"%s\"" % ["Lovely tellies. All of them. Yours, are they? No. 9", "You do get a lot of deliveries at 3am! Just saying x", "I've started a list. It's only a hobby. Flat 4"][randi() % 3], UI.CORAL)
		else: watch()[h] = {stage = 2, day = int(G.s.day) + 1}; UI.toast("A text from a neighbour who likes you: \"She's rung them. They're coming tomorrow. I didn't say anything.\"", UI.CORAL)
static func here(w: World) -> String: return str(w.in_home) if w.inside != null and w.in_key == "home" and w.burgle.is_empty() else ""
static func tick(w: World) -> void: ## they come between nine and eight, whether he's in or not
	for h: String in watch().keys():
		var q: Dictionary = watch()[h]; if int(q.stage) < 2 or int(G.s.day) < int(q.day) or int(G.s.day) == int(q.day) and G.h() < 9.0: continue
		if here(w) == h:
			if w.busyact or UI.depth > 0 or G.h() >= 20.0 or G.h() < 9.0: continue
			watch().erase(h); await search(w, h); return
		if int(G.s.day) > int(q.day) or G.h() >= 20.0: watch().erase(h); _taken(h, true); return
static func _take(h: String) -> Array:
	var l := out(h); var f: Array = G.s.furn.get(h, [])
	for it in l: f.erase(it)
	return l
static func _taken(h: String, away: bool) -> void:
	var n := _take(h).size(); if n == 0: UI.toast("A card on the mat: \"We called and had a look round. Sorry for any inconvenience. Dorset Police\"", UI.TEAL); return
	UI.toast("The police have been in. They took %d things that weren't yours, and left the door on the latch." % n, UI.CORAL); G.commit("Handling stolen goods", minf(2.6, .5 + n * .18), away)
static func search(w: World, h: String) -> void:
	w.busyact = true; Au.play("knock"); var n := out(h).size(); var lk: Dictionary = w.cops[0].look if not w.cops.is_empty() else {}; var o := {look = lk, col = UI.BLUE}
	var c := await UI.talk("PC LOCKYER", ["Morning. Dorset Police. We've had a call about some televisions.", "We've a warrant. It's got your name on and everything."], o.merged({choices = ["Come in. Mind the carpet.", "It's all mine. I've got receipts somewhere.", "Could you come back in ten minutes?"]}))
	if c == 2: await UI.talk("PC LOCKYER", ["No."], o)
	await UI.pass_time("Standing in the kitchen while they look", 35, {social = -4.0})
	if n == 0: await UI.talk("PC LOCKYER", ["Well. That's a very tidy flat. Somebody over the road's got too much time on their hands.", "Sorry to have troubled you."], o); G.add_xp("stealth", 90); w.busyact = false; return
	if c == 1 and n <= 6 and randf() < .12 + G.lvl("charisma") * .008 + G.lvl("law") * .008: await UI.talk("PC LOCKYER", ["...Right. And you bought %s. From a man. In a car park." % ("all of these" if n > 1 else "this"), "I can't prove you didn't. Yet."], o); G.add_xp("charisma", 120); G.add_xp("law", 60); w.busyact = false; return
	var l := _take(h); var big := n >= 7; await UI.talk("PC LOCKYER", ["%s. %s%s. That's off my list, that is." % [name_(l[0][0]), name_(l[-1][0]) if n > 1 else "Just the one", " And the rest" if n > 2 else ""], "You're coming with us." if big else "We're taking them, and you're getting a fine. Count yourself lucky I'm off at six."], o)
	Deco.redo(w, G.s.furn[h].duplicate(true)); w.busyact = false
	if big: G.commit("Handling stolen goods", minf(3.2, .9 + n * .2)); await w.arrest()
	else:
		var fine := 40.0 * n; var b := minf(fine, maxf(0.0, G.s.bank)); G.s.bank -= b; var cs := minf(fine - b, G.s.cash); G.s.cash -= cs; UI.toast("Fined %s. They took %d thing%s." % [G.gbp(fine), n, "" if n == 1 else "s"], UI.CORAL)
