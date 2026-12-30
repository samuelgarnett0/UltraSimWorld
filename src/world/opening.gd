class_name Opening
extends Object
## The first scene: Monday, quarter past five, on the till. Filmed like television: every line has its own shots, cut while things are moving,
## the camera breathing a little and the background out of focus. Places are given as right, up, forward from where he stands behind the till.
const SPOT := Vector3(-2.3, 0, 2.82)
static func at(x: float, y: float, f: float) -> Vector3: return World.IN + SPOT + Vector3(-x, y, f)
static func stand(w: World) -> Checkout:
	var p := w.player; p.global_position = World.IN + SPOT; p.rotation.y = PI; p.velocity = Vector3.ZERO; p.h.hold(""); p.h.flex.stop(); p.h.flex.feet = false
	var c := Checkout.at(w.inside, p.h, 1); c.transform = Transform3D(Basis(Vector3.UP, PI), SPOT); c.loud = -5.0; c.get_child(6).position = Checkout.BAG; return c
static func focus(w: World, d: float) -> void: # what he's in front of goes soft
	var a := CameraAttributesPractical.new(); a.dof_blur_far_enabled = true; a.dof_blur_far_distance = d + .55; a.dof_blur_far_transition = 2.6; a.dof_blur_amount = .055; w.cam.attributes = a

## One camera move: from, look at, to, look at, field of view, share of the line it lasts for, what to do as it starts
class Cut:
	var a: Transform3D; var b: Transform3D; var fov: float; var w: float; var d0: float; var d1: float; var act: Callable
	func _init(p0: Vector3, t0: Vector3, p1: Vector3, t1: Vector3, f := 30.0, part := 1.0, do := Callable()) -> void:
		a = Transform3D(Basis.IDENTITY, p0).looking_at(t0, Vector3.UP); b = Transform3D(Basis.IDENTITY, p1).looking_at(t1, Vector3.UP); fov = f; w = part; act = do; d0 = p0.distance_to(t0); d1 = p1.distance_to(t1)
static var clock := 0.0
static var jump := 0 # lines to pass over, for checking the later ones
static func breathe(x: Transform3D, fov: float) -> Transform3D: # somebody is holding it
	var t := clock; var k := fov / 34.0; var r := Vector3(sin(t * .71) * .55 + sin(t * 1.63 + 1.0) * .30 + sin(t * 3.1 + .4) * .08, sin(t * .53 + 2.0) * .6 + sin(t * 1.37) * .28 + sin(t * 2.7) * .08, sin(t * .41) * .35) * .0056 * k
	return Transform3D(x.basis * Basis.from_euler(r), x.origin + x.basis * Vector3(sin(t * .47) * .006, sin(t * .83 + 1.2) * .005, 0))

static func say(w: World, b: Bars, tx: String, cuts: Array, hold := 0.0) -> void:
	b.tx = tx; b.n = 0.0; b.skip = false; var dur := maxf(2.6, tx.length() / 30.0 + 1.5) + hold; var sum := 0.0; for c: Cut in cuts: sum += c.w
	if not UI.auto.is_empty(): dur = .05
	if jump > 0: jump -= 1; dur = .001
	for c: Cut in cuts:
		var len := dur * c.w / sum; var t := 0.0; focus(w, c.d0); if c.act.is_valid(): c.act.call()
		while t < len:
			var d := w.get_process_delta_time(); clock += d
			if b.skip:
				b.skip = false
				if b.n < tx.length(): b.n = tx.length()
				else: return
			var u := t / len; var k := lerpf(u, 1.0 - (1.0 - u) * (1.0 - u), .45); var x := breathe(c.a.interpolate_with(c.b, k), c.fov); (w.cam.attributes as CameraAttributesPractical).dof_blur_far_distance = lerpf(c.d0, c.d1, k) + .55
			w.cam.global_transform = x; w.cam_over = [x, c.fov]; w.cam.fov = c.fov
			if w.inside: w.inside.dark_peek = true; w.inside.see(x.origin, w.player.global_position, d)
			await w.get_tree().process_frame; t += w.get_process_delta_time()

static func run(w: World) -> void:
	G.s.min = 17.2 * 60; var pl: Player = w.player; pl.visible = true; pl.dress(); await w.go_in("costless", w.town.places.costless, 0, -1, false, false); w.busyact = true; w.live = false; Au.music("sad"); var o := World.IN; var h := pl.h; clock = randf() * 20.0
	if h is Hero: h.look = h.look.duplicate(true); h.look.get_or_add("fit", {}).bag = 1; (h as Hero).fit() # his bag's in the staff room
	var till := stand(w); var cust: Human = w.inside.people[2]; cust.position = SPOT + Vector3(.98, 0, 1.36); cust.rotation.y = .25; cust.hold("phone"); cust.play("phone"); for i in w.inside.people.size(): var q: Human = w.inside.people[i]; if i != 2 and q.position.distance_to(SPOT + Vector3(-.6, 0, 1.9)) < 1.9: q.position += Vector3(4.6, 0, 1.2)
	var drawer := w.inside._mesh([[Street.raw("rooms", "till_dr"), Transform3D.IDENTITY]]); if drawer.get_parent() == null: w.inside.add_child(drawer)
	var home := Plan.xf(-2.2, 3.35, 90); drawer.transform = home
	var bal := Label3D.new(); bal.text = "£8.45"; bal.font = UI.F_TITLE; bal.font_size = 64; bal.outline_size = 0; bal.pixel_size = .00042; bal.modulate = Color("0c1a24"); bal.no_depth_test = false; bal.double_sided = false
	var b := Bars.new(); b.place = "FRESH & SAVE SUPERMARKET, WEYMOUTH.  17:12"; b.set_anchors_preset(Control.PRESET_FULL_RECT); b.set_meta("film", true); UI._open(b); UI.open_wipe(); h.express("tired"); var P := func(n: String, s := 0.0) -> void: h.play(n, 1.0, true); h.ap.play(h.ap.current_animation, 0.0); h.ap.seek(s, true)
	await say(w, b, "Beep.", [Cut.new(at(.40, 1.60, .98), at(-.10, 1.02, .42), at(.30, 1.56, .97), at(-.09, 1.02, .42), 30, 1.0, P.bind("scan", .35)), Cut.new(at(4.4, 2.5, 4.1), at(.2, 1.0, -.6), at(3.7, 2.25, 3.9), at(.2, 1.05, -.5), 40, 1.1)], 2.6)
	await say(w, b, "Eight hours of beep. Ten pounds forty-two for each one of them.", [Cut.new(at(.62, 1.44, 1.72), at(-.03, 1.38, .1), at(.50, 1.44, 1.50), at(-.03, 1.41, .1), 30, 1.0, P.bind("scan", 2.9))])
	await say(w, b, "\"Unexpected item in the bagging area.\" Yeah. Me. Every fucking day.", [Cut.new(at(.42, 1.10, 1.02), at(.02, 1.42, .16), at(.34, 1.08, .92), at(.02, 1.41, .18), 34, 1.0, func() -> void: h.express("miserable"); P.call("till_lean", .8))])
	await say(w, b, "Eight pounds forty-five to my name. Black mould in the bathroom. Rent's gone up again.", [Cut.new(at(.33, 1.62, -.10), at(.055, 1.10, .30), at(.29, 1.58, -.05), at(.055, 1.105, .30), 28, .8, func() -> void: h.hold("phone"); h.express("tired"); P.call("till_phone", .2); h.held.add_child(bal); bal.position = Vector3(-.0335, -.050, 0); bal.rotation = Vector3(0, -PI * .5, PI)), Cut.new(at(-.62, 1.24, 1.20), at(.0, 1.42, .12), at(-.54, 1.26, 1.08), at(.0, 1.42, .12), 31, 1.0)])
	await say(w, b, "Dazza downstairs clears four hundred a night. Off a moped. With a cracked phone.", [Cut.new(at(-1.25, 1.46, .62), at(.0, 1.50, .04), at(-1.12, 1.47, .66), at(.0, 1.51, .04), 25, 1.0, func() -> void: h.hold(""); h.express("think"); P.call("till_glance", .3))])
	await say(w, b, "That till's got more in it than I've had in my whole life. Camera's been broken since March.", [Cut.new(at(1.30, 1.46, -.10), at(.60, 1.02, .12), at(1.20, 1.43, -.06), at(.60, 1.02, .12), 34, 1.0, func() -> void: h.express("think"); P.call("till_cash", 0.0); Au.play("till", 1.0, -4); w.create_tween().tween_property(drawer, "position", drawer.position + Vector3(0, 0, -.25), .34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)), Cut.new(at(.46, 1.38, 1.22), at(.05, 1.49, .06), at(.42, 1.39, 1.10), at(.05, 1.50, .06), 29, 1.1)])
	await say(w, b, "Or there's the college. Priya says anyone can go. Read the right books. Get properly, boringly rich.", [Cut.new(o + Vector3(3.35, 1.62, 4.75), o + Vector3(5.25, 1.36, 3.25), o + Vector3(3.55, 1.60, 4.55), o + Vector3(5.25, 1.38, 3.25), 27, 1.0, func() -> void: drawer.position = home.origin; (w.inside.folk.priya as Human).emote(1.0))])
	await say(w, b, "Something's got to change, though. Before I turn into the beep.", [Cut.new(at(-.16, 1.40, 1.20), at(.0, 1.44, .10), at(-.06, 1.46, .86), at(.0, 1.51, .06), 30, 1.0, func() -> void: h.express("tired"); P.call("till_up", .4); w.get_tree().create_timer(2.3).timeout.connect(func() -> void: h.express("rest")))], .8)
	if is_instance_valid(bal): bal.queue_free()
	UI._close(b); w.cam.attributes = null; h.flex.feet = true; till.set_process(false); pl.dress()

class Bars extends Control: ## letterbox plus handwritten monologue
	var tx := ""; var n := 0.0; var skip := false; var t := 0.0; var place := ""
	func _process(d: float) -> void: t += d; n += d * 34; queue_redraw()
	func _gui_input(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed: skip = true
	func _draw() -> void:
		var s := size; var h := s.y * .105; draw_rect(Rect2(0, 0, s.x, h), Color.BLACK); draw_rect(Rect2(0, s.y - h * 1.5, s.x, h * 1.5), Color.BLACK); draw_colored_polygon(PackedVector2Array([Vector2(0, h), Vector2(s.x, h), Vector2(s.x, h + 5), Vector2(0, h + 12)]), UI.ACID); var w := minf(s.x - 120, 1000.0)
		draw_multiline_string(UI.F_HAND, Vector2((s.x - w) * .5, s.y - h * .86), tx.substr(0, int(n)), HORIZONTAL_ALIGNMENT_CENTER, w, 30, 2, UI.PAPER)
		if place != "": var a := clampf(t, 0, 1); draw_string(UI.F_TITLE, Vector2(UI.margin(), h * .72), place, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(UI.ACID, a))
