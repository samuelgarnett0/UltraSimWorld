class_name Gamepad
extends Control
## A real controller. Out in the world it works the same controls as the thumbs do. In a menu the left stick and the arrows hop from choice to choice, and the right stick moves a pointer over anything that isn't a button: the map, a shelf, an arcade machine.

static var on := false            # was the last thing touched a controller?
const FOOT := {JOY_BUTTON_A: "use", JOY_BUTTON_B: "sneak", JOY_BUTTON_X: "attack", JOY_BUTTON_Y: "jump", JOY_BUTTON_RIGHT_SHOULDER: "dodge", JOY_BUTTON_LEFT_SHOULDER: "swap", JOY_BUTTON_DPAD_UP: "phone", JOY_BUTTON_DPAD_DOWN: "mask", JOY_BUTTON_BACK: "map", JOY_BUTTON_START: "phone"}
const WHEEL := {JOY_BUTTON_A: "hand", JOY_BUTTON_B: "horn", JOY_BUTTON_Y: "exit", JOY_BUTTON_X: "hand", JOY_BUTTON_DPAD_UP: "phone", JOY_BUTTON_START: "phone", JOY_BUTTON_BACK: "map"}
const PEDAL := {JOY_BUTTON_A: "jump", JOY_BUTTON_B: "horn", JOY_BUTTON_Y: "exit", JOY_BUTTON_X: "run", JOY_BUTTON_DPAD_UP: "phone", JOY_BUTTON_START: "phone", JOY_BUTTON_BACK: "map"}
const NAMES := {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", JOY_BUTTON_DPAD_UP: "UP", JOY_BUTTON_DPAD_DOWN: "DOWN"}
const FINGER := 9
var ax := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var at := Vector2.ZERO; var free := false; var down := false; var on_what := Rect2(); var top: Node = null
var wait := 0.0; var t := 0.0; var ease_ := 0.0; var rt := false; var moving := false; var locked: Node3D = null; var _menu := false

func _ready() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE; process_mode = Node.PROCESS_MODE_ALWAYS; Input.joy_connection_changed.connect(func(_d, c): if c: UI.toast("Controller connected") else: _off())
func _off() -> void: on = false; ax.fill(0.0); if down: _lift()

static func names(mode: String) -> Dictionary: ## which letter works each button on the screen
	var o := {}; var m: Dictionary = FOOT if mode == "foot" else (WHEEL if mode == "car" else PEDAL)
	for k in m: if NAMES.has(k) and not o.has(m[k]): o[m[k]] = NAMES[k]
	if mode == "foot": o.run = "RT"
	else: o.gas = "RT"; o.brake = "LT"
	return o

func _input(e: InputEvent) -> void:
	if e is InputEventJoypadMotion:
		if e.axis < 6: ax[e.axis] = e.axis_value
		if absf(e.axis_value) > .35: on = true
	elif e is InputEventJoypadButton:
		on = true
		if Vg.on: return # a video game has the controller
		if UI.depth > 0 or not UI.hud.visible: _menu_key(e)
		else: _world_key(e)
	elif e is InputEventScreenTouch and e.index != FINGER and e.device != -1: on = false

# ------------------------------------------------------------ out in the world
func _world_key(e: InputEventJoypadButton) -> void:
	var p := UI.pad; var m: Dictionary = FOOT if p.mode == "foot" else (WHEEL if p.mode == "car" else PEDAL)
	if e.button_index in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]:
		if e.pressed and p.mode == "foot": _next(-1 if e.button_index == JOY_BUTTON_DPAD_LEFT else 1)
		return
	if e.button_index == JOY_BUTTON_RIGHT_STICK:
		if e.pressed and G.world: G.world.cam_yaw = G.world.player.rotation.y
		return
	if e.button_index == JOY_BUTTON_LEFT_STICK and p.mode == "foot":
		if not e.pressed: return
		p.running = not p.running; p.held.erase("run")
		if p.running: p.held.run = true
		return
	if not m.has(e.button_index): return
	var k: String = m[e.button_index]
	if e.pressed:
		if k == "attack" and G.world and G.world.inside: return
		p.hit[k] = true; p.held[k] = true
	else: p.held.erase(k)
## The next person, door or car along, left or right of the one chosen
func _next(way: int) -> void:
	var w: World = G.world; if w == null or not w.live or w.cam == null: return
	var L := []; var pp := w.player.global_position
	for q: Node3D in w.aim.all(): if q.global_position.distance_to(pp) < 12.0 and not w.cam.is_position_behind(q.global_position + Vector3.UP): L.append([w.cam.unproject_position(q.global_position + Vector3.UP).x, q])
	if L.is_empty(): return
	L.sort_custom(func(a, b): return a[0] < b[0]); var i := -1
	for j in L.size(): if L[j][1] == w.aim.on: i = j
	if i < 0:
		var mid := w.get_viewport().get_visible_rect().size.x * .5; i = 0
		for j in L.size(): if absf(L[j][0] - mid) < absf(L[i][0] - mid): i = j
	else: i = posmod(i + way, L.size())
	w.aim.going = {}; w.aim._pick(L[i][1]); w.aim.by_hand = true; w.ctx_t = 0.0; w._context(); Au.play("tick")
static func curve(v: Vector2) -> Vector2: var l := v.length(); return Vector2.ZERO if l < .16 else v / l * minf((l - .16) / .80, 1.0)
func _world(d: float) -> void:
	var p := UI.pad; var mv := curve(Vector2(ax[0], ax[1])); var lk := curve(Vector2(ax[2], ax[3]))
	if mv != Vector2.ZERO or moving: p.move = mv if mv != Vector2.ZERO else Vector2.ZERO; moving = mv != Vector2.ZERO
	if lk != Vector2.ZERO: p.look += Vector2(lk.x * absf(lk.x), lk.y * absf(lk.y) * .8) * d * 620.0
	var r: bool = ax[5] > .30; var l: bool = ax[4] > .30; var foot: bool = p.mode == "foot"
	if r != rt:
		rt = r; var k := "run" if foot else "gas"
		if r: p.held[k] = true
		elif not (foot and p.running): p.held.erase(k)
	if foot:
		if locked and (not l or not G.world.aim.ok(locked)): locked = null
		if l and G.world and G.world.live: _lock(d)
	elif l: p.held.brake = true
	elif p.held.has("brake"): p.held.erase("brake")
## LT: stay facing whoever is squaring up to him, or whoever is chosen
func _lock(d: float) -> void:
	var w: World = G.world
	if locked == null:
		locked = w.nearest_foe(16.0, false, true)
		if locked == null: locked = w.nearest_foe(18.0, true)
		if locked == null: locked = w.aim.on
		if locked: Au.play("tick"); w.aim._pick(locked); w.aim.by_hand = true
	if locked is Ped and (locked as Ped).state in ["down", "dead", "off"]: locked = null
	if locked == null: return
	var to := locked.global_position - w.player.global_position; w.cam_yaw = lerp_angle(w.cam_yaw, atan2(-to.x, -to.z), 1.0 - exp(-d * 7.0))

# ------------------------------------------------------------ in a menu
func _layer() -> Node:
	var o: Node = null; for c in UI.menus.get_children(): if c is Control and c.is_visible_in_tree() and not c.is_queued_for_deletion(): o = c
	return o
func spots() -> Array: ## everything there is to press on the screen in front: [rect, node or null]
	var o := []; if top == null: return o
	var S := Rect2(Vector2.ZERO, size); var L := top.find_children("*", "BaseButton", true, false)
	for b: BaseButton in L: if b.is_visible_in_tree() and not b.disabled and b.modulate.a > .2 and b.size.x > 4.0: o.append([b.get_global_rect(), b])
	if top is Handset and (top as Handset).scr:
		var h: Handset = top
		for z in h.page.get("zones", []): var r: Rect2 = z[0]; r.position += h.pic.position + h.scr.position; if S.intersects(r): o.append([r, null])
	if top.has_method("spots"): for r in top.spots(): o.append([r, null])
	return o
func _menu_key(e: InputEventJoypadButton) -> void:
	match e.button_index:
		JOY_BUTTON_A, JOY_BUTTON_X:
			if e.pressed: _press()
			elif down: _lift()
		JOY_BUTTON_B, JOY_BUTTON_BACK:
			if e.pressed: _back()
		JOY_BUTTON_DPAD_UP: if e.pressed: hop(Vector2.UP)
		JOY_BUTTON_DPAD_DOWN: if e.pressed: hop(Vector2.DOWN)
		JOY_BUTTON_DPAD_LEFT: if e.pressed: hop(Vector2.LEFT)
		JOY_BUTTON_DPAD_RIGHT: if e.pressed: hop(Vector2.RIGHT)
		JOY_BUTTON_LEFT_SHOULDER: if e.pressed: _wheel(-1)
		JOY_BUTTON_RIGHT_SHOULDER: if e.pressed: _wheel(1)
func _back() -> void:
	if top is Handset: (top as Handset)._tell(-1); return
	if top and top.has_meta("back"): (top.get_meta("back") as Callable).call(); return
	for q in spots():
		if q[1] is UI.Btn and (q[1] as UI.Btn).t in ["BACK", "CLOSE", "LEAVE", "DONE", "GO BACK", "NAH", "WALK AWAY"]: (q[1] as BaseButton).pressed.emit(); return
	var a := InputEventAction.new(); a.action = "ui_cancel"; a.pressed = true; Input.parse_input_event(a); a = a.duplicate(); a.pressed = false; Input.parse_input_event(a)
func _wheel(way: int) -> void:
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_WHEEL_DOWN if way > 0 else MOUSE_BUTTON_WHEEL_UP; e.pressed = true; e.factor = 3.0; e.position = _out(at); e.global_position = e.position; Input.parse_input_event(e); e = e.duplicate(); e.pressed = false; Input.parse_input_event(e)
func _out(p: Vector2) -> Vector2: return get_viewport().get_screen_transform() * p # from the picture's own size to the glass's
func _press() -> void: down = true; ease_ = 1.0; var e := InputEventScreenTouch.new(); e.index = FINGER; e.position = _out(at); e.pressed = true; Input.parse_input_event(e)
func _lift() -> void: down = false; var e := InputEventScreenTouch.new(); e.index = FINGER; e.position = _out(at); e.pressed = false; Input.parse_input_event(e)
func _drag(to: Vector2) -> void:
	var v := to - at; at = to
	if down: var e := InputEventScreenDrag.new(); e.index = FINGER; e.position = _out(at); e.relative = get_viewport().get_screen_transform().basis_xform(v); e.velocity = e.relative * 60.0; Input.parse_input_event(e)
	else: var e := InputEventMouseMotion.new(); e.position = _out(at); e.global_position = e.position; e.relative = v; Input.parse_input_event(e)
## To the nearest thing in that direction: straight ahead counts for more than off to one side
func hop(way: Vector2) -> void:
	var L := spots(); if L.is_empty(): free = true; _drag((at + way * 60.0).clamp(Vector2.ONE * 6, size - Vector2.ONE * 6)); return
	var best = null; var bs := 1e9; var from := on_what if on_what.has_area() and not free else Rect2(at, Vector2.ONE); var c := from.get_center()
	for q in L:
		var r: Rect2 = q[0]; var v := r.get_center() - c; var along := v.dot(way); if along < 3.0 or r.is_equal_approx(from): continue
		var side := 0.0 # nothing, when the two overlap across the way he's going
		if way.x != 0.0: side = maxf(0.0, maxf(r.position.y - from.end.y, from.position.y - r.end.y))
		else: side = maxf(0.0, maxf(r.position.x - from.end.x, from.position.x - r.end.x))
		var gap := maxf(0.0, (r.position.x - from.end.x if way.x > 0 else from.position.x - r.end.x) if way.x != 0.0 else (r.position.y - from.end.y if way.y > 0 else from.position.y - r.end.y))
		var sc := gap + side * 3.0 + along * .15 + absf(v.dot(Vector2(way.y, way.x))) * .12; if sc < bs: bs = sc; best = q
	if best: _to(best); Au.play("tick", 1.0, -8.0)
func _to(q: Array) -> void:
	free = false
	if q[1]:
		var p: Node = q[1].get_parent(); while p and not p is ScrollContainer: p = p.get_parent()
		if p: (p as ScrollContainer).ensure_control_visible(q[1])
		on_what = (q[1] as Control).get_global_rect(); what = q[1]
	else: on_what = q[0]; what = null; nth = spots().find_custom(func(s): return s[1] == null and (s[0] as Rect2).is_equal_approx(q[0]))
	_drag(on_what.get_center())
var what: Control = null; var nth := -1 # which one, when it is only drawn and has no button of its own
func _menus(d: float) -> void:
	var n := _layer(); if n != top: top = n; on_what = Rect2(); what = null; wait = .12; free = false
	if down: ease_ = 1.0
	if wait > 0.0 and not on_what.has_area() and not free: # something new has opened: start on its first choice
		wait -= d; if wait > 0.0: return
		var L := spots(); L = L.filter(func(q): return not (q[1] is UI.Btn and (q[1] as UI.Btn).t in ["BACK", "CLOSE"])); if L.is_empty(): at = size * .5; free = true; wait = .4
		else:
			L.sort_custom(func(a, b): return a[0].position.y * 3.0 + a[0].position.x < b[0].position.y * 3.0 + b[0].position.x); _to(L[0])
	if not free and what and is_instance_valid(what) and what.is_visible_in_tree(): on_what = what.get_global_rect(); at = on_what.get_center()
	elif not free and what != null: what = null; on_what = Rect2(); wait = .06 # it has gone: find another
	elif not free and on_what.has_area() and nth >= 0: # drawn things slide about
		var L := spots(); if nth < L.size() and L[nth][1] == null and (L[nth][0] as Rect2) != on_what: on_what = L[nth][0]; if not down: at = on_what.get_center()
	if free: wait -= d
	if free and wait < 0.0 and not spots().is_empty() and curve(Vector2(ax[2], ax[3])) == Vector2.ZERO and not used: free = false; on_what = Rect2(); wait = .02
	var r := curve(Vector2(ax[2], ax[3])); var l := curve(Vector2(ax[0], ax[1])); var none := free and spots().is_empty()
	if none or down: r = (r + l).limit_length(1.0)
	if r != Vector2.ZERO: free = true; used = true; on_what = Rect2(); what = null; _drag((at + r * r.length() * d * 780.0).clamp(Vector2.ONE * 6, size - Vector2.ONE * 6))
	elif not none and not down:
		if l.length() > .55:
			if hold <= 0.0:
				hold = .34 if first else .13; first = false; used = false; hop(Vector2(signf(l.x), 0) if absf(l.x) > absf(l.y) else Vector2(0, signf(l.y)))
			hold -= d
		else: hold = 0.0; first = true
var hold := 0.0; var first := true; var used := false

func _process(d: float) -> void:
	t += d; ease_ = maxf(0.0, ease_ - d * 5.0)
	if not on or Vg.on: visible = false; return
	var menu: bool = UI.depth > 0 or not UI.hud.visible
	if menu != _menu:
		_menu = menu; top = null; UI.pad.move = Vector2.ZERO; moving = false; rt = false
		if menu: UI.pad.held.clear()
		elif down: _lift()
	visible = menu
	if menu: _menus(d); queue_redraw()
	else: _world(d)
func _draw() -> void:
	var sm := not free and on_what.has_area(); var c := on_what.get_center()
	if sm: # corners round the choice, and the button that takes it
		var g := 5.0 + sin(t * 5.0) * 1.6 - ease_ * 5.0; var R := on_what.grow(g); var L := clampf(R.size.y * .32, 9.0, 24.0)
		for k in 4:
			var q := Vector2(R.position.x if k % 2 == 0 else R.end.x, R.position.y if k < 2 else R.end.y); var P := PackedVector2Array([q + Vector2(L if k % 2 == 0 else -L, 0), q, q + Vector2(0, L if k < 2 else -L)]); draw_polyline(P, Color(0, 0, 0, .8), 7.0, true); draw_polyline(P, UI.ACID, 3.2, true)
		badge(self, Vector2(R.end.x - 2, R.end.y - 2), "A", 13.0)
	else:
		draw_circle(at, 13.0 - ease_ * 3.0, Color(0, 0, 0, .55), true, -1, true); draw_arc(at, 13.0 - ease_ * 3.0, 0, TAU, 32, UI.PAPER, 2.6, true); draw_circle(at, 4.0, UI.ACID, true, -1, true)
static func badge(ci: CanvasItem, c: Vector2, tx: String, r := 12.0) -> void:
	var col: Color = {A = Color("4fbf6b"), B = Color("e5555c"), X = Color("4f8fe0"), Y = Color("e6b93f")}.get(tx, Color("dfe6ec")); var z := int(r * (1.25 if tx.length() == 1 else .95)); var w := UI.F_TITLE.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
	if tx.length() == 1: ci.draw_circle(c, r + 2.0, Color.BLACK, true, -1, true); ci.draw_circle(c, r, col, true, -1, true)
	else: var b := StyleBoxFlat.new(); b.bg_color = col; b.border_color = Color.BLACK; b.set_border_width_all(2); b.set_corner_radius_all(6); ci.draw_style_box(b, Rect2(c.x - w * .5 - 7, c.y - r, w + 14, r * 2.0))
	ci.draw_string(UI.F_TITLE, c + Vector2(-w * .5, z * .36), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, z, Color(.02, .03, .05))
