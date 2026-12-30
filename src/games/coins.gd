class_name Coins
extends RefCounted
## A shelf that slides, a ledge that doesn't, and more coins than will fit. Coins lie flat, shove each other, ride on what they lie on and go over when their middle does.
const RAD := .046; const TH := .0085; const W := .60; const EDGE := .60; const SIDE := .36; const HI := .11
var x := PackedFloat32Array(); var z := PackedFloat32Array(); var lv := PackedInt32Array(); var up := PackedInt32Array(); var y := PackedFloat32Array(); var typ := []; var yaw := PackedFloat32Array(); var dx := PackedFloat32Array(); var dz := PackedFloat32Array()
var clock := 0.0; var face := .2; var falls := [] # gone over the front: [x, z, y, type]; what the sides took is `lost`
var lost := 0; var R := RandomNumberGenerator.new(); var landed := []
func add(ax: float, az: float, deck: int, kind := "c", high := 0.0) -> void: x.append(ax); z.append(az); up.append(deck); lv.append(0); y.append(high if high > 0.0 else HI * deck); typ.append(kind); yaw.append(R.randf() * TAU); dx.append(0.0); dz.append(0.0); _seat(x.size() - 1)
func _seat(i: int) -> void: # as low as it will go without lying in another
	for l in 4:
		var clear := true; for j in x.size(): if j != i and up[j] == up[i] and lv[j] == l and Vector2(x[j] - x[i], z[j] - z[i]).length_squared() < RAD * RAD * 2.4: clear = false; break
		if clear or l == 3: lv[i] = l; return
func _drop(i: int) -> void: ## off the list
	var n := x.size() - 1; x[i] = x[n]; z[i] = z[n]; lv[i] = lv[n]; up[i] = up[n]; y[i] = y[n]; typ[i] = typ[n]; yaw[i] = yaw[n]; dx[i] = dx[n]; dz[i] = dz[n]
	x.resize(n); z.resize(n); lv.resize(n); up.resize(n); y.resize(n); typ.resize(n); yaw.resize(n); dx.resize(n); dz.resize(n)
func fill(n := 150) -> void:
	for i in n: add(R.randf_range(-W + RAD, W - RAD), R.randf_range(.33, EDGE - .02) if i % 4 != 0 else R.randf_range(RAD, .16), 0 if i % 4 != 0 else 1)
	for i in 260: step(1.0 / 30.0)
	falls.clear(); lost = 0
func step(d: float) -> void:
	clock += d; var was := face; face = .20 + .085 * sin(clock * 1.9); var go := face - was; var n := x.size(); var px := x.duplicate(); var pz := z.duplicate(); var cells := {}
	for i in n:
		if up[i] == 1:
			z[i] += go; if z[i] < RAD: z[i] = RAD # the back wall doesn't move
		elif lv[i] == 0:
			if z[i] < face + RAD: z[i] = face + RAD
		elif z[i] < face + RAD * .9: z[i] = face + RAD * .9
	for i in n: # what lies on something goes where that goes
		if lv[i] > 0 and up[i] == 0: x[i] += dx[i]; z[i] += dz[i]
	for i in n:
		var k := (up[i] * 4 + lv[i]) * 4096 + int((z[i] + .1) / .1) * 32 + int((x[i] + .8) / .1); if cells.has(k): cells[k].append(i)
		else: cells[k] = [i]
	var D := RAD * 2.0
	for i in n:
		var base := (up[i] * 4 + lv[i]) * 4096; var cz := int((z[i] + .1) / .1); var cx := int((x[i] + .8) / .1)
		for a: int in [-1, 0, 1]: for e: int in [-1, 0, 1]:
			var l = cells.get(base + (cz + a) * 32 + cx + e); if l == null: continue
			for j: int in l:
				if j <= i: continue
				var ax := x[j] - x[i]; var az := z[j] - z[i]; var q := ax * ax + az * az; if q >= D * D or q < .000001: continue
				var s := sqrt(q); var o := (D - s) * .5 / s; if up[i] == 0: o *= .96
				x[i] -= ax * o; z[i] -= az * o; x[j] += ax * o; z[j] += az * o
	var i := 0
	while i < x.size():
		if z[i] < SIDE or up[i] == 1: x[i] = clampf(x[i], -W + RAD, W - RAD)
		if up[i] == 1 and z[i] > face + .006: up[i] = 0; z[i] = maxf(z[i], face + RAD * .8); _seat(i); landed.append(i); px[i] = x[i]; pz[i] = z[i]
		elif up[i] == 0 and z[i] > EDGE:
			falls.append([x[i], z[i], y[i], typ[i]]); _drop(i); if i < px.size(): px[i] = px[x.size()]; pz[i] = pz[x.size()]
			continue
		elif up[i] == 0 and absf(x[i]) > W:
			lost += int(typ[i] == "c"); _drop(i); if i < px.size(): px[i] = px[x.size()]; pz[i] = pz[x.size()]
			continue
		i += 1
	n = x.size()
	for q in n: # what is it lying on, and which way is that going
		if lv[q] == 0: dx[q] = x[q] - px[q]; dz[q] = z[q] - pz[q]; continue
		var sx := 0.0; var sz := 0.0; var c := 0; var near := false; var base := (up[q] * 4 + lv[q] - 1) * 4096; var cz := int((z[q] + .1) / .1); var cx := int((x[q] + .8) / .1)
		for a: int in [-1, 0, 1]: for e: int in [-1, 0, 1]:
			var l = cells.get(base + (cz + a) * 32 + cx + e); if l == null: continue
			for j: int in l:
				if j >= n or lv[j] != lv[q] - 1 or up[j] != up[q]: continue
				var f := (x[j] - x[q]) * (x[j] - x[q]) + (z[j] - z[q]) * (z[j] - z[q]); if f < D * D * .9: sx += x[j] - px[j]; sz += z[j] - pz[j]; c += 1; near = near or f < RAD * RAD * 1.9
		if c > 0: dx[q] = sx / c; dz[q] = sz / c
		else: dx[q] = 0.0; dz[q] = 0.0
		if not near: lv[q] -= 1
	for q in n: y[q] = move_toward(y[q], HI * up[q] + TH * lv[q], d * 1.6)
