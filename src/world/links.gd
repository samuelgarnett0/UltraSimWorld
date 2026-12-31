class_name Links
extends RefCounted
## Wyke Down: six holes along the top of the town, running downhill to the sea. Where everything is, how it's painted, and what the ball's sitting on.
const AREA := Rect2(-282, -606, 488, 98) # outside the bend, so the game can be played in real metres
## tee, then the way to the green. w: half the fairway. g: green [x, z, half across, half deep]. tilt: which way the green runs. sand and pond the same shape as g
const H := [
	{nm = "Kettle's On", par = 4, way = [[158, -523], [60, -518], [-34, -528]], w = 9.5, g = [-48, -529, 10, 8], tilt = [.10, .05], sand = [[-30, -520, 5, 3.4], [-40, -540, 5, 3], [62, -532, 6, 3]], pond = []},
	{nm = "The Vicar", par = 3, way = [[-84, -526], [-170, -530]], w = 7, g = [-186, -530, 9, 8], tilt = [.02, -.13], sand = [[-172, -522, 4, 3], [-174, -539, 5, 3.4], [-197, -522, 3.6, 3]], pond = []},
	{nm = "Damp Patch", par = 3, way = [[-228, -518], [-224, -578]], w = 7, g = [-223, -587, 9, 7], tilt = [-.09, .08], sand = [[-236, -582, 3.4, 4]], pond = [-226, -556, 15, 10], ns = true},
	{nm = "Long Walk Off", par = 5, way = [[-196, -588], [-100, -593], [-30, -582], [34, -588]], w = 10, g = [52, -588, 10, 8], tilt = [.12, 0], sand = [[-96, -582, 6, 3], [-22, -594, 6, 3.4], [36, -580, 4.6, 3], [40, -597, 4.6, 3]], pond = []},
	{nm = "Seagull", par = 3, way = [[82, -590], [166, -587]], w = 7, g = [180, -586, 9, 9], tilt = [.13, .06], sand = [[166, -577, 4, 3], [168, -597, 4.6, 3.2], [191, -594, 3, 4]], pond = []},
	{nm = "Last Orders", par = 4, way = [[12, -560], [104, -558], [176, -544]], w = 9.5, g = [190, -539, 9, 8], tilt = [-.06, .12], sand = [[176, -532, 4.6, 3], [112, -551, 5, 3]], pond = [148, -566, 13, 6]}]
const TREES := [[120, -534, 1.8], [96, -536, 2.1], [20, -538, 1.9], [4, -516, 1.6], [84, -512, 1.7], [-70, -514, 2.0], [-66, -544, 2.2], [-106, -542, 1.9], [-128, -516, 1.7], [-140, -544, 2.1], [-206, -516, 1.8], [-208, -546, 2.2], [-246, -530, 2.0], [-250, -560, 1.8], [-206, -568, 1.7], [-252, -594, 2.0], [-160, -604, 2.2], [-150, -576, 1.9], [-120, -575, 1.6], [-64, -572, 2.0], [-62, -604, 2.1], [0, -602, 1.9], [8, -572, 1.8], [72, -604, 2.0], [66, -576, 1.7], [112, -602, 1.9], [126, -576, 1.6], [150, -604, 2.1], [86, -548, 1.8], [36, -547, 2.1], [142, -536, 1.6], [-20, -554, 2.2], [-46, -558, 1.7]]
static func has(p: Vector3, e: Array, k := 0.0) -> bool: ## inside one of the ovals
	return not e.is_empty() and pow((p.x - e[0]) / (float(e[2]) + k), 2.0) + pow((p.z - e[1]) / (float(e[3]) + k), 2.0) < 1.0
static func mid(h: Dictionary, s: float) -> float: ## the middle of the fairway, that far along it
	var W: Array = h.way; var a := 1 if h.get("ns", false) else 0; var up: bool = W[-1][a] > W[0][a]
	for i in W.size() - 1:
		var p: Array = W[i]; var q: Array = W[i + 1]; if (s <= q[a]) == up or i == W.size() - 2: return lerpf(p[1 - a], q[1 - a], smoothstep(0.0, 1.0, clampf((s - p[a]) / float(q[a] - p[a]), 0.0, 1.0)))
	return W[0][1 - a]
static func wide(h: Dictionary, s: float) -> float: ## how wide it is there. It starts a way off the tee and closes up at both ends
	var W: Array = h.way; var a := 1 if h.get("ns", false) else 0; var u: float = (s - W[0][a]) / float(W[-1][a] - W[0][a]); var l: float = absf(W[-1][a] - W[0][a]); var st := 26.0 / l
	if u < st or u > 1.0: return 0.0
	return float(h.w) * minf(1.0, sqrt(clampf((u - st) * l / 9.0, 0, 1))) * (1.0 + .16 * sin(s * .11 + float(h.w)))
static func lie(p: Vector3, n: int) -> String: ## what's under it
	if not AREA.has_point(Vector2(p.x, p.z)): return "out"
	for q: Dictionary in H:
		if has(p, q.pond): return "water"
	for q: Dictionary in H:
		for s: Array in q.sand: if has(p, s): return "sand"
	var h: Dictionary = H[n]
	for q: Dictionary in H: if has(p, q.g): return "green"
	if has(p, h.g, 2.2): return "fringe"
	for q: Dictionary in H:
		if Vector2(p.x - q.way[0][0], p.z - q.way[0][1]).length() < 2.6: return "tee"
		var ns: bool = q.get("ns", false); var s := p.z if ns else p.x; if absf((p.x if ns else p.z) - mid(q, s)) < wide(q, s): return "fairway"
	return "rough"
static func pin(n: int, k := 0) -> Vector3: ## where they've cut the hole today
	var g: Array = H[n].g; var o: Array = [[.30, .25], [-.35, .30], [.10, -.45], [-.25, -.25], [.45, -.10]][(k + n * 2) % 5]; var p := Vector3(g[0] + g[2] * o[0], 0, g[1] + g[3] * o[1]); p.y = up(p); return p
static func up(p: Vector3) -> float: return Town.height(p.x, p.z) + .03
static func tee(n: int) -> Vector3: var q: Array = H[n].way[0]; var p := Vector3(q[0], 0, q[1]); p.y = up(p); return p
# ------------------------------------------------------------ putting it there
static func _oval(T: Town, e: Array, y: float, style: int, c0: String, c1: String, k := 0.0, n := 14) -> void:
	var rx: float = e[2] + k; var rz: float = e[3] + k
	for i in n: # slices, closer together at the ends where it turns fastest
		var z0 := -rz * cos(PI * i / n); var z1 := -rz * cos(PI * (i + 1) / n); var x0 := rx * sin(PI * i / n); var x1 := rx * sin(PI * (i + 1) / n); _slab(T, Vector3(e[0] - x0, y, e[1] + z0), Vector3(e[0] + x0, y, e[1] + z0), Vector3(e[0] + x1, y, e[1] + z1), Vector3(e[0] - x1, y, e[1] + z1), style, c0 if i % 2 else c1)
static func _slab(T: Town, a: Vector3, b: Vector3, c: Vector3, d: Vector3, style: int, col: String) -> void: ## a piece of ground with whatever corners it likes
	var g: MK = T.c((a + c) * .5).g; g.kind = style; g.noline = 1; if (b - a).cross(d - a).y > 0.0: g.quad(a, b, c, d, Color(col), [], Vector3.UP)
	else: g.quad(d, c, b, a, Color(col), [], Vector3.UP)
static func lay(T: Town) -> void:
	var B: Backs = T.backs; T.gquad(AREA.position.x - 60, AREA.position.y - 60, AREA.end.x + 40, AREA.end.y + 6, .004, 0, "629647")
	for n in H.size():
		var h: Dictionary = H[n]; var a := 1 if h.get("ns", false) else 0; var W: Array = h.way; var s0: float = minf(W[0][a], W[-1][a]); var s1: float = maxf(W[0][a], W[-1][a]); var st := 2.0
		for i in int((s1 - s0) / st): # mown up and down, in slices so it can bend
			var s := s0 + i * st; var e := s + st; var c := mid(h, s); var c2 := mid(h, e); var hw := wide(h, s); var h2 := wide(h, e); if hw + h2 < .1: continue
			for j in 4:
				var u := -1.0 + j * .5; var col: String = "85b85c" if j % 2 else "77ab52"; var P := [Vector3(s, .016, c + hw * u), Vector3(e, .016, c2 + h2 * u), Vector3(e, .016, c2 + h2 * (u + .5)), Vector3(s, .016, c + hw * (u + .5))]
				if a: P = P.map(func(q): return Vector3(q.z, q.y, q.x))
				_slab(T, P[0], P[1], P[2], P[3], 0, col)
		_oval(T, h.g, .020, 0, "7fb458", "7fb458", 2.2, 18); _oval(T, h.g, .026, 0, "98cc66", "8ec25e", 0.0, 18)
		for q: Array in h.sand: _oval(T, q, .022, 0, "56803c", "56803c", .45, 12); _oval(T, q, .030, 3, "ecd9a8", "ecd9a8", 0.0, 12)
		if not h.pond.is_empty():
			var e: Array = h.pond; _oval(T, e, .022, 3, "a89a6a", "a89a6a", .8, 16); var m := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 1.0; cy.bottom_radius = 1.0; cy.height = .02; cy.radial_segments = 40; m.mesh = cy; m.scale = Vector3(e[2], 1, e[3]); m.position = Vector3(e[0], Hill.at(e[0], e[1]) + .06, e[1]); m.material_override = Mats.named("sea"); m.visibility_range_end = 320.0; T.add_child(m)
			for i in 12: var an := i * .53 + sin(i * 3.1) * .2; var p := Vector3(e[0] + cos(an) * (e[2] + .3), 0, e[1] + sin(an) * (e[3] + .3)); var t: MK = T.c(p).t; for j in 4: var o := Vector3(sin(j * 2.1 + i) * .22, 0, cos(j * 1.7 + i) * .22); t.cyl(p + o, p + o * 1.5 + Vector3(0, .7 + .12 * j, 0), .018, .008, 4, Color("6f8f45")); t.cyl(p + o * 1.45 + Vector3(0, .62 + .12 * j, 0), p + o * 1.55 + Vector3(0, .80 + .12 * j, 0), .034, .034, 6, Color("6b4a30"))
		var te := tee(n); te.y = 0; T.gquad(te.x - 2.4, te.z - 2.0, te.x + 2.4, te.z + 2.0, .024, 0, "8fc460"); var t2: MK = T.c(te).t; var f := Vector3(W[1][0] - W[0][0], 0, W[1][1] - W[0][1]).normalized(); var r := f.cross(Vector3.UP)
		for s: float in [-1.0, 1.0]: var p := te + r * s * 1.7 + f * .8; t2.box(p + Vector3(0, .08, 0), Vector3(.16, .16, .16), Color("d9482f"))
		t2.box(te - f * 1.6 - r * 3.4 + Vector3(0, .55, 0), Vector3(.10, 1.1, .10), Color("6b4a30")); t2.box(te - f * 1.6 - r * 3.4 + Vector3(0, 1.15, 0), Vector3(.7, .42, .08), Color("2f5f45")); t2.box(te - f * 1.6 - r * 3.4 + Vector3(0, 1.15, 0), Vector3(.56, .06, .10), Color("f2efe2"))
	for q: Array in TREES: var p := Vector3(q[0], 0, q[1]); T._tree(T.c(p).t, p, q[2])
	for i in 122: var x := -280.0 + i * 4.0; var p := Vector3(x + 2.0, 0, AREA.end.y + 1.6); var t: MK = T.c(p).t; t.box(p + Vector3(0, .62 + .05 * sin(i * 1.9), 0), Vector3(4.02, 1.25 + .1 * sin(i * 1.9), .9 + .1 * sin(i * 2.7)), Color("3f7a44") if i % 3 else Color("4a8548"))
	# the clubhouse, the end of the road and the bit with the flagpole
	T.gquad(176.0, -358.6, 200.0, -350.4, .020, 4, "8f8b85"); T.gquad(180.0, -361.4, 196.0, -358.6, .022, 2, "b9b4ac")
	T.plot("big", Vector3(188.0, 0, -366.0), Vector3.BACK, 15, {d = 9.0, h = 4.1, style = 5, side = 5, col = "f1ede2", roof = "gable", rh = 2.2, rs = 9, rc = "4f6a58", name = "Wyke Down Golf Club", place = "links", scol = "24503c", ink = "f6e6a8", street = "Down Road", sy = 3.66, sz = .60})
	var fp := Vector3(199.0, 0, -361.0); var ft: MK = T.c(fp).t; ft.cyl(fp, fp + Vector3(0, 6.4, 0), .05, .035, 8, Color("f2efe2")); ft.box(fp + Vector3(.62, 5.9, 0), Vector3(1.2, .72, .03), Color("24503c")); ft.box(fp + Vector3(.62, 5.9, 0), Vector3(1.2, .16, .04), Color("f6e6a8")); T.col_box(fp + Vector3(0, 1, 0), Vector3(.2, 2, .2))
	for i in 3: B.parks.append([Vector3(181.0 + i * 4.8, 0, -354.4), Vector3(0, 0, 1)])
	for q in [[Vector3(178.6, 0, -360.2), Vector3.RIGHT, "talk"], [Vector3(179.8, 0, -360.0), Vector3.LEFT, "talk"], [Vector3(196.4, 0, -359.8), Vector3.LEFT, "phone"]]: B.spots.append(q)
