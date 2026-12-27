class_name Anims
extends RefCounted
## Procedural animation baker. Each pose function returns {bone: euler} plus optional "y"/"p" hip offset.

const LIST := {
	idle = [3.2, 1], lie = [5.0, 1], walk_limp = [1.16, 1], idle2 = [4.4, 1], sad = [4.0, 1], walk = [0.98, 1], walk_f = [0.98, 1], walk_old = [1.12, 1], walk_phone = [1.06, 1], walk_bag = [1.0, 1], walk_cold = [0.94, 1], walk_sad = [1.12, 1], walk_detect = [1.5, 1], walk_push = [1.0, 1], yoga = [16.0, 1], paint = [3.6, 1], fish = [5.0, 1], cast = [1.3, 0], reel = [.9, 1], holdup = [2.8, 1], holdball = [2.0, 1], slide = [1.6, 1], shoot = [.95, 0], pet = [2.2, 1], knock = [1.1, 0], listen = [3.0, 1], scale = [1.30, 0], vault = [.70, 0], guitar = [2.4, 1], browse = [7.4, 1], cycle = [1.0, 1], scootride = [3.0, 1], sofa = [6.4, 1], dine = [5.6, 1], chatsit = [4.2, 1], serve = [5.0, 1], preach = [3.4, 1], tea = [4.8, 1], lounge = [5.2, 1], jog = [.746, 1], run = [.660, 1], sprint = [.600, 1], sneak = [1.3, 1], sit = [3.0, 1], drive = [2.0, 1],
	stand_a = [6.4, 1], stand_b = [7.0, 1], stand_c = [7.6, 1], stand_d = [6.0, 1], stand_e = [6.8, 1], stand_f = [7.2, 1], stand_g = [7.4, 1],
	talk = [2.4, 1], phone = [3.0, 1], scan = [1.1, 1], type = [0.8, 1], read = [3.6, 1], dance = [1.9, 1], cheer = [1.0, 1], smoke = [4.5, 1], lean = [3.5, 1],
	guard = [1.2, 1], jab = [0.34, 0], cross = [0.40, 0], hook = [0.46, 0], kick = [0.56, 0], swing = [0.52, 0], stab = [0.40, 0], hit = [0.36, 0], block = [0.6, 1], dodge = [0.42, 0],
	trip = [.80, 0], trip_up = [1.15, 0], aim = [2.0, 1], fire = [0.25, 0], handsup = [1.6, 1], pick = [0.7, 0], use = [0.6, 0], jump = [0.7, 0], fall = [0.6, 1], sleep = [4.0, 1], swim = [1.4, 1], cuffed = [2.0, 1], lift = [2.4, 1], pray = [3.0, 1]}

const BODY := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 27, 28]
## One stride of each way of moving. d: ground covered per cycle, hold: share of the cycle a foot is planted, front: how far ahead it lands, hip: height, lift/kick: swing foot height, strike/push: foot angle landing and leaving.
const GAITS := {
	"walk": {d = 1.47, hold = .60, front = .335, hip = .912, sink = .010, swing = [[.0, .0, .165, -.90], [.22, .10, .205, -.80], [.48, .47, .160, -.20], [.75, .86, .118, .20], [1.0, 1.0, .100, .30]], strike = .30, push = -.90, arm = .30, elb = .24, elf = .20, lean = .045, twist = .13, hipy = .10, sway = .016, wide = .050, tilt = .040},
	"walk_f": {d = 1.36, hold = .60, front = .315, hip = .915, sink = .008, swing = [[.0, .0, .165, -.95], [.22, .10, .205, -.85], [.48, .47, .160, -.22], [.75, .86, .116, .16], [1.0, 1.0, .098, .26]], strike = .26, push = -.95, arm = .27, elb = .28, elf = .22, lean = .02, twist = .11, hipy = .15, sway = .026, wide = .022, tilt = .085},
	"walk_old": {d = 1.02, hold = .66, front = .245, hip = .895, sink = .010, swing = [[.0, .0, .135, -.55], [.25, .14, .150, -.42], [.5, .52, .125, -.10], [.75, .88, .104, .10], [1.0, 1.0, .095, .16]], strike = .16, push = -.55, arm = .18, elb = .55, elf = .10, lean = .24, twist = .07, hipy = .06, sway = .024, wide = .070, tilt = .030},
	"sneak": {d = 1.55, hold = .62, front = .36, hip = .74, sink = .0, swing = [[.0, .0, .165, -.95], [.25, .14, .26, -.85], [.5, .52, .27, -.30], [.78, .90, .17, .12], [1.0, 1.0, .092, .10]], strike = .10, push = -.95, arm = .10, elb = 1.15, elf = .15, lean = .62, twist = .10, hipy = .12, sway = .012, wide = .085, tilt = .02},
	# running: contact 36 % of the cycle at a jog, 30 % at a run, 25 % flat out; thighs lift about 35, 45 and 58 degrees; elbows near a right angle and swinging mostly behind the ribs
	"jog": {d = 2.24, hold = .365, front = .285, hip = .884, sink = .030, swing = [[.0, .0, .190, -.95], [.16, -.05, .285, -1.30], [.36, .16, .350, -1.32], [.58, .62, .270, -.70], [.78, .98, .165, -.05], [.91, 1.05, .115, .16], [1.0, 1.0, .098, .14]], strike = .14, push = -.95, arm = .34, arb = -.26, elb = 1.40, elf = .16, turn = .10, lean = .15, twist = .17, hipy = .10, sway = .014, wide = .036, tilt = .050},
	"run": {d = 3.10, hold = .310, front = .325, hip = .878, sink = .036, swing = [[.0, .0, .210, -1.08], [.14, -.08, .345, -1.50], [.34, .11, .440, -1.58], [.57, .62, .350, -.88], [.78, 1.02, .205, -.12], [.91, 1.07, .128, .10], [1.0, 1.0, .097, .09]], strike = .09, push = -1.08, arm = .46, arb = -.27, elb = 1.46, elf = .18, turn = .10, lean = .22, twist = .20, hipy = .13, sway = .010, wide = .028, tilt = .050},
	"sprint": {d = 3.90, hold = .255, front = .360, hip = .874, sink = .038, swing = [[.0, .0, .230, -1.20], [.12, -.10, .390, -1.70], [.32, .08, .520, -1.80], [.55, .64, .440, -1.05], [.77, 1.07, .265, -.22], [.91, 1.10, .150, .0], [1.0, 1.0, .108, -.06]], strike = -.06, push = -1.20, arm = .62, arb = -.24, elb = 1.50, elf = .22, turn = .08, lean = .31, twist = .23, hipy = .15, sway = .008, wide = .022, tilt = .045}}
const HIP := Vector3(.086, -.030, 0.0); const THIGH := .415; const SHIN := .417; const ANKLE := .088

static func keyed(k: Array, t: float, c: int) -> float: # smooth curve through keyed values
	var i := 0
	while i < k.size() - 2 and t > k[i + 1][0]: i += 1
	var a: Array = k[i]; var b: Array = k[i + 1]; var h: float = b[0] - a[0]; var u := clampf((t - a[0]) / h, 0, 1)
	var m0: float = (b[c] - k[i - 1][c]) / (b[0] - k[i - 1][0]) * h if i > 0 else (b[c] - a[c]) * .4
	var m1: float = (k[i + 2][c] - a[c]) / (k[i + 2][0] - a[0]) * h if i + 2 < k.size() else (b[c] - a[c]) * .4
	return (2 * u * u * u - 3 * u * u + 1) * a[c] + (u * u * u - 2 * u * u + u) * m0 + (3 * u * u - 2 * u * u * u) * b[c] + (u * u * u - u * u) * m1

static func planted(g: Dictionary, u: float) -> Vector3: # forward, height, pitch of the ankle while the foot carries weight: rolls over heel, then ball
	var f: float = g.front - g.d * u; var k: float = u / g.hold; var p := 0.0
	if k < .16 and g.strike > 0.0: p = g.strike * pow(1.0 - k / .16, 1.3); return Vector3(f - .05 + .05 * cos(p) - (ANKLE * sin(p)) + .05 * (1.0 - cos(p)), .05 * sin(p) + ANKLE * cos(p), p)
	if k > .52: p = -g.push * pow((k - .52) / .48, 1.7); return Vector3(f + .13 - .13 * cos(p) + .068 * sin(p), .020 + .13 * sin(p) + .068 * cos(p), -p)
	return Vector3(f, ANKLE, minf(g.strike, 0.0) * maxf(0.0, 1.0 - k / .3))

static func foot(g: Dictionary, u: float) -> Vector3:
	u = fposmod(u, 1.0)
	if u <= g.hold: return planted(g, u)
	var w: float = (u - g.hold) / (1.0 - g.hold); var a := planted(g, g.hold - .0001); var b := planted(g, 0.0); var e: float = 1.0 - smoothstep(0.0, .3, w); var l: float = smoothstep(.75, 1.0, w)
	return Vector3(lerpf(a.x, b.x, keyed(g.swing, w, 1)), keyed(g.swing, w, 2) + (a.y - g.swing[0][2]) * e + (b.y - g.swing[-1][2]) * l, keyed(g.swing, w, 3) + (a.z - g.swing[0][3]) * e + (b.z - g.swing[-1][3]) * l)

static func library() -> AnimationLibrary:
	var lib := AnimationLibrary.new()
	for nm in LIST:
		if nm in Act.CLIPS: continue
		var len: float = LIST[nm][0]
		var a := Animation.new()
		a.length = len
		a.loop_mode = Animation.LOOP_LINEAR if LIST[nm][1] else Animation.LOOP_NONE
		var tr := {}
		var fg := fingers(nm)
		for b in range(17, 27):
			var t := a.add_track(Animation.TYPE_ROTATION_3D); a.track_set_path(t, "S:" + Human.BN[b]); a.rotation_track_insert_key(t, 0, Quaternion.from_euler(fg.get(b, Vector3.ZERO)))
		for b in BODY:
			var t := a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(t, "S:" + Human.BN[b])
			tr[b] = t
		var pt := a.add_track(Animation.TYPE_POSITION_3D)
		a.track_set_path(pt, "S:hips")
		var steps := maxi(8, int(len * (30 if GAITS.has(nm) else 18)))
		for i in steps + 1:
			var t := float(i) / steps
			var p := pose(nm, t)
			for b in BODY:
				a.rotation_track_insert_key(tr[b], t * len, Quaternion.from_euler(p.get(b, Vector3.ZERO) + (v(0, 0, .17) if b == 5 else (v(0, 0, -.17) if b == 8 else Vector3.ZERO))))
			a.position_track_insert_key(pt, t * len, Vector3(0, .95, 0) + p.get("p", Vector3.ZERO))
		lib.add_animation(nm, a)
	_moves(lib); Act.into(lib)
	return lib

## Movement carried over from real performers (tools/art/moves.py). These replace anything of the same name above.
static var speed_of := {} # ground speed at which a clip's feet do not slide
static func _moves(lib: AnimationLibrary) -> void:
	var f := FileAccess.open("res://assets/anim/moves.bin", FileAccess.READ); var nj := f.get_32(); var nr := f.get_32(); var man: Dictionary = JSON.parse_string(f.get_buffer(nj).get_string_from_utf8()); var raw := f.get_buffer(f.get_length() - f.get_position()).decompress(nr, FileAccess.COMPRESSION_DEFLATE)
	for nm: String in man:
		var e: Dictionary = man[nm]; var n := int(e.n); var o := int(e.o); var a := Animation.new(); a.length = e.d; a.loop_mode = Animation.LOOP_LINEAR if int(e.loop) == 1 else Animation.LOOP_NONE; var dt: float = e.d / (n - 1); var ho := o + n * 29 * 8
		for b in 29:
			var t := a.add_track(Animation.TYPE_ROTATION_3D); a.track_set_path(t, "S:" + Human.BN[b])
			for i in n: var k := o + (i * 29 + b) * 8; a.rotation_track_insert_key(t, i * dt, Quaternion(raw.decode_s16(k) / 32767.0, raw.decode_s16(k + 2) / 32767.0, raw.decode_s16(k + 4) / 32767.0, raw.decode_s16(k + 6) / 32767.0).normalized())
		var pt := a.add_track(Animation.TYPE_POSITION_3D); a.track_set_path(pt, "S:hips")
		for i in n: a.position_track_insert_key(pt, i * dt, Vector3(raw.decode_float(ho + i * 12), raw.decode_float(ho + i * 12 + 4), raw.decode_float(ho + i * 12 + 8)))
		if float(e.v) > 0.0: speed_of[nm] = float(e.v)
		if lib.has_animation(nm): lib.remove_animation(nm)
		lib.add_animation(nm, a)

const FIST := ["cast", "reel", "holdup", "walk_detect", "walk_push", "paint", "fish", "knock", "guard", "jab", "cross", "hook", "kick", "swing", "stab", "block", "dodge", "drive", "aim", "fire", "lift", "scan", "phone", "smoke", "cheer"]
static func fingers(nm: String) -> Dictionary:
	if nm == "walk_phone": return {17: v(0, 0, -.09), 18: v(0, 0, .09), 19: v(0, 0, -.16), 20: v(0, 0, -.66), 21: v(.22, 0, -.55), 22: v(0, 0, -.55), 23: v(0, 0, .40), 24: v(0, 0, .50), 25: v(-.06, 0, -.15), 26: v(0, 0, -.15)}
	var c := 1.35 if nm in FIST else .40; var d := 1.5 if nm in FIST else .50; var t := .55 if nm in FIST else -.15
	if nm in ["jog", "run", "sprint"]: c = .85; d = .95; t = .0 # loosely closed
	return {17: v(0, 0, -.09), 18: v(0, 0, .09), 19: v(0, 0, -c), 20: v(0, 0, -d), 21: v(t * .4, 0, -t), 22: v(0, 0, -t), 23: v(0, 0, c), 24: v(0, 0, d), 25: v(t * .4, 0, t), 26: v(0, 0, t)}

static func v(x := 0.0, y := 0.0, z := 0.0) -> Vector3: return Vector3(x, y, z)
static func bump(t: float, a: float, b: float, c: float) -> float: # 0 -> 1 -> 0
	if t < a or t > c: return 0.0
	return smoothstep(a, b, t) if t < b else 1.0 - smoothstep(b, c, t)

## A stride worked out from where the feet must be, so planted feet never slide: hips ride over them, legs are solved to reach.
static func gait(n: String, t: float) -> Dictionary:
	var g: Dictionary = GAITS[n]; var hold: float = g.hold; var w := (t - hold * .5) * TAU; var c := cos(w) # right foot is mid-stance at t = hold / 2
	var air: float = 1.0 if hold < .5 else 0.0; var hy: float = -g.hipy * sin(t * TAU + (.9 if air < .5 else .3)); var roll: float = g.tilt * cos(w + .35); var side: float = g.sway * c; var pit: float = -g.lean * .38
	var fr := foot(g, t); var fl := foot(g, t + .5); var y: float = g.hip + g.sink * (-cos(2.0 * w) if air > .5 else cos(2.0 * w)); var o := {}
	for i in 2: # never higher than the planted legs can reach
		var f := fr if i == 0 else fl; var ph := fposmod(t + .5 * i, 1.0); var sx := 1.0 if i == 0 else -1.0; var hf := sx * HIP.x * sin(hy); var dx := f.x - hf; var mx: float = (THIGH + SHIN) * .9965
		if ph <= hold or air < .5: y = minf(y, f.y + sqrt(maxf(.01, mx * mx - dx * dx)) - HIP.y - sx * HIP.x * sin(roll))
	for i in 2:
		var f := fr if i == 0 else fl; var sx := 1.0 if i == 0 else -1.0; var hf := sx * HIP.x * sin(hy); var hh: float = y + HIP.y + sx * HIP.x * sin(roll); var dx := f.x - hf; var dy: float = hh - f.y; var d: float = clampf(sqrt(dx * dx + dy * dy), .12, (THIGH + SHIN) * .999)
		var ka := PI - acos(clampf((THIGH * THIGH + SHIN * SHIN - d * d) / (2 * THIGH * SHIN), -1, 1)); var ta := atan2(dx, dy) + acos(clampf((THIGH * THIGH + d * d - SHIN * SHIN) / (2 * THIGH * d), -1, 1)); var lat: float = (sx * g.wide - side - sx * HIP.x) / maxf(dy, .4)
		var ph := fposmod(t + .5 * i, 1.0); var toe: float = maxf(0.0, -f.z) * (1.0 if ph <= hold else maxf(0.0, 1.0 - (ph - hold) / (1.0 - hold) * 3.0))
		o[11 + i * 3] = v(ta - pit, -hy * .85 + sx * -.05, lat - roll * .8); o[12 + i * 3] = v(-ka); o[13 + i * 3] = v(f.z - (ta - ka), 0, -lat); o[27 + i] = v(minf(toe, .75))
	var tw: float = g.twist * sin(t * TAU + .55); var A: float = g.arm; var sr := -cos(t * TAU + .45); var sl := -sr; var ln: float = g.lean; var nod := cos(2.0 * w + .6)
	o.p = v(side, y - .95, 0); o[0] = v(pit, hy, roll); o[1] = v(-ln * .34 + nod * .010, tw * .45 - hy * .5, -roll * .62); o[2] = v(-ln * .28 + nod * .014, tw * .75 - hy * .5, -roll * .50); o[3] = v(ln * .38 - nod * .008, -tw * .40, 0); o[4] = v(ln * .56 - nod * .012, -tw * .75, roll * .15)
	if air > .5: # elbows stay bent and drive back; hands go from the hip to the lower chest, never higher
		for i in 2:
			var q: float = sr if i == 0 else sl; var sx := 1.0 if i == 0 else -1.0; var lag := sin(t * TAU + .45 + PI * i)
			o[5 + i * 3] = v(g.arb + A * q, sx * (g.turn + .07 * q), sx * (.075 - .02 * q)); o[6 + i * 3] = v(g.elb + g.elf * q, 0, 0); o[7 + i * 3] = v(.06 + .07 * lag, 0, 0)
		return o
	var ab := .05
	o[5] = v(A * (sr + .10), sr * .10, ab - .03 * sr); o[6] = v(g.elb + g.elf * maxf(-.35, sr + .1), 0, 0); o[7] = v(.10 - .12 * cos(t * TAU - .2), 0, 0); o[8] = v(A * (sl + .10), -sl * .10, -ab + .03 * sl); o[9] = v(g.elb + g.elf * maxf(-.35, sl + .1), 0, 0); o[10] = v(.10 + .12 * cos(t * TAU - .2), 0, 0)
	return o

## Bend a two-bone limb so its end lands on `to`, with the joint in the middle pointing towards `pole`. All in the space of the bone it hangs from. s: +1 bends forward (elbow), -1 backward (knee).
static func limb(from: Vector3, to: Vector3, pole: Vector3, l1: float, l2: float, s: float) -> Array:
	var d := to - from; var r := clampf(d.length(), absf(l1 - l2) + .01, (l1 + l2) * .9985); var bend := PI - acos(clampf((l1 * l1 + l2 * l2 - r * r) / (2.0 * l1 * l2), -1, 1)); var e1 := Vector3(0, -l1 - l2 * cos(bend), -l2 * sin(bend) * s).normalized(); var el := (Vector3.DOWN - e1 * Vector3.DOWN.dot(e1)).normalized() if bend > .02 else Vector3(0, 0, s)
	var w1 := d.normalized(); var w2 := (pole - w1 * pole.dot(w1)).normalized(); var A := Basis(e1, el, e1.cross(el)); var B := Basis(w1, w2, w1.cross(w2)); return [(B * A.transposed()).orthonormalized(), bend * s]
## Standing about, the way people do: weight on one leg, feet planted while the hips drift over them, hands somewhere.
static func stance(k: String, t: float) -> Dictionary:
	var w := t * TAU; var br := sin(w * 2.0); var dr := sin(w); var dc := cos(w + .6); var g: Array = {a = [.026, .050, 1.0], b = [-.022, -.040, -1.0], c = [.008, .012, 1.0], d = [.040, .085, 1.0], e = [-.020, -.045, -1.0], f = [.024, .040, 1.0], g = [-.030, -.055, -1.0]}[k]
	var side: float = g[2]; var hx: float = g[0] + .007 * dr; var roll: float = g[1] + .010 * dr; var yaw := {a = .10, b = -.08, c = .0, d = .14, e = -.10, f = .05, g = -.13}[k] as float + .014 * dc
	var o := {"p": v(hx, -.012 - .003 * absf(dr), .006), 0: v(.015, yaw, roll), 1: v(-.02 + br * .006, -yaw * .35 + .010 * dc, -roll * .75), 2: v(-.035 + br * .012, -yaw * .45, -roll * .55 - .006 * dr), 3: v(.03, 0, roll * .10), 4: v(.015 - br * .004, -yaw * .3 + .055 * sin(w + 1.1), roll * .35 + .014 * dc)}
	if k == "g": o[1].x -= .035; o[2].x -= .05; o[3].x -= .05; o[4].x += .035 # a bit of a slouch, chin down, eyes up
	if k == "c": o[1].x -= .05; o[2].x -= .02; o[4].x += .03
	var H := Basis.from_euler(o[0]); var hp: Vector3 = Vector3(0, .95, 0) + o.p; var Q1 := H * Basis.from_euler(o[1]); var Q2 := Q1 * Basis.from_euler(o[2]); var cp := hp + H * Vector3(0, .13, 0) + Q1 * Vector3(0, .17, 0)
	for i in 2:
		var sx := 1.0 if i == 0 else -1.0; var busy := sx == side; var ft := Vector3(sx * (.078 if busy else .112), .088, .012 if busy else -.075) + (Vector3(0, 0, .02) if k == "c" else Vector3.ZERO); var out := sx * (-.12 if busy else -.36)
		if k == "c": ft = Vector3(sx * .10, .088, .012); out = -sx * .22
		var q := limb(Vector3(sx * .083, -.03, 0), H.transposed() * (ft - hp), Vector3(sx * (.12 if busy else .34), 0, -1), THIGH, SHIN, -1.0); var S: Basis = q[0] * Basis(Vector3.RIGHT, q[1]); o[11 + i * 3] = (q[0] as Basis).get_euler(); o[12 + i * 3] = v(q[1]); o[13 + i * 3] = ((H * S).transposed() * Basis(Vector3.UP, out)).orthonormalized().get_euler()
	for i in 2: # arms: hanging by default. F: where the fingers point, U: where the thumb points
		var sx := 1.0 if i == 0 else -1.0; var at := Vector3(sx * .200, .912, -.030 - .006 * dr * sx); var pole := Vector3(sx * .45, 0, 1); var F := Vector3(-sx * .10, -1, -.16); var U := Vector3(-sx * .55, 0, -.85)
		match k:
			"b": at = Vector3(sx * .178, .955, -.055); pole = Vector3(sx * .8, 0, .9); F = Vector3(-sx * .30, -1, -.30)
			"c": at = Vector3(sx * .070, .915 + .016 * sx, .135); pole = Vector3(sx, 0, .35); F = Vector3(-sx * .75, -.65, .0); U = Vector3(-sx * .7, .7, 0)
			"d": if i == 0: at = Vector3(.186, 1.035, .010); pole = Vector3(1, 0, .75); F = Vector3(-.12, -.45, -.9); U = Vector3(0, .9, -.45)
			"e": at = Vector3(sx * .070, .965 + .012 * sx, -.165); pole = Vector3(sx, 0, .45); F = Vector3(-sx * .65, -.75, -.05); U = Vector3(-sx * .8, .6, 0)
			"f": at = Vector3(-.010, 1.180, -.180) if i == 0 else Vector3(.012, 1.140, -.222); pole = Vector3(sx, -.5, .25); F = Vector3(-sx, .16, .16); U = Vector3(sx * .15, 1, 0)
			"g": if i == 1: at = Vector3(-.178, .945, -.050); pole = Vector3(-.8, 0, .9); F = Vector3(.30, -1, -.30)
		var P := hp + H * (at - Vector3(0, .95, 0)); var cl := Basis.from_euler(v(0, 0, -sx * .09)); var sh := cl * Vector3(sx * .130, -.027, .014) + Vector3(sx * .026, .185, -.010); var q := limb(sh, Q2.transposed() * (P - cp), Q2.transposed() * (H * pole), .262, .250, 1.0)
		var A: Basis = Q2 * (q[0] as Basis) * Basis(Vector3.RIGHT, q[1]); var Y := -F.normalized(); var Z := -(U - U.project(Y)).normalized(); var h := (A.transposed() * H * Basis(Y.cross(Z), Y, Z)).orthonormalized(); var hq := h.get_rotation_quaternion(); var tw := 2.0 * atan2(hq.y, hq.w); tw = wrapf(tw, -PI, PI) * .55 # the forearm takes half of any twist
		o[5 + i * 3] = (cl.transposed() * (q[0] as Basis)).orthonormalized().get_euler() - v(0, 0, sx * .17); o[6 + i * 3] = (Basis(Vector3.RIGHT, q[1]) * Basis(Vector3.UP, tw)).get_euler(); o[7 + i * 3] = (Basis(Vector3.UP, -tw) * h).get_euler()
	return o

## Standing with the arms loose: what every gesture is laid over.
static func easy(t: float) -> Dictionary:
	var o := stance("a", t); var s := sin(t * TAU * 2.0)
	o[5] = v(.05 + s * .010, 0, .02); o[6] = v(.24); o[7] = v(0); o[8] = v(.02 + s * .010, 0, -.02); o[9] = v(.24); o[10] = v(0)
	return o

static func guard() -> Dictionary:
	return {"p": v(0, -.075, 0), 0: v(-.05, -.45, 0), 1: v(-.10, .05, 0), 2: v(-.12, .05, 0), 4: v(.12, .35, 0),
		11: v(-.18, -.1, .14), 12: v(-.42), 13: v(.35), 14: v(.50, 0, -.10), 15: v(-.52), 16: v(.05),
		5: v(.75, 0, .22), 6: v(2.05, 0, -.25), 7: v(.1), 8: v(1.0, 0, -.18), 9: v(1.75, 0, .25), 10: v(.1)}

static func add(p: Dictionary, q: Dictionary, k: float) -> Dictionary:
	for b in q: p[b] = p.get(b, Vector3.ZERO) + q[b] * k
	return p

static func frames(K: Array, t: float) -> Dictionary: # smooth run through a list of [when, pose]
	var i := 0
	while i < K.size() - 2 and t > K[i + 1][0]: i += 1
	var a: Dictionary = K[i][1]; var b: Dictionary = K[i + 1][1]; var k := smoothstep(0.0, 1.0, (t - K[i][0]) / (K[i + 1][0] - K[i][0])); var o := {}
	for q in ["p"] + BODY: o[q] = (a.get(q, Vector3.ZERO) as Vector3).lerp(b.get(q, Vector3.ZERO), k)
	return o
static func mixp(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var o := {}
	for x in a: o[x] = a[x].lerp(b.get(x, Vector3.ZERO), k)
	for x in b:
		if not o.has(x): o[x] = Vector3.ZERO.lerp(b[x], k)
	return o

static func pose(n: String, t: float) -> Dictionary:
	var w := t * TAU
	var s := sin(w); var c := cos(w)
	match n:
		"idle": return stance("a", t)
		"stand_a", "stand_b", "stand_c", "stand_d", "stand_e", "stand_f", "stand_g": return stance(n.right(1), t)
		"sad": return {"p": v(0, -.012 + s * .004, 0), 1: v(-.12), 2: v(-.16 + s * .02), 3: v(-.14), 4: v(-.28, s * .05, 0), 5: v(.10, 0, .06), 6: v(.18), 8: v(.10, 0, -.06), 9: v(.18), 11: v(.03, 0, .02), 12: v(-.08), 13: v(.05), 14: v(.03, 0, -.02), 15: v(-.08), 16: v(.05)}
		"idle2": return {"p": v(-.020, -.008 + s * .003, 0), 0: v(0, -.10, .045), 1: v(-.02 + s * .012, .03, -.03), 2: v(-.02 + s * .015, .05, -.03), 3: v(.02), 4: v(.02 - s * .01, .06 * sin(w * .5), 0), 5: v(.10 + s * .015, .2, .08), 6: v(.30), 8: v(-.06 + s * .015, 0, -.14), 9: v(.26), 11: v(.10, -.20, .09), 12: v(-.24), 13: v(.14), 14: v(.0, .10, -.02), 15: v(-.04), 16: v(.03)}
		"walk", "walk_f", "jog", "run", "sprint": return gait(n, t)
		"walk_old":
			var p := gait(n, t); p[4] += v(.10); return p
		"walk_phone": # thumbing a phone, eyes down
			var p := gait("walk", t); p.merge(Act.arm({ra = v(.112, 1.165 + .006 * sin(w * 2.0), -.248), rp = v(.22, -1, .30), rf = v(-.55, .36, -.75), rn = v(-.04, .74, .67)}), true); p[4] += v(-.36); p[3] += v(-.14); return p
		"walk_bag": # shopping in one hand: that arm hangs, the body leans away
			var p := gait("walk", t); p[8] = p[8] * .22 + v(.02, 0, -.04); p[9] = v(.08); p[1] += v(0, 0, -.035); p[2] += v(0, 0, -.03); return p
		"walk_cold": # hands deep in pockets, shoulders up
			var p := gait("walk", t); p[5] = v(-.10 + s * .03, .45, .16); p[6] = v(.78, 0, -.52); p[8] = v(-.10 - s * .03, -.45, -.16); p[9] = v(.78, 0, .52); p[2] += v(-.05); p[4] += v(-.06); return p
		"walk_limp": # quick off the bad right leg, long and heavy on the good one
			var tt := t + .055 * sin(TAU * t); var p := gait("walk", tt); var r := maxf(0.0, cos((tt - .3) * TAU)); var l := maxf(0.0, -cos((tt - .3) * TAU))
			p[0] += v(-.05 * r, 0, .075 * r - .02 * l); p[1] += v(-.10 * r, 0, -.09 * r); p[2] += v(-.05 * r, 0, -.05 * r); p[4] += v(-.10 * r, 0, .05 * r); p[5] = p[5] * .35 + v(.10, 0, .10); p[6] += v(.30, 0, -.10); p[8] = p[8] * 1.15; p[12] = p[12] * .55; return p
		"walk_sad":
			var p := gait("walk", t); p[1] += v(-.09); p[2] += v(-.12); p[3] += v(-.10); p[4] += v(-.20); p[5] = p[5] * .55; p[8] = p[8] * .55; return p
		"walk_detect": # sweeping the sand
			var p := gait("walk", t); p[5] = v(.52, .30 * s, .04 + .16 * s); p[6] = v(.42); p[8] = v(.10, 0, -.1); p[9] = v(.9, 0, .5); p[2] += v(-.05, .10 * s, 0); p[4] += v(-.34, .16 * s, 0); p[3] += v(-.10); return p
		"walk_push":
			var p := gait("walk", t); for q in [5, 8]: p[q] = v(.62 + s * .02, 0, .04 if q == 8 else -.04); p[6] = v(.80); p[9] = v(.80); p[1] += v(-.08); return p
		"yoga": # palms together, reach up, wide stance with arms out, bend to each side
			var A := {"p": v(0, -.006, 0), 5: v(.62, 0, -.18), 6: v(1.95, 0, -.62), 7: v(-.3), 8: v(.62, 0, .18), 9: v(1.95, 0, .62), 10: v(-.3), 4: v(-.05)}; var B := {"p": v(0, 0, 0), 2: v(.12), 1: v(.05), 4: v(.22), 5: v(2.88, 0, .02), 6: v(.18), 8: v(2.88, 0, -.02), 9: v(.18)}
			var C := {"p": v(0, -.055, 0), 5: v(.02, 0, 1.36), 6: v(.04), 8: v(.02, 0, -1.36), 9: v(.04), 11: v(0, 0, .34), 14: v(0, 0, -.34), 13: v(0, 0, -.34), 16: v(0, 0, .34), 4: v(.04, .5, 0)}; var D := {"p": v(.03, -.06, 0), 0: v(0, 0, -.05), 1: v(0, 0, -.22), 2: v(0, 0, -.26), 4: v(.05, 0, .1), 5: v(.10, 0, 2.55), 6: v(.15), 8: v(.12, 0, -.25), 9: v(.2), 11: v(0, 0, .39), 14: v(0, 0, -.29), 13: v(0, 0, -.34), 16: v(0, 0, .34)}
			var E := {"p": v(-.03, -.06, 0), 0: v(0, 0, .05), 1: v(0, 0, .22), 2: v(0, 0, .26), 4: v(.05, 0, -.1), 8: v(.10, 0, -2.55), 9: v(.15), 5: v(.12, 0, .25), 6: v(.2), 11: v(0, 0, .29), 14: v(0, 0, -.39), 13: v(0, 0, -.34), 16: v(0, 0, .34)}
			var L := [A, B, A, C, D, C, E, C]; var x := t * 8.0; var i := int(x) % 8; var k := smoothstep(.45, 1.0, x - floorf(x)); var o := {}; var a1: Dictionary = L[i]; var b1: Dictionary = L[(i + 1) % 8]
			for q in ["p"] + BODY: o[q] = (a1.get(q, Vector3.ZERO) as Vector3).lerp(b1.get(q, Vector3.ZERO), k)
			o[2] += v(sin(w * 3.0) * .012); return o
		"paint": return add(easy(t), {5: v(.95 + .08 * s, 0, -.02 + .10 * c), 6: v(.85 + .12 * c), 8: v(.42, 0, -.02), 9: v(1.35, 0, .62), 4: v(-.05 + .05 * s, .10 * sin(w * .5), .06), 2: v(0, -.06, 0)}, 1)
		"fish": return add(easy(t), {5: v(.55 + s * .02, 0, -.12), 6: v(1.12), 8: v(.62 + s * .02, 0, .22), 9: v(1.05, 0, .42), 4: v(-.10, .06 * s, 0), 1: v(-.03)}, 1)
		"cast": # up and back over the shoulder, then a long flick at the water
			var bk := bump(t, .0, .30, .46); var fw := bump(t, .38, .54, .95); return add(easy(t), {"p": v(0, -.02 * bk, .05 * bk - .06 * fw), 5: v(.55 + 1.75 * bk + .55 * fw, 0, -.12 - .10 * bk), 6: v(1.12 + .55 * bk - .85 * fw), 7: v(-.35 * bk + .25 * fw), 8: v(.62 + 1.25 * bk + .50 * fw, 0, .22), 9: v(1.05 + .45 * bk - .35 * fw, 0, .42), 1: v(-.03 + .10 * bk - .12 * fw), 2: v(.12 * bk - .14 * fw, -.22 * bk + .10 * fw, 0), 4: v(-.10 * bk, 0, 0), 11: v(.10 * fw), 12: v(-.12 * bk), 14: v(-.12 * fw)}, 1)
		"holdball": # both hands, chest high, bouncing on his toes a little
			return add(easy(t), {"p": v(0, -.03 + .012 * s, 0), 5: v(.62, 0, .10), 6: v(1.55), 8: v(.62, 0, -.10), 9: v(1.55), 1: v(-.03), 11: v(.14), 12: v(-.26), 13: v(.12), 14: v(.14), 15: v(-.26), 16: v(.12)}, 1)
		"shoot": # dip, up on the toes, and off the fingers
			var dp := bump(t, .0, .16, .34); var up := bump(t, .20, .42, 1.0); return add(easy(t), {"p": v(0, -.10 * dp + .10 * up, 0), 5: v(.62 + 1.95 * up, 0, .10), 6: v(1.55 - 1.25 * up + .15 * dp), 7: v(-.4 * bump(t, .34, .5, .8)), 8: v(.62 + 1.75 * up, 0, -.10), 9: v(1.55 - 1.05 * up + .15 * dp), 1: v(-.05 * up), 4: v(.18 * up), 11: v(.45 * dp), 12: v(-.85 * dp), 13: v(.4 * dp - .5 * up), 14: v(.45 * dp), 15: v(-.85 * dp), 16: v(.4 * dp - .5 * up)}, 1)
		"holdup": # look at the size of that
			return add(easy(t), {5: v(.66 + .03 * s, 0, .10), 6: v(1.10), 7: v(.10), 8: v(.10, 0, .10), 9: v(.35), 1: v(.05), 2: v(.05, -.08, 0), 4: v(.04, -.16, .10 + .02 * s), 14: v(.04)}, 1)
		"reel": # leaning back against it, left hand going round
			return add(easy(t), {"p": v(0, -.03, .05), 5: v(.92 + .05 * s, 0, -.10), 6: v(1.18), 7: v(-.18), 8: v(.72 + .07 * c, 0, .16), 9: v(1.18 + .16 * s, 0, .50 + .10 * c), 1: v(.10), 2: v(.10, .05 * s, 0), 4: v(-.12), 11: v(.10), 12: v(-.20), 14: v(-.02), 15: v(-.20)}, 1)
		"pet": # down on one knee, ruffling
			return {"p": v(.02, -.47, .05), 0: v(-.10), 1: v(-.20 + s * .01), 2: v(-.14), 3: v(-.04), 4: v(-.10, .06 * s, .08), 5: v(.98 + .10 * sin(w * 4.0), 0, -.10 + .08 * cos(w * 4.0)), 6: v(.42 + .14 * sin(w * 4.0 + .8)), 8: v(.62, 0, -.10), 9: v(.95, 0, .35), 11: v(1.52, 0, .10), 12: v(-1.52), 13: v(.10), 14: v(.18, 0, -.08), 15: v(-1.78), 16: v(-.42)}
		"knock": var k3 := bump(t, .0, .28, .36) if t < .3 else (1.0 if t < .72 else 1.0 - smoothstep(.72, 1.0, t)); var r3 := absf(sin(clampf((t - .26) / .44, 0, 1) * PI * 3.0)); return add(easy(t), {5: v((1.02 + r3 * .06) * k3, 0, -.06 * k3), 6: v((1.32 - r3 * .34) * k3), 7: v(.2 * r3 * k3), 2: v(-.03 * k3, .10 * k3, 0)}, 1)
		"guitar": # strumming hand over the hole, other hand up the neck
			var st := sin(w * 4.0); return add(easy(t), {"p": v(s * .012, 0, 0), 5: v(.12, .52, .12), 6: v(1.18 + st * .10, 0, -.52), 7: v(-.1, 0, st * .16), 8: v(.55, -.10, -.34), 9: v(1.52, 0, .18 + .06 * sin(w * 2.0)), 10: v(0, -.6, 0), 4: v(-.12 + .05 * sin(w * 2.0), -.12, .05 * s), 11: v(0, 0, 0), 2: v(-.04, .06 * s, 0), 13: v(.10 * maxf(0.0, sin(w * 4.0)))}, 1)
		"preach": var pk := sin(w * 2.0); return add(easy(t), {5: v(1.55 + .45 * pk, 0, .30), 6: v(.95 - .30 * pk), 8: v(.75 + .35 * s, 0, -.40), 9: v(1.10 - .2 * s), 4: v(.10 + .06 * pk, .22 * s, 0), 2: v(.02, .12 * s, 0), 1: v(-.03 * pk)}, 1)
		"tea": # a gentle turn on the spot, arms round nobody in particular
			var b3 := absf(sin(w * 2.0)); return {"p": v(s * .035, -.012 - b3 * .012, 0), 0: v(0, .10 * s, .05 * s), 1: v(0, 0, -.04 * s), 2: v(.02, .05 * s, -.04 * s), 4: v(.03, 0, .08 * s), 5: v(.92, 0, .26 + .03 * s), 6: v(.52, 0, -.42), 8: v(1.12, 0, -.34 + .03 * s), 9: v(.46, 0, .20), 11: v(.10 * maxf(0.0, s), 0, .03), 12: v(-.22 * maxf(0.0, s) - .04), 13: v(.05), 14: v(.10 * maxf(0.0, -s), 0, -.03), 15: v(-.22 * maxf(0.0, -s) - .04), 16: v(.05)}
		"scale": # up and over a fence: reach, haul, press, swing the legs, drop
			return frames([[.0, {"p": v(0, -.10, 0), 1: v(-.12), 5: v(1.2), 6: v(.9), 8: v(1.2), 9: v(.9), 11: v(.55), 12: v(-.75), 13: v(.2), 14: v(.55), 15: v(-.75), 16: v(.2)}],
				[.16, {"p": v(0, .04, 0), 2: v(.05), 4: v(.35), 5: v(2.75, 0, .05), 6: v(.15), 8: v(2.75, 0, -.05), 9: v(.15), 11: v(1.15, 0, .15), 12: v(-1.35), 13: v(.3), 14: v(-.10), 15: v(-.15), 16: v(-.6)}],
				[.36, {"p": v(0, 0, 0), 1: v(-.10), 4: v(.15), 5: v(1.75, 0, .15), 6: v(1.55), 8: v(1.75, 0, -.15), 9: v(1.55), 11: v(.70, 0, .12), 12: v(-1.15), 13: v(.1), 14: v(1.25, 0, -.18), 15: v(-1.55), 16: v(.2)}],
				[.54, {"p": v(0, 0, 0), 0: v(-.45), 1: v(-.30), 2: v(-.15), 4: v(.35), 5: v(.40, 0, .22), 6: v(.45), 8: v(.40, 0, -.22), 9: v(.45), 11: v(1.45, .3, .35), 12: v(-1.45), 13: v(.2), 14: v(.25), 15: v(-.50), 16: v(-.4)}],
				[.70, {"p": v(0, 0, 0), 0: v(-.20, .25, 0), 1: v(-.20), 4: v(-.10), 5: v(-.20, 0, .30), 6: v(.35), 8: v(.55, 0, -.25), 9: v(.6), 11: v(1.20, 0, .10), 12: v(-.90), 13: v(-.2), 14: v(1.05, 0, -.10), 15: v(-1.30), 16: v(-.1)}],
				[.84, {"p": v(0, 0, 0), 1: v(-.12), 4: v(-.22), 5: v(.65, 0, .55), 6: v(.7), 8: v(.65, 0, -.55), 9: v(.7), 11: v(.40, 0, .06), 12: v(-.45), 13: v(-.35), 14: v(.32, 0, -.06), 15: v(-.40), 16: v(-.35)}],
				[1.0, {"p": v(0, -.16, 0), 0: v(-.12), 1: v(-.18), 4: v(-.05), 5: v(.45, 0, .30), 6: v(.75), 8: v(.45, 0, -.30), 9: v(.75), 11: v(.72, 0, .06), 12: v(-1.0), 13: v(.28), 14: v(.68, 0, -.06), 15: v(-.98), 16: v(.30)}]], t)
		"vault": # one hand down, legs swept past
			return frames([[.0, {"p": v(0, -.08, 0), 1: v(-.15), 5: v(.6), 6: v(.9), 8: v(-.3), 9: v(.9), 11: v(.7), 12: v(-.8), 14: v(-.3), 15: v(-.3)}],
				[.30, {"p": v(0, .02, 0), 0: v(-.30, 0, -.20), 1: v(-.15, 0, -.15), 5: v(.65, 0, .18), 6: v(.12), 8: v(.6, 0, -.65), 9: v(.6), 11: v(.95, 0, -.25), 12: v(-1.1), 14: v(.65, 0, -.55), 15: v(-.8)}],
				[.60, {"p": v(0, .02, 0), 0: v(-.12, 0, -.35), 1: v(-.10, 0, -.10), 5: v(.05, 0, .28), 6: v(.10), 8: v(.8, 0, -.8), 9: v(.5), 11: v(1.15, 0, -.35), 12: v(-.75), 14: v(1.0, 0, -.60), 15: v(-.65)}],
				[1.0, {"p": v(0, -.12, 0), 1: v(-.14), 5: v(.2, 0, .2), 6: v(.8), 8: v(.4, 0, -.25), 9: v(.8), 11: v(.72), 12: v(-.95), 13: v(.25), 14: v(.25), 15: v(-.65), 16: v(-.1)}]], t)
		"listen": return add(easy(t), {4: v(-.05, .18, .16), 3: v(-.08), 2: v(-.06), 5: v(.10), 6: v(.35)}, 1)
		"sneak":
			var p := gait(n, t); p[5] += v(.45); p[8] += v(.45); p[4] += v(.12); return p
		"cycle": # feet follow the pedals: each leg solved from the hip to the pedal
			var p := {"p": v(0, .055, .235), 0: v(-.30), 1: v(-.20), 2: v(-.16), 4: v(.50), 5: v(.98, 0, -.10), 6: v(.22), 7: v(.2), 8: v(.98, 0, .10), 9: v(.22), 10: v(.2)}
			for sd in 2:
				var a := w + (PI if sd == 0 else 0.0); var foot := Vector2(-.02 - sin(a) * .165, .29 + cos(a) * .165 + .10); var hip := Vector2(.235, .985); var d := foot - hip; var L := clampf(d.length(), .3, .845); var A := .435; var B := .42
				var th := atan2(-d.x, -d.y) + acos(clampf((A * A + L * L - B * B) / (2 * A * L), -1, 1)); var kn := PI - acos(clampf((A * A + B * B - L * L) / (2 * A * B), -1, 1)); var i := 11 if sd == 0 else 14
				p[i] = v(th + .30, 0, .02 if sd == 0 else -.02); p[i + 1] = v(-kn); p[i + 2] = v(kn - th + .06 + sin(a) * .16)
			return p
		"scootride": return {"p": v(0, -.03, 0), 1: v(-.04 + s * .01), 2: v(-.03), 4: v(.04), 5: v(.70, 0, -.02), 6: v(.62), 8: v(.70, 0, .02), 9: v(.62), 11: v(.34, 0, .0), 12: v(-.30), 13: v(-.02), 14: v(-.16, 0, .0), 15: v(-.24), 16: v(.38)}
		"slide": # sat down, leaning back, legs straight out in front
			return {"p": v(0, -.80, 0), 1: v(.10 + s * .02), 2: v(.08), 4: v(-.10), 11: v(1.52 + s * .03, 0, .08), 12: v(-.10), 14: v(1.56 - s * .03, 0, -.08), 15: v(-.14), 5: v(1.9 + s * .10, 0, .35), 6: v(.35), 8: v(1.9 - s * .10, 0, -.35), 9: v(.35)}
		"sit", "drive", "type", "read":
			var p := {"p": v(0, -.44, 0), 1: v(-.05 + s * .01), 2: v(-.05), 4: v(.05), 11: v(1.5, 0, .10), 12: v(-1.45), 14: v(1.5, 0, -.10), 15: v(-1.45), 5: v(.45, 0, .08), 6: v(.75), 8: v(.45, 0, -.08), 9: v(.75)}
			if n == "drive": add(p, {5: v(.72 + s * .03, 0, -.08), 6: v(.18), 8: v(.72 - s * .03, 0, .08), 9: v(.18), 11: v(-.15), 14: v(-.10), 12: v(.45), 15: v(.4), 1: v(.18)}, 1)
			if n == "type": add(p, {5: v(.35 + s * .05), 6: v(.45 + c * .06), 8: v(.35 - s * .05), 9: v(.45 - c * .06), 4: v(-.15)}, 1)
			if n == "read": add(p, {5: v(.5, 0, -.12), 6: v(.7), 8: v(.5, 0, .12), 9: v(.7), 4: v(-.42, s * .08, 0), 1: v(-.10)}, 1)
			return p
		"browse": # takes something off the shelf, thinks about it, puts it back
			var re := bump(t, .08, .17, .27) + bump(t, .70, .79, .89); var ho := smoothstep(.20, .30, t) * (1.0 - smoothstep(.70, .78, t)); var fr := 1.0 - ho
			return add(easy(t), {"p": v(.018 * sin(w), -.012 * re, 0), 1: v(-.04 * re), 2: v(-.06 * re, .16 * re, 0), 5: v(1.22 * re + .46 * ho, 0, -.10 * ho - .02 * re), 6: v(.22 * re + 1.28 * ho, 0, -.18 * ho), 7: v(.12 * ho, .18 * ho * sin(w * 2.0), 0), 8: v(.40 * ho, 0, .16 * ho), 9: v(1.18 * ho, 0, .34 * ho), 4: v(-.36 * ho - .03 * fr, fr * .30 * sin(w * 1.0 + .6), .05 * ho), 3: v(-.08 * ho), 13: v(.05 * re)}, 1)
		"lie": # along the sofa, one knee up, a hand behind the head
			return {"p": v(0, -.80, 0), 0: v(1.57), 1: v(-.10), 2: v(-.10 + s * .02), 3: v(-.14), 4: v(-.30, .22 + .10 * sin(w), 0), 5: v(2.55, 0, .62), 6: v(2.05, 0, -.3), 8: v(.16, 0, -.10), 9: v(.95, 0, .55), 11: v(1.02, 0, .10 + .04 * s), 12: v(-1.78), 13: v(.35), 14: v(.10, 0, -.06), 15: v(-.12), 16: v(-.35)}
		"sofa": # slouched, one arm along the back of it, foot going
			return {"p": v(0, -.455, .02), 0: v(.20, .05, 0), 1: v(.05 + s * .008), 2: v(-.06 + s * .010, 0, .03), 3: v(-.10), 4: v(-.08, .22 * sin(w * .5 + .4) * sin(w), .04), 5: v(-.28, 0, 1.18 + .02 * s), 6: v(.42, 0, .10), 7: v(-.10, 0, -.2), 8: v(.42, 0, -.12), 9: v(.66 + .03 * c), 11: v(1.28, 0, .20), 12: v(-1.34), 13: v(.02), 14: v(1.62, 0, .16), 15: v(-1.12), 16: v(-.16 + .10 * sin(w * 4.0))}
		"dine":
			var up := bump(t, .06, .17, .30) + bump(t, .42, .53, .66); var ch := sin(w * 9.0) * .02 * (1.0 - up)
			return add(pose("sit", t), {1: v(-.06 - .04 * up), 2: v(-.05 * up), 4: v(-.20 + .10 * up + ch, .16 * sin(w), 0), 5: v(.26 + .42 * up, 0, -.10 * up), 6: v(.42 + .86 * up, 0, -.20 - .26 * up), 7: v(-.10 * up), 8: v(.28), 9: v(.42, 0, .22)}, 1)
		"chatsit":
			var gs := maxf(0.0, sin(w)) ; var g2 := maxf(0.0, sin(w * 2.0 + 1.0)) * (1.0 - gs)
			return add(pose("sit", t), {1: v(-.05 * gs), 2: v(-.03, .08 * s, 0), 4: v(.03 - .05 * sin(w * 3.0) * gs, .14 * c, .04 * s), 5: v(.16 + .26 * gs, 0, .10 * gs), 6: v(.35 + .40 * gs + .10 * sin(w * 4.0) * gs, 0, -.24 * gs), 7: v(0, .3 * gs, 0), 8: v(.10 + .22 * g2, 0, -.06 * g2), 9: v(.30 + .42 * g2, 0, .20)}, 1)
		"serve": # busy hands, then a look up at whoever is next
			var bz := 1.0 - bump(t, .62, .74, .92)
			return add(easy(t), {1: v(-.05 * bz), 2: v(-.08 * bz, .10 * sin(w * 2.0) * bz, 0), 4: v(-.30 * bz, .10 * sin(w * 2.0), 0), 5: v(.52 + .14 * sin(w * 4.0) * bz, 0, -.06), 6: v(.98 - .16 * sin(w * 4.0) * bz, 0, -.16), 8: v(.50 - .14 * sin(w * 4.0 + .7) * bz, 0, .06), 9: v(1.0 + .14 * sin(w * 4.0 + .7) * bz, 0, .16)}, 1)
		"lounge": # sat on the grass, one knee up, leaning back on a hand
			return {"p": v(0, -.835, 0), 0: v(.16, .06, 0), 1: v(.10 + s * .008), 2: v(-.10 + s * .012), 3: v(-.06), 4: v(-.06 + c * .03, .16 * s, 0), 11: v(1.92, 0, .14), 12: v(-1.62), 13: v(-.42), 14: v(1.40, 0, -.16), 15: v(-.12), 16: v(-.10), 5: v(.95 + s * .05, 0, -.05), 6: v(.62 + c * .05), 8: v(-.62, 0, -.30), 9: v(.06), 10: v(-.85)}
		"talk": return add(easy(t), {5: v(.45 + s * .22, 0, .05), 6: v(1.0 + c * .35, 0, -.2), 8: v(.15 + c * .1), 9: v(.35), 4: v(s * .06, c * .08, 0), 2: v(0, s * .06, 0)}, 1)
		"phone": return add(easy(t), {5: v(.72, 0, -.16), 6: v(1.45), 4: v(-.38 + s * .02), 3: v(-.12)}, 1)
		"scan": return add(easy(0), {0: v(0, s * .10, 0), 2: v(-.10, s * .22, 0), 4: v(-.22, s * .1, 0), 5: v(.75 - c * .2, 0, .10 + s * .25), 6: v(.95 + c * .15), 8: v(.75 + c * .2, 0, -.10 + s * .25), 9: v(.95 - c * .15)}, 1)
		"dance":
			var b2 := absf(sin(w * 2))
			return {"p": v(s * .05, -.03 - b2 * .05, 0), 0: v(0, s * .25, s * .10), 1: v(0, -s * .1, -s * .1), 2: v(-.05, -s * .25, 0), 4: v(b2 * .12, 0, s * .1), 5: v(1.2 + s * .8, 0, .45), 6: v(1.5), 8: v(1.2 - s * .8, 0, -.45), 9: v(1.5), 11: v(.2 + b2 * .15, 0, .12), 12: v(-.35 - b2 * .3), 13: v(.15), 14: v(.2 + b2 * .15, 0, -.12), 15: v(-.35 - b2 * .3), 16: v(.15)}
		"cheer": return {"p": v(0, absf(s) * .06, 0), 2: v(.1), 4: v(.2), 5: v(2.7 + s * .2, 0, .3), 6: v(.5), 8: v(2.7 - s * .2, 0, -.3), 9: v(.5), 11: v(.1), 12: v(-.2), 14: v(.1), 15: v(-.2)}
		"smoke":
			var k := bump(t, .1, .3, .6)
			return add(easy(t), {5: v(.35 + k * .55, 0, k * .1), 6: v(1.0 + k * 1.15, 0, -.25 * k), 4: v(k * .12), 8: v(.2), 9: v(.5)}, 1)
		"lean": return {"p": v(0, -.05, .06), 0: v(.12), 1: v(.05), 2: v(-.08 + s * .01), 4: v(-.05), 5: v(.45, 0, .25), 6: v(1.5, 0, -1.1), 8: v(.45, 0, -.25), 9: v(1.5, 0, 1.1), 11: v(.25), 12: v(-.15), 14: v(.75, 0, -.05), 15: v(-1.35), 16: v(.5)}
		"guard": return add(guard(), {"p": v(0, absf(s) * .018, 0), 5: v(s * .06), 8: v(-s * .06)}, 1)
		"jab":
			var k := bump(t, 0, .35, 1)
			return mixp(guard(), {"p": v(0, -.09, -.10), 0: v(-.1, -.75, 0), 1: v(-.15, -.1, 0), 2: v(-.15, -.35, 0), 4: v(.1, .9, 0), 5: v(.8, 0, .25), 6: v(2.1, 0, -.25), 8: v(1.68, 0, .15), 9: v(.08), 11: v(-.4, 0, .12), 12: v(-.25), 13: v(.5), 14: v(.65, 0, -.1), 15: v(-.6)}, k)
		"cross":
			var k := bump(t, 0, .4, 1)
			return mixp(guard(), {"p": v(0, -.10, -.14), 0: v(-.12, .55, 0), 1: v(-.18, .25, 0), 2: v(-.18, .4, 0), 4: v(.15, -.9, 0), 5: v(1.68, 0, -.15), 6: v(.05), 8: v(.9, 0, -.2), 9: v(2.1, 0, .25), 11: v(-.55, 0, .1), 12: v(-.35), 13: v(.7), 14: v(.6, 0, -.1), 15: v(-.65)}, k)
		"hook":
			var k := bump(t, 0, .45, 1)
			return mixp(guard(), {"p": v(0, -.12, -.12), 0: v(-.1, -1.0, .1), 1: v(-.1, -.3, 0), 2: v(-.1, -.5, 0), 4: v(.1, 1.2, 0), 5: v(.8, 0, .25), 6: v(2.1), 8: v(1.5, 0, -.75), 9: v(1.5, 0, .6), 11: v(-.4, 0, .1), 12: v(-.4), 14: v(.6), 15: v(-.7)}, k)
		"kick":
			var k := bump(t, 0, .45, 1)
			return mixp(guard(), {"p": v(0, -.03, -.05), 0: v(.35, .9, 0), 1: v(.1), 2: v(-.1, -.3, 0), 4: v(-.2, -.5, 0), 5: v(.2, 0, .7), 6: v(1.2), 8: v(.9, 0, -.4), 9: v(1.6), 11: v(1.55, 0, .25), 12: v(-.05), 13: v(-.4), 14: v(-.2), 15: v(-.12)}, k)
		"swing":
			var a := smoothstep(0, .32, t) * (1.0 - smoothstep(.32, .58, t)); var k := smoothstep(.32, .56, t) * (1.0 - smoothstep(.72, 1.0, t))
			var p := mixp(guard(), {"p": v(0, -.05, .04), 0: v(0, -.75, 0), 2: v(.05, -.6, 0), 4: v(0, 1.0, 0), 5: v(2.5, 0, .5), 6: v(1.4), 8: v(1.6, 0, .3), 9: v(1.3), 11: v(-.2), 12: v(-.3), 14: v(.4), 15: v(-.5)}, a)
			return mixp(p, {"p": v(0, -.13, -.16), 0: v(-.2, .6, 0), 1: v(-.2, .2, 0), 2: v(-.2, .5, 0), 4: v(.2, -.8, 0), 5: v(1.15, 0, -.5), 6: v(.25), 8: v(.6, 0, -.3), 9: v(1.5), 11: v(-.5), 12: v(-.4), 14: v(.7), 15: v(-.8)}, k)
		"stab": return pose("cross", t)
		"hit":
			var k := bump(t, 0, .25, 1)
			return mixp(guard(), {"p": v(0, -.08, .10), 0: v(.2, .2, 0), 1: v(.25), 2: v(.25, .3, 0), 4: v(.45, .5, .2), 5: v(.2, 0, .6), 6: v(.9), 8: v(.3, 0, -.6), 9: v(.9), 11: v(.35), 12: v(-.5), 14: v(-.2), 15: v(-.3)}, k)
		"block": return {"p": v(0, -.12, .02), 0: v(-.1, -.3, 0), 1: v(-.2), 2: v(-.25), 4: v(-.15, .25, 0), 5: v(1.35, 0, -.12), 6: v(2.0, 0, -.2), 8: v(1.35, 0, .12), 9: v(2.0, 0, .2), 11: v(.0, 0, .12), 12: v(-.55), 13: v(.4), 14: v(.55, 0, -.1), 15: v(-.7)}
		"dodge":
			var k := bump(t, 0, .4, 1)
			return mixp(guard(), {"p": v(0, -.26, .12), 0: v(-.3), 1: v(-.35), 2: v(-.3), 4: v(.5), 5: v(1.1, 0, .1), 6: v(2.1), 8: v(1.1, 0, -.1), 9: v(2.1), 11: v(.9), 12: v(-1.4), 13: v(.5), 14: v(1.0), 15: v(-1.3), 16: v(.3)}, k)
		"trip", "trip_up": # pushed from behind: a lunge, then hands and knees; up again through one knee
			var lunge := {"p": v(0, -.17, -.16), 0: v(-.42), 1: v(-.26), 2: v(-.16), 4: v(.42), 5: v(.95, 0, .16), 6: v(.62), 7: v(.7), 8: v(.55, 0, -.20), 9: v(.80), 10: v(.6), 11: v(1.10), 12: v(-1.05), 13: v(.25), 14: v(-.25), 15: v(-.62), 16: v(-.55), 28: v(.6)}
			var fours := {"p": v(0, -.485, -.34), 0: v(-1.33), 1: v(-.06), 2: v(-.05), 3: v(.10), 4: v(.42), 5: v(1.30, 0, .10), 6: v(.22), 7: v(1.25), 8: v(1.38, 0, -.10), 9: v(.18), 10: v(1.20), 11: v(1.43, 0, .06), 12: v(-1.58), 13: v(-.75), 14: v(1.27, 0, -.06), 15: v(-1.46), 16: v(-.75)}
			if n == "trip": return mixp(mixp(pose("idle", 0), lunge, smoothstep(0, .42, t)), fours, smoothstep(.36, .86, t))
			var knee := {"p": v(0, -.41, -.16), 0: v(-.34), 1: v(-.18), 2: v(-.10), 4: v(.22), 5: v(.55, 0, .06), 6: v(.95), 7: v(.3), 8: v(.12, 0, -.10), 9: v(.55), 11: v(1.72, 0, .05), 12: v(-1.42), 13: v(.05), 14: v(.10, 0, -.05), 15: v(-1.55), 16: v(-.62), 28: v(.9)}
			return mixp(mixp(fours, knee, smoothstep(.08, .52, t)), pose("idle", 0), smoothstep(.50, 1, t))
		"sleep": return {"p": v(0, -.80, .0), 0: v(1.57), 2: v(-.02 + s * .02), 4: v(-.05, .2, 0), 5: v(.05, 0, .16), 6: v(.6, 0, -.6), 8: v(.05, 0, -.14), 9: v(.15), 11: v(.03, 0, .05), 14: v(.03, 0, -.05)}
		"getup":
			if t < .55: return mixp(pose("dead", 0), {"p": v(0, -.5, .1), 0: v(-.5), 1: v(-.4), 2: v(-.3), 4: v(.4), 5: v(.6, 0, .2), 6: v(.3), 8: v(.6, 0, -.2), 9: v(.3), 11: v(1.9), 12: v(-2.0), 14: v(.6), 15: v(-1.9), 16: v(.6)}, smoothstep(0, .55, t))
			return mixp({"p": v(0, -.5, .1), 0: v(-.5), 1: v(-.4), 2: v(-.3), 4: v(.4), 5: v(.6, 0, .2), 6: v(.3), 8: v(.6, 0, -.2), 9: v(.3), 11: v(1.9), 12: v(-2.0), 14: v(.6), 15: v(-1.9), 16: v(.6)}, guard(), smoothstep(.55, 1, t))
		"aim", "fire":
			var k := bump(t, 0, .2, 1) if n == "fire" else 0.0
			return {"p": v(0, -.04, 0), 0: v(0, -.35, 0), 1: v(-.02, .1, 0), 2: v(-.05 + k * .08, .15, 0), 4: v(.02, .1, 0), 5: v(1.52 + k * .22, 0, -.14), 6: v(.10 + k * .2), 8: v(1.42 + k * .2, 0, .42), 9: v(.35 + k * .1, 0, .1), 11: v(-.15, 0, .1), 12: v(-.15), 14: v(.3, 0, -.1), 15: v(-.3)}
		"handsup": return {"p": v(0, -.02, 0), 1: v(.03), 4: v(-.05, s * .15, 0), 5: v(2.6 + s * .05, 0, .45), 6: v(.75), 8: v(2.6 - s * .05, 0, -.45), 9: v(.75), 11: v(.05, 0, .06), 12: v(-.15), 14: v(.05, 0, -.06), 15: v(-.15)}
		"pick", "use":
			var k := bump(t, 0, .45, 1)
			return mixp(pose("idle", 0), {"p": v(0, -.05, 0), 1: v(-.25), 2: v(-.25, .2, 0), 4: v(.1), 5: v(1.15, 0, .05), 6: v(.45), 8: v(.3, 0, -.1), 9: v(.5), 11: v(.1), 12: v(-.3), 14: v(.3), 15: v(-.4)}, k)
		"jump", "fall": return {"p": v(0, -.02, 0), 1: v(-.1), 2: v(-.05), 4: v(.1), 5: v(.10, 0, .26), 6: v(.85), 8: v(.32, 0, -.24), 9: v(.95), 11: v(.58), 12: v(-.88), 13: v(-.25), 14: v(-.12), 15: v(-.62), 16: v(-.45)}
		"swim": return {"p": v(0, -.25, 0), 0: v(-1.25), 2: v(.2), 4: v(.8), 5: v(1.6 + s * 1.2, 0, .5), 6: v(.6), 8: v(1.6 - s * 1.2, 0, -.5), 9: v(.6), 11: v(s * .3), 12: v(-.3), 14: v(-s * .3), 15: v(-.3)}
		"cuffed": return {"p": v(0, -.02, 0), 1: v(-.15), 2: v(-.15), 3: v(-.1), 4: v(-.3), 5: v(-.45, 0, -.12), 6: v(.45, 0, -.7), 8: v(-.45, 0, .12), 9: v(.45, 0, .7), 11: v(.03), 12: v(-.08), 14: v(.03), 15: v(-.08)}
		"lift":
			var k := .5 - .5 * c
			return {"p": v(0, -.05, 0), 2: v(.05), 4: v(.1), 5: v(1.0 + k * 1.7, 0, .5 - k * .1), 6: v(1.9 - k * 1.6), 8: v(1.0 + k * 1.7, 0, -.5 + k * .1), 9: v(1.9 - k * 1.6), 11: v(.12, 0, .14), 12: v(-.25), 14: v(.12, 0, -.14), 15: v(-.25)}
		"pray": return add(pose("sad", t), {5: v(.6, 0, -.25), 6: v(1.7, 0, -.2), 8: v(.6, 0, .25), 9: v(1.7, 0, .2)}, 1)
	return {}
