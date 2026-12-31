class_name Rail extends Node3D
## The South Shore Line beyond the tunnel: out from under the Ridgeway, through Little Fleece and into the city. A train to each track, barriers where the lanes cross, and tickets.
const TOP := 23.0; const PULL := .8; const BRAKE := 1.0; const TIN := -34.0 # wholly inside the hill
const NAMES := ["Weymouth", "Little Fleece", "Havenbourne Central"]; const FARE := [[0.0, 3.2, 6.8], [3.2, 0.0, 4.4], [6.8, 4.4, 0.0]]; const MINS := [[0, 14, 27], [14, 0, 15], [27, 15, 0]]
var w: World; var runs := []; var gates := []; var stops := []; var film: Control; var skip_ := false; var cam := []; var bell := 0.0
static var _mat: ShaderMaterial

func setup(world: World) -> void:
	w = world; name = "Rail"; if Land.line.is_empty(): return
	if _mat == null: _mat = Mats.named("street_rail").duplicate(); _mat.set_shader_parameter("west", Land.line.p[2].x + .4)
	stops = [TIN] + Land.halts.map(func(h): return h.s if not h.end else Land.line.L[-1] - 29.0)
	for i in 2:
		var cars := []; for q in 3:
			var mi := MeshInstance3D.new(); mi.mesh = Street.mesh("rail", "train_mid" if q == 1 else "train_cab"); mi.material_override = _mat; mi.visibility_range_end = 700.0; add_child(mi); var sb := StaticBody3D.new(); sb.collision_layer = 1; var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(17.9, 3.6, 2.8); cs.shape = bx; cs.position.y = 2.2; sb.add_child(cs); mi.add_child(sb); if q == 2: cs.rotation.y = PI
			cars.append([mi, cs])
		runs.append({cars = cars, side = -1.75 if i == 0 else 1.75, s = stops[0] if i == 0 else stops[-1], v = 0.0, at = 0 if i == 0 else stops.size() - 1, dir = 1 if i == 0 else -1, t = randf_range(8, 40), hit = 0.0}); _place(runs[-1])
	for c in Land.cross:
		var g := {s = Land.line.L[int(c[5])], p = Vector3(c[0], c[1], c[2]), down = 0.0, want = 0.0, arms = [], lamps = [], stop = []}; var r := {}; for o in Land.roads: if o.n == c[3] and o.k != "t": r = o
		var b := 0; for i in r.p.size(): if r.p[i].distance_squared_to(g.p) < r.p[b].distance_squared_to(g.p): b = i
		for e: float in [-1.0, 1.0]: # each way up to it, a post and an arm on the left
			var k: int = clampi(b, 1, r.p.size() - 2); var d: Vector3 = (r.p[k + 1] - r.p[k - 1]).normalized() * e; d.y = 0; d = d.normalized(); var left := Vector3(d.z, 0, -d.x); var at: Vector3 = g.p - d * 6.4 + left * (r.hw + .75); at.y = Land.height(at.x, at.z)
			var n := Node3D.new(); add_child(n); n.transform = Transform3D(Basis.looking_at(d, Vector3.UP), at); var m := MK.new(); m.cyl(Vector3(0, -.3, 0), Vector3(0, 2.7, 0), .08, .08, 8, Color("e8eaec")); m.box(Vector3(0, .55, -.25), Vector3(.5, 1.1, .45), Color("c9ced2")); m.box(Vector3(0, 2.35, .06), Vector3(1.0, .5, .08), Color("16181c")); m.box(Vector3(0, 2.85, .06), Vector3(1.1, .16, .05), Color("e23b36")); n.add_child(_mi(m))
			for q: float in [-1.0, 1.0]: var l := MeshInstance3D.new(); var sp := SphereMesh.new(); sp.radius = .14; sp.height = .16; sp.radial_segments = 10; sp.rings = 4; l.mesh = sp; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color("4a1416"); l.material_override = mt; l.position = Vector3(q * .28, 2.35, .13); n.add_child(l); g.lamps.append([mt, q])
			var arm := Node3D.new(); arm.position = Vector3(.12, 1.0, -.25); n.add_child(arm); m = MK.new(); var len_: float = r.hw + .7 if r.hw > 3.0 else r.hw * 2.0 + .5; var c2 := ceili(len_ / .6); for q in c2: m.box(Vector3((q + .5) * len_ / c2, 0, 0), Vector3(len_ / c2, .12, .05), Color("d8242c") if q % 2 else Color("f4f5f6"))
			arm.add_child(_mi(m)); g.arms.append(arm); var st := Node3D.new(); add_child(st); st.global_position = g.p - d * 5.6 + left * (r.hw * .5); st.visible = false; st.set_meta("v", 1.0); g.stop.append(st)
		gates.append(g)
static func _mi(m: MK) -> MeshInstance3D: var a := MeshInstance3D.new(); a.mesh = Land._mesh([[m.V, m.N, m.C, m.U, m.U2, m.I]], [Mats.toon(0.0)]); a.visibility_range_end = 160.0; return a
static func at(s: float, side: float) -> Vector3: ## a point on one of the tracks, this far along
	var P: PackedVector3Array = Land.line.p; var L: PackedFloat32Array = Land.line.L; var S: PackedVector3Array = Land.line.s
	if s <= 0.0: return P[0] + S[0] * side + (P[0] - P[1]).normalized() * -s
	if s >= L[-1]: return P[-1] + S[-1] * side + (P[-1] - P[-2]).normalized() * (s - L[-1])
	var i := clampi(L.bsearch(s) - 1, 0, P.size() - 2); var k := (s - L[i]) / (L[i + 1] - L[i]); return P[i].lerp(P[i + 1], k) + S[i].lerp(S[i + 1], k) * side
func _place(r: Dictionary) -> void:
	for q in 3:
		var c: float = r.s + (q - 1) * 17.95; var a := at(c - 6.3, r.side); var b := at(c + 6.3, r.side); var f := (b - a).normalized(); if q == 2: f = -f
		var n: MeshInstance3D = r.cars[q][0]; var z := f.cross(Vector3.UP).normalized(); n.global_transform = Transform3D(Basis(f, z.cross(f), z), (a + b) * .5 + Vector3(0, -.30, 0)); n.visible = c > -6.0; (r.cars[q][1] as CollisionShape3D).disabled = c < 2.0
func _go(r: Dictionary, dt: float, to: float) -> bool: ## along to the next stop; true once standing there
	var left: float = (to - r.s) * r.dir; if left < .03: r.v = 0.0; r.s = to; _place(r); return true
	r.v = minf(minf(TOP, r.v + PULL * dt), sqrt(maxf(0.0, 2.0 * BRAKE * left)) + .05); r.s += minf(left, r.v * dt) * r.dir; _place(r); return false
func tick(dt: float, p: Vector3) -> void:
	if runs.is_empty(): return
	var close := p.z < Land.EDGE + 260.0
	for r in runs:
		r.hit = maxf(0.0, r.hit - dt); if r.get("held", false): continue
		if r.t > 0.0:
			r.t -= dt
			if r.t <= 0.0:
				if r.at + r.dir < 0 or r.at + r.dir >= stops.size(): r.dir = -r.dir
				if near(p) == r.at: Au.play("whistle", 1.0, -10)
		elif _go(r, dt, stops[r.at + r.dir]):
			r.at += r.dir; r.t = randf_range(24, 38) if r.at > 0 else randf_range(20, 60); if near(p) == r.at: Au.play("hiss", 1.0, -7); UI.toast("%s. This is %s." % ["All change, please" if r.at == stops.size() - 1 else "Mind the gap", NAMES[r.at]], UI.TEAL)
		if close and r.v > 1.6 and r.hit <= 0.0 and w.inside == null and film == null: # stood on the line
			var c: MeshInstance3D = r.cars[2 if r.dir > 0 else 0][0]; var l := c.global_transform.affine_inverse() * p; if l.x > -10.4 and l.x < 9.0 and absf(l.z) < 1.75 and l.y < 1.1 and l.y > -1.5: r.hit = 3.0; w.player.struck((at(r.s + r.dir * 3.0, 0) - at(r.s, 0)).normalized(), r.v + 3.0); Au.play("crash", .8, -2)
	if not close: return
	bell += dt; var tick_ := int(bell * 2.4) % 2 == 0
	for g in gates:
		g.want = 0.0; for r in runs: var away: float = (g.s - r.s) * r.dir; if r.v > .1 and away < 27.0 + r.v * 8.0 and away > -32.0: g.want = 1.0
		if g.down != g.want or g.want > 0.0:
			var was: float = g.down; g.down = move_toward(g.down, g.want, dt * .42); for a in g.arms: a.rotation.z = lerpf(1.45, 0.0, smoothstep(0, 1, g.down))
			for l in g.lamps: l[0].albedo_color = Color("ff3b30") if g.want > 0.0 and tick_ == (l[1] > 0) else Color("4a1416")
			if g.want > 0.0 and g.p.distance_to(p) < 70.0 and int(bell * 2.4) != int((bell - dt) * 2.4): Au.play("tick", 1.5, -8)
		elif g.arms[0].rotation.z == 0.0: for a in g.arms: a.rotation.z = 1.45
		for q in g.stop: q.visible = g.want > 0.0 and g.down > .12
func blockers() -> Array:
	var o := []
	for g in gates: for q in g.stop: if q.visible: o.append(q)
	return o
func near(p: Vector3) -> int: ## which platform this is, counting from Weymouth
	for i in Land.halts.size(): var h: Dictionary = Land.halts[i]; if h.p.distance_squared_to(p) < 2600.0 and Land.plat(p.x, p.z) > -90.0: return i + 1
	return -1
func heard(p: Vector3) -> Array:
	var k := 0.0; var s := 1.0
	for r in runs:
		if r.v < .2: continue
		var l := clampf(1.0 - at(clampf(r.s, 0.0, Land.line.L[-1]), r.side).distance_to(p) / 110.0, 0, 1); l = l * l * .85; if l > k: k = l; s = .55 + r.v / TOP * .7
	return [k, s]
func tickets(i: int) -> void:
	var l := [0, 1, 2].filter(func(j): return j != i); var o := await UI.menu(NAMES[i] + " station", l.map(func(j): return {t = (NAMES[j] as String).to_upper(), sub = "%d minutes on the South Shore Line" % MINS[i][j], right = G.gbp(FARE[i][j])}), {hue = UI.BLUE, w = .5, sub = "Single tickets. The next train is always the slow one"})
	if o < 0: return
	if not G.pay(FARE[i][l[o]]): UI.toast("Not enough on you for the train.", UI.CORAL); return
	await ride(i, l[o])
func spot(i: int) -> Transform3D: ## where you find yourself when you step down
	if i == 0: var a: Vector3 = w.town.places.station.pos; var o: Vector3 = w.town.places.station.out; a += o * 1.4; a.y = Town.height(a.x, a.z); return Transform3D(Basis(Vector3.UP, atan2(-o.x, -o.z)), a)
	var h: Dictionary = Land.halts[i - 1]; var k: int = h.i0 + 8; var s: Vector3 = Land.line.s[k]; var side := 1.0 if i == 1 else -1.0; var p: Vector3 = Land.line.p[k] + s * side * 5.0; p.y = Land.plat(p.x, p.z); return Transform3D(Basis(Vector3.UP, atan2(-s.x * side, -s.z * side)), p)
func _view() -> Array: return cam
func _beat() -> float: await get_tree().process_frame; var dt := minf(get_process_delta_time(), .05); w._traffic(dt); return dt
func ride(i: int, j: int) -> void:
	var p := w.player; film = Control.new(); film.set_meta("film", true); film.mouse_filter = Control.MOUSE_FILTER_STOP; UI._open(film); skip_ = false; film.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: skip_ = true)
	film.draw.connect(func(): var z := film.size; film.draw_rect(Rect2(0, 0, z.x, z.y * .085), Color.BLACK); film.draw_rect(Rect2(0, z.y * .915, z.x, z.y * .085 + 1), Color.BLACK); film.draw_string(UI.F_BOLD, Vector2(z.x - 190 - UI.margin(), z.y - 18), "TAP TO SKIP", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 1, 1, .6)))
	var fast := not UI.auto.is_empty() or DisplayServer.get_name() == "headless"; Crumbs.drop("on the train"); await UI.close_wipe(.3); await get_tree().create_timer(.05 if fast else .32).timeout; G.advance(MINS[i][j]); w.refresh(); var end := spot(j); p.velocity = Vector3.ZERO; p.global_transform = end; p.visible = false; w.cam_hard = _view
	var r: Dictionary = runs[0 if j > i else 1]; var o: Dictionary = runs[1 if j > i else 0]; r.held = true; r.dir = 1 if j > i else -1; o.held = true; o.s = TIN if j > i else stops[-1]; o.v = 0.0; _place(o); var A: float = maxf(stops[i], 20.0); var Z: float = maxf(stops[j], -10.0); var shots := [[.22, 13.0, 5.5], [.62, -16.0, 7.5]] if absi(i - j) == 2 else [[.45, 15.0, 6.0]]
	if not fast:
		for q in shots: # from the lineside, as it goes by
			var c := lerpf(A, Z, q[0]); var e := at(c, q[1]); e.y = maxf(Land.soil(e.x, e.z), at(c, 0).y) + q[2]; w.town.land.now(at(c, 0), 240.0); r.s = c - r.dir * 95.0; r.v = 20.0; var d := 0.0; UI.open_wipe(.3)
			while d < 6.4 and not skip_: var dt := await _beat(); d += dt; r.s += r.v * dt * r.dir; _place(r); var look := at(r.s + r.dir * 8.0, r.side) + Vector3(0, 1.6, 0); cam = [Transform3D(Basis.looking_at(look - e, Vector3.UP), e), 48.0]
			UI.close_wipe(.26); await get_tree().create_timer(.28).timeout; if skip_: break
	if j == 0: w.town.land.now(p.global_position)
	else: # and in alongside the platform
		w.town.land.now(end.origin, 170.0); r.s = stops[j] - r.dir * (1.0 if fast or skip_ else 60.0); r.v = 9.0; _place(r); w.fill_streets(); var h: Dictionary = Land.halts[j - 1]; var c := at(h.s + (12.0 if r.dir > 0 else -14.0), signf(r.side) * 6.0); c.y += Land.PLAT + 1.9; if not fast: UI.open_wipe(.3)
		while not _go(r, .5 if fast else await _beat(), stops[j]): cam = [Transform3D(Basis.looking_at(at(r.s, r.side) + Vector3(0, 1.4, 0) - c, Vector3.UP), c), 52.0]
		Au.play("hiss", 1.0, -7)
	r.at = j; r.t = 22.0; r.held = false; if j == 0: r.s = stops[0]; r.v = 0.0; _place(r)
	o.held = false; o.at = 0 if o.s < 0 else stops.size() - 1; o.dir = 1 if o.at == 0 else -1; o.t = 25.0; p.visible = true; p.global_transform = end; p.h.play("idle"); w.cam_hard = Callable(); w.cam_over = null; w.cam_yaw = end.basis.get_euler().y; w.fill_streets(); TownMap.mark(end.origin, 90.0); UI._close(film); film = null; UI.open_wipe(.3); Crumbs.drop("off the train"); UI.toast(NAMES[j], UI.TEAL)
