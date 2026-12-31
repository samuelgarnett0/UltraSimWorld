class_name Rugger
extends Vg
## Rugby, seven a side, on the field by Hope Road. Backwards with your hands, forwards with your legs. He's one of the seven and stays that one.
## opt: us, foe (which clubs, -1 for touch in the park), skill, ours, mates [{n, tag}], gate, len (seconds a half), auto
const TEAMS := [["Weymouth Breakers", "BRE", ["2a5aa8", "8fd0e8", "17202e", "2a5aa8", 2]], ["Dorchester Barrows", "BAR", ["3c7a4a", "e8e2d0", "f2f2ee", "3c7a4a", 2]], ["Salisbury Plainsmen", "PLA", ["d8cfa8", "4a5a3a", "4a5a3a", "d8cfa8", 0]], ["Poole Mudlarks", "MUD", ["6a4a34", "e8b04a", "2a2420", "6a4a34", 2]], ["Yeovil Hides", "HID", ["2c2c30", "c8a878", "2c2c30", "c8a878", 0]], ["Honiton Lace", "LAC", ["f4f2ee", "b86a9a", "f4f2ee", "b86a9a", 2]], ["Shaftesbury Hill", "HIL", ["b8433a", "f2ead2", "f2f2ee", "b8433a", 2]], ["Portland Hammers", "HAM", ["8a93a0", "c8323a", "23262e", "8a93a0", 2]]]
const HL := 33.0; const HW := 19.0; const INGOAL := 5.0; const POST := 2.8; const BARH := 3.0
class P:
	var s := 0; var i := 0; var pos := Vector3.ZERO; var vel := Vector3.ZERO; var to := Vector3.ZERO; var top := 6.6; var sk := .5; var h: Human; var yaw := 0.0; var act := ""; var at := 0.0; var down := 0.0; var bound := false; var cd := 0.0; var legs := 1.0; var step := 0.0; var fend := 0.0; var slow := 0.0; var nm := ""; var side_ := 1.0; var got := 0.0; var quick := false
	var tries := 0; var tk := 0; var ps := 0; var m := 0.0; var won := 0
var T := [[], []]; var me: P; var own: P; var stage: Node3D; var ref_: P; var kits := []; var teams := []; var sk := [.5, .5]; var pts := [0, 0]; var clock := 0.0; var half := 0; var dur := 95.0; var ph := "set"; var pt := 0.0; var bp := Vector3.ZERO; var bv := Vector3.ZERO; var ball: Node3D; var fly := {}; var ruck := {}; var dirn := 1.0; var last_side := 0; var called := 0.0; var bodies := true; var glee := 0.0; var fan_mat: ShaderMaterial; var run_ := false; var conv := {}; var kicks := [0, 0]; var camp := Vector3.ZERO; var look_ := Vector3.ZERO; var yaw := 0.0; var res := {}; var end_t := 0.0; var cue := ""; var cue_c := Color.WHITE; var cue_t := 0.0; var made := -1; var shake := 0.0; var try_x := 0.0; var tut := 0.0; var first_ := 0; var after := ""; var stole := 0
func _stage() -> void:
	super(); for c in vp.get_children(): if c is WorldEnvironment or c is DirectionalLight3D: vp.remove_child(c); c.queue_free()
	cam.environment = null; cam.far = 500.0; vp.own_world_3d = false; vp.world_3d = w.get_world_3d()
	if headless(): vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
func D(s: int) -> float: return dirn if s == 0 else -dirn ## which way they're going
func build() -> void:
	R.randomize(); stage = Node3D.new(); vp.add_child(stage); stage.position = Grounds.RG + Vector3(0, .034, 0); PitchMoves.lend(); PitchMoves.lend(RugMoves.LEN); bodies = not headless() or o.get("bodies", false); dur = o.get("len", 95.0)
	var us: int = o.get("us", 0); var foe: int = maxi(0, int(o.get("foe", -1)))
	if foe == us: foe = (us + 1) % 8
	teams = [TEAMS[us], TEAMS[foe]]; var ez := 0.0 if o.get("auto", false) else .20; sk = [clampf(float(o.get("ours", .5)) + ez, .05, 1.0), clampf(float(o.get("skill", .5)) - ez, .02, 1.0)]
	for s in 2: var k: Array = teams[s][2]; kits.append({a = k[0], b = k[1], c = k[2], s = k[3], pat = k[4], size = 9.0, k = "d8e23a"})
	var ca := Color(kits[0].a); var cb := Color(kits[1].a)
	if Vector3(ca.r - cb.r, ca.g - cb.g, ca.b - cb.b).length() < .35: kits[1] = kits[1].merged({a = "f2ead2", s = "f2ead2", c = "23262e", pat = 0}, true)
	var used := {}; var mt: Array = o.get("mates", []).duplicate()
	for s in 2: for i in 7:
		var p := P.new(); p.s = s; p.i = i; p.sk = clampf(sk[s] + R.randf_range(-.08, .08), .02, 1.0); p.top = 6.15 + p.sk * .85 + (.35 if i in [0, 5, 6] else 0.0); p.nm = TcData.person(R, "m", 60.0, used).nm; T[s].append(p)
		if s == 0 and i != 3 and not mt.is_empty(): p.nm = str(mt.pop_front().n)
	me = T[0][3]; me.nm = str(G.s.name); me.sk = clampf(.25 + G.lvl("rugby") * .007, .2, .95); me.top = 6.5 + G.lvl("fitness") * .010 + G.lvl("rugby") * .006
	if bodies:
		for s in 2: for p: P in T[s]:
			var l := Pitch.look(R, kits[s], p.i + 1, false, int(G.s.look.get("sex", 0)) if s == 0 and int(o.get("foe", -1)) < 0 and R.randf() < .4 else 0)
			if p == me: l = G.s.look.duplicate(true); l.strip = kits[0].merged({num = 104, ink = Pitch.look(R, kits[0], 4, false).num_col})
			p.h = Human.make(l, 0 if p == me else 1); p.h.close_ok = false; stage.add_child(p.h)
	ref_ = P.new(); ref_.top = 6.8; ref_.pos = Vector3(-4, 0, -4)
	if bodies: var rl := Pitch.look(R, {a = "d9789a", b = "23262e", c = "23262e", s = "23262e", pat = 0}, 0, false); rl.erase("num"); ref_.h = Human.make(rl, 1); ref_.h.close_ok = false; stage.add_child(ref_.h)
	ball = Node3D.new(); stage.add_child(ball); if bodies: ball.add_child(RugMoves.ball())
	if bodies: _crowd()
	first_ = R.randi() % 2; _restart(first_); _cam(9.0); Au.play("whistle")
func _crowd() -> void:
	var n: int = clampi(int(o.get("gate", 24)), 0, 90); var st_ := Stadium.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = st_._fan(); st_.free(); mm.instance_count = n
	for i in n:
		var far := R.randf() < .35; var p := Vector3(R.randf_range(-26, 26), -.02, (HW + 3.0 + R.randf() * 1.6) * (1.0 if far else -1.0)); mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, 0.0 if far else PI).scaled(Vector3.ONE * R.randf_range(.95, 1.1)), p)); mm.set_instance_color(i, Color([kits[0].a, kits[0].b, kits[1].a, "2f4f86", "c8443c", "e0a63a", "f2ead2", "2c3444"][R.randi() % 8])); mm.set_instance_custom_data(i, Color(R.randf(), 0.0 if R.randf() < .75 else 1.0, R.randf(), 0))
	var f := MultiMeshInstance3D.new(); f.multimesh = mm; fan_mat = ShaderMaterial.new(); fan_mat.shader = Shader.new(); fan_mat.shader.code = Stadium.FANS; f.material_override = fan_mat; f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; stage.add_child(f)
	for i in 5: var h := Human.make(Look.random(R), 1); h.close_ok = false; stage.add_child(h); h.position = Vector3(-12.0 + i * 6.0 + R.randf_range(-1, 1), -.02, -HW - 2.2); h.rotation.y = PI; h.play(["stand_a", "stand_c", "foldarms" if h.ap.has_animation("foldarms") else "stand_b", "stand_d", "idle"][i])
# ------------------------------------------------------------ starting again
func _restart(by: int) -> void: ## `by` kicks it to the other lot
	ph = "set"; pt = 0.0; own = null; fly = {}; ruck = {}; after = "kick"; last_side = by; bp = Vector3(0, .1, 0); bv = Vector3.ZERO
	for s in 2: for p: P in T[s]: p.down = 0.0; p.bound = false; p.act = ""; p.quick = false; p.to = _spot(p, by)
	made = -1
func _spot(p: P, by: int) -> Vector3: var z := lerpf(-HW + 3.0, HW - 3.0, p.i / 6.0); return Vector3(-D(p.s) * (.8 + absf(z) * .10), 0, z) if p.s == by else Vector3(-D(p.s) * (11.0 + 5.0 * float(p.i % 2)), 0, z)
func _give(s: int, at_: Vector3, what := "") -> void: ## everybody back a bit, and that lot have it from here
	ph = "set"; pt = 0.0; own = null; fly = {}; ruck = {}; after = "tap"; last_side = s; at_.x = clampf(at_.x, -HL + 5.0, HL - 5.0); at_.z = clampf(at_.z, -HW + 4.0, HW - 4.0); bp = at_ + Vector3(0, .1, 0); if what != "": say(what, Color.WHITE, 1.2, "%s ball" % teams[s][0]); Au.play("whistle", 1.0, -8.0)
	for q in 2: for p: P in T[q]: p.bound = false; p.to = _line(p)
	made = -1
func _line(p: P) -> Vector3: ## where he ought to be, going by where the ball is
	var att := own.s if own else last_side; var d := D(att); var b := own.pos if own else (ruck.pos as Vector3 if not ruck.is_empty() else bp); var lane := lerpf(-HW + 3.0, HW - 3.0, p.i / 6.0); var z := clampf(b.z + (lane - b.z) * .82, -HW + 1.5, HW - 1.5)
	if p.s == att: return Vector3(clampf(b.x - d * (2.2 + absf(z - b.z) * .30), -HL - 3.0, HL + 3.0), 0, z)
	if p.i == 0: return Vector3(clampf(b.x + d * 15.0, -HL - 2.0, HL + 2.0), 0, b.z * .5)
	return Vector3(clampf(b.x + d * (7.0 if ruck.is_empty() else 5.5), -HL - 2.0, HL + 2.0), 0, z)
# ------------------------------------------------------------ hands
func _take(p: P) -> void:
	own = p; fly = {}; ph = "play"; p.got = 0.0; last_side = p.s; p.bound = false; made = -1
	if p == me: snd("ui", 1.3, -8.0)
func _pass(a: P, b: P) -> void:
	var lead := b.pos + b.vel * .35; var dist := a.pos.distance_to(lead); var tm := maxf(.22, dist / 15.0); lead = b.pos + b.vel * tm * .9; lead.x = a.pos.x + minf((lead.x - a.pos.x) * D(a.s), -.2) * D(a.s); fly = {k = "pass", a = a, b = b, f = a.pos + Vector3(0, 1.1, 0), to = lead + Vector3(0, 1.15, 0), t = 0.0, d = tm, s = a.s}; own = null; ph = "air"; a.ps += 1; a.quick = false
	var right := (b.pos - a.pos).dot(Vector3(0, 0, 1).rotated(Vector3.UP, 0.0) * D(a.s)) > 0.0; a.yaw = atan2(-D(a.s), 0.0); _do(a, "r_pass" if right else "r_pass_l", 1.25); Au.play("whoosh", 1.5, -14.0); made = -1
func _mate(a: P, sg: float) -> P: ## the best one to give it to on that side (0: either). plus is his right
	var best: P = null; var bs := -9.0
	for q: P in T[a.s]:
		if q == a or q.down > 0.0 or q.bound: continue
		var d := (q.pos - a.pos); var behind := -d.x * D(a.s); var lat := d.z * D(a.s)
		if behind < -.1 or d.length() > 17.0 or (sg != 0.0 and signf(lat) != sg): continue
		var sc := minf(_space(q), 8.0) - d.length() * .28 + (3.0 if q == me and called > 0.0 else 0.0) - (0.0 if d.length() > 2.0 else 3.0); if sg != 0.0: sc = -d.length() * .5 + minf(_space(q), 6.0) * .4
		if sc > bs: bs = sc; best = q
	return best
func _space(q: P) -> float: ## how far off their nearest one is, minding which way we're going
	var m := 20.0; for e: P in T[1 - q.s]: if e.down <= 0.0 and not e.bound: m = minf(m, e.pos.distance_to(q.pos + Vector3(D(q.s) * 1.5, 0, 0)))
	return m
func _kick(a: P, dir: Vector3, hard := 1.0) -> void:
	own = null; ph = "air"; fly = {k = "kick", a = a, s = a.s, t = 0.0}; bp = a.pos + Vector3(D(a.s) * .5, .6, 0); bv = dir.normalized() * (12.5 + 5.0 * hard) + Vector3(0, 10.0 + 2.5 * hard, 0); _do(a, "f_shoot", 1.2); Au.play("punt"); made = -1
# ------------------------------------------------------------ bringing them down
func _hit_(t_: P, c: P, sure := 0.0) -> bool: ## a tackle. true if he goes down
	t_.cd = 1.3; var p := .60 + (t_.sk - c.sk) * .32 + sure - (Perk.p("ru_low", .06) if c == me else 0.0) - (.42 if c.step > 0.0 else 0.0) - (.34 + (G.lvl("strength") * .002 + Perk.p("ru_arm", .10) if c == me else 0.0) if c.fend > 0.0 else 0.0) - (.10 if c.vel.length() > 6.4 else 0.0) + (.10 if c.slow > 0.0 else 0.0)
	if not o.get("auto", false): p += -.13 if c == me else (.08 if t_ == me else 0.0)
	var v := (c.pos - t_.pos); v.y = 0; t_.yaw = atan2(-v.x, -v.z); _do(t_, "r_tackle", 1.15); t_.down = 1.0
	if R.randf() < p:
		t_.down = 1.5; t_.tk += 1; t_.pos = t_.pos.lerp(c.pos - v.normalized() * .85, .8); Au.play("thud"); shake = .4 if me in [t_, c] else .12
		if t_ == me: cue_("GOT THEM", UI.ACID)
		_ruck(c, t_); return true
	c.slow = .45; c.vel *= .75; if c == me: cue_("THROUGH THEM" if c.fend > 0.0 else ("LEFT THEM FOR DEAD" if c.step > 0.0 else "STILL GOING"), UI.ACID)
	if t_ == me: cue_("MISSED", UI.CORAL)
	return false
func _ruck(c: P, by: P) -> void:
	c.side_ = 1.0 if R.randf() < .5 else -1.0; _do(c, "r_fall" if c.side_ > 0 else "r_fall_l", 1.1); c.down = 2.6; ph = "ruck"; pt = 0.0; own = null; last_side = c.s; ruck = {pos = c.pos + Vector3(-D(c.s) * .6, 0, 0), s = c.s, c = c, by = by, push = [0.0, 0.0], mash = 0.0}; bp = ruck.pos + Vector3(0, .12, 0); made = -1
	for s in 2: # two from each lot get there
		var l: Array = T[s].filter(func(q): return q != me and q.down <= 0.0 and q.i != 0); l.sort_custom(func(a, b): return a.pos.distance_to(bp) < b.pos.distance_to(bp)); for i in mini(2, l.size()): l[i].bound = true; l[i].got = 0.0
	if o.get("auto", false) and me.down <= 0.0 and me.pos.distance_to(bp) < 6.0: me.bound = false
func _rucking(d: float) -> void:
	var k: Vector3 = ruck.pos
	for s in 2:
		var j := 0
		for p: P in T[s]:
			if not p.bound: continue
			var at_ := k + Vector3(-D(s) * (.75 + .15 * j), 0, (j - .5) * .8); j += 1; p.to = at_
			if p.pos.distance_to(at_) < .35:
				if p.act == "": ruck.push[s] += 1.0
				p.yaw = lerp_angle(p.yaw, atan2(-D(s), 0.0), 1.0 - exp(-10.0 * d)); p.vel = Vector3.ZERO; p.got += d; var cl := "r_jackal" if s != ruck.s and j == 1 else "r_ruck"
				if p.act != cl: _do(p, cl); p.at = 9.0
	if o.get("auto", false) and me.pos.distance_to(k) < 2.4 and R.randf() < d * 4.0: _mash()
	if pt < 1.75: return
	var a: int = ruck.s; var keep: float = .88 + (ruck.push[a] - ruck.push[1 - a]) * .06 + (sk[a] - sk[1 - a]) * .20 + ruck.mash * (1.0 if a == 0 else -1.0); var won := R.randf() < clampf(keep, .25, .985); var s := a if won else 1 - a
	for q in 2: for p: P in T[q]: if p.bound: p.bound = false; p.act = ""; p.at = 0.0; p.cd = .9; p.slow = .8
	if not won:
		say("TURNOVER", UI.ACID if s == 0 else UI.CORAL, 1.2); stole += int(s == 0)
		if s == 0 and ruck.mash > .08: me.won += 1
	var l: Array = T[s].filter(func(q): return q != me and q.down <= 0.0); if l.is_empty(): l = T[s].filter(func(q): return q != me)
	l.sort_custom(func(x, y): return x.pos.distance_to(k) < y.pos.distance_to(k)); ruck = {}; var h: P = l[0]; h.down = 0.0; h.pos = h.pos.move_toward(k + Vector3(-D(s) * 1.3, 0, 0), 2.0); _take(h); h.quick = true; if clock >= dur: _whistle()
func _mash() -> void: ruck.mash = minf(.42, float(ruck.mash) + .055 * (1.0 + G.lvl("strength") * .006) * Perk.w("ru_ruck", 1.25)); snd("step", .8, -8.0); if me.act != "r_ruck" and me.act != "r_jackal": _do(me, "r_ruck" if ruck.s == 0 else "r_jackal"); me.at = 9.0
# ------------------------------------------------------------ over the line
func _try(p: P) -> void:
	ph = "try"; pt = 0.0; _do(p, "r_try", 1.1); p.down = 2.4; p.tries += 1; pts[p.s] += 5; try_x = p.pos.z; last_side = p.s; own = p; glee = 1.0 if p.s == 0 else .2; say("TRY!", UI.ACID if p.s == 0 else UI.CORAL, 2.2, p.nm); Au.play("cheer" if p.s == 0 else "clap", 1.0, -3.0); Au.play("thud", .8); made = -1
	for q: P in T[p.s]: if q != p and q.down <= 0.0: _do(q, "cheer", 1.0)
func _conversion() -> void:
	ph = "conv"; pt = 0.0; own = null; var d := D(0) if last_side == 0 else D(1); conv = {s = last_side, z = clampf(try_x, -13.0, 13.0), d = d, step = 0, aim = 0.0, pow = 0.0}; conv.pos = Vector3(d * (HL - 15.0), .14, conv.z); bp = conv.pos
	if last_side == 1 or o.get("auto", false): conv.step = 2; conv.ok = R.randf() < .50 + sk[last_side] * .30 - absf(conv.z) * .014; conv.t = 0.0; conv.aimed = Vector3(d * HL, 6.5, (0.0 if conv.ok else signf(R.randf() - .5) * R.randf_range(3.6, 6.0)))
	var k: P = me if last_side == 0 else T[1][2]; for s in 2: for p: P in T[s]: p.down = 0.0; p.act = ""; p.to = Vector3(-d * 4.0 + (p.i % 3) * 1.5, 0, lerpf(-12, 12, p.i / 6.0)) if p.s == last_side else Vector3(d * (HL + 1.0), 0, lerpf(-5, 5, p.i / 6.0))
	var run := (Vector3(d * HL, 0, 0) - conv.pos as Vector3).normalized(); k.pos = conv.pos - run * 1.1 + Vector3(0, -.14, 0) + run.cross(Vector3.UP) * -.75; k.to = k.pos; k.yaw = atan2(-run.x, -run.z); conv.k = k; made = -1
func _boot() -> void: ## a thumb, twice: which way, then how hard
	if conv.step == 0: conv.step = 1; conv.a = conv.aim; pt = 0.0; snd("tick"); return
	if conv.step != 1: return
	conv.step = 2; conv.t = 0.0; var goal := Vector3(conv.d * HL, 0, 0) - (conv.pos as Vector3); goal.y = 0; var need: float = .52 + goal.length() * .012; var pw: float = conv.pow; var hook := clampf(absf(pw - .82) - .10, 0.0, 1.0) * 5.0 * (1.0 if R.randf() < .5 else -1.0) if pw > .92 else 0.0; var ang: float = conv.a * .42; var dir := goal.normalized().rotated(Vector3.UP, ang); var reach := goal.length() / maxf(.3, dir.dot(goal.normalized())); var hit := (conv.pos as Vector3) + dir * reach; var y := 6.6 if pw >= need else lerpf(.6, 2.8, pw / need); conv.aimed = Vector3(conv.d * HL, y, hit.z + hook); conv.ok = absf(conv.aimed.z) < POST - .1 and y > BARH; _do(me, "f_shoot", 1.1)
func _converting(d: float) -> void:
	if conv.step < 2:
		conv.aim = sin(pt * (1.9 - bat_() * .5)); conv.pow = absf(fmod(pt * (.95 - bat_() * .2), 2.0) - 1.0) if conv.step == 1 else 0.0
		if conv.step == 1: conv.pow = 1.0 - conv.pow
		if pt > 9.0: _boot()
		return
	if conv.t == 0.0 and conv.k != me: _do(conv.k, "f_shoot", 1.1)
	conv.t += d; var u := clampf((conv.t - .30) / 1.25, 0, 1.25); var a: Vector3 = conv.pos; var b: Vector3 = conv.aimed; bp = a.lerp(b, u) + Vector3(0, 3.2 * u * (1.0 - u), 0)
	if u >= 1.0 and not conv.has("done"):
		conv.done = true; if conv.ok: pts[conv.s] += 2; kicks[conv.s] += 1
		say("IT'S GOOD" if conv.ok else "NO GOOD", (UI.ACID if conv.s == 0 else UI.CORAL) if conv.ok else Color("c9d3e2"), 1.2); if conv.ok and conv.s == 0: Au.play("clap", 1.0, -4.0)
	if conv.t > 2.4:
		if clock >= dur: _whistle()
		else: _restart(conv.s)
static func bat_() -> float: return clampf(G.lvl("rugby") * .01, 0.0, 1.0)
func _whistle() -> void: ## half time, or the end
	Au.play("whistle")
	if half == 0: half = 1; clock = 0.0; dirn = -dirn; say("HALF TIME", Color.WHITE, 2.0, "%d - %d" % [pts[0], pts[1]]); _restart(1 - first_); return
	ph = "end"; modal = true; end_t = 0.0; zi = 0; own = null; res = {win = pts[0] > pts[1], draw = pts[0] == pts[1]}; var x: float = 4.9 + me.tries * 1.3 + me.tk * .28 + me.won * .5 + minf(1.6, me.m * .02) + minf(.5, me.ps * .05) + (.5 if res.win else 0.0); res.rate = clampf(x, 2.0, 10.0); res.mvp = res.win and res.rate >= 8.3
	if o.get("auto", false) and headless(): _after()
func line_() -> String: return "%s, %s, %d metres" % ["1 try" if me.tries == 1 else "%d tries" % me.tries, "1 tackle" if me.tk == 1 else "%d tackles" % me.tk, int(me.m)]
func _after() -> void: finish({game = "rug", win = res.win, draw = res.draw, score = pts.duplicate(), k = me.tries, a = 0, d = 0, rate = res.rate, mvp = res.mvp, secs = t, line = line_()})
func back() -> void:
	if ph == "end": _after()
	else: super.back()
func quit_() -> void: finish({quit = true, k = me.tries, d = 0, a = 0})
# ------------------------------------------------------------ the thumb
func mode_() -> int: return 5 if ph in ["try", "end"] or ph == "conv" and (conv.s != 0 or conv.step > 1) else 3 if ph == "conv" and conv.s == 0 and conv.step < 2 else (4 if ph == "ruck" and me.pos.distance_to(bp) < 4.5 and me.down <= 0.0 else (2 if own == me else (1 if last_side == 0 else 0)))
func lay() -> void:
	pads = {"rt": "run", JOY_BUTTON_LEFT_SHOULDER: "pl", JOY_BUTTON_RIGHT_SHOULDER: "pr", JOY_BUTTON_A: "s", JOY_BUTTON_X: "x", JOY_BUTTON_Y: "k"}; made = mode_()
	if made == 3: b("s", Vector2(110, 130), 64, "NOW", "g_oval", Color("7fd1ff")); return
	if made == 5: return
	b("run", Vector2(84, 96), 48, "SPRINT", "run", Color("8ce86a"))
	match made:
		2: b("pl", Vector2(306, 104), 44, "PASS LEFT", "g_left", Color("7fd1ff")); b("pr", Vector2(200, 104), 44, "PASS RIGHT", "g_right", Color("7fd1ff")); b("s", Vector2(92, 214), 46, "SIDESTEP", "swap", Color("ffd34d")); b("x", Vector2(200, 212), 40, "HAND OFF", "g_fend", Color("ff7a5a")); b("k", Vector2(300, 204), 34, "KICK", "g_oval", Color("c9a0ff"))
		4: b("s", Vector2(206, 130), 60, "SHOVE" if ruck.get("s", 0) == 0 else "RIP IT OUT", "gym", Color("ff7a5a"))
		1: b("s", Vector2(206, 118), 48, "CALL FOR IT", "talk", Color("7fd1ff"))
		0: b("s", Vector2(206, 130), 58, "TACKLE", "fight", Color("ff7a5a"))
func down(id: String) -> void:
	if ph == "end" or o.get("auto", false): return
	if ph == "conv":
		if id == "s" and conv.s == 0: _boot()
	elif id == "s":
		match mode_():
			4: _mash()
			2: if me.cd <= 0.0 and me.down <= 0.0: me.step = .40; me.cd = 1.1; var sd := stick.x if absf(stick.x) > .15 else (1.0 if R.randf() < .5 else -1.0); me.vel += _w(Vector2(signf(sd), 0)) * 6.5; _do(me, "f_step" if sd > 0 else "f_step_l", 1.4)
			1: called = 2.0; cue_(["YES!", "WITH YOU!", "OUTSIDE!", "HERE!"][R.randi() % 4], Color("7fd1ff")); snd("ui", 1.6, -8.0)
			0: _dive()
	elif own == me and me.down <= 0.0:
		match id:
			"pl", "pr":
				var q := _mate(me, -1.0 if id == "pl" else 1.0)
				if q: _pass(me, q)
				else: cue_("NOBODY THERE", UI.CORAL)
			"x": if me.cd <= 0.0: me.fend = .75; me.cd = 1.4; Au.play("whoosh", 1.2, -12.0)
			"k": _kick(me, _w(stick) if stick.length() > .3 else Vector3(D(0), 0, 0), .8)
func _dive() -> void:
	if me.cd > 0.0 or me.down > 0.0: return
	var c := own
	if c and c.s == 1:
		var v := c.pos + c.vel * .12 - me.pos; v.y = 0
		if v.length() < 2.7: _hit_(me, c, .30 if v.length() < 1.7 else .08); return
	me.cd = 1.2; me.down = .95; _do(me, "r_tackle", 1.2); if stick.length() > .2: me.yaw = atan2(-_w(stick).x, -_w(stick).z)
	me.pos += Vector3(-sin(me.yaw), 0, -cos(me.yaw)) * .9; cue_("TOO FAR AWAY", UI.CORAL)
func _w(v: Vector2) -> Vector3: var f := Vector3(D(0), 0, 0); var r := Vector3(0, 0, D(0)); return f * -v.y + r * v.x ## from the thumb to the grass
func cue_(s: String, c: Color) -> void: cue = s; cue_c = c; cue_t = 1.0
# ------------------------------------------------------------ every moment
func _do(p: P, n: String, s := 1.0) -> void: p.act = n; p.at = float(RugMoves.LEN.get(n, PitchMoves.LEN.get(n, 1.3))) / s; if p.h and p.h.ap.has_animation(n): p.h.play(n, s, true)
func tick(d: float) -> void:
	if not headless(): w.dn.follow(d, G.h(), Grounds.RG)
	cue_t -= d; shake = maxf(0.0, shake - d); glee = maxf(0.0, glee - d * .25); called -= d; pt += d; tut += d; run_ = held.has("run"); if fan_mat: fan_mat.set_shader_parameter("joy", glee)
	hum(.10 + glee * .5)
	if ph == "end": end_t += d; _cam(d); return
	if ph in ["play", "air", "ruck"]: clock += d
	if not made == mode_(): btn.clear(); lay()
	match ph:
		"set": if pt > (1.3 if after == "tap" else 2.2): _go()
		"play": _playing(d)
		"air": _airing(d)
		"ruck": _rucking(d)
		"try": if pt > 2.3: _conversion()
		"conv": _converting(d)
	for s in 2: for p: P in T[s]: _think(p, d)
	for s in 2: for p: P in T[s]: _move(p, d)
	_apart(); ref_.to = bp + Vector3(-3.5, 0, -4.0 * signf(bp.z + .1)); ref_.to.y = 0; _move(ref_, d); _ball(); _cam(d)
func _go() -> void:
	if after == "kick":
		var k: P = T[last_side][3] if last_side == 1 else T[0][2]; bp = Vector3(0, .3, 0); k.pos = Vector3(-D(k.s) * .5, 0, 0); ph = "air"; fly = {k = "kick", a = k, s = k.s, t = 0.0}; bv = Vector3(D(k.s) * R.randf_range(8.5, 10.5), 12.5, R.randf_range(-3.5, 3.5)); _do(k, "f_shoot", 1.2); Au.play("punt"); made = -1; return
	var l: Array = T[last_side].filter(func(q): return q != me and q.down <= 0.0); l.sort_custom(func(a, b): return a.pos.distance_to(bp) < b.pos.distance_to(bp)); var h: P = l[0]; h.pos = Vector3(bp.x, 0, bp.z); _take(h); h.quick = true
func _playing(d: float) -> void:
	var c := own; c.got += d; if c == me: me.m += maxf(0.0, c.vel.x * D(0)) * d
	if c.pos.x * D(c.s) >= HL and absf(c.pos.z) < HW: _try(c); return
	if absf(c.pos.z) > HW or absf(c.pos.x) > HL + INGOAL:
		_give(1 - c.s, c.pos, "INTO TOUCH")
		if clock >= dur: _whistle()
		return
	for e: P in T[1 - c.s]: # anybody near enough
		if e.down > 0.0 or e.cd > 0.0 or e.bound: continue
		var g := e.pos.distance_to(c.pos); var auto_: bool = e != me or o.get("auto", false)
		if g < (1.0 if auto_ else .75) and c.got > .25:
			if _hit_(e, c, 0.0 if auto_ else -.10): return
	if c == me and not o.get("auto", false): return
	if c.quick: # scrum half: away from the bottom of the pile
		if c.got > .32: var q := _mate(c, 0.0); c.quick = false; if q: _pass(c, q)
		return
	var sp := _space(c)
	if sp < 3.0 and c.got > .35 and R.randf() < d * (2.2 + c.sk * 4.5): var q := _mate(c, 0.0); if q and _space(q) > sp + .8: _pass(c, q); return
	if c.got > .5 and called > 0.0 and c.s == 0 and me.down <= 0.0: var b_ := (c.pos.x - me.pos.x) * D(0); if b_ > .2 and c.pos.distance_to(me.pos) < 16.0 and _space(me) > 2.0: called = 0.0; _pass(c, me); return
	if c.pos.x * D(c.s) < -HL + 12.0 and sp < 4.0 and R.randf() < d * .8: _kick(c, Vector3(D(c.s), 0, R.randf_range(-.4, .4)))
func _airing(d: float) -> void:
	fly.t += d
	if fly.k == "pass":
		var u := clampf(fly.t / fly.d, 0, 1); bp = (fly.f as Vector3).lerp(fly.to, u) + Vector3(0, .5 * u * (1 - u) * 4.0 * .35, 0)
		for e: P in T[1 - fly.s]: if e.down <= 0.0 and not e.bound and e.cd <= 0.0 and u > .25 and u < .95 and Vector2(e.pos.x - bp.x, e.pos.z - bp.z).length() < .75: e.cd = .8; if R.randf() < .16 + e.sk * .16: say("INTERCEPTED", UI.ACID if e.s == 0 else UI.CORAL, 1.1); _take(e); return
		if u >= 1.0:
			var b_: P = fly.b; var g := Vector2(b_.pos.x - bp.x, b_.pos.z - bp.z).length(); var drop := .035 + (.07 if _space(b_) < 1.6 else 0.0) - b_.sk * .03
			if b_.down <= 0.0 and g < 2.0 and R.randf() > drop:
				_take(b_)
				if b_.act == "": _do(b_, "r_catch", 2.2)
			elif g < 2.0:
				_give(1 - b_.s, b_.pos, "KNOCK ON")
				if clock >= dur: _whistle()
			else: fly = {k = "kick", a = fly.a, s = fly.s, t = .5}; bv = Vector3(R.randf_range(-2, 2), 1.5, R.randf_range(-2, 2))
		return
	bv.y -= 9.8 * d; bp += bv * d
	if bp.y < .12 and bv.y < 0.0: bp.y = .12; bv.y = -bv.y * R.randf_range(.25, .6); if bv.y < .7: bv.y = 0.0
	if bp.y < .2: bv.x *= 1.0 - 1.5 * d; bv.z = bv.z * (1.0 - 1.5 * d) + R.randf_range(-3, 3) * d * float(absf(bv.y) > .1)
	if absf(bp.z) > HW or absf(bp.x) > HL + INGOAL: 
		_give(1 - int(fly.s), bp, "OUT")
		if clock >= dur: _whistle()
		return
	if fly.t < .45: return
	if ph != "air" or bp.y > 2.1: return
	for s in 2: for p: P in T[s]:
		if p.down <= 0.0 and Vector2(p.pos.x - bp.x, p.pos.z - bp.z).length() < 1.0: _take(p); if p.act == "": _do(p, "r_catch", 1.8)
		if ph != "air": return
func _think(p: P, d: float) -> void: ## where everybody who isn't him wants to be
	p.quick = p.quick and own == p
	if p == me and not o.get("auto", false):
		p.to = p.pos if ph in ["conv"] else _line(p); return
	if p.down > 0.0 or p.bound or ph in ["set", "conv", "try"]: return
	if own == p: # with it under his arm: the way with the fewest people in it
		if p.quick: p.to = p.pos; return
		var best := -99.0; var bd := Vector3(D(p.s), 0, 0)
		for i in 9:
			var a := (i - 4) * .32; var v := Vector3(cos(a) * D(p.s), 0, sin(a)); var sc := cos(a) * 1.7; var q := p.pos + v * 4.0; if absf(q.z) > HW - 1.0: sc -= 1.6 + (absf(q.z) - HW + 1.0) * .8
			for e: P in T[1 - p.s]: if e.down <= 0.0: var g := (e.pos + e.vel * .35 - q); var near := g.length(); if near < 4.2: sc -= (4.2 - near) * .62
			if sc > best: best = sc; bd = v
		p.to = p.pos + bd * 6.0; return
	if ph == "air" and fly.k == "pass" and fly.b == p: p.to = fly.to; p.to.y = 0; return
	if ph == "air" and fly.k == "kick":
		var l := bp + Vector3(bv.x, 0, bv.z) * clampf((bv.y + sqrt(maxf(0.0, bv.y * bv.y + 19.6 * bp.y))) / 9.8, 0, 2.5); l.y = 0; var rank := 0; for q: P in T[p.s]: if q != p and q.down <= 0.0 and (q != me or o.get("auto", false)) and q.pos.distance_to(l) < p.pos.distance_to(l): rank += 1
		if rank < (2 if p.s != fly.s else 1): p.to = l; return
	p.to = _line(p)
	if own and own.s != p.s: # get him
		var rank := 0; for q: P in T[p.s]: if q != p and q.down <= 0.0 and not q.bound and q.pos.distance_to(own.pos) < p.pos.distance_to(own.pos): rank += 1
		var g := own.pos.distance_to(p.pos); var hl := HL * D(own.s)
		if rank < 1 or g < 4.2 or own.pos.x * D(own.s) > p.pos.x * D(own.s): p.to = own.pos + own.vel * clampf(g / 9.0, .0, .8); p.to.x = clampf(p.to.x, -absf(hl) - 1.0, absf(hl) + 1.0)
func _move(p: P, d: float) -> void:
	p.cd -= d; p.step -= d; p.fend -= d; p.slow -= d; p.at -= d
	if p.act != "" and p.at <= 0.0:
		if p.act in ["r_fall", "r_fall_l"] and p.down > .8: p.act = "r_lie" if p.side_ > 0 else "r_lie_l"; p.at = p.down - .75; p.h.play(p.act) if p.h else null
		elif p.act in ["r_tackle", "r_fall", "r_fall_l", "r_lie", "r_lie_l", "r_try"] and p.down > 0.0: _do(p, "r_up", .85 / maxf(.45, p.down))
		else: p.act = ""
	if p.down > 0.0:
		p.down -= d; p.vel = p.vel.move_toward(Vector3.ZERO, 16.0 * d); p.pos += p.vel * d; _body(p, d); return
	var want := Vector3.ZERO; var mine: bool = p == me and not o.get("auto", false) and not ph in ["set", "conv", "try"]
	if mine:
		if stick.length() > .12 and not (ph == "ruck" and p.act in ["r_ruck", "r_jackal"]): want = _w(stick).normalized() * minf(1.0, stick.length()) * (p.top if run_ and p.legs > .05 else p.top * .74); if ph == "ruck" and p.act in ["r_ruck", "r_jackal"]: p.act = ""
		p.legs = clampf(p.legs + (-.11 * Perk.w("ru_lungs", .8) if run_ and want.length() > 4.0 else .085) * d * (1.0 - G.lvl("fitness") * .003), 0.0, 1.0)
	else:
		var v := p.to - p.pos; v.y = 0; var l := v.length(); var f: float = p.top * (1.0 if own == p or l > 5.0 or (own and own.s != p.s and p.pos.distance_to(own.pos) < 7.0) else (.75 if l > 2.0 else .45)); if ph in ["set", "conv"]: f = minf(f, 6.0) if l > 4.0 else 2.2
		if l > .15: want = v / l * minf(f, l * 3.0)
	if own == p: want *= .975
	elif own and own.s != p.s and p != me: want *= .93 # always half a step behind
	if p.slow > 0.0: want *= .62
	if p.act == "r_ruck" or p.act == "r_jackal": want = Vector3.ZERO if p.bound and p.pos.distance_to(p.to) < .4 or p == me else want
	p.vel = p.vel.move_toward(want, (26.0 if p.step > 0.0 else 17.0) * d); p.pos += p.vel * d; p.pos.x = clampf(p.pos.x, -HL - 8.0, HL + 8.0); p.pos.z = clampf(p.pos.z, -HW - 2.0, HW + 2.0)
	if p.vel.length() > .6: p.yaw = lerp_angle(p.yaw, atan2(-p.vel.x, -p.vel.z), 1.0 - exp(-11.0 * d))
	elif not p.act in ["r_ruck", "r_jackal", "f_shoot"] and ph != "conv": var v := bp - p.pos; if v.length() > .6 and own != p: p.yaw = lerp_angle(p.yaw, atan2(-v.x, -v.z), 1.0 - exp(-6.0 * d))
	_body(p, d)
func _apart() -> void: ## nobody stands in anybody
	var A: Array = T[0] + T[1]
	for i in A.size(): for j in range(i + 1, A.size()):
		var a: P = A[i]; var b_: P = A[j]; if a.down > 0.0 or b_.down > 0.0: continue
		var v := b_.pos - a.pos; v.y = 0; var l := v.length(); if l < .62 and l > .001: v = v / l * (.62 - l) * .5; a.pos -= v; b_.pos += v
func _body(p: P, _d: float) -> void:
	if p.h == null: return
	p.h.position = p.pos; p.h.rotation.y = p.yaw
	var v := p.vel.length(); if p.act != "" and not (p.act == "r_catch" and v > 2.0): return
	if own == p and v > 2.6: p.h.play("r_fend" if p.fend > 0.0 else "r_run", v / 4.7)
	elif v > .35: p.h.go(v)
	elif own == null and ph in ["ruck", "air"] or own and own.s != p.s: p.h.play("f_ready")
	else: p.h.play("idle")
func _ball() -> void:
	if own and ph in ["play", "try"]:
		if own.h and own.h.skel:
			var S := own.h.skel; var X := S.global_transform; var r := X * (S.get_bone_global_pose(7) * Vector3(0, -.09, 0)); var e := X * (S.get_bone_global_pose(6) * Vector3.ZERO); var ax := (r - e).normalized(); var c := r.lerp(e, .28) - own.h.global_basis.x * .06 + Vector3(0, .05, 0)
			if own.act in ["r_try", "r_catch", "r_pass", "r_pass_l"]: var l := X * (S.get_bone_global_pose(10) * Vector3(0, -.09, 0)); c = (r + l) * .5; ax = own.h.global_basis.x
			var z := ax.cross(Vector3.UP).normalized(); ball.global_transform = Transform3D(Basis(z.cross(ax).normalized() * -1.0, ax, z).orthonormalized(), c); bp = c - stage.global_position
		else: bp = own.pos + Vector3(0, 1.1, 0)
		return
	ball.position = bp + Vector3(0, .02 if ph != "conv" else .03, 0)
	if ph == "air" or (ph == "conv" and conv.step == 2 and conv.t > .3): var ax2 := (bv if fly.get("k", "") == "kick" else Vector3(1, .1, 1)); ball.rotation = Vector3(t * 9.0, atan2(ax2.x, ax2.z), PI * .5 if fly.get("k", "") == "pass" else 0.0)
	elif ph == "conv": ball.rotation = Vector3(-.12 * conv.d, 0, 0)
	else: ball.rotation = Vector3(0, .6, PI * .5)
func _cam(d: float) -> void:
	if headless(): return
	var B := stage.position; var f := Vector3(D(0), 0, 0); var P_: Vector3; var L: Vector3; var fv := 47.0; var k := 5.0; var bl := own.pos if own else bp; bl.y = 0
	if ph == "conv" and conv.step < 2: var g := (Vector3(conv.d * HL, 0, 0) - conv.pos as Vector3).normalized(); P_ = conv.pos - g * 7.4 + Vector3(0, 2.4, 0) + g.cross(Vector3.UP) * 1.1; L = Vector3(conv.d * HL, 1.6, 0); fv = 40.0
	elif ph == "conv": P_ = Vector3(conv.d * (HL - 27.0), 4.2, conv.z * 1.35); L = Vector3(conv.d * HL, 3.4, 0); fv = 36.0
	elif ph == "try": P_ = bl + Vector3(-f.x * 1.0 * signf(D(last_side) * D(0)) * 4.4, 2.1, 4.6 * (-1.0 if bl.z > 0 else 1.0)); L = bl + Vector3(0, .5, 0); fv = 40.0; k = 3.4
	elif ph == "end": P_ = Vector3(-14, 7, -26); L = Vector3(0, 0, 0)
	else:
		var mid := me.pos.lerp(bl, clampf(me.pos.distance_to(bl) * .03, .1, .38)); var bk := maxf(0.0, (me.pos.x - bl.x) * f.x); P_ = mid - f * (9.8 + bk * .7) + Vector3(0, 5.3 + bk * .16, 0); P_.z = mid.z * .93; L = mid + f * 6.0 + Vector3(0, .6, 0)
	if size.x / size.y < 1.5: fv *= 1.2
	var u := 1.0 if d > 5.0 else 1.0 - exp(-d * k); camp = camp.lerp(P_, u); look_ = look_.lerp(L, 1.0 if d > 5.0 else 1.0 - exp(-d * k * 1.4)); var sh := Vector3(R.randf_range(-1, 1), R.randf_range(-1, 1), 0) * shake * .12; cam.fov = fv if d > 5.0 else lerpf(cam.fov, fv, u); cam.transform = Transform3D(Basis(), camp + B + sh).looking_at(look_ + B)
func at(v: Vector3) -> Vector2: return super(v + stage.position)
func seen(v: Vector3) -> bool: return super(v + stage.position)
# ------------------------------------------------------------ drawn over the top
func paint(c: Control) -> void:
	var k := K()
	if ph == "end": _full(c); return
	var x := UI.margin() * .5 + 14 * k; var y := 12 * k; var tm := maxi(0, int(ceilf(dur - clock)))
	for i in 2: var q := Rect2(x + i * 128 * k, y, 124 * k, 38 * k); c.draw_rect(q, Color("10182a")); c.draw_rect(Rect2(q.position, Vector2(6 * k, q.size.y)), Color(kits[i].a)); tx(c, q.position + Vector2(16 * k, 27 * k), teams[i][1], 20, Color.WHITE, 0, null, 0); tx(c, q.position + Vector2(114 * k, 28 * k), str(pts[i]), 26, UI.ACID, 2, null, 0)
	c.draw_rect(Rect2(x, y + 41 * k, 252 * k, 25 * k), Color(.06, .09, .16, .82)); tx(c, Vector2(x + 12 * k, y + 59 * k), "First half" if half == 0 else "Second half", 16, Color.WHITE, 0, UI.F_BOLD, 0); tx(c, Vector2(x + 240 * k, y + 59 * k), "%d:%02d" % [tm / 60, tm % 60] if tm > 0 else "Last play", 16, UI.ACID if tm > 15 else UI.CORAL, 2, UI.F_BOLD, 0)
	if ph == "conv":
		if conv.s == 0 and conv.step < 2: _sights(c)
	elif ph != "try":
		var p := me.pos + Vector3(0, 2.1, 0); if me.h and me.down <= 0.0 and seen(p): var a := at(p); c.draw_colored_polygon(PackedVector2Array([a + Vector2(-11, -13) * k, a + Vector2(11, -13) * k, a + Vector2(0, 3) * k]), UI.ACID)
		if own != me and own != null and own.s == 0 and G.lvl("rugby") < 40 and ph == "play": var q := me.to; if me.pos.distance_to(q) > 1.6 and seen(q): var a := at(q); for z in [Vector2(9, 5), Vector2(9, -5)]: c.draw_line(a - z * k, a + z * k, Color(1, 1, 1, .5), 3 * k, true)
		var bq := bp
		if seen(bq):
			var a := at(bq); if not Rect2(Vector2.ZERO, size).has_point(a): _arrow(c, a)
		elif not seen(bq): _arrow(c, Vector2(size.x * .5, size.y * 2.0))
		bar(c, Rect2(size.x * .5 - 80 * k, size.y - 26 * k, 160 * k, 8 * k), me.legs, Color("8ce86a") if me.legs > .3 else UI.CORAL)
		if ph == "ruck" and mode_() == 4: var v := clampf(.5 + (ruck.mash as float) * 1.1, 0, 1); bar(c, Rect2(size.x * .5 - 130 * k, size.y * .74, 260 * k, 16 * k), v, UI.ACID); tx(c, Vector2(size.x * .5, size.y * .74 - 10 * k), "TAP TO SHOVE" if ruck.s == 0 else "TAP TO RIP IT OUT", 20, Color.WHITE, 1)
		if own == me: # who he'd be giving it to
			for sg in [-1.0, 1.0]: var q := _mate(me, sg); if q and q.h: var a := at(q.pos + Vector3(0, 2.0, 0)); c.draw_arc(a, 9 * k, 0, TAU, 20, Color("7fd1ff"), 3 * k, true)
	if cue_t > 0.0: tx(c, Vector2(size.x * .5, size.y * .64), cue, 25, Color(cue_c, clampf(cue_t * 3.0, 0, 1)), 1)
	if tut < 16.0 and half == 0 and ph != "conv" and G.lvl("rugby") < 8: tx(c, Vector2(size.x * .5, size.y - 44 * k), ["You can only pass backwards. Run forwards", "Blue rings are who you'd pass to", "Near a pile-up, tap to shove"][int(tut / 5.4) % 3], 18, Color.WHITE, 1, UI.F_BOLD)
func _arrow(c: Control, a: Vector2) -> void: var k := K(); var m := size * .5; var v := (a - m).normalized(); var p := m + v * minf(size.x * .42 / maxf(.01, absf(v.x)), size.y * .40 / maxf(.01, absf(v.y))); var s := v.orthogonal(); c.draw_colored_polygon(PackedVector2Array([p + v * 18 * k, p + s * 11 * k, p - s * 11 * k]), Color("f2efe4"))
func _sights(c: Control) -> void:
	var k := K(); var g := Vector3(conv.d * HL, 0, 0) - (conv.pos as Vector3); g.y = 0; var a_: float = conv.aim if conv.step == 0 else conv.a; var v := g.normalized().rotated(Vector3.UP, a_ * .42); var p0: Vector3 = conv.pos
	for i in 7: var q := p0 + v * (1.0 + i * 1.6) + Vector3(0, .05 + i * .38, 0); c.draw_circle(at(q), (9.0 - i * .8) * k, Color(UI.ACID, .95 - i * .10))
	if conv.step == 1: var r := Rect2(size.x * .5 - 150 * k, size.y - 74 * k, 300 * k, 20 * k); c.draw_rect(r.grow(4 * k), Color(.06, .09, .16, .85)); var need: float = .52 + g.length() * .012; c.draw_rect(Rect2(r.position.x + r.size.x * need, r.position.y, r.size.x * (.92 - need), r.size.y), Color("5ad27a")); c.draw_rect(Rect2(r.position.x + r.size.x * float(conv.pow) - 3 * k, r.position.y - 7 * k, 6 * k, r.size.y + 14 * k), Color.WHITE)
	tx(c, Vector2(size.x * .5, size.y - 100 * k), "WHICH WAY" if conv.step == 0 else "HOW HARD", 26, Color.WHITE, 1)
func _full(c: Control) -> void:
	var k := K(); c.draw_rect(Rect2(Vector2.ZERO, size), Color(.03, .05, .10, minf(.80, end_t * 1.4))); if end_t < .3: return
	var m := size.x * .5; var y := size.y * .5 - 200 * k; tx(c, Vector2(m, y + 46 * k), "YOU WIN" if res.win else ("ALL SQUARE" if res.draw else "YOU LOSE"), 46, UI.ACID if res.win else (Color.WHITE if res.draw else UI.CORAL), 1)
	for i in 2: var q := Rect2(m - 280 * k, y + (76 + i * 66) * k, 560 * k, 58 * k); c.draw_rect(q, Color("10182a")); c.draw_rect(Rect2(q.position, Vector2(8 * k, q.size.y)), Color(kits[i].a)); tx(c, q.position + Vector2(26 * k, 38 * k), teams[i][0], 25, Color.WHITE, 0); tx(c, q.position + Vector2(536 * k, 39 * k), str(pts[i]), 31, UI.ACID, 2)
	tx(c, Vector2(m, y + 252 * k), "You: " + line_(), 25, Color.WHITE, 1); tx(c, Vector2(m, y + 286 * k), "%.1f out of ten%s" % [res.rate, "   Player of the match" if res.mvp else ""], 20, Color("ffd34d"), 1, UI.F_BOLD); ib(c, Rect2(m - 120 * k, minf(y + 320 * k, size.y - 70 * k), 240 * k, 56 * k), "DONE", _after, Color("2f7a4f"), "", false, 26)
# ------------------------------------------------------------ off the pitch
static func play(world: World, op: Dictionary) -> Dictionary:
	var was := Outfit.on(); if world.inside != null: await world.go_out()
	Outfit.put("rug"); world.place(Grounds.RG + Vector3(0, .1, -HW - 6.0)); world.player.visible = false; world.town.backs.now(Grounds.RG, 95.0)
	var r: Dictionary = await Vg.boot(Rugger.new(), op); Outfit.put(was if was != "rug" else "own"); Outfit.kit().dirt["rug"] = 85.0; world.place(Vector3(-131.0, .1, 372.4)); world.player.visible = true; world.player.rotation.y = -PI * .5; world.cam_yaw = -PI * .5; return r
static func room(world: World) -> void:
	while true:
		Pro.hour(); var h := G.h(); var fit: bool = G.s.needs.energy > 16.0; var m := Pro.me("rug"); var it := [{t = "TRAINING NIGHT", sub = "A short one among yourselves. Contact optional, apparently", off = not fit or h > 20.5, why = "Not on those legs" if not fit else "Too dark, somebody'd lose an ear"},
			{t = Pro.side("rug", int(m.team)).to_upper() if Pro.got("rug") else "PLAY FOR A CLUB", sub = "Your team. Matches, practice, who's who" if Pro.got("rug") else "Sundays at two. Bring a towel", col = UI.ACID}]
		var lv := League.live("rug"); if lv >= 0: it.append({t = "WATCH FROM THE TOUCHLINE", sub = "There's one on now"})
		var j := await UI.menu("Rugby", it, {hue = Color("b0533f"), sub = "Rugby level %d" % G.lvl("rugby")}); if j < 0: return
		match j:
			0: await park(world); return
			1: await Pro.open(world, "rug", true); if world.inside == null: return
			2: await League.watch("rug", lv)
static func club(world: World) -> void: ## two sports, one kettle
	while world.inside != null:
		var j := await UI.menu("Hope Road", [{t = "CRICKET", sub = "The oval. Nets, clubs, tea at the interval", right = "%d" % G.lvl("cricket")}, {t = "RUGBY", sub = "The far field. Same tea, more bruises", right = "%d" % G.lvl("rugby")}], {hue = Color("2f7a5a"), sub = "Which bag have you brought?"}); if j < 0: return
		if j == 0: await Wicket.room(world)
		else: await room(world)
static func park(world: World) -> void: ## nobody's counting
	var s := clampf(.10 + G.lvl("rugby") * .008, .10, .75); var r := await play(world, {foe = -1, skill = s, ours = s, len = 60.0, gate = 4}.merged(Pro.tests, true)); if r.get("quit", false): return
	await UI.pass_time("Training night", 55, {energy = -11.0, hygiene = -14.0, social = 8.0}); G.add_xp("rugby", 50.0 + 14.0 * int(r.get("k", 0)) + Pro.shine(r) * 40.0); G.add_xp("strength", 18.0); G.add_xp("fitness", 22.0); UI.toast(["There's mud in places mud shouldn't know about.", "Somebody's lost a tooth. Everybody's delighted.", "Showers, then chips. That's the law here."].pick_random(), UI.TEAL)
