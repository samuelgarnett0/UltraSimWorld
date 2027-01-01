class_name Album
extends Control
## The card album: pages of sleeves, a big look at any card, selling and sending away for grading, opening packs, and a game at the table.
signal got(i: int)
var mode := "look"; var l := []; var page := 0; var big := -1; var t := 0.0; var tb := 0.0; var btns := {}; var face := []; var title := "Card album"; var foe := []; var hand := []; var score := [0, 0]; var played := [-1, -1]; var msg := ""

static func _new(m: String) -> Album: var a := Album.new(); a.mode = m; a.set_meta("covers", true); UI._open(a); Au.play("open"); return a
## A real card to hold: both faces drawn once into a texture
static func model(q: Array) -> Node3D:
	var n := Node3D.new(); var sv := SubViewport.new(); sv.size = Vector2i(1024, 720); sv.disable_3d = true; sv.transparent_bg = true; sv.render_target_update_mode = SubViewport.UPDATE_ONCE; var c := Sheet.new(); c.q = q; c.size = Vector2(1024, 720); sv.add_child(c); n.add_child(sv)
	for side in 2:
		var i := MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2(.063, .0886); i.mesh = m; var t := StandardMaterial3D.new(); t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; t.albedo_texture = sv.get_texture(); t.uv1_scale = Vector3(.5, 1, 1); t.uv1_offset = Vector3(.5 * (1 - side), 0, 0); t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; t.alpha_scissor_threshold = .4; t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; i.material_override = t; i.position.y = .0443; i.position.z = .0004 * (1 - side * 2); i.rotation.y = PI * side; n.add_child(i)
	return n
class Sheet extends Control:
	var q := []
	func _draw() -> void: Album.paint(self, Rect2(4, 4, 504, 712), q, 1.2); Album.rear(self, Rect2(516, 4, 504, 712))
static func open(m := "look") -> void:
	if not UI.auto.is_empty(): UI.auto.pop_front(); return
	var a := _new(m); a._sort(); await a.got; UI._close(a)
static func unwrap(cards: Array, ti := "New pack") -> void:
	Cards.mine().append_array(cards)
	if not UI.auto.is_empty(): return
	var a := _new("pack"); a.title = ti; a.l = cards; for i in cards.size(): a.face.append(-1.0)
	await a.got; UI._close(a)
static func duel() -> int:
	if not UI.auto.is_empty(): return 1
	var a := _new("duel"); a.title = "Tidefall: best of five"; var all := Cards.mine().duplicate(); all.sort_custom(func(x, y): return Cards.ALL[int(x[0])][4] > Cards.ALL[int(y[0])][4]); a.hand = all.slice(0, 10); a.hand.shuffle(); a.hand = a.hand.slice(0, 5); for i in 5: a.foe.append(Cards.draw(["c", "u", "u", "r", "c"][i]))
	a.foe.shuffle(); a.msg = "Pick a card. Tide beats Ember, Ember beats Moss, Moss beats Gale, Gale beats Tide."; var r: int = await a.got; UI._close(a); return r
func _sort() -> void: l = Cards.mine().duplicate(); l.sort_custom(func(a, b): return Cards.worth(a) > Cards.worth(b) if mode != "look" else (int(a[0]) < int(b[0]) if a[0] != b[0] else Cards.worth(a) > Cards.worth(b)))
func _cols() -> int: return maxi(4, int((size.x - 2 * UI.margin()) / 168.0))
func _rows() -> int: return maxi(2, int((size.y - 190) / 226.0))
func _rect(i: int) -> Rect2: ## the i-th card on the page
	var c := _cols(); var z := Vector2(148, 206); if mode == "pack": c = 4 if size.x < size.y * 1.5 else l.size(); z = Vector2(148, 206) * minf(1.25, (size.x - 80) / (c * 166.0))
	var g := z + Vector2(16, 18); var n: int = ceili(minf(l.size(), _cols() * _rows()) / float(c)); var w := g.x * c - 16; var top := 104.0 if mode != "pack" else maxf(100, (size.y - n * g.y) * .5 - 6); return Rect2(Vector2((size.x - w) * .5 + (i % c) * g.x, top + (i / c) * g.y), z)
func _pages() -> int: return maxi(1, ceili(l.size() / float(_cols() * _rows())))
func _hand(i: int) -> Rect2: var z := Vector2(140, 195) * clampf(minf(size.x / 860.0, size.y / 620.0), .8, 1.5); var g := z.x + 12; return Rect2(Vector2(size.x * .5 - g * hand.size() * .5 + i * g, size.y - z.y - 26), z)
func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	for k in btns:
		if (btns[k] as Rect2).has_point(e.position): Au.play("tick"); _press(k); return
	match mode:
		"pack":
			var all := true
			for i in l.size():
				if face[i] < 0.0:
					all = false
					if _rect(i).has_point(e.position): face[i] = t; Au.play("cardflip" if Cards.ALL[int(l[i][0])][2] in ["c", "u"] else "good"); return
			if not all:
				for i in l.size(): if face[i] < 0.0: face[i] = t
				Au.play("cardflip"); return
			if all and t - (face.max() as float) > .7: got.emit(0)
		"duel":
			if played[0] >= 0: return
			for i in hand.size():
				if _hand(i).has_point(e.position) and hand[i] != null: _play(i); return
		_:
			if big >= 0: big = -1; return
			for i in _cols() * _rows():
				var j := page * _cols() * _rows() + i
				if j < l.size() and _rect(i).has_point(e.position): big = j; tb = t; Au.play("card"); return
func _press(k: String) -> void:
	match k:
		"back":
			if big >= 0: big = -1
			else: got.emit(score[0] - score[1])
		"next": page = (page + 1) % _pages()
		"prev": page = (page + _pages() - 1) % _pages()
		"sell": var q: Array = l[big]; G.earn(snappedf(Cards.worth(q) * .62, .05)); Cards.mine().erase(q); G.add_xp("business", 6 + Cards.worth(q) * .4); Au.play("notes"); big = -1; _sort(); page = mini(page, _pages() - 1)
		"grade":
			if not G.pay(18): return
			var q: Array = l[big]; Cards.mine().erase(q); G.s.grading = G.s.get("grading", []) + [[q, int(G.s.day) + 4]]; UI.toast("Sent off. Back in four days, in a plastic slab.", UI.TEAL); big = -1; _sort()
		"bulk":
			var sum := 0.0
			for q in l.duplicate():
				if Cards.worth(q) < .6 and l.filter(func(x): return x[0] == q[0]).size() > 1: sum += Cards.worth(q) * .5; Cards.mine().erase(q); l.erase(q)
			if sum > 0: G.earn(snappedf(sum, .05)); Au.play("coins")
			_sort(); page = 0
func _play(i: int) -> void:
	var me: Array = hand[i]; var n: int = score[0] + score[1] + played.count(-2); var rd := foe.pop_front() as Array; played = [i, 0]; var a: Array = Cards.ALL[int(me[0])]; var b: Array = Cards.ALL[int(rd[0])]
	var pa: int = a[4] + (2 if Cards.BEATS[a[1]] == b[1] else 0) + randi() % 3; var pb: int = b[4] + (2 if Cards.BEATS[b[1]] == a[1] else 0) + randi() % 3 + n * 0; set_meta("duel", [me, rd, pa, pb]); tb = t; Au.play("slam"); msg = "%s, %d, against %s, %d" % [a[0], pa, b[0], pb]
	if pa > pb: score[0] += 1
	elif pb > pa: score[1] += 1
	hand[i] = null; await get_tree().create_timer(1.9).timeout; played = [-1, -1]; set_meta("duel", [])
	if foe.is_empty() or maxi(score[0], score[1]) >= 3: got.emit(score[0] - score[1])
func _process(d: float) -> void: t += d; queue_redraw()
func _btn(k: String, r: Rect2, tx: String, c := UI.ACID) -> void: btns[k] = r; UI.bar(self, r, Color(0, 0, 0, .95), 1, c, .26); var w := UI.F_TITLE.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x; draw_string(UI.F_TITLE, r.position + Vector2((r.size.x - w) * .5, r.size.y * .5 + 8), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, c)
func _draw() -> void:
	var s := size; btns = {}; draw_rect(Rect2(Vector2.ZERO, s), Color("0b1220")); for i in 9: draw_colored_polygon(PackedVector2Array([Vector2(-80 + i * s.x * .16, 0), Vector2(-20 + i * s.x * .16, 0), Vector2(-180 + i * s.x * .16, s.y), Vector2(-240 + i * s.x * .16, s.y)]), Color(.20, .45, .6, .05))
	UI.bar(self, Rect2(0, 20, UI.margin() + UI.F_TITLE.get_string_size(title.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x + 44, 54), Color(0, 0, 0, .97), 1, UI.ACID); UI.ransom(self, title.to_upper(), Vector2(UI.margin() + 4, 60), 36, 5, [UI.PAPER], clampf(t * 2.6, 0, 1))
	if mode == "duel": _duel(); return
	if mode == "pack":
		for i in l.size():
			var u := clampf((t - face[i]) * 3.6, 0, 1) if face[i] >= 0.0 else 0.0; var e := clampf(t * 3.0 - i * .16, 0, 1); var r := _rect(i); r.position.y += (1.0 - e) * 300.0; var k := absf(cos(u * PI)); var m := Rect2(r.position + Vector2(r.size.x * (1 - k) * .5, 0), Vector2(r.size.x * k, r.size.y))
			if u < .5: _backside(m)
			else: _card(m, l[i], u >= 1.0)
		draw_string(UI.F_BOLD, Vector2(s.x * .5 - 150, s.y - 30), "Tap a card to turn it over" if face.has(-1.0) else "Tap anywhere to put them in the album", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("a9dbe3")); return
	draw_string(UI.F_BOLD, Vector2(UI.margin() + 6, 94), "%d of %d different, %d cards, worth about %s" % [Cards.kinds_owned(), Cards.ALL.size(), Cards.mine().size(), G.gbp(Cards.total())], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("a9dbe3"))
	var n := _cols() * _rows(); if l.is_empty(): draw_string(UI.F_BODY, Vector2(s.x * .5 - 160, s.y * .5), "Empty sleeves, all of them. For now.", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UI.PAPER)
	for i in n:
		var j := page * n + i; if j >= l.size(): break
		var r := _rect(i); r.position.y += 14.0 * (1.0 - clampf(t * 5.0 - i * .1, 0, 1)); draw_rect(r.grow(5), Color(1, 1, 1, .05)); _card(r, l[j], true); draw_string(UI.F_BOLD, r.position + Vector2(4, r.size.y + 14), G.gbp(Cards.worth(l[j])), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UI.ACID)
	_btn("back", Rect2(UI.margin(), s.y - 68, 170, 54), "CLOSE", UI.PAPER); if _pages() > 1: _btn("prev", Rect2(s.x * .5 - 160, s.y - 68, 70, 54), "<"); _btn("next", Rect2(s.x * .5 + 90, s.y - 68, 70, 54), ">"); draw_string(UI.F_TITLE, Vector2(s.x * .5 - 60, s.y - 32), "%d / %d" % [page + 1, _pages()], HORIZONTAL_ALIGNMENT_CENTER, 120, 24, UI.PAPER)
	if mode == "sell": _btn("bulk", Rect2(s.x - UI.margin() - 250, s.y - 68, 250, 54), "SELL CHEAP DOUBLES")
	if big >= 0 and big < l.size():
		draw_rect(Rect2(Vector2.ZERO, s), Color(0, .02, .05, .80)); btns = {}; var e := 1.0 - pow(1.0 - clampf((t - tb) * 4.0, 0, 1), 3); var h := s.y * .80 * (.8 + .2 * e); var r := Rect2(Vector2(s.x * .5 - h * .72 - 20, (s.y - h) * .5), Vector2(h * .72, h)); _card(r, l[big], true); var q: Array = l[big]; var c: Array = Cards.ALL[int(q[0])]; var x := s.x * .5 + 30; var y := s.y * .22
		for ln in [[c[0].to_upper() as String, 32, UI.PAPER], [("%s, %s%s" % [Cards.RARE[c[2]][0], Cards.KINDS[c[1]][0], ", FOIL" if int(q[1]) else ""]), 20, Color(Cards.RARE[c[2]][2])], ["GRADED %d" % int(q[3]) if int(q[3]) else "CONDITION: %s" % Cards.cond(float(q[2]))[1], 20, UI.PAPER], ["You have %d" % l.filter(func(z): return z[0] == q[0]).size(), 20, Color("a9dbe3")], ["Going rate %s" % G.gbp(Cards.worth(q)), 26, UI.ACID], [("Up on last week" if Cards.market(int(q[0])) > 1.02 else ("Down on last week" if Cards.market(int(q[0])) < .98 else "Steady")), 18, Color("a9dbe3")]]:
			var fs: int = ln[1]
			while fs > 14 and UI.F_TITLE.get_string_size(ln[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > s.x * .5 - 60: fs -= 2
			draw_string(UI.F_TITLE, Vector2(x, y), ln[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ln[2]); y += ln[1] + 18
		if mode == "sell": _btn("sell", Rect2(x, y + 10, 300, 60), "SELL IT  " + G.gbp(snappedf(Cards.worth(q) * .62, .05)))
		if mode == "grade" and int(q[3]) == 0: _btn("grade", Rect2(x, y + 10, 300, 60), "SEND IT OFF  £18")
		_btn("back", Rect2(x, y + 82, 170, 54), "BACK", UI.PAPER)
func _duel() -> void:
	var s := size; draw_string(UI.F_BOLD, Vector2(UI.margin() + 6, 96), msg, HORIZONTAL_ALIGNMENT_LEFT, s.x - 80, 18, Color("a9dbe3")); draw_string(UI.F_TITLE, Vector2(s.x - 200, 60), "YOU %d   THEM %d" % score, HORIZONTAL_ALIGNMENT_RIGHT, 180, 26, UI.ACID)
	for i in hand.size(): if hand[i] != null: _card(_hand(i), hand[i], true)
	var z := Vector2(150, 209) * clampf(s.y / 620.0, .75, 1.7); var y := s.y * .36 - z.y * .5 + 20
	for i in foe.size(): _backside(Rect2(Vector2(s.x - 90 - i * 26, 110), Vector2(56, 78)))
	var d: Array = get_meta("duel", []); if d.is_empty(): return
	var e := 1.0 - pow(1.0 - clampf((t - tb) * 3.4, 0, 1), 3); var a := Rect2(Vector2(s.x * .5 - z.x - 30, y + (1 - e) * 200), z); var b := Rect2(Vector2(s.x * .5 + 30, y - (1 - e) * 200), z); _card(a, d[0], true); _card(b, d[1], true)
	if t - tb > .5:
		for q in [[a, d[2], d[2] >= d[3]], [b, d[3], d[3] >= d[2]]]: var c: Vector2 = q[0].position + Vector2(z.x * .5, z.y + 22); draw_circle(c, 24, UI.ACID if q[2] else Color("33404e")); draw_string(UI.F_TITLE, c + Vector2(-24, 10), str(q[1]), HORIZONTAL_ALIGNMENT_CENTER, 48, 28, UI.INK if q[2] else UI.PAPER)
func _backside(r: Rect2) -> void: rear(self, r)
static func rear(o: CanvasItem, r: Rect2) -> void: ## the same on every card: a wave under a moon
	if r.size.x < 3: return
	_sb(o, r, Color("12283c"), r.size.y * .04); _sb(o, r.grow_individual(-r.size.x * .045, -r.size.y * .032, -r.size.x * .045, -r.size.y * .032), Color("2c6c8c"), r.size.y * .03); var c := r.get_center(); var z := r.size / Vector2(148, 206); var el := func(p: Vector2, rad: float) -> PackedVector2Array: return PackedVector2Array(range(28).map(func(i): return p + Vector2(cos(i * TAU / 28), sin(i * TAU / 28)) * rad * z))
	o.draw_colored_polygon(el.call(c + Vector2(0, -34) * z, 25.0), Color("e8f6f4")); o.draw_colored_polygon(el.call(c + Vector2(9, -39) * z, 21.0), Color("2c6c8c"))
	for k in 4:
		var p := PackedVector2Array(); for i in 25: p.append(c + Vector2(-56 + i * 4.67, 12 + k * 17 + sin(i * .78 + k * 1.3) * 6.0) * z)
		o.draw_polyline(p, Color("9fe3ee", 1.0 - k * .18), 4.5 * minf(z.x, z.y), true)
func _pan(r: Rect2, c: Color, rad: float) -> void: var b := StyleBoxFlat.new(); b.bg_color = c; b.set_corner_radius_all(int(rad)); draw_style_box(b, r)
## Everything on a card is drawn, so it is sharp at any size
static var faces := {}
func _card(r: Rect2, q: Array, sheen: bool) -> void:
	if r.size.x < 3: return
	var k := "%d:%d" % [int(q[0]), int(q[3])]; var big_one := r.size.y > 420.0; if big_one: k += "b"
	if not faces.has(k) or not is_instance_valid(faces[k]):
		var sv := SubViewport.new(); sv.size = Vector2i(576, 800) if big_one else Vector2i(320, 444); sv.disable_3d = true; sv.transparent_bg = true; sv.msaa_2d = Viewport.MSAA_4X; sv.render_target_update_mode = SubViewport.UPDATE_ONCE; var c := Face.new(); c.q = [q[0], 0, q[2], q[3]]; c.size = Vector2(sv.size); sv.add_child(c); add_child(sv); faces[k] = sv
	draw_texture_rect((faces[k] as SubViewport).get_texture(), r, false)
	if int(q[1]) and sheen: foil(self, r, q, t)
class Face extends Control:
	var q := []
	func _draw() -> void: Album.paint(self, Rect2(Vector2.ZERO, size).grow(-1), q, 0.0)
static func foil(o: CanvasItem, r: Rect2, q: Array, t: float) -> void: ## a band of colour sliding over the picture
	if int(q[3]) > 0: var k := r.size.y / 206.0; r = Rect2(r.position + Vector2(9, 32) * k, r.size - Vector2(18, 40) * k)
	var p := Rect2(r.position + r.size * Vector2(.045, .145), r.size * Vector2(.91, .565)); var sl := p.size.x * .30; var x0 := fposmod(t * .30 + int(q[0]) * .13, 1.7) - .5
	for i in 9:
		var x := p.position.x + p.size.x * (x0 + i * .055); var w := p.size.x * .055; var v := PackedVector2Array([Vector2(x + sl, p.position.y), Vector2(x + sl + w, p.position.y), Vector2(x + w, p.end.y), Vector2(x, p.end.y)]); for j in 4: v[j].x = clampf(v[j].x, p.position.x, p.end.x)
		if v[1].x - v[3].x > 1.0 and v[1].x > v[0].x + .5 or v[2].x > v[3].x + .5: o.draw_primitive(v, PackedColorArray(range(4).map(func(_j): return Color.from_hsv(fposmod(i * .11 + t * .1, 1.0), .45, 1.0, .34 * sin(PI * (i + .5) / 9.0)))), PackedVector2Array())
static func _sb(o: CanvasItem, x: Rect2, cc: Color, rad: float) -> void: var sb := StyleBoxFlat.new(); sb.bg_color = cc; sb.set_corner_radius_all(int(rad)); o.draw_style_box(sb, x)
static func paint(o: CanvasItem, r: Rect2, q: Array, t: float) -> void:
	if r.size.x < 4: return
	var c: Array = Cards.ALL[int(q[0])]; var kd: Array = Cards.KINDS[c[1]]; var rr: Array = Cards.RARE[c[2]]; var a := Color(kd[1]); var b := Color(kd[2]); var k := r.size.y / 206.0
	if int(q[3]) > 0: _sb(o, r, Color(.82, .90, .96, .30), 6 * k); _sb(o, Rect2(r.position + Vector2(6, 5) * k, Vector2(r.size.x - 12 * k, 22 * k)), Color("e9eef2"), 3 * k); o.draw_string(UI.F_TITLE, r.position + Vector2(12, 22) * k, "GRADE %d" % int(q[3]), HORIZONTAL_ALIGNMENT_LEFT, -1, int(15 * k), Color("20303c")); r = Rect2(r.position + Vector2(9, 32) * k, r.size - Vector2(18, 40) * k); k = r.size.y / 206.0
	var R := func(x: float, y: float, w: float, h: float) -> Rect2: return Rect2(r.position + Vector2(x * r.size.x, y * r.size.y), Vector2(w * r.size.x, h * r.size.y))
	_sb(o, r, Color(rr[2]), 9 * k); _sb(o, r.grow(-3.0 * k), Color("10151d"), 7 * k); _sb(o, R.call(.045, .032, .91, .10), a.darkened(.25), 4 * k)
	var fs := int(15 * k)
	while fs > 6 and UI.F_TITLE.get_string_size(c[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x * .84: fs -= 1
	o.draw_string(UI.F_TITLE, r.position + Vector2(r.size.x * .075, r.size.y * .105), c[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
	var p: Rect2 = R.call(.045, .145, .91, .565); o.draw_polygon(PackedVector2Array([p.position, p.position + Vector2(p.size.x, 0), p.end, p.position + Vector2(0, p.size.y)]), PackedColorArray([a.darkened(.45), a, b, a.lightened(.15)]))
	var g := RandomNumberGenerator.new(); g.seed = int(q[0]) * 77 + 5; var m := p.get_center(); var z := p.size.x * .5
	_scene(o, p, c, a, b, g)
	_pic(o, c[3], m + Vector2(0, z * .06), z * .74, a, b, Color("10151d"), g)
	o.draw_rect(p, Color("10151d"), false, 2.0 * k)
	if int(q[1]): foil(o, r if int(q[3]) == 0 else r, [q[0], 1, 9, 0], t)
	_sb(o, R.call(.045, .725, .91, .235), Color("e9e4d6"), 4 * k); o.draw_string(UI.F_BOLD, r.position + Vector2(r.size.x * .09, r.size.y * .79), kd[0], HORIZONTAL_ALIGNMENT_LEFT, -1, int(11 * k), a.darkened(.3)); o.draw_string(UI.F_BODY, r.position + Vector2(r.size.x * .09, r.size.y * .86), rr[0] + ("  FOIL" if int(q[1]) else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, int(9.5 * k), Color("4a5560")); o.draw_string(UI.F_BODY, r.position + Vector2(r.size.x * .09, r.size.y * .925), "%02d / %d" % [int(q[0]) + 1, Cards.ALL.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, int(9 * k), Color("8a929a"))
	var pc := r.position + r.size * Vector2(.80, .842); o.draw_circle(pc, r.size.x * .115, a.darkened(.35)); o.draw_circle(pc, r.size.x * .095, a); o.draw_string(UI.F_TITLE, pc + Vector2(-r.size.x * .1, 7 * k), str(c[4]), HORIZONTAL_ALIGNMENT_CENTER, r.size.x * .2, int(20 * k), Color.WHITE)
## Something behind the creature: sea and moon, sparks, leaves, wind or mist
static func _scene(o: CanvasItem, p: Rect2, c: Array, a: Color, b: Color, g: RandomNumberGenerator) -> void:
	var w := p.size.x; var h := p.size.y; var q := p.position; var disc := q + Vector2(g.randf_range(.25, .75) * w, h * g.randf_range(.26, .38)); var rich: bool = c[2] in ["r", "h", "s"]
	for i in 3: o.draw_circle(disc, w * (.30 - i * .06), Color(b.lightened(.3), .16 + i * .08), true, -1.0, true)
	if rich:
		for i in 14: var an := i * TAU / 14 + g.randf() * .1; var m := q + p.size * .5; var v := PackedVector2Array([m, m + Vector2(cos(an), sin(an)) * w, m + Vector2(cos(an + .15), sin(an + .15)) * w]); for x in Geometry2D.intersect_polygons(v, PackedVector2Array([q, q + Vector2(w, 0), p.end, q + Vector2(0, h)])): o.draw_colored_polygon(x, Color(b.lightened(.4), .16))
	var band := func(y: float, amp: float, n: float, ph: float, col: Color, spiky: bool) -> void: _band(o, p, y, amp, n, ph, col, spiky)
	match c[1]:
		"tide":
			for i in 4: band.call(.60 + i * .11, .022, 2.0 + i * .6, i * 1.7 + g.randf() * 6, a.lerp(b, .35 - i * .10).darkened(i * .10), false)
			for i in 9: o.draw_circle(q + Vector2(g.randf_range(.05, .95) * w, g.randf_range(.45, .95) * h), w * g.randf_range(.008, .024), Color(1, 1, 1, .5), true, -1.0, true)
		"ember":
			for i in 3: band.call(.66 + i * .11, .06, 3.0 + i, g.randf() * 3, Color("8a2f1c").lerp(Color("3a1512"), i * .4), true)
			for i in 22: o.draw_circle(q + Vector2(g.randf_range(.04, .96) * w, g.randf_range(.05, .9) * h), w * g.randf_range(.005, .016), Color("ffe08a", g.randf_range(.5, 1)), true, -1.0, true)
		"moss":
			for i in 3: band.call(.62 + i * .13, .035, 1.4 + i, g.randf() * 6, a.darkened(.10 + i * .20), false)
			for i in 12: var m := q + Vector2(g.randf_range(.06, .94) * w, g.randf_range(.06, .92) * h); var an := g.randf() * TAU; var d := Vector2(cos(an), sin(an)) * w * .035; var nn := d.orthogonal() * .45; o.draw_colored_polygon(PackedVector2Array([m - d, m + nn, m + d, m - nn]), Color(b, .75))
		"gale":
			for i in 7:
				var y := g.randf_range(.10, .92); var v := PackedVector2Array(); var x0 := g.randf_range(-.1, .5)
				for j in 13: v.append((q + Vector2((x0 + j * .045) * w, (y + sin(j * .5) * .018) * h)).clamp(q, p.end))
				o.draw_polyline(v, Color(1, 1, 1, .45), w * .012, true)
			band.call(.86, .02, 1.5, g.randf() * 6, a.darkened(.25), false)
		"hollow":
			for i in 16: o.draw_circle(q + Vector2(g.randf_range(.04, .96) * w, g.randf_range(.04, .6) * h), w * g.randf_range(.004, .011), Color(1, 1, 1, .8), true, -1.0, true)
			for i in 4: band.call(.62 + i * .10, .030, 1.0 + i * .7, g.randf() * 6, Color(b.lerp(a, .4 + i * .15), .55), false)
static func _band(o: CanvasItem, p: Rect2, y: float, amp: float, n: float, ph: float, col: Color, spiky: bool) -> void:
	var v := PackedVector2Array()
	for i in 41:
		var x := i / 40.0; var z := (absf(fposmod(x * n * 2.0 + ph, 1.0) - .5) * amp * 3.0) if spiky else sin(x * TAU * n + ph) * amp
		v.append(p.position + Vector2(x * p.size.x, clampf(y + z, .02, .99) * p.size.y))
	v.append(p.end); v.append(p.position + Vector2(0, p.size.y)); o.draw_colored_polygon(v, col)
static func _pic(o: CanvasItem, n: String, c: Vector2, z: float, a: Color, b: Color, ink: Color, _g: RandomNumberGenerator) -> void: var p := Pen.new(); p.o = o; p.c = c; p.z = z; p.ink = ink; p.draw(n, a, b)
class Pen extends RefCounted: ## the little ink-outlined pictures
	var o: CanvasItem; var c: Vector2; var z := 1.0; var ink: Color
	func _soft(v: PackedVector2Array) -> PackedVector2Array: ## rounds the corners, keeps the points of sharp ones
		for n in 2:
			var o2 := PackedVector2Array()
			for i in v.size(): var a := v[i]; var b := v[(i + 1) % v.size()]; o2.append(a.lerp(b, .18)); o2.append(a.lerp(b, .82))
			v = o2
		return v
	func P(l: Array, cc: Color) -> void:
		var v := PackedVector2Array(); for q in l: v.append(c + Vector2(q[0], q[1]) * z)
		v = _soft(v); _fill(v, cc)
	func _fill(v: PackedVector2Array, cc: Color) -> void:
		if Geometry2D.triangulate_polygon(v).is_empty(): return
		o.draw_colored_polygon(v, cc)
		for q in Geometry2D.clip_polygons(v, Transform2D(0, Vector2(-.09, -.10) * z) * v): if q.size() > 2 and not Geometry2D.triangulate_polygon(q).is_empty(): o.draw_colored_polygon(q, Color(cc.darkened(.35).lerp(Color("3a4a9a"), .25), .75))
		for q in Geometry2D.clip_polygons(v, Transform2D(0, Vector2(.035, .04) * z) * v): if q.size() > 2 and not Geometry2D.triangulate_polygon(q).is_empty(): o.draw_colored_polygon(q, Color(1, 1, 1, .45))
		v.append(v[0]); o.draw_polyline(v, ink, .055 * z, true)
	func O(x: float, y: float, r: float, cc: Color) -> void: var v := PackedVector2Array(range(36).map(func(i): return c + (Vector2(x, y) + Vector2(cos(i * TAU / 36), sin(i * TAU / 36)) * r) * z)); _fill(v, cc)
	func E(x: float, y: float, r: float) -> void: o.draw_circle(c + Vector2(x, y) * z, r * z, Color.WHITE, true, -1.0, true); o.draw_circle(c + Vector2(x + r * .2, y) * z, r * .55 * z, ink, true, -1.0, true)
	func L(l: Array, w: float, cc: Color) -> void:
		var v := PackedVector2Array()
		for i in l.size() - 1: # a curve through the points
			var p0 := _at(l, i - 1); var p1 := _at(l, i); var p2 := _at(l, i + 1); var p3 := _at(l, i + 2)
			for j in 8: v.append(c + p1.cubic_interpolate(p2, p0, p3, j / 8.0) * z)
		v.append(c + _at(l, l.size() - 1) * z)
		for e in [v[0], v[-1]]: o.draw_circle(e, (w * .5 + .03) * z, ink, true, -1.0, true)
		for e in [v[0], v[-1]]: o.draw_circle(e, w * .5 * z, cc, true, -1.0, true)
		o.draw_polyline(v, ink, (w + .06) * z, true); o.draw_polyline(v, cc, w * z, true)
	func _at(l: Array, i: int) -> Vector2: var q: Array = l[clampi(i, 0, l.size() - 1)]; return Vector2(q[0], q[1])
	func draw(n: String, a: Color, b: Color) -> void:
		var lt := b.lightened(.35)
		match n:
			"crab":
				for s in [-1, 1]:
					L([[s * .4, .1], [s * .8, -.1], [s * .7, -.45]], .12, a.lightened(.1)); O(s * .7, -.52, .18, lt)
					for i in 3: L([[s * .35, .25], [s * (.65 + i * .1), .35 + i * .12]], .06, a.lightened(.1))
				O(0, .12, .42, lt); E(-.16, 0, .10); E(.16, 0, .10)
			"gull":
				P([[-.05, .05], [-.95, -.55], [-.55, -.02], [-.1, .28]], lt); P([[.05, .05], [.95, -.55], [.55, -.02], [.1, .28]], lt); O(0, .12, .26, Color.WHITE.lerp(lt, .4)); P([[-.08, .16], [.08, .16], [0, .42]], Color("f0b03a")); E(-.11, .05, .06); E(.11, .05, .06)
			"imp", "newt":
				O(0, .25, .36, a.lightened(.2)); O(0, -.25, .34, lt); P([[-.30, -.45], [-.55, -.90], [-.08, -.56]], a); P([[.30, -.45], [.55, -.90], [.08, -.56]], a); E(-.13, -.26, .10); E(.13, -.26, .10)
				if n == "newt": L([[.2, .5], [.6, .62], [.85, .35]], .12, lt)
			"flame":
				P([[0, -.95], [.42, -.25], [.55, .30], [.25, .78], [-.25, .78], [-.55, .30], [-.35, -.10], [-.15, -.35]], Color("f0883a")); P([[0, -.35], [.25, .15], [.22, .6], [-.22, .6], [-.25, .15]], Color("ffe08a")); E(-.11, .3, .07); E(.11, .3, .07)
			"buoy", "bell", "lamp", "horn":
				P([[-.12, -.55], [.12, -.55], [.38, .35], [-.38, .35]], lt); P([[-.55, .35], [.55, .35], [.42, .65], [-.42, .65]], a.lightened(.1)); O(0, -.66, .16, Color("ffe08a"))
				if n == "lamp": for i in 8: var q := i * TAU / 8; L([[cos(q) * .26, -.66 + sin(q) * .26], [cos(q) * .42, -.66 + sin(q) * .42]], .04, Color("ffe08a"))
			"weed":
				for i in 5: var x := -.6 + i * .3; L([[x, .85], [x + .14, .4], [x - .1, 0], [x + .1, -.5 - .1 * (i % 2)]], .12, [a.lightened(.2), lt][i % 2])
				E(-.15, .1, .11); E(.15, .1, .11)
			"cat":
				P([[-.42, -.25], [-.45, -.85], [-.10, -.52]], a.lightened(.1)); P([[.42, -.25], [.45, -.85], [.10, -.52]], a.lightened(.1)); O(0, .35, .42, a.lightened(.1)); O(0, -.22, .40, lt); E(-.15, -.26, .10); E(.15, -.26, .10); P([[-.05, -.10], [.05, -.10], [0, -.03]], Color("d86a7a")); L([[.35, .6], [.75, .45], [.70, .05]], .10, a.lightened(.1))
			"boat":
				P([[-.75, .30], [.75, .30], [.50, .70], [-.50, .70]], a.lightened(.05)); P([[-.04, .22], [-.04, -.80], [-.60, .22]], lt); P([[.06, .22], [.06, -.60], [.50, .22]], Color.WHITE.lerp(lt, .5))
			"fish", "eel":
				if n == "fish": P([[.35, 0], [.90, -.42], [.90, .42]], a.lightened(.15)); P([[-.80, 0], [-.35, -.40], [.25, -.34], [.50, 0], [.25, .34], [-.35, .40]], lt); E(-.42, -.08, .10)
				else: L([[-.7, -.5], [-.2, -.65], [.25, -.3], [-.1, .05], [-.4, .35], [.1, .65], [.7, .45]], .26, lt); E(-.66, -.52, .09)
			"cloud":
				for q in [[-.4, .1, .32], [.4, .1, .32], [0, -.12, .44], [0, .2, .34]]: O(q[0], q[1], q[2], lt)
				E(-.14, -.02, .09); E(.14, -.02, .09)
				for i in 3: L([[-.35 + i * .35, .55], [-.45 + i * .35, .88]], .05, Color("9fe3ee"))
			"boot":
				P([[-.35, -.75], [.15, -.75], [.18, .15], [.75, .30], [.75, .65], [-.35, .65]], a.lightened(.2)); L([[-.30, .45], [.70, .48]], .05, lt)
			"shield":
				P([[-.62, -.62], [0, -.85], [.62, -.62], [.55, .20], [0, .85], [-.55, .20]], lt); P([[-.30, -.35], [0, -.48], [.30, -.35], [.26, .10], [0, .45], [-.26, .10]], a.lightened(.1))
			"moth":
				P([[0, -.1], [-.85, -.70], [-.75, .10], [-.15, .15]], lt); P([[0, -.1], [.85, -.70], [.75, .10], [.15, .15]], lt); P([[0, .1], [-.55, .20], [-.40, .75], [0, .35]], a.lightened(.2)); P([[0, .1], [.55, .20], [.40, .75], [0, .35]], a.lightened(.2)); L([[0, -.35], [0, .45]], .14, b.darkened(.3)); O(-.45, -.35, .10, a); O(.45, -.35, .10, a)
			"anchor":
				L([[0, -.55], [0, .70]], .13, lt); L([[-.35, -.30], [.35, -.30]], .10, lt); L([[-.62, .20], [-.40, .62], [0, .75], [.40, .62], [.62, .20]], .13, lt); O(0, -.70, .15, a)
			"kite":
				P([[0, -.90], [.55, -.20], [0, .50], [-.55, -.20]], lt); L([[0, -.90], [0, .50]], .04, a); L([[-.55, -.20], [.55, -.20]], .04, a); L([[0, .50], [.20, .70], [-.10, .88]], .05, b)
			"moon":
				O(0, 0, .62, lt); o.draw_circle(c + Vector2(.22, -.12) * z, .50 * z, a.darkened(.1)); E(-.34, .02, .09)
			"horse":
				P([[-.15, -.85], [.25, -.70], [.62, -.25], [.50, -.05], [.12, -.22], [.35, .75], [-.55, .75], [-.42, -.20]], lt); L([[-.18, -.80], [-.45, -.30], [-.55, .30]], .12, a); E(.16, -.46, .07); L([[-.05, -.85], [-.25, -1.0], [-.15, -.75]], .05, b)
			"shell":
				for i in 5: var q := -1.0 + i * .5; P([[0, .60], [sin(q - .25) * .95, .55 - cos(q - .25) * 1.15], [sin(q + .25) * .95, .55 - cos(q + .25) * 1.15]], [lt, a.lightened(.25)][i % 2])
				O(0, .20, .15, Color.WHITE)
			"tower":
				P([[-.22, -.45], [.22, -.45], [.40, .80], [-.40, .80]], Color("f1ece2")); P([[-.28, -.02], [.28, -.02], [.33, .28], [-.33, .28]], Color("d0503e")); O(0, -.62, .20, Color("ffe08a")); E(-.10, .45, .07); E(.10, .45, .07); P([[.20, -.66], [.95, -.95], [.95, -.45]], Color("ffe08a", .9))
			"manta":
				P([[0, -.45], [.95, -.10], [.35, .20], [0, .55], [-.35, .20], [-.95, -.10]], lt); L([[0, .50], [.08, .95]], .05, a); E(-.16, -.16, .07); E(.16, -.16, .07)
			"whale":
				P([[-.95, .05], [-.60, -.42], [.15, -.45], [.62, -.10], [.95, -.55], [.90, .10], [.50, .38], [-.55, .48]], lt); P([[-.90, .15], [-.55, .42], [.30, .36], [-.30, .22]], Color.WHITE.lerp(lt, .3)); E(-.60, -.06, .08); L([[-.25, -.45], [-.25, -.80], [-.45, -.92]], .05, Color.WHITE); L([[-.25, -.80], [-.05, -.92]], .05, Color.WHITE)
			"tree":
				P([[-.16, .85], [.16, .85], [.12, .05], [-.12, .05]], Color("7a5a3a"))
				for q in [[-.40, -.15, .32], [.40, -.15, .32], [0, -.45, .42], [0, -.05, .30]]: O(q[0], q[1], q[2], lt)
				E(-.14, -.32, .09); E(.14, -.32, .09)
			"kraken":
				for i in 6: var x := -.75 + i * .3; L([[x * .35, .10], [x, .45], [x * 1.15 + .08 * sin(i * 2.0), .85]], .13, [lt, a.lightened(.25)][i % 2])
				P([[0, -.95], [.48, -.45], [.42, .15], [-.42, .15], [-.48, -.45]], lt); E(-.18, -.12, .13); E(.18, -.12, .13)
