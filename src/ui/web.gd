class_name Web
extends Control
## The relationship tree: Aethel in the middle, everybody he knows around him, and lines for who belongs to whom. Drag to look about, tap a face for more.
signal done(id)
var at := {}; var off := Vector2.ZERO; var drag := false; var moved := 0.0; var t := 0.0; var closed := false
static func open() -> String:
	if not UI.auto.is_empty(): UI.auto.pop_front(); return ""
	var root := Control.new(); UI._open(root); var bd := UI.Backdrop.new(); bd.set_anchors_preset(Control.PRESET_FULL_RECT); bd.title = "People"; bd.sub = "Tap somebody to ring them or see where you stand"; bd.hue = UI.BLUE; root.add_child(bd)
	var w := Web.new(); w.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(w); UI._back(root, func(): w.done.emit("")); w._lay(); var id: String = await w.done; UI._close(root); return id
func _lay() -> void:
	at.clear(); var F: Array = DB.FRIENDS.keys(); for i in F.size(): var a := TAU * i / F.size() - PI * .5; at["f:" + F[i]] = Vector2(cos(a) * 1.25, sin(a)) * 150.0
	var K := Folk.K(); var ids := K.keys(); ids.sort_custom(func(a, b): return absf(K[a].rel) > absf(K[b].rel)); var n := 0
	for id in ids: # relatives sit beside each other, further out
		if at.has(id): continue
		var a := -PI * .5 + n * 2.39996; var r := 265.0 + 26.0 * sqrt(float(n)) * 2.0; at[id] = Vector2(cos(a) * 1.35, sin(a)) * r; n += 1; var k := 0
		for o in K[id].kin: if K.has(o) and not at.has(o): at[o] = at[id] + Vector2(cos(a + .9 - k * 1.8) * 1.5, sin(a + .9 - k * 1.8)) * 105.0; k += 1
	for it in 60: # push apart
		for p in at: for q in at:
			if p == q: continue
			var d: Vector2 = (at[p] - at[q]) * Vector2(.62, 1.0); var l := d.length(); if l < 84.0 and not (p as String).begins_with("f:"): at[p] += (d / maxf(l, .1) if l > .1 else Vector2.RIGHT) * (84.0 - l) * .3
func _process(d: float) -> void: t += d; queue_redraw()
func _mid() -> Vector2: return size * Vector2(.5, .56) + off
func _gui_input(e: InputEvent) -> void:
	if (e is InputEventScreenDrag) or (e is InputEventMouseMotion and drag): off += e.relative; moved += e.relative.length()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: drag = true; moved = 0.0
		else:
			drag = false
			if moved < 12.0 and not closed: for id in at: if (at[id] + _mid()).distance_to(e.position) < 42.0: closed = true; Au.play("ok"); done.emit(id); return
func _tag(p: Vector2, nm: String, sub: String, c: Color, r: float, faded := false) -> void:
	draw_circle(p, r + 4.0, Color(c, .35 if faded else 1.0)); draw_circle(p, r, UI.INK); var ini := ""; for q in nm.split(" ").slice(0, 2): ini += q.left(1)
	draw_string(UI.F_TITLE, p + Vector2(-r, r * .36), ini, HORIZONTAL_ALIGNMENT_CENTER, r * 2, int(r * .95), Color(UI.PAPER, .45 if faded else 1.0))
	var a := nm.split(" ")[0]; draw_string(UI.F_BOLD, p + Vector2(-90, r + 24), a, HORIZONTAL_ALIGNMENT_CENTER, 180, 20, Color(UI.PAPER, .55 if faded else 1.0)); draw_string(UI.F_BODY, p + Vector2(-90, r + 41), sub, HORIZONTAL_ALIGNMENT_CENTER, 180, 14, Color(c, .6 if faded else 1.0))
func _line(a: Vector2, b: Vector2, c: Color, w: float, word := "") -> void:
	draw_line(a, b, c, w, true)
	if word != "": var m := (a + b) * .5; var tw := UI.F_BODY.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x; draw_rect(Rect2(m - Vector2(tw * .5 + 5, 11), Vector2(tw + 10, 18)), Color(UI.INK, .9)); draw_string(UI.F_BODY, m + Vector2(-tw * .5, 3), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, c)
func _draw() -> void:
	var m := _mid(); var g := smoothstep(0.0, .4, t); var K := Folk.K()
	for id in at:
		var p: Vector2 = m + at[id] * g
		if (id as String).begins_with("f:"): var r: int = G.s.friends[id.substr(2)][0]; _line(m, p, Color(DB.FRIENDS[id.substr(2)].col, .25 + r * .15), 2.0 + r)
		elif K[id].look != "": _line(m, p, Color(Folk.col(K[id]), clampf(.2 + absf(K[id].rel) * .008, .2, .95)), 1.5 + absf(K[id].rel) * .05)
	var seen := {}
	for id in K: for o in K[id].kin: if at.has(o) and not seen.has(o + id): seen[id + o] = 1; _line(m + at[id] * g, m + at[o] * g, Color("ffd27a"), 2.0, K[id].kin[o])
	_tag(m, G.s.name, "You", UI.ACID, 40.0)
	for id in at:
		var p: Vector2 = m + at[id] * g
		if (id as String).begins_with("f:"): var F: Dictionary = DB.FRIENDS[id.substr(2)]; var r: int = G.s.friends[id.substr(2)][0]; _tag(p, F.name, "Rank %d" % r if r > 0 else "Not met yet", Color(F.col), 30.0, r == 0)
		else: var q: Dictionary = K[id]; _tag(p, q.name, Folk.rank(q).capitalize() if q.look != "" else "Not met yet", Folk.col(q), 25.0, q.look == "")
