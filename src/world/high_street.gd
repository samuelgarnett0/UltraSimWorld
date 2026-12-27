class_name HighStreet
extends RefCounted
## St. Mary Street, dressed: stone build-outs, painted lines, lamps, post box, bins, trolleys, baskets and the harbour end.

const YEL := Color("d8b255")

static func build(t: Town) -> void:
	var hw := Town.HW; var U := Vector3.UP; var N := Vector3(0, 0, -1); var S := Vector3(0, 0, 1); var E := Vector3(1, 0, 0); var W := Vector3(-1, 0, 0)
	# build-outs into the road
	for q in Town.PADS:
		var a: float = q[0]; var b: float = q[1]; var x := Town.PADW - hw; var o := PackedVector2Array([Vector2(-hw + .02, b), Vector2(-hw + .02, a)]); var r := 1.5
		for i in 7: var g := i / 6.0 * PI * .5; o.append(Vector2(x - r + sin(g) * r, a + r - cos(g) * r))
		for i in 7: var g := i / 6.0 * PI * .5; o.append(Vector2(x - r + cos(g) * r, b - r + sin(g) * r))
		t.pave(o, Town.SLAB, 20, .24, -hw + .02)
	# double yellow lines down the east kerb, round into Market Street
	for run in [[-35.8, 55.8, 2.0, 2.0], [64.2, Town.ALLEY[0], 2.0, 1.6], [Town.ALLEY[1], 145.8, 1.6, 2.0]]:
		var o := PackedVector2Array([Vector2(hw + 14.0, run[0])]); var r: float = run[2]
		for i in 9: var g := (1.0 - i / 8.0) * PI * .5; o.append(Vector2(hw + r - cos(g) * r, run[0] + r - sin(g) * r))
		r = run[3]
		for i in 9: var g := i / 8.0 * PI * .5; o.append(Vector2(hw + r - cos(g) * r, run[1] - r + sin(g) * r))
		o.append(Vector2(hw + 14.0, run[1]))
		for d: float in [.20, .36]: t.paint(o, d, .075, YEL)
	# lamps, both sides, staggered
	for z: float in [-24.0, 6.0, 36.0, 72.0, 109.5, 134.0]: _lamp(t, Vector3(hw + .55, 0, z), W)
	for z: float in [-9.0, 21.0, 46.0, 101.0, 130.0]: _lamp(t, Vector3(-hw - .45, 0, z), E)
	# its name on the end wall of every corner
	for q in [[94.4, 1.055, N], [90.2, 1.0, S], [67.2, 1.0, N], [67.2, -1.0, N], [52.8, 1.0, S], [52.8, -1.0, S], [-32.8, 1.0, N], [-32.8, -1.0, N], [142.8, 1.055, S], [142.8, -1.055, S]]: t.kit.put("s:nameplate", t.out_xf(Vector3(q[1] * 8.15, 2.95, q[0]), q[2]))
	# the corner by the pub
	t.bit("signpost", Vector3(hw + 1.0, 0, 88.3), N, .08, 2.4); t.bit("pillarbox", Vector3(hw + 1.55, 0, 87.6), Vector3(-.45, 0, -1).normalized(), .27, 1.6); t.bit("bin2", Vector3(hw + 2.35, 0, 85.6), Vector3(-.4, 0, -1).normalized(), .33, 1.3)
	t.bit("bin2", Vector3(hw + .75, 0, 103.6), W, .33, 1.3); t.bit("bollard", Vector3(hw + 2.2, 0, 94.0), W, .11, 1.0)
	for z: float in [95.3, 105.2, 115.0, 121.5, 128.0, 141.0, 79.0, 67.0, 52.0, 44.0, 30.0, 14.0, -4.0, -18.0, -33.0]: t.bit("bollard", Vector3(hw + .42, 0, z), W, .11, 1.0)
	# outside the supermarket
	for z: float in [90.6, 97.5, 107.0, 134.5, 144.0, 66.8, 53.0, 41.0, 34.0, 11.0, 2.0, -24.0, -33.5]: t.bit("bollard", Vector3(-hw - .42, 0, z), E, .11, 1.0)
	t.bit("trolleys", Vector3(-6.55, 0, 90.55), S, 0.0); t.col_box(Vector3(-6.55, .5, 90.1), Vector3(1.0, 1.0, 2.9)); t.bit("aboard", Vector3(-6.2, 0, 93.6), Vector3(.25, 0, -1).normalized(), .28, 1.0)
	t.bit("rollcage", Vector3(-6.45, 0, 81.95), Vector3(.92, 0, .25).normalized(), .42, 1.7); t.bit("lowcage", Vector3(-6.35, 0, 83.15), Vector3(.95, 0, -.2).normalized(), .40, .9); t.bit("rollcage", Vector3(-6.55, 0, 80.8), Vector3(1, 0, -.1).normalized(), .42, 1.7)
	# seats, tubs, bins along the rest
	for q in Town.PADS:
		var m: float = (q[0] + q[1]) * .5
		if q[0] > 60.0 and q[0] < 70.0: t.bit("tub", Vector3(-3.3, 0, 70.4), E, .40, .8); t.bit("bench", Vector3(-3.5, 0, 73.2), E, 0.0); t.col_box(Vector3(-3.5, .4, 73.2), Vector3(.6, .8, 1.7)); continue
		t.bit("tub", Vector3(-3.1, 0, q[0] + 1.6), E, .40, .8); t.bit("tub", Vector3(-3.1, 0, q[1] - 1.6), E, .40, .8); t.bit("bin2", Vector3(-3.4, 0, m + 2.6), E, .33, 1.3)
		for s: float in [-1.0, 1.0]: t.bit("bench", Vector3(-3.0, 0, m + s * 1.1), E if s < 0 else W, 0.0)
		t.col_box(Vector3(-3.0, .4, m), Vector3(.7, .8, 3.9))
	for z: float in [112.5, 126.0, 138.0, 74.6, 24.4, 2.6, -14.6]: t.bit("aboard", Vector3(hw + 2.2, 0, z), Vector3(-.3, 0, -1).normalized(), .26, 1.0)
	for z: float in [104.0, 119.5, 37.5, 9.0]: t.bit("aboard", Vector3(-hw - 2.1, 0, z), Vector3(.3, 0, -1).normalized(), .26, 1.0)
	t.bit("bin2", Vector3(hw + .75, 0, 131.0), W, .33, 1.3); t.bit("bin2", Vector3(hw + .75, 0, 20.0), W, .33, 1.3); t.bit("pillarbox", Vector3(-hw - .7, 0, 138.0), E, .27, 1.6)
	t.col_box(Vector3(Town.ALLEY[2] + .2, .5, 92.3), Vector3(.3, 1.0, 3.0))
	# people wander down the middle as well as along the shopfronts
	t.blocks.append(Town.Walk.new(Rect2(-5.75, -33.0, 11.6, 177.0), .35, 8.0)); t.blocks.append(Town.Walk.new(Rect2(.2, 62.0, 2.6, 80.0), .8, 5.0)); t.blocks.append(Town.Walk.new(Rect2(.2, -32.0, 2.6, 86.0), .8, 5.0))
	# harbour end
	t.bit("marquee", Vector3(9.4, 0, 160.2), N, 0.0); t.col_box(Vector3(9.4, 1.0, 160.2), Vector3(3.8, 2.0, 3.8)); t.bit("clocktower", Vector3(-13.5, 0, 220.4), N, 1.75, 12.0)
	t.kit.put("s:yacht", Transform3D(Basis(U, 1.45) * Basis.from_scale(Vector3.ONE * 1.35), Vector3(11.5, Town.SEA, 171.5)))

static func _lamp(t: Town, p: Vector3, inward: Vector3) -> void:
	t.bit("lamppost", p, inward, .10, 3.0); t.lamps.append(p + Vector3(0, 4.0, 0)); var g: MK = t.c(p).l; var q := p + Vector3(0, .03, 0) + inward * .6; var r := 5.0
	g.quad(q + Vector3(-r, 0, r), q + Vector3(r, 0, r), q + Vector3(r, 0, -r), q + Vector3(-r, 0, -r), Color("ffb469").darkened(.12)); Town.halo(g, p + Vector3(0, 3.72, 0), 2.7, Color("ffc27a"))
