class_name Town
extends Node3D
## Builds Weymouth: road graph, blocks, buildings, harbour, bay and pier. Everything is generated and batched into 100 m chunks.

const XS := [-300.0, -200.0, -100.0, 0.0, 90.0]
const ZS := [-340.0, -240.0, -140.0, -40.0, 60.0, 150.0]
const SZ := [230.0, 320.0]
const HW := 4.2
const BACK := .95 # how far bus shelters stand back from where the queue would be: the doors open on to clear pavement
const PW := 3.0
const TAR := "84817e"  # worn tarmac
const SETT := "aca59c" # brick blocks
const SLAB := "c4baab" # stone paving
const KERB := "bdb6aa"
const SEA := -1.5
const FAR := 540.0 # past this the haze has it, and only outlines are drawn
const NS_N := ["Ridgeway Road", "Cutler Street", "Victoria Street", "St. Mary Street", "Albert Road", "The Esplanade"]
const EW_N := ["Gallows Lane", "Station Road", "Queen Street", "King Street", "Market Street", "Custom House Quay", "Nothe Parade", "Hope Road"]
const BRICK := ["b0705a", "a5664f", "9c604c", "ad7862", "8f5b49"]
const PASTEL := ["e6dfd0", "ddd5c4", "e9e2d6", "d3d2c9", "cdd6d9", "e3d8c3", "d9d0bd", "c9cfcb", "ece6da"]
const DRAB := ["bdb5a6", "b0ada4", "c4bcae", "aaa297", "b8afa3"]
const SHUT := ["3c5f86", "7f3a3a", "2d4560", "456a58", "5d6f7a"]
const SHOPC := ["3f6488", "26384f", "3f6b56", "2b2b2f", "7f3636", "46586a", "2c5674", "5f7480"]

const PLACE := {"super": ["costless", "Fresh & Save"], "pub": ["pub", "The Harbour Inn"], "chippy": ["chippy", "The Salty Plaice"], "cafe": ["cafe", "Bean Machine"], "pawn": ["pawn", "Cash Cow Pawnbrokers"], "vape": ["vape", "Vape Escape"], "offie": ["offie", "Booze Brothers"], "hardware": ["hardware", "Gale's Hardware"], "kebab": ["kebab", "Kebabylon"], "launderette": ["launderette", "Spin Cycle Launderette"], "estate": ["estate", "Hartley & Crumb Estates"], "bank": ["bank", "Weymouth Savings"], "jobs": ["jobs", "Job Centre"], "clothes": ["clothes", "Threadbare"], "barber": ["barber", "Fade Away Barbers"], "furniture": ["furniture", "Home Truths Furniture"], "law": ["law", "Pike & Daughters Law"], "tech": ["tech", "Saltwire Digital"], "gym": ["gym", "The Iron Kipper Gym"], "library": ["library", "Weymouth Library"], "club": ["club", "Neon Herring"], "phones": ["phones", "Phone Home"], "cycles": ["cycles", "Tyred & Emotional"], "news": ["news", "Corner Stores"]}
const FILL := ["bakery", "charity", "shoes", "music", "hair", "toys", "antiques", "pizza", "optician", "travel", "sweets", "cycles", "flowers", "surf", "butcher", "phones", "tattoo", "chemist", "icecream", "empty", "curry", "news", "books", "gallery", "chandler", "kipper", "white", "secondhand", "brown", "pets", "bookies", "cards", "grocer", "nails"]
var yards := {}        # car dealers' lots: id -> rectangle
var stops := []       # bus shelters: [where, which way the road is]
var fronts := []      # their windows and the card in the door: {k, n, nodes, card, c}
var racks := [] ## where rows of bikes stand locked up
var shops := []       # every shop with a door you can use: {k what kind, n which one of that kind, uid, name, pos, out, b}
var _nth := {}
var ch := {}          # chunk key -> {f, g, t, l}
var buildings := []   # houses and units: {id, kind, addr, price, pos, door, out, w, d, h, tier, name, place}
var places := {}      # named destinations
var nodes := []       # road graph
var adj := []
var zebras := []      # every zebra crossing: [middle, one kerb, the other]
var ringed := {}      # the nodes round a roundabout: whoever is on it goes first
var tadj := []        # the same graph for everyday traffic: St. Mary Street is for walking
var lamps := PackedVector3Array()
var trees := PackedVector3Array()
var fast := {}        # nodes on a motorway
func nearest_fast(p: Vector3) -> int: ## a motorway node close by, or -1
	for i: int in fast: if absf(nodes[i].x - p.x) < 70.0 and absf(nodes[i].z - p.z) < 70.0 and nodes[i].distance_squared_to(p) < 3600.0: return i
	return -1
var blocks := []      # Walk loops for pedestrians
var sbody: StaticBody3D
var rng := RandomNumberGenerator.new()
var signs: Node3D
var kit: Kit
var r2 := RandomNumberGenerator.new() # looks only, so prices and plots never change
var kx := Transform3D.IDENTITY
var nowin := 0 # windows start at this floor
var num := {}
var _fi := 0
var lots := {}         # block -> the rectangle inside its pavements
var backs: Backs

## A loop people stroll round, with rounded corners and room to pass.
class Walk:
	var rect: Rect2; var pts: PackedVector2Array; var cum := PackedFloat32Array(); var total := 0.0; var room := .5; var busy := 1.0 # how many more people use this pavement than a quiet one
	func _init(r: Rect2, slack := .5, footfall := 1.0) -> void:
		rect = r; room = slack; busy = footfall; pts = Town.fillet(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), minf(1.5, minf(r.size.x, r.size.y) * .45)); pts.append(pts[0])
		_sum()
	func _sum() -> void: cum.clear(); total = 0.0; for i in pts.size(): total += pts[i].distance_to(pts[i - 1]) if i > 0 else 0.0; cum.append(total)
	func bend() -> void: # out into the real street, in short lengths. rect stays as it was on paper: see near()
		var o := PackedVector2Array()
		for i in pts.size() - 1: var n := maxi(1, ceili(pts[i].distance_to(pts[i + 1]) / 5.0)); for q in n: var p := pts[i].lerp(pts[i + 1], float(q) / n); o.append(Bend.w(p.x, p.y))
		o.append(o[0]); pts = o; _sum()
	func near(p: Vector3, by := 0.0) -> bool: return rect.grow(by).has_point(Bend.back(p.x, p.z))
	func gap(p: Vector3) -> float: var g := Bend.back(p.x, p.z); return g.distance_to(g.clamp(rect.position, rect.end))
	## Which lines along the pavement are clear of bins, benches, posts and walls. Every half metre has 13 lanes, 20 cm apart; looked up once and kept.
	const LANES := 13; const GAP := .2; const ALL := 8191
	var _clear := {}; static var _probe: CylinderShape3D
	func lanes(a: float, sp: PhysicsDirectSpaceState3D) -> int:
		var i := int(fposmod(a, total) * 2.0)
		if _clear.has(i): return _clear[i]
		if _probe == null: _probe = CylinderShape3D.new(); _probe.radius = .27; _probe.height = 1.2
		var q := PhysicsShapeQueryParameters3D.new(); q.shape = _probe; q.collision_mask = 1; var m := 0
		for l in LANES:
			q.transform = Transform3D(Basis(), at(i * .5, (l - 6) * GAP) + Vector3(0, .95, 0))
			if sp.intersect_shape(q, 1).is_empty(): m |= 1 << l
		_clear[i] = m; return m
	func ahead(a: float, sgn: float, n: int, sp: PhysicsDirectSpaceState3D) -> int: ## lanes that stay clear for the next n half metres
		var m := ALL
		for i in n: m &= lanes(a + sgn * i * .5, sp); if m == 0: break
		return m
	static func pick(m: int, want: float) -> float: ## the clear lane nearest to where they would like to be; INF if there is none
		var c := clampi(roundi(want / GAP) + 6, 0, LANES - 1)
		for d in LANES:
			if c - d >= 0 and m & (1 << (c - d)): return clampf(want, (c - d - 6 - .5) * GAP, (c - d - 6 + .5) * GAP)
			if c + d < LANES and m & (1 << (c + d)): return clampf(want, (c + d - 6 - .5) * GAP, (c + d - 6 + .5) * GAP)
		return INF
	func at(a: float, side := 0.0) -> Vector3:
		var q := fposmod(a, total); var i := maxi(1, cum.bsearch(q)); var u := pts[i - 1]; var v := pts[i]; var p := u.lerp(v, (q - cum[i - 1]) / maxf(.001, cum[i] - cum[i - 1])) + (v - u).normalized().orthogonal() * side
		return Vector3(p.x, Town.height(p.x, p.y), p.y)
	## The same, when how high the ground is doesn't matter
	func flat(a: float, side := 0.0) -> Vector3:
		var q := fposmod(a, total); var i := maxi(1, cum.bsearch(q)); var u := pts[i - 1]; var v := pts[i]; var p := u.lerp(v, (q - cum[i - 1]) / maxf(.001, cum[i] - cum[i - 1])) + (v - u).normalized().orthogonal() * side
		return Vector3(p.x, 0.0, p.y)

## The same round a street out in the county: up one pavement, over, and back down the other. Already in real metres.
class Pave extends Walk:
	func _init(l: PackedVector2Array, slack: float, footfall: float) -> void:
		pts = l; room = slack; busy = footfall; rect = Rect2(l[0], Vector2.ZERO); for p in l: rect = rect.expand(p)
		_sum()
	func bend() -> void: pass
	func near(p: Vector3, by := 0.0) -> bool: return rect.grow(by).has_point(Vector2(p.x, p.z))
	func gap(p: Vector3) -> float: 
		var g := Vector2(p.x, p.z); var b := 1e9; for q in pts: b = minf(b, g.distance_squared_to(q))
		return sqrt(b)

## Buildings close to a point, without walking the whole list.
var plates := 0
var _near := {}
var beach := [] # where the deckchairs and windbreaks stand
func near(p: Vector3) -> Array:
	if _near.is_empty():
		for b in buildings:
			var k := Vector2i(floori(b.pos.x / 24.0), floori(b.pos.z / 24.0))
			for i in range(-1, 2):
				for j in range(-1, 2):
					var q := k + Vector2i(i, j)
					if not _near.has(q): _near[q] = []
					_near[q].append(b)
	return _near.get(Vector2i(floori(p.x / 24.0), floori(p.z / 24.0)), [])

static func esp(z: float) -> float: return 180.0 + 0.00035 * (z + 60.0) * (z + 60.0)

func street_at(p: Vector3) -> String: ## name of the road you are on or nearest to
	if p.z < Land.EDGE and Bend.live and Land.mine(p.x, p.z): return Land.name_at(p)
	if Bend.live: p = Bend.un(p)
	var cl := Closes.name_at(p); if cl != "": return cl
	var best := "The Beach" if p.x > esp(p.z) + 9 and p.z < 155 else "The Esplanade"; var bd := absf(p.x - esp(p.z)); if p.z > 340.0: return Portland.street_at(p)
	if best == "The Beach": return best
	if p.z < 160:
		for i in 5: if absf(p.x - XS[i]) < bd: bd = absf(p.x - XS[i]); best = NS_N[i]
		for i in 6: if absf(p.z - ZS[i]) < bd: bd = absf(p.z - ZS[i]); best = EW_N[i]
	else:
		if p.z < 218: return "Town Bridge" if absf(p.x) < 9 else "The Harbour"
		bd = 99.0; for i in 2: if absf(p.z - SZ[i]) < bd: bd = absf(p.z - SZ[i]); best = EW_N[6 + i]
	return best

const PADS := [[-20.0, -4.0], [16.0, 30.0], [68.6, 88.6], [112.0, 126.0]] # stone build-outs on the west side of St. Mary Street
const PADW := 3.3
## Where cars cross the pavement into a car park: x, z, wide, deep. Nothing is ever stood, parked or planted here.
const MOUTHS := [Rect2(-107.8, -122.4, 5.6, 7.4), Rect2(-107.8, -72.4, 5.6, 7.4), Rect2(-97.6, -161.6, 5.6, 7.4), Rect2(-253.7, -237.4, 7.4, 5.6), Rect2(-207.8, -15.0, 5.6, 7.4), Rect2(-207.8, 27.6, 5.6, 7.4), Rect2(-22.6, 142.2, 6.0, 5.6)]
static func mouth(p: Vector3) -> bool:
	for m: Rect2 in MOUTHS: if m.has_point(Vector2(p.x, p.z)): return true
	return Closes.mouth(p)
const ALLEY := [91.0, 93.6, 40.0] # Swan Yard, beside the pub: z from, z to, x where it ends

static func on_road(x: float, z: float) -> bool:
	if z < Land.EDGE and Bend.live and Land.mine(x, z): return Land.on_road(x, z)
	if z < -410.0 and Bend.live and not is_nan(hillway(x, z)): return true
	if Bend.live and z < Bend.END: var q := Bend.back(x, z); return _on_road(q.x, q.y)
	return _on_road(x, z)
static func _on_road(x: float, z: float) -> bool:
	if z > 324.9: return Portland.on_road(x, z)
	if z > 155.0 and z < 224.0: return absf(x) < HW
	if z < 155.0 and z > -345.0:
		if absf(x - esp(z)) < HW: return true
		if x < esp(z) and x > -305.0:
			if Closes.green(x, z): return false
			var kz := 99.0; var kx2 := 99.0
			for r in 6: kz = minf(kz, absf(z - ZS[r]))
			for r in 5: kx2 = minf(kx2, absf(x - XS[r]))
			if kz < HW: return true
			if kx2 < HW:
				if x < PADW - HW and x > -HW:
					for q in PADS: if z > q[0] and z < q[1]: return false
				return true
			if kz < HW + 2.0 and kx2 < HW + 2.0: var u := 2.0 - (kz - HW); var v := 2.0 - (kx2 - HW); return u * u + v * v > 4.0 # rounded corners
			if x > 0.0 and x < ALLEY[2] and z > ALLEY[0] and z < ALLEY[1]: return true
	elif z >= 224.0 and z < 325.0 and x > -205.0 and x < 95.0:
		for r in 2: if absf(z - SZ[r]) < HW: return true
		for r in range(1, 5): if absf(x - XS[r]) < HW: return true
	return false

const PIT := [-91.6, -24.6, -175.4, -172.0, -182.9, -179.5] # the two railway tracks: west end, east end, then each one's sides
## Ridgeway Hill, the way out of town: laid in real metres and not on the paper, which is squeezed up small out here
static var way_out := PackedVector3Array(); const OUT_W := 4.6
## The other way out: where the Esplanade runs out of town it carries on along the top of the beach, on a bank with the sea beside it
static var strand := PackedVector3Array(); const BEACH := Vector3(262, 0, -600.6)
static var _box := [Rect2(), Rect2()]
static func _way_out() -> void:
	way_out = _rounded(Bend.at(Vector3(-300, 0, -344.2)), Vector3(0, 0, 6), [Vector3(-211, 0, -446), Vector3(-300, 0, -503), Vector3(-300, 0, -600.6)]); var L := 0.0
	for i in way_out.size():
		if i > 0: L += Vector2(way_out[i].x - way_out[i - 1].x, way_out[i].z - way_out[i - 1].z).length()
		way_out[i].y = Hill.here(way_out[i].x, way_out[i].z) + lerpf(-.115, .03, clampf((L - 5.0) / 5.0, 0.0, 1.0))
	var last := way_out[-1]; for i in way_out.size(): var d := way_out[i].distance_to(last); if d < 30.0: way_out[i].y = lerpf(Land.height(-300, -600.7), way_out[i].y, d / 30.0)
	var x := esp(-340.0); var a := Bend.at(Vector3(x, 0, -344.2)); var into := (Bend.at(Vector3(x, 0, -338.0)) - a).normalized() * 6.0
	strand = _rounded(a, into, [a - into * 5.5, Vector3(262, 0, -526), BEACH]); L = 0.0; var tot := 0.0; for i in range(1, strand.size()): tot += strand[i].distance_to(strand[i - 1])
	var h0 := Hill.here(a.x, a.z); var h1 := Land.height(BEACH.x, BEACH.z - .1)
	for i in strand.size():
		if i > 0: L += Vector2(strand[i].x - strand[i - 1].x, strand[i].z - strand[i - 1].z).length()
		strand[i].y = (Hill.here(strand[i].x, strand[i].z) if L < 6.0 else lerpf(h0, h1, smoothstep(6.0, tot - 8.0, L))) + lerpf(-.115, .0, clampf((L - 5.0) / 5.0, 0.0, 1.0))
	for w in 2:
		var r := Rect2(way_out[0].x, way_out[0].z, 0, 0) if w == 0 else Rect2(strand[0].x, strand[0].z, 0, 0); for v in (way_out if w == 0 else strand): r = r.expand(Vector2(v.x, v.z))
		_box[w] = r.grow(7.0)
static func _rounded(a: Vector3, into: Vector3, on: Array) -> PackedVector3Array:
	var l: Array = [a + into, a] + on; var o := [l[0]]; var r_ := PackedVector3Array()
	for i in range(1, 4): # corners rounded off
		var u: Vector3 = (l[i - 1] - l[i]).normalized(); var v: Vector3 = (l[i + 1] - l[i]).normalized(); var r: float = [0.0, 1.0, 15.0, 30.0][i]
		for q in 11: var k := q / 10.0; o.append((l[i] + u * r).lerp(l[i], k).lerp((l[i] as Vector3).lerp(l[i] + v * r, k), k))
	o.append(l[4])
	for i in o.size() - 1: # every three metres
		var n := maxi(1, ceili((o[i] as Vector3).distance_to(o[i + 1]) / 3.0))
		for q in n: r_.append((o[i] as Vector3).lerp(o[i + 1], float(q) / n))
	r_.append(l[4]); return r_
const PATH := 2.2 # the walk along the seaward side of the beach road
static func hillway(x: float, z: float) -> float: ## the height of it here, or not a number at all if this is off it
	if z > -415.0 or z < -601.0: return NAN
	var q := Vector2(x, z)
	for w in 2:
		if not (_box[w] as Rect2).has_point(q): continue
		var way := way_out if w == 0 else strand; var wide := OUT_W if w == 0 else OUT_W + PATH; var bd := wide * wide; var h := NAN
		for i in way.size() - 1:
			var a := way[i]; var A := Vector2(a.x, a.z); if A.distance_squared_to(q) > 70.0: continue
			var b := way[i + 1]; var D := Vector2(b.x, b.z) - A; if D.length_squared() < .0001: continue
			var k := clampf((q - A).dot(D) / D.length_squared(), 0.0, 1.0); var d := q.distance_squared_to(A + D * k)
			if d < bd: bd = d; h = lerpf(a.y, b.y, k)
		if not is_nan(h): return h
	return NAN
func _fence(at_: Vector3, size: Vector3, rot: float) -> void: # in real metres, not on the paper
	var c_ := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = size; c_.shape = b; c_.position = at_; c_.rotation.y = rot; sbody.add_child(c_)
## A road sign on two posts: where on the paper, and which way whoever reads it is coming from
func _guide(p: Vector3, out: Vector3, lines: Array) -> void:
	var at_ := Bend.at(p); at_.y = Hill.here(at_.x, at_.z); var f := Bend.dir(p.x, p.z, out); f.y = 0; var bs := Basis.looking_at(-f.normalized(), Vector3.UP); var t := MK.new(); var h := .34 + lines.size() * .36; var w := 2.5
	for x: float in [-.8, .8]: t.box(Vector3(x, (2.1 + h) * .5, -.06), Vector3(.07, 2.1 + h, .07), Color("8b949b"))
	t.box(Vector3(0, 2.1 + h * .5, 0), Vector3(w, h, .05), Color("f4f6f5")); t.box(Vector3(0, 2.1 + h * .5, .02), Vector3(w - .08, h - .08, .03), Color("1f6b45"))
	var m := MeshInstance3D.new(); m.mesh = t.commit(Mats.toon(0.0)); m.transform = Transform3D(bs, at_); m.name = "Guide"; m.visibility_range_end = 160.0; add_child(m)
	for i in lines.size():
		var l := Label3D.new(); l.text = lines[i]; l.font = UI.F_TITLE; l.font_size = 64; l.outline_size = 0; l.modulate = Color("f7f4e6"); l.pixel_size = .0036; l.double_sided = false; l.visibility_range_end = 130.0; l.alpha_cut = Label3D.ALPHA_CUT_DISCARD; l.shaded = false
		l.transform = Transform3D(bs, at_ + bs * Vector3(0, 2.1 + h - .33 - i * .36, .045)); signs.add_child(l)
func _ways_out() -> void:
	var S := Vector3.BACK
	for q in [[-318.0, 0], [-100.0, 1]]:
		var z: float = q[0]; var far: bool = q[1] == 1
		_guide(Vector3(esp(z) - 5.9, 0, z), S, ["Little Fleece", "Havenbourne", "by the beach road"] if not far else ["Havenbourne", "Beach road north"])
		_guide(Vector3(-305.6, 0, z), S, ["Havenbourne M39", "Glovestock A37", "over the Ridgeway"] if not far else ["Motorway M39", "Ridgeway Hill"])
func _shoreway() -> void: ## the beach road: tarmac, a paved walk on the sea side, railings, and a stone bank down into the water
	var g := MK.new(); var t := MK.new(); var O := strand[strand.size() / 2]; var hw := OUT_W; var L := 0.0; var W := Color("e6e8ea"); var tar := Color(TAR); var n := strand.size(); var rail := Color("f0f2f2"); var post := 0.0; var from := [Vector3.INF, Vector3.INF]
	var side := func(i: int) -> Vector3: var u := strand[mini(i + 1, n - 1)] - strand[maxi(i - 1, 0)]; u.y = 0; u = u.normalized(); return Vector3(-u.z, 0, u.x)
	for i in n - 1:
		var a := strand[i] - O; var b := strand[i + 1] - O; var sa: Vector3 = side.call(i); var sb: Vector3 = side.call(i + 1); var l0 := L; L += a.distance_to(b); if L - l0 < .01: continue
		Land._strip(g, a, sa, b, sb, -hw, hw, 0, 0, 1.02, 3.95, tar, l0, L, 3.95 / hw)
		if l0 < 8.0: continue
		for x: float in [-hw + .42, hw - .30]: Land._strip(g, a, sa, b, sb, x - .07, x + .07, .012, .012, 9, 1, W)
		Land._strip(g, a, sa, b, sb, hw, hw + PATH + .3, .02, .02, 9, 1, Color("d9a58c")); Land._strip(g, a, sa, b, sb, -hw - 1.3, -hw, .0, .0, 0, 1, Color("6aa04e"))
		for s: float in [-1.0, 1.0]:
			var e := hw + (PATH + .25 if s > 0.0 else 1.2); var down := 4.6 + maxf(0.0, a.y + O.y) * .7
			if s > 0.0: Land._strip(g, a, sa, b, sb, e, e + down, .02, -(a.y + O.y) - 2.4, 2, 1, Color("b9b2a2"))
			else: Land._strip(g, a, sa, b, sb, -e - down, -e, -(a.y + O.y) - 2.4, .0, 0, 1, Color("629647"))
			var p := a + sa * e * s; var q := b + sb * e * s
			for h: Array in [[.95, .035], [.55, .022]]: t.cyl(p + Vector3(0, h[0], 0), q + Vector3(0, h[0], 0), h[1], h[1], 5, rail)
			if l0 >= post: t.box(p + Vector3(0, .48, 0), Vector3(.07, .96, .07), rail)
			var k := 0 if s < 0.0 else 1
			if from[k] == Vector3.INF: from[k] = p + O
			elif (from[k] as Vector3).distance_to(q + O) > 9.0 or i == n - 2: var f: Vector3 = from[k]; var m := (f + q + O) * .5; var d := q + O - f; _fence(m + Vector3(0, .5, 0), Vector3(.14, 1.4, Vector2(d.x, d.z).length() + .1), atan2(d.x, d.z)); from[k] = q + O
		if l0 >= post: post += 6.0 if post > 0.0 else l0
	for e in [[g, "ground"], [t, ""]]: var m := MeshInstance3D.new(); m.mesh = e[0].commit(Mats.named("ground") if e[1] == "ground" else Mats.toon(0.0)); m.position = O; m.name = "BeachRoad"; add_child(m)
func _lay_out() -> void:
	var g := MK.new(); var O := way_out[way_out.size() / 2]; var hw := OUT_W; var L := 0.0; var W := Color("e6e8ea"); var tar := Color(TAR); var green := Color("6aa04e")
	var side := func(i: int) -> Vector3: var t := way_out[mini(i + 1, way_out.size() - 1)] - way_out[maxi(i - 1, 0)]; t.y = 0; t = t.normalized(); return Vector3(-t.z, 0, t.x)
	for i in way_out.size() - 1:
		var a := way_out[i] - O; var b := way_out[i + 1] - O; var sa: Vector3 = side.call(i); var sb: Vector3 = side.call(i + 1); var l0 := L; L += a.distance_to(b)
		Land._strip(g, a, sa, b, sb, -hw, hw, 0, 0, 1.02, 3.95, tar, l0, L, 3.95 / hw)
		if l0 < 5.0: continue
		for x: float in [-hw + .42, hw - .30]: Land._strip(g, a, sa, b, sb, x - .07, x + .07, .012, .012, 9, 1, W)
		Land._strip(g, a, sa, b, sb, hw, hw + 1.1, 0, -.18, 0, 1, green); Land._strip(g, a, sa, b, sb, -hw - 1.1, -hw, -.18, 0, 0, 1, green)
	var m := MeshInstance3D.new(); m.mesh = g.commit(Mats.named("ground")); m.position = O; m.name = "HillRoad"; add_child(m)

static func height(x: float, z: float) -> float:
	if z < Land.EDGE and Bend.live and Land.mine(x, z): return Land.height(x, z)
	if z < -410.0 and Bend.live: var o := hillway(x, z); if not is_nan(o): return o
	if not Bend.live: return _flat(x, z)
	if z < Bend.END: var q := Bend.back(x, z); var g := maxf(_flat(q.x, q.y) + Hill.at(q.x, q.y), Hill.slab(q.x, q.y)); return g if deck.is_empty() else _up(x, z, g)
	return maxf(_flat(x, z) + Hill.at(x, z), Hill.slab(x, z))
static func flat(x: float, z: float) -> float:
	if z < Land.EDGE and Bend.live and Land.mine(x, z): return Land.height(x, z)
	if Bend.live and z < Bend.END: var q := Bend.back(x, z); return _flat(q.x, q.y)
	return _flat(x, z)
## How far past the kerb of the Esplanade this is, towards the sea
static func seaward(p: Vector3) -> float: var q := Bend.back(p.x, p.z) if Bend.live else Vector2(p.x, p.z); return q.x - esp(q.y)
## Somewhere on the front, this far out from the middle of the road
static func shore(z: float, d: float, y := 0.0) -> Vector3: var p := Vector3(esp(z) + d, y, z); return Bend.at(p) if Bend.live else p
static func _flat(x: float, z: float) -> float:
	if z > 324.2 and (z > 400.0 or absf(x) < 5.0): return Portland.flat(x, z)
	if x > PIT[0] and x < PIT[1] and z > PIT[4] and z < PIT[3] and (z > PIT[2] or z < PIT[5]): return -1.2 * clampf((PIT[1] - x) / 3.0, 0.0, 1.0)
	if z < 160.0:
		var d := x - esp(z)
		if d > 8.0:
			if absf(z + 60.0) < 5.0 and d < 190.0: return 0.0
			if absf(z + 60.0) < 26.0 and d >= 118.0 and d < 176.0: return 0.0
			if d < 12.0: return 0.0
			if d < 13.0: return -0.7 * (d - 12.0)
			if d < 52.0: return -0.7 - (d - 13.0) / 39.0 * 0.8
			return -1.5 - (d - 52.0) * 0.07
	elif z > 165.0 and z < 215.0:
		return (-.12 if absf(x) < HW else 0.0) if absf(x) < 7.4 else -5.0
	elif z >= 215.0 and x > 176.0: return -5.0
	return -0.12 if _on_road(x, z) else 0.0

func c(p: Vector3) -> Dictionary:
	var k := Vector2i(floori(p.x / 100.0), floori(p.z / 100.0))
	if not ch.has(k): ch[k] = {f = MK.new(), g = MK.new(), t = MK.new(), l = MK.new(), s = MK.new()}; ch[k].f.metres = true
	return ch[k]

var land: Land
func build() -> void:
	deck = {}; Touch.wipe(); Land.open(); Clatter.wipe(); rng.seed = 1953; r2.seed = 77; Bend.open(); Closes.open(); MK.stands.clear(); MK.rise = NAN; Hill.make(); MK.laying = true
	kit = Kit.new(); kit.town = self; add_child(kit)
	sbody = StaticBody3D.new(); sbody.collision_layer = 1; add_child(sbody)
	signs = Node3D.new(); add_child(signs)
	_way_out(); _lay_out(); _shoreway(); _ways_out(); _roads(); _blocks(); Closes.stops_(self); Closes.minis(self); HighStreet.build(self); _plates(); _seafront(); _harbour(); _outskirts(); backs = Backs.new(); add_child(backs); backs.build(self); Land.shops(self); _floors()
	for b in JSON.parse_string(FileAccess.get_file_as_string("res://assets/town/firm.json")): col_box(Vector3(b[0], b[1], b[2]), Vector3(b[3], b[4], b[5])) # odds and ends found by tools/art/solidcheck.py
	for k in ch:
		var e: Dictionary = ch[k]
		var am := ArrayMesh.new(); for q in e: Hill.drape(e[q])
		e.g.surface(am, Mats.named("ground")); e.f.surface(am, Mats.named("facade")); e.t.surface(am, Mats.toon(0.0)); 
		var mi := MeshInstance3D.new(); mi.mesh = am; add_child(mi); mi.visibility_range_end = FAR
		if e.l.V.size() > 0:
			var lm := MeshInstance3D.new(); lm.mesh = e.l.commit(Mats.named("glow")); add_child(lm)
			lm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; lm.visibility_range_end = 260.0
		if e.s.V.size() > 0:
			var sm := MeshInstance3D.new(); sm.mesh = e.s.commit(Mats.named("shadow")); add_child(sm); sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sm.visibility_range_end = 170.0
	ch.clear(); kit.flush(); MK.laying = false; _raise(); _near.clear() # asked about while building, when half the houses were not up yet
	var co := PackedFloat32Array(); var zp := -700.0; for i in 128:
		var z := -640.0 + i * 7.0; while Bend.w(esp(zp), zp).y < z and zp < 300.0: zp += 1.0
		co.append(Bend.w(esp(zp), zp).x)
	(Mats.named("sea") as ShaderMaterial).set_shader_parameter("coast", co)

## Every place the rest of the game asks about, put up on the hill with whatever stands there.
func _raise() -> void:
	var up := func(p: Vector3) -> Vector3: return Hill.lift(Transform3D(Basis(), p)).origin
	var way := func(p: Vector3, d: Vector3) -> Vector3: return Basis(Vector3.UP, Bend.yaw(p.x, p.z, Vector3(d.z, 0, -d.x).normalized())) * d if d != Vector3.ZERO else d
	for b in buildings:
		var s: Transform3D = MK.stands[b.rid] if b.has("rid") else Transform3D(Basis(), Vector3(0, b.get("rise", Hill.at(b.door.x, b.door.z)), 0)) * Bend.frame(b.pos, b.out); b.rise = s.origin.y; b.pos = s * b.pos; b.door = s * b.door; b.out = s.basis * b.out; b.plan = b.get("yard", Rect2())
		if b.has("back"):
			for q in ["door", "win", "sill"]: if b.back.has(q): b.back[q] = s * b.back[q]
			b.back.face = b.out; if b.back.has("gate"): b.back.gate = up.call(b.back.gate)
	for q in shops: var b: Dictionary = buildings[int(q.b)]; q.pos = b.door; q.out = b.out
	for q in places:
		var e: Dictionary = places[q]; if not e.has("pos"): continue
		if int(e.get("b", -1)) >= 0:
			var b: Dictionary = buildings[int(e.b)]; e.pos = MK.stands[b.rid] * e.pos if b.has("rid") else b.door
			if e.has("out"): e.out = b.out
		else: var p: Vector3 = e.pos; e.pos = up.call(p); if e.has("out"): e.out = way.call(p, e.out)
	for i in lamps.size(): lamps[i] = up.call(lamps[i])
	for i in trees.size(): trees[i] = up.call(trees[i])
	for i in pumps.size(): pumps[i] = up.call(pumps[i])
	for i in chargers.size(): chargers[i] = up.call(chargers[i])
	for l in [stops, backs.spots, backs.parks]: for q in l: var p: Vector3 = q[0]; q[0] = up.call(p); if q[1] is Vector3: q[1] = way.call(p, q[1])
	for q in racks: q[0] = up.call(q[0])
	for i in backs.cats.size(): backs.cats[i] = up.call(backs.cats[i])
	for i in backs.trees.size(): backs.trees[i] = up.call(backs.trees[i])
	for b: Walk in blocks: b.bend()
	_streets(); Bend.live = true; land = Land.new(); add_child(land); land.build(self)
## The same roads as on paper, in lengths short enough to follow every curve
var grid := [] # the crossings on paper, for whoever still lays things out along a street
var gadj := []; var gtadj := []; var _mid := {}; var fork := PackedByteArray() # is it a junction, or only a bend?
func _streets() -> void:
	grid = nodes; gadj = adj; gtadj = tadj; nodes = []; adj = []; tadj = []; _mid = {}
	for p in grid: nodes.append(Hill.lift(Transform3D(Basis(), p)).origin); adj.append([]); tadj.append([])
	for i in grid.size():
		for j: int in gadj[i]:
			if j < i: continue
			var L: float = grid[i].distance_to(grid[j]); var n := maxi(1, roundi(L / 15.0)) if grid[i].z < 390.0 else 1; var l := [i]
			for q in range(1, n): nodes.append(Hill.lift(Transform3D(Basis(), grid[i].lerp(grid[j], float(q) / n))).origin); adj.append([]); tadj.append([]); l.append(nodes.size() - 1)
			l.append(j); _mid[Vector2i(i, j)] = l; var r := l.duplicate(); r.reverse(); _mid[Vector2i(j, i)] = r
			for q in n:
				adj[l[q]].append(l[q + 1]); adj[l[q + 1]].append(l[q])
				if gtadj[i].has(j): tadj[l[q]].append(l[q + 1])
				if gtadj[j].has(i): tadj[l[q + 1]].append(l[q])
	fork.resize(nodes.size() + 40); for i in nodes.size(): fork[i] = int(adj[i].filter(func(j): return tadj[i].has(j) or tadj[j].has(i)).size() > 2)
	Closes.link(self)
func chain(i: int, j: int) -> Array: return _mid.get(Vector2i(i, j), [i, j]) # every node from this crossing to that one
func col_box(center: Vector3, size: Vector3, rot := 0.0, tilt := 0.0) -> void:
	if MK.rid < 0 and tilt == 0.0 and center.z < Bend.END + 4.0 or center.z > Bend.END and MK.rid < 0 and tilt == 0.0:
		var L := maxf(size.x, size.z)
		if L > 6.0 and minf(size.x, size.z) < 3.0: # a long wall follows the street and the slope in lengths
			var along := Basis(Vector3.UP, rot) * (Vector3.RIGHT if size.x > size.z else Vector3.BACK); var e := along * L * .5; var even := Hill._level(minf(center.x - e.x, center.x + e.x), minf(center.z - e.z, center.z + e.z), maxf(center.x - e.x, center.x + e.x), maxf(center.z - e.z, center.z + e.z))
			if even and center.z > Bend.END: _col(center, size, rot, tilt); return
			var n := ceili(L / (8.0 if even else 4.0)); for i in n: var q := center + along * ((i + .5) / n - .5) * L; var l := L / n * Bend.dir(q.x, q.z, along).length() + .04; _col(q, Vector3(l, size.y, size.z) if size.x > size.z else Vector3(size.x, size.y, l), rot, 0.0)
			return
	_col(center, size, rot, tilt)
func _col(center: Vector3, size: Vector3, rot: float, tilt: float) -> void:
	if maxf(size.x, size.z) < 3.5 and mouth(center): return
	var s := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = size; s.shape = b
	var xf := Transform3D(Basis(Vector3.UP, rot) * Basis(Vector3.BACK, tilt), center)
	if size.z > size.x and MK.rid < 0: xf.basis = xf.basis * Basis(Vector3.UP, PI * .5); b.size = Vector3(size.z, size.y, size.x) # its long side is the one that keeps in line
	s.transform = Hill.lift(xf, false); sbody.add_child(s)

## Flat ground is only noted down while the town is laid out. _floors() then cuts away whatever has something else lying on it,
## so no two floors ever share a plane (which flickers) and nothing hidden is drawn.
var flats := [] # [x0, z0, x1, z1, y, style, colour, width, uv]
func gquad(x0: float, z0: float, x1: float, z1: float, y: float, style: int, col: String, wide := 1.0, uv := []) -> void:
	if x1 - x0 > .001 and z1 - z0 > .001: flats.append([x0, z0, x1, z1, y, style, col, wide, uv])
func _floors() -> void:
	if OS.has_environment("FLATS"): for q in OS.get_environment("FLATS").split(";"): for r: Array in flats: if r[0] <= float(q.split(",")[0]) and r[2] >= float(q.split(",")[0]) and r[1] <= float(q.split(",")[1]) and r[3] >= float(q.split(",")[1]): print("LOG flat ", q, " ", r.slice(0, 7))
	var cells := {}; var N := flats.size(); var S := 60.0
	for i in N:
		var r: Array = flats[i]
		for x in range(floori(r[0] / S), floori(r[2] / S) + 1): for z in range(floori(r[1] / S), floori(r[3] / S) + 1): var k := Vector2i(x, z); cells.get_or_add(k, []).append(i)
	for i in N:
		var r: Array = flats[i]; var y: float = r[4]; var bits := [Vector4(r[0], r[1], r[2], r[3])]; var done := {}
		for x in range(floori(r[0] / S), floori(r[2] / S) + 1):
			for z in range(floori(r[1] / S), floori(r[3] / S) + 1):
				for j: int in cells[Vector2i(x, z)]:
					if j == i or done.has(j): continue
					var q: Array = flats[j]; var up: float = q[4] - y; if up > .035 or up < -.0001 or (absf(up) <= .0001 and j < i): continue # only what lies on top, or was laid later at the same height
					if q[0] >= r[2] or q[2] <= r[0] or q[1] >= r[3] or q[3] <= r[1]: continue
					done[j] = true; var e := .012 if up > .002 else .0; var X0: float = q[0] + e; var Z0: float = q[1] + e; var X1: float = q[2] - e; var Z1: float = q[3] - e; var next := []
					for c: Vector4 in bits:
						if X0 >= c.z or X1 <= c.x or Z0 >= c.w or Z1 <= c.y: next.append(c); continue
						if X0 > c.x: next.append(Vector4(c.x, c.y, X0, c.w))
						if X1 < c.z: next.append(Vector4(X1, c.y, c.z, c.w))
						var l := maxf(c.x, X0); var h := minf(c.z, X1)
						if Z0 > c.y: next.append(Vector4(l, c.y, h, Z0))
						if Z1 < c.w: next.append(Vector4(l, Z1, h, c.w))
					bits = next
		var uv: Array = r[8] if r[8].size() == 4 else [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]; var W: float = r[2] - r[0]; var D: float = r[3] - r[1]
		var at := func(px: float, pz: float) -> Vector2: var u := (px - float(r[0])) / W; var v := (pz - float(r[1])) / D; return (uv[3] as Vector2).lerp(uv[2], u).lerp((uv[0] as Vector2).lerp(uv[1], u), v)
		for c: Vector4 in bits:
			if c.z - c.x < .004 or c.w - c.y < .004: continue
			var m: MK = self.c(Vector3((c.x + c.z) * .5, 0, (c.y + c.w) * .5)).g; m.kind = r[5]; m.noline = r[7]
			m.quad(Vector3(c.x, y, c.w), Vector3(c.z, y, c.w), Vector3(c.z, y, c.y), Vector3(c.x, y, c.y), Color(r[6]), [at.call(c.x, c.w), at.call(c.z, c.w), at.call(c.z, c.y), at.call(c.x, c.y)])
	flats.clear()

func wall(m: MK, a: Vector3, b: Vector3, h: float, style: int, col: Color, sd: float, h2 := -1.0, seam := false) -> void:
	var L := Vector2(a.x - b.x, a.z - b.z).length()
	m.kind = style + clampf(sd, .01, .98); m.noline = -L if seam else L
	var hb := h if h2 < 0 else h2
	var cc := col; cc.a = (minf(roundf(h * 2.0), 62.0) * 4.0 + mini(nowin, 3)) / 255.0
	if cut.size.x > 0.0 and h2 < 0: # a hole in it, left square and the pattern running on round it
		var r := cut; var up := (b - a) / L
		for e: Rect2 in [Rect2(0, 0, r.position.x, h), Rect2(r.end.x, 0, L - r.end.x, h), Rect2(r.position.x, 0, r.size.x, r.position.y), Rect2(r.position.x, r.end.y, r.size.x, h - r.end.y)]:
			var p := e.position; var z := e.end; m.quad(a + up * p.x + Vector3(0, p.y, 0), a + up * z.x + Vector3(0, p.y, 0), a + up * z.x + Vector3(0, z.y, 0), a + up * p.x + Vector3(0, z.y, 0), cc, [p, Vector2(z.x, p.y), z, Vector2(p.x, z.y)])
	elif not ghost: m.quad(a, b, b + Vector3(0, hb, 0), a + Vector3(0, h, 0), cc, [Vector2(0, 0), Vector2(L, 0), Vector2(L, hb), Vector2(0, h)])
	_wins(m.xf, a, b, L, h, style, col)

## Modelled windows, on exactly the grid the wall shader draws for the distance.
func _wins(xf: Transform3D, a: Vector3, b: Vector3, L: float, h: float, style: int, col: Color) -> void:
	if style in [0, 8] or L < .9: return
	var cw: float = {5: 2.0, 3: 3.6, 2: 2.5}.get(style, 2.9); var n := maxi(1, int((L - .6) / cw)); var cell := L / n
	var dir := (b - a) / L; var out := dir.cross(Vector3.UP).normalized()
	var bs := Basis(Vector3.UP.cross(-out), Vector3.UP, -out)
	var trim := Color("d9cdb6") if col.r - col.b > .22 and col.g < .45 else (col.lightened(.28) if style in [2, 4, 7] else Color("e3dccd"))
	for fl in range(nowin, int(h / 3.0 + .1)):
		if style == 4 and fl == 0: continue
		var nm := "win_sash"; var cy := 1.65; var hw := .52; var sc := Vector3.ONE; var y := fl * 3.0
		match style:
			2:
				nm = "win_geo"; cy = 1.62; hw = .5
				if fl > 2: nm = "win_geo2"; cy = 1.4
			3: nm = "win_upvc"; cy = 1.75; hw = 1.05
			5: nm = "win_wall"; cy = 1.5; hw = cell * .46; sc = Vector3(cell, 1, 1)
			6:
				if fl != 1 or h < 5.0: continue
				nm = "win_unit"; cy = 1.2; hw = cell * .4; sc = Vector3(cell * .8, 1, 1)
			7: nm = "win_cott"; cy = 1.6; hw = .46
		var hc := cell * .5 - .15
		if hw > hc and not style in [5, 6]: sc.x = hc / hw
		if y + cy + .5 > h - .5: continue
		for i in n:
			var at := a + dir * (i + .5) * cell + Vector3(0, y + cy, 0); var rr := r2.randf(); if not ghost: kit.put(nm, xf * Transform3D(bs * Basis.from_scale(sc), at + out * .03), trim if style != 7 else SHUT[int(absf(a.x + xf.origin.x) * 3.0) % 5], rr)
			if grot > 1 and (grot > 2 or r2.randf() < .36):
				var bd := "c:screen" if grot == 4 else ("c:ply_t" if fl == 0 and r2.randf() < .4 else "c:ply")
				if not ghost: kit.put(bd, xf * Transform3D(bs * Basis.from_scale(Vector3(minf(hw, hc) * 2.0 + .10, {1: .78, 2: .95, 3: .62}.get(style, .6) * 2.0 + .10, 1)), at + out * .09))

## A copy of a kit part in the current plot's space.
func k(nm: String, p: Vector3, tint := Color.WHITE, sd := -1.0, sc := Vector3.ONE, ry := 0.0) -> void:
	kit.put(nm, kx * Transform3D(Basis(Vector3.UP, ry) * Basis.from_scale(sc), p), tint, r2.randf() if sd < 0 else sd)

func shade(xf: Transform3D, p: Vector3, w: float, d: float, dark := .75, blob := false) -> void:
	var keep := MK.rid; MK.rid = -2 - keep if keep >= 0 else -1; var m: MK = c(xf * p).s; m.kind = 1 if blob else 0; m.xf = xf; var x := w * .5; var cc := Color(dark, dark, dark)
	if blob: m.quad(p + Vector3(-x, 0, d * .5), p + Vector3(x, 0, d * .5), p + Vector3(x, 0, -d * .5), p + Vector3(-x, 0, -d * .5), cc)
	else: m.quad(p + Vector3(-x, 0, 0), p + Vector3(x, 0, 0), p + Vector3(x, 0, -d), p + Vector3(-x, 0, -d), cc, [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	m.xf = Transform3D.IDENTITY; MK.rid = keep

func out_xf(pos: Vector3, out: Vector3) -> Transform3D: return Transform3D(Basis(Vector3.UP, atan2(-out.x, -out.z)), pos)

func sign3(text: String, xf: Transform3D, p: Vector3, size: float, col: Color, maxw := 0.0, glow := true) -> Label3D:
	var l := Label3D.new()
	l.text = text; l.font = UI.F_TITLE; l.font_size = 64; l.outline_size = 0; l.modulate = col
	l.pixel_size = size / 64.0
	if maxw > 0.0:
		var tw := UI.F_TITLE.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x * l.pixel_size
		if tw > maxw: l.pixel_size *= maxw / tw
	l.transform = Hill.lift(xf * Transform3D(Basis(Vector3.UP, PI), p), false)
	l.double_sided = false; l.visibility_range_end = 95.0; l.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	l.shaded = false
	signs.add_child(l)
	return l

# ------------------------------------------------------------- roads
func _node(p: Vector3) -> int:
	for i in nodes.size(): if nodes[i].distance_squared_to(p) < 1.0: return i
	nodes.append(p); adj.append([]); tadj.append([]); return nodes.size() - 1

func _link(a: Vector3, b: Vector3, quiet := false) -> void:
	var i := _node(a); var j := _node(b)
	adj[i].append(j); adj[j].append(i)
	if not quiet: tadj[i].append(j); tadj[j].append(i)

## How each road has been looked after: 0 just resurfaced, 1 cracked, patched and full of holes.
static func worn(a: Vector3, b: Vector3) -> float:
	var m := (a + b) * .5; if m.x > 100.0: return .05
	if m.distance_to(Vector3(-190, 0, -290)) < 75.0: return .95 # the end of town where he lives
	return [.0, .25, .45, .7, .15, .55, .9, .35][absi(hash([roundi(m.x / 30.0) if absf(a.x - b.x) < 1.0 else 77, roundi(m.z / 30.0) if absf(a.z - b.z) < 1.0 else 55])) % 8]
func _road(a: Vector3, b: Vector3, hwid := HW, trim0 := HW, trim1 := HW, style := -1, way := false) -> void:
	var d := (b - a).normalized(); var s := Vector3(d.z, 0, -d.x) * hwid
	var p := a + d * trim0; var q := b - d * trim1
	var L := p.distance_to(q); var n := maxi(1, int(L / 40.0))
	for i in n:
		var u := p.lerp(q, float(i) / n); var v := p.lerp(q, float(i + 1) / n)
		var m: MK = c((u + v) * .5).g; m.kind = 13 if L < 120 and trim0 > 0 and trim1 > 0 and (absf(a.x) + absf(b.x) < 230 or absf(a.z - 60) < 1) else 1; m.noline = hwid
		if i == 0 and m.kind == 13 and style < 0:
			for e: float in ([2.2, L - 2.2] as Array[float]):
				var Z := p + d * e; var o_ := s.normalized(); var z0 := Z + o_ * (hwid + .75); var z1 := Z - o_ * (hwid + .75); zebras.append([Bend.at(Z), Bend.at(z0), Bend.at(z1)])
				for sd: float in [1.0, -1.0]: # a flashing beacon on each pavement
					var B := Z + o_ * (hwid + .42) * sd + d * (2.3 if e < 5.0 else -2.3); var g: MK = c(B).g; var k0 := g.kind; g.kind = 0
					for j in 6: g.cyl(B + Vector3(0, j * .44, 0), B + Vector3(0, (j + 1) * .44, 0), .05, .05, 7, Color("f2f2ee" if j % 2 else "22242a"), false)
					g.ball(B + Vector3(0, 2.78, 0), Vector3(.17, .17, .17), Color("ffa21f"), 9, 6); g.kind = k0; halo(c(B).l, B + Vector3(0, 2.78, 0), .55, Color("ffb040")); col_box(B + Vector3(0, 1.3, 0), Vector3(.12, 2.6, .12))
		if style >= 0: m.kind = style
		else: m.kind += snappedf(worn(a, b), .1) * .2 + (.25 if way else 0.0)
		var tone := Color(SETT if style == 21 else TAR)
		var y := Vector3(0, -.12, 0)
		m.quad(u - s + y, v - s + y, v + s + y, u + s + y, tone, [Vector2(-hwid, L * i / n), Vector2(-hwid, L * (i + 1) / n), Vector2(hwid, L * (i + 1) / n), Vector2(hwid, L * i / n)], Vector3.UP); m.C.resize(m.C.size() - 4); var rc := tone.srgb_to_linear(); rc.a = L / 255.0 if trim0 > 0 and trim1 > 0 else 1.0; m.C.append_array([rc, rc, rc, rc])

## One-way streets: [which line of crossings runs along it, from, to]
const ONEWAY := [[Vector2i(2, 2), Vector2i(1, 2)], [Vector2i(1, 3), Vector2i(1, 2)], [Vector2i(2, 1), Vector2i(2, 2)], [Vector2i(0, 1), Vector2i(1, 1)]] # crossings as (column, row)
func _way(k: int, r: int, k2: int, r2: int) -> int: # 1 the way it is laid, -1 against it, 0 both ways
	for q in ONEWAY:
		if q[0] == Vector2i(k, r) and q[1] == Vector2i(k2, r2): return 1
		if q[1] == Vector2i(k, r) and q[0] == Vector2i(k2, r2): return -1
	return 0
func _single(a: Vector3, b: Vector3, dir: int) -> void: # a street everybody drives the same way along
	if dir < 0: var t := a; a = b; b = t
	_road(a, b, HW, HW, HW, -1, true); _link(a, b); tadj[_node(b)].erase(_node(a)); var d := (b - a).normalized(); var s := Vector3(d.z, 0, -d.x)
	for x: float in [-1.0, 1.0]: # no entry at the far end, a blue arrow at the near one
		_disc(b - d * (HW + 1.1) + s * x * (HW + .55), d, true); _disc(a + d * (HW + 1.1) + s * x * (HW + .55), -d, false)
func _disc(p: Vector3, face: Vector3, no: bool) -> void:
	var m: MK = c(p).t; var u := face.cross(Vector3.UP).normalized(); var h := Vector3(0, 2.35, 0); m.cyl(p, p + Vector3(0, 2.72, 0), .036, .036, 7, Color("7d858f")); m.cyl(p + h - face * .012, p + h + face * .030, .31, .31, 20, Color("e8ebee")); m.cyl(p + h + face * .02, p + h + face * .040, .285, .285, 20, Color("c8242c") if no else Color("1f5fae"))
	var f := p + h + face * .048; var q := func(x0: float, y0: float, x1: float, y1: float) -> void: m.quad(f + u * x0 + Vector3(0, y0, 0), f + u * x1 + Vector3(0, y0, 0), f + u * x1 + Vector3(0, y1, 0), f + u * x0 + Vector3(0, y1, 0), Color("f4f5f6"), [], face)
	if no: q.call(-.20, -.045, .20, .045)
	else: q.call(-.035, -.18, .035, .06); m.tri(f + u * -.12 + Vector3(0, .04, 0), f + u * .12 + Vector3(0, .04, 0), f + Vector3(0, .20, 0), Color("f4f5f6")); m.tri(f + u * .12 + Vector3(0, .04, 0), f + u * -.12 + Vector3(0, .04, 0), f + Vector3(0, .20, 0), Color("f4f5f6"))
	col_box(p + Vector3(0, 1.3, 0), Vector3(.12, 2.6, .12))
func _roads() -> void:
	var ex := func(r: int) -> Vector3: return Vector3(esp(ZS[r]), 0, ZS[r])
	for r in 6:
		for k in 5:
			var a := Vector3(XS[k], 0, ZS[r])
			var b: Vector3 = Vector3(XS[k + 1], 0, ZS[r]) if k < 4 else ex.call(r)
			var way := _way(k, r, k + 1, r)
			if way != 0: _single(a, b, way)
			else: _road(a, b); _link(a, b, Closes.shut("h", r, k))
			_kerb_lamps(a, b)
		for k in 6:
			var p: Vector3 = Vector3(XS[k], 0, ZS[r]) if k < 5 else ex.call(r)
			gquad(p.x - HW, p.z - HW, p.x + HW, p.z + HW, -.118, 21 if k == 3 and r == 4 else 4, SETT if k == 3 and r == 4 else TAR)
			if r in [3, 4] and k == 3: _road(p, Vector3(XS[k], 0, ZS[r + 1]), HW, HW, HW, 21); _link(p, Vector3(XS[k], 0, ZS[r + 1]), true)
			elif r < 5 and k < 5:
				var way := _way(k, r, k, r + 1)
				if way != 0: _single(p, Vector3(XS[k], 0, ZS[r + 1]), way)
				else: _road(p, Vector3(XS[k], 0, ZS[r + 1])); _link(p, Vector3(XS[k], 0, ZS[r + 1]), Closes.shut("v", r, k))
				_kerb_lamps(p, Vector3(XS[k], 0, ZS[r + 1]))
	for i in 99: # the curve is laid in straight lengths that never quite meet: one strip of tarmac runs underneath all of it
		var z0 := -345.0 + i * 5.0; if z0 > 149.0: break
		var a := esp(z0); var b := esp(z0 + 5.4); var m: MK = c(Vector3(a, 0, z0 + 2.0)).g; m.kind = 4; m.noline = 1; m.quad(Vector3(a - HW - 4.0, -.165, z0), Vector3(b - HW - 4.0, -.165, z0 + 5.4), Vector3(b + HW, -.165, z0 + 5.4), Vector3(a + HW, -.165, z0), Color(TAR), [], Vector3.UP)
	for r in 5: # esplanade curve
		var n := 8
		for i in n:
			var z0 := lerpf(ZS[r], ZS[r + 1], float(i) / n); var z1 := lerpf(ZS[r], ZS[r + 1], float(i + 1) / n)
			var a := Vector3(esp(z0), 0, z0); var b := Vector3(esp(z1), 0, z1)
			_road(a, b, HW, HW if i == 0 else 0.0, HW if i == n - 1 else 0.0); _link(a, b)
			if i % 2 == 0: _lamp(Vector3(esp(z0) + HW + 1.0, 0, z0 + 3), Vector3(-1, 0, 0), true)
	# bridge + south side
	var b0 := Vector3(0, 0, 150); var b1 := Vector3(0, 0, 230)
	_road(b0, b1); _link(b0, b1)
	for r in 2:
		for k in range(1, 5):
			var p := Vector3(XS[k], 0, SZ[r])
			gquad(p.x - HW, p.z - HW, p.x + HW, p.z + HW, -.118, 4, TAR)
			if k < 4: _road(p, Vector3(XS[k + 1], 0, SZ[r])); _link(p, Vector3(XS[k + 1], 0, SZ[r])); _kerb_lamps(p, Vector3(XS[k + 1], 0, SZ[r]))
			if r == 0: _road(p, Vector3(XS[k], 0, SZ[1])); _link(p, Vector3(XS[k], 0, SZ[1])); _kerb_lamps(p, Vector3(XS[k], 0, SZ[1]))

func _kerb_lamps(a: Vector3, b: Vector3) -> void:
	var d := (b - a).normalized(); var s := Vector3(d.z, 0, -d.x)
	var L := a.distance_to(b); var i := 0; var t := 14.0
	while t < L - 9.0:
		var sd := 1.0 if i % 2 == 0 else -1.0
		_lamp(a + d * t + s * sd * (HW + .7), -s * sd)
		i += 1; t += 24.0

## A bloom of light in the air. way: 1 seen from anywhere, 2 only from in front of what carries it, 3 only from behind.
static func halo(g: MK, at: Vector3, size: float, col: Color, way := 1.0) -> void:
	g.kind = way; g.noline = size; g.quad(at, at, at, at, col, [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)], Vector3.UP); g.kind = 0.0; g.noline = 0.0
func lamp_head(p: Vector3, inward: Vector3, fancy: bool) -> Vector3: return p + (Vector3(0, 3.62, 0) if fancy else inward * 1.42 + Vector3(0, 5.60, 0))
## A name plate a little way into every road, on alternate sides, wherever it leaves another
func _plates() -> void:
	var id := func(n: String) -> String: return "st_" + ({"The Esplanade": "esplanade", "St. Mary Street": "mary", "Custom House Quay": "quay"}.get(n, n.get_slice(" ", 0).to_lower()) as String)
	var stand := func(n: String, at: Vector3, f: Vector3) -> void:
		var along := Vector3(f.z, 0, -f.x)
		for o: float in [0.0, 1.3, -1.3, 2.6, -2.2, 3.9]: # clear of everybody's gate, and of lamps
			var p := at + along * o; if mouth(p) or not on_land(p) or buildings.any(func(b): return absf((b.door - p).dot(along)) < 1.35 and absf((b.door - p).dot(f)) < 9.0) or Array(lamps).any(func(l): return Vector2(l.x - p.x, l.z - p.z).length() < 1.9): continue
			bit(id.call(n), p, f); col_box(p + Vector3(0, .45, 0), Vector3(1.3, .9, .12), atan2(-f.x, -f.z)); plates += 1; return
	for i in XS.size():
		for j in ZS.size():
			var s := 1.0 if (i + j) % 2 == 0 else -1.0; var u := 1.0 if j < ZS.size() - 1 else -1.0; var x: float = XS[i]; var z: float = ZS[j]
			if i != 3 or z < -100.0: stand.call(NS_N[i], Vector3(x + s * (HW + PW - .18), 0, z + u * 10.6), Vector3(-s, 0, 0))
			var v := 1.0 if i < XS.size() - 1 else -1.0; if i == 3 and z > -60.0: continue
			stand.call(EW_N[j], Vector3(x + v * 10.6, 0, z - s * (HW + PW - .18)), Vector3(0, 0, s))
	for i in Portland.PX.size():
		stand.call(Portland.NS[i], Vector3(Portland.PX[i] + HW + PW - .18, 0, Portland.PZ[1] + 10.6), Vector3(-1, 0, 0)); if i < Portland.PZ.size(): stand.call(Portland.EW[i], Vector3(Portland.PX[1] + 10.6, 0, Portland.PZ[i] - HW - PW + .18), Vector3(0, 0, 1))
	for j in 2: for x: float in [-190.0, 82.0]: stand.call(EW_N[6 + j], Vector3(x, 0, SZ[j] + HW + PW - .18), Vector3(0, 0, -1))
func on_land(p: Vector3) -> bool: return not (p.x > PIT[0] - 2 and p.x < PIT[1] + 2 and p.z > PIT[4] - 2 and p.z < PIT[3] + 2) and p.x < esp(p.z) - 6.0

## Light lying on the ground. The road is lower than the pavement, so it is cut at the kerb and each part lies on its own: in one sheet it hung over the road at ankle height and lit up everybody's shoes
static func pool(g: MK, c: Vector3, f: Vector3, r: float, col: Color) -> void:
	f = Vector3(f.x, 0, f.z).normalized(); var s := Vector3(-f.z, 0, f.x); var n := 8; var w := 2.0 * r / n; var rows := []
	for i in n:
		var cut := []; var was := 0
		for j in int(r * 20.0) + 1:
			var t := -r + j * .1; var q := c + s * (-r + (i + .5) * w) + f * t; var h := 1 if on_road(q.x, q.z) else 2
			if h != was: cut.append([t if was else -r, h]); was = h
		if not rows.is_empty() and rows[-1][2] == cut: rows[-1][1] = i + 1
		else: rows.append([i, i + 1, cut])
	for o in rows:
		var a: float = -r + o[0] * w; var b: float = -r + o[1] * w
		for j in (o[2] as Array).size():
			var t0: float = o[2][j][0]; var t1: float = o[2][j + 1][0] if j + 1 < (o[2] as Array).size() else r; var y := Vector3(0, -.07 if o[2][j][1] == 1 else .02, 0); var uv := []; var v := []
			for e: Vector2 in [Vector2(a, t1), Vector2(b, t1), Vector2(b, t0), Vector2(a, t0)]: v.append(c + s * e.x + f * e.y + y); uv.append(Vector2(e.x, e.y) / (2.0 * r) + Vector2(.5, .5))
			g.quad(v[0], v[1], v[2], v[3], col, uv, Vector3.UP)
func _lamp(p: Vector3, inward: Vector3, fancy := false) -> void:
	if mouth(p): return
	var e := c(p); var lx := out_xf(p, inward)
	if fancy:
		kit.put("lamp_vic", lx)
		kit.put("banner", lx * Transform3D(Basis(Vector3.UP, PI / 2), Vector3.ZERO), Color(["ff4f5e", "ffd23f", "19b3b8"][absi(int(p.z)) % 3]))
	else: kit.put("lamp", lx)
	shade(Transform3D.IDENTITY, p + Vector3(0, .012, 0), .9, .9, .9, true)
	lamps.append(p + inward * 1.3 + Vector3(0, 5.3, 0))
	var g: MK = e.l; pool(g, p + inward * 1.4, inward, 5.2, Color("ff9a4a").darkened(.12))
	halo(g, lamp_head(p, inward, fancy), 2.6 if fancy else 3.0, Color("ffc27a") if fancy else Color("ffab5e"))
	col_box(p + Vector3(0, 1.5, 0), Vector3(.2, 3, .2))

# ------------------------------------------------------------- buildings
func roof(m: MK, w: float, d: float, h: float, z0: float, rh: float, kind: String, style: int, col: Color, sd: float, wallc: Color, wstyle: int) -> void:
	m.kind = style + sd
	var x := w * .5; var o := .28
	if kind == "gable":
		var sl := Vector2(d * .5 + o, rh).length()
		m.noline = w + o * 2
		var U := [Vector2(0, 0), Vector2(w + o * 2, 0), Vector2(w + o * 2, sl), Vector2(0, sl)]
		var ez := rh * o / (d * .5)
		m.quad(Vector3(x + .05, h - ez, z0 - o), Vector3(-x - .05, h - ez, z0 - o), Vector3(-x - .05, h + rh, z0 + d * .5), Vector3(x + .05, h + rh, z0 + d * .5), col, U)
		m.quad(Vector3(-x - .05, h - ez, z0 + d + o), Vector3(x + .05, h - ez, z0 + d + o), Vector3(x + .05, h + rh, z0 + d * .5), Vector3(-x - .05, h + rh, z0 + d * .5), col, U)
		m.kind = (8 if wstyle in [1] else 0) + sd; m.noline = d
		for s: float in [1.0, -1.0]:
			var a := Vector3(x * s, h, z0 + (d if s > 0 else 0.0)); var b := Vector3(x * s, h, z0 + (0.0 if s > 0 else d)); var t := Vector3(x * s, h + rh, z0 + d * .5)
			m.quad(a, b, t, t, wallc, [Vector2(0, 0), Vector2(d, 0), Vector2(d * .5, rh), Vector2(d * .5, rh)], Vector3(s, 0, 0))
	elif kind == "hip":
		var ins := minf(d * .5, w * .42)
		var pts := [Vector3(x + o, h, z0 - o), Vector3(-x - o, h, z0 - o), Vector3(-x - o, h, z0 + d + o), Vector3(x + o, h, z0 + d + o)]
		var r0 := Vector3(x - ins, h + rh, z0 + d * .5); var r1 := Vector3(-x + ins, h + rh, z0 + d * .5)
		var sl := Vector2(d * .5, rh).length()
		m.noline = 999
		m.quad(pts[0], pts[1], r1, r0, col, [Vector2(0, 0), Vector2(w, 0), Vector2(w - ins, sl), Vector2(ins, sl)])
		m.quad(pts[2], pts[3], r0, r1, col, [Vector2(0, 0), Vector2(w, 0), Vector2(w - ins, sl), Vector2(ins, sl)])
		m.quad(pts[1], pts[2], r1, r1, col, [Vector2(0, 0), Vector2(d, 0), Vector2(d * .5, sl), Vector2(d * .5, sl)])
		m.quad(pts[3], pts[0], r0, r0, col, [Vector2(0, 0), Vector2(d, 0), Vector2(d * .5, sl), Vector2(d * .5, sl)])
		m.kind = 0.0 + sd; m.noline = 999
		m.box(Vector3(0, h - .08, z0 + d * .5), Vector3(w + o * 2, .14, d + o * 2), Color("efe9da"))
	else:
		m.kind = 11 + sd; m.noline = 999
		m.quad(Vector3(-x, h, z0 + d), Vector3(x, h, z0 + d), Vector3(x, h, z0), Vector3(-x, h, z0), Color("6d7080"), [Vector2(0, 0), Vector2(w, 0), Vector2(w, d), Vector2(0, d)])

var hole := []; var cut := Rect2(); var way_side := 0; var ghost := false # only counting: so that moving a window never reshuffles the rest of the town
var way_in := 0.0 # half the width of a grand entrance, while its front is being built
func shell(m: MK, w: float, d: float, h: float, z0: float, style: int, side: int, col: Color, sd: float, split := 0.0, f_l := 0, f_r := 0) -> void:
	var x := w * .5
	if split > 0.0: # right-hand strip holds the front door
		nowin = f_r; wall(m, Vector3(x, 0, z0), Vector3(x - split, 0, z0), h, style, col, sd, -1.0, true)
		nowin = f_l; wall(m, Vector3(x - split, 0, z0), Vector3(-x, 0, z0), h, style, col, fmod(sd + .11, .97), -1.0, true); nowin = 0; if way_side != 0: r2.state = way_side
	elif way_in > 0.0: # wide doors in the middle: no ground floor window over them
		var q0 := r2.state; ghost = true; wall(m, Vector3(x, 0, z0), Vector3(-x, 0, z0), h, style, col, sd); ghost = false; var q1 := r2.state; r2.state = q0
		wall(m, Vector3(x, 0, z0), Vector3(way_in, 0, z0), h, style, col, sd, -1.0, true); nowin = 1; wall(m, Vector3(way_in, 0, z0), Vector3(-way_in, 0, z0), h, style, col, sd, -1.0, true); nowin = 0; wall(m, Vector3(-way_in, 0, z0), Vector3(-x, 0, z0), h, style, col, sd, -1.0, true); r2.state = q1
	else: wall(m, Vector3(x, 0, z0), Vector3(-x, 0, z0), h, style, col, sd)
	shade(kx, Vector3(0, .02, z0), w + .5, 1.3, .9)
	if hole.size() > 0: cut = Rect2(-float(hole[0]) - .24 * float(hole[1]) + x - .50, 1.62 - .545, 1.0, 1.09)
	wall(m, Vector3(-x, 0, z0 + d), Vector3(x, 0, z0 + d), h, 1 if style == 4 else style, col, fmod(sd + .37, 1.0)); cut = Rect2()
	wall(m, Vector3(-x, 0, z0), Vector3(-x, 0, z0 + d), h, side, col, fmod(sd + .61, 1.0))
	wall(m, Vector3(x, 0, z0 + d), Vector3(x, 0, z0), h, side, col, fmod(sd + .83, 1.0))

## Generic plot. Returns the building record.
func plot(kind: String, pos: Vector3, out: Vector3, w: float, o := {}) -> Dictionary:
	var xf := out_xf(pos, out); kx = xf
	if kind in ["terr", "geo", "cott", "shop", "pub"]: w *= Bend.wide(pos, out) # a row still fills its street exactly
	MK.rise = _sill(xf, 0.0 if kind in ["villa", "big", "pub", "shop"] else w * .5 - 1.1, {terr = 1.2, semi = 4.0, geo = .8, cott = .5}.get(kind, 0.0)); MK.seat(pos, out)
	var e := c(pos); var f: MK = e.f; var t: MK = e.t
	f.xf = xf; t.xf = xf; t.kind = 0; var dq := r2.randf()
	var sd := rng.randf_range(.02, .97)
	var dodgy: bool = o.get("dodgy", false)
	var h := 6.0; var d := 9.0; var z0 := 0.0; var price := 30000; var tier := 1
	var door := Vector3(w * .5 - 1.1, 0, 0); var dc := Color(([ "b3202f", "2a3560", "2d6f5a", "15151f", "ffd23f", "19808a", "6b2350"] if not dodgy else ["7a3f3c", "3a4256", "3f5a50", "2b2b33", "7a6a48", "4a5f68", "54405a"])[rng.randi() % 7])
	grot = 0
	if dodgy and kind in ["terr", "semi"]: var g0 := r2.randf(); grot = 4 if g0 < .08 else (3 if g0 < .19 else (2 if g0 < .38 else 1)) # 1 shabby, 2 a window or two boarded, 3 boarded up, 4 screened off
	hole = Backs.opening(buildings.size(), kind, w, {terr = 1, semi = 2, cott = 3, geo = 4, villa = 5}[kind], dodgy) if kind in ["terr", "semi", "cott", "villa", "geo"] else []
	match kind:
		"terr":
			z0 = 2.2; d = 8.5; h = 5.8
			var col := Color(BRICK[rng.randi() % 5]) if rng.randf() < .7 else Color((DRAB if dodgy else PASTEL)[rng.randi() % 5])
			var st := 1 if col.r < .75 and not (col.to_html(false) in DRAB) else 0
			if o.has("stone"): col = Color(["c9ab72", "c0a068", "d2b684", "b8a07a"][int(sd * 40) % 4]); st = 1
			if dodgy and st == 1: col = col.lerp(Color("7d6a5e"), .38)
			shell(f, w, d, h, z0, 1 if st == 1 else (3 if dodgy else 2), 8 if st == 1 else 0, col, sd, 2.2, 0 if dodgy else 1, 1)
			_trim(w, h, z0, col, sd, dodgy); if st == 1: k("band", Vector3(0, 3.0, z0), Color("d9cdb6"), .5, Vector3(w, 1, 1))
			roof(f, w, d, h, z0, 2.5, "gable", 9, Color("5d6274") if rng.randf() < .7 else Color("9a4a35"), sd, col, 1)
			_chimney(t, Vector3(w * .5 - .1, h + 2.2, z0 + d * .5), col)
			if not dodgy: _bay(f, t, -w * .5 + 1.75, z0, 2.5, 3.0, col, sd)
			f.kind = 8.0 + sd; f.noline = w - 1.3
			f.box(Vector3(-.55, .42, .12), Vector3(w - 1.3, .84, .22), col.darkened(.12)); col_box(xf * Vector3(-.55, .42, .12), Vector3(w - 1.3, .84, .25), xf.basis.get_euler().y)
			k("wheelie", Vector3(-w * .5 + .55, 0, z0 - 1.0), Color(["2d6f5a", "3f4452", "3f63c9", "6b4a38"][r2.randi() % 4]), .5, Vector3.ONE, r2.randf_range(-.3, .3)); shade(kx, Vector3(-w * .5 + .55, .02, z0 - 1.0), 1.0, 1.1, .9, true)
			if dodgy and rng.randf() < .55: _junk(t, Vector3(-w * .5 + 1.6, 0, 1.2))
			price = int(lerpf(17000, 26000, sd)) if dodgy else int(lerpf(30000, 42000, sd))
		"semi":
			z0 = 5.5; d = 8.5; h = 5.6; var col := Color((DRAB if dodgy else PASTEL)[rng.randi() % 5])
			var q0 := r2.state; ghost = true; wall(f, Vector3(w * .5, 0, z0), Vector3(-w * .5, 0, z0), h, 3, col, sd); ghost = false; way_side = r2.state; r2.state = q0
			shell(f, w, d, h, z0, 3, 0, col, sd, 2.3, 0, 1); way_side = 0; _trim(w, h, z0, col, sd, dodgy)
			roof(f, w, d, h, z0, 2.6, "hip", 10, Color("9a4a35") if rng.randf() < .6 else Color("6a4438"), sd, col, 0)
			_chimney(t, Vector3(0, h + 2.3, z0 + d * .5), Color("97604a"))
			_garden(t, f, w, z0, sd, dodgy); tier = 2
			price = int(lerpf(34000, 52000, sd) * (.75 if dodgy else 1.0))
		"geo":
			z0 = 1.8; d = 12.0; h = 12.0 if sd < .7 else 9.0; var col := Color(PASTEL[int(sd * 97) % 9])
			shell(f, w, d, h, z0, 2, 0, col, sd, 2.4, 3 if h > 10 else 2, 1)
			roof(f, w, d, h, z0, 0, "flat", 11, col, sd, col, 0)
			f.kind = 0.0 + sd; f.noline = 999
			f.box(Vector3(0, h + .12, z0 + d * .5), Vector3(w + .3, .30, d + .4), col.lightened(.3))
			f.box(Vector3(0, h + .55, z0 + .15), Vector3(w, .7, .3), col.lightened(.12))
			f.box(Vector3(0, 3.02, z0 - .12), Vector3(w, .16, .30), col.lightened(.25))
			_bay(f, t, -w * .5 + 2.1, z0, 2.9, h - 3.0, col, sd, 2)
			var tc := col.lightened(.28)
			for q in 6: k("balcony", Vector3(w * .5 - .45 - q * .1 * 0 - (q + .5) * (w - 3.4) / 6.0 + .35, 3.02 if h > 10 else 3.02, z0), tc, .5, Vector3((w - 3.4) / 6.0, 1, 1)) if q < 3 else null
			for q in int(w): k("parapet", Vector3(-w * .5 + (q + .5) * w / int(w), h + .02, z0), tc, .5, Vector3(w / int(w), 1, 1))
			k("band", Vector3(0, 6.0, z0), tc, .5, Vector3(w, 1, 1)); k("band", Vector3(0, .5, z0), col.darkened(.12), .5, Vector3(w, 1.6, .7)); if h > 10: k("band", Vector3(0, 9.0, z0), tc, .5, Vector3(w, 1, 1))
			k("pipe", Vector3(-w * .5 + .12, 0, z0), Color.WHITE, .5, Vector3(1, h - .4, 1)); k("stack", Vector3(w * .5 - .4, h + 1.2, z0 + d * .5), Color("97604a"))
			_railing(t, w, .15); tier = 4
			price = int(lerpf(96000, 165000, sd))
		"cott":
			z0 = .9; d = 7.5; h = 5.4; var col := Color(PASTEL[int(sd * 131) % 9])
			shell(f, w, d, h, z0, 7, 0, col, sd, 2.3, 0, 1); _trim(w, h, z0, col, sd, false)
			if o.has("th"): roof(f, w, d, h - .15, z0, 3.5, "gable", 11, Color("b59660"), sd, col, 0); f.kind = 11 + sd; f.box(Vector3(0, h + 3.36, z0 + d * .5), Vector3(w + .3, .34, .9), Color("a38450"), Vector2(1, .5)); f.box(Vector3(0, h - .32, z0 - .16), Vector3(w + .1, .36, .34), Color("a88a56")) # thatch, with a ridge along the top and thick eaves
			else: roof(f, w, d, h, z0, 2.6, "gable", 9, Color("4f5468"), sd, col, 0)
			_chimney(t, Vector3(-w * .5 + .4, h + 2.2, z0 + d * .5), Color("97604a")); tier = 3
			k("basket", Vector3(w * .5 - 2.0, 2.35, z0)); k("planter", Vector3(-w * .5 + 1.6, 0, z0 - .42), Color.WHITE, .5, Vector3(.9, .9, .9))
			price = int(lerpf(52000, 78000, sd))
		"villa":
			z0 = 9.0; d = 10.0; h = 6.4; var col := Color(["f6f3ea", "f3e3c3", "e9f0f2", "fdfaf0"][rng.randi() % 4])
			way_in = 1.25; shell(f, w, d, h, z0, 5 if sd > .6 else 2, 0, col, sd); way_in = 0.0; k("band", Vector3(0, 3.1, z0), col.lightened(.3), .5, Vector3(w, 1, 1))
			if sd <= .6: _trim(w, h, z0, col, sd, false)
			if sd > .6: roof(f, w, d, h, z0, 0, "flat", 11, col, sd, col, 0)
			else: roof(f, w, d, h, z0, 3.0, "hip", 9, Color("4f5468"), sd, col, 0)
			_garden(t, f, w + 5, z0, sd, false, true)
			f.kind = 2.0 + sd; f.box(Vector3(w * .5 + 2.0, 1.5, z0 + 3), Vector3(4, 3, 6), col.darkened(.05)); col_box(xf * Vector3(w * .5 + 2.0, 1.5, z0 + 3), Vector3(4, 3, 6), xf.basis.get_euler().y)
			tier = 5; door.x = 0; price = int(lerpf(190000, 420000, sd))
		"shop", "pub":
			z0 = 0.0; d = 11.0; h = 9.0 if sd < .6 else 6.0
			var up := Color((PASTEL + BRICK)[int(sd * 197) % 14]); var sc := Color(o.get("col", SHOPC[int(sd * 83) % 8]))
			shell(f, w, d, h, z0, 4, 8 if up.r < .72 else 0, up, sd)
			roof(f, w, d, h, z0, 2.2, "gable", 9, Color("5d6274"), sd, up, 1)
			f.kind = 0.0 + sd; f.noline = 999
			f.box(Vector3(0, 3.02, -.10), Vector3(w - .6, .66, .22), sc)
			for s: float in [-1.0, 1.0]:
				k("pilaster", Vector3(s * (w * .5 - .17), 0, 0), sc); var bl := w * .5 - .34 - .62; var bn := maxi(1, roundi(bl / 1.05))
				for q in bn: k("shop_bay", Vector3(s * (.62 + (q + .5) * bl / bn), 0, -.02), sc, 1.0 + fmod(sd * 9.1 + .003, .97), Vector3(bl / bn, 1, 1))
			for q in int(w): k("cornice", Vector3(-w * .5 + (q + .5) * w / int(w), 0, 0), sc, .5, Vector3(w / int(w), 1, 1))
			_trim(w, h, z0, up, sd, false, true); k("alarm", Vector3(w * .5 - .5, 5.2 if h > 8 else 4.2, 0), sc)
			if kind == "shop": _shoptrade(w, sd, sc)
			if o.has("name"): sign3(o.name.to_upper(), xf, Vector3(0, 3.03, -.225), .50, Color(o.get("ink", "ffffff")), w - 1.0)
			if kind == "shop" and sd > .35 and not o.get("noawn", false): for q in int(w - .4): k("awning", Vector3(-w * .5 + .3 + (q + .5) * (w - .6) / int(w - .4), 0, -.14), sc, .5, Vector3((w - .6) / int(w - .4), 1, 1))
			if kind == "pub":
				t.box(Vector3(w * .5 - .1, 4.6, -.75), Vector3(.05, .05, 1.4), Color("15151f")); t.box(Vector3(w * .5 - .1, 4.05, -1.0), Vector3(.06, .95, .75), Color("ffd23f"))
				for q in 3: k("basket", Vector3(-w * .34 + q * w * .34, 3.2, -.25))
				for q in 2: k("cafeset", Vector3(-w * .28 + q * w * .56, 0, -1.0), Color.WHITE)
			door.x = 0; tier = 0; price = 0; dc = sc.darkened(.35)
		"big":
			z0 = 0.0; d = o.d; h = o.h; var col := Color(o.col)
			way_in = 0.0 if o.get("nodoor", false) or w < 7.0 else 1.95; shell(f, w, d, h, z0, o.get("style", 5), o.get("side", o.get("style", 5)), col, sd); way_in = 0.0
			roof(f, w, d, h, z0, o.get("rh", 0.0), o.get("roof", "flat"), o.get("rs", 11), Color(o.get("rc", "5d6274")), sd, col, 0)
			f.kind = 0.0 + sd; f.noline = 999
			if o.get("roof", "flat") == "flat": # felt inside the parapet, with rooflights and vents
				f.box(Vector3(0, h + .53, d * .5), Vector3(w - .5, .08, d - .5), Color("7f8a92"))
				for q in int(w / 7.0):
					var rx := -w * .5 + 4.0 + q * 7.0
					f.box(Vector3(rx, h + .60, d * .5), Vector3(.10, .06, d - .6), Color("6c767e"))
					if absf(rx + 2.6 - w * .2) > 3.2: f.box(Vector3(rx + 2.6, h + .70, d * .30), Vector3(1.5, .30, 2.6), Color("b9d3dc")); f.box(Vector3(rx + 2.6, h + .70, d * .72), Vector3(1.5, .30, 2.6), Color("b9d3dc"))
					elif d > 14.0: f.box(Vector3(rx + 2.6, h + .85, d * .8), Vector3(1.1, .6, 1.1), Color("8f9aa1"))
			if o.get("roof", "flat") == "flat": f.box(Vector3(0, h + .25, d * .5), Vector3(w + .3, .5, d + .3), col.lightened(.15)); f.box(Vector3(w * .2, h + 1.2, d * .5), Vector3(4, 1.6, 3), col.darkened(.2))
			if o.has("name"):
				var bw: float = minf(w * .75, o.name.length() * .85 * o.get("sz", 1.0) + 2.0); var by: float = o.get("sy", 3.7)
				f.box(Vector3(0, by, -.2), Vector3(bw, 1.3 * o.get("sz", 1.0), .35), Color(o.get("scol", "b3202f"))); sign3(o.name.to_upper(), xf, Vector3(0, by, -.42), o.get("sz", 1.0), Color(o.get("ink", "ffffff")), bw - .8)
			f.box(Vector3(0, 2.9, -1.2), Vector3(5.5, .22, 2.6), Color(o.get("scol", "b3202f")).darkened(.1))
			for s: float in [-1.0, 1.0]: t.cyl(Vector3(2.5 * s, 0, -2.2), Vector3(2.5 * s, 2.9, -2.2), .08, .08, 6, Color("cfd6e4"))
			door.x = 0; tier = 0; price = 0; dc = Color("19808a")
	# door
	if kind != "big" or not o.get("nodoor", false):
		var dw := 1.0 if kind != "big" else 2.6
		t.box(Vector3(door.x, 1.12, z0), Vector3(dw + .1, 2.24, .03), Color("efe9da")); t.box(Vector3(door.x, 1.06, z0), Vector3(dw - .1, 2.05, .05), dc)
		var dk: String = "door_big" if kind == "big" else ("door_shop" if kind in ["shop", "pub"] else "door_house")
		k(dk, Vector3(door.x, 0, z0 - .005), dc if kind != "big" else Color(o.get("scol", "b3202f")), 3.0 + sd * .9 if dk == "door_big" else (1.0 + sd * .9 if dk != "door_house" else sd), Vector3(1.12, 1.08, 1) if kind in ["geo", "villa"] else Vector3.ONE)
	if grot: _shabby(w, h, d, z0, door.x, o)
	col_box(xf * Vector3(0, h * .5, z0 + d * .5), Vector3(w, h, d), xf.basis.get_euler().y)
	var lift := _footing(t, w, z0, d, kind == "big")
	f.xf = Transform3D.IDENTITY; t.xf = Transform3D.IDENTITY
	var street: String = o.get("street", "")
	num[street] = num.get(street, 0) + 1
	var b := {id = buildings.size(), kind = kind, addr = "%d %s" % [num[street], street], price = int(price / 250.0) * 250, pos = xf * Vector3(0, 0, z0 + d * .5), door = xf * Vector3(door.x, 0, z0 - 1.0), out = out, w = w, d = d, h = h, tier = tier, name = o.get("name", ""), place = o.get("place", ""), dodgy = dodgy, dc = dc, shut = grot >= 3, rid = MK.rid}
	grot = 0; b.rise = lift; buildings.append(b); MK.rise = NAN
	if b.place != "": places[b.place] = {name = b.name, pos = b.door, out = out, kind = o.get("pk", b.place), b = b.id}
	return b

## A building on a slope is level with its own front door: you step in off the ground, whichever end the door is
func _sill(xf: Transform3D, x: float, z: float) -> float: var p := xf * Vector3(x, 0, z); return Hill.at(p.x, p.z)
## The ground under a building on a slope: a course of stone down to it on the low side, or a level cut into the hill for the big ones.
func _footing(t: MK, w: float, z0: float, d: float, big := false) -> float:
	var h: float = MK.rise; var lo := INF; var hi := -INF; var a := Vector2(INF, INF); var b := -a
	for q in [[-.5, 0.0], [.5, 0.0], [-.5, 1.0], [.5, 1.0], [0.0, .5]]: var p := Bend.un(MK.stands[MK.rid] * (kx * Vector3(w * q[0], 0, z0 + d * q[1]))); var g := Hill.at(p.x, p.z); lo = minf(lo, g); hi = maxf(hi, g); a = a.min(Vector2(p.x, p.z)); b = b.max(Vector2(p.x, p.z))
	if hi - lo < .03: return h
	if big: Hill.pad(Rect2(a, b - a).grow(5.0), h); return h
	var k := t.kind; t.kind = 9 if false else 0; t.box(Vector3(0, (lo - h - 1.2) * .5, z0 + d * .5 + .02), Vector3(w - .03, h - lo + 1.2, d - .03), Color("a39c8e")); t.kind = k; return h
static func nice(n: String) -> String: ## a painted sign, written down: capitals only where they belong
	if n != n.to_upper(): return n
	var o := []; for w in n.split(" "): o.append(w.to_lower() if w in ["OF", "AND", "TO", "THE", "IN"] and not o.is_empty() else w.left(1) + w.substr(1).to_lower())
	return " ".join(o)
const STAND := {camping = "surf", nails = "hair"} # trades that borrow another's front, with a board of their own
## One of the modelled shops (assets/street/shops.bin). sx stretches it a touch so a row fills its plot exactly.
func shopfront(id: String, pos: Vector3, out: Vector3, sx: float, street: String, o := {}) -> Dictionary:
	var art: String = STAND.get(id, id); sx *= Bend.wide(pos, out); var xf := out_xf(pos, out); kx = xf; Street.mesh("shops", art); var inf: Dictionary = Street.info[art]; var w: float = inf.w * sx; var g := xf * Transform3D(Basis.from_scale(Vector3(sx, 1, 1)), Vector3.ZERO); var far := Street.mesh("shops", art, 1); var box := far.get_aabb(); MK.rise = _sill(xf, inf.door * sx, -.8); var dp := xf * Vector3(inf.door * sx, 0, -1.0)
	if dp.z < Land.EDGE and Land.mine(dp.x, dp.z): MK.rise = maxf(MK.rise, Land._lay(dp.x, dp.z) - .13) # out of town: level with the pavement, not with the soil under it
	MK.seat(pos, out); g = Hill.lift(g)
	var key: String = PLACE[id][0] if PLACE.has(id) else id; var nth: int = _nth.get(key, 0)
	if o.has("nth"): nth = o.nth
	else: _nth[key] = nth + 1
	var fr := {k = key, n = nth, nodes = [], c = 0.0}; var alt: Array = Street.names().get(id, []); if id == "surf": nth = [0, 1, 3, 4, 5, 6][nth % 6]
	var vn: int = (nth if nth < 5 else 8 + (nth - 5) % maxi(1, alt.size() - 7)) if id == "hair" else (5 + nth % 3 if id == "nails" else nth); if id == "nails": alt = Street.names().get("hair", [])
	var nm: String = o.get("name", nice(inf.name)); var ms := art
	if id == "camping": nm = "Guy Ropes"; ms = "surf~2"; far = Street.mesh("shops", ms, 1)
	if vn > 0 and not alt.is_empty() and vn % (alt.size() + 1) > 0:
		var q: Dictionary = alt[vn % (alt.size() + 1) - 1]; nm = nice(q.n)
		if not q.m.is_empty(): ms = "%s~%d" % [art, vn % (alt.size() + 1)]; far = Street.mesh("shops", ms, 1) # a chain's branches keep the first one's sign
	for i in 3: # detailed close up, light far away, and the light one alone for the shadow
		var mi := MeshInstance3D.new(); mi.mesh = Street.mesh("shops", ms) if i == 0 else far; mi.transform = g; add_child(mi); if i < 2: fr.nodes.append(mi)
		if i == 1: mi.visibility_range_begin = 66.0
		else: mi.visibility_range_end = 66.0; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if i == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	var ins := MeshInstance3D.new(); ins.mesh = Street.mesh("inside", id); ins.transform = g; ins.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ins.visibility_range_end = 66.0; add_child(ins); fr.nodes.append(ins); fr.card = Hours.hang(self, art, xf, sx); fronts.append(fr)
	var h := minf(box.end.y, 11.0); var d := 9.0; shade(xf, Vector3(0, .02, 0), w + .3, .9, .85); col_box(xf * Vector3(0, h * .5, d * .5), Vector3(w, h, d), xf.basis.get_euler().y)
	num[street] = num.get(street, 0) + 1
	var b := {id = buildings.size(), kind = "shop", addr = "%d %s" % [num[street], street], price = 0, pos = xf * Vector3(0, 0, d * .5), door = xf * Vector3(inf.door * sx, 0, -1.0), out = out, w = w, d = d, h = h, tier = 0, name = nm, place = o.get("place", ""), dodgy = false, trade = key, nth = nth, rid = MK.rid}
	var tk: MK = c(pos).t; tk.xf = xf; b.rise = _footing(tk, w, 0.0, d); tk.xf = Transform3D.IDENTITY; MK.rise = NAN
	buildings.append(b); shops.append({k = key, n = nth, uid = "%s#%d" % [key, nth], name = nm if nm != "" else "Empty shop", pos = b.door, out = out, b = b.id})
	if b.place != "": places[b.place] = {name = b.name, pos = b.door, out = out, kind = b.place, b = b.id}
	return b

## Tall old warehouses along the south quay, now homes.
const WHARF := {a = 8.6, b = 10.4, c = 8.0, d = 9.6, e = 9.0}
func wharves(a: Vector3, b: Vector3, out: Vector3, street: String, sh: int) -> void:
	var L := a.distance_to(b); var d := (b - a) / L; var list := []; var sum := 0.0; var i := sh
	while sum + 4.5 < L: var id: String = ["d", "c", "a", "e", "b", "a", "c", "b", "d", "e", "a"][i % 11]; i += 1; list.append(id); sum += WHARF[id]
	var sx := L / sum; var le := lean(a, d, out, L, 0.0, L, WHARF[list[0]] * sx * .5, 10.0) + Vector2(.9, 0); var t := le.x; sx = (L - le.x - le.y) / sum
	for id: String in list:
		var w: float = WHARF[id] * sx; var pos := a + d * (t + w * .5); t += w; var xf := out_xf(pos, out); var g := xf * Transform3D(Basis.from_scale(Vector3(sx, 1, 1)), Vector3.ZERO); var far := Street.mesh("bits", "wharf_" + id, 1); var h := far.get_aabb().end.y; var bay := 4 if id == "b" else 3
		for q in 2:
			var mi := MeshInstance3D.new(); mi.mesh = far if q else Street.mesh("bits", "wharf_" + id); mi.transform = g; add_child(mi)
			if q: mi.visibility_range_begin = 60.0
			else: mi.visibility_range_end = 60.0
		col_box(xf * Vector3(0, h * .4, 5), Vector3(w, h * .8, 10), xf.basis.get_euler().y); shade(xf, Vector3(0, .02, 0), w, .9, .85); num[street] = num.get(street, 0) + 1
		var b2 := {id = buildings.size(), kind = "wharf", addr = "%d %s" % [num[street], street], price = int(rng.randf_range(84, 150)) * 1000, pos = xf * Vector3(0, 0, 5), door = xf * Vector3((-.5 + (bay / 2 + .5) / bay) * w, 0, -1.0), out = out, w = w, d = 10.0, h = h, tier = 4, name = "", place = "", dodgy = false}
		buildings.append(b2)

## A run of shops from a to b, in order; unknown gaps are filled from a pool until the row is full.
func row(a: Vector3, b: Vector3, out: Vector3, street: String, ids: Array, pool := []) -> void:
	Street.mesh("shops", "pub"); var L := a.distance_to(b); var d := (b - a) / L; var list := ids.duplicate(); var sum := 0.0; var i := 0
	for id in list: sum += Street.info[STAND.get(id, id)].w
	while not pool.is_empty() and sum + 2.6 < L: var id: String = pool[(_fi + i) % pool.size()]; i += 1; list.append(id); sum += Street.info[STAND.get(id, id)].w
	_fi += i; var sx := L / sum; var t := 0.0; var le := Vector2.ZERO if a.z > Bend.END or list.is_empty() else lean(a, d, out, L, 0.0, L, Street.info[STAND.get(list[0], list[0])].w * sx * .5, 9.0); t = le.x; sx = (L - le.x - le.y) / sum
	for id in list:
		var w: float = Street.info[STAND.get(id, id)].w * sx; var p: Array = PLACE.get(id, []); var o := {}
		if p.size() > 0 and not places.has(p[0]): o = {place = p[0], name = p[1]}
		shopfront(id, a + d * (t + w * .5), out, sx, street, o); t += w

func _chimney(t: MK, p: Vector3, col: Color) -> void:
	t.box(p, Vector3(.55, 1.7, 1.0), col.darkened(.1)); t.box(p + Vector3(0, .85, 0), Vector3(.62, .08, 1.06), col.darkened(.3))
	k("stack", p, col); if r2.randf() < .5: k("aerial", p + Vector3(.2, .9, -.45), Color.WHITE, .5, Vector3.ONE, r2.randf() * TAU)

func _bay(f: MK, t: MK, x: float, z: float, w: float, h: float, col: Color, sd: float, style := 1) -> void:
	var a := Vector3(x + w * .5, 0, z); var b := Vector3(x + w * .5 - .6, 0, z - .8); var c2 := Vector3(x - w * .5 + .6, 0, z - .8); var d := Vector3(x - w * .5, 0, z)
	wall(f, a, b, h, style, col.lightened(.05), sd); wall(f, b, c2, h, style, col.lightened(.05), fmod(sd + .2, 1.0)); wall(f, c2, d, h, style, col.lightened(.05), fmod(sd + .4, 1.0))
	col_box(kx * Vector3(x, h * .5, z - .32), Vector3(w - .60, h, .96), kx.basis.get_euler().y); col_box(kx * Vector3(x, h * .5, z - .12), Vector3(w - .12, h, .56), kx.basis.get_euler().y) # as solid as the wall behind it
	var up := Vector3(0, h, 0); var ap := Vector3(x, h + .55, z); var tr := Color("d9cdb6") if col.r - col.b > .22 and col.g < .45 else col.lightened(.28)
	for q in [[a, b], [b, c2], [c2, d]]:
		var o2: Vector3 = (q[1] - q[0]).cross(Vector3.UP).normalized(); var ln: float = q[0].distance_to(q[1])
		for y in int(h / 3.0 + .1): kit.put("band", kx * Transform3D(Basis(Vector3.UP.cross(-o2), Vector3.UP, -o2) * Basis.from_scale(Vector3(ln + .12, 1.3, 1)), (q[0] + q[1]) * .5 + Vector3(0, (y + 1) * 3.0 - .05, 0)), tr)
	t.kind = 0
	for q in [[a, b], [b, c2], [c2, d]]: t.tri(q[0] + up, q[1] + up, ap, Color("4f5468") if style == 1 else col.lightened(.25))

func _garden(t: MK, f: MK, w: float, z0: float, sd: float, dodgy: bool, mid := false) -> void:
	if kx.origin.z < Land.EDGE: var g: MK = c(kx.origin).g; g.xf = kx; g.kind = 0; g.noline = 1; g.quad(Vector3(-w * .5, .02, 0), Vector3(-w * .5, .02, z0), Vector3(w * .5, .02, z0), Vector3(w * .5, .02, 0), Color("5f9a4c"), [], Vector3.UP); g.xf = Transform3D.IDENTITY
	var ga := kx * Vector3(-w * .5, 0, 0); var gb := kx * Vector3(w * .5 - 1.75, 0, z0); if kx.origin.z >= Land.EDGE: gquad(minf(ga.x, gb.x), minf(ga.z, gb.z), maxf(ga.x, gb.x), maxf(ga.z, gb.z), .02, 0, "5f9a4c" if not dodgy else "7a9a55")
	var hc := Color("3f7d4a") if not dodgy else Color("6a7a45")
	if sd < .5 or not dodgy:
		for s: float in [-1.0, 1.0]:
			var L := w * .5 - 1.0
			if s > 0: L -= .8
			for q in int(L): k("hedge", Vector3(s * (w * .25 + .4) - L * .5 + (q + .5) * L / int(L), 0, .3), hc, r2.randf(), Vector3(L / int(L), r2.randf_range(.92, 1.06), 1))
			shade(kx, Vector3(s * (w * .25 + .4), .02, .1), L + .4, .7, .9); col_box(kx * Vector3(s * (w * .25 + .4), .55, .3), Vector3(L, 1.1, .50), kx.basis.get_euler().y)
	for q in 5: k("shrub", Vector3(r2.randf_range(-w * .45, -w * .14 if mid else w * .08), 0, z0 - r2.randf_range(.5, 1.0)), Color.WHITE, r2.randf(), Vector3.ONE * r2.randf_range(.6, 1.0), r2.randf() * TAU)
	k("wheelie", Vector3(w * .5 - .34, 0, z0 - 2.7), Color(["2d6f5a", "3f4452", "3f63c9"][r2.randi() % 3]))
	for q in 12: k("tuft", Vector3(r2.randf_range(-w * .5, w * .25), 0, r2.randf_range(.9, z0 - .3)), Color.WHITE, r2.randf(), Vector3.ONE, r2.randf() * TAU)
	if not dodgy: _tree(t, Vector3(-w * .5 + 1.2, 0, z0 * .5), .65)
	t.box(Vector3(w * .5 - 1.1, .02, z0 * .5), Vector3(1.2, .05, z0), Color("b8b3a8"))

func _railing(t: MK, w: float, z: float) -> void:
	var x1 := w * .5 - 1.75; var L := x1 + w * .5; var n := int(L)
	for q in n: k("rail", Vector3(-w * .5 + (q + .5) * L / n, 0, z), Color.WHITE, .5, Vector3(L / n, 1, 1))
	k("rail", Vector3(w * .5 - .2, 0, z), Color.WHITE, .5, Vector3(.4, 1, 1)); var ry := kx.basis.get_euler().y
	col_box(kx * Vector3(-w * .5 + L * .5, .6, z), Vector3(L, 1.2, .12), ry); col_box(kx * Vector3(w * .5 - .2, .6, z), Vector3(.4, 1.2, .12), ry)

func _trim(w: float, h: float, z0: float, col: Color, sd: float, dodgy: bool, shop := false) -> void:
	k("gutter", Vector3(0, h - .12, z0 - .24), Color.WHITE, .5, Vector3(w, 1, 1))
	k("pipe", Vector3(-w * .5 + .14, 3.6 if shop else 0.0, z0), Color.WHITE, .5, Vector3(1, h - .2 - (3.6 if shop else 0.0), 1))
	if dodgy:
		if r2.randf() < .6: k("c:dish2", Vector3(-w * .5 + .62, h - .95, z0))
	elif r2.randf() < .2: k("dish", Vector3(-w * .5 + .55, h - .75, z0))
	if r2.randf() < .25: k("alarm", Vector3(w * .5 - .4, h - .9, z0), Color(["ffd23f", "3f63c9", "ff4f5e"][r2.randi() % 3]))

func _shoptrade(w: float, sd: float, sc: Color) -> void:
	var i := int(sd * 61.0) % 5
	if i < 3: k("aboard", Vector3(w * .5 - .9, 0, -.85), Color.WHITE, .5, Vector3.ONE, PI / 2 * 0 + r2.randf_range(-.3, .3)); shade(kx, Vector3(w * .5 - .9, .02, -.85), 1.0, .9, .9, true)
	if i == 0: k("newsbox", Vector3(-w * .5 + .8, 0, -.45), sc)
	if i == 1: k("planter", Vector3(-w * .5 + 1.2, 0, -.45), Color.WHITE, .5, Vector3(.85, .85, .8))
	if i == 3: k("cafeset", Vector3(-w * .5 + 1.5, 0, -.85)); shade(kx, Vector3(-w * .5 + 1.5, .02, -.85), 2.2, 1.0, .8, true)
	if i == 4: k("bags", Vector3(-w * .5 + .8, 0, -.4))

func _awning(t: MK, w: float, col: Color) -> void:
	var n := maxi(4, int(w / .6)); var sw := w / n
	for q in n:
		var x0 := -w * .5 + q * sw; var cc := col if q % 2 == 0 else Color("f4f1ea")
		t.quad(Vector3(x0 + sw, 2.35, -1.45), Vector3(x0, 2.35, -1.45), Vector3(x0, 2.85, -.2), Vector3(x0 + sw, 2.85, -.2), cc)
		t.quad(Vector3(x0 + sw, 2.12, -1.46), Vector3(x0, 2.12, -1.46), Vector3(x0, 2.35, -1.45), Vector3(x0 + sw, 2.35, -1.45), cc.darkened(.12))

func _pot(t: MK, p: Vector3, hang := false) -> void:
	var y := 2.2 if hang else 0.0
	t.cyl(p + Vector3(0, y, 0), p + Vector3(0, y + .35, 0), .16, .22, 7, Color("b5684a"))
	t.ball(p + Vector3(0, y + .52, 0), Vector3(.30, .24, .30), Color("4a8f4a"), 7, 5)
	for q in 5: t.ball(p + Vector3(cos(q * 1.26) * .2, y + .60, sin(q * 1.26) * .2), Vector3.ONE * .07, Color(["ff4f5e", "ffd23f", "ff9ecb"][q % 3]), 5, 3)

## What nobody has fixed: doors sealed, weeds, a gutter hanging off, names on the walls.
var grot := 0
func _shabby(w: float, h: float, d: float, z0: float, dx: float, o: Dictionary) -> void:
	if grot == 4: k("c:doorsteel", Vector3(dx, 0, z0))
	elif grot == 3: k("c:doorply", Vector3(dx, 0, z0))
	for q in 2 + grot: k("c:weeds", Vector3(r2.randf_range(-w * .5 + .8, w * .5 - 2.6), 0, z0 - .14 if q % 2 else -.10))
	if r2.randf() < .26: k("c:gutter_b", Vector3(r2.randf_range(-w * .2, w * .2), h - .42, z0 - .10))
	if r2.randf() < (.14 if grot < 3 else .5): k("c:budd", Vector3(r2.randf_range(-w * .4, w * .3), h - .12, z0 - .16), Color.WHITE, .5, Vector3.ONE * r2.randf_range(.7, 1.15))
	if z0 < 3.0 and r2.randf() < .42: k("c:tag%d" % [2, 4, 3, 4][r2.randi() % 4], Vector3(r2.randf_range(-w * .5 + 1.4, w * .5 - 3.4), .16, .0))
	if grot >= 3: k("c:tag%d" % (1 + r2.randi() % 3), Vector3(dx - 1.0, 1.0, z0 - .01))
	var e: float = o.get("end", 0.0)
	if e != 0.0 and r2.randf() < .8: k("c:throw%d" % (1 + r2.randi() % 3), Vector3(e * (w * .5 + .01), r2.randf_range(.35, .7), z0 + d * .5 - 1.2 * e), Color.WHITE, .5, Vector3.ONE, -e * PI * .5)

func _junk(t: MK, p: Vector3) -> void:
	if grot:
		var jn: String = ["b:sofa_old", "b:binbags", "b:fridge"][rng.randi() % 3]; if r2.randf() < .5: jn = ["b:mattress", "b:tyres", "b:pallets", "b:trolley_d"][r2.randi() % 4]
		k(jn, p, Color.WHITE, .5, Vector3.ONE * (.86 if jn == "b:sofa_old" else 1.0), r2.randf_range(-.4, .4)); col_box(kx * (p + Vector3(0, .45, 0)), Vector3(1.4, .9, .8), kx.basis.get_euler().y); shade(kx, p + Vector3(0, .02, 0), 1.9, 1.3, .85, true); return
	match rng.randi() % 3:
		0: t.box(p + Vector3(0, .22, 0), Vector3(1.5, .4, .7), Color("7a5a42")); t.box(p + Vector3(0, .6, .3), Vector3(1.5, .5, .2), Color("7a5a42"))
		1:
			for q in 3: t.ball(p + Vector3(q * .45 - .4, .25, 0), Vector3(.28, .27, .26), Color("15151f"), 7, 5)
		2: t.box(p + Vector3(0, .42, 0), Vector3(.6, .85, .6), Color("e9e4d2"))

func _tree(t: MK, p: Vector3, s := 1.0) -> void:
	var gp := t.xf * p; var bare := (Grounds.PITCH.has_point(Vector2(gp.x, gp.z)) or Grounds.OVAL.has_point(Vector2(gp.x, gp.z)) or Grounds.RUG.has_point(Vector2(gp.x, gp.z))); if not bare: trees.append(gp) # nothing grows on the football pitch
	var g := Color(["3f8a50", "57994a", "2f7550", "7aa845"][rng.randi() % 4])
	var nm: String = ["tree_a", "tree_a", "tree_b", "tree_d"][["3f8a50", "57994a", "2f7550", "7aa845"].find(g.to_html(false))]
	if nm == "tree_a" and r2.randf() < .22: nm = "tree_c"
	var pk := absi(hash(Vector2i(roundi(gp.x * 3.0), roundi(gp.z * 3.0)))) % 100 # a pine here, a poplar there, more pines the nearer the sea
	if pk < (30 if gp.x > 60.0 else 12): nm = "tree_e"
	elif pk > 88: nm = "tree_f"
	if bare: for i in 3: r2.randf()
	if bare: return
	kit.put(nm, Transform3D(Basis(Vector3.UP, r2.randf() * TAU) * Basis.from_scale(Vector3.ONE * s * r2.randf_range(.92, 1.08)), gp), Color.WHITE, r2.randf())
	shade(Transform3D.IDENTITY, gp + Vector3(0, .02, 0), 2.6 * s, 2.6 * s, .8, true)

# ------------------------------------------------------------- blocks
func _street(side: String, k: int, r: int) -> String:
	match side:
		"n": return EW_N[r]
		"s": return EW_N[r + 1]
		"w": return NS_N[k]
	return NS_N[k + 1]

## Buildings are square and the streets here are not: how far in from each end a row has to start so that no corner of it stands in the side street
static func lean(a: Vector3, d: Vector3, out: Vector3, tot: float, t0: float, t1: float, hw: float, deep: float) -> Vector2:
	var o := Vector2.ZERO
	for pass_ in 3:
		for e in 2:
			var p := a + d * (t0 + o.x + hw if e == 0 else t1 - o.y - hw); var f := Bend.frame(p, out); var ex := 0.0; var wd := hw * maxf(1.0, Bend.wide(p, out))
			for z: float in [0.0, deep * .5, deep]:
				var s := (Bend.un(f * (p + d * (wd if e else -wd) - out * z)) - a).dot(d); ex = maxf(ex, s - tot if e else -s)
			if ex > .3: o[e] += ex
	return Vector2(minf(o.x, 9.0), minf(o.y, 9.0))
func front(side: String, rc: Rect2, kind: String, street: String, o := {}) -> void:
	var W: float = {terr = 5.4, semi = 11.0, geo = 7.4, cott = 6.2, villa = 12.0, shop = 7.0}[kind]
	var gap: float = {terr = 0.0, semi = 4.0, geo = 0.0, cott = 0.0, villa = 9.5, shop = 0.0}[kind]
	var ins: float = o.get("inset", 0.0)
	var a: Vector3; var b: Vector3; var out: Vector3
	match side:
		"n": a = Vector3(rc.position.x, 0, rc.position.y); b = Vector3(rc.end.x, 0, rc.position.y); out = Vector3(0, 0, -1)
		"s": a = Vector3(rc.position.x, 0, rc.end.y); b = Vector3(rc.end.x, 0, rc.end.y); out = Vector3(0, 0, 1)
		"w": a = Vector3(rc.position.x, 0, rc.position.y); b = Vector3(rc.position.x, 0, rc.end.y); out = Vector3(-1, 0, 0)
		"e": a = Vector3(rc.end.x, 0, rc.position.y); b = Vector3(rc.end.x, 0, rc.end.y); out = Vector3(1, 0, 0)
	var d := (b - a).normalized(); var L := a.distance_to(b) - ins * 2.0
	var from: float = o.get("from", 0.0); var to: float = o.get("to", 1.0)
	var L0 := ins + L * from; L = L * (to - from)
	var le := lean(a, d, out, a.distance_to(b), L0, L0 + L, minf(W, L) * .5, {terr = 10.7, semi = 14.2, geo = 12.0, cott = 10.7, villa = 15.0, shop = 9.0}[kind]) if a.z < Bend.END else Vector2.ZERO
	if o.has("corner"): L0 += le.x; L -= le.x; le.x = 0.0
	if o.has("corner"): # a shop on the end of the terrace, where the two streets meet
		Street.mesh("shops", "pub"); var cw: float = Street.info[o.corner].w; shopfront(o.corner, a + d * (L0 + cw * .5), out, 1.0, street, {}); L0 += cw; L -= cw; o = o.duplicate(); o.erase("corner")
	var n := int((L + gap) / (W + gap)); if n < 1: return
	L0 += le.x; L -= le.x + le.y; if n > 1 and gap > 0.0: gap = minf(gap, (L - n * W) / (n - 1))
	var cut := {}; if not o.has("from") and ins == 0.0 and Closes.way_in(self, rc, side) >= 0.0: cut = Closes.split(W, gap, L0, L, Closes.way_in(self, rc, side), n); W = cut.W
	elif gap == 0.0: W = L / n
	var nm: Array = o.get("names", [])
	for i in n:
		var t := L0 + (W + gap) * (i + .5) - gap * .5 + (L - n * (W + gap) + gap) * .5
		if not cut.is_empty(): t = cut.at[i]
		var p := a + d * t
		var q := o.duplicate(); q.street = street; if i == 0 or i == n - 1: q.end = (-1.0 if i == 0 else 1.0) * signf(out_xf(p, out).basis.x.dot(d))
		if i < nm.size() and nm[i].size() > 0: q.merge(nm[i], true)
		elif kind == "shop" and o.has("filler"): q.name = o.filler[_fi % o.filler.size()]; _fi += 1
		plot(kind if not (q.has("pub")) else "pub", p, out, W - (.0 if gap > 0 else .02), q)

func _blocks() -> void:
	var filler := ["Pound Foolish", "Dead Nan's Charity Shop", "Curl Up & Dye", "Sofa So Good", "Abra Kebabra", "Phone Home Repairs", "Tan Your Hide", "Bed Rock Mattresses", "Lord of the Fries", "Vinyl Countdown", "Sole Trader Shoes", "Planet of the Grapes", "Wok This Way", "Tequila Mockingbird", "Thai Tanic", "Bread Pitt Bakery", "Jean Genie", "Fishcotheque", "Pane in the Glass", "Sew What?", "Codswallop Antiques", "Hair Force One", "The Codfather", "Napoleon Boiler Parts", "Pets Out of Ten", "Mr Bit Repairs", "Floral & Hardy", "Junk & Disorderly", "Spex in the City", "Card Sharks", "Melon Cauli", "British Hairways", "Knobs & Knockers", "Bare Necessities", "Second Hand Rows", "Indiana Bones", "The Merchant of Venison", "Frying Nemo", "Only Food & Sauces", "Surelock Homes"]
	for r in 5:
		for k in 5:
			var x0: float = XS[k] + HW; var x1: float = (XS[k + 1] if k < 4 else esp((ZS[r] + ZS[r + 1]) * .5)) - HW
			var z0: float = ZS[r] + HW; var z1: float = ZS[r + 1] - HW
			_pave(k, r, x0, x1, z0, z1)
			if k == 4: x1 = minf(esp(ZS[r]), esp(ZS[r + 1])) - HW
			var rc := Rect2(x0 + PW, z0 + PW, x1 - x0 - PW * 2, z1 - z0 - PW * 2)
			blocks.append(Walk.new(Rect2(x0 + 1.6, z0 + 1.6, x1 - x0 - 3.2, z1 - z0 - 3.2), .55))
			var S := func(s: String) -> String: return _street(s, k, r)
			var bk := Vector2i(k, r); var green := "5f9a4c"; lots[bk] = rc
			match bk:
				Vector2i(0, 0):
					_ware(rc, "Kippax Cold Storage", "6d7a8c"); green = ""
				Vector2i(1, 0):
					_gull_court(Vector3(rc.position.x + 1.0, 0, -284)); front("w", rc, "terr", S.call("w"), {dodgy = true, inset = 0.0, from = .85, to = .99})
					front("n", rc, "terr", S.call("n"), {dodgy = true, from = .16}); front("e", rc, "semi", S.call("e"), {dodgy = true, inset = 13.0}); front("s", rc, "terr", S.call("s"), {dodgy = true, from = .14}); green = "6f8a4a"
				Vector2i(2, 0): for s in "nsew": front(s, rc, "semi", S.call(s), {dodgy = s in "nw", inset = 0.0 if s in "ns" else 16.0})
				Vector2i(3, 0): for s in "nsew": front(s, rc, "semi", S.call(s), {inset = 0.0 if s in "ns" else 16.0})
				Vector2i(4, 0): front("w", rc, "villa", S.call("w"), {}); front("e", rc, "geo", S.call("e"), {})
				Vector2i(0, 1):
					plot("big", Vector3(rc.get_center().x + 4, 0, rc.position.y + 26), Vector3(0, 0, -1), 34, {d = 18, h = 5.5, style = 5, side = 6, col = "cfd6e4", name = "Kingfisher Motors", place = "dealer", scol = "2a3560", street = S.call("n")})
					front("s", rc, "terr", S.call("s"), {dodgy = true})
				Vector2i(1, 1): for s in "nsew": front(s, rc, "terr", S.call(s), {dodgy = true, inset = 0.0 if s in "ns" else 12.0}.merged({corner = "news"} if s == "s" else {}))
				Vector2i(2, 1):
					plot("big", Vector3(rc.get_center().x, 0, rc.end.y - 14), Vector3(0, 0, 1), 46, {d = 12, h = 6.0, style = 1, side = 8, col = "a4553e", roof = "gable", rh = 3.2, rs = 9, name = "Weymouth Station", place = "station", scol = "15151f", street = S.call("s"), sy = 4.6})
					green = "-"
				Vector2i(3, 1): for s in "nsew": front(s, rc, "semi" if s in "nw" else "terr", S.call(s), {inset = 0.0 if s in "ns" else 16.0}.merged({corner = "news"} if s == "s" else {}))
				Vector2i(0, 2): for s in "nsew": front(s, rc, "semi", S.call(s), {inset = 0.0 if s in "ns" else 16.0})
				Vector2i(1, 2):
					plot("big", Vector3(rc.end.x - 34, 0, rc.get_center().y - 6), Vector3(1, 0, 0), 46, {d = 30, h = 6.2, style = 6, side = 6, col = "f2efe6", name = "Bodge & Son DIY", place = "diy", scol = "3f5f7a", ink = "f4f1ea", sy = 4.9, sz = 1.7, street = S.call("e")})
					pass; green = "7f9a5a"
				Vector2i(2, 2):
					plot("big", Vector3(rc.end.x - 12, 0, rc.get_center().y), Vector3(1, 0, 0), 60, {d = 18, h = 9.0, style = 5, side = 5, col = "c9b08a", name = "Weymouth College", place = "college", scol = "19808a", street = S.call("e")})
					front("w", rc, "terr", S.call("w"), {})
				Vector2i(0, 3):
					plot("big", Vector3(rc.end.x - 27, 0, rc.get_center().y), Vector3(1, 0, 0), 56, {d = 22, h = 15.0, style = 5, side = 5, col = "dfe7ea", name = "Weymouth General", place = "hospital", scol = "3f63c9", sy = 5.3, street = S.call("e")})
				Vector2i(1, 3): _park(rc)
				Vector2i(2, 3):
					plot("big", Vector3(rc.position.x + 4, 0, rc.get_center().y - 14), Vector3(-1, 0, 0), 30, {d = 14, h = 9.0, style = 5, side = 8, col = "a9b4c6", name = "Police", place = "police", scol = "2a3560", street = S.call("w")})
					row(Vector3(rc.end.x, 0, rc.position.y), Vector3(rc.end.x, 0, rc.end.y), Vector3.RIGHT, S.call("e"), ["books", "library", "charity", "gym", "toys", "optician", "furniture", "travel", "music", "bakery", "shoes", "antiques", "hair", "chemist"])
					row(Vector3(rc.position.x, 0, rc.end.y), Vector3(-17, 0, rc.end.y), Vector3.BACK, S.call("s"), [], FILL)
				Vector2i(3, 3):
					row(Vector3(rc.position.x, 0, rc.position.y), Vector3(rc.position.x, 0, rc.end.y), Vector3.LEFT, S.call("w"), ["cycles", "tattoo", "surf", "nails", "flowers", "pizza", "chemist", "icecream", "vape", "bakery", "music", "travel", "sweets", "antiques", "charity", "butcher"])
					row(Vector3(16.4, 0, rc.end.y), Vector3(rc.end.x, 0, rc.end.y), Vector3.BACK, S.call("s"), [], FILL); front("e", rc, "terr", S.call("e"), {inset = 12.0})
				Vector2i(3, 2):
					shopfront("super", Vector3(rc.position.x, 0, rc.position.y + 7.2), Vector3.LEFT, 1.0, S.call("w"), {nth = 1, name = "Night Owl"}); Hours.fascia(self, out_xf(Vector3(rc.position.x, 0, rc.position.y + 7.2), Vector3.LEFT), 1.0)
					row(Vector3(rc.position.x, 0, rc.position.y + 14.4), Vector3(rc.position.x, 0, rc.end.y), Vector3.LEFT, S.call("w"), [], FILL); front("e", rc, "terr", S.call("e"), {}); 
				Vector2i(0, 4): for s in "nse": front(s, rc, "semi", S.call(s), {inset = 0.0 if s in "ns" else 16.0}.merged({corner = "news"} if s == "n" else {}))
				Vector2i(1, 4): for s in "nsew": front(s, rc, "terr", S.call(s), {inset = 0.0 if s in "ns" else 12.0}.merged({corner = "news"} if s == "s" else {}))
				Vector2i(2, 4):
					row(Vector3(rc.end.x, 0, rc.position.y), Vector3(rc.end.x, 0, 80), Vector3.RIGHT, S.call("e"), ["jobs", "estate"])
					shopfront("super", Vector3(rc.end.x, 0, 87.2), Vector3.RIGHT, 1.0, S.call("e"), {place = "costless", name = "Fresh & Save"})
					row(Vector3(rc.end.x, 0, 94.4), Vector3(rc.end.x, 0, rc.end.y), Vector3.RIGHT, S.call("e"), ["grocer", "gallery", "curry", "clothes", "barber", "bank", "tech", "law"])
					front("w", rc, "terr", S.call("w"), {}); front("s", rc, "cott", S.call("s"), {from = .16, to = .82})
				Vector2i(3, 4):
					row(Vector3(rc.position.x, 0, rc.position.y), Vector3(rc.position.x, 0, 90.2), Vector3.LEFT, S.call("w"), ["hardware", "kebab", "launderette", "phones"])
					row(Vector3(rc.position.x, 0, 94.4), Vector3(rc.position.x, 0, rc.end.y), Vector3.LEFT, S.call("w"), ["pub", "chippy", "news", "kipper", "chandler", "cafe", "pawn", "offie"])
					row(Vector3(16.4, 0, rc.end.y), Vector3(36, 0, rc.end.y), Vector3.BACK, S.call("s"), ["club", "kipper", "camping"]); front("s", rc, "cott", S.call("s"), {from = .40}); front("n", rc, "terr", S.call("n"), {from = .13}); front("e", rc, "terr", S.call("e"), {inset = 12.0})
					gquad(rc.position.x + 9.2, rc.position.y + 9, rc.end.x, 90.2, .012, 0, green); gquad(rc.position.x + 9.2, 94.4, rc.end.x, rc.end.y - 9, .012, 0, green); green = "-"
				_: front("w", rc, "terr", S.call("w"), {}); 
			if k == 4 and r > 0:
				var zz: float = ZS[r] + 9.0; var span: float = ZS[r + 1] - 9.0 - zz; var many := ceili(span / 7.42); var wd := span / many # as many as ever, but the last one stops at the corner
				for hn in many:
					var sl: float = 0.0007 * (zz + 60.0)
					if {2: -86.0, 3: -1.6, 4: 91.6}.has(r) and hn == roundi(({2: -86.0, 3: -1.6, 4: 91.6}[r] - ZS[r] - 9.0) / wd): Street.mesh("shops", "arcade"); shopfront("arcade", Vector3(esp(zz + wd * .5) - HW - PW, 0, zz + wd * .5), Vector3(1, 0, -sl).normalized(), (wd - .02) / float(Street.info.arcade.w), NS_N[5])
					else: plot("geo", Vector3(esp(zz + wd * .5) - HW - PW, 0, zz + wd * .5), Vector3(1, 0, -sl).normalized(), wd - .02, {street = NS_N[5]})
					zz += wd
			if bk == Vector2i(3, 4): # Swan Yard's cobbles run in from the high street, a step down
				for q in [[rc.position.x, rc.position.y, rc.end.x, ALLEY[0]], [rc.position.x, ALLEY[1], rc.end.x, rc.end.y], [ALLEY[2], ALLEY[0], rc.end.x, ALLEY[1]]]: gquad(q[0], q[1], q[2], q[3], .012, 4, "8c8984")
			elif Closes.HOME.has(bk): gquad(rc.position.x, rc.position.y, rc.end.x, rc.end.y, .012, 0, "5f9a4c")
			elif Backs.MIDDLE.has(bk) and bk != Vector2i(4, 0): gquad(rc.position.x, rc.position.y, rc.end.x, rc.end.y, .012, 4, "8c8984")
			elif green == "-": pass
			elif green != "": gquad(rc.position.x, rc.position.y, rc.end.x, rc.end.y, .012, 0, green)
			else: gquad(rc.position.x, rc.position.y, rc.end.x, rc.end.y, .012, 5, "6a6e7c", 1.0, [Vector2(0, 20), Vector2(80, 20), Vector2(80, -20), Vector2(0, -20)])
			if bk != Vector2i(1, 3) and green != "":
				for q in 5: _yard(rc) if not Backs.MIDDLE.has(bk) else rng.randi()
			_street_bits(rc)
			if k < 2 and r < 2: _tatty(rc)

## The rough end of town underfoot: potholes, patches, puddles, and what gets left on corners.
func _tatty(rc: Rect2) -> void:
	for sd: Array in [[Vector3(rc.position.x, 0, rc.position.y), Vector3(rc.end.x, 0, rc.position.y), Vector3(0, 0, -1)], [Vector3(rc.position.x, 0, rc.end.y), Vector3(rc.end.x, 0, rc.end.y), Vector3(0, 0, 1)], [Vector3(rc.position.x, 0, rc.position.y), Vector3(rc.position.x, 0, rc.end.y), Vector3(-1, 0, 0)], [Vector3(rc.end.x, 0, rc.position.y), Vector3(rc.end.x, 0, rc.end.y), Vector3(1, 0, 0)]]:
		var a: Vector3 = sd[0]; var d: Vector3 = (sd[1] - a).normalized(); var L := a.distance_to(sd[1]); var out: Vector3 = sd[2]
		for q in 7: kit.put(["c:pothole", "c:tarpatch", "c:cracks", "c:puddle", "c:cracks", "c:pothole", "c:tarpatch"][q], Transform3D(Basis(Vector3.UP, (r2.randf() * TAU) if q != 1 and q != 6 else atan2(d.z, d.x)), a + d * r2.randf_range(4, L - 4) + out * (PW + r2.randf_range(.9, HW - .5)) + Vector3(0, -.05, 0)))
		for q in 5: kit.put("c:cracks" if q < 3 else "c:puddle", Transform3D(Basis(Vector3.UP, r2.randf() * TAU) * Basis.from_scale(Vector3.ONE * r2.randf_range(.5, .9)), a + d * r2.randf_range(3, L - 3) + out * r2.randf_range(.5, PW - .8) + Vector3(0, .006, 0)))
		for q in 2:
			var p := a + d * r2.randf_range(9, L - 9) + out * .75; var xf := out_xf(p, out); if places.has("flat") and p.distance_to(places.flat.pos) < 26.0 or doorway(p, 1.5): continue
			kit.put("c:flytip" if q == 0 else "c:rubble", xf); if q == 0: col_box(p + Vector3(0, .5, 0), Vector3(2.9, 1.0, 1.0), xf.basis.get_euler().y); shade(xf, Vector3(0, .02, 0), 3.4, 1.7, .85, true)

func _yard(rc: Rect2) -> void:
	var p := Vector3(rng.randf_range(rc.position.x + 22, rc.end.x - 22), 0, rng.randf_range(rc.position.y + 22, rc.end.y - 22))
	for b in buildings.slice(-60): if Vector2(b.pos.x - p.x, b.pos.z - p.z).length() < maxf(b.w, b.d) * .6 + 2.0: return
	_tree(c(p).t, p, rng.randf_range(.9, 1.4)); col_box(p + Vector3(0, 1, 0), Vector3(.4, 2, .4))

func _street_bits(rc: Rect2) -> void:
	rng.randi()
	# walk each kerb and drop furniture between the lamps, always facing the road or the shops
	var x0 := rc.position.x - PW; var x1 := rc.end.x + PW; var z0 := rc.position.y - PW; var z1 := rc.end.y + PW
	var side := 0
	for e: Array in [[Vector3(x0, 0, z0), Vector3(x1, 0, z0), Vector3(0, 0, -1)], [Vector3(x0, 0, z1), Vector3(x1, 0, z1), Vector3(0, 0, 1)], [Vector3(x0, 0, z0), Vector3(x0, 0, z1), Vector3(-1, 0, 0)], [Vector3(x1, 0, z0), Vector3(x1, 0, z1), Vector3(1, 0, 0)]]:
		var a: Vector3 = e[0]; var d: Vector3 = (e[1] - a).normalized(); var out: Vector3 = e[2]; var L: float = a.distance_to(e[1]); side += 1
		if L < 40.0 or (side == 4 and x1 > 150.0) or (z0 > -40.0 and z0 < 150.0 and ((side == 4 and absf(x1 + HW) < .1) or (side == 3 and absf(x0 - HW) < .1))): continue
		for s: float in [0.0, 1.0]: # corners: bollards and a sign
			for q in 3: _prop("bollard", a + d * (L * s + (1.6 + q * 1.35) * (1.0 - 2.0 * s)) - out * .42, out, .12)
		_prop(["sign_20", "sign_no", "sign_way", "signal"][r2.randi() % 4], a + d * 6.4 - out * .5, d if r2.randf() < .5 else out, .1)
		var t := 10.5 + r2.randf() * 3.0; var bus := false
		while t < L - 10.0:
			var p := a + d * t - out * .62; var r := r2.randf(); var step := 5.5
			var near := false
			for l in lamps: if Vector2(l.x - p.x, l.z - p.z).length_squared() < 4.4: near = true; break
			if near: t += 2.2; continue
			if not bus and rc.size.x > 50 and t < L - 24.0 and _stop_ok(p + d * .6, out): bus = true; _shelter(p + d * 2.2, out); step = 11.0
			elif r < .20: _prop("bin_", p, out, .25)
			elif r < .32: _prop("bench", p - out * .05, -out, .8); 
			elif r < .38 and _rare("post", p, 90.0): _prop("postbox", p, -out, .3)
			elif r < .43 and r >= .38 and _rare("phone", p, 120.0): _prop("phonebox", p - out * .12, -out, .45)
			elif r < .32 + .06: _prop("bin_", p, out, .25)
			elif r < .50: _prop("cabinet", p, -out, .5)
			elif r < .58: _prop("bikes", p, d, 1.0, Vector3(1, 1, .8)); racks.append([p, "row"]); step = 7.0
			elif r < .66: _prop("meter", p, -out, .15)
			elif r < .74: _prop("planter", p, -out, .7)
			elif r < .80:
				for q in 3: _prop("cone", p + d * (q * 1.2) + out * .1, out, 0.0)
			elif r < .92: _streettree(p - out * .08)
			t += step + r2.randf() * 4.0

## A bus stop where there isn't one within a short walk, somewhere the bus can pull in: clear of the corners, on a road with traffic.
func _stop_ok(p: Vector3, out: Vector3) -> bool:
	for g in Closes.greens: if g.grow(38.0 if g.size.x > g.size.y else 38.0).has_point(Vector2(p.x, p.z)) and (absf(p.z - g.get_center().y) < 8.0 if g.size.x > g.size.y else absf(p.x - g.get_center().x) < 8.0): return false # no buses down there
	for q in stops: if (q[0] as Vector3).distance_to(p) < 92.0: return false
	return true
func _shelter(p: Vector3, out: Vector3) -> void:
	var xf := out_xf(p - out * BACK, out); kit.put("v:shelter" if stops.size() % 2 == 0 else "v:shelter2", xf); shade(xf, Vector3(0, .016, 0), 4.3, 1.5, .8, true); stops.append([p, out]); var yaw := xf.basis.get_euler().y
	col_box(xf * Vector3(0, 1.2, .46), Vector3(3.9, 2.4, .10), yaw); col_box(xf * Vector3(-1.92, 1.1, -.02), Vector3(.18, 2.2, .92), yaw); col_box(xf * Vector3(.95, .3, .30), Vector3(1.6, .6, .16), yaw)
const SWAP := {bin_ = "s:bin2", postbox = "s:pillarbox", bollard = "s:bollard", bench = "s:bench", planter = "s:tub"}
func bit(nm: String, p: Vector3, face: Vector3, rad := 0.0, h := 1.1, sc := 1.0) -> void: ## a modelled street piece, with an optional solid column
	if doorway(p, rad) or nm == "bin2" and not bin_ok(p): return
	kit.put("s:" + nm, out_xf(p, face) * Transform3D(Basis.from_scale(Vector3.ONE * sc), Vector3.ZERO)); shade(out_xf(p, face), Vector3(0, .016, 0), maxf(rad * 2.0, .3) + .3, maxf(rad * 2.0, .3) + .3, .85, true)
	if rad > 0.0: col_box(p + Vector3(0, h * .5, 0), Vector3(rad * 2.0, h, rad * 2.0), atan2(-face.x, -face.z))

var _dg := {}; var _dn := 0
func doorway(p: Vector3, r := .3) -> bool: ## is this where somebody has to walk to get in a front door?
	while _dn < buildings.size(): # doors are added as the houses go up
		var b: Dictionary = buildings[_dn]; _dn += 1
		if b.has("door"): (_dg.get_or_add(Vector2i(floori(b.door.x / 6.0), floori(b.door.z / 6.0)), []) as Array).append([b.door, b.out])
	var c := Vector2i(floori(p.x / 6.0), floori(p.z / 6.0))
	for i in range(-1, 2):
		for j in range(-1, 2):
			for d: Array in _dg.get(c + Vector2i(i, j), []):
				var v: Vector3 = p - d[0]; var o: Vector3 = d[1]; if absf(v.x * o.z - v.z * o.x) < .62 + r and v.dot(o) > -1.1 and v.dot(o) < 1.3 + r: return true
	return false
var _bins := {}
func bin_ok(p: Vector3) -> bool: ## litter bins: one here and there along a street, never a row of them
	var c := Vector2i(floori(p.x / 32.0), floori(p.z / 32.0))
	for i in range(-1, 2):
		for j in range(-1, 2):
			for q: Vector2 in _bins.get(c + Vector2i(i, j), []): if q.distance_to(Vector2(p.x, p.z)) < 32.0: return false
	(_bins.get_or_add(c, []) as Array).append(Vector2(p.x, p.z)); return true
var rares := {}
func _rare(k: String, p: Vector3, gap: float) -> bool: ## only one of these to a neighbourhood, and never across the viaduct arches
	var ar: Rect2 = lots.get(Vector2i(2, 1), Rect2()); if absf(p.x - ar.position.x) < 6.0 and p.z > -192.0 and p.z < -164.0: return false
	for q: Vector3 in rares.get(k, []): if q.distance_to(p) < gap: return false
	rares[k] = rares.get(k, []) + [p]; return true
func _prop(nm: String, p: Vector3, face: Vector3, rad: float, sc := Vector3.ONE) -> void:
	if p.x < -188.0 and p.x > -200.0 and absf(p.z + 90.0) < 15.5: return # the way in to the petrol station
	if nm == "bollard" and _on_road(p.x, p.z) or doorway(p, clampf(rad, .25, .9)): return
	if nm == "bin_" and not bin_ok(p): return
	nm = SWAP.get(nm, nm)
	var xf := out_xf(p, face); kit.put(nm, xf * Transform3D(Basis.from_scale(sc), Vector3.ZERO), Color.WHITE, r2.randf() if nm != "phonebox" else .02)
	var w := maxf(rad * 2.2, .5); shade(xf, Vector3(0, .016, 0), w + .35, minf(w + .35, 1.3), .85, true)
	if rad > 0.0: var h := 2.4 if rad > 1.5 else 1.1; col_box(p + Vector3(0, h * .5, 0), Vector3(rad * 1.9, h, minf(rad * 1.9, .6) if nm != "shelter" else 1.0), xf.basis.get_euler().y)

static func rough(p: Vector3) -> bool: return p.x > -340.0 and p.x < -100.0 and p.z > -380.0 and p.z < -140.0
func _streettree(p: Vector3) -> void:
	if doorway(p, .5): return
	kit.put((["tree_b", "tree_c", "tree_a"] if not rough(p) else ["tree_b", "tree_a", "tree_b"])[r2.randi() % 3], Transform3D(Basis(Vector3.UP, r2.randf() * TAU) * Basis.from_scale(Vector3.ONE * r2.randf_range(.78, .95)), p), Color.WHITE, r2.randf())
	var m: MK = c(p).g; m.kind = 8; m.noline = 1; var q := p + Vector3(0, .014, 0); m.quad(q + Vector3(-.5, 0, .5), q + Vector3(.5, 0, .5), q + Vector3(.5, 0, -.5), q + Vector3(-.5, 0, -.5), Color("4a3a30"))
	shade(Transform3D.IDENTITY, q + Vector3(0, .008, 0), 1.6, 1.6, .7, true); col_box(p + Vector3(0, 1, 0), Vector3(.35, 2, .35)); trees.append(p)

static func quad_to(m: MK, a: Vector3, b: Vector3, cc: Vector3, d: Vector3, col: Color, uv: Array, n: Vector3) -> void: # faces n whatever order the corners come in
	if (b - a).cross(cc - a).dot(n) >= 0.0: m.quad(a, b, cc, d, col, uv, n)
	else: m.quad(d, cc, b, a, col, [uv[3], uv[2], uv[1], uv[0]] if uv.size() == 4 else [], n)

## The outline of a block: straight kerbs with rounded corners.
static func fillet(pts: PackedVector2Array, radius: float, own := {}) -> PackedVector2Array:
	var o := PackedVector2Array(); var n := pts.size()
	for i in n:
		var rad: float = own.get(i, radius)
		var p := pts[i]; var a := (pts[(i + n - 1) % n] - p).normalized(); var b := (pts[(i + 1) % n] - p).normalized(); var th := acos(clampf(a.dot(b), -1.0, 1.0))
		if th > 2.7 or rad <= 0.0: o.append(p); continue
		var t := rad / tan(th * .5); var ce := p + (a + b).normalized() * (rad / sin(th * .5)); var s := p + a * t - ce; var e := p + b * t - ce; var da := s.angle_to(e)
		for q in 7: o.append(ce + s.rotated(da * q / 6.0))
	return o

## A raised pavement with stone kerbs all round. The outline runs so that its inside is on the right-hand side seen from above.
func pave(pts: PackedVector2Array, col: String, style := 20, kw := .24, bare := 1e9, hole := Rect2()) -> void: # no kerb along x = bare
	var mid := Vector2.ZERO; var n := pts.size()
	for p in pts: mid += p / n
	var nor := PackedVector2Array()
	for i in n: var d0 := (pts[i] - pts[(i + n - 1) % n]).normalized(); var d1 := (pts[(i + 1) % n] - pts[i]).normalized(); var h := (d0.orthogonal() + d1.orthogonal()).normalized(); nor.append(h / maxf(.5, h.dot(d1.orthogonal())))
	var sg := 1.0 if (mid - pts[0]).dot(nor[0]) > 0.0 else -1.0; var ins := PackedVector2Array()
	for i in n: ins.append(pts[i] + nor[i] * sg * kw if absf(pts[i].x - bare) > .01 else Vector2(pts[i].x, pts[i].y + signf(mid.y - pts[i].y) * kw))
	var rim := ins.duplicate()
	if hole.has_area(): # a pit in the middle, joined to the edge by a hairline
		var hp := PackedVector2Array([hole.position, Vector2(hole.position.x, hole.end.y), hole.end, Vector2(hole.end.x, hole.position.y)]); if Geometry2D.is_polygon_clockwise(hp) == Geometry2D.is_polygon_clockwise(ins): hp.reverse()
		var bi := 0; var bj := 0; var bd := 1e9; for i in ins.size(): for j in 4: if ins[i].distance_to(hp[j]) < bd: bd = ins[i].distance_to(hp[j]); bi = i; bj = j
		var o := ins.slice(0, bi + 1); for j in 5: o.append(hp[(bj + j) % 4]); 
		o.append_array(ins.slice(bi)); ins = o
	var m: MK = c(Vector3(mid.x, 0, mid.y)).g; m.kind = style; m.noline = 1; var ix := Geometry2D.triangulate_polygon(ins); var cc := Color(col)
	for i in range(0, ix.size(), 3):
		var u := ins[ix[i]]; var v := ins[ix[i + 1]]; var w := ins[ix[i + 2]]
		m.tri_out(Vector3(u.x, 0, u.y), Vector3(v.x, 0, v.y), Vector3(w.x, 0, w.y), Vector3.UP, cc)
	m.kind = 14; var run := 0.0; var kc := Color(KERB)
	for i in n:
		var j := (i + 1) % n
		if absf(pts[i].x - bare) < .01 and absf(pts[j].x - bare) < .01: continue
		var L := pts[i].distance_to(pts[j]); var A := Vector3(pts[i].x, .012, pts[i].y); var B := Vector3(pts[j].x, .012, pts[j].y); var AI := Vector3(rim[i].x, .012, rim[i].y); var BI := Vector3(rim[j].x, .012, rim[j].y); var out := Vector3(-nor[i].x * sg, 0, -nor[i].y * sg); var dn := Vector3(0, -.145, 0)
		var uv := [Vector2(0, run), Vector2(0, run + L), Vector2(1, run + L), Vector2(1, run)]; run += L
		quad_to(m, A, B, BI, AI, kc, uv, Vector3.UP); quad_to(m, A + dn, B + dn, B, A, kc.darkened(.16), [Vector2(.5, uv[0].y), Vector2(.5, uv[1].y), Vector2(.1, uv[1].y), Vector2(.1, uv[0].y)], out)

## Painted lines that follow a kerb (dist = metres out from it).
func paint(pts: PackedVector2Array, dist: float, w: float, col: Color, y := -.114) -> void:
	for i in pts.size() - 1:
		var d := (pts[i + 1] - pts[i]).normalized(); var d0 := (pts[i] - pts[i - 1]).normalized() if i > 0 else d; var d2 := (pts[i + 2] - pts[i + 1]).normalized() if i < pts.size() - 2 else d
		var na := -(d0 + d).normalized().orthogonal(); var nb := -(d + d2).normalized().orthogonal(); var f := func(p: Vector2, nn: Vector2, q: float) -> Vector3: var r := p + nn * q; return Vector3(r.x, y, r.y)
		var m: MK = c(Vector3(pts[i].x, 0, pts[i].y)).g; m.kind = 23; m.noline = 1
		quad_to(m, f.call(pts[i], na, dist), f.call(pts[i + 1], nb, dist), f.call(pts[i + 1], nb, dist + w), f.call(pts[i], na, dist + w), col, [], Vector3.UP)

func _pave(k: int, _r: int, x0: float, x1: float, z0: float, z1: float) -> void:
	var o := PackedVector2Array([Vector2(x0, z1), Vector2(x0, z0)])
	if _r == 4 and k == 3: # Swan Yard cuts in beside the pub
		o = PackedVector2Array([Vector2(x0, z1), Vector2(x0, ALLEY[1]), Vector2(ALLEY[2], ALLEY[1]), Vector2(ALLEY[2], ALLEY[0]), Vector2(x0, ALLEY[0]), Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1)])
		pave(fillet(o, 2.0, {1: 1.6, 4: 1.6, 2: 0.0, 3: 0.0}), SLAB); gquad(x0, ALLEY[0], ALLEY[2], ALLEY[1], -.12, 21, SETT)
		for q in [[x0, ALLEY[0] - 1.7], [x0, ALLEY[1]], [x0, z0], [x0, z1 - 2.1]]: gquad(q[0], q[1], q[0] + 2.1, q[1] + 2.1 - (.4 if q[1] < ALLEY[1] and q[1] > z0 else 0.0), -.122, 21, SETT)
		for z: float in [z0, z1 - 2.1]: gquad(x1 - 2.1, z, x1, z + 2.1, -.122, 4, TAR)
		return
	if k < 4: o.append_array([Vector2(x1, z0), Vector2(x1, z1)])
	else: for i in 13: var z := lerpf(z0, z1, i / 12.0); o.append(Vector2(esp(z) - HW, z))
	pave(fillet(o, 2.0), SLAB, 20, .24, 1e9, Rect2(PIT[0], PIT[4], PIT[1] - PIT[0], PIT[3] - PIT[4]) if k == 2 and _r == 1 else Rect2()); var mary := _r in [3, 4]
	for q in [[x0, z0, k == 3 and mary], [x0, z1 - 2.1, k == 3 and mary], [x1 - 2.1, z0, k == 2 and mary], [x1 - 2.1, z1 - 2.1, k == 2 and mary]]: # road showing in the crook of each rounded corner
		if k < 4 or q[0] == x0: gquad(q[0], q[1], q[0] + 2.1, q[1] + 2.1, -.122, 21 if q[2] else 4, SETT if q[2] else TAR)

func _ware(rc: Rect2, nm: String, col: String) -> void:
	for q in 2:
		plot("big", Vector3(rc.position.x + 22 + q * 42, 0, rc.position.y + 14), Vector3(0, 0, -1), 34, {d = 30, h = 8.0, style = 6, side = 6, col = [col, "8c6a5a"][q], roof = "gable", rh = 2.4, rs = 9, rc = "7d8494", name = [nm, "Tidewell Haulage"][q], place = ["storage", "haulage"][q], scol = "15151f", ink = "ffd23f", street = "Gallows Lane", sy = 5.4})
	var t: MK = c(Vector3(rc.position.x + 20, 0, rc.end.y - 14)).t; t.kind = 0
	for q in 7:
		var p := Vector3(rc.position.x + 8 + q * 11, 1.3, rc.end.y - 12); var cc := Color(["b3202f", "2a3560", "d9772f", "2d6f5a", "19808a"][q % 5])
		t.box(p, Vector3(2.5, 2.6, 6.2), cc); col_box(p, Vector3(2.5, 2.6, 6.2))
		if q % 3 == 1: t.box(p + Vector3(.2, 2.6, 0), Vector3(2.5, 2.6, 6.2), cc.lightened(.15))

func _park(rc: Rect2) -> void:
	var ctr := rc.get_center(); var p := Vector3(ctr.x, 0, ctr.y); var m: MK = c(p).g; var t: MK = c(p).t
	m.kind = 9; m.noline = 1
	m.quad(Vector3(rc.position.x, .026, ctr.y + 2), Vector3(rc.end.x, .026, ctr.y + 2), Vector3(rc.end.x, .026, ctr.y - 2), Vector3(rc.position.x, .026, ctr.y - 2), Color("d8c7a4"))
	m.quad(Vector3(ctr.x - 2, .032, rc.end.y), Vector3(ctr.x + 2, .032, rc.end.y), Vector3(ctr.x + 2, .032, rc.position.y), Vector3(ctr.x - 2, .032, rc.position.y), Color("d8c7a4"))
	var lake := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 1; cy.bottom_radius = 1; cy.height = .02; lake.mesh = cy; lake.scale = Vector3(17, 1, 13); lake.position = p + Vector3(-22, .045, 22); lake.material_override = Mats.named("sea"); add_child(lake)
	park_rc = rc # the planting, playground, tea hut and people are laid out in Backs
	for q in 40: # a round walk by the bandstand and another right round the water
		var a := TAU * q / 40; var b := TAU * (q + 1) / 40; var k := func(o: Vector3, rx: float, rz: float, an: float) -> Vector3: return p + o + Vector3(cos(an) * rx, 0, sin(an) * rz)
		m.quad(k.call(Vector3(0, .040, 0), 8.6, 8.6, a), k.call(Vector3(0, .040, 0), 5.0, 5.0, a), k.call(Vector3(0, .040, 0), 5.0, 5.0, b), k.call(Vector3(0, .040, 0), 8.6, 8.6, b), Color("d8c7a4"))
		m.quad(k.call(Vector3(-22, .019, 22), 21.0, 17.0, a), k.call(Vector3(-22, .019, 22), 18.9, 14.9, a), k.call(Vector3(-22, .019, 22), 18.9, 14.9, b), k.call(Vector3(-22, .019, 22), 21.0, 17.0, b), Color("d8c7a4"))
	for q in 14: # the bank
		var a := TAU * q / 14; col_box(p + Vector3(-22 + cos(a) * 15.6, .5, 22 + sin(a) * 11.8), Vector3(6.6 if absf(sin(a)) > .5 else 2.4, 1.4, 2.0 if absf(sin(a)) > .5 else 5.4))
	places["park"] = {name = "Greenhill Park", pos = p + Vector3(0, 0, 9), out = Vector3(0, 0, 1), kind = "park", b = -1}
	for q in 60: var g2 := p + Vector3(r2.randf_range(-40, 40), 0, r2.randf_range(-40, 40)); kit.put("tuft" if q % 5 or g2.x < p.x else "shrub", Transform3D(Basis(Vector3.UP, r2.randf() * TAU), g2), Color.WHITE, r2.randf()) if absf(g2.x - p.x) > 3 and absf(g2.z - p.z) > 3 and Vector2(g2.x - p.x, g2.z - p.z).length() > 9.5 and Vector2((g2.x - p.x + 22) / 22, (g2.z - p.z - 22) / 18).length() > 1.0 else null
	for q in 4: _prop("bin_", p + Vector3([-3, 3, -3, 3][q], 0, [-12, -12, 12, 12][q]), Vector3(0, 0, 1), .25)
var park_rc := Rect2(); var pumps := []; var chargers := []

func _gull_court(pos: Vector3) -> void:
	# deck-access council block; the player's flat is 2B on the first deck
	var out := Vector3(-1, 0, 0); var xf := out_xf(pos, out); var rot := xf.basis.get_euler().y
	MK.rise = Hill.at(pos.x, pos.z); MK.seat(pos, out); var w := 34.0; var d := 9.0; var z := 2.0 # modelled whole in tools/art/street/court.py; its wall face is z = 2 here
	for i in 3:
		var mi := MeshInstance3D.new(); mi.mesh = Street.mesh("court", "court", mini(i, 1)); mi.material_override = Mats.named("street"); mi.transform = Hill.lift(xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, z))); add_child(mi)
		if i == 1: mi.visibility_range_begin = 60.0
		else: mi.visibility_range_end = 60.0; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if i == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	shade(xf, Vector3(0, .02, z - 1.6), w + .3, .9, .7)
	sign3("GULL COURT", xf, Vector3(-w * .5 - 2, 9.3, z + .45), .62, Color("d9d4c4"), 3.4)
	var kp := kx; kx = xf
	for q in 15: # flat numbers on the doors
		var fl := q / 5; var i := q % 5; if fl > 0: continue
		var l := sign3("%d%s" % [fl + 1, "ABCDE"[i]], xf, Vector3(w * .5 - 3.0 - i * 6.8, fl * 3.0 + 1.72, z + .025), .15 if q != 6 else .19, Color("e8dcae"), 0.0, false); l.visibility_range_end = 26.0
	sign3("FLATS 1A - 3E", xf, Vector3(-w * .5 - 1.75, 2.72, z - .72), .17, Color("ece6d2"), 1.5, false).visibility_range_end = 26.0
	sign3("NO BALL GAMES", xf, Vector3(-w * .5 + 1.2, 1.75, z - 1.90), .11, Color("e6e2d4"), .9, false).visibility_range_end = 22.0
	kx = kp
	col_box(xf * Vector3(0, 4.5, z + d * .5), Vector3(w, 9, d), rot); col_box(xf * Vector3(-w * .5 - 2, 5.4, z + 3), Vector3(4, 10.8, 5), rot)
	for y: float in [2.9, 5.9]: col_box(xf * Vector3(0, y, z - .95), Vector3(w, .2, 1.94), rot)
	col_box(xf * Vector3(0, 3.6, z - 1.86), Vector3(w, 1.3, .1), rot); col_box(xf * Vector3(-w * .5, 3.6, z - .95), Vector3(.1, 1.3, 1.9), rot)
	for q in 6: col_box(xf * Vector3([-16.85, -10.2, -3.4, 3.4, 10.2, 16.85][q], 1.4, z - 1.74), Vector3(.26, 2.8, .26), rot)
	col_box(xf * Vector3(w * .5, 3.6, z - .95), Vector3(.1, 1.3, 1.9), rot); col_box(xf * Vector3(w * .5 + 4.0, .85, z + 1.0), Vector3(4.6, 1.7, 2.2), rot) # the bin store
	var b := {id = buildings.size(), kind = "flat", addr = "Flat 2B, Gull Court", price = 9500, pos = xf * Vector3(0, 0, z + 4), door = xf * Vector3(-w * .5 - 2.75, 0, z - .25), out = out, w = w, d = d, h = 9.0, tier = 0, name = "Flat 2B", place = "flat", dodgy = true, rid = MK.rid}
	_deck(xf, z); b.rise = MK.rise; MK.rise = NAN
	buildings.append(b); places["flat"] = {name = "Flat 2B, Gull Court", pos = b.door, out = out, kind = "home", b = b.id}

## The paving in front of Gull Court is level and the street is not, so at the low end it is a raised walk: a wall under it, a rail along it, and steps up to the street door.
static var deck := {}
const DECK := [-21.5, 23.0, -20.95, -18.55, 3.0, 1.5] # from, to, steps from, steps to, how deep, how deep behind the steps
func _deck(xf: Transform3D, z: float) -> void:
	var rot := xf.basis.get_euler().y; var st: Transform3D = MK.stands[MK.rid]; var y0: float = MK.rise; var t: MK = c(xf.origin).t; t.xf = xf; t.kind = 0; var F := z - float(DECK[4]) # the outer edge
	var low := func(x: float, k: float) -> float: var q := xf * Vector3(x, 0, k); return Hill.at(q.x, q.z) + _flat(q.x, q.z) - y0 # the ground below the paving, there
	deck = {inv = (st * xf).affine_inverse(), y = y0 + .025, z = z, o = (st * xf).origin, foot = minf(0.0, float(low.call((DECK[2] + DECK[3]) * .5, F - .3)))}
	var foot: float = deck.foot; var brick := Color("8f7c70"); var stone := Color("b4ada0"); var rail := Color("3f6f7f")
	var wall_ := func(a: Vector3, b: Vector3) -> void: # brick down to well below the ground, with a stone edge on it
		var m := (a + b) * .5; var s := (b - a).abs(); var g := minf(float(low.call(a.x, a.z)), float(low.call(b.x, b.z))) - .5; t.box(Vector3(m.x, g * .5 - .02, m.z), Vector3(maxf(s.x, .16), -g, maxf(s.z, .16)), brick); t.box(Vector3(m.x, .005, m.z), Vector3(maxf(s.x, .22) + .02, .075, maxf(s.z, .22) + .02), stone)
	var x := float(DECK[3]); var ends := x
	while x < DECK[1] - .1: # along the front, a couple of metres at a time, for as long as there is a drop
		var x1 := minf(x + 1.9, DECK[1]); if minf(float(low.call(x, F)), float(low.call(x1, F))) < -.05: wall_.call(Vector3(x, 0, F + .08), Vector3(x1, 0, F + .08))
		if minf(float(low.call(x, F)), float(low.call(x1, F))) < -.24: _handrail(t, Vector3(x, 0, F + .09), Vector3(x1, 0, F + .09), rail); ends = x1
		x = x1
	col_box(xf * Vector3((float(DECK[3]) + ends) * .5, 0.0, F + .09), Vector3(ends - float(DECK[3]), 2.1, .12), rot)
	var L := float(DECK[0]); var L1 := float(DECK[2]); var R := float(DECK[3])
	wall_.call(Vector3(L, 0, F + .08), Vector3(L1, 0, F + .08)); wall_.call(Vector3(L + .08, 0, F), Vector3(L + .08, 0, z)); _handrail(t, Vector3(L + .09, 0, F + .09), Vector3(L1 - .06, 0, F + .09), rail); _handrail(t, Vector3(L + .09, 0, F + .09), Vector3(L + .09, 0, z - .06), rail, 2)
	col_box(xf * Vector3((L + L1) * .5, 0, F + .09), Vector3(L1 - L, 2.1, .12), rot); col_box(xf * Vector3(L + .09, 0, z - 1.5), Vector3(.12, 2.1, 3.0), rot)
	var n := maxi(1, ceili(-foot / .175)); var run := (float(DECK[4]) - float(DECK[5])) / n; var w := R - L1
	for i in n: # solid treads, each a stone lip on a concrete block
		var top := foot + (i + 1) * -foot / n + .022; t.box(Vector3((L1 + R) * .5, (top + foot - .4) * .5, F + (i + .5) * run + (.0 if i < n - 1 else .01)), Vector3(w, top - foot + .4, run + .004), Color("9a9488").darkened(.03 * (i % 2))); t.box(Vector3((L1 + R) * .5, top - .018, F + i * run + .02), Vector3(w, .04, .06), Color("c9c2b2"))
	for s: float in [L1, R]: # cheeks to the steps, and a sloping rail each side
		wall_.call(Vector3(s, 0, F + .02), Vector3(s, 0, z - float(DECK[5]))); var k := 1.0 if s == L1 else -1.0; var a := Vector3(s + .06 * k, foot, F + .06); var e := Vector3(s + .06 * k, 0, F + float(DECK[4]) - float(DECK[5]))
		for q in 3: var p := a.lerp(e, q * .5); t.box(p + Vector3(0, .47, 0), Vector3(.05, .98, .05), rail)
		var v := e - a; t.xf = xf * Transform3D(Basis(Vector3.RIGHT, -atan2(v.y, v.z)), (a + e) * .5 + Vector3(0, .95, 0)); t.box(Vector3.ZERO, Vector3(.05, .05, v.length() + .05), rail); t.box(Vector3(0, -.42, 0), Vector3(.04, .04, v.length()), rail); t.xf = xf
		col_box(xf * Vector3(s, .1, F + .75), Vector3(.10, 2.0, 1.5), rot)
	t.xf = Transform3D.IDENTITY
func _handrail(t: MK, a: Vector3, b: Vector3, col: Color, bays := 1) -> void:
	var L := a.distance_to(b); var along := (b - a) / L; var flatx := absf(along.x) > .5; for i in bays + 1: t.box(a.lerp(b, i / float(bays)) + Vector3(0, .50, 0), Vector3(.05, 1.0, .05), col)
	for y: float in [1.0, .55, .16]: t.box((a + b) * .5 + Vector3(0, y, 0), Vector3(L + .05, .045, .045) if flatx else Vector3(.045, .045, L + .05), col)
static func _up(x: float, z: float, g: float) -> float: ## the height of the walk or its steps there, if that is above the ground
	var o: Vector3 = deck.o; if absf(x - o.x) > 26.0 or absf(z - o.z) > 26.0: return g
	var p: Vector3 = deck.inv * Vector3(x, o.y, z); var k: float = deck.z - p.z; if p.x < DECK[0] or p.x > DECK[1] or k < 0.0 or k > DECK[4]: return g
	if p.x > DECK[2] and p.x < DECK[3] and k > DECK[5]: return maxf(g, deck.y + float(deck.foot) * (k - float(DECK[5])) / (float(DECK[4]) - float(DECK[5])))
	return maxf(g, deck.y)

# ------------------------------------------------------------- seafront
## The rail along the edge of the front, ten metres at a time. Every fifty there's a way down on to the sand.
const WAY := 3.2
static func way_down(z: float) -> bool: return posmod(int(z), 50) == 6
func _seawall(t: MK, z: float, z1: float) -> void:
	var from := z + (WAY if way_down(z) else 0.0); var n := 5; var C := Color("19808a"); var P := func(q: float) -> Vector3: return Vector3(esp(q) + 11.6, 0, q)
	for q in n + 1:
		if q == n and not way_down(z1) and z1 < 154.0: continue
		var p: Vector3 = P.call(lerpf(from, z1, float(q) / n)); t.cyl(p, p + Vector3(0, 1.04, 0), .045, .038, 6, C); t.box(p + Vector3(0, .03, 0), Vector3(.16, .06, .16), C); t.cyl(p + Vector3(0, 1.04, 0), p + Vector3(0, 1.12, 0), .055, .03, 6, C)
	for q in n: # follows the curve of the bay
		var a: Vector3 = P.call(lerpf(from, z1, float(q) / n)); var b: Vector3 = P.call(lerpf(from, z1, float(q + 1) / n))
		for h: Array in [[1.02, .040], [.70, .022], [.38, .022]]: t.cyl(a + Vector3(0, h[0], 0), b + Vector3(0, h[0], 0), h[1], h[1], 5, C)
	var m := (P.call(from) + P.call(z1)) * .5 as Vector3; var way: Vector3 = P.call(z1) - P.call(from); col_box(m + Vector3(0, .56, 0), Vector3(.12, 1.12, way.length()), atan2(way.x, way.z))
	if way_down(z): # three wide steps
		var s := P.call(z + WAY * .5) as Vector3
		for k in 3: t.box(s + Vector3(.95 + k * .34, -.09 - k * .22, 0), Vector3(.36, .16, WAY - .3), Color("d9d3c2"))
## A gull on the top rail, or stood about on the paving. Never in between
func _gull_spot(z: float, u: float, v: float, w: float) -> Transform3D:
	var zz := z + 3.6 + u * 6.0; var rail := v > .4 and absf(z + 64) > 8; return Transform3D(Basis(Vector3.UP, w * TAU), Vector3(esp(zz) + (11.6 if rail else 6.5 + v * 9.0), 1.06 if rail else .01, zz))
func _seafront() -> void:
	var z := -344.0
	while z < 154.0:
		var z1 := minf(z + 10.0, 154.0); var a := esp(z); var b := esp(z1); var m: MK = c(Vector3(a, 0, z + 5)).g
		var strip := func(d0: float, d1: float, y0: float, y1: float, st: int, col: String) -> void:
			m.kind = st; m.noline = 1
			m.quad(Vector3(a + d0, y0, z), Vector3(b + d0, y0, z1), Vector3(b + d1, y1, z1), Vector3(a + d1, y1, z), Color(col))
		strip.call(HW, 12.0, 0, 0, 9, "d9a58c"); strip.call(12.0, 12.4, 0, -.72, 2, "e9e4d2")
		strip.call(12.4, 30, -.70, -1.05, 3, "efd9a0"); strip.call(30, 52, -1.05, -1.5, 3, "efd9a0"); strip.call(52, 80, -1.5, -3.4, 3, "d9bf8a")
		m.kind = 2; m.quad(Vector3(b + HW, -.13, z1), Vector3(b + HW, 0, z1), Vector3(a + HW, 0, z), Vector3(a + HW, -.13, z), Color("8f8b86"), [], Vector3(-1, 0, 0))
		var t: MK = c(Vector3(a, 0, z + 5)).t; t.kind = 0
		if absf(z + 64) > 8: _seawall(t, z, z1)
		if int(z) % 20 == 4 and absf(z + 60) > 14: # shelters/benches
			_prop("bench", Vector3(a + 9.5, 0, z + 5), Vector3(1, 0, 0), .8); _prop("bin_", Vector3(a + 9.7, 0, z + 7.2), Vector3(-1, 0, 0), .25)
		if int(z) % 60 == 4 and absf(z + 60) > 20: _prop("planter", Vector3(a + 6.0, 0, z + 2), Vector3(-1, 0, 0), .7); _prop("sign_way" if int(z) % 120 == 4 else "cafeset", Vector3(a + 8.0, 0, z + 9), Vector3(-1, 0, 0), .3)
		if posmod(int(z), 40) == 26 and absf(z + 60) > 22: # palms in flower beds all along the front
			var fz := z + 4.0; var bp := Vector3(esp(fz) + 7.1, 0, fz); _prop("bed", bp, Vector3(-1, 0, 0), 0.0); col_box(bp + Vector3(0, .5, 0), Vector3(1.9, 1.0, 4.7)); kit.put("tree_p", Transform3D(Basis(Vector3.UP, fz), bp + Vector3(0, .2, 0)), Color.WHITE, .5); trees.append(bp); shade(Transform3D.IDENTITY, bp + Vector3(0, .02, 0), 3.0, 5.6, .7, true)
			for q in 4: kit.put("lavender", Transform3D(Basis(Vector3.UP, q * 1.7), bp + Vector3(.45 if q % 2 else -.45, .22, -1.5 + q)), Color.WHITE, .5)
		if absf(z + 60) > 8 and r2.randf() < .5: kit.put("gull", _gull_spot(z, r2.randf(), r2.randf(), r2.randf()) if r2.randf() < .5 else Transform3D(Basis(Vector3.UP, r2.randf() * TAU), Vector3(a + 14 + r2.randf() * 20, height(a + 24, z) + .02, z + r2.randf() * 9)))
		z = z1
	# beach huts
	var hc := ["ff4f5e", "ffd23f", "19b3b8", "f4f1ea", "3f63c9", "ff9ecb", "8fc63f"]
	for q in 24:
		var hz := -318.0 + q * 4.0; var p := Vector3(esp(hz) + 17.0, -.75, hz); var m: MK = c(p).t; m.kind = 0; m.xf = out_xf(p, Vector3(1, 0, 0)); var cc := Color(hc[q % 7])
		kit.put("hut", m.xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, 1.25)), cc, .5); shade(m.xf, Vector3(0, .05, 1.2), 3.6, 4.2, .9, true)
		m.xf = Transform3D.IDENTITY; col_box(p + Vector3(-1.2, 1.2, 0), Vector3(2.4, 2.4, 2.4))
	# deckchairs, windbreaks, Punch & Judy
	for q in 46:
		var dz := rng.randf_range(-200, 140); if absf(dz + 60) < 12: continue
		var dd := rng.randf_range(18, 42); var p := Vector3(esp(dz) + dd, 0, dz); p.y = height(p.x, p.z); var m: MK = c(p).t; m.kind = 0
		var tn := rng.randf_range(-.6, .6) + PI / 2; var cc := Color(hc[q % 7]); m.xf = Transform3D(Basis(Vector3.UP, tn), p); beach.append(p)
		if q % 3 < 2:
			kit.put("deckchair", m.xf, cc); shade(m.xf, Vector3(0, .02, 0), 1.0, 1.2, .8, true)
			if q % 5 == 0: kit.put("parasol", m.xf * Transform3D(Basis.IDENTITY, Vector3(1.1, 0, .3)), cc)
		else:
			col_box(p + Vector3(0, .5, 0), Vector3(3.0, 1.0, .12), tn)
			for s in 6: m.box(Vector3(-1.5 + s * .5, .55, 0), Vector3(.5, .9, .03), cc if s % 2 == 0 else Color("f4f1ea"))
		m.xf = Transform3D.IDENTITY
	for q: float in [-150.0, 30.0, 100.0]: kit.put("kiosk", out_xf(Vector3(esp(q) + 9.6, 0, q), Vector3(-1, 0, 0)), Color(["ff9ecb", "19b3b8", "ffd23f"][int(q + 150) % 3])); col_box(Vector3(esp(q) + 9.6, 1.2, q), Vector3(2.0, 2.4, 2.8)); shade(Transform3D.IDENTITY, Vector3(esp(q) + 9.6, .02, q), 3.4, 4.0, .9, true)
	for q: float in [-120.0, 80.0]: var lp := Vector3(esp(q) + 30, 0, q); lp.y = height(lp.x, lp.z); kit.put("lifeguard", out_xf(lp, Vector3(1, 0, 0))); col_box(lp + Vector3(0, 1, 0), Vector3(2, 3, 2))
	# clock tower
	var ct := Vector3(esp(20) + 8.4, 0, 20); var m2: MK = c(ct).t; m2.kind = 0
	m2.box(ct + Vector3(0, .5, 0), Vector3(2.4, 1.0, 2.4), Color("d8c7a4")); m2.box(ct + Vector3(0, 3.6, 0), Vector3(1.3, 5.4, 1.3), Color("2a5fae"), Vector2(.85, .85)); m2.box(ct + Vector3(0, 7.2, 0), Vector3(1.9, 1.9, 1.9), Color("c4202f"))
	m2.box(ct + Vector3(0, 8.4, 0), Vector3(2.2, .3, 2.2), Color("ffd23f")); m2.cyl(ct + Vector3(0, 8.5, 0), ct + Vector3(0, 11.0, 0), 1.0, .05, 8, Color("2a5fae"))
	m2.kind = 4
	for a in 4: var bs := Basis(Vector3.UP, a * PI / 2); m2.cyl(ct + bs * Vector3(0, 7.2, .94), ct + bs * Vector3(0, 7.2, .99), .74, .74, 16, Color("fff6dc"))
	m2.kind = 0
	for a in 4: var bs := Basis(Vector3.UP, a * PI / 2); m2.cyl(ct + bs * Vector3(0, 7.2, 1.0), ct + bs * Vector3(0, 7.75, 1.0), .05, .03, 4, Color("15151f")); m2.cyl(ct + bs * Vector3(0, 7.2, 1.0), ct + bs * Vector3(.35, 7.05, 1.0), .05, .03, 4, Color("15151f"))
	col_box(ct + Vector3(0, 3, 0), Vector3(2.4, 6, 2.4)); places["clock"] = {name = "Jubilee Clock", pos = ct + Vector3(-3, 0, 0), out = Vector3(-1, 0, 0), kind = "sight", b = -1}
	_pier()

func _pier() -> void:
	var x0 := esp(-60) + 8.0; var z := -60.0
	for q in 11: gquad(x0 + q * 10, z - 5, x0 + q * 10 + 10, z + 5, .01, 7, "b98f62", 1.0, [Vector2(-5, 0), Vector2(-5, 10), Vector2(5, 10), Vector2(5, 0)])
	gquad(x0 + 110, z - 26, x0 + 168, z + 26, .01, 7, "b98f62", 1.0, [Vector2(-26, 0), Vector2(-26, 58), Vector2(26, 58), Vector2(26, 0)])
	var t: MK
	for q in 28:
		var x := x0 + 4 + q * 6.0; t = c(Vector3(x, 0, z)).t; t.kind = 0; var hw := 4.8 if x < x0 + 110 else 25.6
		for s: float in [-1.0, 1.0]:
			t.cyl(Vector3(x, -5, z + s * hw * .9), Vector3(x, -.1, z + s * hw * .9), .22, .22, 6, Color("4c5160"))
			t.box(Vector3(x, .55, z + s * hw), Vector3(.08, 1.1, .08), Color("f4f1ea")); t.box(Vector3(x + 3, 1.05, z + s * hw), Vector3(6, .08, .08), Color("f4f1ea")); t.box(Vector3(x + 3, .55, z + s * hw), Vector3(6, .05, .05), Color("f4f1ea"))
			if q % 3 == 0 and q < 19: _lamp(Vector3(x, 0, z + s * (hw - .3)), Vector3(0, 0, -s), true)
	t = c(Vector3(x0 + 60, 0, z)).t; t.kind = 0
	for s: float in [-1.0, 1.0]:
		col_box(Vector3(x0 + 57, .5, z + s * 5.0), Vector3(106, 1.4, .15)); col_box(Vector3(x0 + 139, .5, z + s * 26), Vector3(58, 1.4, .15)); col_box(Vector3(x0 + 110, .5, z + s * 15.5), Vector3(.15, 1.4, 21)); 
		t.box(Vector3(x0 + 110, 1.05, z + s * 15.4), Vector3(.08, .08, 21), Color("f4f1ea"))
	col_box(Vector3(x0 + 168, .5, z), Vector3(.15, 1.4, 52)); var t3: MK = c(Vector3(x0 + 168, 0, z)).t; t3.kind = 0; t3.box(Vector3(x0 + 168, 1.05, z), Vector3(.08, .08, 52), Color("f4f1ea"))
	plot("big", Vector3(x0 + 124, 0, z), Vector3(-1, 0, 0), 36, {d = 32, h = 9.0, style = 2, side = 2, col = "f7efe0", name = "The Gilded Gull Casino", place = "casino", scol = "b3202f", ink = "ffd23f", sy = 4.6, street = "The Pier"})
	var p := Vector3(x0 + 140, 9.2, z); t = c(p).t; t.kind = 4
	t.loft([{c = p, rx = 7.0, rz = 7.0}, {c = p + Vector3(0, 2.5, 0), rx = 7.2, rz = 7.2}, {c = p + Vector3(0, 5.5, 0), rx = 5.4, rz = 5.4}, {c = p + Vector3(0, 7.6, 0), rx = 2.4, rz = 2.4}, {c = p + Vector3(0, 9.0, 0), rx = .4, rz = .4}, {c = p + Vector3(0, 11.0, 0), rx = .02, rz = .02}], 16, func(_i, j): return Color("c99a20") if j % 2 == 0 else Color("b8482a"))
	t.kind = 5
	for q in 40: var a := q / 40.0; t.ball(Vector3(x0 + 123.7, 9.3, z - 18 + a * 36), Vector3.ONE * .14, Color("ffb84a") if q % 2 else Color("ff4f8e"), 5, 3)
	for q in 24: t.ball(p + Vector3(cos(TAU * q / 24) * 7.2, .3, sin(TAU * q / 24) * 7.2), Vector3.ONE * .16, Color("ffe08a"), 5, 3)
	t.kind = 0

func _harbour() -> void:
	gquad(-340, 154.2, 176, 165, 0, 6, "a59a90"); gquad(-340, 215, 176, 225.8, 0, 6, "a59a90")
	gquad(-7.4, 165, -HW, 215, 0, 2, "b9b4ac"); gquad(HW, 165, 7.4, 215, 0, 2, "b9b4ac")
	for zz in [165.0, 215.0]:
		var s := 1.0 if zz < 190 else -1.0
		for q in 17:
			var x := -340.0 + q * 31.0; var m: MK = c(Vector3(x + 15, 0, zz)).f; var a := Vector3(x if s > 0 else x + 31, -4, zz); var b := Vector3(x + 31 if s > 0 else x, -4, zz)
			m.kind = 7.3; m.noline = 31; m.quad(a, b, b + Vector3(0, 4, 0), a + Vector3(0, 4, 0), Color("8d8478"), [Vector2(0, 0), Vector2(31, 0), Vector2(31, .9), Vector2(0, .9)])
		for x2 in [[-340.0, -7.4], [7.4, 176.0]]: col_box(Vector3((x2[0] + x2[1]) * .5, .5, zz), Vector3(x2[1] - x2[0], 1.6, .3))
		for q in 34:
			var x := -330.0 + q * 15.0
			if absf(x) < 9: continue
			var t: MK = c(Vector3(x, 0, zz)).t; t.kind = 0; t.cyl(Vector3(x, 0, zz - s * .6), Vector3(x, .6, zz - s * .6), .16, .22, 7, Color("15151f"))
			t.cyl(Vector3(x, 1.0, zz - s * .15), Vector3(x + 15, 1.0, zz - s * .15), .03, .03, 4, Color("8d929f")); t.box(Vector3(x, .5, zz - s * .15), Vector3(.06, 1.0, .06), Color("8d929f"))
	for q in 16:
		var bx := -320.0 + q * 30.0; if absf(bx) < 20 or bx > 165: continue
		_prop(["pots", "bench", "pots", "bin_"][q % 4], Vector3(bx, 0, 163.0), Vector3(0, 0, 1) if q % 4 != 1 else Vector3(0, 0, 1), .6)
		if q % 2 == 0 and bx + 8.0 > -300.0 and bx + 8.0 < -242.0: continue
		kit.put("boat", Transform3D(Basis(Vector3.UP, PI / 2 + r2.randf_range(-.15, .15)), Vector3(bx + 8, SEA - .16, 168.6 if q % 2 else 211.6)), Color(["3f63c9", "ff4f5e", "f4f1ea", "2d6f5a", "ffd23f"][q % 5]))
	# lifting bridge
	var t: MK = c(Vector3(0, 0, 190)).t; t.kind = 0; var st := Color("4a6478")
	for s: float in [-1.0, 1.0]:
		col_box(Vector3(7.4 * s, .5, 190), Vector3(.2, 1.6, 50)); t.box(Vector3(7.4 * s, 1.0, 190), Vector3(.12, .08, 50), st); t.box(Vector3(7.4 * s, .55, 190), Vector3(.05, .05, 50), st); t.box(Vector3(7.4 * s, -.46, 190), Vector3(.4, 1.0, 50), st)
		for q in 26: t.box(Vector3(7.4 * s, .5, 165 + q * 2.0), Vector3(.06, 1.0, .06), st)
		for zz: float in [180.0, 200.0]: t.box(Vector3(8.3 * s, -.6, zz), Vector3(1.8, 4.4, 1.8), Color("c9bda6")); t.box(Vector3(8.3 * s, 1.7, zz), Vector3(2.1, .22, 2.1), Color("d8cdb8")); bit("lamppost", Vector3(8.3 * s, 1.8, zz), Vector3(-s, 0, 0), 0.0, 1.1, .7); lamps.append(Vector3(8.3 * s, 5.0, zz))
	# boats
	for q in 30:
		var x := -320.0 + q * 16.5
		if absf(x) < 14 or (q % 2 == 1 and x > -300.0 and x < -242.0): continue # the coaster has that berth
		var near := q % 2 == 0; _boat(Vector3(x + rng.randf_range(-3, 3), SEA, 171.0 if near else 209.0), rng.randf_range(.8, 1.3), q)
	var h := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(984, 50); h.mesh = pm; h.position = Vector3(-332, SEA, 190); h.material_override = Mats.named("sea"); add_child(h)
	# south side
	for k in range(1, 4):
		var rc := Rect2(XS[k] + HW + PW, SZ[0] + HW + PW, XS[k + 1] - XS[k] - (HW + PW) * 2, SZ[1] - SZ[0] - (HW + PW) * 2)
		_pave(0, 9, XS[k] + HW, XS[k + 1] - HW, SZ[0] + HW, SZ[1] - HW); blocks.append(Walk.new(rc.grow(1.4), .55))
		gquad(rc.position.x, rc.position.y, rc.end.x, rc.end.y, .012, 4, "8c8984"); lots[Vector2i(k, 9)] = rc
		if k == 1: front("n", rc, "cott", EW_N[6], {})
		else: wharves(Vector3(rc.position.x, 0, rc.position.y), Vector3(rc.end.x, 0, rc.position.y), Vector3.FORWARD, EW_N[6], k)
		front("s", rc, "villa" if k == 1 else ("cott" if k == 2 else "semi"), EW_N[7], {})
	gquad(94.2, 225.8, 176, 330, .005, 0, "5f9a4c"); gquad(-340, 225.8, -204.2, 330, .005, 4, "7c7d7c")
	plot("big", Vector3(-262, 0, 250), Vector3(0, 0, -1), 60, {d = 30, h = 9.0, style = 6, side = 6, col = "8c6a5a", roof = "gable", rh = 3, rs = 9, rc = "7d8494", name = "Weymouth Docks", place = "docks", scol = "15151f", ink = "ffd23f", street = "Nothe Parade", sy = 6})
	# lighthouse
	var lp := Vector3(158, 0, 262); t = c(lp).t; t.kind = 0
	for q in 6: t.cyl(lp + Vector3(0, q * 3, 0), lp + Vector3(0, q * 3 + 3, 0), 3.0 - q * .28, 2.72 - q * .28, 16, Color("f4f1ea") if q % 2 == 0 else Color("ff4f5e"), false)
	t.cyl(lp + Vector3(0, 18, 0), lp + Vector3(0, 18.3, 0), 2.1, 2.1, 16, Color("15151f")); t.kind = 5; t.cyl(lp + Vector3(0, 18.3, 0), lp + Vector3(0, 20.2, 0), 1.0, 1.0, 12, Color("ffe08a")); t.kind = 0; t.cyl(lp + Vector3(0, 20.2, 0), lp + Vector3(0, 21.6, 0), 1.6, .1, 12, Color("ff4f5e"))
	t.box(lp + Vector3(-2.75, 1.1, 0), Vector3(.5, 2.2, 1.2), Color("2a3560")); col_box(lp + Vector3(0, 5, 0), Vector3(5, 10, 5))
	var lb := {id = buildings.size(), kind = "lighthouse", addr = "The Nothe Lighthouse", price = 650000, pos = lp, door = lp + Vector3(-4, 0, 0), out = Vector3(-1, 0, 0), w = 6.0, d = 6.0, h = 21.0, tier = 6, name = "The Nothe Lighthouse", place = "", dodgy = false}; buildings.append(lb); places["lighthouse"] = {name = lb.name, pos = lb.door, out = lb.out, kind = "sight", b = lb.id}

func _boat(p: Vector3, s: float, q: int) -> void:
	var t: MK = c(p).t; t.xf = Transform3D(Basis(Vector3.UP, PI / 2 + rng.randf_range(-.06, .06)).scaled(Vector3.ONE * s), p); t.kind = 3
	var cc := Color(["f4f1ea", "2a3560", "ff4f5e", "19808a", "ffd23f"][q % 5]); var rr := []
	for a in [[-3.2, .9, .8], [-1.5, 1.15, .85], [1.0, 1.1, .95], [2.6, .6, 1.1], [3.6, .05, 1.3]]: rr.append({c = Vector3(0, a[2] * .35, -a[0]), rx = a[1], rz = a[2] * .55, u = Vector3.RIGHT, v = Vector3.UP, e = .7})
	t.loft(rr, 10, func(_i, _j): return cc); t.kind = 0
	t.box(Vector3(0, .82, .2), Vector3(1.7, .06, 5.4), Color("c9a06a"))
	if q % 3 != 0: t.box(Vector3(0, 1.4, .8), Vector3(1.3, 1.2, 1.7), Color("f4f1ea"), Vector2(.8, .7)); t.kind = 3; t.box(Vector3(0, 1.6, .75), Vector3(1.24, .5, 1.72), Color("23304a")); t.kind = 0
	else: t.cyl(Vector3(0, .8, -.3), Vector3(0, 8.5, -.3), .05, .03, 5, Color("e9e4d2")); t.cyl(Vector3(0, 1.8, -.3), Vector3(0, 1.8, 2.6), .06, .06, 5, Color("3f63c9"))
	t.xf = Transform3D.IDENTITY

# ------------------------------------------------------------- outskirts
static func _clear(p: Vector3) -> bool: # nothing grows in the road over the hill
	var q := Bend.at(p); for v in way_out + strand: if Vector2(v.x - q.x, v.z - q.z).length_squared() < 90.0: return false
	return true
func _outskirts() -> void:
	for q in 12: var x0 := -900.0 + q * 95; gquad(x0, -600, x0 + 95.0, -350.0, -.03, 0, "6aa04e"); for e in [[x0, minf(x0 + 95.0, -304.8)], [maxf(x0, -295.2), minf(x0 + 95.0, esp(-340) - 4.8)], [maxf(x0, esp(-340) + 4.8), x0 + 95.0]]: if e[1] > e[0]: gquad(e[0], -350.0, e[1], -344.2, -.03, 0, "6aa04e")
	for q in 14: var x0 := -345.0 + q * 42.0; var m: MK = c(Vector3(x0 + 21.0, 0, -503)).g; m.kind = 0; m.noline = 1; m.quad(Vector3(x0, -.16, -512), Vector3(x0, -.16, -494), Vector3(x0 + 42.2, -.16, -494), Vector3(x0 + 42.2, -.16, -512), Color("629647"), [], Vector3.UP) # under the join between the links and the fields, so no light gets through
	for q in 6: gquad(-900, -344.2 + q * 85.0, -304.2, -259.2 + q * 85.0, -.03, 0, "6aa04e")
	for q in 9: if q != 7: gquad(-900 + q * 120, 324.2, -780 + q * 120, 404, -.03, 0, "6aa04e")
	gquad(-60, 324.2, -4.2, 404, -.03, 0, "6aa04e"); gquad(4.2, 324.2, 60, 404, -.03, 0, "6aa04e")
	gquad(-900, 225.8, -340, 330, -.03, 0, "6aa04e")
	for w in [[Vector3(-340, 2, -31), Vector3(.5, 5, 482)], [Vector3(-340, 2, 302), Vector3(.5, 5, 206)], [Vector3(175.6, 2, 302), Vector3(.5, 5, 206)], [Vector3(270, 2, 158), Vector3(200, 5, .5)]]: col_box(w[0], w[1])
	var zz := -350.0
	while zz < 158: col_box(Vector3(esp(zz) + 56, 1, zz + 10), Vector3(.5, 8, 20.5)) if absf(zz + 60) > 11 else null; zz += 20.0
	for q in 90:
		var side := q % 3; var p := Vector3(rng.randf_range(-330, 190), 0, -388 - rng.randf() * 110) if side == 0 else (Vector3(-344 - rng.randf() * 60, 0, rng.randf_range(-340, 150)) if side == 1 else Vector3(rng.randf_range(-330, 170), 0, 352 + rng.randf() * 46))
		var ts := rng.randf_range(1.3, 2.4); if (side != 2 or absf(p.x) > 34.0) and _clear(p) and not Links.AREA.has_point(Vector2(p.x, p.z)): _tree(c(p).t, p, ts)
	# rolling hills with a chalk gull, and an island over the water
	Downs.build(self); var hm := MK.new()
	var isl := []
	for a in [[-260.0, 10, 4], [-200.0, 60, 34], [-60.0, 95, 62], [80.0, 90, 48], [200.0, 70, 24], [280.0, 20, 5]]: isl.append({c = Vector3(900 + a[0] * .5, a[2] * .4 - 4, 950 + a[0]), rx = a[1], rz = a[2] * .6, u = Vector3(.9, 0, -.45).normalized(), v = Vector3.UP, e = .8})
	hm.loft(isl, 14, func(_i, j): return Color("6f8f6a") if j > 1 and j < 6 else Color("a99e8a"))
	var ship := Vector3(980, 0, -240); hm.box(ship + Vector3(0, 6, 0), Vector3(20, 14, 130), Color("b3202f")); hm.box(ship + Vector3(0, 22, 48), Vector3(18, 26, 14), Color("f4f1ea"))
	for q in 8: hm.box(ship + Vector3(0, 19, -52 + q * 11.5), Vector3(18, 13, 10.5), Color(["19808a", "d9772f", "2a3560", "ffd23f"][q % 4]))
	var hi := MeshInstance3D.new(); hi.mesh = hm.commit(Mats.toon(0.0)); hi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(hi)
	var sea := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(3200, 4400); sea.mesh = pm; sea.position = Vector3(1700 + 60, SEA, 0); sea.material_override = Mats.named("sea"); add_child(sea)

func nearest_node(p: Vector3) -> int:
	var b := 0; var bd := 1e9
	for i in nodes.size(): var d: float = nodes[i].distance_squared_to(p); if d < bd: bd = d; b = i
	return b
