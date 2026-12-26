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
	var ix := _index(file); var e: Dictionary = ix.man[nm]; var f := FileAccess.open("res://assets/street/%s.bin" % file, FileAccess.READ); f.seek(ix.base + int(e.o)); var raw := f.get_buffer(int(e.z)).decompress(int(e.n), FileAccess.COMPRESSION_DEFLATE)
	for l in 1 if file == "inside" else 2: _m["%s/%s/%d" % [file, nm, l]] = _build(raw, e.a, str(l), file == "shops", file == "inside")
	return _m[key]

static func cut(K: PackedByteArray) -> String: ## which version of the shader a piece needs, from the kinds of surface in it
	for i in range(0, K.size(), 4):
		if K[i] == 7: return "street_leaf"
		if K[i] == 14 or K[i] == 15: return "street_bird"
	return "street"
static func _build(raw: PackedByteArray, a: Dictionary, l: String, split := false, shop := false) -> ArrayMesh:
	var m := ArrayMesh.new()
	for sf in ["a", "g", "p"]:
		var p: String = sf + l
		if not a.has(p + "V"): continue
		var g := func(k: String) -> PackedByteArray: return raw.slice(int(a[p + k][0]), int(a[p + k][0]) + int(a[p + k][1]))
		var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = g.call("V").to_vector3_array(); r[Mesh.ARRAY_NORMAL] = g.call("N").to_vector3_array(); r[Mesh.ARRAY_TEX_UV] = g.call("U").to_vector2_array(); r[Mesh.ARRAY_CUSTOM0] = g.call("C"); r[Mesh.ARRAY_CUSTOM1] = g.call("K"); r[Mesh.ARRAY_INDEX] = g.call("I").to_int32_array()
		var sets := [[r[Mesh.ARRAY_INDEX], ("street_shop" if shop else cut(r[Mesh.ARRAY_CUSTOM1])) if sf == "a" else ("glass" if sf == "g" else "street")]]
		if split and sets[0][1] == "street_leaf": # a shop front with a few hanging baskets: only the baskets need the slower leaf drawing
			var K: PackedByteArray = r[Mesh.ARRAY_CUSTOM1]; var solid := PackedInt32Array(); var leafy := PackedInt32Array(); var I: PackedInt32Array = r[Mesh.ARRAY_INDEX]
			for i in range(0, I.size(), 3): (leafy if K[I[i] * 4] == 7 else solid).append_array([I[i], I[i + 1], I[i + 2]])
			sets = [[solid, "street"], [leafy, "street_leaf"]]
		for q in sets:
			if q[0].is_empty(): continue
			r[Mesh.ARRAY_INDEX] = q[0]; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r, [], {}, (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)); m.surface_set_material(m.get_surface_count() - 1, Mats.named(q[1]))
	return m

## The plain numbers of a piece, for joining many into one mesh: [corners, normals, uv, colour, kind, order, has leaves]
static var _r := {}
static func raw(file: String, nm: String) -> Array:
	var key := file + nm
	if not _r.has(key): var a := mesh(file, nm).surface_get_arrays(0); _r[key] = [a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_NORMAL], a[Mesh.ARRAY_TEX_UV], a[Mesh.ARRAY_CUSTOM0], a[Mesh.ARRAY_CUSTOM1], a[Mesh.ARRAY_INDEX], cut(a[Mesh.ARRAY_CUSTOM1]) == "street_leaf"]
	return _r[key]
