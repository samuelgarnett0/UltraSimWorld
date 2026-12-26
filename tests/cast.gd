extends Node3D
## Character studio: SET=<n> A=<anim> T=<0..1> Y=<turn deg> CLOSE=<height> renders a line-up to shots/cast*.png
const SETS := [
	[{}, {sex = 1, hair = 8, hair_col = 0, top = 0, top_col = 0, top_col2 = 9, legs = 5, legs_col = 1, shoes = 1, shoes_col = 9, makeup = 1, eye_col = 6, detail = 0}, {hair = 4, hair_col = 5, top = 9, top_col = 1, top_col2 = 10, legs = 4, legs_col = 1, shoes = 3, shoes_col = 1, skin = 3, detail = 0, eyes = 1, eye_col = 7}, {sex = 1, hair = 7, hair_col = 11, top = 4, top_col = 11, top_col2 = 3, legs = 7, legs_col = 2, shoes = 2, shoes_col = 1, detail = 0, eyes = 3, makeup = 3}, {hair = 14, hair_col = 1, top = 2, top_col = 1, top_col2 = 4, legs = 1, legs_col = 1, shoes = 0, detail = 0, skin = 7, eyes = 2}],
	[{hair = 3, hair_col = 0, top = 3, top_col = 0, top_col2 = 9, legs = 4, detail = 0, glasses = 2, shoes = 3, shoes_col = 1}, {sex = 1, hair = 9, hair_col = 6, top = 13, top_col = 4, legs = 8, legs_col = 1, detail = 0, eyes = 4}, {hair = 5, hair_col = 0, skin = 8, top = 10, top_col = 0, top_col2 = 9, legs = 3, legs_col = 1, detail = 0}, {sex = 1, hair = 11, hair_col = 7, top = 6, top_col = 5, top_col2 = 0, legs = 6, legs_col = 14, shoes = 2, shoes_col = 14, detail = 1}, {hair = 15, hair_col = 9, top = 7, top_col = 15, legs = 0, beard = 3, detail = 3, shoes = 2, shoes_col = 14}],
	[{hat = 1, hat_col = 9, top = 1, top_col = 17, legs = 2, legs_col = 18, beard = 2, detail = 0}, {sex = 1, hair = 12, hair_col = 1, skin = 7, hat = 4, hat_col = 0, top = 12, top_col = 7, legs = 1, legs_col = 0, detail = 0}, {hat = 7, top = 3, top_col = 0, top_col2 = 1, legs = 4, detail = 0, hair = 1}, {sex = 1, hair = 17, hair_col = 12, hat = 5, hat_col = 9, top = 5, top_col = 1, legs = 0, legs_col = 17, detail = 0, glasses = 1, eyes = 3, makeup = 4}, {hat = 6, top = 1, top_col = 1, top_col2 = 9, legs = 1, detail = 0, glasses = 3}],
	[{hat = 3, hat_col = 10, hair = 16, hair_col = 5, top = 8, top_col = 3, legs = 3, legs_col = 15, detail = 0}, {sex = 1, hair = 10, hair_col = 13, top = 9, top_col = 6, legs = 5, legs_col = 6, shoes = 3, detail = 0, glasses = 4, top_col2 = 8}, {hat = 2, hat_col = 14, hair = 1, top = 6, top_col = 14, beard = 4, detail = 0, legs = 4, legs_col = 14, weight = .9}, {sex = 1, hair = 8, hair_col = 3, top = 7, top_col = 10, legs = 8, detail = 0, weight = .8, shoes = 2}, {hair = 13, hair_col = 15, top = 5, top_col = 0, legs = 7, muscle = 1.0, detail = 2, shoes = 2, shoes_col = 1}]]
func E(n: String, d: String) -> String: return OS.get_environment(n) if OS.has_environment(n) else d
func _ready() -> void:
	RenderingServer.global_shader_parameter_set("night", 0.0)
	var env := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("aebcc6"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("c4cede"); e.ambient_light_energy = .62; env.environment = e; add_child(env)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-38, -145 + 180 - 180, 0); s.light_energy = 1.0; s.shadow_enabled = true; s.directional_shadow_max_distance = 12; add_child(s)
	var c := Camera3D.new(); add_child(c); var close := float(E("CLOSE", "0")); var set_: Array = SETS[int(E("SET", "0"))]; var t0 := Time.get_ticks_msec()
	if E("SHOPSEED", "") != "": # the people a shop would draw
		var r := RandomNumberGenerator.new(); r.seed = hash(E("SHOPSEED", "")); set_ = []
		for i in 5: var l := Look.default(); l.merge(Look.random(r), true); set_.append(l); r.randf(); print("LOG ", i, " sex ", l.sex, " top ", Look.TOP_N[l.top], " col ", Look.CLOTH[l.top_col], " skin ", Look.SKINS[l.skin])
	if E("LOOKS", "") != "": set_ = str_to_var(E("LOOKS", ""))
	if E("HERO", "") != "": set_ = set_.duplicate(); set_[2] = {hero = true}
	for i in set_.size():
		var l := Look.default(); l.merge(set_[i], true); var h := Human.make(l, int(E("LOD", "0"))); add_child(h); h.position.x = (i - 2) * (-.80 if close == 0 else (-.42 if E("FACE","") == "" else -.31)); h.rotation_degrees.y = float(E("Y", "0")) + (i - 2) * 3; h.ap.play(E("A", "idle"), 0.0); h.ap.seek(float(E("T", ".3")) * h.ap.current_animation_length, true); h.ap.pause()
	print("LOG built in %d ms" % (Time.get_ticks_msec() - t0))
	c.fov = 24; c.position = Vector3(0, .95, -5.4) if close == 0 else Vector3(0, close, -2.9); c.rotation_degrees.y = 180
	if E("FACE", "") != "": c.fov = 9.0; c.position = Vector3(0, close, -6.0)
	for i in 6: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/cast%s.png" % E("TAG", "")); print("LOG ok tris %dk" % (Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000)); get_tree().quit()
