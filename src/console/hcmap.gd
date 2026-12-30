class_name HcMap
extends RefCounted
## The places in Hard Contact. Each is nothing but boxes: drawn in one go for each surface, and the same boxes stop bullets and feet.
const NAMES := {dock = "DOCKSIDE", terrace = "TERRACE ROAD", radar = "RADAR HILL"}
const INFO := {dock = "Containers, a warehouse and nowhere to hide for long.", terrace = "A quiet street. It was a quiet street.", radar = "Snow, concrete and a very good view."}
var W := 48.0; var D := 34.0; var lo := PackedVector3Array(); var hi := PackedVector3Array(); var tx := []; var col := []; var spawn := [[], []]; var points := []; var nav := AStar2D.new(); var props := []; var sky := [Color("5f9fd8"), Color("d8e6ee")]; var floor_ := "concrete"; var key := ""; var tall := PackedByteArray(); var hot := []; var night := false
static func make(k: String) -> HcMap: var m := HcMap.new(); m.key = k; m.call(k); m._edge(); m._mesh_nav(); return m
## a box: middle x and z, width, depth, height, what it's made of, how far off the floor, colour
func b(x: float, z: float, w: float, d: float, h: float, t := "concrete", y := 0.0, c := Color.WHITE) -> void: lo.append(Vector3(x - w * .5, y, z - d * .5)); hi.append(Vector3(x + w * .5, y + h, z + d * .5)); tx.append(t); col.append(c)
func two(x: float, z: float, w: float, d: float, h: float, t := "concrete", y := 0.0, c := Color.WHITE) -> void: b(x, z, w, d, h, t, y, c); b(-x, -z, w, d, h, t, y, c) # the same again on the other side, so it's fair
func stairs(x: float, z: float, dir: Vector2, n: int, w: float, t := "concrete", c := Color.WHITE) -> void: ## climbing the way it points, .3 a step
	for i in n: var p := Vector2(x, z) + dir * (i + .5) * .62; b(p.x, p.y, .62 if dir.x != 0 else w, w if dir.x != 0 else .62, (i + 1) * .3, t, 0.0, c)
func _edge() -> void:
	var t: String = {dock = "box", terrace = "brick", radar = "concrete"}[key]; var c := Color("6f8fa8") if key == "dock" else Color.WHITE; var h := 5.0 if key != "radar" else 3.4
	for s in [-1.0, 1.0]: b(s * (W * .5 + .5), 0, 1, D + 2, h, t, 0, c); b(0, s * (D * .5 + .5), W + 2, 1, h, t, 0, c)
func dock() -> void:
	floor_ = "concrete"; W = 50.0; D = 34.0; var C := [Color("c8543f"), Color("3f78b8"), Color("d8a83a"), Color("4f9a68"), Color("c8ccd2"), Color("7a5aa0")]
	b(0, 0, 9.0, 1, 4.2, "brick"); b(-4.0, 0, 1, 8, 4.2, "brick"); b(4.0, 0, 1, 8, 4.2, "brick") # the middle: an H of old wall with a way through each side
	two(-1.6, 4.2, 1.2, 1.2, 1.2, "wood"); two(1.4, 3.4, 1.2, 1.2, 1.2, "wood"); two(1.4, 3.4, .9, .9, .9, "wood", 1.2)
	two(-11.5, -4.5, 6.1, 2.5, 2.6, "box", 0, C[0]); two(-11.5, -4.5, 6.1, 2.5, 2.6, "box", 2.6, C[1]); two(-13.0, 2.4, 2.5, 6.1, 2.6, "box", 0, C[2]); two(-8.3, 7.8, 6.1, 2.5, 2.6, "box", 0, C[3])
	two(-17.6, -9.6, 2.5, 6.1, 2.6, "box", 0, C[1]); two(-9.4, -12.2, 6.1, 2.5, 2.6, "box", 0, C[4]); two(1.0, -10.6, 6.1, 2.5, 2.6, "box", 0, C[5]); two(1.0, -13.2, 6.1, 2.5, 2.6, "box", 0, C[2])
	two(8.4, -6.6, 3.2, 3.2, 1.5, "plate"); stairs(6.8, -6.6, Vector2.LEFT * -1, 0, 1.6); two(6.2, -6.0, .62, 1.6, .5, "plate"); two(6.6, -6.0, .5, 1.6, 1.0, "plate") # a loading block you can get up on
	two(-19.8, 9.0, 1.3, 1.3, 1.3, "wood"); two(-18.4, 10.2, 1.3, 1.3, 1.3, "wood"); two(-14.6, 13.6, 1.3, 1.3, 1.3, "wood"); two(-21.0, -2.0, .5, 5.0, 1.15, "concrete"); two(-6.0, -8.2, 1.0, 1.0, 1.0, "wood"); two(-5.0, 12.8, 2.6, .6, 1.1, "concrete"); two(15.2, -13.6, 1.2, 1.2, 1.2, "wood")
	spawn[0] = [Vector3(-23, 0, -7), Vector3(-23, 0, 0), Vector3(-23, 0, 7), Vector3(-22, 0, 13), Vector3(-22, 0, -13)]; points = [Vector3(-16, 0, 6.6), Vector3(0, 0, 6.6), Vector3(16, 0, -6.6)]; props = [["c_truck", -20.6, 5.2, .4, 1.55], ["c_truck", 20.6, -5.2, PI + .4, 1.55], ["p_barrels", -15.8, -6.6, 0, 1.7], ["p_barrels", 15.8, 6.6, 0, 1.7], ["p_barrels", 5.4, -9.4, 1, 1.7], ["p_barrels", -5.4, 9.4, 1, 1.7], ["c_delivery", -2.6, 15.0, PI * .5, 1.5], ["c_delivery", 2.6, -15.4, -PI * .5, 1.5]]
	hot = [Vector3(0, 0, 6), Vector3(0, 0, -6), Vector3(-10, 0, 0), Vector3(10, 0, 0), Vector3(-6, 0, -9.8), Vector3(6, 0, 9.8), Vector3(-14.6, 0, 9), Vector3(14.6, 0, -9)]
func terrace() -> void:
	floor_ = "road"; W = 52.0; D = 32.0; sky = [Color("7f93ae"), Color("e8d2b8")]; var P := [Color("f4ead8"), Color("d8e4ea"), Color("f0d8c8"), Color("dfe8d2")]
	for s in [-1.0, 1.0]:
		b(0, s * 6.4, W, 3.0, .14, "concrete", 0, Color("d8d4cc")) # pavements
		for i in 4: # houses with a front room you can run through
			var x: float = -19.5 + i * 13.0; var c: Color = P[(i + int(s > 0)) % 4]; var z: float = s * 10.6; var wd := 9.0; var t := "brick" if (i + int(s > 0)) % 2 == 0 else "plaster"
			if (i == 1 and s < 0) or (i == 2 and s > 0): b(x, z, wd, 5.4, 5.6, t, 0, c if t == "plaster" else Color.WHITE); b(x, z, wd + .5, 5.9, .5, "tiles", 5.6); continue
			var f: float = z - s * 2.7; var k: float = z + s * 2.7
			b(x - 3.55, f, 1.9, .3, 3.0, t, 0, c if t == "plaster" else Color.WHITE); b(x + 3.3, f, 2.4, .3, 1.0, t, 0, c if t == "plaster" else Color.WHITE); b(x + .55, f, 3.1, .3, 3.0, t, 0, c if t == "plaster" else Color.WHITE); b(x, f, wd, .3, 2.6, t, 3.0 if true else 0.0, c if t == "plaster" else Color.WHITE); b(x + 3.3, f, 2.4, .3, .5, t, 2.5, c if t == "plaster" else Color.WHITE)
			b(x - 4.5, z, .3, 5.4, 5.6, t, 0, c if t == "plaster" else Color.WHITE); b(x + 4.5, z, .3, 5.4, 5.6, t, 0, c if t == "plaster" else Color.WHITE); b(x - 1.4, k, 6.2, .3, 5.6, t, 0, c if t == "plaster" else Color.WHITE); b(x + 3.9, k, 1.2, .3, 5.6, t, 0, c if t == "plaster" else Color.WHITE); b(x + 2.5, k, 1.7, .3, 3.0, t, 2.6, c if t == "plaster" else Color.WHITE)
			b(x, z, wd + .5, 5.9, .5, "tiles", 5.6); b(x, z, wd - .3, 5.1, .1, "wood", 0, Color("c8b8a8")); b(x, z, wd - .3, 5.1, .15, "plaster", 2.95, Color("e8e4dc")); b(x - 2.6, z + s * .9, 2.0, .9, .8, "wood", 0, Color("8a5a4a")); b(x + 1.2, z + s * 1.9, 1.4, .8, 1.0, "wood", 0, Color("d8d0c0"))
	two(-9.0, 1.4, .5, 4.6, 1.1, "concrete"); two(-1.0, -3.9, 4.0, .5, 1.1, "concrete"); two(-15.4, -2.6, 1.3, 1.3, 1.3, "wood"); two(-14.2, -3.6, 1.2, 1.2, 1.2, "wood"); two(-6.5, 14.8, 1.3, 1.3, 1.3, "wood"); two(-20.5, 14.6, 1.2, 1.2, 1.2, "wood")
	b(0, 0, 9.4, 2.6, 2.9, "plate", .5, Color("d8382e")); b(0, 0, 9.0, 2.4, .5, "plate", 0, Color("30343a")) # a bus left across the middle
	spawn[0] = [Vector3(-24.4, .2, -5), Vector3(-24.6, .2, 0), Vector3(-24.4, .2, 5), Vector3(-24.6, .2, 14.6), Vector3(-24.6, .2, -14.6)]; points = [Vector3(-15.0, .2, 3.4), Vector3(0, .2, 4.2), Vector3(15.0, .2, -3.4)]; props = [["c_sedan", -12.6, 3.6, PI * .5, 1.5], ["c_hatchback_sports", 12.6, -3.6, -PI * .5, 1.5], ["c_taxi", 7.8, 3.2, PI * .56, 1.5], ["c_van", -7.6, -3.4, -PI * .45, 1.5], ["c_police", 19.6, 2.2, 2.2, 1.5], ["c_ambulance", -19.8, -2.0, -.9, 1.5]]
	hot = [Vector3(-4, .2, 6.6), Vector3(4, .2, -6.6), Vector3(-19.5, .2, 10.4), Vector3(19.5, .2, -10.4), Vector3(-6.5, .2, 10.2), Vector3(6.5, .2, -10.2), Vector3(0, .2, 14.6), Vector3(0, .2, -14.6), Vector3(12, .2, 6.4), Vector3(-12, .2, -6.4)]
func radar() -> void:
	floor_ = "snow"; W = 54.0; D = 38.0; sky = [Color("6fa8d8"), Color("eef4fa")]; var G_ := Color("aab4be")
	b(0, 0, 8, 8, 1.8, "concrete", 0, G_); b(0, 0, 2.2, 2.2, 4.6, "plate", 1.8); b(0, 0, 5.2, 1.0, .6, "plate", 6.4); b(0, 0, 1.0, 5.2, .6, "plate", 6.4) # the hill with the dish on it
	stairs(-7.4, 0, Vector2.RIGHT, 6, 2.6, "concrete", G_); stairs(7.4, 0, Vector2.LEFT, 6, 2.6, "concrete", G_); two(-3.0, -3.7, 1.8, .5, 1.0, "concrete", 1.8, G_); two(3.4, -3.0, .5, 1.8, 1.0, "concrete", 1.8, G_)
	for s in [1.0, -1.0]: # a bunker each side
		var x: float = -16.0 * s; var z: float = -10.0 * s
		b(x, z - 3.2, 8, .5, 3.0, "concrete", 0, G_); b(x - 2.7, z + 3.2, 2.6, .5, 3.0, "concrete", 0, G_); b(x + 2.7, z + 3.2, 2.6, .5, 3.0, "concrete", 0, G_); b(x, z + 3.2, 2.8, .5, .5, "concrete", 2.5, G_); b(x + 4.0 * s, z - 2.2 * s, .5, 2.2, 3.0, "concrete", 0, G_); b(x + 4.0 * s, z + 2.3 * s, .5, 2.2, 3.0, "concrete", 0, G_); b(x + 4.0 * s, z, .5, 2.6, .5, "concrete", 2.5, G_); b(x - 4.0 * s, z, .5, 6.8, 1.1, "concrete", 0, G_); b(x - 4.0 * s, z, .5, 6.8, .9, "concrete", 2.1, G_); b(x, z, 8.6, 7.2, .35, "concrete", 3.0, G_); b(x, z, 1.3, 1.3, 1.0, "wood")
	two(-15.0, 8.6, 6.1, 2.5, 2.6, "box", 0, Color("6a8a5a")); two(-9.4, 13.2, 2.5, 5.0, 2.6, "box", 0, Color("8a9aa8")); two(-2.6, 10.4, 4.6, .6, 1.15, "concrete", 0, G_); two(-9.6, 4.6, .6, 3.4, 1.15, "concrete", 0, G_); two(-21.6, 2.4, .6, 4.4, 1.15, "concrete", 0, G_); two(-6.4, -9.6, 1.3, 1.3, 1.3, "wood"); two(-5.0, -10.4, 1.3, 1.3, 1.3, "wood"); two(3.6, 15.2, 1.3, 1.3, 1.3, "wood"); two(-20.6, 15.0, 1.3, 1.3, 1.3, "wood")
	spawn[0] = [Vector3(-25, 0, -4), Vector3(-25, 0, 0), Vector3(-25, 0, 4), Vector3(-25, 0, 11), Vector3(-25, 0, -13)]; points = [Vector3(-16, 0, -7.8), Vector3(0, 1.8, 2.8), Vector3(16, 0, 7.8)]; props = [["p_tank", -11.8, -2.6, .9, .35], ["p_tank", 11.8, 2.6, .9 + PI, .35], ["t_tent", -22.8, 8.0, 1.2, 2.3], ["t_tent", 22.8, -8.0, 1.2 + PI, 2.3], ["p_barrels", -6.4, 6.8, 0, 1.7], ["p_barrels", 6.4, -6.8, 0, 1.7]]
	hot = [Vector3(0, 1.8, 2.8), Vector3(0, 1.8, -2.8), Vector3(0, 0, 13), Vector3(0, 0, -13), Vector3(-12, 0, 5.4), Vector3(12, 0, -5.4), Vector3(-16, 0, -10.6), Vector3(16, 0, 10.6), Vector3(-6, 0, 15.6), Vector3(6, 0, -15.6)]
const FOOT := {c_truck = Vector3(2.3, 1.9, 4.4), c_delivery = Vector3(2.3, 2.5, 4.9), c_sedan = Vector3(2.2, 1.8, 3.8), c_hatchback_sports = Vector3(2.0, 1.6, 4.2), c_taxi = Vector3(2.2, 1.9, 4.1), c_van = Vector3(2.2, 2.0, 4.1), c_police = Vector3(2.2, 1.8, 4.6), c_ambulance = Vector3(2.3, 2.7, 4.9), p_barrels = Vector3(.95, .6, .85), p_tank = Vector3(3.0, 2.2, 4.2), t_tent = Vector3(3.2, 1.9, 3.0)}
func draw(to: Node, shadow: bool) -> void:
	if spawn[1].is_empty(): pass
	var by := {}; for i in lo.size(): if tx[i] != "": by[tx[i]] = by.get(tx[i], []) + [i] # the cars bring their own looks
	for t in by:
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); for i in by[t]: _box(st, lo[i], hi[i], col[i], .5 if t != "box" else .39)
		var m := MeshInstance3D.new(); m.mesh = st.commit(); m.material_override = surf(t); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; to.add_child(m)
	var g := SurfaceTool.new(); g.begin(Mesh.PRIMITIVE_TRIANGLES); _box(g, Vector3(-W * .5 - 30, -1, -D * .5 - 30), Vector3(W * .5 + 30, 0, D * .5 + 30), Color.WHITE, .25); var f := MeshInstance3D.new(); f.mesh = g.commit(); f.material_override = surf(floor_); f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; to.add_child(f)
	for q in props: var n := Toys.make(q[0], {}, Color("a39c8c")); to.add_child(n); n.position = Vector3(q[1], 0.0, q[2]); n.rotation.y = q[3]; n.scale = Vector3.ONE * float(q[4])
	var r := RandomNumberGenerator.new(); r.seed = 5; var tr := []; for i in 46: var a := r.randf() * TAU; var v := Vector2(cos(a) * (W * .5 + r.randf_range(4, 18)), sin(a) * (D * .5 + r.randf_range(4, 18))); tr.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * r.randf_range(2.0, 3.6)), Vector3(v.x, 0, v.y)))
	Toys.many(to, "n_tree_5_a" if key == "radar" else "n_tree_1_a", tr.filter(func(q): return absf(q.origin.x) > W * .5 + 3 or absf(q.origin.z) > D * .5 + 3), Color("7c8c80") if key == "radar" else Color("8c8a66"))
static func surf(t: String) -> StandardMaterial3D:
	var m := Toys.mat("sf_" + t); m.texture_repeat = true; m.vertex_color_is_srgb = true; return m
static func _box(st: SurfaceTool, a: Vector3, b_: Vector3, c: Color, k: float) -> void: ## each side with its picture the right size, a little darker towards the floor and by which way it faces
	for f in 6:
		if f == 3 and a.y <= 0.0: continue
		var n: Vector3 = [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD][f]; var q: Array
		match f:
			0: q = [Vector3(b_.x, a.y, b_.z), Vector3(b_.x, a.y, a.z), Vector3(b_.x, b_.y, a.z), Vector3(b_.x, b_.y, b_.z)]
			1: q = [Vector3(a.x, a.y, a.z), Vector3(a.x, a.y, b_.z), Vector3(a.x, b_.y, b_.z), Vector3(a.x, b_.y, a.z)]
			2: q = [Vector3(a.x, b_.y, b_.z), Vector3(b_.x, b_.y, b_.z), Vector3(b_.x, b_.y, a.z), Vector3(a.x, b_.y, a.z)]
			3: q = [Vector3(a.x, a.y, a.z), Vector3(b_.x, a.y, a.z), Vector3(b_.x, a.y, b_.z), Vector3(a.x, a.y, b_.z)]
			4: q = [Vector3(a.x, a.y, b_.z), Vector3(b_.x, a.y, b_.z), Vector3(b_.x, b_.y, b_.z), Vector3(a.x, b_.y, b_.z)]
			5: q = [Vector3(b_.x, a.y, a.z), Vector3(a.x, a.y, a.z), Vector3(a.x, b_.y, a.z), Vector3(b_.x, b_.y, a.z)]
		for i in [0, 2, 1, 0, 3, 2]: var v: Vector3 = q[i]; var u := Vector2(v.z, -v.y) if f < 2 else (Vector2(v.x, v.z) if f < 4 else Vector2(v.x, -v.y)); st.set_normal(n); st.set_uv(u * k); var s: float = (.72 if v.y <= .05 and f != 2 else 1.0) * (.86 if f == 3 else 1.0); st.set_color(Color(c.r * s, c.g * s, c.b * s)); st.add_vertex(v)

# ------------------------------------------------------------ what is solid
func solidify() -> void: ## the cars and barrels stop you as well
	for q in props: var s: Vector3 = FOOT[q[0]]; var c := absf(cos(q[3])); var n := absf(sin(q[3])); var w := s.x * c + s.z * n; var d := s.x * n + s.z * c; lo.append(Vector3(q[1] - w * .46, 0, q[2] - d * .46)); hi.append(Vector3(q[1] + w * .46, s.y, q[2] + d * .46)); tx.append(""); col.append(Color.WHITE)
func ray(o: Vector3, d: Vector3, far: float) -> float: ## how far before something stops it
	var ix := 1.0 / d.x if absf(d.x) > .00001 else 1e9; var iy := 1.0 / d.y if absf(d.y) > .00001 else 1e9; var iz := 1.0 / d.z if absf(d.z) > .00001 else 1e9; var best := far; if d.y < 0.0: best = minf(best, -o.y * iy)
	for i in lo.size():
		var a := lo[i]; var b_ := hi[i]; var x1 := (a.x - o.x) * ix; var x2 := (b_.x - o.x) * ix; var z1 := (a.z - o.z) * iz; var z2 := (b_.z - o.z) * iz; var t0 := maxf(minf(x1, x2), minf(z1, z2)); var t1 := minf(maxf(x1, x2), maxf(z1, z2)); if t0 > t1 or t1 < 0.0 or t0 > best: continue
		var y1 := (a.y - o.y) * iy; var y2 := (b_.y - o.y) * iy; t0 = maxf(t0, minf(y1, y2)); t1 = minf(t1, maxf(y1, y2)); if t0 <= t1 and t0 > 0.0 and t0 < best: best = t0
	return best
func sees(a: Vector3, b_: Vector3) -> bool: var v := b_ - a; var L := v.length(); return L < .1 or ray(a, v / L, L) >= L - .05
func floor_at(p: Vector3, r: float, up := .55) -> float: ## the highest thing underfoot that could be stepped on to
	var h := 0.0
	for i in lo.size(): var a := lo[i]; var b_ := hi[i]; if p.x > a.x - r and p.x < b_.x + r and p.z > a.z - r and p.z < b_.z + r and b_.y <= p.y + up and b_.y > h: h = b_.y
	return h
func blocked(p: Vector3, r: float, h: float, up := .5) -> bool:
	for i in lo.size(): var a := lo[i]; var b_ := hi[i]; if p.x > a.x - r and p.x < b_.x + r and p.z > a.z - r and p.z < b_.z + r and b_.y > p.y + up and a.y < p.y + h: return true
	return false
func move(p: Vector3, v: Vector3, r: float, h: float, up := .5) -> Vector3: ## slide along whatever is in the way
	var q := p + Vector3(v.x, 0, v.z); if not blocked(q, r, h, up): return q
	q = p + Vector3(v.x, 0, 0); if absf(v.x) > .0001 and not blocked(q, r, h, up): return q
	q = p + Vector3(0, 0, v.z); if absf(v.z) > .0001 and not blocked(q, r, h, up): return q
	return p
func _mesh_nav() -> void:
	for p: Vector3 in spawn[0]: spawn[1].append(Vector3(-p.x, p.y, -p.z))
	solidify(); var nx := int(W); var nz := int(D); var ht := {}; tall.resize(nx * nz)
	for z in nz: for x in nx:
		var p := Vector3(x + .5 - W * .5, 0, z + .5 - D * .5); var h := 0.0; var ok := true
		for k in 7: # up on to whatever can be stood on, step by step
			var b2 := 0.0
			for i in lo.size(): var a := lo[i]; var c := hi[i]; if p.x > a.x and p.x < c.x and p.z > a.z and p.z < c.z and a.y < h + 1.7 and c.y > b2: b2 = c.y
			if b2 <= h + .001: break
			h = b2
		if h > 1.95 or blocked(Vector3(p.x, h, p.z), .34, 1.7, .32): ok = false
		tall[z * nx + x] = 0 if ok and h < .3 else (1 if h < 1.5 else 2); if ok: ht[z * nx + x] = h; nav.add_point(z * nx + x, Vector2(p.x, p.z))
	for id: int in ht:
		for q in [[1, 0], [0, 1], [1, 1], [-1, 1]]:
			var x: int = id % nx + q[0]; var z: int = id / nx + q[1]; var j := z * nx + x; if x < 0 or x >= nx or z >= nz or not ht.has(j) or absf(ht[j] - ht[id]) > .72: continue
			if q[0] != 0 and q[1] != 0 and not (ht.has(id + q[0]) and ht.has(id + nx * q[1])): continue
			nav.connect_points(id, j)
	var best := []; var left := {}; for id in nav.get_point_ids(): left[id] = true
	while not left.is_empty(): # leave out little islands nobody can reach
		var s: int = left.keys()[0]; var isl := [s]; left.erase(s); var i := 0
		while i < isl.size():
			for j in nav.get_point_connections(isl[i]): if left.has(j): left.erase(j); isl.append(j)
			i += 1
		if isl.size() > best.size(): best = isl
	var keep := {}; for i in best: keep[i] = true
	for id in nav.get_point_ids(): if not keep.has(id): nav.remove_point(id)
func path(a: Vector3, b_: Vector3) -> PackedVector2Array: var i := nav.get_closest_point(Vector2(a.x, a.z)); var j := nav.get_closest_point(Vector2(b_.x, b_.z)); return nav.get_point_path(i, j) if i >= 0 and j >= 0 else PackedVector2Array()
