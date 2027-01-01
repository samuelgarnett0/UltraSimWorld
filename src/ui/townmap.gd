class_name TownMap
extends Control
## The printed town map: drawn once into a texture, then shared by the round HUD map and the full map. Also keeps what has been explored.
const R := Rect2(-780, -620, 1800, 1800)
const PX := 2560
const CELL := 12.0
const N := 150
const LAND := Color("c3c8cb"); const BLOCK := Color("cfd3d5"); const BUILD := Color("aab0b5"); const ROAD := Color("ffffff"); const OLD := 80; const SEA := Color("9ec3d6"); const SAND := Color("f0e2b7"); const PARK := Color("bcd3b4")
static var tex: Texture2D
## North of the hill there is a second sheet, ready drawn (tools/land/layout.py), and a coarser record of what has been seen on it
const R2 := Rect2(-1000, -2800, 4400, 2210); const SEAM := -600.0; const C2 := 25.0; const NX := 176; const NZ := 89; const ALL := Rect2(-1000, -2800, 4400, 3980)
static var seen2: Image; static var seen2_tx: ImageTexture
static func county() -> Texture2D: return load("res://assets/land/map.png")
static var seen_im: Image
static var seen_tx: ImageTexture
var town: Town

static func make(tw: Town) -> void:
	if tex: return
	var vp := SubViewport.new(); vp.size = Vector2i(PX, PX); vp.render_target_update_mode = SubViewport.UPDATE_ONCE; vp.disable_3d = true; vp.msaa_2d = Viewport.MSAA_4X; var m := TownMap.new(); m.town = tw; m.size = Vector2(PX, PX); vp.add_child(m); UI.add_child(vp); tex = vp.get_texture()

static func uv(p: Vector3) -> Vector2: return (Vector2(p.x, p.z) - R.position) / R.size
func at(x: float, z: float) -> Vector2: return (Vector2(x, z) - R.position) / R.size * PX
func by(x: float, z: float) -> Vector2: var q := Bend.w(x, z); return at(q.x, q.y) # from the drawing board
func patch(r: Rect2) -> PackedVector2Array: ## a piece of the drawing board, bent into place
	var o := PackedVector2Array(); var c := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4: for j in 8: var p: Vector2 = (c[i] as Vector2).lerp(c[(i + 1) % 4], j / 8.0); o.append(by(p.x, p.y))
	return o

func _draw() -> void:
	var k := PX / R.size.x; draw_rect(Rect2(0, 0, PX, PX), SEA); var land := PackedVector2Array(); var sand := PackedVector2Array(); var z := R.position.y
	while z <= 162.0: land.append(by(Town.esp(z) + 10, z)); z += 12
	var x := Town.esp(162) + 10; while x > R.position.x: land.append(by(x, 164)); x -= 12
	land.append(at(R.position.x, 164)); land.append(at(R.position.x, R.position.y)); draw_colored_polygon(land, LAND)
	z = -600.0; var back := []
	while z <= 150.0: sand.append(by(Town.esp(z) + 10, z)); back.append(by(Town.esp(z) + 44 + 5 * sin(z * .021), z)); z += 12
	back.reverse(); sand.append_array(PackedVector2Array(back)); draw_colored_polygon(sand, SAND)
	var so := PackedVector2Array(); x = R.position.x
	while x < 150.0: so.append(by(x, 215)); x += 12
	so.append(by(150, 215)); so.append(by(178, 240)); so.append(at(176, 404)); so.append(at(R.position.x, 404)); draw_colored_polygon(so, LAND)
	var ho := PackedVector2Array(); for v in Portland.outline(): ho.append(at(v.x, v.y))
	draw_colored_polygon(ho, LAND); z = Portland.FERRY[1]; var e1 := PackedVector2Array(); var e2 := PackedVector2Array(); var e3 := PackedVector2Array()
	while z <= 662.0: var cx := Portland.cw(z); e1.append(at(cx + 7.4, z)); e2.append(at(cx - 11, z)); e3.append(at(cx - 46, z)); z += 6
	var bk := e2.duplicate(); bk.reverse(); draw_colored_polygon(e1 + bk, LAND); bk = e3.duplicate(); bk.reverse(); draw_colored_polygon(e2 + bk, SAND); draw_rect(Rect2(at(-8, 400), Vector2(15, 40) * k), LAND)
	draw_colored_polygon(patch(Rect2(-7, 160, 14, 60)), LAND)
	for b in town.blocks: if b.rect.size.x > 20.0 and not b is Town.Pave: draw_colored_polygon(patch(b.rect), BLOCK)
	for t in town.trees: draw_circle(at(t.x, t.z), 4.0 * k * .5, Color(PARK, .55))
	if town.places.has("park"): var p := Bend.un(town.places.park.pos); draw_colored_polygon(patch(Rect2(p.x - 36, p.z - 44, 72, 72)), PARK)
	for b in town.buildings:
		draw_colored_polygon(plan(b, k, at(b.pos.x, b.pos.z)), BUILD)
	for i in town.nodes.size(): for j in town.adj[i]: if j > i: var a: Vector3 = town.nodes[i]; var b: Vector3 = town.nodes[j]; draw_line(at(a.x, a.z), at(b.x, b.z), ROAD, 8.4 * k, true); draw_circle(at(a.x, a.z), 4.2 * k, ROAD); draw_circle(at(b.x, b.z), 4.2 * k, ROAD)
	draw_line(by(Town.esp(-60) + 10, -60), by(Town.esp(-60) + 180, -60), Color("e6dcc6"), 9 * k)
static func plan(b: Dictionary, k: float, at_: Vector2) -> PackedVector2Array: # a building seen from above
	var o := Vector2(b.out.x, b.out.z).normalized() * float(b.d) * .5 * k; var s := Vector2(-b.out.z, b.out.x).normalized() * float(b.w) * .5 * k; return PackedVector2Array([at_ + o + s, at_ + o - s, at_ - o - s, at_ - o + s])

# ------------------------------------------------------------ exploration
static func load_seen() -> void:
	var raw := Marshalls.base64_to_raw(str(G.s.get("seen", ""))) if str(G.s.get("seen", "")) != "" else PackedByteArray(); var was: int = (OLD if not G.s.has("seen_n") else int(G.s.seen_n)) if raw.size() else N; raw = raw.decompress(was * was, FileAccess.COMPRESSION_DEFLATE) if raw.size() else raw
	if was != N and raw.size() == was * was: # a map from before the town was bent: what was known is still known
		var wide := PackedByteArray(); wide.resize(N * N)
		for y in was: for x in was: if raw[y * was + x] > 0: var q := (Bend.w(-460.0 + (x + .5) * CELL, -470.0 + (y + .5) * CELL) - R.position) / CELL; for i in range(-1, 2): for j in range(-1, 2): var c := Vector2i(int(q.x) + i, int(q.y) + j); if c.x >= 0 and c.y >= 0 and c.x < N and c.y < N: wide[c.y * N + c.x] = maxi(wide[c.y * N + c.x], raw[y * was + x])
		raw = wide
	if raw.size() != N * N: raw = PackedByteArray(); raw.resize(N * N)
	var r2 := Marshalls.base64_to_raw(str(G.s.get("seen2", ""))) if str(G.s.get("seen2", "")) != "" else PackedByteArray(); r2 = r2.decompress(NX * NZ, FileAccess.COMPRESSION_DEFLATE) if r2.size() else r2
	if r2.size() != NX * NZ: r2 = PackedByteArray(); r2.resize(NX * NZ)
	seen2 = Image.create_from_data(NX, NZ, false, Image.FORMAT_L8, r2); seen2_tx = ImageTexture.create_from_image(seen2)
	seen_im = Image.create_from_data(N, N, false, Image.FORMAT_L8, raw); seen_tx = ImageTexture.create_from_image(seen_im)
static func hometown(tw: Town) -> void: ## he has lived here all his life: the streets round home, the centre and the front are no mystery. The edges still are
	if G.s.flags.get("hometown", false): return
	G.s.flags.hometown = true; var h: Vector3 = tw.places.flat.pos; mark(h, 170.0); mark(Vector3(-20, 0, -40), 230.0); mark(Vector3(-60, 0, 120), 170.0)
static func store_seen() -> void: if seen_im: G.s.seen2 = Marshalls.raw_to_base64(seen2.get_data().compress(FileAccess.COMPRESSION_DEFLATE)); G.s.seen_n = N; G.s.seen = Marshalls.raw_to_base64(seen_im.get_data().compress(FileAccess.COMPRESSION_DEFLATE))
static func mark(p: Vector3, r := 46.0) -> void:
	if not seen_im: load_seen()
	if p.z < SEAM + 130.0: # out in the open you see further
		var o := maxf(r, 175.0); var d := (Vector2(p.x, p.z) - R2.position) / C2; var n := int(ceil(o / C2)) + 1; var new := false
		for y in range(maxi(0, int(d.y) - n), mini(NZ, int(d.y) + n + 1)): for x in range(maxi(0, int(d.x) - n), mini(NX, int(d.x) + n + 1)): var v := smoothstep(o / C2 + 1.0, o / C2 - 1.0, Vector2(x + .5, y + .5).distance_to(d)); if v > seen2.get_pixel(x, y).r + .01: seen2.set_pixel(x, y, Color(v, v, v)); new = true
		if new: seen2_tx.update(seen2)
		if p.z < SEAM - 60.0: return
	var c := (Vector2(p.x, p.z) - R.position) / CELL; var q := int(ceil(r / CELL)) + 1; var ch := false
	for y in range(maxi(0, int(c.y) - q), mini(N, int(c.y) + q + 1)): for x in range(maxi(0, int(c.x) - q), mini(N, int(c.x) + q + 1)):
		var v := smoothstep(r / CELL + .8, r / CELL - .8, Vector2(x + .5, y + .5).distance_to(c)); var old := seen_im.get_pixel(x, y).r
		if v > old + .01: seen_im.set_pixel(x, y, Color(v, v, v)); ch = true
	if ch: seen_tx.update(seen_im)
static func known(p: Vector3) -> bool:
	if not seen_im: load_seen()
	if p.z < SEAM: var d := (Vector2(p.x, p.z) - R2.position) / C2; return Rect2(0, 0, NX, NZ).has_point(d) and seen2.get_pixelv(Vector2i(d)).r > .35
	var c := (Vector2(p.x, p.z) - R.position) / CELL; return Rect2(0, 0, N, N).has_point(c) and seen_im.get_pixelv(Vector2i(c)).r > .35

# ------------------------------------------------------------ small drawn symbols (black, white edge)
static func pin(ci: CanvasItem, c: Vector2, r: float, fill := Color.BLACK, dot := Color.WHITE) -> void:
	var p := PackedVector2Array()
	for i in 21: var a := PI * .82 + (TAU - PI * .64) * i / 20.0; p.append(c + Vector2(cos(a), sin(a)) * r + Vector2(0, -r * .9))
	p.append(c + Vector2(0, r * .75)); var o := p.duplicate(); o.append(o[0]); ci.draw_polyline(o, Color.WHITE, r * .34, true); ci.draw_colored_polygon(p, fill); ci.draw_circle(c + Vector2(0, -r * .9), r * .52, dot); ci.draw_circle(c + Vector2(0, -r * .9), r * .24, fill)
static func ride(ci: CanvasItem, kind: String, c: Vector2, r: float, last := false) -> void: ## something of yours, left where you left it. The one you used last has a white ring
	if last: ci.draw_circle(c, r * 1.42, Color.WHITE, true, -1, true)
	ci.draw_circle(c, r * 1.2, Color.BLACK, true, -1, true); ci.draw_circle(c, r, UI.ACID if kind == "taxi" else Color("35c48f"), true, -1, true); glyph(ci, "bike" if kind == "bike" else "car", c, r, Color.BLACK)
static func glyph(ci: CanvasItem, kind: String, c: Vector2, r: float, k: Color) -> void:
	var u := r * .1
	if kind == "car": icon(ci, "car", c, r, k, k, false); return
	for s: float in [-1.0, 1.0]: ci.draw_arc(c + Vector2(s * 3.6, 1.8) * u, 2.5 * u, 0, TAU, 14, k, maxf(1.2, u * 1.1), true)
	ci.draw_polyline(PackedVector2Array([c + Vector2(-3.6, 1.8) * u, c + Vector2(-1.6, -2.2) * u, c + Vector2(2.2, -2.2) * u, c + Vector2(-.2, 1.8) * u, c + Vector2(-3.6, 1.8) * u]), k, maxf(1.2, u * 1.1), true); ci.draw_polyline(PackedVector2Array([c + Vector2(3.6, 1.8) * u, c + Vector2(1.9, -4.0) * u, c + Vector2(3.6, -4.4) * u]), k, maxf(1.2, u * 1.1), true)
static func icon(ci: CanvasItem, kind: String, c: Vector2, r: float, fg := Color.WHITE, bg := Color.BLACK, disc := true) -> void:
	if disc: ci.draw_circle(c, r * 1.16, fg, true, -1, true); ci.draw_circle(c, r, bg, true, -1, true)
	var u := r * .1; var w := maxf(1.4, r * .15); var P := func(q: Array) -> PackedVector2Array: return PackedVector2Array(q.map(func(v): return c + Vector2(v[0], v[1]) * u))
	match kind:
		"car": ci.draw_colored_polygon(P.call([[-6, 2.4], [-6, -.4], [-3.8, -1.2], [-2.2, -3.8], [2.4, -3.8], [4.0, -1.2], [6, -.4], [6, 2.4]]), fg); ci.draw_circle(c + Vector2(-3.2, 2.6) * u, u * 1.7, fg); ci.draw_circle(c + Vector2(3.2, 2.6) * u, u * 1.7, fg); ci.draw_circle(c + Vector2(-3.2, 2.6) * u, u * .8, bg); ci.draw_circle(c + Vector2(3.2, 2.6) * u, u * .8, bg)
		"flag": ci.draw_line(c + Vector2(-2.6, -5) * u, c + Vector2(-2.6, 5) * u, fg, w, true); ci.draw_colored_polygon(P.call([[-2.6, -5], [4.6, -2.6], [-2.6, -.2]]), fg)
		"cart": ci.draw_polyline(P.call([[-6, -4.5], [-4, -4.5], [-2, 2], [4.4, 2], [5.6, -2.6], [-3.4, -2.6]]), fg, w, true); ci.draw_circle(c + Vector2(-1.4, 4.2) * u, u * 1.1, fg); ci.draw_circle(c + Vector2(3.6, 4.2) * u, u * 1.1, fg)
		"food":
			for x in [-3.4, -2.2, -1.0]: ci.draw_line(c + Vector2(x, -5) * u, c + Vector2(x, -1.5) * u, fg, w * .7, true)
		"bed": ci.draw_polyline(P.call([[-5.4, -4.0], [-5.4, 4.0]]), fg, w, true); ci.draw_polyline(P.call([[5.4, .6], [5.4, 4.0]]), fg, w, true); ci.draw_colored_polygon(P.call([[-5.4, .2], [5.4, .2], [5.4, 2.4], [-5.4, 2.4]]), fg); ci.draw_colored_polygon(P.call([[-4.2, -2.2], [-1.0, -2.2], [-1.0, -.4], [-4.2, -.4]]), fg)
		"home": ci.draw_colored_polygon(P.call([[0, -5.4], [5.6, -.6], [4, -.6], [4, 4.6], [-4, 4.6], [-4, -.6], [-5.6, -.6]]), fg); ci.draw_rect(Rect2(c + Vector2(-1.1, 1) * u, Vector2(2.2, 3.6) * u), bg)
		"book": ci.draw_polyline(P.call([[0, -3], [-5, -4.2], [-5, 3.2], [0, 4.4], [5, 3.2], [5, -4.2], [0, -3], [0, 4.4]]), fg, w, true)
		"cash": ci.draw_string(UI.F_TITLE, c + Vector2(-3.2, 4.0) * u, "£", HORIZONTAL_ALIGNMENT_LEFT, -1, int(r * 1.15), fg)
		"dice":
			ci.draw_rect(Rect2(c - Vector2(4, 4) * u, Vector2(8, 8) * u), fg, false, w)
			for q in [[-2, -2], [2, 2], [0, 0]]: ci.draw_circle(c + Vector2(q[0], q[1]) * u, u * .9, fg)
		"drink": ci.draw_polyline(P.call([[-3.4, -4.6], [-2.6, 4.6], [2.6, 4.6], [3.4, -4.6], [-3.4, -4.6]]), fg, w, true); ci.draw_line(c + Vector2(-3, -1.6) * u, c + Vector2(3, -1.6) * u, fg, w)
		"health": ci.draw_rect(Rect2(c - Vector2(1.5, 4.8) * u, Vector2(3, 9.6) * u), fg); ci.draw_rect(Rect2(c - Vector2(4.8, 1.5) * u, Vector2(9.6, 3) * u), fg)
		"law":
			ci.draw_line(c + Vector2(0, -5) * u, c + Vector2(0, 4.6) * u, fg, w, true); ci.draw_line(c + Vector2(-5, -3.4) * u, c + Vector2(5, -3.4) * u, fg, w, true); ci.draw_line(c + Vector2(-2.6, 4.6) * u, c + Vector2(2.6, 4.6) * u, fg, w, true)
			for s in [-1, 1]: ci.draw_arc(c + Vector2(4.4 * s, -.2) * u, 2.4 * u, 0, PI, 10, fg, w, true)
		"gym":
			ci.draw_line(c + Vector2(-5, 0) * u, c + Vector2(5, 0) * u, fg, w, true)
			for x in [-4.4, -2.9, 2.9, 4.4]: ci.draw_line(c + Vector2(x, -3.4 if absf(x) < 4 else -2.2) * u, c + Vector2(x, 3.4 if absf(x) < 4 else 2.2) * u, fg, w, true)
		"bag": ci.draw_rect(Rect2(c + Vector2(-3.8, -1.8) * u, Vector2(7.6, 6.2) * u), fg, false, w); ci.draw_arc(c + Vector2(0, -1.8) * u, 2.1 * u, PI, TAU, 10, fg, w, true)
		"tool": ci.draw_line(c + Vector2(-3.6, 4) * u, c + Vector2(1.6, -1.2) * u, fg, w * 1.4, true); ci.draw_arc(c + Vector2(2.8, -2.6) * u, 2.6 * u, -.2, 4.4, 14, fg, w * 1.2, true)
		"bus":
			ci.draw_rect(Rect2(c + Vector2(-3.8, -4.4) * u, Vector2(7.6, 8) * u), fg); ci.draw_rect(Rect2(c + Vector2(-2.8, -3.2) * u, Vector2(5.6, 3.2) * u), bg)
			for x in [-2.3, 2.3]: ci.draw_circle(c + Vector2(x, 2) * u, u * .8, bg); ci.draw_rect(Rect2(c + Vector2(x - .9, 3.4) * u, Vector2(1.8, 1.4) * u), fg)
		"fist":
			ci.draw_colored_polygon(P.call([[-4.6, -2.4], [-3.4, -4.2], [3.8, -4.2], [4.8, -3], [4.8, 1.6], [2.6, 4.8], [-2.2, 4.8], [-4.6, 2.2]]), fg)
			for x in [-1.9, .5, 2.9]: ci.draw_line(c + Vector2(x, -4.2) * u, c + Vector2(x, -.4) * u, bg, w * .7, true); ci.draw_line(c + Vector2(-4.6, .4) * u, c + Vector2(1.2, .4) * u, bg, w * .7, true)
		"run": ci.draw_circle(c + Vector2(1.8, -4.4) * u, 1.35 * u, fg); ci.draw_polyline(P.call([[-3.8, -.8], [-1.6, -2.6], [1, -2.2], [-.6, 1], [1.8, 2.2], [1.2, 5.2]]), fg, w * 1.15, true); ci.draw_polyline(P.call([[1, -2.2], [2.2, -.4], [4.4, -.8]]), fg, w, true); ci.draw_polyline(P.call([[-.6, 1], [-1.8, 3], [-4.6, 3.2]]), fg, w * 1.15, true)
		"jump": ci.draw_polyline(P.call([[-3.6, .4], [0, -3.6], [3.6, .4]]), fg, w * 1.4, true); ci.draw_polyline(P.call([[-3.6, 4.4], [0, .4], [3.6, 4.4]]), fg, w * 1.4, true)
		"dodge": ci.draw_polyline(P.call([[-4.8, -2], [1.4, -2], [-.6, -4.2]]), fg, w * 1.2, true); ci.draw_polyline(P.call([[4.8, 2], [-1.4, 2], [.6, 4.2]]), fg, w * 1.2, true)
		"sneak": ci.draw_circle(c + Vector2(2.6, -2.8) * u, 1.35 * u, fg); ci.draw_polyline(P.call([[1.4, -1.6], [-2.4, .6], [1, 2], [-.4, 4.8]]), fg, w * 1.2, true); ci.draw_polyline(P.call([[-2.4, .6], [-2.6, 3], [-5, 4.8]]), fg, w * 1.2, true); ci.draw_line(c + Vector2(.4, -.8) * u, c + Vector2(3.4, .8) * u, fg, w, true)
		"phone": ci.draw_rect(Rect2(c + Vector2(-2.8, -5) * u, Vector2(5.6, 10) * u), fg); ci.draw_rect(Rect2(c + Vector2(-1.9, -3.8) * u, Vector2(3.8, 6.2) * u), bg); ci.draw_circle(c + Vector2(0, 3.7) * u, u * .7, bg)
		"swap": ci.draw_arc(c, 3.6 * u, .4, PI - .3, 12, fg, w * 1.2, true); ci.draw_arc(c, 3.6 * u, PI + .4, TAU - .3, 12, fg, w * 1.2, true); ci.draw_colored_polygon(P.call([[-5.2, 1.6], [-1.8, 1.6], [-3.5, -1]]), fg); ci.draw_colored_polygon(P.call([[5.2, -1.6], [1.8, -1.6], [3.5, 1]]), fg)
		"gun": ci.draw_colored_polygon(P.call([[-5, -3], [5, -3], [5, -.6], [.2, -.6], [-1, 4.2], [-3.8, 4.2], [-3, -.6], [-5, -.6]]), fg)
		"blade": ci.draw_colored_polygon(P.call([[-4.6, 3.4], [-3.4, 4.6], [4.8, -3.6], [4.8, -5], [3.4, -4.8]]), fg); ci.draw_line(c + Vector2(-3.6, .6) * u, c + Vector2(-.6, 3.6) * u, fg, w, true)
		"bat": ci.draw_line(c + Vector2(-4, 4) * u, c + Vector2(0, 0) * u, fg, w, true); ci.draw_line(c, c + Vector2(4, -4) * u, fg, w * 2.2, true)
		"mask": ci.draw_circle(c + Vector2(0, -.6) * u, 4.4 * u, fg, false, w, true); ci.draw_colored_polygon(P.call([[-4.6, -1.2], [0, -.2], [4.6, -1.2], [3.6, 2.4], [0, 6.2], [-3.6, 2.4]]), fg); ci.draw_circle(c + Vector2(-1.7, -2.4) * u, u * .7, fg); ci.draw_circle(c + Vector2(1.7, -2.4) * u, u * .7, fg)
		"gas": ci.draw_polyline(P.call([[-3.6, 2.4], [0, -2.6], [3.6, 2.4]]), fg, w * 1.8, true)
		"brake": ci.draw_rect(Rect2(c - Vector2(3, 3) * u, Vector2(6, 6) * u), fg)
		"hand": ci.draw_arc(c, 3.8 * u, .6, 5.4, 18, fg, w * 1.2, true); ci.draw_colored_polygon(P.call([[1, -4.8], [5, -3], [2.4, .4]]), fg)
		"horn": ci.draw_colored_polygon(P.call([[-4.6, -1.4], [-1.8, -1.4], [2.6, -4.4], [2.6, 4.4], [-1.8, 1.4], [-4.6, 1.4]]), fg); ci.draw_arc(c + Vector2(2.8, 0) * u, 2.4 * u, -.9, .9, 8, fg, w, true)
		"exit": ci.draw_rect(Rect2(c + Vector2(-4.6, -4.4) * u, Vector2(5, 8.8) * u), fg, false, w); ci.draw_line(c + Vector2(-1.4, 0) * u, c + Vector2(4.6, 0) * u, fg, w * 1.2, true); ci.draw_polyline(P.call([[2.4, -2.2], [4.8, 0], [2.4, 2.2]]), fg, w * 1.2, true)
	if kind == "food": ci.draw_line(c + Vector2(-2.2, -1.5) * u, c + Vector2(-2.2, 5) * u, fg, w, true); ci.draw_line(c + Vector2(2.6, -5) * u, c + Vector2(2.6, 5) * u, fg, w * 1.2, true)
static var KIND := {links = "flag", rec = "gym", hope = "gym", clubhouse = "drink", halcyon = "car", banger = "car", bill = "home", castle = "book", prison = "law", quarry = "tool", costless = "cart", chippy = "food", cafe = "food", kebab = "food", pub = "drink", college = "book", library = "book", law = "law", tech = "tool", jobs = "bag", hospital = "health", estate = "home", bank = "cash", furniture = "bag", dealer = "car", fuel = "car", pawn = "cash", hardware = "tool", offie = "drink", casino = "dice", club = "drink", gym = "gym", flat = "home", station = "bus", clothes = "bag", barber = "bag"}

## The smaller shops: what is on their sign, and what sort of thing they are
const SHOP := {bakery = "food", charity = "hanger", shoes = "style", music = "music", hair = "hair", nails = "style", toys = "dice", antiques = "clock", pizza = "food", optician = "eye", travel = "bus", sweets = "shop", flowers = "star", surf = "shop", butcher = "food", tattoo = "style", chemist = "heal", icecream = "food", curry = "food", books = "study", gallery = "deco", chandler = "wrench", kipper = "drink", grocer = "food", white = "wash", brown = "stats", secondhand = "relax", bookies = "list", pets = "pet", cards = "cards", forecourt = "car", station = "bus", storage = "boot", haulage = "car", lighthouse = "eye", diy = "wrench", kiosk = "drink", news = "paper", cycles = "bike", phones = "phone", vape = "shop", comics = "cards"}
static func shop_icon(ci: CanvasItem, k: String, p: Vector2, r: float, hot := false) -> void:
	ci.draw_circle(p, r + 1.6, Color.WHITE if not hot else UI.INK, true, -1, true); ci.draw_circle(p, r, Color("2b4661") if not hot else UI.ACID, true, -1, true); Icons.put(ci, SHOP.get(k, "shop"), p, r * .66, Color.WHITE if not hot else UI.INK)
