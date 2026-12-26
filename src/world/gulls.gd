class_name Gulls
extends Node3D
## A handful of gulls wheeling over wherever you are: long glides, a few flaps, banked turns.
var b := []
var t := 0.0
var ahead := Vector3.ZERO

func _ready() -> void:
	for i in 9:
		var m := MeshInstance3D.new(); m.mesh = Street.mesh("bits", "flygull"); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.scale = Vector3.ONE * 1.25; add_child(m); m.set_instance_shader_parameter("ph", i * .137)
		b.append({m = m, c = Vector3(randf_range(-34, 34), randf_range(9, 21), randf_range(-34, 34)), r = randf_range(8, 24), s = randf_range(.16, .30) * (1.0 if i % 2 else -1.0), p = randf() * TAU, q = randf_range(.5, .85)})
	for i in 3: b[i].c = Vector3([-3.0, 1.5, 4.5][i], [13.5, 9.5, 11.0][i], 0); b[i].r = [5.0, 4.0, 5.5][i]; b[i].far = [26.0, 44.0, 34.0][i] # three stay in the sky ahead of you

func fly(dt: float, at: Vector3, on: bool, fwd := Vector3.FORWARD) -> void:
	visible = on
	if not on: return
	fwd = fwd.normalized(); t += dt; ahead = fwd.normalized() if ahead == Vector3.ZERO else (ahead.lerp(fwd, 1.0 - exp(-dt * .35)) if ahead.dot(fwd) > -.98 else fwd)
	ahead = ahead.normalized()
	for g in b:
		var f := func(x: float) -> Vector3: var a: float = g.p + x * g.s; return g.c + Vector3(cos(a) * g.r, sin(x * .23 + g.p) * 2.4, sin(a) * g.r * g.q)
		var p: Vector3 = f.call(t); var n: Vector3 = f.call(t + .2); var d := (n - p).normalized(); var w: Vector3 = at + p + (ahead * float(g.far) + ahead.cross(Vector3.UP) * g.c.x if g.has("far") else Vector3.ZERO) # drifts along with you, far enough overhead that it never shows
		var o: Vector3 = g.m.position; g.m.position = w if o.distance_to(w) > 60 else o.lerp(w, 1.0 - exp(-dt * 1.2)); g.m.basis = Basis.looking_at(d, Vector3.UP + d.cross(Vector3.UP) * signf(g.s) * .55).scaled(Vector3.ONE * 1.25)
