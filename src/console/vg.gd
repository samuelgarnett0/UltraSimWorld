class_name Vg
extends Control
## What every video game shares: its own 3D stage at whatever sharpness the phone likes, a thumb stick, round buttons that can be held or dragged to aim,
## a controller doing the same jobs, pausing, and a tidy way out.   var r := await Vg.boot(game, options)
signal done(r: Dictionary)
static var on: Vg # the one being played
static var cur: Vg # the same, but still set while it is paused
static func playing() -> bool: return is_instance_valid(cur) and not cur is Rigs
var w: World; var o := {}; var vp: SubViewport; var shown: TextureRect; var cam: Camera3D; var sun: DirectionalLight3D; var env: Environment; var hud: Control; var t := 0.0; var paused := false; var over := false; var speed := 1.0; var R := RandomNumberGenerator.new()
var btn := [] # {id, p, r, tx, icon, col, cd 0 to 1, n count, off, aim}
var held := {} # id -> [finger, where it went down, where it is now, since]
var stick := Vector2.ZERO; var look := Vector2.ZERO; var _sid := -1; var _so := Vector2.ZERO; var _sp := Vector2.ZERO; var _lid := -1; var float_look := false
var pads := {} # controller button -> id. "lt"/"rt" for the triggers
var joy := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]; var joyed := false; var feed_at := Vector2(-1, 30.0); var feed := [] # lines that slide in: [text, colour, age]
var big := ""; var big_c := Color.WHITE; var big_t := 0.0; var big_sub := ""
var zones := []; var zi := 0; var modal := false # things drawn this frame that can be pressed: [where, what to do]. modal: nothing else can be
var levels := false # it has a difficulty to change
var rival := {} # who is on the other end, for ranked play

static func boot(g: Vg, opt := {}) -> Dictionary:
	g.o = opt; g.w = G.world; on = g; cur = g; g.set_meta("covers", true); g.mouse_filter = Control.MOUSE_FILTER_STOP; UI._open(g); g.size = UI.size(); g._stage(); g.build(); g.lay(); g._fit(); g.resized.connect(g._fit)
	Au.play("ok"); var r: Dictionary = await g.done; on = null; cur = null; if not g.headless(): await UI.close_wipe(.25)
	UI._close(g); Toys.drop(); if not g.headless(): UI.open_wipe(.25)
	return r
# ---- how hard they are. Easy unless you say so; your own side is always worth having
const EASE := ["EASY", "NORMAL", "HARD"]
static func lvl() -> int: return clampi(int(G.settings.get("vgease", 0)), 0, 2)
func kind(l: Array) -> float: return 1.0 if o.get("auto", false) else float(l[lvl()]) ## easy, normal, hard. Nothing changes when the machine plays itself
func foes_at(s: float) -> float: return clampf(s * kind([.5, .8, 1.0]), 0.0, 1.0)
func mates_at(s: float) -> float: return s if o.get("auto", false) else clampf(maxf(s + .30, [.90, .75, .62][lvl()]), 0.0, 1.0)
func eased() -> void: pass ## it has just been changed
func headless() -> bool: return DisplayServer.get_name() == "headless"
# ------------------------------------------------------------ what each game fills in
func build() -> void: pass
func lay() -> void: pass ## put the buttons where they go for this size of screen
func tick(_d: float) -> void: pass
func down(_id: String) -> void: pass
func up(_id: String, _drag: Vector2, _secs: float) -> void: pass ## let go. drag: how far off the button the thumb went, 1 = all the way out
func tapped(_p: Vector2) -> void: pass
func about(_id: String) -> Dictionary: return {} ## what a button does, for anybody who holds it down: {n name, t what it does, l [[words, value], ...]}
const READ := .38
func reading(id: String) -> bool: return held.has(id) and t - float(held[id][3]) > READ and pull(id).length() <= .22 ## held still, not aimed
func paint(_c: Control) -> void: pass
func back() -> void: pass ## B, or a tap on BACK
func pauses() -> Array: return []  ## anything extra for the pause menu: [[words, what to call], ...]
func quit_() -> void: finish({quit = true})
func hum(v: float) -> void: if not headless(): Au.lend("crowd", v) ## people watching, 0 to 1
func finish(r: Dictionary) -> void:
	if over: return
	hum(0.0); over = true; done.emit(r)
# ------------------------------------------------------------ noises
var _ears := []; var _tune: AudioStreamPlayer
func snd(n: String, p := 1.0, v := 0.0) -> void: ## one of the games' own noises, a few at a time
	if headless(): return
	if not ResourceLoader.exists("res://assets/games/s/%s.ogg" % n): Au.play(n, p, v); return # out on real grass: the world's own noises
	var a: AudioStreamPlayer = null; for q in _ears: if not q.playing: a = q; break
	if a == null:
		if _ears.size() >= 12: return
		a = AudioStreamPlayer.new(); add_child(a); _ears.append(a)
	a.stream = load("res://assets/games/s/%s.ogg" % n); a.pitch_scale = maxf(.1, p * R.randf_range(.96, 1.04)); a.volume_db = v - 3.0; a.bus = "Sfx" if AudioServer.get_bus_index("Sfx") >= 0 else "Master"; a.play()
const ROUND := {barricade = 14.829} # where a tune that came with an intro goes back to
func tune(n: String, v := -14.0) -> void:
	var f := "res://assets/games/s/%s.%s" % [n, "ogg" if ROUND.has(n) else "mp3"]; if headless() or not ResourceLoader.exists(f): return
	if _tune == null: _tune = AudioStreamPlayer.new(); add_child(_tune)
	var s: AudioStream = load(f); s.set("loop", true); s.set("loop_offset", ROUND.get(n, 0.0)); _tune.stream = s; _tune.volume_db = v; _tune.bus = "Music" if AudioServer.get_bus_index("Music") >= 0 else "Master"; _tune.play()
# ------------------------------------------------------------ the stage
func sharp() -> float: return clampf((1500.0 if G.settings.quality > 0 else 1080.0) / maxf(size.x, 1.0), .4, 1.0)
func _stage() -> void:
	R.randomize(); vp = SubViewport.new(); vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_2X if G.settings.quality > 0 else Viewport.MSAA_DISABLED; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.size = Vector2i(64, 64); add_child(vp)
	cam = Camera3D.new(); cam.near = .05; cam.far = 260.0; vp.add_child(cam); env = Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("8fc4e8"); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("aeb8d6"); env.ambient_light_energy = .75; env.tonemap_mode = Environment.TONE_MAPPER_LINEAR; cam.environment = env; cam.current = true
	sun = DirectionalLight3D.new(); sun.light_color = Color("fff1d8"); sun.light_energy = 1.05; sun.rotation_degrees = Vector3(-52, 34, 0); vp.add_child(sun); sun.shadow_enabled = G.settings.quality > 0; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sun.directional_shadow_max_distance = 60.0
	shown = TextureRect.new(); shown.texture = vp.get_texture(); shown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; shown.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(shown); shown.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud = Control.new(); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(hud); hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); hud.draw.connect(func(): _hud())
func _fit() -> void: vp.size = Vector2i(size * sharp()); btn.clear(); lay()
func K() -> float: return clampf(minf(size.y / 720.0, size.x / 1000.0), .7, 1.5) ## thumbs are the same size on every screen
func b(id: String, from: Vector2, r: float, tx := "", icon := "", col := Color("e8edf2"), aim := false) -> void: ## from: measured in from the bottom right corner
	btn.append({id = id, p = size - Vector2(UI.margin() * .6, 0) - from * K(), r = r * K(), tx = tx, icon = icon, col = col, cd = 0.0, n = -1, off = false, aim = aim})
func bt(id: String) -> Dictionary:
	for q in btn: if q.id == id: return q
	return {}
func at(v: Vector3) -> Vector2: return cam.unproject_position(v) * size / Vector2(vp.size)
func seen(v: Vector3) -> bool: return not cam.is_position_behind(v)
func ray(p: Vector2, y := 0.0) -> Vector3: var q := p * Vector2(vp.size) / size; var a := cam.project_ray_origin(q); var d := cam.project_ray_normal(q); return a + d * ((y - a.y) / d.y) if absf(d.y) > .0001 else a
# ------------------------------------------------------------ thumbs
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouse: accept_event(); return # touches only: the mouse is turned into one
func _input(e: InputEvent) -> void:
	if over or on != self: return
	if e is InputEventJoypadButton or e is InputEventJoypadMotion: _joy(e); get_viewport().set_input_as_handled(); return
	if paused: return
	if e is InputEventScreenTouch:
		joyed = false; get_viewport().set_input_as_handled(); if e.pressed: _press(e.index, e.position)
		else: _lift(e.index, e.position)
	elif e is InputEventScreenDrag:
		get_viewport().set_input_as_handled(); _drag(e.index, e.position, e.relative)
func _press(i: int, p: Vector2) -> void:
	if p.distance_to(_pz()) < 34.0 * K(): pause(); return
	for z in range(zones.size() - 1, -1, -1): if (zones[z][0] as Rect2).has_point(p): zi = z; _hit(zones[z]); return
	if modal: return
	for q in btn: if not q.off and p.distance_to(q.p) < q.r * 1.16: held[q.id] = [i, p, p, t]; down(q.id); return
	if p.x < size.x * .45 and _sid < 0 and p.y > size.y * .22: _sid = i; _so = p; _sp = p; return
	if float_look and _lid < 0: _lid = i; _lp = p; _lt = t; return
	tapped(p)
var _lp := Vector2.ZERO; var _lt := 0.0
func _drag(i: int, p: Vector2, r: Vector2) -> void:
	if i == _sid:
		_sp = p; var d := p - _so; var m := 70.0 * K()
		if d.length() > m: _so = p - d.normalized() * m
		stick = ((_sp - _so) / m).limit_length(1.0); return
	if i == _lid: look += r; return
	for k in held:
		if held[k][0] == i:
			held[k][2] = p
			if float_look and k in ["fire", "ads"]: look += r
func _lift(i: int, p: Vector2) -> void:
	if i == _sid: _sid = -1; stick = Vector2.ZERO
	if i == _lid: _lid = -1; if t - _lt < .22 and p.distance_to(_lp) < 14.0: tapped(p)
	for k in held.keys(): if held[k][0] == i: var h: Array = held[k]; held.erase(k); up(k, ((p - (h[1] as Vector2)) / (90.0 * K())).limit_length(1.0), t - float(h[3]))
func pull(id: String) -> Vector2: ## while held: how far the thumb (or the right stick) has gone
	if not held.has(id): return Vector2.ZERO
	if held[id][0] < 0: return Vector2(joy[2], joy[3]).limit_length(1.0) if Vector2(joy[2], joy[3]).length() > .2 else Vector2.ZERO
	return (((held[id][2] as Vector2) - (held[id][1] as Vector2)) / (90.0 * K())).limit_length(1.0)
func _joy(e: InputEvent) -> void:
	if e is InputEventJoypadMotion:
		if e.axis > 5: return
		var was: float = joy[e.axis]; joy[e.axis] = e.axis_value; if absf(e.axis_value) > .3: joyed = true
		if modal:
			if e.axis < 2 and absf(e.axis_value) > .6 and absf(was) <= .6: _hop(Vector2(signf(e.axis_value), 0) if e.axis == 0 else Vector2(0, signf(e.axis_value)))
			return
		if e.axis < 2: var v := Vector2(joy[0], joy[1]); stick = Vector2.ZERO if v.length() < .16 else v.limit_length(1.0)
		if e.axis > 3 and (e.axis_value > .45) != (was > .45): _jb("lt" if e.axis == 4 else "rt", e.axis_value > .45)
		return
	joyed = true
	if e.button_index == JOY_BUTTON_START:
		if e.pressed: pause()
	elif paused: return
	elif modal:
		if not e.pressed: return
		match e.button_index:
			JOY_BUTTON_DPAD_UP: _hop(Vector2.UP)
			JOY_BUTTON_DPAD_DOWN: _hop(Vector2.DOWN)
			JOY_BUTTON_DPAD_LEFT: _hop(Vector2.LEFT)
			JOY_BUTTON_DPAD_RIGHT: _hop(Vector2.RIGHT)
			JOY_BUTTON_A: if zi >= 0 and zi < zones.size(): _hit(zones[zi])
			JOY_BUTTON_B: back()
	else: _jb(e.button_index, e.pressed)
func _hop(d: Vector2) -> void: ## the nearest thing that way
	if zones.is_empty(): return
	zi = clampi(zi, 0, zones.size() - 1); var a: Vector2 = (zones[zi][0] as Rect2).get_center(); var bst := -1; var bs := 1e9
	for i in zones.size():
		if i == zi: continue
		var v: Vector2 = (zones[i][0] as Rect2).get_center() - a; var f := v.dot(d)
		if f < 6.0: continue
		var s := f + absf(v.dot(d.orthogonal())) * 2.4
		if s < bs: bs = s; bst = i
	if bst >= 0: zi = bst; Au.play("tick", 0.0, -8.0)
func _hit(z: Array) -> void: Au.play("ok", 0.0, -6.0); (z[1] as Callable).call()
func _jb(k, on_: bool) -> void:
	if paused or not pads.has(k): return
	var id: String = pads[k]
	if on_:
		var q := bt(id)
		if q.is_empty() or not q.off: held[id] = [-1, Vector2.ZERO, Vector2.ZERO, t]; down(id)
	elif held.has(id): var d := pull(id); var s: float = held[id][3]; held.erase(id); up(id, d, t - s)
# ------------------------------------------------------------ time
func _process(d: float) -> void:
	if over: return
	d = minf(d, .05); if not paused:
		t += d; if joyed and float_look: look += Vector2(joy[2], joy[3]) * (Vector2(joy[2], joy[3]).length() if Vector2(joy[2], joy[3]).length() > .14 else 0.0) * d * 620.0
		big_t = maxf(0.0, big_t - d); for q in feed: q[2] += d
		feed = feed.filter(func(q): return q[2] < 5.0); tick(d * speed)
	hud.queue_redraw()
func pause() -> void:
	if paused or over: return
	paused = true; held.clear(); stick = Vector2.ZERO; _sid = -1; _lid = -1; Au.play("tick"); on = null # the menu gets the controller
	var it := [{t = "CARRY ON"}]; var ex := pauses(); if levels: ex.append(["DIFFICULTY: " + EASE[lvl()], func(): G.settings.vgease = (lvl() + 1) % 3; G.save_settings(); eased(); pause()])
	for q in ex: it.append({t = q[0]})
	it.append({t = "QUIT", sub = "This one counts as a loss" if o.get("ranked", false) else ""}); var i := await UI.menu("Paused", it, {hue = UI.TEAL}); on = self; paused = false
	if i > 0 and i <= ex.size(): (ex[i - 1][1] as Callable).call()
	elif i == it.size() - 1: quit_()
# ------------------------------------------------------------ words and lines on top
func say(x: String, c := Color.WHITE, s := 1.6, sub := "") -> void: big = x; big_c = c; big_t = s; big_sub = sub
func news(x: String, c := Color.WHITE) -> void: feed.push_front([x, c, 0.0]); if feed.size() > 5: feed.pop_back()
func tx(c: Control, p: Vector2, s: String, z: float, col := Color.WHITE, al := 0, f: Font = null, out := 6) -> void: ## al: 0 left, 1 middle, 2 right
	if f == null: f = UI.F_TITLE
	var n := int(z * K()); var wd := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, n).x; p.x -= wd * .5 * al; if out > 0: c.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, n, out, Color(.02, .03, .06, col.a * .85))
	c.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, n, col)
func bar(c: Control, r: Rect2, v: float, col: Color, back := Color(0, 0, 0, .6)) -> void: c.draw_rect(r.grow(1.5), Color(0, 0, 0, .75)); c.draw_rect(r, back); c.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(v, 0, 1), r.size.y)), col)
func _pz() -> Vector2: return Vector2(size.x - UI.margin() * .6 - 34.0 * K(), 36.0 * K())
const JN := {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3", JOY_BUTTON_DPAD_UP: "UP", JOY_BUTTON_DPAD_DOWN: "DN", JOY_BUTTON_DPAD_LEFT: "LF", JOY_BUTTON_DPAD_RIGHT: "RT", "lt": "LT", "rt": "RT"}
func _hud() -> void:
	var c := hud; zones.clear(); paint(c); var k := K()
	if modal and joyed and zi < zones.size(): c.draw_rect((zones[zi][0] as Rect2).grow(5.0), UI.ACID, false, 4.0)
	if modal: return
	if not joyed and not btn.is_empty(): # the stick
		var o0 := _so if _sid >= 0 else Vector2(UI.margin() * .6 + 130 * k, size.y - 140 * k); var a := .5 if _sid >= 0 else .22; c.draw_circle(o0, 70 * k, Color(0, 0, 0, a * .5), true, -1, true); c.draw_arc(o0, 70 * k, 0, TAU, 40, Color(1, 1, 1, a), 2.5, true); c.draw_circle(o0 + stick * 70 * k, 30 * k, Color(1, 1, 1, a + .15), true, -1, true)
	for q in btn:
		if q.get("hide", false): continue
		var hot: bool = held.has(q.id); var r: float = q.r * (.93 if hot else 1.0); var al := .35 if q.off else 1.0; var col: Color = q.col
		c.draw_circle(q.p, r, Color(.03, .04, .07, .62 * al) if not hot else Color(col, .85), true, -1, true); c.draw_arc(q.p, r - 1.5, 0, TAU, 44, Color(col, al), 3.0 * k, true)
		if q.icon != "": pic(c, q.icon, q.p - Vector2(0, r * (.10 if q.tx != "" else 0.0)), r * .55, Color(col.lightened(.3), al) if not hot else Color(.03, .04, .07))
		if q.cd > 0.0: c.draw_arc(q.p, r * .5, -PI * .5, -PI * .5 + TAU * q.cd, 40, Color(0, 0, 0, .62), r, false); tx(c, q.p + Vector2(0, r * .25), str(q.get("left", "")), 24, Color.WHITE, 1)
		if q.tx != "": tx(c, q.p + Vector2(0, r + 4 * k), q.tx, 14, Color(1, 1, 1, al), 1, UI.F_BOLD, 5)
		if q.n >= 0: tx(c, q.p + Vector2(r * .72, -r * .5), str(q.n), 17, UI.ACID, 1)
		if joyed: for j in pads: if pads[j] == q.id: Gamepad.badge(c, q.p + Vector2(r * .72, -r * .72), JN.get(j, "?"), 11.0 * k)
	for id in held: if reading(id): var ab := about(id); if not ab.is_empty(): _card(c, bt(id), ab); break
	var z := _pz(); c.draw_circle(z, 22 * k, Color(0, 0, 0, .5), true, -1, true); for s in [-1, 1]: c.draw_rect(Rect2(z.x + s * 6 * k - 2.5 * k, z.y - 9 * k, 5 * k, 18 * k), Color.WHITE)
	for i in feed.size(): var q: Array = feed[i]; var a := clampf((5.0 - q[2]) * 1.5, 0, 1); tx(c, Vector2(z.x - 40 * k if feed_at.x < 0 else size.x - UI.margin() * .6 - feed_at.x * k, feed_at.y * k + i * 22 * k), q[0], 16, Color(q[1], a), 2, UI.F_BOLD, 5)
	if big_t > 0.0: var a := clampf(big_t * 4.0, 0, 1); tx(c, Vector2(size.x * .5, size.y * .30), big, 58, Color(big_c, a), 1, null, 12); if big_sub != "": tx(c, Vector2(size.x * .5, size.y * .30 + 34 * k), big_sub, 22, Color(1, 1, 1, a), 1, UI.F_BOLD)
func _card(c: Control, q: Dictionary, a: Dictionary) -> void: ## beside the thumb, never under it
	var k := K(); var wd := 390.0 * k; var body := UI.F_BOLD.get_multiline_string_size(a.t, HORIZONTAL_ALIGNMENT_LEFT, wd - 36 * k, int(19 * k)).y; var l: Array = a.get("l", []); var h := 62 * k + body + (l.size() * 24.0 + 40.0) * k
	var lo := size.x; for b_ in btn: if not b_.get("hide", false) and b_.p.x > size.x * .5 and b_.p.y < size.y - 90 * k: lo = minf(lo, b_.p.x - b_.r)
	var r := Rect2(clampf(lo - wd - 18 * k, UI.margin(), size.x - wd - 10), clampf(q.p.y - h * .6, 62 * k, size.y - h - 96 * k), wd, h); c.draw_rect(r, Color(.03, .05, .09, .95)); c.draw_rect(Rect2(r.position, Vector2(5 * k, h)), q.col)
	pic(c, q.icon, r.position + Vector2(34, 32) * k, 17 * k, q.col); tx(c, r.position + Vector2(62, 41) * k, a.n, 27, Color.WHITE, 0, null, 0); if a.has("s"): tx(c, Vector2(r.end.x - 16 * k, r.position.y + 39 * k), a.s, 16, UI.ACID, 2, UI.F_BOLD, 0)
	para(c, r.position + Vector2(18, 76) * k, a.t, 19, wd - 36 * k, Color("dfe8f4")); var y := r.position.y + 62 * k + body + 26 * k
	for e in l: tx(c, Vector2(r.position.x + 18 * k, y), e[0], 17, Color("93a5bf"), 0, UI.F_BOLD, 0); tx(c, Vector2(r.end.x - 16 * k, y), e[1], 17, Color.WHITE, 2, UI.F_BOLD, 0); y += 24 * k
	tx(c, Vector2(r.position.x + 18 * k, y), a.get("f", "Let go and nothing's used"), 14, Color("7fd1ff"), 0, UI.F_BOLD, 0)
## A slab that can be pressed, drawn and registered in one go.
func ib(c: Control, r: Rect2, s: String, f: Callable, col := Color("1d2738"), sub := "", lit := false, z := 26.0) -> void:
	var sk := r.size.y * .16; var pts := PackedVector2Array([r.position + Vector2(sk, 0), Vector2(r.end.x, r.position.y), r.end - Vector2(sk, 0), Vector2(r.position.x, r.end.y)]); c.draw_colored_polygon(pts, col); if lit: pts.append(pts[0]); c.draw_polyline(pts, Color("ffd34d"), 3.0, true)
	var y := r.get_center().y + z * K() * .34 - (z * K() * .36 if sub != "" else 0.0); var fit := z; var wd := UI.F_TITLE.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * K())).x; if wd > r.size.x - 20.0: fit = z * (r.size.x - 20.0) / wd
	tx(c, Vector2(r.get_center().x, y), s, fit, Color.WHITE, 1, null, 4)
	var zs := maxf(z * .56, 12.5); var ws := UI.F_BOLD.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, int(zs * K())).x; if ws > r.size.x - 14.0: zs *= (r.size.x - 14.0) / ws
	if sub != "": tx(c, Vector2(r.get_center().x, y + z * K() * .78), sub, zs, Color("b9c6da"), 1, UI.F_BOLD, 0)
	if f.is_valid(): zones.append([r, f])
func para(c: Control, p: Vector2, s: String, z: float, wd: float, col := Color("c9d3e2"), al := HORIZONTAL_ALIGNMENT_LEFT, lines := -1) -> void: c.draw_multiline_string(UI.F_BOLD, p, s, al, wd, int(z * K()), lines, col)
## Names for whoever else is online.
const TAGS := ["xX_Dave_Xx", "MumsWifi", "GravyBoat", "TidalWaif", "PastyLad", "NanSlayer", "Kev_The_Unready", "SaltyChip", "BinDay", "lag_lord", "DorsetDoom", "Teabagged", "RoundaboutRon", "NoScopeNeil", "CrispSarnie", "ScouseMoose", "Boaty", "PixelPam", "QueueJumper", "ZebraCrossed", "wetlettuce", "Gazebo", "Vicar_Of_Pain", "SundayRoasted", "GullFriend", "Hobnobody", "TaxDisc", "Slippers", "KettleOn", "Mildred88", "BusReplacement", "OutOfOrder"]
func tags(n: int) -> Array:
	var l := TAGS.duplicate()
	for i in range(l.size() - 1, 0, -1): var j := R.randi() % (i + 1); var q = l[i]; l[i] = l[j]; l[j] = q
	return l.slice(0, n)
## The little pictures only the video games need; anything else comes off the usual sheet.
func pic(c: CanvasItem, n: String, o0: Vector2, r: float, col := Color.WHITE) -> void:
	var w := maxf(2.0, r * .15); var P := func(l: Array) -> PackedVector2Array:
		var a := PackedVector2Array()
		for q in l: a.append(o0 + (q as Vector2) * r)
		return a
	match n:
		"g_bow":
			c.draw_arc(o0 + Vector2(-.28, .28) * r, r * 1.02, -PI * .5 - .12, .12, 20, col, w * 1.15, true); c.draw_polyline(P.call([Vector2(-.40, -.74), Vector2(-.34, .34), Vector2(.74, .40)]), col, w * .5, true)
			c.draw_line(o0 + Vector2(-.62, .62) * r, o0 + Vector2(.72, -.72) * r, col, w * .8, true); c.draw_colored_polygon(P.call([Vector2(.92, -.92), Vector2(.42, -.76), Vector2(.76, -.42)]), col)
		"g_sword":
			c.draw_colored_polygon(P.call([Vector2(.86, -.86), Vector2(.80, -.52), Vector2(-.20, .42), Vector2(-.42, .20), Vector2(.52, -.80)]), col); c.draw_line(o0 + Vector2(-.66, .02) * r, o0 + Vector2(-.02, .66) * r, col, w * 1.2, true); c.draw_line(o0 + Vector2(-.40, .40) * r, o0 + Vector2(-.80, .80) * r, col, w * 1.4, true)
		"g_staff":
			c.draw_line(o0 + Vector2(-.72, .86) * r, o0 + Vector2(.26, -.30) * r, col, w * 1.1, true); c.draw_circle(o0 + Vector2(.46, -.52) * r, r * .24, col, true, -1, true); c.draw_arc(o0 + Vector2(.46, -.52) * r, r * .42, -.4, PI + 1.0, 18, col, w * .7, true)
			for a in [-2.2, -1.4, -.6]: c.draw_line(o0 + Vector2(.46, -.52) * r + Vector2.from_angle(a) * r * .34, o0 + Vector2(.46, -.52) * r + Vector2.from_angle(a) * r * .54, col, w * .6, true)
		"g_xbow":
			c.draw_line(o0 + Vector2(-.75, .75) * r, o0 + Vector2(.55, -.55) * r, col, w * 1.3, true); c.draw_polyline(P.call([Vector2(-.50, -.62), Vector2(.10, -.66), Vector2(.66, -.10), Vector2(.62, .50)]), col, w, true); c.draw_polyline(P.call([Vector2(-.50, -.62), Vector2(-.18, .18), Vector2(.62, .50)]), col, w * .5, true); c.draw_colored_polygon(P.call([Vector2(.90, -.90), Vector2(.46, -.74), Vector2(.74, -.46)]), col)
		"g_turret":
			c.draw_colored_polygon(P.call([Vector2(-.60, .84), Vector2(-.30, .20), Vector2(.30, .20), Vector2(.60, .84)]), col); c.draw_circle(o0 + Vector2(-.08, -.12) * r, r * .36, col, true, -1, true); c.draw_line(o0 + Vector2(0, -.18) * r, o0 + Vector2(.84, -.46) * r, col, w * 2.0, true)
		"g_cross":
			c.draw_arc(o0, r * .58, 0, TAU, 32, col, w, true)
			for a in 4: var v := Vector2.from_angle(a * PI * .5); c.draw_line(o0 + v * r * .34, o0 + v * r * .92, col, w, true)
		"g_ads":
			for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: c.draw_polyline(P.call([s * Vector2(.78, .32), s * Vector2(.78, .62), s * Vector2(.42, .62)]), col, w, true)
			c.draw_circle(o0, r * .18, col, true, -1, true)
		"g_reload":
			c.draw_arc(o0, r * .62, -.9, PI * 1.32, 28, col, w * 1.2, true); c.draw_colored_polygon(P.call([Vector2(.72, -.80), Vector2(.68, -.16), Vector2(.14, -.50)]), col)
		"g_nade":
			c.draw_circle(o0 + Vector2(0, .22) * r, r * .52, col, true, -1, true); c.draw_rect(Rect2(o0 + Vector2(-.18, -.52) * r, Vector2(.36, .28) * r), col); c.draw_line(o0 + Vector2(.12, -.56) * r, o0 + Vector2(.60, -.10) * r, col, w, true); c.draw_arc(o0 + Vector2(-.38, -.56) * r, r * .20, 0, TAU, 16, col, w * .7, true)
		"g_duck":
			c.draw_polyline(P.call([Vector2(-.62, -.46), Vector2(0, .02), Vector2(.62, -.46)]), col, w * 1.4, true); c.draw_polyline(P.call([Vector2(-.62, .14), Vector2(0, .62), Vector2(.62, .14)]), col, w * 1.4, true)
		"g_boost":
			c.draw_colored_polygon(P.call([Vector2(0, -.92), Vector2(.30, -.36), Vector2(.56, .10), Vector2(.46, .60), Vector2(0, .88), Vector2(-.46, .60), Vector2(-.56, .10), Vector2(-.22, -.18)]), col); c.draw_circle(o0 + Vector2(.02, .42) * r, r * .22, Color(.05, .05, .08, col.a * .8), true, -1, true)
		"g_club": # a club and a ball
			c.draw_line(o0 + Vector2(r * .46, -r * .82), o0 + Vector2(-r * .20, r * .52), col, w * 1.3, true); c.draw_line(o0 + Vector2(r * .46, -r * .82), o0 + Vector2(r * .28, -r * .44), col, w * 2.4, true); c.draw_line(o0 + Vector2(-r * .16, r * .50), o0 + Vector2(-r * .58, r * .44), col, w * 3.2, true); c.draw_circle(o0 + Vector2(r * .34, r * .50), r * .17, col)
		"g_oval": # a rugby ball
			var pts := PackedVector2Array(); for i in 25: var a := TAU * i / 24.0; pts.append(o0 + Vector2(signf(cos(a)) * pow(absf(cos(a)), 1.25) * r * .86, sin(a) * r * .50).rotated(-.6))
			c.draw_colored_polygon(pts.slice(0, 24), Color(col, .28)); c.draw_polyline(pts, col, w, true); c.draw_line(o0 + Vector2(-r * .30, 0).rotated(-.6), o0 + Vector2(r * .30, 0).rotated(-.6), col, w, true)
			for i in 3: var x := (i - 1) * r * .20; c.draw_line(o0 + Vector2(x, -r * .13).rotated(-.6), o0 + Vector2(x, r * .13).rotated(-.6), col, w * .8, true)
		"g_left", "g_right": # a pass, off that way
			var s := -1.0 if n == "g_left" else 1.0; c.draw_colored_polygon(PackedVector2Array([o0 + Vector2(s * r * .78, 0), o0 + Vector2(s * r * .16, -r * .52), o0 + Vector2(s * r * .16, r * .52)]), col)
			for i in 2: c.draw_line(o0 + Vector2(-s * r * (.72 - i * .10), (i - .5) * r * .44), o0 + Vector2(s * r * .06, (i - .5) * r * .44), col, w * 1.3, true)
		"g_fend": # a flat palm
			c.draw_circle(o0 + Vector2(0, r * .26), r * .36, col); for i in 4: var x := (i - 1.5) * r * .20; c.draw_line(o0 + Vector2(x, r * .2), o0 + Vector2(x * 1.25, -r * (.58 if i in [1, 2] else .44)), col, r * .16, true)
			c.draw_line(o0 + Vector2(r * .26, r * .36), o0 + Vector2(r * .64, -r * .02), col, r * .16, true)
		"g_seam": # a cricket ball
			c.draw_circle(o0, r * .74, Color(col, .28)); c.draw_arc(o0, r * .74, 0, TAU, 32, col, w, true)
			for s: float in [-1.0, 1.0]:
				c.draw_arc(o0 + Vector2(s * r * .86, 0), r * .78, PI * .5 + (.62 if s > 0 else PI + .62), PI * 1.5 - (.62 if s > 0 else -PI + .62), 16, col, w * .8, true)
				for i in 5: var a := (0.0 if s < 0 else PI) + (i - 2) * .28; var q := o0 + Vector2(s * r * .86, 0) + Vector2.from_angle(a) * r * .78; c.draw_line(q - Vector2.from_angle(a) * r * .09, q + Vector2.from_angle(a) * r * .09, col, w * .7, true)
		"g_ball":
			c.draw_arc(o0, r * .74, 0, TAU, 32, col, w, true); c.draw_colored_polygon(P.call([Vector2(0, -.30), Vector2(.29, -.09), Vector2(.18, .24), Vector2(-.18, .24), Vector2(-.29, -.09)]), col)
			for i in 5: var v := Vector2.from_angle(-PI * .5 + i * TAU / 5.0); c.draw_line(o0 + v * r * .30, o0 + v * r * .74, col, w * .7, true)
		_: Icons.put(c, n, o0, r, col)
