class_name Cabinet
extends Control
## Everything in the amusements that takes a coin. `await Cabinet.play(kind)`: fruit, pusher, claw, whack, drive, wave, pin.
signal left
const NAME := {fruit = "Reel Mackerel", pusher = "Tuppenny Falls", claw = "Grab a Gull", whack = "Whack-a-Crab", drive = "Night Coast", wave = "Sea Wall", pin = "Harbour Lights"}
const COST := {fruit = .5, pusher = .1, claw = 1.0, whack = 1.0, drive = 1.0, wave = 1.0, pin = 1.0}
const HOW := {fruit = "Match three. Hold and nudge when it lets you.", pusher = "Tap where you want the coin to drop.", claw = "Hold to go across, let go to stop. Then hold to go back.", whack = "Tap the crabs. Leave the lobster alone.", drive = "Left thumb left, right thumb right.", wave = "Tap to jump. Hold for longer.", pin = "Left side, left flipper. Right side, right flipper."}
const RIVALS := [["TERRY", 940], ["KEV", 720], ["MAGS", 560], ["DAZ", 410], ["PRIYA", 260], ["JOSH", 120]]
var k := "fruit"; var free := false; var on := false; var t := 0.0; var score := 0; var msg := ""; var mc := UI.ACID; var btns := {}; var paid := 0.0; var won := 0.0; var got := 0
var R := RandomNumberGenerator.new(); var held := {} # finger → where
static func play(kind: String, own := false) -> void:
	if not UI.auto.is_empty(): UI.auto.pop_front(); await UI.get_tree().process_frame; return
	var c := Cabinet.new(); c.k = kind; c.free = own; UI._open(c); c._setup(); await c.left; UI._close(c)
	if c.got > 0: UI.toast("%d tickets. The prize desk takes them." % c.got, UI.TEAL)
static func pick() -> String: return ["drive", "wave"][int(G.s.day + G.s.min / 30) % 2]
func _setup() -> void:
	R.randomize(); mouse_filter = Control.MOUSE_FILTER_STOP; msg = HOW[k]; UI._back(self, func(): left.emit()); _new(); _ui(); Au.play("open")
func fee() -> float: return 0.0 if free else COST[k]
func _pay() -> bool:
	if fee() <= 0.0: return true
	if G.s.cash < fee(): msg = "Out of change."; mc = UI.CORAL; Au.play("no"); return false
	G.s.cash -= fee(); paid += fee(); return true
func _win(m: float, what: String) -> void: G.s.cash += m; won += m; msg = "%s  %s" % [what, G.gbp(m)]; mc = UI.TEAL; Au.play("cash")
func _b(id: String, tx: String, p: Vector2, sz: Vector2, f: Callable, c := UI.PAPER) -> UI.Btn: var b := UI.Btn.new(tx); b.position = p; b.size = sz; b.col = c; b.big = 28; b.pressed.connect(f); add_child(b); btns[id] = b; return b
func _ui() -> void:
	for q in btns: btns[q].queue_free()
	btns.clear(); var s := UI.size(); var m := UI.margin(); var y := s.y - 112
	match k:
		"fruit":
			_b("go", "SPIN", Vector2(s.x - m - 230, y), Vector2(230, 88), _spin, UI.CORAL)
			if can_hold: for i in 3: var q := i; _b("h%d" % i, "HELD" if hold[i] else "HOLD", Vector2(s.x * .5 - 312 + i * 212, y - 6), Vector2(200, 70), func(): hold[q] = not hold[q]; Au.play("tick"); _ui(), UI.ACID if hold[i] else UI.PAPER)
			if nudges > 0: for i in 3: var q := i; _b("n%d" % i, "NUDGE", Vector2(s.x * .5 - 312 + i * 212, y - 6), Vector2(200, 70), func(): _nudge(q), UI.TEAL)
		"claw":
			if not on: _b("go", "PLAY  " + G.gbp(fee()) if fee() > 0 else "PLAY", Vector2(s.x - m - 270, y), Vector2(270, 88), _start, UI.CORAL)
		"pusher": pass
		_: if not on: _b("go", ("PLAY  " + G.gbp(fee())) if fee() > 0 else "PLAY", Vector2(s.x * .5 - 135, s.y * .72), Vector2(270, 88), _start, UI.CORAL)
func _start() -> void:
	if not _pay(): return
	on = true; score = 0; _new(); msg = HOW[k]; mc = UI.ACID; _ui(); Au.play("ok")
## The end of a go: points into tickets, and on to the board if it's good enough
func _done() -> void:
	if not on: return
	on = false; var n := clampi(score / 25, 0, 60) if not free else 0; got += n; G.s.tix = int(G.s.get("tix", 0)) + n; var hs: Dictionary = G.s.get("hiscore", {}); var best := int(hs.get(k, 0)); if score > best: hs[k] = score; G.s.hiscore = hs
	msg = ("New best: %d" % score if score > best and best > 0 else "%d points" % score) + ("   %d tickets" % n if n > 0 else ""); mc = UI.TEAL; Au.play("good" if score > best else "blip"); G.s.needs.fun = clampf(G.s.needs.fun + 5, 0, 100); G.advance(4); _ui()
func _gui_input(e: InputEvent) -> void:
	var id := -2
	if e is InputEventScreenTouch: id = e.index
	elif e is InputEventMouseButton and e.button_index == 1 and e.device != InputEvent.DEVICE_ID_EMULATION: id = -1
	if id == -2: return
	if e.pressed: held[id] = e.position; _tap(e.position)
	else: held.erase(id); _up()
func side(l: bool) -> bool: return held.values().any(func(p): return (p.x < size.x * .5) == l)
# ------------------------------------------------------------ each machine
func _new() -> void:
	match k:
		"pusher": if coins.is_empty(): _fill()
		"claw": cx = .06; cz = .92; ph = 0; if toys.is_empty(): _toys()
		"whack": up = []; next = .4; clock = 22.0
		"drive": lane = 1; lx = 1.0; cars = []; sp = 1.0; dist = 0.0; next = 1.0
		"wave": hy = 0.0; hv = 0.0; cars = []; sp = 1.0; dist = 0.0; next = 1.2
		"pin": ball = Vector2(.93, .86); bv = Vector2(0, -2.35 - R.randf() * .25); balls = 3; fl = [0.0, 0.0]
func _tap(p: Vector2) -> void:
	match k:
		"pusher": _coin(p)
		"claw": if on and (ph == 0 or ph == 2): ph += 1; Au.play("tick")
		"whack": if on: _whack(p)
		"drive": if on: lane = clampi(lane + (-1 if p.x < size.x * .5 else 1), 0, 2); Au.play("whoosh", 1.6, -14)
		"wave": if on and hy <= .01: hv = 2.35; Au.play("jump", 1.3, -8)
		"pin": if on: Au.play("tick", .8)
func _up() -> void:
	if k == "claw" and on and (ph == 1 or ph == 3): ph += 1; Au.play("tick", .8)
	if ph == 4: ph = 5; drop = 0.0
	if k == "wave" and hv > 1.2: hv = 1.2
func _process(d: float) -> void:
	d = minf(d, .05); t += d
	match k:
		"fruit": _reels(d)
		"pusher": var n := 2; for i in n: _push(d / n)
		"whack":
			if on: _whackrun(d)
		_: if on: call("_" + k, d)
	queue_redraw()
# ---- fruit machine: ten stops a reel, holds, nudges
const STRIP := [[0, 1, 0, 2, 3, 1, 0, 4, 2, 5], [1, 0, 2, 0, 5, 1, 3, 0, 2, 4], [0, 2, 1, 4, 0, 3, 1, 5, 2, 0]]
const PAYS := [3, 8, 15, 40, 60, 100]; const WORD := ["CHERRIES", "LEMONS", "BELLS", "FISH", "STARS", "SEVENS"]
var stop := [0, 2, 4]; var roll := [0.0, 0.0, 0.0]; var hold := [false, false, false]; var can_hold := false; var nudges := 0
static func line(st: Array) -> Array: return [STRIP[0][st[0]], STRIP[1][st[1]], STRIP[2][st[2]]]
static func pays(l: Array) -> int: return PAYS[l[0]] if l[0] == l[1] and l[1] == l[2] else (2 if l[0] == 0 and l[1] == 0 else 0)
func _spin() -> void:
	if on or not _pay(): return
	on = true; nudges = 0; msg = "..."; mc = UI.PAPER; Au.play("tick", .7)
	for i in 3: if not hold[i]: stop[i] = R.randi() % 10; roll[i] = .55 + i * .35
	hold = [false, false, false]; can_hold = false; _ui()
func _reels(d: float) -> void:
	if not on: return
	var was := roll.max(); for i in 3: if roll[i] > 0.0: roll[i] -= d; if roll[i] <= 0.0: Au.play("till", 1.5, -10)
	if was > 0.0 and roll.max() <= 0.0: _settle(true)
func _settle(fresh: bool) -> void:
	on = false; var l := line(stop); var p := pays(l); G.add_xp("gambling", 5)
	if p > 0:
		_win(p * COST.fruit, WORD[l[0]]); nudges = 0; can_hold = false; G.s.stats.casino += p * COST.fruit; if p == PAYS.max(): G.s.flags.jackpot = 1; Feats.check()
	elif fresh:
		msg = "Nothing. Again?"; mc = UI.MUTE
		if R.randf() < (.36 if Feats.on("gold") else .22): nudges = R.randi_range(1, 3); msg = "%d nudge%s" % [nudges, "s" if nudges > 1 else ""]; mc = UI.TEAL; Au.play("beep")
		elif R.randf() < .30: can_hold = true; msg = "Hold any you like"; mc = UI.ACID; Au.play("beep", .8)
	elif nudges <= 0: msg = "Nothing. Again?"; mc = UI.MUTE
	G.advance(.5); _ui()
func _nudge(i: int) -> void:
	if nudges <= 0 or on: return
	stop[i] = (stop[i] + 9) % 10; nudges -= 1; msg = "%d left" % nudges; Au.play("till", 1.3, -8); _settle(false)
# ---- coin pusher: x across, y towards you; the shelf slides in and out behind the pile
var coins := []; var last := 0.0
const CR := .036
func _fill() -> void:
	for i in 58: coins.append([Vector2(R.randf_range(.06, .94), R.randf_range(.36, .95)), 0.0, "c"])
	for i in 3: coins.append([Vector2(R.randf_range(.2, .8), R.randf_range(.45, .7)), 0.0, ["ticket", "ring", "note"][i]])
	for i in 60: _apart(.36)
	coins = coins.filter(func(c): return c[0].y < 1.0)
func shelf() -> float: return .27 + .085 * sin(t * 1.7)
func _apart(edge: float) -> void:
	for i in coins.size():
		var a: Vector2 = coins[i][0]
		for j in range(i + 1, coins.size()):
			var b: Vector2 = coins[j][0]; var v := b - a; var need := CR * 1.72; if absf(v.x) > need or absf(v.y) > need: continue
			var l := v.length(); if l >= need or l < .0001: continue
			var f := v / l * (need - l); var ka := .35 if v.y > 0.0 else .65; a -= f * ka; coins[j][0] = b + f * (1.0 - ka)
		a.y = maxf(a.y, edge + CR); a.x = clampf(a.x, CR, 1.0 - CR); coins[i][0] = a
func _push(d: float) -> void:
	for c in coins: c[1] = maxf(0.0, c[1] - d * 3.0)
	_apart(shelf())
	for i in range(coins.size() - 1, -1, -1):
		var c: Array = coins[i]; if c[0].y < 1.0: continue
		coins.remove_at(i); if absf(c[0].x - .5) > .455: continue # down the side: the house keeps it
		match c[2]:
			"c": _win(.1, "Clink")
			"note": _win(5.0, "A fiver!")
			"ring": got += 15; G.s.tix = int(G.s.get("tix", 0)) + 15; msg = "Key ring: 15 tickets"; Au.play("good")
			"ticket": got += 8; G.s.tix = int(G.s.get("tix", 0)) + 8; msg = "8 tickets"; Au.play("good")
func _coin(p: Vector2) -> void:
	var r := _tray(); if t - last < .22 or not r.grow(80).has_point(p) or not _pay(): return
	last = t; coins.append([Vector2(clampf((p.x - r.position.x) / r.size.x, .05, .95) + R.randf_range(-.02, .02), shelf() + CR), 1.0, "c"]); Au.play("till", 1.8, -12); G.advance(.15)
	if coins.filter(func(c): return c[2] != "c").size() < 2 and R.randf() < .06: coins.append([Vector2(R.randf_range(.2, .8), shelf() + CR), 1.0, ["ticket", "ticket", "ring", "note"].pick_random()])
# ---- the grabber
var toys := []; var cx := 0.0; var cz := 0.0; var ph := 0; var drop := 0.0; var grip := -1; var slip := 1.0
func _toys() -> void: for i in 15: toys.append([Vector2(R.randf_range(.22, .94), R.randf_range(.10, .90)), ["gull", "crab", "bear", "fish", "box"][R.randi() % 5], R.randf_range(-.4, .4)])
func _claw(d: float) -> void:
	if ph == 1:
		cx = minf(.97, cx + d * .42); if cx >= .97: ph = 2
	elif ph == 3:
		cz = maxf(.05, cz - d * .42); if cz <= .05: ph = 5; drop = 0.0
	elif ph == 5: # down
		drop = minf(1.0, drop + d * .8)
		if drop >= 1.0:
			ph = 6; grip = -1; slip = 2.0; var bd := .085; Au.play("knock", 1.4, -8)
			for i in toys.size(): var e: float = toys[i][0].distance_to(Vector2(cx, cz)); if e < bd: bd = e; grip = i
			if grip >= 0 and R.randf() > .72 - bd * 4.0: slip = R.randf_range(.25, .9)
	elif ph == 6: # up and home
		if drop > 0.0: drop = maxf(0.0, drop - d * .6)
		else: cx = move_toward(cx, .06, d * .4); cz = move_toward(cz, .92, d * .4)
		if grip >= 0:
			toys[grip][0] = Vector2(cx, cz); var gone := 1.0 - drop if drop > 0.0 else 1.0 + (.97 - cx)
			if gone * .5 > slip: grip = -1; msg = "It let go. It always lets go."; mc = UI.CORAL; Au.play("no")
		if drop <= 0.0 and cx <= .061 and cz >= .919:
			if grip >= 0: var w: String = toys[grip][1]; toys.remove_at(grip); grip = -1; _prize(w)
			on = false; ph = 0; G.advance(1.5); _ui(); if toys.size() < 7: _toys()
func _prize(w: String) -> void:
	Au.play("level"); mc = UI.TEAL; G.s.needs.fun = clampf(G.s.needs.fun + 12, 0, 100)
	if w == "box": var it: String = ["headphones", "speaker", "coins"].pick_random(); Goods.take(it, 1); msg = "A sealed box: %s" % str(DB.LOOT[it][0]).to_lower()
	else: got += 40; G.s.tix = int(G.s.get("tix", 0)) + 40; msg = {gull = "A cuddly gull", crab = "A cuddly crab", bear = "A bear in a sou'wester", fish = "A felt mackerel"}[w] + ", worth 40 tickets"
# ---- whack-a-crab
var up := []; var next := 0.0; var clock := 0.0
func _hole(i: int) -> Vector2: var s := size; return Vector2(s.x * .5 + (i % 4 - 1.5) * minf(s.x * .19, 230.0), s.y * .36 + (i / 4) * minf(s.y * .20, 165.0))
func _whack(p: Vector2) -> void:
	for q in up:
		if q.hit <= 0.0 and q.t > .05 and _hole(q.i).distance_to(p) < 88.0:
			q.hit = .28
			if q.bad: score = maxi(0, score - 60); Au.play("no"); msg = "Not the lobster"; mc = UI.CORAL
			else: score += 25 + int(20.0 * clampf(q.life - q.t, 0, 1)); Au.play("hit", 1.5, -6)
			return
func _whackrun(d: float) -> void:
	clock -= d; next -= d
	if next <= 0.0:
		next = lerpf(.36, .78, clock / 22.0); var fr := range(12).filter(func(i): return not up.any(func(q): return q.i == i)); if not fr.is_empty(): up.append({i = fr[R.randi() % fr.size()], t = 0.0, hit = 0.0, bad = R.randf() < .16, life = lerpf(.75, 1.3, clock / 22.0)})
	for q in up: q.t += d; if q.hit > 0.0: q.hit -= d; if q.hit <= 0.0: q.t = 99.0
	up = up.filter(func(q): return q.t < q.life); if clock <= 0.0: _done()
# ---- night coast: three lanes, towards you
var lane := 1; var lx := 1.0; var cars := []; var sp := 1.0; var dist := 0.0
func _drive(d: float) -> void:
	sp += d * .035; dist += d * sp; score = int(dist * 20.0); lx = move_toward(lx, lane, d * 7.0); next -= d * sp
	if next <= 0.0: next = R.randf_range(.55, .95); var a := R.randi() % 3; cars.append([a, 0.0, R.randi() % 5]); if R.randf() < minf(.6, sp * .22): cars.append([(a + 1 + R.randi() % 2) % 3, 0.0, R.randi() % 5])
	for c in cars: c[1] += d * sp * .52
	for c in cars: if c[1] > .86 and c[1] < .97 and absf(c[0] - lx) < .55: Au.play("crash", 1.2, -6); _done(); return
	cars = cars.filter(func(c): return c[1] < 1.15)
# ---- sea wall: run along the top, jump what the sea throws over
var hy := 0.0; var hv := 0.0
func _wave(d: float) -> void:
	sp += d * .03; dist += d * sp; score = int(dist * 18.0); hv -= d * 6.2; hy = maxf(0.0, hy + hv * d); if hy <= 0.0: hv = 0.0
	next -= d * sp; if next <= 0.0: next = R.randf_range(.85, 1.5); cars.append([1.15, R.randi() % 3])
	for c in cars: c[0] -= d * sp * .55
	for c in cars: if absf(c[0] - .22) < .030 and hy < [.13, .10, .17][c[1]]: Au.play("glass", .6, -8); _done(); return
	cars = cars.filter(func(c): return c[0] > -.1)
# ---- pinball
var ball := Vector2.ZERO; var bv := Vector2.ZERO; var balls := 3; var fl := [0.0, 0.0]; var lit := [0.0, 0.0, 0.0, 0.0, 0.0]
const BUMP := [Vector2(.30, .27), Vector2(.60, .24), Vector2(.45, .42), Vector2(.18, .50), Vector2(.72, .48)]
const WALL := [[Vector2(.0, .70), Vector2(.27, .885)], [Vector2(.86, .70), Vector2(.59, .885)], [Vector2(.86, .20), Vector2(.86, 1.0)], [Vector2(.62, .0), Vector2(1.0, .16)], [Vector2(.0, .14), Vector2(.16, .0)]]
func _flip(i: int) -> Array: var a := lerpf(.42, -.45, fl[i]); var o := Vector2(.27, .885) if i == 0 else Vector2(.59, .885); return [o, o + Vector2(cos(a) * (1.0 if i == 0 else -1.0), sin(a)) * .132]
func _seg(a: Vector2, b: Vector2, e: float, kick := 0.0) -> bool:
	var ab := b - a; var u := clampf((ball - a).dot(ab) / ab.length_squared(), 0.0, 1.0); var q := a + ab * u; var v := ball - q; var l := v.length(); if l > .021 or l < .00001: return false
	var n := v / l; ball = q + n * .0212; var vn := bv.dot(n); if vn < 0.0: bv -= n * vn * (1.0 + e)
	bv += n * kick * (.35 + u); return true
func _pin(d: float) -> void:
	for i in 5: lit[i] = maxf(0.0, lit[i] - d * 3.0)
	for st in 6:
		var h := d / 6.0; bv.y += 1.55 * h; bv = bv.limit_length(3.0); ball += bv * h
		for i in 2:
			var was: float = fl[i]; fl[i] = move_toward(fl[i], 1.0 if side(i == 0) else 0.0, h * 11.0); var f := _flip(i); _seg(f[0], f[1], .35, 2.1 if fl[i] > was else 0.0)
		for w in WALL.size(): if w != 2 or ball.y > .20: _seg(WALL[w][0], WALL[w][1], .45)
		if ball.x < .02: ball.x = .02; bv.x = absf(bv.x) * .6
		if ball.x > .98: ball.x = .98; bv.x = -absf(bv.x) * .6
		if ball.y < .02: ball.y = .02; bv.y = absf(bv.y) * .6
		for i in 5: if ball.distance_to(BUMP[i]) < .074: var n: Vector2 = (ball - BUMP[i]).normalized(); ball = BUMP[i] + n * .075; bv = n * 1.75 + bv.slide(n) * .5; lit[i] = 1.0; score += [10, 10, 20, 30, 30][i]; Au.play("blip", 1.0 + i * .12, -10)
	if ball.x > .87 and ball.y > .97 and bv.y > 0.0: ball = Vector2(.93, .86); bv = Vector2(0, -2.35 - R.randf() * .25); return
	if ball.y > 1.03:
		balls -= 1; Au.play("no")
		if balls <= 0: _done()
		else: ball = Vector2(.93, .86); bv = Vector2(0, -2.35 - R.randf() * .25); msg = "%d ball%s left" % [balls, "s" if balls > 1 else ""]; mc = UI.ACID
# ------------------------------------------------------------ drawing
const DK := Color("0b1226"); const NV := Color("16244a"); const CY := Color("4fd6e6"); const GOLD := Color("f0c64a"); const RED := Color("e2574c"); const CREAM := Color("f6f1e0")
func _tray() -> Rect2: var s := size; var w := minf(s.x * .62, 820.0); return Rect2(s.x * .5 - w * .5, s.y * .20, w, s.y * .60)
func _txt(p: Vector2, tx: String, sz: int, c: Color, f: Font = null, mid := false) -> void:
	if f == null: f = UI.F_BOLD
	if mid: p.x -= f.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x * .5
	draw_string(f, p, tx, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, c)
func _draw() -> void:
	var s := size; var c := s * .5; var m := UI.margin(); draw_rect(Rect2(Vector2.ZERO, s), DK)
	draw_colored_polygon(PackedVector2Array([Vector2(0, s.y * .30), Vector2(s.x, s.y * .10), Vector2(s.x, s.y * .82), Vector2(0, s.y)]), NV); UI.dots(self, Rect2(0, s.y * .5, s.x, s.y * .5), Color(CY, .10), 22)
	call("_d_" + k, s, c); _txt(Vector2(c.x, 64), (NAME[k] as String).to_upper(), 46, CREAM, UI.F_TITLE, true)
	for i in 17: var x := c.x - 240 + i * 30; draw_circle(Vector2(x, 84), 5, GOLD if int(t * 4 + i) % 3 != 0 else Color(GOLD, .25))
	_txt(Vector2(m, s.y - 34), "CASH  %s" % G.gbp(G.s.cash), 24, CREAM); _txt(Vector2(m, s.y - 64), "TICKETS  %d" % int(G.s.get("tix", 0)), 20, CY)
	if k in ["fruit", "pusher", "claw"]: _txt(Vector2(c.x, 124), msg, 26, mc, null, true)
	elif on: _txt(Vector2(c.x, 124), str(score) + ("     %d" % ceili(clock) if k == "whack" else ""), 34, CREAM, UI.F_TITLE, true)
	else: _board(c)
func _board(c: Vector2) -> void: ## who's best, him included
	var r := Rect2(c.x - 250, size.y * .20, 500, size.y * .48); UI.slab(self, r, Color(.02, .04, .09, .93), 12); _txt(Vector2(c.x, r.position.y + 40), msg, 23, mc, null, true); var l := RIVALS.map(func(q): return [q[0], int(q[1] * {pin = 1.4, whack = 1.1, drive = .7, wave = .7}[k])]); var b := int(G.s.get("hiscore", {}).get(k, 0)); if b > 0: l.append(["YOU", b])
	l.sort_custom(func(x, y): return x[1] > y[1]); var h := (r.size.y - 74) / l.size()
	for i in l.size(): var y := r.position.y + 74 + h * i; var q := CY if l[i][0] == "YOU" else CREAM; _txt(Vector2(r.position.x + 40, y), "%d" % (i + 1), 24, Color(q, .6)); _txt(Vector2(r.position.x + 90, y), l[i][0], 26, q); var w := UI.F_BOLD.get_string_size(str(l[i][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x; _txt(Vector2(r.end.x - 40 - w, y), str(l[i][1]), 26, q)
func sym(i: int, p: Vector2, r: float) -> void:
	match i:
		0: draw_arc(p + Vector2(-r * .1, -r * .9), r * .75, .5, 1.6, 12, Color("4c8a4f"), r * .10); draw_arc(p + Vector2(r * .8, -r * .3), r * .7, 2.6, 4.0, 12, Color("4c8a4f"), r * .10); for q in [Vector2(-.32, .32), Vector2(.36, .42)]: draw_circle(p + q * r, r * .42, Color("7d1c2a"), true, -1, true); draw_circle(p + q * r, r * .36, RED, true, -1, true); draw_circle(p + q * r + Vector2(-.12, -.12) * r, r * .09, CREAM, true, -1, true)
		1: draw_set_transform(p, -.45, Vector2(1.25, .85)); draw_circle(Vector2.ZERO, r * .66, Color("a67c12"), true, -1, true); draw_circle(Vector2.ZERO, r * .59, Color("f4d64e"), true, -1, true); draw_circle(Vector2(-r * .2, -r * .22), r * .14, Color("fff3b8"), true, -1, true); draw_set_transform(Vector2.ZERO)
		2: draw_colored_polygon(PackedVector2Array([p + Vector2(-.16, -.74) * r, p + Vector2(.16, -.74) * r, p + Vector2(.44, -.40) * r, p + Vector2(.50, .18) * r, p + Vector2(.74, .48) * r, p + Vector2(-.74, .48) * r, p + Vector2(-.50, .18) * r, p + Vector2(-.44, -.40) * r]), GOLD); draw_circle(p + Vector2(0, .62) * r, r * .17, Color("a67c12"), true, -1, true); draw_line(p + Vector2(-.24, -.4) * r, p + Vector2(-.30, .2) * r, Color("fff0b0"), r * .11)
		3: draw_colored_polygon(PackedVector2Array([p + Vector2(.40, 0) * r, p + Vector2(.92, -.42) * r, p + Vector2(.92, .42) * r]), Color("2f6f9c")); draw_set_transform(p + Vector2(-.12, 0) * r, 0.0, Vector2(1.4, .8)); draw_circle(Vector2.ZERO, r * .52, Color("2f6f9c"), true, -1, true); draw_circle(Vector2(0, r * .1), r * .40, Color("bcdbe8"), true, -1, true); draw_set_transform(Vector2.ZERO); draw_circle(p + Vector2(-.52, -.10) * r, r * .10, DK, true, -1, true); for q in 3: draw_line(p + Vector2(-.1 + q * .2, -.36) * r, p + Vector2(-.02 + q * .2, -.06) * r, DK, r * .06)
		4: UI.star(self, p, r * .92, Color("20507a")); UI.star(self, p, r * .74, CY)
		5: draw_colored_polygon(PackedVector2Array([p + Vector2(-.56, -.74) * r, p + Vector2(.60, -.74) * r, p + Vector2(.60, -.42) * r, p + Vector2(.06, .78) * r, p + Vector2(-.36, .78) * r, p + Vector2(.14, -.36) * r, p + Vector2(-.56, -.36) * r]), RED); draw_line(p + Vector2(-.46, -.62) * r, p + Vector2(.46, -.62) * r, Color("ffb0a4"), r * .08)
func _d_fruit(s: Vector2, c: Vector2) -> void:
	var h := minf(s.y * .50, 400.0); var y0 := s.y * .22; UI.slab(self, Rect2(c.x - 345, y0 - 14, 690, h + 28), GOLD, 10, Color(0, 0, 0, .5), Vector2(10, 12)); var g := h / 3.0
	for i in 3:
		var r := Rect2(c.x - 322 + i * 218, y0, 208, h); draw_rect(r, CREAM); var go: bool = roll[i] > 0.0; var off := fmod(t * 9.0, 1.0) if go else 0.0; var b := int(t * 9.0) if go else 0
		for q in range(-1, 4):
			var yy := r.position.y + g * (q + .5 + off) - (g if go else 0.0); if yy < r.position.y + g * .42 or yy > r.end.y - g * .42: continue
			var ix: int = posmod(stop[i] + q - 1 - b, 10); sym(STRIP[i][ix], Vector2(r.get_center().x, yy), g * .40)
		for q in 5: draw_rect(Rect2(r.position + Vector2(0, q * g * .10), Vector2(208, g * .10)), Color(DK, .42 - q * .08)); draw_rect(Rect2(r.position + Vector2(0, h - (q + 1) * g * .10), Vector2(208, g * .10)), Color(DK, .42 - q * .08))
	draw_rect(Rect2(c.x - 345, y0 + g, 690, g), Color(RED, .9), false, 5.0)
	if s.x > 1250.0: for i in 6: var y := y0 + 34 + i * h / 6.2; sym(5 - i, Vector2(c.x - 520, y), 25); _txt(Vector2(c.x - 480, y + 9), G.gbp(PAYS[5 - i] * COST.fruit), 24, CREAM)
func _d_pusher(s: Vector2, c: Vector2) -> void:
	var r := _tray(); UI.slab(self, r.grow(16), Color("7a2f6a"), 4, Color(0, 0, 0, .5), Vector2(10, 12)); draw_rect(r, Color("24345c")); var e := r.position.y + shelf() * r.size.y
	draw_rect(Rect2(r.position, Vector2(r.size.x, e - r.position.y)), Color("9fb0c4")); draw_rect(Rect2(r.position.x, e - 16, r.size.x, 16), Color("6d7f96")); for i in 7: UI.star(self, Vector2(r.position.x + (i + .5) * r.size.x / 7.0, r.position.y + (e - r.position.y) * .45), 15, Color("c7d3e0"))
	draw_rect(Rect2(r.position.x, r.end.y - 5, r.size.x, 5), GOLD); for q in [[r.position.x, .045], [r.end.x - r.size.x * .045, .045]]: draw_rect(Rect2(q[0], r.end.y - 34, r.size.x * q[1], 34), DK)
	var R0 := CR * r.size.x
	for q in coins:
		var p: Vector2 = r.position + q[0] * r.size - Vector2(0, q[1] * 60.0); var sq := Vector2(1.0, .80)
		draw_set_transform(p + Vector2(3, 6 + q[1] * 40), 0, sq); draw_circle(Vector2.ZERO, R0, Color(0, 0, 0, .28)); draw_set_transform(p + Vector2(0, 4), 0, sq); draw_circle(Vector2.ZERO, R0, Color("7c4a26")); draw_set_transform(p, 0, sq)
		match q[2]:
			"c": draw_circle(Vector2.ZERO, R0, Color("c98a4e"), true, -1, true); draw_arc(Vector2.ZERO, R0 * .78, 0, TAU, 20, Color("e8b27a"), 2.0, true); draw_circle(Vector2(-.1, 0) * R0, R0 * .30, Color("a96c38"))
			"note": draw_rect(Rect2(-R0 * 1.4, -R0 * .8, R0 * 2.8, R0 * 1.6), Color("4f9c8c")); draw_rect(Rect2(-R0 * 1.2, -R0 * .6, R0 * 2.4, R0 * 1.2), Color("a9dccb"), false, 2.0); _txt(Vector2(-R0 * .5, R0 * .4), "5", int(R0 * 1.3), DK)
			"ring": draw_circle(Vector2.ZERO, R0 * 1.1, CY); UI.star(self, Vector2.ZERO, R0 * .8, CREAM)
			"ticket": draw_rect(Rect2(-R0 * 1.3, -R0 * .7, R0 * 2.6, R0 * 1.4), RED); draw_rect(Rect2(-R0 * 1.0, -R0 * .45, R0 * 2.0, R0 * .9), CREAM, false, 2.0)
	draw_set_transform(Vector2.ZERO); draw_colored_polygon(PackedVector2Array([r.position, r.position + Vector2(r.size.x * .22, 0), r.position + Vector2(r.size.x * .06, r.size.y), r.position + Vector2(0, r.size.y)]), Color(1, 1, 1, .06))
func _toy(w: String, p: Vector2, r: float, a: float) -> void:
	draw_set_transform(p, a); var col: Color = {gull = CREAM, crab = RED, bear = Color("b07a4a"), fish = Color("5fa3c4"), box = Color("d8b26a")}[w]; var ed := col.darkened(.45)
	if w == "box": draw_rect(Rect2(-r * .8, -r * .7, r * 1.6, r * 1.4), ed); draw_rect(Rect2(-r * .72, -r * .62, r * 1.44, r * 1.24), col); draw_rect(Rect2(-r * .1, -r * .62, r * .2, r * 1.24), RED); draw_set_transform(Vector2.ZERO); return
	if w == "bear": for q in [-.55, .55]: draw_circle(Vector2(q, -.62) * r, r * .30, ed, true, -1, true); draw_circle(Vector2(q, -.62) * r, r * .22, col, true, -1, true)
	if w == "crab": for q in [-1.0, 1.0]: draw_line(Vector2(q * .5, -.2) * r, Vector2(q * .95, -.65) * r, ed, r * .2); draw_circle(Vector2(q * .98, -.75) * r, r * .27, col, true, -1, true); draw_line(Vector2(q * .5, .4) * r, Vector2(q, .75) * r, ed, r * .15)
	if w == "fish": draw_colored_polygon(PackedVector2Array([Vector2(.5, 0) * r, Vector2(1.1, -.5) * r, Vector2(1.1, .5) * r]), ed)
	draw_circle(Vector2.ZERO, r * .82, ed, true, -1, true); draw_circle(Vector2.ZERO, r * .73, col, true, -1, true); draw_circle(Vector2(-.22, -.28) * r, r * .20, col.lightened(.35), true, -1, true)
	for q in [-.26, .26]: draw_circle(Vector2(q, -.10) * r, r * .10, DK, true, -1, true)
	if w == "gull": draw_colored_polygon(PackedVector2Array([Vector2(-.16, .08) * r, Vector2(.16, .08) * r, Vector2(0, .40) * r]), Color("f0a23c"))
	else: draw_arc(Vector2(0, .10) * r, r * .22, .3, PI - .3, 10, DK, 3.0)
	draw_set_transform(Vector2.ZERO)
func _d_claw(_s: Vector2, _c: Vector2) -> void:
	var r := _tray(); UI.slab(self, r.grow(16), Color("8a4fa8"), 4, Color(0, 0, 0, .5), Vector2(10, 12)); draw_rect(r, Color("2b2a55")); var fl0 := func(x: float, z: float) -> Vector2: var w := lerpf(.80, 1.0, z); return Vector2(r.get_center().x + (x - .5) * r.size.x * w, r.position.y + r.size.y * lerpf(.50, .93, z))
	draw_colored_polygon(PackedVector2Array([fl0.call(0, 0), fl0.call(1, 0), fl0.call(1, 1), fl0.call(0, 1)]), Color("4a4a86")); draw_colored_polygon(PackedVector2Array([fl0.call(0, .78), fl0.call(.15, .78), fl0.call(.15, 1), fl0.call(0, 1)]), DK)
	var l := range(toys.size()); l.sort_custom(func(a, b): return toys[a][0].y < toys[b][0].y); var top := r.position.y + 26.0; var g: Vector2 = fl0.call(cx, cz); var hy_ := lerpf(top + r.size.y * .16, g.y - 34.0, drop)
	for i in l: if i != grip: var q: Array = toys[i]; var p: Vector2 = fl0.call(q[0].x, q[0].y); draw_set_transform(p + Vector2(0, 6), 0, Vector2(1, .4)); draw_circle(Vector2.ZERO, 38, Color(0, 0, 0, .3)); _toy(q[1], p - Vector2(0, 24), lerpf(32, 42, q[0].y), q[2])
	draw_set_transform(g, 0, Vector2(1, .4)); draw_circle(Vector2.ZERO, 26, Color(0, 0, 0, .35)); draw_set_transform(Vector2.ZERO)
	draw_line(Vector2(r.position.x, top), Vector2(r.end.x, top), Color("8d97a3"), 8); draw_rect(Rect2(g.x - 28, top - 12, 56, 24), Color("c9d2da")); draw_line(Vector2(g.x, top), Vector2(g.x, hy_), Color("c9d2da"), 5); draw_circle(Vector2(g.x, hy_), 15, Color("e6ecf0"), true, -1, true)
	var op := .42 if ph < 6 else .12; for q in [-1.0, 0.0, 1.0]: var a := Vector2(g.x + q * 26 * (op + .5), hy_ + 24); draw_line(Vector2(g.x, hy_ + 6), a, Color("aeb9c3"), 6); draw_line(a, Vector2(g.x + q * 34 * op, hy_ + 52), Color("e6ecf0"), 6)
	if grip >= 0: _toy(toys[grip][1], Vector2(g.x, hy_ + 62), 38, 0.0)
	draw_colored_polygon(PackedVector2Array([r.position, r.position + Vector2(r.size.x * .25, 0), r.position + Vector2(r.size.x * .08, r.size.y), r.position + Vector2(0, r.size.y)]), Color(1, 1, 1, .07))
	if on: _txt(Vector2(r.get_center().x, r.end.y + 52), ["Hold: across", "Let go to stop", "Hold: back", "Let go to stop", "", "", ""][ph], 24, CREAM, null, true)
func _d_whack(_s: Vector2, _c: Vector2) -> void:
	if not on: return
	var a := _hole(0); var z := _hole(11); UI.slab(self, Rect2(a, z - a).grow(110), Color("d9b77a"), 6, Color(0, 0, 0, .5), Vector2(10, 12))
	for i in 12: var p := _hole(i); draw_set_transform(p + Vector2(0, 34), 0, Vector2(1, .42)); draw_circle(Vector2.ZERO, 74, Color("a07f48"), true, -1, true); draw_circle(Vector2(0, 5), 64, Color("3d2f22"), true, -1, true)
	draw_set_transform(Vector2.ZERO)
	for q in up:
		var rise := clampf(minf(q.t * 7.0, (q.life - q.t) * 7.0), 0.0, 1.0) * (.4 if q.hit > 0.0 else 1.0); var p := _hole(q.i) + Vector2(0, 26 - 34 * rise); _toy("crab", p, 48.0 * maxf(.2, rise), 0.0)
		if q.bad: for e in [-1.0, 1.0]: draw_line(p + Vector2(e * 8, -34 * rise), p + Vector2(e * 34, -86 * rise), Color("5a1420"), 4)
		if q.bad: draw_circle(p, 34 * rise, Color("4a6fb8"), true, -1, true)
		if q.hit > 0.0: UI.star(self, p - Vector2(0, 40), 40, GOLD, t * 6.0, 8, .5)
func _d_drive(s: Vector2, _c: Vector2) -> void:
	if not on: return
	var r := Rect2(s.x * .16, s.y * .20, s.x * .68, s.y * .72); draw_rect(r, Color("0a1030")); var hz := r.position.y + r.size.y * .32; var vx := r.get_center().x + sin(dist * .35) * r.size.x * .10; draw_circle(Vector2(r.end.x - 120, r.position.y + 62), 34, CREAM, true, -1, true)
	for i in 8: draw_rect(Rect2(r.position.x + i * r.size.x / 8.0, hz - 14 - (i * 37 % 30), r.size.x / 8.0 - 6, 60), Color("141d49")); draw_rect(Rect2(r.position.x + i * r.size.x / 8.0 + 14, hz - 6 - (i * 37 % 20), 8, 8), GOLD)
	draw_rect(Rect2(r.position.x, hz, r.size.x, r.end.y - hz), Color("123a4a")); var at := func(l: float, z: float) -> Vector2: var u := z * z; return Vector2(lerpf(vx, r.get_center().x, u) + (l - 1.0) * lerpf(9, r.size.x * .20, u), lerpf(hz, r.end.y, u))
	draw_colored_polygon(PackedVector2Array([at.call(-.6, 0), at.call(2.6, 0), at.call(2.6, 1), at.call(-.6, 1)]), Color("2a3046"))
	for i in 9: var z := fmod(i / 9.0 + dist * .52, 1.0); var z2 := minf(1.0, z + .045); for l in [.5, 1.5]: draw_colored_polygon(PackedVector2Array([at.call(l - .03, z), at.call(l + .03, z), at.call(l + .03, z2), at.call(l - .03, z2)]), CREAM)
	var l2 := cars.duplicate(); l2.sort_custom(func(a, b): return a[1] < b[1]); for q in l2: if q[1] < 1.0: _car(at.call(q[0], q[1]), r.size.x * .125 * q[1] * q[1] + 5, [RED, GOLD, Color("5fa3c4"), Color("8fae98"), CREAM][q[2]], true)
	_car(at.call(lx, .92), r.size.x * .125, CY, true)
func _car(p: Vector2, w: float, c: Color, on_: bool) -> void:
	draw_rect(Rect2(p.x - w * .5, p.y - w * .16, w, w * .16), DK); draw_colored_polygon(PackedVector2Array([p + Vector2(-.52, -.10) * w, p + Vector2(-.50, -.42) * w, p + Vector2(.50, -.42) * w, p + Vector2(.52, -.10) * w]), c); draw_colored_polygon(PackedVector2Array([p + Vector2(-.42, -.42) * w, p + Vector2(-.30, -.70) * w, p + Vector2(.30, -.70) * w, p + Vector2(.42, -.42) * w]), c.darkened(.25)); draw_colored_polygon(PackedVector2Array([p + Vector2(-.34, -.44) * w, p + Vector2(-.26, -.64) * w, p + Vector2(.26, -.64) * w, p + Vector2(.34, -.44) * w]), Color("1c2a44"))
	for q in [-.38, .38]: draw_circle(p + Vector2(q, -.28) * w, w * .07, Color("ffefb0") if not on_ else Color("ff6a5a"), true, -1, true)
func _d_wave(s: Vector2, _c: Vector2) -> void:
	if not on: return
	var r := Rect2(s.x * .10, s.y * .22, s.x * .80, s.y * .64); draw_rect(r, Color("8fc3d8")); draw_rect(Rect2(r.position.x, r.position.y + r.size.y * .42, r.size.x, r.size.y * .3), Color("2f7fa0")); var gy := r.position.y + r.size.y * .76
	for i in 12: var x := r.position.x + fposmod(i * r.size.x / 11.0 - dist * 60.0, r.size.x); draw_arc(Vector2(x, r.position.y + r.size.y * .50 + (i % 3) * 22), 18, PI, TAU, 10, Color("d9eef2"), 3.0)
	draw_rect(Rect2(r.position.x, gy, r.size.x, r.end.y - gy), Color("c9b48c")); for i in 10: var x := r.position.x + fposmod(i * r.size.x / 10.0 - dist * .55 * r.size.x, r.size.x); draw_line(Vector2(x, gy), Vector2(x, r.end.y), Color("8f7a56"), 3)
	draw_line(Vector2(r.position.x, gy), Vector2(r.end.x, gy), Color("f0e2bd"), 6)
	for q in cars:
		var p := Vector2(r.position.x + q[0] * r.size.x, gy); if q[0] > 1.0 or q[0] < 0.0: continue
		match q[1]:
			0: for a in 3: draw_arc(p + Vector2(-18 + a * 18, -8), 26, PI, TAU, 12, Color("e9f6f8"), 12.0)
			1: _toy("crab", p - Vector2(0, 24), 28, 0.0)
			2: draw_rect(Rect2(p.x - 16, p.y - r.size.y * .15, 32, r.size.y * .15), DK); draw_rect(Rect2(p.x - 12, p.y - r.size.y * .14, 24, r.size.y * .10), RED)
	var h := Vector2(r.position.x + .22 * r.size.x, gy - hy * r.size.y); var g := sin(dist * 22.0) if hy <= 0.0 else .8; draw_line(h + Vector2(0, -34), h + Vector2(16 * g, -4), DK, 11); draw_line(h + Vector2(0, -34), h + Vector2(-16 * g, -4), DK, 11); draw_line(h + Vector2(0, -34), h + Vector2(4, -68), Color("24304f"), 20); draw_line(h + Vector2(3, -62), h + Vector2(-15 * g, -40), Color("24304f"), 8); draw_circle(h + Vector2(6, -84), 15, Color("f2cfae"), true, -1, true); draw_colored_polygon(PackedVector2Array([h + Vector2(-13, -80), h + Vector2(-20, -98), h + Vector2(4, -104), h + Vector2(23, -94), h + Vector2(18, -88)]), Color("2c3c66"))
func _pr() -> Rect2: var h := size.y * .80; var w := h * .66; return Rect2(size.x * .5 - w * .5, size.y * .17, w, h)
func _d_pin(_s: Vector2, _c: Vector2) -> void:
	if not on: return
	var r := _pr(); var at := func(p: Vector2) -> Vector2: return r.position + p * r.size
	UI.slab(self, r.grow(14), GOLD, 0, Color(0, 0, 0, .5), Vector2(10, 12)); draw_rect(r, Color("142a55")); draw_colored_polygon(PackedVector2Array([at.call(Vector2(0, .56)), at.call(Vector2(.86, .50)), at.call(Vector2(.86, 1)), at.call(Vector2(0, 1))]), Color("1d4468"))
	for i in 5: draw_arc(at.call(Vector2(.43, .66)), 30 + i * 22, PI, TAU, 24, Color(CY, .16), 4.0)
	for w in WALL: draw_line(at.call(w[0]), at.call(w[1]), Color("c9d2da"), 9, true)
	for i in 5: var p: Vector2 = at.call(BUMP[i]); var q := r.size.x * .054; draw_circle(p + Vector2(0, 5), q * 1.12, Color(0, 0, 0, .35)); draw_circle(p, q * 1.10, CREAM, true, -1, true); draw_circle(p, q * .86, (RED if i < 3 else CY).lerp(Color.WHITE, lit[i]), true, -1, true); UI.star(self, p, q * .52, CREAM)
	for i in 2: var f := _flip(i); draw_line(at.call(f[0]), at.call(f[1]), RED, 17, true); draw_circle(at.call(f[0]), 11, CREAM, true, -1, true)
	var b: Vector2 = at.call(ball); draw_circle(b, r.size.x * .023, Color("8d99a5"), true, -1, true); draw_circle(b - Vector2(2, 3), r.size.x * .012, Color.WHITE, true, -1, true); for i in balls - 1: draw_circle(r.end + Vector2(36, -24 - i * 30), 11, Color("c9d2da"), true, -1, true)
# ------------------------------------------------------------ prizes
const PRIZE := [["cards", "Pack of trading cards", 60], ["coins", "Box of old coins", 160], ["headphones", "Headphones", 260], ["speaker", "Speaker", 420], ["camera", "Camera", 900]]
static func desk() -> void:
	while true:
		var n := int(G.s.get("tix", 0)); var it := []; for p in PRIZE: it.append({t = (p[1] as String).to_upper(), right = "%d TICKETS" % p[2], off = n < p[2]})
		var i := await UI.menu("Prize desk", it, {sub = "You have %d tickets" % n, hue = UI.CORAL}); if i < 0 or i >= PRIZE.size() or n < PRIZE[i][2]: return
		G.s.tix = n - int(PRIZE[i][2])
		if PRIZE[i][0] == "cards": await Album.unwrap(Cards.pack())
		else: Goods.take(PRIZE[i][0], 1); UI.toast("%s. All yours." % PRIZE[i][1], UI.TEAL)
