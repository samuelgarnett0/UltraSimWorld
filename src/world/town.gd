class_name Town
extends Node3D
## Builds Wexmouth: road graph, blocks, buildings, harbour, bay and pier. Everything is generated and batched into 100 m chunks.

const XS := [-300.0, -200.0, -100.0, 0.0, 90.0]
const ZS := [-340.0, -240.0, -140.0, -40.0, 60.0, 150.0]
const SZ := [230.0, 320.0]
const HW := 4.2
const PW := 3.0
const SEA := -1.5
const NS_N := ["Ridgeway Road", "Cutler Street", "Victoria Street", "High Street", "Albert Road", "The Esplanade"]
const EW_N := ["Gallows Lane", "Station Road", "Queen Street", "King Street", "Market Street", "Custom House Quay", "Nothe Parade", "Hope Road"]
const BRICK := ["a4553e", "8f4a3a", "b5684a", "97604a", "7f4538"]
const PASTEL := ["f3e3c3", "f6c9b8", "bfe0dc", "f7e08e", "d9c8ec", "f2f0e6", "a9d3ea", "f4a9a0", "cfe3b0"]
const DRAB := ["b9ad98", "a7a498", "c2b8a8", "a39788", "b3a9a0"]
const SHOPC := ["b3202f", "2a3560", "2d6f5a", "15151f", "d9772f", "6b2350", "19808a", "8a5a2a"]

var ch := {}          # chunk key -> {f, g, t, l}
var buildings := []   # houses and units: {id, kind, addr, price, pos, door, out, w, d, h, tier, name, place}
var places := {}      # named destinations
var nodes := []       # road graph
var adj := []
var lamps := PackedVector3Array()
var trees := PackedVector3Array()
var blocks := []      # pavement loops for pedestrians
var sbody: StaticBody3D
var rng := RandomNumberGenerator.new()
var signs: Node3D
var num := {}
var _fi := 0

static func esp(z: float) -> float: return 180.0 + 0.00035 * (z + 60.0) * (z + 60.0)

static func on_road(x: float, z: float) -> bool:
	if z > 155.0 and z < 224.0: return absf(x) < HW and (z < 156.0 or z > 223.0)
	if z < 155.0 and z > -345.0:
		if absf(x - esp(z)) < HW: return true
		if x < esp(z) and x > -305.0:
			for r in 6: if absf(z - ZS[r]) < HW: return true
			for r in 5: if absf(x - XS[r]) < HW: return true
	elif z >= 224.0 and z < 325.0 and x > -205.0 and x < 95.0:
		for r in 2: if absf(z - SZ[r]) < HW: return true
		for r in range(1, 5): if absf(x - XS[r]) < HW: return true
	return false

static func height(x: float, z: float) -> float:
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
		return 0.0 if absf(x) < 7.4 else -5.0
	elif z >= 215.0 and x > 176.0: return -5.0
	return -0.12 if on_road(x, z) else 0.0

func c(p: Vector3) -> Dictionary:
	var k := Vector2i(floori(p.x / 100.0), floori(p.z / 100.0))
	if not ch.has(k): ch[k] = {f = MK.new(), g = MK.new(), t = MK.new(), l = MK.new()}
	return ch[k]

func build() -> void:
	rng.seed = 1953
	sbody = StaticBody3D.new(); sbody.collision_layer = 1; add_child(sbody)
	signs = Node3D.new(); add_child(signs)
	_roads(); _blocks(); _seafront(); _harbour(); _outskirts()
	for k in ch:
		var e: Dictionary = ch[k]
		var am := ArrayMesh.new()
		e.g.surface(am, Mats.named("ground")); e.f.surface(am, Mats.named("facade")); e.t.surface(am, Mats.toon(0.0)); 
		var mi := MeshInstance3D.new(); mi.mesh = am; add_child(mi)
		if e.l.V.size() > 0:
			var lm := MeshInstance3D.new(); lm.mesh = e.l.commit(Mats.named("glow")); add_child(lm)
			lm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; lm.visibility_range_end = 260.0
	ch.clear()

# ------------------------------------------------------------- primitives
func col_box(center: Vector3, size: Vector3, rot := 0.0, tilt := 0.0) -> void:
	var s := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = size; s.shape = b
	s.transform = Transform3D(Basis(Vector3.UP, rot) * Basis(Vector3.BACK, tilt), center)
	sbody.add_child(s)

func gquad(x0: float, z0: float, x1: float, z1: float, y: float, style: int, col: String, wide := 1.0, uv := []) -> void:
	# split so chunk culling and vertex precision stay healthy
	var m: MK = c(Vector3((x0 + x1) * .5, 0, (z0 + z1) * .5)).g
	m.kind = style; m.noline = wide
	m.quad(Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z0), Vector3(x0, y, z0), Color(col), uv)

func wall(m: MK, a: Vector3, b: Vector3, h: float, style: int, col: Color, sd: float, h2 := -1.0) -> void:
	var L := Vector2(a.x - b.x, a.z - b.z).length()
	m.kind = style + clampf(sd, .01, .98); m.noline = L
	var hb := h if h2 < 0 else h2
	m.quad(a, b, b + Vector3(0, hb, 0), a + Vector3(0, h, 0), col, [Vector2(0, 0), Vector2(L, 0), Vector2(L, hb), Vector2(0, h)])

func out_xf(pos: Vector3, out: Vector3) -> Transform3D: return Transform3D(Basis(Vector3.UP, atan2(-out.x, -out.z)), pos)

func sign3(text: String, xf: Transform3D, p: Vector3, size: float, col: Color, maxw := 0.0, glow := true) -> Label3D:
	var l := Label3D.new()
	l.text = text; l.font = UI.F_TITLE; l.font_size = 64; l.outline_size = 0; l.modulate = col
	l.pixel_size = size / 64.0
	if maxw > 0.0:
		var tw := UI.F_TITLE.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x * l.pixel_size
		if tw > maxw: l.pixel_size *= maxw / tw
	l.transform = xf * Transform3D(Basis(Vector3.UP, PI), p)
	l.double_sided = false; l.visibility_range_end = 95.0; l.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	l.shaded = false
	signs.add_child(l)
	return l

# ------------------------------------------------------------- roads
func _node(p: Vector3) -> int:
	for i in nodes.size(): if nodes[i].distance_squared_to(p) < 1.0: return i
	nodes.append(p); adj.append([]); return nodes.size() - 1

func _link(a: Vector3, b: Vector3) -> void:
	var i := _node(a); var j := _node(b)
	adj[i].append(j); adj[j].append(i)

func _road(a: Vector3, b: Vector3, hwid := HW, trim0 := HW, trim1 := HW) -> void:
	var d := (b - a).normalized(); var s := Vector3(d.z, 0, -d.x) * hwid
	var p := a + d * trim0; var q := b - d * trim1
	var L := p.distance_to(q); var n := maxi(1, int(L / 40.0))
	for i in n:
		var u := p.lerp(q, float(i) / n); var v := p.lerp(q, float(i + 1) / n)
		var m: MK = c((u + v) * .5).g; m.kind = 1; m.noline = hwid
		var y := Vector3(0, -.12, 0)
		m.quad(u - s + y, v - s + y, v + s + y, u + s + y, Color("565a68"), [Vector2(-hwid, L * i / n), Vector2(-hwid, L * (i + 1) / n), Vector2(hwid, L * (i + 1) / n), Vector2(hwid, L * i / n)], Vector3.UP)

func _roads() -> void:
	var ex := func(r: int) -> Vector3: return Vector3(esp(ZS[r]), 0, ZS[r])
	for r in 6:
		for k in 5:
			var a := Vector3(XS[k], 0, ZS[r])
			var b: Vector3 = Vector3(XS[k + 1], 0, ZS[r]) if k < 4 else ex.call(r)
			_road(a, b); _link(a, b)
			_kerb_lamps(a, b)
		for k in 6:
			var p: Vector3 = Vector3(XS[k], 0, ZS[r]) if k < 5 else ex.call(r)
			gquad(p.x - HW, p.z - HW, p.x + HW, p.z + HW, -.12, 4, "565a68")
			if r < 5 and k < 5:
				_road(p, Vector3(XS[k], 0, ZS[r + 1])); _link(p, Vector3(XS[k], 0, ZS[r + 1])); _kerb_lamps(p, Vector3(XS[k], 0, ZS[r + 1]))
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
			gquad(p.x - HW, p.z - HW, p.x + HW, p.z + HW, -.12, 4, "565a68")
			if k < 4: _road(p, Vector3(XS[k + 1], 0, SZ[r])); _link(p, Vector3(XS[k + 1], 0, SZ[r])); _kerb_lamps(p, Vector3(XS[k + 1], 0, SZ[r]))
			if r == 0: _road(p, Vector3(XS[k], 0, SZ[1])); _link(p, Vector3(XS[k], 0, SZ[1])); _kerb_lamps(p, Vector3(XS[k], 0, SZ[1]))

func _kerb_lamps(a: Vector3, b: Vector3) -> void:
	var d := (b - a).normalized(); var s := Vector3(d.z, 0, -d.x)
	var L := a.distance_to(b); var i := 0; var t := 14.0
	while t < L - 9.0:
		var sd := 1.0 if i % 2 == 0 else -1.0
		_lamp(a + d * t + s * sd * (HW + .7), -s * sd)
		i += 1; t += 24.0

func _lamp(p: Vector3, inward: Vector3, fancy := false) -> void:
	var e := c(p); var m: MK = e.t
	m.kind = 0; var dk := Color("2b3350") if not fancy else Color("1d4a5c")
	m.cyl(p, p + Vector3(0, .7, 0), .11, .09, 6, dk); m.cyl(p + Vector3(0, .7, 0), p + Vector3(0, 5.6, 0), .06, .045, 6, dk)
	if fancy:
		for sd: float in [-1.0, 1.0]:
			m.cyl(p + Vector3(0, 5.1, 0), p + Vector3(0, 5.3, .7 * sd), .035, .03, 5, dk)
			m.kind = 4; m.ball(p + Vector3(0, 5.15, .75 * sd), Vector3.ONE * .20, Color("ffe2a8"), 8, 5); m.kind = 0
		var fl := inward * .12
		var fm := Color(["ff4f5e", "ffd23f", "19b3b8"][absi(int(p.z)) % 3])
		m.box(p + Vector3(0, 3.9, -.42), Vector3(.03, 1.1, .7), fm)
	else:
		m.cyl(p + Vector3(0, 5.55, 0), p + inward * 1.2 + Vector3(0, 5.75, 0), .04, .035, 5, dk)
		m.kind = 4; m.box(p + inward * 1.35 + Vector3(0, 5.7, 0), Vector3(.5, .10, .5), Color("ffc878")); m.kind = 0
	lamps.append(p + inward * 1.3 + Vector3(0, 5.3, 0))
	var g: MK = e.l; var q := p + inward * 1.4 + Vector3(0, .03 if not on_road(p.x + inward.x * 1.4, p.z + inward.z * 1.4) else -.06, 0); var r := 5.2
	g.quad(q + Vector3(-r, 0, r), q + Vector3(r, 0, r), q + Vector3(r, 0, -r), q + Vector3(-r, 0, -r), Color("ff9a4a").darkened(.35))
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

func shell(m: MK, w: float, d: float, h: float, z0: float, style: int, side: int, col: Color, sd: float) -> void:
	var x := w * .5
	wall(m, Vector3(x, 0, z0), Vector3(-x, 0, z0), h, style, col, sd)
	wall(m, Vector3(-x, 0, z0 + d), Vector3(x, 0, z0 + d), h, 1 if style == 4 else style, col, fmod(sd + .37, 1.0))
	wall(m, Vector3(-x, 0, z0), Vector3(-x, 0, z0 + d), h, side, col, fmod(sd + .61, 1.0))
	wall(m, Vector3(x, 0, z0 + d), Vector3(x, 0, z0), h, side, col, fmod(sd + .83, 1.0))

## Generic plot. Returns the building record.
func plot(kind: String, pos: Vector3, out: Vector3, w: float, o := {}) -> Dictionary:
	var xf := out_xf(pos, out)
	var e := c(pos); var f: MK = e.f; var t: MK = e.t
	f.xf = xf; t.xf = xf; t.kind = 0
	var sd := rng.randf_range(.02, .97)
	var dodgy: bool = o.get("dodgy", false)
	var h := 6.0; var d := 9.0; var z0 := 0.0; var price := 30000; var tier := 1
	var door := Vector3(w * .5 - 1.1, 0, 0); var dc := Color([ "b3202f", "2a3560", "2d6f5a", "15151f", "ffd23f", "19808a", "6b2350"][rng.randi() % 7])
	match kind:
		"terr":
			z0 = 2.2; d = 8.5; h = 5.8
			var col := Color(BRICK[rng.randi() % 5]) if rng.randf() < .7 else Color((DRAB if dodgy else PASTEL)[rng.randi() % 5])
			var st := 1 if col.r < .75 and not (col.to_html(false) in DRAB) else 0
			shell(f, w, d, h, z0, 1 if st == 1 else 7 if false else 1, 8 if st == 1 else 0, col, sd)
			roof(f, w, d, h, z0, 2.5, "gable", 9, Color("5d6274") if rng.randf() < .7 else Color("9a4a35"), sd, col, 1)
			_chimney(t, Vector3(w * .5 - .1, h + 2.2, z0 + d * .5), col)
			if not dodgy: _bay(f, t, -w * .5 + 1.75, z0, 2.5, 3.0, col, sd)
			f.kind = 8.0 + sd; f.noline = w - 1.3
			f.box(Vector3(-.55, .42, .12), Vector3(w - 1.3, .84, .22), col.darkened(.12)); col_box(xf * Vector3(-.55, .42, .12), Vector3(w - 1.3, .84, .25), xf.basis.get_euler().y)
			if dodgy and rng.randf() < .55: _junk(t, Vector3(-w * .5 + 1.6, 0, 1.2))
			price = int(lerpf(17000, 26000, sd)) if dodgy else int(lerpf(30000, 42000, sd))
		"semi":
			z0 = 5.5; d = 8.5; h = 5.6; var col := Color((DRAB if dodgy else PASTEL)[rng.randi() % 5])
			shell(f, w, d, h, z0, 3, 0, col, sd)
			roof(f, w, d, h, z0, 2.6, "hip", 10, Color("9a4a35") if rng.randf() < .6 else Color("6a4438"), sd, col, 0)
			_chimney(t, Vector3(0, h + 2.3, z0 + d * .5), Color("97604a"))
			_garden(t, f, w, z0, sd, dodgy); tier = 2
			price = int(lerpf(34000, 52000, sd) * (.75 if dodgy else 1.0))
		"geo":
			z0 = 1.8; d = 12.0; h = 12.0 if sd < .7 else 9.0; var col := Color(PASTEL[int(sd * 97) % 9])
			shell(f, w, d, h, z0, 2, 0, col, sd)
			roof(f, w, d, h, z0, 0, "flat", 11, col, sd, col, 0)
			f.kind = 0.0 + sd; f.noline = 999
			f.box(Vector3(0, h + .12, z0 + d * .5), Vector3(w + .3, .30, d + .4), col.lightened(.3))
			f.box(Vector3(0, h + .55, z0 + .15), Vector3(w, .7, .3), col.lightened(.12))
			f.box(Vector3(0, 3.02, z0 - .12), Vector3(w, .16, .30), col.lightened(.25))
			_bay(f, t, -w * .5 + 2.1, z0, 2.9, h - 3.0, col, sd, 2)
			for q in 9: # wrought balcony
				t.box(Vector3(-w * .5 + 3.8 + q * (w - 4.4) / 8.0, 3.55, z0 - .75), Vector3(.03, .9, .03), Color("15151f"))
			t.box(Vector3(w * .5 - (w - 4.4) * .5 - .5, 4.0, z0 - .75), Vector3(w - 4.3, .05, .05), Color("15151f")); t.box(Vector3(w * .5 - (w - 4.4) * .5 - .5, 3.08, z0 - .40), Vector3(w - 4.3, .08, .8), col.lightened(.2))
			_railing(t, w, .15); tier = 4
			price = int(lerpf(96000, 165000, sd))
		"cott":
			z0 = .9; d = 7.5; h = 5.4; var col := Color(PASTEL[int(sd * 131) % 9])
			shell(f, w, d, h, z0, 7, 0, col, sd)
			roof(f, w, d, h, z0, 2.6, "gable", 9, Color("4f5468"), sd, col, 0)
			_chimney(t, Vector3(-w * .5 + .4, h + 2.2, z0 + d * .5), Color("97604a")); tier = 3
			for q in 2: _pot(t, Vector3(w * .5 - 1.9 - q * 2.2, 0, .55))
			price = int(lerpf(52000, 78000, sd))
		"villa":
			z0 = 9.0; d = 10.0; h = 6.4; var col := Color(["f6f3ea", "f3e3c3", "e9f0f2", "fdfaf0"][rng.randi() % 4])
			shell(f, w, d, h, z0, 5 if sd > .6 else 2, 0, col, sd)
			if sd > .6: roof(f, w, d, h, z0, 0, "flat", 11, col, sd, col, 0)
			else: roof(f, w, d, h, z0, 3.0, "hip", 9, Color("4f5468"), sd, col, 0)
			_garden(t, f, w + 5, z0, sd, false)
			f.kind = 2.0 + sd; f.box(Vector3(w * .5 + 2.0, 1.5, z0 + 3), Vector3(4, 3, 6), col.darkened(.05)); col_box(xf * Vector3(w * .5 + 2.0, 1.5, z0 + 3), Vector3(4, 3, 6), xf.basis.get_euler().y)
			tier = 5; door.x = 0; price = int(lerpf(190000, 420000, sd))
		"shop", "pub":
			z0 = 0.0; d = 11.0; h = 9.0 if sd < .6 else 6.0
			var up := Color((PASTEL + BRICK)[int(sd * 197) % 14]); var sc := Color(o.get("col", SHOPC[int(sd * 83) % 8]))
			shell(f, w, d, h, z0, 4, 8 if up.r < .72 else 0, up, sd)
			roof(f, w, d, h, z0, 2.2, "gable", 9, Color("5d6274"), sd, up, 1)
			f.kind = 0.0 + sd; f.noline = 999
			f.box(Vector3(0, 3.0, -.10), Vector3(w - .15, .72, .30), sc); f.box(Vector3(0, 3.42, -.16), Vector3(w - .1, .12, .45), sc.lightened(.25))
			f.box(Vector3(0, .2, -.04), Vector3(w - .1, .4, .12), sc.darkened(.25))
			for s: float in [-1.0, 1.0]: f.box(Vector3(s * (w * .5 - .14), 1.4, -.08), Vector3(.24, 2.8, .22), sc.darkened(.1))
			if o.has("name"): sign3(o.name.to_upper(), xf, Vector3(0, 3.0, -.27), .52, Color(o.get("ink", "ffffff")), w - .6)
			if kind == "shop" and sd > .35 and not o.get("noawn", false): _awning(t, w - .5, sc)
			if kind == "pub":
				t.box(Vector3(w * .5 - .1, 4.6, -.75), Vector3(.05, .05, 1.4), Color("15151f")); t.box(Vector3(w * .5 - .1, 4.05, -1.0), Vector3(.06, .95, .75), Color("ffd23f"))
				for q in 3: _pot(t, Vector3(-w * .3 + q * w * .3, 0, -.45), true)
			door.x = 0; tier = 0; price = 0; dc = sc.darkened(.35)
		"big":
			z0 = 0.0; d = o.d; h = o.h; var col := Color(o.col)
			shell(f, w, d, h, z0, o.get("style", 5), o.get("side", o.get("style", 5)), col, sd)
			roof(f, w, d, h, z0, o.get("rh", 0.0), o.get("roof", "flat"), o.get("rs", 11), Color(o.get("rc", "5d6274")), sd, col, 0)
			f.kind = 0.0 + sd; f.noline = 999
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
		t.box(Vector3(door.x, 1.12, z0 - .02), Vector3(dw + .24, 2.36, .10), Color("efe9da")); t.box(Vector3(door.x, 1.06, z0 - .06), Vector3(dw, 2.12, .10), dc)
		t.kind = 4; t.box(Vector3(door.x, 1.72, z0 - .115), Vector3(dw * .55, .42, .03), Color("ffd89a") if tier > 0 else Color("fff0c8")); t.kind = 0
		t.box(Vector3(door.x, .06, z0 - .30), Vector3(dw + .4, .14, .55), Color("a9a9b4"))
	col_box(xf * Vector3(0, h * .5, z0 + d * .5), Vector3(w, h, d), xf.basis.get_euler().y)
	f.xf = Transform3D.IDENTITY; t.xf = Transform3D.IDENTITY
	var street: String = o.get("street", "")
	num[street] = num.get(street, 0) + 1
	var b := {id = buildings.size(), kind = kind, addr = "%d %s" % [num[street], street], price = int(price / 250.0) * 250, pos = xf * Vector3(0, 0, z0 + d * .5), door = xf * Vector3(door.x, 0, z0 - 1.0), out = out, w = w, d = d, h = h, tier = tier, name = o.get("name", ""), place = o.get("place", ""), dodgy = dodgy}
	buildings.append(b)
	if b.place != "": places[b.place] = {name = b.name, pos = b.door, out = out, kind = o.get("pk", b.place), b = b.id}
	return b

func _chimney(t: MK, p: Vector3, col: Color) -> void:
	t.box(p, Vector3(.55, 1.7, 1.0), col.darkened(.1)); t.box(p + Vector3(0, .85, 0), Vector3(.68, .12, 1.12), col.darkened(.3))
	for q in 3: t.cyl(p + Vector3(0, .9, -.3 + q * .3), p + Vector3(0, 1.3, -.3 + q * .3), .10, .08, 6, Color("b5684a"))

func _bay(f: MK, t: MK, x: float, z: float, w: float, h: float, col: Color, sd: float, style := 1) -> void:
	var a := Vector3(x + w * .5, 0, z); var b := Vector3(x + w * .5 - .6, 0, z - .8); var c2 := Vector3(x - w * .5 + .6, 0, z - .8); var d := Vector3(x - w * .5, 0, z)
	wall(f, a, b, h, style, col.lightened(.05), sd); wall(f, b, c2, h, style, col.lightened(.05), fmod(sd + .2, 1.0)); wall(f, c2, d, h, style, col.lightened(.05), fmod(sd + .4, 1.0))
	var up := Vector3(0, h, 0); var ap := Vector3(x, h + .55, z)
	t.kind = 0
	for q in [[a, b], [b, c2], [c2, d]]: t.tri(q[0] + up, q[1] + up, ap, Color("4f5468") if style == 1 else col.lightened(.25))

func _garden(t: MK, f: MK, w: float, z0: float, sd: float, dodgy: bool) -> void:
	var hc := Color("3f7d4a") if not dodgy else Color("6a7a45")
	if sd < .5 or not dodgy:
		for s: float in [-1.0, 1.0]:
			var L := w * .5 - 1.0
			if s > 0: L -= .8
			t.box(Vector3(s * (w * .25 + .4), .5, .25), Vector3(L, 1.0, .6), hc, Vector2(.97, .8), hc.lightened(.15))
	if not dodgy: _tree(t, Vector3(-w * .5 + 1.2, 0, z0 * .5), .65)
	t.box(Vector3(w * .5 - 1.1, .02, z0 * .5), Vector3(1.2, .05, z0), Color("b8b3a8"))

func _railing(t: MK, w: float, z: float) -> void:
	var n := int(w / .32)
	for q in n:
		if absf(-w * .5 + q * .32 - (w * .5 - 1.1)) < .7: continue
		t.box(Vector3(-w * .5 + q * .32, .5, z), Vector3(.035, 1.0, .035), Color("15151f"))
	t.box(Vector3(-.9, .95, z), Vector3(w - 1.8, .05, .05), Color("15151f"))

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

func _junk(t: MK, p: Vector3) -> void:
	match rng.randi() % 3:
		0: t.box(p + Vector3(0, .22, 0), Vector3(1.5, .4, .7), Color("7a5a42")); t.box(p + Vector3(0, .6, .3), Vector3(1.5, .5, .2), Color("7a5a42"))
		1:
			for q in 3: t.ball(p + Vector3(q * .45 - .4, .25, 0), Vector3(.28, .27, .26), Color("15151f"), 7, 5)
		2: t.box(p + Vector3(0, .42, 0), Vector3(.6, .85, .6), Color("e9e4d2"))

func _tree(t: MK, p: Vector3, s := 1.0) -> void:
	var gp := t.xf * p; trees.append(gp)
	var g := Color(["3f8a50", "57994a", "2f7550", "7aa845"][rng.randi() % 4])
	t.kind = 0; t.cyl(p, p + Vector3(0, 2.2 * s, 0), .17 * s, .12 * s, 6, Color("6b4a38"))
	for q in 4:
		var a := q * 1.7 + p.x; var r := (1.25 - q * .16) * s
		t.ball(p + Vector3(cos(a) * .7 * s * float(q > 0), (2.6 + q * .5) * s, sin(a) * .7 * s * float(q > 0)), Vector3(r, r * .85, r), g.lightened(q * .06), 8, 6)

# ------------------------------------------------------------- blocks
func _street(side: String, k: int, r: int) -> String:
	match side:
		"n": return EW_N[r]
		"s": return EW_N[r + 1]
		"w": return NS_N[k]
	return NS_N[k + 1]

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
	var n := int((L + gap) / (W + gap))
	if n < 1: return
	if gap == 0.0: W = L / n
	var nm: Array = o.get("names", [])
	for i in n:
		var t := L0 + (W + gap) * (i + .5) - gap * .5 + (L - n * (W + gap) + gap) * .5
		var p := a + d * t
		var q := o.duplicate(); q.street = street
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
			blocks.append(Rect2(x0 + 1.5, z0 + 1.5, x1 - x0 - 3.0, z1 - z0 - 3.0))
			var S := func(s: String) -> String: return _street(s, k, r)
			var bk := Vector2i(k, r); var green := "5f9a4c"
			match bk:
				Vector2i(0, 0):
					_ware(rc, "Kippax Cold Storage", "6d7a8c"); green = ""
				Vector2i(1, 0):
					_gull_court(Vector3(rc.position.x + 1.0, 0, -284)); front("w", rc, "terr", S.call("w"), {dodgy = true, inset = 0.0, from = .72, to = .99})
					front("n", rc, "terr", S.call("n"), {dodgy = true, from = .16}); front("e", rc, "semi", S.call("e"), {dodgy = true, inset = 13.0}); front("s", rc, "terr", S.call("s"), {dodgy = true, from = .14}); green = "6f8a4a"
				Vector2i(2, 0): for s in "nsew": front(s, rc, "semi", S.call(s), {dodgy = s in "nw", inset = 0.0 if s in "ns" else 16.0})
				Vector2i(3, 0): for s in "nsew": front(s, rc, "semi", S.call(s), {inset = 0.0 if s in "ns" else 16.0})
				Vector2i(4, 0): front("w", rc, "villa", S.call("w"), {}); front("e", rc, "geo", S.call("e"), {})
				Vector2i(0, 1):
					plot("big", Vector3(rc.get_center().x + 4, 0, rc.position.y + 26), Vector3(0, 0, -1), 34, {d = 18, h = 5.5, style = 5, side = 6, col = "cfd6e4", name = "Kingfisher Motors", place = "dealer", scol = "2a3560", street = S.call("n")})
					gquad(rc.position.x, rc.position.y, rc.end.x, rc.position.y + 25, .02, 5, "6a6e7c", 1.0, [Vector2(0, 5), Vector2(80, 5), Vector2(80, -5), Vector2(0, -5)])
					front("s", rc, "terr", S.call("s"), {dodgy = true})
				Vector2i(1, 1): for s in "nsew": front(s, rc, "terr", S.call(s), {dodgy = true, inset = 0.0 if s in "ns" else 12.0})
				Vector2i(2, 1):
					plot("big", Vector3(rc.get_center().x, 0, rc.end.y - 14), Vector3(0, 0, 1), 46, {d = 12, h = 6.0, style = 1, side = 8, col = "a4553e", roof = "gable", rh = 3.2, rs = 9, name = "Wexmouth Station", place = "station", scol = "15151f", street = S.call("s"), sy = 4.6})
					_station(rc); green = "8a8778"
				Vector2i(3, 1): for s in "nsew": front(s, rc, "semi" if s in "nw" else "terr", S.call(s), {inset = 0.0 if s in "ns" else 16.0})
				Vector2i(0, 2): for s in "nsew": front(s, rc, "semi", S.call(s), {inset = 0.0 if s in "ns" else 16.0})
				Vector2i(1, 2):
					plot("big", Vector3(rc.end.x - 34, 0, rc.get_center().y - 6), Vector3(1, 0, 0), 46, {d = 30, h = 6.2, style = 6, side = 6, col = "f2efe6", name = "Costless", place = "costless", scol = "ff4f5e", ink = "ffd23f", sy = 4.9, sz = 1.7, street = S.call("e")})
					gquad(rc.end.x - 32, rc.position.y + 4, rc.end.x, rc.end.y - 4, .02, 5, "6a6e7c", 1.0, [Vector2(0, 7), Vector2(29, 7), Vector2(29, -7), Vector2(0, -7)]); _trolleys(rc); green = "7f9a5a"
				Vector2i(2, 2):
					plot("big", Vector3(rc.end.x - 12, 0, rc.get_center().y), Vector3(1, 0, 0), 60, {d = 18, h = 9.0, style = 5, side = 5, col = "c9b08a", name = "Wexmouth College", place = "college", scol = "19808a", street = S.call("e")})
					front("w", rc, "terr", S.call("w"), {})
				Vector2i(0, 3):
					plot("big", Vector3(rc.end.x - 16, 0, rc.get_center().y), Vector3(1, 0, 0), 56, {d = 22, h = 15.0, style = 5, side = 5, col = "dfe7ea", name = "Wexmouth General", place = "hospital", scol = "3f63c9", street = S.call("e")})
				Vector2i(1, 3): _park(rc)
				Vector2i(2, 3):
					plot("big", Vector3(rc.position.x + 4, 0, rc.get_center().y - 14), Vector3(-1, 0, 0), 30, {d = 14, h = 9.0, style = 5, side = 8, col = "a9b4c6", name = "Police", place = "police", scol = "2a3560", street = S.call("w")})
					front("e", rc, "shop", S.call("e"), {names = [{name = "Hartley & Crumb Estates", place = "estate", col = "2d6f5a", ink = "ffe9a8"}, {name = "Wexmouth Savings", place = "bank", col = "2a3560"}, {name = "Job Centre", place = "jobs", col = "19808a", ink = "ffd23f"}, {name = "Threadbare", place = "clothes", col = "15151f", ink = "ff9ecb"}, {name = "Fade Away Barbers", place = "barber", col = "b3202f"}, {name = "Home Truths Furniture", place = "furniture", col = "d9772f"}, {name = "Pike & Daughters Law", place = "law", col = "3a2a20", ink = "ffd23f"}, {name = "Saltwire Digital", place = "tech", col = "15151f", ink = "7bffd0"}], filler = filler})
					front("s", rc, "shop", S.call("s"), {filler = filler, to = .8})
				Vector2i(3, 3):
					front("w", rc, "shop", S.call("w"), {names = [{name = "The Salty Plaice", place = "chippy", col = "19808a", ink = "ffd23f"}, {name = "Bean Machine", place = "cafe", col = "6b3a20"}, {name = "Cash Cow Pawnbrokers", place = "pawn", col = "ffd23f", ink = "15151f"}, {name = "Vape Escape", place = "vape", col = "6b2350", ink = "7bffd0"}, {name = "Booze Brothers", place = "offie", col = "b3202f", ink = "ffd23f"}, {name = "Gale's Hardware", place = "hardware", col = "2d6f5a"}, {name = "Kebabylon", place = "kebab", col = "b3202f", ink = "ffd23f"}, {name = "Spin Cycle Launderette", place = "launderette", col = "3f63c9"}], filler = filler})
					front("s", rc, "shop", S.call("s"), {filler = filler, from = .2}); front("e", rc, "terr", S.call("e"), {inset = 12.0})
				Vector2i(3, 2): front("w", rc, "shop", S.call("w"), {filler = filler}); front("e", rc, "terr", S.call("e"), {}); 
				Vector2i(0, 4): for s in "nse": front(s, rc, "semi", S.call(s), {inset = 0.0 if s in "ns" else 16.0})
				Vector2i(1, 4): for s in "nsew": front(s, rc, "terr", S.call(s), {inset = 0.0 if s in "ns" else 12.0})
				Vector2i(2, 4):
					plot("big", Vector3(rc.end.x - 5, 0, rc.get_center().y - 12), Vector3(1, 0, 0), 34, {d = 20, h = 9.0, style = 2, side = 2, col = "f3e3c3", name = "Wexmouth Library", place = "library", scol = "6b2350", ink = "ffe9a8", street = S.call("e"), roof = "hip", rh = 3.5, rs = 9})
					front("e", rc, "shop", S.call("e"), {names = [{name = "The Iron Kipper Gym", place = "gym", col = "15151f", ink = "ff4f5e"}], from = .70, to = .99}); front("w", rc, "terr", S.call("w"), {}); front("s", rc, "cott", S.call("s"), {from = .12, to = .82})
				Vector2i(3, 4): front("s", rc, "cott", S.call("s"), {from = .28}); front("s", rc, "shop", S.call("s"), {to = .26, names = [{name = "The Drowned Rat", place = "pub", pub = true, col = "15151f", ink = "ffd23f"}, {name = "Neon Herring", place = "club", col = "ff4f8e", ink = "ffffff", noawn = true}]}); front("n", rc, "terr", S.call("n"), {}); front("e", rc, "terr", S.call("e"), {inset = 12.0})
				_: front("w", rc, "terr", S.call("w"), {}); 
			if k == 4 and r > 0:
				var zz: float = ZS[r] + 9.0
				while zz < ZS[r + 1] - 9.0:
					var sl: float = 0.0007 * (zz + 60.0)
					if not (r == 2 and false): plot("geo", Vector3(esp(zz + 3.7) - HW - PW, 0, zz + 3.7), Vector3(1, 0, -sl).normalized(), 7.4, {street = NS_N[5]})
					zz += 7.42
			if green != "": gquad(rc.position.x, rc.position.y, rc.end.x, rc.end.y, .012, 0, green)
			else: gquad(rc.position.x, rc.position.y, rc.end.x, rc.end.y, .012, 5, "6a6e7c", 1.0, [Vector2(0, 20), Vector2(80, 20), Vector2(80, -20), Vector2(0, -20)])
			if bk != Vector2i(1, 3) and green != "":
				for q in 5: _yard(rc)
			_street_bits(rc)

func _yard(rc: Rect2) -> void:
	var p := Vector3(rng.randf_range(rc.position.x + 22, rc.end.x - 22), 0, rng.randf_range(rc.position.y + 22, rc.end.y - 22))
	for b in buildings.slice(-60): if Vector2(b.pos.x - p.x, b.pos.z - p.z).length() < maxf(b.w, b.d) * .6 + 2.0: return
	_tree(c(p).t, p, rng.randf_range(.9, 1.4)); col_box(p + Vector3(0, 1, 0), Vector3(.4, 2, .4))

func _street_bits(rc: Rect2) -> void:
	var t: MK = c(Vector3(rc.position.x, 0, rc.position.y)).t; t.kind = 0
	var p := Vector3(rc.position.x - PW + .7, 0, rc.position.y + 9)
	match rng.randi() % 4:
		0: # phone box
			t.box(p + Vector3(0, 1.15, 0), Vector3(.9, 2.3, .9), Color("c4202f")); t.box(p + Vector3(0, 2.4, 0), Vector3(1.0, .25, 1.0), Color("c4202f"), Vector2(.8, .8))
			t.kind = 4
			for a in 4: t.box(p + Basis(Vector3.UP, a * PI / 2) * Vector3(0, 1.2, .455), Vector3(.62, 1.7, .01) if a % 2 == 0 else Vector3(.01, 1.7, .62), Color("bfe3ea"))
			t.kind = 0; col_box(p + Vector3(0, 1.15, 0), Vector3(.9, 2.3, .9))
		1: t.cyl(p, p + Vector3(0, 1.3, 0), .25, .25, 10, Color("c4202f")); t.cyl(p + Vector3(0, 1.3, 0), p + Vector3(0, 1.42, 0), .30, .22, 10, Color("a01828")); t.box(p + Vector3(-.24, 1.1, 0), Vector3(.05, .06, .28), Color("15151f")); col_box(p + Vector3(0, .7, 0), Vector3(.5, 1.4, .5))
		2: t.cyl(p, p + Vector3(0, .95, 0), .26, .30, 8, Color("1f3a30")); t.cyl(p + Vector3(0, .95, 0), p + Vector3(0, 1.1, 0), .32, .2, 8, Color("15151f"))
		3: t.box(p + Vector3(0, .45, 0), Vector3(.45, .08, 1.6), Color("8a5a3a")); t.box(p + Vector3(.2, .75, 0), Vector3(.08, .45, 1.6), Color("8a5a3a")); t.box(p + Vector3(0, .22, .6), Vector3(.4, .4, .08), Color("15151f")); t.box(p + Vector3(0, .22, -.6), Vector3(.4, .4, .08), Color("15151f"))
	var p2 := Vector3(rc.end.x + PW - .8, 0, rc.end.y - 14)
	var t2: MK = c(p2).t; t2.kind = 0
	for q in 5: t2.box(p2 + Vector3(0, .5, q * 1.5), Vector3(.05, 1.0, .05), Color("8d929f"))
	t2.box(p2 + Vector3(0, .95, 3), Vector3(.05, .06, 6), Color("8d929f")); t2.box(p2 + Vector3(0, .5, 3), Vector3(.05, .05, 6), Color("8d929f"))

func _pave(k: int, r: int, x0: float, x1: float, z0: float, z1: float) -> void:
	var pc := "b9b4ac" if r != 3 else "c9b9a4"
	var n := 8 if k == 4 else 2
	for i in n:
		var a := lerpf(z0, z1, float(i) / n); var b := lerpf(z0, z1, float(i + 1) / n)
		var m: MK = c(Vector3(x0 + 20, 0, a + 3)).g; m.kind = 2; m.noline = 1
		var xa := x1 if k < 4 else esp(a) - HW; var xb := x1 if k < 4 else esp(b) - HW
		m.quad(Vector3(x0, 0, b), Vector3(xb, 0, b), Vector3(xa, 0, a), Vector3(x0, 0, a), Color(pc))
		m.kind = 2
		var dn := Vector3(0, -.13, 0); var kc := Color("8f8b86")
		m.quad(Vector3(x0, 0, a) + dn, Vector3(x0, 0, b) + dn, Vector3(x0, 0, b), Vector3(x0, 0, a), kc); m.quad(Vector3(xb, 0, b) + dn, Vector3(xa, 0, a) + dn, Vector3(xa, 0, a), Vector3(xb, 0, b), kc)
		if i == 0: m.quad(Vector3(xa, 0, a) + dn, Vector3(x0, 0, a) + dn, Vector3(x0, 0, a), Vector3(xa, 0, a), kc)
		if i == n - 1: m.quad(Vector3(x0, 0, b) + dn, Vector3(xb, 0, b) + dn, Vector3(xb, 0, b), Vector3(x0, 0, b), kc)

func _ware(rc: Rect2, nm: String, col: String) -> void:
	for q in 2:
		plot("big", Vector3(rc.position.x + 22 + q * 42, 0, rc.position.y + 14), Vector3(0, 0, -1), 34, {d = 30, h = 8.0, style = 6, side = 6, col = [col, "8c6a5a"][q], roof = "gable", rh = 2.4, rs = 9, rc = "7d8494", name = [nm, "Tidewell Haulage"][q], place = ["storage", "haulage"][q], scol = "15151f", ink = "ffd23f", street = "Gallows Lane", sy = 5.4})
	var t: MK = c(Vector3(rc.position.x + 20, 0, rc.end.y - 14)).t; t.kind = 0
	for q in 7:
		var p := Vector3(rc.position.x + 8 + q * 11, 1.3, rc.end.y - 12); var cc := Color(["b3202f", "2a3560", "d9772f", "2d6f5a", "19808a"][q % 5])
		t.box(p, Vector3(2.5, 2.6, 6.2), cc); col_box(p, Vector3(2.5, 2.6, 6.2))
		if q % 3 == 1: t.box(p + Vector3(.2, 2.6, 0), Vector3(2.5, 2.6, 6.2), cc.lightened(.15))

func _trolleys(rc: Rect2) -> void:
	var p := Vector3(rc.end.x - 27, 0, rc.get_center().y + 6); var t: MK = c(p).t; t.kind = 0
	for q in 5: t.box(p + Vector3(0, .62, q * .35), Vector3(.55, .45, .8), Color("cfd6e4"), Vector2(1.1, 1.05)); t.box(p + Vector3(0, .2, q * .35), Vector3(.5, .05, .7), Color("8d929f"))
	t.box(p + Vector3(0, 2.2, .8), Vector3(1.6, .08, 3.4), Color("ff4f5e"))
	for s: float in [-1.0, 1.0]: t.box(p + Vector3(.75 * s, 1.1, .8), Vector3(.06, 2.2, 3.2), Color("cfd6e4"))
	col_box(p + Vector3(0, 1, .8), Vector3(1.6, 2, 3.4))

func _station(rc: Rect2) -> void:
	var ctr := rc.get_center(); var t: MK = c(Vector3(ctr.x, 0, ctr.y - 12)).t; t.kind = 0
	var z := rc.position.y + 24
	gquad(rc.position.x, z + 4, rc.end.x, z + 12, .05, 9, "c9b9a4")
	for s: float in [-1.0, 1.0]: t.box(Vector3(ctr.x, .12, z + s * .72), Vector3(rc.size.x, .12, .10), Color("9aa3b8"))
	for q in int(rc.size.x / .9): t.box(Vector3(rc.position.x + q * .9, .04, z), Vector3(.25, .08, 2.4), Color("6b4a38"))
	for q in 3: # parked train
		var p := Vector3(rc.position.x + 14 + q * 21.0, 2.0, z)
		t.kind = 3; t.box(p, Vector3(20.2, 2.9, 2.7), Color("ffd23f") if q == 0 else Color("2a3560"), Vector2(1, .86)); t.kind = 4
		for w in 8:
			for s: float in [-1.0, 1.0]: t.box(p + Vector3(-8.6 + w * 2.45, .35, s * 1.27), Vector3(1.6, .9, .06), Color("ffe2a8"))
		t.kind = 0; col_box(p, Vector3(20.2, 3, 2.7))

func _park(rc: Rect2) -> void:
	var ctr := rc.get_center(); var p := Vector3(ctr.x, 0, ctr.y); var m: MK = c(p).g; var t: MK = c(p).t
	m.kind = 9; m.noline = 1
	m.quad(Vector3(rc.position.x, .03, ctr.y + 2), Vector3(rc.end.x, .03, ctr.y + 2), Vector3(rc.end.x, .03, ctr.y - 2), Vector3(rc.position.x, .03, ctr.y - 2), Color("d8c7a4"))
	m.quad(Vector3(ctr.x - 2, .032, rc.end.y), Vector3(ctr.x + 2, .032, rc.end.y), Vector3(ctr.x + 2, .032, rc.position.y), Vector3(ctr.x - 2, .032, rc.position.y), Color("d8c7a4"))
	var lake := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 1; cy.bottom_radius = 1; cy.height = .02; lake.mesh = cy; lake.scale = Vector3(17, 1, 13); lake.position = p + Vector3(-22, .045, 22); lake.material_override = Mats.named("sea"); add_child(lake)
	t.kind = 0
	for q in 34: var a := TAU * q / 34; t.ball(p + Vector3(-22 + cos(a) * 17.2, .02, 22 + sin(a) * 13.2), Vector3(.8, .28, .7), Color("a9a9b4"), 6, 4)
	col_box(p + Vector3(-22, .5, 22), Vector3(27, 1.4, 20))
	# bandstand
	t.cyl(p, p + Vector3(0, .5, 0), 4.6, 4.6, 8, Color("e9e4d2"))
	for q in 8: var a := TAU * (q + .5) / 8; t.cyl(p + Vector3(cos(a) * 4.0, .5, sin(a) * 4.0), p + Vector3(cos(a) * 4.0, 3.4, sin(a) * 4.0), .07, .07, 6, Color("19808a"))
	t.cyl(p + Vector3(0, 3.4, 0), p + Vector3(0, 5.2, 0), 5.0, .2, 8, Color("ff4f5e")); t.cyl(p + Vector3(0, 3.25, 0), p + Vector3(0, 3.42, 0), 5.0, 5.0, 8, Color("f4f1ea"))
	col_box(p + Vector3(0, .25, 0), Vector3(7, .5, 7))
	places["park"] = {name = "Greenhill Park", pos = p + Vector3(0, 0, 9), out = Vector3(0, 0, 1), kind = "park", b = -1}
	for q in 26:
		var a := rng.randf() * TAU; var r := rng.randf_range(14, 38); var g := p + Vector3(cos(a) * r, 0, sin(a) * r)
		if absf(g.x - p.x) < 4 or absf(g.z - p.z) < 4 or Vector2((g.x - p.x + 22) / 20, (g.z - p.z - 22) / 16).length() < 1.0: continue
		_tree(t, g, rng.randf_range(1.0, 1.7)); col_box(g + Vector3(0, 1, 0), Vector3(.5, 2, .5))
	for q in 6: var b := p + Vector3(10 if q % 2 else -10, 0, -14 + q * 5.5); t.kind = 0; t.box(b + Vector3(0, .45, 0), Vector3(.5, .08, 1.7), Color("8a5a3a")); t.box(b + Vector3(.22, .75, 0), Vector3(.07, .45, 1.7), Color("8a5a3a")); t.box(b + Vector3(0, .22, 0), Vector3(.4, .42, 1.2), Color("15151f"))

func _gull_court(pos: Vector3) -> void:
	# deck-access council block; the player's flat is 2B on the first deck
	var out := Vector3(-1, 0, 0); var xf := out_xf(pos, out); var rot := xf.basis.get_euler().y
	var e := c(pos); var f: MK = e.f; var t: MK = e.t; f.xf = xf; t.xf = xf; t.kind = 0
	var w := 34.0; var d := 9.0; var col := Color("b3a48e"); var z := 2.0
	shell(f, w, d, 9.0, z, 3, 8, col, .33); roof(f, w, d, 9.0, z, 0, "flat", 11, col, .3, col, 0)
	f.kind = .4; f.noline = 999
	f.box(Vector3(0, 9.3, z + d * .5), Vector3(w + .4, .6, d + .4), Color("8a7d6c"))
	f.box(Vector3(-w * .5 - 2, 5.4, z + 3), Vector3(4, 10.8, 5), Color("8f8272")); col_box(xf * Vector3(-w * .5 - 2, 5.4, z + 3), Vector3(4, 10.8, 5), rot)
	for fl in 3:
		var y := fl * 3.0
		if fl > 0:
			t.box(Vector3(0, y - .1, z - .85), Vector3(w, .2, 1.9), Color("9a9186"))
			t.box(Vector3(0, y + .5, z - 1.75), Vector3(w, .9, .08), Color("3f8f90") if fl == 1 else Color("d0733f")); t.box(Vector3(0, y + 1.0, z - 1.75), Vector3(w, .08, .14), Color("5d6274"))
			for q in 6: t.box(Vector3(-w * .5 + q * w / 5.0, y - 1.6, z - 1.7), Vector3(.22, 3.0, .22), Color("8a7d6c"))
		for q in 5:
			var x := w * .5 - 3.0 - q * 6.8
			t.box(Vector3(x, y + 1.1, z - .03), Vector3(1.24, 2.3, .1), Color("e9e4d2")); t.box(Vector3(x, y + 1.03, z - .08), Vector3(1.0, 2.05, .1), Color("ff4f5e") if (fl == 1 and q == 1) else Color(["2a3560", "2d6f5a", "6b2350", "7a5a42"][(q + fl) % 4]))
			t.kind = 4; t.box(Vector3(x + .9, y + 2.35, z - .1), Vector3(.22, .22, .14), Color("ffc878")); t.kind = 0
	# stairs up to deck 1
	for q in 15: t.box(Vector3(w * .5 + 7.0 - q * .5 + .0 - .25, .1 + q * .2, z - .85), Vector3(.5, .2 + .02, 1.8), Color("a9a194"))
	t.box(Vector3(w * .5 + 3.5, 1.0, z + .1), Vector3(7.0, 2.0, .1), Color("8a7d6c"))
	for s: float in [-1.0]:
		for q in 8: t.box(Vector3(w * .5 + 6.8 - q * .93, .6 + q * .372 + .0, z - 1.72), Vector3(.05, 1.1, .05), Color("5d6274"))
		t.cyl(Vector3(w * .5 + 7.0, 1.1, z - 1.72), Vector3(w * .5, 4.0, z - 1.72), .04, .04, 5, Color("5d6274"))
	sign3("GULL COURT", xf, Vector3(-w * .5 - 2, 8.4, z + .45), .75, Color("f4f1ea"), 3.6)
	sign3("2B", xf, Vector3(w * .5 - 9.8, 4.75, z - .15), .30, Color("fff3d0"))
	col_box(xf * Vector3(0, 4.5, z + d * .5), Vector3(w, 9, d), rot)
	col_box(xf * Vector3(0, 2.9, z - .85), Vector3(w, .2, 1.9), rot); col_box(xf * Vector3(0, 3.6, z - 1.78), Vector3(w, 1.3, .1), rot); col_box(xf * Vector3(-w * .5, 3.6, z - .85), Vector3(.1, 1.3, 1.9), rot)
	var ang := atan2(3.0, 7.5); var L := Vector2(7.5, 3.0).length()
	var s2 := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(L, .2, 1.9); s2.shape = bx
	s2.transform = xf * Transform3D(Basis(Vector3.BACK, -ang), Vector3(w * .5 + 3.72, 1.5 - .11, z - .85)); sbody.add_child(s2)
	col_box(xf * Vector3(w * .5 + 3.2, 2.4, z - 1.85), Vector3(6.0, 2.6, .08), rot); col_box(xf * Vector3(w * .5 + 3.5, 1.6, z + .2), Vector3(7.0, 3.2, .1), rot)
	f.xf = Transform3D.IDENTITY; t.xf = Transform3D.IDENTITY
	var b := {id = buildings.size(), kind = "flat", addr = "Flat 2B, Gull Court", price = 9500, pos = xf * Vector3(0, 0, z + 4), door = xf * Vector3(w * .5 - 9.8, 3.0, z - .9), out = out, w = w, d = d, h = 9.0, tier = 0, name = "Flat 2B", place = "flat", dodgy = true}
	buildings.append(b); places["flat"] = {name = "Flat 2B, Gull Court", pos = b.door, out = out, kind = "home", b = b.id}
	for q in 3: t.kind = 0; t.box(xf * Vector3(-10 + q * 1.3, .6, .4), Vector3(.9, 1.2, .8), Color(["2d6f5a", "3f4452", "3f63c9"][q]))
	t.box(xf * Vector3(2, .35, -.2), Vector3(.9, .7, 2.0), Color("8e5bd0")); t.box(xf * Vector3(2, .7, .35), Vector3(.25, .7, 2.0), Color("8e5bd0"))

# ------------------------------------------------------------- seafront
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
		if absf(z + 60) > 10 and int(z) % 50 > 12:
			for q in 5: t.box(Vector3(lerpf(a, b, q / 5.0) + 11.6, .5, z + q * 2.0), Vector3(.06, 1.0, .06), Color("19808a"))
			t.cyl(Vector3(a + 11.6, 1.0, z), Vector3(b + 11.6, 1.0, z1), .045, .045, 5, Color("19808a")); t.cyl(Vector3(a + 11.6, .55, z), Vector3(b + 11.6, .55, z1), .03, .03, 5, Color("19808a"))
			col_box(Vector3((a + b) * .5 + 11.6, .5, z + 5), Vector3(.1, 1.1, 10))
		if int(z) % 20 == 4 and absf(z + 60) > 14: # shelters/benches
			t.box(Vector3(a + 9.5, .45, z + 5), Vector3(.5, .08, 1.8), Color("8a5a3a")); t.box(Vector3(a + 9.3, .75, z + 5), Vector3(.07, .45, 1.8), Color("8a5a3a")); t.box(Vector3(a + 9.5, .22, z + 5), Vector3(.4, .42, 1.3), Color("19808a"))
		z = z1
	# beach huts
	var hc := ["ff4f5e", "ffd23f", "19b3b8", "f4f1ea", "3f63c9", "ff9ecb", "8fc63f"]
	for q in 24:
		var hz := -318.0 + q * 4.0; var p := Vector3(esp(hz) + 17.0, -.75, hz); var m: MK = c(p).t; m.kind = 0; m.xf = out_xf(p, Vector3(1, 0, 0)); var cc := Color(hc[q % 7])
		m.box(Vector3(0, 1.15, 1.2), Vector3(2.4, 2.3, 2.4), cc); m.box(Vector3(0, 1.05, -.02), Vector3(1.1, 1.9, .06), Color("f4f1ea") if q % 7 != 3 else Color("3f63c9"))
		for s: float in [-1.0, 1.0]: m.quad(Vector3(1.4 * s, 2.2, -.3 if s > 0 else 2.7), Vector3(1.4 * s, 2.2, 2.7 if s > 0 else -.3), Vector3(0, 3.2, 2.7 if s > 0 else -.3), Vector3(0, 3.2, -.3 if s > 0 else 2.7), Color("5d6274"), [], Vector3(s, 1.4, 0))
		m.tri(Vector3(1.2, 2.3, 0), Vector3(-1.2, 2.3, 0), Vector3(0, 3.15, 0), cc); m.tri(Vector3(-1.2, 2.3, 2.4), Vector3(1.2, 2.3, 2.4), Vector3(0, 3.15, 2.4), cc)
		m.xf = Transform3D.IDENTITY; col_box(p + Vector3(-1.2, 1.2, 0), Vector3(2.4, 2.4, 2.4))
	# deckchairs, windbreaks, Punch & Judy
	for q in 46:
		var dz := rng.randf_range(-200, 140); if absf(dz + 60) < 12: continue
		var dd := rng.randf_range(18, 42); var p := Vector3(esp(dz) + dd, 0, dz); p.y = height(p.x, p.z); var m: MK = c(p).t; m.kind = 0
		var cc := Color(hc[q % 7]); m.xf = Transform3D(Basis(Vector3.UP, rng.randf_range(-.6, .6) + PI / 2), p)
		if q % 3 < 2:
			for s in 4: var x := -.27 + s * .18; m.quad(Vector3(x + .18, .95, .45), Vector3(x, .95, .45), Vector3(x, .25, -.35), Vector3(x + .18, .25, -.35), cc if s % 2 == 0 else Color("f4f1ea"))
			for s: float in [-1.0, 1.0]: m.cyl(Vector3(.3 * s, .0, -.6), Vector3(.3 * s, 1.0, .5), .025, .025, 4, Color("c9a06a")); m.cyl(Vector3(.3 * s, .0, .5), Vector3(.3 * s, .6, -.3), .025, .025, 4, Color("c9a06a"))
		else:
			for s in 6: m.box(Vector3(-1.5 + s * .5, .55, 0), Vector3(.5, .9, .03), cc if s % 2 == 0 else Color("f4f1ea"))
		m.xf = Transform3D.IDENTITY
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
	gquad(-HW, 154.2, HW, 225.8, -.115, 1, "565a68", HW, [Vector2(-HW, 0), Vector2(HW, 0), Vector2(HW, 71), Vector2(-HW, 71)])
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
	# lifting bridge
	var t: MK = c(Vector3(0, 0, 190)).t; t.kind = 0
	for s: float in [-1.0, 1.0]:
		col_box(Vector3(7.4 * s, .5, 190), Vector3(.2, 1.6, 50)); t.box(Vector3(7.4 * s, 1.0, 190), Vector3(.1, .1, 50), Color("19808a")); t.box(Vector3(7.4 * s, -.5, 190), Vector3(.4, 1.0, 50), Color("19808a"))
		for q in 26: t.box(Vector3(7.4 * s, .5, 165 + q * 2.0), Vector3(.06, 1.0, .06), Color("19808a"))
		for zz: float in [182.0, 198.0]: t.box(Vector3(8.6 * s, 1.4, zz), Vector3(2.4, 7.0, 2.4), Color("d8c7a4")); t.cyl(Vector3(8.6 * s, 4.9, zz), Vector3(8.6 * s, 7.0, zz), 1.9, .1, 4, Color("4f5468"))
	# boats
	for q in 30:
		var x := -320.0 + q * 16.5
		if absf(x) < 14: continue
		var near := q % 2 == 0; _boat(Vector3(x + rng.randf_range(-3, 3), SEA, 171.0 if near else 209.0), rng.randf_range(.8, 1.3), q)
	var h := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(1100, 50); h.mesh = pm; h.position = Vector3(-300 + 26, SEA, 190); h.material_override = Mats.named("sea"); add_child(h)
	# south side
	for k in range(1, 4):
		var rc := Rect2(XS[k] + HW + PW, SZ[0] + HW + PW, XS[k + 1] - XS[k] - (HW + PW) * 2, SZ[1] - SZ[0] - (HW + PW) * 2)
		_pave(0, 9, XS[k] + HW, XS[k + 1] - HW, SZ[0] + HW, SZ[1] - HW); blocks.append(rc.grow(1.5))
		gquad(rc.position.x, rc.position.y, rc.end.x, rc.end.y, .012, 0, "5f9a4c")
		front("n", rc, "cott", EW_N[6], {}); front("s", rc, "villa" if k == 1 else ("cott" if k == 2 else "semi"), EW_N[7], {})
		for q in 6: _yard(rc)
	gquad(94.2, 225.8, 176, 330, .005, 0, "5f9a4c"); gquad(-340, 225.8, -204.2, 330, .005, 5, "6a6e7c", 1.0, [Vector2(0, 40), Vector2(130, 40), Vector2(130, -40), Vector2(0, -40)])
	plot("big", Vector3(-262, 0, 250), Vector3(0, 0, -1), 60, {d = 30, h = 9.0, style = 6, side = 6, col = "8c6a5a", roof = "gable", rh = 3, rs = 9, rc = "7d8494", name = "Wexmouth Docks", place = "docks", scol = "15151f", ink = "ffd23f", street = "Nothe Parade", sy = 6})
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
func _outskirts() -> void:
	for q in 12: gquad(-900 + q * 95, -900, -805 + q * 95, -344.2, -.03, 0, "6aa04e")
	for q in 6: gquad(-900, -344.2 + q * 85.0, -304.2, -259.2 + q * 85.0, -.03, 0, "6aa04e")
	for q in 9: gquad(-900 + q * 120, 324.2, -780 + q * 120, 900, -.03, 0, "6aa04e")
	gquad(-900, 225.8, -340, 330, -.03, 0, "6aa04e")
	for w in [[Vector3(-60, 2, -352), Vector3(700, 5, .5)], [Vector3(-312, 2, -90), Vector3(.5, 5, 520)], [Vector3(-60, 2, 336), Vector3(700, 5, .5)], [Vector3(-340, 2, 270), Vector3(.5, 5, 140)], [Vector3(177, 2, 270), Vector3(.5, 5, 140)], [Vector3(270, 2, 158), Vector3(200, 5, .5)]]: col_box(w[0], w[1])
	var zz := -350.0
	while zz < 158: col_box(Vector3(esp(zz) + 56, 1, zz + 10), Vector3(.5, 8, 20.5)) if absf(zz + 60) > 11 else null; zz += 20.0
	for q in 90:
		var side := q % 3; var p := Vector3(rng.randf_range(-330, 190), 0, -356 - rng.randf() * 60) if side == 0 else (Vector3(-318 - rng.randf() * 70, 0, rng.randf_range(-340, 150)) if side == 1 else Vector3(rng.randf_range(-330, 170), 0, 342 + rng.randf() * 60))
		_tree(c(p).t, p, rng.randf_range(1.3, 2.4))
	# rolling hills with a chalk gull, and an island over the water
	var hm := MK.new()
	for h in [[-640, -560, 420, 95, "5a9048"], [-250, -780, 460, 120, "4f8648"], [150, -700, 330, 80, "68a052"], [-760, -120, 330, 105, "639b4e"], [-740, 320, 360, 85, "548c4a"], [-300, 760, 460, 90, "5a9048"], [120, 720, 300, 60, "68a052"]]:
		var rr := []
		for i in 9: var a := i / 8.0 * PI * .5; rr.append({c = Vector3(h[0], sin(a) * h[3] - 6, h[1]), rx = maxf(cos(a) * h[2], .1), rz = maxf(cos(a) * h[2] * .7, .1)})
		var cc := Color(h[4]); hm.loft(rr, 26, func(i, j): return cc.lightened(.05 * ((i + j) % 2)))
	for i in 2: # chalk gull on the hill
		var s := -1.0 if i == 0 else 1.0
		var o := Vector3(-395, 74, -372); hm.kind = 0
		hm.strand([o, o + Vector3(18 * s, 13, -6), o + Vector3(44 * s, 6, -2)], 4.5, 1.0, .5, Color("fdfaf0"), 5, Vector3(1, 1, 1))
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
