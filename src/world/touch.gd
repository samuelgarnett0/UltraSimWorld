class_name Touch
extends RefCounted
## Things standing in the street that do something: benches, litter bins, phone boxes, post boxes, the fountain.
const KIND := {"s:bench": "bench", "bench": "bench", "s:bin2": "bin", "bin_": "bin", "phonebox": "phone", "s:pillarbox": "post", "postbox": "post", "b:fountain": "wish", "container": "box", "deckchair": "deck", "b:helter": "slide", "b:puppets": "show", "b:noticeboard": "board", "b:hoop": "hoop", "b:scope": "scope"}
const REACH := {bench = 1.15, bin = .95, phone = 1.15, post = 1.0, wish = 2.75, box = 1.3, deck = 1.1, slide = 4.6, show = 3.6, board = 1.5, hoop = 5.6, scope = 1.05}
const CELL := 8.0
static var at := {} # Vector2i: [[kind, Transform3D]]
static func wipe() -> void: at.clear()
static func note(nm: String, x: Transform3D) -> void: ## told about every piece as it is put down
	if not KIND.has(nm): return
	var k := Vector2i(floori(x.origin.x / CELL), floori(x.origin.z / CELL)); if not at.has(k): at[k] = []
	at[k].append([KIND[nm], x])
static func near(p: Vector3) -> Array:
	var c := Vector2i(floori(p.x / CELL), floori(p.z / CELL)); var b := []; var bd := 9.0
	for i in range(-1, 2):
		for j in range(-1, 2):
			for q in at.get(c + Vector2i(i, j), []): var d := Vector2(q[1].origin.x - p.x, q[1].origin.z - p.z).length() - float(REACH[q[0]]); if d < 0.0 and d < bd and absf(q[1].origin.y - p.y) < 1.2: bd = d; b = q
	return b
static func ctx(w: World, p: Vector3) -> Array:
	var q := near(p); if q.is_empty(): return []
	match q[0]:
		"bench": return [["SIT DOWN", "touch:bench", q, UI.PAPER]]
		"bin": return [["HAVE A RUMMAGE", "touch:bin", q, UI.PAPER, "Mind your fingers"]] if not _done(q) else []
		"phone": return [["USE THE PHONE BOX", "touch:phone", q, UI.PAPER, "60p a call"]]
		"post": return [["POST SOMETHING", "touch:post", q, UI.PAPER]]
		"wish": return [["MAKE A WISH", "touch:wish", q, UI.TEAL, "It costs a pound"]] if int(G.s.flags.get("wish", -1)) != int(G.s.day) else [["LOOK IN THE FOUNTAIN", "touch:gaze", q, UI.TEAL]]
		"deck": return [["SIT DOWN", "touch:deck", q, UI.PAPER, "Somebody has left it out"]]
		"slide": return [["GO DOWN THE HELTER SKELTER", "touch:slide", q, UI.TEAL, "£2 a go"]] if G.h() > 9.0 and G.h() < 20.0 else []
		"show": return [["WATCH THE PUPPETS", "touch:show", q, UI.TEAL]] if G.h() > 10.0 and G.h() < 18.0 else []
		"board": return [["READ THE NOTICES", "touch:board", q, UI.PAPER]]
		"hoop": return [["SHOOT SOME HOOPS", "touch:hoop", q, UI.TEAL]]
		"scope": return [["LOOK THROUGH THE TELESCOPE", "touch:scope", q, UI.PAPER, "A pound a minute"]]
		"box": return [["LOOK AT THE CONTAINER", "touch:box", q, UI.PAPER]] if not _done(q) else []
	return []
static func _id(q: Array) -> String: return "t%d_%d" % [roundi(q[1].origin.x), roundi(q[1].origin.z)]
static func _done(q: Array) -> bool: return int(G.s.get("bins", {}).get(_id(q), -1)) == int(G.s.day)
static func run(w: World, a: String, q) -> void:
	match a:
		"bench", "deck": await sit(w, q)
		"bin": await rummage(w, q)
		"phone": await phone(w, q)
		"post": await post(w, q)
		"wish": await wish(w, q)
		"gaze":
			await _face(w, q[1].origin); await Settle._hold(w, 1.6); UI.toast(["Your pound's still there. You check.", "Mostly pennies, one euro, and a hair clip.", "Somebody has thrown a whole sausage roll in. That's a serious wish.", "Your face, wobbling. It's had worse days."].pick_random(), UI.TEAL)
		"box": await container(w, q)
		"slide", "show", "board", "hoop", "scope": await Larks.run(w, a, q)
		"watch": await watch(w)
		"birds": await birds(w)
static func _face(w: World, to: Vector3) -> void: var p := w.player; await Settle._turn(w, atan2(-(to.x - p.global_position.x), -(to.z - p.global_position.z)), .28)

# ---------------------------------------------------------------- a bench
static func sit(w: World, q: Array) -> void:
	var p := w.player; var x: Transform3D = q[1]; var l := x.affine_inverse() * p.global_position; var deck: bool = q[0] == "deck"; var dx := (.42 if l.x >= 0.0 else -.42) if not deck else 0.0
	for h in w.peds: if h.visible and h.global_position.distance_to(x * Vector3(dx, 0, 0)) < .55: dx = -dx; break # somebody is already on that end
	var stand: Vector3 = x * Vector3(dx, 0, -.58 if not deck else -.78); stand.y = p.global_position.y; await w.steps(stand, clampf(p.global_position.distance_to(stand) / 1.8, .1, 1.4)); if p.dead: return
	var yaw := x.basis.get_euler().y; Settle.on = {item = "street", out = true, x = x, kind = "sit", stand = stand, seat = Vector3((x * Vector3(dx, 0, .04)).x, x.origin.y - (.16 if deck else 0.0), (x * Vector3(dx, 0, .04)).z), yaw = yaw}
	p.collision_layer = 0; p.collision_mask = 0; p.velocity = Vector3.ZERO; p.h.flex.stop(); p.h.flex.feet = false; Settle.chair(w, Seat.street(w.town.backs, Transform3D(Basis(Vector3.UP, yaw), Settle.on.seat)), "sit"); await Settle._turn(w, yaw, .34); await Settle._go(w, Settle.on.seat, yaw, "sit", .6)
static func seated() -> Array:
	var o := [["WATCH THE WORLD GO BY", "touch:watch", null, UI.ACID, "Twenty minutes"]]
	if int(Pantry.box().get("bread", 0)) > 0 or int(G.s.flags.get("crumbs", -1)) == int(G.s.day): o.append(["FEED THE PIGEONS", "touch:birds", null, UI.PAPER])
	if G.is_night() or Bills.homeless() or G.s.needs.energy < 20.0: o.append(["SLEEP HERE", "roughsleep", null, UI.PAPER, "Rough, but free" if not Bills.homeless() else ""])
	o.append(["GET UP", "getup", null, UI.PAPER]); return o
const SEEN := [["A man goes past with a kite and no string. He seems to know.", "social"], ["Two gulls argue over one chip for four minutes. Neither of them wins.", "energy"], ["Somebody's nan nods at you like you've always been here.", "social"], ["A boat comes in. Nobody waves at it, so you do.", "social"], ["A dog sits on your foot, thinks about it, and moves on.", "social"], ["The clouds are doing the thing where they all go the same way.", "energy"], ["You count nine people looking at their phones and one looking at the sea.", "energy"], ["A courier stops, eats half a sandwich, puts the other half back and is gone.", "energy"], ["A girl on roller skates holds on to every lamp post in turn.", "social"], ["Someone two benches down is learning the ukulele. It's going to be a long summer.", "social"], ["A couple stop, decide something, and hold hands.", "social"], ["It's just nice, for a bit. Nothing needs doing.", "energy"]]
static func watch(w: World) -> void:
	var s: Array = SEEN[posmod(hash([G.s.day, int(G.s.min) / 20]), SEEN.size())]; await UI.pass_time(s[0], 20, {energy = 2.0 if s[1] == "social" else 5.0, social = 5.0 if s[1] == "social" else 1.0})
	if randf() < .22: # a purse under the bench, a paper left behind
		if randf() < .5: G.earn(1.0); Au.play("coin", 1.0, 0); UI.toast("There's a pound down the back of the bench", UI.TEAL)
		else: G.add_xp("academics", 6); UI.toast("Somebody left their paper. You do three clues of the crossword", UI.TEAL)
static func birds(w: World) -> void:
	if int(G.s.flags.get("crumbs", -1)) != int(G.s.day): Pantry.box().bread = int(Pantry.box().bread) - 1; G.s.flags.crumbs = int(G.s.day)
	var p := w.player; p.h.flex.act("dust"); Au.play("coo", 1.0, -4); w.birds.lure(p.global_position + p.global_basis * Vector3(0, 0, -2.2)); await Settle._hold(w, 1.6); Au.play("coo", 1.1, -6)
	G.s.needs.social = minf(100, G.s.needs.social + 3); G.advance(5); UI.toast(["They've told the others.", "One of them has a limp. You save it the big bit.", "A gull lands. The mood changes."].pick_random(), UI.TEAL)

# ---------------------------------------------------------------- a litter bin
static func rummage(w: World, q: Array) -> void:
	if not G.s.has("bins"): G.s.bins = {}
	var p := w.player; await _face(w, q[1].origin); G.s.bins[_id(q)] = int(G.s.day); p.h.play("pick", .7, true); Au.play("wood", 1.4, -10); await Settle._hold(w, .7); p.h.play("pick", .8, true); Au.play("glass", 1.1, -16); await Settle._hold(w, .7); p.h.play("idle")
	Outfit.soil(6.0); G.s.needs.hygiene = maxf(0, G.s.needs.hygiene - 4); G.advance(3); var r := randf()
	for h in w.peds: if h.visible and h.state == "walk" and h.global_position.distance_to(p.global_position) < 6.0 and randf() < .5: w.bark(h, ["You all right, love?", "There's a café, you know.", "Lost something?", "Don't eat that."].pick_random(), 2.4); break
	if r < .34: UI.toast(["Chip paper. Older chip paper.", "A single glove, left hand.", "Half a kebab. You have standards.", "Wet newspaper. The crossword's been done, badly."].pick_random(), UI.MUTE)
	elif r < .62: var n := randi_range(2, 7); G.earn(n * .20); Au.play("clink", 1.0, 0); UI.toast("%d bottles with the deposit still on. %s" % [n, G.gbp(n * .20)], UI.TEAL)
	elif r < .80: var a := snappedf(randf_range(.3, 4.0), .1); G.earn(a); Au.play("coins", 1.0, 0); UI.toast("Loose change in a coffee cup. %s" % G.gbp(a), UI.TEAL)
	elif r < .93: var it: Array = [["Old camera", 18.0], ["Broken watch", 9.0], ["Signed paperback", 7.0], ["Box of comics", 14.0], ["Brass door knocker", 11.0]].pick_random(); G.s.flips = G.s.get("flips", []) + [it]; Au.play("good"); UI.toast("%s. Somebody will want that" % it[0], UI.ACID)
	else:
		var a := float(randi_range(15, 60)); var i := await UI.menu("A wallet", [{t = "HAND IT IN", sub = "There's a card in it with an address"}, {t = "KEEP THE CASH", right = G.gbp(a), col = Color("ffc4d8")}], {hue = UI.TEAL, w = .5, sub = "Somebody dropped it in by mistake, or somebody else threw it away."})
		if i == 1: G.earn(a, true); UI.toast("The cards go back in the bin", UI.CORAL)
		else: G.earn(10.0); G.add_xp("charisma", 25); G.s.needs.social = minf(100, G.s.needs.social + 8); UI.toast("They came to the door in tears and gave you a tenner", UI.TEAL)

# ---------------------------------------------------------------- a shipping container: what the label says, and what is behind it
const FREIGHT := [ # what the paperwork says, what is in it, how many you can carry
	["SPORTS FOOTWEAR, 400 PAIRS", ["trainers"], 4], ["SPIRITS IN GLASS, DUTY UNPAID", ["whisky"], 4], ["CONSUMER ELECTRONICS", ["console", "tablet", "speaker"], 3], ["COSMETICS AND FRAGRANCE", ["perfume"], 5], ["HAND TOOLS, CORDLESS", ["drill"], 3], ["SCRAP, NON-FERROUS", ["copper"], 4], ["AUTOMOTIVE ACCESSORIES", ["satnav", "speaker"], 4], ["SUNGLASSES, ASSORTED", ["shades"], 6],
	["GARDEN GNOMES, SITTING", [], 0], ["CAT LITTER, 18 TONNES", [], 0], ["EMPTY, RETURN TO ROTTERDAM", [], 0], ["PLASTIC CHAIRS, WHITE", [], 0], ["FROZEN PEAS", [], 0], ["PAPER CUPS", [], 0]]
static func freight(q: Array) -> Array: return FREIGHT[posmod(hash([_id(q), int(G.s.day) / 3]), FREIGHT.size())]
static func container(w: World, q: Array) -> void:
	var p := w.player; var f := freight(q); await _face(w, q[1].origin - q[1].basis.x.normalized()); var cut: bool = G.s.inv.has("cutters"); var bar: bool = G.s.inv.has("crowbar")
	var i := await UI.menu("Sealed container", [{t = "CUT THE SEAL", sub = "Quiet, if your hands are steady" if cut else "Needs bolt cutters, from the tool shop", off = not cut, col = Color("ffc4d8")}, {t = "FORCE THE DOORS", sub = "Quick, and they'll hear it in Portland" if bar else "Needs a crowbar", off = not bar, col = Color("ffc4d8")}, {t = "LEAVE IT", sub = "Somebody's livelihood, that"}], {hue = UI.CORAL, w = .56, sub = "The label says: " + f[0]})
	if i != 0 and i != 1: return
	p.h.hold("crowbar" if i == 1 else ""); p.h.play("pick", .8, true); Au.play("wood" if i == 1 else "pickpin", .9); var sc := await Mini.play("lock", {rounds = 3 if i == 0 else 2, zone = .16 + G.lvl("burglary") * .002, title = "The seal" if i == 0 else "The doors"})
	w.crime("Breaking into a container", 2.0, 13.0 if i == 0 else 34.0); G.advance(6)
	if sc < .5: p.h.hold(""); p.arm(); p.h.play("idle"); Au.play("jiggle", .9); UI.toast("It won't shift. The bolt laughs at you.", UI.CORAL); return
	if not G.s.has("bins"): G.s.bins = {}
	G.s.bins[_id(q)] = int(G.s.day); Au.play("clang", .7, -3); p.h.play("use", .7, true); w.kick(.12); await Settle._hold(w, .9); G.add_xp("burglary", 60 if not (f[1] as Array).is_empty() else 25)
	if (f[1] as Array).is_empty(): UI.toast(["It is exactly what it says.", "You read the label. You did read the label.", "Nothing here anybody wants, including the person who ordered it."].pick_random(), UI.MUTE)
	else:
		var got := {}
		for n in maxi(2, int(f[2] * (.6 + sc * .4))): var k: String = f[1].pick_random(); got[k] = int(got.get(k, 0)) + 1
		for k in got: p.h.play("pick", 1.1, true); await Settle._hold(w, .5); Goods.take(k, got[k]); Au.play("cloth", 1.0, 0)
		UI.toast("As much as you can carry: " + ", ".join(got.keys().map(func(k): return "%d x %s" % [got[k], str(DB.LOOT[k][0]).to_lower()])), UI.ACID)
	p.h.hold(""); p.arm(); p.h.play("idle")

# ---------------------------------------------------------------- the phone box
static func phone(w: World, q: Array) -> void:
	var p := w.player; await _face(w, q[1].origin); var it := [{t = "PRESS THE COIN RETURN", sub = "Everybody does"}, {t = "RING SOMEBODY YOU KNOW", right = G.gbp(.6), off = not G.can_pay(.6)}, {t = "SEND THE POLICE SOMEWHERE ELSE", sub = "No name, no number, a very worried voice", right = G.gbp(.6), off = not G.can_pay(.6) or int(G.s.flags.get("tip", -1)) == int(G.s.day), col = Color("ffc4d8")}]
	var i := await UI.menu("Phone box", it, {hue = UI.CORAL, w = .56, sub = "It smells the way they always have."}); if i < 0: return
	if i == 0:
		p.h.play("use", 1.0, true); Au.play("clunk"); await Settle._hold(w, .6); p.h.play("idle")
		if randf() < .16 and int(G.s.flags.get("coinret", -1)) != int(G.s.day): G.earn(.2); Au.play("coin", 1.0, 0); UI.toast("20p. It still works.", UI.TEAL)
		else: UI.toast("Nothing. It's a habit, not a plan.", UI.MUTE)
		G.s.flags.coinret = int(G.s.day); return
	if i == 1:
		var ks: Array = G.s.friends.keys().filter(func(k): return G.s.friends[k][0] > 0); if ks.is_empty(): UI.toast("You don't know anybody's number by heart.", UI.MUTE); return
		var j := await UI.menu("Ring who?", ks.map(func(k): return {t = str(DB.FRIENDS[k].name).to_upper(), sub = DB.FRIENDS[k].role}), {hue = UI.TEAL, w = .5}); if j < 0 or not G.pay(.6): return
		await _call(w, 2.2); var had: bool = int(G.s.flags.get("rang", -1)) == int(G.s.day); G.s.flags.rang = int(G.s.day); G.s.needs.social = minf(100, G.s.needs.social + (4 if had else 12))
		if not had: G.bond(ks[j], 1.0)
		await UI.talk(str(DB.FRIENDS[ks[j]].name).get_slice(" ", 0).to_upper(), [["A phone BOX? Are you all right? Are you in 1987?", "No, it's nice. Hold on, let me sit down. Go on."] if not had else ["You again! Have you got shares in that thing?"]]); G.advance(12); return
	if not G.pay(.6): return
	G.s.flags.tip = int(G.s.day); await _call(w, 2.6); var ok: bool = randf() < .55 + G.lvl("charisma") * .008
	if ok: w.reports.clear(); if G.stars() > 0: G.set_wanted(G.stars() - 1)
	if ok: G.add_xp("charisma", 18); UI.toast("Every car in town is on its way to a fight that isn't happening", UI.ACID)
	else: UI.toast("\"Sir, we can see which box you're in.\" You put the phone down.", UI.CORAL); w.crime("Wasting police time", .5, 0.0)
static func _call(w: World, s: float) -> void: var h := w.player.h; h.play("call"); h.hold("handset"); Au.play("beep", .9, -8); await Settle._hold(w, s * .5); Au.play("beep", .9, -8); h.talk(s * .5); await Settle._hold(w, s * .5); h.hold(""); h.play("idle")

# ---------------------------------------------------------------- the post box and the fountain
static func post(w: World, q: Array) -> void:
	var ks: Array = G.s.friends.keys().filter(func(k): return G.s.friends[k][0] > 0); if ks.is_empty(): UI.toast("You haven't got anybody to write to. Yet.", UI.MUTE); return
	if int(G.s.flags.get("posted", -9)) > int(G.s.day) - 3: UI.toast("You only sent one the other day. Give it time to land.", UI.MUTE); return
	var i := await UI.menu("Send a card", ks.map(func(k): return {t = str(DB.FRIENDS[k].name).to_upper(), sub = DB.FRIENDS[k].role, right = G.gbp(2.4)}), {hue = UI.CORAL, w = .5, sub = "A gull on the front, four lines on the back, and a stamp."}); if i < 0 or not G.pay(2.4): return
	G.s.flags.posted = int(G.s.day); await _face(w, q[1].origin); w.player.h.play("use", .8, true); Au.play("paper"); await Settle._hold(w, .7); w.player.h.play("idle"); G.bond(ks[i], 1.5); G.advance(8); UI.toast("It'll be on their mat in the morning", UI.TEAL)
static func wish(w: World, q: Array) -> void:
	if not G.pay(1.0): UI.toast("You haven't got a pound to throw.", UI.MUTE); return
	G.s.flags.wish = int(G.s.day); await _face(w, q[1].origin); w.player.h.play("use", 1.0, true); Au.play("paper", 1.0, 0); await Settle._hold(w, .7); Au.play("clunk", .8, -8); w.player.h.play("idle"); await Settle._hold(w, .5)
	G.s.needs.social = minf(100, G.s.needs.social + 6); UI.toast(["It goes in with all the others. So does the wish.", "A pigeon watches the pound go. It has never understood us.", "You don't say what it was. That's the rule."].pick_random(), UI.TEAL)
