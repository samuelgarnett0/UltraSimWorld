class_name Land extends Node3D
## The county beyond the town: hills, fields, rivers, country roads and the motorway. Shaped by tools/land/bake.py and drawn a square at a time, only round wherever the player is.
const EDGE := -600.0 # north of this line it is all the county's
const SQ := 100.0; const NEAR := 330.0; const DROP := 430.0; const FARSQ := 400.0
const PAL := ["6aa04e", "76a854", "609648", "82ac5c", "dec466", "e8d63c", "926c4e", "cab47c", "4c7a40", "96825a", "6ea850", "ecdaa8", "e8e6dc", "709c4c", "b8b184"]
static var on := false; static var raw := PackedByteArray(); static var X0 := 0.0; static var Z0 := 0.0; static var S := 5.0; static var NX := 0; static var NZ := 0
static var roads := []; static var rounds := []; static var rivers := []; static var hedges := []; static var places := []; static var coast := []; static var aprons := []; static var cross := []; static var halts := []; static var line := {}
static var _seg := {} # 20 m square -> [road, segment]
static var _hed := {}; static var _riv := {}; static var _rd := {}; static var _ap := {} # 100 m square -> what is in it
static var _lin := PackedColorArray()

static func open() -> void:
	if on: return
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/land/land.json")); X0 = d.x0; Z0 = d.z0; S = d.s; NX = int(d.nx); NZ = int(d.nz)
	raw = FileAccess.get_file_as_bytes("res://assets/land/land.bin").decompress(NX * NZ * 3, FileAccess.COMPRESSION_DEFLATE)
	for q in PAL: _lin.append(Color(q))
	rounds = d.rounds; places = d.places; coast = d.coast; aprons = d.aprons
	for r in d.roads:
		var p := PackedVector3Array(); for i in range(0, r.p.size(), 3): p.append(Vector3(r.p[i], r.p[i + 1], r.p[i + 2]))
		var o := {n = r.n, k = r.k, hw = float(r.hw), way = int(r.way), open = int(r.open), end = int(r.end), ring = int(r.ring), a = Vector2(r.a[0], r.a[1]), b = Vector2(r.b[0], r.b[1]), p = p, deck = {}, hide = {}, s = PackedVector3Array(), L = PackedFloat32Array([0.0])}
		for i in r.deck: o.deck[int(i)] = true
		for i in r.hide: o.hide[int(i)] = true
		for i in p.size(): # across the road at each point, to the right of the way it runs
			var t := p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]
			if o.ring and (i == 0 or i == p.size() - 1): t = p[1] - p[p.size() - 2]
			t.y = 0; t = t.normalized(); o.s.append(Vector3(-t.z, 0, t.x)); if i > 0: o.L.append(o.L[i - 1] + p[i].distance_to(p[i - 1]))
		roads.append(o)
	for ri in roads.size():
		var o: Dictionary = roads[ri]; var p: PackedVector3Array = o.p; var g: float = o.hw + 5.5
		for i in p.size() - 1:
			var m := (p[i] + p[i + 1]) * .5; _rd.get_or_add(Vector2i(floori(m.x / SQ), floori(m.z / SQ)), []).append(Vector2i(ri, i))
			for a in range(floori((minf(p[i].x, p[i + 1].x) - g) / 20.0), floori((maxf(p[i].x, p[i + 1].x) + g) / 20.0) + 1): for b in range(floori((minf(p[i].z, p[i + 1].z) - g) / 20.0), floori((maxf(p[i].z, p[i + 1].z) + g) / 20.0) + 1): _seg.get_or_add(Vector2i(a, b), []).append(Vector2i(ri, i))
	var t0 := Time.get_ticks_msec(); _stops(); _meet(); _flare(); if OS.has_environment("TIMES"): print("LOG meet ", Time.get_ticks_msec() - t0)
	for r in d.rivers:
		var p := PackedVector3Array(); for i in range(0, r.p.size(), 3): p.append(Vector3(r.p[i], r.p[i + 1], r.p[i + 2]))
		rivers.append({n = r.n, w = float(r.w), p = p}); for i in p.size() - 1: _riv.get_or_add(Vector2i(floori(p[i].x / SQ), floori(p[i].z / SQ)), []).append(Vector2i(rivers.size() - 1, i))
	for h in d.hedges: for i in range(0, h.size() - 2, 2): var a := Vector2(h[i], h[i + 1]); _hed.get_or_add(Vector2i(floori(a.x / SQ), floori(a.y / SQ)), []).append([a, Vector2(h[i + 2], h[i + 3])])
	for a in aprons: _ap.get_or_add(Vector2i(floori(a[0] / SQ), floori(a[2] / SQ)), []).append(a)
	cross = d.cross
	for o in roads: if o.k == "t": line = o
	for q in d.stations: # [name, first piece, last piece, middle of it along the line, half its length, whether the line ends there]
		var c := 0; for i in line.p.size(): if absf(line.p[i].x - q[1]) < absf(line.p[c].x - q[1]): c = i
		var m: float = line.L[c]; var i0 := 0; var i1 := 0
		for i in line.p.size() - 1:
			if line.L[i] < m - q[2]: i0 = i
			elif line.L[i] < m + q[2]: i1 = i
		halts.append({nm = q[0], i0 = i0 + 1, i1 = i1, s = m, hl = float(q[2]), end = i1 > line.p.size() - 30, p = line.p[c]})
	on = true

static func mine(x: float, z: float) -> bool: return z < EDGE and absf(x) < 1e5 and z > -1e5 and on and not (z > -607.0 and x > -283.0 and x < 208.0) # the end of the golf course sticks out over the line
static func _g(i: int, j: int) -> float: return raw.decode_u16((clampi(j, 0, NZ - 1) * NX + clampi(i, 0, NX - 1)) * 2) * .01 - 20.0
static func pal(x: float, z: float) -> int: return raw[NX * NZ * 2 + clampi(roundi((z - Z0) / S), 0, NZ - 1) * NX + clampi(roundi((x - X0) / S), 0, NX - 1)]
static func soil(x: float, z: float) -> float: ## the ground itself, under any road
	var u := (x - X0) / S; var v := (z - Z0) / S; var i := floori(u); var j := floori(v); u -= i; v -= j; var b := _g(i + 1, j); var c := _g(i, j + 1)
	if u + v <= 1.0: var a := _g(i, j); return a + (b - a) * u + (c - a) * v
	var d := _g(i + 1, j + 1); return d + (c - d) * (1.0 - u) + (b - d) * (1.0 - v)
static func _stops() -> void: # a street that meets nothing is a dead end, and has to look like one
	for me in roads.size():
		var o: Dictionary = roads[me]
		if o.k != "s" or o.end: continue
		var v: Vector3 = o.p[-1]
		if not over(v.x, v.z, me, 6.0) and not rounds.any(func(c): return Vector2(c.x - v.x, c.z - v.z).length() < c.r + 12.0): o.end = 1
## Every way in and out of a roundabout opens out like a trumpet
static var flares := []; const FL := 11.0; const FI := 3.2; const FW := 4.2
static func _flare() -> void:
	flares.clear()
	for o in roads:
		if o.ring or o.k in ["t", "p", "w", "d"]: continue
		for e in 2:
			var N: int = o.p.size(); var E: Vector3 = o.p[N - 1 if e else 0]
			for c in rounds:
				var out := Vector2(E.x - c.x, E.z - c.z); if out.length() > c.r + c.hw + 7.0: continue
				var k := 0; var edge: float = c.r + c.hw; var P := E; var Q := E # the first point of it outside the ring, and one further on
				while k < N - 3:
					P = o.p[N - 1 - k if e else k]
					if Vector2(P.x - c.x, P.z - c.z).length() > edge: break
					k += 1
				Q = o.p[clampi(N - 3 - k if e else k + 2, 0, N - 1)]; var u := Vector2(Q.x - P.x, Q.z - P.z).normalized(); var over_: float = Vector2(P.x - c.x, P.z - c.z).length() - edge; var M := Vector2(P.x, P.z) - u * over_ # where its middle meets the ring
				flares.append({c = M, u = u, hw = float(o.hw), y0 = float(c.y), y1 = Q.y, y = P.y, d = maxf(1.0, Vector2(Q.x, Q.z).distance_to(M)), in_ = 1 if o.way == 0 else (2 if e else 0)})
static func _half(f: Dictionary, s: float) -> float: return f.hw + FW * pow(1.0 - clampf(s / FL, 0.0, 1.0), 2.0)
static func _fy(f: Dictionary, s: float) -> float: return lerpf(f.y0, f.y1, clampf(s / f.d, 0.0, 1.0))
static func flare(x: float, z: float) -> float: ## the height of the trumpet here, or not a number
	for f in flares:
		var q := Vector2(x, z) - (f.c as Vector2); if q.length_squared() > 260.0: continue
		var s := q.dot(f.u); if s > -FI and s < FL and absf(q.cross(f.u)) < _half(f, s): return _fy(f, s)
	return NAN
## Paint round a roundabout: the line between the lanes, the edge of the island, and arrows for which way it goes
static func _round(g: MK, o: Dictionary, O: Vector3) -> void:
	var c: Dictionary = rounds.filter(func(q): return q.n == o.n)[0]; var R := float(c.r); var W := Color("eef0f2"); var at := func(a: float, r: float) -> Vector3: var x: float = c.x + sin(a) * r; var z: float = c.z - cos(a) * r; return Vector3(x, height(x, z) + .03, z) - O
	var arc := func(r: float, w: float, on_: float, off: float) -> void:
		var n := maxi(6, roundi(TAU * r / (on_ + off))); var st := TAU / n; var ln := st * on_ / (on_ + off); var sub := maxi(1, ceili(on_ / 1.2))
		for i in n: for q in sub: var a0: float = i * st + ln * q / sub; var a1: float = i * st + ln * (q + 1) / sub; g.kind = 9; g.quad(at.call(a0, r - w), at.call(a1, r - w), at.call(a1, r + w), at.call(a0, r + w), W, [], Vector3.UP)
	arc.call(R + .1, .07, 2.0, 2.4); arc.call(R - float(c.hw) + .42, .06, 3.0, .01)
	for i in 3:
		var a := TAU * (i + .32) / 3.0; var r := R - float(c.hw) * .42; var k := 1.0 / r; g.kind = 9; for q in 2: g.quad(at.call(a + q * k, r - .08), at.call(a + (q + 1) * k, r - .08), at.call(a + (q + 1) * k, r + .08), at.call(a + q * k, r + .08), W, [], Vector3.UP)
		g.quad(at.call(a + 2.0 * k, r - .36), at.call(a + 3.1 * k, r - .01), at.call(a + 3.1 * k, r + .01), at.call(a + 2.0 * k, r + .36), W, [], Vector3.UP)
static func _mouth(g: MK, f: Dictionary, O: Vector3) -> void:
	var c := Vector3(f.c.x, 0, f.c.y) - O; var u := Vector3(f.u.x, 0, f.u.y); var r := Vector3(-u.z, 0, u.x); var tar := Color(Town.TAR); var N := 10
	for i in N: # the two wings, and the join across the end
		var s0 := lerpf(-FI, FL, float(i) / N); var s1 := lerpf(-FI, FL, float(i + 1) / N); var a := c + u * s0 + Vector3(0, _fy(f, s0) + .004, 0); var b := c + u * s1 + Vector3(0, _fy(f, s1) + .004, 0); var h0 := _half(f, s0); var h1 := _half(f, s1); g.kind = 4; g.noline = 1; var i0: float = f.hw - .35
		if s1 < 6.4: g.quad(a + r * h0, b + r * h1, b - r * h1, a - r * h0, tar, [], Vector3.UP); continue
		g.quad(a - r * i0, b - r * i0, b - r * h1, a - r * h0, tar, [], Vector3.UP); g.quad(a + r * h0, b + r * h1, b + r * i0, a + r * i0, tar, [], Vector3.UP)
	if f.in_ == 0: return
	# give way: two broken lines across the side that is coming in, which is the left as you drive towards the ring
	var lo: float = .25 if f.in_ == 1 else -f.hw + .5; var x := lo
	while x + .6 < f.hw + 1.6:
		for row: float in [.35, .85]:
			var a := c + u * row + r * x; a.y = maxf(_fy(f, row), height(a.x + O.x, a.z + O.z) - O.y) + .03; var b := a + r * .6; g.kind = 9; g.quad(b, b + u * .22, a + u * .22, a, Color("eef0f2"), [], Vector3.UP)
		x += .92
## Is there a road for cars here, other than this one?
static func over(x: float, z: float, me := -1, by := .1) -> bool:
	for e: Vector2i in _seg.get(Vector2i(floori(x / 20.0), floori(z / 20.0)), []):
		var o: Dictionary = roads[e.x]; if e.x == me or o.k in ["t", "p", "w", "d"]: continue
		var a: Vector3 = o.p[e.y]; var b: Vector3 = o.p[e.y + 1]; var A := Vector2(a.x, a.z); var D := Vector2(b.x - a.x, b.z - a.z); var q := Vector2(x, z); if q.distance_to(A + D * clampf((q - A).dot(D) / D.length_squared(), 0.0, 1.0)) < o.hw + by: return true
	return false
static func paved(x: float, z: float, me: int) -> bool: ## on the pavement of some street
	for e: Vector2i in _seg.get(Vector2i(floori(x / 20.0), floori(z / 20.0)), []):
		var o: Dictionary = roads[e.x]; if e.x == me or o.k != "s": continue
		var a: Vector3 = o.p[e.y]; var b: Vector3 = o.p[e.y + 1]; var A := Vector2(a.x, a.z); var D := Vector2(b.x - a.x, b.z - a.z); var q := Vector2(x, z); if q.distance_to(A + D * clampf((q - A).dot(D) / D.length_squared(), 0.0, 1.0)) < o.hw + 2.45: return true
	return false
## How high the kerb stands: it drops to nothing where a street opens on to a roundabout
static func kerb(x: float, z: float) -> float:
	var k := .13; for c in rounds: if absf(c.x - x) < c.r + 14.0 and absf(c.z - z) < c.r + 14.0: k = minf(k, .13 * smoothstep(c.r + c.hw + 1.0, c.r + c.hw + 8.0, Vector2(c.x - x, c.z - z).length()))
	return k
## Where one road runs into another, it comes in at that road's height and only then climbs or drops to its own: no steps at any junction
static func _meet() -> void:
	for me in roads.size():
		var o: Dictionary = roads[me]
		if o.ring or o.k in ["m", "t", "p", "w", "d"]: continue
		var p: PackedVector3Array = o.p; var N := p.size()
		var off := PackedFloat32Array(); var on_ := PackedByteArray(); off.resize(N); on_.resize(N); var some := false
		for i in N: var y := _under(p[i], me); if not is_nan(y): off[i] = y - p[i].y; on_[i] = 1; some = true
		if not some: continue
		for i in N:
			if on_[i]: p[i].y += off[i]; continue
			var sum := 0.0; var wt := 0.0
			for w: int in [-1, 1]:
				var far := 0.0; var k := i
				while far < 24.0 and k + w >= 0 and k + w < N:
					far += o.L[maxi(k, k + w)] - o.L[mini(k, k + w)]; k += w; if on_[k]: var s := 1.0 - smoothstep(0.0, 24.0, far); sum += off[k] * s * s; wt += s; break
			if wt > 0.0: p[i].y += sum / wt
		o.p = p
static func _under(v: Vector3, me: int) -> float: # the height of the road this one gives way to here, or not a number
	var b := _rank(roads[me]); var top := -1.0; var bd := 99.0; var y := NAN; var q := Vector2(v.x, v.z)
	for e: Vector2i in _seg.get(Vector2i(floori(v.x / 20.0), floori(v.z / 20.0)), []):
		var o: Dictionary = roads[e.x]; if e.x == me or o.k in ["t", "p", "w", "d"]: continue
		var a := _rank(o); if a < b or a < top: continue
		var n: int = o.p.size(); if a == b and not (e.y > 1 and e.y < n - 3) and e.x > me: continue # of two the same, the one that carries on
		var A := Vector2(o.p[e.y].x, o.p[e.y].z); var D := Vector2(o.p[e.y + 1].x, o.p[e.y + 1].z) - A; var k := clampf((q - A).dot(D) / D.length_squared(), 0.0, 1.0); var d := q.distance_to(A + D * k); if d > o.hw + 5.2: continue
		if a > top or d < bd: top = a; bd = d; y = lerpf(o.p[e.y].y, o.p[e.y + 1].y, k)
	return y
## The nearest road that reaches this spot: [how far past its edge (minus is on it), height of its surface there, which road, segment], or nothing
static func road(x: float, z: float, by := 0.0) -> Array:
	var l: Array = _seg.get(Vector2i(floori(x / 20.0), floori(z / 20.0)), []); var best := []; var bd := by + .0001; var q := Vector2(x, z)
	for e: Vector2i in l:
		var o: Dictionary = roads[e.x]; var a: Vector3 = o.p[e.y]; var b: Vector3 = o.p[e.y + 1]; var A := Vector2(a.x, a.z); var D := Vector2(b.x - a.x, b.z - a.z); var t := clampf((q - A).dot(D) / D.length_squared(), 0.0, 1.0); var d: float = q.distance_to(A + D * t) - o.hw
		if d <= 0.0 and bd <= 0.0 and best[2] != e.x: # on two at once: the bigger road carries on, and the other gives way to it
			var r0 := _rank(roads[best[2]]); var r1 := _rank(o); if r1 < r0: continue
			if r1 > r0: bd = d; best = [d, lerpf(a.y, b.y, t), e.x, e.y]; continue
		if d < bd: bd = d; best = [d, lerpf(a.y, b.y, t), e.x, e.y]
	return best
static func _rank(o: Dictionary) -> float: return 9.0 if o.ring else (0.0 if o.k in ["t", "p", "w", "d"] else float(o.hw) + (.01 if o.k == "a" else 0.0))
const PLAT := .90 # a platform stands this far above the rails
static func plat(x: float, z: float) -> float: ## the top of the platform here, or a long way down if there is none
	for h in halts:
		if absf(x - h.p.x) > h.hl + 16.0 or absf(z - h.p.z) > 30.0: continue
		var b := -1; var bd := 1e9; for i in range(maxi(0, h.i0 - 6), mini(line.p.size(), h.i1 + 8)): var d := Vector2(line.p[i].x - x, line.p[i].z - z).length_squared(); if d < bd: bd = d; b = i
		var q := Vector3(x, 0, z) - (line.p[b] as Vector3); var s: Vector3 = line.s[b]; var ac := absf(q.x * s.x + q.z * s.z); var al: float = line.L[b] + q.x * s.z - q.z * s.x; if ac > 12.6: continue
		var y: float = line.p[b].y + PLAT; if ac > 8.3: return lerpf(y, soil(x, z) + .03, (ac - 8.3) / 4.3) if b >= h.i0 and b <= h.i1 else -99.0
		var e: float = line.L[-1]
		if h.end and al > e: return y if al < e + 9.0 else -99.0
		if ac < 3.3: continue
		var over := maxf(line.L[h.i0] - al, al - (e + 9.0 if h.end else line.L[h.i1 + 1])); if over <= 0.0: return y
		if over < 7.0: return lerpf(y, line.p[b].y - .1, over / 7.0)
	return -99.0
static func crossing(i: int) -> bool: ## whether a road goes over the line at this piece of it
	for c in cross: if absf(line.L[i] + .8 - line.L[int(c[5])]) < c[4] + 1.0: return true
	return false
static func on_road(x: float, z: float) -> bool: return not road(x, z).is_empty() or not is_nan(flare(x, z))
## The top of whatever yard or garden is here, or a long way down
static func pad(x: float, z: float, bins: Dictionary) -> float:
	var l: PackedFloat32Array = bins.get(Vector2i(floori(x / 10.0), floori(z / 10.0)), _NONE); var y := -99.0
	for i in range(0, l.size(), 9):
		var ax := l[i]; var az := l[i + 2]; var bx := l[i + 3] - ax; var bz := l[i + 5] - az; var cx := l[i + 6] - ax; var cz := l[i + 8] - az; var px := x - ax; var pz := z - az; var d := bx * cz - cx * bz; if absf(d) < 1e-6: continue
		var u := (px * cz - cx * pz) / d; var v := (bx * pz - px * bz) / d; if u >= -.0005 and v >= -.0005 and u + v <= 1.001: y = maxf(y, l[i + 1] + (l[i + 4] - l[i + 1]) * u + (l[i + 7] - l[i + 1]) * v)
	return y
static var _NONE := PackedFloat32Array()
static func height(x: float, z: float) -> float:
	var h := _lay(x, z); return h if bare else maxf(h, pad(x, z, _packed().get("pads", {})))
static func _lay(x: float, z: float) -> float:
	var pf := plat(x, z); if pf > -90.0: return pf
	var r := road(x, z, 3.7); if r.is_empty() or r[0] > 0.0: var fy := flare(x, z); if not is_nan(fy): return fy
	if not r.is_empty() and roads[r[2]].k == "t" and not crossing(r[3]): return r[1] - .14 if r[0] <= 0.0 else lerpf(r[1] - .14, soil(x, z), clampf(r[0], 0.0, 1.0))
	if r.is_empty():
		var g := soil(x, z)
		for c in rounds: if absf(c.x - x) < c.r and absf(c.z - z) < c.r: var d := Vector2(c.x - x, c.z - z).length(); if d < c.r - c.hw: return c.y + .16 + .9 * smoothstep(c.r - c.hw, 0.0, d)
		return g
	if r[0] <= 0.0: return r[1]
	var o: Dictionary = roads[r[2]]
	if o.ring: var c: Dictionary = rounds.filter(func(q): return q.n == o.n)[0]; var d := Vector2(c.x - x, c.z - z).length(); if d < c.r: return c.y + .16 + .9 * smoothstep(c.r - c.hw, 0.0, d)
	if o.k in ["w", "d"]: return r[1] if r[0] <= 3.0 else soil(x, z)
	if o.k == "s": var kb := kerb(x, z); return r[1] + kb if r[0] < 2.7 or o.deck.has(r[3]) and r[0] < 3.1 else maxf(soil(x, z), r[1] + (lerpf(.13, -.2, (r[0] - 2.7) / .5) if r[0] < 3.2 else lerpf(-.2, -1.9, (r[0] - 3.2) / .4)))
	if o.deck.has(r[3]): return r[1] + .1 if r[0] < .52 else soil(x, z)
	return maxf(soil(x, z), r[1] - .18 * r[0] / 1.1 if r[0] < 1.1 else lerpf(r[1] - .18, r[1] - 1.9, (r[0] - 1.1) / .8)) # the bank, just as it is drawn
## For slopes and wheels: the lie of it without the kerbs
static func level(x: float, z: float) -> float: var r := road(x, z, 3.0); return (soil(x, z) if r.is_empty() else float(r[1])) + .12
static func name_at(p: Vector3) -> String:
	var bd := 1e9; var best := ""
	for a in 5: for b in 5: for e: Vector2i in _seg.get(Vector2i(floori(p.x / 20.0) + a - 2, floori(p.z / 20.0) + b - 2), []): var d: float = roads[e.x].p[e.y].distance_squared_to(p); if d < bd: bd = d; best = roads[e.x].n
	if best != "": return best
	for q in places: if pow((p.x - q.x) / q.rx, 2) + pow((p.z - q.z) / q.rz, 2) < 1.2: return q.n
	return "open country"

# ------------------------------------------------------------------ what stands in it
static var bare := false # while tools/land/raise.gd is building the houses, there are none to load
static var _pack := {}; static var _base := 0
static func shops(T: Town) -> void: # the shops go up with the town's own
	for q in JSON.parse_string(FileAccess.get_file_as_string("res://assets/land/lots.json")): T.shopfront(q.id, Vector3(q.x, 0, q.z), Vector3(q.ox, 0, q.oz), 1.0, q.st, {})
static func _packed() -> Dictionary:
	if _pack.is_empty(): var f := FileAccess.open("res://assets/land/homes.bin", FileAccess.READ); _pack = f.get_var(); _base = f.get_position()
	return _pack
func _homes(T: Town) -> void: # everybody else is on the books from the start, whether or not their street has been drawn
	var d := _packed(); var off: int = T.buildings.size() - int(d.n0); if off != 0: push_warning("the county was built for %d buildings in town and there are %d: run tools/land/raise.tscn again" % [d.n0, T.buildings.size()])
	for b: Dictionary in d.homes: var q := b.duplicate(); q.id = int(b.id) + off; T.buildings.append(q)
	for i in range(T.buildings.size() - d.homes.size(), T.buildings.size()): var b: Dictionary = T.buildings[i]; if b.has("back"): b.back = b.back.duplicate(); _rears.get_or_add(Vector2i(floori(b.back.sill.x / 100.0), floori(b.back.sill.z / 100.0)), []).append(b)
	T._near.clear(); T.lamps.append_array(d.lamps)
	for q in d.get("fuels", []):
		T.pumps.append_array(q.pumps); T.chargers.append_array(q.ev); var n := T.places.keys().filter(func(k): return str(k).begins_with("fuel")).size(); TownMap.KIND["fuel%d" % n] = "car"; T.places["fuel%d" % n] = {name = q.nm, pos = q.at, out = q.out, kind = "fuel", b = -1}; T.shops.append({k = "forecourt", n = n, uid = "forecourt#%d" % n, name = q.nm + " shop", pos = q.door, out = q.out, b = -1})
	for s in d.signs: var l := Label3D.new(); l.text = s[0]; l.font = UI.F_TITLE; l.font_size = 64; l.outline_size = 0; l.modulate = s[3]; l.pixel_size = s[2]; l.transform = s[1]; l.double_sided = false; l.visibility_range_end = 130.0; l.alpha_cut = Label3D.ALPHA_CUT_DISCARD; l.shaded = false; T.signs.add_child(l)
	for i in halts.size(): var h: Dictionary = halts[i]; var s: Vector3 = line.s[h.i0 + 8] * (1.0 if i == 0 else -1.0); var b: Vector3 = h.p + s * 30.0; b.y = height(b.x, b.z); TownMap.KIND["halt%d" % i] = "bus"; T.places["halt%d" % i] = {name = h.nm + (" station" if i == 0 else ""), pos = b, out = s, kind = "halt", b = -1}
	Grand.open(T); var box := BoxMesh.new(); box.size = Vector3.ONE; box.material = Mats.named("county_box"); var by := {}
	for b in d.homes: by.get_or_add(Vector2i(floori(b.pos.x / 800.0), floori(b.pos.z / 800.0)), []).append(b)
	for k in by:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = box; mm.instance_count = by[k].size(); var i := 0
		for b in by[k]: var h: float = b.h + (1.6 if b.kind != "big" else .5); mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, atan2(-b.out.x, -b.out.z)) * Basis.from_scale(Vector3(b.w, h, b.d)), Vector3(b.pos.x, b.rise + h * .5, b.pos.z))); mm.set_instance_color(i, Color({terr = "a0705a", semi = "cdbfae", geo = "eee6d4", cott = "e9e2cf", villa = "f2eee2"}.get(b.kind, "c9d2da"))); i += 1
		var q := MultiMeshInstance3D.new(); q.multimesh = mm; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q)
static var _m := Mutex.new()
static func _open(k: Vector2i) -> Dictionary: ## a square's houses, unpacked. On another thread
	if bare or not _packed().cells.has(k): return {}
	var c: Array = _pack.cells[k]; var f := FileAccess.open("res://assets/land/homes.bin", FileAccess.READ); f.seek(_base + int(c[0])); var e: Dictionary = bytes_to_var(f.get_buffer(int(c[1])).decompress(int(c[2]), FileAccess.COMPRESSION_ZSTD)); var m := ArrayMesh.new(); var glow: ArrayMesh; var sh: ArrayMesh
	for q in ["g", "f", "t", "l", "s"]:
		if not e.m.has(q): continue
		var r: Array = e.m[q]; var to := m; if q == "l": to = ArrayMesh.new(); glow = to
		elif q == "s": to = ArrayMesh.new(); sh = to
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = r[0]; a[Mesh.ARRAY_NORMAL] = r[1]; var B: PackedByteArray = r[2]; var C := PackedColorArray(); C.resize(r[0].size()); for i in C.size(): C[i] = Color8(B[i * 4], B[i * 4 + 1], B[i * 4 + 2], B[i * 4 + 3])
		a[Mesh.ARRAY_COLOR] = C; a[Mesh.ARRAY_TEX_UV] = r[3]; a[Mesh.ARRAY_TEX_UV2] = r[4]; a[Mesh.ARRAY_INDEX] = r[5]; to.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); to.surface_set_material(to.get_surface_count() - 1, {g = Mats.named("ground"), f = Mats.named("facade"), t = Mats.toon(0.0), l = Mats.named("glow"), s = Mats.named("shadow")}[q])
	return {m = m, l = glow, s = sh, kit = e.kit, col = e.col}
var _rears := {} ## square -> its houses with a window round the back
func _stand(n: Node3D, e: Dictionary, body: StaticBody3D) -> void:
	for b in _rears.get(Vector2i(roundi(n.position.x / 100.0), roundi(n.position.z / 100.0)), []):
		var x := town.out_xf(b.back.sill + Vector3(0, 1.62, 0), -b.back.face); b.back.leaf = Backs.hang(n, x, 34.0 if b.back.open else 0.0, b.back.hs)
	if e.is_empty(): return
	for q in ["m", "l", "s"]:
		if e[q] == null or e[q].get_surface_count() == 0: continue
		var mi := MeshInstance3D.new(); mi.mesh = e[q]; n.add_child(mi); if q != "m": mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = 260.0 if q == "l" else 170.0
	for nm: String in e.kit:
		var far: float = 0.0 if nm.begins_with("tree_") else float(Kit.FAR.get(nm, 72.0)); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = Kit.reaching(nm, far); mm.instance_count = e.kit[nm].size() / 16; mm.buffer = e.kit[nm]
		var q := MultiMeshInstance3D.new(); q.multimesh = mm; n.add_child(q); if far > 0.0: q.visibility_range_end = far + 75.0
		if not (nm in Kit.SHADOW or nm.begins_with("s:")): q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var c: PackedFloat32Array = e.col
	for i in range(0, c.size(), 7): var s := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(c[i + 4], c[i + 5], c[i + 6]); s.shape = b; s.position = Vector3(c[i], c[i + 1], c[i + 2]) - n.position; s.rotation.y = c[i + 3]; body.add_child(s)

# ------------------------------------------------------------------ the roads join the map
func link(T: Town) -> void:
	var ends := {}; var rings := {} # name of roundabout -> its nodes
	var add := func(p: Vector3) -> int: T.nodes.append(p); T.adj.append([]); T.tadj.append([]); return T.nodes.size() - 1
	var way := func(a: int, b: int, one: bool) -> void:
		if a == b: return
		if not T.adj[a].has(b): T.adj[a].append(b); T.adj[b].append(a)
		if not T.tadj[a].has(b): T.tadj[a].append(b)
		if not one and not T.tadj[b].has(a): T.tadj[b].append(a)
	var n0 := T.nodes.size(); var cuts := {} # where some other road starts, partway along this one
	for ri in roads.size():
		if roads[ri].k in ["p", "w", "d", "t"]: continue
		var o: Dictionary = roads[ri]; var l := []; var N: int = o.p.size(); o.nd = {}
		var must := {}; for q in roads: if not q.k in ["p", "w", "d", "t"]: for e in [q.a, q.b]: if q != o and not o.ring: for i in N: if absf(o.p[i].x - e.x) < 1.1 and absf(o.p[i].z - e.y) < 1.1: must[i] = true
		for i in N:
			if not (i == 0 or i == N - 1 or must.has(i) or (i % 3 == 0 and not must.has(i - 1) and not must.has(i + 1) and i < N - 2)): continue
			if o.ring and i == N - 1: l.append(l[0]); continue
			var p: Vector3 = o.p[i]; var k := Vector2i(roundi(p.x), roundi(p.z)); var at := -1
			if o.k != "m" and not o.ring and ends.has(k): at = ends[k]
			if at < 0: at = add.call(p); if o.k != "m" and not o.ring: ends[k] = at
			l.append(at); o.nd[i] = at
		for i in l.size() - 1: way.call(l[i], l[i + 1], o.way == 1)
		o.l = l; if o.ring: rings[o.n] = l; for i in l: T.ringed[i] = true
	for o in roads: # and in and out of the roundabouts
		if o.ring or o.k in ["p", "w", "d", "t"]: continue
		for e in 2:
			var k: Vector2 = o.b if e else o.a
			for c in rounds:
				if absf(c.x - k.x) > 1.5 or absf(c.z - k.y) > 1.5: continue
				var R: Array = rings[c.n]; var me: int = o.l[-1] if e else o.l[0]; var p: Vector3 = T.nodes[me]; var b := 0; for i in R.size() - 1: if T.nodes[R[i]].distance_squared_to(p) < T.nodes[R[b]].distance_squared_to(p): b = i
				var n := R.size() - 1; var into: int = R[(b + 1) % n]; var from: int = R[(b - 1 + n) % n]
				if o.k == "m": way.call(me if e else R[b], R[b] if e else me, true)
				else: way.call(me, into, true); way.call(from, me, true)
	for o in roads: if o.k == "m": for i in o.l: T.fast[i] = true
	for o in roads: # slip roads: off the motorway at one end and on again at the other
		if o.k != "b" or o.way != 1: continue
		for e in 2:
			var me: int = o.l[-1] if e else o.l[0]; var b := -1
			for m in roads: if m.k == "m": for i in m.l: if T.nodes[i].distance_to(T.nodes[me]) < 2.5: b = i
			if b >= 0: way.call(me if e else b, b if e else me, true)
	for o in roads: if o.open and _going(o): # the gap before the barrier, where they turn and come back
		for q in roads: if q.open and not _going(q):
			var N: int = o.p.size(); var x := 0; var y := 9999
			for n in o.nd: if int(n) <= N - 17: x = maxi(x, n)
			for n in q.nd: if int(n) >= 18: y = mini(y, n)
			for n in o.nd: if int(n) >= x: T.tadj[o.nd[n]].clear()
			for n in q.nd: if int(n) < y: T.tadj[q.nd[n]].clear()
			way.call(o.nd[x], q.nd[y], true)
	var feet := []
	for w in 2: # up over the hill, and along the beach
		var way_: PackedVector3Array = Town.way_out if w == 0 else Town.strand; var foot := Bend.at(Vector3(-300 if w == 0 else Town.esp(-340.0), 0, -340)); foot.y = way_[0].y; var last := 0; for i in n0: if T.nodes[i].distance_squared_to(foot) < T.nodes[last].distance_squared_to(foot): last = i
		var on_ := last; var gone := 0.0; feet.append(last)
		for i in range(2, way_.size() - 3):
			gone += way_[i].distance_to(way_[i - 1]); if gone < (7.0 if on_ != last else 9.0): continue
			gone = 0.0; var q: int = add.call(way_[i]); way.call(on_, q, false); on_ = q
		way.call(on_, ends[Vector2i(-300, -600) if w == 0 else Vector2i(262, -600)], false)
	T.fork.resize(T.nodes.size()); for i in range(n0, T.nodes.size()): T.fork[i] = int(T.adj[i].size() > 2)
	for i in feet: T.fork[i] = int(T.adj[i].size() > 2)

func _paves(T: Town) -> void: ## somewhere to walk along every street, and along the front
	for o in roads:
		if not o.k in ["s", "w"] or o.ring: continue
		var P: PackedVector2Array = []; for v: Vector3 in o.p: P.append(Vector2(v.x, v.z))
		var L := 0.0; for i in range(1, P.size()): L += P[i].distance_to(P[i - 1])
		if L < 45.0: continue
		var off: float = (o.hw + 1.35) if o.k == "s" else 1.0; var cut := 9.0 if o.k == "s" else 3.0; var A := PackedVector2Array(); var B := PackedVector2Array(); var at_ := 0.0
		for i in P.size():
			if i > 0: at_ += P[i].distance_to(P[i - 1])
			if at_ < cut or at_ > L - cut: continue
			var d := (P[mini(i + 1, P.size() - 1)] - P[maxi(i - 1, 0)]).normalized(); var n := Vector2(-d.y, d.x) * off; A.append(P[i] + n); B.append(P[i] - n)
		if A.size() < 2: continue
		B.reverse(); A.append_array(B); A.append(A[0]); T.blocks.append(Town.Pave.new(A, .5, 2.6 if o.k == "w" else (6.0 if o.n in ["Old Priory Road", "Westover Parade", "Bath Hill", "Poole Road"] else (2.4 if P[0].x > 1700.0 else 1.0))))
# ------------------------------------------------------------------ drawing it
var sq := {}; var _jobs := {}; var _t := 0.0; var town: Town
func build(T: Town) -> void:
	town = T; name = "Land"; var im := Image.create_from_data(NX, NZ, false, Image.FORMAT_L8, raw.slice(NX * NZ * 2)); var tx := ImageTexture.create_from_image(im); var sh := PackedVector3Array(); for q in _lin: sh.append(Vector3(q.r, q.g, q.b))
	for q in ["county", "soil"]: var far: ShaderMaterial = Mats.named(q); far.set_shader_parameter("fields", tx); far.set_shader_parameter("area", Vector4(X0, Z0, NX * S, NZ * S)); far.set_shader_parameter("pal", sh)
	for a in range(floori(X0 / FARSQ), ceili((X0 + NX * S) / FARSQ)): for b in range(floori(Z0 / FARSQ), ceili(EDGE / FARSQ)): # what you see in the distance: always there, and cheap
		var m := _far(a * FARSQ, b * FARSQ); if m: var mi := MeshInstance3D.new(); mi.mesh = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.position = Vector3(a * FARSQ, 0, b * FARSQ); mi.extra_cull_margin = 16.0; add_child(mi)
	_woods()
	var body := StaticBody3D.new(); body.collision_layer = 1; add_child(body)
	var wall := func(a: Vector2, b: Vector2) -> void: var s := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(.6, 160, a.distance_to(b) + .6); s.shape = x; s.position = Vector3((a.x + b.x) * .5, 30, (a.y + b.y) * .5); s.rotation.y = atan2(b.x - a.x, b.y - a.y); body.add_child(s)
	var x1 := X0 + (NX - 1) * S - 12.0; wall.call(Vector2(X0 + 12, Z0 + 12), Vector2(x1, Z0 + 12)); wall.call(Vector2(X0 + 12, Z0 + 12), Vector2(X0 + 12, EDGE)); wall.call(Vector2(x1, Z0 + 12), Vector2(x1, -1400)); wall.call(Vector2(X0 + 12, -870), Vector2(-420, -830)); wall.call(Vector2(-420, -830), Vector2(-341, EDGE)); wall.call(Vector2(-341, EDGE), Vector2(-341, -372)); var we := Bend.w(-340.0, -270.0); wall.call(Vector2(-341, -372), we); var fr := Town.shore(-350.0, 56.0); wall.call(Vector2(fr.x, fr.z), Vector2(344, -500))
	var c: Array = [[330, -540]] + coast.slice(2); for i in c.size() - 1: wall.call(Vector2(c[i][0] + 14, c[i][1] + 40), Vector2(c[i + 1][0] + 14, c[i + 1][1] + 40)) # as far out as anybody wades
	link(T); _paves(T); if not bare: _homes(T)
func _far(x0: float, z0: float) -> ArrayMesh:
	var st := 25.0; var n := int(FARSQ / st); var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var K := PackedVector2Array(); var U := PackedVector2Array(); var I := PackedInt32Array(); var top := -99.0
	for j in n + 1: for i in n + 1:
		var x := x0 + i * st; var z := z0 + j * st; var h := soil(x, z) if z < EDGE + 1.0 else -30.0; top = maxf(top, h); V.append(Vector3(i * st, h, j * st)); N.append(Vector3(soil(x - 12, z) - soil(x + 12, z), 24, soil(x, z - 12) - soil(x, z + 12)).normalized()); C.append(_lin[pal(x, z)].srgb_to_linear()); K.append(Vector2.ZERO); U.append(Vector2(i, j))
	if top < -1.8: return null
	for j in n:
		for i in n:
			var a := j * (n + 1) + i; if z0 + (j + 1) * st < EDGE + 1.0 and x0 + i * st >= X0 and x0 + (i + 1) * st <= X0 + NX * S: I.append_array([a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1])
	if I.is_empty(): return null
	return _mesh([[V, N, C, U, K, I]], [Mats.named("county")])
func _woods() -> void: # the trees on far hills, as round heads; they fold away where the real ones stand
	var r := RandomNumberGenerator.new(); r.seed = 88; var xs := {}; var x := X0 + 10.0
	while x < X0 + NX * S - 10:
		var z := Z0 + 10.0
		while z < EDGE - 20:
			var q := pal(x, z); if q == 8 or q < 8 and r.randf() < .012: var h := soil(x, z); var s := r.randf_range(4.2, 6.6); if h > 3.0: xs.get_or_add(Vector2i(floori(x / 800.0), floori(z / 800.0)), []).append(Transform3D(Basis(Vector3.UP, r.randf() * TAU) * Basis.from_scale(Vector3(s, s * r.randf_range(.8, 1.1), s)), Vector3(x + r.randf() * 9, h + s * .5, z + r.randf() * 9)))
			z += 11.0
		x += 11.0
	var ball := SphereMesh.new(); ball.radius = 1.0; ball.height = 1.7; ball.radial_segments = 6; ball.rings = 3; ball.material = Mats.named("county_tree")
	for k in xs:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = ball; mm.instance_count = xs[k].size()
		for i in xs[k].size(): mm.set_instance_transform(i, xs[k][i]); mm.set_instance_color(i, Color(["3c6b3a", "4a7a40", "35603a", "567f3e"][r.randi() % 4]))
		var t := MultiMeshInstance3D.new(); t.multimesh = mm; t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(t)
static func _mesh(l: Array, mats: Array) -> ArrayMesh:
	var m := ArrayMesh.new()
	for i in l.size():
		if l[i][5].is_empty(): continue
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = l[i][0]; a[Mesh.ARRAY_NORMAL] = l[i][1]; a[Mesh.ARRAY_COLOR] = l[i][2]; a[Mesh.ARRAY_TEX_UV] = l[i][3]; a[Mesh.ARRAY_TEX_UV2] = l[i][4]; a[Mesh.ARRAY_INDEX] = l[i][5]
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); m.surface_set_material(m.get_surface_count() - 1, mats[i])
	return m
func tick(dt: float, p: Vector3) -> void:
	for k in _jobs.keys(): if WorkerThreadPool.is_task_completed(_jobs[k][0]): WorkerThreadPool.wait_for_task_completion(_jobs[k][0]); _show(k, _jobs[k][1].out); _jobs.erase(k); break
	_t -= dt; if _t > 0.0: return
	_t = .1; if p.z > EDGE + DROP and sq.is_empty(): return
	var best = null; var bd := NEAR * NEAR
	for k in sq.keys():
		if _d2(k, p) <= DROP * DROP: continue
		if sq[k]: sq[k].queue_free()
		sq.erase(k)
	if _jobs.size() > 1: return
	for a in range(floori((p.x - NEAR) / SQ), floori((p.x + NEAR) / SQ) + 1): for b in range(floori((p.z - NEAR) / SQ), mini(floori((p.z + NEAR) / SQ), floori(EDGE / SQ) - 1) + 1):
		var k := Vector2i(a, b); if sq.has(k) or _jobs.has(k) or not _in(k): continue
		var d := _d2(k, p); if d < bd: bd = d; best = k
	if best != null: var box := {out = []}; _jobs[best] = [WorkerThreadPool.add_task(func(): box.out = _make(best)), box]
static func _in(k: Vector2i) -> bool: return k.x * SQ >= X0 and (k.x + 1) * SQ <= X0 + (NX - 1) * S and k.y * SQ >= Z0 and k.y * SQ < EDGE
static func _d2(k: Vector2i, p: Vector3) -> float: return Vector2((k.x + .5) * SQ - p.x, (k.y + .5) * SQ - p.z).length_squared()
func now(p: Vector3, reach := 160.0) -> void: ## at once, for when you arrive somewhere
	for a in range(floori((p.x - reach) / SQ), floori((p.x + reach) / SQ) + 1): for b in range(floori((p.z - reach) / SQ), mini(floori((p.z + reach) / SQ), floori(EDGE / SQ) - 1) + 1):
		var k := Vector2i(a, b); if not sq.has(k) and not _jobs.has(k) and _in(k) and _d2(k, p) < pow(reach + 71.0, 2): _show(k, _make(k))
func _exit_tree() -> void: for k in _jobs: WorkerThreadPool.wait_for_task_completion(_jobs[k][0])

## One square: [ground arrays, made things, water, plants, solid boxes]. Runs on another thread, so it touches nothing but the numbers.
static func _make(k: Vector2i) -> Array:
	var x0 := k.x * SQ; var z0 := k.y * SQ; var O := Vector3(x0, 0, z0); var n := int(SQ / S); var top := -99.0; var solid := []; var plants := {}
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var K := PackedVector2Array(); var U := PackedVector2Array(); var I := PackedInt32Array(); var i0 := roundi((x0 - X0) / S); var j0 := roundi((z0 - Z0) / S)
	for j in n + 1: for i in n + 1:
		var h := _g(i0 + i, j0 + j); top = maxf(top, h); var y := h; if z0 + j * S > -608.0 and x0 + i * S > -284.0 and x0 + i * S < 209.0: y -= .25
		V.append(Vector3(i * S, y, j * S)); N.append(Vector3(_g(i0 + i - 1, j0 + j) - _g(i0 + i + 1, j0 + j), S * 2, _g(i0 + i, j0 + j - 1) - _g(i0 + i, j0 + j + 1)).normalized()); C.append(_lin[raw[NX * NZ * 2 + mini(j0 + j, NZ - 1) * NX + mini(i0 + i, NX - 1)]].srgb_to_linear()); K.append(Vector2.ZERO); U.append(Vector2(i, j))
	if top < -1.8: return []
	for j in n: for i in n: var a := j * (n + 1) + i; I.append_array([a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1])
	var g := MK.new(); var t := MK.new(); var w := MK.new()
	for e: Vector2i in _rd.get(k, []): _piece(g, t, solid, e, O)
	for a in _ap.get(k, []): _disc(g, Vector3(a[0], a[1] - .012, a[2]) - O, a[3], 4, Color(Town.TAR))
	for c in rounds: if floori(c.x / SQ) == k.x and floori(c.z / SQ) == k.y: _island(g, t, solid, c, O)
	for o in roads: if o.ring: for c in rounds: if c.n == o.n and floori(c.x / SQ) == k.x and floori(c.z / SQ) == k.y: _round(g, o, O)
	for f in flares: if floori(f.c.x / SQ) == k.x and floori(f.c.y / SQ) == k.y: _mouth(g, f, O)
	for e: Vector2i in _riv.get(k, []):
		var r: Dictionary = rivers[e.x]; var a: Vector3 = r.p[e.y]; var b: Vector3 = r.p[e.y + 1]; var c: Vector3 = r.p[mini(e.y + 2, r.p.size() - 1)]; var p: Vector3 = r.p[maxi(0, e.y - 1)]; var s0: Vector3 = (b - p).cross(Vector3.UP).normalized() * (r.w * .5 + 2.4); var s1: Vector3 = (c - a).cross(Vector3.UP).normalized() * (r.w * .5 + 2.4) if c != b else s0
		w.quad(a - s0 - O, a + s0 - O, b + s1 - O, b - s1 - O, Color("4f8fa8"), [Vector2(-1, e.y * 5.0), Vector2(1, e.y * 5.0), Vector2(1, e.y * 5.0 + 5.0), Vector2(-1, e.y * 5.0 + 5.0)], Vector3.UP)
	_plant(k, plants, solid)
	return [[V, N, C, U, K, I], g, t, w, plants, solid, _open(k)]
static func _strip(g: MK, a: Vector3, sa: Vector3, b: Vector3, sb: Vector3, x0: float, x1: float, y0: float, y1: float, kind: float, wide: float, col: Color, l0 := 0.0, l1 := 0.0, uvk := 1.0) -> void:
	g.kind = kind; g.noline = wide; g.quad(a + sa * x0 + Vector3(0, y0, 0), a + sa * x1 + Vector3(0, y1, 0), b + sb * x1 + Vector3(0, y1, 0), b + sb * x0 + Vector3(0, y0, 0), col, [Vector2(x0 * uvk, l0), Vector2(x1 * uvk, l0), Vector2(x1 * uvk, l1), Vector2(x0 * uvk, l1)], Vector3.UP)
## The end of the motorway, as far as they have got: which carriageway heads there, where the gap to turn round in is, and the heap of earth
static func _going(o: Dictionary) -> bool: return rounds.any(func(c): return absf(c.x - o.a.x) < 1.5 and absf(c.z - o.a.y) < 1.5)
static func _turning(o: Dictionary, i: int) -> bool: var e: int = o.p.size() - 1 - i if _going(o) else i; return bool(o.open) and e > 14 and e < 22
static func _works(t: MK, solid: Array, o: Dictionary, at: Vector3, O: Vector3) -> void:
	var n: int = o.p.size() - 4; var f: Vector3 = o.p[n + 1] - o.p[n]; f.y = 0; f = f.normalized(); var s: Vector3 = o.s[n]; var c: Vector3 = at + s * (o.hw + 2.4); var rr := []
	for a: Array in [[-19.0, .3, .2], [-15.0, 3.6, 2.6], [-8.0, 5.2, 4.6], [0.0, 6.4, 5.8], [7.0, 5.4, 4.4], [14.0, 4.2, 3.2], [20.0, .4, .2]]: rr.append({c = c + s * a[0] + f * (5.0 + .8 * sin(a[0])) + Vector3(0, -.6, 0), rx = a[1], rz = a[2], u = f, v = Vector3.UP, e = .9})
	t.xf = Transform3D.IDENTITY; t.kind = 0; t.loft(rr, 14, func(i, j): return Color("8a6a4a") if (i + j) % 3 else Color("7b5d41"))
	solid.append([c + f * 5.0 + O + Vector3(0, 1.5, 0), Vector3(38.0, 6.0, 5.0), Basis.looking_at(f, Vector3.UP).get_euler().y])
static func _side(g: MK, a: Vector3, sa: Vector3, b: Vector3, sb: Vector3, hw: float, q: float, l0: float, l1: float) -> void: # a length of pavement and its kerb
	var x0 := hw * q; var x1 := (hw + 2.7) * q; var k0 := (hw + .16) * q
	if q > 0: _strip(g, a, sa, b, sb, k0, x1, .13, .13, 20, 1, Color("c4baab"), l0, l1); _strip(g, a, sa, b, sb, x0, k0, .13, .13, 14, 1, Color("bdb6aa"), l0, l1); _strip(g, a, sa, b, sb, x1, x1 + .5, .13, -.2, 0, 1, Color("6ea850")); _strip(g, a, sa, b, sb, x1 + .5, x1 + .9, -.2, -1.9, 0, 1, Color("6ea850"))
	else: _strip(g, a, sa, b, sb, x1, k0, .13, .13, 20, 1, Color("c4baab"), l0, l1); _strip(g, a, sa, b, sb, k0, x0, .13, .13, 14, 1, Color("bdb6aa"), l0, l1); _strip(g, a, sa, b, sb, x1 - .5, x1, -.2, .13, 0, 1, Color("6ea850")); _strip(g, a, sa, b, sb, x1 - .9, x1 - .5, -1.9, -.2, 0, 1, Color("6ea850"))
	g.kind = 14; g.noline = 1; var u := Vector3(0, .13, 0); var A := a + sa * x0; var B := b + sb * x0
	if q > 0: g.quad(B, A, A + u, B + u, Color("aaa396"), [], -sa)
	else: g.quad(A, B, B + u, A + u, Color("aaa396"), [], sa)
static func _piece(g: MK, t: MK, solid: Array, e: Vector2i, O: Vector3) -> void:
	var o: Dictionary = roads[e.x]; var i := e.y; var a: Vector3 = o.p[i] - O; var b: Vector3 = o.p[i + 1] - O; var sa: Vector3 = o.s[i]; var sb: Vector3 = o.s[i + 1]; var hw: float = o.hw; var l0: float = o.L[i]; var l1: float = o.L[i + 1]; if o.hide.has(i): return
	if o.k == "t": _track(g, t, solid, o, i, a, b, sa, sb, O); return
	if o.k in ["p", "w", "d"]: _walk(g, t, solid, o, i, a, b, sa, sb, O); return
	var tar := Color(Town.TAR); var W := Color("e6e8ea"); var worn := {m = .0, a = .02, b = .09, c = .17, s = .06, r = .02}[o.k] as float
	if o.k == "c" or o.k == "r": _strip(g, a, sa, b, sb, -hw, hw, 0, 0, 4, hw, tar.lightened(.05) if o.k == "c" else tar, l0, l1)
	else: _strip(g, a, sa, b, sb, -hw, hw, 0, 0, 1.0 + worn, 3.95 if o.k != "s" else hw, tar, l0, l1, 3.95 / hw if o.k != "s" else 1.0)
	if o.k in ["m", "a"]: for x: float in [-hw + .42, hw - .30]: _strip(g, a, sa, b, sb, x - .07, x + .07, .012, .012, 9, 1, W)
	elif o.k == "b" and i % 2 == 0: for x: float in [-hw + .28, hw - .18]: _strip(g, a, sa, b, sb, x - .05, x + .05, .012, .012, 9, 1, W.darkened(.1))
	elif o.k == "c" and i % 5 < 3: _strip(g, a, sa, b, sb, -.38, .38, .010, .010, 0, 1, Color("7f9a5c")) # grass down the middle, where nobody's wheels go
	var deck: bool = o.deck.has(i) or o.deck.has(i + 1)
	if o.k == "s":
		var ka := Vector3(0, kerb(a.x + O.x, a.z + O.z) - .13, 0); var kb := Vector3(0, kerb(b.x + O.x, b.z + O.z) - .13, 0)
		for q: float in [-1.0, 1.0]:
			var mid := (hw + .5) * q; var out := (hw + 2.4) * q; var cut := false # where another road comes in, the pavement stops and lets it
			for v: Vector3 in [a + sa * mid, a + sa * out, b + sb * mid, b + sb * out, (a + b) * .5 + sa * mid]: cut = cut or over(v.x + O.x, v.z + O.z, e.x)
			var N := 8 if cut else 1
			for h in N:
				var u0 := float(h) / N; var u1 := float(h + 1) / N; var A0 := a.lerp(b, u0) + ka.lerp(kb, u0); var B0 := a.lerp(b, u1) + ka.lerp(kb, u1); var s0 := sa.lerp(sb, u0); var s1 := sa.lerp(sb, u1); var m0 := lerpf(l0, l1, u0); var m1 := lerpf(l0, l1, u1)
				if cut: var M := (A0 + B0) * .5; var V := M + s0 * mid; var W2 := M + s0 * out; if over(V.x + O.x, V.z + O.z, e.x) or over(W2.x + O.x, W2.z + O.z, e.x): continue
				_side(g, A0, s0, B0, s1, hw, q, m0, m1)
	elif not deck:
		for q: float in [-1.0, 1.0]: # the verge, as far as anybody's paving
			var M := (a + b) * .5 + O; var skip := false; for z: Vector3 in [a + O, M, b + O]: for f: float in [.2, 1.0, 1.8]: skip = skip or paved(z.x + sa.x * (hw + f) * q, z.z + sa.z * (hw + f) * q, e.x)
			if skip: continue
			if q > 0.0: _strip(g, a, sa, b, sb, hw, hw + 1.1, 0, -.18, 0, 1, Color("709c4c")); _strip(g, a, sa, b, sb, hw + 1.1, hw + 1.9, -.18, -1.9, 0, 1, Color("709c4c"))
			else: _strip(g, a, sa, b, sb, -hw - 1.1, -hw, -.18, 0, 0, 1, Color("709c4c")); _strip(g, a, sa, b, sb, -hw - 1.9, -hw - 1.1, -1.9, -.18, 0, 1, Color("709c4c"))
	if deck: # over the river: parapets, and the thickness of the bridge
		var x := hw + (2.7 if o.k == "s" else .1); var L := a.distance_to(b); var stone := Color("b8ad98") if o.k != "m" else Color("b4b8bc")
		for q: float in [-1.0, 1.0]:
			var A := a + sa * (x + .2) * q; var B := b + sb * (x + .2) * q; var m := (A + B) * .5; var f := (B - A).normalized(); var bs := Basis(f.cross(Vector3.UP).normalized(), Vector3.UP, -f) if false else Basis.looking_at(f, Vector3.UP); t.xf = Transform3D(bs, m); t.box(Vector3(0, .1, 0), Vector3(.42, 1.9, L + .1), stone); t.box(Vector3(0, 1.1, 0), Vector3(.56, .16, L + .1), stone.lightened(.12)); t.xf = Transform3D.IDENTITY
			solid.append([m + O + Vector3(0, .5, 0), Vector3(.42, 2.2, L + .1), bs.get_euler().y])
		t.xf = Transform3D(Basis.looking_at((b - a).normalized(), Vector3.UP), (a + b) * .5); t.box(Vector3(0, -.62, 0), Vector3(x * 2, 1.1, L + .1), stone.darkened(.18)); t.xf = Transform3D.IDENTITY
	if o.k == "m": # rails down both sides, open where the slip roads leave and join, and where the road ahead is shut and everybody has to turn
		for x: float in [hw + .8, -hw - .8]:
			var A := a + sa * x; var B := b + sb * x; var w := (A + B) * .5 + O; if _turning(o, i) and x > 0.0 or over(A.x + O.x, A.z + O.z, e.x, 1.2 if x < 0.0 else -.3) or over(B.x + O.x, B.z + O.z, e.x, 1.2 if x < 0.0 else -.3) or not is_nan(flare(w.x, w.z)): continue
			var f := (B - A).normalized(); var L := A.distance_to(B); var q := signf(x); t.xf = Transform3D(Basis.looking_at(f, Vector3.UP), (A + B) * .5); t.box(Vector3(0, .62, 0), Vector3(.07, .30, L + .02), Color("aeb6bd")); t.box(Vector3(.06 * q, .30, 0), Vector3(.10, .7, .10), Color("8b939b")); t.xf = Transform3D.IDENTITY; solid.append([w + Vector3(0, .5, 0), Vector3(.2, 1.1, L), Basis.looking_at(f, Vector3.UP).get_euler().y])
	if o.open and _going(o) and i == o.p.size() - 4: _works(t, solid, o, a, O)
	if (o.open and i in [o.p.size() - 8, 6] or o.end and i == o.p.size() - 2): # as far as it goes, for now
		if o.open and (i == 6) == (o.a != Vector2.ZERO and rounds.any(func(c): return absf(c.x - o.a.x) < 1.5 and absf(c.z - o.a.y) < 1.5)): return
		if o.open and i != 6 and rounds.any(func(c): return absf(c.x - o.b.x) < 1.5 and absf(c.z - o.b.y) < 1.5): return
		var f := (b - a).normalized(); var bs := Basis.looking_at(f, Vector3.UP); t.xf = Transform3D(bs, a); var n := ceili(hw * 2 / 1.5)
		for q in n:
			var x := (q + .5) / n * hw * 2 - hw
			if o.open: t.box(Vector3(x, .42, 0), Vector3(1.4, .84, .5), Color("c8242c") if q % 2 else Color("f1f2f3"), Vector2(1, .55))
			else: t.box(Vector3(x, .95, 0), Vector3(1.5, .14, .08), Color("7a5c42")); t.box(Vector3(x, .55, 0), Vector3(1.5, .12, .07), Color("7a5c42")); t.box(Vector3(x, .5, 0), Vector3(.12, 1.1, .12), Color("6a4e38"))
		t.xf = Transform3D.IDENTITY; solid.append([a + O + Vector3(0, .6, 0), Vector3(hw * 2, 1.6, .5), bs.get_euler().y])
static func _behind(g: MK, A: Vector3, B: Vector3, C: Vector3, D: Vector3, O: Vector3, right: bool) -> void: # the way on to a platform from the back
	A.y += PLAT; B.y += PLAT; C.y = soil(C.x + O.x, C.z + O.z) + .03; D.y = soil(D.x + O.x, D.z + O.z) + .03; g.kind = 9; g.noline = 1
	if right: g.quad(A, C, D, B, Color("b9b2a4"), [], Vector3.UP)
	else: g.quad(C, A, B, D, Color("b9b2a4"), [], Vector3.UP)
static func _track(g: MK, t: MK, solid: Array, o: Dictionary, i: int, a: Vector3, b: Vector3, sa: Vector3, sb: Vector3, O: Vector3) -> void:
	var over := crossing(i); var l0: float = o.L[i]; var l1: float = o.L[i + 1]; var f := (b - a).normalized(); var bs := Basis.looking_at(f, Vector3.UP); var L := a.distance_to(b); var X := Transform3D(bs, (a + b) * .5); var halt := {}
	for h in halts: if i >= h.i0 - 5 and i <= h.i1 + 5: halt = h
	if not over: _strip(g, a, sa, b, sb, -3.3, 3.3, -.14, -.14, 4, 1, Color("7d766c"), l0, l1)
	t.xf = X
	for q: float in [-1.75, 1.75]:
		for r: float in [-.74, .74]: t.box(Vector3(q + r, -.05 if not over else -.02, 0), Vector3(.075, .14, L + .02), Color("9aa0a6"))
		if over: t.box(Vector3(q, -.02, 0), Vector3(1.26, .07, L + .02), Color("34373c")); t.box(Vector3(q * 1.62, -.02, 0), Vector3(.55, .07, L + .02), Color("34373c"))
		else: for z: float in [-.25, .25]: t.box(Vector3(q, -.13, z * L), Vector3(2.45, .10, .26), Color("a39c90") if o.p[i].x > 1300.0 else Color("7a6a5a"))
	t.xf = Transform3D.IDENTITY
	if halt.is_empty() or i < halt.i0 or i > halt.i1:
		var ramp := func(n: int) -> float: return 0.0 if halt.is_empty() else clampf(1.0 - (halt.i0 - n if n < halt.i0 else n - halt.i1 - 1) / 5.0, 0.0, 1.0)
		var ya := lerpf(-.12, PLAT, ramp.call(i) as float); var yb := lerpf(-.12, PLAT, ramp.call(i + 1) as float); var up := ya > -.1 or yb > -.1
		if up: # the slope at the end of a platform
			for q: float in [-1.0, 1.0]:
				var x0 := 3.3 if q > 0 else -8.3; var u0 := Vector3(0, ya, 0); var u1 := Vector3(0, yb, 0); g.kind = 9; g.noline = 1; g.quad(a + sa * x0 + u0, a + sa * (x0 + 5.0) + u0, b + sb * (x0 + 5.0) + u1, b + sb * x0 + u1, Color("a9a69f"), [], Vector3.UP); var A := a + sa * 3.3 * q; var B := b + sb * 3.3 * q; var d := Vector3(0, -.2, 0)
				if q > 0: g.quad(A + d, B + d, B + u1, A + u0, Color("8b8378"), [], -sa)
				else: g.quad(B + d, A + d, A + u0, B + u1, Color("8b8378"), [], sa)
		elif not over: _strip(g, a, sa, b, sb, 3.3, 4.6, -.14, -.34, 0, 1, Color("709c4c")); _strip(g, a, sa, b, sb, -4.6, -3.3, -.34, -.14, 0, 1, Color("709c4c"))
		var deck: bool = o.deck.has(i) or o.deck.has(i + 1)
		if deck: # iron girders over the river
			for q: float in [-1.0, 1.0]: t.xf = X; t.box(Vector3(q * 3.9, .3, 0), Vector3(.3, 1.9, L + .05), Color("4f6b5c")); t.box(Vector3(q * 3.9, 1.25, 0), Vector3(.5, .14, L + .05), Color("5d7a6a")); t.xf = Transform3D.IDENTITY; solid.append([X.origin + O + sa * q * 3.9 + Vector3(0, .5, 0), Vector3(.4, 2.2, L + .1), bs.get_euler().y])
			t.xf = X; t.box(Vector3(0, -.75, 0), Vector3(8.0, 1.1, L + .1), Color("4f6b5c")); t.xf = Transform3D.IDENTITY
		elif halt.is_empty() and i % 3 == 0 and i > 6 and i < o.p.size() - 4 and not [0, 1, 2, 3].any(func(q): return crossing(mini(i + q, o.p.size() - 2))): # fenced in, the way every line is
			var c: Vector3 = o.p[mini(i + 3, o.p.size() - 1)] - O; var sc: Vector3 = o.s[mini(i + 3, o.p.size() - 1)]
			for q: float in [-6.2, 6.2]:
				var A := a + sa * q; var B := c + sc * q; A.y = soil(A.x + O.x, A.z + O.z); B.y = soil(B.x + O.x, B.z + O.z); var M := (A + B) * .5; var l := A.distance_to(B); if l < .5: continue
				t.xf = Transform3D(Basis.looking_at((B - A).normalized(), Vector3.UP), M); for y: float in [.45, .85, 1.2]: t.box(Vector3(0, y, 0), Vector3(.03, .05, l + .02), Color("8d8678"))
				t.box(Vector3(0, .55, l * .5), Vector3(.12, 1.5, .12), Color("7a6a52")); t.xf = Transform3D.IDENTITY; solid.append([M + O + Vector3(0, .5, 0), Vector3(.12, 1.5, l), Basis.looking_at((B - A).normalized(), Vector3.UP).get_euler().y])
	else: # the platforms, a yellow line along each
		for q: float in [-1.0, 1.0]:
			var y := PLAT; var P := func(x0: float, x1: float, h: float, c: Color, k: float) -> void: _strip(g, a, sa, b, sb, minf(x0 * q, x1 * q), maxf(x0 * q, x1 * q), h, h, k, 1, c, l0, l1)
			P.call(3.3, 3.75, y, Color("d9d6cd"), 14.0); P.call(3.75, 4.1, y, Color("c9a27a"), 20.0); P.call(4.1, 4.2, y + .003, Color("f0c93a"), 9.0); P.call(4.1, 8.3, y, Color("a9a69f"), 9.0)
			var A := a + sa * 3.3 * q; var B := b + sb * 3.3 * q; var u := Vector3(0, y, 0); var d := Vector3(0, -.3, 0); g.kind = 9; g.noline = 1
			if q > 0: g.quad(A + d, B + d, B + u, A + u, Color("8f6a58"), [], -sa)
			else: g.quad(B + d, A + d, A + u, B + u, Color("8f6a58"), [], sa)
			A = a + sa * 8.3 * q; B = b + sb * 8.3 * q; d = Vector3(0, -1.6, 0); _behind(g, A, B, a + sa * 12.6 * q, b + sb * 12.6 * q, O, q > 0)
			if q > 0: g.quad(B + d, A + d, A + u, B + u, Color("8f6a58"), [], sa)
			else: g.quad(A + d, B + d, B + u, A + u, Color("8f6a58"), [], -sa)
			solid.append([X.origin + O + sa * q * 3.55 + Vector3(0, y - .72, 0), Vector3(.4, 1.36, L + .05), bs.get_euler().y])
	if i == o.p.size() - 2: # the end of the line: a wide floor across the buffers
		var E := b + f * 9.0; _strip(g, b, sb, E, sb, -8.3, 8.3, PLAT, PLAT, 20, 1, Color("b9ae9f"), 0, 9); g.kind = 9; var u := Vector3(0, PLAT, 0); var d := Vector3(0, -.3, 0); var A := b - sb * 3.3; var B := b + sb * 3.3; g.quad(B + d, A + d, A + u, B + u, Color("8f6a58"), [], -f); solid.append([b + O + f * .25 + Vector3(0, PLAT - .72, 0), Vector3(6.6, 1.36, .4), bs.get_euler().y])
	if i == 2: # out of the hill
		t.xf = Transform3D(bs, a); var S1 := Color("b8ad98"); var S2 := Color("a39884"); var n := 12
		for q: float in [-1.0, 1.0]: t.box(Vector3(q * 6.4, 2.6, .5), Vector3(4.4, 7.4, 1.4), S1); t.box(Vector3(q * 10.6, 1.2, -.9), Vector3(4.4, 4.6, .9), S2); solid.append([a + O + sa * q * 6.4 + Vector3(0, 2.6, 0), Vector3(4.4, 7.4, 1.4), bs.get_euler().y])
		for j in n: var a0 := PI * j / n; var a1 := PI * (j + 1) / n; var m := (a0 + a1) * .5; var hh := 2.7 + sin(m) * 2.9; t.box(Vector3(cos(m) * 4.2, (hh + 7.2) * .5, .5), Vector3(absf(cos(a0) - cos(a1)) * 4.2 + .06, 7.2 - hh, 1.4), S1)
		t.box(Vector3(0, 7.3, .4), Vector3(17.6, .5, 1.8), S1.lightened(.12)); t.box(Vector3(0, 2.4, 1.9), Vector3(9.4, 7.0, .1), Color("08090c")); t.box(Vector3(0, 7.9, .6), Vector3(2.2, .8, .5), S2); t.xf = Transform3D.IDENTITY
static func _walk(g: MK, t: MK, solid: Array, o: Dictionary, i: int, a: Vector3, b: Vector3, sa: Vector3, sb: Vector3, O: Vector3) -> void:
	var hw: float = o.hw; var l0: float = o.L[i]; var l1: float = o.L[i + 1]
	if o.k == "p": _strip(g, a, sa, b, sb, -hw, hw, .02, .02, 10, 1, Color("d8c39a")); _strip(g, a, sa, b, sb, hw, hw + .5, .02, -.2, 0, 1, Color("6ea850")); _strip(g, a, sa, b, sb, -hw - .5, -hw, -.2, .02, 0, 1, Color("6ea850")); return
	if o.k == "w": _strip(g, a, sa, b, sb, -hw, hw, .02, .02, 20, 1, Color("cdbfa6"), l0, l1); _strip(g, a, sa, b, sb, hw, hw + .3, .02, .02, 14, 1, Color("bdb6aa")); _strip(g, a, sa, b, sb, hw + .3, hw + .9, .02, -1.0, 14, 1, Color("aaa396")); _strip(g, a, sa, b, sb, -hw - .5, -hw, -.2, .02, 0, 1, Color("6ea850")); return
	_strip(g, a, sa, b, sb, -hw, hw, .02, .02, 7, 1, Color("b08a62"), l0, l1); var f := (b - a).normalized(); var bs := Basis.looking_at(f, Vector3.UP); var L := a.distance_to(b); t.xf = Transform3D(bs, (a + b) * .5); var W := Color("eef1ee"); var last: bool = i >= o.p.size() - 2 # the pier
	t.box(Vector3(0, -.22, 0), Vector3(hw * 2 + .3, .34, L + .02), Color("8a6b4c"))
	for q: float in [-1.0, 1.0]:
		t.box(Vector3(q * hw, 1.08, 0), Vector3(.09, .08, L + .02), W); t.box(Vector3(q * hw, .55, 0), Vector3(.04, .05, L + .02), W); for z in 5: t.box(Vector3(q * hw, .5, (z - 2) * L / 5.0), Vector3(.05, 1.1, .05), W)
		solid.append([(a + b) * .5 + O + sa * q * hw + Vector3(0, .5, 0), Vector3(.2, 1.6, L + .1), bs.get_euler().y]); if i % 2 == 0: t.cyl(Vector3(q * (hw - .7), -9.0, 0), Vector3(q * (hw - .7), -.3, 0), .17, .17, 6, Color("5d6a70"))
	if i % 2 == 0: t.box(Vector3(0, -.62, 0), Vector3(hw * 2, .18, .18), Color("5d6a70"))
	if last: for z: float in [1.08, .55]: t.box(Vector3(0, z, -L * .5), Vector3(hw * 2, .08, .08), W)
	t.xf = Transform3D.IDENTITY; if last: solid.append([b + O + Vector3(0, .5, 0), Vector3(hw * 2, 1.6, .2), bs.get_euler().y])
static func _disc(g: MK, c: Vector3, r: float, kind: float, col: Color, rim := 0.0) -> void:
	g.kind = kind; g.noline = 1; for i in 28: var a := TAU * i / 28.0; var b := TAU * (i + 1) / 28.0; g.quad(c, c + Vector3(cos(b) * r, -rim, sin(b) * r), c + Vector3(cos(a) * r, -rim, sin(a) * r), c, col, [], Vector3.UP)
static func _island(g: MK, t: MK, solid: Array, c: Dictionary, O: Vector3) -> void:
	var p := Vector3(c.x, c.y, c.z) - O; var r: float = c.r - c.hw; var N := 48; g.noline = 1
	for i in N:
		var a := TAU * i / N; var b := TAU * (i + 1) / N; var A := Vector3(cos(a), 0, sin(a)); var B := Vector3(cos(b), 0, sin(b)); var u := Vector3(0, .16, 0)
		g.kind = 14; g.quad(p + B * r, p + A * r, p + A * r + u, p + B * r + u, Color("aaa396"), [], A); g.quad(p + A * r + u, p + B * r + u, p + B * (r - .2) + u, p + A * (r - .2) + u, Color("bdb6aa"), [], Vector3.UP); g.kind = 0
		var l := r - .2
		for q in 5: var h := l * (1.0 - (q + 1) / 5.0); var y0 := .16 + .9 * smoothstep(r, 0.0, l * (1.0 - q / 5.0)); var y1 := .16 + .9 * smoothstep(r, 0.0, h); var l0 := l * (1.0 - q / 5.0); g.quad(p + A * l0 + Vector3(0, y0, 0), p + B * l0 + Vector3(0, y0, 0), p + B * h + Vector3(0, y1, 0), p + A * h + Vector3(0, y1, 0), Color("76a854"), [], Vector3.UP)
	for i in 6: # black and white chevrons, facing whoever comes at it
		var a := TAU * i / 6.0; var d := Vector3(cos(a), 0, sin(a)); t.xf = Transform3D(Basis.looking_at(-d, Vector3.UP), p + d * (r - 1.6) + Vector3(0, .2, 0)); t.box(Vector3(0, .75, 0), Vector3(1.7, .55, .06), Color("16181c")); for x in 3: t.box(Vector3((x - 1) * .52, .75, .035), Vector3(.24, .46, .02), Color("f2f3f4"))
		t.box(Vector3(0, .3, -.05), Vector3(.08, .8, .06), Color("7d858f")); t.xf = Transform3D.IDENTITY
static func _plant(k: Vector2i, plants: Dictionary, solid: Array) -> void:
	var r := RandomNumberGenerator.new(); r.seed = hash(k) + 5; var x0 := k.x * SQ; var z0 := k.y * SQ
	var put := func(nm: String, xf: Transform3D, tint: Color) -> void: plants.get_or_add(nm, []).append([xf, tint, r.randf()])
	var tree := func(p: Vector2, s: float) -> void:
		var h := soil(p.x, p.y); if h < 2.2 or not road(p.x, p.y, 2.4).is_empty(): return
		for q: Vector2 in [Vector2(.6, 0), Vector2(-.6, 0), Vector2(0, .6), Vector2(0, -.6)]: h = minf(h, soil(p.x + q.x * s, p.y + q.y * s)) # on a bank the roots go in on the low side
		put.call(["tree_a", "tree_b", "tree_a", "tree_e", "tree_d", "tree_c"][r.randi() % 6], Transform3D(Basis(Vector3.UP, r.randf() * TAU) * Basis.from_scale(Vector3(s, s * r.randf_range(.9, 1.15), s)), Vector3(p.x, h - .1, p.y)), Color.WHITE); solid.append([Vector3(p.x, h + 1.5, p.y), Vector3(.5 * s, 3.4, .5 * s), 0.0])
	for e in _hed.get(k, []):
		var a: Vector2 = e[0]; var b: Vector2 = e[1]; var L := a.distance_to(b); var n := maxi(1, roundi(L / 2.0)); var d := (b - a) / L; var tall := 1.25 + .25 * sin(a.x * .05) + .2 * sin(a.y * .083)
		for i in n:
			var p := a.lerp(b, (i + .5) / n); var h := soil(p.x, p.y); var s := (L / n) * 1.22; var up := (soil(p.x + d.x, p.y + d.y) - soil(p.x - d.x, p.y - d.y)) * .5; var bs := Basis(Vector3.UP, r.randf_range(-.09, .09)) * Basis(Vector3(d.x, up, d.y) * s, Vector3(0, tall * r.randf_range(.84, 1.16), 0), Vector3(-d.y, 0, d.x) * r.randf_range(2.0, 2.9)); put.call("hedge", Transform3D(bs, Vector3(p.x, h - .12, p.y)), Color.WHITE)
		var m := (a + b) * .5; solid.append([Vector3(m.x, soil(m.x, m.y) + .6, m.y), Vector3(L, 1.5, .9), -atan2(d.y, d.x)]); if r.randf() < .085: tree.call(m, r.randf_range(1.15, 1.75))
	for i in 16: for j in 16:
		var p := Vector2(x0 + (i + r.randf()) * SQ / 16.0, z0 + (j + r.randf()) * SQ / 16.0); var q := pal(p.x, p.y)
		if q == 8 and r.randf() < .62: tree.call(p, r.randf_range(1.0, 1.7))
		elif q == 8 and r.randf() < .4 or q == 9 and r.randf() < .30 or q == 13 and r.randf() < .04: var h := soil(p.x, p.y); if h > 2.0 and road(p.x, p.y, 1.5).is_empty(): put.call("shrub" if r.randf() < .6 else "lavender", Transform3D(Basis(Vector3.UP, r.randf() * TAU) * Basis.from_scale(Vector3.ONE * r.randf_range(.7, 1.5)), Vector3(p.x, h, p.y)), Color.WHITE)
		elif q == 9 and r.randf() < .02: tree.call(p, r.randf_range(.7, 1.1))
		elif q < 4 and r.randf() < .006: tree.call(p, r.randf_range(1.4, 2.0))
const REACH := {hedge = 0.0, shrub = 130.0, lavender = 70.0}
func _show(k: Vector2i, o: Array) -> void:
	if o.is_empty(): sq[k] = null; return
	var n := Node3D.new(); n.position = Vector3(k.x * SQ, 0, k.y * SQ); add_child(n); sq[k] = n; var l := [o[0]]; for m: MK in [o[1], o[2], o[3]]: l.append([m.V, m.N, m.C, m.U, m.U2, m.I])
	var mi := MeshInstance3D.new(); mi.mesh = _mesh(l, [Mats.named("soil"), Mats.named("ground"), Mats.toon(0.0), Mats.named("brook")]); n.add_child(mi)
	for nm in o[4]:
		var rows: Array = o[4][nm]; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = Kit.reaching(nm, REACH.get(nm, 0.0)); mm.instance_count = rows.size()
		for i in rows.size(): var x: Transform3D = rows[i][0]; x.origin -= n.position; mm.set_instance_transform(i, x); mm.set_instance_custom_data(i, Color(1, 1, 1, rows[i][2]))
		var q := MultiMeshInstance3D.new(); q.multimesh = mm; n.add_child(q); if nm != "tree_a" and nm != "tree_b": q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var body := StaticBody3D.new(); body.collision_layer = 1; n.add_child(body)
	for s in o[5]: var c := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = s[1]; c.shape = b; c.position = s[0] - n.position; c.rotation.y = s[2]; body.add_child(c)
	_stand(n, o[6], body)
