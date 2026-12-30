class_name CarDoor
extends RefCounted
## The driver's door of any car, cut out of its bodywork the first time somebody opens it, and the getting in and out.
const LINES := {hatch = [1.22, 2.36], city = [.96, 2.16], saloon = [1.50, 2.62], taxi = [1.50, 2.62], estate = [1.48, 2.60], police = [1.48, 2.60], sport = [1.62, 2.98], suv = [1.34, 2.48], van = [1.10, 2.10], camper = [1.10, 2.10]}
static var _cut := {}
static func has(c: Car) -> bool: return LINES.has(c.type) and c.shells.size() > 0
static func z0(c: Car) -> float: return LINES[c.type][0] - float(c.L.L) * .5
static func z1(c: Car) -> float: return LINES[c.type][1] - float(c.L.L) * .5
## [everything but the door, the door with its hinge at the origin]
static func parts(c: Car) -> Array:
	if _cut.has(c.type): return _cut[c.type]
	var src: Mesh = c.shells[0].mesh; var rest := ArrayMesh.new(); var door := ArrayMesh.new(); var hw := float(c.L.W) * .5; var H := float(c.L.H); var za := z0(c); var zb := z1(c); var y0 := float(c.L.r) * .5 + .13; var y1 := H - .085; var hinge := Vector3(hw - .03, 0, za); var inner := [PackedVector3Array(), PackedVector3Array()]
	for s in src.get_surface_count():
		var A := src.surface_get_arrays(s); var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX].duplicate(); var N: PackedVector3Array = A[Mesh.ARRAY_NORMAL].duplicate(); var n0 := V.size(); var I: PackedInt32Array = A[Mesh.ARRAY_INDEX]; if I.is_empty(): I = PackedInt32Array(range(V.size()))
		var keep := PackedInt32Array(); var din := PackedInt32Array(); var X := {v = V, n = N, more = []} # new corners are added on the end, as mixes of the old ones
		for i in range(0, I.size(), 3):
			var a := I[i]; var b := I[i + 1]; var d := I[i + 2]; var m := (V[a] + V[b] + V[d]) / 3.0; var lo := minf(V[a].z, minf(V[b].z, V[d].z)); var hi := maxf(V[a].z, maxf(V[b].z, V[d].z))
			var out := m.x > hw * (.90 if m.y < H * .62 else .60) and (N[a].x + N[b].x + N[d].x) > .75
			if not out or hi <= za or lo >= zb or m.y > H or (m.x > hw + .015): (din if out and m.x > hw + .015 and m.z > za and m.z < zb else keep).append_array([a, b, d]); continue
			var poly := [a, b, d]
			for pl in [[2, za, 1.0], [2, zb, -1.0], [1, y0, 1.0], [1, y1, -1.0]]:
				var inn := []; var ou := []
				for k in poly.size():
					var p: int = poly[k]; var q: int = poly[(k + 1) % poly.size()]; var dp: float = (X.v[p][pl[0]] - pl[1]) * pl[2]; var dq: float = (X.v[q][pl[0]] - pl[1]) * pl[2]
					if dp >= 0.0: inn.append(p)
					if dp <= 0.0: ou.append(p)
					if dp * dq < 0.0: var t := dp / (dp - dq); var nw: int = X.v.size(); X.v.append((X.v[p] as Vector3).lerp(X.v[q], t)); X.n.append((X.n[p] as Vector3).lerp(X.n[q], t).normalized()); X.more.append([p, q, t]); inn.append(nw); ou.append(nw)
				for k in range(1, ou.size() - 1): keep.append_array([ou[0], ou[k], ou[k + 1]])
				poly = inn; if poly.size() < 3: break
			for k in range(1, poly.size() - 1): din.append_array([poly[0], poly[k], poly[k + 1]])
		var B := A.duplicate(); B[Mesh.ARRAY_VERTEX] = X.v; B[Mesh.ARRAY_NORMAL] = X.n
		for ch in A.size(): # everything else each corner carries is mixed the same way
			if ch in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_INDEX] or A[ch] == null or A[ch].size() == 0: continue
			var arr: Variant = A[ch].duplicate(); var w: int = arr.size() / n0
			for q in X.more:
				var p0: int = q[0]; var p1: int = q[1]
				for e in w:
					var u: Variant = arr[p0 * w + e]; var v: Variant = arr[p1 * w + e]
					arr.append(int(round(lerpf(u, v, q[2]))) if u is int else lerp(u, v, q[2]))
			B[ch] = arr
		var F: int = src.surface_get_format(s) & ~Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES
		if not keep.is_empty(): B[Mesh.ARRAY_INDEX] = keep; rest.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, B, [], {}, F); rest.surface_set_material(rest.get_surface_count() - 1, src.surface_get_material(s))
		if not din.is_empty():
			var D := B.duplicate(); var dv := PackedVector3Array(X.v); for k in dv.size(): dv[k] -= hinge
			D[Mesh.ARRAY_VERTEX] = dv; D[Mesh.ARRAY_INDEX] = din; _tidy(D); door.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, D, [], {}, F); door.surface_set_material(door.get_surface_count() - 1, src.surface_get_material(s))
			for k in range(0, din.size(), 3):
				if (dv[din[k]].y + dv[din[k + 1]].y + dv[din[k + 2]].y) / 3.0 < H * .64: for e in [0, 2, 1]: inner[0].append(dv[din[k + e]] - Vector3(.07, 0, 0)); inner[1].append(-(X.n[din[k + e]] as Vector3))
	if not inner[0].is_empty(): # the trim on the inside, an armrest and the door's own thickness along the back edge
		var T := SurfaceTool.new(); T.begin(Mesh.PRIMITIVE_TRIANGLES); for k in inner[0].size(): T.set_normal(inner[1][k]); T.add_vertex(inner[0][k])
		var arm := BoxMesh.new(); arm.size = Vector3(.07, .05, (zb - za) * .55); T.append_from(arm, 0, Transform3D(Basis(), Vector3(-.11, H * .47, (zb - za) * .58))); var edge := BoxMesh.new(); edge.size = Vector3(.075, H * .64 - y0 - .05, .012); T.append_from(edge, 0, Transform3D(Basis(), Vector3(-.035, (H * .64 + y0) * .5, zb - za - .008)))
		var M := StandardMaterial3D.new(); M.albedo_color = Color("2a2d33"); M.roughness = .9; T.set_material(M); T.commit(door)
	_cut[c.type] = [rest, door, hinge]; return _cut[c.type]
static func _tidy(D: Array) -> void: # leave out the corners nothing uses
	var old := {}; var ids := PackedInt32Array(); var idx: PackedInt32Array = D[Mesh.ARRAY_INDEX]; var out := PackedInt32Array(); var n: int = D[Mesh.ARRAY_VERTEX].size()
	for i in idx:
		if not old.has(i): old[i] = ids.size(); ids.append(i)
		out.append(old[i])
	for ch in D.size():
		if ch == Mesh.ARRAY_INDEX or D[ch] == null or D[ch].size() == 0: continue
		var src: Variant = D[ch]; var w: int = src.size() / n; var to: Variant = src.duplicate(); to.resize(ids.size() * w)
		for k in ids.size(): for e in w: to[k * w + e] = src[ids[k] * w + e]
		D[ch] = to
	D[Mesh.ARRAY_INDEX] = out
## Swap the plain body for the one with a door in it. Gives back the door, to turn about its hinge
static func fit(c: Car) -> MeshInstance3D:
	var p := parts(c); var sh: MeshInstance3D = c.shells[0]; if c.has_meta("doorway"): return c.get_meta("doorway")
	c.set_meta("whole", sh.mesh); sh.mesh = p[0]; var d := MeshInstance3D.new(); d.mesh = p[1]; c.body.add_child(d); d.position = p[2]; for k in ["col", "lamp"]: d.set_instance_shader_parameter(k, sh.get_instance_shader_parameter(k))
	c.set_meta("doorway", d); return d
static func unfit(c: Car) -> void: if c.has_meta("doorway"): c.get_meta("doorway").queue_free(); c.remove_meta("doorway"); c.shells[0].mesh = c.get_meta("whole"); c.remove_meta("whole")
static func swing(c: Car, k: float) -> void: if c.has_meta("doorway"): c.get_meta("doorway").rotation.y = -1.12 * k

# ------------------------------------------------------------ him
## Let the town carry on for a while and call f with 0..1
static func over(w: World, secs: float, f: Callable) -> void:
	var t := 0.0
	while t < secs:
		await w.get_tree().process_frame; var dt := minf(w.get_process_delta_time(), .05); t += dt
		if w.inside == null: w._crowd(dt); w._traffic(dt)
		w._camera(dt); f.call(clampf(t / secs, 0.0, 1.0))
static func spot(c: Car, x: float, z: float) -> Vector3: var p: Vector3 = c.global_transform * Vector3(float(c.L.W) * .5 + x, 0, z); p.y = Town.height(p.x, p.z); return p
static func clear(w: World, c: Car) -> bool: return not w.wall_between(c.global_position + Vector3(0, 1, 0), spot(c, .75, z1(c)) + Vector3(0, 1, 0))
## `wire`: it isn't his. He has to start it before the door shuts; gives back whether he did
static func get_in(w: World, c: Car, wire := {}) -> bool:
	var p := w.player; var side := c.global_transform.affine_inverse() * p.global_position
	if not has(c) or not clear(w, c) or p.dead:
		if not wire.is_empty():
			c.mode = "parked"; p.collision_layer = 0; p.collision_mask = 0; p.velocity = Vector3.ZERO; p.h.play("drive"); w._sat(c)
			if not await HotWire.play(w, c, wire): p.car = c; w.leave_car(); return false
		w.enter(c); return true
	c.mode = "parked"; c.speed = 0.0; p.h.flex.stop(); p.h.hold(""); p.collision_layer = 0; p.collision_mask = 0; p.velocity = Vector3.ZERO
	var a := spot(c, .46, z1(c) + .10); var way := [a]; if side.x < 0.0: var nose := side.z < 0.0; way = [spot(c, -float(c.L.W) - .55, (-1.0 if nose else 1.0) * (float(c.L.L) * .5 + .5)), spot(c, .5, (-1.0 if nose else 1.0) * (float(c.L.L) * .5 + .5)), a]
	for q: Vector3 in way:
		var from := p.global_position; var L := from.distance_to(q); if L < .06: continue
		var y0 := p.rotation.y; var y1 := atan2(-(q.x - from.x), -(q.z - from.z)); await over(w, clampf(L / 2.3, .12, 2.4), func(k): p.global_position = from.lerp(q, k); p.rotation.y = lerp_angle(y0, y1, minf(1.0, k * 4.0)); p.h.go(2.3))
	var y2 := c.rotation.y + PI * .5; var y3 := p.rotation.y; p.h.play("use", 1.5, true); await over(w, .26, func(k): p.rotation.y = lerp_angle(y3, y2, k))
	Crumbs.drop("opening the door of a " + c.type); fit(c); Au.play("door", 1.15); var s1 := spot(c, .40, z1(c) + .02); await over(w, .40, func(k): swing(c, smoothstep(0, 1, k)); p.global_position = a.lerp(s1, k))
	if c.driver: c.driver.queue_free(); c.driver = null
	var seat := c.body.global_transform * c.seat(); var st := spot(c, .16, float(c.L.seat[2]) + .10); var yw := c.rotation.y; p.h.play("getin", 1.0, true)
	await over(w, .92, func(k): var g := smoothstep(.0, .30, k); var h := smoothstep(.26, .92, k); p.global_position = s1.lerp(st, g).lerp(seat.origin, h); p.rotation.y = lerp_angle(y2, yw, smoothstep(0, .34, k)); p.scale = Vector3.ONE * lerpf(1.0, .9, h))
	p.h.play("drive")
	if not wire.is_empty():
		if not await HotWire.play(w, c, wire): p.car = c; await get_out(w); return false
	await over(w, .30, func(k): swing(c, 1.0 - k * k)); Au.play("door", .95); unfit(c); w.enter(c, true); return true
static func get_out(w: World) -> void:
	var c := w.player.car; var p := w.player; if c == null: return
	if not has(c) or not clear(w, c) or absf(c.speed) > 1.5: w.leave_car(); return
	c.speed = 0.0; c.lat = 0.0; c.yawr = 0.0; c.lights(0); fit(c); Au.play("door", 1.15); await over(w, .34, func(k): swing(c, smoothstep(0, 1, k)))
	var seat := p.global_position; var st := spot(c, .16, float(c.L.seat[2]) + .10); var s1 := spot(c, .52, z1(c) + .12); var yw := c.rotation.y; p.h.play("getout", 1.0, true)
	await over(w, .86, func(k): var h := 1.0 - smoothstep(.06, .66, k); var g := smoothstep(.62, 1.0, k); p.global_position = st.lerp(seat, h).lerp(s1, g); p.rotation.y = yw + g * .5; p.scale = Vector3.ONE * lerpf(1.0, .9, h))
	p.h.play("idle"); await over(w, .28, func(k): swing(c, 1.0 - k * k)); Au.play("door", .95); unfit(c); w.leave_car(s1)
