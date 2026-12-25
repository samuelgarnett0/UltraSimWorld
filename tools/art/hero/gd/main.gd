extends Node3D
var tex_cache := {}
func _tex(p: String) -> Texture2D:
	if not tex_cache.has(p): var im := Image.load_from_file(p); im.generate_mipmaps(); tex_cache[p] = ImageTexture.create_from_image(im)
	return tex_cache[p]
func load_doc(fn: String) -> Node3D:
	var f := FileAccess.open(fn, FileAccess.READ); var n := f.get_32(); var j: Dictionary = JSON.parse_string(f.get_buffer(n).get_string_from_utf8()); var root := Node3D.new()
	for p in j.parts:
		var nv := int(p.nv); var a := []; a.resize(Mesh.ARRAY_MAX)
		var vf := f.get_buffer(nv * 12).to_float32_array(); var nf := f.get_buffer(nv * 12).to_float32_array(); var uf := f.get_buffer(nv * 8).to_float32_array(); var cf := f.get_buffer(nv * 16).to_float32_array(); var idx := f.get_buffer(int(p.ni) * 4).to_int32_array()
		var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); V.resize(nv); N.resize(nv); U.resize(nv)
		for i in nv: V[i] = Vector3(vf[i*3], vf[i*3+1], vf[i*3+2]); N[i] = Vector3(nf[i*3], nf[i*3+1], nf[i*3+2]); U[i] = Vector2(uf[i*2], uf[i*2+1])
		a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = N; a[Mesh.ARRAY_TEX_UV] = U; a[Mesh.ARRAY_CUSTOM0] = cf; a[Mesh.ARRAY_INDEX] = idx
		var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		var m: Dictionary = j.mats.get(p.mat, {}); var s := ShaderMaterial.new(); s.shader = load("res://" + str(m.get("shader", "toon")) + ".gdshader")
		for k in m:
			if k in ["shader", "line", "ink", "noshadow", "prio", "extra"]: continue
			var v = m[k]
			if k.begins_with("tex"): s.set_shader_parameter(k, _tex(v)); s.set_shader_parameter("use_" + k, 1.0)
			elif v is String: s.set_shader_parameter(k, Color(v))
			elif v is Array: s.set_shader_parameter(k, Vector3(v[0], v[1], v[2]))
			else: s.set_shader_parameter(k, v)
		s.render_priority = int(m.get("prio", 0))
		if float(m.get("line", 1.0)) > 0.0: var l := ShaderMaterial.new(); l.shader = load("res://line.gdshader"); l.set_shader_parameter("width", float(m.get("line", 1.0))); l.set_shader_parameter("ink", Color(m.get("ink", "08070f"))); s.next_pass = l
		if m.has("extra"): var x := ShaderMaterial.new(); x.shader = load("res://" + str(m.extra) + ".gdshader"); x.render_priority = 5; (s.next_pass if s.next_pass else s).next_pass = x
		var mi := MeshInstance3D.new(); mi.mesh = me; mi.material_override = s; mi.name = str(p.name).replace(".", "_")
		if m.get("noshadow", false): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	return root
func _ready() -> void:
	var docs := OS.get_environment("DOC").split(","); var views := OS.get_environment("VIEWS").split(","); var out := OS.get_environment("OUT")
	RenderingServer.set_default_clear_color(Color(0, 0, 0, 0)); get_viewport().transparent_bg = true
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR if OS.get_environment("BG") != "" else Environment.BG_CLEAR_COLOR; e.environment.background_color = Color(OS.get_environment("BG") if OS.get_environment("BG") != "" else "00000000"); add_child(e)
	var L := DirectionalLight3D.new(); L.shadow_enabled = true; L.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; L.directional_shadow_max_distance = 12.0; L.shadow_bias = 0.02; L.shadow_normal_bias = 1.2; L.shadow_blur = 0.6; add_child(L)
	var cam := Camera3D.new(); add_child(cam); cam.current = true; cam.near = 0.1; cam.far = 30.0
	for d in docs:
		var r := load_doc(d); add_child(r)
		for v in views: # name:yaw:targety:height:pitch
			var q := v.split(":"); var yaw := deg_to_rad(float(q[1])); var ty := float(q[2]); var h := float(q[3]); var pt := deg_to_rad(float(q[4]) if q.size() > 4 else 2.0); var tx := float(q[5]) if q.size() > 5 else 0.0
			cam.fov = 18.0; var dist := h * 0.5 / tan(deg_to_rad(9.0)); var dir := Vector3(sin(yaw) * cos(pt), sin(pt), -cos(yaw) * cos(pt)); var tg := Vector3(tx * cos(yaw), ty, tx * sin(yaw)); cam.position = tg + dir * dist; cam.look_at(tg)
			cam.far = dist + 5.0; L.directional_shadow_max_distance = dist + 2.0
			L.look_at_from_position(Vector3.ZERO, -(Vector3(sin(yaw + 0.62), 0.95, -cos(yaw + 0.62)).normalized())) 
			for i in 3: await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(out + "/" + d.get_file().get_basename() + "_" + q[0] + ".png")
		remove_child(r); r.free()
	get_tree().quit()
