class_name Slot
extends RefCounted
## The works inside every fruit machine: what is on the reels, what it pays, and what else it does. No drawing in here, so it can be run a hundred thousand times to check the odds.
## pays: for 3, 4, 5 (6) in a row, in whole stakes. Every machine says what it gives back over time, and tests hold it to that.
const LINES := [[1, 1, 1, 1, 1], [0, 0, 0, 0, 0], [2, 2, 2, 2, 2], [0, 1, 2, 1, 0], [2, 1, 0, 1, 2], [0, 0, 1, 2, 2], [2, 2, 1, 0, 0], [1, 0, 0, 0, 1], [1, 2, 2, 2, 1], [0, 1, 1, 1, 0], [2, 1, 1, 1, 2], [1, 0, 1, 0, 1], [1, 2, 1, 2, 1], [0, 1, 0, 1, 0], [2, 1, 2, 1, 2], [1, 1, 0, 1, 1], [1, 1, 2, 1, 1], [0, 2, 0, 2, 0], [2, 0, 2, 0, 2], [0, 2, 2, 2, 0]]
const M := {
	mackerel = {name = "REEL MACKEREL", maker = "PIKE & SON", kind = "awp", skin = "mech", stakes = [.1, .2, .5], back = .86, feat = "hilo", blurb = "Built in Portland in 1986. Never been serviced, never been wrong.", hue = "b8242f",
		strip = [["cherry", "lemon", "plum", "cherry", "bell", "orange", "cherry", "fish", "lemon", "grape", "plum", "bar", "orange", "seven", "cherry", "melon"], ["lemon", "cherry", "orange", "plum", "cherry", "bar", "lemon", "grape", "bell", "cherry", "fish", "orange", "melon", "plum", "seven", "lemon"], ["orange", "cherry", "plum", "lemon", "grape", "cherry", "bell", "orange", "melon", "lemon", "seven", "plum", "cherry", "fish", "bar", "lemon"]],
		pays = {cherry = 4, lemon = 6, orange = 8, plum = 10, grape = 14, melon = 20, bell = 30, bar = 50, seven = 100, fish = 250}},
	handbag = {name = "NAN'S HANDBAG", maker = "BALDWIN", kind = "awp", skin = "glass", stakes = [.2, .5, 1.0], back = .88, feat = "board", blurb = "Get to the end of the trail and have a rummage.", hue = "a82a6a",
		strip = [["plum", "teacup", "cherry", "slipper", "ball", "lemon", "teeth", "cherry", "moggy", "plum", "teacup", "handbag", "lemon", "slipper", "cherry", "ball"], ["cherry", "ball", "lemon", "teacup", "plum", "moggy", "slipper", "cherry", "teeth", "lemon", "ball", "plum", "handbag", "teacup", "cherry", "slipper"], ["lemon", "slipper", "cherry", "plum", "teeth", "teacup", "ball", "cherry", "handbag", "slipper", "lemon", "moggy", "plum", "teacup", "ball", "cherry"]],
		pays = {cherry = 2, lemon = 4, plum = 6, ball = 10, slipper = 14, teacup = 20, teeth = 30, moggy = 60, handbag = 150}},
	rat = {name = "RAT RUN", maker = "KOBO ELECTRONICS", kind = "awp", skin = "dot", stakes = [.1, .2, .5], back = .87, feat = "ladder", blurb = "Sixteen colours. All of them loud.", hue = "1f7a5a",
		strip = [["px_dice", "px_bin", "px_cheese", "px_heart", "px_dice", "px_bolt", "px_bin", "px_rat", "px_heart", "px_dice", "px_cheese", "px_bin"], ["px_bin", "px_dice", "px_heart", "px_cheese", "px_bin", "px_rat", "px_dice", "px_bolt", "px_heart", "px_bin", "px_dice", "px_cheese"], ["px_heart", "px_dice", "px_bin", "px_bolt", "px_cheese", "px_dice", "px_heart", "px_bin", "px_rat", "px_cheese", "px_bin", "px_dice"]],
		pays = {px_dice = 4, px_bin = 6, px_heart = 10, px_cheese = 20, px_bolt = 50, px_rat = 120}},
	geezer = {name = "DIAMOND GEEZER", maker = "BALDWIN", kind = "vid", cols = 3, rows = 3, lines = 5, stakes = [.2, .5, 1.0, 2.0, 5.0], back = .94, k = 1.0, hue = "1d4f9c", blurb = "Three reels, five lines, one very big wheel.", wild = "diamond", scat = "bonus", wildx = 2,
		w = {diamond = 2, geezer = 3, seven = 4, bar = 6, bell = 7, horseshoe = 8, clover = 9, cherry = 13, bonus = 8}, pays = {diamond = [100], geezer = [25], seven = [12], bar = [6], bell = [4], horseshoe = [3], clover = [2], cherry = [1]}},
	gull = {name = "GULLAGEDDON", maker = "TIDEWATER GAMING", kind = "vid", cols = 5, rows = 3, lines = 20, stakes = [.2, .4, 1.0, 2.0, 5.0], back = .95, k = 1.0, hue = "2f7fb8", blurb = "They came for the chips. Three eggs start the invasion.", wild = "gullboss", scat = "egg",
		w = {gullboss = 3, egg = 4, chipsbag = 4, cone = 5, bucket = 6, parasol = 7, la = 13, lk = 14, lq = 17, lj = 19, lt = 21}, pays = {gullboss = [2, 10, 50], chipsbag = [1.5, 6, 25], cone = [1, 4, 15], bucket = [.8, 3, 10], parasol = [.8, 3, 10], la = [.4, 1.5, 5], lk = [.4, 1.5, 5], lq = [.3, 1, 4], lj = [.3, 1, 4], lt = [.25, .8, 3]}, frees = {3: 8, 4: 12, 5: 20}},
	trawl = {name = "NIGHT TRAWL", maker = "TIDEWATER GAMING", kind = "vid", cols = 5, rows = 3, lines = 20, stakes = [.2, .5, 1.0, 2.0, 5.0], back = .95, k = 1.0, hue = "1c4a6a", blurb = "The fish have prices on. The skipper has a net.", wild = "skipper", scat = "boat",
		w = {skipper = 2, boat = 3, whopper = 2, fish = 5, cod = 7, tiddler = 12, ring = 4, net = 6, la = 12, lk = 13, lq = 16, lj = 18, lt = 20}, pays = {ring = [2, 10, 60], net = [1.5, 7, 35], whopper = [2, 15, 100], fish = [1, 4, 20], cod = [1, 4, 20], tiddler = [.5, 2, 10], la = [.5, 2, 8], lk = [.5, 2, 8], lq = [.4, 1.5, 6], lj = [.4, 1.5, 6], lt = [.4, 1.5, 6]}, frees = {3: 10, 4: 15, 5: 20}, worth = {tiddler = [1, 2, 3], cod = [2, 4, 5], fish = [5, 8, 10, 15], whopper = [25, 50, 100]}},
	temple = {name = "TEMPLE OF THE TIDES", maker = "KOBO ELECTRONICS", kind = "vid", cols = 6, rows = 5, any = true, stakes = [.2, .4, 1.0, 2.0, 5.0], back = .95, k = 1.0, hue = "0f6a78", blurb = "Eight of anything, anywhere. Then it all falls down.", scat = "shell", orb = "relic",
		w = {shell = 3, relic = 1, mask = 5, trident = 7, ruby = 9, emerald = 10, sapphire = 11, topaz = 12, lj = 13, lt = 13}, pays = {mask = [8, 20, 40], trident = [2.5, 8, 20], ruby = [1.5, 5, 12], emerald = [1, 3, 10], sapphire = [.8, 1.5, 8], topaz = [.5, 1.2, 6], lj = [.4, 1, 4], lt = [.25, .8, 3]}, frees = {4: 10, 5: 12, 6: 15}},
	smuggler = {name = "SMUGGLERS' RUN", maker = "KOBO ELECTRONICS", kind = "vid", cols = 6, rows = 6, ways = true, stakes = [.2, .4, 1.0, 2.0, 5.0], back = .95, k = 1.0, hue = "4a2a5c", blurb = "The reels change size every spin. Up to 46,656 ways ashore.", wild = "lantern", scat = "moon",
		w = {lantern = 2, moon = 4, captain = 5, chest = 6, pistol = 7, barrel = 8, map = 8, la = 11, lk = 11, lq = 12, lj = 12, lt = 12}, pays = {captain = [.5, 1, 2.5, 10], chest = [.3, .6, 1.2, 4], pistol = [.2, .4, .8, 2], barrel = [.15, .3, .6, 1.5], map = [.15, .3, .6, 1.5], la = [.1, .2, .3, .8], lk = [.1, .2, .3, .8], lq = [.08, .15, .25, .6], lj = [.08, .15, .25, .6], lt = [.08, .15, .25, .6]}, frees = {3: 8, 4: 12, 5: 16, 6: 20}},
	locker = {name = "DAVY'S LOCKER", maker = "TIDEWATER GAMING", kind = "vid", cols = 5, rows = 3, lines = 20, stakes = [.2, .4, 1.0, 2.0, 5.0], back = .95, k = 1.0, hue = "16405c", blurb = "Six chests lock the lid. Fill it for the lot.", wild = "relic", coin = "chest",
		w = {relic = 3, chest = 13, trident = 4, mask = 5, ring = 6, barrel = 7, la = 13, lk = 14, lq = 17, lj = 19, lt = 21}, pays = {relic = [2, 10, 50], trident = [1.2, 5, 20], mask = [1.2, 5, 20], ring = [.8, 3, 12], barrel = [.6, 2.5, 10], la = [.4, 1.5, 5], lk = [.4, 1.5, 5], lq = [.3, 1, 4], lj = [.3, 1, 4], lt = [.25, .8, 3]}, worth = {chest = [1, 1, 1, 2, 2, 3, 4, 5, 8, 10, 15, 25]}, grand = 500},
	tins = {name = "TAKE THE TIN", maker = "BALDWIN", kind = "box", stakes = [1.0, 2.0, 5.0], back = .92, k = 1.0, hue = "8a1c28", blurb = "As seen on Channel Six. Sixteen tins and a man in a hat.", tins = [.01, .02, .05, .05, .1, .1, .1, .2, .2, .25, .3, .4, .5, .75, 1.7, 10.0]}}
## Whose cabinets carry which games
const BRAND := {"TIDEWATER GAMING": ["gull", "trawl", "locker"], "KOBO ELECTRONICS": ["temple", "smuggler", "rat"], "BALDWIN": ["geezer", "handbag", "tins"], "PIKE & SON": ["mackerel"]}
static var tuned := {}
var id := ""; var m := {}; var R := RandomNumberGenerator.new(); var bag := []; var bank := {i = 0.0, o = 0.0}; var stop := [0, 5, 9]; var trail := 0; var base := 0.0
func _init(k: String) -> void:
	id = k; m = M[k]; R.randomize()
	if m.kind == "vid":
		for c in m.cols:
			var l := []
			for s in m.w:
				if s == m.get("wild", "") and c == 0 and id != "geezer": continue # nothing wild on the first reel
				for i in m.w[s]: l.append(s)
			bag.append(l)
func scale() -> float: return tuned.get(id, TUNE.get(id, 1.0))
## found by running each one two hundred thousand times (tests: slots)
const TUNE := {geezer = .895, gull = 2.52, trawl = 2.25, locker = 2.98, temple = .775, smuggler = 2.2}

# ------------------------------------------------------------------ video
func draw(c: int, seen := {}) -> String:
	while true:
		var s: String = bag[c][R.randi() % bag[c].size()]
		if s == m.get("scat", "") and seen.get(c, false): continue
		if s == m.get("scat", ""): seen[c] = true
		return s
	return ""
func fresh(free := false) -> Array:
	var g := []; var seen := {}
	for c in m.cols:
		var col := []; var n: int = m.rows if not m.has("ways") else R.randi_range(2, 6); var last := ""
		for r in n: var s: String = last if last != "" and last != m.get("scat", "") and last != m.get("wild", "") and last != m.get("coin", "") and not m.has("any") and R.randf() < .30 else draw(c, seen); col.append(s); last = s
		if free and id == "trawl" and c > 0 and R.randf() < .075: col[R.randi() % n] = "skipper"
		g.append(col)
	return g
## Everything that pays on this screen: [{s, n, x: stakes, at: [[c, r]…], line}]
func wins(g: Array) -> Array:
	var o := []; var wild: String = m.get("wild", "~"); var k := scale()
	if m.has("any"):
		var at := {}
		for c in g.size(): for r in g[c].size(): var s: String = g[c][r]; if m.pays.has(s): (at.get_or_add(s, []) as Array).append([c, r])
		for s in at: var n: int = at[s].size(); if n >= 8: o.append({s = s, n = n, x = float(m.pays[s][0 if n < 10 else (1 if n < 12 else 2)]) * k, at = at[s], line = -1})
	elif m.has("ways"):
		var done := {}
		for r0 in g[0].size():
			var s: String = g[0][r0]; if done.has(s) or not m.pays.has(s): continue
			done[s] = true; var ways := 1; var at := []; var n := 0
			for c in g.size():
				var hit := []; for r in g[c].size(): if g[c][r] == s or g[c][r] == wild: hit.append([c, r])
				if hit.is_empty(): break
				ways *= hit.size(); at.append_array(hit); n += 1
			if n >= 3: o.append({s = s, n = n, x = float(m.pays[s][n - 3]) * ways * k, at = at, line = -1})
	else:
		for i in m.lines:
			var L: Array = LINES[i]; var s := ""; var n := 0; var at := []; var mult := 1.0
			for c in g.size():
				var q: String = g[c][L[c]]; if q != wild and s == "" and m.pays.has(q): s = q
				if q != wild and q != s: break
				if q == wild and m.has("wildx"): mult *= float(m.wildx)
				n += 1; at.append([c, L[c]])
			if s == "": s = wild; mult = 1.0
			if n >= 3 and m.pays.has(s): o.append({s = s, n = n, x = float(m.pays[s][n - 3]) * mult * k, at = at, line = i})
	return o
func count(g: Array, s: String) -> int:
	var n := 0; for c in g: n += c.count(s)
	return n
func worth(s: String) -> float: var l: Array = m.worth[s]; return float(l[R.randi() % l.size()])
## The next screen after the winners go: everything above drops. Says how far each piece fell.
func tumble(g: Array, w: Array) -> Array:
	var gone := {}; for e in w: for q in e.at: gone[Vector2i(q[0], q[1])] = true
	var o := []; var fall := []
	for c in g.size():
		var keep := []; var f := []; for r in g[c].size(): if not gone.has(Vector2i(c, r)): keep.append(g[c][r]); f.append(r)
		var n: int = g[c].size() - keep.size(); var col := []; var fl := []; for i in n: col.append(draw(c, {c: true})); fl.append(n)
		for i in keep.size(): col.append(keep[i]); fl.append(n + i - int(f[i]))
		o.append(col); fall.append(fl)
	return [o, fall]
func orbs(g: Array) -> Array: ## what each orb on the screen is worth
	var o := []; for c in g.size(): for r in g[c].size(): if g[c][r] == m.get("orb", ""): o.append([c, r, [2, 2, 3, 3, 4, 5, 6, 8, 10, 15, 25, 50][mini(R.randi() % 12, R.randi() % 12)]])
	return o
const WHEEL := [5, 10, 8, 20, 5, 15, 8, 50, 5, 10, 25, 8, 5, 100, 10, 15]
func wheel() -> int:
	var w := []; for i in WHEEL.size(): for q in maxi(1, roundi(100.0 / WHEEL[i])): w.append(i)
	return w[R.randi() % w.size()]
## One whole paid go with nobody watching, bonus and all, in stakes
func auto() -> float:
	var x := 0.0; var g := fresh()
	if m.has("any"): x += _falls(g, 0)[0]
	else: for e in wins(g): x += e.x
	base += x
	if id == "geezer": return x + (WHEEL[wheel()] * wheel_k() if count(g, "bonus") >= 3 else 0.0)
	if id == "locker": return x + (hold_auto(count(g, "chest")) if count(g, "chest") >= 6 else 0.0)
	var n := count(g, m.scat); var left: int = m.frees.get(mini(n, m.frees.keys().max()), 0); var mult := 1; var sk := 0; var stuck := two_nests() if id == "gull" else {}; var tot := 0
	while left > 0 and tot < 200:
		left -= 1; tot += 1; g = fresh(true)
		match id:
			"gull":
				for q in stuck: g[q.x][q.y] = "gullboss"
				for c in g.size(): for r in 3: if g[c][r] == "gullboss": stuck[Vector2i(c, r)] = true
				for e in wins(g): x += e.x
				if count(g, "egg") >= 3: left += 5
			"trawl":
				for e in wins(g): x += e.x
				var s := count(g, "skipper"); if s > 0: for c in g: for q in c: if m.worth.has(q): x += worth(q) * s * mult * fish_k()
				var b := sk / 4; sk += s; if sk / 4 > b and sk / 4 <= 3: left += 10; mult = [1, 2, 3, 10][sk / 4]
			"smuggler":
				var ws := wins(g); for e in ws: x += e.x * mult
				if not ws.is_empty(): mult += 1
				if count(g, "moon") >= 3: left += 4
			"temple": var f := _falls(g, mult - 1); x += f[0]; mult = int(f[1]) + 1; if count(g, "shell") >= 3: left += 5
	return x
func two_nests() -> Dictionary: ## two gulls are already sat there when it starts
	var o := {}; while o.size() < 2: o[Vector2i(R.randi_range(1, 4), R.randi() % 3)] = true
	return o
func fish_k() -> float: return .096
func wheel_k() -> float: return 1.0
func _falls(g: Array, carry: int) -> Array: # drop after drop until nothing pays; the orbs add up and multiply the lot
	var x := 0.0; var o := orbs(g); var add := 0
	while true:
		var w := wins(g); if w.is_empty(): break
		for e in w: x += e.x
		var t := tumble(g, w); var old := count(g, "relic"); g = t[0]; var nw := orbs(g); if nw.size() > old: o.append_array(nw.slice(old))
	if x > 0.0: for q in o: add += int(q[2])
	return [x * maxi(1, add + (carry if add > 0 else 0)), carry + add]
func hold_auto(n: int) -> float:
	var x := 0.0; for i in n: x += worth("chest") * chest_k()
	var left := 3; while left > 0 and n < 15:
		left -= 1; var got := 0; for i in 15 - n: if R.randf() < .055: got += 1; x += worth("chest") * chest_k()
		if got > 0: n += got; left = 3
	return x + (float(m.grand) if n >= 15 else 0.0)
func chest_k() -> float: return 3.0
func retune(target: float, spins := 60000) -> float: ## try it out and say what the pays should be multiplied by
	tuned[id] = 1.0; var x := 0.0; for i in spins: x += auto()
	return x / spins

# ------------------------------------------------------------------ three real reels. These know what they have taken, and lean towards what the plate on the back says
func line() -> Array: return [m.strip[0][stop[0]], m.strip[1][stop[1]], m.strip[2][stop[2]]]
func at(reel: int, off: int) -> String: var s: Array = m.strip[reel]; return s[posmod(stop[reel] + off, s.size())]
func pays(l: Array) -> int:
	if l[0] == l[1] and l[1] == l[2]: return m.pays[l[0]]
	var f: String = m.pays.keys()[0]; return 1 if l[0] == f and l[1] == f else 0
func mood() -> float: return clampf(1.0 + (m.back * bank.i - bank.o) / maxf(1.0, 60.0 * bank.get("s", .2)), .30, 2.4) ## over one, and it owes somebody
func pull(held: Array, stake: float) -> Dictionary: ## {to: stops, x: stakes won, holds, nudges, trail}
	bank.i += stake; bank.s = stake; var k := mood(); var free := []; for i in 3: if not held[i]: free.append(i)
	var o := {nudges = 0, holds = false, trail = 0}; var want := ""
	if free.size() == 3 and R.randf() < .115 * k:
		var ks: Array = m.pays.keys(); var w := []; for s in ks: w.append(k * (1.0 if m.pays[s] < 40 else k) / pow(m.pays[s], 1.12))
		want = ks[_pick(w)]
	for i in free: var s: Array = m.strip[i]; stop[i] = s.find(want, R.randi() % s.size()) if want != "" else R.randi() % s.size(); if stop[i] < 0: stop[i] = s.find(want)
	if want == "" and free.size() == 3: # not this time, so don't land one by accident either
		var g := 0
		while pays(line()) > 1 and g < 9: stop[2] = (stop[2] + 1) % m.strip[2].size(); g += 1
	var x := pays(line()); o.x = x
	if x == 0:
		var l := line(); var pair: bool = l[0] == l[1] or l[1] == l[2] or l[0] == l[2]
		if free.size() == 3 and R.randf() < (.55 if pair else .10): o.holds = true
		elif R.randf() < .16 * minf(k, 1.4): o.nudges = [1, 1, 2, 2, 3, 4][R.randi() % 6]
	if m.feat == "board" and R.randf() < .5: o.trail = R.randi_range(1, 3)
	return o
func paid(v: float) -> void: bank.o += v
func _pick(w: Array) -> int:
	var t := 0.0; for v in w: t += v
	var q := R.randf() * t; for i in w.size(): q -= w[i]; if q <= 0.0: return i
	return w.size() - 1
func best_nudge(n: int) -> Array: ## the best that can be done with that many, for whoever can see it: [reel, times, pays]
	var b := [-1, 0, 0]
	for i in 3:
		for k in range(1, n + 1): var l := line(); l[i] = at(i, -k); var p := pays(l); if p > b[2]: b = [i, k, p]
	return b
## The rummage board: twelve pockets round the bag. Roll, walk, take it or go again
const BOARD := [["cash", 2], ["nudge", 0], ["cash", 5], ["lose", 0], ["cash", 3], ["x2", 0], ["cash", 10], ["lose", 0], ["cash", 4], ["safe", 0], ["cash", 25], ["lose", 0]]
const LADDER := [1, 2, 4, 8, 15, 30, 60, 120]

# ------------------------------------------------------------------ Take the Tin
func shuffle() -> Array:
	var l: Array = m.tins.duplicate(); for i in range(l.size() - 1, 0, -1): var j := R.randi() % (i + 1); var t = l[i]; l[i] = l[j]; l[j] = t
	return l
func offer(left: Array, round_: int) -> float: # the man in the hat never offers what it's worth. Not at first
	var s := 0.0; for v in left: s += v
	return snappedf(s / left.size() * [.55, .68, .80, .92, 1.0][mini(round_, 4)] * tin_k(), .01)
func tin_k() -> float: return 1.0
