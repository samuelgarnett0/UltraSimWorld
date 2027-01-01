class_name People
extends RefCounted
## Loads the character parts built by tools/art and assembles them into meshes for any look.

const TOPS := ["tee", "hoodie", "track", "shirt", "bomber", "tank", "jumper", "coat", "polo", "blazer", "football", "tabard", "crop", "puffer", "denim", "biker", "overshirt", "trench", "raincoat", "gilet", "cardigan", "blouse", "hivis", "fleece", "parka", "rollneck", "police", "ziphood", "openshirt"]
const LEGS := ["jeans", "joggers", "cargo", "shorts", "suit", "mini", "long", "ripped", "leggings", "straight", "chinos", "wide", "pleat", "pencil", "midi"]
const TUCKED := ["shirt", "crop", "blouse", "police"]
const SHOES := ["trainers", "hightops", "boots", "smart", "sliders"]
static var man := {}
static var _where := {} ## part name -> [file, offset, entry]. Later files replace anything of the same name in earlier ones
static var _parts := {}
static var _skins := {}
static var _cloth: TextureLayered

static func _open() -> void:
	if not man.is_empty(): return
	for nm in ["people", "wear", "hair", "lite"]:
		var path := "res://assets/people/%s.bin" % nm; var f := FileAccess.open(path, FileAccess.READ); var n := f.get_32(); var d: Dictionary = JSON.parse_string(f.get_buffer(n).get_string_from_utf8())
		if man.is_empty(): man = d
		elif d.has("hem"): man.hem.merge(d.hem, true)
		for k in d.parts: _where[k] = [path, 4 + n, d.parts[k]]
		man.erase("parts")

static var _mx := Mutex.new() ## close-ups are put together on worker threads
static func part(nm: String) -> Dictionary: _mx.lock(); var o := _part(nm); _mx.unlock(); return o
static func _part(nm: String) -> Dictionary:
	if _parts.has(nm): return _parts[nm]
	_open()
	if not _where.has(nm): return {}
	var at: Array = _where[nm]; var e: Dictionary = at[2]
	var f := FileAccess.open(at[0], FileAccess.READ)
	f.seek(int(at[1]) + int(e.o))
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
			_: o[k] = b.to_vector3_array() if k[0] != "O" else b.to_int32_array()
	_hang(nm.left(-1), o); _parts[nm] = o
	return o

const LONG := ["mini", "long", "pleat", "midi"]; const HOODED := ["hoodie", "parka", "raincoat", "ziphood"]
## How loosely each bit of a garment hangs: its distance below where it stops being held, in metres. A hood down the back is the other way round, below zero.
static func _hang(nm: String, o: Dictionary) -> void:
	var g := nm.get_slice("_", 0); var legs := g in LONG
	if not man.hem.has(nm) or not (legs or g in TOPS) or not o.has("B") or g in TUCKED: return
	var hem := float(man.hem[nm]); var top := .93 if legs else maxf(1.02, hem + .14); var L := top - hem; if L < .05: return
	var V: PackedVector3Array = o.V; var B: PackedInt32Array = o.B; var W: PackedFloat32Array = o.W; var k := B.size() / V.size(); var S := PackedFloat32Array(); S.resize(V.size()); var hood := g in HOODED
	for i in V.size():
		var arm := 0.0
		for j in k: if B[i * k + j] >= 5 and B[i * k + j] <= 10 or B[i * k + j] >= 17: arm += W[i * k + j]
		if arm > .25: continue
		var q := V[i]
		if hood and q.y > 1.34 and q.z > .07: S[i] = -smoothstep(.07, .15, q.z); continue
		var f := clampf((top - q.y) / L, 0.0, 1.0); S[i] = f * f * (3.0 - 2.0 * f) * minf(L, .5) * (1.0 - arm * 4.0)
	o.S = S

static func rest(sex: int) -> Array:
	_open(); return man["rest_m" if sex == 0 else "rest_f"]

## Nobody shares a figure either. x shoulders and chest, y waist, z hips, w arms and legs: how much wider than the pattern they were cut from.
static func figure(l: Dictionary) -> Vector4:
	var r := RandomNumberGenerator.new(); r.seed = hash([l.voice, l.hair, l.skin, snappedf(l.height, .01), snappedf(l.weight, .01)]); var w: float = l.weight - .35; var m: float = l.muscle - .35; var old := .05 if l.get("old", false) else 0.0; var j := func(a: float) -> float: return r.randf_range(-a, a)
	if l.sex == 0: return Vector4(.985 + m * .14 + w * .05 - old * .7 + j.call(.025), .945 + w * .24 + old + j.call(.035), .955 + w * .15 + j.call(.025), .955 + m * .13 + w * .13 + j.call(.035))
	return Vector4(.945 + m * .06 + w * .06 + j.call(.02), .915 + w * .27 + old + j.call(.035), .985 + w * .17 + j.call(.035), .925 + w * .15 + m * .05 + j.call(.03))
const GIRTH := {0: 2, 1: 1, 2: 0, 5: 3, 6: 3, 8: 3, 9: 3, 11: 3, 12: 3, 14: 3, 15: 3} # bone -> which of the four
static func skin(sex: int, f := Vector4.ONE) -> Skin:
	f = f.snappedf(.01); var key := [sex, f]
	if not _skins.has(key):
		_open()
		var s := Skin.new(); var i := 0
		for m in man["bind_m" if sex == 0 else "bind_f"]:
			var t := Transform3D(Basis(Vector3(m[0], m[1], m[2]), Vector3(m[3], m[4], m[5]), Vector3(m[6], m[7], m[8])), Vector3(m[9], m[10], m[11])).affine_inverse(); var g: float = f[GIRTH[i]] if GIRTH.has(i) else 1.0
			if i == 11 or i == 14: g = lerpf(g, f.z, .5) # thighs sit between the hips and the calves
			s.add_bind(i, Transform3D(Basis.from_scale(Vector3(g, 1, lerpf(1.0, g, .75))), Vector3.ZERO) * t); i += 1
		if _skins.size() > 160: _skins.clear()
		_skins[key] = s
	return _skins[key]

static func cloth() -> TextureLayered:
	if not _cloth: _cloth = load("res://assets/people/cloth.png")
	return _cloth

static var _wear: TextureLayered
static func wear_art() -> TextureLayered:
	if not _wear: _wear = load("res://assets/people/wear.png")
	return _wear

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

## The skin that shows. Under a long sleeve there is none, so an elbow can bend without coming through.
static var _bares := {}
static func _bare(l: Dictionary, L: String, n: Dictionary) -> PackedInt32Array:
	var key: String = n.top + n.legs + n.shoes + L; if _bares.has(key): return _bares[key]
	var p := part("skin" + n.s + L); var I := _filter(p.I, [part("h_" + n.top + L).H, part("h_" + n.legs + L).H, part("h_" + n.shoes + L).H]); var g := part(n.top + L); var sh: float = .1556 if l.sex == 0 else .1288; var end := 0.0
	var a := Vector3(sh, 1.408, .004); var d := Vector3(.717, -.697, 0) # people are cut out with their arms held out and down
	var e1 := d.cross(Vector3.BACK).normalized(); var cuff := PackedFloat32Array(); cuff.resize(8) # how far down the arm the sleeve reaches, all the way round
	for v: Vector3 in g.V:
		var q := Vector3(absf(v.x), v.y, v.z) - a; var u := q.dot(d); q -= d * u
		if u < .0 or q.length() > .11: continue
		var s := posmod(roundi(atan2(q.z, q.dot(e1)) / TAU * 8.0), 8); cuff[s] = maxf(cuff[s], u); end = maxf(end, u)
	if end > .10: # it has sleeves: nothing under them, down to just inside the cuff
		var o := PackedInt32Array(); var V: PackedVector3Array = p.V; var long := end > .42; var hem := PackedFloat32Array(); hem.resize(8)
		for s in 8: hem[s] = .462 if long else minf(cuff[s], minf(cuff[(s + 1) % 8], cuff[(s + 7) % 8])) - .042
		for i in range(0, I.size(), 3):
			var c := (V[I[i]] + V[I[i + 1]] + V[I[i + 2]]) / 3.0; c.x = absf(c.x); var k := (c - a).dot(d); var r := c - a - d * k
			if (k > -.05 and k < hem[posmod(roundi(atan2(r.z, r.dot(e1)) / TAU * 8.0), 8)] and r.length() < (.085 if long else .108)) or (c.x > .072 and c.y > 1.25 and c.y < 1.478 and (long or k < .10)): continue
			o.append_array([I[i], I[i + 1], I[i + 2]])
		if not long: # the skin just inside a short cuff was thrown away with the rest of what the top covers: put it back
			var H: PackedByteArray = part("h_" + n.top + L).H; var J: PackedInt32Array = p.I
			for i in range(0, J.size(), 3):
				if not H[i / 3]: continue
				var c := (V[J[i]] + V[J[i + 1]] + V[J[i + 2]]) / 3.0; c.x = absf(c.x); var k := (c - a).dot(d); var r := c - a - d * k
				if k > .08 and r.length() < .085 and k >= hem[posmod(roundi(atan2(r.z, r.dot(e1)) / TAU * 8.0), 8)]: o.append_array([J[i], J[i + 1], J[i + 2]])
		I = o
	if _bares.size() > 300: _bares.clear()
	_bares[key] = I; return I

static func _under(p: Dictionary, V0: PackedVector3Array, y: float) -> PackedVector3Array: # trousers and skirts draw in wherever a top hangs over them
	var V := V0.duplicate()
	for i in V.size():
		var v := V[i]
		if v.y > y: var k := 1.0 - .16 * smoothstep(y, y + .05, v.y); V[i] = Vector3(v.x * k, v.y, v.z * k)
	return V

static func _boot(V0: PackedVector3Array, y: float) -> PackedVector3Array: # the shaft of a boot goes up inside the trouser leg
	var V := V0.duplicate()
	for i in V.size(): var v := V[i]; if v.y > y: var k := .30 * smoothstep(y, y + .018, v.y); var c := Vector3(signf(v.x) * .088, v.y, .016); V[i] = v.lerp(c, k)
	return V

static func names(l: Dictionary) -> Dictionary:
	var s := "_m" if l.sex == 0 else "_f"
	return {top = TOPS[l.top] + s, legs = LEGS[l.legs] + s, shoes = SHOES[l.shoes] + s, s = s}

## The thinner drawing orders of a part (tools/art/lite.py), by how many metres they stray. Godot picks one by how big a dot of the picture is at that distance.
const STEPS := [[.0016, .0045], [.009, .024]]
static func far(nm: String, seen: PackedInt32Array, n: int) -> Dictionary: # seen: for skin, the triangles not under clothes
	var q := part(nm + "~"); var o := {}; var u := PackedByteArray()
	if not seen.is_empty() and not q.is_empty(): u.resize(n); for i in seen: u[i] = 1
	for e: float in STEPS[mini(int(nm[-1]), 1)]:
		var I = q.get("O" + String.num(e, 4).rstrip("0"))
		if I == null: continue
		if not u.is_empty():
			var K := PackedInt32Array(); for i in range(0, I.size(), 3): if int(u[I[i]]) + int(u[I[i + 1]]) + int(u[I[i + 2]]) > 1: K.append(I[i]); K.append(I[i + 1]); K.append(I[i + 2])
			I = K
		o[e] = I
	return o

## Returns surfaces: body parts first (drawn with the outfit material), the head last (drawn with the face material).
static func mesh(l: Dictionary, lod: int, one := false) -> ArrayMesh: ## one: a close-up joined into a single surface
	if man.is_empty(): _open()
	var L := str(lod); var n := names(l); var am := ArrayMesh.new(); var parts := []
	var add := func(nm: String, I = null, morph := true) -> void:
		var p := part(nm)
		if p.is_empty(): return
		parts.append([p, _morph(p, l) if morph else p.V, p.I if I == null else I, far(nm, PackedInt32Array() if I == null else I, p.V.size())])
	add.call("skin" + n.s + L, _bare(l, L, n))
	add.call(n.top + L)
	if l.get("bag", "") != "": var bg := Bags.piece(l, parts[-1][1], parts[-1][0]); parts.append([bg, bg.V, bg.I, {}])
	add.call(n.legs + L)
	if not TOPS[l.top] in TUCKED: parts[-1][1] = _under(parts[-1][0], parts[-1][1], float(man.hem[n.top]) - .004)
	add.call(n.shoes + L)
	var hem := float(man.hem[n.legs]); if hem < .13 and LEGS[l.legs] != "leggings": parts[-1][1] = _boot(parts[-1][1], hem + .012)
	if l.hair > 0 and l.hat != 6: add.call("hair%d%s%s" % [l.hair, "h" if l.hat in [1, 2, 3, 4, 7] else "", L]); if l.get("flip", false) and parts[-1][0].size() > 0: parts[-1] = _mirror(parts[-1])
	if l.hat > 0: add.call("hat%d%s%s" % [l.hat, n.s, L])
	if l.glasses > 0: add.call("glasses%d%s%s" % [l.glasses, n.s, L])
	if l.beard > 1: add.call("beard%d%s%s" % [l.beard, n.s, L])
	if lod == 0 and not one:
		for p in parts: _surface(am, p[0], p[1], p[2], p[3])
	else: _merge(am, parts, STEPS[mini(lod, 1)])
	if lod > 0: var h := part("head" + n.s + L); _surface(am, h, _shaped(h, l), h.I, far("head" + n.s + L, PackedInt32Array(), 0))
	return am

static func _mirror(q: Array) -> Array: # the same haircut, parted the other way
	var p: Dictionary = q[0].duplicate(); var V: PackedVector3Array = q[1].duplicate(); var N: PackedVector3Array = p.N.duplicate(); var X := Vector3(-1, 1, 1); for i in V.size(): V[i] *= X; N[i] *= X
	p.N = N; var turn := func(J: PackedInt32Array) -> PackedInt32Array:
		var o := J.duplicate(); for i in range(0, o.size() - 2, 3): var t := o[i + 1]; o[i + 1] = o[i + 2]; o[i + 2] = t
		return o
	var lods := {}; for e in q[3]: lods[e] = turn.call(q[3][e])
	return [p, V, turn.call(q[2]), lods]

## Nobody shares a face: the look's own dials plus a few drawn from everything else about them.
static func features(l: Dictionary) -> Dictionary:
	var r := RandomNumberGenerator.new(); r.seed = hash([l.skin, l.hair, l.hair_col, l.eye_col, l.voice, snappedf(l.height, .01), snappedf(l.mouth, .01)]); var e: Array = [[.45, 0.0], [-.35, .45], [-.30, -.35], [.05, .75], [.55, -.45], [-.50, .10]][l.eyes]
	return {jaw = clampf((l.jaw - .45) * 1.6, -.8, .9), long = r.randf_range(-.75, .75), nose = r.randf_range(-.7, .9), eye = e[0] + r.randf_range(-.12, .12), tilt = e[1], full = clampf((l.weight - .35) * 1.3 + r.randf_range(-.25, .25), -.6, 1.0)}
static func _shaped(h: Dictionary, l: Dictionary) -> PackedVector3Array:
	var V: PackedVector3Array = h.V.duplicate(); var f: Dictionary = l.get("features", {}); if f.is_empty(): f = features(l)
	for j in man.shape.size():
		var k: float = f.get(man.shape[j], 0.0); if absf(k) < .02: continue
		var D: PackedVector3Array = h["C%d" % j]; for i in V.size(): V[i] += D[i] * k
	return V
static var _heads := {}
static func head(l: Dictionary) -> ArrayMesh: ## the close-up head, with every expression as a blend shape
	var key := hash([l.sex, features(l)]); _mx.lock(); var got: ArrayMesh = _heads.get(key); _mx.unlock(); if got: return got
	var h := part("head_m0" if l.sex == 0 else "head_f0"); var am := ArrayMesh.new(); for m in man.feel: am.add_blend_shape(m)
	am.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_RELATIVE; var a := []; a.resize(Mesh.ARRAY_MAX); var z := PackedVector3Array(); z.resize(h.V.size()); var bs := []
	a[Mesh.ARRAY_VERTEX] = _shaped(h, l); a[Mesh.ARRAY_NORMAL] = h.N; a[Mesh.ARRAY_TEX_UV] = h.UV; a[Mesh.ARRAY_TEX_UV2] = h.UV2; a[Mesh.ARRAY_BONES] = h.B; a[Mesh.ARRAY_WEIGHTS] = h.W; a[Mesh.ARRAY_INDEX] = h.I
	for j in man.feel.size(): var b := []; b.resize(Mesh.ARRAY_MAX); b[Mesh.ARRAY_VERTEX] = h["M%d" % j]; b[Mesh.ARRAY_NORMAL] = z; bs.append(b.slice(0, 3))
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, bs, far("head_m0" if l.sex == 0 else "head_f0", PackedInt32Array(), 0)); _mx.lock(); if _heads.size() > 12: _heads.clear()
	_heads[key] = am; _mx.unlock(); return am

static func _surface(am: ArrayMesh, p: Dictionary, V: PackedVector3Array, I: PackedInt32Array, lods := {}) -> void:
	if I.is_empty(): I = PackedInt32Array([0, 0, 0]); lods = {}
	for e in lods.keys(): if lods[e].is_empty(): lods[e] = I.slice(0, 3)
	for e in lods.keys(): if lods[e].size() >= I.size(): lods.erase(e) # no thinner than the real thing
	var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = p.N; a[Mesh.ARRAY_TEX_UV] = p.UV; a[Mesh.ARRAY_TEX_UV2] = p.UV2; a[Mesh.ARRAY_BONES] = p.B; a[Mesh.ARRAY_WEIGHTS] = p.W; a[Mesh.ARRAY_INDEX] = I
	if p.has("C"): a[Mesh.ARRAY_COLOR] = p.C
	if p.has("S"): a[Mesh.ARRAY_CUSTOM0] = p.S
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods, Mesh.ARRAY_CUSTOM_R_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT if p.has("S") else 0)

static func _merge(am: ArrayMesh, parts: Array, steps: Array) -> void:
	var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var U2 := PackedVector2Array(); var C := PackedColorArray(); var B := PackedInt32Array(); var W := PackedFloat32Array(); var I := PackedInt32Array(); var S := PackedFloat32Array(); var hung := false
	var lods := {}; for e in steps: lods[e] = PackedInt32Array()
	for q in parts:
		var o := V.size(); var p: Dictionary = q[0]; var J: PackedInt32Array = q[2].duplicate(); var last: PackedInt32Array = q[2]
		for e in steps:
			last = q[3].get(e, last); var F := last.duplicate(); for i in F.size(): F[i] += o
			lods[e].append_array(F)
		for i in J.size(): J[i] += o
		I.append_array(J); V.append_array(q[1]); N.append_array(p.N); U.append_array(p.UV); U2.append_array(p.UV2); C.append_array(p.C); B.append_array(p.B); W.append_array(p.W)
		if p.has("S") and p.S.size() == q[1].size(): S.append_array(p.S); hung = true
		S.resize(V.size())
	var all := {N = N, UV = U, UV2 = U2, C = C, B = B, W = W}; if hung: all.S = S
	_surface(am, all, V, I, lods)

const OPEN := ["strappy", "flipflop", "barefoot"] # shoes that show the foot: leg and foot are one skin
const SHORT := {shorts = .765, mini = .715, pleat = .705} # where hers end
## Legs, what is on them and what is on the feet, for the woman in the lead. Either may be empty: then his trousers or trainers are still there.
static func lower(legs: String, shoes: String, sex := 1, empty := false) -> ArrayMesh: ## empty: nobody is in them
	if man.is_empty(): _open()
	var am := ArrayMesh.new(); var parts := []; var bare := []; var sf := "_f0" if sex == 1 else "_m0"
	if legs == "shorts" and sex == 0: # his own legs, from inside the hem down into the shoe
		var p := part("skin_m0"); var o := PackedInt32Array()
		for i in range(0, p.I.size(), 3):
			var hi := maxf(p.V[p.I[i]].y, maxf(p.V[p.I[i + 1]].y, p.V[p.I[i + 2]].y))
			if hi < .60 and hi > .075: o.append_array([p.I[i], p.I[i + 1], p.I[i + 2]])
		bare.append([p, p.V, o, {}])
	if legs != "" and sex == 0: var g := part(legs + sf); parts.append([g, _under(g, g.V, .94), g.I, far(legs + sf, PackedInt32Array(), 0)])
	if legs != "" and sex == 1:
		var p := part("feet_%s_f0" % shoes if shoes in OPEN else "barelegs_f0"); var lo: float = INF; var g0 := part(legs + "_f0"); for v: Vector3 in g0.V: lo = minf(lo, v.y)
		var was := lo; lo = SHORT.get(legs, lo)
		var o := PackedInt32Array(); var u := PackedInt32Array(); var foot := .125 if shoes in ["boots", "heelboots", "hightops"] else (-1.0 if shoes in OPEN else 0.0); var cut := lo + .03; var under := p.V.duplicate() as PackedVector3Array
		for i in under.size(): var v := under[i]; under[i] = Vector3(v.x, maxf(v.y, cut), v.z) + (p.N[i] as Vector3) * .003
		for i in range(0, p.I.size(), 3):
			var y3 := [p.I[i], p.I[i + 1], p.I[i + 2]]; var ys := y3.map(func(q): return (p.V[q] as Vector3).y); var bot: float = ys.min()
			if bot >= foot and bot < lo + (.012 if legs == "shorts" else .04): o.append_array(y3)
			if ys.max() > cut and legs in ["mini", "pleat", "pencil", "midi", "long"]: u.append_array(y3)
		bare.append([p, p.V, o, {}])
		if not u.is_empty(): var q := p.duplicate(); var C: PackedColorArray = p.C.duplicate(); C.fill(Color(3 / 255.0, 3 / 255.0, 1, 3 / 255.0)); q.C = C; var U2: PackedVector2Array = p.UV2.duplicate(); U2.fill(Vector2(24, 0)); q.UV2 = U2; parts.append([q, under, u, {}]) # plain black shorts under any skirt
		var g := part(legs + "_f0"); var GV: PackedVector3Array = g.V
		if SHORT.has(legs): # taken up well above the knee
			var k := (.90 - lo) / (.90 - was); GV = GV.duplicate()
			for i in GV.size(): var v := GV[i]; if v.y < .90: GV[i].y = .90 - (.90 - v.y) * k
		if legs in ["mini", "pleat"]: # hung on the four skirt bones, below the waist
			var W: PackedFloat32Array = g.W.duplicate(); var B: PackedInt32Array = g.B.duplicate(); var n0: int = man["bind_f"].size()
			for i in GV.size():
				var v := GV[i]; if v.y > .955: continue
				var w := smoothstep(.955, .87, v.y); var x := smoothstep(-.045, .045, v.x); var z := smoothstep(.05, -.05, v.z); var c := [[n0, x * z * w], [n0 + 1, (1.0 - x) * z * w], [n0 + 2, x * (1.0 - z) * w], [n0 + 3, (1.0 - x) * (1.0 - z) * w], [0, 1.0 - w]]
				c.sort_custom(func(a, b): return a[1] > b[1]); var t := 0.0; for j in 4: t += c[j][1]
				for j in 4: B[i * 4 + j] = c[j][0]; W[i * 4 + j] = c[j][1] / t
			g = g.duplicate(); g.B = B; g.W = W
		parts.append([g, _under(g, GV, .972 if legs in ["shorts", "leggings", "wide"] else .94), g.I, far(legs + "_f0", PackedInt32Array(), 0)])
	if shoes != "":
		var s := part(shoes + sf) if sex == 1 or not shoes in OPEN else _socks(); var I: PackedInt32Array = s.I
		if legs != "" and shoes in OPEN and sex == 1: # the foot itself came with the leg
			var J := PackedInt32Array(); var K := PackedInt32Array() # nails lie on the skin, and take its softer pen
			for i in range(0, I.size(), 3):
				var x: float = (s.UV2[I[i]] as Vector2).x; if absf(x - 90.0) < .5: continue
				(K if absf(x - 95.0) < .5 else J).append_array(PackedInt32Array([I[i], I[i + 1], I[i + 2]]))
			I = J; bare.append([s, s.V, K, {}])
		parts.append([s, _boot(s.V, .10) if legs == "" and shoes in ["boots", "heelboots"] else s.V, I, {}])
	_merge(am, parts, STEPS[0])
	if not bare.is_empty(): _merge(am, bare, STEPS[0])
	return am

static var _sock := {}
static func _socks() -> Dictionary: ## feet with no shoes on for a man: hers, a size or three up, and no toenails
	if not _sock.is_empty(): return _sock
	var s := part("feet_barefoot_f0").duplicate(); var V: PackedVector3Array = s.V.duplicate(); var J := PackedInt32Array(); var I: PackedInt32Array = s.I
	for i in range(0, I.size(), 3): if maxf(V[I[i]].y, maxf(V[I[i + 1]].y, V[I[i + 2]].y)) < .30: J.append_array(PackedInt32Array([I[i], I[i + 1], I[i + 2]]))
	for i in V.size(): var sx := signf(V[i].x); V[i] = Vector3(sx * .090 + (V[i].x - sx * .083) * 1.12, V[i].y * 1.06, (V[i].z - .010) * 1.10 + .012)
	s.V = V; s.I = J; _sock = s; return s

## A top from the townspeople's rail for the lead, with the bare arms that go in it. His own jacket and T-shirt are then not drawn.
static func upper(top: int, sex: int) -> ArrayMesh:
	if man.is_empty(): _open()
	var am := ArrayMesh.new(); var l := Look.default(); l.sex = sex; l.top = top; var n := names(l); var g := part(n.top + "0"); var p := part("skin" + n.s + "0"); var I := _bare(l, "0", n); var K := PackedInt32Array(); var B: PackedInt32Array = p.B; var W: PackedFloat32Array = p.W
	var arm := func(i: int) -> bool: # between the shoulder and the wrist: the neck and the hands are the lead's own
		var t := 0.0; for j in 4: if B[i * 4 + j] in [5, 6, 8, 9]: t += W[i * 4 + j]
		return t > .45
	for i in range(0, I.size(), 3): if arm.call(I[i]) and arm.call(I[i + 1]) and arm.call(I[i + 2]): K.append_array([I[i], I[i + 1], I[i + 2]])
	var GV: PackedVector3Array = (g.V as PackedVector3Array).duplicate() # hangs clear of whatever the lead has on below
	var sum := {} # both sides of a seam go the same way, or it opens
	for i in GV.size(): var c := Vector3i((GV[i] * 4000.0).round()); sum[c] = sum.get(c, Vector3.ZERO) + (g.N[i] as Vector3)
	var GN: PackedVector3Array = (g.N as PackedVector3Array).duplicate() # and is lit as one, or the pen draws dots down it
	for i in GV.size(): var s: Vector3 = sum[Vector3i((GV[i] * 4000.0).round())]; if s.length_squared() > .01 and s.normalized().dot(GN[i]) > .4: GN[i] = s.normalized()
	var GB: PackedInt32Array = (g.B as PackedInt32Array).duplicate(); var GW: PackedFloat32Array = (g.W as PackedFloat32Array).duplicate(); var one := {}
	for i in GV.size(): # and hangs off the same bones
		var c := Vector3i((GV[i] * 4000.0).round()); if not one.has(c): one[c] = i; continue
		var a: int = one[c]; for j in 4: GB[i * 4 + j] = GB[a * 4 + j]; GW[i * 4 + j] = GW[a * 4 + j]
	g = g.duplicate(); g.N = GN; g.B = GB; g.W = GW
	for i in GV.size():
		var v := GV[i]; if v.y > 1.10 or absf(v.x) > .26: continue
		var q: Vector3 = sum[Vector3i((v * 4000.0).round())]; q.y = 0.0; GV[i] = v + q.normalized() * smoothstep(1.10, .97, v.y) * ((.030 if v.z > 0.0 else .012) if sex == 0 else (.028 if v.z > 0.0 else .011))
	_merge(am, [[g, GV, g.I, {}]], []) # the simpler versions come apart down the back
	if not K.is_empty(): var fitted := _wrist(p.V, K, sex); _merge(am, [[p, fitted[0], fitted[1], {}]], STEPS[0])
	return am
## The end of each bare arm drawn in to meet the lead's own wrist just inside the skin, and cut off past it. Measured along the forearm, in its own space, since the two were built on slightly different bones.
static func _wrist(V0: PackedVector3Array, K: PackedInt32Array, sex: int) -> Array:
	var V := V0.duplicate(); var mine := skin(sex, Vector4(1, .96, 1.02, .98) if sex == 1 else Vector4.ONE); var H: Dictionary = Hero.data(sex); var hv: PackedVector3Array = H.face.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]; var gone := PackedByteArray(); gone.resize(V.size())
	for b: int in [6, 9]:
		var A := mine.get_bind_pose(b); var Hb: Transform3D = (H.skin as Skin).get_bind_pose(b); var s := signf(A.affine_inverse().origin.x)
		var W: Vector3 = A * mine.get_bind_pose(b + 1).affine_inverse().origin; var ax := W.normalized() # elbow to wrist
		var ring := []; var k0 := 1e9
		for v in hv: if v.x * s > .2 and v.y < 1.25: var q := Hb * v; var k := q.dot(ax); ring.append([k, q]); k0 = minf(k0, k)
		var at := func(L: Array, lo: float, hi: float) -> Array:
			var c := Vector3.ZERO; var m := 0; var r := 0.0
			for e in L: if e[0] >= lo and e[0] < hi: c += e[1] - ax * e[0]; m += 1
			c /= maxf(m, 1)
			for e in L: if e[0] >= lo and e[0] < hi: r += (e[1] - ax * e[0] - c).length()
			return [c, r / maxf(m, 1), m]
		var arm := []; var seen := {}
		for i in K: var v := V0[i]; if v.x * s > 0.0 and not seen.has(i): seen[i] = 1; var q := A * v; arm.append([q.dot(ax), q])
		var to: Array = at.call(ring, k0, k0 + .022); var fr: Array = at.call(arm, k0 - .012, k0 + .026)
		if to[2] < 6 or fr[2] < 6: continue
		var g: float = clampf(to[1] / fr[1] * .955, .6, 1.3); var back := A.affine_inverse()
		for i in seen:
			var q: Vector3 = A * V0[i]; var k := q.dot(ax); if k > k0 + .020: gone[i] = 1
			var t := smoothstep(k0 - .11, k0 - .004, k); if t <= 0.0: continue
			var o: Vector3 = q - ax * k - fr[0]; V[i] = back * (ax * k + (fr[0] as Vector3).lerp(to[0], t) + o * lerpf(1.0, g, t))
	var I := PackedInt32Array()
	for i in range(0, K.size(), 3): if not (gone[K[i]] and gone[K[i + 1]] and gone[K[i + 2]]): I.append_array([K[i], K[i + 1], K[i + 2]])
	return [V, I]

static var _skinpen: Shader
static func bare_shader() -> Shader: # as everyone is drawn, but marked as skin so ink_skin draws its outline
	if _skinpen == null: _skinpen = Shader.new(); _skinpen.code = Mats.shader("person").code.replace("render_mode cull_disabled, specular_disabled;", "render_mode cull_disabled, specular_disabled;\nstencil_mode write, compare_always, 1;")
	return _skinpen

## What throws the shadow: the same outline in a few hundred triangles. Nobody ever sees the thing itself.
static var _shade: StandardMaterial3D
static func shade_mesh(V: PackedVector3Array, B: PackedInt32Array, W: PackedFloat32Array, I: PackedInt32Array) -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_BONES] = B; a[Mesh.ARRAY_WEIGHTS] = W; a[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	if _shade == null: _shade = StandardMaterial3D.new(); _shade.cull_mode = BaseMaterial3D.CULL_DISABLED; _shade.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.surface_set_material(0, _shade); return m
static func caster(l: Dictionary) -> ArrayMesh:
	if man.is_empty(): _open()
	var n := names(l); var V := PackedVector3Array(); var B := PackedInt32Array(); var W := PackedFloat32Array(); var I := PackedInt32Array(); var want := ["skin" + n.s, "head" + n.s, n.top, n.legs, n.shoes]
	if l.hair > 0 and l.hat != 6: want.append("hair%d%s" % [l.hair, "h" if l.hat in [1, 2, 3, 4, 7] else ""])
	if l.hat > 0: want.append("hat%d%s" % [l.hat, n.s])
	for nm: String in want:
		var p := part(nm + "2"); if p.is_empty(): continue
		var o := V.size(); var J: PackedInt32Array = p.I.duplicate(); for i in J.size(): J[i] += o
		I.append_array(J); V.append_array(_morph(p, l)); B.append_array(p.B); W.append_array(p.W)
	return shade_mesh(V, B, W, I)

static func palette(l: Dictionary) -> PackedColorArray:
	var shoe := Color(Look.cloth(l.shoes_col)); var acc := Color(Look.cloth(l.top_col))
	if absf(shoe.get_luminance() - acc.get_luminance()) < .12: acc = Color("f4f1ea") if shoe.get_luminance() < .4 else Color("1a1c2c")
	var second := Color(Look.cloth(l.top_col2))
	if TOPS[l.top] in ["blazer", "shirt"] and second.get_luminance() > .5: second = [Color("7a2436"), Color("24406e"), Color("2f5a45"), Color("5b3f78"), Color("a8742a")][absi(hash([l.top_col2, l.legs_col])) % 5] # a tie shows up against a white shirt
	return PackedColorArray([Color(Look.cloth(l.top_col)), second, Color("f1ece0"), Color("20202e"), Color("a9afbd"), Color(Look.cloth(l.legs_col)), shoe, acc,
		Color(Look.cloth(l.hat_col)) if l.hat != 7 else Color("20243a"), Look.skin_of(l), Look.hair_of(l), Color("cfe6f2")])
