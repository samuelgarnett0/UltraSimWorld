class_name Nation
extends Control
## The whole country: outline, towns, cities and the roads between them. Draws the national map sheet once and says how much of it has been seen.
## Positions are kilometres east and south of the sheet corner.
const KM := Rect2(130, 0, 860, 1300)
const PX := Vector2i(1376, 2080)
## id: [name, latitude, longitude, kind, size 1-5, what people say about it]
const TOWNS := {
	weymouth = ["Weymouth", 50.61, -2.45, "seaside", 2, "Sand, chips and stag dos. Home, for your sins."],
	portland = ["Portland", 50.55, -2.44, "harbour", 1, "One road on, one road off, one prison."],
	dorchester = ["Dorchester", 50.71, -2.44, "market", 1, "Roman walls, solicitors and a crown court."],
	bridport = ["Bridport", 50.73, -2.76, "market", 1, "Rope, cider and people who left London."],
	lyme = ["Lyme Regis", 50.725, -2.94, "seaside", 1, "Fossils on the beach. Some of them have a pint in hand."],
	swanage = ["Swanage", 50.61, -1.96, "seaside", 1, "Steam trains and second homes, dark till August."],
	poole = ["Poole", 50.72, -1.98, "harbour", 2, "Yachts nobody can explain the money for."],
	bournemouth = ["Bournemouth", 50.72, -1.86, "seaside", 3, "Clubs, call centres and seven miles of beach."],
	yeovil = ["Yeovil", 50.94, -2.63, "market", 2, "They build helicopters. They don't talk about it."],
	salisbury = ["Salisbury", 51.07, -1.79, "market", 2, "The spire can see you from everywhere."],
	winchester = ["Winchester", 51.06, -1.31, "market", 2, "Old money. Neo passes checked at the gate."],
	southampton = ["Southampton", 50.91, -1.40, "neo", 5, "Three cities stacked on one harbour. The higher you live, the more you are."],
	portsmouth = ["Portsmouth", 50.80, -1.09, "harbour", 3, "Warships, terraces and Guardians on shore leave."],
	cowes = ["Cowes", 50.76, -1.30, "harbour", 1, "An island of regattas. Bring a blazer or a fake name."],
	exeter = ["Exeter", 50.72, -3.53, "city", 2, "Cathedral, students, a decent university library."],
	torquay = ["Torquay", 50.46, -3.53, "seaside", 2, "Palm trees and very old grudges."],
	plymouth = ["Plymouth", 50.375, -4.14, "harbour", 3, "Dockyard town. Fights start politely."],
	newquay = ["Newquay", 50.41, -5.08, "seaside", 1, "Surf, vans and lost weekends."],
	penzance = ["Penzance", 50.12, -5.54, "harbour", 1, "End of the line. People come here to not be found."],
	taunton = ["Taunton", 51.02, -3.10, "market", 1, "Cider country. Cash country."],
	bristol = ["Bristol", 51.45, -2.59, "city", 4, "Murals, bass and the best forgers in the west."],
	bath = ["Bath", 51.38, -2.36, "market", 2, "Honey stone and heavy front doors."],
	swindon = ["Swindon", 51.56, -1.78, "industrial", 2, "Roundabouts and warehouses the size of villages."],
	reading = ["Reading", 51.45, -0.97, "city", 3, "Tech money sleeps here."],
	brighton = ["Brighton", 50.83, -0.14, "seaside", 3, "Lanes, pier, no questions asked."],
	hastings = ["Hastings", 50.86, .57, "harbour", 2, "Smugglers' caves. Still in use."],
	dover = ["Dover", 51.13, 1.31, "harbour", 1, "White cliffs, black market."],
	margate = ["Margate", 51.39, 1.38, "seaside", 1, "Art up front, arcades behind."],
	london = ["London", 51.51, -.12, "neo", 5, "Nine plates of it. Origins at the bottom, sunlight by subscription."],
	southend = ["Southend", 51.54, .71, "seaside", 2, "Longest pier in the world. Longest queue for the loo."],
	oxford = ["Oxford", 51.75, -1.26, "city", 3, "Spires, brains and people who'd pay for your essay."],
	cambridge = ["Cambridge", 52.20, .12, "city", 3, "Where the first Neo was signed off."],
	norwich = ["Norwich", 52.63, 1.30, "city", 2, "A fine city, says the sign, and it's not lying."],
	yarmouth = ["Great Yarmouth", 52.61, 1.73, "seaside", 1, "Slots, wind farms and donkeys."],
	cardiff = ["Cardiff", 51.48, -3.18, "city", 3, "Match day never ends."],
	swansea = ["Swansea", 51.62, -3.94, "harbour", 2, "Ugly, lovely town. Someone famous said that."],
	aberystwyth = ["Aberystwyth", 52.415, -4.08, "seaside", 1, "A library on a hill and starlings under the pier."],
	gloucester = ["Gloucester", 51.86, -2.24, "market", 2, "Docks a very long way from the sea."],
	birmingham = ["Birmingham", 52.48, -1.89, "city", 5, "Canals, balti and family firms. That sort of firm."],
	coventry = ["Coventry", 52.41, -1.51, "industrial", 3, "They make the cars. You make them disappear."],
	leicester = ["Leicester", 52.64, -1.13, "city", 3, "There's a king under the car park."],
	nottingham = ["Nottingham", 52.95, -1.15, "city", 3, "Robbing the rich is practically heritage."],
	stoke = ["Stoke-on-Trent", 53.00, -2.18, "industrial", 2, "Kilns, terraces and card schools."],
	lincoln = ["Lincoln", 53.23, -.54, "market", 1, "One hill. It's steep. Everything good is up it."],
	sheffield = ["Sheffield", 53.38, -1.47, "industrial", 4, "Steel. The kind you'd want in a blade."],
	manchester = ["Manchester", 53.48, -2.24, "city", 5, "It rains, it parties, it does not apologise."],
	liverpool = ["Liverpool", 53.41, -2.98, "harbour", 4, "Everybody knows a lad who can get you one."],
	blackpool = ["Blackpool", 53.82, -3.05, "seaside", 2, "The real casino floor is under the tower."],
	leeds = ["Leeds", 53.80, -1.55, "city", 4, "Law firms by day. Everything else by night."],
	hull = ["Hull", 53.74, -.33, "harbour", 2, "Containers come in. Not all get counted."],
	york = ["York", 53.96, -1.08, "market", 2, "Walls, ghosts, chocolate."],
	whitby = ["Whitby", 54.486, -.61, "harbour", 1, "Goths, kippers and one hundred and ninety-nine steps."],
	middlesbrough = ["Middlesbrough", 54.57, -1.23, "industrial", 2, "Chemical skies. Good parmos."],
	newcastle = ["Newcastle", 54.97, -1.61, "city", 4, "No coat. Minus two. Doesn't matter."],
	carlisle = ["Carlisle", 54.89, -2.93, "market", 1, "Last stop before Scotland."],
	kendal = ["Kendal", 54.33, -2.75, "market", 1, "Mint cake and somewhere to lie low."],
	llandudno = ["Llandudno", 53.32, -3.83, "seaside", 1, "Goats run the high street. Honestly."],
	edinburgh = ["Edinburgh", 55.95, -3.19, "city", 4, "A polite city on top, vaults underneath."],
	glasgow = ["Glasgow", 55.86, -4.25, "city", 5, "People make it. People also start on you."],
	dundee = ["Dundee", 56.46, -2.97, "harbour", 2, "Jute, jam and games studios."],
	aberdeen = ["Aberdeen", 57.15, -2.09, "harbour", 3, "Granite, oil money, sideways rain."],
	inverness = ["Inverness", 57.48, -4.22, "market", 1, "Something in the loch, and it isn't a monster."],
	fortwilliam = ["Fort William", 56.82, -5.11, "market", 1, "Mountains. You train here if you're serious."],
	belfast = ["Belfast", 54.60, -5.93, "city", 4, "Built the ship. It was fine when it left."],
	derry = ["Derry", 55.00, -7.32, "market", 2, "Walls all the way round, songs all the way through."],
}
const ROADS := ["weymouth dorchester", "weymouth portland", "dorchester bridport", "bridport lyme", "lyme exeter", "dorchester poole", "poole bournemouth", "poole swanage", "dorchester yeovil", "yeovil taunton", "yeovil salisbury", "bournemouth southampton", "southampton salisbury", "southampton winchester", "southampton portsmouth", "portsmouth brighton", "winchester reading", "winchester london", "exeter torquay", "exeter plymouth", "torquay plymouth", "plymouth newquay", "newquay penzance", "exeter taunton", "taunton bristol", "salisbury bath", "bath bristol", "bristol swindon", "swindon reading", "reading london", "brighton london", "brighton hastings", "hastings dover", "dover margate", "margate london", "london southend", "london oxford", "london cambridge", "cambridge norwich", "norwich yarmouth", "bristol cardiff", "cardiff swansea", "swansea aberystwyth", "bristol gloucester", "gloucester birmingham", "oxford birmingham", "birmingham coventry", "coventry leicester", "london coventry", "leicester nottingham", "nottingham sheffield", "nottingham lincoln", "lincoln hull", "birmingham stoke", "stoke manchester", "sheffield manchester", "sheffield leeds", "manchester liverpool", "manchester leeds", "liverpool blackpool", "manchester blackpool", "leeds york", "york hull", "york whitby", "york middlesbrough", "middlesbrough whitby", "middlesbrough newcastle", "blackpool kendal", "kendal carlisle", "newcastle carlisle", "aberystwyth llandudno", "llandudno liverpool", "carlisle glasgow", "newcastle edinburgh", "edinburgh glasgow", "edinburgh dundee", "dundee aberdeen", "aberdeen inverness", "glasgow fortwilliam", "fortwilliam inverness", "belfast derry"]
const FERRY := ["cowes southampton", "belfast liverpool", "cowes portsmouth"]
static var geo := {}
static var tex: Texture2D
static var seen_im: Image
static var seen_tx: ImageTexture
static var key := ""

static func data() -> Dictionary:
	if geo.is_empty(): geo = JSON.parse_string(FileAccess.get_file_as_string("res://assets/map/uk.json"))
	return geo
static func at(id: String) -> Vector2: var d := data(); return Vector2((float(TOWNS[id][2]) - float(d.lon0)) * float(d.kx), (float(d.lat0) - float(TOWNS[id][1])) * float(d.ky))
static func miles(a: String, b: String) -> int: return int(round(at(a).distance_to(at(b)) * .7457)) # as the A-road goes
static func been(id: String) -> bool: return id == "weymouth" or G.s.get("been", {}).has(id)
static func visit(id: String) -> void: var b: Dictionary = G.s.get("been", {}); b[id] = 1; G.s.been = b; UI.toast(str(TOWNS[id][0]) + ". " + str(TOWNS[id][5]), UI.TEAL)
static func ends(r: String) -> PackedStringArray: return r.split(" ")
static func road(r: String) -> PackedVector2Array: # gently wandering line, the same every time
	var e := ends(r); var a := at(e[0]); var b := at(e[1]); var n := (b - a).orthogonal(); var s := hash(r); var p := PackedVector2Array(); var u := ((s % 200) / 100.0 - 1.0) * .10; var v := ((s / 200 % 200) / 100.0 - 1.0) * .07
	for i in 13: var t := i / 12.0; p.append(a.lerp(b, t) + n * (sin(t * PI) * u + sin(t * TAU) * v))
	return p

static func make() -> void:
	if tex: return
	var vp := SubViewport.new(); vp.size = PX; vp.render_target_update_mode = SubViewport.UPDATE_ONCE; vp.disable_3d = true; vp.msaa_2d = Viewport.MSAA_4X; var m := Nation.new(); m.size = PX; vp.add_child(m); UI.add_child(vp); tex = vp.get_texture()
func _draw() -> void:
	var k := PX.x / KM.size.x; var d := data(); draw_rect(Rect2(Vector2.ZERO, PX), TownMap.SEA); draw_set_transform(-KM.position * k, 0, Vector2.ONE * k)
	var P := func(a: Array) -> PackedVector2Array: return PackedVector2Array(range(0, a.size(), 2).map(func(i): return Vector2(a[i], a[i + 1])))
	for q in [[7.0, Color(1, 1, 1, .16)], [3.6, Color(1, 1, 1, .30)]]:
		for a in d.uk + d.other: var p: PackedVector2Array = P.call(a); p.append(p[0]); draw_polyline(p, q[1], q[0], true)
	for a in d.other: var p: PackedVector2Array = P.call(a); if not Geometry2D.triangulate_polygon(p).is_empty(): draw_colored_polygon(p, Color("aeb8bd"))
	for a in d.uk: var p: PackedVector2Array = P.call(a); if not Geometry2D.triangulate_polygon(p).is_empty(): draw_colored_polygon(p, TownMap.LAND); p.append(p[0]); draw_polyline(p, Color("6d7b85"), .9, true)
	for r in FERRY: var p := road(r); for i in range(0, 12, 2): draw_line(p[i], p[i + 1], Color(1, 1, 1, .8), .8, true)
	for w in [[3.6, Color("9aa5ac")], [2.3, Color.WHITE]]: for r in ROADS: draw_polyline(road(r), w[1], w[0], true)
	for id in TOWNS: var r: float = 2.0 + TOWNS[id][4] * 1.25; draw_circle(at(id), r, TownMap.BUILD, true, -1, true)

# ------------------------------------------------------------ exploration: everywhere you have been, plus the roads you took
const SX := 172
const SY := 260
## The places out in the county that can be walked round, where they belong on the map of the country: [name, where, how big]
static func near() -> Array: return Land.places.map(func(q): return [str(q.n), on(Vector3(q.x, 0, q.z)), 3 if q.n == "Havenbourne" else 1, Vector3(q.x, 0, q.z)])
static func on(p: Vector3) -> Vector2: return at("weymouth") + Vector2(p.x + 40.0, p.z + 60.0) * .0165 if p.z < 560.0 else at("portland")
static func found() -> Array: return near().filter(func(q): return TownMap.known(q[3]))
static func seen() -> ImageTexture:
	var fd := found()
	var b: Array = G.s.get("been", {}).keys(); b.append("weymouth"); b.sort(); var k := str(b) + str(G.s.get("trips", {}).keys()) + str(fd.size())
	if seen_tx and k == key: return seen_tx
	key = k; seen_im = Image.create(SX, SY, false, Image.FORMAT_L8)
	for id in b: if TOWNS.has(id): _spot(at(id), 17.0 + TOWNS[id][4] * 3.0)
	for q in fd: _spot(q[1], 11.0 + q[2] * 3.0); for z in 9: _spot(at("weymouth").lerp(q[1], z / 9.0), 8.0)
	for r in G.s.get("trips", {}): for p in road(r): _spot(p, 13.0)
	if seen_tx: seen_tx.update(seen_im)
	else: seen_tx = ImageTexture.create_from_image(seen_im)
	return seen_tx
static func _spot(p: Vector2, r: float) -> void:
	var s := SX / KM.size.x; var c := (p - KM.position) * s; r *= s; var q := int(r) + 3
	for y in range(maxi(0, int(c.y) - q), mini(SY, int(c.y) + q + 1)): for x in range(maxi(0, int(c.x) - q), mini(SX, int(c.x) + q + 1)):
		var v := smoothstep(r + 1.6, r - 1.6, Vector2(x + .5, y + .5).distance_to(c)); if v > seen_im.get_pixel(x, y).r: seen_im.set_pixel(x, y, Color(v, v, v))

## Shortest way by road, as a list of ROADS entries.
static func route(a: String, b: String) -> Array:
	var dist := {a: 0.0}; var via := {}; var open := [a]
	while not open.is_empty():
		open.sort_custom(func(x, y): return dist[x] < dist[y]); var c: String = open.pop_front(); if c == b: break
		for r in ROADS + FERRY:
			var e := ends(r); if e[0] != c and e[1] != c: continue
			var o: String = e[1] if e[0] == c else e[0]; var d: float = dist[c] + at(c).distance_to(at(o)) * (1.0 if r in ROADS else 1.6)
			if d < float(dist.get(o, INF)): dist[o] = d; via[o] = [c, r]; if not open.has(o): open.append(o)
	var out := []; var c := b
	while via.has(c): out.push_front(via[c][1]); c = via[c][0]
	return out
