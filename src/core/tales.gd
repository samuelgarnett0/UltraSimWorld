class_name Tales
extends Node3D
## Other people's stories, and his part in them. None of them has to be done, any of them can be started first, and they are acted out in the street by whoever they belong to.
## What happens is written in Yarns; this moves it along. G.s.tales = {id: {s step, heard, cool, got, end, day}}
## A step's kind k is one of: see (talk to somebody), do (one thing in one place), drop (the same thing in several places), find (look about for things), tail (follow and not be noticed),
## sneak (past people keeping watch), dash (there before the time is up), fight, coax (an animal that has had enough of people), wait (for the world to get on with it), end.
const REACH := 70.0; const GOLD := Color("ffc93a")
var w: World; var id := ""; var scenes := {}; var cast_ := {}; var foes: Array[Ped] = []; var bits := []; var gem: MeshInstance3D; var meter := {}; var beast: Beast; var _t := 0.0; var _live := ""; var run_ := {}; var _old: Array[Ped] = []

func setup(world: World) -> void:
	w = world; var m := SphereMesh.new(); m.radius = .13; m.height = .36; m.radial_segments = 4; m.rings = 1; gem = MeshInstance3D.new(); gem.mesh = m; var mt := StandardMaterial3D.new(); mt.albedo_color = GOLD; mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; gem.material_override = mt; gem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; gem.visible = false; add_child(gem)

# ------------------------------------------------------------ the book of them
static func all() -> Dictionary:
	if not G.s.has("tales"): G.s.tales = {}
	return G.s.tales
static func of(i: String) -> Dictionary: ## how far along one is. An empty one if it hasn't begun
	return all().get(i, {})
static func on(i: String) -> bool: var q := of(i); return not q.is_empty() and q.get("s", "") != "" and q.get("end", "") == ""
static func over_(i: String) -> bool: return of(i).get("end", "") != ""
static func ready(i: String) -> bool: ## could it be started today?
	var y: Dictionary = Yarns.Y[i]; if on(i) or over_(i) or int(G.s.day) < int(y.get("day", 0)): return false
	if y.has("after") and not (y.after as Array).all(func(a): return over_(a)): return false
	return true
static func step_of(i: String) -> Dictionary: return Yarns.Y[i].steps.get(of(i).get("s", ""), {})
static func first(who: String) -> String: return who.split(":")[1].split(" ")[0] if who.begins_with("x:") else Cast.first(who)
static func full(who: String) -> String: return who.split(":")[1] if who.begins_with("x:") else str(Cast.P[who][0])
static func face(who: String) -> Dictionary: ## x:Name:sex:number is somebody who isn't from round here
	if not who.begins_with("x:"): return CastLooks.of(who)
	var p := who.split(":"); var r := RandomNumberGenerator.new(); r.seed = int(p[3]); var l := Look.random(r)
	while int(l.sex) != int(p[2]): l = Look.random(r)
	return l
func spot_of(k: String) -> Dictionary: ## a place, or the first shop of that sort
	if k == "pier": k = "casino" # the boards outside it
	if w.town.places.has(k): return w.town.places[k]
	var n := 1; if k.right(1).is_valid_int(): n = int(k.right(1)); k = k.left(-1) # the second one of them
	for q in w.town.shops: if q.k == k: n -= 1; if n == 0: return q
	return {}
static func hours(st: Dictionary) -> Array: return st.get("h", [0.0, 24.0])
static func about(st: Dictionary) -> bool: ## is it the time of day for it?
	var h: Array = hours(st); var n := G.h(); return n >= h[0] and n < h[1] if h[0] < h[1] else (n >= h[0] or n < h[1])
static func cooling(i: String) -> bool: return Dates.now() < float(of(i).get("cool", 0.0))

## What the goal panel, the map and the phone say. Same shape as one of DB.GOALS
static func goal(i: String) -> Array:
	if not Yarns.Y.has(i): return []
	var y: Dictionary = Yarns.Y[i]; var tx := str(y.hook)
	if on(i):
		var st := step_of(i); tx = str(st.get("g", "")); var h: Array = hours(st)
		if cooling(i): tx = str(st.get("cold", "Let things calm down for an hour."))
		elif not about(st): tx += " (%s to %s)" % [_oclock(h[0]), _oclock(h[1])]
		if st.k == "count": tx += " %d of %d." % [_done_(i, st), int(st.n_)]
		if st.k in ["find", "drop"]: tx += " %d of %d." % [(of(i).got as Array).size(), int(st.get("n_", 0)) if st.k == "find" else (st.to as Array).size()]
	return ["@" + i, "TALE", str(y.t), tx, "", 0, ""]
static func _done_(i: String, st: Dictionary) -> int: return clampi(int(G.s.stats.get(st.stat, 0)) - int(of(i).get("base", 0)), 0, int(st.n_))
static func _oclock(h: float) -> String: return "%02d:%02d" % [int(h) % 24, int(fmod(h, 1.0) * 60.0)]
static func tracked() -> String: var k := str(G.s.track); return k.substr(1) if k.begins_with("@") else ""
static func track(i: String) -> void:
	if not str(G.s.track).begins_with("@"): G.s.flags.track0 = G.s.track
	G.s.track = "@" + i; G.s.flags.gps = "goal"
static func mark(ww: World) -> Vector3: return ww.tales.where(tracked()) if tracked() != "" else Vector3.INF
func where(i: String) -> Vector3:
	if i == "" or over_(i) or not Yarns.Y.has(i): return Vector3.INF
	if not on(i): return _pos(str(Yarns.Y[i].at))
	var st := step_of(i)
	if st.is_empty() or st.k in ["wait", "end", "count"] or cooling(i): return Vector3.INF
	if _live == key(i):
		if st.k == "tail" and run_.has("q") and is_instance_valid(run_.q) and run_.get("go", false): return run_.q.global_position
		if beast: return beast.global_position
	if st.k == "drop":
		var b := Vector3.INF; var bd := INF
		for k in st.to: if not k in of(i).got: var p := _pos(k); var d := p.distance_squared_to(w.outside_pos()); if d < bd: bd = d; b = p
		return b
	if st.k == "coax": return _pos(st.runs[mini((of(i).got as Array).size(), (st.runs as Array).size() - 1)])
	return _pos(str(st.at))
func _pos(k: String) -> Vector3: var p := spot_of(k); return Vector3.INF if p.is_empty() else p.pos
static func key(i: String) -> String: return i + "." + str(of(i).get("s", "?"))

# ------------------------------------------------------------ moving it along
func begin(i: String) -> void:
	var y: Dictionary = Yarns.Y[i]; all()[i] = {s = "", heard = true, cool = 0.0, got = [], end = "", day = int(G.s.day), way = []}; track(i); of(i).s = "a"; await UI.splash(y.t, "", GOLD, 1.8)
func go(i: String, to: String) -> void:
	if to == "" or not Yarns.Y[i].steps.has(to): return
	var q := of(i); q.s = to; q.got = []; q.cool = 0.0; q.way.append(to); _clear(); _tidy(); var st := step_of(i)
	if st.k == "wait": q.cool = 0.0; q.at = Dates.now() + float(st.get("mins", 60)) if not st.has("until") else _next(float(st.until), int(st.get("days", 0)))
	if st.k == "count": q.base = int(G.s.stats.get(st.stat, 0))
	if st.has("told"): UI.toast(st.told, UI.TEAL)
	if st.k == "end": await _end(i, st)
	else: G.s.flags.gps = "goal" if tracked() == i else G.s.flags.get("gps", "goal"); UI.pad.peek("goal", 9.0)
static func _next(h: float, days: int) -> float: ## the next time it is that o'clock
	var d := float(G.s.day) * 1440.0; var a := d + h * 60.0; return a + 1440.0 * (days if a > Dates.now() else maxi(1, days))
func _end(i: String, st: Dictionary) -> void:
	var q := of(i); q.end = str(q.s); q.fin = int(G.s.day); fx(st.get("fx", {}))
	if tracked() == i:
		G.s.track = str(G.s.flags.get("track0", "")); G.s.flags.erase("track0"); if G.s.track in G.s.goals: G._next_track("STORY")
	G.s.stats.tales = int(G.s.stats.get("tales", 0)) + 1; Au.play("goal"); G.save()
	if st.has("post"): q.post = float(G.s.day + int(st.post[0])) * 1440.0 + 600.0
	await UI.splash(st.t, st.get("sub", ""), GOLD, 3.0)
func fail(i: String, why: String) -> void: ## it went wrong. Some stories go somewhere else from here, others let you have another go
	var st := step_of(i); _clear(); Au.play("no"); if why != "": UI.toast(why, UI.CORAL)
	if st.has("lose"): go(i, st.lose)
	else: of(i).cool = Dates.now() + 45.0; of(i).got = []
## cash, dirty, rel {person: points}, xp {skill: points}, needs, bad [offence, how serious], flag
static func fx(f: Dictionary) -> void:
	if f.has("cash"):
		if f.cash > 0: G.earn(f.cash)
		elif G.can_pay(-f.cash): G.pay(-f.cash)
	if f.has("dirty"): G.earn(f.dirty, true)
	for k in f.get("rel", {}): Folk.like(Folk.known(k), f.rel[k])
	for k in f.get("xp", {}): G.add_xp(k, f.xp[k])
	for k in f.get("needs", {}): G.s.needs[k] = clampf(float(G.s.needs.get(k, 50.0)) + f.needs[k], 0.0, 100.0)
	if f.has("bad"): G.world.crime(f.bad[0], f.bad[1])
	if f.has("flag"): G.s.flags[f.flag] = true
	for k in f.get("inv", []): G.s.inv[k] = 1 if not G.s.inv.has(k) else G.s.inv[k]
	if f.has("round"): Outwork.start(f.round)
	if f.has("found"): Outwork.keep(f.found)
	if f.has("given") and not f.given in G.s.get("given", []): G.s.given = G.s.get("given", []) + [f.given]
static func can(n: Dictionary) -> bool:
	for k in n: if not (G.can_pay(n[k]) if k == "cash" else G.lvl(k) >= int(n[k])): return false
	return true
static func want(n: Dictionary) -> String: ## what a choice asks of him, written on it
	var o := []; for k in n: o.append(G.gbp(n[k]) if k == "cash" else "%s %d" % [str(DB.SKILLS[k][0]).to_upper(), int(n[k])])
	return "   ".join(o)
## Somebody says their piece, he picks what to say back, and that's where it goes next
func say(i: String, st: Dictionary, who: String, h: Human) -> void:
	var fresh := not on(i)
	var o := {look = face(who), col = UI.BLUE}; var nm := first(who).to_upper(); if st.has("feel"): o.feel = st.feel
	var seen := h != null and is_instance_valid(h); if seen: w.look_at_them(h)
	if not who.begins_with("x:"): Folk.known(who).named = true
	if st.has("also") and seen: # somebody else has a word in
		for a in st.also: await UI.talk(first(a[0]).to_upper(), [a[1]], {look = face(a[0]), col = UI.BLUE}) if not cast_.has(a[0]) else await _word(a[0], a[1])
		w.look_at_them(h)
	var r: Array = ["", "", st.get("n", ""), {}]
	if st.has("ask"):
		var ch := []; for a in st.ask: var nd: Dictionary = a[4] if a.size() > 4 else {}; ch.append(a[0] if nd.is_empty() else {t = a[0], tag = want(nd), hue = GOLD, off = not can(nd)})
		var k := await UI.talk(nm, st.say, o.merged({choices = ch})); r = (st.ask[clampi(k, 0, st.ask.size() - 1)] as Array).duplicate(); while r.size() < 3: r.append("")
		if r.size() > 4 and not can(r[4]): r = st.ask[0] if (st.ask[0] as Array).size() < 5 else ["", "", "-", {}]
		if r[1] != "": await UI.talk(nm, r[1] if r[1] is Array else [r[1]], o)
		if r.size() > 4 and r[4].has("cash"): G.pay(r[4].cash)
	else: await UI.talk(nm, st.say, o)
	if seen: w.look_away()
	if fresh and str(r[2]) != "-": await begin(i)
	fx(st.get("fx", {})); if r.size() > 3: fx(r[3])
	G.advance(int(st.get("mins", 6))); var to := str(r[2]) if str(r[2]) != "" else str(st.get("n", ""))
	if to == "-": return
	if st.get("take", "") != "": UI.toast("You've got %s." % st.take, UI.TEAL)
	await go(i, to)
func _word(who: String, l: String) -> void: var q: Ped = cast_[who]; w.look_at_them(q.h); await UI.talk(first(who).to_upper(), [l], {look = q.look, col = UI.BLUE})

# ------------------------------------------------------------ what he can do here
func ctx(pp: Vector3) -> Array:
	var o := []
	for sc in scenes.values(): for who in sc: # the ones who want a word
		if not is_instance_valid(sc[who]): continue
		var q: Ped = sc[who]; if q.has_meta("tale") and q.state == "static" and q.global_position.distance_to(pp) < 2.7: o.append(["TALK TO " + first(who).to_upper(), "tale", ["see", q.get_meta("tale"), who], GOLD, str(Yarns.Y[q.get_meta("tale")].t)]); return o
	for i in going():
		var st := step_of(i); if cooling(i) or not about(st): continue
		match st.k:
			"do": if _pos(st.at).distance_to(pp) < 4.0: o.append([st.b, "tale", ["do", i], GOLD, str(Yarns.Y[i].t)])
			"drop": for k in st.to: if not k in of(i).got and _pos(k).distance_to(pp) < 3.2: o.append([st.b, "tale", ["drop", i, k], GOLD, str(spot_of(k).name)])
			"sneak": if _live == key(i) and run_.has("at") and (run_.at as Vector3).distance_to(pp) < 1.9: o.append([st.b, "tale", ["took", i], GOLD, str(st.thing).capitalize()])
			"find": if _live == key(i): for b in bits: if not b.n in of(i).got and (b.p as Vector3).distance_to(pp) < 1.9: o.append([st.b, "tale", ["bit", i, b.n], GOLD])
			"coax": if beast and _live == key(i) and beast.global_position.distance_to(pp) < 1.9: o.append([st.b, "tale", ["pet", i], GOLD])
		if not o.is_empty(): break
	return o
static func going() -> Array: return all().keys().filter(func(i): return Yarns.Y.has(i) and on(i))
func act(d: Array) -> void:
	var i: String = d[1]; var p := w.player
	match d[0]:
		"see":
			var st: Dictionary = step_of(i) if on(i) else Yarns.Y[i].steps.a; cast_ = scenes.get(key(i) if on(i) else "?" + i, {}); var q = cast_.get(d[2]); if not is_instance_valid(q): q = null
			await say(i, st, d[2], q.h if q else null)
		"do":
			var st := step_of(i); p.h.play(st.get("anim", "pick"), 1.0, true)
			if st.has("cash"): if not G.pay_street(float(st.cash)): return
			var ok_ := true
			if st.has("game"): ok_ = await Mini.play(st.game[0], st.game[1]) >= float(st.game[2])
			elif st.has("mins"): await UI.pass_time(st.get("doing", ""), st.mins)
			if not ok_: fail(i, st.get("bad", "That didn't work.")); return
			fx(st.get("fx", {})); Au.play("good"); if st.has("say"): UI.toast(st.say, UI.TEAL)
			await go(i, st.n)
		"drop":
			var st := step_of(i); var g: Array = of(i).got; if d[2] in g: return
			g.append(d[2]); p.h.play(st.get("anim", "pick"), 1.0, true); Au.play("paper"); var l: Array = st.get("lines", []); var k: int = (st.to as Array).find(d[2]); if k < l.size() and l[k] != "": UI.toast(l[k], UI.TEAL)
			G.advance(3); if g.size() >= (st.to as Array).size(): fx(st.get("fx", {})); await go(i, st.n)
		"bit":
			var st := step_of(i); var g: Array = of(i).got; if d[2] in g: return
			g.append(d[2]); p.h.play("pick", 1.0, true); Au.play("paper"); for b in bits: if b.n == d[2]: b.m.visible = false
			var l: Array = st.get("lines", []); if g.size() <= l.size(): UI.toast(l[g.size() - 1], UI.TEAL)
			if g.size() >= int(st.n_): fx(st.get("fx", {})); await go(i, st.n)
		"took": var st := step_of(i); p.h.play("pick", 1.0, true); Au.play("good"); UI.toast("Got it. Now walk away.", UI.TEAL); fx(st.get("fx", {})); await go(i, st.n)
		"pet": var st := step_of(i); p.h.play("kneel" if p.h.ap.has_animation("kneel") else "pick"); await UI.pass_time(st.get("doing", "Sitting very still"), 10); p.h.play("idle"); Au.play("good"); fx(st.get("fx", {})); await go(i, st.n)

# ------------------------------------------------------------ who is standing where
func _spawn(who: String, at: Vector3, face_: Vector3, doing := "idle") -> Ped:
	var q := Ped.make(w, face(who)); w.add_child(q); w.peds.append(q); q.reset(); q.resident = true; q.state = "static"; q.nerve = .35; q.robbed = false; q.fid = ""; if not who.begins_with("x:"): q.cast = who
	q.global_position = at; q.rotation.y = atan2(-face_.x, -face_.z); q.h.play(doing); return q
func _drop_ped(q: Ped) -> void:
	if not is_instance_valid(q): return
	w.peds.erase(q); if w.talking == q.h: w.look_away()
	q.queue_free()
func _free(at: Vector3) -> bool: ## room for somebody to stand
	if at.y < -20.0: return false
	var c := CapsuleShape3D.new(); c.radius = .36; c.height = 1.6; var q := PhysicsShapeQueryParameters3D.new(); q.shape = c; q.collision_mask = 1; q.transform = Transform3D(Basis(), at + Vector3(0, 1.12, 0)); return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()
func _taken(at: Vector3) -> bool: ## somebody else's story is stood there
	for sc in scenes.values(): for q in sc.values(): if is_instance_valid(q) and q.global_position.distance_to(at) < .85: return true
	return w.dates.man != null and w.dates.man.global_position.distance_to(at) < .85
func by(k: String, n := 0) -> Transform3D: ## the n-th person's place outside there, facing the street
	var p := spot_of(k); var out: Vector3 = p.out; var s := Vector3(out.z, 0, -out.x); var seen := 0
	for o in [1.5, 2.1, 2.8, 3.6]:
		for x in [-2.1, 2.1, -3.1, 3.1, -1.2, 1.2, -4.2, 4.2, -5.4, 5.4]:
			var at: Vector3 = p.pos + out * o + s * x; at.y = Town.height(at.x, at.z)
			if _free(at) and not _taken(at) and not w.wall_between(p.pos + out * 1.0 + Vector3(0, 1.2, 0), at + Vector3(0, 1.2, 0)): seen += 1; if seen > n: return Transform3D(Basis(Vector3.UP, atan2(-out.x, -out.z)), at)
	var z: Vector3 = p.pos + out * 1.5 - s * (2.1 + n); z.y = Town.height(z.x, z.z); return Transform3D(Basis(Vector3.UP, atan2(-out.x, -out.z)), z)
func _leave(k: String) -> void: ## that conversation's had. They stay about until he's gone
	for q in scenes.get(k, {}).values(): if is_instance_valid(q): if q.has_meta("tale"): q.get_meta("gem").queue_free(); q.remove_meta("tale")
	for q in scenes.get(k, {}).values(): if is_instance_valid(q): _old.append(q)
	scenes.erase(k)
func _clear() -> void: ## that part's over. People who were standing about for it are left until he's gone
	for q in foes: if is_instance_valid(q): _old.append(q)
	foes.clear(); for b in bits: b.m.queue_free()
	bits = []; if beast: beast.queue_free(); beast = null
	if is_instance_valid(run_.get("q")): _old.append(run_.q)
	if is_instance_valid(run_.get("m")): run_.m.queue_free()
	for g in run_.get("eyes", []): if is_instance_valid(g.q): _old.append(g.q); g.fan.queue_free()
	run_ = {}; meter = {}; _live = ""; gem.visible = false

func tick(dt: float) -> void:
	if w.inside: gem.visible = false; return
	var me := w.player.global_position; _t += dt
	gem.rotation.y += dt * 1.8; for sc in scenes.values(): for q in sc.values(): if is_instance_valid(q) and q.has_meta("gem") and is_instance_valid(q.get_meta("gem")): q.get_meta("gem").rotation.y = gem.rotation.y
	if _live != "" and UI.depth == 0: _play(dt, me)
	if fmod(_t, .4) > dt: return
	for q in _old.duplicate():
		if not is_instance_valid(q): _old.erase(q)
		elif q.global_position.distance_to(me) > 55.0 or q.state == "off" or (q.global_position.distance_to(me) > 18.0 and not w.on_screen(q.global_position)): _old.erase(q); _drop_ped(q)
	_post(); _word_round()
	for i in going(): # something has been going on without him
		var st := step_of(i); if st.k == "wait" and Dates.now() >= float(of(i).get("at", 0.0)): Au.play("beep"); if st.has("m"): UI.toast(st.m, UI.TEAL)
		if st.k == "wait" and Dates.now() >= float(of(i).get("at", 0.0)): go(i, st.n); return
		if st.k == "count" and _done_(i, st) >= int(st.n_): Au.play("good"); fx(st.get("fx", {})); go(i, st.n); return
	var best := ""; var bd := INF; _tidy(); var want_ := []
	for i in Yarns.Y: # everybody who wants a word is there at the same time. Of the parts that are played, the closest
		if not (on(i) or ready(i)): continue
		var st: Dictionary = step_of(i) if on(i) else Yarns.Y[i].steps.a; if st.k in ["wait", "end", "count"] or not about(st) or cooling(i): continue
		var p := where(i); if p == Vector3.INF: continue
		var d := p.distance_to(me); if d > REACH + (float(st.get("r", 40)) if st.k == "find" else 0.0) and not (st.k == "tail" and _live == key(i)): continue
		if st.k == "see":
			want_.append([d - (200.0 if tracked() == i else 0.0) - (40.0 if on(i) else 0.0), key(i) if on(i) else "?" + i, i]); continue
		d -= (30.0 if tracked() == i else 0.0) + (12.0 if _live == key(i) else 0.0); if run_.get("go", false) and _live == key(i): d = -1000.0
		if d < bd: bd = d; best = i
	want_.sort_custom(func(a, b): return a[0] < b[0]); want_ = want_.slice(0, 5); var ks := want_.map(func(a): return a[1])
	for q in want_: # one lot at a time, so it never shows. Whoever is furthest off makes way
		if scenes.has(q[1]): continue
		if scenes.size() >= 5: for sk in scenes.keys(): if not sk in ks: _leave(sk); break
		if scenes.size() < 5: _meet(q[2], step_of(q[2]) if on(q[2]) else Yarns.Y[q[2]].steps.a, q[1])
		break
	var k := key(best) if best != "" else ""
	if k != _live: _clear(); if best != "": _stage(best)
func _tidy() -> void: ## conversations that are over, too late, too far away, or that went badly
	var me := w.player.global_position
	for sk: String in scenes.keys():
		var i := sk.substr(1) if sk.begins_with("?") else sk.get_slice(".", 0); var st: Dictionary = Yarns.Y[i].steps.a if sk.begins_with("?") else step_of(i); var want_: bool = sk == (key(i) if on(i) else "?" + i) and st.k == "see"
		if not want_ or not about(st) or cooling(i) or over_(i): _leave(sk); continue
		if _pos(st.at).distance_to(me) > REACH + 14.0: _leave(sk); continue
		for q in scenes[sk].values():
			if is_instance_valid(q) and (q.state in ["static", "tell", "chat"] or q.global_position.distance_to(me) < 20.0 and not q.state in ["off", "walk"]): continue
			if on(i): of(i).cool = Dates.now() + 240.0; UI.toast("%s has gone home. Give it a few hours." % first(str(st.who)), UI.CORAL)
			else: all()[i] = of(i).merged({cool = Dates.now() + 240.0}, true)
			_leave(sk); break
func _meet(i: String, st: Dictionary, sk: String) -> void: ## they come and stand where they said they would
	var who_: Array = [st.who] + st.get("with", []); var sc := {}
	for q: Ped in w.peds: if q.cast != "" and q.visible and q.cast in who_ and not q.has_meta("told") and not w.on_screen(q.global_position): w._place_ped(q, false) # nobody can be in two places at once
	for n in who_.size():
		var x := by(st.at, 0); var q := _spawn(who_[n], x.origin if n == 0 else _beside(sc[st.who], n), -x.basis.z, st.get("anim", ["idle", "idle2", "foldarms"][hash(who_[n]) % 3])); q.set_meta("told", true); sc[who_[n]] = q; scenes[sk] = sc
	var g := gem.duplicate(); sc[st.who].add_child(g); g.position = Vector3(0, 2.2, 0); g.visible = true; if tracked() != i: g.scale = Vector3.ONE * .62; g.material_override = _quiet()
	sc[st.who].set_meta("tale", i); sc[st.who].set_meta("gem", g)
func _stage(i: String) -> void:
	_live = key(i); id = i; var st: Dictionary = step_of(i) if on(i) else Yarns.Y[i].steps.a
	match st.k:
		"find":
			var r := RandomNumberGenerator.new(); r.seed = hash([i, of(i).s]); var c := _pos(st.at); var got := 0; var tries := 0
			while got < int(st.n_) and tries < 1600:
				tries += 1; var b: Town.Walk = w.town.blocks[r.randi() % w.town.blocks.size()]; var p := b.at(r.randf() * b.total, r.randf_range(-.3, .3)); if tries > 1000: p = c + Vector3(r.randf_range(5.0, 30.0), 0, 0).rotated(Vector3.UP, r.randf() * TAU) # open ground, where there's no pavement
				if p.distance_to(c) > float(st.get("r", 40)) or bits.any(func(q): return q.p.distance_to(p) < (11.0 if tries < 700 else 5.0)): continue
				p.y = Town.height(p.x, p.z); if not _free(p): continue
				var m := _bit(str(st.get("prop", "paper"))); add_child(m); m.global_position = p + Vector3(0, .03, 0); m.rotation.y = r.randf() * TAU; m.visible = not got in of(i).got; bits.append({n = got, p = p, m = m}); got += 1
		"tail": _tail_on(i, st)
		"sneak": _watch_on(i, st)
		"fight":
			for n in int(st.n_):
				var x := by(st.at, n); var q := _spawn("x:Lad:0:%d" % (int(st.get("seed", 40)) + n), x.origin, -x.basis.z, ["foldarms", "idle2", "smoke"][n % 3]); q.nerve = 1.0; q.hp = float(st.get("hp", 45)); foes.append(q)
				if st.get("spar", false): q.set_meta("spar", true); q.power = 3.5
		"dash": if not of(i).has("t0") or of(i).t0 != of(i).s: of(i).t0 = of(i).s; of(i).left = float(st.secs)
		"coax":
			beast = Beast.make(st.animal, st.get("coat", "")); add_child(beast); _seat_beast(i, st)
	_gem(st)
static var _qm: StandardMaterial3D
static func _quiet() -> StandardMaterial3D:
	if _qm == null: _qm = StandardMaterial3D.new(); _qm.albedo_color = Color("bfeaf2"); _qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return _qm
func _beside(a: Ped, n: int) -> Vector3:
	for x in [1.0, -1.0, 1.6, -1.6, 2.2, -2.2]: var at: Vector3 = a.global_position + a.global_basis.x * x - a.global_basis.z * .25; at.y = Town.height(at.x, at.z); if _free(at) and not _taken(at): return at
	return a.global_position + a.global_basis.x * (1.0 + n)
func _gem(st: Dictionary) -> void:
	gem.visible = true; var p := Vector3.INF
	match st.k:
		"do", "dash": p = _pos(st.at) + spot_of(st.at).out * .5 + Vector3(0, 2.5, 0)
		"sneak": p = run_.at + Vector3(0, 1.5, 0)
	if p == Vector3.INF: gem.visible = false
	else: gem.global_position = p
static func _bit(kind: String) -> Node3D:
	var m := MK.new(); var g := MeshInstance3D.new()
	match kind:
		"wheel": m.cyl(Vector3(0, .02, 0), Vector3(0, .075, 0), .05, .05, 14, Color("e8462f")); m.cyl(Vector3(0, .015, 0), Vector3(0, .08, 0), .02, .02, 10, Color("d9dde2"))
		"shard": m.cyl(Vector3(0, 0, 0), Vector3(.05, .19, .02), .06, .008, 5, Color("9fe8ff")); m.cyl(Vector3(.05, 0, .04), Vector3(.12, .11, .06), .04, .006, 5, Color("6fc4f2"))
		"piece": m.box(Vector3(0, .012, 0), Vector3(.10, .022, .08), Color("3f86c8")); m.cyl(Vector3(.06, .002, 0), Vector3(.06, .022, 0), .022, .022, 10, Color("3f86c8"))
		"tag": m.cyl(Vector3(0, .005, 0), Vector3(0, .03, 0), .09, .09, 16, Color("c8382f")); m.cyl(Vector3(.11, .005, 0), Vector3(.11, .016, 0), .032, .032, 12, Color("e6b84a"))
		_: m.box(Vector3(0, .008, 0), Vector3(.21, .012, .29), Color("f2efe4")); m.box(Vector3(.02, .017, -.02), Vector3(.15, .004, .19), Color("8b98a8"))
	g.mesh = m.commit(Mats.toon(0.0035)); return g

# ------------------------------------------------------------ the parts that have to be played
func _play(dt: float, me: Vector3) -> void:
	var i := id; if not on(i): return
	var st := step_of(i)
	match st.k:
		"tail": _tail(i, st, dt, me)
		"sneak": _watch(i, st, dt, me)
		"fight": _brawl(i, st, dt, me)
		"coax": _coax(i, st, dt, me)
		"dash":
			var q := of(i); q.left = float(q.get("left", st.secs)) - dt; meter = {t = st.get("say", "GET THERE"), v = clampf(q.left / float(st.secs), 0, 1), s = "%d" % ceili(maxf(0.0, q.left)), bad = q.left < 15.0}
			if _pos(st.at).distance_to(me) < 4.5: meter = {}; Au.play("good"); fx(st.get("fx", {})); go(i, st.n)
			elif q.left <= 0.0: q.erase("t0"); fail(i, st.get("bad", "Too late."))

## The time runs whether or not he's anywhere near
func clock(dt: float) -> void:
	if UI.depth > 0 or w.busyact: return
	for i in going():
		var st := step_of(i); if st.k != "dash" or _live == key(i) or cooling(i): continue
		var q := of(i); if q.get("t0", "") != q.s: q.t0 = q.s; q.left = float(st.secs)
		q.left = float(q.left) - dt; meter = {t = st.get("say", "GET THERE"), v = clampf(q.left / float(st.secs), 0, 1), s = "%d" % ceili(maxf(0.0, q.left)), bad = q.left < 15.0}
		if q.left <= 0.0: q.erase("t0"); meter = {}; fail(i, st.get("bad", "Too late."))
		return

# ---- following somebody
func lane(a: String, b: String) -> PackedVector3Array: ## along the pavement from one door to another
	var A := spot_of(a); var B := spot_of(b); var s: Vector3 = A.pos + A.out * 1.8; var e: Vector3 = B.pos + B.out * 1.8; var l := Gps.find(w.town, s, e); if l.size() < 4: return PackedVector3Array([s, e])
	var c := PackedVector3Array(); for k in range(1, l.size() - 1): if c.is_empty() or c[-1].distance_to(l[k]) > 1.0: c.append(l[k])
	if c.size() < 2: return PackedVector3Array([s, e])
	for k in c.size(): c[k] = Bend.un(c[k]) # kept to the pavement on the drawing, whatever the bend does to its width
	var s0 := s; s = Bend.un(s); var o := PackedVector3Array([s0]); var d0 := (c[1] - c[0]).normalized(); var side := signf((s - c[0]).dot(d0.cross(Vector3.UP))); if side == 0.0: side = 1.0
	var wide := clampf(absf((s - c[0]).dot(d0.cross(Vector3.UP))), 1.5, 5.0)
	for k in c.size():
		var u := (c[k] - c[k - 1]).normalized() if k > 0 else d0; var v := (c[k + 1] - c[k]).normalized() if k < c.size() - 1 else u; var n1 := u.cross(Vector3.UP) * side; var n2 := v.cross(Vector3.UP) * side; var m := (n1 + n2); m = n1 if m.length() < .3 else m.normalized() / maxf(.45, m.normalized().dot(n1)); o.append(Bend.at(c[k] + m * wide))
	o.append(e); return o
func _tail_on(i: String, st: Dictionary) -> void:
	var l := lane(st.at, st.to); var q := _spawn(st.who, l[0], (l[1] - l[0]).normalized(), "phone"); run_ = {q = q, l = l, k = 1, go = false, sus = 0.0, far = 0.0, age = 0.0, stop = 9.0, look = 0.0, stuck = 0.0}
func _steer(q: Ped, to: Vector3, sp: float, m: Dictionary, dt: float) -> void: ## round the bins and the lamp posts, the way anybody would
	m.think = float(m.get("think", 0.0)) - dt; var d := to.normalized(); var s := d.cross(Vector3.UP)
	if m.think <= 0.0:
		m.think = .14; var was: float = m.get("off", 0.0); var best := 0.0; var bs := INF
		for o in [0.0, .45, -.45, .9, -.9, 1.4, -1.4, 2.0, -2.0]:
			var cost := absf(o) + absf(o - was) * .8; if cost >= bs: continue
			var ok_ := true
			for f in [.7, 1.5]: var at: Vector3 = q.global_position + (d * f + s * o * minf(1.0, f)); at.y = Town.height(at.x, at.z); if not _free(at): ok_ = false; break
			if ok_: bs = cost; best = o
		m.off = best if bs < INF else -was
	q.h.go(sp); q.step(d * 1.3 + s * float(m.off), sp, dt)
func _tail(i: String, st: Dictionary, dt: float, me: Vector3) -> void:
	if not is_instance_valid(run_.get("q")): _clear(); return
	var q: Ped = run_.q; var to := me - q.global_position; to.y = 0.0; var d := to.length()
	if q.state in ["fight", "flee", "down", "dead", "tumble", "hands"]: fail(i, "That's not what following somebody means."); return
	if not run_.go:
		if d < 24.0: run_.go = true; q.state = "led"; UI.toast("There. Hang back, and stand still if they look round.", UI.TEAL); Au.play("tick")
		else: return
	q.state = "led"; run_.age += dt; var L: PackedVector3Array = run_.l; var seen := false
	if run_.look > 0.0: # a look over the shoulder. Everybody does it if they've something to hide
		run_.look -= dt; q.h.play("idle"); q.face(run_.lk, 5.0, dt)
	else:
		run_.stop -= dt; var t: Vector3 = L[run_.k] - q.global_position; t.y = 0.0
		if t.length() < .9:
			run_.k += 1
			if run_.k >= L.size(): meter = {}; Au.play("good"); fx(st.get("fx", {})); q.state = "static"; q.h.play("idle"); go(i, st.n); return
		else:
			var was := q.global_position; _steer(q, t, 1.75, run_, dt); run_.stuck = maxf(0.0, run_.stuck + (dt if was.distance_to(q.global_position) < 1.75 * dt * .4 else -dt)); if run_.stuck > 2.5: run_.stuck = 0.0; run_.k = mini(run_.k + 1, L.size() - 1); if not w.on_screen(q.global_position): q.global_position = L[run_.k - 1]
		if run_.stop <= 0.0: run_.stop = randf_range(8.0, 14.0); run_.look = randf_range(1.6, 2.4); var back := q.global_basis.z; run_.lk = back.rotated(Vector3.UP, randf_range(-.7, .7)); if d < 30.0: q.h.loosen().act("back_look")
	if (run_.age > 5.0 or d < 3.0) and d < 20.0 and (-q.global_basis.z).dot(to / maxf(d, .01)) > .55 and not w.wall_between(q.global_position + Vector3(0, 1.5, 0), me + Vector3(0, 1.2, 0)): seen = true
	var up := (.75 if d < 9.0 else (.42 if d < 14.0 else .30)) * (.6 if w.player.sneaking else 1.0) * (.35 if w.player.velocity.length() < .3 else 1.0) if seen else (.55 if d < 3.6 else 0.0)
	run_.sus = clampf(run_.sus + (up if up > 0.0 else -.10) * dt, 0.0, 1.0); run_.far = maxf(0.0, run_.far + (dt if d > 42.0 else -dt * 2.0))
	meter = {t = "LOSING THEM" if d > 42.0 else ("TOO CLOSE" if d < 6.0 or run_.sus > .5 else "FOLLOWING " + first(st.who).to_upper()), v = run_.sus if d <= 42.0 else run_.far / 7.0, s = "%d M" % int(d), bad = run_.sus > .5 or d > 42.0}
	if run_.sus >= 1.0: q.state = "static"; q.bark([st.get("spot", "Are you following me?")]); fail(i, "You've been seen. Let them forget your face.")
	elif run_.far > 7.0: fail(i, "Lost them.")

# ---- getting past people keeping watch
func _watch_on(i: String, st: Dictionary) -> void:
	var p := spot_of(st.at); var out: Vector3 = p.out; var s := Vector3(out.z, 0, -out.x); var at: Vector3 = p.pos + out * 1.3 + s * 1.6; at.y = Town.height(at.x, at.z); var m := Props.held("crate") if st.get("prop", "crate") == "crate" else _bit("paper"); add_child(m); m.global_position = at + Vector3(0, .02, 0); run_ = {at = at, m = m, eyes = [], sus = 0.0}
	for n in int(st.n_):
		var c: Vector3 = p.pos + out * (3.4 + n * 3.4); var a := c - s * 7.5; var b := c + s * 7.5; a.y = Town.height(a.x, a.z); b.y = Town.height(b.x, b.z); var q := _spawn("x:Guard:0:%d" % (int(st.get("seed", 70)) + n), c.lerp(a if n % 2 else b, .6), s, "idle"); q.global_position.y = Town.height(q.global_position.x, q.global_position.z); q.state = "led"
		var fan := MeshInstance3D.new(); fan.mesh = _fan(); fan.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.add_child(fan); fan.position.y = .06; run_.eyes.append({q = q, a = a, b = b, to = n % 2 == 0, rest = 0.0, fan = fan, stuck = 0.0})
static var _fm: Mesh
static func _fan() -> Mesh:
	if _fm: return _fm
	var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES); var R := 9.0; var A := .60
	for k in 14:
		var a0 := lerpf(-A, A, k / 14.0); var a1 := lerpf(-A, A, (k + 1) / 14.0); t.set_color(Color(1, .82, .25, .42)); t.add_vertex(Vector3.ZERO); t.set_color(Color(1, .82, .25, .03)); t.add_vertex(Vector3(sin(a0) * R, 0, -cos(a0) * R)); t.set_color(Color(1, .82, .25, .03)); t.add_vertex(Vector3(sin(a1) * R, 0, -cos(a1) * R))
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.vertex_color_use_as_albedo = true; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; t.set_material(m); _fm = t.commit(); return _fm
func _watch(i: String, st: Dictionary, dt: float, me: Vector3) -> void:
	var worst := 0.0; var R := 9.0 * (.62 if w.player.sneaking else 1.0) * (.8 if G.is_night() else 1.0)
	for g in run_.eyes:
		var q: Ped = g.q; if not is_instance_valid(q): continue
		if q.state in ["down", "dead", "tumble"]: g.fan.visible = false; continue
		if q.state in ["fight", "flee"]: fail(i, "So much for doing it quietly."); return
		q.state = "led"; g.fan.scale = Vector3(R / 9.0, 1, R / 9.0); var t: Vector3 = (g.b if g.to else g.a) - q.global_position; t.y = 0.0
		if g.rest > 0.0:
			g.rest -= dt; q.h.play("idle"); if g.rest < 1.2: q.face(((g.b if g.to else g.a) - q.global_position) * Vector3(1, 0, 1), 3.0, dt)
		elif t.length() < .6 or g.stuck > 1.2: g.to = not g.to; g.stuck = 0.0; g.rest = randf_range(1.8, 3.4)
		else: var was := q.global_position; _steer(q, t, 1.25, g, dt); g.stuck = maxf(0.0, g.stuck + (dt if was.distance_to(q.global_position) < 1.25 * dt * .4 else -dt))
		var to := me - q.global_position; to.y = 0.0; var d := to.length(); var hears := d < 2.4 and not w.player.sneaking and w.player.velocity.length() > 1.0
		if hears or d < R and (-q.global_basis.z).dot(to / maxf(d, .01)) > cos(.60) and not w.wall_between(q.global_position + Vector3(0, 1.5, 0), me + Vector3(0, .9 if w.player.sneaking else 1.4, 0)): worst = maxf(worst, 1.0 - d / R * .6)
	run_.sus = clampf(run_.sus + (worst * 1.5 if worst > 0.0 else -.35) * dt, 0.0, 1.0); var close: bool = (run_.at as Vector3).distance_to(me) < 26.0
	meter = {t = "THEY'VE SEEN SOMETHING" if worst > 0.0 else "KEEP LOW", v = run_.sus, s = "", bad = worst > 0.0} if close else {}
	if run_.sus >= 1.0: run_.eyes[0].q.bark(["Oi! Who's that?"]); fail(i, st.get("bad", "Seen. Come back when they've settled down."))

# ---- a fight that's been coming
func _brawl(i: String, st: Dictionary, _dt: float, me: Vector3) -> void:
	foes = foes.filter(func(q): return is_instance_valid(q)); if foes.is_empty(): _clear(); return
	if not run_.get("go", false):
		if foes.any(func(q): return q.global_position.distance_to(me) < 4.6 or q.state in ["fight", "down", "dead"]): run_.go = true; for q in foes: if q.state == "static": q.state = "fight"; q.cd = randf_range(.5, 1.6)
		if run_.get("go", false): foes[0].bark(st.get("say", ["Wrong street, mate."]), 2.6); (null if st.get("spar", false) else w.row.start(foes[0], "them"))
		if run_.get("go", false) and st.has("arms"): run_.was = G.s.weapon; G.s.weapon = st.arms; w.player.arm()
		return
	if st.get("spar", false) and G.s.hp < 22.0: _unarm(); run_.go = false; G.s.hp = maxf(G.s.hp, 45.0); fail(i, "Whistle. Sit down, have some water, and go again."); return
	if w.player.dead: run_.go = false; fail(i, ""); return
	var up := foes.filter(func(q): return not q.state in ["down", "dead"]); meter = {t = "STILL STANDING", v = float(up.size()) / foes.size(), s = str(up.size()), bad = true}
	if up.is_empty(): _unarm(); meter = {}; Au.play("good"); fx(st.get("fx", {})); go(i, st.n); return
	if up.all(func(q): return q.state in ["off", "walk", "flee"] or q.global_position.distance_to(me) > 30.0): fail(i, "You left them to it.")

func _unarm() -> void: ## hands back what he was lent
	if run_.has("was"): G.s.weapon = run_.was; run_.erase("was"); w.player.arm()
# ---- an animal that has had enough of people
func _seat_beast(i: String, st: Dictionary) -> void:
	var x := by(st.runs[mini((of(i).got as Array).size(), (st.runs as Array).size() - 1)]); beast.global_position = x.origin; beast.rotation.y = x.basis.get_euler().y; beast.pose({sit = 1.0, wag = .1, up = .2}); run_ = {off = false, fear = 0.0}
func _coax(i: String, st: Dictionary, dt: float, me: Vector3) -> void:
	if beast == null: return
	var to := beast.global_position - me; to.y = 0.0; var d := to.length(); var v: float = w.player.velocity.length()
	if run_.off: # away up the street, and round the corner
		var dir: Vector3 = run_.dir; var q := beast.global_position + Vector3(0, .4, 0); if w.wall_between(q, q + dir * 1.2): run_.dir = dir.rotated(Vector3.UP, 1.1 if hash(i) % 2 == 0 else -1.1); dir = run_.dir
		beast.global_position += dir * 8.5 * dt; beast.global_position.y = Town.height(beast.global_position.x, beast.global_position.z); beast.rotation.y = lerp_angle(beast.rotation.y, atan2(-dir.x, -dir.z), minf(1.0, dt * 9.0)); beast.pose({}); beast.tick(dt, 8.5); run_.t += dt
		if run_.t > 4.0 or d > 34.0: _clear()
		return
	beast.tick(dt, 0.0); var loud := v > (2.6 if d > 4.0 else 1.9) and not w.player.sneaking; run_.fear = clampf(run_.fear + (dt * (1.6 if d < 5.0 else .9) if loud and d < 11.0 else -dt * .5), 0.0, 1.0); beast.pose({sit = 1.0 - run_.fear, low = run_.fear, wag = .1 if d > 4.0 else .5, up = .2 + run_.fear * .5})
	meter = {t = "EASY NOW" if not loud else "SLOW DOWN", v = run_.fear, s = "", bad = loud} if d < 16.0 else {}
	if run_.fear >= 1.0: # off again
		beast.bark(); UI.toast(st.get("bad", "Too quick. Off they go."), UI.CORAL); meter = {}; run_.off = true; run_.t = 0.0; run_.dir = (to / maxf(d, .1)).rotated(Vector3.UP, .4); of(i).got.append((of(i).got as Array).size()); if (of(i).got as Array).size() >= (st.runs as Array).size(): of(i).got = []

# ------------------------------------------------------------ word gets about
func _word_round() -> void: ## two more people with something on their minds each day
	if int(G.s.flags.get("tale_day", -1)) == int(G.s.day) or G.h() < 9.0: return
	G.s.flags.tale_day = int(G.s.day); var l := Yarns.Y.keys().filter(func(i): return ready(i) and not of(i).get("heard", false)); var r := RandomNumberGenerator.new(); r.seed = hash([G.s.day, "tales"])
	for k in (3 if int(G.s.day) <= 1 else 2): if not l.is_empty(): var i: String = l.pop_at(r.randi() % l.size()); all()[i] = {s = "", heard = true, got = [], end = ""}; if k == 0: UI.news("Heard in passing: " + str(Yarns.Y[i].hook), GOLD)
func _post() -> void: ## some of them write
	for i in all(): var q := of(i); if q.has("post") and Dates.now() >= float(q.post): q.erase("post"); var p: Array = Yarns.Y[i].steps[q.end].post; Au.play("beep"); UI.toast(p[1], UI.TEAL); fx(p[2] if p.size() > 2 else {}); return
static func news() -> Array: ## what people are saying about how it all came out
	var o := []; for i in all(): if over_(i) and Yarns.Y.has(i): var n := str(Yarns.Y[i].steps.get(of(i).end, {}).get("news", "")); if n != "": o.append(n)
	return o
func calls() -> Array: ## people near enough to see who'd like a word: for the little map
	if w.inside: return []
	var o := []; for i in Yarns.Y: if tracked() != i and (ready(i) and of(i).get("heard", false) or on(i)): var st: Dictionary = step_of(i) if on(i) else Yarns.Y[i].steps.a; if st.k == "see" and about(st) and not cooling(i): o.append(_pos(st.at))
	return o

# ------------------------------------------------------------ the page on the phone
static func open(ww: World) -> void:
	while true:
		var it := []; var ids := []
		for i in going(): var g := goal(i); it.append({t = g[2].to_upper(), sub = g[3], tick = tracked() == i, right = first(Yarns.Y[i].who)}); ids.append(i)
		for i in Yarns.Y: if ready(i) and of(i).get("heard", false): it.append({t = str(Yarns.Y[i].t).to_upper(), sub = str(Yarns.Y[i].hook), right = "%s to %s" % [_oclock(hours(Yarns.Y[i].steps.a)[0]), _oclock(hours(Yarns.Y[i].steps.a)[1])], col = Color("bfeaf2"), tick = tracked() == i}); ids.append(i)
		for i in all(): if over_(i) and Yarns.Y.has(i): var e: Dictionary = Yarns.Y[i].steps[of(i).end]; it.append({t = str(Yarns.Y[i].t).to_upper(), sub = "%s. %s" % [e.t, e.get("sub", "")], right = "TOLD", off = true}); ids.append(i)
		var left: int = Yarns.Y.size() - ids.size()
		var k := await UI.menu("Stories", it, {w = .68, hue = UI.BLUE, sub = "Other people's lives, in any order. " + ("There are more you haven't heard about yet." if left > 0 else "Tap one to put it on your map.")}); if k < 0 or k >= ids.size(): return
		track(ids[k]); UI.toast("On your map: " + str(Yarns.Y[ids[k]].t), UI.TEAL)
