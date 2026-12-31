class_name Wash
extends RefCounted
## Dirty money: every way of getting it clean, what each one keeps, how much it will take today, and where it is. It all adds up in G.s.stats.laundered.
const BOOKIE := 120.0 ## what Dead Cert will take over the counter in a day before somebody looks up
static func at_bookie() -> float: var q: Array = G.s.flags.get("bookie", [-1, 0.0]); return float(q[1]) if int(q[0]) == int(G.s.day) else 0.0
static func barred() -> bool: return int(G.s.flags.get("bookie_no", -1)) > int(G.s.day)
## A dirty stake goes down at the counter. True if the camera noticed
static func bet(st: float) -> bool:
	G.s.dirty = maxf(0.0, G.s.dirty - st); var was := at_bookie(); G.s.flags.bookie = [int(G.s.day), was + st]
	return randf() < clampf((was + st - BOOKIE * .5) / (BOOKIE * 2.0), 0.0, .7) * clampf(1.0 - G.lvl("charisma") * .006, .5, 1.0)
static func caught(w: World) -> void:
	G.s.flags.bookie_no = int(G.s.day) + 7; UI.toast("The girl behind the glass has picked up a phone, and she's stopped smiling. That's you barred for a week.", UI.CORAL)
	if w and is_instance_valid(w): w.report("Money laundering", 1.6, randf_range(12.0, 22.0))
static func ways() -> Array: ## [title, line, right, place]
	var d: float = G.s.dirty; var fr: int = int(G.s.friends.dazza[0]) if G.s.friends.has("dazza") else 0; var o := []; var left_ := 60.0 - (float(G.s.flags.changed[1]) if G.s.flags.get("changed", [-1, 0])[0] == G.s.day else 0.0)
	o.append(["CHANGE MACHINE", "Arcade or casino. £10 and £20 notes in, coins out. Loses a tenth", "%s TODAY" % G.gbp(left_), "arcade"])
	o.append(["FRUIT MACHINES", "Feed it, play it, collect. Feed it and walk off, and it rings the desk", "NO LIMIT", "arcade"])
	o.append(["THE DOGS", "Back favourites with it at Dead Cert. Winnings come back clean", "BARRED" if barred() else "ABOUT %s" % G.gbp(maxf(0.0, BOOKIE - at_bookie())), "bookies"])
	o.append(["THE CAGE", "Up to £600 a day through the casino. The house keeps %d%%" % (20 if G.s.friends.vinny[0] >= 4 else 30), "DONE TODAY" if G.s.flags.get("cage_day", -1) == G.s.day else G.gbp(600.0), "casino"])
	o.append(["DAZZA", "Swaps notes, badly", G.gbp(Goods.swap_left(fr)), "dazza"])
	o.append(["CAR BOOT", "Sundays. Buy with dirty, sell it on, bank the difference", "SUNDAY" if G.weekday() != 6 else "TODAY", "boot"])
	var b := 0.0; var n := []
	for k in G.s.biz: var q: Dictionary = Trades.deal(k); if G.s.biz[k].launder: b += float(q.get("launder", 0.0)); n.append(str(q.get("name", k)))
	o.append(["YOUR BUSINESS", "Through the books at %s, every night" % " and ".join(n) if not n.is_empty() else ("Switch it on in the business's own menu" if not G.s.biz.is_empty() else "Own a till and it all looks like chips. Launderettes are best at it"), G.gbp(b) if b > 0.0 else "", ""])
	o.append(["THE BANK", "Don't. Over £300 and they'll freeze it, keep it and ring somebody", "", ""]); return o
static func guide(w: World) -> bool: ## true if he picked somewhere to go
	while true:
		var l := ways(); var i := await UI.menu("Dirty money", l.map(func(q): return {t = q[0], sub = q[1], right = q[2]}), {hue = UI.CORAL, w = .68, sub = "%s on you. %s cleaned so far" % [G.gbp(G.s.dirty), G.gbp(G.s.stats.laundered)]}); if i < 0: return false
		var k: String = l[i][3]; var p := Vector3.INF
		if k == "dazza" and w.dazza: p = w.dazza.global_position
		elif k == "boot": p = Bend.at(Vector3(-61, 0, 16))
		elif w.town.places.has(k): p = w.town.places[k].pos
		else: p = w.nearest_shop(k)
		if p != Vector3.INF: G.s.flags.wp = [p.x, p.z]; G.s.flags.gps = "own"; Au.play("tick"); UI.toast("%s is on your map." % str(l[i][0]).capitalize(), UI.TEAL); return true
	return false
