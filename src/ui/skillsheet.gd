class_name SkillSheet
extends Control
## Every skill, by kind: nine squares, and the skills inside each. Tap one to see its tree and what it opens up.
signal done
const CATS := [ # name, icon, colour, what's in it
	["Mind", "study", "3f9bff", ["academics", "tech", "law", "medicine", "ball"]],
	["Creative", "deco", "c25a82", ["art", "music", "singing", "comedy", "stage"]],
	["Fitness", "gym", "8fe04a", ["fitness", "strength", "cycling", "swimming", "agility"]],
	["Sport", "trophy", "3b8f6b", ["football", "cricket", "rugby", "golf", "esports"]],
	["Hands on", "wrench", "d9a35c", ["mechanics", "repair", "driving", "cooking"]],
	["Outdoors", "leaf", "6fbf5a", ["gardening", "archaeology", "fishing"]],
	["Business", "biz", "ffe11a", ["business", "charisma", "retail", "gambling"]],
	["Fighting", "fight", "ff4f5e", ["brawling", "weapons", "guns"]],
	["Underworld", "sneak", "9a6bff", ["pickpocket", "burglary", "dealing", "holdups", "stealth"]]]
var cat := -1 ## which square is open. -1: all nine
func vis() -> Array: return CATS[cat][3] if cat >= 0 else []
func show_(k: String) -> void: ## straight to one skill
	on = ks.find(k); pick = []; tab = 0
	for i in CATS.size(): if k in CATS[i][3]: cat = i
func _news() -> Array: ## what the first page points at: abilities waiting, then whatever is nearest to a level
	var o := []; for k in ks: if Perk.points(k) > 0: o.append([k, 1])
	o.sort_custom(func(a, b): return G.lvl(a[0]) > G.lvl(b[0])); o = o.slice(0, 4); var l: Array = ks.filter(func(k): return float(G.s.xp.get(k, 0.0)) > 0.0 and G.lvl(k) < G.TOP); l.sort_custom(func(a, b): return G.xp_part(a) > G.xp_part(b))
	for k in l: if o.size() < 8 and not o.any(func(q): return q[0] == k): o.append([k, 0])
	return o
func _row(i: int) -> Rect2: var p := _pane(); var h := minf(66.0, (size.y - 190.0) / 8.0); return Rect2(p.x, 168 + i * h, p.y - 4, h - 7)
const ICON := {academics = "study", tech = "laptop", business = "biz", law = "paper", charisma = "talk", medicine = "heal", art = "deco", ball = "trophy", music = "music", singing = "mic", comedy = "laugh", stage = "star", esports = "pad", football = "trophy", cricket = "bat", rugby = "flag", golf = "flag", repair = "wrench", mechanics = "engine", gardening = "leaf", archaeology = "ammonite", cycling = "bike", swimming = "swimmer", agility = "climb", guns = "sights", fitness = "run", strength = "gym", cooking = "cook", fishing = "worm", driving = "wheel", retail = "shop", gambling = "dice", brawling = "fight", weapons = "bat", pickpocket = "pick", burglary = "lockpick", dealing = "deal", holdups = "rob", stealth = "sneak"}
var ks: Array = DB.SKILLS.keys(); var on := 0; var t := 0.0; var down := Vector2.INF; var top := 0.0; var pull := 0.0; var tab := 0; var pick := []; var pop := 0.0 ## tab: 0 the tree, 1 the levels. pick: [path, 1 or 2]
static func open() -> void:
	if not UI.auto.is_empty(): UI.auto.pop_front(); await UI.get_tree().process_frame; return
	var s := SkillSheet.new(); s.set_meta("covers", true); UI._open(s); Au.play("tick"); await s.done; UI._close(s)
func _place() -> void: pass
func _process(d: float) -> void: t += d; pop = maxf(0.0, pop - d * 2.0); queue_redraw()
func _grid() -> Dictionary:
	var m := UI.margin(); var w := size.x * (.60 if size.x > size.y * 1.35 else .56) - m; var n := 3 if cat < 0 else 2; var rows := 3 if cat < 0 else maxi(2, ceili((vis().size() + 1) / 2.0)); var y := 104.0; var h := (size.y - y - 20.0) / rows
	return {m = m, w = w, n = n, y = y, c = Vector2(w / n, h)}
func _cell(i: int) -> Rect2: var g := _grid(); return Rect2(Vector2(g.m + (i % int(g.n)) * g.c.x, g.y + (i / int(g.n)) * g.c.y) + Vector2(5, 5), g.c - Vector2(10, 10)) ## the last one on a category's page goes back to all nine
func _back() -> Rect2: return Rect2(size.x - UI.margin() - 118, 22, 118, 50)
func spots() -> Array: # for a controller
	var o: Array = range(9 if cat < 0 else vis().size() + 1).map(func(i): return _cell(i)); o.append(_back())
	if cat < 0: o.append_array(range(_news().size()).map(func(i): return _row(i))); return o
	o.append_array([_tab(0), _tab(1)])
	if tab == 0: for a in 2: for i in [1, 2, 3]: o.append(_node(a, i))
	if tab == 0 and _can(): o.append(_learn())
	return o
func _pane() -> Vector2: var g := _grid(); var x: float = g.m + g.w + 84.0; return Vector2(x, size.x - UI.margin() - x)
func _tab(i: int) -> Rect2: var p := _pane(); return Rect2(p.x + i * p.y * .5, 220, p.y * .5 - 4, 38)
func _node(a: int, i: int) -> Rect2: var p := _pane(); var h := clampf((size.y - 504.0) / 3.0, 46.0, 84.0); return Rect2(p.x + a * p.y * .5, 302 + (i - 1) * (h + 12), p.y * .5 - 8, h)
func _learn() -> Rect2: var p := _pane(); return Rect2(p.x, minf(size.y - 66, _node(0, 3).end.y + 84), p.y - 4, 54)
func _can() -> bool: return pick.size() == 2 and Perk.open(ks[on], pick[0], pick[1])
func _wrap(f: Font, s: String, z: int, w: float) -> Array:
	var o := []; var l := ""
	for x in s.split(" "):
		var n := x if l == "" else l + " " + x
		if l != "" and f.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x > w: o.append(l); l = x
		else: l = n
	o.append(l); return o
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		if _back().has_point(e.position): Au.play("back"); done.emit(); return
		if cat < 0:
			for i in 9: if _cell(i).has_point(e.position): cat = i; t = .12; on = ks.find(best(i)); pick = []; Au.play("tick"); return
			var l := _news()
			for i in l.size(): if _row(i).has_point(e.position): show_(l[i][0]); t = .12; Au.play("tick"); return
			return
		for i in vis().size() + 1:
			if not _cell(i).has_point(e.position): continue
			Au.play("tick"); pick = []
			if i == vis().size(): cat = -1; t = .12
			else: on = ks.find(vis()[i])
			return
		for i in 2: if _tab(i).has_point(e.position): tab = i; Au.play("tick"); return
		if tab == 1: return
		if _can() and _learn().has_point(e.position): _take(); return
		for a in 2: for i in [1, 2, 3]: if _node(a, i).has_point(e.position): pick = [a, i]; Au.play("tick"); return
func _take() -> void:
	if not _can(): Au.play("no"); return
	Perk.take(ks[on], pick[0], pick[1]); pop = 1.0; Au.play("level")
func best(c: int) -> String: var l: Array = CATS[c][3].duplicate(); l.sort_custom(func(a, b): return Perk.points(a) * 100 + G.lvl(a) > Perk.points(b) * 100 + G.lvl(b)); return l[0]
func _unhandled_input(e: InputEvent) -> void:
	if not e.is_action_pressed("ui_cancel"): return
	if cat >= 0: cat = -1
	else: done.emit()
func _tx(f: Font, p: Vector2, s: String, sz: int, c: Color, w := -1.0, al := HORIZONTAL_ALIGNMENT_LEFT) -> void: draw_string(f, p, s, al, w, sz, c)
func _draw() -> void:
	var s := size; var e := 1.0 - pow(1.0 - clampf(t * 4, 0, 1), 3); draw_rect(Rect2(Vector2.ZERO, s), UI.NAVY)
	var col := Color(DB.SKILLS[ks[on]][2]); var g := _grid(); var px: float = g.m + g.w + 22.0
	draw_colored_polygon(PackedVector2Array([Vector2(px + 60, 0), Vector2(s.x, 0), Vector2(s.x, s.y), Vector2(px - 40, s.y)]), UI.DEEP); draw_colored_polygon(PackedVector2Array([Vector2(px + 55, 0), Vector2(px + 60, 0), Vector2(px - 40, s.y), Vector2(px - 45, s.y)]), UI.ACID)
	UI.dots(self, Rect2(s.x * .76, s.y * .62, s.x * .24, s.y * .38), Color(UI.INK, .35), 16)
	UI.bar(self, Rect2(0, 24, (g.m + 230) * e, 60), Color(0, 0, 0, .97), 1, UI.ACID); UI.ransom(self, "SKILLS", Vector2(g.m, 70), 44)
	if cat < 0: _nine(); _first(px); _bk(); return
	UI.bar(self, Rect2(g.m + 250, 36, 210, 42), Color(CATS[cat][2]), 1); _tx(UI.F_TITLE, Vector2(g.m + 266, 66), (CATS[cat][0] as String).to_upper(), 25, UI.INK, 190)
	for i in vis().size() + 1:
		var r := _cell(i); var k := clampf(t * 5.0 - i * .08, 0, 1); if k <= 0.0: continue
		r.position.x -= (1.0 - k) * 40.0
		if i == vis().size():
			draw_rect(r, Color(0, 0, 0, .5 * k)); draw_rect(r, Color(UI.MUTE, .5), false, 2.0); Icons.put(self, "swap", r.get_center() - Vector2(0, 16), 24, UI.MUTE); _tx(UI.F_TITLE, Vector2(r.position.x, r.get_center().y + 42), "ALL SKILLS", 24, UI.PAPER, r.size.x, HORIZONTAL_ALIGNMENT_CENTER); continue
		var q: String = vis()[i]; var c := Color(DB.SKILLS[q][2]); var l := G.lvl(q); var hot: bool = ks[on] == q; var y := r.get_center().y
		draw_rect(r, Color(0, 0, 0, .92 * k)); draw_colored_polygon(PackedVector2Array([r.position, r.position + Vector2(r.size.x * .42, 0), r.position + Vector2(r.size.x * .26, r.size.y), Vector2(r.position.x, r.end.y)]), Color(c.darkened(.35), .85 if hot else .45)); if hot: draw_rect(r, UI.ACID, false, 3.0)
		var ir := minf(r.size.y * .25, 40.0); Icons.put(self, ICON.get(q, "star"), Vector2(r.position.x + 22 + ir, y - 8), ir, c.lightened(.45)); _tx(UI.F_TITLE, Vector2(r.end.x - 132, y + 12), str(l), 58, UI.ACID if l < G.TOP else Color("ffd23f"), 76, HORIZONTAL_ALIGNMENT_RIGHT); _tx(UI.F_BODY, Vector2(r.end.x - 52, y + 10), "/%d" % G.TOP, 19, UI.MUTE)
		_tx(UI.F_BOLD, Vector2(r.position.x + 14, r.end.y - 18), DB.SKILLS[q][0], 23, UI.PAPER, r.size.x - 28); draw_rect(Rect2(r.position.x, r.end.y - 9, r.size.x, 9), Color(1, 1, 1, .10)); draw_rect(Rect2(r.position.x, r.end.y - 9, r.size.x * G.xp_part(q) * k, 9), c)
		if Perk.points(q) > 0: _dot(Vector2(r.end.x - 20, r.position.y + 20), Perk.points(q))
	# the one picked out
	var q: String = ks[on]; var l := G.lvl(q); var x := px + 62.0; var w := s.x - UI.margin() - x; var xp: float = G.s.xp.get(q, 0.0)
	Icons.put(self, ICON.get(q, "star"), Vector2(x + 26, 128), 26, col.lightened(.25)); _tx(UI.F_TITLE, Vector2(x + 64, 126), DB.SKILLS[q][0].to_upper(), 30, UI.PAPER, w - 64); _tx(UI.F_BOLD, Vector2(x + 64, 150), "Level %d of %d" % [l, G.TOP], 18, UI.ACID)
	draw_rect(Rect2(x, 172, w, 14), Color(0, 0, 0, .8)); draw_rect(Rect2(x, 172, w * G.xp_part(q), 14), col); _tx(UI.F_BODY, Vector2(x, 208), "%s xp" % _n(xp), 17, UI.PAPER); _tx(UI.F_BODY, Vector2(x, 208), "MAXED" if l >= G.TOP else "%s to level %d" % [_n(G.xp_for(l + 1) - xp), l + 1], 17, Color(UI.PAPER, .8), w, HORIZONTAL_ALIGNMENT_RIGHT)
	var pt := Perk.points(q)
	for i in 2:
		var tr := _tab(i); UI.bar(self, tr, Color(0, 0, 0, .95) if tab == i else Color(0, 0, 0, .45), 1, UI.ACID if tab == i else Color(UI.MUTE, .4)); _tx(UI.F_TITLE, tr.position + Vector2(16, 27), ["ABILITIES", "LEVELS"][i], 20, UI.PAPER if tab == i else UI.MUTE)
		if i == 0 and pt > 0: draw_circle(Vector2(tr.end.x - 24, tr.get_center().y), 13, UI.ACID, true, -1, true); _tx(UI.F_TITLE, Vector2(tr.end.x - 37, tr.get_center().y + 8), str(pt), 20, UI.INK, 26, HORIZONTAL_ALIGNMENT_CENTER)
	if tab == 0: _tree(q, col, l, pt); _bk(); return
	var un: Array = DB.UNLOCKS[q].duplicate(); for b in Banter.L: if b[0] == q: un.append([b[1], "Say: \"%s\"" % b[2]])
	un.sort_custom(func(a, b): return a[0] < b[0]); var y := 270.0; var rh := clampf((s.y - y - 20) / un.size(), 24.0, 40.0)
	for u in un:
		if y + rh > s.y - 6: break
		var got: bool = l >= int(u[0]); draw_rect(Rect2(x, y, w, rh - 4), Color(0, 0, 0, .72 if got else .40)); draw_rect(Rect2(x, y, 4, rh - 4), col if got else Color(UI.MUTE, .5))
		var fs := 17; var by := y + rh * .5 + 4; _tx(UI.F_TITLE, Vector2(x + 8, by), str(u[0]), 18, UI.ACID if got else UI.MUTE, 30, HORIZONTAL_ALIGNMENT_RIGHT); while fs > 14 and UI.F_BODY.get_string_size(u[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w - 58: fs -= 1
		var tx: String = u[1]
		if UI.F_BODY.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w - 58:
			while tx.length() > 4 and UI.F_BODY.get_string_size(tx + '..."', HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w - 58: tx = tx.left(-1)
			tx = tx.strip_edges() + '...' + ('"' if (u[1] as String).ends_with('"') else '')
		_tx(UI.F_BODY, Vector2(x + 48, by), tx, fs, UI.PAPER if got else Color(UI.PAPER, .55), w - 54); y += rh
	_bk()
func _tree(q: String, col: Color, l: int, pt: int) -> void:
	var P: Array = Perk.T[q]; var pn := _pane()
	for a in 2:
		var n1 := _node(a, 1); _tx(UI.F_BOLD, Vector2(n1.position.x + 4, 290), P[a][0], 17, col.lightened(.35), n1.size.x)
		for i in [1, 2]: var u := _node(a, i); draw_line(Vector2(u.position.x + 26, u.end.y), Vector2(u.position.x + 26, u.end.y + 12), col if Perk.on(P[a][i][0]) else Color(UI.MUTE, .45), 5.0)
		for i in [1, 2, 3]:
			var r := _node(a, i); var id: Array = P[a][i]; var has := Perk.on(id[0]); var can := Perk.open(q, a, i); var sel: bool = pick == [a, i]; if sel: r = r.grow(2.0 + sin(minf(pop, 1.0) * PI) * 6.0)
			draw_rect(r, Color(col.darkened(.45), .95) if has else Color(0, 0, 0, .82 if can else .5)); draw_rect(r, UI.ACID if sel else (col if has or can else Color(UI.MUTE, .35)), false, 3.0 if sel else 2.0)
			var ls := _wrap(UI.F_BOLD, id[1], 17, r.size.x - 44); var y := r.get_center().y - (ls.size() - 1) * 10.0 + 6.0; for s in ls: _tx(UI.F_BOLD, Vector2(r.position.x + 12, y), s, 17, UI.PAPER if has or can else Color(UI.PAPER, .5)); y += 20.0
			var c := Vector2(r.end.x - 18, r.position.y + 18)
			if has: draw_polyline(PackedVector2Array([c + Vector2(-7, 0), c + Vector2(-2, 6), c + Vector2(8, -6)]), UI.ACID, 3.0, true)
			elif can: draw_circle(c, 6, UI.ACID, true, -1, true)
	var y := _node(0, 3).end.y + 26.0; var msg := "Tap one to see what it does." if pt > 0 or Perk.spent(q) > 0 else "Your first point comes at level %d." % Perk.AT[0]; if pt == 0 and Perk.spent(q) > 0: msg = "All six are yours." if Perk.spent(q) >= 6 else "Next point at level %d." % Perk.next_at(q)
	if pick.size() == 2: var id: Array = P[pick[0]][pick[1]]; msg = id[2] + "."; if not Perk.on(id[0]) and not _can(): msg += " " + ("Needs %s first." % P[pick[0]][pick[1] - 1][1] if pick[1] > 1 and not Perk.on(P[pick[0]][pick[1] - 1][0]) else "Next point at level %d." % Perk.next_at(q))
	for s in _wrap(UI.F_BODY, msg, 19, pn.y - 10): _tx(UI.F_BODY, Vector2(pn.x + 2, y), s, 19, UI.PAPER); y += 25.0
	if _can(): var b := _learn(); UI.bar(self, b, UI.ACID, 1, UI.PAPER); _tx(UI.F_TITLE, b.position + Vector2(24, 36), "LEARN IT", 26, UI.INK); _tx(UI.F_BOLD, b.position + Vector2(0, 35), "%d point%s left" % [pt, "" if pt == 1 else "s"], 18, UI.INK, b.size.x - 28, HORIZONTAL_ALIGNMENT_RIGHT)
func _bk() -> void:
	var bk := _back(); UI.bar(self, bk, Color(0, 0, 0, .95), 1, UI.ACID); _tx(UI.F_TITLE, bk.position + Vector2(24, 33), "BACK", 24, UI.PAPER)
static func _n(v: float) -> String:
	var s := str(maxi(0, int(ceil(v)))); var o := ""
	while s.length() > 3: o = "," + s.right(3) + o; s = s.left(-3)
	return s + o
func _dot(p: Vector2, n: int) -> void: draw_circle(p, 14.0 + sin(t * 4.0), UI.ACID, true, -1, true); _tx(UI.F_TITLE, p + Vector2(-14, 8), str(n), 21, UI.INK, 28, HORIZONTAL_ALIGNMENT_CENTER)
func _nine() -> void:
	for i in 9:
		var r := _cell(i); var k := clampf(t * 5.0 - i * .07, 0, 1); if k <= 0.0: continue
		r.position.y += (1.0 - k) * 30.0; var C: Array = CATS[i]; var c := Color(C[2]); var lv := 0; var pt := 0; for q in C[3]: lv += G.lvl(q); pt += Perk.points(q)
		draw_rect(r, Color(0, 0, 0, .92 * k)); draw_colored_polygon(PackedVector2Array([Vector2(r.position.x, r.position.y), Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.position.y + r.size.y * .46), Vector2(r.position.x, r.position.y + r.size.y * .66)]), Color(c.darkened(.28), .95 * k))
		UI.dots(self, Rect2(r.position + Vector2(r.size.x * .55, 0), Vector2(r.size.x * .45, r.size.y * .40)), Color(UI.INK, .22 * k), 12); var ir := minf(r.size.y * .24, r.size.x * .2); Icons.put(self, C[1], Vector2(r.position.x + r.size.x * .5, r.position.y + r.size.y * .31), ir, Color(1, 1, 1, k))
		_tx(UI.F_TITLE, Vector2(r.position.x + 14, r.end.y - r.size.y * .15), (C[0] as String).to_upper(), 27 if UI.F_TITLE.get_string_size((C[0] as String).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x < r.size.x - 72 else 21, Color(UI.PAPER, k), r.size.x - 70); _tx(UI.F_TITLE, Vector2(r.end.x - 66, r.end.y - r.size.y * .15), str(lv), 27, Color(UI.ACID, k), 52, HORIZONTAL_ALIGNMENT_RIGHT); if pt > 0: _dot(r.position + Vector2(r.size.x - 20, 20), pt)
func _first(_px: float) -> void:
	var p := _pane(); _tx(UI.F_BOLD, Vector2(p.x, 112), "TOTAL LEVEL", 17, UI.MUTE); _tx(UI.F_TITLE, Vector2(p.x, 152), str(G.total_level()), 42, UI.ACID); var l := _news(); var n := 0; for k in ks: n += Perk.points(k)
	_tx(UI.F_BOLD, Vector2(p.x + 130, 130), "%d %s to learn" % [n, "ability" if n == 1 else "abilities"] if n > 0 else "Nearest to a level", 20, UI.PAPER); if l.is_empty(): _tx(UI.F_BODY, Vector2(p.x, 200), "Do anything at all and it starts here.", 19, UI.MUTE, p.y)
	for i in l.size():
		var r := _row(i); var k: String = l[i][0]; var c := Color(DB.SKILLS[k][2]); draw_rect(r, Color(0, 0, 0, .85)); draw_rect(Rect2(r.position, Vector2(4, r.size.y)), c); var y := r.get_center().y; Icons.put(self, ICON.get(k, "star"), Vector2(r.position.x + 28, y - 2), 15, c.lightened(.3))
		_tx(UI.F_BOLD, Vector2(r.position.x + 54, y + 5), DB.SKILLS[k][0], 19, UI.PAPER, r.size.x - 190); draw_rect(Rect2(r.position.x + 4, r.end.y - 5, (r.size.x - 4) * G.xp_part(k), 5), c)
		if l[i][1] == 1: _tx(UI.F_TITLE, Vector2(r.end.x - 130, y + 6), "LEARN", 20, UI.ACID, 84, HORIZONTAL_ALIGNMENT_RIGHT); _dot(Vector2(r.end.x - 24, y - 2), Perk.points(k))
		else: _tx(UI.F_TITLE, Vector2(r.end.x - 120, y + 6), str(G.lvl(k)), 24, UI.ACID, 106, HORIZONTAL_ALIGNMENT_RIGHT)
