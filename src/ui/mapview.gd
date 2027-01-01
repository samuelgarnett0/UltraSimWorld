class_name MapView
extends Control
## Full-screen map, inked out wherever you have not been. Two sheets: the town you are in, and the whole country.
## Drag to pan, pinch to zoom, tap a place for its card. Pinch out past the edge of town and the country opens up.
signal done
enum {TOWN, UK}
var w: World; var lv := TOWN; var t := 0.0; var open_t := 0.0
var c := [Vector2.ZERO, Vector2(500, 900)]; var k := [2.1, 1.2]; var cw := [Vector2.ZERO, Vector2.ZERO]; var kw := [2.1, 1.2] # where it is, and where it is gliding to
var vel := Vector2.ZERO; var moved := 0.0; var pinch := {}; var pd := 0.0; var fade := 0.0; var over := 0.0
var sel := ""; var card := 0.0; var fog: ColorRect; var over_ui: Control; var tabs := []; var go: UI.Btn; var find: UI.Btn; var stat := ""
const KIND_UK := {seaside = "SEASIDE TOWN", harbour = "HARBOUR TOWN", market = "MARKET TOWN", city = "CITY", industrial = "INDUSTRIAL CITY", neo = "NEO CITY"}

static func open(ww: World) -> void:
	if not UI.auto.is_empty(): return
	var m := MapView.new(); m.w = ww; m.set_meta("covers", true); UI._open(m); Au.play("paper"); await m.done; UI._close(m)

## Choosing a stop: every stop is on it, tap one to see the way there, and GET OFF HERE. Gives back which, or -1. look = only looking
var picks := []; var here := -1; var pi := -1; var line := PackedVector3Array(); var only := false; var info := []
static func pick(ww: World, l: Array, at: int, look := false) -> int:
	if not UI.auto.is_empty(): var a = UI.auto.pop_front(); return a if a is int else -1
	var m := MapView.new(); m.w = ww; m.picks = l; m.here = at; m.only = look; m.set_meta("covers", true); UI._open(m); Au.play("paper"); await m.done; UI._close(m); return m.pi if not look and m.info.has("go") else -1
## Where should the car go? Any place, or anywhere you tap. Gives back [where, name], or nothing
var cab: Cabs; var free_ := false; var got := []; var trip := {}
static func whither(ww: World, cb: Cabs, lift: bool) -> Array:
	if not UI.auto.is_empty(): var a = UI.auto.pop_front(); return a if a is Array else []
	var m := MapView.new(); m.w = ww; m.cab = cb; m.free_ = lift; m.set_meta("covers", true); UI._open(m); Au.play("paper"); await m.done; UI._close(m); return m.got
func _trip(p: Vector3) -> void: trip = cab.plan(w.outside_pos(), p); line = trip.get("line", PackedVector3Array())
var pin := Vector3.INF
func _paint_picks(used: Array) -> void:
	var o := over_ui; if line.size() > 1:
		var wl := PackedVector2Array(); for q in line: wl.append(town_pt(q))
		Gps.draw(o, wl, PackedVector2Array(), UI.ACID, 6.0)
	for i in picks.size(): used.append(Rect2(town_pt(picks[i].p) - Vector2(13, 13), Vector2(26, 26)))
	for i in picks.size():
		var p := town_pt(picks[i].p); var hot := i == pi; if i == here: o.draw_arc(p, 17 + sin(t * 4.0) * 1.5, 0, TAU, 32, Gps.GOAL, 3.0, true)
		TownMap.icon(o, "bus", p, 12.0 if not hot else 15.0, Color.WHITE if not hot else UI.INK, Color("1f5f96") if not hot else UI.ACID); _name(p, str(picks[i].nm).to_upper() if i != here else "YOU ARE HERE", 15, 14, used, hot, picks[i].out.x > .5)
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP; TownMap.make(w.town); Nation.make(); if not TownMap.seen_tx: TownMap.load_seen()
	var p := w.outside_pos(); c[TOWN] = Vector2(p.x, p.z); c[UK] = Nation.at("weymouth") + Vector2(20, -30); cw = c.duplicate(); k[UK] = 2.6; kw = k.duplicate()
	fog = ColorRect.new(); fog.set_anchors_preset(Control.PRESET_FULL_RECT); fog.mouse_filter = Control.MOUSE_FILTER_IGNORE; var sm := ShaderMaterial.new(); sm.shader = Mats.shader("fogmap"); fog.material = sm; add_child(fog)
	over_ui = Control.new(); over_ui.set_anchors_preset(Control.PRESET_FULL_RECT); over_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE; over_ui.draw.connect(_paint); add_child(over_ui)
	for i in 2:
		var b := UI.Btn.new(["AROUND HERE", "UNITED KINGDOM"][i]); b.big = 23; b.pressed.connect(func(): Au.play("tick"); _level(i)); add_child(b); tabs.append(b)
	find = UI.Btn.new("FIND A PLACE"); find.big = 22; find.pressed.connect(_find); add_child(find)
	go = UI.Btn.new("SET MARKER"); go.big = 22; go.col = UI.ACID; go.visible = false; go.pressed.connect(_mark); add_child(go)
	UI._back(self, func(): done.emit()); _sheet(); _count()

func _level(i: int) -> void:
	if lv == i: return
	lv = i; fade = 1.0; sel = ""; vel = Vector2.ZERO
	if i == UK: k[UK] = 9.0; kw[UK] = 4.6; var hp := Nation.on(Vector3(c[TOWN].x, 0, c[TOWN].y)); c[UK] = hp; cw[UK] = hp.lerp(Nation.at("weymouth"), .5) + Vector2(4, -14)
	else: k[TOWN] = .45; kw[TOWN] = 1.7; var p := w.outside_pos(); c[TOWN] = Vector2(p.x, p.z); cw[TOWN] = c[TOWN]
	_sheet(); _count()
func _sheet() -> void:
	var m: ShaderMaterial = fog.material; m.set_shader_parameter("sheet", TownMap.tex if lv == TOWN else Nation.tex); m.set_shader_parameter("seen", TownMap.seen_tx if lv == TOWN else Nation.seen()); var a := TownMap.R; var b := TownMap.R2
	m.set_shader_parameter("sheet2", TownMap.county()); m.set_shader_parameter("seen2", TownMap.seen2_tx); m.set_shader_parameter("two", Vector4(a.size.x / b.size.x, a.size.y / b.size.y, (a.position.x - b.position.x) / b.size.x, (a.position.y - b.position.y) / b.size.y) if lv == TOWN else Vector4.ZERO); m.set_shader_parameter("seam", (TownMap.SEAM - a.position.y) / a.size.y)
func _count() -> void:
	if lv == TOWN:
		var n := 0; var all := 0
		for id in w.town.places: if TownMap.KIND.has(id): all += 1; if TownMap.known(w.town.places[id].pos): n += 1
		stat = "%d OF %d PLACES FOUND" % [n, all]
	else:
		var n := 0; for id in Nation.TOWNS: if Nation.been(id): n += 1
		stat = "%d OF %d TOWNS AND CITIES FOUND" % [n + Nation.found().size(), Nation.TOWNS.size() + Land.places.size()]

func area() -> Rect2: var g: float = 120.0 / float(k[lv]); return (TownMap.ALL if lv == TOWN else Nation.KM).grow_individual(0, g, 0, g) # room to pull the top of it clear of the buttons
func pt(v: Vector2) -> Vector2: return size * .5 + (v - c[lv]) * k[lv]
func un(p: Vector2) -> Vector2: return c[lv] + (p - size * .5) / k[lv]
func town_pt(p: Vector3) -> Vector2: return pt(Vector2(p.x, p.z))
func _lim() -> Vector2: return Vector2(.24, 6.0) if lv == TOWN else Vector2(maxf(.5, size.y / Nation.KM.size.y * .92), 7.0)
func _zoom(f: float, at: Vector2) -> void:
	var l := _lim(); var o: float = kw[lv]; var n := clampf(o * f, l.x, l.y)
	if lv == TOWN and o * f < l.x: over += 1.0 - f
	elif lv == UK and o * f > l.y and Nation.at("weymouth").distance_to(cw[UK]) < 90.0: over += f - 1.0
	else: over = 0.0
	if over > .13: over = 0.0; Au.play("open"); _level(1 - lv); return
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
	if not picks.is_empty():
		var n := -1; var nd := 46.0; for i in picks.size(): var d := town_pt(picks[i].p).distance_to(p); if d < nd and i != here: nd = d; n = i
		if n < 0 or n == pi: return
		pi = n; card = 0.0; sel = "#stop"; Au.play("ok"); w.buses.ride_way(here, pi); line = w.buses.way.duplicate(); info = [ceilf(3.0 + w.buses.cum[-1] / 26.0)]; return
	var b := ""; var bd := 38.0
	if lv == TOWN:
		for id in w.town.places:
			if not TownMap.KIND.has(id) or not TownMap.known(w.town.places[id].pos): continue
			var d := town_pt(w.town.places[id].pos).distance_to(p); if d < bd: bd = d; b = id
		if k[TOWN] >= 2.4: for q in w.town.shops: if q.k != "empty" and TownMap.known(q.pos): var d := town_pt(q.pos).distance_to(p) + 2.0; if d < minf(bd, 26.0): bd = d; b = "@" + q.uid
		var g := w.goal_mark(); var o := w.own_mark()
		if cab and b == "" and not (g != Vector3.INF and town_pt(g).distance_to(p) <= 26.0): var q := un(p); pin = Vector3(q.x, 0, q.y); sel = "#pin"; card = 0.0; Au.play("ok"); _trip(pin); return
		if cab == null and o != Vector3.INF and (town_pt(o) + Vector2(0, -10)).distance_to(p) < 30.0: G.s.flags.erase("wp"); G.s.flags.erase("gps"); sel = ""; Au.play("back"); UI.toast("Your marker is off the map"); return
		if g != Vector3.INF and town_pt(g).distance_to(p) <= minf(26.0, bd + 1.0): b = "#goal"
		elif b == "": var q := un(p); G.s.flags.wp = [q.x, q.y]; G.s.flags.gps = "own"
	else:
		for id in Nation.TOWNS: if Nation.been(id): var d := pt(Nation.at(id)).distance_to(p); if d < bd: bd = d; b = id
	if b != sel: card = 0.0
	sel = b; Au.play("ok")
	if cab and sel != "": _trip(_where()[0])
func _at(id: String) -> Dictionary: ## a place, or one of the small shops
	if not id.begins_with("@"): return w.town.places[id]
	for q in w.town.shops: if q.uid == id.substr(1): return q
	return w.town.shops[0]
## Everything you know of, nearest first, sorted by what you are after
func _find() -> void:
	const SORT := [["FOOD AND DRINK", ["bakery", "pizza", "curry", "icecream", "sweets", "butcher", "grocer", "kipper", "clubhouse", "kiosk", "costless", "chippy", "cafe", "kebab", "pub", "offie", "club", "bar"]], ["CLOTHES AND LOOKS", ["shoes", "hair", "nails", "tattoo", "clothes", "barber", "optician"]], ["FOR THE FLAT", ["white", "brown", "secondhand", "charity", "furniture", "diy", "hardware", "antiques", "gallery", "flowers", "storage"]], ["GETTING ABOUT", ["forecourt", "cycles", "station", "travel", "dealer", "haulage"]], ["GOOD FOR YOU", ["college", "library", "gym", "hospital", "chemist", "books", "park"]], ["MONEY AND WORK", ["bank", "jobs", "law", "estate", "tech", "pawn", "bookies", "casino"]], ["THE REST", ["arcade", ]]]
	while true:
		var i := await UI.menu("Find a place", SORT.map(func(q): return {t = q[0]}), {w = .5, sub = "Drops your pin and draws the way there"}); if i < 0: return
		var l := []; var me := w.outside_pos(); var all := []; for q in SORT: all.append_array(q[1])
		for id in w.town.places: if TownMap.KIND.has(id) and TownMap.known(w.town.places[id].pos) and (id in SORT[i][1] or (SORT[i][1].is_empty() and not id in all)): l.append([id, w.town.places[id]])
		for q in w.town.shops: if q.k != "empty" and TownMap.known(q.pos) and (q.k in SORT[i][1] or (SORT[i][1].is_empty() and not q.k in all)): l.append(["@" + str(q.uid), q])
		l.sort_custom(func(a, b): return a[1].pos.distance_squared_to(me) < b[1].pos.distance_squared_to(me)); l = l.slice(0, 24)
		var j := await UI.menu((SORT[i][0] as String).capitalize(), l.map(func(q): var kk: String = str(q[1].k) if q[1].has("k") else str(q[0]); return {t = q[1].name, sub = ("Open now" if w.open_now(kk, q[1]) else "Shut just now") if Hours.keeps(kk) else "", right = "%d m" % int(q[1].pos.distance_to(me))}), {w = .5}); if j < 0: continue
		sel = l[j][0]; var p: Vector3 = l[j][1].pos; cw[TOWN] = Vector2(p.x, p.z); kw[TOWN] = maxf(kw[TOWN], 1.8); card = 0.0; _mark(); return
func _where() -> Array: return [pin, w.town.street_at(pin)] if sel == "#pin" else ([w.goal_mark(), "your goal"] if sel == "#goal" else [_at(sel).pos, str(_at(sel).name)])
func _mark() -> void:
	if cab:
		if sel == "": return
		_trip(_where()[0]); if trip.is_empty(): UI.toast("That's just round the corner.", UI.MUTE); return
		got = _where(); Au.play("good"); done.emit(); return
	if sel == "#stop":
		if only: return
		info.append("go"); Au.play("good"); done.emit(); return
	if sel == "#goal": G.s.flags.gps = "goal"; UI.toast("Route set to your goal", Gps.GOAL); return
	if lv == TOWN and sel != "": var q: Vector3 = _at(sel).pos; G.s.flags.wp = [q.x, q.z]; G.s.flags.gps = "own"; UI.toast("Marked: " + str(_at(sel).name))

func _process(d: float) -> void:
	t += d; open_t = minf(1.0, open_t + d * 1.9); fade = maxf(0.0, fade - d * 3.0); card = minf(1.0, card + d * 5.0); over = maxf(0.0, over - d * .4)
	if pinch.is_empty() and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): cw[lv] -= vel * d / k[lv]; vel *= exp(-d * 5.0)
	var a := area(); cw[lv] = cw[lv].clamp(a.position, a.end); var e := 1.0 - exp(-d * 11.0); k[lv] = lerpf(k[lv], kw[lv], e); c[lv] = c[lv].lerp(cw[lv], e)
	if lv == TOWN: a = TownMap.R # the first sheet is what everything is measured from; the county's hangs off the top of it
	var m: ShaderMaterial = fog.material; m.set_shader_parameter("c", (c[lv] - a.position) / a.size); m.set_shader_parameter("span", size / k[lv] / a.size); m.set_shader_parameter("px", size); m.set_shader_parameter("t", t); m.set_shader_parameter("open", 1.0 - pow(1.0 - open_t, 3) if fade <= 0 else 1.0 - fade * .55)
	var mg := UI.margin(); var x := mg
	for i in 2: var b: UI.Btn = tabs[i]; b.visible = picks.is_empty() and cab == null; b.size = Vector2(UI.F_TITLE.get_string_size(b.t, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x + 74, 50); b.position = Vector2(x, 92); b.col = UI.ACID if i == lv else UI.PAPER; x += b.size.x - 6; b.queue_redraw()
	find.visible = lv == TOWN and picks.is_empty(); find.size = Vector2(212, 50); find.position = Vector2(size.x - 212 - mg * .7, size.y - 74)
	go.visible = lv == TOWN and sel != ""; go.visible = go.visible and not only
	if cab: go.t = "GO HERE"; go.col = UI.ACID
	elif sel == "#stop": go.t = "GET OFF HERE"; go.col = UI.ACID
	else: go.t = "GUIDE ME" if sel == "#goal" else "SET MARKER"; go.col = Gps.GOAL if sel == "#goal" else UI.ACID
	go.size = Vector2(196, 50); go.position = Vector2(mg + 18, size.y - 74); over_ui.queue_redraw()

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
	var ti := "WHERE TO?" if cab else ("WHERE TO?" if not only else "TOWN LOOP") if not picks.is_empty() else "THE MAP" if lv == TOWN else "THE COUNTRY"; UI.bar(o, Rect2(0, 24, (mg + _w(UI.F_TITLE, ti, 38) + 40) * ez, 56), Color(0, 0, 0, .97), 1, UI.ACID); UI.ransom(o, ti, Vector2(mg, 66), 38, 5, [UI.PAPER], clampf(t * 3.0, 0, 1))
	var sw := _w(UI.F_BOLD, stat, 18); UI.bar(o, Rect2(0, 148, (mg + sw + 26) * ez, 28), Color(0, 0, 0, .90), 1); _tx(UI.F_BOLD, Vector2(mg, 168), stat, 18, Color(UI.ACID, ez))
	if sel != "": _card()
	else:
		var tip := "TAP ANYWHERE YOU WANT TO GO" if cab else "TAP THE STOP YOU WANT" if not picks.is_empty() else "TAP ANYWHERE TO DROP YOUR PIN, TAP THE PIN TO REMOVE IT" if lv == TOWN else "ROADS AND TOWNS APPEAR AS YOU REACH THEM"; UI.bar(o, Rect2(0, s.y - 56, mg + _w(UI.F_BOLD, tip, 18) + 30, 32), Color(0, 0, 0, .92), 1, UI.ACID); _tx(UI.F_BOLD, Vector2(mg, s.y - 34), tip, 18)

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
	if not picks.is_empty(): _paint_picks(used)
	elif cab and line.size() > 1:
		var wl := PackedVector2Array(); for q in line: wl.append(town_pt(q))
		Gps.draw(o, wl, PackedVector2Array(), UI.ACID, 6.0); if sel == "#pin": o.draw_circle(town_pt(pin), 9, UI.ACID); o.draw_circle(town_pt(pin), 4, UI.INK)
	for q in tw.shops if picks.is_empty() else []: # the little ones, once you are close enough to read them
		var p := town_pt(q.pos); var hot: bool = sel == "@" + q.uid; if q.k == "empty" or not TownMap.known(q.pos) or (k[TOWN] < 2.4 and not hot) or not Rect2(-40, -40, size.x + 80, size.y + 80).has_point(p) or (used.any(func(u): return u.grow(7.5).has_point(p)) and not hot): continue
		used.append(Rect2(p - Vector2(8, 8), Vector2(16, 16))); TownMap.shop_icon(o, q.k, p, 8.5 if not hot else 12.0, hot); if k[TOWN] > 3.0 or hot: _name(p, str(q.name).to_upper(), 13 if not hot else 15, 9, used, hot, q.out.x > .5)
	for id in G.s.props: var b: Dictionary = tw.buildings[int(id)]; TownMap.icon(o, "home", town_pt(b.door), r * .85, Color.WHITE, UI.BLUE)
	for id in ids: var p := town_pt(tw.places[id].pos); var q := r * (1.25 + .06 * sin(t * 5.0)) if id == sel else r; TownMap.icon(o, TownMap.KIND[id], p, q, Color.WHITE if id != sel else UI.INK, Color.BLACK if id != sel else UI.ACID)
	for e in Motors.keys(): var p := town_pt(Vector3(e.x, 0, e.z)); o.draw_circle(p, r + 2.0, Color.WHITE, true, -1, true); o.draw_circle(p, r, Color("20507a"), true, -1, true); Icons.put(o, "key", p, r * .68); if k[TOWN] > 1.3: _name(p, str(e.nm).to_upper(), 14, r, used, false)
	for e in w.owned(): var p := town_pt(e[0]); TownMap.ride(o, e[1], p, r * 1.05, e[3]); if k[TOWN] > .9: _name(p, ("YOUR " + str(e[2])).to_upper(), 14, r, used, false)
	if k[TOWN] < 1.5: for q in Land.places + [{n = "Weymouth", x = -40.0, z = -60.0}]: if TownMap.known(Vector3(q.x, 0, q.z)): _name(town_pt(Vector3(q.x, 0, q.z)), str(q.n).to_upper(), 22, -20, [], true, false, Color.WHITE)
	if w.cabs.b and w.cabs.b.visible and w.cabs.st in ["come", "stand"]: var p := town_pt(w.cabs.b.global_position); TownMap.ride(o, "taxi", p, r * 1.1, true); _name(p, "YOUR LIFT", 14, r, used, true)
	for p3: Vector3 in Guide.pounds(w): Guide.pound(o, town_pt(p3) + Vector2(0, -r * 1.7), r * 1.1)
	var pu := fmod(t * .8, 1.0); var gm := w.goal_mark(); var om := w.own_mark()
	if gm != Vector3.INF: var p := town_pt(gm); o.draw_arc(p, 12 + pu * 22, 0, TAU, 36, Color(Gps.GOAL, 1.0 - pu), 3, true); Gps.diamond(o, p, 11.0 if sel != "#goal" else 13.5); _name(p, str(G.goal(G.s.track)[2]).to_upper(), 16, 14, used, true, false, Gps.GOAL)
	if om != Vector3.INF: var p := town_pt(om); o.draw_arc(p, 10 + pu * 22, 0, TAU, 36, Color(UI.ACID, 1.0 - pu), 3, true); TownMap.pin(o, p, 12.0, UI.INK, UI.ACID)
	var y := w.player_yaw() if not w.inside else 0.0; var ar := PackedVector2Array(); for v in [Vector2(0, -20), Vector2(14, 15), Vector2(0, 7), Vector2(-14, 15)]: ar.append(me + v.rotated(-y))
	pu = fmod(t * .6, 1.0); o.draw_circle(me, 14 + pu * 30, Color(UI.ACID, .28 * (1.0 - pu)), true, -1, true); o.draw_colored_polygon(ar, Color.WHITE); ar.append(ar[0]); o.draw_polyline(ar, Color.BLACK, 3.0, true)

func _paint_uk() -> void:
	var o := over_ui; var used := []; var ids := Nation.TOWNS.keys().filter(func(i): return Nation.been(i)); ids.sort_custom(func(a, b): return a == sel if (a == sel or b == sel) else Nation.TOWNS[a][4] > Nation.TOWNS[b][4])
	for r in G.s.get("trips", {}): o.draw_polyline(PackedVector2Array(Array(Nation.road(r)).map(func(v): return pt(v))), UI.ACID, 3.5, true)
	var me := pt(Nation.on(w.outside_pos())); if me.distance_to(pt(Nation.at("weymouth"))) < 16.0: me = pt(Nation.at("weymouth"))
	var pu := fmod(t * .6, 1.0); o.draw_arc(me, 8 + pu * 28, 0, TAU, 40, Color(UI.ACID, 1.0 - pu), 3, true); o.draw_circle(me, 6.5, Color.BLACK, true, -1, true); o.draw_circle(me, 4.5, UI.ACID, true, -1, true)
	for id in ids: var p := pt(Nation.at(id)); used.append(Rect2(p - Vector2(9, 9), Vector2(18, 18)))
	for id in ids:
		var T: Array = Nation.TOWNS[id]; var p := pt(Nation.at(id)); var r: float = 5.0 + T[4] * 1.3; var here: bool = id == "weymouth"
		if T[3] == "neo": for i in 3: o.draw_arc(p, r + 5 + i * 5, 0, TAU, 40, Color(UI.ACID, .8 - i * .22), 2.0, true) # stacked plates
		o.draw_circle(p, r + 3, Color.BLACK, true, -1, true); o.draw_circle(p, r, UI.ACID if id == sel or here else Color.WHITE, true, -1, true); o.draw_circle(p, r * .42, Color.BLACK, true, -1, true)
		_name(p, T[0].to_upper(), 17 if T[4] > 1 else 15, r + 3, used, id == sel)
	var fd := Nation.found(); fd.sort_custom(func(a, b): return a[2] > b[2])
	for q in fd: var p := pt(q[1]); var r: float = 4.0 + q[2] * 1.3; used.append(Rect2(p - Vector2(8, 8), Vector2(16, 16))); o.draw_circle(p, r + 2.6, Color.BLACK, true, -1, true); o.draw_circle(p, r, Color.WHITE, true, -1, true); _name(p, str(q[0]).to_upper(), 17 if q[2] > 1 else 14, r + 3, used, false)

func _card() -> void: # what you know about the place you tapped
	var o := over_ui; var mg := UI.margin(); var e := 1.0 - pow(1.0 - card, 3); var ti := ""; var l1 := ""; var l2 := ""
	if sel == "#stop": ti = str(picks[pi].nm).to_upper(); l1 = "%d MINUTES ON THE BUS" % int(info[0]); l2 = w.town.street_at(picks[pi].p)
	elif sel == "#pin": ti = str(w.town.street_at(pin)).to_upper()
	elif sel == "#goal":
		var g: Array = G.goal(G.s.track); ti = str(g[2]).to_upper(); l1 = "YOUR GOAL"; l2 = str(g[3]); var dd := Dates.title(); if not dd.is_empty(): ti = str(dd[0]).to_upper(); l1 = str(dd[1]).to_upper(); l2 = w.town.places[Dates.soon().place].name
	elif lv == TOWN:
		var pl: Dictionary = _at(sel); var kk: String = str(pl.k) if pl.has("k") else sel; ti = str(pl.name).to_upper(); l2 = "%d m from you, %s" % [int(pl.pos.distance_to(w.outside_pos())), w.town.street_at(pl.pos)]
		if not Hours.always(kk, pl): l1 = Hours.say(kk, pl).to_upper()
		else: l1 = "ALWAYS OPEN"
	else: var T: Array = Nation.TOWNS[sel]; ti = T[0].to_upper(); l1 = KIND_UK[T[3]] + ("   YOU ARE HERE" if sel == "weymouth" else "   %d MILES" % Nation.miles("weymouth", sel)); l2 = T[5]
	if cab: l1 = "JUST ROUND THE CORNER" if trip.is_empty() else ("%d MINUTES" % int(trip.mins) if free_ else "ABOUT %s, %d MINUTES" % [G.gbp(trip.fare), int(trip.mins)])
	var ww := maxf(maxf(_w(UI.F_TITLE, ti, 30), _w(UI.F_BODY, l2, 19)), 210.0) + 76; var h := 116.0 + (56.0 if lv == TOWN else 0.0); var x := (mg + ww) * (e - 1.0); var y := size.y - h - 14
	UI.bar(o, Rect2(x, y, mg + ww, h), Color(0, 0, 0, .95), 1, UI.ACID, .16); o.draw_rect(Rect2(x + mg - 2, y + 18, 5, 78), UI.ACID); _tx(UI.F_TITLE, Vector2(x + mg + 18, y + 42), ti, 30); _tx(UI.F_BOLD, Vector2(x + mg + 18, y + 68), l1, 18, UI.ACID if not l1.begins_with("SHUT") else UI.CORAL); _tx(UI.F_BODY, Vector2(x + mg + 18, y + 94), l2, 19, Color("c9d6de"))
