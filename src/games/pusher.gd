class_name Pusher
extends Booth
## The falls: feed it at the back, and hope at the front.
var c := Coins.new(); var mm: MultiMeshInstance3D; var shelf: MeshInstance3D; var air := []; var down := []; var acc := 0.0; var things := {}; var next := 0.0; var lamps := []; var due := 0.0; var jack := 0.0
var aim_x := 0.0; var arrow: MeshInstance3D; var run := 0; var nth := 0; var stand: Node3D
const TOY := {ring = "keyring", note = "£5 note", tix = "strip of tickets", watch = "gold watch"}
func val() -> float: return INFO[kind][1]
func view() -> void:
	var a := size.x / maxf(1.0, size.y); cam.fov = clampf(rad_to_deg(2.0 * atan(.60 / a)), 38.0, 56.0); cam.look_at_from_position(Vector3(0, 1.10, 1.62), Vector3(0, .15, .28))
func build() -> void:
	on = true; G.s.flags.erase("nothing"); var silver := kind == "pusher10"; var hue := Color("1f6f8a") if silver else Color("7a2f6a"); var trim := Color("e8b84a"); var m := MK.new(); var W := Coins.W; var E := Coins.EDGE
	m.box(Vector3(0, -.05, .28), Vector3(W * 2 + .02, .10, E * 2 - .56), Color("5f7486") if silver else Color("4a5a78")); m.box(Vector3(0, -.42, .42), Vector3(W * 2 + .5, .62, .80), hue.darkened(.25)); m.box(Vector3(0, -.24, .74), Vector3(W * 2 + .1, .05, .26), Color("2a2f44")) # ledge, belly and the tray
	for s: float in [-1.0, 1.0]:
		m.box(Vector3(s * (W + .125), .30, .24), Vector3(.13, 1.36, 1.00), hue); m.cyl(Vector3(s * (W + .06), -.05, .76), Vector3(s * (W + .06), .98, .76), .022, .022, 12, trim); m.box(Vector3(s * (W + .035), .03, .17), Vector3(.05, .20, .36), Color("8aa0b4")) # cheeks, posts, and the wall that stops before the front does
	m.box(Vector3(0, .42, -.10), Vector3(W * 2 + .1, 1.10, .06), hue.lightened(.12)); m.box(Vector3(0, .17, -.045), Vector3(W * 2, .12, .07), Color("c4d2de")); m.box(Vector3(0, 1.03, .22), Vector3(W * 2 + .42, .14, 1.06), hue.darkened(.12)); m.box(Vector3(0, -.115, .985), Vector3(W * 2 + .42, .05, .05), trim); put(m)
	var pins := MK.new(); for r in 5: for i in 9: pins.cyl(Vector3(-W + .10 + i * .137 + (r % 2) * .068, .30 + r * .115, -.07), Vector3(-W + .10 + i * .137 + (r % 2) * .068, .30 + r * .115, -.028), .008, .008, 8, trim)
	put(pins, Vector3.ZERO, .002); var s := MK.new(); s.box(Vector3(0, Coins.HI * .5 - .003, -.30), Vector3(W * 2 - .004, Coins.HI - .006, .60), Color("a9bccb")); s.box(Vector3(0, Coins.HI * .5, -.004), Vector3(W * 2 - .03, .05, .012), hue.lightened(.3)); shelf = put(s); words("FALLS", Vector3(0, Coins.HI * .5, .004), .045, Color("fff0b0"), Vector3.ZERO, shelf)
	words(INFO[kind][0], Vector3(0, .74, -.066), .115, Color("ffe48a")); words("%s A GO" % ("2p" if not silver else "10p"), Vector3(0, .245, -.064), .032, CREAM); lamps = bulbs(Vector3(-W - .12, .975, .75), Vector3(W + .12, .975, .75), 19); lamps.append_array(bulbs(Vector3(-W - .125, .86, .748), Vector3(-W - .125, -.02, .748), 9)); lamps.append_array(bulbs(Vector3(W + .125, .86, .748), Vector3(W + .125, -.02, .748), 9))
	var a := MK.new(); a.cyl(Vector3(0, .05, 0), Vector3(0, 0, 0), .034, .002, 14, Color("ff5a4c")); arrow = put(a, Vector3(0, .92, -.02)); var disc := MK.new(); var cc := Color("a9b4c0") if silver else Color("c9803e"); disc.cyl(Vector3(0, -Coins.TH * .5, 0), Vector3(0, Coins.TH * .5, 0), Coins.RAD * .985, Coins.RAD * .985, 22, cc); disc.cyl(Vector3(0, Coins.TH * .5, 0), Vector3(0, Coins.TH * .5 + .0012, 0), Coins.RAD * .80, Coins.RAD * .80, 22, cc.lightened(.22)); disc.cyl(Vector3(0, Coins.TH * .5 + .0012, 0), Vector3(0, Coins.TH * .5 + .0022, 0), Coins.RAD * .42, Coins.RAD * .36, 8, cc.darkened(.12))
	mm = MultiMeshInstance3D.new(); var mu := MultiMesh.new(); mu.transform_format = MultiMesh.TRANSFORM_3D; mu.mesh = disc.commit(Mats.toon(.0022)); mu.instance_count = 420; mu.visible_instance_count = 0; mm.multimesh = mu; vp.add_child(mm)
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
	shelf.position.z = c.face; var u := mm.multimesh; var k := 0
	for i in c.x.size():
		var e: String = c.typ[i]; var p := Vector3(c.x[i], c.y[i] + Coins.TH * .5, c.z[i]); if e != "c":
			if not things.has(e): things[e] = _toy(e)
			things[e].position = p; things[e].rotation.y = c.yaw[i]; continue
		var b_ := Basis(Vector3.UP, c.yaw[i]); if c.lv[i] > 0: b_ = Basis(Vector3(cos(c.yaw[i]), 0, sin(c.yaw[i])), .10) * b_
		if c.up[i] == 0 and c.z[i] > Coins.EDGE - Coins.RAD * .35: b_ = Basis(Vector3.RIGHT, (c.z[i] - Coins.EDGE + Coins.RAD * .35) * 16.0) * b_
		u.set_instance_transform(k, Transform3D(b_, p)); k += 1
	for a in air: u.set_instance_transform(k, Transform3D(Basis(Vector3(0, 0, 1), a[2]) * Basis(Vector3.RIGHT, PI * .5), a[0])); k += 1
	for f in down: if f[3] == "c": u.set_instance_transform(k, Transform3D(Basis(Vector3.RIGHT, f[2]), f[0])); k += 1
	u.visible_instance_count = k
func draw_(_c: Control) -> void: tx("IN %s   OUT %s" % [G.gbp(paid), G.gbp(won)], Vector2(UI.margin(), 134), 26, CREAM)
func demo(i: int) -> void: if i % 16 == 0: aim_x = sin(i * .05) * .4; feed(aim_x)
