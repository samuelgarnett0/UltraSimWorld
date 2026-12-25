class_name Deco
extends Control
## Build mode for your home: tap to pick up, drag to move, rotate, sell, or buy from the catalogue.
signal done
var w: World; var lay := []; var sel := -1; var btns := {}; var grab := Vector3.ZERO; var dragging := false; var busy := false; var ok := true
static func open(ww: World) -> void:
	if not UI.auto.is_empty(): return
	var d := Deco.new(); d.w = ww; d.lay = ww.inside.layout.duplicate(true); UI._open(d); d._setup(); Au.play("open"); await d.done
	ww.cam_over = null; ww.player.visible = true; G.s.furn[str(ww.in_home)] = d.lay; UI._close(d); ww.place(World.IN + ww.inside.spawn); G.save()
func _setup() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP; w.player.visible = false; _cam(); resized.connect(_cam)
	_b("done", "DONE", UI.ACID, func(): done.emit()); _b("buy", "CATALOGUE", UI.TEAL, _buy); _b("rot", "TURN", UI.PAPER, _rot); _b("sell", "SELL", UI.CORAL, _sell); _ui()
func _cam() -> void:
	var s := w.inside.size; var a := size.x / maxf(1, size.y); var fov := 30.0; var need := maxf(s.y * 1.35, s.x * 1.25 / a); var h := need * .5 / tan(deg_to_rad(fov * .5)) + 1.5; var c := World.IN + Vector3(0, 0, .3); var t := Transform3D(Basis.IDENTITY, c + Vector3(0, h, h * .28)).looking_at(c, Vector3.UP); w.cam_over = [t, fov]; _ui()
func _b(id: String, t: String, c: Color, f: Callable) -> void: var b := UI.Btn.new(t); b.col = c; b.big = 28; b.pressed.connect(f); add_child(b); btns[id] = b
func _ui() -> void:
	if btns.is_empty(): return
	var m := UI.margin(); var i := 0
	for id in ["buy", "rot", "sell"]: btns[id].size = Vector2(200, 58); btns[id].position = Vector2(m, size.y - 74 - i * 64); btns[id].visible = id == "buy" or sel >= 0; i += 1
	btns.done.size = Vector2(170, 60); btns.done.position = Vector2(size.x - m - 170, size.y - 78)
	if sel >= 0: btns.sell.right = G.gbp(DB.FURN[lay[sel][0]][1] * .5); btns.sell.queue_redraw()
func hit(p: Vector2) -> Vector3:
	var o := w.cam.project_ray_origin(p); var d := w.cam.project_ray_normal(p); return o + d * ((World.IN.y + .3 - o.y) / d.y) - World.IN
func ext(it: Array) -> Vector2: var f := Interior.foot(it[0]); return Vector2(f.y, f.x) if int(it[3]) % 180 != 0 else f
func _gui_input(e: InputEvent) -> void:
	if busy: return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			var p := hit(e.position); var n := -1; var ba := 1e9
			for i in lay.size(): var x := ext(lay[i]); if absf(p.x - lay[i][1]) < x.x * .5 + .15 and absf(p.z - lay[i][2]) < x.y * .5 + .15 and x.x * x.y < ba: n = i; ba = x.x * x.y
			sel = n; dragging = n >= 0; Au.play("tick")
			if n >= 0: grab = Vector3(lay[n][1], 0, lay[n][2]) - p
			_ui(); queue_redraw()
		elif dragging: dragging = false; _rebuild()
	elif e is InputEventMouseMotion and dragging: var p := hit(e.position) + grab; _put(p.x, p.z)
func _put(x: float, z: float) -> void: var it: Array = lay[sel]; var e := ext(it) * .5; var s := w.inside.size * .5; it[1] = snappedf(clampf(x, -s.x + e.x + .03, s.x - e.x - .03), .1); it[2] = snappedf(clampf(z, -s.y + e.y + .03, s.y - e.y - .03), .1); queue_redraw()
func _rebuild() -> void: var p := w.inside.position; w.inside.queue_free(); w.inside = Interior.new(); w.add_child(w.inside); w.inside.position = p; w.inside.build("home", w.home_tier(w.in_home), lay); Au.play("door"); queue_redraw()
func _rot() -> void: lay[sel][3] = (int(lay[sel][3]) + 270) % 360; _put(lay[sel][1], lay[sel][2]); _rebuild()
func _sell() -> void: G.earn(DB.FURN[lay[sel][0]][1] * .5); lay.remove_at(sel); sel = -1; _rebuild(); _ui()
func _buy() -> void:
	busy = true; var ks := DB.FURN.keys(); var it := []
	for k in ks: var f: Array = DB.FURN[k]; it.append({t = f[0].to_upper(), sub = {energy = "Sleep", fun = "Fun", study = "Study", cook = "Cooking", hygiene = "Hygiene", gym = "Training", safe = "Hides dirty cash"}.get(f[4], "Decoration") + ("  +%d" % f[5] if f[5] > 0 else ""), right = G.gbp(f[1]), off = not G.can_pay(f[1])})
	var i := await UI.menu("Catalogue", it, {hue = UI.TEAL, sub = "Good Bones Furniture. Free delivery, zero patience."}); busy = false
	if i < 0 or not G.pay(DB.FURN[ks[i]][1]): return
	lay.append([ks[i], 0.0, .4, 0]); sel = lay.size() - 1; _rebuild(); _ui()
func _process(_d: float) -> void: if sel >= 0: queue_redraw()
func _draw() -> void:
	UI.ransom(self, "DECORATE", Vector2(UI.margin(), 72), 48, 6); draw_string_outline(UI.F_BOLD, Vector2(UI.margin() + 4, 104), "Tap to select, drag to move.   " + G.gbp(G.s.cash + maxf(0, G.s.bank)), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, 7, UI.INK); draw_string(UI.F_BOLD, Vector2(UI.margin() + 4, 104), "Tap to select, drag to move.   " + G.gbp(G.s.cash + maxf(0, G.s.bank)), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, UI.PAPER)
	if sel < 0: return
	var it: Array = lay[sel]; var e := ext(it) * .5; var q := PackedVector2Array()
	for v in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: q.append(w.cam.unproject_position(World.IN + Vector3(it[1] + v.x * e.x, .02, it[2] + v.y * e.y)))
	draw_colored_polygon(q, Color(UI.ACID, .35)); q.append(q[0]); draw_polyline(q, UI.ACID, 5)
