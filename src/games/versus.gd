class_name Versus
extends Booth
## Pub games: somebody with a name on the other side, a bet if you fancy it, and he gets steadier the more he plays.
var foe: Human; var foe_id := ""; var fname := "THEM"; var skill := .6; var stake := 0.0; var bet := 0.0; var mine := true
func person_(at: Vector3, turn := 0.0) -> void:
	var ids: Array = Cast.P.keys().filter(func(i): return Cast.P[i][2] >= 21 and Cast.P[i][2] < 72); foe_id = ids[R.randi() % ids.size()]; fname = Cast.first(foe_id).to_upper()
	if not mate.is_empty(): foe_id = mate.id; fname = str(mate.name).to_upper()
	foe = Stalls.person(self, foe_id, at); foe.rotation.y += turn; var r := RandomNumberGenerator.new(); r.seed = hash([foe_id, kind]); skill = r.randf_range(.30, .92) # Keith is always this good at darts
func played() -> int: return int(G.s.get("played", {}).get(kind.trim_prefix("vr"), 0))
func hand() -> float: return minf(1.0, sqrt(played() / 40.0)) ## 0 the first time, 1 when he has played forty
func good() -> String: return "%s, %s" % [fname, ["CAN'T PLAY", "ALL RIGHT AT THIS", "GOOD AT THIS", "TOO GOOD AT THIS"][clampi(int((skill - .25) * 6.0), 0, 3)]]
func extra() -> void:
	if not on: for i in 2: var v: float = [5.0, 20.0][i]; b("bet%d" % i, "FOR £%d" % v, i + 1, wager.bind(v), UI.PAPER, 170.0)
func wager(v: float) -> void:
	if on or G.s.cash < v + fee(): Au.play("no"); msg = "NOT ENOUGH ON YOU"; return
	_go(); if on: G.s.cash -= v; bet = v
func over(w_: bool, why := "") -> void:
	if not on: return
	var q: Dictionary = G.s.get("played", {}); var pk := kind.trim_prefix("vr"); q[pk] = int(q.get(pk, 0)) + 1; G.s.played = q; score = 1 if w_ else 0; msg = why; done((8 + int(skill * 14.0)) if w_ else 2); banner = ["YOU WIN" if w_ else fname + " WINS", t, w_]; msg = why if why != "" else ("%s SHAKES YOUR HAND" % fname if w_ else "%s BUYS NOTHING" % fname)
	if bet > 0.0:
		if w_: G.s.cash += bet * 2.0; msg += ". %s IS YOURS" % G.gbp(bet)
		else: msg += ". THERE GOES %s" % G.gbp(bet)
		G.add_xp("gambling", 8 + bet * .5)
	bet = 0.0; mated(w_); G.advance(8); foe.emote(-.5 if w_ else .8); Au.play("level" if w_ else "no")

## -------------------------------------------------------------- arrows
class Darts extends Versus:
	const ORD := [20, 1, 18, 4, 13, 6, 10, 15, 2, 17, 3, 19, 7, 16, 8, 11, 14, 9, 12, 5]; const RT := [.0075, .017, .093, .107, .155, .170]
	var left_ := [301, 301]; var was := 301; var thrown := 0; var aim := Vector2.ZERO; var hold_ := -1.0; var fly := {}; var stuck := []; var turn := 0; var wait_ := 0.0; var chalk := []; var ret: MeshInstance3D; var brd: Node3D; var off := Vector2.ZERO; var moon := false; var tot := 0; var sway := Vector2.ZERO; var think := Vector2.ZERO; var mine_d := []
	func view() -> void: var a := size.x / maxf(1.0, size.y); cam.fov = clampf(rad_to_deg(2.0 * atan(.36 / a)), 22.0, 40.0); cam.look_at_from_position(Vector3(.02, .03, 1.75), Vector3(.02, .0, 0))
	func sec(m: MK, r0: float, r1: float, a0: float, a1: float, c: Color, z := .0) -> void:
		var n := maxi(1, ceili(absf(a1 - a0) / .11)); for i in n: var p := a0 + (a1 - a0) * i / n; var q := a0 + (a1 - a0) * (i + 1) / n; m.quad(Vector3(cos(p) * r0, sin(p) * r0, z), Vector3(cos(p) * r1, sin(p) * r1, z), Vector3(cos(q) * r1, sin(q) * r1, z), Vector3(cos(q) * r0, sin(q) * r0, z), c)
	func build() -> void:
		moon = kind == "vrdarts"; brd = Node3D.new(); vp.add_child(brd); var m := MK.new(); var bk := Color("20242c"); var cr := Color("efe2c0"); var rd := Color("d8303c"); var gn := Color("2a8f5c"); if moon: bk = Color("1c1f5c"); cr = Color("8fe0ff"); rd = Color("ff4fa8"); gn = Color("ffe25a")
		m.cyl(Vector3(0, 0, -.045), Vector3(0, 0, -.002), .225, .225, 48, Color("14161c")); sec(m, .170, .222, 0, TAU, Color("181a22") if not moon else Color("0d0f38"), .0)
		for i in 20: var a := PI * .5 - i * TAU / 20.0; var h := TAU / 40.0; var d := i % 2 == 0; sec(m, RT[1], RT[2], a - h, a + h, bk if d else cr); sec(m, RT[2], RT[3], a - h, a + h, rd if d else gn); sec(m, RT[3], RT[4], a - h, a + h, bk if d else cr); sec(m, RT[4], RT[5], a - h, a + h, rd if d else gn)
		sec(m, .0, RT[0], 0, TAU, rd, .001); sec(m, RT[0], RT[1], 0, TAU, gn, .001); put(m, Vector3.ZERO, .0, brd); var wi := MK.new(); var wc := Color("c4ccd6")
		for i in 20: var a := PI * .5 - (i + .5) * TAU / 20.0; var d := Vector3(cos(a), sin(a), 0); wi.cyl(d * RT[1] + Vector3(0, 0, .002), d * .176 + Vector3(0, 0, .002), .0006, .0006, 4, wc)
		for r: float in RT: for i in 40: var a := i * TAU / 40.0; var e := (i + 1) * TAU / 40.0; wi.cyl(Vector3(cos(a) * r, sin(a) * r, .002), Vector3(cos(e) * r, sin(e) * r, .002), .0006, .0006, 4, wc)
		put(wi, Vector3.ZERO, .0, brd); for i in 20: var a := PI * .5 - i * TAU / 20.0; var l := words(str(ORD[i]), Vector3(cos(a), sin(a), 0) * .197 + Vector3(0, 0, .004), .034, Color("f4f0e4"), Vector3.ZERO, brd); l.outline_size = 0
		var back := MK.new()
		if not moon:
			back.box(Vector3(0, -.2, -.09), Vector3(4.0, 3.2, .06), Color("6a2f3a")); for i in 21: back.box(Vector3(-2.0 + i * .2, -.2, -.058), Vector3(.012, 3.2, .006), Color("5a2632"))
			back.box(Vector3(0, 0, -.052), Vector3(.56, .60, .02), Color("4a2f20")); for s: float in [-1.0, 1.0]: back.box(Vector3(s * .30, .0, -.02), Vector3(.03, .62, .08), Color("7a5232"))
			for s: float in [-1.0, 1.0]: back.box(Vector3(0, s * .315, -.02), Vector3(.63, .03, .08), Color("7a5232"))
			back.box(Vector3(-.50, .02, -.05), Vector3(.27, .46, .02), Color("7a5232")); back.box(Vector3(-.50, .02, -.038), Vector3(.24, .43, .01), Color("1f2a26")); for i in 3: glow(Vector3(.09, .012, .03), Vector3(-.12 + i * .12, .345, .03), Color("ffe9b8"))
			put(back, Vector3.ZERO, .004)
		else: # wherever this is, there's no floor in it
			for i in 70: var a := R.randf() * TAU; var r := R.randf_range(.5, 3.4); glow(Vector3.ONE * R.randf_range(.004, .014), Vector3(cos(a) * r, sin(a) * r * .7, -R.randf_range(.4, 3.0)), [Color("ffffff"), Color("8fe0ff"), Color("ffb0e0")][i % 3])
			back.ball(Vector3(-1.15, .42, -3.0), Vector3(.62, .62, .62), Color("5a68d8"), 28, 18); back.ball(Vector3(.95, -.62, -2.6), Vector3(.30, .30, .30), Color("ff8a5a"), 22, 14); put(back, Vector3.ZERO, .006)
		for i in 9: chalk.append(words("", Vector3(-.50, .185 - i * .048, -.02), .044 if i > 0 else .036, Color("f4f6ee"))); chalk[-1].outline_size = 0
		var g := MK.new(); for i in 20: var a := i * TAU / 20.0; var e := (i + 1) * TAU / 20.0; g.cyl(Vector3(cos(a), sin(a), 0) * .016, Vector3(cos(e), sin(e), 0) * .016, .0016, .0016, 5, Color("5af0ff"))
		g.ball(Vector3.ZERO, Vector3(.0025, .0025, .0025), Color.WHITE, 8, 6); ret = put(g, Vector3.ZERO, .0); ret.visible = false; person_(Vector3(.52, -1.70, -.02 if not moon else -.35), .25); foe.scale = Vector3.ONE * .98; msg = "%s FANCIES A GAME. %s" % [fname, "301, FINISH ON A DOUBLE" if skill > .5 else "101, FINISH ON A DOUBLE"]; _chalk()
	func dart(c: Color) -> MeshInstance3D: ## point at nought, flights towards the thrower
		var m := MK.new(); m.cyl(Vector3.ZERO, Vector3(0, 0, .022), .0006, .0016, 6, Color("d0d8e0")); m.cyl(Vector3(0, 0, .022), Vector3(0, 0, .072), .0042, .0036, 10, Color("e0b04a")); m.cyl(Vector3(0, 0, .072), Vector3(0, 0, .108), .0020, .0020, 6, Color("20222a")); for i in 2: m.box(Vector3(0, 0, .122), Vector3(.034, .0012, .034) if i == 0 else Vector3(.0012, .034, .034), c, Vector2(.8, 1))
		return put(m, Vector3.ZERO, .0010)
	func start() -> void: var n := 301 if skill > .5 and not moon else 101; left_ = [n, n]; turn = 0; hold_ = -1.0; _visit(); msg = "%d EACH. FINISH ON A DOUBLE" % n; tot = n
	func _visit() -> void:
		for s in stuck: s.queue_free()
		stuck = []; thrown = 0; was = left_[turn]; wait_ = 1.0; fly = {}; if turn == 1: think = pick(left_[1])
		_chalk()
	func _chalk() -> void:
		var l := ["YOU   %s" % fname.left(8), "%d     %d" % [left_[0], left_[1]], "", "", "", "", "", "", ""]; if on: l[3] = "YOUR GO" if turn == 0 else fname.left(9); l[4] = "%d TO COME" % (3 - thrown); var o := out(left_[turn]); l[6] = o
		for i in l.size(): chalk[i].text = l[i]
	func out(n: int) -> String: return "BULL" if n == 50 else ("DOUBLE %d" % (n / 2) if n <= 40 and n % 2 == 0 else ("" if n > 40 else "ODD. FIX IT"))
	func spot(n: int, mul := 1) -> Vector2: ## where on the board that is
		if n == 25 or n == 50: return Vector2.ZERO
		var a := PI * .5 - ORD.find(n) * TAU / 20.0; return Vector2(cos(a), sin(a)) * [.128, .163, .100][[1, 2, 3].find(mul)]
	func pick(n: int) -> Vector2: ## what somebody sensible goes for
		if n == 50: return Vector2.ZERO
		if n <= 40: return spot(n / 2, 2) if n % 2 == 0 else spot(1 if n <= 9 else [1, 3, 7][R.randi() % 3])
		if n <= 60: return spot(clampi(n - 40, 1, 20))
		return spot(20 if skill > .45 or R.randf() < .5 else 19, 3)
	func worth(p: Vector2) -> Array: ## [points, is a double, what to shout]
		var r := p.length(); if r <= RT[0]: return [50, true, "BULLSEYE"]
		if r <= RT[1]: return [25, false, "25"]
		if r > RT[5]: return [0, false, "NOTHING"]
		var n: int = ORD[posmod(roundi((PI * .5 - p.angle()) / (TAU / 20.0)), 20)]; if r >= RT[2] and r <= RT[3]: return [n * 3, false, "TREBLE %d" % n]
		return [n * 2, true, "DOUBLE %d" % n] if r >= RT[4] else [n, false, str(n)]
	func tap(p: Vector2, _i: int) -> void:
		if on and turn == 0 and fly.is_empty() and wait_ <= 0.0 and hold_ < 0.0: hold_ = 0.0; var q := ray_z(p, 0.0); aim = Vector2(q.x, q.y + .055); aim = aim.limit_length(.26)
	func drag(_p: Vector2, r: Vector2, _i: int) -> void: if hold_ >= 0.0: aim = (aim + Vector2(r.x, -r.y) * (1.15 / size.y) * .42).limit_length(.26)
	func lift(_p: Vector2, _i: int) -> void:
		if hold_ < 0.0: return
		if hold_ < .22: hold_ = -1.0; msg = "HOLD, STEADY, THEN LET GO"; since = t; return
		var e := aim + sway; hold_ = -1.0; loose(e + Vector2(R.randfn(), R.randfn()) * (.0065 - .0040 * hand()))
	func loose(e: Vector2) -> void: var d := dart(Color("ff5a4c") if turn == 0 else Color("4ac0ff")); fly = {n = d, a = Vector3(.10 if turn == 0 else .22, -.10, 1.55), b = e, t = 0.0}; Au.play("whoosh", 1.7, -12)
	func tick(d: float) -> void:
		if moon: off = Vector2(sin(t * .55) * .10, sin(t * .83) * .045); brd.position = Vector3(off.x, off.y, 0.0); brd.rotation = Vector3(sin(t * .7) * .10, sin(t * .5) * .16, 0)
		if on: wait_ -= d
		if hold_ >= 0.0: hold_ += d; var am := lerpf(.045, .014, hand()) * (lerpf(1.0, .22, smoothstep(0.0, 1.0, hold_)) + maxf(0.0, hold_ - 2.4) * .35); sway = Vector2(sin(t * 2.9) + .5 * sin(t * 6.1 + 1.0), cos(t * 2.3) + .5 * sin(t * 5.3)) * am * .6; ret.position = Vector3(aim.x + sway.x, aim.y + sway.y, .02); ret.scale = Vector3.ONE * (1.0 + am * 24.0)
		ret.visible = hold_ >= 0.0
		if on and turn == 1 and fly.is_empty() and wait_ <= 0.0 and thrown < 3: var sg := lerpf(.040, .0085, skill); var g := think + off + Vector2(R.randfn(), R.randfn()) * sg; loose(g); foe.play("point" if thrown % 2 == 0 else "idle")
		if not fly.is_empty():
			fly.t += d / (.34 if not moon else .75); var k: float = minf(fly.t, 1.0); var e := Vector3(fly.b.x, fly.b.y, .0); var p: Vector3 = (fly.a as Vector3).lerp(e, k) + Vector3(0, .17 * 4.0 * k * (1.0 - k) * (1.0 if not moon else .35), 0); var n: Node3D = fly.n; n.position = p; n.rotation = Vector3(lerpf(.30, -.14, k), 0, t * 7.0 * (1.0 - k))
			if k >= 1.0: _hit()
		if on and thrown >= 3 and fly.is_empty() and wait_ <= 0.0: turn = 1 - turn; _visit(); _chalk()
		for i in stuck.size(): var q: Node3D = stuck[i]; if moon: q.position = brd.transform * (q.get_meta("at") as Vector3)
	func _hit() -> void:
		var rel: Vector2 = fly.b - off; var n: Node3D = fly.n; fly = {}; var wv := worth(rel); stuck.append(n); n.set_meta("at", Vector3(rel.x, rel.y, .0)); thrown += 1; Au.play("knock", 1.6, -2); var left2: int = left_[turn] - int(wv[0]); var p := at(Vector3(rel.x + off.x, rel.y + off.y + .03, 0)); pop(wv[2], p, GOLD if wv[0] >= 40 else CREAM, 46); wait_ = .85 if turn == 1 else .25
		if left2 == 0 and wv[1]: left_[turn] = 0; _chalk(); over(turn == 0, "%s TO FINISH. LOVELY" % wv[2]); return
		if left2 < 2: left_[turn] = was; thrown = 3; wait_ = 1.4; pop("BUST", size * Vector2(.5, .4), Color("ff5a4c"), 90); Au.play("no")
		else:
			left_[turn] = left2; if thrown == 3: wait_ = 1.3; var s := was - left2; if s >= 100: pop("%d!" % s, size * Vector2(.5, .32), GOLD, 90); Au.play("good")
			if turn == 1: think = pick(left2)
		_chalk()
	func demo(i: int) -> void: if turn == 0 and fly.is_empty() and wait_ <= 0.0 and i % 40 == 0: loose(pick(left_[0]) + off + Vector2(R.randfn(), R.randfn()) * .008)

## -------------------------------------------------------------- pool, pub rules
class Pool extends Versus:
	const HL := .915; const HW := .457; const BR := .0265; const MOUTH := .062; const PK := [Vector2(-.932, -.474), Vector2(.0, -.497), Vector2(.932, -.474), Vector2(-.932, .474), Vector2(.0, .497), Vector2(.932, .474)]
	var P := PackedVector2Array(); var V := PackedVector2Array(); var sp := []; var N := []; var live := []; var kindb := [] # 0 white, 1 red, 2 yellow, 3 black
	var ang := 0.0; var pull := 0.0; var pf := -1; var af := -1; var aa := 0.0; var moving := false; var turn := 0; var col := [0, 0]; var visits := 1; var potted := []; var first := -1; var fouled := ""; var hand_ := false; var cue: MeshInstance3D; var spin := Vector2.ZERO; var guide: MeshInstance3D; var gm: ImmediateMesh; var wait_ := 0.0; var plan := {}; var jab := 0.0; var jabv := 0.0; var follow := Vector2.ZERO; var tray := []; var mvb := false; var still := 0.0; var clink := 0.0
	func view() -> void: var a := size.x / maxf(1.0, size.y); cam.fov = clampf(rad_to_deg(2.0 * atan(.72 / a)), 38.0, 56.0); cam.look_at_from_position(Vector3(.05, 1.42, 1.02), Vector3(.05, -.02, .02))
	func build() -> void:
		var m := MK.new(); var cloth := Color("2f7fa8"); var wood := Color("6a3f2a"); m.box(Vector3(0, -.03, 0), Vector3(HL * 2 + .02, .06, HW * 2 + .02), cloth); m.box(Vector3(0, -.12, 0), Vector3(HL * 2 + .30, .12, HW * 2 + .30), wood.darkened(.35))
		for s: float in [-1.0, 1.0]: # cushions stop short of the pockets, and slope back into them
			m.box(Vector3(0, .012, s * (HW + .105)), Vector3(HL * 2 + .30, .062, .10), wood); m.box(Vector3(s * (HL + .105), .012, 0), Vector3(.10, .062, HW * 2 + .16), wood)
			for e: float in [-1.0, 1.0]: m.box(Vector3(e * (HL * .5 - .0), .012, s * (HW + .028)), Vector3(HL - MOUTH - .048, .044, .056), cloth.darkened(.14))
			m.box(Vector3(s * (HL + .028), .012, 0), Vector3(.056, .044, HW * 2 - MOUTH * 1.9), cloth.darkened(.14)); for i in 3: for e: float in [-1.0, 1.0]: m.ball(Vector3(e * HL * (.25 + i * .25), .043, s * (HW + .105)), Vector3(.008, .003, .008), Color("f4ead0"), 10, 6)
		for p: Vector2 in PK: m.cyl(Vector3(p.x, -.05, p.y), Vector3(p.x, .0015, p.y), .054, .054, 28, Color("0a0810")); m.cyl(Vector3(p.x, .043, p.y), Vector3(p.x, .0445, p.y), .062, .062, 28, Color("0a0810")); 
		m.box(Vector3(-HL * .58, .001, 0), Vector3(.004, .002, HW * 2), Color("d8ecf4")); for i in 16: var a := PI * .5 + i * PI / 16.0; var c := PI * .5 + (i + 1) * PI / 16.0; m.cyl(Vector3(-HL * .58 + cos(a) * .15, .001, sin(a) * .15), Vector3(-HL * .58 + cos(c) * .15, .001, sin(c) * .15), .002, .002, 4, Color("d8ecf4"))
		m.cyl(Vector3(HL * .5, .0, 0), Vector3(HL * .5, .002, 0), .007, .007, 12, Color("d8ecf4")); put(m); var fl := MK.new(); fl.box(Vector3(0, -.82, -.4), Vector3(6, .04, 4.4), Color("4a2f3c")); for i in 9: fl.box(Vector3(-2.7 + i * .68, -.798, -.4), Vector3(.10, .004, 4.4), Color("5a3a48"))
		fl.box(Vector3(0, .2, -2.3), Vector3(6, 2.1, .06), Color("3a4a6a")); put(fl)
		var q := MK.new(); q.cyl(Vector3.ZERO, Vector3(-.004, 0, 0), .006, .006, 12, Color("5aa0d8")); q.cyl(Vector3(-.004, 0, 0), Vector3(-.02, 0, 0), .006, .0065, 12, Color("f8f2e0")); q.cyl(Vector3(-.02, 0, 0), Vector3(-.80, 0, 0), .0065, .011, 12, Color("d8b078")); q.cyl(Vector3(-.80, 0, 0), Vector3(-1.38, 0, 0), .011, .015, 12, Color("3a1f2a")); cue = put(q, Vector3.ZERO, .002)
		gm = ImmediateMesh.new(); guide = MeshInstance3D.new(); guide.mesh = gm; var gmt := Cab.flat(Color.WHITE); gmt.vertex_color_use_as_albedo = true; gmt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; guide.material_override = gmt; vp.add_child(guide); _rack(); person_(Vector3(.45, -.80, -HW - .75), -.1); msg = good() + ". WANTS A FRAME"
	func _rack() -> void:
		for n in N: n.queue_free()
		N = []; P = PackedVector2Array(); V = PackedVector2Array(); sp = []; live = []; kindb = []; var ord := [1, 2, 1, 1, 3, 2, 2, 1, 2, 1, 1, 2, 2, 1, 2]; _ball(Vector2(-HL * .58, 0), 0); var i := 0
		for r in 5: for c in r + 1: _ball(Vector2(HL * .5 + r * BR * 1.76, (c - r * .5) * BR * 2.03) + Vector2(R.randf_range(-.0004, .0004), R.randf_range(-.0004, .0004)), ord[i]); i += 1
	func _ball(p: Vector2, k: int) -> void:
		var m := MK.new(); var c: Color = [Color("f8f4e8"), Color("d82c3c"), Color("f4c02c"), Color("16141c")][k]; m.ball(Vector3.ZERO, Vector3.ONE * BR, c, 20, 14); if k == 0: for v: Vector3 in [Vector3.UP, Vector3.DOWN, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]: m.ball(v * BR * .985, Vector3.ONE * .0032, Color("d82c3c"), 8, 6)
		if k == 3: for v: Vector3 in [Vector3.UP, Vector3.DOWN]: m.ball(v * BR * .72, Vector3(.0135, .0086, .0135), Color("f8f4e8"), 14, 8)
		var n := put(m, Vector3(p.x, BR, p.y), .0024); if k == 3: for s: float in [1.0, -1.0]: var l := words("8", Vector3(0, s * (BR + .0012), 0), .018, Color("16141c"), Vector3(-PI * .5 * s, 0, 0), n); l.outline_size = 0
		n.rotation = Vector3(R.randf_range(-.5, .3), R.randf_range(-.4, .4), 0) if k == 3 else Vector3(R.randf() * 3.0, R.randf() * 3.0, 0); P.append(p); V.append(Vector2.ZERO); sp.append(Vector2.ZERO); live.append(true); kindb.append(k); N.append(n)
	func start() -> void:
		_rack(); tray = []; turn = 0 if R.randf() < .5 else 1; col = [0, 0]; visits = 1; hand_ = true; moving = false; ang = 0.0; pull = 0.0; plan = {}; wait_ = 1.4; msg = "YOU BREAK" if turn == 0 else "%s BREAKS" % fname; since = t
	func left_of(who: int) -> int:
		var n := 0; for i in range(1, 16): if live[i] and kindb[i] == col[who]: n += 1
		return n
	func on_ball(who: int, i: int) -> bool: return live[i] and i > 0 and (kindb[i] != 3 if col[who] == 0 else (kindb[i] == col[who] or (kindb[i] == 3 and left_of(who) == 0)))
	# ---- fingers: anywhere aims, the strip down the right is the cue
	func strip() -> Rect2: return Rect2(size.x - UI.margin() - 92, size.y * .22, 92, size.y * .60)
	func dial() -> Vector2: return Vector2(UI.margin() + 66, size.y - 170)
	func mygo() -> bool: return on and turn == 0 and not moving and jabv <= 0.0
	func tap(p: Vector2, i: int) -> void:
		if not mygo(): return
		if strip().grow(26).has_point(p): pf = i; pull = 0.0; return
		if p.distance_to(dial()) < 74: spin = ((p - dial()) / 52.0).limit_length(1.0); Au.play("tick"); return
		var c := at(Vector3(P[0].x, BR, P[0].y)); if hand_ and p.distance_to(c) < 60: mvb = true; return
		af = i; aa = NAN; var g := ray(p, BR); if p.distance_to(c) > 70: ang = (Vector2(g.x, g.z) - P[0]).angle()
	func drag(p: Vector2, r: Vector2, i: int) -> void:
		if i == pf: pull = clampf((p.y - strip().position.y - 20.0) / (strip().size.y - 40.0), 0, 1)
		elif mvb:
			var g := ray(p, BR); var q := Vector2(clampf(g.x, -HL + BR * 1.5, -HL * .58), clampf(g.z, -HW + BR * 1.5, HW - BR * 1.5)); if range(1, 16).all(func(j): return not live[j] or P[j].distance_to(q) > BR * 2.05): P[0] = q
		elif i == af: var c := P[0]; var a := ray(p - r, BR); var e := ray(p, BR); var x := (Vector2(e.x, e.z) - c); var y := (Vector2(a.x, a.z) - c); if x.length() > .04 and y.length() > .04: ang += wrapf(x.angle() - y.angle(), -PI, PI) * (.55 if r.length() < 8.0 else 1.0)
	func lift(_p: Vector2, i: int) -> void:
		mvb = false; if i == af: af = -1
		if i == pf:
			pf = -1
			if pull > .06 and mygo(): strike(ang, pull)
			else: pull = 0.0
	func strike(a: float, pw: float) -> void: ang = a; jab = pw; jabv = 1.0; pull = pw
	func _shoot() -> void:
		var pw := jab; V[0] = Vector2.from_angle(ang) * (.25 + pow(pw, 1.35) * 4.3); follow = spin; spin = Vector2.ZERO; moving = true; still = 0.0; first = -1; potted = []; fouled = ""; hand_ = false; pull = 0.0; Au.play("knock", 1.5 + pw * .3, -8 + pw * 8.0)
	func tick(d: float) -> void:
		clink -= d
		if jabv > 0.0: jabv -= d * 9.0; if jabv <= 0.0: _shoot()
		if moving:
			var n := 6; for i in n: step(d / n)
			var mv := false; for i in 16: if live[i] and V[i].length_squared() > 1e-6: mv = true
			still = 0.0 if mv else still + d; if still > .35: moving = false; _rule()
		elif on and turn == 1: wait_ -= d; _think(d)
		for i in 16: if live[i]: var q := Vector3(P[i].x, BR, P[i].y); var mvd: Vector3 = q - N[i].position; if mvd.length() > .00001: N[i].basis = (Basis(Vector3(mvd.z, 0, -mvd.x).normalized(), mvd.length() / BR) * N[i].basis).orthonormalized(); N[i].position = q
		cue.visible = on and not moving; var back := .03 + pull * .30 * (1.0 if jabv <= 0.0 else jabv); var dir := Vector3(cos(ang), 0, sin(ang)); cue.position = Vector3(P[0].x, BR + .012, P[0].y) - dir * (BR + back) + Vector3(0, .02 * back, 0); cue.rotation = Vector3(0, -ang, -.09); _guide()
	func step(h: float) -> void: ## one small moment on the table
		for i in 16:
			if not live[i]: continue
			var v := V[i]; var s := v.length(); if s < .012: V[i] = Vector2.ZERO; continue
			v *= maxf(0.0, s - (.30 + s * .16) * h) / s; var p := P[i] + v * h; var inx := absf(p.x) > HL - MOUTH; var inm := absf(p.x) < MOUTH * .86
			if absf(p.y) > HW - BR and not inx and not inm: p.y = signf(p.y) * (HW - BR); v.y *= -.78; v.x = v.x * .97 + (follow.x * .22 * s * -signf(p.y) if i == 0 else 0.0); if s > .15: Au.play("knock", .8, -22 + s * 4.0)
			if absf(p.x) > HL - BR and absf(p.y) < HW - MOUTH: p.x = signf(p.x) * (HL - BR); v.x *= -.78; v.y = v.y * .97 + (follow.x * .22 * s * signf(p.x) if i == 0 else 0.0); if s > .15: Au.play("knock", .8, -22 + s * 4.0)
			for k in 6: # the jaws, then the drop
				var q: Vector2 = PK[k]; if p.distance_squared_to(q) > .02: continue
				for e: float in [-1.0, 1.0]:
					var j := Vector2(e * MOUTH * .86, signf(q.y) * (HW + .006)) if k % 3 == 1 else (Vector2(signf(q.x) * (HL - MOUTH), signf(q.y) * (HW + .006)) if e < 0 else Vector2(signf(q.x) * (HL + .006), signf(q.y) * (HW - MOUTH))); var g := p - j; var l := g.length(); if l < BR + .006 and l > .0001: var nn := g / l; p = j + nn * (BR + .006); var vn := v.dot(nn); if vn < 0.0: v -= nn * vn * 1.6
				if p.distance_to(q) < .046: _pot(i, k); break
			if live[i] and (absf(p.x) > HL + .05 or absf(p.y) > HW + .06): _pot(i, 0)
			P[i] = p; V[i] = v if live[i] else Vector2.ZERO
		for i in 16: if live[i]: for j in range(i + 1, 16):
			if not live[j] or (V[i] == Vector2.ZERO and V[j] == Vector2.ZERO): continue
			var g := P[j] - P[i]; var l2 := g.length_squared(); if l2 >= BR * BR * 4.0 or l2 < 1e-9: continue
			var l := sqrt(l2); var n := g / l; var o := (BR * 2.0 - l) * .5; P[i] -= n * o; P[j] += n * o; var rv := (V[i] - V[j]).dot(n); if rv <= 0.0: continue
			var im := n * rv * .97; if i == 0 and first < 0: first = j; var iv := V[0]; V[0] += iv * (-follow.y) * .42 * absf(iv.normalized().dot(n)); follow.y = 0.0
			V[i] -= im; V[j] += im; if clink <= 0.0: clink = .03; Au.play("tick", 1.1 + R.randf() * .15, clampf(-20.0 + rv * 9.0, -24, 0))
	func _pot(i: int, k: int) -> void:
		live[i] = false; V[i] = Vector2.ZERO; potted.append(i); Au.play("knock", .6, 0); var n: Node3D = N[i]; var q: Vector2 = PK[k]; var tw := create_tween(); tw.tween_property(n, "position", Vector3(q.x, -.09, q.y), .16); if i > 0: pop(["", "RED", "YELLOW", "BLACK"][kindb[i]], at(Vector3(q.x, .08, q.y)), GOLD, 38)
	func _rule() -> void: ## everything has stopped. Now, whose go is it
		var me := turn; var ot := 1 - me; var white := potted.has(0); var bl := range(1, 16).filter(func(i): return kindb[i] == 3)[0] as int; var name_ := "YOU" if me == 0 else fname; var before := 0; for i in range(1, 16): if kindb[i] == col[me] and (live[i] or potted.has(i)): before += 1
		if white: fouled = "WHITE DOWN"
		elif first < 0: fouled = "HIT NOTHING"
		elif col[me] == 0: if kindb[first] == 3: fouled = "HIT THE BLACK FIRST"
		if fouled == "" and col[me] != 0 and first > 0: if kindb[first] != col[me] and not (kindb[first] == 3 and before == 0): fouled = "WRONG BALL FIRST"
		if potted.has(bl): var good_: bool = col[me] != 0 and before == 0 and fouled == ""; over((me == 0) == good_, "BLACK DOWN. GAME" if good_ else "BLACK DOWN TOO SOON"); return
		var got_ := potted.filter(func(i): return i > 0); if col[me] == 0 and fouled == "" and not got_.is_empty(): col[me] = kindb[got_[0]]; col[ot] = 3 - int(col[me]); pop("%s: %s" % [name_, "REDS" if col[me] == 1 else "YELLOWS"], size * Vector2(.5, .36), GOLD, 60)
		if white: live[0] = true; P[0] = Vector2(-HL * .58, 0); hand_ = true
		if white: for z in 40:
			if range(1, 16).all(func(j): return not live[j] or P[j].distance_to(P[0]) > BR * 2.05): break
			P[0] = Vector2(R.randf_range(-HL + .05, -HL * .58), R.randf_range(-.35, .35))
		if fouled != "": turn = ot; visits = 2; msg = "FOUL. %s. TWO SHOTS TO %s" % [fouled, "YOU" if ot == 0 else fname]; Au.play("no"); since = t
		elif got_.any(func(i): return kindb[i] == col[me]):
			msg = ""; if me == 1: foe.emote(.5)
		else:
			visits -= 1; since = t; msg = "ONE MORE SHOT"
			if visits <= 0: turn = ot; visits = 1; msg = ("YOUR GO" if turn == 0 else "%s'S GO" % fname)
		plan = {}; wait_ = 1.0; pull = 0.0; if me == 0: G.add_xp("gambling", 1)
	func clear_(a: Vector2, b_: Vector2, skip: Array, r := BR * 1.92) -> bool:
		for i in range(1, 16): if live[i] and not skip.has(i): var c := Geometry2D.get_closest_point_to_segment(P[i], a, b_); if c.distance_to(P[i]) < r: return false
		return true
	func best_() -> Dictionary: ## the easiest pot on the table, for whoever's asking
		var o := {}; var top := -1.0
		for i in range(1, 16):
			if not on_ball(turn, i): continue
			for k in 6:
				var pk: Vector2 = PK[k] * Vector2(.985, .97); var dr := (pk - P[i]).normalized(); var gh := P[i] - dr * BR * 2.0; var ln := gh - P[0]; var cut := ln.normalized().dot(dr); if cut < .25 or absf(gh.x) > HL - BR or absf(gh.y) > HW - BR or not clear_(P[0], gh, [i]) or not clear_(P[i], pk, [i], BR * 1.8): continue
				if k % 3 == 1 and absf(dr.y) < .55: continue
				var s := cut * cut / (.4 + ln.length() * .5 + P[i].distance_to(pk)); if s > top: top = s; o = {a = ln.angle(), pw = clampf(.20 + (ln.length() + P[i].distance_to(pk) * 1.25 / cut) * .17, .22, .85), i = i, s = s}
		return o
	func _think(d: float) -> void:
		if plan.is_empty() and wait_ <= .6:
			if hand_ and P[0].x > -HL * .5: P[0] = Vector2(-HL * .58, 0)
			plan = {a = 0.0 + R.randf_range(-.02, .02), pw = .95} if range(1, 16).all(func(i): return live[i] and P[i].x > .3) else best_()
			if plan.is_empty(): # nothing on. Get to one, at least
				var l := range(1, 16).filter(func(i): return on_ball(turn, i)); l.sort_custom(func(x, y): return P[x].distance_to(P[0]) < P[y].distance_to(P[0])); var t_: int = l[0]; for i in l: if clear_(P[0], P[i], [i]): t_ = i; break
				plan = {a = (P[t_] - P[0]).angle(), pw = R.randf_range(.25, .5)}
			else: plan.a += R.randfn() * lerpf(.034, .0035, skill); plan.pw *= R.randf_range(.92, 1.1)
		if not plan.is_empty(): ang = lerp_angle(ang, plan.a, minf(1.0, d * 6.0)); pull = plan.pw * clampf(-wait_ * 1.4, 0, 1); if wait_ < -1.0: strike(plan.a, plan.pw); plan = {}; wait_ = 1.0
	func _guide() -> void: ## where it's going, as far as he can honestly tell
		gm.clear_surfaces(); if not mygo(): return
		var dr := Vector2.from_angle(ang); var o := P[0]; var bt := 9.0; var hit := -1; for i in range(1, 16):
			if not live[i]: continue
			var g := P[i] - o; var pr := g.dot(dr); var pd := g.length_squared() - pr * pr; if pr > 0.0 and pd < BR * BR * 4.0: var tt := pr - sqrt(BR * BR * 4.0 - pd); if tt < bt: bt = tt; hit = i
		for ax in 2: var lim: float = [HL - BR, HW - BR][ax]; if absf(dr[ax]) > .0001: var tt: float = (signf(dr[ax]) * lim - o[ax]) / dr[ax]; if tt < bt: bt = tt; hit = -1
		gm.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var e := o + dr * bt; _strip(o + dr * BR * 1.2, e, .0022, Color(1, 1, 1, .85)); for i in 22: var a := i * TAU / 22.0; var c := (i + 1) * TAU / 22.0; _strip(e + Vector2.from_angle(a) * BR, e + Vector2.from_angle(c) * BR, .0014, Color(1, 1, 1, .9))
		if hit > 0: var n := (P[hit] - e).normalized(); var ln := lerpf(.10, .34, hand()); _strip(P[hit] + n * BR, P[hit] + n * (BR + ln), .0020, Color(1.0, .85, .25, .95) if on_ball(0, hit) else Color(1.0, .3, .25, .95)); var tg := dr - n * dr.dot(n); if tg.length() > .02: _strip(e, e + tg.normalized() * ln * tg.length(), .0014, Color(.7, .9, 1, .7))
		gm.surface_end()
	func _strip(a: Vector2, c: Vector2, w_: float, cl: Color) -> void: var n := (c - a).normalized().orthogonal() * w_; var y := .004; for v: Vector2 in [a - n, a + n, c + n, a - n, c + n, c - n]: gm.surface_set_color(cl); gm.surface_add_vertex(Vector3(v.x, y, v.y))
	func draw_(c: Control) -> void:
		if not on: return
		for s in 2: # who's on what, and how many are left
			var x := size.x * .5 + (-250 if s == 0 else 250); var nm := "YOU" if s == 0 else fname; tx(nm, Vector2(x, 52), 40 if turn == s else 30, GOLD if turn == s else CREAM, true); var cl: Color = [CREAM, Color("e8404c"), Color("f4c02c")][col[s]]; if col[s] != 0: for i in 7: c.draw_circle(Vector2(x - 78 + i * 26, 78), 10, UI.INK); c.draw_circle(Vector2(x - 78 + i * 26, 78), 8, cl if i < left_of(s) else Color(1, 1, 1, .14))
		if visits > 1: tx("2 SHOTS", Vector2(size.x * .5, 56), 32, Color("5af0ff"), true)
		if mygo():
			var r := strip(); UI.bar(c, r, Color(0, 0, 0, .78), 2, Color(CREAM, .5), .0); var y := r.position.y + 20 + pull * (r.size.y - 40); c.draw_rect(Rect2(r.position + Vector2(10, 12), Vector2(r.size.x - 20, y - r.position.y - 12)), Color("5ad06a").lerp(Color("ff5a4c"), pull)); c.draw_rect(Rect2(r.position.x - 6, y - 8, r.size.x + 12, 16), CREAM); tx("PULL", Vector2(r.get_center().x, r.end.y + 34), 28, CREAM, true)
			var q := dial(); c.draw_circle(q, 58, UI.INK); c.draw_circle(q, 54, Color("f8f4e8")); c.draw_arc(q, 30, 0, TAU, 24, Color(0, 0, 0, .18), 2); c.draw_circle(q + spin * 44.0, 10, Color("d82c3c")); tx("SPIN", q + Vector2(0, 92), 26, CREAM, true); if hand_: tx("DRAG THE WHITE WHERE YOU WANT IT", Vector2(size.x * .5, size.y - 40), 28, CREAM, true)
	func demo(_i: int) -> void:
		if not mygo(): return
		var g := best_() if not live.all(func(x): return x) else {a = .01, pw = .95}; if g.is_empty(): g = {a = R.randf() * TAU, pw = .5}
		strike(g.a, g.pw)
