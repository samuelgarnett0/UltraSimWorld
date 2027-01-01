class_name Hero
extends Human
## Aethel, the lead. Same bones and clips as everyone else, plus expressions, cloth, hair and bag that move by themselves.

const FEEL := { # expression name -> morph weights
	"rest": {frown = .42, narrow = .32, blink = .08}, "smirk": {frown = .5, narrow = .42, blink = .10, smirk = 1.0}, "smile": {smile = .7, narrow = .1, happy = .12}, "grin": {grin = .75, happy = .35},
	"angry": {frown = 1.0, narrow = .5, grit = .55}, "rage": {frown = 1.1, narrow = .55, wide = .25, grit = .8}, "sad": {worry = .8, sad = .55, blink = .22}, "miserable": {worry = .55, sad = .7, blink = .34, narrow = .15},
	"shock": {lift = .8, worry = .4, wide = .8, O = .35}, "tired": {blink = .42, worry = .25, sad = .25}, "think": {frown = .25, narrow = .25, lift = .25}, "hurt": {frown = .9, blink = .75, grit = .8}, "sleep": {blink = 1.0}}
static var _both := [{}, {}] # what he is made of, and what she is
var D := {}
var mf: MeshInstance3D
var cloth: ShaderMaterial
var hair: ShaderMaterial
var locks: Locks # his haircut, see Look.CUTS
var eyes: ShaderMaterial
var _sh := Vector3.ZERO
var _ix := {}
var _wince := 0.0
var _t := 0.0
var live := true # false for menu portraits, which stand in their own light

## her: the same surfaces with every corner stood where it belongs on a woman (tools/art/hero/girl.py)
static func data(sex := 0) -> Dictionary:
	if not _both[sex].is_empty(): return _both[sex]
	var her := PackedByteArray(); var hp := 0
	if sex == 1: var gf := FileAccess.open("res://assets/hero/girl.bin", FileAccess.READ); var gn := gf.get_32(); var gj: Dictionary = JSON.parse_string(gf.get_buffer(gn).get_string_from_utf8()); her = gf.get_buffer(gf.get_length() - gf.get_position()).decompress(int(gj.raw), FileAccess.COMPRESSION_DEFLATE)
	var f := FileAccess.open("res://assets/hero/hero.bin", FileAccess.READ); var n := f.get_32(); var j: Dictionary = JSON.parse_string(f.get_buffer(n).get_string_from_utf8())
	var raw := f.get_buffer(f.get_length() - f.get_position()).decompress(int(j.raw), FileAccess.COMPRESSION_DEFLATE); var p := 0; var body_m := ArrayMesh.new(); var face_m := ArrayMesh.new()
	var play_b := ArrayMesh.new(); var play_f := ArrayMesh.new(); play_f.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_RELATIVE
	for m in j.morphs: face_m.add_blend_shape(m); play_f.add_blend_shape(m)
	var lf := FileAccess.open("res://assets/hero/%s.bin" % ["lite", "lite_g"][sex], FileAccess.READ); var ln := lf.get_32(); var lj: Dictionary = JSON.parse_string(lf.get_buffer(ln).get_string_from_utf8()); var lr := lf.get_buffer(lf.get_length() - lf.get_position()).decompress(int(lj.raw), FileAccess.COMPRESSION_DEFLATE); var lt := {}
	for k in lj: if k != "raw": lt[k] = lr.slice(int(lj[k][0]), int(lj[k][0]) + int(lj[k][1]))
	var sv: PackedVector3Array = lt.V.to_vector3_array()
	if sex == 1: # what throws her shadow wears his trainers: drawn in, so they never darken a bare foot
		for i in sv.size(): var v := sv[i]; var g := smoothstep(.34, .13, v.y); if g > 0.0 and absf(v.x) < .3: var cx := signf(v.x) * .087; sv[i] = Vector3(lerpf(v.x, cx + (v.x - cx) * .5, g), v.y, lerpf(v.z, .01 + (v.z - .01) * .55, g))
	var cm := People.shade_mesh(sv, lt.B.to_int32_array(), lt.W.to_float32_array(), lt.I.to_int32_array())
	face_m.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_RELATIVE
	for e in j.parts:
		var nv := int(e.nv); var a := []; a.resize(Mesh.ARRAY_MAX); var tk := func(b: int) -> PackedByteArray: var q := raw.slice(p, p + b); p += b; return q
		a[Mesh.ARRAY_VERTEX] = raw.slice(p, p + nv * 12).to_vector3_array(); p += nv * 12; a[Mesh.ARRAY_NORMAL] = raw.slice(p, p + nv * 12).to_vector3_array(); p += nv * 12
		a[Mesh.ARRAY_TEX_UV] = raw.slice(p, p + nv * 8).to_vector2_array(); p += nv * 8; a[Mesh.ARRAY_TEX_UV2] = raw.slice(p, p + nv * 8).to_vector2_array(); p += nv * 8
		a[Mesh.ARRAY_CUSTOM0] = raw.slice(p, p + nv * 16).to_float32_array(); p += nv * 16; a[Mesh.ARRAY_BONES] = raw.slice(p, p + nv * 16).to_int32_array(); p += nv * 16; a[Mesh.ARRAY_WEIGHTS] = raw.slice(p, p + nv * 16).to_float32_array(); p += nv * 16
		a[Mesh.ARRAY_INDEX] = raw.slice(p, p + int(e.ni) * 4).to_int32_array(); p += int(e.ni) * 4
		if sex == 1: a[Mesh.ARRAY_VERTEX] = her.slice(hp, hp + nv * 12).to_vector3_array(); hp += nv * 12; a[Mesh.ARRAY_NORMAL] = Locks._open(her.slice(hp, hp + nv * 6), nv, Image.FORMAT_RGBH, Image.FORMAT_RGBF).to_vector3_array(); hp += nv * 6
		var bs := []
		for i in int(e.nm): var b := []; b.resize(Mesh.ARRAY_MAX); b[Mesh.ARRAY_VERTEX] = raw.slice(p, p + nv * 12).to_vector3_array(); p += nv * 12; var z := PackedVector3Array(); z.resize(nv); b[Mesh.ARRAY_NORMAL] = z; bs.append(b.slice(0, 3))
		var lods := {}; for i in 3: if lt.has("%s%d" % [e.name, i + 1]): lods[([.0010, .009, .022] if e.name != "skin" else [.0035, .010, .024])[i]] = (lt["%s%d" % [e.name, i + 1]] as PackedByteArray).to_int32_array() # thinner orders of the same corners, taken up by themselves as he gets smaller in the picture
		_play(e.name, a, bs, lt, play_f if bs.size() else play_b)
		(face_m if bs.size() else body_m).add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, bs, lods, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var s := Skin.new(); var k := 0
	for m in j.bind: s.add_bind(k, Transform3D(Basis(Vector3(m[0], m[1], m[2]), Vector3(m[3], m[4], m[5]), Vector3(m[6], m[7], m[8])), Vector3(m[9], m[10], m[11])).affine_inverse()); k += 1
	_both[sex] = {body = body_m, face = face_m, body2 = play_b, face2 = play_f, cast = cm, skin = s, bones = j.bones, par = j.par, rest = j.rest, morphs = j.morphs}; return _both[sex]

## Aethel as he is seen in play, a few metres off: the same surfaces with a sixth of the corners. `lt` says which corners to keep and how to join them.
static func _play(nm: String, a: Array, bs: Array, lt: Dictionary, m: ArrayMesh) -> void:
	var P: PackedInt32Array = lt["p_%sP" % nm].to_int32_array(); var o := []; o.resize(Mesh.ARRAY_MAX)
	for i in Mesh.ARRAY_INDEX: if a[i] != null: o[i] = pick(a[i], P)
	o[Mesh.ARRAY_INDEX] = lt["p_%s0" % nm].to_int32_array(); var b2 := []; var z := PackedVector3Array(); z.resize(P.size())
	for b in bs: b2.append([pick(b[0], P), z, null])
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o, b2, {.009: lt["p_%s1" % nm].to_int32_array(), .024: lt["p_%s2" % nm].to_int32_array()}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
static func pick(a: Variant, P: PackedInt32Array) -> Variant: ## some of the corners out of a list of any kind
	var n := P.size()
	if a is PackedVector3Array or a is PackedVector2Array:
		var o = a.duplicate(); for i in n: o[i] = a[P[i]] # P rises, so nothing is read after it has been written over
		o.resize(n); return o
	var o = a.duplicate(); var k := 0
	for i in n:
		var f := P[i] * 4; o[k] = a[f]; o[k + 1] = a[f + 1]; o[k + 2] = a[f + 2]; o[k + 3] = a[f + 3]; k += 4
	o.resize(n * 4); return o

## The full figure up close and in portraits, the lighter one a few metres off.
var fine := true; var _dt := 0.0; static var always := false # always: tests that compare the two
func _detail() -> void:
	var cam := get_viewport().get_camera_3d() if live and is_inside_tree() else null; var want := true
	if cam and G.world and cam == G.world.cam:
		var ph := float(DisplayServer.window_get_size().y) * get_viewport().scaling_3d_scale; if ph < 8.0: ph = get_viewport().get_visible_rect().size.y
		var dot := 2.0 * cam.global_position.distance_to(global_position + Vector3(0, 1.25, 0)) * tan(deg_to_rad(cam.fov) * .5) / ph; want = dot < (.0011 if not fine else .0013) # metres to a dot of the picture
	want = want or always
	if want == fine: return
	fine = want; mi.mesh = D.body if fine else D.body2; mf.mesh = D.face if fine else D.face2; locks.detail(fine)

static func colours() -> Array: # coat lining cyan tee trouser shoe sole tread lace metal bag strap ink belt
	return ["363947", "262a36", "3fb4c0", "e9edf2", "2f2f35", "ffffff", "dfe3ea", "8b909c", "a9afbd", "a8afbd", "37445a", "7d8088", "101015", "18181d"]

func build(l: Dictionary) -> void:
	look = l.duplicate()
	if skel: fit(); return
	D = data(int(l.get("sex", 0))); var d := D; skel = Skeleton3D.new(); skel.name = "S"; add_child(skel)
	for i in d.bones.size():
		skel.add_bone(d.bones[i]); _ix[d.bones[i]] = i; var pa := int(d.par[i]); if pa >= 0: skel.set_bone_parent(i, pa)
		var p := Vector3(d.rest[i][0], d.rest[i][1], d.rest[i][2]); if pa >= 0: p -= Vector3(d.rest[pa][0], d.rest[pa][1], d.rest[pa][2])
		if l.get("sex", 0) == 1 and d.bones[i] in ["ua_r", "ua_l"]: p.x *= .90
		skel.set_bone_rest(i, Transform3D(Basis(), p)); skel.set_bone_pose_position(i, p)
	if l.get("sex", 0) == 1: # four more bones, for a skirt to swing on
		for q in SKIRT: var i := skel.get_bone_count(); skel.add_bone(q[0]); _ix[q[0]] = i; skel.set_bone_parent(i, 0); var p := (q[1] as Vector3) - skel.get_bone_rest(0).origin; skel.set_bone_rest(i, Transform3D(Basis(), p)); skel.set_bone_pose_position(i, p)
	mi = MeshInstance3D.new(); mi.name = "M"; mi.mesh = d.body; mi.skin = d.skin; mf = MeshInstance3D.new(); mf.name = "F"; mf.mesh = d.face; mf.skin = d.skin
	for m in [mi, mf]: skel.add_child(m); m.skeleton = NodePath(".."); m.extra_cull_margin = 1.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_caster(d.cast, d.skin); locks = Locks.new(skel, _ix["head"]); skel.add_child(locks)
	cloth = ShaderMaterial.new(); cloth.shader = Mats.shader("hero_cloth"); cloth.set_shader_parameter("atlas", load("res://assets/hero/atlas.png")); cloth.set_shader_parameter("folds", load("res://assets/hero/folds.png"))
	cloth.set_shader_parameter("prop", [Vector4(420, .16, .22, 0), Vector4(0, 0, .1, 0), Vector4(0, 0, .3, 2), Vector4(620, .05, 0, 0), Vector4(460, .16, .14, 0), Vector4(0, 0, .25, 0), Vector4(0, 0, .1, 0), Vector4(0, 0, 0, 0), Vector4(0, 0, .1, 0), Vector4(0, 0, 1, 1), Vector4(300, .20, .20, 0), Vector4(260, .22, .1, 0), Vector4.ZERO, Vector4(0, 0, .4, 0), Vector4.ZERO, Vector4.ZERO])
	hair = ShaderMaterial.new(); hair.shader = Mats.shader("hero_hair"); hair.set_shader_parameter("shine", preload("res://assets/hero/shine.png")); hair.set_shader_parameter("paint", preload("res://assets/hero/paint.png"))
	face = ShaderMaterial.new(); face.shader = Mats.shader("hero_skin"); face.set_shader_parameter("tex", load("res://assets/hero/face.png")); face.set_shader_parameter("shade_map", load("res://assets/hero/faceshade.png")); face.set_shader_parameter("stubble", load("res://assets/hero/stubble.png"))
	eyes = ShaderMaterial.new(); eyes.shader = Mats.shader("hero_eyes"); eyes.set_shader_parameter("tex", load("res://assets/hero/eyes.png")); body = cloth
	mi.set_surface_override_material(0, cloth); locks.material_override = hair; mf.set_surface_override_material(0, face); mf.set_surface_override_material(1, eyes)
	fit(); hand = BoneAttachment3D.new(); skel.add_child(hand); hand.bone_idx = HA_R; fing = Fingers.new(skel)
	ap = AnimationPlayer.new(); add_child(ap); if not _lib: _lib = Anims.library()
	ap.add_animation_library("", _lib); ap.add_animation_library("own", own_()); ap.playback_default_blend_time = .22; rng.randomize(); stand = "stand_h" if look.sex == 1 else "stand_a" if _topped() else "stand_g"; play("idle")

## Put on whatever look.fit says: colours, patterns, bag, hair. Works on someone already standing there.
func fit() -> void:
	var cs := []; var pt := []; var pc := []; var ft: Dictionary = Coat.shown(look)
	for c in colours(): cs.append(Color(c))
	while cs.size() < 16: cs.append(Color.BLACK)
	for i in 16: pt.append(Vector4.ZERO); pc.append(Color.WHITE)
	for k in ft:
		if k == "hair" or not Look.FIT.has(k): continue
		var e: Array = Look.FIT[k][int(ft[k]) % Look.FIT[k].size()]; var o: Dictionary = e[1]
		for i in o:
			if o[i] == "": pt[i] = Vector4(-1, 0, 0, 0)
			else: cs[i] = Color(o[i])
		if e.size() > 3 and not e[3].is_empty(): var sl: int = {jacket = 0, tee = 3, trousers = 4}.get(k, 0); pt[sl] = Vector4(e[3][0], e[3][1], 0, 0); pc[sl] = Color(e[3][2])
	_upper(ft, pt); var sd := "stand_h" if look.sex == 1 else "stand_a" if _topped() else "stand_g"
	if sd != stand and ap: stand = sd; if cur == "idle": play("idle", 1.0, true)
	if pt[0].x < 0.0 and pt[10].x < 0.0: for i in [9, 12]: pt[i] = Vector4(-1, 0, 0, 0) # the buckles of a bag he is not wearing, and what is printed on the coat
	_lower(ft, pt, cs); cloth.set_shader_parameter("thin", 0.0 if Coat.shirt(look).is_empty() else 1.0); cloth.set_shader_parameter("base", cs); cloth.set_shader_parameter("pat", pt); cloth.set_shader_parameter("patc", pc)
	cloth.set_shader_parameter("recolour", Vector3(1.0 if int(ft.get("trim", 0)) > 0 else 0.0, 1.0 if int(ft.get("trainers", 0)) > 0 else 0.0, 0.0 if int(ft.get("trim", 0)) == 7 else 1.0))
	visage(int(look.get("visage", int(G.settings.get("visage", 1))))); trim(look.get("cut", "0_1")); beard(int(look.get("hbeard", 0)), float(look.get("grown", 0.0)))
	var hc: Array = Look.FIT.hair[int(ft.get("hair", 0)) % Look.FIT.hair.size()][1]; hair.set_shader_parameter("base", Color(hc[0]) if hc.size() == 2 else null); hair.set_shader_parameter("sheen", Color(hc[1]) if hc.size() == 2 else null)

	_paint(ft); _soak = -1.0
const MADE := ["lips", "lids", "cheeks", "nails", "toes"] ## what a salon can change
## Lips, lids, cheeks and nails, as he or she last had them done.
func _paint(ft: Dictionary) -> void:
	var her: bool = look.get("sex", 0) == 1
	var of := func(k: String) -> Dictionary: return Look.FIT[k][int(ft.get(k, 0)) % Look.FIT[k].size()][4]
	var ink := func(d: Dictionary) -> Color: return Color(Color(d.c), d.a) if d.has("c") else Color(0, 0, 0, 0)
	face.set_shader_parameter("varnish", ink.call(of.call("nails"))); for m: ShaderMaterial in lows: m.set_shader_parameter("varnish", ink.call(of.call("toes")))
	if her: face.set_shader_parameter("makeup", preload("res://assets/hero/makeup_g.png"))
	for q in [["lips", "lips"], ["lids", "lids"], ["rouge", "cheeks"]]: face.set_shader_parameter(q[0], ink.call(of.call(q[1])) if her else Color(0, 0, 0, 0))
	face.set_shader_parameter("freckles", float(of.call("cheeks").get("f", 0.0)) if her else 0.0)
var _soak := -1.0
## How his hair is today: mess 0..1, wet 0..1
func tousle(mess: float, wet: float) -> void:
	locks.today(mess, wet); wet = snappedf(wet, .05)
	if wet == _soak: return
	_soak = wet; var hc: Array = Look.FIT.hair[int((look.get("fit", {}) as Dictionary).get("hair", 0)) % Look.FIT.hair.size()][1]; var b := Color(hc[0]) if hc.size() == 2 else Color(.205, .230, .315); var sh := Color(hc[1]) if hc.size() == 2 else Color(.42, .53, .70)
	hair.set_shader_parameter("base", b.darkened(.42 * wet)); hair.set_shader_parameter("sheen", sh.lerp(Color(.80, .88, .96), .45 * wet))

## Her skirts, shorts, tights and heels: cut from the townswomen's patterns, on the same bones. Whatever of the trousers and trainers they replace is not drawn.
const SKIRT := [["sk_fr", Vector3(.086, .92, 0)], ["sk_fl", Vector3(-.086, .92, 0)], ["sk_br", Vector3(.086, .92, 0)], ["sk_bl", Vector3(-.086, .92, 0)]]
static var _low_skin: Skin
var lows: Array[ShaderMaterial] = [] # what she wears below, and the bare skin of her legs, which has the softer pen of the face and hands
var low: MeshInstance3D; var lift := 0.0; var _lift := 0.0; static var _lows := {}
func _lower(ft: Dictionary, pt: Array, cs: Array) -> void:
	var a: Array = Look.FIT.trousers[int(ft.get("trousers", 0)) % Look.FIT.trousers.size()]; var b: Array = Look.FIT.trainers[int(ft.get("trainers", 0)) % Look.FIT.trainers.size()]; var L: Dictionary = a[4] if a.size() > 4 else {}; var S: Dictionary = (b[4] if b.size() > 4 else {}) if not unshod else {shoes = "barefoot"}; if look.has("strip") and not L.is_empty(): L = L.merged({sock = [look.strip.s, look.strip.b]}, true); cs[4] = Color(look.strip.c)
	lift = 0.0 if S.is_empty() else {court = .056, heelboots = .046, strappy = .050}.get(S.shoes, 0.0)
	if L.is_empty() and S.is_empty():
		if low: low.visible = false
		return
	var legs: String = People.LEGS[int(L.legs)] if not L.is_empty() else ""; var shoes: String = S.get("shoes", ""); var sex := int(look.get("sex", 0)); var key := "%s|%s|%d" % [legs, shoes, sex]
	if legs != "": pt[4] = Vector4(-1, 0, 0, 0)
	if shoes != "": for i in [5, 6, 7, 8]: pt[i] = Vector4(-1, 0, 0, 0)
	if low == null: low = MeshInstance3D.new(); low.name = "W"; skel.add_child(low); low.skeleton = NodePath(".."); low.extra_cull_margin = 1.0; low.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; lows.assign([Mats.shader("person"), People.bare_shader()].map(func(sd): var m := ShaderMaterial.new(); m.shader = sd; m.set_shader_parameter("cloth", People.cloth()); m.set_shader_parameter("wear", People.wear_art()); return m))
	if not _lows.has(key): _lows[key] = People.lower(legs, shoes, sex)
	low.mesh = _lows[key]; for i in low.mesh.get_surface_count(): low.set_surface_override_material(i, lows[i])
	_swish = legs in ["mini", "pleat"]
	if sex == 1 and _low_skin == null:
		_low_skin = People.skin(1, Vector4(1, .96, 1.02, .98)).duplicate()
		for q in SKIRT: _low_skin.add_bind(_ix[q[0]], Transform3D(Basis(), q[1]).affine_inverse())
	if unshod: cs[5] = Color(SKIN_LEG) if sex == 1 else Color("dfe3e8")
	low.skin = _low_skin if sex == 1 else People.skin(0, Vector4.ONE); low.visible = true
	var skin := Color(SKIN_LEG) if not L.has("tights") else Color(L.tights); if unshod and sex == 0 and int(L.get("legs", 1)) != 3: skin = Color("dfe3e8") # his socks
	var sh := Color(cs[5]) if shoes != "" else Color.WHITE; var leg := Color(cs[4]); var pr: Array = L.get("print", [0, 1.0, "ffffff"])
	for bd: ShaderMaterial in lows: bd.set_shader_parameter("pal", PackedColorArray([leg, leg.lightened(.25), Color("f1ece0"), Color("20202e"), Color("a9afbd"), leg, sh, sh.lightened(.12), leg, skin, skin, Color("cfe6f2")])); bd.set_shader_parameter("leg_pat", Vector2(pr[0], pr[1])); bd.set_shader_parameter("leg_print", Color(pr[2])); bd.set_shader_parameter("sock", Color(L.sock[0]) if L.has("sock") else Color(1, 1, 1, 0)); bd.set_shader_parameter("sock_top", Color(L.sock[1] if L.has("sock") else "ffffff"))
var unshod := false # shoes off, for bed
static var _alone: ArrayMesh
func shoes_alone() -> MeshInstance3D: ## what is on the feet now, as something to leave on the floor
	var b: Array = Look.FIT.trainers[int(look.get("fit", {}).get("trainers", 0)) % Look.FIT.trainers.size()]; var S: Dictionary = b[4] if b.size() > 4 else {}; var o := MeshInstance3D.new(); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if S.get("shoes", "") == "barefoot": o.free(); return null
	if not S.is_empty():
		o.mesh = People.lower("", S.shoes, int(look.get("sex", 0)), true); for i in o.mesh.get_surface_count(): o.set_surface_override_material(i, lows[i].duplicate())
		return o
	if _alone == null: # his trainers, cut out of the body they are drawn with
		var A: Array = (D.body2 as Mesh).surface_get_arrays(0); var c0 = A[Mesh.ARRAY_CUSTOM0]; var n: int = c0.size() / (A[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(); var ix: PackedInt32Array = A[Mesh.ARRAY_INDEX]; var J := PackedInt32Array(); var k := 255.0 if c0 is PackedByteArray else 1.0
		for i in range(0, ix.size(), 3): var m := float(c0[ix[i] * n]) / 1.0; if m > 4.5 and m < 8.5: J.append_array([ix[i], ix[i + 1], ix[i + 2]])
		A[Mesh.ARRAY_INDEX] = J; A[Mesh.ARRAY_BONES] = null; A[Mesh.ARRAY_WEIGHTS] = null; _alone = ArrayMesh.new(); _alone.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, (D.body2 as ArrayMesh).surface_get_format(0) & ~(Mesh.ARRAY_FORMAT_BONES | Mesh.ARRAY_FORMAT_WEIGHTS)); print_verbose(k)
	o.mesh = _alone; o.material_override = cloth.duplicate(); return o
## The same for a work tabard or a pyjama top, over his own two hands and neck.
func _topped() -> bool: return Look.FIT.jacket[int(Coat.shown(look).get("jacket", 0)) % Look.FIT.jacket.size()].size() > 4 or not Coat.shirt(look).is_empty() # nothing with a pocket in it for that hand
var ups: Array[ShaderMaterial] = []; var up: MeshInstance3D; static var _upm := {}
func _upper(ft: Dictionary, pt: Array) -> void:
	var a: Array = Look.FIT.jacket[int(ft.get("jacket", 0)) % Look.FIT.jacket.size()]; var T: Dictionary = a[4] if a.size() > 4 else Coat.shirt(look); if look.has("strip") and not T.is_empty(): T = T.merged({a = look.strip.a, b = look.strip.b, print = [look.strip.get("pat", 0), look.strip.get("size", 14.0), look.strip.b]}, true) # playing for somebody
	if T.is_empty():
		if up: up.visible = false
		return
	for i in [0, 1, 2, 3]: pt[i] = Vector4(-1, 0, 0, 0)
	var sex := int(look.get("sex", 0)); var key := "%d|%d" % [T.top, sex]
	if up == null: up = MeshInstance3D.new(); up.name = "U"; skel.add_child(up); up.skeleton = NodePath(".."); up.extra_cull_margin = 1.0; up.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ups.assign([Mats.shader("person"), People.bare_shader()].map(func(sd): var m := ShaderMaterial.new(); m.shader = sd; m.set_shader_parameter("cloth", People.cloth()); m.set_shader_parameter("wear", People.wear_art()); return m))
	if not _upm.has(key): _upm[key] = People.upper(T.top, sex)
	up.mesh = _upm[key]; for i in up.mesh.get_surface_count(): up.set_surface_override_material(i, ups[i])
	up.skin = People.skin(sex, Vector4(1, .96, 1.02, .98) if sex == 1 else Vector4.ONE); up.visible = true
	var c := Color(T.a); var d := Color(T.b); var skin := Color(SKIN_LEG if sex == 1 else "efd4b8"); var pr: Array = T.get("print", [0, 1.0, "ffffff"])
	for m: ShaderMaterial in ups: m.set_shader_parameter("pal", PackedColorArray([c, d, Color("f1ece0"), Color("20202e"), Color("a9afbd"), c, c, d, c, skin, skin, Color("cfe6f2")])); m.set_shader_parameter("top_pat", Vector2(pr[0], pr[1])); m.set_shader_parameter("top_print", Color(pr[2])); m.set_shader_parameter("num", float(look.strip.get("num", 100)) if look.has("strip") else 0.0); m.set_shader_parameter("num_col", Color(look.strip.get("ink", "f6f6f2")) if look.has("strip") else null)
const SKIN_LEG := "f3cfae"

## Which drawing of his face: 0 the first, 1 the one from the four-view polish picture (tools/art/hero/face_b.py).
func visage(k: int) -> void:
	var her: bool = look.get("sex", 0) == 1; if her: k = 1
	var b := "_b" if k == 1 else ""; face.set_shader_parameter("tex", load("res://assets/hero/face%s.png" % ("_g" if her else b))); face.set_shader_parameter("shade_map", load("res://assets/hero/faceshade%s.png" % b)); eyes.set_shader_parameter("tex", load("res://assets/hero/eyes%s.png" % ("_g" if her else b)))
	for m in [face, eyes]: m.set_shader_parameter("second", float(k))
	face.set_shader_parameter("skin", Color(1.034, .884, .757) if k == 1 else null); RenderingServer.global_shader_parameter_set("skin_pen", Vector4(.050, .016, .010, float(k)))

## Facial hair. k: 0 none, 1 stubble, 2 goatee, 3 full beard, 4 moustache; g: how far on the bare parts have grown, 0 to 1.
var brd: MeshInstance3D; static var _beards := {}
func beard(k: int, g := 0.0) -> void:
	face.set_shader_parameter("growth", maxf(g, [0.0, .75, .22, .85, .22][k])); var hc: Array = Look.FIT.hair[int((look.get("fit", {}) as Dictionary).get("hair", 0)) % Look.FIT.hair.size()][1]; face.set_shader_parameter("hairc", Color(hc[0]) if hc.size() == 2 else null)
	if k < 2:
		if brd: brd.visible = false
		return
	if _beards.is_empty():
		var f := FileAccess.open("res://assets/hero/beard.bin", FileAccess.READ); var j: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8()); var raw := f.get_buffer(f.get_length() - f.get_position()).decompress(int(j.raw), FileAccess.COMPRESSION_DEFLATE)
		for e in j.parts:
			var n := int(e.n); var at := func(q: String) -> PackedByteArray: return raw.slice(int(e[q][0]), int(e[q][0]) + int(e[q][1]))
			var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = Locks._open(at.call("V"), n, Image.FORMAT_RGBH, Image.FORMAT_RGBF).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = Locks._open(at.call("N"), n, Image.FORMAT_RGBH, Image.FORMAT_RGBF).to_vector3_array(); a[Mesh.ARRAY_TEX_UV] = Locks._open(at.call("U"), n, Image.FORMAT_RGH, Image.FORMAT_RGF).to_vector2_array()
			a[Mesh.ARRAY_CUSTOM0] = Locks._open(at.call("C"), n, Image.FORMAT_RGBA8, Image.FORMAT_RGBAF).to_float32_array(); a[Mesh.ARRAY_INDEX] = (at.call("I") as PackedByteArray).to_int32_array()
			var bo := PackedInt32Array(); var wt := PackedFloat32Array(); bo.resize(n * 4); wt.resize(n * 4)
			for i in n: bo[i * 4] = _ix.head; wt[i * 4] = 1.0
			a[Mesh.ARRAY_BONES] = bo; a[Mesh.ARRAY_WEIGHTS] = wt; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); _beards[int(e.id)] = m
	if brd == null: brd = MeshInstance3D.new(); brd.name = "B"; brd.skin = D.skin; brd.material_override = hair; brd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; brd.extra_cull_margin = 1.0; skel.add_child(brd); brd.skeleton = NodePath("..")
	brd.mesh = _beards[k]; brd.visible = true

## The bandana: made round his own head by tools/art/bandana.py, tied behind with two tails.
var scarf: MeshInstance3D; static var _scarf: ArrayMesh
func mask(on: bool) -> void:
	if not on:
		if scarf: scarf.visible = false
		return
	if scarf == null:
		if _scarf == null:
			var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/hero/bandana.json")); var NT := int(j.n[0]); var NV := int(j.n[1]); var pt := func(i: int) -> Vector3: return Vector3(j.v[i * 3], j.v[i * 3 + 1], j.v[i * 3 + 2])
			var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var navy := Color("17273b"); var hem := Color("8fd3dd"); var W := func(p: Vector3, c: Color) -> void: st.set_bones(PackedInt32Array([_ix.head, 0, 0, 0])); st.set_weights(PackedFloat32Array([1, 0, 0, 0])); st.set_color(c); st.add_vertex(p)
			var P := []; for i in NT * NV: P.append(pt.call(i))
			for k in NT - 1:
				for v in NV - 1:
					var a := k * NV + v; var c: Color = hem if v == 1 or v == NV - 3 else navy; if v > 2 and v < NV - 4 and (k * 2 + v * 3) % 9 == 0 and absi(k - NT / 2) < 15: c = Color("c9dfe6")
					for q: int in [a, a + NV, a + 1, a + 1, a + NV, a + NV + 1]: W.call(P[q], c)
			var kn := Vector3(j.knot[0], j.knot[1], j.knot[2]); for s in [-1.0, 1.0]: # the knot and its two tails
				var a := kn + Vector3(0, .010, .002); var b := kn + Vector3(.026 * s, -.030, .012); var e := kn + Vector3(.040 * s, -.078, .004); var wd := Vector3(.013, .004, 0)
				for q: Array in [[a - wd * .5, a + wd * .5, b - wd, b + wd], [b - wd, b + wd, e - wd * .9, e + wd * .5]]:
					for v: Vector3 in [q[0], q[2], q[1], q[1], q[2], q[3], q[0], q[1], q[2], q[1], q[3], q[2]]: W.call(v, navy)
			st.index(); st.generate_normals(); _scarf = st.commit()
		scarf = MeshInstance3D.new(); scarf.mesh = _scarf; scarf.skin = D.skin; scarf.material_override = Mats.toon(); scarf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; scarf.extra_cull_margin = 1.0; skel.add_child(scarf); scarf.skeleton = NodePath("..")
	scarf.visible = true
## The coat's hood, in the coat's own cloth. Hair that would be under it is not drawn
var cowl: MeshInstance3D; var _cowl: ShaderMaterial
func hood(on: bool) -> void:
	locks.hood = on; cloth.set_shader_parameter("cowl", on); hair.set_shader_parameter("hooded", on); if on: hair.set_shader_parameter("hood_t", Hood.table())
	if not on:
		if cowl: cowl.visible = false
		return
	if cowl == null:
		cowl = MeshInstance3D.new(); cowl.skin = D.skin; _cowl = ShaderMaterial.new(); _cowl.shader = Mats.shader("hood"); cowl.material_override = _cowl; cowl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; cowl.extra_cull_margin = 1.0; skel.add_child(cowl); cowl.skeleton = NodePath("..")
	cowl.mesh = Hood.mesh(_ix, int(look.get("sex", 0))); cowl.visible = true; var c := Color(colours()[0]); var e: Array = Look.FIT.jacket[int(Coat.shown(look).get("jacket", 0)) % Look.FIT.jacket.size()]; if e[1].has(0): c = Color(e[1][0])
	_cowl.set_shader_parameter("base", c); var e2: Array = Look.FIT.trim[int(Coat.shown(look).get("trim", 0)) % Look.FIT.trim.size()]; _cowl.set_shader_parameter("trim", Color(e2[1].get(2, colours()[2])))
## A haircut by file name, <cut>_<length>: 0 short, 1 medium, 2 long.
func trim(k: String) -> void:
	var d := locks.wear(k); if d.is_empty(): d = locks.wear("0_1")
	face.set_shader_parameter("fringe", d.fringe); hair.set_shader_parameter("painted", locks.cut.get_slice("_", 0) in ["0", "14", "15"])

var mimed := {} # mouth shapes held by hand, for pictures and tests
func emote(m: float) -> void: mood = m; feel = "rest" if absf(m) < .2 else ("smile" if m > 0 else "sad")
func wince(t := .6) -> void: _wince = t
func express(k: String) -> void: feel = k if FEEL.has(k) else "rest"

func _process(d: float) -> void:
	_t += d; _blink -= d; if _blink < 0.0: _blink = rng.randf_range(1.6, 5.2) if rng.randf() > .16 else .30
	var b := 1.0 - absf(_blink - 0.075) / 0.075 if _blink < 0.15 else 0.0; _wince -= d; var want: Dictionary = FEEL["hurt" if _wince > 0.0 else feel].duplicate()
	if look.get("sex", 0) == 1 and feel in ["rest", "smirk"]: want.frown *= .30; want.narrow *= .45; want.blink *= .4 # her brows sit easier
	want.blink = maxf(want.get("blink", 0.0), b)
	want.merge(mimed, true)
	if _talk > 0.0: # lips
		_talk -= d; _vis += d * 9.5; var v := int(_vis) % 7; var amt := .35 + .35 * absf(sin(_vis * PI)); for k in ["smirk", "smile", "sad", "grit", "grin"]: if want.has(k): want[k] *= .45
		want[["A", "E", "I", "O", "A", "U", "E"][v]] = amt
	for i in D.morphs.size():
		var k: String = D.morphs[i]; var fast := k == "blink"; _w[k] = lerpf(_w.get(k, 0.0), want.get(k, 0.0), 1.0 - exp(-d * (60.0 if fast else 13.0))); mf.set_blend_shape_value(i, _w[k])
	_dt -= d; if _dt < 0.0: _dt = .12; _detail()
	if lift > 0.0 or _lift > 0.0: _lift = lerpf(_lift, lift * smoothstep(.70, .86, skel.get_bone_pose_position(0).y), 1.0 - exp(-d * 14.0)); skel.position.y = _lift if _lift > .0005 else 0.0 # stood up on her heels; sat or lying down they lift nothing
	_hands(d); fing.ease_ = 1.0 if cur == "idle" or cur == "idle2" or Human.stride(cur) else 0.0; fing.step(d); _sway(d); _hem(d); _shadow(d)
	var hb := (skel.global_transform.basis * bone("head").basis).orthonormalized(); face.set_shader_parameter("hf", -hb.z); face.set_shader_parameter("hr", hb.x); eyes.set_shader_parameter("fwd", -hb.z); eyes.set_shader_parameter("upw", hb.y)

func hand_size() -> float: return 1.0
func bone(n: String) -> Transform3D: return skel.get_bone_global_pose(_ix[n])

## Loose cloth. Every corner of the coat, and of a short skirt, is a weight on a spring: it hangs, lags behind when she sets off, flies on
## when she stops, streams at a run, lifts in a fall and stirs in the wind. The legs push it out of their way, and it never goes through them.
class Flap:
	var shut := -.05 # how far in past straight down it can hang
	var a := Vector2.ZERO; var v := Vector2.ZERO; var tail := Vector2.ZERO; var tv := Vector2.ZERO # how far it has swung (forwards, sideways); the lower half follows late
	func step(dt: float, to: Vector2, stiff: float, damp: float, lo: float, hi: float, side: float) -> void:
		v += ((to - a) * stiff - v * damp) * dt; a += v * dt
		if a.x < lo: a.x = lo; v.x = maxf(v.x, 0.0)
		if a.x > hi: a.x = hi; v.x = minf(v.x, 0.0)
		if a.y * side < shut: a.y = shut * side; v.y *= -.2
		a.y = clampf(a.y, -.75, .75); tv += ((a - tail) * stiff * .55 - tv * damp * .60) * dt; tail += tv * dt; tail = Vector2(clampf(tail.x, a.x - .55, a.x + .55), clampf(tail.y, a.y - .4, a.y + .4))
var _swish := false; var _flaps := {}; var _hp := Vector3.INF; var _hv := Vector3.ZERO; var _ha := Vector3.ZERO; var _hy := 0.0; var _hw := 0.0; var _wt := 0.0
func _sway(d: float) -> void:
	var dt := clampf(d, .001, .05); _wt += dt; var g := skel.global_transform * skel.get_bone_global_pose(0); var o := g.origin; var B := global_basis.orthonormalized(); var ya := B.get_euler().y
	if _hp == Vector3.INF or o.distance_to(_hp) > 1.2: _hp = o; _hv = Vector3.ZERO; _hy = ya; _ha = Vector3.ZERO
	var nv := (o - _hp) / dt; var ac := ((nv - _hv) / dt).limit_length(28.0); _hv = _hv.lerp(nv, 1.0 - exp(-dt * 22.0)); _ha = _ha.lerp(ac, 1.0 - exp(-dt * 16.0)); _hp = o; _hw = lerpf(_hw, wrapf(ya - _hy, -PI, PI) / dt, 1.0 - exp(-dt * 14.0)); _hy = ya
	var lv := _hv * B; var la := _ha * B; var hx := skel.get_bone_pose_rotation(0).get_euler().x; var out := live and G.world != null and G.world.inside == null
	var gust := (.5 + .5 * sin(_wt * .71)) * (.5 + .5 * sin(_wt * 1.93 + 1.0)) * (.055 if out else .008); var fall := clampf(-lv.y - 1.2, 0.0, 6.0) * .10; var spin := clampf(absf(_hw) - 1.0, 0.0, 9.0)
	var ths := {}; for s in ["r", "l"]: ths[s] = skel.get_bone_pose_rotation(_ix["th_" + s]).get_euler()
	for f in (["c", "s"] if _swish else ["c"]):
		var sk: bool = f == "s"; var push := .95 if sk else .62
		for s in ["r", "l"]:
			var side := 1.0 if s == "r" else -1.0; var th: Vector3 = ths[s]
			for e in ["f", "b"]:
				var k: String = f + e + s; if not _flaps.has(k): _flaps[k] = Flap.new()
				var q: Flap = _flaps[k]; var fr: bool = e == "f"; var ph := _wt * (3.1 if sk else 2.4) + side * .8 + (0.0 if fr else 1.7)
				var to := Vector2(-hx + lv.z * (.045 if sk else .055) + la.z * .016 + sin(ph) * gust, side * (minf(spin, 6.0) * (.030 if sk else .035) + fall * (.25 if sk else .5)) - lv.x * .05 - la.x * .014 + cos(ph * .83) * gust * .6)
				to.x += (fall if fr else -fall) * (.6 if sk else 1.0) + (1.0 if fr else -1.0) * (spin * .035 + clampf(la.y, 0.0, 14.0) * .010)
				var rest := 0.0 if sk or fr else 1.0 - smoothstep(.3, 2.2, absf(lv.z)) # standing still the back hangs close, and its two halves meet
				to.x += .13 * rest; to.y -= side * .075 * rest; q.shut = -.05 - .05 * rest
				var lo: float; var hi: float
				if fr: lo = maxf(-.05, th.x * push); hi = maxf(lo + .02, .40 if sk else .95)
				else: hi = minf(.04, th.x * push) + .13 * rest if th.x < .7 else th.x * push * smoothstep(.7, 1.2, th.x); lo = minf(hi - .02, -.38 if sk else -.95)
				to.x = clampf(to.x, lo, hi); if sk or absf(th.z) > .02: to.y += th.z * (.9 if sk else .5)
				var n := 2 if dt > .02 else 1; for i in n: q.step(dt / n, to, 95.0 if sk else 70.0, 8.5 if sk else 7.5, lo, hi, side)
				if sk: skel.set_bone_pose_rotation(_ix["sk_" + e + s], Quaternion.from_euler(Vector3(q.a.x, 0, q.a.y)))
				else:
					var r := (q.tail - q.a) * .62; skel.set_bone_pose_rotation(_ix["c%s1_%s" % [e, s]], Quaternion.from_euler(Vector3(q.a.x, 0, q.a.y)))
					for j in [2, 3]: skel.set_bone_pose_rotation(_ix["c%s%d_%s" % [e, j, s]], Quaternion.from_euler(Vector3(r.x, 0, r.y)))

func _hem(d: float) -> void: ## whatever he wears that isn't the coat: T-shirts, tabards, hoodies, longer skirts
	var u := up != null and up.visible; var l := low != null and low.visible and not _swish
	if not u and not l: return
	var s := swing.step(d, self, skel.global_transform * skel.get_bone_global_pose(0).origin, live and G.world != null and G.world.inside == null)
	if u: for m in ups: m.set_shader_parameter("swing", s)
	if l: for m in lows: m.set_shader_parameter("swing", s)

func _shadow(d: float) -> void:
	var g := skel.global_transform; var A := []; var B := []
	for c in [["ua_r", "fa_r", .052, 1], ["fa_r", "ha_r", .044, 1], ["ua_l", "fa_l", .052, 2], ["fa_l", "ha_l", .044, 2], ["th_r", "sh_r", .070, 3], ["th_l", "sh_l", .070, 4]]:
		var a: Vector3 = g * bone(c[0]).origin; var b: Vector3 = g * bone(c[1]).origin; A.append(Vector4(a.x, a.y, a.z, c[2])); B.append(Vector4(b.x, b.y, b.z, c[3]))
	var h: Vector3 = g * (bone("head") * Vector3(0, .125, -.01)); A.append(Vector4(h.x, h.y, h.z, .115)); B.append(Vector4(h.x, h.y + .01, h.z, 9)); A.append(Vector4.ZERO); B.append(Vector4.ZERO)
	cloth.set_shader_parameter("cap_a", A); cloth.set_shader_parameter("cap_b", B)
	var want := Vector3.ZERO; var w := G.world if live else null
	if w and w.inside == null and is_inside_tree():
		var sd: Vector3 = w.dn.sun.global_basis.z; for i in 3: want[i] = 1.0 if w.wall_between(global_position + Vector3(0, [.15, .95, 1.6][i], 0) + sd * .35, global_position + Vector3(0, [.15, .95, 1.6][i], 0) + sd * 70.0) else 0.0
	_sh = _sh.lerp(want, 1.0 - exp(-d * 9.0)); if _cowl: _cowl.set_shader_parameter("sh3", _sh)
	for m in [cloth, face, hair]: m.set_shader_parameter("sh3", _sh); m.set_shader_parameter("y0", global_position.y)
