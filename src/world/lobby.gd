class_name Lobby
extends Interior
## The way in to Gull Court: street door, lobby, a flight up, a turn, and another flight to the first-floor landing.
## Drawn in tools/art/street/lobby.py. x -2.6..2.6, z -4.5..4.5, first floor at 3 m.
static var top := false # he is coming out of the flat, not in from the street
const UP := 3.0; const DADO := ["6f8f86", "3f5a55"]; const WALL := "d8d1bd"
var land: MeshInstance3D; var over: MeshInstance3D; var pane: MeshInstance3D; var lids: MeshInstance3D; var walls := []; var lift := 0.0; var hung := {} # things on a wall go when the wall does

func _part(n: String) -> MeshInstance3D: var mi := MeshInstance3D.new(); mi.mesh = Street.mesh("lobby", n); mi.material_override = mat; add_child(mi); return mi
func build(k: String, _tier := 0, _lay := [], _burgle := false, _who := -1) -> void:
	key = k; hi = 5.86; size = Vector2(5.2, 9.0); body = StaticBody3D.new(); body.collision_layer = 1; add_child(body); mat = Mats.named("street_in").duplicate(); mat.set_shader_parameter("signs", load("res://assets/street/boards.png")); mat.set_shader_parameter("foot", 1.0)
	plan = Plan.new(); plan.size = size; plan.rooms = [plan._room("hall", Rect2(-size * .5, size)), plan._room("landing", Rect2(-size * .5, size))]
	_part("low"); land = _part("land"); over = _part("top"); pane = _part("pane"); lids = _part("lights"); for q in ["left", "right", "door_a", "door_b", "door_c"]: hung[q] = _part(q)
	front = _part("door"); front.position = Vector3(-.52, 0, 4.5)
	_shellwalls(); _solid()
	for q: Array in [["2B", Vector3(2.535, 4.80, 2.75), -90, .16, "f0e2b0"], ["2A", Vector3(-2.535, 4.80, 2.75), 90, .16, "f0e2b0"], ["2C", Vector3(-1.35, 4.80, 4.435), 180, .16, "f0e2b0"], ["OUT OF ORDER", Vector3(2.505, 1.615, 1.73), -90, .050, "f4f0e2"], ["Still?", Vector3(2.505, 1.150, 1.85), -90, .060, "3a3a55"], ["GULL COURT RESIDENTS", Vector3(2.548, 1.96, 3.45), -90, .062, "39444c"], ["NO BALL GAMES. NO BIKES. NO.", Vector3(-1.35, 2.42, .645), 0, .085, "39444c"], ["METERS", Vector3(-1.72, 1.45, .665), 0, .05, "2c2c2c"], ["1", Vector3(1.3, 2.3, -4.40), 0, .5, "6f8f86"]]:
		var l := Label3D.new(); l.text = q[0]; l.font = UI.F_BOLD; l.font_size = 64; l.outline_size = 0; l.pixel_size = float(q[3]) / 46.0; l.modulate = Color(q[4]); l.position = q[1]; l.rotation.y = deg_to_rad(q[2]); l.double_sided = false; l.shaded = false; add_child(l)
		var on: String = "door_b" if q[0] == "2B" else ("door_a" if q[0] == "2A" else ("door_c" if q[0] == "2C" else ("right" if (q[1] as Vector3).x > 2.4 else "")))
		if on != "": l.reparent(hung[on], false)
	var night := G.is_night()
	for q: Array in [[Vector3(0, 2.3, 2.4), 5.0], [Vector3(0, 5.2, 2.0), 5.2], [Vector3(0, 4.2, -3.2), 4.6]]: var o := OmniLight3D.new(); o.position = q[0]; o.omni_range = q[1]; o.light_energy = .62 if night else .42; o.light_color = Color("fff0d2"); o.omni_attenuation = 1.1; add_child(o)
	pts = [{pos = Vector3(0, 0, 3.9), label = "LEAVE", act = "exit", r = 1.0, room = 0}, {pos = Vector3(2.0, UP, 2.75), label = "GO HOME" if G.s.home < 0 else "FLAT 2B", act = "flat", r = 1.0, room = 1},
		{pos = Vector3(-2.0, 0, 2.55), label = "CHECK THE POST", act = "lobby:post", r = .8, room = 0}, {pos = Vector3(2.0, 0, 1.75), label = "CALL THE LIFT", act = "lobby:lift", r = .8, room = 0}, {pos = Vector3(2.0, 0, 3.35), label = "READ THE NOTICES", act = "lobby:notice", r = .7, room = 0},
		{pos = Vector3(-2.0, UP, 2.75), label = "KNOCK AT 2A", act = "lobby:a", r = .8, room = 1}, {pos = Vector3(-1.35, UP, 3.95), label = "KNOCK AT 2C", act = "lobby:c", r = .8, room = 1}, {pos = Vector3(1.3, UP, .9), label = "THE SOFA", act = "lobby:sofa", r = .8, room = 1}]
	_somebody()
	spawn = Vector3(1.75, UP, 2.75) if top else Vector3(0, 0, 3.2); way = Vector3(.55, 0, 0) if top else Vector3(0, 0, 1.0); top = false; see(World.IN + spawn + Vector3(0, 3.3, 5.2), World.IN + spawn, 9.0)

func _somebody() -> void: # now and then there is a neighbour about
	var r := RandomNumberGenerator.new(); r.seed = hash([G.s.day, int(G.h() / 2.0), "court"]); if r.randf() > .55 or G.h() < 6.5 or G.h() > 23.0: return
	var q: Array = [[Vector3(-1.9, 0, 1.35), 205.0, "phone"], [Vector3(1.9, 0, 3.0), 90.0, "browse"], [Vector3(-1.5, UP, 1.6), 20.0, "foldarms"], [Vector3(-1.7, 1.5, -3.6), 180.0, "smoke"]][r.randi() % 4]
	var full := Look.default(); full.merge(Look.random(r), true); var hm := Human.make(full, 1); add_child(hm); hm.position = q[0]; hm.rotation.y = deg_to_rad(q[1]); hm.play(q[2]); people.append(hm)
	hm.set_meta("who", {look = full, cast = "", chatted = false, nerve = .2, on = false, friend = "", k = "lobby"}); _col(hm.position + Vector3(0, .9, 0), Vector3(.5, 1.8, .5))

func _shellwalls() -> void:
	# [along z?, where, inward normal, runs: from, to, floor at each]
	var L := [[true, -2.6, Vector3(1, 0, 0), [[.6, 4.5, 0.0, 0.0], [-2.1, .6, 1.5, 3.0], [-4.5, -2.1, 1.5, 1.5], [.6, 4.5, 3.0, 3.0]]], [true, 2.6, Vector3(-1, 0, 0), [[.6, 4.5, 0.0, 0.0], [-2.1, .6, 1.5, 0.0], [-4.5, -2.1, 1.5, 1.5], [.6, 4.5, 3.0, 3.0]]],
		[false, -4.5, Vector3(0, 0, 1), [[-2.6, 2.6, 1.5, 1.5]]], [false, 4.5, Vector3(0, 0, -1), [[-2.6, -.55, 0.0, 0.0], [.55, 2.6, 0.0, 0.0], [-2.6, 2.6, 3.0, 3.0]]]]
	for e in L:
		var f := Interior.Shell.new(); var v: bool = e[0]; var at_: float = e[1]; var n: Vector3 = e[2]; var flip: bool = (n.x > .5) or (n.z < -.5)
		var P := func(t: float, y: float, off: float) -> Vector3: return Vector3(at_, y, t) + n * off if v else Vector3(t, y, at_) + n * off
		var quad := func(a: float, b: float, y0a: float, y0b: float, y1a: float, y1b: float, off: float, look: Array) -> void:
			if flip: f.quad(P.call(b, y0b, off), P.call(a, y0a, off), P.call(a, y1a, off), P.call(b, y1b, off), Vector2(-b, y0b), Vector2(-a, y1a), Vector2(9, 9), look)
			else: f.quad(P.call(a, y0a, off), P.call(b, y0b, off), P.call(b, y1b, off), P.call(a, y1a, off), Vector2(a, y0a), Vector2(b, y1b), Vector2(9, 9), look)
		var H := 4.5 if v else 2.6
		if v or n.z > 0: quad.call(-H, H, 0.0, 0.0, hi, hi, 0.0, [9, WALL, "000000"])
		else: quad.call(-H, -.56, 0.0, 0.0, hi, hi, 0.0, [9, WALL, "000000"]); quad.call(.56, H, 0.0, 0.0, hi, hi, 0.0, [9, WALL, "000000"]); quad.call(-.56, .56, 2.12, 2.12, hi, hi, 0.0, [9, WALL, "000000"])
		for w in e[3]:
			quad.call(w[0], w[1], w[2], w[3], w[2] + 1.10, w[3] + 1.10, .006, [0, DADO[0], "000000"]); quad.call(w[0], w[1], w[2] + 1.10, w[3] + 1.10, w[2] + 1.135, w[3] + 1.135, .008, [0, DADO[1], "000000"]); quad.call(w[0], w[1], w[2], w[3], w[2] + .10, w[3] + .10, .012, [0, "4a4640", "000000"])
		var mi := f.node(); add_child(mi); walls.append({n = n, at = P.call(0.0, 0.0, 0.0), node = mi, cut = 0.0})

func _slope(x: float, y0: float, z0: float, dz: float, w := 2.5) -> void: # a ramp he walks up; the steps are only drawn
	var c := CollisionShape3D.new(); var b := BoxShape3D.new(); var L := Vector2(2.7, 1.5).length(); b.size = Vector3(w, .2, L + .12); c.shape = b; var a := atan2(1.5, 2.7) * -signf(dz)
	c.transform = Transform3D(Basis(Vector3.RIGHT, a), Vector3(x, y0 + .75 - .115 + .06, z0 + dz * 1.35)); body.add_child(c)
func _solid() -> void:
	_col(Vector3(0, -.1, 2.0), Vector3(13, .2, 13)); _col(Vector3(0, 1.4, -3.3), Vector3(5.2, .2, 2.4)); _col(Vector3(0, 2.9, 2.55), Vector3(5.2, .2, 3.9)); _slope(1.3, 0.0, .6, -1.0); _slope(-1.3, 1.5, -2.1, 1.0)
	for s: float in [-1.0, 1.0]: _col(Vector3(s * 2.67, 3.0, 0), Vector3(.14, 6.4, 9.2)); _col(Vector3(s * 1.62, 1.4, 4.57), Vector3(2.0, 2.8, .14))
	_col(Vector3(0, 3.0, -4.57), Vector3(5.4, 6.4, .14)); _col(Vector3(0, 4.5, 4.57), Vector3(5.4, 3.0, .14)); _col(Vector3(0, 1.4, 4.57), Vector3(1.4, 2.8, .1))
	_col(Vector3(-1.3, 1.36, .56), Vector3(2.6, 2.72, .1)); _col(Vector3(0, 2.0, -.75), Vector3(.14, 4.0, 2.7)); _col(Vector3(1.3, 3.9, .52), Vector3(2.6, 1.8, .1)); _col(Vector3(-2.53, 1.3, 2.55), Vector3(.2, 1.2, 1.9)); _col(Vector3(-.66, .3, 1.0), Vector3(.8, .6, .5))

## The flight he is on or just about to step on to, in the world
func flight(p: Vector3) -> Dictionary:
	if p.z > 1.15 or p.z < -2.65 or absf(p.x) < .02: return {}
	var a := p.x > 0.0; if (a and p.y > 1.9) or (not a and p.y < 1.2): return {} # that is the floor over or under it
	return {at = World.IN + Vector3(1.3 if a else -1.3, 0.0 if a else 1.5, .6 if a else -2.1), up = Vector3(0, 0, -1.0 if a else 1.0), n = 9, run = .3, rise = 1.0 / 6.0}
func room_at(p: Vector3): return 1 if p.y > 2.2 else (0 if p.y < 1.0 else -1)
func at_door(p: Vector3, v: Vector3) -> bool: return p.y < 1.0 and super.at_door(p, v)
func see(cam: Vector3, who: Vector3, dt: float) -> void:
	var c := cam - World.IN; var p := who - World.IN; mat.set_shader_parameter("eye", cam); mat.set_shader_parameter("hero", Vector4(who.x, who.y + 1.0, who.z, 1.0)); lift = p.y if dt > 1.0 else lerpf(lift, p.y, 1.0 - exp(-dt * 9.0))
	land.visible = lift > 1.9 or c.y < 2.7; over.visible = lift > 2.2 and c.z > .9; lids.visible = c.y < 5.6
	for q in walls:
		var a: float = (c - q.at).dot(q.n); q.cut = move_toward(q.cut, 1.0 if a < .05 else 0.0, dt * 4.2); q.node.set_instance_shader_parameter("lop", World.IN.y + lerpf(hi + .3, maxf(0.0, lift) + .222, smoothstep(0.0, 1.0, q.cut)))
	for q: Array in [["left", 0, false], ["right", 1, false], ["door_a", 0, true], ["door_b", 1, true], ["door_c", 3, true]]: hung[q[0]].visible = walls[q[1]].cut < .45 and (land.visible or not q[2])
	pane.visible = walls[2].cut < .3; front.visible = walls[3].cut < .45 or absf(front.rotation.y) > .01

# ------------------------------------------------------------------ things to do on the way up
const POST := ["A bill for whoever lived here before you, and before them.", "Four pizza menus and a card: 'We called while you were out.' You weren't out.", "A council letter about the lift. They're forming a committee.", "A postcard of the harbour, to 'the lad in 2B'. No name. Nice handwriting.", "'Have you considered solar?' You haven't got a roof.", "A leaflet: LOST TORTOISE. Answers to nothing. Last seen Tuesday, still in sight."]
const NOTICES := ["RESIDENTS' MEETING, Thursday. Same as last Thursday. Bring your own chair.", "Whoever is frying onions at 4 a.m.: come to 1D. We'd like some.", "The lift engineer has been. The lift engineer has left. The lift engineer cried.", "BIN DAY IS TUESDAY. It has always been Tuesday, Graham.", "For sale: sofa. Buyer collects. Buyer will see the problem.", "Quiet after eleven, please. Yes, 3E. The trombone."]
static func run(w: World, a: String) -> void:
	var p := w.player; var d := int(G.s.day); var I := w.inside
	match a:
		"post":
			p.h.play("use", 1.0, true); await w.get_tree().create_timer(.6).timeout
			if int(G.s.flags.get("post", 0)) == d: await UI.note("Your box", ["Empty. You looked already today.", "Still empty. You check the one next to it. Also empty.", "Nothing. You close it gently, as if that helps."].pick_random()); return
			G.s.flags.post = d; await UI.note("The post", POST[d % POST.size()])
		"notice": await UI.note("The notice board", NOTICES[(d + int(G.h() / 6.0)) % NOTICES.size()])
		"lift": p.h.play("use", 1.0, true); Au.play("no"); await UI.note("The lift", "Something in the shaft goes clunk, thinks about it, and stops. Stairs, then.")
		"sofa": await UI.note("The sofa", "It went up in 2019 and got as far as the bend. The third floor go round by the back stairs. Nobody mentions it."); G.add_xp("strength", 1) if int(G.s.flags.get("sofa", 0)) != d else null; G.s.flags.sofa = d
		"a", "c":
			p.h.play("use", 1.2, true); Au.play("knock"); await w.get_tree().create_timer(1.0).timeout; var night := G.is_night()
			if a == "a": await UI.note("2A", "The spyhole goes dark. 'If it's about the noise, it wasn't me. If it's about the smell, it was.'" if not night else "A chain rattles. 'It's the middle of the night. Go home. You live THERE.'")
			else: await UI.note("2C", ["Nobody in. A radio is telling nobody the shipping forecast.", "A small voice: 'Mum says she's not in.'", "'Leave it on the mat!' You haven't got anything. You leave."][d % 3])
	if w.inside == I: p.h.play("idle")
