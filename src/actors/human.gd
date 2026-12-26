class_name Human
extends Node3D
## An anime-styled person assembled from the parts in assets/people. Faces -Z.

enum {HIPS, SPINE, CHEST, NECK, HEAD, UA_R, FA_R, HA_R, UA_L, FA_L, HA_L, TH_R, SH_R, FT_R, TH_L, SH_L, FT_L, CL_R, CL_L, F1_R, F2_R, T1_R, T2_R, F1_L, F2_L, T1_L, T2_L, TO_R, TO_L}
const BN := ["hips", "spine", "chest", "neck", "head", "ua_r", "fa_r", "ha_r", "ua_l", "fa_l", "ha_l", "th_r", "sh_r", "ft_r", "th_l", "sh_l", "ft_l",
	"cl_r", "cl_l", "f1_r", "f2_r", "t1_r", "t2_r", "f1_l", "f2_l", "t1_l", "t2_l", "to_r", "to_l"]
const PAR := [-1, 0, 1, 2, 3, 17, 5, 6, 18, 8, 9, 0, 11, 12, 0, 14, 15, 2, 2, 7, 19, 7, 21, 10, 23, 10, 25, 13, 16]

static var _lib: AnimationLibrary
var look := {}
var skel: Skeleton3D
var mi: MeshInstance3D
var ap: AnimationPlayer
var face: ShaderMaterial
var body: ShaderMaterial
var lod := 0
var cur := ""
var held: Node3D
var hand: BoneAttachment3D
var _blink := 1.0
var _talk := 0.0
var mood := 0.0
var rng := RandomNumberGenerator.new()
var flex: Flex # reactions laid over the clips

static func make(l: Dictionary, detail := 0) -> Human:
	var h: Human = load("res://src/actors/hero.gd").new() if l.get("hero", false) else Human.new()
	h.lod = detail
	h.build(l)
	return h

func build(l: Dictionary) -> void:
	look = l.duplicate()
	if skel:
		_dress()
		return
	skel = Skeleton3D.new(); skel.name = "S"
	add_child(skel)
	for i in BN.size():
		skel.add_bone(BN[i])
		if PAR[i] >= 0: skel.set_bone_parent(i, PAR[i])
	mi = MeshInstance3D.new(); mi.name = "M"
	skel.add_child(mi)
	face = ShaderMaterial.new(); face.shader = Mats.shader("face")
	body = ShaderMaterial.new(); body.shader = Mats.shader("person"); body.set_shader_parameter("cloth", People.cloth())
	if lod == 0: face.next_pass = Mats.line(1.0); body.next_pass = Mats.line(1.0)
	mi.skeleton = NodePath("..")
	mi.extra_cull_margin = 1.0
	_dress()
	hand = BoneAttachment3D.new(); skel.add_child(hand); hand.bone_idx = HA_R
	ap = AnimationPlayer.new(); add_child(ap)
	if not _lib: _lib = Anims.library()
	ap.add_animation_library("", _lib)
	ap.playback_default_blend_time = 0.18
	rng.randomize()
	play("idle")

func _dress() -> void:
	var r := People.rest(look.sex)
	for i in BN.size():
		var p := Vector3(r[i][0], r[i][1], r[i][2]); var q: Array = r[PAR[i]] if PAR[i] >= 0 else [0, 0, 0]
		skel.set_bone_rest(i, Transform3D(Basis(), p - Vector3(q[0], q[1], q[2]))); skel.set_bone_pose_position(i, p - Vector3(q[0], q[1], q[2]))
	for b in [HA_R, HA_L]: skel.set_bone_pose_scale(b, Vector3.ONE * (.92 if look.sex == 0 else .88))
	# grown-up proportions: a smaller head on a shorter neck, sloping shoulders
	skel.set_bone_pose_scale(HEAD, Vector3.ONE * .91); skel.set_bone_pose_position(HEAD, skel.get_bone_pose_position(HEAD) + Vector3(0, -.030, -.004)); skel.set_bone_pose_position(NECK, skel.get_bone_pose_position(NECK) + Vector3(0, -.012, 0))
	for b in [CL_R, CL_L]: skel.set_bone_pose_position(b, skel.get_bone_pose_position(b) + Vector3(0, -.008, 0))
	for b in [UA_R, UA_L]: skel.set_bone_pose_position(b, skel.get_bone_pose_position(b) * Vector3(.90, 1, 1))
	mi.mesh = People.mesh(look, lod)
	mi.skin = People.skin(look.sex)
	for i in mi.mesh.get_surface_count(): mi.set_surface_override_material(i, face if i == mi.mesh.get_surface_count() - 1 else body)
	body.set_shader_parameter("pal", People.palette(look))
	_style_face(); _scale()

func _scale() -> void:
	scale = Vector3.ONE * lerpf(0.93, 1.07, look.height)

func loosen() -> Flex:
	if flex == null: flex = Flex.new(); flex.h = self; skel.add_child(flex)
	return flex

func play(a: String, speed := 1.0, restart := false) -> void:
	if not ap.has_animation(a): return
	if cur == a and not restart and ap.is_playing():
		ap.speed_scale = speed
		return
	var ph := ap.current_animation_position / maxf(ap.current_animation_length, .01) if stride(cur) and stride(a) and ap.is_playing() else -1.0
	cur = a
	if restart: ap.stop(true)
	ap.play(a, .22 if ph >= 0.0 else -1.0)
	if ph >= 0.0: ap.seek(ph * ap.current_animation_length) # keep the same foot forward when the pace changes
	ap.speed_scale = speed

static func stride(a: String) -> bool: return a.begins_with("walk") or a in ["run", "sprint", "sneak"]

func hold(kind: String) -> void:
	if held: held.queue_free(); held = null
	if kind == "": return
	held = Props.held(kind)
	hand.add_child(held)
	held.position = Vector3(0, -0.085, -0.01)

func talk(t: float) -> void: _talk = maxf(_talk, t)

func emote(m: float) -> void:
	mood = m
	face.set_shader_parameter("mouth_curve", m)
	face.set_shader_parameter("brow_tilt", (0.0 if m > -0.3 else 0.25) + [0.0, 0.0, 0.0, 0.35, -0.35][look.brow])

func _process(d: float) -> void:
	if lod > 0 and not visible: return
	_blink -= d
	if _blink < 0.0: _blink = rng.randf_range(1.5, 5.0)
	var b := 1.0 - absf(_blink - 0.08) / 0.08 if _blink < 0.16 else 0.0
	face.set_shader_parameter("blink", clampf(b, 0.0, 1.0))
	if _talk > 0.0:
		_talk -= d
		face.set_shader_parameter("mouth_open", (0.35 + 0.35 * sin(Time.get_ticks_msec() * 0.024)) * (0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.011)) if _talk > 0.0 else 0.0)

func _style_face() -> void:
	var e: Array = Look.EYE_P[look.eyes]
	var fem: bool = look.sex == 1
	var f := {
		skin = Color(Look.SKINS[look.skin]), iris = Color(Look.EYES[look.eye_col]), brow_col = Color(Look.HAIRS[look.hair_col]).darkened(0.3),
		eye_w = e[0] * (.84 if fem else .76), eye_h = e[1] * (.70 if fem else .56), slant = e[2] + (0.0 if fem else 0.05), lash = e[3] * (1.1 if fem else 0.35), brow_y = .0205 if fem else .0185,
		brow_t = [0.0026, 0.0036, 0.0017, 0.0032, 0.0025][look.brow] * (0.75 if fem else 1.15), brow_tilt = [0.0, 0.0, 0.0, 0.35, -0.35][look.brow],
		mouth_w = lerpf(0.0145, 0.024, look.mouth), mouth_curve = mood,
		freckles = 1.0 if look.detail == 1 else 0.0, scar = 1.0 if look.detail == 2 else 0.0, bags = 1.0 if look.detail == 3 else 0.0, bruise = 1.0 if look.detail == 4 else 0.0,
		hair_paint = 0.0, hair_col = Color(Look.HAIRS[look.hair_col]).darkened(.12),
		stubble = [0.0, 0.75, 0.3, 0.6, 0.15][look.beard],
		lipstick = [0.0, 0.85, 0.0, 0.95, 1.0][look.makeup], eyeshadow = [0.0, 0.0, 0.8, 0.9, 1.0][look.makeup],
		lip = [Color("a04048"), Color("b8434d"), Color("a04048"), Color("c4203c"), Color("2a1020")][look.makeup],
		shadow_col = [Color.BLACK, Color.BLACK, Color("8a4fa8"), Color("c06a4a"), Color("1a1020")][look.makeup]}
	for k in f: face.set_shader_parameter(k, f[k])
