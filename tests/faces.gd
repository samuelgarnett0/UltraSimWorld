extends Node3D
## Paints the card pictures for Cauldron & Crown from the models. OUT is assets/games/c. LIST: only these
func _ready() -> void:
	get_window().size = Vector2i(320, 320); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("b8c0dc"); e.ambient_light_energy = .7; var we := WorldEnvironment.new(); we.environment = e; add_child(we)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-38, 36, 0); s.light_color = Color("fff0d0"); s.light_energy = 1.25; add_child(s); var rim := DirectionalLight3D.new(); rim.rotation_degrees = Vector3(-20, 200, 0); rim.light_color = Color("7fb0ff"); rim.light_energy = .7; add_child(rim)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; add_child(cam); cam.current = true; var bgm := ShaderMaterial.new(); var bs := Shader.new(); bs.code = "shader_type spatial; render_mode unshaded; uniform vec3 a : source_color; uniform vec3 b : source_color; void fragment(){ vec2 q = UV - vec2(.5,.45); float an = atan(q.y,q.x); float r = length(q); vec3 c = mix(a, b, smoothstep(.0,.6,r)); c *= 1.0 + .10*step(.5, fract(an/6.2832*14.0 + .1))*smoothstep(.05,.3,r); ALBEDO = c; }"; bgm.shader = bs
	var bg := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE; bg.mesh = q; bg.material_override = bgm; add_child(bg); var only := OS.get_environment("LIST").split(",", false)
	for id in CcData.C:
		if only.size() > 0 and not id in only: continue
		var c: Dictionary = CcData.C[id]; var art: Array = c.art; var n: String = art[0]; var o: Node3D
		if n[0] in ["h", "m"] and n[1] == "_": o = Toys.hero(n); add_child(o); (o.get_meta("ap") as AnimationPlayer).play(art[3] if art.size() > 3 else "Idle_A")
		else:
			o = Toys.make(n); add_child(o); var ap := Toys.player(o)
			if ap: var l := ap.get_animation_list(); var want := "Idle"; for x in l: if x.contains("Idle"): want = x; break
			if ap and ap.get_animation_list().size() > 0: ap.play(ap.get_animation_list()[0] if not ap.has_animation("Idle") else "Idle")
		if art.size() > 4 and n[0] in ["h", "m"]: Toys.arm(o, art[4])
		var col: Color = {witch = Color("7a4ab0"), knight = Color("c08a2a"), smug = Color("2a8a8a"), any = Color("4a6a9a")}[c.get("cls", "any")]; if art.size() > 2 and art[2] != "": col = Color(art[2])
		bgm.set_shader_parameter("a", col.lightened(.25)); bgm.set_shader_parameter("b", col.darkened(.55)); o.rotation.y = float(art[1]) if art.size() > 1 else .45
		for i in 14: await get_tree().process_frame
		var b := AABB(); var one := true; var sk := o.find_children("*", "Skeleton3D", true, false)
		if sk.size() > 0: # bones, because skins lie about their size
			for i in (sk[0] as Skeleton3D).get_bone_count(): var p: Vector3 = (sk[0] as Skeleton3D).global_transform * (sk[0] as Skeleton3D).get_bone_global_pose(i).origin; b = AABB(p, Vector3.ZERO) if one else b.expand(p); one = false
			var h := b.size.y; if h > .01: b = b.grow(h * .16)
		if sk.size() == 0 or b.size.y < .02: for m: MeshInstance3D in Toys.all(o): var g := m.global_transform * m.get_aabb(); b = g if one else b.merge(g); one = false
		var z := maxf(b.size.y, b.size.x) * float(art[5] if art.size() > 5 else 1.0); var mid := b.get_center(); if sk.size() > 0 and n[0] in ["h", "m", "s"]: z *= .92 if n[0] != "s" else 1.0; mid.y += b.size.y * (.30 if n[0] != "s" else .22)
		cam.size = z * 1.06; cam.far = z * 30.0; cam.position = mid + Vector3(0, z * .22, z * 6.0); cam.look_at(mid); bg.position = mid - cam.basis.z * z * 6.0; bg.basis = cam.basis.scaled(Vector3.ONE * z * 1.4)
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.resize(192, 192, Image.INTERPOLATE_LANCZOS); im.save_webp("res://assets/games/c/%s.webp" % id, true, .82); o.free()
	get_tree().quit()
