class_name Groceries
extends RefCounted
## Food without putting your shoes on. Fresh & Save bring a shop round in a slot; the takeaways send somebody on a moped.
## G.s.drops = [{day, at, items {ingredient: how many}, cost}]  G.s.moped = [{at (minutes since the start), what [FOOD keys], from}]
const AISLE := [["dairy", "FRIDGE"], ["veg", "FRUIT AND VEG"], ["bread", "BREAD"], ["meat", "MEAT AND FISH"], ["tins", "TINS, PASTA AND RICE"], ["baking", "BAKING"], ["frozen", "FREEZER"], ["drinks", "TEA AND COFFEE"]]
const SLOT := [[9.0, "9 to 10 in the morning", 3.5], [13.0, "1 to 2 in the afternoon", 2.0], [18.0, "6 to 7 in the evening", 4.0], [21.0, "9 to 10 at night", 1.5]]
const MOPED := [["chippy", "The Salty Plaice", 11.0, 22.0], ["kebab", "Kebab house", 16.0, 27.0], ["cafe", "Bean Machine", 7.0, 17.0]]
const MIN_ := 15.0
static func vans() -> Array:
	if not G.s.has("drops"): G.s.drops = []
	return G.s.drops
static func mopeds() -> Array:
	if not G.s.has("moped"): G.s.moped = []
	return G.s.moped
static func now() -> float: return int(G.s.day) * 1440.0 + G.s.min
static func open(w: World) -> void:
	while true:
		var it := [{t = "FRESH & SAVE", sub = "Your shop, brought to the door. £15 and over"}]
		for q in MOPED: var on: bool = G.h() >= q[2] and G.h() < q[3]; it.append({t = (q[1] as String).to_upper(), sub = "About half an hour, £2.50 on a moped" if on else "Opens at %s" % ("%d:00" % int(q[2])), off = not on})
		for v in vans(): it.append({t = "ON ITS WAY", sub = "%d things, %s" % [v.items.values().reduce(func(a, b): return a + b, 0), _when(v)], right = G.gbp(v.cost), off = true})
		for m in mopeds(): it.append({t = "ON A MOPED", sub = ", ".join(m.what.map(func(f): return DB.FOOD[f][0])), right = "%d min" % maxi(1, int(float(m.at) - now())), off = true})
		var i := await UI.menu("Doorstep", it, {hue = UI.ACID, w = .62, sub = "Food, brought to you."}); if i < 0: return
		if i == 0: await shop()
		elif i <= MOPED.size(): await takeaway(MOPED[i - 1], w)
static func _when(v: Dictionary) -> String: return ("today" if int(v.day) == int(G.s.day) else "tomorrow") + ", " + str(SLOT.filter(func(s): return is_equal_approx(s[0] * 60.0, float(v.at)))[0][1])
static func total(b: Dictionary) -> float:
	var t := 0.0
	for k in b: t += float(Pantry.ING[k][1]) * b[k]
	return t
static func shop() -> void:
	var b := {}
	while true:
		var t := total(b); var it := AISLE.map(func(a): return {t = a[1], sub = "%d in the basket" % b.keys().filter(func(k): return Pantry.ING[k][3] == a[0]).reduce(func(s, k): return s + b[k], 0)})
		it.append({t = "THE USUAL", sub = "Bread, milk, eggs, tins and something green"}); it.append({t = "CHECK OUT", right = G.gbp(t), sub = "Pick a slot" if t >= MIN_ else "%s more to go" % G.gbp(MIN_ - t), off = t < MIN_})
		var i := await UI.menu("Fresh & Save", it, {hue = UI.ACID, cols = 2, w = .7, sub = "Basket %s. Same prices as the shop." % G.gbp(t)}); if i < 0: return
		if i == AISLE.size(): for k in ["bread", "milk", "eggs", "beans", "potato", "cheese", "carrot", "spag", "tomtin", "chicken", "tea"]: b[k] = int(b.get(k, 0)) + 1
		elif i == AISLE.size() + 1: if await _slot(b): return
		else: await _aisle(AISLE[i], b)
static func _aisle(a: Array, b: Dictionary) -> void:
	var ks := Pantry.ING.keys().filter(func(k): return Pantry.ING[k][3] == a[0])
	while true:
		var it := ks.map(func(k): return {t = str(Pantry.ING[k][0]).to_upper(), sub = "%d in the basket" % b[k] if b.has(k) else "Lasts %d meal%s" % [Pantry.ING[k][2], "" if int(Pantry.ING[k][2]) == 1 else "s"], right = G.gbp(Pantry.ING[k][1]), tick = b.has(k)})
		if ks.any(func(k): return b.has(k)): it.append({t = "PUT THESE BACK", sub = "Take everything from this aisle out of the basket"})
		var i := await UI.menu(str(a[1]).capitalize(), it, {hue = UI.ACID, cols = 2, w = .7, sub = "Tap to add one. Basket %s" % G.gbp(total(b))}); if i < 0: return
		if i >= ks.size(): for k in ks: b.erase(k)
		else: b[ks[i]] = int(b.get(ks[i], 0)) + 1; Au.play("tick")
static func _slot(b: Dictionary) -> bool:
	var l := []; for d in 2: for s in SLOT: if d == 1 or G.h() < s[0] - 1.5: l.append([d, s])
	var t := total(b); var i := await UI.menu("When?", l.map(func(q): return {t = ["TODAY", "TOMORROW"][q[0]], sub = q[1][1], right = "+" + G.gbp(q[1][2])}), {hue = UI.ACID, sub = "Your shop comes to %s." % G.gbp(t)}); if i < 0: return false
	var c: float = t + l[i][1][2]; if not G.pay(snappedf(c, .01)): return false
	vans().append({day = int(G.s.day) + int(l[i][0]), at = l[i][1][0] * 60.0, items = b.duplicate(), cost = c}); G.s.stats.meals = int(G.s.stats.get("meals", 0)); UI.toast("Booked: %s, %s." % [["today", "tomorrow"][l[i][0]], l[i][1][1]], UI.TEAL); return true
static func takeaway(q: Array, w: World) -> void:
	if Nosy.here(w) == "": UI.toast("They only deliver to somebody's door. Be at home.", UI.CORAL); return
	var b := []; var ks := DB.FOOD.keys().filter(func(k): return DB.FOOD[k][4] == q[0] and float(DB.FOOD[k][1]) > 0.0)
	while true:
		var t: float = b.reduce(func(s, k): return s + float(DB.FOOD[k][1]), 0.0); var it := ks.map(func(k): return {t = str(DB.FOOD[k][0]).to_upper(), right = G.gbp(DB.FOOD[k][1]), sub = "%d ordered" % b.count(k) if k in b else "", tick = k in b}); it.append({t = "ORDER IT", right = G.gbp(t + 2.5), off = b.is_empty(), sub = "With £2.50 for the moped"})
		var i := await UI.menu(q[1], it, {hue = UI.ACID, cols = 2, w = .7, sub = "Tap to add one."}); if i < 0: return
		if i < ks.size(): if b.size() < 6: b.append(ks[i]); Au.play("tick")
		elif G.pay(t + 2.5): mopeds().append({at = now() + randi_range(22, 38), what = b, from = q[1]}); UI.toast("Ordered. Half an hour, give or take a level crossing.", UI.TEAL); return
static func tick(w: World) -> void:
	if w.busyact or UI.depth > 0: return
	for v: Dictionary in vans():
		if now() < int(v.day) * 1440.0 + float(v.at) + 12.0: continue
		vans().erase(v); for k in v.items: if Pantry.ING.has(k): Pantry.add(k, int(v.items[k]))
		Au.play("chime"); UI.toast("Your shop's here, and it's all in the kitchen." if Nosy.here(w) != "" else "Fresh & Save left your shop with the neighbour, who's put it in your kitchen. They've a key. Apparently.", UI.TEAL); return
	for m: Dictionary in mopeds():
		if now() < float(m.at): continue
		mopeds().erase(m)
		if Nosy.here(w) == "": UI.toast("The moped came and you weren't in. He's eaten it. He left a review.", UI.CORAL); return
		await _door(w, m); return
static func _door(w: World, m: Dictionary) -> void:
	w.busyact = true; Au.play("knock"); var c := await UI.talk("THE MOPED", [["It's still hot. I came through the red one.", "Is this you? It says 'the one with the door'.", "I've not opened it. I've SMELT it."][randi() % 3]], {col = UI.ACID, choices = ["Cheers, mate.", "Here, keep the change. (£2)"]}); if c == 1 and G.pay(2.0): G.add_xp("charisma", 8)
	var h := 0.0; var f := 0.0; for k in m.what: h += float(DB.FOOD[k][2]); f += float(DB.FOOD[k][3])
	w.player.h.play("eat"); await UI.pass_time("Out of the box, on the sofa", 20); G.s.needs.hunger = minf(100.0, float(G.s.needs.hunger) + h); G.s.needs.social = minf(100.0, float(G.s.needs.social) + minf(f * .3, 8.0)); w.player.h.play("idle"); G.s.stats.meals = int(G.s.stats.get("meals", 0)) + 1; w.busyact = false
