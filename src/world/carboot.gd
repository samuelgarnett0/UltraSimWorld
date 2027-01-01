class_name Carboot
extends Node3D
## The Sunday car boot in the middle of town: other people's attics on folding tables, eight till one. Buy low, haggle, sell it on,
## or pay for a pitch and put his own things out: paintings, plushies, and gear that isn't strictly his.
const OPEN := 8.0; const SHUT := 13.0; const AISLE := Vector2(-61.0, 16.0); const PITCH := 8.0
## who, sex, age, what sort of thing, their opening line, their answer to a cheeky offer
const WHO := [["MAUREEN", 1, .9, "attic", ["It was all Mother's. She kept everything.", "Have a rummage, love. Mind the wasps."], "Mother would turn in her urn. It's on the table there, actually. That's not for sale."], ["KEV", 0, .4, "tools", ["Everything works. If it doesn't, it did.", "That one's done two sheds and a marriage."], "Do I look like a charity, pal?"],
	["A LAD WITH NO RECEIPTS", 0, -1.0, "tech", ["Don't ask me about chargers.", "All legit. Mostly legit."], "I'd lose money on that. Well. I wouldn't. But I'd feel like I had."], ["BERYL", 1, .99, "books", ["I've read them all twice. Take three.", "That one's got a murder on page nine."], "Cheeky. I like cheeky. No, though."],
	["GRAHAM", 0, .6, "records", ["Mint. Played once, on a Sunday.", "You won't find that anywhere. Well, you might."], "You'd insult a first pressing like that? In front of the others?"], ["TASHA", 1, .1, "toys", ["They've grown out of all of it. Don't tell them it's here.", "Batteries not included, thank God."], "The kids are watching. Offer me something you're proud of."],
	["OLD DENZIL", 0, .99, "plants", ["Talk to them. Not in public.", "That one's a cutting off a cutting off my dad's."], "It's alive. You can't haggle over something that's alive."], ["JADE", 1, .1, "ex", ["It's all his. He's in Tenerife. With her.", "I don't even want the money. I want it gone."], "...Go on, he'd hate that."]]
const TEA := ["THE TEA TENT", 1, .6, "food", ["Bacon roll? You've got a bacon roll sort of face.", "Red sauce or brown? There is a right answer."], "I can't take a penny off, love. It's for the lifeboat."]
const MENU := [["Bacon roll, brown sauce", "baconroll", 3.5, "eat:34"], ["Mug of tea", "teago", 1.2, "eat:6"], ["Slice of lemon cake", "cakeslice", 1.5, "eat:14"], ["Cheese toastie", "toastie", 3.0, "eat:28"], ["Iced bun", "icedbun", 1.2, "eat:14"]]
## what's on each sort of table: [name, model, asking price, what you get]
const GOODS := {
	attic = [["Brass table lamp", "r:c_lamp", 9, "flip"], ["Vase, slightly loud", "r:vase", 6, "flip"], ["Box of old coins", "r:l_coins", 22, "flip"], ["Somebody's war medal", "r:l_medal", 30, "flip"], ["Silver teaspoons, a full set", "r:l_silver", 18, "flip"], ["Chess set, one pawn is a cork", "chess", 5, "xp:academics:25"], ["Tartan flask kettle", "kettle", 4, "flip"]],
	tools = [["Cordless drill", "r:l_drill", 16, "flip"], ["Toolbox, contents unknown", "toolbox", 14, "xp:burglary:30"], ["Crowbar", "crowbar", 8, "gear:crowbar"], ["Cricket bat, taped", "bat", 9, "gear:bat"], ["Tin of paint, blue probably", "paintt", 3, "xp:art:15"], ["Bike helmet", "helmet", 7, "inv:helmet"], ["Coil of rope", "rope", 4, "xp:fitness:25"]],
	tech = [["Games console, no box", "r:l_console", 38, "flip"], ["Headphones", "r:l_headphones", 14, "flip"], ["Camera, German", "r:l_camera", 35, "flip"], ["Tablet, one crack", "r:l_tablet", 32, "flip"], ["Speaker, far too loud", "r:l_speaker", 15, "flip"], ["Old laptop", "r:l_laptop", 45, "flip"], ["Power bank", "pbank", 6, "inv:pbank"]],
	books = [["The Long Tide, a thriller", "book1", 1.5, "xp:academics:35"], ["Teach Yourself Selling", "book3", 2, "xp:business:40"], ["Anatomy for Beginners", "book5", 3, "xp:medicine:40"], ["Charm and How to Fake It", "book2", 2, "xp:charisma:40"], ["Big Book of Locks", "book7", 4, "xp:burglary:40"], ["First edition? It says so", "book8", 12, "flip"], ["Jigsaw, 998 pieces", "jigsaw", 2, "flip"]],
	records = [["Box of records", "r:l_vinyl", 20, "flip"], ["Live at the Pavilion, 1974", "lp1", 8, "flip"], ["Sea Songs, signed", "lp2", 10, "flip"], ["Northern soul, no sleeve", "lp5", 5, "flip"], ["Pack of trading cards", "pack", 4, "cards"], ["Card album, half full", "cardalbum", 18, "flip"], ["Harmonica, used", "comb", 2, "xp:music:30"]],
	toys = [["Knitted gull", "gull", 3, "gift:gull_toy"], ["Bear, retired", "teddy", 3, "gift:bear_toy"], ["Tin robot, boxed", "robotb", 14, "flip"], ["Clockwork robot", "robot", 7, "flip"], ["Kite", "kite", 4, "flip"], ["Bag of marbles", "marbles", 1.5, "flip"], ["Jigsaw of a jigsaw", "jigsaw", 2, "flip"]],
	plants = [["Cactus, friendly", "r:cactus", 3, "furn:cactus"], ["Tray of seedlings", "herbal", 3, "flip"], ["Runner bean seeds", "seed", 1, "flip"], ["Box of his own veg", "vegbox", 5, "eat:30"], ["Pot of honey", "jam", 4, "flip"], ["Small fern", "r:plant_s", 5, "flip"]],
	ex = [["His watch", "r:l_watch", 24, "flip"], ["His trainers, boxed", "r:l_trainers", 14, "flip"], ["His good whisky", "r:l_whisky", 12, "flip"], ["His console. HIS console", "r:l_console", 15, "flip"], ["His drill, unused", "r:l_drill", 9, "flip"], ["Perfume that wasn't mine", "r:l_perfume", 6, "flip"], ["His telescope lens", "r:l_camera", 14, "flip"]]}
const LOOK_LINES := ["Found anything?", "I came for a lamp. I've got four chairs.", "Fifty pence? For that? ...Go on.", "It's cheaper after twelve.", "He said it worked. They all say it works.", "I'm only here for the bacon rolls."]
var w: World; var stalls := []; var folk := []; var yours := {}; var _t := 0.0; var _todo := []; var day := -1; var force := false; var snack := ""

static func aisle(d := Vector3.ZERO) -> Vector3: return Bend.at(Vector3(AISLE.x, 0, AISLE.y) + d)
func setup(ww: World) -> void: w = ww
static func due() -> bool: return G.weekday() == 6 and G.h() >= OPEN and G.h() < SHUT
func on() -> bool: return force or due()
static func said(p: float) -> String: return "£%d" % int(p) if absf(p - roundf(p)) < .01 else "£%.2f" % p

# ------------------------------------------------------------ setting up
func tick(dt: float, pp: Vector3) -> void:
	_t -= dt
	if not _todo.is_empty() and _t < .12: (_todo.pop_front() as Callable).call()
	if _t > 0.0: return
	_t = .5; var d := Vector2(pp.x - aisle().x, pp.z - aisle().z).length(); var want := on() and w.dn.rainy < .9
	if stalls.is_empty() and _todo.is_empty():
		if want and d < 72.0 and w.inside == null:
			_plan(); if int(G.s.flags.get("tip_boot", 0)) < 2: G.s.flags.tip_boot = int(G.s.flags.get("tip_boot", 0)) + 1; UI.pad.tip("There's a car boot sale on in the car park. Sundays, eight till one", 6.0)
	elif d > 92.0 or day != int(G.s.day) or (not on() and (d > 60.0 or not w.on_screen(Vector3(aisle().x, 1, pp.z)))): clear()
	elif want: _browse()
func clear() -> void:
	_todo.clear(); for q in folk: if is_instance_valid(q): w.peds.erase(q); q.queue_free()
	for s in stalls: s.n.queue_free()
	folk.clear(); stalls.clear(); yours = {}
func _plan() -> void:
	day = int(G.s.day); var r := RandomNumberGenerator.new(); r.seed = 7700 + day; var bays := []
	for q in w.parking.slots: # cars whose noses or tails point into the lane between the first two rows
		var p: Vector3 = q[0]; if p.z < -6.0 or p.z > 37.0: continue
		if absf(p.x + 66.5) < 1.0: bays.append([p.z, 1.0])
		elif absf(p.x + 55.3) < 1.0: bays.append([p.z, -1.0])
	for i in range(bays.size() - 1, 0, -1): var j := r.randi_range(0, i); var x = bays[i]; bays[i] = bays[j]; bays[j] = x
	var got := []; var who := range(WHO.size()); for i in range(7, 0, -1): var j := r.randi_range(0, i); var x: int = who[i]; who[i] = who[j]; who[j] = x
	var n: int = [6, 7, 8][G.settings.quality]
	for b in bays:
		if got.size() > n: break
		if got.any(func(g): return g[1] == b[1] and absf(g[0] - b[0]) < 3.6): continue
		got.append(b)
	for i in got.size():
		var s: float = got[i][1]; var at := Vector3(AISLE.x - 1.75 * s, 0, got[i][0]); var xf := Bend.stand(Transform3D(Basis(Vector3.UP, atan2(s, 0.0)), at)); at = xf.origin; at.y = Town.height(at.x, at.z); xf.origin = at # +Z faces the lane
		if i == got.size() - 1: yours = {xf = xf}; continue
		if i == 0: _todo.append(_stand.bind(TEA, xf, MENU.map(func(g): return {t = g[0], m = g[1], ask = g[2], get_ = g[3], worth = 0.0, tries = 9}))); continue
		var q: Array = WHO[who[i - 1]]; var stock := []; var pool: Array = (GOODS[q[3]] as Array).duplicate(); var rr := RandomNumberGenerator.new(); rr.seed = hash([day, q[0]])
		while stock.size() < 5: var g: Array = pool.pop_at(rr.randi() % pool.size()); stock.append({t = g[0], m = g[1], ask = snappedf(g[2] * rr.randf_range(.8, 1.35), .5), get_ = g[3], worth = snappedf(g[2] * [.25, .5, .7, .9, 1.2, 1.5, 1.9, 2.6, 4.5][mini(8, int(pow(rr.randf(), 1.25) * 9.0))], 1.0), tries = 0})
		_todo.append(_stand.bind(q, xf, stock.filter(func(x): return not gone(q[0], x.t))))
	for i in [2, 4, 6][G.settings.quality]: _todo.append(_shopper)
func gone(who: String, t: String) -> bool: return int(G.s.get("bootgone", {}).get(who + "/" + t, -1)) == day
static func table(col: Color) -> MeshInstance3D: ## a pasting table with a cloth over it
	var m := MK.new(); m.box(Vector3(0, .715, 0), Vector3(1.94, .03, .66), col); m.box(Vector3(0, .57, .325), Vector3(1.94, .30, .02), col.darkened(.10)); m.box(Vector3(-.965, .60, 0), Vector3(.02, .24, .66), col.darkened(.16)); m.box(Vector3(.965, .60, 0), Vector3(.02, .24, .66), col.darkened(.05))
	for x: float in [-.84, .84]: for z: float in [-.26, .26]: m.box(Vector3(x, .35, z), Vector3(.035, .70, .035), Color("8a929c"))
	var mi := MeshInstance3D.new(); mi.mesh = m.commit(Mats.toon(.004)); return mi
func put(n: Node3D, stock: Array) -> void: ## the things on the table, spread out, tallest at the back
	for c in n.get_children(): if c.has_meta("it"): c.queue_free()
	for i in stock.size():
		var b := Turn.build(stock[i].m); var bb := Turn.box(b); var k := minf(1.0, minf(.34 / maxf(bb.size.x, bb.size.z), .42 / bb.size.y)); n.add_child(b); b.set_meta("it", i); b.scale = Vector3.ONE * k; b.rotation.y = PI + (i * 1.7 - 3.0) * .12
		if bb.size.y < .05 and bb.size.x > .22: b.rotation.x = -.95; b.position = Vector3(-.76 + 1.52 * (i + .5) / maxf(1, stock.size()), .74 + bb.size.z * k * .42, -.04); continue # sleeves stand up to be looked at
		var c := bb.get_center() * k; b.position = Vector3(-.76 + 1.52 * (i + .5) / maxf(1, stock.size()), .732 - bb.position.y * k, -.08 if i % 2 else .10) - b.basis.orthonormalized() * Vector3(c.x, 0, c.z)
func _ped(l: Dictionary, at: Vector3, face_: Vector3, act := "idle") -> Ped:
	var q := Ped.make(w, l); w.add_child(q); w.peds.append(q); q.reset(); q.resident = true; q.state = "static"; q.fid = ""; q.nerve = .4; q.global_position = at; q.rotation.y = atan2(-face_.x, -face_.z); q.h.play(act); folk.append(q); return q
func _stand(q: Array, xf: Transform3D, stock: Array) -> void:
	var n := Node3D.new(); add_child(n); n.global_transform = xf; n.add_child(table(Color(["7fb4d8", "e6dcc4", "3f6f8f", "d9e4ec", "2f5f7a"][posmod(hash(q[0]), 5)]))); put(n, stock); _solid(n)
	if stalls.size() % 2 == 0: var cc: Array = [["d9e4ec", "3f7fa6"], ["f1ead8", "2f5f7a"], ["bfe0e6", "f1f4f6"], ["2f4f6f", "d9e4ec"]][(stalls.size() / 2) % 4]; n.add_child(canopy(Color(cc[0]), Color(cc[1])))
	var r := RandomNumberGenerator.new(); r.seed = hash(q[0]); var at := xf * Vector3(0, 0, -.72); at.y = Town.height(at.x, at.z); var p := _ped(Hung._like(r, q[1], q[2]), at, xf.basis.z, "foldarms" if hash(q[0]) % 2 else "idle")
	stalls.append({n = n, who = q, stock = stock, p = p, xf = xf})
static func canopy(a: Color, b: Color) -> MeshInstance3D: ## a pop-up tent, legs and all
	var m := MK.new(); var X := 1.32; var F := 1.02; var B := -1.22
	for x: float in [-X, X]: for z: float in [B, F]: m.box(Vector3(x, 1.05, z), Vector3(.04, 2.10, .04), Color("c9d2da")); m.box(Vector3(x, .015, z), Vector3(.12, .03, .12), Color("5d6876"))
	var mid := Vector3(0, 2.78, (F + B) * .5); var c := [Vector3(-X, 2.16, F), Vector3(X, 2.16, F), Vector3(X, 2.16, B), Vector3(-X, 2.16, B)]
	for i in 4:
		var p: Vector3 = c[i]; var q: Vector3 = c[(i + 1) % 4]; var o := ((p + q) * .5 - Vector3(mid.x, 2.16, mid.z)).normalized(); var col := a if i % 2 == 0 else b
		m.tri_out(p, q, mid, (o + Vector3.UP).normalized(), col); m.tri_out(p, q, mid - Vector3(0, .02, 0), -(o + Vector3.UP).normalized(), col.darkened(.28))
		var l := p - q; m.box((p + q) * .5 - Vector3(0, .09, 0), Vector3(absf(l.x) + .02, .20, absf(l.z) + .02), col.darkened(.06))
	var mi := MeshInstance3D.new(); mi.mesh = m.commit(Mats.toon(.004)); return mi
static func _solid(n: Node3D) -> void:
	var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0; var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(1.96, .74, .68); c.shape = s; c.position.y = .37; b.add_child(c); n.add_child(b)
func _shopper() -> void:
	if stalls.is_empty(): return
	var r := RandomNumberGenerator.new(); r.randomize(); var s: Dictionary = stalls[randi() % stalls.size()]; var x := randf_range(-.6, .6); var at: Vector3 = s.xf * Vector3(x, 0, .78); if folk.any(func(q): return is_instance_valid(q) and q.global_position.distance_to(at) < .8): return
	at.y = Town.height(at.x, at.z); var p := _ped(Look.random(r), at, -(s.xf as Transform3D).basis.z, "idle"); p.set_meta("shop", randf_range(5.0, 14.0))
func _browse() -> void: ## people move on to the next table when they've had a look
	for p in folk:
		if not is_instance_valid(p) or not p.has_meta("shop") or p.state != "static" or p == w.aim.on or w.talking == p.h: continue
		var left: float = p.get_meta("shop") - .5; p.set_meta("shop", left); if left > 0.0: continue
		var s: Dictionary = stalls[randi() % stalls.size()]; var at: Vector3 = s.xf * Vector3(randf_range(-.6, .6), 0, .78); p.set_meta("shop", randf_range(7.0, 18.0))
		if folk.any(func(q): return is_instance_valid(q) and q != p and q.global_position.distance_to(at) < .8) or at.distance_to(w.player.global_position) < 1.0: continue
		p.away = at; p.turn = -(s.xf as Transform3D).basis.z; p.state = "stroll"; p.st = 0.0
		if randf() < .25 and p.global_position.distance_to(w.player.global_position) < 8.0: p.bark([LOOK_LINES.pick_random()])

# ------------------------------------------------------------ what he can do there
func ctx(pp: Vector3) -> Array:
	if not on(): return []
	for i in stalls.size():
		var s: Dictionary = stalls[i]; var l: Vector3 = (s.xf as Transform3D).affine_inverse() * pp
		if absf(l.x) < 1.25 and l.z > .2 and l.z < 1.7 and is_instance_valid(s.p) and s.p.state == "static": return [["SEE WHAT'S ON THE TABLE", "boot", i, UI.ACID, "%s's stall" % (s.who[0] as String).capitalize()]]
	if not yours.is_empty() and (yours.xf as Transform3D).origin.distance_to(pp) < 2.4 and int(G.s.flags.get("pitched", -1)) != int(G.s.day): return [["PAY FOR THIS PITCH", "bootsell", null, UI.TEAL, "%s, and sell your own things" % said(PITCH)]]
	return []
static func eye(it: Dictionary) -> String: ## what he reckons it would really fetch, better the more he's sold
	if not (it.get_ as String) == "flip": return ""
	var b := G.lvl("business"); var v: float = it.worth
	if b >= 30: return "You'd get %s for that" % said(v)
	if b >= 12: return "Worth %s to %s, you reckon" % [said(snappedf(v * .75, 1.0)), said(snappedf(v * 1.35, 1.0))]
	if b >= 4: return "Worth more than that" if v > it.ask * 1.25 else ("Not worth it" if v < it.ask * .6 else "About right, you think")
	return "Could be worth something. Could be tat"
func buy(i: int) -> void:
	var S: Dictionary = stalls[i]; var who: Array = S.who; if S.stock.is_empty(): UI.toast("All sold.", UI.MUTE); return
	var s := Store.open((who[0] as String).capitalize(), who[4][0], UI.TEAL); var late: bool = G.h() > 12.0
	while true:
		var it := []; for q in S.stock: it.append({t = q.t, m = q.m, right = said(ask(q, late)), sub = _use(q), info = eye(q)})
		if it.is_empty(): break
		var j := await s.pick(it, {verb = "ASK ABOUT IT", leave = "MOVE ON", foot = "Cheaper after twelve" if not late else "Gone twelve: cheaper"}); if j < 0 or j >= S.stock.size(): break
		await _deal(S, S.stock[j], late)
		if snack != "": break
	s.shut()
	if snack != "": var m := snack; snack = ""; if UI.auto.is_empty(): await Bite.play(w, m)
	
static func ask(q: Dictionary, late: bool) -> float: return q.ask if int(q.tries) == 9 else maxf(.5, snappedf(q.ask * (.7 if late else 1.0), .5))
static func _use(q: Dictionary) -> String:
	var g: PackedStringArray = (q.get_ as String).split(":")
	match g[0]:
		"flip": return "Something to sell on"
		"xp": return "Teaches you a bit of " + (DB.SKILLS[g[1]][0] as String).to_lower()
		"gift": return "Somebody would like that"
		"cards": return "Sealed. Probably"
		"eat": return "Hot, and right now" if int(q.tries) == 9 else "Straight out of the ground"
	return "Yours to use"
func _deal(S: Dictionary, q: Dictionary, late: bool) -> void:
	if S.who[3] == "food": # nobody haggles with the tea tent
		if not G.pay_street(q.ask): return
		G.s.needs.hunger = minf(100.0, G.s.needs.hunger + float((q.get_ as String).get_slice(":", 1))); G.s.needs.energy = minf(100.0, G.s.needs.energy + 5.0); G.s.needs.social = minf(100.0, G.s.needs.social + 3.0); Au.play("coin"); snack = q.m; return
	var p := ask(q, late); var nm: String = S.who[0]; var lo := maxf(.5, snappedf(p * .75, .5)); var cheek := maxf(.5, snappedf(p * .5, .5)); if int(q.tries) >= 2: UI.toast("\"%s. That's the price now.\"" % said(p), UI.MUTE)
	var ch := ["%s. Done." % said(p)]; if int(q.tries) < 2 and p > 1.0: ch += ["Would you take %s?" % said(lo), "%s, and I'll take it off your hands." % said(cheek)]
	ch.append("I'll leave it."); var j := await UI.talk(nm, [S.who[4][1], "%s? %s to you." % [q.t, said(p)]], {col = UI.TEAL, choices = ch}); if j < 0 or j == ch.size() - 1: return
	var pay := p
	if j > 0:
		var k: float = (.62 if j == 1 else .24) + G.lvl("charisma") * .008 + (.12 if late else 0.0) + (.3 if S.who[3] == "ex" else 0.0) + (.06 if Groom.sharp(G.s.hair, G.s.day) else 0.0); q.tries = int(q.tries) + 1; G.add_xp("charisma", 8)
		if randf() < k: pay = lo if j == 1 else cheek; Au.play("ok")
		else: await UI.talk(nm, [S.who[5]], {col = UI.TEAL, mood = .2}); return
	if not G.pay_street(pay): return
	S.stock.erase(q); var g: Dictionary = G.s.get("bootgone", {}); g[nm + "/" + str(q.t)] = day; G.s.bootgone = g; put(S.n, S.stock); G.add_xp("business", 10); await _yours(q)
func _yours(q: Dictionary) -> void:
	var g: PackedStringArray = (q.get_ as String).split(":"); Au.play("good")
	match g[0]:
		"flip": G.s.flips = G.s.get("flips", []) + [[q.t, q.worth]]; UI.toast("Yours. Sell it here, at the pawnbroker's or on SwapShop.", UI.ACID)
		"xp": G.add_xp(g[1], int(g[2])); UI.toast("Yours. You know a bit more about %s." % (DB.SKILLS[g[1]][0] as String).to_lower(), UI.TEAL)
		"gear": G.s.inv[g[1]] = 1; UI.toast("Yours. It's in your bag.", UI.TEAL)
		"inv": G.s.inv[g[1]] = int(G.s.inv.get(g[1], 0)) + 1; UI.toast("Yours. It's in your bag.", UI.TEAL)
		"gift": var o: Dictionary = G.s.get("gifts", {}); o[g[1]] = int(o.get(g[1], 0)) + 1; G.s.gifts = o; UI.toast("Yours. Somebody would like that.", UI.TEAL)
		"cards": await Album.unwrap(Cards.pack())
		"furn": Haul.home(g[1]); UI.toast("Yours. It'll be at your place.", UI.TEAL)
		"eat": G.s.needs.hunger = minf(100.0, G.s.needs.hunger + float(g[1])); UI.toast("You eat a carrot on the way past. It tastes like carrots used to.", UI.TEAL)

# ------------------------------------------------------------ his own table
## Everything he has that somebody might want: [{t, m, worth, take, hot}]
static func mine() -> Array:
	var o := []
	for k in G.s.loot: if int(G.s.loot[k]) > 0 and not Goods.locked(k): o.append({t = DB.LOOT[k][0], m = "r:l_" + (k as String).trim_suffix("_u"), worth = float(DB.LOOT[k][1]), hot = Goods.risk(k), from = ["loot", k]})
	for f in G.s.get("flips", []): o.append({t = f[0], m = _pic(f[0]), worth = float(f[1]), hot = 0.0, from = ["flip", f]})
	for k in G.s.get("gifts", {}): if int(G.s.gifts[k]) > 0 and (k as String).ends_with("_toy"): o.append({t = (Stalls.NAMES[(k as String).trim_suffix("_toy")][0] as String).capitalize() + ", a plushie", m = "gull" if k == "gull_toy" else "teddy", worth = 9.0, hot = 0.0, from = ["gift", k]})
	for p in Easel.mine(): if str(p.get("hung", "")) == "": o.append({t = "\"%s\", by you" % p.nm, m = "paint1", worth = Easel.worth(p), hot = 0.0, from = ["art", p]})
	o.sort_custom(func(a, b): return a.worth > b.worth); return o
static func _pic(n: String) -> String:
	for k in GOODS: for g in GOODS[k]: if g[0] == n: return g[1]
	return "packbox"
static func drop(q: Dictionary) -> void: ## that one's gone
	match q.from[0]:
		"loot": G.s.loot[q.from[1]] = maxi(0, int(G.s.loot[q.from[1]]) - 1)
		"flip": (G.s.flips as Array).erase(q.from[1])
		"gift": G.s.gifts[q.from[1]] = int(G.s.gifts[q.from[1]]) - 1; if G.s.gifts[q.from[1]] <= 0: G.s.gifts.erase(q.from[1])
		"art": G.s.artsold = int(G.s.get("artsold", 0)) + 1; Easel.bin(q.from[1])
const BUYERS := [["A MAN WITH A TROLLEY", 1.0, 0, .9, "What's your best on this?"], ["A DEALER IN A GILET", .72, 0, .4, "I'll be straight with you, I'm buying to sell."], ["SOMEBODY'S NAN", .95, 1, .99, "Ooh. What does it do?"], ["A COUPLE WITH A PUSHCHAIR", 1.15, 1, -1.0, "We've just moved. We've got one fork."], ["A STUDENT", .8, -1, -1.0, "Is this, like, vintage?"], ["A TOURIST", 1.4, -1, .2, "This is very English. How much?"], ["A WOMAN IN BIG SUNGLASSES", 1.25, 1, .3, "I have been looking for one of these."]]
func sell() -> void:
	var all := mine(); if all.is_empty(): await UI.note("Nothing to sell", "Paintings, plushies from the arcade, things you've bought to sell on, things you've come by. Bring some of that and £8.", UI.TEAL); return
	if G.h() > SHUT - 1.0 and not force: UI.toast("It's nearly packing-up time. Come earlier.", UI.MUTE); return
	var out := []; for q in all: if out.size() < 6 and q.hot < .12: out.append(q)
	while true:
		var it := [{t = "OPEN UP WITH %d THINGS" % out.size() if out.size() != 1 else "OPEN UP WITH ONE THING", right = said(PITCH), sub = "Until about one o'clock", off = out.is_empty(), col = UI.ACID}]
		for q in all: it.append({t = (q.t as String).to_upper(), right = "OUT" if q in out else "IN THE BAG", sub = "Worth about %s%s" % [said(snappedf(q.worth, 1.0)), ". Somebody might be looking for that" if q.hot > 0.0 else ""], col = UI.TEAL if q in out else null, off = out.size() >= 6 and not q in out})
		var i := await UI.menu("What goes on the table?", it, {hue = UI.TEAL, sub = "Six things fit. People pay better here than over a counter, one at a time."}); if i < 0: return
		if i == 0: break
		if all[i - 1] in out: out.erase(all[i - 1])
		else: out.append(all[i - 1])
	if not G.pay_street(PITCH): return
	G.s.flags.pitched = int(G.s.day); w.busyact = true; var P := w.player; var X: Transform3D = yours.xf; var n := Node3D.new(); add_child(n); n.global_transform = X; n.add_child(table(Color("2f5f7a"))); put(n, out)
	var at := X * Vector3(0, 0, -.72); at.y = Town.height(at.x, at.z); P.global_position = at; P.velocity = Vector3.ZERO; P.rotation.y = atan2(-X.basis.z.x, -X.basis.z.z); P.h.play("idle")
	var c := X * Vector3(1.25, 1.75, 3.3); w.cam_over = [Transform3D(Basis(), c).looking_at(X * Vector3(0, .98, -.1)), 46.0]; var took := 0.0; var sold := 0; var turns := clampi(int((SHUT - G.h()) / .75), 3, 6); var order := BUYERS.duplicate(); order.shuffle(); var bad := false
	for turn in turns:
		if out.is_empty() or bad: break
		if UI.auto.is_empty(): await UI.pass_time(["People drift past", "Somebody picks something up, and puts it down", "The sun comes round", "A dog looks at your table", "Everybody wants fifty pence off"].pick_random(), 38, {energy = -1.5, social = 2.0})
		else: G.advance(38)
		var b: Array = order[turn % order.size()]; var q: Dictionary = out[randi() % out.size()]; var r := RandomNumberGenerator.new(); r.randomize(); var h := Human.make(Hung._like(r, b[2], b[3])); w.add_child(h); var a := X * Vector3(-.25, 0, .85); var z := X * Vector3(-4.6 if turn % 2 else 4.6, 0, 1.9); a.y = Town.height(a.x, a.z); z.y = Town.height(z.x, z.z)
		if UI.auto.is_empty():
			var t := 0.0; h.global_position = z; h.rotation.y = atan2(-(a - z).x, -(a - z).z)
			while t < 2.7: var dt := w.get_process_delta_time(); t += dt; h.global_position = z.lerp(a, minf(1.0, t / 2.7)); h.go(1.8); await w.get_tree().process_frame
		h.global_position = a; h.rotation.y = atan2(X.basis.z.x, X.basis.z.z); h.play("idle")
		if randf() < q.hot * .55: bad = await _that_is_mine(h, q, out)
		else:
			var got := await _bargain(h, b, q); if got > 0.0: took += got; sold += 1; drop(q); out.erase(q)
		put(n, out); h.queue_free()
	n.queue_free(); w.cam_over = null; w.busyact = false; var fr := X * Vector3(0, 0, 1.2); w.place(Vector3(fr.x, Town.height(fr.x, fr.z), fr.z)); G.add_xp("business", 20 + sold * 25); G.s.stats.boot = int(G.s.stats.get("boot", 0)) + sold
	if UI.auto.is_empty(): await UI.report("Packed up", [["Sold", "%d" % sold], ["In your pocket", took], ["The pitch", -PITCH]], UI.TEAL, "Not bad for a morning in a car park." if took > PITCH else "You'd have been better off in bed.")
	G.save()
func _bargain(h: Human, b: Array, q: Dictionary) -> float:
	if UI.auto.is_empty(): w.look_at_them(h)
	var top: float = q.worth * float(b[1]) * randf_range(.7, 1.15) * Perk.w("ch_seller", 1.1) * (1.0 + G.lvl("charisma") * .005); var hi := maxf(1.0, snappedf(q.worth * 1.2, 1.0)); var mid := maxf(1.0, snappedf(q.worth * .85, 1.0)); var low := maxf(.5, snappedf(q.worth * .55, .5)); var got := 0.0
	var i := await UI.talk(b[0], [b[4], "The %s. How much?" % (q.t as String if (q.t as String).begins_with("\"") else (q.t as String).to_lower())], {col = UI.TEAL, choices = [said(hi) + ".", "%s and it's yours." % said(mid), "%s. I want to go home." % said(low)]})
	var a: float = [hi, mid, low][clampi(i, 0, 2)]
	if a <= top: got = a; await UI.talk(b[0], [["Go on, then.", "Done. Got a bag?", "Lovely. Don't tell my wife."].pick_random()], {mood = .8})
	else:
		var bid := maxf(.5, snappedf(minf(top, a * .8), .5)); var j := await UI.talk(b[0], ["Hmm. %s. I've got it here in my hand." % said(bid)], {choices = ["%s. Fine." % said(bid), "No. It's worth more than that."], mood = .3}); if j == 0: got = bid
	if got > 0.0: G.earn(got); G.add_xp("charisma", 10); Au.play("notes")
	if UI.auto.is_empty(): w.look_away()
	return got
func _that_is_mine(h: Human, q: Dictionary, out: Array) -> bool: ## the trouble with selling it eight streets from where you got it. True = pack up
	if UI.auto.is_empty(): w.look_at_them(h)
	var i := await UI.talk("SOMEBODY WHO'S GONE VERY QUIET", ["Where did you get that?", "That's got a scratch on the back. I did that scratch. That's MINE."], {col = UI.CORAL, choices = ["Then it's yours. Take it. I'm sorry.", "\"Bought it here last week, off a bloke.\"", "Grab the lot and go"]}); drop(q); out.erase(q); var bad := false
	if i == 0: await UI.talk("SOMEBODY WHO'S GONE VERY QUIET", ["...", "I had my nan's photos on a table like this once. Nobody gave me those back."], {mood = .3}); G.add_xp("charisma", 15)
	elif i == 1 and randf() < .35 + G.lvl("charisma") * .012: UI.toast("They believe you, more or less. They still take it.", UI.TEAL); G.add_xp("charisma", 35)
	elif i == 1: w.report("Handling stolen goods", 1.2, 14.0); UI.toast("They're on the phone. Everybody's looking.", UI.CORAL); bad = true
	else: bad = true; if randf() < .55: w.report("Handling stolen goods", 1.0, 18.0); UI.toast("Somebody shouts after you. Then everybody does.", UI.CORAL)
	if UI.auto.is_empty(): w.look_away()
	return bad
