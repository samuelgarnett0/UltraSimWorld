class_name Portland
## The island at the end of the road: over Ferry Bridge, along beside the shingle bank, up the hill to the stone village, and on to the lighthouse.
const PX := [-90.0, 0.0, 90.0]; const PZ := [640.0, 735.0, 835.0]
const NS := ["Chesil Road", "High Street", "Castle Road"]; const EW := ["Chiswell", "Easton Street", "Weston Road"]
const SHORE := 404.0; const ISLE := 612.0; const FERRY := [412.0, 436.0]; const BILL := 929.0; const TOP := 9.5
const HW := 4.2; const PW := 3.0
const STONE := ["d9cdb2", "cfc2a5", "e2d8c0", "c6b89b", "d4c6a8"]
const PARK := Rect2(8.0, 846.0, 64.0, 40.0); const TOURING := Rect2(-62.0, 847.0, 53.0, 29.0)
static var edge := PackedVector2Array()

# ------------------------------------------------------------ the lie of the land
static func cw(z: float) -> float: var u := clampf((z - 400.0) / 212.0, 0.0, 1.0); return -90.0 * u * u * (3.0 - 2.0 * u) ## middle of the causeway road
static func wide(z: float) -> float: var g := (cw(z + 1.0) - cw(z - 1.0)) * .5; return sqrt(1.0 + g * g)
static func bank(d: float, z: float) -> float: ## the shingle, going west from the road
	var k := clampf((z - FERRY[1]) / 10.0, 0.0, 1.0) * clampf((662.0 - z) / 16.0, 0.0, 1.0); d = -d
	if d < 11.0: return 0.0
	if d < 20.0: return (d - 11.0) / 9.0 * 3.0 * k
	if d < 24.0: return 3.0 * k
	return lerpf(3.0 * k, -3.2, clampf((d - 24.0) / 27.0, 0.0, 1.0))
static func rise(_x: float, z: float) -> float: return TOP * Hill.swell((z - 650.0) / 77.0) - 5.0 * Hill.swell((z - 848.0) / 78.0) if z > 640.0 else 0.0
static func flat(x: float, z: float) -> float: ## south of the last fields
	if z > ISLE:
		if x < -100.0 and z < 673.0: return maxf(bank(x + 90.0, z), 0.0 if Geometry2D.is_point_in_polygon(Vector2(x, z), outline()) else -9.0)
		if on_road(x, z): return -.12
		return 0.0 if Geometry2D.is_point_in_polygon(Vector2(x, z), outline()) or (x < -90.0 and x > -101.0 and z < 662.0) else -5.0 - Hill.at(x, z)
	var d := (x - cw(z)) / wide(z)
	if z > FERRY[0] and z < FERRY[1]: return (-.12 if absf(d) < HW else 0.0) if absf(d) < 7.3 else -5.0
	if absf(d) < HW: return -.12
	if z <= FERRY[0]: return 0.0 if absf(d) < 7.4 or z < SHORE else -(z - SHORE) * .3
	if d < 0.0: return bank(d, z)
	return 0.0 if d < 7.4 else -5.0
static func on_road(x: float, z: float) -> bool:
	if z < 324.0: return false
	if z < 636.0: return absf(x - cw(z)) < HW * wide(z)
	if z > 839.0: return absf(x) < HW and z < BILL
	if absf(x) > 94.2: return false
	return PX.any(func(q): return absf(x - q) < HW) or PZ.any(func(q): return absf(z - q) < HW)
static func street_at(p: Vector3) -> String:
	if p.z < SHORE + 8.0: return "Portland Road"
	if p.z < 606.0: return "Ferry Bridge" if p.z < FERRY[1] else "Portland Beach Road"
	if p.z > 852.0: return "Portland Bill"
	if p.x > 98.0: return "Portland Castle" if p.z < 700.0 else "Verne Point"
	var best := ""; var bd := 99.0
	for i in 3:
		if absf(p.x - PX[i]) < bd: bd = absf(p.x - PX[i]); best = NS[i]
		if absf(p.z - PZ[i]) < bd: bd = absf(p.z - PZ[i]); best = EW[i]
	return best
static func outline() -> PackedVector2Array:
	if edge.is_empty():
		var o := PackedVector2Array([Vector2(-100, 655), Vector2(-117, 660), Vector2(-127, 671)])
		for i in 14: var z := 684.0 + i * 12.0; o.append(Vector2(-131.0 + 5.0 * sin(z * .071) + 3.0 * sin(z * .19) + maxf(0.0, z - 800.0) * .3, z))
		for q in [[-92, 862], [-70, 881], [-52, 897], [-44, 914], [-37, 932], [-27, 948], [-10, 957], [9, 958], [24, 949], [35, 934], [41, 916], [55, 899], [79, 883], [108, 870], [139, 858], [160, 843], [168, 824], [164, 802], [169, 781], [165, 760], [168, 742], [160, 724], [151, 706], [148, 688], [152, 668], [149, 645], [150, 612], [-82.6, 612], [-100, 612]]: o.append(Vector2(q[0], q[1]))
		edge = o
	return edge

# ------------------------------------------------------------ building it
static func lay(T: Town) -> void: ## after the rest, so nothing in Weymouth moves
	var s0 := T.rng.state; var s1 := T.r2.state; T.rng.seed = 5151; T.r2.seed = 6262
	_ways(T); _ground(T); _causeway(T); _cliffs(T); _village(T); _castle(T); _prison(T); _quarry(T); _bill(T); _motors(T); _outline(T); _park(T); Grounds.lay(T)
	T.rng.state = s0; T.r2.state = s1
static func pts() -> Array: ## the causeway, a node every so often
	var o := [Vector3(0, 0, 320), Vector3(0, 0, 398)]; var z := 414.0; while z < 632.0: o.append(Vector3(cw(z), 0, z)); z += 16.0
	o.append(Vector3(-90, 0, 640)); return o
static func _ways(T: Town) -> void:
	T.gquad(-94.2, 611, -85.8, 635.8, -.126, 4, Town.TAR)
	var P := pts()
	for i in range(1, P.size()): T._road(P[i - 1], P[i], HW, HW if i == 1 else 0.0, HW if i == P.size() - 1 else 0.0); T._link(P[i - 1], P[i])
	for k in 3:
		for r in 3:
			var p := Vector3(PX[k], 0, PZ[r]); T.gquad(p.x - HW, p.z - HW, p.x + HW, p.z + HW, -.118, 4, Town.TAR)
			if k < 2: var b := Vector3(PX[k + 1], 0, PZ[r]); T._road(p, b); T._link(p, b); T._kerb_lamps(p, b)
			if r < 2: var b := Vector3(PX[k], 0, PZ[r + 1]); T._road(p, b); T._link(p, b); T._kerb_lamps(p, b)
	var e := Vector3(0, 0, BILL - 8.0); T._road(Vector3(0, 0, 835), e, HW, HW, 0.0); T._link(Vector3(0, 0, 835), e); T._kerb_lamps(Vector3(0, 0, 835), e)
	_kerb(T, Vector3(-HW, -.02, BILL - 8), Vector3(HW, -.02, BILL - 8), Vector3.FORWARD); T.gquad(-12, BILL - 8.0, 12, BILL + 6.0, -.02, 5, "6a6e7c", 1.0, [Vector2(0, 7), Vector2(24, 7), Vector2(24, -7), Vector2(0, -7)]) # where the coaches turn
static func _poly(T: Town, poly: PackedVector2Array, y: float, kind: float, col: String) -> void: ## any shape of open ground, in hundred-metre pieces so what is out of view is not drawn
	var lo := Vector2(INF, INF); var hi := -lo; for v in poly: lo = lo.min(v); hi = hi.max(v)
	for i in range(floori(lo.x / 100.0), floori(hi.x / 100.0) + 1): for j in range(floori(lo.y / 100.0), floori(hi.y / 100.0) + 1):
		var a := Vector2(i, j) * 100.0; var m: MK = T.c(Vector3(a.x + 50, 0, a.y + 50)).g; m.kind = kind; m.noline = 1
		for q in Geometry2D.intersect_polygons(poly, PackedVector2Array([a, a + Vector2(100, 0), a + Vector2(100, 100), a + Vector2(0, 100)])):
			var t := Geometry2D.triangulate_polygon(q)
			for k in range(0, t.size(), 3):
				var A := q[t[k]]; var B := q[t[k + 1]]; var C := q[t[k + 2]]; if (B - A).cross(C - A) > 0.0: var s := B; B = C; C = s
				var n := m.V.size(); for v in [A, B, C]: m.vert(Vector3(v.x, y, v.y), Vector3.UP, Color(col), v)
				m.I.append_array([n, n + 2, n + 1])
static func _rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array: return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])
static func _ground(T: Town) -> void:
	for half in [_rect(-200, 600, 200, 735), _rect(-200, 735, 200, 1000)]:
		var bits := Geometry2D.intersect_polygons(outline(), half)
		for h in [_rect(-94.2, 635.8, 94.2, 839.2), _rect(-94.2, 600, -85.8, 640), _rect(-HW, 835, HW, BILL - 8.0), _rect(-12, BILL - 8.0, 12, BILL + 6.0)]:
			var next := []; for b in bits: next.append_array(Geometry2D.clip_polygons(b, h))
			bits.assign(next)
		for b in bits: _poly(T, b, -.03, 0, "7da25a")
	T.gquad(-85.8, 612, 150, 635.8, 0, 9, "cfc1a4"); T.gquad(-100, 635.8, -94.2, 660, 0, 2, "b9b4ac") # the harbour front
	for q in [[-97.2, 660, -94.2, 839.2], [94.2, 635.8, 97.2, 839.2], [-94.2, 839.2, -HW, 842.2], [HW, 839.2, 94.2, 842.2], [-7.2, 842.2, -HW, 921], [HW, 842.2, 7.2, 921]]: T.gquad(q[0], q[1], q[2], q[3], 0, 2, "b9b4ac")
	var W := func(x0: float, z0: float, x1: float, z1: float, n: Vector3) -> void: _kerb(T, Vector3(x0, 0, z0), Vector3(x1, 0, z1), n)
	W.call(-94.2, 635.8, -94.2, 839.2, Vector3.RIGHT); W.call(94.2, 635.8, 94.2, 839.2, Vector3.LEFT); W.call(-85.8, 635.8, 94.2, 635.8, Vector3.BACK); W.call(-94.2, 839.2, -HW, 839.2, Vector3.FORWARD); W.call(HW, 839.2, 94.2, 839.2, Vector3.FORWARD)
	W.call(-HW, 839.2, -HW, BILL - 8, Vector3.RIGHT); W.call(HW, 839.2, HW, BILL - 8, Vector3.LEFT); W.call(-HW, 324.2, -HW, SHORE, Vector3.RIGHT); W.call(HW, 324.2, HW, SHORE, Vector3.LEFT); W.call(-94.2, ISLE, -94.2, 635.8, Vector3.RIGHT); W.call(-85.8, ISLE, -85.8, 635.8, Vector3.LEFT)
	for i in 46:
		var p := Vector3(T.rng.randf_range(-125, 160), 0, T.rng.randf_range(850, 905) if i % 3 else T.rng.randf_range(700, 840)); if (absf(p.x) < 100 and p.z < 850) or absf(p.x) < 11 or not Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), outline()) or (p.x > 98 and p.z < 838): continue
		if PARK.has_point(Vector2(p.x, p.z)) or TOURING.has_point(Vector2(p.x, p.z)): T.rng.randf(); T.rng.randf(); continue # the holiday park keeps its grass short
		T.kit.put("shrub", Hill_at(p, T.rng.randf_range(.7, 1.3)), Color.WHITE, T.rng.randf())
	var sea := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(1660, 1700); sea.mesh = pm; sea.position = Vector3(-670, Town.SEA, SHORE + 850.0); sea.material_override = Mats.named("sea"); T.add_child(sea)
static func _kerb(T: Town, a: Vector3, b: Vector3, n: Vector3) -> void: ## a to b, facing the road
	var L := a.distance_to(b); var k := maxi(1, int(L / 40.0)); var d := n.cross(Vector3.UP); if d.dot(b - a) < 0: var s := a; a = b; b = s
	for i in k:
		var u := a.lerp(b, float(i) / k); var v := a.lerp(b, float(i + 1) / k); var m: MK = T.c((u + v) * .5 - n).g; m.kind = 14; m.noline = 1; var lo := Vector3(0, -.13, 0); var back := -n * .2 + Vector3(0, .012, 0); var c := Color("bdb6a8"); var x0 := L * i / k; var x1 := L * (i + 1) / k
		m.quad(v + lo, u + lo, u + Vector3(0, .012, 0), v + Vector3(0, .012, 0), c.darkened(.12), [Vector2(.3, x1), Vector2(.3, x0), Vector2(.6, x0), Vector2(.6, x1)], n)
		m.quad(v + Vector3(0, .012, 0), u + Vector3(0, .012, 0), u + back, v + back, c, [Vector2(.1, x1), Vector2(.1, x0), Vector2(.8, x0), Vector2(.8, x1)], Vector3.UP)
static func Hill_at(p: Vector3, s := 1.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, p.x * 7.0) * Basis.from_scale(Vector3.ONE * s), p)

static func _causeway(T: Town) -> void:
	# the last fields, then a shingle shore
	for q in [[-900.0, -HW], [HW, 176.0]]:
		var x: float = q[0]
		while x < q[1] - .1: var x1 := minf(x + 60.0, q[1]); var m: MK = T.c(Vector3(x + 30, 0, 408)).g; m.kind = 3; m.noline = 1; if absf(x) > 5 or absf(x1) > 5: m.quad(Vector3(x, 0, SHORE), Vector3(x, -3.0, SHORE + 10), Vector3(x1, -3.0, SHORE + 10), Vector3(x1, 0, SHORE), Color("cdb691")); x = x1
	for s: float in [-1.0, 1.0]: T.gquad(minf(s * HW, s * 7.2), 324.2, maxf(s * HW, s * 7.2), SHORE, 0, 2, "b9b4ac")
	T.front("e", Rect2(-27.2, 352, 20, 30), "semi", "Portland Road", {}); T.front("w", Rect2(7.2, 352, 20, 30), "semi", "Portland Road", {})
	var P := func(z: float, d: float, y := 0.0) -> Vector3: return Vector3(cw(z) + d * wide(z), y, z)
	var z := SHORE
	while z < ISLE - .1:
		var z1 := minf(z + 4.0, ISLE); var mid := (z + z1) * .5; var on_bridge: bool = mid > FERRY[0] and mid < FERRY[1]; var e := T.c(P.call(mid, 0.0)); var m: MK = e.g; var t: MK = e.t; var f: MK = e.f
		var strip := func(d0: float, d1: float, y0: float, y1: float, w0: float, w1: float, st: int, col: String) -> void:
			m.kind = st; m.noline = 1; m.quad(P.call(z, d0, y0), P.call(z1, d0, w0), P.call(z1, d1, w1), P.call(z, d1, y1), Color(col))
		for s: float in [-1.0, 1.0]:
			var a := HW * s; var b := 7.4 * s
			strip.call(minf(a, b), maxf(a, b), 0, 0, 0, 0, 2, "b9b4ac")
			m.kind = 14; var q0: Vector3 = P.call(z, a); var q1: Vector3 = P.call(z1, a); if s > 0: m.quad(q1 + Vector3(0, -.13, 0), q1, q0, q0 + Vector3(0, -.13, 0), Color("a8a49c"), [], Vector3(-1, 0, 0))
			else: m.quad(q0 + Vector3(0, -.13, 0), q0, q1, q1 + Vector3(0, -.13, 0), Color("a8a49c"), [], Vector3(1, 0, 0))
			if on_bridge or s > 0 or z < FERRY[0]: # railings over the water
				t.kind = 0; t.cyl(P.call(z, 7.3 * s, 1.02), P.call(z1, 7.3 * s, 1.02), .045, .045, 5, Color("e9e6da")); t.cyl(P.call(z, 7.3 * s, .55), P.call(z1, 7.3 * s, .55), .03, .03, 5, Color("e9e6da")); t.box(P.call(z, 7.3 * s, .5), Vector3(.09, 1.05, .09), Color("e9e6da"))
				var c: Vector3 = P.call(mid, 7.45 * s, .8); T.col_box(c, Vector3(.2, 2.4, 4.0 * wide(mid) + .1), atan2(q1.x - q0.x, q1.z - q0.z))
			if on_bridge or s > 0: # stone or steel down to the water
				var u0: Vector3 = P.call(z, b); var u1: Vector3 = P.call(z1, b); var dn := Vector3(0, -1.1 if on_bridge else -3.6, 0); f.kind = 2.3 if on_bridge else 7.3; f.noline = 4; var col := Color("8fa3ab") if on_bridge else Color(STONE[int(z) % 5])
				if s > 0: f.quad(u1 + dn, u0 + dn, u0, u1, col, [Vector2(z1, 0), Vector2(z, 0), Vector2(z, 3.6), Vector2(z1, 3.6)])
				else: f.quad(u0 + dn, u1 + dn, u1, u0, col, [Vector2(z, 0), Vector2(z1, 0), Vector2(z1, 1.1), Vector2(z, 1.1)])
		if not on_bridge and z >= FERRY[1]: # verge, the bank, and the beach running down the far side
			var L := [-7.4, -11.0, -15.5, -20.0, -24.0, -33.0, -42.0, -51.0]
			for i in 7: strip.call(L[i + 1], L[i], bank(L[i + 1], z), bank(L[i], z), bank(L[i + 1], z1), bank(L[i], z1), 0 if i == 0 else 3, "8aa860" if i == 0 else ["d2bd98", "ccb48e", "d6c3a0", "c9b088", "c0a580", "ad9270"][i - 1])
			T.col_box(P.call(mid, -39.0, 1.0), Vector3(.3, 8.0, 4.6), atan2(cw(z1) - cw(z), z1 - z))
		if int(z) % 24 == 0 and not on_bridge: T._lamp(P.call(z, 6.7), Vector3(-1, 0, 0))
		z = z1
	T.col_box(Vector3(cw(436.0) - 31.0, 1, 435.6), Vector3(48, 8, .4))
	T.col_box(Vector3(-128.6, 1, 667), Vector3(.4, 8, 12))
	# Chesil Cove: the bank carries on until it meets the cliff
	z = ISLE
	while z < 662.0:
		var z1 := z + 5.0; var m: MK = T.c(Vector3(-120, 0, z)).g; m.noline = 1; var L := [-10.0, -15.5, -20.0, -24.0, -33.0, -42.0, -51.0]; MK.rise = 0.0
		for i in 6: m.kind = 3; m.quad(Vector3(-90 + L[i + 1], bank(L[i + 1], z), z), Vector3(-90 + L[i + 1], bank(L[i + 1], z1), z1), Vector3(-90 + L[i], bank(L[i], z1), z1), Vector3(-90 + L[i], bank(L[i], z), z), Color(["d2bd98", "ccb48e", "d6c3a0", "c9b088", "c0a580", "ad9270"][i]))
		MK.rise = NAN; T.col_box(Vector3(-129, 1, z + 2.5), Vector3(.3, 8, 5.2)); z = z1
	T.gquad(-100, ISLE, -94.2, 635.8, 0, 2, "b9b4ac")
	# railings at the fields' edge, the piers under the bridge, boats on the harbour side
	T.col_box(Vector3(-170, 2, SHORE + 1), Vector3(325, 5, .5)); T.col_box(Vector3(92, 2, SHORE + 1), Vector3(169, 5, .5))
	for q: float in [418.0, 430.0]: var t: MK = T.c(Vector3(cw(q), 0, q)).t; t.kind = 0; t.box(Vector3(cw(q), -2.6, q), Vector3(13.6, 3.4, 1.6), Color("c9bda6"))
	for q in 12: var zz := 446.0 + q * 13.0; T._boat(Vector3(cw(zz) + 22 + (q % 3) * 13, Town.SEA, zz), T.rng.randf_range(.8, 1.4), q)
	for q in 5: var zz := 452.0 + q * 34.0; var f := Vector3(cw(zz) - 9.2 * wide(zz), 0, zz); T.bit("bench" if q % 2 else "bin2", f, Vector3.LEFT if q % 2 else Vector3.RIGHT, .4)
	for q in 9: # pontoons and yachts off the harbour front
		var x := -60.0 + q * 17.0; var t: MK = T.c(Vector3(x, 0, 600)).t; t.kind = 0; t.box(Vector3(x, -.95, 598), Vector3(1.8, .3, 26), Color("b08e63")); t.box(Vector3(x, -.6, 611.6), Vector3(1.6, .1, 2.6), Color("9aa3ad"))
		for s in 3: T._boat(Vector3(x + 4.6, Town.SEA, 590.0 + s * 7.5), T.rng.randf_range(.8, 1.2), q + s)

static func _cliffs(T: Town) -> void: ## Portland stone in its beds, all the way round
	var P := outline(); var n := P.size(); var ctr := Vector2(10, 780); MK.rise = 0.0
	var R := []
	for i in n:
		var p := P[i]; var a := P[(i + n - 1) % n]; var b := P[(i + 1) % n]; var d := (b - a).normalized(); var out := Vector2(d.y, -d.x); if out.dot(p - ctr) < 0: out = -out
		var h := Hill.at(p.x, p.y); var ring := []; var wall := p.y < ISLE + .1 # built sea wall along the harbour
		for j in 6: var u := j / 5.0; var o := 0.0 if j == 0 or wall else (u * 3.2 + .9 * sin(i * 2.7 + j * 1.9) * (1.0 if j < 5 else .3) + .5 * sin(i * 5.1 + j * 4.3)); o = maxf(o, 0.0 if j == 0 else .05); ring.append(Vector3(p.x + out.x * o, lerpf(h, -4.0, pow(u, 1.15)) - .03, p.y + out.y * o))
		R.append(ring)
	var run := 0.0
	for i in n:
		var A: Array = R[i]; var B: Array = R[(i + 1) % n]; var L: float = P[i].distance_to(P[(i + 1) % n]); var skip := i >= n - 2 # up against the beach
		if skip: continue
		var mid := (P[i] + P[(i + 1) % n]) * .5; var f: MK = T.c(Vector3(mid.x, 0, mid.y)).f; f.noline = L
		for j in 5:
			f.kind = 7.0 + .1 + fmod(i * .17 + j * .31, .8); var c := Color(STONE[(i * 3 + j * 2) % 5]).darkened(.05 * j + (.10 if j % 2 else 0.0)); var y0: float = A[j].y; var y1: float = A[j + 1].y
			f.quad(B[j], A[j], A[j + 1], B[j + 1], c, [Vector2(run + L, y0), Vector2(run, y0), Vector2(run, y1), Vector2(run + L, y1)])
		run += L
		var d2 := (P[(i + 1) % n] - P[i]); MK.rise = Hill.at(mid.x, mid.y); T.col_box(Vector3(mid.x, 1.0, mid.y), Vector3(.4, 7.0, L + .3), atan2(d2.x, d2.y)); 
		if mid.y > ISLE + 1.0: # a low rail along the cliff path, and fallen blocks at the bottom
			var t: MK = T.c(Vector3(mid.x, 0, mid.y)).t; t.xf = Transform3D.IDENTITY; t.kind = 0; var inn := (ctr - mid).normalized() * .9
			var a3 := Vector3(P[i].x + inn.x, 0, P[i].y + inn.y); var b3 := Vector3(P[(i + 1) % n].x + inn.x, 0, P[(i + 1) % n].y + inn.y); MK.rise = NAN; var m2 := maxi(1, int(L / 5.0))
			for q in m2: var u := a3.lerp(b3, float(q) / m2); var v := a3.lerp(b3, float(q + 1) / m2); t.box(u + Vector3(0, .45, 0), Vector3(.12, .95, .12), Color("8a6f52")); t.cyl(u + Vector3(0, .82, 0), v + Vector3(0, .82, 0), .025, .025, 4, Color("9a9a96"))
			MK.rise = 0.0
			for q in 2: var w := P[i].lerp(P[(i + 1) % n], .3 + q * .4) + (mid - ctr).normalized() * T.rng.randf_range(4.5, 9.0); t.xf = Transform3D(Basis(Vector3(.3, 1, .2).normalized(), T.rng.randf() * TAU), Vector3(w.x, Town.SEA + .2, w.y)); t.box(Vector3.ZERO, Vector3(T.rng.randf_range(1.6, 3.6), T.rng.randf_range(1.2, 2.2), T.rng.randf_range(1.4, 3.0)), Color(STONE[(i + q) % 5]).darkened(.12), Vector2(.8, .85))
			t.xf = Transform3D.IDENTITY
	MK.rise = NAN

static func _village(T: Town) -> void:
	for k in 2:
		for r in 2:
			var x0: float = PX[k] + HW; var x1: float = PX[k + 1] - HW; var z0: float = PZ[r] + HW; var z1: float = PZ[r + 1] - HW; T._pave(0, 9, x0, x1, z0, z1)
			var rc := Rect2(x0 + PW, z0 + PW, x1 - x0 - PW * 2, z1 - z0 - PW * 2); T.blocks.append(Town.Walk.new(rc.grow(1.4), .55)); T.lots[Vector2i(k, 10 + r)] = rc
			T.gquad(rc.position.x, rc.position.y, rc.end.x, rc.end.y, .012, 0 if r == 0 else 4, "6f9a54" if r == 0 else "8c8984")
			var S := {n = EW[r], s = EW[r + 1], w = NS[k], e = NS[k + 1]}
			match Vector2i(k, r):
				Vector2i(0, 0): T.front("n", rc, "cott", S.n, {}); T.front("w", rc, "cott", S.w, {inset = 12.0}); T.front("e", rc, "terr", S.e, {inset = 12.0}); T.front("s", rc, "terr", S.s, {})
				Vector2i(1, 0):
					T.row(Vector3(rc.position.x, 0, rc.position.y), Vector3(rc.end.x, 0, rc.position.y), Vector3.FORWARD, S.n, ["chandler", "news", "icecream", "surf"], Town.FILL)
					T.front("w", rc, "terr", S.w, {inset = 13.0}); T.front("e", rc, "semi", S.e, {inset = 16.0}); T.front("s", rc, "terr", S.s, {})
				Vector2i(0, 1): T.front("n", rc, "terr", S.n, {})
				Vector2i(1, 1):
					T.row(Vector3(rc.position.x, 0, rc.position.y), Vector3(rc.position.x, 0, rc.end.y), Vector3.LEFT, S.w, ["news", "bakery", "butcher", "charity", "antiques", "gallery"], Town.FILL)
					T.front("n", rc, "cott", S.n, {from = .16}); T.front("e", rc, "semi", S.e, {inset = 15.0}); T.front("s", rc, "terr", S.s, {from = .16})
			T._street_bits(rc)
static func _motors(T: Town) -> void: ## two car dealers on the way out of town, one either side of the road and nothing else in common
	var B := T.backs; var a := Rect2(8.0, 384.0, 34, 17); T.yards["banger"] = a; T.gquad(a.position.x, a.position.y, a.end.x, a.end.y, .012, 8, "9a8f7c")
	var old := ["hatch", "city", "van", "estate", "hatch", "saloon", "city", "hatch", "estate", "van", "saloon", "hatch"]; var pc := ["b3202f", "7fb4d8", "f4f1ea", "2d6f5a", "d9772f", "5d6274", "6b2350", "cfd6e4", "2a3560", "f4f1ea", "15151f", "19808a"]
	for i in 12: var p := Vector3(a.position.x + 3.2 + (i % 6) * 4.0, 0, a.position.y + (3.6 if i < 6 else 12.8)); B.parks.append([p, Vector3(.12 * sin(i * 2.3), 0, -1).normalized(), old[i], pc[i]]); if i % 3 == 0: B.put("r:pricecar%d" % (i / 3 % 3 + 1), p + Vector3(0, 1.62, 0), Vector3.FORWARD)
	var hut := Vector3(a.end.x - 4.5, 0, a.position.y + 8.6); B.put("b:caravan", hut, Vector3.LEFT); B.solid(hut, Vector3(4.2, 2.4, 2.2), Vector3.LEFT); B.put("b:tyres", hut + Vector3(-.6, 0, 4.6), Vector3.LEFT); B.solid(hut + Vector3(-.6, 0, 4.6), Vector3(1.2, 1.0, 1.2)); B.put("b:skip", hut + Vector3(1.4, 0, -5.6), Vector3.LEFT); B.solid(hut + Vector3(1.4, 0, -5.6), Vector3(3.2, 1.3, 1.7), Vector3.LEFT)
	for i in 4: B.put("r:dealerflags", Vector3(a.position.x + .5, 0, a.position.y + 1.5 + i * 4.6), Vector3.LEFT)
	board(T, Vector3(9.4, 0, 383.2), Vector3.LEFT, "BANGER & MASH", "d9772f", "fff4dc"); T.places["banger"] = {name = "Banger & Mash", pos = hut + Vector3(-1.9, 0, 0), out = Vector3.LEFT, kind = "sight"}
	var h := Rect2(-46.0, 384.0, 38, 17); T.yards["halcyon"] = Rect2(-26, 384, 18, 17); T.gquad(h.position.x, h.position.y, h.end.x, h.end.y, .012, 9, "b8bcc2")
	T.plot("big", Vector3(-26.5, 0, 392.5), Vector3.RIGHT, 16, {d = 14, h = 6.0, style = 5, side = 5, col = "2b2f3a", name = "Halcyon Performance", place = "halcyon", scol = "15151f", ink = "9fe3f0", street = "Portland Road", sy = 5.0, sz = .8})
	var fast := ["sport", "suv", "sport", "sport", "suv", "sport", "saloon", "sport"]; var fc := ["ffd23f", "15151f", "b3202f", "19808a", "cfd6e4", "2a3560", "15151f", "f4f1ea"]
	for i in 8: B.parks.append([Vector3(-12.2 if i < 4 else -19.6, 0, 386.2 + (i % 4) * 4.2), Vector3(1, 0, .28).normalized(), fast[i], fc[i]])
	board(T, Vector3(-9.0, 0, 383.2), Vector3.RIGHT, "HALCYON", "15151f", "9fe3f0")
static func board(T: Town, p: Vector3, f: Vector3, tx: String, bg: String, ink: String) -> void: ## a sign on two posts beside the road, the same on both faces
	var t: MK = T.c(p).t; var X := T.out_xf(p, f); t.xf = X; t.kind = 0; t.box(Vector3(-1.5, 1.3, 0), Vector3(.12, 2.6, .12), Color("5d6470")); t.box(Vector3(1.5, 1.3, 0), Vector3(.12, 2.6, .12), Color("5d6470")); t.box(Vector3(0, 2.6, 0), Vector3(3.9, 1.1, .16), Color(bg)); t.box(Vector3(0, 2.6, 0), Vector3(4.0, 1.2, .08), Color(ink)); t.xf = Transform3D.IDENTITY
	T.sign3(tx, X, Vector3(0, 2.6, -.10), .46, Color(ink), 3.6); T.sign3(tx, X * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO), Vector3(0, 2.6, -.10), .46, Color(ink), 3.6); T.col_box(p + Vector3(0, 1.2, 0), Vector3(3.2, 2.4, .2), atan2(-f.x, -f.z))
static func _outline(T: Town) -> void: ## the island as it looks from Weymouth: a pale shape on the water, a hundred triangles, tucked just inside the real one
	var m := MK.new(); var P := outline(); var c := Vector2(10, 780); var n := P.size(); var L := MK.laying; MK.laying = false; var top := PackedVector2Array()
	for p in P: top.append(p + (c - p).normalized() * 6.0)
	for i in n: var a := top[i]; var b := top[(i + 1) % n]; var u := Hill.at(a.x, a.y) - 1.6; var v := Hill.at(b.x, b.y) - 1.6; m.quad(Vector3(b.x, v, b.y), Vector3(a.x, u, a.y), Vector3(a.x, -3, a.y), Vector3(b.x, -3, b.y), Color("cdbf9f")); m.tri(Vector3(a.x, u, a.y), Vector3(b.x, v, b.y), Vector3(c.x, TOP - 1.6, c.y), Color("7d9a62"))
	for q in [[-45, 687, 60, 7], [45, 687, 60, 7], [-45, 760, 60, 6], [45, 780, 60, 7]]: var h := Hill.at(q[0], q[1]); m.box(Vector3(q[0], h + q[3] * .5 - 1.0, q[1]), Vector3(q[2], q[3] - 1.5, 5), Color("a9796a"), Vector2(1, .1))
	m.cyl(Vector3(0, 3, 944), Vector3(0, 26, 944), 2.6, 1.8, 8, Color("e8e4da")); MK.laying = L
	var mi := MeshInstance3D.new(); mi.mesh = m.commit(Mats.toon(0.0)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_begin = 420.0; T.add_child(mi)
static func _tower(t: MK, p: Vector3, r0: float, r1: float, h: float, col: Color, n := 20) -> void: t.cyl(p, p + Vector3(0, h, 0), r0, r1, n, col)
static func _castle(T: Town) -> void: ## a low, rounded Tudor gun fort looking out over the harbour
	var o := Vector3(124, 0, 655); MK.rise = Hill.at(o.x, o.z); Hill.pad(Rect2(104, 634, 40, 42), MK.rise); var e := T.c(o); var f: MK = e.f; f.xf = Transform3D.IDENTITY; var N := 26
	var ring := func(c: Vector3, r: float, h: float, a0: float, a1: float) -> void:
		for i in N:
			var a := lerpf(a0, a1, float(i) / N); var b := lerpf(a0, a1, float(i + 1) / N); var p := c + Vector3(sin(a), 0, cos(a)) * r; var q := c + Vector3(sin(b), 0, cos(b)) * r; var L := p.distance_to(q); f.noline = L; var up := Vector3(0, h, 0)
			f.kind = 7.4; f.quad(p, q, q + up, p + up, Color(STONE[i % 2]), [Vector2(i * L, 0), Vector2((i + 1) * L, 0), Vector2((i + 1) * L, h), Vector2(i * L, h)])
			if i % 2 == 0: # battlements
				var u1 := up + Vector3(0, .9, 0); f.quad(p + up, q + up, q + u1, p + u1, Color(STONE[2]), [Vector2(0, 0), Vector2(L, 0), Vector2(L, .9), Vector2(0, .9)]); f.quad(q + up - (q - c).normalized() * .5, p + up - (p - c).normalized() * .5, p + u1 - (p - c).normalized() * .5, q + u1 - (q - c).normalized() * .5, Color(STONE[2]), [Vector2(0, 0), Vector2(L, 0), Vector2(L, .9), Vector2(0, .9)])
				f.quad(p + u1, q + u1, q + u1 - (q - c).normalized() * .5, p + u1 - (p - c).normalized() * .5, Color(STONE[2]).lightened(.1))
	ring.call(o, 13.0, 4.6, 0.0, TAU); ring.call(o + Vector3(0, 0, 0), 6.5, 8.6, 0.0, TAU); var t: MK = e.t; t.xf = Transform3D.IDENTITY; t.kind = 0
	t.cyl(o + Vector3(0, 4.3, 0), o + Vector3(0, 4.45, 0), 12.9, 12.9, 26, Color("b9ad92")); t.cyl(o + Vector3(0, 8.3, 0), o + Vector3(0, 8.45, 0), 6.4, 6.4, 26, Color("b9ad92"))
	for i in 7: var a := PI + (i - 3) * .36; var g := o + Vector3(sin(a), 0, cos(a)) * 13.02; t.xf = Transform3D(Basis(Vector3.UP, a), g + Vector3(0, 2.5, 0)); t.box(Vector3.ZERO, Vector3(1.0, .8, .12), Color("23262e")); t.xf = Transform3D(Basis(Vector3.UP, a), o + Vector3(sin(a) * 11.2, 4.95, cos(a) * 11.2)); t.box(Vector3.ZERO, Vector3(.5, .5, 1.4), Color("6d5a45")); t.cyl(Vector3(0, .3, -.7), Vector3(0, .42, 1.9), .20, .14, 9, Color("2b2f36"))
	t.xf = Transform3D.IDENTITY; t.box(o + Vector3(-13.0, 1.5, 0), Vector3(.3, 3.0, 2.2), Color("4a3a2c")); t.cyl(o + Vector3(0, 8.4, 0), o + Vector3(0, 15, 0), .07, .05, 6, Color("e9e6da")); t.box(o + Vector3(1.1, 14.2, 0), Vector3(2.1, 1.3, .04), Color("f4f1ea")); t.box(o + Vector3(1.1, 14.2, 0), Vector3(2.12, .3, .05), Color("c43b3b")); t.box(o + Vector3(1.1, 14.2, 0), Vector3(.3, 1.32, .05), Color("c43b3b"))
	var cy := CollisionShape3D.new(); var cs := CylinderShape3D.new(); cs.radius = 13.1; cs.height = 9.0; cy.shape = cs; cy.position = o + Vector3(0, 4.5 + MK.rise, 0); T.sbody.add_child(cy); MK.rise = NAN
	T.places["castle"] = {name = "Portland Castle", pos = o + Vector3(-15, 0, 0), out = Vector3.LEFT, kind = "sight"}; T.gquad(97.2, 653.8, 111.0, 656.2, .01, 9, "cfc1a4"); T.bit("bench", Vector3(107, 0, 650), Vector3.LEFT, .4)
static func _prison(T: Town) -> void:
	var r := Rect2(104, 746, 52, 82); var h := Hill.at(104, 780); Hill.pad(r.grow(4), h); T.gquad(r.position.x, r.position.y, r.end.x, r.end.y, .01, 4, "8c8984")
	T.plot("big", Vector3(103.6, 0, 787), Vector3.LEFT, 15, {d = 9, h = 7.6, style = 1, side = 8, col = "a08e78", name = "HMP Verne Point", place = "prison", scol = "15151f", ink = "f4f1ea", street = "Castle Road", sy = 5.6, sz = .9})
	MK.rise = h; var e := T.c(Vector3(130, 0, 787)); var f: MK = e.f; f.xf = Transform3D.IDENTITY; var t: MK = e.t; t.xf = Transform3D.IDENTITY
	for w in [[r.position, Vector2(104, 779)], [Vector2(104, 795), Vector2(104, 828)], [Vector2(104, 828), r.end], [r.end, Vector2(156, 746)], [Vector2(156, 746), r.position]]: # the wall, both faces, with wire along the top
		var a := Vector3(w[0].x, 0, w[0].y); var b := Vector3(w[1].x, 0, w[1].y); var d := (b - a).normalized(); var L := a.distance_to(b); var s := Vector3(d.z, 0, -d.x) * .3; var up := Vector3(0, 6.2, 0); f.noline = L; f.kind = 7.35; var uv := [Vector2(0, 0), Vector2(L, 0), Vector2(L, 6.2), Vector2(0, 6.2)]; var c := Color("c2b69b")
		f.quad(a + s, b + s, b + s + up, a + s + up, c, uv); f.quad(b - s, a - s, a - s + up, b - s + up, c, uv); t.kind = 0; t.cyl(a + up + Vector3(0, .2, 0), b + up + Vector3(0, .2, 0), .42, .42, 8, Color("ded4be")); T.col_box((a + b) * .5 + Vector3(0, 3.5, 0), Vector3(.7, 7.0, L), atan2(d.x, d.z))
	for i in 3: # the wings
		var m := Transform3D(Basis(Vector3.UP, PI * .5), Vector3(120, 0, 757 + i * 27.0)); f.xf = m; T.kx = m; T.shell(f, 11, 30, 10.0, 0.0, 1, 1, Color("a4553e"), .2 + i * .2); t.xf = m; t.kind = 0; t.box(Vector3(0, 10.1, 15), Vector3(11.5, .3, 30.5), Color("5d6470")); t.box(Vector3(0, 10.9, 15), Vector3(2.4, 1.4, 5), Color("7d8494")); f.xf = Transform3D.IDENTITY; t.xf = Transform3D.IDENTITY
		T.col_box(Vector3(135, 5, 757 + i * 27.0), Vector3(30, 10, 11))
	for q in [Vector3(108, 0, 750), Vector3(152, 0, 824)]: t.box(q + Vector3(0, 4.5, 0), Vector3(1.0, 9, 1.0), Color("8d929f")); t.box(q + Vector3(0, 9.8, 0), Vector3(2.8, 2.2, 2.8), Color("cfd6e4")); t.box(q + Vector3(0, 10.1, 0), Vector3(2.86, .9, 2.86), Color("2a3a4c")); t.box(q + Vector3(0, 11.1, 0), Vector3(3.3, .25, 3.3), Color("5d6470"))
	MK.rise = NAN
static func _quarry(T: Town) -> void: ## where the stone for half of London was cut
	var rc: Rect2 = T.lots[Vector2i(0, 11)]; var q := Rect2(rc.position.x + 2, rc.position.y + 24, rc.size.x - 4, rc.size.y - 26); T.gquad(q.position.x, q.position.y, q.end.x, q.end.y, .02, 8, "d9ceb4"); var h := Hill.at(q.get_center().x, q.get_center().y); MK.rise = h
	var cx := q.get_center(); var e := T.c(Vector3(cx.x, 0, cx.y)); var t: MK = e.t; var R := T.rng; t.kind = 0
	for i in 26:
		var p := Vector3(R.randf_range(q.position.x + 4, q.end.x - 4), 0, R.randf_range(q.position.y + 4, q.end.y - 4)); if absf(p.x - cx.x) < 5.0 or p.distance_to(Vector3(cx.x + 17, 0, cx.y)) < 9.0: continue
		var ry := R.randf_range(-.2, .2) + (PI * .5 if i % 3 == 0 else 0.0); var y := 0.0
		for k in 1 + R.randi() % 3: var s := Vector3(R.randf_range(2.0, 3.0), R.randf_range(.9, 1.3), R.randf_range(1.2, 1.7)); t.xf = Transform3D(Basis(Vector3.UP, ry + R.randf_range(-.06, .06)), p + Vector3(0, y + s.y * .5, 0)); t.box(Vector3.ZERO, s, Color(STONE[R.randi() % 5])); t.box(Vector3(s.x * .5 + .005, 0, 0), Vector3(.01, .06, s.z * .9), Color("9c8e74")); y += s.y + .06
		T.col_box(p + Vector3(0, y * .5, 0), Vector3(2.9, y, 1.7), ry); T.shade(Transform3D.IDENTITY, p + Vector3(0, .05, 0), 4.0, 3.0, .8, true)
	t.xf = Transform3D.IDENTITY; var b := Vector3(cx.x + 17, 0, cx.y); var y0 := Color("e0a52c") # the derrick
	t.box(b + Vector3(0, .3, 0), Vector3(3.4, .6, 3.4), Color("9aa3ad")); for s: float in [-1.0, 1.0]: for w: float in [-1.0, 1.0]: t.cyl(b + Vector3(s * .55, .5, w * .55), b + Vector3(s * .2, 11, w * .2), .10, .07, 6, y0)
	for i in 8: var yy := 1.2 + i * 1.25; var u := lerpf(.52, .22, i / 8.0); t.cyl(b + Vector3(-u, yy, -u), b + Vector3(u, yy + 1.1, -u), .04, .04, 4, y0); t.cyl(b + Vector3(u, yy, u), b + Vector3(-u, yy + 1.1, u), .04, .04, 4, y0)
	t.cyl(b + Vector3(0, 2.2, 0), b + Vector3(-13, 9.4, 3), .16, .10, 6, y0); t.cyl(b + Vector3(0, 11, 0), b + Vector3(-13, 9.4, 3), .03, .03, 4, Color("23262e")); t.cyl(b + Vector3(-13, 9.4, 3), b + Vector3(-13, 2.6, 3), .03, .03, 4, Color("23262e")); t.box(b + Vector3(-13, 1.9, 3), Vector3(2.4, 1.2, 1.4), Color(STONE[2])); T.col_box(b + Vector3(0, 3, 0), Vector3(2.4, 6, 2.4))
	MK.rise = NAN; T.places["quarry"] = {name = "Tout Quarry", pos = Vector3(cx.x, 0, q.position.y + 6), out = Vector3.FORWARD, kind = "sight"}
	for s in [[Vector3(q.position.x, 0, q.position.y), Vector3(q.position.x, 0, q.end.y)], [Vector3(q.position.x, 0, q.end.y), Vector3(q.end.x, 0, q.end.y)], [Vector3(q.end.x, 0, q.end.y), Vector3(q.end.x, 0, q.position.y + 14)]]: T.backs.run(s[0], s[1], "b:ironrail", 1.2)
static func _bill(T: Town) -> void: ## the big lighthouse
	var p := Vector3(0, 0, 944); MK.rise = Hill.at(p.x, p.z); var t: MK = T.c(p).t; t.xf = Transform3D.IDENTITY; t.kind = 0; var w := Color("f4f1ea"); var red := Color("d8433f")
	var L := [[0.0, 3.9], [2.2, 3.5], [9.5, 3.0], [15.5, 2.6], [22.5, 2.25]]; for i in 4: t.cyl(p + Vector3(0, L[i][0], 0), p + Vector3(0, L[i + 1][0], 0), L[i][1], L[i + 1][1], 24, red if i == 2 else w)
	for i in 5: t.xf = Transform3D(Basis(Vector3.UP, i * .9), p + Vector3(0, 4.0 + i * 3.7, 0)); t.box(Vector3(0, 0, -lerpf(3.42, 2.42, i / 5.0)), Vector3(.7, 1.2, .3), Color("2a3a4c")); t.xf = Transform3D.IDENTITY
	t.cyl(p + Vector3(0, 22.5, 0), p + Vector3(0, 22.8, 0), 3.0, 3.0, 24, w); for i in 16: var a := i * TAU / 16; var b := a + TAU / 16; var q := p + Vector3(sin(a) * 2.9, 0, cos(a) * 2.9); t.cyl(q + Vector3(0, 22.8, 0), q + Vector3(0, 23.8, 0), .035, .035, 4, w); t.cyl(q + Vector3(0, 23.8, 0), p + Vector3(sin(b) * 2.9, 23.8, cos(b) * 2.9), .035, .035, 4, w)
	t.cyl(p + Vector3(0, 22.8, 0), p + Vector3(0, 23.6, 0), 1.9, 1.9, 16, w); t.kind = 5; t.cyl(p + Vector3(0, 23.6, 0), p + Vector3(0, 26.0, 0), 1.35, 1.35, 14, Color("ffe08a")); t.kind = 0; for i in 8: var a := i * TAU / 8; t.cyl(p + Vector3(sin(a) * 1.85, 23.6, cos(a) * 1.85), p + Vector3(sin(a) * 1.85, 26.0, cos(a) * 1.85), .05, .05, 4, Color("2a3560"))
	t.cyl(p + Vector3(0, 26.0, 0), p + Vector3(0, 27.8, 0), 2.1, .15, 16, red); t.cyl(p + Vector3(0, 27.8, 0), p + Vector3(0, 29.0, 0), .05, .03, 5, Color("2b2f36"))
	t.box(p + Vector3(0, 1.3, -3.85), Vector3(1.4, 2.6, .5), Color("f4f1ea")); t.box(p + Vector3(0, 1.1, -4.12), Vector3(1.0, 2.1, .08), Color("2a3560")); T.shade(Transform3D.IDENTITY, p + Vector3(0, .03, 0), 10, 10, .9, true)
	var cy := CollisionShape3D.new(); var cs := CylinderShape3D.new(); cs.radius = 3.95; cs.height = 12.0; cy.shape = cs; cy.position = p + Vector3(0, 6 + MK.rise, 0); T.sbody.add_child(cy); MK.rise = NAN
	var b := {id = T.buildings.size(), kind = "lighthouse", addr = "The Bill Lighthouse", price = 890000, pos = p, door = p + Vector3(0, 0, -5), out = Vector3.FORWARD, w = 7.8, d = 7.8, h = 29.0, tier = 6, name = "The Bill Lighthouse", place = "", dodgy = false}; T.buildings.append(b); T.places["bill"] = {name = b.name, pos = b.door, out = b.out, kind = "sight", b = b.id}
	T.plot("cott", Vector3(-15, 0, 938), Vector3.FORWARD, 8, {street = "Portland Bill"}); T.plot("cott", Vector3(15, 0, 938), Vector3.FORWARD, 8, {street = "Portland Bill"})
	for i in 5: var x := -20.0 + i * 10.0; if absf(x) > 6: T.bit("bench", Vector3(x, 0, 951.5 - absf(x) * .22), Vector3.BACK, .5)
static func _park(T: Town) -> void: ## Seaspray Holiday Park: static vans that can be bought or rented, a clubhouse with a stage, and a field across the road for tents and tourers
	var B := T.backs; var ln := 865.5 # the lane down the middle
	T.gquad(7.2, ln - 2.1, 68, ln + 2.1, .014, 9, "cfc1a4"); T.gquad(64, 851, 68, ln - 2.1, .015, 9, "cfc1a4"); T.gquad(8.0, 868.0, 24.5, 885.0, .016, 4, "b9b4ac")
	T.plot("big", Vector3(9.4, 0, 877.0), Vector3.LEFT, 14, {d = 13, h = 4.4, style = 5, side = 5, col = "e9e3d2", roof = "gable", rh = 1.9, rs = 9, rc = "6d7780", name = "Seaspray Club", place = "clubhouse", scol = "2f6fa8", ink = "fff4dc", street = "Portland Bill", sy = 3.7, sz = .8})
	var hw := Town.HW + .62; T._shelter(Vector3(30.0, 0, 835.0 + hw), Vector3.FORWARD) # the bus from town: on the cross road, because it cannot turn round at the lighthouse
	board(T, Vector3(8.3, 0, 861.2), Vector3.LEFT, "SEASPRAY", "2f6fa8", "fff4dc"); board(T, Vector3(-8.3, 0, 861.2), Vector3.RIGHT, "TENTS & TOURERS", "4f7a4a", "fff4dc")
	var n := 0
	for r in 2:
		for i in (8 if r == 0 else 5):
			var c := Vector3(15.0 + i * 6.9, 0, 856.6) if r == 0 else Vector3(31.0 + i * 6.6, 0, 874.6); if r == 1 and i == 4: c.z -= 1.2
			var out := Vector3.RIGHT if i % 2 == 0 or r == 0 else Vector3.RIGHT; var nm: String = ["static_a", "static_b", "static_c", "static_b"][(i + r) % 4]; n += 1; B.big("b:" + nm, c, out); B.solid(c, Vector3(10.2, 2.9, 3.4), out); B.soft(c, 4.4, 11.2)
			if nm != "static_b": var dk := c + out * 2.5 + Vector3(0, 0, 2.9); B.solid(dk, Vector3(4.5, .54, 1.5), out)
			var dr := c + out * (3.55 if nm != "static_b" else 2.9) + Vector3(0, 0, .6 if nm != "static_b" else .9); var pr := int(9200 + 410 * ((i * 7 + r * 5) % 11) + (1400 if r == 1 else 0))
			T.buildings.append({id = T.buildings.size(), kind = "static", addr = "%d Seaspray Holiday Park" % n, price = pr, pos = c, door = dr, out = out, w = 10.2, d = 3.4, h = 3.2, tier = 1, name = "", place = "", dodgy = false})
			T.gquad(c.x + 1.75, c.z - 5.0 if r == 0 else ln + 2.1, c.x + 3.05, ln - 2.1 if r == 0 else c.z + 4.0, .017, 2, "b9b4ac")
			if i % 3 == 1: B.put(["b:picnic", "b:bbq", "b:washing_b"][(i / 3 + r) % 3], c + Vector3(3.4, 0, -4.0), Vector3.LEFT)
	for i in 4: B.put("b:picnic", Vector3(26.4, 0, 870.4 + i * 3.7), Vector3.LEFT); B.solid(Vector3(26.4, 0, 870.4 + i * 3.7), Vector3(1.7, .8, 1.5))
	for i in 7: B.put("b:bed_long", Vector3(8.9, 0, 851.6 + i * 1.45), Vector3.LEFT)
	for i in 6: B.put("b:pots", Vector3(25.2 + i * 6.8, 0, 869.0), Vector3.FORWARD)
	B.put("b:noticeboard", Vector3(8.6, 0, 868.6), Vector3.LEFT); B.put("b:swing_g", Vector3(70.2, 0, 873.0), Vector3.LEFT); B.put("b:slide_g", Vector3(66.6, 0, 879.4), Vector3.LEFT); B.run(Vector3(8.0, 0, 849.4), Vector3(71.5, 0, 849.4), "b:picket", 1.0)
	B.spots.append([Vector3(25.0, 0, 868.8), Vector3.LEFT, "phone"]); B.spots.append([Vector3(44.6, 0, 868.2), Vector3.RIGHT, "talk"]); B.spots.append([Vector3(45.8, 0, 868.2), Vector3.LEFT, "talk"])
	# across the road
	T.gquad(-50, 860.4, -7.2, 863.4, .014, 9, "cfc1a4")
	for i in 5: var p := Vector3(-15.0 - i * 8.6, 0, 853.6); if i % 2 == 0: B.put("b:caravan", p, Vector3.BACK, Vector3.ONE, .12 * sin(i * 3.0)); B.solid(p, Vector3(4.2, 2.4, 2.2), Vector3.BACK, .12 * sin(i * 3.0)); B.soft(p, 5, 3.4)
	for i in 2: B.parks.append([Vector3(-23.6 - i * 17.2, 0, 854.0), Vector3(.1, 0, 1).normalized(), "camper", ["7fb4d8", "d9772f"][i]])
	for i in 5:
		var p := Vector3(-14.0 - i * 8.0, 0, 869.4 - (i % 2) * 1.6); if p.x < -50: continue
		var mi := MeshInstance3D.new(); mi.mesh = Camp.mesh(); mi.transform = Hill.lift(Transform3D(Basis(Vector3.UP, PI + .2 * sin(i * 2.0)), p)); mi.visibility_range_end = 90.0; T.add_child(mi); B.solid(p, Vector3(1.9, 1.1, 2.6))
	B.put("b:bbq", Vector3(-18.2, 0, 866.4), Vector3.BACK); B.put("b:picnic", Vector3(-26.4, 0, 866.2)); T.places["touring"] = {name = "Seaspray touring field", pos = Vector3(-8.4, 0, 862.0), out = Vector3.RIGHT, kind = "sight"}
