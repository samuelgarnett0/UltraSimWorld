extends Node3D
## The barber's pictures of her: every cut at every length, 16 across, 3 down. Put together by the caller into assets/hero/cuts_g.webp.
func _ready() -> void:
	get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA; var sky := DayNight.new(); add_child(sky); sky.apply(14.0, Vector3.ZERO); var h := Human.make(Look.lead(1), 0) as Hero; add_child(h); h.play("idle"); var c := Camera3D.new(); add_child(c); c.fov = 13.5; c.near = .1; c.position = Vector3(-1.62, 1.76, -1.02); c.look_at(Vector3(0, 1.625, .035)); var o := Image.create_empty(2304, 432, false, Image.FORMAT_RGB8)
	for i in 30: await get_tree().process_frame
	for cut in 16:
		for l in 3:
			RenderingServer.render_loop_enabled = false; h.trim("%d_%d" % [cut, l]); for k in 8: await get_tree().process_frame
			RenderingServer.render_loop_enabled = true; for k in 2: await get_tree().process_frame
			await RenderingServer.frame_post_draw; var g := get_viewport().get_texture().get_image(); g.convert(Image.FORMAT_RGB8); g.resize(144, 144, Image.INTERPOLATE_LANCZOS); o.blit_rect(g, Rect2i(0, 0, 144, 144), Vector2i(cut * 144, l * 144))
	o.save_png("res://shots/heads.png"); print("LOG done"); get_tree().quit()
