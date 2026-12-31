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
func start(F: Dictionary, d: float, dir: float) -> void:
	f = F; way = dir; var k := floorf(d / f.run); n = [k, k]; sup = 0; p = 1.0; to = k; idle = 0.0; hip = 0.0
	for i in 2: was[i] = Vector2(mid(k), rise(f, k)); tip[i] = 0.0
	_next(d, 1.0)
func _next(d: float, big: float) -> void: # the one at the back goes on past the other
	from = was[1 - sup]; to = n[sup] + way * big; p = 0.0; rel0 = way * (d - mid(n[sup]))
## d: how far along the flight the body is. v: how fast along it, up is plus. One stair at a time, or two if he is going at it
func tick(dt: float, d: float, v: float) -> void:
	pace = lerpf(pace, v, 1.0 - exp(-dt * 7.0)); var big := 2.0 if (pace > 1.15 if v > 0.0 else pace < -1.85) else 1.0
	landed = false; var o := 1 - sup
	if absf(v) > .12 and signf(v) != way: way = signf(v); _next(d, big)
	idle = idle + dt if absf(v) < .12 else 0.0
	var rel := way * (d - mid(n[sup])); var span: float = absf(to - n[sup]) * f.run * .5
	if absf(rel) > f.run * 3.5: start(f, d, way); return
	if idle > .05: # stopped: put it down where there is room for it, by the other or one on
		if p < 1.0:
			if absf(to - n[sup]) > 1.0: to = n[sup] + way
			p = minf(1.0, p + dt * 4.5)
	else:
		if p >= 1.0 and rel > span * .55: _swap(d, big); o = 1 - sup; rel = way * (d - mid(n[sup])); span = absf(to - n[sup]) * f.run * .5
		p = maxf(p, clampf((rel - rel0) / maxf(.03, span * .92 - rel0), 0.0, 1.0)); if p >= 1.0 and rel > span * .55: _swap(d, big); o = 1 - sup
	var a := smoothstep(0.0, 1.0, p); var goal := Vector2(mid(to), rise(f, to)); var up := goal.y - from.y; var s := Vector2.ZERO
	if up > .02: s.x = lerpf(from.x, goal.x, smoothstep(.30 if absf(to - n[sup]) < 1.5 else .15, .96, p)); s.y = from.y + up * smoothstep(0.0, .50 if absf(to - n[sup]) < 1.5 else .58, p) + (.075 + .32 * maxf(0.0, absf(goal.x - from.x) / f.run * f.rise - up)) * sin(PI * minf(1.0, p * 1.05)) # over the last edge, not through it
	elif up < -.02: s.x = lerpf(from.x, goal.x, smoothstep(.02, .60, p)); s.y = from.y + up * smoothstep(.30 if to != n[sup] + 2.0 * way else .22, 1.0, p) + .030 * sin(PI * minf(1.0, p * 1.25))
	else: s.x = lerpf(from.x, goal.x, a); s.y = lerpf(from.y, goal.y, a) + .06 * sin(PI * p)
	was[o] = s if p < 1.0 else goal; was[sup] = Vector2(mid(n[sup]), rise(f, n[sup])); if p >= 1.0: n[o] = to
	tip[o] = lerpf(tip[o], (.55 * (1.0 - smoothstep(.05, .45, p)) if up >= -.02 else .30 * sin(PI * p)), 1.0 - exp(-dt * 26.0)); tip[sup] = lerpf(tip[sup], smoothstep(.02, .30, rel) * (.62 if up >= -.02 else .50) if idle <= .05 else 0.0, 1.0 - exp(-dt * 18.0))
	phase = (0.0 if sup == 0 else .5) + .5 * p
func _swap(d: float, big: float) -> void: n[1 - sup] = to; was[1 - sup] = Vector2(mid(to), rise(f, to)); sup = 1 - sup; landed = true; _next(d, big)
## Where an ankle is for a sole there, with the heel up by the tip and the ball of the foot still on the stair. fwd: 1 facing up the flight, -1 facing down
func ankle(i: int, fwd: float) -> Vector2:
	var q: float = tip[i]; var s: Vector2 = was[i]; var ball := s.x + fwd * (BALL - SOLE); return Vector2(ball + fwd * (-BALL * cos(q) + ANKLE * sin(q)), s.y + BALL * sin(q) + ANKLE * cos(q))
