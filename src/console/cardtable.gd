class_name CardTable
extends Vg
## Cauldron & Crown: a card game on a pub table. Build a deck of twenty, open tins, or take pot luck. The rules live in CcState.
## opt: cls, skill 0 to 1, auto, rival name, ranked
var s: CcState; var d_: CcState; var phase := "menu"; var page := "play"; var cls := "witch"; var foe := "knight"; var foe_n := ""; var sk := .5; var sel := {}; var drag := false; var dp := Vector2.ZERO; var ds := Vector2.ZERO; var things := []; var fl := []; var ghosts := []; var pos := {}; var wait_ := 0.0; var pre := {}; var post := []; var queue := []; var spot := {}; var tex := {}; var made := {}; var end_t := 0.0; var won := false; var hold := {}; var scroll := 0; var tin := []; var pot := {}; var quits := false; var hist := []; var shake := 0.0; var lastp := {}
static func rec() -> Dictionary:
	if not G.s.has("cc"):
		var own := {}; for c in CcData.START: for q in CcData.START[c]: own[q] = maxi(own.get(q, 0), CcData.START[c].count(q))
		G.s.cc = {own = own, decks = {witch = CcData.START.witch.duplicate(), knight = CcData.START.knight.duplicate(), smug = CcData.START.smug.duplicate()}, coins = 100, won = 0, lost = 0, cls = "witch", tins = 0, seen = false}
	return G.s.cc
func build() -> void:
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; shown.visible = false; modal = true; levels = true; hud.clip_contents = true; sk = o.get("skill", .5); cls = o.get("cls", rec().cls)
	for c in CcData.C: var f := "res://assets/games/c/%s.webp" % c; if ResourceLoader.exists(f): tex[c] = load(f)
	tex.wood = load("res://assets/games/t/sf_wood.png"); tune("battle", -22.0); if o.has("cls") or o.get("auto", false): deal()
func deal(deck := []) -> void:
	foe = o.get("foe", CcData.CLS.keys()[R.randi() % 3]); foe_n = o.get("rival", tags(1)[0]); var a: Array = deck if not deck.is_empty() else rec().decks[cls]; var b_: Array = CcData.START[foe].duplicate()
	if foes_at(sk) > .35: # better players own better cards
		var l := CcData.pool(foe).filter(func(q): return CcData.rar(q) != "c"); for i in int(foes_at(sk) * 9.0): var q: String = l[R.randi() % l.size()]; if b_.count(q) < (1 if CcData.rar(q) == "k" else 2): b_[R.randi() % b_.size()] = q
	s = CcState.fresh(cls, a, foe, b_, R.randi() % 2); phase = "swap"; made.keep = []; d_ = s.copy(); s.ev.clear(); sel.clear(); pos.clear(); hist.clear(); Au.play("ok"); if o.get("auto", false): _begin()
func _begin() -> void: # hand sorted: off we go
	var x: CcState.P = s.p[0]; for i in range(x.hand.size() - 1, -1, -1): if made.keep.has(i) and x.hand[i] != "tip": x.deck.insert(s.r.randi() % (x.deck.size() + 1), x.hand[i]); x.hand[i] = x.deck.pop_back()
	phase = "play"; wait_ = .4; s.ev.clear(); s.start(); _took("turn"); say("YOUR TURN" if s.turn == 0 else "%s GOES FIRST" % foe_n.to_upper(), UI.ACID, 1.1)
# ------------------------------------------------------------ every moment
func tick(d: float) -> void:
	shake = maxf(0.0, shake - d * 2.5); for f in fl: f.t -= d; f.p.y -= d * 34.0 * K()
	fl = fl.filter(func(f): return f.t > 0.0); for g in ghosts: g.t -= d
	ghosts = ghosts.filter(func(g): return g.t > 0.0)
	if phase == "end": end_t += d; return
	if phase == "tin": for q in tin: if q.on: q.t = minf(1.0, q.t + d * 3.5)
	if phase != "play": return
	if not pre.is_empty(): # something's on its way across the table
		pre.t += d; if pre.t < pre.n: return
		_land(); return
	if wait_ > 0.0: wait_ -= d; return
	if s.over >= 0: _whistle(); return
	if s.turn == 1 or o.get("auto", false):
		var m := s.best(foes_at(sk) if s.turn == 1 else o.get("mine", .5)); made.acts = made.get("acts", 0) + 1; if m.is_empty() or made.acts > 40: made.acts = 0; _end_turn()
		else: _go(m)
func _go(m: Array) -> void: ## do it, and work out what that looks like
	var was := s.turn; var from := Vector2.ZERO; var to := Vector2.ZERO; var t: Array = m[-1]; if not t.is_empty(): to = _at(t[0], t[1])
	s.ev.clear(); sel.clear(); match m[0]:
		"play": var id: String = s.p[was].hand[m[1]]; from = _hand_at(was, m[1]); pre = {k = "card", id = id, a = from, b = Vector2(size.x * .5, size.y * .46), t = 0.0, n = .30 if was == 0 else .75, side = was, to = to, aim = not t.is_empty()}; hist.push_front([was, id]); snd("dash", 1.4, -10.0)
		"power": pre = {k = "spark", a = _pow_at(was), b = to if to != Vector2.ZERO else _pow_at(was), t = 0.0, n = .28, side = was}; hist.push_front([was, d_.p[was].cls]); snd("confirm", 1.2, -8.0)
		"hit": var u: int = s.p[was].board[m[1]].uid if m[1] >= 0 else -1 - was; pre = {k = "hit", uid = u, a = _at(was, m[1]), b = to, t = 0.0, n = .20, side = was}
	if hist.size() > 7: hist.pop_back()
	s.act(m)
func _end_turn() -> void: sel.clear(); s.ev.clear(); s.finish(); _took("turn")
func _took(_w: String) -> void: pre = {k = "none", t = 0.0, n = .05}
func _land() -> void: ## it got there: numbers, bangs, and the table as it now is
	var was := pre; pre = {}; var busy := 0.0; var newp := s.copy(); newp.quiet = true; if was.k == "hit": snd("hit", R.randf_range(.8, 1.0), -4.0)
	for e in s.ev:
		var p := _uid_at(e[1], e[2]) if e.size() > 2 and e[2] is int else Vector2.ZERO
		match e[0]:
			"dmg": _float(p, "-%d" % e[3], UI.CORAL, 40); busy = .45; if e[3] >= 5 or e[2] == 0: shake = .5; snd("impact" if e[3] >= 5 else "hurt", 1.0, -6.0)
			"heal": _float(p, "+%d" % e[3], Color("8ce86a"), 34); busy = .35; snd("revive", 1.2, -10.0)
			"buff": _float(p, "+%d/+%d" % [e[3], e[4]], Color("ffd34d"), 28); busy = .4; snd("gem", 1.0, -9.0)
			"die": ghosts.append({p = p, t = .5, n = .5, id = _id_of(e[2])}); busy = .5; snd("kill", 1.1, -9.0)
			"pop": _float(p, "WARD", Color("ffe9a8"), 24); snd("ui", 1.6, -4.0); busy = .35
			"cold": _float(p, "FROZEN", Color("9fdcff"), 22); busy = .4
			"toad": _float(p, "RIBBIT", Color("8ce86a"), 24); busy = .5
			"zap", "leave": _float(p, "GONE", Color("c07aff"), 24); busy = .4
			"tired": _float(_at(e[1], -1) + Vector2(0, 40), "OUT OF CARDS", UI.CORAL, 22); busy = .6
			"burn": _float(_at(e[1], -1) + Vector2(0, 40), "HAND FULL", UI.CORAL, 22); busy = .4
			"put": snd("land", 1.0, -8.0); busy = maxf(busy, .25)
			"arm": snd("confirm", .8, -8.0)
			"turn": if s.no > 1: say("YOUR TURN" if e[1] == 0 else foe_n.to_upper(), UI.ACID if e[1] == 0 else Color("ff9a8a"), .9); busy = .7; snd("ui", 1.0, -4.0)
	d_ = newp; s.ev.clear(); wait_ = busy + (.35 if s.turn == 1 else .02)
func _float(p: Vector2, x: String, c: Color, z: float) -> void: fl.append({p = p + Vector2(R.randf_range(-8, 8), R.randf_range(-8, 8)) * K(), x = x, c = c, z = z, t = 1.0})
func _id_of(u: int) -> String:
	for q in d_.p: for m in q.board: if m.uid == u: return m.id
	return "bone"
# ------------------------------------------------------------ where everything is
func _row(side: int) -> float: return size.y * (.345 if side == 1 else .555)
func _at(side: int, i: int) -> Vector2:
	if i < 0: return Vector2(size.x * .5, 58 * K() if side == 1 else size.y - 198 * K())
	var n: int = d_.p[side].board.size(); return Vector2(size.x * .5 + (i - (n - 1) * .5) * minf(112 * K(), size.x * .70 / 6.0), _row(side))
func _uid_at(side: int, u: int) -> Vector2:
	if u <= 0: return _at(side, -1)
	for q in [d_, s]: for t in 2: for i in q.p[t].board.size(): if q.p[t].board[i].uid == u: return pos.get(u, _at(t, i))
	return pos.get(u, _at(side, -1))
func _pow_at(side: int) -> Vector2: return _at(side, -1) + Vector2(104 * K(), 6 * K())
func _hand_at(side: int, i: int) -> Vector2:
	var n: int = d_.p[side].hand.size(); if side == 1: return Vector2(size.x * .5 + (i - (n - 1) * .5) * 26 * K() - 210 * K(), 20 * K())
	return Vector2(size.x * .5 + (i - (n - 1) * .5) * minf(98 * K(), size.x * .62 / maxf(n, 1)), size.y - 36 * K() + absf(i - (n - 1) * .5) * 4 * K())
# ------------------------------------------------------------ thumbs
func mine() -> bool: return phase == "play" and s.turn == 0 and s.over < 0 and pre.is_empty() and not o.get("auto", false)
func _press(i: int, p: Vector2) -> void:
	if phase != "play": super._press(i, p); return
	if p.distance_to(_pz()) < 34.0 * K(): pause(); return
	ds = p; dp = p; drag = false; hold = {}; var q := _thing(p); if q.is_empty() or q[1] in ["done"]:
		if not q.is_empty() and mine(): _end_turn(); Au.play("ok")
		elif not sel.is_empty() and p.y < size.y - 130 * K(): _drop(p)
		else: sel.clear()
		return
	hold = {k = q[1], side = q[2], i = q[3], t = t}; if mine(): _tap(q[1], q[2], q[3])
func _drag(_i: int, p: Vector2, _r: Vector2) -> void:
	dp = p; if p.distance_to(ds) > 16.0 * K() and not sel.is_empty(): drag = true
func _lift(_i: int, p: Vector2) -> void:
	if phase == "play" and drag and mine(): _drop(p)
	drag = false; hold = {}
func _thing(p: Vector2) -> Array:
	for q in range(things.size() - 1, -1, -1): if (things[q][0] as Rect2).has_point(p): return things[q]
	return []
func _needs() -> Array: ## who the thing you've picked can be used on. [] none needed
	if sel.is_empty(): return []
	match sel.k:
		"hand": return s.targets(CcState.aim_of(CcData.C[s.p[0].hand[sel.i]].get("on", [])), 0)
		"pow": return s.targets(CcState.aim_of(CcData.CLS[cls].on), 0)
	return s.hits()
func _tap(k: String, side: int, i: int) -> void: ## a tap, or the A button
	if not mine(): return
	if k == "done": _end_turn(); return
	if not sel.is_empty() and k in ["min", "hero"]: var l := _needs(); if l.any(func(q): return q[0] == side and q[1] == i) and not (sel.k in ["min", "hero"] and side == 0): _use([side, i]); return
	if not sel.is_empty() and sel.k == k and sel.i == i and joyed: _use([]) if _needs().is_empty() else null; return
	if side == 1: sel.clear(); return
	match k:
		"hand": sel = {k = "hand", i = i} if s.can_play(i) else {}; if sel.is_empty(): _no("Not enough mana" if int(CcData.C[s.p[0].hand[i]].c) > s.p[0].mana else "Nothing to use that on")
		"min", "hero": sel = {k = k, i = i} if s.can_hit(i) else {}; if sel.is_empty() and k == "min": _no("Give it a turn" if s.p[0].board[i].fresh else "Not this turn")
		"pow": sel = {k = "pow", i = 0} if s.can_power() else {}; if not sel.is_empty() and _needs().is_empty(): _use([])
	if not sel.is_empty(): Au.play("tick")
func _no(x: String) -> void: if made.get("no", -9.0) < t - .6: made.no = t; _float(Vector2(size.x * .5, size.y * .72), x, Color.WHITE, 20); snd("downed", 1.8, -14.0)
func _drop(p: Vector2) -> void:
	if sel.is_empty() or not mine(): return
	var l := _needs(); var q := _thing(p); if not q.is_empty() and q[1] in ["min", "hero"] and l.any(func(z): return z[0] == q[2] and z[1] == q[3]): _use([q[2], q[3]]); return
	if l.is_empty() and p.y < size.y - 150 * K(): _use([]); return
	if sel.k == "hand" and CcData.C[s.p[0].hand[sel.i]].has("a") and not l.is_empty() and p.y < size.y - 150 * K(): return # still wants a target
	if drag: sel.clear()
func _use(t_: Array) -> void:
	var m := []; match sel.k:
		"hand": if s.can_play(sel.i): m = ["play", sel.i, t_]
		"pow": if s.can_power(): m = ["power", t_]
		_: if s.can_hit(sel.i): m = ["hit", sel.i, t_]
	if not m.is_empty(): _go(m)
func back() -> void:
	match phase:
		"play": sel.clear()
		"menu": if page != "play": page = "play"; zi = 0
		else: quit_()
		"tin": if tin.all(func(q): return q.on): phase = "menu"
		"end": _out()
func quit_() -> void:
	if phase in ["menu", "tin", "pot"]: finish({quit = true, seen = true}); return
	super.quit_()
# ------------------------------------------------------------ the end of it
func _whistle() -> void:
	if phase == "end": return
	phase = "end"; end_t = 0.0; zi = 0; won = s.over == 0; var r := rec(); r["won" if won else "lost"] += 1; made.coins = 40 if won else 15; if not pot.is_empty(): pot["w" if won else "l"] += 1; made.coins += 15 * int(won)
	r.coins += made.coins; r.seen = true; snd("level_up" if won else "downed"); if o.get("auto", false): _out()
func _out() -> void:
	if o.has("cls") or o.get("auto", false) or o.get("ranked", false): finish({win = won, k = int(won), d = int(not won), a = 0, score = [maxi(0, s.p[0].hp), maxi(0, s.p[1].hp)], turns = s.no, game = "cc", cls = cls, foe = foe_n, best = "You" if won else foe_n, mvp = won, secs = t}); return
	phase = "menu"; if not pot.is_empty(): page = "pot"; if pot.l >= 3 or pot.w >= 7: rec().coins += pot.w * 40; say("POT LUCK OVER", UI.ACID, 2.0, "%d wins   +%d farthings" % [pot.w, pot.w * 40]); pot = {}
# ------------------------------------------------------------ tins
func _open() -> void:
	var r := rec(); if r.coins < 100: _no("A tin is 100"); return
	r.coins -= 100; r.tins += 1; tin = []; var all := CcData.C.keys().filter(func(q): return not CcData.C[q].get("tok", false))
	for i in 5:
		var x := R.randf(); var w := "k" if x < .03 else ("e" if x < .12 else ("r" if x < .38 or i == 4 else "c")); var l := all.filter(func(q): return CcData.rar(q) == w and r.own.get(q, 0) < _most(q)); if l.is_empty(): l = all.filter(func(q): return CcData.rar(q) == w)
		var id: String = l[R.randi() % l.size()]; var dup: bool = r.own.get(id, 0) >= _most(id); if dup: r.coins += {c = 5, r = 15, e = 40, k = 120}[w]
		else: r.own[id] = r.own.get(id, 0) + 1
		tin.append({id = id, on = false, t = 0.0, dup = dup, new = r.own.get(id, 0) == 1 and not dup})
	phase = "tin"; zi = 0; snd("boss", 1.4, -8.0)
func _most(q: String) -> int: return 1 if CcData.rar(q) == "k" else 2
func _turnover(i: int) -> void: if not tin[i].on: tin[i].on = true; var w := CcData.rar(tin[i].id); snd({c = "coin", r = "gem", e = "level_up", k = "big_kill"}[w], 1.0, -5.0); if w == "k": shake = 1.0; say("CROWN CARD", CcData.RAR.k[1], 1.6, CcData.C[tin[i].id].n)
func _pot() -> void: pot = {cls = CcData.CLS.keys()[R.randi() % 3], deck = [], w = 0, l = 0, pick = []}; _offer(); page = "pot"; zi = 0
func _offer() -> void:
	var l := CcData.pool(pot.cls); pot.pick = []; while pot.pick.size() < 3: var q: String = l[R.randi() % l.size()]; if not q in pot.pick: pot.pick.append(q)
# ------------------------------------------------------------ drawing
func raw(c: Control, p: Vector2, x: String, z: int, col := Color.WHITE, al := 1, f: Font = null, out := 4) -> void:
	if f == null: f = UI.F_TITLE
	p.x -= f.get_string_size(x, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x * .5 * al; if out > 0: c.draw_string_outline(f, p, x, HORIZONTAL_ALIGNMENT_LEFT, -1, z, out, Color(.03, .03, .06, col.a * .9))
	c.draw_string(f, p, x, HORIZONTAL_ALIGNMENT_LEFT, -1, z, col)
static func words(q: String) -> String:
	var c: Dictionary = CcData.C[q]; var l := []; for w in c.get("kw", []): l.append(CcData.KW[w])
	return (", ".join(l) + (". " if l.size() > 0 and c.has("t") else "")) + str(c.get("t", ""))
func _round(p: Vector2, r: Vector2, cut: float) -> PackedVector2Array: ## a slab with its corners off
	return PackedVector2Array([p + Vector2(-r.x + cut, -r.y), p + Vector2(r.x - cut, -r.y), p + Vector2(r.x, -r.y + cut), p + Vector2(r.x, r.y - cut), p + Vector2(r.x - cut, r.y), p + Vector2(-r.x + cut, r.y), p + Vector2(-r.x, r.y - cut), p + Vector2(-r.x, -r.y + cut)])
func _badge(c: Control, p: Vector2, r: float, col: Color, x: String, z: int, tc := Color.WHITE) -> void: c.draw_circle(p, r + 2.5, Color(.03, .03, .06), true, -1, true); c.draw_circle(p, r, col, true, -1, true); c.draw_arc(p, r - 2, PI * 1.1, PI * 1.8, 12, col.lightened(.45), 2.5, true); raw(c, p + Vector2(0, z * .36), x, z, tc)
func card(c: Control, id: String, at_: Vector2, h: float, rot := 0.0, a := 1.0, lit := Color(0, 0, 0, 0), cost := -1) -> void: ## one card, h tall
	var q: Dictionary = CcData.C[id]; var k := h / 300.0; c.draw_set_transform(at_, rot, Vector2.ONE * k); var hue: Color = CcData.CLS[q.cls].col if q.has("cls") else Color("6a7a94"); var rr: Color = CcData.RAR[q.get("rar", "c")][1]
	if lit.a > 0.0: c.draw_colored_polygon(_round(Vector2.ZERO, Vector2(113, 158), 18), lit)
	c.draw_colored_polygon(_round(Vector2.ZERO, Vector2(106, 150), 16), Color(.05, .05, .09, a)); c.draw_colored_polygon(_round(Vector2.ZERO, Vector2(100, 144), 14), Color(hue.darkened(.25), a)); c.draw_colored_polygon(_round(Vector2(0, 82), Vector2(92, 54), 8), Color(Color("f3ead6"), a))
	if tex.has(id): c.draw_texture_rect(tex[id], Rect2(-88, -132, 176, 152), false, Color(1, 1, 1, a)) if false else c.draw_texture_rect_region(tex[id], Rect2(-88, -132, 176, 152), Rect2(0, 8, 192, 166), Color(1, 1, 1, a))
	c.draw_rect(Rect2(-88, -132, 176, 152), Color(0, 0, 0, a * .6), false, 3.0); c.draw_colored_polygon(PackedVector2Array([Vector2(-100, 8), Vector2(100, 2), Vector2(100, 32), Vector2(-100, 38)]), Color(hue.darkened(.55), a)); var f := UI.F_TITLE; var z := 24; while f.get_string_size(q.n, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x > 182: z -= 1
	raw(c, Vector2(0, 20 + z * .36), q.n, z, Color(1, 1, 1, a), 1, null, 3); var w := words(id); var fla: bool = w == ""; if fla: w = CcData.FLAV.get(id, "")
	if w != "": var zz := 19 if w.length() < 46 else 16; var n := f.get_multiline_string_size(w, HORIZONTAL_ALIGNMENT_CENTER, 166, zz).y; c.draw_multiline_string(UI.F_BOLD, Vector2(-84, 84 - n * .5 + zz * .8), w, HORIZONTAL_ALIGNMENT_CENTER, 168, zz, -1, Color(.12, .12, .2, a) if not fla else Color(.42, .36, .34, a))
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, -10) + Vector2(0, 46 - 8), Vector2(9, 37), Vector2(0, 46), Vector2(-9, 37)]), Color(rr, a)); var co: int = q.c if cost < 0 else cost; _badge(c, Vector2(-90, -134), 25, Color(Color("2f7fe0"), a), str(co), 32, Color(1, 1, 1, a))
	if q.has("a"): _badge(c, Vector2(-86, 132), 25, Color(Color("d8a02a"), a), str(int(q.a)), 32, Color(1, 1, 1, a)); _badge(c, Vector2(86, 132), 25, Color(Color("c83a3a"), a), str(int(q.h)), 32, Color(1, 1, 1, a))
	c.draw_set_transform(Vector2.ZERO)
func backs(c: Control, at_: Vector2, h: float, rot := 0.0) -> void: var k := h / 300.0; c.draw_set_transform(at_, rot, Vector2.ONE * k); c.draw_colored_polygon(_round(Vector2.ZERO, Vector2(106, 150), 16), Color("0f1220")); c.draw_colored_polygon(_round(Vector2.ZERO, Vector2(98, 142), 14), Color("5a2f7a")); c.draw_colored_polygon(_round(Vector2.ZERO, Vector2(82, 126), 40), Color("7a46a0")); pic(c, "star", Vector2.ZERO, 54, Color("ffd34d")); c.draw_set_transform(Vector2.ZERO)
func _oval(p: Vector2, r: Vector2, n := 28) -> PackedVector2Array:
	var l := PackedVector2Array(); for i in n: l.append(p + Vector2(cos(i * TAU / n) * r.x, sin(i * TAU / n) * r.y))
	return l
func _face_(c: Control, id: String, p: Vector2, r: Vector2, a := 1.0, wash := Color.WHITE) -> void:
	if not tex.has(id): return
	var l := _oval(p, r); var u := PackedVector2Array(); for q in l: u.append(Vector2(.5, .46) + (q - p) / r * Vector2(.42, .44))
	c.draw_polygon(l, PackedColorArray([Color(wash, a)]), u, tex[id])
func _minion(c: Control, m: CcState.M, p: Vector2, ready_: bool, lit: Color) -> void:
	var k := K(); var r := Vector2(42, 52) * k; if lit.a > 0.0: c.draw_colored_polygon(_oval(p, r + Vector2(8, 8) * k), lit)
	if "guard" in m.kw: c.draw_colored_polygon(PackedVector2Array([p + Vector2(-52, -54) * k, p + Vector2(0, -64) * k, p + Vector2(52, -54) * k, p + Vector2(50, 20) * k, p + Vector2(0, 68) * k, p + Vector2(-50, 20) * k]), Color("8a94a8")); c.draw_polyline(PackedVector2Array([p + Vector2(-52, -54) * k, p + Vector2(0, -64) * k, p + Vector2(52, -54) * k, p + Vector2(50, 20) * k, p + Vector2(0, 68) * k, p + Vector2(-50, 20) * k, p + Vector2(-52, -54) * k]), Color("d8e0ec"), 3 * k, true)
	c.draw_colored_polygon(_oval(p, r + Vector2(4, 4) * k), Color(.05, .05, .08)); c.draw_colored_polygon(_oval(p, r + Vector2(2, 2) * k), CcData.RAR[CcData.rar(m.id)][1].darkened(.2)); _face_(c, m.id, p, r - Vector2(1, 1) * k, 1.0, Color.WHITE if not m.cold else Color(.6, .85, 1.3)); if "hide" in m.kw: c.draw_colored_polygon(_oval(p, r), Color(.1, .1, .2, .5))
	if "ward" in m.kw: c.draw_colored_polygon(_oval(p, r + Vector2(9, 9) * k), Color(1, .92, .5, .26)); c.draw_arc(p, 0, 0, 1, 2, Color.WHITE); c.draw_polyline(_oval(p, r + Vector2(9, 9) * k), Color(1, .92, .5, .9), 2.5 * k, true)
	if m.cold: raw(c, p + Vector2(0, 6 * k), "FROZEN", int(14 * k), Color("dff4ff"))
	elif m.fresh and m.side == s.turn and not "rush" in m.kw and not ready_: raw(c, p - Vector2(0, 40 * k), "z z", int(15 * k), Color(1, 1, 1, .8))
	var x := 0; for w in m.kw: if w in ["leech", "venom", "twice", "rush"]: c.draw_circle(p + Vector2(-14 + x * 28, 50) * k, 12 * k, Color(.05, .05, .1, .9), true, -1, true); pic(c, {leech = "heal", venom = "drink", twice = "swap", rush = "run"}[w], p + Vector2(-14 + x * 28, 50) * k, 9 * k, {leech = Color("ff8a9a"), venom = Color("8ce86a"), twice = Color("7fd1ff"), rush = Color("ffd34d")}[w]); x += 1
	var b0: Dictionary = CcData.C[m.id]; _badge(c, p + Vector2(-36, 40) * k, 15 * k, Color("d8a02a"), str(m.a), int(21 * k), Color("8cff7a") if m.a > int(b0.a) else Color.WHITE); _badge(c, p + Vector2(36, 40) * k, 15 * k, Color("c83a3a"), str(m.h), int(21 * k), Color("ff9a8a") if m.h < m.mh else (Color("8cff7a") if m.h > int(b0.h) else Color.WHITE))
func _hero(c: Control, side: int, lit: Color) -> void:
	var k := K(); var p := _at(side, -1); var x: CcState.P = d_.p[side]; if shake > 0.0: p += Vector2(R.randf_range(-1, 1), R.randf_range(-1, 1)) * shake * 6 * k
	if pre.get("k", "") == "hit" and pre.uid == -1 - side: p = p.lerp(pre.b, sin(pre.t / pre.n * PI * .5) * .8)
	var r := 50 * k; if lit.a > 0.0: c.draw_circle(p, r + 9 * k, lit, true, -1, true)
	c.draw_circle(p, r + 4 * k, Color(.05, .05, .08), true, -1, true); c.draw_circle(p, r + 2 * k, CcData.CLS[x.cls].col, true, -1, true); _face_(c, x.cls, p, Vector2.ONE * (r - 2 * k), 1.0, Color.WHITE if not x.cold else Color(.6, .85, 1.3)); _badge(c, p + Vector2(38, 32) * k, 18 * k, Color("c83a3a"), str(maxi(0, x.hp)), int(25 * k), Color.WHITE if x.hp > 10 else Color("ffb0a0"))
	if x.wa > 0: _badge(c, p + Vector2(-38, 32) * k, 18 * k, Color("d8a02a"), str(x.wa), int(25 * k)); pic(c, "g_sword", p + Vector2(-80, 4) * k, 20 * k, Color("e8edf2")); raw(c, p + Vector2(-80, 40) * k, "x%d" % x.wd, int(16 * k), Color("c9d3e2"))
	var nm := "You" if side == 0 else foe_n; raw(c, p + (Vector2(-64, -30) if side == 0 else Vector2(146, 12)) * k, nm, int(17 * k), Color("f3ead6"), 2 if side == 0 else 0, UI.F_BOLD); things.append([Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2), "hero", side, -1])
	var w := _pow_at(side); var can: bool = side == 0 and mine() and s.can_power(); c.draw_circle(w, 31 * k, Color(.05, .05, .08), true, -1, true); c.draw_circle(w, 28 * k, CcData.CLS[x.cls].col.darkened(0.0 if not x.used else .6), true, -1, true); if can: c.draw_arc(w, 32 * k, 0, TAU, 32, Color("8cff7a"), 3 * k, true)
	pic(c, {witch = "g_boost", knight = "flag", smug = "knife"}[x.cls], w, 17 * k, Color(1, 1, 1, 1.0 if not x.used else .4)); _badge(c, w + Vector2(0, -30) * k, 11 * k, Color("2f7fe0"), "2", int(15 * k)); if side == 0: things.append([Rect2(w - Vector2.ONE * 31 * k, Vector2.ONE * 62 * k), "pow", 0, 0])
func paint(c: Control) -> void:
	match phase:
		"menu": _menu(c)
		"tin": _tin(c)
		_: _table(c)
func _wood(c: Control, dim := 0.0) -> void:
	c.draw_texture_rect(tex.wood, Rect2(Vector2.ZERO, size), true, Color(.62, .50, .44).darkened(dim)); for i in 7: var g := i * 26.0 * K(); c.draw_rect(Rect2(Vector2(g, g) * .5 - Vector2(20, 20), size - Vector2(g, g) + Vector2(40, 40)), Color(.04, .02, .05, .10), false, 60.0)
func _table(c: Control) -> void:
	things.clear(); var k := K(); _wood(c); var bd := Rect2(size.x * .5 - minf(400 * k, size.x * .41), size.y * .235, minf(800 * k, size.x * .82), size.y * .435); c.draw_colored_polygon(_round(bd.get_center(), bd.size * .5 + Vector2(8, 8) * k, 40 * k), Color("2a1a12")); c.draw_colored_polygon(_round(bd.get_center(), bd.size * .5, 36 * k), Color("2f5a4a")); c.draw_colored_polygon(_round(Vector2(bd.get_center().x, bd.position.y + bd.size.y * .25), Vector2(bd.size.x * .5 - 10 * k, bd.size.y * .25 - 8 * k), 28 * k), Color(1, .5, .4, .05)); c.draw_line(Vector2(bd.position.x + 30 * k, bd.get_center().y), Vector2(bd.end.x - 30 * k, bd.get_center().y), Color(1, 1, 1, .14), 2 * k)
	if phase == "swap": _swap(c); return
	var need_ := _needs() if mine() else []; var lt := func(side: int, i: int) -> Color:
		if need_.any(func(q): return q[0] == side and q[1] == i) and not sel.is_empty(): return Color(1, .35, .25, .75 + sin(t * 7.0) * .2) if side == 1 or not sel.k in ["min", "hero"] else Color(0, 0, 0, 0)
		if side == 0 and not sel.is_empty() and sel.k in ["min", "hero"] and sel.i == i: return Color("ffd34d")
		if side == 0 and mine() and sel.is_empty() and s.can_hit(i): return Color(.45, 1, .4, .85)
		return Color(0, 0, 0, 0)
	for side in [1, 0]: _hero(c, side, lt.call(side, -1))
	for side in [1, 0]:
		var x: CcState.P = d_.p[side]
		for i in x.board.size():
			var m: CcState.M = x.board[i]; var want := _at(side, i); if not pos.has(m.uid): pos[m.uid] = want + Vector2(0, -30 * k)
			pos[m.uid] = (pos[m.uid] as Vector2).lerp(want, .22); var p: Vector2 = pos[m.uid]; if pre.get("k", "") == "hit" and pre.uid == m.uid: p = p.lerp(pre.b, sin(pre.t / pre.n * PI * .5) * .86)
			_minion(c, m, p, side == 0 and mine() and s.can_hit(i) if i < s.p[side].board.size() else false, lt.call(side, i)); things.append([Rect2(want - Vector2(46, 58) * k, Vector2(92, 116) * k), "min", side, i])
		for i in x.top if false else 10: # mana
			var on_: bool = i < x.mana; var p2 := Vector2(size.x - UI.margin() * .6 - 22 * k - (9 - i) * 17 * k, size.y - 18 * k) if side == 0 else Vector2(size.x * .5 + 160 * k + i * 11 * k, 30 * k); if i < maxi(x.top, x.mana): c.draw_circle(p2, (7.5 if side == 0 else 4.5) * k, Color("4a9aff") if on_ else Color("1d2b44"), true, -1, true)
	var me_: CcState.P = d_.p[0]; raw(c, Vector2(size.x - UI.margin() * .6 - 20 * k, size.y - 36 * k), "%d / %d mana" % [me_.mana, me_.top], int(18 * k), Color("9fc8ff"), 2, UI.F_BOLD)
	for i in d_.p[1].hand.size(): backs(c, _hand_at(1, i), 64 * k, (i - (d_.p[1].hand.size() - 1) * .5) * -.06)
	var gd := Vector2(size.x - UI.margin() * .6 - 46 * k, size.y * .60); backs(c, gd, 84 * k); raw(c, gd + Vector2(0, 62) * k, str(me_.deck.size()), int(18 * k), Color.WHITE)
	var gd2 := Vector2(size.x - UI.margin() * .6 - 46 * k, size.y * .27); backs(c, gd2, 70 * k); raw(c, gd2 + Vector2(0, 54) * k, str(d_.p[1].deck.size()), int(16 * k), Color("c9d3e2"))
	var any := false; if mine(): any = s.moves().size() > 0 if Engine.get_process_frames() % 12 == 0 else made.get("any", false); made.any = any
	var er := Rect2(size.x - UI.margin() * .6 - 132 * k, size.y * .435 - 26 * k, 126 * k, 52 * k); var ec := Color("3a4456") if not mine() else (Color("c8963a") if any else Color("3f9a4a")); c.draw_colored_polygon(_round(er.get_center(), er.size * .5 + Vector2(3, 3) * k, 14 * k), Color(.05, .05, .08)); c.draw_colored_polygon(_round(er.get_center(), er.size * .5, 12 * k), ec); raw(c, er.get_center() + Vector2(0, 7 * k), "END TURN" if mine() else ("THEIR TURN" if s.turn == 1 else "..."), int(20 * k)); if mine(): things.append([er, "done", 0, 0])
	for i in hist.size(): var q: Array = hist[i]; var hp := Vector2(UI.margin() * .6 + 26 * k, size.y * .27 + i * 38 * k); c.draw_circle(hp, 17 * k, Color("4a9aff") if q[0] == 0 else Color("e0604a"), true, -1, true); _face_(c, q[1], hp, Vector2.ONE * 14.5 * k)
	var hl := -1; if not sel.is_empty() and sel.k == "hand": hl = sel.i # the hand
	for i in me_.hand.size():
		if i == hl or i >= s.p[0].hand.size(): continue
		var p := _hand_at(0, i); var u := 7000 + int(me_.hu[i]); if not pos.has(u): pos[u] = gd
		pos[u] = (pos[u] as Vector2).lerp(p, .2); var ok: bool = mine() and s.can_play(i); card(c, me_.hand[i], pos[u], 168 * k, (i - (me_.hand.size() - 1) * .5) * .035, 1.0, Color(.45, 1, .4, .8) if ok else Color(0, 0, 0, 0)); things.append([Rect2(p - Vector2(48, 80) * k, Vector2(96, 170) * k), "hand", 0, i])
	if hl >= 0 and hl < me_.hand.size():
		var big_ := need_.is_empty(); var p := dp if drag and big_ else Vector2(_hand_at(0, hl).x, size.y - 170 * k); card(c, me_.hand[hl], p, 230 * k if drag and big_ else 300 * k, 0.0, 1.0, Color("ffd34d")); things.append([Rect2(_hand_at(0, hl) - Vector2(48, 60) * k, Vector2(96, 150) * k), "hand", 0, hl])
		if not drag: tx(c, Vector2(size.x * .5, size.y * .665), "Pick who gets it" if not need_.is_empty() else "Drag it on to the table, or tap the table", 18, UI.ACID, 1, UI.F_BOLD)
	if not sel.is_empty() and not need_.is_empty() and (drag or sel.k != "hand"): # the arrow
		var a := _at(0, sel.i) if sel.k in ["min", "hero"] else (_pow_at(0) if sel.k == "pow" else _hand_at(0, sel.i) - Vector2(0, 90 * k)); if drag: _arrow(c, a, dp)
	if pre.get("k", "") == "card": var f := clampf(pre.t / .22, 0, 1); card(c, pre.id, (pre.a as Vector2).lerp(pre.b, f), lerpf(150, 320 if pre.side == 1 else 260, f) * k); if pre.aim and pre.t > .3: _arrow(c, pre.b, pre.to)
	if pre.get("k", "") == "spark": var f := pre.t / pre.n as float; for i in 5: c.draw_circle((pre.a as Vector2).lerp(pre.b, clampf(f - i * .05, 0, 1)), (12 - i * 2) * k, Color(CcData.CLS[d_.p[pre.side].cls].col.lightened(.4), 1.0 - i * .18), true, -1, true)
	for g in ghosts: var f: float = g.t / g.n; _face_(c, g.id, g.p + Vector2(0, (1 - f) * 20 * k), Vector2(42, 52) * k * f, f, Color(1.4, .7, .7))
	for f in fl: tx(c, f.p, f.x, f.z, Color(f.c, clampf(f.t * 2.0, 0, 1)), 1, null, 9)
	if not hold.is_empty() and t - hold.t > .38 and not drag and hold.k == "min": # keep a finger on somebody to read about them
		var l: Array = d_.p[hold.side].board; if hold.i < l.size(): var hp := _at(hold.side, hold.i); var px := hp.x + (150 * k if hp.x < size.x * .5 else -150 * k); card(c, l[hold.i].id, Vector2(px, size.y * .45), 330 * k); var y := size.y * .45 + 190 * k; for w in l[hold.i].kw: tx(c, Vector2(px, y), "%s: %s" % [CcData.KW[w], CcData.KWT[w]], 16, Color.WHITE, 1, UI.F_BOLD); y += 22 * k
	if rec().won + rec().lost == 0 and s.no < 4 and mine() and sel.is_empty(): tx(c, Vector2(size.x * .5, size.y * .665), "Green edges can be used. Hold a finger on anything to read it.", 18, UI.ACID, 1, UI.F_BOLD)
	for q in things: zones.append([q[0], _tap.bind(q[1], q[2], q[3])])
	if phase == "end": _full(c)
	var z := _pz(); c.draw_circle(z, 22 * k, Color(0, 0, 0, .5), true, -1, true); for a in [-1, 1]: c.draw_rect(Rect2(z.x + a * 6 * k - 2.5 * k, z.y - 9 * k, 5 * k, 18 * k), Color.WHITE)
	if big_t > 0.0 and phase == "play": var a := clampf(big_t * 4.0, 0, 1); tx(c, Vector2(size.x * .5, size.y * .49), big, 56, Color(big_c, a), 1, null, 12)
func _arrow(c: Control, a: Vector2, b_: Vector2) -> void:
	var m := (a + b_) * .5 - Vector2(0, a.distance_to(b_) * .16); var l := PackedVector2Array(); for i in 17: var f := i / 16.0; l.append(a.lerp(m, f).lerp(m.lerp(b_, f), f))
	c.draw_polyline(l, Color(0, 0, 0, .5), 13 * K(), true); c.draw_polyline(l, Color("ff5a3a"), 8 * K(), true); var d := (l[16] - l[14]).normalized(); c.draw_colored_polygon(PackedVector2Array([b_ + d * 16 * K(), b_ - d * 10 * K() + d.orthogonal() * 17 * K(), b_ - d * 10 * K() - d.orthogonal() * 17 * K()]), Color("ff5a3a"))
func _swap(c: Control) -> void:
	var k := K(); tx(c, Vector2(size.x * .5, size.y * .15), "YOUR FIRST HAND", 40, UI.ACID, 1); tx(c, Vector2(size.x * .5, size.y * .15 + 30 * k), "Tap any you'd rather swap", 19, Color.WHITE, 1, UI.F_BOLD); var h: Array = s.p[0].hand; for i in h.size(): var p := Vector2(size.x * .5 + (i - (h.size() - 1) * .5) * minf(220 * k, size.x * .9 / h.size()), size.y * .5); var ht := minf(290 * k, size.x * .9 / h.size() * 1.35); card(c, h[i], p, ht, 0.0, 1.0); var no_: bool = i in made.keep; if no_: c.draw_line(p - Vector2(ht, ht) * .3, p + Vector2(ht, ht) * .3, UI.CORAL, 12 * k, true); c.draw_line(p + Vector2(-ht, ht) * .3, p + Vector2(ht, -ht) * .3, UI.CORAL, 12 * k, true)
	for i in h.size(): if h[i] != "tip": var p := Vector2(size.x * .5 + (i - (h.size() - 1) * .5) * minf(220 * k, size.x * .9 / h.size()), size.y * .5); zones.append([Rect2(p - Vector2(100, 140) * k, Vector2(200, 280) * k), func(): made.keep.erase(i) if i in made.keep else made.keep.append(i)])
	ib(c, Rect2(size.x * .5 - 120 * k, size.y - 90 * k, 240 * k, 62 * k), "READY", _begin, Color("7a46a0"), "", false, 28)
func _tin(c: Control) -> void:
	var k := K(); _wood(c, .35); tx(c, Vector2(size.x * .5, 70 * k), "A FRESH TIN", 42, UI.ACID, 1); tx(c, Vector2(size.x * .5, 98 * k), "Tap to turn them over", 18, Color.WHITE, 1, UI.F_BOLD); var h := minf(280 * k, size.x * .19 * 1.4)
	for i in 5:
		var q: Dictionary = tin[i]; var p := Vector2(size.x * (.5 + (i - 2) * .19), size.y * .5 + (R.randf_range(-2, 2) if not q.on and false else 0.0)); var f: float = q.t; if f < .5: c.draw_set_transform(Vector2.ZERO); backs(c, p, h * (1.0 - f * .2), sin(t * 2.0 + i) * .02)
		else: var rr: Color = CcData.RAR[CcData.rar(q.id)][1]; if CcData.rar(q.id) != "c": for j in 12: var an := j * TAU / 12.0 + t * .4; c.draw_colored_polygon(PackedVector2Array([p, p + Vector2.from_angle(an) * h * .75, p + Vector2.from_angle(an + .2) * h * .75]), Color(rr, .16))
		if f >= .5: card(c, q.id, p, h * (.9 + f * .1)); tx(c, p + Vector2(0, h * .5 + 28 * k), "Got plenty: farthings back" if q.dup else ("NEW" if q.new else CcData.RAR[CcData.rar(q.id)][0]), 17, UI.ACID if q.new else CcData.RAR[CcData.rar(q.id)][1], 1, UI.F_BOLD)
		zones.append([Rect2(p - Vector2(h * .36, h * .5), Vector2(h * .72, h)), _turnover.bind(i)])
	if tin.all(func(q): return q.on): ib(c, Rect2(size.x * .5 - 260 * k, size.y - 80 * k, 250 * k, 56 * k), "ANOTHER  (100)", _open, Color("7a46a0") if rec().coins >= 100 else Color("2a2a38"), "", false, 22); ib(c, Rect2(size.x * .5 + 10 * k, size.y - 80 * k, 250 * k, 56 * k), "DONE", func(): phase = "menu", Color("3a4456"), "", false, 22)
	else: ib(c, Rect2(size.x * .5 - 125 * k, size.y - 80 * k, 250 * k, 56 * k), "TURN THEM ALL", func(): for i in 5: _turnover(i), Color("3a4456"), "", false, 22)
func _menu(c: Control) -> void:
	var k := K(); var m := UI.margin() * .6 + 18 * k; var r := rec(); _wood(c, .45); tx(c, Vector2(m, 60 * k), "CAULDRON & CROWN", 40, Color("ffd34d")); tx(c, Vector2(m, 86 * k), "%d won   %d lost   %d farthings" % [r.won, r.lost, r.coins], 18, Color("d8c8b0"), 0, UI.F_BOLD); var tb := [["play", "PLAY"], ["deck", "DECKS"], ["pot", "POT LUCK"]]; for i in 3: ib(c, Rect2(size.x - m - (3 - i) * 150 * k, 28 * k, 140 * k, 46 * k), tb[i][1], func(): page = tb[i][0]; zi = 0; scroll = 0, Color("7a46a0") if page == tb[i][0] else Color("2a2234"), "", false, 20)
	match page:
		"play":
			var w := minf(230 * k, size.x * .25); for i in 3: var q: String = CcData.CLS.keys()[i]; var cd: Dictionary = CcData.CLS[q]; var R0 := Rect2(m + i * (w + 14 * k), 118 * k, w, minf(400 * k, size.y - 240 * k)); c.draw_colored_polygon(_round(R0.get_center(), R0.size * .5 + Vector2(5, 5) * k, 18 * k), Color("ffd34d") if cls == q else Color(.05, .05, .08)); c.draw_colored_polygon(_round(R0.get_center(), R0.size * .5, 16 * k), (cd.col as Color).darkened(.45)); var pr := minf(w * .40, R0.size.y * .27); _face_(c, q, R0.position + Vector2(w * .5, pr + 18 * k), Vector2.ONE * pr); tx(c, R0.position + Vector2(w * .5, pr * 2 + 50 * k), cd.t, 26, Color.WHITE, 1); tx(c, R0.position + Vector2(w * .5, pr * 2 + 72 * k), cd.n, 15, Color("d8c8b0"), 1, UI.F_BOLD); tx(c, R0.position + Vector2(w * .5, pr * 2 + 104 * k), cd.pow, 18, UI.ACID, 1); tx(c, R0.position + Vector2(w * .5, pr * 2 + 124 * k), cd.pt, 13, Color.WHITE, 1, UI.F_BOLD); zones.append([R0, func(): cls = q; r.cls = q])
			var full: bool = r.decks[cls].size() == 20; ib(c, Rect2(size.x - m - 230 * k, size.y - 96 * k, 230 * k, 70 * k), "DEAL", func(): if full: pot = {}; deal(), Color("7a46a0") if full else Color("2a2a38"), "" if full else "That deck needs 20 cards", false, 32); ib(c, Rect2(size.x - m - 230 * k, 150 * k, 230 * k, 84 * k), "OPEN A TIN", _open, Color("a8742a") if r.coins >= 100 else Color("2a2a38"), "100 farthings, five cards", false, 24)
		"deck": _decks(c, m, r)
		"pot":
			if pot.is_empty(): para(c, Vector2(m, 170 * k), "A random leader. Three cards at a time, keep one, twenty times over. Then play with whatever mess you've made until you've lost three.", 21, minf(560 * k, size.x * .6), Color.WHITE); tx(c, Vector2(m, 300 * k), "40 farthings for every win", 20, UI.ACID, 0, UI.F_BOLD); ib(c, Rect2(m, 330 * k, 260 * k, 68 * k), "GO ON THEN", _pot, Color("7a46a0"), "", false, 28)
			else:
				tx(c, Vector2(m, 126 * k), "%s   %d cards   %d won, %d lost" % [CcData.CLS[pot.cls].t, pot.deck.size(), pot.w, pot.l], 22, CcData.CLS[pot.cls].col.lightened(.4)); if pot.deck.size() < 20:
					var h := minf(330 * k, size.y - 240 * k); for i in 3: var p := Vector2(size.x * (.5 + (i - 1) * .27), size.y * .53); card(c, pot.pick[i], p, h); zones.append([Rect2(p - Vector2(h * .36, h * .5), Vector2(h * .72, h)), func(): pot.deck.append(pot.pick[i]); _offer()])
				else: ib(c, Rect2(size.x * .5 - 130 * k, size.y * .45, 260 * k, 76 * k), "DEAL", func(): cls = pot.cls; deal(pot.deck), Color("7a46a0"), "", false, 32)
	ib(c, Rect2(m, size.y - 70 * k, 130 * k, 46 * k), "BACK", back, Color("3a3044"), "", false, 20); if big_t > 0.0: tx(c, Vector2(size.x * .5, size.y * .5), big, 50, big_c, 1); tx(c, Vector2(size.x * .5, size.y * .5 + 32 * k), big_sub, 22, Color.WHITE, 1, UI.F_BOLD)
	for f in fl: tx(c, f.p, f.x, f.z, Color(f.c, clampf(f.t * 2.0, 0, 1)), 1, null, 9)
func _decks(c: Control, m: float, r: Dictionary) -> void:
	var k := K(); for i in 3: var q: String = CcData.CLS.keys()[i]; ib(c, Rect2(m + i * 128 * k, 104 * k, 120 * k, 40 * k), CcData.CLS[q].t, func(): cls = q; scroll = 0, CcData.CLS[q].col.darkened(.1 if cls == q else .6), "", cls == q, 17)
	var dk: Array = r.decks[cls]; var l := CcData.pool(cls); l.sort_custom(func(a, b_): var x: Dictionary = CcData.C[a]; var y: Dictionary = CcData.C[b_]; return [int(not x.has("cls")), x.c, x.n] < [int(not y.has("cls")), y.c, y.n]); var lw := 270 * k; var area := size.x - m * 2 - lw - 20 * k; var h := minf(212 * k, (size.y - 250 * k) * .5); var per := maxi(3, int(area / (h * .76))); var pages := ceili(l.size() / float(per * 2)); scroll = clampi(scroll, 0, pages - 1)
	for i in per * 2:
		var j := scroll * per * 2 + i; if j >= l.size(): break
		var q: String = l[j]; var got: int = r.own.get(q, 0); var p := Vector2(m + (i % per + .5) * area / per, 158 * k + h * .5 + (i / per) * (h + 24 * k)); var inn := dk.count(q); card(c, q, p, h, 0.0, 1.0 if got > 0 else .28); tx(c, p + Vector2(0, h * .5 + 15 * k), "%d of %d in" % [inn, got] if got > 0 else CcData.RAR[CcData.rar(q)][0], 13, UI.ACID if inn > 0 else Color("b9a890"), 1, UI.F_BOLD); if got > 0: zones.append([Rect2(p - Vector2(h * .36, h * .5), Vector2(h * .72, h)), func(): if dk.count(q) < got and dk.size() < 20: dk.append(q)
		else: _no("Twenty's the limit" if dk.size() >= 20 else "That's all you've got")])
	if pages > 1: ib(c, Rect2(m + area - 210 * k, size.y - 66 * k, 60 * k, 42 * k), "<", func(): scroll -= 1, Color("3a3044"), "", false, 24); ib(c, Rect2(m + area - 70 * k, size.y - 66 * k, 60 * k, 42 * k), ">", func(): scroll += 1, Color("3a3044"), "", false, 24); tx(c, Vector2(m + area - 110 * k, size.y - 38 * k), "%d / %d" % [scroll + 1, pages], 18, Color.WHITE, 1)
	var x := size.x - m - lw; tx(c, Vector2(x, 128 * k), "%d / 20" % dk.size(), 26, UI.ACID if dk.size() == 20 else UI.CORAL); var u := []; for q in dk: if not q in u: u.append(q)
	u.sort_custom(func(a, b_): return CcData.C[a].c < CcData.C[b_].c); var rh := minf(30 * k, (size.y - 160 * k) / maxf(u.size(), 1)); for i in u.size(): var q: String = u[i]; var R1 := Rect2(x, 140 * k + i * rh, lw, rh - 3 * k); c.draw_rect(R1, Color(CcData.CLS[CcData.C[q].cls].col.darkened(.5) if CcData.C[q].has("cls") else Color("2c3648"), .95)); raw(c, R1.position + Vector2(16 * k, rh * .68), str(int(CcData.C[q].c)), int(rh * .62), Color("8fc4ff")); raw(c, R1.position + Vector2(34 * k, rh * .68), CcData.C[q].n + ("  x2" if dk.count(q) > 1 else ""), int(rh * .58), Color.WHITE, 0, UI.F_BOLD); zones.append([R1, func(): dk.erase(q)])
func _full(c: Control) -> void:
	var k := K(); zones.clear(); c.draw_rect(Rect2(Vector2.ZERO, size), Color(.04, .02, .06, minf(.78, end_t * 1.2))); if end_t < .5: return
	tx(c, Vector2(size.x * .5, size.y * .24), "YOU WIN" if won else "YOU LOSE", 72, UI.ACID if won else UI.CORAL, 1, null, 14); _face_(c, cls if won else foe, Vector2(size.x * .5, size.y * .47), Vector2.ONE * 92 * k); tx(c, Vector2(size.x * .5, size.y * .47 + 124 * k), "%d turns   +%d farthings" % [s.no, made.coins], 22, Color.WHITE, 1, UI.F_BOLD); ib(c, Rect2(size.x * .5 - 120 * k, size.y - 100 * k, 240 * k, 62 * k), "DONE", _out, Color("7a46a0"), "", false, 28)
