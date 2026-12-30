class_name Bags
extends RefCounted
## What people have slung about them: rucksacks, messenger bags, handbags, bum bags, scarves and lanyards. Each is laid over the clothes it is worn with, so it hugs a puffer as well as a T-shirt.

const KINDS := ["pack", "messenger", "purse", "bum", "scarf", "lanyard"]
static var _done := {}

class Piece: # one skinned mesh being built
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var B := PackedInt32Array(); var W := PackedFloat32Array(); var I := PackedInt32Array()
	func put(p: Vector3, n: Vector3, slot: int, b: PackedInt32Array, w: PackedFloat32Array, ao := 1.0) -> int:
		V.append(p); N.append(n); C.append(Color(slot / 255.0, slot / 255.0, ao, slot / 255.0)); B.append_array(b); W.append_array(w); return V.size() - 1
	func quad(a: int, b: int, c: int, d: int) -> void: # wound to face the way its corners say
		var g := (V[b] - V[a]).cross(V[c] - V[a]); if g.dot(N[a] + N[b] + N[c]) > 0.0: I.append_array([a, c, b, a, d, c])
		else: I.append_array([a, b, c, a, c, d])
	func pod(at: Vector3, turn: Basis, size: Vector3, r: float, slot: int, bone: int) -> void: # a box with soft corners
		var b := PackedInt32Array([bone, 0, 0, 0]); var w := PackedFloat32Array([1, 0, 0, 0]); var h := size * .5; r = minf(r, minf(h.x, minf(h.y, h.z)) * .98); var inn := h - Vector3.ONE * r
		for ax in 3:
			for s: float in [-1.0, 1.0]:
				var id := []
				for i in 4:
					for j in 4:
						var q := Vector3(); q[ax] = s * h[ax]; var u := (ax + 1) % 3; var v := (ax + 2) % 3; q[u] = [-h[u], -inn[u], inn[u], h[u]][i]; q[v] = [-h[v], -inn[v], inn[v], h[v]][j]
						var core := q.clamp(-inn, inn); var n := (q - core).normalized(); id.append(put(at + turn * (core + n * r), turn * n, slot, b, w, .86 + .14 * n.y))
				for i in 3:
					for j in 3: quad(id[i * 4 + j], id[i * 4 + j + 1], id[i * 4 + j + 5], id[i * 4 + j + 4])
	func strap(P: Array, wide: float, thick: float, slot: int, T: Dictionary, shut := false) -> void: # P: [point, outward]
		var n := P.size(); var row := []
		for i in n:
			var a: Vector3 = P[posmod(i - 1, n) if shut else maxi(i - 1, 0)][0]; var c: Vector3 = P[(i + 1) % n if shut else mini(i + 1, n - 1)][0]; var o: Vector3 = P[i][1]; var s := (c - a).normalized().cross(o).normalized(); var p: Vector3 = P[i][0]
			var k := Bags.near(T, p); var b := (T.B as PackedInt32Array).slice(k * 4, k * 4 + 4); var w := (T.W as PackedFloat32Array).slice(k * 4, k * 4 + 4); var up := p + o * thick; var dn := p - o * .006
			row.append([put(up - s * wide * .5, o, slot, b, w), put(up + s * wide * .5, o, slot, b, w), put(up - s * wide * .5, -s, slot, b, w, .8), put(dn - s * wide * .5, -s, slot, b, w, .7), put(up + s * wide * .5, s, slot, b, w, .8), put(dn + s * wide * .5, s, slot, b, w, .7)])
		for i in (n if shut else n - 1):
			var x: Array = row[i]; var y: Array = row[(i + 1) % n]; quad(x[0], x[1], y[1], y[0]); quad(x[2], x[3], y[3], y[2]); quad(x[4], x[5], y[5], y[4])
	func rope(P: Array, r: float, slot: int, T: Dictionary, shut := false) -> void: # P: points
		var n := P.size(); var row := []
		for i in n:
			var a: Vector3 = P[posmod(i - 1, n) if shut else maxi(i - 1, 0)]; var c: Vector3 = P[(i + 1) % n if shut else mini(i + 1, n - 1)]; var t := (c - a).normalized(); var u := t.cross(Vector3.UP if absf(t.y) < .8 else Vector3.RIGHT).normalized(); var v := t.cross(u); var k := Bags.near(T, P[i]); var b := (T.B as PackedInt32Array).slice(k * 4, k * 4 + 4); var w := (T.W as PackedFloat32Array).slice(k * 4, k * 4 + 4); var id := []
			for q in 8: var d := u * cos(q * TAU / 8) + v * sin(q * TAU / 8); id.append(put(P[i] + d * r * (1.0 + .10 * sin(q * 5.0 + i * 2.1)), d, slot, b, w, .80 + .20 * d.y))
			row.append(id)
		for i in (n if shut else n - 1):
			for q in 8: quad(row[i][q], row[i][(q + 1) % 8], row[(i + 1) % n][(q + 1) % 8], row[(i + 1) % n][q])
	func done() -> Dictionary:
		var U := PackedVector2Array(); U.resize(V.size()); var U2 := PackedVector2Array(); U2.resize(V.size()); U2.fill(Vector2(23, 0)); return {V = V, N = N, UV = U, UV2 = U2, C = C, B = B, W = W, I = I}

static func torso(V: PackedVector3Array, p: Dictionary, sh: Vector3) -> Dictionary: # the garment without its sleeves
	var o := {V = PackedVector3Array(), B = PackedInt32Array(), W = PackedFloat32Array(), I = PackedInt32Array()}; var at := PackedInt32Array(); at.resize(V.size()); at.fill(-1); var B: PackedInt32Array = p.B; var W: PackedFloat32Array = p.W
	for i in V.size():
		var arm := 0.0; for k in 4: if B[i * 4 + k] in [5, 6, 7, 8, 9, 10] or B[i * 4 + k] > 18: arm += W[i * 4 + k]
		if arm < .20 or (V[i].y > sh.y - .07 and absf(V[i].x) < sh.x * .98): at[i] = o.V.size(); o.V.append(V[i]); o.B.append_array(B.slice(i * 4, i * 4 + 4)); o.W.append_array(W.slice(i * 4, i * 4 + 4))
	var I: PackedInt32Array = p.I
	for i in range(0, I.size() - 2, 3):
		if at[I[i]] >= 0 and at[I[i + 1]] >= 0 and at[I[i + 2]] >= 0: o.I.append(at[I[i]]); o.I.append(at[I[i + 1]]); o.I.append(at[I[i + 2]])
	return o
static func near(T: Dictionary, p: Vector3) -> int:
	var best := 0; var bd := INF; var V: PackedVector3Array = T.V
	for i in V.size(): var d := V[i].distance_squared_to(p); if d < bd: bd = d; best = i
	return best
## Where the plane through c with normal n cuts the clothes: pairs of points, measured from c.
static func slice(T: Dictionary, c: Vector3, n: Vector3) -> PackedVector3Array:
	var V: PackedVector3Array = T.V; var I: PackedInt32Array = T.I; var h := PackedFloat32Array(); h.resize(V.size()); var o := PackedVector3Array()
	for i in V.size(): h[i] = (V[i] - c).dot(n)
	for i in range(0, I.size(), 3):
		var x := I[i]; var y := I[i + 1]; var z := I[i + 2]; var p := h[x] > 0.0; var q := h[y] > 0.0; var r := h[z] > 0.0
		if p == q and q == r: continue
		if p != q: o.append(V[x].lerp(V[y], h[x] / (h[x] - h[y])) - c)
		if q != r: o.append(V[y].lerp(V[z], h[y] / (h[y] - h[z])) - c)
		if r != p: o.append(V[z].lerp(V[x], h[z] / (h[z] - h[x])) - c)
	return o
## How far out the clothes go along d (which lies in the plane with normal n), the outermost layer.
static func reach(S: PackedVector3Array, d: Vector3, n: Vector3) -> float:
	var s := n.cross(d); var best := -1.0
	for i in range(0, S.size() - 1, 2):
		var a := S[i].dot(s); var b := S[i + 1].dot(s)
		if (a > 0.0) == (b > 0.0): continue
		var u := S[i].dot(d); best = maxf(best, u + (S[i + 1].dot(d) - u) * a / (a - b))
	return best
static func out(T: Dictionary, c: Vector3, d: Vector3, n: Vector3, dflt: float) -> float:
	var r := reach(slice(T, c, n), d, n); return r if r > 0.0 else dflt
static func ring(T: Dictionary, c: Vector3, n: Vector3, from: Vector3, a0: float, a1: float, k: int, gap := .007) -> Array: # points on the clothes round c, turning about n
	var r := PackedFloat32Array(); var D := []; var S := slice(T, c, n)
	for i in k: var d := from.rotated(n, lerpf(a0, a1, float(i) / (k - 1))); D.append(d); r.append(reach(S, d, n))
	for i in k: # an open neck or an open coat: carry straight on between the edges either side
		if r[i] > 0.0: continue
		var a := i - 1; var b := i + 1; while b < k and r[b] <= 0.0: b += 1
		var u := r[a] if a >= 0 else -1.0; var v := r[b] if b < k else -1.0; r[i] = lerpf(u, v, 1.0 / (b - a)) if u > 0.0 and v > 0.0 else maxf(maxf(u, v), .10)
	for pass_ in 2: # a strap pulls straight over dips, and never juts
		var q := r.duplicate(); for i in k: var m := (r[maxi(i - 1, 0)] + r[mini(i + 1, k - 1)]) * .5; q[i] = lerpf(r[i], m, .75 if m > r[i] else .35)
		r = q
	var o := []; for i in k: o.append([c + D[i] * (r[i] + gap), D[i]])
	return o

static func piece(l: Dictionary, V: PackedVector3Array, p: Dictionary) -> Dictionary:
	var key := hash([l.bag, l.top, l.sex, snappedf(l.weight, .1), snappedf(l.muscle, .1), l.hat > 0])
	if _done.has(key): return _done[key]
	var R := People.rest(l.sex); var m := Piece.new(); var hip: Vector3 = Vector3(R[0][0], R[0][1], R[0][2]); var sh: Vector3 = Vector3(R[5][0], R[5][1], R[5][2]); sh.x = absf(sh.x); var T := torso(V, p, sh); var nk: Vector3 = Vector3(R[3][0], R[3][1], R[3][2]); var col := 8 if l.hat == 0 else 1; var F := Vector3.FORWARD
	match l.bag:
		"pack":
			var y := sh.y - .17; var back := out(T, Vector3(0, y, 0), Vector3.BACK, Vector3.UP, .12); var bz := back + .062; m.pod(Vector3(0, y, bz), Basis(Vector3.RIGHT, -.05), Vector3(.27, .41, .135), .050, col, 2); m.pod(Vector3(0, y - .085, bz + .068), Basis(Vector3.RIGHT, -.05), Vector3(.205, .17, .050), .022, col, 2); m.pod(Vector3(0, y - .010, bz + .090), Basis(Vector3.RIGHT, -.05), Vector3(.17, .009, .010), .004, 4, 2)
			for s: float in [-1.0, 1.0]:
				var c := Vector3(s * sh.x * .60, sh.y - .10, 0); var P := ring(T, c, Vector3.RIGHT, Vector3(0, .1, 1).normalized(), 0, -PI * 1.02, 11); m.strap(P, .046, .010, col, T)
				var low := ring(T, Vector3(0, c.y - .055, 0), Vector3.UP, F, -s * .62, -s * 2.55, 8); m.strap(low, .024, .006, col, T)
		"messenger", "purse", "bum":
			var s := 1.0 if hash([l.voice, l.hair]) % 2 == 0 else -1.0; var a := Vector3(-s * sh.x * .52, sh.y + .02, 0); var b := Vector3(s * .15, hip.y + (.01 if l.bag == "purse" else .06), 0)
			if l.bag == "bum": b.y = hip.y + .17
			var u := (a - b).normalized(); var n := u.cross(Vector3.BACK).normalized(); var c := (a + b) * .5; var P := ring(T, c, n, u, 0, TAU * 47.0 / 48.0, 48, .010); m.strap(P, .036 if l.bag == "messenger" else (.030 if l.bag == "bum" else .014), .007, 3 if l.bag != "messenger" else col, T, true)
			var az: float = {messenger = s * -2.2, purse = s * -1.05, bum = .10 * s}[l.bag]; var by: float = {messenger = hip.y + .02, purse = hip.y + .015, bum = sh.y - .16}[l.bag]; var d := F.rotated(Vector3.UP, az); var size: Vector3 = {messenger = Vector3(.33, .25, .095), purse = Vector3(.20, .145, .070), bum = Vector3(.25, .125, .068)}[l.bag]; var r := out(T, Vector3(0, by, 0), d, Vector3.UP, .15); var turn := Basis(Vector3.UP, az) * Basis(Vector3.BACK, (-s * .55 if l.bag == "bum" else 0.0)); var o := d * (r + size.z * .5 - (.016 if l.bag == "bum" else .004)) + Vector3(0, by, 0); var bone := 2 if l.bag == "bum" else 0
			m.pod(o, turn, size, .030, col, bone); m.pod(o + turn * Vector3(0, size.y * .17, -size.z * .42), turn, Vector3(size.x * 1.01, size.y * .60, .030), .013, col, bone); m.pod(o + turn * Vector3(0, -size.y * .10, -size.z * .5 - .012), turn, Vector3(.030, .020, .012), .004, 4, bone)
		"scarf":
			var c := Vector3(0, nk.y + .012, nk.z - .004); var P := []; for i in 14: var a := i * TAU / 14; var d := Vector3(sin(a), 0, -cos(a)); P.append(c + d * clampf(out(T, c, d, Vector3.UP, .09) - .008, .090, .128) + Vector3(0, .010 * sin(a * 3.0) - .012 * cos(a), 0))
			m.rope(P, .031, col, T, true); P = []; for i in 12: var a := i * TAU / 12; var d := Vector3(sin(a), 0, -cos(a)); P.append(c + d * clampf(out(T, c + Vector3(0, -.03, 0), d, Vector3.UP, .10) + .002, .102, .140) + Vector3(0, -.036 - .016 * cos(a + .4), 0))
			m.rope(P, .027, col, T, true)
			for s: float in [-1.0, 1.0]: var Q := []; var z := 0.0; for i in 7: var y := nk.y - .05 - i * (.052 if s > 0 else .040); z = maxf(z * .985, out(T, Vector3(0, y, 0), F, Vector3.UP, .12)); Q.append([Vector3(s * (.030 + i * .004), y, -z - (.014 if s > 0 else .008)), Vector3(s * .15, .1, -1).normalized()]); if i == 6: m.strap(Q, .088, .012, col, T)
		"lanyard":
			var P := []; var y1 := sh.y - .27
			for i in 9: var k := i / 8.0; var y := lerpf(sh.y + .035, y1, k); P.append([Vector3(-lerpf(.070, .004, k), y, -out(T, Vector3(-lerpf(.070, .004, k), y, 0), F, Vector3.UP, .1) - .004), F])
			m.strap(P, .013, .003, col, T); var Q := []; for q in P: Q.append([Vector3(-q[0].x, q[0].y, q[0].z), F])
			m.strap(Q, .013, .003, col, T); var cz := minf(P[-1][0].z, -out(T, Vector3(0, y1 - .05, 0), F, Vector3.UP, .1)) - .003; m.pod(Vector3(0, y1 - .045, cz - .004), Basis(), Vector3(.060, .088, .007), .003, 2, 2); m.pod(Vector3(0, y1 - .035, cz - .008), Basis(), Vector3(.030, .034, .003), .001, 3, 2)
	if _done.size() > 90: _done.clear()
	_done[key] = m.done(); return _done[key]

## What this sort of person would have on them.
static func pick(r: RandomNumberGenerator, l: Dictionary, age: int) -> String:
	if l.top in [22, 26] or r.randf() > [.46, .44, .36][age]: return "" # builders and police carry their own
	var a: Array = [["pack", "pack", "pack", "bum", "messenger"], ["pack", "messenger", "lanyard", "messenger"], ["scarf", "scarf", "pack", "messenger"]][age] if l.sex == 0 else [["pack", "pack", "purse", "purse", "scarf"], ["purse", "purse", "purse", "lanyard", "scarf", "messenger"], ["purse", "purse", "scarf", "scarf"]][age]
	var k: String = a[r.randi() % a.size()]; if k == "scarf" and not People.TOPS[l.top] in ["tee", "jumper", "coat", "polo", "blazer", "denim", "cardigan", "blouse", "rollneck", "fleece", "shirt", "biker", "bomber"]: k = "messenger" if l.sex == 0 else "purse"
	return "purse" if k == "lanyard" and l.top in [7, 13, 17, 18] and l.sex == 1 else ("scarf" if k == "lanyard" and l.top in [7, 13, 17, 18] else k)
