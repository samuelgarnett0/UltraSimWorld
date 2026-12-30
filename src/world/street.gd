class_name Street
extends RefCounted
## Loads the modelled shops and street pieces (assets/street/*.bin). Each has a full mesh (0) and a light one for the distance (1).
static var _f := {}
static var _m := {}
static var info := {}

static func _index(file: String) -> Dictionary:
	if not _f.has(file):
		var f := FileAccess.open("res://assets/street/%s.bin" % file, FileAccess.READ); var n := f.get_32(); var man: Dictionary = JSON.parse_string(f.get_buffer(n).get_string_from_utf8()); _f[file] = {man = man, base = 4 + n}
		if FileAccess.file_exists("res://assets/street/%s.json" % file): info.merge(JSON.parse_string(FileAccess.get_file_as_string("res://assets/street/%s.json" % file)))
	return _f[file]

static func mesh(file: String, nm: String, lod := 0) -> ArrayMesh:
	var key := "%s/%s/%d" % [file, nm, lod]
	if _m.has(key): return _m[key]
	var swap := []; var id := nm.get_slice("~", 0)
	if id != nm: var alt: Dictionary = names()[id][int(nm.get_slice("~", 1)) - 1]; swap = [alt.m, [alt.col, alt.wall]]
	var ix := _index(file); var e: Dictionary = ix.man[id]; var f := FileAccess.open("res://assets/street/%s.bin" % file, FileAccess.READ); f.seek(ix.base + int(e.o)); var raw := f.get_buffer(int(e.z)).decompress(int(e.n), FileAccess.COMPRESSION_DEFLATE)
	for l in 1 if file == "inside" else 2: _m["%s/%s/%d" % [file, nm, l]] = _build(raw, e.a, str(l), file == "shops", file == "inside", swap)
	if file == "goods": for l in 2: _print(_m["%s/%s/%d" % [file, nm, l]], nm)
	return _m[key]
## Printed labels: every packet, tin, bottle and book has its own, laid on the shape it is really on (tools/art/street/labels.py)
static var _lab := {}; static var _labm: ShaderMaterial
static func _print(m: ArrayMesh, nm: String) -> void:
	if _lab.is_empty(): _lab = JSON.parse_string(FileAccess.get_file_as_string("res://assets/street/labels.json")); _labm = ShaderMaterial.new(); _labm.shader = Mats.shader("label"); _labm.set_shader_parameter("pic", load("res://assets/street/labels.webp"))
	if not _lab.has(nm): return
	var q: Array = _lab[nm]; var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array()
	for i in range(0, q[0].size(), 3): V.append(Vector3(q[0][i], q[0][i + 1], q[0][i + 2])); N.append(Vector3(q[1][i], q[1][i + 1], q[1][i + 2]))
	for i in range(0, q[2].size(), 2): U.append(Vector2(q[2][i], q[2][i + 1]))
	var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = V; r[Mesh.ARRAY_NORMAL] = N; r[Mesh.ARRAY_TEX_UV] = U; r[Mesh.ARRAY_INDEX] = PackedInt32Array(q[3]); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r); m.surface_set_material(m.get_surface_count() - 1, _labm)

## The same shop under another name: the second and third of a kind in town have their own boards (tools/art/street/signs.py, ALT)
static var _n := {}
static func names() -> Dictionary:
	if _n.is_empty(): _n = JSON.parse_string(FileAccess.get_file_as_string("res://assets/street/names.json"))
	return _n
static func _resign(U: PackedVector2Array, K: PackedByteArray, swap: Array) -> PackedVector2Array:
	var from := []; var to := []
	for q in swap: from.append(Rect2(q[0][0], q[0][1], q[0][2] - q[0][0], q[0][3] - q[0][1])); to.append(Rect2(q[1][0], q[1][1], q[1][2] - q[1][0], q[1][3] - q[1][1]))
	for i in U.size():
		if K[i * 4] != 6: continue
		for j in from.size():
			var a: Rect2 = from[j]
			if a.grow(.0004).has_point(U[i]): var b: Rect2 = to[j]; U[i] = b.position + (U[i] - a.position) / a.size * b.size; break
	return U
## Another shop of the same build in other paint: whatever is a shade of the first one's woodwork or wall becomes the same shade of the new one
static func _repaint(C: PackedByteArray, K: PackedByteArray, to: Array) -> PackedByteArray:
	var a := Color(to[0][0]); var b := Color(to[0][1]); var wa := Color(to[1][0]); var wb := Color(to[1][1]); var seen := {}
	for i in range(0, C.size(), 4):
		var wall: bool = K[i] == 1 or K[i] == 2; if not wall and K[i] != 0 and K[i] != 8: continue
		var key := C[i] | C[i + 1] << 8 | C[i + 2] << 16 | (1 << 24 if wall else 0)
		if not seen.has(key):
			var o: Color = wa if wall else a; var n: Color = wb if wall else b; var k := Vector3(C[i] / 255.0 / maxf(o.r, .01), C[i + 1] / 255.0 / maxf(o.g, .01), C[i + 2] / 255.0 / maxf(o.b, .01)); var m := (k.x + k.y + k.z) / 3.0
			seen[key] = null if maxf(maxf(absf(k.x - m), absf(k.y - m)), absf(k.z - m)) > .05 * m + .012 or m > 1.45 or m < .3 else [int(clampf(n.r * k.x, 0, 1) * 255), int(clampf(n.g * k.y, 0, 1) * 255), int(clampf(n.b * k.z, 0, 1) * 255)]
		var v = seen[key]; if v != null: C[i] = v[0]; C[i + 1] = v[1]; C[i + 2] = v[2]
	return C
static func cut(K: PackedByteArray) -> String: ## which version of the shader a piece needs, from the kinds of surface in it
	for i in range(0, K.size(), 4):
		if K[i] == 7: return "street_leaf"
		if K[i] == 14 or K[i] == 15: return "street_bird"
	return "street"
## The thinner drawing orders kept with a piece (tools/art/thinner.py): metres it strays -> order. Godot takes whichever strays by less than a dot.
static func orders(a: Dictionary, p: String, g: Callable) -> Dictionary:
	var o := {}
	for k: String in a: if k.begins_with(p + "I~"): o[float(k.get_slice("~", 1))] = g.call(k.trim_prefix(p)).to_int32_array()
	return o
static func _leafy(I: PackedInt32Array, K: PackedByteArray) -> Array:
	var a := PackedInt32Array(); var b := PackedInt32Array()
	for i in range(0, I.size(), 3):
		if K[I[i] * 4] == 7: b.append(I[i]); b.append(I[i + 1]); b.append(I[i + 2])
		else: a.append(I[i]); a.append(I[i + 1]); a.append(I[i + 2])
	return [a, b]
static func _build(raw: PackedByteArray, a: Dictionary, l: String, split := false, shop := false, swap := []) -> ArrayMesh:
	var m := ArrayMesh.new()
	for sf in ["a", "g", "p"]:
		var p: String = sf + l
		if not a.has(p + "V"): continue
		var g := func(k: String) -> PackedByteArray: return raw.slice(int(a[p + k][0]), int(a[p + k][0]) + int(a[p + k][1]))
		var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = g.call("V").to_vector3_array(); r[Mesh.ARRAY_NORMAL] = g.call("N").to_vector3_array(); r[Mesh.ARRAY_TEX_UV] = g.call("U").to_vector2_array(); r[Mesh.ARRAY_CUSTOM0] = g.call("C"); r[Mesh.ARRAY_CUSTOM1] = g.call("K"); r[Mesh.ARRAY_INDEX] = g.call("I").to_int32_array()
		if not swap.is_empty() and sf == "a": r[Mesh.ARRAY_TEX_UV] = _resign(r[Mesh.ARRAY_TEX_UV], r[Mesh.ARRAY_CUSTOM1], swap[0]); r[Mesh.ARRAY_CUSTOM0] = _repaint(r[Mesh.ARRAY_CUSTOM0], r[Mesh.ARRAY_CUSTOM1], swap[1])
		var far := orders(a, p, g); if sf == "a": m.set_meta("far", far.duplicate())
		var sets := [[r[Mesh.ARRAY_INDEX], ("street_shop" if shop else cut(r[Mesh.ARRAY_CUSTOM1])) if sf == "a" else ("glass" if sf == "g" else "street"), far]]
		if split and sets[0][1] == "street_leaf": # a shop front with a few hanging baskets: only the baskets need the slower leaf drawing
			var K: PackedByteArray = r[Mesh.ARRAY_CUSTOM1]; var two := _leafy(r[Mesh.ARRAY_INDEX], K); sets = [[two[0], "street", {}], [two[1], "street_leaf", {}]]
			for e in far: two = _leafy(far[e], K); sets[0][2][e] = two[0]; sets[1][2][e] = two[1]
		for q in sets:
			if q[0].is_empty(): continue
			for e in q[2]: if q[2][e].is_empty(): q[2][e] = q[0].slice(0, 3)
			r[Mesh.ARRAY_INDEX] = q[0]; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r, [], q[2], (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)); m.surface_set_material(m.get_surface_count() - 1, Mats.named(q[1]))
	return m

## The plain numbers of a piece, for joining many into one mesh: [corners, normals, uv, colour, kind, order, has leaves, thinner orders]
static var _r := {}
static func raw(file: String, nm: String) -> Array:
	var key := file + nm
	if not _r.has(key):
		var m := mesh(file, nm); var a := m.surface_get_arrays(0); var far: Dictionary = m.get_meta("far", {})
		_r[key] = [a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_NORMAL], a[Mesh.ARRAY_TEX_UV], a[Mesh.ARRAY_CUSTOM0], a[Mesh.ARRAY_CUSTOM1], a[Mesh.ARRAY_INDEX], cut(a[Mesh.ARRAY_CUSTOM1]) == "street_leaf", far]
	return _r[key]
const STEPS := [.006, .018, .045, .11, .25]
## Many pieces as one: joins their drawing orders, and their thinner ones step by step. l holds [raw, place]; at[i] is where piece i's corners begin.
static func join_orders(l: Array, at: PackedInt32Array) -> Array:
	var full := _shift(l.map(func(e): return e[0][5]), at); var far := {}; var last := full.size()
	for s: float in STEPS:
		var sets := []; var n := 0
		for e in l:
			var k: float = e[1].basis.get_scale().x; var pick: PackedInt32Array = e[0][5]
			for q: float in e[0][7]: if q * k <= s * 1.01: pick = e[0][7][q]
			sets.append(pick); n += pick.size()
		if n < last * .85: far[s] = _shift(sets, at); last = n
	return [full, far]
static func _shift(sets: Array, at: PackedInt32Array) -> PackedInt32Array:
	var n := 0; for q in sets: n += q.size()
	var I := PackedInt32Array(); I.resize(n); var j := 0
	for i in sets.size():
		var b := at[i]; for v in sets[i] as PackedInt32Array: I[j] = v + b; j += 1
	return I
