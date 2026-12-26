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
	title()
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
	func _ready() -> void: st = UI.Stage.new(Look.lead(), true); st.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(st)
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
func _title_settings() -> void:
	while true:
		var S: Dictionary = G.settings; var i := await UI.menu("Settings", [{t = "MUSIC", right = "%d%%" % int(S.music * 100), bar = S.music}, {t = "SOUND", right = "%d%%" % int(S.sfx * 100), bar = S.sfx}, {t = "GRAPHICS", right = ["LOW", "MEDIUM", "HIGH"][S.quality]}, {t = "CREDITS"}], {hue = UI.BLUE})
		match i:
			-1: return
			0: S.music = 0.0 if S.music >= .99 else minf(1, snappedf(S.music + .2, .1))
			1: S.sfx = 0.0 if S.sfx >= .99 else minf(1, snappedf(S.sfx + .2, .1))
			2: S.quality = (S.quality + 1) % 3; world.quality()
			3: await UI.note("Credits", "Made with Godot Engine (MIT licence). Fonts: Anton, Barlow and Permanent Marker, open licences. Weymouth and everybody in it are made up. 18+: strong language, violence, drugs, crime and gambling. If gambling stops being fun in real life, GamCare is free on 0808 8020 133.")
		G.save_settings(); Au.vol()
func _process(d: float) -> void:
	if title_on: # slow drift along the seafront at dusk
		var t := Time.get_ticks_msec() * .001; var z := 60.0 + sin(t * .03) * 90.0; var p := Vector3(Town.esp(z) + 26, 9.5 + sin(t * .11), z); world.cam_over = [Transform3D(Basis.IDENTITY, p).looking_at(p + Vector3(-58, -2.6, -64), Vector3.UP), 50.0]
		if world.cam.global_position.distance_to(p) > 5: world.cam.global_transform = world.cam_over[0]
		world._camera(d); world.dn.apply(19.1, p)

func resume() -> void:
	world.player.visible = true; world.player.dress(); world.refresh_car(); world.live = true; var p := Vector3(G.s.pos[0], G.s.pos[1], G.s.pos[2])
	if p.length() < 1 or p.y > 100: world.start(true)
	else: world.start(false); world.place(p + Vector3(0, .3, 0))
	await UI.open_wipe(); UI.toast("Back in Weymouth. %s" % G.clock())
func new_life() -> void:
	G.s = G.fresh(); G.wanted = 0; G.charges.clear(); UI.open_wipe(); var ks := DB.TRAITS.keys(); var it := []
	for k in ks: var o := []; for q in DB.TRAITS[k][2]: o.append("%s %d" % [DB.SKILLS[q][0], _lv(DB.TRAITS[k][2][q])]); it.append({t = DB.TRAITS[k][0].to_upper(), sub = "%s  %s" % [DB.TRAITS[k][1], ", ".join(o)]})
	var i: int = maxi(0, await UI.menu("How did you grow up?", it, {back = false, look = G.s.look, hue = UI.TEAL, sub = "A head start, not a destiny.", w = .58, plain = true})); G.s.origin = ks[i]
	for q in DB.TRAITS[ks[i]][2]: G.s.xp[q] = float(DB.TRAITS[ks[i]][2][q])
	await UI.close_wipe(); await intro()
func _lv(x: float) -> int: return int(pow(x / 30.0, 1.0 / 1.9) + 1.00001)

# ------------------------------------------------------------ opening
class Bars extends Control: ## letterbox plus handwritten monologue
	var tx := ""; var n := 0.0; var skip := false; var t := 0.0; var place := ""
	func _process(d: float) -> void: t += d; n += d * 34; queue_redraw()
	func _gui_input(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed: skip = true
	func _draw() -> void:
		var s := size; var h := s.y * .13; draw_rect(Rect2(0, 0, s.x, h), Color.BLACK); draw_rect(Rect2(0, s.y - h * 1.5, s.x, h * 1.5), Color.BLACK); draw_colored_polygon(PackedVector2Array([Vector2(0, h), Vector2(s.x, h), Vector2(s.x, h + 5), Vector2(0, h + 12)]), UI.ACID); var w := minf(s.x - 120, 1000.0)
		draw_multiline_string(UI.F_HAND, Vector2((s.x - w) * .5, s.y - h * .92), tx.substr(0, int(n)), HORIZONTAL_ALIGNMENT_CENTER, w, 30, 2, UI.PAPER)
		if place != "": var a := clampf(t, 0, 1); draw_string(UI.F_TITLE, Vector2(UI.margin(), h * .72), place, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(UI.ACID, a))
func _line(b: Bars, tx: String, from: Transform3D, to: Transform3D, fov := 34.0) -> void:
	b.tx = tx; b.n = 0; b.skip = false; var t := 0.0; var dur := maxf(2.6, tx.length() / 34.0 + 1.7)
	if not UI.auto.is_empty(): dur = .05
	while t < dur:
		if b.skip:
			if b.n < tx.length(): b.n = tx.length(); b.skip = false
			else: break
		var k := smoothstep(0.0, 1.0, minf(1, t / dur)); world.cam.global_transform = from.interpolate_with(to, k); world.cam_over = [world.cam.global_transform, fov]; world.cam.fov = fov; await get_tree().process_frame; t += get_process_delta_time()
func _look(p: Vector3, at: Vector3) -> Transform3D: return Transform3D(Basis.IDENTITY, p).looking_at(at, Vector3.UP)
func intro() -> void:
	G.s.min = 17.2 * 60; var pl: Player = world.player; pl.visible = true; pl.dress(); await world.go_in("costless", world.town.places.costless, 0, -1, false, false); world.busyact = true; world.live = false; Au.music("sad"); var o := World.IN
	pl.global_position = o + Vector3(-2.3, 0, 2.5); pl.rotation.y = PI; pl.h.play("scan"); pl.h.emote(-1.0); G.s.look = G.s.look; var cust: Human = world.inside.people[2]; cust.position = Vector3(-2.3, 0, 4.7); cust.rotation.y = 0; cust.play("phone"); var b := Bars.new(); b.place = "FRESH & SAVE SUPERMARKET, WEYMOUTH.  17:12"; b.set_anchors_preset(Control.PRESET_FULL_RECT); UI._open(b); UI.open_wipe(); var me_p := o + Vector3(-2.3, 1.45, 2.5); var nm: String = G.s.name
	await _line(b, "Beep.", _look(o + Vector3(-7.5, 3.4, 7.2), o + Vector3(-1, .8, 0)), _look(o + Vector3(-5.6, 2.6, 6.6), o + Vector3(-1.6, 1, 1.4)), 46)
	await _line(b, "Eight hours of beep. Ten pounds forty-two for each one of them.", _look(me_p + Vector3(1.5, .35, 2.1), me_p), _look(me_p + Vector3(.9, .25, 1.9), me_p + Vector3(0, .05, 0)), 30)
	pl.h.play("sad"); await _line(b, "\"Unexpected item in the bagging area.\" Yeah. Me. Every fucking day.", _look(me_p + Vector3(-.25, .12, 1.15), me_p + Vector3(0, .1, 0)), _look(me_p + Vector3(-.1, .1, .9), me_p + Vector3(0, .12, 0)), 32)
	await _line(b, "Eight pounds forty-five to my name. Black mould in the bathroom. Rent's gone up again.", _look(me_p + Vector3(1.8, 1.2, 3.8), me_p), _look(me_p + Vector3(-1.2, .5, 2.6), me_p), 36)
	pl.h.play("idle"); await _line(b, "Dazza downstairs clears four hundred a night. Off a moped. With a cracked phone.", _look(me_p + Vector3(-1.0, .0, 1.6), me_p + Vector3(.15, .05, 0)), _look(me_p + Vector3(-.7, .05, 1.35), me_p + Vector3(.1, .08, 0)), 32)
	await _line(b, "That till's got more in it than I've had in my whole life. Camera's been broken since March.", _look(me_p + Vector3(.7, .3, -1.6), o + Vector3(-2.3, 1.0, 3.2)), _look(me_p + Vector3(.35, .5, -1.0), o + Vector3(-2.3, 1.1, 2.7)), 44)
	await _line(b, "Or there's the college. Priya says anyone can go. Read the right books. Get properly, boringly rich.", _look(o + Vector3(1.6, 1.9, 5.2), o + Vector3(4.9, 1.35, 2.5)), _look(o + Vector3(2.8, 1.7, 4.9), o + Vector3(4.9, 1.4, 2.5)), 34)
	pl.h.play("scan"); await _line(b, "Something's got to change, though. Before I turn into the beep.", _look(me_p + Vector3(.35, .1, 1.3), me_p + Vector3(0, .1, 0)), _look(me_p + Vector3(.12, .12, .78), me_p + Vector3(0, .14, 0)), 32); UI._close(b)
	var r: int = await UI.talk(nm.to_upper(), ["So what's it going to be, %s?" % nm], {look = G.s.look, mood = -1.0, anim = "sad", choices = ["Books. I'm getting out of here clean.", "Dazza. I'm done being skint.", "Money. A business, a house, the lot.", "Fuck knows. Let's see what happens."]}); r = clampi(r, 0, 3)
	G.s.path = ["MIND", "STREET", "MONEY", "STORY"][r]; await UI.splash("Skint in Weymouth", ["Knowledge is power. Power is money.", "Crime pays. Until it doesn't.", "Somebody's got to own this town.", "One day at a time."][r], [UI.TEAL, UI.CORAL, UI.ACID, UI.BLUE][r], 2.6)
	await UI.close_wipe(); world.cam_over = null; G.s.day = 4; G.s.min = 17.25 * 60; G.s.cash = 8.45; G.s.flags.onshift = 4; G.s.track = "clockout"; world._drop_inside(); world.busyact = false; world.start(false); world.place(Vector3(-2.5, 0, 79.8)); world.cam_yaw = PI; world.cam_pitch = 0.0; pl.rotation.y = PI; pl.h.emote(0); UI.hud.visible = UI.depth == 0; G.save(); await UI.open_wipe()
	await UI.note("Friday, quarter past five", "Out the front for some air. Forty-five minutes of the shift left.\n\nLeft thumb walks, right side of the screen looks around. What you can do shows up bottom right.\n\nFinish the shift, clock out early, or walk off. It's your life.", UI.TEAL); G.running = true; UI.pad.tip("Follow the blue marker", 7)
