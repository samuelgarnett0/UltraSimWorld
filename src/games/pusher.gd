class_name Pusher
extends Booth
## The falls: feed it at the back, and hope at the front.
var c := Coins.new(); var mm: MultiMeshInstance3D; var shelf: MeshInstance3D; var air := []; var down := []; var acc := 0.0; var things := {}; var next := 0.0; var lamps := []; var due := 0.0; var jack := 0.0
var aim_x := 0.0; var arrow: MeshInstance3D; var run := 0; var nth := 0; var stand: Node3D
const TOY := {ring = "keyring", note = "£5 note", tix = "strip of tickets", watch = "gold watch"}
func val() -> float: return INFO[kind][1]
func view() -> void:
	var a := size.x / maxf(1.0, size.y); cam.fov = clampf(rad_to_deg(2.0 * atan(.60 / a)), 38.0, 56.0); cam.look_at_from_position(Vector3(0, 1.10, 1.62), Vector3(0, .185, .28))
var lit := []; var sm: MultiMesh; var heap := []
func _lit(part: int, xf: Transform3D, w: float, h: float, to: Node = null, asp := 1.0) -> MeshInstance3D: ## a flat lit piece of the cabinet
	var q := QuadMesh.new(); q.size = Vector2(w, h); var n := MeshInstance3D.new(); n.mesh = q; n.material_override = _mt(part, asp); n.transform = xf; (to if to else vp).add_child(n); return n
func _mt(part: int, asp := 1.0) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Mats.shader("falls"); m.set_shader_parameter("part", part); m.set_shader_parameter("aspect", asp); m.set_shader_parameter("a", hue); m.set_shader_parameter("b", Color("ffd25a") if kind == "pusher" else Color("d8ecff")); lit.append(m); return m
func _steel(c0: Vector3, s: Vector3, to: Node = null) -> MeshInstance3D: var b := BoxMesh.new(); b.size = s; var n := MeshInstance3D.new(); n.mesh = b; n.material_override = _mt(1); n.position = c0; (to if to else vp).add_child(n); return n
static func disc() -> ArrayMesh: ## a coin: two faces with something struck on them and an edge
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var N := 22; var r := Coins.RAD * .985; var h := Coins.TH * .5; var b := r * .955
	for i in N:
		var p := Vector2.from_angle(TAU * i / N); var q := Vector2.from_angle(TAU * (i + 1) / N)
		for f: float in [1.0, -1.0]:
			for v: Vector2 in ([Vector2.ZERO, p, q] if f > 0.0 else [Vector2.ZERO, q, p]): s.set_uv(v * .5 + Vector2(.5, .5)); s.set_normal(Vector3(0, f, 0)); s.add_vertex(Vector3(v.x * b, h * f, v.y * b))
		var ring := [[p, h, b], [q, h, b], [q, h * .5, r], [p, h * .5, r], [p, -h * .5, r], [q, -h * .5, r], [q, -h, b], [p, -h, b]]
		for g: Array in [[0, 3, 2, 1], [3, 4, 5, 2], [4, 7, 6, 5]]:
			for k: int in [g[0], g[2], g[1], g[0], g[3], g[2]]: var e: Array = ring[k]; s.set_uv(Vector2(2.0 + (float(i) + (1.0 if e[0] == q else 0.0)) / N * 3.0, 0)); s.set_normal(Vector3(e[0].x, e[1] / h * .5, e[0].y).normalized()); s.add_vertex(Vector3(e[0].x * e[2], e[1], e[0].y * e[2]))
	return s.commit()
var hue := Color("7a2f6a")
func build() -> void:
	on = true; G.s.flags.erase("nothing"); var silver := kind == "pusher10"; hue = Color("1c5f86") if silver else Color("7d2868"); var trim := Color("dfe8f0") if silver else Color("e8b84a"); var m := MK.new(); var W := Coins.W; var E := Coins.EDGE; var up := Vector3.UP
	m.box(Vector3(0, -.42, .42), Vector3(W * 2 + .5, .62, .80), hue.darkened(.35))
	for s: float in [-1.0, 1.0]:
		m.box(Vector3(s * (W + .125), .30, .24), Vector3(.13, 1.36, 1.00), hue.darkened(.1)); m.cyl(Vector3(s * (W + .06), -.05, .755), Vector3(s * (W + .06), .98, .755), .017, .017, 14, trim)
		_lit(3, Transform3D(Basis(up, 0), Vector3(s * (W + .125), .30, .7415)), .128, 1.36); _lit(2, Transform3D(Basis(up, -s * PI * .5) * Basis(Vector3(0, 0, 1), PI * .5), Vector3(s * (W + .0585), .43, .70)), 1.0, .030, null, 26.0) # painted cheeks with lights up the inside edge
		_lit(4, Transform3D(Basis(up, -s * PI * .5), Vector3(s * (W + .0592), .42, .28)), .86, 1.02); _steel(Vector3(s * (W + .035), .03, .17), Vector3(.05, .20, .36)) # mirrors, and the wall that stops before the front does
	m.box(Vector3(0, .42, -.105), Vector3(W * 2 + .1, 1.10, .06), hue.darkened(.4)); m.box(Vector3(0, 1.03, .22), Vector3(W * 2 + .42, .14, 1.06), hue.darkened(.12)); m.box(Vector3(0, -.40, .985), Vector3(W * 2 + .42, .05, .05), trim); put(m)
	_lit(0, Transform3D(Basis(), Vector3(0, .50, -.0735)), W * 2 + .10, .80, null, (W * 2 + .10) / .80)
	_steel(Vector3(0, -.05, .28), Vector3(W * 2 + .02, .10, E * 2 - .56)); _steel(Vector3(0, .165, -.045), Vector3(W * 2, .13, .07)); _lit(2, Transform3D(Basis(), Vector3(0, .165, -.0085)), W * 2 - .04, .034, null, 40.0) # the ledge, and the lip the pile is pushed off
	_lit(3, Transform3D(Basis(), Vector3(0, -.05, .6012)), W * 2 + .02, .098); _lit(2, Transform3D(Basis(), Vector3(0, -.05, .6022)), W * 2 - .02, .036, null, 36.0)
	_steel(Vector3(0, -.235, .80), Vector3(W * 2 + .1, .02, .36)); _steel(Vector3(0, -.19, .975), Vector3(W * 2 + .1, .10, .016)) # the tray he scoops it out of
	var ch := MK.new(); for r in 5: for i in 9: var p := Vector3(-W + .10 + i * .137 + (r % 2) * .068, .30 + r * .115, 0); if absf(p.x) < W - .01: ch.cyl(p + Vector3(0, 0, -.070), p + Vector3(0, 0, -.026), .0085, .007, 10, Color("f4f8fc")); ch.cyl(p + Vector3(0, 0, -.073), p + Vector3(0, 0, -.069), .019, .017, 12, trim)
	put(ch, Vector3.ZERO, .0012); shelf = MeshInstance3D.new(); vp.add_child(shelf); _steel(Vector3(0, Coins.HI * .5 - .003, -.30), Vector3(W * 2 - .004, Coins.HI - .006, .60), shelf); _lit(3, Transform3D(Basis(), Vector3(0, Coins.HI * .5 - .003, .0012)), W * 2 - .006, Coins.HI - .012, shelf); _lit(2, Transform3D(Basis(), Vector3(0, Coins.HI - .020, .0022)), W * 2 - .03, .022, shelf, 58.0)
	words("PUSH YOUR LUCK", Vector3(0, .038, .004), .044, Color("fff0b0"), Vector3.ZERO, shelf); words("%s A GO" % ("2p" if not silver else "10p"), Vector3(W - .10, .245, -.062), .036, CREAM); words("WIN" , Vector3(0, -.19, .9845), .05, Color("ffe48a"))
	lamps = bulbs(Vector3(-W - .12, .975, .75), Vector3(W + .12, .975, .75), 19); lamps.append_array(bulbs(Vector3(-W - .165, .90, .748), Vector3(-W - .165, -.05, .748), 11, Color("ffe6a0"), .012)); lamps.append_array(bulbs(Vector3(W + .165, .90, .748), Vector3(W + .165, -.05, .748), 11, Color("ffe6a0"), .012))
	var a := MK.new(); a.cyl(Vector3(0, .055, 0), Vector3(0, 0, 0), .036, .002, 4, Color("ff5a4c")); a.box(Vector3(0, .085, 0), Vector3(.020, .06, .020), Color("ff5a4c")); arrow = put(a, Vector3(0, .92, -.02), .003)
	mm = MultiMeshInstance3D.new(); var cm := ShaderMaterial.new(); cm.shader = Mats.shader("coin"); cm.set_shader_parameter("face", load("res://assets/slots/coins.png")); cm.set_shader_parameter("glow", hue); mm.material_override = cm
	if silver: cm.set_shader_parameter("base", Color("b9c3cd")); cm.set_shader_parameter("tail", 2.0); cm.set_shader_parameter("mill", 1.0)
	var mu := MultiMesh.new(); mu.transform_format = MultiMesh.TRANSFORM_3D; mu.use_custom_data = true; mu.mesh = disc(); mu.instance_count = 480; mu.visible_instance_count = 0; mm.multimesh = mu; vp.add_child(mm)
	sm = MultiMesh.new(); sm.transform_format = MultiMesh.TRANSFORM_3D; var pl := PlaneMesh.new(); pl.size = Vector2.ONE * Coins.RAD * 2.75; sm.mesh = pl; sm.instance_count = 420; sm.visible_instance_count = 0; var sn := MultiMeshInstance3D.new(); sn.multimesh = sm; var sh := ShaderMaterial.new(); sh.shader = Mats.shader("coinshade"); sn.material_override = sh; vp.add_child(sn)
	for i in 34: var q := Basis(Vector3.UP, R.randf() * TAU) * Basis(Vector3.RIGHT, R.randf_range(-.35, .35) * float(i > 14)); heap.append([Transform3D(q, Vector3(R.randfn(0.0, .22), -.221 + (.008 if i > 14 else 0.0) + R.randf() * .006 * float(i > 14), R.randf_range(.70, .93))), R.randf()]) # what the last one left behind
	c.R.seed = hash([kind, G.s.day]); c.fill(); for k in ["ring", "tix"] + (["note", "watch"] if silver else ["watch"]): c.add(R.randf_range(-.4, .4), R.randf_range(.36, .50), 0, k)
	for i in 40: c.step(1.0 / 30.0)
	c.falls.clear()
func buttons() -> void:
	for k in btns: btns[k].queue_free()
	btns.clear()
func _toy(k: String) -> Node3D: # what's sitting on the coins
	var m := MK.new()
	match k:
		"ring": m.ball(Vector3(0, .035, 0), Vector3(.036, .034, .03), Color("f4f6f8")); m.ball(Vector3(0, .066, .012), Vector3(.022, .02, .02), Color("f4f6f8")); m.cyl(Vector3(0, .064, .03), Vector3(0, .060, .052), .007, .003, 8, Color("f0a02c")); m.cyl(Vector3(.03, .02, -.02), Vector3(.07, .012, -.03), .005, .005, 6, Color("d5dbe2"))
		"note": m.box(Vector3(0, .012, 0), Vector3(.15, .012, .085), Color("6ab0a8")); m.box(Vector3(0, .019, 0), Vector3(.05, .004, .060), Color("dff0ea")); m.cyl(Vector3(-.045, .02, 0), Vector3(-.045, .023, 0), .022, .022, 12, Color("3f7f7a"))
		"tix": m.cyl(Vector3(0, .0, 0), Vector3(0, .05, 0), .042, .042, 20, Color("ffb43c")); m.cyl(Vector3(0, .0502, 0), Vector3(0, .052, 0), .014, .014, 12, Color("7a3a10")); m.box(Vector3(.06, .006, .02), Vector3(.07, .004, .045), Color("ffc65a"))
		"watch": m.cyl(Vector3(0, .012, 0), Vector3(0, .026, 0), .036, .036, 20, Color("f0c040")); m.cyl(Vector3(0, .026, 0), Vector3(0, .028, 0), .028, .028, 20, Color("fff8e8")); m.box(Vector3(0, .012, .055), Vector3(.03, .010, .06), Color("d8a828")); m.box(Vector3(0, .012, -.055), Vector3(.03, .010, .06), Color("d8a828"))
	return put(m, Vector3.ZERO, .003)
func tap(p: Vector2, _i: int) -> void: aim_x = clampf(ray_z(p, -.03).x, -.52, .52); next = 0.0
func drag(p: Vector2, _r: Vector2, _i: int) -> void: aim_x = clampf(ray_z(p, -.03).x, -.52, .52)
func feed(ax: float) -> bool:
	if air.size() > 5 or not pay(): return false
	air.append([Vector3(ax, .93, -.045), Vector3(R.randf_range(-.05, .05), 0, 0), 0.0, -1]); Au.play("till", 1.7, -12); nth += 1; G.s.stats.casino -= val(); if nth % 6 == 0: G.add_xp("gambling", 3); G.advance(.5)
	return true
func tick(d: float) -> void:
	next -= d; if not held.is_empty() and next <= 0.0: next = .24; feed(aim_x)
	arrow.position = Vector3(aim_x, .90 + .015 * sin(t * 7.0), -.03); chase(lamps, Color("fff8d0"), Color("c8862a") if kind == "pusher" else Color("3a8ab0"), 9.0 if jack > 0.0 else 4.0); jack = maxf(0.0, jack - d)
	acc += d; var guard := 0; while acc > 1.0 / 30.0 and guard < 3: acc -= 1.0 / 30.0; guard += 1; c.step(1.0 / 30.0)
	for a in air: # down the back, off the pins
		a[1].y -= 5.2 * d; a[0] += a[1] * d; a[2] += d * 9.0; var row := roundf((a[0].y - .30) / .115); if row >= 0 and row < 5 and row != a[3] and absf(a[0].y - .30 - row * .115) < .02: a[3] = row; a[1] = Vector3((R.randf() - .5) * .55, -.35, 0); Au.play("tick", 1.9 + R.randf() * .4, -16)
		a[0].x = clampf(a[0].x, -.54, .54)
	for a in air.filter(func(q): return q[0].y < .15): air.erase(a); c.add(a[0].x, .055 + R.randf() * .02, 1, "c", .15); Au.play("tick", 1.4, -10)
	for f in c.falls:
		down.append([Vector3(f[0], f[2], f[1]), Vector3(0, 0, .22), R.randf() * 6.0, f[3]]); if f[3] == "c": due += val(); run += 1; jack = maxf(jack, .5)
		else: _won(f[3])
	c.falls.clear()
	for f in down: f[1].y -= 6.0 * d; f[0] += f[1] * d; f[2] += d * 11.0; if f[0].y < -.21 and f[1].y < 0.0: f[1] = Vector3.ZERO; f[0].y = -9.0; if f[3] == "c": Au.play("till", 1.2 + R.randf() * .5, -7)
	down = down.filter(func(f): return f[0].y > -5.0)
	if due > 0.0 and down.is_empty():
		G.s.cash += due; won += due; G.s.stats.casino += due; pop("+" + G.gbp(due), Vector2(size.x * .5, size.y * .74), GOLD, 40 + mini(run * 3, 50)); if run >= 6: Au.play("cash"); jack = 1.5; msg = "%d COINS IN ONE GO" % run
		due = 0.0; run = 0
	_show()
func _won(k: String) -> void:
	Au.play("level"); jack = 2.5; pop(TOY[k].to_upper(), Vector2(size.x * .5, size.y * .55), Color("6af0d8"), 60)
	match k:
		"note": G.s.cash += 5.0; won += 5.0
		"tix": give(40)
		"ring": give(15); prize.append("A gull on a ring. The desk gives fifteen tickets back for them.")
		"watch": give(60); prize.append("A gold watch. Gold coloured. It stopped in the machine. Sixty tickets at the desk.")
	things.get(k).queue_free(); things.erase(k); c.add(R.randf_range(-.4, .4), .07, 1, k, .5) # there is always another
func leave() -> void:
	if due > 0.0: G.s.cash += due; won += due
	for a in air: G.s.cash += val()
	if won > 0.0 or paid > 0.0: UI.toast("%s in, %s out" % [G.gbp(paid), G.gbp(won)], UI.TEAL if won >= paid else UI.MUTE)
	G.s.needs.fun = clampf(G.s.needs.fun + minf(6.0, nth * .3), 0, 100)
func _show() -> void:
	shelf.position.z = c.face; var u := mm.multimesh; var k := 0; var g := 0
	for i in c.x.size():
		var e: String = c.typ[i]; var p := Vector3(c.x[i], c.y[i] + Coins.TH * .5, c.z[i]); sm.set_instance_transform(g, Transform3D(Basis(), p + Vector3(.004, -Coins.TH * .5 + .0012 + .0002 * (g % 5), .004))); g += 1
		if e != "c":
			if not things.has(e): things[e] = _toy(e)
			things[e].position = p; things[e].rotation.y = c.yaw[i]; continue
		var b_ := Basis(Vector3.UP, c.yaw[i]); if c.lv[i] > 0: b_ = Basis(Vector3(cos(c.yaw[i]), 0, sin(c.yaw[i])), .07) * b_
		if c.up[i] == 0 and c.z[i] > Coins.EDGE - Coins.RAD * .35: b_ = Basis(Vector3.RIGHT, (c.z[i] - Coins.EDGE + Coins.RAD * .35) * 16.0) * b_
		_coin(k, Transform3D(b_, p), c.yaw[i], .80 + .10 * mini(c.lv[i], 2)); k += 1
	for a in air: _coin(k, Transform3D(Basis(Vector3(0, 0, 1), a[2]) * Basis(Vector3.RIGHT, PI * .5), a[0]), .1, 1.0); k += 1
	for f in down: if f[3] == "c": _coin(k, Transform3D(Basis(Vector3.RIGHT, f[2]), f[0]), .1, 1.0); k += 1
	for h in heap: _coin(k, h[0], h[1] * TAU, .9); k += 1
	u.visible_instance_count = k; sm.visible_instance_count = mini(g, 420); for m in lit: (m as ShaderMaterial).set_shader_parameter("hot", minf(jack, 1.0))
func _coin(k: int, xf: Transform3D, yaw: float, shade: float) -> void: ## how worn it is and which way up it lies go with the coin, not with its place in the list
	mm.multimesh.set_instance_transform(k, xf); mm.multimesh.set_instance_custom_data(k, Color(fposmod(yaw * 7.31, 1.0), 1.0 if fposmod(yaw * 3.77, 1.0) > .5 else 0.0, shade, 0))
func draw_(_c: Control) -> void: tx("IN %s   OUT %s" % [G.gbp(paid), G.gbp(won)], Vector2(UI.margin(), 134), 26, CREAM)
func demo(i: int) -> void: if i % 16 == 0: aim_x = sin(i * .05) * .4; feed(aim_x)
