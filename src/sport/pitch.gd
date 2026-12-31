class_name Pitch
extends RefCounted
## A football match with nothing on screen: the ball, everybody's legs and brains, and the laws of the game. The console game and the real thing both run on it.
## Team 0 starts off attacking towards +x. Distances in metres. ctl is what the person playing wants; cmd() is them pressing something.
class P extends RefCounted: # somebody on the pitch
	var side := 0; var i := 0; var nm := ""; var num := 1; var role := "m"; var slot := Vector2.ZERO; var pos := Vector3.ZERO; var v := Vector3.ZERO; var yaw := 0.0; var to := Vector3.ZERO; var hurry := 1.0
	var pac := 60.0; var pas := 60.0; var sho := 60.0; var dri := 60.0; var def := 60.0; var kee := 20.0; var stam := 100.0; var st := ""; var stt := 0.0; var cool := 0.0; var kick := {}; var want := {}; var act := ""; var actn := 0; var acts := 1.0; var next := 0.0; var run_ := 0.0; var off := false; var yel := 0; var hold := 0.0; var mark: P = null; var tele := false; var it := 9.0
	var g := 0; var a := 0; var sh := 0; var pc := 0; var pt := 0; var tk := 0; var sv := 0; var rate := 6.0; var id := ""
	func fwd() -> Vector3: return Vector3(-sin(yaw), 0, -cos(yaw))
	func does(c: String, sp := 1.0) -> void: act = c; actn += 1; acts = sp
const FORM := {"4-4-2": [[.2, -.72, "d"], [.17, -.25, "d"], [.17, .25, "d"], [.2, .72, "d"], [.5, -.78, "w"], [.44, -.24, "m"], [.44, .24, "m"], [.5, .78, "w"], [.76, -.2, "f"], [.74, .22, "f"]], "4-3-3": [[.2, -.74, "d"], [.17, -.25, "d"], [.17, .25, "d"], [.2, .74, "d"], [.45, -.40, "m"], [.38, 0, "m"], [.45, .40, "m"], [.72, -.74, "w"], [.78, 0, "f"], [.72, .74, "w"]], "4-2-3-1": [[.2, -.74, "d"], [.17, -.25, "d"], [.17, .25, "d"], [.2, .74, "d"], [.37, -.26, "m"], [.37, .26, "m"], [.60, -.72, "w"], [.60, 0, "m"], [.60, .72, "w"], [.79, 0, "f"]], "3-5-2": [[.17, -.42, "d"], [.15, 0, "d"], [.17, .42, "d"], [.46, -.84, "w"], [.42, -.30, "m"], [.36, 0, "m"], [.42, .30, "m"], [.46, .84, "w"], [.76, -.2, "f"], [.76, .22, "f"]], "5-3-2": [[.22, -.82, "d"], [.15, -.40, "d"], [.14, 0, "d"], [.15, .40, "d"], [.22, .82, "d"], [.44, -.42, "m"], [.40, 0, "m"], [.44, .42, "m"], [.72, -.2, "f"], [.72, .22, "f"]],
	"2-3-1": [[.2, -.42, "d"], [.2, .42, "d"], [.48, -.74, "w"], [.42, 0, "m"], [.48, .74, "w"], [.76, 0, "f"]], "3-2-1": [[.2, -.62, "d"], [.17, 0, "d"], [.2, .62, "d"], [.46, -.36, "m"], [.46, .36, "m"], [.74, 0, "f"]], "2-2-2": [[.2, -.42, "d"], [.2, .42, "d"], [.46, -.50, "m"], [.46, .50, "m"], [.75, -.36, "f"], [.75, .36, "f"]]}
const G_ := 9.8; const BR := .11
var hl := 50.0; var hw := 32.0; var gw := 3.66; var gh := 2.44; var bx := 16.5; var bw := 20.0; var each := 11; var T := [[], []]; var all: Array = []; var bp := Vector3(0, BR, 0); var bv := Vector3.ZERO; var curl := 0.0; var own: P = null; var last: P = null; var before: P = null; var score := [0, 0]; var clock := 0.0; var half := 1; var dur := 150.0; var phase := "off"; var dead := {}; var pt := 0.0; var time := 0.0; var R := RandomNumberGenerator.new(); var skill := [.5, .5]; var me: P = null; var human := -1; var locked := false; var ctl := {stick = Vector2.ZERO, sprint = false, press = false}; var ev := []; var form := ["4-4-2", "4-4-2"]; var mood := [0.0, 0.0] # mood: -1 sit back, 1 everybody up
var path := []; var pth := 0.0; var offs := []; var hot := {}; var shot := {}; var poss := [0.0, 0.0]; var stat := [{sh = 0, on = 0, cor = 0, foul = 0, off = 0}, {sh = 0, on = 0, cor = 0, foul = 0, off = 0}]; var over := false; var cup := false; var pens := {}; var spin := Vector3.ZERO; var pal := [{}, {}]; var add_ := 0.0; var kicked := 0; var offside := true; var goals := []
# ------------------------------------------------------------ setting out
func D(s: int) -> float: return (1.0 if s == 0 else -1.0) * (1.0 if half % 2 == 1 else -1.0)
func say_(k: String, a = null, b = null) -> void: ev.append([k, a, b])
func small(n: int) -> void: each = n; hl = 31.0; hw = 21.0; gw = 3.0; gh = 2.2; bx = 11.0; bw = 13.0; offside = false ## a park pitch
func team(s: int, l: Array, f := "4-4-2") -> void: ## l: eleven {nm, num, pac, pas, sho, dri, def, kee, id}, keeper first
	T[s].clear(); form[s] = f
	for i in each:
		var p := P.new(); p.side = s; p.i = i; var q: Dictionary = l[i]; for k in q: if k in ["nm", "num", "pac", "pas", "sho", "dri", "def", "kee", "id"]: p.set(k, q[k])
		if i == 0: p.role = "k"; p.slot = Vector2(.03, 0)
		else: var z: Array = FORM[f][i - 1]; p.role = z[2]; p.slot = Vector2(z[0], z[1])
		p.next = R.randf() * .3; T[s].append(p)
	all = T[0] + T[1]
func reform(s: int, f: String) -> void: form[s] = f; for i in range(1, each): var z: Array = FORM[f][i - 1]; T[s][i].role = z[2]; T[s][i].slot = Vector2(z[0], z[1])
func w(s: int, x: float, z: float) -> Vector3: return Vector3((x * 2.0 - 1.0) * hl * D(s), 0, z * hw * D(s)) ## x: 0 own goal, 1 theirs
func goal(s: int) -> Vector3: return Vector3(-hl * D(s), 0, 0) ## the one they defend
func up(s: int, p: Vector3) -> float: return (p.x * D(s) / hl + 1.0) * .5 ## how far up the pitch, 0 to 1
func inbox(s: int, p: Vector3, m := 0.0) -> bool: return hl + p.x * D(s) < bx + m and absf(p.z) < bw + m and hl + p.x * D(s) > -1.0 ## in the box that side s defends
func keeper(s: int) -> P: return T[s][0]
static func flat(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
func start(first := 0) -> void: hot.first = first; _off(first, true)
func _off(s: int, snap := false) -> void: ## a kick off for this side
	phase = "set"; own = null; bv = Vector3.ZERO; dead = {k = "off", s = s, at = Vector3.ZERO, t = 0.0, by = null}; offs.clear(); shot = {}
	for p: P in all:
		p.kick = {}; p.want = {}; p.st = ""; p.to = w(p.side, minf(p.slot.x * .56 + .02, .47), p.slot.y * .9); if p.role == "k": p.to = w(p.side, .03, 0)
	var l: Array = T[s].filter(func(q): return not q.off); var a: P = l[-1]; dead.by = a; a.to = Vector3(-.5 * D(s), 0, .3); (l[-2] as P).to = w(s, .46, .16)
	if snap: for p: P in all: p.pos = p.to; p.v = Vector3.ZERO; p.yaw = atan2(-D(p.side), 0.0); p.tele = true
	bp = Vector3(0, BR, 0)
# ------------------------------------------------------------ every step
func tick(d: float) -> void:
	time += d; pt += d; if over: _legs(d); return
	match phase:
		"play": clock += d * (45.0 * 60.0 / dur); if own: poss[own.side] += d; hot.last = own.side
		"goal":
			_ball(d); _legs(d)
			if pt > 5.2: phase = "set"; pt = 0.0; _off(1 - int(dead.s))
			return
		"half", "full":
			_legs(d)
			if phase == "half" and pt > 3.2: half += 1; pt = 0.0; _off(1 - int(hot.first) if half % 2 == 0 else int(hot.first), true); say_("second")
			return
		"pens": _pens(d); return
	if phase == "set": _dead(d); _legs(d); return
	pth -= d; if pth <= 0.0 or path.is_empty(): _path(); pth = .12
	_minds(d); _legs(d); _ball(d); _touches(); _laws()
	if clock >= 45.0 * 60.0 * half * (1.0 if half < 3 else 1.0) + add_ * 60.0 and (own == null or absf(bp.x) < hl - 24.0) and shot.is_empty(): _whistle()
func _whistle() -> void:
	pt = 0.0; own = null; add_ = 0.0; for p: P in all: p.kick = {}; p.want = {}; p.st = ""
	if half == 1: phase = "half"; clock = 2700.0; say_("half")
	elif cup and score[0] == score[1]: phase = "pens"; pens = {n = [0, 0], g = [[], []], s = R.randi() % 2, st = "walk", t = 0.0, by = null}; say_("pens"); _line()
	else: phase = "full"; over = true; say_("full")
func _path() -> void: ## where the ball is going to be, a tenth of a second at a time
	path.clear(); var p := bp; var v := bv; for i in 28: path.append(p); var q := _fly(p, v, .1, curl); p = q[0]; v = q[1]
func _fly(p: Vector3, v: Vector3, d: float, c: float) -> Array:
	if p.y > BR + .02 or v.y > .6:
		v.y -= G_ * d; v -= v * (.012 * v.length()) * d; v += Vector3(-v.z, 0, v.x) * c * d; p += v * d
		if p.y < BR: p.y = BR; v.y = -v.y * .52 if v.y < -1.2 else 0.0; v.x *= .78; v.z *= .78
	else:
		p.y = BR; v.y = 0.0; var s := v.length(); if s > 0.0: v = v / s * maxf(0.0, s - (1.5 + s * .32) * d)
		v += Vector3(-v.z, 0, v.x) * c * .3 * d; p += v * d
	return [p, v]
func _ball(d: float) -> void:
	curl *= 1.0 - d * .8
	if own:
		var p := own; var s := p.v.length(); var f := p.fwd(); if p.role == "k" and p.hold > 0.0: bp = bp.lerp(p.pos + f * .36 + Vector3(0, 1.12, 0), 1.0 - exp(-20.0 * d)); bv = Vector3.ZERO; return
		var reach := .46 + .055 * s * (.55 + .45 * sin(time * 9.0)) * (1.35 if s > 6.4 else 1.0); var want_ := p.pos + f * reach; want_.y = BR; var was := bp; bp = bp.lerp(want_, 1.0 - exp(-(16.0 if p.kick.is_empty() else 22.0) * d)); bp.y = lerpf(bp.y, BR, .3); bv = (bp - was) / maxf(d, .001); spin = bv; return
	var was := bp; var q := _fly(bp, bv, d, curl); bp = q[0]; bv = q[1]; spin = bv
	if phase == "goal" or absf(bp.x) > hl + .3: # the net
		if absf(bp.z) < gw + .3 and bp.y < gh + .2 and absf(was.x) > hl - .5:
			var x := signf(bp.x); if absf(bp.x) > hl + 1.7: bp.x = x * (hl + 1.7); bv.x *= -.08; bv *= .5
			if absf(bp.z) > gw - .1 and absf(bp.x) > hl + .1: bp.z = signf(bp.z) * (gw - .1); bv.z *= -.1
			if bp.y > gh - .1 and absf(bp.x) > hl + .1: bp.y = gh - .1; bv.y = minf(bv.y, 0) * .3
	for sx in [-1.0, 1.0]: # woodwork
		if absf(bp.x - sx * hl) > .5: continue
		for sz in [-1.0, 1.0]:
			var c := Vector2(sx * hl, sz * gw); var a := Vector2(bp.x, bp.z) - c; if a.length() < .19 and bp.y < gh: var n := a.normalized() if a.length() > .001 else Vector2(-sx, 0); var vv := Vector2(bv.x, bv.z); if vv.dot(n) < 0.0: vv = vv.bounce(n) * .72; bv.x = vv.x; bv.z = vv.y; var o := c + n * .2; bp.x = o.x; bp.z = o.y; say_("post"); shot = {}
		var h := Vector2(bp.x - sx * hl, bp.y - gh); if h.length() < .19 and absf(bp.z) < gw: var n := h.normalized() if h.length() > .001 else Vector2(-sx, 0); var vv := Vector2(bv.x, bv.y); if vv.dot(n) < 0.0: vv = vv.bounce(n) * .72; bv.x = vv.x; bv.y = vv.y; say_("post"); shot = {}
# ------------------------------------------------------------ legs
func top(p: P, sprint: bool) -> float: return (5.1 + p.pac * .012) * (1.0 if not sprint else 1.26 + p.pac * .0011) * (.86 + .14 * p.stam / 100.0) * (.93 if own == p else 1.0)
func _legs(d: float) -> void:
	for p: P in all:
		p.tele = false; if p.off: continue
		p.cool = maxf(0.0, p.cool - d); p.stt -= d; if p.stt <= 0.0 and p.st != "": _stand(p)
		var go := Vector3.ZERO; var turn := 9.0; var sp := false
		if not p.want.is_empty(): p.want.t -= d; if p.want.t <= 0.0: p.want = {}
		if p.st != "":
			var dv := p.v; match p.st:
				"slide": p.v = p.v.move_toward(Vector3.ZERO, d * 7.0)
				"dive": p.v = p.v.move_toward(Vector3.ZERO, d * (1.0 if p.stt > .7 else 9.0))
				"down", "joy": p.v = p.v.move_toward(Vector3.ZERO, d * (9.0 if p.st == "down" else 3.0))
				"poke", "head", "skill": p.v = p.v.move_toward(dv * .9, d * 5.0)
				_: p.v = p.v.move_toward(Vector3.ZERO, d * 14.0)
			p.pos += p.v * d; continue
		if p == me and human >= 0 and phase == "play" and not over:
			var s: Vector2 = ctl.stick; go = Vector3(s.x, 0, s.y); sp = ctl.sprint and p.stam > 6.0
			if s.length() < .12: # left alone he'll go and meet a pass by himself
				if own == null and (hot.get("to") == p or (locked and hot.get("to") == p)): go = (p.to - p.pos) * .8; go.y = 0; sp = go.length() > 3.0; go = go.limit_length(1.0)
				else: go = Vector3.ZERO
			go = go * top(p, sp)
		else:
			var g := p.to - p.pos; g.y = 0; var far := g.length(); sp = p.hurry > 1.0 and far > 2.0 and p.stam > 12.0; go = g / maxf(far, .01) * minf(top(p, sp) * minf(p.hurry, 1.0), far * 2.6); if far < .25: go = Vector3.ZERO
		if not p.kick.is_empty(): go *= .55
		p.stam = clampf(p.stam + ((-2.1 if sp and p.v.length() > 5.0 else (.55 if p.v.length() < 3.0 else -.12)) * d * (150.0 / dur)), 0, 100)
		var acc := (15.0 + p.pac * .05) * (.72 if own == p and p.v.length() > 5.6 else 1.0); p.v = p.v.move_toward(go, acc * d); p.pos += p.v * d
		var look := p.v if p.v.length() > .9 else bp - p.pos; if not p.kick.is_empty(): look = p.kick.dir; turn = 14.0
		elif p.role == "k" and own != p: look = bp - p.pos
		if look.length() > .1: p.yaw = lerp_angle(p.yaw, atan2(-look.x, -look.z), 1.0 - exp(-turn * d))
		if not p.kick.is_empty(): p.kick.t -= d; if p.kick.t <= 0.0: _strike(p)
	for i in all.size(): # nobody stands inside anybody
		var a: P = all[i]; if a.off or a.st == "slide" or a.st == "dive": continue
		for j in range(i + 1, all.size()):
			var b: P = all[j]; if b.off or b.st in ["slide", "dive"]: continue
			var x := b.pos.x - a.pos.x; if absf(x) > .62: continue
			var z := b.pos.z - a.pos.z; var l := x * x + z * z; if l < .38 and l > .0001: l = sqrt(l); var n := Vector3(x / l, 0, z / l) * (.62 - l) * .5; a.pos -= n; b.pos += n
	for p: P in all: p.pos.x = clampf(p.pos.x, -hl - 3.5, hl + 3.5); p.pos.z = clampf(p.pos.z, -hw - 3.0, hw + 3.0)
func _stand(p: P) -> void: var was := p.st; p.st = ""; if was == "dive": p.st = "up"; p.stt = .5; p.does("f_up", 1.3) if own != p else null
func _stun(p: P, s: String, t: float) -> void: p.st = s; p.stt = t; p.kick = {}
# ------------------------------------------------------------ kicking
func cmd(k: String, pow_ := .5, aim := Vector2.ZERO) -> void: ## the person playing: pass thru lob shoot poke slide skill call
	var p := me; if p == null or p.off: return
	var a := Vector3(aim.x, 0, aim.y); if a.length() < .2: a = Vector3(ctl.stick.x, 0, ctl.stick.y); if a.length() < .2: a = p.fwd()
	if phase == "pens":
		if pens.st == "aim" and pens.by.side == human: pens.go = [k, pow_, a]
		elif pens.st == "aim": pens.dive = a.z
		return
	if phase == "set":
		if dead.get("by") == p and dead.get("ready", false): _restart(k, pow_, a)
		return
	if phase != "play" or p.st != "": return
	if k in ["pass", "thru", "lob", "shoot"]:
		if own == p:
			_swing(p, k, a.normalized(), pow_)
			if k == "shoot" and aim.length() < .2 and not p.kick.is_empty() and p.kick.k == k: # just a tap: he picks a corner himself, the stick only has to lean
				var kp := keeper(1 - p.side); var sd: float = signf(a.z) if absf(a.z) > .55 else (-1.0 if kp.pos.z > 0.0 else 1.0); p.kick.z = (gw - .5) * sd * (1.0 if R.randf() < .55 + p.sho * .0042 else R.randf_range(-.5, .8)); p.kick.p = maxf(p.kick.p, clampf(.30 + flat(p.pos, goal(1 - p.side)) * .021, .3, .85))
		elif own == null or own.side != p.side: p.want = {k = k, a = a.normalized(), p = pow_, t = .8} # first time, when it gets here
		return
	match k:
		"call": if own != p and own and own.side == p.side: hot.call = time; hot.deep = pow_ > .5 # wants it, in to feet or over the top
		"poke": _poke(p)
		"slide": _slide(p, a.normalized())
		"skill": if own == p: _trick(p, a)
func _trick(p: P, a: Vector3) -> void:
	var side_ := signf(p.fwd().cross(a).y); if side_ == 0.0 or absf(p.fwd().cross(a.normalized()).y) < .2: side_ = [1.0, -1.0][R.randi() % 2]
	var r := p.fwd().rotated(Vector3.UP, side_ * .85); p.does("f_step" if side_ < 0 else "f_step_l", 1.25); _stun(p, "skill", .30); p.v = r * (5.2 + p.dri * .022); p.yaw = atan2(-r.x, -r.z)
	for q: P in T[1 - p.side]: if q.st == "" and q.role != "k" and flat(q.pos, p.pos) < 2.4 and R.randf() < .30 + p.dri * .006 - q.def * .003: _stun(q, "beat", .55)
func ahead(p: P, a: Vector3, k: String) -> P: ## who a ball that way is for
	var best: P = null; var bs := -1e9
	for q: P in T[p.side]:
		if q == p or q.off or q.st in ["down", "slide"]: continue
		var v := q.pos + q.v * .5 - p.pos; v.y = 0; var l := v.length(); if l < 2.5: continue
		var c := v.dot(a) / l; if c < (.55 if k != "lob" else .5): continue
		var s := c * 26.0 - absf(l - (13.0 if k == "pass" else 26.0)) * (.34 if k == "pass" else .16) - _shut(p.pos, q.pos, p.side) * (3.0 if k != "lob" else .5); if k == "thru": s += up(p.side, q.pos) * 14.0
		if s > bs: bs = s; best = q
	return best
func _shut(a: Vector3, b: Vector3, s: int) -> float: ## how many of theirs are in the way of a ball along the grass
	var n := 0.0; var ab := b - a; ab.y = 0; var l := ab.length(); if l < .5: return 0.0
	ab /= l
	for q: P in T[1 - s]:
		var v := q.pos - a; var x := v.x * ab.x + v.z * ab.z; if x < .8 or x > l - .3: continue
		var y := absf(v.x * ab.z - v.z * ab.x); var r := 1.1 + x * .075; if y < r: n += 1.0 - y / r * .5
	return n
func _swing(p: P, k: String, a: Vector3, pow_: float, to: P = null) -> void: ## start the leg going
	if not p.kick.is_empty(): return
	var t := {"pass": .11, "thru": .13, "lob": .19, "shoot": .22}[k] as float; if to == null and k != "shoot": to = ahead(p, a, k)
	p.kick = {k = k, dir = a if to == null else (to.pos - p.pos).normalized(), p = pow_, t = t, to = to, aim = a}; p.does({"pass": "f_pass", "thru": "f_pass", "lob": "f_shoot", "shoot": "f_shoot"}[k], 1.5 if k == "pass" or k == "thru" else 1.12)
func _strike(p: P) -> void: ## boot meets ball
	var k := p.kick; p.kick = {}; if own != p or (p.role == "k" and p.hold > 0.0 and k.k == "x"): return
	own = null; p.hold = 0.0; p.cool = .42; bp = p.pos + p.fwd() * .55 + Vector3(0, BR if bp.y < .4 else bp.y, 0); _boot(p, k)
func _boot(p: P, k: Dictionary) -> void:
	kicked += 1; before = last if last != p else before; last = p; curl = 0.0; shot = {}; hot.to = null; var to: P = k.get("to"); var near := _near(p.pos, 1 - p.side, 2.2); var err: float = (.020 + .06 * near) * (1.25 - p.pas * .0085) * (1.35 - skill[p.side] * .7 if p.side != human else 1.0); var a: Vector3 = k.dir; a.y = 0; a = a.normalized(); _onside(p)
	match k.k:
		"shoot": _shoot(p, k, near); return
		"clear": bv = a.rotated(Vector3.UP, R.randf_range(-.3, .3)) * R.randf_range(17, 22) + Vector3(0, R.randf_range(7, 10), 0); say_("boot", p, .8); _path(); return
	p.pt += 1; var goal_ := p.pos + a * lerpf(12, 40, k.p)
	if to:
		var l := flat(p.pos, to.pos); var sp := clampf(8.0 + l * .62, 10.0, 24.0); var t := l / (sp * .78); goal_ = to.pos + to.v * minf(t, 1.4) * .9
		if k.k == "thru": var f := Vector3(D(p.side), 0, 0).lerp(to.v.normalized() if to.v.length() > 2.0 else Vector3(D(p.side), 0, 0), .5).normalized(); goal_ = to.pos + to.v * .4 + f * clampf(5.0 + l * .20, 5.0, 11.0); goal_.x = clampf(goal_.x, -hl + 4, hl - 4); goal_.z = clampf(goal_.z, -hw + 2, hw - 2); to.run_ = 2.2
		hot.to = to; to.to = goal_
	a = goal_ - p.pos; a.y = 0; var l2 := a.length(); a = (a / maxf(l2, .1)).rotated(Vector3.UP, R.randfn(0, err))
	if k.k == "lob": var t = clampf(l2 / 17.0, .85, 2.1) * lerpf(.94, 1.06, k.p); var vh = l2 * 1.05 / t; bv = a * vh * (1.0 + R.randfn(0, err)); bv.y = G_ * t * .5 + (.35 if to else 0.0); curl = R.randf_range(-.05, .05)
	else: # weighted to get there with something left on it
		var v0 := clampf(sqrt(l2 * 2.0 * 2.6 + 26.0) + l2 * .30, 7.5, 27.0); bv = a * v0 * (1.0 + R.randfn(0, err * .7)); bv.y = .3
	say_("kick", p, clampf(bv.length() / 26.0, .3, 1)); _path()
func _shoot(p: P, k: Dictionary, near: float) -> void:
	var g := goal(1 - p.side); var dst := flat(p.pos, g); var a: Vector3 = k.get("aim", k.dir); var pw: float = clampf(k.p, 0, 1); p.sh += 1; stat[p.side].sh += 1; var tz := 0.0
	if a.x * D(p.side) > .05 or absf(a.z) > .5: tz = clampf(a.z * 1.35, -1, 1) * (gw - .35) # up the stick is that side of the goal
	if p.side != human or k.has("z"): tz = k.get("z", tz)
	var tight := absf(p.pos.z) / maxf(hl - absf(p.pos.x), 2.0); var err: float = (.022 + near * .035 + maxf(0, tight - 1.2) * .02 + (.03 if pw > .88 else 0.0)) * (1.55 - p.sho * .011) * (1.0 if p.side == human else 1.25 - skill[p.side] * .4)
	var to := Vector3(g.x, 0, tz); var v := to - bp; v.y = 0; var l := v.length(); var sp := lerpf(17.0, 30.0, pw) * (.90 + p.sho * .0014) * (.86 if near > 1.0 else 1.0); var t := l / sp * 1.10; var hgt := lerpf(.25, 2.2, clampf(pw * 1.05 + R.randf_range(-.18, .10), 0, 1.12)) + maxf(0.0, pw - .9) * 9.0
	if k.has("h"): hgt = k.h
	v = (v / l).rotated(Vector3.UP, R.randfn(0, err)); bv = v * sp; bv.y = (hgt - bp.y) / t + G_ * t * .5 + R.randfn(0, err) * sp * .55; if absf(tz) > 1.0 and dst > 13.0: var c := -signf(tz) * D(p.side) * .10; curl = c; bv = bv.rotated(Vector3.UP, c * t * .5)
	shot = {by = p, t = 0.0, on = false}; say_("shot", p, sp); _path(); var x := _cross(1 - p.side); if not x.is_empty(): _brace(1 - p.side, x)
func _cross(s: int) -> Dictionary: ## where and when it'll cross the line that side s is guarding
	var gx := goal(s).x; var p := bp; var v := bv; var c := curl; var t := 0.0
	while t < 1.9:
		var q := _fly(p, v, .03, c); var n: Vector3 = q[0]; t += .03; if (n.x - gx) * (p.x - gx) <= 0.0: var ok_: bool = absf(n.z) < gw + .05 and n.y < gh + .05; return {z = n.z, y = n.y, t = t, on = ok_, near = absf(n.z) < gw + 1.2 and n.y < gh + .8}
		p = n; v = q[1]
	return {}
func _brace(s: int, x: Dictionary) -> void: ## the keeper makes up his mind, once per shot
	var k := keeper(s); if k.off: return
	if x.on: stat[1 - s].on += 1; shot.on = true
	if not x.near or k.st != "": return
	var out := absf(k.pos.x - goal(s).x); var f := clampf(1.0 - out / maxf(absf(bp.x - goal(s).x), .5), .2, 1.0); var z := lerpf(bp.z, x.z, f); var t: float = x.t * f; var see: float = .275 - k.kee * .0012 + (1.0 - skill[s]) * .05 * float(s != human); var need := maxf(0.0, absf(z - k.pos.z) - .62) + maxf(0.0, x.y - 1.9) * .8 + (.25 if x.y < .5 else 0.0); var can := maxf(0.0, t - see) * (4.0 + k.kee * .026); var got := can > need and need < 2.65 and R.randf() < .965
	k.set_meta("dive", {z = z, y = lerpf(bp.y, x.y, f), t = t, see = see, need = need, got = got and x.near, done = false, on = x.on, x = k.pos.x})
func _onside(p: P) -> void: ## who's standing where he shouldn't be as it's played
	offs.clear(); if not offside or dead.get("free", false): dead.free = false; return
	var s := p.side; var l = T[1 - s].filter(func(q): return not q.off).map(func(q): return up(s, q.pos)); l.sort(); var ln: float = maxf(maxf(l[-2], .5), up(s, bp)); for q: P in T[s]: if q != p and not q.off and up(s, q.pos) > ln + .004: offs.append(q)
func _near(p: Vector3, s: int, r: float) -> float:
	var n := 0.0; for q: P in T[s]: if not q.off and q.st != "down": var l := flat(q.pos, p); if l < r: n += 1.0 - l / r * .6
	return n
# ------------------------------------------------------------ boots, heads and gloves
func _touches() -> void:
	for p: P in all: # dives come off (or don't) as the ball gets there
		if p.role != "k" or not p.has_meta("dive"): continue
		var q: Dictionary = p.get_meta("dive"); q.t -= 1.0 / 60.0; q.see -= 1.0 / 60.0; var side_ := signf(q.z - p.pos.z)
		if not q.done and q.see <= 0.0 and q.t < .46:
			q.done = true; var reach := absf(q.z - p.pos.z); if reach > .75 and p.st == "": var right := (Vector3(0, 0, side_).dot(p.fwd().cross(Vector3.UP))) > 0.0; p.yaw = atan2(-signf(bp.x - p.pos.x), 0.0); right = Vector3(0, 0, side_).dot(p.fwd().cross(Vector3.UP)) > 0.0; p.does(("f_dive" if q.y > .8 else "f_low") + ("" if right else "_l"), 1.0 if q.t > .3 else 1.25); _stun(p, "dive", 1.15); p.v = Vector3(0, 0, side_) * clampf((reach - 1.05) / maxf(q.t, .12), .4, 5.6)
			elif p.st == "": p.does("f_grab", 1.4); p.v = Vector3.ZERO
		if q.t <= 0.0:
			p.remove_meta("dive"); if not q.got or own != null: continue
			if absf(bp.x - p.pos.x) > 2.2: continue
			p.sv += 1; var hold_: bool = bv.length() < 21.0 + p.kee * .06 and q.need < 1.1 and R.randf() < .45 + p.kee * .004; last = p; offs.clear(); shot = {}; say_("save", p, hold_)
			if hold_: _grab(p)
			else: var out := signf(-goal(p.side).x) * R.randf_range(2.0, 6.0); bv = Vector3(out if q.need < 1.9 else -out * .7, R.randf_range(1.5, 4.0), side_ * R.randf_range(5, 10)); curl = 0.0; p.cool = .5; _path()
	if own: # somebody might take it off him
		if own.role == "k" and own.hold > 0.0: return
		if flat(own.pos, bp) > 2.2: own = null; return
		return
	var who: P = null; var bd := 9.0
	for p: P in all:
		if p.off or p.cool > 0.0 or p.st in ["down", "slide", "dive", "beat", "joy", "up"]: continue
		var dx := flat(p.pos + p.fwd() * .2, bp); var hands := p.role == "k" and inbox(p.side, p.pos) and not (last and last.side == p.side and last != p and not shot.is_empty()); var r := .78 if not hands else 1.05; var hi := 1.05 if not hands else 2.35
		if p == me and human >= 0: r += .10
		if dx < r + (.35 if bp.y > 1.25 else 0.0) and bp.y < (hi if hands else 2.45) and dx < bd: bd = dx; who = p
	if who == null: return
	if who in offs: _give("fk", 1 - who.side, who.pos); stat[who.side].off += 1; say_("offside", who); return
	var k := who; var hands := k.role == "k" and inbox(k.side, k.pos); var sp := (bv - k.v).length()
	if hands: _grab(k); return
	if bp.y > 1.05: _nod(k); return
	if not k.want.is_empty(): var q := k.want; k.want = {}; own = k; last = k if last == k else last; k.kick = {k = q.k, dir = q.a, aim = q.a, p = q.p, t = .02, to = ahead(k, q.a, q.k) if q.k != "shoot" else null}; k.does("f_shoot" if q.k in ["shoot", "lob"] else "f_pass", 1.6); return
	var miss := clampf((sp - 13.0) * .022 - k.dri * .0016, 0.0, .7) * (.4 if hot.get("to") == k else 1.0); if hot.get("to") != k and last and last.side != k.side: miss += .10 if sp > 9.0 else 0.0
	if R.randf() < miss: bv = bv * -.12 + k.v * .4 + Vector3(R.randf_range(-3, 3), 1.0, R.randf_range(-3, 3)); k.cool = .3; _seen(k); offs.clear(); shot = {}; say_("kick", k, .3); _path(); return
	_take(k)
func _seen(k: P) -> void: if last != k: before = last; last = k
func _take(k: P) -> void:
	if last and last != k and last.side == k.side: last.pc += 1
	elif last and last.side != k.side and phase == "play": k.tk += 1; say_("won", k)
	_seen(k); own = k; offs.clear(); shot = {}; k.next = .12 + (1.0 - skill[k.side]) * .25; hot.to = null; hot.since = time; hot.a = k.pos; if k.side == human and not locked: me = k
func _grab(k: P) -> void:
	_seen(k); own = k; k.hold = 1.0; k.next = 1.1; offs.clear(); shot = {}; hot.to = null; hot.since = time; if k.st == "": k.does("f_grab", 1.5)
	if k.side == human and not locked: me = k
func _nod(k: P) -> void: ## up for it
	var g := goal(1 - k.side); var l := flat(k.pos, g); k.does("f_head", 1.7); _stun(k, "head", .34); k.cool = .4; _seen(k); offs.clear(); hot.to = null; var q := k.want; k.want = {}
	for o: P in T[1 - k.side]: if flat(o.pos, k.pos) < 1.3 and o.st == "" and o.role != "k": o.does("f_head", 1.6); _stun(o, "head", .34)
	if l < 15.0 and absf(k.pos.z) < 11.0 and (q.is_empty() or q.k == "shoot"): _shoot_head(k, g, q); return
	var a := Vector3(D(k.side), 0, 0); if not q.is_empty(): a = q.a
	var to := ahead(k, a, "pass"); if up(k.side, k.pos) < .28 and k.side != human: bv = a.rotated(Vector3.UP, R.randf_range(-.9, .9)) * 12.0 + Vector3(0, 5, 0)
	elif to: var v := to.pos + to.v * .5 - k.pos; v.y = 0; bv = v.normalized() * clampf(v.length() * .85, 5, 12) + Vector3(0, 1.6, 0); hot.to = to
	else: bv = a * 9.0 + Vector3(0, 3, 0)
	shot = {}; say_("kick", k, .4); _path()
func _shoot_head(k: P, g: Vector3, q: Dictionary) -> void:
	k.sh += 1; stat[k.side].sh += 1; var tz := R.randf_range(-1, 1) * (gw - .3) if q.is_empty() or absf(q.a.z) < .2 else signf(q.a.z) * (gw - .5); var v := Vector3(g.x, 0, tz) - bp; v.y = 0; v = v.normalized().rotated(Vector3.UP, R.randfn(0, .13 - k.sho * .0007)); bv = v * R.randf_range(12, 17); bv.y = R.randf_range(-3.5, 2.6); curl = 0.0; shot = {by = k, t = 0.0, on = false}; say_("shot", k, 14.0); _path(); var x := _cross(1 - k.side); if not x.is_empty(): _brace(1 - k.side, x)
func _poke(p: P) -> void: ## nick it off his toes
	p.does("f_poke", 1.15); _stun(p, "poke", .36); var f := (bp - p.pos); f.y = 0; p.yaw = atan2(-f.x, -f.z); p.v = f.normalized() * maxf(p.v.length() * .9, 3.6); if own == null or own.side == p.side or f.length() > 1.75: return
	var o := own; if o.role == "k" and o.hold > 0.0: return
	var back_ := (o.pos - p.pos).normalized().dot(o.fwd()); var c = .50 + (p.def - o.dri) * .0065 - maxf(0, back_) * .34 + (.06 if o.v.length() > 6.4 else 0.0) - (.35 if o.st == "skill" else 0.0) + (skill[p.side] - .5) * .24 * float(p.side != human)
	if R.randf() < c: _win(p, o, 5.0)
	elif R.randf() < .10 + maxf(0, back_) * .30: _foul(p, o, .12)
	else: _stun(p, "poke", .62)
func _win(p: P, o: P, hard: float) -> void:
	p.tk += 1; own = null; _seen(p); bv = (p.fwd() * .8 + Vector3(R.randf_range(-.6, .6), 0, R.randf_range(-.6, .6))) * hard + p.v * .3; bv.y = 0; o.cool = .7; o.kick = {}; p.cool = 0.0 if hard < 6.0 else .4; if o.st == "": _stun(o, "beat", .35)
	offs.clear(); say_("won", p); _path()
func _slide(p: P, a: Vector3) -> void:
	p.does("f_slide", 1.05); p.st = "slide"; p.stt = 1.05; p.kick = {}; var f := bp + bv * .12 - p.pos; f.y = 0; if f.length() < 5.0: a = a.lerp(f.normalized(), .75).normalized()
	p.yaw = atan2(-a.x, -a.z); p.v = a * maxf(8.0, p.v.length() + 1.5); p.set_meta("sl", false)
func _slides() -> void: ## anybody on the deck: is it ball or man?
	for p: P in all:
		if p.st != "slide" or p.stt < .45 or p.get_meta("sl", true): continue
		var tip := p.pos + p.fwd() * .75; if bp.y < .6 and flat(tip, bp) < .85 and (own == null or own.side != p.side):
			p.set_meta("sl", true)
			if own:
				var o := own; _win(p, o, 8.0)
				if flat(o.pos, tip) < .95: _stun(o, "down", 1.5); o.does("trip", 1.0)
			else: bv = p.fwd() * 9.0; _seen(p); _path()
			continue
		for o: P in T[1 - p.side]: if o.st in ["", "skill"] and not o.off and flat(o.pos, tip) < .55: p.set_meta("sl", true); _foul(p, o, .55 if own == o else .8); break
func _foul(p: P, o: P, card: float) -> void:
	stat[p.side].foul += 1; _stun(o, "down", 1.8); o.does("trip"); o.v = p.v * .3; var c := ""; if up(o.side, o.pos) > .62: card += .12
	if R.randf() < card: p.yel += 1; c = "y"; if p.yel >= 2 or (card > .8 and R.randf() < .22): c = "r"; p.off = true; p.pos = Vector3(0, 0, hw + 12.0); p.rate -= 1.5
	say_("foul", p, [o, c]); if c == "r" and me == p and not locked: _pick()
	if inbox(p.side, o.pos): _give("pen", o.side, goal(p.side) + Vector3(D(p.side) * 11.0 * hl / 50.0, 0, 0))
	else: _give("fk", o.side, o.pos)
# ------------------------------------------------------------ the laws
func _laws() -> void:
	_slides(); if phase != "play": return
	if absf(bp.z) > hw + BR: _give("thr", 1 - last.side if last else 0, Vector3(clampf(bp.x, -hl + 1, hl - 1), 0, signf(bp.z) * (hw + .2))); return
	if absf(bp.x) > hl + BR:
		var s := 0 if signf(goal(0).x) == signf(bp.x) else 1 # whose end
		if absf(bp.z) < gw and bp.y < gh: _scored(1 - s); return
		if last and last.side == s: stat[1 - s].cor += 1; _give("cor", 1 - s, Vector3(signf(bp.x) * (hl - .3), 0, signf(bp.z) * (hw - .3)))
		else:
			if not shot.is_empty(): say_("wide", shot.by, absf(bp.z) < gw + 1.5 and bp.y < gh + 1.5)
			_give("gk", s, goal(s) + Vector3(D(s) * 5.5 * hl / 50.0, 0, signf(bp.z) * 5.0 * hw / 32.0))
func _scored(s: int) -> void:
	score[s] += 1; var by := last; var og := by != null and by.side != s; if og and not shot.is_empty() and shot.by.side == s: by = shot.by; og = false
	if by and by.role == "k" and before and before.side == s: by = before; og = false
	var asst: P = before if before and before != by and before.side == s and not og else null
	if by and og: by.rate -= .8
	elif by:
		by.g += 1; by.rate += 1.1
		if asst: asst.a += 1; asst.rate += .6
	goals.append([s, by, clampi(int(clock / 60.0) + 1, 1, 120), og]); phase = "goal"; pt = 0.0; own = null; dead = {s = s}; shot = {}; offs.clear(); say_("goal", by, {s = s, og = og, a = asst})
	for p: P in all: p.kick = {}; p.want = {}; p.remove_meta("dive") if p.has_meta("dive") else null; if p.off: continue
	if by and not og: var c := Vector3(signf(bp.x) * (hl - 4), 0, signf(by.pos.z if by.pos.z != 0.0 else 1.0) * (hw - 4)); by.to = c; by.hurry = 1.4; for p: P in T[s]: if p != by and p.role != "k": p.to = c + Vector3(R.randf_range(-3, 3), 0, R.randf_range(-3, 3)); p.hurry = .95
	for p: P in T[1 - s]: p.to = p.pos + p.v * .3; p.hurry = .3
	hot.joy = by
func _give(k: String, s: int, at: Vector3) -> void: ## the ball's dead: whose, and where from
	phase = "set"; pt = 0.0; own = null; at.y = 0; at.x = clampf(at.x, -hl + .2, hl - .2); at.z = clampf(at.z, -hw - .3, hw + .3); dead = {k = k, s = s, at = at, t = 0.0, by = null, ready = false}; offs.clear(); shot = {}; for p: P in all: p.kick = {}; p.want = {}; p.remove_meta("dive") if p.has_meta("dive") else null
	var l: Array = T[s].filter(func(q): return not q.off and q.role != "k"); var by: P = keeper(s) if k == "gk" else null
	if k == "pen" or (k == "fk" and flat(at, goal(1 - s)) < 30.0): l.sort_custom(func(a, b): return a.sho > b.sho); by = l[0]
	elif by == null: l.sort_custom(func(a, b): return flat(a.pos, at) < flat(b.pos, at)); by = l[0]
	if locked and me and me.side == s and not me.off and k in ["pen", "fk", "cor"] and flat(at, goal(1 - s)) < 40.0 and (hot.get("taker", false) or k == "pen"): by = me
	dead.by = by; say_("dead", by, k); _shape(k, s, at, by); if s == human and not locked: me = by
	elif human >= 0 and not locked: _pick()
func _shape(k: String, s: int, at: Vector3, by: P) -> void: ## everybody goes and stands somewhere sensible
	var g := goal(1 - s); var box_ := k == "cor" or (k == "fk" and flat(at, g) < 34.0 and absf(at.z) > 9.0); var n := 0; var wall := 0; var nw := 0 if k != "fk" or flat(at, g) > 27.0 else (4 if absf(at.z) < 9.0 else 2)
	for p: P in all:
		if p.off or p == by: continue
		p.hurry = 1.3; p.mark = null; _place(p); if p.role == "k": continue
		if k == "pen":
			p.to.x = clampf(p.to.x, -hl + bx + 2, hl - bx - 2)
			if absf(p.to.x - at.x) < 9.5: p.to.x = at.x - signf(g.x) * R.randf_range(9.5, 13.0); p.to.z = lerpf(p.to.z, 0, .4)
		elif k == "gk":
			if p.side == s and p.role == "d": p.to = w(s, .16, p.slot.y * 1.05)
		elif box_ and p.side == s and p.role != "d" or box_ and p.side == s and p.i in [2, 3]: var z := [-4.5, 3.8, -1.2, 1.4, 5.6, -6.4, 8.5, -9.0][n % 8] as float; var x := [6.0, 5.0, 9.5, 7.5, 10.5, 11.5, 17.0, 19.0][n % 8] as float; n += 1; p.to = Vector3(g.x - signf(g.x) * x * hl / 50.0, 0, z * hw / 32.0)
	if box_: # one each
		var a: Array = T[s].filter(func(q): return q != by and not q.off and flat(q.to, g) < 21.0); for p: P in T[1 - s]: if p.role != "k" and not p.off and not a.is_empty(): var m: P = a.pop_front(); p.to = m.to + (g - m.to).normalized() * 1.1; p.mark = m
	if nw > 0:
		var l: Array = T[1 - s].filter(func(q): return q.role in ["m", "f", "w"] and not q.off); l.sort_custom(func(a, b): return flat(a.pos, at) < flat(b.pos, at)); var c := (g + Vector3(0, 0, signf(at.z) * 1.6) - at).normalized(); var r := c.cross(Vector3.UP); for i in mini(nw, l.size()): var q: P = l[i]; q.to = at + c * 9.15 + r * (i - (nw - 1) * .5) * .62; q.set_meta("wall", true); wall += 1
	for p: P in T[1 - s]: if p.role != "k" and flat(p.to, at) < 9.0 and not p.has_meta("wall"): var o := p.to - at; o.y = 0; p.to = at + (o.normalized() if o.length() > .1 else Vector3(-D(1 - s), 0, 0)) * 9.2; p.to.z = clampf(p.to.z, -hw + .5, hw - .5)
	var kp := keeper(1 - s); if k == "pen": kp.to = goal(1 - s)
func _dead(d: float) -> void: ## waiting for it to be taken
	dead.t += d; var by: P = dead.by; var at: Vector3 = dead.at; var k: String = dead.k; if by == null or by.off: _give(k, dead.s, at) if k != "off" else null; return
	if k == "off": bp = Vector3(0, BR, 0)
	var g2 := goal(1 - by.side); var f := (g2 - at); f.y = 0; f = f.normalized(); if k == "thr": f = Vector3(0, 0, -signf(at.z))
	if k in ["gk", "off"]: f = Vector3(D(by.side), 0, 0)
	if not dead.get("ready", false):
		by.to = at - f * (.55 if k != "pen" else 1.6); if k == "thr": by.to = at
		by.hurry = 1.4; if k != "thr": bp = bp.lerp(at + Vector3(0, BR, 0), 1.0 - exp(-7.0 * d)); bv = Vector3.ZERO
		else: bp = bp.lerp(at + Vector3(0, BR, 0), 1.0 - exp(-4.0 * d)); bv = Vector3.ZERO
		if (flat(by.pos, by.to) < .4 and dead.t > (1.1 if k != "cor" else 1.9)) or dead.t > 3.0:
			if flat(by.pos, by.to) > .5: by.pos = by.to; by.tele = true
			by.v = Vector3.ZERO; by.yaw = atan2(-f.x, -f.z); dead.ready = true; dead.t = 0.0; say_("ready", by, k); for p: P in all: if p.tele == false and flat(p.pos, p.to) > 9.0: p.pos = p.pos.lerp(p.to, .75); p.tele = true
		return
	by.to = by.pos; bp = at + Vector3(0, BR, 0); if k == "thr": bp = by.pos + Vector3(0, 1.95, 0); by.act = "f_in" if by.act != "f_in" else by.act
	by.yaw = lerp_angle(by.yaw, atan2(-f.x, -f.z), .2); if by.side == human and by == me and dead.t < 9.0: var s: Vector2 = ctl.stick; if s.length() > .3: by.yaw = lerp_angle(by.yaw, atan2(-s.x, -s.y), .4)
	if by.side == human and by == me and dead.t < 9.0: return
	if dead.t < (.5 if k in ["thr", "off"] else (1.5 if k == "pen" else .9)): return
	var c := "pass"; var a := f; var pw := .5; match k:
		"cor": c = "lob"; a = Vector3(g2.x - signf(g2.x) * 8.0, 0, R.randf_range(-3, 3)) - at; pw = .5
		"gk": c = "lob" if R.randf() < .45 else "pass"; a = f.rotated(Vector3.UP, R.randf_range(-.8, .8)); pw = .8
		"fk": var l := flat(at, g2); c = "shoot" if l < 27.0 and absf(at.z) < 15.0 else ("lob" if l < 42.0 else "pass"); pw = R.randf_range(.55, .8); if c == "shoot": a = Vector3(g2.x, 0, R.randf_range(-1, 1) * (gw - .4)) - at
		"pen": c = "shoot"; pw = R.randf_range(.35, .8); a = Vector3(g2.x, 0, (gw - .5) * [1, -1, .1][R.randi() % 3]) - at
		"thr": a = f.rotated(Vector3.UP, R.randf_range(-.9, .9))
		"off": a = Vector3(-D(by.side), 0, .5)
	_restart(c, pw, a.normalized())
func _restart(k: String, pw: float, a: Vector3) -> void:
	var by: P = dead.by; var kind: String = dead.k; if kind in ["thr", "off"] and k == "shoot": k = "pass"
	if k in ["poke", "slide", "skill", "call", "switch"]: return
	phase = "play"; own = by; last = by; before = null; dead.free = kind in ["thr", "gk", "cor"]; dead.ready = false; for p: P in all: if p.has_meta("wall"): p.remove_meta("wall")
	if kind == "thr":
		var to := ahead(by, a, "pass"); by.does("f_in", 1.3); own = null; by.cool = .8; var v := (to.pos + to.v * .4 - by.pos) if to else a * 12.0; v.y = 0; var l := minf(v.length(), 24.0); var t := clampf(l / 12.0, .5, 1.6); bp = by.pos + by.fwd() * .3 + Vector3(0, 2.0, 0); bv = v.normalized() * l / t; bv.y = G_ * t * .5 - 1.5 / t; hot.to = to; if to: to.to = to.pos + to.v * .4
		say_("kick", by, .2); _path(); return
	by.hold = 0.0; bp = by.pos + a * .5 + Vector3(0, BR, 0); var q := {k = k, dir = a, aim = a, p = pw, to = null}; if k != "shoot": q.to = ahead(by, a, k); if q.to and k == "pass": q.dir = (q.to.pos - by.pos).normalized()
	if kind == "cor" and k == "lob" and by.side != human or (kind == "cor" and k == "lob" and q.to == null): q.to = null; var g := goal(1 - by.side); q.dir = (g + Vector3(-signf(g.x) * R.randf_range(6, 11), 0, R.randf_range(-3.5, 3.5)) - by.pos); q.p = clampf((q.dir.length() - 12.0) / 28.0, 0, 1); q.dir = q.dir.normalized()
	if kind == "pen" and k == "shoot": q.h = lerpf(.3, 2.0, clampf(pw * 1.05, 0, 1.2)) + maxf(0, pw - .92) * 9.0
	by.does("f_shoot" if k in ["shoot", "lob"] else "f_pass", 1.3); by.yaw = atan2(-a.x, -a.z); own = null; by.cool = .6; _boot(by, q)
# ------------------------------------------------------------ spot kicks to settle it
func _line() -> void:
	bp = Vector3.ZERO; for p: P in all: if p.off: continue
	for s in 2: for p: P in T[s]: if p.role != "k": p.to = Vector3((-1.0 if s == 0 else 1.0) * (2.0 + p.i * .7), 0, -3.0 - s * .1); p.hurry = 1.0
	pens.at = Vector3(hl - 11.0 * hl / 50.0, 0, 0)
func _pens(d: float) -> void:
	pens.t += d; var s: int = pens.s; _legs(d)
	match pens.st:
		"walk":
			var l: Array = T[s].filter(func(q): return not q.off and q.role != "k"); l.sort_custom(func(a, b): return a.sho > b.sho); var by: P = l[int(pens.n[s]) % l.size()]; half = 1 if s == 0 else 2; pens.by = by; by.pos = pens.at - Vector3(2.2, 0, .5); by.to = by.pos; by.tele = true; by.yaw = atan2(-1, 0); var k := keeper(1 - s); k.pos = Vector3(hl, 0, 0); k.to = k.pos; k.tele = true; k.st = ""; var o := keeper(s); o.pos = Vector3(hl - 16, 0, 14); o.to = o.pos; bp = pens.at + Vector3(0, BR, 0); bv = Vector3.ZERO; shot = {}; if human == s: me = by
			elif human >= 0: me = k
			pens.st = "aim"; pens.t = 0.0; pens.erase("go"); pens.dive = 0.0; say_("spot", by)
		"aim":
			var by: P = pens.by; if by.side != human and pens.t > 1.9: pens.go = ["shoot", R.randf_range(.3, .82), Vector3(.5, 0, [1, -1, 0, .8, -.8][R.randi() % 5])]
			if pens.t > 8.0 and not pens.has("go"): pens.go = ["shoot", .4, Vector3(1, 0, 0)]
			if pens.has("go"): by.to = pens.at - Vector3(.35, 0, .1); by.hurry = .8; pens.st = "run"; pens.t = 0.0
		"run":
			if pens.t < .5: return
			var by: P = pens.by; var a: Vector3 = pens.go[2]; var pw: float = pens.go[1]; by.does("f_shoot", 1.3); var z := clampf(a.z * 1.3, -1, 1) * (gw - .4); last = by; kicked += 1; var h := lerpf(.3, 2.0, pw) + maxf(0, pw - .9) * 9.0; var k := keeper(1 - s); var err: float = (1.5 - by.sho * .011) * .28; z += R.randfn(0, err); h = maxf(.12, h + R.randfn(0, err)); var t := lerpf(.62, .40, pw); bv = Vector3((hl - bp.x) / t, (h - BR) / t + G_ * t * .5, z / t); curl = 0.0; say_("shot", by, 24.0)
			var go: float = signf(pens.dive) if (1 - s) == human and absf(pens.dive) > .2 else [1.0, -1.0, 0.0][R.randi() % 3] if R.randf() > .30 + skill[1 - s] * .22 else (signf(z) if absf(z) > .9 else 0.0); pens.sv = (go == signf(z) and absf(z) > .7 or go == 0.0 and absf(z) <= 1.1) and R.randf() < .62 + k.kee * .003 - maxf(0, absf(z) - 2.6) * .5 - maxf(0, h - 1.7) * .4; pens.in = absf(z) < gw - .08 and h < gh - .08
			if go != 0.0: k.yaw = atan2(1, 0); var right := Vector3(0, 0, go).dot(k.fwd().cross(Vector3.UP)) > 0.0; k.does(("f_dive" if h > .8 else "f_low") + ("" if right else "_l"), 1.2); _stun(k, "dive", 1.2); k.v = Vector3(0, 0, go) * clampf((absf(z) - 1.1) / t, .5, 5.0)
			else: k.does("f_grab", 1.3)
			pens.st = "fly"; pens.t = 0.0; pens.tt = t
		"fly":
			_ball(d); if pens.t >= pens.tt - .05 and not pens.has("res"):
				var g: bool = pens.in and not pens.sv; pens.res = g; if pens.sv and pens.in: bv = Vector3(-4, 3, signf(bp.z) * 6.0); say_("save", keeper(1 - s), false)
				pens.g[s].append(g); pens.n[s] += 1; say_("pen", pens.by, g)
			if pens.t > 2.4:
				pens.erase("res"); var a: Array = pens.g[0]; var b: Array = pens.g[1]; var x := a.count(true); var y := b.count(true); var done := false
				if a.size() >= 5 and b.size() >= 5: done = a.size() == b.size() and x != y
				else: done = x > y + 5 - b.size() or y > x + 5 - a.size()
				pens.s = 1 - s; pens.st = "walk"; pens.t = 0.0; (pens.by as P).to = Vector3((-1.0 if s == 0 else 1.0) * (2.0 + pens.by.i * .7), 0, -3.0); if done: over = true; phase = "full"; pens.won = 0 if x > y else 1; say_("full")
func winner() -> int: return -1 if score[0] == score[1] and not pens.has("won") else (int(pens.won) if pens.has("won") else (0 if score[0] > score[1] else 1))
# ------------------------------------------------------------ thinking
func _place(p: P) -> void: ## where his job says to be
	var s := p.side; var has: bool = (own != null and own.side == s) or (own == null and last != null and last.side == s and hot.get("to") != null); var b := up(s, bp); var m: float = mood[s]
	if p.role == "k": _guard(p); return
	var x := .5 + (p.slot.x - .5) * (.80 if has else .60) + (b - .5) * (.56 if has else .60) + (.075 if has else -.055) + m * .05; var z := p.slot.y * (.98 if has else .66) + bp.z * D(s) / hw * (.14 if has else .34); if has and p.role == "w": z = lerpf(z, signf(p.slot.y) * .86, .5)
	x = clampf(x, .055, .94); if p.role == "d" and has: x = minf(x, .60)
	p.to = w(s, x, clampf(z, -.95, .95))
func _guard(p: P) -> void: ## a keeper with nothing to do yet
	var g := goal(p.side); var v := bp - g; v.y = 0; var l := v.length(); var out := clampf(l * .085, .6, 3.4) if l < 34.0 else clampf(l * .16, 3.0, 11.0); p.to = g + v.normalized() * out; p.to.z = clampf(p.to.z, -gw + .4, gw - .4) if l < 34 else p.to.z * .4; p.hurry = 1.0 if l > 34 else .8
func _minds(d: float) -> void:
	for p: P in all: p.next -= d
	var chase := [null, null]; var ct := [99.0, 99.0]
	if own == null: # who gets to a loose one first
		for p: P in all:
			if p.off or p.st in ["down", "slide", "dive", "beat"]: continue
			var sp := top(p, true) * .93; p.it = 9.0; for j in path.size(): var q: Vector3 = path[j]; if q.y < 2.0 and flat(q, p.pos) < sp * j * .1 + .5: p.it = j * .1; break
			if p.role == "k" and not inbox(p.side, path[mini(int(p.it * 10), path.size() - 1)], 1.0): p.it += 1.2
			if p.it < ct[p.side] and not (p in offs) and not (locked and human >= 0 and p == me and hot.get("to") != p): ct[p.side] = p.it; chase[p.side] = p
	var pr := [null, null]; var pd := [1e9, 1e9]; var cv := [null, null]; var cd := [1e9, 1e9]
	if own:
		var s := 1 - own.side; var g := goal(s)
		for p: P in T[s]:
			if p.role == "k" or p.off or p.st == "down" or (locked and human >= 0 and p == me): continue # the others never leave a job to him: he might be admiring the view
			var l := flat(p.pos, bp) + (3.0 if flat(p.pos, g) > flat(bp, g) + 1.0 else 0.0)
			if l < pd[s]: cd[s] = pd[s]; cv[s] = pr[s]; pd[s] = l; pr[s] = p
			elif l < cd[s]: cd[s] = l; cv[s] = p
	for p: P in all:
		if p.off or p.st != "": continue
		if p == me and human >= 0:
			if hot.get("to") == p and own == null: p.to = path[mini(int(p.it * 10) , path.size() - 1)]
			elif locked and own != p and p.next <= 0.0: # where a good one would be standing
				p.next = .3; _place(p); if own and own.side == p.side: _offer(p)
			continue
		if own == p: _carry(p, d); continue
		var s := p.side; var foe: bool = own != null and own.side != s
		if own == null and (p == chase[s] or hot.get("to") == p): var j := mini(int(p.it * 10) + 1, path.size() - 1); p.to = path[j]; p.to.y = 0; p.hurry = 1.4; continue
		if foe and p == pr[s] and not (own.role == "k" and own.hold > 0.0): # close him down
			var g := goal(s); var gv := (g - own.pos); gv.y = 0; var l := flat(p.pos, own.pos); var tgt := own.pos + own.v * clampf(l * .06, .05, .5) + gv.normalized() * (.85 if l < 5.0 else 1.6); p.to = tgt; p.hurry = 1.4 if l > 3.0 or own.v.length() > 5.5 else 1.0
			if l < 1.75 and p.next <= 0.0:
				p.next = R.randf_range(.35, 1.1) * (1.5 - skill[s] * .8)
				if R.randf() < .30 + skill[s] * .42 + p.def * .002: _poke(p)
			elif R.randf() < .0011 and l > 1.2 and l < 3.2 and not inbox(s, p.pos, 2.0): _slide(p, (bp - p.pos).normalized())
			continue
		if p.next > 0.0: continue
		p.next = R.randf_range(.18, .34); p.hurry = 1.0; p.mark = null; if p.role == "k": _sweep(p, chase); continue
		_place(p)
		if foe:
			if p == cv[s]:
				p.to = own.pos + (goal(s) - own.pos).normalized() * 5.0; p.hurry = 1.2
				if ctl.press and s == human: p.to = own.pos; p.hurry = 1.4
			else:
				var best: P = null; var bd := 11.0
				for q: P in T[1 - s]:
					if q == own or q.off or q.role == "k" or up(s, q.pos) > .62: continue
					var l := flat(q.pos, p.to); if l < bd and not T[s].any(func(o): return o != p and o.mark == q): bd = l; best = q
				if best: p.mark = best; var gd := (goal(s) - best.pos).normalized(); p.to = p.to.lerp(best.pos + best.v * .3 + gd * 1.6, .72 if up(s, best.pos) < .4 else .4)
			if flat(p.pos, p.to) > 7.0: p.hurry = 1.3
		elif own and own.side == s: _offer(p)
		elif flat(p.pos, p.to) > 12.0: p.hurry = 1.2
func _offer(p: P) -> void: ## our ball: make yourself useful
	var s := p.side; p.run_ -= .26; var l := flat(p.pos, own.pos); var ln := .5; var a = T[1 - s].filter(func(q): return not q.off).map(func(q): return up(s, q.pos)); a.sort(); ln = maxf(a[-2], maxf(.5, up(s, bp))); var mine := up(s, p.pos)
	if p.role in ["f", "w", "m"] and p.run_ <= 0.0 and up(s, bp) > .36 and l < 34.0 and R.randf() < (.10 if p.role == "f" else (.055 if p.role == "w" else .022)) * (1.0 + mood[s] * .5): p.run_ = R.randf_range(1.2, 2.2)
	if p.run_ > 0.0: # in behind
		p.to = p.pos + Vector3(D(s) * 9.0, 0, (goal(1 - s).z - p.pos.z) * .10); p.hurry = 1.4; if offside and up(s, p.to) > ln - .008 and hot.get("to") != p: p.to.x = ((ln - .010) * 2.0 - 1.0) * hl * D(s); if mine > ln - .004: p.to.x = p.pos.x - D(s) * 1.0
		p.to.x = clampf(p.to.x, -hl + 3, hl - 3); return
	if l < 24.0: # find a bit of room
		var bst := p.to; var bs := -1e9; for i in 5:
			var c := p.to + (Vector3.ZERO if i == 0 else Vector3(cos(i * 1.571 + .6), 0, sin(i * 1.571 + .6)) * 5.0); if absf(c.z) > hw - 1.5 or absf(c.x) > hl - 2: continue
			var v := -_near(c, 1 - s, 6.0) * 3.0 - _shut(own.pos, c, s) * 3.2 - absf(flat(c, own.pos) - 12.0) * .12 + up(s, c) * 3.0 - (.0 if i == 0 else .8); for q: P in T[s]: if q != p and q != own and flat(q.to, c) < 5.0: v -= 1.6
			if v > bs: bs = v; bst = c
		p.to = bst
	if offside and up(s, p.to) > ln - .006: p.to.x = ((ln - .010) * 2.0 - 1.0) * hl * D(s)
	if flat(p.pos, p.to) > 9.0: p.hurry = 1.15
func _sweep(p: P, chase: Array) -> void:
	var s := p.side; _guard(p); p.next = .1; if p.has_meta("dive"): p.to.z = clampf(p.get_meta("dive").z, -gw, gw); p.to.x = p.pos.x; p.hurry = 1.3; return
	if own == null and chase[s] == p and inbox(s, path[mini(int(p.it * 10), path.size() - 1)]): p.to = path[mini(int(p.it * 10) + 1, path.size() - 1)]; p.hurry = 1.4
	elif own and own.side != s and flat(own.pos, goal(s)) < 17.0 and _shut(own.pos, goal(s), own.side) < 1.2 and absf(own.pos.z) < 11.0: # one on one: out he comes
		p.to = goal(s).lerp(own.pos, .55); p.hurry = 1.25; if flat(p.pos, bp) < 1.5 and R.randf() < .10 + p.kee * .0022: var o := own; o.cool = .6; own = null; p.does("f_low", 1.4); _stun(p, "dive", .9); _grab(p); say_("save", p, true); p.sv += 1
func _carry(p: P, _d: float) -> void: ## he's got it: what now?
	var s := p.side; var g := goal(1 - s); var l := flat(p.pos, g); var sk: float = skill[s]; if not p.kick.is_empty(): return
	if p.role == "k" and p.hold > 0.0:
		p.to = goal(s) + Vector3(D(s) * 9.0 * hl / 50.0, 0, p.pos.z * .5); p.hurry = .55; if p.next > 0.0: return
		var bt: P = null; var bs := -1e9; for q: P in T[s]: if q != p and not q.off: var v := -_near(q.pos, 1 - s, 7.0) * 5.0 - _shut(p.pos, q.pos, s) * 5.0 - absf(flat(q.pos, p.pos) - 22.0) * .12 + R.randf_range(0, 3); if v > bs: bs = v; bt = q
		var far := flat(bt.pos, p.pos) > 24.0 or bs < -5.0; p.does("f_shoot" if far else "f_throw", 1.2); p.kick = {k = "lob" if far else "pass", dir = (bt.pos - p.pos).normalized(), aim = Vector3.ZERO, p = .7, t = .3, to = bt}; p.hold = .5; return
	var press_ := 99.0; var pf: P = null; for q: P in T[1 - s]: if not q.off and q.st == "": var x := flat(q.pos, p.pos); if x < press_: press_ = x; pf = q
	# legs: at goal, round whoever's nearest
	var dir := (g - p.pos).normalized(); if p.role == "w" and l > 20.0: dir = Vector3(D(s), 0, -p.pos.z * .01).normalized()
	if absf(p.pos.z) > hw - 4.0: dir.z -= signf(p.pos.z) * .5
	if pf and press_ < 6.0: var v := pf.pos + pf.v * .25 - p.pos; v.y = 0; var ah := v.normalized().dot(dir); if ah > -.1: var sd := dir.cross(Vector3.UP); dir = (dir + sd * (-signf(v.dot(sd)) if absf(v.dot(sd)) > .1 else 1.0) * (1.3 * (1.0 - press_ / 6.0) + .2) * maxf(ah, .2)).normalized()
	p.to = p.pos + dir * 6.0; p.to.z = clampf(p.to.z, -hw + 1.2, hw - 1.2); p.to.x = clampf(p.to.x, -hl + 1.0, hl - 1.5); p.hurry = 1.3 if press_ > 5.0 or (pf and up(s, pf.pos) < up(s, p.pos)) else 1.0
	if p.next > 0.0: return
	p.next = R.randf_range(.14, .30) * (1.4 - sk * .5); var held: float = time - hot.get("since", time)
	var ang := atan2(gw * 2.0 * absf(p.pos.x - g.x), maxf(.1, (p.pos.x - g.x) * (p.pos.x - g.x) + p.pos.z * p.pos.z - gw * gw)); var shut := _shut(p.pos, g, s) # shoot?
	var vs := ang * 5.2 * (.7 + p.sho * .006) - shut * .42 - maxf(0, l - 17.0) * .055 + R.randfn(0, .32 * (1.3 - sk)); if l < 27.0 * hl / 50.0 + 3.0 and vs > .78: var k := keeper(1 - s); var z := (gw - .45) * (-1.0 if k.pos.z > 0 else 1.0) * (1.0 if R.randf() < .55 + sk * .4 else -.7); var pw := clampf(.30 + l * .021 + R.randfn(0, .12), .2, .95); p.kick = {k = "shoot", dir = (Vector3(g.x, 0, z) - p.pos).normalized(), aim = Vector3(D(s), 0, 0), z = z, p = pw, t = .2, to = null}; p.does("f_shoot", 1.15); return
	if press_ < 1.9 and up(s, p.pos) < .16 and R.randf() < .5: p.kick = {k = "clear", dir = Vector3(D(s), 0, signf(p.pos.z) * .4).normalized(), p = 1.0, t = .14, to = null}; p.does("f_shoot", 1.4); return
	var bst: P = null; var bs := -1e9; var kind := "pass"
	for q: P in T[s]:
		if q == p or q.off or (q.role == "k" and up(s, p.pos) > .3) or q.st != "": continue
		var x := flat(q.pos, p.pos); if x < 4.0 or x > 46.0 or (offside and q in _over(s)): continue
		var op := _near(q.pos + q.v * .5, 1 - s, 5.0); var sh := _shut(p.pos, q.pos + q.v * .5, s); var gain := (up(s, q.pos) - up(s, p.pos)) * 7.5; var qg := flat(q.pos, g); var v := 1.0 + gain - op * 1.15 - sh * 1.5 - maxf(0, x - 22.0) * .06 + (1.0 if qg < 17.0 and absf(q.pos.z) < 10.0 else 0.0); var kd := "pass"
		if q.run_ > 0.0 and up(s, q.pos) > .5 and sh < 1.2: v += 1.5 + mood[s] * .4; kd = "thru"
		if q == me and human == s and locked: v += (4.2 - sh * .8 - op * .3) if time - float(hot.get("call", -9.0)) < 1.6 else .5; if hot.get("deep", false) and time - float(hot.get("call", -9.0)) < 1.6: kd = "thru"
		if (sh > .9 and x > 13.0) or (absf(p.pos.z) > hw * .52 and l < 32.0 and qg < 15.0): var lv := v + sh * 1.5 - .7 - (0.0 if qg > 17.0 else -.9); if lv > v: v = lv; kd = "lob"
		v += R.randfn(0, .9 * (1.25 - sk)); if v > bs: bs = v; bst = q; kind = kd
	var stay := 1.05 + (.9 if press_ > 5.0 else (.2 if press_ > 3.0 else -1.4)) - maxf(0.0, held - 1.6) * .55 + p.dri * .006 + (.5 if l < 26.0 and press_ > 2.5 else 0.0)
	if bst == me and locked and human == s and time - float(hot.get("call", -9.0)) < 1.6: stay -= 2.0; hot.call = -9.0 if bs > stay else hot.call
	if bst and bs > stay: _swing(p, kind, (bst.pos - p.pos).normalized(), .5, bst)
	elif press_ < 2.3 and R.randf() < .10 + sk * .22 and p.dri > 52: _trick(p, dir)
func _over(s: int) -> Array: ## anybody of ours who's off
	if hot.get("ovt", -1.0) == time and hot.get("ovs", -1) == s: return hot.ov
	var a = T[1 - s].filter(func(q): return not q.off).map(func(q): return up(s, q.pos)); a.sort(); var ln: float = maxf(maxf(a[-2], .5), up(s, bp)); hot.ov = T[s].filter(func(q): return up(s, q.pos) > ln + .004); hot.ovt = time; hot.ovs = s; return hot.ov
func _pick() -> void: ## give the person playing whoever's best placed
	if locked or human < 0: return
	var b: P = null; var bs := 1e9; var at := bp + bv * .5; for p: P in T[human]: if p.off or p.role == "k" or p.st == "down": continue
	for p: P in T[human]:
		if p.off or p.role == "k" or p.st == "down": continue
		var l := flat(p.pos, at) + (4.0 if own and flat(p.pos, goal(human)) > flat(bp, goal(human)) else 0.0); if l < bs: bs = l; b = p
	me = b
func switch_() -> void: ## the next one along
	var l: Array = T[human].filter(func(p): return not p.off and p.role != "k" and p != me); l.sort_custom(func(a, b): return flat(a.pos, bp) < flat(b.pos, bp)); if not l.is_empty(): me = l[0] if me == null or flat(l[0].pos, bp) < flat(me.pos, bp) + 9.0 or R.randf() < .7 else l[1]
func mind_me() -> void: ## keeps the marker on somebody useful. Call it every step when somebody's playing the whole team
	if locked or phase != "play" or human < 0: return
	if own and own.side == human: me = own; return
	var to = hot.get("to"); if own == null and to is P and to.side == human: me = to; return
	if me == null or me.off or me.st == "down" or me.role == "k": _pick(); return
	if own == null or hot.get("mm", 0.0) < time - 2.2: var f := flat(me.pos, bp); if f > 16.0: _pick(); hot.mm = time
static func look(r: RandomNumberGenerator, kit: Dictionary, n: int, gk: bool, sex := 0) -> Dictionary: ## how a player looks. kit: a b shirt, c shorts, s socks, pat
	var l := Look.random(r); l.sex = sex; if sex == 0 and l.hair in [7, 8, 9, 10, 11, 12, 17, 19, 20, 23]: l.hair = [1, 2, 3, 5, 14, 16, 18, 21][r.randi() % 8]
	l.old = false; l.years = minf(l.get("years", 0.0), .2); if l.hair_col in [9, 10]: l.hair_col = 1
	l.weight = r.randf() * .22; l.muscle = r.randf_range(.25, .6); l.hat = 0; l.glasses = 0; l.bag = ""; l.makeup = 0; l.top = 10; l.legs = 3; l.shoes = 0; l.top_col = kit.a if not gk else kit.get("k", "c6d83c"); l.top_col2 = kit.b if not gk else "23262e"; l.legs_col = kit.c if not gk else "23262e"; l.shoes_col = [0, 1, 21, 20, 22, 25][r.randi() % 6]; l.sock = [kit.s if not gk else kit.get("k", "c6d83c"), kit.b if not gk else "23262e"]
	l.top_pat = [0, 1.0, "ffffff"] if gk or int(kit.get("pat", 0)) == 0 else [kit.pat, kit.get("size", 26.0), kit.b]; l.leg_pat = [0, 1.0, "ffffff"]; l.num = 100 + n
	var lum := Color(str(l.top_col)).get_luminance(); if l.top_pat[0] > 0: lum = (lum + Color(kit.b).get_luminance()) * .5
	l.num_col = "14182a" if lum > .52 else "f6f6f2"; return l
func rates() -> void: ## marks out of ten
	for p: P in all: p.rate = clampf(p.rate + p.pc * .025 - (p.pt - p.pc) * .03 + p.tk * .07 + p.sv * .22 + p.sh * .04 - (.12 * score[1 - p.side] if p.role in ["d", "k"] else 0.0) + (.5 if score[1 - p.side] == 0 and p.role in ["d", "k"] else 0.0) + (.4 if winner() == p.side else 0.0), 3.0, 10.0)
