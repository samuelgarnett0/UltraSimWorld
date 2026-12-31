class_name TopCorner
extends Vg
## Top Corner: the football game. Pick a club, or build your own a player at a time. Friendlies, a season, a cup, spot kicks. The match itself is Pitch; what it looks like is Stadium.
## opt: home, away, skill 0 to 1, mode (friendly season cup pens), auto, ranked, rival
var g: Pitch; var st: Stadium; var stage: Node3D; var phase := "menu"; var page := "play"; var sk := .5; var mode := "friendly"; var mine := "albion"; var foe := "rovers"; var made := {}; var acc := 0.0; var focus := Vector3.ZERO; var zoom := 1.0; var hold := {}; var banner := {}; var res := {}; var att := true; var replay := 0.0; var kits := []; var pick := 0; var mins := 150.0; var sky := 0; var goal_t := 0.0; var sel := -1; var said := {}; var camk := 0.0; var shake := 0.0; var teams := []; var pw := 0.0; var end_t := 0.0
const LV := [["Pub", .15], ["Semi-pro", .38], ["Pro", .60], ["Elite", .82], ["Unfair", 1.0]]; const LENS := [["4 min", 120.0], ["6 min", 180.0], ["8 min", 240.0], ["12 min", 360.0]]; const SKY := ["Afternoon", "Under the lights", "Raining"]; const CUPR := ["Last 16", "Quarter-final", "Semi-final", "Final"]
static func rec() -> Dictionary:
	if not G.s.has("tc"):
		var r := RandomNumberGenerator.new(); r.randomize(); var own := []; var F: Array = Pitch.FORM["4-4-2"]; for i in 11: var e := TcData.person(r, "k" if i == 0 else F[i - 1][2], r.randf_range(56, 66), {}); own.append(e)
		G.s.tc = {club = "albion", lvl = 1, len = 1, coins = 500, w = 0, d = 0, l = 0, own = own, bench = [], form = "4-4-2", nm = "Your Eleven", kit = "albion", market = [], md = -1, cups = 0, titles = 0}
	return G.s.tc
func build() -> void:
	modal = true; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; shown.visible = false; var r := rec(); sk = o.get("skill", LV[r.lvl][1]); mins = LENS[r.len][1] * .5; mine = o.get("home", r.club); foe = o.get("away", "rovers"); mode = o.get("mode", "friendly"); tune("battle", -24.0)
	if o.has("home") or o.get("auto", false): kick_off()
# ------------------------------------------------------------ a match
func eleven(id: String) -> Array:
	if id != "own": return TcData.squad(id)
	var l: Array = rec().own.duplicate(true); var N: Array = TcData.NUMS[rec().form]; for i in l.size(): l[i].num = N[i]
	return l
func shape(id: String) -> String: return rec().form if id == "own" else str(TcData.CLUBS[id][5])
func nm(id: String) -> String: return rec().nm if id == "own" else str(TcData.CLUBS[id][0])
func sh(id: String) -> String: return "YOU" if id == "own" else str(TcData.CLUBS[id][1])
func kitid(id: String) -> String: return rec().kit if id == "own" else id
func rating(id: String) -> int:
	if id != "own": return int(TcData.CLUBS[id][2])
	var t_ := 0.0; for e in rec().own: t_ += float(e.q)
	return int(t_ / 11.0)
func kick_off() -> void:
	if stage: stage.free()
	stage = Node3D.new(); vp.add_child(stage); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; shown.visible = true; modal = false; phase = "play"; banner = {}; res = {}; said = {}; made.erase("start"); goal_t = 0.0; replay = 0.0
	g = Pitch.new(); g.R.randomize(); g.dur = mins; g.human = 0; levels = true; g.skill = [mates_at(.62), foes_at(sk)]; g.cup = mode in ["cup", "pens"] or o.get("cup", false); teams = [mine, foe]; g.team(0, eleven(mine), shape(mine)); g.team(1, eleven(foe), shape(foe)); var a := TcData.kit(kitid(mine)); var b_ := TcData.kit(kitid(foe), false, 1); if TcData.clash(a, b_): b_ = TcData.kit(kitid(foe), true, 1)
	kits = [a, b_]; g.start(R.randi() % 2); if mode == "pens": g.clock = 5400.0; g.half = 2; g._whistle()
	if o.get("auto", false): g.human = -1
	st = Stadium.new(); stage.add_child(st); st.bodies = not headless() or o.get("bodies", false); st.lay(g, kits, {night = sky == 1, rain = sky == 2, crowd = .55 + rating(foe) * .004}); _light(); focus = Vector3.ZERO; Au.play("whistle"); g.ev.clear(); _names()
func _light() -> void:
	env.background_mode = Environment.BG_COLOR; env.background_color = [Color("a9d3ee"), Color("0c1424"), Color("8c99a8")][sky]; env.ambient_light_color = [Color("b4c2dc"), Color("8f9fc4"), Color("a7b2c2")][sky]; env.ambient_light_energy = [.80, .72, .86][sky]; sun.light_color = [Color("fff0d2"), Color("eef4ff"), Color("dfe6ee")][sky]; sun.light_energy = [1.05, 1.0, .55][sky]; sun.rotation_degrees = [Vector3(-48, 28, 0), Vector3(-66, 10, 0), Vector3(-75, 0, 0)][sky]; sun.directional_shadow_max_distance = 78.0; cam.far = 320.0; env.fog_enabled = sky == 2; env.fog_light_color = Color("9aa6b4"); env.fog_density = .006
	if sky == 2 and not headless(): # rain
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var q := QuadMesh.new(); q.size = Vector2(.025, .9); mm.mesh = q; mm.instance_count = 420; for i in 420: mm.set_instance_transform(i, Transform3D(Basis(), Vector3(R.randf_range(-26, 26), R.randf_range(0, 16), R.randf_range(-14, 14))))
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = "shader_type spatial; render_mode unshaded, cull_disabled, depth_draw_never; void vertex(){ float s = fract(sin(float(INSTANCE_ID) * 91.7) * 437.5); VERTEX.y += 16.0 * (1.0 - fract(TIME * (1.1 + s * .4) + s)) - MODEL_MATRIX[3].y; } void fragment(){ ALBEDO = vec3(.85,.9,1.0); ALPHA = .30; }"; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3(-30, -20, -20), Vector3(60, 60, 40)); st.add_child(mi); made.rain = mi
	else: made.erase("rain")
func lay() -> void:
	pads = {JOY_BUTTON_A: "p", JOY_BUTTON_B: "s", JOY_BUTTON_X: "l", JOY_BUTTON_Y: "t", "rt": "run", JOY_BUTTON_RIGHT_SHOULDER: "sk", JOY_BUTTON_LEFT_SHOULDER: "sw"}
	b("s", Vector2(92, 210), 52, "SHOOT", "g_ball", Color("ff7a5a"), true); b("p", Vector2(196, 112), 48, "PASS", "swap", Color("7fd1ff"), true); b("t", Vector2(196, 226), 40, "THROUGH", "run", Color("8ce86a"), true); b("l", Vector2(300, 142), 38, "LOB", "g_boost", Color("ffd34d"), true); b("run", Vector2(80, 92), 46, "SPRINT", "sneak", Color("e8edf2")); b("sk", Vector2(300, 240), 32, "SKILL", "star", Color("c9a0ff")); b("sw", Vector2(384, 210), 30, "SWITCH", "people", Color("e8edf2"))
func _labels() -> void: ## the same thumbs do different jobs without the ball
	var has: bool = g.own != null and g.own.side == 0 or g.phase in ["set", "pens"] and (g.dead.get("s", 0) == 0 or g.phase == "pens"); if has == att and made.has("lab"): return
	att = has; made.lab = true; for q in [["s", "SHOOT", "TACKLE", "g_ball", "g_sword"], ["l", "LOB", "SLIDE", "g_boost", "sneak"], ["p", "PASS", "PRESS", "swap", "fight"], ["t", "THROUGH", "SWITCH", "run", "people"]]: var x := bt(q[0]); if not x.is_empty(): x.tx = q[1] if has else q[2]; x.icon = {"g_sword": "fight", "fight": "people", "people": "swap"}.get(q[4], q[4]) if not has else q[3]
	for k in ["sk", "sw"]: var x := bt(k); if not x.is_empty(): x.hide = not has if k == "sk" else true
# ------------------------------------------------------------ thumbs
func down(id: String) -> void:
	if phase != "play" or g.phase == "goal": if goal_t > 1.0: _skip()
	if phase != "play": return
	if att:
		if id in ["s", "l"]: hold[id] = t
	else:
		match id:
			"s": g.cmd("poke")
			"l": g.cmd("slide")
			"t", "sw": g.switch_(); snd("ui", 1.3, -10.0)
	if id == "sk": g.cmd("skill")
	if g.phase == "pens" and g.pens.st == "aim" and g.pens.by.side != 0: g.pens.dive = stick.y
func eased() -> void: if g: g.skill = [mates_at(.62), foes_at(sk)]
func turn_(v: Vector2) -> Vector2: return v # which way is up, if the camera moves about
func foot_() -> String: return "+%d coins%s" % [res.coins, "  and the cup" if res.has("cup") else ("  You finish %d%s" % [res.season, ["st", "nd", "rd"][res.season - 1] if res.season < 4 else "th"] if res.has("season") else "")]
func up(id: String, drag_: Vector2, secs: float) -> void:
	if phase != "play": return
	var aim := turn_(drag_) if drag_.length() > .3 else Vector2.ZERO; if joyed: aim = Vector2.ZERO
	if id in ["s", "l"] and hold.has(id): g.cmd("shoot" if id == "s" else "lob", clampf(secs / .85, .12, 1.0), aim); hold.erase(id); return
	if att and id == "p": g.cmd("pass", clampf(secs / .8, .2, 1), aim)
	if att and id == "t": g.cmd("thru", clampf(secs / .8, .2, 1), aim)
func tapped(_p: Vector2) -> void: if goal_t > 1.0: _skip()
func _skip() -> void: if replay > 0.0 and st.play >= 0.0: st.play = -1.0; replay = 0.0; goal_t = 0.0; g.pt = 9.0; for n: Human in st.h: n.cur = ""
func back() -> void:
	match phase:
		"menu": if page != "play": page = "play"; zi = 0
		else: quit_()
		"end": _after()
func quit_() -> void:
	if phase == "menu": finish({quit = true, seen = true}); return
	super.quit_()
func pauses() -> Array: return [["SHAPE: " + g.form[0], func(): var l: Array = Pitch.FORM.keys().filter(func(f): return Pitch.FORM[f].size() == 10); g.reform(0, l[(l.find(g.form[0]) + 1) % l.size()]); say(g.form[0], UI.ACID, 1.0)], [["SIT BACK", "NORMAL", "ALL OUT ATTACK"][int(g.mood[0]) + 1], func(): g.mood[0] = 0.0 if g.mood[0] < 0 else (1.0 if g.mood[0] == 0.0 else -1.0); say(["SITTING BACK", "AS YOU WERE", "EVERYBODY UP"][int(g.mood[0]) + 1], UI.ACID, 1.0)]] if g and phase == "play" else []
# ------------------------------------------------------------ every moment
func tick(d: float) -> void:
	if st: hum((.34 if st.grand else .12) + clampf(st.joy, 0.0, 1.4) * (.45 if st.grand else .3))
	shake = maxf(0.0, shake - d * 2.0); banner.t = banner.get("t", 0.0) - d; if phase == "end": end_t += d; st.show_(d); _cam(d); return
	if phase != "play": return
	if goal_t > 0.0 and st.play >= 0.0:
		st.show_(d); _cam(d); replay -= d
		if st.play < 0.0: goal_t = 0.0; g.pt = 9.0
		return
	var s := stick; if s.length() > 1.0: s = s.normalized()
	g.ctl.stick = turn_(s); g.ctl.sprint = held.has("run"); g.ctl.press = not att and held.has("p"); if g.phase == "pens" and g.pens.st in ["aim", "run"] and g.pens.by != null and g.pens.by.side != 0 and s.length() > .4: g.pens.dive = s.y
	acc += minf(d, .1); while acc >= 1.0 / 60.0: acc -= 1.0 / 60.0; g.tick(1.0 / 60.0); g.mind_me()
	for e in g.ev: _heard(e)
	g.ev.clear(); if goal_t > 0.0: goal_t += d; if goal_t > 2.8 and st.play < 0.0 and st.bodies and not o.get("auto", false): st.again(4.9, 1.5); replay = 9.0; g.pt = 0.0
	if not headless(): _labels()
	st.show_(d); _cam(d); if g.over and not res.has("t"): res.t = 0.0
	if res.has("t"): res.t += d; if res.t > 3.0 or headless(): _end()
func _names() -> void: made.tags = g.all.map(func(p): return p.nm)
func _cam(d: float) -> void:
	if headless(): return
	var k := 1.0 - exp(-d * 3.4); var f := g.bp; if st.play >= 0.0: # the replay has a camera of its own
		var bp := st.ball.position; var gx := signf(bp.x) if absf(bp.x) > 5 else 1.0; cam.fov = 34; var c := Vector3(bp.x - gx * 11.0, 3.2, clampf(bp.z, -20, 20) + (9.0 if bp.z < 0 else -9.0) * .9); if made.get("rcam", 0) % 2 == 1: c = Vector3(gx * (g.hl + 7.5), 4.2, bp.z * .3 + 5.0)
		made.rc = (made.rc as Vector3).lerp(c, 1.0 - exp(-d * 2.5)) if made.get("rc") is Vector3 else c; cam.transform = Transform3D(Basis(), made.rc).looking_at(bp + Vector3(0, .6, 0)); return
	made.rc = null; if g.phase == "pens": # from behind the taker
		var gx := g.hl; cam.fov = 40; cam.transform = Transform3D(Basis(), Vector3(gx - 21, 3.4, 3.4)).looking_at(Vector3(gx, 1.1, 0)); return
	if g.me and g.human >= 0 and g.phase == "play": f = f.lerp(g.me.pos, .25)
	if g.phase == "goal" and g.hot.get("joy") is Pitch.P: f = g.hot.joy.pos; zoom = lerpf(zoom, .52, k * .6)
	elif phase == "end" or g.over: f = f.lerp(Vector3.ZERO, .5); zoom = lerpf(zoom, .8, k)
	else: zoom = lerpf(zoom, (.92 if absf(f.x) > g.hl - 22.0 else 1.0) * lerpf(1.0, .84, clampf((1.6 - size.x / size.y) / .6, 0, 1)), k * .5)
	f += Vector3(g.D(0) * 3.0 if g.own and g.own.side == 0 else 0.0, 0, 0); f.y = 0; var ed := 1.0 if g.phase != "goal" else .2; f.x = clampf(f.x, -g.hl + 13 * ed, g.hl - 13 * ed); f.z = clampf(f.z, -g.hw + 8 * ed, g.hw - 7 * ed); focus = focus.lerp(f, k * (1.0 if ed == 1.0 else 1.6)); var off := Vector3(0, 16.5, 28.5) * zoom; cam.fov = 33.0; var p := Vector3(focus.x * .94, off.y, focus.z * (.72 if g.phase != "goal" else 1.0) + off.z); if shake > 0.0: p += Vector3(R.randf_range(-1, 1), R.randf_range(-1, 1), 0) * shake * .12
	cam.transform = Transform3D(Basis(), p).looking_at(focus + Vector3(0, .4, -1.0)); if made.has("rain"): made.rain.position = Vector3(focus.x, 0, focus.z + 8)
func _heard(e: Array) -> void:
	var p: Pitch.P = e[1] if e[1] is Pitch.P else null; match e[0]:
		"kick": Au.play("punt", 1.5 - .4 * float(e[2]), -14.0 + 10.0 * float(e[2]))
		"boot", "shot": Au.play("punt", .95, -1.0); if e[0] == "shot": st.joy = maxf(st.joy, .3)
		"post": Au.play("clang", .8); say("OFF THE WOODWORK", Color("ffd34d"), 1.2); shake = .6; Au.play("ooh")
		"save": if p: say("SAVED" if g.R.randf() < .6 else "WHAT A STOP", TcData.col(kitid(teams[p.side])).lightened(.5), 1.1, p.nm); Au.play("ooh" if p.side != 0 else "clap", 1.0, -6.0)
		"wide": Au.play("ooh", 1.0, -5.0)
		"won": if p and p.side == 0 and p == g.me: snd("hit", 1.2, -9.0)
		"foul":
			var c: String = e[2][1]; Au.play("whistle"); _ban({"": "FREE KICK", "y": "YELLOW CARD", "r": "SENT OFF"}[c], p.nm, {"": Color("e8edf2"), "y": Color("ffd34d"), "r": Color("e83a3a")}[c])
		"offside": Au.play("whistle"); _ban("OFFSIDE", p.nm, Color("e8edf2"))
		"dead": if e[2] in ["cor", "pen"]: _ban({"cor": "CORNER", "pen": "PENALTY"}[e[2]], nm(teams[p.side]), Color("e8edf2") if e[2] == "cor" else Color("ff7a5a"))
		"goal":
			var x: Dictionary = e[2]; goal_t = .01; made.rcam = made.get("rcam", 0) + 1; st.joy = 1.4; for f in st.fans: f.set_shader_parameter("side", float(x.s)); Au.play("cheer" if x.s == 0 or not st.bodies else "ooh"); Au.play("whistle", 1.0, -4.0); shake = .4; snd("level_up", 1.0, -8.0); var mm: int = g.goals[-1][2]; say("GOAL!" if x.s == 0 or o.get("auto", false) else "THEY SCORE", TcData.col(kitid(teams[x.s])).lightened(.45), 2.6, "%s %d'%s" % [p.nm if p else "", mm, " (own goal)" if x.og else ("  from " + x.a.nm if x.a else "")])
		"half": Au.play("whistle"); say("HALF TIME", Color.WHITE, 2.8, "%s %d - %d %s" % [nm(teams[0]), g.score[0], g.score[1], nm(teams[1])])
		"full": Au.play("whistle"); Au.play("clap"); say("FULL TIME", Color.WHITE, 3.0)
		"pens": say("SPOT KICKS", Color("ff7a5a"), 2.4, "Best of five" if mode != "pens" else "Aim with the stick, hold SHOOT for power")
		"pen": say("SCORED" if e[2] else "MISSED", Color("8ce86a") if e[2] == (p.side == 0) else UI.CORAL, 1.4, p.nm); Au.play("cheer" if e[2] == (p.side == 0) else "ooh", 1.0, -4.0)
func _ban(a: String, c: String, col: Color) -> void: banner = {a = a, b = c, col = col, t = 2.2}
func _end() -> void:
	phase = "end"; end_t = 0.0; modal = true; zi = 0; g.rates(); var r := rec(); var win := g.winner(); var h := g.human if g.human >= 0 else 0; var c: int = (90 if win == 0 else (45 if win < 0 else 25)) + g.score[0] * 10; c = int(c * (.7 + sk)); res.coins = c; r.coins += c; r["w" if win == 0 else ("d" if win < 0 else "l")] += 1; res.win = win; var l := g.all.duplicate(); l.sort_custom(func(a, b_): return a.rate > b_.rate); res.best = l[0]
	if mode == "season": _season_done(g.score[0], g.score[1])
	if mode == "cup":
		var q: Dictionary = r.cup; q.log.append([foe, g.score[0], g.score[1], win])
		if win == 0:
			q.r += 1
			if q.r >= 4: r.cups += 1; r.coins += 1500; res.cup = true
		else: q.out = true
	if o.get("auto", false) and headless(): _after()
func _after() -> void:
	if o.has("home") or o.get("auto", false) or o.get("ranked", false):
		var k := 0; var a := 0; for p: Pitch.P in g.T[0]: k += p.g; a += p.a
		finish({game = "tc", win = res.win == 0, draw = res.win < 0, score = g.score.duplicate(), k = k, d = g.score[1], a = a, mvp = res.best.side == 0, best = res.best.nm, secs = t, foe = nm(foe), stat = g.stat}); return
	phase = "menu"; modal = true; if stage: stage.free(); stage = null; st = null
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; shown.visible = false; big_t = 0.0; page = mode if mode in ["season", "cup"] else "play"; zi = 0
# ------------------------------------------------------------ a season and a cup
func _season_new() -> void:
	var r := rec(); var id: String = "own" if page == "own" or r.get("useown", false) else r.club; var l := TcData.ids(); l.erase(id); l.sort_custom(func(a, b_): return absi(int(TcData.CLUBS[a][2]) - rating(id)) < absi(int(TcData.CLUBS[b_][2]) - rating(id))); l = l.slice(0, 9); l.push_front(id); var t_ := {}; for q in l: t_[q] = [0, 0, 0, 0, 0, 0, 0] # played won drawn lost for against points
	r.season = {l = l, t = t_, r = 0, me = id}
func fixtures(q: Dictionary, rd: int) -> Array: ## everybody plays everybody twice
	var l: Array = q.l; var n := l.size(); var o_ := []; var k := rd % (n - 1); var ro := l.slice(1); for i in k: ro.push_front(ro.pop_back())
	ro.push_front(l[0]); for i in n / 2: o_.append([ro[i], ro[n - 1 - i]] if (i + rd) % 2 == 0 else [ro[n - 1 - i], ro[i]])
	return o_
func _put(q: Dictionary, a: String, b_: String, x: int, y: int) -> void:
	for e in [[a, x, y], [b_, y, x]]: var w_: Array = q.t[e[0]]; w_[0] += 1; w_[1 if e[1] > e[2] else (2 if e[1] == e[2] else 3)] += 1; w_[4] += e[1]; w_[5] += e[2]; w_[6] += 3 if e[1] > e[2] else (1 if e[1] == e[2] else 0)
func _luck(m: float) -> int:
	var n := 0; var p := exp(-m); var u := R.randf(); var c := p; while u > c and n < 8: n += 1; p *= m / n; c += p
	return n
func _season_done(x: int, y: int) -> void:
	var r := rec(); var q: Dictionary = r.season; for f in fixtures(q, q.r):
		if q.me in f: _put(q, q.me, foe, x, y); continue
		var a := float(rating(f[0])); var b_ := float(rating(f[1])); _put(q, f[0], f[1], _luck(1.45 * exp((a - b_) * .045)), _luck(1.2 * exp((b_ - a) * .045)))
	q.r += 1; if q.r >= (q.l.size() - 1) * 2: var tb := table(q); var at_ := tb.find(q.me); res.season = at_ + 1; r.coins += [2500, 1400, 900, 600][mini(at_, 3)]; if at_ == 0: r.titles += 1
func table(q: Dictionary) -> Array: var l: Array = q.l.duplicate(); l.sort_custom(func(a, b_): var x: Array = q.t[a]; var y: Array = q.t[b_]; return [x[6], x[4] - x[5], x[4]] > [y[6], y[4] - y[5], y[4]]); return l
func _cup_new() -> void: var r := rec(); var id: String = "own" if r.get("useown", false) else r.club; var l := TcData.ids(); l.erase(id); l.shuffle(); l = l.slice(0, 4); l.sort_custom(func(a, b_): return TcData.CLUBS[a][2] < TcData.CLUBS[b_][2]); r.cup = {me = id, l = l, r = 0, log = [], out = false}
func _market() -> void: ## six new names every day, or when you pay for a fresh list
	var r := rec(); r.md = int(G.s.day); r.market = []; for i in 6: var ro: String = ["k", "d", "d", "m", "m", "w", "f", "f"][R.randi() % 8]; var q := clampf(rating("own") + R.randf_range(-3, 13) + (9.0 if R.randf() < .12 else 0.0), 50, 94); var rr := RandomNumberGenerator.new(); rr.randomize(); r.market.append(TcData.person(rr, ro, q))
func _buy(i: int) -> void: ## straight into the side if he's better than whoever's worst there
	var r := rec(); var e: Dictionary = r.market[i]; var c := TcData.worth(e); if r.coins < c: Au.play("no"); made.msg = ["Not enough coins", t]; return
	var bad := -1; for j in 11: if _fits(r, j, e.role) and (bad < 0 or r.own[j].q < r.own[bad].q): bad = j
	if bad < 0: Au.play("no"); made.msg = ["Nowhere to play him in that shape", t]; return
	r.coins -= c; var was: Dictionary = r.own[bad]; r.own[bad] = e; r.coins += TcData.worth(was) / 2; r.market.remove_at(i); Au.play("cash"); made.msg = ["%s in, %s sold for %d" % [e.nm, was.nm, TcData.worth(was) / 2], t]
func _fits(r: Dictionary, j: int, ro: String) -> bool: var want: String = "k" if j == 0 else Pitch.FORM[r.form][j - 1][2]; return want == ro
# ------------------------------------------------------------ what's on the screen
func paint(c: Control) -> void:
	match phase:
		"menu": _menu(c)
		"end": _full(c)
		_: _match(c)
func _match(c: Control) -> void:
	var k := K(); var m := UI.margin() * .6; var x := m + 14 * k; var y := 14 * k; var A := TcData.col(kitid(teams[0])); var B := Color(kits[1].a); var rh := 34 * k # the score
	c.draw_rect(Rect2(x, y, 262 * k, rh), Color(.05, .07, .12, .88)); c.draw_rect(Rect2(x, y, 7 * k, rh), Color(kits[0].a)); c.draw_rect(Rect2(x + 178 * k, y, 7 * k, rh), B); tx(c, Vector2(x + 16 * k, y + 25 * k), sh(teams[0]), 22, Color.WHITE, 0, null, 0); tx(c, Vector2(x + 126 * k, y + 25 * k), sh(teams[1]), 22, Color.WHITE, 0, null, 0); c.draw_rect(Rect2(x + 68 * k, y, 50 * k, rh), Color("f2f5f7")); tx(c, Vector2(x + 93 * k, y + 26 * k), "%d-%d" % [g.score[0], g.score[1]], 23, Color("10182a"), 1, null, 0); var mm := g.clock / 60.0; tx(c, Vector2(x + 224 * k, y + 25 * k), "%02d:%02d" % [int(mm), int(fmod(g.clock, 60.0))], 20, UI.ACID, 1, null, 0); if A == B: pass
	if g.phase == "pens": for s in 2: for i in maxi(5, g.pens.g[s].size()): var p := Vector2(x + 14 * k + i * 22 * k, y + rh + 16 * k + s * 22 * k); c.draw_circle(p, 8 * k, Color(0, 0, 0, .6), true, -1, true); if i < g.pens.g[s].size(): c.draw_circle(p, 6 * k, Color("8ce86a") if g.pens.g[s][i] else UI.CORAL, true, -1, true)
	if banner.get("t", 0.0) > 0.0: var a := clampf(banner.t * 3.0, 0, 1); var r := Rect2(x, y + rh + 6 * k, 262 * k, 44 * k); c.draw_rect(r, Color(.05, .07, .12, .85 * a)); c.draw_rect(Rect2(r.position, Vector2(7 * k, r.size.y)), Color(banner.col, a)); tx(c, r.position + Vector2(16 * k, 19 * k), banner.a, 18, Color(banner.col, a), 0, null, 0); tx(c, r.position + Vector2(16 * k, 37 * k), banner.b, 14, Color(1, 1, 1, a), 0, UI.F_BOLD, 0)
	if st.play >= 0.0:
		tx(c, Vector2(size.x - m - 90 * k, size.y - 30 * k), "TAP TO SKIP", 18, Color.WHITE, 1, UI.F_BOLD); tx(c, Vector2(size.x * .5, 44 * k), "REPLAY", 26, Color("ffd34d"), 1); for q in btn: q.hide = true
		made.erase("lab"); made.hid = true; return
	if made.get("hid", false): made.hid = false; for q in btn: q.hide = false
	var me := g.me; if me and g.human >= 0 and not g.over and g.phase in ["play", "set"] and not me.off:
		var hp := at(me.pos + Vector3(0, 2.15, 0)); if seen(me.pos): c.draw_colored_polygon(PackedVector2Array([hp + Vector2(-9, -10) * k, hp + Vector2(9, -10) * k, hp + Vector2(0, 2) * k]), Color("5ff0ff")); tx(c, hp + Vector2(0, -16 * k), me.nm, 14, Color.WHITE, 1, UI.F_BOLD, 5); var bw_ := 46 * k; c.draw_rect(Rect2(hp + Vector2(-bw_ * .5, 5 * k), Vector2(bw_, 4 * k)), Color(0, 0, 0, .55)); c.draw_rect(Rect2(hp + Vector2(-bw_ * .5, 5 * k), Vector2(bw_ * me.stam / 100.0, 4 * k)), Color("8ce86a") if me.stam > 35 else Color("ffb03a"))
	if g.own and g.own.side == 1 and g.phase == "play" and seen(g.own.pos): tx(c, at(g.own.pos + Vector3(0, 2.15, 0)), g.own.nm, 13, Color(1, .85, .8, .9), 1, UI.F_BOLD, 4)
	for id in hold: var q := bt(id); if not q.is_empty(): var f := clampf((t - float(hold[id])) / .85, 0, 1); c.draw_arc(q.p, q.r + 9 * k, -PI * .5, -PI * .5 + TAU * f, 40, Color("8ce86a").lerp(Color("ff5a3a"), f), 7 * k, true)
	if g.phase == "set" and g.dead.get("ready", false) and g.dead.by == me and g.human >= 0: tx(c, Vector2(size.x * .5, size.y - 34 * k), {"thr": "Throw it: aim and PASS", "cor": "Aim, then hold LOB", "gk": "Aim, then PASS or LOB", "fk": "Have a go, or find somebody", "pen": "Aim with the stick, hold SHOOT", "off": "PASS to start"}.get(g.dead.k, ""), 19, UI.ACID, 1, UI.F_BOLD)
	if g.phase == "pens" and g.pens.st == "aim": tx(c, Vector2(size.x * .5, size.y - 34 * k), "Aim with the stick, hold SHOOT" if g.pens.by.side == 0 else "Hold the stick up or down to dive", 19, UI.ACID, 1, UI.F_BOLD)
	if g.phase != "pens" and not (g.phase == "set" and g.dead.get("ready", false) and g.dead.by == me and size.x / size.y >= 1.35): _dots(c, k)
func _dots(c: Control, k: float) -> void: ## the whole pitch, small
	var w_ := 176 * k; var hh := w_ * g.hw / g.hl; var o0 := Vector2(size.x * .5 - w_ * .5, size.y - hh - 16 * k if size.x / size.y >= 1.35 else 60 * k); c.draw_rect(Rect2(o0, Vector2(w_, hh)), Color(.03, .10, .07, .42)); c.draw_rect(Rect2(o0, Vector2(w_, hh)), Color(1, 1, 1, .3), false, 1.0); c.draw_line(o0 + Vector2(w_ * .5, 0), o0 + Vector2(w_ * .5, hh), Color(1, 1, 1, .2))
	for p: Pitch.P in g.all:
		if not p.off: c.draw_circle(o0 + Vector2((p.pos.x / g.hl + 1) * .5 * w_, (p.pos.z / g.hw + 1) * .5 * hh), (3.4 if p != g.me else 4.6) * k, Color(kits[p.side].a) if p != g.me else Color("5ff0ff"))
	c.draw_circle(o0 + Vector2((g.bp.x / g.hl + 1) * .5 * w_, (g.bp.z / g.hw + 1) * .5 * hh), 3.0 * k, Color.WHITE)
func _shirt(c: Control, p: Vector2, r: float, kt: Dictionary, num := "") -> void: ## a shirt to look at
	var pts := PackedVector2Array([Vector2(-.45, -.9), Vector2(-.18, -.9), Vector2(0, -.76), Vector2(.18, -.9), Vector2(.45, -.9), Vector2(1, -.42), Vector2(.74, -.08), Vector2(.52, -.24), Vector2(.52, .92), Vector2(-.52, .92), Vector2(-.52, -.24), Vector2(-.74, -.08), Vector2(-1, -.42)]); var l := PackedVector2Array(); for q in pts: l.append(p + q * r)
	c.draw_colored_polygon(l, Color(kt.a)); var s := Color(kt.b); if int(kt.pat) == 3: for i in 3: c.draw_rect(Rect2(p + Vector2(-.36 + i * .28, -.72 if i != 1 else -.68) * r, Vector2(.14, 1.60 if i != 1 else 1.56) * r), s)
	elif int(kt.pat) == 2: for i in 4: c.draw_rect(Rect2(p + Vector2(-.52, -.46 + i * .36) * r, Vector2(1.04, .17) * r), s)
	l.append(l[0]); c.draw_polyline(l, Color(.04, .05, .09), 2.5, true); c.draw_polyline(PackedVector2Array([p + Vector2(-.18, -.9) * r, p + Vector2(0, -.72) * r, p + Vector2(.18, -.9) * r]), s, 3.0, true); if num != "": tx(c, p + Vector2(0, .36 * r), num, r / K() * .8, Color.WHITE if Color(kt.a).get_luminance() < .55 else Color("1c2230"), 1, null, 4)
func _club(c: Control, r: Rect2, id: String, lab: String, prev: Callable, next: Callable) -> void:
	var k := K(); c.draw_rect(r, Color("12203a")); c.draw_rect(Rect2(r.position, Vector2(r.size.x, 6 * k)), TcData.col(kitid(id))); tx(c, r.position + Vector2(r.size.x * .5, 30 * k), lab, 15, Color("8fa4c4"), 1, UI.F_BOLD, 0); var sr := minf(r.size.y * .27, r.size.x * .25); _shirt(c, r.position + Vector2(r.size.x * .5, r.size.y * .43), sr, TcData.kit(kitid(id)), "9"); tx(c, r.position + Vector2(r.size.x * .5, r.size.y * .80), nm(id), 25, Color.WHITE, 1); var s := rating(id); tx(c, r.position + Vector2(r.size.x * .5, r.size.y * .80 + 26 * k), "%d   %s" % [s, shape(id)], 18, UI.ACID, 1, UI.F_BOLD, 0)
	ib(c, Rect2(r.position + Vector2(8 * k, r.size.y * .36), Vector2(44, 52) * k), "<", prev, Color("22365a"), "", false, 24); ib(c, Rect2(r.position + Vector2(r.size.x - 52 * k, r.size.y * .36), Vector2(44, 52) * k), ">", next, Color("22365a"), "", false, 24)
func _step(id: String, d: int, own := false) -> String:
	var l := TcData.ids(); if own: l.push_front("own")
	return l[posmod(l.find(id) + d, l.size())]
func _menu(c: Control) -> void:
	var k := K(); var m := UI.margin() * .6 + 18 * k; var r := rec(); c.draw_rect(Rect2(Vector2.ZERO, size), Color("0d1730")); for i in 9: c.draw_colored_polygon(PackedVector2Array([Vector2(size.x * (.16 * i - .1), 0), Vector2(size.x * (.16 * i - .02), 0), Vector2(size.x * (.16 * i - .22), size.y), Vector2(size.x * (.16 * i - .30), size.y)]), Color("12203f"))
	c.draw_rect(Rect2(0, 92 * k, size.x, 4 * k), Color("8ce86a")); tx(c, Vector2(m, 58 * k), "TOP CORNER", 44, Color("8ce86a")); tx(c, Vector2(m, 82 * k), "%d won  %d drawn  %d lost     %d coins" % [r.w, r.d, r.l, r.coins], 16, Color("a9b8d4"), 0, UI.F_BOLD, 0); var tb := [["play", "PLAY"], ["season", "SEASON"], ["cup", "CUP"], ["own", "MY TEAM"]]; var bw_ := minf(142 * k, (size.x - m * 2 - 270 * k) / 4.0); for i in 4: ib(c, Rect2(size.x - m - (4 - i) * bw_, 30 * k, bw_ - 8 * k, 46 * k), tb[i][1], func(): page = tb[i][0]; zi = 0, Color("2f7a4f") if page == tb[i][0] else Color("1a2a4a"), "", false, 19)
	var y := 112 * k; var b0 := size.y - 78 * k; match page:
		"play":
			var h := b0 - y - 14 * k; var w_ := minf(300 * k, size.x * .29); _club(c, Rect2(m, y, w_, h), mine, "YOU", func(): mine = _step(mine, -1, true), func(): mine = _step(mine, 1, true)); _club(c, Rect2(m + w_ + 16 * k, y, w_, h), foe, "THEM", func(): foe = _step(foe, -1), func(): foe = _step(foe, 1)); var x := m + w_ * 2 + 36 * k; var ww := size.x - m - x; var bh := minf(60 * k, (h - 24 * k) / 4.0)
			ib(c, Rect2(x, y, ww, bh), LV[r.lvl][0].to_upper(), func(): r.lvl = (r.lvl + 1) % LV.size(); sk = LV[r.lvl][1], Color("1a2a4a"), "How good they are", false, 21); ib(c, Rect2(x, y + bh + 8 * k, ww, bh), LENS[r.len][0].to_upper(), func(): r.len = (r.len + 1) % LENS.size(); mins = LENS[r.len][1] * .5, Color("1a2a4a"), "How long a match is", false, 21); ib(c, Rect2(x, y + (bh + 8 * k) * 2, ww, bh), SKY[sky].to_upper(), func(): sky = (sky + 1) % 3, Color("1a2a4a"), "", false, 21); ib(c, Rect2(x, y + (bh + 8 * k) * 3, ww, bh), "SPOT KICKS", func(): mode = "pens"; r.club = mine if mine != "own" else r.club; kick_off(), Color("5a2f4a"), "", false, 21)
			ib(c, Rect2(size.x - m - 250 * k, b0, 250 * k, 60 * k), "KICK OFF", func(): if foe == mine: foe = _step(foe, 1); mode = "friendly"; r.club = mine if mine != "own" else r.club; kick_off(), Color("2f7a4f"), "", false, 30)
		"season": _season(c, m, y, b0, r)
		"cup": _cup(c, m, y, b0, r)
		"own": _own(c, m, y, b0, r)
	ib(c, Rect2(m, b0 + 6 * k, 130 * k, 48 * k), "BACK", back, Color("22304e"), "", false, 20); if made.has("msg") and t - float(made.msg[1]) < 2.5: tx(c, Vector2(size.x * .5, b0 + 36 * k), made.msg[0], 19, UI.ACID, 1, UI.F_BOLD)
func _who(c: Control, m: float, y: float, r: Dictionary, f: Callable, s: String) -> void: ## who to enter
	var k := K(); var id: String = "own" if r.get("useown", false) else r.club; _club(c, Rect2(m, y, 300 * k, 300 * k), id, "YOUR SIDE", func(): var n := _step(id, -1, true); r.useown = n == "own"; r.club = n if n != "own" else r.club, func(): var n := _step(id, 1, true); r.useown = n == "own"; r.club = n if n != "own" else r.club); para(c, Vector2(m + 330 * k, y + 40 * k), s, 21, minf(480 * k, size.x - m * 2 - 330 * k), Color.WHITE); ib(c, Rect2(m + 330 * k, y + 190 * k, 260 * k, 64 * k), "START", f, Color("2f7a4f"), "", false, 28)
func _season(c: Control, m: float, y: float, b0: float, r: Dictionary) -> void:
	var k := K(); if not r.has("season"): _who(c, m, y, r, _season_new, "Ten clubs, eighteen matches. The further up you finish, the more coins there are in it."); return
	var q: Dictionary = r.season; var l := table(q); var rh := minf(34 * k, (b0 - y - 44 * k) / l.size()); var w_ := minf(560 * k, size.x * .56); var cx := [.60, .67, .74, .81, .89, .97]; for i in 6: tx(c, Vector2(m + w_ * cx[i], y + 14 * k), ["P", "W", "D", "L", "GD", "PTS"][i], 14, Color("8fa4c4"), 1, UI.F_BOLD, 0)
	for i in l.size(): var id: String = l[i]; var e: Array = q.t[id]; var yy := y + 22 * k + i * rh; c.draw_rect(Rect2(m, yy, w_, rh - 3 * k), Color("2f7a4f") if id == q.me else Color("14223f")); c.draw_rect(Rect2(m, yy, 6 * k, rh - 3 * k), TcData.col(kitid(id))); var by := yy + rh * .66; tx(c, Vector2(m + 26 * k, by), str(i + 1), 16, Color.WHITE, 1, UI.F_BOLD, 0); tx(c, Vector2(m + 46 * k, by), nm(id), 17, Color.WHITE, 0, UI.F_BOLD, 0); for j in 6: tx(c, Vector2(m + w_ * cx[j], by), str([e[0], e[1], e[2], e[3], e[4] - e[5], e[6]][j]), 16, Color.WHITE if j < 5 else UI.ACID, 1, UI.F_BOLD, 0)
	var x := m + w_ + 24 * k; var ww := size.x - m - x; if q.r >= (q.l.size() - 1) * 2: var at_ := l.find(q.me); tx(c, Vector2(x, y + 40 * k), "CHAMPIONS" if at_ == 0 else "SEASON OVER", 34, UI.ACID); tx(c, Vector2(x, y + 70 * k), "You finished %s" % ["first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth", "ninth", "tenth"][at_], 20, Color.WHITE, 0, UI.F_BOLD); ib(c, Rect2(x, y + 100 * k, ww, 60 * k), "NEW SEASON", func(): r.erase("season"), Color("2f7a4f"), "", false, 24); return
	var fx := fixtures(q, q.r); var mine_: Array = fx.filter(func(f): return q.me in f)[0]; var op: String = mine_[0] if mine_[1] == q.me else mine_[1]; tx(c, Vector2(x, y + 18 * k), "ROUND %d OF %d" % [q.r + 1, (q.l.size() - 1) * 2], 18, Color("8fa4c4"), 0, UI.F_BOLD, 0); _shirt(c, Vector2(x + ww * .5, y + 100 * k), 56 * k, TcData.kit(kitid(op)), "9"); tx(c, Vector2(x + ww * .5, y + 186 * k), nm(op), 25, Color.WHITE, 1); tx(c, Vector2(x + ww * .5, y + 210 * k), "%s, rated %d" % ["At home" if mine_[0] == q.me else "Away", rating(op)], 17, UI.ACID, 1, UI.F_BOLD, 0)
	ib(c, Rect2(x, b0 - 76 * k, ww, 62 * k), "PLAY", func(): mode = "season"; mine = q.me; foe = op; sky = int(q.r) % 3; kick_off(), Color("2f7a4f"), "", false, 28); ib(c, Rect2(x, b0 + 2 * k, ww, 46 * k), "GIVE UP ON IT", func(): r.erase("season"), Color("3a2436"), "", false, 17)
func _cup(c: Control, m: float, y: float, b0: float, r: Dictionary) -> void:
	var k := K(); if not r.has("cup"): _who(c, m, y, r, _cup_new, "Four rounds, one chance at each. Level after ninety minutes means spot kicks. 1500 coins for lifting it."); return
	var q: Dictionary = r.cup; var h := (b0 - y - 14 * k) / 4.0; var w_ := minf(560 * k, size.x * .56); for i in 4:
		var R0 := Rect2(m, y + i * h, w_, h - 8 * k); var now_: bool = i == q.r and not q.out; c.draw_rect(R0, Color("1f4a3a") if now_ else Color("14223f")); tx(c, R0.position + Vector2(18 * k, 26 * k), CUPR[i], 17, Color("8fa4c4"), 0, UI.F_BOLD, 0); if i <= q.r: _shirt(c, R0.position + Vector2(w_ - 50 * k, R0.size.y * .5), minf(26 * k, R0.size.y * .4), TcData.kit(q.l[i])); tx(c, R0.position + Vector2(18 * k, 54 * k), TcData.CLUBS[q.l[i]][0], 24, Color.WHITE, 0, null, 0)
		if i < q.log.size(): var e: Array = q.log[i]; tx(c, R0.position + Vector2(w_ - 100 * k, R0.size.y * .5 + 10 * k), "%d-%d%s" % [e[1], e[2], " pens" if e[1] == e[2] else ""], 26, UI.ACID if e[3] == 0 else UI.CORAL, 2)
	var x := m + w_ + 24 * k; var ww := size.x - m - x; if q.out or q.r >= 4: tx(c, Vector2(x, y + 40 * k), "CUP WINNERS" if q.r >= 4 else "KNOCKED OUT", 32, UI.ACID if q.r >= 4 else UI.CORAL); ib(c, Rect2(x, y + 70 * k, ww, 60 * k), "GO AGAIN", func(): r.erase("cup"), Color("2f7a4f"), "", false, 24)
	else: ib(c, Rect2(x, b0 - 76 * k, ww, 62 * k), "PLAY", func(): mode = "cup"; mine = q.me; foe = q.l[q.r]; sky = 1 if q.r == 3 else R.randi() % 3; kick_off(), Color("2f7a4f"), "", false, 28)
func _own(c: Control, m: float, y: float, b0: float, r: Dictionary) -> void:
	var k := K(); if r.md != int(G.s.day) or r.market.is_empty(): _market()
	var w_ := minf(470 * k, size.x * .46); var h := b0 - y - 12 * k; var P0 := Rect2(m, y, w_, h); c.draw_rect(P0, Color("2f6a3c")); for i in 8: if i % 2: c.draw_rect(Rect2(P0.position + Vector2(0, h * i / 8.0), Vector2(w_, h / 8.0)), Color("357343"))
	c.draw_rect(P0, Color(1, 1, 1, .5), false, 2.0); c.draw_line(P0.position + Vector2(0, h * .5), P0.position + Vector2(w_, h * .5), Color(1, 1, 1, .4), 2.0); c.draw_arc(P0.get_center(), 40 * k, 0, TAU, 30, Color(1, 1, 1, .4), 2.0, true); var kt := TcData.kit(r.kit); for i in 11: var e: Dictionary = r.own[i]; var s := Vector2(.03, 0) if i == 0 else Vector2(Pitch.FORM[r.form][i - 1][0], Pitch.FORM[r.form][i - 1][1]); var p := P0.position + Vector2(w_ * (.5 + s.y * .43), h * (.90 - s.x * .98)); _shirt(c, p, 17 * k, kt if i > 0 else {a = kt.k, b = "23262e", pat = 0}); tx(c, p + Vector2(0, 32 * k), "%s %d" % [e.nm, e.q], 13, Color.WHITE, 1, UI.F_BOLD, 4)
	var x := m + w_ + 20 * k; var ww := size.x - m - x; tx(c, Vector2(x, y + 18 * k), "RATED %d" % rating("own"), 24, UI.ACID); ib(c, Rect2(x + ww - 250 * k, y - 4 * k, 120 * k, 36 * k), r.form, func(): var l := Pitch.FORM.keys().filter(func(f): return Pitch.FORM[f].size() == 10); r.form = l[(l.find(r.form) + 1) % l.size()], Color("1a2a4a"), "", false, 17); ib(c, Rect2(x + ww - 122 * k, y - 4 * k, 122 * k, 36 * k), "KIT", func(): r.kit = _step(r.kit, 1), Color("1a2a4a"), "", false, 17)
	var rh := minf(64 * k, (h - 88 * k) / 6.0); for i in r.market.size(): var e: Dictionary = r.market[i]; var R0 := Rect2(x, y + 42 * k + i * rh, ww, rh - 5 * k); var can: bool = r.coins >= TcData.worth(e); c.draw_rect(R0, Color("1a2a4a") if can else Color("121a2e")); c.draw_rect(Rect2(R0.position, Vector2(44 * k, R0.size.y)), Color("2f7a4f") if e.q >= rating("own") else Color("3a4a6a")); tx(c, R0.position + Vector2(22 * k, R0.size.y * .5 + 8 * k), str(int(e.q)), 22, Color.WHITE, 1, null, 0); tx(c, R0.position + Vector2(54 * k, R0.size.y * .46), "%s. %s" % [e.fn, e.nm], 18, Color.WHITE if can else Color("8a96ae"), 0, UI.F_BOLD, 0); tx(c, R0.position + Vector2(54 * k, R0.size.y * .84), "%s   pace %d  pass %d  shot %d  tackle %d" % [{k = "Keeper", d = "Defender", m = "Midfielder", w = "Winger", f = "Striker"}[e.role], e.pac, e.pas, e.sho, e.def] if e.role != "k" else "Keeper   saves %d" % e.kee, 12, Color("a9b8d4"), 0, UI.F_BOLD, 0); tx(c, R0.position + Vector2(ww - 12 * k, R0.size.y * .5 + 7 * k), str(TcData.worth(e)), 20, UI.ACID if can else UI.CORAL, 2, null, 0); zones.append([R0, _buy.bind(i)])
	ib(c, Rect2(x, b0 - 44 * k, ww, 36 * k), "NEW NAMES  (50)", func(): if r.coins >= 50: r.coins -= 50; _market(), Color("22365a"), "", false, 16)
func _full(c: Control) -> void:
	var k := K(); c.draw_rect(Rect2(Vector2.ZERO, size), Color(.03, .05, .10, minf(.84, end_t * 1.4))); if end_t < .4: return
	var mid := size.x * .5; var y := size.y * .5 - 250 * k; tx(c, Vector2(mid, y + 46 * k), "YOU WIN" if res.win == 0 else ("A DRAW" if res.win < 0 else "YOU LOSE"), 46, UI.ACID if res.win == 0 else (Color.WHITE if res.win < 0 else UI.CORAL), 1); _shirt(c, Vector2(mid - 190 * k, y + 110 * k), 42 * k, kits[0]); _shirt(c, Vector2(mid + 190 * k, y + 110 * k), 42 * k, kits[1]); tx(c, Vector2(mid, y + 128 * k), "%d - %d" % [g.score[0], g.score[1]], 60, Color.WHITE, 1); if g.pens.has("g"): tx(c, Vector2(mid, y + 154 * k), "%d-%d on spot kicks" % [g.pens.g[0].count(true), g.pens.g[1].count(true)], 17, UI.ACID, 1, UI.F_BOLD)
	for s in 2: tx(c, Vector2(mid + (-190 if s == 0 else 190) * k, y + 176 * k), nm(teams[s]), 18, Color.WHITE, 1, UI.F_BOLD); var l := g.goals.filter(func(q): return q[0] == s); for i in mini(5, l.size()): tx(c, Vector2(mid + (-340 if s == 0 else 340) * k, y + 100 * k + i * 20 * k), "%s %d'%s" % [l[i][1].nm if l[i][1] else "", l[i][2], " (og)" if l[i][3] else ""], 15, Color("c9d3e2"), 1, UI.F_BOLD)
	var tot := maxf(1.0, g.poss[0] + g.poss[1]); var ps := [0, 0]; for p: Pitch.P in g.all: ps[p.side] += p.pc
	var rows := [["Possession", "%d%%" % int(g.poss[0] / tot * 100), "%d%%" % int(g.poss[1] / tot * 100), g.poss[0] / tot], ["Shots", g.stat[0].sh, g.stat[1].sh], ["On target", g.stat[0].on, g.stat[1].on], ["Passes", ps[0], ps[1]], ["Corners", g.stat[0].cor, g.stat[1].cor], ["Fouls", g.stat[0].foul, g.stat[1].foul]]
	for i in rows.size(): var q: Array = rows[i]; var yy := y + 212 * k + i * 32 * k; var f: float = q[3] if q.size() > 3 else (float(q[1]) / maxf(1.0, float(q[1]) + float(q[2])) if q[1] + q[2] > 0 else .5); tx(c, Vector2(mid, yy), q[0], 16, Color("a9b8d4"), 1, UI.F_BOLD, 0); tx(c, Vector2(mid - 210 * k, yy), str(q[1]), 20, Color.WHITE, 2); tx(c, Vector2(mid + 210 * k, yy), str(q[2]), 20, Color.WHITE, 0); c.draw_rect(Rect2(mid - 200 * k, yy + 6 * k, 400 * k * f - 2, 5 * k), Color(kits[0].a)); c.draw_rect(Rect2(mid - 200 * k + 400 * k * f + 2, yy + 6 * k, 400 * k * (1 - f) - 2, 5 * k), Color(kits[1].a))
	tx(c, Vector2(mid, y + 418 * k), "Best on the pitch: %s, %.1f" % [res.best.nm, res.best.rate], 19, Color("ffd34d"), 1, UI.F_BOLD); tx(c, Vector2(mid, y + 442 * k), foot_(), 18, UI.ACID, 1, UI.F_BOLD); ib(c, Rect2(mid - 120 * k, minf(y + 458 * k, size.y - 66 * k), 240 * k, 56 * k), "DONE", _after, Color("2f7a4f"), "", false, 26)
