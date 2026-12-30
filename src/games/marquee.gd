class_name Marquee
extends Control
## The front of a machine while nobody is playing it: its name, its colours, and one tap to begin. The old cabinets have theirs on the tube
## itself (see Retro); this is for everything newer.
signal go
const INK := Color("0a0f22"); const CREAM := Color("fff6e4")
## look, three colours
const LOOK := {race = [0, "3a1a6e", "ff3f8e", "3fe6ff"], shoot = [1, "16302c", "d8342c", "c8e8b8"], guitar = [2, "4a1020", "ff5a2a", "ffc23c"], dance = [3, "2a1060", "ff4fb0", "3fd8ff"], vrsword = [4, "141a5a", "ff3fae", "4ff0ff"], vrdarts = [4, "3a1460", "ffb03c", "a07aff"],
	pin = [5, "123a8a", "1d55b4", "ffd23c"], pin2 = [5, "0f4a44", "17706a", "ffb84a"], punch = [5, "a01820", "d42c2c", "ffd84a"], airh = [4, "0a3a6a", "ff4a5a", "8ae8ff"], hoops = [5, "c8501a", "e87424", "ffe08a"],
	pusher = [6, "f6c43c", "1f8fc0", "fff0c8"], pusher10 = [6, "c0ccd8", "2a5fa8", "f4f8fc"], claw = [6, "ff7aa8", "2fa8c8", "ffe4ee"], whack = [6, "ff8a5a", "1f9ab0", "ffe8d0"], skee = [6, "7a5ae0", "1f9ab0", "e8e0ff"], darts = [7, "2a5a3a", "d8342c", "fff0c0"], pool = [7, "14604a", "e8b43c", "fff0c0"]}
var t := 0.0; var out := -1.0; var head := ""; var small := ""; var price := ""; var how := ""; var board := []; var back: ColorRect; var mat: ShaderMaterial; var logo: Texture2D; var art: Texture2D; var hue := Color("ff4a7a"); var hue2 := Color("4ff0ff"); var slot := false; var show_: Control; var no := 0.0; var rain := []; var maker := ""; var full := false; var cast := []; var wheel: Texture2D
const FULL := ["race", "shoot"] ## these are already a whole picture: only the light changes

static func _back(l: Array) -> ColorRect:
	var r := ColorRect.new(); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; var m := ShaderMaterial.new(); m.shader = Mats.shader("title"); m.set_shader_parameter("mode", l[0]); m.set_shader_parameter("a", Color(l[1])); m.set_shader_parameter("b", Color(l[2])); m.set_shader_parameter("c", Color(l[3])); r.material = m; return r
## For something real on a lit stage: the picture goes behind it and the machine itself stands in the light, on the right
static func stage(b: Booth) -> Marquee:
	var q := Marquee.new(); var l: Array = LOOK.get(b.kind, [5, "123a8a", "1d55b4", "ffd23c"]); q.hue = Color(l[2]); q.hue2 = Color(l[3]); q.head = b.info()[0]; q.how = b.info()[3]; q.price = "FREE" if b.fee() <= 0.0 else money(b.fee()); q.show_ = b.shown
	q.back = _back(l); q.full = b.kind in FULL; b.add_child(q.back); b.move_child(q.back, 1); q.back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); q.mat = q.back.material
	if not b.rival.is_empty(): var o := b.rival.duplicate(); o.append(["YOU", b.best]); o.sort_custom(func(x, y): return x[1] > y[1]); q.board = o.slice(0, 3)
	q._in(b); b.move_child(q, b.hud.get_index()); return q
## For a machine with a screen: its own painting, lights and falling symbols over the whole of it
static func screen(f: Fruity) -> Marquee:
	var q := Marquee.new(); q.slot = true; q.logo = f.logo.get(f.id); q.art = f.bg.get(f.id); q.head = f.s.m.name; q.maker = f.s.m.maker; q.how = str(f.s.m.blurb).to_upper(); q.hue = Color(f.s.m.hue); q.hue2 = Color("ffd84a"); q.price = "FROM " + money(f.stakes()[0]); q._in(f); f.move_child(q, 2)
	q.cast = stars(f.s.m); if f is Digi and f.id == "vroul": q.wheel = f.wtex
	var r := RandomNumberGenerator.new(); r.seed = hash(f.id)
	for i in 26: q.rain.append([r.randf(), r.randf(), r.randf_range(.5, 1.0), r.randf() * TAU, r.randf_range(-2.0, 2.0)])
	return q
static func money(v: float) -> String: return "%dp" % roundi(v * 100.0) if v < 1.0 else G.gbp(v)
static func stars(m: Dictionary) -> Array: ## the five pictures worth most on it, best first
	var p: Variant = m.get("pays", null); var ks := []
	if p is Dictionary: ks = (p as Dictionary).keys(); ks.sort_custom(func(x, y): return (p[x].max() if p[x] is Array else p[x]) > (p[y].max() if p[y] is Array else p[y]))
	for z in [m.get("wild", ""), m.get("scat", "")]: if str(z) != "" and not z in ks: ks.insert(mini(1, ks.size()), z)
	ks = ks.filter(func(z): return Cab.ix.has(z)); return ks.slice(0, 5) if ks.size() > 2 else ["seven", "diamond", "bell", "bar", "cherry"]
func _in(p: Control) -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(self); set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); Au.play("whoosh", .8, -8.0); if slot: Au.play("chime", .8, -10.0)
func refuse() -> void: no = 1.2
func leave() -> void: ## the picture breaks up and he is at the machine
	if out >= 0.0: return
	out = 0.0; Au.play("whoosh", 1.2, -5.0); go.emit()
func _process(d: float) -> void:
	d = minf(d, .05); t += d; no = maxf(0.0, no - d); if out >= 0.0: out += d * 2.6
	var k := smoothstep(0.0, 1.0, out) if out >= 0.0 else 0.0
	if show_ and is_instance_valid(show_): # the machine leans in from the right, and slides to the middle once he starts
		var e := 1.0 - pow(1.0 - clampf(t * 1.5, 0.0, 1.0), 3.0); show_.pivot_offset = size * .5; var m := (1.0 - k); show_.position = Vector2(0.0 if full else size.x * lerpf(.75, .215, e) * m, 0.0 if full else sin(t * 1.1) * 7.0 * m); show_.scale = Vector2.ONE * (1.0 + ((.07 + .05 * sin(t * .5)) if full else .03 * sin(t * .8)) * m); show_.rotation = 0.0 if full else .028 * sin(t * .6) * m
	if mat: mat.set_shader_parameter("t", t); mat.set_shader_parameter("ar", size.x / maxf(1.0, size.y)); back.modulate.a = 1.0 - k
	if out >= 1.0:
		if show_ and is_instance_valid(show_): show_.position = Vector2.ZERO; show_.scale = Vector2.ONE; show_.rotation = 0.0
		if back: back.queue_free()
		queue_free(); return
	queue_redraw()
func _exit_tree() -> void: if back and is_instance_valid(back) and not back.is_queued_for_deletion(): back.queue_free()

static func lines(s: String, most := 9) -> Array: ## the name, broken where a sign painter would break it
	var o := [""]
	for q in s.split(" "):
		if o[-1] == "" or (o[-1] + " " + q).length() <= most: o[-1] = (o[-1] + " " + q).strip_edges()
		else: o.append(q)
	return o
func _word(s: String, p: Vector2, z: int, n0: int, off: float) -> void: # letters land one after another, then a light runs along them
	var x := p.x; var F := UI.F_TITLE; var gl := fposmod(t * 1.1, 3.2) * size.x * .5
	for pass_ in 3:
		x = p.x
		for i in s.length():
			var ch := s[i]; var w := F.get_string_size(ch, 0, -1, z).x; var u := clampf(t * 5.0 - (n0 + i) * .32, 0.0, 1.0); var e := 1.0 - pow(1.0 - u, 3.0);
			if u > 0.0 and ch != " ":
				var q := Vector2(x + off, p.y - (1.0 - e) * 240.0 + sin(t * 2.2 + (n0 + i) * .5) * 3.0); draw_set_transform(q, -.045 + (1.0 - e) * .5, Vector2.ONE * (1.0 + (1.0 - e) * .7))
				if pass_ == 0: draw_string(F, Vector2(z * .055, z * .07), ch, 0, -1, z, Color(hue.darkened(.55), e)); draw_string_outline(F, Vector2(z * .055, z * .07), ch, 0, -1, z, int(z * .16), Color(hue.darkened(.55), e))
				elif pass_ == 1: draw_string_outline(F, Vector2.ZERO, ch, 0, -1, z, int(z * .17), Color(INK, e))
				else: var g := exp(-pow((x - gl) / (z * .5), 2.0)); draw_string(F, Vector2.ZERO, ch, 0, -1, z, Color(CREAM.lerp(hue2, .75 if (n0 + i) % 2 else 0.0).lerp(Color.WHITE, g), e))
			x += w * 1.03
	draw_set_transform(Vector2.ZERO)
func _long(s: String, z: int) -> float:
	var w := 0.0; for ch in s: w += UI.F_TITLE.get_string_size(ch, 0, -1, z).x * 1.03
	return w
func _tap(p: Vector2, wide := 0.0) -> void: # the one thing to do here
	var s := "NOT ENOUGH CHANGE" if no > 0.0 else "TAP TO PLAY"; var z := int(size.y * .058); var F := UI.F_TITLE; var w := F.get_string_size(s, 0, -1, z).x; var w2 := F.get_string_size(price, 0, -1, z).x; var H := z * 1.7; var pu := .5 + .5 * sin(t * 4.2); var W := w + w2 + z * 2.6; if wide > 0.0: p.x -= W * .5
	var sk := H * .28; var bar := func(r: Rect2, c: Color) -> void: draw_colored_polygon(PackedVector2Array([r.position + Vector2(sk, 0), Vector2(r.end.x + sk, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), c)
	bar.call(Rect2(p + Vector2(8, 9), Vector2(W, H)), Color(INK, .75)); bar.call(Rect2(p - Vector2.ONE * (3.0 + pu * 5.0), Vector2(W, H) + Vector2.ONE * (6.0 + pu * 10.0)), Color(hue2, .35 + .4 * pu)); bar.call(Rect2(p, Vector2(W, H)), Color("d8342c") if no > 0.0 else CREAM); bar.call(Rect2(p + Vector2(w + z * 1.25, 0), Vector2(W - w - z * 1.25, H)), INK)
	draw_string(F, p + Vector2(z * .75, z * 1.22), s, 0, -1, z, CREAM if no > 0.0 else INK); draw_string(F, p + Vector2(w + z * 1.9, z * 1.22), price, 0, -1, z, hue2)
func _draw() -> void:
	var k := smoothstep(0.0, 1.0, out) if out >= 0.0 else 0.0; var F := UI.F_TITLE; var m := UI.margin()
	if slot: _slot(k); return
	if k > 0.0: draw_set_transform(Vector2.ZERO); modulate.a = 1.0 - k
	if full: # darker towards the name
		var W := size.x * .72; draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(W, 0), Vector2(W * .8, size.y), Vector2(0, size.y)]), PackedColorArray([Color(INK, .82), Color(INK, 0), Color(INK, 0), Color(INK, .82)]))
	var L := lines(head); var wide := size.x * .47; var z := int(size.y * (.27 if L.size() <= 2 else .20)); for l in L: z = int(minf(z, z * wide / maxf(1.0, _long(l, z))))
	var y := size.y * .5 - (L.size() - 1) * z * .56 + z * .10; var n := 0; var x := m + 8.0 - k * size.x * .5
	for i in L.size(): _word(L[i], Vector2(x + i * z * .16, y + i * z * 1.12), z, n, 0.0); n += L[i].length()
	var ye := y + (L.size() - 1) * z * 1.12; var a := clampf(t * 2.0 - 1.6, 0.0, 1.0); var hz := int(size.y * .032); var hl := lines(how.to_upper(), 34)
	for i in hl.size(): var hp := Vector2(x + 6, ye + size.y * .085 + i * hz * 1.2); draw_string_outline(F, hp, hl[i], 0, -1, hz, 8, Color(INK, a)); draw_string(F, hp, hl[i], 0, -1, hz, Color(CREAM, a))
	if a > 0.0: _tap(Vector2(x + 4, minf(ye + size.y * .095 + hl.size() * hz * 1.2, size.y - size.y * .16) + (1.0 - a) * 60.0))
	for i in board.size(): # who to beat
		var u := clampf(t * 2.0 - 1.8 - i * .2, 0.0, 1.0); var bz := int(size.y * .034); var s := "%d  %s  %d" % [i + 1, board[i][0], board[i][1]]; var w := F.get_string_size(s, 0, -1, bz).x; var p := Vector2(size.x - m - w - 26 + (1.0 - u) * 300.0 + k * 400.0, size.y * .80 + i * bz * 1.45); draw_rect(Rect2(p - Vector2(14, bz * 1.05), Vector2(w + 28, bz * 1.36)), Color(hue2 if board[i][0] == "YOU" else INK, .88 * u)); draw_string(F, p, s, 0, -1, bz, Color(INK if board[i][0] == "YOU" else CREAM, u))
func _slot(k: float) -> void:
	var c := size * .5; var R := size.length(); if k > 0.0: modulate.a = 1.0 - k
	if art: var q := size.x / size.y; var ts := art.get_size(); var sc := maxf(size.x / ts.x, size.y / ts.y) * (1.10 + .03 * sin(t * .5) + k * .5); var sz := ts * sc; draw_texture_rect(art, Rect2(c - sz * .5 + Vector2(sin(t * .35) * size.x * .018, 0), sz), false, Color.WHITE)
	var n := 16; var ray := PackedVector2Array(); for i in n: var a := i * TAU / n + t * .16; ray = PackedVector2Array([c - Vector2(0, size.y * .10), c + Vector2.from_angle(a) * R, c + Vector2.from_angle(a + TAU / n * .5) * R]); draw_colored_polygon(ray, Color(hue2, .13))
	draw_rect(Rect2(Vector2.ZERO, size), Color(hue.darkened(.65), .10))
	for q in rain: # coins coming down, turning as they come
		var y := fposmod(q[1] + t * .16 * q[2], 1.2) - .1; var p := Vector2(q[0] * size.x + sin(t * .7 + q[3]) * 20.0, y * size.y); var r: float = size.y * .030 * q[2]; var f := cos(t * 2.4 * q[2] + q[3]); draw_set_transform(p, q[3] + t * q[4] * .3, Vector2(maxf(.10, absf(f)), 1.0)); draw_circle(Vector2(2, 3), r, Color(INK, .35), true, -1, true); draw_circle(Vector2.ZERO, r, Color("d8921c"), true, -1, true); draw_circle(Vector2.ZERO, r * .80, Color("ffd84a") if f > 0.0 else Color("f2b51c"), true, -1, true); draw_arc(Vector2.ZERO, r * .55, 0, TAU, 14, Color("b8740c"), r * .12, true)
	draw_set_transform(Vector2.ZERO)
	if wheel: var wr := size.y * .21; draw_set_transform(Vector2(c.x, size.y * .54), t * .9, Vector2.ONE); draw_circle(Vector2(0, 0), wr * 1.06, Color(INK, .5)); draw_texture_rect(wheel, Rect2(-Vector2.ONE * wr, Vector2.ONE * wr * 2.0), false); draw_set_transform(Vector2.ZERO)
	else:
		for i: int in [4, 3, 2, 1, 0]: # what he is hoping to see, best in the middle, each taking its turn to jump
			if i >= cast.size(): continue
			var slot_ := [0.0, -1.0, 1.0, -2.0, 2.0][i] as float; var u := clampf(t * 1.8 - .5 - i * .14, 0.0, 1.0); var e := 1.0 - exp(-u * 5.0) * cos(u * 10.0); var jp := pow(maxf(0.0, sin(t * 1.7 - i * 1.25)), 8.0); var z := size.y * (.30 - absf(slot_) * .035) * e * (1.0 + jp * .13); var p := Vector2(c.x + slot_ * size.y * .235, size.y * (.545 + absf(slot_) * .012) - jp * size.y * .025); draw_circle(p, z * .56, Color(hue2, .14 + jp * .22), true, -1, true); draw_set_transform(p, slot_ * .05 + sin(t * 1.4 + i) * .035); Cab.sym(self, cast[i], Rect2(-Vector2.ONE * z * .5 + Vector2(5, 8), Vector2.ONE * z), Color(0, 0, 0, .45)); Cab.sym(self, cast[i], Rect2(-Vector2.ONE * z * .5, Vector2.ONE * z)); draw_set_transform(Vector2.ZERO)
	if logo: # the name drops in, bounces, and breathes
		var u := clampf(t * 1.5, 0.0, 1.0); var e := 1.0 - exp(-u * 5.5) * cos(u * 11.0); var ts := logo.get_size(); var s := minf(size.x * .84 / ts.x, size.y * .40 / ts.y) * (1.0 + .022 * sin(t * 2.0) + k * .6); var p := Vector2(c.x, lerpf(-size.y * .3, size.y * .245, e)); draw_set_transform(p, .02 * sin(t * 1.3), Vector2.ONE * s)
		for i in 10: draw_texture(logo, -ts * .5 + Vector2.from_angle(i * TAU / 10.0) * (7.0 + 3.0 * sin(t * 4.0)) / s, Color(hue2, .13))
		draw_texture(logo, -ts * .5 + Vector2(6, 9) / s, Color(0, 0, 0, .55)); draw_texture(logo, -ts * .5); draw_set_transform(Vector2.ZERO)
	var a := clampf(t * 2.0 - 1.4, 0.0, 1.0); var F := UI.F_TITLE; var hz := int(size.y * .038); var w := F.get_string_size(how, 0, -1, hz).x; var hp := Vector2(c.x - w * .5, size.y * .755); draw_string_outline(F, hp, how, 0, -1, hz, 10, Color(INK, a)); draw_string(F, hp, how, 0, -1, hz, Color(CREAM, a)); if a > 0.0: _tap(Vector2(c.x, size.y * .80 + (1.0 - a) * 80.0), 1.0)
	var mz := int(size.y * .026); draw_string_outline(F, Vector2(UI.margin(), size.y - 46), maker, 0, -1, mz, 8, Color(INK, a)); draw_string(F, Vector2(UI.margin(), size.y - 46), maker, 0, -1, mz, Color(CREAM, a * .9))
	var N := int(size.x / 46.0); var M := int(size.y / 46.0); var step := int(t * 9.0) # bulbs all the way round, chasing
	for i in (N + M) * 2:
		var p := Vector2((i + .5) * size.x / N, 13) if i < N else (Vector2(size.x - 13, (i - N + .5) * size.y / M) if i < N + M else (Vector2(size.x - (i - N - M + .5) * size.x / N, size.y - 13) if i < N * 2 + M else Vector2(13, size.y - (i - N * 2 - M + .5) * size.y / M))); var on := posmod(i - step, 4) < 2
		if on: draw_circle(p, 17.0, Color(hue2, .20))
		draw_circle(p, 8.5, Color("fff4c0") if on else hue.darkened(.35), true, -1, true)
