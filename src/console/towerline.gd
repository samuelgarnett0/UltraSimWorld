class_name Towerline
extends Vg
## The 5v5. Three lanes, towers, a jungle and ten heroes. Left thumb walks, right thumb fights: tap an ability and it aims itself, hold and drag to aim it.
## opt: ranked, skill (0 to 1, how good everybody is), auto (nobody plays: the machine does it all, for testing), hero, mates (names), ours (how good his own side are)
const HALF := 50.0
const TOP := [Vector2(-34, 32), Vector2(-38, 20), Vector2(-38, -28), Vector2(-28, -38), Vector2(20, -38), Vector2(32, -34)]
const MID := [Vector2(-32, 32), Vector2(32, -32)]
const BOT := [Vector2(-32, 34), Vector2(-20, 38), Vector2(28, 38), Vector2(38, 28), Vector2(38, -20), Vector2(34, -32)]
const TOWERS := [[0, Vector2(-40.4, -10)], [0, Vector2(-40.4, 13)], [1, Vector2(-12.4, 8.6)], [1, Vector2(-23, 19)], [2, Vector2(10, 40.4)], [2, Vector2(-13, 40.4)], [3, Vector2(-34.5, 29.5)], [3, Vector2(-29.5, 34.5)]]
const HOME := Vector2(-42, 42); const CORE := Vector2(-36.5, 36.5)
const CAMPS := [["wolf", Vector2(-26, 6)], ["frog", Vector2(-24, -10)], ["slime", Vector2(-6, 26)], ["wolf", Vector2(10, 27)]]
const MON := {wolf = {n = "Wolves", m = "b_wolf", c = 3, hp = 330, ad = 26, sc = .42, idle = "Idle", go = "Gallop", hit = "Attack", die = "Death", g = 28, xp = 44}, frog = {n = "Old Frog", m = "b_frog", c = 1, hp = 900, ad = 46, sc = .9, idle = "Frog_Idle", go = "Frog_Jump", hit = "Frog_Attack", die = "Frog_Death", g = 80, xp = 130}, slime = {n = "Spinebacks", m = "b_slime_spiky", c = 2, hp = 500, ad = 32, sc = .42, idle = "Idle", go = "Walk", hit = "Bite_Front", die = "Death", g = 42, xp = 66},
	dragon = {n = "Old Smoulder", m = "b_dragon", c = 1, hp = 4200, ad = 110, sc = 1.25, idle = "Flying_Idle", go = "Fast_Flying", hit = "Headbutt", die = "Death", g = 160, xp = 320}, yeti = {n = "The Frostback", m = "b_yeti", c = 1, hp = 7600, ad = 170, sc = 1.35, idle = "Idle", go = "Walk", hit = "Punch", die = "Death", g = 260, xp = 500}}
const PIT := {dragon = Vector2(17, 20), yeti = Vector2(-17, -20)}
const BUSH := [Vector2(-34.2, -20), Vector2(-20, -34.2), Vector2(-9.5, -5.5), Vector2(-28, 17), Vector2(-14, 31), Vector2(22, 34.2), Vector2(1, 33.8), Vector2(-34.0, 2)]
const BLUE := Color("4aa8ff"); const RED := Color("ff5a5a"); const GOLD := Color("ffd257"); const SIDE := [BLUE, RED, Color("d8c89a")]

class U extends RefCounted: # anything that can be hit
	var kind := "minion"; var team := 0; var p := Vector2.ZERO; var f := Vector2.UP; var r := .5; var hp := 1.0; var mhp := 1.0; var mp := 0.0; var mmp := 0.0; var ad := 10.0; var ap := 0.0; var ar := 0.0; var mr := 0.0; var as_ := .7; var ms := 4.0; var rng := 1.8; var ls := 0.0; var pen := 0.0; var mpen := 0.0; var cdr := 0.0; var crit := 0.0; var thorn := 0.0; var burn := 0.0; var reg := 1.0
	var id := ""; var nm := ""; var lv := 1; var xp := 0.0; var gold := 500.0; var got := 0.0; var items := []; var ab := [0, 0, 0, 0]; var cd := [0.0, 0.0, 0.0, 0.0]; var cdm := [1.0, 1.0, 1.0, 1.0]; var spell := [0.0, 0.0]; var pts := 0; var k := 0; var d := 0; var a := 0; var cs := 0; var streak := 0; var multi := 0; var multi_t := 0.0; var dealt := 0.0; var taken := 0.0; var healed := 0.0; var lane := 1; var bot := true
	var node: Node3D; var ap_: AnimationPlayer; var cur := ""; var lock := 0.0; var act := ""; var clip := {}; var shown := true; var mat_t := 0.0; var hurt := 0.0; var barp := 1.0
	var atk := 0.0; var wind := 0.0; var tgt: U = null; var slow := 0.0; var slow_t := 0.0; var stun := 0.0; var root := 0.0; var air := 0.0; var sh := 0.0; var sh_t := 0.0; var bms := 0.0; var bms_t := 0.0; var bas := 0.0; var bls := 0.0; var bas_t := 0.0; var emp := 0.0; var hid := 0.0; var spin := {}; var spin_t := 0.0; var dash := {}; var buff := 0.0
	var dead := false; var back := 0.0; var recall := -1.0; var way := 0; var home := Vector2.ZERO; var camp := -1; var life := -1.0; var owner: U = null; var eye: U = null; var heat := 0; var last := {}; var think := 0.0; var goal := Vector2.INF; var path := PackedVector2Array(); var pi := 0; var repath := 0.0; var mode := "lane"; var aim_t := 0.0; var gone := 0.0; var moving := false; var spot := 0.0; var bk := 0; var stuck := 0.0
	func alive() -> bool: return not dead
	func hard() -> bool: return stun > 0.0 or air > 0.0

var all: Array[U] = []; var heroes: Array[U] = []; var me: U; var shots := []; var zones_ := []; var fx := []; var nums := []; var solid := PackedByteArray(); var star := AStarGrid2D.new(); var clock := 0.0; var wave := 0; var next_wave := 6.0; var phase := "pick"; var focus := Vector2.ZERO; var kills := [0, 0]; var fallen := [0, 0]; var drakes := [0, 0]; var frost := [0.0, 0.0]; var core: Array[U] = [null, null]; var camps := []; var pitt := {dragon = 150.0, yeti = 330.0}; var pits := {}
var skill := [.5, .5]; var ind := {}; var sel := "knight"; var lane := 0; var stand: Node3D; var shop := false; var shelf := 0; var board := false; var vis_t := 0.0; var rally := [1, 1]; var rally_t := 0.0; var first := true; var won := -1; var res := {}; var zoom := 1.0; var auto := false; var mini: Texture2D; var pref := ""; var lead := Vector2.ZERO; var end_t := 0.0; var quick := true; var hit_marks := 0; var hint_t := 0.0

# ------------------------------------------------------------ choosing a hero
func build() -> void:
	levels = true; auto = o.get("auto", false); eased(); mini = load(Toys.T + "tl_map.png"); quick = G.s.get("vg_auto", true); env.background_color = Color("16243a"); sel = o.get("hero", G.s.get("tl_hero", "knight")); lane = TlData.H[sel].lane; cam.fov = 34.0
	pads = {JOY_BUTTON_A: "atk", JOY_BUTTON_X: "a0", JOY_BUTTON_Y: "a1", JOY_BUTTON_B: "a2", "rt": "a3", JOY_BUTTON_LEFT_SHOULDER: "s0", JOY_BUTTON_RIGHT_SHOULDER: "s1", JOY_BUTTON_DPAD_DOWN: "rec", JOY_BUTTON_DPAD_UP: "shop", JOY_BUTTON_BACK: "tab", "lt": "tow"}
	music("barricade", -13.0)
	if auto or o.has("hero"): _go()
	else: _show()
func _show() -> void:
	modal = true
	if stand: stand.queue_free()
	stand = Node3D.new(); vp.add_child(stand); Toys.disc(stand, 1.5, Vector3(0, -.06, 0), Toys.flat(Color("24344f")), .12); Toys.disc(stand, 1.35, Vector3(0, .01, 0), Toys.flat(Color("4fb4e6"), true), .02); Toys.disc(stand, 1.27, Vector3(0, .02, 0), Toys.flat(Color("1c2a42")), .02)
	var h := _body(sel); stand.add_child(h); h.rotation.y = .25; var a: AnimationPlayer = h.get_meta("ap"); a.play(TlData.H[sel].atk[0]); a.queue("Idle_A"); var sq := size.x / K() < 1250.0; cam.look_at_from_position(Vector3(.10 if sq else -.15, 1.75, 9.6 if sq else 6.6), Vector3(.10 if sq else -.15, .98, 0))
func _body(id: String) -> Node3D:
	var D: Dictionary = TlData.H[id]; var h := Toys.hero(D.m, D.get("sw", {}), Color(D.get("tint", "ffffff"))); for q in D.get("hide", []): var hn := Toys.find(h, q); if hn: (hn as Node3D).visible = false
	h.scale = Vector3.ONE * float(D.get("sc", 1.0)) * 1.16
	if D.wp[0] != "": Toys.arm(h, D.wp[0], "r")
	if D.wp[1] != "": Toys.arm(h, D.wp[1], "l")
	return h
func _go() -> void: ## everybody has chosen: lay the map and put them on it
	modal = false; G.s.tl_hero = sel; phase = "play"; if stand: stand.queue_free(); stand = null
	_lay_map(); var left := TlData.ORDER.duplicate(); left.erase(sel); var nm := tags(9); var mates: Array = o.get("mates", [])
	for team in 2:
		var want := [0, 1, 2, 2, 3]; if team == 0: want.erase(lane)
		if team == 0: me = _hero(sel, 0, lane, o.get("tag", G.s.name)); me.bot = auto
		for L in want:
			var c := left.filter(func(i): return TlData.H[i].lane == L); if c.is_empty(): c = left
			var id: String = c[R.randi() % c.size()]; left.erase(id); var u := _hero(id, team, L, ""); u.nm = mates.pop_front() if team == 0 and not mates.is_empty() else nm.pop_back()
	for team in 2:
		var s := 1.0 if team == 0 else -1.0
		for q in TOWERS: var u := _add("tower", team, q[1] * s); u.lane = q[0]; u.mhp = 2100.0 if q[0] < 3 else 1900.0; u.hp = u.mhp; u.ad = 125.0; u.rng = 8.2; u.r = 1.15; u.as_ = .85; u.ar = 45; u.mr = 45; u.nm = "Tower"; _tower(u, "t_tower_b" if q[0] == 3 else "t_tower_a", 2.0)
		var c := _add("core", team, CORE * s); c.mhp = 2600.0; c.hp = c.mhp; c.r = 2.0; c.ar = 30; c.mr = 30; c.nm = "Core"; core[team] = c; _tower(c, "t_castle", 1.7)
	for s in [1.0, -1.0]: for q in CAMPS: camps.append({k = q[0], p = q[1] * s, t = 18.0, u = []})
	feed_at = Vector2(12, 84); focus = me.p; for k in ["line", "ring", "reach", "wedge"]: _ind(k)
	say("TOWERLINE", GOLD, 3.0, "Break their towers. Break their core."); _fit()
func _lay_map() -> void:
	env.background_color = Color("1d3a34"); env.ambient_light_energy = .85; cam.fov = 38.0
	var g := PlaneMesh.new(); g.size = Vector2.ONE * HALF * 2; var gm := StandardMaterial3D.new(); gm.albedo_texture = mini; gm.roughness = 1.0; gm.specular_mode = BaseMaterial3D.SPECULAR_DISABLED; gm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; var n := MeshInstance3D.new(); n.mesh = g; n.material_override = gm; vp.add_child(n); var far := Toys.box(vp, Vector3(200, .1, 200), Vector3(0, -.12, 0), Toys.flat(Color("2c5a40")))
	far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var im: Image = (load(Toys.T + "tl_solid.png") as Texture2D).get_image(); if im.is_compressed(): im.decompress()
	solid.resize(10000); star.region = Rect2i(0, 0, 100, 100); star.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; star.update()
	for y in 100: for x in 100: if im.get_pixel(x, y).r > .5: solid[y * 100 + x] = 1; star.set_point_solid(Vector2i(x, y))
	var r := RandomNumberGenerator.new(); r.seed = 12; var tr := {}
	for y in range(-3, 103): for x in range(-3, 103):
		if x >= 0 and y >= 0 and x < 100 and y < 100 and solid[y * 100 + x] == 0: continue
		var edge := false
		for q in [[1, 0], [-1, 0], [0, 1], [0, -1]]: var X: int = x + q[0]; var Y: int = y + q[1]; if X >= 0 and Y >= 0 and X < 100 and Y < 100 and solid[Y * 100 + X] == 0: edge = true
		var red := (y - x) < 0; var at := Vector3(x - 49.5 + r.randf_range(-.35, .35), 0, y - 49.5 + r.randf_range(-.35, .35)); var ch := "%d %d " % [x / 27, y / 27]; var b := Basis(Vector3.UP, r.randf() * TAU); var kind := ""; var sc := 1.0
		if edge: kind = ["n_rock_1_a", "n_rock_3_a", "n_bush_1_a", "n_bush_2_a", "n_rock_3_a"][r.randi() % 5]; sc = r.randf_range(1.7, 2.7) if kind.begins_with("n_rock") else r.randf_range(4.0, 6.5)
		elif r.randf() < .17: kind = ["n_tree_4_a", "n_tree_5_a", "n_tree_1_a", "n_tree_3_a"][r.randi() % (4 if red else 3)]; sc = r.randf_range(.9, 1.35)
		if kind != "": var key := ch + kind + (" r" if red and not kind.begins_with("n_rock") else ""); if not tr.has(key): tr[key] = []
		if kind != "": tr[ch + kind + (" r" if red and not kind.begins_with("n_rock") else "")].append(Transform3D(b.scaled(Vector3.ONE * sc), at))
	for key: String in tr: var q := key.split(" "); Toys.many(vp, q[2], tr[key], Color("e8b06a") if q.size() > 3 else Color.WHITE)
	var gr := []; for s in [1.0, -1.0]: for q: Vector2 in BUSH:
		for i in 26: var v: Vector2 = q * s + Vector2.from_angle(r.randf() * TAU) * sqrt(r.randf()) * 2.0; gr.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(3.2, r.randf_range(2.0, 3.0), 3.2)), Vector3(v.x, 0, v.y)))
	Toys.many(vp, "n_grass_1_a", gr, Color("c8ffb0"))
	for s in [1.0, -1.0]:
		var c := Toys.disc(vp, 3.4, Vector3(HOME.x * s, .06, HOME.y * s), Toys.flat(Color(SIDE[0 if s > 0 else 1], .35), true, true)); c.set_meta("x", 1)
		var i := 0; for q in [Vector2(-45, 33), Vector2(-33, 45)]: var h := Toys.make(["t_tent", "t_market"][i], {hexagons_medieval = "hexagons_medieval_red"} if s < 0 else {}); vp.add_child(h); h.position = Vector3(q.x * s, 0, q.y * s); h.scale = Vector3.ONE * 2.2; h.rotation.y = PI * .75 + (PI if s < 0 else 0.0); i += 1
func music(_n: String, _v: float) -> void: tune(_n, _v)

# ------------------------------------------------------------ putting things on the map
func V(p: Vector2, y := 0.0) -> Vector3: return Vector3(p.x, y, p.y)
func _add(kind: String, team: int, p: Vector2) -> U: var u := U.new(); u.kind = kind; u.team = team; u.p = p; u.home = p; u.f = Vector2(1, -1).normalized() * (1.0 if team == 0 else -1.0); all.append(u); return u
func _tower(u: U, m: String, sc: float) -> void:
	u.node = Toys.make(m, {hexagons_medieval = "hexagons_medieval_red"} if u.team == 1 else {}); vp.add_child(u.node); u.node.scale = Vector3.ONE * sc; u.node.position = V(u.p); u.node.rotation.y = PI * .25; Toys.disc(vp, u.r * 1.5, V(u.p, .03), Toys.flat(Color(SIDE[u.team], .35), true, true))
	for dx in range(-1, 2): for dy in range(-1, 2): var c := cell(u.p + Vector2(dx, dy) * .8); star.set_point_solid(c); solid[c.y * 100 + c.x] = 2
func cell(p: Vector2) -> Vector2i: return Vector2i(clampi(int(floor(p.x + HALF)), 0, 99), clampi(int(floor(p.y + HALF)), 0, 99))
func room(p: Vector2) -> bool: var c := cell(p); return solid[c.y * 100 + c.x] == 0
func _hero(id: String, team: int, L: int, nm: String) -> U:
	var D: Dictionary = TlData.H[id]; var u := _add("hero", team, (HOME + Vector2.from_angle(heroes.size() * 1.26) * 1.6) * (1.0 if team == 0 else -1.0)); u.id = id; u.nm = nm; u.lane = L; u.r = .55; u.pts = 1; u.home = u.p; heroes.append(u); u.node = _body(id); vp.add_child(u.node); u.ap_ = u.node.get_meta("ap"); u.clip = {idle = "Idle_A", go = "Running_A", die = "Death_A"}
	var ring := Toys.disc(u.node, .62 / float(D.get("sc", 1.0)), Vector3(0, .03, 0), Toys.flat(Color(GOLD if u == me or (team == 0 and me == null) else SIDE[team], .55), true, true)); ring.name = "ring"; _calc(u); u.hp = u.mhp; u.mp = u.mmp; return u
func _calc(u: U) -> void: ## what he is worth at this level with these things
	var D: Dictionary = TlData.H[u.id]; var n := u.lv - 1.0; var b := {}; for i in u.items: for s in TlData.I[i][2]: b[s] = b.get(s, 0.0) + TlData.I[i][2][s]
	var was := u.mhp; var wm := u.mmp; var dk: float = 1.0 + .06 * drakes[u.team]
	u.mhp = D.hp[0] + D.hp[1] * n + b.get("hp", 0); u.mmp = D.mp[0] + D.mp[1] * n + b.get("mp", 0); u.ad = (D.ad[0] + D.ad[1] * n + b.get("ad", 0)) * dk; u.ap = b.get("ap", 0.0) * dk; u.ar = D.ar[0] + D.ar[1] * n + b.get("ar", 0); u.mr = D.mr[0] + D.mr[1] * n + b.get("mr", 0); u.as_ = D.as_ * (1.0 + b.get("asp", 0.0) + n * .022); u.ms = D.ms * (1.0 + b.get("ms", 0.0)); u.rng = D.rng; u.ls = b.get("ls", 0.0); u.pen = b.get("pen", 0.0); u.mpen = b.get("mpen", 0.0); u.cdr = b.get("cdr", 0.0); u.crit = b.get("crit", 0.0); u.thorn = b.get("thorn", 0.0); u.burn = b.get("burn", 0.0); u.reg = 1.6 + n * .25 + b.get("reg", 0.0)
	u.hp += maxf(0.0, u.mhp - was); u.mp += maxf(0.0, u.mmp - wm)
func _minion(team: int, L: int, what: String, off: float) -> void:
	var P := _way(team, L); var u := _add("minion", team, P[0] - (P[1] - P[0]).normalized() * off); u.lane = L; u.id = what; var k := 1.0 + minf(wave, 30.0) * .035; u.clip = {idle = "Idle_A", go = "Walking_A", hit = "Melee_1H_Attack_Chop", die = "Death_B"}; u.ms = 3.5; u.think = R.randf() * .3
	match what:
		"minion": u.mhp = 430 * k; u.ad = 15 * k; u.rng = 1.5; u.as_ = .8
		"mage": u.mhp = 280 * k; u.ad = 23 * k; u.rng = 5.2; u.as_ = .7; u.clip.hit = "Ranged_Magic_Shoot"
		"warrior": u.mhp = 780 * k; u.ad = 38 * k; u.rng = 1.8; u.as_ = .7; u.ar = 25
		"golem": u.mhp = 1500 * k; u.ad = 80 * k; u.rng = 2.0; u.as_ = .6; u.ar = 45; u.mr = 30; u.r = .8; u.clip.hit = "Melee_Unarmed_Smash"
	if frost[team] > 0.0: u.mhp *= 1.6; u.ad *= 1.5; u.buff = 1.0
	u.hp = u.mhp; u.node = Toys.hero("m_" + what, {}, Color("9fc4ff") if team == 0 else Color("ffa090")); vp.add_child(u.node); u.node.scale = Vector3.ONE * (.62 if what in ["minion", "mage"] else (.8 if what == "warrior" else .52)) * (1.15 if u.buff > 0.0 else 1.0); u.ap_ = u.node.get_meta("ap"); u.ap_.seek(0); var wp: String = {minion = "w_skeleton_blade", mage = "w_skeleton_staff", warrior = "w_skeleton_axe"}.get(what, ""); if wp != "": Toys.arm(u.node, wp)
func _way(team: int, L: int) -> Array:
	var P: Array = [TOP, MID, BOT][L].duplicate(); if team == 1: P.reverse()
	return P
func _monster(k: String, p: Vector2, camp: int, i := 0) -> U:
	var M: Dictionary = MON[k]; var u := _add("mon", 2, p + (Vector2.from_angle(i * 2.1) * 1.3 if M.c > 1 else Vector2.ZERO)); var g := 1.0 + clock / 420.0; u.id = k; u.nm = M.n; u.camp = camp; u.mhp = M.hp * g * (.62 if M.c > 1 and i > 0 else 1.0); u.hp = u.mhp; u.ad = M.ad * g; u.rng = 2.2 if k in ["dragon", "yeti"] else 1.6; u.ms = 4.2; u.as_ = .65; u.ar = 20; u.mr = 20; u.r = .7 if M.c > 1 else 1.0; u.f = Vector2(0, 1)
	u.clip = {idle = M.idle, go = M.go, hit = M.hit, die = M.die}; u.node = Toys.make(M.m); vp.add_child(u.node); u.node.scale = Vector3.ONE * float(M.sc) * (.8 if M.c > 1 and i > 0 else 1.0); u.ap_ = Toys.player(u.node); return u

# ------------------------------------------------------------ hurting and healing
func foe(a: U, b: U) -> bool: return a.team != b.team
func can(u: U, by: U) -> bool: ## could it be hit at all
	if u.dead or u.hid > 0.0 and by.team != u.team: return false
	if u.kind == "core": return _open_core(u.team)
	if u.kind == "tower":
		if u.lane == 3: return [0, 1, 2].any(func(L): return not all.any(func(q): return q.kind == "tower" and q.team == u.team and q.lane == L and not q.dead))
		if TOWERS[_tix(u)][1] != TOWERS[u.lane * 2][1]: return not all.any(func(q): return q.kind == "tower" and q.team == u.team and q.lane == u.lane and not q.dead and q != u)
	return true
func _tix(u: U) -> int:
	var s := 1.0 if u.team == 0 else -1.0
	for i in TOWERS.size(): if (TOWERS[i][1] * s).distance_squared_to(u.p) < .1: return i
	return 0
func _open_core(team: int) -> bool: return not all.any(func(q): return q.kind == "tower" and q.team == team and q.lane == 3 and not q.dead)
func hurt(by: U, u: U, amt: float, type := "p", cc := {}) -> void:
	if u.dead or won >= 0 or not can(u, by) or amt <= 0.0 and cc.is_empty(): return
	var src: U = by.owner if by.owner else by
	var res := u.ar * (1.0 - src.pen) if type == "p" else (u.mr * (1.0 - src.mpen) if type == "m" else 0.0); var dmg := amt * 100.0 / (100.0 + maxf(0.0, res)); if u.kind in ["tower", "core"] and type == "m": dmg *= .5
	if u.kind == "minion" and by.kind == "tower": dmg = u.mhp * (.45 if u.id in ["minion", "warrior"] else .7)
	if u.kind == "mon" and src.kind == "hero" and src.lane == 3: dmg *= 1.55 # whoever took the jungle knows the animals
	if by.kind == "mon" and u.kind == "hero" and u.lane == 3: dmg *= .6
	if u == me and src.team == 1: dmg *= kind([.62, .85, 1.0])
	elif src == me: dmg *= kind([1.30, 1.12, 1.0])
	if u.sh > 0.0: var s := minf(u.sh, dmg); u.sh -= s; dmg -= s
	dmg = minf(dmg, u.hp); u.hp -= dmg; u.hurt = 1.0; src.dealt += dmg if u.kind == "hero" else 0.0; u.taken += dmg if src.kind == "hero" else 0.0
	if src.kind == "hero" and u.kind == "hero": u.last[src] = clock; src.spot = 1.5; u.recall = -1.0; if u.thorn > 0.0 and type == "p" and by == src: hurt(u, src, amt * u.thorn, "m")
	if u.kind == "hero" and u.recall >= 0.0: u.recall = -1.0
	if u.kind == "mon" and u.tgt == null: _anger(u, src)
	if (src == me or u == me) and dmg > .5: num(u.p, str(int(round(dmg))), Color("ffffff") if src == me and type == "p" else (Color("c9a2ff") if src == me else Color("ff7a6a")), 15 + minf(dmg * .04, 12)); if src == me and u.kind == "hero": hit_marks += 1
	if u.kind != "tower" and u.kind != "core" and not cc.is_empty():
		var big: float = .5 if u.id in ["dragon", "yeti"] else 1.0
		if cc.has("slow"): u.slow = maxf(u.slow, cc.slow); u.slow_t = maxf(u.slow_t, float(cc.get("sec", 1.2)) * big)
		if cc.has("stun"): u.stun = maxf(u.stun, cc.stun * big); u.recall = -1.0
		if cc.has("root"): u.root = maxf(u.root, cc.root * big)
		if cc.has("up"): u.air = maxf(u.air, cc.up * big); u.recall = -1.0; u.dash = {}
	if u.hp <= .5: _die(u, src)
func _anger(u: U, by: U) -> void:
	for q in all: if q.kind == "mon" and q.camp == u.camp and q.p.distance_to(u.p) < 8.0: q.tgt = by
func heal(by: U, u: U, amt: float) -> void:
	if u.dead or amt <= 0.0: return
	var v := minf(amt, u.mhp - u.hp); u.hp += v; by.healed += v; if u == me and v > 6.0: num(u.p, "+%d" % int(v), Color("7dff9a"), 15)
func num(p: Vector2, s: String, c: Color, z: float) -> void: if not headless(): nums.append([V(p, 1.6) + Vector3(R.randf_range(-.4, .4), 0, 0), s, c, 0.0, z])
func _die(u: U, by: U) -> void:
	u.dead = true; u.hp = 0.0; u.gone = 0.0; u.tgt = null; play(u, "die", 1.0); u.dash = {}; u.spin_t = 0.0; u.moving = false
	match u.kind:
		"minion":
			var g := {minion = 21.0, mage = 16.0, warrior = 48.0, golem = 60.0}[u.id] as float; if by.kind == "hero": _gold(by, g); by.cs += 1; if by == me: num(u.p, "+%d" % int(g), GOLD, 17); snd("coin", 1.3, -16)
			_share(u, {minion = 38.0, mage = 30.0, warrior = 62.0, golem = 80.0}[u.id])
		"mon":
			var M: Dictionary = MON[u.id]; if by.kind == "hero": _gold(by, M.g * (1.0 if M.c < 2 else .8)); by.cs += 1; _give(by, M.xp); if by == me: num(u.p, "+%d" % int(M.g), GOLD, 17)
			if u.id == "dragon": drakes[by.team] += 1; pitt.dragon = clock + 210.0; for h in heroes: if h.team == by.team: _gold(h, 90); _give(h, 120); _calc(h)
			if u.id == "dragon": _shout(by.team, "%s FALLS" % MON.dragon.n.to_upper(), "%s: +6%% damage" % ("Your team" if by.team == 0 else "Their team"))
			elif u.id == "yeti": frost[by.team] = 100.0; pitt.yeti = clock + 260.0; for h in heroes: if h.team == by.team: _gold(h, 180); _give(h, 200)
			if u.id == "yeti": _shout(by.team, "%s FALLS" % MON.yeti.n.to_upper(), "%s minions are huge for a while" % ("Your" if by.team == 0 else "Their"))
		"tower":
			fallen[1 - u.team] += 1; for h in heroes: if h.team != u.team: _gold(h, 130.0 if h != by else 220.0)
			_shout(1 - u.team, "TOWER DOWN", ""); var c := u.node; if c: _burst(u.p, 3.0, Color("d8c8a8")); c.position.y = -2.6; c.rotation.z = .12; snd("boss", .8, -4)
			for dx in range(-1, 2): for dy in range(-1, 2): var q := cell(u.p + Vector2(dx, dy) * .8); star.set_point_solid(q, false); solid[q.y * 100 + q.x] = 0
		"core": won = 1 - u.team; end_t = 0.0; _burst(u.p, 6.0, SIDE[u.team]); snd("boss", .6); say("VICTORY" if won == 0 else "DEFEAT", BLUE if won == 0 else RED, 9.0)
		"hero":
			u.d += 1; u.back = 6.0 + u.lv * 1.7; kills[1 - u.team] += 1; var g := 280.0 + clampf(u.streak, 0, 6) * 60.0; u.streak = 0; var k := by if by.kind == "hero" else null
			if k == null: var bt := -9.0; for q in u.last: if clock - u.last[q] < 9.0 and u.last[q] > bt: bt = u.last[q]; k = q
			if k:
				k.k += 1; k.streak += 1; _gold(k, g); _give(k, 90.0 + u.lv * 22.0); k.multi = k.multi + 1 if clock - k.multi_t < 10.0 else 1; k.multi_t = clock
				for q in heroes: if q != k and q.team == k.team and (u.last.has(q) and clock - u.last[q] < 9.0 or q.p.distance_to(u.p) < 8.0 and q.alive()): q.a += 1; _gold(q, g * .45); _give(q, 50.0 + u.lv * 12.0)
				var t0: String = "FIRST BLOOD" if first else ("" if k.multi < 2 else ["DOUBLE KILL", "TRIPLE KILL", "QUADRA KILL", "ACE ALONE"][mini(k.multi - 2, 3)]); first = false
				if t0 == "": t0 = "YOU GOT %s" % TlData.H[u.id].n.to_upper() if k == me else ("YOU DIED" if u == me else ""); if t0 == "" and k.streak >= 4 and k.streak % 2 == 0: t0 = "%s CAN'T BE STOPPED" % TlData.H[k.id].n.to_upper()
				if t0 != "": _shout(k.team, t0, "%s  >  %s" % [k.nm, u.nm])
				news("%s (%s)  ×  %s (%s)" % [k.nm, TlData.H[k.id].n, u.nm, TlData.H[u.id].n], SIDE[k.team])
			else: news("%s was seen off by a tower" % u.nm, SIDE[1 - u.team])
			u.last = {}
			if u == me: snd("downed", .9); held.erase("atk")
			if not heroes.any(func(q): return q.team == u.team and q.alive()): _shout(1 - u.team, "ACE", "Nobody left to defend")
func _shout(team: int, s: String, sub: String) -> void: say(s, BLUE if team == 0 else RED, 2.4, sub); snd("big_kill" if team == 0 else "hurt", 1.0, -6)
func _gold(u: U, g: float) -> void: u.gold += g; u.got += g
func _share(u: U, x: float) -> void:
	var l := heroes.filter(func(q): return q.team != u.team and q.alive() and q.p.distance_to(u.p) < 13.0); for q in l: _give(q, x * (1.0 if l.size() == 1 else .68))
func need(lv: int) -> float: return 95.0 + lv * 52.0
func _give(u: U, x: float) -> void:
	if u.lv >= 15: return
	u.xp += x
	while u.lv < 15 and u.xp >= need(u.lv):
		u.xp -= need(u.lv); u.lv += 1; u.pts += 1; _calc(u); if u == me: snd("level_up", 1.0, -4); num(u.p, "LEVEL %d" % u.lv, GOLD, 24); _burst(u.p, 1.6, GOLD)
	if u.bot or quick: _spend(u)
func _spend(u: U) -> void:
	while u.pts > 0:
		var c := -1; if _may(u, 3): c = 3
		else:
			for i in [0, 1, 2]: if _may(u, i) and (c < 0 or u.ab[i] < u.ab[c]) and (u.ab[i] == 0 or c < 0): c = i
		if c < 0: return
		learn(u, c)
func _may(u: U, i: int) -> bool: return u.pts > 0 and (u.ab[i] < 4 and u.lv >= u.ab[i] * 2 + 1 if i < 3 else u.ab[3] < 3 and u.lv >= [5, 9, 13][u.ab[3]])
func learn(u: U, i: int) -> void: if _may(u, i): u.ab[i] += 1; u.pts -= 1; if u == me: snd("confirm", 1.1, -8)
func buy(u: U, i: String) -> bool:
	if u.items.size() >= 6 or u.items.has(i) or u.gold < TlData.I[i][1]: return false
	u.gold -= TlData.I[i][1]; u.items.append(i); _calc(u); if u == me: snd("coin", 1.0, -4)
	return true
func at_home(u: U) -> bool: return u.dead or u.p.distance_to(HOME * (1.0 if u.team == 0 else -1.0)) < 7.0

# ------------------------------------------------------------ abilities
func A(u: U, i: int) -> Dictionary: return TlData.H[u.id].ab[i]
func amount(u: U, a: Dictionary, i: int, key := "d") -> float: return float(a[key][0]) + float(a[key][1]) * (u.ab[i] - 1) + u.ad * float(a.get("ad", 0.0)) + u.ap * float(a.get("ap", 0.0)) if a.has(key) else 0.0
func ready_(u: U, i: int) -> bool: return u.ab[i] > 0 and u.cd[i] <= 0.0 and u.mp >= A(u, i).mp and not u.hard() and u.dash.is_empty() and not u.dead
func cast(u: U, i: int, to: Vector2) -> bool: ## to: where on the map it is pointed
	if not ready_(u, i): return false
	var a := A(u, i); var v := to - u.p; if v.length() < .05: v = u.f * .1
	var dir := v.normalized(); var L := minf(v.length(), float(a.get("r", 0.0))); var pt := u.p + dir * L; var ty := "m" if TlData.H[u.id].mag else "p"; var dmg := amount(u, a, i); var c := {}; for q in ["slow", "stun", "root", "up", "sec"]: if a.has(q): c[q] = a[q]
	var col := Color(a.get("col", "ffffff")); u.mp -= a.mp; var cd: float = (a.cd[0] - a.cd[1] * (u.ab[i] - 1)) * (1.0 - u.cdr); u.cd[i] = cd; u.cdm[i] = cd; u.recall = -1.0; u.hid = 0.0 if a.k != "vanish" else u.hid; if a.k not in ["buff", "ally", "vanish", "spin"]: u.f = dir
	play(u, a.c, 1.5, .45 if a.k != "spin" else 0.0); u.lock = .28 if a.k in ["line", "volley", "cone", "area", "hook"] else 0.0; if near_cam(u.p): snd({line = "shoot", volley = "shoot", hook = "dash", dash = "dash", leap = "dash", nova = "impact", cone = "hit", buff = "gem", ally = "gem", zone = "boss", vanish = "dash", summon = "confirm"}.get(a.k, "impact"), 1.0, -9)
	match a.k:
		"line": _shoot(u, dir, a.sp, a.r, a.w, dmg, ty, c, col, a.get("pierce", false), a.get("hero", false))
		"hook": _shoot(u, dir, a.sp, a.r, a.w, dmg, ty, c, col, false, false, true)
		"volley": for n in int(a.n_): _shoot(u, dir.rotated(deg_to_rad((n - (a.n_ - 1) * .5) * (7.0 if a.n_ < 10 else 5.5))), a.sp, a.r, a.w, dmg, ty, c, col, a.get("pierce", false), false, false, true)
		"area": zones_.append({p = pt, r = a.w, t = 0.0, at = a.get("delay", .4), sec = 0.0, by = u, d = dmg, ty = ty, cc = c, col = col, n = _tele(pt, a.w, col, u.team), done = 0})
		"zone": zones_.append({p = pt, r = a.w, t = 0.0, at = a.get("delay", .2), sec = a.sec, tick = float(a.sec) / a.tick, by = u, d = dmg, heal = amount(u, a, i, "heal") if a.has("heal") else 0.0, ty = ty, cc = c, col = col, n = _tele(pt, a.w, col, u.team), done = 0})
		"nova": _burst(u.p, a.w, col if a.has("col") else SIDE[u.team]); _blast(u, u.p, a.w, dmg, ty, c)
		"cone":
			_sweep(u, dir, a.r, float(a.w), col if a.has("col") else SIDE[u.team]); var h := 0.0
			for q in all: if foe(u, q) and can(q, u) and q.p.distance_to(u.p) < float(a.r) + q.r and (absf(dir.angle_to(q.p - u.p)) < a.w or q.p.distance_to(u.p) < 1.0): var b4 := q.hp; hurt(u, q, dmg, ty, c); h += b4 - q.hp
			if a.has("drain"): heal(u, u, h * a.drain)
		"dash": u.dash = {v = dir * 17.0, t = L / 17.0, w = a.w, d = dmg, ty = ty, cc = c, hit = {}, stop = a.has("stun")}; if a.has("emp"): u.emp = float(a.emp[0]) + float(a.emp[1]) * (u.ab[i] - 1)
		"leap": u.dash = {v = dir * L / .62, t = .62, w = 0.0, d = 0.0, ty = ty, cc = {}, hit = {}, leap = [a.w, dmg, c], n = _tele(pt, a.w, SIDE[u.team], u.team)}
		"buff", "ally":
			var q := u
			if a.k == "ally": for h in heroes: if h.team == u.team and h.alive() and h.p.distance_to(u.p) < float(a.r) + 1.0 and h.hp / h.mhp < q.hp / q.mhp - (.12 if q == u else 0.0): q = h
			if a.has("sh"): q.sh = float(a.sh[0]) + float(a.sh[1]) * (u.ab[i] - 1) + u.mhp * float(a.get("shp", 0.0)) + u.ap * float(a.get("ap", 0.0)); q.sh_t = a.sec
			if a.has("ms"): q.bms = a.ms; q.bms_t = a.sec
			if a.has("asp"): q.bas = a.asp; q.bls = a.get("ls", 0.0); q.bas_t = a.sec
			if a.has("heal"): heal(u, q, amount(u, a, i, "heal"))
			_burst(q.p, 1.3, Color("9fe8ff"))
		"spin": u.spin = {w = a.w, d = dmg, ty = ty, n = 0.0}; u.spin_t = a.sec; u.bms = a.ms; u.bms_t = a.sec
		"vanish": u.hid = a.sec; u.bms = a.ms; u.bms_t = a.sec; u.emp = float(a.emp[0]) + float(a.emp[1]) * (u.ab[i] - 1); _burst(u.p, 1.6, Color("6a5a8a"))
		"summon":
			for n in int(a.n_):
				var s := _add("pet", u.team, u.p + dir * 1.8 + (Vector2.from_angle(n * 2.1) * .9 if a.n_ > 1 else Vector2.ZERO)); s.owner = u; s.life = a.sec; s.ad = dmg; s.ap = 0.0; s.mhp = 220.0 + u.lv * 45.0; s.hp = s.mhp; s.f = dir; s.ar = 20; s.mr = 20
				if a.what == "turret": s.id = "turret"; s.rng = 6.5; s.as_ = 1.3; s.ms = 0.0; s.node = Toys.make("w_crossbow_2handed"); var nd := Node3D.new(); vp.add_child(nd); nd.add_child(s.node); s.node.position.y = .8; Toys.box(nd, Vector3(.16, .8, .16), Vector3(0, .4, 0), Toys.flat(Color("6a5a4a"))); Toys.disc(nd, .45, Vector3(0, .05, 0), Toys.flat(Color("8a8f9a")), .1); s.node = nd; nd.scale = Vector3.ONE * 1.4
				else: s.id = "bones"; s.rng = 1.5; s.as_ = .9; s.ms = 4.6; s.node = Toys.hero("m_minion", {}, Color("c8b8ff")); vp.add_child(s.node); s.node.scale = Vector3.ONE * .6; s.ap_ = s.node.get_meta("ap"); s.clip = {idle = "Idle_A", go = "Running_A", hit = "Melee_1H_Attack_Chop", die = "Death_B"}; Toys.arm(s.node, "w_skeleton_blade")
	return true
func spell(u: U, i: int, dir: Vector2) -> void: ## the two everybody has: Blink and Second Wind
	if u.spell[i] > 0.0 or u.dead or u.hard(): return
	if i == 0:
		u.spell[0] = 110.0; _burst(u.p, 1.2, Color("8fd8ff")); var to := u.p
		for k in range(1, 12): var q := u.p + dir.normalized() * k * .45; if room(q): to = q
		u.p = to; u.f = dir.normalized(); _burst(u.p, 1.2, Color("8fd8ff")); snd("dash", 1.3, -8); u.path = PackedVector2Array(); u.recall = -1.0
	else: u.spell[1] = 95.0; heal(u, u, 90.0 + u.lv * 22.0); u.bms = .3; u.bms_t = 2.0; _burst(u.p, 1.5, Color("7dff9a")); snd("revive", 1.0, -8); for h in heroes: if h != u and h.team == u.team and h.alive() and h.p.distance_to(u.p) < 7.0: heal(u, h, 60.0 + u.lv * 14.0)
func _shoot(u: U, dir: Vector2, sp: float, r: float, wd: float, dmg: float, ty: String, cc: Dictionary, col: Color, pierce := false, hero := false, hook := false, small := false) -> void:
	var n := Toys.ball(vp, .14 + wd * (.16 if small else .32), V(u.p, .95), Toys.flat(col, true), 8); n.scale = Vector3(1, 1, 2.4 if sp > 15 else 1.3); n.rotation.y = atan2(dir.x, dir.y); shots.append({p = u.p, dir = dir, sp = sp, left = r, w = wd, d = dmg, ty = ty, cc = cc, by = u, n = n, pierce = pierce, hero = hero, hook = hook, hit = {}})
func _bolt(u: U, t: U, dmg: float, ty: String, col: Color, sp := 18.0, z := .16) -> void: var n := Toys.ball(vp, z, V(u.p, 1.0 if u.kind != "tower" else 3.6), Toys.flat(col, true), 8); shots.append({p = u.p, to = t, sp = sp, d = dmg, ty = ty, by = u, n = n, y = 1.0 if u.kind != "tower" else 3.6, z = u.p.distance_to(t.p)})
func _blast(u: U, p: Vector2, r: float, d: float, ty: String, cc: Dictionary) -> void: for q in all: if foe(u, q) and not q.dead and q.p.distance_to(p) < r + q.r: hurt(u, q, d, ty, cc)
func _tele(p: Vector2, r: float, col: Color, team: int) -> MeshInstance3D: return Toys.disc(vp, r, V(p, .05), Toys.flat(Color(col if team == 0 else RED, .30), true, true))
func _burst(p: Vector2, r: float, col: Color) -> void:
	if headless() or not near_cam(p): return
	var n := Toys.disc(vp, 1.0, V(p, .08), _own(Color(col, .6)), .03); fx.append({n = n, t = 0.0, s = .42, k = "ring", r = r})
	for i in 7: var b := Toys.box(vp, Vector3.ONE * r * .07, V(p, .3), Toys.flat(col, true)); b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; fx.append({n = b, t = 0.0, s = .5, k = "bit", v = Vector3(cos(i * .9), 1.4, sin(i * .9)) * r * R.randf_range(.9, 1.7)})
func _own(c: Color) -> StandardMaterial3D: return Toys.flat(c, true, true).duplicate()
func _sweep(u: U, dir: Vector2, r: float, half: float, col: Color) -> void:
	if headless() or not near_cam(u.p): return
	var n := MeshInstance3D.new(); n.mesh = _wedge(r, half); n.material_override = _own(Color(col, .55)); vp.add_child(n); n.position = V(u.p, .5); n.rotation.y = atan2(dir.x, dir.y); fx.append({n = n, t = 0.0, s = .26, k = "fade"})
func _wedge(r: float, half: float) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); for i in 14: var a := lerpf(-half, half, i / 14.0); var b := lerpf(-half, half, (i + 1) / 14.0); st.add_vertex(Vector3(sin(a), 0, cos(a)) * r * .22); st.add_vertex(Vector3(sin(a), 0, cos(a)) * r); st.add_vertex(Vector3(sin(b), 0, cos(b)) * r); st.add_vertex(Vector3(sin(a), 0, cos(a)) * r * .22); st.add_vertex(Vector3(sin(b), 0, cos(b)) * r); st.add_vertex(Vector3(sin(b), 0, cos(b)) * r * .22)
	return st.commit()
func near_cam(p: Vector2) -> bool: return p.distance_squared_to(focus) < 210.0
func play(u: U, c: String, sp := 1.0, hold := 0.0) -> void:
	if u.ap_ == null: return
	var nm: String = u.clip.get(c, c); if hold <= 0.0 and u.cur == nm and c != "hit": return
	if not u.ap_.has_animation(nm): return
	u.cur = nm; u.act = c; if hold > 0.0: u.aim_t = hold
	u.ap_.play(nm, .12, sp); if hold > 0.0: u.ap_.seek(0.0)

# ------------------------------------------------------------ every frame
func tick(d: float) -> void:
	if phase == "pick": if stand: stand.rotation.y = sin(t * .5) * .25
	if phase != "play": return
	if won >= 0: end_t += d; if end_t > 3.4: _results(); return
	clock += d; for i in 2: frost[i] = maxf(0.0, frost[i] - d)
	next_wave -= d
	if next_wave <= 0.0:
		next_wave = 24.0; wave += 1
		for team in 2: for L in 3:
			var ws := ["minion", "minion", "mage"] + (["warrior"] if wave % 3 == 0 else (["mage"] if wave > 6 else [])); if not all.any(func(q): return q.kind == "tower" and q.team != team and q.lane == L and not q.dead): ws.append("golem")
			for i in ws.size(): _minion(team, L, ws[i], i * 1.5 - 3.0)
	for i in camps.size():
		var c: Dictionary = camps[i]
		if c.u.is_empty():
			if clock >= c.t: for n in int(MON[c.k].c): c.u.append(_monster(c.k, c.p, i, n))
		elif c.u.all(func(q): return q.dead): c.u = []; c.t = clock + 75.0
	for k in pitt: if not pits.has(k) or pits[k].dead: if clock >= pitt[k]: pitt[k] = 1e9; pits[k] = _monster(k, PIT[k], 100 + (0 if k == "dragon" else 1)); news("%s is awake" % MON[k].n, GOLD)
	for u in all: _unit(u, d)
	_shots(d); _areas(d); _seen(d); _bin(); _fx(d); if not headless(): _camera(d)
func _unit(u: U, d: float) -> void:
	if u.kind in ["tower", "core"]:
		if u.kind == "tower" and not u.dead: _guard(u, d)
		return
	if u.dead:
		u.gone += d
		if u.kind == "hero":
			u.back -= d
			if u.node: u.node.visible = u.gone < 2.2 and near_cam(u.p)
			if u.back <= 0.0:
				u.dead = false; u.p = u.home; u.hp = u.mhp; u.mp = u.mmp; u.stun = 0.0; u.root = 0.0; u.air = 0.0; u.slow_t = 0.0; u.mode = "lane"; u.path = PackedVector2Array(); play(u, "idle"); if u == me: shop = false; modal = false; focus = u.p
			elif u.bot: _shop(u)
		return
	for i in 4: u.cd[i] = maxf(0.0, u.cd[i] - d)
	for i in 2: u.spell[i] = maxf(0.0, u.spell[i] - d)
	u.atk = maxf(0.0, u.atk - d); u.stun = maxf(0.0, u.stun - d); u.root = maxf(0.0, u.root - d); u.air = maxf(0.0, u.air - d); u.slow_t -= d; u.sh_t -= d; u.bms_t -= d; u.bas_t -= d; u.aim_t -= d; u.lock -= d; u.hurt = maxf(0.0, u.hurt - d * 5.0); u.hid = maxf(0.0, u.hid - d); u.spot -= d
	if u.slow_t <= 0.0: u.slow = 0.0
	if u.sh_t <= 0.0: u.sh = 0.0
	if u.bms_t <= 0.0: u.bms = 0.0
	if u.bas_t <= 0.0: u.bas = 0.0; u.bls = 0.0
	u.moving = false
	if u.life > 0.0: u.life -= d; if u.life <= 0.0: u.dead = true; u.gone = 9.0; return
	if u.spin_t > 0.0: u.spin_t -= d; u.spin.n -= d; if u.spin.n <= 0.0: u.spin.n = .5; _blast(u, u.p, u.spin.w, u.spin.d, u.spin.ty, {}); _burst(u.p, u.spin.w * .8, Color("ff8a6a"))
	if u.wind > 0.0: u.wind -= d; if u.wind <= 0.0 and u.tgt and not u.tgt.dead: _land(u, u.tgt)
	if not u.dash.is_empty(): _dashing(u, d)
	elif not u.hard():
		match u.kind:
			"hero": _heroic(u, d)
			"minion": _march(u, d)
			"mon": _beast(u, d)
			"pet": _pet(u, d)
	_show_unit(u, d)
func _heroic(u: U, d: float) -> void:
	_gold(u, 2.6 * d); u.hp = minf(u.mhp, u.hp + u.reg * d); u.mp = minf(u.mmp, u.mp + (2.2 + u.lv * .3) * d); var hm := HOME * (1.0 if u.team == 0 else -1.0)
	if u.p.distance_to(hm) < 6.0: u.hp = minf(u.mhp, u.hp + u.mhp * .16 * d); u.mp = minf(u.mmp, u.mp + u.mmp * .16 * d); if u.bot: _shop(u)
	if u.p.distance_to(-hm) < 7.0: hurt(core[1 - u.team], u, 500.0 * d, "t") # don't stand in their fountain
	if u.burn > 0.0: for q in all: if foe(u, q) and q.kind in ["hero", "minion", "mon"] and not q.dead and q.p.distance_to(u.p) < 3.0: q.hp = maxf(1.0, q.hp - (u.burn + u.lv * 2.0) * d)
	if u.recall >= 0.0:
		u.recall += d; if u.recall > 5.0: u.recall = -1.0; u.p = u.home; u.path = PackedVector2Array(); if u == me: snd("revive"); focus = u.p
		if u.bot or stick.length() < .2: return
		u.recall = -1.0
	if u.bot: _brain(u, d)
	else: _mine(u, d)
func _speed(u: U) -> float: return u.ms * (1.0 - u.slow) * (1.0 + u.bms)
func step(u: U, dir: Vector2, d: float, look_ := true) -> bool:
	if u.root > 0.0 or u.lock > 0.0: return false
	var v := dir.limit_length(1.0) * _speed(u) * d; var was := u.p; if room(u.p + v) or not room(u.p): u.p += v
	elif room(u.p + Vector2(v.x, 0)) and absf(v.x) > .0001: u.p.x += v.x
	elif room(u.p + Vector2(0, v.y)) and absf(v.y) > .0001: u.p.y += v.y
	else: # round the corner
		for a in [.9, -.9, 1.4, -1.4]: var q := v.rotated(a); if room(u.p + q): u.p += q; break
	u.p = u.p.clamp(Vector2.ONE * -46.4, Vector2.ONE * 46.4); u.moving = u.p.distance_squared_to(was) > .0000001; if look_ and dir.length_squared() > .0001: u.f = u.f.slerp(dir.normalized(), minf(1.0, d * 14.0)) if u.f.dot(dir) > -.98 * dir.length() else dir.normalized()
	return u.moving
func walk(u: U, to: Vector2, d: float) -> void: ## find a way there
	u.repath -= d
	if u.goal.distance_squared_to(to) > 2.5 or u.repath <= 0.0 or u.path.is_empty():
		u.goal = to; u.repath = R.randf_range(1.0, 1.6); var a := cell(u.p); var b := cell(to)
		if star.is_point_solid(b): b = _open_near(b)
		if star.is_point_solid(a): a = _open_near(a)
		if _clear(u.p, to): u.path = PackedVector2Array([to])
		else:
			u.path = PackedVector2Array(); for q in star.get_id_path(a, b): u.path.append(Vector2(q) + Vector2(.5 - HALF, .5 - HALF))
			if u.path.size() > 1: u.path.remove_at(0)
		u.pi = 0
	while u.pi < u.path.size() - 1 and (u.p.distance_squared_to(u.path[u.pi]) < .8 or u.pi + 2 < u.path.size() and _clear(u.p, u.path[u.pi + 2])): u.pi += 1
	if u.pi < u.path.size(): var v := u.path[u.pi] - u.p; if v.length() > .25: step(u, v.normalized(), d)
func _open_near(c: Vector2i) -> Vector2i:
	for r in range(1, 8): for x in range(-r, r + 1): for y in range(-r, r + 1): var q := c + Vector2i(x, y); if q.x >= 0 and q.y >= 0 and q.x < 100 and q.y < 100 and not star.is_point_solid(q): return q
	return c
func _clear(a: Vector2, b: Vector2) -> bool:
	var n := int(a.distance_to(b) / .6); if n > 24: return false
	for i in range(1, n + 1): if not room(a.lerp(b, i / float(n))): return false
	return true
## A swing or a shot at somebody. True while there is something to do about it
func strike(u: U, q: U, d: float) -> bool:
	if q == null or q.dead or not can(q, u): return false
	var gap := q.p.distance_to(u.p) - q.r; if gap > u.rng: return false
	u.f = (q.p - u.p).normalized() if q.p != u.p else u.f; if u.atk > 0.0 or u.wind > 0.0: return true
	var sp := u.as_ * (1.0 + u.bas); u.atk = 1.0 / sp; u.wind = minf(.30, .34 / sp); u.tgt = q; u.hid = 0.0
	if u.kind == "hero": var l: Array = TlData.H[u.id].atk; play(u, l[u.bk % l.size()], clampf(sp * 1.7, 1.2, 3.0), u.wind + .18); u.bk += 1
	else: play(u, "hit", 1.3, u.wind + .3)
	return true
func _land(u: U, q: U) -> void:
	var dmg := u.ad + u.emp; var ty := "p"; if u.kind == "hero" and TlData.H[u.id].mag: dmg = u.ad + u.ap * .28 + u.emp
	if u.emp > 0.0: u.emp = 0.0; _burst(q.p, 1.0, Color("fff0a0"))
	if u.kind in ["tower"]: return
	if u.crit > 0.0 and R.randf() < u.crit: dmg *= 2.0; if u == me: num(q.p, "!", GOLD, 26)
	if u.rng > 3.0:
		_bolt(u, q, dmg, ty, Color(TlData.H[u.id].ab[0].get("col", "ffe08a")) if u.kind == "hero" else SIDE[u.team], 20.0 if u.kind == "hero" else 11.0, .15 if u.kind == "hero" else .12); if u == me: snd("shoot", 1.5, -20)
	else: var b4 := q.hp; hurt(u, q, dmg, ty); if u.ls + u.bls > 0.0: heal(u, u, (b4 - q.hp) * (u.ls + u.bls)); if u == me or q == me: snd("hit", R.randf_range(.9, 1.15), -13)
func _dashing(u: U, d: float) -> void:
	var D := u.dash; D.t -= d; var q: Vector2 = u.p + D.v * d; if room(q) or D.has("leap"): u.p = q.clamp(Vector2.ONE * -46.0, Vector2.ONE * 46.0)
	elif not D.has("leap"): D.t = 0.0
	if D.w > 0.0:
		for e in all: if foe(u, e) and not e.dead and not D.hit.has(e) and e.kind not in ["tower", "core"] and e.p.distance_to(u.p) < D.w + e.r: D.hit[e] = 1; hurt(u, e, D.d, D.ty, D.cc); if D.stop and e.kind == "hero": D.t = 0.0
	if D.t > 0.0: return
	u.dash = {}
	if D.has("leap"): if is_instance_valid(D.n): D.n.queue_free()
	if D.has("leap"): _burst(u.p, D.leap[0], GOLD); _blast(u, u.p, D.leap[0], D.leap[1], D.ty, D.leap[2]); snd("impact", .7, -4)
	if not room(u.p): var c := _open_near(cell(u.p)); u.p = Vector2(c) + Vector2(.5 - HALF, .5 - HALF)

# ------------------------------------------------------------ what everything else thinks
func foes(p: Vector2, r: float, team: int, kinds: Array) -> Array: return all.filter(func(q): return q.team != team and not q.dead and q.kind in kinds and q.hid <= 0.0 and q.p.distance_squared_to(p) < (r + q.r) * (r + q.r))
func close(l: Array, p: Vector2) -> U:
	var b: U = null; var bd := 1e9; for q: U in l: var x := q.p.distance_squared_to(p); if x < bd: bd = x; b = q
	return b
func _guard(u: U, d: float) -> void:
	u.atk = maxf(0.0, u.atk - d); u.hurt = maxf(0.0, u.hurt - d * 5.0)
	if u.tgt and (u.tgt.dead or u.tgt.p.distance_to(u.p) > u.rng + .6 or u.tgt.hid > 0.0): u.tgt = null; u.heat = 0
	u.think -= d
	if u.think <= 0.0:
		u.think = .25; var l := foes(u.p, u.rng, u.team, ["minion", "hero", "pet"])
		if not l.is_empty():
			for h: U in l: if h.kind == "hero" and h.spot > 0.0 and heroes.any(func(q): return q.team == u.team and q.last.has(h) and clock - q.last[h] < 1.2 and q.p.distance_to(u.p) < u.rng + 2.0): if u.tgt != h: u.tgt = h; u.heat = 0
			if u.tgt == null: var m := l.filter(func(q): return q.kind != "hero"); u.tgt = close(m if not m.is_empty() else l, u.p); u.heat = 0
	if u.tgt and u.atk <= 0.0: u.atk = 1.0 / u.as_; var k := 1.0 + u.heat * .35; if u.tgt.kind == "hero": u.heat = mini(u.heat + 1, 5)
	if u.tgt and u.atk >= 1.0 / u.as_ - .0001: _bolt(u, u.tgt, u.ad * (1.0 + u.heat * .30) * (1.0 + clock / 900.0), "p", Color("8fd0ff") if u.team == 0 else Color("ff9a7a"), 15.0, .3); if u.tgt == me: snd("shoot", .6, -8)
func _march(u: U, d: float) -> void:
	u.think -= d
	if u.think <= 0.0:
		u.think = R.randf_range(.25, .4); if u.tgt == null or u.tgt.dead or u.tgt.p.distance_to(u.p) > 8.0 or not can(u.tgt, u) or u.tgt.kind in ["hero", "tower"]:
			var l := foes(u.p, 6.6, u.team, ["minion", "tower", "core", "hero", "pet"]).filter(func(q): return can(q, u)); var m := l.filter(func(q): return q.kind in ["minion", "pet"]); u.tgt = close(m if not m.is_empty() else l, u.p)
	if u.tgt and not u.tgt.dead:
		if strike(u, u.tgt, d): return
		step(u, (u.tgt.p - u.p).normalized(), d)
	else:
		var P := _way(u.team, u.lane); if u.way < P.size() - 1 and u.p.distance_to(P[u.way]) < 2.4: u.way += 1
		step(u, ((P[u.way] as Vector2) - u.p).normalized(), d)
	if (Engine.get_process_frames() + u.get_instance_id()) % 3 == 0:
		for q in all: if q != u and q.kind == "minion" and q.team == u.team and not q.dead: var v := u.p - q.p; var x := v.length_squared(); if x < .72 and x > .0001: var n := u.p + v.normalized() * d * 3.2; if room(n): u.p = n
func _beast(u: U, d: float) -> void:
	if u.tgt == null or u.tgt.dead or u.tgt.hid > 0.0 or u.p.distance_to(u.home) > 8.5:
		if u.tgt: u.tgt = null
		if u.p.distance_to(u.home) > .5: step(u, (u.home - u.p).normalized(), d); u.hp = minf(u.mhp, u.hp + u.mhp * .12 * d)
		else: u.hp = minf(u.mhp, u.hp + u.mhp * .04 * d)
		return
	if not strike(u, u.tgt, d): step(u, (u.tgt.p - u.p).normalized(), d)
func _pet(u: U, d: float) -> void:
	u.think -= d; if u.think <= 0.0: u.think = .3; var l := foes(u.p, u.rng + (0.0 if u.id == "turret" else 6.0), u.team, ["hero", "minion", "mon", "tower"]).filter(func(q): return can(q, u) and (q.kind != "mon" or q.tgt != null)); var h := l.filter(func(q): return q.kind == "hero"); u.tgt = close(h if not h.is_empty() else l, u.p)
	if u.tgt and strike(u, u.tgt, d): return
	if u.ms > 0.0: var to := u.tgt.p if u.tgt else u.owner.p + Vector2(1.2, .8); if to.distance_to(u.p) > 1.4: step(u, (to - u.p).normalized(), d)
# ---- a player who isn't you
func _shop(u: U) -> void:
	for i in TlData.H[u.id].build: if not u.items.has(i): buy(u, i); return
func _danger(u: U, p: Vector2) -> bool: ## under a tower with nobody in front to take the shots
	for q in all: if q.kind == "tower" and q.team != u.team and not q.dead and q.p.distance_to(p) < q.rng + 1.0: return q.tgt == u or not all.any(func(m): return m.kind in ["minion", "pet"] and m.team == u.team and not m.dead and m.p.distance_to(q.p) < q.rng)
	return false
func _power(l: Array) -> float:
	var s := 0.0; for q: U in l: s += (.35 + q.hp / q.mhp) * (1.0 + q.lv * .09 + q.items.size() * .10) * (1.25 if q.ab[3] > 0 and q.cd[3] <= 0.0 else 1.0)
	return s
var called := 0.0
func _brain(u: U, d: float) -> void:
	var sk: float = skill[u.team] if u != me else float(o.get("dull", skill[0])); u.think -= d; var hm := HOME * (1.0 if u.team == 0 else -1.0); var hk := u.hp / u.mhp
	if u.think <= 0.0:
		u.think = lerpf(.42, .14, sk) * R.randf_range(.8, 1.2); var en := foes(u.p, 11.0, u.team, ["hero"]); var fr := heroes.filter(func(q): return q.team == u.team and q.alive() and q.p.distance_to(u.p) < 11.0); var mine := _power(fr); var theirs := _power(en); var stand_: bool = TlData.H[u.id].role in ["TANK", "FIGHTER"]
		if u.mode == "flee" and hk > .82 and u.p.distance_to(hm) < 8.0: u.mode = "lane"
		elif u.mode != "flee" and hk < (.22 if stand_ else .28) + .06 * sk and not (en.size() == 1 and (en[0] as U).hp < u.ad * 1.5): u.mode = "flee"; u.recall = -1.0
		if u.mode == "flee":
			if hk < .2 and u.spell[1] <= 0.0 and not en.is_empty() and R.randf() < sk: spell(u, 1, Vector2.UP)
			if hk < .15 and u.spell[0] <= 0.0 and not en.is_empty() and R.randf() < sk * .6: spell(u, 0, hm - u.p)
			for i in 3: if ready_(u, i) and A(u, i).k in ["buff", "ally"] and not en.is_empty(): cast(u, i, u.p)
			if not en.is_empty(): for i in 3: if ready_(u, i) and (A(u, i).has("slow") or A(u, i).has("root")) and A(u, i).k in ["line", "nova", "area"]: _aim(u, i, close(en, u.p)); break
			if en.is_empty() and u.recall < 0.0 and u.p.distance_to(hm) > 24.0 and foes(u.p, 8.0, u.team, ["minion", "tower"]).is_empty(): u.recall = 0.0; return
		u.tgt = u.tgt if u.wind > 0.0 else null
		if u.mode != "flee" and not en.is_empty():
			var q: U = null; var bs := 1e9; for e: U in en: var s := e.hp * (1.0 + e.ar * .01) + e.p.distance_to(u.p) * 60.0; if s < bs: bs = s; q = e
			var risk := _danger(u, q.p) and not (q.hp < u.ad * 2.2 and hk > .5)
			if mine > theirs * lerpf(.75, .95, sk) * (1.0 - edge[u.team]) and not risk or q.p.distance_to(u.p) < u.rng and not _danger(u, u.p) and hk > .4:
				u.tgt = q if u.wind <= 0.0 else u.tgt; u.mode = "fight"; u.eye = q; if R.randf() < lerpf(.35, .95, sk): _combo(u, q)
			elif mine < theirs * .6 * (1.0 - edge[u.team]): u.mode = "back"
			else: u.mode = "lane"
		elif u.mode in ["fight", "back", "help"]: u.mode = "lane"
		if u.mode == "lane" and u.team == 0 and u != me and edge[0] > 0.0 and hk > .45 and not me.dead and u.p.distance_to(me.p) < (44.0 if u.lane == 3 else 30.0) and u.p.distance_to(me.p) > 6.0 and not foes(me.p, 10.0, 0, ["hero"]).is_empty(): # you're in a fight: they come
			u.mode = "help"; if clock > called: called = clock + 25.0; news("%s is coming to help" % TlData.H[u.id].n, BLUE)
		if u.mode == "lane" and u.mp > u.mmp * .55 and R.randf() < .25: var ms := foes(u.p, 8.0, u.team, ["minion", "mon"]).filter(func(q): return q.kind == "minion" or q.tgt != null); if ms.size() >= 3 or not ms.is_empty() and ms[0].kind == "mon":
			for i in 3: if ready_(u, i) and A(u, i).k in ["line", "cone", "nova", "area", "volley", "summon"] and (ms[0] as U).p.distance_to(u.p) < float(A(u, i).get("r", A(u, i).get("w", 3.0))): cast(u, i, ms[0].p); break
	if u.recall >= 0.0: return
	match u.mode:
		"flee": walk(u, hm, d); return
		"back": walk(u, _hold(u, 9.0), d); return
		"help": walk(u, me.p, d); return
		"fight":
			var q: U = u.eye; if q and not q.dead and q.hid <= 0.0:
				var gap := q.p.distance_to(u.p) - q.r
				if strike(u, q, d):
					if u.rng > 4.0 and u.wind <= 0.0 and gap < u.rng * .62: step(u, (u.p - q.p).normalized(), d, false) # keep your distance between shots
					return
				if not _danger(u, u.p): walk(u, q.p, d); return
			u.mode = "lane"
	if u.lane == 3 and _jungle(u, d): return
	# laning: stand behind the front, take the last hit, push when it's clear
	var L: int = rally[u.team] if clock > (420.0 if edge[u.team] <= 0.0 else 270.0) or u.lane == 3 else u.lane; var ms := foes(u.p, u.rng + 3.5, u.team, ["minion", "pet"]); var low: U = null; for q: U in ms: if low == null or q.hp < low.hp: low = q
	if low and (low.hp < u.ad * 1.9 or ms.size() < 2 or R.randf() < .5 or clock > 300.0): if strike(u, low, d): return
	var bl := foes(u.p, u.rng + 2.0, u.team, ["tower", "core"]).filter(func(q): return can(q, u))
	if not bl.is_empty() and not _danger(u, bl[0].p): if not strike(u, bl[0], d): walk(u, bl[0].p + (u.p - bl[0].p).normalized() * (u.rng + bl[0].r - .4), d)
	if not bl.is_empty() and not _danger(u, bl[0].p): return
	var to := _hold(u, 1.5 if u.rng < 3.0 else 4.0, L); if to.distance_to(u.p) > 1.4: walk(u, to, d)
func _hold(u: U, gap: float, L := -1) -> Vector2: ## where to stand in a lane: a little behind whoever is furthest forward
	if L < 0: L = u.lane if u.lane < 3 else 1
	var P := _way(u.team, L); var len := 0.0; var bst := 9.0; var hm := HOME * (1.0 if u.team == 0 else -1.0)
	for q in all: if q.kind == "minion" and q.team == u.team and q.lane == L and not q.dead: bst = maxf(bst, _along(P, q.p))
	if bst < 10.0: for q in all: if q.kind == "tower" and q.team == u.team and q.lane == L and not q.dead: bst = maxf(bst, _along(P, q.p) + 2.0)
	for q in all: if q.kind == "tower" and q.team != u.team and q.lane == L and not q.dead: var x := _along(P, q.p) - q.rng - 1.2; if bst - gap > x and _danger(u, _at(P, bst)): bst = x + gap
	var o_ := Vector2.from_angle(float(heroes.find(u)) * 1.9) * 1.3; var v := _at(P, maxf(2.0, bst - gap)) + o_; return v if room(v) else v - o_
func _along(P: Array, p: Vector2) -> float:
	var s := 0.0; var b := 0.0; var bd := 1e9
	for i in P.size() - 1:
		var a: Vector2 = P[i]; var v: Vector2 = P[i + 1] - a; var L := v.length(); var k := clampf((p - a).dot(v) / (L * L), 0, 1); var x := p.distance_to(a + v * k); if x < bd: bd = x; b = s + L * k
		s += L
	return b
func _at(P: Array, s: float) -> Vector2:
	for i in P.size() - 1:
		var L: float = P[i].distance_to(P[i + 1]); if s <= L: return (P[i] as Vector2).lerp(P[i + 1], s / L)
		s -= L
	return P[-1]
func _jungle(u: U, d: float) -> bool:
	var big := ""; for k in pits: if not pits[k].dead and clock > 200.0 and (pits[k].tgt != null and pits[k].tgt.team == u.team or heroes.filter(func(q): return q.team == u.team and q.alive() and q.p.distance_to(PIT[k]) < 16.0).size() >= (2 if k == "dragon" else 3)): big = k
	if big != "" and u.hp > u.mhp * .5: if not strike(u, pits[big], d): walk(u, PIT[big], d)
	if big != "" and u.hp > u.mhp * .5: return true
	var bst: U = null; var bd := 62.0
	for c in camps: for q: U in c.u: if not q.dead: var x := q.p.distance_to(u.p) + (18.0 if (q.home.y - q.home.x > 0.0) != (u.team == 0) else 0.0); if x < bd: bd = x; bst = q
	if bst == null: return false
	if not strike(u, bst, d): walk(u, bst.p, d)
	return true
func _combo(u: U, q: U) -> void: ## which ability for this moment
	for i in [3, 0, 1, 2]:
		if not ready_(u, i): continue
		var a := A(u, i); var g := q.p.distance_to(u.p) - q.r
		match a.k:
			"buff", "spin", "vanish", "ally": if g < u.rng + 2.5 and (i != 3 or q.hp > u.ad * 2.0): cast(u, i, q.p); return
			"nova": if g < float(a.w) - .4: cast(u, i, q.p); return
			"summon": if g < 7.0: cast(u, i, q.p); return
			_: if g < minf(float(a.r), 12.0) - .3 and (i != 3 or q.hp < q.mhp * .75 or foes(q.p, 5.0, u.team, ["hero"]).size() > 1): _aim(u, i, q); return
func _aim(u: U, i: int, q: U) -> void: ## lead the target, and be as wrong as this player usually is
	var a := A(u, i); var g := q.p.distance_to(u.p); var tm: float = g / float(a.sp) if a.has("sp") else float(a.get("delay", .1)); var to: Vector2 = q.p + (q.f * _speed(q) * tm if q.moving else Vector2.ZERO) * skill[u.team] if not u.bot == false else q.p + (q.f * _speed(q) * tm if q.moving else Vector2.ZERO); var e: float = (1.0 - skill[u.team]) * .22 * g if u.bot else 0.0; cast(u, i, to + Vector2(R.randf_range(-e, e), R.randf_range(-e, e)))
func _rally(d: float) -> void: ## late on, everybody pushes together
	rally_t -= d; if rally_t > 0.0: return
	rally_t = 38.0
	for team in 2:
		var bst := 1; var bs := -1.0
		for L in 3:
			var P := _way(team, L); var s := R.randf() * 14.0 + 40.0 * all.filter(func(q): return q.kind == "tower" and q.team != team and q.lane == L and q.dead).size(); for q in all: if q.kind == "minion" and q.team == team and q.lane == L and not q.dead: s = maxf(s, s * .2 + _along(P, q.p))
			if s > bs: bs = s; bst = L
		rally[team] = bst

# ------------------------------------------------------------ you
var buf := []; var idle_ := 0.0 # an ability pressed a moment too soon goes off as soon as it can
func _mine(u: U, d: float) -> void:
	var mv := Vector2(stick.x, stick.y); idle_ = 0.0 if mv.length() > .12 else idle_ + d
	if not buf.is_empty():
		if clock > buf[2]: buf = []
		elif ready_(u, buf[0]): var bf := buf; buf = []; _throw(bf[0], bf[1])
	if held.has("atk") or held.has("tow"):
		var q := _pick(held.has("tow"))
		if q:
			if strike(u, q, d):
				if mv.length() < .3 or u.wind > 0.0: return
			elif mv.length() < .2 and q.p.distance_to(u.p) < u.rng + 5.0: walk(u, q.p, d); return
	elif idle_ > .10 and u.recall < 0.0: var q := _handy(u); if q and strike(u, q, d): return # stood still: he looks after himself
	if mv.length() > .12 and u.wind <= 0.0: step(u, mv, d)
func _handy(u: U) -> U: ## something in reach that's worth hitting, without starting anything silly
	if u.wind > 0.0 and u.tgt and not u.tgt.dead: return u.tgt
	var bad := _danger(u, u.p); var h := foes(u.p, u.rng, 0, ["hero"]); if not h.is_empty() and not bad: h.sort_custom(func(a, b): return a.hp < b.hp); return h[0]
	var l := foes(u.p, u.rng, 0, ["minion", "pet", "mon"]).filter(func(q): return can(q, u) and (q.kind != "mon" or q.tgt == u)); if not l.is_empty(): l.sort_custom(func(a, b): return a.hp < b.hp); return l[0]
	return close(foes(u.p, u.rng, 0, ["tower", "core"]).filter(func(q): return can(q, u)), u.p) if not bad else null
func _pick(tow := false) -> U: ## who to hit: heroes first, then the weakest thing in reach
	var u := me; if u.tgt and not u.tgt.dead and u.wind > 0.0: return u.tgt
	if tow: return close(foes(u.p, u.rng + 5.0, 0, ["tower", "core"]).filter(func(q): return can(q, u)), u.p)
	var h := foes(u.p, u.rng + 1.0, 0, ["hero"]); if not h.is_empty(): h.sort_custom(func(a, b): return a.hp < b.hp); return h[0]
	var l := foes(u.p, u.rng, 0, ["minion", "mon", "tower", "core", "pet"]).filter(func(q): return can(q, u)); if not l.is_empty(): l.sort_custom(func(a, b): return a.hp < b.hp); return l[0]
	return close(foes(u.p, u.rng + 5.0, 0, ["hero", "minion", "mon", "tower", "core"]).filter(func(q): return can(q, u)), u.p)
func _smart(i: int) -> Vector2: ## a tap: where it would be best to put it
	var a := A(me, i); var r: float = a.get("r", a.get("w", 4.0)); if a.k == "dash" and stick.length() > .3: return me.p + stick.normalized() * r
	var l := foes(me.p, minf(r, 13.0) + 1.5, 0, ["hero"]); if l.is_empty(): l = foes(me.p, minf(r, 12.0), 0, ["minion", "mon"])
	if a.has("heal") and a.k == "zone": var f := heroes.filter(func(q): return q.team == 0 and q.alive() and q.p.distance_to(me.p) < r); f.sort_custom(func(x, y): return x.hp / x.mhp < y.hp / y.mhp); return f[0].p
	var q := close(l, me.p); if q == null: return me.p + me.f * r
	var tm: float = q.p.distance_to(me.p) / float(a.sp) if a.has("sp") else float(a.get("delay", .1)); return q.p + (q.f * _speed(q) * tm * .8 if q.moving else Vector2.ZERO)
func down(id: String) -> void:
	if phase != "play" or me == null: return
	match id:
		"shop": shop = not shop; modal = shop; snd("ui")
		"tab": board = true
		"rec": if not me.dead and me.recall < 0.0: me.recall = 0.0; snd("gem", .8, -8)
	if id.length() == 2 and id[0] == "l" and id[1].is_valid_int(): learn(me, int(id[1]))
var edge := [0.0, 0.0] # how much readier each side is to take a fight than it ought to be
func eased() -> void:
	var sk: float = o.get("skill", .3); skill = [mates_at(o.get("ours", clampf(sk + .05, 0, 1))), foes_at(sk)]; edge = [0.0, 0.0] if o.get("auto", false) else [[.24, -.22], [.14, -.08], [.05, 0.0]][lvl()]
func about(id: String) -> Dictionary:
	if me == null: return {}
	match id:
		"s0": return {n = "Blink", t = "Jump a short way in an instant, over walls too.", l = [["Ready again after", "110 secs"]]}
		"s1": return {n = "Second Wind", t = "Heal yourself and any friends close by, and run faster for two seconds.", l = [["Heals you", str(int(90 + me.lv * 22))], ["Heals friends", str(int(60 + me.lv * 14))], ["Ready again after", "95 secs"]]}
		"rec": return {n = "Go home", t = "Stand still for five seconds to go back to base, heal up and shop.", f = "Being hit stops it"}
	if id.length() != 2 or id[0] != "a" or not id[1].is_valid_int(): return {}
	var i := int(id[1]); var a := A(me, i); var n: int = me.ab[i]; var l := []; var top := 4 if i < 3 else 3; var was: int = n; me.ab[i] = maxi(n, 1) # not learnt yet: what it would do at first
	if a.has("d"): l.append(["Damage" + (" each" if a.k in ["volley", "spin", "zone"] else (" of its hits" if a.k == "summon" else "")), "%d %s" % [int(amount(me, a, i)), "magic" if TlData.H[me.id].mag else "physical"]])
	if a.has("heal"): l.append(["Heals", str(int(amount(me, a, i, "heal")))])
	if a.has("sh"): l.append(["Shield", str(int(float(a.sh[0]) + float(a.sh[1]) * (me.ab[i] - 1) + me.mhp * float(a.get("shp", 0.0)) + me.ap * float(a.get("ap", 0.0))))])
	if a.has("emp"): l.append(["Next hit", "+%d" % int(float(a.emp[0]) + float(a.emp[1]) * (me.ab[i] - 1))])
	for q in [["stun", "Stuns for"], ["root", "Holds for"], ["up", "In the air for"]]: if a.has(q[0]): l.append([q[1], "%.1f secs" % a[q[0]]])
	if a.has("slow"): l.append(["Slows by", "%d%%" % int(a.slow * 100)])
	if a.has("ms"): l.append(["You run", "%d%% faster" % int(a.ms * 100)])
	if a.has("asp"): l.append(["You attack", "%d%% faster" % int(a.asp * 100)])
	l.append(["Mana", str(int(a.mp))]); l.append(["Ready again after", "%.1f secs" % ((a.cd[0] - a.cd[1] * (me.ab[i] - 1)) * (1.0 - me.cdr))]); me.ab[i] = was
	return {n = a.n, t = a.t, l = l, s = "LEVEL %d OF %d" % [n, top] if n > 0 else "NOT LEARNT YET", f = "Drag to aim. Let go here and nothing's used"}
func up(id: String, dr: Vector2, s_: float) -> void:
	if phase != "play" or me == null: return
	if id == "tab": board = false
	elif id.length() == 2 and id[0] == "a" and id[1].is_valid_int():
		var i := int(id[1]); if s_ > READ and dr.length() <= .22: return # only reading about it
		if not ready_(me, i):
			if me.ab[i] > 0 and me.mp < A(me, i).mp: num(me.p, "NO MANA", Color("7ab8ff"), 16)
			elif me.ab[i] > 0 and not me.dead and me.cd[i] < .8: buf = [i, dr, clock + 1.2]
			return
		_throw(i, dr)
	elif id == "s0": spell(me, 0, dr if dr.length() > .22 else (stick if stick.length() > .2 else me.f))
	elif id == "s1": spell(me, 1, Vector2.UP)
func _throw(i: int, dr: Vector2) -> void:
	if dr.length() > .22 and dr.length() < 5.0: cast(me, i, me.p + dr.normalized() * float(A(me, i).get("r", 4.0)) * (dr.length() if A(me, i).k in ["area", "zone", "leap"] else 1.0))
	else: cast(me, i, _smart(i))
func lay() -> void:
	if phase != "play" or me == null: return
	var H: Dictionary = TlData.H[me.id]; b("atk", Vector2(92, 96), 64, "", {ranger = "g_bow", rogue_hooded = "g_xbow", engineer = "g_xbow"}.get(me.id, "g_sword" if H.rng < 3.0 else "g_staff"), Color("ffe08a")); b("tow", Vector2(214, 44), 27, "", "home", Color("c9d6e8"))
	for i in 4: var q: Vector2 = [Vector2(226, 122), Vector2(192, 220), Vector2(96, 262), Vector2(318, 214)][i]; b("a%d" % i, q, 43 if i < 3 else 47, "", H.ab[i].ic, Color("8fd8ff") if i < 3 else Color("ffb84a"), true); b("l%d" % i, q + Vector2(38, 44), 19, "", "", GOLD)
	b("s0", Vector2(330, 52), 30, "", "bolt", Color("9fe8ff"), true); b("s1", Vector2(404, 52), 30, "", "heal", Color("8dffb0")); b("rec", Vector2(478, 48), 26, "", "home", Color("b9c6da")); b("tab", Vector2(98, size.y / K() - 38), 24, "", "stats", Color("b9c6da"))

# ------------------------------------------------------------ things in the air and on the ground
func _shots(d: float) -> void:
	for s in shots.duplicate():
		if s.has("to"):
			var q: U = s.to; var v: Vector2 = q.p - s.p; var g := v.length(); if g < s.sp * d + .2 or q.dead: shots.erase(s); s.n.queue_free()
			if g < s.sp * d + .2 and not q.dead: var b4 := q.hp; hurt(s.by, q, s.d, s.ty); if s.by.kind == "hero" and s.by.ls + s.by.bls > 0.0: heal(s.by, s.by, (b4 - q.hp) * (s.by.ls + s.by.bls))
			if g < s.sp * d + .2 or q.dead: continue
			s.p += v / g * s.sp * d; var k := clampf(g / maxf(s.z, .1), 0, 1); s.n.position = V(s.p, lerpf(.9, s.y, k)); continue
		var st: float = s.sp * d; s.p += s.dir * st; s.left -= st; s.n.position = V(s.p, .95); var off: bool = s.left <= 0.0
		for q in all:
			if q.team == s.by.team or q.dead or s.hit.has(q) or q.kind in ["tower", "core"] or s.hero and q.kind != "hero" or q.p.distance_squared_to(s.p) > pow(s.w + q.r, 2): continue
			s.hit[q] = 1; hurt(s.by, q, s.d, s.ty, s.cc); if near_cam(s.p): _burst(s.p, .7, (s.n.material_override as StandardMaterial3D).albedo_color); snd("hit", 1.2, -14)
			if s.hook and not q.dead and q.id not in ["dragon", "yeti"]: var v: Vector2 = s.by.p - q.p; q.dash = {v = v.normalized() * 19.0, t = maxf(.05, (v.length() - 1.6) / 19.0), w = 0.0, d = 0.0, ty = "p", cc = {}, hit = {}, stop = false}
			if not s.pierce: off = true; break
		if off: shots.erase(s); s.n.queue_free()
func _areas(d: float) -> void:
	for z in zones_.duplicate():
		z.t += d; if z.t < z.at: z.n.scale = Vector3.ONE * lerpf(.55, 1.0, z.t / z.at); continue
		if z.sec <= 0.0: _burst(z.p, z.r, z.col); _blast(z.by, z.p, z.r, z.d, z.ty, z.cc); if near_cam(z.p): snd("impact", .9, -7)
		if z.sec <= 0.0: zones_.erase(z); z.n.queue_free(); continue
		if z.t >= z.at + z.done * z.tick:
			z.done += 1; if z.d > 0.0: _blast(z.by, z.p, z.r, z.d, z.ty, z.cc)
			if z.heal > 0.0: for h in heroes: if h.team == z.by.team and h.alive() and h.p.distance_to(z.p) < z.r + .5: heal(z.by, h, z.heal)
			if not headless() and near_cam(z.p): for i in 4: var v: Vector2 = z.p + Vector2.from_angle(R.randf() * TAU) * sqrt(R.randf()) * z.r; var c := Toys.ball(vp, .3, V(v, 5.0 if z.d > 0.0 else .2), Toys.flat(z.col, true), 6); fx.append({n = c, t = 0.0, s = .4, k = "fall" if z.d > 0.0 else "rise", r = .3})
		if z.t > z.at + z.sec: zones_.erase(z); z.n.queue_free()
func _seen(d: float) -> void: ## an enemy nobody on your side can see isn't drawn
	vis_t -= d; if vis_t > 0.0: return
	vis_t = .2; _rally(.2); if headless(): return
	var eyes := all.filter(func(q): return q.team == 0 and not q.dead)
	for u in all:
		if u.team == 0: continue
		if u.kind in ["tower", "core"]: u.shown = true; continue
		var inb := BUSH.any(func(b_): return u.p.distance_to(b_) < 2.0 or u.p.distance_to(-b_) < 2.0); var far := 2.6 if inb and u.spot <= 0.0 else 12.0; u.shown = u.hid <= 0.0 and eyes.any(func(q): return q.p.distance_squared_to(u.p) < far * far)
func _bin() -> void:
	for i in range(all.size() - 1, -1, -1):
		var u := all[i]; if not u.dead or u.kind in ["hero", "tower", "core"] or u.gone < 1.4: continue
		if u.node: u.node.queue_free()
		all.remove_at(i)
func _show_unit(u: U, d: float) -> void:
	if u.node == null: return
	var on_ := near_cam(u.p) and u.shown and not headless(); if u.node.visible != on_: u.node.visible = on_; if u.ap_: u.ap_.active = on_
	if not on_: return
	var y := 0.0; if u.air > 0.0: y = sin(clampf(u.air, 0, 1) * PI) * 1.1
	if u.dash.has("leap"): y = sin(clampf(u.dash.t / .62, 0, 1) * PI) * 2.6
	if u.id == "dragon": y += 1.0
	u.node.position = V(u.p, y); u.node.rotation.y = lerp_angle(u.node.rotation.y, atan2(u.f.x, u.f.y), minf(1.0, d * 16.0)) if u.spin_t <= 0.0 else u.node.rotation.y
	if u.ap_ and u.aim_t <= 0.0:
		if u.spin_t > 0.0: play(u, "Melee_2H_Attack_Spinning", 1.4)
		elif u.recall >= 0.0: play(u, "Ranged_Magic_Spellcasting" if u.id != "brute" else "idle")
		else: play(u, "go" if u.moving else "idle", clampf(_speed(u) / (4.6 if u.kind == "hero" else 3.0), .6, 1.6) if u.moving else 1.0)
func _fx(d: float) -> void:
	for q in nums: q[3] += d
	nums = nums.filter(func(q): return q[3] < .85)
	for f in fx.duplicate():
		f.t += d; var k: float = f.t / f.s
		if k >= 1.0: f.n.queue_free(); fx.erase(f); continue
		match f.k:
			"ring": var z: float = f.r * (1.0 - pow(1.0 - k, 3.0)); f.n.scale = Vector3(z, 1, z); f.n.material_override.albedo_color.a = .6 * (1.0 - k)
			"bit": f.v.y -= 9.0 * d; f.n.position += f.v * d; f.n.scale = Vector3.ONE * (1.0 - k)
			"fade": f.n.material_override.albedo_color.a = .55 * (1.0 - k); f.n.scale = Vector3.ONE * lerpf(.8, 1.05, k)
			"fall": f.n.position.y = lerpf(5.0, .1, k * k)
			"rise": f.n.position.y += d * 3.0; f.n.scale = Vector3.ONE * (1.0 - k)
func _camera(d: float) -> void:
	var to := me.p + stick * 1.4; if me.dead: to = heroes.filter(func(q): return q.team == 0 and q.alive())[0].p if heroes.any(func(q): return q.team == 0 and q.alive()) else me.home
	lead = Vector2.ZERO; for i in 4: if held.has("a%d" % i): lead = pull("a%d" % i) * 3.4
	focus = focus.lerp(to + lead, 1.0 - exp(-d * 7.0)); var c := V(focus, 0); cam.look_at_from_position(c + Vector3(0, 15.6, 10.2), c + Vector3(0, .6, -.4)); _indicate()
func _ind(k: String) -> void: var n := MeshInstance3D.new(); n.material_override = Toys.flat(Color(.55, .85, 1.0, .32 if k != "reach" else .10), true, true); vp.add_child(n); n.visible = false; ind[k] = n
func _indicate() -> void: ## where it will go, drawn on the floor while the thumb is down
	for k in ind: ind[k].visible = false
	if me.dead: return
	for i in 4:
		if not held.has("a%d" % i) or me.ab[i] < 1: continue
		var a := A(me, i); var dr := pull("a%d" % i); var r: float = a.get("r", 0.0); var to := me.p + dr.normalized() * r * dr.length() if dr.length() > .22 else _smart(i); var v := to - me.p
		if a.k in ["area", "zone", "leap", "summon"]: _put("ring", _round(1.0), me.p + v.limit_length(r), Vector3(a.get("w", 1.0), 1, a.get("w", 1.0)))
		elif a.k in ["nova", "spin"]: _put("ring", _round(1.0), me.p, Vector3(a.w, 1, a.w))
		elif a.k in ["cone", "volley"]: _put("wedge", _wedge(minf(r, 12.0), a.w if a.k == "cone" else deg_to_rad(a.n_ * 3.2)), me.p, Vector3.ONE); ind.wedge.rotation.y = atan2(v.x, v.y)
		elif a.k in ["line", "hook", "dash"]: var L := minf(r, 14.0); var q := PlaneMesh.new(); q.size = Vector2(maxf(.8, float(a.w) * 2.0), L); _put("line", q, me.p + v.normalized() * L * .5, Vector3.ONE); ind.line.rotation.y = atan2(v.x, v.y)
		if r > 0.0 and r < 20.0: _put("reach", _round(1.0), me.p, Vector3(r, 1, r))
var _disc: CylinderMesh
func _round(_r: float) -> Mesh:
	if _disc == null: _disc = CylinderMesh.new(); _disc.top_radius = 1.0; _disc.bottom_radius = 1.0; _disc.height = .01; _disc.radial_segments = 40
	return _disc
func _put(k: String, m: Mesh, p: Vector2, sc: Vector3) -> void: var n: MeshInstance3D = ind[k]; n.mesh = m; n.position = V(p, .09 if k != "reach" else .06); n.scale = sc; n.visible = true

# ------------------------------------------------------------ on the glass
func paint(c: Control) -> void:
	match phase:
		"pick": _paint_pick(c)
		"play": _paint_play(c)
		"end": _paint_end(c)
func _paint_pick(c: Control) -> void:
	var k := K(); var m := UI.margin() * .6; var D: Dictionary = TlData.H[sel]; tx(c, Vector2(m + 12 * k, 48 * k), "TOWERLINE", 38, GOLD); tx(c, Vector2(m + 12 * k, 74 * k), "Ranked. This one counts." if o.get("ranked", false) else "Choose your hero", 18, Color("b9c6da"), 0, UI.F_BOLD)
	var thin := size.x / k < 1250.0; var PW := (312.0 if thin else 400.0) * k; var W := (106.0 if thin else 138.0) * k; var h := minf(62.0 * k, (size.y - 178 * k) / 6.0 - 8 * k)
	for i in TlData.ORDER.size(): var id: String = TlData.ORDER[i]; ib(c, Rect2(m + 12 * k + (i % 3) * (W + 8 * k), 92 * k + (i / 3) * (h + 8 * k), W, h), TlData.H[id].n.to_upper(), func(): sel = id; lane = TlData.H[id].lane; _show(), Color("2f6fb0") if id == sel else Color("1d2a40"), TlData.H[id].role, id == sel, 19)
	var x := size.x - m - PW; tx(c, Vector2(x, 60 * k), D.n.to_upper(), 40); tx(c, Vector2(x, 84 * k), D.sub, 17, Color("b9c6da"), 0, UI.F_BOLD)
	for i in 4: var a: Dictionary = D.ab[i]; var y := (108 + i * 92) * k; c.draw_rect(Rect2(x, y, PW - 8 * k, 84 * k), Color(.05, .08, .14, .78)); c.draw_circle(Vector2(x + 38 * k, y + 42 * k), 27 * k, Color("ffb84a") if i == 3 else Color("2f6fb0")); pic(c, a.ic, Vector2(x + 38 * k, y + 42 * k), 17 * k); tx(c, Vector2(x + 76 * k, y + 25 * k), a.n, 20); para(c, Vector2(x + 76 * k, y + 46 * k), a.t, 14.5 if not thin else 13.0, PW - 94 * k)
	var by := size.y - 74 * k; ib(c, Rect2(x, by, PW * .45, 58 * k), TlData.LANES[lane], func(): lane = (lane + 1) % 4, Color("24344f"), "Tap to change lane", false, 21); ib(c, Rect2(x + PW * .48, by, PW * .5, 58 * k), "LOCK IN", _go, Color("d98a1e"), "", false, 28); ib(c, Rect2(m + 12 * k, by, 130 * k, 58 * k), "BACK", func(): finish({quit = true, early = true}), Color("24344f"), "", false, 22)
func back() -> void:
	if phase == "pick": finish({quit = true, early = true})
	elif shop: shop = false; modal = false
func quit_() -> void: finish({quit = true, early = phase == "pick", win = false, k = me.k if me else 0, d = me.d if me else 0, a = me.a if me else 0})
func pauses() -> Array: return [["LEVEL UP FOR ME: %s" % ("ON" if quick else "OFF"), func(): quick = not quick; G.s.vg_auto = quick; if quick and me: _spend(me)]] if phase == "play" else []
func _bars(c: Control) -> void:
	var k := K()
	for u in all:
		if u.dead or not u.shown or not near_cam(u.p) or u.kind == "mon" and u.hp >= u.mhp and u.tgt == null: continue
		var tall: float = {tower = 5.2, core = 7.0, hero = 2.15}.get(u.kind, 1.35 if u.kind != "mon" else (4.2 if u.id in ["dragon", "yeti"] else 1.9)); if u.id == "brute": tall = 2.3
		var p := at(V(u.p, tall)); var v := u.hp / u.mhp; u.barp = maxf(v, move_toward(u.barp, v, .012)); var col: Color = Color("5fe07a") if u == me else SIDE[u.team]
		if u.kind == "hero":
			var W := 78.0 * k; var r := Rect2(p.x - W * .5 + 9 * k, p.y, W, 9 * k); bar(c, r, u.barp, Color("fff1c0")); c.draw_rect(Rect2(r.position, Vector2(W * v, 9 * k)), col); if u.sh > 0.0: c.draw_rect(Rect2(r.position, Vector2(W * minf(1.0, u.sh / u.mhp), 4 * k)), Color.WHITE)
			var n := int(u.mhp / 250.0); for i in range(1, n + 1): var x := r.position.x + W * i * 250.0 / u.mhp; if x < r.end.x: c.draw_line(Vector2(x, r.position.y), Vector2(x, r.position.y + 5 * k), Color(0, 0, 0, .55), 1.0)
			c.draw_rect(Rect2(r.position.x, r.end.y + 1, W * u.mp / u.mmp, 3 * k), Color("4a9aff")); c.draw_circle(Vector2(r.position.x - 8 * k, p.y + 6 * k), 11 * k, Color(.03, .05, .09), true, -1, true); tx(c, Vector2(r.position.x - 8 * k, p.y + 11 * k), str(u.lv), 14, GOLD if u == me else Color.WHITE, 1, null, 0); tx(c, Vector2(p.x + 9 * k, p.y - 5 * k), u.nm, 13, Color(col.lightened(.45), 1), 1, UI.F_BOLD, 4)
			var s := "STUNNED" if u.stun > 0.0 else ("IN THE AIR" if u.air > 0.0 else ("ROOTED" if u.root > 0.0 else ("SLOWED" if u.slow > 0.0 else ""))); if s != "": tx(c, Vector2(p.x + 9 * k, p.y - 21 * k), s, 12, Color("ffd9a0"), 1, UI.F_BOLD, 4)
			if u.recall >= 0.0: bar(c, Rect2(p.x - 26 * k, p.y + 20 * k, 70 * k, 5 * k), u.recall / 5.0, Color("8fd8ff"))
		else: var W := {tower = 96.0, core = 120.0, mon = 62.0}.get(u.kind, 34.0) as float * k; bar(c, Rect2(p.x - W * .5, p.y, W, (8.0 if W > 50 * k else 4.5) * k), u.barp, Color("fff1c0") if u.barp > v else col); c.draw_rect(Rect2(p.x - W * .5, p.y, W * v, (8.0 if W > 50 * k else 4.5) * k), col if can(u, me) or u.team == 0 else Color("8a8f9a"))
	for q in nums: if seen(q[0]): var a: float = 1.0 - smoothstep(.5, .85, q[3]); tx(c, at(q[0]) - Vector2(0, 46 * k * (1.0 - pow(1.0 - q[3], 2.0))), q[1], q[4] * (1.0 + maxf(0.0, .12 - q[3]) * 4.0), Color(q[2], a), 1)
func _paint_play(c: Control) -> void:
	var k := K(); _bars(c); var u := me; var m := UI.margin() * .6
	for i in 4:
		var q := bt("a%d" % i); if q.is_empty(): break
		q.off = false; q.dim = u.ab[i] < 1; q.cd = clampf(u.cd[i] / u.cdm[i], 0, 1) if u.ab[i] > 0 else 1.0; q["left"] = str(ceili(u.cd[i])) if u.cd[i] > 0.0 else ""; q.col = (Color("8fd8ff") if i < 3 else Color("ffb84a")) if u.mp >= A(u, i).mp or u.ab[i] < 1 else Color("5f7fd8"); var l := bt("l%d" % i); var ok := _may(u, i); l.off = not ok; l["hide"] = not ok; if ok: tx(c, l.p + Vector2(0, 9 * k), "+", 30, GOLD, 1)
		for n in u.ab[i]: c.draw_circle(q.p + Vector2((n - (u.ab[i] - 1) * .5) * 9 * k, q.r + 7 * k), 3 * k, GOLD)
	for i in 2: var q := bt("s%d" % i); q.cd = u.spell[i] / [110.0, 95.0][i]; q["left"] = str(ceili(u.spell[i])) if u.spell[i] > 0.0 else ""
	# the map, top left as they all have it
	var S := 188.0 * k; var o0 := Vector2(m + 8 * k, 10 * k); c.draw_rect(Rect2(o0, Vector2.ONE * S).grow(3), Color(0, 0, 0, .8)); c.draw_texture_rect(mini, Rect2(o0, Vector2.ONE * S), false, Color(.72, .76, .8)); var mp_ := func(p: Vector2) -> Vector2: return o0 + (p / HALF * .5 + Vector2(.5, .5)) * S
	for q in all:
		if q.dead or not q.shown: continue
		var p: Vector2 = mp_.call(q.p)
		match q.kind:
			"tower": c.draw_rect(Rect2(p - Vector2.ONE * 4 * k, Vector2.ONE * 8 * k), Color.BLACK); c.draw_rect(Rect2(p - Vector2.ONE * 3 * k, Vector2.ONE * 6 * k), SIDE[q.team])
			"core": c.draw_circle(p, 7 * k, Color.BLACK); c.draw_circle(p, 5.5 * k, SIDE[q.team])
			"minion": c.draw_circle(p, 1.7 * k, SIDE[q.team])
			"mon": c.draw_circle(p, (4.5 if q.camp >= 100 else 2.2) * k, GOLD if q.camp >= 100 else Color("e8d8a0"))
	for q in heroes: if q.shown and not q.dead: var p: Vector2 = mp_.call(q.p); c.draw_circle(p, 8 * k, Color.BLACK, true, -1, true); c.draw_circle(p, 6.6 * k, Color("5fe07a") if q == me else SIDE[q.team], true, -1, true); tx(c, p + Vector2(0, 4 * k), TlData.H[q.id].n[0], 11, Color(.02, .03, .06), 1, null, 0)
	var vw := Vector2(12.5 * size.x / size.y * .82, 11.0) / HALF * .5 * S; c.draw_rect(Rect2((mp_.call(focus) as Vector2) - vw * .5, vw), Color(1, 1, 1, .55), false, 1.0)
	# score
	var cx := size.x * .5; c.draw_colored_polygon(PackedVector2Array([Vector2(cx - 150 * k, 0), Vector2(cx + 150 * k, 0), Vector2(cx + 132 * k, 44 * k), Vector2(cx - 132 * k, 44 * k)]), Color(.03, .05, .09, .82)); tx(c, Vector2(cx - 52 * k, 34 * k), str(kills[0]), 32, BLUE, 2); tx(c, Vector2(cx + 52 * k, 34 * k), str(kills[1]), 32, RED); tx(c, Vector2(cx, 30 * k), "%d:%02d" % [int(clock) / 60, int(clock) % 60], 19, Color.WHITE, 1); tx(c, Vector2(cx - 112 * k, 29 * k), "%d" % fallen[0], 17, Color("a8c8f0"), 1); tx(c, Vector2(cx + 112 * k, 29 * k), "%d" % fallen[1], 17, Color("f0b0a8"), 1); pic(c, "home", Vector2(cx - 130 * k, 22 * k), 8 * k, Color("a8c8f0")); pic(c, "home", Vector2(cx + 130 * k, 22 * k), 8 * k, Color("f0b0a8"))
	# you
	var cx0 := cx; cx = size.x * .43; var B := Rect2(cx - 150 * k, size.y - 34 * k, 300 * k, 14 * k); bar(c, B, u.hp / u.mhp, Color("5fe07a")); if u.sh > 0.0: c.draw_rect(Rect2(B.position, Vector2(B.size.x * minf(1.0, u.sh / u.mhp), 5 * k)), Color.WHITE)
	tx(c, B.get_center() + Vector2(0, 5 * k), "%d / %d" % [int(u.hp), int(u.mhp)], 13, Color.WHITE, 1, UI.F_BOLD, 4); bar(c, Rect2(B.position + Vector2(0, 17 * k), Vector2(B.size.x, 7 * k)), u.mp / u.mmp, Color("4a9aff")); c.draw_arc(Vector2(B.position.x - 24 * k, size.y - 26 * k), 19 * k, -PI * .5, -PI * .5 + TAU * (u.xp / need(u.lv) if u.lv < 15 else 1.0), 30, Color("b88cff"), 4 * k, true); tx(c, Vector2(B.position.x - 24 * k, size.y - 19 * k), str(u.lv), 20, Color.WHITE, 1)
	tx(c, Vector2(cx, size.y - 44 * k), "%d / %d / %d     %d minions" % [u.k, u.d, u.a, u.cs], 16, Color("dfe8f4"), 1, UI.F_BOLD)
	cx = cx0; var buyable := at_home(u) and not shop; var nx := _next(); var can_: bool = nx != "" and u.gold >= TlData.I[nx][1]
	ib(c, Rect2(o0.x, o0.y + S + 8 * k, S, 40 * k), str(int(u.gold)), func(): shop = true; modal = true, Color("6a4a10") if can_ else Color(.05, .08, .14, .85), "", buyable and can_, 23); pic(c, "cash", Vector2(o0.x + 24 * k, o0.y + S + 28 * k), 11 * k, GOLD)
	if buyable and can_: ib(c, Rect2(o0.x, o0.y + S + 54 * k, S, 50 * k), "BUY " + TlData.I[nx][0].to_upper(), func(): buy(me, nx), Color("d98a1e"), TlData.I[nx][3], false, 18)
	if u.dead: tx(c, Vector2(cx, size.y * .56), "Back in %d" % ceili(u.back), 34, Color.WHITE, 1); tx(c, Vector2(cx, size.y * .56 + 28 * k), "A good time to go shopping", 18, Color("b9c6da"), 1, UI.F_BOLD)
	if clock < 26.0 and not modal: hint_t = 1.0; tx(c, Vector2(cx, size.y * .74), "Left thumb walks. Stand still and you'll hit whatever's close, or hold the big button to chase it. Tap an ability to throw it, or hold and drag to aim. Hold one still to see what it does." if not joyed else "Left stick walks. Hold A to attack. Tap X, Y, B or RT for abilities, or hold one and aim with the right stick.", 17, Color("ffe9b0"), 1, UI.F_BOLD)
	for q in btn: q["hide"] = q.get("hide", false) and q.id.begins_with("l") or board and q.id != "tab"
	if board or o.get("board", false): big_t = 0.0; _score(c, Rect2(cx - 400 * k, 90 * k, 800 * k, size.y - 210 * k))
	if shop: _paint_shop(c)
func _next() -> String:
	for i in TlData.H[me.id].build: if not me.items.has(i): return i
	return ""
func _paint_shop(c: Control) -> void:
	var k := K(); zones.clear(); c.draw_rect(Rect2(Vector2.ZERO, size), Color(.02, .04, .08, .86)); var W := minf(960 * k, size.x - 120 * k); var x := (size.x - W) * .5; var home := at_home(me); tx(c, Vector2(x, 52 * k), "SHOP", 36, GOLD); tx(c, Vector2(x + 120 * k, 50 * k), "%d gold" % int(me.gold), 24); tx(c, Vector2(x + 280 * k, 49 * k), "" if home else "You can look, but you have to be home to buy.", 17, Color("ffb0a0"), 0, UI.F_BOLD)
	var rec: Array = TlData.H[me.id].build; var h := minf(72 * k, (size.y - 250 * k) / 5.0 - 7 * k); var cw := (W - 24 * k) / 3.0
	for s in 3:
		tx(c, Vector2(x + s * (cw + 12 * k), 86 * k), TlData.SHELF[s][0], 18, Color("9fc4e8"))
		for i in 5: var id: String = TlData.SHELF[s][1][i]; var I: Array = TlData.I[id]; var own := me.items.has(id); var ok: bool = home and not own and me.gold >= I[1]; ib(c, Rect2(x + s * (cw + 12 * k), 96 * k + i * (h + 7 * k), cw, h), "%s  %d" % [I[0], I[1]], func(): buy(me, id), Color("2d6a45") if own else (Color("2a4a78") if ok else Color("1a2333")), ("Got it. " if own else "") + I[3], rec.has(id) and not own, 19)
	var y := 96 * k + 5 * (h + 7 * k) + 6 * k; ib(c, Rect2(x, y, cw, 60 * k), "Decent Boots  600", func(): buy(me, "boots"), Color("2d6a45") if me.items.has("boots") else (Color("2a4a78") if home and me.gold >= 600 else Color("1a2333")), TlData.I.boots[3], not me.items.has("boots"), 19); tx(c, Vector2(x + cw + 16 * k, y + 24 * k), "Yellow edge: suits %s" % TlData.H[me.id].n, 16, GOLD, 0, UI.F_BOLD); tx(c, Vector2(x + cw + 16 * k, y + 46 * k), "Carrying %d of 6" % me.items.size(), 16, Color("b9c6da"), 0, UI.F_BOLD); ib(c, Rect2(x + W - cw, y, cw, 60 * k), "BACK TO IT", func(): back(), Color("d98a1e"), "", false, 25)
func _score(c: Control, r: Rect2) -> void:
	var k := K(); c.draw_rect(r, Color(.03, .05, .09, .92)); var h := (r.size.y - 60 * k) / 10.0; var X := [.02, .30, .50, .66, .78, .90]; var y := r.position.y + 26 * k; for i in 6: tx(c, Vector2(r.position.x + r.size.x * X[i], y), ["PLAYER", "HERO", "K / D / A", "MINIONS", "GOLD", "DAMAGE"][i], 14, Color("8fa4c0"), 0, UI.F_BOLD, 0)
	var row := 0
	for team in 2:
		for u in heroes.filter(func(q): return q.team == team):
			y = r.position.y + 36 * k + row * h + (12 * k if team == 1 else 0.0); c.draw_rect(Rect2(r.position.x + 6 * k, y, r.size.x - 12 * k, h - 3), Color(SIDE[team], .26 if u == me else .12)); y += h * .62; var v := [u.nm, "%s  %d" % [TlData.H[u.id].n, u.lv], "%d / %d / %d" % [u.k, u.d, u.a], str(u.cs), str(int(u.got + 500)), str(int(u.dealt))]
			for i in 6: tx(c, Vector2(r.position.x + r.size.x * X[i], y), v[i], 17, GOLD if u == me else Color.WHITE, 0, UI.F_BOLD, 0)
			row += 1
static func grade(u: U, win: bool) -> float: return u.k * 3.0 + u.a * 1.5 - u.d * 2.0 + u.cs * .06 + u.dealt * .0008 + (5.0 if win else 0.0)
func _results() -> void:
	phase = "end"; modal = true; btn.clear(); big_t = 0.0; var best: U = me; for u in heroes: if grade(u, u.team == won) > grade(best, best.team == won): best = u
	res = {win = won == 0, k = me.k, d = me.d, a = me.a, cs = me.cs, mvp = best == me, best = best.nm, secs = clock, dealt = int(me.dealt), hero = TlData.H[me.id].n, score = [kills[0], kills[1]]}; if auto: finish(res)
func _paint_end(c: Control) -> void:
	var k := K(); c.draw_rect(Rect2(Vector2.ZERO, size), Color(.02, .04, .09, .72)); var cx := size.x * .5; tx(c, Vector2(cx, 62 * k), "VICTORY" if res.win else "DEFEAT", 54, BLUE if res.win else RED, 1, null, 10); tx(c, Vector2(cx, 88 * k), "Player of the match: %s" % (res.best if not res.mvp else "YOU"), 19, GOLD, 1, UI.F_BOLD); _score(c, Rect2(cx - 420 * k, 104 * k, 840 * k, size.y - 196 * k)); ib(c, Rect2(cx - 120 * k, size.y - 78 * k, 240 * k, 58 * k), "CARRY ON", func(): finish(res), Color("d98a1e"), "", false, 27)
