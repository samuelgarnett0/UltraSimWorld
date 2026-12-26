extends Node3D
## The right hand close up from six sides, in a given curl, with something in it. K = held kind, C = curls "f1,f2,thumb"
func _ready() -> void:
	var E := func(n: String, d: String) -> String: return OS.get_environment(n) if OS.has_environment(n) else d
	get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA; var sky := DayNight.new(); add_child(sky); sky.apply(14.0, Vector3.ZERO)
	var h: Human = Human.make(Look.lead() if E.call("HERO", "1") == "1" else Look.random(RandomNumberGenerator.new()), 0); add_child(h); for i in 3: await get_tree().process_frame
	h.hold(E.call("K", "")); var ix := func(n: String) -> int: return h.skel.find_bone(n)
	for n in ["f1_r", "f2_r", "t1_r", "t2_r"]: print("LOG ", n, " ", h.skel.get_bone_global_rest(ix.call(n)).origin - h.skel.get_bone_global_rest(ix.call("ha_r")).origin)
	h.ap.stop(true); var c: Array = Array(E.call("C", ".62,.95,.55").split(",")).map(func(x): return float(x))
	var set_ := func() -> void:
		h.skel.reset_bone_poses(); h.skel.set_bone_pose_rotation(ix.call("ua_r"), Quaternion(Vector3.BACK, 1.45)); h.skel.set_bone_pose_rotation(ix.call("f1_r"), Quaternion.from_euler(Vector3(0, 0, -c[0]))); h.skel.set_bone_pose_rotation(ix.call("f2_r"), Quaternion.from_euler(Vector3(0, 0, -c[1]))); h.skel.set_bone_pose_rotation(ix.call("t1_r"), Quaternion.from_euler(Vector3(c[2] * .4, 0, -c[2]))); h.skel.set_bone_pose_rotation(ix.call("t2_r"), Quaternion.from_euler(Vector3(0, 0, -c[2]))); h.fing._was = [Vector3.ONE * 9, Vector3.ONE * 9]; h.fing.step(1.0)
	h.ap.active = false; h.set_process(false); set_.call(); var cam := Camera3D.new(); add_child(cam); cam.fov = 24; cam.near = .05; cam.current = true
	var T: Transform3D = h.skel.global_transform * h.skel.get_bone_global_pose(ix.call("ha_r")); var mid := T * Vector3(0, -.085, -.015); var i := 0
	for d: Vector3 in [Vector3(-1, 0, -.02), Vector3(1, 0, .02), Vector3(0, .02, -1), Vector3(0, .02, 1), Vector3(-.7, -.5, -.6), Vector3(-.6, -.7, .5)]:
		cam.look_at_from_position(mid + T.basis * (d.normalized() * .62), mid, T.basis * Vector3.UP if absf(d.normalized().y) < .9 else T.basis * Vector3.RIGHT)
		for k in 4: set_.call(); await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/hd_%d.png" % i); i += 1
	print("LOG ok"); get_tree().quit()
