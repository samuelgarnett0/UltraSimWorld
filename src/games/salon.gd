class_name Salon
extends Felt
## Four more tables, only at the big place in the city: three card brag, sic bo, the big wheel and high card.
const KINDS := ["brag", "sicbo", "bigwheel", "war"]
const DW := .30 # how far the wheel stands back

func _table() -> void:
	super()
	if kind in ["brag", "war"]:
		var t := MK.new(); t.box(Vector3(0, .015, -.655), Vector3(.92, .03, .13), Color("1a1420")); for i in 9: t.cyl(Vector3(-.40 + i * .1, .038, -.71), Vector3(-.40 + i * .1, .038, -.60), .042, .042, 12, Color(CC[[2, 2, 3, 3, 4, 4, 5, 5, 6][i]]))
		t.box(Vector3(1.05, .07, -.60), Vector3(.24, .14, .30), Color("20182c"), Vector2(1, .8)); t.box(Vector3(.99, .05, -.42), Vector3(.18, .05, .08), Color("f7f0e0")); var n := MeshInstance3D.new(); n.mesh = t.commit(Mats.toon(.004)); n.position.x = .15; vp.add_child(n)
	if kind == "sicbo": _shaker()
	if kind == "bigwheel": _bigwheel3d()
func _cloth(c: Control) -> void:
	super(c)
	match kind:
		"brag": _brag_cloth(c)
		"sicbo": _sic_cloth(c)
		"bigwheel": _bw_cloth(c)
		"war": _war_cloth(c)
func _people() -> void:
	super(); if kind == "bigwheel": dealer.position = Vector3(.92, -1.10, -1.02); dealer.rotation.y = PI - .36
func _mid(r: Rect2) -> Vector3: var c: Vector2 = r.get_center() / PX - Vector2(FW, FD) * .5; return Vector3(c.x, 0, c.y)
func tapped(v: Vector3) -> void:
	if stage != "bet": return
	for z in {brag = _brz(), sicbo = _sz(), bigwheel = _bwz(), war = _wz()}[kind]: if (z[1] as Rect2).has_point(P(v.x, v.z)): bet(z[0], _mid(z[1]) + (Vector3(0, 0, .06) if (z[1] as Rect2).size.y > 150 else Vector3.ZERO)); return
func _more() -> void:
	match kind:
		"brag": await _brag()
		"sicbo": await _sicbo()
		"bigwheel": await _bigwheel()
		"war": await _war()
func _choices() -> void:
	if kind == "brag": _b("play", "PLAY  " + G.gbp(bets.get("ante", 0.0)), 0, func(): chose.emit("play"), UI.TEAL, 240.0); _b("fold", "FOLD", 1, func(): chose.emit("fold"), UI.CORAL, 240.0)
	elif kind == "war": _b("war", "GO TO WAR  " + G.gbp(bets.get("main", 0.0)), 0, func(): chose.emit("war"), UI.TEAL, 310.0); _b("half", "TAKE HALF", 1, func(): chose.emit("half"), UI.CORAL, 310.0)

# ------------------------------------------------------------ three card brag, against the house
const HAND := ["HIGH CARD", "PAIR", "FLUSH", "RUN", "RUNNING FLUSH", "PRIAL"]
const PLUS := [0, 1, 4, 6, 30, 40] # to one, on the pair-or-better spot
const ANTE := [0, 0, 0, 1, 4, 5]   # and what a good hand pays on the ante whatever the dealer has
static func brag(h: Array) -> Array: ## [what it is, then the cards that settle it]
	var v := h.map(func(c): return 14 if c[0] == 1 else int(c[0])); v.sort(); v.reverse(); var fl: bool = h[0][1] == h[1][1] and h[1][1] == h[2][1]; var run: bool = v[0] - v[1] == 1 and v[1] - v[2] == 1
	if v == [14, 3, 2]: run = true; v = [3, 2, 1]
	if v[0] == v[1] and v[1] == v[2]: return [5] + v
	if run and fl: return [4] + v
	if run: return [3] + v
	if fl: return [2] + v
	if v[0] == v[1]: return [1, v[0], v[2]]
	if v[1] == v[2]: return [1, v[1], v[0]]
	return [0] + v
static func over(a: Array, b: Array) -> int: ## 1 if a is better, -1 if b is, 0 if they are the same
	for i in mini(a.size(), b.size()): if a[i] != b[i]: return 1 if a[i] > b[i] else -1
	return 0
static func plays(b: Array) -> bool: return b[0] > 0 or b[1] >= 12 ## the dealer needs a queen
static func bpays(me: Array, him: Array, went: bool) -> Dictionary: ## for one on each spot, what comes back, stake included
	var o := {plus = float(PLUS[me[0]] + 1) if me[0] > 0 else 0.0, ante = 0.0, play = 0.0}; if not went: return o
	var q := over(me, him); if not plays(him): o.ante = 2.0; o.play = 1.0
	elif q > 0: o.ante = 2.0; o.play = 2.0
	elif q == 0: o.ante = 1.0; o.play = 1.0
	o.ante += ANTE[me[0]]; return o
func _brz() -> Array: return [["plus", Rect2(P(-.62, .30), Vector2(.52, .36) * PX), "PAIR OR BETTER"], ["ante", Rect2(P(.06, .30), Vector2(.52, .36) * PX), "ANTE"]]
func _brag_cloth(c: Control) -> void:
	for z in _brz(): zone(c, z[0], z[1], GOLD, Color(0, 0, 0, .16)); T(c, z[2], (z[1] as Rect2).position + Vector2((z[1] as Rect2).size.x * .5, 34), 32, CREAM)
	T(c, "THE DEALER NEEDS A QUEEN TO PLAY", P(.0, -.095), 32, Color(GOLD, .9)); var x := P(-1.36, -.52)
	for i in 5: var k := 5 - i; var y := x + Vector2(0, i * 47.0); c.draw_string(UI.F_TITLE, y, HAND[k], HORIZONTAL_ALIGNMENT_LEFT, -1, 32, CREAM); c.draw_string(UI.F_TITLE, y + Vector2(290, 0), "%d TO 1" % PLUS[k], HORIZONTAL_ALIGNMENT_LEFT, -1, 32, GOLD)
func _brag() -> void:
	clear_cards(); tags = []; msg = ""; deck = Pack.shoe(1, R)
	if not bets.has("ante"): # the side spot can be played by itself
		msg = "PAIR OR BETTER ONLY"
	var a := []; var b := []; var nb := []; var at := func(s: int, i: int) -> Vector3: return Vector3(-.235 + i * .235, 0, .14 if s == 0 else -.33)
	for i in 3:
		a.append(deck.pop_back()); card(a[-1], at.call(0, i)); if not await W(.30): return
		b.append(deck.pop_back()); nb.append(card(b[-1], at.call(1, i), false)); if not await W(.24): return
	var me := brag(a); var him := brag(b); tags = [[HAND[me[0]], Vector3(.62, 0, .14), 40, GOLD if me[0] > 0 else CREAM]]; if not await W(.3): return
	var went := false
	if bets.has("ante"):
		stage = "play"; msg = "PLAY OR FOLD?"; _buttons(); var q = await chose; if gone: return
		stage = "deal"; went = q == "play" and spend(bets.ante); if went: bets.play = bets.ante; pile("play", bets.play, Vector3(.78, 0, .48)); Au.play("till", 1.4, -8)
		msg = "" if went else "FOLDED"; _buttons()
	for n in nb: _turn(n); if not await W(.24): return
	tags.append([HAND[him[0]] if plays(him) else "DOESN'T PLAY", Vector3(.66, 0, -.33), 40]); if not await W(.7): return
	var pay := bpays(me, him, went); var back := {}; for k in bets: if pay[k] > 0.0: back[k] = bets[k] * pay[k]
	if went: msg = "THE DEALER HASN'T A QUEEN" if not plays(him) else ["THE HOUSE HAS IT", "ALL SQUARE", "YOU HAVE IT"][over(me, him) + 1]
	if bets.has("play"): hits.append(["play", bets.play, Vector3(.78, 0, .48), false])
	await finish(back, me[0] >= 4); if last.has("hits"): last.hits = last.hits.filter(func(h): return h[0] != "play")
	tags = []; clear_cards()

# ------------------------------------------------------------ sic bo: three dice under a glass
const TOT := {4: 60, 5: 30, 6: 18, 7: 12, 8: 8, 9: 7, 10: 6, 11: 6, 12: 7, 13: 8, 14: 12, 15: 18, 16: 30, 17: 60}
func _sz() -> Array:
	var o := [["small", Rect2(P(-1.22, -.14), Vector2(.44, .33) * PX), "SMALL", "4 TO 10"], ["big", Rect2(P(.78, -.14), Vector2(.44, .33) * PX), "BIG", "11 TO 17"], ["triple", Rect2(P(-.76, -.14), Vector2(1.52, .13) * PX), "ANY TRIPLE", "30 TO 1"]]
	for i in 7: o.append(["t%d" % (4 + i), Rect2(P(-.76 + i * .2172, .00), Vector2(.2172, .095) * PX), str(4 + i), ""]); o.append(["t%d" % (11 + i), Rect2(P(-.76 + i * .2172, .095), Vector2(.2172, .095) * PX), str(11 + i), ""])
	for i in 6: o.append(["d%d" % (i + 1), Rect2(P(-.93 + i * .31, .21), Vector2(.31, .25) * PX), "", ""])
	return o
static func spays(k: String, d: Array) -> float: ## what comes back for one, stake included
	var t: int = d[0] + d[1] + d[2]; var tri: bool = d[0] == d[1] and d[1] == d[2]
	match k:
		"small": return 2.0 if t <= 10 and not tri else 0.0
		"big": return 2.0 if t >= 11 and not tri else 0.0
		"triple": return 31.0 if tri else 0.0
	var n := int(k.substr(1)); if k[0] == "t": return float(TOT[n] + 1) if t == n else 0.0
	return [0.0, 2.0, 3.0, 13.0][d.count(n)]
func _pips(c: Control, o: Vector2, n: int, s: float) -> void:
	c.draw_rect(Rect2(o - Vector2(s, s), Vector2(s, s) * 2), Color("f4ecdc")); c.draw_rect(Rect2(o - Vector2(s, s), Vector2(s, s) * 2), UI.INK, false, 3.0)
	for p in [[[0, 0]], [[-1, -1], [1, 1]], [[-1, -1], [0, 0], [1, 1]], [[-1, -1], [1, 1], [-1, 1], [1, -1]], [[-1, -1], [1, 1], [-1, 1], [1, -1], [0, 0]], [[-1, -1], [1, 1], [-1, 1], [1, -1], [-1, 0], [1, 0]]][n - 1]: c.draw_circle(o + Vector2(p[0], p[1]) * s * .52, s * .19, Color("c02a3a") if n in [1, 4] else UI.INK, true, -1, true)
func _sic_cloth(c: Control) -> void:
	for z in _sz():
		var r: Rect2 = z[1]; var o := r.get_center(); var k: String = z[0]
		if k[0] == "d" : zone(c, k, r, GOLD, Color(0, 0, 0, .18)); _pips(c, o - Vector2(0, 16), int(k.substr(1)), 40); T(c, "1:1  2:1  12:1", o + Vector2(0, 54), 21, Color(CREAM, .75)); continue
		if k[0] == "t" and k != "triple": zone(c, k, r, Color(GOLD, .8), Color(0, 0, 0, .10)); T(c, z[2], o - Vector2(30, 0), 42, CREAM); T(c, "%d:1" % TOT[int(k.substr(1))], o + Vector2(36, 4), 22, Color(GOLD, .9)); continue
		zone(c, k, r, GOLD, {small = Color("2f5fb0", .6), big = Color("c02a3a", .6)}.get(k, Color("d99a1a", .35))); T(c, z[2], o - Vector2(0, 24 if k != "triple" else 12), 66 if k != "triple" else 48); T(c, z[3], o + Vector2(0, 40 if k != "triple" else 24), 26, Color(CREAM, .8))
	for i in past.size(): var q := P(-1.30 + i * .092, -.60); c.draw_circle(q, 25, Color("2f5fb0") if past[i] <= 10 else Color("c02a3a"), true, -1, true); T(c, str(absi(past[i])), q, 28)
var dome: MeshInstance3D
func _shaker() -> void:
	_dice3d(3); var o := Vector3(0, 0, -.42); var m := MK.new(); m.cyl(o, o + Vector3(0, .03, 0), .25, .24, 32, Color("b8842a")); m.cyl(o + Vector3(0, .03, 0), o + Vector3(0, .034, 0), .21, .21, 32, Color("7a1f2c")); var n := MeshInstance3D.new(); n.mesh = m.commit(Mats.toon(.004)); vp.add_child(n)
	var s := SphereMesh.new(); s.radius = .215; s.height = .36; s.radial_segments = 32; s.rings = 12; dome = MeshInstance3D.new(); dome.mesh = s; var g := StandardMaterial3D.new(); g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; g.albedo_color = Color(.82, .94, 1.0, .20); g.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; g.rim_enabled = false; dome.material_override = g; dome.position = o + Vector3(0, .05, 0); vp.add_child(dome)
	for i in 3: dice[i].position = _dspot(i); dice[i].basis = top(i + 2, i * 1.3)
func _dspot(i: int) -> Vector3: return Vector3(0, .076, -.42) + Vector3(cos(i * TAU / 3.0 + .5), 0, sin(i * TAU / 3.0 + .5)) * .078
func _sicbo() -> void:
	msg = "NO MORE BETS"; tags = []; var d := [R.randi_range(1, 6), R.randi_range(1, 6), R.randi_range(1, 6)]; var end := d.map(func(n): return top(n, R.randf() * TAU)); var t := 0.0; var bn := 0; if dealer: dealer.play("serve", 1.2)
	while t < 1.0 and not gone:
		await get_tree().process_frame; t = minf(1.0, t + get_process_delta_time() / 1.9 * (2.2 if quick else 1.0)); var k := 1.0 - smoothstep(.55, 1.0, t)
		for i in 3: var a := t * 40.0 + i * 2.1; dice[i].position = _dspot(i) + Vector3(sin(a) * .05, absf(sin(a * 1.3)) * .10, cos(a * .9) * .05) * k; dice[i].basis = (end[i] as Basis) * Basis(Vector3(1, .4 * i, .5).normalized(), k * (26.0 + i * 5.0) * (1.0 - t))
		dome.position.y = .05 + absf(sin(t * 46.0)) * .016 * k; if int(t * 14.0) > bn and t < .8: bn = int(t * 14.0); Au.play("wood", 1.8 + randf() * .5, -12)
	if gone: return
	var tot: int = d[0] + d[1] + d[2]; var tri: bool = d[0] == d[1] and d[1] == d[2]; past.append(tot); if past.size() > 9: past.pop_front()
	msg = "%d   %d   %d     %s" % [d[0], d[1], d[2], "TRIPLE" if tri else ("%d  %s" % [tot, "SMALL" if tot <= 10 else "BIG"])]; hot = "triple" if tri else ("small" if tot <= 10 else "big"); redraw(); tags = [[str(tot), Vector3(.36, .05, -.42), 84, GOLD]]; if not await W(.8): return
	var back := {}; var st := false; for q in bets: var x := spays(q, d); if x > 0.0: back[q] = bets[q] * x; st = st or x >= 13.0
	await finish(back, st); tags = []; hot = ""

# ------------------------------------------------------------ the big wheel
const PAYS := {"1": 1, "3": 3, "5": 5, "10": 10, "20": 20, "gull": 45, "crown": 45}
const RIM := ["1", "3", "1", "5", "1", "10", "1", "3", "1", "5", "3", "1", "gull", "1", "3", "1", "20", "1", "5", "3", "1", "10", "1", "3", "1", "5", "1", "3", "1", "10", "1", "5", "crown", "3", "1", "5", "1", "20", "3", "1", "5", "1", "3", "10", "1", "3", "1", "1"]
const WC := {"1": "e8b23a", "3": "2f7fb8", "5": "7a3fb0", "10": "2f9c5a", "20": "d8323c", "gull": "f4ecdc", "crown": "15161f"}
var big: Node3D; var flap: Node3D; var ba := 0.0; var bv := .25; var disc: Cab.Glass
func _bwz() -> Array:
	var o := []; var i := 0
	for k in PAYS: o.append([k, Rect2(P(-1.12 + i * .322, .14), Vector2(.312, .32) * PX), {gull = "THE GULL", crown = "THE CROWN"}.get(k, k)]); i += 1
	return o
func _bw_cloth(c: Control) -> void:
	for z in _bwz():
		var r: Rect2 = z[1]; var o := r.get_center(); var col := Color(WC[z[0]]); var dk: bool = z[0] == "gull"; zone(c, z[0], r, GOLD, Color(col, .85)); var ink := UI.INK if dk or z[0] == "1" else CREAM
		if z[0] in ["gull", "crown"]: _mark(c, o - Vector2(0, 26), z[0], 46.0, ink); T(c, z[2], Vector2(o.x, r.end.y - 52), 26, ink)
		else: T(c, z[2], o - Vector2(0, 20), 108, ink)
		T(c, "%d TO 1" % PAYS[z[0]], Vector2(o.x, r.end.y - 24), 25, Color(ink, .85))
	T(c, "PICK WHERE SHE STOPS", P(-.98, .05), 34, Color(GOLD, .9))
func _mark(c: Control, o: Vector2, k: String, s: float, col: Color) -> void: ## a gull in flight, or a crown
	if k == "gull": for q in [-1.0, 1.0]: c.draw_arc(o + Vector2(q * s * .5, s * .30), s * .52, -PI * .93 if q > 0 else -PI * .90, -PI * .10 if q > 0 else -PI * .07, 20, col, s * .17, true)
	else: c.draw_colored_polygon(PackedVector2Array([o + Vector2(-s, s * .5), o + Vector2(-s, -s * .45), o + Vector2(-s * .5, 0), o + Vector2(0, -s * .7), o + Vector2(s * .5, 0), o + Vector2(s, -s * .45), o + Vector2(s, s * .5)]), Color(GOLD) if col == CREAM else col)
func _disc(c: Control) -> void:
	var o := Vector2(512, 512); var n := RIM.size(); var st := TAU / n; c.draw_rect(Rect2(0, 0, 1024, 1024), Color(0, 0, 0, 0)); c.draw_circle(o, 508, Color("5a2f1c"), true, -1, true)
	for i in n:
		var a := i * st - PI * .5; var pts := PackedVector2Array([o + Vector2.from_angle(a - st * .5) * 250.0]); for j in 5: pts.append(o + Vector2.from_angle(a - st * .5 + st * j / 4.0) * 486.0)
		pts.append(o + Vector2.from_angle(a + st * .5) * 250.0); c.draw_colored_polygon(pts, Color(WC[RIM[i]])); c.draw_line(o + Vector2.from_angle(a - st * .5) * 250.0, o + Vector2.from_angle(a - st * .5) * 486.0, Color("2a1c12"), 4.0, true)
		var ink := UI.INK if RIM[i] in ["gull", "1"] else CREAM; c.draw_set_transform(o + Vector2.from_angle(a) * 432.0, a + PI * .5)
		if RIM[i] in ["gull", "crown"]: _mark(c, Vector2.ZERO, RIM[i], 24.0, ink)
		else: var z := 58 if RIM[i].length() == 1 else 46; var l := UI.F_TITLE.get_string_size(RIM[i], HORIZONTAL_ALIGNMENT_LEFT, -1, z).x; c.draw_string(UI.F_TITLE, Vector2(-l * .5, z * .36), RIM[i], HORIZONTAL_ALIGNMENT_LEFT, -1, z, ink)
		c.draw_set_transform(Vector2.ZERO)
	c.draw_circle(o, 250, Color("6b2238"), true, -1, true); c.draw_arc(o, 250, 0, TAU, 90, GOLD, 10.0, true); c.draw_arc(o, 490, 0, TAU, 120, GOLD, 12.0, true); c.draw_arc(o, 176, 0, TAU, 80, Color(GOLD, .6), 4.0, true)
	for i in 12: var a := TAU * i / 12.0; c.draw_colored_polygon(PackedVector2Array([o + Vector2.from_angle(a - .13) * 90.0, o + Vector2.from_angle(a) * 236.0, o + Vector2.from_angle(a + .13) * 90.0]), Color(GOLD, .75 if i % 2 else .35))
	c.draw_circle(o, 88, GOLD, true, -1, true); c.draw_circle(o, 70, Color("8a5a1a"), true, -1, true)
const WR := .47; const WO := Vector3(-.05, .26, -.46); const TILT := -.80
func _bigwheel3d() -> void:
	disc = Cab.Glass.new(Vector2i(1024, 1024), _disc); disc.transparent_bg = true; disc.render_target_update_mode = SubViewport.UPDATE_ONCE; vp.add_child(disc)
	var stand := Node3D.new(); stand.position = WO; stand.rotation.x = TILT; vp.add_child(stand); var s := MK.new(); s.cyl(Vector3(0, 0, -.05), Vector3(0, 0, -.012), WR + .035, WR + .035, 64, Color("7a4320")); for q: float in [-1.0, 1.0]: s.box(Vector3(q * .34, -.42, -.07), Vector3(.07, .62, .05), Color("5a2f1c"))
	var sn := MeshInstance3D.new(); sn.mesh = s.commit(Mats.toon(.004)); stand.add_child(sn)
	big = Node3D.new(); stand.add_child(big); var qd := QuadMesh.new(); qd.size = Vector2.ONE * WR * 2.0; var d := MeshInstance3D.new(); d.mesh = qd; d.material_override = Cab.flat(Color.WHITE, disc.get_texture()); var dm := d.material_override as StandardMaterial3D; dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; dm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR; big.add_child(d)
	var m := MK.new(); for i in RIM.size(): var a := (i + .5) * TAU / RIM.size(); var p := Vector3(sin(a), cos(a), 0) * WR * .955; m.cyl(p, p + Vector3(0, 0, .03), .0065, .0065, 6, Color("ffe08a"))
	m.cyl(Vector3.ZERO, Vector3(0, 0, .05), .05, .03, 20, Color("d8a03a")); var mn := MeshInstance3D.new(); mn.mesh = m.commit(Mats.toon(.002)); big.add_child(mn)
	flap = Node3D.new(); flap.position = Vector3(0, WR + .055, .022); stand.add_child(flap); var f := MK.new(); f.cyl(Vector3(0, .0, 0), Vector3(0, -.115, 0), .024, .004, 10, Color("f4ecdc")); f.ball(Vector3.ZERO, Vector3.ONE * .034, Color("d8323c"), 12, 8); var fn := MeshInstance3D.new(); fn.mesh = f.commit(Mats.toon(.003)); flap.add_child(fn)
static func at_top(a: float) -> int: ## which piece is under the flap when it is turned this far, anticlockwise
	return posmod(roundi(a / (TAU / 48.0)), 48)
func _process(d: float) -> void:
	super(d)
	if big and bv != 0.0: ba += bv * d * (1.0 if not busy else 0.0); big.rotation.z = ba
	if flap: flap.rotation.z = move_toward(flap.rotation.z, 0.0, d * 5.0)
func _bigwheel() -> void:
	msg = "NO MORE BETS"; tags = []; if dealer: dealer.play("serve", 1.2)
	var i := R.randi() % RIM.size(); var st := TAU / RIM.size(); var a0 := ba; var a1 := ba + TAU * 4.0; a1 += fposmod(i * st + R.randf_range(-.36, .36) * st - a1, TAU); var t := 0.0; var n := floori(a0 / st + .5); Au.play("whoosh", .8, -8)
	while t < 1.0 and not gone:
		await get_tree().process_frame; t = minf(1.0, t + get_process_delta_time() / 6.2 * (2.6 if quick else 1.0)); ba = lerpf(a0, a1, 1.0 - pow(1.0 - t, 2.7)); big.rotation.z = ba
		var k := floori(ba / st + .5); if k != n: n = k; flap.rotation.z = .42; Au.play("tick", randf_range(1.1, 1.4), -9)
	if gone: return
	bv = 0.0; var got: String = RIM[at_top(ba)]; msg = {gull = "THE GULL!", crown = "THE CROWN!"}.get(got, "NUMBER " + got); hot = got; redraw(); if not await W(.7): return
	var back := {}; if bets.has(got): back[got] = bets[got] * (PAYS[got] + 1.0)
	await finish(back, back.has(got) and PAYS[got] >= 20); hot = ""

# ------------------------------------------------------------ high card: one each, and the higher has it
func _wz() -> Array: return [["main", Rect2(P(-.62, .32), Vector2(.56, .34) * PX), "BET"], ["tie", Rect2(P(.06, .32), Vector2(.56, .34) * PX), "THEY MATCH   10 TO 1"]]
func _war_cloth(c: Control) -> void:
	for z in _wz(): zone(c, z[0], z[1], GOLD, Color(0, 0, 0, .16)); T(c, z[2], (z[1] as Rect2).position + Vector2((z[1] as Rect2).size.x * .5, 34), 34, CREAM)
	T(c, "HIGH CARD WINS     ACES ARE HIGH", P(0, -.10), 40, Color(GOLD, .9)); T(c, "HOUSE", P(-.62, -.36), 34, Color(CREAM, .5)); T(c, "YOU", P(-.62, .12), 34, Color(CREAM, .5))
static func high(c: Array) -> int: return 14 if c[0] == 1 else int(c[0])
func _war() -> void:
	clear_cards(); tags = []; msg = ""; if deck.size() < 60: deck = Pack.shoe(6, R)
	var h: Array = deck.pop_back(); card(h, Vector3(-.12, 0, -.36), true, 1.1); if not await W(.6): return
	var y: Array = deck.pop_back(); card(y, Vector3(-.12, 0, .12), true, 1.1); if not await W(.7): return
	var e := signi(high(y) - high(h)); var back := {}; if e == 0 and bets.has("tie"): back.tie = bets.tie * 11.0
	if e > 0 and bets.has("main"): back.main = bets.main * 2.0
	msg = ["THE HOUSE IS HIGHER", "THEY MATCH", "YOURS IS HIGHER"][e + 1]
	if e == 0 and bets.has("main"):
		stage = "play"; msg = "WAR, OR TAKE HALF BACK?"; _buttons(); var q = await chose; if gone: return
		stage = "deal"
		if q == "war" and spend(bets.main):
			pile("raise", bets.main, Vector3(-.12, 0, .52)); _buttons(); msg = "WAR"; tags = [["WAR", Vector3(.62, 0, -.10), 96, UI.CORAL]]
			for i in 3: card(deck.pop_back(), Vector3(.10 + i * .06, 0, -.36), false); if not await W(.16): return
			h = deck.pop_back(); card(h, Vector3(.46, 0, -.36), true, 1.1); if not await W(.6): return
			y = deck.pop_back(); card(y, Vector3(.46, 0, .12), true, 1.1); if not await W(.8): return
			var v: float = bets.main; bets.raise = v; hits.append(["raise", v, Vector3(-.12, 0, .52), false]); if high(y) >= high(h): back.main = v * 2.0; back.raise = v * (2.0 if high(y) == high(h) else 1.0); msg = "YOU WON THE WAR"
			else: msg = "THE HOUSE WON THE WAR"
		else: back.main = bets.main * .5; msg = "HALF BACK"
		_buttons()
	await finish(back, e == 0 and bets.has("tie")); if last.has("hits"): last.hits = last.hits.filter(func(o): return o[0] != "raise")
	tags = []; clear_cards()
