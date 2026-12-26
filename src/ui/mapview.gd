class_name MapView
extends Control
## Full-screen town map. Drag to pan, tap a place to set a waypoint.
signal done
var w: World; var c := Vector2(-90, -60); var k := 2.1; var moved := 0.0; var sel := ""; var t := 0.0; var pinch := {}; var pd := 0.0
const CAT := {costless = "e", chippy = "e", cafe = "e", kebab = "e", pub = "e", college = "m", library = "m", law = "m", tech = "m", jobs = "m", hospital = "m", estate = "p", bank = "p", furniture = "p", dealer = "p", pawn = "s", hardware = "s", offie = "s", casino = "f", club = "f", gym = "f", flat = "h"}
const COL := {e = "ff8a3c", m = "19d3c5", p = "ffe11a", s = "ff4f5e", f = "c78bff", h = "f7f1e3"}
static func open(ww: World) -> void:
	if not UI.auto.is_empty(): return
	var m := MapView.new(); m.w = ww; var p := ww.outside_pos(); m.c = Vector2(p.x, p.z); UI._open(m); m.mouse_filter = Control.MOUSE_FILTER_STOP; UI._back(m, func(): m.done.emit()); Au.play("open"); await m.done; UI._close(m)
func pt(v: Vector3) -> Vector2: return size * .5 + (Vector2(v.x, v.z) - c) * k
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: k = minf(4, k * 1.1)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: k = maxf(.7, k / 1.1)
		elif e.pressed: moved = 0
		elif moved < 14 and pinch.size() < 2: _tap(e.position)
	elif e is InputEventMouseMotion and e.button_mask and pinch.size() < 2: c -= e.relative / k; moved += e.relative.length()
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed: pinch[e.index] = e.position
		else: pinch.erase(e.index)
		pd = 0
	elif e is InputEventScreenDrag and pinch.has(e.index):
		pinch[e.index] = e.position
		if pinch.size() == 2:
			var v := pinch.values(); var d: float = v[0].distance_to(v[1])
			if pd > 0: k = clampf(k * d / pd, .7, 4)
			pd = d; moved = 99
func _tap(p: Vector2) -> void:
	var b := ""; var bd := 34.0
	for id in w.town.places:
		var d := pt(w.town.places[id].pos).distance_to(p)
		if d < bd: bd = d; b = id
	if b != "": sel = b; var q: Vector3 = w.town.places[b].pos; G.s.flags.wp = [q.x, q.z]
	else: sel = ""; var q := c + (p - size * .5) / k; G.s.flags.wp = [q.x, q.y]
	Au.play("ok")
func _process(d: float) -> void: t += d; queue_redraw()
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("14306a")); var tw := w.town; var land := PackedVector2Array(); var z := -430.0
	while z <= 420: land.append(pt(Vector3(Town.esp(z), 0, z))); z += 25
	land.append(pt(Vector3(-1200, 0, 420))); land.append(pt(Vector3(-1200, 0, -430))); draw_colored_polygon(land, UI.INK); UI.dots(self, Rect2(0, 0, size.x, size.y), Color(UI.TEAL, .06), 26)
	for b in tw.blocks: if b.rect.size.x > 20.0: draw_rect(Rect2(pt(Vector3(b.rect.position.x, 0, b.rect.position.y)), b.rect.size * k), Color("1c2550"))
	for b in tw.buildings:
		var o: Vector3 = b.out; var p: Vector3 = b.pos - o * (float(b.d) * .5); var ex := Vector2(b.d if absf(o.x) > .5 else b.w, b.w if absf(o.x) > .5 else b.d) * k; draw_rect(Rect2(pt(p) - ex * .5, ex), UI.TEAL if G.s.props.has(str(b.id)) else Color("34407c"))
	for i in tw.nodes.size(): for j in tw.adj[i]: if j > i: draw_line(pt(tw.nodes[i]), pt(tw.nodes[j]), Color("5d6ab0"), 7 * k)
	var last := []
	for id in tw.places:
		var pl: Dictionary = tw.places[id]
		if pl.kind in ["storage", "haulage", "station"]: continue
		var p := pt(pl.pos); var col := Color(COL[CAT.get(id, "h")]); UI.star(self, p, 13 if id != sel else 20, UI.INK, .2); UI.star(self, p, 10 if id != sel else 16, col, .2)
		if k > 1.0:
			var lw := UI.F_BOLD.get_string_size(pl.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x; var lf: bool = pl.out.x > .5; var x := p.x - lw - 15 if lf else p.x + 15; var y := p.y + 6
			for q in last: if q.x < x + lw and q.x + q.y > x and absf(q.z - y) < 17: y = q.z + 17
			last.append(Vector3(x, lw, y)); draw_string_outline(UI.F_BOLD, Vector2(x, y), pl.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 6, UI.INK); draw_string(UI.F_BOLD, Vector2(x, y), pl.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, col)
	var wp := w.waypoint()
	if wp != Vector3.INF: draw_arc(pt(wp), 20 + sin(t * 5) * 4, 0, TAU, 28, UI.ACID, 4)
	var me := pt(w.outside_pos()); var y := w.player_yaw() if not w.inside else 0.0; var ar := PackedVector2Array()
	for v in [Vector2(0, -18), Vector2(12, 13), Vector2(0, 6), Vector2(-12, 13)]: ar.append(me + v.rotated(-y))
	draw_colored_polygon(ar, UI.CORAL); ar.append(ar[0]); draw_polyline(ar, UI.PAPER, 2.5); UI.ransom(self, "WEYMOUTH", Vector2(UI.margin(), 76), 52, 4)
	var tx: String = "Tap anywhere to set a marker" if sel == "" else w.town.places[sel].name
	if sel != "" and World.HOURS.has(sel): var h: Array = World.HOURS[sel]; tx += "   %02d:00 to %02d:00" % [h[0], h[1] % 24]
	UI.slab(self, Rect2(UI.margin(), size.y - 62, UI.F_TITLE.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x + 56, 44), UI.ACID, 10, UI.INK); draw_string(UI.F_TITLE, Vector2(UI.margin() + 26, size.y - 31), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, UI.INK)
