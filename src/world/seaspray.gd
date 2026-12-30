class_name Seaspray
extends RefCounted
## The holiday park on Portland: a van by the night or by the week, and the ones that are for sale. State: G.s.van = {id, till}
const NIGHT := 32.0; const WEEK := 165.0
static func vans(w: World) -> Array: return w.town.buildings.filter(func(b): return b.kind == "static")
static func mine(id: int) -> bool: var v: Dictionary = G.s.get("van", {}); return not v.is_empty() and int(v.id) == id and int(v.till) >= int(G.s.day)
static func left() -> int: return int(G.s.get("van", {}).get("till", -1)) - int(G.s.day)
static func desk(w: World) -> void:
	var hue := Color("2f6fa8"); var on := left() >= 0; var n := "" if not on else str(w.town.buildings[int(G.s.van.id)].addr).get_slice(" ", 0)
	var it := [{t = "A VAN FOR THE NIGHT" if not on else "ONE MORE NIGHT", right = G.gbp(NIGHT), off = not G.can_pay(NIGHT), sub = "Out by noon. The key's on a wooden fish"}, {t = "A VAN FOR THE WEEK" if not on else "ANOTHER WEEK", right = G.gbp(WEEK), off = not G.can_pay(WEEK), sub = "Gas and electric included. Plenty of people never leave"}, {t = "THE ONES FOR SALE", sub = "Yours for good. Site fees are in the price"}, {t = "WHAT'S ON TONIGHT", sub = "Open mic, half past six till eleven. Eyes Down on the machines, all day"}]
	var i := await UI.menu("Seaspray", it, {hue = hue, sub = "You're in number %s, %s" % [n, "till tomorrow" if left() < 1 else "for %d more nights" % (left() + 1)] if on else "Thirteen vans, one kettle each"})
	match i:
		0, 1:
			if not on: G.s.van = {id = empty(w), till = int(G.s.day) - 1}
			G.pay(NIGHT if i == 0 else WEEK); G.s.van.till = int(G.s.van.till) + (1 if i == 0 else 7); var b: Dictionary = w.town.buildings[int(G.s.van.id)]; TownMap.mark(b.pos, 60.0); G.s.flags.wp = [b.door.x, b.door.z]; G.s.flags.gps = "own"; UI.toast("The key to number %s. It's on a wooden fish." % str(b.addr).get_slice(" ", 0), UI.TEAL)
		2: await sales(w)
		3: await UI.talk("NADIA", ["Des runs the stage. Des has always run the stage. We don't know who hired Des.", "Get up and do something if you like. Anything. It's that or his ventriloquism."])
static func empty(w: World) -> int: ## the first one nobody has
	for b in vans(w): if not G.s.props.has(str(b.id)): return int(b.id)
	return int(vans(w)[0].id)
static func sales(w: World) -> void:
	var l := vans(w).filter(func(b): return not G.s.props.has(str(b.id))); l.sort_custom(func(a, b): return a.price < b.price); l = l.slice(0, 6)
	var i := await UI.menu("For sale", l.map(func(b): return {t = str(b.addr).get_slice(" Seaspray", 0).insert(0, "NUMBER "), right = G.gbp(b.price), sub = "One room, a bathroom you can touch both sides of" + (", decking" if int(b.price) % 3 == 0 else "")}), {hue = Color("2f6fa8"), sub = "Cash, or through Hartley & Crumb if you need a mortgage"}); if i < 0: return
	var b: Dictionary = l[i]; if not G.can_pay(b.price): await UI.note("Not today", "You're %s short. Hartley & Crumb can sort a mortgage: a fifth up front." % G.gbp(b.price - G.s.cash - maxf(0.0, G.s.bank))); return
	if not await UI.yes("Buy number %s?" % str(b.addr).get_slice(" ", 0), "%s, all in. It comes with everything you can see." % G.gbp(b.price), "BUY IT", "NOT YET", UI.TEAL): return
	if not G.buy_home(b, false): return
	await UI.splash("It's yours", b.addr, UI.TEAL, 1.8)
