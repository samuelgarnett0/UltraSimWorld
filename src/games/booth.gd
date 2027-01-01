class_name Booth
extends Control
## Everything in the amusements that is a real thing in front of him: a small lit stage with its own machine on it, and nothing running once he walks off.
## Each machine is its own class; this is the coin slot, the board, the tickets and the talk.
signal left
const GOLD := Color("ffd23c"); const CREAM := Color("fff6e4"); const DK := Color("0b1226")
## name, price, what counts as a good score, how to play it
const TIX := ["pusher", "pusher10", "whack", "hoops", "skee"] ## the only ones that pay in tickets. Nothing else mentions them
const INFO := {
	pusher = ["TUPPENNY FALLS", .02, 0, "Tap where the coin should go in. Hold to keep feeding it"], pusher10 = ["SILVER FALLS", .10, 0, "Tap where the coin should go in. Hold to keep feeding it"],
	claw = ["GRAB A GULL", 1.0, 0, "Drag to steer. Let go of nothing until you mean it, then DROP"], whack = ["WHACK-A-CRAB", 1.0, 900, "Hit the crabs. Leave the lobster alone, he has a lawyer"],
	hoops = ["THREE FROM THE PIER", 1.0, 60, "Flick up at the hoop. Harder goes further"], skee = ["LANE ROLLER", 1.0, 270, "Flick a ball up the lane. The small rings are worth it"],
	punch = ["HARD AS NAILS", 1.0, 700, "Swipe hard and late, when the bar is at the top"], airh = ["AIR HOCKEY", 1.0, 7, "Drag your mallet. First to seven"],
	darts = ["DARTS", .5, 0, "Hold to aim, wait for it to settle, let go"], pool = ["POOL", 1.0, 0, "Drag to aim, pull the strip on the right, let go"], pin = ["HARBOUR LIGHTS", 1.0, 14000, "Left side, right side. Hold right to launch"], pin2 = ["SMUGGLER'S COVE", 1.0, 20000, "Left side, right side. Hold right to launch"],
	dance = ["TWO LEFT FEET", 1.0, 9000, "Hit the arrows as they reach the line"], guitar = ["PIER PRESSURE", 1.0, 9000, "Press the lanes as the notes land. Hold the long ones"],
	shoot = ["LAST BUS TO WYKE", 1.0, 4000, "Tap to shoot. Tap the magazine to reload"], vrsword = ["BLADE ROOM", 2.0, 9000, "Swipe through the shapes, along the arrow"], vrdarts = ["MOON DARTS", 2.0, 0, "Hold to aim, wait, let go. The board has other ideas"],
	race = ["NIGHT COAST", 1.0, 1000, "Steer with either thumb. The car does the rest, badly"], 
	chomp = ["GULL AND CHIPS", .5, 2500, "Eat every chip"], crates = ["CARGO", .5, 1800, "Fill a row and it sails"], squad = ["GULL SQUADRON", .5, 2600, "One ice cream van against the lot of them"], bat = ["BAT AND BALL", .2, 1300, "First to nine"], wall = ["SEA WALL", .5, 2200, "Knock it down before the tide does"], conger = ["CONGER", .5, 1400, "It eats, it grows"]}
const HAVE := ["pusher", "pusher10", "claw", "whack", "hoops", "skee", "punch", "airh", "darts", "vrdarts", "pool", "guitar", "dance", "vrsword", "chomp", "crates", "squad", "bat", "wall", "conger", "shoot", "race", "pin", "pin2"]
## whoever he has come with: {id, name, look, tally: [his, theirs]}. They play against him, or have a go after him
static var mate := {}
const TURNS := ["pin", "pin2", "shoot", "chomp", "crates", "squad", "wall", "conger", "whack", "hoops", "skee", "punch", "guitar", "dance", "vrsword"]
var pal: Human; var pal_go := {}
var kind := ""; var w: World; var free := false; var on := false; var t := 0.0; var score := 0; var msg := ""; var got := 0; var paid := 0.0; var won := 0.0; var gone := false; var R := RandomNumberGenerator.new()
var vp: SubViewport; var cam: Camera3D; var sun: DirectionalLight3D; var hud: Control; var shown: TextureRect; var btns := {}; var held := {}; var banner := []; var pops := []; var best := 0; var rival := []; var prize := []; var since := 0.0; var intro := false; var ttl: Marquee; var idle_ := 0.0
static func make(k: String) -> Booth:
	var b: Booth = null
	match k:
		"pusher", "pusher10": b = Pusher.new()
		"claw": b = Stalls.Claw.new()
		"whack": b = Stalls.Whack.new()
		"hoops": b = Stalls.Hoops.new()
		"skee": b = Stalls.Skee.new()
		"punch": b = Stalls.Punch.new()
		"airh": b = Stalls.AirH.new()
		"darts", "vrdarts": b = Versus.Darts.new()
		"pool": b = Versus.Pool.new()
		"guitar": b = Beat.Guitar.new()
		"dance": b = Beat.Dance.new()
		"vrsword": b = Beat.Blade.new()
		"chomp", "crates", "squad", "bat", "wall", "conger": b = Retro.new()
		"pin", "pin2": b = Pin.new()
		"shoot": b = Ride.Shoot.new()
		"race": b = Ride.Race.new()
		"dogs": b = Dogs.new()
		_: return null
	b.kind = k; return b
static func play(k: String, world: World = null, own := false) -> void:
	if not UI.auto.is_empty(): UI.auto.pop_front(); await UI.get_tree().process_frame; return
	var b := make(k); b.w = world; b.free = own
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw; var im := UI.get_viewport().get_texture().get_image(); if im and im.get_width() > 8: Store.last = Store.soft(im)
	UI._open(b); b.setup(); b._pal(); await b.left; b.gone = true; b.leave(); UI._close(b)
	if b.got > 0: UI.toast("%d ticket%s. The prize desk takes them." % [b.got, "" if b.got == 1 else "s"], UI.TEAL)
	for p in b.prize: UI.toast(p, UI.TEAL)
# ------------------------------------------------------------ what each machine fills in
func build() -> void: pass # put it on the stage
func start() -> void: pass # money's in
func tick(_d: float) -> void: pass # every frame, playing or not
func tap(_p: Vector2, _i: int) -> void: pass
func drag(_p: Vector2, _r: Vector2, _i: int) -> void: pass
func lift(_p: Vector2, _i: int) -> void: pass
func draw_(_c: Control) -> void: pass
func leave() -> void: pass
func view() -> void: cam.fov = 50.0; cam.look_at_from_position(Vector3(0, 1.4, 1.8), Vector3.ZERO)
# ------------------------------------------------------------ the stage
func info() -> Array: return INFO[kind]
func setup() -> void:
	R.randomize(); mouse_filter = Control.MOUSE_FILTER_STOP; set_meta("covers", true); if not UI.hush: UI.shush(); set_meta("held", true)
	var bk := TextureRect.new(); bk.texture = Store.last; bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bk.modulate = Color(.42, .42, .60); bk.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bk); bk.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vp = SubViewport.new(); vp.own_world_3d = true; vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_2X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.size = Vector2i(size * _sharp()); add_child(vp); cam = Camera3D.new(); cam.near = .03; vp.add_child(cam)
	var e := Environment.new(); e.background_mode = Environment.BG_CLEAR_COLOR; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("b4b6d2"); e.ambient_light_energy = .95; cam.environment = e; sun = DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-58, 22, 0); sun.light_energy = .85; sun.light_color = Color("fff0d8"); vp.add_child(sun); _ink()
	shown = TextureRect.new(); shown.texture = vp.get_texture(); shown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; shown.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(shown); shown.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud = Control.new(); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.draw.connect(_hud); add_child(hud); hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UI._back(self, func(): left.emit()); msg = info()[3]; best = int(G.s.get("hiscore", {}).get(kind, 0)); rival = rivals(kind, info()[2]); Au.play("open"); build(); view(); resized.connect(_fit); buttons(); _title()
func _fit() -> void: vp.size = Vector2i(size * _sharp()); view(); buttons(); _pal_at()
func _sharp() -> float: return clampf((1600.0 if G.settings.quality > 0 else 1150.0) / maxf(size.x, 1.0), .45, 1.0)
func _ink() -> void: # the same drawn lines the rest of the game has
	var ink := MeshInstance3D.new(); ink.mesh = QuadMesh.new(); var last_: ShaderMaterial = null
	for k in ["ink", "ink_hair", "ink_skin"]:
		var m := ShaderMaterial.new(); m.shader = Mats.shader(k); m.render_priority = 100
		if last_: last_.next_pass = m
		else: ink.material_override = m
		last_ = m
	ink.extra_cull_margin = 16000.0; vp.add_child(ink)
func put(m: MK, at := Vector3.ZERO, line := .004, to: Node = null) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = m.commit(Mats.toon(line)); n.position = at; (to if to else vp).add_child(n); return n
func glow(sz: Vector3, at: Vector3, c: Color, to: Node = null) -> MeshInstance3D: var b := BoxMesh.new(); b.size = sz; var n := MeshInstance3D.new(); n.mesh = b; n.material_override = Cab.flat(c); n.position = at; (to if to else vp).add_child(n); return n
func words(tx: String, at: Vector3, z: float, c := CREAM, rot := Vector3.ZERO, to: Node = null) -> Label3D: var l := Label3D.new(); l.text = tx; l.font = UI.F_TITLE; l.font_size = 96; l.pixel_size = z / 96.0; l.outline_size = 18; l.outline_modulate = DK; l.modulate = c; l.position = at; l.rotation = rot; (to if to else vp).add_child(l); return l
func bulbs(a: Vector3, b: Vector3, n: int, c := Color("ffe6a0"), r := .016) -> Array:
	var o := []; for i in n: var s := SphereMesh.new(); s.radius = r; s.height = r * 2; s.radial_segments = 8; s.rings = 4; var q := MeshInstance3D.new(); q.mesh = s; q.material_override = Cab.flat(c); q.position = a.lerp(b, i / maxf(1.0, n - 1.0)); vp.add_child(q); o.append(q)
	return o
func chase(l: Array, a: Color, b: Color, sp := 6.0) -> void: for i in l.size(): (l[i].material_override as StandardMaterial3D).albedo_color = a if posmod(i + int(t * sp), 3) == 0 else b
func ray(p: Vector2, y := 0.0) -> Vector3: ## where on a flat thing at that height a finger is
	var q := p * Vector2(vp.size) / size; var o := cam.project_ray_origin(q); var d := cam.project_ray_normal(q); return o + d * ((y - o.y) / d.y) if absf(d.y) > .0001 else o
func ray_z(p: Vector2, z: float) -> Vector3: var q := p * Vector2(vp.size) / size; var o := cam.project_ray_origin(q); var d := cam.project_ray_normal(q); return o + d * ((z - o.z) / d.z)
func at(v: Vector3) -> Vector2: return cam.unproject_position(v) * size / Vector2(vp.size)
# ------------------------------------------------------------ the coin slot and the board
func fee() -> float: return 0.0 if free else info()[1]
func pay(v := -1.0) -> bool:
	if v < 0.0: v = fee()
	if v <= 0.0: return true
	if G.s.cash < v: msg = "OUT OF CHANGE"; Au.play("no"); return false
	G.s.cash -= v; paid += v; return true
func b(k: String, tx: String, slot: int, f: Callable, col := UI.PAPER, wd := 210.0) -> void:
	var q := UI.Btn.new(tx); q.size = Vector2(wd, 84); q.position = Vector2(size.x - UI.margin() - wd - slot * (wd + 10), size.y - 104); q.col = col; q.big = 32; q.pressed.connect(f); add_child(q); btns[k] = q
## Nobody is playing: its own front screen, until somebody taps it
func _title() -> void:
	intro = true; idle_ = 0.0; hud.visible = false
	for k in btns: btns[k].visible = false
	ttl = _front(); if pcard: pcard.visible = false
func _front() -> Marquee: return Marquee.stage(self)
func _begin() -> void:
	if not intro: return
	if not free and has_go() and G.s.cash < fee():
		Au.play("no"); if ttl: ttl.refuse()
	elif has_go(): _go()
	else: _unveil()
func has_go() -> bool: return btns.has("go")
func _unveil() -> void:
	if not intro: return
	intro = false; hud.visible = true
	for k in btns: btns[k].visible = true
	if pcard: pcard.visible = true
	if ttl and is_instance_valid(ttl): ttl.leave(); ttl = null
func buttons() -> void:
	for k in btns: btns[k].queue_free()
	btns.clear(); if not on: b("go", "PLAY" if fee() <= 0.0 else "PLAY  " + G.gbp(fee()), 0, _go, UI.CORAL, 250.0)
	extra(); if intro: for k in btns: btns[k].visible = false
func extra() -> void: pass
func _go() -> void:
	_unveil()
	if on or not pal_go.is_empty() or not pay(): return
	on = true; score = 0; msg = info()[3]; banner = []; since = t; Au.play("ok"); start(); buttons()
static func rivals(k: String, par: int) -> Array: ## who in town is any good at this. The same people every time, on every machine of the kind
	if par <= 0: return []
	var r := RandomNumberGenerator.new(); r.seed = hash([k, "board"]); var ids: Array = Cast.P.keys().filter(func(i): return Cast.P[i][2] < 70); var o := []
	for i in 5: var id: String = ids.pop_at(r.randi() % ids.size()); o.append([Cast.first(id).to_upper(), int(par * [1.7, 1.25, 1.0, .7, .45][i] * r.randf_range(.92, 1.08))])
	return o
func _pal() -> void: ## stood at his shoulder
	if mate.is_empty() or kind in ["airh", "darts", "vrdarts", "pool", "guitar"]: return
	pvp = SubViewport.new(); pvp.own_world_3d = true; pvp.transparent_bg = true; pvp.msaa_3d = Viewport.MSAA_2X; pvp.size = Vector2i(300, 380); pvp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(pvp)
	var c := Camera3D.new(); c.fov = 24.0; pvp.add_child(c); c.environment = cam.environment; c.look_at_from_position(Vector3(.12, 1.52, -2.0), Vector3(.0, 1.38, 0))
	pal = Human.make(mate.look); pvp.add_child(pal); pal.rotation.y = -.28; pal.studio(Vector3(-.5, .7, -.52)); pal.play("idle")
	var tr := TextureRect.new(); tr.texture = pvp.get_texture(); tr.mouse_filter = Control.MOUSE_FILTER_IGNORE; tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pcard = Control.new(); pcard.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(pcard); pcard.draw.connect(_card); pcard.add_child(tr); pcard.clip_contents = false; tr.set_meta("t", 1); _pal_at()
var pvp: SubViewport; var pcard: Control
func _pal_at() -> void:
	if pcard == null: return
	var h := clampf(size.y * .31, 160.0, 290.0); var w_ := h * .79; pcard.size = Vector2(w_, h); pcard.position = Vector2(size.x - w_ - UI.margin(), size.y - h - 146.0); (pcard.get_child(0) as Control).size = pcard.size; pcard.queue_redraw()
func _card() -> void:
	var z := pcard.size; UI.bar(pcard, Rect2(Vector2(0, z.y * .30), Vector2(z.x, z.y * .70 + 34)), Color(0, 0, 0, .78), 1, UI.TEAL, .16)
	pcard.draw_string(UI.F_TITLE, Vector2(10, z.y + 26), "%s  %d" % [str(mate.get("name", "")).to_upper(), mate.tally[1]] if not mate.is_empty() else "", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, CREAM)
func mated(won_: bool) -> void: ## who's ahead tonight
	if not mate.is_empty(): mate.tally[0 if won_ else 1] += 1; if pcard: pcard.queue_redraw()
	if not mate.is_empty(): mate.goes = int(mate.get("goes", 0)) + 1
func _their_go() -> void: ## and now them
	var par: float = maxf(info()[2], 1); var r := RandomNumberGenerator.new(); r.seed = hash([mate.id, kind]); var sk := r.randf_range(.45, 1.25); var end := roundi(par * sk * R.randf_range(.7, 1.3)); var mine_ := score; var nm: String = str(mate.name).to_upper()
	if kind == "airh": return
	pal_go = {n = 0, end = end}; var e := t + 3.0; msg = "%s HAS A GO" % nm; banner = []; if pal: pal.play({punch = "sword_combo", dance = "dance_lib", guitar = "guitar", vrsword = "sword_combo"}.get(kind, "cheer")); if kind == "guitar": pal.hold("guitar")
	while t < e and not gone and is_inside_tree():
		pal_go.n = int(end * smoothstep(0.0, 1.0, 1.0 - (e - t) / 3.0))
		if fmod(t, .28) < .02: Au.play("tick", 1.3, -10)
		await get_tree().process_frame
	if gone or not is_inside_tree(): return
	var w_ := mine_ >= end; mated(w_); pal_go = {}; if pal: pal.play("idle"); pal.emote(.9 if not w_ else .3)
	banner = ["YOU WIN" if w_ else nm + " WINS", t, w_]; msg = "%d TO %d. %s" % [mine_, end, (["\"BEST OF THREE.\"", "\"YOU'VE DONE THIS BEFORE.\"", "\"I LET YOU HAVE THAT.\""] if w_ else ["\"READ IT AND WEEP.\"", "\"DON'T BE A BABY ABOUT IT.\"", "\"AGAIN?\""]).pick_random()]; Au.play("level" if w_ else "blip"); buttons()
func done(tix := -1) -> void: ## the end of a go: points into tickets, and on to the board if it is good enough
	if not on: return
	on = false; var par: int = info()[2]; var n := 0 if free or not kind in TIX else (tix if tix >= 0 else clampi(roundi(float(score) / maxf(par, 1) * 14.0), 0, 60)); give(n); var hs: Dictionary = G.s.get("hiscore", {}); var old := best
	if score > best: best = score; hs[kind] = score; G.s.hiscore = hs
	var beat := rival.filter(func(q): return score >= q[1] and old < q[1]); banner = [str(score) if par > 0 else msg, t, score > old and old > 0]; msg = "YOU'VE GONE PAST %s" % beat[0][0] if not beat.is_empty() else ("NEW BEST" if score > old and old > 0 else ("%d TICKETS" % n if n > 0 else "HAVE ANOTHER GO"))
	Au.play("level" if not beat.is_empty() else ("good" if n > 5 else "blip")); G.s.needs.fun = clampf(G.s.needs.fun + 5, 0, 100); G.advance(4); buttons()
	if not mate.is_empty() and kind in TURNS: _their_go()
func give(n: int) -> void:
	if free or not kind in TIX: return
	got += n; G.s.tix = int(G.s.get("tix", 0)) + n
func pop(tx: String, p: Vector2, c := GOLD, z := 44) -> void: pops.append([tx, p, 0.0, c, z])
# ------------------------------------------------------------ fingers
func _gui_input(e: InputEvent) -> void:
	idle_ = 0.0
	if intro:
		if (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.button_index == 1 and e.pressed and e.device != InputEvent.DEVICE_ID_EMULATION): _begin()
		return
	if e is InputEventScreenTouch:
		if e.pressed: held[e.index] = e.position; tap(e.position, e.index)
		elif held.has(e.index): held.erase(e.index); lift(e.position, e.index)
	elif e is InputEventScreenDrag and held.has(e.index): held[e.index] = e.position; drag(e.position, e.relative, e.index)
	elif e is InputEventMouseButton and e.button_index == 1 and e.device != InputEvent.DEVICE_ID_EMULATION:
		if e.pressed: held[-1] = e.position; tap(e.position, -1)
		elif held.has(-1): held.erase(-1); lift(e.position, -1)
	elif e is InputEventMouseMotion and held.has(-1) and e.device != InputEvent.DEVICE_ID_EMULATION: held[-1] = e.position; drag(e.position, e.relative, -1)
func _process(d: float) -> void:
	d = minf(d, .05); t += d; tick(d); if not intro and not on and pal_go.is_empty() and has_go():
		idle_ += d; if idle_ > 9.0: _title()
	if intro and Input.is_action_just_pressed("ui_accept"): _begin()
	for p in pops: p[2] += d
	pops = pops.filter(func(p): return p[2] < 1.0); hud.queue_redraw()
# ------------------------------------------------------------ over the top
func tx(s: String, p: Vector2, z: int, col := CREAM, mid := false, out := 10) -> float:
	var l := UI.F_TITLE.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x; var q := p - Vector2(l * .5 if mid else 0.0, 0); if out > 0: hud.draw_string_outline(UI.F_TITLE, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, out, Color(UI.INK, col.a))
	hud.draw_string(UI.F_TITLE, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, col); return l
func slab(s: String, p: Vector2, z := 30, col := CREAM, edge := GOLD) -> void: var l := UI.F_TITLE.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x; UI.bar(hud, Rect2(p, Vector2(l + 44, z * 1.5)), Color(0, 0, 0, .86), 1, Color(edge, .9), .26); hud.draw_string(UI.F_TITLE, p + Vector2(20, z * 1.12), s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, col)
func _hud() -> void:
	var m := UI.margin(); var par: int = info()[2]; if not on or par == 0: tx(info()[0], Vector2(m, 62), 48); tx(G.gbp(G.s.cash) + ("    %d TICKETS" % int(G.s.get("tix", 0)) if kind in TIX and not free else ""), Vector2(m, 98), 26, GOLD)
	if not pal_go.is_empty(): tx("%s  %d" % [str(mate.get("name", "")).to_upper(), pal_go.n], Vector2(size.x * .5, 104), 76, GOLD, true, 14)
	draw_(hud); if on and par > 10 and not self is Retro and kind != "race": tx(str(score), Vector2(size.x * .5, 84), 76, GOLD, true, 14)
	if not on and pal_go.is_empty() and not rival.is_empty(): # the board, with everybody he'll have to look in the eye
		var l := rival.duplicate(); l.append(["YOU", best]); l.sort_custom(func(x, y): return x[1] > y[1]); for i in l.size(): var me: bool = l[i][0] == "YOU"; var p := Vector2(m + i * 5, 150 + i * 46); UI.bar(hud, Rect2(p, Vector2(300, 40)), Color(GOLD, .92) if me else Color(0, 0, 0, .72), 1, Color(CREAM, .0), .26); var col := UI.INK if me else CREAM; hud.draw_string(UI.F_TITLE, p + Vector2(18, 31), "%d  %s" % [i + 1, l[i][0]], HORIZONTAL_ALIGNMENT_LEFT, -1, 27, col); hud.draw_string(UI.F_TITLE, p + Vector2(170, 31), str(l[i][1]), HORIZONTAL_ALIGNMENT_RIGHT, 108, 27, col)
	if msg != "" and (not on or t - since < 5.0 or par == 0): slab(msg, Vector2(m, size.y - 76), 28)
	for p in pops: var k: float = p[2]; tx(p[0], p[1] - Vector2(0, k * 60), int(p[4] * (1.0 + .35 * sin(minf(k * 6.0, 1.0) * PI))), Color(p[3], 1.0 - smoothstep(.6, 1.0, k)), true)
	if not banner.is_empty() and t - banner[1] < 1.8: var k := clampf((t - banner[1]) * 6.0, 0, 1); tx(banner[0], Vector2(size.x * .5, size.y * .48), int(lerpf(170, 110, k)), GOLD, true, 16)
## ------------------------------------------------------------- the prize desk, and Bev, who runs it
const PRIZE := [["cards", "Pack of trading cards", 60], ["gull_toy", "Gerald the gull", 110], ["crab_toy", "Sidney the crab", 110], ["star_toy", "Twink the starfish", 110], ["octo_toy", "Pamela the octopus", 140], ["coins", "Box of old coins", 160], ["whale_toy", "Derek the whale", 180], ["headphones", "Headphones", 260], ["bear_toy", "Big Keith the bear", 320], ["speaker", "Speaker", 420], ["camera", "Camera", 900]]
static func desk() -> void:
	var bev := {look = CastLooks.of("bev"), col = UI.BLUE}; var said := false
	while true:
		var n := int(G.s.get("tix", 0)); if not said and UI.auto.is_empty(): said = true; await UI.talk("BEV", [["Tickets on the glass, love, where I can see them." if n > 0 else "No tickets, no teddies. It's not personal.", "%d. Don't spend them all on the bear." % n if n >= 320 else ("%d. That's a start." % n if n > 0 else "You can look, though. Looking's free.")][G.s.day % 2]], bev)
		var it := []; for p in PRIZE: it.append({t = (p[1] as String).to_upper(), sub = "Somebody would like that" if (p[0] as String).ends_with("_toy") else "", right = "%d TICKETS" % p[2], off = n < p[2]})
		var i := await UI.menu("Prize desk", it, {sub = "You have %d ticket%s" % [n, "" if n == 1 else "s"], hue = UI.CORAL}); if i < 0 or i >= PRIZE.size() or n < PRIZE[i][2]: return
		var k: String = PRIZE[i][0]; G.s.tix = n - int(PRIZE[i][2]); Au.play("paper"); Au.play("good", 1.0, -3)
		if k == "cards": await Album.unwrap(Cards.pack())
		elif k.ends_with("_toy"): var g: Dictionary = G.s.get("gifts", {}); g[k] = int(g.get(k, 0)) + 1; G.s.gifts = g; UI.toast("%s is yours. Somebody would like that." % PRIZE[i][1], UI.TEAL)
		else: Goods.take(k, 1); UI.toast("%s. All yours." % PRIZE[i][1], UI.TEAL)
