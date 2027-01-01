extends Node3D
## Him or her with the coat off, seen four ways on a plain ground, for drawing over. SEX=0|1  TEE=n  BAG=n  CAM=height,span  A=clip  TAG
func E(n: String, d: String) -> String: return OS.get_environment(n) if OS.has_environment(n) else d
func _ready() -> void:
	RenderingServer.global_shader_parameter_set("night", 0.0); get_viewport().msaa_3d = Viewport.MSAA_DISABLED; get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA
	var sky := DayNight.new(); add_child(sky); sky.apply(13.0, Vector3.ZERO)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(80, 80); fl.mesh = pm; var sm := StandardMaterial3D.new(); sm.albedo_color = Color("d8d8d8"); sm.roughness = 1.0; sm.metallic_specular = 0.0; fl.material_override = sm; add_child(fl)
	var cam := E("CAM", "0.93,2.15").split(","); var hs := []; var ys := [0.0, 42.0, 90.0, 180.0]
	for i in 4:
		var l: Dictionary = Look.lead(int(E("SEX", "0"))); var ft: Dictionary = l.get("fit", {}).duplicate(); ft.tee = int(E("TEE", "2")); ft.bag = int(E("BAG", "1")); for kv in E("KIT", "").split(";", false): ft[kv.get_slice("=", 0)] = Outfit.find(kv.get_slice("=", 0), kv.get_slice("=", 1))
		l.fit = ft; l.bare = E("BARE", "1") == "1"
		var h := Human.make(l, 0); add_child(h); h.position = Vector3((1.5 - i) * .98, 0, 0); h.rotation_degrees.y = ys[i]; h.play(E("A", "idle")); h.ap.seek(float(E("T", ".3")) * (h.ap.current_animation_length if E("T", "") != "" else 1.0), true); hs.append(h)
	var c := Camera3D.new(); add_child(c); c.near = .1; c.keep_aspect = Camera3D.KEEP_HEIGHT; var D := 11.0; c.fov = rad_to_deg(2.0 * atan(float(cam[1]) * .5 / D)); c.position = Vector3(0, float(cam[0]) + .1, -D); c.look_at(Vector3(0, float(cam[0]), 0)); c.current = true
	for i in 40:
		RenderingServer.render_loop_enabled = i > 33 # needs --fixed-fps; remove if the game gets GPU particles
		await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/tees%s.png" % E("TAG", "")); print("LOG ok"); get_tree().quit()
