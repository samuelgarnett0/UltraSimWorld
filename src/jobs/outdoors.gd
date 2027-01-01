class_name Outdoors
extends RefCounted
## Fresh air: beds to weed, lawns to mow, things to brush out of the ground. And bolts, which are done outdoors more often than anybody likes.
## Everything that comes out of the ground: name, what it's worth, archaeology level wanted, how rare (1 common), what it is
const FIND := {
	ammonite = ["Ammonite", 8, 1, 1.0, "Like a snail that went to a good school. 190 million years old"], belemnite = ["Belemnite", 5, 1, 1.0, "The hard bit of a squid. People used to think lightning made them"],
	shelltin = ["Devil's toenail", 6, 1, .8, "An oyster, before oysters were anything special"], pipe = ["Clay pipe", 9, 1, .7, "Somebody put this down two hundred years ago and never found it"],
	musket = ["Musket ball", 14, 4, .5, "Dropped, or aimed and missed"], tooth = ["Shark's tooth", 24, 8, .5, "Still sharp. Mind your thumb"], rib = ["Plesiosaur rib", 60, 14, .30, "Long neck, small head, enormous rib"],
	coin = ["Roman coin", 75, 18, .28, "An emperor nobody can name, wearing leaves"], brooch = ["Saxon brooch", 160, 24, .16, "The pin's gone. So has whoever wore it"], jaw = ["Ichthyosaur jaw", 420, 30, .09, "Two rows of teeth and a very long smile"],
	goldcoin = ["Gold stater", 900, 40, .045, "There's a horse on it, if you've been told there's a horse on it"], skull = ["Pliosaur skull, part of", 2600, 48, .02, "It bit things the size of a van"]}
const OLDC := Color("b9a078"); const DIRT := Color("7a5636")
static func relic(k: String) -> MK: ## lying on its side, a hand's width across
	var m := MK.new()
	match k:
		"ammonite":
			for i in 46: var a := i * .36; var r := .018 + i * .0030; var z := .010 + i * .00062; m.ball(Vector3(cos(a) * r, 0, sin(a) * r), Vector3(z, z * .8, z) * (1.0 if i % 2 == 0 else .86), OLDC if i % 2 == 0 else OLDC.darkened(.22), 8, 5)
		"belemnite": m.cyl(Vector3(-.13, 0, 0), Vector3(.06, 0, 0), .020, .022, 12, Color("6a4a34")); m.cyl(Vector3(.06, 0, 0), Vector3(.15, 0, 0), .022, .002, 12, Color("5a3d2a"))
		"shelltin":
			for i in 9: var a := i * .34; m.ball(Vector3(-.08 + i * .018, i * .002, sin(a) * .03), Vector3(.05 - i * .003, .022, .06 - absf(i - 4) * .006), Color("8f8b80").darkened((i % 2) * .15), 10, 5)
		"pipe": m.cyl(Vector3(-.16, 0, 0), Vector3(.08, 0, 0), .009, .012, 8, Color("ece6d8")); m.cyl(Vector3(.085, -.01, 0), Vector3(.11, .01, -.055), .020, .028, 12, Color("ece6d8")); m.cyl(Vector3(.109, .009, -.053), Vector3(.1105, .0105, -.056), .019, .019, 12, Color("3a322a"))
		"musket": m.ball(Vector3.ZERO, Vector3(.045, .045, .045), Color("8a8f98"), 14, 9); m.ball(Vector3(.02, .03, .01), Vector3(.016, .012, .016), Color("a8adb5"), 8, 5)
		"tooth": m.cyl(Vector3(0, 0, .05), Vector3(0, 0, -.10), .052, .001, 3, Color("3c4048")); m.box(Vector3(0, 0, .06), Vector3(.12, .024, .035), Color("77695a"))
		"rib": for i in 12: var a := -.9 + i * .15; m.ball(Vector3(sin(a) * .19, 0, .16 - cos(a) * .17), Vector3(.024, .016, .018 + absf(i - 6) * .0012), Color("a58c68").darkened((i % 2) * .06), 8, 5)
		"coin", "goldcoin":
			var c := Color("6f8a6a") if k == "coin" else Color("f0c23a"); m.cyl(Vector3(0, -.008, 0), Vector3(0, .008, 0), .075, .075, 26, c); m.cyl(Vector3(0, .008, 0), Vector3(0, .011, 0), .066, .066, 26, c.darkened(.18))
			if k == "coin": m.ball(Vector3(.004, .012, -.008), Vector3(.026, .007, .032), c.lightened(.22)); m.ball(Vector3(.026, .012, -.004), Vector3(.010, .005, .008), c.lightened(.22)); m.ball(Vector3(-.004, .012, .034), Vector3(.030, .006, .012), c.lightened(.22))
			else: m.ball(Vector3(0, .012, 0), Vector3(.032, .007, .014), c.lightened(.3)); m.ball(Vector3(.036, .012, -.016), Vector3(.012, .006, .018), c.lightened(.3)); for i in 4: m.cyl(Vector3(-.026 + i * .017, .012, .008), Vector3(-.032 + i * .021, .012, .038), .005, .004, 6, c.lightened(.3))
		"brooch": m.cyl(Vector3(0, -.006, 0), Vector3(0, .006, 0), .085, .085, 28, Color("9a7a3c")); m.cyl(Vector3(0, .006, 0), Vector3(0, .010, 0), .062, .058, 28, Color("c49a48")); m.ball(Vector3(0, .012, 0), Vector3(.020, .012, .020), Color("b3303c")); for i in 8: var a := i * TAU / 8; m.ball(Vector3(cos(a) * .072, .009, sin(a) * .072), Vector3(.009, .007, .009), Color("7fb6c4") if i % 2 == 0 else Color("e0c070"), 7, 4)
		"jaw":
			for s in [-1.0, 1.0]:
				m.cyl(Vector3(-.17, 0, s * .046), Vector3(.17, 0, s * .010), .020, .010, 8, Color("8c7452")); for i in 11: m.cyl(Vector3(-.14 + i * .029, .006, s * (.030 - i * .0025)), Vector3(-.14 + i * .029, .008, s * (.008 - i * .0006)), .007, .001, 6, Color("efe6cf"))
		_:
			m.ball(Vector3(-.03, 0, 0), Vector3(.15, .05, .085), Color("8c7452"), 14, 9); m.ball(Vector3(.11, -.005, 0), Vector3(.09, .035, .045), Color("9a8160"), 12, 8)
			for s in [-1.0, 1.0]: m.ball(Vector3(-.02, .030, s * .045), Vector3(.030, .022, .024), Color("3c2f22")); for i in 6: m.cyl(Vector3(.05 + i * .024, .0, s * .046 * (1.0 - i * .07)), Vector3(.05 + i * .024, .004, s * (.078 - i * .004)), .009, .001, 6, Color("efe6cf"))
	return m

class Weeds extends Job: ## pull up what shouldn't be there, and nothing else
	var beds := 0; var need := 2; var grip := {}; var from := Vector2.ZERO; var turf: Node3D; var left__ := 0; var wait__ := 0.0
	func view() -> void: look(Vector3(0, 1.75, 1.75), Vector3(0, .02, -.04), 2.9, 1.75)
	func build() -> void:
		ground(Color("6fa04c"), -.02, Vector2(14, 8)); wall(Color("b87a50"), -2.2, 3.4); var m := MK.new(); m.box(Vector3(0, .0, 0), Vector3(2.9, .06, 1.5), Color("5c3f28")); for i in 9: m.box(Vector3(-1.3 + i * .325, .035, 0), Vector3(.10, .03, 1.42), Color("6e4c30"))
		for s in [-1.0, 1.0]: m.box(Vector3(0, .05, s * .79), Vector3(3.04, .13, .08), Color("9a6a3c")); m.box(Vector3(s * 1.49, .05, 0), Vector3(.08, .13, 1.5), Color("9a6a3c"))
		m.cyl(Vector3(1.85, 0, .25), Vector3(1.85, .34, .25), .15, .20, 18, Color("7f8a94")); m.cyl(Vector3(1.85, .33, .25), Vector3(1.85, .345, .25), .19, .20, 18, Color("3a4a30")); put(m, Vector3.ZERO, .005)
	func start() -> void: need = 2; total = 0; _bed()
	func _bed() -> void:
		beds += 1
		if beds > need: finish(); return
		if turf: turf.queue_free()
		turf = Node3D.new(); vp.add_child(turf); things.clear(); left__ = 0; var spots := []
		for x in 9: for z in 4: spots.append(Vector3(-1.3 + x * .325 + R.randf_range(-.05, .05), .05, -.52 + z * .345 + R.randf_range(-.05, .05)))
		for i in range(spots.size() - 1, 0, -1): var j := R.randi() % (i + 1); var q = spots[i]; spots[i] = spots[j]; spots[j] = q
		var nw := 8 + level * 2; var nf := 10 + level
		for i in mini(nw + nf, spots.size()): var bad := i < nw; var n := Node3D.new(); n.position = spots[i]; turf.add_child(n); _plant(n, bad, R.randi() % 3); thing(n, .11, {bad = bad}); if bad: left__ += 1; total += 1.0
	func _plant(n: Node3D, bad: bool, k: int) -> void:
		var m := MK.new(); var g := Color("4f8a3c")
		if bad:
			match k:
				0: # dandelion
					for i in 7: var a := i * .9; m.ball(Vector3(cos(a) * .055, .012, sin(a) * .055), Vector3(.045, .006, .014).rotated(Vector3.UP, 0.0), g.darkened(.1), 7, 4)
					m.cyl(Vector3.ZERO, Vector3(.01, .12, 0), .005, .004, 6, Color("9ab86a")); m.ball(Vector3(.01, .125, 0), Vector3(.030, .014, .030), Color("f4c81e"), 9, 5)
				1: # nettle
					m.cyl(Vector3.ZERO, Vector3(0, .24, 0), .006, .004, 6, g.darkened(.25)); for i in 5: for s in [-1.0, 1.0]: m.ball(Vector3(s * .04 * (1.0 if i % 2 == 0 else .3), .05 + i * .042, s * .04 * (.3 if i % 2 == 0 else 1.0)), Vector3(.034, .008, .022), Color("3c6e34"), 7, 4)
				_: # thistle, or something like one
					m.cyl(Vector3.ZERO, Vector3(-.01, .17, 0), .008, .005, 6, Color("6f9a5a")); m.ball(Vector3(-.01, .18, 0), Vector3(.026, .026, .026), Color("5c8a4a"), 8, 5); m.cyl(Vector3(-.01, .195, 0), Vector3(-.01, .225, 0), .014, .026, 9, Color("a45ac0")); for i in 5: var a := i * 1.3; m.cyl(Vector3(0, .03, 0), Vector3(cos(a) * .09, .045, sin(a) * .09), .008, .001, 4, Color("6f9a5a"))
		else:
			m.cyl(Vector3.ZERO, Vector3(0, .15, 0), .006, .005, 6, g); for s in [-1.0, 1.0]: m.ball(Vector3(s * .04, .06, 0), Vector3(.04, .008, .018), g.lightened(.1), 7, 4)
			var c := Color(["e8506a", "f4f1ea", "5c7fe0"][k] if level < 2 else ["f0a020", "e8c8f0", "b070d8"][k]); for i in 6: var a := i * TAU / 6; m.ball(Vector3(cos(a) * .034, .16, sin(a) * .034), Vector3(.022, .010, .022), c, 8, 4)
			m.ball(Vector3(0, .165, 0), Vector3(.016, .012, .016), Color("f4d040"), 8, 4)
		put(m, Vector3.ZERO, .004, n); n.rotation.y = R.randf() * TAU
	func note_() -> String: return "BED %d OF %d   %d TO GO" % [mini(beds, need), need, left__]
	func tap(p: Vector2, _i: int) -> void: grip = grab(p); from = p
	func drag(p: Vector2, _r: Vector2, _i: int) -> void:
		if grip.is_empty() or not grip.live: return
		var k := clampf((from.y - p.y) / (size.y * .10), 0.0, 1.0); grip.n.position.y = float(grip.y) + k * .10; grip.n.rotation.z = sin(t * 40.0) * .06 * k
		if k >= 1.0: _out(grip); grip = {}
	func lift(_p: Vector2, _i: int) -> void:
		if not grip.is_empty() and grip.live: grip.n.position.y = grip.y; grip.n.rotation.z = 0.0
		grip = {}; carry = {}
	func _out(q: Dictionary) -> void:
		q.live = false; carry = {}; var tw := create_tween(); tw.tween_property(q.n, "position", Vector3(1.85, .55, .25) if q.bad else q.n.position + Vector3(0, .5, .8), .28); tw.tween_property(q.n, "scale", Vector3.ONE * .01, .12)
		if q.bad: left__ -= 1; yes_(["GOT IT", "ROOT AND ALL", "OUT"][R.randi() % 3] if R.randf() < .5 else ""); Au.play("pop", .8, -8)
		else: no_(["THAT WAS A FLOWER", "THEY LIKED THAT ONE", "NOT THAT"][R.randi() % 3], Vector2.INF, 1.0)
		if left__ <= 0 and wait__ <= 0.0: wait__ = .6
	func tick(d: float) -> void:
		if wait__ > 0.0: wait__ -= d; if wait__ <= 0.0: _bed()
	func bot(d: float) -> void:
		bot_t -= d; if bot_t > 0.0 or ended: return
		bot_t = .5; ready_ = true; var l := things.filter(func(q): return q.live and q.bad); if not l.is_empty(): _out(l[0])

class Mow extends Job: ## every blade, and none of the gnomes
	const NX := 26; const NZ := 15; var mm: MultiMesh; var cut := PackedByteArray(); var n_cut := 0; var mower: Node3D; var aim_ := Vector3.INF; var bits_ := []; var hog: Node3D; var hog_v := 1.0; var bump := 0.0; var wob := 0.0; var run_t := 0.0
	func view() -> void: look(Vector3(0, 6.4, 5.2), Vector3(0, 0, .2), 8.2, 4.9)
	func _pos(i: int) -> Vector3: return Vector3((i % NX - (NX - 1) * .5) * .28, 0, (i / NX - (NZ - 1) * .5) * .28)
	func build() -> void:
		ground(Color("7ab050"), 0.0, Vector2(24, 16)); var m := MK.new(); for s in [-1.0, 1.0]: m.box(Vector3(s * 4.2, .5, 0), Vector3(.12, 1.0, 5.4), Color("a0703f"))
		m.box(Vector3(0, .5, -2.7), Vector3(8.5, 1.0, .12), Color("a0703f")); for i in 28: m.box(Vector3(-4.05 + i * .3, .52, -2.62), Vector3(.03, 1.0, .03), Color("85592e"))
		put(m, Vector3.ZERO, .006); var b := MK.new()
		for i in 5: var a := i * 1.256; b.cyl(Vector3(cos(a) * .05, 0, sin(a) * .05), Vector3(cos(a) * .13, .26 + (i % 2) * .05, sin(a) * .13), .030, .002, 4, Color("4f9038") if i % 2 == 0 else Color("62a546"))
		mm = MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = b.commit(Mats.toon(0.0)); mm.instance_count = NX * NZ; var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; vp.add_child(mi)
		for i in NX * NZ: mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, R.randf() * TAU).scaled(Vector3.ONE * R.randf_range(.85, 1.2)), _pos(i)))
		cut.resize(NX * NZ); mower = Node3D.new(); vp.add_child(mower); var w_ := MK.new(); w_.box(Vector3(0, .17, 0), Vector3(.52, .16, .62), Color("d8402c")); w_.box(Vector3(0, .28, -.04), Vector3(.26, .12, .28), Color("2a2f38")); for s in [-1.0, 1.0]: for z in [-.22, .24]: w_.cyl(Vector3(s * .25, .10, z), Vector3(s * .31, .10, z), .10, .10, 14, Color("23262c"))
		for s in [-1.0, 1.0]: w_.cyl(Vector3(s * .20, .22, .28), Vector3(s * .20, .78, .82), .018, .018, 6, Color("aab4be"))
		w_.cyl(Vector3(-.2, .78, .82), Vector3(.2, .78, .82), .022, .022, 8, Color("23262c")); w_.box(Vector3(0, .26, .44), Vector3(.40, .24, .24), Color("394a38")); put(w_, Vector3.ZERO, .008, mower); mower.position = Vector3(-3.6, 0, 1.9)
	func start() -> void:
		total = NX * NZ
		for i in 2 + level: # what has to be gone round
			var p := Vector3(R.randf_range(-2.8, 2.8), 0, R.randf_range(-1.4, 1.2)); if p.distance_to(mower.position) < 1.2 or bits_.any(func(q): return q.p.distance_to(p) < 1.1): continue
			var m := MK.new()
			if i % 2 == 0: m.cyl(Vector3.ZERO, Vector3(0, .24, 0), .12, .09, 12, Color("2f6fb0")); m.ball(Vector3(0, .30, 0), Vector3(.085, .08, .08), Color("f0c4a0")); m.ball(Vector3(0, .25, -.05 if false else .05), Vector3(.075, .09, .04), Color.WHITE); m.cyl(Vector3(0, .34, 0), Vector3(.02, .58, 0), .095, .004, 12, Color("d83a2c"))
			else: m.cyl(Vector3.ZERO, Vector3(0, .10, 0), .24, .22, 16, Color("8a8578")); for j in 8: var a := j * .785; m.ball(Vector3(cos(a) * .13, .15, sin(a) * .13), Vector3(.05, .05, .05), Color(["e8506a", "f4d040", "f4f1ea"][j % 3]))
			bits_.append({p = p, n = put(m, p, .006), t = 0.0}); for j in NX * NZ: if _pos(j).distance_to(p) < .34 and cut[j] == 0: _snip(j)
		hog = Node3D.new(); vp.add_child(hog); var h := MK.new(); h.ball(Vector3(0, .09, 0), Vector3(.10, .09, .14), Color("7a5c40"), 10, 7); h.ball(Vector3(0, .06, -.14), Vector3(.045, .04, .06), Color("d8b48c")); h.ball(Vector3(0, .065, -.20), Vector3(.014, .014, .014), Color("23262c")); for i in 26: var a := R.randf() * PI; var e := R.randf_range(-.8, .9); h.cyl(Vector3(cos(a) * .08, .08 + sin(a) * .07, e * .11), Vector3(cos(a) * .13, .08 + sin(a) * .12, e * .14 + .02), .008, .001, 4, Color("50391f"))
		put(h, Vector3.ZERO, .004, hog); hog.position = Vector3(5.0, 0, 0)
	func _snip(i: int) -> void: cut[i] = 1; n_cut += 1; good = n_cut; var x := mm.get_instance_transform(i); mm.set_instance_transform(i, Transform3D(x.basis.scaled(Vector3(.9, .22, .9)), x.origin))
	func note_() -> String: return "%d%% CUT" % int(100.0 * n_cut / (NX * NZ))
	func tap(p: Vector2, _i: int) -> void: aim_ = ray(p)
	func drag(p: Vector2, _r: Vector2, _i: int) -> void: aim_ = ray(p)
	func lift(_p: Vector2, _i: int) -> void: aim_ = Vector3.INF
	func tick(d: float) -> void:
		if hog and ready_: hog.position.x -= hog_v * d * .55; hog.position.z = sin(t * .5) * 1.2; hog.rotation.y = PI * .5; if hog.position.x < -5.0: hog.position.x = 9.0
		if aim_ == Vector3.INF or ended or bump > 0.0: bump = maxf(0.0, bump - d); return
		var v := aim_ - mower.position; v.y = 0.0; v.x = clampf(v.x, -9, 9); if v.length() < .05: return
		var st := v.normalized() * minf(v.length(), 4.6 * d); mower.position += st; mower.position.x = clampf(mower.position.x, -3.75, 3.75); mower.position.z = clampf(mower.position.z, -2.1, 2.1); mower.rotation.y = lerp_angle(mower.rotation.y, atan2(-v.x, -v.z), 1.0 - exp(-d * 9.0)); mower.position.y = absf(sin(t * 30.0)) * .01
		run_t -= d; if run_t <= 0.0: run_t = .22; Au.play("scrape", .55, -12)
		for i in NX * NZ: if cut[i] == 0 and _pos(i).distance_squared_to(Vector3(mower.position.x, 0, mower.position.z)) < .13: _snip(i)
		for q in bits_: if q.p.distance_to(mower.position) < .50 and t > q.t: q.t = t + 1.6; bump = .35; mower.position -= st.normalized() * .35; no_("CLONK"); good = 0.0; total += 12.0; create_tween().tween_property(q.n, "rotation:z", .5, .1)
		if hog and hog.position.distance_to(mower.position) < .55: no_("MIND THE HEDGEHOG"); total += 20.0; bump = .6; hog.position.x = 9.0
		if n_cut >= NX * NZ - 3: finish(float(NX * NZ) / total)
	func timeup() -> void: finish(float(n_cut) / total)
	func bot(d: float) -> void:
		ready_ = true; bot_t += d; var b := -1; var bd := 99.0
		for i in NX * NZ: if cut[i] == 0: var e := _pos(i).distance_to(mower.position) + absf(_pos(i).z - mower.position.z) * 2.0; if e < bd: bd = e; b = i
		if b < 0: return
		aim_ = _pos(b)
		for q in bits_: # round it, whichever way is shorter
			var e: Vector3 = mower.position - q.p; e.y = 0.0; var v := aim_ - mower.position
			if e.length() < .85 and v.normalized().dot(-e.normalized()) > .2 and v.length() > .3: var tn := Vector3(-e.z, 0, e.x).normalized(); aim_ = mower.position + tn * (1.0 if tn.dot(v) >= 0.0 else -1.0) * .8 + e.normalized() * .25

class Dig extends Job: ## brush it out. Hurry, and it breaks
	const NX := 34; const NZ := 20; const S_ := .035; var mm: MultiMesh; var hp_ := PackedFloat32Array(); var near_ := PackedByteArray(); var n_near := 0; var n_off := 0; var what := "ammonite"; var rel: Node3D; var brush: Node3D; var hurt := 0.0; var quick := 0.0; var at_ := Vector3(0, 0, .5); var crack := 0.0; var snd := 0.0
	func view() -> void: look(Vector3(0, 1.15, .62), Vector3(0, 0, .02), 1.42, .86)
	func _pos(i: int) -> Vector3: return Vector3((i % NX - (NX - 1) * .5) * S_, .028, (i / NX - (NZ - 1) * .5) * S_)
	func build() -> void:
		what = str(o.get("who", "")); if not FIND.has(what): what = "ammonite"
		ground(Color("b79a6a"), -.05, Vector2(8, 6)); var m := MK.new(); m.box(Vector3(0, -.035, 0), Vector3(NX * S_ + .06, .06, NZ * S_ + .06), DIRT.darkened(.18)); for s in [-1.0, 1.0]: m.box(Vector3(0, .0, s * (NZ * S_ * .5 + .05)), Vector3(NX * S_ + .16, .09, .035), Color("c9a06a")); m.box(Vector3(s * (NX * S_ * .5 + .05), 0, 0), Vector3(.035, .09, NZ * S_ + .1), Color("c9a06a"))
		put(m, Vector3.ZERO, .003); rel = put(Outdoors.relic(what), Vector3(R.randf_range(-.18, .18), .008, R.randf_range(-.07, .07)), .003); rel.rotation.y = R.randf_range(-.7, .7); rel.scale = Vector3.ONE * 1.25
		var b := MK.new(); b.ball(Vector3.ZERO, Vector3(.028, .020, .026), Color.WHITE, 6, 4); mm = MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = b.commit(Mats.toon(0.0)); mm.instance_count = NX * NZ; var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; vp.add_child(mi)
		var box_: AABB = rel.mesh.get_aabb().grow(.025); hp_.resize(NX * NZ); near_.resize(NX * NZ); var inv := rel.transform.affine_inverse()
		for i in NX * NZ:
			hp_[i] = 1.0; var p := _pos(i) + Vector3(R.randf_range(-.008, .008), R.randf_range(-.006, .008), R.randf_range(-.008, .008)); mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, R.randf() * TAU).scaled(Vector3.ONE * R.randf_range(.85, 1.25)), p)); var g := R.randf(); mm.set_instance_color(i, (DIRT.lightened(g * .22) if g > .12 else Color("8f8a80")).srgb_to_linear())
			var l := inv * _pos(i); if box_.has_point(Vector3(l.x, box_.get_center().y, l.z)): near_[i] = 1; n_near += 1
		brush = Node3D.new(); vp.add_child(brush); var q := MK.new(); q.cyl(Vector3(0, .05, 0), Vector3(.05, .30, .12), .014, .018, 8, Color("d8a050")); q.cyl(Vector3(0, .035, 0), Vector3(0, .06, .002), .030, .024, 12, Color("aab4be")); q.cyl(Vector3.ZERO, Vector3(0, .038, 0), .040, .030, 12, Color("f0e2c0")); put(q, Vector3.ZERO, .003, brush)
	func start() -> void: total = 1.0
	func note_() -> String: return "%d%% CLEAR%s" % [int(100.0 * n_off / maxf(1.0, n_near)), "   SLOW DOWN" if quick > .9 else ""]
	func tap(p: Vector2, _i: int) -> void: at_ = ray(p, .03)
	func drag(p: Vector2, r: Vector2, _i: int) -> void: var was := at_; at_ = ray(p, .03); _rub(was, at_, r.length() / size.y)
	func _rub(a: Vector3, b: Vector3, k: float) -> void:
		if ended: return
		var any := false; var bone := false; var got := clampf(k * 7.0, .05, .5) * (1.0 - level * .06)
		for i in NX * NZ:
			if hp_[i] <= 0.0: continue
			var p := _pos(i); var c := Geometry3D.get_closest_point_to_segment(p, Vector3(a.x, p.y, a.z), Vector3(b.x, p.y, b.z)); if c.distance_squared_to(p) > .0042: continue
			hp_[i] -= got; any = true; if near_[i] == 1: bone = true
			if hp_[i] <= 0.0: if near_[i] == 1: n_off += 1
			var x := mm.get_instance_transform(i); mm.set_instance_transform(i, Transform3D(x.basis.scaled(Vector3.ONE * (.82 if hp_[i] > 0.0 else .001)), x.origin + (b - a) * .25))
		quick = lerpf(quick, clampf(k / (.034 - level * .003), 0.0, 2.0), .25) if bone else quick * .9
		if bone and quick > 1.0 and t > crack: crack = t + .9; hurt += .14 * (1.0 - minf(.5, float(o.get("slack", 0.0)))); no_(["CAREFUL", "A BIT CAME OFF", "SLOWLY"][R.randi() % 3]); Au.play("scrape", .45, -4)
		if any: snd -= k; if snd <= 0.0: snd = .10; Au.play("scrape", R.randf_range(1.3, 1.7), -14)
		if n_off >= int(n_near * .93): rel.position.y = .05; for i in NX * NZ: if near_[i] == 1 and hp_[i] > 0.0: hp_[i] = 0.0; mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * .001), _pos(i)))
		if n_off >= int(n_near * .93): pop((FIND[what][0] as String).to_upper(), size * Vector2(.5, .28), GOLD, 54); create_tween().tween_property(rel, "position:y", .22, .8).set_trans(Tween.TRANS_BACK); finish(maxf(.15, 1.0 - hurt))
	func timeup() -> void: finish(.5 * n_off / maxf(1.0, n_near))
	func tick(d: float) -> void: quick = maxf(0.0, quick - d * 1.6); brush.position = brush.position.lerp(at_ + Vector3(0, .02, 0), 1.0 - exp(-d * 20.0)); brush.rotation.z = sin(t * 18.0) * .12 * clampf(quick, 0.0, 1.0)
	func bot(d: float) -> void:
		ready_ = true; var b := -1; for i in NX * NZ: if near_[i] == 1 and hp_[i] > 0.0: b = i; break
		if b < 0: return
		var was := at_; var g := _pos(b); at_ = was.move_toward(g, d * .55); if at_.distance_to(g) < .01: at_ = g + Vector3(.02, 0, 0)
		_rub(was, at_, .012)

class Torque extends Job: ## tighten them in the order they light up, and stop before they snap
	var bolts := []; var order := []; var at_n := 0; var turn := 0.0; var on_ := false; var span: Node3D; var lo := .62; var hi := .84; var speed := .8; var kind_ := "engine"; var tick_ := 0.0; var round_ := 0
	func view() -> void: look(Vector3(0, 1.55, 1.05), Vector3(0, .05, .0), 1.95, 1.15)
	func build() -> void:
		top(Color("4a525c"), 4.2, 2.6); wall(Color("39424e"), -1.7, 3.0, Color("2b323c")); var m := MK.new(); m.box(Vector3(0, .07, 0), Vector3(1.50, .14, .74), Color("8b949e")); m.box(Vector3(0, .15, 0), Vector3(1.42, .03, .66), Color("a9b2bb")); for i in 4: m.cyl(Vector3(-.51 + i * .34, .165, 0), Vector3(-.51 + i * .34, .172, 0), .115, .115, 24, Color("5c656f")); m.cyl(Vector3(-.51 + i * .34, .172, 0), Vector3(-.51 + i * .34, .176, 0), .085, .085, 24, Color("3a4048"))
		m.box(Vector3(.95, .06, .1), Vector3(.24, .12, .30), Color("c8402c")); m.cyl(Vector3(-.98, 0, .2), Vector3(-.98, .20, .2), .09, .09, 18, Color("2f6fa8")); m.cyl(Vector3(-.98, .20, .2), Vector3(-.98, .24, .2), .03, .03, 10, Color("e8ecef")); put(m, Vector3.ZERO, .005)
		for i in 8: var p := Vector3(-.60 + (i % 4) * .40, .18, -.26 if i < 4 else .26); var b := MK.new(); b.cyl(Vector3.ZERO, Vector3(0, .035, 0), .045, .045, 6, Color("d8dee4")); b.cyl(Vector3(0, .035, 0), Vector3(0, .037, 0), .026, .026, 12, Color("7a838c")); var n := Node3D.new(); n.position = p; vp.add_child(n); var bm := put(b, Vector3.ZERO, .003, n); var l := glow(Vector3(.17, .004, .17), Vector3(0, .002, 0), Color("2a3038"), n); bolts.append({n = n, b = bm, l = l, done = false})
		span = Node3D.new(); vp.add_child(span); var s := MK.new(); s.box(Vector3(0, .05, .30), Vector3(.05, .022, .52), Color("c4ccd4")); s.cyl(Vector3(0, .0, 0), Vector3(0, .07, 0), .062, .062, 12, Color("aeb7c0")); s.cyl(Vector3(0, .05, .40), Vector3(0, .05, .60), .034, .034, 10, Color("c8402c")); put(s, Vector3.ZERO, .004, span); span.position = Vector3(.9, .22, .5)
	func start() -> void: order = [1, 6, 2, 5, 0, 7, 3, 4]; total = 8.0 + level * 2.0; var w_ := .24 - level * .022 + float(o.get("slack", 0.0)) * .18; lo = .74 - w_ * .5; hi = .74 + w_ * .5; speed = .62 + level * .09; _light()
	func _light() -> void:
		if at_n >= int(total): finish(); return
		for i in 8: (bolts[i].l.material_override as StandardMaterial3D).albedo_color = Color("f4c430") if i == _now() else (Color("2f8f6a") if bolts[i].done else Color("2a3038"))
		turn = 0.0; span.position = bolts[_now()].n.position + Vector3(0, .03, 0); span.rotation.y = .5
	func _now() -> int: return order[at_n % 8]
	func note_() -> String: return "BOLT %d OF %d" % [mini(at_n + 1, int(total)), int(total)]
	func tap(p: Vector2, _i: int) -> void:
		if at_n >= int(total) or ended: return
		for i in 8: if at(bolts[i].n.global_position).distance_to(p) < size.y * .085 and i != _now(): no_("THE LIT ONE"); return
		on_ = true
	func lift(_p: Vector2, _i: int) -> void:
		if not on_ or ended: return
		on_ = false; if turn < .08: return
		if turn < lo: pop("LOOSE", size * Vector2(.5, .30), Color("ffd36a"), 46); good += clampf(turn / lo, 0.0, 1.0) * .4; Au.play("tick", .8)
		elif turn <= hi: yes_("CLICK" if absf(turn - (lo + hi) * .5) > (hi - lo) * .2 else "PERFECT"); bolts[_now()].done = true
		else: no_("TOO TIGHT"); good += .25
		at_n += 1; _light()
	func tick(d: float) -> void:
		if not on_: return
		turn += d * speed * (.75 + turn * .9); span.rotation.y = .5 - turn * 2.4; bolts[_now()].b.rotation.y = -turn * 2.4; tick_ -= d * (1.0 + turn); if tick_ <= 0.0: tick_ = .11; Au.play("tick", 1.4 - turn * .5, -8)
		if turn >= 1.0: on_ = false; no_("SNAPPED IT"); at_n += 1; _light()
	func draw_(c: Control) -> void:
		var w_ := minf(520.0, size.x * .5); var r := Rect2((size.x - w_) * .5, size.y - 92, w_, 34); UI.slab(c, r.grow(4), UI.INK, 8); c.draw_rect(Rect2(r.position.x + w_ * lo, r.position.y, w_ * (hi - lo), r.size.y), Color("3fd08a")); c.draw_rect(Rect2(r.position.x + w_ * hi, r.position.y, w_ * (1.0 - hi), r.size.y), Color("c8402c", .8))
		var x := r.position.x + w_ * clampf(turn, 0.0, 1.0); c.draw_rect(Rect2(x - 4, r.position.y - 9, 8, r.size.y + 18), UI.PAPER)
	func bot(d: float) -> void:
		ready_ = true; bot_t -= d; if bot_t > 0.0 or ended: return
		if not on_: on_ = true
		elif turn >= (lo + hi) * .5 - .01: lift(Vector2.ZERO, 0); bot_t = .2
