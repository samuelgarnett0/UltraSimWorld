class_name Trains
extends Node3D
## Two platforms, two trains. They come out of the tunnel, stop, stand with the doors open and go again. The line carries on whether you are there or not.
const HALF := 27.4      # half the length of three carriages
const STOP := -57.55    # the middle of a train standing at the buffers
const AWAY := -62.0     # far enough back to be wholly inside the tunnel
const TOP := 11.0
var w: World
var runs := []          # one for each line
static var _mat: ShaderMaterial

func setup(world: World) -> void:
	w = world; var m := Bend.stand(Transform3D(Basis(), Vector3(-58, 0, -177.4))); transform = m * Transform3D(Basis(), Vector3(58, 0, 177.4)) # the whole line turns with the station
	if _mat == null: _mat = Mats.named("street_rail").duplicate(); _mat.set_shader_parameter("west", Town.PIT[0] + .2)
	for i in 2:
		var n := Node3D.new(); n.position = Vector3(STOP, -.88, Places.LINE[i]); n.position.y = -1.2; add_child(n); var cars := []
		for q in 3:
			var mi := MeshInstance3D.new(); mi.mesh = Street.mesh("rail", "train_mid" if q == 1 else "train_cab"); mi.material_override = _mat; mi.position.x = (q - 1) * 17.95; mi.rotation.y = PI if q == 2 else 0.0; mi.visibility_range_end = 170.0; n.add_child(mi); cars.append(mi)
		var sb := StaticBody3D.new(); sb.collision_layer = 1; var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(HALF * 2.0, 3.4, 2.8); cs.shape = bx; sb.add_child(cs); add_child(sb)
		runs.append({node = n, cars = cars, box = bx, cs = cs, z = Places.LINE[i], st = "stand" if i == 0 else "gone", t = randf_range(20, 45) if i == 0 else randf_range(8, 25), off = 0.0 if i == 0 else AWAY, v = 0.0, hit = 0.0}); _place(runs[-1])

func _place(q: Dictionary) -> void:
	q.node.position.x = STOP + q.off; var W: float = Town.PIT[0]; var out := false
	for c: MeshInstance3D in q.cars: c.visible = STOP + q.off + c.position.x + 9.4 > W; out = out or c.visible
	var a := maxf(W, STOP + q.off - HALF); var b: float = STOP + q.off + HALF; q.cs.disabled = b - a < .5
	if not q.cs.disabled: q.box.size.x = b - a; q.cs.position = Vector3((a + b) * .5, .9, q.z)
func heard(p: Vector3) -> Array: ## how loud the nearest moving train is, and how fast it is going
	var k := 0.0; var s := 1.0; p = to_local(p)
	for q in runs:
		if q.v < .2: continue
		var n: Vector3 = Vector3(clampf(p.x, Town.PIT[0], maxf(Town.PIT[0], STOP + q.off + HALF)), 0, q.z); var l := clampf(1.0 - n.distance_to(p) / 90.0, 0, 1); l = l * l * .8
		if l > k: k = l; s = .55 + q.v / TOP * .6
	return [k, s]
func _announce(l: String, p: Vector3) -> void: if to_local(p).distance_to(Vector3(-45, 0, -172)) < 46.0 and not w.inside: Au.play("chime", 1.0, -6); UI.toast(l, UI.TEAL)
const GONE := ["Dorchester South", "London, upper tiers", "Southampton Central", "Yeovil, eventually"]
const LATE := ["This is due to a swan.", "This is due to leaves. In April.", "We are sorry. We are not that sorry.", "Please mind the gap and each other."]

func tick(dt: float, p: Vector3) -> void:
	for q in runs:
		q.t -= dt; q.hit = maxf(0.0, q.hit - dt)
		match q.st:
			"gone":
				if q.t < 0.0: q.st = "in"; q.v = TOP; _announce("Platform %d: stand back, a train is arriving." % (runs.find(q) + 1), p)
			"in": # brakes so as to stop exactly at the buffers
				var left: float = -q.off; q.v = minf(q.v, sqrt(maxf(0.0, 2.0 * 1.15 * left)) + .06); q.off = minf(0.0, q.off + q.v * dt); _place(q)
				if left < .02: q.off = 0.0; q.v = 0.0; q.st = "stand"; q.t = randf_range(28, 55); _place(q); if p.distance_to(Vector3(-50, 0, q.z)) < 60.0: Au.play("hiss", 1.0, -7)
			"stand":
				if q.t < 0.0:
					q.st = "out"
					if p.distance_to(Vector3(-50, 0, q.z)) < 60.0: Au.play("whistle", 1.0, -10)
				elif q.t < 9.0 and q.t + dt >= 9.0: _announce("Platform %d for %s. %s" % [runs.find(q) + 1, GONE.pick_random(), LATE.pick_random()], p)
			"out":
				q.v = minf(TOP, q.v + .95 * dt); q.off -= q.v * dt; _place(q)
				if q.off < AWAY: q.st = "gone"; q.v = 0.0; q.t = randf_range(22, 60)
		if q.v > 1.6 and q.hit <= 0.0 and w.inside == null and p.y < -.45 and absf(p.z - q.z) < 1.9 and p.x > STOP + q.off - HALF - .4 and p.x < STOP + q.off + HALF + .7: q.hit = 3.0; w.player.struck(Vector3(1.0 if q.st == "in" else -1.0, 0, .2).normalized(), q.v + 3.0); Au.play("crash", .8, -2)
