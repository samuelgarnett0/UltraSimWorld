class_name Deco
extends Control
## Build mode for your home: tap to pick up, drag to move, rotate, sell, or put out something bought or borrowed.
signal done
var w: World; var lay := []; var sel := -1; var btns := {}; var grab := Vector3.ZERO; var dragging := false; var busy := false; var ok := true
static func open(ww: World) -> void:
	if not UI.auto.is_empty(): return
	var d := Deco.new(); d.w = ww; d.lay = ww.inside.layout.duplicate(true); UI._open(d); d._setup(); Au.play("open"); await d.done
	ww.cam_over = null; ww.player.visible = true; G.s.furn[str(ww.in_home)] = d.lay; UI._close(d); ww.place(World.IN + ww.inside.spawn); G.save()
func _setup() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP; w.player.visible = false; _cam(); resized.connect(_cam)
	_b("done", "DONE", UI.ACID, func(): done.emit()); _b("buy", "PUT SOMETHING OUT", UI.TEAL, _buy); _b("away", "PUT AWAY", UI.PAPER, _away); _b("rot", "TURN", UI.PAPER, _rot); _b("sell", "SELL", UI.CORAL, _sell); _ui()
func _cam() -> void:
	var s := w.inside.size; var a := size.x / maxf(1, size.y); var fov := 30.0; var need := maxf(s.y * 1.35, s.x * 1.25 / a); var h := need * .5 / tan(deg_to_rad(fov * .5)) + 1.5; var c := World.IN + Vector3(0, 0, .3); var t := Transform3D(Basis.IDENTITY, c + Vector3(0, h, h * .28)).looking_at(c, Vector3.UP); w.cam_over = [t, fov]; _ui()
func _b(id: String, t: String, c: Color, f: Callable) -> void: var b := UI.Btn.new(t); b.col = c; b.big = 28; b.pressed.connect(f); add_child(b); btns[id] = b
func _ui() -> void:
	if btns.is_empty(): return
	var m := UI.margin(); var i := 0
	var mine: bool = sel >= 0 and DB.FURN.has(lay[sel][0])
	for id in ["buy", "rot", "away", "sell"]:
		btns[id].size = Vector2(290 if id == "buy" else 200, 58); btns[id].position = Vector2(m, size.y - 74 - i * 64); btns[id].visible = id == "buy" or sel >= 0 and (id != "sell" or mine); i += 1
	btns.done.size = Vector2(170, 60); btns.done.position = Vector2(size.x - m - 170, size.y - 78)
	if mine: btns.sell.right = G.gbp(DB.FURN[lay[sel][0]][1] * .5); btns.sell.queue_redraw()
func hit(p: Vector2) -> Vector3:
	var o := w.cam.project_ray_origin(p); var d := w.cam.project_ray_normal(p); return o + d * ((World.IN.y + .3 - o.y) / d.y) - World.IN
func ext(it: Array) -> Vector2: return Plan.rect_of(it[0], it[1], it[2], it[3]).size
func mid(it: Array) -> Vector2: return Plan.rect_of(it[0], it[1], it[2], it[3]).get_center()
func _gui_input(e: InputEvent) -> void:
	if busy: return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			var p := hit(e.position); var n := -1; var ba := 1e9
			for i in lay.size(): var x := ext(lay[i]); var mm := mid(lay[i]); if absf(p.x - mm.x) < x.x * .5 + .15 and absf(p.z - mm.y) < x.y * .5 + .15 and x.x * x.y < ba: n = i; ba = x.x * x.y
			sel = n; dragging = n >= 0; Au.play("wood", 1.0, -4)
			if n >= 0: grab = Vector3(lay[n][1], 0, lay[n][2]) - p
			_ui(); queue_redraw()
		elif dragging: dragging = false; _rebuild()
	elif e is InputEventMouseMotion and dragging: var p := hit(e.position) + grab; _put(p.x, p.z)
func _put(x: float, z: float) -> void: var it: Array = lay[sel]; var e := ext(it) * .5; var o := mid(it) - Vector2(it[1], it[2]); var s := w.inside.size * .5 - Vector2.ONE * .08; it[1] = snappedf(clampf(x, -s.x + e.x - o.x, s.x - e.x - o.x), .05); it[2] = snappedf(clampf(z, -s.y + e.y - o.y, s.y - e.y - o.y), .05); queue_redraw()
func _rebuild() -> void: redo(w, lay); Au.play("door"); queue_redraw()
static func redo(w: World, lay: Array) -> void: var p := w.inside.position; w.inside.queue_free(); var ow := w.inside.own; w.inside = Interior.new(); w.inside.own = ow; w.add_child(w.inside); w.inside.position = p; w.inside.build("home", w.home_tier(w.in_home), lay, false, w.in_home)
func _rot() -> void: lay[sel][3] = (int(lay[sel][3]) + 270) % 360; _put(lay[sel][1], lay[sel][2]); _rebuild()
func _sell() -> void: G.earn(DB.FURN[lay[sel][0]][1] * .5); lay.remove_at(sel); sel = -1; _rebuild(); _ui()
const CATS := [["BEDS", "Horizontal, mostly", ["energy"], []], ["SEATS", "For the sitting of", [], ["sofa_tat", "sofa", "sofa_3", "sofa2", "sofa_ch", "arm", "arm_w", "bean", "pouffe"]], ["TELLY & FUN", "Things to do instead", ["fun", "gym"], []], ["TABLES & DESKS", "Flat, with legs", [], ["coffee_c", "coffee_w", "coffee_g", "table_s", "table", "table_l", "desk", "desk_pc", "island"]], ["STORAGE", "Where things go to be forgotten", [], ["shelf", "shelf_cu", "drawers_t", "drawers", "wardrobe", "wardrobe_b", "rail", "sideboard", "cabinet_g", "shoes", "safe", "ladders", "trunk", "dresser", "dressing", "hallt", "coats", "umb", "bookp"]], ["KITCHEN & BATHROOM", "Hot and cold", ["cook", "hygiene", "wash"], ["td_new", "basin", "vanity", "toilet", "towels", "laundry", "lbasket", "binp", "airer", "ironb", "hoover"]], ["LIGHTS, PLANTS, RUGS", "Makes it look like you meant it", [], ["sidet", "vasel", "lamp", "lamp_a", "lamp_n", "lamp_c", "pendant", "chand", "plant_s", "plant_m", "plant", "rug_r", "rug", "rug_s"]], ["SHOWING OFF", "Nobody needs these", [], ["fire_t", "fire_s", "fire_m", "poster", "dogbed", "telesc", "globe", "shipc", "drinkst", "winer", "gclock", "bust", "armour"]]]
static func keys_in(c: int) -> Array: ## what the showroom has in that corner, cheapest first
	var ks: Array = DB.FURN.keys().filter(func(k): return (CATS[c][2].has(DB.FURN[k][4]) or CATS[c][3].has(k)) and DB.FURN[k][1] > 1 and not (c == 2 and CATS[1][3].has(k))); ks.sort_custom(func(a, b): return DB.FURN[a][1] < DB.FURN[b][1]); return ks
func _buy() -> void: ## what's here waiting for a place: things delivered, and things that fell off the back of somebody
	busy = true; var ks := []; var it := []
	for k in G.s.boxed: if int(G.s.boxed[k]) > 0: ks.append([0, k]); it.append({t = (DB.FURN[k][0] as String).to_upper(), sub = "Boxed up, ready to go somewhere", right = "x%d" % int(G.s.boxed[k])})
	for k in G.s.loot: if int(G.s.loot[k]) > 0 and Plan.box_has("l_" + str(k)): ks.append([1, k]); it.append({t = str(DB.LOOT[k][0]).to_upper(), sub = "Not exactly yours", right = "x%d" % int(G.s.loot[k]), col = Color("ffd9a8")})
	if it.is_empty(): await UI.note("Nothing to put out", "Furniture comes from shops now: Good Bones and Beds & Beyond Repair on the high street, the charity shops, SWAPSHOP on your phone, and car boot sales.\n\nBuy something, get it home, and it'll be waiting here.", UI.TEAL); busy = false; return
	var n := lay.filter(func(q): return Nosy.is_(q[0])).size(); var i := await UI.menu("Put something out", it, {hue = UI.TEAL, w = .62, sub = "%d thing%s on show that %s yours. %s." % [n, "" if n == 1 else "s", "isn't" if n == 1 else "aren't", Nosy.word(n)] if n > 0 else "Bought things and borrowed things"}); busy = false
	if i < 0: return
	var k: String = ks[i][1]; var from: Dictionary = G.s.boxed if ks[i][0] == 0 else G.s.loot; from[k] = int(from[k]) - 1
	if int(from[k]) <= 0: from.erase(k)
	lay.append([k if ks[i][0] == 0 else "l_" + k, 0.0, .4, 0]); sel = lay.size() - 1; _rebuild(); _ui()
func _away() -> void: ## back in its box, or back in the bag
	var k: String = lay[sel][0]
	if Nosy.is_(k): G.s.loot[k.substr(2)] = int(G.s.loot.get(k.substr(2), 0)) + 1
	else: Haul.home(k)
	lay.remove_at(sel); sel = -1; _rebuild(); _ui()
func _process(_d: float) -> void: if sel >= 0: queue_redraw()
func _draw() -> void:
	UI.ransom(self, "DECORATE", Vector2(UI.margin(), 72), 48, 6); draw_string_outline(UI.F_BOLD, Vector2(UI.margin() + 4, 104), "Tap to select, drag to move.   " + G.gbp(G.s.cash + maxf(0, G.s.bank)), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, 7, UI.INK); draw_string(UI.F_BOLD, Vector2(UI.margin() + 4, 104), "Tap to select, drag to move.   " + G.gbp(G.s.cash + maxf(0, G.s.bank)), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, UI.PAPER)
	if sel < 0: return
	var it: Array = lay[sel]; var e := ext(it) * .5; var mm := mid(it); var q := PackedVector2Array()
	for v in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: q.append(w.cam.unproject_position(World.IN + Vector3(mm.x + v.x * e.x, .02, mm.y + v.y * e.y)))
	draw_colored_polygon(q, Color(UI.ACID, .35)); q.append(q[0]); draw_polyline(q, UI.ACID, 5)
