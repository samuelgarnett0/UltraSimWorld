class_name Dealers
## Buying and selling cars. Every car standing on a dealer's lot is for sale: walk up to it, look it over, take it out for ten minutes, argue about the price.
const LOT := {
	kingfisher = ["Kingfisher Motors", "GRANT", 1.0, [2, 7], .16, "Checked, polished and priced accordingly.", "3f63c9"],
	banger = ["Banger & Mash", "DEREK", .62, [9, 17], .74, "Every one a runner. Some of them a walker.", "d9772f"],
	halcyon = ["Halcyon Performance", "SUKI", 1.30, [0, 3], .04, "By appointment, or just walk in looking expensive.", "15151f"]}
const FAULT := { # what is wrong, how it is found, what it knocks off
	clutch = ["Slipping clutch", "The revs climb and the car doesn't.", .16, true], clock = ["Mileage wound back", "The pedals are worn smooth. Nobody does that in thirty thousand miles.", .30, false],
	rust = ["Rusty sills", "Somebody has painted over a hole. Not very well.", .20, false], cut = ["Two cars welded together", "The front half is a slightly different green underneath.", .42, false],
	brakes = ["Pulls to the left", "It wants to go home without you.", .10, true], damp = ["Leaks when it rains", "There is a small fish-tank smell and a towel under the mat.", .07, false]}
const YARD := {} # filled from the town plan: id -> Rect2
static var at := {} # slot -> lot id
static var out := {} # the car that is out on a test drive

static func week() -> int: return int(G.s.day) / 7
static func scan(w: World) -> void: ## which of the parked cars belong to a dealer
	at.clear(); out = {}
	for i in w.parking.slots.size():
		var p: Vector3 = w.parking.slots[i][0]; for k in w.town.yards: if (w.town.yards[k] as Rect2).has_point(Bend.back(p.x, p.z)):
			if k != "halcyon" and not k in at.values(): w.parking.slots[i][2] = "camper" # there is always one
			at[i] = k
	for i in G.s.get("sold", {}): if int(G.s.sold[i]) >= week(): w.parking.empty[int(i)] = (week() + 1) * 7 - 1
static func lot(q: Node3D) -> String: return at.get(q.at, "") if q is Parking.Stood else ""
static func options(w: World, q: Node3D, o: Array) -> Array: ## on a lot, the price comes first
	var k := lot(q); if k == "": return o
	var s := sheet(w, q.at); o.push_front(["LOOK AT THIS ONE", "lotcar", q, UI.ACID, "%s  ·  %s" % [s.name, G.gbp(price(s))]]); return o
static func sheet(w: World, i: int) -> Dictionary: ## the same car all week
	var s: Array = w.parking.slots[i]; return make(at[i], s[2], s[3], hash([i, week(), 77]), i)
static func make(k: String, type: String, col: String, sd: int, i := -1) -> Dictionary:
	var L: Array = LOT[k] if LOT.has(k) else ["Private sale", "SELLER", .58, [6, 15], .6]; var r := RandomNumberGenerator.new(); r.seed = sd; var age := r.randi_range(L[3][0], L[3][1]); var f := []
	if r.randf() < L[4]: f.append(FAULT.keys()[r.randi() % 6])
	if r.randf() < L[4] * .3: var g: String = FAULT.keys()[r.randi() % 6]; if not g in f: f.append(g)
	var miles := int(age * r.randf_range(6200, 11500) + r.randf_range(300, 4000)); if "clock" in f: miles = int(miles * .42)
	return {lot = k, slot = i, id = "%s%d" % [k, absi(sd) % 1000000], type = type, col = col, age = age, miles = miles / 10 * 10, faults = f, name = Car.T[type][-1], ask = snappedf(float(Car.T[type][-2]) * pow(.955, age) * L[2] * r.randf_range(.92, 1.10), 5.0), plate = 2026 - age, mot = r.randi_range(4, 28), m = clampf(r.randf_range(.05, .5) + (.25 if "clock" in f else 0.0), 0.0, .9) * Motors.SERVICE}
static func note(s: Dictionary) -> Dictionary:
	var n: Dictionary = G.s.get("carnotes", {}); G.s.carnotes = n
	if not n.has(s.id): n[s.id] = {found = [], off = 0.0, tried = -1}
	return n[s.id]
static func price(s: Dictionary) -> float:
	var n := note(s); var k: float = 1.0 - float(n.off)
	for f in n.found: k *= 1.0 - float(FAULT[f][2])
	return snappedf(G.haggle(float(s.ask) * k), 5.0)
static func worth(c: Dictionary) -> float: ## what somebody in the trade gives you for it
	if c.is_empty(): return 0.0
	var v := float(Car.T[c.type][-2]) * pow(.955, int(c.get("age", 5))) * (1.0 - .35 * clampf(float(c.get("m", 0.0)) / Motors.SERVICE, 0.0, 1.0)) * (.45 if c.get("broke", false) else 1.0) * .62
	for f in c.get("faults", []): v *= 1.0 - float(FAULT[f][2])
	return snappedf(v, 5.0)
static func tags(s: Dictionary) -> Array:
	var t := ["%d plate" % int(s.plate), "%s miles" % G.gbp(float(s.miles)).trim_prefix("£").get_slice(".", 0), "MOT %d days" % int(s.mot)]
	for f in note(s).found: t.append("- " + str(FAULT[f][0]).to_lower())
	return t

# ------------------------------------------------------------ in front of one car
static func look(w: World, q: Node3D) -> void:
	var s := sheet(w, q.at); var L: Array = LOT[s.lot]
	if G.h() < 8.0 or G.h() >= 19.0: await UI.note(L[0], "Shut. The price in the window says %s. Eight till seven." % G.gbp(price(s))); return
	var st := Store.open(L[0], L[5], Color(L[6])); await deal(w, s, st, q); st.shut()
static func office(w: World, k := "kingfisher") -> void: ## the whole stock, from the desk
	var st := Store.open(LOT[k][0], LOT[k][5], Color(LOT[k][6]))
	while true:
		var l := stock(w, k); var it := []
		for s in l: it.append({t = s.name, m = "car:%s:%s" % [s.type, s.col], sub = "%d plate, %d years old" % [s.plate, s.age], right = G.gbp(price(s)), tags = tags(s), info = "Top speed %d mph" % int(Car.T[s.type][5] * 2.6)})
		if it.is_empty(): it.append({t = "Nothing in this week", off = true, sub = "New stock on Monday"})
		var more := []; if not G.s.car.is_empty(): more.append("SELL MINE")
		var i := await st.pick(it, {verb = "THIS ONE", more = more})
		if i == -2: await sell(w, k); continue
		if i < 0 or l.is_empty(): break
		if await deal(w, l[i], st): break
	st.shut()
static func stock(w: World, k: String) -> Array:
	var l := []; for i in at: if at[i] == k and not (w.parking.empty.has(i) and w.parking.empty[i] >= G.s.day): l.append(sheet(w, i))
	l.sort_custom(func(a, b): return a.ask < b.ask); var o := []; var seen := {}
	for s in l: if int(seen.get(s.type, 0)) < 2: seen[s.type] = int(seen.get(s.type, 0)) + 1; o.append(s)
	return o
static func deal(w: World, s: Dictionary, st: Store, q = null) -> bool:
	var L: Array = LOT[s.lot]
	while true:
		var n := note(s); var p := price(s); var tried: bool = int(n.tried) == int(G.s.day); var m := "car:%s:%s" % [s.type, s.col]; var tg := tags(s); var in4 := snappedf(p * .25, 1); var per := snappedf(p * .75 * 1.12 / 6.0, .5)
		var it := [{t = "Buy it", m = m, right = G.gbp(p), tags = tg, verb = "BUY", off = not G.can_pay(p), sub = "Drive it away today", info = LOT[s.lot][5]},
			{t = "On finance", m = m, right = G.gbp(in4), tags = tg, verb = "SIGN", off = not G.can_pay(in4) or not G.s.get("hp_car", {}).is_empty(), sub = "%s now, then %s a week for six weeks" % [G.gbp(in4), G.gbp(per)], info = "Miss two payments and they come and fetch it."},
			{t = "Look it over", m = m, tags = tg, verb = "LOOK", off = n.get("looked", false), sub = "Bonnet, sills, tyres. Your eye for repairs helps", info = "Fifteen minutes with your sleeves rolled up."},
			{t = "Test drive", m = m, tags = tg, verb = "DRIVE", off = tried or q == null, sub = "Out by yourself. Bring it back inside four minutes" if q else "Walk up to it on the lot for this", info = "They keep your phone at the desk. No, they don't really."},
			{t = "Argue about the price", m = m, tags = tg, verb = "ARGUE", off = n.get("argued", -1) == int(G.s.day), sub = "Better with something to point at", info = "One go a day. %s has heard it all before." % str(L[1]).capitalize()}]
		for q2 in it: q2.head = s.name
		var i := await st.pick(it, {leave = "BACK"})
		match i:
			0:
				if await take(w, s, p, 0.0, 0): return true
			1:
				if await take(w, s, in4, per, 6): return true
			2: await inspect(s)
			3:
				if q: test(w, s, q); return true
			4: await argue(s, L)
			_: return false
	return false
static func inspect(s: Dictionary) -> void:
	var n := note(s); n.looked = true; var sc := await Mini.play("pick", {rounds = 3, title = "Look it over", sub = "Tap when something looks wrong"}); var got := []
	for f in s.faults: if not f in n.found and sc * .6 + G.lvl("repair") * .015 > (.30 if FAULT[f][3] else .42): got.append(f)
	n.found.append_array(got); G.advance(15); G.add_xp("repair", 24 + 30 * got.size())
	await UI.note("What you found", "\n".join(got.map(func(f): return FAULT[f][1])) if got.size() else ("Nothing wrong that you can see." if s.faults.is_empty() or G.lvl("repair") > 20 else "Nothing you'd swear to. There is something about it, though."))
static func argue(s: Dictionary, L: Array) -> void:
	var n := note(s); n.argued = int(G.s.day); var pts: int = n.found.size(); var i := await UI.talk(L[1], [["Go on, then. Everyone does.", "I've got a mortgage, a boat and a daughter at drama school. Be gentle.", "The price is the price. Within reason. Try me."][int(G.s.day + s.age) % 3]], {choices = ["Point at what's wrong with it" if pts else "Say you've seen one cheaper", "Be nice about it", "Go quiet and look at the clock"]})
	var k: float = .22 + G.lvl("charisma") * .010 + [.14 * pts + (.0 if pts else -.05), .10, .06 + G.lvl("business") * .008][maxi(0, i)]; G.add_xp("charisma", 22)
	if randf() < k: var cut: float = randf_range(.04, .09) + .02 * pts; n.off = minf(.28, float(n.off) + cut); Au.play("ok"); await UI.talk(L[1], ["Fine. Fine! %d per cent, and you never tell anyone it was me." % roundi(cut * 100)])
	else: await UI.talk(L[1], [["No. But I enjoyed that.", "I'd be robbing myself, and I've done that before.", "You were nearly there. You blinked."][randi() % 3]])
static func take(w: World, s: Dictionary, now: float, per: float, weeks: int) -> bool:
	var old: Dictionary = G.s.car; var back := 0.0
	if not old.is_empty():
		back = minf(worth(old), now); var full: bool = G.s.get("garage", []).size() >= 3; var ch := [{t = "PART-EXCHANGE", sub = "%s off for the %s" % [G.gbp(back), Car.T[old.type][-1]]}, {t = "KEEP BOTH", sub = "The other one goes in the lock-up" if not full else "The lock-up is full", off = full}]
		var j := await UI.menu("You already have a car", ch, {w = .44}); if j < 0: return false
		if j == 1: back = 0.0
		if not G.can_pay(now - back): UI.toast("Not enough for that.", UI.CORAL); return false
		if j == 1: G.s.garage = G.s.get("garage", []) + [old]
	if not G.pay(maxf(0.0, now - back)): return false
	own(w, s)
	if weeks > 0: G.s.hp_car = {per = per, left = weeks, due = int(G.s.day) + 7, miss = 0, name = s.name}
	if s.slot >= 0: var d: Dictionary = G.s.get("sold", {}); d[str(s.slot)] = week(); G.s.sold = d; w.parking.empty[s.slot] = (week() + 1) * 7 - 1; if w.parking.here.has(s.slot): w.parking.here[s.slot].queue_free(); w.parking.here.erase(s.slot)
	G.add_xp("business", 30); await UI.splash("Yours", "%s. It's outside your place." % s.name, UI.ACID, 1.8); return true
static func own(w: World, s: Dictionary) -> void:
	G.s.car = {type = s.type, col = s.col, fuel = .4, m = s.m, mot = int(G.s.day) + (int(s.mot) if not "rust" in s.faults else mini(6, int(s.mot))), age = s.age, faults = s.faults.duplicate()}; w.refresh_car()
static func sell(w: World, k: String) -> void:
	var v := snappedf(worth(G.s.car) * (1.0 if k != "banger" else .9), 5.0); if not await UI.yes("Sell your %s?" % Car.T[G.s.car.type][-1], "%s offers %s. Cash, now." % [str(LOT[k][1]).capitalize(), G.gbp(v)], "SELL IT", "KEEP IT"): return
	if not G.s.get("hp_car", {}).is_empty(): UI.toast("Not while there's finance on it.", UI.CORAL); return
	G.earn(v, false, true); G.s.car = {}; next(w); G.add_xp("business", 20); Au.play("notes")
static func next(w: World) -> void: ## the next one out of the lock-up, if there is one
	var g: Array = G.s.get("garage", []); if G.s.car.is_empty() and not g.is_empty(): G.s.car = g.pop_front(); UI.toast("The %s is out of the lock-up." % Car.T[G.s.car.type][-1], UI.TEAL)
	w.refresh_car()
static func swap(w: World) -> void:
	var g: Array = G.s.get("garage", []); if g.is_empty(): return
	var i := await UI.menu("The lock-up", g.map(func(c): return {t = str(Car.T[c.type][-1]).to_upper(), sub = "%d years old" % int(c.get("age", 5)), col = Color(c.col)}), {sub = "Which one comes out?"}); if i < 0: return
	var c: Dictionary = g[i]; g[i] = G.s.car; G.s.car = c; var p := w.my_car.global_transform; w.refresh_car(); w.my_car.global_transform = p; Au.play("keys", .7); Au.play("good", 1.0, -3)

# ------------------------------------------------------------ what a tired car does to you
static func faulty(f: String) -> bool: return not G.s.car.is_empty() and f in G.s.car.get("faults", [])
static func tune(c: Car, faults: Array) -> void: ## the way it drives
	c.spec = c.spec.duplicate(); if "clutch" in faults: c.spec[6] *= .62; c.spec[5] *= .86
	if "brakes" in faults: c.spec[7] *= .84
	if "cut" in faults: c.hp = 58.0
static func weekly(w: World) -> void: ## each morning: is there a payment due?
	var h: Dictionary = G.s.get("hp_car", {}); if h.is_empty() or int(G.s.day) < int(h.due): return
	h.due = int(h.due) + 7
	if G.s.bank >= h.per or G.s.cash >= h.per: 
		if G.s.bank >= h.per: G.s.bank -= h.per
		else: G.s.cash -= h.per
		h.left = int(h.left) - 1; UI.toast("Car payment: %s. %s" % [G.gbp(h.per), "%d to go." % h.left if h.left > 0 else "That's the last one. It's all yours."], UI.TEAL)
		if h.left <= 0: G.s.hp_car = {}
	else:
		h.miss = int(h.miss) + 1; UI.toast("Car payment missed." + (" One more and they'll come for it." if h.miss < 2 else ""), UI.CORAL)
		if h.miss >= 2: G.s.hp_car = {}; G.s.car = {}; next(w); await UI.note("It's gone", "Two people with a low-loader and a clipboard took the %s before breakfast." % h.name)

# ------------------------------------------------------------ out on a test drive
static func test(w: World, s: Dictionary, q: Node3D) -> void:
	note(s).tried = int(G.s.day); var home := q.global_position; var c := w.parking.real(q as Parking.Stood); tune(c, s.faults); c.set_meta("trial", true); w.parking.empty[s.slot] = G.s.day
	var L: Array = LOT[s.lot]; out = {c = c, s = s, home = home, t = 240.0, warned = false}
	var n := w.town.nearest_node(home); var A: Vector3 = w.town.nodes[n]; var bd := 1e9; var at_ := A; var d := Vector3.FORWARD # out on the road, facing along it
	for i in w.town.nodes.size(): for j: int in w.town.tadj[i]:
		var u: Vector3 = w.town.nodes[j] - w.town.nodes[i]; var p := Geometry3D.get_closest_point_to_segment(home, w.town.nodes[i] + u.normalized() * minf(12.0, u.length() * .4), w.town.nodes[j] - u.normalized() * minf(12.0, u.length() * .4)); if p.distance_to(home) < bd: bd = p.distance_to(home); at_ = p; d = u.normalized()
	at_ += Vector3(d.z, 0, -d.x) * 1.6; at_.y = Town.height(at_.x, at_.z); c.global_position = at_; c.rotation.y = atan2(-d.x, -d.z); w.player.global_position = at_ + Vector3(1.4, 0, 0); w.enter(c, true)
	UI.toast("Four minutes, then back to %s." % L[0], UI.ACID); G.s.flags.wp = [home.x, home.z]
static func tick(w: World, dt: float) -> void:
	if out.is_empty(): return
	if not is_instance_valid(out.c): out = {}; return
	var c: Car = out.c; out.t -= dt; var s: Dictionary = out.s; var far := c.global_position.distance_to(out.home)
	if w.player.car == c:
		out.moved = maxf(float(out.get("moved", 0.0)), far)
		if out.t < 60.0 and not out.warned: out.warned = true; UI.toast("A minute left. Time to turn round.", UI.ACID)
		if out.t < -20.0 or far > 700.0: gone(w)
	elif far < 45.0: # back where it came from
		var n := note(s); var got := []; for f in s.faults: if FAULT[f][3] and not f in n.found and float(out.get("moved", 0.0)) > 40.0: got.append(f)
		n.found.append_array(got); var hurt: bool = c.hp < (58.0 if "cut" in s.faults else 100.0) - 14.0; out = {}; G.s.flags.erase("wp"); w.parking.empty.erase(s.slot); w.parked.erase(c); w.cars.erase(c); c.queue_free(); G.add_xp("driving", 30)
		if hurt: var bill := snappedf(minf(float(s.ask) * .08, 600.0), 5); await UI.talk(LOT[s.lot][1], ["That was not there this morning.", "Call it %s for the paint." % G.gbp(bill)]); if not G.pay(bill): G.s.cash = 0.0
		if got.size(): await UI.note("From behind the wheel", "\n".join(got.map(func(f): return FAULT[f][1])))
		else: UI.toast("It drives as it should.", UI.TEAL)
	elif out.t < -20.0 or far > 140.0 and out.t < 120.0: gone(w)
static func gone(w: World) -> void: ## not coming back, then
	var s: Dictionary = out.s; out.c.remove_meta("trial"); out = {}; G.s.flags.erase("wp"); UI.toast("%s has rung the police about their car." % str(LOT[s.lot][1]).capitalize(), UI.CORAL); w.report("Taking a motor vehicle", 2.0, 3.0)
	var d: Dictionary = G.s.get("sold", {}); d[str(s.slot)] = week(); G.s.sold = d; w.parking.empty[s.slot] = (week() + 1) * 7 - 1
