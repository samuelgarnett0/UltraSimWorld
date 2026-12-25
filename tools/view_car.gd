extends Node3D
func _ready():
	var dn := DayNight.new(); add_child(dn); dn.apply(float(OS.get_environment("H")), Vector3.ZERO)
	var g := MeshInstance3D.new(); var m := MK.new(); m.kind = 1; m.noline = 99; m.quad(Vector3(-30, 0, 30), Vector3(30, 0, 30), Vector3(30, 0, -30), Vector3(-30, 0, -30), Color("565a68")); g.mesh = m.commit(Mats.named("ground")); add_child(g)
	var i := 0; var r := RandomNumberGenerator.new(); r.seed = 3
	for t in ["hatch", "saloon", "sport", "van", "suv", "police", "taxi"]:
		var c := Car.make(t, ["b3202f", "2a3560", "ffd23f", "f4f1ea", "2d6f5a", "", "15151f"][i]); add_child(c); c.position = Vector3((i % 4 - 1.5) * 3.6, 0, 0 if i < 4 else 6.4); c.rotation.y = .7 if i != 2 else 2.4
		if i < 3: var h := Human.make(Look.random(r)); c.set_driver(h)
		c.mode = "x"; c.lights(1.0 if float(OS.get_environment("H")) > 19 else 0.0); i += 1
	var cam := Camera3D.new(); add_child(cam); cam.fov = 45; cam.look_at_from_position(Vector3(-2, 4.2, -11.5), Vector3(0, .6, 1.5))
	for q in 8: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_jpg("res://shots/car.jpg", .92); get_tree().quit()
