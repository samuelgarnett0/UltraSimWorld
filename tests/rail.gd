extends Node3D
## The whole rail: FROM=<first garment> N=<how many> SEX=<0/1> LEGS=1 for legs, RND=<seed> for the people the game would draw
func E(n: String, d: String) -> String: return OS.get_environment(n) if OS.has_environment(n) else d
func _ready() -> void:
	RenderingServer.global_shader_parameter_set("night", 0.0)
	var env := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("aebcc6"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("c4cede"); e.ambient_light_energy = .62; env.environment = e; add_child(env)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-38, -145, 0); s.shadow_enabled = false; add_child(s); var c := Camera3D.new(); add_child(c)
	var n := int(E("N", "8")); var from := int(E("FROM", "0")); var r := RandomNumberGenerator.new(); r.seed = int(E("RND", "5")); var rows := int(E("ROWS", "2"))
	for i in n:
		var l := Look.random(r)
		if E("RND", "") == "":
			var k := from + i; l.sex = int(E("SEX", str(i % 2))); l.hat = 0; l.detail = 0; l.weight = .35; l.muscle = .35; l.height = .5; l.old = false; l.hair = [3, 7, 2, 8, 14, 9, 4, 10][k % 8]; l.beard = 0
			if E("LEGS", "") != "": l.legs = k % People.LEGS.size(); l.leg_pat = Look.woven(r, People.LEGS[l.legs]); l.legs_col = [3, 16, 18, 19, 17, 10, 5, 3, 1, 2, 15, 14, 1, 17, 4][l.legs]; l.top = 0
			else: l.top = k % People.TOPS.size(); l.top_pat = Look.woven(r, People.TOPS[l.top]); l.top_col = [0, 16, 2, 0, 18, 16, 5, 15, 23, 17, 9, 9, 13, 4, 3, 1, 10, 15, 20, 2, 24, 0, 21, 18, 18, 19, 1, 17, 23][l.top]; l.top_col2 = [9, 0, 4, 10, 0, 0, 0, 1, 2, 10, 0, 7, 1, 0, 0, 0, 0, 1, 1, 0, 0, 1, 2, 7, 1, 1, 1, 0, 0][l.top]; l.legs = 0 if l.sex == 1 else 9; l.legs_col = 2
		var h := Human.make(l, int(E("LOD", "0"))); add_child(h); var per := n / rows; h.position = Vector3(((i % per) - (per - 1) * .5) * -.74, -1.98 * (i / per), 0); h.rotation_degrees.y = float(E("Y", "14")); h.ap.play(E("A", "idle"), 0.0); h.ap.seek(float(E("T", ".3")) * h.ap.current_animation_length, true); h.set_process(false); h.ap.pause()
	c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 1.98 * rows; c.position = Vector3(0, .93 - .99 * (rows - 1), -5); c.rotation_degrees.y = 180
	for i in 6: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/rail%s.png" % E("TAG", "")); print("LOG ok"); get_tree().quit()
