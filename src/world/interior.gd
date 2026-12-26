class_name Interior
extends Node3D
## Dollhouse interiors. Walls face inwards only, so the camera can sit outside and look in.

const HOME := [[6.4, 6.0], [7.4, 6.6], [8.6, 7.2], [8.6, 7.6], [11.0, 9.0], [14.0, 11.0], [10.0, 10.0]]
const HOMEC := [["9c9a86", "11:8a6a4a"], ["c9b8a0", "11:9a7248"], ["b9cbd4", "11:b08458"], ["e8d3b4", "11:a87a4c"], ["d9dfe6", "11:c79a66"], ["f4f1ea", "12:e9e4d2"], ["e9f2f4", "11:c79a66"]]
const DEF := [ # default furniture per tier [kind, x, z, rot]
	[["bed1", -2.4, -1.7, 0], ["kitchen", 1.6, -2.55, 0], ["sofa", -.6, 1.2, 180], ["tv1", -.6, -2.6, 0], ["shower", 2.6, .5, 270], ["lamp", -2.8, .2, 0]],
	[["bed1", -2.8, -2.0, 0], ["kitchen", 2.0, -2.85, 0], ["sofa", -.4, 1.2, 180], ["tv1", -.4, -2.9, 0], ["shower", 3.0, .6, 270], ["rug", -.4, -.6, 0]],
	[["bed2", -3.2, -2.3, 0], ["kitchen", 2.6, -3.15, 0], ["sofa", 0, 1.4, 180], ["tv1", 0, -3.2, 0], ["shower", 3.6, .8, 270], ["table", 2.2, 1.6, 0], ["rug", 0, -.6, 0]],
	[["bed2", -3.2, -2.5, 0], ["kitchen", 2.6, -3.35, 0], ["sofa", 0, 1.4, 180], ["tv1", 0, -3.4, 0], ["bath", 3.5, .8, 270], ["shelf", -4.0, .8, 90], ["rug", 0, -.6, 0], ["plant", -3.8, 2.8, 0]],
	[["bed3", -4.0, -3.1, 0], ["kitchen2", 3.4, -4.0, 0], ["sofa2", -.2, 1.6, 180], ["tv2", -.2, -4.1, 0], ["bath", 4.6, .8, 270], ["table", 3.0, 2.2, 0], ["shelf", -5.2, .6, 90], ["rug", -.2, -.8, 0], ["plant", -4.8, 3.6, 0], ["plant", 4.8, 3.6, 0]],
	[["bed3", -5.4, -4.0, 0], ["kitchen2", 4.6, -5.0, 0], ["sofa2", -.2, 1.8, 180], ["tv2", -.2, -5.1, 0], ["bath", 6.0, .8, 270], ["table", 4.0, 2.6, 0], ["pool", -4.4, 2.4, 0], ["shelf", -6.7, -1.0, 90], ["rug", -.2, -1.0, 0], ["plant", -6.3, 4.8, 0], ["plant", 6.3, 4.8, 0]],
	[["bed3", -3.4, -3.4, 0], ["kitchen2", 2.6, -4.5, 0], ["sofa2", 0, 1.4, 180], ["tv2", -.2, -4.5, 0], ["bath", 4.0, .8, 270], ["rug", 0, -1, 0]]]

## key: size, wall, floor "style:colour", furniture, people [x,z,rot,anim,role], points [x,z,label,act]
const SETS := {
	costless = [[22, 15], "f2efe6", "12:dfe7ea", [["aisle", -7, -3, 0], ["aisle", -3.4, -3, 0], ["aisle", .2, -3, 0], ["aisle", 3.8, -3, 0], ["fridge", 9.6, -4, 270], ["fridge", 9.6, -1, 270], ["till", -6, 3.4, 0], ["till", -2.4, 3.4, 0], ["till", 1.2, 3.4, 0], ["till", 4.8, 3.4, 0], ["stand", 8.4, 4, 0]], [[-5.9, 2.5, 180, "scan", ""], [4.9, 2.5, 180, "scan", "priya"], [-3.2, .8, 90, "idle", ""], [2.2, -1.5, 30, "phone", ""]], [[-2.3, 4.5, "WORK YOUR SHIFT", "work:retail"], [8.6, 0, "BUY FOOD", "shop:costless"], [4.9, 4.5, "TALK TO PRIYA", "friend:priya"]]],
	counter = [[8, 7], "d9e4e0", "12:d8cdbb", [["counter", 0, -1.6, 0], ["shelfr", -3.2, -3.1, 0], ["shelfr", 0, -3.1, 0], ["shelfr", 3.2, -3.1, 0], ["stand", -3, 1.2, 0], ["plant", 3.4, 2.6, 0]], [[0, -2.4, 180, "idle", "clerk"]], []],
	eatery = [[9, 8], "ffe9c9", "12:e7c9a0", [["counter", 0, -2.2, 0], ["fryer", -2.6, -3.5, 0], ["fryer", 1.6, -3.5, 0], ["diner", -3, 1, 0], ["diner", 3, 1, 0], ["poster", 0, -3.9, 0]], [[0, -3.0, 180, "idle", "clerk"], [-3.6, 1, 270, "sit", ""]], []],
	office = [[9, 8], "dfe3ea", "10:59648c", [["deskpc", -2.4, -1.2, 0], ["deskpc", 2.4, -1.2, 0], ["plant", -3.9, 2.9, 0], ["plant", 3.9, 2.9, 0], ["board", 0, -3.9, 0], ["shelf", 4.1, -2.4, 270]], [[-2.4, -2.0, 180, "type", "clerk"], [2.4, -2.0, 180, "type", ""]], []],
	college = [[18, 12], "e8dcc0", "11:b08458", [["board", 0, -5.9, 0], ["lectern", 0, -4.2, 0], ["pupil", -5, -1.6, 0], ["pupil", -1.8, -1.6, 0], ["pupil", 1.8, -1.6, 0], ["pupil", 5, -1.6, 0], ["pupil", -5, 1, 0], ["pupil", -1.8, 1, 0], ["pupil", 1.8, 1, 0], ["pupil", 5, 1, 0], ["shelf", -8.7, -2, 90], ["shelf", -8.7, 0, 90], ["noticeb", 8.8, 1.5, 270], ["plant", 8, -5, 0]], [[0, -4.9, 180, "talk", ""], [-5, -.9, 0, "sit", ""], [1.8, -.9, 0, "sit", ""], [5, 1.7, 0, "sit", ""]], [[-1.8, 2.6, "GO TO CLASS", "class"], [2.4, -4.2, "ENROL / COURSES", "enrol"], [5.4, 2.6, "SIT THE EXAM", "exam"], [7.9, 1.5, "RANKINGS BOARD", "board"]]],
	library = [[17, 12], "cdb48c", "11:7a5230", [["bookw", -6, -5.5, 0], ["bookw", -2.6, -5.5, 0], ["bookw", .8, -5.5, 0], ["bookw", 4.2, -5.5, 0], ["bookw", -8.2, -2, 90], ["bookw", -8.2, 1.6, 90], ["ltable", -3.6, -1, 0], ["ltable", 1.2, -1, 0], ["ltable", -3.6, 2.2, 0], ["counter", 6.2, .4, 270], ["rug", -1.2, 3.6, 0], ["plant", 7.4, 4.8, 0], ["lamp", 7.4, -4.6, 0]], [[7.1, .4, 90, "read", "mags"], [-3.6, -1.9, 180, "read", ""], [1.8, .1, 0, "read", ""]], [[1.2, 1.4, "STUDY", "library"], [4.9, .4, "TALK TO MAGS", "friend:mags"]]],
	casino = [[20, 15], "5a1226", "10:7d1830", [["slotm", -8.6, -5.6, 0], ["slotm", -7.2, -5.6, 0], ["slotm", -5.8, -5.6, 0], ["slotm", -4.4, -5.6, 0], ["slotm", -3.0, -5.6, 0], ["slotm", 9.3, 1.2, 270], ["slotm", 9.3, 2.6, 270], ["slotm", 9.3, 4.0, 270], ["pillar", -2.6, -1.8, 0], ["pillar", 4.2, 3.6, 0], ["pillar", -7.6, .8, 0], ["pillar", 4.4, -5.8, 0], ["rug", 1.6, 5.4, 0], ["roul", 1.6, -2.4, 0], ["bjt", -4.6, .8, 0], ["bjt", 6.6, .8, 0], ["bar", 7.6, -5.2, 0], ["cage", -9.4, 3, 90], ["plant", -9, 6.5, 0], ["plant", 9, 6.5, 0], ["chand", 0, 0, 0]], [[1.6, -3.9, 180, "idle", ""], [-4.6, -.4, 180, "idle", ""], [6.6, -.4, 180, "idle", ""], [2.9, -1.1, 330, "cheer", ""], [7.6, -6.2, 180, "idle", ""], [-1.6, 3.6, 200, "idle", "vinny"]], [[-6.5, -4.3, "SLOTS", "casino:slots"], [1.6, -.7, "ROULETTE", "casino:roulette"], [-4.6, 2.3, "BLACKJACK", "casino:blackjack"], [-7.8, 3, "THE CAGE", "cage"], [-1.6, 4.8, "TALK TO VINNY", "friend:vinny"]]],
	pub = [[12, 9], "4a2f28", "11:5e3a22", [["bar", 0, -3.0, 0], ["diner", -4.2, 1.2, 0], ["diner", 4.2, 1.2, 0], ["pool", -.2, 1.6, 0], ["poster", 0, -4.4, 0], ["lamp", 5.4, -3.8, 0]], [[0, -4.0, 180, "idle", "clerk"], [-4.9, 1.2, 270, "sit", ""], [1.8, -1.7, 0, "talk", ""], [2.6, -1.6, 60, "smoke", ""]], [[0, -1.6, "ORDER", "shop:pub"], [-.2, 3.0, "BET ON POOL", "poolbet"], [2.4, -.6, "PICK A FIGHT", "barfight"]]],
	club = [[14, 11], "2a1050", "12:4a2a8a", [["bar", -3.6, -4.2, 0], ["dj", 3.6, -4.4, 0], ["plant", -6.2, 4.4, 0]], [[3.6, -5.2, 180, "dance", ""], [1.0, .4, 40, "dance", ""], [2.4, 1.4, 200, "dance", ""], [-.4, 1.8, 120, "dance", ""], [3.8, -.4, 260, "dance", ""], [-3.6, -5.1, 180, "idle", "clerk"]], [[1.6, 2.8, "DANCE", "dance"]]],
	gym = [[12, 9], "3a3f55", "10:23263a", [["weights", -3.8, -2, 0], ["weights", -1.2, -2, 0], ["tread", 2.0, -2.4, 0], ["tread", 3.8, -2.4, 0], ["bagp", 4.6, 1.6, 0], ["poster", 0, -4.4, 0]], [[-1.2, -1.2, 180, "lift", ""], [3.8, -2.4, 0, "run", ""], [4.6, 2.8, 0, "guard", ""], [-5, 3, 120, "idle", "clerk"]], [[-3.8, -.4, "LIFT WEIGHTS", "train:strength"], [2.0, -.9, "TREADMILL", "train:fitness"], [3.4, 1.6, "HEAVY BAG", "train:brawling"]]],
	police = [[10, 8], "a9b4c6", "12:8d98b0", [["counter", 0, -1.6, 0], ["board", 0, -3.9, 0], ["bench", -3.8, 2, 90], ["bench", 3.8, 2, 270]], [[0, -2.5, 180, "idle", "okafor"], [-3.8, 2, 270, "sad", ""]], [[0, -.4, "TALK TO SGT. OKAFOR", "friend:okafor"], [2.2, -.6, "PAY OFF CAUTION", "caution"]]],
	hospital = [[14, 10], "e6f2f2", "12:cfe0e2", [["ward", -5, -3.4, 0], ["ward", -2, -3.4, 0], ["ward", 1, -3.4, 0], ["ward", 4, -3.4, 0], ["counter", 4.4, 1.6, 270], ["bench", -6.4, 2.2, 90]], [[-3.4, -2.6, 250, "talk", ""], [5.4, 1.6, 90, "type", ""], [-6.4, 2.2, 270, "sad", ""]], [[3.2, 1.6, "WORK YOUR SHIFT", "work:health"], [-1.4, 1.6, "GET PATCHED UP", "heal"]]],
	docks = [[18, 13], "6d7a8c", "2:9aa3b0", [["crate", -6, -4, 0], ["crate", -3.6, -4.2, 20], ["crate", -5, -1.8, 10], ["crate", 5, -4, 0], ["crate", 6.8, -2, 30], ["crate", 3, 3.6, 0]], [[-1, -2, 180, "lift", ""], [3, 0, 90, "phone", ""]], [[0, 1, "WORK YOUR SHIFT", "work:docks"]]],
	dealer = [[16, 10], "e4e9f0", "12:c4ccd8", [["deskpc", 5.4, -2.6, 0], ["plant", 7.2, -4.2, 0], ["plant", -7.2, -4.2, 0]], [[5.4, -3.5, 180, "type", "clerk"]], [[5.4, -1.2, "BUY A CAR", "cars"]]]}

const SHOPS := { # place -> [set, wall override, points]
	chippy = ["eatery", "bfe6e2", [[0, -.9, "ORDER FOOD", "shop:chippy"], [2.6, -1.0, "WORK YOUR SHIFT", "work:kitchen"]]], cafe = ["eatery", "e2c7a4", [[0, -.9, "ORDER", "shop:cafe"], [2.6, -1, "BUSINESS", "biz:cafe"]]], kebab = ["eatery", "ffd9b0", [[0, -.9, "ORDER FOOD", "shop:kebab"], [2.6, -1, "BUSINESS", "biz:kebab"]]],
	offie = ["counter", "f3d9d9", [[0, -.4, "BUY DRINKS", "shop:offie"]]], hardware = ["counter", "cfe3cf", [[0, -.4, "BUY TOOLS", "shop:hardware"]]], pawn = ["counter", "fff0c0", [[0, -.4, "SELL GOODS", "pawn"]]], vape = ["counter", "d9c4f0", [[0, -.4, "BUSINESS", "biz:vape"]]], launderette = ["counter", "cfe0ff", [[0, -.4, "BUSINESS", "biz:launderette"], [2.4, 1, "WASH CLOTHES", "wash"]]],
	barber = ["counter", "ffd6d6", [[0, -.4, "HAIR & BEARD", "style:hair"], [2.4, 1, "BUSINESS", "biz:barber"]]], clothes = ["counter", "f0e2f4", [[0, -.4, "NEW OUTFIT", "style:clothes"]]], furniture = ["counter", "ffe6cf", [[0, -.4, "ABOUT FURNITURE", "furnhelp"]]],
	estate = ["office", "dcebdc", [[-2.4, .2, "HOMES FOR SALE", "estate"], [2.4, .2, "TALK TO TOBIAS", "friend:tobias"], [0, 2, "MY PORTFOLIO", "portfolio"]]], bank = ["office", "d4dcf2", [[-2.4, .2, "BANKING", "bank"], [2.4, .2, "BUSINESSES FOR SALE", "bizlist"]]], jobs = ["office", "d0ecea", [[-2.4, .2, "FIND A JOB", "jobs"]]],
	law = ["office", "ddd0c2", [[-2.4, .2, "WORK YOUR SHIFT", "work:law"]]], tech = ["office", "23264a", [[-2.4, .2, "WORK YOUR SHIFT", "work:tech"]]]}

var pts := []       # {pos, label, act, r}
var folk := {}      # role -> Human
var size := Vector2(6, 6)
var key := ""
var body: StaticBody3D
var spawn := Vector3.ZERO
var people := []
var layout := []

static func has(k: String) -> bool: return SETS.has(k) or SHOPS.has(k)

func build(k: String, tier := 0, lay := [], burgle := false, who := -1) -> void:
	key = k; body = StaticBody3D.new(); body.collision_layer = 1; add_child(body)
	var wall := "e8e8e8"; var fl := "12:cccccc"; var fur := []; var ppl := []; var points := []
	if k == "home":
		size = Vector2(HOME[tier][0], HOME[tier][1]); wall = HOMEC[tier][0]; fl = HOMEC[tier][1]
		layout = (lay if lay.size() > 0 else DEF[tier]).duplicate(true)
		for f in layout: fur.append(f)
	else:
		var st: Array = SETS[SHOPS[k][0]] if SHOPS.has(k) else SETS[k]; size = Vector2(st[0][0], st[0][1]); wall = st[1]; fl = st[2]; fur = st[3].duplicate(); ppl = st[4]; points = st[5].duplicate()
		if SHOPS.has(k): wall = SHOPS[k][1]; points = SHOPS[k][2].duplicate()
	var w := size.x; var d := size.y; var h := 3.0 if k == "home" else 3.8
	var f := MK.new(); var g := MK.new(); var t := MK.new(); var wc := Color(wall); var fs := fl.split(":")
	g.kind = int(fs[0]); g.noline = 1; g.quad(Vector3(-w / 2, 0, d / 2), Vector3(w / 2, 0, d / 2), Vector3(w / 2, 0, -d / 2), Vector3(-w / 2, 0, -d / 2), Color(fs[1]))
	var wq := func(a: Vector3, b: Vector3) -> void:
		var L := a.distance_to(b); f.kind = .5; f.noline = L; f.quad(a, b, b + Vector3(0, h, 0), a + Vector3(0, h, 0), wc, [Vector2(0, 0), Vector2(L, 0), Vector2(L, h), Vector2(0, h)])
	wq.call(Vector3(-w / 2, 0, -d / 2), Vector3(w / 2, 0, -d / 2)); wq.call(Vector3(w / 2, 0, -d / 2), Vector3(w / 2, 0, d / 2)); wq.call(Vector3(w / 2, 0, d / 2), Vector3(-w / 2, 0, d / 2)); wq.call(Vector3(-w / 2, 0, d / 2), Vector3(-w / 2, 0, -d / 2))
	# skirting, windows, front door (thin, so they read from inside)
	t.box(Vector3(0, .09, -d / 2 + .03), Vector3(w, .18, .05), wc.darkened(.35))
	var night := G.is_night()
	if k == "home":
		for x in [-w * .28, w * .05]:
			t.kind = 0; t.box(Vector3(x, 1.75, -d / 2 + .04), Vector3(1.5, 1.35, .06), Color("f4f1ea")); t.kind = 5; t.box(Vector3(x, 1.75, -d / 2 + .06), Vector3(1.32, 1.17, .05), Color("23307a") if night else Color("6fa8d8").darkened(.25)); t.kind = 0
			for q in 5: t.box(Vector3(x - .54 + q * .27, 1.28 + (q * 37 % 5) * .035, -d / 2 + .09), Vector3(.25, .22 + (q * 53 % 4) * .08, .02), Color("141a44") if night else Color("7a5a5a")) # rooftops outside
			t.box(Vector3(x, 1.75, -d / 2 + .1), Vector3(.05, 1.2, .02), Color("f4f1ea")); 
			for s: float in [-1.0, 1.0]: t.box(Vector3(x + s * .86, 1.7, -d / 2 + .1), Vector3(.28, 1.6, .06), Color("8c4a5a") if tier < 2 else Color("3f6f8f"))
		if tier == 0: # damp and peeling paint: rent well spent
			for q in 7: t.box(Vector3(w / 2 - .5 - q * .17, 2.86 - (q % 3) * .06, -d / 2 + .012), Vector3(.2, .3 - q * .02, .01), Color("4f5a42"))
	t.kind = 0
	for q in [[Vector3(0, 1.5, -d / 2 - .1), Vector3(w, 5, .2)], [Vector3(0, 1.5, d / 2 + .1), Vector3(w, 5, .2)], [Vector3(-w / 2 - .1, 1.5, 0), Vector3(.2, 5, d)], [Vector3(w / 2 + .1, 1.5, 0), Vector3(.2, 5, d)], [Vector3(0, -.1, 0), Vector3(w, .2, d)]]: _col(q[0], q[1])
	t.box(Vector3(0, .02, d / 2 - .5), Vector3(1.4, .03, .8), Color("ff4f5e")); t.box(Vector3(0, .025, d / 2 - .5), Vector3(1.1, .035, .55), Color("ffe11a"))
	for it in fur: _put(t, it)
	var am := ArrayMesh.new(); g.surface(am, Mats.named("ground")); f.surface(am, Mats.named("facade")); t.surface(am, Mats.toon(0.0045)); var mi := MeshInstance3D.new(); mi.mesh = am; add_child(mi)
	spawn = Vector3(0, 0, d / 2 - 1.2); pts.append({pos = Vector3(0, 0, d / 2 - .6), label = "LEAVE", act = "exit", r = 1.0})
	for p in points: pts.append({pos = Vector3(p[0], 0, p[1]), label = p[2], act = p[3], r = 1.5})
	var r := RandomNumberGenerator.new(); r.seed = hash(k)
	for p in ppl:
		var lk: Dictionary = DB.FRIENDS[p[4]].look if DB.FRIENDS.has(p[4]) else Look.random(r); var full := Look.default(); full.merge(lk, true)
		if k == "costless" and p[4] == "" and p[3] == "scan": full.top = 11; full.top_col = 9; full.top_col2 = 7
		if p[4] != "" and DB.FRIENDS.has(p[4]): full = friend_look(p[4])
		var hm := Human.make(full, 0 if p[4] != "" else 1); add_child(hm); hm.position = Vector3(p[0], 0, p[1]); hm.rotation.y = deg_to_rad(p[2]); hm.play(p[3]); hm.ap.seek(r.randf() * 2.0); people.append(hm)
		if p[4] != "": folk[p[4]] = hm
		if p[3] == "scan" or p[3] == "idle": _col(hm.position + Vector3(0, .9, 0), Vector3(.5, 1.8, .5))
	if burgle: _loot(tier, r)

## Free places against the walls and between things, for looking round.
func nooks(r: RandomNumberGenerator) -> Array:
	var o := []
	for i in 60:
		var c := Vector3(r.randf_range(-size.x * .5 + .7, size.x * .5 - .7), 0, r.randf_range(-size.y * .5 + .8, size.y * .5 - 1.6))
		if o.all(func(q): return q.distance_to(c) > 2.0) and c.distance_to(spawn) > 1.8: o.append(c)
	return o
static func friend_look(k: String) -> Dictionary: var l := Look.default(); l.detail = 0; l.top_col2 = 7; l.merge(DB.FRIENDS[k].look, true); return l

func _loot(tier: int, _r: RandomNumberGenerator) -> void:
	pts = pts.filter(func(p): return p.act == "exit"); var n := 3 + mini(tier, 3); var cand := []
	for i in 40: cand.append(Vector3(randf_range(-size.x / 2 + .8, size.x / 2 - .8), 0, randf_range(-size.y / 2 + .9, size.y / 2 - 1.8)))
	for c in cand:
		if n <= 0: break
		var ok := true
		for p in pts: if p.pos.distance_to(c) < 1.7: ok = false
		if not ok: continue
		n -= 1; var it: String = DB.HOUSE_LOOT[tier].pick_random(); var m := MK.new(); m.box(Vector3(0, .25, 0), Vector3(.5, .5, .4), Color("7a5a42")); m.kind = 5; m.box(Vector3(0, .62, 0), Vector3(.18, .18, .18), Color("ffe11a")); var mi := MeshInstance3D.new(); mi.mesh = m.commit(Mats.toon(0.0045)); mi.position = c; add_child(mi)
		pts.append({pos = c, label = "TAKE " + (DB.LOOT[it][0] as String).to_upper(), act = "loot:" + it, r = 1.3, node = mi})

func _col(p: Vector3, s: Vector3, rot := 0.0) -> void:
	var c := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = s; c.shape = b; c.position = p; c.rotation.y = rot; body.add_child(c)

const USE := {energy = ["SLEEP", "sleep"], fun = ["RELAX", "relax"], hygiene = ["WASH", "washself"], cook = ["COOK", "cook"], study = ["STUDY", "homestudy"], gym = ["WORK OUT", "homegym"], safe = ["SAFE", "safe"]}
func _put(t: MK, it: Array) -> void:
	var k: String = it[0]; var rot := deg_to_rad(it[3]); t.xf = Transform3D(Basis(Vector3.UP, rot), Vector3(it[1], 0, it[2])); furn(t, k); t.xf = Transform3D.IDENTITY; t.kind = 0; t.noline = 0
	var s := foot(k)
	if k not in ["rug", "poster", "board", "noticeb", "chand"]: _col(Vector3(it[1], .5, it[2]), Vector3(s.x, 1.0, s.y), rot)
	if key == "home" and DB.FURN.has(k) and USE.has(DB.FURN[k][4]): var u: Array = USE[DB.FURN[k][4]]; pts.append({pos = Vector3(it[1], 0, it[2]), label = u[0] + (" (" + DB.FURN[k][0] + ")" if u[0] in ["RELAX", "STUDY"] else ""), act = u[1] + ":" + k, r = maxf(s.x, s.y) * .5 + .9})
static func foot(k: String) -> Vector2:
	if DB.FURN.has(k): return Vector2(DB.FURN[k][2], DB.FURN[k][3])
	return {aisle = Vector2(1.2, 6), fridge = Vector2(2.6, .8), till = Vector2(1.1, 2.0), stand = Vector2(1.2, 1.2), counter = Vector2(3.6, .8), shelfr = Vector2(2.6, .5), fryer = Vector2(2.2, .8), diner = Vector2(1.4, .9), deskpc = Vector2(1.8, .9), lectern = Vector2(.7, .5), pupil = Vector2(1.3, .6), bookw = Vector2(3.2, .5), ltable = Vector2(2.4, 1.1), slotm = Vector2(.9, .8), roul = Vector2(2.8, 1.5), bjt = Vector2(2.4, 1.3), bar = Vector2(5, .8), cage = Vector2(3, .5), dj = Vector2(2.4, .8), pillar = Vector2(.6, .6), tread = Vector2(.8, 1.9), bagp = Vector2(.5, .5), bench = Vector2(2, .5), ward = Vector2(1.1, 2.1), crate = Vector2(1.7, 1.7)}.get(k, Vector2(.6, .6))

static func furn(t: MK, k: String) -> void:
	var W := Color("9a6a42"); var dk := Color("1a1c2c"); var wh := Color("f4f1ea"); t.kind = 0; t.noline = 0
	var bed := func(w: float, a: String, b: String, head: float) -> void:
		t.box(Vector3(0, .22, 0), Vector3(w, .3, 2.05), W); t.box(Vector3(0, .46, .05), Vector3(w - .06, .22, 1.95), wh); t.box(Vector3(0, .53, .35), Vector3(w + .02, .18, 1.35), Color(a)); t.box(Vector3(0, .62, -.28), Vector3(w + .03, .06, .26), Color(b)); t.box(Vector3(0, head * .5, -1.02), Vector3(w + .08, head, .08), W.darkened(.2))
		for s in ([0.0] if w < 1.3 else [-w * .24, w * .24]): t.box(Vector3(s, .64, -.72), Vector3(.62, .14, .36), wh, Vector2(.85, .8))
	match k:
		"bed1": bed.call(1.0, "5d6a8a", "ff4f5e", .8)
		"bed2": bed.call(1.6, "19808a", "ffe11a", 1.1)
		"bed3": bed.call(2.0, "6b2350", "f7f1e3", 1.5)
		"sofa", "sofa2":
			var w := 1.85 if k == "sofa" else 2.55; var c := Color("7a5a42") if k == "sofa" else Color("2f5f7f"); t.box(Vector3(0, .24, 0), Vector3(w, .36, .85), c); t.box(Vector3(0, .62, .34), Vector3(w, .62, .2), c.lightened(.08), Vector2(.98, .7))
			for s: float in [-1.0, 1.0]: t.box(Vector3(s * (w * .5 - .09), .46, 0), Vector3(.18, .34, .85), c.darkened(.12)); t.box(Vector3(s * w * .23, .47, -.06), Vector3(w * .42, .14, .66), c.lightened(.14))
			if k == "sofa2": t.box(Vector3(-w * .5 + .42, .24, -.75), Vector3(.84, .36, .75), c); t.box(Vector3(-w * .5 + .42, .47, -.75), Vector3(.78, .14, .7), c.lightened(.14))
			t.box(Vector3(w * .3, .66, .12), Vector3(.34, .34, .12), Color("ffe11a"))
		"tv1": t.box(Vector3(0, .25, 0), Vector3(1.2, .5, .42), W); t.box(Vector3(0, .82, 0), Vector3(.86, .62, .42), dk); t.kind = 5; t.box(Vector3(-.06, .83, .22), Vector3(.62, .46, .02), Color("3f7fb0"))
		"tv2": t.box(Vector3(0, .18, 0), Vector3(2.1, .34, .42), dk); t.box(Vector3(0, 1.12, -.05), Vector3(1.95, 1.12, .06), dk); t.kind = 5; t.box(Vector3(0, 1.12, -.01), Vector3(1.86, 1.03, .02), Color("2f7fb0")); t.box(Vector3(-.4, .92, .004), Vector3(.7, .5, .02), Color("b0405a"))
		"console": t.box(Vector3(0, .5, 0), Vector3(.75, 1.0, .75), Color("ff4f5e")); t.box(Vector3(0, 1.4, -.12), Vector3(.75, .8, .5), Color("2a3560")); t.kind = 5; t.box(Vector3(0, 1.38, .14), Vector3(.58, .5, .03), Color("19a08a")); t.box(Vector3(0, 1.88, 0), Vector3(.75, .2, .5), Color("c9a020"))
		"desk", "deskpc", "pupil":
			var w := 1.4 if k == "desk" else (1.8 if k == "deskpc" else 1.2); t.box(Vector3(0, .74, 0), Vector3(w, .06, .75 if k != "pupil" else .5), W.lightened(.15))
			for s: float in [-1.0, 1.0]: t.box(Vector3(s * (w * .5 - .05), .36, 0), Vector3(.06, .72, .6 if k != "pupil" else .4), dk)
			if k == "desk": t.box(Vector3(0, .79, 0), Vector3(.42, .02, .28), dk); t.kind = 5; t.box(Vector3(0, .93, -.15), Vector3(.42, .27, .02), Color("4f9fd0"))
			elif k == "deskpc": t.box(Vector3(.4, 1.05, .1), Vector3(.7, .42, .04), dk); t.box(Vector3(.4, .82, .1), Vector3(.08, .12, .06), dk); t.kind = 5; t.box(Vector3(.4, 1.05, .07), Vector3(.62, .35, .02), Color("4f9fd0")); t.kind = 0; t.box(Vector3(-.5, .80, 0), Vector3(.3, .05, .4), wh)
			else: t.box(Vector3(0, .79, 0), Vector3(.3, .03, .22), wh); t.box(Vector3(0, .44, .62), Vector3(.4, .05, .4), Color("ff8a3c")); t.box(Vector3(0, .7, .82), Vector3(.4, .4, .05), Color("ff8a3c"))
		"shelf", "bookw", "shelfr":
			var w: float = {shelf = 1.2, bookw = 3.2, shelfr = 2.6}[k]; var h := 1.9 if k != "bookw" else 2.9; var n := 4 if k != "bookw" else 6; var c := W if k != "shelfr" else Color("cfd6e4"); t.box(Vector3(0, h * .5, -.16), Vector3(w, h, .05), c.darkened(.25))
			for i in n + 1: t.box(Vector3(0, .04 + i * (h - .06) / n, 0), Vector3(w, .05, .36), c)
			for s: float in [-1.0, 1.0]: t.box(Vector3(s * w * .5, h * .5, 0), Vector3(.05, h, .36), c)
			var pal := ["ff4f5e", "19808a", "ffe11a", "3f63c9", "f4f1ea", "6b2350", "2d8f5a", "ff8a3c"]; t.noline = 1.0; var q := 0; var st := .13 if k != "shelfr" else .24
			for i in n:
				var x := -w * .5 + .1
				while x < w * .5 - .1:
					q += 1; var bh := (.24 + (q * 7 % 5) * .03) if k != "shelfr" else .26
					if q * 13 % 11 != 0: t.box(Vector3(x, .07 + i * (h - .06) / n + bh * .5, .02), Vector3(st * .82, bh, .22), Color(pal[q * 5 % 8]))
					x += st
		"kitchen", "kitchen2":
			var w := 2.4 if k == "kitchen" else 3.4; var c := Color("b9b3a0") if k == "kitchen" else Color("23406a"); t.box(Vector3(0, .43, 0), Vector3(w, .86, .62), c); t.box(Vector3(0, .89, 0), Vector3(w + .04, .06, .66), dk if k != "kitchen" else Color("7d6a55")); t.box(Vector3(0, 1.85, -.12), Vector3(w, .65, .36), c.lightened(.08))
			for i in int(w / .6): t.box(Vector3(-w * .5 + .3 + i * .6, .45, .32), Vector3(.54, .74, .02), c.lightened(.12)); t.box(Vector3(-w * .5 + .5 + i * .6, .62, .34), Vector3(.03, .14, .02), wh)
			t.box(Vector3(w * .25, .93, 0), Vector3(.56, .02, .5), Color("23252f")); t.kind = 5; t.cyl(Vector3(w * .25 - .12, .945, .08), Vector3(w * .25 - .12, .95, .08), .09, .09, 10, Color("c0451a")); t.kind = 0; t.box(Vector3(-w * .25, .93, .02), Vector3(.5, .03, .4), Color("cfd6e4")); t.box(Vector3(w * .5 + .32, .9, 0), Vector3(.6, 1.8, .62), wh if k == "kitchen" else Color("cfd6e4"))
		"shower": t.box(Vector3(0, .06, 0), Vector3(1, .12, 1), wh); t.box(Vector3(0, 1.1, -.48), Vector3(1, 2.1, .04), Color("bfe3ea")); t.box(Vector3(-.48, 1.1, 0), Vector3(.04, 2.1, 1), Color("9fd0dc")); t.cyl(Vector3(.2, 1.0, -.42), Vector3(.2, 2.0, -.42), .02, .02, 6, Color("8d929f")); t.box(Vector3(.2, 2.0, -.3), Vector3(.2, .04, .2), Color("8d929f"))
		"bath": t.box(Vector3(0, .36, 0), Vector3(1.7, .52, .8), wh, Vector2(1.06, 1.06)); t.box(Vector3(0, .60, 0), Vector3(1.5, .06, .62), Color("8fd6e4")); t.cyl(Vector3(.75, .6, 0), Vector3(.75, .95, 0), .03, .03, 6, Color("c9a020"))
		"weights": t.box(Vector3(0, .42, .2), Vector3(.4, .1, 1.3), Color("b3202f")); t.box(Vector3(0, .2, .2), Vector3(.1, .4, 1.1), dk); t.cyl(Vector3(-.8, 1.05, -.35), Vector3(.8, 1.05, -.35), .02, .02, 6, Color("cfd6e4"))
		"plant": t.cyl(Vector3(0, 0, 0), Vector3(0, .35, 0), .16, .22, 8, Color("b5684a")); t.ball(Vector3(0, .75, 0), Vector3(.34, .42, .34), Color("3f8a50"), 7, 5); t.ball(Vector3(.12, 1.05, .05), Vector3(.24, .3, .24), Color("57a05a"), 7, 5)
		"lamp": t.cyl(Vector3(0, 0, 0), Vector3(0, .04, 0), .18, .18, 10, dk); t.cyl(Vector3(0, .04, 0), Vector3(0, 1.4, 0), .02, .02, 5, dk); t.kind = 5; t.cyl(Vector3(0, 1.35, 0), Vector3(0, 1.7, 0), .22, .14, 10, Color("c98a3a"))
		"rug": t.box(Vector3(0, .012, 0), Vector3(2.4, .02, 1.6), Color("b0405a")); t.box(Vector3(0, .02, 0), Vector3(2.1, .02, 1.3), Color("ffd9a0")); t.box(Vector3(0, .028, 0), Vector3(1.8, .02, 1.0), Color("2f5f7f"))
		"table", "ltable", "diner":
			var w := 1.6 if k == "table" else (2.4 if k == "ltable" else 1.0); t.box(Vector3(0, .74, 0), Vector3(w, .07, .9), W.lightened(.05 if k != "diner" else .5)); t.box(Vector3(0, .36, 0), Vector3(w * .5, .72, .12), dk)
			for s: float in [-1.0, 1.0]: t.box(Vector3(0, .42, s * .85) if k != "diner" else Vector3(s * .85, .42, 0), Vector3(w * .7, .07, .38) if k != "diner" else Vector3(.45, .07, .8), Color("ff4f5e") if k == "diner" else W); t.box(Vector3(0, .2, s * .85) if k != "diner" else Vector3(s * .85, .2, 0), Vector3(.3, .4, .2), dk)
			if k == "ltable": t.box(Vector3(-.5, .80, .1), Vector3(.36, .05, .26), Color("3f63c9")); t.box(Vector3(.3, .80, -.15), Vector3(.3, .09, .24), Color("ff4f5e")); t.cyl(Vector3(0, .77, 0), Vector3(0, 1.1, 0), .02, .02, 5, Color("c9a020")); t.kind = 5; t.box(Vector3(0, 1.14, 0), Vector3(.4, .1, .18), Color("3f9a5a"))
		"poster": t.kind = 5; t.cyl(Vector3(-.5, 2.1, .05), Vector3(.5, 2.35, .05), .035, .035, 6, Color("d02f6a")); t.cyl(Vector3(-.35, 1.9, .05), Vector3(.6, 2.12, .05), .035, .035, 6, Color("19a0b0"))
		"pool": t.box(Vector3(0, .68, 0), Vector3(2.4, .26, 1.35), W.darkened(.2)); t.box(Vector3(0, .82, 0), Vector3(2.15, .02, 1.1), Color("1f8a5a")); for i in 7: t.ball(Vector3(.4 + (i % 3) * .11, .87, -.15 + int(i / 3) * .12), Vector3.ONE * .045, Color(["ffe11a", "ff4f5e", "f4f1ea", "3f63c9"][i % 4]), 6, 4)
		"safe": t.box(Vector3(0, .35, 0), Vector3(.65, .7, .65), Color("4c5160")); t.cyl(Vector3(0, .38, .32), Vector3(0, .38, .37), .11, .11, 10, Color("cfd6e4"))
		"aisle":
			t.box(Vector3(0, .9, 0), Vector3(.12, 1.8, 6), Color("cfd6e4")); var pal := ["ff4f5e", "19a0a8", "ffe11a", "3f63c9", "ff8a3c", "8fc63f", "ff9ecb"]
			for s: float in [-1.0, 1.0]:
				for i in 4:
					t.noline = 0.0; t.box(Vector3(s * .32, .08 + i * .46, 0), Vector3(.52, .05, 6), wh); t.noline = 1.0
					for j in 14: t.box(Vector3(s * .33, .25 + i * .46, -2.75 + j * .42), Vector3(.36, .28 + (j * 3 + i) % 3 * .03, .34), Color(pal[(j / 3 + i * 2 + int(s)) % 7]))
		"fridge": t.box(Vector3(0, 1.0, -.1), Vector3(2.6, 2.0, .6), wh); t.kind = 5; t.box(Vector3(0, 1.05, .21), Vector3(2.4, 1.6, .02), Color("7fb8c8")); t.kind = 0; t.noline = 1.0; for i in 24: t.box(Vector3(-1.08 + (i % 8) * .31, .45 + int(i / 8) * .52, .24), Vector3(.2, .34, .04), Color(["f4f1ea", "3f63c9", "8fc63f", "ff4f5e"][i * 5 % 4]))
		"till": t.box(Vector3(0, .45, 0), Vector3(.75, .9, 2.0), Color("ff4f5e")); t.box(Vector3(0, .92, 0), Vector3(.78, .06, 2.02), dk); t.box(Vector3(.2, 1.05, -.86), Vector3(.3, .2, .06), dk); t.kind = 5; t.box(Vector3(.2, 1.05, -.90), Vector3(.25, .15, .02), Color("4f9fd0")); t.kind = 0; t.cyl(Vector3(-.3, .9, .9), Vector3(-.3, 2.1, .9), .03, .03, 6, Color("8d929f")); t.kind = 5; t.box(Vector3(-.3, 2.2, .9), Vector3(.34, .3, .1), Color("c9a020"))
		"stand": t.box(Vector3(0, .35, 0), Vector3(1.1, .7, 1.1), Color("2d6f5a")); for i in 16: t.ball(Vector3(-.36 + (i % 4) * .24, .78, -.36 + int(i / 4) * .24), Vector3.ONE * .11, Color(["ff8a3c", "ff4f5e", "8fc63f", "ffe11a"][int(i / 4)]), 6, 4)
		"counter", "bar":
			var w := 3.6 if k == "counter" else 5.0; t.box(Vector3(0, .5, 0), Vector3(w, 1.0, .7), W.darkened(.15) if k == "bar" else Color("3f5f7f")); t.box(Vector3(0, 1.03, 0), Vector3(w + .1, .07, .82), dk if k == "counter" else W.lightened(.2))
			if k == "counter": t.box(Vector3(w * .3, 1.2, 0), Vector3(.4, .26, .36), dk)
		"fryer": t.box(Vector3(0, .5, 0), Vector3(2.2, 1.0, .7), Color("cfd6e4")); t.box(Vector3(0, 1.02, 0), Vector3(1.9, .03, .5), Color("c98a2a")); t.box(Vector3(0, 2.3, 0), Vector3(2.2, .5, .7), Color("aeb6c8"), Vector2(.7, .7))
		"board": t.box(Vector3(0, 1.9, .06), Vector3(4.2, 1.5, .06), W); t.box(Vector3(0, 1.9, .09), Vector3(4.0, 1.32, .05), Color("23503f")); for i in 5: t.box(Vector3(-1.2 + (i % 2) * .4, 2.3 - i * .2, .12), Vector3(1.2 + (i * 7 % 3) * .4, .04, .01), wh)
		"noticeb": t.box(Vector3(0, 1.8, .1), Vector3(2.6, 1.5, .06), W); t.box(Vector3(0, 1.8, .13), Vector3(2.4, 1.3, .05), Color("c99a5a")); for i in 8: t.box(Vector3(-.9 + (i % 4) * .6, 2.1 - int(i / 4) * .6, .17), Vector3(.4, .48, .01), Color(["f4f1ea", "ffe11a", "ff9ecb"][i % 3]))
		"lectern": t.box(Vector3(0, .55, 0), Vector3(.55, 1.1, .4), W.darkened(.1)); t.box(Vector3(0, 1.14, 0), Vector3(.65, .05, .5), W)
		"slotm": var c := Color(["c4203c", "3f2f9a"][int(absf(t.xf.origin.x) * 10) % 2]); t.box(Vector3(0, .55, 0), Vector3(.8, 1.1, .7), c); t.box(Vector3(0, 1.45, -.08), Vector3(.8, .75, .5), c.lightened(.1)); t.kind = 5; t.box(Vector3(0, 1.45, .18), Vector3(.62, .42, .02), Color("c9a86a")); t.box(Vector3(0, 1.95, -.05), Vector3(.8, .24, .5), Color("c99a20")); for i in 3: t.kind = 0; t.box(Vector3(-.19 + i * .19, 1.45, .2), Vector3(.15, .3, .02), Color(["ff4f5e", "19808a", "3f63c9"][i]))
		"roul", "bjt":
			var w := 2.8 if k == "roul" else 2.4; t.box(Vector3(0, .42, 0), Vector3(w * .6, .84, .5), W.darkened(.35)); t.box(Vector3(0, .88, 0), Vector3(w, .1, 1.35), W.darkened(.1)); t.box(Vector3(0, .94, 0), Vector3(w - .16, .03, 1.2), Color("1f7a4a"))
			if k == "roul": t.cyl(Vector3(-.8, .94, 0), Vector3(-.8, 1.06, 0), .5, .46, 18, Color("7a4a22")); t.cyl(Vector3(-.8, 1.06, 0), Vector3(-.8, 1.07, 0), .4, .4, 18, Color("b3202f"))
			else: for i in 4: t.box(Vector3(-.5 + i * .28, .965, .1), Vector3(.18, .01, .26), wh)
		"cage": t.box(Vector3(0, .5, 0), Vector3(3, 1.0, .5), W.darkened(.3)); for i in 16: t.box(Vector3(-1.45 + i * .19, 1.7, 0), Vector3(.03, 1.4, .03), Color("c9a020"))
		"pillar": t.cyl(Vector3(0, 0, 0), Vector3(0, .35, 0), .34, .28, 10, Color("c9a020")); t.cyl(Vector3(0, .35, 0), Vector3(0, 3.5, 0), .2, .2, 10, Color("2a0a1c")); t.cyl(Vector3(0, 3.45, 0), Vector3(0, 3.8, 0), .28, .4, 10, Color("c9a020")); t.kind = 5; t.cyl(Vector3(0, 1.9, 0), Vector3(0, 2.0, 0), .23, .23, 10, Color("d02f6a")); t.cyl(Vector3(0, 2.2, 0), Vector3(0, 2.25, 0), .23, .23, 10, Color("19a0b0"))
		"chand": t.kind = 5; for i in 12: t.ball(Vector3(cos(i * TAU / 12) * 1.2, 3.5, sin(i * TAU / 12) * 1.2), Vector3.ONE * .09, Color("c9a060"), 5, 3)
		"dj": t.box(Vector3(0, .55, 0), Vector3(2.4, 1.1, .7), dk); t.kind = 5; for i in 9: t.box(Vector3(-1.0 + i * .25, .3 + (i * 5 % 4) * .1, .36), Vector3(.16, .3 + (i * 7 % 4) * .15, .02), Color(["d02f6a", "19a0b0", "c9a020"][i % 3]))
		"tread": t.box(Vector3(0, .12, 0), Vector3(.7, .2, 1.8), dk); t.box(Vector3(0, .75, -.8), Vector3(.08, 1.2, .08), Color("cfd6e4")); t.box(Vector3(0, 1.35, -.75), Vector3(.7, .3, .08), dk)
		"bagp": t.cyl(Vector3(0, .7, 0), Vector3(0, 1.9, 0), .22, .22, 12, Color("b3202f")); t.cyl(Vector3(0, 1.9, 0), Vector3(0, 3.7, 0), .015, .015, 4, dk)
		"bench": t.box(Vector3(0, .42, 0), Vector3(2, .08, .45), Color("5d6274")); t.box(Vector3(0, .2, 0), Vector3(1.7, .4, .1), dk)
		"ward": t.box(Vector3(0, .5, 0), Vector3(1.0, .14, 2.0), Color("cfd6e4")); t.box(Vector3(0, .62, .1), Vector3(.94, .14, 1.8), wh); t.box(Vector3(0, .68, .4), Vector3(.98, .1, 1.1), Color("7fc4cc")); t.box(Vector3(0, .72, -.7), Vector3(.6, .12, .34), wh); t.box(Vector3(.75, .5, -.8), Vector3(.4, 1.0, .4), wh)
		"crate": t.box(Vector3(0, .8, 0), Vector3(1.6, 1.6, 1.6), Color("b98f62")); t.box(Vector3(0, .8, 0), Vector3(1.66, .16, 1.66), Color("8a6440")); t.box(Vector3(0, 1.55, 0), Vector3(1.66, .14, 1.66), Color("8a6440"))
	t.kind = 0; t.noline = 0
