class_name Reels
extends Fruity
## The second lot of machines, and what each one does when it goes off: a duel, a tomb, three pigs, a sweet shop, Marge, and a pub crawl.
var spots := {}; var fat := {coinr = 0, coinb = 0, coing = 0}; var popt := {}; var du := {}; var pick := ""; var ask_ := {}; var trip_ := {}; var anim := {}; var hv := {}; var walk := {}
const TRAY := 96.0; var tall := 5.0
const PINK := Color("ff8ad0"); const PIGN := {coinr = ["pigr", "THE PINK ONE", "COINS DOUBLE"], coinb = ["pigb", "THE BLUE ONE", "FOUR GOES, NOT THREE"], coing = ["pigg", "THE GREEN ONE", "GATHERS THE LOT"]}

func _load(k: String) -> void:
	super._load(k); spots = {}; popt = {}; du = {}; pick = ""; ask_ = {}; trip_ = {}; anim = {}; hv = {}; walk = {}
	if k == "pigs": var o: Dictionary = G.s.flags.get("pigs", {}); for q in fat: fat[q] = int(o.get(q, 0))
	if k == "rock": while not s.groups(grid).is_empty(): grid = s.fresh()
func _well() -> Rect2:
	match id:
		"pigs": return Rect2(100, 196, 1080, 498)
		"rock": return Rect2(290, 62, 700, 632)
	return super._well()
func _rules() -> Array: return {
	fryup = ["Three or more side by side from the left, on any row. The reels change depth every go. What wins gets eaten, and more drops in.", "The sauce is wild. Domes all lift on the same thing. Four bells: free spins, where every plate cleared adds one to the multiplier and it never goes cold."],
	binday = ["Three or more side by side from the left, on any row: 720 ways. A wheelie bin is wild and fills its whole reel.", "Three lorries start free spins. Every time you win, all five reels get one taller, up to seven deep: 16,807 ways. They stay that way."],
	noon = ["Twenty lines, left to right. Badges are wild, and every badge multiplies its line by the number on it. Two on a line add up.", "Now and then two of the regulars draw: the winner's number takes the whole reel. Three suns start free spins, where every badge that lands stays put."],
	barry = ["Ten lines, left to right. The book is wild, and three of them anywhere open the tomb.", "One thing is chosen before the free spins. When it lands on three reels or more it fills them, and pays on every line. Three more books: ten more spins."],
	pigs = ["Twenty lines, left to right. The vault is wild. Coloured coins go in the pig that matches, and one day he bursts.", "Then coins stick and the rest spin again, three goes, back to three when one lands. Pink doubles, blue gives four goes, green gathers. Fill it for %d times your stake." % s.m.get("grand", 1000)],
	rock = ["Five or more of a kind touching. They burst, and more fall in.", "Every burst leaves a sticky patch. Burst on it again and it's worth x2, then x4, all the way to x128. Three flosses start free spins, and the patches stay."],
	marge = ["Ten lines, left to right. Three pelicans and you're off in the boat. Pick a tackle box first.", "Every Marge that lands takes every fish on the screen. Every fourth Marge: five more casts, and the small fry are thrown back for bigger ones."],
	orders = ["Twenty lines, left to right. The pint is wild. The dog, the barmaid and the darts team may interfere.", "Three bells and it's a crawl. Pick a door at every pub: each one's worth more than the last, until one's barred you. You keep what you've got."]}.get(id, ["", ""])
func _vid_spin() -> void:
	if not Slot.NEW.has(id): await super._vid_spin(); return
	msg = ["GOOD LUCK", "ROUND THEY GO", "HERE WE GO", ""].pick_random(); spots = {}; await _roll(s.fresh()); if gone: return
	match id:
		"fryup": await _fryup()
		"binday": await _binday()
		"noon": await _noon()
		"barry": await _barry()
		"pigs": await _pigs()
		"rock": await _rock()
		"marge": await _marge()
		"orders": await _orders()
	fs = {}; if gone: return
	await _cheer()
func _n(k: String) -> int: return s.count(grid, k)
## Wait for him to choose one of these. Gets bored after a bit, and so does auto
func _ask(rects: Array, t := 7.0) -> int:
	ask_ = {r = rects, i = -1}; skip = false; var e := clock + (.5 if auto_ > 0 else t)
	while ask_.i < 0 and clock < e and not skip and not gone: await get_tree().process_frame
	var i: int = ask_.i if ask_.i >= 0 else s.R.randi() % rects.size(); ask_ = {}; skip = false; Au.play("ok"); return i
func _touch(q: Vector2) -> void:
	if ask_.has("r"):
		for i in ask_.r.size(): if (ask_.r[i] as Rect2).grow(8).has_point(q): ask_.i = i
		return
	super._touch(q)

# ------------------------------------------------------------ The Full English
func cell(c: int, r: float, n: int) -> Rect2:
	if n <= 1 or grid.is_empty() or not (s.m.has("tray") or s.m.has("shape")): return super.cell(c, r, n)
	var q := _well().grow(-10); var cw := q.size.x / grid.size()
	if s.m.has("shape"): var ch := q.size.y / tall; return Rect2(q.position.x + cw * c, q.get_center().y + (r - n * .5) * ch, cw, ch)
	var y0 := q.position.y + TRAY; var H := q.size.y - TRAY
	if c == 0 or c == 5: return Rect2(q.position.x + cw * c, y0 + H / n * r, cw, H / n)
	if r == 0.0: return Rect2(q.position.x + cw * c, q.position.y, cw, TRAY - 8.0)
	return Rect2(q.position.x + cw * c, y0 + H / (n - 1) * (r - 1.0), cw, H / (n - 1))
func _sym(c: Control, k: String, r: Rect2, m: Color, z: float) -> void:
	if not s.m.has("tray") or k == "": super._sym(c, k, r, m, z); return
	var h := minf(r.size.y * .97, r.size.x * .96); var w_ := minf(r.size.x * .92, h * 1.22) * z; h = minf(h, w_ * 1.25 / z) * z; Cab.sym(c, k, Rect2(r.get_center() - Vector2(w_, h) * .5, Vector2(w_, h)), m)
func _pop_(ws: Array) -> void: ## what won gets eaten
	anim.pop = {}; anim.pt = 0.0; for e in ws: for a in e.at: anim.pop[Vector2i(a[0], a[1])] = true
	Au.play("blip", 1.3, -6); cab.shake = .35
	while anim.pt < 1.0 and not gone: await get_tree().process_frame; anim.pt = minf(1.0, anim.pt + get_process_delta_time() / (.20 if not skip else .08))
	anim.erase("pop")
func _plates(hot: bool) -> void:
	if _n("cloche") > 0:
		Au.play("chime", .8); if not await W(.45): return
		anim.lid = 0.0; Au.play("whoosh", 1.3, -6); var was := []; for c in grid.size(): for r in grid[c].size(): if grid[c][r] == "cloche": was.append(Vector2i(c, r))
		anim.lids = was; s.lift(grid); while anim.lid < 1.0 and not gone: await get_tree().process_frame; anim.lid += get_process_delta_time() / .5
		anim.erase("lids"); if gone: return
	while not gone:
		var ws := s.wins(grid); if ws.is_empty(): return
		await _show(ws, fs.mult if hot else 1.0, .62); if gone or full(): return
		await _pop_(ws); if gone: return
		if hot: fs.mult += 1; anim.bump = clock; Au.play("beep", 1.0 + minf(fs.mult, 24) * .05)
		var t := s.clear_plates(grid, ws); won = []; grid = t[0]; fall = t[1]; fall_t = 0.0; Au.play("blip", .7, -8); if not await W(.42): return
func _fryup() -> void:
	var n := _n("ding"); await _plates(false); if n < 4 or gone or full(): return
	n = s.m.frees[mini(n, 6)]; won = []; await _shout("ORDER UP!", "%d FREE SPINS. IT NEVER GOES COLD" % n, GOLD, 2.4); fs = {left = n, all = n, mult = 1, on = true}
	while fs.left > 0 and not gone and not full():
		fs.left -= 1; await _roll(s.fresh(true), .8); if gone: return
		var d := _n("ding"); await _plates(true); if gone: return
		if d >= 3: var more := 5 if d == 3 else 10; fs.left += more; won = []; await _shout("SECONDS?", "+%d SPINS" % more, GOLD, 1.2)
		if not await W(.12): return
	won = []; await _shout("PLATE'S CLEAN", G.gbp(win), GOLD, 2.0)

# ------------------------------------------------------------ Bin Day
func _wheel_out() -> void: # a bin fills the reel it's on, bottom to top
	var g: Array = grid.duplicate(true); var l := s.bins(g); if l.is_empty(): return
	Au.play("wood", .7); anim.bins = l; anim.bt = 0.0; cab.shake = .5; while anim.bt < 1.0 and not gone: await get_tree().process_frame; anim.bt += get_process_delta_time() / .45
	anim.erase("bins"); grid = g
func _binday() -> void:
	s.grow = 0; await _wheel_out(); await _show(s.wins(grid)); var n := _n("lorry"); if n < 3 or gone or full(): return
	n = s.m.frees[mini(n, 5)]; won = []; await _shout("THEY'RE EARLY", "%d FREE SPINS. EVERY WIN GROWS" % n, GOLD, 2.4); fs = {left = n, all = n, mult = 1, on = true}
	while fs.left > 0 and not gone and not full():
		fs.left -= 1; await _roll(s.fresh(true), .8); if gone: return
		var l := _n("lorry"); await _wheel_out(); var ws := s.wins(grid); await _show(ws, 1.0, .8); if gone: return
		if not ws.is_empty() and s.grow < 4: s.grow += 1; Au.play("whoosh", .7, -4); anim.bump = clock
		if l >= 3: fs.left += 4; won = []; await _shout("ANOTHER LORRY", "+4 SPINS", GOLD, 1.2)
		if not await W(.12): return
	s.grow = 0; won = []; await _shout("ALL COLLECTED", G.gbp(win), GOLD, 2.0)
func _ways_n() -> int: # counts what's landed; what's still going round flickers
	var n := 1
	for c in grid.size(): n *= grid[c].size() if cs.is_empty() or cs[c].done else 2 + int(clock * 22.0 + c * 3.7) % 6
	return n
func _d_plates(c: Control) -> void: ## a reel of any depth, with the rack over the middle four
	var q := _well().grow(-10); var lit_ := {}; for e in won: for a in e.at: lit_[Vector2i(a[0], a[1])] = true
	if fs.has("on"): c.draw_rect(q.grow(6), Color("a8301c", .40))
	var a0 := cell(1, 0, 3); var a1 := cell(4, 0, 3); var rk := Rect2(a0.position, Vector2(a1.end.x - a0.position.x, a0.size.y)); c.draw_rect(rk.grow(4), Color("1c2440")); c.draw_rect(rk, Color("5a6a8c")); c.draw_rect(Rect2(rk.position, Vector2(rk.size.x, 12)), Color("aebcd4")); c.draw_rect(Rect2(rk.position + Vector2(0, rk.size.y - 12), Vector2(rk.size.x, 12)), Color("3a466a"))
	for i in 17: var x := rk.position.x + rk.size.x * i / 16.0; c.draw_line(Vector2(x, rk.position.y + 4), Vector2(x, rk.end.y - 4), Color("c8d4e6", .30), 4.0)
	for i in glow: if not cs.is_empty() and not cs[i].done: c.draw_rect(cell(i, 0, 1), Color(1.0, .82, .3, .16 + .12 * sin(clock * 14.0)))
	for i in grid.size():
		var n: int = grid[i].size(); var mid: bool = i in [1, 2, 3, 4]; var top_ := 1 if mid else 0; var rows_ := n - top_
		if not cs.is_empty() and not cs[i].done:
			var z: Dictionary = cs[i]; var x: float = z.t / z.T; var D := float(z.D); var e := x * 1.12 if x < .78 else lerpf(.8736, 1.0, 1.0 - pow(1.0 - (x - .78) / .22, 2.0)) + sin((x - .78) / .22 * PI) * .012; var d := D * (1.0 - e); var fast := clampf((1.0 - x) * 2.2, 0.0, 1.0)
			var no: int = old[i].size() - top_ if i < old.size() else rows_; var k0 := floori(d) - 1
			for k in range(k0, k0 + rows_ + 2):
				var y := float(k) - d; if y < -.98 or y > rows_ - .02: continue
				var sy: String = grid[i][k + top_] if k >= 0 and k < rows_ else (old[i][k - z.D + top_] if k >= z.D and k - z.D < no else _fill(i, k)); var b := cell(i, top_, n); var r := Rect2(b.position + Vector2(0, b.size.y * y), b.size); var al := clampf(minf(y + 1.0, rows_ - y), 0.0, 1.0)
				if fast > .1: for g in [-.30, .30]: _sym(c, sy, Rect2(r.position + Vector2(0, g * r.size.y * fast), r.size), Color(1, 1, 1, .30 * al), 1.0)
				_sym(c, sy, r, Color(1, 1, 1, al * lerpf(1.0, .62, fast)), 1.0)
			if mid: # the rack runs right to left
				var b := cell(i, 0, n); var dd := d * .6; var k1 := floori(dd)
				for k in [k1, k1 + 1]: var xx := float(k) - dd; var al := 1.0 - absf(xx); if al > .02: _sym(c, grid[i][0] if k == 0 else _fill(i, k + 50), Rect2(b.position + Vector2(xx * b.size.x, 0), b.size), Color(1, 1, 1, al), 1.0)
			continue
		for r in n:
			var v := Vector2i(i, r); var on: bool = lit_.has(v); var R := cell(i, r, n); var tr: bool = mid and r == 0
			if not tr: c.draw_rect(R.grow(-2.5), Color("22305a", .80) if (i + r) % 2 == 0 else Color("2c3c6c", .80))
			if fall_t < 1.0 and i < fall.size() and r < fall[i].size():
				var f := float(fall[i][r]) * (1.0 - fall_t * fall_t)
				if tr: R.position.x += f * R.size.x
				else: R.position.y -= f * R.size.y
				if R.position.y < q.position.y + TRAY - R.size.y * .5 and not tr or tr and R.position.x > rk.end.x - R.size.x * .5: continue
			if tr: c.draw_rect(R.grow_individual(-5, -14, -5, -14), Color("fff0d0", .16))
			var m := Color.WHITE if won.is_empty() or on else Color(.42, .44, .56); var z := 1.0 + (.07 * absf(sin(won_t * 6.0)) if on else 0.0)
			if anim.has("pop") and anim.pop.has(v):
				z = 1.0 + sin(anim.pt * PI) * .25 - anim.pt; m = Color.WHITE; if z < .06: continue
			elif on: c.draw_rect(R.grow(-3), Color(1.0, .85, .35, .28 + .14 * sin(won_t * 9.0))); c.draw_rect(R.grow(-4), GOLD, false, 4.0)
			_sym(c, grid[i][r], R, m, z)
			if anim.has("lids") and v in anim.lids: _sym(c, "cloche", Rect2(R.position - Vector2(0, anim.lid * R.size.y * .8), R.size), Color(1, 1, 1, 1.0 - anim.lid), 1.0)
	var bump := maxf(0.0, 1.0 - (clock - float(anim.get("bump", -9.0))) * 3.0)
	for e: Array in [[0, "WAYS", _comma(_ways_n()), CREAM], [5, "PLATES" if fs.has("on") else "TODAY'S", "x%d" % fs.mult if fs.has("on") else "SPECIAL", GOLD]]: # chalked up in the corners
		var b := cell(1, 0, 3); var r := Rect2(cell(e[0], 0, 1).position.x, b.position.y, b.size.x, b.size.y).grow(-3); c.draw_rect(r.grow(3), Color("8a5a2c")); c.draw_rect(r, Color("1c3a34")); T(c, e[1], Vector2(r.get_center().x, r.position.y + 26), 22, Color("bfe0d0"), true, 0, UI.F_BOLD); T(c, e[2], Vector2(r.get_center().x, r.end.y - 14), int(44 * (1.0 + (bump * .5 if e[0] == 5 else 0.0))), e[3], true, 6, null, r.size.x - 14.0)
func _comma(n: int) -> String: var t := str(n); return t if n < 1000 else t.substr(0, t.length() - 3) + "," + t.substr(t.length() - 3)

# ------------------------------------------------------------ High Noon at Wyke
func _noon() -> void:
	vals = s.stars(grid); var d := s.duel(grid, vals)
	if not d.is_empty(): await _duel(d); if gone: return
	await _show(s.wins(grid, vals)); var n := _n("highnoon"); if n < 3 or gone or full(): return
	n = s.m.frees[mini(n, 5)]; won = []; await _shout("HIGH NOON", "%d FREE SPINS. BADGES STAY" % n, GOLD, 2.4); fs = {left = n, all = n, mult = 1, stuck = {}, on = true}
	while fs.left > 0 and not gone and not full():
		fs.left -= 1; var g := s.fresh(true); for v: Vector2i in fs.stuck: g[v.x][v.y] = "lawstar"
		await _roll(g, .8); if gone: return
		var nw := s.posse(grid, fs.stuck); vals = fs.stuck.duplicate(); if not nw.is_empty(): Au.play("good"); cab.shake = .6; if not await W(.35): return
		await _show(s.wins(grid, vals), 1.0, .8)
		if _n("highnoon") >= 3: fs.left += 4; await _shout("SUN'S STILL UP", "+4 SPINS", GOLD, 1.2)
		if not await W(.12): return
	won = []; await _shout("SADDLE UP", G.gbp(win), GOLD, 2.0)
func _duel(d: Dictionary) -> void: ## ten paces, turn, and one of them doesn't get up
	won = []; du = d.duplicate(); du.t = 0.0; mode = "duel"; Au.play("chime", .6, -4); var said := false; skip = false
	while du.t < 3.7 and not gone:
		await get_tree().process_frame; du.t += get_process_delta_time() * (2.5 if skip else 1.0)
		if du.t > 2.0 and not said: said = true; Au.play("shot", 1.0, -3); cab.shake = 1.4; cab.win_lit = 1.0
	skip = false; mode = ""; var x: int = d.b if d.w else d.a; for r in 3: grid[d.c][r] = "lawstar"; vals[Vector2i(d.c, r)] = x; Au.play("chime", 1.0 + r * .3); if not await W(.12): return
	du = {}
func _d_duel(c: Control) -> void:
	var t: float = du.t; var k := clampf(t * 3.0, 0.0, 1.0); c.draw_rect(Rect2(0, 0, FW, 700), Color("1a0610", .82 * k)); var shot := t > 2.0; var f := clampf((t - 2.0) * 2.4, 0.0, 1.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(700 * k, 0), Vector2(580 * k, 700), Vector2(0, 700)]), Color("7a1c1c")); c.draw_colored_polygon(PackedVector2Array([Vector2(1280, 0), Vector2(1280 - 580 * k, 0), Vector2(1280 - 700 * k, 700), Vector2(1280, 700)]), Color("1c4a7a"))
	for i in 2:
		var lost: bool = shot and i != du.w; var o := Vector2(290 if i == 0 else 990, 330) + Vector2((-1 if i == 0 else 1) * (1.0 - k) * 500.0, 0); if shot and not lost: o.y -= sin(f * PI) * 26.0
		var z := 330.0; c.draw_set_transform(o + Vector2((-60 if i == 0 else 60) * f if lost else 0.0, 180.0 * f * f if lost else 0.0), (-1.1 if i == 0 else 1.1) * f if lost else 0.0); Cab.sym(c, "gunman" if i == 0 else "cowgirl", Rect2(-z * .5, -z * .5, z, z), Color(.4, .4, .5, 1.0 - f * .6) if lost else Color.WHITE); c.draw_set_transform(Vector2.ZERO)
		var spin := t < 1.1; var n: int = [2, 3, 5, 8, 10, 15, 25, 50][int(clock * 18.0 + i * 3) % 8] if spin else (du.a if i == 0 else du.b); T(c, "x%d" % n, Vector2(o.x, 636), 150 if not lost else 96, (GOLD if not lost else Color(CREAM, .35)), true, 24)
	if not shot: T(c, ["", "STEADY", "STEADY"][mini(2, int(t * 1.4))], Vector2(640, 90), 70, CREAM, true, 16)
	elif t < 2.7: var z := 1.0 + (t - 2.0) * .6; for i in 12: var a := TAU * i / 12.0; c.draw_colored_polygon(PackedVector2Array([Vector2(640, 340), Vector2(640, 340) + Vector2.from_angle(a) * 520.0 * z, Vector2(640, 340) + Vector2.from_angle(a + .22) * 520.0 * z]), Color(1, .95, .6, .55 * (1.0 - f)))
	if shot: T(c, "DRAW!", Vector2(640, 160), 170, COR, true, 34)

# ------------------------------------------------------------ The Book of Barry
func _barry() -> void:
	await _show(s.wins(grid)); var n := _n("book"); if n < 3 or gone: return
	await _books(n); if gone or full(): return
	var left: int = s.m.frees[mini(n, 5)]; won = []; pick = s.chosen(); anim = {t = 0.0, k = "lt"}; mode = "choose"; Au.play("open"); skip = false; var last := -1
	while anim.t < 3.0 and not gone:
		await get_tree().process_frame; anim.t += get_process_delta_time() * (3.0 if skip else 1.0); var i := int(26.0 * (1.0 - pow(1.0 - minf(anim.t / 2.4, 1.0), 2.4))); if i != last: last = i; anim.k = s.m.pays.keys()[i % s.m.pays.size()] if i < 26 else pick; Au.play("tick" if i < 26 else "good", 1.2)
	mode = ""; anim = {}; if gone: return
	await _shout("THE TOMB OPENS", "%d FREE SPINS" % left, GOLD, 1.8); fs = {left = left, all = left, mult = 1, on = true}
	while fs.left > 0 and not gone and not full():
		fs.left -= 1; await _roll(s.fresh(true), .8); if gone: return
		await _show(s.wins(grid), 1.0, .7); var o := s.spread(grid, pick); var n2 := _n("book")
		if not o.is_empty() and not gone and not full():
			won = []; for c in o.reels:
				for r in 3: grid[c][r] = pick
				anim = {c = c, t = 0.0}; Au.play("wood", .8 + .1 * c); cab.shake = .5; if not await W(.24): return
			anim = {}; await _show([{s = pick, n = o.reels.size(), x = o.x, at = o.at, line = -1}], 1.0, 1.3)
		if n2 >= 3 and not gone: await _books(n2); fs.left += 10; await _shout("ANOTHER CHAMBER", "+10 SPINS", GOLD, 1.3)
		if not await W(.12): return
	won = []; await _shout("BACK TO THE BOWLS CLUB", G.gbp(win), GOLD, 2.0); pick = ""
func _books(n: int) -> void:
	var at := []
	for c in 5: for r in 3: if grid[c][r] == "book": at.append([c, r])
	await _show([{s = "book", n = n, x = s.books(n), at = at, line = -1}], 1.0, 1.2)
func _d_choose(c: Control) -> void:
	c.draw_rect(Rect2(0, 0, FW, 700), Color("120a04", .86)); var k := clampf(anim.t * 3.0, 0.0, 1.0); var o := Vector2(640, 370); var w_ := 420.0 * k
	c.draw_rect(Rect2(o.x - w_ - 16, 120, w_ * 2 + 32, 520), Color("6a1420")); for i in 2: c.draw_rect(Rect2(o.x - w_ if i == 0 else o.x + 6, 136, w_ - 6, 488), Color("fff3d0") if i == 0 else Color("f4e2b4"))
	if k < 1.0: return
	for i in 9: c.draw_rect(Rect2(270, 210 + i * 42, 260 - (i % 3) * 40, 9), Color("8a5a28", .55))
	T(c, "AND IT WAS WRITTEN", Vector2(425, 184), 34, Color("8a4a1c"), true, 0); var done: bool = anim.k == pick and anim.t > 2.3; var z := 300.0 * (1.12 + .06 * sin(clock * 9.0) if done else 1.0); if done: c.draw_circle(Vector2(850, 370), 190, Color(GOLD, .35), true, -1, true)
	Cab.sym(c, anim.k, Rect2(Vector2(850, 370) - Vector2.ONE * z * .5, Vector2.ONE * z)); T(c, "THIS ONE FILLS THE REELS" if done else "", Vector2(850, 596), 34, Color("8a1c28"), true, 0, null, 380.0)

# ------------------------------------------------------------ Bank Holiday
func _pig_at(k: String) -> Vector2: return Vector2(250 + Slot.PIGS.find(k) * 180, 112)
func _pigs() -> void:
	var fed := false
	for c in 5: for r in 3:
		var k: String = grid[c][r]; if k in Slot.PIGS: fed = true; fly.append({a = cell(c, r, 3).get_center(), b = _pig_at(k), t = 0.0, tx = "", k = k}); _later(.45, func(): fat[k] = mini(int(fat[k]) + 1, 24); popt[k] = clock; Au.play("chime", 1.5 + .05 * fat[k], -8))
	if fed: await W(.6)
	await _show(s.wins(grid)); G.s.flags.pigs = fat.duplicate(); if gone: return
	var b := s.bang(grid); if b.is_empty() or full(): return
	won = []; for k in b:
		anim = {pig = k, t = 0.0}; Au.play("beep", .7); if not await W(.7): return
		Au.play("glass", 1.0, -3); cab.shake = 1.2; _coins(18); fat[k] = 0; anim = {}; await _shout(PIGN[k][1], PIGN[k][2], {coinr = COR, coinb = Color("7fc0ff"), coing = Color("8aee8a")}[k], 1.6); if gone: return
	G.s.flags.pigs = fat.duplicate(); hv = s.vault_open(grid, b); for v: Vector2i in hv.at: grid[v.x][v.y] = "coin"; vals[v] = hv.at[v][0]
	fs = {left = hv.left, lock = true, mult = 1}; Au.play("open"); if not await W(.6): return
	while hv.left > 0 and hv.at.size() < 15 and not gone:
		msg = "%d %s LEFT" % [hv.left, "GOES" if hv.left > 1 else "GO"]; Au.play("whoosh", .9, -10); mode = "respin"; if not await W(.7): return
		mode = ""; var o := s.vault_go(hv); fs.left = hv.left
		for v: Vector2i in o.got: grid[v.x][v.y] = "coin"; vals[v] = hv.at[v][0]; Au.play("chime", 1.0 + vals.size() * .07, -3); cab.shake = .5; if not await W(.24): return
		if o.up != null: anim = {up = o.up}; vals[o.up] = hv.at[o.up][0]; Au.play("good", 1.2); if not await W(.6): return
		if o.all != null: anim = {up = o.all}; await _shout("GATHERS THE LOT", G.gbp(hv.at[o.all][0] * stake()), Color("8aee8a"), 1.3)
		anim = {}; if not await W(.2): return
	msg = ""; for v: Vector2i in hv.at: var x: float = snappedf(hv.at[v][0] * stake(), .01); win = snappedf(win + x, .01); fly.append({a = cell(v.x, v.y, 3).get_center(), b = Vector2(640, 752), t = 0.0, tx = G.gbp(x), k = "coin"}); Au.play("chime", 1.6, -9); if not await W(.11): return
	if hv.at.size() >= 15: win += float(s.m.grand) * stake(); await _shout("GRAND", G.gbp(s.m.grand * stake()), COR, 3.6)
	hv = {}; await W(.4)
func _d_pigs(c: Control) -> void:
	for k: String in Slot.PIGS:
		var o := _pig_at(k); var z := 146.0 + float(fat[k]) * 1.8 + 26.0 * maxf(0.0, 1.0 - (clock - float(popt.get(k, -9.0))) * 3.0); if anim.get("pig", "") == k: o += Vector2(sin(clock * 70.0), cos(clock * 57.0)) * 7.0; z += 40.0
		c.draw_set_transform(o + Vector2(0, 52), 0.0, Vector2(1, .22)); c.draw_circle(Vector2.ZERO, z * .46, Color(DKB, .35), true, -1, true); c.draw_set_transform(Vector2.ZERO); Cab.sym(c, PIGN[k][0], Rect2(o - Vector2(z, z * .96) * .5, Vector2(z, z * .92 + float(fat[k]))))
	var g := [["GRAND", float(s.m.grand), COR], ["MAJOR", 100.0, Color("ffb03c")], ["MINOR", 25.0, Color("8ab4ff")], ["MINI", 10.0, Color("8aee8a")]]; var n := 0
	for i in 4: var r := Rect2(742 + (i % 2) * 220, 22 + (i / 2) * 80, 210, 72); var col: Color = g[i][2]; c.draw_rect(r, DKB); c.draw_rect(r.grow(-4), col.darkened(.62)); c.draw_rect(r.grow(-2), col, false, 4.0); T(c, g[i][0], Vector2(r.get_center().x, r.position.y + 26), 21, col, true, 0); T(c, G.gbp(minf(g[i][1] * stake(), ven.jack if ven.jack > 0.0 else 1e9)), Vector2(r.get_center().x, r.position.y + 62), 38, CREAM, true, 6, null, 196.0)

# ------------------------------------------------------------ Rock Shop
func _rock() -> void:
	await _melt(); var n := _n("floss"); if gone or full() or n < 3: return
	n = s.m.frees[mini(n, 7)]; won = []; await _shout("SUGAR RUSH HOUR", "%d FREE SPINS. PATCHES STAY" % n, PINK, 2.4); spots = s.sticky(); fs = {left = n, all = n, mult = 1, on = true}; Au.play("blip")
	while fs.left > 0 and not gone and not full():
		fs.left -= 1; await _roll(s.fresh(true), .7); if gone: return
		if _n("floss") >= 3: fs.left += 5; await _shout("MORE FLOSS", "+5 SPINS", PINK, 1.2)
		await _melt(); if not await W(.12): return
	won = []; await _shout("ALL GONE", G.gbp(win), PINK, 2.0)
func _melt() -> void:
	while not gone and not full():
		var ws := s.groups(grid, spots); if ws.is_empty(): return
		await _show(ws, 1.0, .7); if gone: return
		for e in ws: if e.mult > 1: var p := Vector2.ZERO; for q in e.at: p += cell(q[0], q[1], 7).get_center() / e.at.size(); fly.append({a = p, b = p - Vector2(0, 70), t = 0.0, tx = "x%d" % e.mult, k = e.s}); cab.shake = minf(1.2, .2 + e.mult * .04)
		Slot.stick(spots, ws); var t := s.tumble(grid, ws); grid = t[0]; won = []; fall = t[1]; fall_t = 0.0; Au.play("blip", 1.1, -8); if not await W(.42): return
func _d_spots(c: Control) -> void:
	for v: Vector2i in spots:
		var r := cell(v.x, v.y, 7).grow(-4); var m := Slot.patch(spots, v); var k := clampf(log(maxi(1, m)) / log(128.0), 0.0, 1.0); var col := Color("ff9ad8").lerp(Color("ffd23c"), k) if m > 0 else Color("ffffff", .16); c.draw_rect(r, Color(col, .22 + .50 * k if m > 0 else .16)); c.draw_rect(r, Color(col, .9 if m > 0 else .35), false, 4.0 if m > 0 else 2.0)
func _d_spots2(c: Control) -> void: for v: Vector2i in spots: var m := Slot.patch(spots, v); if m > 1: var r := cell(v.x, v.y, 7); T(c, "x%d" % m, Vector2(r.end.x - 26, r.end.y - 10), 27, GOLD, true, 9)

# ------------------------------------------------------------ Catch of the Day
func _box_r(i: int) -> Rect2: return Rect2(190 + i * 310, 240, 280, 280)
func _marge() -> void:
	await _show(s.wins(grid)); var n := _n("pelican"); if n < 3 or gone or full(): return
	won = []; await _shout("GET IN THE BOAT", "PICK A TACKLE BOX", TEALY, 2.0); if gone: return
	mode = "boxes"; trip_ = s.trip(mini(n, 5)); anim = {}; var i := await _ask([_box_r(0), _box_r(1), _box_r(2)]); anim = {open = i, t = clock}; Au.play("good"); cab.shake = .4; if not await W(1.9): return
	mode = ""; anim = {}; fs = {left = trip_.left, all = trip_.left, mult = 1, on = true}
	while trip_.left > 0 and not gone and not full():
		var o := s.cast_(trip_); fs.left = trip_.left; var g: Array = o.g.duplicate(true); if o.hook >= 0: g[o.hook] = o.was
		for v: Vector2i in o.chum: g[v.x][v.y] = ["rod", "bucket", "lq", "lj"][(v.x + v.y) % 4]
		await _roll(g, .8); if gone: return
		for v: Vector2i in o.vals: if grid[v.x][v.y] == o.g[v.x][v.y]: vals[v] = o.vals[v]
		if o.hook >= 0: # she's not having that
			msg = "HANG ON"; anim = {hook = o.hook, t = 0.0}; Au.play("whoosh", .7); while anim.t < 1.3 and not gone: await get_tree().process_frame; anim.t += get_process_delta_time() * (2.0 if skip else 1.0); if anim.t > .75 and grid[o.hook] != o.g[o.hook]: grid[o.hook] = o.g[o.hook].duplicate(); Au.play("good"); cab.shake = .9
			anim = {}
		elif not o.chum.is_empty(): msg = "CHUM IN THE WATER"; for v: Vector2i in o.chum: grid[v.x][v.y] = o.g[v.x][v.y]; Au.play("blip", randf_range(1.2, 1.6)); cab.shake = .5; if not await W(.18): return
		if gone: return
		grid = o.g; vals = o.vals.duplicate(); await _show(s.wins(grid), 1.0, .7); if gone or full(): return
		won = []; for c in 5: for r in 3: if grid[c][r] == "marge":
			for v: Vector2i in vals:
				var x: float = snappedf(vals[v] * stake(), .01); fly.append({a = cell(v.x, v.y, 3).get_center(), b = cell(c, r, 3).get_center(), t = 0.0, tx = G.gbp(x), k = grid[v.x][v.y]}); win = snappedf(win + x, .01); Au.play("chime", randf_range(1.4, 2.4), -10); if not await W(.12): return
			if vals.size() > 0: cab.win_lit = 1.0; if not await W(.45): return
		var up: bool = s.land(trip_, o)[1]; if up: fs.left = trip_.left; await _shout("BIGGER FISH", "+5 CASTS", TEALY, 1.7)
		if not await W(.12): return
	won = []; await _shout("BACK IN TIME FOR TEA", G.gbp(win), TEALY, 2.0); trip_ = {}
func _d_boxes(c: Control) -> void:
	c.draw_rect(Rect2(0, 0, FW, 700), Color("041a34", .80)); T(c, "WHICH ONE?" if not anim.has("open") else "THAT'LL DO", Vector2(640, 160), 84, GOLD, true, 18)
	for i in 3:
		var r := _box_r(i); var me: bool = anim.get("open", -1) == i; r.position.y += sin(clock * 3.0 + i * 1.7) * 8.0; if me: r = r.grow(26.0)
		Cab.sym(c, "tackle", r, Color.WHITE if me or not anim.has("open") else Color(.3, .34, .45))
		if me: for q in trip_.mods.size(): T(c, Slot.TACKLE_T[trip_.mods[q]], Vector2(clampf(r.get_center().x, 300, 980), 600 + q * 62), 58, TEALY, true, 14)
func _d_creel(c: Control) -> void: ## how many she's had
	var n: int = trip_.sk; for i in 12: var y := 640.0 - i * 47.0; var o := Vector2(50, y); var big := i % 4 == 3; c.draw_circle(o, 24 if big else 18, DKB, true, -1, true); c.draw_circle(o, 20 if big else 14, GOLD if i < n else (Color("2a6a8a") if big else Color("1c3a58")), true, -1, true); if big: Cab.sym(c, ["cod", "fish", "whopper"][i / 4], Rect2(o - Vector2(26, 26), Vector2(52, 52)))
func _d_hook(c: Control) -> void:
	var r := cell(anim.hook, 0, 1); var k: float = anim.t; var y := lerpf(0.0, r.end.y - 60.0, smoothstep(0.0, .7, k)) if k < .75 else lerpf(r.end.y - 60.0, -80.0, smoothstep(.75, 1.3, k)); var x := r.get_center().x; c.draw_line(Vector2(x, 0), Vector2(x, y), DKB, 9.0, true); c.draw_line(Vector2(x, 0), Vector2(x, y), CREAM, 4.0, true); c.draw_arc(Vector2(x - 26, y), 26, 0, PI, 20, DKB, 18.0, true); c.draw_arc(Vector2(x - 26, y), 26, 0, PI, 20, Color("d8e0ea"), 9.0, true)

# ------------------------------------------------------------ Last Orders
const PUBS := ["THE SHIP", "THE BLACK DOG", "THE NOTHE", "THE ANCHOR", "THE GOLDEN COD", "THE LUGGER", "THE COVE", "THE RED LION", "THE HARBOUR", "THE KING'S HEAD"]
func _orders() -> void:
	var o := s.lark(grid)
	if not o.is_empty():
		match o.k:
			"dog": msg = "WHOSE DOG IS THAT?"; Au.play("bark", 1.0, -4); anim = {dog = -160.0}
			"pour": msg = "ON THE HOUSE"; anim = {pour = o.at.map(func(v): return v.x), t = 0.0}; Au.play("hiss", 1.0, -4)
			"dart": msg = "MIND YOUR HEADS"; anim = {}
		if o.k == "dart":
			for v: Vector2i in o.at: fly.append({a = Vector2(1300, 300), b = cell(v.x, v.y, 3).get_center(), t = .4, tx = "", k = "dart"}); _later(.28, func(): grid[v.x][v.y] = o.to; cab.shake = .4; Au.play("wood", 1.3, -8)); if not await W(.09): return
			if not await W(.5): return
		elif o.k == "pour":
			while anim.t < 1.1 and not gone: await get_tree().process_frame; anim.t += get_process_delta_time()
		else:
			while anim.dog < 1400.0 and not gone:
				await get_tree().process_frame; anim.dog += get_process_delta_time() * 950.0
				for v: Vector2i in o.at: if grid[v.x][v.y] != "pint" and cell(v.x, v.y, 3).get_center().x < anim.dog: grid[v.x][v.y] = "pint"; cab.shake = .4; Au.play("blip", 1.3, -6)
		anim = {}; grid = o.g; if gone: return
	await _show(s.wins(grid)); var n := _n("lastbell"); if n < 3 or gone or full(): return
	won = []; await _shout("LAST ORDERS", "TEN PUBS. ONE NIGHT", GOLD, 2.2); if gone: return
	mode = "crawl"; walk = {i = 0, k = s.crawl_k() * (n - 2), pt = 0.0, bad = -1}; var doors := range(3).map(func(i): return Rect2(330 + i * 220, 330, 180, 280)); if not await W(.9): return
	while walk.i < Slot.CRAWL.size() - 1 and not gone:
		var ok: bool = s.R.randf() < s.crawl_p(walk.i); walk.ask = true; var d := await _ask(doors, 5.0); walk.ask = false; if gone: return
		walk.door = d; walk.bad = d if not ok else -1; Au.play("wood", .8); if not await W(.45): return
		if not ok: Au.play("no"); cab.shake = 1.0; msg = "\"NOT TONIGHT, MATE.\""; if not await W(1.3): return
		if not ok: break
		walk.i += 1; walk.door = -1; Au.play("chime", 1.0 + walk.i * .12); cab.win_lit = .8; if Slot.CRAWL[walk.i] * walk.k * stake() >= _jack() and ven.jack > 0.0: break
		if not await W(.35): return
	var x := snappedf(Slot.CRAWL[walk.i] * walk.k * stake(), .01); win += x; await _shout("CHUCKING OUT TIME", G.gbp(x), GOLD, 2.2); mode = ""; walk = {}
func _d_crawl(c: Control) -> void:
	c.draw_rect(Rect2(0, 0, FW, 700), Color("0c0a1e", .97)); for i in 60: c.draw_circle(Vector2(fposmod(i * 197.3, 1280.0), fposmod(i * 91.7, 300.0)), 1.5 + i % 3, Color(1, 1, 1, .25 + .2 * sin(clock * 2.0 + i)))
	for i in 10:
		var p := Vector2(74 + i * 126, 168 + (i % 2) * 16); var at: bool = i == walk.i; var been: bool = i < walk.i; var r := Rect2(p - Vector2(54, 56), Vector2(108, 112)); c.draw_line(p + Vector2(0, 62), p + Vector2(126, 62) if i < 9 else p + Vector2(0, 62), Color("ffd98a", .5), 6.0, true)
		c.draw_rect(r.grow(5), GOLD if at else DKB); c.draw_rect(r, Color("7a2a1c") if at else (Color("4a2414") if been else Color("1c2440"))); c.draw_colored_polygon(PackedVector2Array([r.position + Vector2(-10, 0), r.position + Vector2(54, -34), r.position + Vector2(118, 0)]), Color("2a1c2c") if not at else Color("a83a20")); for q in 2: c.draw_rect(Rect2(r.position + Vector2(12 + q * 48, 12), Vector2(34, 28)), Color("ffd87a") if at or been else Color("3a4468"))
		T(c, G.gbp(Slot.CRAWL[i] * walk.k * stake()), p + Vector2(0, 40), 34, GOLD if at else (Color(CREAM, .5) if been else CREAM), true, 8, null, 100.0)
	T(c, PUBS[walk.i], Vector2(640, 296), 58, CREAM, true, 14)
	for i in 3:
		var r := Rect2(330 + i * 220, 330, 180, 280); var op: bool = walk.get("door", -1) == i; var bad: bool = op and walk.bad == i; c.draw_rect(r.grow(12), Color("c8823a")); c.draw_rect(r, (Color("2a0c10") if bad else Color("ffd98a")) if op else [Color("2f5a8a"), Color("8a2a2c"), Color("2f7a4a")][i])
		if op: Cab.sym(c, "blackhat" if bad else "pint", Rect2(r.get_center() - Vector2(76, 76), Vector2(152, 152))); T(c, "BARRED" if bad else "COME IN", Vector2(r.get_center().x, r.end.y - 20), 46, COR if bad else CREAM, true, 12); continue
		for q in 2: c.draw_rect(Rect2(r.position + Vector2(24, 22 + q * 128), Vector2(132, 110)), Color(0, 0, 0, .22)); c.draw_rect(Rect2(r.position + Vector2(24, 22 + q * 128), Vector2(132, 110)), Color(1, 1, 1, .18), false, 3.0)
		c.draw_circle(r.position + Vector2(158, 150), 9, GOLD, true, -1, true); if walk.get("ask", false): c.draw_rect(r.grow(12), Color(GOLD, .5 + .5 * sin(clock * 6.0 - i)), false, 6.0)
	T(c, "PICK A DOOR" if walk.get("ask", false) else (msg if walk.bad >= 0 else ""), Vector2(640, 674), 44, GOLD if walk.bad < 0 else COR)

# ------------------------------------------------------------ drawing
func _vt(v: Vector2i) -> String:
	match id:
		"noon": return "x%d" % int(vals[v])
		"pigs": var k: String = hv.at[v][1] if hv.has("at") and hv.at.has(v) else ""; return k if k in Slot.MINIS else super._vt(v)
	return super._vt(v)
func _under(c: Control) -> void:
	if id == "rock" and not spots.is_empty(): _d_spots(c)
	if s.m.has("shape"): # each reel stands as tall as it is
		if fs.has("on"): var q := _well().grow(-6); for i in 8: c.draw_rect(Rect2(q.position.x, q.end.y - 60.0 * (i + 1), q.size.x, 60), Color("ffb03c", .16 - i * .02))
		for i in grid.size():
			var n: int = grid[i].size(); var a := cell(i, 0, n); var r := Rect2(a.position, Vector2(a.size.x, a.size.y * n)); c.draw_rect(r.grow_individual(-1, 5, -1, 5), Color("b8ff7a", .75)); c.draw_rect(r.grow_individual(-5, 1, -5, 1), Color("141a34"))
			for k in n: c.draw_rect(Rect2(a.position + Vector2(8, a.size.y * k + 3), a.size - Vector2(16, 6)), Color(1, 1, 1, .05 if (i + k) % 2 == 0 else .10))
func _process(d: float) -> void:
	if s != null and s.m.has("shape") and not grid.is_empty(): tall = lerpf(tall, float(grid.map(func(q): return q.size()).max()), 1.0 - exp(-d * 9.0))
	super._process(d)
func _d_vid(c: Control) -> void:
	if s.m.has("tray"): _d_plates(c); return
	super._d_vid(c)
	if s.m.has("shape"):
		for i in grid.size(): # one great big bin, up out of the pavement
			var up := 0.0
			if anim.has("bins"): up = clampf(anim.bt, 0.0, 1.0) if i in anim.bins else 0.0
			elif cs.is_empty() and grid[i].count("wheelie") == grid[i].size(): up = 1.0
			if up <= 0.0: continue
			var n: int = grid[i].size(); var a := cell(i, 0, n); var H := a.size.y * n; var h := H * up; var on: bool = won.is_empty() or won.any(func(e): return e.at.any(func(v): return v[0] == i)); var R := Rect2(a.position.x + 5, a.position.y, a.size.x - 10, H)
			c.draw_rect(Rect2(R.position.x, R.end.y - h, R.size.x, h), Color("0e2a1c")); var g := Cab.reg("wheelie"); g.size.y *= up; c.draw_texture_rect_region(Cab.sheet, Rect2(R.position.x - 4, R.end.y - h, R.size.x + 8, h), g, Color.WHITE if on else Color(.42, .44, .56)); c.draw_rect(Rect2(R.position.x, R.end.y - h, R.size.x, h), GOLD, false, 4.0)
	if fs.has("stuck") and not cs.is_empty(): # what's stuck doesn't spin with the rest
		var k: String = "gullboss" if id == "gull" else str(s.m.get("wild", s.m.syms.keys()[0] if s.m.get("syms") is Dictionary else ""))
		for v: Vector2i in fs.stuck: var r := cell(v.x, v.y, 3); c.draw_rect(r.grow(-3), Color(s.m.hue).darkened(.55)); c.draw_rect(r.grow(-4), GOLD, false, 4.0); _sym(c, k, r, Color.WHITE, 1.0); if id == "noon": T(c, "x%d" % fs.stuck[v], Vector2(r.get_center().x, r.get_center().y + r.size.y * .02), 58, CREAM, true, 12)
	if id == "rock" and cs.is_empty() and fall_t >= 1.0: _d_spots2(c)
	if anim.has("up"): c.draw_rect(cell(anim.up.x, anim.up.y, 3).grow(-3), Color(CREAM, .5 + .5 * sin(clock * 20.0)), false, 8.0)
	if anim.has("pour"): for q in anim.pour: var r := cell(q, 0, 1).grow(-6); var h := r.size.y * clampf(anim.t / .9, 0.0, 1.0); c.draw_rect(Rect2(r.position.x, r.end.y - h, r.size.x, h), Color("c86a1c", .55)); c.draw_rect(Rect2(r.position.x, r.end.y - h - 22, r.size.x, 26), Color("fffaf0", .9))
	if anim.has("dog"): Cab.sym(c, "dog", Rect2(anim.dog - 130, 230 - absf(sin(anim.dog * .012)) * 70.0, 270, 270))
	if anim.has("hook"): _d_hook(c)
func _d_side(c: Control) -> void:
	if id == "pigs":
		_d_pigs(c); var t := msg if msg != "" else ""; if t != "" and (fs.has("lock") or win > 0.0): T(c, t, Vector2(640, 686), 34, GOLD if win > 0.0 else CREAM, true, 10)
	else: super._d_side(c)
	if s.m.has("shape") and msg != s.m.blurb: T(c, "%s WAYS" % _comma(_ways_n()), Vector2(112, 46), 32, Color("d8ffb0"), false); if s.grow > 0: T(c, "TALLER +%d" % s.grow, Vector2(1090, 46), 32, GOLD)
	if id == "marge" and trip_.has("sk") and mode == "": _d_creel(c)
	if id == "barry" and pick != "" and mode == "": c.draw_circle(Vector2(50, 378), 46, DKB, true, -1, true); c.draw_circle(Vector2(50, 378), 41, GOLD, true, -1, true); Cab.sym(c, pick, Rect2(12, 340, 76, 76)); T(c, "FILLS", Vector2(50, 446), 26, GOLD)
	match mode:
		"duel": _d_duel(c)
		"choose": _d_choose(c)
		"boxes": _d_boxes(c)
		"crawl": _d_crawl(c)
