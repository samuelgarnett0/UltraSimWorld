class_name Lotto
extends Control
## Scratch cards you rub with your finger, and the lotto: five numbers out of 36, drawn Wednesdays and Saturdays at eight.
## The odds are worked out first and printed on the back. The card is then made to fit, as real ones are.
signal left
const DRAWS := ["Wed", "Sat"]; const LINE := 2.0; const TOP := 250000.0
const PAYS := {5: 0.0, 4: 500.0, 3: 25.0, 2: 2.0}
## name, price, three colours, the picture, how it's played, [prize, how many in 100,000]
const CARDS := {
	pier = ["PIER PRESSURE", 1.0, ["2f7fa8", "f6e3b4", "d9535b"], "pier", "Find three the same and win that much", [[1, 11000], [2, 7200], [5, 2400], [10, 900], [25, 190], [100, 32], [1000, 4], [10000, .4]]],
	gull = ["GULL'S GOLD", 2.0, ["d8a02e", "fff2cf", "2c4a66"], "gull", "Find three the same and win that much", [[2, 10500], [4, 7000], [10, 2900], [20, 1100], [50, 230], [250, 34], [5000, 2.4], [50000, .3]]],
	tide = ["CASH TIDE", 5.0, ["2a9d8f", "e2f7ee", "e76f51"], "tide", "Match either lucky number and win what's under it", [[5, 11500], [10, 7600], [25, 3000], [50, 1000], [100, 290], [500, 52], [10000, 3], [100000, .35]]],
	seven = ["SEVEN BELLS", 10.0, ["6a3fa0", "f3e6ff", "ffc83a"], "bell", "Match either lucky number and win what's under it", [[10, 9800], [20, 8200], [50, 3100], [100, 1150], [250, 260], [1000, 62], [20000, 3.2], [250000, .15]]]}
const CW := 520; const CH := 250; const RUB := 26
static func back(k: String) -> float: ## how much of the money comes back, over thousands of them
	var s := 0.0; for p in CARDS[k][5]: s += float(p[0]) * float(p[1]) / 100000.0
	return s / float(CARDS[k][1])
static func draw_prize(k: String, r: RandomNumberGenerator) -> float:
	var x := r.randf() * 100000.0
	for p in CARDS[k][5]: x -= float(p[1]); if x < 0.0: return float(p[0])
	return 0.0
## What is printed under the foil. Three-the-same: nine amounts. Lucky numbers: two of theirs, then eight of yours with a prize each
static func print_(k: String, prize: float, r: RandomNumberGenerator) -> Dictionary:
	var am: Array = CARDS[k][5].map(func(p): return float(p[0]))
	var mix := func(a: Array) -> Array:
		for i in range(a.size() - 1, 0, -1): var j := r.randi_range(0, i); var x = a[i]; a[i] = a[j]; a[j] = x
		return a
	if k in ["pier", "gull"]:
		var others: Array = mix.call(am.filter(func(a): return a != prize)); var c := []
		if prize > 0.0: c = [prize, prize, prize, others[0], others[0], others[1], others[1], others[2], others[3]]
		else: c = [others[0], others[0], others[1], others[1], others[2], others[2], others[3], others[3], others[4]] # two of this and two of that, and so close
		return {cells = mix.call(c), lucky = []}
	var nums: Array = mix.call(range(1, 31)); var lucky := [nums[0], nums[1]]; var cells := []
	for i in 8: cells.append([nums[2 + i], am[r.randi() % am.size()]])
	if prize > 0.0: cells[r.randi() % 8] = [lucky[r.randi() % 2], prize]
	return {cells = cells, lucky = lucky}
static func won(k: String, d: Dictionary) -> float: ## what a finished card is worth, read off it the way anybody would
	if (d.lucky as Array).is_empty(): for a in d.cells: if (d.cells as Array).count(a) >= 3: return float(a)
	if not (d.lucky as Array).is_empty(): for c in d.cells: if c[0] in d.lucky: return float(c[1])
	return 0.0

# ---------------------------------------------------------------- the lotto
static func wd(day: int) -> String: return str(G.DAYS[G.weekday(day)]).left(3).capitalize()
static func next() -> int: ## the day of the draw a ticket bought now goes into
	var d := int(G.s.day) + (1 if G.h() >= 19.5 else 0)
	while not wd(d) in DRAWS: d += 1
	return d
static func balls(day: int) -> Array:
	var r := RandomNumberGenerator.new(); r.seed = hash(["lotto", day, int(G.s.flags.get("lotto_seed", 0))]); var a := range(1, 37)
	for i in 5: var j := r.randi_range(i, 35); var x: int = a[i]; a[i] = a[j]; a[j] = x
	return a.slice(0, 5)
static func pot(day: int) -> float: return TOP + 40000.0 * (hash(["pot", day]) % 7) ## how long since somebody won it
static func hits(line: Array, b: Array) -> int: return line.filter(func(n): return int(n) in b.map(func(x): return int(x))).size()
static func prize(line: Array, day: int) -> float: var n := hits(line, balls(day)); return pot(day) if n == 5 else float(PAYS.get(n, 0.0))
static func drawn(day: int) -> bool: return int(G.s.day) > day or int(G.s.day) == day and G.h() >= 20.0
static func tickets() -> Array:
	if not G.s.flags.has("lotto"): G.s.flags.lotto = []
	return G.s.flags.lotto
static func hourly(h: int) -> void:
	if h == 20 and wd(int(G.s.day)) in DRAWS and tickets().any(func(t): return int(t[0]) == int(G.s.day)): UI.news("The lotto's been drawn. Any shop that sells tickets will check yours.", UI.ACID)
static func add(line: Array) -> void:
	if not G.s.flags.has("lotto_seed"): G.s.flags.lotto_seed = randi() % 1000000
	line.sort(); tickets().append([next(), line])
static func dip() -> Array: var a := range(1, 37); a.shuffle(); return a.slice(0, 5)

## The stand at the counter
static func stand() -> void:
	while true:
		var due: Array = tickets().filter(func(t): return drawn(int(t[0]))); var d := next(); var l := [{t = "Scratch cards", sub = "From £1 to £10"}, {t = "Lotto, lucky dip", sub = "Five random numbers for %s" % wd_long(d), right = G.gbp(LINE)}, {t = "Lotto, pick your own", sub = "Five numbers from 1 to 36", right = G.gbp(LINE)}]
		if not tickets().is_empty(): l.push_front({t = "Check your tickets", sub = "%d ready to check" % due.size() if not due.is_empty() else "%d waiting for the draw" % tickets().size(), off = due.is_empty()})
		var i := await UI.menu("Lotto and scratch cards", l, {info = "%s's jackpot: %s.\n\nDrawn at eight o'clock, Wednesdays and Saturdays. Two numbers wins %s, three %s, four %s." % [wd_long(d), G.gbp(pot(d)), G.gbp(PAYS[2]), G.gbp(PAYS[3]), G.gbp(PAYS[4])], hue = UI.BLUE})
		if i < 0: return
		match str(l[i].t):
			"Scratch cards": await rack()
			"Lotto, lucky dip": if G.pay(LINE): var n := dip(); add(n); UI.toast("Your numbers: %s. Good luck." % ", ".join(n.map(func(x): return str(x))), UI.ACID)
			"Lotto, pick your own": await _show("pick", {})
			"Check your tickets": await _show("draw", {t = due})
static func wd_long(d: int) -> String: return {"Wed": "Wednesday", "Sat": "Saturday"}.get(wd(d), wd(d))
static func rack() -> void:
	while true:
		var ks := CARDS.keys(); var i := await UI.menu("Scratch cards", ks.map(func(k): return {t = str(CARDS[k][0]).capitalize().replace("'S", "'s"), sub = "Top prize " + G.gbp(float(CARDS[k][5][-1][0])), right = G.gbp(CARDS[k][1])}), {info = "Nearly four in five win nothing. Over thousands of cards, about 70p of every pound comes back.\n\nIt says so on the back, in very small writing.", hue = UI.CORAL})
		if i < 0: return
		if G.pay(float(CARDS[ks[i]][1])): await card(ks[i])
static func card(k: String) -> float:
	var r := RandomNumberGenerator.new(); r.randomize(); var d := print_(k, draw_prize(k, r), r); d.k = k; var w := won(k, d); G.s.stats.scratched = int(G.s.stats.get("scratched", 0)) + 1; await _show("card", d)
	if w > 0.0: G.earn(w, false, w >= 1000.0); G.add_xp("gambling", 4)
	return w
static func _show(m: String, d: Dictionary) -> void:
	if not UI.auto.is_empty(): # the tests do not scratch
		UI.auto.pop_front(); await UI.get_tree().process_frame
		if m == "pick": if G.pay(LINE): add(dip())
		if m == "draw": for t in d.t: _bank(t)
		return
	var c := Lotto.new(); c.mode = m; c.o = d; UI._open(c); c._setup(); await c.left; UI._close(c)
static func _bank(t: Array) -> float:
	var p := prize(t[1], int(t[0])); tickets().erase(t)
	if p > 0.0: G.earn(p, false, p >= 1000.0)
	return p

# ---------------------------------------------------------------- on screen
var mode := "card"; var o := {}; var foil: Image; var tex: ImageTexture; var held := false; var at := Vector2.ZERO; var was := Vector2.ZERO; var open := []; var t := 0.0; var bits := []; var ended := -1.0; var go: UI.Btn; var picks := []; var q := 0; var b_t := 0.0; var out_ := 0; var nb := []; var total := 0.0; var rasp := 0.0
func _setup() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP; var s := UI.size(); UI._back(self, _leave)
	go = UI.Btn.new("SCRATCH IT ALL"); go.size = Vector2(300, 78); go.position = Vector2(s.x - UI.margin() - 310, s.y - 104); go.big = 29; go.pressed.connect(_go); add_child(go)
	if mode == "card":
		var col := Color("b9c3cb"); foil = Image.create(CW, CH, false, Image.FORMAT_RGBA8); foil.fill(col)
		for y in CH: for x in range(0, CW): if (x + y * 2) % 46 < 15: foil.set_pixel(x, y, col.darkened(.09))
		tex = ImageTexture.create_from_image(foil); open.resize((o.cells as Array).size() + (1 if not (o.lucky as Array).is_empty() else 0)); open.fill(false)
	elif mode == "pick": go.t = "FILL THE REST"; go.queue_redraw()
	else: go.visible = false; _ticket()
func _leave() -> void:
	if mode == "draw":
		if ended >= 0.0: q += 1
		while q < (o.t as Array).size(): _cash(); q += 1
	left.emit()
func _go() -> void:
	Au.play("coin")
	if ended >= 0.0: left.emit(); return
	if mode == "card": foil.fill(Color(0, 0, 0, 0)); tex.update(foil); Au.play("scratch", .9); for i in open.size(): open[i] = true
	elif mode == "pick":
		if picks.size() < 5: var l := range(1, 37).filter(func(n): return not n in picks); l.shuffle(); picks.append_array(l.slice(0, 5 - picks.size())); go.t = "BUY, " + G.gbp(LINE); go.queue_redraw(); return
		if G.pay(LINE): add(picks.duplicate()); UI.toast("In for %s. Don't lose the ticket." % wd_long(next()), UI.ACID); left.emit()
	else:
		q += 1; if q >= (o.t as Array).size(): left.emit()
		else: _ticket()
## Where things are: the whole card, and the foil on it
func _card() -> Rect2: var s := UI.size(); var h := minf(s.y - 60.0, 620.0); var w := minf(h * 1.18, s.x - 380.0); return Rect2(Vector2(UI.margin() + 40.0 + maxf(0.0, (s.x - 380.0 - w) * .35), (s.y - h) * .5), Vector2(w, h))
func _panel() -> Rect2: var c := _card(); return Rect2(c.position + Vector2(c.size.x * .06, c.size.y * .36), Vector2(c.size.x * .88, c.size.y * .50))
func _cell(i: int) -> Rect2: ## in foil pixels
	if (o.lucky as Array).is_empty(): return Rect2((i % 3) * CW / 3.0, (i / 3) * CH / 3.0, CW / 3.0, CH / 3.0)
	if i == 8: return Rect2(0, 0, CW, CH * .30)
	return Rect2((i % 4) * CW / 4.0, CH * .30 + (i / 4) * CH * .35, CW / 4.0, CH * .35)
func _rub(a: Vector2, b: Vector2) -> void:
	var p := _panel(); var sc := Vector2(CW, CH) / p.size; var n := maxi(1, int((b - a).length() * sc.x / (RUB * .5))); var any := false
	for i in n + 1:
		var c := (a.lerp(b, float(i) / n) - p.position) * sc
		for y in range(maxi(0, int(c.y) - RUB), mini(CH, int(c.y) + RUB)):
			var w := sqrt(maxf(0.0, RUB * RUB - (y - c.y) * (y - c.y))) + sin(y * 1.7) * 2.5; var x0 := maxi(0, int(c.x - w)); var x1 := mini(CW, int(c.x + w))
			if x1 > x0: foil.fill_rect(Rect2i(x0, y, x1 - x0, 1), Color(0, 0, 0, 0)); any = true
	if not any: return
	tex.update(foil); for i in 3: bits.append([b, Vector2(randf_range(-90, 90), randf_range(-120, 20)), 0.0, randf_range(2, 5)])
	for i in open.size():
		if open[i]: continue
		var r := _cell(i); var got := 0
		for y in 6: for x in 6: if foil.get_pixelv(Vector2i(r.position + r.size * Vector2(.25 + x * .1, .22 + y * .11))).a < .5: got += 1
		if got >= 25: open[i] = true; Au.play("ok", .9 + open.count(true) * .05, -6)
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		held = e.pressed; at = e.position; was = at
		if held and mode == "card" and ended < 0.0: _rub(at, at)
		if held and mode == "pick":
			for n in range(1, 37):
				if _num(n).has_point(at):
					if n in picks: picks.erase(n); Au.play("scratch", .8, -3)
					elif picks.size() < 5: picks.append(n); Au.play("scratch", 1.0 + picks.size() * .06)
					go.t = "BUY, " + G.gbp(LINE) if picks.size() == 5 else "FILL THE REST"; go.queue_redraw()
	elif e is InputEventMouseMotion:
		at = e.position
		if held and mode == "card" and ended < 0.0 and at.distance_to(was) > 3.0: _rub(was, at); rasp -= at.distance_to(was); was = at; if rasp < 0.0: rasp = 70.0; Au.play("scratch", randf_range(.9, 1.2), -4)
func _num(n: int) -> Rect2: var s := UI.size(); var w := minf(92.0, (s.y - 210.0) / 4.0); return Rect2(Vector2(s.x * .5 - w * 4.5 + ((n - 1) % 9) * w, 130 + ((n - 1) / 9) * w), Vector2(w - 8, w - 8))
func _ticket() -> void: nb = balls(int(o.t[q][0])); out_ = 0; b_t = 1.0; ended = -1.0; go.visible = false
func _cash() -> float: return _bank(o.t[q])
func _process(d: float) -> void:
	t += d; for b in bits: b[0] += b[1] * d; b[1].y += 620.0 * d; b[2] += d
	bits = bits.filter(func(b): return b[2] < .9)
	if mode == "card" and ended < 0.0 and open.all(func(x): return x):
		ended = 0.0; total = won(o.k, o); go.t = "PUT IT AWAY" if total <= 0.0 else "TAKE IT"; go.queue_redraw()
		if total > 0.0: Au.play("level" if total >= 20.0 * float(CARDS[o.k][1]) else "good")
		else: Au.play("no", .9, -6)
	elif mode == "draw" and ended < 0.0:
		b_t -= d
		if b_t <= 0.0:
			if out_ < 5: out_ += 1; b_t = 1.05; Au.play("die" if not int(nb[out_ - 1]) in o.t[q][1].map(func(x): return int(x)) else "ding", 1.0 + out_ * .05)
			else: ended = 0.0; total = _cash(); go.visible = true; go.t = "NEXT TICKET" if q + 1 < (o.t as Array).size() else "DONE"; go.queue_redraw(); Au.play("no" if total <= 0.0 else ("level" if total > 100.0 else "good"))
	if ended >= 0.0: ended += d
	queue_redraw()
func _mid(tx: String, c: Vector2, sz: int, col: Color, f := UI.F_TITLE, w := 0.0) -> void:
	var l := f.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x; if w > 0.0 and l > w: sz = int(sz * w / l); l = f.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	draw_string(f, c + Vector2(-l * .5, sz * .36), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)
static func short(a: float) -> String: return "£%dK" % int(a / 1000.0) if a >= 10000.0 else ("£1,000" if a == 1000.0 else "£%d" % int(a))
func _draw() -> void:
	var s := UI.size(); draw_rect(Rect2(Vector2.ZERO, s), Color(UI.NAVY, .93))
	match mode:
		"card": _draw_card(s)
		"pick": _draw_pick(s)
		"draw": _draw_draw(s)
func _round(r: Rect2, col: Color, rad: int, edge := Color(0, 0, 0, 0), ew := 0) -> void: var b := StyleBoxFlat.new(); b.bg_color = col; b.set_corner_radius_all(rad); b.border_color = edge; b.set_border_width_all(ew); b.anti_aliasing = true; draw_style_box(b, r)
func _draw_card(s: Vector2) -> void:
	var k_: String = o.k
	var C: Array = CARDS[o.k]; var c := _card(); var col := Color(C[2][0]); var pale := Color(C[2][1]); var hot := Color(C[2][2]); var p := _panel(); var f := p.size.x / CW
	_round(Rect2(c.position + Vector2(10, 12), c.size), Color(0, 0, 0, .35), 16); _round(c, col, 16, pale, 5)
	for i in 18: # rays behind the name
		var a := TAU * i / 18.0 + t * .05; var m := c.position + Vector2(c.size.x * .5, c.size.y * .17); var poly := PackedVector2Array([m, m + Vector2.from_angle(a) * c.size.x, m + Vector2.from_angle(a + TAU / 36.0) * c.size.x]); var cut := Geometry2D.intersect_polygons(poly, PackedVector2Array([c.position + Vector2(8, 8), c.position + Vector2(c.size.x - 8, 8), c.position + Vector2(c.size.x - 8, c.size.y * .33), c.position + Vector2(8, c.size.y * .33)])); for g in cut: if g.size() > 2: draw_colored_polygon(g, col.lightened(.14))
	_art(C[3], c.position + Vector2(c.size.x * .13, c.size.y * .16), c.size.y * .11, pale, hot); _art(C[3], c.position + Vector2(c.size.x * .87, c.size.y * .16), c.size.y * .11, pale, hot)
	var nm := c.position + Vector2(c.size.x * .5, c.size.y * .13); var big := int(c.size.y * .135); _mid(C[0], nm + Vector2(4, 5), big, Color(0, 0, 0, .45), UI.F_TITLE, c.size.x * .58); _mid(C[0], nm, big, pale, UI.F_TITLE, c.size.x * .58)
	_mid("WIN UP TO " + G.gbp(float(C[5][-1][0])), c.position + Vector2(c.size.x * .5, c.size.y * .245), int(c.size.y * .055), Color("ffe08a") if col.get_luminance() < .6 and k_ != "gull" else Color("2c3a4a"), UI.F_TITLE)
	_mid(C[4], c.position + Vector2(c.size.x * .5, c.size.y * .318), int(c.size.y * .034), pale, UI.F_BOLD, c.size.x * .86)
	_round(p.grow(7), hot, 8); draw_rect(p, pale)
	for i in open.size():
		var r := _cell(i); r = Rect2(p.position + r.position * f * Vector2(1, p.size.y / (CH * f)), r.size * Vector2(f, p.size.y / CH)); var mid := r.get_center(); var pulse := 1.0 + .08 * sin(t * 9.0)
		if (o.lucky as Array).is_empty():
			var a: float = o.cells[i]; var win: bool = ended >= 0.0 and a == total; if win: draw_rect(r.grow(-4), hot)
			_mid(short(a), mid, int(r.size.y * .50 * (pulse if win else 1.0)), pale if win else UI.INK)
		elif i == 8:
			draw_rect(r, pale.darkened(.10)); _mid("LUCKY NUMBERS", mid - Vector2(r.size.x * .24, 0), int(r.size.y * .32), UI.INK)
			for k in 2: var cc := mid + Vector2(r.size.x * (.10 + .2 * k), 0); draw_circle(cc, r.size.y * .40, hot); _mid(str(o.lucky[k]), cc, int(r.size.y * .5), pale if hot.get_luminance() < .5 else UI.INK)
		else:
			var e: Array = o.cells[i]; var win: bool = ended >= 0.0 and e[0] in o.lucky; if win: draw_rect(r.grow(-3), hot)
			var ink: Color = UI.INK if not win or hot.get_luminance() > .5 else pale; _mid(str(e[0]), mid - Vector2(0, r.size.y * .16), int(r.size.y * .46 * (pulse if win else 1.0)), ink); _mid(short(e[1]), mid + Vector2(0, r.size.y * .27), int(r.size.y * .25), ink, UI.F_BOLD)
	draw_texture_rect(tex, p, false)
	_mid("%s   NO. %06d   18+" % [G.gbp(C[1]), hash(str(o.cells)) % 1000000], c.position + Vector2(c.size.x * .5, c.size.y * .93), int(c.size.y * .034), pale, UI.F_BODY)
	for b in bits: draw_rect(Rect2(b[0], Vector2(b[3], b[3] * .7)), Color("aab5bd"))
	if held and ended < 0.0: draw_circle(at + Vector2(3, 5), 36, Color(0, 0, 0, .3)); draw_circle(at, 36, Color("b4873c")); draw_circle(at, 31, Color("d9ab55")); draw_arc(at, 26, 0, TAU, 30, Color("b4873c"), 2.0, true); _mid("2", at, 34, Color("9a7030")) # a two pence piece
	var x := c.end.x + 30.0; var w := s.x - x - UI.margin() - 10.0
	if ended >= 0.0: _mid("YOU'VE WON" if total > 0.0 else "NOTHING", Vector2(x + w * .5, s.y * .30), 46, UI.ACID if total > 0.0 else UI.MUTE, UI.F_TITLE, w); _mid(G.gbp(total) if total > 0.0 else "Not this time", Vector2(x + w * .5, s.y * .42), 66 if total > 0.0 else 30, UI.PAPER, UI.F_TITLE if total > 0.0 else UI.F_BODY, w)
	else: _mid("Rub the silver off", Vector2(x + w * .5, s.y * .32), 30, UI.PAPER, UI.F_BOLD, w); _mid("with your finger", Vector2(x + w * .5, s.y * .32 + 36), 30, UI.PAPER, UI.F_BOLD, w)
func _art(k: String, c: Vector2, r: float, pale: Color, hot: Color) -> void: ## a small drawing each
	match k:
		"pier":
			draw_rect(Rect2(c + Vector2(-r, .1 * r), Vector2(2 * r, .16 * r)), pale); for i in 5: draw_line(c + Vector2(-.85 * r + i * .42 * r, .2 * r), c + Vector2(-.85 * r + i * .42 * r, .85 * r), pale, r * .09, true)
			draw_rect(Rect2(c + Vector2(-.5 * r, -.35 * r), Vector2(r, .45 * r)), hot); draw_colored_polygon(PackedVector2Array([c + Vector2(-.65 * r, -.35 * r), c + Vector2(0, -.95 * r), c + Vector2(.65 * r, -.35 * r)]), pale)
		"gull":
			for m: float in [-1.0, 1.0]: draw_colored_polygon(PackedVector2Array([c + Vector2(0, .15 * r), c + Vector2(m * .45 * r, -.55 * r), c + Vector2(m * 1.05 * r, -.25 * r), c + Vector2(m * .5 * r, -.12 * r)]), pale)
			draw_circle(c + Vector2(0, .12 * r), .27 * r, pale); draw_circle(c + Vector2(0, -.15 * r), .17 * r, pale); draw_colored_polygon(PackedVector2Array([c + Vector2(-.08 * r, -.12 * r), c + Vector2(.08 * r, -.12 * r), c + Vector2(0, .10 * r)]), hot)
		"bell":
			draw_circle(c + Vector2(0, -.25 * r), .45 * r, hot); draw_colored_polygon(PackedVector2Array([c + Vector2(-.45 * r, -.25 * r), c + Vector2(.45 * r, -.25 * r), c + Vector2(.75 * r, .55 * r), c + Vector2(-.75 * r, .55 * r)]), hot); draw_circle(c + Vector2(0, .68 * r), .17 * r, pale); draw_circle(c + Vector2(0, -.72 * r), .11 * r, hot)
	if k == "tide":
		for i in 3:
			var pts := PackedVector2Array(); for j in 21: pts.append(c + Vector2((-1.0 + j * .1) * r, (-.45 + i * .45) * r + sin(j * .62 + t * 2.0 + i) * r * .16))
			draw_polyline(pts, hot if i == 1 else pale, r * .2, true)
func _ball(c: Vector2, r: float, n: int, lit: bool) -> void:
	var col: Color = [Color("e9edf2"), Color("3f9bd6"), Color("e8863a"), Color("58b368")][clampi((n - 1) / 9, 0, 3)]; draw_circle(c + Vector2(3, 6), r, Color(0, 0, 0, .35)); draw_circle(c, r, col); draw_circle(c, r * .62, Color.WHITE); draw_circle(c - Vector2(r * .35, r * .5), r * .16, Color(1, 1, 1, .7)); _mid(str(n), c, int(r * .8), UI.INK); if lit: draw_arc(c, r + 7, 0, TAU, 40, UI.ACID, 6.0, true)
func _draw_pick(s: Vector2) -> void:
	_mid("PICK FIVE", Vector2(s.x * .5, 58), 60, UI.PAPER); _mid("%s's jackpot is %s" % [wd_long(next()), G.gbp(pot(next()))], Vector2(s.x * .5, 104), 26, UI.ACID, UI.F_BOLD)
	for n in range(1, 37): var r := _num(n); _ball(r.get_center(), r.size.x * .44, n, n in picks)
func _draw_draw(s: Vector2) -> void:
	var tk: Array = o.t[q]; var mine: Array = tk[1].map(func(x): return int(x)); _mid("%s'S DRAW" % wd_long(int(tk[0])).to_upper(), Vector2(s.x * .5, 58), 56, UI.PAPER); _mid("Ticket %d of %d" % [q + 1, (o.t as Array).size()], Vector2(s.x * .5, 102), 24, UI.MUTE, UI.F_BOLD); var R := minf(58.0, s.y * .09)
	for i in 5:
		var c := Vector2(s.x * .5 + (i - 2) * R * 2.5, s.y * .36); draw_circle(c, R + 6, Color(1, 1, 1, .06)); if i < out_: var u := clampf((1.05 - b_t) / .45, 0, 1) if i == out_ - 1 and ended < 0.0 else 1.0; _ball(c - Vector2(0, (1.0 - u) * (1.0 - u) * s.y * .3), R, int(nb[i]), int(nb[i]) in mine)
	_mid("YOUR NUMBERS", Vector2(s.x * .5, s.y * .53), 26, UI.MUTE, UI.F_BOLD); for i in 5: var n: int = mine[i]; _ball(Vector2(s.x * .5 + (i - 2) * R * 2.2, s.y * .65), R * .78, n, n in nb.slice(0, out_))
	if ended >= 0.0: _mid("NOTHING THIS TIME" if total <= 0.0 else "YOU'VE WON " + G.gbp(total), Vector2(s.x * .5, s.y * .84), 52, UI.PAPER if total <= 0.0 else UI.ACID)
