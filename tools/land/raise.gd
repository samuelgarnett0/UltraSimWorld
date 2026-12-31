extends Node
## Builds every house of the county once, here, and packs it by the 100 m square -> assets/land/homes.bin. Run: tools/gd.sh --headless res://tools/land/raise.tscn (after bake.py and layout.py)
var T: Town
class Rear extends Backs: ## the same back walls as in town, but packed with the house
	func put(nm: String, p: Vector3, face := Vector3.FORWARD, sc := Vector3.ONE, turn := 0.0) -> void: T.kit.put(nm, T.out_xf(p, face) * Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(sc), Vector3.ZERO))
	func _leaf(_p: Vector3, _face: Vector3, _deg: float, _s: float) -> MeshInstance3D: return null
func V(q: Dictionary) -> Vector3: return Vector3(q.x, 0, q.z)
func _ready() -> void:
	Land.bare = true; Land.open(); Land.raw = FileAccess.get_file_as_bytes("res://tools/land/ground.bin").decompress(Land.NX * Land.NZ * 3, FileAccess.COMPRESSION_DEFLATE); T = Town.new(); add_child(T); T.build(); var n0 := T.buildings.size(); var nl := T.lamps.size(); var nt := T.trees.size()
	Bend.live = false; MK.laying = true; MK.rise = NAN; T.ch = {}; T.flats = []; T.kit = Kit.new(); T.kit.town = T; T.sbody = StaticBody3D.new(); T.signs = Node3D.new(); T.rng.seed = 2201; T.r2.seed = 404
	var homes: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tools/land/homes.json")); var far := []; var r := RandomNumberGenerator.new(); r.seed = 5; var bw := Rear.new(); bw.T = T
	for q: Dictionary in homes:
		var p := V(q); var out := Vector3(q.ox, 0, q.oz); var o := q.duplicate(); o.street = q.st; if q.k == "big": o.d = q.d
		var b: Dictionary = T.plot(q.k, p, out, q.w, o); far.append([b, b.dc]); MK.rise = Hill.at(p.x, p.z); MK.seat(p, out); var xf := T.out_xf(p, out); var z0: float = {terr = 2.2, semi = 5.5, geo = 1.8, cott = .9, villa = 9.0}.get(q.k, 0.0); var g: MK = T.c(p).g; var t: MK = T.c(p).t; var w: float = b.w
		g.xf = xf; g.noline = 1
		if q.k in ["terr", "geo", "cott", "big"]: g.kind = 20 if q.k != "cott" else 21; var f: float = -7.5 if q.k == "big" else -.32; var col := Color("c4baab") if q.k != "cott" else Color(Town.SETT); g.quad(Vector3(-w * .5, .015, f), Vector3(-w * .5, .015, z0 + .1), Vector3(w * .5, .015, z0 + .1), Vector3(w * .5, .015, f), col, [], Vector3.UP)
		if q.k == "big": for s: float in [-1.0, 1.0]: T.kit.put("planter", xf * Transform3D(Basis(), Vector3(s * w * .3, 0, -2.4)))
		g.xf = Transform3D.IDENTITY
		var rr := {}; var id := MK.rid
		if q.k != "big": rr = bw.rear(b, q.y); MK.rid = id
		if q.y <= 0.0 and q.k != "big": g.xf = xf; g.kind = 9; g.noline = 1; g.quad(Vector3(-w * .5, .03, z0 + b.d), Vector3(-w * .5, .03, z0 + b.d + 1.6), Vector3(w * .5, .03, z0 + b.d + 1.6), Vector3(w * .5, .03, z0 + b.d), Color("b5aca0"), [], Vector3.UP); g.xf = Transform3D.IDENTITY # nowhere for a garden: a path along the back
		if q.y > 0.0 and q.k != "big": # what is round the back: fences, and a bit of what people keep there
			var zb: float = z0 + b.d; var y: float = q.y; var fc := Color(["8a6b4c", "7a5c42", "9a7d5a", "6f6f5a"][r.randi() % 4]); t.xf = xf; t.kind = 0; var x := w * .5 - .04; var h := 1.7
			for s: float in [-1.0, 1.0]: t.box(Vector3(s * x, h * .5 - .2, zb + y * .5), Vector3(.05, h + .4, y), fc); T.col_box(xf * Vector3(s * x, h * .5, zb + y * .5), Vector3(.10, h, y), xf.basis.get_euler().y)
			var gx := r.randf_range(-.5, .5) * maxf(0.0, w - 2.6); var ry := xf.basis.get_euler().y # a gate in the far fence, sometimes left open
			for e: Array in [[-w * .5 + .04, gx - .6], [gx + .6, w * .5 - .04]]: t.box(Vector3((e[0] + e[1]) * .5, h * .5 - .2, zb + y - .03), Vector3(e[1] - e[0], h + .4, .05), fc); T.col_box(xf * Vector3((e[0] + e[1]) * .5, h * .5, zb + y - .03), Vector3(e[1] - e[0], h, .10), ry)
			t.xf = Transform3D.IDENTITY; var go := r.randf() < .4; var gt := Transform3D(Basis(Vector3.UP, PI * .5 if go else 0.0), Vector3(gx + (.5 if go else 0.0), 0, zb + y - .03 + (-.5 if go else 0.0))); T.kit.put("b:gate", xf * gt)
			if not go: T.col_box(xf * Vector3(gx, .9, zb + y - .03), Vector3(1.2, 1.8, .12), ry)
			var pd := minf(2.2, y * .45); g.xf = xf; g.kind = 9; g.noline = 1; g.quad(Vector3(-w * .5 + .1, .03, zb), Vector3(-w * .5 + .1, .03, zb + pd), Vector3(w * .5 - .1, .03, zb + pd), Vector3(w * .5 - .1, .03, zb), Color(["c2b8a8", "b5aca0", "cbbfae"][r.randi() % 3]), [], Vector3.UP); g.xf = Transform3D.IDENTITY # flags outside the back door
			if y - pd > 3.0 and w > 5.0: # and one thing the family actually uses
				var it: String = ["b:trampoline", "b:washing_b", "b:airer", "b:pool", "b:patio", "b:swing_g"][r.randi() % 6]; T.kit.put(it, xf * Transform3D(Basis(Vector3.UP, r.randf_range(-.2, .2)), Vector3(w * .12, 0, zb + pd + (y - pd) * .38)))
				if it in ["b:trampoline", "b:patio"]: T.col_box(xf * Vector3(w * .12, .4, zb + pd + (y - pd) * .38), Vector3(2.8, .8, 2.8) if it == "b:trampoline" else Vector3(1, .8, 1), ry)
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
	for q in JSON.parse_string(FileAccess.get_file_as_string("res://tools/land/bits.json")):
		var p := Vector3(q[1], 0, q[2]); if q[5] != null: p.y = float(q[5]) - Hill.at(p.x, p.z)
		if q[5] == null and Land.over(p.x, p.z, -1, .3): continue # never in the road
		var nm: String = q[0]; var bs := Basis(Vector3.UP, q[3]); if nm == "lamp_vic": T._lamp(p, -bs.z, true); continue
		if not Kit.man.has(nm): Kit.mesh("bench"); 
		if nm[1] != ":" and not Kit.man.has(nm): print("LOG no ", nm); continue
		T.kit.put(nm, Transform3D(bs * Basis.from_scale(Vector3.ONE * float(q[4])), p), Color(["d94f4f", "3f8fc9", "f2c14e", "4fae7a", "f4f1ea", "ef8fb0"][r.randi() % 6]) if nm in ["hut", "parasol", "deckchair", "boat"] else Color.WHITE, r.randf())
		if nm.begins_with("tree"): T.col_box(p + Vector3(0, 1.4, 0), Vector3(.45, 3.2, .45)); T.shade(Transform3D.IDENTITY, p + Vector3(0, .02, 0), 2.6 * q[4], 2.6 * q[4], .8, true)
		elif nm in ["hut", "bench", "bed", "postbox", "phonebox", "cabinet", "bin_", "rail"]: var z: Vector3 = {hut = Vector3(2.0, 2.6, 2.0), bench = Vector3(1.6, .8, .6), bed = Vector3(1.8, .5, 1.2), rail = Vector3(1.04, 1.2, .12), cabinet = Vector3(.9, 1.2, .4)}.get(nm, Vector3(.7, 1.6, .7)); T.col_box(p + Vector3(0, z.y * .5, 0), z, q[3])
	var fuels := [] # filling stations: the canopy, two islands of pumps, a shop, chargers down one side
	for q in JSON.parse_string(FileAccess.get_file_as_string("res://tools/land/fuels.json")):
		var p := V(q); var o := Vector3(q.ox, 0, q.oz); MK.rise = Hill.at(p.x - o.x * 12.0, p.z - o.z * 12.0); MK.seat(p, o); var xf := T.out_xf(p, o); var ry := xf.basis.get_euler().y; var g: MK = T.c(p).g; var t: MK = T.c(p).t; var gl: MK = T.c(p).l; var w2: float = q.w * .5; var tar := Color("a9a69e"); g.xf = xf; g.noline = 1; g.kind = 9; var P := func(nm: String, v: Vector3, s := 1.0) -> void: T.kit.put(nm, xf * Transform3D(Basis.from_scale(Vector3.ONE * s), v), Color.WHITE, r.randf())
		var lay := func(x0: float, x1: float, z0: float, z1: float, y: float, c: Color) -> void: g.quad(Vector3(x0, y, z0), Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z0), c, [], Vector3.UP)
		lay.call(-w2, w2, -1.3, q.d, .03, tar); if q.has("lot"): lay.call(w2, 96.0, -1.3, 37.7, .03, tar)
		g.kind = 9; for i in 8: lay.call(w2 - 5.2, w2 - .4, 3.0 + i * 3.0, 3.1 + i * 3.0, .045, Color("f0f2f3")) # charging bays
		if q.has("lot"): for i in 23: for z: float in [10.6, 19.6]: lay.call(22.7 + i * 2.7, 22.8 + i * 2.7, z, z + 4.8, .045, Color("f0f2f3"))
		g.xf = Transform3D.IDENTITY; var x := -3.0; var z := 9.0
		P.call("b:fuelroof", Vector3(x, 0, z)); for s: float in [-1.0, 1.0]: for e: float in [-1.0, 1.0]: T.col_box(xf * Vector3(x + s * 3.4, 2.0, z + e * 1.5), Vector3(.4, 4.0, .4), ry)
		var f := {nm = q.nm, pumps = [], ev = [], at = MK.stands[MK.rid] * p}
		for e: float in [-1.0, 1.0]: P.call("b:fuelpump", Vector3(x, 0, z + e * 1.5)); T.col_box(xf * Vector3(x, .9, z + e * 1.5), Vector3(3.2, 1.8, .9), ry); f.pumps.append(MK.stands[MK.rid] * (xf * Vector3(x, 0, z + e * 1.5)))
		P.call("b:fuelshop", Vector3(x, 0, 18.4)); T.col_box(xf * Vector3(x, 1.7, 20.8), Vector3(9, 3.4, 4.8), ry); P.call("b:fuelpole", Vector3(-w2 + 2.2, 0, 1.6)); T.col_box(xf * Vector3(-w2 + 2.2, 1, 1.6), Vector3(1.9, 2, .7), ry)
		for i in 4: var v := Vector3(w2 - .5, 0, 4.6 + i * 3.0); T.kit.put("r:evc", xf * Transform3D(Basis(Vector3.UP, PI * .5), v)); T.col_box(xf * (v + Vector3(0, .75, 0)), Vector3(.4, 1.5, .4), ry); f.ev.append(MK.stands[MK.rid] * (xf * v))
		gl.xf = xf; for v: Array in [[Vector3(x, .06, z), 8.6], [Vector3(x, .06, 16.4), 4.6]]: var e: float = v[1]; gl.quad(v[0] + Vector3(-e, 0, -e * .7), v[0] + Vector3(-e, 0, e * .7), v[0] + Vector3(e, 0, e * .7), v[0] + Vector3(e, 0, -e * .7), Color("cfe6f4").darkened(.05), [], Vector3.UP)
		gl.xf = Transform3D.IDENTITY; for s: float in [-1.0, 1.0]: T.lamps.append(xf * Vector3(x + s * 3.0, 4.5, z))
		f.door = MK.stands[MK.rid] * (xf * Vector3(x + .7, 0, 17.7)); f.out = MK.stands[MK.rid].basis * o; fuels.append(f); MK.rise = NAN
	for q in JSON.parse_string(FileAccess.get_file_as_string("res://tools/land/signs.json")) + [{x = 3226.8, z = -2347.5, ox = -0.835, oz = 0.551, c = "b", t = ["M39 ENDS", "Extension to the east: works", "All traffic turn back"]}]:
		var p := Vector3(q.x, 0, q.z); var t: MK = T.c(p).t; MK.rise = float(q.y) if q.has("y") else Hill.at(p.x, p.z); var xf := T.out_xf(p, Vector3(q.ox, 0, q.oz)); if q.has("y"): xf = Transform3D(Basis.looking_at(-Vector3(q.ox, 0, q.oz), Vector3.UP), Vector3(p.x, 0, p.z)); MK.seat(p, Vector3(q.ox, 0, q.oz)); t.xf = xf; t.kind = 0
		var vil: bool = q.c in ["v", "r"]; var n: int = q.t.size(); var lh := .40; var w := 1.0; for s: String in q.t: w = maxf(w, UI.F_TITLE.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x / 64.0 * lh * .82 + .5)
		var h := n * lh + .26; var y := 1.0 if vil else 1.9; var back := Color({g = "0f6b46", b = "1f5fb0", w = "f4f5f2", v = "f4f5f2", r = "16324f"}[q.c]); var ink := Color("ffffff") if q.c in ["g", "b", "r"] else Color("15151f")
		t.box(Vector3(0, y + h * .5, 0), Vector3(w, h, .06), ink if not vil else Color("2a3560" if q.c == "v" else "16324f")); t.box(Vector3(0, y + h * .5, -.02), Vector3(w - .08, h - .08, .05), back)
		for s: float in [-1.0, 1.0]: t.cyl(Vector3(s * w * .34, -.6, .07), Vector3(s * w * .34, y + h - .05, .07), .045, .045, 6, Color("8b939b"))
		for i in n: T.sign3(q.t[i], xf, Vector3(0, y + (float(q.y) - Hill.at(p.x, p.z) if q.has("y") else 0.0) + h - .13 - (i + .5) * lh, -.06), lh * (.72 if not (vil and i) else .44), ink if not (vil and i) else Color("4a5568"), w - .3)
		t.xf = Transform3D.IDENTITY; T.col_box(xf * Vector3(0, 1, 0), Vector3(w * .8, 2, .15), xf.basis.get_euler().y); MK.rise = NAN
	var up := func(p: Vector3) -> Vector3: return Hill.lift(Transform3D(Basis(), p)).origin
	var out := {n0 = n0, homes = [], lamps = [], signs = [], far = [], fuels = fuels}
	for i in range(n0, T.buildings.size()):
		var b: Dictionary = T.buildings[i]; var s: Transform3D = MK.stands[b.rid]; b.rise = s.origin.y; b.pos = s * b.pos; b.door = s * b.door; b.out = s.basis * b.out; b.erase("rid"); b.plan = Rect2()
		if b.has("back"):
			for q in ["door", "win", "sill"]: b.back[q] = s * b.back[q]
			b.back.face = b.out; b.back.erase("leaf")
		out.homes.append(b)
	for i in range(nl, T.lamps.size()): out.lamps.append(up.call(T.lamps[i]))
	for l: Label3D in T.signs.get_children(): out.signs.append([l.text, l.transform, l.pixel_size, l.modulate])
	var cells := {}; var cell := func(p: Vector3) -> Dictionary: return cells.get_or_add(Vector2i(floori(p.x / 100.0), floori(p.z / 100.0)), {m = {}, kit = {}, col = PackedFloat32Array()})
	for k in T.ch: Hill.drape(T.ch[k].g)
	_plots(out)
	for k in T.ch:
		var e: Dictionary = T.ch[k]; var O := Vector3(k.x * 100.0, 0, k.y * 100.0); var c: Dictionary = cell.call(O + Vector3(1, 0, 1))
		for q in e:
			var m: MK = e[q]; if q != "g": Hill.drape(m)
			if m.V.is_empty(): continue
			var P := m.V; for i in P.size(): P[i] -= O
			var C := PackedByteArray(); C.resize(m.C.size() * 4); for i in m.C.size(): C.encode_u32(i * 4, m.C[i].to_abgr32())
			c.m[q] = [P, m.N, C, m.U, m.U2, m.I]
	var verts := 0
	for k in T.kit.q: 
		for row in T.kit.q[k]:
			var x: Transform3D = row[0]; var c: Dictionary = cell.call(x.origin); var O := Vector3(floorf(x.origin.x / 100.0) * 100.0, 0, floorf(x.origin.z / 100.0) * 100.0); var tn: Color = row[1].srgb_to_linear(); var b := x.basis; var p := x.origin - O
			if not c.kit.has(k[1]): c.kit[k[1]] = PackedFloat32Array()
			c.kit[k[1]].append_array(PackedFloat32Array([b.x.x, b.y.x, b.z.x, p.x, b.x.y, b.y.y, b.z.y, p.y, b.x.z, b.y.z, b.z.z, p.z, tn.r, tn.g, tn.b, row[2]]))
	for s: CollisionShape3D in T.sbody.get_children(): var x := s.transform; var c: Dictionary = cell.call(x.origin); var z: Vector3 = (s.shape as BoxShape3D).size; c.col.append_array(PackedFloat32Array([x.origin.x, x.origin.y, x.origin.z, x.basis.get_euler().y, z.x, z.y, z.z]))
	var f := FileAccess.open("res://assets/land/homes.bin", FileAccess.WRITE); var blob := PackedByteArray(); out.cells = {}
	for k in cells:
		var raw := var_to_bytes(cells[k]); var z := raw.compress(FileAccess.COMPRESSION_ZSTD); out.cells[k] = [blob.size(), z.size(), raw.size()]; blob.append_array(z); for q in cells[k].m: verts += cells[k].m[q][0].size()
	f.store_var(out); f.store_buffer(blob); f.close(); print("LOG homes ", out.homes.size(), " from id ", n0, " cells ", cells.size(), " corners ", verts, " size ", blob.size() / 1024, " kB, lamps ", out.lamps.size(), " boxes ", T.sbody.get_child_count()); get_tree().quit()
## Every yard, garden and forecourt stands level at the height of its own door. The land is cut down under it, a low wall holds up its edges, and feet are told where its top is.
func _plots(out: Dictionary) -> void:
	var bins := {}; var S := Land.S; var tris := []
	for k in T.ch:
		var m: MK = T.ch[k].g
		for i in range(0, m.I.size(), 3):
			var a := m.V[m.I[i]]; var b := m.V[m.I[i + 1]]; var c := m.V[m.I[i + 2]]; if m.R[m.I[i]] < 0 or (b - a).cross(c - a).normalized().y > -.85: continue # facing up is clockwise here
			tris.append([a, b, c, m]); var lo := a.min(b).min(c); var hi := a.max(b).max(c)
			for x in range(floori(lo.x / 10.0), floori(hi.x / 10.0) + 1): for z in range(floori(lo.z / 10.0), floori(hi.z / 10.0) + 1): bins.get_or_add(Vector2i(x, z), PackedFloat32Array()).append_array(PackedFloat32Array([a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z]))
			var y := roundi((lo.y - .22 + 20.0) * 100.0)
			for u in range(floori((lo.x - .4 - Land.X0) / S), ceili((hi.x + .4 - Land.X0) / S) + 1): for v in range(floori((lo.z - .4 - Land.Z0) / S), ceili((hi.z + .4 - Land.Z0) / S) + 1):
				if u < 0 or v < 0 or u >= Land.NX or v >= Land.NZ: continue
				var P := Vector2(Land.X0 + u * S, Land.Z0 + v * S); var near := Geometry2D.get_closest_point_to_segment(P, Vector2(a.x, a.z), Vector2(b.x, b.z)).distance_to(P)
				near = minf(near, Geometry2D.get_closest_point_to_segment(P, Vector2(b.x, b.z), Vector2(c.x, c.z)).distance_to(P)); near = minf(near, Geometry2D.get_closest_point_to_segment(P, Vector2(c.x, c.z), Vector2(a.x, a.z)).distance_to(P))
				if near > S * 1.42 and not Geometry2D.point_is_inside_triangle(P, Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(c.x, c.z)): continue
				var at := (v * Land.NX + u) * 2; Land.raw.encode_u16(at, mini(Land.raw.decode_u16(at), y))
	for o in Land.roads: # and the land never stands above a road that runs through it
		if o.k in ["t", "w", "d"]: continue
		var side: float = o.hw + (2.9 if o.k == "s" else .6)
		for i in o.p.size() - 1:
			var a: Vector3 = o.p[i]; var b: Vector3 = o.p[i + 1]; var lo := a.min(b); var hi := a.max(b); var r := side + S * 1.42
			for u in range(floori((lo.x - r - Land.X0) / S), ceili((hi.x + r - Land.X0) / S) + 1): for v in range(floori((lo.z - r - Land.Z0) / S), ceili((hi.z + r - Land.Z0) / S) + 1):
				if u < 0 or v < 0 or u >= Land.NX or v >= Land.NZ: continue
				var P := Vector2(Land.X0 + u * S, Land.Z0 + v * S); var A := Vector2(a.x, a.z); var D := Vector2(b.x, b.z) - A; var f := clampf((P - A).dot(D) / D.length_squared(), 0.0, 1.0); if P.distance_to(A + D * f) > r: continue
				var at := (v * Land.NX + u) * 2; Land.raw.encode_u16(at, mini(Land.raw.decode_u16(at), roundi((lerpf(a.y, b.y, f) - .16 + 20.0) * 100.0)))
	out.pads = bins; var n := 0
	for q in tris: # the edges
		for e in 3:
			var a: Vector3 = q[e]; var b: Vector3 = q[(e + 1) % 3]; var c: Vector3 = q[(e + 2) % 3]; var o := (b - a).cross(Vector3.UP).normalized(); if o.dot(c - a) > 0.0: o = -o
			var M := (a + b) * .5 + o * .06; if Land.pad(M.x, M.z, bins) > M.y - .05 or Land.over(M.x, M.z): continue
			var A := a; var B := b; if o.cross(Vector3.UP).dot(b - a) > 0.0: A = b; B = a
			var ya := Land.soil(A.x, A.z) - .15; var yb := Land.soil(B.x, B.z) - .15; if ya > A.y and yb > B.y: continue
			var m: MK = q[3]; var s0 := m.V.size(); m.kind = 9; m.noline = 1; m.xf = Transform3D.IDENTITY; m.quad(A, Vector3(A.x, minf(ya, A.y), A.z), Vector3(B.x, minf(yb, B.y), B.z), B, Color("a39a8b"), [], o); n += 1
	print("LOG plots: ", tris.size(), " pieces, ", n, " edges held up"); var f := FileAccess.open("res://assets/land/land.bin", FileAccess.WRITE); f.store_buffer(Land.raw.compress(FileAccess.COMPRESSION_DEFLATE)); f.close()
func Kit_has(nm: String) -> bool: return Street._index("backs").man.has(nm.substr(2))
