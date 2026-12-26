class_name Car
extends CharacterBody3D
## Procedural cel-shaded vehicle: AI traffic, police pursuit and arcade player handling (right-hand drive, naturally).

const T := { # length, width, height, wheel r, wheelbase, top speed, accel, grip, price, name
	hatch = [3.9, 1.72, 1.48, .31, 2.45, 27.0, 9.0, 1.0, 1400, "Corsair Nipper"], saloon = [4.6, 1.82, 1.42, .33, 2.75, 31.0, 10.0, 1.0, 5200, "Baxter 320"], van = [5.0, 1.98, 2.25, .34, 3.0, 23.0, 6.5, .85, 3600, "Tradesman 90"],
	sport = [4.35, 1.90, 1.18, .34, 2.6, 42.0, 16.0, 1.25, 38000, "Lynx GTi-R"], suv = [4.7, 1.96, 1.78, .38, 2.8, 30.0, 9.5, .95, 17500, "Marquis Tor"], police = [4.6, 1.84, 1.46, .33, 2.75, 37.0, 14.0, 1.2, 0, "Police"], taxi = [4.6, 1.82, 1.42, .33, 2.75, 31.0, 10.0, 1.0, 0, "Taxi"]}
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
var lightbar: MeshInstance3D
var stuck := 0.0; var rev := 0.0; var replan := 0.0
var owned := false
var path := []
var smoke: CPUParticles3D
var sway := Vector2.ZERO; var sway_v := Vector2.ZERO; var alarm := 0.0; var honk := 0.0; var rocker: Node3D

static func make(tp: String, c := "") -> Car:
	var v := Car.new(); v.type = tp; v.col = c if c != "" else COLS.pick_random(); v._build(); return v

func _build() -> void:
	spec = T[type]; collision_layer = 2; collision_mask = 1 | 2; motion_mode = MOTION_MODE_FLOATING
	var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(spec[1], 1.2, spec[0]); cs.shape = bx; cs.position.y = .85; add_child(cs)
	rocker = Node3D.new(); add_child(rocker); body = Node3D.new(); rocker.add_child(body)
	var key := type + col
	if not _mesh.has(key): _mesh[key] = _shape()
	var mi := MeshInstance3D.new(); mi.mesh = _mesh[key]; body.add_child(mi)
	if not _mesh.has("w"): _mesh["w"] = _wheel()
	for i in 4:
		var p := Node3D.new(); p.position = Vector3(spec[1] * .5 - .10 if i % 2 == 0 else -spec[1] * .5 + .10, spec[3], (-spec[4] if i < 2 else spec[4]) * .5); add_child(p)
		var w := MeshInstance3D.new(); w.mesh = _mesh["w"]; w.scale = Vector3(1, spec[3] / .33, spec[3] / .33); p.add_child(w); wheels.append([p, w])
	beams = MeshInstance3D.new()
	if not _mesh.has("beam"):
		var m := MK.new(); m.quad(Vector3(-2.4, .06, -2.0), Vector3(2.4, .06, -2.0), Vector3(3.4, .06, -13), Vector3(-3.4, .06, -13), Color("fff0c0"), [Vector2(.1, .5), Vector2(.9, .5), Vector2(.9, 0), Vector2(.1, 0)], Vector3.UP); _mesh["beam"] = m.commit(Mats.named("glow"))
	beams.mesh = _mesh["beam"]; beams.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(beams); beams.visible = false
	if type == "police":
		siren = OmniLight3D.new(); siren.position.y = 1.9; siren.omni_range = 9; siren.light_energy = 0; siren.light_color = Color("2f6bff"); add_child(siren)
		lightbar = MeshInstance3D.new(); var m := MK.new(); m.kind = 5; m.box(Vector3(0, 0, 0), Vector3(1.15, .13, .28), Color("2f6bff")); lightbar.mesh = m.commit(Mats.toon(0.0)); lightbar.position = Vector3(0, spec[2] + .06, .1); lightbar.visible = false; body.add_child(lightbar)

func _wheel() -> ArrayMesh:
	var m := MK.new(); m.cyl(Vector3(-.11, 0, 0), Vector3(.11, 0, 0), .33, .33, 14, Color("1a1b26"))
	for s: float in [-1.0, 1.0]:
		m.cyl(Vector3(.112 * s, 0, 0), Vector3(.120 * s, 0, 0), .21, .20, 12, Color("aeb6c8"))
		for q in 5: m.box(Vector3(.122 * s, sin(q * TAU / 5) * .12, cos(q * TAU / 5) * .12), Vector3(.01, .07, .07), Color("3a3f52"))
	return m.commit(Mats.toon(0.0))

func _shape() -> ArrayMesh:
	var m := MK.new(); var L: float = spec[0]; var W: float = spec[1]; var H: float = spec[2]; var r: float = spec[3]
	var c := Color(col) if type != "police" else Color("f4f6fa"); var g := Color("1b2740"); var hw := W * .5
	var z := L * .5; var sill := .24; var belt := .86 if type != "suv" else 1.0; var pr: Array # side profile: z, top
	match type:
		"van": pr = [[-z, .62], [-z + .12, .95], [-z + .75, 1.12], [-z + 1.45, H], [z - .08, H], [z, H - .1]]
		"sport": pr = [[-z, .48], [-z + .25, .62], [-z + 1.55, .80], [-z + 2.2, H], [-z + 3.0, H], [z - .35, .86], [z, .78]]
		"hatch": pr = [[-z, .60], [-z + .12, .80], [-z + .92, .94], [-z + 1.55, H], [z - .75, H], [z - .12, .95], [z, .70]]
		"suv": pr = [[-z, .72], [-z + .14, .98], [-z + 1.1, 1.10], [-z + 1.7, H], [z - .45, H], [z - .1, 1.1], [z, .8]]
		_: pr = [[-z, .56], [-z + .15, .76], [-z + 1.25, .92], [-z + 1.95, H], [z - 1.45, H], [z - .72, .98], [z - .06, .92], [z, .66]]
	var half := func(y: float) -> float: # tumblehome
		return hw * (1.0 if y <= belt else lerpf(1.0, .80 if type != "van" else .95, clampf((y - belt) / (H - belt), 0, 1)))
	m.kind = 3
	var top_at := func(q: float) -> float:
		for i in pr.size() - 1: if q <= pr[i + 1][0]: return lerpf(pr[i][1], pr[i + 1][1], (q - pr[i][0]) / (pr[i + 1][0] - pr[i][0]))
		return pr[-1][1]
	# lower body slab with arches, sliced along z
	var zs := []; var n := 26
	for i in n + 1: zs.append(lerpf(-z, z, float(i) / n))
	for p in pr: zs.append(p[0])
	zs.sort()
	for i in zs.size() - 1:
		var a: float = zs[i]; var b: float = zs[i + 1]
		if b - a < .004: continue
		var ta: float = minf(top_at.call(a), belt); var tb: float = minf(top_at.call(b), belt)
		var arch := func(q: float) -> float:
			var o := sill
			for s: float in [-1.0, 1.0]: var dx := absf(q - s * spec[4] * .5); if dx < r + .07: o = maxf(o, r + sqrt(maxf(0, (r + .07) * (r + .07) - dx * dx)) * .98)
			return o
		var ba: float = minf(arch.call(a), ta - .05); var bb: float = minf(arch.call(b), tb - .05)
		var na := hw * (1.0 - .10 * smoothstep(.80, 1.0, absf(a) / z)); var nb := hw * (1.0 - .10 * smoothstep(.80, 1.0, absf(b) / z))
		var cc := c
		if type == "police": cc = c
		for s: float in [-1.0, 1.0]:
			var q := [Vector3(na * s, ba, a), Vector3(nb * s, bb, b), Vector3(nb * s, tb, b), Vector3(na * s, ta, a)]
			if s < 0: m.quad(q[0], q[1], q[2], q[3], cc)
			else: m.quad(q[1], q[0], q[3], q[2], cc)
		if top_at.call((a + b) * .5) <= belt + .02 or true: m.quad(Vector3(-na, ta, a), Vector3(-nb, tb, b), Vector3(nb, tb, b), Vector3(na, ta, a), c.darkened(.04))
		m.quad(Vector3(na, ba, a), Vector3(nb, bb, b), Vector3(-nb, bb, b), Vector3(-na, ba, a), Color("15151f"))
	for s: float in [-1.0, 1.0]: # nose and tail caps
		var tt: float = pr[0][1] if s < 0 else pr[-1][1]; var w2 := hw * .90
		if s < 0: m.quad(Vector3(w2, sill, -z), Vector3(-w2, sill, -z), Vector3(-w2, minf(tt, belt), -z), Vector3(w2, minf(tt, belt), -z), c)
		else: m.quad(Vector3(-w2, sill, z), Vector3(w2, sill, z), Vector3(w2, minf(tt, belt), z), Vector3(-w2, minf(tt, belt), z), c)
	# greenhouse
	var gh := pr.filter(func(p): return p[1] > belt - .02); var zz := []
	for p in gh: zz.append(p)
	var f0 := [zz[0][0], belt]; var f1 := [zz[-1][0], belt]
	for i in pr.size() - 1:
		if pr[i][1] < belt and pr[i + 1][1] >= belt: f0 = [lerpf(pr[i][0], pr[i + 1][0], (belt - pr[i][1]) / (pr[i + 1][1] - pr[i][1])), belt]
		if pr[i][1] >= belt and pr[i + 1][1] < belt: f1 = [lerpf(pr[i][0], pr[i + 1][0], (belt - pr[i][1]) / (pr[i + 1][1] - pr[i][1])), belt]
	var line := [f0] + zz.filter(func(p): return p[1] > belt + .001 and p[0] > f0[0] and p[0] < f1[0]) + [f1]
	for i in line.size() - 1:
		var a: Array = line[i]; var b: Array = line[i + 1]; var ha: float = half.call(a[1]); var hb: float = half.call(b[1])
		var roofy: bool = absf(a[1] - H) < .12 and absf(b[1] - H) < .12; var bonnet: bool = maxf(a[1], b[1]) < belt + .28 and type != "sport"
		var glass: bool = not roofy and not bonnet
		var cc := g if glass else c
		m.quad(Vector3(-ha, a[1], a[0]), Vector3(-hb, b[1], b[0]), Vector3(hb, b[1], b[0]), Vector3(ha, a[1], a[0]), cc)
		if glass: # pillars
			for s: float in [-1.0, 1.0]:
				var o := Vector3(0, .012, -.012 if i == 0 else .012); var pw := .07
				var A := Vector3(ha * s, a[1], a[0]) + o; var B := Vector3(hb * s, b[1], b[0]) + o; var iw := Vector3(-pw * s, 0, 0)
				if s < 0: m.quad(A, B, B + iw, A + iw, c)
				else: m.quad(A + iw, B + iw, B, A, c)
		for s: float in [-1.0, 1.0]:
			var q := [Vector3(hw * s, belt, a[0]), Vector3(hw * s, belt, b[0]), Vector3(hb * s, b[1], b[0]), Vector3(ha * s, a[1], a[0])]
			var sidec := g if not (type == "van" and a[0] > -.2) else c
			if s < 0: m.quad(q[0], q[1], q[2], q[3], sidec)
			else: m.quad(q[1], q[0], q[3], q[2], sidec)
			if roofy and type != "van": # B pillar + gutter
				var mz: float = lerpf(a[0], b[0], .5)
				m.box(Vector3((hw + half.call(H)) * .5 * s + .004 * s, (belt + H) * .5, mz), Vector3(.05 + (hw - half.call(H)), H - belt, .09), c)
			if roofy: m.box(Vector3(half.call(H) * s, H - .03, (a[0] + b[0]) * .5), Vector3(.06, .07, b[0] - a[0] + .1), c)
	# trim: lights, plates, bumpers, handles, mirrors
	m.kind = 0
	for s: float in [-1.0, 1.0]:
		m.kind = 4; m.box(Vector3(s * hw * .66, minf(pr[0][1], belt) - .10, -z - .005), Vector3(.38, .13, .06), Color("fff4d8")); m.box(Vector3(s * hw * .72, minf(pr[-1][1], belt) - .10, z + .005), Vector3(.30, .15, .06), Color("ff2f3f")); m.kind = 0
		m.box(Vector3(s * (hw + .10), belt + .06, -z + 1.75 if type != "van" else -z + 1.25), Vector3(.16, .12, .08), c.darkened(.2)); m.box(Vector3(s * (hw + .005), belt - .14, .25), Vector3(.03, .03, .16), Color("15151f"))
		m.box(Vector3(s * (hw + .002), .52, -.42), Vector3(.012, .62, .015), Color("15151f")); m.box(Vector3(s * (hw + .002), .52, .62), Vector3(.012, .62, .015), Color("15151f"))
	m.box(Vector3(0, .34, -z - .02), Vector3(W * .86, .16, .10), Color("23252f")); m.box(Vector3(0, .34, z + .02), Vector3(W * .86, .16, .10), Color("23252f"))
	m.box(Vector3(0, .44, -z - .075), Vector3(.52, .115, .012), Color("f4f1ea")); m.box(Vector3(0, .56, z + .045), Vector3(.52, .115, .012), Color("ffd23f"))
	if type == "police":
		for s: float in [-1.0, 1.0]:
			for q in 12: m.box(Vector3(s * (hw + .006), .60 + (q % 2) * .15, -z + .75 + int(q / 2) * .56), Vector3(.012, .15, .28), Color("1f4fd0")); m.box(Vector3(s * (hw + .006), .60 + (q % 2) * .15, -z + 1.03 + int(q / 2) * .56), Vector3(.012, .15, .28), Color("e8ff3a"))
		m.box(Vector3(0, H + .05, .1), Vector3(1.2, .10, .30), Color("23407a"))
	if type == "taxi": m.kind = 4; m.box(Vector3(0, H + .09, .1), Vector3(.5, .16, .2), Color("ffd23f"))
	return m.commit(Mats.toon(0.006))

# ------------------------------------------------------------------ driving
func set_driver(h: Human) -> void:
	driver = h; if h == null: return
	h.reparent(body, false) if h.get_parent() else body.add_child(h)
	h.transform = Transform3D(Basis().scaled(Vector3.ONE * .9), Vector3(spec[1] * .21, (.42 if type != "sport" else .22) - .45 * .9 + (.25 if type in ["van", "suv"] else 0.0) - .06, .08 if type != "van" else -.75)); h.play("drive")

func enter_traffic(tw: Town, a: int, b: int, tt: float) -> void:
	town = tw; mode = "traffic"; node_a = a; node_b = b; elen = town.nodes[a].distance_to(town.nodes[b]); t = tt * elen; cruise = randf_range(7.5, 11.5); _lane()

func _lane() -> void:
	var a: Vector3 = town.nodes[node_a]; var b: Vector3 = town.nodes[node_b]; var d := (b - a).normalized(); var l := Vector3(d.z, 0, -d.x) * 1.6
	var p := a + d * t + l; p.y = Town.height(p.x, p.z); global_position = p; rotation.y = atan2(-d.x, -d.z)

func traffic_step(dt: float, blockers: Array) -> void:
	var a: Vector3 = town.nodes[node_a]; var b: Vector3 = town.nodes[node_b]; var d := (b - a).normalized()
	var want := cruise; var f := -global_basis.z
	if elen - t < 14.0: want = minf(want, 4.5)
	for o in blockers: # anything ahead in our lane
		if o == self or not is_instance_valid(o): continue
		var r: Vector3 = o.global_position - global_position; var ahead := r.dot(f)
		if ahead > 0.0 and ahead < 4.0 + speed * 1.1 and absf(r.dot(global_basis.x)) < 1.7 and absf(r.y) < 2.0: want = minf(want, maxf(0.0, (ahead - 4.6) * 1.3)); if ahead < 5.0: want = 0.0
	speed = move_toward(speed, want, (6.0 if want > speed else 16.0) * dt); stuck = stuck + dt if speed < .3 else 0.0
	t += speed * dt
	if t >= elen - 3.0:
		var opts := []
		for x in town.tadj[node_b]: if x != node_a: opts.append(x)
		if opts.is_empty(): opts = [node_a]
		var nx: int = opts.pick_random(); node_a = node_b; node_b = nx; elen = town.nodes[node_a].distance_to(town.nodes[node_b]); t = 3.0
		a = town.nodes[node_a]; b = town.nodes[node_b]; d = (b - a).normalized()
	var l := Vector3(d.z, 0, -d.x) * 1.6; var p := a + d * t + l
	var pos := global_position.lerp(p, 1.0 - exp(-dt * 7.0)); pos.y = Town.height(pos.x, pos.z)
	var mv := pos - global_position; global_position = pos
	if mv.length() > .004: rotation.y = lerp_angle(rotation.y, atan2(-mv.x, -mv.z), 1.0 - exp(-dt * 6.0))
	_spin(dt, angle_difference(rotation.y, atan2(-d.x, -d.z)))

func drive_step(dt: float, skill := 1) -> float:
	## Arcade handling with a drift window. Returns impact speed.
	var top: float = spec[5] * (1.1 if skill >= 35 else 1.0) * clampf(.4 + hp / 100.0, .4, 1.0); var acc: float = spec[6]; var grip: float = spec[7] * (1.15 if skill >= 10 else 1.0)
	var off := not Town.on_road(global_position.x, global_position.z); if off: top *= .72
	if throttle > 0: speed = move_toward(speed, top * throttle, acc * (1.0 - .6 * clampf(speed / top, 0, 1)) * dt * (2.6 if speed < 0 else 1.0))
	elif brake > 0: speed = move_toward(speed, -8.0, (24.0 if speed > 0 else 6.0) * dt)
	else: speed = move_toward(speed, 0, 3.5 * dt)
	if speed > top: speed = move_toward(speed, top, 12 * dt)
	if hand: speed = move_toward(speed, 0, 9 * dt)
	steer = lerpf(steer, steer_in, 1.0 - exp(-dt * 9.0))
	var sp := absf(speed); var turn := steer * lerpf(2.4, 1.15, clampf(sp / 32.0, 0, 1)) * clampf(sp / 5.0, 0, 1) * signf(speed) * (1.45 if hand else 1.0)
	rotation.y -= turn * dt
	var want_slip := steer * clampf((sp - 9.0) / 16.0, 0, 1) * (.75 if hand else .22) / grip
	slip = lerpf(slip, want_slip, 1.0 - exp(-dt * (6.0 if hand else 4.0)))
	var fwd := -global_basis.z.rotated(Vector3.UP, slip); velocity = fwd * speed; var before := sp
	move_and_slide(); var impact := 0.0
	if get_slide_collision_count() > 0:
		for i in get_slide_collision_count():
			var n := get_slide_collision(i).get_normal(); if absf(n.y) > .7: continue
			var hit := absf(fwd.dot(n)) * before; impact = maxf(impact, hit)
			var other := get_slide_collision(i).get_collider()
			if other is Car and hit > 3.0: other.speed = 0.0; other.global_position -= n * .15; other.hp -= hit * .8
		if impact > 1.0: speed *= 1.0 - clampf(impact / maxf(before, .1), 0, .85)
	var g := Town.height(global_position.x, global_position.z); global_position.y = lerpf(global_position.y, g, 1.0 - exp(-dt * 14.0))
	if impact > 6.0: hp = maxf(0.0, hp - impact * .7)
	_spin(dt, -steer * .45); body.rotation.z = lerpf(body.rotation.z, steer * clampf(sp / 25.0, 0, 1) * .07, dt * 6); body.rotation.x = lerpf(body.rotation.x, (throttle - brake * signf(speed)) * .022, dt * 5)
	if hp < 35 and not smoke: _smoke()
	return impact

func _smoke() -> void:
	smoke = CPUParticles3D.new(); smoke.amount = 14; smoke.lifetime = 1.4; smoke.position = Vector3(0, 1.0, -spec[0] * .4); smoke.direction = Vector3.UP; smoke.initial_velocity_min = 1; smoke.initial_velocity_max = 2; smoke.gravity = Vector3(0, .8, 0); smoke.scale_amount_min = .5; smoke.scale_amount_max = 1.3
	var q := SphereMesh.new(); q.radius = .22; q.height = .44; q.radial_segments = 8; q.rings = 4; var mt := StandardMaterial3D.new(); mt.albedo_color = Color("3a3d4c"); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; q.material = mt; smoke.mesh = q; add_child(smoke)

func _spin(dt: float, st: float) -> void:
	for i in 4:
		if i < 2: wheels[i][0].rotation.y = clampf(st, -.6, .6)
		wheels[i][1].rotation.x -= speed * dt / spec[3]

## Somebody leaned on it or ran into it.
func rock(dir: Vector3, k: float) -> void:
	var l := global_basis.inverse() * dir; sway_v += Vector2(l.x, l.z) * k * .10
	if mode == "parked" and k > 4.5 and randf() < .25: alarm = 5.0
func _settle(dt: float) -> void: # springs
	sway_v += (-sway * 120.0 - sway_v * 7.0) * dt; sway += sway_v * dt; rocker.rotation = Vector3(sway.y, 0, -sway.x)

func lights(night: float) -> void: beams.visible = night > .4 and mode != "parked"

func flash(on: bool) -> void:
	if not siren: return
	var k := int(Time.get_ticks_msec() / 160) % 2 == 0; siren.light_energy = (3.0 if k else .4) if on else 0.0; lightbar.visible = on and k
