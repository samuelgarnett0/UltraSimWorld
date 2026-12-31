class_name League
extends RefCounted
## Five leagues that carry on whether anybody is watching or not: football, rugby, cricket, golf and eSports. Fixtures, scores and tables all come out of the calendar,
## so the paper, the phone and the bookies can never tell different stories.
const S := {
	foot = {nm = "Football", lg = "South Coast Sevens", days = [1, 5], at = [1185, 900], len = 110, icon = "flag", col = "3b8f6b", draw = true,
		teams = ["Weymouth Anchors", "Portland Quarry", "Dorchester Ramparts", "Poole Quays", "Swanage Ledges", "Bridport Ropeworks", "Lyme Fossils", "Bournemouth Pines", "Wareham Walls", "Blandford Bells", "Sherborne Abbey", "Southampton Cranes"]},
	rug = {nm = "Rugby", lg = "Wessex Sevens", days = [6], at = [840], len = 100, icon = "trophy", col = "b0533f", draw = true,
		teams = ["Weymouth Breakers", "Dorchester Barrows", "Salisbury Plainsmen", "Poole Mudlarks", "Yeovil Hides", "Honiton Lace", "Shaftesbury Hill", "Portland Hammers"]},
	cric = {nm = "Cricket", lg = "Dorset Twenty Over Cup", days = [3, 6], at = [1080, 630], len = 190, icon = "bat", col = "c9a227", draw = false,
		teams = ["Radipole Reeds", "Chesil Pebbles", "Upwey Wishing Well", "Abbotsbury Swans", "Puddletown Ducks", "Cerne Giants", "Purbeck Marblers", "Maiden Castle"]},
	golf = {nm = "Golf", lg = "Down and Cliff League", days = [2], at = [1020], len = 130, icon = "flag", col = "2f7a5a", draw = true,
		teams = ["Wyke Down", "Came Copse", "Lulworth Edge", "Isle of Portland", "Bridport Cliffs", "Purbeck Heath", "Yeovil Meadows", "Lyme Undercliff"]},
	esp = {nm = "eSports", lg = "Signal Cup: Towerline", days = [2, 4], at = [1200, 1200], len = 90, icon = "laptop", col = "7a6fd0", draw = false,
		teams = ["Saltwire Five", "Lag Behind", "Null Harbour", "Croissant Division", "Quiet Carriage", "Bin Night", "Seven Second Rule", "Mum's Wi-Fi"]}}
const AHEAD := 28 # the season was well under way before he took any notice
static func _seed() -> int:
	if int(G.s.get("lseed", 0)) == 0: G.s.lseed = randi() % 1000000 + 1
	return int(G.s.lseed)
static func rounds(k: String) -> int: return (S[k].teams.size() - 1) * 2
static func span(k: String) -> int: return ceili(rounds(k) / float(S[k].days.size())) * 7 ## days in a season
static func when(k: String, r: int) -> int: ## minutes from the start of day nought to the start of round r, counting straight on through the seasons
	var n: int = S[k].days.size(); var se := floori(r / float(rounds(k))); var q := posmod(r, rounds(k)); return (se * span(k) + (q / n) * 7 + int(S[k].days[q % n]) - AHEAD) * 1440 + int(S[k].at[q % n])
static func now() -> int: return int(G.s.day) * 1440 + int(G.s.min)
static func next(k: String) -> int: ## the first round that hasn't started
	var r := maxi(0, floori((int(G.s.day) + AHEAD) / float(span(k))) * rounds(k))
	while when(k, r) <= now(): r += 1
	return r
static func pairs(k: String, r: int) -> Array: ## who plays who, home side first: everybody meets everybody twice
	var n: int = S[k].teams.size(); var q := posmod(r, rounds(k)); var h := q % (n - 1); var o := []
	for i in n / 2:
		var a := n - 1 if i == 0 else (h + i) % (n - 1); var b := h if i == 0 else posmod(h - i, n - 1); var f := (h + i) % 2 == 0
		if q >= n - 1: f = not f
		o.append([a, b] if f else [b, a])
	return o
static func form(k: String, r: int, team: int) -> float: ## how good a side is: mostly settled for the season, with good and bad spells
	var se := r / rounds(k); var x := RandomNumberGenerator.new(); x.seed = hash([_seed(), k, se, team]); var b := x.randf_range(-1.0, 1.0); return b + .35 * sin(float(posmod(r, rounds(k))) * x.randf_range(.3, .8) + x.randf() * TAU)
static func edge(k: String, r: int, i: int) -> float: var p: Array = pairs(k, r)[i]; return form(k, r, p[0]) - form(k, r, p[1]) + .25 ## how much the home side is fancied
static func chance(k: String, r: int, i: int) -> Array: ## home, draw, away
	var e := edge(k, r, i); var h := 1.0 / (1.0 + exp(-1.15 * e)); var d: float = (.27 * exp(-.35 * e * e) if k == "foot" else .05) if S[k].draw else 0.0; return [h * (1.0 - d), d, (1.0 - h) * (1.0 - d)]
static func result(k: String, r: int, i: int) -> Dictionary: ## {h, a scores, w 0 home 1 draw 2 away, ev when each score came, 0 to 1}
	var x := RandomNumberGenerator.new(); x.seed = hash([_seed(), k, r, i, "ft"]); var c := chance(k, r, i); var z := x.randf(); var w := 0 if z < c[0] else (1 if z < c[0] + c[1] else 2); var a := 0; var b := 0; var ev := []; var tx := ""
	match k:
		"foot":
			b = [0, 0, 0, 1, 1, 1, 2, 2, 3][x.randi() % 9]; a = b if w == 1 else b + [1, 1, 1, 2, 2, 3, 4][x.randi() % 7]
		"rug":
			b = 3 * (x.randi() % 4) + 7 * (x.randi() % 3) + 5 * (x.randi() % 2); a = b if w == 1 else b + [1, 2, 3, 4, 5, 7, 8, 10, 12, 15, 17, 24][x.randi() % 12]
		"cric":
			b = x.randi_range(92, 184); a = b + [1, 1, 2, 3, 5, 8, 11, 16, 23, 34, 47][x.randi() % 11]
		"golf":
			b = 3 if w == 1 else [2, 2, 2, 1, 1, 0][x.randi() % 6]; a = 6 - b
		"esp": a = 2; b = x.randi() % 2
	if w == 2: var s := a; a = b; b = s
	var me: Array = Pro.wrote(k, r, i); if not me.is_empty(): a = int(me[0]); b = int(me[1]); w = 0 if a > b else (1 if a == b else 2) # he was there
	if k == "cric": tx = "%d for %d, %d for %d" % [a, x.randi_range(3, 9), b, x.randi_range(5, 10)]
	if k == "foot":
		for q in a: ev.append([x.randf_range(.02, .99), 0])
		for q in b: ev.append([x.randf_range(.02, .99), 1])
		ev.sort()
	return {h = a, a = b, w = w, ev = ev, tx = tx}
static func over(k: String, r: int) -> bool: return now() >= when(k, r) + int(S[k].len)
static func live(k: String) -> int: var r := next(k) - 1; return r if r >= 0 and now() < when(k, r) + int(S[k].len) else -1 ## the round being played this minute, or -1
static func score(k: String, r: int, i: int) -> Array: ## as it stands
	var q := result(k, r, i); if over(k, r): return [q.h, q.a]
	var f := clampf((now() - when(k, r)) / float(S[k].len), 0, 1)
	if k == "foot": return [q.ev.filter(func(e): return e[1] == 0 and e[0] <= f).size(), q.ev.filter(func(e): return e[1] == 1 and e[0] <= f).size()]
	if k == "cric": return [int(q.h * minf(1, f * 2)), int(q.a * maxf(0, f * 2 - 1))]
	return [int(q.h * f), int(q.a * f)]
static func table(k: String) -> Array: ## [{i, p, w, d, l, f, a, pts}] best first
	var o := []; for i in S[k].teams.size(): o.append({i = i, p = 0, w = 0, d = 0, l = 0, f = 0, a = 0, pts = 0})
	var last := next(k) - 1; if last >= 0 and not over(k, last): last -= 1
	if last < 0: return o
	var r0 := (last / rounds(k)) * rounds(k)
	for r in range(r0, last + 1):
		var P := pairs(k, r)
		for i in P.size():
			var q := result(k, r, i)
			for sd in 2:
				var t: Dictionary = o[P[i][sd]]; var mine: int = q.h if sd == 0 else q.a; var his: int = q.a if sd == 0 else q.h; t.p += 1; t.f += mine; t.a += his
				if q.w == 1: t.d += 1; t.pts += 2 if k == "rug" else 1
				elif (q.w == 0) == (sd == 0): t.w += 1; t.pts += 4 if k == "rug" else (3 if k in ["foot", "esp"] else 2)
				else: t.l += 1
	o.sort_custom(func(x, y): return [x.pts, x.f - x.a, x.f, -x.i] > [y.pts, y.f - y.a, y.f, -y.i]); return o
static func side(k: String, i: int) -> String: return S[k].teams[i]
static func day_word(r_min: int) -> String:
	var d := floori(r_min / 1440.0); var n := d - int(G.s.day); return "Today" if n == 0 else ("Tomorrow" if n == 1 else ("Yesterday" if n == -1 else ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"][posmod(d, 7)]))
static func nth(n: int) -> String: return str(n) + ("th" if n % 100 in [11, 12, 13] else (["th", "st", "nd", "rd"] + ["th", "th", "th", "th", "th", "th"])[n % 10])
static func fan(k: String) -> int: return int(G.s.get("fan", {}).get(k, -1))

# ------------------------------------------------------------ the phone
static func open(w: World) -> void:
	settle_calls()
	while true:
		var ks := S.keys(); var it := []
		for k in ks:
			var lv := live(k); var r := next(k); var t := table(k); var f := fan(k); var sb := "Next: %s, %s" % [day_word(when(k, r)), Buses.hm(float(when(k, r)))]
			if f >= 0: for i in t.size(): if t[i].i == f: sb = "%s are %s. " % [side(k, f), nth(i + 1)] + sb
			it.append({t = (S[k].nm as String).to_upper(), sub = "Being played right now" if lv >= 0 else sb, right = "LIVE" if lv >= 0 else "", col = Color("bfeaf2") if lv >= 0 else UI.PAPER})
		var j := await UI.menu("Full Time", it, {hue = UI.TEAL, sub = "Scores, tables and fixtures. Ball Knowledge %d" % G.lvl("ball")}); if j < 0: return
		await sport(w, ks[j])
static func sport(w: World, k: String) -> void:
	while true:
		var lv := live(k); var it := []
		if lv >= 0: it.append({t = "WATCH IT", sub = "Being played now. You learn the game by watching it", col = UI.ACID})
		it.append({t = "RESULTS", sub = "The last round"}); it.append({t = "TABLE", sub = "How the season stands"}); it.append({t = "FIXTURES", sub = "%s at %s" % [day_word(when(k, next(k))), Buses.hm(float(when(k, next(k))))]})
		it.append({t = "CALL IT", sub = "Pick the winners of the next round. Nothing to pay, bragging rights if you're right"}); if Pro.J.has(k): it.append({t = "YOUR CAREER", sub = "%s for %s" % ["In charge" if Pro.me(k).job == "boss" else "Playing", side(k, int(Pro.me(k).team))] if Pro.got(k) else "Get paid for this", col = UI.ACID})
		it.append({t = "YOUR TEAM", sub = side(k, fan(k)) if fan(k) >= 0 else "Nobody yet. Pick a side"})
		var j := await UI.menu(S[k].nm, it, {hue = Color(S[k].col), sub = S[k].lg}); if j < 0: return
		match it[j].t:
			"WATCH IT": await watch(k, lv)
			"RESULTS": await list(k, next(k) - 1)
			"FIXTURES": await list(k, next(k))
			"TABLE":
				var t := table(k); await UI.menu("The table", range(t.size()).map(func(i): var q: Dictionary = t[i]; return {t = "%d  %s" % [i + 1, side(k, q.i).to_upper()], sub = "Played %d   Won %d   %sLost %d   %s%d" % [q.p, q.w, "Drawn %d   " % q.d if S[k].draw else "", q.l, "+" if q.f >= q.a else "", q.f - q.a], right = str(q.pts), tick = fan(k) == q.i}), {hue = Color(S[k].col), sub = S[k].lg})
			"YOUR CAREER": await Pro.open(w, k, false)
			"CALL IT": await calls(k)
			"YOUR TEAM":
				var tm: Array = S[k].teams; var i := await UI.menu("Your team", tm.map(func(q): return {t = (q as String).to_upper(), tick = fan(k) >= 0 and side(k, fan(k)) == q}), {hue = Color(S[k].col), sub = "For better or worse"}); if i < 0: continue
				var F: Dictionary = G.s.get("fan", {}); F[k] = i; G.s.fan = F; Au.play("good")
static func list(k: String, r: int) -> void:
	if r < 0: return
	var P := pairs(k, r); var on := now() >= when(k, r); var it := []
	for i in P.size():
		var s := score(k, r, i) if on else []; it.append({t = "%s v %s" % [side(k, P[i][0]), side(k, P[i][1])], right = "%d - %d" % s if on else "", tick = fan(k) in P[i], off = false, sub = (result(k, r, i).tx if over(k, r) else "Still playing") if on and k == "cric" else ""})
	await UI.menu("Results" if on else "Fixtures", it, {hue = Color(S[k].col), sub = "%s, %s%s" % [day_word(when(k, r)), Buses.hm(float(when(k, r))), "" if not on or over(k, r) else ". Still playing"]})
static func watch(k: String, r: int) -> void: ## the rest of a match on a small screen
	var P := pairs(k, r); var i := 0; for q in P.size(): if fan(k) in P[q]: i = q
	var left := float(when(k, r) + int(S[k].len) - now()); if left <= 1.0: return
	if fan(k) < 0 or not (fan(k) in P[i]):
		i = await UI.menu("Which one?", P.map(func(q): return {t = "%s v %s" % [side(k, q[0]), side(k, q[1])]}), {hue = Color(S[k].col)}); if i < 0: return
	await UI.pass_time("%s v %s" % [side(k, P[i][0]), side(k, P[i][1])], left + 1.0, {fun = 6.0, energy = -1.0}); var q := result(k, r, i); G.add_xp("ball", 25.0 + left * .5)
	var mine: bool = fan(k) in P[i]; var won: bool = mine and ((q.w == 0 and P[i][0] == fan(k)) or (q.w == 2 and P[i][1] == fan(k)))
	await UI.splash("%d - %d" % [q.h, q.a], ("%s. You've lost your voice" % side(k, fan(k)) if won else ("A point each. Everybody's annoyed" if q.w == 1 else ("Next week. It's always next week" if mine else "%s win it" % side(k, P[i][0 if q.w == 0 else 1])))), UI.TEAL if won or not mine else UI.CORAL, 1.8)

# ------------------------------------------------------------ calling the results for nothing
static func calls(k: String) -> void:
	var r := next(k); var C: Dictionary = G.s.get("calls", {}); G.s.calls = C; var key := "%s:%d" % [k, r]; if not C.has(key): C[key] = {}
	var mine: Dictionary = C[key]; var P := pairs(k, r); var lv := G.lvl("ball")
	while true:
		var it := []
		for i in P.size():
			var c := chance(k, r, i); var p: int = int(mine.get(str(i), -1)); it.append({t = "%s v %s" % [side(k, P[i][0]), side(k, P[i][1])], right = ["HOME", "DRAW", "AWAY"][p] if p >= 0 else "TAP", tick = p >= 0, sub = hint(k, r, i, lv, c)})
		var j := await UI.menu("Call it", it, {hue = Color(S[k].col), sub = "Tap to change your mind. Locked when they kick off, %s at %s" % [day_word(when(k, r)), Buses.hm(float(when(k, r)))]}); if j < 0: break
		var o := [-1, 0, 1, 2] if S[k].draw else [-1, 0, 2]; mine[str(j)] = o[(o.find(int(mine.get(str(j), -1))) + 1) % o.size()]; Au.play("tick")
	for i in mine.keys(): if int(mine[i]) < 0: mine.erase(i)
	if mine.is_empty(): C.erase(key)
static func hint(k: String, r: int, i: int, lv: int, c: Array) -> String: ## what he can tell from what he knows
	if lv < 5: return ""
	var P: Array = pairs(k, r)[i]
	if lv < 20: return "%s look the better side" % side(k, P[0] if c[0] > c[2] else P[1]) if absf(c[0] - c[2]) > .12 else "Could go either way"
	return "You'd say %d%% home, %s%d%% away" % [roundi(c[0] * 100), "%d%% draw, " % roundi(c[1] * 100) if S[k].draw else "", roundi(c[2] * 100)]
static func settle_calls() -> void: ## any that have finished
	var C: Dictionary = G.s.get("calls", {})
	for key: String in C.keys():
		var k := key.get_slice(":", 0); var r := int(key.get_slice(":", 1)); if not over(k, r): continue
		var ok := 0; var n: int = C[key].size(); for i in C[key]: if result(k, r, int(i)).w == int(C[key][i]): ok += 1
		C.erase(key); G.add_xp("ball", 12.0 * ok * (1.0 + ok * .15)); G.say("%s: you called %d of %d right" % [S[k].nm, ok, n])

# ------------------------------------------------------------ the bookies
static func odds(k: String, r: int, i: int, pick: int) -> float: return maxf(1.05, snappedf(.92 * Perk.w("ba_odds", 1.05) / maxf(.02, chance(k, r, i)[pick]), .05)) # a little under what it's worth, always
static func bet(w: World) -> void:
	await collect()
	while true:
		var ks := S.keys(); var j := await UI.menu("The matches", ks.map(func(k): var l := live(k) >= 0; return {t = (S[k].nm as String).to_upper(), sub = "%s, %s. %s" % [day_word(when(k, next(k))), Buses.hm(float(when(k, next(k)))), S[k].lg], right = "%d ON" % slips(k) if slips(k) > 0 else ""}), {hue = UI.BLUE, sub = "Winning slips are paid here, over the counter. Cash %s" % G.gbp(G.s.cash)}); if j < 0: return
		var k: String = ks[j]; var r := next(k); var P := pairs(k, r); var lv := G.lvl("ball")
		var i := await UI.menu(S[k].nm, range(P.size()).map(func(q): return {t = "%s v %s" % [side(k, P[q][0]), side(k, P[q][1])], sub = hint(k, r, q, lv, chance(k, r, q))}), {hue = UI.BLUE, sub = "%s at %s" % [day_word(when(k, r)), Buses.hm(float(when(k, r)))]}); if i < 0: continue
		var pk := [0, 1, 2] if S[k].draw else [0, 2]; var p := await UI.menu("%s v %s" % [side(k, P[i][0]), side(k, P[i][1])], pk.map(func(q): return {t = [side(k, P[i][0]) + " to win", "A draw", side(k, P[i][1]) + " to win"][q], right = "£1 pays " + G.gbp(odds(k, r, i, q))}), {hue = UI.BLUE, w = .56}); if p < 0: continue
		var od := odds(k, r, i, pk[p]); var st := [2, 5, 20, 50, 200]; var a := await UI.menu("How much?", st.map(func(q): return {t = "£%d" % q, right = "wins " + G.gbp(q * od), off = not G.can_pay(q)}), {hue = UI.BLUE, w = .5}); if a < 0: continue
		if now() >= when(k, r): await UI.note("Too late", "They've kicked off. The machine says no, and so does the woman behind it."); continue
		if not G.pay(st[a]): continue
		G.s.slips = G.s.get("slips", []) + [[k, r, i, pk[p], float(st[a]), od]]; G.add_xp("gambling", 8 + st[a] * .3); G.s.stats.casino = float(G.s.stats.get("casino", 0.0)) - st[a]; Au.play("good"); UI.toast("Slip in your pocket. %s if it comes in." % G.gbp(st[a] * od), UI.TEAL)
static func slips(k: String) -> int: return (G.s.get("slips", []) as Array).filter(func(q): return q[0] == k).size()
static func collect() -> void:
	var keep := []; var won := 0.0; var lost := 0
	for q in G.s.get("slips", []):
		if not over(q[0], int(q[1])): keep.append(q)
		elif int(result(q[0], int(q[1]), int(q[2])).w) == int(q[3]): won += float(q[4]) * float(q[5])
		else: lost += 1
	G.s.slips = keep
	if won > 0.0: G.earn(snappedf(won, .01)); G.s.stats.casino = float(G.s.stats.get("casino", 0.0)) + won; Au.play("good"); await UI.splash("It came in", "%s over the counter" % G.gbp(won), UI.TEAL, 1.6)
	elif lost > 0: UI.toast("%s in the bin." % ("One slip" if lost == 1 else "%d slips" % lost), UI.CORAL)
