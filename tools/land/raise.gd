extends Node
## Builds every house of the county once, here, and packs it by the 100 m square -> assets/land/homes.bin. Run: tools/gd.sh --headless res://tools/land/raise.tscn (after bake.py and layout.py)
var T: Town
func V(q: Dictionary) -> Vector3: return Vector3(q.x, 0, q.z)
func _ready() -> void:
	Land.bare = true; T = Town.new(); add_child(T); T.build(); var n0 := T.buildings.size(); var nl := T.lamps.size(); var nt := T.trees.size()
	Bend.live = false; MK.laying = true; MK.rise = NAN; T.ch = {}; T.flats = []; T.kit = Kit.new(); T.kit.town = T; T.sbody = StaticBody3D.new(); T.signs = Node3D.new(); T.rng.seed = 2201; T.r2.seed = 404
	var homes: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tools/land/homes.json")); var far := []; var r := RandomNumberGenerator.new(); r.seed = 5
	for q: Dictionary in homes:
		var p := V(q); var out := Vector3(q.ox, 0, q.oz); var o := q.duplicate(); o.street = q.st; if q.k == "big": o.d = q.d
		var b: Dictionary = T.plot(q.k, p, out, q.w, o); far.append([b, b.dc]); MK.rise = Hill.at(p.x, p.z); MK.seat(p, out); var xf := T.out_xf(p, out); var z0: float = {terr = 2.2, semi = 5.5, geo = 1.8, cott = .9, villa = 9.0}.get(q.k, 0.0); var g: MK = T.c(p).g; var t: MK = T.c(p).t; var w: float = b.w
		g.xf = xf; g.noline = 1
		if q.k in ["terr", "geo", "cott", "big"]: g.kind = 20 if q.k != "cott" else 21; var f: float = -7.5 if q.k == "big" else -.32; var col := Color("c4baab") if q.k != "cott" else Color(Town.SETT); g.quad(Vector3(-w * .5, .015, f), Vector3(-w * .5, .015, z0 + .1), Vector3(w * .5, .015, z0 + .1), Vector3(w * .5, .015, f), col, [], Vector3.UP)
		if q.k == "big": for s: float in [-1.0, 1.0]: T.kit.put("planter", xf * Transform3D(Basis(), Vector3(s * w * .3, 0, -2.4)))
		g.xf = Transform3D.IDENTITY
		if q.y > 0.0 and q.k != "big": # what is round the back: fences, and a bit of what people keep there
			var zb: float = z0 + b.d; var y: float = q.y; var fc := Color(["8a6b4c", "7a5c42", "9a7d5a", "6f6f5a"][r.randi() % 4]); t.xf = xf; t.kind = 0; var x := w * .5 - .04; var h := 1.7
			for s: float in [-1.0, 1.0]: t.box(Vector3(s * x, h * .5 - .2, zb + y * .5), Vector3(.05, h + .4, y), fc); T.col_box(xf * Vector3(s * x, h * .5, zb + y * .5), Vector3(.10, h, y), xf.basis.get_euler().y)
			t.box(Vector3(0, h * .5 - .2, zb + y - .03), Vector3(w - .08, h + .4, .05), fc); T.col_box(xf * Vector3(0, h * .5, zb + y - .03), Vector3(w - .08, h, .10), xf.basis.get_euler().y); t.xf = Transform3D.IDENTITY
			var put := func(nm: String, a: float, z: float, s := 1.0) -> void: T.kit.put(nm, xf * Transform3D(Basis(Vector3.UP, r.randf() * TAU) * Basis.from_scale(Vector3.ONE * s), Vector3(a * w, 0, zb + z)), Color.WHITE, r.randf())
			if r.randf() < .5: put.call("b:shed" if Kit_has("b:shed") else "shrub", -.25, y - 1.6)
			for i in r.randi_range(1, 4): put.call("shrub", r.randf_range(-.4, .4), y - r.randf_range(.6, 1.4), r.randf_range(.7, 1.2))
			if y > 5.0 and r.randf() < .3: T._tree(t, xf * Vector3(r.randf_range(-.3, .3) * w, 0, zb + y - 1.8), r.randf_range(.5, .8))
		MK.rise = NAN
	for o in Land.roads: # lamps down the streets, one side then the other
		if o.k != "s": continue
		var d := 9.0; var i := 0; var n: int = o.p.size() - 1
		while d < n * 5.0 - 6.0:
			var j := int(d / 5.0); var s := 1.0 if i % 2 else -1.0; var p: Vector3 = o.p[j].lerp(o.p[j + 1], fmod(d, 5.0) / 5.0) + o.s[j] * s * (o.hw + .55); p.y = 0; i += 1; d += 27.0
			if not Land.road(p.x, p.z).is_empty(): continue
			T._lamp(p, -o.s[j] * s, o.n in ["Westover Parade", "Undercliff Drive", "Old Priory Road", "Dorchester Road", "Princes Street"])
	var up := func(p: Vector3) -> Vector3: return Hill.lift(Transform3D(Basis(), p)).origin
	var out := {n0 = n0, homes = [], lamps = [], signs = [], far = []}
	for i in range(n0, T.buildings.size()):
		var b: Dictionary = T.buildings[i]; var s: Transform3D = MK.stands[b.rid]; b.rise = s.origin.y; b.pos = s * b.pos; b.door = s * b.door; b.out = s.basis * b.out; b.erase("rid"); b.plan = Rect2(); out.homes.append(b)
	for i in range(nl, T.lamps.size()): out.lamps.append(up.call(T.lamps[i]))
	for l: Label3D in T.signs.get_children(): out.signs.append([l.text, l.transform, l.pixel_size, l.modulate])
	var cells := {}; var cell := func(p: Vector3) -> Dictionary: return cells.get_or_add(Vector2i(floori(p.x / 100.0), floori(p.z / 100.0)), {m = {}, kit = {}, col = PackedFloat32Array()})
	for k in T.ch:
		var e: Dictionary = T.ch[k]; var O := Vector3(k.x * 100.0, 0, k.y * 100.0); var c: Dictionary = cell.call(O + Vector3(1, 0, 1))
		for q in e:
			var m: MK = e[q]; Hill.drape(m); if m.V.is_empty(): continue
			var P := m.V; for i in P.size(): P[i] -= O
			var C := PackedByteArray(); C.resize(m.C.size() * 4); for i in m.C.size(): C.encode_u32(i * 4, m.C[i].to_abgr32())
			c.m[q] = [P, m.N, C, m.U, m.U2, m.I]
	var verts := 0
	for k in T.kit.q: 
		for row in T.kit.q[k]:
			var x: Transform3D = row[0]; var c: Dictionary = cell.call(x.origin); var O := Vector3(floorf(x.origin.x / 100.0) * 100.0, 0, floorf(x.origin.z / 100.0) * 100.0); var tn: Color = row[1].srgb_to_linear(); var b := x.basis; var p := x.origin - O
			(c.kit.get_or_add(k[1], PackedFloat32Array()) as PackedFloat32Array).append_array(PackedFloat32Array([b.x.x, b.y.x, b.z.x, p.x, b.x.y, b.y.y, b.z.y, p.y, b.x.z, b.y.z, b.z.z, p.z, tn.r, tn.g, tn.b, row[2]]))
	for s: CollisionShape3D in T.sbody.get_children(): var x := s.transform; var c: Dictionary = cell.call(x.origin); var z: Vector3 = (s.shape as BoxShape3D).size; c.col.append_array(PackedFloat32Array([x.origin.x, x.origin.y, x.origin.z, x.basis.get_euler().y, z.x, z.y, z.z]))
	var f := FileAccess.open("res://assets/land/homes.bin", FileAccess.WRITE); var blob := PackedByteArray(); out.cells = {}
	for k in cells:
		var raw := var_to_bytes(cells[k]); var z := raw.compress(FileAccess.COMPRESSION_ZSTD); out.cells[k] = [blob.size(), z.size(), raw.size()]; blob.append_array(z); for q in cells[k].m: verts += cells[k].m[q][0].size()
	f.store_var(out); f.store_buffer(blob); f.close(); print("LOG homes ", out.homes.size(), " from id ", n0, " cells ", cells.size(), " corners ", verts, " size ", blob.size() / 1024, " kB, lamps ", out.lamps.size(), " boxes ", T.sbody.get_child_count()); get_tree().quit()
func Kit_has(nm: String) -> bool: return Street._index("backs").man.has(nm.substr(2))
