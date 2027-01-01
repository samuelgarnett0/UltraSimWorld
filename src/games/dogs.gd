class_name Dogs
extends Booth
## The races at Dead Cert: six computer greyhounds round a floodlit track, every ten minutes. Nothing is fixed. The prices come from running
## the same race a couple of hundred times out of sight, then keeping a slice for the shop.
const L := 56.0; const RR := 20.0; const LAP := L * 2.0 + TAU * RR; const DIST := LAP + 42.0; const SX := -20.0; const KEEP := .84
const NAMES := ["Mother's Kettle", "Low Tide", "Bin Day", "Second Helping", "Grey Heron", "Nine Lives", "Whistling Kate", "Slow News", "Copper Beech", "Mind The Step", "Late Again", "Harbour Master", "Vinegar Tom", "Lampost Larry", "Not My Dog", "Biscuit Barrel", "Tuesday's Child", "Chesil Flyer", "Knees Of Glass", "Who Let Who Out", "Gravy Train", "Sofa So Good", "Postman's Fear", "Lead Balloon"]
const SILK := [["d63a3f", "f7f3ea"], ["2f6fc4", "f7f3ea"], ["f2f1ea", "1b2230"], ["20242e", "f7f3ea"], ["e8842c", "1b2230"], ["1b2230", "f2f1ea"]]
const FRAC := [[1, 3], [1, 2], [4, 6], [4, 5], [1, 1], [6, 5], [6, 4], [7, 4], [2, 1], [9, 4], [5, 2], [3, 1], [7, 2], [4, 1], [9, 2], [5, 1], [6, 1], [7, 1], [8, 1], [10, 1], [12, 1], [14, 1], [16, 1], [20, 1], [25, 1], [33, 1]]
const STAKES := [1, 2, 5, 10, 20, 50, 100, 200]
## One running of it. No pictures: just where everybody is.
class Sim:
	var d: Array; var s := []; var o := []; var v := []; var luck := []; var wob := []; var gap := []; var home := []; var t := 0.0; var r: RandomNumberGenerator; var bumps := []
	func _init(dogs: Array, rr: RandomNumberGenerator) -> void:
		d = dogs; r = rr
		for i in 6: s.append(0.0); o.append(.55 + i * .95); v.append(0.0); luck.append(r.randfn(0.0, .24)); wob.append(0.0); gap.append(maxf(0.0, .10 + r.randfn(0.0, .05) - d[i].early * .08))
	func step(dt: float) -> void:
		t += dt; var was := s.duplicate()
		for i in 6:
			var q: Dictionary = d[i]
			if t < gap[i]: continue
			var pr: float = was[i] / Dogs.DIST; var want: float = 15.4 + q.str * .30 + luck[i] + wob[i] + q.early * .42 * (1.0 - 2.0 * pr) + q.stay * .42 * (2.0 * pr - 1.0)
			wob[i] = wob[i] * (1.0 - dt * .5) + r.randfn(0.0, .55) * sqrt(dt); var bend := Dogs.bend(was[i]); if bend: want *= .955 + q.rail * .010
			if was[i] > Dogs.DIST: want = maxf(5.0, 15.0 - (was[i] - Dogs.DIST) * .32)
			var to: float = o[i] if was[i] < 14.0 else (.45 + (1.0 - q.rail) * 1.5)
			for j in 6:
				if j == i: continue
				var ds: float = was[j] - was[i]; var dd: float = o[j] - o[i]
				if ds > 0.0 and ds < 2.3 and absf(dd) < .58: want = minf(want, v[j] + .35); to = o[j] + (.75 if dd <= 0.0 or o[j] < .9 else -.75)
				if absf(ds) < 1.5 and absf(dd) < .62: o[i] -= signf(dd if dd != 0.0 else i - j) * dt * 1.1; if bumps.size() < 30 and absf(ds) < .8 and absf(dd) < .30 and was[i] > 20.0: v[i] *= 1.0 - dt * .35; bumps.append([t, i, j])
			v[i] = lerpf(v[i], want, 1.0 - exp(-dt * 1.35)); o[i] = clampf(move_toward(o[i], to, dt * 1.15), .35, 6.2)
			s[i] = was[i] + v[i] * dt * (Dogs.RR / (Dogs.RR + o[i] * .5) if bend else 1.0)
			if was[i] < Dogs.DIST and s[i] >= Dogs.DIST: home.append([i, t - dt + dt * (Dogs.DIST - was[i]) / maxf(.001, s[i] - was[i])])
	func over() -> bool: return home.size() == 6
	func order() -> Array: ## first to last
		if over(): var h := home.duplicate(); h.sort_custom(func(a, b): return a[1] < b[1]); return h.map(func(q): return q[0])
		var l := range(6); l.sort_custom(func(a, b): return s[a] > s[b]); return l
static func bend(s: float) -> bool: var u := fposmod(s + SX + L * .5, LAP); return (u > L and u < L + PI * RR) or u > L * 2.0 + PI * RR
static func spot(s: float, o: float) -> Transform3D: ## where that is on the sand, facing the way they run. The rail is always on their left
	var u := fposmod(s + SX + L * .5, LAP); var b := PI * RR; var p: Vector3; var f: Vector3
	if u < L: p = Vector3(-L * .5 + u, 0, RR + o); f = Vector3.RIGHT
	elif u < L + b: var a := (u - L) / RR; p = Vector3(L * .5 + sin(a) * (RR + o), 0, cos(a) * (RR + o)); f = Vector3(cos(a), 0, -sin(a))
	elif u < L * 2.0 + b: p = Vector3(L * .5 - (u - L - b), 0, -RR - o); f = Vector3.LEFT
	else: var a := (u - L * 2.0 - b) / RR; p = Vector3(-L * .5 - sin(a) * (RR + o), 0, -cos(a) * (RR + o)); f = Vector3(-cos(a), 0, sin(a))
	return Transform3D(Basis(Vector3.UP, atan2(-f.x, -f.z)), p)
## Six runners for a race: how good, how quick away, how strong at the end, and whether they like the rail
static func card(seed_: int) -> Array:
	var r := RandomNumberGenerator.new(); r.seed = seed_; var nm := NAMES.duplicate(); var o := []
	for i in 6: o.append({n = nm.pop_at(r.randi() % nm.size()), str = clampf(r.randfn(0.0, .85), -1.7, 1.9), early = r.randf(), stay = r.randf(), rail = r.randf(), wins = 0, two = 0, form = ""})
	for q in o:
		for k in 5: q.form += str(clampi(roundi(3.5 - q.str * 1.5 + r.randfn(0.0, 1.2)), 1, 6))
		q.say = "Fast out of the trap" if q.early > .78 else ("Finishes like a train" if q.stay > .78 else ("Loves the rail" if q.rail > .8 else ("Runs wide" if q.rail < .15 else ["Honest sort", "Ran on well last time", "Had a sausage this morning", "Blows hot and cold", "Kennel's quietly keen", "Easily led"][r.randi() % 6])))
	return o
static func tryout(c: Array, n: int, r: RandomNumberGenerator) -> void: ## n more practice runs, for the prices
	for k in n:
		var m := Sim.new(c, r); while not m.over() and m.t < 40.0: m.step(.1)
		var h := m.order(); c[h[0]].wins += 1; c[h[0]].two += 1; c[h[1]].two += 1
static func price(chance: float) -> Array: ## the longest fraction that still leaves the shop its slice
	var d := KEEP * Perk.w("ba_odds", 1.05) / maxf(chance, .001); var b: Array = FRAC[0]
	for q in FRAC: if 1.0 + float(q[0]) / q[1] <= d: b = q
	return b
static func said(q: Array) -> String: return "EVENS" if q[0] == q[1] else "%d/%d" % q

var dogs := []; var sim: Sim; var run_ := []; var ran := 0; var phase := "form"; var pick := 0; var stake := 2; var two := false; var bt := []; var from := []; var acc := 0.0; var pt := 0.0; var call_ := ""; var call_t := 0.0; var lead_ := -1; var hare: Node3D; var traps: Node3D; var gates := []; var last := []; var net := 0.0; var rows := []; var look_ := Vector3.ZERO; var eye_ := Vector3.ZERO; var slow := 1.0; var bet_ := {}; var sand: MeshInstance3D; var old_eye: Camera3D
func info() -> Array: return ["THE DOGS", 0.0, 0, ""]
func _title() -> void: pass
func view() -> void: cam.fov = 40.0; cam.near = .1; cam.far = 420.0

func build() -> void:
	vp.transparent_bg = false; old_eye = Beast.eye; Beast.eye = null; var e := cam.environment; e.background_mode = Environment.BG_COLOR; e.background_color = Color("1c2f55"); e.ambient_light_color = Color("cdd3ea"); e.ambient_light_energy = 1.0; e.fog_enabled = true; e.fog_mode = Environment.FOG_MODE_DEPTH; e.fog_light_color = Color("2a4472"); e.fog_depth_begin = 45.0; e.fog_depth_end = 170.0; e.fog_density = .8
	_sky(); sun.light_color = Color("fff3da"); sun.light_energy = 1.2; sun.rotation_degrees = Vector3(-55, 158, 0); _ground(); _stand(); _meeting()
func _ring(m: MK, a: float, b: float, y: float, col: Color, alt := Color(0, 0, 0, 0)) -> void:
	var n := 84
	for i in n:
		var u0 := LAP * i / n - SX - L * .5; var u1 := LAP * (i + 1) / n - SX - L * .5; var p := spot(u0, a).origin; var q := spot(u1, a).origin; var r := spot(u1, b).origin; var s := spot(u0, b).origin; var up := Vector3(0, y, 0)
		m.quad(p + up, q + up, r + up, s + up, col if alt.a < .5 or i % 2 else alt, [], Vector3.UP)
func _ground() -> void:
	var m := MK.new(); m.quad(Vector3(-130, -.06, -110), Vector3(130, -.06, -110), Vector3(130, -.06, 110), Vector3(-130, -.06, 110), Color("2c5a4a"), [], Vector3.UP)
	_ring(m, -RR + .5, -1.0, -.02, Color("3a7a58"), Color("347050")); _ring(m, -1.0, 7.6, 0.0, Color("f0d9a8")); _ring(m, -1.05, -.75, .015, Color("d2b987")); _ring(m, 7.3, 7.7, .015, Color("d2b987")); _ring(m, 7.7, 11.0, .0, Color("447f63"))
	for o in [-.15, 2.2, 4.4]: _ring(m, o, o + .10, .010, Color("e4cb98")) # raked
	var fx := spot(DIST, 0).origin.x; m.quad(Vector3(fx - .12, .02, RR - .5), Vector3(fx + .12, .02, RR - .5), Vector3(fx + .12, .02, RR + 7.4), Vector3(fx - .12, .02, RR + 7.4), Color("f7f3ea"), [], Vector3.UP); put(m, Vector3.ZERO, .0)
	m = MK.new(); var n := 66
	var rr := RandomNumberGenerator.new(); rr.seed = 3
	for i in 74: # trees over the back
		var a := spot(LAP * i / 74.0, 30.0 + rr.randf() * 6.0).origin; var h := rr.randf_range(1.6, 3.6)
		if a.z < RR: m.ball(a + Vector3(0, h * .7, 0), Vector3(rr.randf_range(2.2, 3.8), h, rr.randf_range(2.2, 3.8)), Color("1f4a44").lerp(Color("2f6350"), rr.randf()), 8, 5)
	for i in n: # both rails, on white posts
		for o in [-.45, 7.55]:
			var a := spot(LAP * i / n, o).origin; var b := spot(LAP * (i + 1) / n, o).origin; var d := (b - a).normalized(); var s := Vector3(d.z, 0, -d.x) * .025
			m.box(a + Vector3(0, .28, 0), Vector3(.06, .56, .06), Color("f4f2ea"))
			for y in [.56]: m.quad(a + Vector3(0, y, 0) - s, b + Vector3(0, y, 0) - s, b + Vector3(0, y, 0) + s, a + Vector3(0, y, 0) + s, Color("ffffff"), [], Vector3.UP); m.quad(a + Vector3(0, y - .07, 0) + s, b + Vector3(0, y - .07, 0) + s, b + Vector3(0, y, 0) + s, a + Vector3(0, y, 0) + s, Color("dfe6ee")); m.quad(b + Vector3(0, y - .07, 0) - s, a + Vector3(0, y - .07, 0) - s, a + Vector3(0, y, 0) - s, b + Vector3(0, y, 0) - s, Color("dfe6ee"))
	for z in [-1.0, 7.9]: m.box(Vector3(fx, 1.5, RR + z), Vector3(.10, 3.0, .10), Color("f7f3ea"))
	m.box(Vector3(fx, 3.05, RR + 3.45), Vector3(.14, .60, 9.1), Color("16294a")); put(m, Vector3.ZERO, .003); words("FINISH", Vector3(fx - .08, 3.05, RR + 3.45), .42, CREAM, Vector3(0, -PI * .5, 0)); words("FINISH", Vector3(fx + .08, 3.05, RR + 3.45), .42, CREAM, Vector3(0, PI * .5, 0))
	traps = Node3D.new(); vp.add_child(traps); m = MK.new()
	for i in 7: m.box(Vector3(0, .48, i * .95), Vector3(1.5, .96, .05), Color("33598c"))
	m.box(Vector3(0, .99, 2.85), Vector3(1.56, .08, 5.8), Color("274a78")); m.box(Vector3(-.76, .48, 2.85), Vector3(.05, .96, 5.75), Color("22406a")); put(m, Vector3.ZERO, .004, traps); traps.position = Vector3(SX - .35, 0, RR + .55 - .475)
	for i in 6:
		var g := Node3D.new(); traps.add_child(g); g.position = Vector3(.78, .94, .475 + i * .95); var b := MK.new(); for k in 5: b.box(Vector3(0, -.44, -.34 + k * .17), Vector3(.03, .84, .03), Color("e8edf2"))
		b.box(Vector3(0, -.03, 0), Vector3(.05, .10, .86), Color(SILK[i][0])); put(b, Vector3.ZERO, .003, g); gates.append(g)
	hare = Node3D.new(); vp.add_child(hare); m = MK.new(); m.ball(Vector3(0, .26, 0), Vector3(.13, .13, .24), Color("f7f3ea")); m.ball(Vector3(0, .38, -.22), Vector3(.09, .09, .10), Color("f7f3ea")); m.box(Vector3(.04, .52, -.20), Vector3(.04, .20, .02), Color("ffb0c0")); m.box(Vector3(-.04, .52, -.20), Vector3(.04, .20, .02), Color("ffb0c0")); m.box(Vector3(0, .08, 0), Vector3(.12, .14, .4), Color("d63a3f")); put(m, Vector3.ZERO, .004, hare)
func _stand() -> void:
	var m := MK.new(); var z0 := RR + 11.5
	for i in 7: m.box(Vector3(0, .35 + i * .42, z0 + i * .95), Vector3(74, .70 + i * .1, .95), Color("3b5680").lerp(Color("54719c"), i / 7.0))
	m.box(Vector3(0, 3.2, z0 + 7.6), Vector3(76, 6.4, .5), Color("22365c")); m.box(Vector3(0, 6.6, z0 + 3.6), Vector3(78, .30, 9.6), Color("e6ebf0")); m.box(Vector3(0, 6.35, z0 - 1.15), Vector3(78, .75, .16), Color("d63a3f"))
	for x in range(-36, 37, 12): m.box(Vector3(x, 3.2, z0 + .2), Vector3(.18, 6.4, .18), Color("cfd8e2"))
	for k in 6: # boards along the far side of the grass
		var x := -40.0 + k * 16.0; m.box(Vector3(x, .55, -RR - 11.0), Vector3(15.0, 1.1, .2), Color(["16294a", "1f8fa6", "d63a3f", "f2c23c", "16294a", "1f8fa6"][k]))
	for k in 5: var x := -32.0 + k * 16.0; m.box(Vector3(x, .5, RR + 8.9), Vector3(15.4, 1.0, .16), Color(["1f8fa6", "16294a", "e8842c", "16294a", "1f8fa6"][k]))
	put(m, Vector3.ZERO, .004); var ad := ["DEAD CERT", "COASTLINE JOINERY", "TIDEWELL HAULAGE", "FRESH & SAVE", "THE HARBOUR INN", "DEAD CERT"]
	for k in 6: words(ad[k], Vector3(-40.0 + k * 16.0, .55, -RR - 10.88), .72, CREAM if k != 3 else DK)
	for k in 5: words(ad[4 - k], Vector3(-32.0 + k * 16.0, .5, RR + 8.80), .62, CREAM, Vector3(0, PI, 0))
	words("DEAD CERT STADIUM", Vector3(0, 6.35, z0 - 1.25), .62, CREAM, Vector3(0, PI, 0))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var cp := MK.new(); cp.ball(Vector3(0, .62, 0), Vector3(.13, .15, .13), Color.WHITE, 7, 5); cp.box(Vector3(0, .26, 0), Vector3(.40, .52, .24), Color(.62, .62, .62)); mm.mesh = cp.commit(null); mm.instance_count = [180, 300, 420][G.settings.quality]
	var r := RandomNumberGenerator.new(); r.seed = 5
	for i in mm.instance_count: var row := r.randi() % 7; mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, r.randf_range(-.4, .4)), Vector3(r.randf_range(-36, 36), .72 + row * .47, z0 + row * .95 - .1))); mm.set_instance_color(i, Color(["e8c6a4", "7f98c4", "d9dfe8", "3a4f78", "c87a5a", "8a5a48", "4aa0b8", "e4d4b8"][r.randi() % 8]))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; var mt := StandardMaterial3D.new(); mt.vertex_color_use_as_albedo = true; mt.roughness = 1.0; mt.metallic_specular = 0.0; mt.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON; mi.material_override = mt; vp.add_child(mi)
	for x in [-46.0, 46.0]: # floodlights
		for z in [-34.0, 24.0]: _lamp(x, z)
func _lamp(x: float, z: float) -> void:
	var p := MK.new(); p.cyl(Vector3.ZERO, Vector3(0, 15, 0), .22, .14, 8, Color("8fa2bc")); p.box(Vector3(0, 15.6, 0), Vector3(3.4, 1.7, .3), Color("5a6f90")); var n := put(p, Vector3(x, 0, z), .004); n.rotation.y = atan2(-x, -z)
	for i in 8: glow(Vector3(.62, .62, .1), Vector3(-1.2 + .8 * (i % 4), 15.2 + .8 * (i / 4), .2), Color("fffbe6"), n)
## The dog's own shape again, a touch fatter, between the shoulders and the hips: a jacket that bends when it does
static func jacket(b: Beast, i: int) -> MeshInstance3D:
	var a: Array = b.mi.mesh.surface_get_arrays(0); var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var z0: float = b.J[2].z + (b.J[2].z - b.J[0].z) * .22; var z1: float = b.J[0].z; var lo := minf(z0, z1); var hi := maxf(z0, z1); var mid: float = b.J[1].y - b.H * .30
	var U := PackedVector2Array(); U.resize(V.size()); for k in V.size(): U[k] = Vector2((V[k].z - lo) / maxf(hi - lo, .01), V[k].y - mid); V[k] += N[k].normalized() * .009
	var O := PackedInt32Array()
	for k in range(0, I.size(), 3):
		var ok := false; for j in 3: var u := U[I[k + j]]; if u.x > -.05 and u.x < 1.05 and u.y > -.01: ok = true
		if ok: O.append_array([I[k], I[k + 1], I[k + 2]])
	var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = V; r[Mesh.ARRAY_NORMAL] = N; r[Mesh.ARRAY_TEX_UV] = U; r[Mesh.ARRAY_BONES] = a[Mesh.ARRAY_BONES]; r[Mesh.ARRAY_WEIGHTS] = a[Mesh.ARRAY_WEIGHTS]; r[Mesh.ARRAY_INDEX] = O; var ms := ArrayMesh.new(); ms.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r)
	if _js == null: _js = Shader.new(); _js.code = "shader_type spatial; render_mode cull_disabled, specular_disabled; uniform vec4 a : source_color; uniform vec4 b : source_color; uniform float bars = 0.0; void fragment(){ if (UV.x < 0.0 || UV.x > 1.0 || UV.y < 0.0) discard; vec3 c = a.rgb; if (bars > .5 && fract(UV.x * 3.5) > .5) c = b.rgb; if (UV.x < .05 || UV.x > .95 || UV.y < .012) c = b.rgb; ALBEDO = c; ROUGHNESS = 1.0; } void light(){ float k = smoothstep(.05, .22, dot(NORMAL, LIGHT)); DIFFUSE_LIGHT += mix(.30, 1.0, k) * LIGHT_COLOR / PI * ATTENUATION; }"
	var mt := ShaderMaterial.new(); mt.shader = _js; mt.set_shader_parameter("a", Color(SILK[i][0])); mt.set_shader_parameter("b", Color(SILK[i][1])); mt.set_shader_parameter("bars", 1.0 if i == 5 else 0.0)
	var q := MeshInstance3D.new(); q.mesh = ms; q.skin = b.mi.skin; q.material_override = mt; b.sk.add_child(q); q.skeleton = NodePath(".."); return q
static func _blob() -> MeshInstance3D: ## the dark patch it stands on
	var q := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(.62, 1.25); q.mesh = p; q.position = Vector3(.10, .022, .02); if _sh == null: _sh = Shader.new(); _sh.code = "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never; void fragment(){ float d = length((UV - .5) * 2.0); ALBEDO = vec3(.16, .14, .22); ALPHA = .46 * (1.0 - smoothstep(.45, 1.0, d)); }"
	var m := ShaderMaterial.new(); m.shader = _sh; q.material_override = m; return q
static var _js: Shader; static var _sh: Shader

# ------------------------------------------------------------ a meeting
func _meeting() -> void: ## the next six
	var no := int(G.s.get("dogrun", 0)); dogs = card(hash([no, "dogs", 11])); ran = 0; phase = "form"; pt = 0.0; pick = -1; call_ = ""; last = []; slow = 1.0; banner = []; for b in bt: b.queue_free()
	bt = []; var cs := Beast.coats("grey")
	for i in 6: var b := Beast.make("grey", cs[(i * 5 + no) % cs.size()], .97 + .012 * (i % 4)); vp.add_child(b); jacket(b, i); b.mi.visibility_range_end = 60.0; b.lo.visibility_range_begin = 60.0; b.lo.visibility_range_end = 0.0; bt.append(b); b.pose({up = .35, wag = .25}); b.add_child(_blob()); b.position = Vector3(SX + 3.4, 0, RR + .55 + i * .95); b.rotation.y = -PI * .5
	for g in gates: g.rotation.z = 0.0
	hare.position = Vector3(SX + 14.0, 0, RR - .75); hare.rotation.y = -PI * .5; msg = ""; buttons(); eye_ = Vector3(SX + 10.0, 1.5, RR + 1.6); look_ = Vector3(SX + 3.4, .4, RR + 3.6); cam.look_at_from_position(eye_, look_)
func ready_() -> bool: return ran >= 220
func chance(i: int, top2 := false) -> float: return (float(dogs[i].two) + .8) / (ran + 2.4) if top2 else (float(dogs[i].wins) + .5) / (ran + 3.0)
func buttons() -> void:
	for k in btns: btns[k].queue_free()
	btns.clear()
	if phase == "form": b("go", "", 0, _off, UI.CORAL, 330.0); b("mud", "", 1, func(): mud = not mud; Au.play("tick"); _words(), UI.CORAL, 230.0); b("two", "", 1, func(): two = not two; Au.play("tick"); _words(), UI.PAPER, 190.0); b("up", "+", 2, _stake.bind(1), UI.PAPER, 74.0); b("dn", "-", 2, _stake.bind(-1), UI.PAPER, 74.0); _words()
	elif phase == "done": b("next", "NEXT RACE", 0, _again, UI.CORAL, 260.0)
var mud := false
func _stake(d: int) -> void: stake = clampi(stake + d, 0, STAKES.size() - 1); Au.play("tick"); _words()
func _words() -> void:
	if not btns.has("go"): return
	var m := UI.margin(); btns.go.t = "PICK A DOG" if pick < 0 else ("PUT £%d ON" % STAKES[stake]); btns.go.position = Vector2(size.x - m - 330, size.y - 104); btns.two.position = Vector2(size.x - m - 330 - 200, size.y - 104); btns.go.off = pick < 0 or not ready_(); btns.two.t = "TO WIN" if not two else "TOP TWO"; btns.up.position = Vector2(size.x - m - 330 - 10 - 190 - 24 - 74, size.y - 104); btns.dn.position = btns.up.position - Vector2(74 + 120, 0)
	btns.mud.visible = G.s.dirty >= STAKES[0]; if G.s.dirty < STAKES[stake] or Wash.barred(): mud = false
	btns.mud.t = "DIRTY MONEY" if mud else "CLEAN MONEY"; btns.mud.off = G.s.dirty < STAKES[stake]; btns.mud.position = Vector2(size.x - m - 230, size.y - 104 - 88)
	for k in btns: btns[k].queue_redraw()
func _again() -> void: G.advance(10); Au.play("ok"); _meeting()
func _off() -> void: ## money down, dogs in, hare running
	if phase != "form" or pick < 0 or not ready_(): return
	var st: float = STAKES[stake]
	if Wash.barred(): Au.play("no"); msg = "BARRED. COME BACK NEXT WEEK"; return
	if mud:
		if Wash.bet(st): Wash.caught(w)
	elif not G.can_pay(st): Au.play("no"); msg = "YOU HAVEN'T GOT £%d" % int(st); return
	if not mud and not G.pay(st): return
	var f := price(chance(pick, two)); bet_ = {i = pick, st = st, pays = 1.0 + float(f[0]) / f[1], two = two, f = f, mud = mud}; net -= st; G.s.dogrun = int(G.s.get("dogrun", 0)) + 1; G.add_xp("gambling", 6 + st * .3); G.s.stats.casino = float(G.s.stats.get("casino", 0.0)) - st
	sim = Sim.new(dogs, R); phase = "in"; pt = 0.0; acc = 0.0; lead_ = -1; msg = ""; from = []; for i in 6: from.append(bt[i].position)
	buttons(); _say("They're going in")
func _say(s: String) -> void: call_ = s; call_t = t
func tap(p: Vector2, _i: int) -> void:
	if phase == "form":
		for i in rows.size(): if (rows[i] as Rect2).has_point(p): pick = i; msg = ""; Au.play("tick"); bt[i].shake(); _words()
	elif phase == "done" and pt > 1.0: _again()
func tick(d: float) -> void:
	if ran < 220 and phase == "form": tryout(dogs, 4, R); ran += 4; if ran >= 220: _words()
	pt += d
	match phase:
		"form":
			for i in 6: bt[i].look = cam.position if i == pick else null; bt[i].pose({up = .5, wag = .9} if i == pick else {up = .35, wag = .2, sniff = 1.0 if fmod(t + i * 2.3, 11.0) < 2.5 else 0.0}); bt[i].tick(d, 0.0)
			var z: float = bt[pick].position.z if pick >= 0 else RR + 3.0 + sin(t * .22) * .5; var near := pick >= 0
			_cam(Vector3(SX + (6.4 if near else 11.6), .74 if near else 1.35, z + (.3 if near else 1.2)), Vector3(SX + 3.4, .42 if near else .25, z + (.72 if near else 1.75)), d * 2.6, 36.0)
		"in": # up to the gates, and the hare comes round
			var k := smoothstep(0.0, 1.0, pt / 2.2)
			for i in 6: var a: Vector3 = from[i]; var b_ := Vector3(SX - .15, 0, a.z); bt[i].position = a.lerp(b_, k); bt[i].look = null; bt[i].pose({up = .4, wag = .1, low = .4 * k}); bt[i].tick(d, 0.0 if k <= 0.0 or k >= 1.0 else 1.5)
			hare.transform = spot(lerpf(-44.0, 7.0, clampf(pt / 3.3, 0.0, 1.0)), -.85); _cam(Vector3(SX + 5.2, 1.1, RR + 6.4), Vector3(SX - .2, .5, RR + 2.6), d * 3.0, 40.0)
			if pt > 3.0: phase = "run"; pt = 0.0; Au.play("slam", 1.5, -3); _say("And they're off!")
		"run": _run(d)
		"done": _after(d)
func _run(d: float) -> void:
	var o := sim.order(); var lead: float = sim.s[o[0]]; slow = move_toward(slow, .30 if lead > DIST - 5.0 and sim.home.size() < 2 and sim.s[o[0]] - sim.s[o[1]] < 3.0 else 1.0, d * 3.5); var dd := d * slow; acc += dd
	while acc >= .05: from = [sim.s.duplicate(), sim.o.duplicate()]; sim.step(.05); acc -= .05
	if from.size() != 2: from = [sim.s.duplicate(), sim.o.duplicate()]
	var k := acc / .05; var mid := Vector3.ZERO
	for i in 6:
		var x := spot(lerpf(from[0][i], sim.s[i], k), lerpf(from[1][i], sim.o[i], k)); var yaw: float = atan2(sim.o[i] - from[1][i], maxf(.05, sim.s[i] - from[0][i])) * .8; x.basis = x.basis * Basis(Vector3.UP, -yaw); bt[i].transform = Transform3D(x.basis.scaled(bt[i].scale), x.origin); bt[i].pose({up = .15, wag = 0.0, low = .25}); bt[i].tick(dd, sim.v[i])
	for g in gates: g.rotation.z = move_toward(g.rotation.z, 1.75, d * 14.0)
	var hs := lead + clampf(9.0 - pt * .0, 7.0, 9.0); hare.transform = spot(minf(hs, DIST + 26.0), -.85); for i in 3: mid += bt[o[i]].position * [.5, .3, .2][i]
	# trackside, then from the middle, then side on at the line
	if lead < 16.0: _cam(Vector3(SX + 13.0 + lead * .55, .75, RR + 4.6), mid + Vector3(0, .4, 0), d * 5.0, 44.0)
	elif lead < DIST - 40.0: var c := Vector3(mid.x * .52, 3.4, mid.z * .30); _cam(c, mid + Vector3(0, .4, 0), d * 3.4, clampf(rad_to_deg(2.0 * atan(clampf((lead - sim.s[o[4]]) * .5 + 1.2, 2.4, 5.0) / size.aspect() * 1.15 / maxf(4.0, c.distance_to(mid)))), 9.0, 40.0))
	else: var fx := spot(DIST, 0).origin.x; var near := smoothstep(DIST - 36.0, DIST - 2.0, lead); _cam(Vector3(lerpf(fx - 9.0, fx + .4, near), 1.15, RR - 5.6), mid.lerp(Vector3(fx, .5, RR + 1.6), near * near * .55) + Vector3(0, .35, 0), d * 4.0, 38.0)
	if o[0] != lead_ and pt > 1.4 and (t - call_t > 1.6 or lead_ < 0): _call(o)
	elif t - call_t > 3.4 and lead < DIST - 6.0: _call(o, true)
	if fmod(pt, .30) < d and sim.home.is_empty(): Au.play("stepgrass", randf_range(1.5, 1.9), -17)
	if sim.home.size() > 0 and last.is_empty(): last = [sim.home[0]]; Au.play("cheer", 1.0, -5)
	if sim.over(): _pay()
func _call(o: Array, same := false) -> void:
	var a: String = dogs[o[0]].n; var b_: String = dogs[o[1]].n; var z: String = dogs[o[5]].n; var lead: float = sim.s[o[0]]; var g: float = lead - sim.s[o[1]]; lead_ = o[0]; var l := []
	if lead > DIST - 45.0: l = ["Round the last, and it's %s!" % a, "%s and %s, neck and neck!" % [a, b_] if g < .8 else "%s in front, %s flying!" % [a, b_], "Here comes %s!" % b_ if g < 1.6 else "%s has got this!" % a]
	elif same: l = ["%s, by %s" % [a, "a nose" if g < .4 else ("half a length" if g < .9 else ("a length" if g < 1.7 else "daylight"))], "%s is tucked in second" % b_, "%s has seen a squirrel" % z, "%s has time to think about it" % a if g > 2.0 else "Nothing in it"]
	else: l = ["%s hits the front" % a, "%s takes it up on the rail" % a if sim.o[o[0]] < 1.0 else "%s goes round the lot of them" % a, "It's %s now, from %s" % [a, b_]]
	_say(l.pick_random())
func _pay() -> void:
	var o := sim.order(); last = o; phase = "done"; pt = 0.0; slow = 1.0; var hit: bool = o[0] == bet_.i or (bet_.two and o[1] == bet_.i); var g := 0.0
	var tm: Array = sim.home.duplicate(); tm.sort_custom(func(a, b_): return a[1] < b_[1]); var by: float = (tm[1][1] - tm[0][1]) * 15.0; _say("%s, by %s" % [dogs[o[0]].n, "a whisker" if by < .15 else ("a head" if by < .4 else ("half a length" if by < .9 else "%d length%s" % [roundi(by), "" if roundi(by) == 1 else "s"]))])
	if hit: g = snappedf(bet_.st * bet_.pays, .01); G.earn(g); net += g; G.s.stats.laundered += minf(g, bet_.st) if bet_.get("mud", false) else 0.0; G.s.stats.casino = float(G.s.stats.get("casino", 0.0)) + g; Au.play("good"); G.s.needs.fun = clampf(G.s.needs.fun + 8, 0, 100); G.add_xp("gambling", 10)
	else: Au.play("no", .8, -4)
	bet_.got = g; msg = ""; var w_: Beast = bt[o[0]]; for i in 6: bt[i].visible = i == o[0]
	w_.position = Vector3(6.0, 0, RR + 3.0); w_.rotation.y = -PI * .5 - .35; w_.pose({sit = 1.0, wag = 1.0, up = .8}); w_.snap(); hare.position.y = -5.0; eye_ = Vector3(9.4, .75, RR + 3.1); look_ = Vector3(6.0, .42, RR + 3.65); cam.look_at_from_position(eye_, look_); buttons()
func _after(d: float) -> void:
	var w_: Beast = bt[last[0]]; w_.look = cam.position; w_.tick(d, 0.0); if fmod(pt, 5.0) > 3.9 and fmod(pt, 5.0) - d <= 3.9: w_.bark(); Au.play("bark", 1.0, -8)
	_cam(Vector3(8.7 + sin(t * .3) * .3, .74, RR + 3.1), Vector3(6.0, .42, RR + 3.62), d * 2.0, 34.0)
func _cam(p: Vector3, l: Vector3, k: float, f: float) -> void:
	var e := 1.0 - exp(-k); eye_ = eye_.lerp(p, e); look_ = look_.lerp(l, minf(1.0, e * 1.6)); cam.fov = lerpf(cam.fov, f, e); cam.look_at_from_position(eye_, look_)
func leave() -> void:
	Beast.eye = old_eye; if net != 0.0: UI.toast("%s on the dogs." % (("Up %s" if net > 0.0 else "Down %s") % G.gbp(absf(net))), UI.TEAL if net > 0.0 else UI.CORAL)

# ------------------------------------------------------------ the screen
func chip(i: int, p: Vector2, z: float) -> void: ## a trap number on its own colours
	var r := Rect2(p, Vector2(z, z)); hud.draw_rect(r.grow(2.0), Color("0a0f22")); hud.draw_rect(r, Color(SILK[i][0]))
	if i == 5: for k in 2: hud.draw_rect(Rect2(p + Vector2(z * (.2 + .4 * k), 0), Vector2(z * .2, z)), Color(SILK[i][1]))
	var c := Color(SILK[i][1]) if i != 5 else Color("ff5a5a"); var s := str(i + 1); var f := int(z * .74); var l := UI.F_TITLE.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x; hud.draw_string_outline(UI.F_TITLE, p + Vector2((z - l) * .5, z * .77), s, HORIZONTAL_ALIGNMENT_LEFT, -1, f, 4 if i == 5 else 0, Color("0a0f22")); hud.draw_string(UI.F_TITLE, p + Vector2((z - l) * .5, z * .77), s, HORIZONTAL_ALIGNMENT_LEFT, -1, f, c)
func fit(s: String, w_: float, z: int) -> int:
	while z > 14 and UI.F_TITLE.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x > w_: z -= 1
	return z
func _hud() -> void:
	var m := UI.margin(); var ww := minf(size.x * .47, 640.0)
	match phase:
		"form":
			tx("THE DOGS", Vector2(m, 62), 48); tx("DEAD CERT STADIUM, 279 METRES", Vector2(m + 236, 60), 22, GOLD); rows = []; var y0 := 88.0; var h := minf(84.0, (size.y - y0 - 126.0) / 6.0)
			for i in 6:
				var q: Dictionary = dogs[i]; var r := Rect2(Vector2(m, y0 + i * h), Vector2(ww, h - 8.0)); rows.append(r); var on_ := i == pick; UI.bar(hud, r, Color("1d6f8c") if on_ else Color(0, 0, 0, .84), 1, GOLD if on_ else Color(1, 1, 1, .16), .10); var z := h - 24.0; chip(i, r.position + Vector2(12, 8), z)
				var x := r.position.x + z + 28.0; var pr := said(price(chance(i, two))) if ready_() else "..."; tx(q.n.to_upper(), Vector2(x, r.position.y + h * .42), fit(q.n.to_upper(), ww - z - 170.0, 28), CREAM, false, 0)
				hud.draw_string(UI.F_BODY, Vector2(x, r.position.y + h * .74), "%s   %s" % [q.form, q.say], HORIZONTAL_ALIGNMENT_LEFT, ww - z - 150.0, 18, Color(CREAM, .72)); var l := UI.F_TITLE.get_string_size(pr, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x; tx(pr, Vector2(r.end.x - l - 30.0, r.position.y + h * .60), 34, GOLD, false, 0)
			if btns.has("up"): var c: Vector2 = btns.dn.position + Vector2(74 + 60, 56); tx("£%d" % STAKES[stake], c, 40, CREAM, true)
			var line := msg if msg != "" else ("%s in your pocket" % G.gbp(G.s.cash)).to_upper(); if pick >= 0 and ready_() and msg == "": var f := price(chance(pick, two)); line = "PAYS %s IF IT COMES IN" % G.gbp(STAKES[stake] * (1.0 + float(f[0]) / f[1])) # on both counts, stake included
			tx(line, Vector2(m, size.y - 50), 26, CORAL_ if msg != "" else GOLD)
		"in", "run":
			var o := sim.order(); for i in 6: var me: bool = o[i] == bet_.i; var p := Vector2(m, 40 + i * 50); _place(o[i], p, me)
			if phase == "run": tx("%.1f" % minf(sim.t, sim.home[0][1] if not sim.home.is_empty() else 99.0), Vector2(size.x - m - 96, 128), 48)
			var left := clampf(sim.order().map(func(i): return sim.s[i])[0] / DIST, 0.0, 1.0); hud.draw_rect(Rect2(Vector2(size.x * .3, size.y - 121), Vector2(size.x * .4, 6)), Color(0, 0, 0, .6)); for i in 6: hud.draw_circle(Vector2(size.x * (.3 + .4 * clampf(sim.s[i] / DIST, 0, 1)), size.y - 118), 9.0 if i == bet_.i else 6.0, Color(SILK[i][0])); hud.draw_arc(Vector2(size.x * (.3 + .4 * clampf(sim.s[i] / DIST, 0, 1)), size.y - 118), 9.0 if i == bet_.i else 6.0, 0, TAU, 18, CREAM if i != 2 else DK, 2.0)
			_calls()
		"done":
			tx("RESULT", Vector2(m, 62), 48)
			for i in 6: var k := clampf(pt * 5.0 - i * .5, 0.0, 1.0); var q: int = last[i]; var me: bool = q == bet_.i; var r := Rect2(Vector2(m - (1.0 - k) * 300.0, 88 + i * 58), Vector2(ww * .82, 52)); UI.bar(hud, r, Color("1d6f8c") if me else Color(0, 0, 0, .84), 1, GOLD if me else Color(1, 1, 1, .16), .10); tx(["1ST", "2ND", "3RD", "4TH", "5TH", "6TH"][i], r.position + Vector2(16, 36), 26, GOLD if i == 0 else Color(CREAM, .7), false, 0); chip(q, r.position + Vector2(82, 7), 38); tx(dogs[q].n.to_upper(), r.position + Vector2(136, 36), fit(dogs[q].n.to_upper(), ww * .82 - 170.0, 27), CREAM, false, 0)
			var hit: bool = bet_.got > 0.0; var z := int(lerpf(110, 72, clampf(pt * 5.0, 0, 1))); tx("+" + G.gbp(bet_.got) if hit else "NOT TODAY", Vector2(size.x * .74, 110), z, GOLD if hit else CORAL_, true, 14); tx("%s AT %s" % [dogs[bet_.i].n.to_upper(), said(bet_.f)], Vector2(size.x * .74, 150), 24, CREAM, true); _calls()
func _place(i: int, p: Vector2, me: bool) -> void:
	if me: UI.bar(hud, Rect2(p - Vector2(8, 5), Vector2(300, 48)), Color(0, 0, 0, .8), 1, GOLD, .12); tx(dogs[i].n.to_upper(), p + Vector2(52, 29), fit(dogs[i].n.to_upper(), 220.0, 26), GOLD)
	chip(i, p, 38)
const CORAL_ := Color("ff6a5e")
func _calls() -> void:
	if call_ == "": return
	var l := UI.F_TITLE.get_string_size(call_, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x + 60.0; var k := clampf((t - call_t) * 7.0, 0.0, 1.0); var p := Vector2(size.x * .5 - l * .5, size.y - 92.0 + (1.0 - k) * 24.0); if phase == "done": p.x = UI.margin()
	UI.bar(hud, Rect2(p, Vector2(l, 54)), Color(0, 0, 0, .86 * k), 1, Color(GOLD, k), .16); hud.draw_string(UI.F_TITLE, p + Vector2(28, 38), call_, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color(CREAM, k))
func _sky() -> void: ## a dusk going over, and a few stars
	var q := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 200.0; s.height = 400.0; s.radial_segments = 24; s.rings = 12; s.flip_faces = true; q.mesh = s; var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = "shader_type spatial; render_mode unshaded, fog_disabled, depth_draw_never; varying vec3 d; float h(vec2 p){ return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5); } void vertex(){ d = normalize(VERTEX); } void fragment(){ float y = clamp(d.y, 0.0, 1.0); vec3 c = mix(vec3(.60,.34,.42), vec3(.16,.22,.46), smoothstep(.0, .22, y)); c = mix(c, vec3(.035,.055,.17), smoothstep(.16, .62, y)); float b = smoothstep(.45, .55, sin(d.x * 7.0 + d.z * 3.0 + sin(d.z * 11.0)) * .5 + .5 - abs(y - .10) * 7.0); c = mix(c, vec3(.82,.52,.50), b * .35); vec2 g = vec2(atan(d.z, d.x) * 34.0, d.y * 40.0); vec2 f = fract(g) - .5; float r = h(floor(g)); c += vec3(.9,.95,1.0) * step(.965, r) * smoothstep(.10, .02, length(f)) * smoothstep(.12, .35, y); ALBEDO = c; }"
	q.material_override = m; q.extra_cull_margin = 100.0; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; vp.add_child(q); cam.far = 420.0
