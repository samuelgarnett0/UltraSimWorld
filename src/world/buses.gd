class_name Buses
extends Node3D
## The Gull Line. One bus that turns up when the timetable says, wherever you are waiting: comes round the corner, pulls in, opens its doors and goes again.
## Get on and the map opens; pick a stop, and you watch the town go by from a window seat.
const FARE := 2.2; const LANE := 1.05; const PULL := 2.52; const TOP := 9.5
const WIN := [[-2.62, -1.02], [-.90, .70], [.82, 2.42], [2.54, 4.10]]; const OFF := [[-3.92, -2.74], [-2.62, -1.02], [-.90, .70], [.82, 2.42], [2.54, 4.10]]
const SEAT := Vector3(-.98, .40, .25)
var w: World; var stops := [] # {p the kerb by the door, out, d which way the bus faces, nm, e [node behind, node ahead], bay where the middle of the bus stands}
var b: Node3D; var body: AnimatableBody3D; var nose: Node3D; var tail: Node3D; var crew := []
var st := "off"; var at := -1; var way := PackedVector3Array(); var cum := PackedFloat32Array(); var s := 0.0; var v := 0.0; var t := 0.0; var goal := 0.0; var rear := Vector3.ZERO; var door := 0.0; var door_to := 0.0; var kept := false; var bob := 0.0; var honk := 0.0
var film: Control; var pull := PULL # how far out from the middle of the road it stops

# ------------------------------------------------------------ the bus
static var _glass: StandardMaterial3D
static func model() -> Node3D:
	var n := Node3D.new(); var sh := Node3D.new(); sh.name = "body"; n.add_child(sh); var m := MeshInstance3D.new(); m.mesh = Street.mesh("bus", "bus"); m.material_override = Mats.named("street"); sh.add_child(m); m.name = "shell"
	if _glass == null: _glass = StandardMaterial3D.new(); _glass.albedo_color = Color(.55, .75, .86, .20); _glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; _glass.cull_mode = BaseMaterial3D.CULL_DISABLED; _glass.vertex_color_use_as_albedo = true
	var g := MK.new(); var hi := Color(1.5, 1.4, 1.3); var lo := Color(.8, .9, 1.0)
	for sd: float in [-1.0, 1.0]:
		for q in (WIN if sd < 0 else OFF): _pane(g, [Vector3(sd * 1.232, 1.14, q[0]), Vector3(sd * 1.232, 1.14, q[1]), Vector3(sd * 1.232, 2.32, q[1]), Vector3(sd * 1.232, 2.32, q[0])])
	_pane(g, [Vector3(-1.02, 1.06, -4.97), Vector3(1.02, 1.06, -4.97), Vector3(1.02, 2.40, -4.865), Vector3(-1.02, 2.40, -4.865)]); _pane(g, [Vector3(-.80, 1.14, 4.975), Vector3(.80, 1.14, 4.975), Vector3(.80, 2.32, 4.94), Vector3(-.80, 2.32, 4.94)])
	var gm := MeshInstance3D.new(); gm.mesh = g.commit(_glass); gm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sh.add_child(gm); gm.name = "glass"
	for i in 2: # two leaves, meeting in the middle of the doorway
		var h := Node3D.new(); h.name = "leaf%d" % i; h.position = Vector3(-1.225, .36, -4.10 if i == 0 else -2.94); var lf := MeshInstance3D.new(); lf.mesh = Street.mesh("bus", "leaf"); lf.material_override = Mats.named("street"); if i == 1: lf.rotation.y = PI
		var pg := MK.new(); _pane(pg, [Vector3(0, .98, .05), Vector3(0, .98, .54), Vector3(0, 1.92, .54), Vector3(0, 1.92, .05)]); _pane(pg, [Vector3(0, .16, .05), Vector3(0, .16, .54), Vector3(0, .92, .54), Vector3(0, .92, .05)]); var pm := MeshInstance3D.new(); pm.mesh = pg.commit(_glass); lf.add_child(pm); h.add_child(lf); sh.add_child(h)
	for i in 4:
		var x := MeshInstance3D.new(); x.mesh = Street.mesh("bus", "wheel"); x.material_override = Mats.named("street"); x.name = "wheel%d" % i; x.position = Vector3(1.150 if i % 2 == 0 else -1.150, .49, -2.25 if i < 2 else 2.75); x.rotation.y = 0.0 if i % 2 == 0 else PI; n.add_child(x)
	var words := func(tx: String, p: Vector3, ry: float, h: float, c: Color, f: Font) -> void: var l := Label3D.new(); l.text = tx; l.font = f; l.font_size = 64; l.pixel_size = h / 64.0; l.position = p; l.rotation.y = ry; l.modulate = c; l.outline_size = 0; l.shaded = false; l.visibility_range_end = 60.0; sh.add_child(l)
	var amber := Color("ffb03a"); words.call("1  TOWN LOOP", Vector3(0, 2.56, -4.955), PI, .24, amber, UI.F_BOLD); words.call("1  TOWN LOOP", Vector3(-1.268, 2.56, -.10), -PI / 2, .17, amber, UI.F_BOLD); words.call("1", Vector3(0, 2.56, 4.99), 0.0, .24, amber, UI.F_BOLD)
	words.call("GULL LINE", Vector3(-1.262, .90, .2), -PI / 2, .30, Color("f1ede0"), UI.F_TITLE); words.call("GULL LINE", Vector3(1.262, .90, -.6), PI / 2, .30, Color("f1ede0"), UI.F_TITLE); words.call("GU11 LNE", Vector3(0, .56, -5.063), PI, .10, Color("1a1a1a"), UI.F_BOLD); words.call("GU11 LNE", Vector3(0, .56, 5.02), 0.0, .10, Color("1a1a1a"), UI.F_BOLD)
	return n
static func _pane(g: MK, q: Array) -> void: g.quad(q[0], q[1], q[2], q[3], Color.WHITE)
static func leaves(n: Node3D, k: float) -> void: # 0 shut, 1 folded back against the sides
	for i in 2: var h: Node3D = n.get_node("body/leaf%d" % i); h.rotation.y = (1.0 if i == 0 else -1.0) * k * 1.48; h.position.x = -1.225 + k * .06

# ------------------------------------------------------------ stops
func setup(world: World) -> void:
	w = world; var T := w.town; var used := {}
	for q in T.stops:
		var out: Vector3 = q[1]; var d := Vector3(out.z, 0, -out.x); var kerb: Vector3 = q[0] + out * .62 + d * 3.3; var e := _edge(kerb, d); if e.is_empty(): continue
		var bay := kerb - d * 3.52 + out * (Town.HW - PULL); bay.y = Town.height(bay.x, bay.z); stops.append({p = Vector3(kerb.x, Town.height(kerb.x - out.x * .5, kerb.z - out.z * .5), kerb.z), out = out, d = d, nm = _name(q[0], out, used), e = e, bay = bay, sh = q[0] - out * Town.BACK})
		var f := MeshInstance3D.new(); f.mesh = Street.mesh("bus", "flag"); f.material_override = Mats.named("street"); f.transform = Transform3D(Basis(Vector3.UP, atan2(-out.x, -out.z)), stops[-1].p - out * .42 + d * 1.35); f.visibility_range_end = 90.0; add_child(f)
		var l := Label3D.new(); l.text = str(stops[-1].nm).to_upper(); l.font = UI.F_BOLD; l.font_size = 56; l.pixel_size = .0026; l.outline_size = 0; l.modulate = Color("eef4f4"); l.visibility_range_end = 38.0; var X := T.out_xf(stops[-1].sh, out); l.transform = X * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 2.42, -.700)); add_child(l)
	b = model(); add_child(b); b.visible = false; body = AnimatableBody3D.new(); body.sync_to_physics = false; body.collision_layer = 2; body.collision_mask = 0; var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(2.5, 2.8, 10.0); cs.shape = bx; cs.position.y = 1.6; body.add_child(cs); add_child(body); body.position.y = -90
	nose = Node3D.new(); nose.position.z = -3.6; b.add_child(nose); tail = Node3D.new(); tail.position.z = 3.6; b.add_child(tail)
func _edge(p: Vector3, d: Vector3, strict := true) -> Array: # which stretch of road this is, in the direction the bus will be going
	var T := w.town; var best := []; var bd := 7.0
	for i in T.nodes.size():
		for j: int in T.tadj[i]:
			var A: Vector3 = T.nodes[i]; var B: Vector3 = T.nodes[j]; var u := B - A; u.y = 0; if u.normalized().dot(d) < .97: continue
			var q := Geometry3D.get_closest_point_to_segment(p, A, B); var x := Vector2(q.x - p.x, q.z - p.z).length(); if x < bd and (not strict or (q.distance_to(A) > 16.0 and q.distance_to(B) > 12.0)): bd = x; best = [i, j]
	return _edge(p, d, false) if best.is_empty() and strict else best # the sea front is made of short stretches
func _name(p: Vector3, out: Vector3, used: Dictionary) -> String:
	var T := w.town; var best := ""; var bd := 62.0
	for id in T.places: if id != "clock" and TownMap.KIND.has(id): var x: float = T.places[id].pos.distance_to(p); var k: String = str(T.places[id].name).trim_prefix("Flat 2B, "); if x < bd and not used.has(k): bd = x; best = k
	if best != "": pass
	else: # no landmark: the road, and the one it is nearest to crossing
		best = T.street_at(p); p = Bend.un(p); var c := ""; var cd := 999.0; var ns := best in Town.NS_N or best in Portland.NS; var L: Array = (Town.ZS if ns else Town.XS); var N: Array = (Town.EW_N if ns else Town.NS_N)
		if p.z > 340.0: L = Portland.PZ if ns else Portland.PX; N = Portland.EW if ns else Portland.NS
		elif p.z > 200.0 and ns == false: L = [-200.0, -100.0, 90.0]; N = [Town.NS_N[1], Town.NS_N[2], Town.NS_N[4]]
		for i in L.size(): var x := absf((p.z if ns else p.x) - L[i]); if x < cd and N[i] != best: cd = x; c = N[i]
		if c != "": best += " by " + c
	var n := best; var c2 := 2
	while used.has(n): n = "%s (%s)" % [best, "ABCDEFGH"[c2 - 1]]; c2 += 1
	used[n] = true; return n
static func bay_clear(T: Town, p: Vector3) -> bool: # parked cars keep out of the bus stop
	for q in T.stops:
		var out: Vector3 = q[1]; var d := Vector3(out.z, 0, -out.x); var r: Vector3 = p - q[0]; if absf(r.dot(out)) < 5.0 and r.dot(d) > -14.0 and r.dot(d) < 9.0: return false
	return true
func near(p: Vector3, r := 3.4) -> int: ## the stop you are standing at
	for i in stops.size(): if stops[i].p.distance_to(p) < r or stops[i].sh.distance_to(p) < r: return i
	return -1

# ------------------------------------------------------------ the timetable: twice an hour by day, hourly in the evening, and a late one on Friday and Saturday
static func runs(m: float, day: int) -> bool: # is there a service at this minute of this day?
	var h := fposmod(m, 1440.0) / 60.0; var wk := int(day + floorf(m / 1440.0)) % 7
	return h >= 6.0 and h < 23.5 or (h < 2.0 and wk in [5, 6])
func times(i: int, n := 4) -> Array: ## minutes from midnight today, the next few
	var o := []; var m := floorf(G.s.min / 30.0) * 30.0 - 30.0 + float(i * 7 % 30)
	for q in 120:
		m += 30.0; if m < G.s.min - .5 or not runs(m, int(G.s.day)): continue
		if (fposmod(m, 1440.0) >= 1140.0 or fposmod(m, 1440.0) < 300.0) and int(m / 30.0) % 2 == 1: continue
		o.append(m); if o.size() >= n: break
	return o
func due(i: int) -> float: var l := times(i, 1); return 9999.0 if l.is_empty() else l[0] - G.s.min
static func hm(m: float) -> String: return "%02d:%02d" % [int(fposmod(m, 1440.0) / 60.0), int(fposmod(m, 60.0))]

# ------------------------------------------------------------ the road
func _star(a: int, z: int, not_a: Array, not_z: Array) -> Array: ## the way from one junction to another without turning round in the road
	var m := Gps._map(w.town, true); var cut := []
	for q in [not_a, not_z]: if m.are_points_connected(q[0], q[1]): m.disconnect_points(q[0], q[1]); cut.append(q)
	var o := Array(m.get_id_path(a, z)); for q in cut: m.connect_points(q[0], q[1])
	return o if not o.is_empty() or a == z else _round(not_a[0], a, z, not_z[1])
func _round(from_: int, a: int, z: int, to: int) -> Array: ## the stop across the road: round the block and back down the other side, never about-turn in the street
	var N := w.town.nodes; var T := w.town.tadj; var open := [[0.0, from_, a]]; var cost := {Vector2i(from_, a): 0.0}; var prev := {}; var n := 0
	while not open.is_empty() and n < 6000:
		n += 1; var e: Array = open.pop_back(); var k := Vector2i(e[1], e[2]); if -float(e[0]) > cost[k] + .01: continue
		if k.y == z and k.x != to:
			var o := []; while prev.has(k): o.push_front(k.y); k = prev[k]
			o.push_front(a); return o
		for j: int in T[k.y]:
			if j == k.x and T[k.y].size() > 1: continue
			var q := Vector2i(k.y, j); var c: float = cost[k] + N[k.y].distance_to(N[j]) + (200.0 if j == k.x else 0.0); if c >= float(cost.get(q, 1e9)): continue
			cost[q] = c; prev[q] = k; var x := [-c, k.y, j]; open.insert(open.bsearch_custom(x, func(p, r): return p[0] < r[0]), x)
	return []
func _lay(pts: Array, from_kerb: bool, to_kerb: bool) -> void: ## a line along the left of the road, round the corners, in to the kerb at a stop
	var P := []; for q in pts: if P.is_empty() or (P[-1] as Vector3).distance_to(q) > .5: P.append(q)
	var o := PackedVector3Array(); var L := []
	for i in range(1, P.size()): var u: Vector3 = P[i] - P[i - 1]; u.y = 0; u = u.normalized(); L.append([P[i - 1] + Vector3(u.z, 0, -u.x) * LANE, u, P[i] + Vector3(u.z, 0, -u.x) * LANE])
	o.append(L[0][0])
	for i in L.size():
		if i + 1 < L.size():
			var d1: Vector3 = L[i][1]; var d2: Vector3 = L[i + 1][1]; var c: float = d1.x * d2.z - d1.z * d2.x
			if absf(c) < .05: o.append(L[i][2]); continue
			var r: Vector3 = L[i + 1][0] - L[i][0]; var X: Vector3 = L[i][0] + d1 * ((r.x * d2.z - r.z * d2.x) / c)
			if d1.dot(d2) > .86 or (X - o[-1]).dot(d1) < 1.6: o.append((L[i][2] + L[i + 1][0]) * .5); continue # the road only curves: two lines that nearly agree cross miles away, or behind the bus
			var R := clampf((X - o[-1]).dot(d1) * .95, 1.5, 6.5 if c < 0 else 8.0) # left turns are tight, and a stop can be close to the corner
			for q in 11: var u := q / 10.0; o.append((X - d1 * R).lerp(X, u).lerp(X.lerp(X + d2 * R, u), u))
		else: o.append(L[i][2])
	var f := PackedVector3Array([o[0]])
	for i in range(1, o.size()): # a point every metre, so the pull in and out can be smooth
		var a := o[i - 1]; var z := o[i]; var n := maxi(1, ceili(a.distance_to(z))); for q in range(1, n + 1): f.append(a.lerp(z, float(q) / n))
	cum = PackedFloat32Array([0.0]); for i in range(1, f.size()): cum.append(cum[-1] + f[i].distance_to(f[i - 1]))
	var tot := cum[-1]; var g := f.duplicate()
	for i in f.size():
		var u: Vector3 = f[mini(i + 1, f.size() - 1)] - f[maxi(i - 1, 0)]; u.y = 0; u = u.normalized(); var k := 0.0
		if from_kerb: k = maxf(k, 1.0 - smoothstep(2.0, 16.0, cum[i]))
		if to_kerb: k = maxf(k, smoothstep(tot - 19.0, tot - 5.0, cum[i]))
		g[i] += Vector3(u.z, 0, -u.x) * (pull - LANE) * k
	for n in 5: var h := g.duplicate(); for i in range(1, g.size() - 1): g[i] = (h[i - 1] + h[i] * 2.0 + h[i + 1]) * .25 # no kinks
	way = g; cum = PackedFloat32Array([0.0]); for i in range(1, way.size()): cum.append(cum[-1] + way[i].distance_to(way[i - 1]))
	s = 0.0
func _pt(x: float) -> Vector3:
	x = clampf(x, 0.0, cum[-1]); var i := clampi(cum.bsearch(x), 1, way.size() - 1); return way[i - 1].lerp(way[i], (x - cum[i - 1]) / maxf(.001, cum[i] - cum[i - 1]))
func _road(i: int, side := 0.0) -> Vector3: var q: Dictionary = stops[i]; return q.bay - q.out * 0.0 + q.out * pull + q.d * side # the middle of the road beside a stop
func _put(x: float, snap := false) -> void: # the front axle is on the line, the back one follows it
	s = x; var F := _pt(s); if snap: rear = F - (_pt(minf(s + 1.0, cum[-1])) - _pt(maxf(s - 1.0, 0.0))).normalized() * 5.0; if s < 5.0: var u := (_pt(2.0) - _pt(0.0)).normalized(); rear = F - u * 5.0
	var h := F - rear; h.y = 0; h = h.normalized(); rear = F - h * 5.0; var c := F - h * 2.25; F.y = Town.height(F.x, F.z); rear.y = F.y; c.y = Town.height(c.x, c.z); b.global_position = c; b.rotation = Vector3(Hill.nose(c, h, 3.0), atan2(-h.x, -h.z), 0); body.global_transform = b.global_transform; for q in [nose, b, tail]: q.set_meta("v", v)
## Which way the road goes on from here: every node until it has gone this far. Straight on where there's a choice, unless told otherwise
func _along(a: int, b: int, far: float, back := false) -> Array:
	var T := w.town; var o := []; var d := 0.0
	while d < far and o.size() < 60:
		var u: Vector3 = (T.nodes[b] - T.nodes[a]).normalized(); var best := -1; var bk := -9.0
		for j: int in (T.adj[b] if back else T.tadj[b]):
			if j == a or (back and not T.tadj[j].has(b)): continue
			var k := u.dot((T.nodes[j] - T.nodes[b]).normalized()) + randf() * .3 * float(T.adj[b].size() > 2); if k > bk: bk = k; best = j
		if best < 0: break
		d += T.nodes[b].distance_to(T.nodes[best]); a = b; b = best; o.append(T.nodes[b])
	return o
func arrive_way(i: int) -> void:
	var q: Dictionary = stops[i]; var z: int = q.e[0]; var pts := _along(q.e[1], z, 46.0, true); pts.reverse()
	if (_road(i, 2.25) - w.town.nodes[z]).dot(q.d) > 4.0: pts.append(w.town.nodes[z])
	_trim(pts, i); pts.append(_road(i, -6.0)); pts.append(_road(i, 2.25)); _lay(pts, false, true)
func _trim(pts: Array, i: int, keep := 0) -> void: ## corners of the road that are level with the stop or past it are not on the way to it
	while pts.size() > keep and (_road(i, -6.0) - (pts[-1] as Vector3)).dot(stops[i].d) < 4.0 and _road(i, 0.0).distance_to(pts[-1]) < 24.0: pts.pop_back()
func _off_from(i: int, l: Array) -> Array: ## straight off the stop first, and then on from the first corner that is properly ahead
	while not l.is_empty() and ((l[0] as Vector3) - _road(i, 9.0)).dot(stops[i].d) < 4.0 and _road(i, 0.0).distance_to(l[0]) < 24.0: l.pop_front()
	return [_road(i, 2.25), _road(i, 9.0)] + l
func leave_way(i: int) -> void:
	var q: Dictionary = stops[i]; _lay(_off_from(i, [w.town.nodes[q.e[1]]] + _along(q.e[0], q.e[1], 650.0)), true, false)
func ride_way(i: int, j: int) -> void: ## the whole journey between two stops
	var a: Dictionary = stops[i]; var z: Dictionary = stops[j]; var pts := []
	if a.e == z.e and (z.bay - a.bay).dot(a.d) > 12.0: pass
	else: for n in _star(a.e[1], z.e[0], [a.e[0], a.e[1]], [z.e[0], z.e[1]]): pts.append(w.town.nodes[n])
	pts = _off_from(i, pts); _trim(pts, j, 2); pts.append(_road(j, -6.0)); pts.append(_road(j, 2.25)); _lay(pts, true, true)
func mins(i: int, j: int) -> float: ride_way(i, j); return ceilf(3.0 + cum[-1] / 26.0)

# ------------------------------------------------------------ every frame
func tick(dt: float, p: Vector3) -> void:
	if film: return
	door = move_toward(door, door_to, dt * 1.6); leaves(b, smoothstep(0, 1, door)); honk -= dt
	match st:
		"off":
			t -= dt; if t > 0.0 or w.inside: return
			t = .5; var i := -1; var bd := 105.0; for q in stops.size(): var d: float = stops[q].p.distance_to(p); if d < bd: bd = d; i = q
			if i < 0 or due(i) > 13.0 or due(i) < 4.0: return
			at = i; arrive_way(i); _put(0.0, true); v = TOP * .8; _show(true); st = "come"; goal = cum[-1]; kept = false; _faces()
		"come":
			_go(dt, goal)
			if goal - s < .05: v = 0.0; st = "stand"; t = 13.0; door_to = 1.0; if p.distance_to(b.global_position) < 40.0: Au.play("hiss", 1.05, -8)
		"stand":
			t -= dt
			if t < 0.0 and not kept and stops[at].p.distance_to(p) < 24.0 and not w.inside: kept = true; t = 6.0; Au.play("horn", 1.25, -14) # the driver has seen you coming
			if t < 0.0: door_to = 0.0; if door <= 0.0: leave_way(at); _put(0.0, true); st = "go"; if p.distance_to(b.global_position) < 40.0: Au.play("hiss", .9, -10)
		"go":
			_go(dt, 9999.0); var d := p.distance_to(b.global_position)
			if s >= cum[-1] - .5 and d > 60.0 and not w.cam.is_position_in_frustum(b.global_position) or d > 210.0 or (d > 130.0 and not w.cam.is_position_in_frustum(b.global_position)): _show(false); st = "off"; t = 6.0
	if st in ["come", "go"] and v > 2.6 and w.player.car == null and not w.inside: # it is a bus
		var l := b.global_transform.affine_inverse() * p; if absf(l.x) < 1.3 and absf(l.z) < 5.1 and absf(l.y) < 2.0: w.player.struck((-b.global_basis.z + b.global_basis.x * signf(l.x) * .6).normalized(), v); v *= .3; Au.play("thud", .8, 2)
func _show(on: bool) -> void:
	b.visible = on; if not on: body.global_position.y = -90.0
	for h in crew: h.visible = on
func _blocked() -> float: # how far to the first thing in the way
	var f := -b.global_basis.z; var o := b.global_position + f * 5.0; var best := 99.0; var l: Array = w.cars + w.pcars + w.parked + [w.player.car if w.player.car else w.player]; if w.my_car: l.append(w.my_car)
	for q in l:
		if not q.visible: continue
		var r: Vector3 = q.global_position - o; var a := r.dot(f); if a > -.5 and a < 22.0 and absf(r.dot(b.global_basis.x)) < (1.75 if q is Car else 1.55) and absf(r.y) < 2.5: best = minf(best, a - (2.4 if q is Car else .6))
	for q in w.peds: if q.visible: var r: Vector3 = q.global_position - o; var a := r.dot(f); if a > -.3 and a < 12.0 and absf(r.dot(b.global_basis.x)) < 1.4: best = minf(best, a - .8)
	return best
func _go(dt: float, end: float) -> void:
	var free := _blocked(); var bend := absf(angle_difference(b.rotation.y, atan2(-(_pt(s + 7.0) - _pt(s)).x, -(_pt(s + 7.0) - _pt(s)).z))); var want := lerpf(TOP, 4.2, smoothstep(.06, .5, bend)); want = minf(want, sqrt(maxf(0.0, 2.0 * 1.7 * (end - s))) + .04); want = minf(want, sqrt(maxf(0.0, 2.0 * 3.0 * (free - 1.2))))
	if free < 3.0 and v < .4 and honk <= 0.0: honk = 6.0; Au.play("horn", .8, -6) if w.outside_pos().distance_to(b.global_position) < 40.0 else null
	v = move_toward(v, want, dt * (1.5 if want > v else (2.4 if free > 9.0 else 7.0))); _put(minf(s + v * dt, end)); _roll(dt)
func _roll(dt: float) -> void:
	bob += dt * v; var bd: Node3D = b.get_node("body"); bd.position.y = sin(bob * .9) * .006 * minf(v, 6.0) / 6.0 + sin(bob * 2.3) * .003 * minf(v, 6.0) / 6.0; bd.rotation.z = lerpf(bd.rotation.z, sin(bob * .37) * .004, dt * 3.0)
	for i in 4: var x: Node3D = b.get_node("wheel%d" % i); x.rotate_object_local(Vector3.RIGHT, -v * dt / .49 * (1.0 if i % 2 == 0 else -1.0))
func heard(p: Vector3) -> Array:
	if not b.visible: return [0.0, 1.0]
	var k := clampf(1.0 - p.distance_to(b.global_position) / 55.0, 0, 1); return [k * k * (.16 + .30 * v / TOP), .62 + v / TOP * .45]
func blockers() -> Array: return [nose, b, tail] if b.visible else []
func _faces() -> void: # a driver, and a few people who got on earlier
	if crew.is_empty():
		var r := RandomNumberGenerator.new(); r.randomize(); var on := b.get_node("body")
		for q in [[Vector3(.66, .30, -3.42), "drive"], [Vector3(.98, .40, 1.05), "sit"], [Vector3(-.52, .40, 1.85), "sit"], [Vector3(.52, .40, -1.35), "sit"]]: var h := Human.make(Look.random(r), 1); h.close_ok = false; on.add_child(h); h.position = q[0]; h.play(q[1]); crew.append(h)
	else: for i in range(1, crew.size()): crew[i].visible = randf() < .8

# ------------------------------------------------------------ you, getting on
func nearby() -> int: ## the stop he'd walk to
	var p := w.outside_pos(); var b0 := -1
	for i in stops.size(): if b0 < 0 or (stops[i].p as Vector3).distance_to(p) < (stops[b0].p as Vector3).distance_to(p): b0 = i
	return b0
func next_word() -> String:
	var i := nearby(); if i < 0: return ""
	var l := times(i, 1); return "%s at %s" % [stops[i].nm, hm(l[0])] if not l.is_empty() else "No more tonight"
func app() -> void: ## the whole timetable, nearest stop first; tap one to be walked to it
	while true:
		var p := w.outside_pos(); var ks := range(stops.size()); ks.sort_custom(func(x, y): return (stops[x].p as Vector3).distance_to(p) < (stops[y].p as Vector3).distance_to(p))
		var it := ks.map(func(i): var l := times(i, 3); return {t = (stops[i].nm as String).to_upper(), right = hm(l[0]) if not l.is_empty() else "", sub = ("%d min walk. " % maxi(1, roundi((stops[i].p as Vector3).distance_to(p) / 80.0))) + ("Then %s" % ", ".join(l.slice(1).map(func(m): return hm(m))) if l.size() > 1 else "Nothing more tonight"), hot = UI.ACID})
		var late := not runs(G.s.min + 60.0, int(G.s.day)); var j := await UI.menu("Gull Line", it, {hue = UI.BLUE, sub = "The Town Loop, %s a ride. %s" % [G.gbp(FARE), "Last buses about now. After that it's a walk home in the dark" if late and G.h() > 21.0 else "Half-hourly by day, hourly after seven"]}); if j < 0: return
		var i: int = ks[j]; var o := await UI.menu(stops[i].nm, [{t = "TAKE ME THERE", sub = "Mark it on the map"}, {t = "SEE THE ROUTE", sub = "%d stops round the town" % stops.size()}], {hue = UI.BLUE, w = .5, sub = "Next: %s" % ", ".join(times(i, 5).map(func(m): return hm(m)))})
		if o == 0: G.s.flags.wp = [stops[i].p.x, stops[i].p.z]; G.s.flags.gps = "own"; UI.toast("Marked on your map.", UI.TEAL); return
		elif o == 1: await MapView.pick(w, stops, i, true)
func stop_menu(i: int) -> void: ## the timetable on the post
	var q: Dictionary = stops[i]; var l := times(i, 4)
	if l.is_empty(): await UI.note(q.nm, "No more buses tonight. The first one in the morning is at %s." % hm(360.0 + float(i * 7 % 30)), UI.BLUE); return
	var n := int(l[0] - G.s.min); var here := st in ["come", "stand"] and at == i; var o := await UI.menu(q.nm, [{t = "WAIT HERE", sub = "It's just pulling in" if here else "It's due at %s, in %d minute%s" % [hm(l[0]), n, "" if n == 1 else "s"], col = UI.ACID}, {t = "SEE WHERE IT GOES", sub = "%d stops round the town" % stops.size()}], {w = .52, hue = UI.BLUE, sub = "Gull Line 1, the Town Loop. %s a ride." % G.gbp(FARE), info = "Next buses: %s." % ", ".join(l.map(func(m): return hm(m)))})
	if o == 1: await MapView.pick(w, stops, i, true); return
	if o != 0 or here: return
	var skip: float = l[0] - G.s.min - 9.0; if skip > 1.5: await UI.pass_time("Waiting for the bus", skip, {})
	st = "off"; t = 0.0; w.fill_streets(); w.bark(w.player, "Here it comes.", 2.0)
func can_board(p: Vector3) -> bool: return st == "stand" and door > .6 and at >= 0 and (stops[at].p as Vector3).distance_to(p) < 3.6
func board() -> void: ## up the step, tap the map, sit down, watch the town go by
	if st != "stand": return
	st = "held"; w.player.h.flex.feet = false; var i := at; var q: Dictionary = stops[i]; var p := w.player; var kerb := sill(i, .60); p.collision_layer = 0; p.collision_mask = 0; await w.steps(kerb, clampf(p.global_position.distance_to(kerb) / 1.7, .2, 1.6)); var step := b.global_transform * Vector3(-.66, .36, -3.52)
	p.rotation.y = atan2(-q.out.x, -q.out.z); p.h.hold(""); p.h.play("aboard", 1.0, true); await get_tree().create_timer(1.46).timeout; p.global_position = step; p.h.play("idle", 1.0, true); Au.play("blip", 1.1, -6)
	Crumbs.drop("choosing a bus stop on the map"); var j: int = await MapView.pick(w, stops, i)
	if j >= 0 and not G.pay(FARE): await UI.talk("DRIVER", ["%s, mate. No? Then it's a nice evening for a walk." % G.gbp(FARE) if G.h() > 17.0 else "%s. No? Lovely day for a walk, then." % G.gbp(FARE)], {col = UI.BLUE}); j = -1
	if j < 0: await _off(i); st = "stand"; t = 4.0; kept = true; return
	await ride(i, j)
func sill(i: int, past: float) -> Vector3: ## this far out of the front door from its step, on the pavement
	var o: Vector3 = stops[i].out; var e := b.global_transform * Vector3(-1.22, 0, -3.52); e -= o * past; e.y = Town.height(stops[i].p.x - o.x * .4, stops[i].p.z - o.z * .4); return e
func _off(i: int) -> void: ## a foot to the sill, down over the gap to the kerb, then clear of the doors
	var q: Dictionary = stops[i]; var p := w.player; var h := p.h; h.flex.stop(); h.flex.feet = false; p.scale = Vector3.ONE; p.rotation = Vector3(0, atan2(q.out.x, q.out.z), 0); p.global_position = sill(i, .60); p.visible = true; h.hold(""); h.play("alight", 1.0, true)
	if film: # a low look along the side of the bus
		var e := _spot([p.global_position - q.out * 1.5 + q.d * 3.1, p.global_position - q.out * 2.3 + q.d * 2.4, p.global_position - q.out * 2.4 - q.d * 2.6], 1.15, p.global_position); cam = [Transform3D(Basis.looking_at(p.global_position + Vector3(0, .95, 0) + q.out * .35 - e), e), 44.0]
	var tm := 0.0; var heard := false
	while tm < 1.62: await get_tree().process_frame; tm += get_process_delta_time(); heard = _foot(heard, tm > .92)
	h.play("idle"); h.flex.feet = true
	if film: await _cut(); cam = []; _open_cut()
	w.cam_hard = Callable(); w.cam_over = null; p.collision_layer = 2; p.collision_mask = 3; w.cam_yaw = atan2(q.out.x, q.out.z) + .5; var to: Vector3 = p.global_position - q.out * 1.0; await w.steps(to, .75); to.y = Town.height(to.x, to.z); w.place(to)
func _foot(was: bool, now: bool) -> bool:
	if now and not was: Au.play("step", .9, -3)
	return was or now

var skip_ := false; var cam := []; var whole := false # tests: play the film through even with nobody watching
func _view() -> Array: return cam
func ride(i: int, j: int) -> void:
	var p := w.player; film = Control.new(); film.set_meta("film", true); film.mouse_filter = Control.MOUSE_FILTER_STOP; UI._open(film); skip_ = false; film.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: skip_ = true)
	film.draw.connect(func(): var z := film.size; film.draw_rect(Rect2(0, 0, z.x, z.y * .085), Color.BLACK); film.draw_rect(Rect2(0, z.y * .915, z.x, z.y * .085 + 1), Color.BLACK); film.draw_string(UI.F_BOLD, Vector2(z.x - 190 - UI.margin(), z.y - 18), "TAP TO SKIP", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 1, 1, .6)))
	var m := mins(i, j); var len_ := cum[-1]; var A: Dictionary = stops[i]; var Z: Dictionary = stops[j]; var bd: Node3D = b.get_node("body"); var fast := (not UI.auto.is_empty() or DisplayServer.get_name() == "headless") and not whole
	Crumbs.drop("on the bus, setting off"); w.cam_hard = _view; _faces(); for q in w.cars: if q.mode == "traffic" and q.global_position.distance_to(b.global_position) < 34.0: w._garage(w.cars.find(q))
	# 1. from the pavement across the road: doors shut, away it goes
	_put(0.0, true); v = 0.0; _seat(); var e0 := _spot([A.bay + A.out * 7.3 + A.d * 9.0, A.bay + A.out * 7.6 + A.d * 6.5, A.bay + A.out * 7.3 + A.d * 12.0, A.bay + A.out * 6.0 + A.d * 10.0], 1.45, A.bay); var d := 0.0; door_to = 0.0; Au.play("hiss", .9, -8)
	while d < 4.2 and not skip_ and not fast:
		var dt := await _beat(); d += dt; if door <= 0.0: v = move_toward(v, 7.5, dt * 1.9); _put(s + v * dt)
		cam = [Transform3D(Basis.looking_at(b.global_position + Vector3(0, 1.45, 0) - e0), e0), 46.0]
	if not skip_ and not fast: await _cut()
	Crumbs.drop("on the bus, riding"); G.advance(m); w.refresh(); door = 0.0; leaves(b, 0.0)
	# 2. him by the window, and the town going past it
	if not skip_ and not fast:
		_put(clampf(len_ * .30, 8.0, maxf(8.0, len_ - 60.0)), true); _seat(); w.fill_streets(); _open_cut(); d = 0.0; v = 8.6; var two := false
		while d < 11.0 and not skip_ and s < len_ - 20.0:
			var dt := await _beat(); d += dt; var bend := absf(angle_difference(b.rotation.y, atan2(-(_pt(s + 7.0) - _pt(s)).x, -(_pt(s + 7.0) - _pt(s)).z))); v = move_toward(v, lerpf(8.8, 4.6, smoothstep(.06, .5, bend)), dt * 3.0); _put(s + v * dt); _seat(); var X := bd.global_transform; var sway := Vector3(sin(d * 1.7) * .006, sin(d * 2.9) * .005, 0)
			if d < 6.2: var a := Vector3(-.34, 1.68, -.74) + sway + Vector3(-.012, 0, .014) * d; cam = [X * Transform3D(Basis.looking_at(Vector3(-1.06, 1.47, .26) - a), a), 50.0] # from the seat in front
			else: var a := Vector3(-.30, 1.86, 1.22) + sway + Vector3(0, -.01, -.02) * d; cam = [X * Transform3D(Basis.looking_at(Vector3(-1.62, 1.42, -.9) - a), a), 54.0]; if not two: two = true # over his shoulder, out of the window
		if not skip_: await _cut()
	Crumbs.drop("on the bus, pulling in") # 3. pulling in where he asked for
	_put(maxf(0.0, len_ - (27.0 if not fast and not skip_ else 0.0)), true); _seat(); w.fill_streets(); TownMap.mark(Z.p, 60.0); var e1 := _spot([Z.p - Z.out * 1.55 + Z.d * 6.4, Z.p - Z.out * 1.2 + Z.d * 4.6, Z.p - Z.out * 1.9 + Z.d * 8.0, Z.p + Z.out * 1.0 + Z.d * 9.0], 1.6, Z.bay); cam = [Transform3D(Basis.looking_at(Z.bay + Vector3(0, 1.35, 0) + Z.d * 2.0 - e1), e1), 50.0]; if not fast: _open_cut()
	v = 7.6; at = j
	while cum[-1] - s > .06 and not fast:
		var dt := await _beat(); v = minf(v, sqrt(maxf(0.0, 2.0 * 1.35 * (cum[-1] - s))) + .05); _put(minf(s + v * dt, cum[-1])); _seat()
	_put(cum[-1], true); v = 0.0; door_to = 1.0; Au.play("hiss", 1.05, -8)
	while door < .95 and not fast: await _beat()
	if fast: door = 1.0
	await _off(j); Crumbs.drop("walking about after a bus"); w.cam_hard = Callable(); w.cam_over = null; w.cam_yaw = atan2(Z.out.x, Z.out.z) + .5; UI._close(film); film = null; st = "stand"; t = 3.5; kept = true; G.s.flags.bus = int(G.s.flags.get("bus", 0)) + 1; UI.toast(Z.nm, UI.TEAL)
func _spot(l: Array, up: float, look: Vector3) -> Vector3: # the first place to stand a camera with nothing in front of it
	var sp := w.get_world_3d().direct_space_state; var q := PhysicsShapeQueryParameters3D.new(); var sh := SphereShape3D.new(); sh.radius = 1.0; q.shape = sh; q.collision_mask = 1
	for p: Vector3 in l:
		p.y = Town.height(p.x, p.z) + up; var u := look + Vector3(0, up, 0) - p; q.transform = Transform3D(Basis(), p + u.normalized() * 1.2 + Vector3(0, .15, 0)); if sp.intersect_shape(q, 1).is_empty(): return p
	return Vector3(l[0].x, Town.height(l[0].x, l[0].z) + up + .7, l[0].z)
func _seat() -> void: # him, on the window seat
	var p := w.player; p.global_transform = Transform3D(b.get_node("body").global_transform.basis.orthonormalized(), b.get_node("body").global_transform * SEAT); if p.h.cur != "window": p.h.flex.stop(); p.h.hold(""); p.h.play("window")
	Carry.on(p.h).show_(Carry.want(p))
	if p.h is Hero: (p.h as Hero).locks.aboard(b.get_node("body"))
	p.h.flex.feet = false # his feet are on the bus, not on the road under it
func _beat() -> float: # the town carries on while the film runs
	await get_tree().process_frame; var dt := minf(get_process_delta_time(), .05); door = move_toward(door, door_to, dt * 1.5); leaves(b, smoothstep(0, 1, door)); w._crowd(dt); w._traffic(dt); _roll(dt)
	for q in w.cars: if q.mode == "traffic" and q.visible: var r: Vector3 = q.global_position - b.global_position; var l := r * b.global_basis; if absf(l.x) < 2.3 and l.z < 0.0 and l.z > -19.0: w._garage(w.cars.find(q)) # nothing in our way while we're filming
	return dt
func _cut() -> void: UI.close_wipe(.26); await get_tree().create_timer(.28).timeout
func _open_cut() -> void: UI.open_wipe(.30)
