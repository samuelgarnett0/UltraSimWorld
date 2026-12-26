class_name Drift
extends Node3D
## What the wind has got hold of: dry leaves, till receipts, the odd crisp packet. They lie still, then a gust takes them; feet and cars kick them up.
var w: World
var b := []
var t := 0.0
var gust := 0.0
var dir := Vector3(.35, 0, -1).normalized()

func setup(ww: World) -> void:
	w = ww
	for i in 20:
		var nm: String = "receipt" if i in [3, 11] else "packet" if i == 7 else "leaf2" if i % 3 == 1 else "leaf"
		var m := MeshInstance3D.new(); m.mesh = Street.mesh("bits", nm); m.visibility_range_end = 26.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
		b.append({m = m, p = Vector3(0, -900, 0), v = Vector3.ZERO, r = Vector3(0, randf() * TAU, 0), w = Vector3.ZERO, k = randf_range(.7, 1.3) * (1.35 if nm == "receipt" else .8 if nm == "packet" else 1.0), g = 0.0, s = randf_range(1.0, 1.5) if nm.begins_with("leaf") else 1.0})

func tick(dt: float, on: bool, wild := 0.0) -> void:
	visible = on; if not on: return
	t += dt; gust = smoothstep(.15, .95, sin(t * .43) * .6 + sin(t * .17 + 1.3) * .5 + sin(t * 1.9) * .16) * (1.0 + wild) ; dir = Vector3(sin(t * .05) * .8 + .2, 0, cos(t * .05 + .7)).normalized()
	var me := w.outside_pos(); var feet := []
	if not w.player.car: var v := w.player.velocity; if v.length() > 1.2: feet.append([me, v, .55])
	for c in w.cars: if c.visible and absf(c.speed) > 3.0 and c.global_position.distance_squared_to(me) < 500.0: feet.append([c.global_position, -c.global_basis.z * c.speed, 2.0])
	for q in b:
		var d: Vector3 = q.p - me
		if Vector2(d.x, d.z).length() > 21.0: # start again upwind, where nobody is looking if possible
			var a := randf() * TAU; var r := randf_range(6, 19); var s := me + Vector3(cos(a) * r, 0, sin(a) * r); s.y = Town.height(s.x, s.z)
			if s.y < Town.SEA + .3 or w.wall_between(me + Vector3(0, 1.0, 0), s + Vector3(0, .5, 0)) or (t > 2.0 and w.on_screen(s) and r < 14.0): q.m.visible = false; continue
			q.p = s; q.v = Vector3.ZERO; q.g = randf_range(0, 2)
		var gr := Town.height(q.p.x, q.p.z); var air: float = q.p.y - gr; var push: float = gust * q.k
		for f in feet:
			var to: Vector3 = q.p - f[0]; to.y = 0
			if to.length() < f[2] and air < .4: q.v += f[1] * .35 + to.normalized() * .6 + Vector3(0, randf_range(.8, 1.7), 0); q.w = Vector3(randf_range(-9, 9), randf_range(-7, 7), randf_range(-9, 9))
		q.g -= dt
		if push > .35 and q.g < 0.0 and air < .03: q.g = randf_range(.25, 1.6); q.v.y = randf_range(.3, 1.5) * push; q.w = Vector3(randf_range(-8, 8), randf_range(-6, 6), randf_range(-8, 8)) * push # hops
		if air > .012 or q.v.y > 0.0:
			var cyc: float = sin(t * 5.0 + q.k * 40.0) * .7; q.v += (dir * (.5 + push * 3.4) + dir.cross(Vector3.UP) * cyc - q.v * Vector3(1, 0, 1)) * dt * 2.6; q.v.y = maxf(q.v.y - 4.2 * dt, -.85) + push * dt * 1.6; q.r += q.w * dt
		else: q.v = q.v.move_toward(dir * push * .8 if push > .5 else Vector3.ZERO, dt * 4.0); q.v.y = 0.0; q.r.x = lerp_angle(q.r.x, 0.0, dt * 8.0); q.r.z = lerp_angle(q.r.z, 0.0, dt * 8.0); q.r.y += q.v.length() * dt * 1.4
		var n: Vector3 = q.p + q.v * dt
		if q.v.length_squared() > .3 and randf() < .12 and w.wall_between(q.p + Vector3(0, .15, 0), n + q.v.normalized() * .3 + Vector3(0, .15, 0)): q.v = -q.v * .3; n = q.p
		n.y = maxf(n.y, Town.height(n.x, n.z) + .004); q.p = n; q.m.visible = true; q.m.position = n; q.m.rotation = q.r; q.m.scale = Vector3.ONE * float(q.s)
