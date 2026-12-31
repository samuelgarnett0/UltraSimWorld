class_name Quilt
extends MeshInstance3D
## The covers on a bed at home. One quilt, always there: made, or in a heap at the foot, folded back by hand and pulled up again over whoever is in it.
## Bed space: x across, -z the foot, +z the pillows, y up from the floor.
const BED := {bed_mat = [.215, .47, .30], bed_s = [.54, .47, .24], bed_d = [.545, .72, .24], bed_iron = [.53, .70, .24], bed_k = [.60, .92, .26], bed_four = [.62, .81, .24]} # top of the mattress, half its width, how far the quilt hangs over
const NX := 24; const NZ := 34; const FOOT := -.99
var item := "bed_d"; var k := 1.0 # how far up it is: 0 pushed down to the foot, 1 made
var b := 0.0; var bx := 0.0 # somebody under it, and how far across
var A := Color("2f5a78"); var B := Color("d8d2c2"); var by := [Node3D.new(), Node3D.new()] # where a right and a left hand take hold of the edge
var _patch := []; var _ix := PackedInt32Array(); var _last := Vector4(-9, 0, 0, 0)
static func top(it: String) -> float: return float(BED.get(Plan.mesh_of(it), BED.bed_d)[0])
static func make(it: String, x: Transform3D, a: Color, c: Color) -> Quilt:
	var q := Quilt.new(); q.item = Plan.mesh_of(it); q.transform = x; q.A = a; q.B = c; q.k = .10 if q.item == "bed_mat" else 1.0; q.material_override = Bedding.mat(it, 2); q.extra_cull_margin = .4; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; for n in q.by: q.add_child(n)
	if q.item == "bed_iron": var r := RandomNumberGenerator.new(); r.seed = 4; for i in 90: q._patch.append([a, c, Color("c98a5a"), Color("e4d3b0"), Color("7f8f6a")][r.randi() % 5].lightened(r.randf() * .10))
	for j in NZ: for i in NX: var p := j * (NX + 1) + i; q._ix.append_array([p, p + 1, p + NX + 1, p + 1, p + NX + 2, p + NX + 1])
	q.shape(); return q
func edge(x: float) -> Vector3: ## the hem at this place across, without anybody under it
	var D: Array = BED.get(item, BED.bed_d); var w := float(D[1]) + float(D[2]); var P: PackedVector3Array = _pts; if P.is_empty(): return Vector3(x, float(D[0]) + .05, 0)
	return P[(NZ - 1) * (NX + 1) + clampi(roundi((x / w + 1.0) * .5 * NX), 0, NX)]
var _pts := PackedVector3Array()
func set_to(kk: float, bb := -1.0, x := INF) -> void:
	k = kk; if bb >= 0.0: b = bb
	if x != INF: bx = x
	shape()
func shape() -> void:
	var now := Vector4(k, b, bx, 0); if now.is_equal_approx(_last): return
	_last = now; var D: Array = BED.get(item, BED.bed_d); var T: float = D[0]; var hw: float = D[1]; var hang: float = D[2]; var slack := 1.0 - k; var edge := lerpf(-.46, .46, k); var P := PackedVector3Array(); var C := PackedColorArray(); var N := PackedVector3Array(); var mat_ := item == "bed_mat"
	for j in NZ + 1:
		var v := float(j) / NZ
		for i in NX + 1:
			var u := (float(i) / NX) * 2.0 - 1.0; var a := absf(u) * (hw + hang); var x := minf(a, hw) + minf(.05, maxf(0.0, a - hw) * .5); var y := T + .040; var vt := maxf(0.0, (v - .12) / .88); var z := lerpf(FOOT - .012, edge, vt)
			x *= signf(u); var fall := maxf(0.0, a - hw); var on := 1.0 - smoothstep(0.0, .06, fall)
			z += slack * .035 * sin(x * 7.0 + v * 3.0); x += slack * .03 * sin(v * 11.0)
			y += slack * (.050 + .055 * sin(v * 17.0 + sin(x * 5.0) * 1.1) + .022 * sin(v * 31.0 + x * 9.0)) * smoothstep(0.0, .14, v) * lerpf(.45, 1.0, on) # what is not spread out lies in folds
			y += .010 * absf(sin(u * (hw + hang) * PI / .24)) * absf(sin((FOOT + v * 1.45) * PI / .24)) + .012 * smoothstep(.0, .05, v) # stuffed, in squares
			if fall > 0.0: y = maxf(y - fall * .96, .018 + .02 * slack * absf(sin(v * 20.0))); x += signf(u) * (.012 * sin(z * 11.0) + (fall * .35 if y < .05 else 0.0)) # over the side; on the floor it spreads
			if v < .12: var end := (.12 - v) / .12; y = minf(y, T + .046 - .30 * end); z = FOOT - .012 - .022 * smoothstep(0.0, .4, end) - .010 * end * sin(x * 13.0) # and over the foot of it
			if v > .885: y += .020 * smoothstep(.885, .91, v)
			if j == NZ: y -= .030
			P.append(Vector3(x, y, z)); var c := B if v > .895 else (A if (int(floorf(a / .24)) + int(floorf(v * 6.0))) % 2 == 0 else A.lightened(.055))
			if not _patch.is_empty() and v <= .895: c = _patch[(int((u + 1.0) * 4.0) * 7 + int(v * 7.0)) % 90]
			C.append(c)
	for j in NZ + 1:
		for i in NX + 1:
			var dx := P[j * (NX + 1) + mini(i + 1, NX)] - P[j * (NX + 1) + maxi(i - 1, 0)]; var dz := P[mini(j + 1, NZ) * (NX + 1) + i] - P[maxi(j - 1, 0) * (NX + 1) + i]; N.append(dz.cross(dx).normalized())
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = P; ar[Mesh.ARRAY_NORMAL] = N; ar[Mesh.ARRAY_COLOR] = C; ar[Mesh.ARRAY_INDEX] = _ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); mesh = m
	_pts = P
	for s in 2: var hx := clampf(bx + (-.17 if s == 1 else .17) * -1.0, -hw, hw); var ii := clampi(roundi((hx / (hw + hang) + 1.0) * .5 * NX), 0, NX); by[s].position = P[(NZ - 1) * (NX + 1) + ii] + Vector3(0, .01, -.03)
