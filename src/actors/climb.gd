class_name Climb
extends RefCounted
## Going up and down stairs. Each foot is put down on a real tread and stays there while the body goes over it; the other swings clear of the edge to the next one.
## Worked out from where the body is on the flight, not from a clip, so nothing slides however fast or slow he goes, or if he stops or turns round half way.
## A flight: {at foot of it in the world, up level direction, n treads, run, rise}. The floor before it and the landing after it are just more treads, all on one level.
const ANKLE := .088; const BALL := .125; const LEG := .826; const SOLE := .045 # the middle of the shoe is this far in front of the ankle
var f := {}; var w := 0.0 # how much of it is this
var sup := 0; var n := [0.0, 0.0]; var from := Vector2.ZERO; var to := 0.0; var p := 1.0; var rel0 := 0.0; var way := 1.0; var idle := 0.0; var phase := 0.0; var landed := false; var hip := 0.0; var miss := 0.0; var pace := 0.0
var was := [Vector2.ZERO, Vector2.ZERO]; var tip := [0.0, 0.0] # where each sole is: along and height; how far each heel is up
static func rise(F: Dictionary, k: float) -> float: return clampf(k + 1.0, 0.0, float(F.n)) * F.rise
func mid(k: float) -> float: return (k + .5) * f.run
var lat := [0.0, 0.0]; var off := [.088, -.088]; var fl := 0.0; var gl := 0.0; var slip := 0.0; var ac := false; var dirl := 1.0; var S := .5 # where each foot is across the stair, how far it likes to be from the middle of him; going along a stair more than up or down it
func start(F: Dictionary, d: float, dir: float, l := 0.0) -> void:
	f = F; way = dir; var k := floorf(d / f.run); n = [k, k]; sup = 0; p = 1.0; to = k; idle = 0.0; hip = 0.0
	for i in 2: was[i] = Vector2(mid(k), rise(f, k)); tip[i] = 0.0; lat[i] = l + off[i]
	_next(d, 1.0, l)
func _rel(d: float, l: float) -> float: return dirl * (l - lat[sup] + off[sup]) if ac else way * (d - mid(n[sup])) # how far he has gone past the foot he's standing on
func _span() -> float: return S * .5 if ac else absf(to - n[sup]) * f.run * .5
func _next(d: float, big: float, l: float) -> void: # the one at the back goes on past the other
	from = was[1 - sup]; fl = lat[1 - sup]; p = 0.0
	if ac: dirl = signf(slip) if slip != 0.0 else 1.0; S = clampf(.34 + .20 * absf(slip), .36, .80); to = clampf(floorf((d + pace / maxf(.15, absf(slip)) * S * .75) / f.run), n[sup] - 1.0, n[sup] + 1.0)
	else: to = n[sup] + way * big
	rel0 = _rel(d, l)
## d: how far along the flight the body is. v: how fast along it, up is plus. l, vl: the same across it. One stair at a time, or two if he is going at it
func tick(dt: float, d: float, v: float, l := 0.0, vl := 0.0) -> void:
	pace = lerpf(pace, v, 1.0 - exp(-dt * 7.0)); slip = lerpf(slip, vl, 1.0 - exp(-dt * 9.0)); var big := 2.0 if (pace > 1.15 if v > 0.0 else pace < -1.85) and absf(slip) < absf(pace) * .6 else 1.0
	landed = false; var o := 1 - sup; var go := maxf(absf(v), absf(vl)) > .12
	if go:
		var x := absf(slip) > .15 and absf(slip) > absf(pace) * (1.0 if ac else 1.5)
		if x != ac or ac and signf(slip) != dirl and absf(slip) > .15:
			ac = x
			if absf(v) > .05: way = signf(v)
			if ac and p >= 1.0 and signf(slip) * (lat[o] - off[o] - lat[sup] + off[sup]) > .05: sup = o; o = 1 - sup # turned back: stand on the one that's already over that way
			_next(d, big, l)
	if not ac and absf(v) > .12 and signf(v) != way: way = signf(v); _next(d, big, l)
	idle = 0.0 if go else idle + dt
	var rel := _rel(d, l); var span := _span()
	if absf(d - mid(n[sup])) > f.run * 3.5 or absf(l - lat[sup]) > .85: start(f, d, way, l); return
	if idle > .05: # stopped: put it down where there is room for it, by the other or one on
		if p < 1.0:
			if absf(to - n[sup]) > 1.0: to = n[sup] + way
			p = minf(1.0, p + dt * 4.5)
		elif idle > .12: # turned round on the spot: one foot, then the other
			for i in 2: if absf(lat[i] - l - off[i]) > .06: sup = 1 - i; o = i; from = was[i]; fl = lat[i]; to = n[i]; p = 0.0; rel0 = _rel(d, l); break
	else:
		if p >= 1.0 and rel > span * .55: _swap(d, big, l); o = 1 - sup; rel = _rel(d, l); span = _span()
		p = maxf(p, minf(p + dt * 11.0, clampf((rel - rel0) / maxf(.03, span * .92 - rel0), 0.0, 1.0))); if p >= 1.0 and rel > span * .55: _swap(d, big, l); o = 1 - sup
	if idle <= .05: # changed his mind: never leaves a leg behind
		var fs := Vector2(d - mid(n[sup]), l + off[sup] - lat[sup]).length()
		if fs > .30:
			if p < 1.0: p = minf(1.0, p + dt * (3.0 + 60.0 * (fs - .30)))
			elif Vector2(d - mid(to), l + off[o] - lat[o]).length() < fs - .04 or fs > .50: _swap(d, 1.0, l); o = 1 - sup
	if p < .45 and ac and idle <= .05: to = clampf(floorf((d + pace * .22) / f.run), n[sup] - 1.0, n[sup] + 1.0)
	if p < 1.0: gl = off[o] + (l if idle > .05 else (l + clampf(lat[sup] - off[sup] + dirl * minf(S, .34 + .20 * absf(slip)) - l, -.40, .40) if ac else l + clampf((slip / pace if absf(pace) > .15 else 0.0) * (mid(to) - d), -.40, .40))); lat[o] = lerpf(fl, gl, smoothstep(.05, .95, p))
	var a := smoothstep(0.0, 1.0, p); var goal := Vector2(mid(to), rise(f, to)); var up := goal.y - from.y; var s := Vector2.ZERO
	if up > .02: s.x = lerpf(from.x, goal.x, smoothstep(.30 if absf(to - n[sup]) < 1.5 else .15, .96, p)); s.y = from.y + up * smoothstep(0.0, .50 if absf(to - n[sup]) < 1.5 else .58, p) + (.075 + .32 * maxf(0.0, absf(goal.x - from.x) / f.run * f.rise - up)) * sin(PI * minf(1.0, p * 1.05)) # over the last edge, not through it
	elif up < -.02: s.x = lerpf(from.x, goal.x, smoothstep(.02, .60, p)); s.y = from.y + up * smoothstep(.30 if to != n[sup] + 2.0 * way else .22, 1.0, p) + .030 * sin(PI * minf(1.0, p * 1.25))
	else: s.x = lerpf(from.x, goal.x, a); s.y = lerpf(from.y, goal.y, a) + .06 * sin(PI * p)
	was[o] = s if p < 1.0 else goal; was[sup] = Vector2(mid(n[sup]), rise(f, n[sup])); if p >= 1.0: n[o] = to
	tip[o] = lerpf(tip[o], (.55 * (1.0 - smoothstep(.05, .45, p)) if up >= -.02 else .30 * sin(PI * p)), 1.0 - exp(-dt * 26.0)); tip[sup] = lerpf(tip[sup], smoothstep(.02, .30, rel) * (.62 if up >= -.02 else .50) if idle <= .05 else 0.0, 1.0 - exp(-dt * 18.0))
	phase = (0.0 if sup == 0 else .5) + .5 * p
func _swap(d: float, big: float, l: float) -> void: n[1 - sup] = to; was[1 - sup] = Vector2(mid(to), rise(f, to)); sup = 1 - sup; landed = true; _next(d, big, l)
## Where an ankle is for a sole there, with the heel up by the tip and the ball of the foot still on the stair. fwd: 1 facing up the flight, -1 facing down
func ankle(i: int, fwd: float) -> Vector2:
	var q: float = tip[i]; var s: Vector2 = was[i]; var ball := s.x + fwd * (BALL - SOLE); return Vector2(ball + fwd * (-BALL * cos(q) + ANKLE * sin(q)), s.y + BALL * sin(q) + ANKLE * cos(q))
