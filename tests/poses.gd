extends Node3D
## Aethel alone, through a clip: one row per clip, evenly spaced moments. C = clip,clip  N = moments  Y = turn  CAM = distance,height,fov
func E(n: String, d: String) -> String: return OS.get_environment(n) if OS.has_environment(n) else d
func _ready() -> void:
	get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA; var sky := DayNight.new(); add_child(sky); sky.apply(14.0, Vector3.ZERO)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 60); fl.mesh = pm; var sm := StandardMaterial3D.new(); sm.albedo_color = Color("c4b8a6"); sm.roughness = 1.0; fl.material_override = sm; add_child(fl)
	var cl := E("C", "idle").split(","); var n := int(E("N", "6")); var cam := E("CAM", "4.6,1.0,26").split(","); var gap := float(E("GAP", "1.1")); var hs := []; var up := float(E("UP", "2.2"))
	for r in cl.size():
		var h := Human.make(Look.lead(), 0); add_child(h); hs.append(h); h.position = Vector3(0, 0, 0); h.visible = false; h.rotation_degrees.y = float(E("Y", "0"))
	var c := Camera3D.new(); add_child(c); c.fov = float(cam[2]); c.position = Vector3(0, float(cam[1]) + .05, -float(cam[0])); c.look_at(Vector3(0, float(cam[1]), 0)); c.near = .1; c.current = true
	for i in 3: await get_tree().process_frame
	for r in cl.size():
		var h: Human = hs[r]; h.visible = true; h.play(cl[r], 1.0, true); h.ap.speed_scale = 0.0
		for i in n:
			h.ap.seek((float(i) + .0) / maxi(1, n - (0 if Anims.LIST.get(cl[r], [1, 1])[1] else 1)) * h.ap.current_animation_length, true); for k in 4: await get_tree().process_frame
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/po_%s_%d.png" % [cl[r], i])
		print("LOG ", cl[r], " ", h.ap.current_animation_length); h.visible = false
	get_tree().quit()
