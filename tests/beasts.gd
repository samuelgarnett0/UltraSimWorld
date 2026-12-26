extends Node3D
## Every breed side by side, or one through its paces. MODE=line|walk|poses K=lab
func _ready() -> void:
	RenderingServer.global_shader_parameter_set("night", 0.0); var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("b9cfda"); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color("a9bccb"); e.environment.ambient_light_energy = .75; add_child(e)
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-.85, PI - .6, 0); l.light_energy = 1.25; l.shadow_enabled = true; l.directional_shadow_max_distance = 20; add_child(l)
	var g := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(40, 40); g.mesh = pm; var gm := StandardMaterial3D.new(); gm.albedo_color = Color("b9b0a2"); g.material_override = gm; add_child(g)
	var im := MeshInstance3D.new(); im.mesh = QuadMesh.new(); var m := ShaderMaterial.new(); m.shader = Mats.shader("ink"); m.render_priority = 100; im.material_override = m; im.extra_cull_margin = 999; add_child(im)
	var c := Camera3D.new(); c.near = .05; add_child(c); c.make_current(); var mode := OS.get_environment("MODE"); var k := OS.get_environment("K"); var bs := []
	if mode == "line":
		var x := -2.6
		for q in ["lab/golden", "lab/black", "staff/blue", "collie/black", "jack/tan", "grey/fawn", "sausage/blacktan", "shep/saddle"]: var p: PackedStringArray = q.split("/"); var b := Beast.make(p[0], p[1]); b.position = Vector3(x, 0, 0); b.rotation.y = PI - .75; add_child(b); bs.append(b); x += .74
		x = -1.4
		for q in Beast.coats("cat"): var b := Beast.make("cat", q); b.position = Vector3(x, 0, 1.1); b.rotation.y = PI - .75; add_child(b); bs.append(b); x += .56
		for b in bs: for i in 30: b.tick(1 / 60.0, 0.0)
		c.fov = 26; c.look_at_from_position(Vector3(0, 1.0, 6.0), Vector3(0, .36, .3))
	else:
		var poses := [{}, {sit = 1.0, wag = .8}, {lie = 1.0}, {sniff = 1.0, up = .7}, {cock = 1.0, up = .8}, {sit = 1.0, scratch = 1.0}, {sit = 1.0, groom = 1.0}, {arch = 1.0, up = 1.0}]
		for i in 8:
			var b := Beast.make(k); var H: float = b.H; b.position = Vector3(-3.5 * 2.1 * H + i * 2.1 * H, 0, 0); b.rotation.y = -PI / 2 - (.35 if mode == "poses" else 0.0); add_child(b); bs.append(b)
			var v := float(mode.substr(4)) if mode.begins_with("walk") else 0.0
			if mode == "poses": b.pose(poses[i])
			for q in 90: b.tick(1 / 60.0, v)
			b.ph = i / 8.0; if v > 0: b.tick(.0001, v)
		var H: float = bs[0].H; c.fov = 24; var d := 17.0 * H * .5 / tan(deg_to_rad(12)) / get_viewport().get_visible_rect().size.aspect(); c.look_at_from_position(Vector3(0, H * 1.3, d), Vector3(0, H * .55, 0))
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/beasts%s.png" % OS.get_environment("SUF")); print("LOG ok"); get_tree().quit()
