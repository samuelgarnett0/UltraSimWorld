class_name Training
extends RefCounted
## Learning to hit things properly, somewhere nobody minds: the pads at the gym, and the range in the old quarry.
class Pads extends Job: ## she holds them up, you hit them. Swipe down when the padded stick comes round
	var coach: Human; var pads := []; var cue := -1; var ct := 0.0; var span := 1.3; var gap := .6; var n_ := 0; var need := 22; var bat: Node3D; var swing := 0.0; var run_ := 0; var from := Vector2.ZERO; var aim_ := Vector3.ZERO; var side := 1.0; var stick: Node3D
	const AT := [Vector3(-.46, 1.55, -.34), Vector3(.46, 1.55, -.34), Vector3(-.52, 1.02, -.34), Vector3(.52, 1.02, -.34)]
	func view() -> void: look(Vector3(0, 1.48, -2.45), Vector3(0, 1.24, 0), 2.5, 1.75)
	func build() -> void:
		ground(Color("3a4656"), 0.0, Vector2(14, 10)); var m := MK.new(); m.box(Vector3(0, 1.6, 2.6), Vector3(14, 4.4, .1), Color("8fa3b4")); m.box(Vector3(0, .4, 2.52), Vector3(14, .9, .08), Color("2f6f8a")); for i in 3: m.cyl(Vector3(-3.0 + i * 3.0, 1.0, 1.9), Vector3(-3.0 + i * 3.0, 2.3, 1.9), .20, .20, 16, Color(["b8402c", "23262c", "b8402c"][i]))
		for s in [-1.0, 1.0]: m.box(Vector3(s * 2.1, .06, .9), Vector3(1.6, .12, 1.6), Color("4f8fb4"))
		put(m, Vector3.ZERO, .006); var l := Look.fresh(R).duplicate(true); coach = who(o.get("look", l), Vector3(0, 0, 0), "punch_ready", 0.0); sun.rotation_degrees = Vector3(-40, 200, 0)
		for i in 4: var q := MK.new(); q.cyl(Vector3(0, 0, .04), Vector3(0, 0, -.04), .15, .14, 24, Color("d8402c")); q.cyl(Vector3(0, 0, -.04), Vector3(0, 0, -.045), .06, .06, 18, Color.WHITE); var n := put(q, AT[i], .007); pads.append(n)
		bat = Node3D.new(); vp.add_child(bat); var b := MK.new(); b.cyl(Vector3(0, -.10, 0), Vector3(0, .12, 0), .018, .018, 10, Color("23262c")); b.box(Vector3(0, .42, 0), Vector3(.105, .60, .045), Color("e0bc80")); put(b, Vector3.ZERO, .005, bat); bat.position = Vector3(-.42, .98, -1.50); bat.rotation = Vector3(-.3, 0, .35)
		stick = Node3D.new(); vp.add_child(stick); var k := MK.new(); k.cyl(Vector3(-.9, 0, 0), Vector3(.9, 0, 0), .07, .07, 14, Color("3f8fd0")); put(k, Vector3.ZERO, .006, stick); stick.position = Vector3(3.0, 1.62, -.9)
	func start() -> void: need = 20 + level * 3; total = need; span = 1.35 - level * .13 + float(o.get("slack", 0.0)) * .8; gap = .5
	func note_() -> String: return "%d OF %d%s" % [mini(n_, need), need, "   %d IN A ROW" % run_ if run_ > 2 else ""]
	func tick(d: float) -> void:
		swing = maxf(0.0, swing - d * 4.5); var k := sin(swing * PI); bat.position = Vector3(-.42, .98, -1.50).lerp(aim_ + Vector3(0, -.45, -.18), k); bat.rotation = Vector3(-.3 + k * .5, 0, lerpf(.35, 1.0 * side, k))
		for i in 4: pads[i].scale = pads[i].scale.lerp(Vector3.ONE * (1.35 if cue == i else .82), 1.0 - exp(-d * 16.0)); pads[i].position = pads[i].position.lerp(AT[i], 1.0 - exp(-d * 12.0))
		stick.position.x = lerpf(stick.position.x, (lerpf(2.6, -.2, clampf(ct / span, 0.0, 1.0)) if cue == 4 else 3.4), 1.0 - exp(-d * 14.0))
		if not ready_ or ended: return
		if cue < 0:
			gap -= d; if gap > 0.0: return
			if n_ >= need: finish(); return
			n_ += 1; ct = 0.0; cue = 4 if n_ > 4 and R.randf() < .20 else R.randi() % 4; Au.play("tick", 1.3, -6); return
		ct += d; if ct > span: _miss("CLIPPED YOU" if cue == 4 else "TOO SLOW")
	func _miss(s: String) -> void: run_ = 0; no_(s); cue = -1; gap = .45; if s == "CLIPPED YOU": Au.play("hurt", 1.1, -6)
	func _hit() -> void:
		run_ += 1; var q := ct / span; swing = 1.0; yes_("LOVELY" if q < .4 else ("GOOD" if q < .7 else ""), Vector2.INF, 1.0); Au.play("hit", R.randf_range(.9, 1.15)); var i := cue; cue = -1; gap = maxf(.12, .42 - run_ * .02)
		if i < 4: pads[i].position += Vector3(0, .05, .28); coach.flex.shove(Vector3(0, 0, 1), 1.0) if coach.flex else null
	func tap(p: Vector2, _i: int) -> void:
		from = p; if cue < 0 or cue == 4: return
		for i in 4:
			if at(pads[i].global_position).distance_to(p) > size.y * .17: continue
			aim_ = AT[i]; side = -1.0 if AT[i].x > 0.0 else 1.0
			if i == cue: _hit()
			else: swing = 1.0; _miss("THE LIT ONE")
			return
	func drag(p: Vector2, _r: Vector2, _i: int) -> void: if cue == 4 and p.y - from.y > size.y * .10: run_ += 1; yes_("UNDER IT"); cue = -1; gap = .4; Au.play("whoosh")
	func draw_(c: Control) -> void:
		if cue >= 0 and cue < 4: var p := at(pads[cue].global_position); var k := 1.0 - ct / span; c.draw_arc(p, size.y * (.10 + .14 * k), 0, TAU, 40, UI.ACID, 7.0, true)
		elif cue == 4: pop_("SWIPE DOWN", c)
	func pop_(s: String, c: Control) -> void: var w_ := UI.F_TITLE.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 52).x; var p := Vector2((size.x - w_) * .5, size.y * .88); c.draw_string_outline(UI.F_TITLE, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, 52, 14, UI.INK); c.draw_string(UI.F_TITLE, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, 52, UI.CORAL)
	func bot(d: float) -> void:
		ready_ = true; if cue < 0: bot_t = .25; return
		bot_t -= d; if bot_t > 0.0: return
		if cue == 4: from = Vector2.ZERO; drag(Vector2(0, size.y * .2), Vector2.ZERO, 0)
		else: aim_ = AT[cue]; _hit()

class Targets extends Job: ## round ones and bad ones, not the lady with the cake
	var ts := []; var n_ := 0; var need := 24; var gap := .4; var mag := 8; var load_ := 0.0; var gun: Node3D; var kick_ := 0.0; var flash_: MeshInstance3D; var aim_ := Vector3(0, 1.3, -8); var shots := 0
	func view() -> void: look(Vector3(0, 1.62, 1.9), Vector3(0, 1.35, -6.0), 4.9, 2.6)
	func build() -> void:
		ground(Color("c9b48c"), 0.0, Vector2(40, 40), -14.0); var m := MK.new(); m.box(Vector3(0, 3.6, -15.5), Vector3(40, 7.4, 1.0), Color("d8ccb0")); for i in 12: m.box(Vector3(-15 + i * 2.7, 1.0 + (i * 7 % 5) * .9, -14.9), Vector3(2.4, 1.2 + (i * 3 % 4) * .5, .9), Color("c8b894").darkened((i % 3) * .05))
		for z in [-5.0, -8.0, -11.0]: m.box(Vector3(0, .32, z + .35), Vector3(12, .64, .30), Color("8a6a44")); for i in 7: m.ball(Vector3(-5.2 + i * 1.75, .72, z + .35), Vector3(.62, .17, .26), Color("b8a070"), 10, 6)
		m.box(Vector3(0, .98, .55), Vector3(7, .07, .6), Color("7a5636")); m.box(Vector3(-1.0, 1.06, .55), Vector3(.26, .09, .18), Color("3f6a3a")); put(m, Vector3.ZERO, .008)
		gun = Node3D.new(); vp.add_child(gun); var g := MK.new(); g.box(Vector3(0, .03, -.10), Vector3(.032, .042, .24), Color("2a2f38")); g.box(Vector3(0, -.055, .0), Vector3(.030, .13, .05), Color("3a2e26"), Vector2.ONE, Color(0, 0, 0, 0), Vector2(0, -.02)); g.box(Vector3(0, .055, -.20), Vector3(.008, .012, .012), Color("e8ecef")); put(g, Vector3.ZERO, .003, gun); flash_ = glow(Vector3(.10, .10, .10), Vector3(0, .03, -.30), Color("ffe08a"), gun); flash_.visible = false; gun.position = Vector3(.20, 1.50, 1.18); gun.scale = Vector3.ONE * 1.15
	func start() -> void: need = 22 + level * 3; total = 0
	func note_() -> String: return "%s   %d OF %d" % ["RELOADING" if load_ > 0.0 else "%d IN THE MAGAZINE" % mag, mini(n_, need), need]
	func _pop() -> void:
		n_ += 1; var lane := R.randi() % 3; var z: float = [-5.0, -8.0, -11.0][lane]; var nice := n_ > 3 and R.randf() < .17; var root := Node3D.new(); vp.add_child(root); root.position = Vector3(R.randf_range(-2.0, 2.0) * (1.0 + lane * .35), -1.2, z); var m := MK.new(); m.box(Vector3(0, .25, 0), Vector3(.06, .9, .05), Color("8a6a44"))
		if nice: m.cyl(Vector3(0, 1.18, 0), Vector3(0, 1.18, .03), .17, .17, 20, Color("f0c8a8")); m.cyl(Vector3(0, 1.26, -.01), Vector3(0, 1.26, .02), .20, .20, 20, Color("e8ecef")); m.box(Vector3(0, .82, .01), Vector3(.50, .46, .03), Color("c77fb0")); m.box(Vector3(.0, .86, .05), Vector3(.28, .13, .03), Color("f6ead0")); m.box(Vector3(0, .94, .05), Vector3(.28, .04, .03), Color("e8506a"))
		else: for i in 4: m.cyl(Vector3(0, .98, i * .012), Vector3(0, .98, .012 + i * .012), .34 - i * .085, .34 - i * .085, 28, [Color("f4f1ea"), Color("d8402c"), Color("f4f1ea"), Color("d8402c")][i])
		put(m, Vector3.ZERO, .008, root); if not nice: total += 1.0
		ts.append({n = root, nice = nice, t = 0.0, life = (1.9 - level * .16) * (1.0 + lane * .22) * (1.0 + float(o.get("slack", 0.0))), up = true, v = R.randf_range(-.9, .9) if n_ > 7 else 0.0})
	func tick(d: float) -> void:
		kick_ = maxf(0.0, kick_ - d * 7.0); flash_.visible = kick_ > .75; var w_ := Vector3(.20, 1.50 - (.35 * sin(clampf(load_ / .9, 0, 1) * PI)), 1.25); gun.position = gun.position.lerp(w_ + Vector3(0, .02, .05) * kick_, 1.0 - exp(-d * 24.0)); gun.look_at(aim_ + Vector3(0, kick_ * 1.6, 0), Vector3.UP)
		if load_ > 0.0: load_ -= d; if load_ <= 0.0: mag = 8; Au.play("clang", 1.6, -8)
		for q in ts.duplicate():
			q.t += d; q.n.position.y = move_toward(q.n.position.y, 0.28 if q.up else -1.3, d * 9.0); q.n.position.x += q.v * d
			if q.up and q.t > q.life: q.up = false; if not q.nice: run_out()
			if not q.up and q.n.position.y <= -1.25: q.n.queue_free(); ts.erase(q)
		if not ready_ or ended: return
		gap -= d; if gap <= 0.0 and n_ < need and ts.filter(func(q): return q.up).size() < 2 + int(level > 1): gap = R.randf_range(.45, .95) - level * .06; _pop()
		if n_ >= need and ts.is_empty(): finish()
	func run_out() -> void: Au.play("tick", .7, -6)
	func tap(p: Vector2, _i: int) -> void:
		if ended or load_ > 0.0: return
		mag -= 1; shots += 1; kick_ = 1.0; Au.play("shot", 1.2, -9); var best_ := {}; var bd := 1.0; aim_ = ray_z(p, -8.0)
		for q in ts: if q.up: var c := at(q.n.global_position + Vector3(0, .98, 0)); var rad := at(q.n.global_position + Vector3(.34, .98, 0)).distance_to(c) * (1.25 + minf(.4, float(o.get("slack", 0.0)))); var e := c.distance_to(p) / maxf(rad, 26.0); if e < bd: bd = e; best_ = q
		if not best_.is_empty():
			best_.up = false; Au.play("hit", 1.5, -8); var tw := create_tween(); tw.tween_property(best_.n, "rotation:x", -1.2, .12)
			if best_.nice: no_("NOT HER", Vector2.INF, 2.0)
			else: yes_("BULLSEYE" if bd < .35 else "HIT", at(best_.n.global_position + Vector3(0, 1.3, 0)))
		if mag <= 0: load_ = .9
	func bot(d: float) -> void:
		ready_ = true; bot_t -= d; if bot_t > 0.0 or load_ > 0.0: return
		for q in ts: if q.up and not q.nice and q.n.position.y > .2: bot_t = .3; tap(at(q.n.global_position + Vector3(0, .98, 0)), 0); return
