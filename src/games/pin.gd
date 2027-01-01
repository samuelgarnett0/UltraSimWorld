class_name Pin
extends Booth
## Pinball. One ball, two flippers and a table that would rather you left. Table space: x across, y up the table, in metres; the ball never leaves the wood.
const BR := .0135; const G_ := 1.55; const CX := -.02
var tb := {}; var balls := []; var walls := []; var bumps := []; var slings := []; var drops := []; var lanes := []; var pits := []; var fl := []; var plunge := 0.0; var pulling := -1; var left_ := 3; var save_ := 0.0; var mult := 1; var lit := false; var locked := 0; var multi := false; var say := ["", 0.0, GOLD]; var spin := {}; var tilt_ := 0.0; var lever: Node3D; var art: SubViewport; var bg := []; var wait_ := 0.0; var jack := 5000; var flick := [0.0, 0.0]
const TABLE := {
	pin = {hue = ["12306a", "ffd23c", "7fd6e8"], word = "LIGHTS", bump = [[-.09, .80], [.05, .80], [-.02, .69]], drop = [[-.243, .46, 1], [-.243, .505, 1], [-.243, .55, 1], [-.243, .595, 1]], pit = [[.165, .60]], spin = [-.19, .70], wall = [[[.215, .66], [.135, .70]], [[-.255, .66], [-.215, .72]]]},
	pin2 = {hue = ["3a1a4a", "ff9a3c", "5ae0a8"], word = "SMUGGLE", bump = [[-.15, .78], [.11, .78], [-.02, .84]], drop = [[-.11, .62, 0], [-.05, .62, 0], [.01, .62, 0], [.07, .62, 0]], pit = [[-.225, .58], [.185, .52]], spin = [.165, .68], wall = [[[-.14, .635], [.10, .635]], [[-.255, .52], [-.21, .555]], [[.215, .46], [.17, .495]]]}}
func p3(v: Vector2, h := 0.0) -> Vector3: return Vector3(v.x, h, -v.y)
func view() -> void: var a := size.x / maxf(1.0, size.y); cam.fov = 40.0 if a > 1.0 else 52.0; cam.look_at_from_position(Vector3(CX, 1.02, .44), Vector3(CX, -.05, -.50))
func mir(x: float) -> float: return CX * 2.0 - x
func build() -> void:
	tb = TABLE[kind]; var c0 := Color(tb.hue[0]); var c1 := Color(tb.hue[1]); var c2 := Color(tb.hue[2]); cam.environment.ambient_light_color = Color("c2c4e0")
	art = SubViewport.new(); art.size = Vector2i(560, 1120); art.disable_3d = true; art.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(art); var d := Control.new(); d.size = Vector2(560, 1120); d.draw.connect(_art.bind(d)); art.add_child(d)
	var q := QuadMesh.new(); q.size = Vector2(.56, 1.12); var pm := StandardMaterial3D.new(); pm.albedo_texture = art.get_texture(); pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; pm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; var fm := MeshInstance3D.new(); fm.mesh = q; fm.material_override = pm; fm.rotation.x = -PI * .5; fm.position = Vector3(0, 0, -.52); vp.add_child(fm)
	var m := MK.new(); var wd := c0.lightened(.12); for s: float in [-1.0, 1.0]: m.box(Vector3(s * .305, .0, -.52), Vector3(.05, .11, 1.24), wd); m.box(Vector3(s * .305, .06, -.52), Vector3(.056, .014, 1.24), Color("d8dce6"))
	m.box(Vector3(0, .0, .115), Vector3(.66, .11, .05), wd); m.box(Vector3(0, .06, .115), Vector3(.66, .014, .056), Color("d8dce6")); m.box(Vector3(0, .0, -1.165), Vector3(.66, .16, .05), wd)
	# the bits every table has: sides, the arch, the shooter lane, rails and slingshots
	_wall([[-.262, -.06], [-.262, .80]]); var arc := []; for i in 25: var an := PI - i * PI / 24.0; arc.append([cos(an) * .262, .80 + sin(an) * .262])
	_wall(arc); _wall([[.262, .80], [.262, -.06]]); _wall([[.222, -.06], [.222, .74]]); _wall([[.226, .0], [.258, .0]])
	for s in 2:
		var X := func(x: float) -> float: return x if s == 0 else mir(x)
		_wall([[X.call(-.217), .30], [X.call(-.217), .172], [X.call(-.130), .130]]); _wall([[X.call(-.175), .295], [X.call(-.175), .205], [X.call(-.118), .172]]); slings.append({a = Vector2(X.call(-.175), .295), b = Vector2(X.call(-.118), .172), t = 0.0, n = null})
	for w in tb.wall: _wall(w)
	for i in 4: _wall([[-.125 + i * .07, .925], [-.125 + i * .07, .975]]); if i < 3: lanes.append({p = Vector2(-.09 + i * .07, .95), on = false})
	for w in walls: # drawn as low steel guides with a rubber on
		var a: Vector2 = w[0]; var b: Vector2 = w[1]; m.cyl(p3(a, .012), p3(b, .012), .0045, .0045, 6, Color("e8ecf4")); m.cyl(p3(a), p3(a, .024), .0058, .0058, 8, c1)
	put(m, Vector3.ZERO, .0022)
	for s in slings: var sm := MK.new(); var mid: Vector2 = (s.a + s.b) * .5; sm.cyl(p3(s.a, .014), p3(s.b, .014), .0075, .0075, 8, Color("f4f0e4")); s.n = put(sm, Vector3.ZERO, .002); s.g = glow(Vector3(.022, .004, .05), p3(mid + Vector2(-signf(mid.x - CX) * -.018, 0), .004), c1.darkened(.3)); (s.g as Node3D).rotation.y = .45 * signf(mid.x - CX)
	for v in tb.bump:
		var p := Vector2(v[0], v[1]); var n := Node3D.new(); n.position = p3(p); vp.add_child(n); var bm := MK.new(); bm.cyl(Vector3.ZERO, Vector3(0, .006, 0), .037, .037, 24, Color("f4f0e4")); bm.cyl(Vector3(0, .006, 0), Vector3(0, .026, 0), .022, .022, 20, c2.darkened(.2)); put(bm, Vector3.ZERO, .002, n)
		var cap := MK.new(); cap.cyl(Vector3(0, .026, 0), Vector3(0, .036, 0), .034, .030, 26, c1); cap.cyl(Vector3(0, .036, 0), Vector3(0, .0375, 0), .017, .016, 22, Color("fff8e4")); var cn := put(cap, Vector3.ZERO, .002, n); bumps.append({p = p, t = 0.0, n = cn, g = glow(Vector3(.05, .002, .05), Vector3(0, .0045, 0), c1, n)})
	for v in tb.drop:
		var p := Vector2(v[0], v[1]); var dm := MK.new(); var up: bool = v[2] == 0; dm.box(Vector3(0, .014, 0), Vector3(.050 if up else .008, .028, .008 if up else .038), c1); dm.box(Vector3(0, .018, .0045) if up else Vector3(.0045, .018, 0), Vector3(.026 if up else .002, .010, .002 if up else .020), Color("fff8e4")); drops.append({p = p, up = up, down = false, n = put(dm, p3(p), .002)})
	for v in tb.pit: var p := Vector2(v[0], v[1]); var hm := MK.new(); hm.cyl(p3(p, .0005), p3(p, .002), .023, .023, 24, Color("d8dce6")); hm.cyl(p3(p, .002), p3(p, .0026), .018, .018, 24, Color("0c0c14")); put(hm, Vector3.ZERO, .001); pits.append({p = p, t = 0.0, b = {}, g = glow(Vector3(.012, .003, .012), p3(p - Vector2(0, .045), .002), c2)})
	var sp := MK.new(); sp.box(Vector3.ZERO, Vector3(.046, .026, .002), c2); sp.box(Vector3(0, 0, .0012), Vector3(.026, .012, .001), Color("fff8e4")); spin = {p = Vector2(tb.spin[0], tb.spin[1]), v = 0.0, n = put(sp, p3(Vector2(tb.spin[0], tb.spin[1]), .018), .002), acc = 0.0}
	for s in 2:
		var fm_ := MK.new(); var ln := .082; fm_.cyl(Vector3(0, .004, 0), Vector3(0, .020, 0), .0115, .0115, 16, Color("f4f0e4")); fm_.cyl(Vector3(ln, .004, 0), Vector3(ln, .020, 0), .0065, .0065, 14, Color("f4f0e4")); fm_.box(Vector3(ln * .5, .012, 0), Vector3(ln, .016, .017), Color("f4f0e4")); fm_.box(Vector3(ln * .5, .0125, 0), Vector3(ln, .010, .0215), Color("e8453c")); fm_.cyl(Vector3(0, .020, 0), Vector3(0, .023, 0), .006, .006, 12, Color("b8c0cc"))
		var pv := Vector2(-.127 if s == 0 else mir(-.127), .124); fl.append({p = pv, s = s, a = 0.0, w = 0.0, on = false, n = put(fm_, p3(pv), .002)})
	lever = Node3D.new(); vp.add_child(lever); var lv := MK.new(); lv.cyl(Vector3(0, .012, 0), Vector3(0, .012, .10), .004, .004, 8, Color("d8dce6")); lv.ball(Vector3(0, .012, .105), Vector3(.012, .012, .010), Color("e8453c"), 14, 9); put(lv, Vector3.ZERO, .002, lever); lever.position = Vector3(.242, 0, .02)
	var bk := MK.new(); bk.box(Vector3(0, .24, -1.24), Vector3(.70, .42, .06), c0.darkened(.3)); bk.box(Vector3(0, .24, -1.207), Vector3(.64, .36, .01), Color("14141c")); put(bk, Vector3.ZERO, .004); words(info()[0], Vector3(0, .34, -1.19), .062, c1); bg = bulbs(Vector3(-.31, .45, -1.19), Vector3(.31, .45, -1.19), 13, c1, .009); bg.append_array(bulbs(Vector3(-.31, .07, -1.19), Vector3(.31, .07, -1.19), 13, c1, .009))
	_new_ball()
func _wall(l: Array) -> void: for i in l.size() - 1: walls.append([Vector2(l[i][0], l[i][1]), Vector2(l[i + 1][0], l[i + 1][1])])
func _art(c: Control) -> void: ## what is painted on the wood
	var c0 := Color(tb.hue[0]); var c1 := Color(tb.hue[1]); var c2 := Color(tb.hue[2]); var z := func(x: float, y: float) -> Vector2: return Vector2((x + .28) * 1000.0, (1.08 - y) * 1000.0)
	c.draw_rect(Rect2(0, 0, 560, 1120), c0); var o: Vector2 = z.call(CX, .40); for i in 24: var a := i * TAU / 24.0; if i % 2 == 0: c.draw_colored_polygon(PackedVector2Array([o, o + Vector2.from_angle(a) * 1300, o + Vector2.from_angle(a + TAU / 24.0) * 1300]), c0.lightened(.10))
	if kind == "pin": # a lighthouse with its beam on
		c.draw_colored_polygon(PackedVector2Array([o + Vector2(0, -150), o + Vector2(330, -330), o + Vector2(330, -170)]), Color(c1, .55)); c.draw_colored_polygon(PackedVector2Array([o + Vector2(0, -150), o + Vector2(-330, -300), o + Vector2(-330, -140)]), Color(c1, .35))
		for i in 6: var w0 := 34.0 + i * 5; var w1 := 39.0 + i * 5; c.draw_colored_polygon(PackedVector2Array([o + Vector2(-w0, -120 + i * 44), o + Vector2(w0, -120 + i * 44), o + Vector2(w1, -76 + i * 44), o + Vector2(-w1, -76 + i * 44)]), Color("f4f0e4") if i % 2 else Color("e8453c"))
		c.draw_rect(Rect2(o + Vector2(-26, -172), Vector2(52, 52)), Color(c1)); c.draw_rect(Rect2(o + Vector2(-40, -124), Vector2(80, 9)), Color("22284a")); c.draw_colored_polygon(PackedVector2Array([o + Vector2(-34, -172), o + Vector2(34, -172), o + Vector2(0, -206)]), Color("e8453c"))
	else: # a cave, a lantern and a boat with no lights
		c.draw_circle(o + Vector2(0, -30), 190, Color("1a0c26")); c.draw_circle(o + Vector2(0, -30), 160, Color("5a2a6a")); c.draw_circle(o + Vector2(40, -90), 44, c1); c.draw_colored_polygon(PackedVector2Array([o + Vector2(-110, 40), o + Vector2(110, 40), o + Vector2(70, 100), o + Vector2(-76, 100)]), Color("2a1420")); c.draw_colored_polygon(PackedVector2Array([o + Vector2(-8, 34), o + Vector2(-8, -96), o + Vector2(-88, 28)]), Color("e8e0d0")); c.draw_colored_polygon(PackedVector2Array([o + Vector2(4, 34), o + Vector2(4, -70), o + Vector2(64, 28)]), Color("c8bca8"))
	for r in 4:
		var pt := PackedVector2Array(); for i in 57: pt.append(Vector2(i * 10.0, 655 + r * 34 + sin(i * .55 + r * 1.4) * 11.0))
		pt.append(Vector2(560, 1120)); pt.append(Vector2(0, 1120)); c.draw_colored_polygon(pt, c2.darkened(.30 + r * .13))
	for v in tb.bump: var p: Vector2 = z.call(v[0], v[1]); c.draw_circle(p, 62, Color(c1, .30)); c.draw_arc(p, 56, 0, TAU, 40, c1, 5.0, true)
	for i in 3: var p: Vector2 = z.call(-.09 + i * .07, .895); UI.star(c, p, 17, Color(c2, .9))
	for v in tb.pit: var p: Vector2 = z.call(v[0], v[1]); c.draw_arc(p, 38, 0, TAU, 30, c2, 6.0, true); UI.star(c, p + Vector2(0, 62), 13, c1)
	for s: float in [-1.0, 1.0]: for i in 3: var p: Vector2 = z.call(CX + s * .195, .27 - i * .035); c.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, -8), p + Vector2(9, -8), p + Vector2(0, 10)]), Color(c1, .9))
	c.draw_rect(Rect2(z.call(.222, .74), Vector2(40, 820)), c0.darkened(.45)); for i in 5: var p: Vector2 = z.call(.242, .20 + i * .10); c.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, 8), p + Vector2(9, 8), p + Vector2(0, -12)]), Color(c1, .35 + i * .14))
	var f: Font = UI.F_TITLE; var w_: float = f.get_string_size(tb.word, 0, -1, 44).x; c.draw_string_outline(f, z.call(CX, .245) - Vector2(w_ * .5, 0), tb.word, 0, -1, 44, 12, Color("14141c")); c.draw_string(f, z.call(CX, .245) - Vector2(w_ * .5, 0), tb.word, 0, -1, 44, Color("fff8e4"))
func _new_ball() -> void: balls.append(_ball(Vector2(.242, BR + .001))); plunge = 0.0
func _ball(p: Vector2) -> Dictionary:
	var m := SphereMesh.new(); m.radius = BR; m.height = BR * 2; m.radial_segments = 20; m.rings = 10; var n := MeshInstance3D.new(); n.mesh = m; var mt := StandardMaterial3D.new(); mt.albedo_color = Color("dfe5ee"); mt.metallic = .55; mt.roughness = .22; mt.rim_enabled = true; n.material_override = mt; vp.add_child(n); var sh := glow(Vector3(BR * 2.1, .0006, BR * 2.1), Vector3(0, -BR + .001, .004), Color("0c0e1c"), n); sh.name = "sh"; return {p = p, v = Vector2.ZERO, n = n, out = false, last = 0.0, stuck = 0.0}
func start() -> void:
	for b_ in balls: b_.n.queue_free()
	balls = []; left_ = 3; mult = 1; lit = false; locked = 0; multi = false; jack = 5000; wait_ = 0.0; for q in drops: q.down = false
	for q in lanes: q.on = false
	for q in pits: q.b = {}
	_new_ball(); msg = "HOLD THE RIGHT SIDE TO PULL THE PLUNGER, LET GO TO FIRE"
func shout(s: String, c := GOLD) -> void: say = [s, 1.6, c]
func pts(n: int, p := Vector2.INF) -> void: score += n * (mult if n < 5000 else 1); if p != Vector2.INF and n >= 250: pop(str(n * mult), at(p3(p, .03)), CREAM, 30)
func in_lane(b_: Dictionary) -> bool: return b_.p.x > .222 and b_.p.y < .70 and not b_.out
func tick(d: float) -> void:
	say[1] -= d; save_ -= d; chase(bg, Color(tb.hue[1]), Color(tb.hue[1]).darkened(.6), 14.0 if multi else 5.0)
	for i in 2: var f: Dictionary = fl[i]; f.on = on and (held_.values().has(i) or Input.is_action_pressed(["ui_left", "ui_right"][i])) and not (i == 1 and balls.any(in_lane) and balls.size() == 1)
	if on: # the plunger
		var l := balls.filter(in_lane); var pull := pulling >= 0 or Input.is_action_pressed("ui_down"); if not l.is_empty() and l[0].v.length() < .05 and l[0].p.y < .05:
			if pull: plunge = minf(1.0, plunge + d * .95)
			elif plunge > .05: l[0].v.y = 1.05 + plunge * 1.25 + R.randf_range(-.02, .02); plunge = 0.0; Au.play("spring", .8, 0); if save_ < -5.0: save_ = 13.0
		elif not pull: plunge = 0.0
	lever.position.z = .02 + plunge * .06
	var S := 8; var h := minf(d, .034) / S; for i in S:
		for f in fl: var to: float = 1.0 if f.on else 0.0; var was: float = f.a; f.a = move_toward(f.a, to, h * (17.0 if to > .5 else 9.0)); f.w = (f.a - was) / maxf(h, .00001) * 1.02
		if on: for b_ in balls: _move(b_, h)
	for f in fl: if f.on and flick[f.s] == 0.0: Au.play("clunk", 1.5, -8)
	for f in fl: flick[f.s] = 1.0 if f.on else 0.0; f.n.rotation.y = _ang(f)
	for q in bumps: q.t = maxf(0.0, q.t - d * 5.0); q.n.position.y = -.007 * q.t; (q.g.material_override as StandardMaterial3D).albedo_color = Color(tb.hue[1]).lerp(Color.WHITE, q.t); q.g.scale = Vector3.ONE * (1.0 + q.t * .7)
	for q in slings: q.t = maxf(0.0, q.t - d * 6.0); (q.g.material_override as StandardMaterial3D).albedo_color = Color(tb.hue[1]).darkened(.4 - q.t * .4)
	for q in drops: q.n.position.y = move_toward(q.n.position.y, -.030 if q.down else 0.0, d * .3)
	spin.v = move_toward(spin.v, 0.0, d * 14.0); spin.n.rotation.x += spin.v * d; spin.acc += absf(spin.v) * d; if spin.acc > PI: spin.acc -= PI; if on: pts(100); Au.play("tick", 1.9, -14)
	for q in pits: (q.g.material_override as StandardMaterial3D).albedo_color = Color.WHITE if lit and fmod(t, .3) < .15 else Color(tb.hue[2]).darkened(.5); _pit(q, d)
	for b_ in balls: b_.n.position = p3(b_.p, BR)
	if not on: return
	for i in range(balls.size() - 1, -1, -1): if balls[i].p.y < -.05: balls[i].n.queue_free(); balls.remove_at(i); _lost()
	if wait_ > 0.0: wait_ -= d; if wait_ <= 0.0: _new_ball()
func _lost() -> void:
	if not balls.is_empty() or pits.any(func(q): return not q.b.is_empty()):
		if balls.size() <= 1: multi = false
		return
	multi = false; if save_ > 0.0: shout("SHOOT AGAIN", Color(tb.hue[2])); wait_ = .7; Au.play("chime"); return
	left_ -= 1; Au.play("no"); mult = 1; for q in lanes: q.on = false
	if left_ <= 0: done()
	else: shout("BALL %d" % (4 - left_), CREAM); wait_ = 1.1; save_ = -9.0
func _ang(f: Dictionary) -> float: var a := lerpf(-.50, .52, f.a); return a if f.s == 0 else PI - a
func _hit(b_: Dictionary, n: Vector2, r: float) -> float:
	var vn: float = b_.v.dot(n)
	if vn < 0.0: b_.v -= n * vn * (1.0 + r)
	return -vn
func _seg(b_: Dictionary, a: Vector2, c: Vector2, rad: float, r: float) -> float: ## how hard it hit, or nothing
	var q := Geometry2D.get_closest_point_to_segment(b_.p, a, c); var n: Vector2 = b_.p - q; var l := n.length(); if l >= BR + rad or l < .00001: return -1.0
	n /= l; b_.p = q + n * (BR + rad); return _hit(b_, n, r)
func _move(b_: Dictionary, h: float) -> void:
	if b_.get("held", false): return
	var lane := in_lane(b_); if not (lane and b_.p.y <= BR + .002 and absf(b_.v.y) < .03): b_.v.y -= G_ * h
	b_.v *= 1.0 - h * .10; b_.v = b_.v.limit_length(3.2); b_.p += b_.v * h; var p: Vector2 = b_.p
	for w in walls:
		if minf(w[0].x, w[1].x) - .02 > b_.p.x or maxf(w[0].x, w[1].x) + .02 < b_.p.x or minf(w[0].y, w[1].y) - .02 > b_.p.y or maxf(w[0].y, w[1].y) + .02 < b_.p.y: continue
		_seg(b_, w[0], w[1], .0045, .28)
	if not b_.out and b_.p.x < .215: b_.out = true; if save_ < 9.0 and save_ > 0.0: save_ = 9.0
	if b_.out: _seg(b_, Vector2(.222, .74), Vector2(.262, .80), .004, .3) # a little gate, so it can't go home
	for s in slings:
		var v: float = _seg(b_, s.a, s.b, .0085, .3)
		if v > .25:
			var n: Vector2 = (s.b - s.a).orthogonal().normalized(); if n.dot(b_.p - s.a) < 0.0: n = -n
			b_.v += n * 1.0; s.t = 1.0; pts(50); Au.play("spring", 1.4, -6)
	for q in bumps: var n: Vector2 = b_.p - q.p; var l := n.length(); if l < BR + .031 and l > .0001: n /= l; b_.p = q.p + n * (BR + .031); _hit(b_, n, .4); b_.v += n * 1.05; q.t = 1.0; pts(100 if not multi else 300, q.p); Au.play("ding", 1.3, -8)
	for q in drops:
		if q.down: continue
		var e := Vector2(.025, 0) if q.up else Vector2(0, .019); var v: float = _seg(b_, q.p - e, q.p + e, .004, .35); if v > .10: q.down = true; pts(500, q.p); Au.play("clank", 1.3); if drops.all(func(z): return z.down): _bank()
	for q in lanes: if not q.on and (b_.p as Vector2).distance_to(q.p) < .026: q.on = true; pts(250, q.p); Au.play("chime", 1.2); if lanes.all(func(z): return z.on): mult = mini(6, mult + 1); shout("BONUS x%d" % mult); Au.play("level", 1.2); for z in lanes: z.on = false
	if absf(b_.p.x - spin.p.x) < .024 and (p.y - spin.p.y) * (p.y - b_.v.y * h - spin.p.y) <= 0.0: spin.v = clampf(b_.v.y * 26.0, -60, 60)
	for f in fl:
		var a := _ang(f); var u := Vector2.from_angle(a); var tip: Vector2 = f.p + u * .082; var q := Geometry2D.get_closest_point_to_segment(b_.p, f.p, tip); var along := (q - f.p as Vector2).length(); var rad := lerpf(.0115, .0072, along / .082); var n: Vector2 = b_.p - q; var l := n.length(); if l >= BR + rad or l < .00001: continue
		n /= l; b_.p = q + n * (BR + rad); var sv: Vector2 = u.orthogonal() * -1.0 * along * f.w * (1.0 if f.s == 0 else -1.0); sv = Vector2(-u.y, u.x) * along * f.w * (1.0 if f.s == 0 else -1.0); var rv: Vector2 = b_.v - sv; var vn := rv.dot(n); if vn < 0.0: b_.v -= n * vn * (1.0 + (.12 if absf(f.w) < 1.0 else .45))
	for q in pits: if q.b.is_empty() and q.t <= 0.0 and (b_.p as Vector2).distance_to(q.p) < .017 and b_.v.length() < 1.5: q.b = b_; b_.held = true; b_.p = q.p; b_.v = Vector2.ZERO; q.t = .9; _caught(q); break
	if b_.v.length() < .02 and not lane:
		b_.stuck += h; if b_.stuck > 1.5: b_.stuck = 0.0; b_.v = Vector2(R.randf_range(-.5, .5), .6) # somebody leans on it
	elif not lane: b_.stuck = 0.0
func _bank() -> void: lit = true; pts(2000); shout("LOCK IS LIT", Color(tb.hue[2])); Au.play("level"); get_tree().create_timer(1.2).timeout.connect(func(): if not gone: for z in drops: z.down = false)
func _caught(q: Dictionary) -> void:
	Au.play("chime", .8); if multi: pts(jack); shout("JACKPOT %d" % jack); jack += 2500; Au.play("level", 1.4); return
	if lit:
		lit = false; locked += 1; pts(3000); if locked >= 2: locked = 0; multi = true; jack = 5000; shout("THREE BALLS", Color("ff8ad0")); Au.play("horn", 1.3); save_ = 12.0; for i in 2: var b_ := _ball(Vector2(-.02 + i * .03, 1.0)); b_.out = true; b_.v = Vector2(-.3 + i * .6, 0); balls.append(b_)
		else: shout("LOCKED. ONE MORE", Color(tb.hue[2]))
	else: pts(1000 + 250 * (R.randi() % 8), q.p)
func _pit(q: Dictionary, d: float) -> void:
	if q.b.is_empty(): q.t = maxf(-1.0, q.t - d); return
	q.t -= d; if q.t <= 0.0: q.b.held = false; q.b.v = Vector2(-signf(q.p.x - CX) * R.randf_range(.5, .9), R.randf_range(-.5, -.1)); q.b = {}; q.t = .5; Au.play("clunk", .8)
var held_ := {}
func tap(p: Vector2, i: int) -> void:
	if not on: return
	var r := 1 if p.x > size.x * .5 else 0; held_[i] = r; if r == 1 and balls.any(in_lane): pulling = i
func lift(_p: Vector2, i: int) -> void: held_.erase(i); if i == pulling: pulling = -1
func draw_(_c: Control) -> void:
	if say[1] > 0.0: tx(say[0], Vector2(size.x * .5, size.y * .30), 62, Color(say[2], minf(1.0, say[1] * 3.0)), true)
	if not on: return
	var m := UI.margin(); tx("BALL %d" % clampi(4 - left_, 1, 3), Vector2(m, 62), 40); if mult > 1: tx("x%d" % mult, Vector2(m, 112), 44, GOLD)
	if save_ > 0.0 and fmod(t, .5) < .3 and balls.any(func(b_): return b_.out): tx("BALL SAVE", Vector2(m, size.y - 130), 28, Color(tb.hue[2]))
	if multi: tx("JACKPOT %d" % jack, Vector2(size.x * .5, 130), 32, Color("ff8ad0"), true)
	for i in 3: hud.draw_circle(at(p3(lanes[i].p, .002)), 8.0, Color(tb.hue[1]) if lanes[i].on else Color(CREAM, .25), true, -1, true)
func demo(_i: int) -> void:
	var l := balls.filter(in_lane); held_.clear(); pulling = 0 if not l.is_empty() and plunge < .80 and l[0].p.y < .05 else -1
	for b_ in balls: if not in_lane(b_) and b_.p.y < .155 and b_.p.y > .06 and b_.v.y < .1: var s := 0 if b_.p.x < CX else 1; var ds := absf(b_.p.x - fl[s].p.x); if ds > .030 and ds < .10: held_[s] = s
