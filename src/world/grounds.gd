class_name Grounds
extends RefCounted
## The Rec: Weymouth Anchors' ground, in the last fields before the shingle. A pitch, a stand that lets the rain in, two dugouts, lights, and a pavilion with a kettle.
const F := Rect2(47.0, 337.0, 128.0, 63.0); const C := Vector3(104.0, 0, 372.0); const OV := Vector3(-88.0, 0, 372.4); const RG := Vector3(-206.0, 0, 372.4); const RUG := Rect2(-250, 349, 92, 47); const OVAL := Rect2(-137, 346, 94, 54); const PITCH := Rect2(62.0, 342.0, 90.0, 54.0); const HL := 31.0; const HW := 21.0
static func lay(T: Town) -> void:
	_oval(T); _rugby(T); Links.lay(T)
	var B := T.backs; T.gquad(F.position.x, F.position.y, F.end.x, F.end.y, .012, 0, "6d9a4c")
	for i in 10: T.gquad(C.x - HL + i * HL * .2, C.z - HW, C.x - HL + (i + 1) * HL * .2, C.z + HW, .026, 0, "639250" if i % 2 else "72a457")
	for s: float in [-1.0, 1.0]: # where the keepers stand
		for q in [[2.5, 3.5, .030, "74a84c"], [1.7, 2.6, .032, "84a552"], [.8, 1.5, .034, "9aa060"]]:
			for i in 14: # in strips, so it has no corners
				var u := (i + .5) / 14.0 * 2.0 - 1.0; var wd: float = q[0] * sqrt(1.0 - u * u) * (1.0 + .16 * sin(i * 2.4 + q[1])); var zz: float = C.z + u * q[1]; var xx := C.x + s * (HL - 1.5)
				T.gquad(xx - wd, zz - q[1] / 14.0, xx + wd, zz + q[1] / 14.0, q[2], 0, q[3])
	var L := func(x0: float, z0: float, x1: float, z1: float) -> void: T.gquad(C.x + x0, C.z + z0, C.x + x1, C.z + z1, .038, 2, "f1f1ea")
	L.call(-HL, -HW, HL, -HW + .11); L.call(-HL, HW - .11, HL, HW); L.call(-HL, -HW, -HL + .11, HW); L.call(HL - .11, -HW, HL, HW); L.call(-.055, -HW, .055, HW)
	for s: float in [-1.0, 1.0]:
		var a := s * HL; var b := s * (HL - 11.0); L.call(minf(b, b), -13.0, b + .11, 13.0); L.call(minf(a, b), -13.0, maxf(a, b), -12.89); L.call(minf(a, b), 12.89, maxf(a, b), 13.0); var q := s * (HL - 4.0); L.call(q, -6.2, q + .11, 6.2); L.call(minf(a, q), -6.2, maxf(a, q), -6.09); L.call(minf(a, q), 6.09, maxf(a, q), 6.2); L.call(s * (HL - 7.6) - .12, -.12, s * (HL - 7.6) + .12, .12)
	var g: MK = T.c(C).g; g.kind = 2; g.noline = 1
	for i in 40:
		var P := []; for q in [[i, 5.6], [i + 1, 5.6], [i + 1, 5.49], [i, 5.49]]: P.append(C + Vector3(cos(TAU * q[0] / 40.0) * q[1], .040, sin(TAU * q[0] / 40.0) * q[1]))
		g.quad(P[3], P[2], P[1], P[0], Color("f1f1ea"), [], Vector3.UP)
	for s: float in [-1.0, 1.0]: _goal(T, C + Vector3(s * HL, 0, 0), s); for z: float in [-1.0, 1.0]: _flag(T, C + Vector3(s * HL, 0, z * HW))
	# the rail round it, open by the dugouts and at the way in
	var x0 := C.x - HL - 3.2; var x1 := C.x + HL + 3.2; var z0 := C.z - HW - 2.6; var z1 := C.z + HW + 2.6
	_rail(T, Vector3(x0, 0, z0), Vector3(C.x - 14.6, 0, z0)); _rail(T, Vector3(C.x + 14.6, 0, z0), Vector3(x1, 0, z0)); _rail(T, Vector3(C.x - 3.0, 0, z0), Vector3(C.x + 3.0, 0, z0)); _rail(T, Vector3(x0, 0, z1), Vector3(x1, 0, z1)); _rail(T, Vector3(x0, 0, z0), Vector3(x0, 0, z1)); _rail(T, Vector3(x1, 0, z0), Vector3(x1, 0, z1))
	for s: float in [-1.0, 1.0]: _dugout(T, Vector3(C.x + s * 8.8, 0, z0 - .2), "2f6fa8" if s < 0 else "8a3b3f")
	_stand(T, Vector3(x1 + 4.4, 0, C.z)); for q in [[x0 - 1.4, z0 - 1.4], [x1 + 1.2, z0 - 1.4], [x0 - 1.4, z1 + 1.0], [x1 + 1.2, z1 + 1.0]]: _light(T, Vector3(q[0], 0, q[1]))
	# the pavilion, the path to it and the car park
	T.gquad(92.0, 325.0, 110.4, 336.6, .020, 4, "8f8b85"); T.gquad(92.0, 336.6, 128.0, 342.2, .020, 2, "b9b4ac"); T.gquad(C.x - 1.4, 342.2, C.x + 1.4, z0, .020, 2, "b9b4ac")
	T.plot("big", Vector3(118.0, 0, 338.2), Vector3.BACK, 14, {d = 8.4, h = 4.1, style = 5, side = 5, col = "dfe5ea", roof = "gable", rh = 1.7, rs = 9, rc = "4a6a8a", name = "Weymouth Anchors", place = "rec", scol = "1f4f8a", ink = "ffffff", street = "The Rec", sy = 3.66, sz = .62})
	Portland.board(T, Vector3(112.6, 0, 327.4), Vector3.FORWARD, "THE REC", "1f4f8a", "ffffff"); B.put("b:noticeboard", Vector3(108.6, 0, 339.0), Vector3.BACK); B.put("b:picnic", Vector3(131.6, 0, 342.6), Vector3.BACK); B.solid(Vector3(131.6, 0, 342.6), Vector3(1.7, .8, 1.5)); B.put("b:football", C + Vector3(6.0, .03, 3.4))
	for i in 3: B.parks.append([Vector3(96.4 + i * 4.8, 0, 332.8), Vector3(0, 0, 1)])
	for i in 9: B.tree(Vector3(50.0 + i * 15.0 + 3.0 * sin(i * 2.3), 0, 398.4 - (i % 3) * .7), 1.0 + .25 * sin(i * 1.7))
	for q in [[C + Vector3(-7.0, 0, -HW + 2.0), Vector3.BACK, "talk"], [C + Vector3(-5.6, 0, -HW + 2.4), Vector3.LEFT, "talk"], [Vector3(x1 + 1.0, 0, C.z + 3.0), Vector3.LEFT, "idle"], [Vector3(111.0, 0, 340.6), Vector3.RIGHT, "phone"]]: B.spots.append(q)
## The far field: posts, a rail, and grass that's given up in the middle.
static func _rugby(T: Town) -> void:
	var B: Backs = T.backs; var o := RG; var hl := Rugger.HL; var hw := Rugger.HW; var ig := Rugger.INGOAL; T.gquad(o.x - hl - ig - 2.5, o.z - hw - 2.0, o.x + hl + ig + 2.5, o.z + hw + 2.0, .012, 0, "638f47")
	for i in 11: var x := o.x - hl + i * 6.0; T.gquad(x, o.z - hw, x + 6.0, o.z + hw, .024, 0, "5f8c49" if i % 2 else "6c9a50")
	for q in [[-16.0, -7.0, 9.0, 5.0], [-4.0, -4.0, 8.0, 9.0], [9.0, 1.0, 8.0, 6.0], [-28.0, -3.0, 6.0, 6.0], [23.0, -4.0, 6.0, 7.0]]: for j in 4: var z: float = o.z + q[1] + j * q[3] * .25; var e: float = [1.6, 0.0, .4, 2.0][j]; T.gquad(o.x + q[0] + e, z, o.x + q[0] + q[2] - e * .7, z + q[3] * .25, .029, 0, "7d8450")
	var L := func(x0: float, z0: float, x1: float, z1: float) -> void: T.gquad(o.x + x0, o.z + z0, o.x + x1, o.z + z1, .036, 2, "eef2ea")
	for s: float in [-1.0, 1.0]: L.call(minf(s * hw, s * hw) * 0 - hl - ig, s * hw - .06, hl + ig, s * hw + .06); L.call(s * hl - .07, -hw, s * hl + .07, hw); L.call(s * (hl + ig) - .06, -hw, s * (hl + ig) + .06, hw)
	L.call(-.06, -hw, .06, hw)
	for x: float in [-hl + 14.0, hl - 14.0]: L.call(x - .05, -hw, x + .05, hw)
	for x: float in [-7.0, 7.0]: for i in 10: L.call(x - .05, -hw + 1.0 + i * 3.8, x + .05, -hw + 2.8 + i * 3.8)
	for s: float in [-1.0, 1.0]:
		var c := o + Vector3(s * hl, 0, 0); var t: MK = T.c(c).t; for z: float in [-Rugger.POST, Rugger.POST]: t.cyl(c + Vector3(0, 0, z), c + Vector3(0, 8.4, z), .06, .05, 8, Color("f4f4ee")); t.cyl(c + Vector3(0, 0, z), c + Vector3(0, 1.7, z), .17, .17, 10, Color("2a5aa8")); T.col_box(c + Vector3(0, 1.0, z), Vector3(.34, 2.0, .34))
		t.cyl(c + Vector3(0, Rugger.BARH, -Rugger.POST), c + Vector3(0, Rugger.BARH, Rugger.POST), .05, .05, 8, Color("f4f4ee"))
		for z: float in [-hw, hw]: var f := o + Vector3(s * hl, 0, z); T.c(f).t.cyl(f, f + Vector3(0, 1.2, 0), .02, .02, 6, Color("f2efe2")); T.c(f).t.box(f + Vector3(.13, 1.08, 0), Vector3(.24, .18, .02), Color("d9482f"))
	for i in 9: var x := -32.0 + i * 8.0; var p := o + Vector3(x, 0, -hw - 2.6); var t2: MK = T.c(p).t; t2.cyl(p, p + Vector3(0, .95, 0), .035, .035, 6, Color("e9ecef")); if i < 8: t2.cyl(p + Vector3(0, .93, 0), p + Vector3(8.0, .93, 0), .028, .028, 6, Color("e9ecef"))
	for q in [[o + Vector3(6, 0, -hw - 3.4), Vector3.BACK, "idle"], [o + Vector3(-11, 0, -hw - 3.5), Vector3.BACK, "talk"]]: B.spots.append(q)
## The oval behind Hope Road: a square cut short, a rope, a scoreboard and a pavilion with a clock.
static func _oval(T: Town) -> void:
	var B: Backs = T.backs; var o := OV; var rx := Wicket.RX; var rz := Wicket.RZ
	for i in 24: # mown in rings of stripes, in strips so the edge is round
		var z0 := -rz + i * rz / 12.0; var z1 := z0 + rz / 12.0; var zz := (z0 + z1) * .5; var hw := rx * sqrt(maxf(0.0, 1.0 - zz * zz / (rz * rz))); T.gquad(o.x - hw, o.z + z0, o.x + hw, o.z + z1, .016, 0, "82b45a" if i % 2 else "76a852")
	T.gquad(o.x - 11.6, o.z - 5.4, o.x + 11.6, o.z + 5.4, .022, 0, "9cb868"); T.gquad(o.x - 11.2, o.z - 1.5, o.x + 11.2, o.z + 1.5, .026, 0, "d6c794"); T.gquad(o.x - 8.6, o.z - .55, o.x - 3.4, o.z + .55, .028, 0, "c9b884"); T.gquad(o.x + 3.4, o.z - .55, o.x + 8.6, o.z + .55, .028, 0, "c9b884")
	for s: float in [-1.0, 1.0]:
		for q in [[8.84, -1.83, 1.83], [10.06, -1.32, 1.32]]: T.gquad(o.x + s * q[0] - .03, o.z + q[1], o.x + s * q[0] + .03, o.z + q[2], .036, 2, "f6f6f0")
		for z: float in [-1.32, 1.32]: T.gquad(minf(o.x + s * 8.84, o.x + s * 11.2), o.z + z - .03, maxf(o.x + s * 8.84, o.x + s * 11.2), o.z + z + .03, .036, 2, "f6f6f0")
	var t: MK = T.c(o).t; for i in 72: var a := TAU * i / 72.0; var b_ := TAU * (i + 1) / 72.0; t.cyl(o + Vector3(cos(a) * rx, .05, sin(a) * rz), o + Vector3(cos(b_) * rx, .05, sin(b_) * rz), .055, .055, 5, Color("f2f0e6"))
	# sight screens, scoreboard, roller, the bench everybody's grandad sits on
	for s: float in [-1.0, 1.0]: var c := o + Vector3(s * (rx + 2.2), 0, 0); if s > 0: t.box(c + Vector3(0, 1.9, 0), Vector3(.12, 3.0, 5.4), Color("f4f4ee")); for z in [-2.2, 0.0, 2.2]: t.box(c + Vector3(.1, .95, z), Vector3(.10, 1.9, .10), Color("c9ced6")); t.box(c + Vector3(0, .18, z), Vector3(1.1, .10, .10), Color("c9ced6"))
	var sb := o + Vector3(17.0, 0, rz + 1.2 - 2.2); T.col_box(sb + Vector3(0, 1.4, 0), Vector3(4.2, 2.8, .5)); t.box(sb + Vector3(0, 1.75, 0), Vector3(4.2, 1.9, .24), Color("20342c")); for x in [-1.8, 1.8]: t.box(sb + Vector3(x, .45, 0), Vector3(.14, .9, .14), Color("5a4632")); for i in 3: for j in 2: t.box(sb + Vector3(-1.2 + i * 1.2, 2.05 - j * .75, -.13), Vector3(.8, .52, .03), Color("0e1512")); t.box(sb + Vector3(-1.2 + i * 1.2, 2.05 - j * .75, -.15), Vector3(.10, .34, .02), Color("f2efe2"))
	t.cyl(o + Vector3(-30.0, .42, -rz - 1.0 + 2.6), o + Vector3(-28.6, .42, -rz - 1.0 + 2.6), .42, .42, 16, Color("8d5a3a")); t.box(o + Vector3(-29.3, .75, -rz + 2.9), Vector3(.10, .10, 1.9), Color("4a5160"))
	# the club: cricket out of one door, rugby out of the other
	T.plot("big", Vector3(-139.0, 0, 372.4), Vector3.RIGHT, 13, {d = 8.6, h = 4.1, style = 5, side = 5, col = "f1ece0", roof = "gable", rh = 2.1, rs = 9, rc = "8a4a3a", name = "Hope Road Sports Club", place = "hope", scol = "2f6650", ink = "ffffff", street = "Hope Road", sy = 3.66, sz = .62})
	T.gquad(-137.0, 364.0, -129.2, 381.0, .020, 2, "b9b4ac"); for q in [[Vector3(-131.4, 0, 366.4), Vector3.RIGHT], [Vector3(-131.4, 0, 378.6), Vector3.RIGHT]]: B.put("b:picnic", q[0], q[1]); B.solid(q[0], Vector3(1.7, .8, 1.5))
	for q in [[Vector3(-131.0, 0, 370.6), Vector3.RIGHT, "talk"], [Vector3(-130.6, 0, 373.6), Vector3.RIGHT, "idle"], [o + Vector3(3.0, 0, -rz + .2), Vector3.BACK, "phone"]]: B.spots.append(q)
static func _goal(T: Town, p: Vector3, s: float) -> void:
	var t: MK = T.c(p).t; t.kind = 0; var w := Color("f6f6f2"); var n := Color("cfd6dc"); for z: float in [-3.0, 3.0]: t.cyl(p + Vector3(0, 0, z), p + Vector3(0, 2.2, z), .06, .06, 7, w); t.cyl(p + Vector3(s * 1.0, 2.12, z), p + Vector3(0, 2.2, z), .025, .025, 4, w); t.cyl(p + Vector3(s * 1.8, 0, z), p + Vector3(s * 1.0, 2.12, z), .025, .025, 4, w); T.col_box(p + Vector3(s * .9, 1.0, z), Vector3(1.8, 2.0, .12))
	t.cyl(p + Vector3(0, 2.2, -3.06), p + Vector3(0, 2.2, 3.06), .06, .06, 7, w); t.cyl(p + Vector3(s * 1.0, 2.12, -3), p + Vector3(s * 1.0, 2.12, 3), .025, .025, 4, w); T.col_box(p + Vector3(s * 1.7, 1.0, 0), Vector3(.12, 2.0, 6.0))
	for i in 13: var z := -3.0 + i * .5; t.cyl(p + Vector3(s * 1.0, 2.1, z), p + Vector3(s * 1.8, 0, z), .008, .008, 3, n, false)
	for i in 5: var f := i / 5.0; t.cyl(p + Vector3(s * (1.8 - .8 * f), 2.1 * f, -3), p + Vector3(s * (1.8 - .8 * f), 2.1 * f, 3), .008, .008, 3, n, false)
static func _flag(T: Town, p: Vector3) -> void: var t: MK = T.c(p).t; t.kind = 0; t.cyl(p, p + Vector3(0, 1.5, 0), .02, .02, 5, Color("f2f2ee")); t.box(p + Vector3(.19, 1.36, 0), Vector3(.36, .26, .02), Color("ffd34d"))
static func _rail(T: Town, a: Vector3, b: Vector3) -> void:
	var L := a.distance_to(b); var d := (b - a) / L; var n := maxi(1, roundi(L / 2.4)); var c := Color("eef0ee")
	for i in n: var u := a + d * L * i / n; var v := a + d * L * (i + 1) / n; var t: MK = T.c((u + v) * .5).t; t.kind = 0; t.cyl(u + Vector3(0, .98, 0), v + Vector3(0, .98, 0), .035, .035, 6, c); t.cyl(u, u + Vector3(0, .98, 0), .035, .035, 6, c)
	var e: MK = T.c(b).t; e.kind = 0; e.cyl(b, b + Vector3(0, .98, 0), .035, .035, 6, c); T.col_box((a + b) * .5 + Vector3(0, .5, 0), Vector3(L, 1.0, .12), atan2(-d.z, d.x))
static func _dugout(T: Town, p: Vector3, col: String) -> void: ## faces the pitch, +z
	var t: MK = T.c(p).t; t.kind = 0; var c := Color(col); t.box(p + Vector3(0, .95, -1.1), Vector3(5.2, 1.9, .08), c); for s: float in [-1.0, 1.0]: t.box(p + Vector3(s * 2.6, .95, -.5), Vector3(.08, 1.9, 1.25), c.lightened(.1))
	t.box(p + Vector3(0, 1.94, -.45), Vector3(5.4, .08, 1.5), c.darkened(.15)); t.box(p + Vector3(0, .44, -.72), Vector3(4.9, .07, .42), Color("d8c49a")); for s: float in [-2.0, 0.0, 2.0]: t.box(p + Vector3(s, .21, -.72), Vector3(.08, .42, .36), Color("6a7078"))
	t.box(p + Vector3(1.9, .24, .1), Vector3(.5, .3, .32), Color("e8a13a")); T.col_box(p + Vector3(0, 1.0, -.8), Vector3(5.3, 2.0, .7)); T.shade(Transform3D.IDENTITY, p + Vector3(0, .046, -.5), 5.8, 1.9, .8, true)
static func _stand(T: Town, p: Vector3) -> void: ## one small covered stand behind the goal, looking down the pitch: four steps of seats and a tin roof
	var t: MK = T.c(p).t; var con := Color("aeb4bc"); var w := 22.0; t.kind = 0
	for i in 4: t.box(p + Vector3(i * .9 - 1.4, .2 + i * .2, 0), Vector3(.92, .4 + i * .4, w), con); for j in 34: if (j + 1) % 12 != 0: var z := -w * .5 + .6 + j * .62; t.box(p + Vector3(i * .9 - 1.25, .56 + i * .4, z), Vector3(.40, .07, .48), Color("2f6fa8")); t.box(p + Vector3(i * .9 - 1.03, .78 + i * .4, z), Vector3(.06, .42, .48), Color("2f6fa8") if (i + j / 11) % 2 else Color("e9edf1"))
	t.box(p + Vector3(2.05, 2.1, 0), Vector3(.12, 4.2, w), Color("7f8c99")); for s: float in [-1.0, 1.0]: t.box(p + Vector3(.2, 1.7, s * w * .5), Vector3(3.6, 3.4, .10), Color("8b98a5"))
	t.box(p + Vector3(.0, 4.15, 0), Vector3(4.8, .12, w + .8), Color("2f4f72")); t.box(p + Vector3(-2.4, 4.02, 0), Vector3(.10, .5, w + .8), Color("1f4f8a")); for i in 5: t.cyl(p + Vector3(-1.86, 0, -w * .5 + 1.0 + i * 5.0), p + Vector3(-1.86, 4.1, -w * .5 + 1.0 + i * 5.0), .06, .06, 6, Color("e9edf1"))
	T.sign3("WEYMOUTH ANCHORS", T.out_xf(p, Vector3.LEFT), Vector3(0, 4.02, -2.47), .36, Color.WHITE, 12.0); T.col_box(p + Vector3(.2, 1.0, 0), Vector3(3.8, 2.0, w)); T.shade(Transform3D.IDENTITY, p + Vector3(0, .046, 0), 5.6, w + 1.6, .8, true)
static func _light(T: Town, p: Vector3) -> void:
	var t: MK = T.c(p).t; t.kind = 0; var c := Color("9aa3ad"); t.cyl(p, p + Vector3(0, 11.5, 0), .13, .08, 7, c); var d := (C - p); d.y = 0; d = d.normalized(); var x := Vector3(-d.z, 0, d.x); t.cyl(p + Vector3(0, 11.3, 0) - x * 1.3, p + Vector3(0, 11.3, 0) + x * 1.3, .05, .05, 5, c)
	for i in 3: var q := p + Vector3(0, 11.45, 0) + x * (i - 1) * 1.05 + d * .15; t.box(q, Vector3(.55, .42, .55), Color("dfe6ec")); t.box(q + d * .2 + Vector3(0, -.06, 0), Vector3(.42, .30, .42), Color("fff6d8"))
	T.col_box(p + Vector3(0, 1.5, 0), Vector3(.35, 3, .35))
