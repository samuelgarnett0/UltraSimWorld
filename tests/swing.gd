extends Node3D
## Loose cloth in motion: stands, sets off, runs, stops dead, spins, drops. Pictures along the way, numbers in the log. SEX WEAR Y
func E(n: String, d: String) -> String: return OS.get_environment(n) if OS.has_environment(n) else d
func _ready() -> void:
	get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA; var sky := DayNight.new(); add_child(sky); sky.apply(14.0, Vector3.ZERO)
	var l := Look.lead(int(E("SEX", "1"))); for q in E("WEAR", "").split(",", false): l.fit[q.split(":")[0]] = int(q.split(":")[1])
	var h := Human.make(l, 0) as Hero; add_child(h); var c := Camera3D.new(); add_child(c); c.fov = 26; c.near = .1; var ya := deg_to_rad(float(E("Y", "90"))); var t := 0.0; var i := 0; var worst := 0.0
	var plan := [[1.0, "idle", 0.0, 0.0, 0.0], [.25, "walk", 1.5, 0.0, 0.0], [1.2, "walk", 1.5, 0.0, 0.0], [.9, "run", 5.0, 0.0, 0.0], [.10, "idle", 0.0, 0.0, 0.0], [.35, "idle", 0.0, 0.0, 0.0], [.35, "idle", 0.0, 9.0, 0.0], [.45, "fall", 0.0, 0.0, 5.0]]
	for p in plan:
		h.play(p[1]); t = 0.0
		while t < p[0]:
			t += 1.0 / 60.0; h.position += Vector3(0, -p[4] / 60.0, -p[2] / 60.0).rotated(Vector3.UP, h.rotation.y); h.rotation.y += p[3] / 60.0; RenderingServer.render_loop_enabled = t > p[0] - .06; await get_tree().process_frame # needs --fixed-fps
			for k in h._flaps: worst = maxf(worst, (h._flaps[k].v as Vector2).length()); if is_nan(h._flaps[k].a.x): print("ERR nan")
		c.position = h.position + Vector3(-sin(ya + h.rotation.y) * 4.3, .95, -cos(ya + h.rotation.y) * 4.3); c.look_at(h.position + Vector3(0, .85, 0)); for k in 2: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/swing_%d.png" % i); i += 1; var o := ""; for k in h._flaps: o += "%s %.2f/%.2f  " % [k, h._flaps[k].a.x, h._flaps[k].a.y]
		print("LOG ", p[1], " ", o)
	print("LOG fastest %.1f" % worst); get_tree().quit()
