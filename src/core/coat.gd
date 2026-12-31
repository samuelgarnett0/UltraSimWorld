class_name Coat
extends RefCounted
## Too hot, too cold, and what to do about it. G.s.temp runs from 0, frozen, to 100, boiled; about 50 is comfortable.
## The coat is on, or off and in the bag (look.bare). Over a uniform it is look.over, which jacket. look.hood: up or down.
const COLD := 26.0; const HOT := 76.0
const DAY := [8.5, 8.5, 10.5, 13.5, 16.5, 19.5, 21.5, 21.5, 19.0, 15.5, 12.0, 9.5] # a usual afternoon on this coast, by the month
const NIGHT := [4.0, 3.5, 4.5, 6.0, 9.0, 12.0, 14.0, 14.5, 12.5, 10.0, 7.0, 5.0]
static func now() -> float: return float(G.s.get("temp", 50.0))
static func air() -> float: ## degrees out of doors
	var m := Weather.month(); var s := .5 - .5 * cos((G.h() - 4.0) / 24.0 * TAU); var w: World = G.world; var r: float = w.dn.rainy if w and w.dn else 0.0
	return lerpf(NIGHT[m], DAY[m], s) - 3.0 * r + 3.0 * sin(int(G.s.day) * 2.39) # some days are better than others
static func _jacket(l: Dictionary) -> Array: return Look.FIT.jacket[int((l.get("fit", {}) as Dictionary).get("jacket", 0)) % Look.FIT.jacket.size()]
static func kitted(l: Dictionary) -> bool: return _jacket(l).size() > 4 # a uniform, pyjamas or a football shirt, with no coat of its own
static func on() -> bool: var l: Dictionary = G.s.look; return l.has("over") if kitted(l) else not bool(l.get("bare", false))
static func hood() -> bool: return on() and bool(G.s.look.get("hood", false))
## Where he would be heading if nothing changed, on the same scale
static func aim() -> float:
	var w: World = G.world; if w == null: return 50.0
	var c := on(); var d := air()
	if w.inside: # warm enough indoors, and an open coat; his own flat is only as warm as the meter
		d = maxf(d, 20.5 if w.in_key != "home" or Bills.gas() or not Bills.cold() else 12.0); return clampf(50.0 + (d + (3.0 if c else 0.0) - 20.5) * 5.0, 0.0, 100.0)
	if w.player.car or w.rides.on and w.rides.kind == "bus": return clampf(50.0 + (lerpf(d, 20.5, .8) + (3.0 if c else 0.0) - 20.5) * 5.0, 0.0, 100.0)
	var wet := float(G.s.hair.get("wet", 0.0)); var run := clampf(Vector2(w.player.velocity.x, w.player.velocity.z).length() / 6.0, 0.0, 1.0) if not w.rides.on else -.3
	return clampf(50.0 + (d + (10.5 if c else 1.0) + (1.0 if hood() else 0.0) - (4.0 * wet) + 3.0 * run - 19.0) * 4.6, 0.0, 100.0)
static func passed(hr: float) -> void:
	if G.world == null or Bills.asleep: G.s.temp = lerpf(now(), 50.0, minf(1.0, hr)); return
	var was := now(); G.s.temp = lerpf(was, aim(), 1.0 - exp(-hr * .9)); var t := now(); var n: Dictionary = G.s.needs
	if t < COLD: n.energy = maxf(0.0, n.energy - 2.0 * hr); n.hunger = maxf(0.0, n.hunger - 1.6 * hr)
	elif t > HOT: n.energy = maxf(0.0, n.energy - 2.4 * hr); n.hygiene = maxf(0.0, n.hygiene - 4.0 * hr)
	if t < 7.0: G.s.hp = maxf(minf(G.s.hp, 35.0), G.s.hp - 2.5 * hr) # wears him down. Never finishes him off
	if hr > .2: return
	if was >= COLD and t < COLD: G.say("You're getting cold." + (" Your coat's in your bag." if _can() and not on() else ""), UI.TEAL)
	elif was <= HOT and t > HOT: G.say("You're getting too hot." + (" Take your coat off." if on() else ""), UI.CORAL)
static func word() -> String:
	var t := now(); return "Freezing" if t < 12.0 else "Cold" if t < COLD else "A bit chilly" if t < 38.0 else "Comfortable" if t < 63.0 else "Warm" if t <= HOT else "Too hot" if t < 90.0 else "Boiling"
static func colour() -> Color: var t := now(); return Color("6fc4f2") if t < 38.0 else Color("6fdc9a") if t < 63.0 else Color("f3b45b") if t <= HOT else UI.CORAL
# ------------------------------------------------------------ on, off, up, down
static func _own_bag() -> int: return int((G.s.look.get("fit", {}) as Dictionary).get("bag", 0)) if not kitted(G.s.look) else int(Outfit.kit().own.get("bag", 0))
static func _home() -> bool: var w: World = G.world; return w != null and w.inside != null and w.in_key == "home" and w.burgle.is_empty() and w.in_home == (-2 if int(G.s.home) < 0 else int(G.s.home))
static func _can() -> bool: return _own_bag() != 1 or _home() # without a bag there is nowhere to put it but the hook at home
static func swap(w: World) -> void:
	var l: Dictionary = G.s.look; var was := on()
	if not _can(): UI.toast("You've no bag to put it in. It'll have to wait till you're home." if was else "Your coat's at home.", UI.CORAL); return
	w.player.h.flex.act("shrug", 1.0); Au.play("whoosh", .8, -9)
	if not kitted(l): l.bare = was
	elif was: l.erase("over")
	else: l.over = int(Outfit.kit().own.get("jacket", 0))
	if was: l.hood = false
	_dress(w); UI.toast(("Coat off, and in your bag" if _own_bag() != 1 else "Coat on the hook") if was else "Coat on", UI.TEAL)
static func flip(w: World) -> void:
	if not on(): return
	G.s.look.hood = not hood(); Au.play("whoosh", 1.3, -10); w.player.h.flex.act("roll", .9); _dress(w)
static func _dress(w: World) -> void: if w and w.player: w.player.dress()
## Worth a button of its own when the weather says so
static func ctx(w: World) -> Array:
	if w.inside or w.player.car: return []
	var t := now(); var a := aim(); var wet: bool = w.dn.rainy > .45 and not Weather.sheltered(w)
	if on():
		if t > 64.0 and a > HOT and _can(): return [["TAKE YOUR COAT OFF", "coat", null, UI.TEAL, word()]]
		if wet and not hood(): return [["PUT YOUR HOOD UP", "hood", null, UI.TEAL]]
		if hood() and w.dn.rainy < .1 and t > 38.0: return [["PUT YOUR HOOD DOWN", "hood", null, UI.TEAL]]
	elif _can() and (t < 38.0 and a < 32.0 or wet and a < 60.0): return [["PUT YOUR COAT ON", "coat", null, UI.TEAL, word() if t < 38.0 else "It's raining"]]
	return []
static func page(w: World) -> void:
	while true:
		var c := on(); var it := [{t = "TAKE YOUR COAT OFF" if c else "PUT YOUR COAT ON", sub = ("It goes in your bag" if _own_bag() != 1 else "It goes on the hook at home") if c else ("It's in your bag" if _own_bag() != 1 else "It's at home"), off = not _can()}, {t = "HOOD DOWN" if hood() else "HOOD UP", sub = "Keeps your hair dry", off = not c}]
		var i := await UI.menu("Temperature", it, {hue = UI.TEAL, w = .5, sub = "%s. It's %d degrees outside." % [word(), roundi(air())]}); if i < 0: return
		if i == 0: swap(w)
		else: flip(w)
		if not UI.auto.is_empty() or Handset.on == null: return
# ------------------------------------------------------------ how it looks
## The clothes to draw for this look: a uniform with his coat over it, or his T-shirt with the coat off
static func shown(l: Dictionary) -> Dictionary:
	var f: Dictionary = l.get("fit", {})
	if kitted(l):
		if not l.has("over"): return f
		var o: Dictionary = f.duplicate(); o.jacket = int(l.over); return o
	return f
static func shirt(l: Dictionary) -> Dictionary: ## {} with the coat on
	if kitted(l) or not bool(l.get("bare", false)): return {}
	var e: Array = Look.FIT.tee[int((l.get("fit", {}) as Dictionary).get("tee", 0)) % Look.FIT.tee.size()]; var c: String = (e[1] as Dictionary).get(3, "eef0f2"); var o := {both = 1, top = 0, a = c, b = c}
	if e.size() > 3 and e[3].size() > 2: o.print = e[3]
	return o
