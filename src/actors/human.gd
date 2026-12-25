class_name Human
extends Node3D
## Procedurally sculpted, skinned, cel-shaded person. Faces -Z.

enum {HIPS, SPINE, CHEST, NECK, HEAD, UA_R, FA_R, HA_R, UA_L, FA_L, HA_L, TH_R, SH_R, FT_R, TH_L, SH_L, FT_L}
const BN := ["hips", "spine", "chest", "neck", "head", "ua_r", "fa_r", "ha_r", "ua_l", "fa_l", "ha_l", "th_r", "sh_r", "ft_r", "th_l", "sh_l", "ft_l"]
const PAR := [-1, 0, 1, 2, 3, 2, 5, 6, 2, 8, 9, 0, 11, 12, 0, 14, 15]
const HC := Vector3(0, 1.672, 0.002)
const HE := Vector3(0.0785, 0.122, 0.0985)
const NONE := Color(0, 0, 0, 0)

static var _lib: AnimationLibrary
var look := {}
var skel: Skeleton3D
var mi: MeshInstance3D
var ap: AnimationPlayer
var face: ShaderMaterial
var lod := 0
var cur := ""
var held: Node3D
var hand: BoneAttachment3D
var _blink := 1.0
var _talk := 0.0
var mood := 0.0
var rng := RandomNumberGenerator.new()

static func make(l: Dictionary, detail := 0) -> Human:
	var h := Human.new()
	h.lod = detail
	h.build(l)
	return h

func build(l: Dictionary) -> void:
	look = l.duplicate()
	if skel:
		mi.mesh = _mesh()
		_style_face(); _scale()
		return
	skel = Skeleton3D.new(); skel.name = "S"
	add_child(skel)
	var pos := [Vector3(0, .95, 0), Vector3(0, 1.08, 0), Vector3(0, 1.25, 0), Vector3(0, 1.475, .008), Vector3(0, 1.56, 0),
		Vector3(.185, 1.415, 0), Vector3(.2, 1.145, 0), Vector3(.205, .905, 0), Vector3(-.185, 1.415, 0), Vector3(-.2, 1.145, 0), Vector3(-.205, .905, 0),
		Vector3(.09, .92, 0), Vector3(.095, .5, 0), Vector3(.097, .085, .01), Vector3(-.09, .92, 0), Vector3(-.095, .5, 0), Vector3(-.097, .085, .01)]
	for i in BN.size():
		skel.add_bone(BN[i])
		if PAR[i] >= 0: skel.set_bone_parent(i, PAR[i])
		skel.set_bone_rest(i, Transform3D(Basis(), pos[i] - (pos[PAR[i]] if PAR[i] >= 0 else Vector3.ZERO)))
	skel.reset_bone_poses()
	mi = MeshInstance3D.new(); mi.name = "M"
	skel.add_child(mi)
	face = ShaderMaterial.new(); face.shader = Mats.shader("face")
	if lod == 0: face.next_pass = Mats.ink(0.0042)
	mi.mesh = _mesh()
	mi.skin = skel.create_skin_from_rest_transforms()
	mi.skeleton = NodePath("..")
	mi.extra_cull_margin = 1.0
	hand = BoneAttachment3D.new(); skel.add_child(hand); hand.bone_idx = HA_R
	ap = AnimationPlayer.new(); add_child(ap)
	if not _lib: _lib = Anims.library()
	ap.add_animation_library("", _lib)
	ap.playback_default_blend_time = 0.18
	_style_face(); _scale()
	rng.randomize()
	play("idle")

func _scale() -> void:
	scale = Vector3.ONE * lerpf(0.93, 1.07, look.height)

func play(a: String, speed := 1.0, restart := false) -> void:
	if not ap.has_animation(a): return
	if cur == a and not restart and ap.is_playing():
		ap.speed_scale = speed
		return
	cur = a
	if restart: ap.stop(true)
	ap.play(a)
	ap.speed_scale = speed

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
		eye_w = e[0] * (1.04 if fem else 0.98), eye_h = e[1] * (1.1 if fem else 0.96), slant = e[2], lash = e[3] * (1.5 if fem else 0.7),
		brow_t = [0.0026, 0.0040, 0.0015, 0.0032, 0.0025][look.brow] * (0.8 if fem else 1.1), brow_tilt = [0.0, 0.0, 0.0, 0.35, -0.35][look.brow],
		mouth_w = lerpf(0.0135, 0.022, look.mouth), mouth_curve = mood,
		freckles = 1.0 if look.detail == 1 else 0.0, scar = 1.0 if look.detail == 2 else 0.0, bags = 1.0 if look.detail == 3 else 0.0, bruise = 1.0 if look.detail == 4 else 0.0,
		hair_paint = 0.0 if look.hair == 0 else (0.62 if look.hair in [3, 13, 14, 17] else 1.0), hair_col = Color(Look.HAIRS[look.hair_col]).darkened(.12),
		stubble = [0.0, 0.75, 0.3, 0.6, 0.15][look.beard],
		lipstick = [0.0, 0.85, 0.0, 0.95, 1.0][look.makeup], eyeshadow = [0.0, 0.0, 0.8, 0.9, 1.0][look.makeup],
		lip = [Color("a04048"), Color("b8434d"), Color("a04048"), Color("c4203c"), Color("2a1020")][look.makeup],
		shadow_col = [Color.BLACK, Color.BLACK, Color("8a4fa8"), Color("c06a4a"), Color("1a1020")][look.makeup]}
	for k in f: face.set_shader_parameter(k, f[k])

# ---------------------------------------------------------------- sculpting
func _mesh() -> ArrayMesh:
	var fem: bool = look.sex == 1
	var wt: float = look.weight
	var mu: float = look.muscle
	var n := 16 if lod == 0 else 10
	var skin := Color(Look.SKINS[look.skin])
	var tc := Color(Look.CLOTH[look.top_col])
	var tc2 := Color(Look.CLOTH[look.top_col2])
	var lc := Color(Look.CLOTH[look.legs_col])
	var m := MK.new(true)
	var top: int = look.top
	var legs: int = look.legs
	# --- torso
	var sw := (0.158 if fem else 0.183) + mu * 0.022 + wt * 0.012
	var chz := (0.088 if fem else 0.102) + mu * 0.018 + wt * 0.03
	var wx := (0.102 if fem else 0.128) + wt * 0.075
	var wz := 0.080 + wt * 0.085
	var hx := (0.150 if fem else 0.138) + wt * 0.045
	var hz := (0.108 if fem else 0.098) + wt * 0.045
	var bust := (0.030 + wt * 0.02) if fem else mu * 0.008
	var loose: float = [.012, .024, .018, .008, .026, .004, .02, .022, .012, .016, .018, .014, .004, .045][top]
	var hem: float = [.90, .90, .92, .95, .97, .93, .92, .52, .91, .86, .89, .84, 1.13, .95][top]
	var bare: bool = top == 12
	if bare or top == 5:
		m.kind = 1.0
		m.loft([{c = Vector3(0, 1.0, 0), rx = wx + .004, rz = wz, b = SPINE}, {c = Vector3(0, 1.1, 0), rx = wx, rz = wz, b = SPINE}, {c = Vector3(0, 1.2, 0), rx = wx + .008, rz = wz, b = CHEST, b2 = SPINE, w = .5}], n, func(_i, _j): return skin)
	m.kind = 0.0
	var L := loose
	var tr := []
	var low := []
	if hem < 0.88:
		low = [[hem, hx + L * 1.8 + (0.03 if hem < .7 else 0.0), hz + L * 1.8 + (0.03 if hem < .7 else 0.0)]]
		if hem < .7: low.append([.72, hx + L * 1.6 + .012, hz + L * 1.6 + .012])
	for r in low:
		tr.append({c = Vector3(0, r[0], 0), rx = r[1], rz = r[2], e = .85, br = TH_R, bl = TH_L, b2 = HIPS, w = .55 if r[0] < .7 else .3})
	var prof := [[.90, hx + L, hz + L, 0.0], [.98, lerpf(hx, wx, .35) + L, hz + L * .9, 0.0], [1.08, wx + L, wz + L, 0.0], [1.17, lerpf(wx, sw, .4) + L * .8, lerpf(wz, chz, .6) + L * .8, bust * .35], [1.265, sw * .86 + L * .7, chz + L * .7, bust], [1.33, sw * .95 + L * .5, chz + L * .5, bust * .75], [1.385, sw * .97 + L * .35, chz * .9 + L * .4, bust * .2], [1.424, sw * .86 + L * .3, chz * .76 + L * .3, 0.0], [1.452, sw * .56 + .004, chz * .64, 0.0], [1.480, .064, .062, 0.0]]
	if hem > .9: tr.append({c = Vector3(0, hem, 0), rx = lerpf(hx, wx, clampf((hem - .9) / .18, 0, 1)) + L, rz = lerpf(hz, wz, clampf((hem - .9) / .18, 0, 1)) + L, e = .85, b = HIPS if hem < 1.05 else SPINE})
	for p in prof:
		if p[0] <= hem and hem > .9: continue
		var b := HIPS if p[0] < 1.0 else (SPINE if p[0] < 1.15 else CHEST)
		var b2 := SPINE if p[0] < 1.0 else CHEST
		var w := 1.0 if p[0] < .95 or p[0] > 1.2 else .5
		tr.append({c = Vector3(0, p[0], 0), rx = p[1], rz = p[2], rf = p[2] + p[3], e = .82 if p[0] < 1.42 else .95, b = b, b2 = b2, w = w})
	var tot := tr.size()
	var skinc := skin
	var front := func(j: int) -> float: # 0 at centre front .. 1 at centre back
		var a := TAU * (j + 1.0) / n
		return absf(angle_difference(a, PI * 1.5)) / PI
	m.loft(tr, n, func(i: int, j: int) -> Color:
		var y: float = tr[i].c.y
		var y2: float = tr[mini(i + 1, tot - 1)].c.y
		var f: float = front.call(j)
		var side := absf(f - .5) < 0.07
		match top:
			1, 6: return tc.darkened(.18) if i == 0 else tc
			2: return tc2 if f < .06 else tc
			3: return tc
			4, 7, 9, 13:
				if f < (.13 if top != 13 else .07): return tc2 if top != 9 or y < 1.26 else Color("f4f1ea")
				if top == 13: return tc.darkened(.14) if (i % 2) == 0 else tc
				if top == 4 and i == 0: return tc.darkened(.3)
				return tc
			5: return NONE if y > 1.38 and (f > .0) else tc
			10: return tc2 if side or y2 > 1.45 else tc
			11: return tc if f < .34 or f > .66 else tc2
			12: return tc
		return tc)
	if top == 5: # tank: bare shoulders and straps
		m.kind = 1.0
		m.loft(tr.slice(tot - 5).map(func(r): var q: Dictionary = r.duplicate(); q.rx -= .003; q.rz -= .003; q.erase("rf"); return q), n, func(_i, _j): return skin)
		m.kind = 0.0
	# --- neck
	m.kind = 1.0
	var nk := (0.046 if fem else 0.056) + wt * .012 + mu * .008
	m.loft([{c = Vector3(0, 1.40, .0), rx = nk * 1.7, rz = nk * 1.35, b = CHEST}, {c = Vector3(0, 1.455, .002), rx = nk * 1.25, rz = nk * 1.15, b = CHEST}, {c = Vector3(0, 1.49, .006), rx = nk, rz = nk, b = NECK}, {c = Vector3(0, 1.58, .010), rx = nk * .95, rz = nk, b = NECK, b2 = HEAD, w = .4}], n, func(_i, _j): return skin)
	m.kind = 0.0
	_top_details(m, top, tc, tc2, sw, chz + L, bust, n)
	# --- arms
	var slv: float = [.40, 1.0, 1.0, 1.0, 1.0, 0.0, 1.0, 1.0, .42, 1.0, .48, .36, .2, 1.0][top]
	var ar := (0.036 if fem else 0.044) + mu * .014 + wt * .012
	for s: float in [1.0, -1.0]:
		var ub := UA_R if s > 0 else UA_L
		var fb := FA_R if s > 0 else FA_L
		var hb := HA_R if s > 0 else HA_L
		var ax := (sw + .002) * s
		var arm := [[1.436, ar * .30, 0], [1.424, ar * .74, 0], [1.392, ar * 1.0, 0], [1.31, ar * 1.04 + mu * .006, 0], [1.21, ar * .98, 0], [1.15, ar * .86, 1], [1.10, ar * .92, 2], [1.03, ar * .84, 2], [.95, ar * .64, 2], [.905, ar * .56, 3]]
		var cl := 1.448 - slv * .54
		var mk := func(off: float, lo: float, hi: float) -> Array:
			var o := []
			for a in arm:
				var y: float = a[0]
				if y > hi + .001 or y < lo - .001: continue
				var bb: int = [ub, ub, fb, fb][a[2]]; var b2: int = [ub, fb, fb, hb][a[2]]
				o.append({c = Vector3(ax + s * (1.42 - y) * .035, y, 0), rx = a[1] + off, rz = a[1] * 1.05 + off, b = bb, b2 = b2, w = .5 if a[2] in [1, 3] else 1.0})
			return o
		m.kind = 1.0
		if slv < .95: m.loft(mk.call(0.0, 0.0, 1.5), n - 2, func(_i, _j): return skinc)
		m.kind = 0.0
		if slv > 0.05:
			var o := maxf(loose * .55, .006)
			var rr: Array = mk.call(o, cl, 1.5)
			if slv < .9:
				var last: Dictionary = rr[-1].duplicate(); last.c = Vector3(ax + s * (1.42 - cl) * .035, cl, 0); last.rx = last.rx * 1.06 + .004; last.rz = last.rz * 1.06 + .004
				rr.append(last)
			elif top in [1, 2, 4, 6, 13]:
				var cf: Dictionary = rr[-1].duplicate(); cf.rx += .008; cf.rz += .008; rr[-1] = cf
			var rn := rr.size()
			m.loft(rr, n - 2, func(i: int, j: int) -> Color:
				if top == 13: return tc.darkened(.14) if i % 2 == 0 else tc
				if top == 2 or top == 10:
					var q := absi(j - (0 if s > 0 else (n - 2) / 2))
					if q == 0 or q == n - 3: return tc2
				if i >= rn - 2 and top in [1, 4, 6]: return tc.darkened(.25)
				if top == 3 and i >= rn - 2: return tc.lightened(.1)
				return tc if top != 11 else tc2)
		_hand(m, Vector3(ax + s * .018, .905, 0), s, hb, skin, ar)
	_legs(m, legs, lc, skin, hx, hz, wx, wz, wt, mu, fem, n, top)
	_shoes(m, fem)
	var hx2 := Transform3D(Basis.from_scale(Vector3.ONE * 1.09), Vector3(0, 1.548 - 1.548 * 1.09 - .030, 0))
	m.xf = hx2
	_head_parts(m, skin, fem, wt)
	var am := ArrayMesh.new()
	m.surface(am, Mats.toon(0.0048 if lod == 0 else 0.0))
	# face / head
	var h := MK.new(true)
	h.kind = 1.0; h.bone = HEAD; h.xf = hx2
	var jw := lerpf(.86, 1.1, look.jaw) * (0.93 if fem else 1.03) + wt * .1
	var hd := [[0.0, .012, .012, -.058], [.006, .026, .030, -.050], [.018, .038, .046, -.040], [.034, .049, .060, -.028], [.055, .060, .076, -.014], [.078, .067, .086, -.005], [.10, .071, .091, 0.0], [.125, .0745, .0945, .003], [.15, .0765, .097, .005], [.175, .0745, .095, .007], [.20, .066, .084, .009], [.22, .050, .064, .010], [.235, .028, .036, .010], [.241, .001, .001, .010]]
	var hr := []
	for a in hd:
		var k := lerpf(jw, 1.0, smoothstep(.02, .10, a[0]))
		hr.append({c = Vector3(0, 1.548 + a[0], a[3]), rx = a[1] * k, rz = a[2], e = .93})
	h.loft(hr, 28 if lod == 0 else 16, func(_i, _j): return skin, func(p): return Vector2(p.x, p.y - 1.660))
	h.surface(am, face)
	return am

func _top_details(m: MK, top: int, tc: Color, tc2: Color, sw: float, cz: float, bust: float, n: int) -> void:
	m.bone = CHEST
	var fz := -(cz * .82 + bust * .6)
	match top:
		1: # hood + drawstrings + pocket
			if look.hat != 6:
				m.loft([{c = Vector3(0, 1.425, .03), rx = .105, rz = .085}, {c = Vector3(0, 1.465, .035), rx = .112, rz = .095}, {c = Vector3(0, 1.505, .05), rx = .092, rz = .078}, {c = Vector3(0, 1.49, .045), rx = .07, rz = .055}], n, func(_i, _j): return tc.darkened(.12))
			for s: float in [-1.0, 1.0]: m.strand([Vector3(.03 * s, 1.445, -.075), Vector3(.034 * s, 1.40, fz - .006), Vector3(.036 * s, 1.32, fz - .024)], .0035, .0035, 1.0, Color("f4f1ea"))
			m.bone = SPINE
			m.box(Vector3(0, 1.03, -(cz + .006)), Vector3(.17, .10, .02), tc.darkened(.12), Vector2(.7, 1))
		3, 9:
			var sh := tc if top == 3 else Color("f4f1ea")
			for s: float in [-1.0, 1.0]:
				m.strand([Vector3(.055 * s, 1.475, .0), Vector3(.045 * s, 1.482, -.05), Vector3(.006 * s, 1.445, -.082)], .017, .014, .3, sh, 5, Vector3(0, .3, -1))
			var tie := tc2 if top == 3 else Color(Look.CLOTH[look.top_col2])
			m.box(Vector3(0, 1.437, -.083), Vector3(.026, .024, .016), tie)
			m.strand([Vector3(0, 1.43, -.082), Vector3(0, 1.36, fz - .008), Vector3(0, 1.24, fz - .022), Vector3(0, 1.10, -(cz * .88) - .012), Vector3(0, 1.06, -(cz * .86) - .010)], .012, .026, .25, tie, 4, Vector3(0, 0, -1))
			if top == 9:
				for s: float in [-1.0, 1.0]: m.strand([Vector3(.06 * s, 1.455, -.045), Vector3(.075 * s, 1.36, fz * .92), Vector3(.03 * s, 1.17, fz - .012)], .026, .010, .22, tc.darkened(.2), 5, Vector3(0, 0, -1))
		4, 7, 2, 13:
			var r := .078 if top != 13 else .092
			m.loft([{c = Vector3(0, 1.435, .005), rx = r + .01, rz = r}, {c = Vector3(0, 1.505 if top != 7 else 1.485, .012), rx = r, rz = r - .006}, {c = Vector3(0, 1.45, .008), rx = r - .012, rz = r - .02}], n, func(_i, j): return NONE if absi(j - int(n * .75)) < 1 and top != 2 else (tc.darkened(.28) if top == 4 else tc.darkened(.1)))
			if top == 7:
				for s: float in [-1.0, 1.0]: m.strand([Vector3(.07 * s, 1.465, -.04), Vector3(.10 * s, 1.38, fz * .85), Vector3(.05 * s, 1.18, fz - .01)], .034, .012, .22, tc.darkened(.22), 5, Vector3(0, 0, -1))
		8:
			for s: float in [-1.0, 1.0]: m.strand([Vector3(.055 * s, 1.47, .0), Vector3(.048 * s, 1.478, -.05), Vector3(.02 * s, 1.44, -.085)], .017, .012, .3, tc2, 5, Vector3(0, .3, -1))
		0, 6, 10, 12:
			m.loft([{c = Vector3(0, 1.455, .0), rx = .078, rz = .073}, {c = Vector3(0, 1.474, .002), rx = .066, rz = .063}, {c = Vector3(0, 1.462, .002), rx = .058, rz = .055}], n, func(_i, _j): return tc.darkened(.22) if top != 10 else tc2)
			if top == 10: m.box(Vector3(.055, 1.33, fz - .004), Vector3(.03, .035, .012), tc2)
			if top == 0 and look.top_col2 % 2 == 1: m.box(Vector3(0, 1.28, fz - .008), Vector3(.10, .07, .012), tc2, Vector2(.75, 1))
		11: # supermarket tabard: collar, badge, pocket
			for s: float in [-1.0, 1.0]: m.strand([Vector3(.055 * s, 1.47, .0), Vector3(.048 * s, 1.478, -.05), Vector3(.012 * s, 1.44, -.085)], .017, .012, .3, tc2, 5, Vector3(0, .3, -1))
			m.box(Vector3(.058, 1.325, fz - .004), Vector3(.05, .022, .012), Color("f4f1ea"))
			m.bone = HIPS
			m.box(Vector3(0, .955, -cz - .006), Vector3(.17, .075, .016), tc.darkened(.22))

func _hand(m: MK, w: Vector3, s: float, b: int, skin: Color, ar: float) -> void:
	m.kind = 1.0; m.bone = b
	var k := ar / .044
	m.loft([{c = w + Vector3(0, .012, 0), rx = .021 * k, rz = .024 * k}, {c = w + Vector3(0, -.02, -.002), rx = .018 * k, rz = .036 * k}, {c = w + Vector3(0, -.06, -.004), rx = .017 * k, rz = .040 * k}, {c = w + Vector3(-.002 * s, -.082, -.004), rx = .013 * k, rz = .036 * k}, {c = w + Vector3(-.002 * s, -.088, -.004), rx = .001, rz = .02}], 8, func(_i, _j): return skin)
	if lod == 0:
		for f in 4:
			var z := (-.028 + f * .0185) * k
			var l: float = [.052, .060, .056, .044][f] * k
			m.strand([w + Vector3(0, -.074, z), w + Vector3(-.004 * s, -.074 - l * .5, z), w + Vector3(-.016 * s, -.074 - l, z * .95)], .0098 * k, .0075 * k, 1.0, skin, 5, Vector3(s, 0, 0))
	else:
		m.box(w + Vector3(-.006 * s, -.105, -.002), Vector3(.018, .05, .062) * k, skin)
	m.strand([w + Vector3(-.003 * s, -.022, -.028 * k), w + Vector3(-.012 * s, -.05, -.048 * k), w + Vector3(-.02 * s, -.078, -.052 * k)], .0125 * k, .009 * k, 1.0, skin, 5, Vector3(s, 0, 0))
	m.kind = 0.0

func _legs(m: MK, legs: int, lc: Color, skin: Color, hx: float, hz: float, wx: float, wz: float, wt: float, mu: float, fem: bool, n: int, top: int) -> void:
	var o: float = [.005, .018, .020, .022, .013, 0, 0, .008, .002][legs]
	var lo: float = [.07, .07, .07, .50, .06, .93, .93, .07, .09][legs]
	var tr := (0.078 if fem else 0.080) + wt * .03 + mu * .008
	var skirt := legs in [5, 6]
	var belt := lc.darkened(.35)
	m.kind = 0.0
	m.loft([{c = Vector3(0, .845, .004), rx = .05, rz = .05, b = HIPS}, {c = Vector3(0, .87, .004), rx = hx * .86 + o * .5, rz = hz * .86, b = HIPS}, {c = Vector3(0, .93, .002), rx = hx + o * .4 + .002, rz = hz + o * .4, b = HIPS}, {c = Vector3(0, 1.0, 0), rx = lerpf(hx, wx, .45) + .004, rz = lerpf(hz, wz, .5) + .004, b = HIPS}, {c = Vector3(0, 1.035, 0), rx = wx + .010, rz = wz + .010, b = HIPS, b2 = SPINE, w = .6}], n, func(i, _j): return belt if i == 3 else lc)
	var leg := [[.93, tr * .98, tr * 1.12, 0], [.86, tr * 1.04, tr * 1.14, 0], [.74, tr * .94, tr * 1.0, 0], [.60, tr * .78, tr * .82, 0], [.525, tr * .68, tr * .74, 1], [.475, tr * .64, tr * .70, 2], [.38, tr * .66, tr * .76, 3], [.26, tr * .52, tr * .6, 3], [.14, tr * .42, tr * .47, 3], [.07, tr * .42, tr * .47, 3]]
	for s: float in [1.0, -1.0]:
		var t := TH_R if s > 0 else TH_L
		var sh := SH_R if s > 0 else SH_L
		var mk := func(off: float, y0: float, y1: float) -> Array:
			var r := []
			for a in leg:
				if a[0] < y0 - .001 or a[0] > y1: continue
				var y: float = a[0]
				var flare := 0.0
				if off > 0 and y < .5: flare = o * [.4, .5, 1.5, .5, 1.4, 0, 0, .4, 0][legs] * (.5 - y) * 2.0
				r.append({c = Vector3((.088 + (.93 - y) * .012) * s, y, .004 + (.012 if y < .45 else 0.0)), rx = a[1] + off + flare, rz = a[2] + off + flare, b = [t, t, sh, sh][a[3]], b2 = [t, sh, t, sh][a[3]], w = [1.0, .6, .6, 1.0][a[3]]})
			return r
		if skirt or legs == 3:
			m.kind = 1.0
			m.loft(mk.call(0.0, 0.0, .94 if not skirt else .80), n - 2, func(_i, _j): return skin)
			m.kind = 0.0
		if not skirt:
			var rr: Array = mk.call(maxf(o, .003), lo, .94)
			if legs == 1: rr[-1].rx -= .012; rr[-1].rz -= .012
			m.loft(rr, n - 2, func(i: int, j: int) -> Color:
				if legs == 1:
					var q := absi(j - (0 if s > 0 else (n - 2) / 2))
					if q == 0 or q == n - 3: return Color("f4f1ea")
				if legs == 7 and (i == 3 or i == 1) and j >= (n - 2) * .62 and j <= (n - 2) * .86: return skin
				return lc)
			if legs == 2:
				m.bone = t
				m.box(Vector3((.092 + tr + .014) * s, .66, .005), Vector3(.03, .13, .10), lc.darkened(.14))
	if skirt:
		var ln: float = .66 if legs == 5 else .30
		m.loft([{c = Vector3(0, ln, 0), rx = hx + (.075 if legs == 5 else .10), rz = hz + (.075 if legs == 5 else .11), br = TH_R, bl = TH_L, b2 = HIPS, w = .55}, {c = Vector3(0, lerpf(ln, .93, .5), 0), rx = hx + .042, rz = hz + .044, br = TH_R, bl = TH_L, b2 = HIPS, w = .5}, {c = Vector3(0, .93, 0), rx = hx + .008, rz = hz + .008, b = HIPS}, {c = Vector3(0, 1.035, 0), rx = wx + .012, rz = wz + .012, b = HIPS}], n + 4, func(_i, j): return lc if j % 2 == 0 else lc.darkened(.13))

func _shoes(m: MK, fem: bool) -> void:
	var c := Color(Look.CLOTH[look.shoes_col])
	var st: int = look.shoes
	var k := .92 if fem else 1.0
	for s: float in [1.0, -1.0]:
		m.bone = FT_R if s > 0 else FT_L
		var x := .099 * s
		var sole := Color("f4f1ea") if st in [0, 1] else c.darkened(.5)
		var h := .062 if st != 4 else .035
		var u := Vector3.RIGHT; var v := Vector3.UP
		var prof := [[.075, .018, .02], [.068, .034, h * .62], [.03, .038, h * .72], [-.03, .041, h * .62], [-.09, .046, h * .46], [-.14, .044, h * .38], [-.175, .030, h * .28], [-.186, .008, .008]]
		var up := []; var sl := []
		for p in prof:
			up.append({c = Vector3(x, .022 + p[2], p[0] * k), rx = p[1] * k, rz = p[2], u = u, v = v})
			sl.append({c = Vector3(x, .014, p[0] * k * 1.02 - .001), rx = p[1] * k + .004, rz = .014, u = u, v = v, e = .7})
		m.loft(up, 10, func(i, j): return (c.lightened(.35) if st == 0 and i == 3 and j in [0, 4] else c))
		m.loft(sl, 8, func(_i, _j): return sole)
		if st in [1, 2]:
			m.loft([{c = Vector3(x, .06, .022), rx = .047, rz = .056}, {c = Vector3(x, .15 if st == 1 else .19, .018), rx = .046, rz = .052}, {c = Vector3(x, .14 if st == 1 else .18, .018), rx = .036, rz = .042}], 10, func(_i, _j): return c)
		if st == 0 or st == 1:
			for q in 3: m.box(Vector3(x, .078 - q * .011 + (.02 if st == 1 else 0.0), (-.02 - q * .024) * k), Vector3(.045, .006, .008), Color("f4f1ea"))

static func scalp(az: float, el: float, off := 1.0) -> Vector3:
	var a := deg_to_rad(az); var e := deg_to_rad(el)
	return HC + Vector3(sin(a) * cos(e) * HE.x, sin(e) * HE.y, -cos(a) * cos(e) * HE.z) * off

func _lock(m: MK, az: float, el: float, len: float, w: float, col: Color, lift := .4, grav := .5, flow := Vector3.ZERO, curl := 0.0, flat := .42, seg := 6, tip := .001) -> void:
	var p := scalp(az, el, 1.02)
	var nr := ((p - HC) / (HE * HE)).normalized()
	var tn := Vector3.DOWN - nr * Vector3.DOWN.dot(nr)
	if tn.length() < .25: tn = Vector3(sin(deg_to_rad(az)), 0, -cos(deg_to_rad(az)))
	var d := (tn.normalized() * maxf(.12, 1.0 - lift) + nr * lift + flow + Vector3(0, .15, 0) * lift).normalized()
	var pts := [scalp(az, el, .96)]
	var st := len / (seg - 1)
	for i in seg - 1:
		p += d * st
		var q := (p - HC) / (HE * 1.05)
		if p.y > HC.y - HE.y * .3 or p.z > HC.z:
			var L := q.length()
			if L < 1.0 and L > .01: p = HC + (q / L) * HE * 1.05
		if p.y < 1.50: # rest on shoulders / back
			var r := Vector2(p.x / .20, (p.z - .0) / .125)
			if r.length() < 1.0 and p.y < 1.45: p.z = signf(p.z + .02) * maxf(absf(p.z), .125)
		pts.append(p)
		d = (d + Vector3(0, -grav, 0) + Vector3(sin(i * 2.1 + az), 0, cos(i * 2.1 + az)) * curl).normalized()
	m.strand(pts, w, tip, flat, col, 5 if lod == 0 else 4)

func _cap(m: MK, col: Color, off: float, front_el: float, side_y: float, n := 24) -> void:
	var rings := []
	for i in 11:
		var el := lerpf(-38.0, 90.0, i / 10.0)
		var e := deg_to_rad(el)
		rings.append({c = HC + Vector3(0, sin(e) * HE.y * off, 0), rx = maxf(cos(e) * HE.x * off, .0005), rz = maxf(cos(e) * HE.z * off, .0005)})
	m.loft(rings, n, func(i: int, j: int) -> Color:
		var el := lerpf(-38.0, 90.0, (i + .5) / 10.0)
		var a := absf(angle_difference(TAU * (j + 1.0) / n, PI * 1.5)) # 0 = front
		var lim: float = front_el if a < .95 else (lerpf(front_el, side_y, clampf((a - .95) / .35, 0, 1)) if a < 1.75 else -40.0)
		return col if el > lim else NONE)

func _head_parts(m: MK, skin: Color, fem: bool, wt: float) -> void:
	m.bone = HEAD; m.kind = 1.0
	# ears + nose
	for s: float in [1.0, -1.0]:
		m.loft([{c = Vector3(.070 * s, 1.625, .006), rx = .005, rz = .008}, {c = Vector3(.079 * s, 1.638, .010), rx = .007, rz = .014}, {c = Vector3(.085 * s, 1.662, .014), rx = .008, rz = .018}, {c = Vector3(.081 * s, 1.68, .014), rx = .005, rz = .012}], 7, func(_i, _j): return skin)
	m.noline = 1.0
	m.loft([{c = Vector3(0, 1.665, -.0905), rx = .003, rz = .004}, {c = Vector3(0, 1.645, -.094), rx = .0055, rz = .009}, {c = Vector3(0, 1.633, -.0935), rx = .0085, rz = .0125 if not fem else .010}, {c = Vector3(0, 1.626, -.090), rx = .004, rz = .005}], 8, func(_i, _j): return skin)
	m.noline = 0.0
	var hc := Color(Look.HAIRS[look.hair_col])
	var hd := hc.darkened(.22)
	m.kind = 2.0; m.noline = 0.45
	var R := RandomNumberGenerator.new(); R.seed = 7 + look.hair
	var hat: int = look.hat
	var hs: int = look.hair
	var covered := hat in [1, 2, 3, 4, 6, 7]
	if covered: # keep only what would show beneath a hat
		if hs in [2, 3, 5, 13, 14, 15, 17]: hs = 1
	var q := 1.0 if lod == 0 else .55
	var ring := func(cnt: int, a0: float, a1: float, el: float, f: Callable) -> void:
		var c2 := maxi(3, int(cnt * q))
		for i in c2: f.call(lerpf(a0, a1, (i + .5) / c2) + R.randf_range(-4, 4), el + R.randf_range(-4, 4), i)
	match hs:
		0: pass
		1: pass
		2:
			_cap(m, hd, 1.05, 50, 14)
			for el: float in [20.0, 42.0, 62.0, 80.0]:
				ring.call(int(17 - el * .12), 62 if el < 40 else 0, 298 if el < 40 else 360, el, func(a, e, _i): _lock(m, a, e, R.randf_range(.085, .125), .034, hc if R.randf() < .8 else hd, .42, .34, Vector3(R.randf_range(-.35, .35), .05, R.randf_range(-.3, .15)), 0, .36))
			ring.call(9, -62, 62, 50, func(a, e, _i): _lock(m, a, e, R.randf_range(.095, .125), .030, hc, .40, .40, Vector3(R.randf_range(-.45, .25), 0, -.25), 0, .34))
		3:
			_cap(m, hd, 1.03, 52, 22)
			for k in 4: ring.call(7, -46, 46, 42 + k * 13, func(a, e, _i): _lock(m, a, e, .115 - k * .012, .031, hc if R.randf() < .8 else hd, .7, .14, Vector3(R.randf_range(-.15, .35), .75, .35)))
			ring.call(8, 90, 270, 50, func(a, e, _i): _lock(m, a, e, .07, .026, hd, .4, .4, Vector3(0, 0, .4)))
		4:
			_cap(m, hd, 1.05, 54, 12)
			for s: float in [1.0, -1.0]:
				for k in 6: _lock(m, s * (8 + k * 11), 66 - k * 3, .165 - k * .008, .030, hc if k % 2 else hd, .25, .40, Vector3(s * .8, .0, -.45 + k * .12), 0, .4)
			ring.call(13, 80, 280, 38, func(a, e, _i): _lock(m, a, e, .12, .034, hc if R.randf() < .8 else hd, .15, .7))
			ring.call(8, 60, 300, 66, func(a, e, _i): _lock(m, a, e, .12, .036, hc, .15, .6))
		5:
			for i in int(120 * q):
				var y := 1.0 - (i + .5) / (120 * q) * 1.35
				var a := i * 137.5
				var el := rad_to_deg(asin(clampf(y, -1, 1)))
				if el < 26 and absf(angle_difference(deg_to_rad(a), 0)) < 1.05: continue
				if el < -18: continue
				var p := scalp(a, el, 1.28)
				m.ball(p, Vector3.ONE * R.randf_range(.030, .038), hc if i % 3 else hd, 6, 4)
			_cap(m, hd, 1.2, 40, 6)
		6:
			_cap(m, hd, 1.05, 54, 18)
			for el: float in [22.0, 48.0, 70.0]:
				ring.call(int(18 - el * .1), 50 if el < 30 else 30, 310 if el < 30 else 330, el, func(a, e, _i): _lock(m, a, e, R.randf_range(.20, .27), .0135, hc if R.randf() < .7 else hd, .55, .42, Vector3.ZERO, .16, 1.0, 7, .008))
			ring.call(5, -40, 40, 58, func(a, e, _i): _lock(m, a, e, .15, .0135, hc, .6, .3, Vector3(.9, 0, -.2), .16, 1.0, 7, .008))
		7, 9, 10, 11, 17:
			_cap(m, hd if hs != 7 else hc, 1.05, 54, 14)
			var back := .30 if hs == 7 else (.36 if hs == 17 else 0.0)
			if back > 0.0:
				ring.call(17, 74 if hs == 7 else -20, 286 if hs == 7 else 250, 30, func(a, e, _i): _lock(m, a, e, back * R.randf_range(.92, 1.08), .034, hc if R.randf() < .8 else hd, .06, 1.1, Vector3.ZERO, 0, .4, 9, .006))
				ring.call(10, 60, 300, 58, func(a, e, _i): _lock(m, a, e, back * .95, .038, hc, .05, .7, Vector3.ZERO, 0, .4, 9, .006))
			if hs != 17:
				for k in 7: _lock(m, -48 + k * 15, 56, .118 + absf(k - 2.5) * .016, .030, hc if k % 2 else hd, .22, .42, Vector3((k - 2.0) * .22, 0, -.3), 0, .4)
				for s: float in [1.0, -1.0]: _lock(m, s * 68, 34, .20 if hs != 10 else .15, .022, hc, .15, 1.0, Vector3(0, 0, -.2), 0, .5, 7)
			else:
				for k in 7: _lock(m, 20 - k * 13, 62, .20, .034, hc if k % 2 else hd, .16, .35, Vector3(-.8, 0, -.25), 0, .4, 7)
			if hs == 9:
				m.ball(scalp(180, 42, 1.12), Vector3(.026, .026, .026), Color(Look.CLOTH[look.top_col2]), 8, 5)
				for k in int(9 * q) + 2: _lock(m, 180 + (k - 5) * 5, 44, R.randf_range(.30, .38), .026, hc if k % 2 else hd, 1.5, .40, Vector3((k - 5) * .05, .5, 1.0), .03, .55, 9, .004)
			elif hs == 10:
				m.ball(scalp(180, 62, 1.38), Vector3(.050, .046, .050), hc, 12, 8)
				for k in 6: _lock(m, 180 + k * 60, 62, .07, .014, hd, 1.2, .1, Vector3(0, .5, .6))
			elif hs == 11:
				for s: float in [1.0, -1.0]:
					for k in 8:
						var y := 1.60 - k * .036
						m.ball(Vector3(s * (.083 + minf(k, 4) * .008), y, .02 - minf(k, 5) * .016), Vector3(.021 - k * .0008, .024, .021 - k * .0008), hc if k % 2 else hd, 7, 5)
					m.ball(Vector3(s * .112, 1.60 - 8 * .036, -.055), Vector3(.014, .012, .014), Color(Look.CLOTH[look.top_col2]), 7, 4)
		8:
			_cap(m, hc, 1.06, 54, 12)
			ring.call(18, 66, 294, 26, func(a, e, _i): _lock(m, a, e, .165, .036, hc if R.randf() < .8 else hd, .12, .9, Vector3.ZERO, 0, .42, 7, .012))
			ring.call(10, 60, 300, 55, func(a, e, _i): _lock(m, a, e, .20, .038, hc, .08, .6, Vector3.ZERO, 0, .4, 7, .012))
			for k in 8: _lock(m, -52 + k * 15, 54, .100, .027, hc if k % 2 else hd, .2, .5, Vector3(0, 0, -.3), 0, .4, 6, .008)
		12:
			_cap(m, hd, 1.1, 54, 12)
			for el: float in [8.0, 28.0, 48.0, 68.0, 84.0]:
				ring.call(int(19 - el * .12), 64 if el < 35 else 0, 296 if el < 35 else 360, el, func(a, e, _i): _lock(m, a, e, R.randf_range(.13, .20) if el < 60 else .11, .026, hc if R.randf() < .7 else hd, 1.1, .42, Vector3.ZERO, .75, .8, 8, .008))
		13:
			for k in 12: _lock(m, 0 if k < 6 else 180, 38 + k * 10 if k < 6 else 98 - (k - 6) * 17, .13, .024, hc if k % 2 else hd, 1.6, .02, Vector3(0, .3, .25), 0, .6)
		14:
			for el: float in [44.0, 58.0, 72.0, 86.0]:
				ring.call(int(24 - el * .16), -80 if el < 50 else 0, 80 if el < 50 else 360, el, func(a, e, _i): _lock(m, a, e, R.randf_range(.06, .08), .0165, hc if R.randf() < .65 else hd, 1.0, .35, Vector3(0, 0, -.3), 1.0, 1.0, 6, .009))
		15:
			_cap(m, hc, 1.03, 56, 24)
			for k in 3: ring.call(8, -50, 50, 46 + k * 16, func(a, e, _i): _lock(m, a, e, .17, .022, hc if R.randf() < .6 else hd, .35, .12, Vector3(0, .25, 1.0), 0, .3, 7))
		16:
			_cap(m, hd, 1.05, 54, 18)
			ring.call(9, -60, 60, 52, func(a, e, _i): _lock(m, a, e, .09, .023, hc, .8, .35, Vector3(.2, .2, -.1)))
			ring.call(10, 60, 300, 62, func(a, e, _i): _lock(m, a, e, .11, .034, hc if R.randf() < .8 else hd, .3, .4))
			ring.call(11, 118, 242, 18, func(a, e, _i): _lock(m, a, e, .23, .032, hc if R.randf() < .8 else hd, .15, .8, Vector3(0, 0, .15), .06, .45, 8))
	m.noline = 0.3
	# beard
	var bd: int = look.beard
	if bd >= 2:
		if bd in [2, 3]:
			var span := 26 if bd == 2 else 84
			for k in int((9 if bd == 2 else 21) * q) + 2:
				var a := lerpf(-span, span, k / float(int((9 if bd == 2 else 21) * q) + 1))
				var ra := deg_to_rad(a)
				var up := pow(absf(a) / 90.0, 2.0) * .075
				var p := Vector3(sin(ra) * .064, 1.572 + up, -cos(ra) * .078 - .010)
				m.strand([p + Vector3(0, .012, .004), p + Vector3(sin(ra) * .008, -.012, -cos(ra) * .006), p + Vector3(0, -.034 + up * .25, .008)], .015, .003, .5, hc if k % 2 else hd, 5)
		if bd in [2, 3, 4]:
			for s: float in [1.0, -1.0]: m.strand([Vector3(.001 * s, 1.6175, -.0945), Vector3(.012 * s, 1.6165, -.0925), Vector3(.026 * s, 1.606 if bd != 4 else 1.609, -.083)], .0052, .002, .7, hc, 5, Vector3(0, 0, -1))
	# hats
	m.kind = 0.0; m.noline = 0.0
	var ht := Color(Look.CLOTH[look.hat_col])
	match hat:
		1:
			_cap(m, ht, 1.12, 22, 14)
			m.loft([{c = HC + Vector3(0, .034, 0), rx = .091, rz = .113}, {c = HC + Vector3(0, .052, 0), rx = .095, rz = .117}, {c = HC + Vector3(0, .072, 0), rx = .086, rz = .107}], 20, func(_i, _j): return ht.darkened(.2))
			m.ball(HC + Vector3(0, .152, .01), Vector3.ONE * .024, ht.lightened(.3), 8, 6)
		2, 3, 7:
			var o := 1.1
			_cap(m, ht, o, 26, 22)
			if hat == 7:
				m.loft([{c = HC + Vector3(0, .05, 0), rx = .088, rz = .108}, {c = HC + Vector3(0, .085, 0), rx = .090, rz = .110}, {c = HC + Vector3(0, .115, -.008), rx = .118, rz = .135}, {c = HC + Vector3(0, .135, -.004), rx = .08, rz = .09}, {c = HC + Vector3(0, .138, -.004), rx = .001, rz = .001}], 20, func(i, j): return (Color("f4f1ea") if (j + i) % 2 else Color("14161f")) if i == 0 else Color("14161f"))
				m.box(HC + Vector3(0, .085, -.115), Vector3(.03, .034, .01), Color("cfd6e4"))
			elif hat == 2: m.loft([{c = HC + Vector3(0, .052, -.01), rx = .090, rz = .115}, {c = HC + Vector3(0, .082, -.012), rx = .100, rz = .132}, {c = HC + Vector3(0, .118, .0), rx = .07, rz = .09}, {c = HC + Vector3(0, .13, .0), rx = .001, rz = .001}], 18, func(_i, _j): return ht)
			var br := .062 if hat != 2 else .035
			m.loft([{c = HC + Vector3(0, .048, -.088), rx = .072, rz = .006, u = Vector3.RIGHT, v = Vector3.UP}, {c = HC + Vector3(0, .040, -.108 - br * .5), rx = .070, rz = .005, u = Vector3.RIGHT, v = Vector3.UP}, {c = HC + Vector3(0, .030, -.108 - br), rx = .045, rz = .003, u = Vector3.RIGHT, v = Vector3.UP}], 10, func(_i, _j): return ht.darkened(.15) if hat != 7 else Color("14161f"))
		4:
			_cap(m, ht, 1.13, 30, 24)
			m.loft([{c = HC + Vector3(0, .052, 0), rx = .088, rz = .108}, {c = HC + Vector3(0, .022, 0), rx = .125, rz = .145}, {c = HC + Vector3(0, .016, 0), rx = .122, rz = .142}, {c = HC + Vector3(0, .046, 0), rx = .086, rz = .106}], 20, func(i, _j): return ht if i != 1 else ht.darkened(.3))
		5:
			var pts := []
			for k in 9: pts.append(HC + Vector3(cos(PI * k / 8.0) * .094, sin(PI * k / 8.0) * .150 - .01, .008))
			m.strand(pts, .010, .010, .6, ht, 6, Vector3(0, 0, 1))
			for s: float in [1.0, -1.0]: m.cyl(HC + Vector3(.080 * s, -.012, .012), HC + Vector3(.108 * s, -.012, .012), .036, .030, 12, ht)
		6:
			_cap(m, ht if look.top != 1 else Color(Look.CLOTH[look.top_col]), 1.2, 38, 8)
			m.loft([{c = Vector3(0, 1.44, .02), rx = .10, rz = .09}, {c = Vector3(0, 1.52, .03), rx = .096, rz = .09}, {c = Vector3(0, 1.62, .03), rx = .094, rz = .092}], 18, func(_i, j): return NONE if absi(j - 13) < 4 else (ht if look.top != 1 else Color(Look.CLOTH[look.top_col])))
	# glasses
	var gl: int = look.glasses
	if gl > 0:
		m.kind = 3.0 if gl >= 3 else 0.0
		var fc := Color("15151f") if gl != 4 else Color("ff4f5e")
		for s: float in [1.0, -1.0]:
			var c := Vector3(.033 * s, 1.661, -.103)
			if gl in [3, 4]:
				m.box(c + Vector3(0, -.002, .003), Vector3(.054 if gl == 3 else .072, .034, .012), fc, Vector2(1.06, 1))
			else:
				var k := 14 if gl == 1 else 4
				var rr := .0235
				for i in k:
					var a0 := TAU * i / k + (PI / 4 if gl == 2 else 0.0); var a1 := TAU * (i + 1) / k + (PI / 4 if gl == 2 else 0.0)
					var ex := 1.0 if gl == 1 else 1.35; var ey := 1.0 if gl == 1 else 1.0
					m.cyl(c + Vector3(cos(a0) * rr * ex, sin(a0) * rr * ey, 0), c + Vector3(cos(a1) * rr * ex, sin(a1) * rr * ey, 0), .0018, .0018, 4, fc, false)
			m.kind = 0.0
			m.cyl(c + Vector3(.026 * s, .004, .002), Vector3(.083 * s, 1.668, -.005), .0018, .0018, 4, fc, false)
			m.kind = 3.0 if gl >= 3 else 0.0
		m.kind = 0.0
		m.cyl(Vector3(-.011, 1.664, -.104), Vector3(.011, 1.664, -.104), .0018, .0018, 4, fc, false)
