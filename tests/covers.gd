extends Node3D
var ppl := []
## Posed pictures for the fronts of the game boxes. K = tl hc bb tc  OUT=file. Then tools/games/covers.py puts the names on
func _ready() -> void:
	var k := OS.get_environment("K"); var e := WorldEnvironment.new(); var v := Environment.new(); e.environment = v; add_child(e); v.background_mode = Environment.BG_COLOR; v.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; v.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var s := DirectionalLight3D.new(); s.shadow_enabled = true; add_child(s); var rim := DirectionalLight3D.new(); add_child(rim); var cam := Camera3D.new(); add_child(cam)
	match k:
		"tl":
			_sky(v, "1d4fb8", "ff9a5a"); v.ambient_light_color = Color("8fb0e8"); v.ambient_light_energy = .8; s.rotation_degrees = Vector3(-34, 34, 0); s.light_color = Color("fff0d0"); s.light_energy = 1.5; rim.rotation_degrees = Vector3(-10, 200, 0); rim.light_color = Color("7fd0ff"); rim.light_energy = .8
			var T := Towerline.new()
			for q in [["knight", Vector3(.1, 0, 0), .15, "Melee_1H_Attack_Chop", .52], ["mage", Vector3(-.98, .1, -1.1), .28, "Ranged_Magic_Shoot", .6], ["barbarian", Vector3(1.12, .1, -1.1), -.28, "Melee_2H_Attack_Slice", .35], ["rogue", Vector3(-1.75, .55, -2.6), .3, "Idle_A", .3], ["ranger", Vector3(1.75, .55, -2.6), -.3, "Ranged_Bow_Release", .3]]:
				var h := T._body(q[0]); add_child(h); h.position = q[1]; h.rotation.y = q[2]; var a: AnimationPlayer = h.get_meta("ap"); a.play(q[3]); a.advance(q[4]); a.pause()
			Toys.disc(self, 40.0, Vector3(0, -.1, 0), Toys.flat(Color("3a7f3a")), .1); cam.fov = 30; cam.position = Vector3(0, .8, 6.0); cam.look_at(Vector3(0, 1.45, 0))
		"hc":
			_sky(v, "1c2430", "c9783e"); v.ambient_light_color = Color("8f98b4"); v.ambient_light_energy = 1.1; v.ambient_light_sky_contribution = 0.0; s.rotation_degrees = Vector3(-24, -40, 0); s.light_color = Color("ffe0c0"); s.light_energy = 1.3; rim.rotation_degrees = Vector3(-8, 190, 0); rim.light_color = Color("ff7a30"); rim.light_energy = 2.2; v.fog_enabled = true; v.fog_light_color = Color("a8623a"); v.fog_density = .045; v.fog_sky_affect = 0.0
			var g := HardContact.new()
			for q in [[Vector3(-.12, 0, 0), .95, "Idle_Shoot", .2], [Vector3(-1.15, 0, -1.9), .7, "Run_Gun", .3], [Vector3(1.25, 0, -2.2), .5, "Idle_Shoot", .1], [Vector3(-2.2, 0, -5.0), .1, "Run_Gun", .1], [Vector3(2.7, 0, -5.4), -.1, "Run_Gun", .5]]:
				var n := g._troop("s_troop", Color(.92, .98, 1.1)); add_child(n); n.position = q[0]; n.rotation.y = q[1]; var a := Toys.player(n); a.play(q[2]); a.advance(q[3]); a.pause()
				for w in ["SMG", "Shotgun", "Sniper"]: Toys.find(n, w).visible = false
			Toys.disc(self, 60.0, Vector3(0, -.1, 0), Toys.flat(Color("4a3a34")), .1); cam.fov = 30; cam.position = Vector3(.0, .75, 4.2); cam.look_at(Vector3(.0, 1.28, 0))
		"bb":
			v.background_mode = Environment.BG_SKY; v.sky = Sky.new(); v.sky.sky_material = Boostball._dusk(false); v.ambient_light_color = Color("8a5fe0"); v.ambient_light_energy = .9; s.rotation_degrees = Vector3(-30, -30, 0); s.light_color = Color("ffd0f0"); s.light_energy = 1.0; rim.rotation_degrees = Vector3(-10, 160, 0); rim.light_color = Color("ff5fb0"); rim.light_energy = 2.0
			var b := Boostball.new(); var key: String = Boostball.CARS.keys()[0]; var c := b._model(key, "team", 0, b.rec().flame, true); add_child(c); c.position = Vector3(-.25, .85, 0); c.rotation = Vector3(-.42, -.7 + PI, .16)
			var bl := Toys.ball(self, 1.05, Vector3(.95, 3.2, -1.6), b._ball_skin(), 40); bl.rotation = Vector3(.4, .6, 0)
			for i in 26: var z := float(i - 13) * 1.2; Toys.box(self, Vector3(.035, .01, 40), Vector3(z, 0, -14), Toys.flat(Color("ff4fd0"), true)); Toys.box(self, Vector3(34, .01, .035), Vector3(0, 0, 4 - i * 1.2), Toys.flat(Color("ff4fd0"), true))
			Toys.disc(self, 60.0, Vector3(0, -.1, 0), Toys.flat(Color("1c0f48")), .1); cam.fov = 42; cam.position = Vector3(0, .7, 6.2); cam.look_at(Vector3(0, 1.9, 0))
		"tc":
			_sky(v, "1f5fa8", "bfe4ff"); PitchMoves.lend(); v.tonemap_mode = Environment.TONE_MAPPER_LINEAR; v.ambient_light_color = Color("aeb8d6"); v.ambient_light_energy = .42; v.ambient_light_sky_contribution = 0.0; s.rotation_degrees = Vector3(-36, 30, 0); s.light_energy = .95; rim.rotation_degrees = Vector3(-10, 200, 0); rim.light_energy = .0
			
			Toys.disc(self, 80.0, Vector3(0, -.1, 0), Toys.flat(Color("3f8a3f")), .1);
			var im := Image.create(70, 26, false, Image.FORMAT_RGB8); for y in 26: for x in 70: im.set_pixel(x, y, (Color(["2f5fb0", "3a6fc4", "e9eef6", "c9d6ea", "9a3040", "c9a24a", "1c2f58", "24407a"][randi() % 8]) * (.40 + y * .016)) if y > 1 else Color("16305f"))
			im.resize(210, 78, Image.INTERPOLATE_CUBIC); im.resize(700, 260, Image.INTERPOLATE_CUBIC); var qm := QuadMesh.new(); qm.size = Vector2(30, 12.0); var mi := MeshInstance3D.new(); mi.mesh = qm; var mt := StandardMaterial3D.new(); mt.albedo_texture = ImageTexture.create_from_image(im); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mi.material_override = mt; mi.position = Vector3(0, 6.2, -13); add_child(mi)
			for i in 9: Toys.box(self, Vector3(3.6, .9, .2), Vector3((i - 4) * 3.7, .45, -12), Toys.flat(Color(["16305f", "8a2434", "d9b03a"][i % 3])))
			var j := 0
			for q in [["albion", 9, Vector3(-.1, 0, 0), PI + .95, "f_shoot", 8, .36], ["rovers", 4, Vector3(1.75, 0, -2.6), PI - .3, "run", 5, .4], ["rovers", 7, Vector3(-1.05, 0, -2.2), PI + .2, "run", 8, .2]]:
				var r := RandomNumberGenerator.new(); r.seed = q[5]; var h := Human.make(Pitch.look(r, TcData.kit(q[0]), q[1], false), 0); add_child(h); h.position = q[2]; h.rotation.y = q[3]; ppl.append([h, q]); j += 1
			var sb := Boostball.new()._ball_skin(); Toys.ball(self, .13, Vector3(.92, 1.30, .55), sb, 28); cam.fov = 30; cam.position = Vector3(.22, .40, 4.4); cam.look_at(Vector3(.22, 1.16, 0))
	for i in 8: await get_tree().process_frame
	for x in ppl: x[0]._blink = 9.0; x[0].ap.stop(); x[0].ap.play(x[1][4], 0.0); x[0].ap.seek(x[1][6], true); x[0].ap.speed_scale = 0.0
	await get_tree().create_timer(.42).timeout; get_tree().paused = true; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(OS.get_environment("OUT")); get_tree().quit()
func _sky(v: Environment, top: String, low: String) -> void:
	v.background_mode = Environment.BG_SKY; var m := ProceduralSkyMaterial.new(); m.sky_top_color = Color(top); m.sky_horizon_color = Color(low); m.ground_horizon_color = Color(low); m.ground_bottom_color = Color(low); m.sky_curve = .28; v.sky = Sky.new(); v.sky.sky_material = m
