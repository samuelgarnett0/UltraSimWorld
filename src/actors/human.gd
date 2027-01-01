class_name Human
extends Node3D
## An anime-styled person assembled from the parts in assets/people. Faces -Z.

enum {HIPS, SPINE, CHEST, NECK, HEAD, UA_R, FA_R, HA_R, UA_L, FA_L, HA_L, TH_R, SH_R, FT_R, TH_L, SH_L, FT_L, CL_R, CL_L, F1_R, F2_R, T1_R, T2_R, F1_L, F2_L, T1_L, T2_L, TO_R, TO_L}
const BN := ["hips", "spine", "chest", "neck", "head", "ua_r", "fa_r", "ha_r", "ua_l", "fa_l", "ha_l", "th_r", "sh_r", "ft_r", "th_l", "sh_l", "ft_l",
	"cl_r", "cl_l", "f1_r", "f2_r", "t1_r", "t2_r", "f1_l", "f2_l", "t1_l", "t2_l", "to_r", "to_l",
	"h1_r", "h2_r", "h3_r", "i1_r", "i2_r", "i3_r", "m1_r", "m2_r", "m3_r", "n1_r", "n2_r", "n3_r", "p1_r", "p2_r", "p3_r", "h1_l", "h2_l", "h3_l", "i1_l", "i2_l", "i3_l", "m1_l", "m2_l", "m3_l", "n1_l", "n2_l", "n3_l", "p1_l", "p2_l", "p3_l"] # f and t only carry the clips; the fingers themselves are the last thirty
const PAR := [-1, 0, 1, 2, 3, 17, 5, 6, 18, 8, 9, 0, 11, 12, 0, 14, 15, 2, 2, 7, 19, 7, 21, 10, 23, 10, 25, 13, 16,
	7, 29, 30, 7, 32, 33, 7, 35, 36, 7, 38, 39, 7, 41, 42, 10, 44, 45, 10, 47, 48, 10, 50, 51, 10, 53, 54, 10, 56, 57]
var fing: Fingers

static var _lib: AnimationLibrary
var look := {}
var skel: Skeleton3D
var mi: MeshInstance3D
var mh: MeshInstance3D # the close-up head, only on portraits and cutscenes
var ap: AnimationPlayer
var face: ShaderMaterial
var body: ShaderMaterial
var swing := Swing.new()
var lod := 0
var cur := ""
var held: Node3D
var hand: BoneAttachment3D
var _blink := 1.0
var _talk := 0.0
var mood := 0.0
var rng := RandomNumberGenerator.new()
var flex: Flex # reactions laid over the clips
var stand := "stand_a" # how this one stands when there is nothing to do
var _ft := randf() * .05
var _pk := Vector2.ONE # zero while a hand is in a pocket

static var _shade: QuadMesh
static func footshade(n: Node3D) -> MeshInstance3D: ## the patch of shade somebody stands in
	if _shade == null: _shade = QuadMesh.new(); _shade.size = Vector2(.74, .62); _shade.orientation = PlaneMesh.FACE_Y; _shade.material = Mats.named("footshade")
	var m := MeshInstance3D.new(); m.mesh = _shade; m.position = Vector3(0, .012, .02); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visibility_range_end = 26.0; n.add_child(m); return m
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
	face = ShaderMaterial.new(); face.shader = Mats.shader("folk"); face.set_shader_parameter("marks", load("res://assets/people/folk_face.png")); face.set_shader_parameter("eyes", load("res://assets/people/folk_eyes.png")); face.set_shader_parameter("shade_map", load("res://assets/people/folk_shade.png")); face.set_shader_parameter("fringe_map", load("res://assets/people/folk_fringe.png"))
	body = ShaderMaterial.new(); body.shader = Mats.shader("person"); body.set_shader_parameter("cloth", People.cloth()); body.set_shader_parameter("wear", People.wear_art())
	if lod == 0: mh = MeshInstance3D.new(); mh.name = "F"; skel.add_child(mh); mh.skeleton = NodePath(".."); mh.extra_cull_margin = 1.0; mh.material_override = face
	mi.skeleton = NodePath("..")
	mi.extra_cull_margin = 1.0
	_dress(); fing = Fingers.new(skel)
	hand = BoneAttachment3D.new(); skel.add_child(hand); hand.bone_idx = HA_R
	ap = AnimationPlayer.new(); add_child(ap)
	if not _lib: _lib = Anims.library()
	ap.add_animation_library("", _lib); ap.add_animation_library("own", own_())
	ap.playback_default_blend_time = 0.18
	rng.randomize()
	play("idle")

func _dress() -> void:
	var r := People.rest(look.sex)
	for i in BN.size():
		var p := Vector3(r[i][0], r[i][1], r[i][2]); var q: Array = r[PAR[i]] if PAR[i] >= 0 else [0, 0, 0]
		skel.set_bone_rest(i, Transform3D(Basis(), p - Vector3(q[0], q[1], q[2]))); skel.set_bone_pose_position(i, p - Vector3(q[0], q[1], q[2]))
	for b in [HA_R, HA_L]: skel.set_bone_pose_scale(b, Vector3.ONE * hand_size())
	# grown-up proportions: a smaller head on a shorter neck, sloping shoulders
	skel.set_bone_pose_scale(HEAD, Vector3.ONE * 1.02); skel.set_bone_pose_position(HEAD, skel.get_bone_pose_position(HEAD) + Vector3(0, -.039, -.004)); skel.set_bone_pose_position(NECK, skel.get_bone_pose_position(NECK) + Vector3(0, -.012, 0))
	for b in [CL_R, CL_L]: skel.set_bone_pose_position(b, skel.get_bone_pose_position(b) + Vector3(0, -.008, 0))
	for b in [UA_R, UA_L]: skel.set_bone_pose_position(b, skel.get_bone_pose_position(b) * Vector3(1.0 if look.sex == 0 else .93, 1, 1))
	if _near > 0: _back()
	mi.mesh = People.mesh(look, lod)
	mi.skin = People.skin(look.sex, People.figure(look)); stand = _stand()
	if mh: mh.mesh = People.head(look); mh.skin = mi.skin; mh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _caster(People.caster(look), mi.skin)
	for i in mi.mesh.get_surface_count(): mi.set_surface_override_material(i, face if lod > 0 and i == mi.mesh.get_surface_count() - 1 else body)
	body.set_shader_parameter("pal", People.palette(look)); body.set_shader_parameter("capped", 1.0 if look.hat > 0 else 0.0)
	body.set_shader_parameter("sock", Color(look.sock[0]) if look.has("sock") else Color(1, 1, 1, 0)); if look.has("sock"): body.set_shader_parameter("sock_top", Color(look.sock[1]))
	if look.top is int and look.top == 10: body.set_shader_parameter("num", float(look.get("num", 2 + absi(hash(str(look.get("hair", 0)) + str(look.get("skin", 0)) + str(look.top_col))) % 21))); body.set_shader_parameter("num_col", Color(look.get("num_col", "f4f4f0")))
	for q in [["top_pat", "top_print"], ["leg_pat", "leg_print"]]: var pt: Array = look.get(q[0], [0, 1.0, "ffffff"]); body.set_shader_parameter(q[0], Vector2(pt[0], pt[1])); body.set_shader_parameter(q[1], Color(pt[2])) # [kind, size, colour]
	_style_face(); _scale()

var ms: MeshInstance3D # throws the shadow
func _caster(m: Mesh, sk: Skin) -> void:
	if ms == null: ms = MeshInstance3D.new(); ms.name = "C"; ms.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; ms.visibility_range_end = 42.0; ms.extra_cull_margin = 1.0; skel.add_child(ms); ms.skeleton = NodePath("..")
	ms.mesh = m; ms.skin = sk
func studio(k: Vector3) -> void: ## portraits: light from a fixed side
	for m in ([face, body] if not self is Hero else [face, body, self.hair] + self.lows + self.ups): m.set_shader_parameter("own_key", k.normalized())
func _scale() -> void:
	scale = Vector3.ONE * (lerpf(0.93, 1.07, look.height) if look.get("hero", false) else lerpf(.96, 1.085, look.height))

func loosen() -> Flex:
	if flex == null: flex = Flex.new(); flex.h = self; skel.add_child(flex)
	return flex

func _clip(a: String) -> String:
	if held == null and a == "talk" and randf() < .55: return "talk2" # not everybody makes a point the same way
	if held == null and a == "sad" and randf() < .35: return "neck"
	if look.get("hero", false) and look.sex == 1: # she carries herself her own way
		if a == "walk": return "walk_f"
		if a == "idle2": return "stand_i"
		if a == "idle" and held: return "stand_h"
	return a if a != "idle" else ("stand_a" if held else stand)
func _stand() -> String:
	var k := posmod(hash([look.voice, look.hair, look.skin, snappedf(look.height, .01), 7]), 12)
	if look.get("old", false): return ["stand_c", "stand_a", "stand_e", "stand_c"][k % 4]
	return ["stand_b", "stand_a", "stand_f", "stand_g", "stand_b", "stand_a", "stand_d", "stand_g", "stand_c", "stand_f", "stand_a", "stand_b"][k] if look.sex == 0 else ["stand_d", "stand_a", "stand_e", "stand_f", "stand_a", "stand_e", "stand_d", "stand_b", "stand_a", "stand_e", "stand_f", "stand_a"][k]
## Hands go in and out of pockets for real: see Pockets.
var pock: Pockets
var shut := 0.0 # eyes closed, and kept closed
func skins() -> Array: return [body, face] if self is Hero else [body]
func _hands(d: float) -> void:
	var on := ap.is_playing() and held == null; var want: Array = Pockets.inside(ap.current_animation.trim_prefix("own/"), ap.current_animation_position) if ap.current_animation != &"" and ap.is_playing() else [false, false]
	if not on: want = [false, want[1]] # that hand is busy
	if flex and flex.load_ != Vector2.ZERO: want = [want[0] and flex.load_.x <= 0.0, want[1] and flex.load_.y <= 0.0] # so is one with a bag or a basket in it
	if pock == null:
		if not want[0] and not want[1]: return
		pock = Pockets.of(self)
	elif flex and pock.get_index() < flex.get_index(): skel.move_child(pock, -1)
	for i in 2:
		var was := pock.p[i]; pock.p[i] = move_toward(was, 1.0 if want[i] else 0.0, d / (.62 if want[i] else .36))
	if pock.hold != Vector2.ZERO: _pk = Vector2.ZERO
	pock.active = pock.hold != Vector2.ZERO or pock.p != Vector2.ZERO or _pk == Vector2.ZERO; _pk = Vector2.ZERO if pock.p != Vector2.ZERO else Vector2.ONE
## Put a hand on something and keep it there: grasp(0, leaf, local point, local normal, 1.0). k 0 lets go.
func grasp(i: int, n: Node3D, at := Vector3.ZERO, nor := Vector3.FORWARD, k := 1.0) -> void:
	if pock == null: pock = Pockets.of(self)
	pock.grab[i] = [n, at, nor]; pock.hold[i] = k; pock.active = true
func _restand() -> void: if cur == "idle" and ap.current_animation != _clip("idle"): play("idle", ap.speed_scale, true)
## A one-off movement worked out for this very spot. It lives in this person's own shelf, not the shared one.
## Two pages, used turn about and written over: a shelf that grows while somebody's using it leaves the engine reading memory that has moved.
static func own_() -> AnimationLibrary: var L := AnimationLibrary.new(); L.add_animation("over", Animation.new()); L.add_animation("over2", Animation.new()); return L
func once(_n: String, a: Animation) -> void:
	var n := "over2" if ap.current_animation == &"own/over" else "over"; var o := ap.get_animation("own/" + n); o.clear(); o.length = a.length; o.loop_mode = a.loop_mode; o.step = a.step; for i in a.get_track_count(): a.copy_track(i, o)
	cur = "own/" + n; ap.play(cur, .10); ap.seek(0.0); ap.speed_scale = 1.0
func hand_size() -> float: return 1.0
func play(a: String, speed := 1.0, restart := false) -> void:
	if a == "guard" and fing and fing.grip in ["bat", "crowbar", "baton"]: a = "guardw"
	if not ap.has_animation(a): return
	if a == "read" and held == null and is_inside_tree(): hold.call_deferred("novel")
	elif held is Tome and a != "read": hold.call_deferred("")
	if cur == a and not restart and ap.is_playing():
		ap.speed_scale = speed
		return
	var ph := ap.current_animation_position / maxf(ap.current_animation_length, .01) if stride(cur) and stride(a) and ap.is_playing() else -1.0
	cur = a
	if restart: ap.stop(true)
	ap.play(_clip(a), .22 if ph >= 0.0 else (.35 if a == "idle" else -1.0))
	if a in ["idle", "chatsit", "dine", "serve", "talk", "foldarms", "lean", "listen", "read", "tea", "dance", "cheer", "type", "sit"] and not restart and (a == "idle" or not look.get("hero", false)): ap.seek(rng.randf() * ap.current_animation_length) # nobody breathes in time with anybody else
	if ph >= 0.0: ap.seek(ph * ap.current_animation_length) # keep the same foot forward when the pace changes
	ap.speed_scale = speed

## Walk, jog, run or sprint: whichever a real person would use at this speed, with the feet matched to the ground covered.
func go(v: float, walk := "walk") -> void:
	var k := .14 # a little stickiness so it never flickers between two
	if v < 2.15 + (k if cur == walk else -k if cur == "jog" else 0.0): var g: Dictionary = Anims.GAITS.get(walk, Anims.GAITS.walk); play(walk, v * float(Anims.LIST[walk][0]) / float(g.d))
	elif v < 4.0 + (k if cur == "jog" else -k if cur == "run" else 0.0): play("jog", v / 3.0)
	elif v < 5.7 + (k if cur == "run" else -k if cur == "sprint" else 0.0): play("run", v / 4.70)
	else: play("sprint", v / 6.50)

static func stride(a: String) -> bool: return a.begins_with("walk") or a in ["jog", "run", "sprint", "sneak"]

var slung := false
func hold(kind: String) -> void:
	if held: held.queue_free(); held = null
	if cur == "idle" and ap: _restand.call_deferred()
	if fing: fing.grip = kind
	if kind in ["basket", "bag"]: slung = true; Carry.on(self).show_("basket:%d" % (3 + hash(get_instance_id()) % 6) if kind == "basket" else "bags:costless"); return # hangs by its own weight
	if slung: slung = false; Carry.off(self)
	if kind == "": return
	if kind == "novel": held = Tome.make(self); add_child(held); return
	if kind == "mug": held = Brew.make(); hand.add_child(held); return
	if kind == "phone" and look.get("hero", false) and int(G.s.phone) == 0: held = Handset.pebble(); hand.add_child(held); held.transform = Handset.brick_at(); if fing: fing.grip = "brick"
	if held: return
	held = Props.held(kind)
	hand.add_child(held); var at: Variant = Fingers.place(kind); if at != null: held.transform = at if look.get("hero", false) else (at as Transform3D).scaled(Vector3.ONE * (.964 if look.sex == 0 else .88)); return
	held.position = Vector3(-.027 if kind in ["bat", "crowbar", "knife", "baton", "spade", "axe"] else 0.0, -0.085, -0.01); held.rotation.x = {"handset": .55, "phone": .78}.get(kind, 0.0)

## Something slung across the body.
var worn: BoneAttachment3D
func wear(kind: String) -> void:
	if worn: worn.queue_free(); worn = null
	if kind == "": return
	worn = BoneAttachment3D.new(); skel.add_child(worn); worn.bone_idx = 1; var m := Props.held(kind); worn.add_child(m)
func talk(t: float) -> void: _talk = maxf(_talk, t)

func emote(m: float) -> void: mood = m; feel = "rest" if absf(m) < .2 else ("smile" if m > 0 else "sad")
func express(k: String) -> void: feel = k if MOODS.has(k) else "rest"
const MOODS := {rest = {}, smile = {smile = .85}, joy = {joy = .9}, sad = {sad = .85}, angry = {angry = .9}, hurt = {angry = .5, blink = .8, A = .35}, shock = {O = .7}}
var feel := "rest"
var warmth: float = [0.0, .16, .28, .38, .22].pick_random()
var _w := {}
var _vis := 0.0

## Someone who comes close is redrawn with full detail and a face that moves, put together out of the way on another thread.
const NEAR := 6.0
const NEAR_MAX := 3
static var closeups := 0
var close_ok := true
var _near := 0 # 0 far, 1 being made, 2 close
var _nt := randf() * .5
var _far: Mesh
var _got := []
var _task := -1
## Nobody blocks the view: a passer-by right up against the lens is not drawn, though their shadow still is.
static var lens := Vector3.INF
static var spoken: Human = null # the one being talked to is always drawn
static var all: Array[Human] = []
func _enter_tree() -> void: all.append(self)
var veiled := false
func _veil() -> void:
	var g := global_position; var v := self != spoken and lens != Vector3.INF and absf(lens.y - g.y - 1.0) < 1.3 and Vector2(lens.x - g.x, lens.z - g.z).length_squared() < (1.32 if veiled else 1.0)
	if v == veiled: return
	veiled = v; mi.visible = not v
	for n: Node3D in [mh, held, worn]: if is_instance_valid(n): n.visible = not v

func _closer(d: float) -> void:
	_nt -= d
	if _task >= 0 and WorkerThreadPool.is_task_completed(_task):
		WorkerThreadPool.wait_for_task_completion(_task); _task = -1
		if _near == 1 and _got.size() == 2 and _got[0] == look: _near = 2; _far = mi.mesh; var m: Array = _got[1]; mi.mesh = m[0]; mi.set_surface_override_material(0, body); mh = MeshInstance3D.new(); mh.name = "F"; skel.add_child(mh); mh.skeleton = NodePath(".."); mh.extra_cull_margin = 1.0; mh.material_override = face; mh.mesh = m[1]; mh.skin = mi.skin; mh.cast_shadow = mi.cast_shadow; mh.visible = not veiled; face.set_shader_parameter("blink", 0.0)
		elif _near == 1: _near = 0; closeups -= 1
		_got = []
	if _nt > 0.0: return
	_nt = .35; var cam := get_viewport().get_camera_3d(); var far := cam.global_position.distance_to(global_position + Vector3(0, 1.2, 0)) if cam and is_visible_in_tree() else 99.0
	if _near == 0 and far < NEAR and closeups < NEAR_MAX and _task < 0:
		_near = 1; closeups += 1; var l := look.duplicate(true); var got := _got
		_task = WorkerThreadPool.add_task(func() -> void: var a := People.mesh(l, 0, true); var b := People.head(l); got.append_array([l, [a, b]]))
	elif _near == 2 and far > NEAR + 2.5: _back()
func _back() -> void: # plain version again
	if _near == 2: mi.mesh = _far; _far = null; mh.queue_free(); mh = null; _w.clear(); face.set_shader_parameter("hf", Vector3.ZERO); for i in mi.mesh.get_surface_count(): mi.set_surface_override_material(i, face if i == mi.mesh.get_surface_count() - 1 else body)
	if _near > 0: closeups -= 1
	_near = 0
func _exit_tree() -> void:
	all.erase(self)
	if _task >= 0: WorkerThreadPool.wait_for_task_completion(_task); _task = -1; _got = []
	_back()

func _process(d: float) -> void:
	if lod > 0 and close_ok: _closer(d)
	if lod > 0 and not visible: return
	if lod > 0: _veil()
	_hands(d); _ft -= d; if _ft <= 0.0 or mh != null or lod == 0: fing.ease_ = 1.0 if held == null and (cur == "idle" or cur == "idle2" or stride(cur)) else 0.0; fing.step(maxf(d, .05 - _ft) if _ft <= 0.0 else d); _ft = .05
	_blink -= d
	if _blink < 0.0: _blink = rng.randf_range(1.5, 5.0) if rng.randf() > .15 else .3
	var b := maxf(shut, 1.0 - absf(_blink - 0.075) / 0.075 if _blink < 0.15 else 0.0)
	if mh != null or lod == 0: body.set_shader_parameter("swing", swing.step(d, self, skel.global_transform * skel.get_bone_global_pose(0).origin, lod > 0 and G.world != null and G.world.inside == null))
	if mh == null: face.set_shader_parameter("blink", b); return
	face.set_shader_parameter("hf", -(skel.global_transform.basis * skel.get_bone_global_pose(HEAD).basis).orthonormalized().z)
	var want: Dictionary = MOODS[feel].duplicate(); want.blink = maxf(want.get("blink", 0.0), b); var own: float = [0.0, 0.0, 0.0, .20, -.22][look.brow]; if own > 0: want.angry = maxf(want.get("angry", 0.0), own)
	elif own < 0: want.sad = maxf(want.get("sad", 0.0), -own)
	if feel == "rest" and own <= 0.0: want.smile = warmth # most people wear a pleasant enough face
	if look.eyes in [2, 5]: want.blink = maxf(want.blink, .16)
	if _talk > 0.0: # lips
		_talk -= d; _vis += d * 9.0; for k in ["smile", "joy", "sad"]: if want.has(k): want[k] *= .5
		want[["A", "O", "A", "A", "O"][int(_vis) % 5]] = .30 + .40 * absf(sin(_vis * PI))
	for i in People.man.feel.size():
		var k: String = People.man.feel[i]; _w[k] = lerpf(_w.get(k, 0.0), want.get(k, 0.0), 1.0 - exp(-d * (60.0 if k == "blink" else 13.0))); mh.set_blend_shape_value(i, _w[k])
	face.set_shader_parameter("shut", _w.get("blink", 0.0))
	face.set_shader_parameter("gape", maxf(maxf(_w.get("A", 0.0), _w.get("O", 0.0)), maxf(_w.get("joy", 0.0), maxf(_w.get("smile", 0.0), _w.get("sad", 0.0)) * .5)))

func _style_face() -> void:
	var fem: bool = look.sex == 1; var hc := Look.hair_of(look); var sk := Look.skin_of(look); var old: float = 1.0 if look.get("old", false) else 0.0
	var f := {skin = sk, iris = Color(Look.EYES[look.eye_col]), brow_col = hc.darkened(.34).lerp(Color("2a1f1c"), .25 if old == 0.0 else 0.0), hair_col = hc.darkened(.12), age = maxf(old * .85, float(look.get("years", 0.0))), brow_t = 1.0 if fem else 2.4,
		freckles = 1.0 if look.detail == 1 else 0.0, scar = 1.0 if look.detail == 2 else 0.0, bruise = 1.0 if look.detail == 4 else 0.0, buzz = .85 if look.hair == 1 else 0.0,
		flip = 1.0 if look.get("flip", false) else 0.0, stubble = 0.0 if fem else [0.0, 0.9, 0.35, 0.7, 0.2][look.beard], lipstick = [0.0, 0.75, 0.0, 0.85, 1.0][look.makeup], eyeshadow = [0.0, 0.0, 0.8, 0.9, 1.0][look.makeup],
		shades = Vector2(look.hair + (24 if fem else 0) if look.hair > 1 and look.hat != 6 else -1, 48 + look.hat + (8 if fem else 0) if look.hat > 0 else -1), lip = [Color("a04048"), Color("b8434d"), Color("a04048"), Color("c4203c"), Color("2a1020")][look.makeup], shadow_col = [Color.BLACK, Color.BLACK, Color("8a4fa8"), Color("c06a4a"), Color("1a1020")][look.makeup]}
	for k in f: face.set_shader_parameter(k, f[k])
