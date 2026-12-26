class_name Hero
extends Human
## Aethel, the lead. Same bones and clips as everyone else, plus expressions, cloth, hair and bag that move by themselves.

const FEEL := { # expression name -> morph weights
	"rest": {frown = .42, narrow = .32, blink = .08}, "smirk": {frown = .5, narrow = .42, blink = .10, smirk = 1.0}, "smile": {smile = .7, narrow = .1, happy = .12}, "grin": {grin = .75, happy = .35},
	"angry": {frown = 1.0, narrow = .5, grit = .55}, "rage": {frown = 1.1, narrow = .55, wide = .25, grit = .8}, "sad": {worry = .8, sad = .55, blink = .22}, "miserable": {worry = .55, sad = .7, blink = .34, narrow = .15},
	"shock": {lift = .8, worry = .4, wide = .8, O = .35}, "tired": {blink = .42, worry = .25, sad = .25}, "think": {frown = .25, narrow = .25, lift = .25}, "hurt": {frown = .9, blink = .75, grit = .8}, "sleep": {blink = 1.0}}
static var D := {}
var mf: MeshInstance3D
var cloth: ShaderMaterial
var hair: ShaderMaterial
var eyes: ShaderMaterial
var _sh := Vector3.ZERO
var _ix := {}
var _wince := 0.0
var _t := 0.0
var live := true # false for menu portraits, which stand in their own light

static func data() -> Dictionary:
	if not D.is_empty(): return D
	var f := FileAccess.open("res://assets/hero/hero.bin", FileAccess.READ); var n := f.get_32(); var j: Dictionary = JSON.parse_string(f.get_buffer(n).get_string_from_utf8())
	var raw := f.get_buffer(f.get_length() - f.get_position()).decompress(int(j.raw), FileAccess.COMPRESSION_DEFLATE); var p := 0; var body_m := ArrayMesh.new(); var face_m := ArrayMesh.new()
	for m in j.morphs: face_m.add_blend_shape(m)
	var lf := FileAccess.open("res://assets/hero/lite.bin", FileAccess.READ); var ln := lf.get_32(); var lj: Dictionary = JSON.parse_string(lf.get_buffer(ln).get_string_from_utf8()); var lr := lf.get_buffer(lf.get_length() - lf.get_position()).decompress(int(lj.raw), FileAccess.COMPRESSION_DEFLATE); var lt := {}
	for k in lj: if k != "raw": lt[k] = lr.slice(int(lj[k][0]), int(lj[k][0]) + int(lj[k][1]))
	var cm := People.shade_mesh(lt.V.to_vector3_array(), lt.B.to_int32_array(), lt.W.to_float32_array(), lt.I.to_int32_array())
	face_m.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_RELATIVE
	for e in j.parts:
		var nv := int(e.nv); var a := []; a.resize(Mesh.ARRAY_MAX); var tk := func(b: int) -> PackedByteArray: var q := raw.slice(p, p + b); p += b; return q
		a[Mesh.ARRAY_VERTEX] = raw.slice(p, p + nv * 12).to_vector3_array(); p += nv * 12; a[Mesh.ARRAY_NORMAL] = raw.slice(p, p + nv * 12).to_vector3_array(); p += nv * 12
		a[Mesh.ARRAY_TEX_UV] = raw.slice(p, p + nv * 8).to_vector2_array(); p += nv * 8; a[Mesh.ARRAY_TEX_UV2] = raw.slice(p, p + nv * 8).to_vector2_array(); p += nv * 8
		a[Mesh.ARRAY_CUSTOM0] = raw.slice(p, p + nv * 16).to_float32_array(); p += nv * 16; a[Mesh.ARRAY_BONES] = raw.slice(p, p + nv * 16).to_int32_array(); p += nv * 16; a[Mesh.ARRAY_WEIGHTS] = raw.slice(p, p + nv * 16).to_float32_array(); p += nv * 16
		a[Mesh.ARRAY_INDEX] = raw.slice(p, p + int(e.ni) * 4).to_int32_array(); p += int(e.ni) * 4
		var bs := []
		for i in int(e.nm): var b := []; b.resize(Mesh.ARRAY_MAX); b[Mesh.ARRAY_VERTEX] = raw.slice(p, p + nv * 12).to_vector3_array(); p += nv * 12; var z := PackedVector3Array(); z.resize(nv); b[Mesh.ARRAY_NORMAL] = z; bs.append(b.slice(0, 3))
		var lods := {}; for i in 3: if lt.has("%s%d" % [e.name, i + 1]): lods[([.0010, .009, .022] if e.name != "skin" else [.0035, .010, .024])[i]] = (lt["%s%d" % [e.name, i + 1]] as PackedByteArray).to_int32_array() # thinner orders of the same corners, taken up by themselves as he gets smaller in the picture
		(face_m if bs.size() else body_m).add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, bs, lods, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var s := Skin.new(); var k := 0
	for m in j.bind: s.add_bind(k, Transform3D(Basis(Vector3(m[0], m[1], m[2]), Vector3(m[3], m[4], m[5]), Vector3(m[6], m[7], m[8])), Vector3(m[9], m[10], m[11])).affine_inverse()); k += 1
	D = {body = body_m, face = face_m, cast = cm, skin = s, bones = j.bones, par = j.par, rest = j.rest, morphs = j.morphs}; return D

static func colours() -> Array: # coat lining cyan tee trouser shoe sole tread lace metal bag strap ink belt
	return ["363947", "262a36", "3fb4c0", "e9edf2", "2f2f35", "ffffff", "dfe3ea", "8b909c", "a9afbd", "a8afbd", "37445a", "7d8088", "101015", "18181d"]

func build(l: Dictionary) -> void:
	look = l.duplicate()
	if skel: fit(); return
	var d := data(); skel = Skeleton3D.new(); skel.name = "S"; add_child(skel)
	for i in d.bones.size():
		skel.add_bone(d.bones[i]); _ix[d.bones[i]] = i; var pa := int(d.par[i]); if pa >= 0: skel.set_bone_parent(i, pa)
		var p := Vector3(d.rest[i][0], d.rest[i][1], d.rest[i][2]); if pa >= 0: p -= Vector3(d.rest[pa][0], d.rest[pa][1], d.rest[pa][2])
		skel.set_bone_rest(i, Transform3D(Basis(), p)); skel.set_bone_pose_position(i, p)
	mi = MeshInstance3D.new(); mi.name = "M"; mi.mesh = d.body; mi.skin = d.skin; mf = MeshInstance3D.new(); mf.name = "F"; mf.mesh = d.face; mf.skin = d.skin
	for m in [mi, mf]: skel.add_child(m); m.skeleton = NodePath(".."); m.extra_cull_margin = 1.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_caster(d.cast, d.skin)
	cloth = ShaderMaterial.new(); cloth.shader = Mats.shader("hero_cloth"); cloth.set_shader_parameter("atlas", load("res://assets/hero/atlas.png")); cloth.set_shader_parameter("folds", load("res://assets/hero/folds.png"))
	cloth.set_shader_parameter("prop", [Vector4(420, .16, .22, 0), Vector4(0, 0, .1, 0), Vector4(0, 0, .3, 2), Vector4(620, .05, 0, 0), Vector4(460, .16, .14, 0), Vector4(0, 0, .25, 0), Vector4(0, 0, .1, 0), Vector4(0, 0, 0, 0), Vector4(0, 0, .1, 0), Vector4(0, 0, 1, 1), Vector4(300, .20, .20, 0), Vector4(260, .22, .1, 0), Vector4.ZERO, Vector4(0, 0, .4, 0), Vector4.ZERO, Vector4.ZERO])
	hair = ShaderMaterial.new(); hair.shader = Mats.shader("hero_hair"); fit()
	face = ShaderMaterial.new(); face.shader = Mats.shader("hero_skin"); face.set_shader_parameter("tex", load("res://assets/hero/face.png")); face.set_shader_parameter("shade_map", load("res://assets/hero/faceshade.png"))
	eyes = ShaderMaterial.new(); eyes.shader = Mats.shader("hero_eyes"); eyes.set_shader_parameter("tex", load("res://assets/hero/eyes.png")); body = cloth
	mi.set_surface_override_material(0, cloth); mi.set_surface_override_material(1, hair); mf.set_surface_override_material(0, face); mf.set_surface_override_material(1, eyes)
	hand = BoneAttachment3D.new(); skel.add_child(hand); hand.bone_idx = HA_R; fing = Fingers.new(skel)
	ap = AnimationPlayer.new(); add_child(ap); if not _lib: _lib = Anims.library()
	ap.add_animation_library("", _lib); ap.playback_default_blend_time = .22; rng.randomize(); stand = "stand_g"; play("idle")

## Put on whatever look.fit says: colours, patterns, bag, hair. Works on someone already standing there.
func fit() -> void:
	var cs := []; var pt := []; var pc := []; var ft: Dictionary = look.get("fit", {})
	for c in colours(): cs.append(Color(c))
	while cs.size() < 16: cs.append(Color.BLACK)
	for i in 16: pt.append(Vector4.ZERO); pc.append(Color.WHITE)
	for k in ft:
		if k == "hair" or not Look.FIT.has(k): continue
		var e: Array = Look.FIT[k][int(ft[k]) % Look.FIT[k].size()]; var o: Dictionary = e[1]
		for i in o:
			if o[i] == "": pt[i] = Vector4(-1, 0, 0, 0)
			else: cs[i] = Color(o[i])
		if e.size() > 3: var sl: int = {jacket = 0, tee = 3, trousers = 4}.get(k, 0); pt[sl] = Vector4(e[3][0], e[3][1], 0, 0); pc[sl] = Color(e[3][2])
	cloth.set_shader_parameter("base", cs); cloth.set_shader_parameter("pat", pt); cloth.set_shader_parameter("patc", pc)
	cloth.set_shader_parameter("recolour", Vector3(1.0 if int(ft.get("trim", 0)) > 0 else 0.0, 1.0 if int(ft.get("trainers", 0)) > 0 else 0.0, 0.0 if int(ft.get("trim", 0)) == 7 else 1.0))
	var hc: Array = Look.FIT.hair[int(ft.get("hair", 0)) % Look.FIT.hair.size()][1]; hair.set_shader_parameter("base", Color(hc[0]) if hc.size() == 2 else null); hair.set_shader_parameter("sheen", Color(hc[1]) if hc.size() == 2 else null)

func emote(m: float) -> void: mood = m; feel = "rest" if absf(m) < .2 else ("smile" if m > 0 else "sad")
func wince(t := .6) -> void: _wince = t
func express(k: String) -> void: feel = k if FEEL.has(k) else "rest"

func _process(d: float) -> void:
	_t += d; _blink -= d; if _blink < 0.0: _blink = rng.randf_range(1.6, 5.2) if rng.randf() > .16 else .30
	var b := 1.0 - absf(_blink - 0.075) / 0.075 if _blink < 0.15 else 0.0; _wince -= d; var want: Dictionary = FEEL["hurt" if _wince > 0.0 else feel].duplicate(); want.blink = maxf(want.get("blink", 0.0), b)
	if _talk > 0.0: # lips
		_talk -= d; _vis += d * 9.5; var v := int(_vis) % 7; var amt := .35 + .35 * absf(sin(_vis * PI)); for k in ["smirk", "smile", "sad", "grit", "grin"]: if want.has(k): want[k] *= .45
		want[["A", "E", "I", "O", "A", "U", "E"][v]] = amt
	for i in D.morphs.size():
		var k: String = D.morphs[i]; var fast := k == "blink"; _w[k] = lerpf(_w.get(k, 0.0), want.get(k, 0.0), 1.0 - exp(-d * (60.0 if fast else 13.0))); mf.set_blend_shape_value(i, _w[k])
	_hands(d); fing.step(d); _sway(d); _shadow(d)
	var hb := (skel.global_transform.basis * bone("head").basis).orthonormalized(); face.set_shader_parameter("hf", -hb.z); face.set_shader_parameter("hr", hb.x)

func hand_size() -> float: return 1.0
func bone(n: String) -> Transform3D: return skel.get_bone_global_pose(_ix[n])

## Coat tails ride on the thighs, the bag swings from the shoulder.
func _sway(_d: float) -> void:
	for s in ["r", "l"]:
		var th := skel.get_bone_pose_rotation(_ix["th_" + s]).get_euler(); var fw := maxf(0.0, th.x); var bk := minf(0.0, th.x)
		skel.set_bone_pose_rotation(_ix["cf1_" + s], Quaternion.from_euler(Vector3(fw * .62 + bk * .10, 0, th.z * .5))); skel.set_bone_pose_rotation(_ix["cb1_" + s], Quaternion.from_euler(Vector3(bk * .62 + fw * .08, 0, th.z * .5)))

func _shadow(d: float) -> void:
	var g := skel.global_transform; var A := []; var B := []
	for c in [["ua_r", "fa_r", .052, 1], ["fa_r", "ha_r", .044, 1], ["ua_l", "fa_l", .052, 2], ["fa_l", "ha_l", .044, 2], ["th_r", "sh_r", .070, 3], ["th_l", "sh_l", .070, 4]]:
		var a: Vector3 = g * bone(c[0]).origin; var b: Vector3 = g * bone(c[1]).origin; A.append(Vector4(a.x, a.y, a.z, c[2])); B.append(Vector4(b.x, b.y, b.z, c[3]))
	var h: Vector3 = g * (bone("head") * Vector3(0, .125, -.01)); A.append(Vector4(h.x, h.y, h.z, .115)); B.append(Vector4(h.x, h.y + .01, h.z, 9)); A.append(Vector4.ZERO); B.append(Vector4.ZERO)
	cloth.set_shader_parameter("cap_a", A); cloth.set_shader_parameter("cap_b", B)
	var want := Vector3.ZERO; var w := G.world if live else null
	if w and w.inside == null and is_inside_tree():
		var sd: Vector3 = w.dn.sun.global_basis.z; for i in 3: want[i] = 1.0 if w.wall_between(global_position + Vector3(0, [.15, .95, 1.6][i], 0) + sd * .35, global_position + Vector3(0, [.15, .95, 1.6][i], 0) + sd * 70.0) else 0.0
	_sh = _sh.lerp(want, 1.0 - exp(-d * 9.0)); for m in [cloth, face, hair]: m.set_shader_parameter("sh3", _sh); m.set_shader_parameter("y0", global_position.y)
