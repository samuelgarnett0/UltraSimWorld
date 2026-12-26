class_name Rides
extends Node3D
## Aethel's own two wheels: a bicycle or an electric scooter. Stands where he left it; tap to get on, tap to get off.
const KIND := {bike = ["Bicycle", 6.8, 9.6], bike2 = ["Racing bike", 8.2, 12.0], scoot = ["Electric scooter", 7.4, 7.4]} # name, cruising speed, flat out (metres a second)
var w: World; var kind := ""; var body: Node3D; var on := false; var whl := []; var crank: Node3D; var roll := 0.0; var lean := 0.0; var bar: Node3D
static func _m(c: String, met := false) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = Color(c); m.roughness = .55; m.metallic = .25 if met else 0.0; m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON; m.specular_mode = BaseMaterial3D.SPECULAR_TOON; return m
static func _tube(p: Node3D, a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = a.distance_to(b); c.radial_segments = 8; c.rings = 1; var i := MeshInstance3D.new(); i.mesh = c; i.material_override = m; p.add_child(i); i.position = (a + b) * .5; var d := (b - a).normalized(); i.quaternion = Quaternion(Vector3.UP, d) if absf(d.y) < .999 else Quaternion.IDENTITY
static func _wheel(p: Node3D, at: Vector3, r: float, th: float, spokes: bool) -> Node3D:
	var n := Node3D.new(); p.add_child(n); n.position = at; var t := TorusMesh.new(); t.outer_radius = r; t.inner_radius = r - th; t.rings = 28; t.ring_segments = 8; var i := MeshInstance3D.new(); i.mesh = t; i.rotation.z = PI * .5; i.material_override = _m("1d2028"); n.add_child(i)
	if spokes: for k in 7: var a := TAU * k / 14.0; _tube(n, Vector3(0, cos(a), sin(a)) * (r - th), -Vector3(0, cos(a), sin(a)) * (r - th), .0022, _m("c3cad4", true))
	else: var c := CylinderMesh.new(); c.top_radius = r - th; c.bottom_radius = r - th; c.height = .03; var j := MeshInstance3D.new(); j.mesh = c; j.rotation.z = PI * .5; j.material_override = _m("8a919c", true); n.add_child(j)
	return n
func make(k: String) -> void:
	kind = k; if body: body.queue_free()
	body = Node3D.new(); add_child(body); whl = []; crank = null; var dark := _m("23262e"); var met := _m("aeb6c2", true)
	if k == "scoot":
		var f := _m("2b3038"); var ac := _m("35b6c4"); whl = [_wheel(body, Vector3(0, .115, -.50), .115, .035, false), _wheel(body, Vector3(0, .115, .46), .115, .035, false)]; var dk := BoxMesh.new(); dk.size = Vector3(.17, .05, .74); var i := MeshInstance3D.new(); i.mesh = dk; i.position = Vector3(0, .155, .02); i.material_override = f; body.add_child(i)
		var gp := BoxMesh.new(); gp.size = Vector3(.14, .008, .62); var j := MeshInstance3D.new(); j.mesh = gp; j.position = Vector3(0, .185, .04); j.material_override = dark; body.add_child(j); _tube(body, Vector3(0, .16, -.34), Vector3(0, .20, -.46), .028, f); _tube(body, Vector3(0, .12, -.50), Vector3(0, 1.08, -.38), .021, ac); _tube(body, Vector3(-.24, 1.08, -.38), Vector3(.24, 1.08, -.38), .014, f)
		for s: float in [-1.0, 1.0]: _tube(body, Vector3(s * .15, 1.08, -.38), Vector3(s * .25, 1.08, -.38), .019, dark)
	else:
		var f := _m("2f7f9a" if k == "bike" else "d8dde4"); var r := .335; whl = [_wheel(body, Vector3(0, r, -.52), r, .022, true), _wheel(body, Vector3(0, r, .50), r, .022, true)]; var bb := Vector3(0, .29, .06); var st := Vector3(0, .82, .22); var hd := Vector3(0, .84, -.36)
		for e in [[bb, st, .017], [st, hd, .016], [bb, hd + Vector3(0, -.10, -.015), .019], [st, Vector3(.05, r, .50), .009], [st, Vector3(-.05, r, .50), .009], [bb, Vector3(.05, r, .50), .010], [bb, Vector3(-.05, r, .50), .010], [hd + Vector3(0, -.14, -.02), hd + Vector3(0, .10, .03), .021], [hd + Vector3(0, -.12, -.02), Vector3(.05, r, -.52), .012], [hd + Vector3(0, -.12, -.02), Vector3(-.05, r, -.52), .012]]: _tube(body, e[0], e[1], e[2], f)
		_tube(body, st, st + Vector3(0, .09, .025), .013, met); var sd := CapsuleMesh.new(); sd.radius = .055; sd.height = .26; var i := MeshInstance3D.new(); i.mesh = sd; i.rotation.x = PI * .5; i.scale = Vector3(1.15, 1, .55); i.position = st + Vector3(0, .115, .02); i.material_override = dark; body.add_child(i)
		_tube(body, hd + Vector3(0, .10, .03), hd + Vector3(0, .17, -.03), .013, met); _tube(body, hd + Vector3(-.26, .17, -.03), hd + Vector3(.26, .17, -.03), .012, met); for s: float in [-1.0, 1.0]: _tube(body, hd + Vector3(s * .26, .17, -.03), hd + Vector3(s * .27, .17, .07), .018, dark)
		crank = Node3D.new(); crank.position = bb; body.add_child(crank); var ch := CylinderMesh.new(); ch.top_radius = .085; ch.bottom_radius = .085; ch.height = .008; var g := MeshInstance3D.new(); g.mesh = ch; g.rotation.z = PI * .5; g.position.x = .06; g.material_override = met; crank.add_child(g)
		for s: float in [-1.0, 1.0]: _tube(crank, Vector3(s * .07, 0, 0), Vector3(s * .075, s * .165, 0), .010, met); _tube(crank, Vector3(s * .075, s * .165, 0), Vector3(s * .15, s * .165, 0), .016, dark)
func refresh() -> void: ## what he owns and where it was left
	var r: Dictionary = G.s.get("ride", {}); visible = not r.is_empty() and w.inside == null
	if r.is_empty(): return
	if kind != r.k: make(r.k)
	if not on: global_position = Vector3(r.x, Town.height(r.x, r.z), r.z); rotation = Vector3(0, r.get("y", 0.0), .16)
func near(p: Vector3) -> bool: return not on and not (G.s.get("ride", {}) as Dictionary).is_empty() and w.inside == null and global_position.distance_to(p) < 1.9
static func give(k: String, p: Vector3) -> void: G.s.ride = {k = k, x = p.x, z = p.z, y = 0.0}
func hop_on() -> void:
	on = true; w.player.sneaking = false; w.player.global_position = Vector3(global_position.x, w.player.global_position.y, global_position.z); w.player.rotation.y = rotation.y; Au.play("tick"); w.player.h.flex.stop()
func hop_off() -> void:
	if not on: return
	on = false; var p := w.player; var q := p.global_position; G.s.ride.x = q.x; G.s.ride.z = q.z; G.s.ride.y = p.rotation.y; refresh(); p.global_position += p.global_basis.x * -.55; p.h.position = Vector3.ZERO; p.h.rotation = Vector3.ZERO; p.h.play("idle")
func ride(dt: float, v: float, turn: float) -> void: ## follows him along
	var p := w.player; global_position = p.global_position; lean = lerpf(lean, clampf(-turn * v * .020, -.32, .32), 1.0 - exp(-dt * 7.0)); rotation = Vector3(0, p.rotation.y, lean); roll += v * dt / (.115 if kind == "scoot" else .335); for q in whl: q.rotation.x = -roll
	if crank: crank.rotation.x = -roll * .42
	p.h.rotation.z = lean
	if kind == "scoot": p.h.position = Vector3(0, .185, .06).rotated(Vector3.BACK, lean); p.h.play("scootride")
	else: p.h.position = Vector3.ZERO; p.h.play("cycle", maxf(v, .01) / .335 * .42 / TAU); if v < .3: p.h.ap.speed_scale = 0.0
