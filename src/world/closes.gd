class_name Closes
## What stops the old town being a grid: closes tucked inside the blocks, streets shut off in the middle with a green, and mini-roundabouts.
## All in paper coordinates; the bend carries it out into the real town with everything else.
const HOME := { # block -> which street it opens off, where along it, what stands round it
	Vector2i(3, 0): {n = "Fuchsia Close", side = "n", u = .44, kind = "cott"},
	Vector2i(2, 0): {n = "Lobster Pot Close", side = "s", u = .52, kind = "terr"},
	Vector2i(0, 2): {n = "Tern Close", side = "n", u = .56, kind = "cott"},
	Vector2i(0, 4): {n = "Kittiwake Court", side = "s", u = .46, kind = "terr"},
	Vector2i(1, 4): {n = "Old Rope Walk", side = "n", u = .5, kind = "cott"},
}
const GATE := 9.0 # how wide the way in is, between the houses
const LANE := 2.5; const BULB := 7.0
const STOP := [["h", 1, 3], ["h", 4, 0], ["v", 4, 1], ["h", 2, 4]] # streets nobody can drive through: way they run, row, column
const HALF := 12.0
const MINI := [Vector2i(0, 2), Vector2i(2, 4), Vector2i(3, 2), Vector2i(1, 0)]
static var mouths: Array[Rect2] = []; static var greens: Array[Rect2] = []; static var at := {}; static var lanes := []

static func open() -> void:
	mouths.clear(); greens.clear(); at.clear(); lanes.clear()
	for k in HOME:
		var h: Dictionary = HOME[k]; var a := Town.XS[k.x] + Town.HW + Town.PW as float; var L: float = Town.XS[k.x + 1] - Town.HW - Town.PW - a; var terr: bool = k == Vector2i(1, 4); var W := 5.4 if terr else 11.0; var gap := 0.0 if terr else 4.0; var up: bool = h.side == "n"
		var A := Vector3(a, 0, Town.ZS[k.y] + Town.HW + Town.PW if up else Town.ZS[k.y + 1] - Town.HW - Town.PW); var le := Town.lean(A, Vector3.RIGHT, Vector3(0, 0, -1 if up else 1), L, 0.0, L, W * .5, 10.7 if terr else 14.2); var m := int((L + gap) / (W + gap)); var L1 := L - le.x - le.y
		if gap > 0.0: gap = minf(gap, (L1 - m * W) / (m - 1))
		var x: float = a + split(W, gap, le.x, L1, h.u, m).gate; var n: bool = h.side == "n"
		var z: float = Town.ZS[k.y] + Town.HW if n else Town.ZS[k.y + 1] - Town.HW; at[k] = Vector3(x, 0, z); mouths.append(Rect2(x - 3.7, z - (1.1 if n else 4.5), 7.4, 5.6))
	for s in STOP:
		var a: float = Town.XS[s[2]] if s[0] == "h" else Town.ZS[s[1]]; var b: float
		if s[0] == "h": b = Town.XS[s[2] + 1] if s[2] < 4 else Town.esp(Town.ZS[s[1]]) - 4.0
		else: b = Town.ZS[s[1] + 1]
		var m := (a + b) * .5; greens.append(Rect2(m - HALF, Town.ZS[s[1]] - Town.HW, HALF * 2, Town.HW * 2) if s[0] == "h" else Rect2(Town.XS[s[2]] - Town.HW, m - HALF, Town.HW * 2, HALF * 2))
static func shut(way: String, r: int, k: int) -> bool: return [way, r, k] in STOP
static func green(x: float, z: float) -> bool:
	for g in greens: if g.has_point(Vector2(x, z)): return true
	return false
static func mouth(p: Vector3, by := 0.0) -> bool:
	for m in mouths: if m.grow(by).has_point(Vector2(p.x, p.z)): return true
	return false
## A row of houses with a way through it: as many as there would have been, stood a little closer together
static func split(W: float, gap: float, L0: float, L: float, u: float, n: int) -> Dictionary:
	if gap == 0.0: W = (L - GATE) / n
	var gp := 0.0 if gap == 0.0 else minf(gap, (L - GATE - n * W) / maxf(1.0, n - 2)); var g := clampi(roundi((u * L - GATE * .5 + gp) / (W + gp)), 1, n - 1); var o := []
	for i in n: o.append(L0 + (W + gp) * i + W * .5 if i < g else L0 + L - (W + gp) * (n - 1 - i) - W * .5)
	return {W = W, at = o, gate = (o[g - 1] + o[g]) * .5}
static func way_in(T: Town, rc: Rect2, side: String) -> float: ## how far along this front the way in is wanted, or -1
	var k = T.lots.find_key(rc); return HOME[k].u if k != null and HOME.has(k) and HOME[k].side == side else -1.0
static func name_at(p: Vector3) -> String:
	for l in lanes: if l.r.has_point(Vector2(p.x, p.z)): return l.n
	return ""

static func fill(T: Town, pts: PackedVector2Array, y: float, style: float, col: Color) -> void:
	var c := Vector2.ZERO; for p in pts: c += p / pts.size()
	var m: MK = T.c(Vector3(c.x, 0, c.y)).g; m.kind = style; m.noline = 1; var ix := Geometry2D.triangulate_polygon(pts)
	for i in range(0, ix.size(), 3): var a := pts[ix[i]]; var b := pts[ix[i + 1]]; var d := pts[ix[i + 2]]; m.tri_out(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(d.x, y, d.y), Vector3.UP, col)
	m.noline = 0
static func keyhole(p: Vector2, q: Vector2, hw: float, R: float) -> PackedVector2Array: ## a lane from p to a turning circle at q
	var d := (q - p).normalized(); var s := d.orthogonal(); var o := PackedVector2Array([p - s * hw, p + s * hw]); var L := p.distance_to(q); for i in range(1, 7): o.append((p + s * hw).lerp(p + s * hw + d * (L - R - 2.0), i / 7.0))
	var a0 := asin(minf(.99, hw / R)); var f := R * cos(a0); o.append(q - d * (f + 1.6) + s * hw); o.append(q - d * (f + .3) + s * (hw + .5))
	for i in range(1, 24): var a := PI + a0 + .16 + (TAU - 2 * a0 - .32) * i / 24.0; o.append(q + d.rotated(-(a - TAU)) * R if false else q + (d * cos(a) - s * sin(a)) * R)
	o.append(q - d * (f + .3) - s * (hw + .5)); o.append(q - d * (f + 1.6) - s * hw); for i in range(1, 7): o.append((p - s * hw + d * (L - R - 2.0)).lerp(p - s * hw, i / 7.0))
	return o

## The close itself: lane, turning circle, houses round it
static func lay(B: Backs, bk: Vector2i, R: Rect2) -> void:
	var T := B.T; var h: Dictionary = HOME[bk]; var e: Vector3 = at[bk]; var o := Vector3(0, 0, -1) if h.side == "n" else Vector3(0, 0, 1); var s := Vector3(1, 0, 0); var mid := R.get_center()
	var deep: float = {cott = 7.0, terr = 11.0}[h.kind]; var W: float = {cott = 6.0, terr = 5.6}[h.kind]; var off := BULB + 2.0
	var x := clampf(e.x, R.position.x + off + deep, maxf(R.position.x + off + deep, R.end.x - off - deep)); if R.size.x < (off + deep) * 2: x = mid.x
	var c := Vector3(x, 0, (R.end.y - off - deep) if o.z < 0 else (R.position.y + off + deep)); var A := Vector2(e.x, e.z); var C := Vector2(c.x, c.z); var el := elbow_(e, o); var elbow := Vector2(el.x, el.z)
	# ground: grass, then a path all round, then the tarmac
	B.ground(R, .020, 0, "659a4f")
	var road := func(w: float, r: float, y: float, st: float, col: String) -> void:
		fill(T, PackedVector2Array([A + Vector2(-w, 0), A + Vector2(w, 0), elbow + Vector2(w, 0), elbow + Vector2(-w, 0)]), y, st, Color(col)); fill(T, keyhole(elbow, C, w, r), y + .001, st, Color(col))
	road.call(LANE + 1.5, BULB + 1.6, .030, 20, "c4baab"); road.call(LANE + .16, BULB + .16, .038, 14, "bdb6aa"); road.call(LANE, BULB, .046, 4, "7f7d79")
	var g: MK = T.c(e).g; g.kind = 4; g.noline = 1; var ed := e + o * .02; T.quad_to(g, ed - s * LANE + Vector3(0, .046, 0), ed + s * LANE + Vector3(0, .046, 0), ed + o * .8 + s * LANE + Vector3(0, -.112, 0), ed + o * .8 - s * LANE + Vector3(0, -.112, 0), Color("7f7d79"), [], Vector3.UP) # down to the road
	g.kind = 9; for i in 6: var q := e - o * .5 + s * (-LANE + LANE * 2 * (i + .5) / 6.0); T.quad_to(g, q - s * .24 + Vector3(0, .056, -.09), q + s * .24 + Vector3(0, .056, -.09), q + s * .24 + Vector3(0, .056, .09), q - s * .24 + Vector3(0, .056, .09), Color("e8ebee"), [], Vector3.UP)
	g.noline = 0
	B.shut.append(Rect2(minf(e.x, el.x) - LANE - 1.5, minf(e.z, c.z), absf(e.x - el.x) + LANE * 2 + 3, absf(e.z - c.z)))
	# houses on three sides
	var rows := [[c - s * off, s, 3], [c + s * off, -s, 3], [c - o * off, o, 3]]; var dod: bool = bk.x < 2 and bk.y < 2; var n0 := T.buildings.size()
	for q in rows:
		var out: Vector3 = q[1]; var d := Vector3(out.z, 0, -out.x); var room := deep
		for i in int(q[2]):
			var p: Vector3 = q[0] + d * (i - (q[2] - 1) * .5) * W; var foot := p - out * (room * .5); var hx := absf(d.x) * W * .5 + absf(out.x) * room * .5; var hz := absf(d.z) * W * .5 + absf(out.z) * room * .5; var fr := Rect2(foot.x - hx, foot.z - hz, hx * 2, hz * 2)
			if not R.grow(1.3).encloses(fr.grow(-.2)): continue
			T.plot(h.kind, p, out, W - .02, {street = h.n, dodgy = dod})
	for b in T.buildings.slice(n0): B.occ.append(B._foot(b))
	B.occ.append(Rect2(c.x - off, c.z - off, off * 2, off * 2))
	# somebody lives here
	for k: float in [-1.0, 1.0]: var p := c + s * k * (BULB - 1.3) + o * 1.5; B.parks.append([p, Vector3(0, 0, 1)])
	T._lamp(c - o * (BULB + .75) + s * 2.6, o); T._lamp(el.lerp(c - (c - el).normalized() * BULB, .5) + s * (LANE + 1.0), Vector3.LEFT)
	var tp := c - o * (BULB + .9) - s * 3.4; if not T.doorway(tp, .6): B.put("s:tub", tp)
	B.put("b:football", c + s * 2.0); B.spots.append([c - o * (BULB - .6) - s * 1.2, o, "talk"]); B.spots.append([c - o * (BULB - 1.7) - s * 1.2, -o, "talk"])
	sign_dead(T, e - o * 1.2 + s * (LANE + 1.1), o, h.n)
	lanes.append({n = h.n, r = Rect2(minf(e.x - 4.5, c.x - off - 1.0), minf(e.z - o.z * 3.0, c.z - off - 1), maxf(e.x + 4.5, c.x + off + 1) - minf(e.x - 4.5, c.x - off - 1.0), absf(e.z - o.z * 3.0 - c.z) + off + 1).grow(.01), l = [e + o * Town.HW, elbow_(e, o), c]})
static func elbow_(e: Vector3, o: Vector3) -> Vector3: ## square to the kerb like the houses either side, wherever that is on the flat plan
	var q := Bend.un(Bend.frame(e, o) * (e - o * 17.0)); return Vector3(q.x, 0, q.z)

static func sign_dead(T: Town, p: Vector3, face: Vector3, _nm := "") -> void: ## the blue plate with the red bar: no through road
	var m: MK = T.c(p).t; m.kind = 0; var u := face.cross(Vector3.UP).normalized(); m.cyl(p, p + Vector3(0, 2.62, 0), .034, .034, 7, Color("7d858f")); var h := p + Vector3(0, 2.24, 0)
	var q := func(x0: float, y0: float, x1: float, y1: float, z: float, col: String) -> void: m.quad(h + u * x0 + face * z + Vector3(0, y0, 0), h + u * x1 + face * z + Vector3(0, y0, 0), h + u * x1 + face * z + Vector3(0, y1, 0), h + u * x0 + face * z + Vector3(0, y1, 0), Color(col), [], face)
	q.call(-.25, -.30, .25, .30, .040, "e8ebee"); q.call(-.23, -.28, .23, .28, .044, "1f5fae"); q.call(-.045, -.25, .045, .12, .048, "f4f5f6"); q.call(-.15, .10, .15, .21, .050, "c8242c"); m.quad(h - u * .25 - face * -.036 + Vector3(0, .30, 0), h + u * .25 + face * .036 + Vector3(0, .30, 0), h + u * .25 + face * .036 + Vector3(0, -.30, 0), h - u * .25 + face * .036 + Vector3(0, -.30, 0), Color("8a9199"), [], -face)
	T.col_box(p + Vector3(0, 1.3, 0), Vector3(.1, 2.6, .1))

## A street with a green where the middle used to be
static func stops_(T: Town) -> void:
	for i in greens.size():
		var g := greens[i]; var h: bool = STOP[i][0] == "h"; var c := Vector3(g.get_center().x, 0, g.get_center().y); var a := Vector3.RIGHT if h else Vector3.BACK; var s := Vector3(a.z, 0, -a.x) # along the street, across it
		T.pave(PackedVector2Array([g.position, Vector2(g.end.x, g.position.y), g.end, Vector2(g.position.x, g.end.y)]), Town.SLAB)
		for k: float in [-1.0, 1.0]:
			var q := c + s * k * 2.75; var x := HALF - 2.2; T.gquad(q.x - absf(a.x) * x - absf(s.x) * 1.35, q.z - absf(a.z) * x - absf(s.z) * 1.35, q.x + absf(a.x) * x + absf(s.x) * 1.35, q.z + absf(a.z) * x + absf(s.z) * 1.35, .020, 0, "64994e")
			for t: float in [-7.0, 0.0, 7.0]:
				if t == 0.0: T.bit("bench", q - s * k * 1.0, -s * k, .8, .9) if (i + int(k)) % 2 == 0 else T._tree(T.c(q).t, q, 1.0)
				else: T._tree(T.c(q + a * t).t, q + a * t, T.r2.randf_range(.8, 1.2)); T.col_box(q + a * t + Vector3(0, 1, 0), Vector3(.4, 2, .4))
			for n in 5: T.bit("bollard", c + a * k * (HALF - .7) + s * (n - 2) * 1.72, a * k, .13, 1.0)
			sign_dead(T, c + a * k * (HALF + 26.0) + s * k * (Town.HW + .6), a * k)

static func minis(T: Town) -> void: ## painted, slightly domed, and argued about
	for k in MINI:
		var p := Vector3(Town.XS[k.x], -.118, Town.ZS[k.y]); var m: MK = T.c(p).g; m.kind = 23; m.noline = 1; var N := 24
		for i in N:
			var a := TAU * i / N; var b := TAU * (i + 1) / N; var A := Vector3(cos(a), 0, sin(a)); var Q := Vector3(cos(b), 0, sin(b)); var w := Color("eceef0")
			m.tri_out(p + A * .9 + Vector3(0, .055, 0), p + Q * .9 + Vector3(0, .055, 0), p + Vector3(0, .065, 0), Vector3.UP, w); T.quad_to(m, p + A * 1.35 + Vector3(0, .008, 0), p + Q * 1.35 + Vector3(0, .008, 0), p + Q * .9 + Vector3(0, .055, 0), p + A * .9 + Vector3(0, .055, 0), w, [], Vector3.UP)
		for j in 3: # arrows, the way everybody goes round: clockwise from above
			for i in 5: var a := TAU * j / 3.0 + i * .22; var b := a + .23; T.quad_to(m, p + Vector3(cos(a) * 1.85, .008, sin(a) * 1.85), p + Vector3(cos(b) * 1.85, .008, sin(b) * 1.85), p + Vector3(cos(b) * 2.07, .008, sin(b) * 2.07), p + Vector3(cos(a) * 2.07, .008, sin(a) * 2.07), Color("eceef0"), [], Vector3.UP)
			var z := TAU * j / 3.0 + 1.12; var t := z + .34; m.tri_out(p + Vector3(cos(z) * 1.62, .008, sin(z) * 1.62), p + Vector3(cos(z) * 2.30, .008, sin(z) * 2.30), p + Vector3(cos(t) * 1.96, .008, sin(t) * 1.96), Vector3.UP, Color("eceef0"))
		m.noline = 0
## Into the street map, for people on foot and for the map on the wall
static func link(T: Town) -> void:
	for l in lanes:
		var pts := []; for p in l.l: pts.append(Hill.lift(Transform3D(Basis(), p)).origin)
		var near := 0; for i in T.nodes.size(): if T.nodes[i].distance_squared_to(pts[0]) < T.nodes[near].distance_squared_to(pts[0]): near = i
		var last := near
		for p in pts: T.nodes.append(p); T.adj.append([last]); T.tadj.append([]); T.adj[last].append(T.nodes.size() - 1); last = T.nodes.size() - 1
