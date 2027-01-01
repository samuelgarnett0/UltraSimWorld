class_name Swing
## Clothes that hang: one weight on a spring for each person near enough to see. It lags when they set off, swings on when they stop, lifts when
## they drop or spin, stirs in the wind. The cloth shader pushes every hem by it, always away from the body, so nothing underneath pokes through.
var _p := Vector3.INF; var _v := Vector3.ZERO; var _a := Vector3.ZERO; var _h := 0.0; var _y := 0.0; var _t := randf() * 30.0
var at := Vector2.ZERO; var vel := Vector2.ZERO; var flare := 0.0; var bob := 0.0; var bv := 0.0

func step(d: float, h: Node3D, hips: Vector3, out: bool) -> Vector4:
	var dt := clampf(d, .001, .05); _t += dt; var B := h.global_basis.orthonormalized(); var yaw := B.get_euler().y
	if _p == Vector3.INF or _p.distance_to(hips) > 1.2: _p = hips; _v = Vector3.ZERO; _a = Vector3.ZERO; _y = yaw
	var nv := (hips - _p) / dt; _p = hips; var ac := ((nv - _v) / dt).limit_length(25.0); _v = _v.lerp(nv, 1.0 - exp(-dt * 20.0)); _a = _a.lerp(ac, 1.0 - exp(-dt * 14.0))
	_h = lerpf(_h, wrapf(yaw - _y, -PI, PI) / dt, 1.0 - exp(-dt * 12.0)); _y = yaw
	var lv := _v * B; var la := _a * B; var g := (.5 + .5 * sin(_t * .71)) * (.10 if out else .012)
	var to := (Vector2(-lv.x, -lv.z) * .075 - Vector2(la.x, la.z) * .016 + Vector2(sin(_t * 1.9), cos(_t * 1.4)) * g).limit_length(.60)
	for i in 2: vel += ((to - at) * 80.0 - vel * 7.0) * dt * .5; at += vel * dt * .5
	at = at.limit_length(.75)
	flare = lerpf(flare, minf(.5, maxf(0.0, -lv.y - 1.0) * .09 + maxf(0.0, absf(_h) - 1.5) * .035), 1.0 - exp(-dt * 9.0))
	bv += ((-la.y * .0016 - bob) * 190.0 - bv * 11.0) * dt; bob = clampf(bob + bv * dt, -.022, .022)
	return Vector4(at.x, flare, at.y, bob)
