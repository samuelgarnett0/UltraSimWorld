extends Node3D
## The shooter's soldiers, close to. OUT=file
func _ready() -> void:
	var g := HardContact.new(); var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("d8d8d8"); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color("8f97ab"); add_child(e)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-34, 38, 0); s.light_color = Color("ffd9a0"); s.light_energy = 1.35; add_child(s); var cam := Camera3D.new(); cam.fov = 30; cam.position = Vector3(2.6, 1.2, 6.6); add_child(cam); cam.look_at(Vector3(2.6, .85, 0)); var i := 0
	for q in [["s_troop", Color(1,1,1), "Idle_Shoot"], ["s_troop", Color(.72, .92, 1.35), "Idle_Shoot"], ["s_troop", Color(1.45, .74, .66), "Run_Gun"], ["s_troop", Color.WHITE, "Idle"], ["s_undead", Color(.86, .95, .84), "Walk"], ["s_undead", Color(1.3, .6, .6), "Run_Arms"]]:
		var n := g._troop(q[0], q[1]); add_child(n); n.position.x = i * 1.3; n.rotation.y = 1.5; Toys.player(n).play(q[2]); i += 1
		for w in ["SMG", "Shotgun", "Sniper"]:
			var z := Toys.find(n, w)
			if z: z.visible = false
	await get_tree().create_timer(.6).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(OS.get_environment("OUT")); get_tree().quit()
