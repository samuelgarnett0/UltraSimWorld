class_name Ride
extends RefCounted
## The two big sit-down machines: a light gun off the back of a bus, and a street race along the front.

## -------------------------------------------------------------- LAST BUS TO WYKE
class Shoot extends Booth:
	const MAG := 8; const SPOTS := 5
	var mag := MAG; var load_ := 0.0; var hp := 5; var foes := []; var pool := []; var old: Dictionary = {}; var boss := {}; var pots := []; var goo := []; var road := []; var clock_ := 0.0; var next := 1.0; var flash: MeshInstance3D; var fl := 0.0; var combo := 0; var shots := 0; var hits := 0; var hurt := 0.0; var shake := 0.0; var holes := []; var ended := -1.0; var moon: MeshInstance3D; var bus: Node3D
	func view() -> void: cam.fov = 52.0; cam.look_at_from_position(Vector3(0, 2.15, 1.25), Vector3(0, 1.55, -6.0)); if bus: bus.scale.x = clampf(size.x / maxf(1.0, size.y) * .435, .5, 1.6)
	func build() -> void:
		cam.far = 140.0; cam.environment.ambient_light_color = Color("7f8cc8"); cam.environment.ambient_light_energy = .85; cam.environment.background_mode = Environment.BG_COLOR; cam.environment.background_color = Color("141a3c"); cam.environment.fog_enabled = true; cam.environment.fog_light_color = Color("1f2a58"); cam.environment.fog_density = .012; vp.transparent_bg = false; sun.light_color = Color("a8c0ff"); sun.light_energy = .75; sun.rotation_degrees = Vector3(-40, 150, 0)
		moon = glow(Vector3(.01, .01, .01), Vector3(-26, 26, -100), Color("f4f0d8")); var sm := SphereMesh.new(); sm.radius = 4.2; sm.height = 8.4; moon.mesh = sm
		var st := MK.new(); st.box(Vector3(0, -.06, -58), Vector3(8.0, .1, 124), Color("3a3f58")); for s: float in [-1.0, 1.0]: st.box(Vector3(s * 5.2, .0, -58), Vector3(2.4, .16, 124), Color("6a6a84")); st.box(Vector3(s * 4.02, .02, -58), Vector3(.14, .16, 124), Color("8f8fa8"))
		put(st)
		for i in 7: # a street in seven pieces, going round and round
			var n := Node3D.new(); n.position.z = -i * 18.0; vp.add_child(n); road.append(n); var m := MK.new(); for j in 3: m.box(Vector3(0, .0, -j * 6.0), Vector3(.14, .012, 2.6), Color("d8d8e4"))
			for s: float in [-1.0, 1.0]:
				var x := s * 6.5; var z := 0.0; while z > -17.0: # a terrace, no two houses the same
					var w_ := R.randf_range(4.4, 6.4); var h := R.randf_range(5.6, 8.2); var c: Color = [Color("5a4a6c"), Color("6c5560"), Color("4a5674"), Color("705e58"), Color("54506a")][R.randi() % 5]; m.box(Vector3(x + s * 2.0, h * .5, z - w_ * .5), Vector3(4.0, h, w_ - .06), c); m.box(Vector3(x + s * 2.0, h + .5, z - w_ * .5), Vector3(3.4, 1.1, w_ - .06), c.darkened(.35), Vector2(.3, 1.0))
					m.box(Vector3(x - s * .02, 1.05, z - w_ * .22), Vector3(.08, 2.1, .95), [Color("a83a48"), Color("3a6a8a"), Color("c8a84a")][R.randi() % 3])
					for k in 3: var lit := R.randf() < .4; glow(Vector3(.05, 1.15, 1.0), Vector3(x - s * .02, [1.6, h * .62, h * .62][k], z - w_ * [.68, .28, .72][k]), Color("ffd890") if lit else Color("232a4c"), n)
					z -= w_
				m.cyl(Vector3(s * 4.4, 0, -4), Vector3(s * 4.4, 4.6, -4), .06, .045, 8, Color("2a2f44")); m.box(Vector3(s * 4.0, 4.6, -4), Vector3(.9, .08, .14), Color("2a2f44")); glow(Vector3(.5, .07, .16), Vector3(s * 3.75, 4.54, -4), Color("ffe6b0"), n)
			if i % 2 == 0: m.cyl(Vector3(4.7, 0, -11), Vector3(4.7, 1.1, -11), .19, .19, 14, Color("c8323c")); m.ball(Vector3(4.7, 1.12, -11), Vector3(.22, .12, .22), Color("c8323c"), 14, 6)
			else: m.box(Vector3(-4.8, .5, -12), Vector3(.62, 1.0, .6), Color("3a5a48"))
			put(m, Vector3.ZERO, .012, n)
		var b := MK.new(); for s: float in [-1.0, 1.0]: b.box(Vector3(s * 1.52, 2.0, -.25), Vector3(.22, 2.6, .16), Color("c8323c")); b.box(Vector3(s * 1.38, 2.0, -.25), Vector3(.06, 2.5, .12), Color("e8e2d0")); b.cyl(Vector3(s * 1.12, .9, -.1), Vector3(s * 1.12, 3.2, -.1), .024, .024, 10, Color("ffd23c"))
		b.box(Vector3(0, .98, -.28), Vector3(3.3, .30, .18), Color("c8323c")); b.box(Vector3(0, 1.145, -.28), Vector3(3.3, .035, .22), Color("e8e2d0")); b.box(Vector3(0, 3.22, -.25), Vector3(3.3, .26, .2), Color("c8323c")); b.cyl(Vector3(-1.4, 1.36, -.12), Vector3(1.4, 1.36, -.12), .022, .022, 10, Color("ffd23c")); bus = put(b, Vector3.ZERO, .008); view()
		words("N° 1  WYKE", Vector3(0, 3.22, -.10), .17, Color("ffe48a")); flash = glow(Vector3(.05, .05, .05), Vector3(0, 0, -50), Color("fff4c0")); flash.visible = false
		for i in SPOTS: pool.append(_drowned(1.0))
		boss = _drowned(1.75); var l := Look.random(R); l.old = true; var o := Human.make(l); vp.add_child(o); o.visible = false; o.rotation.y = PI; old = {h = o, on = false, z = 0.0, x = 0.0}
		for i in 46: var q := glow(Vector3.ONE * R.randf_range(.03, .09), Vector3(0, -9, 0), [Color("3fae8a"), Color("2a7a66"), Color("7fe0b8")][i % 3]); q.visible = false; goo.append({n = q, v = Vector3.ZERO, t = 0.0})
		for i in 3:
			var q := MK.new(); q.cyl(Vector3(-.22, 0, 0), Vector3(.22, 0, 0), .20, .20, 14, Color("d9772f")); for k in 3: q.cyl(Vector3(-.2 + k * .2 - .015, 0, 0), Vector3(-.2 + k * .2 + .015, 0, 0), .215, .215, 14, Color("7a4a2a"))
			var pn := put(q, Vector3(0, -9, 0), .006); pots.append({n = pn, t = -1.0, a = Vector3.ZERO, b = Vector3.ZERO})
	func _drowned(sc: float) -> Dictionary: ## somebody who missed the last bus in 1974 and went for a swim
		var l := Look.random(R); l.skin = 12; l.tone = [0.0, 0.0, 0.0, 0.0]; var h := Human.make(l); vp.add_child(h); h.rotation.y = PI; h.scale = Vector3.ONE * sc; h.studio(Vector3(.3, .5, .9)); h.visible = false; h.emote(-1.0); var sm := CylinderMesh.new(); sm.top_radius = .34; sm.bottom_radius = .34; sm.height = .006; sm.radial_segments = 20; glow(Vector3.ONE, Vector3(0, .012, 0), Color("1a1f44"), h).mesh = sm; return {h = h, on = false, z = 0.0, x = 0.0, hp = 1, st = "run", t = 0.0, sp = 4.0, sc = sc, w = 0.0, dx = 0.0}
	func start() -> void:
		mag = MAG; load_ = 0.0; hp = 5; clock_ = 0.0; next = .8; combo = 0; shots = 0; hits = 0; ended = -1.0; boss.on = false; boss.h.visible = false; old.on = false; old.h.visible = false
		for f in pool: f.on = false; f.h.visible = false
		for p in pots: p.t = -1.0; p.n.position.y = -9.0
	func _send() -> void:
		var fr := pool.filter(func(f): return not f.on); if fr.is_empty(): return
		var f: Dictionary = fr[0]; var fast := R.randf() < .25 + clock_ * .004; f.on = true; f.st = "run"; f.t = 0.0; f.hp = 1 if fast else 2; f.sp = R.randf_range(6.4, 8.2) if fast else R.randf_range(3.6, 4.8) + clock_ * .02; f.x = R.randf_range(-3.0, 3.0); f.dx = R.randf_range(-.9, .9); f.z = -30.0; f.w = R.randf() * TAU; f.h.visible = true; f.h.rotation = Vector3(0, PI, 0); f.h.play("sprint" if fast else "walk_limp", 1.25)
	func tick(d: float) -> void:
		var v := 6.5 if on else 3.0; for n in road: n.position.z -= v * d; if n.position.z < -108.0: n.position.z += 126.0
		if load_ > 0.0:
			load_ -= d; if load_ <= 0.0: mag = MAG; Au.play("clunk", 1.5, -6)
		fl -= d; flash.visible = fl > 0.0; hurt = maxf(0.0, hurt - d); shake = maxf(0.0, shake - d * 2.4); cam.h_offset = sin(t * 1.7) * .012 + sin(t * 61.0) * shake * .05; cam.v_offset = sin(t * 9.0) * .010 + cos(t * 53.0) * shake * .05
		for g in goo: if g.t > 0.0: g.t -= d; g.v.y -= 9.0 * d; g.n.position += g.v * d; g.n.visible = g.t > 0.0 and g.n.position.y > 0.0
		if not on: return
		clock_ += d; next -= d
		if clock_ < 58.0 and next <= 0.0: next = maxf(.55, 1.7 - clock_ * .018) * R.randf_range(.7, 1.2); _send(); if clock_ > 8.0 and not old.on and R.randf() < .10: _pensioner()
		if clock_ >= 60.0 and not boss.on and ended < 0.0 and pool.all(func(f): return not f.on): boss.on = true; boss.st = "run"; boss.hp = 24; boss.x = 0.0; boss.dx = 0.0; boss.z = -34.0; boss.t = 0.0; boss.sp = 5.0; boss.h.visible = true; boss.h.play("walk", .8); msg = "THE HARBOUR MASTER WANTS A WORD"; since = t; Au.play("horn", .6)
		for f in pool: _move(f, d)
		_boss(d)
		if old.on:
			old.z += 4.4 * d; old.h.position = Vector3(old.x, 0, old.z); if old.z > -2.0: old.on = false; old.h.visible = false; score += 150; pop("HE'S ON.  +150", size * Vector2(.5, .6), Color("5ae08a"), 46); Au.play("chime")
		for p in pots:
			if p.t < 0.0: continue
			p.t += d * .62; var k: float = p.t; p.n.position = (p.a as Vector3).lerp(p.b, k) + Vector3(0, sin(k * PI) * 2.4, 0); p.n.rotation += Vector3(4, 2, 0) * d; if k >= 1.0: p.t = -1.0; p.n.position.y = -9.0; _ouch("A LOBSTER POT")
		if ended >= 0.0:
			ended += d; if ended > 1.6: var acc := float(hits) / maxf(1, shots); score += int(acc * 500) + hp * 100; done(); banner = ["LAST STOP" if hp > 0 else "TERMINATED HERE", t, hp > 0]; msg = "%d%% ACCURATE" % int(acc * 100)
	func _pensioner() -> void: old.on = true; old.z = -26.0; old.x = R.randf_range(-2.0, 2.0); old.h.visible = true; old.h.play("jog", 1.1); msg = "DON'T SHOOT THE PENSIONER"; since = t
	func _move(f: Dictionary, d: float) -> void:
		if not f.on: return
		f.t += d; var h: Human = f.h
		match f.st:
			"run":
				f.z += f.sp * d; f.x = clampf(f.x + sin(t * 1.6 + f.w) * f.dx * d, -3.4, 3.4); if f.z > -7.0: f.x = lerpf(f.x, clampf(f.x, -1.0, 1.0), d * 2.0)
				if f.z > -1.75: f.z = -1.75; f.st = "grab"; f.t = 0.0; h.play("handsup")
			"grab": if f.t > .75: _ouch("GET OFF THE BUS"); f.st = "off"; f.t = 0.0; h.play("knock_b", 1.0, true)
			"hit": f.z -= 2.0 * d; if f.t > .26: f.st = "run"; h.play("walk_limp", 1.3)
			"off", "dead": f.z -= 6.5 * d; if f.t > 1.5: f.on = false; h.visible = false; return
		h.position = Vector3(f.x, 0, f.z)
	func _boss(d: float) -> void:
		if not boss.on: return
		boss.t += d; var h: Human = boss.h
		if boss.st == "run":
			boss.z = minf(-9.0, boss.z + boss.sp * d); boss.x = sin(t * .9) * 1.8; if boss.z >= -9.01 and boss.t > maxf(1.2, 2.2 - (24 - boss.hp) * .04): boss.t = 0.0; _throw()
		elif boss.st == "dead": boss.z -= 5.0 * d; if boss.t > 1.6: boss.on = false; h.visible = false
		h.position = Vector3(boss.x, 0, boss.z)
	func _throw() -> void:
		boss.h.play("cheer", 1.6, true); for p in pots: if p.t < 0.0: p.t = 0.0; p.a = Vector3(boss.x, 2.9, boss.z); p.b = Vector3(R.randf_range(-.7, .7), 2.0, .5); Au.play("whoosh", .7); return
	func _ouch(why: String) -> void:
		hp -= 1; combo = 0; hurt = .5; shake = 1.0; Au.play("hurt", .9); pop(why, size * .5, Color("ff5a4c"), 54); if hp <= 0 and ended < 0.0: ended = 0.0; Au.play("fall")
	func _splat(at_: Vector3, n: int) -> void: for g in goo: if g.t <= 0.0: g.t = .7; g.n.position = at_; g.v = Vector3(R.randf_range(-2, 2), R.randf_range(.5, 3.4), R.randf_range(-2.5, .5)); n -= 1; if n <= 0: return
	func _head(f: Dictionary) -> Vector3: return Vector3(f.x, 1.58 * f.get("sc", 1.0), f.z + .05)
	func tap(p: Vector2, _i: int) -> void:
		if not on or hp <= 0: return
		if _mag().has_point(p): _load(); return
		if load_ > 0.0: return
		if mag <= 0: Au.play("tick", 1.8); pop("RELOAD", p, CREAM, 40); return
		mag -= 1; shots += 1; fl = .05; flash.position = ray_z(p, -1.0); shake = maxf(shake, .25); Au.play("shot", 1.1, -6); if G.settings.get("buzz", true): Input.vibrate_handheld(18)
		for q in pots: if q.t >= 0.0 and at(q.n.position).distance_to(p) < size.y * .11: q.t = -1.0; _splat(q.n.position, 6); q.n.position.y = -9.0; hits += 1; score += 80; pop("80", p, GOLD, 40); Au.play("wood"); return
		var l := pool.filter(func(f): return f.on and f.st in ["run", "grab", "hit"]); if boss.on and boss.st == "run": l.append(boss)
		if old.on: l.append(old)
		l.sort_custom(func(a, b_): return a.z > b_.z)
		for f in l:
			var sc: float = f.get("sc", 1.0); var top := at(Vector3(f.x, 1.80 * sc, f.z)); var bot := at(Vector3(f.x, 0, f.z)); var hd := at(_head(f)); var tall := bot.y - top.y; var pad := size.y * .012
			var head := hd.distance_to(p) < tall * .095 + pad; if not head and (absf(p.x - top.x) > tall * .16 + pad or p.y < top.y or p.y > bot.y): continue
			if f == old: score = maxi(0, score - 200); combo = 0; pop("THAT WAS MR PRITCHARD  -200", p, Color("ff5a4c"), 44); Au.play("no"); old.on = false; old.h.play("down"); get_tree().create_timer(.8).timeout.connect(func(): if is_instance_valid(old.h) and not old.on: old.h.visible = false); return
			hits += 1; combo += 1; _splat(_head(f) if head else Vector3(f.x, 1.15 * sc, f.z + .1), 9 if head else 6); f.hp -= 2 if head else 1; var v := (60 if head else 25) + mini(combo, 20) * 2
			if f.hp > 0:
				score += v / 2; if f != boss: f.st = "hit"; f.t = 0.0; f.h.play("hurt", 1.4, true)
			else:
				f.st = "dead"; f.t = 0.0; f.h.play("knock_b", 1.2, true); score += v * (12 if f == boss else 1); if f == boss: ended = 0.0; Au.play("crash"); pop("RETIRED EARLY", size * .5, GOLD, 80)
			Au.play("hit", 1.3 if head else 1.0, -5); pop(("HEAD  %d" if head else "%d") % v, p, GOLD if head else CREAM, 44 if head else 32); return
		combo = 0; Au.play("glass" if absf(p.x / size.x - .5) > .34 else "tick", 1.4, -12)
	func _mag() -> Rect2: return Rect2(size.x - UI.margin() - 210, size.y - 120, 210, 110)
	func _load() -> void: if load_ <= 0.0 and mag < MAG: load_ = .55; Au.play("ratchet")
	func draw_(_c: Control) -> void:
		if not on: return
		var r := _mag(); UI.bar(hud, r, Color(0, 0, 0, .72), 1, UI.TEAL, .2); for i in MAG: var q := Vector2(r.position.x + 26 + i * 21, r.position.y + 26); hud.draw_rect(Rect2(q, Vector2(13, 42)), GOLD if i < mag and load_ <= 0.0 else Color(CREAM, .18)); if i < mag and load_ <= 0.0: hud.draw_circle(q + Vector2(6.5, 1), 6.5, Color("e88a4a"))
		tx("RELOAD" if load_ <= 0.0 else "LOADING", r.position + Vector2(105, 98), 24, CREAM if mag > 0 else Color("ff5a4c"), true); for i in 5: UI.star(hud, Vector2(UI.margin() + 20 + i * 40, 36), 15, Color("ff5a6a") if i < hp else Color(CREAM, .2))
		if combo > 2: tx("x%d" % combo, Vector2(UI.margin() + 4, 104), 48, GOLD)
		if boss.on and boss.st == "run": var w_ := size.x * .4; UI.bar(hud, Rect2(size.x * .5 - w_ * .5, 104, w_, 20), Color(0, 0, 0, .7), 0, CREAM, .3); UI.bar(hud, Rect2(size.x * .5 - w_ * .5 + 3, 107, (w_ - 6) * boss.hp / 24.0, 14), Color("ff5a4c"), 0, CREAM, .3)
		if hurt > 0.0: hud.draw_rect(Rect2(Vector2.ZERO, size), Color(.8, .1, .1, hurt * .5))
	func demo(i: int) -> void:
		if mag <= 0: _load(); return
		if i % 17 != 0: return
		for q in pots: if q.t > .3: tap(at(q.n.position), 0); return
		var l := pool.filter(func(f): return f.on and f.st in ["run", "grab"] and f.z > -18.0); if boss.on and boss.st == "run": l.append(boss)
		if l.is_empty(): return
		l.sort_custom(func(a, b_): return a.z > b_.z); tap(at(Vector3(l[0].x, 1.2 * l[0].sc, l[0].z)) + Vector2(R.randfn(0, 14), R.randfn(0, 14)), 0)

## -------------------------------------------------------------- NIGHT COAST
class Race extends Booth:
	const N := 260; const LAPS := 2; const WIDE := 5.2; const TOP := 46.0
	var P := PackedVector3Array(); var K := PackedFloat32Array(); var L := 0.0; var cars := []; var me := {}; var steer := 0.0; var pads := {}; var go := 0.0; var boost := 0.0; var fuel := 0.0; var drift := 0.0; var fin := -1.0; var cam_x := 0.0; var smoke := []; var lights_ := []; var place_ := 4; var order := []; var said := 3
	func _p(a: float) -> Vector3: var r := 118.0 + 26.0 * sin(2.0 * a + .6) + 15.0 * sin(3.0 * a + 2.1) + 7.0 * sin(5.0 * a); return Vector3(cos(a) * r * 1.25, 4.0 + 3.4 * sin(2.0 * a) + 1.6 * sin(3.0 * a + 1.0), sin(a) * r)
	func on_(s: float) -> Vector3: var f := fposmod(s / L, 1.0) * N; var i := int(f); return P[i % N].lerp(P[(i + 1) % N], f - i)
	func way(s: float) -> Vector3: return (on_(s + 3.0) - on_(s - 3.0)).normalized()
	func bend(s: float) -> float: var f := fposmod(s / L, 1.0) * N; var i := int(f); return lerpf(K[i % N], K[(i + 1) % N], f - i)
	func side(s: float) -> Vector3: return way(s).cross(Vector3.UP).normalized()
	func view() -> void: cam.far = 420.0; cam.fov = 62.0
	func build() -> void:
		# even steps along the lap, so a metre is a metre
		var raw := PackedVector3Array(); for i in 2401: raw.append(_p(i * TAU / 2400.0))
		var run := PackedFloat32Array([0.0]); for i in 2400: run.append(run[i] + raw[i].distance_to(raw[i + 1]))
		L = run[2400]; var j := 0
		for i in N:
			var want := L * i / N; while run[j + 1] < want: j += 1
			P.append(raw[j].lerp(raw[j + 1], (want - run[j]) / maxf(.001, run[j + 1] - run[j])))
		for i in N: var a := P[i] - P[(i + N - 2) % N]; var b := P[(i + 2) % N] - P[i]; a.y = 0; b.y = 0; K.append(a.signed_angle_to(b, Vector3.UP) / (L / N * 2.0))
		vp.transparent_bg = false; var e := cam.environment; e.background_mode = Environment.BG_COLOR; e.background_color = Color("1a1440"); e.ambient_light_color = Color("8a86d8"); e.ambient_light_energy = .95; e.fog_enabled = true; e.fog_light_color = Color("3a2560"); e.fog_density = .0035; sun.light_color = Color("c0b0ff"); sun.light_energy = .7; sun.rotation_degrees = Vector3(-35, 40, 0)
		var m := MK.new(); var gl := {}; var rd := Color("33334e")
		for i in N:
			var a := P[i]; var b := P[(i + 1) % N]; var sa := side(L * i / N); var sb := side(L * (i + 1) / N); var up := Vector3(0, .02, 0)
			m.quad(a - sa * WIDE, a + sa * WIDE, b + sb * WIDE, b - sb * WIDE, rd if i % 2 else rd.lightened(.03)); for s: float in [-1.0, 1.0]: # the kerbs, red and white
				var c := Color("e84a5a") if i % 2 else Color("f4f0ff"); m.quad(a + sa * s * WIDE + up - sa * .35, a + sa * s * WIDE + up + sa * .35, b + sb * s * WIDE + up + sb * .35, b + sb * s * WIDE + up - sb * .35, c)
			if i % 3 == 0: m.quad(a - sa * .08 + up, a + sa * .08 + up, b + sb * .08 + up, b - sb * .08 + up, Color("ffd66a"))
			m.quad(a + sa * (WIDE + .3) - up, a + sa * 26.0 + Vector3(0, 1.5, 0), b + sb * 26.0 + Vector3(0, 1.5, 0), b + sb * (WIDE + .3) - up, Color("2a4a4e") if i % 2 else Color("2c4e50")) # grass inland
			m.quad(a - sa * 11.0 - Vector3(0, .2, 0), a - sa * (WIDE + .3) - up, b - sb * (WIDE + .3) - up, b - sb * 11.0 - Vector3(0, .2, 0), Color("a8906a") if i % 2 else Color("a48c68")) # sand on the other
			var wl := a - sa * (WIDE + .75); m.box(wl + Vector3(0, .42, 0), Vector3(.18, .84, .18), Color("e8e4f4")); var wn := b - sb * (WIDE + .75); m.cyl(wl + Vector3(0, .74, 0), wn + Vector3(0, .74, 0), .035, .035, 5, Color("8fd8e8")); m.cyl(wl + Vector3(0, .42, 0), wn + Vector3(0, .42, 0), .028, .028, 5, Color("8fd8e8"))
			if i % 8 == 0: var s: float = 1.0 if i % 16 else -1.0; var o := a + sa * s * (WIDE + 1.3); m.cyl(o, o + Vector3(0, 6.2, 0), .09, .06, 7, Color("20223c")); m.cyl(o + Vector3(0, 6.2, 0), o + Vector3(0, 6.35, 0) - sa * s * 1.5, .05, .05, 6, Color("20223c")); gl[o + Vector3(0, 6.3, 0) - sa * s * 1.7] = Vector3(.7, .14, .7)
			if i % 7 == 3 and absf(K[i]) < .02: _house(m, a + sa * R.randf_range(15.0, 20.0), sa)
			if absf(K[i]) > .0085 and i % 3 == 0: # chevrons on the outside of anything tight
				var s := signf(K[i]); var o := a + sa * s * (WIDE + 1.6) + Vector3(0, .9, 0); var by := Basis.looking_at(way(L * i / N), Vector3.UP); _panel(o, by, "<<<" if K[i] > 0 else ">>>")
		put(m, Vector3.ZERO, .02); for p in gl: glow(gl[p], p, Color("ffe0a0"))
		var sea := glow(Vector3(900, .1, 900), Vector3(0, -1.6, 0), Color("1c2a66")); sea.name = "sea"; var sm := SphereMesh.new(); sm.radius = 14.0; sm.height = 28.0; var mo := glow(Vector3.ONE, Vector3(-240, 120, -260), Color("fff0d8")); mo.mesh = sm
		var g := MK.new(); var w0 := side(0.0); var q0 := P[0]; for s: float in [-1.0, 1.0]: g.cyl(q0 + w0 * s * 6.4, q0 + w0 * s * 6.4 + Vector3(0, 6.4, 0), .16, .16, 10, Color("e8e4f4"))
		put(g); var bn := Node3D.new(); vp.add_child(bn); bn.global_transform = Transform3D(Basis.looking_at(way(0.0), Vector3.UP), q0 + Vector3(0, 5.8, 0)); glow(Vector3(12.8, 1.3, .2), Vector3.ZERO, Color("ff4f8a"), bn); words("NIGHT COAST", Vector3(0, 0, .14), 1.0, Color("fff4d8"), Vector3.ZERO, bn); for i in 14: glow(Vector3(WIDE * 2 / 14.0, .02, .5), Vector3(-WIDE + (i + .5) * WIDE * 2 / 14.0, -5.76, 0), Color.WHITE if i % 2 else Color("14141c"), bn)
		var ty := ["sport", "hatch", "saloon", "city"]; var co := ["ffd23f", "19808a", "b3202f", "cfd6e4"]; var nm := rivals("race", 1000); for i in 4:
			var c := Car.make(ty[i], co[i]); c.process_mode = Node.PROCESS_MODE_DISABLED; vp.add_child(c); glow(Vector3(1.9, .012, 4.5), Vector3(0, .035, 0), Color("14122a"), c); cars.append({c = c, s = 0.0, x = 0.0, v = 0.0, name = "YOU" if i == 0 else str(nm[i - 1][0]), sk = .955 + i * .02 + R.randf_range(-.02, .02), w = R.randf() * TAU, yaw = 0.0, fin = -1.0})
		if not mate.is_empty(): cars[1].name = str(mate.name).to_upper()
		me = cars[0]; for i in 16: var q := glow(Vector3.ONE * .22, Vector3(0, -20, 0), Color("d8d4f0")); smoke.append({n = q, t = 0.0, v = Vector3.ZERO})
		_grid(); _camera(1.0)
	func _house(m: MK, at_: Vector3, out: Vector3) -> void:
		var c: Color = [Color("6a4a86"), Color("80506c"), Color("4a5c94"), Color("7a6286")][R.randi() % 4]; var h := R.randf_range(6, 11); m.box(at_ + Vector3(0, h * .5, 0), Vector3(8, h, 8), c); m.box(at_ + Vector3(0, h + .3, 0), Vector3(8.5, .6, 8.5), c.lightened(.2)); for y in int(h / 3.0): for k in 3: if R.randf() < .6: for s: float in [-1.0, 1.0]: glow(Vector3(1.1, 1.3, 8.1), at_ + Vector3(-2.6 + k * 2.6, 1.8 + y * 3.0, 0), Color("ffd48a") if R.randf() < .7 else Color("8ae0ff")); break
	func _panel(o: Vector3, by: Basis, s: String) -> void: var n := Node3D.new(); vp.add_child(n); n.global_transform = Transform3D(by, o); glow(Vector3(2.0, .8, .08), Vector3.ZERO, Color("ff4f6a"), n); words(s, Vector3(0, 0, .06), .7, Color("fff4d8"), Vector3.ZERO, n)
	func _grid() -> void: for i in 4: var c: Dictionary = cars[i]; c.s = -8.0 - [3, 2, 1, 0][i] * 5.0; c.x = [-1.0, 1.0, -1.0, 1.0][i] * 2.2; c.v = 0.0; c.fin = -1.0; c.yaw = 0.0; _seat(c)
	func _seat(c: Dictionary) -> void:
		var f := way(c.s); var n: Car = c.c; var p: Vector3 = on_(c.s) + side(c.s) * float(c.x); n.global_transform = Transform3D(Basis.looking_at(f, Vector3.UP) * Basis(Vector3.UP, c.yaw), p); for q in n.wheels: if q is Node3D: q.rotation.x -= c.v * .05
	func start() -> void: _grid(); go = 3.2; said = 4; fin = -1.0; boost = 0.0; fuel = .3; drift = 0.0; steer = 0.0; order = []; place_ = 4; msg = "THUMBS STEER. HOLD A BEND TO SLIDE, THEN IT KICKS"
	func tick(d: float) -> void:
		for q in smoke: if q.t > 0.0: q.t -= d; q.n.position += q.v * d; q.n.scale = Vector3.ONE * (1.6 - q.t * 1.6); if q.t <= 0.0: q.n.position.y = -20.0
		if not on: me.s += 9.0 * d if P.size() and banner.is_empty() else 0.0; _seat(me); _camera(d); return
		var want := 0.0; for k in pads: want += pads[k]
		if Input.get_axis("ui_left", "ui_right") != 0.0: want = Input.get_axis("ui_left", "ui_right")
		steer = move_toward(steer, clampf(want, -1, 1), d * (5.0 if want != 0.0 else 7.0)); if go > 0.0:
			go -= d; var c := ceili(go - .2); if c != said and c >= 0: said = c; Au.play("beep", 1.0 if c > 0 else 1.7); pop(str(c) if c > 0 else "GO", size * Vector2(.5, .42), GOLD, 130)
			_camera(d); if go > .2: return
		var kv := bend(me.s); var off := absf(me.x) > WIDE - .4; var top := TOP * (.52 if off else 1.0) + (13.0 if boost > 0.0 else 0.0); boost = maxf(0.0, boost - d)
		me.v = move_toward(me.v, top if fin < 0.0 else 16.0, d * (15.0 if me.v < top else 26.0)); var g: float = me.v / TOP
		if absf(steer) > .85 and signf(steer) == signf(-kv) and absf(kv) > .006 and me.v > 26.0 and not off: drift = minf(1.6, drift + d); fuel = minf(1.0, fuel + d * .55); _puff(me)
		else:
			if drift > .75 and fin < 0.0: boost = .55 + drift * .55; pop("KICK", size * Vector2(.5, .62), Color("ff8ad0"), 56); Au.play("whoosh", .8)
			drift = 0.0
		me.x += (steer * 10.5 * minf(1.0, g * 1.5) + kv * me.v * me.v * .165) * d; me.yaw = lerpf(me.yaw, -steer * (.16 + minf(drift, .8) * .42), d * 7.0)
		if absf(me.x) > WIDE + .35: me.x = signf(me.x) * (WIDE + .35); if me.v > 22.0: me.v *= 1.0 - d * 2.2; _puff(me)
		me.s += me.v * d
		for i in range(1, 4):
			var c: Dictionary = cars[i]; var kk := bend(c.s + 6.0); var gap: float = me.s - c.s; var tv: float = TOP * c.sk * (1.0 - minf(.20, absf(kk) * 9.0)) * (1.0 + clampf(gap * .0022, -.10, .12)); if c.fin >= 0.0: tv = 14.0
			c.v = move_toward(c.v, tv, d * 13.0); var tx_: float = clampf(-kk * 210.0 + sin(t * .7 + c.w) * 1.4, -WIDE + 1.0, WIDE - 1.0); for o in cars: if o != c and o.s - c.s > 0.0 and o.s - c.s < 11.0 and absf(o.x - tx_) < 2.1: tx_ = clampf(o.x + (2.6 if o.x < 0 else -2.6), -WIDE + .9, WIDE - .9)
			var nx := move_toward(c.x, tx_, d * 4.2); c.yaw = lerpf(c.yaw, -(nx - c.x) / maxf(d, .001) * .035, d * 6.0); c.x = nx; c.s += c.v * d
		for i in 4: for j in range(i + 1, 4): # paint is swapped
			var a: Dictionary = cars[i]; var b: Dictionary = cars[j]; var ds: float = a.s - b.s; var dx: float = a.x - b.x; if absf(ds) > 4.3 or absf(dx) > 1.95: continue
			if absf(dx) > 1.2: var ps := (1.95 - absf(dx)) * .5 * (1.0 if dx >= 0 else -1.0); a.x += ps; b.x -= ps
			else:
				var back: Dictionary = a if ds < 0 else b; var fr: Dictionary = b if ds < 0 else a; var dv: float = back.v - fr.v; if dv > 0.0: back.v -= dv * .8 + 1.0; fr.v += dv * .35
				back.s = minf(back.s, fr.s - 4.3)
			if i == 0 and t - since > .5: Au.play("knock", .7, -4); since = minf(since, t - 5.0)
		for c in cars:
			if c.fin < 0.0 and c.s >= L * LAPS: c.fin = t; order.append(c.name)
			_seat(c)
		place_ = 1 + cars.filter(func(c): return c != me and (c.fin >= 0.0 and me.fin < 0.0 or c.s > me.s and not (me.fin >= 0.0 and c.fin < 0.0))).size(); _camera(d)
		if me.fin >= 0.0 and fin < 0.0: fin = 0.0; Au.play("level" if place_ == 1 else "good")
		if fin >= 0.0:
			fin += d
			if fin > 1.6:
				var tm: float = me.fin - t0_; score = maxi(50, int(1500.0 - tm * 14.0)) + [600, 300, 120, 0][place_ - 1]; done(); if not mate.is_empty(): mated(me.fin < cars[1].fin or cars[1].fin < 0.0)
				banner = [["FIRST", "SECOND", "THIRD", "LAST"][place_ - 1], t, place_ == 1]; msg = "%.1f SECONDS. %s" % [tm, "NOBODY NEAR YOU" if place_ == 1 else "%s WON IT" % order[0]]
		elif go > 0.0 or me.s < 0.0: t0_ = t
	var t0_ := 0.0
	func _puff(c: Dictionary) -> void: for q in smoke: if q.t <= 0.0: q.t = .5; q.n.position = on_(c.s - 1.6) + side(c.s) * (c.x + R.randf_range(-.8, .8)) + Vector3(0, .15, 0); q.v = Vector3(R.randf_range(-1, 1), 1.3, R.randf_range(-1, 1)); return
	func _camera(d: float) -> void:
		var s: float = me.s; cam_x = lerpf(cam_x, me.x * .78, minf(1.0, d * 6.0)); var p := on_(s - 7.2) + side(s - 7.2) * cam_x + Vector3(0, 2.75, 0); var to := on_(s + 9.0) + side(s + 9.0) * cam_x * .9 + Vector3(0, .9, 0); cam.look_at_from_position(p, to, Vector3.UP.rotated(way(s), -steer * .035)); cam.fov = lerpf(cam.fov, 62.0 + me.v / TOP * 9.0 + (9.0 if boost > 0.0 else 0.0), minf(1.0, d * 4.0))
	func tap(p: Vector2, i: int) -> void: pads[i] = -1.0 if p.x < size.x * .5 else 1.0
	func drag(p: Vector2, _r: Vector2, i: int) -> void: if pads.has(i): pads[i] = -1.0 if p.x < size.x * .5 else 1.0
	func lift(_p: Vector2, i: int) -> void: pads.erase(i)
	func draw_(_c: Control) -> void:
		if not on: return
		var m := UI.margin(); tx(["1ST", "2ND", "3RD", "4TH"][place_ - 1], Vector2(m, 84), 84, GOLD if place_ == 1 else CREAM); tx("LAP %d / %d" % [clampi(int(me.s / L) + 1, 1, LAPS), LAPS], Vector2(m + 4, 122), 28, CREAM); tx("%d" % int(me.v * 2.6), Vector2(size.x - m - 150, size.y - 40), 76, CREAM); tx("MPH", Vector2(size.x - m - 46, size.y - 42), 24, UI.TEAL)
		for i in 4: var c: Dictionary = cars[i]; var z := Vector2(size.x * .3 + size.x * .4 * clampf(c.s / (L * LAPS), 0, 1), 30); hud.draw_circle(z, 9 if i else 12, GOLD if i == 0 else Color("ff8ad0"), true, -1, true)
		hud.draw_line(Vector2(size.x * .3, 46), Vector2(size.x * .7, 46), Color(CREAM, .5), 3.0, true)
		var near := cars.filter(func(c): return c.s > me.s and c.s < me.s + 60.0); near.sort_custom(func(a, b_): return a.s < b_.s)
		for c in near.slice(0, 1): # the name of the one to beat
			var ds: float = c.s - me.s; tx(c.name, at(on_(c.s) + side(c.s) * c.x + Vector3(0, 2.4, 0)), int(clampf(420.0 / (ds + 8.0), 16, 34)), CREAM, true)
	func demo(_i: int) -> void:
		var kv := bend(me.s + 12.0); var w_: float = clampf((-kv * 60.0 - me.x) * .5 - bend(me.s) * me.v * me.v * .0165, -1.0, 1.0); pads = {} if absf(w_) < .16 else {0: signf(w_)}
