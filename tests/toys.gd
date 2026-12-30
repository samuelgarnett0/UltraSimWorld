extends Node3D
## Pictures of the video games' models. N=names or a prefix, OUT=file
func _ready() -> void:
	var want := OS.get_environment("WHAT").split(","); var l := []
	for f in DirAccess.get_files_at("res://assets/games/m"): if f.ends_with(".glb"): var n := f.trim_suffix(".glb"); for w in want: if n.begins_with(w): l.append(n); break
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("9fb4c8"); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color("aeb8d6"); add_child(e); var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-50, 30, 0); add_child(s)
	var cols := int(ceil(sqrt(l.size() * 1.9))); var rows := int(ceil(float(l.size()) / cols)); var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = rows * 1.3 + .1; add_child(cam); cam.position = Vector3((cols - 1) * .5, -(rows - 1) * .65 + .5, 20); cam.current = true
	for i in l.size():
		var n: String = l[i]; var o: Node3D
		if n[1] == "_" and n[0] in ["h", "m"]:
			o = Toys.hero(n)
			if OS.get_environment("C") != "": (o.get_meta("ap") as AnimationPlayer).play(OS.get_environment("C"))
		else: o = Toys.make(n)
		var b := AABB(); var one := true; add_child(o)
		for m: MeshInstance3D in Toys.all(o): var q := m.global_transform * m.get_aabb(); b = q if one else b.merge(q); one = false
		var sks := o.find_children("*", "Skeleton3D", true, false)
		if sks.size() > 0 and b.size.y > 8.0:
			var sk: Skeleton3D = sks[0]; var mx := 0.0
			for q in sk.get_bone_count(): mx = maxf(mx, (sk.global_transform * sk.get_bone_global_pose(q)).origin.y)
			b = AABB(Vector3(-mx * .5, 0, 0), Vector3(mx, mx * 1.25, .1))
		var ap := Toys.player(o); if ap and n[0] != "h" and n[0] != "m" and ap.get_animation_list().size() > 0: ap.play(ap.get_animation_list()[0 * ap.get_animation_list().size()])
		var h := Node3D.new(); add_child(h); o.reparent(h); var k := .9 / maxf(b.size.x, maxf(b.size.y, b.size.z)); h.scale = Vector3.ONE * k; h.rotation.y = float(OS.get_environment("Y") if OS.get_environment("Y") else ".5"); h.position = Vector3(i % cols, -(i / cols) * 1.3, 0) - Vector3(0, b.position.y * k, 0)
		var t := Label3D.new(); t.text = "%s\n%.2f x %.2f x %.2f" % [n, b.size.x, b.size.y, b.size.z]; t.font_size = 24; t.pixel_size = .0035; t.position = Vector3(i % cols, -(i / cols) * 1.3 - .14, 3); add_child(t)
	await get_tree().create_timer(1.0).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(OS.get_environment("OUT")); get_tree().quit()
