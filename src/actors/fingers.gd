class_name Fingers
extends RefCounted
## Real hands: three joints to every finger. The clips only say how far the knuckles, the tips and the thumb are closed; this spreads that over
## fifteen joints a hand. When something is held, a grip worked out for that very thing takes over, so nothing ever passes through a finger.

static var D := {}
static var _ax := []      # per side, per joint: the axis it bends about
static var _grip := {}    # kind -> {a: 15 bends, s: spread, w: thumb swing, w2, at: Transform3D of the thing}
var skel: Skeleton3D
var first := 0            # the first finger bone; right hand first, thumb to little finger
var grip := ""
var amt := 0.0
var tuck := Vector2.ZERO # thumb and fingers together, on the way into a pocket
var _was := [Vector3.ONE * 9, Vector3.ONE * 9]
var _old := ""
var load_ := Vector2.ZERO # something hanging from this hand, whatever else is going on: right, left
var _lo := Vector2.ZERO
var ease_ := 0.0; var _ez := 0.0 # nothing to do: the fingers fall into the soft curl of an idle hand

static func load_data() -> void:
	if not D.is_empty(): return
	D = JSON.parse_string(FileAccess.get_file_as_string("res://assets/people/hand.json"))
	for s in 2:
		var l := []; for a in D.axis: l.append(Vector3(a[0], a[1], a[2]).normalized() if s == 0 else Vector3(a[0], -a[1], -a[2]).normalized())
		_ax.append(l)
	for k in D.grips: var g: Dictionary = D.grips[k]; var m: Array = g.at; _grip[k] = {a = g.a, s = g.s, w = g.w, w2 = g.w2, at = Transform3D(Basis(Vector3(m[0], m[1], m[2]), Vector3(m[3], m[4], m[5]), Vector3(m[6], m[7], m[8])), Vector3(m[9], m[10], m[11]))}
	var gl: Dictionary = _grip.phone.duplicate(true); gl.a[3] = .56; gl.a[4] = .22; gl.a[5] = .16; _grip.glass = gl; var fl: Dictionary = gl.duplicate(true); for i in range(3, 15): fl.a[i] = [.30, .10, .06][i % 3]
	_grip.flat = fl # an open folding phone lies across the fingers.
	# a smartphone seen close: the first finger stays round the edge and off the glass

func _init(s: Skeleton3D) -> void: load_data(); skel = s; first = s.find_bone("h1_r")
static func place(kind: String) -> Variant: load_data(); return _grip[kind].at if _grip.has(kind) else null

## How far shut the clip wants this hand: knuckles, tips, thumb.
func dials(side: int) -> Vector3:
	var sx := -1.0 if side == 0 else 1.0; var b := 19 + side * 4; var o := Vector3.ZERO
	for i in 3: var q := skel.get_bone_pose_rotation([b, b + 1, b + 3][i]); o[i] = sx * 2.0 * atan2(q.z, q.w)
	return Vector3(wrapf(o.x, -PI, PI), wrapf(o.y, -PI, PI), wrapf(o.z, -PI, PI))

func step(d: float) -> void:
	if first < 0: return
	var on := _grip.has(grip); if on: _old = grip
	var before := amt; amt = move_toward(amt, 1.0 if on else 0.0, d * 9.0)
	var e0 := _ez; _ez = move_toward(_ez, ease_, d * 4.0)
	for side in 2:
		var l0 := _lo[side]; _lo[side] = move_toward(l0, load_[side], d * 7.0); var c := dials(side).lerp(Vector3(.10, .16, .50), tuck[side]); if c.distance_squared_to(_was[side]) < .00004 and (side == 1 or before == amt) and l0 == _lo[side] and e0 == _ez: continue
		_was[side] = c; if _lo[side] > 0.0 and (side == 1 or not on): bend(side, c, _lo[side], "bat")
		else: bend(side, c, amt if side == 0 else 0.0, _old)

func bend(side: int, c: Vector3, g: float, what := "") -> void:
	var sx := 1.0 if side == 0 else -1.0; var A: Array = _ax[side]; var b := first + side * 15; var G: Dictionary = _grip.get(what, {}); if G.is_empty(): g = 0.0
	var op := 1.0 - clampf(c.x, 0.0, 1.0); var up := maxf(c.z, 0.0); var dn := minf(c.z, 0.0); var sw := c.z * 1.15; var sw2 := 0.0
	for i in 5:
		var a := Vector3(c.z * .55, .10 + up * .9 + dn * .3, .16 + up * 1.1 + dn * .5) if i == 0 else Vector3(.06 + .035 * (i - 1) + c.x * (.94 + .05 * (i - 1)), .14 + .03 * (i - 1) + c.y * (1.0 + .03 * (i - 1)), .07 + .02 * (i - 1) + c.y * .62); var sp: float = [0.0, .05, 0.0, -.045, -.10][i] * op
		if _ez > 0.0: var k := _ez * op; a += (Vector3(.16, .10, .14) if i == 0 else Vector3(.16 + .075 * (i - 1), .26 + .05 * (i - 1), .16 + .03 * (i - 1))) * k; sp *= 1.0 - .75 * k; if i == 0: sw += .20 * k
		if g > 0.0:
			a = a.lerp(Vector3(G.a[i * 3], G.a[i * 3 + 1], G.a[i * 3 + 2]), g); sp = lerpf(sp, G.s[i], g)
			if i == 0: a.x += clampf(c.z - .55, 0.0, .3) * .30 * g; sw = lerpf(sw, G.w, g); sw2 = lerpf(0.0, G.w2, g)
		var r := Quaternion(A[i * 3], a.x); r = (Quaternion(Vector3.UP, sw * sx) * Quaternion(Vector3.RIGHT, sw2) if i == 0 else Quaternion(Vector3.RIGHT, sp)) * r
		skel.set_bone_pose_rotation(b + i * 3, r); skel.set_bone_pose_rotation(b + i * 3 + 1, Quaternion(A[i * 3 + 1], a.y)); skel.set_bone_pose_rotation(b + i * 3 + 2, Quaternion(A[i * 3 + 2], a.z))
