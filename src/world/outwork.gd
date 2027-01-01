class_name Outwork
extends Node3D
## Work that's done where it is: a gardening round and a mobile mechanic's. Somebody rings, you go to theirs, you do it, they pay you on the step.
## And what comes out of the ground: places along the shore worth digging, and everything dug up so far.
## G.s.outs = {kind: {rep, done, total, jobs [{b building, who, what, games, pay, day, lv, sex}]}}, G.s.finds = {kind: how many}, G.s.dug = [day, [which]]
const K := {
	garden = {n = "Gardening round", skill = "gardening", lv = 1, from = 6, flag = "round_garden", pay = 24.0, icon = "leaf", hello = ["It got away from me a bit.", "The last one only did the front.", "I did start it. In April.", "There's a mower in the shed. It's older than you."],
		ask = [["the beds weeded", 1.0, ["weeds"], 0], ["the lawn cut", 1.0, ["mow"], 0], ["the whole front tidied", 1.9, ["weeds", "mow"], 5], ["a pond dug", 2.4, ["dig", "weeds"], 12], ["a back garden nobody's been in since 2019", 3.0, ["mow", "weeds", "weeds"], 18], ["it ready for a wedding on Saturday", 4.2, ["mow", "weeds", "mow"], 30]]},
	motor = {n = "Mobile mechanic", skill = "mechanics", lv = 8, from = 12, flag = "round_motor", pay = 42.0, icon = "engine", hello = ["It was fine when I parked it.", "It makes a noise. I can do the noise, if you want.", "My brother-in-law's had a look. Sorry.", "It's due at my sister's in an hour."],
		ask = [["a wheel changed", 1.0, ["wheel"], 0], ["a car that won't start", 1.2, ["mend"], 0], ["a head gasket", 2.2, ["torque"], 8], ["brakes that go all the way down", 1.8, ["wheel", "torque"], 12], ["a camper van that smells of pancakes", 2.6, ["mend", "torque"], 20], ["an engine back in, by tonight", 4.0, ["torque", "torque"], 32]]}}
const WHO := [["Mrs Hallett", 1], ["Mr Penhale", 0], ["Dilys Crane", 1], ["Femi Adeyemi", 1], ["Mr Bagshaw", 0], ["Tamsin Rook", 1], ["Clive Tutt", 0], ["Grigor Petrov", 0], ["Miss Achebe", 1], ["Big Sue", 1], ["Alan Purbeck", 0], ["Joan Lisle", 1], ["Ravi Sethi", 0], ["Bernard Fell", 0], ["Ngozi Obi", 1], ["Keith Dunning", 0]]
const LIVED := ["terr", "semi", "cott", "geo", "villa"]
var w: World; var host: Ped; var for_ := ""; var spots := []; var marks := {}; var day_ := -1; var _t := 0.0
func setup(w_: World) -> void: w = w_
static func all() -> Dictionary:
	if not G.s.has("outs"): G.s.outs = {}
	return G.s.outs
static func open_(k: String) -> bool: return G.s.flags.has(K[k].flag) or G.lvl(K[k].skill) >= int(K[k].from)
static func start(k: String) -> void: ## a round of his own
	G.s.flags[K[k].flag] = true
	if not all().has(k): all()[k] = {rep = 0.0, done = 0, total = 0.0, jobs = []}; for i in 2: ring(k)
static func ring(k: String) -> void:
	if G.town == null: return
	var b: Dictionary = all()[k]; var l: Array = (K[k].ask as Array).filter(func(x): return int(x[3]) <= G.lvl(K[k].skill)); if l.is_empty(): l = [K[k].ask[0]]
	var hs: Array = G.town.buildings.filter(func(q): return q.kind in LIVED and str(q.get("place", "")) == "" and not G.s.props.has(str(q.id))); if hs.is_empty(): return
	var h: Dictionary = hs.pick_random(); var x: Array = l.pick_random(); var p: Array = WHO.pick_random()
	b.jobs.append({b = int(h.id), who = p[0], sex = p[1], what = x[0], games = x[2], lv = int(x[3]), pay = snappedf(float(K[k].pay) * float(x[1]) * (1.0 + float(b.rep) * .008) * randf_range(.9, 1.15), .5), day = int(G.s.day) + randi_range(1, 3), seed = randi() % 9999})
static func day() -> void: ## at midnight
	for k in K: if open_(k) and not all().has(k): start(k)
	for k in all():
		var b: Dictionary = all()[k]; var was: int = b.jobs.size(); b.jobs = b.jobs.filter(func(j): return int(j.day) >= int(G.s.day)); b.rep = maxf(0.0, float(b.rep) - 3.0 * (was - b.jobs.size()))
		while b.jobs.size() < 2 + int(float(b.rep) / 30.0): 
			var n: int = b.jobs.size(); ring(k)
			if b.jobs.size() == n: break
static func at_(j: Dictionary) -> Dictionary: return G.town.buildings[int(j.b)]
static func open(_w: World) -> void: ## the list on the phone
	while true:
		for k in K: if open_(k) and not all().has(k): start(k)
		var it := []; var ks := []
		for k in all():
			for j in all()[k].jobs: var l := int(j.day) - int(G.s.day); it.append({t = str(j.what).left(1).to_upper() + str(j.what).substr(1), sub = "%s, %s. %s" % [j.who, at_(j).addr, K[k].n], right = "%s, %s" % [G.gbp(j.pay), "TODAY" if l <= 0 else ("TOMORROW" if l == 1 else str(G.date(int(j.day))[2]))], hot = UI.CORAL if l <= 0 else UI.TEAL}); ks.append(j)
			it.append({t = str(K[k].n).to_upper(), sub = Side.word(float(all()[k].rep)), right = "%d done" % int(all()[k].done), bar = float(all()[k].rep) / 100.0, off = true}); ks.append(null)
		if it.is_empty(): await UI.note("Odd jobs", "Nobody rings yet.\n\nGardening level 6 or Mechanics level 12 gets you a round of your own. Or help somebody out and see where it goes: Missions, under Hands On.", UI.TEAL); return
		var i := await UI.menu("Odd jobs", it, {hue = UI.ACID, w = .68, sub = "Tap one to put it on your map. They'll be waiting on the step."})
		if i < 0: return
		if ks[i] is Dictionary: var p: Vector3 = at_(ks[i]).door; G.s.flags.wp = [p.x, p.z]; G.s.flags.gps = "own"; UI.toast("On your map: " + str(at_(ks[i]).addr), UI.TEAL); return
# ------------------------------------------------------------ on the step
func jobs() -> Array:
	var o := []; for k in all(): for j in all()[k].jobs: o.append([k, j])
	return o
func _home() -> void: ## they go in
	if is_instance_valid(host): w.peds.erase(host); host.queue_free()
	host = null; for_ = ""
func tick(dt: float) -> void:
	_t -= dt; if _t > 0.0: return
	_t = .5; if w.inside: return
	var me := w.outside_pos(); var near := {}
	if G.h() >= 8.0 and G.h() < 20.0: for q in jobs(): if at_(q[1]).door.distance_to(me) < 55.0: near = q[1]; break
	var id := "" if near.is_empty() else "%d.%s" % [int(near.b), near.who]
	if id != for_:
		if host and host.global_position.distance_to(me) < 30.0 and w.on_screen(host.global_position): pass
		else:
			_home(); for_ = id
			if id != "":
				var b := at_(near); var out: Vector3 = b.out; var p: Vector3 = b.door + out * 1.7 + Vector3(out.z, 0, -out.x) * .9; p.y = Town.height(p.x, p.z); var r := RandomNumberGenerator.new(); r.seed = int(near.seed); var l := Look.random(r)
				while int(l.sex) != int(near.sex): l = Look.random(r)
				host = Ped.make(w, l); w.add_child(host); w.peds.append(host); host.reset(); host.resident = true; host.state = "static"; host.robbed = false; host.fid = ""; host.global_position = p; host.rotation.y = atan2(-out.x, -out.z); host.h.play("foldarms"); host.set_meta("told", true)
	_shore(me)
func ctx(pp: Vector3) -> Array:
	var o := []
	if is_instance_valid(host) and host.state == "static" and host.global_position.distance_to(pp) < 3.0:
		for q in jobs(): if "%d.%s" % [int(q[1].b), q[1].who] == for_: o.append(["START THE JOB", "outwork", q, UI.ACID, str(q[1].what).left(1).to_upper() + str(q[1].what).substr(1)]); return o
	for q in [["pads_on", "gym", "ON THE PADS", "£5 to Tove", "pads"], ["range_on", "quarry", "SHOOT A ROUND", "£12, and signed for twice", "range"]]:
		if not G.s.flags.has(q[0]): continue
		var at: Dictionary = w.tales.spot_of(q[1]); if (at.pos + at.out * 3.0).distance_to(pp) < 3.6: o.append([q[2], "drill", q[4], UI.ACID, q[3]])
	if G.s.flags.has("swims") or G.lvl("swimming") > 1:
		var s := Town.seaward(pp); if s > -7.0 and s < 4.0 and pp.y < 2.2 and absf(pp.x) < 2400.0: o.append(["GO FOR A SWIM", "swim", null, UI.TEAL, "Properly cold"])
	for i in spots.size(): if not i in G.s.get("dug", [0, []])[1] and (spots[i] as Vector3).distance_to(pp) < 1.9: o.append(["DIG HERE", "dig", i, UI.ACID, "Something's sticking out"]); break
	return o
func work(q: Array) -> void:
	var k: String = q[0]; var j: Dictionary = q[1]; var D: Dictionary = K[k]; var nm := str(j.who).to_upper(); var look: Dictionary = host.look if is_instance_valid(host) else {}; var o := {look = look, col = UI.BLUE}
	if G.s.needs.energy < 10: UI.toast("Too tired to do it properly.", UI.CORAL); return
	if is_instance_valid(host): w.look_at_them(host.h)
	var c := await UI.talk(nm, [(D.hello as Array)[int(j.seed) % (D.hello as Array).size()], "%s. %s when it's done." % [str(j.what).left(1).to_upper() + str(j.what).substr(1), G.gbp(j.pay)]], o.merged({choices = ["I'll get started.", "I'll be back."]})); w.look_away()
	if c != 0: return
	var sc := 0.0; var gs: Array = j.games; var slack := Job.knack(D.skill)
	for g in gs: sc += await Mini.play(g, {title = D.n if g != "dig" else "Digging", level = clampi(int(float(j.lv) / 8.0), 0, 4), slack = slack, who = "car" if g == "wheel" else ""}); w.player.h.play("dig" if k == "garden" else "use"); await UI.pass_time("%s, %s" % [str(j.what).left(1).to_upper() + str(j.what).substr(1), at_(j).addr], 50.0, {energy = -6.0 * Perk.fx("tire", D.skill), hygiene = -6.0})
	w.player.h.play("idle"); sc /= gs.size(); var tip := snappedf(float(j.pay) * .25, .5) if sc > .85 else 0.0; var pay := snappedf(float(j.pay) * (1.0 if sc > .4 else .5) * Perk.fx("pay", D.skill) + tip, .5); var b: Dictionary = all()[k]
	b.jobs.erase(j); b.done = int(b.done) + 1; b.total = float(b.total) + pay; b.rep = clampf(float(b.rep) + lerpf(-5.0, 11.0, sc), 0.0, 100.0); G.s.stats["out_" + k] = int(G.s.stats.get("out_" + k, 0)) + 1; G.earn(pay); G.add_xp(D.skill, 55 + 45.0 * gs.size() * sc + float(j.lv) * 3.0); G.add_xp("business", 10)
	if is_instance_valid(host): w.look_at_them(host.h)
	await UI.talk(nm, ["Oh, now look at that. I'm going to sit and look at that.", "Here, and a bit extra. I'm telling the whole street."] if sc > .85 else (["That's the job. Thank you."] if sc > .4 else ["Well. It's different. I'll give you half."]), o); w.look_away(); Au.play("notes")
	if k == "garden" and randf() < .22 * Perk.fx("find", "soil") + (.6 if not G.s.flags.has("soil") else 0.0): G.s.flags.soil = true; var f := find(0); await UI.note("In the soil", "Your fork hits something that isn't a stone.\n\n%s. %s." % [Outdoors.FIND[f][0], Outdoors.FIND[f][4]], UI.ACID); keep(f)
	_home()
# ------------------------------------------------------------ digging
static func finds() -> Dictionary:
	if not G.s.has("finds"): G.s.finds = {}
	return G.s.finds
static func keep(f: String, good := 1.0) -> void: finds()[f] = int(finds().get(f, 0)) + 1; G.s.stats.digs = int(G.s.stats.get("digs", 0)) + 1; G.add_xp("archaeology", (22 + Outdoors.FIND[f][2] * 6.0) * (.5 + good * .5))
static func find(bonus := 0) -> String: ## what's under there, for somebody as good as he is
	var l := G.lvl("archaeology") + bonus; var t := 0.0; var ks := Outdoors.FIND.keys().filter(func(k): return int(Outdoors.FIND[k][2]) <= l)
	var wt := func(k: String) -> float: var r: float = Outdoors.FIND[k][3]; return r * (Perk.fx("find", "rare") if r < .4 else 1.0) * (1.0 + (l * .012 if r < .4 else 0.0))
	for k in ks: t += wt.call(k)
	var x := randf() * t
	for k in ks: x -= wt.call(k); if x <= 0.0: return k
	return ks[0]
func _shore(me: Vector3) -> void: ## a fresh tide, fresh places
	if day_ != int(G.s.day):
		day_ = int(G.s.day); for m in marks.values(): m.queue_free()
		marks.clear(); spots.clear(); if not G.s.has("dug") or int(G.s.dug[0]) != day_: G.s.dug = [day_, []]
		var r := RandomNumberGenerator.new(); r.seed = 771 + day_; var P: PackedVector3Array = Town.strand; var tries := 0
		while spots.size() < 14 and tries < 900:
			tries += 1; var i := r.randi_range(0, P.size() - 2); var c := P[i].lerp(P[i + 1], r.randf()); var d := P[i + 1] - P[i]; d.y = 0; d = d.normalized(); var p := c + Vector3(d.z, 0, -d.x) * r.randf_range(7.0, 34.0) * (1.0 if r.randf() < .5 else -1.0)
			var s := Town.seaward(p); if s > -2.5 or s < -16.0: continue
			p.y = Town.height(p.x, p.z); if spots.any(func(q): return q.distance_to(p) < 16.0): continue
			spots.append(p)
	for i in spots.size():
		var on: bool = (spots[i] as Vector3).distance_to(me) < 70.0 and not i in G.s.get("dug", [0, []])[1]
		if on and not marks.has(i):
			var r := RandomNumberGenerator.new(); r.seed = i * 31 + day_; var m := MK.new()
			for q in 9: var a := r.randf() * TAU; var e := r.randf_range(.16, .44); m.ball(Vector3(cos(a) * e, .02, sin(a) * e), Vector3(r.randf_range(.05, .12), r.randf_range(.03, .07), r.randf_range(.05, .11)), Color("8f8a80").lightened(r.randf_range(-.1, .2)), 7, 4)
			m.ball(Vector3(0, .01, 0), Vector3(.30, .05, .26), Color("7a6448"), 12, 5); var n := MeshInstance3D.new(); n.mesh = m.commit(Mats.toon(.006)); add_child(n); n.global_position = spots[i]; n.visibility_range_end = 70.0; var f := MeshInstance3D.new(); f.mesh = Outdoors.relic("ammonite").commit(Mats.toon(.003)); n.add_child(f); f.position = Vector3(.06, .06, .02); f.rotation = Vector3(.5, r.randf() * TAU, .2); marks[i] = n
		elif not on and marks.has(i): marks[i].queue_free(); marks.erase(i)
func dig(i: int) -> void:
	if not G.s.inv.has("trowel"): await UI.note("Nothing to dig with", "You could try with your hands, but it's been down there longer than you've been up here.\n\nGale's Hardware has a trowel and a brush for £9.", UI.TEAL); return
	if G.s.needs.energy < 6: UI.toast("Too tired to dig.", UI.CORAL); return
	var f := find(); w.player.h.play("dig"); var sc := await Mini.play("dig", {who = f, level = clampi(int(Outdoors.FIND[f][2]) / 12, 0, 4), slack = Job.knack("archaeology")}); await UI.pass_time("On your knees in the shingle", 25, {energy = -4.0 * Perk.fx("tire", "archaeology"), hygiene = -4.0}); w.player.h.play("idle"); G.s.dug[1].append(i)
	if sc < .35: UI.toast("It came out in about nine pieces.", UI.CORAL); G.add_xp("archaeology", 10); return
	var fresh := not finds().has(f); keep(f, sc); await UI.splash(Outdoors.FIND[f][0], ("New: " if fresh else "") + Outdoors.FIND[f][4], UI.ACID, 2.0)
static func worth(f: String) -> float: return snappedf(float(Outdoors.FIND[f][1]) * Perk.fx("sell", "fossil"), .5)
static func museum(w_: World) -> void: ## up the library stairs
	while true:
		var it := []; var ks := []; var given: Array = G.s.get("given", [])
		for f in Outdoors.FIND: var n := int(finds().get(f, 0)); it.append({t = str(Outdoors.FIND[f][0]).to_upper() if n > 0 or f in given else "????", sub = Outdoors.FIND[f][4] if n > 0 or f in given else "An empty case, and a hopeful label", right = "%d, %s each" % [n, G.gbp(worth(f))] if n > 0 else ("IN THE CASE" if f in given else ""), off = n == 0, tick = f in given}); ks.append(f)
		var i := await UI.menu("Weymouth Museum", it, {hue = Color("c8a878"), w = .66, sub = "Up the library stairs. %d of %d cases filled. Giving one teaches you more than selling it." % [given.size(), Outdoors.FIND.size()]})
		if i < 0: return
		var f: String = ks[i]; var c := await UI.menu(Outdoors.FIND[f][0], [{t = "SELL IT", right = G.gbp(worth(f))}, {t = "GIVE IT TO THE MUSEUM", sub = "Your name on a small card", off = f in given}], {hue = Color("c8a878"), sub = Outdoors.FIND[f][4]})
		if c < 0: continue
		finds()[f] = int(finds()[f]) - 1; if finds()[f] <= 0: finds().erase(f)
		if c == 0: G.earn(worth(f)); G.s.stats.fossils = float(G.s.stats.get("fossils", 0.0)) + worth(f)
		else: given.append(f); G.s.given = given; G.add_xp("archaeology", 40 + Outdoors.FIND[f][2] * 9); G.add_xp("academics", 30); Gig.famed(1.0 + Outdoors.FIND[f][2] * .12); await UI.splash("In the case", "Found by %s" % G.s.name, Color("c8a878"), 1.8)

# ------------------------------------------------------------ and the things he's been shown how to do
func drill(k: String) -> void:
	var gun := k == "range"; var sk := "guns" if gun else "weapons"; if G.s.needs.energy < 12: UI.toast("Your arms have gone. Tomorrow.", UI.CORAL); return
	if not G.pay(12.0 if gun else 5.0): return
	w.player.h.play("aim" if gun else "punch_ready"); var l := G.lvl(sk); var sc := await Mini.play(k, {title = "The range" if gun else "On the pads", level = clampi(l / 12, 0, 4), slack = Job.knack(sk)}); await UI.pass_time("Getting better at it", 40, {energy = -9.0, hygiene = -8.0}); w.player.h.play("idle")
	G.add_xp(sk, 60 + 190 * sc + l * 2.0); G.add_xp("academics" if gun else "strength", 25); UI.toast("Steady." if sc > .7 else ("Getting there." if sc > .35 else "Everybody has days like that."), UI.TEAL)
func swim() -> void:
	if G.s.needs.energy < 14: UI.toast("Too tired. The sea doesn't make allowances.", UI.CORAL); return
	var l := G.lvl("swimming"); var sc := await Mini.play("pick", {rounds = 4 + l / 20, title = "Stroke, breathe", sub = "Stop it in the zone to keep the rhythm", slack = Job.knack("swimming")}); await UI.pass_time("Out past the buoys and back", 35, {energy = -11.0 * Perk.fx("tire", "swimming"), hygiene = 14.0, social = 2.0})
	G.add_xp("swimming", 70 + 170 * sc + l * 2.0); G.add_xp("fitness", 30); if "wet" in G.s: G.s.wet = 1.0
	UI.toast("You can't feel your feet, and you've never felt better." if sc > .6 else "You swallowed a fair bit of it.", UI.TEAL)
