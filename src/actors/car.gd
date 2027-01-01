class_name Car
extends CharacterBody3D
## Procedural cel-shaded vehicle: AI traffic, police pursuit and arcade player handling (right-hand drive, naturally).

const T := { # length, width, height, wheel r, wheelbase, top speed, accel, grip, price, name
	hatch = [3.9, 1.72, 1.48, .31, 2.45, 27.0, 9.0, 1.0, 1400, "Corsair Nipper"], saloon = [4.6, 1.82, 1.42, .33, 2.75, 31.0, 10.0, 1.0, 5200, "Baxter 320"], van = [5.0, 1.98, 2.25, .34, 3.0, 23.0, 6.5, .85, 3600, "Tradesman 90"], camper = [5.0, 1.98, 2.5, .34, 3.0, 22.0, 6.0, .82, 9800, "Tradesman Drifter"],
	sport = [4.35, 1.90, 1.18, .34, 2.6, 42.0, 16.0, 1.25, 38000, "Lynx GTi-R"], suv = [4.7, 1.96, 1.78, .38, 2.8, 30.0, 9.5, .95, 17500, "Marquis Tor"], city = [3.5, 1.64, 1.53, .29, 2.36, 25.0, 8.0, .95, 900, "Pixie 1.0"], estate = [4.7, 1.84, 1.47, .33, 2.8, 30.0, 9.5, 1.0, 4300, "Baxter Tourer"], police = [4.6, 1.84, 1.46, .33, 2.75, 37.0, 14.0, 1.2, 0, "Police"], taxi = [4.6, 1.82, 1.42, .33, 2.75, 31.0, 10.0, 1.0, 0, "Taxi"]}
const COLS := ["b3202f", "2a3560", "cfd6e4", "f4f1ea", "15151f", "19808a", "ffd23f", "5d6274", "2d6f5a", "d9772f", "6b2350", "7fb4d8"]
static var _mesh := {}

var type := "hatch"
var col := "b3202f"
var spec: Array
var speed := 0.0
var steer := 0.0
var slip := 0.0
var wheels := []
var body: Node3D
var driver: Human
var mode := "parked"     # parked, traffic, player, police
var town: Town
var node_a := 0
var node_b := 0
var t := 0.0
var elen := 1.0
var cruise := 9.0
var hp := 100.0
var throttle := 0.0
var brake := 0.0
var steer_in := 0.0
var hand := false
var siren: OmniLight3D
var beams: MeshInstance3D
var stuck := 0.0; var rev := 0.0; var replan := 0.0
var owned := false
var path := []
var smoke: CPUParticles3D
var sway := Vector2.ZERO; var sway_v := Vector2.ZERO; var alarm := 0.0; var honk := 0.0; var rocker: Node3D

var L := {}                  # measurements from the modeller
var lamps := Vector4.ZERO; var shells := []; var rolls := []; var lat := 0.0; var yawr := 0.0; var skid := 0.0; var bump := 0.0
var wy := [0.0, 0.0, 0.0, 0.0]; var wv := [0.0, 0.0, 0.0, 0.0]; var wh := [0.0, 0.0, 0.0, 0.0]; var wg := [0.0, 0.0, 0.0, 0.0]; var ride := Vector3.ZERO; var ride_v := Vector3.ZERO; var acc := Vector2.ZERO; var was_v := 0.0
static var info := {}; static var _mats := {}
const RIMS := {hatch = "steel", city = "steel", saloon = "alloy", estate = "alloy", sport = "sport", suv = "tall", van = "van", camper = "van", police = "alloy", taxi = "steel"}

static func make(tp: String, c := "") -> Car:
	var v := Car.new(); v.type = tp; v.col = c if c != "" else COLS.pick_random(); v._build(); return v
static func mats(tp: String) -> Array: # [close body, distant body, glass]
	if not _mats.has(tp):
		var o := []
		for i in 3:
			var m := ShaderMaterial.new(); m.shader = Mats.shader("car" if i < 2 else "carglass"); m.set_shader_parameter("mask", load("res://assets/cars/%s_m.png" % tp))
			if i < 2: m.set_shader_parameter("sheet", load("res://assets/cars/%s.png" % tp)); m.set_shader_parameter("glyph", load("res://assets/cars/glyphs.png")); m.set_shader_parameter("far", float(i)); var l: Dictionary = info[tp]; m.set_shader_parameter("arch", Vector4(l.f, l.b, l.r, l.ra))
			o.append(m)
		_mats[tp] = o
	return _mats[tp]

## What throws a car's shadow: the plain shape with four drums for wheels, a touch smaller so it never shades its own panels.
static var _shade := {}
static func shade(tp: String) -> MeshInstance3D:
	if not _shade.has(tp):
		var l: Dictionary = info[tp]; var m1 := Street.mesh("cars", tp, 1); var a: Array = m1.surface_get_arrays(0); var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var thin: Dictionary = m1.get_meta("far", {}); var I: PackedInt32Array = thin.get(.045, a[Mesh.ARRAY_INDEX]).duplicate(); # a shadow needs only the outline
		var c := Vector3(0, float(l.H) * .5, 0)
		for i in V.size(): V[i] = c + (V[i] - c) * Vector3(.975, .97, .985)
		for i in 4:
			var o := Vector3(float(l.tw) * (1.0 if i % 2 == 0 else -1.0), l.r, float(l.f) if i < 2 else float(l.b)); var n := V.size(); var r: float = l.r * .98
			for q in 12: var an := q * TAU / 12.0; for x: float in [-.09, .09]: V.append(o + Vector3(x, sin(an) * r, cos(an) * r))
			for q in 12: var p := n + q * 2; var z := n + (q + 1) % 12 * 2; I.append_array([p, p + 1, z, z, p + 1, z + 1]); if q > 0 and q < 11: I.append_array([n, p, z, n + 1, z + 1, p + 1])
		var b := []; b.resize(Mesh.ARRAY_MAX); b[Mesh.ARRAY_VERTEX] = V; b[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b); var sm := StandardMaterial3D.new(); sm.cull_mode = BaseMaterial3D.CULL_DISABLED; sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.surface_set_material(0, sm); _shade[tp] = m
	var s := MeshInstance3D.new(); s.mesh = _shade[tp]; s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; s.visibility_range_end = 70.0; return s
static func plain(n: Node) -> void: for q in n.find_children("*", "MeshInstance3D", true, false): if q.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON: q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

var late := 0.0
func _build() -> void:
	if info.is_empty(): info = JSON.parse_string(FileAccess.get_file_as_string("res://assets/cars/cars.json"))
	L = info[type]; spec = T[type].duplicate(); spec[0] = L.L; spec[1] = L.W; spec[2] = L.H; spec[3] = L.r; spec[4] = L.b - L.f; collision_layer = 2; collision_mask = 1 | 2; motion_mode = MOTION_MODE_FLOATING
	var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(spec[1], 1.2, spec[0]); cs.shape = bx; cs.position.y = .85; add_child(cs)
	rocker = Node3D.new(); add_child(rocker); body = Node3D.new(); rocker.add_child(body); var paint := Color(col) if type not in ["police", "taxi"] else (Color("e9edf0") if type == "police" else Color("2b3138")); var M := mats(type); lamps.w = float(randi() % 9000)
	for lod in 2:
		var am := Street.mesh("cars", type, lod); am.surface_set_material(0, M[lod]); if am.get_surface_count() > 1: am.surface_set_material(1, M[2])
		var mi := MeshInstance3D.new(); mi.mesh = am; mi.set_instance_shader_parameter("col", paint); body.add_child(mi); shells.append(mi)
		if lod == 0: mi.visibility_range_end = 46.0
		else: mi.visibility_range_begin = 46.0
	var rim := Street.mesh("cars", "wheel_" + RIMS[type]); rim.surface_set_material(0, M[0])
	for i in 4:
		var p := Node3D.new(); var sd := 1.0 if i % 2 == 0 else -1.0; p.position = Vector3(L.tw * sd, L.r, L.f if i < 2 else L.b); add_child(p); var r := Node3D.new(); p.add_child(r)
		var w := MeshInstance3D.new(); w.mesh = rim; var k: float = L.r / .33; w.scale = Vector3(k * (1.12 if type == "sport" else 1.0), k, k); w.rotation.y = 0.0 if sd > 0 else PI; w.visibility_range_end = 46.0; r.add_child(w); wheels.append([p, r])
	beams = MeshInstance3D.new()
	if not _mesh.has("beam" + type):
		var m := MK.new(); m.quad(Vector3(-2.4, .06, -2.0), Vector3(2.4, .06, -2.0), Vector3(3.4, .06, -13), Vector3(-3.4, .06, -13), Color("fff0c0"), [Vector2(.1, .5), Vector2(.9, .5), Vector2(.9, 0), Vector2(.1, 0)], Vector3.UP)
		for s: float in [-1.0, 1.0]: Town.halo(m, Vector3(s * L.W * .36, L.H * .47, -L.L * .5 - .05), 1.7, Color("fff3d0"), 2.0); Town.halo(m, Vector3(s * L.W * .38, L.H * .52, L.L * .5 + .05), .85, Color("ff3a30"), 3.0)
		_mesh["beam" + type] = m.commit(Mats.named("glow"))
	beams.mesh = _mesh["beam" + type]; beams.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(beams); beams.visible = false
	plain(self); rocker.add_child(shade(type))
	if type == "police": siren = OmniLight3D.new(); siren.position.y = 1.9; siren.omni_range = 9; siren.light_energy = 0; siren.light_color = Color("2f6bff"); add_child(siren)
	_lamp()
func _lamp() -> void: for q in shells: q.set_instance_shader_parameter("lamp", lamps)

# ------------------------------------------------------------------ driving
func set_driver(h: Human) -> void:
	driver = h; if h == null: return
	if h.get_parent(): h.reparent(body, false)
	else: body.add_child(h)
	h.transform = seat(); h.play("drive")
func seat() -> Transform3D: return Transform3D(Basis().scaled(Vector3.ONE * .9), Vector3(L.seat[0], float(L.seat[1]) - .47, float(L.seat[2]) + .02))
func _face() -> Dictionary:
	var r := RandomNumberGenerator.new(); r.randomize(); var l := Look.random(r); l.hat = 0
	if type == "police": l.merge({top = 26, top_col = 1, top_col2 = 1, top_pat = [0, 1.0, "ffffff"], leg_pat = [0, 1.0, "ffffff"], legs = 4, legs_col = 1, shoes = 2, shoes_col = 1, hat = 7, beard = 0, glasses = 0}, true)
	return l
## Somebody at the wheel of the cars you can see into. Made once, sat still, and only drawn close by.
func crew(d: float) -> void:
	if driver == null and d < 26.0: var dv := Human.make(_face(), 1); dv.close_ok = false; set_driver(dv)
	if driver and is_instance_valid(driver): driver.visible = d < 32.0

# ------------------------------------------------------------ somebody else at the wheel
## Traffic follows a line down its own side of the road and round the corners. The driver looks along that line for anything in the way, keeps a gap to
## the car in front, takes turns at junctions, stops for people, and goes round a car that isn't going to move.
const LANE := 1.25
static var claims := {}      # junction -> the cars going through it
var trk := PackedVector3Array(); var tcum := PackedFloat32Array(); var ts := 0.0; var bend := [0.0, 0.0]; var turn := 0.0; var node_c := -1
var knot := 0.0; var freed := 0.0; var gap := 99.0; var lead := 0.0; var ahead: Node3D; var look_t := 0.0; var side := 0.0; var side_to := 0.0; var own := false; var out_of := -1; var queue := 0.0; var held := 0.0; var shaken := 0.0; var offs := Vector3.ZERO; var knock := Vector3.ZERO

func enter_traffic(tw: Town, a: int, b: int, tt: float) -> void:
	_let_go(); town = tw; mode = "traffic"; node_a = a; node_b = b; elen = town.nodes[a].distance_to(town.nodes[b]); t = tt * elen; cruise = randf_range(8.0, 11.0); side = 0.0; side_to = 0.0; shaken = 0.0; offs = Vector3.ZERO; knock = Vector3.ZERO; held = 0.0; gap = 99.0; own = false; look_t = randf() * .1
	var d: Vector3 = (town.nodes[b] - town.nodes[a]).normalized(); _plan(town.nodes[a] + Vector3(d.z, 0, -d.x) * LANE); ts = minf(t, bend[0]); _ride(0.0)
func _let_go() -> void:
	for k in [node_b, out_of, also]: if claims.has(k): claims[k].erase(self)
	out_of = -1; also = -1
var also := -1
var far := 99.0
func _plan(from: Vector3) -> void: ## from here to the end of this road, round the corner and a little way up the next
	var A: Vector3 = town.nodes[node_a]; var B: Vector3 = town.nodes[node_b]; var opts: Array = town.tadj[node_b].filter(func(x): return x != node_a); node_c = node_a if opts.is_empty() else opts.pick_random()
	var C: Vector3 = town.nodes[node_c]; var d1 := B - A; d1.y = 0; d1 = d1.normalized(); var d2 := C - B; d2.y = 0; d2 = d2.normalized(); var l1 := Vector3(d1.z, 0, -d1.x) * LANE; var l2 := Vector3(d2.z, 0, -d2.x) * LANE; turn = d1.x * d2.z - d1.z * d2.x; var P := PackedVector3Array([from]); var n0 := 0
	if d1.dot(d2) < -.8: # the end of the road: round in a circle
		P.append(B + l1 - d1 * 4.0); n0 = 1; var M := B - d1 * 4.0; for q in range(1, 9): var a := q / 8.0 * PI; P.append(M + l1 * cos(a) * lerpf(1.0, 1.0, a) + d1 * sin(a) * 3.0)
	elif absf(turn) < .12: var k := clampf((B + l1 - from).dot(d1) * .5, .5, 6.0); P.append(B + l1 - d1 * k); n0 = 1; P.append(B + l2 + d2 * 6.0)
	else:
		var r := (B + l2) - (B + l1); var X := B + l1 + d1 * ((r.x * d2.z - r.z * d2.x) / turn); var R := minf(6.0 if turn < 0.0 else 8.0, maxf(1.2, (X - from).dot(d1) - .6)); P.append(X - d1 * R); n0 = 1
		for q in range(1, 11): var u := q / 10.0; P.append((X - d1 * R).lerp(X, u).lerp(X.lerp(X + d2 * R, u), u))
	var n1 := P.size() - 1; P.append(P[n1] + d2 * 24.0); trk = P; tcum = PackedFloat32Array([0.0]); for q in range(1, P.size()): tcum.append(tcum[-1] + P[q].distance_to(P[q - 1]))
	bend = [tcum[n0], tcum[n1]]; own = town.fork[node_b] == 0; queue = 0.0
	look_t = 0.0; far = 99.0
	if own and node_c != node_a: # the road is made of short pieces: how much further to the next real junction?
		var i := node_b; var j := node_c; var L := 0.0
		while L < 45.0:
			L += town.nodes[i].distance_to(town.nodes[j]); if town.fork[j] == 1: far = maxf(0.0, L - 9.0); break
			var nx: Array = town.tadj[j].filter(func(x): return x != i); if nx.is_empty(): break
			i = j; j = nx[0]
func _pt(x: float) -> Vector3:
	if trk.size() < 2: return global_position
	x = clampf(x, 0.0, tcum[-1]); var i := clampi(tcum.bsearch(x), 1, trk.size() - 1); return trk[i - 1].lerp(trk[i], (x - tcum[i - 1]) / maxf(.001, tcum[i] - tcum[i - 1]))
func _dir(x: float) -> Vector3: var h: float = spec[0] * .3; var d := _pt(x + h) - _pt(x - h); d.y = 0; return d.normalized()

## What is on the line between here and there? Gives [distance from the bumper, how fast it is moving away, what]. sh = that many metres to the right of our lane
func _scan(bl: Array, from: float, to: float, sh: float, slack := .10) -> Array:
	var l := []; var c := _pt((from + to) * .5); c.y = global_position.y; var rr := (to - from) * .5 + 5.0; rr *= rr
	for o in bl: if o != self and is_instance_valid(o) and o.visible: var r: Vector3 = o.global_position - c; if absf(r.y) < 4.5 and r.length_squared() < rr: l.append(o)
	if l.is_empty(): return [99.0, 0.0, null]
	var hw: float = spec[1] * .5; var spots := []
	for o in l:
		if o is Car: var f: Vector3 = o.global_basis.z * o.spec[0] * .33; for k: float in [-1.0, 0.0, 1.0]: spots.append([o.global_position + f * k, o.spec[1] * .5 + hw + slack, o, Vector3.ZERO])
		else: spots.append([o.global_position, hw + (.60 if o is CharacterBody3D else .5), o, o.velocity if o is CharacterBody3D else Vector3.ZERO])
	var s := from
	while s < to:
		var d := _dir(s); var p := _pt(s) + Vector3(-d.z, 0, d.x) * sh; var when := clampf((s - ts) / maxf(speed, 2.5), 0.0, 1.3)
		for q in spots:
			var r: Vector3 = q[0] - p; r.y = 0; var hit: bool = r.length_squared() < q[1] * q[1]
			if not hit and q[3] != Vector3.ZERO: r += q[3] * when; r.y = 0; hit = r.length_squared() < q[1] * q[1] # walking out into the road
			if hit: # exactly where along the line it begins, so the gap shrinks evenly and nobody brakes in jerks
				var o: Node3D = q[2]; var al := r.dot(d); var ac := r.length_squared() - al * al; var s1 := s + al - sqrt(maxf(0.0, q[1] * q[1] - ac)); return [maxf(s1, s - 1.3) - ts - spec[0] * .5, maxf(0.0, o.speed * -o.global_basis.z.dot(d)) if o is Car else float(o.get_meta("v", 0.0)), o]
		s += 1.2
	return [99.0, 0.0, null]
func _claim() -> bool: # one road at a time through a junction, or two cars passing straight across from each other
	if town.ringed.has(node_b): # a roundabout: whoever is on it goes first, and the rest wait for a gap from the right
		if town.ringed.has(node_a) or queue > 14.0 or not G.world: return true
		for q: Car in G.world.cars:
			if q == self or q.mode != "traffic" or not town.ringed.has(q.node_a): continue
			if q.node_b == node_b and q.elen - q.ts < 5.0 + q.speed * 2.2 and q.node_c != node_a and town.ringed.has(q.node_c): return false
			if q.node_a == node_b and q.ts < 5.0: return false
		return true
	if town.fork[node_b] == 0: return true # only a bend in the road
	var l: Array = claims.get_or_add(node_b, []); for i in range(l.size() - 1, -1, -1): if not is_instance_valid(l[i]) or l[i].mode != "traffic" or (l[i].node_b != node_b and l[i].out_of != node_b and l[i].also != node_b): l.remove_at(i)
	var two := node_c if node_c != node_a and town.fork[node_c] == 1 and town.nodes[node_b].distance_to(town.nodes[node_c]) < 15.0 else -1 # two junctions almost on top of each other: both or neither
	if two >= 0 and queue < 9.0:
		for q in claims.get(two, []): if is_instance_valid(q) and q != self and q.mode == "traffic" and (q.node_b == two or q.out_of == two or q.also == two): return false
	for q: Car in l: if q != self and (q.out_of == node_b or q.node_a != node_a) and not (q.out_of != node_b and absf(turn) < .12 and absf(q.turn) < .12 and q.node_a == node_c) and queue < 9.0: return false
	if not l.has(self): l.append(self)
	also = two; if two >= 0: var m: Array = claims.get_or_add(two, []); if not m.has(self): m.append(self)
	return true
var zebra := 99.0
func _zebra(hl: float) -> float: # how far to a crossing somebody is on or waiting at, if there is still room to stop
	if not G.world: return 99.0
	for i: int in G.world.zlive:
		var z: Vector3 = town.zebras[i][0]; if z.distance_squared_to(global_position) > 900.0: continue
		var s := ts + hl * .2; var end := ts + hl + 6.0 + speed * 2.4
		while s < end:
			var r := _pt(s) - z; r.y = 0.0
			if r.length_squared() < 7.5: var left := s + sqrt(maxf(0.0, 7.5 - r.length_squared())) * .0 - ts - hl - 1.6; return maxf(0.0, left) if left > speed * speed / 11.0 - .6 and left > -.9 else 99.0
			s += .9
	return 99.0
func idle_thing(o) -> bool: return is_instance_valid(o) and (o is Car and (o.mode == "parked" or o.shaken > 0.0 or (o.mode == "player" and absf(o.speed) < .3)) or not o is Car and o.get_meta("v", 0.0) == 0.0)

func traffic_step(dt: float, blockers: Array) -> void:
	var hl: float = spec[0] * .5; look_t -= dt; var curve: bool = town.fork[node_b] == 0 # a bend, not a junction
	if look_t <= 0.0:
		var every := .10 if near else .25; look_t = every; var q := _scan(blockers, ts + hl * .7, ts + hl + 6.0 + speed * 2.4, side_to, .10 if side_to == 0.0 else -.05); gap = maxf(0.0, q[0]); lead = q[1]; ahead = q[2]
		freed = maxf(0.0, freed - every); knot = knot + every if speed < .3 and ahead is Car and (ahead as Car).ahead == self and gap < 3.0 else 0.0
		if knot > 1.5 and get_index() < ahead.get_index(): freed = 3.0; knot = 0.0
		if freed > 0.0 and ahead is Car: gap = 99.0; lead = 0.0; ahead = null # each waiting for the other: one of them edges out of it
		if side_to > 0.0 and _scan(blockers, ts - hl - 1.5, ts + hl + 7.0, 0.0)[2] == null: side_to = 0.0 # past it: back to our own side
		zebra = _zebra(hl)
		if speed < .3 and gap < 5.0 and idle_thing(ahead): held += every
		elif gap > 7.0: held = 0.0
		if side_to > 0.0 and held > 6.0: side_to = 0.0; held = -4.0
		if side_to == 0.0 and held > (2.0 if ahead is Car else 5.0) and shaken <= 0.0 and (ts < bend[0] - 12.0 or ts > bend[1] or held > 9.0 or curve) and _scan(blockers, ts + hl * .5, ts + hl + 24.0, 2.6, -.05)[2] == null: side_to = 2.6; held = 0.0; gap = 99.0
		if not own and ts < bend[0] + 3.6 and bend[0] - ts < 17.0: own = _claim(); queue += every if not own and bend[0] - ts < 3.0 else 0.0
	else: gap = maxf(0.0, gap - (speed - lead) * dt)
	var quick: bool = town.fast.has(node_a) and town.fast.has(node_b); var want := cruise * (2.35 if quick else 1.0); var vc := want * .9 if absf(turn) < .12 or quick else (lerpf(cruise * .9, 5.6, clampf(absf(turn) * 1.4 - .1, 0, 1)) if curve else (4.7 if turn < 0.0 else 5.6))
	if ts < bend[1]: want = minf(want, sqrt(vc * vc + 3.4 * maxf(0.0, bend[0] - ts)))
	if far < 90.0: want = minf(want, sqrt(27.0 + 3.4 * (maxf(0.0, bend[1] - ts) + far))) # easing off for the junction ahead
	if (side_to > 0.0 or side > .5) and not quick: want = minf(want, 5.0)
	elif side_to > 0.0 and ahead == null: want *= 1.12
	if freed > 0.0: want = minf(want, 3.0)
	elif quick and side_to == 0.0 and side < .2 and lead > 4.0 and lead < want - 1.5 and gap < 34.0 and look_t > .2 - .12 and _scan(blockers, ts - hl - 12.0, ts + hl + 30.0, 2.6, -.05)[2] == null: side_to = 2.6; gap = 99.0 # out to overtake
	if zebra < 90.0: zebra = maxf(0.0, zebra - speed * dt)
	var g := gap; var v1 := lead; var s0 := 3.4 if idle_thing(ahead) else 1.8
	if not own and ts < bend[0] + 3.6 and bend[0] - ts - .7 + s0 < g: g = bend[0] - ts - .7 + s0; v1 = 0.0 # waits just short of the line
	if zebra < g: g = zebra + s0; v1 = 0.0 # somebody at the crossing
	var star := s0 + maxf(0.0, speed * .9 + speed * (speed - v1) / 4.7); var a := 2.1 * (1.0 - pow(speed / maxf(want, .1), 4.0) - pow(star / maxf(g, .25), 2.0)); a = clampf(a, -8.0, 2.1)
	if shaken > 0.0: shaken -= dt; a = -9.0; if shaken <= 0.0: held = 0.0
	if g < s0 * .75: a = minf(a, -4.0)
	speed = maxf(0.0, speed + a * dt); if speed < .12 and a < .15: speed = 0.0
	braking = a < -.9 or speed < .1; acc.y = lerpf(acc.y, a if speed > .05 else 0.0, 1.0 - exp(-dt * 6.0)); stuck = stuck + dt if speed < .3 else 0.0
	ts += speed * dt; t = ts
	if out_of >= 0 and ts > 6.0 + hl and ts < bend[1]:
		if claims.has(out_of): claims[out_of].erase(self)
		out_of = -1
	if ts > bend[1] + .3: # onto the next road
		_let_go()
		if own: out_of = node_b; claims.get_or_add(node_b, []).append(self)
		var from := _pt(bend[1]); ts -= bend[1]; node_a = node_b; node_b = node_c; elen = town.nodes[node_a].distance_to(town.nodes[node_b]); _plan(from)
	side = move_toward(side, side_to, dt * clampf(speed * .55, 0.0, 1.9)); offs += knock * dt; knock = knock.move_toward(Vector3.ZERO, 9.0 * dt); if speed > .8: offs = offs.move_toward(Vector3.ZERO, dt * speed * .16)
	_ride(dt)
func _ride(dt: float) -> void: # sit the car on its line
	var d := _dir(ts); var pos := _pt(ts) + Vector3(-d.z, 0, d.x) * side + offs; pos.y = Town.height(pos.x, pos.z); var lean := (side_to - side) * .16 * clampf(speed * .4, 0, 1); var yaw := atan2(-d.x, -d.z) - clampf(lean, -.35, .35)
	if dt <= 0.0: global_position = pos; rotation.y = yaw; return
	global_position = pos; var y0 := rotation.y; rotation.y = lerp_angle(y0, yaw, 1.0 - exp(-dt * 9.0)); var curve := angle_difference(_yaw(ts), _yaw(ts + 3.0)); _spin(dt, clampf(curve * 1.1, -.6, .6) - lean)
	if near: acc.x = lerpf(acc.x, angle_difference(y0, rotation.y) / dt * speed * .55, 1.0 - exp(-dt * 5.0)); _springs(dt)
func _yaw(x: float) -> float: var d := _dir(x); return atan2(-d.x, -d.z)
func bumped(dir: Vector3, k: float) -> void: ## somebody drove into them: shunted, stopped, hazards on
	shaken = maxf(shaken, randf_range(5.0, 8.0) + k * .25); speed *= .15; dir.y = 0; knock = dir.normalized() * minf(k * .45, 6.0); hp = maxf(5.0, hp - k * 2.5); alarm = 0.0

var fast := 1.0; var soft_ := 1.0 ## what whoever is driving brings to it
func drive_step(dt: float, skill := 1) -> float:
	## Weight, grip and springs. The tyres can only do so much at once: turn too hard or yank the handbrake and the back steps out. Returns impact speed.
	var top: float = spec[5] * (1.1 if skill >= 35 else 1.0) * fast * clampf(.4 + hp / 100.0, .4, 1.0); var pull: float = spec[6] * .86; var mu: float = spec[7] * (1.12 if skill >= 10 else 1.0) * 11.5
	var off := not firm and not Town.on_road(global_position.x, global_position.z); if off: top *= .72; mu *= .80
	if damp > .3: mu *= .86
	var sp := absf(speed); var gear := fmod(sp / maxf(top, 1.0) * 4.6, 1.0); var a := 0.0
	if throttle > 0: a = pull * throttle * (1.0 - pow(clampf(sp / top, 0, 1), 1.6)) * (.80 + .28 * sin(gear * PI)) * (2.2 if speed < -.5 else 1.0) * smoothstep(-.4, 1.2, sp + .5)
	elif brake > 0: a = -(15.0 * spec[7] if speed > .2 else 4.5 * clampf(1.0 + speed / 7.0, 0, 1))
	if throttle <= 0 and brake <= 0: a = -signf(speed) * minf(.80 + sp * .055, sp / maxf(dt, .001))
	var grade := 0.0 if firm else Hill.tilt(global_position.x, global_position.z).dot(Vector2(-global_basis.z.x, -global_basis.z.z)); var g := -9.8 * 1.25 * grade
	if sp > top * (1.0 + maxf(-grade * signf(speed), 0.0) * 1.6): a = -signf(speed) * 6.0
	elif absf(grade) > .012 and not (sp < .4 and throttle <= 0 and (brake > 0 or hand or absf(grade) < .03)): a += g # it runs away downhill, and has to be driven up
	if hand and sp > .1: a -= signf(speed) * minf(6.5, sp / maxf(dt, .001))
	speed += a * dt
	# steering: quick at a crawl, calm at speed, and it unwinds faster than it winds on
	var want := steer_in * signf(1.0) * (absf(steer_in) * .45 + .55); steer = lerpf(steer, want, 1.0 - exp(-dt * (6.0 if absf(want) > absf(steer) else 9.5)))
	if G.world and self == G.world.player.car and float(G.s.get("units", 0.0)) > 3.0: steer = clampf(steer + sin(Time.get_ticks_msec() * .0011) * minf(.30, (float(G.s.units) - 3.0) * .05), -1.0, 1.0) # one too many
	var lock := lerpf(.62, .13, clampf(sp / 26.0, 0, 1)) * (1.25 if hand else 1.0); var ask := speed * tan(steer * lock) / float(spec[4]); var most := mu / maxf(sp, 3.0) * (1.95 if hand else 1.06)
	ask = clampf(ask, -most, most); yawr = lerpf(yawr, ask, 1.0 - exp(-dt * (5.0 if hand else 8.5))); var dy := yawr * dt; rotation.y -= dy
	var u := speed * cos(dy) - lat * sin(dy); var v := lat * cos(dy) - speed * sin(dy) # the car turned; its momentum has not yet
	var hold := mu * (.33 if hand else 1.0) * dt; skid = move_toward(skid, clampf((absf(v) - 1.6) / 4.0, 0, 1), dt * 5.0); v = move_toward(v, 0.0, hold + absf(v) * (.6 if hand else 3.2) * dt); speed = u; lat = v; slip = atan2(lat, maxf(absf(speed), .5))
	var fwd := -global_basis.z; velocity = fwd * speed + global_basis.x * lat; velocity.y = 0.0; var before := velocity.length(); var dir := velocity.normalized()
	velocity *= World.sk; move_and_slide(); velocity /= World.sk; var impact := 0.0
	for i in get_slide_collision_count():
		var n := get_slide_collision(i).get_normal(); if absf(n.y) > .7: continue
		var hit := absf(dir.dot(n)) * before; impact = maxf(impact, hit); var other := get_slide_collision(i).get_collider()
		if other is Car and hit > 3.0: other.speed = 0.0; other.global_position -= n * .15; other.hp -= hit * .8; other.rock(-n, hit)
		elif other is Parking.Stood and hit > 1.2: other.shove(-n, hit, get_slide_collision(i).get_position())
		if throttle > 0 and absf(speed) < 5.0 and other is StaticBody3D: # a post, a bin, a trolley: scrape round it, never stop dead against it
			var sh := get_slide_collision(i).get_collider_shape() as CollisionShape3D
			if sh and sh.shape is BoxShape3D and maxf(sh.shape.size.x, sh.shape.size.z) < 1.5: var rt := global_basis.x; move_and_collide(rt * (1.0 if rt.dot(global_position - sh.global_position) >= 0.0 else -1.0) * 1.8 * dt)
		if hit > 1.0: var loc := global_basis.inverse() * n; lat += loc.x * hit * .35; yawr += loc.x * hit * .05 * signf(speed); ride_v += Vector3(-hit * .02, loc.z * hit * .11, -loc.x * hit * .11)
	if impact > 1.0: speed *= 1.0 - clampf(impact / maxf(before, .1), 0, .85) if impact < before * .9 else -.14
	if impact > 6.0: hp = maxf(0.0, hp - impact * .7 * soft_)
	acc = acc.lerp(Vector2(yawr * speed, (speed - was_v) / maxf(dt, .001)), 1.0 - exp(-dt * 9.0)); was_v = speed; _springs(dt, true); _spin(dt, steer * lock)
	lamps.y = 1.0 if brake > 0 or hand else 0.0; _lamp()
	if hp < 35 and not smoke: _smoke()
	return impact
static var damp := 0.0; var firm := false

## Each wheel follows its own bit of ground; the body hangs over them on springs, leaning out of corners, squatting and diving.
func _springs(dt: float, hard := false) -> void:
	var b := global_basis; var o := global_position; var base := 0.0; bump = 0.0; dt = minf(dt, .034)
	for i in 4:
		var q: Vector3 = o + b * Vector3(float(L.tw) * (1.0 if i % 2 == 0 else -1.0), 0, float(L.f) if i < 2 else float(L.b)); var g := Town.height(q.x, q.z); var h := Hill.here(q.x, q.z); var rise: float = h - wh[i]; var step: float = g - wg[i] - rise; wh[i] = h; wg[i] = g
		if absf(rise) < .02 + absf(speed) * dt * .5: wy[i] += rise # the lie of the land carries it along: only a kerb is a bump, never a hill
		var d: float = g - wy[i]
		if absf(d) > 1.5: wy[i] = g; wv[i] = 0.0; continue
		if hard and step > .06 and d > .06: bump = maxf(bump, d * clampf(absf(speed) / 7.0, .15, 1.6)); ride_v.x += d * 3.0; ride_v.y += (1.0 if i < 2 else -1.0) * d * 1.7; ride_v.z += (1.0 if i % 2 == 0 else -1.0) * d * 1.7
		wy[i] += d * (1.0 - exp(-dt * (34.0 if d > 0 else 22.0)))
	for i in 4: base += wy[i] * .25
	if absf(o.y - base) > 1.5: ride = Vector3.ZERO; ride_v = Vector3.ZERO
	global_position.y = base; var tr: float = L.tw * 2.0; var pit: float = ((wy[0] + wy[1]) - (wy[2] + wy[3])) * .5 / float(spec[4]); var rol: float = ((wy[0] + wy[2]) - (wy[1] + wy[3])) * .5 / tr
	var soft: float = 1.0 if type not in ["sport", "police"] else .62; if type in ["van", "suv", "camper"]: soft = 1.35
	var aim := Vector3(0.0, pit + clampf(acc.y * .0052, -.07, .055) * soft, rol + clampf(acc.x * .0082, -.10, .10) * soft) # heave, nose up, right side up
	ride_v += ((aim - ride) * Vector3(150.0, 95.0, 90.0) - ride_v * Vector3(7.5, 6.6, 6.2)) * dt; ride += ride_v * dt; ride.x = clampf(ride.x, -.07, .09)
	sway_v += (-sway * 120.0 - sway_v * 7.0) * dt; sway += sway_v * dt
	rocker.position.y = ride.x; rocker.rotation = Vector3(ride.y + sway.y, 0, ride.z - sway.x)
	for i in 4: wheels[i][0].position.y = float(L.r) + wy[i] - base

func _smoke() -> void:
	smoke = CPUParticles3D.new(); smoke.amount = 14; smoke.lifetime = 1.4; smoke.position = Vector3(0, 1.0, -spec[0] * .4); smoke.direction = Vector3.UP; smoke.initial_velocity_min = 1; smoke.initial_velocity_max = 2; smoke.gravity = Vector3(0, .8, 0); smoke.scale_amount_min = .5; smoke.scale_amount_max = 1.3
	var q := SphereMesh.new(); q.radius = .22; q.height = .44; q.radial_segments = 8; q.rings = 4; var mt := StandardMaterial3D.new(); mt.albedo_color = Color("3a3d4c"); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; q.material = mt; smoke.mesh = q; add_child(smoke)

func _spin(dt: float, st: float) -> void:
	for i in 4:
		if i < 2: wheels[i][0].rotation.y = -clampf(st, -.62, .62)
		if not (hand and i > 1): wheels[i][1].rotation.x -= speed * dt / float(spec[3])

## Somebody leaned on it or ran into it.
func rock(dir: Vector3, k: float) -> void:
	var l := global_basis.inverse() * dir; sway_v += Vector2(l.x, l.z) * k * .10
	if mode == "parked" and k > 4.5 and randf() < .25: alarm = 5.0
func _settle(dt: float) -> void: _springs(dt) # parked: just the springs
func lights(night: float) -> void:
	var on := night > .4 and mode != "parked"; beams.visible = on; var b := lamps.y; lamps.x = 1.0 if on else 0.0
	if mode == "traffic": lamps.y = 1.0 if (braking if shaken <= 0.0 else fmod(Time.get_ticks_msec() * .001, .8) < .4) else 0.0; if shaken > 0.0: lamps.x = maxf(lamps.x, lamps.y) # hazards
	if lamps.x != _on or b != lamps.y: _on = lamps.x; _lamp()
var near := true; var _on := -1.0; var braking := false

func flash(on: bool) -> void:
	if not siren: return
	var k := int(Time.get_ticks_msec() / 160) % 2 == 0; siren.light_energy = (3.0 if k else .4) if on else 0.0; var z := (1.0 if k else 2.0) if on else 0.0
	if z != lamps.z: lamps.z = z; _lamp()
