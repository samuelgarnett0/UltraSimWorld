class_name Outfit
extends RefCounted
## What the lead has on: their own clothes, the uniform or pyjamas. And how clean each of them is.
## G.s.worn = {on, own = the parts of their own outfit, dirt = {own, work, pjs: 0 to 100}, wet = {set: when it is dry}}. What is worn now is always G.s.look.fit
const PARTS := ["jacket", "trim", "tee", "trousers", "trainers", "bag"]
const WORK := {retail = ["Work tabard", "Your Fresh & Save tabard"], kitchen = ["Chip shop polo", "Your chip shop polo. It knows what you did"], health = ["Hospital polo", "Your hospital polo"], docks = ["Dockers' hi-vis", "Your hi-vis"], tech = ["", ""], law = ["Office blazer", "Your one good blazer"], garage = ["Garage overalls", "Your overalls. The oil is part of them now"], homes = ["Office blazer", "Your one good blazer"], bank = ["Office blazer", "Your one good blazer"], school = ["", ""], pt = ["Gym polo", "Your gym polo. It says STAFF, so people ask you things"], casino = ["Croupier's waistcoat", "Your waistcoat. No pockets, on purpose"]}
const NAMES := {own = "your clothes", work = "your uniform", pjs = "your pyjamas", foot = "your football kit", rug = "your rugby kit", cric = "your cricket whites", golf = "your golf things"}
const SMELLS := 60.0
static func up(t: String) -> String: return t.left(1).to_upper() + t.substr(1)
static func kit() -> Dictionary:
	if not G.s.has("worn"): G.s.worn = {on = "own", own = {}, dirt = {own = 12.0, work = 0.0, pjs = 0.0}, wet = {}}
	return G.s.worn
static func on() -> String: return kit().on
static func dirt(k := "") -> float: return float(kit().dirt.get(on() if k == "" else k, 0.0))
static func smelly() -> bool: return dirt() >= SMELLS
static func find(part: String, name: String) -> int:
	for i in Look.FIT[part].size(): if Look.FIT[part][i][0] == name: return i
	return 0
static func has_uniform() -> bool: return str(G.s.job.id) != "" and WORK.has(G.s.job.id) and WORK[G.s.job.id][0] != ""

static func barefoot() -> bool: return Look.FIT.trainers[int(G.s.look.get("fit", {}).get("trainers", 0)) % Look.FIT.trainers.size()][0] == "Barefoot"
## His shoes with nobody in them, to stand by the bed
static func left(h: Hero) -> MeshInstance3D: return h.shoes_alone()
static func parts(k: String) -> Dictionary:
	var she: bool = int(G.s.look.get("sex", 0)) == 1
	match k:
		"work": return {jacket = find("jacket", WORK[G.s.job.id][0]), bag = 1, trousers = own_part("trousers") if she else 0, trainers = own_part("trainers")}
		"pjs": return {jacket = find("jacket", "Pyjama top"), bag = 1, trousers = find("trousers", "Pyjama bottoms"), trainers = find("trainers", "Sliders and socks")}
		"foot": return _kit("Anchors shirt", "Anchors shorts", "Black")
		"rug": return _kit("Breakers shirt", "Breakers shorts", "Black")
		"cric": return _kit("Cricket whites", "Cricket trousers", "White")
		"gym": return _kit("Gym top", "Gym shorts", "Blue")
		"golf": return _kit("Golf polo", "Cricket trousers", "White")
	return kit().own.duplicate()
static func _kit(a: String, b: String, c: String) -> Dictionary: return {jacket = find("jacket", a), bag = 1, trousers = find("trousers", b), trainers = find("trainers", c)}
static func own_part(p: String) -> int:
	if on() == "own": return int(G.s.look.get("fit", {}).get(p, 0))
	return int(kit().own.get(p, 0))
## Make-up, nails and hair stay as they are; only the clothes change.
static func put(k: String) -> void:
	if k == "work" and not has_uniform(): k = "own"
	var q := kit(); if q.on == k: return
	var f: Dictionary = G.s.look.get("fit", {}).duplicate(); var n := parts(k)
	if q.on == "own":
		q.own = {}
		for p in PARTS: if f.has(p): q.own[p] = int(f[p])
	for p in PARTS: f.erase(p)
	for p in n: f[p] = int(n[p])
	q.on = k; G.s.look.fit = f; G.s.look.erase("over")
	if G.world and G.world.player: G.world.player.dress()

# ---------------------------------------------------------------- getting dirty, getting clean
static func worn(hr: float) -> void: # a set lasts three or four days
	soil(1.5 * hr)
static func soil(n: float) -> void:
	var q := kit(); var a := dirt(); q.dirt[q.on] = minf(100.0, a + n)
	if a < SMELLS and a + n >= SMELLS: UI.toast("%s could do with a wash" % up(NAMES[q.on]), UI.CORAL)
static func now() -> float: return float(G.s.day) * 1440.0 + float(G.s.min)
static func damp(k: String) -> bool: return now() < float(kit().wet.get(k, 0.0))
static func owns(k: String) -> bool: return (G.s.furn.get(str(G.s.home if int(G.s.home) >= 0 else -2), []) as Array).any(func(i): return i[0] == k)
static func word(k: String) -> String:
	var d := dirt(k); return "Clean" if d < 15.0 else "Worn a couple of times" if d < 35.0 else "Starting to go" if d < SMELLS else "Smells" if d < 85.0 else "Could stand up on its own"
static func sets() -> Array: return ["own", "work", "pjs"] if has_uniform() else ["own", "pjs"]
static func dry_at(k: String) -> String: var m := fmod(float(kit().wet[k]), 1440.0); return "%d:%02d" % [int(m / 60.0), int(m) % 60]

static func launderette(w: World) -> void:
	var o := [{t = "WASH", sub = "Everything, in one bin bag. Then carry it home wet and hang it up", right = G.gbp(4)}, {t = "WASH AND DRY", sub = "Sit in the warm in a borrowed T-shirt until it's done", right = G.gbp(6)}]
	var i := 1
	if UI.auto.is_empty(): i = await UI.menu("Spin Cycle", o, {sub = _state(), hue = UI.TEAL})
	if i < 0 or not G.pay(4 if i == 0 else 6): return
	await UI.pass_time("Watching your pants go round", 45 if i == 0 else 80)
	for k in sets(): kit().dirt[k] = 0.0; kit().wet[k] = now() + 480.0 if i == 0 and k != on() else 0.0
	G.s.needs.hygiene = minf(100, G.s.needs.hygiene + 12); Au.play("cloth", .8); Au.play("good", 1.0, -6); UI.toast("Clean clothes. It's a start." if i == 1 else "Clean. The rest is wet until %s." % dry_at("pjs" if on() != "pjs" else "own"), UI.ACID); G.save()
static func _state() -> String: return "   ".join(sets().map(func(k): return "%s: %s" % [str({own = "Clothes", work = "Uniform", pjs = "Pyjamas"}[k]), word(k).to_lower()]))
## The machine at home washes whatever is not being worn, and gets on with it by itself.
static func machine() -> void:
	if not Bills.power(): await UI.note("Nothing happens", "The electric's off. The washing stays where it is, being washing."); return
	var l := sets().filter(func(k): return k != on() and dirt(k) >= 15.0 and not damp(k)); var tumble := owns("td_new")
	if l.is_empty(): await UI.note("Nothing to put in", "It's all clean, still wet, or you're wearing it. Get changed first and the rest can go in."); return
	if UI.auto.is_empty() and await UI.menu("Washing machine", [{t = "PUT A WASH ON", sub = "%s. %s" % [up(", ".join(l.map(func(k): return NAMES[k]))), "Two hours, washed and tumble dried" if tumble else "An hour's wash, then eight on the radiator"]}], {sub = _state(), hue = UI.TEAL}) < 0: return
	Bills.use("e", .9 if tumble else .35); await UI.pass_time("Loading it up. Checking the pockets", 5)
	for k in l: kit().dirt[k] = 0.0; kit().wet[k] = now() + (120.0 if tumble else 540.0)
	Au.play("good"); UI.toast("It'll be dry at " + dry_at(l[0]), UI.TEAL); G.save()

# ---------------------------------------------------------------- getting changed
static func asks() -> bool: return UI.auto.is_empty() and DisplayServer.get_name() != "headless"
static func change(w: World, title: String, sub: String) -> void:
	var o := []; var ks := []
	for k in ["pjs", "own", "work"]:
		if k == on() or k == "work" and (not has_uniform() or G.weekday() > 4): continue
		o.append({t = {pjs = "GET INTO YOUR PYJAMAS", own = "PUT YOUR OWN CLOTHES ON", work = "PUT YOUR UNIFORM ON"}[k], sub = "Still wet. Dry at " + dry_at(k) if damp(k) else word(k), off = damp(k)}); ks.append(k)
	o.append({t = "PICK SOMETHING OUT", sub = "Go through the wardrobe"}); ks.append("pick"); o.append({t = "STAY AS YOU ARE", sub = "%s: %s" % [up(NAMES[on()]), word(on()).to_lower()]}); ks.append("")
	var i := await UI.menu(title, o, {sub = sub, hue = UI.TEAL, look = G.s.look.duplicate(true)})
	if i < 0 or ks[i] == "": return
	if ks[i] == "pick": await w.acts.style("home"); return
	await swap(w, ks[i])
static func swap(w: World, k: String) -> void: # behind a wipe, naturally
	await UI.close_wipe(.3); put(k); G.advance(4); Au.play("cloth", .8, 0); await UI.open_wipe(.3); w.player.h.flex.act("dust", .9); G.save()
static func came_home(w: World) -> void:
	if asks() and w.inside and w.in_key == "home" and G.stars() <= 0: await change(w, "Home", "Shoes off. Do you want to get changed?")
static func leaving(w: World) -> bool: ## true: carry on out of the door
	if on() != "pjs" or not asks(): return true
	var i := await UI.menu("You're in your pyjamas", [{t = "GET DRESSED FIRST", sub = "Still wet" if damp("own") else word("own"), off = damp("own")}, {t = "GO OUT LIKE THIS", sub = "It's only the shop. Everybody does it."}], {hue = UI.TEAL})
	if i == 0: await swap(w, "own")
	return i >= 0
