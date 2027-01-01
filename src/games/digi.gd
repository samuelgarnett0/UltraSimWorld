class_name Digi
extends Fruity
## The machines that are all screen: video poker, the wheel, twenty-one, keno, bingo and the pub quiz. Same cabinet, same note slot, same ears in the office.
const GAME := {
	vpoker = {name = "JACK THE LAD", maker = "KOBO ELECTRONICS", stakes = [.2, .5, 1.0, 2.0, 5.0], back = .97, hue = "1f3f9a", blurb = "JACKS OR BETTER GETS YOUR MONEY BACK", tx = ["Five cards. Tap the ones worth keeping, then draw.", "Any win can be doubled: beat the house's card with one of four."]},
	vroul = {name = "THE NIGHT WHEEL", maker = "TIDEWATER GAMING", stakes = [.2, .5, 1.0, 5.0, 10.0], back = .97, hue = "0f5a4a", blurb = "TAP THE TABLE TO BET", tx = ["One zero. A number pays 35 to 1, a dozen or a column 2 to 1, the outside evens.", "Every tap puts one more stake down. REBET repeats the last lot."]},
	vbj = {name = "STICK OR TWIST", maker = "BALDWIN", stakes = [.5, 1.0, 2.0, 5.0, 10.0], back = .98, hue = "14603f", blurb = "BLACKJACK PAYS 3 TO 2", tx = ["Get nearer to 21 than the house. It stands on 17.", "DOUBLE puts the same again on for one more card."]},
	keno = {name = "LUCKY LIFEBOAT", maker = "TIDEWATER GAMING", stakes = [.2, .5, 1.0, 2.0], back = .92, hue = "7a2a8a", blurb = "PICK TWO TO EIGHT NUMBERS", tx = ["Forty in the boat, ten come out. Pick two to eight and hope.", "The list on the right says what each catch pays."]},
	bingo = {name = "EYES DOWN", maker = "BALDWIN", stakes = [.2, .4, 1.0, 2.0], back = .91, hue = "c03a6a", blurb = "FOUR CARDS, TWENTY-SIX BALLS", tx = ["Your stake covers four cards. Twenty-six balls out of sixty.", "Best shape on each card pays. NEW CARDS if you don't like the look of them."]},
	quiz = {name = "NOBODY LIKES A SMARTARSE", maker = "PIKE & SON", stakes = [.5, 1.0, 2.0], back = .0, hue = "1f5f8a", blurb = "TEN QUESTIONS. NO PHONES", tx = ["Ten questions, twelve seconds each. From the third you can take the money.", "One wrong and it's gone. SKIP and 50:50 work once each."]}}
const PAYS := [["ROYAL FLUSH", 400], ["STRAIGHT FLUSH", 50], ["FOUR OF A KIND", 25], ["FULL HOUSE", 9], ["FLUSH", 5], ["STRAIGHT", 4], ["THREE OF A KIND", 3], ["TWO PAIR", 2], ["JACKS OR BETTER", 1]]
const KENO := {2: {2: 16.0}, 3: {2: 2.5, 3: 48.0}, 4: {2: 1.0, 3: 9.0, 4: 150.0}, 5: {2: .5, 3: 4.0, 4: 28.0, 5: 500.0}, 6: {3: 2.0, 4: 14.0, 5: 110.0, 6: 2000.0}, 7: {3: 1.0, 4: 7.0, 5: 45.0, 6: 400.0, 7: 5000.0}, 8: {4: 5.0, 5: 24.0, 6: 130.0, 7: 1200.0, 8: 10000.0}}
const SHAPE := [["FULL HOUSE", 1500], ["TWO LINES", 120], ["CROSS", 18], ["LINE", 12], ["ZIGZAG", 14], ["CORNERS", 8]]
const LADDER := [0.0, 0.0, 1.0, 1.5, 2.5, 4.0, 6.0, 9.0, 14.0, 25.0]
var deck := []; var hand := []; var keep := [false, false, false, false, false]; var shown_t := []; var line_ := -1; var foe := []; var four := []; var pick4 := -1; var rounds := 0
var bets := {}; var last_ := {}; var spin_t := -1.0; var num := 0; var past := []; var wheel_ := 0.0; var from_a := 0.0
var foe_up := false; var dbl := false; var answer_ := ""
var picks := []; var out_ := []; var boards := []; var got := []
var q := []; var opts := []; var qn := 0; var clock_q := 0.0; var gone_ := []; var skip_ := true; var half_ := true; var right_ := -1; var guess := -1; var asked := []
static var tex: Texture2D; static var wtex: Texture2D
func stakes() -> Array:
	if id == "quiz": return s.m.stakes
	var o: Array = s.m.stakes.filter(func(v): return v <= ven.most); if o.is_empty(): o = [s.m.stakes[0]]
	return o + ven.more.filter(func(v): return v > o[-1])

func _load(k: String) -> void:
	id = k; Au.warm(k); s = Slot.new("geezer"); s.m = (GAME[k] as Dictionary).duplicate(); s.m.kind = "digi"; s.m.skin = "video"; trail = 0; si = 1 if k != "quiz" else 0
	if tex == null: tex = load("res://assets/slots/cards.webp"); wtex = load("res://assets/slots/wheel.webp")
	for z in list: logo[z] = load("res://assets/slots/logo_%s.webp" % z)
	if not bg.has(k): bg[k] = load("res://assets/slots/bg_%s.webp" % k)
	if cab: cab.queue_free()
	if shown: shown.queue_free()
	Cab.made = s.m.maker; cab = _cab("video", Color(s.m.hue).lightened(.25), bg[k]); cab.face.over(_front); cab.size = Vector2i(size * _sharp()); add_child(cab); shown = TextureRect.new(); shown.texture = cab.get_texture(); shown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; shown.mouse_filter = Control.MOUSE_FILTER_IGNORE; shown.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(shown); move_child(shown, 1)
	msg = s.m.blurb; won = []; fs = {}; mode = ""; banner = []; picks = []; out_ = []; bets = {}; hand = []; foe = []; q = []; grid = []; if k == "bingo": _cards()
	if k == "vpoker": deck = Pack.shoe(1, s.R)
	_deck()
func _deck() -> void:
	for k in cab.btn: cab.btn[k].node.queue_free()
	cab.btn.clear(); var red := Color("e8323c"); var yel := Color("f2b51c"); var blu := Color("2f7fd6"); var grn := Color("2fae6a"); var gry := Color("7d8aa0"); var l: Array = [["collect", "COLLECT", .075, .145, blu], ["note", "NOTE", .20, .095, gry]]
	match id:
		"vpoker":
			for i in 5: l.append(["h%d" % i, "HOLD", .305 + i * .102, .094, yel])
			l.append(["double", "DOUBLE", .812, .10, grn])
		"vroul": l.append_array([["info", "RULES", .32, .12, gry], ["stake", "CHIP", .45, .12, yel], ["clear", "CLEAR", .58, .12, gry], ["again", "REBET", .72, .14, grn]])
		"vbj": l.append_array([["info", "RULES", .32, .12, gry], ["stake", "STAKE", .45, .12, yel], ["double", "DOUBLE", .59, .13, grn], ["hit", "TWIST", .74, .145, grn]])
		"keno": l.append_array([["stake", "STAKE", .315, .115, yel], ["clear", "CLEAR", .44, .115, gry], ["lucky", "LUCKY DIP", .585, .155, grn], ["auto", "AUTO", .735, .115, grn]])
		"bingo": l.append_array([["info", "RULES", .315, .115, gry], ["stake", "STAKE", .44, .115, yel], ["lucky", "NEW CARDS", .585, .155, grn], ["auto", "AUTO", .735, .115, grn]])
		"quiz": l.append_array([["info", "RULES", .32, .12, gry], ["stake", "STAKE", .45, .12, yel], ["half", "50:50", .59, .13, grn], ["skip", "SKIP", .73, .13, grn]])
	for e in l: cab.button(e[0], e[1], e[2], e[3], e[4])
	if list.size() > 1 and id != "vpoker": cab.button("games", "GAMES", .822, .075, gry)
	cab.button("go", "START", .925, .165, red, true)
	if cab is WebCab: cab.button("stake", "STAKE", 0, 0, yel); _web_deck()
	_lights()
func _lights() -> void:
	if cab == null: return
	for k in ["less", "more"]: cab.lit(k, not busy and mode == "" and (si > 0 if k == "less" else si < stakes().size() - 1))
	var idle := not busy and mode == ""; cab.lit("collect", (credit > 0.0 and idle) or mode in ["won", "double"] or (mode == "ask" and pot > 0.0), mode in ["won", "double"]); for k in ["note", "stake", "clear", "lucky", "games", "info"]: cab.lit(k, idle)
	cab.lit("again", idle and bets.is_empty() and not last_.is_empty()); cab.lit("auto", true, auto_ > 0); var g := "START"
	match id:
		"vpoker":
			for i in 5: cab.lit("h%d" % i, mode == "hold", mode == "hold" and not keep[i]); cab.label("h%d" % i, "HELD" if keep[i] and mode == "hold" else "HOLD")
			cab.lit("double", mode == "won", true); g = "DRAW" if mode == "hold" else "DEAL"
		"vbj": cab.lit("hit", mode == "play", true); cab.lit("double", mode == "play" and hand.size() == 2); g = "STICK" if mode == "play" else "DEAL"
		"vroul": g = "SPIN"
		"quiz": cab.lit("half", mode == "ask" and half_); cab.lit("skip", mode == "ask" and skip_)
	cab.label("go", g); cab.lit("go", true, mode in ["hold", "play"])
func _spend(v: float) -> bool: ## out of the credit, and nowhere else
	if credit < v - .001: _short(v); return false
	credit = snappedf(credit - v, .01); staked += v; G.s.stats.casino -= v; G.add_xp("gambling", 2 + int(minf(v, 5.0) * 2)); return true
func _paid(v: float, k: String) -> void: ## credit it, with as much noise as it deserves
	win = v; if v <= 0.0: Au.play("back", .8, -8); return
	_credit(v); _count(v); var x := v / maxf(stake(), .01); Au.reel(id, "big" if x >= 10.0 else "bonus", 1.0, -3); cab.win_lit = 1.2; _coins(int(clampf(x * 2.0, 3, 50))); if x >= 10.0: _shout(k, G.gbp(v), GOLD, 2.0)
	if x >= 100.0: G.s.flags.jackpot = 1; Feats.check()
func _count(v: float) -> void: var a := tally; var t := 0.0; while t < 1.0 and not gone and is_inside_tree(): t = minf(1.0, t + get_process_delta_time() / .6); tally = lerpf(a, v, t); await get_tree().process_frame
func push(k: String) -> void:
	if not cab.btn[k].on and k != "go": return
	match k:
		"clear": 
			for b in bets: _credit(bets[b])
			staked -= _all(); bets = {}; picks = []; out_ = []; msg = s.m.blurb
		"again":
			for b in last_.duplicate():
				if not _spend(last_[b]): break
				bets[b] = last_[b]
		"lucky":
			if id == "bingo": _cards()
			else:
				var n := picks.size() if picks.size() >= 2 else 6; picks = []; out_ = []
				while picks.size() < n: var v := s.R.randi_range(1, 40); if not v in picks: picks.append(v)
			Au.play("beep", 1.3, -6)
		"double": if id == "vbj": answer_ = "double"
		else: _double()
		"hit": answer_ = "hit"
		"half": _half()
		"skip": skip_ = false; answer_ = "skip"
		_:
			if k.begins_with("h") and id == "vpoker": var i := int(k.substr(1)); keep[i] = not keep[i]; Au.play("beep", 1.2 if keep[i] else .9, -6)
			else: super.push(k); return
	_lights()
func _collect() -> void:
	if id == "quiz" and mode == "ask":
		if pot > 0.0: answer_ = "take"
	elif mode in ["won", "double"]:
		if pick4 >= 0: return
		var p := pot; pot = 0.0; mode = ""; msg = "%s BANKED" % G.gbp(p); _paid(p, "WINNER"); _lights()
	elif not busy and credit > 0.0: left.emit()
func _out() -> void:
	for b in bets: if not busy: _credit(bets[b])
	bets = {}; super._out()
func _keep() -> void: pass
func go() -> void:
	if id == "quiz" and mode == "ask": return
	if id == "vbj" and mode == "play": answer_ = "stick"; return
	if id == "vpoker" and mode == "hold": _draw_(); return
	if mode in ["won", "double"]: _collect()
	if busy: skip = true; return
	if id == "keno" and picks.size() < 2: msg = "PICK AT LEAST TWO, OR LUCKY DIP"; Au.play("no"); auto_ = 0; _lights(); return
	if id == "vroul":
		if bets.is_empty(): msg = "NOTHING ON THE TABLE"; Au.play("no"); return
	elif id == "quiz" and _barred(): msg = "SMARTARSES: COME BACK TOMORROW"; Au.play("no"); return
	elif not _spend(stake()): auto_ = 0; _lights(); return
	busy = true; skip = false; win = 0.0; tally = 0.0; banner = []; _lights()
	match id:
		"vpoker": await _deal()
		"vroul": await _wheel_()
		"vbj": await _pontoon()
		"keno": await _keno()
		"bingo": await _bingo()
		"quiz": await _quiz()
	if gone: return
	if id != "vpoker": busy = false
	_save(); _lights(); if auto_ > 0: auto_ -= 1; if auto_ > 0 and await W(.7): if auto_ > 0 and not busy: go()
	_lights()
func T2(d: float) -> bool: return await W(d * (.25 if skip else 1.0))
func _all() -> float: return bets.values().reduce(func(a, v): return a + v, 0.0)
## ------------------------------------------------------------ poker
static func rank(h: Array) -> int: ## which row of PAYS, or -1
	var v := Pack.five(h); if v[0] == 1: return 8 if v[1] >= 11 else -1
	return 9 - v[0] if v[0] > 0 else -1
func _deal() -> void:
	deck = Pack.shoe(1, s.R); hand = []; shown_t = []; keep = [false, false, false, false, false]; line_ = -1; msg = ""; four = []; foe = []; rounds = 0
	for i in 5: hand.append(deck.pop_back()); shown_t.append(clock); Au.play("card", 1.05, -5); if not await T2(.12): return
	line_ = rank(hand); msg = PAYS[line_][0] if line_ >= 0 else "TAP THE ONES TO KEEP"; busy = false; mode = "hold"; _lights()
func _draw_() -> void:
	mode = ""; busy = true; skip = false; _lights()
	for i in 5: if not keep[i]: hand[i] = deck.pop_back(); shown_t[i] = clock; Au.play("card", 1.05, -5); if not await T2(.15): return
	if not await T2(.25): return
	line_ = rank(hand); if line_ < 0: msg = "NO GOOD. HAVE ANOTHER"; win = 0.0; Au.play("back", .8, -8); busy = false; _lights(); return
	pot = PAYS[line_][1] * stake(); msg = "%s   %s" % [PAYS[line_][0], G.gbp(pot)]; mode = "won"; busy = false; Au.play("good"); _lights(); if line_ < 3: _collect()
func _double() -> void: ## one of four, against the house's
	if mode != "won": return
	mode = "double"; msg = "BEAT THIS. PICK ONE"; deck = Pack.shoe(1, s.R); foe = [deck.pop_back()]; four = []; pick4 = -1; for i in 4: four.append(deck.pop_back())
	Au.play("open"); _lights()
func _pick4(i: int) -> void:
	if mode != "double" or pick4 >= 0: return
	pick4 = i; busy = true; Au.play("card", 1.05, -5); if not await W(.7): return
	var v := func(c: Array) -> int: return 14 if c[0] == 1 else c[0]
	var d: int = v.call(four[i]) - v.call(foe[0]); if d > 0: pot *= 2.0; rounds += 1; msg = "DOUBLED. %s" % G.gbp(pot); Au.play("good", 1.0 + rounds * .1)
	elif d == 0: msg = "LEVEL. NOBODY MOVES"; Au.play("beep")
	else: pot = 0.0; msg = "HOUSE WINS IT"; Au.play("no")
	if not await W(1.1): return
	busy = false; four = []; foe = []; pick4 = -1; mode = "won" if pot > 0.0 else ""; if pot > 0.0 and rounds >= 5: _collect()
	_lights()
## ------------------------------------------------------------ the wheel
func _cell(n: int) -> Rect2: return Rect2(474, 86, 50, 300) if n == 0 else Rect2(526 + (n - 1) / 3 * 48.5, 86 + (2 - (n - 1) % 3) * 100, 46.5, 98)
func _spots() -> Array:
	var o := []; for i in 3: o.append(["col%d" % (i + 1), Rect2(1110, 86 + (2 - i) * 100, 56, 98), "2:1"]); o.append(["doz%d" % (i + 1), Rect2(526 + i * 194, 390, 192, 62), ["1ST 12", "2ND 12", "3RD 12"][i]])
	for i in 6: o.append([["low", "even", "red", "black", "odd", "high"][i], Rect2(526 + i * 97, 456, 95, 72), ["1-18", "EVEN", "", "", "ODD", "19-36"][i]])
	return o
func _wheel_() -> void:
	num = s.R.randi() % 37; last_ = bets.duplicate(); msg = "NO MORE BETS"; spin_t = 0.0; var tk := 0.0
	while spin_t < 1.0:
		if gone or not is_inside_tree(): return
		await get_tree().process_frame; spin_t = minf(1.0, spin_t + get_process_delta_time() / (1.4 if skip else 4.2)); tk -= get_process_delta_time(); if tk < 0.0: tk = .05 + spin_t * .22; Au.reel(id, "stop", 1.1 + randf() * .3, -8)
	past.push_front(num); if past.size() > 10: past.pop_back()
	msg = "%d %s" % [num, "GREEN" if num == 0 else ("RED" if num in Felt.REDS else "BLACK")]; var v := 0.0; for b in bets: v += bets[b] * Felt.rpays(b, num)
	bets = {}; _paid(snappedf(v, .01), "NUMBER %d" % num); if not await T2(.8): return
## ------------------------------------------------------------ twenty-one
func _pontoon() -> void:
	deck = Pack.shoe(2, s.R); hand = []; foe = []; foe_up = false; dbl = false; msg = ""; shown_t = []
	for i in 2:
		hand.append(deck.pop_back()); Au.play("card", 1.05, -5); if not await T2(.16): return
		foe.append(deck.pop_back()); Au.play("card", 1.05, -5); if not await T2(.16): return
	var nat := Pack.total(hand) == 21; var st := stake()
	while not nat and Pack.total(hand) < 21 and not dbl:
		mode = "play"; answer_ = ""; _lights(); while answer_ == "": 
			if gone or not is_inside_tree(): return
			await get_tree().process_frame
		if answer_ == "stick": break
		if answer_ == "double": if not _spend(st): continue
		if answer_ == "double": dbl = true
		hand.append(deck.pop_back()); Au.play("card", 1.05, -5); if not await T2(.3): return
	mode = ""; _lights(); foe_up = true; Au.play("card", 1.05, -5); if not await T2(.4): return
	var me := Pack.total(hand)
	while me <= 21 and not nat and Pack.total(foe) < 17: foe.append(deck.pop_back()); Au.play("card", 1.05, -5); if not await T2(.45): return
	var it := Pack.total(foe); var hn := it == 21 and foe.size() == 2; if dbl: st *= 2.0
	if nat and not hn: msg = "BLACKJACK"; _paid(st * 2.5, "BLACKJACK")
	elif me > 21: msg = "BUST ON %d" % me; _paid(0.0, "")
	elif hn and not nat or it <= 21 and it > me: msg = "%d BEATS %d" % [it, me]; _paid(0.0, "")
	elif it == me: msg = "LEVEL. MONEY BACK"; _paid(st, "")
	else: msg = "HOUSE BUSTS" if it > 21 else "%d BEATS %d" % [me, it]; _paid(st * 2.0, "")
	if not await T2(.5): return
## ------------------------------------------------------------ keno
func _krect(n: int) -> Rect2: return Rect2(122 + (n - 1) % 8 * 82, 142 + (n - 1) / 8 * 86, 78, 80)
func _keno() -> void:
	out_ = []; msg = ""; var pool := range(1, 41); var hit := 0
	for i in 10:
		var v: int = pool.pop_at(s.R.randi() % pool.size()); out_.append(v); if v in picks: hit += 1; Au.tone(id, hit - 1, -2)
		else: Au.reel(id, "stop", .9 + i * .03, -4)
		if not await T2(.24): return
	var p: float = KENO[picks.size()].get(hit, 0.0) * stake(); msg = "%d OUT OF %d" % [hit, picks.size()]; _paid(p, "%d CAUGHT" % hit)
## ------------------------------------------------------------ bingo
func _cards() -> void:
	boards = []; out_ = []; got = ["", "", "", ""]; for b in 4: # five columns, twelve numbers to each, as they hang in the hall
		var c := []; for r in 3: c.append([0, 0, 0, 0, 0])
		for x in 5: var l := range(x * 12 + 1, x * 12 + 13); for r in 3: c[r][x] = l.pop_at(s.R.randi() % l.size())
		boards.append(c)
	msg = s.m.blurb
static func shape(c: Array, out: Array) -> int: ## which of SHAPE, or -1
	var h := func(r: int, x: int) -> bool: return c[r][x] in out
	var rows := range(3).filter(func(r): return range(5).all(func(x): return h.call(r, x))).size()
	if rows == 3: return 0
	if rows == 2: return 1
	if h.call(0, 0) and h.call(0, 4) and h.call(1, 2) and h.call(2, 0) and h.call(2, 4): return 2
	if h.call(0, 0) and h.call(1, 1) and h.call(2, 2) and h.call(1, 3) and h.call(0, 4): return 4
	if rows == 1: return 3
	return 5 if h.call(0, 0) and h.call(0, 4) and h.call(2, 0) and h.call(2, 4) else -1
const CALL := {1: "KELLY'S EYE", 2: "ONE LITTLE DUCK", 3: "CUP OF TEA", 4: "KNOCK AT THE DOOR", 5: "MAN ALIVE", 7: "LUCKY", 8: "GARDEN GATE", 9: "DOCTOR'S ORDERS", 11: "LEGS ELEVEN", 13: "UNLUCKY FOR SOME", 16: "NEVER BEEN KISSED", 21: "KEY OF THE DOOR", 22: "TWO LITTLE DUCKS", 26: "PICK AND MIX", 30: "DIRTY GERTIE", 39: "STEPS", 44: "DROOPY DRAWERS", 45: "HALFWAY THERE", 50: "HALF A CENTURY", 55: "SNAKES ALIVE", 57: "HEINOUS VARIETY", 59: "BRIGHTON LINE", 60: "FIVE DOZEN"}
func _bingo() -> void:
	out_ = []; got = ["", "", "", ""]; msg = ""; var pool := range(1, 61); var tot := 0.0
	for i in 26:
		var v: int = pool.pop_at(s.R.randi() % pool.size()); out_.append(v); msg = CALL.get(v, ""); Au.reel(id, "stop", .9 + (v % 12) * .03, -3); var fresh := false
		for b in 4: var z := shape(boards[b], out_); if z >= 0 and got[b] != SHAPE[z][0]: got[b] = SHAPE[z][0]; fresh = true
		if fresh: Au.play("good", 1.1)
		if not await T2(.34 if CALL.has(v) else .24): return
	for b in 4: var z := shape(boards[b], out_); if z >= 0: tot += SHAPE[z][1] * stake() * .25
	msg = "HOUSE!" if "FULL HOUSE" in got else ("%d OF YOUR CARDS PAID" % got.filter(func(z): return z != "").size() if tot > 0.0 else "NOT THIS TIME"); _paid(snappedf(tot, .01), "HOUSE!")
## ------------------------------------------------------------ the quiz
func _barred() -> bool: var a: Array = G.s.flags.get("smart", [0, 0.0]); return int(a[0]) == int(G.s.day) and a[1] >= 40.0
func _orect(i: int) -> Rect2: return Rect2(130 + (i % 2) * 520, 372 + (i / 2) * 104, 500, 90)
func _quiz() -> void:
	qn = 0; pot = 0.0; skip_ = true; half_ = true; asked = []
	while qn < 10:
		var pile: Array = Trivia.Q[mini(2, qn / 3) if qn < 9 else 2].filter(func(z): return not z[0] in asked); q = pile[s.R.randi() % pile.size()]; asked.append(q[0]); opts = [1, 2, 3, 4]; for i in range(3, 0, -1): var j := s.R.randi() % (i + 1); var t = opts[i]; opts[i] = opts[j]; opts[j] = t
		gone_ = []; right_ = -1; guess = -1; answer_ = ""; clock_q = 12.0 + Perk.p("ac_quiz", 5.0) + G.lvl("academics") * .05; mode = "ask"; msg = "QUESTION %d" % (qn + 1); _lights(); var last := 13
		while answer_ == "" and clock_q > 0.0:
			if gone or not is_inside_tree(): return
			await get_tree().process_frame; if info: continue
			clock_q -= get_process_delta_time(); if int(clock_q) < last and clock_q < 5.0: last = int(clock_q); Au.play("tick", 1.6, -4)
		if answer_ == "skip": continue
		if answer_ == "take": break
		right_ = opts.find(1); mode = "told"; _lights(); if guess == right_ and guess >= 0:
			G.add_xp("academics", 3 + qn); qn += 1; pot = LADDER[qn - 1] * stake(); msg = "CORRECT" if qn < 10 else "FULL MARKS"; Au.reel(id, "bonus", 1.0 + qn * .03); if not await W(1.0): return
		else:
			pot = 0.0; msg = "TIME'S UP" if guess < 0 else "WRONG"; Au.play("no"); if not await W(2.0): return
			break
	mode = ""; q = []; var p := pot; pot = 0.0; if p > 0.0: var a: Array = G.s.flags.get("smart", [0, 0.0]); G.s.flags.smart = [int(G.s.day), (a[1] if int(a[0]) == int(G.s.day) else 0.0) + p]; msg = "%d RIGHT" % qn; _paid(p, "SMARTARSE")
func _half() -> void: half_ = false; var l := range(4).filter(func(i): return opts[i] != 1); l.remove_at(s.R.randi() % 3); gone_ = l; Au.play("whoosh", 1.4)
## ------------------------------------------------------------ hands
func _touch(p: Vector2) -> void:
	if p.x > 850 and p.x < 1180 and p.y > 700 and p.y < 800:
		if not busy and mode == "": _restake()
	elif id == "vpoker":
		if mode == "hold": for i in 5: if _prect(i).has_point(p): cab.press("h%d" % i); push("h%d" % i)
		if mode == "double": for i in 4: if _prect(i + 1).has_point(p): _pick4(i)
	elif id == "vroul" and not busy:
		for n in 37: if _cell(n).has_point(p): _stick("n%d" % n)
		for z in _spots(): if (z[1] as Rect2).has_point(p): _stick(z[0])
	elif id == "keno" and not busy:
		for n in range(1, 41): if _krect(n).has_point(p):
			if n in picks: picks.erase(n)
			elif picks.size() < 8: picks.append(n)
			else: msg = "EIGHT IS THE LOT"; Au.play("no"); return
			out_ = []; Au.play("beep", 1.0 + picks.size() * .06, -6); msg = "%d PICKED" % picks.size()
	elif id == "quiz" and mode == "ask": for i in 4: if _orect(i).has_point(p) and not i in gone_: guess = i; answer_ = "go"; Au.play("ok")
func _stick(k: String) -> void: if _spend(stake()): bets[k] = bets.get(k, 0.0) + stake(); Au.play("chip", 1.0, -1); msg = "%s ON THE TABLE" % G.gbp(_all()); _lights()
func _process(d: float) -> void:
	super._process(d); wheel_ = fposmod(wheel_ + d * .35, TAU)
## ------------------------------------------------------------ what's on the screen
func _prect(i: int) -> Rect2: return Rect2(134 + i * 206, 330, 188, 263)
func _card(c: Control, k: Array, r: Rect2, up := 1.0, m := Color.WHITE) -> void: ## up: 0 back, 1 face, turning between
	var sx := absf(up * 2.0 - 1.0); var o := r.get_center(); var z := Rect2(o - Vector2(r.size.x * sx, r.size.y) * .5, Vector2(r.size.x * sx, r.size.y)); c.draw_rect(Rect2(z.position + Vector2(5, 7), z.size), Color(0, 0, 0, .35)); var at := Vector2(k[0] - 1, k[1]) if up > .5 else Vector2(13, 0); c.draw_texture_rect_region(tex, z, Rect2(at * Vector2(200, 280), Vector2(200, 280)), m)
func _pill(c: Control, r: Rect2, col: Color, line := Color(1, 1, 1, .35), w := 3.0) -> void: c.draw_rect(r, col); c.draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * .42)), Color(1, 1, 1, .08)); c.draw_rect(r, line, false, w)
func _front(c: Control) -> void: super._front(c)
func _face(c: Control) -> void:
	if s == null: return
	c.draw_texture_rect(bg[id], Rect2(0, 0, FW, FH), false)
	match id:
		"vpoker": _f_poker(c)
		"vroul": _f_wheel(c)
		"vbj": _f_21(c)
		"keno": _f_keno(c)
		"bingo": _f_bingo(c)
		"quiz": _f_quiz(c)
func _f_poker(c: Control) -> void:
	for i in 9: # the pay table, lit where he's landed
		var r := Rect2(134 + (i / 3) * 342, 84 + (i % 3) * 56, 328, 50); var on := i == line_ and (mode != "" or win > 0.0); _pill(c, r, Color("f2b51c", .95) if on else Color("12245c", .9), GOLD if on else Color("5f86d8", .5), 2.0); T(c, PAYS[i][0], r.position + Vector2(12, 34), 25, DKB if on else CREAM, false, 0); var v := G.gbp(PAYS[i][1] * stake()); T(c, v, Vector2(r.end.x - 12 - UI.F_TITLE.get_string_size(v, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x, r.position.y + 34), 25, DKB if on else GOLD, false, 0)
	_msg(c, 304, 40)
	if mode == "double" and not foe.is_empty():
		_card(c, foe[0], _prect(0)); T(c, "HOUSE", Vector2(228, 636), 30, COR); for i in four.size(): _card(c, four[i], _prect(i + 1), 1.0 if pick4 >= 0 else 0.0, Color.WHITE if pick4 in [-1, i] else Color(.55, .6, .75)); T(c, "?" if pick4 < 0 else ("YOURS" if pick4 == i else ""), Vector2(_prect(i + 1).get_center().x, 636), 30, GOLD)
		return
	for i in 5:
		var r := _prect(i)
		if i < hand.size():
			var t := clampf((clock - shown_t[i]) / .22, 0.0, 1.0); r.position.y += -18.0 if keep[i] and mode == "hold" else 0.0; _card(c, hand[i], r, t); if keep[i] and mode != "": c.draw_rect(r.grow(4), GOLD, false, 6.0); T(c, "HELD", Vector2(r.get_center().x, 646), 32, GOLD)
		else: _card(c, [1, 0], r, 0.0, Color(.75, .8, .95))
func _chip(c: Control, p: Vector2, v: float, r := 21.0) -> void:
	c.draw_circle(p + Vector2(2, 3), r, Color(0, 0, 0, .4), true, -1, true); c.draw_circle(p, r, GOLD, true, -1, true); c.draw_circle(p, r - 5, Color("c02a3a"), true, -1, true); for i in 6: var a := i * TAU / 6; c.draw_circle(p + Vector2(cos(a), sin(a)) * (r - 3), 3.0, CREAM, true, -1, true)
	var tx := ("%d" % int(v)) if v >= 1.0 and is_equal_approx(v, roundf(v)) else (("%dp" % roundi(v * 100)) if v < 1.0 else "%.1f" % v); T(c, tx, p + Vector2(0, 8), 22, CREAM, true, 0)
func _f_wheel(c: Control) -> void:
	var o := Vector2(288, 262); var wa := wheel_; c.draw_circle(o + Vector2(5, 8), 176, Color(0, 0, 0, .45), true, -1, true); c.draw_circle(o, 176, Color("3a2114"), true, -1, true); c.draw_arc(o, 172, 0, TAU, 90, GOLD, 5, true); c.draw_set_transform(o, wa); c.draw_texture_rect(wtex, Rect2(-160, -160, 320, 320), false); c.draw_set_transform(Vector2.ZERO)
	if spin_t >= 0.0: # the ball runs against the wheel, drops, and stays in its pocket
		var home := wa + Felt.WHEEL.find(num) * TAU / 37.0 - PI * .5; var k := spin_t; var a := home - pow(1.0 - k, 2.0) * 34.0; var r := lerpf(158.0, 122.0, smoothstep(.62, .95, k)) + absf(sin(k * 40.0)) * 9.0 * smoothstep(.62, .75, k) * (1.0 - smoothstep(.8, 1.0, k)); var p := o + Vector2(cos(a), sin(a)) * r; c.draw_circle(p + Vector2(2, 3), 8, Color(0, 0, 0, .5), true, -1, true); c.draw_circle(p, 8, Color.WHITE, true, -1, true)
	for i in past.size(): var z := Rect2(128 + (i % 5) * 65, 456 + (i / 5) * 62, 58, 54); _pill(c, z, _hue(past[i]), GOLD if i == 0 and not busy else Color(1, 1, 1, .3)); T(c, str(past[i]), z.get_center() + Vector2(0, 12), 32, CREAM, true, 0)
	var done := spin_t >= 1.0 and bets.is_empty() and not busy
	for n in 37: var r := _cell(n); c.draw_rect(r, _hue(n)); c.draw_rect(r, GOLD if done and n == num else Color(1, 1, 1, .45), false, 5.0 if done and n == num else 1.6); T(c, str(n), r.get_center() + Vector2(0, 11), 29, CREAM, true, 0)
	for z in _spots():
		var r: Rect2 = z[1]; _pill(c, r, Color("0f4a3a"), Color(1, 1, 1, .45), 1.6); if z[2] != "": T(c, z[2], r.get_center() + Vector2(0, 10), 27, CREAM, true, 0)
		else: var p := r.get_center(); c.draw_colored_polygon(PackedVector2Array([p + Vector2(-32, 0), p + Vector2(0, -24), p + Vector2(32, 0), p + Vector2(0, 24)]), Color("d8323c") if z[0] == "red" else Color("14161e")); c.draw_polyline(PackedVector2Array([p + Vector2(-32, 0), p + Vector2(0, -24), p + Vector2(32, 0), p + Vector2(0, 24), p + Vector2(-32, 0)]), CREAM, 2.0, true)
	for b in bets: var r: Rect2 = _cell(int(b.substr(1))) if b.begins_with("n") else (_spots().filter(func(z): return z[0] == b)[0][1]); _chip(c, r.get_center() + Vector2(0, 16), bets[b])
	_msg(c, 640 if past.size() > 5 else 610, 42)
func _hue(n: int) -> Color: return Color("1f8a56") if n == 0 else (Color("c8283a") if n in Felt.REDS else Color("191c28"))
func _f_21(c: Control) -> void:
	if msg == "": T(c, "BLACKJACK PAYS 3 TO 2     HOUSE STANDS ON 17", Vector2(640, 374), 30, Color(GOLD, .55), true, 0)
	for w_ in 2:
		var h: Array = foe if w_ == 0 else hand; var y := 84.0 if w_ == 0 else 416.0; var n := h.size(); var step := minf(150.0, 620.0 / maxf(1.0, n)); var x := 640.0 - (n - 1) * step * .5 - 80.0
		for i in n: _card(c, h[i], Rect2(x + i * step, y, 160, 224), 0.0 if w_ == 0 and i == 1 and not foe_up else 1.0)
		if n > 0: var t := Pack.total(h) if w_ == 1 or foe_up else Pack.total([h[0]]); T(c, "HOUSE" if w_ == 0 else "YOU", Vector2(216, y + 78), 34, Color("8fd0b0")); T(c, str(t), Vector2(216, y + 160), 84, GOLD if w_ == 1 else CREAM)
	if hand.is_empty(): for i in 2: _card(c, [1, 0], Rect2(480 + i * 170, 416, 160, 224), 0.0, Color(.7, .85, .8))
	if dbl: T(c, "DOUBLED", Vector2(1070, 540), 36, GOLD)
	_msg(c, 376, 46)
func _f_keno(c: Control) -> void:
	for i in 10: # what has come out, along the top
		var p := Vector2(158 + i * 71.5, 102); c.draw_circle(p, 29, Color(0, 0, 0, .4), true, -1, true); if i < out_.size(): var h: bool = out_[i] in picks; c.draw_circle(p, 28, GOLD if h else CREAM, true, -1, true); c.draw_circle(p + Vector2(-8, -10), 7, Color(1, 1, 1, .7), true, -1, true); T(c, str(out_[i]), p + Vector2(0, 11), 30, DKB, true, 0)
	for n in range(1, 41):
		var r := _krect(n); var p: bool = n in picks; var o: bool = n in out_; _pill(c, r, Color("f2b51c") if p and o else (Color("b0308a") if p else (Color("d8cdf0") if o else Color("34204e"))), GOLD if p else Color(1, 1, 1, .25), 4.0 if p else 1.6); T(c, str(n), r.get_center() + Vector2(0, 14), 38, DKB if o else CREAM, true, 0)
		if p and o: var g := .5 + .5 * sin(clock * 9.0 + n); c.draw_rect(r.grow(3 + g * 4), Color(GOLD, .8), false, 3.0)
	var x := 800.0; T(c, "YOU HAVE %d" % picks.size(), Vector2(990, 180), 34, GOLD); var t: Dictionary = KENO.get(clampi(picks.size(), 2, 8)); var hit := picks.filter(func(v): return v in out_).size(); var ks := t.keys(); ks.reverse()
	for i in ks.size(): var on: bool = ks[i] == hit and out_.size() == 10; var r := Rect2(x + 10, 206 + i * 62, 350, 54); _pill(c, r, Color("f2b51c") if on else Color("34204e"), Color(1, 1, 1, .3), 1.6); T(c, "CATCH %d" % ks[i], r.position + Vector2(16, 38), 30, DKB if on else CREAM, false, 0); var v := G.gbp(t[ks[i]] * stake()); T(c, v, Vector2(r.end.x - 14 - UI.F_TITLE.get_string_size(v, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x, r.position.y + 38), 30, DKB if on else GOLD, false, 0)
	T(c, msg, Vector2(445, 634), 38, GOLD if win > 0.0 else CREAM, true, 10, null, 600.0)
func _f_bingo(c: Control) -> void:
	for b in 4:
		var o := Vector2(418 + (b % 2) * 382, 78 + (b / 2) * 258); var g: String = got[b]; _pill(c, Rect2(o, Vector2(370, 246)), Color("fff3e2"), GOLD if g != "" else Color("7a1f44"), 6.0 if g != "" else 3.0); c.draw_rect(Rect2(o, Vector2(370, 34)), Color("c03a6a")); T(c, g if g != "" else "CARD %d" % (b + 1), o + Vector2(185, 27), 25, GOLD if g != "" else CREAM, true, 0)
		for r in 3: for x in 5:
			var z := Rect2(o + Vector2(6 + x * 72, 40 + r * 67), Vector2(69, 64)); var v: int = boards[b][r][x]; c.draw_rect(z, Color("ffe0ea") if (r + x) % 2 == 0 else Color("fffaf0")); c.draw_rect(z, Color("d88aa8"), false, 1.5); if v in out_: c.draw_circle(z.get_center(), 29, Color("e8407a", .92), true, -1, true); c.draw_circle(z.get_center() + Vector2(-9, -10), 6, Color(1, 1, 1, .5), true, -1, true)
			T(c, str(v), z.get_center() + Vector2(0, 13), 36, CREAM if v in out_ else DKB, true, 0)
	if not out_.is_empty(): var p := Vector2(256, 190); c.draw_circle(p + Vector2(5, 8), 92, Color(0, 0, 0, .4), true, -1, true); var col: Color = [Color("e8323c"), Color("2f7fd6"), Color("2fae6a"), Color("f2951c"), Color("8a4ad0")][(out_[-1] - 1) / 12]; c.draw_circle(p, 92, col, true, -1, true); c.draw_circle(p, 58, Color.WHITE, true, -1, true); c.draw_circle(p + Vector2(-34, -46), 15, Color(1, 1, 1, .55), true, -1, true); T(c, str(out_[-1]), p + Vector2(0, 26), 74, DKB, true, 0); T(c, "BALL %d OF 26" % out_.size(), Vector2(256, 324), 27, CREAM)
	else: T(c, "26", Vector2(256, 220), 120, Color(CREAM, .3)); T(c, "BALLS TO COME", Vector2(256, 262), 26, Color(CREAM, .5))
	for i in SHAPE.size(): var r := Rect2(122, 346 + i * 38, 272, 35); var on: bool = SHAPE[i][0] in got; _pill(c, r, Color("f2b51c") if on else Color("3a1428"), Color(1, 1, 1, .2), 1.4); T(c, SHAPE[i][0], r.position + Vector2(10, 26), 21, DKB if on else CREAM, false, 0); var v := G.gbp(SHAPE[i][1] * stake() * .25); T(c, v, Vector2(r.end.x - 10 - UI.F_TITLE.get_string_size(v, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x, r.position.y + 26), 21, DKB if on else GOLD, false, 0)
	T(c, msg, Vector2(790, 642), 38, GOLD if win > 0.0 else CREAM, true, 10, null, 760.0)
func _f_quiz(c: Control) -> void:
	for i in 10: var r := Rect2(126 + i * 103.5, 82, 98, 54); var on := i == qn and mode != ""; _pill(c, r, Color("f2b51c") if on else (Color("2fae6a") if i < qn and mode != "" else Color("14305a")), Color(1, 1, 1, .3), 1.6); T(c, G.gbp(LADDER[i] * stake()) if LADDER[i] > 0.0 else "FREE", r.get_center() + Vector2(0, 10), 26, DKB if on else CREAM, true, 0)
	if q.is_empty():
		Cab.sym(c, "blackhat", Rect2(540, 190, 200, 200)); T(c, "TEN QUESTIONS", Vector2(640, 460), 72, GOLD); T(c, msg, Vector2(640, 520), 36, CREAM, true, 8, null, 900.0); T(c, "TOP PRIZE %s" % G.gbp(LADDER[9] * stake()), Vector2(640, 590), 44, CREAM); return
	var k := clampf(clock_q / 12.0, 0.0, 1.0); c.draw_rect(Rect2(130, 152, 1020, 14), Color(0, 0, 0, .5)); c.draw_rect(Rect2(130, 152, 1020 * k, 14), COR if clock_q < 4.0 else GOLD)
	_pill(c, Rect2(130, 180, 1020, 172), Color("0f2448", .95), Color("6aa8e8"), 3.0); var f := UI.F_BOLD; var z := 46; while f.get_multiline_string_size(q[0], HORIZONTAL_ALIGNMENT_CENTER, 960, z).y > 130: z -= 2
	var hh := f.get_multiline_string_size(q[0], HORIZONTAL_ALIGNMENT_CENTER, 960, z).y; c.draw_multiline_string(f, Vector2(160, 266 - hh * .5 + f.get_ascent(z)), q[0], HORIZONTAL_ALIGNMENT_CENTER, 960, z, 3, CREAM)
	for i in 4:
		if i in gone_ and right_ < 0: continue
		var r := _orect(i); var col := Color("1c4f8a"); if right_ == i: col = Color("2fae6a")
		elif guess == i and right_ >= 0: col = Color("c8283a")
		_pill(c, r, col, GOLD if guess == i else Color(1, 1, 1, .45), 5.0 if guess == i else 2.0); T(c, "ABCD"[i], r.position + Vector2(38, 60), 46, GOLD, true, 0); T(c, q[opts[i]], r.position + Vector2(280, 58), 36, CREAM, true, 0, UI.F_BOLD, 400.0)
	T(c, msg, Vector2(640, 634), 40, GOLD if right_ >= 0 and guess == right_ else CREAM)
func _d_info(c: Control) -> void:
	c.draw_rect(Rect2(0, 0, FW, FH), Color(DKB, .95)); T(c, s.m.name, Vector2(640, 160), 64, GOLD); for i in 2: c.draw_multiline_string(UI.F_BOLD, Vector2(160, 290 + i * 150), s.m.tx[i], HORIZONTAL_ALIGNMENT_CENTER, 960, 38, 3, CREAM)
	T(c, ("GIVES BACK %d%% OVER TIME   " % roundi(s.m.back * 100.0) if s.m.back > 0.0 else "") + "TAP TO CLOSE", Vector2(640, 740), 28, Color("8fb0d6"), true, 0, UI.F_BOLD)
