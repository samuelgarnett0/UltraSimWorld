class_name Parking
extends Node3D
## Every car that is just standing there: down the kerbs, on drives, in the car parks. Light stand-ins, solid, that rock when leaned on and
## get shunted when hit; the moment you break into one it becomes a proper car.
const NEAR := 38.0
const KINDS := ["hatch", "hatch", "city", "city", "saloon", "estate", "suv", "suv", "hatch", "van", "saloon", "sport"]
const PAINT := ["cfd6e4", "cfd6e4", "f4f1ea", "f4f1ea", "15151f", "15151f", "5d6274", "5d6274", "2a3560", "2a3560", "7fb4d8", "3f6f8f", "b3202f", "19808a", "2d6f5a", "6b2350", "d9772f", "8d97a6"]
var w: World
var slots := []      # [place, facing, kind, paint, number]
var grid := {}       # 25 m squares -> which slots are in them
var here := {}       # slot -> the car standing there now
var empty := {}      # slots whose car has been driven off, and the day it went
var _t := 0.0
static var _wheels := {}

class Stood extends StaticBody3D:
	var type := "hatch"; var col := "b3202f"; var at := 0; var home := Vector3.ZERO
	var mode := "parked"; var speed := 0.0; var owned := false; var hp := 100.0; var spec: Array; var alarm := 0.0
	var rocker := Node3D.new(); var lean := Vector3.ZERO; var sway := Vector2.ZERO; var sway_v := Vector2.ZERO; var push := Vector3.ZERO; var spin := 0.0; var lampv := Vector4.ZERO; var shells := []; var cry := 0.0
	func rock(dir: Vector3, k: float) -> void:
		var l := global_basis.inverse() * dir; sway_v += Vector2(l.x, l.z) * k * .10; set_process(true)
		if k > 4.5 and alarm <= 0.0 and randf() < .30: alarm = 7.0
	func shove(dir: Vector3, hit: float, where: Vector3) -> void: ## somebody drove into it
		push += dir * hit * .34; push.y = 0.0; var arm := where - global_position; spin += clampf((arm.z * dir.x - arm.x * dir.z) * hit * .055, -1.6, 1.6); hp -= hit * .8; rock(dir, hit)
	func _process(dt: float) -> void:
		dt = minf(dt, .034)
		sway_v += (-sway * 120.0 - sway_v * 7.0) * dt; sway += sway_v * dt; rocker.rotation = lean + Vector3(sway.y, 0, -sway.x)
		if push.length_squared() > .01 or absf(spin) > .02:
			move_and_collide(push * dt); rotation.y += spin * dt; push = push.move_toward(Vector3.ZERO, 7.5 * dt); spin = move_toward(spin, 0.0, 2.6 * dt); settle()
		if alarm > 0.0:
			alarm -= dt; cry -= dt; if cry <= 0.0: cry = .9; Au.play("alarm", 1.15, -10)
			var on := 1.0 if fmod(alarm, .7) < .35 and alarm > 0.0 else 0.0
			if lampv.x != on: lampv.x = on; lampv.y = on; for q in shells: q.set_instance_shader_parameter("lamp", lampv)
		elif push == Vector3.ZERO and absf(spin) < .02 and sway_v.length_squared() < .00004 and sway.length_squared() < .00004: set_process(false)
	func settle() -> void: ## all four tyres on whatever is under them: road, kerb or both
		var L: Dictionary = Car.info[type]; var h := []; var o := global_position; var b := Basis(Vector3.UP, global_rotation.y)
		for i in 4: var q: Vector3 = o + b * Vector3(float(L.tw) * (1.0 if i % 2 == 0 else -1.0), 0, float(L.f) if i < 2 else float(L.b)); h.append(Town.height(q.x, q.z))
		global_position.y = (h[0] + h[1] + h[2] + h[3]) * .25; lean = Vector3(((h[0] + h[1]) - (h[2] + h[3])) * .5 / (float(L.b) - float(L.f)), 0, ((h[0] + h[2]) - (h[1] + h[3])) * .5 / (float(L.tw) * 2.0)); rocker.rotation = lean

func setup(world: World) -> void:
	w = world; var r := RandomNumberGenerator.new(); r.seed = 60607
	for p in w.town.backs.parks: add(p[0], p[1], p[2] if p.size() > 2 else KINDS[r.randi() % KINDS.size()], p[3] if p.size() > 3 else PAINT[r.randi() % PAINT.size()])
	for q in JSON.parse_string(FileAccess.get_file_as_string("res://assets/land/parks.json")): if q[4]: add(Vector3(q[0], Town.height(q[0], q[1]), q[1]), Vector3(q[2], 0, q[3]), KINDS[r.randi() % KINDS.size()], PAINT[r.randi() % PAINT.size()])
	_kerbs(r); _county(r)
func add(p: Vector3, f: Vector3, kind: String, paint: String) -> void:
	if not Buses.bay_clear(w.town, p): return
	var k := Vector2i(floori(p.x / 25.0), floori(p.z / 25.0)); if not grid.has(k): grid[k] = []
	for m: Rect2 in Town.MOUTHS: if m.grow(1.6).has_point(Bend.back(p.x, p.z)): return # keep the way in clear
	if Closes.mouth(Bend.un(p), 1.6): return
	for i in grid[k]: if slots[i][0].distance_squared_to(p) < 5.0: return
	grid[k].append(slots.size()); slots.append([p, f, kind, paint, slots.size() * 37 % 9000])
## And the same down every street out in the county
func _county(r: RandomNumberGenerator) -> void:
	var T := w.town; var forks := PackedVector2Array(); for i in T.nodes.size(): if T.fork[i] == 1 and T.nodes[i].z < Land.EDGE: forks.append(Vector2(T.nodes[i].x, T.nodes[i].z))
	for o in Land.roads:
		if o.k != "s" or o.ring or o.n in ["Undercliff Drive"]: continue
		for s: float in [-1.0, 1.0]:
			var full := r.randf_range(.45, .75) if r.randf() < .6 else r.randf_range(.12, .35); var owed := 12.0; var run := 0
			for i in range(1, o.p.size()):
				var A: Vector3 = o.p[i - 1]; var B: Vector3 = o.p[i]; owed -= Vector2(B.x - A.x, B.z - A.z).length(); if owed > 0.0: continue
				var d := B - A; d.y = 0; d = d.normalized(); var p: Vector3 = B + Vector3(d.z, 0, -d.x) * s * (o.hw - .84); var v := Vector2(p.x, p.z); var ok := run < 5 and r.randf() < full
				if ok: for f in forks: if f.distance_squared_to(v) < 210.0: ok = false; break
				if ok and Land.over(p.x, p.z, Land.roads.find(o), 1.0): ok = false
				if not ok: run = 0; owed = r.randf_range(3.0, 6.0); continue
				run += 1; owed = r.randf_range(5.6, 6.4); p.y = Town.height(p.x, p.z); add(p, d * (s if r.randf() < .86 else -s), KINDS[r.randi() % KINDS.size()], PAINT[r.randi() % PAINT.size()])
## Both sides of every road people live or shop on: one side busy, the other with a few, always gaps to cross through.
func _kerbs(r: RandomNumberGenerator) -> void:
	var T := w.town; var done := {}
	for a in T.grid.size(): # along the streets as they were drawn, then out to where they really are
		for b: int in T.gtadj[a]:
			var key := Vector2i(mini(a, b), maxi(a, b)); if done.has(key): continue
			done[key] = true; var A: Vector3 = T.grid[key.x]; var B: Vector3 = T.grid[key.y]; var L := A.distance_to(B); if L < 24.0: continue
			var d := (B - A) / L; var busy := 1.0 if r.randf() < .5 else -1.0; var mid := (A + B) * .5
			if mid.z > 152.0 and mid.z < 224.0: continue # not on the bridge
			for s: float in [-1.0, 1.0]:
				var full := r.randf_range(.55, .82) if s == busy else r.randf_range(.10, .34); var t := 13.5 if L > 45.0 else 5.0; var stop := L - t; t += r.randf() * 2.0
				var side := Vector3(d.z, 0, -d.x) * s * 3.38; var run := 0
				while t < stop - 2.4:
					var p := A + d * (t + 2.4) + side
					if run < 5 and r.randf() < full and fair(p, d): run += 1; var pp := p + side.normalized() * r.randf_range(-.06, .10); add(Bend.at(pp), Bend.dir(pp.x, pp.z, d).normalized() * (s if r.randf() < .86 else -s), KINDS[r.randi() % KINDS.size()], PAINT[r.randi() % PAINT.size()]); t += r.randf_range(5.3, 6.0)
					else: run = 0; t += r.randf_range(2.4, 5.0)
func fair(p: Vector3, d: Vector3) -> bool: # room, and nobody's front door or bus stop blocked
	if w.town.places.has("fuel"): var f := Bend.un(w.town.places.fuel.pos); if absf(p.z - f.z) < 17.0 and absf(p.x - f.x) < 17.0: return false
	if absf(p.x) < 5.5 and p.z > -44.0 and p.z < 154.0: return false
	for q in w.town.grid: if Vector2(q.x - p.x, q.z - p.z).length_squared() < 150.0 and absf((q - p).dot(Vector3(d.z, 0, -d.x))) > 2.0 and absf((q - p).dot(d)) < 11.0 and _corner(q): return false
	return true
func _corner(q: Vector3) -> bool: return w.town.gtadj[w.town.grid.find(q)].size() > 2

func reach() -> float: return [70.0, 90.0, 110.0][G.settings.quality]
func tick(dt: float, p: Vector3, all := false) -> void:
	_t -= dt; if _t > 0.0 and not all: return
	_t = .12; var far := reach(); var made := 0
	for i in here.keys():
		var c: Stood = here[i]; if c.global_position.distance_squared_to(p) > (far + 12.0) * (far + 12.0): c.queue_free(); here.erase(i)
	var n := int(ceil(far / 25.0)); var o := Vector2i(floori(p.x / 25.0), floori(p.z / 25.0)); var want := []
	for x in range(-n, n + 1): for z in range(-n, n + 1):
		for i: int in grid.get(o + Vector2i(x, z), []):
			if here.has(i) or (empty.has(i) and empty[i] >= G.s.day): continue
			var q: float = slots[i][0].distance_squared_to(p); if q < far * far: want.append([q, i])
	want.sort_custom(func(a, b): return a[0] < b[0])
	for e in want:
		if not all and made >= 3: break
		if not all and e[0] < 900.0 and w.on_screen(slots[e[1]][0]) and empty.has(e[1]): continue # never pops back while you watch
		if w.my_car and w.my_car.global_position.distance_squared_to(slots[e[1]][0]) < 12.0: continue
		if w.parked.any(func(c): return c.global_position.distance_squared_to(slots[e[1]][0]) < 16.0): continue
		empty.erase(e[1]); _stand(e[1]); made += 1
func _stand(i: int) -> void:
	var s: Array = slots[i]; var c := Stood.new(); c.type = s[2]; c.col = s[3]; c.at = i; c.collision_layer = 2; c.collision_mask = 1; c.lampv.w = float(s[4])
	if Car.info.is_empty(): Car.info = JSON.parse_string(FileAccess.get_file_as_string("res://assets/cars/cars.json"))
	var L: Dictionary = Car.info[c.type]; c.spec = [L.L, L.W, L.H]; var M := Car.mats(c.type); var paint := Color(c.col)
	var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(L.W, 1.2, L.L); cs.shape = bx; cs.position.y = .85; c.add_child(cs); c.add_child(c.rocker)
	for lod in 2:
		var am := Street.mesh("cars", c.type, lod); am.surface_set_material(0, M[lod]); if am.get_surface_count() > 1: am.surface_set_material(1, M[2])
		var mi := MeshInstance3D.new(); mi.mesh = am; mi.set_instance_shader_parameter("col", paint); mi.set_instance_shader_parameter("lamp", c.lampv); c.rocker.add_child(mi); c.shells.append(mi)
		if lod == 0: mi.visibility_range_end = NEAR
		else: mi.visibility_range_begin = NEAR
	var wh := MeshInstance3D.new(); wh.mesh = wheels(c.type); wh.visibility_range_end = NEAR; c.rocker.add_child(wh); Car.plain(c); c.rocker.add_child(Car.shade(c.type))
	add_child(c); c.global_position = s[0]; c.rotation.y = atan2(-s[1].x, -s[1].z); c.settle(); c.set_process(false); c.home = c.global_position; here[i] = c
static func wheels(tp: String) -> ArrayMesh: ## all four on one mesh
	if not _wheels.has(tp):
		var L: Dictionary = Car.info[tp]; var a: Array = Street.raw("cars", "wheel_" + Car.RIMS[tp]); var l := []; var k: float = float(L.r) / .33; var wd := k * (1.12 if tp == "sport" else 1.0)
		for i in 4: var sd := 1.0 if i % 2 == 0 else -1.0; l.append([a, Transform3D(Basis(Vector3.UP, 0.0 if sd > 0 else PI) * Basis.from_scale(Vector3(wd, k, k)), Vector3(float(L.tw) * sd, L.r, float(L.f) if i < 2 else float(L.b)))])
		var j := Backs._join(l, Vector3.ZERO); var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, j[0], [], j[1], (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)); m.surface_set_material(0, Car.mats(tp)[0]); _wheels[tp] = m
	return _wheels[tp]
## The real thing, in the same spot, for when somebody gets in.
func real(s: Stood) -> Car:
	var c := Car.make(s.type, s.col); c.town = w.town; w.add_child(c); c.global_transform = Transform3D(Basis(Vector3.UP, s.global_rotation.y), s.global_position); c.hp = s.hp; c.lamps.w = s.lampv.w; c._lamp(); c.mode = "parked"; c.set_meta("slot", s.at); w.parked.append(c)
	empty[s.at] = G.s.day; here.erase(s.at); s.queue_free(); return c
func close(p: Vector3, d := 3.1) -> Stood:
	var best: Stood = null; var bd := d * d
	for i in here: var q: float = here[i].global_position.distance_squared_to(p); if q < bd and here[i].visible: bd = q; best = here[i]
	return best
func clear_all() -> void: for i in here: here[i].queue_free()
