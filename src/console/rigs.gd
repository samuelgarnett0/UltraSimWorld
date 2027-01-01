class_name Rigs
extends Vg
## The consoles: what each one looks like when you turn it on, which games it plays, the shop on it, the ranked ladder and cup nights.
## `await Rigs.play(w, "gb_tide")` is a whole sitting. Every game is its own thing; all they share is this ladder.
const BOX := {
	gb_pip = {n = "PIP", tag = "Press anything. Smile.", bg = ["f7efdc", "ffd9b0"], ink = "3a2a2a", hue = "ff7a5c", card = "ffffff", games = ["bb", "cc"]},
	gb_tide = {n = "TIDEBOX 3", tag = "Come in deeper.", bg = ["050a18", "10356a"], ink = "f2f7ff", hue = "4fb4ff", card = "0f1f3d", games = ["hc", "tc"]},
	gb_loom = {n = "LOOM", tag = "Good evening. You are 214th in the queue.", bg = ["0d0b16", "241a44"], ink = "f0eaff", hue = "a884ff", card = "2c2350", games = ["tl", "hc", "bb", "cc", "tc"]}}
const GAME := { # name, price on the console's own shop, what it is, minutes a match takes out of his day, how the ladder is played
	tl = ["Towerline", 0, "Five a side, three lanes. Pick a hero, take their towers, break the keep.", 35, "Five a side"],
	hc = ["Hard Contact", 48, "Quick, loud and close. Team battles, flags, and something at night that won't lie down.", 20, "Team deathmatch or flags"],
	bb = ["Boostball", 19, "Football for cars. Rockets on the back, a ball the size of a shed.", 15, "Two a side"],
	cc = ["Cauldron & Crown", 0, "Cards. Witches, knights and one very smug man. Easy to learn, rotten to lose at.", 15, "One on one, your own deck"],
	tc = ["Top Corner", 52, "Eleven a side, ten clubs, a season and a cup. Build a team of your own.", 25, "One match, even sides"]}
const TIER := [["PEWTER", 0, "8d97a3"], ["BRONZE", 900, "b9794a"], ["SILVER", 1050, "c6d3de"], ["GOLD", 1200, "ffcf4a"], ["JADE", 1350, "4ecb8d"], ["DIAMOND", 1500, "7fd8ff"], ["CROWN", 1700, "ff7ad0"]]
const CUP := [ # name, eSports level needed, entry, winner, runner-up, how good they are, how many hear about it
	["Weymouth Wednesday Cup", 1, 0, 25, 8, .26, .5], ["South Coast Open", 8, 10, 120, 35, .48, 1.5], ["The Wessex Ladder Final", 20, 25, 450, 120, .68, 4.0], ["Signal Invitational", 40, 60, 2600, 700, .90, 12.0]]
var box := "gb_pip"; var page := "home"; var pick := ""; var intro := 0.0; var art := {}; var cup := {}
# ------------------------------------------------------------ what is kept
static var tests := {} # added to every match, for testing
static func rec() -> Dictionary:
	if not G.s.has("rigs"): G.s.rigs = {games = [], r = {}, cups = {}, won = []}
	return G.s.rigs
static func plays(k: String) -> String: return "Plays %s%s" % [" and ".join((BOX[k].games as Array).map(func(q): return str(GAME[q][0]))), " and the casino sites" if k == "gb_loom" else ". Needs a telly"]
static func own(g: String) -> bool: return int(GAME[g][1]) == 0 or g in rec().games
static func lad(g: String) -> Dictionary: ## his place on a game's ladder
	var r: Dictionary = rec().r; if not r.has(g): r[g] = {e = 820.0, best = 820.0, w = 0, l = 0, d = 0, run = 0, n = 0, last = []}
	return r[g]
static func tier(e: float) -> int:
	var t_ := 0; for i in TIER.size(): if e >= float(TIER[i][1]): t_ = i
	return t_
static func place(e: float) -> String: ## GOLD II
	var i := tier(e); if i == TIER.size() - 1: return "%s %d" % [TIER[i][0], int(e - TIER[i][1])]
	var a: float = TIER[i][1] if i > 0 else 600.0; var f := clampf((e - a) / (float(TIER[i + 1][1]) - a), 0, .99); return "%s %s" % [TIER[i][0], ["III", "II", "I"][int(f * 3.0)]]
static func good(e: float) -> float: return clampf(lerpf(.14, 1.0, (e - 700.0) / 1150.0), .08, 1.0) ## how well people at this height play
static func top() -> Array: ## [game, rating] of whatever he's best at
	var o := ["", 0.0]
	for g in rec().r: if float(rec().r[g].e) > o[1] and int(rec().r[g].n) > 0: o = [g, float(rec().r[g].e)]
	return o
static func score(g: String, won: int, star := false) -> float: ## won: 1, 0 a draw, -1. Gives back how far he moved
	var r := lad(g); var k := 74.0 if int(r.n) < 6 else 34.0; var them: float = r.e + randf_range(-45, 45); var ex := 1.0 / (1.0 + pow(10.0, (them - float(r.e)) / 400.0)); var d := k * ((won + 1) * .5 - ex)
	r.run = int(r.run) + 1 if won > 0 else (0 if won < 0 else int(r.run))
	if won > 0: d += minf(9.0, maxf(0.0, int(r.run) - 2.0) * 3.0) + (3.0 if star else 0.0)
	elif star: d *= .7
	d *= Perk.w("es_climb", 1.2) if d > 0.0 else Perk.w("es_tilt", .8)
	d = maxf(d, 600.0 - float(r.e)); r.e = float(r.e) + d; r.best = maxf(r.best, r.e); r.n = int(r.n) + 1; r[["l", "d", "w"][won + 1]] = int(r[["l", "d", "w"][won + 1]]) + 1; r.last.push_front(won); if r.last.size() > 10: r.last.pop_back()
	return d
# ------------------------------------------------------------ a whole sitting
static func play(w: World, k: String) -> void:
	var out := w.inside != null and w.in_key != "home"; if out and not await _hire(k): return
	if not out and not Bills.power(): UI.toast("The electric's off.", UI.CORAL); return
	if not out and k != "gb_loom" and not telly(w): await UI.note("Nothing to plug it into", "The %s needs a telly that works. Mend yours, or buy one, and it'll find the lead by itself." % (BOX[k].n as String).capitalize()); return
	w.player.h.play("sit_pad" if w.player.h.ap.has_animation("sit_pad") else "idle"); var at := "desk" if k == "gb_loom" else "home"; var g := ""; var first := true
	while true:
		var h := Rigs.new(); h.box = k; h.page = at; h.pick = g; h.intro = 1.9 if first else 0.0; first = false; var r: Dictionary = await Vg.boot(h, {}); if not r.has("go"): break
		g = r.game; at = r.get("page", "game"); if r.go == "menu": await _casual(g)
		elif r.go == "rank": await _ranked(g)
		elif r.go == "cup": await _cup(g, r.n)
		elif r.go == "old": await _old(w)
		elif r.go == "site": await _site(w, g)
		elif r.go == "team": await Pro.open(w, "esp", true)
		if G.s.needs.energy < 4.0: UI.toast("Your eyes are closing on their own.", UI.CORAL); break
	w.player.h.play("idle"); G.save()
# ------------------------------------------------------------ the PC: old games, and a casino that never shuts
const SITE := [["SLOTS", [["pigs", "Pigs"], ["gull", "Gull"], ["trawl", "Trawl"], ["locker", "Locker"], ["temple", "Temple"], ["smuggler", "Smuggler"], ["rock", "Rock"], ["marge", "Marge"], ["noon", "Noon"], ["barry", "Barry"]]], ["TABLES", [["blackjack", "Blackjack"], ["roulette", "Roulette"], ["baccarat", "Baccarat"], ["poker", "Poker"], ["craps", "Craps"], ["brag", "Three card brag"], ["sicbo", "Sic bo"], ["bigwheel", "The big wheel"], ["war", "War"], ["vpoker", "Video poker"]]]]
static func purse() -> float: return float(G.s.flags.get("onl", 0.0))
static func _old(w_: World) -> void:
	var i := await UI.menu("Old games", Retro.ALL.map(func(q): return {t = Booth.INFO[q][0], sub = Booth.INFO[q][3]}), {hue = UI.TEAL}); if i >= 0: await Booth.play(Retro.ALL[i], w_, true)
static func _site(w_: World, g: String) -> void: ## what he has online is a purse of its own: his pocket is put to one side while he plays
	if g == "in":
		var a := await Amount.ask("Deposit", G.s.bank, 1.0, "From your bank: %s" % G.gbp(G.s.bank)); if a > 0.0: G.s.bank -= a; G.s.flags.onl = snappedf(purse() + a, .01); Au.play("cash"); UI.toast("%s deposited" % G.gbp(a), UI.TEAL)
		return
	if g == "out":
		if purse() <= 0.0: return
		G.s.bank += purse(); UI.toast("%s back in your bank" % G.gbp(purse()), UI.TEAL); G.s.flags.onl = 0.0; Au.play("cash"); return
	G.s.flags.onl_held = [G.s.cash, G.s.dirty]; G.s.cash = purse(); G.s.dirty = 0.0; var t0 := Time.get_ticks_msec(); var b: float = G.s.cash
	if SITE[1][1].any(func(q): return q[0] == g) and g != "vpoker": await Felt.play(g, w_)
	else: await Fruity.play([g], w_, "online")
	home_again(G.s); await UI.pass_time("Online", clampf((Time.get_ticks_msec() - t0) / 15000.0, 5.0, 120.0), {energy = -1.5}); var d := purse() - b; if absf(d) >= .01: UI.toast("%s %s this sitting" % ["Up" if d > 0 else "Down", G.gbp(absf(d))], UI.TEAL if d > 0 else UI.CORAL)
static func home_again(s: Dictionary) -> void: ## the pocket back where it was, even if the game was shut halfway through
	if not s.flags.has("onl_held"): return
	var h: Array = s.flags.onl_held; s.flags.onl = snappedf(float(s.cash) + float(s.flags.get("onl_in", 0.0)), .01); s.flags.erase("onl_in"); s.cash = float(h[0]); s.dirty = float(h[1]); s.flags.erase("onl_held")
static func _hire(k: String) -> bool: ## a seat in the arcade
	if not await UI.yes("A seat on the %s" % (BOX[k].n as String).capitalize(), "£4 and it's yours till you get up. Your own games and your own ranks, wherever you sign in.", "PAY £4", "NOT NOW"): return false
	return G.pay(4.0)
static func telly(w: World) -> bool: return Settle.has(w, ["tv2", "tv_unit", "tvstage"]) or (Settle.has(w, ["tv1"]) and (w.in_home != -1 or int(G.s.flags.get("telly", 0)) > 0))
static func make(g: String) -> Vg:
	match g:
		"tl": return Towerline.new()
		"hc": return HardContact.new()
		"bb": return Boostball.new()
		"cc": return CardTable.new()
	return TopCorner.new()
static func setup(g: String, s: float) -> Dictionary: ## a proper match, against people who play this well
	match g:
		"tl": return {ranked = true, skill = s}
		"hc": return {ranked = true, skill = s, mode = ["tdm", "tdm", "dom"].pick_random(), map = HcMap.NAMES.keys().pick_random()}
		"bb": return {ranked = true, skill = s, size = 2, mode = "match_"}
		"cc": return {ranked = true, skill = s, cls = CardTable.rec().cls, rival = Vg.TAGS.pick_random()}
	var me: String = TopCorner.rec().club; if me == "own": me = "albion"
	var l := TcData.ids().filter(func(q): return q != me); l.sort_custom(func(a, b_): return absi(int(TcData.CLUBS[a][2]) - int(TcData.CLUBS[me][2])) < absi(int(TcData.CLUBS[b_][2]) - int(TcData.CLUBS[me][2]))); return {ranked = true, skill = s, home = me, away = l[randi() % mini(4, l.size())], mode = "friendly"}
static func result(r: Dictionary) -> int: return -1 if r.get("quit", false) else (0 if r.get("draw", false) else (1 if r.get("win", false) else -1))
static func _casual(g: String) -> void:
	var t0 := Time.get_ticks_msec(); var r: Dictionary = await Vg.boot(make(g), {}); var real := (Time.get_ticks_msec() - t0) / 60000.0; if real < .4 and r.get("quit", false): return
	var m := clampf(real * 4.0, 5.0, 180.0); await UI.pass_time(GAME[g][0], m, {energy = -2.5}); G.add_xp("esports", minf(60.0, 6.0 * real) + (10.0 if result(r) > 0 else 0.0))
static func _ranked(g: String) -> void:
	var L := lad(g); var was := tier(L.e); var r: Dictionary = await Vg.boot(make(g), setup(g, good(L.e)).merged(tests, true)); if r.get("early", false): return # never got past choosing
	var v := result(r); var d := score(g, v, r.get("mvp", false)); await UI.pass_time(GAME[g][0], GAME[g][3], {energy = -3.5}); G.add_xp("esports", (30.0 if v > 0 else 16.0) * (.8 + good(L.e)) + (8.0 if r.get("mvp", false) else 0.0)); var now := tier(L.e)
	await UI.report("Ranked: " + GAME[g][0], [["Result", "Won" if v > 0 else ("Drawn" if v == 0 else ("Walked out" if r.get("quit", false) else "Lost"))], ["Rating", "%d  (%s%d)" % [int(L.e), "+" if d >= 0 else "", int(round(d))]], ["Place", place(L.e)], ["In a row", str(int(L.run))]], UI.TEAL if v > 0 else UI.CORAL, "%d won, %d lost" % [int(L.w), int(L.l)])
	if now > was: Au.play("level"); await UI.splash(TIER[now][0], "%s. You're climbing" % GAME[g][0], Color(TIER[now][2]), 2.0); if now >= 4: Gig.famed(.6 * now)
# ------------------------------------------------------------ cup night: three in a row and it's yours
static func cup_open(g: String, n: int) -> bool: return int(rec().cups.get("%s%d" % [g, n], -9)) <= int(G.s.day) - 7
static func _cup(g: String, n: int) -> void:
	var C: Array = CUP[n]; if G.lvl("esports") < C[1] or not cup_open(g, n) or not G.can_pay(C[2]): return
	if not await UI.yes(C[0], "%s. Eight in, three rounds, lose once and you're out.%s Winner takes %s." % [GAME[g][0], "" if C[2] == 0 else " %s to enter." % G.gbp(C[2]), G.gbp(C[3])], "I'M IN", "NOT TONIGHT"): return
	if C[2] > 0 and not G.pay(C[2]): return
	rec().cups["%s%d" % [g, n]] = int(G.s.day); var names: Array = Vg.TAGS.duplicate(); names.shuffle(); var rd := 0
	while rd < 3:
		await UI.splash(["QUARTER-FINAL", "SEMI-FINAL", "THE FINAL"][rd], "You against %s" % names[rd], UI.ACID, 1.6); var op := setup(g, clampf(float(C[5]) + rd * .05 - .03, .08, 1.0)); op.rival = names[rd]; op.cup = true
		var r: Dictionary = await Vg.boot(make(g), op.merged(tests, true)); if r.get("early", false): r.quit = true
		var v := result(r); await UI.pass_time(GAME[g][0], GAME[g][3], {energy = -4.0}); G.add_xp("esports", (55.0 if v > 0 else 25.0) * (.7 + float(C[5])))
		if v == 0: UI.toast("Level. Go again.", UI.TEAL); continue
		if v < 0: break
		rd += 1
	if rd == 3:
		G.earn(C[3] * Perk.w("es_prize", 1.2), false, true); Gig.famed(C[6] * Perk.w("es_fame", 1.5)); rec().won.append([g, n, int(G.s.day)]); Au.play("level"); await UI.report("Winner", [["Cup", C[0]], ["Game", GAME[g][0]], ["Prize (into bank)", G.gbp(C[3])], ["Cups in the cabinet", str(rec().won.size())]], UI.TEAL, "Your phone hasn't stopped buzzing")
	elif rd == 2: G.earn(C[4] * Perk.w("es_prize", 1.2), false, true); await UI.report("Runner-up", [["Cup", C[0]], ["Prize (into bank)", G.gbp(C[4])]], UI.CORAL, "One match away")
	else: UI.toast("Out in the %s. There's always next week." % ["quarters", "semis"][rd], UI.CORAL)
# ------------------------------------------------------------ the screen
func build() -> void:
	modal = true; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; shown.visible = false; for g in BOX[box].games: art[g] = load("res://assets/games/t/box_%s.webp" % g)
	if pick == "" or not pick in BOX[box].games: pick = BOX[box].games[0]
	if intro > 0.0: Au.play("chime", {gb_pip = 1.5, gb_tide = .62, gb_loom = 1.0}[box], -5.0)
func tick(d: float) -> void: intro = maxf(0.0, intro - d)
func _pz() -> Vector2: return Vector2(-999, -999) # nothing to pause
func quit_() -> void: finish({quit = true})
func back() -> void:
	if intro > 0.0: intro = 0.0
	elif page == "desk" or (page == "home" and box != "gb_loom"): quit_()
	elif box == "gb_loom" and page != "cup": page = "desk"; zi = 0
	else: page = "home" if page != "cup" else "game"; zi = 0
func _press(i: int, p: Vector2) -> void:
	if intro > 0.0: intro = 0.0; return
	super(i, p)
func _to(p: String, g := "") -> void: page = p; pick = g if g != "" else pick; zi = 0
func _leave(what: String, n := 0) -> void: finish({go = what, game = pick, n = n, page = "cup" if what == "cup" else "game"})
func _buy(g: String) -> void:
	var c: float = GAME[g][1]; if not G.pay(c): say("CARD DECLINED", UI.CORAL, 1.4, "%s, and you haven't got it" % G.gbp(c)); return
	rec().games.append(g); Au.play("till"); say("DOWNLOADED", UI.TEAL, 1.6, GAME[g][0])
func _wave(c: Control, y: float, a: float, col: Color, sp: float) -> void:
	var P := PackedVector2Array(); for i in 41: P.append(Vector2(size.x * i / 40.0, y + sin(i * .33 + t * sp) * a + sin(i * .13 - t * sp * .6) * a * .8))
	P.append(size); P.append(Vector2(0, size.y)); c.draw_colored_polygon(P, col)
func _back(c: Control) -> void: # each console has a front room of its own
	var B: Dictionary = BOX[box]; var a := Color(B.bg[0]); var b_ := Color(B.bg[1]); var n := 12; for i in n: c.draw_rect(Rect2(0, size.y * i / n, size.x, size.y / n + 1.0), a.lerp(b_, i / (n - 1.0)))
	match box:
		"gb_pip": for i in 16: var h := fmod(i * 97.31, 1.0) if false else fposmod(i * .6180339, 1.0); var y := fposmod(h * 1.7 - t * (.018 + h * .02), 1.2) - .1; c.draw_circle(Vector2(size.x * fposmod(i * .377, 1.0), size.y * y), (14 + h * 46) * K(), Color([Color("ffb48a"), Color("8fdcd6"), Color("ffd766")][i % 3], .34))
		"gb_tide": for i in 4: _wave(c, size.y * (.60 + i * .11), 16 * K(), Color(Color("1d63b8").lerp(Color("071229"), i / 3.0), .55), .5 + i * .16)
		"gb_loom":
			for i in 22: var x := size.x * i / 21.0; c.draw_line(Vector2(x, 0), Vector2(x, size.y), Color(.66, .52, 1, .05 + .05 * sin(t * .7 + i * .8)), 1.5)
			for i in 13: var y := size.y * i / 12.0; c.draw_line(Vector2(0, y), Vector2(size.x, y), Color(.66, .52, 1, .05 + .05 * sin(t * .6 - i * .9)), 1.5)
func _round(c: Control, r: Rect2, col: Color, rad := 14.0) -> void: var s := StyleBoxFlat.new(); s.bg_color = col; s.set_corner_radius_all(int(rad * K())); c.draw_style_box(s, r)
func _but(c: Control, r: Rect2, a: String, sub: String, f: Callable, lit := false, off := false) -> void:
	var B: Dictionary = BOX[box]; var col := Color(B.hue) if lit else Color(B.card); var ink := Color(B.ink) if not lit else (Color.WHITE if box == "gb_pip" else Color("0a0f1c")); if off: col.a = .55; ink.a = .5
	_round(c, r, col, 26.0 if box == "gb_pip" else (4.0 if box == "gb_loom" else 12.0)); var k := K(); var y := r.get_center().y + (9 if sub == "" else -1) * k; tx(c, Vector2(r.position.x + 20 * k, y), a, 25, ink, 0, null, 0)
	if sub != "": tx(c, Vector2(r.position.x + 20 * k, y + 21 * k), sub, _fits(sub, 16, r.size.x - 34 * k), Color(ink, ink.a * .78), 0, UI.F_BOLD, 0)
	if not off: zones.append([r, f])
func _fits(s: String, z: float, wd: float) -> float: var l := UI.F_BOLD.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * K())).x; return z if l <= wd else z * wd / l
func _badge(c: Control, p: Vector2, r: float, e: float, n: int) -> void: # a shield in the colour of the rank
	var i := tier(e) if n > 0 else 0; var col := Color(TIER[i][2]) if n > 0 else Color(.5, .55, .62); var P := PackedVector2Array(); for q in [[-.8, -.8], [0, -1.05], [.8, -.8], [.74, .25], [0, 1.1], [-.74, .25]]: P.append(p + Vector2(q[0], q[1]) * r)
	c.draw_colored_polygon(P, col.darkened(.35)); var Q := PackedVector2Array(); for v in P: Q.append(p + (v - p) * .84)
	c.draw_colored_polygon(Q, col); c.draw_colored_polygon(PackedVector2Array([Q[0], Q[1], Q[4], Q[5]]), col.lightened(.16)); for j in (mini(i, 5) if n > 0 else 0): var a := -PI * .5 + (j - (mini(i, 5) - 1) * .5) * .62; c.draw_circle(p + Vector2(cos(a), sin(a) * .8 + .25) * r * .52, r * .085, col.darkened(.55))
	if n == 0: tx(c, p + Vector2(0, 11 * K()), "?", 30, col.darkened(.6), 1, null, 0)
func paint(c: Control) -> void:
	var k := K(); var B: Dictionary = BOX[box]; var ink := Color(B.ink); var m := UI.margin(); _back(c)
	if intro > 0.0: # the name coming up
		var f := 1.9 - intro; var a := clampf(f * 2.2, 0, 1) * clampf(intro * 3.0, 0, 1); c.draw_rect(Rect2(Vector2.ZERO, size), Color(Color(B.bg[0]), .85)); var p := size * .5
		match box:
			"gb_pip": var s := 1.0 + .25 * exp(-f * 6.0) * sin(f * 20.0); c.draw_circle(p + Vector2(0, -22 * k), 84 * k * s, Color(Color(B.hue), a)); for x in [-1, 1]: c.draw_circle(p + Vector2(x * 28 * k, -36 * k), 9 * k, Color(1, 1, 1, a))
			"gb_tide": _wave(c, p.y + (1.0 - clampf(f, 0, 1)) * 260 * k + 40 * k, 20 * k, Color(Color(B.hue), .5 * a), 2.0)
			"gb_loom": for i in 9: c.draw_line(p + Vector2((i - 4) * 26 * k, -90 * k * clampf(f * 3 - i * .15, 0, 1)), p + Vector2((i - 4) * 26 * k, 0), Color(Color(B.hue), a), 5 * k)
		if box == "gb_pip": c.draw_arc(p + Vector2(0, -20 * k), 40 * k, .5, PI - .5, 20, Color(1, 1, 1, a), 8 * k, true)
		tx(c, p + Vector2(0, 118 * k), B.n, 62, Color(ink, a), 1, null, 0); tx(c, p + Vector2(0, 150 * k), B.tag, 21, Color(ink, a * .7), 1, UI.F_BOLD, 0); return
	if box == "gb_loom":
		_wall(c); _taskbar(c)
		if page == "desk": _desk(c); return
		_round(c, Rect2(m * .45, 8 * k, size.x - m * .9, size.y - 70 * k), Color(.055, .045, .095, .97), 12.0)
		if page == "site": _web(c); return
	tx(c, Vector2(m, 52 * k), B.n if page == "home" else GAME[pick][0], 40, ink, 0, null, 0); tx(c, Vector2(m, 78 * k), "%s   Bank %s" % [G.clock(), G.gbp(G.s.bank)], 18, Color(ink, .65), 0, UI.F_BOLD, 0)
	var br := Rect2(size.x - m - (150 if page == "home" else 98) * k, 20 * k, (150 if page == "home" else 98) * k, 50 * k); _but(c, br, ("CLOSE" if box == "gb_loom" else "TURN OFF") if page == "home" else "BACK", "", back)
	var y := 100 * k; var h := size.y - y - (24 if box != "gb_loom" else 78) * k
	match page:
		"home":
			var gs: Array = B.games; var gap := 26 * k; var x0 := m; var ch := minf(minf(h - 72 * k, 600 * k), (size.x - m * 2 - gap * 2 - 250 * k) / gs.size() / .75); var cw := ch * .75; y += (h - 72 * k - ch) * .3
			for i in gs.size():
				var g: String = gs[i]; var r := Rect2(x0 + i * (cw + gap), y, cw, ch); var sel: bool = zi == zones.size(); if sel: _round(c, r.grow(7 * k), Color(B.hue), 14.0)
				c.draw_texture_rect(art[g], r, false); if not own(g): c.draw_rect(r, Color(0, 0, 0, .35)); _round(c, Rect2(r.end - Vector2(116, 48) * k, Vector2(106, 38) * k), Color(B.hue), 8.0); tx(c, r.end - Vector2(63, 20) * k, G.gbp(GAME[g][1]), 24, Color("0a0f1c"), 1, null, 0)
				zones.append([r, func(): _to("game", g)]); var L := lad(g); tx(c, Vector2(r.position.x, r.end.y + 34 * k), GAME[g][0], 25, ink, 0, null, 0); tx(c, Vector2(r.position.x, r.end.y + 58 * k), (place(L.e) if int(L.n) > 0 else "Not ranked yet") if own(g) else "Not bought yet", 17, Color(ink, .7), 0, UI.F_BOLD, 0)
			var x := x0 + gs.size() * (cw + gap) + 14 * k; var wd := size.x - m - x; if wd > 210 * k: _side(c, Rect2(x, y, wd, ch), ink)
		"game":
			var ch := minf(minf(h, 600 * k), (size.x - m * 2) * .42 / .75); var cw := ch * .75; y += (h - ch) * .3; c.draw_texture_rect(art[pick], Rect2(m, y, cw, ch), false); var x := m + cw + 34 * k; var wd := size.x - m - x; para(c, Vector2(x, y + 18 * k), GAME[pick][2], 19, wd, Color(ink, .85))
			if not own(pick): _but(c, Rect2(x, y + 100 * k, minf(wd, 420 * k), 74 * k), "BUY FOR %s" % G.gbp(GAME[pick][1]), "Straight out of the bank, and straight onto the box", _buy.bind(pick), true); return
			var L := lad(pick); var by := y + 78 * k; _badge(c, Vector2(x + 40 * k, by + 44 * k), 38 * k, L.e, L.n); tx(c, Vector2(x + 98 * k, by + 38 * k), place(L.e) if int(L.n) > 0 else "UNRANKED", 34, ink, 0, null, 0); tx(c, Vector2(x + 98 * k, by + 64 * k), "Rating %d   Won %d   Lost %d   Best %d" % [int(L.e), int(L.w), int(L.l), int(L.best)] if int(L.n) > 0 else "Play a ranked match and see where you land", 17, Color(ink, .7), 0, UI.F_BOLD, 0)
			for i in (L.last as Array).size(): c.draw_circle(Vector2(x + 106 * k + i * 21 * k, by + 84 * k), 7 * k, [Color("e8514a"), Color("c9ced6"), Color("5fcf6a")][int(L.last[i]) + 1])
			var nb := 4.0 if pick == "tl" else 3.0; var hh := minf(84 * k, (y + ch - by - 104 * k) / nb - 10 * k); var yy := by + 108 * k; var tired: bool = G.s.needs.energy < 5.0; _but(c, Rect2(x, yy, wd, hh), "RANKED", "%s. About %d minutes of your day" % [GAME[pick][4], GAME[pick][3]], _leave.bind("rank"), true, tired)
			_but(c, Rect2(x, yy + hh + 10 * k, wd, hh), "PLAY", "No ladder, nothing at stake. Practice, collection and settings in here too", _leave.bind("menu"), false, tired); _but(c, Rect2(x, yy + (hh + 10 * k) * 2, wd, hh), "CUP NIGHT", "Three wins in a row for the prize", _to.bind("cup"), false)
			if pick == "tl": _but(c, Rect2(x, yy + (hh + 10 * k) * 3, wd, hh), League.side("esp", int(Pro.me("esp").team)).to_upper() if Pro.got("esp") else "GET ON A TEAM", _team_sub(), _leave.bind("team"), false)
		"cup":
			var lv := G.lvl("esports"); var hh := minf(104 * k, h / 4.0 - 10 * k); var ah := minf(h, (hh + 10 * k) * 4.0 - 10 * k); var wd := size.x - m * 2 - ah * .75 - 26 * k; c.draw_texture_rect(art[pick], Rect2(size.x - m - ah * .75, y, ah * .75, ah), false)
			for i in CUP.size():
				var q: Array = CUP[i]; var why := ""; if lv < q[1]: why = "Opens at eSports level %d" % q[1]
				elif not cup_open(pick, i): why = "You've played this week's. Next one in %d days" % (7 - (int(G.s.day) - int(rec().cups["%s%d" % [pick, i]])))
				elif not G.can_pay(q[2]): why = "%s to enter" % G.gbp(q[2])
				var r := Rect2(m, y + i * (hh + 10 * k), wd, hh); _but(c, r, (q[0] as String).to_upper(), why if why != "" else ("Free to enter" if q[2] == 0 else "%s to enter" % G.gbp(q[2])), _leave.bind("cup", i), false, why != ""); tx(c, Vector2(r.end.x - 24 * k, r.get_center().y + 4 * k), G.gbp(q[3]), 34, Color(Color(B.hue), .5 if why != "" else 1.0), 2, null, 0); tx(c, Vector2(r.end.x - 24 * k, r.get_center().y + 26 * k), _times(i), 15, Color(ink, .6), 2, UI.F_BOLD, 0)
	if big_t > 0.0: tx(c, size * Vector2(.5, .46), big, 54, big_c, 1, null, 10); tx(c, size * Vector2(.5, .46) + Vector2(0, 32 * k), big_sub, 22, Color.WHITE, 1, UI.F_BOLD, 8)
func _wall(c: Control) -> void: # his wallpaper: the bay at dusk
	var H := size.y; var W := size.x; var n := 24; for i in n: var f := i / (n - 1.0); c.draw_rect(Rect2(0, H * .7 * i / n, W, H * .7 / n + 1.0), Color("1b1740").lerp(Color("7b4f9a"), minf(f * 1.7, 1.0)).lerp(Color("ffa873"), maxf(0.0, f * 2.0 - 1.0)))
	var s := Vector2(W * .68, H * .60); for i in 4: c.draw_circle(s, H * (.20 - i * .035), Color(1, .86, .62, .10 + i * .12))
	c.draw_rect(Rect2(0, H * .69, W, H * .31), Color("2b2a63")); for i in 16: var y := H * (.70 + i * .019); var ww := H * (.05 + i * .010) * (1.0 + .3 * sin(t * .8 + i * 1.7)); c.draw_rect(Rect2(s.x - ww, y, ww * 2.0, 2.0 + i * .25), Color(1, .74, .52, .42 - i * .02))
	for l in 3:
		var P := PackedVector2Array(); for i in 33: var x := i / 32.0; P.append(Vector2(W * x, H * (.66 + l * .085 - (.10 - l * .01) * pow(absf(sin(x * (2.1 + l) + l * 1.9 + .6)), 1.6) * (1.0 - smoothstep(.30 + l * .10, .62 + l * .16, x)))))
		P.append(Vector2(W, H)); P.append(Vector2(0, H)); if l > 0: for i in 33: P[i].y += H * .12 * smoothstep(.45, .75, i / 32.0)
		if l < 2: for i in 33: if i > 20: P[i].y = H
		c.draw_colored_polygon(P, [Color("4a3a78"), Color("2f2757"), Color("171533")][l])
func _taskbar(c: Control) -> void:
	var k := K(); var h := 54 * k; var y := size.y - h; c.draw_rect(Rect2(0, y, size.x, h), Color(.04, .035, .08, .93)); c.draw_rect(Rect2(0, y, size.x, 1.5), Color(1, 1, 1, .12)); var m := UI.margin(); var x := m * .6 + 8 * k
	for i in 5: c.draw_rect(Rect2(x + i * 6.5 * k, y + 15 * k, 4 * k, 24 * k), Color("a884ff") if i % 2 else Color("f0eaff")) # the maker's mark is the start button
	zones.append([Rect2(x - 8 * k, y, 54 * k, h), func(): page = "desk"; zi = 0]); x += 66 * k
	for q in [["game", "home", "LIBRARY"], ["dice", "site", "JACKPOT GULL"]]:
		var on_: bool = page == q[1] or (q[1] == "home" and page in ["game", "cup"]); var wd: float = UI.F_BOLD.get_string_size(q[2], 0, -1, int(17 * k)).x + 30 * k; var r := Rect2(x, y + 7 * k, wd, h - 14 * k); _round(c, r, Color(1, 1, 1, .16 if on_ else .05), 6.0); if on_: c.draw_rect(Rect2(r.position.x + 10 * k, r.end.y - 3 * k, r.size.x - 20 * k, 3 * k), Color("a884ff"))
		tx(c, Vector2(r.get_center().x, r.get_center().y + 6 * k), q[2], 17, Color("f0eaff"), 1, UI.F_BOLD, 0); zones.append([r, _to.bind(q[1])]); x += wd + 8 * k
	var ex := size.x - m * .6 - 8 * k; tx(c, Vector2(ex, y + 25 * k), str(G.clock()).split(" ")[-1], 18, Color("f0eaff"), 2, UI.F_BOLD, 0); tx(c, Vector2(ex, y + 45 * k), "Bank %s" % G.gbp(G.s.bank), 15, Color("b9aede"), 2, UI.F_BOLD, 0)
	for i in 3: c.draw_rect(Rect2(ex - 150 * k + i * 7 * k, y + (33 - i * 6) * k, 5 * k, (6 + i * 6) * k), Color("f0eaff")) # wifi, full bars for once
func _desk(c: Control) -> void:
	var k := K(); var m := UI.margin() + 6 * k; var l := []; for g: String in BOX.gb_loom.games: l.append([GAME[g][0], g, _to.bind("game", g)])
	l.append(["Jackpot Gull", "#dice", _to.bind("site")]); l.append(["Old games", "#old", _leave.bind("old")]); l.append(["Library", "#lib", _to.bind("home")]); l.append(["Shut down", "#off", quit_])
	var rows := maxi(2, int((size.y - 84 * k) / (146 * k))); var s := 84 * k
	for i in l.size():
		var p := Vector2(m + (i / rows) * 150 * k, 26 * k + (i % rows) * 146 * k); var r := Rect2(p + Vector2(28 * k, 0), Vector2(s, s)); var box_ := Rect2(p, Vector2(140, 136) * k); if zi == zones.size() and joyed: _round(c, box_, Color(1, 1, 1, .18), 8.0)
		var id: String = l[i][1]; var ic := r.get_center()
		if not id.begins_with("#"):
			var tt: Texture2D = art[id]; var z := tt.get_size(); _round(c, r.grow(3 * k), Color(0, 0, 0, .45), 12.0); c.draw_texture_rect_region(tt, r, Rect2(0, z.y * .10, z.x, z.x)); if not own(id): _round(c, Rect2(r.end - Vector2(50, 26) * k, Vector2(56, 28) * k), Color("a884ff"), 6.0); tx(c, r.end - Vector2(22, 5) * k, G.gbp(GAME[id][1]), 17, Color("0d0b16"), 1, null, 0)
		else:
			_round(c, r, {"#dice": Color("12805c"), "#old": Color("d9772f"), "#lib": Color("5a43b0"), "#off": Color("3a3f55")}[id], 18.0)
			match id:
				"#dice": _gull(c, ic, s * .40)
				"#old": for q in [[-2, -2], [2, -2], [-1, -1], [0, -1], [1, -1], [-2, 0], [0, 0], [2, 0], [-2, 1], [-1, 1], [0, 1], [1, 1], [2, 1], [-1, 2], [1, 2]]: c.draw_rect(Rect2(ic + Vector2(q[0] - .5, q[1] - .5) * s * .14, Vector2.ONE * s * .145), Color("fff3dc"))
				"#lib": for j in 3: c.draw_rect(Rect2(ic + Vector2(-s * .28 + j * s * .20, -s * .26), Vector2(s * .15, s * .52)), [Color("f0eaff"), Color("c9b8ff"), Color("8f78e0")][j])
				"#off": c.draw_arc(ic, s * .24, -PI * .5 + .55, PI * 1.5 - .55, 30, Color("f0eaff"), s * .07, true); c.draw_line(ic - Vector2(0, s * .32), ic - Vector2(0, s * .04), Color("f0eaff"), s * .07, true)
		tx(c, Vector2(box_.get_center().x, r.end.y + 26 * k), l[i][0], _fits(l[i][0], 18, 138 * k), Color.WHITE, 1, UI.F_BOLD, 5); zones.append([box_, l[i][2]])
	var nt := Rect2(size.x - UI.margin() - 300 * k, size.y - 176 * k, 290 * k, 104 * k); if size.x > 900 * k and t < 9.0: _round(c, nt, Color(.06, .05, .11, .93), 10.0); tx(c, nt.position + Vector2(16, 32) * k, "Jackpot Gull", 20, Color("7fe0b4"), 0, null, 0); para(c, nt.position + Vector2(16, 56) * k, "We miss you! Come back and lose a bit more. 18+. Nobody has ever been sent here by a friend.", 16, 262 * k)
func _gull(c: Control, p: Vector2, r: float) -> void: # in a top hat
	c.draw_circle(p + Vector2(0, r * .15), r * .62, Color.WHITE, true, -1, true); c.draw_colored_polygon(PackedVector2Array([p + Vector2(r * .35, 0), p + Vector2(r * 1.15, r * .28), p + Vector2(r * .35, r * .48)]), Color("ffb52e")); c.draw_circle(p + Vector2(r * .18, 0), r * .11, Color("14181f"), true, -1, true); c.draw_rect(Rect2(p + Vector2(-r * .78, -r * .50), Vector2(r * 1.4, r * .15)), Color("14181f")); c.draw_rect(Rect2(p + Vector2(-r * .48, -r * 1.12), Vector2(r * .84, r * .66)), Color("14181f")); c.draw_rect(Rect2(p + Vector2(-r * .48, -r * .68), Vector2(r * .84, r * .14)), Color("ff4f5e"))
func _web(c: Control) -> void: # a browser window with a casino in it
	var k := K(); var m := UI.margin(); var x0 := m * .45; var W := size.x - m * .9; var y := 8 * k; _round(c, Rect2(x0 + 14 * k, y + 9 * k, 210 * k, 40 * k), Color("2c2350"), 8.0); tx(c, Vector2(x0 + 32 * k, y + 35 * k), "Jackpot Gull", 18, Color("f0eaff"), 0, UI.F_BOLD, 0)
	_round(c, Rect2(x0 + 236 * k, y + 11 * k, W - 360 * k, 36 * k), Color(1, 1, 1, .09), 18.0); tx(c, Vector2(x0 + 256 * k, y + 35 * k), "www.jackpotgull.bet/lobby", 17, Color("b9aede"), 0, UI.F_BOLD, 0)
	_but(c, Rect2(x0 + W - 108 * k, y + 7 * k, 96 * k, 44 * k), "CLOSE", "", back); y += 58 * k; var bot := size.y - 62 * k; c.draw_rect(Rect2(x0, y, W, bot - y), Color("0c3b2e")); c.draw_rect(Rect2(x0, y, W, 78 * k), Color("0f5a44")); _gull(c, Vector2(x0 + 50 * k, y + 44 * k), 27 * k); tx(c, Vector2(x0 + 90 * k, y + 42 * k), "JACKPOT GULL", 32, Color("ffe28a"), 0, null, 0); tx(c, Vector2(x0 + 90 * k, y + 64 * k), "Steal a chip. 18+", 16, Color("bfe9d6"), 0, UI.F_BOLD, 0)
	var bx := x0 + W - 14 * k; var bw := 142 * k; ib(c, Rect2(bx - bw, y + 14 * k, bw, 50 * k), "WITHDRAW", _cash.bind("out"), Color("1d4f40"), "", false, 21.0); ib(c, Rect2(bx - bw * 2 - 8 * k, y + 14 * k, bw, 50 * k), "DEPOSIT", _cash.bind("in"), Color("ffb52e"), "", true, 21.0); tx(c, Vector2(bx - bw * 2 - 24 * k, y + 32 * k), "BALANCE", 15, Color("bfe9d6"), 2, UI.F_BOLD, 0); tx(c, Vector2(bx - bw * 2 - 24 * k, y + 60 * k), G.gbp(purse()), 28, Color.WHITE, 2, null, 0); y += 90 * k
	var broke := purse() < .1; var rows := 4; var hh := (bot - y - 34 * k) / rows - 9 * k; var cw := (W - 24 * k) / 5.0
	for g in 2:
		tx(c, Vector2(x0 + 16 * k, y + 18 * k + g * ((hh + 9 * k) * 2 + 8 * k)), SITE[g][0], 20, Color("ffe28a"), 0, null, 0); var yy := y + 26 * k + g * ((hh + 9 * k) * 2 + 8 * k) - 2 * k
		for i in (SITE[g][1] as Array).size():
			var q: Array = SITE[g][1][i]; var r := Rect2(x0 + 12 * k + (i % 5) * cw, yy + (i / 5) * (hh + 6 * k) - g * 4 * k, cw - 8 * k, hh - 2 * k); var col := Color.from_hsv(fposmod(.02 + i * .137 + g * .43, 1.0), .62, .56); _round(c, r, col, 10.0); var tt: Texture2D = null; var pth := "res://assets/slots/bg_%s.webp" % q[0]
			var nm: String = str(Slot.M[q[0]].get("name", q[1])).to_upper() if g == 0 else (q[1] as String).to_upper()
			if not art.has(pth): art[pth] = load(pth) if ResourceLoader.exists(pth) else null
			if art[pth]: tt = art[pth]; var z := tt.get_size(); var hh2 := z.x * r.size.y / r.size.x; c.draw_texture_rect_region(tt, r, Rect2(0, maxf(0.0, (z.y - hh2) * .5), z.x, minf(z.y, hh2))); c.draw_rect(Rect2(r.position.x, r.end.y - 40 * k, r.size.x, 40 * k), Color(0, 0, 0, .62))
			tx(c, Vector2(r.get_center().x, r.end.y - 13 * k if tt else r.get_center().y + 7 * k), nm, _fits(nm, 21, r.size.x - 16 * k), Color.WHITE, 1, null, 4)
			if broke: c.draw_rect(r, Color(.05, .2, .16, .55)); zones.append([r, func(): say("DEPOSIT FIRST", Color("ffe28a"), 1.4, "Nothing in your balance")])
			else: zones.append([r, _cash.bind(q[0])])
	if big_t > 0.0: tx(c, size * Vector2(.5, .46), big, 54, big_c, 1, null, 10); tx(c, size * Vector2(.5, .46) + Vector2(0, 32 * k), big_sub, 22, Color.WHITE, 1, UI.F_BOLD, 8)
func _cash(g: String) -> void: finish({go = "site", game = g, page = "site"})
func _team_sub() -> String:
	if not Pro.got("esp"): return "The Signal Cup, Wednesdays and Fridays at eight. Teams pay"
	var n := League.next("esp"); return "Next match %s, %s" % [League.day_word(League.when("esp", n)).to_lower(), Buses.hm(float(League.when("esp", n)))]
func _times(i: int) -> String: var n: int = rec().won.filter(func(z): return z[0] == pick and int(z[1]) == i).size(); return "" if n == 0 else ("won once" if n == 1 else "won %d times" % n)
func _side(c: Control, r: Rect2, ink: Color) -> void: # who's on, and what he's won
	var k := K(); var B: Dictionary = BOX[box]; _round(c, r, Color(Color(B.card), .82), 18.0 if box != "gb_loom" else 4.0); var x := r.position.x + 20 * k; var y := r.position.y + 38 * k; tx(c, Vector2(x, y), str(G.s.name).to_upper(), 27, ink, 0, null, 0); tx(c, Vector2(x, y + 24 * k), "eSports level %d" % G.lvl("esports"), 17, Color(ink, .7), 0, UI.F_BOLD, 0)
	bar(c, Rect2(x, y + 36 * k, r.size.x - 40 * k, 7 * k), G.xp_part("esports"), Color(B.hue), Color(ink, .15)); y += 78 * k; tx(c, Vector2(x, y), "ONLINE", 19, Color(B.hue), 0, null, 0); var R2 := RandomNumberGenerator.new(); R2.seed = hash([int(G.s.day), int(G.h()), box]); var l: Array = Vg.TAGS.duplicate(); var P := ["In a ranked match", "Away. Kettle", "Losing, by the sound of it", "On the menu for two hours", "In a party of one", "Shouting"]
	while y < r.end.y - 84 * k: y += 31 * k; var q: String = l.pop_at(R2.randi() % l.size()); c.draw_circle(Vector2(x + 6 * k, y - 6 * k), 5 * k, Color("5fcf6a")); tx(c, Vector2(x + 20 * k, y), q, _fits(q, 18, r.size.x * .46), ink, 0, UI.F_BOLD, 0); var s: String = P[R2.randi() % 6]; if r.size.x > 330 * k: tx(c, Vector2(r.end.x - 16 * k, y), s, _fits(s, 15, r.size.x * .42), Color(ink, .6), 2, UI.F_BOLD, 0)
	var n: int = rec().won.size(); var z := "%d cup%s in the cabinet" % [n, "" if n == 1 else "s"] if n > 0 else "The trophy cabinet is mostly shelf"; tx(c, Vector2(x, r.end.y - 20 * k), z, _fits(z, 17, r.size.x - 40 * k), Color(ink, .75), 0, UI.F_BOLD, 0)
