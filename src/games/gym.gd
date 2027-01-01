class_name Gym
extends Booth
## Working out, properly: the heavy bag, the barbell and the treadmill, with him doing it. How it goes decides how much good it does.
const ABOUT := {bag = ["THE HEAVY BAG", "Tap each ring as it closes. Swipe when it says SLIP"], bar = ["OVERHEAD PRESS", "A thumb on each side pushes that end up. Keep it level, lock it out, bring it down"], run = ["THE TREADMILL", "Left, right, left, right. Keep up with the belt"]}
## combos: J jab, C cross, H hook, S slip the bag coming back
const CALLS := [["ONE, TWO", "JC"], ["ONE, ONE, TWO", "JJC"], ["ONE, TWO, HOOK", "JCH"], ["DOUBLE HOOK", "JCHH"], ["AND SLIP", "JCSC"], ["THE LONG ONE", "JCHCHS"], ["BODY AND HEAD", "HCHC"], ["FAST HANDS", "JCJCJC"], ["SLIP, SLIP, HOOK", "SSH"], ["EMPTY THE TANK", "JCHSJCH"]]
const COACH := ["Hands up!", "Breathe out when you hit it!", "It's a bag. It can't hit you back. Usually.", "Lovely. Again.", "From the hips!", "My nan hits harder. She's in the next class.", "Don't push it, snap it!"]
var me: Human; var set_ := Node3D.new(); var sc := 0.0; var T := 0.0; var after := ""; var good := 0; var of := 0; var talk_ := ""; var talk_t := -9.0
# the bag
var bag: Node3D; var ang := Vector2.ZERO; var av := Vector2.ZERO; var notes := []; var combo := 0; var top_ := 0; var busy_ := 0.0; var line := 0; var wait_ := 0.0; var blow := []; var nm := ""
# the bar
var bar: Node3D; var kg := 40.0; var hh := [0.0, 0.0]; var sidek := [1.0, 1.0]; var gas := 100.0; var reps := 0; var way_up := true; var tilt_t := 0.0; var on_side := {}
# the belt
var belt := 0.0; var v := 0.0; var px := 0.0; var foot := 1; var km := 0.0; var lines := []; var fell := false; var flash := [0.0, 0.0]

static func session(k: String, world: World) -> float: ## 0 to 1, how good a workout that was. Below zero: walked away before starting
	if not UI.auto.is_empty(): var a = UI.auto.pop_front(); await UI.get_tree().process_frame; return a if a is float else .8
	var b := Gym.new(); b.kind = k; b.w = world; b.free = true
	if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; var im := UI.get_viewport().get_texture().get_image(); if im and im.get_width() > 8: Store.last = Store.soft(im)
	UI._open(b); b.setup(); await b.left; b.gone = true; UI._close(b); return b.sc if b.after != "" else -1.0
func info() -> Array: return [ABOUT[kind][0], 0.0, 0, ABOUT[kind][1]]
func _title() -> void: pass
func has_go() -> bool: return false
func strength() -> float: return 42.0 + G.lvl("strength") * 1.1
func view() -> void:
	match kind:
		"bag": cam.fov = 40.0; cam.look_at_from_position(Vector3(2.75, 1.50, 1.75), Vector3(-.10, 1.16, .16))
		"bar": cam.fov = 40.0; cam.look_at_from_position(Vector3(-.95, 1.35, -3.5), Vector3(0, 1.22, 0))
		"run": cam.fov = 40.0; cam.look_at_from_position(Vector3(2.9, 1.35, -1.75), Vector3(0, 1.02, .05))
func piece(m: String, p: Vector3, yaw := 0.0, k := 1.0) -> Node3D: var n := Turn.build("r:" + m); vp.add_child(n); n.position = p; n.rotation.y = deg_to_rad(yaw); n.scale = Vector3.ONE * k; return n
func build() -> void:
	vp.transparent_bg = false; var e := cam.environment; e.background_mode = Environment.BG_COLOR; e.background_color = Color("22304a"); e.ambient_light_color = Color("c6d2ea"); e.ambient_light_energy = .85; sun.rotation_degrees = Vector3(-48, 38 if kind != "bar" else 158, 0); sun.light_color = Color("fff0d8"); sun.light_energy = 1.15; _room(); _ink()
	var l: Dictionary = G.s.look.duplicate(true); var f: Dictionary = l.get("fit", {}); for p in Outfit.PARTS: f.erase(p)
	f.merge(Outfit.parts("gym"), true); l.fit = f; me = Human.make(l); me.close_ok = false; vp.add_child(me); me.play("idle"); me.studio(Vector3(.5, .7, .4) if kind != "bar" else Vector3(-.5, .7, -.52))
	match kind:
		"bag":
			bag = Node3D.new(); vp.add_child(bag); bag.position = Vector3(0, 3.4, 0); var n := Turn.build("r:bagp"); bag.add_child(n); n.position.y = -3.4; me.position = Vector3(0, 0, .74); me.play("guard")
		"bar":
			bar = Node3D.new(); vp.add_child(bar); kg = float(G.s.flags.get("press", 0.0)); if kg <= 0.0: kg = snappedf(strength() * .7, 2.5)
			_plates(); _press()
		"run":
			piece("tread", Vector3.ZERO); var m := MK.new(); m.box(Vector3.ZERO, Vector3(.50, .004, .035), Color("5d6c80")); for i in 6: var q := put(m, Vector3.ZERO, .0); lines.append(q)
			me.position = Vector3(0, .17, .1)
	_shade()
func _shade() -> void: var q := Dogs._blob(); (q.mesh as PlaneMesh).size = Vector2(.95, .95); vp.add_child(q); q.position = Vector3(me.position.x, me.position.y + .012, me.position.z); set_ = q
func _room() -> void:
	var m := MK.new(); var W := 4.6; var B := -3.2; var F := 4.4; var back := kind == "bar" # looking the other way for the bar
	if back: B = -5.0; F = 3.2
	for i in 10: for j in 9: var x := -W + 9.2 * i / 10.0; var z := B + (F - B) * j / 9.0; var c := Color("52647e") if (i + j) % 2 else Color("5a6d88"); m.box(Vector3(x + .46, -.03, z + (F - B) / 18.0), Vector3(.918, .06, (F - B) / 9.0 - .002), c)
	var wz := F if back else B; var s := -1.0 if back else 1.0 # the wall behind him
	m.box(Vector3(0, 1.7, wz - .1 * s), Vector3(9.4, 3.4, .2), Color("6d86a8")); m.box(Vector3(0, .55, wz + .012 * s), Vector3(9.4, 1.1, .02), Color("2b4468")); m.box(Vector3(0, 1.13, wz + .02 * s), Vector3(9.4, .06, .04), Color("5fd0d8")); m.box(Vector3(0, .06, wz + .03 * s), Vector3(9.4, .12, .05), Color("1b2c48"))
	for k in 9: m.box(Vector3(-W + .5 + k * 1.08, 2.28, wz + .003 * s), Vector3(.012, 2.2, .01), Color("5f789a"))
	for x in [-W, W]: m.box(Vector3(x, 1.7, (B + F) * .5), Vector3(.2, 3.4, F - B), Color("5f789c")); m.box(Vector3(x - signf(x) * .11, .55, (B + F) * .5), Vector3(.02, 1.1, F - B), Color("2b4468"))
	for k in 2: # tall windows with the evening in them
		var x := -2.6 + k * 5.2; m.box(Vector3(x, 2.25, wz + .02 * s), Vector3(1.7, 1.3, .06), Color("e6edf4"))
	put(m, Vector3.ZERO, .003)
	for k in 2: var x := -2.6 + k * 5.2; for a in 2: glow(Vector3(.74, 1.12, .02), Vector3(x - .40 + a * .80, 2.25, wz + .06 * s), Color("bfe3f0").lerp(Color("f6d9b8"), .35 * a))
	if kind == "run":
		for k in 3: words(["PAIN IS JUST", "CRISPS LEAVING", "THE BODY"][k], Vector3(-W + .12, 2.62 - k * .36, .15), .36, Color("5fd0d8") if k == 1 else CREAM, Vector3(0, PI * .5, 0))
	if back: piece("weights", Vector3(-2.7, 0, 2.2), 180); piece("lockers", Vector3(2.7, 0, 2.95), 180); piece("bagp", Vector3(3.3, 0, .6))
	else: piece("weights", Vector3(-2.9, 0, -2.2)); piece("mats_y", Vector3(3.4, 0, -2.6)); piece("bike_x", Vector3(2.6, 0, -1.9), 30) if kind == "bag" else piece("bagp", Vector3(-1.8, 0, -1.6))
func _plates() -> void:
	for c in bar.get_children(): c.queue_free()
	var m := MK.new(); m.cyl(Vector3(-.98, 0, 0), Vector3(.98, 0, 0), .014, .014, 10, Color("d6dee6")); var left_ := (kg - 20.0) * .5; var x := .62
	for s in [-1.0, 1.0]: m.cyl(Vector3(.58 * s, 0, 0), Vector3(.605 * s, 0, 0), .03, .03, 10, Color("9aa6b4"))
	while left_ > 1.2:
		var p := 0; for i in 5: if left_ >= [20.0, 15.0, 10.0, 5.0, 2.5][i]: p = i; break
		var kgp: float = [20.0, 15.0, 10.0, 5.0, 2.5][p]; if kgp > left_: break
		var r: float = [.225, .20, .165, .125, .095][p]; var wd: float = [.045, .038, .032, .026, .02][p]; var c: Color = [Color("2f6fc4"), Color("f2c23c"), Color("3fa06a"), Color("f2f1ea"), Color("d63a3f")][p]
		for s in [-1.0, 1.0]: m.cyl(Vector3(x * s, 0, 0), Vector3((x + wd) * s, 0, 0), r, r, 22, c); m.cyl(Vector3((x + wd) * s, 0, 0), Vector3((x + wd + .003) * s, 0, 0), r * .42, r * .42, 14, c.darkened(.25))
		x += wd + .006; left_ -= kgp
	put(m, Vector3.ZERO, .004, bar)
func buttons() -> void:
	for k in btns: btns[k].queue_free()
	btns.clear(); if after != "": b("go", "DONE", 0, func(): left.emit(), UI.CORAL, 230.0); return
	if not on:
		b("go", "START", 0, _go, UI.CORAL, 230.0)
		if kind == "bar": b("up", "+", 1, _load.bind(2.5), UI.PAPER, 84.0); b("dn", "-", 1, _load.bind(-2.5), UI.PAPER, 84.0); btns.up.position = Vector2(size.x - UI.margin() - 230 - 20 - 84, size.y - 104); btns.dn.position = btns.up.position - Vector2(84 + 170, 0)
func _load(d: float) -> void: kg = clampf(kg + d, 20.0, 180.0); G.s.flags.press = kg; Au.play("clank" if d > 0.0 else "clunk", 1.1, -8); _plates()
func start() -> void:
	T = 0.0; sc = 0.0; good = 0; of = 0; msg = ""; me.emote(.5)
	match kind:
		"bag": line = 0; wait_ = .9; notes = []; combo = 0
		"bar": gas = 100.0; reps = 0; hh = [0.0, 0.0]; way_up = true; _press(); _uneven()
		"run": v = 2.4; px = 0.0; km = 0.0; fell = false
func say(s: String) -> void: talk_ = s; talk_t = t
func finish(s: float, words_: String) -> void:
	if not on: return
	on = false; sc = clampf(s, 0.0, 1.0); after = words_; banner = []; talk_ = ""; Au.play("level" if sc > .75 else ("good" if sc > .4 else "back")); me.emote(.9 if sc > .6 else -.2); me.play("cheer" if sc > .75 else "idle"); buttons()
func tick(d: float) -> void:
	match kind:
		"bag": _bag(d)
		"bar": _bar(d)
		"run": _run(d)
	set_.position.x = me.position.x; set_.position.z = me.position.z

# ------------------------------------------------------------ the bag
const EARLY := 1.05
func spot_(k: String) -> Vector3: ## where on the leather that one lands
	var l: Vector3 = {J = Vector3(.08, 1.56, .16), C = Vector3(.10, 1.36, .15), H = Vector3(.18, 1.10, .04), S = Vector3(.10, 1.86, .1)}[k]; return bag.global_transform * (l - Vector3(0, 3.4, 0))
func _call_out() -> void:
	var lvl_ := G.lvl("brawling"); var i := mini(line, CALLS.size() - 1); if line >= 3: i = clampi(line + R.randi_range(-2, 1), 2, CALLS.size() - 1)
	nm = CALLS[i][0]; var gap := lerpf(.66, .44, clampf(line / 9.0 + lvl_ * .004, 0.0, 1.0)); var at_ := T + EARLY + .15; for c in CALLS[i][1]: notes.append({k = c, t = at_, hit = 0}); of += 1; at_ += gap * (1.25 if c == "S" else 1.0)
	line += 1
func _bag(d: float) -> void:
	av += (-ang * 9.0 - av * 1.15) * d; ang += av * d; bag.rotation = Vector3(ang.y, 0, ang.x); busy_ -= d
	for q in blow: q[0] -= d
	for q in blow: if q[0] <= 0.0: av += q[1]; Au.play("hit", q[2], q[3]); Au.play("thud", 1.0, -10); shake_ = .02
	blow = blow.filter(func(q): return q[0] > 0.0)
	if shake_ > 0.0: shake_ = maxf(0.0, shake_ - d * .12); cam.h_offset = sin(t * 80.0) * shake_ * .5
	if on: T += d
	if on and notes.is_empty() and T > wait_:
		if line >= 10: finish(float(good) / maxf(1.0, of * 2.0), "BEST COMBO %d" % top_); return
		_call_out()
	for n in notes:
		if n.hit == 0 and T > n.t + .17:
			n.hit = -1; combo = 0; pop("MISSED" if n.k != "S" else "OOF", at(spot_(n.k)), Color("ff6a5e"), 34)
			if n.k == "S": me.play("hit", 1.3, true); busy_ = .45; Au.play("fall", 1.3, -6); av.y -= .3
	if on and not notes.is_empty() and notes[-1].hit != 0 and T > notes[-1].t + .2:
		notes = []; wait_ = T + .5; if line % 3 == 0: say(COACH[R.randi() % COACH.size()])
	if busy_ <= 0.0 and me.cur != "guard" and (on or after == ""): me.play("guard")
	me.position.z = .74 + clampf(ang.y, -.05, .1) * .6
var shake_ := 0.0
func _strike(k: String, p: Vector2) -> void:
	var n = null
	for q in notes: if q.hit == 0: n = q; break
	if n == null or absf(T - n.t) > .34: return
	if n.k != k and not (k == "tap" and n.k != "S"): return
	var off := absf(T - n.t); var pt := 2 if off < .085 else (1 if off < .17 else 0)
	if k == "tap" and p.distance_to(at(spot_(n.k))) > 150.0: pt = mini(pt, 1)
	if pt == 0: n.hit = -1; combo = 0; pop("EARLY" if T < n.t else "LATE", at(spot_(n.k)), Color("ff6a5e"), 34); return
	n.hit = pt; good += pt; combo += 1; top_ = maxi(top_, combo); pop(["", "GOOD", "SWEET"][pt], at(spot_(n.k)) + Vector2(0, -34), GOLD if pt == 2 else CREAM, 30 + pt * 8); busy_ = .30
	match n.k:
		"J": me.play("jab", 1.5, true); blow.append([.10, Vector2(.12, -.42 * pt * .6), 1.25, -4.0])
		"C": me.play("cross", 1.5, true); blow.append([.13, Vector2(-.18, -.72 * pt * .6), 1.0, -1.0])
		"H": me.play("hook", 1.5, true); blow.append([.14, Vector2(-.95 * pt * .6, -.1), .85, 0.0])
		"S": me.play("dodge", 1.4, true); av.y += .9; Au.play("whoosh", 1.2, -6); busy_ = .36

# ------------------------------------------------------------ the bar
func _press() -> void: me.cur = "lift"; me.ap.play("lift", 0.0); me.ap.speed_scale = 0.0
func _uneven() -> void: var a := R.randf_range(.0, .24 + reps * .012); sidek = [1.0, 1.0 - a] if R.randf() < .5 else [1.0 - a, 1.0]
func _side(p: Vector2) -> int: return 0 if p.x < size.x * .5 else 1
func pushing(i: int) -> bool: return on_side.values().any(func(q): return q == i or q == 2) or Input.is_physical_key_pressed([KEY_A, KEY_D][i]) or Input.is_joy_button_pressed(0, [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER][i])
func _bar(d: float) -> void:
	if on:
		T += d; var r := kg / strength(); var power := clampf(1.55 - r * .78, .22, 1.35) * (.55 + .45 * gas / 100.0)
		for i in 2:
			if pushing(i) and gas > 0.0: hh[i] = minf(1.0, hh[i] + power * float(sidek[i]) * (1.0 - .42 * sin(hh[i] * PI)) * d); gas -= d * (2.5 + 4.0 * r) * .5
			else: hh[i] = maxf(0.0, hh[i] - d * (.55 + .35 * r))
		gas = maxf(0.0, gas - d * 1.1); hh[0] = clampf(hh[0], hh[1] - .5, hh[1] + .5)
		var mid: float = (hh[0] + hh[1]) * .5; var tilt: float = hh[0] - hh[1]
		if way_up and mid > .93 and absf(tilt) < .16:
			way_up = false; reps += 1; Au.play("ding", 1.0 + reps * .03, -4); pop("%d" % reps, Vector2(size.x * .70, size.y * .40), GOLD, 120)
			if reps in [4, 8]: say(["Halfway. The easy half.", "EIGHT! That's a proper set!"][int(reps == 8)])
		elif not way_up and mid < .10: way_up = true; _uneven(); Au.play("clunk", 1.2, -12)
		tilt_t = tilt_t + d if absf(tilt) > .30 else maxf(0.0, tilt_t - d * 2.0)
		if tilt_t > .9: finish(_barscore(), "IT WENT. %d REP%s" % [reps, "" if reps == 1 else "S"]); Au.play("clang", .7, 0); hh = [0.0, 0.0]
		elif gas <= 0.0 and mid < .06 or reps >= 12: finish(_barscore(), "%d REP%s AT %s KG" % [reps, "" if reps == 1 else "S", _kg()])
	elif after != "": for i in 2: hh[i] = move_toward(hh[i], 0.0, d)
	var m: float = (hh[0] + hh[1]) * .5; if me.cur == "lift": me.ap.speed_scale = 0.0; me.ap.seek(me.ap.current_animation_length * lerpf(.10, .42, m), true)
	me.rotation.z = lerp_angle(me.rotation.z, -(hh[0] - hh[1]) * .10, 1.0 - exp(-d * 9.0)); me.position.x = sin(t * 11.0) * .004 * (100.0 - gas) / 40.0 * m
	_grip()
func _kg() -> String: return "%d" % int(kg) if absf(kg - roundf(kg)) < .1 else "%.1f" % kg
func _barscore() -> float: return clampf(reps / 8.0, 0.0, 1.0) * clampf(.45 + .55 * kg / strength(), .3, 1.25)
func _grip() -> void: ## the bar sits in whatever his hands are doing
	if bar == null: return
	var a := (me.skel.global_transform * me.skel.get_bone_global_pose(me.skel.find_bone("ha_r"))).origin; var c := (me.skel.global_transform * me.skel.get_bone_global_pose(me.skel.find_bone("ha_l"))).origin
	if after != "" and me.cur != "lift": bar.position = Vector3(0, .225, -.55); bar.rotation = Vector3.ZERO; return
	var x := a - c; bar.position = (a + c) * .5 + Vector3(0, .055, -.02); bar.rotation = Vector3(0, atan2(-x.z, x.x), atan2(x.y, Vector2(x.x, x.z).length()) - (hh[0] - hh[1]) * .22)

# ------------------------------------------------------------ the belt
const SECS := 36.0
func speed_at(s: float) -> float: return lerpf(2.5, 5.0 + G.lvl("fitness") * .012, smoothstep(0.0, SECS * .8, s)) + (.7 if fmod(s, 12.0) > 8.5 else 0.0)
func _stamp(i: int) -> void:
	if not on or fell: return
	flash[i] = 1.0
	if i == foot: foot = 1 - i; v += .62; Au.play("stepin", 1.0 + randf() * .15, -8); good += 1
	else: v = maxf(0.0, v - .22); Au.play("stepsoft", .8, -2)
	of += 1
func _run(d: float) -> void:
	var b_ := 0.0; for i in 2: flash[i] = maxf(0.0, flash[i] - d * 5.0)
	if on:
		T += d; b_ = speed_at(T); v = maxf(0.0, v - v * .56 * d); v = minf(v, b_ + 1.4); px = clampf(px + (v - b_) * .30 * d, -1.0, .42); km += b_ * d
		if int(T / 12.0) != int((T - d) / 12.0): say(["Faster. It isn't asking.", "Nearly. Two more minutes. That was a lie.", "Last one. Empty the tank!"][clampi(int(T / 12.0) - 1, 0, 2)])
		if px <= -.95: fell = true; me.play("knock", 1.2, true); Au.play("fall"); Au.play("clank", .8, -4); finish(.12 + .55 * T / SECS, "IT THREW YOU OFF AT %dM" % int(km)); me.play("trip", 1.0, true); return
		if T >= SECS: finish(.72 + .28 * smoothstep(-.6, .1, px), "%d METRES" % int(km)); return
		me.go(b_)
	elif after != "" and fell: me.position = me.position.lerp(Vector3(.0, 0, 1.75), 1.0 - exp(-d * 4.0)); return
	elif after == "": me.play("idle")
	belt = fmod(belt + b_ * d, 1.6); for i in lines.size(): lines[i].position = Vector3(0, .182, -.72 + fmod(belt + i * 1.6 / 6.0, 1.6)); lines[i].visible = lines[i].position.z < .84
	me.position = Vector3(0, .17, .02 - px * .72)

# ------------------------------------------------------------ fingers and words
func tap(p: Vector2, i: int) -> void:
	match kind:
		"bag": if on: _strike("tap", p)
		"bar": on_side[i] = 2 if i == -1 else _side(p)
		"run": _stamp(_side(p))
func lift(_p: Vector2, i: int) -> void: on_side.erase(i); far_.erase(i)
var far_ := {}
func drag(p: Vector2, r: Vector2, i: int) -> void:
	if kind == "bar" and i != -1: on_side[i] = _side(p)
	elif kind == "bag" and on: far_[i] = far_.get(i, Vector2.ZERO) + r; if (far_[i] as Vector2).length() > 60.0: far_[i] = Vector2.ZERO; _strike("S", p)
func _unhandled_key_input(e: InputEvent) -> void:
	if not e.pressed or e.is_echo(): return
	if kind == "run" and e.keycode in [KEY_A, KEY_LEFT]: _stamp(0)
	elif kind == "run" and e.keycode in [KEY_D, KEY_RIGHT]: _stamp(1)
func _input(e: InputEvent) -> void: # a pad in the hands
	if not e is InputEventJoypadButton or not e.pressed or not on: return
	if kind == "run" and e.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]: _stamp(int(e.button_index == JOY_BUTTON_RIGHT_SHOULDER))
	elif kind == "bag" and e.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_X]: _strike("tap", at(spot_("J")))
	elif kind == "bag" and e.button_index == JOY_BUTTON_B: _strike("S", Vector2.ZERO)
	else: return
	accept_event()
func _hud() -> void:
	var m := UI.margin()
	if not on or T < 1.2: tx(info()[0], Vector2(m, 62), 48); if after == "": hud.draw_string_outline(UI.F_BOLD, Vector2(m, 98), info()[3], HORIZONTAL_ALIGNMENT_LEFT, size.x * .7, 22, 8, DK); hud.draw_string(UI.F_BOLD, Vector2(m, 98), info()[3], HORIZONTAL_ALIGNMENT_LEFT, size.x * .7, 22, GOLD)
	match kind:
		"bag": _draw_bag()
		"bar": _draw_bar()
		"run": _draw_run()
	if t - talk_t < 2.6 and talk_ != "": var l := UI.F_BOLD.get_string_size(talk_, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x; UI.bar(hud, Rect2(Vector2(m, size.y - 86), Vector2(l + 48, 52)), Color(0, 0, 0, .86), 1, GOLD, .2); hud.draw_string(UI.F_BOLD, Vector2(m + 22, size.y - 52), talk_, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, CREAM)
	if after != "": tx("%d%%" % int(sc * 100.0), Vector2(size.x * .24, size.y * .44), 120, GOLD if sc > .5 else Color("ff6a5e"), true, 16); tx(after, Vector2(size.x * .24, size.y * .54), fit_(after, size.x * .42, 34), CREAM, true); tx(["THE WARM-UP WAS NICE", "SOMETHING HURTS. GOOD SIGN", "SOLID", "BRILLIANT"][clampi(int(sc * 4.0), 0, 3)], Vector2(size.x * .24, size.y * .62), 24, Color("5fd0d8"), true)
	for p in pops: var k: float = p[2]; tx(p[0], p[1] - Vector2(0, k * 60), int(p[4] * (1.0 + .35 * sin(minf(k * 6.0, 1.0) * PI))), Color(p[3], 1.0 - smoothstep(.5, 1.0, k)), true)
func fit_(s: String, wd: float, z: int) -> int:
	while z > 14 and UI.F_TITLE.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x > wd: z -= 1
	return z
func _draw_bag() -> void:
	if not on: return
	tx(nm, Vector2(size.x * .24, size.y * .40), 44, CREAM, true); if combo > 1: tx("x%d" % combo, Vector2(size.x * .24, size.y * .54), 84, GOLD, true, 14)
	var first := true
	for n in notes:
		if n.hit != 0: continue
		var lead: float = n.t - T; if lead > EARLY: continue
		var c := at(spot_(n.k)); var k := clampf(1.0 - lead / EARLY, 0.0, 1.0); var a := k if not first else 1.0; var col: Color = {J = Color("5fd0d8"), C = Color("ffd23c"), H = Color("ff8a5a"), S = Color("ff6a9a")}[n.k]
		if n.k == "S": tx("SLIP", c, 40 + int(14 * k), Color(col, a), true, 14); hud.draw_arc(c - Vector2(0, 14), 46.0 + 80.0 * maxf(0.0, lead / EARLY), 0, TAU, 40, Color(col, a), 7.0 if first else 4.0, true)
		else:
			hud.draw_circle(c, 34.0, Color(DK, .55 * a)); hud.draw_arc(c, 34.0, 0, TAU, 40, Color(col, a), 5.0, true); hud.draw_arc(c, 34.0 + 86.0 * maxf(0.0, lead / EARLY), 0, TAU, 48, Color(CREAM if first else col, a), 6.0 if first else 3.0, true); tx({J = "1", C = "2", H = "3"}[n.k], c + Vector2(0, 14), 40, Color(CREAM, a), true, 6)
		first = false
func _draw_bar() -> void:
	if not on and after == "": tx("%s KG" % _kg(), btns.dn.position + Vector2(84 + 85, 58) if btns.has("dn") else Vector2.ZERO, 42, CREAM, true); var r := kg / strength(); tx(["LIGHT", "ABOUT RIGHT", "HEAVY", "YOU'RE NOT SERIOUS"][clampi(int((r - .55) / .25), 0, 3)], (btns.dn.position + Vector2(84 + 85, -14)) if btns.has("dn") else Vector2.ZERO, 22, GOLD, true); return
	if not on: return
	for i in 2: # a gauge up each edge
		var x := size.x * (.09 if i == 0 else .91); var y0 := size.y * .26; var h := size.y * .52; hud.draw_rect(Rect2(x - 15, y0 - 4, 30, h + 8), Color(0, 0, 0, .7)); hud.draw_rect(Rect2(x - 11, y0, 22, h * .10), Color(GOLD, .55) if way_up else Color(CREAM, .12)); hud.draw_rect(Rect2(x - 11, y0 + h * .90, 22, h * .10), Color(GOLD, .55) if not way_up else Color(CREAM, .12)); hud.draw_rect(Rect2(x - 11, y0 + h * (1.0 - hh[i]), 22, h * hh[i]), Color("5fd0d8") if pushing(i) else Color("3a7f94"))
	var tl: float = hh[0] - hh[1]; var c := Vector2(size.x * .5, 104); var v2 := Vector2.from_angle(tl * .9) * 120.0; hud.draw_line(c - v2, c + v2, Color("ff6a5e") if absf(tl) > .30 else CREAM, 7.0, true); hud.draw_circle(c, 6, GOLD)
	tx("PUSH" if way_up else "LET IT DOWN", Vector2(size.x * .5, 60), 40, GOLD if way_up else CREAM, true); hud.draw_rect(Rect2(size.x * .3, size.y - 44, size.x * .4, 14), Color(0, 0, 0, .7)); hud.draw_rect(Rect2(size.x * .3 + 2, size.y - 42, (size.x * .4 - 4) * gas / 100.0, 10), Color("5fd0d8") if gas > 30.0 else Color("ff6a5e"))
func _draw_run() -> void:
	if not on: return
	tx("%dM" % int(km), Vector2(size.x * .5, 72), 56, CREAM, true, 14); tx("%.1f KM/H" % (speed_at(T) * 3.6), Vector2(size.x * .5, 104), 24, GOLD, true)
	for i in 2:
		var c := Vector2(size.x * (.12 if i == 0 else .88), size.y * .70); var now: bool = i == foot; var z: float = 62.0 + (8.0 * sin(t * 12.0) if now else 0.0) - flash[i] * 8.0; hud.draw_circle(c, z, Color("1d6f8c") if now else Color(0, 0, 0, .6)); hud.draw_arc(c, z, 0, TAU, 40, GOLD if now else Color(CREAM, .4), 6.0, true); tx(["LEFT", "RIGHT"][i], c + Vector2(0, 11), 30, CREAM if now else Color(CREAM, .5), true, 6)
	var a := size.x * .3; var l := size.x * .4; var y := size.y - 40.0; hud.draw_rect(Rect2(a, y, l, 12), Color(0, 0, 0, .7)); hud.draw_rect(Rect2(a, y, l * .2, 12), Color("ff6a5e", .7)); hud.draw_circle(Vector2(a + l * (px + .95) / 1.37, y + 6), 13, GOLD if px > -.55 else Color("ff6a5e")) # how much belt is left behind him
