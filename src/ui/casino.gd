class_name Casino
extends Control
## In-game-money casino tables: slots, roulette and blackjack, with honest published odds.

signal left
const SYM := ["GULL", "CHIP", "BELL", "SEVEN", "STAR", "FISH"]; const SCOL := ["f7f1e3", "ffc83a", "ff8a3c", "ff4f5e", "19d3c5", "3f9bff"]
const REDS := [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]
const WHEEL := [0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26]
var kind := "slots"; var bet := 5.0; var stakes := [1.0, 5.0, 20.0, 50.0]; var t := 0.0; var busy := false; var msg := "PLACE YOUR BET"; var mc := UI.ACID
var reels := [3, 3, 3]; var spin := [0.0, 0.0, 0.0]; var wheel := 0.0; var ball := 0; var pick := "RED"; var deck := []; var you := []; var them := []; var hole := true; var btns := {}; var session := 0.0; var doubled := false

static func play(k: String) -> void:
	var c := Casino.new(); c.kind = k
	if G.lvl("gambling") >= 25 or G.s.friends.vinny[0] >= 3: c.stakes = [5.0, 50.0, 250.0, 1000.0]
	c.bet = c.stakes[0]; UI._open(c); c._setup(); await c.left; UI._close(c)
func _setup() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP; UI._back(self, func(): if not busy: left.emit()); _ui()
func _b(id: String, tx: String, p: Vector2, sz: Vector2, f: Callable, c := UI.PAPER) -> void: var b := UI.Btn.new(tx); b.position = p; b.size = sz; b.col = c; b.big = 30; b.pressed.connect(func(): if b.visible: Au.play("tick"); f.call()); add_child(b); btns[id] = b
func _ui() -> void:
	for k in btns: btns[k].queue_free()
	btns.clear(); var s := UI.size(); var y := s.y - 92; var m := UI.margin()
	for i in 4: var v: float = stakes[i]; _b("s%d" % i, G.gbp(v), Vector2(m + i * 122, y), Vector2(118, 64), func(): if not busy: bet = v; _ui(), UI.ACID if is_equal_approx(v, bet) else UI.PAPER)
	match kind:
		"slots": _b("go", "SPIN", Vector2(s.x - m - 260, y - 20), Vector2(260, 88), _slots, UI.CORAL)
		"roulette":
			var i := 0
			for p in ["RED", "BLACK", "ODD", "EVEN", "1-18", "19-36", "LUCKY 7"]: var v: String = p; _b(p, p, Vector2(s.x * .56 + (i % 2) * 210, 150 + int(i / 2) * 76), Vector2(202, 68), func(): if not busy: pick = v; _ui(), UI.ACID if pick == p else UI.PAPER); i += 1
			_b("go", "SPIN", Vector2(s.x - m - 260, y - 20), Vector2(260, 88), _roulette, UI.CORAL)
		"blackjack":
			if you.is_empty() or not hole: _b("go", "DEAL", Vector2(s.x - m - 260, y - 20), Vector2(260, 88), _deal, UI.CORAL)
			else:
				_b("hit", "HIT", Vector2(s.x - m - 540, y - 20), Vector2(170, 88), _hit, UI.TEAL); _b("st", "STAND", Vector2(s.x - m - 362, y - 20), Vector2(180, 88), _stand, UI.CORAL)
				if you.size() == 2: _b("db", "DOUBLE", Vector2(s.x - m - 176, y - 20), Vector2(180, 88), _double, UI.PAPER)
func _take() -> bool:
	if busy: return false
	if G.s.flags.get("chips", 0) >= bet: G.s.flags.chips -= bet; session -= 0.0; msg = "ON VINNY'S CHIPS"; return true
	if G.s.cash < bet: msg = "NOT ENOUGH CASH"; mc = UI.CORAL; Au.play("no"); return false
	G.s.cash -= bet; session -= bet; G.s.stats.casino -= bet; return true
func _win(mult: float, tx: String) -> void:
	var w := bet * mult
	if w > 0: G.s.cash += w; session += w; G.s.stats.casino += w; msg = tx + "  " + G.gbp(w); mc = UI.TEAL; Au.play("coins" if mult < 10 else "level")
	else: msg = tx; mc = UI.CORAL; Au.play("no")
	if mult >= 14: G.s.flags.jackpot = 1; Feats.check()
	G.add_xp("gambling", 6 + minf(60, bet * .5)); G.s.needs.fun = clampf(G.s.needs.fun + (4 if w > bet else 1), 0, 100); G.advance(2)

func _slots() -> void:
	if not _take(): return
	busy = true; msg = "..."; mc = UI.PAPER
	for i in 3: reels[i] = randi() % 6
	if Feats.on("gold") and randf() < .12: reels[1] = reels[0]
	for i in 3: spin[i] = .7 + i * .35
	while spin[2] > 0:
		await get_tree().process_frame
		for i in 3:
			var was: float = spin[i]; spin[i] -= get_process_delta_time()
			if was > 0 and spin[i] <= 0: Au.play("clunk", 1.3, -6)
	busy = false; var a: int = reels[0]
	if reels[0] == reels[1] and reels[1] == reels[2]: _win([8, 10, 14, 40, 20, 12][a], "JACKPOT!" if a == 3 else "THREE %sS" % SYM[a])
	elif reels[0] == reels[1] or reels[1] == reels[2] or reels[0] == reels[2]: _win(1.0, "PAIR: MONEY BACK")
	else: _win(0, "NOTHING")
func _roulette() -> void:
	if not _take(): return
	busy = true; msg = "NO MORE BETS"; mc = UI.PAPER; ball = randi() % 37; var idx := WHEEL.find(ball); var target := -TAU * idx / 37.0 + TAU * 5; var from := fposmod(wheel, TAU); var tm := 0.0
	while tm < 3.2: await get_tree().process_frame; tm += get_process_delta_time(); wheel = lerpf(from, target, 1.0 - pow(1.0 - minf(1, tm / 3.2), 3.0))
	busy = false; var w := false
	match pick:
		"RED": w = ball in REDS
		"BLACK": w = ball > 0 and not (ball in REDS)
		"ODD": w = ball % 2 == 1
		"EVEN": w = ball > 0 and ball % 2 == 0
		"1-18": w = ball >= 1 and ball <= 18
		"19-36": w = ball >= 19
		"LUCKY 7": w = ball == 7
	_win((36.0 if pick == "LUCKY 7" else 2.0) if w else 0.0, "%d %s" % [ball, "GREEN" if ball == 0 else ("RED" if ball in REDS else "BLACK")])
static func total(h: Array) -> int:
	var t0 := 0; var a := 0
	for c in h: var v: int = c[0]; t0 += 11 if v == 1 else mini(v, 10); a += int(v == 1)
	while t0 > 21 and a > 0: t0 -= 10; a -= 1
	return t0
func _card() -> Array:
	if deck.size() < 15:
		deck.clear()
		for i in 312: deck.append([i % 13 + 1, i % 4])
		deck.shuffle()
	return deck.pop_back()
func _deal() -> void:
	if not _take(): return
	doubled = false; you = [_card(), _card()]; them = [_card(), _card()]; hole = true; msg = "HIT OR STAND?"; mc = UI.PAPER; Au.play("shuffle")
	if total(you) == 21: hole = false; _win(1.0 if total(them) == 21 else 2.5, "PUSH" if total(them) == 21 else "BLACKJACK!")
	_ui()
func _hit() -> void:
	you.append(_card()); Au.play("card")
	if total(you) > 21: hole = false; _settle(0.0, "BUST ON %d" % total(you))
	_ui()
func _double() -> void:
	if G.s.cash < bet: msg = "NOT ENOUGH CASH"; return
	G.s.cash -= bet; session -= bet; G.s.stats.casino -= bet; doubled = true; you.append(_card())
	if total(you) > 21: hole = false; _settle(0.0, "BUST ON %d" % total(you)); _ui()
	else: _stand()
func _settle(m: float, tx: String) -> void: _win(m * (2.0 if doubled else 1.0), tx)
func _stand() -> void:
	hole = false
	while total(them) < 17: them.append(_card())
	var a := total(you); var b := total(them)
	if b > 21 or a > b: _settle(2.0, "YOU WIN %d-%d" % [a, mini(b, 99)])
	elif a == b: _settle(1.0, "PUSH")
	else: _settle(0.0, "HOUSE WINS %d-%d" % [b, a])
	_ui()

func _process(d: float) -> void: t += d; queue_redraw()
func _draw() -> void:
	var s := size; var c := Vector2(s.x * .5, s.y * .44); draw_rect(Rect2(Vector2.ZERO, s), Color("3a0a1e")); draw_colored_polygon(PackedVector2Array([Vector2(0, s.y * .75), Vector2(s.x, s.y * .60), Vector2(s.x, s.y), Vector2(0, s.y)]), Color("c4203c")); UI.dots(self, Rect2(0, 0, s.x, s.y * .5), Color("ffc83a", .12), 26, -1)
	for i in 22: var a := t * 3 + i; UI.star(self, Vector2(i * s.x / 21.0, 10), 9, Color("ffe08a", .5 + .5 * sin(a)))
	UI.ransom(self, {slots = "GULL SLOTS", roulette = "ROULETTE", blackjack = "BLACKJACK"}[kind], Vector2(UI.margin(), 88), 54, 6, [UI.PAPER, UI.INK, Color("ff8a3c")])
	draw_string(UI.F_BOLD, Vector2(UI.margin() + 4, 122), "Cash %s   Tonight %s   %s" % [G.gbp(G.s.cash), G.gbp(session), {slots = "Three sevens pays 40x", roulette = "Evens pay 2x, a number pays 36x", blackjack = "Dealer stands on 17. Blackjack pays 3:2"}[kind]], HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color("ffe08a"))
	match kind:
		"slots":
			UI.slab(self, Rect2(c.x - 330, c.y - 130, 660, 270), Color("ffc83a"), 18, Color(0, 0, 0, .5), Vector2(10, 12))
			for i in 3:
				var r := Rect2(c.x - 300 + i * 204, c.y - 104, 192, 216); draw_rect(r, UI.PAPER); var k: int = reels[i] if spin[i] <= 0 else int(t * 22 + i * 2) % 6; var y := 0.0 if spin[i] <= 0 else fmod(t * 1400, 60) - 30; _sym(k, r.get_center() + Vector2(0, y - 10))
		"roulette":
			var o := Vector2(s.x * .29, s.y * .50); var R := minf(s.y * .29, s.x * .24); draw_circle(o, R + 20, Color("7a4a22")); draw_circle(o, R + 6, Color("ffc83a"))
			for i in 37:
				var n: int = WHEEL[i]; var a := wheel + TAU * i / 37.0 - PI / 2; var h := TAU / 74.0; draw_set_transform(Vector2.ZERO); draw_colored_polygon(PackedVector2Array([o, o + Vector2.from_angle(a - h) * R, o + Vector2.from_angle(a + h) * R]), Color("1f8a4a") if n == 0 else (Color("d3253f") if n in REDS else UI.INK)); draw_set_transform(o + Vector2.from_angle(a) * R * .87, a + PI / 2); draw_string(UI.F_BOLD, Vector2(-9, 6), str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, UI.PAPER)
			draw_set_transform(Vector2.ZERO); draw_circle(o, R * .55, Color("7a4a22")); UI.star(self, o, R * .4, Color("ffc83a"), wheel, 8, .5); draw_circle(o + Vector2(0, -R * .70), 9, Color.WHITE)
		"blackjack":
			for q in [[them, c.y - 130, "HOUSE"], [you, c.y + 60, "YOU"]]:
				var h: Array = q[0]; var x0 := c.x - h.size() * 52.0
				for i in h.size(): _cardv(h[i], Vector2(x0 + i * 104, q[1]), q[2] == "HOUSE" and i == 1 and hole)
				var tx: String = q[2] + ("  %d" % total(h) if h.size() > 0 and not (q[2] == "HOUSE" and hole) else ""); draw_string(UI.F_TITLE, Vector2(UI.margin() + 20, q[1] + 80), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, UI.PAPER)
	var w := UI.F_TITLE.get_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x; UI.slab(self, Rect2(s.x * .5 - w * .5 - 30 - (100 if kind == "roulette" else 0), s.y - 172, w + 60, 52), mc, 12, UI.INK); draw_string(UI.F_TITLE, Vector2(s.x * .5 - w * .5 - (100 if kind == "roulette" else 0), s.y - 133), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, UI.INK)
func _sym(k: int, p: Vector2) -> void:
	var c := Color(SCOL[k])
	match k:
		0: draw_colored_polygon(PackedVector2Array([p + Vector2(-70, -20), p + Vector2(-30, -34), p, p + Vector2(30, -34), p + Vector2(70, -20), p + Vector2(30, -16), p + Vector2(0, 26), p + Vector2(-30, -16)]), UI.NAVY)
		1: draw_circle(p, 54, UI.INK); draw_circle(p, 48, c); draw_circle(p, 26, UI.PAPER)
		2: draw_colored_polygon(PackedVector2Array([p + Vector2(-14, -50), p + Vector2(14, -50), p + Vector2(34, 0), p + Vector2(52, 34), p + Vector2(-52, 34), p + Vector2(-34, 0)]), c); draw_circle(p + Vector2(0, 42), 12, UI.INK)
		3: UI.ransom(self, "7", p + Vector2(-34, 40), 112, 1, [UI.PAPER, UI.INK, c])
		4: UI.star(self, p, 66, UI.INK); UI.star(self, p, 54, c)
		5: draw_circle(p + Vector2(-8, 0), 38, c); draw_colored_polygon(PackedVector2Array([p + Vector2(22, 0), p + Vector2(64, -34), p + Vector2(64, 34)]), c); draw_circle(p + Vector2(-26, -8), 7, UI.INK)
	var w := UI.F_BOLD.get_string_size(SYM[k], HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x; draw_string(UI.F_BOLD, p + Vector2(-w * .5, 96), SYM[k], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UI.INK)
func _cardv(k: Array, p: Vector2, back: bool) -> void:
	draw_rect(Rect2(p + Vector2(5, 6), Vector2(98, 140)), Color(0, 0, 0, .4)); draw_rect(Rect2(p, Vector2(98, 140)), UI.PAPER if not back else UI.CORAL)
	if back: UI.dots(self, Rect2(p + Vector2(12, 14), Vector2(76, 116)), UI.PAPER, 18); return
	var c := Color("d3253f") if k[1] < 2 else UI.INK; draw_string(UI.F_TITLE, p + Vector2(10, 42), {1: "A", 11: "J", 12: "Q", 13: "K"}.get(k[0], str(k[0])), HORIZONTAL_ALIGNMENT_LEFT, -1, 38, c); var o := p + Vector2(54, 92)
	match k[1]:
		0: draw_circle(o + Vector2(-12, -8), 14, c); draw_circle(o + Vector2(12, -8), 14, c); draw_colored_polygon(PackedVector2Array([o + Vector2(-25, -2), o + Vector2(25, -2), o + Vector2(0, 28)]), c)
		1: draw_colored_polygon(PackedVector2Array([o + Vector2(0, -28), o + Vector2(21, 0), o + Vector2(0, 28), o + Vector2(-21, 0)]), c)
		2: draw_circle(o + Vector2(-12, 6), 14, c); draw_circle(o + Vector2(12, 6), 14, c); draw_colored_polygon(PackedVector2Array([o + Vector2(-25, 0), o + Vector2(25, 0), o + Vector2(0, -30)]), c); draw_rect(Rect2(o + Vector2(-4, 8), Vector2(8, 22)), c)
		3: draw_circle(o + Vector2(0, -14), 13, c); draw_circle(o + Vector2(-14, 6), 13, c); draw_circle(o + Vector2(14, 6), 13, c); draw_rect(Rect2(o + Vector2(-4, 0), Vector2(8, 30)), c)
