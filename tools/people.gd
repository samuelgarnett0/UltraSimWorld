extends Node3D
func _ready():
	var env := WorldEnvironment.new(); var e := Environment.new()
	e.background_mode = Environment.BG_COLOR; e.background_color = Color("ff5a5f") ; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("7a7ae0"); e.ambient_light_energy = .75
	env.environment = e; add_child(env)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-38, 145, 0); s.light_energy = 1.15; s.light_color = Color("fff0dc"); s.shadow_enabled = true; add_child(s)
	var cam := Camera3D.new(); add_child(cam)
	var mode := OS.get_environment("MODE")
	var r := RandomNumberGenerator.new(); r.seed = 5
	if mode == "face":
		for i in 6:
			var l := Look.random(r); l.sex = i % 2; l.hat = 0
			if i == 0: l = Look.default()
			l.hair = [2, 7, 14, 9, 4, 12][i]; l.height = .5; l.eyes = i
			l.beard = [0, 0, 3, 0, 1, 0][i]
			var h := Human.make(l); add_child(h); h.position = Vector3((i % 3 - 1) * .42, 0 if i < 3 else -20 , 0); h.rotation.y = [.25, -.3, .5][i % 3]
		cam.fov = 24; cam.look_at_from_position(Vector3(0, 1.55, -2.1), Vector3(0, 1.55, 0))
	elif mode == "hair":
		for i in 18:
			var l := Look.random(r); l.sex = i % 2; l.hat = 0; l.hair = i; l.height = .5; l.glasses = 0; l.beard = 0
			var h := Human.make(l); add_child(h); h.position = Vector3((i % 6 - 2.5) * .40, -(i / 6) * .50, (i / 6) * -.45); h.rotation.y = .5 if i % 2 else -.5
		cam.fov = 28; cam.look_at_from_position(Vector3(0, 1.22, -3.6), Vector3(0, 1.17, 0))
	elif mode == "anim":
		var an := ["walk", "run", "sprint", "guard", "cross", "kick", "swing", "aim", "sit", "dead", "scan", "phone", "sneak", "handsup"]
		for i in 14:
			var l := Look.random(r); var h := Human.make(l); add_child(h); h.position = Vector3((i % 7 - 3) * .95, -(i / 7) * 2.1, 0); h.rotation.y = .9
			h.ap.playback_default_blend_time = 0; h.play(an[i]); h.ap.seek(h.ap.current_animation_length * .4, true); h.ap.pause()
			if an[i] == "aim": h.hold("pistol")
			if an[i] == "swing": h.hold("bat")
			if an[i] == "phone": h.hold("phone")
		cam.fov = 36; cam.look_at_from_position(Vector3(0, .2, -6.6), Vector3(0, 0, 0))
	else:
		for i in 16:
			var l := Look.random(r); l.top = i % 14; l.legs = i % 9; l.sex = i % 2; l.shoes = i % 5
			if i == 0: l = Look.default()
			var h := Human.make(l); add_child(h); h.position = Vector3((i % 8 - 3.5) * .72, -(i / 8) * 2.0, 0); h.rotation.y = [.35, -.35, .0, .6][i % 4]
		cam.fov = 36; cam.look_at_from_position(Vector3(0, 0, -6.3), Vector3(0, -.05, 0))
	for i in 12: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("res://shots/people_%s.png" % mode)
	get_tree().quit()
