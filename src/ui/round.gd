class_name Round
extends Control
## Ordering at a bar by looking at it. The view leans in over the counter: tap a pump or a bottle and it goes right up to it, and what you order is poured in front of you.
## [name, what kind, half or single price, pint or double price, line, colour of the drink, colour of the bottle or badge, strength, model afterwards]
const PUMPS := [
	["Old Barnacle", "Best bitter", 2.5, 4.8, "Brown, flat and dependable", "9a5a22", "b5404a", 1.0, "pint"],
	["Harbour Light", "Lager", 2.7, 5.2, "Cold, and that's most of it", "e0b040", "3f6f8a", 1.0, "gbeer"],
	["Black Tide", "Stout", 2.9, 5.6, "Takes two minutes and is worth it", "24160f", "4f7a5a", 1.0, "stout"],
	["Orchard Row", "Dry cider", 2.6, 5.0, "Sharper than it looks", "e8c65a", "d9a441", 1.2, "half"]]
const BOTTLES := [
	["Kraken's Wake", "Dark rum", 4.2, 7.0, "Molasses, and a warm feeling about strangers", "5a2a14", "3a2018", 1.0, "whisky"],
	["Nine Fathom", "Gin and tonic", 4.8, 7.8, "Juniper, and a hint of the sea", "e4f0ee", "3f8a7a", 1.0, "colag"],
	["Glen Nothe", "Single malt", 5.6, 9.5, "Older than most of the furniture", "c07a2a", "c9a04a", 1.0, "whisky"],
	["Volkova", "Vodka and cola", 4.4, 7.2, "Mostly cola, if you ask nicely", "3a2016", "cfdde3", 1.0, "colag"],
	["Casa Roja", "House red", 4.6, 6.4, "From somewhere warmer than here", "6a1622", "4a1a26", 1.0, "wine"],
	["Chesil Blanc", "Dry white", 4.6, 6.4, "Goes with fish, and so does everything here", "efe2a0", "6f8a5a", 1.0, "wine"],
	["Clear Head", "Alcohol-free lager", 2.8, 3.6, "All of the pub, none of the morning", "e0b040", "2f7ab0", 0.0, "gbeer"],
	["Old Fashioned Cola", "Soft drink", 1.8, 2.6, "With ice, and a slice if they've got one", "2a1410", "b3202f", 0.0, "colag"]]
var w: World; var things := []; var at := -1; var stage: Node3D; var name_: Label; var line: Label; var btns: Array[UI.Btn] = []; var drag := 0.0; var busy := false; var bar := Vector3.ZERO; var shelf := Vector3.ZERO; var food := false; var was_vis := true; var barman: Human; var stood := Vector3.ZERO; var bought := 0
signal done(what: String)

static func can(world: World) -> bool: return world.inside != null and UI.auto.is_empty() and world.inside.layout.any(func(q): return q[0] == "bar" and int(q[3]) == 0) and world.inside.layout.any(func(q): return q[0] == "backbar")
## Returns "food" if he asked for the menu instead
static func open(world: World, menu := false) -> String:
	var r := Round.new(); r.w = world; r.food = menu; UI._open(r); r._build(); var o: String = await r.done; r._leave(); return o

## The pumps stand on every bar all the time; ordering only brings them closer
static func dress(at: Interior) -> void:
	if at.key == "club": for q in at.layout: if q[0] == "bar": at.pts.append({pos = Vector3(q[1], 0, q[2] + 1.1), label = "ORDER A DRINK", act = "shop:club", r = 1.6})
	for q in at.layout:
		if q[0] != "bar": continue
		var x := Plan.xf(q[1], q[2], q[3])
		for i in 4: var m := MeshInstance3D.new(); m.name = "Pump%d_%d" % [i, at.get_child_count()]; m.mesh = Street.mesh("goods", "pump%d" % (i + 1)); m.transform = x * Transform3D(Basis(), Vector3(-1.1 + i * .26, 1.118, .06)); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visibility_range_end = 16.0; at.add_child(m)
func _build() -> void:
	for q in w.inside.layout:
		if q[0] == "bar": bar = World.IN + Vector3(q[1], 0, q[2])
		elif q[0] == "backbar": shelf = World.IN + Vector3(q[1], 0, q[2])
	for n in w.inside.find_children("Pump*", "Node3D", false, false): (n as Node3D).visible = false
	stage = Node3D.new(); w.add_child(stage); was_vis = w.player.visible; w.player.visible = false; w.inside.dark_peek = true; barman = null
	for h: Human in w.inside.people: if is_instance_valid(h) and h.global_position.z < bar.z and absf(h.global_position.x - bar.x) < 2.6: barman = h
	if barman: stood = barman.position; barman.global_position = Vector3(bar.x - 1.35, barman.global_position.y, barman.global_position.z) # out of the way of the bottles
	for i in PUMPS.size():
		_stand("pump%d" % (i + 1), bar + Vector3(1.1 - i * .26, 1.118, -.06), PUMPS[i], "pump", .165, .0635)
	for i in BOTTLES.size(): _stand(SPIRIT[i], Vector3(shelf.x + (i - 3.5) * .20, World.IN.y + 1.375, shelf.z + .055), BOTTLES[i], "bottle", TALL[i] * .33, FAT[i] + .0032)
	name_ = UI.label("", UI.F_TITLE, 46, UI.PAPER); line = UI.label("", UI.F_BODY, 21, UI.PAPER, true); add_child(name_); add_child(line)
	for t in ["", "", "LEAVE", "FOOD MENU"]: var b := UI.Btn.new(t); btns.append(b); add_child(b)
	btns[0].col = UI.ACID; btns[1].col = UI.ACID; btns[0].pressed.connect(_order.bind(false)); btns[1].pressed.connect(_order.bind(true)); btns[2].pressed.connect(func(): if not busy: (_look(-1) if at >= 0 else done.emit(""))); btns[3].pressed.connect(func(): if not busy: done.emit("food"))
	_look(-1); w.cam.global_transform = w.cam_over[0]; w.cam.fov = w.cam_over[1]; Au.play("open")
const SPIRIT := ["sp_rum", "sp_gin", "sp_malt", "sp_vod", "sp_red", "sp_white", "sp_free", "sp_cola"]
const TALL := [.270, .295, .275, .290, .300, .300, .245, .235]; const FAT := [.039, .036, .042, .038, .037, .037, .033, .033]
func _stand(k: String, p: Vector3, q: Array, kind: String, ly: float, lz: float) -> void:
	var n := Node3D.new(); stage.add_child(n); n.global_position = p; var m := MeshInstance3D.new(); m.mesh = Street.mesh("goods", k); m.rotation.y = PI; m.lod_bias = 60.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(m)
	var l := Label3D.new(); l.text = str(q[0]).to_upper().replace(" ", "\n"); l.font = UI.F_TITLE; l.font_size = 48; l.outline_size = 0; l.pixel_size = (.026 if kind == "pump" else .0112) / 48.0; l.line_spacing = -14.0; l.modulate = Color("fff4dc") if kind == "pump" else Color("2a2430"); l.position = Vector3(0, ly, lz); l.double_sided = false; n.add_child(l)
	things.append({n = n, q = q, kind = kind, home = p, tall = TALL[things.size() - 4] if kind == "bottle" else 0.0, mid = p + Vector3(0, ly, 0)})
func _look(i: int) -> void:
	at = i
	for k in things.size(): if things[k].kind == "bottle": things[k].n.global_position = things[k].home + (Vector3(0, 0, .045) if k == i else Vector3.ZERO) # the one he means comes to the front
	if i < 0: var c := (bar + shelf) * .5; w.cam_over = [Transform3D(Basis(), Vector3(bar.x + .25, World.IN.y + 1.72, bar.z + 1.42)).looking_at(Vector3(c.x + .15, World.IN.y + 1.13, shelf.z)), 52.0]
	else: var t: Dictionary = things[i]; var m: Vector3 = t.mid; var far := .62 if t.kind == "pump" else .80; w.cam_over = [Transform3D(Basis(), m + Vector3(.10, .10, far)).looking_at(m + Vector3(.10, -.10 if t.kind == "pump" else -.05, 0)), 34.0]; Au.play("whoosh", 1.3, -10)
	_place()
func _money(full: bool) -> float: var q: Array = things[at].q; return snappedf(float(q[3] if full else q[2]) * (1.25 if w.in_key == "club" else 1.0), .1)
func _place() -> void:
	if btns.is_empty(): return
	var s := size if size.x > 8 else UI.size(); var m := UI.margin(); var on := at >= 0
	name_.text = str(things[at].q[0]).to_upper() if on else "AT THE BAR"; line.text = ("%s. %s." % [things[at].q[1], things[at].q[4]]) if on else "Tap a pump or a bottle for a closer look."
	name_.position = Vector2(m + 18, s.y - 236); name_.size = Vector2(s.x * .6, 56); line.position = Vector2(m + 20, s.y - 178); line.size = Vector2(minf(s.x * .56, 620.0), 60)
	var pump: bool = on and things[at].kind == "pump"; var soft: bool = on and float(things[at].q[7]) <= 0.0; var nm := ["HALF", "PINT"] if pump else (["SMALL", "LARGE"] if soft or on and "wine" == things[at].q[8] else ["SINGLE", "DOUBLE"])
	for k in 2: var b := btns[k]; b.visible = on and not busy; b.t = nm[k] + "  " + (G.gbp(_money(k == 1)) if on else ""); b.off = on and not G.can_pay(_money(k == 1)); b.size = Vector2(230, 62); b.position = Vector2(m + 14 + k * 244, s.y - 84); b.queue_redraw()
	btns[2].t = "BACK" if on else "LEAVE"; btns[2].visible = not busy; btns[2].size = Vector2(170, 62); btns[2].position = Vector2(s.x - m - 184, s.y - 84); btns[2].queue_redraw()
	btns[3].visible = food and not on and not busy; btns[3].size = Vector2(250, 62); btns[3].position = Vector2(m + 14, s.y - 84); queue_redraw()
func _draw() -> void:
	var s := size; var m := UI.margin(); var y := s.y - 244.0
	draw_colored_polygon([Vector2(0, y), Vector2(m + 560, y), Vector2(m + 524, y + 142), Vector2(0, y + 142)], Color(.02, .035, .06, .82)); draw_line(Vector2(m + 560, y), Vector2(m + 524, y + 142), UI.BLUE, 4.0, true)
	if at >= 0: # how strong, how much of a gulp
		var st := float(things[at].q[7]); draw_string(UI.F_BOLD, Vector2(m + 20, y - 14), "NO ALCOHOL" if st <= 0.0 else ("STRONG" if st > 1.1 else "%s ON DRAUGHT" % things[at].q[1].to_upper() if things[at].kind == "pump" else "FROM THE SHELF"), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, UI.TEAL)
func _gui_input(e: InputEvent) -> void:
	if busy: return
	if e is InputEventMouseButton and e.button_index == 1:
		if e.pressed: drag = e.position.x; return
		var dx: float = e.position.x - drag
		if absf(dx) > 60.0 and at >= 0: _look(posmod(at + (-1 if dx > 0 else 1), things.size())); return
		var best := -1; var bd := 110.0
		for i in things.size(): var p: Vector3 = things[i].mid; if not w.cam.is_position_behind(p): var d: float = _on(p).distance_to(e.position); if d < bd: bd = d; best = i
		if best >= 0 and best != at: _look(best)
func _on(p: Vector3) -> Vector2: var v := w.cam.unproject_position(p); var vs := w.cam.get_viewport().get_visible_rect().size; return v * size / vs

## Poured where he can see it
func _order(full: bool) -> void:
	if busy or at < 0: return
	if not G.pay(_money(full)): Au.play("no"); return
	Au.play("till"); busy = true; _place(); var t: Dictionary = things[at]; var q: Array = t.q; var pump: bool = t.kind == "pump"; var big := pump or float(q[7]) <= 0.0; var h := (.145 if full else .100) if big else .085; var r := .040 if big else .036
	var spot: Vector3 = (Vector3(t.home.x, World.IN.y + 1.115, bar.z + .054) if pump else Vector3(clampf(t.home.x, bar.x - 1.6, bar.x + .1), World.IN.y + 1.115, bar.z + .10)); if not pump and absf(spot.x - (bar.x - .55)) < .3: spot.x = bar.x - .2
	var g := Node3D.new(); stage.add_child(g); g.global_position = spot; var mk := MK.new(); mk.cyl(Vector3(0, .004, 0), Vector3(0, h, 0), r * .82, r, 20, Color(.80, .90, .95), false); mk.cyl(Vector3.ZERO, Vector3(0, .006, 0), r * .82, r * .82, 20, Color(.86, .93, .96)); var glass := MeshInstance3D.new(); var gm := StandardMaterial3D.new(); gm.albedo_color = Color(.86, .95, 1.0, .13); gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; gm.cull_mode = BaseMaterial3D.CULL_DISABLED; gm.roughness = .08; gm.metallic_specular = .8; gm.render_priority = 1; glass.mesh = mk.commit(gm); g.add_child(glass)
	var fill := MeshInstance3D.new(); var fk := MK.new(); fk.kind = 3; fk.cyl(Vector3.ZERO, Vector3(0, 1, 0), r * .78, r * .93, 20, Color(q[5])); fill.mesh = fk.commit(Mats.toon(0.0)); fill.position.y = .007; fill.scale = Vector3(1, .001, 1); g.add_child(fill)
	var head := MeshInstance3D.new(); var hk := MK.new(); hk.kind = 3; hk.cyl(Vector3.ZERO, Vector3(0, .016, 0), r * .93, r * .955, 20, Color("fff3dc") if q[0] != "Black Tide" else Color("e2c69a")); head.mesh = hk.commit(Mats.toon(0.0)); head.visible = false; g.add_child(head)
	var jet := MeshInstance3D.new(); var jk := MK.new(); jk.kind = 3; jk.cyl(Vector3.ZERO, Vector3(0, -1, 0), .0045, .003, 8, Color(q[5]).lightened(.12)); jet.mesh = jk.commit(Mats.toon(0.0)); jet.visible = false; stage.add_child(jet)
	w.cam_over = [Transform3D(Basis(), spot + Vector3(.14, .20, .60)).looking_at(spot + Vector3(-.02, .045, 0)), 34.0]; if barman and is_instance_valid(barman): barman.play("serve", 1.0, true)
	var n: Node3D = t.n; var lip := spot + Vector3(0, .19, 0); var e := 0.0; var pour := 2.4 if pump else 1.3; var ice: bool = q[8] == "colag" or q[8] == "whisky"; var top := h * (.86 if big else .52)
	while e < pour + 1.5 and is_inside_tree():
		var d := get_process_delta_time(); var e0 := e; e += d; var lift := smoothstep(0.0, .55, e) * (1.0 - smoothstep(pour + .75, pour + 1.3, e)); var k := clampf((e - .7) / pour, 0.0, 1.0); var on := e > .7 and k < 1.0
		if pump: n.rotation.x = sin(clampf((e - .55) / (pour + .2), 0, 1) * PI * 3.0) ** 2 * .10 # three pulls
		else: n.rotation.z = -2.0 * smoothstep(.35, .7, e) * (1.0 - smoothstep(pour + .55, pour + .85, e)); lip = spot + Vector3(-.004, h + .055, 0); n.global_position = (t.home as Vector3).lerp(lip - n.basis * Vector3(0, t.tall, 0), lift) + Vector3(0, sin(lift * PI) * .05, 0)
		var lv := maxf(.001, k * top); fill.scale.y = lv; head.visible = pump and k > .08; head.position.y = .007 + lv; head.scale.y = .35 + k * (1.0 if q[1] != "Dry cider" else .1)
		jet.visible = on; if on: jet.global_position = lip; jet.scale = Vector3(1, maxf(.01, lip.y - (spot.y + .007 + lv)), 1)
		if e0 < .7 and e >= .7: Au.play("slide", 1.5, -12)
		if ice and e0 < .45 and e >= .45: Au.play("glass", 1.5, -12)
		await get_tree().process_frame
	if not is_inside_tree(): return
	n.global_position = t.home; n.rotation = Vector3.ZERO; jet.queue_free(); g.queue_free(); Au.play("glass", 1.1, -8); bought += 1
	var alc := float(q[7]) * (1.0 if full else .5) * (1.0 if pump else 1.1); G.s.units = float(G.s.get("units", 0.0)) + alc * 2.0
	w.acts.trade.have({h = 4 if big else 1, so = 9 if alc > 0 else 5, e = -4 if alc > 0 else 3}, q[0], q[8])
	visible = false; w.player.visible = was_vis; w.cam_over = null; await w.acts.trade.eat(q[8], q[0], 12); if not is_inside_tree(): return
	busy = false; w.player.visible = false; visible = true; UI.hud.visible = false; _look(-1); w.cam.global_transform = w.cam_over[0]
	if float(G.s.units) > 11.0: UI.toast("\"I think that'll do you for tonight, love.\"", UI.PAPER); done.emit("")
func _leave() -> void:
	w.cam_over = null; w.player.visible = was_vis
	if w.inside:
		w.inside.dark_peek = false
		for n in w.inside.find_children("Pump*", "Node3D", false, false): (n as Node3D).visible = true
	if barman and is_instance_valid(barman): barman.position = stood
	if is_instance_valid(stage): stage.queue_free()
	UI._close(self)
