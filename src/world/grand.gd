class_name Grand
extends RefCounted
## The city's big buildings from the inside: several rooms each, opening into one another. Laid out here, put up by Interior._grand.
## Rooms are [name, x, z, wide, deep, wall, floor]; the first has the street door, in the middle of the side nearest +z.
## gaps are ways through without a door: [first room, second room, from, to, how high]. t: name on the board -> the place.
const OF := {"The Meridian Casino": "meridian", "Priory Shopping Centre": "priory", "Havenbourne University": "uni", "Havenbourne Royal Hospital": "royal", "Cherries Leisure Centre": "leisure",
	"Dolphin Tower": "offices", "Lansmere Point": "offices", "Wessex Gate": "offices", "Harcourt House": "offices", "Bournestone House": "block", "Cliffside Court": "block", "Overcliff Heights": "block", "Bath Hill Court": "block",
	"The Royal Dolphin Hotel": "hotel", "Durley Sands Hotel": "hotel", "The Alum Hotel": "hotel", "Mermaid Quay Hotel": "hotel", "The Dozy Lodge": "hotel",
	"Queens Park School": "highschool", "Glovestock School": "highschool", "Glovestock Town Hall": "townhall", "Pitard & Sons Gloves": "gloves", "The Old Customs Rooms": "customs"}
## which older place each one is most like: uniforms, chatter, music, how busy it is and when
const LIKE := {meridian = "casino", priory = "costless", uni = "college", royal = "hospital", leisure = "gym", offices = "bank", block = "station", hotel = "pub", highschool = "college", townhall = "bank", gloves = "docks", customs = "pub"}
const HRS := {priory = [9, 21], uni = [8, 21], leisure = [6, 22], offices = [7, 20], highschool = [8, 17], townhall = [9, 17], gloves = [7, 18], customs = [11, 25]}
const ICON := {meridian = "dice", priory = "bag", uni = "book", royal = "health", leisure = "gym", offices = "bag", block = "home", highschool = "book", townhall = "law", gloves = "tool", customs = "drink"}
static func base(k: String) -> String: return k.rstrip("0123456789")
static func has(k: String) -> bool: return LIKE.has(base(k))
static func like(k: String) -> String: return LIKE.get(base(k), k) ## anything else is like itself
static func hours(k: String, wd: int) -> Array:
	var h: Array = HRS.get(base(k), Hours.ALL); if h == Hours.ALL: return h
	return h if wd < 5 or base(k) in ["leisure", "customs"] else ([] if base(k) in ["offices", "highschool", "townhall", "gloves"] or (wd == 6 and base(k) == "uni") else ([10, 16] if wd == 6 else h))
static func open(T: Town) -> void: ## puts them on the map with a door
	var n := {}
	for b in T.buildings:
		var k: String = OF.get(str(b.get("name", "")), ""); if k == "": continue
		var i: int = n.get(k, 0); n[k] = i + 1; var id := k + (str(i + 1) if i else ""); T.places[id] = {name = b.name, pos = b.door, out = b.out, kind = "stay" if k == "hotel" else k, b = b.id, n = i}
		if ICON.has(k): TownMap.KIND[id] = ICON[k]

# ---------------------------------------------------------------- small helpers
static func _row(k: String, x: float, z: float, dx: float, dz: float, n: int, rot: int) -> Array: return range(n).map(func(i): return [k, x + dx * i, z + dz * i, rot])
static func _table(o: Dictionary, k: String, x: float, z: float, lab: String, act: String, r: RandomNumberGenerator, busy := .7) -> void: ## a table, whoever runs it, and a few round it
	o.f.append([k, x, z, 180 if k == "bacct" else 0]); var back: float = {pokt = 0.0, roul = 1.35, crapt = 1.35, bacct = 1.25, bjt = 1.15}[k]
	if back > 0.0: o.p.append([x, z - back, 180, "serve", "staff"])
	o.pts.append([x - (.9 if k != "pokt" else 0.0), z + (1.15 if k != "pokt" else 1.75), lab, act])
	for i in 2: if r.randf() < busy and k != "pokt": o.p.append([x + .35 + i * .8, z + 1.05 + i * .06, r.randi_range(-18, 18), ["cheer", "talk", "foldarms", "idle"][r.randi() % 4], ""])

static func lay(k: String, at: int) -> Dictionary:
	var o := {rooms = [], doors = [], gaps = [], f = [], p = [], pts = [], w = [], lamps = [], hi = 3.5, pal = [], units = []}; var r := RandomNumberGenerator.new(); r.seed = hash([k, at, G.s.day, int(G.h() / 2.0)])
	match base(k):
		"meridian": _meridian(o, r)
		"priory": _priory(o, r)
		"hotel": _hotel(o, r, at)
		"offices": _offices(o, r, at)
		"block": _block(o, r, at)
		"uni": _uni(o, r)
		"royal": _royal(o, r)
		"leisure": _leisure(o, r)
		"highschool": _highschool(o, r, at)
		"townhall": _townhall(o, r)
		"gloves": _gloves(o, r)
		"customs": _customs(o, r)
	var a := Vector2.ZERO; var b := Vector2.ZERO; var mid := 0.0
	for q in o.rooms: mid = minf(mid, q[2]); b.y = maxf(b.y, q[2] + q[4])
	mid = (mid + b.y) * .5; b.y = 0.0
	if absf(mid) > .01: # the street door has to end up on the edge
		for q in o.gaps: if absf(o.rooms[q[0]][2] + o.rooms[q[0]][4] - o.rooms[q[1]][2]) > .01 and absf(o.rooms[q[1]][2] + o.rooms[q[1]][4] - o.rooms[q[0]][2]) > .01: q[2] -= mid; q[3] -= mid
		for q in o.w: if int(q[1]) % 2 == 1: q[2] -= mid
		for l in [o.rooms, o.f, o.lamps]: for q in l: q[2] -= mid
		for l in [o.p, o.pts]: for q in l: q[1] -= mid
		for q in o.units: q.at.z -= mid
	for q in o.rooms: a = a.min(Vector2(q[1], q[2])); b = b.max(Vector2(q[1] + q[3], q[2] + q[4]))
	o.size = Vector2(maxf(-a.x, b.x), maxf(-a.y, b.y)) * 2.0; return o

# ---------------------------------------------------------------- THE MERIDIAN: the floor, the slot hall, the lounge, the high room, the card room, the sports book
static func _meridian(o: Dictionary, r: RandomNumberGenerator) -> void:
	o.pal = ["24407a", "d8b45a", "4a2c1e", "1c2440", "d8b45a", "12141f"]; var red := [27, "2a2f5e", "8a6a30"]
	o.rooms = [["floor", -15.0, -4.0, 30.0, 24.0, [6, "1f2a55", "000001"], red], ["slots", -26.0, -4.0, 11.0, 24.0, [10, "3a1f55", "000001"], [28, "1c1a38", "000000"]], ["lounge", 15.0, -4.0, 11.0, 24.0, [6, "5a2238", "000001"], [24, "5a3622", "000000"]],
		["high", -11.0, -20.0, 22.0, 16.0, [3, "2a1a22", "000001"], [27, "4a1428", "c8a040"]], ["cards", -26.0, -20.0, 15.0, 16.0, [3, "1f4038", "000001"], [27, "1f3f36", "7a6a3a"]], ["book", 11.0, -20.0, 15.0, 16.0, [10, "23384a", "000001"], [21, "2f4456", "000000"]]]
	o.gaps = [[0, 1, 4.6, 11.4, 2.9], [0, 2, 4.6, 11.4, 2.9], [0, 3, -1.7, 1.7, 2.9], [0, 4, -14.4, -12.0, 2.6], [0, 5, 12.0, 14.4, 2.6], [1, 4, -22.4, -19.6, 2.6]]
	# the floor: a car on a plinth in the middle, tables all round it
	o.f.append_array([["rug", 0, 17.4, 0], ["welcome", 0, 18.9, 0], ["plinth", 0, 7.2, 0], ["plinth", 0, 8.8, 0], ["ropes", 0, 11.3, 0], ["ropes", 0, 4.7, 0], ["ropes", 2.0, 6.7, 90], ["ropes", 2.0, 9.3, 90], ["ropes", -2.0, 6.7, 90], ["ropes", -2.0, 9.3, 90]]); for s: float in [-1.0, 1.0]: o.f.append_array([["pillar", s * 3.7, 13.4, 0], ["pillar", s * 3.7, 2.4, 0], ["bust", s * 2.6, -3.5, 0], ["sofa_ch", s * 9.0, 19.3, 180], ["coffee_g", s * 9.0, 18.0, 0], ["plant", s * 13.9, 19.0, 0], ["plant", s * 6.8, 19.1, 0], ["plant", s * 14.1, 3.2, 0], ["plant", s * 14.1, 12.8, 0]])
	for q in [["roul", -11.4, 15.2, "ROULETTE", "casino:roulette"], ["bjt", -6.9, 15.2, "BLACKJACK", "casino:blackjack"], ["bjt", -11.4, 10.4, "THREE CARD BRAG", "casino:brag"], ["crapt", -6.9, 10.4, "CRAPS", "casino:craps"], ["bacct", -11.4, 5.4, "BACCARAT", "casino:baccarat"], ["bjt", -6.9, 5.4, "SIC BO", "casino:sicbo"], ["bjt", -11.4, .6, "BLACKJACK", "casino:blackjack"], ["bjt", 6.9, 15.2, "HIGH CARD", "casino:war"], ["roul", 11.4, 15.2, "ROULETTE", "casino:roulette"], ["crapt", 6.9, 10.4, "CRAPS", "casino:craps"], ["bjt", 11.4, 10.4, "BLACKJACK", "casino:blackjack"], ["bjt", 6.9, 5.4, "THREE CARD BRAG", "casino:brag"], ["bacct", 11.4, 5.4, "BACCARAT", "casino:baccarat"], ["bjt", 11.4, .6, "SIC BO", "casino:sicbo"]]: _table(o, q[0], q[1], q[2], q[3], q[4], r, .5)
	o.f.append_array([["cage", -6.6, -3.5, 0], ["ropes", -6.6, -1.5, 0]]); o.pts.append_array([[-4.6, -2.4, "THE CAGE", "cage"], [6.9, -1.3, "THE BIG WHEEL", "casino:bigwheel"], [2.0, 17.2, "MEMBERS' DESK", "members"], [2.9, 8.0, "THE CAR ON THE PLINTH", "raffle"]]); o.f.append(["lectern", 3.4, 17.0, 270]); o.p.append_array([[4.1, 17.0, 90, "idle", "staff"], [8.6, -2.9, 180, "serve", "staff"], [6.2, -.6, 10, "cheer", ""], [-2.9, 18.6, 215, "guard", "guard"]])
	for x: float in [-9.0, 0.0, 9.0]: for z: float in [1.5, 8.0, 15.0]: o.lamps.append(["chand", x, z])
	o.w.append_array([[0, 2, -1.6, "w_x_exit"], [0, 0, 10.8, "pic_por"], [0, 0, -10.4, "pic_abs"], [0, 2, 12.6, "pic_por"], [0, 2, -12.6, "pic_abs"], [0, 2, 5.4, "w_x_cctv"], [0, 1, -1.8, "pic_por"], [0, 3, -1.8, "pic_por"], [0, 1, 16.0, "pic_abs"], [0, 3, 16.0, "pic_abs"]])
	# the slot hall: one long wall of machines, and two islands standing back to back
	o.f.append_array(_row("slotm", -25.5, -2.6, 0, 1.04, 15, 90)); for z: float in [-1.6, 9.4]: o.f.append_array(_row("slotm", -20.15, z + (1.0 if z > 0 else 0.0), 0, .98, 7, 90) + _row("slotm", -20.85, z + (1.0 if z > 0 else 0.0), 0, .98, 7, 270))
	o.f.append_array([["pusher", -25.0, 14.6, 90], ["pusher10", -25.0, 16.7, 90], ["changem", -17.0, -3.5, 0], ["vending", -15.9, -3.5, 0], ["juke", -18.2, -3.55, 0], ["quizm", -23.6, 19.5, 180], ["plant", -25.2, 19.2, 0], ["sofa_ch", -20.4, 19.4, 180], ["pinball", -16.0, 14.6, 270], ["pinball", -16.0, 15.8, 270], ["plant", -15.8, 19.2, 0]]); for i in 7: if r.randf() < .75: o.p.append([-24.2, -2.6 + i * 2.08, 90, "use", ""])
	for i in 5: if r.randf() < .7: o.p.append([-19.0 if i % 2 else -22.0, [-.6, 1.4, 11.4, 13.3, 15.3][i], 90 if i % 2 else 270, "use", ""])
	for z: float in [0.0, 5.0, 10.0, 15.0]: o.lamps.append(["pendant", -23.0, z]); o.lamps.append(["pendant", -17.8, z])
	o.w.append_array([[1, 2, -18.0, "neonfish"], [1, 1, 1.0, "w_k_bet"], [1, 1, 17.6, "poster"]])
	# the lounge: a stage, a floor to dance on, a long bar
	o.f.append_array([["cstage", 20.5, -2.2, 0], ["dfloor", 20.5, 2.3, 0], ["bar", 23.0, 10.2, 270], ["backbar", 25.6, 10.2, 270], ["piano", 16.4, -2.8, 0], ["dball", 20.5, 2.3, 0]]); for q: Array in [[17.2, 13.4], [17.2, 16.8], [20.9, 16.8]]: o.f.append(["diner", q[0], q[1], 0]); o.p.append([q[0] - .64, q[1], 270, "dine", ""]); if r.randf() < .7: o.p.append([q[0] + .64, q[1], 90, "chatsit", ""])
	o.f.append_array([["sofa_ch", 24.6, 18.9, 180], ["plant", 25.2, 5.6, 0], ["cocktail", 24.3, 3.0, 90], ["plant", 15.8, 19.2, 0]]); o.pts.append_array([[21.6, 10.2, "ORDER A DRINK", "shop:club"], [19.4, 4.0, "DANCE", "dance"]]); o.p.append_array([[24.6, 9.4, 90, "serve", "staff"], [19.6, 2.0, 40, "dance", ""], [21.4, 2.8, 220, "dance", ""], [20.4, 3.6, 130, "dance", ""]])
	for z: float in [7.0, 12.0, 17.0]: o.lamps.append(["pendant", 18.0, z]); o.lamps.append(["pendant", 23.0, z])
	o.w.append_array([[2, 1, 15.6, "pic_por"], [2, 2, 22.0, "pic_abs"], [2, 3, 15.0, "pic_por"]])
	# the high room: black cloth, and machines that take a thousand
	for q in [["roul", -6.6, -15.6, "HIGH ROULETTE", "high:roulette"], ["bjt", 0.0, -15.6, "HIGH BLACKJACK", "high:blackjack"], ["bacct", 6.6, -15.6, "HIGH BACCARAT", "high:baccarat"], ["bjt", -6.6, -9.6, "HIGH BRAG", "high:brag"], ["crapt", 6.6, -9.6, "HIGH CRAPS", "high:craps"]]: _table(o, q[0], q[1], q[2], q[3], q[4], r, .35)
	for s: float in [-1.0, 1.0]: o.f.append_array(_row("slotm", s * 10.45, -18.6, 0, 1.1, 4, 270 if s > 0 else 90) + [["sofa_ch", s * 6.8, -5.0, 180], ["coffee_g", s * 6.8, -6.2, 0], ["armour", s * 2.6, -4.7, 180], ["plant_l", s * 10.2, -5.0, 0], ["ropes", s * 3.2, -6.9, 0]])
	o.f.append_array([["rug_f", 0, -9.6, 0], ["fire_m", 0, -19.5, 0], ["bust", -3.2, -19.5, 0], ["bust", 3.2, -19.5, 0], ["shipc", 0, -9.6, 0]]); o.p.append_array([[2.35, -2.9, 180, "guard", "guard"], [-2.35, -2.9, 180, "guard", "guard"], [1.5, -18.0, 200, "tea", ""]]); o.pts.append([0, -6.2, "THE BLACK ROOM", "high:"])
	for x: float in [-6.6, 0.0, 6.6]: for z: float in [-15.0, -9.0]: o.lamps.append(["chand", x, z])
	o.w.append_array([[3, 0, -7.0, "pic_por"], [3, 0, 6.8, "pic_abs"], [3, 3, -11.0, "pic_por"], [3, 1, -11.0, "pic_por"]])
	# the card room, and the sports book
	for q: Array in [[-22.2, -16.0], [-15.2, -16.0], [-22.2, -9.4], [-15.2, -9.4]]: _table(o, "pokt", q[0], q[1], "HOLD'EM", "casino:poker", r)
	o.p.append_array([[-24.2, -15.6, 270, "foldarms", ""], [-17.2, -9.6, 270, "talk", ""], [-18.4, -9.1, 90, "talk2", ""], [-13.0, -14.6, 60, "foldarms", ""]]); o.f.append_array([["sofa_ch", -18.7, -19.4, 0], ["plant", -25.2, -19.2, 0], ["plant", -11.9, -19.2, 0], ["cocktail", -18.7, -12.7, 0], ["cooler", -25.5, -12.6, 90]]); for q in [[-22.2, -16.0], [-15.2, -16.0], [-22.2, -9.4], [-15.2, -9.4]]: o.lamps.append(["pendant", q[0], q[1]])
	o.w.append_array([[4, 0, -22.0, "pic_por"], [4, 0, -15.0, "pic_abs"], [4, 3, -9.0, "clock"], [4, 3, -16.0, "pic_por"]])
	o.f.append_array([["cage", 18.5, -18.3, 0], ["tvbank", 14.0, -19.7, 0], ["tvbank", 23.0, -19.7, 0], ["tvbank", 25.7, -14.0, 270], ["tvbank", 25.7, -9.6, 270], ["stoolrow", 16.4, -13.0, 0], ["stoolrow", 20.4, -13.0, 0], ["stoolrow", 16.4, -10.2, 0], ["stoolrow", 20.4, -10.2, 0], ["sofa_ch", 20.2, -4.7, 180], ["coffee_g", 20.2, -6.0, 0], ["plant", 25.2, -4.9, 0], ["vending", 11.6, -14.0, 90], ["leaflets", 11.4, -11.0, 90]]); o.pts.append([18.5, -17.0, "PLACE A BET", "bets"]); o.p.append_array([[18.5, -19.2, 180, "idle", "clerk"], [22.6, -15.9, 30, "cheer", ""], [14.2, -15.4, 20, "foldarms", ""], [24.0, -12.0, 270, "phone", ""]])
	for x: float in [15.0, 21.5]: for z: float in [-15.5, -8.5]: o.lamps.append(["striplight", x, z])
	o.w.append_array([[5, 3, -17.0, "w_k_bet"], [5, 2, 17.0, "poster"], [5, 1, -17.8, "clock"]])

# ---------------------------------------------------------------- PRIORY: shops you walk into, round one long hall, with somewhere to eat at the back
const SOUTH := [["chemist", "phones", "travel", "sweets"], ["gallery", "flowers", "surf", "icecream"]]; const WEST := ["books", "toys", "music", "cards"]; const EAST := ["shoes", "clothes", "hair", "optician"]; const NORTH := [["arcade", "vape"], ["brown", "pets"]]; const EATS := ["pizza", "curry", "chippy", "kebab"]
static func _priory(o: Dictionary, r: RandomNumberGenerator) -> void:
	o.hi = 4.2; o.pal = ["3f7fa8", "e8dcc0", "c09a66", "e9ecee", "e0a94a", "2f343a"]; var w := [0, "e6ebee", "000000"]
	o.rooms = [["hall", -24.0, -8.0, 48.0, 26.0, w, [25, "e8eaea", "b4c0c8"]], ["eat", -12.0, -18.0, 24.0, 10.0, w, [22, "e9dcc4", "7f9a9c"]]]; o.gaps = [[0, 1, -11.8, 11.8, 4.2]]
	var put := func(ids: Array, from: Vector3, along: Vector3, L: float, out: Vector3) -> void:
		var tot := 0.0; Street.mesh("shops", ids[0]); for id in ids: tot += Street.info[id].w
		var gap := (L - tot) / ids.size(); var t := 0.0
		for id in ids: var q: float = Street.info[id].w; o.units.append({id = id, at = from + along * (t + gap * .5 + q * .5), out = out, w = q}); t += q + gap
	put.call(SOUTH[0], Vector3(-1.9, 0, 18), Vector3.LEFT, 22.0, Vector3(0, 0, -1)); put.call(SOUTH[1], Vector3(1.9, 0, 18), Vector3.RIGHT, 22.0, Vector3(0, 0, -1)); put.call(WEST, Vector3(-24, 0, -7.6), Vector3.BACK, 25.0, Vector3.RIGHT); put.call(EAST, Vector3(24, 0, -7.6), Vector3.BACK, 25.0, Vector3.LEFT)
	put.call(NORTH[0], Vector3(-23.9, 0, -8), Vector3.RIGHT, 11.9, Vector3.BACK); put.call(NORTH[1], Vector3(12.0, 0, -8), Vector3.RIGHT, 11.9, Vector3.BACK); put.call(EATS, Vector3(-11.8, 0, -18), Vector3.RIGHT, 23.6, Vector3.BACK)
	# down the middle: planters with seats round them, kiosks, and things that take coins
	for x: float in [-15.0, 15.0]: o.f.append_array([["plant_l", x, 5.0, 0], ["bench", x - 1.5, 5.0, 90], ["bench", x + 1.5, 5.0, 270], ["bench", x, 6.4, 180], ["bench", x, 3.6, 0]])
	o.f.append_array([["flowerwall", 0, 6.2, 0], ["ropes", 0, 7.6, 0], ["plant_l", -2.6, 6.0, 0], ["plant_l", 2.6, 6.0, 0], ["photos_", 0, 0, 0], ["booth", -8.0, 9.4, 0], ["gumball", -6.4, 9.4, 0], ["claw", 7.0, 9.4, 0], ["claw", 8.2, 9.4, 0], ["racer", 10.2, 9.4, 0], ["stand", -8.0, 1.6, 0], ["stand", -6.4, 1.6, 0], ["gelato", 7.6, 1.6, 180], ["cooler", 9.6, 1.4, 0], ["leaflets", 3.6, 16.6, 270], ["welcome", 0, 16.9, 0], ["binp", -13.0, 8.4, 0], ["binp", 13.0, 8.4, 0], ["vending", -20.6, 12.4, 0], ["vending", -19.5, 12.4, 0], ["sofa_ch", 20.0, 12.0, 0], ["plant_l", 18.2, 12.0, 0], ["plant_l", 21.8, 12.0, 0]])
	o.f = o.f.filter(func(q): return q[0] != "photos_"); for q: Array in [[-8.6, -12.6], [-4.4, -12.6], [4.4, -12.6], [8.6, -12.6], [-6.5, -10.0], [6.5, -10.0], [0.0, -10.4]]:
		o.f.append(["diner", q[0], q[1], 0]); if r.randf() < .75: o.p.append([q[0] - .64, q[1], 270, "dine", ""]); if r.randf() < .6: o.p.append([q[0] + .64, q[1], 90, "chatsit", ""])
	o.pts.append_array([[7.6, .5, "ICE CREAM", "buy:icecream"]]); o.p.append_array([[7.6, 2.6, 0, "serve", "staff"], [-2.8, 15.8, 200, "guard", "guard"], [-15.0, 7.2, 180, "talk", ""], [-14.2, 7.6, 100, "talk2", ""], [-10.8, 12.6, 40, "phone", ""], [11.4, 6.2, 270, "talk", ""], [10.4, 6.0, 90, "talk2", ""], [18.0, .8, 90, "browse", ""], [-19.0, -2.0, 90, "idle", ""], [3.8, 11.6, 150, "phone", ""], [-3.4, -1.0, 60, "idle", ""], [2.0, -4.4, 300, "tea", ""], [17.2, 14.0, 180, "idle", ""]])
	for x: float in [-18.0, -9.0, 0.0, 9.0, 18.0]: for z: float in [-3.5, 4.5, 12.5]: o.lamps.append(["striplight", x, z])
	for x: float in [-7.0, 0.0, 7.0]: o.lamps.append(["pendant", x, -12.0])

# ---------------------------------------------------------------- hotels: a desk, a fire, a bar, and the lift
static func _hotel(o: Dictionary, r: RandomNumberGenerator, at: int) -> void:
	var c: Array = [["2f5a7a", "e8d9b8", "5a3622", "e9ecee", "d8b45a", "241a16"], ["b8604a", "efe2c4", "8a5a34", "e9ecee", "d9a441", "3a2a22"], ["5f7f94", "f0ece2", "a87a4a", "f2f2ee", "c0a060", "2f343a"], ["2f8a8a", "e4ece8", "b98a58", "e9ecee", "e0a94a", "24302f"], ["6a4f8a", "d8cfe0", "8a6a4a", "e4e6e8", "e0a94a", "2a2430"]][at % 5]; o.pal = c
	var wl: Array = [[6, "33566e", "000001"], [6, "d8b89a", "000000"], [6, "e4e6de", "000000"], [3, "4f9a9a", "000000"], [0, "cfc4d8", "000000"]][at % 5]
	o.rooms = [["lobby", -11.0, -7.0, 14.0, 14.0, wl, [25, "e8e4da", "b09a78"]], ["bar", 3.0, -7.0, 8.0, 14.0, wl, [24, "6b4326", "000000"]]]; o.gaps = [[0, 1, -1.5, 3.5, 2.7]]; o.rooms[0][1] = -11.0
	o.f = [["counter", -6.6, -4.4, 0], ["shelf_cu", -8.3, -6.7, 0], ["keys_", 0, 0, 0], ["gclock", -4.4, -6.7, 0], ["rug_f", -1.0, 2.0, 0], ["sofa_ch", -8.6, 6.3, 180], ["coffee_g", -8.6, 5.0, 0], ["arm_w", -10.4, 3.4, 90], ["arm_w", -10.4, 1.8, 90], ["fire_m", -10.6, -1.0, 90], ["plant_l", -10.2, 6.2, 0], ["plant_l", 2.2, 6.2, 0], ["plant_l", 2.2, -6.2, 0], ["leaflets", -4.0, 6.7, 180], ["lamp_f", -6.9, 6.3, 0], ["vase", -2.2, 2.0, 0], ["bar", 8.4, -3.0, 270], ["backbar", 10.7, -3.0, 270], ["diner", 5.0, 3.4, 0], ["diner", 8.8, 3.4, 0], ["diner", 5.0, 5.8, 0], ["diner", 8.8, 5.8, 0], ["piano", 5.0, -6.0, 0]].filter(func(q): return q[0] != "keys_" and q[0] != "vase")
	o.p = [[-6.6, -5.3, 180, "serve", "staff"], [9.9, -3.0, 90, "serve", "staff"], [-4.2, 2.8, 200, "phone", ""], [-7.9, 6.2, 180, "chatsit", ""], [4.36, 3.4, 270, "dine", ""], [5.64, 3.4, 90, "chatsit", ""], [8.16, 5.8, 270, "dine", ""]]
	o.pts = [[-6.6, -3.3, "RECEPTION", "frontdesk"], [6.9, -3.0, "ORDER A DRINK", "shop:pub"], [.8, -5.9, "THE LIFT", "lift"]]; o.w = [[0, 0, .8, "trim_d"], [0, 0, -6.4, "pic_sea"], [0, 3, 4.8, "pic_por"], [0, 2, -5.6, "pic_abs"], [1, 1, 4.6, "pic_por"], [1, 0, 8.0, "pic_abs"]]
	for x: float in [-7.5, -1.0]: for z: float in [-3.0, 3.5]: o.lamps.append(["chand", x, z])
	for z: float in [-3.0, 4.5]: o.lamps.append(["pendant", 6.6, z])

# ---------------------------------------------------------------- offices, and flats: what is at the bottom of a tower
static func _offices(o: Dictionary, _r: RandomNumberGenerator, at: int) -> void:
	var c: Array = [["3f6f8f", "cfd6da", "8a8f98", "e9ecee", "4ac0cf", "23303c"], ["2f7f78", "dfe6e4", "b98a58", "e9ecee", "e0a94a", "2a3230"], ["6f5a8a", "dcd8e4", "8a8f98", "e9ecee", "d98a4a", "2c2838"], ["8a5a3a", "e8dcc8", "7a5232", "e9ecee", "c0a060", "2b2624"]][at % 4]; o.pal = c; var wl := [0, ["d3dde4", "d6e4e0", "dcd8e4", "e6dccb"][at % 4], "000000"]
	o.rooms = [["lobby", -9.0, -6.0, 18.0, 12.0, wl, [25, "e4e8ea", "aab6bc"]], ["desks", -9.0, -15.0, 18.0, 9.0, wl, [21, ["5f7486", "5a7a74", "6a6480", "7a6a58"][at % 4], "000000"]]]; o.gaps = [[0, 1, -7.6, -5.0, 2.5]]
	o.f = [["counter", 0, -3.0, 0], ["plant_l", -8.2, 5.2, 0], ["plant_l", 8.2, 5.2, 0], ["sofa_3", -8.4, 1.4, 90], ["coffee_g", -7.0, 1.4, 90], ["sofa_3", 8.4, 1.4, 270], ["coffee_g", 7.0, 1.4, 90], ["leaflets", 4.6, 5.7, 180], ["cooler", 8.6, -2.0, 270], ["coffeem", 6.6, -5.5, 0], ["ropes", -3.6, -3.0, 0]]
	for x: float in [-6.2, -2.0, 2.2, 6.4]: o.f.append(["deskpc", x, -9.4, 0]); o.f.append(["deskpc", x, -12.6, 0]); o.p.append([x, -10.3, 180, "type", ""]); if x > -3.0: o.p.append([x, -13.5, 180, "type", ""])
	o.f.append_array([["printer", 8.4, -7.2, 270], ["filing", -8.4, -10.8, 90], ["plant_l", 8.2, -14.2, 0]]); o.p.append_array([[0, -3.95, 180, "idle", "clerk"], [6.4, -4.5, 0, "tea", ""], [5.3, -4.4, 250, "talk", ""], [-4.2, 3.4, 160, "phone", ""], [-8.2, .9, 270, "chatsit", ""]])
	var pts: Array = [[["BANKING", "bank"], ["BUSINESSES FOR SALE", "bizlist"]], [["FIND A JOB", "jobs"]], [["HOMES FOR SALE", "estate"], ["MY PORTFOLIO", "portfolio"]], [["FIND A JOB", "jobs"], ["BANKING", "bank"]]][at % 4]
	for i in pts.size(): o.pts.append([[-.9, 1.3][i], -1.9, pts[i][0], pts[i][1]])
	o.w = [[0, 0, 4.0, "clock"], [0, 0, -2.8, "pic_abs"], [0, 1, 3.6, "pic_abs"], [0, 3, 3.8, "pic_abs"], [1, 0, -4.0, "board"], [1, 1, -11.0, "noticeb"], [0, 2, -4.6, "noticeb"]]
	for x: float in [-6.0, 0.0, 6.0]: for z: float in [-12.6, -8.6, -3.0, 2.8]: o.lamps.append(["striplight", x, z])
static func _block(o: Dictionary, _r: RandomNumberGenerator, at: int) -> void:
	o.pal = [["4f7f94", "d8c8a8", "8a5a3a", "e4e4de", "c9603c", "33302c"], ["2f6f80", "e4d8bc", "a87a4a", "e9ecee", "e0a94a", "2a3034"], ["7a4f5a", "e4d0c4", "8a6a4a", "e9e6de", "c0a060", "2c2628"], ["4a7a5a", "e2dac4", "a87c4c", "e4e8e2", "d98a6a", "2c302a"]][at % 4]; var wl := [4, ["c4d2d6", "d9e2de", "e0d0cc", "d2dccc"][at % 4], "f1efe4"]
	o.rooms = [["hall", -7.0, -5.0, 14.0, 10.0, wl, [22, "dfe0d8", ["5f7f94", "4f8a8a", "8a5a64", "5f8a6a"][at % 4]]]]
	o.f = [["lockers", -6.6, -2.8, 90], ["lockers", -6.6, -1.1, 90], ["bench", -6.5, 2.0, 90], ["plant_l", -6.2, 4.2, 0], ["plant_l", 6.2, 4.2, 0], ["desk", 5.0, -2.6, 270], ["radiator", 6.8, 2.0, 270], ["bike_x", -4.2, -4.3, 90], ["boxes", 3.0, -4.6, 0], ["hoover", 4.2, -4.5, 0], ["rug_f", 0, 2.4, 0]]
	o.p = [[6.1, -2.6, 90, "read", "staff"], [-1.4, 1.2, 100, "talk", ""], [-2.5, 1.0, 280, "talk2", ""], [2.6, 2.8, 190, "phone", ""]]; o.pts = [[-5.4, -1.8, "POST BOXES", "postbox"], [0, -3.9, "THE LIFT", "lift"], [3.6, -2.6, "THE PORTER", "porter"]]
	o.w = [[0, 0, 0, "trim_d"], [0, 0, -2.0, "noticeb"], [0, 0, 1.8, "w_x_exit"], [0, 1, -.2, "pic_sea"], [0, 3, 3.6, "pic_abs"], [0, 2, 3.0, "clock"]]; for x: float in [-3.5, 3.5]: for z: float in [-2.5, 2.5]: o.lamps.append(["striplight", x, z])

# ---------------------------------------------------------------- the university: an atrium, a lecture hall, a library with nobody whispering
static func _uni(o: Dictionary, r: RandomNumberGenerator) -> void:
	o.pal = ["6b2350", "e4dcc8", "a87a4a", "e9ecee", "d9a441", "2a2026"]; var wl := [0, "e2dfd6", "000000"]
	o.rooms = [["atrium", -8.0, -8.0, 16.0, 16.0, wl, [25, "e6e4de", "a89a8a"]], ["hall", -24.0, -8.0, 16.0, 16.0, [3, "8a5a6e", "000000"], [21, "5a4654", "000000"]], ["books", 8.0, -8.0, 16.0, 16.0, [3, "4a5f5a", "000001"], [24, "8a5a34", "000000"]]]; o.gaps = [[0, 1, .5, 3.5, 2.7], [0, 2, .5, 3.5, 2.7]]
	o.f = [["counter", 0, -5.4, 0], ["plant_l", -7.0, 7.0, 0], ["plant_l", 7.0, 7.0, 0], ["globe", 0, 1.2, 0], ["rug_r", 0, 1.2, 0], ["sofa_3", -7.4, -3.6, 90], ["coffee_g", -6.0, -3.6, 90], ["vending", 7.5, -5.4, 270], ["vending", 7.5, -4.3, 270], ["coffeem", 5.0, -7.5, 0], ["leaflets", 4.2, 7.7, 180], ["diner", 4.6, -2.6, 0], ["skel", -5.6, -7.4, 0], ["board", -16.0, -7.9, 0], ["lectern", -16.0, -6.2, 0]]
	for x: float in [-21.4, -17.8, -14.2, -10.6]: for z: float in [-3.4, -.6, 5.4]: o.f.append(["pupil", x, z, 0]); if r.randf() < .6: o.p.append([x, z + .7, 0, "sit", ""])
	for x: float in [10.2, 13.8, 17.4, 21.0]: o.f.append(["bookw", x + .4, -7.5, 0])
	for z: float in [-3.8, 5.4]: o.f.append(["bookw", 23.5, z, 270])
	o.f.append_array([["ltable", 12.6, -3.4, 0], ["ltable", 18.6, -3.4, 0], ["ltable", 12.6, 5.4, 0], ["ltable", 18.6, 5.4, 0], ["btrolley", 15.6, 1.6, 0], ["cardcat", 22.6, 1.2, 270], ["lamp_f", 9.0, 7.2, 0]])
	o.p.append_array([[0, -6.4, 180, "idle", "clerk"], [-16.0, -7.0, 180, "talk", "staff"], [5.0, -6.4, 0, "tea", ""], [3.96, -2.6, 270, "chatsit", ""], [5.24, -2.6, 90, "dine", ""], [-3.4, 3.6, 120, "talk", ""], [-4.4, 3.9, 290, "talk2", ""], [2.6, 5.4, 200, "phone", ""], [14.2, -6.4, 0, "browse", ""], [12.0, -4.15, 180, "read", ""], [18.6, 6.2, 0, "read", ""], [21.8, 5.0, 270, "browse", ""]])
	o.pts = [[-1.0, -4.3, "ENROL / COURSES", "enrol"], [1.4, -4.3, "SIT THE EXAM", "exam"], [-16.0, 2.4, "GO TO CLASS", "class"], [15.6, -2.2, "STUDY", "library"], [-6.6, 2.0, "RANKINGS BOARD", "board"]]
	o.w = [[0, 0, -3.2, "w_c_map"], [0, 0, 2.8, "clock"], [0, 3, 5.4, "noticeb"], [0, 1, 5.4, "w_c_time"], [1, 3, 0, "pic_por"], [1, 0, -20.4, "w_e_homes"], [2, 2, 16.0, "w_l_quiet"], [1, 2, -16.0, "pic_3"]]; o.w[5][3] = "poster_a"
	for x: float in [-20.0, -12.0, -4.0, 4.0, 12.0, 20.0]: for z: float in [-4.0, 4.0]: o.lamps.append(["striplight", x, z])

# ---------------------------------------------------------------- the city hospital
static func _royal(o: Dictionary, r: RandomNumberGenerator) -> void:
	o.pal = ["5fa8b4", "9fd0d8", "c9d2d4", "eef2f2", "4ab0b8", "4a555c"]; var wl := [4, "d5e6ea", "e9f2f3"]; var fl := [23, "cfe0e2", "a9c8cc"]
	o.rooms = [["wait", -10.0, -7.0, 20.0, 14.0, wl, fl], ["ward", -10.0, -18.0, 20.0, 11.0, wl, fl], ["tea", 10.0, -7.0, 9.0, 14.0, [0, "f0e4cf", "000000"], [22, "e9dcc4", "7f9a9c"]]]; o.gaps = [[0, 1, -1.5, 1.5, 2.6], [0, 2, -1.0, 2.0, 2.6]]
	o.f = [["counter", -5.6, -4.4, 0], ["leaflets", 4.6, 6.7, 180], ["plant_l", -9.0, 6.0, 0], ["plant_l", 9.0, 6.0, 0], ["wheelc", 3.4, -6.2, 0], ["wheelc", 4.5, -6.2, 0], ["cooler", 9.6, -4.6, 270], ["vending", 9.5, 4.0, 270], ["drip", 6.4, -6.4, 0]]
	for x: float in [-8.0, -5.0, 5.0]: for z: float in [1.0, 3.2]: o.f.append(["bench", x, z, 0]); if r.randf() < .6: o.p.append([x - .4, z, 180, ["sad", "phone", "read"][r.randi() % 3] if false else "chatsit", ""])
	for x: float in [-8.0, -5.4, -2.8, 2.8, 5.4, 8.0]: o.f.append(["ward", x, -16.7, 0])
	o.f.append_array([["ward", -8.0, -9.2, 180], ["ward", -5.4, -9.2, 180], ["screenm", -3.4, -12.8, 90], ["desk", 5.6, -9.6, 0], ["shelf_cu", 8.8, -7.4, 180], ["basin", 9.6, -10.6, 270], ["drip", 4.1, -17.3, 0], ["drip", -6.7, -17.3, 0], ["counter", 15.6, -4.4, 0], ["cakecab", 12.0, -5.0, 0], ["coffeem", 15.6, -6.5, 0], ["diner", 12.4, 1.6, 0], ["diner", 16.2, 1.6, 0], ["diner", 12.4, 4.8, 0], ["diner", 16.2, 4.8, 0], ["plant_l", 18.2, 6.2, 0]])
	o.p.append_array([[-5.6, -5.3, 180, "type", "staff"], [5.6, -10.6, 180, "type", "staff"], [-1.4, -14.4, 60, "talk", "staff"], [1.4, -15.2, 0, "browse", "staff"], [15.6, -5.3, 180, "serve", "clerk"], [11.76, 1.6, 270, "dine", ""], [16.84, 4.8, 90, "chatsit", ""], [2.0, -1.0, 150, "phone", ""], [1.2, 3.4, 200, "idle", ""]])
	o.pts = [[-5.6, -3.3, "GET PATCHED UP", "heal"], [15.6, -3.3, "THE CANTEEN", "shop:cafe"]]; o.w = [[0, 0, -8.0, "clock"], [0, 0, -3.4, "w_h_hands"], [0, 3, 0, "poster_b"], [0, 3, 4.6, "noticeb"], [1, 3, -13.4, "poster_b"], [1, 0, 0, "clock"], [2, 1, 0, "pic_sea"], [2, 0, 12.4, "pic_abs"]]
	for x: float in [-6.5, 0.0, 6.5]: for z: float in [-15.0, -10.0, -3.0, 3.0]: o.lamps.append(["striplight", x, z])
	for z: float in [-2.5, 3.2]: o.lamps.append(["pendant", 14.4, z])

# ---------------------------------------------------------------- the leisure centre: weights, bags, mats, and a cafe that sells chips
static func _leisure(o: Dictionary, r: RandomNumberGenerator) -> void:
	o.pal = ["b3202f", "e8e4dc", "8a8f98", "e4e8ea", "4ac0cf", "23252b"]; var wl := [4, "c9484f", "eceeec"]
	o.rooms = [["desk", -8.0, -5.0, 16.0, 12.0, wl, [22, "dfe3e4", "7f8f98"]], ["gym", -22.0, -5.0, 14.0, 12.0, [9, "5f6c78", "000000"], [26, "6a727a", "000000"]], ["fight", -22.0, -15.0, 22.0, 10.0, [9, "4a3a44", "000000"], [26, "5a5f68", "000000"]], ["play", 8.0, -5.0, 13.0, 12.0, [10, "2f3a6a", "000001"], [28, "20223f", "000000"]]]; o.gaps = [[0, 1, .4, 3.4, 2.6], [0, 2, -7.0, -4.4, 2.6], [1, 2, -16.4, -13.6, 2.6], [0, 3, .4, 3.4, 2.6]]
	o.f = [["counter", 1.6, -2.4, 0], ["fryer", .4, -4.5, 0], ["drinkf", 3.4, -4.5, 0], ["diner", 5.8, 5.4, 0], ["diner", 3.0, 5.4, 0], ["plant_l", -7.2, 6.2, 0], ["leaflets", -4.4, 6.7, 180], ["lockers", -7.0, -4.6, 0]].filter(func(q): return q[0] != "lockers")
	o.f.append_array([["tread", -20.6, -3.0, 0], ["tread", -19.0, -3.0, 0], ["tread", -17.4, -3.0, 0], ["bike_x", -11.6, -3.8, 0], ["bike_x", -10.4, -3.8, 0], ["weights", -20.6, 4.2, 180], ["weights", -17.6, 4.2, 180], ["weights", -14.6, 4.2, 180], ["dumbr", -10.4, 6.5, 180], ["mirror_3", -21.6, .6, 90], ["cooler", -8.5, 5.0, 270], ["mat_b", -18.0, -10.6, 0], ["mat_b", -14.6, -10.6, 0], ["bagp", -9.4, -12.6, 0], ["bagp", -7.2, -12.6, 0], ["bagp", -5.0, -12.6, 0], ["lockers", -1.0, -14.4, 0], ["lockers", -2.8, -14.4, 0], ["bench", -2.0, -11.4, 0], ["dumbr", -20.4, -14.6, 0], ["hoops", 10.0, -3.7, 0], ["skee", 11.6, -3.5, 0], ["dancem", 13.8, -3.8, 0], ["racer", 16.0, -3.8, 0], ["racer", 17.2, -3.8, 0], ["arcade", 20.4, -2.4, 270], ["arcade", 20.4, -1.4, 270], ["arcade", 20.4, -.4, 270], ["airh", 12.6, 2.6, 0], ["pool", 17.2, 2.6, 0], ["claw", 20.3, 1.0, 270], ["claw", 20.3, 2.2, 270], ["pinball", 10.0, 6.1, 180], ["pinball", 11.2, 6.1, 180], ["whack", 13.4, 6.4, 180], ["punchb", 15.4, 6.4, 180], ["vending", 18.4, 6.5, 180]])
	o.p = [[1.6, -3.3, 180, "serve", "clerk"], [-19.0, -2.6, 0, "run", ""], [-17.6, 3.2, 0, "lift", ""], [-9.4, -11.6, 0, "guard", ""], [-5.0, -11.6, 0, "guard", ""], [5.16, 5.4, 270, "dine", ""], [-12.6, 1.6, 60, "talk", ""], [-11.6, 1.4, 240, "talk2", ""], [19.3, -1.4, 270, "use", ""], [13.8, 1.0, 180, "cheer", ""], [15.4, 2.6, 270, "foldarms", ""]]; if r.randf() < .5: o.p.append([-16.2, -8.6, 180, "guard", ""])
	o.pts = [[.4, -1.3, "CHIPS AND A DRINK", "shop:chippy"], [-17.6, 2.4, "LIFT WEIGHTS", "train:strength"], [-17.4, -1.4, "TREADMILL", "train:fitness"], [-7.2, -11.2, "HEAVY BAG", "train:brawling"], [17.2, 4.2, "PLAY POOL", "poolbet"]]
	o.w = [[0, 0, -2.0, "clock"], [0, 2, 5.0, "poster_a"], [1, 0, -14.8, "poster_a"], [1, 2, -13.0, "poster_b"], [2, 0, -12.0, "poster_a"], [3, 2, 19.8, "neonfish"], [3, 0, 18.8, "poster"]]; o.w.remove_at(5)
	for q: Array in [[-4, -2], [4, -2], [-4, 3.5], [4, 3.5], [-18, -2], [-12, -2], [-18, 3.5], [-12, 3.5], [-18, -10], [-11, -10], [-4, -10], [11.5, -1.5], [17.5, -1.5], [11.5, 4], [17.5, 4]]: o.lamps.append(["striplight", q[0], q[1]])

static func _highschool(o: Dictionary, r: RandomNumberGenerator, at: int) -> void:
	o.pal = [["2a3560", "e4dcc8", "b98a58", "dfe4e2", "e0a94a", "2f343a"], ["2d6f5a", "e4dcc8", "a87a4a", "dfe4e2", "d98a4a", "2a302c"]][at % 2]; var wl := [4, ["b4c4d4", "b8d0c0"][at % 2], "ece9de"]
	o.rooms = [["hall", -6.0, -6.0, 12.0, 12.0, wl, [20, "b58a5a", "000000"]], ["class", -19.0, -6.0, 13.0, 12.0, wl, [23, "c4b8a0", "a89a80"]], ["books", 6.0, -6.0, 11.0, 12.0, [3, "5a7a74", "000000"], [21, "5f7486", "000000"]]]; o.gaps = [[0, 1, .5, 3.0, 2.5], [0, 2, .5, 3.0, 2.5]]
	o.f = [["counter", 0, -3.4, 0], ["plant_l", -5.2, 5.2, 0], ["bench", 5.5, 4.6, 270], ["bench", -5.5, -1.6, 90], ["board", -12.4, -5.9, 0], ["desk", -12.4, -3.8, 180], ["globe", -7.4, -5.3, 0], ["skel", -18.2, -5.2, 0], ["bookw", 9.4, -5.5, 0], ["bookw", 13.0, -5.5, 0], ["bookw", 16.5, -1.2, 270], ["ltable", 11.0, -1.4, 0], ["ltable", 11.0, 3.8, 0], ["btrolley", 14.8, 3.6, 0], ["bean", 15.8, 4.9, 0]]
	for x: float in [-17.4, -14.8, -12.2, -9.6]: for z: float in [-.6, 4.0]: o.f.append(["pupil", x, z, 0]); if r.randf() < .5: o.p.append([x, z + .7, 0, "sit", ""])
	o.p.append_array([[0, -4.3, 180, "type", "clerk"], [-12.4, -5.0, 180, "talk", "staff"], [2.8, 2.4, 100, "talk", ""], [1.8, 2.2, 280, "talk2", ""], [11.0, -2.2, 180, "read", ""], [15.4, -1.4, 270, "browse", ""]]); o.pts = [[-13.5, 1.8, "SIT IN AT THE BACK", "class"], [13.2, -1.4, "STUDY", "library"]]
	o.w = [[0, 0, -3.6, "trophy"], [0, 0, 3.6, "clock"], [0, 3, 4.4, "noticeb"], [0, 1, -3.4, "pic_por"], [1, 3, 2.0, "w_c_map"], [1, 2, -12.4, "pic_3"], [2, 2, 11.0, "w_l_quiet"]]
	for x: float in [-15.6, -9.4, -3.0, 3.0, 9.0, 14.4]: for z: float in [-3.0, 3.0]: o.lamps.append(["striplight", x, z])
static func _townhall(o: Dictionary, _r: RandomNumberGenerator) -> void:
	o.pal = ["2a3560", "e0d0ac", "4a2c1e", "e4ddcc", "b8923f", "1d1614"]; o.rooms = [["hall", -9.0, -6.0, 18.0, 13.0, [3, "5f7f94", "000001"], [25, "ece6d8", "8a7a68"]], ["council", -9.0, -16.0, 18.0, 10.0, [3, "6a3038", "000001"], [27, "5a2228", "b8923f"]]]; o.gaps = [[0, 1, 4.0, 6.6, 2.7]]
	o.f = [["counter", -3.6, -3.4, 0], ["counter", .1, -3.4, 0], ["bench", -8.5, 2.0, 90], ["bench", 8.5, 2.0, 270], ["bust", -8.3, 5.9, 0], ["bust", 8.3, 5.9, 0], ["pillar", -4.6, 2.2, 0], ["pillar", 4.6, 2.2, 0], ["rug_f", 0, 3.4, 0], ["leaflets", 4.4, 6.7, 180], ["gclock", -8.6, -5.7, 0], ["mtable", -3.0, -11.0, 90], ["mtable", .4, -11.0, 90], ["lectern", -7.6, -11.0, 90], ["bookw", -5.0, -15.5, 0], ["bookw", 5.6, -15.5, 0], ["fire_m", 0, -15.6, 0], ["sofa_ch", 8.4, -11.0, 270]]
	o.p = [[-3.6, -4.3, 180, "type", "clerk"], [.1, -4.3, 180, "serve", "staff"], [-3.4, -1.8, 0, "idle", ""], [-6.8, -8.2, 160, "talk", ""], [2.4, .8, 200, "phone", ""], [5.6, -8.4, 140, "foldarms", ""]]; o.pts = [[-3.6, -2.3, "FIND A JOB", "jobs"], [.1, -2.3, "BUSINESSES FOR SALE", "bizlist"], [-1.3, -8.9, "THE PUBLIC GALLERY", "council"]]
	o.w = [[0, 3, -2.0, "pic_por"], [0, 1, -2.0, "pic_por"], [0, 0, -6.4, "noticeb"], [1, 3, -8.0, "pic_por"], [1, 1, -14.2, "pic_por"], [0, 2, -5.0, "pic_por"]]; for x: float in [-4.5, 4.5]: for z: float in [-11.0, -2.0, 3.6]: o.lamps.append(["chand", x, z])
static func _gloves(o: Dictionary, _r: RandomNumberGenerator) -> void:
	o.pal = ["6b4a38", "d8c8a8", "a5804f", "5a6a74", "d97a4a", "34302c"]; o.rooms = [["works", -11.0, -7.0, 22.0, 14.0, [9, "a4624e", "000000"], [26, "8a8378", "000000"]]]
	for x: float in [-8.0, -4.8, -1.6, 1.6]: for z: float in [-3.0, .4]: o.f.append(["sewing", x, z, 0]); if (x + z) as int % 2 == 0 or z > 0: o.p.append([x, z + .75, 0, "use", "staff"])
	o.f.append_array([["pallet", 6.4, -5.8, 0], ["pallet", 8.4, -5.8, 0], ["boxstack", 9.8, -3.0, 270], ["boxstack", 9.8, -1.0, 270], ["sacktruck", 7.6, -2.0, 30], ["shelfr", -9.0, -6.6, 0], ["shelfr", -6.2, -6.6, 0], ["shelfr", -3.4, -6.6, 0], ["shelfr", -.6, -6.6, 0], ["jackets", 5.4, 1.4, 90], ["counter", 7.6, 3.6, 180], ["bench", -9.8, 4.6, 90], ["cooler", -10.6, 2.4, 90], ["lockers", -7.6, 6.6, 180], ["stand", 4.2, 5.4, 0]]); o.p.append_array([[7.6, 4.6, 0, "idle", "clerk"], [8.4, -3.6, 60, "lift", "staff"]]); o.pts = [[4.2, 3.9, "A PAIR OF GLOVES", "gloves"]]
	o.w = [[0, 3, 0, "noticeb"], [0, 0, 3.0, "clock"], [0, 1, 4.0, "toolwall"], [0, 2, 9.0, "poster_b"]]; for x: float in [-7.5, 0.0, 7.5]: for z: float in [-4.0, .5, 4.6]: o.lamps.append(["striplight", x, z])
static func _customs(o: Dictionary, r: RandomNumberGenerator) -> void:
	o.pal = ["2f4a5a", "c9a86a", "5a3622", "4a5f58", "c0a060", "1f1a16"]; o.rooms = [["bar", -8.0, -6.0, 16.0, 12.0, [3, "2f4a52", "000001"], [24, "6b4326", "000000"]]]
	o.f = [["bar", -3.6, -3.6, 0], ["backbar", -3.6, -5.7, 0], ["fire_s", 6.6, -5.5, 0], ["arm_w", 5.2, -3.6, 150], ["arm_w", 7.2, -3.4, 230], ["shipc", -7.4, 4.8, 90], ["barrels", 2.0, -5.3, 0], ["plant_l", 7.2, 5.2, 0], ["shipwheel", 0, 0, 0]].filter(func(q): return q[0] != "shipwheel"); for q: Array in [[-5.6, 1.2], [-1.8, 1.2], [4.4, .8], [-5.0, 4.4], [4.6, 4.2]]:
		o.f.append(["diner", q[0], q[1], 0]); if r.randf() < .7: o.p.append([q[0] - .64, q[1], 270, "dine", ""]); if r.randf() < .6: o.p.append([q[0] + .64, q[1], 90, "chatsit", ""])
	o.p.append_array([[-3.6, -4.9, 180, "serve", "clerk"], [1.0, -1.8, 200, "talk", ""], [1.9, -2.2, 60, "talk2", ""]]); o.pts = [[-3.6, -2.2, "ORDER", "shop:pub"], [6.2, -2.2, "PICK A FIGHT", "barfight"]]
	o.w = [[0, 0, 4.2, "shipwheel"], [0, 3, 0, "pic_sea"], [0, 1, 1.8, "pic_sea"], [0, 2, -4.0, "pic_por"], [0, 3, -3.4, "pic_por"]]; for x: float in [-4.5, 0.0, 4.5]: for z: float in [-2.0, 2.8]: o.lamps.append(["pendant", x, z])

# ---------------------------------------------------------------- putting it up
static func rooms(I: Interior, g: Dictionary) -> void:
	var hw := I.size * .5; var P := I.plan
	for q in g.rooms: var R := P._room(q[0], Rect2(q[1], q[2], q[3], q[4])); R.ext = [true, true, true, true]; P.rooms.append(R); I._floor(R.r, q[6])
	P.rooms[0].gaps[2].append([-.62, .62])
	for u in g.units: # the wall opens where a shopfront stands in it
		for R in P.rooms:
			var r: Rect2 = R.r; var s := 0 if absf(u.at.z - r.position.y) < .01 and u.out.z > .5 else 1 if absf(u.at.x - r.end.x) < .01 and u.out.x < -.5 else 2 if absf(u.at.z - r.end.y) < .01 and u.out.z < -.5 else 3 if absf(u.at.x - r.position.x) < .01 and u.out.x > .5 else -1; var t: float = u.at.x if s % 2 == 0 else u.at.z
			if s >= 0 and t > (r.position.x if s % 2 == 0 else r.position.y) and t < (r.end.x if s % 2 == 0 else r.end.y): R.gaps[s].append([t - u.w * .5, t + u.w * .5, 99.0])
	for q in g.gaps: # which side of the first the second is on
		var a: Rect2 = P.rooms[q[0]].r; var b: Rect2 = P.rooms[q[1]].r; var s := 0 if absf(b.end.y - a.position.y) < .01 else (1 if absf(b.position.x - a.end.x) < .01 else (2 if absf(b.position.y - a.end.y) < .01 else 3))
		P.rooms[q[0]].gaps[s].append([q[2], q[3], q[4]]); P.rooms[q[1]].gaps[(s + 2) % 4].append([q[2], q[3], q[4]])
	for i in g.rooms.size(): for s in 4: I._side(i, P.rooms[i], s, g.rooms[i][5])
	for q in g.w: P.hang.append([q[0], q[1], q[3], float(q[2])])
	if g.units.is_empty(): for s: float in [-1.0, 1.0]: if hw.x > 3.4: P.win.append([0, 2, "shopwin", s * 3.0])
static func branch(id: String, i: int) -> Array: ## which of its names the shop has here, and the mesh with that board
	var alt: Array = Street.names().get(id, []); if id == "surf" or alt.is_empty(): return [Town.nice(Street.info[id].name), id]
	var n := i % alt.size(); return [Town.nice(alt[n].n), "%s~%d" % [id, n + 1] if not alt[n].m.is_empty() else id]
static var _low := {}
static func low(m: ArrayMesh, k: String, top: float) -> ArrayMesh: ## a shopfront with nothing over it
	if _low.has(k): return _low[k]
	var o := ArrayMesh.new()
	for i in m.get_surface_count():
		var a := m.surface_get_arrays(i); var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; for j in V.size(): if V[j].y > top: V[j].y = top
		a[Mesh.ARRAY_VERTEX] = V; o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, m.surface_get_format(i) & ~Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES); o.surface_set_material(i, m.surface_get_material(i))
	_low[k] = o; return o
static func dress(I: Interior, g: Dictionary) -> void: ## what is not furniture
	var b := base(I.key); I.fronts_ = []
	for i in g.units.size():
		var u: Dictionary = g.units[i]; var nm := branch(u.id, i); var x := Transform3D(Basis(Vector3.UP, atan2(-u.out.x, -u.out.z)), u.at + u.out * .10); var n := Node3D.new(); I.add_child(n); n.transform = x; var inf: Dictionary = Street.info[u.id]
		for q in [low(Street.mesh("shops", nm[1]), nm[1], I.hi), low(Street.mesh("inside", u.id), "in/" + u.id, I.hi)]: var mi := MeshInstance3D.new(); mi.mesh = q; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(mi)
		I.fronts_.append({n = n, at = u.at, out = u.out}); var c := u.at - u.out * .25 as Vector3; I._col(c + Vector3(0, 1.5, 0), Vector3(u.w, 3.0, .9), x.basis.get_euler().y)
		var k: String = Town.PLACE[u.id][0] if Town.PLACE.has(u.id) else u.id; var door: Vector3 = x * Vector3(inf.door, 0, -.95)
		I.pts.append({pos = Vector3(door.x, 0, door.z), label = nm[0].to_upper(), act = "unit:%s:%d" % [k, i], r = 1.35, spot = Vector3(door.x, 0, door.z) + u.out * .5, out = u.out, nm = nm[0]})
	if b == "meridian": _wheel(I, Vector3(6.9, 0, -3.35)); var car := Car.make("sport", "d8b45a"); I.add_child(car); car.position = Vector3(0, .24, 8.0); car.rotation.y = .5; car.process_mode = Node.PROCESS_MODE_DISABLED; I._col(Vector3(0, .8, 8.0), Vector3(3.4, 1.6, 4.4))
static func _wheel(I: Interior, p: Vector3) -> void: ## the big wheel, standing against the wall
	var m := MK.new(); m.cyl(Vector3(0, 1.72, -.05), Vector3(0, 1.72, .02), 1.36, 1.36, 48, Color("7a4320")); m.box(Vector3(0, .35, .0), Vector3(1.9, .7, .5), Color("3a1f2c")); m.box(Vector3(0, .72, .0), Vector3(2.0, .06, .58), Color("c0a060")); m.cyl(Vector3(0, 1.72, .02), Vector3(0, 1.72, .12), .12, .07, 20, Color("d8a03a")); m.cyl(Vector3(0, 3.16, .08), Vector3(0, 2.86, .08), .05, .008, 10, Color("f4ecdc")); m.ball(Vector3(0, 3.16, .08), Vector3.ONE * .07, Color("d8323c"), 12, 8)
	var n := MeshInstance3D.new(); n.mesh = m.commit(Mats.toon(.004)); I.add_child(n); n.position = p; var d := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * 2.56; d.mesh = q; d.material_override = Cab.flat(Color.WHITE, load("res://assets/slots/bigwheel.webp")); (d.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; d.position = p + Vector3(0, 1.72, .035); d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; I.add_child(d); I.spin_ = d; I._col(p + Vector3(0, 1, 0), Vector3(2.0, 2.0, .7))

# ---------------------------------------------------------------- what there is to do in them
static func member() -> bool: return G.lvl("gambling") >= (15 if Perk.on("ga_rope") else 25) or G.s.friends.vinny[0] >= 3
static func act(w: World, k: String, a: String, d) -> void:
	match k:
		"unit": var i := int(str(d.act).get_slice(":", 2)); var t := a; await w.go_in(t, {pos = w.in_place.pos, out = w.in_place.out, name = d.nm, n = 3 + i, uid = "unit:%s:%d" % [w.in_key, i], hall = w.in_key, spot = d.spot, look = d.out})
		"high": await _high(w, a)
		"highm":
			if not _rope(): return
			G.save(); await Fruity.play(Array(a.split("+")), w, "vip")
		"members": await _members(w)
		"raffle": await _raffle(w)
		"frontdesk", "lift":
			var b: Dictionary = {}; var id := int(w.town.places.get(w.in_key, {}).get("b", -1)); if id >= 0: b = w.town.buildings[id]
			if base(w.in_key) != "hotel":
				if G.s.props.has(str(id)): await w.go_in("home", {pos = b.door, out = b.out, name = b.name}, int(b.tier), id); return
				UI.toast(["It wants a key fob. You haven't got one.", "Out of order. Sorry for any inconvenience.", "A woman gets out with a very small dog. The doors close."][int(G.s.day) % 3], UI.MUTE); return
			if Stays.at(b): await Stays.enter(w, b)
			elif k == "lift": UI.toast("Rooms are for guests. The desk's over there.", UI.MUTE)
			else: await Stays.desk(w, b); if Stays.at(b): UI.toast("Your room's up in the lift.", UI.TEAL)
		"postbox": await UI.note("Post boxes", ["Forty little doors. Number 12 is so full it won't shut.", "Somebody has written STOP TAKING MY PARCELS, DEREK. Under it: NO.", "A card for the wrong flat, a menu for a place that shut, and a wasp."][int(G.s.day) % 3])
		"porter": G.s.needs.social = minf(100.0, G.s.needs.social + 5.0); await UI.talk("THE PORTER", [["Nineteen floors, one lift, and me. I've been here since it was new.", "Flat 30 has a parrot. Flat 31 has a solicitor. You can see where that's going.", "If you're after a flat, it's the estate agent you want. I only do bulbs."][int(G.s.day) % 3]], {col = UI.TEAL}); G.advance(5)
		"council":
			if int(G.s.flags.get("council", -1)) == int(G.s.day): UI.toast("They've gone to lunch. It's a long one.", UI.MUTE); return
			G.s.flags.council = int(G.s.day); G.add_xp("law", 40); G.add_xp("business", 20); await UI.pass_time("Forty minutes on bins, twenty on a bench", 60); UI.toast("You understand planning permission slightly better than you did.", UI.TEAL)
		"gloves":
			if G.s.flags.has("gloves"): UI.toast("You've got a pair. They'll outlive you.", UI.MUTE); return
			if await UI.yes("A pair of Pitards", "Hand cut, hand stitched, and warm as toast. £65 from the factory, and twice that anywhere else.", "BUY THEM", "NOT TODAY") and G.pay(65.0): G.s.flags.gloves = 1; Au.play("cash"); UI.toast("Your hands won't get cold any more.", UI.TEAL)
static func _rope() -> bool:
	if member(): return true
	Au.play("no"); UI.toast("\"Members only in here.\" Get Gambling to 25, or get in with Vinny.", UI.CORAL); return false
static func _high(w: World, a: String) -> void:
	if not _rope(): return
	G.save(); if a != "": await Felt.play(a, w, 1); return
	var rich: bool = G.s.cash >= 5000.0; var ks := ["blackjack", "baccarat", "roulette", "craps", "brag", "sicbo", "war", "poker"]; var i := await UI.menu("The Black Room", [{t = "BLACKJACK", sub = "Pays three to two", off = not rich}, {t = "BACCARAT", sub = "Player, banker or tie", off = not rich}, {t = "ROULETTE", sub = "One zero, no hurry", off = not rich}, {t = "CRAPS", sub = "Your dice, your throw", off = not rich}, {t = "THREE CARD BRAG", sub = "You against Vesper", off = not rich}, {t = "SIC BO", sub = "Three dice under a dome", off = not rich}, {t = "HIGH CARD", sub = "One card each. That's all it is", off = not rich}, {t = "HOLD'EM", sub = "£40,000 to sit down", off = G.s.cash < 40000.0}], {hue = Color("c8a040"), sub = "Chips from £500 to £25,000. Limit £250,000 a bet" if rich else "They want to see £5,000 before they open the door"})
	if i >= 0: await Felt.play(ks[i], w, 2)
static func _members(w: World) -> void:
	var l: int = G.lvl("gambling"); var had: bool = int(G.s.flags.get("mer_day", -1)) == int(G.s.day)
	var i := await UI.menu("Members' desk", [{t = "TODAY'S FREE CARD", sub = "Turn one over. It's always worth something" if not had else "You've had today's. Back tomorrow", off = had, col = UI.ACID}, {t = "THE HIGH ROOM", sub = "It's yours whenever you like. Chips from £25 to £1,000" if member() else "Gambling level %d of 25, or a word from Vinny" % l}, {t = "THE BLACK ROOM", sub = "Ask at the far end of the high room, with £5,000 on you"}], {hue = Color("c8a040"), sub = "\"Good evening. Welcome to the Meridian.\"" if G.h() >= 17.0 else "\"Good to see you. Welcome to the Meridian.\""})
	if i == 0:
		G.s.flags.mer_day = int(G.s.day); var v: float = [2.0, 2.0, 5.0, 5.0, 5.0, 10.0, 10.0, 20.0, 50.0, 200.0].pick_random() * (2.0 if member() else 1.0); Au.play("flip"); G.s.cash += v; await UI.splash(G.gbp(v), "On the house. They'll have it back by nine", Color("c8a040"), 1.5)
	elif i == 1 and not member(): UI.toast("Play a bit. They notice.", UI.MUTE)
const TICKET := 50.0
static func _raffle(w: World) -> void: ## a car on a plinth, drawn every Sunday night
	var wk: int = int(G.s.day) / 7; var q: Array = G.s.flags.get("raffle", [wk, 0])
	if int(q[0]) < wk and int(q[1]) > 0: # last week's has been drawn
		G.s.flags.raffle = [wk, 0]; var n := int(q[1])
		if randf() < n / 250.0:
			var old: Dictionary = G.s.car; if not old.is_empty(): G.s.garage = G.s.get("garage", []) + [old]
			Dealers.own(w, {type = "sport", col = "d8b45a", m = 40.0, mot = 365, age = 0, faults = []}); G.save(); Au.play("good"); await UI.splash("It's your car", "Number %d. They'll drop it round to yours" % randi_range(100, 999), Color("c8a040"), 2.4)
		else: await UI.note("Sunday's draw", "%d ticket%s, and a dentist from Glovestock won it. He already had one." % [n, "" if n == 1 else "s"])
		q = [wk, 0]
	if int(q[0]) < wk: q = [wk, 0]
	var had := int(q[1]); var i := await UI.menu("The gold one", [{t = "ONE TICKET", right = G.gbp(TICKET), off = not G.can_pay(TICKET) or had >= 10}, {t = "FIVE TICKETS", right = G.gbp(TICKET * 5.0), off = not G.can_pay(TICKET * 5.0) or had > 5}], {hue = Color("c8a040"), sub = "250 tickets, one winner, drawn on Sunday night. You hold %d of the 10 you're allowed" % had}); if i < 0: return
	var n2: int = [1, 5][i]; if G.pay(TICKET * n2): G.s.flags.raffle = [wk, had + n2]; Au.play("cash"); UI.toast("%d ticket%s in your pocket. Come back after Sunday." % [had + n2, "" if had + n2 == 1 else "s"], UI.TEAL)
