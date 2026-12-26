class_name Pad
extends Control
## HUD and touch controls. Left thumb: floating stick. Right side: look, plus slanted action buttons.

var move := Vector2.ZERO
var look := Vector2.ZERO
var held := {}
var hit := {}
var stick_id := -1; var stick_o := Vector2.ZERO; var stick_p := Vector2.ZERO
var look_id := -1
var btn_ids := {}
var ctx := []            # context actions: [{label, col}]
var mode := "foot"
var t := 0.0
var pops := []           # xp pops
var cash_flash := 0.0; var last_cash := 0.0; var cash_d := 0.0
var target_hp := -1.0; var target_name := ""
var hint := ""; var hint_t := 0.0
var boss := 0.0
var map_t := -1.0; var map_p := Vector2.ZERO
var label3 := {}          # name tag floating over a place: {pos, name, act}
var _sm := 0.0

func _ready() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE; G.money.connect(func(d, _x): cash_flash = 2.2; cash_d = (cash_d if cash_flash > 1.6 else 0.0) + d)
func reset() -> void: stick_id = -1; look_id = -1; btn_ids.clear(); held.clear(); hit.clear(); move = Vector2.ZERO; look = Vector2.ZERO
func xp_pop(k: String, a: int) -> void:
	for p in pops: if p.k == k and p.t < 1.0: p.a += a; p.t = 0.0; return
	pops.append({k = k, a = a, t = 0.0}); if pops.size() > 4: pops.pop_front()
func tip(s: String, secs := 5.0) -> void: hint = s; hint_t = secs

func buttons() -> Array: # [id, centre, radius, icon, colour when lit]
	var s := size; var m := UI.margin(); var r := Vector2(s.x - m, s.y - 26); var o := []; var ph := ["phone", Vector2(s.x - m - 26, 262), 25, "phone", UI.ACID]
	if mode == "foot":
		if G.world and G.world.inside: return [ph]
		o = [["attack", r + Vector2(-52, -226), 46, {"": "fist", "bat": "bat", "crowbar": "bat", "knife": "blade", "pistol": "gun"}.get(G.s.weapon, "fist"), UI.CORAL], ["run", r + Vector2(-158, -206), 36, "run", UI.ACID], ["dodge", r + Vector2(-134, -290), 32, "dodge", UI.ACID], ["jump", r + Vector2(-50, -324), 32, "jump", UI.ACID], ["sneak", r + Vector2(-244, -196), 30, "sneak", UI.ACID]]
		if _weapons().size() > 0: o.append(["swap", r + Vector2(-216, -276), 26, "swap", UI.ACID])
	elif mode == "car": o = [["gas", r + Vector2(-62, -100), 60, "gas", UI.ACID], ["brake", r + Vector2(-192, -66), 48, "brake", UI.CORAL], ["hand", r + Vector2(-184, -180), 36, "hand", UI.ACID], ["horn", r + Vector2(-60, -226), 32, "horn", UI.ACID], ["exit", r + Vector2(-282, -48), 34, "exit", UI.ACID]]
	o.append(ph); return o
func _weapons() -> Array: return ["bat", "crowbar", "knife", "pistol"].filter(func(w): return G.s.inv.has(w))
func ctx_text(i: int) -> String: return str(ctx[i].label)
func ctx_rect(i: int) -> Rect2: ## action list, bottom right, first action on top
	var n := ctx.size(); var h := 36.0; var w := UI.F_TITLE.get_string_size(ctx_text(i), HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 62.0; var x := size.x - UI.margin() - maxf(190.0, _ctx_w()); return Rect2(x, size.y - 26 - (n - i) * 44.0, w, h)
func _ctx_w() -> float:
	var w := 0.0
	for c in ctx: w = maxf(w, UI.F_TITLE.get_string_size(str(c.label), HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 62.0)
	return w
func map_rect() -> Rect2: var d := 184.0; return Rect2(UI.margin() - 4, size.y - d - 20, d, d)

func _input(e: InputEvent) -> void:
	if UI.depth > 0 or not UI.hud.visible: return
	if e is InputEventScreenTouch:
		if e.pressed:
			for i in ctx.size(): if ctx_rect(i).grow(5).has_point(e.position): hit["ctx%d" % i] = true; Au.play("tick"); return
			if map_rect().get_center().distance_to(e.position) < 92: map_t = t; map_p = e.position
			for b in buttons(): if e.position.distance_to(b[1]) < b[2] * 1.18: btn_ids[e.index] = b[0]; held[b[0]] = true; hit[b[0]] = true; return
			if e.position.x < size.x * .45 and stick_id < 0: stick_id = e.index; stick_o = e.position; stick_p = e.position
			elif look_id < 0: look_id = e.index
		else:
			if e.index == stick_id: stick_id = -1; move = Vector2.ZERO
			if map_t >= 0 and t - map_t < .3 and e.position.distance_to(map_p) < 14: hit["map"] = true; Au.play("tick")
			map_t = -1.0
			if e.index == look_id: look_id = -1
			if btn_ids.has(e.index): var b = btn_ids[e.index]; btn_ids.erase(e.index); held.erase(b)
	elif e is InputEventScreenDrag:
		if e.index == stick_id:
			stick_p = e.position; var d := stick_p - stick_o; if d.length() > 74: stick_o = stick_p - d.normalized() * 74
			move = (d / 66.0).limit_length(1.0); if move.length() < .14: move = Vector2.ZERO
		elif e.index == look_id or (btn_ids.has(e.index) and btn_ids[e.index] in ["attack", "gas"]): look += e.relative
	elif e is InputEventKey and not e.echo:
		var k := {KEY_SPACE: "jump", KEY_SHIFT: "run", KEY_CTRL: "sneak", KEY_F: "attack", KEY_Q: "dodge", KEY_E: "ctx0", KEY_R: "ctx1", KEY_TAB: "phone", KEY_X: "exit", KEY_W: "gas", KEY_S: "brake", KEY_M: "map"}
		if k.has(e.keycode): if e.pressed: held[k[e.keycode]] = true; hit[k[e.keycode]] = true
		if k.has(e.keycode) and not e.pressed: held.erase(k[e.keycode])
		var x := float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)); var y := float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W)); move = Vector2(x, y).limit_length(1)

func take(k: String) -> bool:
	if hit.has(k): hit.erase(k); return true
	return false
func _process(d: float) -> void:
	t += d; cash_flash = maxf(0, cash_flash - d); hint_t = maxf(0, hint_t - d)
	for p in pops: p.t += d
	pops = pops.filter(func(p): return p.t < 2.6)
	if UI.hud.visible: queue_redraw()

func _w(f: Font, tx: String, z: int) -> float: return f.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
func _text(f: Font, p: Vector2, tx: String, z: int, c := UI.PAPER) -> void: draw_string(f, p, tx, HORIZONTAL_ALIGNMENT_LEFT, -1, z, c)
func _star5(c: Vector2, r: float, on: bool, col: Color) -> void:
	var p := PackedVector2Array()
	for i in 11: var a := -PI / 2 + PI * i / 5.0; p.append(c + Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * .42))
	if on: draw_colored_polygon(p.slice(0, 10), col)
	draw_polyline(p, col if on else UI.PAPER, 1.0, true)

func _draw() -> void:
	var s := size; var m := UI.margin(); if not G.world or not G.world.live: return
	var tl := m; var blk := Color(0, 0, 0, .97); _goal(); _tag()
	# date and time
	var dt: Array = G.date(); var tx := "%s %d %s | %s" % [dt[2], dt[0], dt[1], G.clock()]; var w := _w(UI.F_TITLE, tx, 27); UI.bar(self, Rect2(0, 24, tl + w + 22, 40), blk, 1, UI.ACID); _text(UI.F_TITLE, Vector2(tl, 54), tx, 27)
	# current job
	var g: Array = G.goal(G.s.track)
	if not g.is_empty():
		var head := "CURRENT JOB:" if g[0] in ["shift1", "clockout"] or g[1] == "MONEY" else "CURRENT GOAL:"; var nm: String = str(g[2]) + (" (%s/hr)" % G.gbp(DB.CAREERS[G.s.job.id].ranks[G.s.job.rank][1]) if g[0] in ["shift1", "clockout"] and G.s.job.id != "" else "")
		UI.bar(self, Rect2(0, 80, tl + _w(UI.F_BOLD, head, 17) + 18, 24), blk, 1); _text(UI.F_BOLD, Vector2(tl, 98), head, 17, UI.ACID); w = _w(UI.F_BOLD, nm, 20); var room := minf(330.0, s.x * .30); var ln := PackedStringArray(); var cur := ""
		for wd in g[3].split(" "): 
			if cur != "" and _w(UI.F_BODY, cur + " " + wd, 17) > room: ln.append(cur); cur = wd
			else: cur = (cur + " " + wd).strip_edges()
		ln.append(cur); var lw := 0.0; for l in ln: lw = maxf(lw, _w(UI.F_BODY, l, 17))
		var pr := Rect2(0, 133, tl + lw + 50, 14 + ln.size() * 21); UI.bar(self, pr, Color(.03, .04, .05, .60), 1, Color(0, 0, 0, 0), .22); UI.bar(self, Rect2(0, 98, tl + w + 22, 34), blk, 1, UI.ACID); _text(UI.F_BOLD, Vector2(tl, 122), nm, 20)
		draw_rect(Rect2(tl + 1, 146, 11, 11), UI.PAPER, false, 1.4); for i in ln.size(): _text(UI.F_BODY, Vector2(tl + 21, 158 + i * 21), ln[i], 17)
	# cash, notoriety, stamina
	var x := s.x - m; var c1 := "CASH: "; var c2 := G.gbp(G.s.cash); var w2 := _w(UI.F_TITLE, c2, 27); w = _w(UI.F_TITLE, c1, 27) + w2; UI.bar(self, Rect2(x - w - 30, 24, s.x - x + w + 30, 40), blk, -1); _text(UI.F_TITLE, Vector2(x - w, 54), c1, 27); _text(UI.F_TITLE, Vector2(x - w2, 54), c2, 27, UI.ACID)
	if cash_flash > 0: var f := ("+" if cash_d > 0 else "") + G.gbp(cash_d); _otext(Vector2(x - w - 44 - _w(UI.F_BOLD, f, 22), 52), f, UI.F_BOLD, 22, Color(UI.ACID if cash_d > 0 else UI.CORAL, minf(1, cash_flash)))
	var st := G.stars(); var nl := "NOTORIETY: "; w = _w(UI.F_BOLD, nl, 20) + 5 * 26 + 4; UI.bar(self, Rect2(x - w - 24, 72, s.x - x + w + 24, 30), blk, -1); _text(UI.F_BOLD, Vector2(x - w, 94), nl, 20)
	for i in 5: var on := i < st; var pulse := on and G.wanted - i < .5 and int(t * 5) % 2 == 0; _star5(Vector2(x - 5 * 26 + i * 26 + 12, 88), 11.5, on and not pulse, UI.CORAL if st > 2 and int(t * 3) % 2 == 0 else UI.ACID)
	var ry := 110.0; var rows := [["STAMINA: %d%%" % int(G.s.stam), UI.PAPER]]
	if G.s.hp < 99.5: rows.append(["HEALTH: %d%%" % int(G.s.hp), UI.PAPER if G.s.hp > 40 else UI.CORAL])
	for q in [["hunger", "FED"], ["energy", "ENERGY"], ["hygiene", "CLEAN"], ["fun", "FUN"], ["social", "SOCIAL"]]: var v: float = G.s.needs[q[0]]; if v < 36: rows.append(["%s: %d%%" % [q[1], int(v)], UI.ACID if v > 18 else UI.CORAL])
	if G.s.dirty > 0: rows.append(["DIRTY CASH: " + G.gbp(G.s.dirty), UI.PAPER])
	for q in rows: w = _w(UI.F_BOLD, q[0], 17); UI.bar(self, Rect2(x - w - 20, ry, s.x - x + w + 20, 25), blk, -1); _text(UI.F_BOLD, Vector2(x - w, ry + 18.5), q[0], 17, q[1]); ry += 30
	_minimap()
	for i in pops.size(): # skill points
		var p: Dictionary = pops[i]; var a := clampf((2.6 - p.t) * 2, 0, 1); var e := minf(1, p.t * 6); tx = "+%d %s" % [p.a, DB.SKILLS[p.k][0].to_upper()]; w = _w(UI.F_BOLD, tx, 18); var y := 224.0 + (i + maxi(0, rows.size() - 2)) * 31; UI.bar(self, Rect2(x - (w + 26) * e, y, w + 26 + m, 26), Color(0, 0, 0, .9 * a), -1); draw_rect(Rect2(x - w * e - 8, y + 6, 3, 14), Color(Color(DB.SKILLS[p.k][2]), a)); _text(UI.F_BOLD, Vector2(x - w * e, y + 19.5), tx, 18, Color(UI.PAPER, a))
	if target_hp >= 0:
		w = 300.0; var bx := s.x * .5 - w * .5; UI.bar(self, Rect2(bx, 24, w, 30), blk, 1, UI.ACID); _text(UI.F_BOLD, Vector2(bx + 14, 45), target_name, 18); draw_rect(Rect2(bx + 120, 34, 156, 9), Color(1, 1, 1, .16)); draw_rect(Rect2(bx + 120, 34, 156 * clampf(target_hp, 0, 1), 9), UI.CORAL)
	if hint_t > 0: w = _w(UI.F_BOLD, hint, 21); var a := minf(1, hint_t); UI.bar(self, Rect2((s.x - w) * .5 - 26, s.y * .25 - 25, w + 60, 36), Color(0, 0, 0, .88 * a), 1, Color(UI.ACID, a)); _text(UI.F_BOLD, Vector2((s.x - w) * .5, s.y * .25), hint, 21, Color(UI.PAPER, a))
	# controls
	if stick_id >= 0: draw_circle(stick_o, 70, Color(0, 0, 0, .22)); draw_arc(stick_o, 70, 0, TAU, 48, Color(UI.PAPER, .55), 2.5, true); draw_circle(stick_o + (stick_p - stick_o).limit_length(62), 29, Color(0, 0, 0, .60)); draw_arc(stick_o + (stick_p - stick_o).limit_length(62), 29, 0, TAU, 36, UI.PAPER, 2.5, true)
	for b in buttons():
		var on: bool = held.has(b[0]) or (b[0] == "sneak" and G.world.player.sneaking); var r: float = b[2] * (.93 if on else 1.0); draw_circle(b[1], r, Color(b[4], .92) if on else Color(0, 0, 0, .58), true, -1, true); draw_arc(b[1], r, 0, TAU, 48, UI.PAPER, 2.2, true); _glyph(b[3], b[1], r * .78, UI.INK if on else UI.PAPER)
	for i in ctx.size(): # the action list: A, X, Y, B
		var r := ctx_rect(i); var col: Color = UI.RING[mini(i, 3)]; draw_rect(r, blk); var c := r.position + Vector2(24, r.size.y * .5); draw_arc(c, 11.5, 0, TAU, 32, col, 2.0, true); var l: String = ["A", "X", "Y", "B"][mini(i, 3)]; _text(UI.F_BOLD, c + Vector2(-_w(UI.F_BOLD, l, 16) * .5, 5.8), l, 16, col); _text(UI.F_TITLE, r.position + Vector2(45, 25.5), ctx_text(i), 22)
	if mode == "car" and G.world.player.car: var mph := "%d" % int(absf(G.world.player.car.speed) * 2.6); w = _w(UI.F_TITLE, mph, 46); UI.bar(self, Rect2(s.x * .5 - 74, s.y - 74, 168, 50), blk, 1, UI.ACID); _text(UI.F_TITLE, Vector2(s.x * .5 + 16 - w, s.y - 33), mph, 46); _text(UI.F_BOLD, Vector2(s.x * .5 + 24, s.y - 34), "MPH", 19, UI.ACID)

func _glyph(k: String, c: Vector2, r: float, col: Color) -> void: TownMap.icon(self, k, c, r, col, Color(0, 0, 0, 0), false)
func _otext(p: Vector2, tx: String, f: Font, sz: int, c: Color, o := 7) -> void: draw_string_outline(f, p, tx, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, o, Color(UI.INK, c.a)); draw_string(f, p, tx, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, c)

func _goal() -> void: ## cyan diamond floating over wherever you are headed
	var w: Node = G.world; var wp: Vector3 = w.waypoint(); if wp == Vector3.INF or w.inside or not w.cam or w.blocked(): return
	var me: Vector3 = w.outside_pos(); var d := me.distance_to(wp); if d < 14.0: return
	var at3 := wp + Vector3(0, 2.6 + minf(d * .02, 2.0), 0); var l: Vector3 = w.cam.global_transform.affine_inverse() * at3; var p: Vector2 = w.cam.unproject_position(at3) * (size / Vector2(w.get_viewport().get_visible_rect().size)); var m := 74.0 + UI.margin()
	if l.z > -.5: p = Vector2(size.x - m if l.x > 0 else m, size.y * .5)
	p = p.clamp(Vector2(m, 200), size - Vector2(m, 300)); var r := 8.5 + sin(t * 3.0) * .8; var q := func(k: float) -> PackedVector2Array: return PackedVector2Array([p + Vector2(0, -k * 1.25), p + Vector2(k, 0), p + Vector2(0, k * 1.25), p + Vector2(-k, 0)])
	draw_colored_polygon(q.call(r + 3.0), Color(0, 0, 0, .85)); draw_colored_polygon(q.call(r), UI.ACID); draw_colored_polygon(q.call(r * .42), Color.WHITE)
	var tx := "%d m" % int(d) if d < 1000 else "%.1f km" % (d / 1000.0); var tw := _w(UI.F_TITLE, tx, 15); var b := Rect2(p.x - tw * .5 - 7, p.y + r + 8, tw + 14, 21); draw_rect(b, Color(.02, .025, .03, .78)); _text(UI.F_TITLE, Vector2(b.position.x + 7, b.position.y + 16), tx, 15)

func _tag() -> void: ## name tag over the nearest door
	var w: Node = G.world; if w.inside or mode != "foot" or not w.cam: return
	var best := ""; var bd := 15.0
	for id in w.town.places: var d: float = w.town.places[id].pos.distance_to(w.player.global_position); if d < bd and w.town.places[id].kind != "sight": bd = d; best = id
	if best == "": return
	var pl: Dictionary = w.town.places[best]; var wp: Vector3 = pl.pos + Vector3(0, 2.2, 0) - pl.out * .6; if w.cam.is_position_behind(wp): return
	var p: Vector2 = w.cam.unproject_position(wp) * (size / Vector2(w.get_viewport().get_visible_rect().size)); var a := smoothstep(15.0, 12.0, bd); var nm: String = pl.name.to_upper(); var act := ("Go in" if w.open_now(best) or best == "flat" else "Shut till %d:00" % (World.HOURS[best][0] % 24)) if Interior.has(best) or best == "flat" else ""
	if best == "costless" and w.open_now(best): act = "Resume Shift / Clock Out" if w.on_shift() else "Start shift / Shop"; nm = "WEYMOUTH SUPERMARKET"
	var w1 := _w(UI.F_TITLE, nm, 18) + 22; var w2 := _w(UI.F_BODY, act, 17) + 28; var W := maxf(w1, w2 if act != "" else 0.0) + 28; var r := Rect2(p.x - W * .5, p.y - 26, W, 54 if act != "" else 32); r.position.x = clampf(r.position.x, UI.margin(), size.x - W - UI.margin())
	var sb := StyleBoxFlat.new(); sb.bg_color = Color(.02, .025, .03, .76 * a); sb.set_corner_radius_all(6); draw_style_box(sb, r); var c := r.position + Vector2((W - w1) * .5 + 6, 17); draw_colored_polygon(PackedVector2Array([c + Vector2(0, -7), c + Vector2(7, 0), c + Vector2(0, 7), c + Vector2(-7, 0)]), Color("4fb4e6", a)); _text(UI.F_TITLE, c + Vector2(14, 6.4), nm, 18, Color(UI.PAPER, a))
	if act != "": var q := r.position + Vector2((W - w2) * .5 + 9, 38); draw_arc(q, 8.5, 0, TAU, 24, Color(UI.RING[0], a), 1.6, true); _text(UI.F_BOLD, q + Vector2(-4.2, 4.4), "A", 12, Color(UI.RING[0], a)); _text(UI.F_BODY, q + Vector2(17, 6), act, 17, Color(UI.PAPER, a))

func _minimap() -> void:
	var w: Node = G.world; var mr := map_rect(); var c := mr.get_center(); var R := mr.size.x * .5; var pp: Vector3 = w.outside_pos(); var yaw: float = w.cam_yaw; var k := .66 if mode == "foot" else .46 # screen px per metre
	# place name
	var nm: String = "WEYMOUTH - " + (w.town.street_at(pp) if not w.inside else str(w.in_place.get("name", "FLAT 2B"))).to_upper().replace("STREET", "ST."); var lw := _w(UI.F_TITLE, nm, 19); UI.bar(self, Rect2(c.x, mr.end.y - 32, R + lw + 22, 29), Color(0, 0, 0, .97), 1); _text(UI.F_TITLE, Vector2(c.x + R + 2, mr.end.y - 11), nm, 19)
	if not TownMap.tex: TownMap.make(w.town)
	draw_circle(c, R + 1, Color.BLACK, true, -1, true); draw_circle(c, R - 2.5, Color.WHITE, true, -1, true); draw_circle(c, R - 8, Color.BLACK, true, -1, true); var r := R - 10.0
	var pts := PackedVector2Array(); var uvs := PackedVector2Array(); var u0 := TownMap.uv(pp)
	for i in 48: var a := TAU * i / 48.0; var v := Vector2(cos(a), sin(a)); pts.append(c + v * r); uvs.append(u0 + (v * r / k).rotated(-yaw) / TownMap.R.size)
	draw_colored_polygon(pts, Color.WHITE, uvs, TownMap.tex)
	var f := func(p: Vector3) -> Vector2: return c + (Vector2(p.x - pp.x, p.z - pp.z) * k).rotated(yaw)
	var near := []; var shown := [c]
	for id in w.town.places: if TownMap.KIND.has(id): near.append([w.town.places[id].pos.distance_squared_to(pp), id])
	near.sort_custom(func(x, y): return x[0] < y[0])
	for e in near: # nearest first, and never on top of each other
		var q: Vector2 = f.call(w.town.places[e[1]].pos); if (q - c).length() > r - 8: continue
		if shown.any(func(o): return o.distance_to(q) < 19.0): continue
		shown.append(q); TownMap.icon(self, TownMap.KIND[e[1]], q, 7.6)
	for id in G.s.props: var b: Dictionary = w.town.buildings[int(id)]; var q: Vector2 = f.call(b.door); if (q - c).length() < r - 6: TownMap.icon(self, "home", q, 6.5, Color.WHITE, UI.BLUE)
	for q in w.pcars + w.cops: if q.visible: var v: Vector2 = f.call(q.global_position); if (v - c).length() < r - 4: draw_circle(v, 5, Color.WHITE); draw_circle(v, 3.8, Color("2f6fe0") if int(t * 4) % 2 else UI.CORAL)
	var wp: Vector3 = w.waypoint(); if wp != Vector3.INF: var q: Vector2 = f.call(wp); q = c + (q - c).limit_length(r - 6); TownMap.pin(self, q, 7.5)
	var h: float = w.player_yaw() - yaw; var ar := PackedVector2Array(); for v in [Vector2(0, -13), Vector2(9.5, 10), Vector2(0, 5), Vector2(-9.5, 10)]: ar.append(c + v.rotated(-h))
	draw_colored_polygon(ar, Color.WHITE); ar.append(ar[0]); draw_polyline(ar, Color.BLACK, 2.2, true)
	var n := c + Vector2(0, -R + 1).rotated(yaw); draw_circle(n, 11.5, Color.BLACK, true, -1, true); _text(UI.F_TITLE, n + Vector2(-5.4, 6), "N", 16)
