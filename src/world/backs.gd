class_name Backs
extends Node3D
## Everything behind and between the houses: back gardens, alleyways, yards, and whatever is in the middle of each block.
## Pieces are placed once, then joined into one mesh per 25 m cell on a worker thread as you get near.
const CELL := 25.0
const NEAR := 88.0
const GRASS := ["5f9a4c", "6a9d50", "578f49", "73a25a", "7f9a5a"]
const DEEP := {geo = 9.0, terr = 9.0, semi = 11.5, cott = 7.5, villa = 13.0}
## what fills the middle of each block, by column and row
const MIDDLE := {Vector2i(0, 10): "allot", Vector2i(1, 10): "garages", Vector2i(1, 11): "church", Vector2i(1, 0): "cage", Vector2i(2, 0): "close", Vector2i(3, 0): "close", Vector2i(4, 0): "church", Vector2i(0, 1): "works", Vector2i(1, 1): "play", Vector2i(3, 1): "scout", Vector2i(4, 1): "courts", Vector2i(0, 2): "close", Vector2i(1, 2): "works", Vector2i(2, 2): "skate", Vector2i(3, 2): "market", Vector2i(4, 2): "garages", Vector2i(0, 3): "cars", Vector2i(2, 3): "cars", Vector2i(3, 3): "square", Vector2i(4, 3): "orchard", Vector2i(0, 4): "close", Vector2i(1, 4): "close", Vector2i(2, 4): "delivery", Vector2i(3, 4): "beer", Vector2i(4, 4): "play", Vector2i(1, 9): "orchard", Vector2i(2, 9): "boats", Vector2i(3, 9): "allot"}
var T: Town
var r := RandomNumberGenerator.new()
var cells := {}
var occ: Array[Rect2] = []
var cats := PackedVector3Array()   # good places for a cat
var spots := []                    # [place, facing, what somebody would be doing there]
var parks := []                    # [place, facing] for parked cars off the street
var _t := 0.0
var _jobs := {}
var mids := {} # the open middle of each block

func build(t: Town) -> void:
	spots.append([Vector3(9.8, 0, 159.8), Vector3.FORWARD, "serve"]) # the marquee on the harbour front
	T = t; r.seed = 4417; T.rng.seed = 9091; var n0 := T.buildings.size()
	for k in 5:
		for q in 5:
			if Vector2i(k, q) in [Vector2i(1, 3), Vector2i(0, 0)]: continue
			_fill(Vector2i(k, q), T.lots[Vector2i(k, q)])
	for k in range(1, 4): _fill(Vector2i(k, 9), T.lots[Vector2i(k, 9)])
	_beyond(); var pl := Places.new(); pl.lay(self); var r_ := r.state; Portland.lay(T); r.state = r_; var by := {}; Hill.terrace(T.buildings.filter(func(b): return b.kind in DEEP))
	for b in T.buildings: if b.kind in DEEP: by[b.id] = b
	occ.clear(); for b in T.buildings: occ.append(_foot(b))
	occ.append_array(keep)
	for l in T.lots: if MIDDLE.has(l): _block(l, T.lots[l])
	for b in T.buildings: if b.kind in ["terr", "semi", "cott", "villa"] and not b.has("back"): _behind(b, 9.0 if b.kind != "villa" else 12.0)
	r_ = r.state
	for b in T.buildings: if b.kind == "geo" and not b.has("back"): _behind(b, 9.0)
	r.state = r_
	_industry(T.lots[Vector2i(0, 0)]); _headland(); _docks(); _shopbacks(); _scenes(); pl.finish()
	print_verbose("houses %d + %d, cells %d" % [n0, T.buildings.size() - n0, cells.size()])

# ------------------------------------------------------------------ placing
func put(nm: String, p: Vector3, face := Vector3.FORWARD, sc := Vector3.ONE, turn := 0.0) -> void:
	if nm == "s:bin2" and not T.bin_ok(p): return
	var X := Hill.lift(T.out_xf(p, face) * Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(sc), Vector3.ZERO)); if MK.rid < 0: X.origin.y += maxf(0.0, Hill.slab(p.x, p.z) - Hill.at(p.x, p.z))
	var k := Vector2i(floori(X.origin.x / CELL), floori(X.origin.z / CELL))
	if not cells.has(k): cells[k] = {list = [], mi = null, mid = Vector3((k.x + .5) * CELL, 0, (k.y + .5) * CELL)}
	if nm in ["b:bike", "b:trike", "r:bikerow", "r:bikeshed"]: T.racks.append([p, {"b:bike": "one", "b:trike": "trike"}.get(nm, "row")])
	if nm.begins_with("r:truck_"): spots.append([T.out_xf(p, face) * Vector3(.1, .55, -.42), face, "serve"])
	if nm == "s:marquee": spots.append([T.out_xf(p, face) * Vector3(.4, 0, -.42), face, "serve"])
	if nm == "s:bench" and r.randf() < .42: var bd := T.out_xf(p, face); spots.append([bd * Vector3(r.randf_range(-.45, .45), 0, .06), face, "sit"])
	if Touch.KIND.has(nm): Touch.note(nm, Hill.lift(T.out_xf(p, face)))
	cells[k].list.append([nm, X])
func _leaf(p: Vector3, face: Vector3, deg: float, s: float) -> MeshInstance3D: ## the part of a back window that swings, hung on its hinge
	var x := Hill.lift(T.out_xf(p, face)); return hang(self, x, deg, s)
static func hang(on: Node, x: Transform3D, deg: float, s: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = Street.mesh("backs", "backleaf" if s > 0 else "backleaf_m"); mi.top_level = true; mi.set_meta("shut", x * Transform3D(Basis(), Vector3(-.24 * s, 0, -.085))); mi.set_meta("s", s); swing(mi, deg)
	mi.visibility_range_end = 60.0; on.add_child(mi); var dk := MeshInstance3D.new(); dk.top_level = true; dk.set_meta("pane", true); dk.mesh = Street.mesh("backs", "backdark"); dk.transform = x * Transform3D(Basis(), Vector3(.24 * s, 0, -.045)); dk.visibility_range_end = 60.0; on.add_child(dk); mi.set_meta("dark", dk); return mi
## Which side the back window is on and which way it opens, worked out before the wall goes up so that the wall can have a hole there: [across, hinge side]
static func opening(id: int, kind: String, w: float, tier: int, dod: bool) -> Array:
	var q := RandomNumberGenerator.new(); q.seed = hash(id * 7919 + 13); var fl := 1.0 if q.randf() < .5 else -1.0; var wx := -fl * (w * .5 - (1.15 if w < 9 else .95)); q.randf()
	if not q.randf() < [.2, .82, .62, .5, .34, .15, 0][clampi(tier, 0, 6)]: q.randf()
	q.randf(); var ext := kind == "semi" and q.randf() < .34; return [wx, (1.0 if wx < 0 else -1.0) * (-1.0 if ext else 1.0)]
static func swing(mi: MeshInstance3D, deg: float) -> void: var x: Transform3D = mi.get_meta("shut"); mi.transform = x * Transform3D(Basis(Vector3.UP, deg_to_rad(deg) * float(mi.get_meta("s"))), Vector3.ZERO); mi.set_meta("deg", deg)
func solid(p: Vector3, sz: Vector3, face := Vector3.FORWARD, turn := 0.0) -> void: T.col_box(p + Vector3(0, sz.y * .5, 0), sz, atan2(-face.x, -face.z) + turn)
func soft(p: Vector3, w: float, d := 0.0) -> void: T.shade(Transform3D.IDENTITY, p + Vector3(0, .046, 0), w, d if d > 0 else w, .8, true)
func plant(nm: String, p: Vector3, s := 1.0) -> void: T.kit.put(nm, Transform3D(Basis(Vector3.UP, r.randf() * TAU) * Basis.from_scale(Vector3.ONE * s), p), Color.WHITE, r.randf())
var trees := []
func tree(p: Vector3, s := 1.0) -> void: trees.append(p); T._tree(T.c(p).t, p, s); T.col_box(p + Vector3(0, 1, 0), Vector3(.4, 2, .4))
func ground(q: Rect2, y: float, style: int, col: String, wide := 1.0, uv := []) -> void: T.gquad(q.position.x, q.position.y, q.end.x, q.end.y, y, style, col, wide, uv)
func tufts(q: Rect2, n: int) -> void: for i in n: plant("tuft", Vector3(r.randf_range(q.position.x, q.end.x), .03, r.randf_range(q.position.y, q.end.y)))
func pick(a: Array) -> Variant: return a[r.randi() % a.size()]
func inside(q: Rect2, m := .5) -> Vector3: return Vector3(r.randf_range(q.position.x + m, q.end.x - m), 0, r.randf_range(q.position.y + m, q.end.y - m))
func _foot(b: Dictionary) -> Rect2:
	if b.kind == "flat": return Rect2(b.pos.x - 8.0, b.pos.z - 27.5, 13.0, 50.0) # the stairs and the lift tower stick out either end
	var s := Vector3(b.out.z, 0, -b.out.x) * float(b.w) * .5; var o: Vector3 = b.out * float(b.d) * .5; var F := frame(b); var r_ := Rect2(); var i := 0 # what it really covers, back on the drawing board
	for q in [s + o, s - o, -s - o, -s + o]:
		var p := Bend.un(F * (b.pos + q)); if i == 0: r_ = Rect2(p.x, p.z, 0, 0)
		else: r_ = r_.expand(Vector2(p.x, p.z))
		i += 1
	return r_.grow(-.05)
static func frame(b: Dictionary) -> Transform3D: return MK.stands[b.rid] if b.has("rid") else Bend.frame(b.pos, b.out)
func clear(q: Rect2) -> bool:
	for o in occ: if o.intersects(q): return false
	return true

const TOPS := {"b:fence_old": .945, "b:fence": 1.008, "b:fence_b": 1.03} # what you grab is where the wood really ends
## A run of fence, wall or railing from a to b, solid, with gaps. gaps: [distance along, width]
func run(a: Vector3, b: Vector3, nm: String, h := 1.8, gaps := []) -> void:
	var L := a.distance_to(b); if L < .4: return
	var d := (b - a) / L; var face := Vector3(d.z, 0, -d.x); var cuts := [0.0]; var gs := gaps.duplicate(); gs.sort_custom(func(x, y): return x[0] < y[0])
	for g in gs: cuts.append(clampf(g[0] - g[1] * .5, 0, L)); cuts.append(clampf(g[0] + g[1] * .5, 0, L))
	cuts.append(L)
	for i in range(0, cuts.size(), 2):
		var l: float = cuts[i + 1] - cuts[i]; if l < .35: continue
		var n := maxi(1, roundi(l / 2.0)); var mid: Vector3 = a + d * (cuts[i] + l * .5)
		for q in n: var m: Vector3 = a + d * (cuts[i] + (q + .5) * l / n); put(nm, m, face, Vector3(l / n / 2.0 * Bend.dir(m.x, m.z, d).length(), 1, 1))
		solid(mid, Vector3(l, h * TOPS.get(nm, 1.0), .22), face)

func ring(q: Rect2, nm: String, h: float, doors := 2, wide := 2.4) -> void:
	var c := [Vector3(q.position.x, 0, q.position.y), Vector3(q.end.x, 0, q.position.y), Vector3(q.end.x, 0, q.end.y), Vector3(q.position.x, 0, q.end.y)]
	for i in 4: var a: Vector3 = c[i]; var b: Vector3 = c[(i + 1) % 4]; run(a, b, nm, h, [[a.distance_to(b) * r.randf_range(.35, .65), wide]] if i % (4 / doors) == 0 else [])

# ------------------------------------------------------------------ closing the open sides
func _fill(bk: Vector2i, rc: Rect2) -> void:
	var keep := {Vector2i(0, 1): Rect2(rc.position, Vector2(rc.size.x, 46)), Vector2i(0, 3): Rect2(rc.end.x - 28, rc.position.y, 28, rc.size.y), Vector2i(2, 2): Rect2(rc.end.x - 13, rc.position.y, 13, rc.size.y), Vector2i(1, 2): Rect2(rc.end.x - 34, rc.position.y, 34, rc.size.y), Vector2i(4, 0): Rect2(rc.position.x + 20, rc.end.y - 40, 60, 40), Vector2i(2, 1): Rect2(rc.position.x, rc.position.y + 11, rc.size.x, rc.size.y - 11)}
	var kind: String = {0: "semi", 1: "terr", 2: "terr", 3: "terr", 4: "terr"}[bk.x]
	if bk.y == 9: kind = "cott"
	elif bk == Vector2i(4, 0): kind = "semi"
	var deep := 14.2 if kind == "semi" else 11.0; var have: Array[Rect2] = []
	for b in T.buildings: if rc.grow(24.0).has_point(Vector2(b.pos.x, b.pos.z)): have.append(_foot(b))
	if keep.has(bk): have.append(keep[bk])
	if bk == Vector2i(1, 2): have.append(Places.fuel_lot(rc))
	if Closes.HOME.has(bk): var e: Vector3 = Closes.at[bk]; have.append(Rect2(e.x - Closes.GATE * .5 - .2, rc.position.y - 3.0 if Closes.HOME[bk].side == "n" else rc.end.y - 16.0, Closes.GATE + .4, 19.0)) # the way into the close
	for s in "nsew":
		if bk.x == 4 and s == "e": continue
		var L := rc.size.x if s in "ns" else rc.size.y; var bad := []
		for q in 200:
			var t := (q + .5) * L / 200.0; var strip: Rect2
			match s:
				"n": strip = Rect2(rc.position.x + t - .3, rc.position.y - 2, .6, deep + 2)
				"s": strip = Rect2(rc.position.x + t - .3, rc.end.y - deep, .6, deep + 2)
				"w": strip = Rect2(rc.position.x - 2, rc.position.y + t - .3, deep + 2, .6)
				"e": strip = Rect2(rc.end.x - deep, rc.position.y + t - .3, deep + 2, .6)
			var hit := false
			for o in have: if o.intersects(strip): hit = true; break
			if not hit: # a house here stands square to the street, so it leans across the plan
				var ou: Vector3 = {n = Vector3.FORWARD, s = Vector3.BACK, w = Vector3.LEFT, e = Vector3.RIGHT}[s]; var fp := Vector3(rc.position.x + t, 0, rc.position.y if s == "n" else rc.end.y) if s in "ns" else Vector3(rc.position.x if s == "w" else rc.end.x, 0, rc.position.y + t); var fr := Bend.frame(fp, ou)
				for z in 5: var pt := Bend.un(fr * (fp - ou * deep * (z + 1) / 5.0)); if have.any(func(o): return o.grow(.3).has_point(Vector2(pt.x, pt.z))): hit = true; break
			bad.append(hit)
		var i := 0
		while i < 200:
			if bad[i]: i += 1; continue
			var j := i; while j < 200 and not bad[j]: j += 1
			var a := i * L / 200.0 + .4; var b := j * L / 200.0 - .4; i = j
			if b - a < (9.4 if kind == "terr" else 13.0): continue
			if a > 1.0: a += 3.4 # a way through to the back
			else: b -= 3.4
			if b - a < (5.6 if kind == "terr" else 9.0): continue
			var n1 := T.buildings.size(); T.front(s, rc, kind, T.EW_N[mini(7, (bk.y if bk.y < 9 else 6) + (1 if s == "s" else 0))] if s in "ns" else T.NS_N[bk.x + (1 if s == "e" else 0)], {from = a / L, to = b / L, dodgy = bk.x < 2 and bk.y < 2})
			for b2 in T.buildings.slice(n1): have.append(_foot(b2))

## Houses on the far side of the edge roads, so the town doesn't just stop.
func _beyond() -> void:
	var n := Rect2(-300, -372, 480, 20.8); T.front("s", n, "semi", "Gallows Lane", {from = .02, to = .985, dodgy = false}); var w := Rect2(-328, -340, 20.8, 490); T.front("e", w, "terr", "Ridgeway Road", {from = .015, to = .30, dodgy = true}); T.front("e", w, "semi", "Ridgeway Road", {from = .31, to = .66}); T.front("e", w, "terr", "Ridgeway Road", {from = .67, to = .985})
	T.front("n", Rect2(-200, 327.2, 188, 20), "semi", "Hope Road", {from = .01, to = .99}); T.front("n", Rect2(12, 327.2, 78, 20), "semi", "Hope Road", {})

# ------------------------------------------------------------------ one block
func _block(bk: Vector2i, rc: Rect2) -> void:
	var mine := []; var reach := {n = 0.0, s = 0.0, w = 0.0, e = 0.0}
	for b in T.buildings: if rc.grow(1.0).has_point(Vector2(b.pos.x, b.pos.z)) and b.kind in DEEP: mine.append(b)
	if bk == Vector2i(4, 0): occ.append(Rect2(rc.position.x + 23, rc.end.y - 39, 52, 39))
	var cl: bool = Closes.HOME.has(bk); var ally := 1.2 if cl else 3.2; if cl: var e: Vector3 = Closes.at[bk]; var up: bool = Closes.HOME[bk].side == "n"; var el := Closes.elbow_(e, Vector3(0, 0, -1) if up else Vector3(0, 0, 1)); occ.append(Rect2(minf(e.x, el.x) - 4.0, e.z if up else e.z - 24.0, absf(e.x - el.x) + 8.0, 24.0))
	var dep := {n = 10.7, s = 10.7, w = 10.7, e = 10.7}
	for b in mine: var f := _foot(b); var s := _side(b.out); dep[s] = maxf(dep[s], {n = f.end.y - rc.position.y, s = rc.end.y - f.position.y, w = f.end.x - rc.position.x, e = rc.end.x - f.position.x}[s])
	for c: Array in [["w", "n", 0, 0], ["e", "n", 1, 0], ["w", "s", 0, 1], ["e", "s", 1, 1]]: # corner courts stay open
		var q := Rect2((rc.position.x + dep[c[0]]) if c[2] == 0 else rc.end.x - dep[c[0]] - 8.0, (rc.position.y + dep[c[1]]) if c[3] == 0 else rc.end.y - dep[c[1]] - 8.0, 8, 8)
		if cl: continue
		occ.append(q); _court(q)
	for pass_ in 2:
		for b in mine: if (_side(b.out) in "ns") == (pass_ == 0): _behind(b, minf(DEEP[b.kind], 5.4) if cl else DEEP[b.kind])
	var R := rc.grow_individual(-dep.w - 1.0, -dep.n - 1.0, -dep.e - 1.0, -dep.s - 1.0); if bk.x == 4: R.end.x = rc.end.x - 14.0
	for b in mine:
		if not b.has("yard"): continue
		var y: Rect2 = b.yard
		match _side(b.out):
			"n": R = R.grow_individual(0, minf(0, R.position.y - y.end.y - ally), 0, 0)
			"s": R = R.grow_individual(0, 0, 0, minf(0, y.position.y - ally - R.end.y))
			"w": R = R.grow_individual(minf(0, R.position.x - y.end.x - ally), 0, 0, 0)
			"e": R = R.grow_individual(0, 0, minf(0, y.position.x - ally - R.end.x), 0)
	for o in _bigs(rc): # keep clear of the big buildings
		if o.grow(3.0).intersects(R):
			var g: Rect2 = o.grow(3.0); var best := Rect2(); for q: Rect2 in [Rect2(R.position, Vector2(R.size.x, g.position.y - R.position.y)), Rect2(R.position.x, g.end.y, R.size.x, R.end.y - g.end.y), Rect2(R.position, Vector2(g.position.x - R.position.x, R.size.y)), Rect2(g.end.x, R.position.y, R.end.x - g.end.x, R.size.y)]: if q.size.x > 0 and q.size.y > 0 and q.get_area() > best.get_area(): best = q
			R = best
	if bk == Vector2i(4, 0): R = Rect2(rc.position.x + 24, rc.end.y - 38, 50, 38)
	mids[bk] = R
	if cl: Closes.lay(self, bk, R)
	elif R.size.x > 8.0 and R.size.y > 8.0: call("m_" + MIDDLE[bk], R); occ.append(R)
	for i in 14: # bins, bags and cats down the alley
		var p := inside(rc.grow(-15.0)); if clear(Rect2(p.x - .7, p.z - .7, 1.4, 1.4)): _bit(p)

func _side(o: Vector3) -> String: return ("w" if o.x < 0 else "e") if absf(o.x) > .5 else ("n" if o.z < 0 else "s")
func _bigs(rc: Rect2) -> Array:
	var a := []; for b in T.buildings: if b.kind in ["big", "flat"] and rc.has_point(Vector2(b.pos.x, b.pos.z)): a.append(_foot(b))
	for q in keep: if q.intersects(rc): a.append(q)
	return a
var keep: Array[Rect2] = [] # car parks and the like, already spoken for
func _bit(p: Vector3) -> void:
	match r.randi() % 9:
		0: put("b:eurobin", p, pick([Vector3.LEFT, Vector3.BACK])); solid(p, Vector3(1.4, 1.2, 1.1)); soft(p, 2.0)
		1: put("b:binbags", p); soft(p, 1.5)
		2: put("b:pallets", p, Vector3.FORWARD, Vector3.ONE, r.randf()); solid(p, Vector3(1.2, .8, 1.0)); soft(p, 1.8)
		3: put("b:boxes", p, Vector3.FORWARD, Vector3.ONE, r.randf() * TAU); soft(p, 1.6)
		4: cats.append(p)
		5: put(pick(["b:fridge", "b:mattress", "b:sofa_old", "b:tyres"]), p, Vector3.FORWARD, Vector3.ONE, r.randf() * TAU); solid(p, Vector3(1.2, 1.0, .8)); soft(p, 1.8)
		_: for i in 3: plant("tuft", p + Vector3(r.randf_range(-.6, .6), .01, r.randf_range(-.6, .6)))
func _court(q: Rect2) -> void:
	var c := q.get_center(); var p := Vector3(c.x, 0, c.y); if shut.any(func(m: Rect2): return m.grow(3.0).has_point(c)): return
	match r.randi() % 5:
		0: put("b:skip", p, Vector3.FORWARD, Vector3.ONE, r.randf_range(-.2, .2)); solid(p, Vector3(3.6, 1.2, 1.8)); soft(p, 4.4, 2.6)
		1: put("b:tarpcar", p, Vector3.FORWARD, Vector3.ONE, PI * .5 * (r.randi() % 2)); solid(p, Vector3(2.0, 1.4, 4.2) if false else Vector3(3.2, 1.3, 3.2)); soft(p, 4.6, 4.6)
		2: tree(p, 1.1); put("s:bench", p + Vector3(2.2, 0, 0), Vector3.RIGHT)
		3: for i in 2: put("b:eurobin", p + Vector3(i * 1.6 - .8, 0, -1.4), Vector3.BACK); solid(p + Vector3(i * 1.6 - .8, 0, -1.4), Vector3(1.4, 1.2, 1.1)); soft(p + Vector3(i * 1.6 - .8, 0, -1.4), 2.0)
		_: parks.append([p, pick([Vector3.LEFT, Vector3.FORWARD])])
	cats.append(p + Vector3(r.randf_range(-3, 3), 0, r.randf_range(-3, 3)))

# ------------------------------------------------------------------ the back of a house
func _behind(b: Dictionary, want: float) -> void:
	var e := rear(b); var out: Vector3 = b.out; var back := -out; var side := Vector3(out.z, 0, -out.x); var B: Vector3 = b.pos + back * b.d * .5; var w: float = b.w; var F := frame(b); var wall := Bend.un(F * B); B = Vector3(wall.x, 0, wall.z); w /= Bend.wide(B, out) # laid out on the ground, not on the house
	_terrace(b, B, back, side, w, e.dx)
	# how deep can the garden be?
	var d := want; var ok := false
	while d >= 3.4:
		var c := B + back * (d * .5 + .1); var hx := absf(side.x) * w * .5 + absf(back.x) * d * .5; var hz := absf(side.z) * w * .5 + absf(back.z) * d * .5; var g := Rect2(c.x - hx, c.z - hz, hx * 2, hz * 2)
		if clear(g.grow(-.12)): b.yard = g; ok = true; break
		d -= .8
	if not ok: return
	occ.append(b.yard); _garden(b, B, back, side, w, d, e.dx, e.kind, e.q)
## Where the ground falls away behind a house: a paved terrace at the level of its floor, held up by a wall, with steps down
func _terrace(b: Dictionary, B: Vector3, back: Vector3, side: Vector3, w: float, dx: float) -> void:
	if not b.has("rid"): return
	var top: float = MK.stands[b.rid].origin.y + .02; var lo := top
	for q: Array in [[-.45, .3], [0.0, .3], [.45, .3], [-.45, 1.5], [0.0, 1.5], [.45, 1.5]]: var p: Vector3 = B + side * w * q[0] + back * q[1]; lo = minf(lo, Hill.at(p.x, p.z))
	if top - lo < .17: return
	var D := 1.5; var foot: Vector3 = B + side * dx + back * (D + .5); var fy := Hill.at(foot.x, foot.z); var drop := top - fy; var n := maxi(0, ceili(drop / .2) - 1); var L := maxf(.1, n * .28); var a := B + side * w * .5; var c := B - side * w * .5 + back * D; var R := Rect2(minf(a.x, c.x), minf(a.z, c.z), absf(a.x - c.x), absf(a.z - c.z))
	a = B + side * (dx + .65) + back * D; c = B + side * (dx - .65) + back * (D + L); var S := Rect2(minf(a.x, c.x), minf(a.z, c.z), absf(a.x - c.x), absf(a.z - c.z)); var e := [R, top, S, Vector2(back.x, back.z), L, fy]; var u := R.merge(S)
	for i in range(floori(u.position.x / 10.0), floori(u.end.x / 10.0) + 1): for j in range(floori(u.position.y / 10.0), floori(u.end.y / 10.0) + 1): Hill.slabs.get_or_add(Vector2i(i, j), []).append(e)
	MK.rid = b.rid; var t: MK = T.c(b.pos).t; var col := Color(["b5aca0", "a89f92", "bdb09c"][int(b.id) % 3]); t.xf = T.out_xf(b.pos - b.out * b.d * .5, back); t.kind = 0; var h := top - lo + .3
	t.box(Vector3(0, .02 - h * .5, -D * .5), Vector3(b.w, h, D), col.darkened(.12)); t.box(Vector3(0, .0, -D * .5), Vector3(b.w + .06, .05, D + .08), col.lightened(.1))
	var sx := signf(t.xf.basis.x.dot(side)) * dx
	for i in n: var y := drop * (1.0 - (i + 1.0) / (n + 1.0)); t.box(Vector3(sx, y - drop + .02 - .15, -D - (i + .5) * .28), Vector3(1.3, .3, .30), col.lightened(.04 if i % 2 else .1))
	t.xf = Transform3D.IDENTITY; MK.rid = -1
## What hangs on the back wall of a house: a way in, a window that opens, sometimes an alarm. The same for every house there is
func rear(b: Dictionary, room := 99.0) -> Dictionary:
	var out: Vector3 = b.out; var back := -out; var side := Vector3(out.z, 0, -out.x); var B: Vector3 = b.pos + back * b.d * .5; var w: float = b.w; var h := hash(b.id * 7919 + 13); var q := RandomNumberGenerator.new(); q.seed = h; r.seed = h + 5
	var fl := 1.0 if q.randf() < .5 else -1.0; var rich: int = b.tier; var dod: bool = b.get("dodgy", false)
	var dx := fl * (w * .5 - .95) if b.kind != "semi" and b.kind != "villa" else 0.0; var wx := -fl * (w * .5 - (1.15 if w < 9 else .95)); var bk := B + back * .02
	if b.has("rid"): MK.rid = b.rid # what hangs on the back wall goes with the house
	var unlocked := q.randf() < (.34 if dod else .24); var alarm := 0 if q.randf() < [.2, .82, .62, .5, .34, .15, 0][clampi(rich, 0, 6)] else (1 if q.randf() < .34 else 2) # 0 none, 1 dead or dummy, 2 live
	var open := q.randf() < .30
	var kind := "door"
	if b.kind == "semi" and q.randf() < .34 and room > 3.4: put("b:ext", bk, back); solid(bk + back * 1.3, Vector3(2.9, 2.5, 2.6), back); kind = "ext"
	elif b.kind == "semi" and q.randf() < .45 and room > 3.4: put("b:conserv", bk, back); solid(bk + back * 1.25, Vector3(3.2, 2.5, 2.5), back); kind = "conserv"
	elif b.kind == "semi" and q.randf() < .6: put("b:patiodoor", bk, back)
	else: put("b:backdoor", bk + side * dx, back)
	if b.kind == "villa": open = false
	if r.randf() < .6: T.kit.put("s:wallvent", T.out_xf(bk + side * (dx + wx) * .5 + Vector3(0, -.45 if r.randf() < .5 else 1.55, 0), back))
	var hs: float = opening(b.id, b.kind, w, rich, dod)[1]; put("b:backframe" if hs > 0 else "b:backframe_m", bk + side * wx + Vector3(0, 1.62, 0), back); var leaf := _leaf(bk + side * wx + Vector3(0, 1.62, 0), back, 34.0 if open else 0.0, hs)
	if alarm > 0: put("b:bell" if alarm == 2 else "b:bell_old", bk + side * wx * .55 + Vector3(0, 3.35 if b.h > 5 else 2.8, 0), back)
	b.back = {door = bk + side * (dx if kind == "door" else (-.95 if kind == "ext" else 0.0)) + back * (.7 if kind == "door" else 3.2), win = bk + side * wx + back * .75, sill = bk + side * wx, leaf = leaf, hs = hs, wx = wx, face = out, open = open, unlocked = unlocked, alarm = alarm}
	if opening(b.id, b.kind, w, rich, dod)[0] != wx: push_error("window and hole apart: %s" % b.addr)
	MK.rid = -1; return {dx = dx, kind = kind, q = q}
func _garden(b: Dictionary, B: Vector3, back: Vector3, side: Vector3, w: float, d: float, dx: float, kind: String, q: RandomNumberGenerator) -> void:
	var rich: int = b.tier; var dod: bool = b.get("dodgy", false); var g: Rect2 = b.yard; var P := func(x: float, z: float) -> Vector3: return B + side * x + back * z
	var paved: bool = dod and q.randf() < .45 or b.kind == "cott"; ground(g, .024, 9 if paved else 0, "b7afa2" if paved else GRASS[q.randi() % 5])
	var pd := minf(2.6, d * .4); var a: Vector3 = P.call(-w * .5, 0); var e: Vector3 = P.call(w * .5, pd); ground(Rect2(minf(a.x, e.x), minf(a.z, e.z), absf(a.x - e.x), absf(a.z - e.z)), .034, 9, ["c2b8a8", "b5aca0", "cbbfae"][q.randi() % 3])
	var fen: String = {terr = ["b:wall_b", "b:fence", "b:wall_b", "b:fence_old"], semi = ["b:fence", "b:fence_b", "b:fence"], cott = ["b:wall_f", "b:wall_b"], villa = ["b:wall_f", "b:fence_b"], geo = ["b:wall_f", "b:wall_b"]}[b.kind][q.randi() % {terr = 4, semi = 3, cott = 2, villa = 2, geo = 2}[b.kind]]
	if dod and q.randf() < .5: fen = "b:fence_old"
	var gx := q.randf_range(-w * .5 + 1.0, w * .5 - 1.0); if absf(gx - dx) < 1.0 and q.randf() < .5: gx = -gx
	var gopen := q.randf() < .25; var h := 1.8
	run(P.call(-w * .5, .1), P.call(-w * .5, d), fen, h); run(P.call(w * .5, .1), P.call(w * .5, d), fen, h); run(P.call(-w * .5, d), P.call(w * .5, d), fen, h, [[gx + w * .5, 1.2]])
	var gp: Vector3 = P.call(gx, d)
	if gopen: put("b:gate", gp + back * .5 - side * .5, side); solid(gp + back * .5 - side * .5, Vector3(1.0, 1.8, .1), side)
	else: put("b:gate", gp, back); solid(gp, Vector3(1.2, 1.8, .12), back)
	b.back.gate = gp + back * .8; b.back.gate_open = gopen; b.back.rect = g
	if not dod or q.randf() < .4: T.kit.put("wheelie", Transform3D(Basis(Vector3.UP, q.randf() * 6), P.call(clampf(gx + 1.3 if gx < 0 else gx - 1.3, -w * .5 + .5, w * .5 - .5), d + .55)), Color(["2d6f5a", "3f4452", "3f63c9", "6b4a38"][q.randi() % 4]), .5)
	# stepping stones from the back door to the gate
	if not paved: for i in int((d - pd) / 1.1): var sp: Vector3 = P.call(lerpf(dx, gx, (i + .5) / ((d - pd) / 1.1)), pd + .5 + i * 1.1); ground(Rect2(sp.x - .28, sp.z - .22, .56, .44), .040, 2, "b9b2a6")
	# slots: corners and edges hold tall things, the middle one feature
	var room := d - pd; var gs := signf(gx) if absf(gx) > .3 else 1.0; var far := Vector2(-gs * (w * .5 - 1.35), d - 1.2)
	if room > 4.0 and q.randf() < .68:
		var nm: String = ["b:shed", "b:shed_b", "b:shed_g", "b:shed"][q.randi() % 4] if q.randf() < .8 else ("b:greenhouse" if not dod else "b:shed"); var p: Vector3 = P.call(far.x, far.y); put(nm, p, -back if q.randf() < .6 else side * gs); solid(p, Vector3(2.2, 2.0, 2.0), back); soft(p, 3.4)
	elif room > 4.0 and not dod: var p: Vector3 = P.call(far.x, far.y); tree(p, r.randf_range(.55, .85))
	var mid: Vector3 = P.call((gs * -.0) + (0.0 if w > 8 else -gs * .5), pd + room * .42); var feats := []
	if room > 4.6: feats = ["b:trampoline", "b:swing_g", "b:washing", "b:airer", "b:pool", "b:patio", "b:washing_b"] if not dod else ["b:washing", "b:airer", "b:sofa_old", "b:tyres", "b:fridge", "b:pool", "b:washing_b"]
	elif room > 2.4: feats = ["b:airer", "b:pool", "b:patio", "b:bbq"]
	if w > 9: feats += ["b:gazebo", "b:trampoline", "b:pond"]
	if rich >= 5: feats = ["b:hottub", "b:gazebo", "b:patio", "b:pond"]
	if kind != "door" and pd + room * .42 < 5.4: feats = feats.filter(func(f): return f in ["b:washing", "b:airer", "b:washing_b"]) # the way out of the extension stays clear
	if not feats.is_empty():
		var nm: String = feats[q.randi() % feats.size()]; var wide: bool = nm in ["b:washing", "b:washing_b"]; var fc := back if w > 5.3 or not wide else side; var sc := .92 if wide and w < 6 else 1.0
		put(nm, mid, fc, Vector3(sc, 1, sc)); var bb: Vector3 = {"b:trampoline": Vector3(2.8, .8, 2.8), "b:patio": Vector3(1.0, .8, 1.0), "b:gazebo": Vector3(2.0, .7, 2.0), "b:hottub": Vector3(2.1, .9, 2.1), "b:sofa_old": Vector3(1.9, .8, .9), "b:fridge": Vector3(.7, 1.5, .7)}.get(nm, Vector3.ZERO)
		if bb != Vector3.ZERO: solid(mid, bb, fc)
		soft(mid, 2.6 if bb != Vector3.ZERO else 1.2)
		if wide: spots.append([mid + back * -.7, back, "use"])
		elif nm == "b:patio": spots.append([mid + side * 1.7, -side, "talk"])
	if w > 9 and room > 4.6: # a second thing on the other half
		var p2: Vector3 = P.call(gs * w * .30, pd + room * .55); var n2: String = pick(["b:swing_g", "b:slide_g", "b:bed_veg", "b:bed_bean", "b:birdbath", "b:playhouse", "b:coop", "b:washing_b", "b:birdtable", "b:football"]); put(n2, p2, -back); soft(p2, 1.6); if n2 in ["b:playhouse", "b:coop"]: solid(p2, Vector3(1.6, 1.3, 1.4), back)
	for i in (2 if w < 9 else 4): # edges
		var ex := (w * .5 - .62) * (1.0 if i % 2 else -1.0); var ez := pd + room * q.randf_range(.10, .55); var p3: Vector3 = P.call(ex, ez); if absf(ex - far.x) < 1.4 and ez > d - 3.4: continue
		var nm2: String = pick(["b:bed_flow", "b:bed_veg", "b:compost", "b:pots", "b:birdtable", "b:gnome", "b:bed_flow", "b:logs", "b:ladder"]) if not dod else pick(["b:binbags", "b:mattress", "b:ladder", "b:bike", "b:compost", "b:pots"]); put(nm2, p3, side * -signf(ex)); soft(p3, 1.1)
	for i in 3: # against the house
		var nx: float = [-.44, .44, -.12][i] * w; if absf(nx - dx) < 1.45 or absf(nx - float(b.back.wx) - float(b.back.hs) * .6) < 1.3 or kind != "door" and absf(nx) < 2.3: continue
		var nm3: String = pick(["b:butt", "b:pots", "b:bbq", "b:bike", "b:pots", "b:trike", "b:acunit"]) if q.randf() < .8 else ""; if nm3 != "": var p4: Vector3 = P.call(nx, .55 if nm3 != "b:bbq" else 1.3); put(nm3, p4, back if nm3 != "b:bike" else side); soft(p4, 1.0)
	if q.randf() < .35: put("b:football", P.call(q.randf_range(-1.5, 1.5), pd + room * .75))
	if not paved:
		var lawn := g.grow(-.7); tufts(lawn, 16 if dod else 5)
		if not dod: for i in 4: plant("shrub", P.call((w * .5 - .5) * (1.0 if i % 2 else -1.0), pd + .5 + i * room * .22), r.randf_range(.6, .95))
	if q.randf() < .4: cats.append(P.call(q.randf_range(-w * .3, w * .3), pd))
	if q.randf() < .22 and kind == "door": spots.append([P.call(dx * .5, 1.5), back, pick(["phone", "smoke", "water", "idle"])])

# ------------------------------------------------------------------ what's in the middle
func _mid(R: Rect2) -> Vector3: var c := R.get_center(); return Vector3(c.x, 0, c.y)
func m_allot(R: Rect2) -> void:
	ground(R, .024, 0, "7f9a5a"); ring(R, "b:chain", .95); var nx := maxi(1, int(R.size.x / 7.2)); var nz := maxi(1, int(R.size.y / 6.4)); var cx := R.size.x / nx; var cz := R.size.y / nz
	for i in nx:
		for j in nz:
			var o := Vector3(R.position.x + (i + .5) * cx, 0, R.position.y + (j + .5) * cz); var q := Rect2(o.x - 2.6, o.z - 2.1, 5.2, 4.2); ground(q, .034, 8, ["6a5240", "5f4a3a", "755c46"][r.randi() % 3])
			for k in 4: put(pick(["b:veg", "b:veg_b", "b:veg", "b:veg"]), o + Vector3(-.8, .02, -1.5 + k * 1.0))
			var side := o + Vector3(1.7, 0, 0)
			match r.randi() % 6:
				0: put("b:shed", side, Vector3.LEFT); solid(side, Vector3(1.8, 2, 2.2))
				1: put("b:greenhouse", side, Vector3.LEFT, Vector3.ONE * .9); solid(side, Vector3(2.0, 1.9, 1.8))
				2: put("b:bed_bean", side, Vector3.LEFT)
				3: put("b:scarecrow", side, Vector3.LEFT)
				4: put("b:shed_b", side, Vector3.LEFT); solid(side, Vector3(1.6, 2, 2.0))
				_: put("b:compost", side); put("b:barrow", side + Vector3(0, 0, 1.4), Vector3.FORWARD, Vector3.ONE, r.randf() * TAU)
			if r.randf() < .4: put("b:butt", o + Vector3(2.4, 0, 1.6))
			if r.randf() < .3: spots.append([o + Vector3(-.4, 0, .1), Vector3.FORWARD, pick(["dig", "water", "harvest"])])
	put("b:noticeboard", Vector3(R.get_center().x + 2.6, 0, R.position.y - .5))
func m_play(R: Rect2) -> void:
	ground(R, .024, 0, "6a9d50"); ring(R, "b:chain", .95, 4, 2.0); var c := _mid(R); var k := minf(1.0, minf(R.size.x, R.size.y) / 24.0)
	for e: Array in [["b:climber", Vector3(-6, 0, -5), Vector3(1.6, 2.6, 1.6)], ["b:swings", Vector3(6, 0, -6.5), Vector3.ZERO], ["b:roundabout", Vector3(5.5, 0, 1.5), Vector3(2.2, .5, 2.2)], ["b:seesaw", Vector3(-6, 0, 3.6), Vector3.ZERO], ["b:springer", Vector3(-1, 0, 2.4), Vector3.ZERO], ["b:springer", Vector3(.8, 0, 3.4), Vector3.ZERO], ["b:pingpong", Vector3(6.5, 0, 7.2), Vector3(1.5, .8, 2.7)], ["b:picnic", Vector3(-5.5, 0, 8.4), Vector3(1.7, .8, 1.5)], ["b:hoop", Vector3(1.0, 0, 9.4), Vector3(.2, 3, .2)]]: var p: Vector3 = c + e[1] * k; put(e[0], p, Vector3.FORWARD if e[0] != "b:hoop" else Vector3.FORWARD); if e[2] != Vector3.ZERO: solid(p, e[2]); 
	_green_bits(R, 6); spots.append([c + Vector3(3.2, 0, -5.0) * k, Vector3.RIGHT, "talk"]); spots.append([c + Vector3(-3.6, 0, 8.4) * k, Vector3.LEFT, "phone"])
func _green_bits(R: Rect2, n: int) -> void:
	for i in n: var a := i * TAU / n + .4; var p := _mid(R) + Vector3(cos(a) * (R.size.x * .5 - 1.4), 0, sin(a) * (R.size.y * .5 - 1.4)); tree(p, r.randf_range(.85, 1.25))
	for i in 3:
		var s := Vector3(R.position.x + 1.4 if i % 2 else R.end.x - 1.4, 0, R.position.y + R.size.y * (.3 + i * .18))
		for q in 8: if trees.any(func(t): return Vector2(t.x - s.x, t.z - s.z).length() < 2.6): s.z += 1.3 # nobody sits behind a trunk
		put("s:bench", s, Vector3.RIGHT if i % 2 else Vector3.LEFT); solid(s, Vector3(.6, .9, 1.7)); 
	put("s:bin2", Vector3(R.get_center().x + 2.2, 0, R.position.y + .9)); tufts(R.grow(-1.0), 26)
func m_green(R: Rect2) -> void:
	ground(R, .024, 0, "64994e"); var c := _mid(R); ground(Rect2(R.position.x, c.z - .8, R.size.x, 1.6), .034, 9, "cfc1a4"); ground(Rect2(c.x - .8, R.position.y, 1.6, R.size.y), .036, 9, "cfc1a4"); ring(R, "b:ironrail", 1.2, 4, 3.0); put("b:statue", c); solid(c, Vector3(2.4, 3.6, 2.4)); soft(c, 4.0); _green_bits(R, 9)
	for s: float in [-1.0, 1.0]: put("b:goal", c + Vector3(-R.size.x * .27, 0, s * R.size.y * .30) + Vector3(0, 0, 0), Vector3(0, 0, -s)); put("s:tub", c + Vector3(s * 2.2, 0, 2.2)); put("s:tub", c + Vector3(s * 2.2, 0, -2.2))
	put("b:football", c + Vector3(-R.size.x * .25, 0, 2)); spots.append([c + Vector3(-R.size.x * .27, 0, 1), Vector3.BACK, "talk"])
func m_cage(R: Rect2) -> void:
	ground(R, .024, 4, "8a8782"); var L := Rect2(R.get_center() - Vector2(minf(9, R.size.x * .42), minf(6, R.size.y * .36)), Vector2(minf(18, R.size.x * .84), minf(12, R.size.y * .72))); ground(L, .034, 2, "5f8577"); var c := _mid(L)
	run(Vector3(L.position.x, 0, L.position.y), Vector3(L.end.x, 0, L.position.y), "b:rail5", 3.0); run(Vector3(L.position.x, 0, L.end.y), Vector3(L.end.x, 0, L.end.y), "b:rail5", 3.0, [[3.0, 1.6]]); run(Vector3(L.position.x, 0, L.position.y), Vector3(L.position.x, 0, L.end.y), "b:rail5", 3.0); run(Vector3(L.end.x, 0, L.position.y), Vector3(L.end.x, 0, L.end.y), "b:rail5", 3.0)
	for s: float in [-1.0, 1.0]: put("b:goal", c + Vector3(s * (L.size.x * .5 - 1.0), .03, 0), Vector3(-s, 0, 0)); put("b:hoop", c + Vector3(s * (L.size.x * .5 - .7), .03, 0), Vector3(-s, 0, 0))
	for m: Array in [[Rect2(c.x - .05, L.position.y + .3, .1, L.size.y - .6)], [Rect2(L.position.x + .4, L.position.y + .4, L.size.x - .8, .1)], [Rect2(L.position.x + .4, L.end.y - .5, L.size.x - .8, .1)]]: ground(m[0], .042, 2, "e6e6df")
	put("b:football", c + Vector3(1, .03, .6)); spots.append([c + Vector3(-1.4, .03, .4), Vector3.RIGHT, "talk"]); spots.append([c + Vector3(3.4, .03, -1.2), Vector3.LEFT, "idle"]); spots.append([Vector3(L.position.x + 3, 0, L.end.y + 1.2), Vector3.BACK, "smoke"])
	for i in 4: var p := Vector3(R.position.x + 2 + i * R.size.x * .27, 0, R.end.y - 1.2); put(pick(["b:sofa_old", "b:tyres", "b:eurobin", "b:binbags"]), p, Vector3.FORWARD); solid(p, Vector3(1.6, .9, .9))
	tree(Vector3(R.position.x + 1.6, 0, R.position.y + 1.6), 1.1); tree(Vector3(R.end.x - 1.6, 0, R.position.y + 1.8), 1.2)
func m_garages(R: Rect2) -> void:
	ground(R, .024, 4, "8f8b85"); var n := int((R.size.x - 1.0) / 2.82); var x0 := R.get_center().x - n * 1.41
	for i in n:
		for s: float in [-1.0, 1.0]:
			if R.size.y < 17.0 and s > 0: continue
			var p := Vector3(x0 + (i + .5) * 2.82, 0, R.get_center().y + s * (R.size.y * .5 - 5.4)); var nm: String = pick(["b:garage", "b:garage2", "b:garage3", "b:garage4", "b:garage", "b:garage_b"]); put(nm, p, Vector3(0, 0, -s)); solid(p + Vector3(0, 0, s * 2.6), Vector3(2.8, 2.4, 5.2)); if nm == "b:garage_b": spots.append([p + Vector3(.4, 0, -s * 1.3), Vector3(0, 0, s), "use"])
	var c := _mid(R); parks.append([c + Vector3(-5, 0, -1.6), Vector3.RIGHT]); put("b:tyres", c + Vector3(R.size.x * .4, 0, 0)); put("b:workbench", c + Vector3(3, 0, 1.6)); solid(c + Vector3(3, 0, 1.6), Vector3(1.7, .9, .7)); cats.append(c)
func m_scout(R: Rect2) -> void:
	ground(R, .024, 0, "6a9d50"); ring(R, "b:chain", .95, 4, 3.0); var c := _mid(R); var p := c + Vector3(0, 0, -minf(6.0, R.size.y * .5 - 6.4)); put("b:scouthut", p, Vector3.BACK); solid(p, Vector3(7.2, 3.4, 11.2)); soft(p, 9, 13); var f := c + Vector3(0, 0, R.size.y * .5 - 4.0)
	for i in 5: var a := i * TAU / 5; put("b:logs", f + Vector3(cos(a), 0, sin(a)) * 1.7, Vector3(-cos(a), 0, -sin(a)), Vector3(.9, .4, .9))
	ground(Rect2(f.x - .7, f.z - .7, 1.4, 1.4), .04, 8, "3f3a36"); spots.append([f + Vector3(0, 0, 2.5), Vector3.FORWARD, "talk"]); _green_bits(R, 7)
func m_courts(R: Rect2) -> void:
	ground(R, .024, 0, "64994e"); var c := _mid(R); var L := Rect2(c.x - 5.6, R.position.y + 1.2, 11.2, minf(24.0, R.size.y - 2.4)); if R.size.x < 13.0: m_green(R); return
	ground(L, .034, 2, "5f7f95"); ring(L, "b:rail5", 3.0, 2, 1.6); var lc := _mid(L); put("b:tennisnet", lc); solid(lc, Vector3(10.8, .95, .1))
	for x: float in [-5.0, -3.8, 3.8, 5.0]: ground(Rect2(c.x + x - .04, L.position.y + 1.4, .08, L.size.y - 2.8), .042, 2, "eceae2")
	for z: float in [-1.0, 1.0]: ground(Rect2(c.x - 5.0, lc.z + z * (L.size.y * .5 - 1.4) - .04, 10, .08), .042, 2, "eceae2"); ground(Rect2(c.x - 3.8, lc.z + z * L.size.y * .26 - .04, 7.6, .08), .042, 2, "eceae2"); spots.append([lc + Vector3(z * 1.6, .03, z * (L.size.y * .5 - 2.4)), Vector3(0, 0, -z), "swing"])
	if R.size.y > 30.0: var q := Rect2(R.position.x, L.end.y + 1.5, R.size.x, R.end.y - L.end.y - 1.5); _green_bits(q, 6); put("b:shed_g", _mid(q)); solid(_mid(q), Vector3(2.6, 2.2, 2.0))
func m_skate(R: Rect2) -> void:
	ground(R, .024, 2, "a5a6a2"); var c := _mid(R)
	for s: float in [-1.0, 1.0]:
		for i in 2: var p := c + Vector3(-1.5 + i * 3.0, 0, s * minf(8.0, R.size.y * .5 - 3.4)); put("b:ramp", p, Vector3(0, 0, -s)); T.sbody.add_child(_slope(p + Vector3(0, .75, s * .8), Vector3(3.0, .1, 2.2), 0.0, -s * .68)); solid(p + Vector3(0, 0, s * 2.1), Vector3(3.0, 1.0, 1.0))
	put("b:funbox", c, Vector3.FORWARD); solid(c, Vector3(2.0, .5, 1.8)); put("b:hoop", c + Vector3(R.size.x * .5 - 1.6, 0, 0), Vector3.LEFT); ring(R, "b:chain", .95, 4, 3.0)
	for i in 3: var q := Vector3(R.position.x + 1.5, 0, R.position.y + 3 + i * 4.0); put("s:bench", q, Vector3.RIGHT); solid(q, Vector3(.6, .9, 1.7))
	spots.append([c + Vector3(-R.size.x * .5 + 2.6, 0, 1), Vector3.LEFT, "talk"]); spots.append([c + Vector3(3.6, 0, -2.0), Vector3.LEFT, "phone"]); put("b:bike", c + Vector3(-R.size.x * .5 + 2.2, 0, 4)); for q: Vector2 in [R.position + Vector2(1.4, 1.4), R.end - Vector2(1.4, 1.4)]: tree(Vector3(q.x, 0, q.y), 1.1)
func _slope(p: Vector3, sz: Vector3, ry: float, rx: float) -> CollisionShape3D: var s := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = sz; s.shape = b; s.transform = Transform3D(Basis(Vector3.UP, ry) * Basis(Vector3.RIGHT, rx), p); s.transform = Hill.lift(s.transform); return s
func m_works(R: Rect2) -> void: # a builder's yard
	ground(R, .024, 4, "8f8b85"); ring(R, "b:rail5", 3.0, 2, 4.0); var c := _mid(R)
	for i in int(R.size.x / 4.6): var p := Vector3(R.position.x + 2.6 + i * 4.6, 0, R.position.y + 2.2); var nm: String = pick(["b:skip", "b:pallets", "b:pallets", "b:kegs", "b:tyres", "b:boxes"]); put(nm, p); solid(p, Vector3(3.2 if nm == "b:skip" else 1.4, 1.1, 1.6)); soft(p, 2.6)
	for i in 3: var p := c + Vector3(-R.size.x * .3 + i * 3.4, 0, R.size.y * .5 - 6.0); put(["b:garage3", "b:garage_b", "b:garage2"][i], p, Vector3.FORWARD, Vector3(1.15, 1.2, 1)); solid(p + Vector3(0, 0, 2.6), Vector3(3.3, 2.8, 5.2))
	put("b:substation", c + Vector3(R.size.x * .5 - 2.4, 0, R.size.y * .5 - 2.0)); solid(c + Vector3(R.size.x * .5 - 2.4, 0, R.size.y * .5 - 2.0), Vector3(3, 2, 2)); put("b:workbench", c); solid(c, Vector3(1.7, .9, .7)); spots.append([c + Vector3(0, 0, -.8), Vector3.BACK, "chop"]); parks.append([c + Vector3(R.size.x * .25, 0, -1), Vector3.FORWARD]); cats.append(c + Vector3(2, 0, 3))
func m_market(R: Rect2) -> void:
	ground(R, .024, 6, "b3a99c"); var c := _mid(R); var n := int((R.size.x - 2) / 4.2)
	for i in n:
		for s: float in [-1.0, 1.0]: var p := c + Vector3((i - (n - 1) * .5) * 4.2, 0, s * minf(4.6, R.size.y * .5 - 2)); put("b:stall", p, Vector3(0, 0, -s)); solid(p, Vector3(2.8, 1.0, 1.0)); soft(p, 3.4, 2.4); spots.append([p + Vector3(.2, 0, s * .75), Vector3(0, 0, -s), "talk"]); if i % 2 == 0: spots.append([p + Vector3(-.5, 0, -s * 1.6), Vector3(0, 0, s), "use"])
	for q: Vector2 in [R.position + Vector2(1.5, 1.5), R.end - Vector2(1.5, 1.5)]: tree(Vector3(q.x, 0, q.y), 1.0)
	if R.size.y > 18: for i in 3: var p := c + Vector3(-6 + i * 6.0, 0, R.size.y * .5 - 2.2); put("b:picnic", p); solid(p, Vector3(1.7, .8, 1.5))
func m_square(R: Rect2) -> void: # the town square: a stage, food trucks, tables, a giant game of chess
	ground(R, .024, 9, "cbbfae"); var c := _mid(R); var hx := R.size.x * .5; var hz := R.size.y * .5; print_verbose("square ", R)
	ground(Rect2(c.x - 1.6, R.position.y, 3.2, R.size.y), .03, 6, "a89c8e"); ground(Rect2(R.position.x, c.z - 1.6, R.size.x, 3.2), .032, 6, "a89c8e")
	put("b:fountain", c); solid(c, Vector3(3.8, .6, 3.8)); solid(c, Vector3(1.2, 1.8, 1.2)); soft(c, 5.4)
	for x: float in [-3.4, 3.4]: for z: float in [-2.7, 2.7]: T._lamp(c + Vector3(x, 0, z), Vector3(-signf(x), 0, 0), true)
	for i in 4: # raised beds you can sit on, round the fountain
		var a := (i + .5) * TAU / 4; var p := c + Vector3(cos(a) * minf(hx * .52, 9.0), 0, sin(a) * minf(hz * .40, 8.0)); put("r:planterb", p); solid(p, Vector3(2.9, .55, 2.9)); soft(p, 4.0); tree(p + Vector3(0, .4, 0), 1.1); spots.append([p + Vector3(.3, .12, 1.42 if i > 1 else -1.42), Vector3.BACK if i > 1 else Vector3.FORWARD, "sit"]); if i % 2: spots.append([p + Vector3(1.42, .12, .2), Vector3.RIGHT, "sit"])
	var st := c + Vector3(0, 0, -hz + 2.6); put("r:stage", st, Vector3.BACK); solid(st + Vector3(0, 0, -1.4), Vector3(6.0, 3.4, .5)); solid(st, Vector3(6.0, .33, 3.6)); soft(st, 7.0, 4.6)
	spots.append([st + Vector3(0, .33, .5), Vector3.BACK, "guitar"]); for i in 5: spots.append([st + Vector3(-2.8 + i * 1.4, 0, 4.6 + (i % 2) * 1.1), Vector3.FORWARD, ["listen", "idle", "phone", "listen", "idle"][i]])
	for i in 3: # food trucks down the west side, with a queue each
		var p := Vector3(R.position.x + 1.7, 0, c.z - hz + 5.2 + i * minf(9.0, (R.size.y - 8.0) / 2.6)); put(["r:truck_a", "r:truck_b", "r:truck_c"][i], p, Vector3.RIGHT); solid(p, Vector3(5.6, 2.9, 2.2), Vector3.RIGHT); soft(p, 3.6, 6.6)
		for q in 2 + i % 2: spots.append([p + Vector3(2.2 + q * 1.1, 0, -.45 + q * .12), Vector3.LEFT, ["use", "phone", "idle"][q] if q else "idle"])
		for q in 2: var t := p + Vector3(4.6 + q * 2.6, 0, 3.4 - (q % 2) * .5); put("r:cafeset", t, Vector3.FORWARD, Vector3.ONE, r.randf_range(-.4, .4)); solid(t, Vector3(.7, .8, .7)); soft(t, 2.6)
	var iv := Vector3(R.end.x - 2.0, 0, c.z - hz + 6.0); put("r:icevan", iv, Vector3.LEFT); solid(iv, Vector3(4.4, 2.4, 2.0), Vector3.LEFT); soft(iv, 3.2, 5.4); for q in 3: spots.append([iv + Vector3(-1.9 - q * .95, 0, .4 + (q % 2) * .2), Vector3.RIGHT, ["idle", "phone", "listen"][q]])
	var ch := Vector3(R.end.x - 4.2, 0, c.z + hz - 5.0); put("r:chess", ch); spots.append([ch + Vector3(0, 0, 2.7), Vector3.FORWARD, "idle"]); spots.append([ch + Vector3(-.4, 0, -2.7), Vector3.BACK, "phone"]); spots.append([ch + Vector3(-2.7, 0, .6), Vector3.RIGHT, "listen"])
	var sc := c + Vector3(0, 0, hz - 4.0); put("r:statue", sc, Vector3.BACK); solid(sc, Vector3(2.0, 2.0, 2.0)); soft(sc, 3.6); spots.append([sc + Vector3(1.9, 0, 1.4), Vector3(-1, 0, -1).normalized(), "phone"])
	for s: float in [-1.0, 1.0]: # bunting right across, four posts each side of the way through
		for i in 3: var p := c + Vector3(s * 4.0, 0, -hz + 8.0 + i * (R.size.y - 14.0) * .5); put("r:buntpost", p); solid(p, Vector3(.2, 4, .2)); if s < 0: put("r:bunting", p + Vector3(4.0, 0, 0))
	for q: Vector2 in [Vector2(R.end.x - 2, c.z), Vector2(R.position.x + 2, c.z + hz - 2), Vector2(c.x - 3, c.z + hz - 2)]: put("s:tub", Vector3(q.x, 0, q.y)); solid(Vector3(q.x, 0, q.y), Vector3(.7, .8, .7))
	for i in 3: var p := Vector3(R.end.x - 1.2, 0, c.z - 1.0 + i * 3.2); if i: put("s:bench", p, Vector3.LEFT); solid(p, Vector3(.6, .9, 1.7))
	spots.append([c + Vector3(3.4, 0, .4), Vector3.LEFT, "phone"]); spots.append([c + Vector3(-3.2, 0, -1.4), Vector3.RIGHT, "talk"]); spots.append([c + Vector3(-1.9, 0, -2.2), Vector3(-1, 0, -.4).normalized(), "listen"])
func m_cars(R: Rect2) -> void: bays(R.grow(-.6) if minf(R.size.x, R.size.y) > 18.0 else R, R.size.y > R.size.x, .74); var p := Vector3(R.position.x + 1.2, 0, R.position.y + 1.0); put("r:paym", p, Vector3.BACK); solid(p, Vector3(.5, 1.6, .5)); put("r:tariff", p + Vector3(1.3, 0, 0), Vector3.BACK); spots.append([p + Vector3(.1, 0, .8), Vector3.FORWARD, "use"])
## A marked-out car park. Rows run along x, or along z if turned; full = how much of it is taken.
var shut: Array[Rect2] = [] # bays nobody may use: they are the way in, or have something stood in them
func bays(Q: Rect2, turn := false, full := .62, kinds := [], paints := []) -> void:
	var across := Q.size.x if turn else Q.size.y; var along := Q.size.y if turn else Q.size.x; var n := maxi(1, int((across + .9) / 16.0)); var h := across / n; var m := int((along - .3) / 2.7); var pad := (along - m * 2.7) * .5; var u0 := 1.35 - pad; var u1 := u0 + along
	for i in n:
		var a0 := (Q.position.x if turn else Q.position.y) + i * h; var one := h < 14.4; var v0 := (8.0 - h) if one else -h * .5; var v1 := v0 + h # a narrow one has a single row
		if turn: ground(Rect2(a0, Q.position.y, h, along), .026, 5, "74777f", 1.0, [Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1), Vector2(u0, v0)])
		else: ground(Rect2(Q.position.x, a0, along, h), .026, 5, "74777f", 1.0, [Vector2(u0, v1), Vector2(u1, v1), Vector2(u1, v0), Vector2(u0, v0)])
		for s: float in ([1.0] if one else [-1.0, 1.0]):
			for k in m:
				if r.randf() > full: continue
				var al := (Q.position.y if turn else Q.position.x) + pad + (k + .5) * 2.7; var ac := a0 - v0 + s * 5.6 + r.randf_range(-.22, .22); var f := Vector3(s, 0, 0) if turn else Vector3(0, 0, s); var e := [Vector3(ac, 0, al + r.randf_range(-.12, .12)) if turn else Vector3(al + r.randf_range(-.12, .12), 0, ac), f if r.randf() < .72 else -f]
				var ep: Vector3 = e[0]; if shut.any(func(q: Rect2): return q.grow(1.0).has_point(Vector2(ep.x, ep.z))): continue
				if not kinds.is_empty(): e.append(pick(kinds)); e.append(pick(paints))
				parks.append(e)
		if i > 0 and along > 30.0: for k in 2: var al := (Q.position.y if turn else Q.position.x) + along * (.25 + k * .5); var p := Vector3(a0, 0, al) if turn else Vector3(al, 0, a0); put("r:flood", p, Vector3.RIGHT if turn else Vector3.FORWARD); solid(p, Vector3(.4, 5, .4))
func m_orchard(R: Rect2) -> void:
	ground(R, .024, 0, "6f9f50"); ring(R, "b:picket", .9, 4, 2.0); var nx := int(R.size.x / 5.5); var nz := int(R.size.y / 5.5)
	for i in nx:
		for j in nz:
			if (i + j) % 3 != 2: tree(Vector3(R.position.x + (i + .5) * R.size.x / nx, 0, R.position.y + (j + .5) * R.size.y / nz), r.randf_range(.65, .9))
	var c := _mid(R); put("b:picnic", c + Vector3(1.8, 0, 2.6)); solid(c + Vector3(1.8, 0, 2.6), Vector3(1.7, .8, 1.5)); put("b:polytunnel", c + Vector3(-R.size.x * .3, 0, R.size.y * .5 - 4.2)); solid(c + Vector3(-R.size.x * .3, 0, R.size.y * .5 - 4.2), Vector3(3.0, 2, 6)); for i in 3: put("b:coop", c + Vector3(-3 + i * 3.4, 0, -R.size.y * .5 + 1.6), Vector3.BACK)
	tufts(R.grow(-1.0), 44); spots.append([c + Vector3(.4, 0, -2.0), Vector3.FORWARD, "harvest"])
func m_delivery(R: Rect2) -> void: # behind the shops: a lane for the vans, a small car park, and a garden the neighbours keep
	ground(R, .024, 4, "85827d"); var L := R.end.x - 9.0; var c := _mid(R)
	for i in int(R.size.y / 3.1): var p := Vector3(R.end.x - 1.2, 0, R.position.y + 1.8 + i * 3.1); var nm: String = pick(["b:eurobin", "b:pallets", "b:crates", "b:boxes", "s:rollcage", "b:kegs", "b:binbags", "s:lowcage"]); put(nm, p, Vector3.LEFT, Vector3.ONE, r.randf_range(-.16, .16)); solid(p, Vector3(1.2, 1.1, 1.3)); soft(p, 1.9)
	for i in 2: parks.append([Vector3(L - .2, 0, R.position.y + 6.0 + i * 17.0), Vector3.FORWARD, "van", ["f4f1ea", "3a6a8a"][i]])
	for i in 9: var p := Vector3(L + 1.6, .05, R.position.y + 3.0 + i * 3.4); ground(Rect2(p.x, p.z, .10, 2.0), .05, 9, "e9d79a")
	var Q := Rect2(R.position.x + .4, R.position.y + .4, L - 2.6 - R.position.x, 16.6); bays(Q, false, .78); put("r:paym", Vector3(Q.end.x + .5, 0, Q.position.y + 3.0), Vector3.LEFT); solid(Vector3(Q.end.x + .5, 0, Q.position.y + 3.0), Vector3(.5, 1.6, .5)); put("r:flood", Vector3(Q.end.x + .5, 0, Q.end.y - .4)); solid(Vector3(Q.end.x + .5, 0, Q.end.y - .4), Vector3(.4, 5, .4))
	var W := Rect2(Q.position.x, Q.end.y + 1.0, Q.size.x, R.end.y - Q.end.y - 1.4); var w := _mid(W); ground(W, .030, 0, "6f9f50"); ground(Rect2(W.position.x, w.z - .7, W.size.x, 1.4), .038, 9, "cfc1a4"); ring(W, "b:picket", .9, 4, 2.0)
	for i in 6:
		for s: float in [-1.0, 1.0]: var p := Vector3(W.position.x + 4.0 + i * (W.size.x - 8.0) / 5.0, 0, w.z + s * 2.6); if absf(p.x - w.x) < 2.0: continue
		else: put(["b:bed_veg", "b:bed_bean", "b:bed_flow"][(i + int(s)) % 3], p, Vector3(0, 0, -s)); solid(p, Vector3(2.0, .5, 1.1))
	for q: Array in [["b:greenhouse", 4.0, -1.0, Vector3(2.0, 2.2, 2.6)], ["b:shed_g", -5.0, -1.0, Vector3(2.0, 2.2, 1.8)], ["b:picnic", -9.5, 1.0, Vector3(1.7, .8, 1.5)], ["b:compost", 9.0, 1.0, Vector3(1.4, .9, 1.2)]]: var p := Vector3((W.position.x if q[1] > 0 else W.end.x) + q[1], 0, w.z + q[2] * (W.size.y * .5 - 1.7)); put(q[0], p, Vector3(0, 0, -q[2])); solid(p, q[3]); soft(p, 2.6)
	for q: Array in [[.32, -1.0, .8], [.55, 1.0, 1.0], [.78, 1.0, .75], [.16, 1.0, .85]]: tree(Vector3(W.position.x + W.size.x * q[0], 0, w.z + q[1] * (W.size.y * .5 - 1.6)), q[2])
	put("s:bench", w + Vector3(0, 0, -1.9), Vector3.BACK); solid(w + Vector3(0, 0, -1.9), Vector3(1.7, .8, .6)); put("b:noticeboard", Vector3(W.end.x + .7, 0, w.z + 2.4), Vector3.RIGHT); tufts(W.grow(-.8), 40)
	spots.append([Vector3(W.position.x + 4.0, 0, w.z + 1.3), Vector3.BACK, "harvest"]); spots.append([Vector3(R.end.x - 3.2, 0, c.z + 2), Vector3.RIGHT, "smoke"]); spots.append([Vector3(L + 2.4, 0, R.position.y + 9.6), Vector3.LEFT, "talk"]); cats.append(Vector3(R.end.x - 3.0, 0, c.z - 4)); cats.append(w + Vector3(6, 0, 1))
func m_beer(R: Rect2) -> void: # pub garden
	ground(R, .024, 0, "64994e"); ring(R, "b:fence_b", 1.8, 2, 2.4); var c := _mid(R)
	for i in int(R.size.x / 4.4): for j in int(R.size.y / 5.0): var p := Vector3(R.position.x + 2.6 + i * 4.4, 0, R.position.y + 3.0 + j * 5.0); put("b:picnic" if (i + j) % 3 else "b:patio", p); solid(p, Vector3(1.7, .8, 1.5)); if (i * 3 + j) % 4 == 0: spots.append([p + Vector3(0, 0, 1.5), Vector3.FORWARD, "talk"])
	put("b:kegs", c + Vector3(R.size.x * .5 - 1.2, 0, R.size.y * .5 - 1.2)); put("s:marquee", c); _green_bits(R, 5)
func m_boats(R: Rect2) -> void:
	ground(R, .024, 4, "97938c"); var n := int(R.size.x / 3.4)
	for i in n: for s: float in [-1.0, 1.0]: if r.randf() < .8: var p := Vector3(R.position.x + (i + .5) * R.size.x / n, 0, R.get_center().y + s * R.size.y * .28); put("b:boat_t" if r.randf() < .8 else "b:caravan", p, Vector3(0, 0, -s)); solid(p, Vector3(2.0, 1.4, 4.4)); soft(p, 2.8, 4.8)
	spots.append([_mid(R), Vector3.RIGHT, "use"]); cats.append(_mid(R) + Vector3(3, 0, 0))
func m_church(R: Rect2) -> void:
	ground(R, .024, 0, "5f9148"); var x := R.get_center().x; var p := Vector3(x, 0, R.position.y + 20.0); put("b:church", p, Vector3.BACK); solid(p + Vector3(0, 0, -8.5), Vector3(8.4, 9, 13)); solid(p, Vector3(4.8, 11, 4.6)); soft(p + Vector3(0, 0, -6), 13, 21)
	run(Vector3(R.position.x, 0, R.end.y - .3), Vector3(R.end.x, 0, R.end.y - .3), "b:wall_f", 1.7, [[R.size.x * .5, 2.6]]); run(Vector3(R.position.x, 0, R.position.y), Vector3(R.position.x, 0, R.end.y), "b:wall_f", 1.7); run(Vector3(R.end.x, 0, R.position.y), Vector3(R.end.x, 0, R.end.y), "b:wall_f", 1.7, [[8.0, 1.6]])
	put("b:lychgate", Vector3(x, 0, R.end.y - .9), Vector3.BACK); for s: float in [-1.0, 1.0]: solid(Vector3(x + s * 1.2, 0, R.end.y - .9), Vector3(.3, 2, 1.4))
	ground(Rect2(x - 1.0, p.z + 2.4, 2.0, R.end.y - p.z - 2.4), .034, 9, "cfc1a4"); put("b:noticeboard", Vector3(x + 3.0, 0, R.end.y + .3), Vector3.BACK)
	for i in 46:
		var g := Vector3(R.position.x + 3 + (i % 12) * (R.size.x - 6) / 11.0 + r.randf_range(-.3, .3), 0, R.position.y + 4.0 + (i / 12) * 8.6 + r.randf_range(-.3, .3))
		if absf(g.x - x) < 5.6: continue
		put(pick(["b:grave_a", "b:grave_b", "b:grave_c", "b:grave_a"]), g, Vector3.BACK, Vector3.ONE * r.randf_range(.85, 1.15), r.randf_range(-.08, .08)); solid(g, Vector3(.6, .9, .3)); if r.randf() < .3: put("b:pots", g + Vector3(.1, 0, .45), Vector3.BACK, Vector3.ONE * .6)
	for i in 7: tree(Vector3(R.position.x + 2.2 if i % 2 else R.end.x - 2.2, 0, R.position.y + 3 + i * 5.2), r.randf_range(1.0, 1.4))
	put("s:bench", Vector3(x - 3.4, 0, p.z + 6), Vector3.RIGHT); solid(Vector3(x - 3.4, 0, p.z + 6), Vector3(.6, .9, 1.7)); tufts(R.grow(-1), 60); spots.append([Vector3(x - 9, 0, R.end.y - 9.4), Vector3.FORWARD, "idle"]); cats.append(Vector3(x + 7, 0, R.end.y - 6))

# ------------------------------------------------------------------ one-off places
func _industry(rc: Rect2) -> void:
	var y := rc.position.y + 48.0; ground(Rect2(rc.position.x, y - 2, rc.size.x, rc.end.y - y - 14), .024, 4, "8a8782")
	for i in 16: var p := Vector3(rc.position.x + 5 + (i % 8) * 10.4, 0, y + 4 + (i / 8) * 9.0); var nm: String = pick(["b:skip", "b:pallets", "b:tyres", "b:kegs", "b:pallets", "b:boxes", "b:garage2", "b:boat_t", "b:tarpcar"]); put(nm, p, pick([Vector3.LEFT, Vector3.FORWARD, Vector3.BACK])); solid(p, Vector3(2.6, 1.3, 2.4) if nm in ["b:skip", "b:garage2", "b:boat_t", "b:tarpcar"] else Vector3(1.3, .9, 1.2)); soft(p, 3.0)
	run(Vector3(rc.position.x, 0, rc.position.y + 46), Vector3(rc.position.x, 0, rc.end.y), "b:rail5", 3.0, [[16.0, 5.0]]); run(Vector3(rc.end.x, 0, rc.position.y + 4), Vector3(rc.end.x, 0, rc.end.y), "b:rail5", 3.0, [[52.0, 5.0]]); run(Vector3(rc.position.x, 0, rc.end.y), Vector3(rc.end.x, 0, rc.end.y), "b:rail5", 3.0)
	for i in 3: spots.append([Vector3(rc.position.x + 14 + i * 22, 0, y + 9), Vector3.BACK, ["walk_carry", "smoke", "talk"][i]]); parks.append([Vector3(rc.position.x + 20 + i * 18, 0, y + 1), Vector3.RIGHT])
func _headland() -> void: # The Nothe: gardens, a viewpoint and a few caravans
	var R := Rect2(97, 229, 76, 98); ground(Rect2(97, 270, 76, 2.0), .03, 9, "cfc1a4"); ground(Rect2(128, 229, 2.0, 98), .032, 9, "cfc1a4"); ground(Rect2(128, 261, 24, 2.0), .032, 9, "cfc1a4")
	for i in 34: var p := inside(R, 3); if absf(p.z - 271) > 2.6 and absf(p.x - 129) > 2.6 and p.distance_to(Vector3(158, 0, 262)) > 11.0 and not (p.x < 125 and p.z > 290): tree(p, r.randf_range(.9, 1.7))
	tufts(R, 90); for i in 26: plant("shrub", inside(R, 2), r.randf_range(.7, 1.2))
	for i in 6: var p := Vector3(101 + i * 4.4, 0, 296 + (i % 2) * 14.0); put("b:caravan", p, Vector3.FORWARD, Vector3.ONE, .3); solid(p, Vector3(4.2, 2.4, 2.2), Vector3.FORWARD, .3); soft(p, 5, 3.4); put(pick(["b:patio", "b:bbq", "b:washing", "b:picnic"]), p + Vector3(0, 0, -3.6)); if i % 2: spots.append([p + Vector3(.9, 0, -2.2), Vector3.FORWARD, pick(["talk", "smoke", "phone"])])
	for i in 5: var b := Vector3(134 + i * 8.0, 0, 268.4); put("s:bench", b, Vector3.FORWARD); solid(b, Vector3(1.7, .9, .6)); put("b:picnic", Vector3(112, 0, 236 + i * 6.5))
	put("b:noticeboard", Vector3(131.4, 0, 232)); m_play(Rect2(136, 276, 30, 26)); run(Vector3(172, 0, 229), Vector3(172, 0, 327), "b:ironrail", 1.2)
func big(nm: String, p: Vector3, face := Vector3.FORWARD, turn := 0.0) -> void: T.kit.put(nm, T.out_xf(p, face) * Transform3D(Basis(Vector3.UP, turn), Vector3.ZERO)) # seen from a long way off
func _box(p: Vector3, turn: float, high := 1) -> void: ## a stack of containers
	for i in high:
		var kd: String = pick(["r", "b", "y", "g", "w", "b", "r"]); var tn: float = turn + (PI if r.randf() < .5 else 0.0); big("b:contain_" + kd, p + Vector3(0, i * 2.6, 0), Vector3.FORWARD, tn)
		if i == 0: var X := T.out_xf(p, Vector3.FORWARD) * Transform3D(Basis(Vector3.UP, tn), Vector3.ZERO); Touch.note("container", Transform3D(X.basis, X * Vector3(3.05, 0, 0))) # the end with the doors
	solid(p, Vector3(6.1, 2.6 * high, 2.5), Vector3.FORWARD, turn); soft(p, 7.6 if absf(sin(turn)) < .5 else 4.0, 4.0 if absf(sin(turn)) < .5 else 7.6)
func _docks() -> void: # ship and cranes on the quay, warehouse with loading doors, container park, contractors' row and a gate on Cutler Street
	r.seed = 2606; var W := Rect2(-292, 250, 60, 30) # the warehouse
	big("b:coaster", Vector3(-271, Town.SEA, 209.6)); big("b:dockcrane", Vector3(-283, 0, 220.4)); big("b:dockcrane", Vector3(-258, 0, 220.4)); for x in [-283.0, -258.0]: solid(Vector3(x, 0, 220.4), Vector3(7, 1.4, 1.2)); for s: float in [-1.0, 1.0]: solid(Vector3(x + s * 3.0, 0, 220.4), Vector3(.8, 3.0, 6.6))
	for z: float in [217.4, 223.4]: ground(Rect2(-312, z - .07, 80, .14), .02, 4, "4c5055") # the cranes' rails
	for i in 7: put("b:tyres", Vector3(-292 + i * 7.0, 0, 215.9))
	for x in [-286.0, -279.0, -246.0, -239.0]: big("b:dockdoor", Vector3(x, 0, W.position.y - .02), Vector3.FORWARD); Town.halo(T.c(Vector3(x, 0, 246)).l, Vector3(x - 3.05, 3.7, 249.6), 1.5, Color("ffdf9e")); T.lamps.append(Vector3(x - 3.0, 3.6, 248.6))
	for z in [257.0, 265.0, 273.0]: big("b:dockdoor", Vector3(W.end.x + .02, 0, z), Vector3.RIGHT)
	for x in [-283.0, -274.0, -250.0, -241.0]: big("b:dockdoor", Vector3(x, 0, W.end.y + .02), Vector3.BACK)
	for q in [[Vector3(-279, 0, 248.9), 0.0], [Vector3(-239, 0, 248.9), .02]]: big("b:lorry", q[0], Vector3.FORWARD, q[1]); solid(q[0] + Vector3(0, 0, -8.0), Vector3(2.6, 3.8, 16.2)); soft(q[0] + Vector3(0, 0, -6.4), 3.6, 14.0); soft(q[0] + Vector3(0, 0, -14), 3.4, 5.0) # being loaded
	put("b:stacker", Vector3(-255, 0, 243), Vector3.RIGHT); solid(Vector3(-255, 0, 243), Vector3(3, 3, 6.4), Vector3.RIGHT); soft(Vector3(-255, 0, 243), 7, 4); _box(Vector3(-250.0, 0, 236.5), .06); put("b:stacker", Vector3(-303, 0, 282), Vector3.BACK); solid(Vector3(-303, 0, 282), Vector3(3, 3, 6.4)); soft(Vector3(-303, 0, 282), 4, 7)
	for row in 3: # the container park, west of the warehouse
		for i in 4: if r.randf() < .92: _box(Vector3(-331 + i * 7.2, 0, 238 + row * 11.5), 0.0, 1 + r.randi() % 3); if r.randf() < .8: _box(Vector3(-331 + i * 7.2, 0, 240.7 + row * 11.5), 0.0, 1 + r.randi() % 2)
	for i in 6: _box(Vector3(-335.5, 0, 276 + i * 8.6), PI * .5, 1 + r.randi() % 2)
	for i in 9: if i != 4: _box(Vector3(-322 + i * 13.2, 0, 326.2), 0.0, 1 + (i * 2) % 3)
	ground(Rect2(-326, 234.0, 32.0, .14), .02, 4, "d8b24a"); ground(Rect2(-326, 270.4, 32.0, .14), .02, 4, "d8b24a"); for x in [-300.4, -222.0]: ground(Rect2(x, 228, .14, 86), .02, 4, "d8b24a")
	var y := Rect2(-296, 289, 74, 24); run(Vector3(y.position.x, 0, y.position.y), Vector3(y.end.x, 0, y.position.y), "b:chain", 1.8, [[14.0, 6.0], [52.0, 6.0]]); run(Vector3(y.end.x, 0, y.end.y), Vector3(y.position.x, 0, y.end.y), "b:chain", 1.8); run(Vector3(y.position.x, 0, y.end.y), Vector3(y.position.x, 0, y.position.y), "b:chain", 1.8); run(Vector3(y.end.x, 0, y.position.y), Vector3(y.end.x, 0, y.end.y), "b:chain", 1.8)
	ground(y, .016, 8, "8a8478"); tufts(y, 40) # the boat yard: hulls on trailers, pots, timber
	for i in 7: var p := Vector3(-290 + i * 10.2, 0, 306.5); put("b:boat_t", p, Vector3.FORWARD if i % 3 else Vector3.LEFT); solid(p, Vector3(2.4, 1.6, 4.4), Vector3.FORWARD if i % 3 else Vector3.LEFT); soft(p, 4.2)
	for i in 8: var p := Vector3(-292 + i * 9.4, 0, 294.2 if i % 2 else 299.4); if absf(p.x + 282) < 4.0 or absf(p.x + 244) < 4.0: continue; var nm: String = ["b:lobsterpots", "b:pallets", "b:workbench", "b:lobsterpots", "b:drums" if false else "b:skip", "b:crates", "b:lobsterpots", "b:logs"][i]; put(nm, p, pick([Vector3.FORWARD, Vector3.LEFT])); solid(p, Vector3(2.4, 1.1, 1.6)); soft(p, 3.4)
	for q in [[-300, 229], [-232, 229], [-306, 272], [-212, 268], [-262, 284.6], [-216, 318]]: var p := Vector3(q[0], 0, q[1]); big("b:floodmast", p); solid(p, Vector3(.5, 4, .5)); T.lamps.append(p + Vector3(0, 9.0, 0)); var g: MK = T.c(p).l; Town.halo(g, p + Vector3(0, 13.8, 0), 2.6, Color("fff0d0")); g.kind = 0
	for q in [[-296, 247.4], [-268, 248.6], [-228, 282], [-228, 231.6], [-310, 230]]: var p := Vector3(q[0], 0, q[1]); put(pick(["b:pallets", "b:crates", "b:lobsterpots", "b:pallets", "b:kegs"]), p); solid(p, Vector3(2, 1.1, 1.4)); soft(p, 3)
	run(Vector3(-205.2, 0, 236.5), Vector3(-205.2, 0, 329), "b:chain", 1.8); run(Vector3(-205.2, 0, 329), Vector3(-339, 0, 329), "b:chain", 1.8); run(Vector3(-339, 0, 329), Vector3(-339, 0, 227), "b:chain", 1.8)
	big("b:gatehut", Vector3(-208.4, 0, 237.6), Vector3.RIGHT, PI * .5); solid(Vector3(-208.4, 0, 237.6), Vector3(2.3, 2.6, 2.3)); put("b:noticeboard", Vector3(-206.4, 0, 241.0), Vector3.RIGHT)
	ground(Rect2(-222, 270, 14, 40), .02, 4, "77797c"); bays(Rect2(-221, 273, 13, 34), true, .6)
	for q in [[Vector3(-272, 0, 218.6), Vector3.FORWARD, "phone"], [Vector3(-290, 0, 227.2), Vector3.RIGHT, "walk_carry"], [Vector3(-284, 0, 248.2), Vector3.BACK, "use"], [Vector3(-244, 0, 246.2), Vector3.LEFT, "talk"], [Vector3(-245.4, 0, 246.2), Vector3.RIGHT, "talk"], [Vector3(-206.8, 0, 233.4), Vector3.RIGHT, "smoke"], [Vector3(-252, 0, 297), Vector3.BACK, "use"], [Vector3(-306, 0, 262), Vector3.LEFT, "phone"], [Vector3(-226, 0, 262), Vector3.RIGHT, "smoke"]]: spots.append(q)
func _shopbacks() -> void: # fire escapes, vents, bins and back doors along the shop rows
	for b in T.buildings:
		if b.kind != "shop": continue
		MK.rid = b.get("rid", -1); r.seed = hash(b.id * 31 + 7); var back: Vector3 = -b.out; var side := Vector3(b.out.z, 0, -b.out.x); var B: Vector3 = b.pos + back * (b.d * .5 + .02); put("b:backdoor", B + side * (b.w * .5 - 1.1), back)
		for fl in range(1, maxi(2, int((b.h - .6) / 2.9))): # flats over the shops
			var nw := maxi(1, int(b.w / 2.6))
			for q in nw: if fl > 1 or q > 0 or nw < 3: put("b:backwin_o" if r.randf() < .14 else "b:backwin", B + side * ((q + .5) / nw - .5) * (b.w - .8) + Vector3(0, .95 + fl * 2.9 + .62, 0), back, Vector3(.78, 1.05, 1))
		for q in clampi(int((b.w - 2.4) / 2.4), 1, 3): # storeroom and staff toilet windows, high up
			var gx: float = b.w * .5 - 2.9 - q * 2.4; put("b:backwin", B + side * gx + Vector3(0, 2.05, 0), back, Vector3(.62, .52, 1))
		if b.h > 8 and r.randf() < .45: put("b:escape", B - side * .2, back, Vector3(-1, 1, 1) if false else Vector3.ONE)
		elif r.randf() < .7: put("b:vent", B - side * (b.w * .5 - .8), back)
		if shut.any(func(m: Rect2): return m.grow(1.4).has_point(Vector2(B.x, B.z) + Vector2(back.x, back.z) * 1.2)): continue
		if r.randf() < .8: var p := B + back * .9 - side * r.randf_range(.2, b.w * .3); var nm: String = pick(["b:eurobin", "b:crates", "b:boxes", "b:acunit", "b:pallets", "b:binbags"]); put(nm, p, back); solid(p, Vector3(1.3, 1.0, .9), back); soft(p, 1.8)

## Things going on around town: you come across them, nobody announces them.
	MK.rid = -1

func _gardens(rc: Rect2) -> void: # Greenhill Park
	if rc.size.x < 1.0: return
	r.seed = 4417; var p := _mid(rc); var hx := rc.size.x * .5; var hz := rc.size.y * .5; var lk := p + Vector3(-22, 0, 22); var full: Array = [] # [centre, radius] already used
	var wet := func(q: Vector3, m: float) -> bool: return Vector2((q.x - lk.x) / (17.0 + m), (q.z - lk.z) / (13.0 + m)).length() < 1.0
	ring(rc.grow(-1.0), "b:hedge", .95, 4, 5.4)
	for e: Array in [[Vector3(0, 0, hz - 1), Vector3.BACK], [Vector3(0, 0, -hz + 1), Vector3.FORWARD], [Vector3(hx - 1, 0, 0), Vector3.RIGHT], [Vector3(-hx + 1, 0, 0), Vector3.LEFT]]: put("b:rosearch", p + e[0], e[1], Vector3(1.75, 1.35, 1.6)); var sd: Vector3 = (e[1] as Vector3).cross(Vector3.UP); for s: float in [-1.0, 1.0]: solid(p + e[0] + sd * s * 1.85, Vector3(.4, 2.6, .8), e[1]); put("b:topiary", p + e[0] - e[1] * 1.6 + sd * s * 2.7)
	# bandstand, with a way up from the south
	put("b:bandstand", p); soft(p, 12.0); var cv := ConvexPolygonShape3D.new(); var pts := PackedVector3Array(); for i in 8: var a := (i + .5) * TAU / 8; pts.append(Vector3(cos(a) * 5.7, 0, sin(a) * 5.7)); pts.append(Vector3(cos(a) * 4.35, .54, sin(a) * 4.35))
	cv.points = pts; var cs := CollisionShape3D.new(); cs.shape = cv; cs.position = Hill.lift(Transform3D(Basis(), p)).origin; T.sbody.add_child(cs)
	for i in 8: var a := (i + 1) * TAU / 8; if i != 1: solid(p + Vector3(cos(a), 0, sin(a)) * 3.70 + Vector3(0, .5, 0), Vector3(3.0, 1.0, .12), Vector3(cos(a), 0, sin(a)))
	spots.append([p + Vector3(.2, .54, -.6), Vector3.BACK, "guitar"]); put("b:amp", p + Vector3(1.4, .54, -.8), Vector3.BACK); for i in 4: var a := PI * .5 + (i - 1.5) * .42; var d := Vector3(cos(a), 0, sin(a)); spots.append([p + d * (7.4 + (i % 2) * .7), -d, ["listen", "idle", "listen", "phone"][i]])
	for q: Vector2 in [Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]: var b := p + Vector3(q.x * 9.2, 0, q.y * 9.2); put("b:bed_round", b); solid(b, Vector3(3.6, .5, 3.6)); full.append([b, 3.4])
	# down both walks: borders, benches facing in, lamps
	for ax in 2:
		var u := Vector3.RIGHT if ax == 0 else Vector3.BACK; var v := Vector3.BACK if ax == 0 else Vector3.RIGHT; var far: float = (hx if ax == 0 else hz) - 6.0; var i := 0; var x := 13.5
		while x < far:
			for su: float in [-1.0, 1.0]:
				for sv: float in [-1.0, 1.0]:
					var q := p + u * su * x + v * sv * 3.2; if wet.call(q, 2.6): continue
					match (i + (1 if sv > 0 else 0)) % 3:
						0: put("b:bed_long", q, v * -sv); solid(q, Vector3(4.0, .5, 1.4), v); full.append([q, 2.6])
						1:
							put("s:bench", q, v * -sv); solid(q, Vector3(1.7, .9, .6), v); full.append([q, 1.8]); if (i + int(su)) % 2 == 0: spots.append([q + v * -sv * .06, v * -sv, "sit"])
						_: put("s:lamppost", q); solid(q, Vector3(.3, 4, .3)); full.append([q, 1.2])
			x += 5.4; i += 1
	# the water: reeds and stones round the edge, a jetty, swan boats, somewhere for the ducks
	for i in 46:
		var a := i * TAU / 46; if absf(wrapf(a, -PI, PI)) < .20: continue
		var q := lk + Vector3(cos(a) * 17.1, -.02, sin(a) * 13.1); put("b:reeds" if i % 4 == 1 else "b:boulders", q, Vector3(cos(a), 0, sin(a)), Vector3.ONE * r.randf_range(.8, 1.25), r.randf_range(-.6, .6))
	put("b:jetty", lk + Vector3(15.6, 0, 0), Vector3.LEFT); for i in 3: put("b:swanboat", lk + Vector3(12.4 - (i / 2) * .6, .02, [-2.3, 2.3, 5.0][i]), Vector3.LEFT, Vector3.ONE, [.1, -.15, .5][i])
	put("b:swanboat", lk + Vector3(-5, .02, -4), Vector3(1, 0, .4).normalized()); put("b:duckhouse", lk + Vector3(-3, .02, 3.5), Vector3.RIGHT); for i in 5: put("s:swan", lk + Vector3(-8 + i * 2.6, .02, 5.4 + sin(i * 2.1) * 2.4), Vector3(sin(i * 1.9), 0, cos(i * 1.9)))
	spots.append([lk + Vector3(18.0, 0, -1.6), Vector3.LEFT, "talk"]); var ea := lk + Vector3(0, 0, -15.8); put("b:easel", ea + Vector3(0, 0, .72), Vector3.FORWARD); put("b:stool", ea + Vector3(.5, 0, -.5)); spots.append([ea, Vector3.BACK, "paint"]); full.append([ea, 2.0])
	# tea hut and tables, south-east
	var th := p + Vector3(24, 0, 20); put("b:teahut", th, Vector3.LEFT); solid(th, Vector3(3.5, 2.6, 2.6), Vector3.LEFT); soft(th, 5.5); full.append([th, 4.0]); spots.append([th + Vector3(.7, .1, .3), Vector3.LEFT, "serve"]); ground(Rect2(th.x - 11.5, th.z - 5.5, 10.0, 11.0), .033, 9, "cfc1a4"); full.append([th + Vector3(-6.5, 0, 0), 7.4]); for i in 3: spots.append([th + Vector3(-2.7 - i * .95, 0, .1 * i), Vector3.RIGHT, ["idle", "phone", "idle"][i]]) # the queue
	for i in 5: var q := th + Vector3([-8.5, -9.5, -5.5, -10.0, -6.2][i], 0, [-3.6, .2, -3.9, 3.9, 3.9][i]); put("b:cafeset", q, Vector3.FORWARD, Vector3.ONE, i * 1.3); solid(q, Vector3(.8, .75, .8)); if i % 2 == 0: var an := i * 1.3 + .4; var sd := Vector3(sin(an), 0, cos(an)); spots.append([q + sd * .72, -sd, "sit"])
	for i in 3: var q := th + Vector3(-9.0 + i * 4.6, 0, 9.4); put("b:picnic", q, Vector3.FORWARD, Vector3.ONE, .1 * i); solid(q, Vector3(1.7, .8, 1.5)); full.append([q, 2.0])
	# playground, north-east
	var pg := Rect2(p.x + 14.0, p.z - hz + 5.0, minf(26.0, hx - 18.0), minf(25.0, hz - 14.0)); m_play(pg); full.append([_mid(pg), maxf(pg.size.x, pg.size.y) * .62])
	# the big lawn, north-west: a class, a kickabout, rugs on the grass
	var y := p + Vector3(-14, 0, -15); full.append([y + Vector3(0, 0, -1), 5.2])
	for i in 6: var q := y + (Vector3(0, 0, -3.4) if i == 0 else Vector3(-3.2 + (i - 1) * 1.6, 0, .2 + ((i - 1) % 2) * 1.5)); put("b:yogamat" if i % 2 == 0 else "b:yogamat_b", q, Vector3.BACK if i == 0 else Vector3.FORWARD); spots.append([q, Vector3.BACK if i == 0 else Vector3.FORWARD, "yoga"])
	for s: float in [-1.0, 1.0]: put("b:goal", p + Vector3(-hx + 13.0, 0, -hz * .5 + s * 11.0), Vector3(0, 0, -s))
	var pt := Rect2(p.x - hx + 4.5, p.z - hz * .5 - 11.0, 17.0, 22.0); for i in 6: ground(Rect2(pt.position.x, pt.position.y + i * 3.667, 17.0, 3.667), .022, 0, "6fae52" if i % 2 else "5d9a45")
	for l: Array in [[0, 0, 17, .1], [0, 21.9, 17, .1], [0, 0, .1, 22], [16.9, 0, .1, 22], [0, 10.95, 17, .1], [4, 3.4, 9, .1], [4, 18.5, 9, .1], [4, 0, .1, 3.5], [12.9, 0, .1, 3.5], [4, 18.5, .1, 3.5], [12.9, 18.5, .1, 3.5]]: ground(Rect2(pt.position.x + l[0], pt.position.y + l[1], l[2], l[3]), .03, 2, "e9ebe4")
	for i in 8: ground(Rect2(p.x + 5.6 + i * 4.4, p.z - 2.2 - (hz - 4.0), 2.2, hz - 4.0), .012, 0, "67a64c"); ground(Rect2(p.x + 5.6 + i * 4.4, p.z + 2.2, 2.2, hz - 4.0), .012, 0, "67a64c")
	put("b:football", p + Vector3(-hx + 14.0, 0, -hz * .5 + 1.5)); full.append([p + Vector3(-hx + 13.0, 0, -hz * .5), 9.5])
	for i in 7:
		var q := Vector3.INF; for k in 30: var c := inside(rc, 6.0); if not wet.call(c, 5.0) and absf(c.x - p.x) > 5.5 and absf(c.z - p.z) > 5.5 and not full.any(func(f): return Vector2(f[0].x - c.x, f[0].z - c.z).length() < float(f[1]) + 1.8): q = c; break
		if q == Vector3.INF: continue
		var an := r.randf() * TAU; put("b:rug" if i % 2 else "b:rug_b", q, Vector3.FORWARD, Vector3.ONE, an); full.append([q, 2.2]); for s: float in [-1.0, 1.0]: var o := Vector3(sin(an + PI * .5), 0, cos(an + PI * .5)) * s; spots.append([q + o * 1.15, -o, "lounge"])
	for k in 220: # trees fill what is left
		var c := inside(rc, 3.4); if trees.size() > 0 and trees.any(func(t): return Vector2(t.x - c.x, t.z - c.z).length() < 6.4) or wet.call(c, 5.2) or absf(c.x - p.x) < 5.4 or absf(c.z - p.z) < 5.4 or Vector2(c.x - p.x, c.z - p.z).length() < 11.0 or full.any(func(f): return Vector2(f[0].x - c.x, f[0].z - c.z).length() < float(f[1]) + 1.0): continue
		tree(c, r.randf_range(1.0, 1.65)); if r.randf() < .3: tufts(Rect2(c.x - 1.4, c.z - 1.4, 2.8, 2.8), 5)
func _sand(d: float, z: float, y := 0.0) -> Vector3: var x := Town.esp(z) + d; return Vector3(x, Town.height(x, z) + y, z)
func _beach() -> void: # the front, from the station end down to the harbour
	r.seed = 7120; var sea := Vector3.RIGHT; var used := []; for o: Vector3 in T.beach: used.append([o, 2.6])
	var at := func(o: Vector3, f: Vector3, x: float, z: float) -> Vector3: return o + f.cross(Vector3.UP) * x - f * z
	for z: float in [-262.0, -184.0, -104.0, -36.0, 40.0, 112.0]: # boards down to the water, a flag at the end
		for i in 15: var q := _sand(14.0 + i * 2.0, z, .01); put("b:boardwalk", q, sea); used.append([q, 2.2])
		put("b:flags", _sand(45.0, z + 1.8), sea)
	for e: Array in [["b:helter", -14.0, 25.0, 7.0, Vector3(4.2, 9, 4.2)], ["b:puppets", 24.0, 21.0, 7.0, Vector3(1.7, 3, 1.3)], ["b:sandart", 58.0, 21.5, 4.6, Vector3(4.4, .9, 3.6)], ["b:sandart", -212.0, 22.0, 4.6, Vector3(4.4, .9, 3.6)], ["b:helter", -236.0, 26.0, 7.0, Vector3(4.2, 9, 4.2)]]:
		var o := _sand(e[2], e[1]); put(e[0], o, Vector3.LEFT if e[0] == "b:helter" else sea); solid(o, e[4], sea); used.append([o + (sea * 2.5 if e[0] == "b:puppets" else Vector3.ZERO), e[3]]); soft(o, 4.0)
		if e[0] == "b:puppets": for i in 4: var q: Vector3 = at.call(o, sea, [-1.4, .8, 1.3, -.7][i], [-2.6, -2.6, -3.5, -4.4][i]); spots.append([q, -sea, "sit"])
		elif e[0] == "b:sandart": spots.append([o + sea * 3.6 + Vector3(0, 0, .6), -sea, "listen"]); spots.append([o + sea * 3.5 + Vector3(0, 0, -.8), -sea, "phone"]); spots.append([o + Vector3(-1.4, 0, 3.2), Vector3.FORWARD, "dig"])
		else: spots.append([o + Vector3(-5.2, 0, .8), sea, "idle"]); spots.append([o + Vector3(-5.6, 0, -.6), sea, "talk"])
	for z: float in [-222.0, -142.0, -102.0, -22.0, 58.0, 118.0]: var tp := Vector3(Town.esp(z) + 10.95, 0, z); put("b:scope", tp, sea); solid(tp, Vector3(.4, 1.6, .4)) # telescopes along the rail
	for z: float in [-138.0, 90.0]: # beach cafe on its own deck
		var h := _sand(18.0, z); put("b:teahut", h, sea); solid(h, Vector3(3.5, 2.6, 2.6), sea); used.append([h, 4.5]); spots.append([h - sea * .3 + Vector3(0, .1, .7), sea, "serve"]); var dk := _sand(25.4, z, -.02); put("b:beachdeck", dk - Vector3(0, .20, 0), -sea); solid(dk, Vector3(8.0, .10, 6.0), sea); used.append([dk, 6.4]); solid(dk + sea * 3.0, Vector3(8.0, 1.1, .1), sea); for s: float in [-1.0, 1.0]: solid(dk + Vector3(0, 0, s * 4.0), Vector3(.1, 1.1, 6.0), sea)
		for i in 5: var q := dk + Vector3([-1.2, 1.4, 1.5, -1.0, .2][i], .10, [-2.6, -2.2, 2.4, 2.6, 0][i]); put("b:cafeset", q, Vector3.FORWARD, Vector3.ONE, i * 1.7); solid(q, Vector3(.8, .75, .8)); if i < 4: var an := i * 1.7 + .4; var sd := Vector3(sin(an), 0, cos(an)); spots.append([q + sd * .72, -sd, "sit"])
	for z: float in [-160.0, 130.0]: var o := _sand(31.0, z); put("b:volley", o); used.append([o, 9.0]); for s: float in [-1.0, 1.0]: solid(o + Vector3(s * 4.3, 0, 0), Vector3(.15, 2.4, .15)); spots.append([o + Vector3(1.5, 0, 9.0), Vector3.FORWARD, "talk"])
	for z: float in [-120.0, -78.0, 12.0, 74.0]: var o := _sand(41.0, z); put("b:kayaks", o, sea); used.append([o, 3.6]); solid(o, Vector3(3.8, .4, 3.0), sea); var b := _sand(42.0, z + 6.0); put("s:dinghy", b, sea.rotated(Vector3.UP, .3)); used.append([b, 3.0]); solid(b, Vector3(1.5, .8, 3.0), sea)
	for i in 4: var o := _sand(20.0 + (i % 2) * 4.2, -4.0 + (i / 2) * 4.2); put("b:trampoline", o); solid(o, Vector3(2.6, .8, 2.6)); used.append([o, 2.8])
	for i in 70: if r.randf() < .8: put("b:wrack", _sand(48.6 + sin(i * .7) * .8, -340.0 + i * 7.1, .02), sea, Vector3.ONE, PI * .5 * 0 + r.randf_range(-.2, .2))
	var z := -338.0
	while z < 150.0:
		for row in 4:
			var o := _sand([18.0, 25.5, 33.0, 40.5][row] + r.randf_range(-1.6, 1.6), z + r.randf_range(-1.6, 1.6)); if absf(o.z + 60.0) < 10.0 or r.randf() > .84 or used.any(func(u): return Vector2(u[0].x - o.x, u[0].z - o.z).length() < float(u[1]) + 1.9): continue
			var k := r.randi() % 6; if k == 5: put("b:sandfort", o, sea, Vector3.ONE, r.randf() * TAU); used.append([o, 1.6]); T.beach.append(o); continue
			var f := sea.rotated(Vector3.UP, r.randf_range(-.35, .35)); put("b:camp_" + "abcde"[k], o, f); used.append([o, 2.6]); T.beach.append(o); if k in [0, 1, 3]: soft(at.call(o, f, [-2.0, 0.0, 0, -2.4][k], .5), 2.4)
			var seats: Array = [[[-1.0, .35], [.2, .3]], [[-.55, .02], [.55, .12]], [[-.4, -.8], [.7, -.7]], [[-1.7, .3], [-.6, .4], [.5, .5]], [[-.5, .4], [.55, .5]]][k]
			for st in seats: if r.randf() < .62: spots.append([at.call(o, f, st[0], st[1]), f, "sit" if k == 1 else "lounge"])
		z += 6.6
func _scenes() -> void:
	_gardens(T.park_rc); _beach()
	r.seed = 991; var g := _mid(mids[Vector2i(3, 0)]) + Vector3((mids[Vector2i(3, 0)] as Rect2).size.x * .25, 0, -(mids[Vector2i(3, 0)] as Rect2).size.y * .24) # Maureen's yoga class on the green
	for i in 5: var p := g + (Vector3(0, 0, -2.6) if i == 0 else Vector3(-1.65 + ((i - 1) % 2) * 1.3 + (i - 1) / 2 * 1.3 - .3, 0, .2 + ((i - 1) % 2) * 1.7)); put("b:yogamat" if i % 2 == 0 else "b:yogamat_b", p, Vector3.BACK if i == 0 else Vector3.FORWARD); spots.append([p, Vector3.BACK if i == 0 else Vector3.FORWARD, "yoga"])
	for z: float in [-172.0, -96.0, -18.0, 58.0, 122.0]: # combing the beach, and painting it
		var p := Vector3.ZERO; var best := -1.0
		for q in 40: # the emptiest strip of sand nearby
			var zz := z + r.randf_range(-22, 22); var cd := Vector3(Town.esp(zz) + r.randf_range(20, 40), 0, zz); var gap := 99.0
			for o: Vector3 in T.beach: gap = minf(gap, Vector2((o.x - cd.x) * 1.0, maxf(0.0, absf(o.z - cd.z) - 11.0)).length())
			if gap > best: best = gap; p = cd
		p.y = Town.height(p.x, p.z); spots.append([p, Vector3(.25, 0, 1 if r.randf() < .5 else -1).normalized(), "detect"])
	for z: float in [-206.0, -30.0, 92.0]: var p := Vector3(Town.esp(z) + 7.4, 0, z); put("b:easel", p + Vector3(.72, 0, 0), Vector3.LEFT); put("b:stool", p + Vector3(-.5, 0, .5)); spots.append([p, Vector3.RIGHT, "paint"])
	for i in 7: var x := Town.esp(-60) + 26.0 + i * 12.5; var s := 1.0 if i % 2 else -1.0; var p := Vector3(x, 0.0, -60.0 + s * 4.35); put("b:tackle", p + Vector3(-.8, 0, -s * .2)); spots.append([p, Vector3(0, 0, s), "fish"])
	for x: float in [-96.0, -58.0, 38.0, 84.0]: var s := 1.0 if x < 0 else -1.0; var p := Vector3(x, 0, 164.3 if s > 0 else 215.7); put("b:tackle", p + Vector3(.8, 0, 0)); spots.append([p, Vector3(0, 0, s), "fish"])
	for e: Array in [[Vector3(-1.2, 0, 34.0), Vector3.BACK], [_mid(mids[Vector2i(3, 2)]) + Vector3(5.0, 0, -5.0), Vector3.FORWARD]]: # buskers and who stops for them
		var p: Vector3 = e[0]; var f: Vector3 = e[1]; put("b:amp", p + f.cross(Vector3.UP) * .9 - f * .2, f); spots.append([p, f, "guitar"]); for i in 3: var a := (i - 1) * .55; var d := f.rotated(Vector3.UP, a); spots.append([p + d * r.randf_range(3.0, 3.6), -d, ["listen", "idle", "phone"][i]])
	var sp := Vector3(1.4, 0, 98.0); put("b:soapbox", sp, Vector3.LEFT); spots.append([sp + Vector3(0, .30, 0), Vector3.LEFT, "preach"]); spots.append([sp + Vector3(-2.6, 0, .5), Vector3.RIGHT, "listen"]) # somebody has seen the plates
	for z: float in [14.0]: var p := Vector3(Town.esp(z) + 7.2, 0, z); put("b:radio", p + Vector3(1.6, 0, .4), Vector3.LEFT); for i in 4: spots.append([p + Vector3(.33 if i % 2 else -.33, 0, (i / 2) * 1.9 - .95), Vector3.LEFT if i % 2 else Vector3.RIGHT, "waltz"]) # tea dance by the clock
	for l in [Vector2i(0, 1), Vector2i(1, 2)]: # men looking at a hole
		var c: Vector3 = _mid(mids[l]) + Vector3(-5.0, 0, 3.0); put("b:roadworks", c); solid(c + Vector3(0, 0, -1.0), Vector3(2.1, 1.0, .3)); spots.append([c + Vector3(-.4, 0, 1.2), Vector3.FORWARD, "dig"]); spots.append([c + Vector3(-1.7, 0, .6), Vector3.RIGHT, "idle"]); spots.append([c + Vector3(-1.6, 0, 1.8), Vector3(1, 0, -.6).normalized(), "phone"])

# ------------------------------------------------------------------ streaming
func tick(dt: float, p: Vector3) -> void:
	_t -= dt; for k in _jobs.keys(): if WorkerThreadPool.is_task_completed(_jobs[k][0]): WorkerThreadPool.wait_for_task_completion(_jobs[k][0]); _show(k, _jobs[k][1].out); _jobs.erase(k); break
	if _t > 0.0: return
	_t = .15; var best = null; var bd := NEAR * NEAR
	for k in cells:
		var c: Dictionary = cells[k]; var d: float = Vector2(c.mid.x - p.x, c.mid.z - p.z).length_squared()
		if c.mi != null:
			if d > (NEAR + 34) * (NEAR + 34): c.mi.queue_free(); c.mi = null
		elif d < bd and not _jobs.has(k): bd = d; best = k
	if best != null and _jobs.size() < 2: var box := {out = []}; var l := _raws(best); var mid: Vector3 = cells[best].mid; _jobs[best] = [WorkerThreadPool.add_task(func(): box.out = _split(l, mid)), box]
func now(p: Vector3, reach := 45.0) -> void: ## build the nearest cells at once, for when you arrive somewhere
	for k in cells: if cells[k].mi == null and not _jobs.has(k) and Vector2(cells[k].mid.x - p.x, cells[k].mid.z - p.z).length() < reach: _show(k, _split(_raws(k), cells[k].mid))
func _raws(k: Vector2i) -> Array: return cells[k].list.map(func(e): return [Street.raw({s = "bits", b = "backs", r = "rail"}[e[0][0]], e[0].substr(2)), e[1]])
func _exit_tree() -> void: for k in _jobs: WorkerThreadPool.wait_for_task_completion(_jobs[k][0])
static func _split(all: Array, mid: Vector3) -> Array: return [_join(all.filter(func(e): return not e[0][6]), mid), _join(all.filter(func(e): return e[0][6]), mid)] # [solid things, leafy things]
static func _join(l: Array, mid: Vector3) -> Array:
	var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var C := PackedByteArray(); var K := PackedByteArray(); var at := PackedInt32Array()
	for e in l:
		var a: Array = e[0]; var x: Transform3D = e[1]; x.origin -= mid; at.append(V.size()); V.append_array(x * (a[0] as PackedVector3Array)); N.append_array(Transform3D(x.basis.orthonormalized(), Vector3.ZERO) * (a[1] as PackedVector3Array)); U.append_array(a[2]); C.append_array(a[3]); K.append_array(a[4])
	var I := Street.join_orders(l, at); var o := []; o.resize(Mesh.ARRAY_MAX); o[Mesh.ARRAY_VERTEX] = V; o[Mesh.ARRAY_NORMAL] = N; o[Mesh.ARRAY_TEX_UV] = U; o[Mesh.ARRAY_CUSTOM0] = C; o[Mesh.ARRAY_CUSTOM1] = K; o[Mesh.ARRAY_INDEX] = I[0]; return [o, I[1]]
func _show(k: Vector2i, two: Array) -> void:
	var m := ArrayMesh.new()
	for i in 2:
		if two[i][0][Mesh.ARRAY_INDEX].is_empty(): continue
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, two[i][0], [], two[i][1], (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)); m.surface_set_material(m.get_surface_count() - 1, Mats.named(["street", "street_leaf"][i]))
	var mi := MeshInstance3D.new(); mi.mesh = m; mi.position = cells[k].mid; mi.visibility_range_end = NEAR + 20.0; add_child(mi); cells[k].mi = mi
	var fade := []
	for i in m.get_surface_count():
		var fm: ShaderMaterial = Mats.named("street_fade" if m.surface_get_material(i) == Mats.named("street") else "street_leaf_fade").duplicate(); fm.set_shader_parameter("shown", 0.0); mi.set_surface_override_material(i, fm); fade.append(fm)
	var tw := mi.create_tween(); tw.tween_method(func(v: float): for fm in fade: fm.set_shader_parameter("shown", v), 0.0, 1.0, .7)
	tw.tween_callback(func(): for i in fade.size(): mi.set_surface_override_material(i, null))
