extends Node3D
## Lays modelled pieces out in rows, without the town. FILE=backs KEY=<page>  SUF=<name>
func _ready() -> void:
	RenderingServer.global_shader_parameter_set("night", 0.0); var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("b9cfda"); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color("a9bccb"); e.environment.ambient_light_energy = .75; add_child(e)
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-.85, PI - .6, 0); l.light_energy = 1.25; l.shadow_enabled = true; l.directional_shadow_max_distance = 60; add_child(l)
	var g := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(80, 80); g.mesh = pm; var gm := StandardMaterial3D.new(); gm.albedo_color = Color("8fa38a"); g.material_override = gm; add_child(g)
	var f := OS.get_environment("FILE"); Street._index(f); var ks: Array = Street._f[f].man.keys(); var per := int(OS.get_environment("PER")) if OS.has_environment("PER") else 24; var n := int(OS.get_environment("KEY")) * per; if OS.has_environment("ONLY"): ks = OS.get_environment("ONLY").split(","); n = 0
	var half := float(OS.get_environment("HALF")) if OS.has_environment("HALF") else 11.0; var x := -half; var z := 0.0; var deep := 0.0; var row := []
	var pal := OS.get_environment("PAL") if OS.has_environment("PAL") else "4f7f94,d8c8a8,b98a58,dfe4e2,e0a94a,4a3a30"; var pc := []
	for c in pal.split(","): pc.append(Color(c))
	Mats.named("street").set_shader_parameter("pal", pc)
	for k in ks.slice(n, n + per):
		var mi := MeshInstance3D.new(); mi.mesh = Street.mesh(f, k); var nk := 1.0 / maxf(.05, mi.mesh.get_aabb().size[mi.mesh.get_aabb().size.max_axis_index()]) if OS.has_environment("NORM") else 1.0; mi.scale = Vector3.ONE * nk; var bb := mi.mesh.get_aabb(); bb.position *= nk; bb.size *= nk; var sw := bb.size.x + .7
		if x + sw > half: x = -half; z += deep + 1.2; deep = 0.0
		mi.position = Vector3(-(x + sw * .5) - bb.get_center().x, 0, z - bb.position.z); add_child(mi); x += sw; deep = maxf(deep, bb.size.z)
		var t := Label3D.new(); t.text = k; t.font_size = 60; t.pixel_size = .006; t.position = Vector3(-(x - sw * .5), .02, z - .5); t.rotation = Vector3(-PI / 2, PI, 0); add_child(t)
	var c := Camera3D.new(); c.fov = 45; var far := z + deep; c.position = Vector3(0, half * 1.15, -half * .95); c.transform = Transform3D(Basis(), Vector3(0, maxf(half, far) * .95, -half * .75)).looking_at(Vector3(0, 0, far * .46)); add_child(c); c.make_current()
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/parts%s.png" % OS.get_environment("SUF")); print("LOG ok"); get_tree().quit()
