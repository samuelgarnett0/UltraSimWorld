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
var running := false; var _rest := 0.0 # one tap on RUN keeps you running until you stop, so the thumb is free to look around

var radar: Radar
func _ready() -> void: add_child(Beacons.new()); radar = Radar.new(); add_child(radar); mouse_filter = Control.MOUSE_FILTER_IGNORE; G.money.connect(func(d, _x): cash_flash = 2.2; cash_d = (cash_d if cash_flash > 1.6 else 0.0) + d)

# ---- nothing stays on the screen that isn't needed this minute. Each piece slides in when it matters and leaves again
var show := {}; var until := {}; var was := {}; var tap_at := Vector2.INF; var press := {}
func peek(k: String, secs := 6.0) -> void: until[k] = maxf(until.get(k, 0.0), t + secs)
func _turned(k: String, v) -> bool: ## has this changed since last time? The first look never counts
	var ch: bool = was.has(k) and was[k] != v; was[k] = v; return ch
func up(k: String) -> float: var x: float = show.get(k, 0.0); return x * x * (3.0 - 2.0 * x)
func _needed(d: float) -> void:
	var w: Node = G.world; if w == null or not w.live: return
	var idle: bool = _rest > 3.2 and stick_id < 0 and look_id < 0 and mode == "foot" and w.inside == null
	if _turned("goal", G.s.track): peek("goal", 10.0); peek("clock", 5.0)
	if _turned("hour", int(G.h())): peek("clock", 5.0)
	if _turned("day", G.s.day): peek("clock", 7.0); peek("goal", 7.0)
	if _turned("in", w.inside != null): peek("clock", 6.0); peek("goal", 6.0); peek("street", 5.0)
	if w.inside == null and _turned("street", w.town.street_at(w.outside_pos())): peek("street", 4.0)
	if _turned("hp", int(G.s.hp)): peek("health", 6.0)
	for q in LOW: if _turned("low" + q[0], int(G.s.needs[q[0]] / 12.0)) and G.s.needs[q[0]] < 36.0: peek("n" + str(q[0]), 7.0)
	var on := {clock = idle, goal = idle, cash = cash_flash > 0.0 or (w.inside != null and w.in_key != "home" and w.burgle.is_empty()), stars = G.stars() > 0, stamina = G.s.stam < 99.0 and mode != "car", health = G.s.hp < 35.0, map = w.inside == null and (not Bills.flat_out() or G.s.flags.has("wpc")) and not Bills.saver(), street = false}
	for q in LOW: on["n" + str(q[0])] = G.s.needs[q[0]] < 15.0
	for k in on: var y: bool = on[k] or until.get(k, 0.0) > t; show[k] = move_toward(show.get(k, 0.0), 1.0 if y else 0.0, d * (4.6 if y else 2.6))
const LOW := [["hunger", "HUNGRY"], ["energy", "TIRED"], ["hygiene", "NEED A WASH"], ["social", "LONELY"]]
func reset() -> void: may = {}; running = false; press.clear(); tap_at = Vector2.INF; stick_id = -1; look_id = -1; btn_ids.clear(); held.clear(); hit.clear(); move = Vector2.ZERO; look = Vector2.ZERO
func xp_pop(k: String, a: int) -> void:
	for p in pops: if p.k == k and p.t < 1.0: p.a += a; p.t = 0.0; return
	pops.append({k = k, a = a, t = 0.0}); if pops.size() > 4: pops.pop_front()
func tip(s: String, secs := 5.0) -> void: hint = s; hint_t = secs

## How big a thumb-sized thing is on this screen: the same few millimetres whether the phone is open or shut.
var _k := 1.0
func fit() -> void:
	_k = 1.0; if not OS.has_feature("mobile"): return
	var per := 25.4 / maxf(120.0, DisplayServer.screen_get_dpi()) * DisplayServer.window_get_size().x / maxf(1.0, size.x); _k = clampf(.108 / per, .92, 1.30)
func top() -> Array: ## small ones along the top, in from the phone: what to do next, then the hood and the coat. Always to hand, never in the way
	var k := maxf(_k, 1.0); var x := size.x - UI.margin() - 24.0 - 25.0 - 27.0 * k; var o := [["missions", Vector2(x, 50), 20 * k, "list", ""]]
	if mode == "foot": o.append(["coat", Vector2(x - 48.0 * k, 50), 20 * k, "coat", ""]); if Coat.on(): o.append(["hood", Vector2(x - 96.0 * k, 50), 20 * k, "hood", ""])
	return o
var jammed := 0.0; var _jp := Vector3.INF; var free_t := 0.0
func _jam(d: float) -> void: ## pushing and going nowhere: offer a way out
	free_t -= d; var w: Node = G.world; if w == null or not w.live or w.busyact or w.blocked() or not w.player.visible: jammed = 0.0; return
	var pp: Vector3 = w.outside_pos() if not w.inside else w.player.global_position; var push := move.length() > .5 if mode == "foot" else held.has("gas") or held.has("brake")
	if not push or _jp == Vector3.INF or pp.distance_to(_jp) > .45: _jp = pp; jammed = 0.0; return
	jammed += d; if jammed > 2.2: free_t = 7.0
func buttons() -> Array: ## everything that can be pressed
	var o := _main() + top(); if free_t > 0.0: o.append(["free", Vector2(size.x * .5, size.y - 124.0), 27 * _k, "free", "I'M STUCK"])
	return o
func _main() -> Array: # [id, centre, radius, icon, name under it]
	var s := size; var m := UI.margin(); var k := _k; var r := Vector2(s.x - m + 4.0, s.y - 30.0); var o := []; var ph := ["phone", Vector2(s.x - m - 24, 50), 25, "phone", ""]; var w: Node = G.world
	if mode == "foot":
		if w and w.inside: return [ph, ["run", r + Vector2(-54, -56) * k, 46 * k, "run", "HURRY"], ["sneak", r + Vector2(-62, -160) * k, 38 * k, "sneak", "CROUCH"]] + _use(r + Vector2(-166, -60) * k)
		var pl: Player = w.player if w else null; var wall: Dictionary = pl.ahead if pl else {}; var hot: bool = w != null and w.live and w.fighting()
		o = [["run", r + Vector2(-60, -66) * k, 52 * k, "run", "RUN"], ["jump", r + Vector2(-66, -182) * k, 42 * k, "jump" if wall.is_empty() else "climb", "JUMP" if wall.is_empty() else ("CLIMB" if wall.top > 1.15 else "HOP OVER")], ["sneak", r + Vector2(-172, -158) * k, 40 * k, "sneak", "CROUCH"]]
		if hot or G.s.weapon != "" or (w and w.aim.on is Ped and not w.aim.on.cop): o.append(["attack", r + Vector2(-172, -54) * k, 43 * k, {"": "hit", "bat": "bat", "crowbar": "bar", "knife": "knife", "pistol": "gun"}.get(G.s.weapon, "hit"), {"pistol": "SHOOT", "": "HIT"}.get(G.s.weapon, "SWING")])
		if not hot: o.append_array(_use(r + Vector2(-284, -76) * k))
		if G.s.inv.has("balaclava") and not hot: o.append(["mask", r + Vector2(-280, -186) * k, 30 * k, "mask", "TAKE OFF" if Player.masked() else "COVER UP"])
		if G.s.weapon == "pistol": o.append(["aim", r + Vector2(-392, -76) * k, 36 * k, "sights", "LOWER" if w and w.player.sights else "AIM"])
		if hot: o.append(["dodge", r + Vector2(-272, -84) * k, 39 * k, "dodge", "DODGE"])
		if (hot or G.s.weapon != "") and _weapons().size() > 0: o.append(["swap", r + (Vector2(-268, -176) if hot else Vector2(-388, -62)) * k, 31 * k, "swap", "WEAPON"]); if G.s.weapon == "pistol": o[-1][1] = r + Vector2(-392, -166) * k
	elif mode == "car": o = [["gas", r + Vector2(-66, -76) * k, 60 * k, "gas", "GO"], ["brake", r + Vector2(-194, -58) * k, 48 * k, "brake", "BRAKE"], ["hand", r + Vector2(-176, -166) * k, 37 * k, "drift", "HANDBRAKE"], ["horn", r + Vector2(-62, -202) * k, 34 * k, "horn", "HORN"], ["exit", r + Vector2(-300, -46) * k, 36 * k, "exit", "GET OUT"]]
	elif mode == "bike": o = [["gas", r + Vector2(-66, -76) * k, 60 * k, "bike" if w.rides.kind != "scoot" else "gas", "PEDAL" if w.rides.kind != "scoot" else "GO"], ["brake", r + Vector2(-194, -58) * k, 46 * k, "brake", "BRAKE"], ["jump", r + Vector2(-176, -162) * k, 36 * k, "jump", "HOP"], ["horn", r + Vector2(-62, -202) * k, 34 * k, "bell", "BELL"], ["exit", r + Vector2(-298, -46) * k, 36 * k, "exit", "GET OFF"]] + ([["run", r + Vector2(-292, -140) * k, 36 * k, "run", "FLAT OUT"]] if w.rides.kind != "scoot" else [])
	o.append(ph); return o
func _use(at: Vector2) -> Array: ## the one button for people, doors and everything else. It is only there when there is something to use it on
	var w: World = G.world; if w == null or not w.live or (ctx.is_empty() and w.aim.hint == null and w.aim.on == null and not near_door): return []
	return [["use", at, 50 * _k, str(ctx[0].icon) if not ctx.is_empty() else ("talk" if w.aim.hint else "enter"), "INTERACT"]]
var near_door := false; var _nd := 0.0
func _weapons() -> Array: return ["bat", "crowbar", "knife", "pistol"].filter(func(w): return G.s.inv.has(w))

# ---- what you can do right here: the likeliest thing nearest your thumb, anything else stacked above it
const FRESH := .45 # one that has only just slid in under a thumb is not being pressed on purpose
const SWIPE := 13.0
var may := {} # a finger that is down on one of these, and might be pressing it
var born := {}; var tapped := ""; var tap_t := 0.0
func ctx_rect(i: int) -> Rect2:
	var k := _k; var big := i == 0; var c: Dictionary = ctx[i]; var h := (66.0 if big else 50.0) * k; var w := maxf(_w(UI.F_TITLE, str(c.label), int((29 if big else 22) * k)), _w(UI.F_BODY, str(c.get("sub", "")), int(16 * k))) + (h + 46.0 * k)
	var base := size.y - 30.0 - (118.0 if G.world and G.world.inside else 238.0) * k; var y := base - 66.0 * k - (0.0 if big else 8.0 * k + (i - 1) * 56.0 * k + 50.0 * k); return Rect2(size.x - UI.margin() - w, y, w, h)
func _ctx_draw() -> void:
	for i in ctx.size():
		var c: Dictionary = ctx[i]; var id := str(c.label); if not born.has(id): born[id] = t
		var r := ctx_rect(i); var u := clampf((t - float(born[id])) * 6.0 - i * .25, 0.0, 1.0); var e := 1.0 - pow(1.0 - u, 3) * (1.0 - 1.4 * u) ; var k := _k; var big := i == 0; r.position.x += (1.0 - e) * (r.size.x + 60.0)
		var hot := tapped == id and t - tap_t < .22; var cut := r.size.y * .30; var col: Color = c.get("col", UI.ACID); if col == UI.PAPER: col = UI.ACID
		var P := func(q: Rect2) -> PackedVector2Array: var z := q.size.y * .30; return PackedVector2Array([q.position + Vector2(z, 0), q.position + Vector2(q.size.x, 0), q.end - Vector2(z, 0), q.position + Vector2(0, q.size.y)])
		draw_colored_polygon(P.call(Rect2(r.position + Vector2(-5, 6) * k, r.size)), Color(col, .85) if big else Color(0, 0, 0, .35)); draw_colored_polygon(P.call(r), col if hot else Color(.012, .016, .024, .97))
		var ic := r.size.y; var tile := Rect2(r.end.x - ic - 6.0 * k, r.position.y, ic + 6.0 * k, r.size.y); draw_colored_polygon(P.call(tile), Color.BLACK if hot else col); Icons.put(self, c.get("icon", "enter"), tile.get_center(), ic * .36, col if hot else Color(.012, .016, .024))
		var fg := Color.BLACK if hot else UI.PAPER; var x := r.position.x + cut + 12.0 * k; var sub := str(c.get("sub", "")); var fs := int((29 if big else 22) * k)
		_text(UI.F_TITLE, Vector2(x, r.position.y + (r.size.y * (.50 if sub != "" else .5) + (fs * .36 if sub == "" else 3.0 * k))), id, fs, fg)
		if sub != "": _text(UI.F_BODY, Vector2(x, r.end.y - 10.0 * k), sub, int((16 if big else 13) * k), Color(fg, .82) if hot else (Color("9fdde6") if not c.get("bad", false) else Color("ff9aa0")))
	for id in born.keys(): if not ctx.any(func(c): return str(c.label) == id): born.erase(id)
func _spot(p: Vector3) -> Vector2: var w: Node = G.world; return w.cam.unproject_position(p) * (size / Vector2(w.get_viewport().get_visible_rect().size))
func _who() -> void: ## corners round whoever has been chosen with their name, and a ring over somebody near enough to choose
	var w: Node = G.world; var A: Aim = w.aim; if not w.cam: return
	if A.hint and A.ok(A.hint) and A.on == null and not A.car(A.hint) and not A.door(A.hint):
		var h3: Vector3 = A.hint.global_position + Vector3(0, 2.0, 0); if w.cam.is_position_behind(h3): return
		var c := _spot(h3); var r := 7.0 + sin(t * 4.0) * .9; draw_circle(c, r + 2.4, Color(0, 0, 0, .55), true, -1, true); draw_arc(c, r, 0, TAU, 28, UI.PAPER, 2.2, true); draw_circle(c, 2.6, UI.ACID, true, -1, true)
		if not G.s.flags.has("tapped") and hint_t <= 0.0 and fmod(t, 24.0) < .1: tip("Tap a person, a door or a car, then INTERACT", 5.0)
	if A.on == null or not A.ok(A.on): was.erase("aim"); return
	var q: Node3D = A.on; var isc: bool = A.car(q); var low: bool = q is Ped and q.state in ["down", "dead", "tumble"]; var top := q.global_position + Vector3(0, 1.45 if isc else (.5 if low else 1.84), 0); var ft := q.global_position + Vector3(0, .02, 0)
	if q is Aim.Spot: top = q.global_position - q.out * .9 + Vector3(0, 2.2, 0); ft = top - Vector3(0, 2.15, 0)
	if w.cam.is_position_behind(top) or w.cam.is_position_behind(ft): return
	if was.get("aim") != q: was.aim = q; was.aim_t = t
	var a := _spot(top); var b := _spot(ft); var tall := maxf(absf(b.y - a.y), 30.0); var wide := maxf(tall * ((.62 if q.public and q.wide else .27) if q is Aim.Spot else .21 if not isc else 1.0), 20.0); var cx := (a.x + b.x) * .5; var e := 1.0 - pow(1.0 - clampf((t - float(was.aim_t)) * 5.0, 0.0, 1.0), 3); var g := lerpf(26.0, 6.0, e) + sin(t * 4.0) * 1.2
	var R := Rect2(cx - wide - g, minf(a.y, b.y) - g, wide * 2.0 + g * 2.0, tall + g * 2.0); var L := clampf(tall * .16, 9.0, 24.0); var foe: bool = q is Ped and q.state == "fight"; var col := UI.CORAL if foe else UI.ACID
	for k in 4:
		var c := Vector2(R.position.x if k % 2 == 0 else R.end.x, R.position.y if k < 2 else R.end.y); var dx := Vector2(L if k % 2 == 0 else -L, 0); var dy := Vector2(0, L if k < 2 else -L); var pt := PackedVector2Array([c + dx, c, c + dy]); draw_polyline(pt, Color(0, 0, 0, .75), 6.0, true); draw_polyline(pt, col, 2.8, true)
	var tt: Array = A.title(q); var n1: String = (tt[0] as String).to_upper(); var w1 := _w(UI.F_TITLE, n1, 19); var w2 := _w(UI.F_BODY, tt[1], 15) if tt[1] != "" else 0.0; var W := maxf(w1, w2) + 30.0; var H := 28.0 + (19.0 if tt[1] != "" else 0.0); var P := Vector2(clampf(cx - W * .5, UI.margin(), size.x - UI.margin() - W), maxf(70.0, R.position.y - H - 8.0))
	UI.bar(self, Rect2(P, Vector2(W * e, H)), Color(.012, .016, .024, .92), 1, col)
	if e > .6:
		_text(UI.F_TITLE, P + Vector2(13, 21), n1, 19)
		if tt[1] != "": _text(UI.F_BODY, P + Vector2(13, 39), tt[1], 15, Color("9fdde6"))
func map_rect() -> Rect2: return Rect2(UI.margin() - 4, Radar.TOP, Radar.W, Radar.H)
var map_id := -1
## Money, the day and the time: one thin line, always there. It sits under the map, or at the top when there is no map
func _line() -> float:
	var y := lerpf(22.0, map_rect().end.y + 7.0, up("map")); var x := UI.margin(); var c := G.gbp(G.s.cash); var dt: Array = G.date(); var d := "%s %d %s" % [str(dt[2]).left(3).to_upper(), dt[0], str(dt[1]).left(3).to_upper()]; var k := G.clock(); var a := _w(UI.F_TITLE, c, 19); var b := _w(UI.F_BOLD, d, 16); var W := x + a + b + _w(UI.F_TITLE, k, 19) + 58.0
	UI.bar(self, Rect2(0, y, W, 28), Color(.01, .015, .025, .92), 1); var hot := cash_flash > 0.0; _text(UI.F_TITLE, Vector2(x + 2, y + 21), c, 19, (UI.ACID if cash_d >= 0 else UI.CORAL) if hot else UI.PAPER); draw_line(Vector2(x + a + 14, y + 7), Vector2(x + a + 10, y + 21), Color(UI.ACID, .8), 2.0, true); _text(UI.F_BOLD, Vector2(x + a + 22, y + 20), d, 16, Color("a9c6d4")); _text(UI.F_TITLE, Vector2(x + a + b + 32, y + 21), k, 19)
	if hot: var f := ("+" if cash_d > 0 else "") + G.gbp(cash_d); _otext(Vector2(W + 12, y + 21), f, UI.F_BOLD, 20, Color(UI.ACID if cash_d > 0 else UI.CORAL, minf(1, cash_flash)))
	return y + 28.0

func _input(e: InputEvent) -> void:
	if UI.depth > 0 or not UI.hud.visible: return
	if e is InputEventScreenTouch and e.index == Gamepad.FINGER: return
	if e is InputEventScreenTouch:
		if e.pressed:
			for i in ctx.size(): # nothing happens till the finger comes up again where it went down. If it moves off it was only turning the camera
				if ctx_rect(i).grow(4).has_point(e.position) and may.is_empty(): may = {id = e.index, k = str(ctx[i].label), at = e.position, t = t, ok = t - float(born.get(str(ctx[i].label), -9.0)) > FRESH}; return
			if show.get("map", 0.0) > .5 and map_rect().has_point(e.position): map_t = t; map_p = e.position; map_id = e.index; return
			for b in buttons(): if b[0] == "use" and may.is_empty() and e.position.distance_to(b[1]) < b[2] * 1.14: may = {id = e.index, k = "use", at = e.position, t = t, ok = true}; return
			for b in buttons(): if b[0] != "use" and e.position.distance_to(b[1]) < b[2] * 1.14:
				btn_ids[e.index] = b[0]; hit[b[0]] = true
				if b[0] != "run" or mode == "bike": held[b[0]] = true; return
				running = not running; held.erase("run"); if running: held.run = true
				return
			press[e.index] = [t, e.position]
			if e.position.x < size.x * .45 and stick_id < 0: stick_id = e.index; stick_o = e.position; stick_p = e.position
			elif look_id < 0: look_id = e.index
		else:
			if e.index == may.get("id", -99):
				var m := may; may = {}
				if m.ok and t - float(m.t) < .9:
					if m.k == "use": hit["use"] = true; return
					for i in ctx.size(): if str(ctx[i].label) == m.k: hit["ctx%d" % i] = true; tapped = m.k; tap_t = t; Au.play("tick"); return
				return
			if e.index == stick_id: stick_id = -1; move = Vector2.ZERO
			if e.index == map_id:
				if map_t >= 0 and t - map_t < .4 and e.position.distance_to(map_p) < 18: hit["map"] = true; Au.play("paper")
				map_id = -1; map_t = -1.0; return
			if press.has(e.index) and t - float(press[e.index][0]) < .26 and e.position.distance_to(press[e.index][1]) < 15.0: tap_at = e.position
			press.erase(e.index)
			if e.index == look_id: look_id = -1
			if btn_ids.has(e.index): var b = btn_ids[e.index]; btn_ids.erase(e.index); if b != "run" or mode == "bike": held.erase(b)
	elif e is InputEventScreenDrag:
		if e.index == may.get("id", -99): # not a press after all
			if e.position.distance_to(may.at) > SWIPE * _k: may = {}; if look_id < 0: look_id = e.index
			return
		if e.index == stick_id:
			stick_p = e.position; var d := stick_p - stick_o; if d.length() > 74: stick_o = stick_p - d.normalized() * 74
			move = (d / 66.0).limit_length(1.0); if move.length() < .14: move = Vector2.ZERO
		elif e.index == look_id or (btn_ids.has(e.index) and btn_ids[e.index] in ["attack", "gas", "run", "jump", "sneak"]): look += e.relative
	elif e is InputEventKey and not e.echo:
		var k := {KEY_SPACE: "jump", KEY_SHIFT: "run", KEY_CTRL: "sneak", KEY_F: "attack", KEY_Q: "dodge", KEY_E: "ctx0", KEY_R: "ctx1", KEY_TAB: "phone", KEY_X: "exit", KEY_W: "gas", KEY_S: "brake", KEY_M: "map"}
		if k.has(e.keycode): if e.pressed: held[k[e.keycode]] = true; hit[k[e.keycode]] = true
		if k.has(e.keycode) and not e.pressed: held.erase(k[e.keycode])
		var x := float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)); var y := float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W)); move = Vector2(x, y).limit_length(1)

func take(k: String) -> bool:
	if hit.has(k): hit.erase(k); return true
	return false
func _process(d: float) -> void:
	_nd -= d; if _nd <= 0.0 and G.world and G.world.live: _nd = .3; near_door = not G.world.aim.doors(5.0).is_empty()
	t += d; cash_flash = maxf(0, cash_flash - d); hint_t = maxf(0, hint_t - d)
	for p in pops: p.t += d
	pops = pops.filter(func(p): return p.t < 2.6)
	_rest = _rest + d if move.length() < .1 else 0.0
	if running and (_rest > .5 or mode != "foot"): running = false; held.erase("run")
	_needed(d); _jam(d)
	if map_id >= 0 and map_t >= 0 and t - map_t > .45: map_t = -1.0; radar.zoom()
	radar.tend(G.world, up("map"), mode, d)
	if int(t * 2.0) != int((t - d) * 2.0): fit()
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
	var tl := m; var blk := Color(0, 0, 0, .97); _goal(); _tag(); _who(); Flair.draw(self, _k); if G.world.player.sights: Flair.cross(self, _k)
	var base := _line(); var tx := ""; var w := 0.0; var e := 0.0; var off := 0.0; if G.settings.get("compass", false) and not G.world.inside: Radar.line(self, G.world, s)
	var g: Array = G.goal(G.s.track); e = up("goal")
	if not g.is_empty() and e > .01:
		var head := "WORK" if g[0] in ["shift1", "clockout"] or g[1] == "MONEY" else (Tales.full(Yarns.Y[g[0].substr(1)].who).to_upper() if g[1] == "TALE" else "NEXT"); var nm: String = str(g[2]) + (" (%s/hr)" % G.gbp(Career.rate()) if g[0] in ["shift1", "clockout"] and G.s.job.id != "" else "")
		w = _w(UI.F_BOLD, nm, 20); var room := minf(330.0, s.x * .25); var ln := PackedStringArray(); var cur := ""
		for wd in g[3].split(" "):
			if cur != "" and _w(UI.F_BODY, cur + " " + wd, 17) > room: ln.append(cur); cur = wd
			else: cur = (cur + " " + wd).strip_edges()
		ln.append(cur); var lw := 0.0; for l in ln: lw = maxf(lw, _w(UI.F_BODY, l, 17))
		off = (1.0 - e) * (tl + maxf(w, lw) + 90.0); var dn := base + 12.0 - 76.0; var o := Vector2(-off, dn); UI.bar(self, Rect2(o + Vector2(0, 76), Vector2(tl + _w(UI.F_BOLD, head, 16) + 18, 23)), blk, 1); _text(UI.F_BOLD, o + Vector2(tl, 93), head, 16, UI.ACID)
		UI.bar(self, Rect2(o + Vector2(0, 133), Vector2(tl + lw + 50, 14 + ln.size() * 21)), Color(.03, .04, .05, .60), 1, Color(0, 0, 0, 0), .22); UI.bar(self, Rect2(o + Vector2(0, 98), Vector2(tl + w + 22, 34)), blk, 1, UI.ACID); _text(UI.F_BOLD, o + Vector2(tl, 122), nm, 20)
		draw_rect(Rect2(o + Vector2(tl + 1, 146), Vector2(11, 11)), UI.PAPER, false, 1.4); for i in ln.size(): _text(UI.F_BODY, o + Vector2(tl + 21, 158 + i * 21), ln[i], 17)
	var mt: Dictionary = G.world.tales.meter if G.world.tales and not G.world.inside else {}
	if not mt.is_empty(): # following somebody, keeping low, running out of time
		var mw := 250.0; var mx := s.x * .5 - mw * .5; var hu: Color = UI.CORAL if mt.bad else Tales.GOLD; UI.bar(self, Rect2(mx, 20, mw, 50), blk, 1, hu); _text(UI.F_BOLD, Vector2(mx + 20, 41), mt.t, 17, hu if mt.bad and int(t * 5) % 2 == 0 else UI.PAPER)
		if mt.s != "": _text(UI.F_BOLD, Vector2(mx + mw - 18 - _w(UI.F_BOLD, mt.s, 17), 41), mt.s, 17, UI.PAPER)
		draw_rect(Rect2(mx + 18, 51, mw - 36, 7), Color(1, 1, 1, .16)); draw_rect(Rect2(mx + 18, 51, (mw - 36) * clampf(mt.v, 0, 1), 7), hu)
	# right-hand side: money in a shop or as it changes, police interest, and anything that is going wrong
	var tp := top(); var x: float = tp[-1][1].x - tp[-1][2] - 16.0; var ry := 26.0
	e = up("stars")
	if e > .01:
		var st := G.stars(); off = (1.0 - e) * 220.0; UI.bar(self, Rect2(x - 150 + off, ry, 158, 32), blk, -1)
		for i in 5: var on := i < st; var pulse := on and G.wanted - i < .5 and int(t * 5) % 2 == 0; _star5(Vector2(x - 5 * 27 + i * 27 + 14 + off, ry + 17), 11.5, on and not pulse, UI.CORAL if st > 2 and int(t * 3) % 2 == 0 else UI.ACID)
		ry += 40.0 * e
	e = up("health")
	if e > .01:
		off = (1.0 - e) * 240.0; var hc := UI.PAPER if G.s.hp > 40 else UI.CORAL; UI.bar(self, Rect2(x - 190 + off, ry, 198, 27), blk, -1); _text(UI.F_BOLD, Vector2(x - 172 + off, ry + 19.5), "HEALTH", 16, hc); draw_rect(Rect2(x - 104 + off, ry + 9, 100, 9), Color(1, 1, 1, .16)); draw_rect(Rect2(x - 104 + off, ry + 9, clampf(G.s.hp, 0, 100), 9), hc); ry += 33.0 * e
	for q in LOW:
		e = up("n" + str(q[0])); if e <= .01: continue
		var bad: bool = G.s.needs[q[0]] < 15.0; w = _w(UI.F_BOLD, q[1], 16); off = (1.0 - e) * (w + 90.0); UI.bar(self, Rect2(x - w - 24 + off, ry, w + 32, 26), blk, -1); _text(UI.F_BOLD, Vector2(x - w - 6 + off, ry + 19), q[1], 16, UI.CORAL if bad else UI.PAPER); ry += 32.0 * e
	_place_name()
	for i in pops.size(): # skill points
		var p: Dictionary = pops[i]; var a := clampf((2.6 - p.t) * 2, 0, 1); e = minf(1, p.t * 6); tx = "+%d %s" % [p.a, DB.SKILLS[p.k][0].to_upper()]; w = _w(UI.F_BOLD, tx, 18); var y := maxf(ry + 6.0, 96.0) + i * 31; UI.bar(self, Rect2(x - (w + 26) * e, y, w + 34, 26), Color(0, 0, 0, .9 * a), -1); draw_rect(Rect2(x - w * e - 8, y + 6, 3, 14), Color(Color(DB.SKILLS[p.k][2]), a)); _text(UI.F_BOLD, Vector2(x - w * e, y + 19.5), tx, 18, Color(UI.PAPER, a))
	if target_hp >= 0:
		var nw := maxf(92.0, _w(UI.F_BOLD, target_name, 18)); w = nw + 208.0; var bx := s.x * .5 - w * .5; var ty := 40.0 if G.settings.get("compass", false) and not G.world.inside else 0.0; UI.bar(self, Rect2(bx, 24 + ty, w, 30), blk, 1, UI.ACID); _text(UI.F_BOLD, Vector2(bx + 14, 45 + ty), target_name, 18); draw_rect(Rect2(bx + nw + 28, 34 + ty, 156, 9), Color(1, 1, 1, .16)); draw_rect(Rect2(bx + nw + 28, 34 + ty, 156 * clampf(target_hp, 0, 1), 9), UI.CORAL)
	if hint_t > 0:
		var hf := 21; w = _w(UI.F_BOLD, hint, hf)
		while w > s.x - 120.0 and hf > 13: hf -= 1; w = _w(UI.F_BOLD, hint, hf)
		var a := minf(1, hint_t); var hy := s.y * .25
		if UI.toast_box.get_child_count() > 0: hy = maxf(hy, UI.toast_box.position.y + UI.toast_box.size.y + 34.0) # under whatever else is being said
		UI.bar(self, Rect2((s.x - w) * .5 - 26, hy - 25, w + 60, 36), Color(0, 0, 0, .88 * a), 1, Color(UI.ACID, a)); _text(UI.F_BOLD, Vector2((s.x - w) * .5, hy), hint, hf, Color(UI.PAPER, a))
	# controls
	if stick_id >= 0: draw_circle(stick_o, 70, Color(0, 0, 0, .22)); draw_arc(stick_o, 70, 0, TAU, 48, Color(UI.PAPER, .55), 2.5, true); draw_circle(stick_o + (stick_p - stick_o).limit_length(62), 29, Color(0, 0, 0, .60)); draw_arc(stick_o + (stick_p - stick_o).limit_length(62), 29, 0, TAU, 36, UI.PAPER, 2.5, true)
	var keys := Gamepad.names(mode) if Gamepad.on else {}
	for b in buttons():
		var on: bool = held.has(b[0]) or (b[0] == "sneak" and G.world.player.sneaking) or (b[0] == "hood" and Coat.hood()) or b[0] == "coat" and Coat.on(); var r: float = b[2] * (.94 if on else 1.0); var c: Vector2 = b[1]; draw_circle(c, r, UI.ACID if on else Color(.012, .016, .024, .72), true, -1, true); draw_arc(c, r - 1.0, 0, TAU, 56, UI.PAPER if not on else Color.BLACK, 2.6, true); Icons.put(self, b[3], c - Vector2(0, r * .13), r * .56, Color(.012, .016, .024) if on else UI.PAPER)
		if b[0] == "run" and up("stamina") > .01: var sa := up("stamina"); draw_arc(c, r + 7.0, 0, TAU, 56, Color(0, 0, 0, .40 * sa), 6.0, true); draw_arc(c, r + 7.0, -PI * .5, -PI * .5 + TAU * clampf(G.s.stam / 100.0, 0.0, 1.0), 56, Color(UI.ACID if G.s.stam > 25 else UI.CORAL, sa), 4.0, true)
		if Gamepad.on and keys.has(b[0]): Gamepad.badge(self, c + Vector2(r * .74, -r * .74), keys[b[0]], 11.0 * _k)
		if b[4] == "": continue
		var fs := int(clampf(b[2] * .38, 14.0 * _k, 19.0 * _k)); var lw := _w(UI.F_TITLE, b[4], fs); var lr := Rect2(c.x - lw * .5 - 9.0, c.y + r - fs * .92, lw + 18.0, fs + 5.0); UI.bar(self, lr, Color(.012, .016, .024), 1, Color(0, 0, 0, 0), .22); _text(UI.F_TITLE, Vector2(c.x - lw * .5 - 1.0, lr.end.y - 4.5), b[4], fs, UI.ACID if on else UI.PAPER)
	_ctx_draw()
	if mode == "bike" and G.world.rides.cond() < .5: var cd: float = G.world.rides.cond(); var bw := 150.0; UI.bar(self, Rect2(s.x * .5 - bw * .5 - 12, s.y - 44, bw + 24, 26), blk, 1); _text(UI.F_BOLD, Vector2(s.x * .5 - bw * .5, s.y - 25), "BIKE", 15, UI.PAPER); draw_rect(Rect2(s.x * .5 - bw * .5 + 42, s.y - 35, bw - 42, 8), Color(1, 1, 1, .16)); draw_rect(Rect2(s.x * .5 - bw * .5 + 42, s.y - 35, (bw - 42) * cd, 8), UI.CORAL if cd < .25 else UI.ACID)
	if mode == "car" and G.world.player.car: var mph := "%d" % int(absf(G.world.player.car.speed) * 2.6); w = _w(UI.F_TITLE, mph, 46); UI.bar(self, Rect2(s.x * .5 - 74, s.y - 74, 168, 50), blk, 1, UI.ACID); _text(UI.F_TITLE, Vector2(s.x * .5 + 16 - w, s.y - 33), mph, 46); _text(UI.F_BOLD, Vector2(s.x * .5 + 24, s.y - 34), "MPH", 19, UI.ACID); var fl := Motors.fuel(G.world, G.world.player.car); draw_rect(Rect2(s.x * .5 - 58, s.y - 30, 120, 3), Color(1, 1, 1, .22)); draw_rect(Rect2(s.x * .5 - 58, s.y - 30, 120 * fl, 3), UI.CORAL if fl < .15 else UI.PAPER)

func _glyph(k: String, c: Vector2, r: float, col: Color) -> void: TownMap.icon(self, k, c, r, col, Color(0, 0, 0, 0), false)
func _otext(p: Vector2, tx: String, f: Font, sz: int, c: Color, o := 7) -> void: draw_string_outline(f, p, tx, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, o, Color(UI.INK, c.a)); draw_string(f, p, tx, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, c)

func _goal() -> void: ## gold diamond over the goal, cyan pin over your own marker. The one the route leads to is shown at the edge when it is behind you
	var w: Node = G.world; if w.inside or not w.cam or w.blocked(): return
	var g: Vector3 = w.goal_mark(); var o: Vector3 = w.own_mark(); var tg: bool = w.to_goal() or o == Vector3.INF
	if o != Vector3.INF: _mark3(w, o, false, not tg)
	if g != Vector3.INF: _mark3(w, g, true, tg)
func _mark3(w: Node, wp: Vector3, gold: bool, lead: bool) -> void:
	var me: Vector3 = w.outside_pos(); var d := me.distance_to(wp); if d < 14.0: return
	var at3 := wp + Vector3(0, 2.6 + minf(d * .02, 2.0), 0); var l: Vector3 = w.cam.global_transform.affine_inverse() * at3; var p: Vector2 = w.cam.unproject_position(at3) * (size / Vector2(w.get_viewport().get_visible_rect().size)); var m := 74.0 + UI.margin(); var box := Rect2(m, 200, size.x - m * 2, size.y - 500)
	if l.z > -.5: p = Vector2(size.x - m if l.x > 0 else m, size.y * .5)
	p = p.clamp(box.position, box.end); var r := (8.5 + sin(t * 3.0) * .8) * (1.0 if lead else .8)
	if gold: Gps.diamond(self, p, r)
	else: TownMap.pin(self, p, r * .95, UI.INK, UI.ACID)
	if not lead: return
	var tx := "%d m" % int(d) if d < 1000 else "%.1f km" % (d / 1000.0); var tw := _w(UI.F_TITLE, tx, 15); var b := Rect2(p.x - tw * .5 - 7, p.y + r + 8, tw + 14, 21); draw_rect(b, Color(.02, .025, .03, .78)); _text(UI.F_TITLE, Vector2(b.position.x + 7, b.position.y + 16), tx, 15)

func _tag() -> void: ## name tag over the nearest door
	var w: Node = G.world; if w.inside or mode != "foot" or not w.cam or w.aim.on is Aim.Spot: return
	var best := ""; var bd := 9.0
	for id in w.town.places: var d: float = w.town.places[id].pos.distance_to(w.player.global_position); if d < bd and w.town.places[id].kind != "sight": bd = d; best = id
	if best == "": return
	var pl: Dictionary = w.town.places[best]; var wp: Vector3 = pl.pos + Vector3(0, 2.2, 0) - pl.out * .6; if w.cam.is_position_behind(wp) or ctx.any(func(c): return c.get("place", "") == best): return
	var p: Vector2 = w.cam.unproject_position(wp) * (size / Vector2(w.get_viewport().get_visible_rect().size)); var a := smoothstep(9.0, 7.4, bd); var nm: String = pl.name.to_upper(); var act: String = w.hours(best) if Interior.has(best) else ("Your place" if best == "flat" and G.s.home < 0 else "")
	if p.x < 330.0 + UI.margin() or p.x > size.x - 330.0 - UI.margin() or p.y < 90.0 or p.y > size.y - 60.0: return
	var w1 := _w(UI.F_TITLE, nm, 18) + 22; var w2 := _w(UI.F_BODY, act, 17) + 28; var W := maxf(w1, w2 if act != "" else 0.0) + 28; var r := Rect2(p.x - W * .5, p.y - 26, W, 54 if act != "" else 32); r.position.x = clampf(r.position.x, UI.margin(), size.x - W - UI.margin())
	var sb := StyleBoxFlat.new(); sb.bg_color = Color(.02, .025, .03, .76 * a); sb.set_corner_radius_all(6); draw_style_box(sb, r); var c := r.position + Vector2((W - w1) * .5 + 6, 17); draw_colored_polygon(PackedVector2Array([c + Vector2(0, -7), c + Vector2(7, 0), c + Vector2(0, 7), c + Vector2(-7, 0)]), Color("4fb4e6", a)); _text(UI.F_TITLE, c + Vector2(14, 6.4), nm, 18, Color(UI.PAPER, a))
	if act != "": var q := r.position + Vector2((W - w2) * .5 + 9, 38); draw_arc(q, 7.5, 0, TAU, 24, Color("9fdde6", a), 1.6, true); draw_line(q, q + Vector2(0, -4.6), Color("9fdde6", a), 1.6, true); draw_line(q, q + Vector2(3.4, 0), Color("9fdde6", a), 1.6, true); _text(UI.F_BODY, q + Vector2(15, 6), act, 17, Color("9fdde6" if w.open_now(best) else "ff9aa0", a))

func _place_name() -> void: ## the street, as you turn into it: beside the money line for a moment
	var e := up("street"); if e <= .01: return
	var w: Node = G.world; var nm: String = (w.town.street_at(w.outside_pos()) if not w.inside else str(w.in_place.get("name", "Flat 2B"))).to_upper().replace("STREET", "ST."); var lw := _w(UI.F_TITLE, nm, 21); var y := size.y - 58.0; var x := (e - 1.0) * (lw + UI.margin() + 60.0)
	UI.bar(self, Rect2(x, y, UI.margin() + lw + 26, 32), Color(.01, .015, .025, .92), 1, UI.ACID); _text(UI.F_TITLE, Vector2(UI.margin() + x + 2, y + 24), nm, 21)
