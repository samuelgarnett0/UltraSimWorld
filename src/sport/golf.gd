class_name Golf
extends Vg
## Golf at Wyke Down. Aim, one thumb for how hard, the same thumb for how straight. Wind, slopes, sand, trees and a hole four inches across.
## opt: holes [which], mode "match" | "round" | "pin" (nearest the flag), us, foe (clubs), skill, ours, mates [{n, tag, sk}], auto, bodies
const TEAMS := ["Wyke Down", "Came Copse", "Lulworth Edge", "Isle of Portland", "Bridport Cliffs", "Purbeck Heath", "Yeovil Meadows", "Lyme Undercliff"]
const HUE := ["2f7a5a", "7a5a3a", "3f6f9a", "6a7280", "b8683a", "8a5a8f", "5f8a3a", "9a4a4a"]
const CL := [["Driver", 150.0, 14.0, "drive"], ["Three wood", 128.0, 17.0, "drive"], ["Five iron", 107.0, 22.0, "iron"], ["Seven iron", 87.0, 28.0, "iron"], ["Nine iron", 67.0, 36.0, "iron"], ["Pitching wedge", 48.0, 46.0, "wedge"], ["Sand wedge", 26.0, 54.0, "wedge"], ["Putter", 0.0, 0.0, "putt"]]
const GR := 9.8; const DEC := {green = .95, fringe = 1.7, fairway = 3.4, tee = 3.4, rough = 7.5, sand = 26.0}
var holes := []; var hi := 0; var n := 0; var H := {}; var pin := Vector3.ZERO; var ph := ""; var pt := 0.0; var bp := Vector3.ZERO; var bv := Vector3.ZERO; var side := 0.0; var from := Vector3.ZERO; var wind := Vector3.ZERO; var yaw := 0.0; var club := 0; var pw := 0.0; var need := 0.0; var err := 0.0; var str_ := 0; var card := []; var his := []; var up_ := 0
var me: Human; var foe: Human; var foe_nm := ""; var stick_: Node3D; var fstick: Node3D; var ball: MeshInstance3D; var fball: MeshInstance3D; var pole: Node3D; var held_ := ""; var lie := "tee"; var camp := Vector3.ZERO; var look_ := Vector3.ZERO; var trail := []; var made := -1; var res := {}; var end_t := 0.0; var bodies := true; var cue := ""; var cue_c := Color.WHITE; var cue_t := 0.0; var roll := false; var dry := Vector3.ZERO; var spin_ := .5; var fp := Vector3.ZERO; var fv := Vector3.ZERO; var best := 99.0; var shots := []; var knocked := 0.0; var range_ := 10.0; var rub := []; var drop_ := 0.0; var hit_t := 0.0; var bot := false; var drawn := 0.0
static func lv_() -> float: return clampf(G.lvl("golf") * .01, 0.0, 1.0)
static func yd(m: float) -> int: return int(round(m * 1.0936))
static func st() -> Dictionary: return G.s.get_or_add("golf", {hc = 28.0, best = 99, rounds = 0, pin = 99.0, medal = -9})
func _stage() -> void:
	super(); for c in vp.get_children(): if c is WorldEnvironment or c is DirectionalLight3D: vp.remove_child(c); c.queue_free()
	cam.environment = null; cam.far = 900.0; vp.own_world_3d = false; vp.world_3d = w.get_world_3d()
	if headless(): vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
func build() -> void:
	R.randomize(); PitchMoves.lend(); PitchMoves.lend(GolfMoves.LEN); float_look = true; bot = o.get("auto", false); bodies = not headless() or o.get("bodies", false); holes = o.get("holes", [0, 1, 2, 3, 4, 5]).duplicate(); var day := RandomNumberGenerator.new(); day.seed = int(G.s.day) * 77 + 5
	wind = Vector3(1, 0, 0).rotated(Vector3.UP, day.randf() * TAU) * day.randf_range(.5, 6.5) * (1.3 if float(G.s.get("rain", 0)) > 0.0 else 1.0)
	var mt: Array = o.get("mates", []); foe_nm = str(o.get("name", TcData.person(R, "m", 60.0, {}).nm)); ball = _ball(Color("ffffff")); fball = _ball(Color("ffd34d")); fball.visible = false
	for q in mt: # everybody else in the team is out there too, somewhere in the trees
		var z := R.randf(); var c := .43 + (float(q.get("sk", .5)) - float(o.get("skill", .5))) * .8; rub.append([str(q.n), 0 if z < c else (1 if z < c + .16 else 2)])
	if bodies:
		var l: Dictionary = G.s.look.duplicate(true); me = Human.make(l, 0); me.close_ok = false; vp.add_child(me)
		if o.get("mode", "") == "match": var fl := Pitch.look(R, {a = HUE[int(o.get("foe", 1)) % 8], b = "f4f1ea", c = "d8ccb0", s = "f4f1ea", pat = 0}, 0, false); fl.erase("num"); foe = Human.make(fl, 1); foe.close_ok = false; vp.add_child(foe); fstick = GolfMoves.club("drive"); vp.add_child(fstick)
	pole = Node3D.new(); vp.add_child(pole); var m := MK.new(); m.cyl(Vector3(0, -.05, 0), Vector3(0, 2.15, 0), .016, .013, 8, Color("f6f3e6")); m.box(Vector3(.24, 1.94, 0), Vector3(.46, .34, .012), Color("d9482f")); m.cyl(Vector3(0, .004, 0), Vector3(0, .007, 0), .062, .062, 18, Color("16201a")); var mi := MeshInstance3D.new(); mi.mesh = m.commit(Mats.toon(0.0)); pole.add_child(mi)
	_tee_off()
func _ball(c: Color) -> MeshInstance3D: var b_ := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = .036; s.height = .072; b_.mesh = s; b_.material_override = Toys.flat(c); b_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON; vp.add_child(b_); return b_
func _tee_off() -> void:
	n = holes[hi]; H = Links.H[n]; pin = Links.pin(n, int(G.s.day)); pole.position = pin; bp = Links.tee(n) + Vector3(0, .036, 0); str_ = 0; lie = "tee"; fball.visible = false; trail = []; ph = "intro"; pt = 0.0; made = -1; _pick(); w.town.backs.now(bp, 70.0)
	if bodies: _stand(); if foe: foe.position = Links.tee(n) + _dir().cross(Vector3.UP) * 3.6 - _dir() * 2.2; foe.rotation.y = me.rotation.y; foe.play("g_lean")
	_cam(9.0)
func _dir() -> Vector3: return Vector3(-sin(yaw), 0, -cos(yaw))
func _flat(a: Vector3, b_: Vector3) -> float: return Vector2(a.x - b_.x, a.z - b_.z).length()
func _goal() -> Vector3: ## what he should be hitting at from here
	var d := _flat(bp, pin); if d < 150.0: return pin
	var W: Array = H.way; var a := 1 if H.get("ns", false) else 0; var r := minf(CL[0][1] * _mult(0) + 14.0, d - 45.0); var s: float = bp.z if a else bp.x; s += signf(W[-1][a] - W[0][a]) * r; var c := Links.mid(H, s); return Vector3(c if a else s, 0, s if a else c)
func _mult(k: int) -> float: ## how much of a clean hit he can expect from this
	var m := .90 + lv_() * .20
	match lie:
		"rough": m *= 1.0 - (.20 if CL[k][2] < 25 else .12) * Perk.w("go_rough", .5)
		"sand": m *= .95 if CL[k][2] > 40 else .50
	return m
func _pick() -> void: ## a sensible club, pointing somewhere sensible
	var g := _goal(); var d := _flat(bp, g); var v := g - bp; yaw = atan2(-v.x, -v.z)
	if lie == "green" or (lie == "fringe" and d < 9.0): club = 7
	else:
		club = 6; for k in range(6, -1, -1): if CL[k][1] * _mult(k) * (1.0 if k > 4 else 1.05) < d * .97 and not (k <= 2 and lie == "sand") and not (k == 1 and false): club = maxi(0, k - 1)
		if lie == "sand" and d < 60.0: club = 6
		if lie in ["rough", "sand"]: club = maxi(club, 2 if lie == "rough" else 4)
		elif lie != "tee": club = maxi(club, 1)
	_sum(d)
func _sum(d: float) -> void: ## how much of a swing gets it there
	if club == 7: range_ = clampf(d * 1.55 + 1.5, 3.0, 34.0); need = clampf((d + .32) * (1.0 if lie == "green" else 1.18) / range_, 0.0, 1.0)
	else: var r: float = 1.0 + [.13, .12, .09, .06, .035, .02, .06][club] * (1.0 if lie != "x" else 1.0); need = clampf(d / ((CL[club][1] * _mult(club) + (Perk.p("go_drive", 6.0) if club < 5 else 0.0)) * r), 0.0, 1.15)
func zone() -> float: return (.015 + lv_() * .024) * {rough = .75, sand = .7}.get(lie, 1.0) * (1.7 if club == 7 else 1.0)
func _stand() -> void:
	if me == null: return
	var k: String = CL[club][3]; if held_ != k: held_ = k; if stick_: stick_.queue_free()
	if stick_ == null or stick_.is_queued_for_deletion(): stick_ = GolfMoves.club(k); vp.add_child(stick_)
	var d := _dir(); var r := d.cross(Vector3.UP); me.position = bp - Vector3(0, .036, 0) + r * -float(GolfMoves.REACH[k]) - d * (.04 if k != "drive" else -.0); me.position.y = Links.up(me.position) - .01; me.rotation.y = yaw - PI * .5; me.play("g_putt" if club == 7 else "g_set")
# ------------------------------------------------------------ hitting it
func soft() -> bool: return club < 7 and CL[club][1] * pw < 34.0
func _go(a: float, e: float) -> void: ## power as a fraction, and how badly it was caught, -1 to 1
	pw = a; err = e; ph = "swing"; pt = 0.0; hit_t = 0.0; made = -1; var nm := "g_ptap" if club == 7 else ("g_chip" if soft() else "g_swing"); hit_t = GolfMoves.HIT[nm] * GolfMoves.LEN[nm]; if me: me.play(nm, 1.0, true)
func _strike() -> void:
	str_ += 1; from = bp; trail = [bp]; roll = false; ph = "fly"; pt = 0.0; dry = bp; knocked = 0.0; var d := _dir()
	if club == 7: bv = d.rotated(Vector3.UP, -err * .075 + R.randfn(0.0, .007) * (1.0 - lv_())) * sqrt(2.0 * DEC.green * range_ * pw * R.randf_range(.96 + lv_() * .03, 1.04 - lv_() * .03)); side = 0.0; roll = true; Au.play("tap", 1.0, -3.0); return
	var th := deg_to_rad(CL[club][2]); var c: float = (CL[club][1] * _mult(club) + (Perk.p("go_drive", 6.0) if club < 5 else 0.0)) * clampf(pw, .03, 1.1) * (1.0 - absf(err) * .10) * (1.0 + R.randfn(0.0, .030) * (1.0 - lv_() * .7)); var v := sqrt(c * GR / sin(2.0 * th)); d = d.rotated(Vector3.UP, -err * .06 + R.randfn(0.0, .016) * (1.0 - lv_() * .7)); bv = d * v * cos(th) + Vector3(0, v * sin(th), 0); side = err * 4.6 * clampf(c / 120.0, .15, 1.0); spin_ = clampf((CL[club][2] - 14.0) / 40.0, 0.0, 1.0)
	Au.play("drive" if club < 2 else "iron", 1.0 if club < 5 else 1.12, -1.0)
	if absf(err) < .01 and pw > .5: cue_("PERFECT", UI.ACID)
	elif absf(err) > .7: cue_("OH, THAT'S OFF TO THE " + ("RIGHT" if err > 0 else "LEFT"), UI.CORAL)
func _step(d: float) -> void: ## one small slice of the ball's life
	if not roll:
		var r := Vector3(bv.x, 0, bv.z).normalized().cross(Vector3.UP); bv += (Vector3.DOWN * GR + r * side + wind * .26 * Perk.w("go_wind", .75)) * d; var was := bp; bp += bv * d
		if _flat(bp, from) > 4.5: for q: Array in Links.TREES:
			var x: float = bp.x - q[0]; var z: float = bp.z - q[1]; var l := x * x + z * z; if l > 16.0: continue
			var y := bp.y - Links.up(bp); var s: float = q[2]; var in_ := l < .12 * s if y < s * 1.6 else l + pow(y - s * 2.4, 2.0) < pow(s * 1.15, 2.0)
			if in_ and knocked <= 0.0: knocked = .6; bv = Vector3(-bv.x * .12, minf(bv.y, 0.0) * .3, -bv.z * .12).rotated(Vector3.UP, R.randf_range(-1.2, 1.2)); side = 0.0; cue_("TREE", UI.CORAL); Au.play("wood", 1.3, -2.0)
		knocked -= d; var g := Links.up(bp) + .036; if bp.y > g: return
		bp.y = g; var on := Links.lie(bp, n); if on in ["water", "out"]: _lost(on, was); return
		dry = bp; var hard: float = {green = .32, fringe = .32, fairway = .36, tee = .36, rough = .20, sand = 0.0}[on]; var keep: float = {green = lerpf(.62, .24, spin_), fringe = .5, fairway = lerpf(.70, .40, spin_), tee = .6, rough = .40, sand = .05}[on]; side = 0.0
		if on == "sand": Au.play("thud", 1.5, -9.0)
		if on == "green" and _flat(bp, pin) < .12: _in(); return
		bv = Vector3(bv.x * keep, -bv.y * hard, bv.z * keep); if bv.y < 1.0: bv.y = 0.0; roll = true
		return
	var on := Links.lie(bp, n); if on in ["water", "out"]: _lost(on, bp - bv * d); return
	var v2 := Vector3(bv.x, 0, bv.z); var sp := v2.length(); var k: float = DEC[on]; var tilt := Vector3.ZERO; if on in ["green", "fringe"]: var tl := _tilt(); tilt = Vector3(tl[0], 0, tl[1])
	if sp < .05 or (sp < k * d and tilt.length() < k): bv = Vector3.ZERO; _rest(); return
	v2 -= v2 / sp * k * d; v2 += tilt * d; var a := bp; bp += v2 * d; bp.y = Links.up(bp) + .036; bv = v2; dry = bp
	var ab := Vector2(bp.x - a.x, bp.z - a.z); var ap := Vector2(pin.x - a.x, pin.z - a.z); var u := clampf(ap.dot(ab) / maxf(ab.length_squared(), 1e-9), 0.0, 1.0); var off := (ap - ab * u).length(); var hole := .072 + Perk.p("go_putt", .014) + lv_() * .030
	if off < hole:
		if sp < 2.1 - off / hole * .9: _in()
		elif knocked <= -90.0: pass
		else: knocked = -100.0; bv = v2.rotated(Vector3.UP, R.randf_range(-.7, .7)) * .62; cue_("LIPPED OUT", UI.CORAL)
func _tilt() -> Array: ## the green it's on, or nearly on
	for q: Dictionary in Links.H: if Links.has(bp, q.g, 2.2): return q.tilt
	return [0, 0]
func _lost(what: String, last: Vector3) -> void:
	str_ += 1; snd("dash", .6, 0.0); say("IN THE WATER" if what == "water" else "OUT OF BOUNDS", UI.CORAL, 1.6, "One shot added"); ph = "lost"; pt = 0.0; bv = Vector3.ZERO; bp.y = -4.0
	if what == "out": dry = from
	else:
		var back := (from - last); back.y = 0; dry = last; for i in 60: dry += back.normalized() * .5; if Links.lie(dry, n) != "water": break
		dry += back.normalized() * 1.2
	dry.y = Links.up(dry) + .036
func _rest() -> void:
	for q: Array in Links.TREES: # nobody has to play it out of the roots
		var v := Vector3(bp.x - q[0], 0, bp.z - q[1]); if v.length() < 2.6: bp = Vector3(q[0], 0, q[1]) + (v.normalized() if v.length() > .05 else Vector3.RIGHT) * 2.6; bp.y = Links.up(bp) + .036
	ph = "rest"; pt = 0.0; lie = Links.lie(bp, n); var d := _flat(bp, pin)
	if o.get("mode", "") == "pin": best = minf(best, d); shots.append(d); cue_("%s from the flag" % _far(d), UI.ACID if d < 6.0 else Color.WHITE); return
	if lie == "sand": cue_("IN THE SAND", UI.CORAL)
	elif lie == "green" and club != 7: cue_("ON THE GREEN, %s" % _far(d).to_upper(), UI.ACID)
	elif club == 7 and d < .8: cue_("JUST MISSED", Color.WHITE)
func _far(d: float) -> String: return "%d feet" % int(round(d * 3.28)) if d < 18.0 else "%d yards" % yd(d)
func _in() -> void:
	bp = Vector3(pin.x, pin.y + .03, pin.z); bv = Vector3.ZERO; ph = "holed"; pt = 0.0; drop_ = 1.0; Au.play("cup")
	if o.get("mode", "") == "pin": best = 0.0; shots.append(0.0); say("HOLE IN ONE", UI.ACID, 2.2); return
	_score(str_)
static func word(s: int, par: int) -> String:
	if s == 1: return "Hole in one"
	return {-3: "Albatross", -2: "Eagle", -1: "Birdie", 0: "Par", 1: "Bogey", 2: "Double bogey"}.get(s - par, "%d over" % (s - par))
func _score(s: int) -> void:
	var par: int = H.par; card.append(s); var h := -1
	if o.get("mode", "") == "match": h = _his(par); his.append(h); up_ += int(s < h) - int(s > h)
	var sub := "" if h < 0 else "%s: %d.  %s" % [foe_nm, h, state_()]; say(word(s, par).to_upper(), UI.ACID if s <= par else (Color.WHITE if s == par + 1 else UI.CORAL), 3.0, sub); if s <= par: Au.play("clap", 1.0, -5.0)
	if me: me.play("g_fist" if s <= par or (h > 0 and s < h) else "g_sag", 1.0, true)
func _his(par: int) -> int: var sk: float = clampf(o.get("skill", .5), 0, 1); return clampi(par + int(round(R.randfn(lerpf(1.25, -.70, sk), .80))), 1 if par == 3 and R.randf() < .02 else 2, par + 4)
func state_() -> String: return "All square" if up_ == 0 else ("You're %d up" % up_ if up_ > 0 else "You're %d down" % -up_)
func left_() -> int: return holes.size() - card.size()
func _next() -> void:
	if o.get("mode", "") == "match" and absi(up_) > left_(): hi = holes.size()
	else: hi += 1
	if hi >= holes.size(): _finish()
	else: _tee_off()
func _finish() -> void:
	ph = "end"; end_t = 0.0; modal = true; zi = 0; made = -1; var s := 0; var p := 0; for i in card.size(): s += card[i]; p += Links.H[holes[i]].par
	var over_ := float(s - p) / maxf(1.0, card.size()); res = {strokes = s, par = p, rate = clampf(7.3 - over_ * 1.55 + (.7 if up_ > 0 else (0.0 if up_ == 0 else -.4)), 2.0, 10.0)}
	if o.get("mode", "") == "match":
		var a := int(up_ > 0); var b_ := int(up_ < 0); for q in rub: a += int(q[1] == 0); b_ += int(q[1] == 2)
		res.win = a > b_ if not rub.is_empty() and not o.has("solo") else up_ > 0; res.draw = a == b_; res.score = [a, b_]; res.mvp = up_ > 0 and res.rate >= 7.8
	if bot and headless(): _after()
func line_() -> String: var d: int = res.strokes - res.par; return "%d strokes, %s" % [res.strokes, "level par" if d == 0 else ("%d over" % d if d > 0 else "%d under" % -d)]
func _after() -> void:
	if o.get("mode", "") == "pin": finish({game = "golf", best = best, shots = shots, secs = t}); return
	finish({game = "golf", win = res.get("win", false), draw = res.get("draw", false), score = res.get("score", [0, 0]), k = maxi(0, up_), d = 0, a = 0, rate = res.rate, mvp = res.get("mvp", false), strokes = res.strokes, par = res.par, card = card, up = up_, secs = t, line = line_() if o.get("mode", "") != "match" else "%s, %s" % [line_(), ("won your match" if up_ > 0 else ("halved your match" if up_ == 0 else "lost your match"))]})
func back() -> void:
	if ph == "end": _after()
	elif ph in ["pow", "acc"]:
		ph = "aim"; made = -1; if me: _stand()
	else: super.back()
func quit_() -> void: finish({quit = true, k = 0, d = 0, a = 0})
# ------------------------------------------------------------ the thumb
func lay() -> void:
	pads = {JOY_BUTTON_A: "s", JOY_BUTTON_LEFT_SHOULDER: "cu", JOY_BUTTON_RIGHT_SHOULDER: "cd"}; made = 1 if ph == "aim" else (2 if ph in ["pow", "acc"] else 0)
	if made == 0: return
	b("s", Vector2(112, 122), 64, "SWING" if made == 1 and club < 7 else ("PUTT" if made == 1 else "NOW"), "g_club", UI.ACID)
	if made == 1: b("cu", Vector2(300, 84), 36, "MORE CLUB", "g_left", Color("e8edf2")); b("cd", Vector2(212, 84), 36, "LESS CLUB", "g_right", Color("e8edf2"))
func down(id: String) -> void:
	if ph == "end" or bot: return
	if id == "s": _tap()
	elif ph == "aim" and id in ["cu", "cd"]: club = clampi(club + (-1 if id == "cu" else 1), 0 if lie == "tee" else 1, 7); _sum(_flat(bp, _goal())); snd("ui", 1.2, -10.0); _stand()
func _tap() -> void:
	if ph == "aim":
		ph = "pow"; pt = 0.0; made = -1; if me: me.play("g_pback" if club == 7 else "g_up", .75 if club == 7 else GolfMoves.LEN.g_up / rise(), true)
	elif ph == "pow": pw = clampf(needle(), .02, 1.08); ph = "acc"; drawn = pt; snd("ui", 1.5, -8.0)
	elif ph == "acc": var x := needle(); var z := zone(); _go(pw, 0.0 if absf(x) <= z else clampf((absf(x) - z) / .11, .0, 1.0) * signf(x) * -1.0)
func rise() -> float: return 1.05 + lv_() * .35 + (.25 if club == 7 else 0.0)
func needle() -> float: ## where the marker is. It goes up, then comes back for the second half
	var r := rise(); if ph == "pow": return pt / r * 1.08 if pt < r else 2.16 - pt / r * 1.08
	return pw - (pt - drawn) / r * 1.08
func tapped(_p: Vector2) -> void:
	if ph in ["intro", "foe"]: pt = 9.0
	elif ph in ["rest", "holed", "lost"] and pt > .5: pt = 9.0
	elif ph in ["pow", "acc"]: _tap()
func cue_(s: String, c: Color) -> void: cue = s; cue_c = c; cue_t = 2.0
# ------------------------------------------------------------ every moment
func tick(d: float) -> void:
	if not headless(): w.dn.follow(d, G.h(), bp)
	cue_t -= d; pt += d
	if not made == (1 if ph == "aim" else (2 if ph in ["pow", "acc"] else 0)): btn.clear(); lay()
	match ph:
		"intro": if pt > (3.2 if not bot else .1): ph = "foe" if foe else "aim"; pt = 0.0; look = Vector2.ZERO; if foe: _his_go()
		"foe": _foe(d)
		"aim": _aiming(d)
		"pow":
			if needle() <= 0.0 and pt > rise(): ph = "aim"; made = -1; _stand()
		"acc": if needle() < -.17: _go(pw, 1.0)
		"swing": if pt >= hit_t: _strike()
		"fly":
			var m := 6 if roll and club == 7 else 3; for i in m: if ph == "fly": _step(d / m)
			if ph == "fly" and (trail.is_empty() or trail[-1].distance_to(bp) > (.25 if club == 7 else 1.6)): trail.append(bp)
			if pt > 26.0: _rest()
		"lost": if pt > 1.9: bp = dry; lie = Links.lie(bp, n); _again()
		"rest": if pt > (1.5 if club != 7 else .9): _again()
		"holed": drop_ = maxf(0.0, drop_ - d * 5.0); if pt > 3.0: _pin_next() if o.get("mode", "") == "pin" else _next()
		"end": end_t += d
	ball.position = bp + Vector3(0, -.10 * (1.0 - drop_) if ph == "holed" else 0.0, 0); var far := cam.position.distance_to(bp); ball.scale = Vector3.ONE * clampf(far * .045, 1.0, 9.0)
	if ball.scale.x > 1.0 and roll: ball.position.y += .036 * (ball.scale.x - 1.0)
	pole.rotation.y = atan2(-wind.z, wind.x) + sin(t * 3.0) * .12; pole.visible = true
	if me and stick_: GolfMoves.put(stick_, me)
	if foe and fstick: GolfMoves.put(fstick, foe)
	if ph in ["rest", "fly"] and me and pt > 1.4 and club < 7 and me.ap.current_animation != "g_look": me.play("g_look")
	_cam(d)
func _pin_next() -> void:
	if shots.size() >= int(o.get("balls", 5)):
		ph = "end"; end_t = 0.0; modal = true; zi = 0; made = -1; if bot and headless(): _after()
	else:
		bp = Links.tee(n) + Vector3(0, .036, 0); lie = "tee"; str_ = 0; trail = []; ph = "aim"; pt = 0.0; drop_ = 0.0; look = Vector2.ZERO; _pick(); if me: _stand()
func _again() -> void:
	if o.get("mode", "") == "pin":
		if shots.is_empty() or str_ > 1: shots.append(99.0)
		_pin_next(); return
	if str_ >= int(H.par) + 4: say("PICK IT UP", UI.CORAL, 2.0, "Even the birds are embarrassed"); ph = "holed"; pt = 0.0; drop_ = 0.0; _score(int(H.par) + 5); return
	if club == 7 and lie == "green" and _flat(bp, pin) < .25: str_ += 1; cue_("THAT'S GOOD, PICK IT UP", Color.WHITE); _in(); return
	ph = "aim"; pt = 0.0; made = -1; look = Vector2.ZERO; trail = []; _pick(); if me: _stand()
	if foe: # he wanders up with you
		var g := _flat(bp, pin) < 40.0; var a := pin if g else bp; var q := (a - _dir() * (1.0 if g else 2.0) + _dir().cross(Vector3.UP) * (5.0 if g else 6.5)); foe.position = Vector3(q.x, Links.up(q) - .01, q.z); foe.rotation.y = yaw - PI * .5 + (PI if g else 0.0); foe.play("g_lean"); fball.visible = g; fball.position = pin + Vector3(1.4, .036, -1.1)
func _his_go() -> void: # you watch him first
	var d := _dir(); var r := d.cross(Vector3.UP); foe.position = Links.tee(n) - r * GolfMoves.REACH.drive + Vector3(0, -.04, 0); foe.rotation.y = yaw - PI * .5; if me: me.position = Links.tee(n) + r * 3.4 - d * 2.4; me.position.y = Links.up(me.position) - .01; me.play("g_lean")
	foe.play("g_set"); fball.visible = true; fball.position = Links.tee(n) + Vector3(0, .036, 0); fp = fball.position; ball.visible = false; fv = Vector3.ZERO
	var c := minf(_flat(bp, _goal()) * R.randf_range(.88, 1.02), 150.0); var th := deg_to_rad(16.0 if c > 115.0 else 34.0); var v := sqrt(c * GR / sin(2 * th)); var e := d.rotated(Vector3.UP, R.randfn(0.0, .05)); fv = e * v * cos(th) + Vector3(0, v * sin(th), 0); trail = []
func _foe(d: float) -> void:
	var a: float = GolfMoves.LEN.g_up; if pt > .7 and foe.ap.current_animation == "g_set": foe.play("g_up", 1.0, true)
	if pt > .7 + a + .08 and foe.ap.assigned_animation == "g_up": foe.play("g_swing", 1.0, true)
	var t0 := .78 + a + GolfMoves.HIT.g_swing * GolfMoves.LEN.g_swing
	if pt > t0:
		if fp == fball.position: Au.play("drive", .95, -5.0)
		if fv.length() > .1: fv.y -= GR * d; fball.position += fv * d; var g := Links.up(fball.position) + .036; if fball.position.y < g: fball.position.y = g; fv = Vector3(fv.x * .5, -fv.y * .3, fv.z * .5) if fv.y < -1.5 else fv * .0
		fball.scale = Vector3.ONE * clampf(cam.position.distance_to(fball.position) * .045, 1.0, 8.0)
	if pt > t0 + 2.6: ph = "aim"; pt = 0.0; made = -1; ball.visible = true; look = Vector2.ZERO; foe.position = Links.tee(n) + _dir().cross(Vector3.UP) * 3.6 - _dir() * 2.2; foe.position.y = Links.up(foe.position) - .01; foe.play("g_lean"); fball.visible = false; _stand()
func _aiming(d: float) -> void:
	var s := (stick.x * .55 if absf(stick.x) > .12 else 0.0) * d * (.35 if club == 7 else 1.0); yaw -= s + look.x * (.0011 if club != 7 else .0005); var turned := s != 0.0 or look.x != 0.0; look = Vector2.ZERO; if turned and me: _stand()
	if bot and pt > .05: _bot()
func _bot() -> void: # somebody who has played before
	var k := .35 + clampf(o.get("bot", .5), 0, 1) * .6; var tl := _tilt(); var g := _goal(); var d := _flat(bp, g); var flight := 2.6 * d / 150.0
	if club == 7: var tm := sqrt(2.0 * d / DEC.green); var c := Vector3(tl[0], 0, tl[1]) * tm * tm * .33; g -= c; d = _flat(bp, pin); need = clampf((_flat(bp, g) + .3) / range_, 0, 1)
	else: g -= wind * .13 * flight * flight
	var v := g - bp; yaw = atan2(-v.x, -v.z) + R.randfn(0.0, (1.0 - k) * (.05 if club != 7 else .045)); _go(clampf(need * R.randfn(1.0, (1.0 - k) * .13), .02, 1.08), clampf(R.randfn(0.0, (1.0 - k) * .9), -1, 1))
func _cam(d: float) -> void:
	if headless(): return
	var P_: Vector3; var L: Vector3; var f := 42.0; var k := 4.5; var dr := _dir(); var r := dr.cross(Vector3.UP); var G0 := Vector3(bp.x, Links.up(bp), bp.z)
	match ph:
		"intro": var u := smoothstep(0.0, 1.0, clampf(pt / 3.0, 0, 1)); var a := pin - dr * 26.0 + Vector3(0, 13.0, 0); var z := G0 - dr * 7.0 + Vector3(0, 3.4, 0); P_ = a.lerp(z, u); P_.y += sin(u * PI) * 16.0; L = pin.lerp(G0 + dr * 30.0, u); k = 99.0
		"foe": P_ = G0 - dr * 5.4 + Vector3(0, 1.9, 0) + r * 1.2; L = (fball.position if pt > 1.9 else G0 + dr * 8.0 + Vector3(0, .9, 0)); k = 5.0
		"aim", "pow", "acc", "swing":
			if club == 7: P_ = G0 - dr * (3.0 + _flat(bp, pin) * .10) + Vector3(0, 1.35 + _flat(bp, pin) * .06, 0) + r * 1.25; L = G0.lerp(pin, .55) + r * .25; f = 38.0
			else: P_ = G0 - dr * 5.6 + Vector3(0, 2.15, 0) + r * .9; L = G0 + dr * 22.0 + Vector3(0, -1.3, 0); f = 45.0
		"fly", "lost":
			if ph == "lost": P_ = camp; L = look_
			elif club == 7: P_ = from - dr * (2.4 + _flat(from, pin) * .10) + Vector3(0, 1.3 + _flat(from, pin) * .06, 0) + r * 1.2; P_ = P_.lerp(bp - dr * 2.4 + Vector3(0, 1.3, 0), .35); L = bp.lerp(pin, .45); f = 36.0
			elif pt < .55 or soft(): P_ = from - dr * 5.4 + Vector3(0, 2.2, 0) + r * .9; L = bp + Vector3(0, .3, 0); f = 40.0; k = 7.0
			else: var hv := Vector3(bv.x, 0, bv.z); var h_ := hv.normalized() if hv.length() > 1.0 else dr; P_ = bp - h_ * 15.0 + Vector3(0, 4.6, 0); P_.y = maxf(P_.y, Links.up(P_) + 2.4); L = bp + h_ * 6.0; f = 46.0; k = 3.2
		"rest": P_ = bp - dr * (7.0 if club != 7 else 3.0) + Vector3(0, 3.0 if club != 7 else 1.5, 0); L = bp.lerp(pin, .3 if _flat(bp, pin) < 40 else 0.0)
		"holed": var v := (me.position - pin) if me else -dr; v.y = 0; v = v.normalized() if v.length() > .2 else -dr; var q := v.cross(Vector3.UP); P_ = pin - v * 4.4 + q * 2.6 + Vector3(0, 1.5, 0); L = (me.position + Vector3(0, 1.75, 0)) if me and me.position.distance_to(pin) < 9.0 else pin + Vector3(0, .6, 0); f = 40.0
		_: P_ = pin + Vector3(-16, 9, 12); L = pin + Vector3(0, 0, 0)
	if size.x / size.y < 1.5: f *= 1.18
	var u2 := 1.0 if d > 5.0 or k > 50.0 else 1.0 - exp(-d * k); camp = camp.lerp(P_, u2); look_ = look_.lerp(L, 1.0 if d > 5.0 or k > 50.0 else 1.0 - exp(-d * k * 1.5)); if camp.distance_to(look_) < .05: return
	cam.fov = f if d > 5.0 else lerpf(cam.fov, f, u2); cam.transform = Transform3D(Basis(), camp).looking_at(look_)
# ------------------------------------------------------------ drawn over the top
func paint(c: Control) -> void:
	var k := K(); if ph == "end": _full(c); return
	var x := UI.margin() * .5 + 14 * k; var y := 12 * k; c.draw_rect(Rect2(x, y, 262 * k, 44 * k), Color("10182a")); c.draw_rect(Rect2(x, y, 6 * k, 44 * k), Color(HUE[int(o.get("us", 0))])); tx(c, Vector2(x + 18 * k, y + 31 * k), "%d" % (n + 1), 28, UI.ACID, 0, null, 0); tx(c, Vector2(x + 44 * k, y + 29 * k), H.nm, 21, Color.WHITE, 0, null, 0); tx(c, Vector2(x + 252 * k, y + 29 * k), "Par %d" % H.par, 18, Color("c9d3e2"), 2, UI.F_BOLD, 0)
	var md: String = o.get("mode", ""); c.draw_rect(Rect2(x, y + 47 * k, 262 * k, 27 * k), Color(.06, .09, .16, .82)); tx(c, Vector2(x + 12 * k, y + 66 * k), "Ball %d of %d" % [mini(shots.size() + 1, int(o.get("balls", 5))), int(o.get("balls", 5))] if md == "pin" else "Shot %d" % (str_ + 1), 16, Color.WHITE, 0, UI.F_BOLD, 0); tx(c, Vector2(x + 252 * k, y + 66 * k), state_() if md == "match" else (("Best %s" % _far(best) if best < 90 else "") if md == "pin" else _tot()), 16, UI.ACID if up_ >= 0 else UI.CORAL, 2, UI.F_BOLD, 0)
	if md == "match" and ph in ["intro", "foe"]: tx(c, Vector2(size.x * .5, size.y - 40 * k), "%s hits first" % foe_nm if ph == "foe" else "Against %s" % foe_nm, 22, Color.WHITE, 1)
	if ph in ["aim", "pow", "acc", "swing", "fly"]: _breeze(c, Vector2(x + 34 * k, y + 116 * k), 22 * k)
	if ph in ["aim", "pow", "acc"]: _sights(c)
	if ph == "fly" and club < 7 and trail.size() > 1:
		var q := PackedVector2Array(); for v: Vector3 in trail: if seen(v): q.append(at(v))
		if seen(bp): q.append(at(bp))
		if q.size() > 1: for i in q.size() - 1: c.draw_line(q[i], q[i + 1], Color(1, 1, 1, .15 + .6 * i / q.size()), 3.0 * k, true)
	if ph == "fly" and club < 7 and pt > .6: tx(c, Vector2(size.x * .5, size.y - 40 * k), "%d yards" % yd(_flat(from, bp)), 24, Color.WHITE, 1)
	if cue_t > 0.0 and ph != "holed": tx(c, Vector2(size.x * .5, size.y * .30), cue, 27, Color(cue_c, clampf(cue_t * 3.0, 0, 1)), 1)
func _tot() -> String:
	var s := 0; for i in card.size(): s += card[i] - Links.H[holes[i]].par
	return "" if card.is_empty() else ("Level par" if s == 0 else ("%d over" % s if s > 0 else "%d under" % -s))
func _breeze(c: Control, p: Vector2, r: float) -> void:
	c.draw_circle(p, r, Color(.06, .09, .16, .82)); var f := -cam.global_basis.z; var a := atan2(wind.z, wind.x) - atan2(f.z, f.x); var v := Vector2.UP.rotated(a); var s := v.orthogonal(); c.draw_line(p - v * r * .55, p + v * r * .2, Color.WHITE, r * .16, true); c.draw_colored_polygon(PackedVector2Array([p + v * r * .70, p + v * r * .08 + s * r * .38, p + v * r * .08 - s * r * .38]), Color.WHITE); tx(c, p + Vector2(r * 1.35, r * .30), "%d mph" % int(round(wind.length() * 2.24)), 17, Color.WHITE, 0, UI.F_BOLD)
func _sights(c: Control) -> void:
	var k := K(); var d := _flat(bp, pin); var dr := _dir(); var top := pin + Vector3(0, 2.5, 0)
	if club != 7 and seen(top): var a := at(top); tx(c, a + Vector2(0, -16 * k), "%d yards" % yd(d), 20, Color.WHITE, 1); c.draw_colored_polygon(PackedVector2Array([a + Vector2(-8, -10) * k, a + Vector2(8, -10) * k, a + Vector2(0, 1) * k]), Color("d9482f"))
	if club == 7: # which way it leans, and the first part of the line
		var tl := _tilt(); var tv := Vector3(tl[0], 0, tl[1]); var r := dr.cross(Vector3.UP)
		for i in range(1, 7): for j in range(-2, 3):
			var g := bp + dr * (d * i / 6.0) + r * (j * maxf(.45, d * .09)); g.y = Links.up(g); if not Links.has(g, H.g): continue
			var u := fmod(t * .5 + i * .17 + j * .31, 1.0); var z := g + tv.normalized() * (u - .5) * .55; if seen(z) and seen(z + tv.normalized() * .1): var a := at(z); var b_ := at(z + tv.normalized() * (.05 + tv.length() * .8)); c.draw_line(a, b_, Color(1, 1, 1, sin(u * PI) * .75), 2.5 * k, true)
		var p := bp; var v := dr * sqrt(2.0 * DEC.green * range_ * need); var nn := int(lerpf(10, 42, lv_()))
		for i in nn:
			for z in 3: v -= v.normalized() * DEC.green * .02; v += tv * .02; p += v * .02
			if v.length() < .1: break
			p.y = Links.up(p); if i % 2 == 0 and seen(p): c.draw_circle(at(p), 3.6 * k * (1.0 - .5 * i / nn), Color(UI.ACID, .95 - .6 * i / nn))
		tx(c, Vector2(size.x * .5, size.y - 96 * k), _far(d), 22, Color.WHITE, 1)
	else:
		var l := CL[club][1] * _mult(club) * minf(1.0, need) as float; var g := bp + dr * l; g.y = Links.up(g)
		for i in 14: var u := (i + 1) / 14.0; var q := bp.lerp(g, u); q.y = lerpf(bp.y, g.y, u) + l * tan(deg_to_rad(CL[club][2])) * u * (1.0 - u); if i % 2 == 0 and seen(q): c.draw_circle(at(q), 2.6 * k, Color(1, 1, 1, .55))
		var ring := PackedVector2Array(); for i in 25: var q := g + Vector3(cos(TAU * i / 24.0), 0, sin(TAU * i / 24.0)) * maxf(1.6, l * .035); if seen(q): ring.append(at(q))
		if ring.size() > 20: var on := Links.lie(g, n); c.draw_polyline(ring, UI.CORAL if on in ["sand", "water", "out"] else (Color("ffd34d") if on == "rough" else UI.ACID), 3.5 * k, true)
		tx(c, Vector2(size.x * .5, size.y - 96 * k), CL[club][0], 24, Color.WHITE, 1); tx(c, Vector2(size.x * .5, size.y - 120 * k), {tee = "", rough = "In the rough", sand = "In the sand", fairway = "", green = "", fringe = "Edge of the green"}.get(lie, ""), 17, Color("ffd34d"), 1, UI.F_BOLD)
	var W_ := minf(420 * k, size.x * .42); var r0 := Rect2(size.x * .5 - W_ * .5, size.y - 74 * k, W_, 26 * k); c.draw_rect(r0.grow(4 * k), Color(.06, .09, .16, .88)); var z0 := .14; var X := func(v: float) -> float: return r0.position.x + W_ * (z0 + v * (1.0 - z0) / 1.08)
	c.draw_rect(Rect2(X.call(0.0), r0.position.y, X.call(1.0) - X.call(0.0), r0.size.y), Color("2c3a52")); var zw := zone(); c.draw_rect(Rect2(X.call(-zw), r0.position.y, X.call(zw) - X.call(-zw), r0.size.y), UI.ACID); c.draw_rect(Rect2(X.call(1.0), r0.position.y, X.call(1.08) - X.call(1.0), r0.size.y), UI.CORAL)
	var nx: float = X.call(minf(need, 1.08)); c.draw_colored_polygon(PackedVector2Array([Vector2(nx - 7 * k, r0.position.y - 11 * k), Vector2(nx + 7 * k, r0.position.y - 11 * k), Vector2(nx, r0.position.y + 2 * k)]), Color("d9482f")); c.draw_line(Vector2(nx, r0.position.y), Vector2(nx, r0.end.y), Color("d9482f"), 2.5 * k)
	if ph == "acc": var px: float = X.call(pw); c.draw_rect(Rect2(px - 2 * k, r0.position.y - 3 * k, 4 * k, r0.size.y + 6 * k), Color("ffd34d"))
	if ph in ["pow", "acc"]: var mx: float = X.call(needle()); c.draw_rect(Rect2(mx - 3 * k, r0.position.y - 8 * k, 6 * k, r0.size.y + 16 * k), Color.WHITE)
	if G.lvl("golf") < 8 or ph != "aim": tx(c, Vector2(size.x * .5, size.y - 20 * k), "Drag to aim, then swing" if ph == "aim" else ("Stop it by the red arrow" if ph == "pow" else "And again on the blue"), 17, Color.WHITE, 1, UI.F_BOLD)
func _full(c: Control) -> void:
	var k := K(); c.draw_rect(Rect2(Vector2.ZERO, size), Color(.03, .05, .10, minf(.80, end_t * 1.4))); if end_t < .3: return
	var m := size.x * .5; var y := size.y * .5 - 215 * k
	if o.get("mode", "") == "pin":
		tx(c, Vector2(m, y + 60 * k), "NEAREST THE PIN", 42, UI.ACID, 1); for i in shots.size(): tx(c, Vector2(m, y + (120 + i * 38) * k), "Ball %d     %s" % [i + 1, "Missed the lot" if shots[i] > 90 else ("In the hole" if shots[i] == 0.0 else _far(shots[i]))], 25, UI.ACID if shots[i] == best else Color.WHITE, 1)
	else:
		var match_: bool = o.get("mode", "") == "match"; tx(c, Vector2(m, y + 46 * k), ("TEAM WINS %d - %d" % res.score if res.win else ("TEAMS HALVED %d - %d" % res.score if res.draw else "TEAM LOSES %d - %d" % res.score)) if match_ and not rub.is_empty() else line_().to_upper(), 40, UI.ACID if not match_ or res.win else (Color.WHITE if res.draw else UI.CORAL), 1)
		var w0 := 86.0 * k; var x0 := m - w0 * (holes.size() + 1.6) * .5; var rows := [["Hole", null], ["Par", null], ["You", card]]; if match_: rows.append([foe_nm.split(" ")[0], his])
		for j in rows.size():
			var yy := y + (76 + j * 44) * k; c.draw_rect(Rect2(x0, yy, w0 * (holes.size() + 1.6), 40 * k), Color("10182a") if j else Color("24503c")); tx(c, Vector2(x0 + 14 * k, yy + 28 * k), rows[j][0], 20, Color.WHITE, 0, UI.F_BOLD, 0)
			for i in holes.size():
				var par: int = Links.H[holes[i]].par; var s := str(holes[i] + 1) if j == 0 else (str(par) if j == 1 else (str(rows[j][1][i]) if i < rows[j][1].size() else "-")); var col := Color.WHITE; if j > 1 and i < rows[j][1].size(): col = UI.ACID if rows[j][1][i] < par else (UI.CORAL if rows[j][1][i] > par + 1 else Color.WHITE)
				tx(c, Vector2(x0 + w0 * (2.1 + i), yy + 29 * k), s, 23, col, 1, null, 0)
		tx(c, Vector2(m, y + 290 * k), ("You %s your match. " % ("won" if up_ > 0 else ("halved" if up_ == 0 else "lost")) if match_ else "") + "%.1f out of ten" % res.rate, 22, Color("ffd34d"), 1, UI.F_BOLD)
	ib(c, Rect2(m - 120 * k, minf(y + 330 * k, size.y - 70 * k), 240 * k, 56 * k), "DONE", _after, Color("2f7a4f"), "", false, 26)
# ------------------------------------------------------------ off the course
static func play(world: World, op: Dictionary) -> Dictionary:
	var was := Outfit.on(); if world.inside != null: await world.go_out()
	Outfit.put("golf"); world.place(Bend.at(Vector3(188.0, .1, -357.0))); world.player.visible = false; var r: Dictionary = await Vg.boot(Golf.new(), op.merged(Pro.tests, true))
	Outfit.put(was if was != "golf" else "own"); world.place(Bend.at(Vector3(188.0, .1, -357.0))); world.player.visible = true; world.player.rotation.y = PI; world.cam_yaw = PI; return r
static func booked(world: World, hs: Array, title: String) -> Dictionary: ## your own card, and what it does to your handicap
	var r := await play(world, {mode = "round", holes = hs}); if r.get("quit", false): return r
	var g := st(); g.rounds = int(g.rounds) + 1; var d: float = r.strokes - r.par; var was: float = g.hc; g.hc = clampf(lerpf(was, d * 18.0 / hs.size(), .22 if hs.size() > 3 else .12), -4.0, 36.0); if hs.size() == 6: g.best = mini(int(g.best), int(r.strokes))
	await UI.pass_time(title, 18.0 * hs.size(), {energy = -2.2 * hs.size(), hygiene = -3.0, social = 6.0}); G.add_xp("golf", 26.0 * hs.size() + Pro.shine(r) * 50.0); G.add_xp("fitness", 3.0 * hs.size()); r.hc0 = was; r.hc1 = g.hc; return r
static func hcs(h: float) -> String: return "%.1f" % h if h >= 0 else "+%.1f" % -h
static func room(world: World) -> void: ## the starter's book
	while true:
		Pro.hour(); var h := G.h(); var g := st(); var fit: bool = G.s.needs.energy > 14.0; var dark := h > 19.8; var bad := not fit or dark; var why := "Not on those legs" if not fit else "They lock the tees when it gets dark"; var mem := Pro.got("golf"); var a := 0.0 if mem else 6.0; var b_ := 0.0 if mem else 11.0; var sat: bool = G.weekday() == 5 and h < 14.0; var done: bool = int(g.medal) == int(G.s.day); var m := Pro.me("golf")
		var it := [{t = "THREE HOLES", sub = "The first three. An hour, if nobody finds the pond", right = "Free" if mem else G.gbp(a), off = bad or not G.can_pay(a), why = why if bad else "Can't stretch to it"}, {t = "ALL SIX", sub = "The whole thing. Best so far: %s" % ("%d" % int(g.best) if int(g.best) < 99 else "none yet"), right = "Free" if mem else G.gbp(b_), off = bad or not G.can_pay(b_), why = why if bad else "Can't stretch to it"},
			{t = "NEAREST THE PIN", sub = "Five balls at the Seagull. Your closest: %s" % ("none yet" if float(g.pin) > 90 else "%d feet" % int(float(g.pin) * 3.28)), right = G.gbp(3.0), off = bad or not G.can_pay(3.0), why = why if bad else "Can't stretch to it"},
			{t = "THE SATURDAY MEDAL", sub = "Six holes, your handicap off, eleven others. £150 for winning", right = G.gbp(15.0), off = bad or not sat or done or not G.can_pay(15.0), why = why if bad and sat else ("You've had your go today" if done else ("Saturdays, before two" if not sat else "Can't stretch to it"))},
			{t = Pro.side("golf", int(m.team)).to_upper() if mem else "PLAY FOR A CLUB", sub = "Your team. Matches, practice, who's who" if mem else "Six a side, Wednesday evenings. Collars compulsory", col = UI.ACID}]
		var j := await UI.menu("Wyke Down", it, {hue = Color("2f7a5a"), sub = "Golf level %d.  Handicap %s" % [G.lvl("golf"), hcs(float(g.hc))]}); if j < 0: return
		match j:
			0, 1:
				G.pay([a, b_][j]); var r := await booked(world, [0, 1, 2] if j == 0 else [0, 1, 2, 3, 4, 5], "A walk, with interruptions"); if not r.get("quit", false): await UI.report("In the book", [["Score", r.line], ["Handicap", "%s to %s" % [hcs(r.hc0), hcs(r.hc1)]]], UI.TEAL, "")
				return
			2:
				G.pay(3.0); var r := await play(world, {mode = "pin", holes = [4], balls = 5}); if r.get("quit", false): return
				await UI.pass_time("Five balls, one seagull", 25, {energy = -4.0}); g.pin = minf(float(g.pin), r.best); G.add_xp("golf", 40.0 + (40.0 if r.best < 3.0 else 0.0)); if r.best == 0.0: await UI.note("A hole in one", "You have to buy everybody a drink. That's not a joke. It's in the rules, framed, by the door.", UI.TEAL); G.pay(minf(24.0, G.s.cash)); Gig.famed(3.0)
				return
			3: G.pay(15.0); g.medal = int(G.s.day); await _medal(world); return
			4: await Pro.open(world, "golf", true); if world.inside == null: return
static func _medal(world: World) -> void:
	var r := await booked(world, [0, 1, 2, 3, 4, 5], "The rest of them come in"); if r.get("quit", false): return
	var net: float = r.strokes - float(r.hc0) / 3.0; var X := RandomNumberGenerator.new(); X.seed = int(G.s.day) * 31 + 7; var used := {}; var F := [[net, str(G.s.name), true]]; for i in 11: F.append([r.par + X.randfn(1.6, 2.1), TcData.person(X, "m" if X.randf() < .7 else "f", 62.0, used).nm, false])
	F.sort_custom(func(p, q): return p[0] < q[0]); var at_ := F.find_custom(func(q): return q[2]); var won: float = [150.0, 70.0, 35.0][at_] if at_ < 3 else 0.0; if won > 0.0: G.earn(won, false, true)
	G.add_xp("golf", 60.0 if at_ < 3 else 20.0); Gig.famed([2.0, 1.0, .5][at_] if at_ < 3 else 0.0); await UI.report("The Saturday Medal", F.slice(0, maxi(4, mini(12, at_ + 1))).map(func(q): return ["%s%s" % [League.nth(F.find(q) + 1), "  you" if q[2] else ""], "%s   %.1f" % [q[1], q[0]]]), UI.TEAL if won > 0 else UI.CORAL, "%s. %s" % [League.nth(at_ + 1), G.gbp(won) + " into the bank" if won > 0 else "Nothing for you but a sausage roll"])
