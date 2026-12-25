extends Node3D
func _ready():
	var t0 := Time.get_ticks_msec()
	var town := Town.new(); add_child(town); town.build()
	print("LOG build ms ", Time.get_ticks_msec() - t0, " buildings ", town.buildings.size(), " places ", town.places.size(), " nodes ", town.nodes.size())
	var dn := DayNight.new(); add_child(dn); dn.town = town
	var cam := Camera3D.new(); add_child(cam); cam.far = 2600; cam.fov = 65
	var fp: Vector3 = town.places["flat"].pos
	var V := {
		sea = [Vector3(214, 9, 90), Vector3(180, 5, -40), 10.0, 0.0], beach = [Vector3(232, 2.2, -10), Vector3(192, 5, -90), 18.4, 0.0],
		high = [Vector3(-1, 3.2, 40), Vector3(0, 3.0, -40), 11.0, 0.0], flat = [fp + Vector3(-19, 1.5, 17), fp + Vector3(2, .5, -2), 22.0, 0.0],
		costless = [Vector3(-96, 5, -60), Vector3(-135, 3, -96), 14.0, 0.0], harbour = [Vector3(-60, 14, 214), Vector3(30, 2, 160), 9.0, 0.0],
		air = [Vector3(330, 150, 300), Vector3(-30, 0, -60), 12.0, 0.0], pier = [Vector3(206, 4, -45), Vector3(330, 5, -62), 21.0, 0.0], rain = [Vector3(-203, 2.4, -200), Vector3(-200, 2, -290), 16.0, 1.0], terr = [Vector3(-152, 3, -136), Vector3(-190, 3, -146), 8.0, 0.0]}
	for n in OS.get_environment("V").split(","):
		var v: Array = V[n]; dn.rainy = v[3]; dn.wet = v[3]
		cam.look_at_from_position(v[0], v[1])
		dn.apply(v[2], v[0].lerp(v[1], .3))
		for i in 6: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_jpg("res://shots/v_%s.jpg" % n, .9)
	get_tree().quit()
