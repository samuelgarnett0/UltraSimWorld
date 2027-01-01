class_name MissionBoard
extends Control
## Every mission, by kind: nine squares, then that kind's missions in the order they come, then the steps of the one you've tapped.
signal done(track: String)
const CATS := [ # name, icon, colour, one line on what they're about, the line new ones carry, what's in it in order (@ is a story)
	["Start here", "pack", "3f9bff", "Work, food, a bike and a friend", "start", ["clockout", "foodshop", "eat", "wheels", "friend", "shift1"]],
	["Mind", "study", "2fb4b0", "Books, exams and a cap and gown", "mind", ["study1", "enrol", "gcse", "top3", "degree", "@piece"]],
	["Money", "cash", "ffe11a", "Work, houses and your name over a door", "work", ["@fryer", "@ghost", "promo", "biz1", "house1", "ten", "villa"]],
	["Street", "hood", "9a6bff", "Things you'd rather nobody saw", "street", ["pick1", "@lookout", "burgle1", "deal10", "hold1", "clean", "@outback", "@eyes", "@lastrun"]],
	["Hands on", "leaf", "6fbf5a", "Gardens, and what's buried under them", "hands", []],
	["Motors", "engine", "d9a35c", "Spanners, lay-bys and a rally car", "motors", ["@noise", "@built", "@lastbus"]],
	["Training", "fight", "ff4f5e", "Bats, the range, and being fit enough for it", "fight", []],
	["Southampton", "star", "5fd4ff", "Something's going on up the coast", "city", ["@lamp"]],
	["People", "people", "c25a82", "Everybody else's lives, if you get involved", "people", []]]
static var cats_: Array = []
static func line(c: int) -> Array: ## ids in the order they come
	if cats_.is_empty():
		var put_ := {}; for q in CATS: for k in q[5]: put_[k] = true
		for q in CATS:
			var l: Array = (q[5] as Array).duplicate()
			for i in Lessons.Y: if not put_.has("@" + i) and (Lessons.Y[i].line == q[4] or q[4] == "fight" and Lessons.Y[i].line == "fit"): l.append("@" + i)
			if q[4] == "city": l.append(l.pop_front()) # the lighthouse after the lights
			if q[4] == "people": for i in Yarns.OWN: if not put_.has("@" + i): l.append("@" + i)
			cats_.append(l)
	return cats_[c]
static func tale(k: String) -> bool: return k.begins_with("@")
static func state(k: String) -> int: ## 0 locked, 1 there to be done, 2 on the go, 3 done
	if not tale(k): return 3 if k in G.s.goals else 1
	var i := k.substr(1); if Tales.over_(i): return 3
	if Tales.on(i): return 2
	if not Tales.ready(i): return 0
	return 1 if Lessons.Y.has(i) or Tales.of(i).get("heard", false) else 0
static func name_(k: String) -> String: return str(Yarns.Y[k.substr(1)].t) if tale(k) else str(G.goal(k)[2])
static func why(k: String) -> String: ## what stands in the way
	var i := k.substr(1); var y: Dictionary = Yarns.Y[i]
	for a in y.get("after", []): if not Tales.over_(a): return "Comes after " + str(Yarns.Y[a].t) + "."
	return "You haven't heard about this one yet. Talk to people, and keep an ear out."
static func teaches(k: String) -> Array: ## the skills it gives
	var o := []; if not tale(k): return o
	for s in Yarns.Y[k.substr(1)].steps.values():
		for f in [s] + s.get("ask", []).filter(func(a): return a.size() > 3).map(func(a): return {fx = a[3]}): for x in f.get("fx", {}).get("xp", {}): if not x in o: o.append(x)
	return o
static func steps(k: String) -> Array: ## [[what, 0 to come, 1 now, 2 done]] what's still to come is only hinted at
	if not tale(k): return [[str(G.goal(k)[3]), 2 if state(k) == 3 else 1]]
	var i := k.substr(1); var y: Dictionary = Yarns.Y[i]; var st := state(k); var o := []
	if st < 2:
		o.append(["Talk to %s." % Tales.full(y.who), 1]); var s: String = y.steps.a.get("n", ""); var n := 0
		s = _next(y.steps.a)
		while s != "" and y.steps.has(s) and y.steps[s].k != "end" and n < 5:
			o.append([_hint(y.steps[s]), 0]); n += 1; s = _next(y.steps[s])
	return o if st < 2 else _gone(i, y, st)
static func _gone(i: String, y: Dictionary, st: int) -> Array:
	var w_: Array = Tales.of(i).get("way", []); var fresh: bool = st == 2 and w_.is_empty(); var o := [[str(Tales.goal(i)[3]) if fresh else "Talked to %s." % Tales.full(y.who), 1 if fresh else 2]]
	for n in w_.size():
		var s: Dictionary = y.steps.get(w_[n], {}); if s.is_empty(): continue
		var last: bool = st == 2 and n == w_.size() - 1
		if s.k == "end": o.append(["%s. %s." % [s.t, str(s.get("sub", "")).trim_suffix(".")], 2])
		else: o.append([str(Tales.goal(i)[3]) if last else str(s.get("g", "Talk to %s." % Tales.full(s.get("who", y.who)))), 1 if last else 2])
	if st == 2: var s: Dictionary = Tales.step_of(i); var nx := _next(s); if nx != "" and y.steps.has(nx) and y.steps[nx].k != "end": o.append([_hint(y.steps[nx]), 0])
	return o
static func _next(s: Dictionary) -> String:
	for a in s.get("ask", []): if a.size() > 2 and a[2] != "" and a[2] != "-": return a[2]
	return str(s.get("n", ""))
static func _hint(s: Dictionary) -> String: return {see = "Somebody to see", do = "A job to do", drop = "Something to drop off", find = "Something to find", tail = "Somebody to follow", sneak = "Something to do quietly", dash = "A race against the clock", fight = "A friendly bout" if s.get("spar", false) else "A fight", coax = "An animal to win round", wait = "A bit of a wait", count = "A few more like it"}.get(s.k, "Something else")
var cat := -1; var on := 0; var t := 0.0
static func open() -> void:
	if not UI.auto.is_empty():
		var a: int = int(UI.auto.pop_front()); await UI.get_tree().process_frame; if a >= 0: for c in CATS.size(): for k in line(c): if state(k) in [1, 2]: take(k); return
		return
	var s := MissionBoard.new(); s.set_meta("covers", true); UI._open(s); Au.play("tick"); var k: String = await s.done; UI._close(s); if k != "": take(k)
static func take(k: String) -> void:
	if tale(k): Tales.track(k.substr(1))
	else: G.s.track = k; G.s.flags.gps = "goal"
	UI.toast("On your map: " + name_(k), UI.TEAL)
func _place() -> void: pass
func _process(d: float) -> void: t += d; queue_redraw()
static func hid(k: String) -> bool: return tale(k) and state(k) == 0 and not Lessons.Y.has(k.substr(1))
func vis() -> Array: return line(cat).filter(func(k): return not hid(k)) if cat >= 0 else []
func _grid() -> Dictionary:
	var m := UI.margin(); var w := size.x * (.60 if size.x > size.y * 1.35 else .56) - m; var n := 3 if cat < 0 else (2 if vis().size() > 7 or size.y < 620 and vis().size() > 5 else 1); var c := 9 if cat < 0 else vis().size() + 1; var rows := ceili(float(c) / n); var y := 104.0; var h := (size.y - y - 20.0) / rows
	return {m = m, w = w, n = n, y = y, c = Vector2(w / n, h if cat < 0 else minf(h, 104.0))}
func _cell(i: int) -> Rect2: var g := _grid(); return Rect2(Vector2(g.m + (i % int(g.n)) * g.c.x, g.y + (i / int(g.n)) * g.c.y) + Vector2(5, 4), g.c - Vector2(10, 8))
func _back() -> Rect2: return Rect2(size.x - UI.margin() - 118, 22, 118, 50)
func _pane() -> Vector2: var g := _grid(); var x: float = g.m + g.w + 84.0; return Vector2(x, size.x - UI.margin() - x)
func _go() -> Rect2: var p := _pane(); return Rect2(p.x, size.y - 76, p.y - 4, 56)
func _news() -> Array: ## the first page's list: what's on the go, then the next of each kind
	var o := []; for c in CATS.size(): for k in line(c): if state(k) == 2: o.append(k)
	for c in CATS.size(): for k in line(c): if state(k) == 1 and not k in o: o.append(k); break
	var cur := str(G.s.track); if cur in o: o.erase(cur); o.push_front(cur)
	return o.slice(0, 7)
func _row(i: int) -> Rect2: var p := _pane(); var h := minf(74.0, (size.y - 150.0) / 7.0); return Rect2(p.x, 130 + i * h, p.y - 4, h - 7)
func spots() -> Array: # for a controller
	var o: Array = range(9 if cat < 0 else vis().size() + 1).map(func(i): return _cell(i)); o.append(_back())
	if cat < 0: o.append_array(range(_news().size()).map(func(i): return _row(i)))
	elif _can(): o.append(_go())
	return o
func _can() -> bool: return cat >= 0 and on < vis().size() and state(vis()[on]) in [1, 2] and str(G.s.track) != vis()[on]
func show_(k: String) -> void:
	for c in CATS.size(): if k in line(c): cat = c; on = vis().find(k); t = .12
func _first_open() -> int:
	var l := vis(); for w_ in [2, 1]: for i in l.size(): if state(l[i]) == w_: return i
	return 0
func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed): return
	var p: Vector2 = e.position
	if _back().has_point(p): _out(); return
	if cat < 0:
		for i in 9: if _cell(i).has_point(p): cat = i; t = .12; on = _first_open(); Au.play("tick"); return
		var l := _news(); for i in l.size(): if _row(i).has_point(p): show_(l[i]); Au.play("tick"); return
		return
	if _can() and _go().has_point(p): Au.play("good"); done.emit(vis()[on]); return
	for i in vis().size() + 1:
		if not _cell(i).has_point(p): continue
		Au.play("tick"); if i == vis().size(): cat = -1; t = .12
		else: on = i
		return
func _out() -> void:
	Au.play("back"); if cat >= 0: cat = -1; t = .12
	else: done.emit("")
func _unhandled_input(e: InputEvent) -> void: if e.is_action_pressed("ui_cancel"): _out()
func _tx(f: Font, p: Vector2, s: String, sz: int, c: Color, w := -1.0, al := HORIZONTAL_ALIGNMENT_LEFT) -> void: draw_string(f, p, s, al, w, sz, c)
func _fit(f: Font, s: String, z: int, w: float) -> int: 
	while z > 13 and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x > w: z -= 1
	return z
func _wrap(f: Font, s: String, z: int, w: float) -> Array:
	var o := []; var l := ""
	for x in s.split(" "):
		var n := x if l == "" else l + " " + x
		if l != "" and f.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x > w: o.append(l); l = x
		else: l = n
	o.append(l); return o
func _tick_(c: Vector2, r: float, col: Color) -> void: draw_polyline(PackedVector2Array([c + Vector2(-r, 0), c + Vector2(-r * .3, r * .8), c + Vector2(r * 1.1, -r * .8)]), col, r * .42, true)
func _draw() -> void:
	var s := size; var e := 1.0 - pow(1.0 - clampf(t * 4, 0, 1), 3); draw_rect(Rect2(Vector2.ZERO, s), UI.NAVY); var g := _grid(); var px: float = g.m + g.w + 22.0
	draw_colored_polygon(PackedVector2Array([Vector2(px + 60, 0), Vector2(s.x, 0), Vector2(s.x, s.y), Vector2(px - 40, s.y)]), UI.DEEP); draw_colored_polygon(PackedVector2Array([Vector2(px + 55, 0), Vector2(px + 60, 0), Vector2(px - 40, s.y), Vector2(px - 45, s.y)]), UI.ACID)
	UI.dots(self, Rect2(s.x * .76, s.y * .62, s.x * .24, s.y * .38), Color(UI.INK, .35), 16); UI.bar(self, Rect2(0, 24, (g.m + 290) * e, 60), Color(0, 0, 0, .97), 1, UI.ACID); UI.ransom(self, "MISSIONS", Vector2(g.m, 70), 44)
	if cat < 0: _nine()
	else: _line_(); _one()
	var bk := _back(); UI.bar(self, bk, Color(0, 0, 0, .95), 1, UI.ACID); _tx(UI.F_TITLE, bk.position + Vector2(24, 33), "BACK", 24, UI.PAPER)
func _nine() -> void:
	for i in 9:
		var r := _cell(i); var k := clampf(t * 5.0 - i * .07, 0, 1); if k <= 0.0: continue
		r.position.y += (1.0 - k) * 30.0; var C: Array = CATS[i]; var c := Color(C[2]); var l := line(i); var dn := l.filter(func(q): return state(q) == 3).size(); var go := l.any(func(q): return state(q) == 2)
		draw_rect(r, Color(0, 0, 0, .92 * k)); draw_colored_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.position.y + r.size.y * .40), Vector2(r.position.x, r.position.y + r.size.y * .56)]), Color(c.darkened(.28), .95 * k)); UI.dots(self, Rect2(r.position + Vector2(r.size.x * .55, 0), Vector2(r.size.x * .45, r.size.y * .34)), Color(UI.INK, .22 * k), 12)
		Icons.put(self, C[1], Vector2(r.position.x + r.size.x * .5, r.position.y + r.size.y * .26), minf(r.size.y * .20, r.size.x * .18), Color(1, 1, 1, k)); var nm := (C[0] as String).to_upper(); _tx(UI.F_TITLE, Vector2(r.position.x + 14, r.position.y + r.size.y * .69), nm, _fit(UI.F_TITLE, nm, 27, r.size.x - 84), Color(UI.PAPER, k)); _tx(UI.F_TITLE, Vector2(r.end.x - 76, r.position.y + r.size.y * .69), "%d/%d" % [dn, l.size()], 21, Color(UI.ACID, k), 62, HORIZONTAL_ALIGNMENT_RIGHT)
		var ls := _wrap(UI.F_BODY, C[3], 16, r.size.x - 26); var y := r.position.y + r.size.y * .69 + 21.0; for q in ls.slice(0, 2): if y < r.end.y - 6: _tx(UI.F_BODY, Vector2(r.position.x + 14, y), q, 16, Color(UI.PAPER, .78 * k)); y += 18.0
		draw_rect(Rect2(r.position.x, r.end.y - 5, r.size.x, 5), Color(1, 1, 1, .10 * k)); draw_rect(Rect2(r.position.x, r.end.y - 5, r.size.x * dn / maxf(l.size(), 1.0), 5), c); if go: draw_circle(r.position + Vector2(r.size.x - 20, 20), 11.0 + sin(t * 4.0) * 2.0, UI.ACID, true, -1, true)
	var p := _pane(); _tx(UI.F_TITLE, Vector2(p.x, 112), "UP NEXT", 26, UI.PAPER); var l := _news(); var cur := str(G.s.track)
	for i in l.size():
		var r := _row(i); var k: String = l[i]; var c := Color.WHITE; var ic := "star"; for q in CATS.size(): if k in line(q): c = Color(CATS[q][2]); ic = CATS[q][1]
		draw_rect(r, Color(0, 0, 0, .85)); draw_rect(Rect2(r.position, Vector2(4, r.size.y)), c); if cur == k: draw_rect(r, UI.ACID, false, 2.0)
		var y := r.get_center().y; Icons.put(self, ic, Vector2(r.position.x + 30, y), 16, c.lightened(.3)); _tx(UI.F_BOLD, Vector2(r.position.x + 58, y - 2), name_(k), _fit(UI.F_BOLD, name_(k), 20, r.size.x - 70), UI.PAPER); var sb := "On your map" if cur == k else ("Under way" if state(k) == 2 else str(CATS[_cat(k)][0])); _tx(UI.F_BODY, Vector2(r.position.x + 58, y + 19), sb, 16, UI.ACID if cur == k else UI.MUTE)
static func _cat(k: String) -> int:
	for q in CATS.size(): if k in line(q): return q
	return 0
func _line_() -> void:
	var C: Array = CATS[cat]; var g := _grid(); var c := Color(C[2]); var l := vis(); UI.bar(self, Rect2(g.m + 310, 36, 200, 42), c, 1); _tx(UI.F_TITLE, Vector2(g.m + 326, 66), (C[0] as String).to_upper(), 24, UI.INK, 180)
	for i in l.size() + 1:
		var r := _cell(i); var k := clampf(t * 5.0 - i * .06, 0, 1); if k <= 0.0: continue
		r.position.x -= (1.0 - k) * 40.0; var y := r.get_center().y
		if i == l.size():
			draw_rect(r, Color(0, 0, 0, .5 * k)); draw_rect(r, Color(UI.MUTE, .5), false, 2.0); Icons.put(self, "swap", Vector2(r.position.x + 36, y), 17, UI.MUTE); 
			var mo := line(cat).size() - l.size(); _tx(UI.F_TITLE, Vector2(r.position.x + 68, y + (8 if mo == 0 else -2)), "ALL MISSIONS", 22, UI.PAPER); if mo > 0: _tx(UI.F_BODY, Vector2(r.position.x + 68, y + 20), "%d more here you haven't heard about yet" % mo, 16, UI.MUTE, r.size.x - 74)
			continue
		var q: String = l[i]; var st := state(q); var a := 1.0 if st > 0 else .5; draw_rect(r, Color(0, 0, 0, .92 * k)); draw_colored_polygon(PackedVector2Array([r.position, r.position + Vector2(74, 0), r.position + Vector2(52, r.size.y), Vector2(r.position.x, r.end.y)]), Color(c.darkened(.30), (.95 if st > 0 else .35) * k)); if on == i: draw_rect(r, UI.ACID, false, 3.0)
		if st == 3: _tick_(Vector2(r.position.x + 30, y), 11.0, UI.PAPER)
		else: _tx(UI.F_TITLE, Vector2(r.position.x, y + 12), str(i + 1), 34, Color(UI.PAPER, a), 60, HORIZONTAL_ALIGNMENT_CENTER)
		var nm := name_(q); _tx(UI.F_BOLD, Vector2(r.position.x + 86, y - 2), nm, _fit(UI.F_BOLD, nm, 22, r.size.x - 98), Color(UI.PAPER, a)); _tx(UI.F_BODY, Vector2(r.position.x + 86, y + 20), "On your map" if str(G.s.track) == q else ["Not yet", "Ready when you are", "Under way", "Done"][st], 16, UI.ACID if str(G.s.track) == q or st == 2 else UI.MUTE)
func _one() -> void:
	var p := _pane(); if on >= vis().size():
		_tx(UI.F_BODY, Vector2(p.x, 130), "Nothing here yet. Keep an ear out.", 20, UI.PAPER)
		return
	var q: String = vis()[on]; var st := state(q); var c := Color(CATS[cat][2]); var y := 120.0
	for s in _wrap(UI.F_TITLE, name_(q).to_upper(), 28, p.y): _tx(UI.F_TITLE, Vector2(p.x, y), s, 28, UI.PAPER); y += 32.0
	if st == 0: for s in _wrap(UI.F_BODY, why(q), 19, p.y): _tx(UI.F_BODY, Vector2(p.x, y), s, 19, UI.CORAL); y += 24.0
	if tale(q): for s in _wrap(UI.F_BODY, str(Yarns.Y[q.substr(1)].hook), 18, p.y): _tx(UI.F_BODY, Vector2(p.x, y), s, 18, Color(UI.PAPER, .8)); y += 23.0
	elif G.goal(q)[5] > 0: _tx(UI.F_BOLD, Vector2(p.x, y), "Worth %s" % G.gbp(G.goal(q)[5]), 18, UI.ACID); y += 23.0
	var tc := teaches(q).map(func(k): return str(DB.SKILLS[k][0])); var foot := _go().position.y - (52.0 if not tc.is_empty() else 14.0); y += 14.0; var l := steps(q); while l.size() > 2 and y + l.size() * 46.0 > foot + 30.0 and l[0][1] == 2: l.pop_front()
	var y0 := y
	for i in l.size():
		if y > foot - 20.0: break
		var k: int = l[i][1]; var ls := _wrap(UI.F_BODY, l[i][0], 18, p.y - 46); var h := ls.size() * 21.0 + 16.0; var cc := Vector2(p.x + 14, y + 4); if i < l.size() - 1 and y + h < foot - 20.0: draw_line(cc, Vector2(cc.x, y + h + 4), Color(c, .5), 3.0)
		draw_circle(cc, 12.0, c if k == 2 else (UI.ACID if k == 1 else UI.INK), true, -1, true); if k == 0: draw_arc(cc, 11.0, 0, TAU, 24, Color(UI.MUTE, .7), 2.0, true)
		if k == 2: _tick_(cc, 5.0, UI.INK)
		for s in ls: _tx(UI.F_BODY, Vector2(p.x + 42, y + 10), s, 18, UI.PAPER if k > 0 else UI.MUTE); y += 21.0
		y += 16.0
	if not tc.is_empty(): _tx(UI.F_BOLD, Vector2(p.x, _go().position.y - 18), "Teaches " + ", ".join(tc.slice(0, 3)), _fit(UI.F_BOLD, "Teaches " + ", ".join(tc.slice(0, 3)), 18, p.y), c.lightened(.3))
	if _can(): var b := _go(); UI.bar(self, b, UI.ACID, 1, UI.PAPER); _tx(UI.F_TITLE, b.position + Vector2(24, 37), "PUT IT ON MY MAP", _fit(UI.F_TITLE, "PUT IT ON MY MAP", 26, b.size.x - 40), UI.INK)
	elif str(G.s.track) == q: _tx(UI.F_BOLD, _go().position + Vector2(4, 36), "It's on your map.", 20, UI.ACID)
