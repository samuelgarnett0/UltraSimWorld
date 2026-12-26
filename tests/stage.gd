extends Node3D
## People in the game's own light, without loading the town. WHO=seed,count  H=hour  CAM=distance,height,fov  Y=turn  A=clip  HERO=1  LOOKS=var  RAISE=stand gap  SUN=degrees round  TAG
func E(n: String, d: String) -> String: return OS.get_environment(n) if OS.has_environment(n) else d
func _ready() -> void:
	RenderingServer.global_shader_parameter_set("night", 0.0); get_viewport().msaa_3d = Viewport.MSAA_DISABLED; get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA
	var sky := DayNight.new(); add_child(sky); var hr := float(E("H", "14")); sky.apply(hr, Vector3.ZERO); RenderingServer.global_shader_parameter_set("night", 1.0 if hr > 21.0 or hr < 5.0 else 0.0)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 60); fl.mesh = pm; var fm := ShaderMaterial.new(); fm.shader = Mats.shader("toon") ; var sm := StandardMaterial3D.new(); sm.albedo_color = Color("c4b8a6"); sm.roughness = 1.0; sm.metallic_specular = 0.0; fl.material_override = sm; add_child(fl)
	var who := E("WHO", "3,6").split(","); var n := int(who[1]); var set_ := []; var r := RandomNumberGenerator.new(); r.seed = hash(int(who[0]))
	for i in n: var l := Look.default(); l.merge(Look.random(r), true); set_.append(l)
	if E("LOOKS", "") != "": set_ = str_to_var(E("LOOKS", "")); for i in set_.size(): var l := Look.default(); l.merge(set_[i], true); set_[i] = l
	if E("HERO", "1") == "1": set_.insert(set_.size() / 2, Look.lead())
	var gap := float(E("RAISE", ".85")); var cam := E("CAM", "4.6,1.0,26").split(","); var y := float(E("Y", "0")); var clips := E("A", "idle").split(","); var hs := []; var sd := float(E("SUN", "0"))
	if sd != 0.0: sky.sun.rotate_y(deg_to_rad(sd))
	for i in set_.size():
		var h := Human.make(set_[i], int(E("LOD", "0"))); add_child(h); h.position = Vector3((i - (set_.size() - 1) * .5) * -gap, 0, 0); h.rotation_degrees.y = y; h.play(clips[i % clips.size()]); h.ap.seek(float(E("T", ".3")) * h.ap.current_animation_length, true); hs.append(h)
		if E("FEEL", "") != "": h.express(E("FEEL", ""))
		for q in E("HOLD", "").split(",", false): h.mimed[q.split(":")[0]] = float(q.split(":")[1])
	var c := Camera3D.new(); add_child(c); c.fov = float(cam[2]); c.position = Vector3(float(E("X", "0")), float(cam[1]) + .05, -float(cam[0])); c.look_at(Vector3(float(E("X", "0")), float(cam[1]), 0)); c.near = .1
	var bl := E("BLINK", "").split(",", false);
	for shot in maxi(1, bl.size()):
		for i in int(E("F", "24")) if shot == 0 else 9:
			for h in hs: if bl.size() > 0: h._blink = .075 * (2.0 - float(bl[shot])) + get_process_delta_time()
			await get_tree().process_frame
			RenderingServer.render_loop_enabled = E("DRAW", "0") == "1" or i > (int(E("F", "24")) if shot == 0 else 9) - 6 # undrawn waits are quick; needs --fixed-fps; remove if the game gets GPU particles
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/stage%s%s.png" % [E("TAG", ""), "_%d" % shot if bl.size() > 1 else ""])
	if E("DUMP", "") != "": 
		var s0: Skeleton3D = hs[0].find_children("*", "Skeleton3D", true, false)[0]; var got := [Transform3D.IDENTITY]; s0.skeleton_updated.connect(func() -> void: var b0 := s0.find_bone(E("BONE", "head")); got[0] = s0.global_transform * s0.get_bone_global_pose(b0) * s0.get_bone_global_rest(b0).affine_inverse()); await get_tree().process_frame; await get_tree().process_frame # where the camera and the first head are, for tools that measure pictures
		var sk: Skeleton3D = hs[0].find_children("*", "Skeleton3D", true, false)[0]; var bi := sk.find_bone(E("BONE", "head")); var hd: Transform3D = got[0]; if bi < 0: print("ERR no such bone; ", ", ".join(range(sk.get_bone_count()).map(func(q): return sk.get_bone_name(q)))) 
		var cv := get_viewport().get_camera_3d(); var fa := []; for t in [hd, cv.global_transform]: fa.append([t.basis.x.x, t.basis.x.y, t.basis.x.z, t.basis.y.x, t.basis.y.y, t.basis.y.z, t.basis.z.x, t.basis.z.y, t.basis.z.z, t.origin.x, t.origin.y, t.origin.z])
		var fo := FileAccess.open(E("DUMP", ""), FileAccess.WRITE); fo.store_string(JSON.stringify({head = fa[0], cam = fa[1], fov = cv.fov})); fo.close()
	print("LOG ok tris %dk" % (Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000)); get_tree().quit()
