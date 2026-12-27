class_name Gps
extends RefCounted
## The quickest way there along real streets. On foot any street will do; in a car, only the ones cars use.
const GOAL := Color("ffd257") # goals are gold diamonds; your own marker is a cyan pin
static var stars := {} # two street maps: walking, driving
static var line := PackedVector3Array(); static var _to := Vector3.INF; static var _from := Vector3.INF; static var _at := Vector3.INF; static var _car := false; static var _town: Town

static func _map(t: Town, car: bool) -> AStar3D:
	if _town != t: stars.clear(); _town = t; _to = Vector3.INF
	if stars.has(car): return stars[car]
	var a := AStar3D.new(); var g: Array = t.tadj if car else t.adj
	for i in t.nodes.size(): a.add_point(i, t.nodes[i])
	for i in t.nodes.size():
		for j in g[i]: if j > i or not i in g[j]: a.connect_points(i, j, i in g[j])
	stars[car] = a; return a
static func _edge(t: Town, g: Array, p: Vector3) -> Array: ## the nearest bit of street: [end, other end, point on it]
	var best := [-1, -1, p]; var bd := INF
	for i in t.nodes.size():
		for j in g[i]:
			if j < i and i in g[j]: continue
			var q := Geometry3D.get_closest_point_to_segment(p, t.nodes[i], t.nodes[j]); var d := Vector2(q.x - p.x, q.z - p.z).length_squared(); if d < bd: bd = d; best = [i, j, q]
	return best
static func find(t: Town, a: Vector3, b: Vector3, car := false) -> PackedVector3Array:
	var m := _map(t, car); var g: Array = t.tadj if car else t.adj; var A := _edge(t, g, a); var B := _edge(t, g, b); if A[0] < 0 or B[0] < 0: return PackedVector3Array([a, b])
	if not car and a.distance_to(b) < 26.0: return PackedVector3Array([a, b])
	if A[0] == B[0] and A[1] == B[1]: return PackedVector3Array([a, A[2], B[2], b])
	var best := PackedVector3Array(); var bl := INF
	for x in 2:
		for y in 2:
			var p := m.get_point_path(A[x], B[y]); if p.is_empty(): continue
			var l: float = (A[2] as Vector3).distance_to(p[0]) + (B[2] as Vector3).distance_to(p[-1]); for i in range(1, p.size()): l += p[i].distance_to(p[i - 1])
			if l < bl: bl = l; best = p
	if best.is_empty(): return find(t, a, b, false) if car else PackedVector3Array([a, b])
	best.insert(0, A[2]); best.append(B[2]); if a.distance_to(A[2]) > 9.0 or not car: best.insert(0, a)
	best.append(b); return best
static func length(l: PackedVector3Array) -> float:
	var s := 0.0; for i in range(1, l.size()): s += l[i].distance_to(l[i - 1])
	return s
static func now(w: World) -> PackedVector3Array: ## the line to wherever he is headed, worked out again as he moves
	var to := w.waypoint(); if to == Vector3.INF: line.clear(); _to = to; return line
	var me := w.outside_pos(); var car: bool = w.player.car != null
	if to != _to or car != _car or me.distance_to(_at) > 7.0 or _town != w.town: line = find(w.town, me, to, car); _to = to; _from = me; _at = me; _car = car
	elif line.size() > 1 and line[0].distance_to(_from) < .1: line[0] = me; _from = me
	return line
## Cut to a circle or a box, and drawn as one bright line with a dark edge
static func draw(ci: CanvasItem, pts: PackedVector2Array, inside: PackedVector2Array, col: Color, wd: float) -> void:
	if pts.size() < 2: return
	for l in (Geometry2D.intersect_polyline_with_polygon(pts, inside) if inside.size() > 2 else [pts]):
		if l.size() < 2: continue
		ci.draw_polyline(l, Color(.02, .05, .09, .9), wd + 3.4, true); ci.draw_polyline(l, col, wd, true)
		for i in range(1, l.size() - 1): ci.draw_circle(l[i], wd * .5, col, true, -1, true)
static func diamond(ci: CanvasItem, p: Vector2, r: float, col := GOAL) -> void:
	for e in [[r + 2.6, Color(0, 0, 0, .9)], [r, col], [r * .42, Color.WHITE]]: var k: float = e[0]; ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -k * 1.22), p + Vector2(k, 0), p + Vector2(0, k * 1.22), p + Vector2(-k, 0)]), e[1])
