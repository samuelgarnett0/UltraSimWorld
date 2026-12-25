class_name People
extends RefCounted
## Loads the character parts built by tools/art and assembles them into meshes for any look.

const TOPS := ["tee", "hoodie", "track", "shirt", "bomber", "tank", "jumper", "coat", "polo", "blazer", "football", "tabard", "crop", "puffer"]
const LEGS := ["jeans", "joggers", "cargo", "shorts", "suit", "mini", "long", "ripped", "leggings"]
const SHOES := ["trainers", "hightops", "boots", "smart", "sliders"]
static var man := {}
static var _base := 0
static var _parts := {}
static var _skins := {}
static var _cloth: TextureLayered

static func _open() -> void:
	if not man.is_empty(): return
	var f := FileAccess.open("res://assets/people/people.bin", FileAccess.READ)
	var n := f.get_32()
	man = JSON.parse_string(f.get_buffer(n).get_string_from_utf8())
	_base = 4 + n

static func part(nm: String) -> Dictionary:
	if _parts.has(nm): return _parts[nm]
	_open()
	if not man.parts.has(nm): return {}
	var e: Dictionary = man.parts[nm]
	var f := FileAccess.open("res://assets/people/people.bin", FileAccess.READ)
	f.seek(_base + int(e.o))
	var raw := f.get_buffer(int(e.z)).decompress(int(e.n), FileAccess.COMPRESSION_DEFLATE)
	var o := {}
	for k in e.a:
		var b := raw.slice(int(e.a[k][0]), int(e.a[k][0]) + int(e.a[k][1]))
		match k:
			"UV", "UV2": o[k] = b.to_vector2_array()
			"C": o[k] = b.to_color_array()
			"B", "I": o[k] = b.to_int32_array()
			"W": o[k] = b.to_float32_array()
			"H": o[k] = b
			_: o[k] = b.to_vector3_array()
	_parts[nm] = o
	return o

static func rest(sex: int) -> Array:
	_open(); return man["rest_m" if sex == 0 else "rest_f"]

static func skin(sex: int) -> Skin:
	if not _skins.has(sex):
		_open()
		var s := Skin.new(); var i := 0
		for m in man["bind_m" if sex == 0 else "bind_f"]:
			s.add_bind(i, Transform3D(Basis(Vector3(m[0], m[1], m[2]), Vector3(m[3], m[4], m[5]), Vector3(m[6], m[7], m[8])), Vector3(m[9], m[10], m[11])).affine_inverse()); i += 1
		_skins[sex] = s
	return _skins[sex]

static func cloth() -> TextureLayered:
	if not _cloth: _cloth = load("res://assets/people/cloth.png")
	return _cloth

static func _morph(p: Dictionary, look: Dictionary) -> PackedVector3Array:
	var w: float = look.weight; var m: float = look.muscle
	var a := maxf(0, .35 - w) / .35 * .7; var b := maxf(0, w - .35) / .65 * .62
	var c := maxf(0, .35 - m) / .35 * .6; var d := maxf(0, m - .35) / .65 * .85
	var V: PackedVector3Array = p.V
	if not p.has("D0") or absf(w - .35) + absf(m - .35) < .02: return V
	var o := V.duplicate()
	var D0: PackedVector3Array = p.D0 if a > b else p.D1; var k0 := maxf(a, b)
	var D1: PackedVector3Array = p.D2 if c > d else p.D3; var k1 := maxf(c, d)
	for i in o.size(): o[i] += D0[i] * k0 + D1[i] * k1
	return o

static func _filter(I: PackedInt32Array, masks: Array) -> PackedInt32Array:
	var o := PackedInt32Array(); o.resize(I.size()); var n := 0
	var t := 0
	for i in range(0, I.size(), 3):
		var hide := false
		for m: PackedByteArray in masks:
			if m[t]: hide = true; break
		if not hide: o[n] = I[i]; o[n + 1] = I[i + 1]; o[n + 2] = I[i + 2]; n += 3
		t += 1
	o.resize(n); return o

static func _under(p: Dictionary, V0: PackedVector3Array, y: float) -> PackedVector3Array: # trousers and skirts draw in wherever a top hangs over them
	var V := V0.duplicate()
	for i in V.size():
		var v := V[i]
		if v.y > y: var k := 1.0 - .16 * smoothstep(y, y + .05, v.y); V[i] = Vector3(v.x * k, v.y, v.z * k)
	return V

static func names(l: Dictionary) -> Dictionary:
	var s := "_m" if l.sex == 0 else "_f"
	return {top = TOPS[l.top] + s, legs = LEGS[l.legs] + s, shoes = SHOES[l.shoes] + s, s = s}

## Returns surfaces: body parts first (drawn with the outfit material), the head last (drawn with the face material).
static func mesh(l: Dictionary, lod: int) -> ArrayMesh:
	var L := str(lod); var n := names(l); var am := ArrayMesh.new(); var parts := []
	var add := func(nm: String, I = null, morph := true) -> void:
		var p := part(nm)
		if p.is_empty(): return
		parts.append([p, _morph(p, l) if morph else p.V, p.I if I == null else I])
	add.call("skin" + n.s + L, _filter(part("skin" + n.s + L).I, [part("h_" + n.top + L).H, part("h_" + n.legs + L).H, part("h_" + n.shoes + L).H]))
	add.call(n.top + L)
	add.call(n.legs + L)
	if not l.top in [3, 12]: parts[-1][1] = _under(parts[-1][0], parts[-1][1], float(man.hem[n.top]) - .004)
	add.call(n.shoes + L)
	if l.hair > 0 and l.hat != 6: add.call("hair%d%s%s" % [l.hair, "h" if l.hat in [1, 2, 3, 4, 7] else "", L])
	if l.hat > 0: add.call("hat%d%s%s" % [l.hat, n.s, L])
	if l.glasses > 0: add.call("glasses%d%s%s" % [l.glasses, n.s, L])
	if l.beard > 1: add.call("beard%d%s%s" % [l.beard, n.s, L])
	if lod == 0:
		for p in parts: _surface(am, p[0], p[1], p[2])
	else: _merge(am, parts)
	var h := part("head" + n.s + L); var V: PackedVector3Array = h.V.duplicate(); var J: PackedVector3Array = h.J; var k: float = (l.jaw - .45) * 1.1
	for i in V.size(): V[i] += J[i] * k
	_surface(am, h, V, h.I)
	return am

static func _surface(am: ArrayMesh, p: Dictionary, V: PackedVector3Array, I: PackedInt32Array) -> void:
	if I.is_empty(): I = PackedInt32Array([0, 0, 0])
	var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = p.N; a[Mesh.ARRAY_TEX_UV] = p.UV; a[Mesh.ARRAY_TEX_UV2] = p.UV2; a[Mesh.ARRAY_BONES] = p.B; a[Mesh.ARRAY_WEIGHTS] = p.W; a[Mesh.ARRAY_INDEX] = I
	if p.has("C"): a[Mesh.ARRAY_COLOR] = p.C
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)

static func _merge(am: ArrayMesh, parts: Array) -> void:
	var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var U2 := PackedVector2Array(); var C := PackedColorArray(); var B := PackedInt32Array(); var W := PackedFloat32Array(); var I := PackedInt32Array()
	for q in parts:
		var o := V.size(); var p: Dictionary = q[0]; var J: PackedInt32Array = q[2].duplicate()
		for i in J.size(): J[i] += o
		I.append_array(J); V.append_array(q[1]); N.append_array(p.N); U.append_array(p.UV); U2.append_array(p.UV2); C.append_array(p.C); B.append_array(p.B); W.append_array(p.W)
	_surface(am, {N = N, UV = U, UV2 = U2, C = C, B = B, W = W}, V, I)

static func palette(l: Dictionary) -> PackedColorArray:
	var shoe := Color(Look.CLOTH[l.shoes_col]); var acc := Color(Look.CLOTH[l.top_col])
	if absf(shoe.get_luminance() - acc.get_luminance()) < .12: acc = Color("f4f1ea") if shoe.get_luminance() < .4 else Color("1a1c2c")
	return PackedColorArray([Color(Look.CLOTH[l.top_col]), Color(Look.CLOTH[l.top_col2]), Color("f1ece0"), Color("20202e"), Color("a9afbd"), Color(Look.CLOTH[l.legs_col]), shoe, acc,
		Color(Look.CLOTH[l.hat_col]) if l.hat != 7 else Color("20243a"), Color(Look.SKINS[l.skin]), Color(Look.HAIRS[l.hair_col]), Color("cfe6f2")])
