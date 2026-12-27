class_name Hill
## How high the land is. The seafront, the high street and the harbour are level; streets climb to the north and to the west, and it is level again on top.
## Heights sit on a five-metre grid and everything on the ground is cut along that same grid, so roads, pavements and lawns always meet.
const X0 := -422.5; const Z0 := -422.5; const S := 5.0; const NX := 130; const NZ := 285
const TOP := 5.5
static var g := PackedFloat32Array()
static var on := false # nothing asks for the height until the town has been laid out

static func swell(u: float) -> float: ## long even slope with soft ends
	u = clampf(u, 0.0, 1.0); var e := .22; var k := 1.0 / (1.0 - e)
	if u < e: return .5 * k * u * u / e
	if u > 1.0 - e: return 1.0 - .5 * k * (1.0 - u) * (1.0 - u) / e
	return k * (u - e * .5)
static func off(x: float, z: float) -> bool: return z < 396.0 and (x > 82.0 or z > 142.0) ## level ground, and no need to look it up
static func shape(x: float, z: float) -> float:
	if z > 396.0: return Portland.rise(x, z)
	if off(x, z): return 0.0
	var west := swell((-222.0 - x) / 56.0) * (1.0 - swell((z - 80.0) / 56.0))
	var north := swell((-162.0 - z) / 56.0) * (1.0 - .5 * swell((x + 78.0) / 56.0) - .5 * swell((x - 22.0) / 46.0))
	var h := 1.0 - (1.0 - west) * (1.0 - north)
	if x > -89.0 and x < -11.0 and z > -238.0: # the station yard was dug out level
		var d := minf(minf(x + 92.5, -7.5 - x), z + 217.5) / 5.0; h *= 1.0 - clampf(d * (.5 if z < -212.0 else 1.0), 0.0, 1.0) if d > 0.0 else 1.0
	return h * TOP
static func make() -> void:
	g.resize(NX * NZ)
	for j in NZ: for i in NX: g[j * NX + i] = shape(X0 + i * S, Z0 + j * S)
static func at(x: float, z: float) -> float:
	if off(x, z) or g.is_empty(): return 0.0
	var u := clampf((x - X0) / S, 0.0, NX - 1.001); var v := clampf((z - Z0) / S, 0.0, NZ - 1.001); var i := int(u); var j := int(v); u -= i; v -= j; var k := j * NX + i
	var a := g[k]; var b := g[k + 1]; var c := g[k + NX]; var d := g[k + NX + 1]
	if a == d and b == c and a == b: return a
	return a + (b - a) * u + (c - a) * v if u + v <= 1.0 else d + (c - d) * (1.0 - u) + (b - d) * (1.0 - v)
static func grad(x: float, z: float) -> Vector2: return Vector2(at(x + .6, z) - at(x - .6, z), at(x, z + .6) - at(x, z - .6)) / 1.2
## How far something of this half length tips up, going that way
static func nose(p: Vector3, h: Vector3, half: float) -> float: return atan2(at(p.x + h.x * half, p.z + h.z * half) - at(p.x - h.x * half, p.z - h.z * half), half * 2.0)
## A level place cut into the slope for something big to stand on. Never touches a road or a pavement.
static func pad(r: Rect2, h: float) -> void:
	for j in NZ:
		var z := Z0 + j * S; if z < r.position.y or z > r.end.y or (Portland.PZ if z > 396.0 else Town.ZS).any(func(q): return absf(z - q) < 7.6): continue
		for i in NX: var x := X0 + i * S; if x >= r.position.x and x <= r.end.x and not (Portland.PX if z > 396.0 else Town.XS).any(func(q): return absf(x - q) < 7.6): g[j * NX + i] = h
## Where a loose thing goes: up to the ground, and raked with it. Things that belong to a building go up with the building.
static func lift(xf: Transform3D, rake := true) -> Transform3D:
	var o := xf.origin
	if not is_nan(MK.rise): xf.origin.y += MK.rise; return xf
	var h := at(o.x, o.z); if h == 0.0 and off(o.x, o.z): return xf
	xf.origin.y += h
	if rake:
		var q := grad(o.x, o.z); if absf(q.x) + absf(q.y) > .004: for i in 3: var c := xf.basis[i]; c.y += c.x * q.x + c.z * q.y; xf.basis[i] = c
	return xf

## Whatever was drawn as if the land were flat, moved on to the hill. Big pieces are cut where the slope changes.
static func drape(m: MK) -> void:
	var n := m.V.size(); if n == 0: return
	var lo := Vector2(INF, INF); var hi := -lo
	for v in m.V: lo = lo.min(Vector2(v.x, v.z)); hi = hi.max(Vector2(v.x, v.z))
	if hi.y < 396.0 and off(lo.x, lo.y): return
	var I := PackedInt32Array(); var R := m.R; var V := m.V
	for t in range(0, m.I.size(), 3):
		var a := m.I[t]; var b := m.I[t + 1]; var c := m.I[t + 2]
		if not is_nan(R[a]): I.append_array([a, b, c]); continue
		var p := V[a]; var q := V[b]; var r := V[c]; var x0 := minf(p.x, minf(q.x, r.x)); var x1 := maxf(p.x, maxf(q.x, r.x)); var z0 := minf(p.z, minf(q.z, r.z)); var z1 := maxf(p.z, maxf(q.z, r.z))
		if (floorf((x0 - X0 + .002) / S) == floorf((x1 - X0 - .002) / S) and floorf((z0 - Z0 + .002) / S) == floorf((z1 - Z0 - .002) / S)) or _level(x0, z0, x1, z1): 
			if _twist((x0 + x1) * .5, (z0 + z1) * .5): for f: PackedInt32Array in _diag(m, PackedInt32Array([a, b, c])): for i in range(1, f.size() - 1): I.append_array([f[0], f[i], f[i + 1]])
			else: I.append_array([a, b, c])
			continue
		var polys := [PackedInt32Array([a, b, c])]; polys = _cut(m, polys, 0, x0, x1); polys = _cut(m, polys, 2, z0, z1)
		var fin := []; for f: PackedInt32Array in polys: fin.append_array(_diag(m, f))
		for f: PackedInt32Array in fin: for i in range(1, f.size() - 1): I.append_array([f[0], f[i], f[i + 1]])
	m.I = I; V = m.V; R = m.R
	for i in V.size(): var v := V[i]; V[i].y = v.y + (at(v.x, v.z) if is_nan(R[i]) else R[i])
	m.V = V
static func _level(x0: float, z0: float, x1: float, z1: float) -> bool:
	if z1 < 396.0 and off(x0, z0): return true
	var i0 := clampi(floori((x0 - X0 + .002) / S), 0, NX - 1); var i1 := clampi(ceili((x1 - X0 - .002) / S), 0, NX - 1); var j0 := clampi(floori((z0 - Z0 + .002) / S), 0, NZ - 1); var j1 := clampi(ceili((z1 - Z0 - .002) / S), 0, NZ - 1); var h := g[j0 * NX + i0]
	for j in range(j0, j1 + 1): for i in range(i0, i1 + 1): if absf(g[j * NX + i] - h) > .0005: return false
	return true
static func _cut(m: MK, polys: Array, ax: int, lo: float, hi: float) -> Array:
	var o0 := X0 if ax == 0 else Z0; var k0 := maxi(0, ceili((lo - o0 + .002) / S)); var k1 := mini((NX if ax == 0 else NZ) - 1, floori((hi - o0 - .002) / S)); if k1 < k0: return polys
	var done := []; var rest := polys
	for k in range(k0, k1 + 1): # everything below this line is finished with; the rest goes on to the next
		var at_ := o0 + k * S; var next := []
		for f: PackedInt32Array in rest:
			var A := PackedInt32Array(); var B := PackedInt32Array(); var n := f.size()
			for i in n:
				var u := f[i]; var v := f[(i + 1) % n]; var du := m.V[u][ax] - at_; var dv := m.V[v][ax] - at_
				if du <= .0005: A.append(u)
				if du >= -.0005: B.append(u)
				if (du < -.0005 and dv > .0005) or (du > .0005 and dv < -.0005): var w := _mid(m, u, v, du / (du - dv)); A.append(w); B.append(w)
			if A.size() > 2: done.append(A)
			if B.size() > 2: next.append(B)
		rest = next
	return done + rest
static func _mid(m: MK, a: int, b: int, t: float) -> int:
	m.V.append(m.V[a].lerp(m.V[b], t)); m.N.append(m.N[a].lerp(m.N[b], t).normalized()); m.C.append(m.C[a].lerp(m.C[b], t)); m.U.append(m.U[a].lerp(m.U[b], t)); m.U2.append(m.U2[a]); m.R.append(NAN); return m.V.size() - 1
## Each square of the grid is two flat halves; one that is not flat all over is cut corner to corner, always the same way
static func _twist(x: float, z: float) -> bool:
	if off(x, z): return false
	var i := clampi(int((x - X0) / S), 0, NX - 2); var j := clampi(int((z - Z0) / S), 0, NZ - 2); var k := j * NX + i; return absf(g[k] + g[k + NX + 1] - g[k + 1] - g[k + NX]) > .002
static func _diag(m: MK, f: PackedInt32Array) -> Array:
	var c := Vector2.ZERO; var n := f.size(); for i in f: c += Vector2(m.V[i].x, m.V[i].z) / n
	if c.x < X0 or c.y < Z0 or not _twist(c.x, c.y): return [f]
	var e := X0 + Z0 + (floorf((c.x - X0) / S) + floorf((c.y - Z0) / S) + 1.0) * S; var A := PackedInt32Array(); var B := PackedInt32Array()
	for i in n:
		var u := f[i]; var v := f[(i + 1) % n]; var du := m.V[u].x + m.V[u].z - e; var dv := m.V[v].x + m.V[v].z - e
		if du <= .001: A.append(u)
		if du >= -.001: B.append(u)
		if (du < -.001 and dv > .001) or (du > .001 and dv < -.001): var w := _mid(m, u, v, du / (du - dv)); A.append(w); B.append(w)
	return [A, B].filter(func(q): return q.size() > 2)
