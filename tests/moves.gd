extends Node3D
## Moves as strips, eight moments each. CLIPS: names  Y: which way he faces (degrees)  OUT: file  HOW: kit or not
func _ready() -> void:
	PitchMoves.lend(); PitchMoves.lend(CricMoves.LEN); PitchMoves.lend(RugMoves.LEN); PitchMoves.lend(GolfMoves.LEN); var names := OS.get_environment("CLIPS").split(","); var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("6f9a5e"); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color("c0c8dc"); add_child(e)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-50, 30, 0); s.shadow_enabled = true; add_child(s); var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; var n := 8; cam.size = names.size() * 2.35; cam.position = Vector3((n - 1) * .9, 1.0 - (names.size() - 1) * 1.17, 20); add_child(cam); cam.current = true; var r := RandomNumberGenerator.new(); r.seed = 5; var hs := []
	for j in names.size():
		var fl := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(40, .05, 1.7); fl.mesh = bm; fl.position = Vector3(6, -j * 2.35 - .025, 0); fl.material_override = Toys.flat(Color("5d8a4c")); add_child(fl)
		for i in n:
			var h := Human.make(Pitch.look(r, {a = "3f6fae", b = "e6e2d8", c = "e6e2d8", s = "3f6fae", pat = 0}, i, false) if OS.get_environment("HOW") == "" else Look.random(r), 0); add_child(h); h.position = Vector3(i * 1.8, -j * 2.35, 0); h.rotation_degrees.y = float(OS.get_environment("Y") if OS.has_environment("Y") else "70"); hs.append([h, names[j], float(i) / (n - 1)])
	await get_tree().process_frame
	for q in hs: var h: Human = q[0]; h.play(q[1], 1.0, true); h.ap.seek(q[2] * h.ap.current_animation_length * .999, true); h.ap.pause()
	for i in 6: await get_tree().process_frame
	for q in hs: (q[0] as Human).ap.seek(q[2] * (q[0] as Human).ap.current_animation_length * .999, true)
	for q in hs:
		if (q[1] as String).begins_with("c_") and not q[1] in ["c_bowl", "c_four", "c_six", "c_out", "c_crouch", "c_bails", "c_miss"]: var b := CricMoves.bat(); add_child(b); CricMoves.put(b, q[0]); CricMoves.pads(q[0])
		if (q[1] as String).begins_with("g_"): var gc := GolfMoves.club("putt" if q[1] in ["g_putt", "g_pback", "g_ptap"] else "iron"); add_child(gc); GolfMoves.put(gc, q[0], q[1], q[2])
		if (q[1] as String) in ["r_run", "r_fend", "r_fall", "r_try", "r_lie", "r_catch"]: var b := RugMoves.ball(); add_child(b); var X: Transform3D = q[0].skel.global_transform; b.global_position = ((X * (q[0].skel.get_bone_global_pose(7) * Vector3(0, -.09, 0))) + (X * (q[0].skel.get_bone_global_pose(10) * Vector3(0, -.09, 0))) * float(not q[1] in ["r_run", "r_fend"])) / (1.0 if q[1] in ["r_run", "r_fend"] else 2.0)
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(OS.get_environment("OUT")); get_tree().quit()
