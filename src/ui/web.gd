class_name Web
extends Control
## The relationship tree: Aethel in the middle, everybody he knows around him, and lines for who belongs to whom. Drag to look about, tap a face for more.
signal done(id)
var at := {}; var off := Vector2.ZERO; var drag := false; var moved := 0.0; var t := 0.0; var closed := false; var fit := 1.0
static func open() -> String:
	if not UI.auto.is_empty(): UI.auto.pop_front(); return ""
	var root := Control.new(); UI._open(root); var bd := UI.Backdrop.new(); bd.set_anchors_preset(Control.PRESET_FULL_RECT); bd.title = "People"; bd.sub = "Tap somebody to ring them or see where you stand"; bd.hue = UI.BLUE; root.add_child(bd)
	var w := Web.new(); w.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(w); UI._back(root, func(): w.done.emit("")); w._lay(); var id: String = await w.done; UI._close(root); return id
func _lay() -> void:
	at.clear(); var F: Array = DB.FRIENDS.keys(); for i in F.size(): var a := TAU * i / F.size() - PI * .5; at["f:" + F[i]] = Vector2(cos(a) * 1.25, sin(a)) * 185.0
	var K := Folk.K(); var ids := K.keys(); ids.sort_custom(func(a, b): return absf(K[a].rel) > absf(K[b].rel)); var n := 0
	for id in ids: # relatives sit beside each other, further out
		if at.has(id): continue
		var a := -PI * .5 + n * 2.39996; var r := 330.0 + 30.0 * sqrt(float(n)) * 2.0; at[id] = Vector2(cos(a) * 1.35, sin(a)) * r; n += 1; var k := 0
		for o in K[id].kin: if K.has(o) and not at.has(o): at[o] = at[id] + Vector2(cos(a + .9 - k * 1.8) * 1.5, sin(a + .9 - k * 1.8)) * 125.0; k += 1
	for h in G.s.get("heard", []): # names that have come up in conversation
		if K.has("c_" + str(h)) or at.has("f:" + str(h)) or not Cast.P.has(h): continue
		var by := ties(h); var a := n * 2.39996; var c0: Vector2 = at[by[0]] if not by.is_empty() else Vector2(cos(a) * 1.35, sin(a)) * 480.0; at["w:" + str(h)] = c0 * 1.25 + Vector2(cos(a), sin(a)) * 100.0; n += 1
	for it in 90: # push apart
		for p in at: for q in at:
			if p == q: continue
			var d: Vector2 = (at[p] - at[q]) * Vector2(.62, 1.0); var l := d.length(); if l < 112.0 and not (p as String).begins_with("f:"): at[p] += (d / maxf(l, .1) if l > .1 else Vector2.RIGHT) * (112.0 - l) * .3
## Who on the web is tied to one of the town's people, and how: works both ways round, whoever told you
func ties(id: String) -> Array:
	var o := []
	for k in at:
		var c := cast_of(k); if c == "" or c == id: continue
		if (Cast.P.has(c) and Cast.P[c][7].has(id)) or Cast.P[id][7].has(c): o.append(k)
	return o
static func cast_of(k: String) -> String:
	if k.begins_with("f:") or k.begins_with("w:"): return k.substr(2)
	return k.substr(2) if k.begins_with("c_") else ""
func _process(d: float) -> void:
	var ex := Vector2(1, 1); for p in at.values(): ex = ex.max((p as Vector2).abs())
	fit = clampf(minf((size.x * .5 - 70.0) / ex.x, (size.y * .5 - 60.0) / ex.y), .82, 1.0); t += d; queue_redraw()
func _mid() -> Vector2: return size * Vector2(.5, .56) + off
func _gui_input(e: InputEvent) -> void:
	if (e is InputEventScreenDrag) or (e is InputEventMouseMotion and drag): off += e.relative; moved += e.relative.length()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: drag = true; moved = 0.0
		else:
			drag = false
			if moved < 12.0 and not closed: for id in at: if (at[id] * fit + _mid()).distance_to(e.position) < 42.0: closed = true; Au.play("ok"); done.emit(id); return
var _looks := {}
func look_of(id: String) -> Dictionary:
	if not _looks.has(id): _looks[id] = G.s.look if id == "" else (Interior.friend_look(id.substr(2)) if id.begins_with("f:") else (CastLooks.of(id.substr(2)) if id.begins_with("w:") else (Folk.looks(G.s.known[id]) if G.s.known[id].look != "" else {})))
	return _looks[id]
func _tag(id: String, p: Vector2, nm: String, sub: String, c: Color, r: float, faded := false, mood := "") -> void:
	Faces.disc(self, p, r, look_of(id), nm, c, .38 if faded else 1.0, mood)
	var a := nm if nm.length() < 8 else nm.split(" ")[0]; if a in ["Sgt.", "PC", "DI", "Dr"]: a = nm.split(" ")[-1]
	var tw := maxf(UI.F_BOLD.get_string_size(a, 0, -1, 20).x, UI.F_BODY.get_string_size(sub, 0, -1, 14).x); draw_rect(Rect2(p + Vector2(-tw * .5 - 6, r + 7), Vector2(tw + 12, 39)), Color(UI.INK, .62)); draw_string(UI.F_BOLD, p + Vector2(-90, r + 24), a, HORIZONTAL_ALIGNMENT_CENTER, 180, 20, Color(UI.PAPER, .55 if faded else 1.0)); draw_string(UI.F_BODY, p + Vector2(-90, r + 41), sub, HORIZONTAL_ALIGNMENT_CENTER, 180, 14, Color(c, .6 if faded else 1.0))
func _line(a: Vector2, b: Vector2, c: Color, w: float, word := "") -> void:
	draw_line(a, b, c, w, true)
	if word != "": var m := (a + b) * .5; var tw := UI.F_BODY.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x; draw_rect(Rect2(m - Vector2(tw * .5 + 5, 11), Vector2(tw + 10, 18)), Color(UI.INK, .9)); draw_string(UI.F_BODY, m + Vector2(-tw * .5, 3), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, c)
func _draw() -> void:
	var m := _mid(); var g := smoothstep(0.0, .4, t) * fit; var K := Folk.K()
	for id in at:
		var p: Vector2 = m + at[id] * g
		if (id as String).begins_with("f:"): var r: int = G.s.friends[id.substr(2)][0]; _line(m, p, Color(DB.FRIENDS[id.substr(2)].col, .25 + r * .15), 2.0 + r)
		elif (id as String).begins_with("w:"): pass
		elif K[id].look != "": _line(m, p, Color(Folk.col(K[id]), clampf(.2 + absf(K[id].rel) * .008, .2, .95)), 1.5 + absf(K[id].rel) * .05)
	var seen := {}
	for id in K: for o in K[id].kin: if at.has(o) and not seen.has(o + id): seen[id + o] = 1; _line(m + at[id] * g, m + at[o] * g, Color("ffd27a"), 2.0, K[id].kin[o])
	for id in at: # the town's own ties: gold between people you know, dashed to those you have only heard of
		var c := cast_of(id); if c == "" or not Cast.P.has(c): continue
		for o in Cast.P[c][7]:
			var k := "f:" + str(o); if not at.has(k): k = "c_" + str(o); if not at.has(k): k = "w:" + str(o)
			if not at.has(k) or seen.has(k + id) or seen.has(id + k): continue
			seen[id + k] = 1; var a: Vector2 = m + at[id] * g; var b: Vector2 = m + at[k] * g
			if (id as String).begins_with("w:") or k.begins_with("w:"): draw_dashed_line(a, b, Color("ffd27a", .5), 1.5, 9.0)
			else: _line(a, b, Color("ffd27a"), 2.0, Cast.P[c][7][o])
	_tag("", m, G.s.name, "You", UI.ACID, 52.0, false, "smile")
	for id in at:
		var p: Vector2 = m + at[id] * g
		if (id as String).begins_with("f:"): var F: Dictionary = DB.FRIENDS[id.substr(2)]; var r: int = G.s.friends[id.substr(2)][0]; _tag(id, p, F.name, "Rank %d" % r if r > 0 else "Not met yet", Color(F.col), 38.0, r == 0, "smile" if r > 1 else "")
		elif (id as String).begins_with("w:"): var c: Array = Cast.P[id.substr(2)]; _tag(id, p, Cast.first(id.substr(2)), "Heard of", UI.MUTE, 27.0, true)
		else: var q: Dictionary = K[id]; _tag(id, p, q.name, Folk.rank(q).capitalize() if q.look != "" else "Not met yet", Folk.col(q), 33.0, q.look == "", "smile" if q.rel > 25 else ("angry" if q.rel < -15 else ""))
