class_name CcState
extends RefCounted
## One game of Cauldron & Crown, with nothing on screen: the rules, and a player that thinks by trying things out on a copy.
class M extends RefCounted: # a minion on the table
	var id := ""; var a := 0; var h := 0; var mh := 0; var kw := []; var acts := 0; var fresh := true; var cold := false; var uid := 0; var side := 0
class P extends RefCounted: # one side of it
	var cls := "witch"; var hp := 25; var deck := []; var hand := []; var board: Array = []; var mana := 0; var top := 0; var extra := 0; var wa := 0; var wd := 0; var acts := 0; var used := false; var cold := false; var tired := 0; var hu := [] # hu: a number for each card in hand, so it can be followed about
var p: Array = []; var turn := 0; var no := 0; var over := -1; var uid := 1; var ev := []; var quiet := false; var r := RandomNumberGenerator.new(); const FULL := 6
func say_(e: Array) -> void: if not quiet: ev.append(e)
static func fresh(ca: String, da: Array, cb: String, db: Array, first := 0) -> CcState:
	var s := CcState.new(); s.r.randomize()
	for q in [[ca, da], [cb, db]]:
		var x := P.new(); x.cls = q[0]; x.deck = q[1].duplicate(); for i in range(x.deck.size() - 1, 0, -1): var j := s.r.randi() % (i + 1); var t = x.deck[i]; x.deck[i] = x.deck[j]; x.deck[j] = t
		s.p.append(x)
	for i in 3: s.draw(first)
	for i in 4: s.draw(1 - first)
	s._give(1 - first, "tip"); s.turn = 1 - first; return s
func copy() -> CcState:
	var s := CcState.new(); s.turn = turn; s.no = no; s.over = over; s.uid = uid; s.quiet = true; s.r.seed = r.seed; s.r.state = r.state
	for x: P in p:
		var y := P.new(); for k in ["cls", "hp", "mana", "top", "extra", "wa", "wd", "acts", "used", "cold", "tired"]: y[k] = x[k]
		y.deck = x.deck.duplicate(); y.hand = x.hand.duplicate(); y.hu = x.hu.duplicate()
		for m: M in x.board: y.board.append(_cm(m))
		s.p.append(y)
	return s
static func _cm(m: M) -> M: var n := M.new(); n.id = m.id; n.a = m.a; n.h = m.h; n.mh = m.mh; n.kw = m.kw.duplicate(); n.acts = m.acts; n.fresh = m.fresh; n.cold = m.cold; n.uid = m.uid; n.side = m.side; return n
# ------------------------------------------------------------ turns
func start() -> void:
	turn = 1 - turn; no += 1; var x: P = p[turn]; x.top = mini(10, x.top + 1); x.mana = x.top; x.used = false; x.acts = 1; say_(["turn", turn]); for m: M in x.board: m.fresh = false; m.acts = 2 if "twice" in m.kw else 1
	draw(turn)
func finish() -> void:
	for m: M in p[turn].board: m.cold = false
	p[turn].cold = false; start()
func draw(s: int) -> void:
	var x: P = p[s]; if x.deck.is_empty(): x.tired += 1; say_(["tired", s, x.tired]); _face(s, x.tired); return
	_give(s, x.deck.pop_back())
func _give(s: int, id: String) -> void:
	var x: P = p[s]; if x.hand.size() >= 9: say_(["burn", s, id]); return
	x.hand.append(id); x.hu.append(uid); say_(["draw", s, id, uid]); uid += 1
# ------------------------------------------------------------ who can be picked
static func aim_of(on_: Array) -> String: # what sort of target it wants, if any
	for e in on_: if e[-1] is String and e[-1] in ["any", "foe_m", "my_m", "m"]: return e[-1]
	return ""
func targets(kind: String, s: int) -> Array: # [[side, minion number or -1 for the face], ...]
	var o := []; if kind == "": return o
	for t in [1 - s, s]:
		if kind == "any": o.append([t, -1])
		if kind == "foe_m" and t == s or kind == "my_m" and t != s: continue
		for i in p[t].board.size(): if t == s or not "hide" in p[t].board[i].kw: o.append([t, i])
	return o
func can_play(i: int) -> bool:
	var x: P = p[turn]; if i >= x.hand.size() or over >= 0: return false
	var c: Dictionary = CcData.C[x.hand[i]]; if int(c.c) > x.mana: return false
	if c.has("a"): return x.board.size() < FULL
	var k := aim_of(c.get("on", [])); if k != "": return not targets(k, turn).is_empty()
	return not (c.on[0][0] == "sum" and x.board.size() >= FULL)
func can_power() -> bool: var x: P = p[turn]; return over < 0 and not x.used and x.mana >= 2 and not (x.cls == "knight" and x.board.size() >= FULL)
func can_hit(i: int) -> bool: # i: which minion, -1 your hero
	var x: P = p[turn]; if over >= 0: return false
	if i < 0: return x.wa > 0 and x.acts > 0 and not x.cold
	var m: M = x.board[i]; return m.a > 0 and m.acts > 0 and not m.cold and (not m.fresh or "rush" in m.kw)
func hits() -> Array: # who may be attacked
	var f: P = p[1 - turn]; var o := []; for i in f.board.size(): if "guard" in f.board[i].kw and not "hide" in f.board[i].kw: o.append([1 - turn, i])
	if not o.is_empty(): return o
	o.append([1 - turn, -1]); for i in f.board.size(): if not "hide" in f.board[i].kw: o.append([1 - turn, i])
	return o
# ------------------------------------------------------------ doing things
func play(i: int, t := [], at := -1) -> void:
	var x: P = p[turn]; var id: String = x.hand[i]; var c: Dictionary = CcData.C[id]; x.mana -= int(c.c); var u: int = x.hu[i]; x.hand.remove_at(i); x.hu.remove_at(i); say_(["play", turn, id, u, t]); var tm = _who(t); var src: M = null
	if c.has("a"): src = _put(turn, id, at)
	_do(c.get("on", []), turn, tm, src); _tidy()
func power(t := []) -> void: var x: P = p[turn]; x.mana -= 2; x.used = true; say_(["power", turn, t]); _do(CcData.CLS[x.cls].on, turn, _who(t), null); _tidy()
func _who(t: Array): # hold on to the minion itself: the numbers shift
	if t.is_empty(): return null
	return p[t[0]].board[t[1]] if t[1] >= 0 else t[0]
func _put(s: int, id: String, at := -1) -> M:
	if p[s].board.size() >= FULL: return null
	var c: Dictionary = CcData.C[id]; var m := M.new(); m.id = id; m.a = c.a; m.h = c.h; m.mh = c.h; m.kw = c.get("kw", []).duplicate(); m.uid = uid; uid += 1; m.side = s; m.acts = 2 if "twice" in m.kw else 1; if at < 0 or at > p[s].board.size(): p[s].board.append(m)
	else: p[s].board.insert(at, m)
	say_(["put", s, m.uid, id]); return m
func attack(i: int, t: Array) -> void:
	var x: P = p[turn]; var d = _who(t)
	if i < 0:
		x.acts -= 1; say_(["swing", turn, 0, t[0], d.uid if d is M else 0]); var w := x.wa; x.wd -= 1; if x.wd <= 0: x.wa = 0; x.wd = 0; say_(["unarm", turn])
		if d is M: var back: int = d.a; _hurt(d, w, null); _face(turn, back)
		else: _face(d, w)
	else:
		var m: M = x.board[i]; m.acts -= 1; m.kw.erase("hide"); say_(["swing", turn, m.uid, t[0], d.uid if d is M else 0])
		if d is M: var back: int = d.a; _hurt(d, m.a, m); _hurt(m, back, d)
		else: _face(d, m.a); if "leech" in m.kw: _mend(turn, m.a)
	_tidy()
func _hurt(m: M, n: int, by) -> void:
	if n <= 0: return
	if "ward" in m.kw: m.kw.erase("ward"); say_(["pop", m.side, m.uid]); return
	m.h -= n; say_(["dmg", m.side, m.uid, n]); if by is M: if "venom" in by.kw: m.h = mini(m.h, 0)
	if by is M: if "leech" in by.kw: _mend(by.side, n)
func _face(s: int, n: int) -> void:
	if n <= 0: return
	p[s].hp -= n; say_(["dmg", s, 0, n]); if p[s].hp <= 0 and over < 0: over = 1 - s; say_(["over", over])
func _mend(s: int, n: int) -> void: var g := mini(n, 25 - p[s].hp); if g > 0 and over < 0: p[s].hp += g; say_(["heal", s, 0, g])
func _tidy() -> void:
	for lap in 8:
		var dead := []; for s in [turn, 1 - turn]: for m: M in p[s].board: if m.h <= 0: dead.append(m)
		if dead.is_empty(): return
		for m: M in dead: p[m.side].board.erase(m); say_(["die", m.side, m.uid])
		for m: M in dead: for e in CcData.C[m.id].get("last", []): if e[0] == "again": _give(m.side, m.id)
		else: _do([e], m.side, null, null)
func _all(w: String, s: int, src: M) -> Array:
	match w:
		"foes": return p[1 - s].board.duplicate() + [1 - s]
		"foe_ms": return p[1 - s].board.duplicate()
		"my_ms": return p[s].board.filter(func(m): return m != src)
		"ms": return (p[0].board + p[1].board).filter(func(m): return m != src)
		"face": return [1 - s]
		"me": return [s]
		"rand": var l: Array = p[1 - s].board.filter(func(m): return m.h > 0) + [1 - s]; return [l[r.randi() % l.size()]]
	return []
func _do(l: Array, s: int, tm, src: M) -> void:
	for e: Array in l:
		var who := []; if e[-1] is String: who = [tm] if e[-1] in ["any", "m", "foe_m", "my_m"] else _all(e[-1], s, src)
		who = who.filter(func(q): return q != null)
		match e[0]:
			"dmg": for q in who: if q is M: _hurt(q, e[1], null)
			else: _face(q, e[1])
			"split": for i in int(e[1]): for q in _all("rand", s, src): if q is M: _hurt(q, 1, null)
			else: _face(q, 1)
			"heal": for q in who: if q is M: var g := mini(int(e[1]), q.mh - q.h); q.h += g; say_(["heal", q.side, q.uid, g])
			else: _mend(q, e[1])
			"draw": for i in int(e[1]): draw(s)
			"buff": for q in who: if q is M: q.a += int(e[1]); q.h += int(e[2]); q.mh += int(e[2]); say_(["buff", q.side, q.uid, e[1], e[2]])
			"give": for q in who: if q is M and not e[1] in q.kw: q.kw.append(e[1])
			"sum": for i in int(e[2]): _put(s, e[1])
			"arm": p[s].wa = e[1]; p[s].wd = e[2]; say_(["arm", s, e[1], e[2]])
			"cold": for q in who: if q is M: q.cold = true; say_(["cold", q.side, q.uid])
			"mana": p[s].mana = mini(10, p[s].mana + int(e[1])); say_(["mana", s])
			"ouch": _face(s, e[1])
			"kill": for q in who: if q is M: q.h = 0; say_(["zap", q.side, q.uid])
			"back": for q in who: if q is M: p[q.side].board.erase(q); say_(["leave", q.side, q.uid]); _give(q.side, q.id)
			"toad": for q in who: if q is M: q.id = "toad"; q.a = 0; q.h = 1; q.mh = 1; q.kw = []; say_(["toad", q.side, q.uid])
# ------------------------------------------------------------ thinking
func worth(s: int) -> float: # how good this looks for one side
	if over >= 0: return 9999.0 if over == s else -9999.0
	var v := 0.0; for t in 2:
		var x: P = p[t]; var g := 1.0 if t == s else -1.0; var q := x.hand.size() * 2.1 + x.wa * x.wd * .8 + minf(x.hp, 12) * .55 + maxf(0, x.hp - 12) * .22 # life matters more when there's less of it
		v += g * q
	var mine := 0.0; var his := 0.0; for m: M in p[s].board: mine += _u(m)
	for m: M in p[1 - s].board: his += _u(m)
	var next := 0; if p[1 - s].board.size() > 0: for m: M in p[1 - s].board: next += m.a if not m.cold else 0
	var guards := 0; for m: M in p[s].board: if "guard" in m.kw: guards += m.h
	if next - guards >= p[s].hp: v -= 14.0
	return v + mine - his * 1.06
static func _u(m: M) -> float:
	var u := 1.0 + m.a * 1.15 + m.h * .95 - (m.a * .6 if m.cold else 0.0); for k in m.kw: u += {guard = .9, ward = 1.6 + m.a * .3, leech = m.a * .4, venom = 2.0, twice = m.a * .8, hide = .7, rush = .1}.get(k, 0.0)
	return u
func moves() -> Array: # everything that could be done now: ["play", i, target] ["power", target] ["hit", i, target]
	var o := []; var seen := {}; var x: P = p[turn]
	for i in x.hand.size():
		if not can_play(i) or seen.has(x.hand[i]): continue
		seen[x.hand[i]] = true; var k := aim_of(CcData.C[x.hand[i]].get("on", [])); var tl := targets(k, turn) if k != "" else []; if tl.is_empty(): o.append(["play", i, []])
		for t in tl: o.append(["play", i, t])
	if can_power(): var k := aim_of(CcData.CLS[x.cls].on); if k == "": o.append(["power", []])
	else: for t in targets(k, turn): o.append(["power", t])
	for i in range(-1, x.board.size()): if can_hit(i): for t in hits(): o.append(["hit", i, t])
	return o
func act(m: Array) -> void:
	match m[0]:
		"play": play(m[1], m[2])
		"power": power(m[1])
		"hit": attack(m[1], m[2])
func best(skill: float) -> Array: ## the next thing to do, or nothing: end the turn
	var me := turn; var base := worth(me); var wob := lerpf(4.5, 0.0, skill); var l := []
	for m in moves():
		if r.randf() > .62 + skill * .5: continue # didn't think of it
		var c := copy(); c.r.seed = r.randi(); c.act(m); var v := c.worth(me) + r.randf_range(-wob, wob)
		if m[0] == "play": v += 1.4 + CcData.C[p[me].hand[m[1]]].c * .55 # use the mana
		elif m[0] == "power": v += 1.1
		elif m[2][1] < 0: v += .8 # get on with it
		l.append([v, m, c])
	if l.is_empty(): return []
	l.sort_custom(func(a, b): return a[0] > b[0])
	if skill > .55: # and what the best few lead to
		for q in l.slice(0, 4):
			var c: CcState = q[2]
			if c.over >= 0: continue
			var was := c.worth(me); var top := was
			for n in c.moves():
				if n[0] == "power": continue
				var d := c.copy(); d.act(n); top = maxf(top, d.worth(me))
			q[0] += (top - was) * .5
		l.sort_custom(func(a, b): return a[0] > b[0])
	return l[0][1] if l[0][0] > base + .05 else []
