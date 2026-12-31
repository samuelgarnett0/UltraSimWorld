class_name EstateMap
extends Control
## Hartley & Crumb's window: the town by area, what is for sale, what it costs, a photo of the real house, and your diary of viewings.
signal done
var w: World; var V: Viewings; var t := 0.0; var c := Vector2(20, 0); var k := .8; var cw := Vector2(20, 0); var kw := .8; var moved := 0.0; var pinch := {}; var pd := 0.0; var vel := Vector2.ZERO
var L := []; var areas := {}; var sel := ""; var pin := {}; var fog: ColorRect; var over: Control; var btn := {}; var vp: SubViewport; var photo: TextureRect; var card := 0.0; var ppl := []
const BLURB := {terr = ["Characterful terrace. The character is 'survivor'.", "Two up, two down, one drain. Priced to go."], semi = ["Room to swing a medium cat.", "A proper front garden and only one shared wall to argue through."], cott = ["Beams at forehead height. You learn.", "Three hundred years old and it creaks about it."], geo = ["Ceilings you could fly a kite under.", "Sea views, servants' bells, no servants."], villa = ["Gravel drive. You will hear them coming.", "The kind of house that has a name, not a number."], lighthouse = ["One bedroom, no corners, superb visibility."], wharf = ["Exposed brick on purpose."]}
const BEDS := [1, 2, 3, 2, 4, 5, 1]

static func open(ww: World) -> void:
	if not UI.auto.is_empty(): return
	var m := EstateMap.new(); m.w = ww; m.V = ww.acts.views; m.set_meta("covers", true); UI._open(m); Au.play("open"); await m.done; UI._close(m)
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP; TownMap.make(w.town); fog = ColorRect.new(); fog.set_anchors_preset(Control.PRESET_FULL_RECT); fog.mouse_filter = Control.MOUSE_FILTER_IGNORE; var sm := ShaderMaterial.new(); sm.shader = Mats.shader("fogmap"); fog.material = sm; add_child(fog); sm.set_shader_parameter("sheet", TownMap.tex)
	var im := Image.create(2, 2, false, Image.FORMAT_L8); im.fill(Color.WHITE); sm.set_shader_parameter("seen", ImageTexture.create_from_image(im)); over = Control.new(); over.set_anchors_preset(Control.PRESET_FULL_RECT); over.mouse_filter = Control.MOUSE_FILTER_IGNORE; over.draw.connect(_paint); add_child(over)
	_load(); vp = SubViewport.new(); vp.size = Vector2i(720, 440); vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; vp.world_3d = w.get_world_3d(); var cm := Camera3D.new(); cm.fov = 48; cm.name = "Cam"; vp.add_child(cm); add_child(vp); photo = TextureRect.new(); photo.texture = vp.get_texture(); photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; photo.mouse_filter = Control.MOUSE_FILTER_IGNORE; photo.visible = false; add_child(photo)
	for q: Array in [["book", "BOOK A VIEWING", UI.ACID, _book], ["mark", "SHOW ME WHERE", UI.PAPER, _mark], ["sign", "SIGN FOR IT", UI.ACID, _sign], ["diary", "VIEWINGS", UI.PAPER, _diary], ["all", "ALL AREAS", UI.PAPER, _area.bind("")]]:
		var b := UI.Btn.new(q[1]); b.col = q[2]; b.big = 22; b.pressed.connect(q[3]); b.visible = false; add_child(b); btn[q[0]] = b
	UI._back(self, _leave)
func _leave() -> void:
	if not pin.is_empty(): pin = {}; Au.play("back")
	else: done.emit()
func _load() -> void:
	L = V.market(); areas = {}
	for b in L:
		var a := Viewings.area_of(w.town, b); if not areas.has(a): areas[a] = {n = 0, lo = 1e12, hi = 0.0, mid = Vector2.ZERO, sum = 0.0}
		var q: Dictionary = areas[a]; var p := G.prop_price(b); q.n += 1; q.lo = minf(q.lo, p); q.hi = maxf(q.hi, p); q.sum += p
	for a in areas: # where to write the name
		var r := Rect2()
		for kk in Viewings.AREAS: if Viewings.AREAS[kk] == a: r = w.town.lots[kk] if r.size == Vector2.ZERO else r.merge(w.town.lots[kk])
		if r.size == Vector2.ZERO: areas[a].mid = _mean(a); areas[a].rects = []
		else: areas[a].mid = Bend.w(r.get_center().x, r.get_center().y); areas[a].rects = Viewings.AREAS.keys().filter(func(q): return Viewings.AREAS[q] == a).map(func(q): return (w.town.lots[q] as Rect2).grow(3.6))
func _mean(a: String) -> Vector2:
	var q := L.filter(func(b): return b.area == a); var m := Vector2.ZERO
	for b in q: m += Vector2(b.pos.x, b.pos.z) / q.size()
	return m
func pt(v: Vector2) -> Vector2: return size * .5 + (v - c) * k + Vector2(-size.x * .17 * _side(), 0)
func un(p: Vector2) -> Vector2: return c + (p - Vector2(-size.x * .17 * _side(), 0) - size * .5) / k
var sd := 0.0
func _side() -> float: return sd
func _area(a: String) -> void: sel = a; pin = {}; Au.play("ok"); vel = Vector2.ZERO; cw = areas[a].mid if a != "" else Vector2(20, 0); kw = 2.6 if a != "" else _fit()
func _fit() -> float: return clampf(size.y / 860.0, .55, 1.4)
func _pick(b: Dictionary) -> void:
	pin = b; card = 0.0; Au.play("ok"); cw = Vector2(b.pos.x, b.pos.z); kw = maxf(kw, 2.6); ppl = [BLURB.get(b.kind, ["It has a door. It opens."])[int(b.id) % BLURB.get(b.kind, [0]).size()]]
	var o: Vector3 = b.out; var s := Vector3(-o.z, 0, o.x); var f: Vector3 = b.pos + o * b.d * .5; var far: float = 6.5 + b.w * .55 + b.h * .5; var cm: Camera3D = vp.get_node("Cam"); var e := f + o * far + s * far * .42; e.y = Town.height(e.x, e.z) + 2.3; cm.look_at_from_position(e, f + Vector3(0, b.h * .42, 0)); cm.current = true; get_viewport().disable_3d = false; vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw; get_viewport().disable_3d = true

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: _zoom(1.12)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: _zoom(1.0 / 1.12)
		elif e.pressed: moved = 0; vel = Vector2.ZERO
		elif moved < 14 and pinch.size() < 2: _tap(e.position)
	elif e is InputEventMouseMotion and e.button_mask and pinch.size() < 2: cw -= e.relative / k; c = cw; vel = vel.lerp(e.velocity, .4); moved += e.relative.length()
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed: pinch[e.index] = e.position
		else: pinch.erase(e.index)
		pd = 0
	elif e is InputEventScreenDrag and pinch.has(e.index):
		pinch[e.index] = e.position
		if pinch.size() == 2:
			var q := pinch.values(); var d: float = q[0].distance_to(q[1])
			if pd > 0: _zoom(d / pd); k = kw
			pd = d; moved = 99
func _zoom(f: float) -> void:
	kw = clampf(kw * f, .5, 5.0)
	if kw < 1.25 and sel != "": sel = ""; pin = {}
func _tap(p: Vector2) -> void:
	if sel == "" and k < 1.5:
		var u := un(p)
		for a in areas: if areas[a].has("box") and (areas[a].box as Rect2).has_point(p): _area(a); return
		for a in areas: for r: Rect2 in areas[a].rects: if r.has_point(u): _area(a); return
	else:
		var b := {}; var bd := 44.0
		for q in L: var d := pt(Vector2(q.pos.x, q.pos.z)).distance_to(p + Vector2(0, 10)); if d < bd: bd = d; b = q
		if not b.is_empty(): _pick(b)
		else: pin = {}
func _book() -> void: await V.book(pin); _refresh()
func _sign() -> void:
	await V.sign_(pin)
	if G.s.props.has(str(pin.id)): pin = {}; _load()
func _refresh() -> void: _load()
func _mark() -> void: G.s.flags.wp = [pin.door.x, pin.door.z]; G.s.flags.gps = "own"; UI.toast("Marked on your map: " + pin.addr)
func _diary() -> void:
	while true:
		var D := V.diary(); var it := []
		for v in D: var b: Dictionary = w.town.buildings[int(v[0])]; it.append({t = "%s  %d:00" % [Viewings.day_name(int(v[1])), v[2]], sub = "%s, %s" % [b.addr, Viewings.area_of(w.town, b)], right = G.gbp(G.prop_price(b))})
		if it.is_empty(): await UI.note("No viewings yet", "Tap an area, tap a house, pick a time. Book as many as you can walk to."); return
		var i := await UI.menu("Your viewings", it, {hue = UI.TEAL, sub = "Tobias waits outside from half an hour before.", w = .56}); if i < 0: return
		var bb: Dictionary = w.town.buildings[int(D[i][0])]; var j := await UI.menu(bb.addr, [{t = "SHOW ME WHERE"}, {t = "CANCEL IT", col = UI.CORAL}], {hue = UI.TEAL})
		if j == 0: _area(Viewings.area_of(w.town, bb)); _pick(bb); return
		elif j == 1: D.remove_at(i); UI.toast("Cancelled. Tobias has replied 'k'.", UI.MUTE)

func _process(d: float) -> void:
	t += d; card = minf(1.0, card + d * 4.5); sd = lerpf(sd, 0.0 if pin.is_empty() else 1.0, 1.0 - exp(-d * 10)); if t < .05 and sel == "": kw = _fit(); k = kw * .8
	if pinch.is_empty() and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): cw -= vel * d / k; vel *= exp(-d * 5.0)
	cw = cw.clamp(TownMap.R.position, TownMap.R.end); var e := 1.0 - exp(-d * 9.0); k = lerpf(k, kw, e); c = c.lerp(cw, e); var m: ShaderMaterial = fog.material; var cc := un(size * .5); m.set_shader_parameter("c", (cc - TownMap.R.position) / TownMap.R.size); m.set_shader_parameter("span", size / k / TownMap.R.size); m.set_shader_parameter("px", size); m.set_shader_parameter("t", t)
	var mg := UI.margin(); btn.diary.visible = true; btn.diary.t = "VIEWINGS (%d)" % V.diary().size(); btn.diary.size = Vector2(230, 54); btn.diary.position = Vector2(mg, size.y - 72); btn.diary.queue_redraw(); btn.all.visible = sel != ""; btn.all.size = Vector2(190, 54); btn.all.position = Vector2(mg + 226, size.y - 72)
	var on := not pin.is_empty(); photo.visible = on; var pw := _pw(); var ez := 1.0 - pow(1.0 - card, 3); var x := size.x - pw * ez
	if on:
		var ph := minf(size.y * .40, pw * .56); photo.position = Vector2(x + 14, 92); photo.size = Vector2(pw - 14, ph); var y := size.y - 72.0; var agreed: bool = G.s.flags.has("deal%d" % pin.id)
		for q: String in ["book", "sign", "mark"]: btn[q].visible = (q != "sign" or agreed) and (q != "book" or not agreed); if btn[q].visible: btn[q].size = Vector2((pw - 40) * .5, 54); btn[q].position = Vector2(x + 20 + (0.0 if q != "mark" else (pw - 40) * .5 + 4), y)
		btn.book.off = V.booked(pin.id); btn.book.t = "BOOKED" if btn.book.off else "BOOK A VIEWING"; btn.book.queue_redraw()
	else:
		for q in ["book", "sign", "mark"]: btn[q].visible = false
	over.queue_redraw()
func _pw() -> float: return clampf(size.x * .38, 380, 620)
func _w(f: Font, s: String, z: int) -> float: return f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
func _tx(f: Font, p: Vector2, s: String, z: int, col := UI.PAPER) -> void: over.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, col)
func _paint() -> void:
	var o := over; var mg := UI.margin(); var far := 1.0 - smoothstep(1.3, 1.9, k); var lo := 1e12; var hi := 0.0
	o.draw_rect(Rect2(Vector2.ZERO, size), Color(.02, .09, .15, .34))
	for a in areas: var av: float = areas[a].sum / areas[a].n; lo = minf(lo, av); hi = maxf(hi, av)
	for a in areas: # areas shaded by price
		var A: Dictionary = areas[a]; var h: float = pow(inverse_lerp(log(lo), log(hi), log(A.sum / A.n)), .8); var col := Color("6fc9d6").lerp(Color("123a8c"), h)
		for r: Rect2 in A.rects: var q := Rect2(pt(r.position), r.size * k); o.draw_rect(q, Color(col, (.62 if a != sel else .28) * lerpf(.45, 1.0, far))); o.draw_rect(q, Color(UI.ACID if a == sel else Color.BLACK, .9 if a == sel else .35), false, 3.0 if a == sel else 1.5)
	if far > .02:
		var taken := []
		for a in areas:
			var A: Dictionary = areas[a]; var p := pt(A.mid); var nm: String = (a as String).to_upper(); var l2 := "%d FOR SALE  FROM %s" % [A.n, G.gbp(A.lo)]; var ww := maxf(_w(UI.F_TITLE, nm, 22), _w(UI.F_BOLD, l2, 15)) + 34; var b := Rect2(p - Vector2(ww * .5, 28), Vector2(ww, 56))
			for q in 30: if taken.any(func(u): return (u as Rect2).grow(4).intersects(b)): b.position.y += 6.0 if p.y > size.y * .5 or q % 2 == 0 else 6.0
			taken.append(b); A.box = b; if absf(b.get_center().y - p.y) > 20: o.draw_line(p, Vector2(p.x, b.position.y), Color(UI.ACID, far), 2.0); o.draw_circle(p, 4, Color(UI.ACID, far))
			UI.bar(o, b, Color(0, 0, 0, .92 * far), 1, Color(UI.ACID, far), .22); _tx(UI.F_TITLE, b.position + Vector2(14, 25), nm, 22, Color(UI.PAPER, far)); _tx(UI.F_BOLD, b.position + Vector2(14, 45), l2, 15, Color(UI.ACID, far))
	if far < .98:
		var used := []; var S := L.duplicate(); S.sort_custom(func(p, q): return p.pos.z < q.pos.z); var top := func(b) -> int: return 2 if not pin.is_empty() and pin.id == b.id else (1 if V.booked(b.id) else 0)
		S.sort_custom(func(p, q): var a1: int = top.call(p); var a2: int = top.call(q); return a1 > a2 if a1 != a2 else p.pos.z < q.pos.z)
		for b in S:
			var p := pt(Vector2(b.pos.x, b.pos.z)); if not Rect2(Vector2(-60, -60), size + Vector2(120, 120)).has_point(p): continue
			var hot: bool = not pin.is_empty() and pin.id == b.id; var bk := V.booked(b.id); var tg := _short(G.prop_price(b)); var tw := _w(UI.F_BOLD, tg, 17) + 16; var r := Rect2(p - Vector2(tw * .5, 40), Vector2(tw, 25)); var al := 1.0 - far; var fc := UI.ACID if hot else (Color("e9b84a") if bk else Color.BLACK)
			if used.any(func(u): return u.intersects(r)): o.draw_circle(p - Vector2(0, 6), 7.5, Color(1, 1, 1, al), true, -1, true); o.draw_circle(p - Vector2(0, 6), 5.5, Color(fc, al), true, -1, true); continue
			used.append(r.grow(2)); o.draw_colored_polygon(PackedVector2Array([p - Vector2(6, 16), p + Vector2(6, -16), p + Vector2(0, -5)]), Color(fc, al)); var sb := StyleBoxFlat.new(); sb.bg_color = Color(fc, al); sb.set_corner_radius_all(3); sb.border_color = Color(1, 1, 1, .85 * al); sb.set_border_width_all(1); o.draw_style_box(sb, r); _tx(UI.F_BOLD, r.position + Vector2(8, 18), tg, 17, Color(UI.INK if hot or bk else UI.PAPER, al))
	UI.bar(o, Rect2(0, 24, mg + _w(UI.F_TITLE, "HOMES FOR SALE", 38) + 40, 56), Color(0, 0, 0, .97), 1, UI.ACID); UI.ransom(o, "HOMES FOR SALE", Vector2(mg, 66), 38, 5, [UI.PAPER], clampf(t * 3.0, 0, 1))
	var st := ("%d homes this week. Darker means dearer." % L.size()) if sel == "" else "%s: %s" % [sel, Viewings.ABOUT.get(sel, "")]; UI.bar(o, Rect2(0, 88, mg + _w(UI.F_BOLD, st, 18) + 28, 30), Color(0, 0, 0, .90), 1); _tx(UI.F_BOLD, Vector2(mg, 109), st, 18, UI.ACID)
	if not pin.is_empty(): _card()
func _short(v: float) -> String: return "£%.1fm" % (v / 1e6) if v >= 1e6 else ("£%dk" % roundi(v / 1000.0) if v >= 100000 else "£%.1fk" % (v / 1000.0))
func _card() -> void:
	var o := over; var pw := _pw(); var ez := 1.0 - pow(1.0 - card, 3); var x := size.x - pw * ez; var ph := minf(size.y * .40, pw * .56); o.draw_colored_polygon(PackedVector2Array([Vector2(x + 26, 0), Vector2(size.x + 2, 0), Vector2(size.x + 2, size.y), Vector2(x - 8, size.y)]), Color(0, 0, 0, .95)); o.draw_colored_polygon(PackedVector2Array([Vector2(x + 20, 0), Vector2(x + 26, 0), Vector2(x - 8, size.y), Vector2(x - 14, size.y)]), UI.ACID)
	var p := G.prop_price(pin); var y := 92 + ph + 40; var z := x + 24; var ad: String = (pin.addr as String).to_upper(); var fs := 30
	while _w(UI.F_TITLE, ad, fs) > pw - 44: fs -= 1
	_tx(UI.F_TITLE, Vector2(z, y), ad, fs); _tx(UI.F_TITLE, Vector2(z, y + 38), G.gbp(p), 32, UI.ACID); var ml := "or %s down, %s a week" % [G.gbp(p * G.deposit()), G.gbp(p * .011)]; _tx(UI.F_BODY, Vector2(z + _w(UI.F_TITLE, G.gbp(p), 32) + 12, y + 36), ml, 17, UI.MUTE)
	var kn: String = {terr = "TERRACE", semi = "SEMI-DETACHED", cott = "COTTAGE", geo = "TOWNHOUSE", villa = "VILLA", wharf = "HARBOUR FLAT", lighthouse = "LIGHTHOUSE"}.get(pin.kind, "HOUSE"); _tx(UI.F_BOLD, Vector2(z, y + 66), "%s   %d BED   %s" % [kn, BEDS[pin.tier], "GARDEN" if pin.has("yard") else "NO GARDEN"], 17, UI.PAPER)
	o.draw_multiline_string(UI.F_BODY, Vector2(z, y + 92), ppl[0] + (" Rough end of town, priced accordingly." if pin.get("dodgy", false) else ""), HORIZONTAL_ALIGNMENT_LEFT, pw - 48, 18, 3, Color("c9d6de"))
	var by := y + 150.0; var rows := [["SPACE", clampf(pin.w * pin.d / 190.0, .1, 1.0), UI.ACID], ["DAMP", clampf((.75 if pin.get("dodgy", false) else .40) - pin.tier * .06 + (hash(pin.id) % 40) / 100.0, .05, 1.0), UI.CORAL], ["NOISE", clampf(.25 + (.35 if pin.area in ["Melcombe Regis", "The Harbour", "Westham"] else 0.0) + (hash(pin.id * 3) % 30) / 100.0, .05, 1.0), UI.CORAL], ["VIEW", clampf(.15 + (.6 if pin.area in ["The Esplanade", "Greenhill", "The Nothe"] else 0.0) + (hash(pin.id * 7) % 25) / 100.0, .05, 1.0), UI.ACID]]
	for i in rows.size(): # what a brochure would never print
		if by + i * 30 > size.y - 116: break
		var q: Array = rows[i]; var yy := by + i * 30; _tx(UI.F_BOLD, Vector2(z, yy + 14), q[0], 17); var bx := z + 86; var bw := pw - 150
		for u in 12: var ux := bx + u * bw / 12.0; o.draw_colored_polygon(PackedVector2Array([Vector2(ux + 5, yy), Vector2(ux + bw / 12.0 - 1, yy), Vector2(ux + bw / 12.0 - 6, yy + 15), Vector2(ux, yy + 15)]), Color(q[2], 1.0) if u < roundi(q[1] * 12 * clampf(card * 1.4 - i * .1, 0, 1)) else Color(1, 1, 1, .10))
	for v in V.diary(): if int(v[0]) == int(pin.id): _tx(UI.F_BOLD, Vector2(z, size.y - 88), "VIEWING %s %d:00" % [Viewings.day_name(int(v[1])), v[2]], 18, Color("e9b84a"))
