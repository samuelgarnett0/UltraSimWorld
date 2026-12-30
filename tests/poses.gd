extends Node3D
## Aethel alone, through a clip: one row per clip, evenly spaced moments. C = clip,clip  N = moments  Y = turn  CAM = distance,height,fov
func E(n: String, d: String) -> String: return OS.get_environment(n) if OS.has_environment(n) else d
func her() -> Dictionary:
	var l := Look.lead(int(E("SEX", "0"))); if not l.has("fit"): l.fit = {}
	for q in E("WEAR", "").split(",", false): l.fit[q.split(":")[0]] = int(q.split(":")[1])
	return l
func _ready() -> void:
	get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA; var sky := DayNight.new(); add_child(sky); sky.apply(14.0, Vector3.ZERO)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 60); fl.mesh = pm; var sm := StandardMaterial3D.new(); sm.albedo_color = Color("c4b8a6"); sm.roughness = 1.0; fl.material_override = sm; add_child(fl)
	var cl := E("C", "idle").split(","); var n := int(E("N", "6")); var cam := E("CAM", "4.6,1.0,26").split(","); var gap := float(E("GAP", "1.1")); var hs := []; var up := float(E("UP", "2.2"))
	for r in cl.size():
		var h := Human.make(her(), 0); add_child(h); hs.append(h); h.position = Vector3(0, 0, 0); h.visible = false; h.rotation_degrees.y = float(E("Y", "0"))
	var ya := deg_to_rad(float(E("Y", "0"))); for h in hs: h.rotation.y = 0.0
	var c := Camera3D.new(); add_child(c); c.fov = float(cam[2]); c.position = Vector3(-sin(ya) * float(cam[0]), float(cam[1]) + .05 + float(E("TILT", "0")), -cos(ya) * float(cam[0])); c.look_at(Vector3(0, float(cam[1]), 0)); c.near = .1; c.current = true
	if OS.has_environment("BOX"):
		for e in E("BOX", "").split(";"): var q := e.split(","); var m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(float(q[3]), float(q[4]), float(q[5])); m.mesh = bm; var x := StandardMaterial3D.new(); x.albedo_color = Color("6f8ea5"); m.material_override = x; add_child(m); m.position = Vector3(float(q[0]), float(q[1]), float(q[2])); m.rotation.y = 0
	for i in 3: await get_tree().process_frame
	if OS.has_environment("HOP"): # top, far ground, reach
		var q := E("HOP", "").split(","); var m := Act.window_in(float(q[0]), float(q[1])) if OS.has_environment("WIN") else Act.hop(float(q[0]), float(q[1]), float(q[2])); var h: Human = hs[0]; h.visible = true; h.once("over", m.anim); h.ap.play("own/over", 0.0); h.ap.speed_scale = 0.0; print("LOG hop ", m.len, " land ", m.land)
		for e in ([[0.0, float(q[0]) + 1.03 + .2, -.05, 2.4, .4, .10], [-.96, float(q[0]) + .5, -.05, 1.0, 1.1, .10]] if OS.has_environment("WIN") else []) + [[0.0, float(q[0]) * .5 - .0, -.05, float(E("WALL", "1.0")), float(q[0]), .10], [0.0, float(q[1]) - .5, -5.05, 6.0, 1.0, 10.0]]: var w := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(e[3], e[4], e[5]); w.mesh = bm; var x := StandardMaterial3D.new(); x.albedo_color = Color("9a7a5a") if e[5] < 1.0 else Color("8fa47a"); w.material_override = x; add_child(w); w.position = Vector3(e[0], e[1], e[2])
		for i in n:
			var t: float = m.len * i / (n - 1.0); var f: float = minf(t * 30.0, m.root.size() - 1.01); h.ap.seek(t, true); h.position = (m.root[int(f)] as Vector3).lerp(m.root[int(f) + 1], f - int(f)); for k in 3: await get_tree().process_frame
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/po_%s_%d.png" % [cl[0], i])
		get_tree().quit(); return
	if OS.has_environment("THEN"): # C into THEN, played for real: N pictures, STEP apart
		var h: Human = hs[0]; h.visible = true; h.play(cl[0], 1.0, true); for i in 70: await get_tree().process_frame
		h.play(E("THEN", "")); if E("THEN", "") == "idle": h.ap.play(h._clip("idle"), .35)
		RenderingServer.render_loop_enabled = false
		for i in n: # needs --fixed-fps
			for k in int(float(E("STEP", ".08")) * 60.0): await get_tree().process_frame
			RenderingServer.render_loop_enabled = true; await get_tree().process_frame; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/po_then_%d.png" % i); RenderingServer.render_loop_enabled = false
		get_tree().quit(); return
	for r in cl.size():
		if OS.has_environment("HOLD"): hs[r].hold(E("HOLD", ""))
		if OS.has_environment("MASK"): (hs[r] as Hero).mask(true)
		var h: Human = hs[r]; h.visible = true; h.play(cl[r], 1.0, true); h.ap.speed_scale = 0.0
		for i in n:
			h.ap.seek((float(i) + .0) / maxi(1, n - (0 if h.ap.get_animation(h.ap.current_animation).loop_mode == Animation.LOOP_LINEAR else 1)) * h.ap.current_animation_length, true); for k in 4: await get_tree().process_frame
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/po_%s_%d.png" % [cl[r], i])
		print("LOG ", cl[r], " ", h.ap.current_animation_length); h.visible = false
	get_tree().quit()
