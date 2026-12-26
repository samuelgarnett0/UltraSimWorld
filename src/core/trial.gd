class_name Trial
extends RefCounted
## The phone test: a minute and a half on a busy street, switching one thing off at a time and timing it, then seeing what an ordinary minute draws from the battery.
## The last page is made to be photographed and sent back.
const SPOT := Vector3(0, 0, 20); const SECS := 3.2; const SETTLE := 1.3
static var rows := []
static func run(w: World, quick := 1.0) -> Array:
	var P := Pace.me; var vp := w.get_viewport(); var dn := w.dn; var pl := w.player; var was := [pl.global_position, w.cam_yaw, w.cam_pitch, 0.0, UI.hud.visible, G.settings.cool, dn.rainy, dn.wet]; rows = []
	var hour := G.h(); w.place(SPOT); w.cam_yaw = 0.0; w.cam_pitch = -.10; dn.rainy = 0.0; dn.wet = 0.0; w.busyact = true; UI.hud.visible = false; P.trial = true; P.fresh(); G.settings.cool = false; G.running = false
	var tag := CanvasLayer.new(); tag.layer = 118; w.add_child(tag); var bg := ColorRect.new(); bg.color = Color(0, 0, 0, .72); tag.add_child(bg); var l := UI.label("", UI.F_BODY, 24, UI.PAPER); tag.add_child(l); l.position = Vector2(34, 44); bg.position = Vector2(18, 36); bg.size = Vector2(620, 46)
	var steps := [["Everything on", Callable(), Callable()],
		["Shadows", func(): dn.sun.shadow_enabled = false, func(): dn.sun.shadow_enabled = true],
		["Pen lines", func(): dn.ink.visible = false, func(): dn.ink.visible = true],
		["Edge smoothing", func(): vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED, func(): w.quality()],
		["Colour grade", func(): dn.env.adjustment_enabled = false, func(): dn.env.adjustment_enabled = true],
		["People", func(): _folk(w, false), func(): _folk(w, true)],
		["Aethel", func(): pl.h.visible = false; pl.h.process_mode = Node.PROCESS_MODE_DISABLED, func(): pl.h.visible = true; pl.h.process_mode = Node.PROCESS_MODE_INHERIT],
		["Cars", func(): _cars(w, false), func(): _cars(w, true)],
		["Full size (against 70%)", func(): vp.scaling_3d_scale = .70, func(): P.fit()],
		["The whole town", func(): vp.disable_3d = true, func(): vp.disable_3d = false]]
	Engine.max_fps = 0; await _wait(w, 2.0 * quick)
	for i in steps.size():
		var q: Array = steps[i]; l.text = "PHONE TEST   %d of %d   %s" % [i + 1, steps.size() + 3, q[0]]; if q[1].is_valid(): q[1].call()
		var r := await _time(w, SECS * quick, i); rows.append([q[0]] + r); if q[2].is_valid(): q[2].call()
	for q in [["At 60 a second", 60, 1.0], ["At 60, drawn at 80%", 60, .8], ["At 30 a second", 30, 1.0]]:
		l.text = "PHONE TEST   %d of %d   Battery: %s" % [rows.size() + 1, steps.size() + 3, q[0]]; Engine.max_fps = q[1]; P.fit(); if q[2] < 1.0: vp.scaling_3d_scale = q[2]
		rows.append([q[0]] + await _time(w, 8.0 * quick, 0))
	P.trial = false; G.settings.cool = was[5]; G.running = true; w.busyact = false; tag.queue_free(); P._fps = 0; P.fresh(); w.place(was[0]); w.cam_yaw = was[1]; w.cam_pitch = was[2]; dn.rainy = was[6]; dn.wet = was[7]; UI.hud.visible = was[4]
	return rows
static func _wait(w: World, s: float) -> void: await w.get_tree().create_timer(s, true, false, true).timeout
## [pictures a second, picture ms, main thread ms, all threads ms, milliamps, slowest frame]
static func _time(w: World, s: float, i: int) -> Array:
	var P := Pace.me; await _wait(w, SETTLE if s > 1.0 else .1); var vr := w.get_viewport().get_viewport_rid(); P.toil.since(); var t0 := Time.get_ticks_usec(); var last := t0; var n := 0; var g := 0.0; var ma := 0.0; var worst := 0.0; var probe := 0.0; var k := 0; var yaw := w.cam_yaw
	while (Time.get_ticks_usec() - t0) * 1e-6 < s:
		await w.get_tree().process_frame; var now := Time.get_ticks_usec(); worst = maxf(worst, (now - last) * .001); probe -= (now - last) * 1e-6; last = now; n += 1; g += RenderingServer.viewport_get_measured_render_time_gpu(vr); w.cam_yaw = yaw + sin((now - t0) * 1e-6 / s * TAU) * .5
		if probe <= 0.0: probe = .5; ma += P.toil.milliamps(); k += 1
	w.cam_yaw = yaw; var u: Array = P.toil.since(); return [n / ((last - t0) * 1e-6), g / n, u[0] / n, u[1] / n, ma / maxi(1, k), worst]
static func _folk(w: World, on: bool) -> void: for h in Human.all: if is_instance_valid(h) and h != w.player.h and w.is_ancestor_of(h): h.visible = on; h.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
static func _cars(w: World, on: bool) -> void: for c in w.find_children("*", "", true, false): if c is Car: c.visible = on

## The page to photograph.
static func show(w: World) -> void:
	var root := Control.new(); UI._open(root); var bd := UI.Backdrop.new(); bd.set_anchors_preset(Control.PRESET_FULL_RECT); bd.title = "Phone test"; bd.hue = UI.BLUE; root.add_child(bd); var done := [false]; UI._back(root, func(): done[0] = true)
	var s := UI.size(); var m := UI.margin(); var y := 118.0; var X := [0.0, .34, .46, .58, .70, .82, .92]; var W := s.x - m * 2.0; var all: Array = rows[0]; var rowh := minf(38.0, (s.y - y - 70.0) / (rows.size() + 1)); var fs := int(clampf(rowh * .58, 13, 21))
	var put := func(t: String, x: float, col: Color) -> void: var l := UI.label(t, UI.F_BODY, fs, col); root.add_child(l); l.position = Vector2(m + W * x, y)
	for i in 7: put.call(["", "FPS", "PICTURE", "GAME", "ALL CORES", "BATTERY", "WORST"][i], X[i], UI.ACID)
	y += rowh
	for i in rows.size():
		var r: Array = rows[i]; var plain: bool = i == 0 or i >= rows.size() - 3
		put.call(r[0] if plain else "Without: " + r[0], 0.0, UI.PAPER); put.call("%d" % roundi(r[1]), X[1], UI.PAPER)
		for j in 3: put.call("%.1f" % r[2 + j] + ("" if plain else "  (%+.1f)" % (r[2 + j] - all[2 + j])), X[2 + j], UI.PAPER if plain or r[2 + j] > all[2 + j] * .93 else UI.ACID)
		put.call("%d mA" % roundi(r[5]) if r[5] > 0.0 else "-", X[5], UI.PAPER); put.call("%.0f" % r[6], X[6], UI.PAPER); y += rowh
	var z := DisplayServer.window_get_size(); put.call("%s   %dx%d   %s   graphics %d   heat %.2f%s   v%s" % [OS.get_model_name(), z.x, z.y, RenderingServer.get_video_adapter_name(), G.settings.quality, Pace.me.room, "   PLUGGED IN" if Pace.me.toil.charging() else "", ProjectSettings.get_setting("application/config/version")], 0.0, UI.ACID)
	while not done[0]: await w.get_tree().process_frame
	UI._close(root)
