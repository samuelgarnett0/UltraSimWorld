class_name Seat
extends RefCounted
## What somebody is really sat on. Looks at the chair itself, not at where it ought to be, and finds the height of the seat, the front of it and the back of it.
const SAT := ["sit", "chatsit", "dine", "sofa", "sitphone", "sofaphone", "lounge"]
const BUM := .092     # hip joint to the seat of his trousers
const CALF := .060    # knee joint to the back of his calf
const SPINE := .125   # hip joint to the back of his jacket

## Every triangle of the furniture within reach of a spot, in the frame of somebody there: they face -z
static func near(room: Interior, x: Transform3D, r := 1.0) -> PackedVector3Array:
	var o := PackedVector3Array(); var inv := x.affine_inverse()
	for it in room.layout:
		var k: String = it[0]; if ":" in k: continue
		var px := Plan.xf(it[1], it[2], it[3]); if not Plan.box.has(Plan.mesh_of(k)) and Plan.mesh_of(k)[0] != "*": continue
		var bb := Plan.bb(k); var c: Vector3 = px.affine_inverse() * x.origin
		if c.x < float(bb[0]) - r or c.x > float(bb[1]) + r or c.z < float(bb[3]) - r or c.z > float(bb[4]) + r: continue
		for b in Interior.bits(k, px):
			var v: PackedVector3Array = b[0][0]; var ix: PackedInt32Array = b[0][5]; var t: Transform3D = inv * (b[1] as Transform3D)
			for i in range(0, ix.size(), 3):
				var p := t * v[ix[i]]; if absf(p.x) > r + .6 or absf(p.z) > r + .6: continue
				o.append(p); o.append(t * v[ix[i + 1]]); o.append(t * v[ix[i + 2]])
	return o
## The same out in the street: benches, planters, cafe chairs
static func street(b: Backs, x: Transform3D, r := 1.3) -> PackedVector3Array:
	var o := PackedVector3Array(); var inv := x.affine_inverse(); var k0 := Vector2i(floori(x.origin.x / Backs.CELL), floori(x.origin.z / Backs.CELL))
	for i in range(-1, 2):
		for j in range(-1, 2):
			var k := k0 + Vector2i(i, j); if not b.cells.has(k): continue
			for e in b.cells[k].list:
				if (e[1] as Transform3D).origin.distance_to(x.origin) > r + 1.0: continue
				var m := Street.raw({s = "bits", b = "backs", r = "rail"}[e[0][0]], e[0].substr(2)); var v: PackedVector3Array = m[0]; var t: Transform3D = inv * (e[1] as Transform3D)
				for q in range(0, m[5].size(), 3):
					var p := t * v[m[5][q]]; if absf(p.x) < r and absf(p.z) < r and p.y < 1.4: o.append(p); o.append(t * v[m[5][q + 1]]); o.append(t * v[m[5][q + 2]])
	return o
## How high the furniture stands at a spot, looking down from a height
static func top(t: PackedVector3Array, x: float, z: float, from := .80) -> float:
	var b := -1.0; var a := Vector3(x, from, z)
	for i in range(0, t.size(), 3):
		var p := t[i]; var q := t[i + 1]; var s := t[i + 2]
		if (p.x < x and q.x < x and s.x < x) or (p.x > x and q.x > x and s.x > x) or (p.z < z and q.z < z and s.z < z) or (p.z > z and q.z > z and s.z > z): continue
		var h: Variant = Geometry3D.ray_intersects_triangle(a, Vector3.DOWN, p, q, s); if h != null: b = maxf(b, h.y)
	return b
## The first thing in the way going from a to b, as a share of the distance, or 2 for nothing
static func way(t: PackedVector3Array, a: Vector3, b: Vector3) -> float:
	var g := 2.0
	for i in range(0, t.size(), 3):
		var h: Variant = Geometry3D.segment_intersects_triangle(a, b, t[i], t[i + 1], t[i + 2]); if h != null: g = minf(g, a.distance_to(h) / a.distance_to(b))
	return g
## {y seat height, front (−z), back (+z), x middle}, or nothing if there is no seat there. hz: about where his hips are to begin with
static func _strip(t: PackedVector3Array, ax: int, a: float, b: float) -> PackedVector3Array: # only what could be hit between two lines: a bench is thousands of triangles and most of them are legs and ends
	var o := PackedVector3Array()
	for i in range(0, t.size(), 3):
		var p := t[i]; var q := t[i + 1]; var s := t[i + 2]
		if maxf(p.y, maxf(q.y, s.y)) < .25 or minf(p.y, minf(q.y, s.y)) > .90 or maxf(p[ax], maxf(q[ax], s[ax])) < a or minf(p[ax], minf(q[ax], s[ax])) > b: continue
		o.append(p); o.append(q); o.append(s)
	return o
static func find(all: PackedVector3Array, hz := .10) -> Dictionary:
	var t := _strip(all, 0, -.08, .08)
	var H := PackedFloat32Array(); var n := 70; var z0 := hz - 1.05
	for i in n: # anything higher is a table; the middle one of three, so a button or a seam does not count
		var l := [top(t, -.07, z0 + i * .03, .68), top(t, 0.0, z0 + i * .03, .68), top(t, .07, z0 + i * .03, .68)]; l.sort(); H.append(l[1])
	for u in range(1, n - 3): # slats have gaps between them
		if H[u] > .34 or H[u - 1] < .34 or H[u - 1] > .64: continue
		for v in range(u + 1, u + 4):
			if absf(H[v] - H[u - 1]) < .05: for c in range(u, v): H[c] = H[u - 1]
			if absf(H[v] - H[u - 1]) < .05: break
	var best := {}; var bs := 1e9; var i := 0
	while i < n:
		if H[i] < .34 or H[i] > .64: i += 1; continue
		var j := i; var hi := H[i]
		while j + 1 < n and absf(H[j + 1] - H[j]) < .050 and H[j + 1] > .34 and H[j + 1] < .66 and way(t, Vector3(0, H[j] + .20, z0 + j * .03), Vector3(0, H[j] + .20, z0 + (j + 1) * .03)) > 1.0: j += 1; hi = maxf(hi, H[j])
		if j - i >= 8:
			var f := z0 + i * .03; var b := z0 + j * .03; var s := maxf(0.0, maxf(f - hz, hz - b)) + absf(hi - .48) * .5
			if s < bs: bs = s; best = {y = hi, front = f, back = b, x = 0.0}
		i = j + 1
	if best.is_empty(): return best
	var m: float = (best.front + best.back) * .5; var l := 0.0; var r := 0.0; best.y = maxf(best.y - .015, top(t, 0.0, clampf(hz, best.front + .1, best.back - .1), .68)) # a cushion gives a little
	t = _strip(all, 2, m - .01, m + .01)
	while l > -.45 and absf(top(t, l - .03, m, .68) - best.y) < .06: l -= .03
	while r < .45 and absf(top(t, r + .03, m, .68) - best.y) < .06: r += .03
	if r - l < .56: best.x = (l + r) * .5
	return best
## Where his hip joints will be in a clip, in his own frame, read from the clip itself
static func joint(h: Human, clip: String) -> Vector3:
	var a := h.ap.get_animation(clip); var P := h.skel.get_bone_rest(0).origin; var R := Quaternion.IDENTITY
	for i in a.get_track_count():
		if a.track_get_path(i) != NodePath("S:" + Human.BN[0]): continue
		if a.track_get_type(i) == Animation.TYPE_POSITION_3D: P = a.position_track_interpolate(i, 0.0)
		elif a.track_get_type(i) == Animation.TYPE_ROTATION_3D: R = a.rotation_track_interpolate(i, 0.0)
	return frame(h) * (P + R * ((h.skel.get_bone_rest(Human.TH_R).origin + h.skel.get_bone_rest(Human.TH_L).origin) * .5))
static func frame(h: Human) -> Transform3D: ## the skeleton, in his own frame
	var x := h.skel.transform; var n := h.skel.get_parent()
	while n and n != h: x = (n as Node3D).transform * x; n = n.get_parent()
	return x
## Over the seat, back to the back of it, knees past the front, feet on the floor: how far to move him (x, z), how far to lift him, and where his ankles go from his hips
static func solve(h: Human, clip: String, q: Dictionary) -> Dictionary:
	var k := frame(h).basis.get_scale().y; var j := joint(h, clip); var a := h.skel.get_bone_rest(Human.SH_R).origin.length() * k; var b := h.skel.get_bone_rest(Human.FT_R).origin.length() * k; var fl: float = q.get("floor", 0.0)
	var hy: float = q.y + BUM * k; var ay := fl + .085 * k; var ky := minf(ay + b, hy + a * .55); var out := sqrt(maxf(.01, a * a - (hy - ky) * (hy - ky)))
	var kz: float = q.front - CALF - .03; var hz := kz + out; var lean := SPINE + (.09 if clip.begins_with("sofa") else 0.0)
	if hz > q.back - lean: hz = q.back - lean; kz = hz - out
	return {by = Vector3(q.x, 0, hz - j.z), lift = hy - j.y, foot = [Vector3(0, ay, kz - hz - .015), Vector3(0, ay, kz - hz - .085)]}
static func fit(room: Interior, h: Human) -> bool:
	var q := find(near(room, h.transform, 1.3), joint(h, h.cur).z); if q.is_empty(): return false
	h.position += h.transform.basis * (solve(h, h.cur, q).by as Vector3)
	if absf(q.x) > .03: var q2 := find(near(room, h.transform, 1.3), joint(h, h.cur).z); if not q2.is_empty(): q = q2; h.position += h.transform.basis * (solve(h, h.cur, q).by as Vector3) # moved across, so look again at what is there
	perch(h, q, 1.0); return true
static func perch(h: Human, q: Dictionary, w := 0.0) -> void: ## from now on, whenever he is sitting, it is on this
	var p: Perch = h.get_meta("perch") if h.has_meta("perch") else null
	if p == null: p = Perch.new(); h.skel.add_child(p); h.set_meta("perch", p)
	p.h = h; p.q = q; p.w = maxf(w, p.w); p.clip = ""
static func off(h: Human) -> void: if h.has_meta("perch"): (h.get_meta("perch") as Perch).q = {}
class Perch extends SkeletonModifier3D:
	var h: Human; var q := {}; var clip := ""; var lift := 0.0; var foot := []; var w := 0.0 # foot: from the hips, in his own frame
	func _process_modification() -> void:
		var on: bool = not q.is_empty() and h.cur in SAT; w = move_toward(w, 1.0 if on else 0.0, get_process_delta_time() * 3.2); if w <= 0.0: return
		if on and h.cur != clip and h.ap.has_animation(h.cur): clip = h.cur; var g0 := Seat.solve(h, clip, q); lift = g0.lift; foot = g0.foot
		if foot.is_empty(): return
		var e := smoothstep(0.0, 1.0, w); var s := get_skeleton(); var g := Seat.frame(h); var inv := g.affine_inverse(); var a := [s.get_bone_global_pose(Human.FT_R), s.get_bone_global_pose(Human.FT_L)]; var hz := (g * ((s.get_bone_global_pose(Human.TH_R).origin + s.get_bone_global_pose(Human.TH_L).origin) * .5)).z
		s.set_bone_pose_position(0, s.get_bone_pose_position(0) + inv.basis * Vector3(0, lift * e, 0)); var flat := inv.basis.orthonormalized()
		for i in 2:
			var th: int = Human.TH_R if i == 0 else Human.TH_L; var at: Vector3 = g * (a[i] as Transform3D).origin; var to := Vector3(lerpf((g * s.get_bone_global_pose(th).origin).x, at.x, .6), foot[i].y, hz + foot[i].z)
			Flex._leg(s, th, th + 1, th + 2, Transform3D((a[i] as Transform3D).basis.orthonormalized().slerp(flat * Basis(Vector3.UP, -.10 if i == 0 else .10), e), Vector3.ZERO), inv * at.lerp(to, e))
