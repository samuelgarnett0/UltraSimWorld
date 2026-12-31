class_name Unstick
extends RefCounted
## "I'm stuck": the nearest bit of clear pavement, or the nearest bit of clear road for anybody driving.
const FAR := 90.0
static func go(w: World) -> bool:
	var p := w.player; if p.dead or w.harm == null: return false
	if not Settle.on.is_empty(): Settle.drop(w)
	Au.play("whoosh", 1.0, -8); var from := w.outside_pos()
	if w.inside: w.place(w.IN + w.inside.spawn); p.rotation.y = 0.0; w.cam_yaw = 0.0; w._camera(1.0); return true
	if p.car: return _car(w, p.car)
	var bike: bool = w.rides.on and w.rides.kind != "bus"; var at := foot(w, from); if at == Vector3.INF: at = _road(w, from)[0]
	w.place(at); w._camera(1.0)
	if bike and not (G.s.ride as Dictionary).is_empty(): G.s.ride.x = at.x + .9; G.s.ride.z = at.z; w.rides.refresh()
	return true
## Pavements first, nearest first. It has to have a floor, headroom, and nothing in the way
static func foot(w: World, from: Vector3) -> Vector3:
	var c := []; var f := Vector2(from.x, from.z)
	for b: Town.Walk in w.town.blocks:
		for i in b.pts.size() - 1:
			var q: Vector2 = Geometry2D.get_closest_point_to_segment(f, b.pts[i], b.pts[i + 1]); var d := q.distance_to(f)
			if d < FAR:
				c.append([d, q]); var u := (b.pts[i + 1] - b.pts[i]).normalized(); c.append([d + 3.0, q + u * 3.0]); c.append([d + 3.0, q - u * 3.0])
	var r := _road(w, from); if r[0] != Vector3.INF: # out in the lanes: the edge of the road
		var s := Vector3(-r[1].z, 0, r[1].x)
		for k: float in [2.7, -2.7]: var q: Vector3 = r[0] + s * k; c.append([Vector2(q.x, q.z).distance_to(f) + 4.0, Vector2(q.x, q.z)])
	c.sort_custom(func(a, b): return a[0] < b[0])
	for q in c:
		if q[0] < 1.2: continue # that is where he is stuck
		var v := Vector3(q[1].x, Town.height(q[1].x, q[1].y), q[1].y); if clear(w, v): return v
	return Vector3.INF
static func clear(w: World, v: Vector3, r := .42) -> bool:
	var sp := w.get_world_3d().direct_space_state; var s := CylinderShape3D.new(); s.radius = r; s.height = 1.4; var q := PhysicsShapeQueryParameters3D.new(); q.shape = s; q.collision_mask = 1; q.exclude = [w.player.get_rid()]
	q.transform = Transform3D(Basis(), v + Vector3(0, 1.05, 0)); return sp.intersect_shape(q, 1).is_empty()
static func _road(w: World, from: Vector3) -> Array: ## [nearest place on a road, which way it runs]
	var T := w.town; var best := Vector3.INF; var way := Vector3.FORWARD; var bd := 1e9; var f := Vector2(from.x, from.z)
	for i in T.nodes.size():
		var a := Vector2(T.nodes[i].x, T.nodes[i].z)
		for j in T.adj[i]:
			if int(j) < i: continue
			var b := Vector2(T.nodes[int(j)].x, T.nodes[int(j)].z); var q := Geometry2D.get_closest_point_to_segment(f, a, b); var d := q.distance_to(f)
			if d < bd and a.distance_to(b) > .5: bd = d; var u := (b - a).normalized(); best = Vector3(q.x, Town.height(q.x, q.y), q.y); way = Vector3(u.x, 0, u.y)
	return [best, way]
static func _car(w: World, c: Car) -> bool:
	var r := _road(w, c.global_position); if r[0] == Vector3.INF: return false
	var u: Vector3 = r[1]; if u.dot(-c.global_basis.z) < 0.0: u = -u
	var side := Vector3(u.z, 0, -u.x) * Car.LANE
	for k in [0, 6, -6, 12, -12, 18, -18]:
		var q: Vector3 = r[0] + u * k + side; if not Town.on_road(q.x, q.z): continue
		if (w.cars + w.parked + w.pcars).any(func(o): return is_instance_valid(o) and o != c and o.visible and o.global_position.distance_to(q) < 5.0): continue
		q.y = Town.height(q.x, q.z); c.speed = 0.0; w.town.land.now(q); c.global_position = q; c.rotation = Vector3(0, atan2(-u.x, -u.z), 0); w._camera(1.0); return true
	return false
