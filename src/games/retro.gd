class_name Retro
extends Booth
## Six old games on six old tubes. The cabinet, the stick and the glass are here; the games themselves are the Carts underneath.
const W := 224; const H := 256
const ALL := ["chomp", "crates", "squad", "bat", "wall", "conger"]
const HUE := {chomp = ["2a4fae", "ffd23c"], crates = ["b8452a", "7fd6e8"], squad = ["3a2a78", "ff7ab0"], bat = ["1f1f26", "f2efe4"], wall = ["1f7a6a", "ffb03c"], conger = ["2f6a34", "c8f06a"]}
var g: Cart; var tube: SubViewport; var paint_: Control; var stick: Node3D; var knob: MeshInstance3D; var lamp := []; var dir := Vector2.ZERO; var fire := false; var held_ := false; var st_id := -1; var st_at := Vector2.ZERO; var bt_id := -1; var ptr := -1.0; var acc := 0.0; var attract := 0.0; var over_ := 0.0
var near := 0.0 ## 1: his nose is nearly on the glass, which is where the title is read from
func view() -> void: var a := size.x / maxf(1.0, size.y); cam.fov = lerpf(40.0 if a > 1.0 else 58.0, 33.0 if a > 1.0 else 38.0, near); cam.look_at_from_position(Vector3(0, 1.53, 1.32), Vector3(0, lerpf(1.455, 1.47, near), -.07))
func build() -> void:
	var h: Array = HUE[kind]; var a := Color(h[0]); var b := Color(h[1]); var m := MK.new()
	for s: float in [-1.0, 1.0]: # the sides, with a painted stripe
		m.box(Vector3(s * .50, 1.35, -.10), Vector3(.05, 1.75, .80), a); m.box(Vector3(s * .50, 1.35, .303), Vector3(.056, 1.75, .012), Color("e6e9ee")); m.box(Vector3(s * .4745, 1.35, .10), Vector3(.004, 1.75, .06), b); m.box(Vector3(s * .4745, 1.35, .19), Vector3(.004, 1.75, .025), b.lightened(.3))
	m.box(Vector3(0, 1.35, -.42), Vector3(.98, 1.75, .06), a.darkened(.35)); m.box(Vector3(0, 1.965, .02), Vector3(.95, .24, .32), a.darkened(.2)); m.box(Vector3(0, 1.845, .10), Vector3(.95, .02, .40), Color("14141a"))
	for s: float in [-1.0, 1.0]: # the black frame round the glass
		m.box(Vector3(s * .405, 1.44, -.085), Vector3(.14, .82, .05), Color("191a22")); m.box(Vector3(0, 1.44 + s * .425, -.085), Vector3(.95, .06, .05), Color("191a22"))
	m.box(Vector3(0, .965, .17), Vector3(.95, .06, .42), a.darkened(.1)); m.box(Vector3(0, .997, .17), Vector3(.92, .006, .39), Color("22232c")); m.box(Vector3(0, .955, .385), Vector3(.95, .09, .02), Color("d5d9e0"))
	put(m, Vector3.ZERO, .005); glow(Vector3(.90, .085, .01), Vector3(0, 1.897, .186), Color(b, 1.0).lightened(.25)); words(info()[0], Vector3(0, 1.897, .195), .062, a.darkened(.45)).outline_size = 0
	tube = SubViewport.new(); tube.size = Vector2i(W, H); tube.disable_3d = true; tube.render_target_update_mode = SubViewport.UPDATE_ALWAYS; tube.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST; add_child(tube); paint_ = Control.new(); paint_.size = Vector2(W, H); paint_.draw.connect(_paint); tube.add_child(paint_)
	var q := QuadMesh.new(); q.size = Vector2(.68, .777); var s := MeshInstance3D.new(); s.mesh = q; var sm := ShaderMaterial.new(); sm.shader = Mats.shader("crt"); sm.set_shader_parameter("tex", tube.get_texture()); s.material_override = sm; s.position = Vector3(0, 1.44, -.075); vp.add_child(s)
	stick = Node3D.new(); stick.position = Vector3(-.24, 1.0, .19); vp.add_child(stick); var j := MK.new(); j.cyl(Vector3.ZERO, Vector3(0, .012, 0), .045, .045, 20, Color("14141a")); j.cyl(Vector3(0, .01, 0), Vector3(0, .10, 0), .010, .009, 10, Color("c6ccd6")); j.ball(Vector3(0, .115, 0), Vector3(.030, .030, .030), Color("e8453c"), 16, 10); put(j, Vector3.ZERO, .003, stick)
	var k := MK.new(); k.cyl(Vector3.ZERO, Vector3(0, .014, 0), .042, .042, 22, Color("f4f0e4")); k.cyl(Vector3(0, .014, 0), Vector3(0, .032, 0), .032, .030, 22, Color("e8453c")); knob = put(k, Vector3(.22, 1.0, .19), .003); var o := MK.new(); o.cyl(Vector3.ZERO, Vector3(0, .012, 0), .024, .024, 18, Color("ffd23c")); put(o, Vector3(.02, 1.0, .29), .003)
	_cart(); msg = g.how
func _cart() -> void:
	g = {chomp = Chomp, crates = Crates, squad = Squad, bat = Bat, wall = Wall, conger = Conger}[kind].new(); g.b = self; g.R.seed = R.randi(); g.begin()
func start() -> void: _cart(); acc = 0.0; over_ = 0.0; msg = g.how
func leave() -> void: tube.render_target_update_mode = SubViewport.UPDATE_DISABLED
func tick(d: float) -> void:
	var k := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down")); var use := k if k.length() > .4 else dir; var kf := Input.is_action_just_pressed("ui_accept") and on and not btns.has("go")
	if on:
		acc = minf(acc + d, .1)
		while acc >= 1.0 / 60.0 and on:
			acc -= 1.0 / 60.0; g.t += 1.0 / 60.0
			if g.over:
				over_ += 1.0 / 60.0; if over_ > 1.4: score = g.score; done()
			else: g.step(1.0 / 60.0, use, fire or kf, ptr); fire = false; kf = false
		score = g.score
	else:
		attract += d; g.t += d
		if intro and _page() == 2 and not g.over: # it plays itself, the way they do
			acc = minf(acc + d, .1); show_n += 1
			while acc >= 1.0 / 60.0 and not g.over: acc -= 1.0 / 60.0; var o := g.bot(show_n); g.step(1.0 / 60.0, o[0], o[1], o[2] if o.size() > 2 else -1.0)
	var nn := move_toward(near, 1.0 if intro else 0.0, d * 2.2); if nn != near: near = nn; view()
	stick.rotation = stick.rotation.lerp(Vector3(use.y * .35, 0, -use.x * .35), minf(1.0, d * 18.0)); knob.scale.y = lerpf(knob.scale.y, .55 if held_ else 1.0, minf(1.0, d * 24.0)); paint_.queue_redraw()
const YEAR := {chomp = "1982 BALDWIN", crates = "1987 KOBO ELECTRONICS", squad = "1981 TIDEWATER", bat = "1975 PIKE & SON", wall = "1978 PIKE & SON", conger = "1979 SALT & SIX"}
var show_n := 0; var was_page := -1
func _front() -> Marquee: attract = 0.0; was_page = -1; _cart(); return null
func _page() -> int: ## warming up, its name, a go by itself, the table, round again
	if attract < .9: return 0
	var u := fposmod(attract - .9, 21.0); return 1 if u < 7.0 else (2 if u < 15.0 else 3)
## What an empty cabinet shows the room
func _attract() -> void:
	var c := paint_; var pg := _page(); var A := Color(HUE[kind][1]); var B_ := Color(HUE[kind][0]).lightened(.35); var fl := fmod(attract, .9) < .55; var ch := "INSERT COIN" if not free else "PRESS START"; if short_ > t: ch = "NOT ENOUGH CHANGE"
	if pg != was_page: was_page = pg; if pg == 2: _cart(); acc = 0.0; show_n = 0
	c.draw_rect(Rect2(0, 0, W, H), Color("05060c"))
	if pg == 0: # nonsense in the memory, then it finds itself
		if attract < .45:
			var r := RandomNumberGenerator.new(); r.seed = int(attract * 14.0)
			for y in 32: for x in 28: if r.randf() < .8: Pixel.put(c, char(33 + r.randi() % 58), Vector2(x * 8, y * 8), [Color.WHITE, A, B_, Color("5ae06a")][r.randi() % 4])
		else:
			for i in 4: if attract > .48 + i * .10: Pixel.put(c, ["RAM  OK", "ROM  OK", "SOUND  OK", "CREDIT  0"][i], Vector2(20, 40 + i * 14), Color("5ae06a"))
		return
	if pg == 2:
		g.draw(c); if fl: _box("DEMO")
		Pixel.put(c, "%05d" % g.score, Vector2(6, 4)); Pixel.put(c, "HI %05d" % best, Vector2(W - 54, 4), Color("ffd23c")); Pixel.mid(c, ch, H - 12, Color.WHITE if fl else A); return
	for i in 60: # stars going by
		var s := float(1 + i % 3); var y := fposmod(float(i * 97 % 256) + attract * 14.0 * s, H); c.draw_rect(Rect2(float(i * 61 % W), floorf(y), 1, 1 + (i % 3) / 2), Color(1, 1, 1, .25 + .22 * s))
	if pg == 1:
		var u := fposmod(attract - .9, 21.0); var L := Marquee.lines(info()[0], 6); var most := 1; for l: String in L: most = maxi(most, l.length())
		var z := clampi(int(204.0 / (most * 6 - 1)), 3, 7); if L.size() > 2: z = 4
		var y0 := 66.0 - L.size() * z * 4.5 + (6.0 if L.size() > 2 else 16.0); var n := 0
		for l: String in L:
			var x := (W - Pixel.long(l, z)) * .5
			for q in l:
				var k := clampf(u * 2.6 - n * .16, 0.0, 1.0); var hop := absf(sin(k * PI * 2.2)) * (1.0 - k) * 26.0; var wv := roundf(sin(attract * 5.0 - n * .7) * 1.6) if k >= 1.0 else 0.0; var hot := int(attract * 9.0) % 24 == n
				if k > 0.0: Pixel.block(c, q, Vector2(x, y0 - (1.0 - k) * 130.0 - hop + wv), z, Color.WHITE if hot else A.lightened(.2), Color.WHITE if hot else B_, Color(HUE[kind][0]).darkened(.25))
				x += 6 * z; n += 1
			y0 += z * 9
		_parade(u)
		if u > 1.6: _two(g.how, 172, B_.lightened(.35))
		if u > 1.9 and fl: Pixel.mid(c, ch, 202, Color.WHITE, 2 if Pixel.long(ch, 2) < W else 1)
		if u > 1.9: Pixel.mid(c, "1 GO  %s" % ("FREE" if free else ("%dP" % int(round(fee() * 100.0)) if fee() < 1.0 else "1 POUND")), 226, A)
		Pixel.mid(c, "(C) " + YEAR[kind], 244, Color("8a92a8"))
	else:
		var l := rival.duplicate(); l.append(["YOU", best]); l.sort_custom(func(x, y): return x[1] > y[1]); Pixel.mid(c, "TODAY'S BEST", 30, A, 2); c.draw_rect(Rect2(24, 50, W - 48, 1), B_)
		for i in l.size(): var u := fposmod(attract - .9, 21.0) - 15.0 - i * .22; if u > 0.0: var col := Color("ffd23c") if l[i][0] == "YOU" else [Color.WHITE, Color("6ae8f0"), Color("5ae06a"), Color("ff9ae0"), Color("ffb04a"), Color("ff5a5a")][i % 6] as Color; var x := 34.0 + maxf(0.0, .35 - u) * 500.0; Pixel.put(c, "%d" % (i + 1), Vector2(x, 66 + i * 20), col); Pixel.put(c, str(l[i][0]).left(9), Vector2(x + 24, 66 + i * 20), col); Pixel.put(c, "%06d" % l[i][1], Vector2(x + 118, 66 + i * 20), col)
		if fl: Pixel.mid(c, ch, 212, Color.WHITE, 2 if Pixel.long(ch, 2) < W else 1)
func _two(s: String, y: float, col: Color) -> void:
	var o := [""]
	for q in s.split(" "):
		if (o[-1] + " " + q).length() > 34: o.append(q)
		else: o[-1] = (o[-1] + " " + q).strip_edges()
	for i in o.size(): Pixel.mid(paint_, o[i], y + i * 11, col)
func _parade(u: float) -> void: # its own cast, across the middle
	var x := fposmod(u * 46.0, W + 120.0) - 60.0; var tx_ := g.icon(); var z := 3; var hop := absf(sin(u * 9.0)) * 4.0; var y := 128.0
	paint_.draw_texture_rect(tx_, Rect2(roundf(x), roundf(y - hop), tx_.get_width() * z, tx_.get_height() * z), false)
	for i in 5: var px := x + 60.0 + i * 16.0; if px < W: paint_.draw_rect(Rect2(roundf(px), y + 10, 4, 4), Color(HUE[kind][1]))
	paint_.draw_rect(Rect2(0, y + 28, W, 1), Color(HUE[kind][0]).lightened(.2)); for i in 15: paint_.draw_rect(Rect2(fposmod(i * 16.0 - u * 30.0, W + 16.0) - 8.0, y + 31, 8, 2), Color(HUE[kind][0]))
var short_ := 0.0
func _begin() -> void:
	if intro and not free and G.s.cash < fee(): short_ = t + 1.6
	super._begin()
func _paint() -> void:
	if intro: _attract(); return
	paint_.draw_rect(Rect2(0, 0, W, H), Color("05060c")); g.draw(paint_); g.text(paint_, "%05d" % g.score, Vector2(6, 11), Color.WHITE); g.text(paint_, "HI %05d" % maxi(best, g.score), Vector2(W - 54, 11), Color("ffd23c"))
	for i in g.lives - 1: paint_.draw_texture(g.icon(), Vector2(82 + i * 12, 3))
	if not on and fmod(attract, 1.2) < .75: _box("INSERT COIN" if not free else "PRESS PLAY")
	elif on and g.over: _box("GAME OVER")
func _box(s: String) -> void: paint_.draw_rect(Rect2(W * .5 - 50, H * .5 - 11, 100, 22), Color("05060c")); paint_.draw_rect(Rect2(W * .5 - 50, H * .5 - 11, 100, 22), Color("ffd23c"), false, 1.0); g.text(paint_, s, Vector2(W * .5 - Pixel.long(s) * .5, H * .5 + 4), Color.WHITE)
# left hand on the stick, right hand on the button. Bat games follow the finger instead
func tap(p: Vector2, i: int) -> void:
	if g.slide:
		_slide(p); st_id = i; if p.x > size.x * .5: fire = true; held_ = true; bt_id = i
	elif p.x < size.x * .5: st_id = i; st_at = p; dir = Vector2.ZERO
	else: fire = true; held_ = true; bt_id = i
func drag(p: Vector2, _r: Vector2, i: int) -> void:
	if g.slide: _slide(p); return
	if i != st_id: return
	var v := p - st_at; var dead := size.y * .025; if v.length() < dead: return
	dir = Vector2(signf(v.x), 0) if absf(v.x) > absf(v.y) else Vector2(0, signf(v.y))
	if v.length() > size.y * .09: st_at = p - v.normalized() * size.y * .09
func lift(_p: Vector2, i: int) -> void:
	if i == st_id: st_id = -1; if not g.keep: dir = Vector2.ZERO
	if i == bt_id: bt_id = -1; held_ = false
func _slide(p: Vector2) -> void: ptr = clampf((p.x / size.x - .5) * 1.7 + .5, 0.0, 1.0); if g.upright: ptr = clampf((p.y / size.y - .5) * 1.4 + .5, 0.0, 1.0)
func draw_(_c: Control) -> void:
	if not on or g.slide or t - since > 6.0: return
	var r := size.y * .10; var a := Vector2(UI.margin() + r + 20, size.y * .66); hud.draw_arc(a, r, 0, TAU, 40, Color(CREAM, .5), 3.0, true); hud.draw_circle(a + dir * r * .5, r * .42, Color(CREAM, .6), true, -1, true); if g.button != "": var z := Vector2(size.x - UI.margin() - r - 20, size.y * .66); hud.draw_circle(z, r * .8, Color("e8453c", .75), true, -1, true); tx(g.button, z + Vector2(0, 8), 24, CREAM, true)
func demo(i: int) -> void:
	var o := g.bot(i); dir = o[0]
	if o[1]: fire = true
	if o.size() > 2: ptr = o[2]

## -------------------------------------------------------------- what a game has to be able to do
class Cart extends RefCounted:
	var b: Retro; var score := 0; var lives := 3; var over := false; var lvl := 1; var t := 0.0; var R := RandomNumberGenerator.new(); var how := ""; var button := ""; var slide := false; var upright := false; var keep := false; var bits := []; var _ic: Texture2D
	static var cache := {}
	func begin() -> void: pass
	func step(_d: float, _dir: Vector2, _fire: bool, _ptr: float) -> void: pass
	func draw(_c: Control) -> void: pass
	func bot(_i: int) -> Array: return [Vector2.ZERO, false]
	func icon() -> Texture2D: return spr("life", ["..rr..", ".rrrr.", "rrwwrr", "rrwwrr", ".rrrr.", "..rr.."])
	func sfx(n: String, p := 1.0, v := -8.0) -> void: if b.on: Au.play(n, p, v)
	func text(c: Control, s: String, p: Vector2, col: Color, z := 11) -> void: Pixel.put(c, s, p - Vector2(0, 7 * maxi(1, z / 11)), col, maxi(1, z / 11))
	const PAL := {r = "ff4a4a", w = "ffffff", k = "14141c", y = "ffd23c", b = "4a8cff", c = "6ae8f0", g = "5ae06a", o = "ff9a3c", p = "ff7ab8", v = "a070ff", n = "a0683c", s = "b4bcc8", d = "5a6070", t = "f0c8a0"}
	static func spr(k: String, rows: Array, flip := false) -> Texture2D:
		## little pictures typed out by hand
		var id := k + ("f" if flip else ""); if cache.has(id): return cache[id]
		var im := Image.create(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8); for y in rows.size(): for x in rows[y].length(): var ch: String = rows[y][x]; if PAL.has(ch): im.set_pixel(rows[y].length() - 1 - x if flip else x, y, Color(PAL[ch]))
		cache[id] = ImageTexture.create_from_image(im); return cache[id]
	func burst(p: Vector2, c: Color, n := 8) -> void: for i in n: bits.append([p, Vector2.from_angle(R.randf() * TAU) * R.randf_range(20, 70), .5, c])
	func fly(d: float) -> void:
		for q in bits: q[0] += q[1] * d; q[2] -= d
		bits = bits.filter(func(q): return q[2] > 0.0)
	func sparks(c: Control) -> void: for q in bits: c.draw_rect(Rect2((q[0] as Vector2).floor(), Vector2(2, 2)), q[3])
	func die() -> void: lives -= 1; sfx("no"); if lives <= 0: over = true; sfx("fall", .8)

## -------------------------------------------------------------- GULL AND CHIPS: a gull, a one-way system and four traffic wardens
class Chomp extends Cart:
	const HALF := ["########", "#......#", "#o##.#.#", "#.#..#..", "#...##.#", "##.....#", " ..##...", "##.#.##-", "#....#  ", "##.#.###", "#..#....", "#.##.#.#", "#....#..", "##.#.##.", "#o.#...#", "#....#..", "########"]
	const C := 14.0; const OX := 7.0; const OY := 17.0; var grid := []; var left_ := 0; var me := {}; var men := []; var scared := 0.0; var chain := 0; var ready_ := 1.2; const COL := ["ff5a5a", "6ae8f0", "ff9ae0", "ffb04a"]
	func begin() -> void: how = "Eat every chip. Vinegar makes the wardens run"; keep = true; _board()
	func _board() -> void:
		grid = []; left_ = 0
		for h: String in HALF:
			var r := h
			for i in range(6, -1, -1): r += h[i]
			grid.append(Array(r.split(""))); left_ += r.count(".") + r.count("o")
		_spots()
	func _spots() -> void: me = {c = Vector2i(7, 12), d = Vector2i.ZERO, n = Vector2i.ZERO, p = 0.0, f = false}; men = []; ready_ = 1.2; scared = 0.0; for i in 4: men.append({c = Vector2i([7, 6, 7, 8][i], [6, 8, 8, 8][i]), d = Vector2i(0, -1) if i else Vector2i(1, 0), p = 0.0, out = i * 2.6, eaten = false})
	func at(c: Vector2i) -> String: return grid[c.y][posmod(c.x, 15)] if c.y >= 0 and c.y < 17 else "#"
	func free_(c: Vector2i, man := false) -> bool: var q := at(c); return q != "#" and (q != "-" or man)
	func step(d: float, dir: Vector2, _f: bool, _p: float) -> void:
		fly(d)
		if ready_ > 0.0:
			ready_ -= d; if dir != Vector2.ZERO: me.n = Vector2i(dir)
			return
		scared = maxf(0.0, scared - d); if dir != Vector2.ZERO: me.n = Vector2i(dir)
		if me.n == -me.d and me.d != Vector2i.ZERO: me.c += me.d; me.p = 1.0 - me.p; me.d = me.n
		if me.d == Vector2i.ZERO: _turn()
		else: me.p += d * (5.6 + minf(lvl, 5) * .25); if me.p >= 1.0: me.p -= 1.0; me.c += me.d; me.c.x = posmod(me.c.x, 15); _eat(); _turn()
		if me.d.x != 0: me.f = me.d.x < 0
		for i in men.size():
			var m: Dictionary = men[i]; m.out -= d; if m.out > 0.0 and i > 0: continue
			var sp := 4.5 + lvl * .28; if m.eaten: sp = 11.0
			elif scared > 0.0: sp = 2.9
			m.p += d * sp; if m.p >= 1.0: m.p -= 1.0; m.c += m.d; m.c.x = posmod(m.c.x, 15); _choose(m, i)
			if pos(m).distance_to(pos(me)) < 9.0:
				if m.eaten: pass
				elif scared > 0.0: m.eaten = true; chain += 1; score += 100 * (1 << mini(chain, 4)); sfx("coin" if Au.fx.has("coin") else "chime", 1.0 + chain * .15, -4); burst(pos(m), Color("4a6cff"), 14)
				else: burst(pos(me), Color.WHITE, 20); die(); if not over: _spots(); return
	func _turn() -> void:
		if me.n != Vector2i.ZERO and free_(me.c + me.n): me.d = me.n
		elif not free_(me.c + me.d): me.d = Vector2i.ZERO; me.p = 0.0
	func _eat() -> void:
		var q := at(me.c); if q != "." and q != "o": return
		grid[me.c.y][posmod(me.c.x, 15)] = " "; left_ -= 1; score += 10 if q == "." else 50; sfx("tick", 1.5 if left_ % 2 else 1.3, -12); if q == "o": scared = maxf(2.5, 7.0 - lvl * .6); chain = 0; sfx("level", .9)
		if left_ == 0: lvl += 1; score += 500; sfx("good"); _board()
	func _choose(m: Dictionary, i: int) -> void:
		if m.eaten and m.c == Vector2i(7, 8): m.eaten = false
		var to: Vector2i = [me.c, me.c + me.d * 4, Vector2i(me.c.x * 2 - men[0].c.x, me.c.y * 2 - men[0].c.y), me.c if (me.c - m.c).length() > 6 else Vector2i(1, 15)][i]; if fmod(t, 27.0) < 6.0: to = [Vector2i(13, 1), Vector2i(1, 1), Vector2i(13, 15), Vector2i(1, 15)][i]
		if at(m.c) == " " and m.c.y == 8 and absi(m.c.x - 7) < 2: to = Vector2i(7, 6)
		if m.eaten: to = Vector2i(7, 8)
		var o := []; for v: Vector2i in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 0)]:
			if v == -m.d or not free_(m.c + v, true): continue
			if at(m.c + v) == "-" and v.y > 0 and not m.eaten: continue
			o.append(v)
		if o.is_empty(): m.d = -m.d; return
		if scared > 0.0 and not m.eaten and m.c.y != 8: m.d = o[R.randi() % o.size()]; return
		o.sort_custom(func(a, z): return (m.c + a - to).length_squared() < (m.c + z - to).length_squared()); m.d = o[0]
	func pos(m: Dictionary) -> Vector2: return Vector2(OX + (m.c.x + m.d.x * m.p + .5) * C, OY + (m.c.y + m.d.y * m.p + .5) * C)
	func draw(c: Control) -> void:
		var wl := Color("2f62ff") if fmod(ready_, .3) < .15 or lvl == 1 else Color("30c890"); for y in 17: for x in 15:
			var q: String = grid[y][x]; var o := Vector2(OX + x * C, OY + y * C)
			if q == "#": # a kerb line only where there's road next to it
				c.draw_rect(Rect2(o + Vector2(2, 2), Vector2(C - 4, C - 4)), Color(wl, .16)); for v: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var n := Vector2i(x, y) + v; var solid: bool = n.x < 0 or n.x > 14 or n.y < 0 or n.y > 16 or grid[n.y][n.x] == "#"; var mid := o + Vector2(C, C) * .5
					if solid: c.draw_rect(Rect2(mid + Vector2(v) * 4.5 - Vector2(5, 5) + Vector2(absi(v.y), absi(v.x)) * 0.0, Vector2(10, 10)), Color(wl, .16))
					else: var e := mid + Vector2(v) * 5.0; var s := Vector2(absi(v.y), absi(v.x)) * 6.0; c.draw_line(e - s, e + s, wl, 1.5)
			elif q == ".": c.draw_rect(Rect2(o + Vector2(5, 6), Vector2(5, 2)), Color("ffd98a"))
			elif q == "o":
				if fmod(t, .5) < .34: c.draw_texture(spr("vin", ["..rr..", "..nn..", ".nnnn.", ".nwwn.", ".nwwn.", ".nnnn.", ".nnnn."]), o + Vector2(4, 3))
			elif q == "-": c.draw_rect(Rect2(o + Vector2(0, 6), Vector2(C, 2)), Color("ff9ae0"))
		var fl: bool = fmod(t, .24) < .12 and me.d != Vector2i.ZERO; var gull := spr("gu%s" % fl, ["....www.....", "...wwkww....", "...wwwwwooo.", "...wwwwwoo..", "ss.wwwww....", ".sswwwwww...", "..swwwwwww..", "..wwwwwwww..", "...wwwwww...", "....o..o....", "...oo.oo....", "............"] if fl else ["....www.....", "...wwkwwooo.", "...wwwww....", "...wwwwwooo.", ".s.wwwww....", ".sswwwwww...", ".sswwwwwww..", "..wwwwwwww..", "...wwwwww...", "....o.o.....", "....oo.oo...", "............"], me.f)
		if not over: c.draw_texture(gull, (pos(me) - Vector2(6, 6)).floor())
		for i in men.size():
			var m: Dictionary = men[i]; var p := (pos(m) - Vector2(6, 6)).floor(); if m.eaten: c.draw_texture(spr("cap", ["............", "............", "...kkkkk....", "..yyyyyyy...", "..kkkkkkkk.."]), p); continue
			var sc: bool = scared > 0.0 and (scared > 1.6 or fmod(scared, .3) < .15); var k: String = "b" if sc else ["r", "c", "p", "o"][i]; var leg := fmod(t + i, .3) < .15
			c.draw_texture(spr("wd%s%s" % [k, leg], [".." + "kkkkkk..  ", "..yyyyyyy...", ".kkkkkkkk...", "..tttttt....", "..tktktt....", "..tttttt....", "." + k.repeat(8) + "...", "." + k.repeat(8) + "ww.", "." + k.repeat(8) + "ww.", ".." + k.repeat(6) + "....", "..kk..kk....", ".kk...kk...." if leg else "..kk.kk....."]), p)
		sparks(c); if ready_ > 0.0 and not over: text(c, "READY", Vector2(95, OY + 10.7 * C), Color("ffd23c"))
	func icon() -> Texture2D: return spr("chi", ["..y.y...", ".yyyyy..", ".yyyyyy.", "rrrrrrr.", "rwwwwwr.", ".rrrrr..", ".rrrrr.."])
	func bot(_i: int) -> Array:
		# nearest chip, unless there's a warden in the way
		if me.is_empty(): return [Vector2.ZERO, false]
		var seen := {me.c: Vector2i.ZERO}; var qu := [me.c]; var bad := {}; if scared <= 1.0: for m in men: if not m.eaten: for v in [Vector2i.ZERO, m.d, m.d * 2, -m.d]: bad[m.c + v] = true
		while not qu.is_empty():
			var c: Vector2i = qu.pop_front(); if c != me.c and at(c) in [".", "o"]: return [Vector2(seen[c]), false]
			for v: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n := Vector2i(posmod(c.x + v.x, 15), c.y + v.y); if seen.has(n) or not free_(n) or bad.has(n): continue
				seen[n] = v if c == me.c else seen[c]; qu.append(n)
		return [Vector2.ZERO, false]

## -------------------------------------------------------------- CARGO: containers off a crane, and a ship that only takes full rows
class Crates extends Cart:
	const NX := 9; const NY := 16; const C := 14.0; const OX := 10.0; const OY := 20.0
	const SH := [[[0, 0], [1, 0], [2, 0]], [[0, 0], [0, 1], [1, 1]], [[0, 0], [1, 0], [0, 1], [1, 1]], [[0, 0], [1, 0], [2, 0], [1, 1]], [[0, 0], [1, 0], [1, 1], [2, 1]], [[1, 0], [2, 0], [0, 1], [1, 1]], [[0, 0], [0, 1], [1, 1], [2, 1]], [[2, 0], [0, 1], [1, 1], [2, 1]], [[0, 0], [2, 0], [0, 1], [1, 1], [2, 1]], [[0, 0], [1, 0]]]
	const CO := ["ff6a4a", "ffd23c", "5ab8ff", "5ae08a", "ff8ad0", "b48cff", "ffa04a", "6ae8f0", "e8eef6", "a0c84a"]; var f := []; var cur := []; var ck := 0; var nx := 0; var at := Vector2i.ZERO; var fall := 0.0; var rep := 0.0; var last := 0.0; var rows := 0; var gone := []; var gt := 0.0
	func begin() -> void:
		how = "Fill a row and it sails. Button turns the crate"; button = "TURN"; lives = 1; f = []
		for y in NY:
			f.append(_row())
		nx = R.randi() % SH.size(); _next()
	func _row() -> Array: var r := []; r.resize(NX); r.fill(-1); return r
	func _next() -> void:
		ck = nx; nx = R.randi() % SH.size(); cur = SH[ck].map(func(q): return Vector2i(q[0], q[1])); at = Vector2i(3, 0); fall = 0.0; if not fits(cur, at): over = true; sfx("fall", .8)
	func fits(s: Array, p: Vector2i) -> bool: return s.all(func(q): var z: Vector2i = q + p; return z.x >= 0 and z.x < NX and z.y >= 0 and z.y < NY and f[z.y][z.x] < 0)
	func turned(s: Array) -> Array: var o := s.map(func(q): return Vector2i(-q.y, q.x)); var mx: int = o.map(func(q): return q.x).min(); return o.map(func(q): return q - Vector2i(mx, 0))
	func step(d: float, dir: Vector2, fire: bool, _p: float) -> void:
		fly(d); if not gone.is_empty():
			gt -= d
			if gt <= 0.0:
				for y in gone: f.remove_at(y); f.push_front(_row())
				gone = []; _next()
			return
		if fire: var s := turned(cur); for k in [0, -1, 1, -2]: if fits(s, at + Vector2i(k, 0)): cur = s; at.x += k; sfx("tick", 1.2); break
		if dir.x != 0.0:
			if last != dir.x: rep = 0.0
			rep -= d; if rep <= 0.0: rep = .19 if last != dir.x else .065; if fits(cur, at + Vector2i(int(dir.x), 0)): at.x += int(dir.x); sfx("tick", 1.6, -14)
		last = dir.x; fall += d / (.03 if dir.y > 0 else maxf(.07, .62 - lvl * .055)); if fall < 1.0: return
		fall = 0.0; if fits(cur, at + Vector2i(0, 1)): at.y += 1; return
		for q in cur: f[q.y + at.y][q.x + at.x] = ck
		sfx("knock", .9); score += 4; gone = range(NY).filter(func(y): return not -1 in f[y]); if gone.is_empty(): _next(); return
		gt = .32; rows += gone.size(); score += [0, 100, 300, 600, 1000][mini(gone.size(), 4)] * lvl; lvl = 1 + rows / 8; sfx("level" if gone.size() > 1 else "good"); for y in gone: for x in NX: burst(Vector2(OX + x * C + 7, OY + y * C + 7), Color(CO[maxi(0, f[y][x])]), 2)
	func box(c: Control, p: Vector2, k: int, a := 1.0) -> void: var q := Color(CO[k]); c.draw_rect(Rect2(p, Vector2(C - 1, C - 1)), Color(q.darkened(.45), a)); c.draw_rect(Rect2(p, Vector2(C - 2, C - 2)), Color(q, a)); for i in 3: c.draw_rect(Rect2(p + Vector2(2 + i * 4, 2), Vector2(1, C - 6)), Color(q.darkened(.28), a))
	func draw(c: Control) -> void:
		c.draw_rect(Rect2(OX - 3, OY - 3, NX * C + 5, NY * C + 5), Color("3a5a8a"), false, 2.0); for y in NY: for x in NX:
			if f[y][x] >= 0:
				if not (y in gone and fmod(gt, .1) < .05): box(c, Vector2(OX + x * C, OY + y * C), f[y][x])
			else: c.draw_rect(Rect2(OX + x * C + 6, OY + y * C + 6, 1, 1), Color("26324a"))
		if gone.is_empty() and not over:
			var g := at; while fits(cur, g + Vector2i(0, 1)): g.y += 1
			for q in cur: c.draw_rect(Rect2(OX + (q.x + g.x) * C + 1, OY + (q.y + g.y) * C + 1, C - 3, C - 3), Color(CO[ck], .45), false, 1.0)
			for q in cur: box(c, Vector2(OX + (q.x + at.x) * C, OY + (q.y + at.y) * C), ck)
		text(c, "NEXT", Vector2(150, 36), Color("7fd6e8")); for q in SH[nx]: box(c, Vector2(152 + q[0] * C, 44 + q[1] * C), nx)
		text(c, "ROWS", Vector2(150, 104), Color("7fd6e8")); text(c, str(rows), Vector2(150, 120), Color.WHITE, 14); text(c, "TIDE", Vector2(150, 146), Color("7fd6e8")); text(c, str(lvl), Vector2(150, 162), Color.WHITE, 14)
		var bx := 176.0 + sin(t) * 3.0; c.draw_rect(Rect2(bx - 24, 222, 52, 8), Color("d9483c")); c.draw_rect(Rect2(bx + 10, 210, 12, 12), Color("f2efe4")); c.draw_rect(Rect2(bx + 13, 203, 5, 7), Color("ffd23c")); for i in 6: c.draw_rect(Rect2(146 + i * 12 + sin(t * 2.0 + i) * 2.0, 231, 7, 2), Color("4a8cff"))
		sparks(c)
	var plan := []; var pk := -1
	func bot(i: int) -> Array:
		# drops it wherever it leaves the fewest holes
		if not gone.is_empty() or over: return [Vector2.ZERO, false]
		if pk != rows * 1000 + score or plan.is_empty():
			pk = rows * 1000 + score; var bs := 1e9; var s := cur; for r in 4:
				for x in range(-1, NX):
					var p := Vector2i(x, at.y); if not fits(s, p): continue
					while fits(s, p + Vector2i(0, 1)): p.y += 1
					var v := -p.y * 4.0
					for q in s:
						var z: Vector2i = q + p; v -= z.y
						for yy in range(z.y + 1, NY):
							if f[yy][z.x] >= 0 or s.has(Vector2i(z.x, yy) - p): break
							v += 7.0
					if v < bs: bs = v; plan = [r, x]
				s = turned(s)
			spun = 0
		if i % 5 != 0: return [Vector2.ZERO, false]
		if spun < plan[0]: spun += 1; return [Vector2.ZERO, true]
		return [Vector2(signf(plan[1] - at.x), 0) if plan[1] != at.x else Vector2(0, 1), false]
	var spun := 0
	func icon() -> Texture2D: return spr("no", ["."])

## -------------------------------------------------------------- GULL SQUADRON: rows of them, and one ice cream van
class Squad extends Cart:
	var g := []; var gx := 0.0; var gy := 0.0; var gd := 1.0; var beat := 0.0; var fr := 0; var x := 112.0; var shots := []; var bombs := []; var walls := {}; var boss := {}; var safe := 0.0; var cool := 0.0
	const G1 := ["..w......w..", ".www....www.", "w..wwwwww..w", "...wkwwkw...", "....wwww....", ".....oo.....", "....o..o...."]; const G2 := ["............", "............", ".wwwwwwwwww.", "wwwwkwwkwwww", "w...wwww...w", ".....oo.....", "...o....o..."]
	func begin() -> void: how = "Slide to steer. Tap on the right to fire a cone"; button = "FIRE"; _wave()
	func _wave() -> void:
		g = []; gx = 14; gy = 34 + mini(lvl, 5) * 6; gd = 1.0; shots = []; bombs = []
		for r in 5:
			for c in 9: g.append(Vector2i(c, r))
		walls = {}; for w in 4: for yy in 5: for xx in 8: if not (yy == 4 and xx in [3, 4]) and not (yy == 0 and xx in [0, 7]): walls[Vector2i(18 + w * 52 + xx * 4, 196 + yy * 4)] = true
	func gp(q: Vector2i) -> Vector2: return Vector2(gx + q.x * 18, gy + q.y * 15)
	func step(d: float, dir: Vector2, fire: bool, _p: float) -> void:
		fly(d); cool -= d; safe -= d; x = clampf(x + dir.x * 105.0 * d, 14, 210)
		if fire and shots.size() < 2 and cool <= 0.0: shots.append(Vector2(x, 222)); cool = .16; sfx("whoosh", 1.6, -10)
		beat -= d; if beat <= 0.0 and not g.is_empty():
			beat = maxf(.05, .62 * g.size() / 45.0 + .04 - lvl * .01); fr = 1 - fr; var lo: float = g.map(func(q): return gp(q).x).min(); var hi: float = g.map(func(q): return gp(q).x).max(); sfx("step", .7 + fr * .15, -14)
			if hi > 206 and gd > 0 or lo < 6 and gd < 0: gd = -gd; gy += 7.0
			else: gx += gd * 4.0
			if R.randf() < .20 + lvl * .05 and bombs.size() < 3 + lvl: var q: Vector2i = g[R.randi() % g.size()]; bombs.append(gp(q) + Vector2(6, 8))
			if g.any(func(q): return gp(q).y > 188): over = true; sfx("fall")
		if boss.is_empty():
			if R.randf() < d * .045: boss = {x = -16.0, v = 48.0}
		else: boss.x += boss.v * d; if boss.x > 236: boss = {}
		for i in range(shots.size() - 1, -1, -1):
			shots[i].y -= 270.0 * d; var s: Vector2 = shots[i]; var hit := s.y < 14; if _chip(s): hit = true
			for q in g: var p := gp(q); if s.x > p.x - 1 and s.x < p.x + 13 and s.y > p.y and s.y < p.y + 9: g.erase(q); score += [50, 40, 30, 20, 10][q.y]; burst(p + Vector2(6, 4), Color.WHITE, 10); sfx("hit", 1.5, -8); hit = true; break
			if not boss.is_empty() and s.y < 28 and absf(s.x - boss.x - 8) < 10: score += 200; burst(Vector2(boss.x + 8, 24), Color("ffd23c"), 20); sfx("level"); boss = {}; hit = true
			if hit: shots.remove_at(i)
		for i in range(bombs.size() - 1, -1, -1):
			bombs[i].y += (74.0 + lvl * 8.0) * d; var s: Vector2 = bombs[i]; if s.y > 238 or _chip(s): bombs.remove_at(i); continue
			if absf(s.x - x) < 9 and s.y > 220 and safe <= 0.0: bombs = []; burst(Vector2(x, 226), Color("ff8ad0"), 26); die(); safe = 1.6; break
		if g.is_empty(): lvl += 1; score += 200; sfx("good"); _wave()
	func _chip(s: Vector2) -> bool:
		for k: Vector2i in walls: if Rect2(k, Vector2(4, 4)).has_point(s): walls.erase(k); return true
		return false
	func draw(c: Control) -> void:
		for i in 24: c.draw_rect(Rect2(posmod(i * 71, 220), 20 + posmod(i * 43, 170), 1, 1), Color("4a5a90"))
		c.draw_rect(Rect2(0, 236, 224, 2), Color("ffd98a"))
		for q in g: var tint: Color = [Color("ff9ae0"), Color("ffd23c"), Color("ffd23c"), Color("6ae8f0"), Color("6ae8f0")][q.y]; c.draw_texture(spr("g1", G1) if fr else spr("g2", G2), gp(q).floor(), tint)
		for k in walls: c.draw_rect(Rect2(k, Vector2(4, 4)), Color("5ae08a") if (k.x / 4) % 2 else Color("e8f6ea"))
		for s in shots: c.draw_texture(spr("cone", ["ww.", "www", "nnn", ".n."]), (s - Vector2(1, 2)).floor())
		for s in bombs: c.draw_rect(Rect2((s as Vector2).floor() - Vector2(1, 2), Vector2(2, 5)), Color.WHITE)
		if not boss.is_empty(): c.draw_texture(spr("boss", ["......yy........", "....wwwwww......", "...wwkwwkww.....", ".sswwwwwwwwss...", "sssswwwwwwssss..", "......oo........", ".....o..o......."]), Vector2(boss.x, 20).floor())
		if not over and (safe <= 0.0 or fmod(safe, .2) < .1): c.draw_texture(spr("van", [".......w..........", "......www.........", ".......n..........", ".pppppppppppp.....", ".pwwwwwwwwwwpccc..", ".pwrwwrwwrwwpcccc.", ".pppppppppppppppp.", "wwwwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwwwyw", "..kkk.......kkk...", "..kkk.......kkk..."]), Vector2(x - 9, 224).floor())
		sparks(c)
	func bot(i: int) -> Array:
		var bad := bombs.filter(func(s): return absf(s.x - x) < 13 and s.y > 165)
		if not bad.is_empty(): return [Vector2(1 if bad[0].x < x and x < 200 or x < 22 else -1, 0), false]
		if g.is_empty(): return [Vector2.ZERO, false]
		var b_ := 1e9; var to := x; for q in g: var p := gp(q).x + 6 + gd * 8; if absf(p - x) < b_: b_ = absf(p - x); to = p
		return [Vector2(signf(to - x), 0) if absf(to - x) > 3 else Vector2.ZERO, i % 14 == 0]
	func icon() -> Texture2D: return spr("vi", ["...w....", "..www...", "pppppp..", "pwwwpcc.", "wwwwwwww", ".kk..kk."])

## -------------------------------------------------------------- BAT AND BALL: 1972, and still nobody's friend
class Bat extends Cart:
	var me := 128.0; var it := 128.0; var p := Vector2(112, 128); var v := Vector2.ZERO; var pts := [0, 0]; var wait_ := 1.0; var rally := 0; var srv := 1.0; var bh := 30.0; var err := 0.0
	func begin() -> void: how = "Slide up and down. First to nine"; slide = true; upright = true; lives = 1
	func step(d: float, dir: Vector2, _f: bool, ptr: float) -> void:
		fly(d); if dir.y != 0.0: me += dir.y * 190.0 * d
		elif ptr >= 0.0: me = move_toward(me, 24 + ptr * 224.0, 420.0 * d)
		me = clampf(me, 36, 238); var sk := .52 + minf(.36, pts[0] * .035); it = move_toward(it, clampf((p.y + v.y * .08 + err) if v.x > 0 else 134.0, 36, 238), (70.0 + 135.0 * sk) * d)
		if wait_ > 0.0:
			wait_ -= d; if wait_ <= 0.0: v = Vector2(srv * 118.0, R.randf_range(-60, 60)); rally = 0
			return
		p += v * d; if p.y < 26 and v.y < 0 or p.y > 246 and v.y > 0: v.y = -v.y; sfx("tick", .8)
		if v.x < 0 and p.x < 19 and p.x > 10 and absf(p.y - me) < bh * .5 + 3: _hit(me, 1.0)
		if v.x > 0 and p.x > 205 and p.x < 214 and absf(p.y - it) < bh * .5 + 3: _hit(it, -1.0)
		if p.x < -4 or p.x > 228:
			var mine := p.x > 100; pts[0 if mine else 1] += 1; score += 100 + rally * 10 if mine else 0; sfx("good" if mine else "no", 1.0, -6); srv = 1.0 if mine else -1.0; p = Vector2(112, 134); v = Vector2.ZERO; wait_ = .9; if pts.max() >= 9: over = true; if pts[0] >= 9: score += 500 + (9 - pts[1]) * 50
	func _hit(y: float, s: float) -> void: rally += 1; err = R.randfn(0.0, 6.0 + rally * .9); var sp := minf(420.0, absf(v.x) * 1.06); v = Vector2(s * sp, clampf(v.y * .3 + (p.y - y) * 9.0, -210, 210)); p.x = 19.5 if s > 0 else 204.5; sfx("tick", 1.5); burst(p, Color.WHITE, 4)
	func draw(c: Control) -> void:
		var w := Color("f2efe4"); for i in 19: c.draw_rect(Rect2(111, 24 + i * 12, 2, 7), Color(w, .5))
		c.draw_rect(Rect2(6, 21, 212, 2), w); c.draw_rect(Rect2(6, 249, 212, 2), w); text(c, str(pts[0]), Vector2(74, 62), w, 34); text(c, str(pts[1]), Vector2(134, 62), w, 34)
		c.draw_rect(Rect2(12, me - bh * .5, 5, bh), w); c.draw_rect(Rect2(207, it - bh * .5, 5, bh), w); if wait_ <= 0.0 or fmod(wait_, .3) < .15: c.draw_rect(Rect2(p - Vector2(3, 3), Vector2(6, 6)), w)
		sparks(c)
	func bot(_i: int) -> Array: return [Vector2.ZERO, false, clampf((p.y + sin(t * 3.0) * (11.0 + rally * .6) - 24.0) / 224.0, 0, 1)]
	func icon() -> Texture2D: return spr("no", ["."])

## -------------------------------------------------------------- SEA WALL: the tide always wins, but not before eleven
class Wall extends Cart:
	const CO := ["ff5a6a", "ff9a3c", "ffd23c", "5ae08a", "5ab8ff", "a070ff"]; var br := {}; var x := 112.0; var w := 34.0; var balls := []; var drops := []; var held := true; var wide := 0.0; var slow := 0.0; var combo := 0
	func begin() -> void: how = "Slide the boat. Tap on the right to let go"; slide = true; button = "GO"; _wall()
	func _wall() -> void:
		br = {}; for r in 6: for c in 10:
			var on: bool = [true, (c + r) % 2 == 0 or r < 2, absi(c - 4) + r < 7, c % 3 != 1 or r == 0, r % 2 == 0 or c in [0, 9]][(lvl - 1) % 5]; if on: br[Vector2i(c, r)] = 2 if r == 0 and lvl > 1 else 1
		_serve()
	func _serve() -> void: balls = [{p = Vector2(x, 226), v = Vector2.ZERO}]; held = true; drops = []; wide = 0.0; slow = 0.0
	func rect(k: Vector2i) -> Rect2: return Rect2(8 + k.x * 21, 34 + k.y * 11, 19, 9)
	func step(d: float, dir: Vector2, fire: bool, ptr: float) -> void:
		fly(d); wide -= d; slow -= d; w = lerpf(w, 52.0 if wide > 0.0 else 34.0, minf(1.0, d * 8.0)); if dir.x != 0.0: x += dir.x * 190.0 * d
		elif ptr >= 0.0: x = move_toward(x, ptr * 224.0, 620.0 * d)
		x = clampf(x, 7 + w * .5, 217 - w * .5); if held:
			balls[0].p = Vector2(x, 226); if fire: held = false; balls[0].v = Vector2(R.randf_range(-40, 40), -120.0 - lvl * 8.0); sfx("tick")
			return
		for i in range(balls.size() - 1, -1, -1):
			var q: Dictionary = balls[i]; var k := .62 if slow > 0.0 else 1.0; for z in 2:
				q.p += q.v * d * .5 * k; if q.p.x < 9 and q.v.x < 0 or q.p.x > 215 and q.v.x > 0: q.v.x = -q.v.x; sfx("tick", .9, -12)
				if q.p.y < 24 and q.v.y < 0: q.v.y = -q.v.y; sfx("tick", .9, -12)
				for b_: Vector2i in br:
					var r := rect(b_).grow(2.5); if not r.has_point(q.p): continue
					var e := [q.p.x - r.position.x, r.end.x - q.p.x, q.p.y - r.position.y, r.end.y - q.p.y]; if minf(e[0], e[1]) < minf(e[2], e[3]): q.v.x = absf(q.v.x) * (-1.0 if e[0] < e[1] else 1.0)
					else: q.v.y = absf(q.v.y) * (-1.0 if e[2] < e[3] else 1.0)
					br[b_] -= 1; combo += 1; score += 10 * (6 - b_.y) + mini(combo, 10) * 2; sfx("knock", 1.2 + combo * .05, -8); if br[b_] <= 0: br.erase(b_); burst(r.get_center(), Color(CO[b_.y]), 8); if R.randf() < .13: drops.append({p = r.get_center(), k = ["w", "s", "m", "l"][R.randi() % 4 if R.randf() < .4 else R.randi() % 3]})
					break
				if q.v.y > 0 and q.p.y > 226 and q.p.y < 234 and absf(q.p.x - x) < w * .5 + 3: var sp: float = minf(215.0 + lvl * 16.0, q.v.length() * 1.014); q.v = Vector2.from_angle(-PI * .5 + clampf((q.p.x - x) / (w * .5), -1, 1) * 1.05) * sp; combo = 0; sfx("tick", 1.4)
			if q.p.y > 254: balls.remove_at(i)
		for q in drops:
			q.p.y += 62.0 * d; if not (q.p.y > 224 and q.p.y < 238 and absf(q.p.x - x) < w * .5 + 5): continue
			q.p.y = 999.0; score += 50; sfx("chime", 1.0, -4)
			if q.k == "w": wide = 14.0
			elif q.k == "s": slow = 9.0
			elif q.k == "l": lives = mini(lives + 1, 5)
			elif not balls.is_empty(): var v0: Vector2 = balls[0].v; for a: float in [-.5, .5]: balls.append({p = balls[0].p, v = v0.rotated(a)})
		drops = drops.filter(func(q): return q.p.y < 250)
		if balls.is_empty():
			die(); if not over: _serve()
		elif br.is_empty(): lvl += 1; score += 300; sfx("level"); _wall()
	func draw(c: Control) -> void:
		for i in 7: c.draw_rect(Rect2(6, 100 + i * 20, 212, 1), Color("16324a"))
		c.draw_rect(Rect2(4, 18, 216, 3), Color("7fd6e8")); c.draw_rect(Rect2(4, 18, 3, 238), Color("7fd6e8")); c.draw_rect(Rect2(217, 18, 3, 238), Color("7fd6e8"))
		for k: Vector2i in br: var r := rect(k); var q := Color(CO[k.y]); c.draw_rect(r, q.darkened(.4)); c.draw_rect(Rect2(r.position, r.size - Vector2(1, 1)), q if br[k] == 1 else Color("d5d9e0")); c.draw_rect(Rect2(r.position + Vector2(1, 1), Vector2(r.size.x - 4, 1)), Color(1, 1, 1, .45))
		c.draw_rect(Rect2(x - w * .5, 230, w, 5), Color("ffb03c")); c.draw_rect(Rect2(x - w * .5 + 3, 235, w - 6, 3), Color("d9483c"))
		if not held: c.draw_rect(Rect2(x - 3, 225, 6, 5), Color("f2efe4"))
		for q in balls: c.draw_circle(q.p, 3.0, Color.WHITE)
		for q in drops: c.draw_circle(q.p, 6.0, {w = Color("ffb03c"), s = Color("5ab8ff"), m = Color("ff8ad0"), l = Color("5ae08a")}[q.k]); text(c, (q.k as String).to_upper(), q.p + Vector2(-3, 4), Color("14141c"), 9)
		for i in 10: c.draw_rect(Rect2(8 + i * 21 + sin(t * 2.0 + i) * 4.0, 247 + sin(t * 3.0 + i * 1.3) * 1.5, 13, 2), Color("4a8cff"))
		sparks(c)
	func bot(i: int) -> Array:
		var y := -1.0; var tx := x
		for q in balls:
			if q.v.y > 0 and q.p.y > y: y = q.p.y; tx = q.p.x
		return [Vector2.ZERO, held and i % 30 == 0, clampf((tx + sin(t * 2.3) * (11.0 + t * .10)) / 224.0, 0, 1)]

## -------------------------------------------------------------- CONGER: it eats, it grows, it regrets both
class Conger extends Cart:
	const N := 20; const C := 11.0; const OX := 2.0; const OY := 22.0; var b_ := []; var d_ := Vector2i(1, 0); var q_ := []; var food := Vector2i(14, 10); var fk := 0; var pots := []; var mv := 0.0; var grow := 4; var gold := 0.0; var ate := 0
	func begin() -> void: how = "Swipe to turn. Don't eat yourself, or a lobster pot"; keep = true; _new()
	func _new() -> void: b_ = [Vector2i(5, 10), Vector2i(4, 10), Vector2i(3, 10)]; d_ = Vector2i(1, 0); q_ = []; grow = 3; pots = pots.filter(func(p): return p.y != 10); b.dir = Vector2.ZERO; _food()
	func _food() -> void:
		for i in 400:
			food = Vector2i(R.randi() % N, R.randi() % N); if not food in b_ and not food in pots: break
		fk = 1 if ate % 5 == 4 else 0; gold = 7.0
	func step(d: float, dir: Vector2, _f: bool, _p: float) -> void:
		fly(d); var w := Vector2i(dir); if w != Vector2i.ZERO and w != (q_[-1] if not q_.is_empty() else d_) and q_.size() < 2: q_.append(w)
		if fk: gold -= d; if gold <= 0.0: fk = 0
		mv += d * (6.5 + minf(ate * .16, 7.0)); if mv < 1.0: return
		mv -= 1.0; if not q_.is_empty(): var n: Vector2i = q_.pop_front(); if n != -d_: d_ = n
		var h: Vector2i = b_[0] + d_
		if h.x < 0 or h.y < 0 or h.x >= N or h.y >= N or h in pots or h in b_.slice(0, -1):
			for z in b_: burst(cell(z), Color("5ae06a"), 2)
			die(); if not over: _new()
			return
		b_.push_front(h); if grow > 0: grow -= 1
		else: b_.pop_back()
		if h == food:
			ate += 1; grow += 2; score += 250 if fk else 40 + ate * 2; sfx("chime" if fk else "purr", 1.4, -6); burst(cell(h), Color("ffd23c"), 8); if ate % 4 == 0 and pots.size() < 14: _pot()
			_food()
	func _pot() -> void: for i in 60: var p := Vector2i(1 + R.randi() % (N - 2), 1 + R.randi() % (N - 2)); if not p in b_ and not p in pots and (p - b_[0]).length() > 5: pots.append(p); return
	func cell(p: Vector2i) -> Vector2: return Vector2(OX + p.x * C + 5.5, OY + p.y * C + 5.5)
	func draw(c: Control) -> void:
		c.draw_rect(Rect2(OX - 1, OY - 1, N * C + 2, N * C + 2), Color("0a2038")); c.draw_rect(Rect2(OX - 1, OY - 1, N * C + 2, N * C + 2), Color("3a8ab8"), false, 1.0); for i in 30: c.draw_rect(Rect2(8 + posmod(i * 47, 206), 28 + posmod(i * 83 - int(t * 9.0), 208), 2, 2), Color("1c4a6a"))
		for p in pots: c.draw_texture(spr("pot", [".oooooooo.", "ono.oo.ono", "oo.o..o.oo", "o.o.oo.o.o", "oo.o..o.oo", "o.o.oo.o.o", "nnnnnnnnnn"]), cell(p) - Vector2(5, 4))
		for i in range(b_.size() - 1, -1, -1): var p := cell(b_[i]); var r := 5.0 if i < b_.size() - 2 else 3.5; c.draw_circle(p, r, Color("5ac85a") if (i / 2) % 2 else Color("3a9a4a")); if i > 0: c.draw_line(p, cell(b_[i - 1]), Color("3a9a4a"), r * 1.6)
		var h := cell(b_[0]); c.draw_circle(h, 5.6, Color("7ae86a")); var s := Vector2(d_.y, d_.x) * 2.6; for k: float in [-1.0, 1.0]: c.draw_circle(h + Vector2(d_) * 1.5 + s * k, 1.7, Color.WHITE); c.draw_circle(h + Vector2(d_) * 2.2 + s * k, .9, Color("14141c"))
		c.draw_texture(spr("fg", ["..yyy...y", ".yyyyy.yy", "ykyyyyyyy", "yyyyyy.yy", "..yyy...y"]) if fk else spr("fi", ["..ccc...c", ".ccccc.cc", "ckccccccc", "cccccc.cc", "..ccc...c"]), cell(food) - Vector2(4, 2 + sin(t * 4.0))); if fk: text(c, "%d" % ceili(gold), cell(food) + Vector2(6, -2), Color("ffd23c"), 8)
		sparks(c)
	func bot(_i: int) -> Array:
		# whichever way is nearest and not shut
		var hd: Vector2i = b_[0]; var bs := 1e9; var o := d_; for v: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var h := hd + v; if v == -d_ or h.x < 0 or h.y < 0 or h.x >= N or h.y >= N or h in pots or h in b_: continue
			var k := float((h - food).length_squared()); if k < bs: bs = k; o = v
		return [Vector2(o), false]
	func icon() -> Texture2D: return spr("ci", ["..gg....", ".gggg...", "gkggggg.", "ggggg.gg", ".ggg...g"])
