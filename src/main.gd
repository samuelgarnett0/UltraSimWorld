class_name Main
extends Node
## Boot, title, character creation, opening cutscene, and hand-over to the world.
static var me: Main
var world: World; var title_on := false; var booted := false

func _ready() -> void:
	me = self; UI.hud.visible = false; get_tree().root.size_changed.connect(func(): UI.pad.reset()); var ld := Loading.new(); ld.set_anchors_preset(Control.PRESET_FULL_RECT); UI.menus.add_child(ld)
	for i in 4: await get_tree().process_frame
	world = World.new(); add_child(world); world.build(); ld.p = .4; await get_tree().process_frame; await world.populate(func(x): ld.p = .4 + x * .6); ld.p = 1.0; await get_tree().process_frame
	await UI.close_wipe(); ld.queue_free()
	booted = true
	if get_parent() != get_tree().root: return
	var last := Crumbs.wake(); Crumbs.drop("on the title screen"); title()
	if last != "": await get_tree().create_timer(1.4).timeout; await UI.note("It closed itself last time", last + "\n\nSorry. A picture of this page helps get it fixed. It is also under Settings, LAST CRASH.", UI.BLUE)
static func quit_to_title() -> void: me.get_tree().reload_current_scene()
func _exit_tree() -> void:
	G.running = false; G.world = null; G.town = null; UI.depth = 0; UI.hud.visible = false
	for c in UI.menus.get_children(): c.queue_free()

func _notification(n: int) -> void:
	if n == NOTIFICATION_WM_GO_BACK_REQUEST:
		var top: Node = null
		for c in UI.menus.get_children(): if c.has_meta("back") and not c.is_queued_for_deletion(): top = c
		if top: (top.get_meta("back") as Callable).call()
		elif UI.depth == 0 and world and world.live: UI.pad.hit.phone = true

class Loading extends Control:
	var p := 0.0; var t := 0.0; var tip: String = ["Nobody in Weymouth has ever used an umbrella twice.", "Dirty cash can't buy a house. Launderettes exist for a reason.", "A degree takes weeks. A sentence takes months.", "Sneak up behind people. What you do next is up to you.", "The library is warm, free and nobody hits you in it."].pick_random()
	func _process(d: float) -> void: t += d; queue_redraw()
	func _draw() -> void: var s := size; draw_rect(Rect2(Vector2.ZERO, s), UI.NAVY); UI.dots(self, Rect2(0, s.y * .5, s.x, s.y * .5), Color(UI.BLUE, .5), 24); UI.ransom(self, "LOADING", Vector2(UI.margin() + 10, s.y - 96), 64, 3); UI.slab(self, Rect2(UI.margin() + 10, s.y - 70, s.x * .5, 12), UI.INK, 4); UI.slab(self, Rect2(UI.margin() + 10, s.y - 70, maxf(6, s.x * .5 * p), 12), UI.ACID, 4); draw_string(UI.F_HAND, Vector2(UI.margin() + 10, 70), tip, HORIZONTAL_ALIGNMENT_LEFT, s.x - 80, 30, UI.PAPER)

class Title extends Control: ## Aethel on the right, the name on black slabs with cyan edges, the harbour going by behind
	var t := 0.0; var st: UI.Stage
	func _ready() -> void: st = UI.Stage.new(G.save_look(), true); st.vp.size = Vector2i(1250, 1350); st.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(st)
	func _process(d: float) -> void: t += d; var s := size; var e := 1.0 - pow(1.0 - clampf(t * 1.3 - .25, 0, 1), 3); var sw := minf(s.x * .60, s.y * .98); st.size = Vector2(sw, minf(s.y * 1.04, sw * 1.08)); st.position = Vector2(s.x - sw * (.96 if s.x > s.y * 1.4 else .90) - UI.margin() * .3 + (1.0 - e) * 260.0, s.y - st.size.y + 4.0); queue_redraw()
	func _word(tx: String, y: float, sz: int, e: float, col: Color) -> void:
		var x := UI.margin() + 14.0; var w := UI.F_TITLE.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x; UI.bar(self, Rect2(0, y, (x + w + 44) * e, sz * 1.16), Color(0, 0, 0, .97), 1, UI.ACID); draw_string(UI.F_TITLE, Vector2(x - (1.0 - e) * 200.0, y + sz * .97), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, Color(col, e))
	func _draw() -> void:
		var s := size; var e := 1.0 - pow(1.0 - clampf(t * 1.6, 0, 1), 3); draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(s.x * .60 * e, 0), Vector2(s.x * .36 * e, s.y), Vector2(0, s.y)]), Color(UI.NAVY, .86)); draw_colored_polygon(PackedVector2Array([Vector2(s.x * .60 * e, 0), Vector2(s.x * .60 * e + 10, 0), Vector2(s.x * .36 * e + 5, s.y), Vector2(s.x * .36 * e, s.y)]), UI.ACID)
		UI.dots(self, Rect2(0, s.y * .62, s.x * .38 * e, s.y * .38), Color(UI.BLUE, .30), 22); var z := clampf(minf(s.x / 1280.0, s.y / 720.0), .62, 1.3); var y := s.y * .07; var q := func(o: float) -> float: return 1.0 - pow(1.0 - clampf(t * 1.9 - o, 0, 1), 3)
		_word("ULTRA", y, int(104 * z), q.call(.15), UI.PAPER); _word("SIM WORLD", y + 128 * z, int(104 * z), q.call(.35), UI.ACID); _word("Skint in Weymouth. For now.", y + 262 * z, int(27 * z), q.call(.6), UI.PAPER)

func title() -> void:
	G.s = G.fresh(); G.running = false; G.s.min = 19.1 * 60; world.dn.apply(19.1, Vector3(120, 0, 0)); world.player.visible = false; world.cam_over = [Transform3D.IDENTITY, 50.0]; title_on = true; Au.music("menu"); var ti := Title.new(); ti.set_anchors_preset(Control.PRESET_FULL_RECT); ti.mouse_filter = Control.MOUSE_FILTER_IGNORE; UI.menus.add_child(ti); UI.open_wipe()
	var pick := [-1]; var bs := []; var y := 0; var opts := ["CONTINUE", "NEW LIFE", "SETTINGS"] if G.has_save() else ["NEW LIFE", "SETTINGS"]
	for o in opts:
		var b := UI.Btn.new(o); b.big = 38; b.size = Vector2(330, 72); b.col = UI.ACID if y == 0 else UI.PAPER; ti.add_child(b); var k := y; b.pressed.connect(func(): if pick[0] < 0: Au.play("ok"); pick[0] = k); bs.append(b); y += 1
	while true:
		pick[0] = -1
		while pick[0] < 0:
			for i in bs.size(): bs[i].position = Vector2(UI.margin() + 14 - i * 8, ti.size.y - 24 - (bs.size() - i) * 80)
			await get_tree().process_frame
		var c: String = opts[pick[0]]
		if c == "SETTINGS": await _title_settings(); continue
		if c == "NEW LIFE" and G.has_save() and not await UI.yes("Start again?", "This replaces your current life as soon as the new one saves.", "NEW LIFE", "GO BACK"): continue
		await UI.close_wipe(); ti.queue_free(); title_on = false; world.cam_over = null
		if c == "CONTINUE" and G.load_save(): resume()
		else: new_life()
		return
func _title_settings() -> void: await Prefs.run(world, true)
func _process(d: float) -> void:
	if title_on: # slow drift along the seafront at dusk
		var t := Time.get_ticks_msec() * .001; var z := 60.0 + sin(t * .03) * 90.0; var p := Town.shore(z, 26.0, 9.5 + sin(t * .11)); world.cam_over = [Transform3D(Basis.IDENTITY, p).looking_at(p + Vector3(-58, -2.6, -64), Vector3.UP), 50.0]
		if world.cam.global_position.distance_to(p) > 5: world.cam.global_transform = world.cam_over[0]
		world._camera(d); world.dn.follow(d, 19.1, p)

func resume() -> void:
	Crumbs.drop("opening the save: getting dressed"); world.player.visible = true; world.player.dress(); Crumbs.drop("opening the save: the car"); world.refresh_car(); world._find_taken(); world.live = true; var p := Vector3(G.s.pos[0], G.s.pos[1], G.s.pos[2])
	Crumbs.drop("opening the save at %d, %d" % [int(p.x), int(p.z)])
	if p.length() < 1 or p.y > 100 or Crumbs.opening: Crumbs.opening = false; world.start(true) # it would not open where he was last time: start him at home instead
	else: world.start(false); world.place(p + Vector3(0, .3, 0))
	await UI.open_wipe(); UI.toast("Back in Weymouth. %s" % G.clock()); await get_tree().create_timer(4.0).timeout; if Crumbs.at.begins_with("opening"): Crumbs.drop("walking about")
func new_life() -> void:
	G.s = G.fresh(); G.wanted = 0; G.charges.clear(); UI.open_wipe(); G.become(await Origin.who()); Origin.give(await Origin.run())
	await UI.close_wipe(); await intro()

# ------------------------------------------------------------ opening
func intro() -> void:
	Outfit.put("work"); await Opening.run(world); var pl: Player = world.player; var nm: String = G.s.name
	var r: int = await UI.talk(nm.to_upper(), ["So what's it going to be, %s?" % nm], {look = G.s.look, mood = -1.0, anim = "sad", choices = ["Books. I'm getting out of here clean.", "Dazza. I'm done being skint.", "Money. A business, a house, the lot.", "Fuck knows. Let's see what happens."]}); r = clampi(r, 0, 3)
	G.s.path = ["MIND", "STREET", "MONEY", "STORY"][r]; await UI.splash("Skint in Weymouth", ["Knowledge is power. Power is money.", "Crime pays. Until it doesn't.", "Somebody's got to own this town.", "One day at a time."][r], [UI.TEAL, UI.CORAL, UI.ACID, UI.BLUE][r], 2.6)
	await UI.close_wipe(); world.cam_over = null; G.s.day = 0; G.s.min = 17.25 * 60; G.s.cash = 8.45 + float(G.s.flags.get("nan", 0)); G.s.flags.onshift = 0; G.s.bag = G.s.get("bag", {}); G.s.track = "clockout"; world._drop_inside(); world.busyact = false; Rides.give("wreck", Vector3(-5.6, 0, 80.6)); G.s.ride.y = PI * .5; world.rides.refresh(); world.start(false); world.place(Vector3(-2.5, 0, 79.8)); world.cam_yaw = PI; world.cam_pitch = 0.0; pl.rotation.y = PI; pl.h.emote(0); UI.hud.visible = UI.depth == 0; G.save(); await UI.open_wipe()
	await UI.note("Monday, quarter past five", "Out the front for some air. Forty-five minutes of the shift left.\n\nLeft thumb walks, right side of the screen looks around. What you can do shows up bottom right. Tap a person or a car to choose them.\n\nYour bike is by the wall. It's three hours home on foot.", UI.TEAL); G.running = true; UI.pad.tip("Follow the blue marker", 7)
