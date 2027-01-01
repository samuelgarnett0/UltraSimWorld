class_name Angling
extends Control
## Fishing off the quays and the pier. Cast, watch the float, strike when it goes under, then bring the fish in without snapping the line.
signal pressed
# name, level needed, smallest and biggest kg, pounds a kilo, how common, smallest you may keep (kg), back, belly, pattern, body depth, how hard it pulls, when, a line about it
const SEA := {
	mackerel = ["Mackerel", 1, .2, .9, 6.0, 10, .2, "2f6f7d", "e6eef0", "bars", .20, .35, "day", "Tiger stripes and a bad temper."],
	pouting = ["Pouting", 1, .1, .8, 2.0, 9, .1, "a07a55", "e3d3bd", "bands", .32, .15, "", "Nobody's favourite, not even its own mother's."],
	whiting = ["Whiting", 1, .2, 1.2, 4.0, 9, .25, "8f8a78", "efefe8", "", .22, .2, "night", "Best in the cold and the dark."],
	crab = ["Shore crab", 1, .05, .3, 1.0, 7, .0, "4f6a46", "c9b27a", "crab", .7, .05, "", "It was eating your bait the whole time."],
	pollack = ["Pollack", 4, .5, 5.0, 7.0, 7, .6, "5f6a3c", "d9cf9a", "line", .27, .55, "", "Dives for the rocks the moment it feels the hook."],
	garfish = ["Garfish", 5, .3, 1.2, 5.0, 5, .3, "2f7f86", "eef3f2", "needle", .12, .45, "day", "Green bones. Really. Look it up."],
	wrasse = ["Ballan wrasse", 7, .6, 3.6, 4.0, 5, .7, "7a5a34", "d98a4a", "spots", .36, .55, "day", "Lips like somebody's aunt."],
	mullet = ["Grey mullet", 9, .8, 4.0, 6.0, 4, .9, "6f7f86", "e9edee", "lines", .24, .7, "day", "Been watching you since you got here."],
	plaice = ["Plaice", 10, .4, 3.0, 9.0, 5, .5, "7a5f3e", "e8792f", "flat", .62, .3, "", "Freckled and lopsided."],
	bream = ["Black bream", 13, .5, 2.6, 11.0, 4, .6, "4a5a6e", "aebcc6", "bands", .42, .5, "", "Chesil's finest."],
	dogfish = ["Lesser spotted dogfish", 14, .8, 2.0, 3.0, 5, .0, "a3835a", "ecdcc0", "specks", .16, .5, "night", "A very small shark with very big plans."],
	bass = ["Sea bass", 18, .9, 6.5, 16.0, 4, 1.0, "5d7480", "f0f3f2", "", .27, .8, "night", "The one everybody on the pier lies about."],
	cod = ["Cod", 22, 1.0, 12.0, 9.0, 3, 1.2, "7d7a4a", "eae5cf", "specks", .30, .65, "night", "Getting rare. Getting dear."],
	conger = ["Conger eel", 28, 4.0, 26.0, 5.0, 2, .0, "4a5058", "c9ced0", "eel", .10, .95, "night", "It isn't a fish, it's a conversation with the harbour."],
	dory = ["John Dory", 34, .8, 4.0, 22.0, 1, .8, "9a8a4a", "d9cf9a", "eye", .60, .5, "", "Ugly, golden and worth every penny."]}
const JUNK := [["A boot", "Left foot. Always the left."], ["Somebody's phone", "Dead, and so is whoever dropped it, socially."], ["A bin bag", "It fought well."], ["Seaweed", "A lot of seaweed."], ["A traffic cone", "How?"]]
var w: World; var spot := []; var st := "ready"; var t := 0.0; var until := 0.0; var on := ""; var kg := 0.0; var far := 0.0; var pull := 0.0; var strain := 0.0; var run_t := 0.0; var running := false; var hold_ := false; var over := false; var tries := 0; var card := {}
var line: MeshInstance3D; var bob: MeshInstance3D; var at := Vector3.ZERO; var bobs := 0.0; var word := ""; var word_t := 0.0; var word_c := UI.TEAL; var got: Node3D; var quit := false; var a0 := 0.0

# ---------------------------------------------------------------- where
## [where to stand, which way the water is, "quay" or "pier"], or nothing
static func water(at_: Vector3) -> Array:
	if absf(at_.y - Town.height(at_.x, at_.z)) > .6: return []
	var l := _water(Bend.un(at_)); if l.is_empty(): return l
	var d: Vector3 = Bend.dir(l[0].x, l[0].z, l[1]).normalized(); return [Bend.at(l[0]), d, l[2]]
static func _water(p: Vector3) -> Array: # on paper
	if p.x > -330.0 and p.x < 170.0 and absf(p.x) > 16.0:
		if p.z > 162.6 and p.z < 165.4: return [Vector3(p.x, 0, 164.35), Vector3.BACK, "quay"]
		if p.z > 214.6 and p.z < 217.4 and not (p.x > -298.0 and p.x < -242.0): return [Vector3(p.x, 0, 215.65), Vector3.FORWARD, "quay"]
	var x0 := Town.esp(-60) + 8.0
	if p.x > x0 + 58.0 and p.x < x0 + 109.0 and absf(p.z + 60.0) > 2.8 and absf(p.z + 60.0) < 5.4: var s := signf(p.z + 60.0); return [Vector3(p.x, 0, -60.0 + s * 4.2), Vector3(0, 0, s), "pier"]
	if p.x > x0 + 110.5 and p.x < x0 + 167.0 and absf(p.z + 60.0) > 23.6 and absf(p.z + 60.0) < 26.2: var s := signf(p.z + 60.0); return [Vector3(p.x, 0, -60.0 + s * 25.0), Vector3(0, 0, s), "pier"]
	return []
static func ctx(p: Vector3) -> Array:
	if not G.s.inv.has("rod") or water(p).is_empty(): return []
	return [["FISH HERE", "fish", null, UI.TEAL, "About ten minutes a cast"]]
# ---------------------------------------------------------------- what is biting
static func hour_ok(e: Array) -> bool: return e[12] == "" or (e[12] == "night") == (G.h() >= 18.0 or G.h() < 7.0)
static func hook() -> String:
	var lv: int = G.lvl("fishing"); var pool := []; var sum := 0.0
	for k in SEA:
		var e: Array = SEA[k]; if e[1] > lv: continue
		var c: float = e[5] * (1.0 if hour_ok(e) else .18) * (1.0 + e[1] * .05); pool.append([k, c]); sum += c
	var x := randf() * sum
	for q in pool: x -= q[1]; if x <= 0.0: return q[0]
	return "mackerel"
static func weigh(k: String) -> float: var e: Array = SEA[k]; return snappedf(lerpf(e[2], e[3], pow(randf(), 3.2 - minf(1.8, G.lvl("fishing") * .03))), .01)
static func small(k: String, m: float) -> bool: return m < float(SEA[k][6])
static func mine() -> Array: ## the cool bag, minus whatever has gone off
	var l: Array = G.s.get("catch", []); l = l.filter(func(q): return int(G.s.day) - int(q[2]) <= 3); G.s["catch"] = l; return l
static func worth(q: Array) -> float: return snappedf(float(SEA[q[0]][4]) * float(q[1]) * [1.0, .75, .4, .1][clampi(int(G.s.day) - int(q[2]), 0, 3)], .1)
static func total() -> float:
	var s := 0.0; for q in mine(): s += worth(q)
	return s
static func land(k: String, m: float) -> bool: ## into the book; true for a personal best
	if not G.s.has("fishbook"): G.s.fishbook = {}
	var b: Array = G.s.fishbook.get(k, [0, 0.0]); var best: bool = m > float(b[1]); G.s.fishbook[k] = [int(b[0]) + 1, maxf(b[1], m)]; G.add_xp("fishing", int(26 + SEA[k][1] * 5 + m * 9)); G.s.needs.social = minf(100, G.s.needs.social + 1); return best
static func keep(k: String, m: float) -> void:
	G.s["catch"] = mine() + [[k, m, int(G.s.day)]]
static func grade(m: float) -> String: return "%d g" % int(m * 1000) if m < 1.0 else "%.2f kg" % m

# ---------------------------------------------------------------- a session
static func go(world: World) -> void:
	var q := water(world.player.global_position); if q.is_empty() or not G.s.inv.has("rod"): return
	if not UI.auto.is_empty(): # tests answer how well it went, then keep or put back
		var s = UI.auto.pop_front(); G.advance(10); if not (s is float and s > .5): return
		var k := hook(); var m := weigh(k); land(k, m); if UI.auto.is_empty() or int(UI.auto.pop_front()) == 0: keep(k, m)
		return
	var p := world.player; var to: Vector3 = q[0]; to.y = p.global_position.y; await world.steps(to, clampf(p.global_position.distance_to(to) / 1.8, .1, 1.2)); await Settle._turn(world, atan2(-q[1].x, -q[1].z), .3); if p.dead: return
	var a := Angling.new(); a.w = world; a.spot = q; UI._open(a); a._begin(); UI.pad.reset()
	while not a.quit and not p.dead: await a._frame()
	a._end(); UI._close(a)
func _begin() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP; var p := w.player; p.h.hold("rod_p"); p.h.play("fish"); p.velocity = Vector3.ZERO; a0 = p.rotation.y
	line = MeshInstance3D.new(); line.mesh = ImmediateMesh.new(); var lm := StandardMaterial3D.new(); lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; lm.albedo_color = Color("eef4f6"); lm.cull_mode = BaseMaterial3D.CULL_DISABLED; line.material_override = lm; line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w.add_child(line)
	var m := MK.new(); m.ball(Vector3(0, .02, 0), Vector3(.075, .075, .075), Color("f4f1ea"), 10, 6); m.ball(Vector3(0, .055, 0), Vector3(.072, .06, .072), Color("e8483c"), 10, 6); m.cyl(Vector3(0, .09, 0), Vector3(0, .24, 0), .010, .008, 6, Color("e8483c")); bob = MeshInstance3D.new(); bob.mesh = m.commit(Mats.toon(.0035)); bob.visible = false; w.add_child(bob)
	_view(false)
func _view(front: bool) -> void: ## over his shoulder at the water, or from the water at what he has just pulled out of it
	var p := w.player; var s: Vector3 = spot[1].cross(Vector3.UP); var me := p.global_position
	if front: var f: Vector3 = me + spot[1] * 2.15 + s * .55 + Vector3(0, 1.62, 0); w.cam_over = [Transform3D(Basis(), f).looking_at(me + Vector3(0, 1.12, 0) - s * (.30 if size.x / size.y < 1.5 else -.35)), 46.0]; return
	var e: Vector3 = me - spot[1] * 2.5 + s * 1.15 + Vector3(0, 2.15, 0); w.cam_over = [Transform3D(Basis(), e).looking_at(me + spot[1] * 6.5 + s * .3 + Vector3(0, -.45, 0)), 50.0]
func _end() -> void:
	w.cam_over = null; line.queue_free(); bob.queue_free(); if got: got.queue_free()
	w.player.h.hold(""); w.player.h.play("idle"); w.cam_yaw = w.player.rotation.y
func say(x: String, c := UI.TEAL) -> void: word = x; word_c = c; word_t = 1.6
func tip() -> Vector3: var h := w.player.h.held; return h.global_transform * (Vector3(0, -.463, -.887) * 2.5) if h else w.player.global_position + Vector3(0, 2, 0)
func _frame() -> void:
	await get_tree().process_frame; var d := minf(get_process_delta_time(), .05); w._crowd(d); w._traffic(d); w._camera(d); w.dn.follow(d, G.h(), w.player.global_position); w.gulls.fly(d, w.player.global_position, not G.is_night(), spot[1]); t += d; word_t -= d; bobs += d
	var sea := Town.SEA + .02; var H := w.player.h
	match st:
		"cast":
			var k := clampf((t - .52) / .62, 0.0, 1.0); bob.visible = t > .52; if t > .52: var f := tip() if k <= 0.0 else a_from; if k <= 0.0 or a_from == Vector3.ZERO: a_from = tip(); f = a_from
			bob.global_position = a_from.lerp(at, k) + Vector3(0, sin(k * PI) * 2.6, 0)
			if t > 1.14: st = "wait"; t = 0.0; until = randf_range(3.2, 9.5) * (1.0 - minf(.35, G.lvl("fishing") * .008)) * Perk.w("fs_still", .85); Au.play("slide", 1.7, -12); _ring(); H.play("fish"); nib = [until * .45, until * .72] if randf() < .6 else [until * .6]
		"wait":
			var dip := 0.0
			for n: float in nib: dip = maxf(dip, 1.0 - absf(t - n - .16) / .16)
			bob.global_position = at + Vector3(sin(bobs * .7) * .12, sin(bobs * 2.1) * .035 - maxf(0.0, dip) * .09, cos(bobs * .5) * .12); if dip > .2 and dip < .5: Au.play("tick", .7, -16)
			if t > until: st = "bite"; t = 0.0; on = hook(); kg = weigh(on); say("STRIKE!", UI.ACID); Au.play("blip", .7); Input.vibrate_handheld(120); _ring()
		"bite":
			bob.global_position = at + Vector3(0, -.32 - sin(bobs * 22.0) * .05, 0)
			if t > 1.05 + Perk.p("fs_strike", .3) + G.lvl("fishing") * .012: _lost(["Gone. It took the bait with it.", "Too slow. It'll tell its friends.", "Nothing on the hook but a tooth mark."].pick_random())
		"fight":
			run_t -= d; if run_t < 0.0: running = not running and randf() < .35 + float(SEA[on][11]) * .5; run_t = randf_range(.5, 1.3) if running else randf_range(.7, 1.9); if running: Input.vibrate_handheld(40)
			var power := (.30 + float(SEA[on][11]) * .55) * clampf(.75 + kg * .035, .75, 1.35); var skill := 1.0 + Perk.p("fs_line", .2) + G.lvl("fishing") * .012 + G.lvl("strength") * .004
			if hold_:
				strain += d * ((.95 if running else .26) * power / skill + .05); far -= d * (1.0 if running else 3.1) * lerpf(1.15, .72, power); if fmod(t, .11) < d: Au.play("tick", 1.5 + strain * .8, -18)
			else: strain -= d * .85; far += d * (2.4 if running else .25) * power
			strain = clampf(strain, 0.0, 1.05); far = minf(far, 15.0); var want := "reel" if hold_ else "fish"; if H.cur != want: H.play(want)
			var q: Vector3 = w.player.global_position + spot[1] * (1.6 + far); q.y = sea; var s: Vector3 = spot[1].cross(Vector3.UP); bob.global_position = q + s * sin(t * (2.2 if running else .9)) * (.9 if running else .4) + Vector3(0, -.12 + sin(bobs * 9.0) * .04, 0); if running and fmod(t, .3) < d: _ring()
			if strain >= 1.0: _lost(["SNAP. That's the good line gone.", "Snapped. It's wearing your hook now."].pick_random())
			elif far > 14.5: _lost("It ran you out of line.")
			elif far <= .4: _land()
		"card":
			bob.visible = false; if got: got.global_transform = Transform3D(Basis(Vector3.UP, a0 + 1.57 + sin(t * 1.4) * .22) * Basis(Vector3.RIGHT, sin(t * 11.0) * .20 * maxf(.12, 1.0 - t * .5)), H.skel.global_transform * H.skel.get_bone_global_pose(7) * Vector3(0, -.09, -.01) + Vector3(0, .02, 0))
	line.visible = st != "card"; if line.visible: _string()
	queue_redraw()
var a_from := Vector3.ZERO; var nib := []; var rings := []
func _ring() -> void: rings.append([bob.global_position if st != "bite" else at, 0.0])
func _string() -> void: ## the line, sagging when nothing is pulling on it
	var im: ImmediateMesh = line.mesh; im.clear_surfaces(); var a := tip(); var z := bob.global_position + Vector3(0, .1, 0) if bob.visible else (got.global_position if got and st == "card" else a + Vector3(0, -.9, 0)); var sag := .55 if st == "wait" else (.02 if st in ["fight", "bite", "card"] else .25); var cam := w.cam.global_position
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 17: var k := i / 16.0; var p := a.lerp(z, k) - Vector3(0, sin(k * PI) * sag, 0); var r := (z - a).cross(cam - p).normalized() * clampf(p.distance_to(cam) * .0011, .0018, .012); im.surface_add_vertex(p - r); im.surface_add_vertex(p + r)
	im.surface_end()
func _lost(x: String) -> void: say(x, UI.CORAL); Au.play("no"); st = "ready"; t = 0.0; bob.visible = false; hold_ = false; w.player.h.play("fish"); G.add_xp("fishing", 6)
func _cast() -> void:
	st = "cast"; t = 0.0; tries += 1; a_from = Vector3.ZERO; strain = 0.0; var s: Vector3 = spot[1].cross(Vector3.UP); at = w.player.global_position + spot[1] * randf_range(8.0, 11.0) + s * randf_range(-1.6, 1.6); at.y = Town.SEA + .02; w.player.h.play("cast", 1.0, true); Au.play("whoosh", 1.2, -8); G.advance(10); word_t = 0.0
func _land() -> void:
	Input.vibrate_handheld(90); w.player.h.hold(""); w.player.h.play("holdup"); w.player.h.express("joy"); _view(true); st = "card"; t = 0.0; hold_ = false; rings.clear()
	if randf() < .07: var j: Array = JUNK.pick_random(); card = {junk = true, nm = j[0], sub = j[1]}; Au.play("back"); G.add_xp("fishing", 12)
	else: var first: bool = not G.s.get("fishbook", {}).has(on); var best := land(on, kg); card = {id = on, nm = SEA[on][0], kg = kg, sub = SEA[on][13], tag = "NEW" if first else ("YOUR BEST" if best else ""), small = small(on, kg)}; Au.play("level" if first or best else "good"); got = MeshInstance3D.new(); (got as MeshInstance3D).mesh = model(on, clampf(.24 * pow(kg, .33) + .10, .14, .95)); w.add_child(got)
func _done(kept: bool) -> void:
	if card.get("junk", false): pass
	elif kept:
		keep(on, kg); Au.play("splash")
		if card.small and randf() < .22 and not G.is_night(): quit = true; G.fine(80.0); G.add_xp("law", 20); UI.toast("A fisheries officer measured it. £80 fine, and it went back.", UI.CORAL); var l: Array = G.s["catch"]; l.pop_back()
	else: G.add_xp("fishing", 10); Au.play("splash", 1.1, 0); say("Off it goes.", UI.TEAL)
	if got: got.queue_free(); got = null
	w.player.h.hold("rod_p"); w.player.h.play("fish"); w.player.h.express("rest"); _view(false)
	card = {}; st = "ready"; t = 0.0

# ---------------------------------------------------------------- hands
func _big() -> Vector2: return Vector2(size.x - 132, size.y - 138)
func _slab(i: int) -> Rect2: var W := minf(size.x - 60, 620.0); var x := 40.0; var y := size.y - 104; return Rect2(x + i * (W * .5 + 6), y, W * .5 - 6, 68)
func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT): return
	if e.pressed:
		if Rect2(size.x - 160, 14, 146, 54).has_point(e.position) and st != "fight" and st != "card": Au.play("back"); quit = true; return
		match st:
			"ready": if t > .35: _cast()
			"wait": if t > .4: say("Leave it. That's only a nibble." if nib.any(func(n): return absf(t - n) < .5) else "Nothing on yet.", UI.PAPER); t = maxf(0.0, t - .6)
			"bite": st = "fight"; t = 0.0; far = randf_range(6.5, 9.0); strain = .15; run_t = .9; running = false; hold_ = true; w.player.h.play("reel"); say("Hold to reel. Let go when it runs.", UI.PAPER); Au.play("whoosh", 1.5, -8)
			"fight": hold_ = true
			"card":
				if t < .5: return
				if card.get("junk", false): _done(false)
				elif _slab(0).has_point(e.position): _done(true)
				elif _slab(1).has_point(e.position): _done(false)
	else: hold_ = false

# ---------------------------------------------------------------- drawing
func _draw() -> void:
	var s := size; UI.bar(self, Rect2(s.x - 160, 14, 146, 54), Color(0, 0, 0, .9), 1, UI.ACID, .26); draw_string(UI.F_TITLE, Vector2(s.x - 160, 50), "PACK UP", HORIZONTAL_ALIGNMENT_CENTER, 146, 25, UI.PAPER)
	UI.bar(self, Rect2(26, 18, 330, 62), Color(0, 0, 0, .9), 1, UI.ACID, .2); draw_string(UI.F_TITLE, Vector2(50, 47), "FISHING  %d" % G.lvl("fishing"), HORIZONTAL_ALIGNMENT_LEFT, -1, 25, UI.PAPER); draw_string(UI.F_BODY, Vector2(50, 69), "%s off the %s. %d in the bag" % ["%02d:%02d" % [int(G.h()), int(G.s.min) % 60], spot[2] if not spot.is_empty() else "quay", mine().size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("a9dbe3"))
	for r in rings: r[1] += get_process_delta_time(); if r[1] < 1.1 and not w.cam.is_position_behind(r[0]): var c := w.cam.unproject_position(r[0]); var k: float = r[1] / 1.1; draw_set_transform(c, 0, Vector2(1, .34)); draw_arc(Vector2.ZERO, 8 + k * 46, 0, TAU, 28, Color(1, 1, 1, (1.0 - k) * .7), 2.4, true); draw_set_transform(Vector2.ZERO)
	if word_t > 0.0 and word != "": var big := st == "bite"; var fs := 54 if big else 26; var tw := UI.F_TITLE.get_string_size(word, 0, -1, fs).x; var c := Vector2(s.x * .5, s.y * (.30 if big else .20)); UI.bar(self, Rect2(c.x - tw * .5 - 26, c.y - fs * .9, tw + 52, fs * 1.35), Color(0, 0, 0, .88 * minf(1.0, word_t * 3.0)), 1, Color(word_c, minf(1.0, word_t * 3.0)), .2); draw_string(UI.F_TITLE, Vector2(c.x - tw * .5, c.y + fs * .12), word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(word_c, minf(1.0, word_t * 3.0)))
	if st == "card": _card(); return
	if st == "cast": return
	var B := _big(); var R := 84.0; var lab: String = {ready = "CAST", cast = "", wait = "WAIT", bite = "STRIKE", fight = "REEL"}.get(st, ""); var hot := st == "bite" or hold_; draw_circle(B, R, Color(0, 0, 0, .78), true, -1, true); if hot: draw_circle(B, R - 8, Color(UI.ACID, .9), true, -1, true)
	draw_arc(B, R, 0, TAU, 56, UI.PAPER if st != "bite" else UI.ACID, 4.0, true); draw_string(UI.F_TITLE, B + Vector2(-R, 11), lab, HORIZONTAL_ALIGNMENT_CENTER, R * 2, 31, UI.INK if hot else (UI.PAPER if st != "wait" else UI.MUTE))
	if st == "fight": # the line's strain round the button, how far out it is beside it
		draw_arc(B, R + 17, -PI * 1.25, PI * .25, 60, Color(0, 0, 0, .7), 17.0, true); var c := Color("5fe0b0").lerp(Color("ffd23f"), smoothstep(.3, .6, strain)).lerp(UI.CORAL, smoothstep(.62, .85, strain)); draw_arc(B, R + 17, -PI * 1.25, -PI * 1.25 + PI * 1.5 * clampf(strain, .01, 1.0), 60, c, 11.0, true)
		if running: draw_string(UI.F_TITLE, B + Vector2(-R - 40, -R - 40), "IT'S RUNNING", HORIZONTAL_ALIGNMENT_CENTER, (R + 40) * 2, 24, UI.CORAL)
		UI.bar(self, Rect2(B.x - 330, B.y + 30, 190, 48), Color(0, 0, 0, .85), 1, c, .2); draw_string(UI.F_TITLE, Vector2(B.x - 330, B.y + 63), "%.1f m out" % far, HORIZONTAL_ALIGNMENT_CENTER, 190, 25, UI.PAPER)
func _card() -> void:
	var W := minf(size.x - 60, 620.0); var y := size.y - 400 if not card.get("junk", false) else size.y - 210; var k := smoothstep(0.0, .3, t); var x := 40.0 - (1.0 - k) * 80.0; var junk: bool = card.get("junk", false)
	UI.bar(self, Rect2(x - 12, y, W + 26, 282 if not junk else 116), Color(0, 0, 0, .90 * k), 1, UI.ACID, .06)
	if junk: draw_string(UI.F_TITLE, Vector2(x + 22, y + 46), card.nm.to_upper(), 0, -1, 34, UI.PAPER); draw_string(UI.F_BODY, Vector2(x + 22, y + 78), card.sub, 0, -1, 20, Color("c4d8e6")); draw_string(UI.F_BOLD, Vector2(x + 22, y + 104), "Tap to go on", 0, -1, 16, UI.ACID); return
	draw_string(UI.F_TITLE, Vector2(x + 22, y + 44), card.nm.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, W - 180, 34, UI.PAPER); draw_string(UI.F_TITLE, Vector2(x + W - 170, y + 44), grade(card.kg), HORIZONTAL_ALIGNMENT_RIGHT, 160, 32, UI.ACID)
	art(self, Vector2(x + W * .5, y + 142), W * .66 * clampf(.62 + card.kg * .06, .62, 1.0), card.id)
	draw_string(UI.F_BODY, Vector2(x + 22, y + 238), card.sub, HORIZONTAL_ALIGNMENT_LEFT, W - 40, 19, Color("c4d8e6"))
	var tg: String = "UNDERSIZED. THE LAW SAYS PUT IT BACK" if card.small else ("%s   WORTH ABOUT %s" % [card.tag, G.gbp(worth([card.id, card.kg, G.s.day]))]).strip_edges(); draw_string(UI.F_BOLD, Vector2(x + 22, y + 264), tg, HORIZONTAL_ALIGNMENT_LEFT, W - 40, 18, UI.CORAL if card.small else UI.ACID)
	for i in 2: var r := _slab(i); UI.bar(self, r, Color(0, 0, 0, .92), 1, UI.ACID, .22); draw_string(UI.F_TITLE, Vector2(r.position.x, r.position.y + 44), ["KEEP IT", "PUT IT BACK"][i], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 29, UI.PAPER)
## A fish on paper: inked outline, two tones, its own markings. L is nose to tail.
static func art(ci: CanvasItem, c: Vector2, L: float, k: String, a := 1.0) -> void:
	var e: Array = SEA[k]; var D: float = L * e[10]; var bk := Color(e[7], a); var bl := Color(e[8], a); var ink := Color(UI.INK, a); var pt := func(x: float, y: float) -> Vector2: return c + Vector2(x * L, y)
	var pat: String = e[9]
	if pat == "crab":
		var R := L * .20
		for s: float in [-1.0, 1.0]:
			for i in 4: var q := Vector2(s * R * .9, R * (-.1 + i * .22)); ci.draw_polyline(PackedVector2Array([c + q, c + q + Vector2(s * R * .75, -R * .30 + i * R * .10), c + q + Vector2(s * R * 1.15, R * .45 + i * R * .08)]), bk.darkened(.15), R * .15, true)
			ci.draw_polyline(PackedVector2Array([c + Vector2(s * R, -R * .2), c + Vector2(s * R * 1.6, -R * .6), c + Vector2(s * R * 1.35, -R * 1.1)]), bk, R * .24, true); ci.draw_circle(c + Vector2(s * R * 1.25, -R * 1.2), R * .30, bk, true, -1, true); ci.draw_colored_polygon(PackedVector2Array([c + Vector2(s * R * 1.25, -R * 1.2), c + Vector2(s * R * 1.05, -R * 1.62), c + Vector2(s * R * 1.42, -R * 1.62)]), Color(UI.INK, a))
		ci.draw_set_transform(c, 0, Vector2(1.25, .85)); ci.draw_circle(Vector2.ZERO, R * 1.04, ink, true, -1, true); ci.draw_circle(Vector2.ZERO, R * .97, bk, true, -1, true); ci.draw_circle(Vector2(0, -R * .2), R * .66, bk.lightened(.14), true, -1, true); ci.draw_set_transform(Vector2.ZERO); for s: float in [-1.0, 1.0]: ci.draw_circle(c + Vector2(s * R * .32, -R * .86), R * .13, ink, true, -1, true); ci.draw_circle(c + Vector2(s * R * .30, -R * .89), R * .05, Color(1, 1, 1, a), true, -1, true)
		return
	if a < 1.0: bk = Color("1c3a4a"); bl = bk; ink = bk # not caught yet: only its shape
	var top := PackedVector2Array(); var bot := PackedVector2Array(); var n := 30; var eel := pat == "eel" or pat == "needle"; var flat := pat == "flat"
	var prof := func(x: float) -> float: return (pow(sin(PI * pow(x, .72)), .75) if not eel else pow(sin(PI * clampf(x * .94 + .06, 0, 1)), .35) * (1.0 - x * .45) * (.3 + .7 * smoothstep(0.0, .09, x))) * (1.0 - .82 * smoothstep(.62, .98, x) if not eel else 1.0) + .10 * smoothstep(.7, 1.0, x)
	var wv := func(x: float) -> float: return sin(x * 6.0) * L * .05 if pat == "eel" else 0.0
	for i in n + 1: var x := float(i) / n; var h: float = maxf(.012 * L / maxf(D, 1.0), prof.call(x)) * D * .5; top.append(pt.call(x - .5, -h * (1.05 if not flat else 1.0) + wv.call(x))); bot.append(pt.call(x - .5, h * .95 + wv.call(x)))
	var fin := bk.darkened(.18)
	var F := func(l: Array) -> void: var P := PackedVector2Array(l); ci.draw_colored_polygon(P, fin); P.append(P[0]); ci.draw_polyline(P, ink, 2.4, true)
	if not eel: F.call([pt.call(.47, -D * .03), pt.call(.62, -D * .52 if not flat else -D * .22), pt.call(.575, 0), pt.call(.62, D * .52 if not flat else D * .22), pt.call(.47, D * .03)])
	elif pat == "needle": F.call([pt.call(.48, 0), pt.call(.58, -D * .9), pt.call(.54, 0), pt.call(.58, D * .9)]); ci.draw_line(pt.call(-.48, D * .02), pt.call(-.68, D * .16), ink, D * .22, true)
	if flat: for s: float in [-1.0, 1.0]: F.call([pt.call(-.34, s * D * .36), pt.call(-.05, s * D * .62), pt.call(.22, s * D * .50), pt.call(.42, s * D * .08), pt.call(.0, s * D * .40)])
	elif pat == "eel": F.call([top[8], top[14] + Vector2(0, -D * .36), top[20] + Vector2(0, -D * .40), top[26] + Vector2(0, -D * .30), top[30], top[20], top[14]])
	elif pat != "needle":
		var tall := 1.0 if k != "dory" else 1.5; F.call([pt.call(-.16, -D * .46), pt.call(-.10, -D * (.50 + .22 * tall)), pt.call(.02, -D * (.48 + .16 * tall)), pt.call(.08, -D * .40)]); F.call([pt.call(.12, -D * .34), pt.call(.17, -D * .56), pt.call(.27, -D * .22)]); F.call([pt.call(.10, D * .34), pt.call(.16, D * .56), pt.call(.27, D * .20)]); F.call([pt.call(-.20, D * .42), pt.call(-.12, D * .68), pt.call(-.06, D * .42)])
	var body := top.duplicate(); var rb := bot.duplicate(); rb.reverse(); body.append_array(rb); _strip(ci, top, bot, bk)
	if not flat: # pale underneath
		var mid := PackedVector2Array(); for i in n + 1: mid.append(top[i].lerp(bot[i], .52 + .05 * sin(i * .5)))
		_strip(ci, mid, bot, bl)
	if a < 1.0: return
	match pat:
		"bars": for i in range(5, 25, 2): ci.draw_polyline(PackedVector2Array([top[i], top[i].lerp(bot[i], .22) + Vector2(L * .012, 0), top[i].lerp(bot[i], .44)]), Color("16323c", a), L * .012, true)
		"bands": for i in [8, 13, 18, 23]: ci.draw_line(top[i], top[i].lerp(bot[i], .72), Color(bk.darkened(.30), .7 * a), L * .034, true)
		"lines":
			for j in 4:
				var P := PackedVector2Array(); for i in range(5, 28): P.append(top[i].lerp(bot[i], .20 + j * .10))
				ci.draw_polyline(P, Color(bk.darkened(.35), .65 * a), 2.0, true)
		"line":
			var P := PackedVector2Array(); for i in range(5, 29): P.append(top[i].lerp(bot[i], .40 - .14 * sin(clampf((i - 5) / 11.0, 0, 1) * PI)))
			ci.draw_polyline(P, Color(bk.darkened(.4), a), 3.0, true)
		"spots", "specks", "flat":
			var r := RandomNumberGenerator.new(); r.seed = hash(k); var big := .017 if pat == "spots" else (.024 if flat else .008)
			for i in 34 if pat != "flat" else 20: var j := r.randi_range(6, 25); ci.draw_circle(top[j].lerp(bot[j], r.randf_range(.10, .50 if pat != "flat" else .90)), L * big * r.randf_range(.6, 1.1), bl if pat != "specks" else bk.darkened(.4), true, -1, true)
		"eye": var m := top[15].lerp(bot[15], .46); ci.draw_circle(m, D * .13, Color(bl, a), true, -1, true); ci.draw_circle(m, D * .10, ink, true, -1, true)
	var hl := PackedVector2Array(); for i in range(4, 24): hl.append(top[i].lerp(bot[i], .10))
	ci.draw_polyline(hl, Color(1, 1, 1, .34 * a), maxf(2.0, L * .008), true)
	var gi := PackedVector2Array(); for i in 9: var u := i / 8.0; gi.append(top[6].lerp(bot[6], .16 + .66 * u) + Vector2(sin(u * PI) * L * .022, 0))
	ci.draw_polyline(gi, Color(ink, .75 * a), 2.6, true)
	if not eel: ci.draw_colored_polygon(PackedVector2Array([top[8].lerp(bot[8], .52), top[13].lerp(bot[13], .46), top[12].lerp(bot[12], .76)]), Color(fin, .85 * a))
	body.append(body[0]); ci.draw_polyline(body, ink, 3.4, true)
	var ey: Vector2 = top[3].lerp(bot[3], .34); var er := maxf(4.0, L * (.020 if not eel else .012)); ci.draw_circle(ey, er * 1.35, ink, true, -1, true); ci.draw_circle(ey, er, Color("f3e9c0", a), true, -1, true); ci.draw_circle(ey, er * .58, ink, true, -1, true); ci.draw_circle(ey + Vector2(-er * .3, -er * .35), er * .26, Color(1, 1, 1, a), true, -1, true)
	ci.draw_line(top[0].lerp(bot[0], .7), top[2].lerp(bot[2], .66), ink, 2.6, true)
static func _strip(ci: CanvasItem, a: PackedVector2Array, b: PackedVector2Array, col: Color) -> void: ## filled between two lines, whatever shape they make
	var cs := PackedColorArray([col, col, col])
	for i in a.size() - 1: ci.draw_primitive(PackedVector2Array([a[i], a[i + 1], b[i]]), cs, PackedVector2Array()); ci.draw_primitive(PackedVector2Array([a[i + 1], b[i + 1], b[i]]), cs, PackedVector2Array())
## The same fish to hang on the line
static func model(k: String, L: float) -> ArrayMesh:
	var e: Array = SEA[k]; var m := MK.new(); var bk := Color(e[7]); var bl := Color(e[8]); var D: float = L * e[10]
	if e[9] == "crab":
		m.ball(Vector3(0, -.06, 0), Vector3(.075, .022, .055), bk, 12, 6)
		for s: float in [-1.0, 1.0]:
			m.ball(Vector3(s * .09, -.05, .05), Vector3(.022, .016, .026), bk.lightened(.1), 8, 5); for i in 4: m.cyl(Vector3(s * .06, -.06, -.03 + i * .022), Vector3(s * .13, -.09, -.05 + i * .032), .006, .004, 5, bk.darkened(.1))
		return m.commit(Mats.toon(.0035))
	var pat: String = e[9]; var n := 26; var rings := []; var eel := pat == "eel" or pat == "needle"; var wide := .30 if pat == "flat" else (.36 if D > L * .5 else .56); var dk := bk.darkened(.38)
	var prof := func(x: float) -> float: return maxf(.02, (pow(sin(PI * pow(x, .72)), .75) if not eel else pow(sin(PI * clampf(x * .94 + .06, 0, 1)), .35) * (1.0 - x * .45) * (.3 + .7 * smoothstep(0.0, .09, x))) * (1.0 - .84 * smoothstep(.60, .96, x) if not eel else 1.0) + .10 * smoothstep(.7, 1.0, x))
	for i in n + 1: var a := 1.0 - float(i) / n; var h: float = prof.call(a) * D * .5; rings.append({c = Vector3(0, -a * L * .90, 0), rx = maxf(.002, h * wide), rz = maxf(.002, h)}) # hung by the mouth, so it runs straight down
	var rr := RandomNumberGenerator.new(); rr.seed = hash(k); var fleck := []; for i in 40: fleck.append(Vector2i(rr.randi_range(4, n - 4), rr.randi_range(9, 21)))
	m.loft(rings, 18, func(i: int, j: int) -> Color:
		var up := -sin(TAU * (j + .5) / 18.0) # 1 along the back, -1 along the belly
		if pat == "flat": return bl if fleck.has(Vector2i(i, j)) else (bk if cos(TAU * (j + .5) / 18.0) > 0.0 else Color("efe6d6"))
		if up < -.18: return bl
		match pat:
			"bars": if up > .1 and i % 3 == 0 and i > 6: return Color("16323c")
			"bands": if up > -.1 and i % 5 < 2 and i > 5: return bk.darkened(.22)
			"line", "lines": if absf(up - .28) < .14: return dk
			"spots", "specks": if fleck.has(Vector2i(i, j)): return dk if pat == "specks" else bl
		return bk)
	var fin := func(a: Vector3, b: Vector3, c: Vector3) -> void: m.tri(a, b, c, dk); m.tri(a, c, b, dk)
	var ty := -L * .88; if not eel: for s: float in [-1.0, 1.0]: fin.call(Vector3(0, ty, 0), Vector3(0, ty - L * .15, s * D * .42), Vector3(0, ty - L * .07, 0))
	if not eel: fin.call(Vector3(0, -L * .30, -D * .44), Vector3(0, -L * .44, -D * .72), Vector3(0, -L * .56, -D * .34)); fin.call(Vector3(0, -L * .56, D * .32), Vector3(0, -L * .68, D * .56), Vector3(0, -L * .72, D * .16)); fin.call(Vector3(0, -L * .28, D * .42), Vector3(0, -L * .40, D * .62), Vector3(0, -L * .42, D * .40))
	for s: float in [-1.0, 1.0]:
		var ew: float = prof.call(.10) * D * .5; m.ball(Vector3(s * ew * wide * .86, -L * .09, -ew * .30), Vector3(.0035, L * .016, L * .016), Color("f3e9c0"), 8, 5); m.ball(Vector3(s * (ew * wide * .86 + .003), -L * .09, -ew * .30), Vector3(.0025, L * .009, L * .009), Color("15151f"), 7, 4)
		if not eel: var fw: float = prof.call(.27) * D * .5 * wide; fin.call(Vector3(s * fw * 1.02, -L * .25, D * .04), Vector3(s * (fw * 1.2 + .01), -L * .38, D * .02), Vector3(s * fw * 1.02, -L * .33, D * .17))
	return m.commit(Mats.toon(.0025))

# ---------------------------------------------------------------- what to do with them
static func bag() -> void:
	while true:
		var l := mine(); if l.is_empty(): return
		var it := l.map(func(q): return {t = SEA[q[0]][0], right = grade(q[1]), sub = ["Caught today", "Yesterday's", "Two days old. Cook it or lose it", "The bag has started to smell"][clampi(int(G.s.day) - int(q[2]), 0, 3)] + ". Worth about %s" % G.gbp(worth(q))})
		it.append({t = "FILLET THE LOT FOR THE FRIDGE", sub = "Ready to cook at home", col = UI.TEAL})
		var i := await UI.menu("The cool bag", it, {hue = UI.BLUE, sub = "%d fish, about %s for the lot. The chandlery and the chippy both buy" % [l.size(), G.gbp(total())]}); if i < 0: return
		if i == l.size(): fillet(); return
static func fillet() -> void:
	var n := 0; for q in mine(): if q[0] != "crab" and int(G.s.day) - int(q[2]) < 3: n += maxi(1, int(float(q[1]) / .45))
	G.s["catch"] = []; if n > 0: Pantry.give({fish = n}); G.add_xp("cooking", 8 * mini(n, 10)); UI.toast("%d fillets, wrapped and in the fridge" % n, UI.TEAL)
static func sell(who: String) -> void:
	var l := mine(); if l.is_empty(): await UI.talk(who, ["Bring me something with fins and we'll talk. Kept cold, mind.", "There's always somebody on the pier who'll show you how."]); return
	var bad := l.filter(func(q): return small(q[0], q[1])).size(); var a := snappedf(total() * (.85 + minf(.25, G.lvl("charisma") * .005)) * Perk.w("fs_trade", 1.15), .1)
	var i := await UI.talk(who, ["%d fish. %s for the lot, cash." % [l.size(), G.gbp(a)] if bad == 0 else "%d of these want putting back. I never saw them. %s for the rest." % [bad, G.gbp(a)]], {choices = ["Done.", "I'll hang on to them."]})
	if i == 0: G.s["catch"] = []; G.earn(a); G.add_xp("business", 12); Au.play("notes"); UI.toast("Sold the catch. %s" % G.gbp(a), UI.TEAL)
## Every kind there is, and your best of each
class Book extends Control:
	signal done
	func _draw() -> void:
		var s := size; var b: Dictionary = G.s.get("fishbook", {}); var ks: Array = Angling.SEA.keys(); var cols := 5 if s.x / s.y > 1.35 else 3; var m := 40.0; var W := (s.x - m * 2) / cols; var rows := ceili(float(ks.size()) / cols); var H := (s.y - 150.0) / rows
		for i in ks.size():
			var r := Rect2(m + (i % cols) * W, 130 + (i / cols) * H, W - 12, H - 12); var has: bool = b.has(ks[i]); var e: Array = Angling.SEA[ks[i]]; UI.bar(self, r, Color(0, 0, 0, .82), 1, UI.ACID if has else Color(UI.MUTE, .5), .06)
			Angling.art(self, r.position + Vector2(r.size.x * .5, r.size.y * .42), minf(r.size.x * .62, r.size.y * 1.05), ks[i], 1.0 if has else .16)
			draw_string(UI.F_BOLD, r.position + Vector2(14, r.size.y - 30), e[0] if has else "Fishing level %d" % e[1], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 24, 18, UI.PAPER if has else UI.MUTE); draw_string(UI.F_BODY, r.position + Vector2(14, r.size.y - 11), "Best %s, %d caught" % [Angling.grade(b[ks[i]][1]), b[ks[i]][0]] if has else "Not landed yet", HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 24, 15, Color("a9dbe3") if has else UI.MUTE)
static func book() -> void:
	if not UI.auto.is_empty(): UI.auto.pop_front(); return
	var root := Control.new(); UI._open(root); var bd := UI.Backdrop.new(); bd.set_anchors_preset(Control.PRESET_FULL_RECT); bd.title = "Fish book"; bd.sub = "%d of %d landed" % [G.s.get("fishbook", {}).size(), SEA.size()]; bd.hue = UI.BLUE; root.add_child(bd)
	var k := Book.new(); k.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(k); UI._back(root, func(): k.done.emit()); await k.done; UI._close(root)
