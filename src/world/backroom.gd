class_name Backroom
extends Node3D
## The door marked STAFF ONLY, and what is behind it. By day somebody might look round, so it goes better with their back turned and the door shut behind him.
## By night, with nobody in, it's where the alarm, the safe and the camera recorder are. Interior._fit asks site() where the door can go and dress() what goes in.
const SKIP := ["home", "lobby", "court", "cell", "station", "lighthouse", "kiosk", "storage", "haulage", "casino", "clubhouse", "hope", "rec", "links", "docks", "empty", "police"]
const DEEP := 3.1
## what a box in the back has in it. Everywhere else: something to sell on
const GIVES := {phones = ["headphones", "phone_u", "tablet"], clothes = ["trainers", "handbag"], offie = ["whisky", "whisky"], pawn = ["camera", "watch", "coins"], hardware = ["drill", "copper"], brown = ["speaker", "console", "tv"], music = ["vinyl", "headphones"], chemist = ["perfume"], shoes = ["trainers"], surf = ["shades", "trainers"], optician = ["shades"],
	antiques = ["silver", "medal", "coins"], gallery = ["art"], hair = ["perfume"], barber = ["perfume"], nails = ["perfume"], tech = ["laptop", "tablet"], college = ["laptop", "tablet"], secondhand = ["camera", "vinyl"], charity = ["vinyl", "medal"], books = ["medal", "vinyl"], cards = ["coins"], diy = ["drill", "copper"], pub = ["whisky"], club = ["whisky", "speaker"], gym = ["headphones", "trainers"]}
const EATS := {costless = {bread = 4, cheese = 3, eggs = 6, beans = 4}, bakery = {bread = 6, eggs = 4}, chippy = {fish = 4}, cafe = {bread = 3, cheese = 3, eggs = 6}, butcher = {eggs = 6}, grocer = {eggs = 6, beans = 3}, kipper = {fish = 4}, pizza = {cheese = 6}, kebab = {bread = 5}, curry = {beans = 3, bread = 4}}
const OFFICES := ["bank", "law", "tech", "estate", "jobs", "college", "library", "hospital", "travel", "dealer", "optician", "bookies"]
var I: Interior; var w: World; var k := ""; var t := 0.0; var r: Rect2; var leaf: Node3D; var bolt: CollisionShape3D; var open := false; var wary := 0.0; var near := 0.0; var took := 0.0; var wiped := false; var pt_out := {}; var pt_in := {}; var hinge := 1.0; var showing := false; var asked := false

## Where the door can go: along the back wall, where he can get at it, moving as little as possible out of the way. {} if there's nowhere
static func site(i: Interior, k: String, fur: Array, points: Array, wins: Array, hang: Array) -> Dictionary:
	if k in SKIP or i.size.x < 4.4: return {}
	var hw := i.size * .5; var cand := []; var x := -hw.x + .78
	while x <= hw.x - .77:
		var zone := Rect2(x - .56, -hw.y, 1.12, .92); var c := -absf(x) * .12; var hits := []
		for it in fur:
			if not Plan.box_has(it[0]) or Plan.flat(it[0]) or str(it[0]) in ["pendant", "lamp_c", "chand", "striplight"]: continue
			if Plan.rect_of(it[0], it[1], it[2], it[3]).intersects(zone): hits.append(it); c += 90.0 if it[0] in ["counter", "bar", "till", "cage", "deskpc", "deskpc2", "ward", "board", "dj", "backbar", "cstage"] else 2.0 + Plan.foot(it[0]).x * .8
		for q in points: if Vector2(q[0], q[1]).distance_to(Vector2(x, -hw.y + .5)) < 1.1: c += 7.0
		for q in wins: if int(q[0]) == 0 and absf(float(q[1]) - x) < 1.6: c += 5.0
		cand.append([c, x, hits]); x += .15
	cand.sort_custom(func(a, b): return a[0] < b[0]); var tries := 0
	for q in cand:
		if q[0] > 40.0 or tries > 14: break
		tries += 1; var pl := Plan.new(); pl.size = i.size; var R := pl._room(k, Rect2(-hw, i.size)); R.ext = [false, true, true, true]; R.gaps[0].append([q[1] - .5, q[1] + .5]); pl.rooms = [R]; pl._walkable(fur.filter(func(e): return not q[2].has(e)))
		if not pl.can_stand(Vector2(q[1], -hw.y + .5)) and not pl.can_stand(Vector2(q[1], -hw.y + .7)): continue
		if not pl.can_stand(Vector2(q[1], -hw.y + 1.15)) and not pl.can_stand(Vector2(q[1] - .45, -hw.y + .7)) and not pl.can_stand(Vector2(q[1] + .45, -hw.y + .7)): continue # room to get to it, not just to be stood at it
		for e in q[2]: fur.erase(e)
		var wd := minf(i.size.x, 4.6); var x0: float = clampf(q[1] - wd * .5, -hw.x, hw.x - wd); var o := {t = q[1], r = Rect2(x0, -hw.y - DEEP, wd, DEEP), n = q[2].size()}
		for l in [wins, hang]: for e in l.duplicate(): if int(e[0]) == 0 and (absf(float(e[1]) - q[1]) < 1.45 or l == wins and float(e[1]) > x0 - 1.0 and float(e[1]) < x0 + wd + 1.0): l.erase(e)
		return o
	return {}
## What is in there: [furniture, things on the walls]
static func dress(k: String, q: Dictionary, sd: int) -> Array:
	var rg := RandomNumberGenerator.new(); rg.seed = sd; var f := []; var b: Rect2 = q.r; var kind := "office" if k in OFFICES else ("kitchen" if EATS.has(k) else "stock")
	var L: Array = {office = [["filing", "boxes", "shelf_cu"], ["shelf_bk", "filing", "boxes"]], kitchen = [["fridge_t", "k_sink", "shelf_cu"], ["shelf_cu", "k_sink", "fridge_t"]], stock = [["boxstack", "shelf_cu", "boxes"], ["shelf_cu", "boxstack", "hoover"]]}[kind][rg.randi() % 2]; var x := b.position.x + .16; var free: float = b.size.x - .32; var l2 := []
	for n in ["safe"] + L: var wd: float = Plan.foot(n).x + .12; if wd < free: free -= wd; l2.append(n)
	var gap := free / maxf(1.0, l2.size() - 1.0); for n in l2: var rc := Plan.rect_of(n, 0, 0, 0); f.append([n, x - rc.position.x, b.position.y + .09 - rc.position.y, 0]); x += rc.size.x + .12 + minf(gap, .9)
	var left: bool = float(q.t) > b.get_center().x; var s: String = ["lockers", "coats", "boxstack"][rg.randi() % 3] if kind != "kitchen" else ["coats", "sacks"][rg.randi() % 2]
	for m in [[s, left], ["coats" if s != "coats" else "boxes", not left]]: # down the sides, clear of the door
		var rot := 90 if m[1] else 270; var rc := Plan.rect_of(m[0], 0, 0, rot); var px: float = b.position.x + .09 - rc.position.x if m[1] else b.end.x - .09 - rc.end.x; var pz: float = b.position.y + 1.30 - rc.position.y; var me := Rect2(rc.position + Vector2(px, pz), rc.size)
		if kind == "kitchen" and m[1]: continue # the safe is that side, with a fridge hard up against it
		if me.end.y > b.end.y - .12 or me.grow(.08).intersects(Rect2(float(q.t) - .62, b.end.y - 1.1, 1.24, 1.1)): continue
		f.append([m[0], px, pz, rot])
	f.append(["striplight", b.get_center().x, b.get_center().y, 0]); return [f, [["w_x_cal", 3 if not left else 1], ["clock", 1 if not left else 3]]]

func setup(i: Interior, key: String, q: Dictionary) -> void:
	I = i; k = key; t = q.t; r = q.r; hinge = -1.0 if t < r.get_center().x else 1.0; var z := r.end.y
	leaf = Node3D.new(); add_child(leaf); leaf.position = Vector3(t + .47 * hinge, 0, z); var mi := I._mesh([[Street.raw("rooms", "door_in"), Transform3D(Basis(Vector3.UP, PI if hinge > 0.0 else 0.0), Vector3.ZERO)]]); I.remove_child(mi); leaf.add_child(mi)
	var pm := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(.44, .13); pm.mesh = qm; var sm := StandardMaterial3D.new(); sm.albedo_color = Color("22344e"); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; pm.material_override = sm; pm.position = Vector3(-.47 * hinge, 1.52, .074); leaf.add_child(pm); I._letters(leaf, "STAFF ONLY", Vector3(-.47 * hinge, 1.52, .080), .062, Color("f2f5f7"))
	bolt = I._col(Vector3(t, 1.1, z), Vector3(1.0, 2.2, .12)); _screens()
	pt_out = {pos = Vector3(t, 0, z + .62), label = "STAFF DOOR", act = "back:door", r = .95, room = 0}; pt_in = {pos = Vector3(t, 0, z - .60), label = "THE DOOR", act = "back:door", r = .80, room = 1}; I.pts.append_array([pt_out, pt_in])
	for it in I.layout: # what can be had off with
		var c := Plan.rect_of(it[0], it[1], it[2], it[3]).get_center(); if c.y > z: continue
		var a: String = {safe = "safe", boxstack = "box", boxes = "box", shelf_cu = "box", filing = "box", shelf_bk = "box", sacks = "box", fridge_t = "box", lockers = "coats", coats = "coats", k_sink = "kettle"}.get(it[0], ""); if a == "" or a == "coats" and I.robbing: continue
		if a == "kettle" and not mine(): continue
		var id := "%s%d" % [a, I.pts.size()]; if a != "kettle" and not fresh(a if a == "safe" else "%s_%d" % [a, int(it[1] * 10.0)]): continue
		var p := Vector3(c.x, 0, c.y); p += (Vector3(r.get_center().x, 0, r.get_center().y) - p).normalized() * .35; I.pts.append({pos = p, label = {safe = "THE SAFE", box = "HELP YOURSELF", coats = "GO THROUGH THE COATS", kettle = "PUT THE KETTLE ON"}[a], act = "back:" + a, r = .85, room = 1, id = id, mark = a if a == "safe" else "%s_%d" % [a, int(it[1] * 10.0)]})
	I.pts.append({pos = Vector3(cam_at().x + .25 * hinge, 0, cam_at().z), label = "THE CAMERAS", act = "back:cams", r = .75, room = 1})
	if I.robbing: _night()
	elif int(G.s.flags.get("bk_wary_" + k, -9)) > int(G.s.day) - 3: wary = .25
func _ready() -> void: w = I.get_parent() as World
func fresh(what: String) -> bool: return int(G.s.day) - int(G.s.flags.get("bk_%s%d_%s" % [k, I.at, what], -99)) >= (7 if what == "safe" else 4)
func _gone(q: Dictionary) -> void: G.s.flags["bk_%s%d_%s" % [k, I.at, q.mark]] = int(G.s.day); I.pts.erase(q)
func mine() -> bool: return (str(G.s.job.id) != "" and str(DB.CAREERS[G.s.job.id].place) == k and not (k == "costless" and I.at > 0)) or G.s.biz.has(k)
func _screens() -> void: # a little telly with four pictures on it, up on a bracket
	var m := MK.new(); m.box(Vector3(0, 0, 0), Vector3(.66, .46, .16), Color("3a414c")); m.box(Vector3(0, -.29, -.02), Vector3(.10, .14, .08), Color("2b3038"))
	for i in 4: m.box(Vector3(-.155 + .31 * (i % 2), -.105 + .21 * (i / 2), .083), Vector3(.28, .18, .012), Color(["7fb0a4", "93c6b4", "74a69e", "a3d2c0"][i]))
	for i in 4: m.box(Vector3(-.20 + .31 * (i % 2), -.135 + .21 * (i / 2), .091), Vector3(.09, .06, .006), Color("44706a"))
	var mi := MeshInstance3D.new(); mi.mesh = m.commit(Mats.toon(.004)); add_child(mi); mi.position = cam_at(); mi.rotation.y = PI * .25 * hinge
func cam_at() -> Vector3: # up on a bracket at the end away from the door, clear of everything else he might want to touch
	return Vector3(r.end.x - .34 if hinge < 0.0 else r.position.x + .34, 1.66, r.end.y - .72)
func _night() -> void: ## what else there is when the place is empty
	var h := Trades.hold(k); if not h.is_empty() and fresh("till"):
		for it in I.layout: if it[0] in ["counter", "till", "bar", "deskpc", "cage"]: var c := Plan.rect_of(it[0], it[1], it[2], it[3]); I.pts.append({pos = Vector3(c.get_center().x, 0, c.end.y), label = "EMPTY THE TILL", act = "back:till", r = 1.15, room = 0, mark = "till"}); break
	var n := 0; for it in I.layout:
		if n >= 4 or not it[0] in Crowd.SHELF: continue
		var c := Plan.rect_of(it[0], it[1], it[2], it[3]); if c.get_center().y < r.end.y: continue
		var a := "shelf_%d" % int(it[1] * 10.0 + it[2] * 97.0); if not fresh(a): continue
		n += 1; I.pts.append({pos = Vector3(c.get_center().x, 0, c.get_center().y), label = "SWEEP THE SHELF", act = "back:box", r = maxf(c.size.x, c.size.y) * .5 + .55, room = 0, mark = a})

## ---- who's looking
func _staff() -> Array: return [] if I.crowd == null else I.crowd.all.filter(func(q): return is_instance_valid(q.h) and q.h.visible and (q.clerk or q.worker))
func looking() -> Human: ## one of the staff with him in view
	var me := w.player.global_position + Vector3(0, 1.2, 0)
	for h: Human in I.people:
		if not is_instance_valid(h) or not h.visible or not h.get_meta("who", {}).get("on", false): continue
		var e := h.global_position + Vector3(0, 1.55, 0); var to := me - e; to.y = 0.0; var d := to.length(); if d > 9.0 or d < .05 or (-h.global_basis.z).dot(to / d) < .30: continue
		if not w.wall_between(e, me): return h
	return null
func inside() -> bool: return w.player.global_position.z - World.IN.z < r.end.y - .05
func _process(dt: float) -> void:
	if w == null or w.inside != I or leaf == null: return
	leaf.rotation.y = lerp_angle(leaf.rotation.y, (1.45 * -hinge) if open else 0.0, 1.0 - exp(-dt * 11.0)); var inn := inside(); pt_out.label = "STAFF DOOR" if not open else "SHUT THE STAFF DOOR"; pt_in.label = "SHUT THE DOOR BEHIND YOU" if open else "OPEN THE DOOR"
	if I.robbing or w.busyact or w.player.dead or mine(): return
	if inn: # somebody will come and look in the end. Sooner, with the door standing open
		var h := looking() if open else null; var lured := not _staff().is_empty() and _staff().all(func(q): return q.lure > 0.0); wary += dt * (.55 if h else (.045 if open else .012) * (.5 if w.player.sneaking else 1.0) * (.15 if lured else 1.0) * Perk.w("sh_nobody", .85))
		if wary > .12: showing = true; UI.pad.target_hp = minf(wary, 1.0); UI.pad.target_name = "THEY'VE SEEN YOU" if h else "SOMEBODY MIGHT COME"; w.npc_scan = 3
		if wary >= 1.0:
			if near == 0.0: near = 3.6; Au.play("knock", .9, -4.0); UI.toast("\"Hello? Is somebody back there?\"", UI.CORAL)
			near -= dt; if near <= 0.0: near = 0.0; wary = .55; caught()
	else:
		near = 0.0; if showing: showing = false; UI.pad.target_hp = -1.0
		if open and wary > .0: wary = minf(.6, wary + dt * .01)

## ---- what he does
func act(a: String, d: Dictionary) -> void:
	match a:
		"door": await door()
		"box": await _box(d)
		"coats": await _coats(d)
		"safe": await _safe(d)
		"till": await _hands(d.pos, .9); _gone(d); var v := snappedf(float(Trades.hold(k)[1]) * randf_range(.16, .30), 1.0); G.earn(v, true); _took(v); Au.play("notes"); UI.toast("%s, and a till roll to say so." % G.gbp(v), UI.ACID); G.add_xp("burglary", 60)
		"cams": await _cams()
		"kettle": await _hands(d.pos, .8); G.s.needs.energy = minf(100.0, G.s.needs.energy + 6.0); G.s.needs.social = minf(100.0, G.s.needs.social + 2.0); G.advance(8); UI.toast("Eight minutes, and nobody missed you.", UI.TEAL)
func _hands(p: Vector3, secs: float) -> void:
	var pl := w.player; pl.busy = secs; var q := p + World.IN; pl.rotation.y = atan2(-(q.x - pl.global_position.x), -(q.z - pl.global_position.z)); pl.h.play("pick" if randf() < .5 else "use", 1.0, true); Au.play("paper"); await get_tree().create_timer(secs).timeout; pl.h.play("idle")
func swing(on: bool) -> void: open = on; bolt.disabled = on; Au.play("door", 1.1 if w.player.sneaking else .95, -13.0 if w.player.sneaking else -6.0)
func door() -> void:
	if open:
		if absf(w.player.global_position.z - World.IN.z - r.end.y) < .34: UI.toast("You're standing in it.", UI.MUTE); return
		swing(false); if inside() and not w.player.sneaking: wary += .04
		return
	if I.robbing or mine() or inside(): swing(true); return
	var h := looking()
	if h: await _menu(h); return
	swing(true); G.add_xp("stealth", 10)
	if not asked: asked = true; UI.pad.tip("Shut the door behind you, or somebody will notice it's open.", 4.0)
func _menu(h: Human) -> void:
	var m: Dictionary = h.get_meta("who", {}); var nm: String = str(Cast.P[m.cast][0]).get_slice(" ", 0) if m.get("cast", "") != "" and Cast.P.has(m.cast) else "Somebody"; var rang := int(G.s.flags.get("bk_ring", -1)) == int(G.s.day)
	var i := await UI.menu("Staff only", [{t = "ASK ABOUT THE WINDOW", sub = "\"The one at the very back. Behind the other one.\" Charisma"}, {t = "KNOCK SOMETHING OVER", sub = "Works every time. They'll remember your face"}, {t = "RING THE SHOP", sub = "They'll have to answer it" if not rang else "You've done that one today", off = rang}, {t = "GO THROUGH ANYWAY", sub = "Head up, walk like you work here"}], {hue = Color("3b6a8f"), sub = "%s is looking right at you. Get them to look somewhere else, or wait." % nm, w = .62})
	match i:
		0:
			G.add_xp("charisma", 18); if randf() < .45 + G.lvl("charisma") * .012: lure(24.0, true, "look"); UI.toast("\"This one? No? This one?\"", UI.TEAL)
			else: UI.toast("\"That's just the display, love.\"", UI.MUTE); wary += .05
		1: Au.play("drop", .8, -2.0); w.player.h.play("use", 1.3, true); lure(17.0, false, "lift"); wary += .22; UI.toast("Forty-one tins. Everybody looks. Nobody looks at you.", UI.TEAL); G.add_xp("stealth", 12)
		2: G.s.flags.bk_ring = int(G.s.day); Au.play("chime", 1.3); lure(30.0, false, "phone"); UI.toast("\"Hello? ...Hello? ...No, we open at nine. ...Hello?\"", UI.TEAL); G.add_xp("stealth", 14)
		3:
			if randf() < .22 + G.lvl("stealth") * .008 + G.lvl("charisma") * .004: swing(true); UI.toast("Nobody says a word.", UI.ACID); G.add_xp("stealth", 40)
			else: wary = minf(.9, wary + .35); w.bark(h, ["That's staff only, that.", "Toilets are outside, love.", "Can I help you?", "Not through there, mate."].pick_random(), 2.2); Au.play("no")
## Everybody who works here finds something else to look at. far: over by the window; otherwise wherever they're stood, facing the other way
func lure(secs: float, far: bool, what: String) -> void:
	for q in _staff():
		var away: Vector3 = Vector3(t, 0, r.end.y) - q.h.position; q.lure = secs * randf_range(.9, 1.1) * Perk.w("sh_nobody", 1.15); q.lure_do = what; q.lure_rot = atan2(away.x, away.z); q.path = PackedVector2Array(); q.st = "do"
		var p := Vector3.INF
		if far and q.clerk: p = I.crowd.spot_near(Vector3((2.0 if t < 0.0 else -2.0), 0, I.size.y * .5 - 1.6))
		elif what == "lift": p = I.crowd.spot_near(Vector3(-t, 0, r.end.y + I.size.y * .55))
		if p != Vector3.INF: q.path = I.crowd.g.way(q.h.position, p)
func _took(v: float) -> void:
	took += v
	if not w.burgle.is_empty(): w.burgle.got += 1; if w.burgle.got == 1: G.s.stats.burgles += 1
func _box(d: Dictionary) -> void:
	await _hands(d.pos, 1.3); if not is_instance_valid(I) or w.inside != I: return
	_gone(d); wary += .10 if not w.player.sneaking else .05; G.add_xp("burglary", 30); G.add_xp("stealth", 12)
	if EATS.has(k): Pantry.give(EATS[k]); _took(12.0); UI.toast("A week's food, in your coat.", UI.ACID)
	elif GIVES.has(k): var g: String = GIVES[k].pick_random(); Goods.take(g); _took(float(DB.LOOT[g][1])); UI.toast("Bagged: " + DB.LOOT[g][0], UI.ACID)
	else: var it: Array = [["Case of shop stock", 22.0], ["Boxed tool set", 34.0], ["Roll of raffle tickets", 6.0], ["Catering tin of coffee", 14.0], ["Window display, in bits", 26.0], ["Till rolls, sixty", 9.0]].pick_random(); G.s.flips = G.s.get("flips", []) + [it.duplicate()]; _took(it[1]); UI.toast(it[0] + ". Somebody will want it", UI.ACID)
	Au.play("notes")
func _coats(d: Dictionary) -> void:
	await _hands(d.pos, 1.5); if w.inside != I: return
	_gone(d); wary += .08; G.add_xp("pickpocket", 35); var c := snappedf(randf_range(3.0, 28.0), .5)
	if randf() < .22: Goods.take("phone"); _took(60.0); UI.toast("A phone, and a photo of somebody's kids on the front of it.", UI.ACID)
	else: G.earn(c, true); _took(c); UI.toast("%s, and a bus pass you put back." % G.gbp(c), UI.ACID)
	Au.play("notes")
func _safe(d: Dictionary) -> void:
	if mine() and not G.s.biz.has(k) and not await UI.yes("Your own work?", "They'll know. There are four of you with a key to this room.", "DO IT", "NO"): return
	if G.lvl("burglary") < 12: UI.toast("A proper safe. You'd need Burglary 12 to know where to start.", UI.MUTE); return
	var sc := await Mini.play("lock", {rounds = 4, zone = .10 + G.lvl("burglary") * .0012, title = "The safe", sub = "Listen for the click"}); if w.inside != I: return
	G.advance(6); wary += .12
	if sc < .74: wary += .15; UI.toast("It clicks. Not that click.", UI.CORAL); return
	_gone(d); var h := Trades.hold(k); var v := snappedf((float(h[1]) * randf_range(.55, .95) if not h.is_empty() else randf_range(140.0, 420.0)), 1.0); G.earn(v, true); _took(v); G.add_xp("burglary", 160); Au.play("notes"); await UI.splash(G.gbp(v), "The week's takings", UI.ACID, 1.4)
	if mine() and not G.s.biz.has(k) and not wiped: G.s.job.perf = maxf(0.0, float(G.s.job.perf) - 45.0)
func _cams() -> void:
	if wiped: UI.toast("Four empty pictures.", UI.MUTE); return
	var it := [{t = "WIPE TODAY", sub = "Nobody was here. Nobody ever was. Tech"}]; if I.robbing and w.burgle.get("alarm", false): it.push_front({t = "KILL THE ALARM", sub = "Four digits, and they've written it down backwards"})
	var i := await UI.menu("The cameras", it, {hue = Color("3b6a8f"), sub = "Four little grey pictures. You're in one of them.", w = .55}); if i < 0: return
	var sc := await Mini.play("memory", {title = "Four digits" if it.size() == 2 and i == 0 else "Wipe it"}); if w.inside != I: return
	G.add_xp("tech", 30 + sc * 40)
	if sc < .5 - G.lvl("tech") * .004: UI.toast("It beeps at you.", UI.CORAL); wary += .1; return
	if it.size() == 2 and i == 0: w.burgle.alarm = false; w.burgle.why = "quiet"; w.burgle.t = 420.0; w.burgle.max = 420.0; Au.play("good"); UI.toast("Silence. You've got all night.", UI.ACID)
	else: wiped = true; Au.play("clunk"); UI.toast("Four grey squares of nothing.", UI.ACID)
func caught() -> void:
	open = true; bolt.disabled = true; G.s.flags["bk_wary_" + k] = int(G.s.day); Au.play("door"); var c := G.lvl("charisma"); var i := await UI.talk("STAFF", [["What are you doing in here?", "Oi. This is staff only.", "Who the hell are you?"].pick_random()], {col = UI.CORAL, choices = ["\"Sorry. I was looking for the toilet\"", "\"I'm the new starter. Didn't they say?\"", "Empty your pockets and apologise" if took > 0.0 else "Apologise, and go", "Run"]})
	match i:
		0, 1:
			if randf() < (.40 if i == 0 else .28) + c * (.010 if i == 0 else .013) - minf(.25, took * .001): G.add_xp("charisma", 60); UI.toast("\"Outside, past the bins.\"" if i == 0 else "\"...Right. Well. Kettle's there.\"", UI.TEAL); wary = .1 if i == 0 else -2.0; await w.steps(World.IN + Vector3(t, 0, r.end.y + .9), .8) if i == 0 else null
			else: await _out("They've seen the front of your coat. \"Stay there.\"")
		2:
			if took > 0.0: G.fine(minf(took, 150.0)); UI.toast("You pay for the lot. They hold the door for you, in a way.", UI.MUTE); took = 0.0
			w.acts.trade.basket = {}; await w.go_out()
		_: G.add_xp("fitness", 20); await _out("")
func _out(msg: String) -> void:
	if msg != "": UI.toast(msg, UI.CORAL)
	var v := took; took = 0.0; w.acts.trade.basket = {}; w.report("Theft from a shop" if v > 0.0 else "Trespass", 1.4 if v > 0.0 else .5, 8.0); await w.go_out() # leaving takes this room with it, so that comes last
## He's left. Did the cameras get him?
func left() -> void:
	if w == null or took <= 0.0 or wiped or not w.burgle.is_empty(): return
	if randf() < .42 - G.lvl("stealth") * .002 - (.18 if Player.masked() else 0.0): w.report("Theft from a shop", 1.2, randf_range(50.0, 90.0)); UI.toast("They'll look at the cameras. You didn't.", UI.CORAL)
	took = 0.0

## ---- after hours
static func can(k: String, pl: Dictionary) -> bool: return not k in SKIP and not Grand.has(k) and Interior.has(k) and (G.s.inv.has("lockpick") or G.s.inv.has("crowbar")) and not Hours.open(k, pl)
static func force(ww: World, key: String, pl: Dictionary) -> void:
	if int(G.s.day) - int(G.s.flags.get("bk_job_%s%d" % [key, int(pl.get("n", 0))], -99)) < 6: await UI.note("New locks", "They had a man in after last time. Big ones, and a sign with a dog on it."); return
	var it := []; if G.s.inv.has("lockpick"): it.append({t = "PICK THE LOCK", sub = "Quiet, if your hands are"})
	if G.s.inv.has("crowbar"): it.append({t = "CROWBAR", sub = "Quick. Loud. Everybody in the street hears it"})
	var i := await UI.menu("Round the back", it, {hue = Color("3b6a8f"), sub = "Shut until %s. There's an alarm. The box for it will be in the back room, by the cameras." % Hours.say(key, pl).trim_prefix("Shut. ").to_lower(), w = .6}); if i < 0: return
	var loud: bool = (it[i].t as String) == "CROWBAR"
	if not loud and await Mini.play("lock", {rounds = 3, zone = .13 + G.lvl("burglary") * .0014, title = "Back door"}) < .6: Au.play("no"); w_crime(ww, 9.0); UI.toast("The pick snaps. Something barks.", UI.CORAL); return
	if loud: ww.player.h.play("use", 1.3, true); Au.play("wood", .7); Au.play("slam", .8, -4.0); w_crime(ww, 24.0)
	if G.stars() == 0: G.save()
	G.s.flags["bk_job_%s%d" % [key, int(pl.get("n", 0))]] = int(G.s.day); await ww.go_in(key, pl, 0, -1, true); if ww.inside == null: return
	var secs := (38.0 if loud else 62.0) + G.lvl("tech") * .3 + Perk.p("te_loop", 20.0) + Perk.p("bg_time", 15.0); ww.burgle = {t = secs, max = secs, tier = 2, got = 0, alarm = true, id = -1, why = "alarm"}; G.add_xp("burglary", 60); ww.player.sneaking = not loud; UI.pad.tip("The alarm's counting down. The box is in the back room.", 5.0)
static func w_crime(ww: World, rad: float) -> void: ww.crime("Breaking into a shop", 1.1, rad)
