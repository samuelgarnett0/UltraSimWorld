class_name Plan
extends RefCounted
## Draws up a home from its number: how many rooms, who has money, which wall the telly goes on. Same number, same home, every time.
## Furniture is chosen by wealth (0 tat, 1 plain, 2 cosy, 3 smart, 4 rich) so a palace never turns up in a bedsit.
const MESH := {l_phone_u = "l_phone", l_ring = "l_jewels", l_shades = "l_jewels", l_satnav = "l_tablet", kitchen_c = "campg", clad_c = "campw", pusher10 = "pusher", bed1 = "bed_s", bed2 = "bed_d", bed3 = "bed_k", sofa = "sofa_2", sofa2 = "sofa_l", tv1 = "tv_crt", tv2 = "tv_big", console = "arcade", shelf = "shelf_bk", bath = "bath_c", plant = "plant_l", lamp = "lamp_f", rug = "rug_f", table = "table_m", kitchen = "*kitchen", kitchen_s = "*kitchen_s", kitchen_f = "*kitchen_f", kitchen_m = "*kitchen_m", kitchen2 = "*kitchen2"}
const KITS := {kitchen_f = [["fridge_o", -.81], ["k_micro", -.19], ["k_sink", .62]], kitchen_s = [["fridge_o", -.81], ["k_hob", -.19], ["k_sink", .62]], kitchen = [["fridge_o", -1.12], ["k_hob", -.49], ["k_sink", .32], ["k_unit", 1.13]], kitchen_m = [["fridge_t", -1.71], ["k_unit2", -1.07], ["k_sink", -.26], ["k_hob", .55], ["k_unit", 1.16], ["k_wash", 1.77]], kitchen2 = [["fridge_us", -1.72], ["k_unit", -.90], ["k_hob", -.29], ["k_sink", .52], ["k_unit2", 1.33], ["k_open", 1.94]]}
const SIZE := [[6.8, 6.4], [8.2, 7.0], [9.2, 7.8], [10.6, 8.6], [12.6, 9.8], [16.6, 12.4], [11.6, 10.2]]
const N := 0; const E := 1; const S := 2; const W := 3
const ROT := [0, 270, 180, 90]
const T := .07 # half a wall
## name: [poorest, richest, [fabric, fabric 2, wood, cabinets, accent, dark], living wall, bedroom wall, kitchen, bathroom, floors living/bedroom/kitchen/bathroom]   walls and floors: [pattern, colour, colour 2]
## Flat 2B: yellowed paper, bare boards that want sanding, a bathroom nobody has scrubbed since the eighties
const DAMP := [0, 0, ["6a7280", "a89a80", "7d6243", "bdb393", "8f5a48", "3e3833"], [5, "a59b7c", "918763"], [5, "98a09a", "b4b8ac"], [4, "a9a68a", "c2bd9f"], [4, "98a599", "bfc2ad"], [20, "6b5238", "000000"], [21, "6f695c", "000000"], [23, "9c937b", "746c55"], [23, "8b9a94", "66776f"]]
const PAL := [
	[0, 0, ["6a7280", "b9ab90", "a5804f", "cfc6b2", "c9694a", "4a4038"], [5, "b9ae94", "d9cfb8"], [5, "a3adb0", "c9cfcc"], [4, "c4bda2", "dcd8c4"], [4, "a9b8b4", "dfe2da"], [23, "a58f70", "8a7456"], [21, "7a7468", "000000"], [23, "b7ad95", "8d8570"], [23, "9fb0ae", "72858a"]],
	[0, 0, ["7a5548", "8c9a94", "9a7348", "d8d2bf", "4f86a0", "3e3833"], [5, "c2a98c", "dcc8ab"], [2, "c9b79a", "a08058"], [4, "b9c0b2", "e4e2d4"], [8, "d8d6c8", "cfd6d2"], [21, "8a6f5a", "000000"], [21, "6f7a80", "000000"], [22, "d4cdb9", "8f9a92"], [23, "b9b3a0", "8a9290"]],
	[0, 1, ["4f6f8a", "c9bfa8", "b0844f", "dfe2de", "e0a94a", "4a4038"], [0, "a9bfc9", "000000"], [0, "c4ccd0", "000000"], [4, "b4c6cc", "e9ebe4"], [4, "a4bdc6", "eceee8"], [20, "a87e52", "000000"], [21, "7d8a94", "000000"], [22, "d9dcd6", "9fb0b6"], [22, "e2e5e0", "8fa6ae"]],
	[1, 2, ["3f7280", "e0d2b4", "b98a56", "cfdcd8", "e08a5a", "4a3a30"], [0, "d9cdb6", "000000"], [2, "d4dcd8", "86a6a4"], [4, "d6ddd4", "f0efe6"], [4, "a9c6c8", "f0f1ea"], [20, "b58a5a", "000000"], [21, "a89c8a", "000000"], [22, "e6e2d6", "7f9a9c"], [22, "e6e8e2", "6f959c"]],
	[1, 2, ["6f5a80", "dcd0c0", "a87a4a", "e6e1d6", "4fa0a8", "40342c"], [1, "cbbfcf", "bdb0c4"], [2, "ddd2dc", "9a80a4"], [0, "e2d8c4", "000000"], [8, "e4e0e6", "cfd6de"], [21, "8f8494", "000000"], [21, "a79ab0", "000000"], [23, "cfc4b0", "a4937a"], [22, "ece8ec", "a893b0"]],
	[1, 3, ["2f4f6f", "d9dfe2", "c09a66", "f0f1ee", "e0b04a", "2f3238"], [0, "b9cfd9", "000000"], [0, "dfe6e8", "000000"], [4, "c9dbe0", "f3f4ef"], [8, "d9e8ec", "bcd8e0"], [20, "c49a68", "000000"], [21, "b4bcc0", "000000"], [22, "eceeea", "5f7f94"], [22, "f0f2ee", "5a8296"]],
	[2, 2, ["8a5a3a", "e4d0a4", "9a6a3c", "8fa58a", "c9603c", "3a2a20"], [7, "d9a860", "b56a34"], [2, "e4d4a8", "8f9a5a"], [4, "d9c088", "e8dcb8"], [8, "b8c090", "9fae7a"], [27, "8a4a30", "c98a4a"], [21, "a8844f", "000000"], [23, "c9a468", "8a6438"], [22, "e4dcc0", "8f9a62"]],
	[2, 3, ["4a7a5a", "e2dac4", "a87c4c", "3f5f58", "d98a6a", "33302a"], [3, "9ab4a4", "000000"], [2, "e2e0d0", "7a9a7a"], [4, "dcdccc", "f1efe4"], [3, "a4bcb4", "000000"], [20, "9a7046", "000000"], [21, "b8b09c", "000000"], [22, "e4e0d0", "4f6f62"], [22, "e9e8dc", "5a7f72"]],
	[2, 3, ["9fb2ba", "7a90a0", "d0b088", "eef0ee", "2f6f8f", "5a6068"], [0, "e6e8e4", "000000"], [0, "c4d6dc", "000000"], [4, "e4e9e8", "f6f7f3"], [8, "eef2f1", "e2ecee"], [20, "d2b48a", "000000"], [20, "cdb08a", "000000"], [25, "e4e6e4", "b4bcc0"], [25, "e9ecec", "a9b8be"]],
	[2, 3, ["2c3a52", "c9a07a", "7a5232", "2f4a5f", "d9694a", "1f2024"], [3, "3f6478", "000000"], [0, "8fa6b4", "000000"], [4, "5a7888", "e9ece8"], [3, "4f7888", "000000"], [24, "9a6c42", "000000"], [21, "8a96a0", "000000"], [22, "dfe2e0", "3a4a58"], [22, "e6e9e8", "2f4454"]],
	[3, 4, ["d8d2c6", "5f7f94", "6f4a30", "e9ebea", "b8923f", "2b2624"], [6, "cbd8dc", "000000"], [6, "dfe0da", "000000"], [0, "e4e6e2", "000000"], [8, "eef0ee", "dfe7e8"], [24, "a87a4c", "000000"], [21, "cfcabd", "000000"], [25, "eceeec", "a4b0b6"], [25, "eef0f0", "98a8b0"]],
	[4, 4, ["2f5068", "d9c9a4", "5a3a26", "23384a", "c0a060", "1d1b1a"], [6, "35566a", "000000"], [6, "5a7a8c", "000000"], [6, "c9d4d6", "000000"], [8, "dfe8ea", "c4d8de"], [24, "7a5030", "000000"], [21, "9aa8b0", "000000"], [25, "e6e9e9", "8fa2ac"], [25, "eef1f1", "7f98a4"]],
	[4, 4, ["6a2f3c", "e0d0ac", "4a2c1e", "e4ddcc", "b8923f", "1d1614"], [3, "6a3038", "000000"], [1, "c9b48c", "bda67a"], [6, "ded8c8", "000000"], [8, "e9e4d6", "d8d0bc"], [27, "5a2228", "b8923f"], [21, "8f6a5a", "000000"], [22, "efeade", "2f2a28"], [25, "f0ece2", "b09a78"]],
	[3, 4, ["3a3f4a", "9fd0dc", "8a8f98", "1f242c", "4ac0cf", "15171c"], [10, "4a545f", "000000"], [0, "56626e", "000000"], [0, "3a444f", "000000"], [8, "39434d", "4c5a66"], [26, "8f979d", "000000"], [21, "59626c", "000000"], [25, "4a525a", "7f8d96"], [25, "3f4750", "8fa0aa"]]]
static var box := {}

static func box_has(k: String) -> bool: bb(k); return box.has(mesh_of(k))
static func mesh_of(k: String) -> String: return MESH.get(k, k)
## How far a piece reaches, as [left, right, height, front, back] with its back to +z
static func bb(k: String) -> Array:
	if box.is_empty(): box = JSON.parse_string(FileAccess.get_file_as_string("res://assets/street/rooms.box.json"))
	var m := mesh_of(k)
	if m[0] == "*":
		if not box.has(m):
			var o := [9.0, -9.0, 0.0, 9.0, -9.0]
			for p in KITS[m.substr(1)]: var q: Array = box[p[0]]; o = [minf(o[0], q[0] + p[1]), maxf(o[1], q[1] + p[1]), maxf(o[2], q[2]), minf(o[3], q[3]), maxf(o[4], q[4])]
			box[m] = o
		return box[m]
	return box.get(m, [-.5, .5, 1.0, -.5, .5])
static func xf(x: float, z: float, rot: float, y := 0.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, deg_to_rad(rot + 180.0)), Vector3(x, y, z))
static func rect_of(k: String, x: float, z: float, rot: float) -> Rect2:
	var b := bb(k); var t := xf(x, z, rot); var a := t * Vector3(b[0], 0, b[3]); var r := Rect2(a.x, a.z, 0, 0)
	for c in [Vector3(b[1], 0, b[3]), Vector3(b[0], 0, b[4]), Vector3(b[1], 0, b[4])]: var q: Vector3 = t * c; r = r.expand(Vector2(q.x, q.z))
	return r
static func foot(k: String) -> Vector2: var b := bb(k); return Vector2(b[1] - b[0], b[4] - b[3])
static func flat(k: String) -> bool: return bb(k)[2] < .16 or mesh_of(k) in ["lamp_c", "chand", "pendant", "striplight"]

var size := Vector2(7, 6); var rooms := []; var doors := []; var lay := []; var hang := []; var win := []; var pal := {}; var cls := 1; var bad := false
var r := RandomNumberGenerator.new(); var folk := ""; var like := ""; var like2 := ""; var fussy := true

const INNS := ["inn", "lodge", "suite"] # rooms by the night: a bed, a desk, a telly, a bathroom, and nothing of anybody's
static func home(tier: int, id: int, who := "") -> Plan:
	if id == -3: var c := Plan.new(); c._camper(); return c
	var best: Plan = null
	for go in 40:
		var p := Plan.new(); p._home(tier, id, who, go)
		if not p._whole(): continue
		if p._walkable() or (p._mend() and p._whole()): return p
		if best == null: best = p
	if best == null: best = Plan.new(); best._home(tier, id, who, 0)
	best._clear(); return best
## Flat 2B as he found it: a mattress on the boards, a dead telly on a crate, a kitchenette and not much else. The furnished studio lives on in other people's bedsits.
static func bare() -> Array:
	var o := []
	for it in home(0, -2).lay:
		var k: String = it[0]; var need: String = DB.FURN[k][4] if DB.FURN.has(k) else ""
		if need == "energy": o.append(["bed_mat", it[1], it[2], it[3]])
		elif need == "fun" and k.begins_with("tv"): o.append(["tv1", it[1], it[2], it[3]])
		elif k == "kitchen_s": o.append(["kitchen_f", it[1], it[2], it[3]]) # no cooker: a microwave, a toaster and an old fridge freezer
		elif need in ["cook", "hygiene"] or k in ["toilet", "loo", "wc", "basin", "boxes", "lamp_c", "heap", "rubbish", "plant_x"]: o.append(it.duplicate())
	return o
## The back of a camper van: one thin room, a bed across the end, a sink, a hob and a table that is also everything else
func _camper() -> void:
	r.seed = 77; cls = 1; like = "stars"; like2 = "books"; size = Vector2(5.2, 2.7); var P: Array = PAL[0]
	for q in PAL: if q[0] <= 1 and q[1] >= 1: P = q
	pal = {c = P[2], living = [0, "eee2c9", "000000"], bed = P[4], kitchen = P[5], bath = P[6], f_living = [20, "b5834e", "000000"], f_bed = P[8], f_kitchen = P[9], f_bath = P[10]}
	rooms = [_room("studio", Rect2(-2.6, -1.35, 5.2, 2.7))]; var R: Dictionary = rooms[0]; R.ext = [true, true, true, true]; R.used.append(Rect2(-.6, .35, 1.2, 1.0)); R.hi[S].append([-.8, .8]); R.gaps[S].append([-.62, .62])
	lay = [["clad_c", -2.53, 0.0, 90], ["bed2", -1.44, -.22, 90], ["kitchen_c", .30, -1.03, 0], ["sofa", 2.08, .02, 270], ["rug_r", .55, .15, 0]]; win.append([0, N, "window_b", -1.62]); win.append([0, E, "window_b", .0]); pic(R, "hooks", [S], -1.5)
func _whole() -> bool: # somewhere to sleep, wash, cook and sit about
	var n := {}
	for it in lay: if DB.FURN.has(it[0]): n[DB.FURN[it[0]][4]] = 1
	if folk in INNS: return n.has("energy") and n.has("hygiene")
	return n.has("energy") and n.has("cook") and n.has("hygiene") and n.has("fun")

func _home(tier: int, id: int, who: String, go: int) -> void:
	folk = who; fussy = go < 16; r.seed = hash([id, tier, 41]); cls = [[0, 0, 1], [0, 1, 1], [1, 2, 2], [2, 2, 3], [3, 3, 4], [4, 4, 4], [3, 4, 3]][tier][r.randi() % 3]
	if id == -2: cls = 0
	if who == "posh": cls = mini(4, cls + 1)
	if who in INNS: cls = {inn = 1 + int(r.randf() < .5), lodge = 1, suite = 3}[who]
	var ls: Array = FANCY.get(who, LIKES.keys()); like = ls[r.randi() % ls.size()]; like2 = LIKES.keys()[r.randi() % LIKES.size()]
	if id == -2: like = "stars"; like2 = "books"
	var ok := []
	for q in PAL: if cls >= q[0] and cls <= q[1]: ok.append(q)
	var P: Array = ok[r.randi() % ok.size()] if id != -2 else DAMP; pal = {c = P[2], living = P[3], bed = P[4], kitchen = P[5], bath = P[6], f_living = P[7], f_bed = P[8], f_kitchen = P[9], f_bath = P[10]}
	size = Vector2(snappedf(SIZE[tier][0] + r.randf_range(-.4, .6), .1), snappedf(SIZE[tier][1] + r.randf_range(-.3, .4), .1)); var flip := r.randf() < .5
	if id == -2: size = Vector2(7.4, 6.6); flip = false
	if who in INNS: size = Vector2(6.0, 5.2) if who != "suite" else Vector2(7.2, 6.0)
	r.seed = hash([id, tier, 41, go]); var hw := size.x * .5; var hd := size.y * .5
	var back := []; var front := [] # [kind, share]
	match tier:
		0: pass
		1: back = [["bed", 3.4], ["bath", 2.0], ["kitchen", 3.0]]; front = [["living", 1.0]]
		2: back = [["bed", 3.5], ["bath", 2.2], ["kitchen", 3.5]]; front = [["living", 5.8], ["study", 3.0]] if r.randf() < .6 else [["living", 1.0]]
		3: back = [["bed", 3.7], ["bath", 2.4], ["kitchen", 4.5]]; front = [["living", 6.6], ["bed2", 3.7]]
		4, 6: back = [["bed", 4.3], ["bath", 2.7], ["kitchen", 5.4]]; front = [["study", 3.1], ["living", 6.2], ["bed2", 3.2]]
		5: back = [["bed", 5.0], ["bath", 3.0], ["dining", 4.3], ["kitchen", 4.6]]; front = [["games", 4.6], ["living", 7.2], ["music", 4.6]]
	if tier == 0:
		var bw := 2.0; var bd := 2.25; var x0 := (hw - bw) if not flip else -hw; rooms = [_room("studio", Rect2(-hw, -hd, size.x, size.y)), _room("bath", Rect2(x0, -hd, bw, bd))]; rooms[0].hole = rooms[1].r; rooms[0].used.append(rooms[1].r.grow(T))
		var t := x0 + (.72 if not flip else bw - .72); rooms[1].gaps[S].append([t - .5, t + .5]); rooms[1].hi[S].append([t - .62, t + .62]); rooms[1].used.append(Rect2(t - .55, -hd + bd - 1.0, 1.1, 1.0)); rooms[0].used.append(Rect2(t - .55, -hd + bd, 1.1, 1.0)); doors.append({a = 1, b = 1, v = false, t = t, at = -hd + bd, side = S, own = true})
	else:
		if flip: back.reverse(); front.reverse()
		var bd := snappedf(size.y * (.46 if tier < 5 else .47), .05); var x := -hw; var tot := 0.0
		for q in back: tot += q[1]
		for q in back: var ww: float = size.x * q[1] / tot; rooms.append(_room(q[0], Rect2(x, -hd, ww, bd))); x += ww
		var nb := rooms.size(); x = -hw; tot = 0.0
		for q in front: tot += q[1]
		for q in front: var ww: float = size.x * q[1] / tot; rooms.append(_room(q[0], Rect2(x, -hd + bd, ww, size.y - bd))); x += ww
		var li := nb
		for i in range(nb, rooms.size()): if rooms[i].k == "living": li = i
		var lr: Rect2 = rooms[li].r
		for i in nb: # every back room opens onto the front of the house, the living room if it can
			var br: Rect2 = rooms[i].r; var to := li; var a := maxf(br.position.x, lr.position.x); var b := minf(br.end.x, lr.end.x)
			if b - a < 1.4:
				for j in range(nb, rooms.size()): var q: Rect2 = rooms[j].r; var a2 := maxf(br.position.x, q.position.x); var b2 := minf(br.end.x, q.end.x); if b2 - a2 > b - a: a = a2; b = b2; to = j
			_door(to, i, N, lerpf(a + .72, b - .72, [.0, 1.0, .5][r.randi() % 3] if b - a > 1.5 else .5), lr.position.y)
		for j in range(nb, rooms.size()):
			if j == li: continue
			var q: Rect2 = rooms[j].r; var left := q.position.x < lr.position.x; _door(li, j, W if left else E, lerpf(q.position.y + .8, q.end.y - .8, r.randf_range(.0, .22)), q.end.x if left else q.position.x)
	for R in rooms: R.ext = [absf(R.r.position.y + hd) < .01, absf(R.r.end.x - hw) < .01, absf(R.r.end.y - hd) < .01, absf(R.r.position.x + hw) < .01]
	for R in rooms: if R.k in ["living", "studio"]: R.used.append(Rect2(-.8, hd - 1.9, 1.6, 1.9)); R.hi[S].append([-.8, .8]); R.gaps[S].append([-.62, .62]) # the front door, and room to come in
	for R in rooms: call("_r_" + (R.k if not (who in INNS and R.k == "studio") else "inn"), R)
	if fussy and not who in INNS: for R in rooms: _lived(R, go) # an awkward shape of a flat goes without
	for R in rooms: _finish(R)

func _room(k: String, q: Rect2) -> Dictionary: return {k = k, r = q, used = [], hi = [[], [], [], []], gaps = [[], [], [], []], ext = [false, false, false, false], hole = null}
func _door(a: int, b: int, side: int, t: float, at: float) -> void: # a doorway in a's wall on that side, leading to b
	var o := (side + 2) % 4; rooms[a].gaps[side].append([t - .5, t + .5]); rooms[b].gaps[o].append([t - .5, t + .5]); rooms[a].hi[side].append([t - .62, t + .62]); rooms[b].hi[o].append([t - .62, t + .62])
	var v := side == E or side == W; doors.append({a = a, b = b, v = v, t = t, at = at, side = side})
	for q in [[a, side], [b, o]]:
		var s: int = q[1]; var zn := Rect2(t - .55, at if s == N else at - 1.0, 1.1, 1.0) if not v else Rect2(at if s == W else at - 1.0, t - .55, 1.0, 1.1); rooms[q[0]].used.append(zn)

func _span(R: Dictionary, s: int) -> Vector2: var q: Rect2 = R.r; return Vector2(q.position.x, q.end.x) if s == N or s == S else Vector2(q.position.y, q.end.y)
func _hits(l: Array, a: float, b: float) -> bool:
	for q in l: if a < q[1] and b > q[0]: return true
	return false
func _free(R: Dictionary, q: Rect2, grow := 0.0) -> bool:
	if not (R.r as Rect2).grow(-T + .012).encloses(q): return false
	var g := q.grow(grow - .004)
	for u in R.used: if u.intersects(g): return false
	return true
## Stand something against a wall. pref: "mid", "end" or "" ; clear: floor to keep in front
func put(R: Dictionary, k: String, sides: Array, pref := "", clear := .25, near = null) -> Dictionary:
	var b := bb(k); var L: float = b[1] - b[0]; var bs := -1e9; var best := {}
	var shy: bool = fussy and b[2] > 1.25 and sides.size() > 1 and not DB.FURN.get(k, ["", 0, 0, 0, ""])[4] in ["energy", "cook", "hygiene"]
	for i in sides.size():
		if shy and sides[i] == S: continue # nothing tall along the front, where it would only show its back
		var s: int = sides[i]; var sp := _span(R, s); var q0 := rect_of(k, 0, 0, ROT[s]); var t := sp.x + L * .5 + T + .02; var mid := (sp.x + sp.y) * .5
		while t <= sp.y - L * .5 - T - .015:
			var v := s == E or s == W; var q := Rect2(q0); var rr: Rect2 = R.r
			if v: q.position = Vector2(rr.position.x + T + .015 if s == W else rr.end.x - T - .015 - q0.size.x, t - q0.size.y * .5)
			else: q.position = Vector2(t - q0.size.x * .5, rr.position.y + T + .015 if s == N else rr.end.y - T - .015 - q0.size.y)
			var tall: bool = b[2] > 1.05
			if not (tall and _hits(R.hi[s], t - L * .5, t + L * .5)) and _free(R, q):
				var f := Rect2(q); var ok := true
				if clear > 0: f = _front(q, s, clear); ok = _free(R, f)
				if ok:
					var sc := -i * 1.4 + r.randf() * .5 + (0.0 if pref == "" else (-absf(t - mid) if pref == "mid" else absf(t - mid)) * 1.1)
					if near != null: sc -= q.get_center().distance_to(near) * 1.5
					if sc > bs: bs = sc; best = {k = k, x = q.position.x - q0.position.x, z = q.position.y - q0.position.y, rot = ROT[s], q = q, s = s, t = t}
			t += .12
	if not best.is_empty(): _add(R, best)
	return best
func _front(q: Rect2, s: int, d: float) -> Rect2: return [Rect2(q.position.x, q.end.y, q.size.x, d), Rect2(q.position.x - d, q.position.y, d, q.size.y), Rect2(q.position.x, q.position.y - d, q.size.x, d), Rect2(q.end.x, q.position.y, d, q.size.y)][s]
func _add(R: Dictionary, e: Dictionary) -> void:
	lay.append([e.k, snappedf(e.x, .01), snappedf(e.z, .01), int(e.rot)])
	if not flat(e.k): R.used.append(e.q)
	if e.has("s") and bb(e.k)[2] > 1.05: var L: float = foot(e.k).x * .5; R.hi[e.s].append([e.t - L, e.t + L])
	if e.has("s") and bb(e.k)[2] > .95 and bb(e.k)[2] <= 1.05: R.hi[e.s].append([e.t - .01, e.t + .01])
## Put something down away from the walls, at a spot if it is free
func at(R: Dictionary, k: String, c: Vector2, rot: int, grow := 0.0) -> Dictionary:
	var q0 := rect_of(k, 0, 0, rot); var q := Rect2(c - q0.size * .5, q0.size)
	if not flat(k) and not _free(R, q, grow): return {}
	if flat(k) and not (R.r as Rect2).grow(-T).encloses(q): return {}
	var e := {k = k, x = q.position.x - q0.position.x, z = q.position.y - q0.position.y, rot = rot, q = q}; _add(R, e); return e
## The roomiest place on the floor
func mid(R: Dictionary, k: String, rots: Array, gap := .5) -> Dictionary:
	var bs := -1.0; var bc := Vector2.ZERO; var br := 0; var rr: Rect2 = R.r
	for rot in rots:
		var h := rect_of(k, 0, 0, rot).size; var x := rr.position.x + h.x * .5 + .3
		while x < rr.end.x - h.x * .5 - .3:
			var z := rr.position.y + h.y * .5 + .3
			while z < rr.end.y - h.y * .5 - .3:
				var q := Rect2(Vector2(x, z) - h * .5, h)
				if _free(R, q, gap * .6):
					var sc := 9.0 - q.get_center().distance_to(rr.get_center())
					for u in R.used: var dx := maxf(maxf(u.position.x - q.end.x, q.position.x - u.end.x), maxf(u.position.y - q.end.y, q.position.y - u.end.y)); sc += minf(0.0, dx - gap) * 4.0
					if sc > bs: bs = sc; bc = Vector2(x, z); br = rot
				z += .2
			x += .2
	return at(R, k, bc, br) if bs > 0 else {}
func pic(R: Dictionary, k: String, sides: Array, near = null) -> bool:
	var L: float = foot(k).x; var bs := -1e9; var bt := 0.0; var b := -1
	for i in sides.size():
		var s: int = sides[i]; var sp := _span(R, s); var t := sp.x + L * .5 + .25
		if R.hole != null and s in [N, E if (R.hole as Rect2).end.x > size.x * .5 - .1 else W]: continue
		while t < sp.y - L * .5 - .25:
			if not _hits(R.hi[s], t - L * .5 - .12, t + L * .5 + .12):
				var sc := -i * .5 + r.randf() * .8
				if near != null: sc -= absf(t - near) * 2.0
				if sc > bs: bs = sc; bt = t; b = s
			t += .15
	if b < 0: return false
	hang.append([rooms.find(R), b, k, bt]); R.hi[b].append([bt - L * .5, bt + L * .5]); return true
func glass(R: Dictionary, k := "", many := 1) -> void:
	if k == "": k = (["window", "window_b"] if cls < 4 else ["window_f"])[r.randi() % (2 if cls < 4 else 1)]
	if R.k == "bath": k = "window_b"
	var L := 1.42 if k != "window_f" else 1.75
	for s in [N, W, E]:
		if many <= 0: return
		if not R.ext[s]: continue
		var sp := _span(R, s)
		if R.hole != null:
			var ho: Rect2 = R.hole; var hr: bool = ho.end.x > size.x * .5 - .1
			if s == N: sp = Vector2(sp.x, ho.position.x) if hr else Vector2(ho.end.x, sp.y)
			elif (s == E) == hr: sp.x = ho.end.y
		var n := maxi(1, int((sp.y - sp.x) / 3.4)); n = mini(n, many)
		for i in n:
			var t := lerpf(sp.x, sp.y, (i + .5) / n); var ok := false
			for d in [0.0, .3, -.3, .6, -.6, .9, -.9]:
				if not ok and t + d - L * .5 > sp.x + .2 and t + d + L * .5 < sp.y - .2 and not _hits(R.hi[s], t + d - L * .5 - .1, t + d + L * .5 + .1): ok = true; t += d
			if ok: win.append([rooms.find(R), s, k, t]); R.hi[s].append([t - L * .5 - .22, t + L * .5 + .22]); many -= 1
func one(a: Array) -> String: return a[r.randi() % a.size()]
func chance(p: float) -> bool: return r.randf() < p

# ---------------------------------------------------------------- the rooms
func _telly(R: Dictionary, sides: Array) -> void: # telly, sofa facing it, something to put your feet on
	var tk: String = [["tv1"], ["tv1", "tv_unit"], ["tv_unit"], ["tv_unit", "tv2"], ["tv2"]][cls][r.randi() % [1, 2, 1, 2, 1][cls]]; var tv := {}; var so := {}; var n := Vector2.ZERO; var c := Vector2.ZERO
	var ways := []
	for q in [tk, "tv_unit", "tv1"] if cls > 0 else [tk]: for s in sides + [N, W, E, S]: ways.append([q, s])
	for way in ways:
		var s: int = way[1]; if not so.is_empty(): break
		var was := [lay.size(), R.used.size(), R.hi[s].duplicate()]; tv = put(R, way[0], [s], "mid", 1.3)
		if tv.is_empty(): continue
		n = [Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1), Vector2(1, 0)][s]; c = tv.q.get_center(); var back := (int(tv.rot) + 180) % 360
		for k in [["sofa_tat"], ["sofa", "sofa_tat"], ["sofa_3", "sofa"], ["sofa2", "sofa_3", "sofa"], ["sofa_ch", "sofa2", "sofa_3"]][cls]:
			for sd in [0.0, .3, -.3, .6, -.6, .9, -.9]: for d in [2.9, 2.6, 3.2, 2.3, 3.6, 2.0]: if so.is_empty(): so = at(R, k, c + n * d + Vector2(-n.y, n.x) * sd, back, .02)
		if so.is_empty(): lay.resize(was[0]); R.used.resize(was[1]); R.hi[s] = was[2]
	if so.is_empty(): put(R, tk, [W, E, N, S], "", .6); so = put(R, "sofa" if cls > 0 else "sofa_tat", [S, W, E, N], "mid", .5); return
	var sn: Vector2 = [Vector2(0, 1), Vector2(1, 0), Vector2(0, -1), Vector2(-1, 0)][int(so.rot) / 90]; var gap := absf((so.q.get_center() - c).dot(n)); var m: Vector2 = so.q.get_center() + sn * minf(1.25, gap * .48); var turn := int(so.rot)
	at(R, [["rug_r"], ["rug_r", "rug"], ["rug", "rug_r"], ["rug", "rug_s"], ["rug", "rug_s"]][cls][r.randi() % [1, 2, 2, 2, 2][cls]], m, turn)
	if so.k != "sofa2": at(R, [["coffee_c"], ["coffee_w", "coffee_c"], ["coffee_w"], ["coffee_g", "coffee_w"], ["coffee_g"]][cls][r.randi() % [1, 2, 1, 2, 1][cls]], m, turn, .02)
	if cls > 0 or chance(.4): # a chair at the end, turned in
		var sd := Vector2(-sn.y, sn.x) * (1 if chance(.5) else -1); var ak: String = [["bean"], ["arm", "bean"], ["arm", "arm_w"], ["arm_w", "arm"], ["arm_w"]][cls][r.randi() % [1, 2, 2, 2, 1][cls]]
		for q in [sd, -sd]: var rt := int(round(rad_to_deg(atan2(-q.x, -q.y)) / 90.0)) * 90; if not at(R, ak, m + q * 1.55, (rt + 360) % 360, .03).is_empty(): break
	put(R, ["lamp", "lamp", "lamp", "lamp_a", "lamp_a"][cls], [N, W, E, S], "", 0, so.q.get_center() + Vector2(-sn.y, sn.x) * 1.5)
	if cls > 0 and fussy: for q in [1.0, -1.0]: if chance(.7) and not at(R, "sidet", so.q.get_center() + Vector2(-sn.y, sn.x) * q * (foot(so.k).x * .5 + .30), turn).is_empty(): break
	if fussy and (like == "games" or cls == 0): at(R, "pizza", so.q.get_center() + sn * 1.0 + Vector2(-sn.y, sn.x) * (.95 if chance(.5) else -.95), turn)
func _shelves(R: Dictionary, n: int) -> void:
	var o: Array = [["drawers_t", "boxes"], ["shelf_cu", "shelf", "drawers_t"], ["shelf", "cabinet_g", "sideboard", "shelf_cu"], ["shelf", "sideboard", "shelf_cu"], ["shelf", "cabinet_g", "sideboard"]][cls].duplicate(); if folk == "pensioner" and cls > 0: o = ["cabinet_g", "sideboard", "shelf"]
	for i in n:
		if o.is_empty(): return
		var k: String = o[r.randi() % o.size()]; o.erase(k); put(R, k, [W, E, N, S], "", .5)
func _green(R: Dictionary, n: int) -> void: for i in n: put(R, one([["plant_x"], ["plant_m", "plant_x"], ["plant", "plant_m"], ["plant", "plant_m"], ["plant"]][cls]), [N, E, W, S], "end", 0)
func _art(R: Dictionary, n: int) -> void: for i in n: pic(R, one([["poster_a", "poster_b"], ["poster_a", "pic_sea", "pic_3"], ["pic_3", "pic_sea", "clock"], ["pic_abs", "pic_3", "pic_sea"], ["pic_por", "pic_abs", "pic_sea"]][cls]), [N, E, W, S])
func _r_living(R: Dictionary) -> void:
	var fr: String = ["", "fire_t" if chance(.3) else "", one(["fire_t", "fire_s", "fire_s"]) if chance(.7) else "", "fire_s" if chance(.4) else "", "fire_m"][cls]; var big: bool = R.r.size.x > 5.4
	var o := [W, E] if chance(.5) else [E, W]
	_telly(R, ([N] + o) if not big or chance(.4) else (o + [N]))
	if fr != "" and big: put(R, fr, [o[1], o[0], N], "mid", .9)
	glass(R, "", 3); _shelves(R, 1 + int(R.r.get_area() / 20.0)); put(R, "shoes", [S], "", 0, Vector2(1.4, size.y * .5)); pic(R, "hooks", [S], 1.5)
	var toys := ["guitar", "record", "tank", "plant_m"]
	if folk == "pensioner": toys = ["piano", "clock_", "tank"]
	elif cls >= 3: toys = ["piano", "record", "tank"]
	elif cls == 0: toys = ["boxes", "heap", "rubbish", "guitar"]
	for i in 1 + int(big): var t := one(toys); if t != "clock_" : put(R, t, [N, W, E, S], "", .3)
	pic(R, "clock" if chance(.5) or folk == "pensioner" else "pic_3", [N, W, E]); pic(R, "radiator", [N, E, W]); _green(R, 1 + int(cls > 1) + int(big)); _art(R, 2 + int(big))
	at(R, "chand" if cls == 4 else "lamp_c", R.r.get_center(), 0)
func _r_studio(R: Dictionary) -> void:
	var hr: bool = (R.hole as Rect2).end.x > size.x * .5 - .1; var far := W if hr else E; var by := E if hr else W
	if put(R, "kitchen", [by, S], "mid", .8).is_empty(): put(R, "kitchen_s", [by, S, far], "", .6)
	put(R, one(["bed1", "bed1", "bed_mat"]) if folk != "home" else "bed1", [N, far], "end", .3); glass(R, "window" if folk == "home" else "", 2); _telly(R, [N, far, S])
	put(R, "drawers_t" if chance(.6) else "rail", [far, N, S], "", .4); put(R, "boxes", [S, far, by], "end", 0); mid(R, "table_s", [0, 90], .35); put(R, one(["heap", "rubbish"]), [S, far, N], "", 0); put(R, "guitar" if chance(.5) else "bike_x", [S, far], "end", 0); put(R, "shoes", [S], "", 0); put(R, "plant_x", [N, far], "end", 0)
	pic(R, "poster_a", [far, N, S]); pic(R, "poster_b", [far, N, S]); pic(R, "clock", [by, S]); pic(R, "hooks", [S], -1.5); pic(R, "radiator", [far, S]); at(R, "lamp_c", R.r.get_center(), 0)
func _bed(R: Dictionary, k: String) -> void:
	glass(R, "", 1); var sd := []
	for s in [N, W, E, S]: if R.gaps[s].is_empty(): sd.append(s)
	var b := put(R, k, sd, "mid", .5)
	if b.is_empty(): b = put(R, "bed1", [N, W, E, S], "end", .2)
	if b.is_empty(): return
	if cls > 0: for i in 1 + int(cls > 1): put(R, "lamp_n", [b.s], "", 0, b.q.get_center())
	if not k in ["bed1", "bed_mat"]: at(R, "rug_s" if cls > 1 else "rug_r", b.q.get_center() + [Vector2(0, 1.0), Vector2(-1, 0), Vector2(0, -1.0), Vector2(1, 0)][b.s], int(b.rot))
func _r_bed(R: Dictionary) -> void:
	_bed(R, [["bed1", "bed_mat"], ["bed2", "bed2"], ["bed2", "bed_iron"], ["bed3", "bed2"], ["bed_four", "bed3"]][cls][r.randi() % 2] if folk != "pensioner" else ("bed_iron" if cls < 4 else "bed_four")); put(R, [["rail"], ["wardrobe", "rail"], ["wardrobe"], ["wardrobe_b", "wardrobe"], ["wardrobe_b"]][cls][r.randi() % [1, 2, 1, 2, 1][cls]], [W, E, N, S], "end", .6); put(R, "drawers" if cls > 0 else "drawers_t", [E, W, N, S], "", .5)
	if folk == "student" or chance(.3): put(R, "desk", [W, E, N, S], "", .3)
	if cls < 2: put(R, "heap", [S, W, E], "", 0)
	if cls == 4: put(R, "arm_w", [W, E, S], "end", .3)
	pic(R, "mirror", [W, E, S]); _green(R, 1); _art(R, 2); pic(R, "radiator", [W, E, N]); at(R, "lamp_c", R.r.get_center(), 0)
func _r_bed2(R: Dictionary) -> void:
	_bed(R, "bed1" if chance(.7) else "bed2"); put(R, one(["desk", "desk_pc", "desk"]), [W, E, N, S], "", .4); put(R, "shelf_cu" if chance(.6) else "wardrobe", [E, W, N, S], "", .4); put(R, one(["guitar", "bean", "weights", "bike_x", "laundry"]), [S, W, E, N], "", .1); pic(R, "poster_a", [N, W, E, S]); pic(R, "poster_b", [W, E, N, S]); pic(R, "radiator", [N, E, W]); at(R, "lamp_c", R.r.get_center(), 0)
func _r_inn(R: Dictionary) -> void: ## made up by somebody with four more to do before twelve
	var fine := folk == "suite"; var b := put(R, "bed3" if fine and chance(.4) else "bed2", [N, E, W], "mid", .6); if b.is_empty(): b = put(R, "bed1", [N, E, W, S], "", .4)
	if not b.is_empty(): var q: Vector2 = b.q.get_center(); var v: Vector2 = [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP][b.s]; var back: Vector2 = [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT][b.s]; for s: float in [-1.0, 1.0]: at(R, "sidet", q + v * s * (absf(v.dot(b.q.size)) * .5 + .30) + back * (absf(back.dot(b.q.size)) * .5 - .32), int(b.rot), .0)
	put(R, "tv2" if fine else "tv1", [W, E, N], "", .5); put(R, "desk", [E, W], "", .5); put(R, "wardrobe", [N, W, E], "end", .5); if fine: put(R, "sofa_ch", [W, E], "", .3); put(R, "table_s", [E, W], "", .3)
	put(R, "radiator", [W, E, N], "", 0); glass(R, "window", 2); glass(R, "", 1); pic(R, "pic_sea", [N, W, E]); pic(R, "pic_3" if fine else "mirror", [W, E, N]); if folk == "inn": put(R, "plant_s", [E, W, N], "end", 0); pic(R, "photos", [E, W])
	if fine: mid(R, "rug", [0, 90], 0)
	at(R, "pendant" if fine else "lamp_c", R.r.get_center(), 0)
func _r_bath(R: Dictionary) -> void:
	var big: bool = R.r.size.x > 2.3
	put(R, "bath" if cls >= 3 and big else ("bath_p" if big and chance(.65) else "shower"), [N, W, E], "end", .3); put(R, "vanity" if cls >= 3 and big else "basin", [W, E, N, S], "", .4); put(R, "toilet", [N, E, W, S], "", .35)
	if big and cls >= 3: put(R, "shower", [E, W, N], "end", .2)
	glass(R, "window_b", 1); put(R, "towels", [E, W, S, N], "", 0); put(R, "laundry", [S, E, W], "end", 0); put(R, "plant_s", [N, E, W], "end", 0)
func _r_kitchen(R: Dictionary) -> void:
	var wide: float = maxf(R.r.size.x, R.r.size.y); var k := "kitchen2" if cls >= 3 and wide > 4.8 else ("kitchen_m" if wide > 4.4 and cls > 0 else "kitchen"); var sd := []
	for s in [N, W, E]: if R.gaps[s].is_empty(): sd.append(s)
	var a := put(R, k, sd, "mid" if chance(.5) else "end", .9)
	if a.is_empty(): a = put(R, "kitchen", [N, W, E, S], "", .7)
	if a.is_empty(): a = put(R, "kitchen_s", [N, W, E, S], "", .5)
	if cls >= 3 and R.r.size.y > 4.2 and not a.is_empty(): var n: Vector2 = [Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1), Vector2(1, 0)][a.s]; at(R, "island", a.q.get_center() + n * 2.15, int(a.rot), .05)
	else: if mid(R, "table" if R.r.get_area() > 15 else "table_s", [0, 90], .55).is_empty(): mid(R, "table_s", [0, 90], .3)
	glass(R, "window_b", 2); _green(R, 1); pic(R, "clock", [W, E, N, S]); _art(R, 1); put(R, one(["laundry", "dogbed", "boxes"]), [S, E, W], "end", 0); at(R, "pendant" if cls >= 3 else "lamp_c", R.r.get_center(), 0)
func _r_study(R: Dictionary) -> void:
	put(R, "desk_pc" if chance(.5) and folk != "pensioner" else "desk", [N, W, E, S], "mid", .5); glass(R, "", 1); put(R, "shelf", [W, E, N, S], "", .4); put(R, "shelf" if cls > 1 else "shelf_cu", [E, W, N, S], "", .4); put(R, one([["bean"], ["arm"], ["arm_w", "bike_x"], ["arm_w", "safe"], ["arm_w", "safe"]][cls]), [S, W, E], "end", .2); at(R, "rug_r", R.r.get_center(), 0); _green(R, 1); _art(R, 2); pic(R, "radiator", [N, E, W]); at(R, "lamp_c", R.r.get_center(), 0)
func _r_dining(R: Dictionary) -> void: mid(R, "table_l", [0, 90], .5); put(R, "cabinet_g", [W, E, N], "mid", .2); glass(R, "", 2); put(R, "sideboard", [N, E, W, S], "mid", .2); _green(R, 2); pic(R, "pic_por", [E, W, N, S]); pic(R, "pic_por", [W, E, S]); at(R, "chand", R.r.get_center(), 0)
func _r_games(R: Dictionary) -> void: mid(R, "pool", [0, 90], .7); put(R, "console", [W, E, N], "end", .4); glass(R, "", 2); put(R, "record", [W, E, S], "", .3); put(R, "sofa_ch", [S, W, E, N], "mid", .4); put(R, "safe", [S, E, W], "end", .2); _art(R, 3); _green(R, 1); at(R, "lamp_c", R.r.get_center(), 0)
func _r_music(R: Dictionary) -> void: put(R, "piano", [N, W, E], "mid", 1.0); glass(R, "", 2); put(R, "weights" if chance(.4) else "sofa_ch", [E, W, S], "mid", .4); put(R, "guitar", [N, W, E], "end", 0); put(R, "shelf", [S, W, E], "", .4); put(R, "shelf", [S, W, E], "", .4); at(R, "rug", R.r.get_center(), 0); _art(R, 3); _green(R, 2); at(R, "chand", R.r.get_center(), 0)
# ---------------------------------------------------------------- the people who live here
## What somebody is into: [things on the floor as [piece, poorest, richest]], [things left lying about], [things on the walls]
const LIKES := {
	music = [[["guitar", 0, 4], ["record", 0, 4], ["synth", 0, 3], ["drumkit", 1, 3], ["piano", 2, 4], ["guitar", 0, 2]], ["c_radio", "c_ash"], ["poster_a", "poster_b"]],
	stars = [[["telesc", 0, 4], ["bookp", 0, 3], ["globe", 2, 4], ["ladders", 1, 3]], ["books_s", "c_lamp"], ["pic_abs", "poster_a"]],
	paint = [[["easel", 0, 4], ["vasel", 1, 4], ["easel", 0, 4], ["ladders", 1, 4]], ["vase", "c_mugs"], ["gall", "pic_3"]],
	sew = [[["sewing", 0, 4], ["ironb", 0, 3], ["trunk", 1, 4], ["rail", 0, 3]], ["c_mugs", "vase"], ["bunt", "gall"]],
	games = [[["pinball", 1, 4], ["bean", 0, 3], ["console", 2, 4], ["gb_tide", 1, 4], ["gb_pip", 0, 3], ["pizza", 0, 2], ["shelf_cu", 0, 3]], ["c_pad", "c_pad"], ["poster_a", "poster_b"]],
	lizard = [[["terr", 0, 4], ["plant_m", 0, 4], ["tank", 0, 4]], ["c_lamp", "vase"], ["hplant", "pic_3"]],
	cats = [[["catt", 0, 4], ["pouffe", 0, 4], ["dogbed", 0, 4], ["catt", 2, 4]], ["photos", "c_mugs"], ["gall", "hplant"]],
	fit = [[["weights", 0, 4], ["bike_x", 0, 3], ["dumbr", 2, 4], ["mats_y", 1, 4]], ["c_mugs", "c_fruit"], ["trophy", "poster_b"]],
	sea = [[["shipc", 1, 4], ["telesc", 1, 4], ["buoys", 0, 2], ["globe", 2, 4], ["trunk", 0, 4]], ["c_radio", "candles"], ["pic_sea", "w_x_tides"]],
	books = [[["bookp", 0, 4], ["ladders", 0, 4], ["shelf", 0, 4], ["bookp", 0, 3], ["globe", 2, 4]], ["books_s", "c_lamp"], ["shelfw", "shelfw"]],
	drink = [[["drinkst", 1, 4], ["winer", 1, 4], ["rubbish", 0, 0], ["crates_b", 0, 1], ["juke", 2, 4]], ["c_wine", "bottles"], ["darts", "neonfish"]],
	old = [[["gclock", 1, 4], ["dresser", 0, 4], ["armour", 2, 4], ["trunk", 0, 4], ["bust", 3, 4]], ["photos", "c_radio"], ["pic_por", "gall"]],
	jigsaw = [[["jigsaw", 0, 4], ["sidet", 0, 4], ["ladders", 0, 3]], ["c_mugs", "c_radio"], ["gall", "clock"]],
	green = [[["plant", 0, 4], ["plant_m", 0, 4], ["ladders", 0, 4], ["vasel", 1, 4], ["plant", 1, 4]], ["vase", "c_fruit"], ["hplant", "hplant"]]}
const FANCY := {pensioner = ["sew", "jigsaw", "old", "sea", "cats", "paint", "green"], student = ["games", "music", "fit", "stars", "lizard", "books"], grafter = ["fit", "music", "drink", "games", "sea"], tired = ["books", "drink", "cats", "sew", "green"], hard = ["fit", "lizard", "games", "drink"], odd = ["stars", "old", "lizard", "paint"], posh = ["old", "drink", "paint", "music", "books"], copper = ["fit", "sea", "books", "jigsaw"]}
## Signs of life, room by room: [piece, poorest home, richest home]. A caravan gets the cone and the pizza boxes, a mansion the armour.
const LIVED := {
	living = [["pizza", 0, 1], ["airer", 0, 2], ["cone", 0, 0], ["crates_b", 0, 0], ["pouffe", 1, 3], ["hallt", 2, 4], ["coats", 1, 4], ["umb", 2, 4], ["ladders", 1, 3], ["trunk", 1, 3], ["hoover", 0, 2], ["drinkst", 3, 4], ["vasel", 2, 4], ["bust", 4, 4], ["gclock", 3, 4], ["bookp", 1, 3], ["sidet", 1, 4], ["binp", 0, 1], ["dogbed", 0, 4]],
	bed = [["dressing", 1, 4], ["trunk", 1, 4], ["lbasket", 0, 3], ["pouffe", 2, 4], ["bookp", 0, 3], ["airer", 0, 1], ["ladders", 1, 3], ["vasel", 3, 4], ["heap", 0, 2], ["binp", 0, 2]],
	bed2 = [["lbasket", 0, 3], ["bookp", 0, 4], ["pouffe", 1, 4], ["pizza", 0, 2], ["trunk", 1, 4], ["dressing", 1, 4], ["boxes", 0, 2], ["ladders", 1, 3], ["heap", 0, 2], ["ironb", 1, 3]],
	kitchen = [["binp", 0, 4], ["dresser", 1, 4], ["winer", 2, 4], ["ironb", 0, 2], ["hoover", 0, 3], ["airer", 0, 1], ["dogbed", 0, 4], ["ladders", 1, 3], ["crates_b", 0, 0]],
	study = [["globe", 2, 4], ["bookp", 0, 4], ["boxes", 0, 2], ["ladders", 1, 3], ["binp", 0, 4], ["sidet", 1, 4], ["gclock", 4, 4], ["shipc", 3, 4]],
	dining = [["winer", 3, 4], ["drinkst", 3, 4], ["vasel", 3, 4], ["bust", 4, 4], ["gclock", 4, 4], ["dresser", 3, 4]],
	games = [["pinball", 3, 4], ["juke", 3, 4], ["drinkst", 3, 4], ["winer", 3, 4], ["sidet", 3, 4]],
	music = [["drumkit", 3, 4], ["synth", 3, 4], ["bust", 4, 4], ["record", 3, 4], ["arm_w", 3, 4], ["vasel", 3, 4], ["globe", 3, 4]],
	bath = [["lbasket", 0, 3], ["binp", 2, 4], ["vasel", 4, 4]]}
const SPACE := ["drumkit", "jigsaw", "easel", "telesc", "pinball", "weights", "mats_y"] # better out in the room than up against a wall
func _some(l: Array) -> Array: # the ones that suit the money, in no order
	var o := []
	for q in l: if cls >= q[1] and cls <= q[2]: o.append(q[0])
	for i in range(o.size() - 1, 0, -1): var j := r.randi() % (i + 1); var t: String = o[i]; o[i] = o[j]; o[j] = t
	return o
func _has(R: Dictionary, k: String) -> bool: # one of those in here already?
	for e in lay: if e[0] == k and (R.r as Rect2).has_point(Vector2(e[1], e[2])): return true
	return false
func _lived(R: Dictionary, go: int) -> void:
	var a: float = R.r.get_area() - ((R.hole as Rect2).get_area() if R.hole != null else 0.0); var ease := maxf(0.0, 1.0 - go * .035); var home_: bool = R.k in ["living", "studio"]; var key: String = "living" if R.k == "studio" else R.k
	if home_ or (R.k == "music" and like == "music") or (R.k == "bed2" and chance(.6)): # what they are into takes pride of place
		var want := 1 + int(a > 18.0) + int(a > 30.0); var mine: Array = _some(LIKES[like][0]) if home_ else _some(LIKES[like2][0])
		for k in mine:
			if want <= 0: break
			if _has(R, k) and not k in ["plant", "plant_m"]: continue
			if k in SPACE and a > 14.0 and not mid(R, k, [0, 90, 180, 270], .45 * ease).is_empty(): want -= 1; continue
			if not put(R, k, [W, E, N, S], "", .3).is_empty(): want -= 1
	if home_ and a > 24.0 and chance(ease): _nook(R)
	var n := int(a / (6.5 if cls > 0 else 5.0) * (.6 + .4 * ease)); n = clampi(n, 1, 6 if home_ else 3)
	if R.k == "bath": n = int(a > 5.0) + int(cls > 0)
	for k in _some(LIVED.get(key, [])):
		if n <= 0: break
		if _has(R, k): continue
		var c := .3 if bb(k)[2] > .7 else .0
		if not put(R, k, [W, E, N, S], "end" if k in ["binp", "umb", "coats", "vasel", "hoover", "cone", "lbasket"] else "", c).is_empty(): n -= 1
	var pics: Array = LIKES[like][2] if home_ else (LIKES[like2][2] if R.k in ["bed2", "study"] else [])
	for k in pics: if chance(.75): pic(R, k, [N, W, E, S])
	if R.k == "bed" and (folk == "student" or cls == 1 and chance(.4)): pic(R, "fairy", [N, W, E])
	if R.k == "kitchen": pic(R, "w_x_cal", [E, W, N, S]); if chance(.4): pic(R, "hplant", [N, W, E])
	if R.k == "bath" and chance(.4): pic(R, "pic_sea", [E, W, S])
func _nook(R: Dictionary) -> void: # a second place to sit where there's room for one
	var kind := one(["read", "eat", "read"] if cls > 0 else ["eat"])
	if kind == "eat":
		var t := mid(R, "table" if cls > 1 else "table_s", [0, 90], .6)
		if not t.is_empty(): at(R, "rug" if cls > 1 else "rug_r", t.q.get_center(), int(t.rot))
	else:
		var ak: String = ["bean", "arm", "arm", "arm_w", "arm_w"][cls]; var ch := mid(R, ak, [0, 90, 180, 270], 1.0)
		if ch.is_empty(): return
		var c: Vector2 = ch.q.get_center(); var f := Vector2(sin(deg_to_rad(ch.rot)), cos(deg_to_rad(ch.rot))); var sd := Vector2(-f.y, f.x); at(R, "rug_s" if cls > 1 else "rug_r", c + f * .7, int(ch.rot))
		for q in [sd, -sd]: if not at(R, one(["sidet", "sidet", "bookp"]), c + q * .78, int(ch.rot), .0).is_empty(): break
		at(R, "pouffe", c + f * 1.15, int(ch.rot), .0)
## Where things get left: [across, height, along] on each piece; loot has first pick of the other end
const LEFT := {drawers = [[.30, .835, .02], [-.28, .835, .02]], drawers_t = [[-.08, 1.115, .02]], sideboard = [[-.55, .765, .0], [.0, .765, .04]], coffee_w = [[.32, .44, .06]], coffee_g = [[-.36, .405, -.14]], coffee_c = [[-.05, .375, .10]], table_s = [[.18, .775, .14]], island = [[-.05, .955, .18]], piano = [[.42, 1.28, .12]], fire_m = [[-.32, 1.22, .02]], trunk = [], record = [[-.24, .69, .06]]}
const LEAVE := [["c_ash", "c_post", "c_mugs", "c_pad", "c_mag"], ["c_mugs", "c_post", "c_mag", "photos", "c_lamp", "c_radio"], ["c_mugs", "c_mag", "photos", "books_s", "vase", "c_lamp", "candles"], ["vase", "books_s", "c_lamp", "candles", "photos", "c_wine", "c_mag"], ["vase", "candles", "c_lamp", "c_wine", "photos", "books_s"]]
func clutter(l: Array) -> Array: # [piece, where] for everything left on top of something
	var o := []; var g := RandomNumberGenerator.new(); g.seed = hash([like, cls, size]); var pool: Array = LEAVE[cls].duplicate(); if LIKES.has(like): pool += LIKES[like][1] + LIKES[like][1]
	if folk == "pensioner": pool += ["photos", "c_mugs", "c_radio"]; pool.erase("c_ash")
	var last := ""
	for e in l:
		for q in LEFT.get(e[0], []):
			if g.randf() > .86: continue
			var k: String = pool[g.randi() % pool.size()]; if k == last: k = pool[g.randi() % pool.size()]
			if e[0] in ["table_s", "table"] and g.randf() < .5: k = "c_plate" if e[0] == "table_s" and cls < 4 else "vase"
			var w := bb(k); if e[0] in ["coffee_c", "drawers_t", "fire_m"] and w[1] - w[0] > .36: k = "c_mugs" if cls < 3 else "candles"
			last = k; o.append([k, xf(e[1], e[2], e[3]) * Transform3D(Basis(Vector3.UP, g.randf_range(-.3, .3)), Vector3(q[0], q[1], q[2]))])
	return o
func _finish(R: Dictionary) -> void: if win.all(func(q): return rooms[q[0]] != R) and R.k != "bath": glass(R, "", 1)

# ---------------------------------------------------------------- can you get about?
var girth := .27
## Measured with his elbows out: whatever shuts a room off is carried out of it
func ease() -> void:
	girth = .33
	if not _walkable() and not _mend(): _clear()
var solid: Array[Rect2] = [] # things built into a place that nobody walks through
func _walkable(l := []) -> bool:
	if l.is_empty(): l = lay
	var c := .2; var nx := int(ceil(size.x / c)); var nz := int(ceil(size.y / c)); var g := PackedByteArray(); g.resize(nx * nz); var o := -size * .5; var rad := girth
	var mark := func(q: Rect2) -> void:
		for z in range(maxi(0, int((q.position.y - o.y) / c)), mini(nz, int(ceil((q.end.y - o.y) / c)))):
			for x in range(maxi(0, int((q.position.x - o.x) / c)), mini(nx, int(ceil((q.end.x - o.x) / c)))): if q.has_point(o + Vector2(x + .5, z + .5) * c): g[z * nx + x] = 1
	for e in l: if not flat(e[0]): mark.call(rect_of(e[0], e[1], e[2], e[3]).grow(rad))
	for q in solid: mark.call(q.grow(rad))
	for R in rooms:
		for s in 4:
			if R.ext[s] or R.k == "studio": continue
			var sp := _span(R, s); var cuts: Array = R.gaps[s].duplicate(); cuts.sort(); var a := sp.x
			for q in cuts + [[sp.y, sp.y]]: var w := Vector2(a, q[0]); a = q[1]; if w.y - w.x > .05: mark.call((Rect2(w.x, (R.r.position.y if s == N else R.r.end.y) - .1, w.y - w.x, .2) if s in [N, S] else Rect2((R.r.position.x if s == W else R.r.end.x) - .1, w.x, .2, w.y - w.x)).grow(rad - (.03 if girth < .28 else .0)))
	mark.call(Rect2(o.x, o.y, rad, size.y)); mark.call(Rect2(-o.x - rad, o.y, rad, size.y)); mark.call(Rect2(o.x, o.y, size.x, rad)); mark.call(Rect2(o.x, -o.y - rad, size.x, rad))
	var st := int((size.y - 1.2) / c) * nx + int(size.x * .5 / c); var todo := PackedInt32Array([st]); g[st] = 2; var i := 0
	while i < todo.size():
		var q := todo[i]; i += 1; var x := q % nx; var z := q / nx
		for d in [[1, 0], [-1, 0], [0, 1], [0, -1]]: var ax: int = x + d[0]; var az: int = z + d[1]; if ax >= 0 and az >= 0 and ax < nx and az < nz and g[az * nx + ax] == 0: g[az * nx + ax] = 2; todo.append(az * nx + ax)
	reach = g; gx = nx
	for R in rooms: # a decent share of every room has to be reachable
		var n := 0; var rr: Rect2 = R.r
		if rr.position.y >= o.y - .01: for z in range(int((rr.position.y - o.y) / c), mini(nz, int((rr.end.y - o.y) / c))): for x in range(int((rr.position.x - o.x) / c), mini(nx, int((rr.end.x - o.x) / c))): if g[z * nx + x] == 2: n += 1
		if rr.position.y < o.y - .01: continue # behind the shop
		if n * c * c < minf(1.1, rr.get_area() * .12): stuck = rooms.find(R); return false
	return true
var reach := PackedByteArray(); var gx := 0; var stuck := 0
func _spare(e: Array) -> bool: return not flat(e[0]) and not (DB.FURN.get(e[0], ["", 0, 0, 0, ""])[4] as String) in ["energy", "cook", "hygiene"] and not e[0] in ["toilet", "basin", "vanity"]
func _mend() -> bool: # one thing is usually in the way: find it and leave it out
	for go in 4:
		var room := stuck; var c := []
		for i in range(lay.size() - 1, -1, -1): if _spare(lay[i]) and (rooms[room].r as Rect2).has_point(rect_of(lay[i][0], lay[i][1], lay[i][2], lay[i][3]).get_center()): c.append(i)
		if c.is_empty(): return false
		for i in c:
			var l := lay.duplicate(); l.remove_at(i)
			if _walkable(l): lay = l; return true
			if stuck != room: lay = l; break
			if i == c[-1]: lay.remove_at(c[0])
	return _walkable()
func can_stand(p: Vector2) -> bool: var c := .2; var x := int((p.x + size.x * .5) / c); var z := int((p.y + size.y * .5) / c); var i := z * gx + x; return x >= 0 and x < gx and i >= 0 and i < reach.size() and reach[i] == 2
func _clear() -> void: # nothing worked: carry things out until it does
	var i := lay.size() - 1
	while i >= 0 and not _walkable():
		if not flat(lay[i][0]) and (DB.FURN.get(lay[i][0], ["", 0, 0, 0, ""])[4] as String) not in ["energy", "cook", "hygiene"]: lay.remove_at(i)
		i -= 1
