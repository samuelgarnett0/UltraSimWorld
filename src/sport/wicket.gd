class_name Wicket
extends Vg
## Cricket at the Hope Road oval, twenty overs a side. He bats when his turn comes and bowls his own overs; everything he isn't part of goes by on the scoreboard.
## opt: us, foe (which clubs, -1 for the nets), skill, ours, mates [{n, tag}], auto, gate, mode "match" | "bat" | "bowl"
const TEAMS := [["Radipole Reeds", "RAD", ["2f7a5a", "f2e6c0", "24503f", "2f7a5a", 0]], ["Chesil Pebbles", "CHE", ["8f99a6", "23305c", "4a5566", "8f99a6", 0]], ["Upwey Wishing Well", "UPW", ["2f7fc0", "f2f5f7", "1f4f7a", "2f7fc0", 0]], ["Abbotsbury Swans", "ABB", ["f2f2ee", "2a2d33", "2a2d33", "f2f2ee", 0]], ["Puddletown Ducks", "PUD", ["e8b83a", "2f6b4a", "8a6a1a", "e8b83a", 0]], ["Cerne Giants", "CER", ["7a3b8a", "e8e2d0", "4a2456", "7a3b8a", 0]], ["Purbeck Marblers", "PUR", ["b8433a", "e6dccb", "6a2a26", "b8433a", 0]], ["Maiden Castle", "MAI", ["2b3a6b", "d9a23a", "1b2546", "2b3a6b", 0]]]
const S0 := -10.06; const S1 := 10.06; const CREASE := 8.84; const G_ := 9.8; const REACH := -8.75 ## stumps at each end, and where bat meets ball
const RX := 40.0; const RZ := 24.0
const FIELD := [["keeper", -18.5, .35], ["bowler", 20.0, -.9], ["point", -7.5, 15.5], ["cover", 3.5, 14.5], ["mid-off", 17.5, 9.5], ["mid-on", 17.0, -9.5], ["midwicket", 2.5, -15.0], ["square leg", -11.0, -16.0], ["fine leg", -30.0, -11.0], ["third man", -29.0, 11.0], ["long-on", 29.0, -11.5]]
class M: ## anybody on the grass
	var h: Human; var pos := Vector3.ZERO; var home := Vector3.ZERO; var to := Vector3.ZERO; var yaw := 0.0; var sp := 6.2; var act := ""; var at := 0.0; var role := ""; var v := 0.0; var nm := ""; var face := Vector3.INF
var F := []; var bats := []; var ump: M; var bt_ := []; var stage: Node3D; var kits := []; var teams := []; var sk := [.5, .5]; var names := [[], []]
var inn := []; var ii := 0; var ours_first := true; var me_bat := false; var me_out := false; var strike := 0; var mine := {r = 0, b = 0, w = 0, given = 0, balls = 0, four = 0, six = 0, c = 0}
var st := "wait"; var stt := 0.0; var bp := Vector3.ZERO; var ball: Node3D; var trail := []; var dl := {}; var ft := 0.0; var sw := {}; var path := []; var pt := 0.0; var plan := {}; var runs := 0; var rp := 0.0; var going := false; var more := false; var ends := [0, 1]; var res := {}; var tick_ := []; var tl := 0.0; var chat_ := ""; var chat_t := 0.0; var over_at := []; var aimp := Vector2(6.0, .18); var bar_ := -1.0; var kind_ := "pace"; var var_ := 0; var stumps := []; var faced := 0; var focus := Vector3.ZERO; var camp := Vector3.ZERO; var look_ := Vector3.ZERO; var fov_ := 34.0; var end_t := 0.0; var cue := ""; var cue_t := 0.0; var cue_c := Color.WHITE; var fan_mat: ShaderMaterial; static var log_ := []; var glee := 0.0; var bodies := true; var hist := []; var hold_b := false; var card := false; var card_t := 0.0; var made := ""
static func nm_(i: int) -> String: return TEAMS[i][0]
static func bat_() -> float: return clampf(.24 + Perk.p("cr_eye", .06) + G.lvl("cricket") * .0074, .2, .98) * (1.0 - clampf((30.0 - float(G.s.needs.energy)) / 120.0, 0.0, .2))
func _stage() -> void:
	super(); for c in vp.get_children(): if c is WorldEnvironment or c is DirectionalLight3D: vp.remove_child(c); c.queue_free()
	cam.environment = null; cam.far = 500.0; vp.own_world_3d = false; vp.world_3d = w.get_world_3d()
	if headless(): vp.render_target_update_mode = SubViewport.UPDATE_DISABLED # nothing to draw on, and the pretend renderer falls over trying
func build() -> void:
	R.randomize(); stage = Node3D.new(); vp.add_child(stage); stage.position = Grounds.OV + Vector3(0, .034, 0); PitchMoves.lend(); PitchMoves.lend(CricMoves.LEN); bodies = not headless() or o.get("bodies", false); kind_ = str(G.s.get("cric_bowl", "pace"))
	var us: int = o.get("us", 0); var foe: int = maxi(0, int(o.get("foe", -1))); if foe == us: foe = (us + 1) % 8
	teams = [TEAMS[us], TEAMS[foe]]; sk = [clampf(float(o.get("ours", .5)) - .02, .05, 1.0), float(o.get("skill", .5))]; for s in 2: var k: Array = teams[s][2]; kits.append({a = k[0], b = k[1], c = k[2], s = k[3], pat = 0, k = "d8e23a"})
	if Vector3(Color(kits[0].a).r - Color(kits[1].a).r, Color(kits[0].a).g - Color(kits[1].a).g, Color(kits[0].a).b - Color(kits[1].a).b).length() < .35: kits[1] = kits[1].merged({a = kits[1].b, b = kits[1].a}, true)
	for m in o.get("mates", []): names[0].append(str(m.n))
	var used := {}; for s in 2: while names[s].size() < 11: names[s].append(TcData.person(R, "m", 60.0, used).nm)
	inn = [{r = 0, w = 0, b = 0}, {r = 0, w = 0, b = 0}]; ours_first = R.randf() < .5; _things()
	match str(o.get("mode", "match")):
		"bat": me_bat = true; ii = 0; ours_first = true; _innings(true)
		"bowl": ii = 0; ours_first = false; _innings(false)
		_: _innings(ours_first)
	if bodies: _crowd()
	cam.fov = 40.0; _cam(9.0); _keys(); Au.play("open")
func side() -> int: return (0 if ours_first else 1) if ii == 0 else (1 if ours_first else 0) ## who's batting
func nets() -> bool: return o.get("mode", "match") != "match"
func S_() -> Dictionary: return inn[ii]
func _things() -> void:
	ball = Node3D.new(); stage.add_child(ball); var bm := SphereMesh.new(); bm.radius = .062; bm.height = .124; bm.radial_segments = 12; bm.rings = 6; var bi := MeshInstance3D.new(); bi.mesh = bm; bi.material_override = Toys.flat(Color("d8362f") if G.h() < 18 else Color("f6f2e6")); ball.add_child(bi)
	for e in 2: # two sets of stumps, bails on top
		var n := Node3D.new(); stage.add_child(n); n.position.x = [S0, S1][e]; var W := Toys.flat(Color("e2c48c")); var l := []; for z in 3: l.append(Toys.box(n, Vector3(.04, .72, .04), Vector3(0, .36, (z - 1) * .1), W))
		for z in 2: l.append(Toys.box(n, Vector3(.022, .022, .10), Vector3(0, .735, (z - .5) * .1), Toys.flat(Color("c8a062"))))
		stumps.append([n, l, l.map(func(q): return q.transform)])
	for i in 2: var b_ := CricMoves.bat(); stage.add_child(b_); bt_.append(b_)
func _crowd() -> void: ## whoever's come: folding chairs round the rope, and a few on their feet by the pavilion
	var n: int = clampi(int(o.get("gate", 24)), 0, 90); var st_ := Stadium.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = st_._fan(); st_.free(); mm.instance_count = n; var ch := MK.new()
	for i in n:
		var a := R.randf_range(-1.0, 1.0) * 1.05 + PI + (PI if R.randf() < .25 else 0.0); var p := Vector3(cos(a) * (RX + 1.6 + R.randf() * 1.6), -.02, sin(a) * (RZ - .2 + R.randf() * .6)); if absf(p.z) < 3.2: p.z += 5.0 * signf(p.z + .01)
		var yw := atan2(-p.x, -p.z); var q := Basis(Vector3.UP, yw); mm.set_instance_transform(i, Transform3D(q.scaled(Vector3.ONE * R.randf_range(.95, 1.1)), p)); mm.set_instance_color(i, [Color("f2ead2"), Color("2f4f86"), Color("c8443c"), Color("e0a63a"), Color("3f8a62"), Color(kits[0].a), Color("7fb4dc"), Color("d9789a"), Color("2c3444")][R.randi() % 9]); mm.set_instance_custom_data(i, Color(R.randf(), 0.0 if R.randf() < .75 else 1.0, R.randf(), 0))
	var f := MultiMeshInstance3D.new(); f.multimesh = mm; fan_mat = ShaderMaterial.new(); fan_mat.shader = Shader.new(); fan_mat.shader.code = Stadium.FANS; f.material_override = fan_mat; f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; stage.add_child(f)
	for i in (2 if nets() else 5): var h := Human.make(Look.random(R), 1); h.close_ok = false; stage.add_child(h); h.position = Vector3(-RX - 2.0 - R.randf(), -.02, -6.6 + i * 3.4); h.rotation.y = -PI * .5; h.play(["stand_a", "stand_c", "foldarms" if h.ap.has_animation("foldarms") else "stand_b", "stand_d", "idle"][i])
static func room(world: World) -> void: ## the scorebook, open on the table
	while true:
		Pro.hour(); var h := G.h(); var fit: bool = G.s.needs.energy > 12.0; var m := Pro.me("cric"); var dark := h > 20.8; var why := "Not on those legs" if not fit else "You can't hit what you can't see"
		var it := [{t = "BAT IN THE NETS", sub = "Two overs at you. No score, just the noise it makes", off = not fit or dark, why = why}, {t = "BOWL IN THE NETS", sub = "Two overs at somebody who's meant to be good", off = not fit or dark, why = why},
			{t = Pro.side("cric", int(m.team)).to_upper() if Pro.got("cric") else "PLAY FOR A CLUB", sub = "Your team. Matches, practice, who's who" if Pro.got("cric") else "Thursday evenings and Sunday mornings", col = UI.ACID}, {t = "YOU BOWL: " + str(G.s.get("cric_bowl", "pace")).to_upper(), sub = "Fast, and hope it hurts" if str(G.s.get("cric_bowl", "pace")) == "pace" else "Slow, and make them look silly"}]
		var lv := League.live("cric"); if lv >= 0: it.append({t = "WATCH FROM A DECKCHAIR", sub = "There's one on now"})
		var j := await UI.menu("Hope Road", it, {hue = Color("c9a227"), sub = "Cricket level %d" % G.lvl("cricket")}); if j < 0: return
		match j:
			0, 1: await _nets(world, ["bat", "bowl"][j]); return
			2: await Pro.open(world, "cric", true); if world.inside == null: return
			3: G.s.cric_bowl = "spin" if str(G.s.get("cric_bowl", "pace")) == "pace" else "pace"
			4: await League.watch("cric", lv)
static func play(world: World, op: Dictionary) -> Dictionary:
	var was := Outfit.on(); if world.inside != null: await world.go_out()
	Outfit.put("cric"); world.place(Grounds.OV + Vector3(-RX - 5.0, .1, -9.0)); world.player.visible = false; world.town.backs.now(Grounds.OV, 95.0)
	var r: Dictionary = await Vg.boot(Wicket.new(), op); Outfit.put(was if was != "cric" else "own"); Outfit.kit().dirt["cric"] = 45.0; world.place(Vector3(-131.0, .1, 372.4)); world.player.visible = true; world.player.rotation.y = -PI * .5; world.cam_yaw = -PI * .5; return r
static func _nets(world: World, k: String) -> void:
	var s := clampf(.10 + G.lvl("cricket") * .008, .10, .8); var r := await play(world, {foe = -1, skill = s, ours = s, mode = k, gate = 4}.merged(Pro.tests, true)); if r.get("quit", false): return
	await UI.pass_time("The nets", 40, {energy = -7.0, hygiene = -7.0, social = 5.0}); G.add_xp("cricket", 45.0 + (minf(40.0, float(r.get("runs", 0)) * 1.3) if k == "bat" else 12.0 * float(r.get("k", 0)))); G.add_xp("fitness" if k == "bat" else "strength", 20.0); UI.toast(["Somebody nodded. That's a standing ovation up here.", "Good session. You'll feel it on the stairs tomorrow.", "They've gone to look for the ball. It may be some time."].pick_random(), UI.TEAL)
func _man(l: Dictionary, r: String, x: float, z: float, detail := 1) -> M:
	var m := M.new(); m.role = r; m.pos = Vector3(x, 0, z); m.home = m.pos; m.to = m.pos; m.sp = 5.2 + R.randf() * .8
	if bodies: m.h = Human.make(l, detail); m.h.close_ok = false; stage.add_child(m.h); m.h.position = m.pos
	return m
func _hero() -> Dictionary: var l: Dictionary = G.s.look.duplicate(true); l.strip = kits[0].merged({num = 100}); return l
func _whites(s: int) -> Dictionary: var l := Pitch.look(R, kits[s], 0, false, R.randi() % 2 if R.randf() < .35 else 0); l.top = 8; l.legs = 10; l.top_pat = [0, 1.0, "ffffff"]; l.erase("num"); return l
func _innings(us: bool) -> void: ## everybody out to the middle
	for m in F + bats + ([ump] if ump else []): if m.h: m.h.queue_free()
	F = []; bats = []; tick_ = []; strike = 0; ends = [0, 1]; me_bat = us; me_out = false
	var fs := 1 if us else 0; var hb := not us
	for i in FIELD.size():
		var q: Array = FIELD[i]; var isme: bool = hb and q[0] == "bowler"; var m := _man(_hero() if isme else _whites(fs), q[0], q[1], q[2], 0 if isme else 1); m.nm = str(G.s.name) if isme else names[fs][i]; F.append(m); if q[0] == "keeper" and m.h: CricMoves.pads(m.h)
	for i in 2: var isme := us and i == 0; var m := _man(_hero() if isme else _whites(1 - fs), "bat", -9.1 if i == 0 else 9.3, 0.0 if i == 0 else -1.5, 0 if isme else 1); m.nm = str(G.s.name) if isme else names[1 - fs][i + 2]; bats.append(m); if m.h: CricMoves.pads(m.h)
	var ul := Look.random(R); ul.top = 3; ul.top_col = "f2f2ee"; ul.legs = 4; ul.legs_col = "23262e"; ul.old = true; ul.top_pat = [0, 1.0, "ffffff"]; ul.leg_pat = [0, 1.0, "ffffff"]; ul.bag = ""; ump = _man(ul, "ump", 12.4, .55)
	var s := S_()
	if nets(): _walk(); return
	if us: # he goes in somewhere in the middle
		var till := R.randi_range(48, 78); while s.b < till and s.w < 4 and not _done(): _quick(false)
		faced = 0; if _done(): _over(); return
		say("YOU'RE IN", UI.ACID, 2.0, "%d for %d after %s%s" % [s.r, s.w, ov(s.b), ". %d to win" % (inn[0].r + 1 - s.r) if ii == 1 else ""])
	else: over_at = [R.randi_range(3, 7), R.randi_range(11, 16)]; _to_my_over()
	_walk()
func _to_my_over() -> void:
	while not _done() and not (S_().b % 6 == 0 and S_().b / 6 in over_at): _quick(false)
	if not _done(): say("YOUR OVER", UI.ACID, 1.8, "They're %d for %d%s" % [S_().r, S_().w, ", chasing %d" % (inn[0].r + 1) if ii == 1 else ""])
func _done() -> bool: return S_().b >= 120 or S_().w >= 10 or (ii == 1 and S_().r > inn[0].r)
static func ov(b_: int) -> String: return "%d.%d" % [b_ / 6, b_ % 6] if b_ % 6 else str(b_ / 6)
func _quick(show_ := true) -> void: ## a ball he only watched
	var s := S_(); var e: float = sk[side()] - sk[1 - side()]; var x := R.randf(); var late := .3 if s.b > 90 else 0.0; var pw := clampf(.050 - e * .035 + late * .06, .012, .14); var r := 0
	if x < pw: s.w += 1; _tk("W", _bn(1 - strike if me_bat else strike)); _tally(0, true)
	else:
		x = R.randf() - e * .16 - late * .4; r = 6 if x < .035 else (4 if x < .145 else (2 if x < .23 else (1 if x < .60 else 0))); s.r += r; _tk(str(r) if r else ".", ""); _tally(r, false)
	if r % 2 == 1: strike = 1 - strike
	s.b += 1; if s.b % 6 == 0: strike = 1 - strike
func _bn(i: int) -> String: return bats[i].nm if bats.size() > i else ""
func _tally(_r: int, _out: bool) -> void: pass
func _tk(t_: String, _who: String) -> void: tick_.append(t_); if tick_.size() > 12: tick_.pop_front()
func _over() -> void:
	if nets(): _end(); return
	if ii == 0: say("INNINGS OVER", Color.WHITE, 2.4, "%s %d for %d. %s need %d" % [teams[side()][0], S_().r, S_().w, teams[1 - side()][0], S_().r + 1]); ii = 1; _innings(side() == 0); return
	_end()
func _walk() -> void: ## back to the marks
	st = "wait"; stt = 0.0; sw = {}; runs = 0; going = false; more = false; rp = 0.0; path = []; plan = {}; trail = []; dl = {}; bar_ = -1.0; made = ""
	var spin := _spin(); for i in F.size(): var m: M = F[i]; m.act = ""; m.at = 0.0; m.face = Vector3.INF; m.home = Vector3(FIELD[i][1], 0, FIELD[i][2]); if m.role == "keeper" and spin: m.home.x = S0 - 1.5
	F[1].home = Vector3(S1 + (4.2 if spin else 12.0), 0, -.75); for m: M in F: m.to = m.home
	ends = [0, 1] if strike == 0 else [1, 0]; for e in stumps: for i in e[1].size(): e[1][i].transform = e[2][i]
	bp = F[1].pos + Vector3(0, 1, 0)
	if me_bat and strike != 0 and not nets():
		var g := 0
		while strike != 0 and not _done() and g < 30: _quick(); g += 1
		tl = 2.0; if _done(): st = "dead"; stt = 1.2; return
		ends = [0, 1]
	if not me_bat: var b2 := bats[strike] as M; b2.to = Vector3(-9.1, 0, 0); (bats[1 - strike] as M).to = Vector3(9.3, 0, -1.5)
	else: bats[0].to = Vector3(-9.1, 0, 0); bats[1].to = Vector3(9.3, 0, -1.5)
	for i in 2: var m: M = bats[i]; if m.pos.distance_to(m.to) > 5.0: m.pos = m.to
	for m: M in F: if m.pos.distance_to(m.home) > 16.0: m.pos = m.home + (m.pos - m.home).normalized() * 7.0
	_keys()
func _spin() -> bool: return kind_ == "spin" if not me_bat else (S_().b / 6) % 3 == 1
func striker() -> M: return bats[0] if me_bat else bats[strike]
func other() -> M: return bats[1] if me_bat else bats[1 - strike]
# ------------------------------------------------------------ the thumb
func lay() -> void:
	pads = {JOY_BUTTON_A: "s", JOY_BUTTON_X: "p", JOY_BUTTON_Y: "l", JOY_BUTTON_B: "run", JOY_BUTTON_RIGHT_SHOULDER: "var"}
	if me_bat: b("s", Vector2(98, 118), 58, "HIT", "bat", Color("7fd1ff")); b("l", Vector2(214, 196), 46, "LOFT IT", "g_boost", Color("ff7a5a")); b("p", Vector2(228, 82), 42, "BLOCK", "shut", Color("ffd34d")); b("run", Vector2(98, 250), 46, "RUN", "run", Color("8ce86a"))
	else: b("s", Vector2(104, 122), 62, "BOWL", "g_seam", Color("7fd1ff")); b("var", Vector2(232, 104), 42, VARS[kind_][var_], "swap", Color("ffd34d"))
	_hides()
const VARS := {pace = ["STRAIGHT", "SWING IN", "SWING OUT", "SLOWER"], spin = ["TURN IN", "TURN OUT", "STRAIGHT ON"]}
func _keys() -> void: btn.clear(); lay()
func _hides() -> void:
	var r := bt("run"); if not r.is_empty(): r.hide = st != "play" or going and more
	var v_ := bt("var"); if not v_.is_empty(): v_.hide = st != "wait"
	for i in ["l", "p"]: var x := bt(i); if not x.is_empty(): x.hide = st == "play"
	var s := bt("s"); if not s.is_empty(): s.hide = st in ["play", "dead"]
func down(id: String) -> void:
	if st == "end" or o.get("auto", false): return
	if not me_bat:
		if id == "var" and st == "wait": var_ = (var_ + 1) % VARS[kind_].size(); snd("tick"); _keys()
		if id == "s":
			if st == "wait" and stt > .5: _runup()
			elif st == "run" and bar_ < 0.0: _let_go()
		return
	if id in ["s", "l", "p"] and st in ["fly", "run"]: _swing({s = "hit", l = "loft", p = "block"}[id])
	if id == "run" and st == "play": _run()
func quit_() -> void: finish({quit = true, k = mine.w, d = 0, a = 0})
func pauses() -> Array: return [["YOU BOWL: " + kind_.to_upper(), func(): kind_ = "spin" if kind_ == "pace" else "pace"; G.s.cric_bowl = kind_; var_ = 0; _keys(); say(kind_.to_upper(), UI.ACID, 1.0)]]
# ------------------------------------------------------------ bowling it
func _runup() -> void:
	st = "run"; stt = 0.0; ft = 0.0; bar_ = -1.0; var spin := _spin(); var h: M = F[1]; h.pos = Vector3(S1 + (4.2 if spin else 12.0), 0, -.75)
	if me_bat: # what has he got?
		var good: float = sk[1 - side()]; var len_: float = [5.2, 6.4, 3.4, 1.2, 8.6][_pick([.30 + good * .2, .24, .20 - good * .08, .10 + good * .08, .16])] + R.randfn(0, .8 * (1.2 - good)); var ln: float = [.22, -.02, .42, -.22, .75][_pick([.36 + good * .1, .22, .20, .14 - good * .06, .08 * (1.4 - good)])] + R.randfn(0, .10 * (1.2 - good))
		dl = {len = clampf(len_, .8, 11.0), line = ln, sp = (R.randf_range(13.5, 15.5) if spin else R.randf_range(18.5, 21.5) + good * 2.5), sw = 0.0 if spin else R.randf_range(-.5, .5) * good, turn = R.randf_range(-1.1, 1.1) * (.5 + good) if spin else R.randf_range(-.25, .25)}
		if not spin and R.randf() < .12: dl.sp *= .78
	else: dl = {}
func _pick(l: Array) -> int:
	var n := 0.0; for x in l: n += x
	var r := R.randf() * n; for i in l.size(): r -= l[i]; if r <= 0.0: return i
	return 0
func _rl() -> float: return .95 if _spin() else 1.85 ## how long the run-up takes, up to letting go
func _let_go() -> void: ## his thumb decides where it goes: too soon and it's short, too late and it's full, or over the line
	bar_ = stt / _rl(); var e := bar_ - 1.0; var good := bat_(); var miss := clampf(absf(e) - (.022 + good * .02), 0.0, .3); var n := (.35 + miss * 9.0) * (1.25 - good * .7) * Perk.w("cr_line", .78); var spin := _spin()
	dl = {len = clampf(aimp.x + (e * -14.0 if miss > 0.0 else 0.0) + R.randfn(0, .5 * n), .6, 12.0), line = aimp.y + R.randfn(0, .11 * n), sp = 14.8 if spin else 21.5 + Perk.p("cr_pace", .8) + G.lvl("strength") * .012 + G.lvl("fitness") * .012, sw = 0.0, turn = 0.0, best = miss <= 0.0, nb = e > .16}
	var x: String = VARS[kind_][var_]; match x:
		"SWING IN": dl.sw = -.55 - good * .5
		"SWING OUT": dl.sw = .55 + good * .5
		"SLOWER": dl.sp *= .74
		"TURN IN": dl.turn = -(.7 + good * 1.2)
		"TURN OUT": dl.turn = .7 + good * 1.2
	cue_("SPOT ON" if dl.best else ("A BIT EARLY" if e < 0 else "A BIT LATE"), UI.ACID if dl.best else Color("ffd34d"))
func _fly() -> void: ## out of the hand
	if dl.is_empty(): dl = {len = 9.5, line = R.randf_range(-.5, .8), sp = 17.0, sw = 0.0, turn = 0.0, best = false, nb = false}; cue_("TOO LATE", UI.CORAL)
	st = "fly"; ft = 0.0; stt = 0.0; var xb: float = S0 + 1.2 + dl.len; var x0 := S1 - 1.5; dl.x0 = x0; dl.xb = maxf(xb, REACH + .5); dl.ta = (x0 - dl.xb) / dl.sp; dl.zr = -.62; dl.vy = (.06 - 2.02 + .5 * G_ * dl.ta * dl.ta) / dl.ta; dl.vz = (dl.line - dl.zr) / dl.ta
	var vb: float = absf(dl.vy - G_ * dl.ta) * (.62 if not _spin() else .56); dl.vb = vb; dl.sb = dl.sp * .87; dl.vz2 = dl.vz * .45 + dl.turn; dl.tc = dl.ta + (dl.xb - REACH) / dl.sb; dl.ts = dl.ta + (dl.xb - S0) / dl.sb; Au.play("whoosh", 1.4, -14.0)
	if not me_bat: _ai_shot()
func _at(t_: float) -> Vector3: ## where a delivery is, t_ after it was let go
	if t_ <= dl.ta: var u: float = t_ / dl.ta; return Vector3(dl.x0 - dl.sp * t_, 2.02 + dl.vy * t_ - .5 * G_ * t_ * t_, dl.zr + dl.vz * t_ + dl.sw * (u * u - u) * -1.0)
	var q: float = t_ - dl.ta; var y: float = .06 + dl.vb * q - .5 * G_ * q * q; if y < .06: y = .06 + absf(sin((q) * 9.0)) * .04
	return Vector3(dl.xb - dl.sb * q, y, dl.line + (dl.vz2 - dl.sw * .8) * q)
# ------------------------------------------------------------ batting
const SWING := .21 ## from the thumb to the middle of the bat
func _swing(k: String) -> void:
	if not sw.is_empty(): return
	var d := stick; var c: Vector3 = _at(dl.tc) if dl.has("tc") else Vector3(0, .6, .1); var z := c.z; var want := 0.0 # straight back past him is 0, the off side is plus
	if d.length() > .3: want = atan2(d.x, -d.y)
	else: want = .55 if z > .30 else (-.75 if z < -.10 else (.12 if c.y < .75 else -.9))
	want = gap(want, .25 + bat_() * .55); sw = {k = k, a = want, t = ft if st == "fly" else -9.0, best = 0.0}; _play_shot(striker(), k, want, c)
func _play_shot(m: M, k: String, a: float, c: Vector3) -> void:
	var n := "c_block" if k == "block" else ("c_pull" if a < -.95 else ("c_cut" if a > 1.05 else ("c_loft" if k == "loft" else "c_drive"))); sw.clip = n; _do(m, n, float(CricMoves.LEN[n]) * float(CricMoves.HIT[n]) / SWING); if c.y > 0: pass
func _ai_shot() -> void: ## what one of theirs makes of it
	var s: float = sk[side()]; var c := _at(dl.tc); var hard: float = .10 * float(dl.best) + clampf(1.0 - absf(dl.len - 5.6) / 2.2, 0, 1) * .20 + clampf(1.0 - absf(dl.len - 1.2) / 1.2, 0, 1) * .30 + clampf(1.0 - absf(absf(c.z) - .22) / .3, 0, 1) * .08 + minf(.22, absf(dl.turn) * .11 + absf(dl.sw) * .14) + (.16 if VARS[kind_][var_] == "SLOWER" and R.randf() < .5 else 0.0)
	var hot := clampf(.35 + (S_().b / 120.0) * .4, 0, 1); var q := .62 + s * .42 - hard + R.randfn(0, .17); var a: float = (.6 if c.z > .28 else (-.9 if c.z < -.08 else R.randf_range(-.3, .3))) + R.randfn(0, .35); var k := "hit"; if dl.len < 2.0 and R.randf() < .6 or q < .40 and R.randf() < .4: k = "block"
	elif R.randf() < hot * .26: k = "loft"
	if absf(c.z) > .85: sw = {}; return
	a = gap(a, clampf(s, .3, .9)); sw = {k = k, a = a, t = maxf(0.0, dl.tc - SWING), q = q, best = 0.0, wait = dl.tc - SWING}
func _meet() -> void: ## bat and ball, or not
	var c := _at(dl.tc); bp = c; if sw.is_empty(): return
	var q := 0.0; var e: float = sw.t + SWING - dl.tc
	if sw.has("q"): q = sw.q
	else:
		var win := .060 + .062 * bat_() + (.03 if sw.k == "block" else 0.0); var a := absf(e); q = 1.0 if a < win * .55 else (lerpf(.92, .42, (a - win * .55) / (win * .75)) if a < win * 1.3 else (.24 if a < win * 1.9 else 0.0))
		var nat := .55 if c.z > .30 else (-.8 if c.z < -.10 else 0.0); if c.y > .95: nat = -1.1 if c.z < .4 else 1.2
		q -= clampf(absf(wrapf(sw.a - nat, -PI, PI)) - .9, 0.0, 2.0) * .22; if absf(c.z) > .75: q -= .35
		q += R.randfn(0, .05); cue_("PERFECT" if a < win * .55 else (("EARLY" if e < 0 else "LATE") if a < win * 2.2 else ("FAR TOO EARLY" if e < 0 else "TOO LATE")), UI.ACID if a < win * .55 else (Color("ffd34d") if a < win * 1.3 else UI.CORAL))
	sw.best = q
	if q < .14: return
	if q < .30 and sw.k != "block": # a nick
		var fine := R.randf_range(-.5, .5) if R.randf() < .7 else R.randf_range(-1.4, 1.4); _struck(PI + fine, R.randf_range(.05, .42), dl.sp * .62, false); Au.play("willow", 1.5, -8.0); return
	if sw.k == "block": _struck(sw.a * .4 + R.randfn(0, .3), .02 if q > .3 else .35, R.randf_range(2.0, 5.5), false); Au.play("willow", 1.2, -7.0); return
	var pw := lerpf(13.0, 31.0, clampf((q - .3) / .7, 0, 1)) * ((.94 + G.lvl("strength") * .0012) * Perk.w("cr_long", 1.06) if me_bat else 1.0); var up_ := 0.0
	if sw.k == "loft": up_ = R.randf_range(.50, .68) if q > .55 else R.randf_range(.8, 1.15); pw *= .93
	else: up_ = R.randf_range(-.20, -.06) if q > .42 or R.randf() < .6 else R.randf_range(.05, .55)
	_struck(sw.a + e * 1.8 * float(me_bat) + R.randfn(0, .16 * (1.2 - q)), up_, pw, true); Au.play("willow", .85 + q * .2, -4.0 + q * 4.0)
	if q > .85: shake = .35
var shake := 0.0
func _struck(a: float, el: float, v: float, clean: bool) -> void: ## off the bat: which way (0 is back past the bowler, plus is the off side), how steep, how hard
	st = "play"; pt = 0.0; runs = 0; rp = 0.0; going = false; more = false; var p := Vector3(REACH, maxf(.15, bp.y), clampf(bp.z, -.5, .5)); var d := Vector3(cos(a) * cos(el), sin(el), sin(a) * cos(el)) * v; path = []; var b_ := 0; var drag := .012
	for i in 110: # a tenth of a second at a time, ten seconds
		path.append([p, b_]); for j in 4:
			var h := .025; if p.y > .07 or d.y > 0.0: d.y -= G_ * h; d -= d * d.length() * drag * h
			else: var g := Vector3(d.x, 0, d.z); var l := g.length(); d = g.normalized() * maxf(0.0, l - (2.6 + l * .07) * h) if l > .01 else Vector3.ZERO
			p += d * h; if p.y < .06 and d.y < 0.0: p.y = .06; b_ += 1; d.y = -d.y * .42; d.x *= .84; d.z *= .84; if d.y < .5: d.y = 0.0
	_think(clean); _keys()
static func out_(p: Vector3) -> bool: return (p.x * p.x) / (RX * RX) + (p.z * p.z) / (RZ * RZ) > 1.0
func _think(clean: bool) -> void: ## who fields it, or catches it, and when
	plan = {}; var bd := -1; for i in path.size(): if out_(path[i][0]): bd = i; break
	var best := 1e9; var who: M = null; var react := .48 if clean else .32; var good: float = sk[1 - side()]
	for m: M in F:
		if m.role == "bowler" and not me_bat: m.pos = m.pos
		for i in range(1, path.size()):
			if bd >= 0 and i >= bd: break
			var p: Vector3 = path[i][0]; var tt := i * .1; var need := react + maxf(0.0, Vector2(p.x - m.pos.x, p.z - m.pos.z).length() - (.65 if tt > .5 else .5)) / m.sp
			if path[i][1] == 0 and p.y > .25 and p.y < 2.3 and need <= tt and tt > .16:
				var spare := tt - need; var pc := clampf(.46 + spare * .40 + good * .16 - (.30 if tt < .6 else 0.0), .10, .97)
				if not plan.has("ct") or tt < plan.ct: plan.ct = tt; plan.cw = m; plan.cp = p; plan.cc = R.randf() < pc
			if p.y < 1.0 and need <= tt and tt < best: best = tt; who = m; plan.gp = p; break
	plan.t = best; plan.who = who; if bd >= 0 and best > bd * .1 and not (plan.has("ct") and plan.cc and plan.ct < bd * .1): plan.bd = bd * .1; plan.six = path[bd][1] == 0
	if plan.has("ct") and plan.has("bd") and plan.ct > plan.bd: plan.erase("ct")
	if who == null and not plan.has("bd"): plan.t = 9.0; plan.who = F[1]; plan.gp = path[-1][0]
	var run_m: M = plan.cw if plan.has("ct") else plan.who
	if run_m: run_m.to = Vector3((plan.cp if plan.has("ct") else plan.gp).x, 0, (plan.cp if plan.has("ct") else plan.gp).z)
	elif plan.has("bd"): # somebody chases it anyway
		var c: Vector3 = path[bd][0]; var l := F.duplicate(); l.sort_custom(func(x, y): return x.pos.distance_to(c) < y.pos.distance_to(c)); l[0].to = Vector3(c.x, 0, c.z) * .96
	if F[0].role == "keeper" and run_m != F[0]: F[0].to = Vector3(S0 - .7, 0, 0)
	if run_m != F[1] and (not me_bat or true): F[1].to = Vector3(S1 + .9, 0, -.3)
	plan.back = plan.t + .55 + _near(plan.gp) / 21.0 + .15 if plan.has("gp") and not plan.has("bd") else 99.0
static func _near(p: Vector3) -> float: return minf(p.distance_to(Vector3(S0, 0, 0)), p.distance_to(Vector3(S1, 0, 0)))
const GAPS := [0.0, .60, 1.2, -.62, -1.3]
static func gap(a: float, k: float) -> float: ## eased towards wherever nobody's standing
	var b_ := a; for g in GAPS: if absf(g - a) < absf(b_ - a) or b_ == a: b_ = g
	return lerpf(a, b_, k) if absf(b_ - a) < .5 else a
func dur() -> float: return (2.35 - G.lvl("fitness") * .005 if me_bat else 2.25) + (.0 if runs == 0 else .12) ## one length of the pitch
func _run() -> void:
	if plan.has("bd") and pt > plan.bd: return
	if not going: going = true; rp = 0.0; snd("ui", 1.4, -8.0)
	elif not more: more = true; snd("ui", 1.7, -8.0)
	_keys()
func safe() -> float: return float(plan.get("back", 9.0)) - pt - dur() * (1.0 if not going else (2.0 - rp)) ## how much time there'd be to spare
# ------------------------------------------------------------ what came of it
func _result(r: int, how := "", at_ := "") -> void: ## the ball is dead. how: "", bowled, caught, run, lbw, wide, nb, four, six
	if st == "dead": return
	log_.append([me_bat, how if how != "" else str(r), snappedf(float(sw.get("best", -1.0)), .01), str(sw.get("k", "-")), snappedf(float(plan.get("t", -1)), .1)]); st = "dead"; stt = 1.9 if how != "" else 1.2; var s := S_(); var extra := how in ["wide", "nb"]; var wk := how in ["bowled", "caught", "run", "lbw"]; s.r += r + int(extra); if not extra: s.b += 1
	var ms := me_bat and (nets() or true)
	if ms: mine.r += r; mine.b += int(how != "wide"); mine.four += int(how == "four"); mine.six += int(how == "six"); faced += 1
	elif not me_bat: mine.given += r + int(extra); mine.balls += int(not extra); mine.w += int(wk and how != "run")
	if not nets() or not me_bat: s.w += int(wk)
	if wk: _tk("W", ""); glee = 1.0 if not me_bat else 0.0; _bowled_(how); _do(ump, "c_out", 1.0) if how != "bowled" else null
	else: _tk(("wd" if how == "wide" else ("nb" if how == "nb" else (str(r) if r else "."))), ""); _do(ump, "c_six" if how == "six" else "c_four", 1.0) if how in ["six", "four"] else null; glee = maxf(glee, .8 if how == "six" else (.5 if how == "four" else 0.0)) if me_bat else 0.0
	if r % 2 == 1 and not how in ["four", "six"]: strike = 1 - strike
	if not extra and s.b % 6 == 0 and not nets(): strike = 1 - strike; F[1].pos = F[1].pos
	var good := (wk and not me_bat) or (r >= 4 and me_bat); var tt: String = {bowled = "BOWLED", caught = "CAUGHT", run = "RUN OUT", lbw = "LEG BEFORE", wide = "WIDE", nb = "NO BALL", four = "FOUR", six = "SIX"}.get(how, "" if r == 0 else ("ONE" if r == 1 else ("TWO" if r == 2 else "%d RUNS" % r)))
	if tt != "": say(tt, UI.ACID if good else (UI.CORAL if wk or (r >= 4 and not me_bat) else Color.WHITE), 1.5 if how != "" else .9, at_ if at_ != "" else ("" if not wk or not me_bat else "%d off %d" % [mine.r, mine.b]))
	if good: Au.play("cheer" if how == "six" or wk else "clap", 1.0, -4.0)
	if wk and me_bat: me_out = true; stt = 2.4
	if wk and not me_bat: stt = 2.3; for m: M in F: if m.role != "bowler" and R.randf() < .7: _do(m, "cheer", 1.0)
	_do(F[1], "cheer", 1.0) if wk and not me_bat and how != "run" else null; _keys()
func _bowled_(how: String) -> void:
	if how in ["bowled", "run"]: var e: Array = stumps[0 if how == "bowled" else int(plan.get("end", 0))]; for i in e[1].size(): var q: Node3D = e[1][i]; q.position += Vector3(-.1 - R.randf() * .3 if i < 3 else -.3 - R.randf() * .5, 0 if i < 3 else -.70, R.randf_range(-.1, .1)) if i != 1 else Vector3.ZERO; q.rotation.z = R.randf_range(.2, .7) if i != 1 else .15; q.rotation.x = R.randf_range(-.3, .3)
	if how == "bowled": Au.play("rattle", 1.4)
func _next() -> void:
	if nets():
		if S_().b >= int(o.get("balls", 12)): _end(); return
		strike = 0; me_out = false; _walk(); return
	if _done(): _over(); return
	if me_bat and me_out:
		while not _done(): _quick(false)
		_over(); return
	if me_bat and faced >= int(o.get("faced", 20)): # he bats on, but nobody needs to see all of it
		var r0: int = S_().r; var b0: int = S_().b; while not _done(): _quick(false)
		var x := int((S_().r - r0) * .5); mine.r += x; mine.b += int((S_().b - b0) * .5); say("YOU SAW IT OUT", UI.ACID, 2.0, "%d not out" % mine.r); _over(); return
	if not me_bat and S_().b % 6 == 0:
		over_at.erase(S_().b / 6 - 1)
		if over_at.is_empty():
			while not _done(): _quick(false)
			_over(); return
		_to_my_over(); if _done(): _over(); return
	if not me_bat and strike > 1: strike = 0
	_walk()
func _end() -> void:
	st = "end"; modal = true; end_t = 0.0; zi = 0; var us: int = inn[0 if ours_first else 1].r; var them: int = inn[1 if ours_first else 0].r; res = {us = us, them = them, win = us > them, draw = false}; if us == them: var w0: int = inn[0 if ours_first else 1].w; var w1: int = inn[1 if ours_first else 0].w; res.win = w0 <= w1; res.us += int(res.win); res.them += int(not res.win); res.tie = true
	var x: float = 5.4 + minf(3.4, mine.r * .072) + mine.w * 1.05 + mine.c * .4 + (clampf(1.35 - mine.given / maxf(1.0, mine.balls), -1.0, 1.0) * .9 if mine.balls > 0 else 0.0) - (.6 if mine.r == 0 and mine.b > 0 else 0.0) + (.5 if res.win else 0.0); res.rate = clampf(x, 2.0, 10.0); res.mvp = res.win and res.rate >= 8.3
	if o.get("auto", false) and headless(): _after()
func line_() -> String: return "%d off %d%s" % [mine.r, mine.b, ", %d for %d" % [mine.w, mine.given] if mine.balls > 0 else ""]
func _after() -> void: finish({game = "cric", win = res.win, draw = res.draw, score = [res.us, res.them], k = mine.w, a = 0, d = 0, runs = mine.r, rate = res.rate, mvp = res.mvp, secs = t, line = line_()})
func back() -> void:
	if st == "end": _after()
	else: super.back()
# ------------------------------------------------------------ every moment
func cue_(s: String, c: Color) -> void: cue = s; cue_c = c; cue_t = 1.1
func _do(m: M, n: String, s := 1.0) -> void:
	if m == null: return
	m.act = n; m.at = float(CricMoves.LEN.get(n, PitchMoves.LEN.get(n, 1.4))) / s; if m.h and m.h.ap.has_animation(n): m.h.play(n, s, true)
func tick(d: float) -> void:
	stt += d if st != "dead" and st != "end" else 0.0; cue_t -= d; tl -= d; shake = maxf(0.0, shake - d); glee = maxf(0.0, glee - d * .3); if fan_mat: fan_mat.set_shader_parameter("joy", clampf(glee, 0, 1))
	if not headless(): w.dn.follow(d, G.h(), Grounds.OV)
	hum(.05 + glee * .35)
	if o.get("auto", false): _robot()
	match st:
		"wait": if not me_bat: aimp.x = clampf(aimp.x + stick.y * d * 5.0, .6, 10.0); aimp.y = clampf(aimp.y - stick.x * d * .9, -.6, .8)
		"run": _running(d)
		"fly": _flying(d)
		"play": _playing(d)
		"dead":
			stt -= d; if path.size() and not plan.get("held", false): pt += d; bp = _on(pt)
			if stt <= 0.0: _next()
		"end": end_t += d
	if st == "wait" and me_bat and stt > 1.5: _runup()
	for m: M in F + bats + [ump]: _body(m, d)
	ball.position = bp + Vector3(0, .01, 0); ball.visible = not (st == "wait" or (st == "run")) or plan.get("held", false); for i in 2: bt_[i].visible = bodies; if bodies: _bat(bt_[i], bats[i])
	if st in ["fly", "play"]: trail.append(bp); if trail.size() > 14: trail.pop_front()
	_cam(d)
func _running(_d: float) -> void:
	var L := _rl(); var b0: M = F[1]; var spin := _spin(); var x0 := S1 + (4.2 if spin else 12.0); var lead: float = float(CricMoves.LEN.c_bowl) * CricMoves.LET / 1.25; var u := clampf(stt / L, 0, 1); b0.pos = Vector3(lerpf(x0, S1 - .9, u * u * .35 + u * .65), 0, -.75); b0.to = b0.pos; b0.yaw = PI * .5; b0.v = 6.4 if not spin else 3.2
	if stt > L - lead and b0.act != "c_bowl": _do(b0, "c_bowl", 1.25)
	if stt > L - .55 and me_bat and striker().act == "" and sw.is_empty(): _do(striker(), "c_up", .8); striker().at = 3.0
	if not me_bat and stt > L - .55 and striker().act == "": _do(striker(), "c_up", .8); striker().at = 3.0
	if stt >= L + (0.0 if me_bat or bar_ >= 0.0 else .22): _fly()
func _flying(d: float) -> void:
	var was := ft; ft += d; bp = _at(ft); var b0: M = F[1]; if b0.act == "": b0.to = Vector3(S1 - 3.4, 0, -1.2)
	else: b0.pos.x -= d * 2.4; b0.to = b0.pos
	if was <= dl.ta and ft > dl.ta: Au.play("thud", 1.7, -10.0)
	if sw.has("wait") and ft >= sw.wait: sw.erase("wait"); _play_shot(striker(), sw.k, sw.a, _at(dl.tc))
	if was < dl.tc and ft >= dl.tc: _meet(); if st != "fly": if me_bat == false and dl.get("nb", false): plan.nb = true
	if st != "fly": return
	if ft >= dl.ts and was < dl.ts:
		var c := _at(dl.ts); if absf(c.z) < .16 and c.y < .76: 
			if sw.get("k", "") == "block" and R.randf() < .45: _result(0, "lbw", "Plumb. Even you'd have given it")
			else: _result(0, "bowled" if not dl.get("nb", false) else "nb")
			return
	if bp.x < F[0].pos.x + .4 or ft > dl.ts + 1.2:
		plan.held = true; _do(F[0], "f_grab", 1.2); Au.play("thud", 1.9, -10.0); var wide := absf(dl.line) > .82 and sw.is_empty(); _result(0, "nb" if dl.get("nb", false) else ("wide" if wide else ""), ""); if not wide and me_bat and sw.is_empty() and R.randf() < .5: say("LEFT ALONE", Color("c9d3e2"), .8)
func _on(t_: float) -> Vector3: var i := clampi(int(t_ * 10.0), 0, path.size() - 2); return (path[i][0] as Vector3).lerp(path[i + 1][0], clampf(t_ * 10.0 - i, 0, 1))
func _playing(d: float) -> void:
	var was := pt; pt += d
	if not plan.has("thr"): bp = _on(pt)
	if plan.has("ct") and was < plan.ct and pt >= plan.ct:
		var m: M = plan.cw; m.pos = Vector3(plan.cp.x, 0, plan.cp.z).lerp(m.pos, .3); _do(m, "f_grab" if plan.cp.y > .8 else "f_low", 1.2)
		if plan.cc and not plan.get("nb", false): plan.held = true; bp = plan.cp; mine.c += 0; _result(0, "caught", "%s, %s" % [m.nm, m.role] if not me_bat else ("%s takes it at %s. %d off %d" % [m.nm, m.role, mine.r, mine.b + 1])); return
		if not plan.get("nb", false): say("DROPPED", UI.ACID if me_bat else UI.CORAL, .9, m.nm); path = [[plan.cp, 1]]; for i in 30: path.append([Vector3(plan.cp.x, .06, plan.cp.z), 1])
		plan.erase("ct"); plan.t = pt + .9; plan.gp = Vector3(plan.cp.x, .06, plan.cp.z); plan.who = m; plan.back = plan.t + .55 + _near(plan.gp) / 21.0 + .15; plan.erase("bd"); m.to = Vector3(plan.cp.x, 0, plan.cp.z); var keep := pt; pt = keep
	if plan.has("bd") and pt >= plan.bd: _result(6 if plan.six else 4, "six" if plan.six else "four"); return
	if not plan.has("thr") and pt >= plan.t and not plan.has("bd"): # got it
		if not plan.has("got"): plan.got = pt; var m: M = plan.who; _do(m, "c_miss", 1.6); Au.play("thud", 1.7, -12.0)
		bp = plan.gp; if pt >= plan.got + .32:
			plan.thr = pt; plan.end = 0; if going: var far: M = other() if ends[bats.find(other())] == 0 else striker(); plan.end = 0 if plan.gp.distance_to(Vector3(S0, 0, 0)) < plan.gp.distance_to(Vector3(S1, 0, 0)) * 1.4 or far == null else 1
			_do(plan.who, "f_throw", 1.5); plan.tt = plan.gp.distance_to(Vector3([S0, S1][plan.end], 0, 0)) / 21.0 + .12
	if plan.has("thr"):
		var u := clampf((pt - plan.thr - .12) / plan.tt, 0, 1); var e := Vector3([S0, S1][plan.end], .8, 0); bp = plan.gp.lerp(e, u) + Vector3(0, .8 + 4.0 * minf(plan.tt, 1.2) * u * (1 - u) - .8 * u * u, 0) * float(u > 0.0)
		if u >= 1.0:
			if going and not plan.has("safe"): # is whoever's running to that end home?
				if rp < .97: _do(F[0 if plan.end == 0 else 1], "c_bails", 1.3); _result(runs, "run", "Miles out" if rp < .8 else "By a whisker"); return
			plan.safe = true; if not going: plan.held = true; _result(runs); return
	if going:
		rp += d / dur(); if rp >= 1.0: runs += 1; ends = [ends[1], ends[0]]; rp = 0.0; going = more; more = false; _keys()
	elif not me_bat or o.get("auto", false):
		if safe() > .30 and pt > .25: _run()
	if plan.has("bd") and not going and pt > .6 and me_bat and false: pass
	if me_bat: var r := bt("run"); if not r.is_empty(): var s := safe(); r.col = Color("8ce86a") if s > .45 or plan.has("bd") else (Color("ffd34d") if s > -.1 else Color("ff5a4a"))
func _body(m: M, d: float) -> void:
	if m == null: return
	m.at -= d; if m.at <= 0.0 and m.act != "": m.act = ""
	var isb := m.role == "bat"
	if isb and st in ["play", "dead"] and (going or runs > 0 or rp > 0.0): # up and down the pitch
		var i := bats.find(m); var e: int = ends[i]; var a := Vector3([-CREASE, CREASE][e], 0, 0 if false else (1.25 if i == 0 else -1.45)); var b_ := Vector3([CREASE, -CREASE][e], 0, a.z); var u := rp if going else 0.0; var p := a.lerp(b_, u); var dv := (p - m.pos).length() / maxf(d, .001)
		m.v = clampf(dv, 0, 7.5); if dv > 1.0: m.yaw = atan2(-(b_.x - a.x), 0) if going else m.yaw
		m.pos = m.pos.move_toward(p, d * 9.0); if going: m.act = ""
	elif st == "run" and m.role == "bowler": pass
	else:
		var g := m.to - m.pos; g.y = 0; var l := g.length(); var sp := m.sp if st in ["play", "fly"] else (3.4 if l > 6.0 else 1.7); if l > .12 and (m.act == "" or m.act == "c_miss" and false): var st_ := minf(l, sp * d); m.pos += g / l * st_; m.v = st_ / maxf(d, .001); m.yaw = lerp_angle(m.yaw, atan2(-g.x, -g.z), 1.0 - exp(-10.0 * d))
		else:
			m.v = 0.0; var ty := m.yaw
			if isb: ty = PI if m == striker() else atan2(-(-10.0 - m.pos.x), 0.0) # side on, or looking down the pitch
			if not isb and m.act != "c_bowl": var f2 := (Vector3(S0, 0, 0) if st in ["wait", "run", "fly"] and m.role != "keeper" else (Vector3(S1, 0, 0) if m.role == "keeper" and st != "play" else bp)) - m.pos; f2.y = 0; if f2.length() > .4: ty = atan2(-f2.x, -f2.z)
			m.yaw = lerp_angle(m.yaw, ty, 1.0 - exp(-9.0 * d))
	if m.h == null: return
	m.h.position = m.pos; m.h.rotation.y = m.yaw; if m.act != "" and m.act != "c_up": return
	if m.act == "c_up": return
	if m.v > .3: m.h.go(m.v)
	elif isb: m.h.play("c_stand" if m == striker() and st in ["wait", "run"] else "c_wait")
	elif m.role == "keeper" and st in ["wait", "run", "fly"]: m.h.play("c_crouch")
	elif m.role != "ump" and st in ["run", "fly"]: m.h.play("f_ready")
	else: m.h.play("idle")
func _bat(n: Node3D, m: M) -> void:
	if m.h.cur.begins_with("c_"): CricMoves.put(n, m.h); return
	var S := m.h.skel; var X := S.global_transform; var p := X * (S.get_bone_global_pose(7) * Vector3(0, -.08, 0)); var f := -m.h.global_basis.z; var dn := (f * .55 + Vector3.DOWN * .6).normalized(); var y := -dn; var x := m.h.global_basis.x; n.global_transform = Transform3D(Basis(x, y, x.cross(y)), p + dn * .10)
func _cam(d: float) -> void:
	if headless(): return
	var B := stage.position; var P: Vector3; var L: Vector3; var fv := 33.0; var k := 3.0; var wide := size.x / size.y > 1.5
	if me_bat: P = Vector3(-17.4, 3.15, -.75); L = Vector3(2.0, .55, .1)
	else: P = Vector3(24.5, 4.6, -1.3); L = Vector3(-7.0, .3, .1); fv = 30.0
	if st in ["play", "dead"] and path.size() and pt > .12:
		var q := Vector3(bp.x, minf(bp.y, 9.0), bp.z); L = q * .92 + Vector3(0, .6, 0); P = (Vector3(-21.0, 8.4, -1.0) if me_bat else Vector3(26.0, 9.0, -1.0)) + Vector3(q.x * .25, 0, q.z * .35); fv = clampf(1150.0 / maxf(18.0, P.distance_to(q)), 24.0, 46.0); k = 4.5
	if st == "end": P = Vector3(-24, 7, 16); L = Vector3(0, 1, 0); fv = 40.0; k = 1.2
	if not wide: fv *= 1.25
	var u := 1.0 - exp(-d * k); camp = P if d > 5.0 else camp.lerp(P, u); look_ = L if d > 5.0 else look_.lerp(L, 1.0 - exp(-d * k * 1.8)); fov_ = fv if d > 5.0 else lerpf(fov_, fv, u); var sh := Vector3(R.randf_range(-1, 1), R.randf_range(-1, 1), 0) * shake * .08; cam.fov = fov_; cam.transform = Transform3D(Basis(), camp + B + sh).looking_at(look_ + B)
func at(v: Vector3) -> Vector2: return super(v + stage.position)
func seen(v: Vector3) -> bool: return super(v + stage.position)
var rob := 0.0
func _robot() -> void: ## for when nobody's holding it
	if me_bat:
		if st == "fly" and sw.is_empty():
			if rob == 0.0: rob = dl.tc - SWING + R.randfn(0, float(o.get("shaky", .07)))
			if ft >= rob: _swing("loft" if R.randf() < .3 else "hit"); rob = 0.0
		elif st != "fly": rob = 0.0
	else:
		if st == "wait" and stt > .7: aimp = Vector2([5.6, 6.2, 1.4][R.randi() % 3], [.2, 0.0, .3][R.randi() % 3]); var_ = R.randi() % VARS[kind_].size(); rob = _rl() * (1.0 + R.randfn(0, float(o.get("shaky", .07)) * .6)); _runup()
		elif st == "run" and bar_ < 0.0 and stt >= rob: _let_go()
# ------------------------------------------------------------ drawn over the top
func paint(c: Control) -> void:
	var k := K(); if st == "end": _full(c); return
	var x := UI.margin() * .5 + 14 * k; var y := 12 * k; var s := S_(); var sd := side(); c.draw_rect(Rect2(x, y, 6 * k, 36 * k), Color(kits[sd].a)); c.draw_rect(Rect2(x + 6 * k, y, 232 * k, 36 * k), Color("10182a")); tx(c, Vector2(x + 18 * k, y + 26 * k), teams[sd][1] if not nets() else "NETS", 21, Color.WHITE, 0, null, 0); tx(c, Vector2(x + 128 * k, y + 27 * k), "%d-%d" % [s.r, s.w] if not nets() or not me_bat else str(s.r), 25, UI.ACID, 1, null, 0); tx(c, Vector2(x + 226 * k, y + 26 * k), "%s ov" % ov(s.b) if not nets() else "%d left" % (int(o.get("balls", 12)) - s.b), 17, Color("c9d3e2"), 2, UI.F_BOLD, 0)
	var yy := y + 40 * k; var l2 := ("%s need %d off %d" % [teams[sd][1], inn[0].r + 1 - s.r, 120 - s.b]) if ii == 1 and not nets() else ("Batting first" if not nets() else ("Practice" if me_bat else "Practice")); c.draw_rect(Rect2(x, yy, 238 * k, 26 * k), Color(.06, .09, .16, .82)); tx(c, Vector2(x + 12 * k, yy + 19 * k), l2, 16, Color.WHITE, 0, UI.F_BOLD, 0)
	c.draw_rect(Rect2(x, yy + 29 * k, 238 * k, 26 * k), Color(.06, .09, .16, .82)); tx(c, Vector2(x + 12 * k, yy + 48 * k), "You: %d off %d" % [mine.r, mine.b] if me_bat else "You: %d for %d off %d" % [mine.w, mine.given, mine.balls], 16, UI.ACID, 0, UI.F_BOLD, 0)
	for i in mini(8, tick_.size()): # the last few balls
		var q: String = tick_[tick_.size() - mini(8, tick_.size()) + i]; var p := Vector2(x + 262 * k + i * 30 * k, y + 18 * k); c.draw_circle(p, 13 * k, Color("c8323a") if q == "W" else (Color("2f7a4f") if q in ["4", "6"] else Color(.06, .09, .16, .85))); tx(c, p + Vector2(0, 6 * k), "•" if q == "." else q, 15, Color.WHITE, 1, UI.F_BOLD, 0)
	if trail.size() > 2 and st in ["fly", "play"]: for i in range(1, trail.size()): if seen(trail[i]) and seen(trail[i - 1]): c.draw_line(at(trail[i - 1]), at(trail[i]), Color(1, 1, 1, .5 * i / trail.size()), 3.5 * k, true)
	if st == "fly" and me_bat:
		var q := Vector3(dl.xb, .02, dl.line); if ft < dl.ta: _spot(c, q, .26, Color(1, 1, 1, .75))
		if sw.is_empty(): var z := at(Vector3(REACH, .75, 0)); var left: float = dl.tc - SWING - ft; if left > -.12: var r0 := 30.0 * k; c.draw_arc(z, r0, 0, TAU, 40, Color(1, 1, 1, .8), 3.0 * k, true); c.draw_arc(z, r0 + maxf(0.0, left) * 150.0 * k, 0, TAU, 48, UI.ACID if absf(left) < .06 else Color(UI.ACID, .55), 4.5 * k, true)
	if not me_bat and st in ["wait", "run"]: _spot(c, Vector3(S0 + 1.2 + aimp.x, .02, aimp.y), .30, UI.ACID)
	if not me_bat and st == "run": _meter(c)
	if not me_bat and st == "wait" and mine.balls < 2: tx(c, Vector2(size.x * .5, size.y - 40 * k), "Left thumb: where it lands. BOWL to run in, then tap again on the line", 18, Color.WHITE, 1, UI.F_BOLD)
	if me_bat and faced < 2 and st in ["wait", "run"]: tx(c, Vector2(size.x * .5, size.y - 40 * k), "Tap when the ring closes. Left thumb picks where it goes", 18, Color.WHITE, 1, UI.F_BOLD)
	if me_bat and st == "play" and pt > .5 and not plan.has("bd") and not going and safe() > .5 and runs == 0: tx(c, Vector2(size.x * .5, size.y - 60 * k), "THERE'S ONE THERE", 24, Color("8ce86a"), 1)
	if cue_t > 0.0: tx(c, at(Vector3(REACH, 2.6, 0)) if me_bat and st != "play" else Vector2(size.x * .5, size.y * .72), cue, 25, Color(cue_c, clampf(cue_t * 3.0, 0, 1)), 1)
func _spot(c: Control, q: Vector3, r: float, col: Color) -> void:
	var p := PackedVector2Array(); for i in 25: p.append(at(q + Vector3(cos(TAU * i / 24.0) * r * 1.5, 0, sin(TAU * i / 24.0) * r)))
	c.draw_polyline(p, col, 3.5 * K(), true)
func _meter(c: Control) -> void:
	var k := K(); var r := Rect2(size.x * .5 - 170 * k, size.y - 74 * k, 340 * k, 20 * k); c.draw_rect(r.grow(4 * k), Color(.06, .09, .16, .85)); var u := clampf((stt if bar_ < 0.0 else bar_ * _rl()) / _rl() / 1.22, 0, 1); var z := 1.0 / 1.22; var g := (.022 + bat_() * .02) / 1.22; c.draw_rect(Rect2(r.position.x + r.size.x * (z - g * 3.0), r.position.y, r.size.x * g * 6.0, r.size.y), Color("c8963a")); c.draw_rect(Rect2(r.position.x + r.size.x * (z - g), r.position.y, r.size.x * g * 2.0, r.size.y), Color("5ad27a")); c.draw_rect(Rect2(r.position.x + r.size.x * u - 3 * k, r.position.y - 7 * k, 6 * k, r.size.y + 14 * k), Color.WHITE)
func _full(c: Control) -> void:
	var k := K(); c.draw_rect(Rect2(Vector2.ZERO, size), Color(.03, .05, .10, minf(.80, end_t * 1.4))); if end_t < .3: return
	var m := size.x * .5; var y := size.y * .5 - 200 * k
	if nets(): tx(c, Vector2(m, y + 50 * k), "NETS DONE", 46, UI.ACID, 1); tx(c, Vector2(m, y + 130 * k), "%d runs off %d balls" % [mine.r, mine.b] if me_bat else "%d wickets, %d runs, %d balls" % [mine.w, mine.given, mine.balls], 30, Color.WHITE, 1)
	else:
		tx(c, Vector2(m, y + 46 * k), ("YOU WIN" if res.win else "YOU LOSE") + (", ON WICKETS" if res.get("tie", false) else ""), 46, UI.ACID if res.win else (Color.WHITE if res.draw else UI.CORAL), 1)
		for i in 2: var a: Dictionary = inn[(0 if ours_first else 1) if i == 0 else (1 if ours_first else 0)]; var q := Rect2(m - 280 * k, y + (76 + i * 66) * k, 560 * k, 58 * k); c.draw_rect(q, Color("10182a")); c.draw_rect(Rect2(q.position, Vector2(8 * k, q.size.y)), Color(kits[i].a)); tx(c, q.position + Vector2(26 * k, 38 * k), teams[i][0], 25, Color.WHITE, 0); tx(c, q.position + Vector2(536 * k, 39 * k), "%d-%d" % [a.r, a.w], 31, UI.ACID, 2)
		tx(c, Vector2(m, y + 252 * k), "You: " + line_(), 25, Color.WHITE, 1); tx(c, Vector2(m, y + 286 * k), "%.1f out of ten%s" % [res.rate, "   Player of the match" if res.mvp else ""], 20, Color("ffd34d"), 1, UI.F_BOLD)
	ib(c, Rect2(m - 120 * k, minf(y + 320 * k, size.y - 70 * k), 240 * k, 56 * k), "DONE", _after, Color("2f7a4f"), "", false, 26)
