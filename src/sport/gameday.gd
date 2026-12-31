class_name Gameday
extends TopCorner
## Football, for real, at the Rec: seven a side, and he only ever plays as himself. Same laws and same brains as the video game, played out on the town's own pitch.
## opt: foe (which club, -1 for a kickabout), skill, ours, mates [{n, tag, sk}], home, auto, len
const TEAMS := [["Weymouth Anchors", "WEY", ["1f8f9c", "f2f5f7", "f2f5f7", "1f8f9c", 0]], ["Portland Quarry", "POR", ["8a8f96", "2a2d33", "2a2d33", "8a8f96", 3]], ["Dorchester Ramparts", "DOR", ["3f6b3a", "f0e6c8", "f0e6c8", "3f6b3a", 2]], ["Poole Quays", "POO", ["23305c", "e8c23a", "23305c", "e8c23a", 0]], ["Swanage Ledges", "SWA", ["e07a2a", "2a2d33", "2a2d33", "e07a2a", 0]], ["Bridport Ropeworks", "BRI", ["6b3f8a", "f2f5f7", "f2f5f7", "6b3f8a", 3]],
	["Lyme Fossils", "LYM", ["c9b48c", "5a4632", "5a4632", "c9b48c", 2]], ["Bournemouth Pines", "BOU", ["b3262e", "1b1c21", "1b1c21", "b3262e", 3]], ["Wareham Walls", "WAR", ["a8502f", "f2e6d0", "f2e6d0", "a8502f", 0]], ["Blandford Bells", "BLA", ["e8c23a", "2f4f8a", "2f4f8a", "e8c23a", 0]], ["Sherborne Abbey", "SHE", ["f2f2ee", "8a2a3a", "8a2a3a", "f2f2ee", 0]], ["Southampton Cranes", "SOU", ["d8323a", "f2f5f7", "1b1c21", "f2f5f7", 3]]]
const POS := {f = ["UP FRONT", "Goals. Glory. Getting shouted at for not passing", 6], m = ["IN THE MIDDLE", "Everything goes through you, including the blame", 4], w = ["OUT WIDE", "Chalk on your boots and a long way to run", 5], d = ["AT THE BACK", "Nobody notices till you're not there", 1]}
const BIBS := [["f0a02a", "2a2d33", "2a2d33", "f2f2ee", 0], ["8fd84a", "2a2d33", "2a2d33", "f2f2ee", 0]]
static var EASE_ := float(OS.get_environment("EZ")) if OS.has_environment("EZ") else .20 # one person on a phone is not worth one of them, so the rest of his side quietly make it up
var yaw := 0.0; var wide := false; var rail := []; var fan_mm: MultiMeshInstance3D; var was_call := false
static func pos_() -> String: return str(G.s.get("foot_pos", "f"))
static func him(r := 0.0) -> Dictionary: ## what he brings to it, out of what he's really like
	var f := G.lvl("football"); var a := 44.0 + f * .52; var run := 46.0 + G.lvl("fitness") * .45 + f * .08; var st := G.lvl("strength") * .10; var tired := 1.0 - clampf((35.0 - float(G.s.needs.energy)) / 100.0, 0.0, .25)
	var v := func(x: float) -> float: return clampf(x * tired + r, 25.0, 97.0)
	return {nm = str(G.s.name), num = 14, pac = v.call(run + Perk.p("fo_engine", 5.0)), pas = v.call(a + Perk.p("fo_touch", 6.0)), sho = v.call(a + st + Perk.p("fo_boot", 8.0)), dri = v.call(a + Perk.p("fo_touch", 6.0) + G.lvl("fitness") * .06), def = v.call(a - 6.0 + st), kee = 12.0, id = "me"}
func build() -> void:
	mode = "friendly"; sk = o.get("skill", .4); mins = o.get("len", 130.0); sky = 0; teams = ["me", "foe"]
	var A: Array = TEAMS[int(o.get("us", 0))]; var Z: Array = TEAMS[maxi(0, int(o.get("foe", -1)))]; TcData.extra = {me = [A[0], A[1], 60, A[2], A[2], "2-3-1"], foe = [Z[0], Z[1], 60, Z[2], Z[2], "2-3-1"]}
	if int(o.get("foe", -1)) < 0: TcData.extra.me = ["Bibs", "BIB", 50, BIBS[0], BIBS[0], "2-3-1"]; TcData.extra.foe = ["Skins and Shirts", "LOT", 50, BIBS[1], BIBS[1], "2-3-1"]
	kick_off()
func nm(id: String) -> String: return TcData.extra[id][0]
func sh(id: String) -> String: return TcData.extra[id][1]
func kitid(id: String) -> String: return id
func _stage() -> void: # the real ground, seen through this screen's own camera
	super(); for c in vp.get_children(): if c is WorldEnvironment or c is DirectionalLight3D: vp.remove_child(c); c.queue_free()
	cam.environment = null; cam.far = 500.0; vp.own_world_3d = false; vp.world_3d = w.get_world_3d()
func _light() -> void: pass
func kick_off() -> void:
	stage = Node3D.new(); vp.add_child(stage); stage.position = Grounds.C + Vector3(0, .034, 0); phase = "play"; modal = false; R.randomize(); g = Pitch.new(); g.R.randomize(); g.small(7); g.dur = mins; g.human = 0; g.locked = true; var ez: float = 0.0 if o.get("auto", false) else EASE_; g.skill = [clampf(float(o.get("ours", sk)) + ez, .05, 1.0), clampf(sk - ez, .02, 1.0)]
	var F: Array = Pitch.FORM["2-3-1"]; var at_: int = POS[pos_()][2]; var used := {}; var mt: Array = o.get("mates", []).duplicate(); var a := []; var b_ := []; var N := [1, 2, 5, 7, 8, 11, 9]
	for i in 7:
		var ro: String = "k" if i == 0 else F[i - 1][2]; var e := TcData.person(R, ro, 44.0 + 40.0 * (sk - ez) + R.randf_range(-4, 4), used); e.num = N[i]; b_.append(e)
		if i == at_: a.append(him()); continue
		var m: Dictionary = mt.pop_front() if not mt.is_empty() else {}; var x := TcData.person(R, ro, 44.0 + 40.0 * (float(m.get("sk", o.get("ours", sk))) + ez) + R.randf_range(-3, 3), used); if not m.is_empty(): x.nm = m.n
		x.num = N[i]; a.append(x)
	g.team(0, a, "2-3-1"); g.team(1, b_, "2-3-1"); g.me = g.T[0][at_]; kits = [TcData.kit("me"), TcData.kit("foe", false, 1)]; if TcData.clash(kits[0], kits[1]): kits[1] = {a = "f2f2ee", b = kits[1].b, c = kits[1].b, s = "f2f2ee", pat = 0, size = 14.0, k = TcData.KEEP[1]}
	g.start(R.randi() % 2); if o.get("auto", false): g.human = -1; g.locked = false
	var lk: Dictionary = G.s.look.duplicate(true); var tw := Pitch.look(R, kits[0], 14, false); lk.strip = kits[0].merged({num = 114, ink = tw.num_col})
	st = Stadium.new(); stage.add_child(st); st.bodies = not headless() or o.get("bodies", false); st.lay(g, kits, {grand = false, bare = true, hero = {side = 0, i = at_, look = lk}, sex = int(G.s.look.get("sex", 0)) if int(o.get("foe", -1)) >= 0 else 0}); focus = Vector3.ZERO; yaw = _ahead(); g.ev.clear(); _names(); Au.play("whistle"); if st.bodies: _crowd()
func _crowd() -> void: ## the stand, and a few who'd rather lean on the rail
	var n: int = clampi(int(o.get("gate", 24)), 0, 124); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = st._fan(); var seats := []
	for i in 4: for j in 34: if (j + 1) % 12 != 0: seats.append(Vector3(Grounds.HL + 7.6 + i * .9 - 1.25, .30 + i * .4, -10.4 + j * .62))
	seats.shuffle(); mm.instance_count = mini(n, seats.size())
	for i in mm.instance_count: var home := R.randf() < .82; var c := Color(kits[0 if home else 1].a) if R.randf() < .5 else [Color("2c3444"), Color("e6e2d8"), Color("6a7488"), Color("8a5a4a"), Color("40604f")][R.randi() % 5] as Color; mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, PI * .5 + R.randf_range(-.3, .3)).scaled(Vector3.ONE * R.randf_range(.95, 1.1)), seats[i])); mm.set_instance_color(i, c); mm.set_instance_custom_data(i, Color(R.randf(), 0.0 if home else 1.0, R.randf(), 0))
	fan_mm = MultiMeshInstance3D.new(); fan_mm.multimesh = mm; var fm := ShaderMaterial.new(); fm.shader = Shader.new(); fm.shader.code = Stadium.FANS; fan_mm.material_override = fm; fan_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; stage.add_child(fan_mm); st.fans = [fm]
	for i in (3 if int(o.get("foe", -1)) < 0 else 7): # along the far rail, and the bench
		var l := Look.random(R); var h := Human.make(l, 1); h.close_ok = false; stage.add_child(h); var side_ := -1.0 if i > 4 else 1.0; h.position = Vector3(-18.0 + i * 7.0 + R.randf_range(-2, 2), -.02, Grounds.HW + 3.3) if side_ > 0 else Vector3(-8.8 + (i - 5) * 17.6 + 2.0, -.02, -Grounds.HW - 1.6); h.rotation.y = 0.0 if side_ > 0 else PI; h.play(["stand_a", "stand_c", "foldarms" if h.ap.has_animation("foldarms") else "stand_b", "stand_d"][i % 4]); rail.append(h)
func _ahead() -> float: return -PI * .5 * g.D(0) # looking up the pitch
func lay() -> void:
	pads = {JOY_BUTTON_A: "p", JOY_BUTTON_B: "s", JOY_BUTTON_X: "l", JOY_BUTTON_Y: "t", "rt": "run", JOY_BUTTON_RIGHT_SHOULDER: "sk"}
	b("s", Vector2(92, 210), 52, "SHOOT", "g_ball", Color("ff7a5a"), true); b("p", Vector2(196, 112), 48, "PASS", "swap", Color("7fd1ff"), true); b("t", Vector2(196, 226), 40, "THROUGH", "run", Color("8ce86a"), true); b("l", Vector2(300, 142), 38, "LOB", "g_boost", Color("ffd34d"), true); b("run", Vector2(80, 92), 46, "SPRINT", "sneak", Color("e8edf2")); b("sk", Vector2(300, 240), 32, "SKILL", "star", Color("c9a0ff")); made.erase("lab")
func _has() -> int: return 2 if g.own == g.me or (g.phase == "set" and g.dead.get("by") == g.me) else (1 if (g.own != null and g.own.side == 0) or (g.phase == "set" and g.dead.get("s", 0) == 0) else 0) # his ball, ours, theirs or nobody's
func _labels() -> void:
	var h := _has(); if made.get("lab", -1) is int and int(made.get("lab", -1)) == h: return
	made.lab = h; att = h > 0
	for q in [["s", ["TACKLE", "FIRST TIME", "SHOOT"], ["fight", "g_ball", "g_ball"]], ["l", ["SLIDE", "CROSS IT", "LOB"], ["sneak", "g_boost", "g_boost"]], ["p", ["PRESS", "CALL FOR IT", "PASS"], ["people", "talk", "swap"]], ["t", ["DROP IN", "IN BEHIND", "THROUGH"], ["shut", "run", "run"]]]: var x := bt(q[0]); if not x.is_empty(): x.tx = q[1][h]; x.icon = q[2][h]
	var z := bt("sk"); if not z.is_empty(): z.hide = h != 2
func turn_(v: Vector2) -> Vector2: return _drift if _drift != Vector2.ZERO else v if wide else v.rotated(-yaw)
func down(id: String) -> void:
	if phase != "play" or g.phase == "goal": super(id); return
	match _has():
		2: super(id)
		1:
			if id in ["p", "t"]: g.cmd("call", 1.0 if id == "t" else .0); snd("ui", 1.5, -8.0); g.me.does("wave", 1.6) if st.bodies and not st.h.is_empty() and st.h[0].ap.has_animation("wave") and g.me.v.length() < 1.0 else null
			elif id in ["s", "l"]: hold[id] = t
		0:
			if id == "t": hold.back = t
			else: super(id)
func up(id: String, d: Vector2, secs: float) -> void:
	if id == "t": hold.erase("back")
	if _has() == 1 and id in ["p", "t"]: return
	super(id, d, secs)
func tick(d: float) -> void:
	if phase == "play" and not headless(): w.dn.follow(d, G.h(), Grounds.C + (g.me.pos if g.me else Vector3.ZERO))
	_drift = Vector2.ZERO
	if hold.has("back") and phase == "play" and g.me and stick.length() < .2:
		var h := g.goal(0).lerp(g.bp, .55) - g.me.pos; h.y = 0
		if h.length() > 1.0: _drift = Vector2(h.x, h.z).normalized()
	super(d)
	for i in rail.size():
		if not is_instance_valid(rail[i]): continue
		var q: Human = rail[i]; var to := g.bp - q.position
		if absf(to.z) > 1.0: q.rotation.y = lerp_angle(q.rotation.y, atan2(-to.x, -to.z), minf(1.0, d * 2.0))
		if st.joy > .9 and q.cur != "cheer" and i % 2 == 0: q.play("cheer")
		elif st.joy < .3 and q.cur == "cheer": q.play("stand_a")
var _drift := Vector2.ZERO
func paint(c: Control) -> void:
	if phase == "play" and g and g.me and g.phase == "play" and st.play < 0.0 and _has() < 2 and G.lvl("football") < 40: # a faint cross on the grass: a good one would be standing there
		var to: Vector3 = g.me.to
		if Pitch.flat(to, g.me.pos) > 2.5 and seen(to):
			var a := at(to + Vector3(-.4, .05, -.4)); var b_ := at(to + Vector3(.4, .05, .4)); var e := at(to + Vector3(.4, .05, -.4)); var f := at(to + Vector3(-.4, .05, .4)); var col := Color(UI.ACID, .55); c.draw_line(a, b_, col, 4.0 * K(), true); c.draw_line(e, f, col, 4.0 * K(), true)
	super(c)
func at(v: Vector3) -> Vector2: return super(v + stage.position)
func seen(v: Vector3) -> bool: return super(v + stage.position)
func pauses() -> Array: return [["CAMERA: " + ("FROM THE STAND" if wide else "BEHIND YOU"), func(): wide = not wide; G.s.foot_wide = wide; made.erase("cp"); say("FROM THE STAND" if wide else "BEHIND YOU", UI.ACID, 1.0)]] if g and phase == "play" else []
func _cam(d: float) -> void:
	if headless(): return
	var B := stage.position
	if st.play >= 0.0 or wide: super(d); cam.position += B; return
	var m := g.me; var k := 1.0 - exp(-d * 2.2); if g.phase == "goal" and g.hot.get("joy") is Pitch.P: m = g.hot.joy
	var bl := g.bp - m.pos; bl.y = 0; var fw := Vector3(g.D(0), 0, 0); var f := fw * 7.0; if g.own != m: f += bl.limit_length(26.0) * (1.35 if _has() == 0 else 1.0)
	if g.phase == "set" and g.dead.get("by") == m and str(g.dead.get("k", "")) in ["cor", "fk", "pen"]: f = g.goal(1) - m.pos; f.y = 0
	if f.length() < 2.0: f = fw * 7.0
	var want := atan2(-f.x, -f.z); yaw = lerp_angle(yaw, want, 1.0 - exp(-d * (1.5 if g.own == m else 2.1))); focus = focus.lerp(m.pos + Vector3(m.v.x, 0, m.v.z) * .22, 1.0 - exp(-d * 7.0)); if made.get("cp") == null: focus = m.pos; yaw = want; made.cp = true
	var far := 1.0 if size.x / size.y > 1.5 else 1.12; zoom = lerpf(zoom, far * (.72 if g.phase == "goal" else (1.0 + clampf(bl.length() - 12.0, 0.0, 22.0) * .013)), k); var X := Basis(Vector3.UP, yaw); var p := focus + X * Vector3(.0, 4.3 * zoom + .35, 8.6 * zoom); var lk := focus + X * Vector3(0, .9, -5.4); if shake > 0.0: p += Vector3(R.randf_range(-1, 1), R.randf_range(-1, 1), 0) * shake * .10
	p.x = clampf(p.x, -Grounds.HL - 6.4, Grounds.HL + 4.6); p.z = clampf(p.z, -Grounds.HW - 9.0, Grounds.HW + 9.0); cam.fov = 50.0; cam.transform = Transform3D(Basis(), p + B).looking_at(lk + B)
func quit_() -> void:
	if phase == "end": _after()
	else: finish({quit = true, k = g.me.g if g.me else 0, d = 0, a = 0})
func _end() -> void:
	phase = "end"; end_t = 0.0; modal = true; zi = 0; g.rates(); res.win = g.winner(); var l := g.all.duplicate(); l.sort_custom(func(x, y): return x.rate > y.rate); res.best = l[0]; if o.get("auto", false) and headless(): _after()
func _after() -> void:
	var m: Pitch.P = g.me if g.me else g.T[0][POS[pos_()][2]]; finish({game = "real", win = res.win == 0, draw = res.win < 0, score = g.score.duplicate(), k = m.g, d = 0, a = m.a, tk = m.tk, rate = m.rate, mvp = res.best == m, best = res.best.nm, secs = t, line = "%s%s%s" % ["%d goal%s, " % [m.g, "" if m.g == 1 else "s"] if m.g > 0 else "", "%d assist%s, " % [m.a, "" if m.a == 1 else "s"] if m.a > 0 else "", "%.1f out of ten" % m.rate]})
func foot_() -> String: return "You: %.1f out of ten" % (g.me.rate if g.me else 6.0)
# ------------------------------------------------------------ going to the ground
static func room(world: World) -> void: ## the team sheet on the pavilion wall
	while true:
		Pro.hour(); var h := G.h(); var fit: bool = G.s.needs.energy > 14.0; var m := Pro.me("foot"); var it := [{t = "HAVE A KICKABOUT", sub = "Bibs, jumpers, whoever's about. Nobody's counting, they all are", off = not fit or h > 20.5, why = "Not on those legs" if not fit else "Too dark, everybody's gone"},
			{t = Pro.side("foot", int(m.team)).to_upper() if Pro.got("foot") else "PLAY FOR THE ANCHORS", sub = "Your team. Matches, practice, who's who" if Pro.got("foot") else "Tuesdays, a quarter to eight. Saturdays at three", col = UI.ACID}, {t = "WHERE YOU PLAY: " + POS[pos_()][0], sub = POS[pos_()][1]}]
		var lv := League.live("foot"); if lv >= 0: it.append({t = "WATCH FROM THE RAIL", sub = "There's one on now"})
		var j := await UI.menu("The Rec", it, {hue = Color("1f8f9c"), sub = "Football level %d" % G.lvl("football")}); if j < 0: return
		match j:
			0: await _about(world); return
			1: await Pro.open(world, "foot", true); if world.inside == null: return
			2: var ks := POS.keys(); G.s.foot_pos = str(ks[(ks.find(pos_()) + 1) % ks.size()])
			3: await League.watch("foot", lv)
static func out(world: World) -> void: ## off the peg, out of the door, over the line
	if world.inside != null: await world.go_out()
	Outfit.put("foot"); world.place(Grounds.C + Vector3(-1.0, .1, -Grounds.HW - 4.6)); world.player.visible = false; world.town.backs.now(Grounds.C, 95.0)
static func home(world: World, was: String) -> void: Outfit.put(was); Outfit.kit().dirt["foot"] = 60.0; world.place(Vector3(104.0, .1, 341.2)); world.player.visible = true; world.player.rotation.y = 0.0; world.cam_yaw = 0.0
static func play(world: World, op: Dictionary) -> Dictionary:
	var was := Outfit.on(); await out(world); var g_ := Gameday.new(); g_.wide = bool(G.s.get("foot_wide", false)); var r: Dictionary = await Vg.boot(g_, op); home(world, was if was != "foot" else "own"); TcData.extra = {}; return r
static func _about(world: World) -> void:
	var f := G.lvl("football"); var s := clampf(.10 + f * .008, .10, .7); var r := await play(world, {foe = -1, skill = s, ours = s, len = 100.0, gate = 5}.merged(Pro.tests, true)); var sh := Pro.shine(r); if r.get("quit", false) and float(r.get("k", 0)) < 1: return
	await UI.pass_time("Kickabout", 50, {energy = -9.0, hygiene = -10.0, social = 8.0}); G.add_xp("football", 45.0 + sh * 45.0 + 6.0 * int(r.get("k", 0))); G.add_xp("fitness", 30.0); if not r.get("quit", false): UI.toast(("You got %d. They'll be talking about it till at least tea time" % int(r.k)) if int(r.k) > 1 else ["Mud up to the knees. Good, that.", "Somebody's mum has shouted them in. Full time.", "Same time tomorrow, apparently."].pick_random(), UI.TEAL)
