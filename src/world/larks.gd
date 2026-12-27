class_name Larks
extends Control
## Things to do for the fun of it: seafront telescopes, the helter skelter, shooting hoops, the puppet show, and what is pinned to the noticeboards.

static func run(w: World, a: String, q) -> void:
	match a:
		"slide": await slide(w, q)
		"show": await show_(w, q)
		"board": await board(w, q)
		"hoop": await session(w, "hoop", q)
		"scope": await session(w, "scope", q)

# ---------------------------------------------------------------- the helter skelter
static func rail(t: float) -> Vector3: var y := .45 + 8.5 * t; var a := -PI * .5 - t * 5.0 * PI; var r := 2.0 - .115 * y + .36; return Vector3(cos(a) * r, y, sin(a) * r)
static func slide(w: World, q: Array) -> void:
	if not G.pay(2.0): Au.play("no"); return
	var p := w.player; var x: Transform3D = q[1]; Au.play("till"); p.collision_layer = 0; p.collision_mask = 0; p.velocity = Vector3.ZERO; p.h.flex.stop(); p.h.flex.feet = false; p.h.play("sit"); G.advance(8)
	var put := func(k: float) -> void:
		var o := rail(k); var g: Vector3 = x * o; var n: Vector3 = x * rail(maxf(0.0, k - .02)); if k < .02: n = g + (g - x * rail(.02))
		p.global_position = g - Vector3(0, .40, 0); p.rotation.y = atan2(-(n.x - g.x), -(n.z - g.z)); var out := (g - Vector3(x.origin.x, g.y, x.origin.z)).normalized(); var side := out.cross(Vector3.UP)
		var e := g + out * 5.6 + side * 1.6 + Vector3(0, 1.5, 0); e.y = maxf(e.y, x.origin.y + 1.2); w.cam_over = [Transform3D(Basis(), e).looking_at(g + Vector3(0, .45, 0)), 58.0]
	put.call(1.0); w.cam.global_transform = w.cam_over[0]; await CarDoor.over(w, .9, func(_k): put.call(1.0)); Au.play("slide", .8); p.h.express("joy")
	await CarDoor.over(w, 4.6, func(k): put.call(1.0 - pow(k, 1.45)))
	var end: Vector3 = x * Vector3(-.9, 0, -5.0); end.y = Town.height(end.x, end.z); p.h.play("idle"); p.global_position = end; w.cam_yaw = p.rotation.y; w.cam_over = null; p.collision_layer = 2; p.collision_mask = 5
	Au.play("good"); G.s.needs.social = minf(100, G.s.needs.social + 5); G.s.needs.energy = maxf(0, G.s.needs.energy - 2); UI.toast(["Nine metres up and round in under five seconds.", "You are far too old for this. Again?", "Sand everywhere. Worth it."].pick_random(), UI.TEAL); await Settle._hold(w, .7); p.h.express("rest")

# ---------------------------------------------------------------- the puppet show
const SHOWS := [["The Baker, the Gull and the Last Hot Pasty", "The gull wins. The gull always wins. The back row is on its feet."], ["Old Nick Visits Portland", "He leaves on the first bus. Nobody will tell him why."], ["The Mermaid Who Wanted a Mortgage", "She has the deposit. The bank puppet has a very small hat."], ["Crocodile for Mayor", "He gets in. There's a cheer you can hear from the pier."]]
static func show_(w: World, q: Array) -> void:
	var s: Array = SHOWS[posmod(hash([int(G.s.day), int(G.h()) / 2]), SHOWS.size())]; await Touch._face(w, q[1].origin); w.player.h.play("listen"); await UI.pass_time("Today: " + s[0], 20, {social = 6.0, energy = 2.0}); w.player.h.play("cheer"); Au.play("good")
	var i := await UI.talk("PUPPETEER", [s[1], "Bless you, you've been a lovely crowd. Hat's going round."], {choices = ["A pound in the hat", "A fiver", "Clap very loudly"]})
	if i == 0 and G.pay(1.0): G.add_xp("charisma", 6)
	elif i == 1 and G.pay(5.0): G.add_xp("charisma", 18); UI.toast("The crocodile takes a bow, just for you", UI.TEAL)
	w.player.h.play("idle")

# ---------------------------------------------------------------- a noticeboard
# title, small print, minutes, pay, skill, xp, energy. No minutes: only something to read
const NOTES := [
	["SHIFTING CHAIRS, CHURCH HALL", "Two hundred of them. Bring gloves", 90, 22.0, "strength", 30, -12.0], ["DOG NEEDS WALKING", "Answers to Biscuit. Pulls", 45, 12.0, "fitness", 24, -7.0], ["LEAFLETS TO DELIVER", "Four streets, mind the letterboxes", 80, 18.0, "fitness", 20, -9.0], ["HELP WITH A COMPUTER", "It was working until my grandson touched it", 40, 15.0, "tech", 30, -3.0],
	["GUTTERS CLEARING", "Ladder provided. Nerve is not", 70, 26.0, "repair", 34, -10.0], ["READER WANTED", "An hour of the paper, out loud, slowly", 60, 11.0, "charisma", 26, -2.0], ["STALL MINDER", "Jam, mostly", 90, 17.0, "retail", 34, -6.0], ["BOAT TO SCRAPE", "Barnacles. All of them", 100, 30.0, "repair", 36, -14.0],
	["LOST: TABBY CAT", "Name of Admiral. £25 for news. Look twice at every cat", 0, 0.0, "", 0, 0.0], ["YOGA ON THE SANDS", "Mornings, weather allowing. Bring a towel", 0, 0.0, "", 0, 0.0], ["FOUND: ONE CRUTCH", "How did you get home?", 0, 0.0, "", 0, 0.0], ["CHOIR NEEDS TENORS", "Or anybody", 0, 0.0, "", 0, 0.0], ["PLEASE STOP FEEDING GERALD", "He is a gull. He has had enough", 0, 0.0, "", 0, 0.0], ["PUB QUIZ, THE HARBOUR INN", "Phones on the table, face down, we're watching", 0, 0.0, "", 0, 0.0], ["WHO KEEPS MOVING THE BENCH?", "We know it's you, Clive", 0, 0.0, "", 0, 0.0], ["PIANO, FREE", "Third floor. No lift. Hence free", 0, 0.0, "", 0, 0.0]]
static func pinned(q: Array) -> Array: ## what is up today
	var r := RandomNumberGenerator.new(); r.seed = hash([Touch._id(q), int(G.s.day)]); var o := []; var jobs := range(0, 8); var rest := range(8, NOTES.size())
	for i in 2: o.append(jobs.pop_at(r.randi() % jobs.size()))
	for i in 3: o.append(rest.pop_at(r.randi() % rest.size()))
	return o
static func board(w: World, q: Array) -> void:
	await Touch._face(w, q[1].origin); w.player.h.play("listen"); if not G.s.has("bins"): G.s.bins = {}
	while true:
		var ids := pinned(q); var it := []
		for n in ids: var e: Array = NOTES[n]; var gone := int(G.s.bins.get("n%d" % n, -1)) == int(G.s.day); it.append({t = e[0], sub = "Done today" if gone else e[1], right = G.gbp(e[3]) if e[3] > 0.0 else "", off = gone})
		var i := await UI.menu("Noticeboard", it, {hue = UI.TEAL, w = .6, sub = "Paper, drawing pins, and one very old poster."}); if i < 0: break
		var e: Array = NOTES[ids[i]]; if it[i].off: continue
		if e[2] == 0:
			if ids[i] == 8: G.s.flags.lostcat = int(G.s.day); UI.toast("Admiral. Tabby. Fuss every cat you meet", UI.TEAL)
			else: G.s.needs.social = minf(100, G.s.needs.social + 1); UI.toast("You read it twice", UI.MUTE)
			continue
		if G.s.needs.energy < 15: UI.toast("Too tired for that today", UI.CORAL); continue
		G.s.bins["n%d" % ids[i]] = int(G.s.day); await UI.pass_time("%s. %s." % [(e[0] as String).capitalize(), e[1]], e[2], {energy = e[6], social = 4.0, hygiene = -3.0}); G.earn(e[3]); G.add_xp(e[4], e[5]); Au.play("cash"); UI.toast("Cash in hand. %s" % G.gbp(e[3]), UI.TEAL); break
	w.player.h.play("idle")
static func cat() -> void: ## every cat you fuss might be the one on the poster
	if int(G.s.flags.get("lostcat", -9)) < int(G.s.day) - 3 or not G.s.flags.has("lostcat"): return
	if randf() < .34: G.s.flags.erase("lostcat"); G.earn(25.0); G.add_xp("charisma", 20); Au.play("level"); UI.toast("It's Admiral! He's walked home beside you. £25 and a cup of tea", UI.ACID)
	else: UI.toast("Not Admiral. A lovely cat, though", UI.MUTE)

# ---------------------------------------------------------------- things with a screen of their own
var w: World; var kind := ""; var q := []; var quit := false; var t := 0.0; var st := "aim"; var word := ""; var word_t := 0.0; var word_c := UI.TEAL
static func session(world: World, k: String, at: Array) -> void:
	if k == "scope" and not G.pay(1.0): Au.play("no"); return
	if not UI.auto.is_empty(): var s = UI.auto.pop_front(); G.advance(10); G.add_xp("fitness" if k == "hoop" else "academics", 10 + int(20 * float(s))); return
	var a := Larks.new(); a.w = world; a.kind = k; a.q = at; a.mouse_filter = Control.MOUSE_FILTER_STOP; UI._open(a); UI.pad.reset()
	if k == "hoop": await a._court()
	else: a._look()
	while not a.quit and not world.player.dead:
		await world.get_tree().process_frame; var d := minf(world.get_process_delta_time(), .05); a.t += d; a.word_t -= d; world._crowd(d); world._traffic(d); world.dn.follow(d, G.h(), world.player.global_position); world.gulls.fly(d, world.player.global_position, not G.is_night(), Vector3.RIGHT)
		if k == "hoop": a._hoop(d); world._camera(d)
		else: a._scope(d)
		a.queue_redraw()
	world.cam_over = null; world.player.visible = true; world.player.h.play("idle"); if a.ball: a.ball.queue_free()
	if k == "hoop": G.advance(12); G.add_xp("fitness", 8 + a.hits * 7); G.s.needs.energy = maxf(0, G.s.needs.energy - 4); G.s.needs.social = minf(100, G.s.needs.social + 2)
	else: G.advance(5)
	UI._close(a)
func say(x: String, c := UI.TEAL) -> void: word = x; word_c = c; word_t = 1.5

# ---------------------------------------------------------------- hoops
const SHOTS := 8
var ball: MeshInstance3D; var hits := 0; var shot := 0; var run_ := 0; var pow_ := 0.0; var err := 0.0; var from := Vector3.ZERO; var to := Vector3.ZERO; var spin := 0.0
func rim() -> Vector3: return q[1] * Vector3(0, 3.02, -.28)
func _court() -> void:
	var p := w.player; var a: float = [0.0, -.62, .62, .28][shot % 4]; var g: Vector3 = q[1] * (Vector3(0, 0, -.28) + Vector3(sin(a), 0, -cos(a)) * 4.4); g.y = Town.height(g.x, g.z) if absf(p.global_position.y - Town.height(g.x, g.z)) < 1.0 else p.global_position.y
	if ball == null: var m := MK.new(); m.ball(Vector3.ZERO, Vector3.ONE * .122, Color("d9763a"), 14, 9); m.cyl(Vector3(0, -.004, 0), Vector3(0, .004, 0), .1235, .1235, 14, Color("26282b")); m.cyl(Vector3(-.004, 0, 0), Vector3(.004, 0, 0), .1235, .1235, 14, Color("26282b")); ball = MeshInstance3D.new(); ball.mesh = m.commit(Mats.toon(.003)); ball.visible = false; w.add_child(ball)
	await w.steps(g, clampf(p.global_position.distance_to(g) / 2.6, .1, 1.3)); var r := rim(); await Settle._turn(w, atan2(-(r.x - g.x), -(r.z - g.z)), .2)
	var f := (r - g) * Vector3(1, 0, 1); f = f.normalized(); var s := f.cross(Vector3.UP); w.cam_over = [Transform3D(Basis(), g - f * 2.7 + s * .95 + Vector3(0, 1.75, 0)).looking_at(g + f * 2.6 + Vector3(0, 2.05, 0)), 56.0]; st = "aim"; t = 0.0; ball.visible = true; p.h.play("holdball")
func _hands() -> Vector3: var h := w.player.h; return h.skel.global_transform * ((h.skel.get_bone_global_pose(7).origin + h.skel.get_bone_global_pose(10).origin) * .5) + w.player.global_basis * Vector3(0, .03, -.10)
func sweet() -> float: return .10 + G.lvl("fitness") * .0015
func _hoop(d: float) -> void:
	match st:
		"aim": pow_ = .5 - .5 * cos(t * 2.9); ball.global_position = _hands()
		"wind": ball.global_position = _hands(); if t > .34: st = "fly"; t = 0.0; from = ball.global_position; Au.play("whoosh", 1.3, -12)
		"fly":
			var k := t / .95; var p := from.lerp(to, minf(k, 1.0)); p.y += sin(minf(k, 1.0) * PI) * 1.35; spin -= d * 7.0; ball.global_position = p; ball.rotation.x = spin
			if k >= 1.0:
				t = 0.0; shot += 1; var good := absf(err) <= sweet(); st = "in" if good else "out"; from = to
				if good: hits += 1; run_ += 1; Au.play("good" if run_ < 3 else "level", 1.0 + run_ * .05); say("IN" if run_ < 2 else "%d IN A ROW" % run_, UI.ACID)
				else: run_ = 0; Au.play("wood" if absf(err) < .3 else "back", 1.2); say("OFF THE RIM" if absf(err) < .3 else ("LONG" if err > 0.0 else "SHORT"), UI.CORAL)
		"in", "out":
			var r := rim(); var f := (r - w.player.global_position) * Vector3(1, 0, 1); f = f.normalized(); var y := from.y - 4.9 * t * t; var fl := w.player.global_position.y + .12; if st == "out": y += 1.6 * t
			ball.global_position = Vector3(from.x, maxf(fl, y), from.z) - (f * t * 1.9 if st == "out" else f * t * .3)
			if t > 1.15:
				if shot >= SHOTS: st = "done"; t = 0.0; ball.visible = false; w.player.h.play("cheer" if hits >= 5 else "idle"); var best: int = G.s.get("hoops", 0); G.s.hoops = maxi(best, hits); say("%d FROM %d" % [hits, SHOTS] + ("  YOUR BEST" if hits > best else ""), UI.ACID); word_t = 9.0
				else: st = "walk"; _court()
func _shoot() -> void: err = pow_ - .72; st = "wind"; t = 0.0; w.player.h.play("shoot", 1.0, true); var r := rim(); var f := (r - w.player.global_position) * Vector3(1, 0, 1); f = f.normalized(); to = r + f * (0.0 if absf(err) <= sweet() else signf(err) * clampf(absf(err) * 1.3, .24, 1.0)); Au.play("tick")

# ---------------------------------------------------------------- the telescope
var yaw := 0.0; var pitch := 0.0; var eye := Vector3.ZERO; var base := 0.0; var drag := false; var marks := []; var fresh := 0; var seen_t := 0.0; var on_ := ""
const LONG := 60.0
func _look() -> void:
	var x: Transform3D = q[1]; eye = x * Vector3(0, 1.52, -.20); var f := -x.basis.z.normalized(); base = atan2(-f.x, -f.z); w.player.visible = false; Au.play("till", 1.3, -8)
	var add := func(nm: String, p: Vector3) -> void: marks.append([nm, p])
	var px := Town.esp(-60); add.call("The end of the pier", Vector3(px + 172, 2.5, -60)); add.call("The pier lamps", Vector3(px + 70, 3.6, -60)); add.call("The Isle of Portland", Vector3(0, 22, 720)); add.call("The harbour mouth", Vector3(150, 1.5, 190))
	for k in Touch.at: for e in Touch.at[k]: if e[0] == "slide": add.call("The helter skelter", e[1].origin + Vector3(0, 6, 0))
	for b in w.town.boats if "boats" in w.town else []: add.call("A yacht at anchor", b)
	w.cam.global_position = eye
func _scope(_d: float) -> void:
	w.cam.global_transform = Transform3D(Basis(Vector3.UP, base + yaw) * Basis(Vector3.RIGHT, pitch + sin(t * .9) * .0012), eye); w.cam.fov = 8.5; w.cam_yaw = base + yaw; on_ = ""; var f := -w.cam.global_basis.z
	for m in marks: if (m[1] - eye).normalized().angle_to(f) < .034: on_ = m[0]
	if on_ == "": seen_t = 0.0
	else:
		seen_t += _d; if seen_t > .5 and not G.s.get("spots", {}).has(on_):
			if not G.s.has("spots"): G.s.spots = {}
			G.s.spots[on_] = 1; fresh += 1; G.add_xp("academics", 14); Au.play("good"); say("SPOTTED: " + on_, UI.ACID)
	if t > LONG: quit = true; Au.play("slam", 1.6, -8); UI.toast("Clunk. Your pound has run out.", UI.MUTE)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		drag = e.pressed; if not e.pressed: return
		if Rect2(size.x - 160, 14, 146, 54).has_point(e.position): Au.play("back"); quit = true; return
		if kind == "hoop":
			if st == "aim" and t > .25: _shoot()
			elif st == "done" and t > .6: quit = true
	elif e is InputEventMouseMotion and drag and kind == "scope": yaw = clampf(yaw - e.relative.x * .00042, -1.25, 1.25); pitch = clampf(pitch - e.relative.y * .00042, -.10, .16)
func _draw() -> void:
	var s := size
	if kind == "scope":
		var c := s * .5; var R := minf(s.x, s.y) * .47; draw_arc(c, R + 1000.0, 0, TAU, 120, Color("05070b"), 2000.0); for i in 10: draw_arc(c, R - i * 2.5, 0, TAU, 110, Color(.02, .03, .05, .42 - i * .04), 3.0, true)
		draw_arc(c, R + 5, 0, TAU, 120, Color("8a6a34"), 7.0, true); draw_arc(c, R + 10, 0, TAU, 120, Color("4f3b1c"), 4.0, true)
		draw_arc(c, R - 12, -PI * .5, -PI * .5 + TAU * (1.0 - t / LONG), 90, Color(UI.ACID, .8), 3.0, true)
		for v: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]: draw_line(c + v * R * .05, c + v * R * .11, Color(1, 1, 1, .55), 2.0, true)
		if on_ != "": var tw := UI.F_TITLE.get_string_size(on_, 0, -1, 26).x; UI.bar(self, Rect2(c.x - tw * .5 - 22, c.y + R * .62, tw + 44, 42), Color(0, 0, 0, .85), 1, UI.ACID, .2); draw_string(UI.F_TITLE, Vector2(c.x - tw * .5, c.y + R * .62 + 30), on_, 0, -1, 26, UI.PAPER)
		elif t < 5.0: draw_string(UI.F_BOLD, Vector2(0, c.y + R * .72), "Drag to look about", HORIZONTAL_ALIGNMENT_CENTER, s.x, 22, UI.PAPER)
	else:
		UI.bar(self, Rect2(26, 18, 300, 62), Color(0, 0, 0, .9), 1, UI.ACID, .2); draw_string(UI.F_TITLE, Vector2(50, 47), "HOOPS  %d IN" % hits, 0, -1, 25, UI.PAPER); for i in SHOTS: draw_circle(Vector2(58 + i * 24, 65), 6, UI.ACID if i < shot else UI.MUTE, i < shot, -1 if i < shot else 1.5, true)
		if st == "aim": # how hard: tap when the mark is in the band
			var H := minf(360.0, s.y * .5); var b := Rect2(s.x - 128, s.y * .5 - H * .5 + 40, 40, H); UI.bar(self, b.grow(8), Color(0, 0, 0, .85), 1, UI.ACID, .04); var y := func(v: float) -> float: return b.end.y - v * H
			draw_rect(Rect2(b.position.x, y.call(.72 + sweet()), 40, sweet() * 2.0 * H), Color("5fe0b0")); draw_rect(Rect2(b.position.x, y.call(.72 + sweet() * .3), 40, sweet() * .6 * H), Color("d9fff0")); var m: float = y.call(pow_); draw_colored_polygon(PackedVector2Array([Vector2(b.position.x - 6, m), Vector2(b.position.x - 32, m - 15), Vector2(b.position.x - 32, m + 15)]), UI.PAPER); draw_line(Vector2(b.position.x - 6, m), Vector2(b.end.x + 4, m), UI.INK, 6.0); draw_line(Vector2(b.position.x - 6, m), Vector2(b.end.x + 4, m), UI.PAPER, 3.0)
			draw_string(UI.F_TITLE, Vector2(b.position.x - 60, b.end.y + 44), "TAP TO SHOOT", HORIZONTAL_ALIGNMENT_CENTER, 160, 22, UI.PAPER)
	UI.bar(self, Rect2(s.x - 160, 14, 146, 54), Color(0, 0, 0, .9), 1, UI.ACID, .26); draw_string(UI.F_TITLE, Vector2(s.x - 160, 50), "DONE", HORIZONTAL_ALIGNMENT_CENTER, 146, 25, UI.PAPER)
	if word_t > 0.0 and word != "": var fs := 40; var tw := UI.F_TITLE.get_string_size(word, 0, -1, fs).x; var c := Vector2(s.x * .5, s.y * .24); var a := minf(1.0, word_t * 3.0); UI.bar(self, Rect2(c.x - tw * .5 - 26, c.y - 38, tw + 52, 56), Color(0, 0, 0, .88 * a), 1, Color(word_c, a), .2); draw_string(UI.F_TITLE, Vector2(c.x - tw * .5, c.y + 5), word, 0, -1, fs, Color(word_c, a))
