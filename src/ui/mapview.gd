class_name MapView
extends Control
## Full-screen map, inked out wherever you have not been. Two sheets: the town you are in, and the whole country.
## Drag to pan, pinch to zoom, tap a place for its card. Pinch out past the edge of town and the country opens up.
signal done
enum {TOWN, UK}
var w: World; var lv := TOWN; var t := 0.0; var open_t := 0.0
var c := [Vector2.ZERO, Vector2(500, 900)]; var k := [2.1, 1.2]; var cw := [Vector2.ZERO, Vector2.ZERO]; var kw := [2.1, 1.2] # where it is, and where it is gliding to
var vel := Vector2.ZERO; var moved := 0.0; var pinch := {}; var pd := 0.0; var fade := 0.0; var over := 0.0
var sel := ""; var card := 0.0; var fog: ColorRect; var over_ui: Control; var tabs := []; var go: UI.Btn; var stat := ""
const KIND_UK := {seaside = "SEASIDE TOWN", harbour = "HARBOUR TOWN", market = "MARKET TOWN", city = "CITY", industrial = "INDUSTRIAL CITY", neo = "NEO CITY"}

static func open(ww: World) -> void:
	if not UI.auto.is_empty(): return
	var m := MapView.new(); m.w = ww; m.set_meta("covers", true); UI._open(m); Au.play("open"); await m.done; UI._close(m)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP; TownMap.make(w.town); Nation.make(); if not TownMap.seen_tx: TownMap.load_seen()
	var p := w.outside_pos(); c[TOWN] = Vector2(p.x, p.z); c[UK] = Nation.at("weymouth") + Vector2(20, -30); cw = c.duplicate(); k[UK] = 2.6; kw = k.duplicate()
	fog = ColorRect.new(); fog.set_anchors_preset(Control.PRESET_FULL_RECT); fog.mouse_filter = Control.MOUSE_FILTER_IGNORE; var sm := ShaderMaterial.new(); sm.shader = Mats.shader("fogmap"); fog.material = sm; add_child(fog)
	over_ui = Control.new(); over_ui.set_anchors_preset(Control.PRESET_FULL_RECT); over_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE; over_ui.draw.connect(_paint); add_child(over_ui)
	for i in 2:
		var b := UI.Btn.new(["WEYMOUTH", "UNITED KINGDOM"][i]); b.big = 23; b.pressed.connect(func(): Au.play("tick"); _level(i)); add_child(b); tabs.append(b)
	go = UI.Btn.new("SET MARKER"); go.big = 22; go.col = UI.ACID; go.visible = false; go.pressed.connect(_mark); add_child(go)
	UI._back(self, func(): done.emit()); _sheet(); _count()

func _level(i: int) -> void:
	if lv == i: return
	lv = i; fade = 1.0; sel = ""; vel = Vector2.ZERO
	if i == UK: k[UK] = 7.0; kw[UK] = 2.4; c[UK] = Nation.at("weymouth"); cw[UK] = c[UK] + Vector2(18, -26)
	else: k[TOWN] = .45; kw[TOWN] = 1.7; var p := w.outside_pos(); c[TOWN] = Vector2(p.x, p.z); cw[TOWN] = c[TOWN]
	_sheet(); _count()
func _sheet() -> void:
	var m: ShaderMaterial = fog.material; m.set_shader_parameter("sheet", TownMap.tex if lv == TOWN else Nation.tex); m.set_shader_parameter("seen", TownMap.seen_tx if lv == TOWN else Nation.seen())
func _count() -> void:
	if lv == TOWN:
		var n := 0; var all := 0
		for id in w.town.places: if TownMap.KIND.has(id): all += 1; if TownMap.known(w.town.places[id].pos): n += 1
		stat = "%d OF %d PLACES FOUND" % [n, all]
	else:
		var n := 0; for id in Nation.TOWNS: if Nation.been(id): n += 1
		stat = "%d OF %d TOWNS AND CITIES FOUND" % [n, Nation.TOWNS.size()]

func area() -> Rect2: return TownMap.R if lv == TOWN else Nation.KM
func pt(v: Vector2) -> Vector2: return size * .5 + (v - c[lv]) * k[lv]
func un(p: Vector2) -> Vector2: return c[lv] + (p - size * .5) / k[lv]
func town_pt(p: Vector3) -> Vector2: return pt(Vector2(p.x, p.z))
func _lim() -> Vector2: return Vector2(.62, 4.2) if lv == TOWN else Vector2(maxf(.5, size.y / Nation.KM.size.y * .92), 7.0)
func _zoom(f: float, at: Vector2) -> void:
	var l := _lim(); var o: float = kw[lv]; var n := clampf(o * f, l.x, l.y)
	if lv == TOWN and o * f < l.x: over += 1.0 - f
	elif lv == UK and o * f > l.y and Nation.at("weymouth").distance_to(cw[UK]) < 60.0: over += f - 1.0
	else: over = 0.0
	if over > .34: over = 0.0; Au.play("open"); _level(1 - lv); return
	var p: Vector2 = cw[lv] + (at - size * .5) / o; kw[lv] = n; cw[lv] = p - (at - size * .5) / n

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: _zoom(1.12, e.position)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: _zoom(1.0 / 1.12, e.position)
		elif e.pressed: moved = 0; vel = Vector2.ZERO
		elif moved < 14 and pinch.size() < 2: _tap(e.position)
	elif e is InputEventMouseMotion and e.button_mask and pinch.size() < 2: cw[lv] -= e.relative / k[lv]; c[lv] = cw[lv]; vel = vel.lerp(e.velocity, .4); moved += e.relative.length()
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed: pinch[e.index] = e.position
		else: pinch.erase(e.index)
		pd = 0
	elif e is InputEventScreenDrag and pinch.has(e.index):
		pinch[e.index] = e.position
		if pinch.size() == 2:
			var v := pinch.values(); var d: float = v[0].distance_to(v[1])
			if pd > 0: _zoom(d / pd, (v[0] + v[1]) * .5); k[lv] = kw[lv]; c[lv] = cw[lv]
			pd = d; moved = 99

func _tap(p: Vector2) -> void:
	var b := ""; var bd := 38.0
	if lv == TOWN:
		for id in w.town.places:
			if not TownMap.KIND.has(id) or not TownMap.known(w.town.places[id].pos): continue
			var d := town_pt(w.town.places[id].pos).distance_to(p); if d < bd: bd = d; b = id
		var g := w.goal_mark(); var o := w.own_mark()
		if o != Vector3.INF and (town_pt(o) + Vector2(0, -10)).distance_to(p) < 30.0: G.s.flags.erase("wp"); G.s.flags.erase("gps"); sel = ""; Au.play("back"); UI.toast("Your marker is off the map"); return
		if g != Vector3.INF and town_pt(g).distance_to(p) <= minf(26.0, bd + 1.0): b = "#goal"
		elif b == "": var q := un(p); G.s.flags.wp = [q.x, q.y]; G.s.flags.gps = "own"
	else:
		for id in Nation.TOWNS: if Nation.been(id): var d := pt(Nation.at(id)).distance_to(p); if d < bd: bd = d; b = id
	if b != sel: card = 0.0
	sel = b; Au.play("ok")
func _mark() -> void:
	if sel == "#goal": G.s.flags.gps = "goal"; UI.toast("Route set to your goal", Gps.GOAL); return
	if lv == TOWN and sel != "": var q: Vector3 = w.town.places[sel].pos; G.s.flags.wp = [q.x, q.z]; G.s.flags.gps = "own"; UI.toast("Marked: " + str(w.town.places[sel].name))

func _process(d: float) -> void:
	t += d; open_t = minf(1.0, open_t + d * 1.9); fade = maxf(0.0, fade - d * 3.0); card = minf(1.0, card + d * 5.0); over = maxf(0.0, over - d * .4)
	if pinch.is_empty() and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): cw[lv] -= vel * d / k[lv]; vel *= exp(-d * 5.0)
	var a := area(); cw[lv] = cw[lv].clamp(a.position, a.end); var e := 1.0 - exp(-d * 11.0); k[lv] = lerpf(k[lv], kw[lv], e); c[lv] = c[lv].lerp(cw[lv], e)
	var m: ShaderMaterial = fog.material; m.set_shader_parameter("c", (c[lv] - a.position) / a.size); m.set_shader_parameter("span", size / k[lv] / a.size); m.set_shader_parameter("px", size); m.set_shader_parameter("t", t); m.set_shader_parameter("open", 1.0 - pow(1.0 - open_t, 3) if fade <= 0 else 1.0 - fade * .55)
	var mg := UI.margin(); var x := mg
	for i in 2: var b: UI.Btn = tabs[i]; b.size = Vector2(UI.F_TITLE.get_string_size(b.t, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x + 74, 50); b.position = Vector2(x, 92); b.col = UI.ACID if i == lv else UI.PAPER; x += b.size.x - 6; b.queue_redraw()
	go.visible = lv == TOWN and sel != ""; go.t = "GUIDE ME" if sel == "#goal" else "SET MARKER"; go.col = Gps.GOAL if sel == "#goal" else UI.ACID; go.size = Vector2(196, 50); go.position = Vector2(mg + 18, size.y - 74); over_ui.queue_redraw()

func _tx(f: Font, p: Vector2, s: String, z: int, col := UI.PAPER, o := 0) -> void:
	if o: over_ui.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, o, Color(0, 0, 0, .92 * col.a))
	over_ui.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, col)
func _w(f: Font, s: String, z: int) -> float: return f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
func _name(p: Vector2, s: String, z: int, r: float, used: Array, hot: bool, left := false, hc := UI.ACID) -> void: # label that never sits on another one
	var tw := _w(UI.F_BOLD, s, z); var q := Rect2(p.x + r + 5, p.y - z * .55, tw + 8, z * 1.15)
	var tries := [q, Rect2(p.x - r - tw - 13, q.position.y, q.size.x, q.size.y), Rect2(p.x - tw * .5 - 4, p.y + r + 3, q.size.x, q.size.y), Rect2(p.x - tw * .5 - 4, p.y - r - z * 1.25, q.size.x, q.size.y)]
	if left: tries = [tries[1], tries[0], tries[2], tries[3]]
	for b in tries:
		if used.any(func(u): return u.intersects(b)) and not hot: continue
		used.append(b); var sb := StyleBoxFlat.new(); sb.bg_color = Color(0, 0, 0, .86) if not hot else hc; sb.set_corner_radius_all(3); over_ui.draw_style_box(sb, b); _tx(UI.F_BOLD, b.position + Vector2(4, z * .90), s, z, UI.PAPER if not hot else UI.INK); return

func _paint() -> void:
	var o := over_ui; var s := size; var mg := UI.margin(); var ez := 1.0 - pow(1.0 - open_t, 3)
	if lv == TOWN: _paint_town()
	else: _paint_uk()
	# heading, in the same black slabs as the street view
	var ti := "TOWN MAP" if lv == TOWN else "THE COUNTRY"; UI.bar(o, Rect2(0, 24, (mg + _w(UI.F_TITLE, ti, 38) + 40) * ez, 56), Color(0, 0, 0, .97), 1, UI.ACID); UI.ransom(o, ti, Vector2(mg, 66), 38, 5, [UI.PAPER], clampf(t * 3.0, 0, 1))
	var sw := _w(UI.F_BOLD, stat, 18); UI.bar(o, Rect2(0, 148, (mg + sw + 26) * ez, 28), Color(0, 0, 0, .90), 1); _tx(UI.F_BOLD, Vector2(mg, 168), stat, 18, Color(UI.ACID, ez))
	if sel != "": _card()
	else:
		var tip := "TAP ANYWHERE TO DROP YOUR PIN, TAP THE PIN TO REMOVE IT" if lv == TOWN else "ROADS AND TOWNS APPEAR AS YOU REACH THEM"; UI.bar(o, Rect2(0, s.y - 56, mg + _w(UI.F_BOLD, tip, 18) + 30, 32), Color(0, 0, 0, .92), 1, UI.ACID); _tx(UI.F_BOLD, Vector2(mg, s.y - 34), tip, 18)

func _paint_town() -> void:
	var o := over_ui; var tw := w.town; var used := []; var me := town_pt(w.outside_pos()); used.append(Rect2(me - Vector2(18, 18), Vector2(36, 36))); var zoom := smoothstep(.8, 2.6, k[TOWN]); var r := lerpf(9.0, 13.0, zoom); var ids := []
	for id in tw.places: if TownMap.KIND.has(id) and TownMap.known(tw.places[id].pos): ids.append(id)
	ids.sort_custom(func(a, b): return a == sel if (a == sel or b == sel) else tw.places[a].pos.z < tw.places[b].pos.z)
	var way := Gps.now(w)
	if way.size() > 1:
		var wl := PackedVector2Array(); for q in way: wl.append(town_pt(q))
		Gps.draw(o, wl, PackedVector2Array(), Gps.GOAL if w.to_goal() else UI.ACID, 6.0)
	for id in ids: var p := town_pt(tw.places[id].pos); used.append(Rect2(p - Vector2(r, r), Vector2(r, r) * 2))
	for id in ids: var p := town_pt(tw.places[id].pos); if k[TOWN] > 1.05 or id == sel: _name(p, str(tw.places[id].name).to_upper(), 15, r, used, id == sel, tw.places[id].out.x > .5)
	for id in G.s.props: var b: Dictionary = tw.buildings[int(id)]; TownMap.icon(o, "home", town_pt(b.door), r * .85, Color.WHITE, UI.BLUE)
	for id in ids: var p := town_pt(tw.places[id].pos); var q := r * (1.25 + .06 * sin(t * 5.0)) if id == sel else r; TownMap.icon(o, TownMap.KIND[id], p, q, Color.WHITE if id != sel else UI.INK, Color.BLACK if id != sel else UI.ACID)
	for e in Motors.keys(): var p := town_pt(Vector3(e.x, 0, e.z)); o.draw_circle(p, r + 2.0, Color.WHITE, true, -1, true); o.draw_circle(p, r, Color("20507a"), true, -1, true); Icons.put(o, "key", p, r * .68); if k[TOWN] > 1.3: _name(p, str(e.nm).to_upper(), 14, r, used, false)
	var pu := fmod(t * .8, 1.0); var gm := w.goal_mark(); var om := w.own_mark()
	if gm != Vector3.INF: var p := town_pt(gm); o.draw_arc(p, 12 + pu * 22, 0, TAU, 36, Color(Gps.GOAL, 1.0 - pu), 3, true); Gps.diamond(o, p, 11.0 if sel != "#goal" else 13.5); _name(p, str(G.goal(G.s.track)[2]).to_upper(), 16, 14, used, true, false, Gps.GOAL)
	if om != Vector3.INF: var p := town_pt(om); o.draw_arc(p, 10 + pu * 22, 0, TAU, 36, Color(UI.ACID, 1.0 - pu), 3, true); TownMap.pin(o, p, 12.0, UI.INK, UI.ACID)
	var y := w.player_yaw() if not w.inside else 0.0; var ar := PackedVector2Array(); for v in [Vector2(0, -20), Vector2(14, 15), Vector2(0, 7), Vector2(-14, 15)]: ar.append(me + v.rotated(-y))
	pu = fmod(t * .6, 1.0); o.draw_circle(me, 14 + pu * 30, Color(UI.ACID, .28 * (1.0 - pu)), true, -1, true); o.draw_colored_polygon(ar, Color.WHITE); ar.append(ar[0]); o.draw_polyline(ar, Color.BLACK, 3.0, true)

func _paint_uk() -> void:
	var o := over_ui; var used := []; var ids := Nation.TOWNS.keys().filter(func(i): return Nation.been(i)); ids.sort_custom(func(a, b): return a == sel if (a == sel or b == sel) else Nation.TOWNS[a][4] > Nation.TOWNS[b][4])
	for r in G.s.get("trips", {}): o.draw_polyline(PackedVector2Array(Array(Nation.road(r)).map(func(v): return pt(v))), UI.ACID, 3.5, true)
	for id in ids: var p := pt(Nation.at(id)); used.append(Rect2(p - Vector2(9, 9), Vector2(18, 18)))
	for id in ids:
		var T: Array = Nation.TOWNS[id]; var p := pt(Nation.at(id)); var r: float = 5.0 + T[4] * 1.3; var here: bool = id == "weymouth"
		if T[3] == "neo": for i in 3: o.draw_arc(p, r + 5 + i * 5, 0, TAU, 40, Color(UI.ACID, .8 - i * .22), 2.0, true) # stacked plates
		o.draw_circle(p, r + 3, Color.BLACK, true, -1, true); o.draw_circle(p, r, UI.ACID if id == sel or here else Color.WHITE, true, -1, true); o.draw_circle(p, r * .42, Color.BLACK, true, -1, true)
		if here: var pu := fmod(t * .6, 1.0); o.draw_arc(p, r + pu * 30, 0, TAU, 40, Color(UI.ACID, 1.0 - pu), 3, true)
		_name(p, T[0].to_upper(), 17 if T[4] > 1 else 15, r + 3, used, id == sel)

func _card() -> void: # what you know about the place you tapped
	var o := over_ui; var mg := UI.margin(); var e := 1.0 - pow(1.0 - card, 3); var ti := ""; var l1 := ""; var l2 := ""
	if sel == "#goal": var g: Array = G.goal(G.s.track); ti = str(g[2]).to_upper(); l1 = "YOUR GOAL"; l2 = str(g[3])
	elif lv == TOWN:
		var pl: Dictionary = w.town.places[sel]; ti = str(pl.name).to_upper(); l2 = "%d m from you, %s" % [int(pl.pos.distance_to(w.outside_pos())), w.town.street_at(pl.pos)]
		if not World.hrs(sel).is_empty(): var h: Array = World.hrs(sel); l1 = "%s   %02d:00 TO %02d:00" % ["OPEN" if w.open_now(sel) else "SHUT", h[0], int(h[1]) % 24]
		else: l1 = "ALWAYS OPEN"
	else: var T: Array = Nation.TOWNS[sel]; ti = T[0].to_upper(); l1 = KIND_UK[T[3]] + ("   YOU ARE HERE" if sel == "weymouth" else "   %d MILES" % Nation.miles("weymouth", sel)); l2 = T[5]
	var ww := maxf(maxf(_w(UI.F_TITLE, ti, 30), _w(UI.F_BODY, l2, 19)), 210.0) + 76; var h := 116.0 + (56.0 if lv == TOWN else 0.0); var x := (mg + ww) * (e - 1.0); var y := size.y - h - 14
	UI.bar(o, Rect2(x, y, mg + ww, h), Color(0, 0, 0, .95), 1, UI.ACID, .16); o.draw_rect(Rect2(x + mg - 2, y + 18, 5, 78), UI.ACID); _tx(UI.F_TITLE, Vector2(x + mg + 18, y + 42), ti, 30); _tx(UI.F_BOLD, Vector2(x + mg + 18, y + 68), l1, 18, UI.ACID if not l1.begins_with("SHUT") else UI.CORAL); _tx(UI.F_BODY, Vector2(x + mg + 18, y + 94), l2, 19, Color("c9d6de"))
