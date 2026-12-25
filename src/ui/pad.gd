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

func _ready() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE; G.money.connect(func(d, _x): cash_flash = 2.2; cash_d = (cash_d if cash_flash > 1.6 else 0.0) + d)
func reset() -> void: stick_id = -1; look_id = -1; btn_ids.clear(); held.clear(); hit.clear(); move = Vector2.ZERO; look = Vector2.ZERO
func xp_pop(k: String, a: int) -> void:
	for p in pops: if p.k == k and p.t < 1.0: p.a += a; p.t = 0.0; return
	pops.append({k = k, a = a, t = 0.0}); if pops.size() > 4: pops.pop_front()
func tip(s: String, secs := 5.0) -> void: hint = s; hint_t = secs

func buttons() -> Array: # [id, centre, radius, label, colour]
	var s := size; var m := UI.margin(); var r := Vector2(s.x - m, s.y - 24); var o := []
	if mode == "foot":
		o = [["attack", r + Vector2(-74, -78), 58, _weapon_label(), UI.CORAL], ["dodge", r + Vector2(-196, -44), 40, "DODGE", UI.NAVY], ["run", r + Vector2(-64, -206), 42, "RUN", UI.TEAL if held.has("run") else UI.NAVY], ["sneak", r + Vector2(-178, -146), 38, "SNEAK", UI.ACID if G.world and G.world.player.sneaking else UI.NAVY], ["jump", r + Vector2(-296, -36), 34, "JUMP", UI.NAVY]]
		if G.world and G.world.inside: o = [["phone", Vector2(s.x - m - 34, 56), 36, "PHONE", UI.PAPER]]; return o
		if G.s.inv.size() > 0 and _weapons().size() > 0: o.append(["swap", r + Vector2(-166, -236), 32, "SWAP", UI.NAVY])
	elif mode == "car": o = [["gas", r + Vector2(-70, -96), 64, "GO", UI.TEAL], ["brake", r + Vector2(-208, -62), 52, "STOP", UI.CORAL], ["hand", r + Vector2(-190, -186), 38, "DRIFT", UI.NAVY], ["horn", r + Vector2(-64, -232), 34, "HONK", UI.NAVY], ["exit", r + Vector2(-300, -44), 36, "OUT", UI.ACID]]
	o.append(["phone", Vector2(s.x - m - 34, 56), 36, "PHONE", UI.PAPER]); return o
func _weapons() -> Array: return ["bat", "crowbar", "knife", "pistol"].filter(func(w): return G.s.inv.has(w))
func _weapon_label() -> String: return {"": "HIT", "bat": "BAT", "crowbar": "BAR", "knife": "KNIFE", "pistol": "FIRE"}.get(G.s.weapon, "HIT")
func ctx_rect(i: int) -> Rect2: var s := size; var w := 330.0; return Rect2(s.x * .5 - w * .5 + i * 12, s.y - 78 - i * 58, w, 50)
func map_rect() -> Rect2: return Rect2(UI.margin(), 18, 172, 172)

func _input(e: InputEvent) -> void:
	if UI.depth > 0 or not UI.hud.visible: return
	if e is InputEventScreenTouch:
		if e.pressed:
			for i in ctx.size(): if ctx_rect(i).grow(6).has_point(e.position): hit["ctx%d" % i] = true; Au.play("tick"); return
			if map_rect().has_point(e.position): hit["map"] = true; return
			for b in buttons(): if e.position.distance_to(b[1]) < b[2] * 1.18: btn_ids[e.index] = b[0]; held[b[0]] = true; hit[b[0]] = true; return
			if e.position.x < size.x * .45 and stick_id < 0: stick_id = e.index; stick_o = e.position; stick_p = e.position
			elif look_id < 0: look_id = e.index
		else:
			if e.index == stick_id: stick_id = -1; move = Vector2.ZERO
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

func _draw() -> void:
	var s := size; var m := UI.margin(); if not G.world or not G.world.live: return
	_minimap()
	# clock and money
	var x := m + 190; var dt: Array = G.date(); UI.slab(self, Rect2(x, 20, 196, 46), UI.INK, 10, UI.CORAL, Vector2(-5, 4)); draw_string(UI.F_TITLE, Vector2(x + 22, 55), G.clock(), HORIZONTAL_ALIGNMENT_LEFT, -1, 33, UI.PAPER); draw_string(UI.F_BOLD, Vector2(x + 110, 41), dt[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, UI.ACID); draw_string(UI.F_BODY, Vector2(x + 110, 59), "%d %s" % [dt[0], dt[1]], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, UI.PAPER)
	draw_string_outline(UI.F_TITLE, Vector2(x + 8, 104), G.gbp(G.s.cash), HORIZONTAL_ALIGNMENT_LEFT, -1, 32, 9, UI.INK); draw_string(UI.F_TITLE, Vector2(x + 8, 104), G.gbp(G.s.cash), HORIZONTAL_ALIGNMENT_LEFT, -1, 32, UI.PAPER)
	var cw := UI.F_TITLE.get_string_size(G.gbp(G.s.cash), HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x
	if G.s.dirty > 0: _otext(Vector2(x + 8, 132), G.gbp(G.s.dirty) + " dirty", UI.F_BOLD, 21, Color("ff9ecb"))
	if cash_flash > 0: _otext(Vector2(x + 20 + cw, 102), ("+" if cash_d > 0 else "") + G.gbp(cash_d), UI.F_BOLD, 24, Color(UI.TEAL if cash_d > 0 else UI.CORAL, minf(1, cash_flash)))
	# needs
	var ny := 206.0; var nn := [["hunger", "FED"], ["energy", "ENERGY"], ["hygiene", "CLEAN"], ["fun", "FUN"], ["social", "SOCIAL"]]
	for i in 5:
		var v: float = G.s.needs[nn[i][0]]; var y := ny + i * 17; var c := UI.TEAL if v > 45 else (UI.ACID if v > 20 else UI.CORAL); var pulse := 1.0 if v > 20 else .55 + .45 * sin(t * 6)
		draw_rect(Rect2(m + 58, y, 100, 8), Color(UI.INK, .75)); draw_rect(Rect2(m + 58, y, v, 8), Color(c, pulse)); _otext(Vector2(m + 2, y + 9), nn[i][1], UI.F_BOLD, 14, UI.PAPER, 5)
	# health + stamina
	draw_colored_polygon(PackedVector2Array([Vector2(m + 4, 191), Vector2(m + 172, 191), Vector2(m + 168, 200), Vector2(m, 200)]), UI.INK); draw_colored_polygon(PackedVector2Array([Vector2(m + 4, 192), Vector2(m + 4 + 166 * G.s.hp / 100.0, 192), Vector2(m + 1 + 166 * G.s.hp / 100.0, 196), Vector2(m + 2, 196)]), UI.CORAL); draw_rect(Rect2(m + 2, 197, 166 * G.s.stam / 100.0, 2.5), UI.ACID)
	# wanted
	var st := G.stars()
	if st > 0:
		for i in 5: var on := i < st; var bl := 1.0 if G.wanted - i > .5 or not on else .5 + .5 * sin(t * 9); UI.star(self, Vector2(s.x - m - 110 - (4 - i) * 38, 46), 19, UI.INK, .1); UI.star(self, Vector2(s.x - m - 110 - (4 - i) * 38, 46), 14, Color(UI.CORAL if int(t * 4) % 2 else Color("3f7bff"), bl) if on else Color(UI.PAPER, .18), .1)
	# tracked goal
	var g: Array = G.goal(G.s.track)
	if not g.is_empty() and st == 0:
		var gx := s.x - m - 96; var w := maxf(UI.F_TITLE.get_string_size(g[2].to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x, 90) + 40; UI.slab(self, Rect2(gx - w, 24, w, 34), UI.ACID, 8, Color(UI.INK, .8), Vector2(4, 4)); draw_string(UI.F_TITLE, Vector2(gx - w + 20, 50), g[2].to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UI.INK)
		var ls: Vector2 = UI.F_BODY.get_multiline_string_size(g[3], HORIZONTAL_ALIGNMENT_RIGHT, 330, 18); draw_multiline_string_outline(UI.F_BODY, Vector2(gx - 336, 82), g[3], HORIZONTAL_ALIGNMENT_RIGHT, 330, 18, 3, 6, UI.INK); draw_multiline_string(UI.F_BODY, Vector2(gx - 336, 82), g[3], HORIZONTAL_ALIGNMENT_RIGHT, 330, 18, 3, UI.PAPER)
	for i in pops.size(): # xp pops
		var p: Dictionary = pops[i]; var a := clampf((2.6 - p.t) * 2, 0, 1); var c := Color(DB.SKILLS[p.k][2]); var y := 150 + i * 30 - minf(p.t, .2) * 40; var tx := "+%d %s" % [p.a, DB.SKILLS[p.k][0]]; var w := UI.F_BOLD.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x; _otext(Vector2(s.x - m - w - 6, y), tx, UI.F_BOLD, 23, Color(c, a), 8)
	if target_hp >= 0:
		var w := 320.0; var tx := s.x * .5 - w * .5; UI.slab(self, Rect2(tx, 30, w, 16), UI.INK, 6); UI.slab(self, Rect2(tx + 2, 32, (w - 4) * clampf(target_hp, 0, 1), 11), UI.CORAL, 5); _otext(Vector2(tx + 6, 26), target_name, UI.F_TITLE, 22, UI.PAPER)
	if hint_t > 0: var hw := UI.F_BOLD.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x; _otext(Vector2((s.x - hw) * .5, s.y * .27), hint, UI.F_BOLD, 24, Color(UI.PAPER, minf(1, hint_t)), 9)
	# controls
	if stick_id >= 0: draw_arc(stick_o, 70, 0, TAU, 36, Color(UI.PAPER, .35), 4); draw_circle(stick_o + (stick_p - stick_o).limit_length(66), 30, Color(UI.PAPER, .55))
	else: var c := Vector2(m + 104, s.y - 116); draw_arc(c, 62, 0, TAU, 36, Color(UI.PAPER, .20), 4); draw_circle(c, 24, Color(UI.PAPER, .20))
	for b in buttons():
		var on: bool = held.has(b[0]); var r: float = b[2] * (.92 if on else 1.0); var c: Vector2 = b[1]; var p := PackedVector2Array(); var sh := PackedVector2Array(); var n := 6
		for i in n: var a := TAU * i / n + .18; var v := Vector2(cos(a), sin(a)) * r; p.append(c + v); sh.append(c + v + Vector2(4, 5))
		draw_colored_polygon(sh, Color(0, 0, 0, .35)); draw_colored_polygon(p, Color(b[4], .95 if on else .74)); p.append(p[0]); draw_polyline(p, Color(UI.PAPER, .8), 2.5, true)
		var fs := int(r * (.50 if b[3].length() < 5 else .40)); var w := UI.F_TITLE.get_string_size(b[3], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x; draw_string(UI.F_TITLE, c + Vector2(-w * .5, fs * .38), b[3], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.INK if b[4] in [UI.PAPER, UI.ACID, UI.TEAL] else UI.PAPER)
	for i in ctx.size():
		var r := ctx_rect(i); var c: Color = ctx[i].get("col", UI.PAPER); UI.slab(self, r, c, 14, Color(UI.INK, .85), Vector2(6, 6)); var fs := 26; var tx: String = ctx[i].label
		while UI.F_TITLE.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x - 50: fs -= 1
		var w := UI.F_TITLE.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x; draw_string(UI.F_TITLE, r.position + Vector2((r.size.x - w) * .5, 36), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.INK if c != UI.CORAL else UI.PAPER)
	if mode == "car" and G.world.player.car: var mph := int(absf(G.world.player.car.speed) * 2.6); var tx := "%d" % mph; UI.ransom(self, tx, Vector2(s.x * .5 - 40, s.y - 30), 56, 1); _otext(Vector2(s.x * .5 + 48, s.y - 34), "MPH", UI.F_TITLE, 24, UI.PAPER)

func _otext(p: Vector2, tx: String, f: Font, sz: int, c: Color, o := 7) -> void: draw_string_outline(f, p, tx, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, o, Color(UI.INK, c.a)); draw_string(f, p, tx, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, c)

func _minimap() -> void:
	var w: Node = G.world; var r := map_rect(); var c := r.get_center(); var pp: Vector3 = w.outside_pos(); var yaw: float = w.cam_yaw; var k := .78 if mode == "foot" else .52
	var hexa := PackedVector2Array([Vector2(r.position.x + 10, r.position.y), Vector2(r.end.x, r.position.y + 6), Vector2(r.end.x - 8, r.end.y - 4), Vector2(r.position.x, r.end.y)])
	var sh := PackedVector2Array(); for v in hexa: sh.append(v + Vector2(5, 6))
	draw_colored_polygon(sh, UI.CORAL); draw_colored_polygon(hexa, UI.INK)
	var f := func(x: float, z: float) -> Vector2: return c + (Vector2(x - pp.x, z - pp.z) * k).rotated(yaw)
	for i in w.town.nodes.size():
		var a: Vector3 = w.town.nodes[i]
		for j in w.town.adj[i]:
			if j < i: continue
			var b: Vector3 = w.town.nodes[j]; if minf(a.distance_to(pp), b.distance_to(pp)) > 190: continue
			var q := Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([f.call(a.x, a.z), f.call(b.x, b.z)]), hexa)
			for l in q: if l.size() >= 2: draw_polyline(l, Color("4a5590"), 7 * k + 2)
	var dot := func(p: Vector3, col: Color, sz: float, clampit := false, st := false) -> void:
		var q: Vector2 = f.call(p.x, p.z); if clampit: q = c + (q - c).limit_length(76)
		if (q - c).length() < 80:
			if st: UI.star(self, q, sz, col)
			else: draw_circle(q, sz, col)
	for id in w.town.places: var pl: Dictionary = w.town.places[id]; if pl.kind not in ["storage", "haulage", "sight", "station"]: dot.call(pl.pos, Color(UI.PAPER, .75), 2.6)
	for id in G.s.props: var b: Dictionary = w.town.buildings[int(id)]; dot.call(b.door, UI.TEAL, 4)
	for cc in w.pcars: if cc.visible: dot.call(cc.global_position, Color("3f7bff"), 5)
	for p in w.cops: if p.visible: dot.call(p.global_position, Color("3f7bff"), 3.5)
	var wp: Vector3 = w.waypoint(); if wp != Vector3.INF: dot.call(wp, UI.ACID, 9, true, true)
	var h: float = w.player_yaw() - yaw; var ar := PackedVector2Array()
	for v in [Vector2(0, -9), Vector2(6, 7), Vector2(0, 3), Vector2(-6, 7)]: ar.append(c + v.rotated(-h))
	draw_colored_polygon(ar, UI.PAPER)
