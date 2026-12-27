extends Node3D
## Every fish, drawn and modelled, on one page
class Page extends Control:
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("0b1a24"))
		var i := 0
		for k in Angling.SEA: if OS.get_environment("KEY") in ["", k]: Angling.art(self, Vector2(200 + (i % 4) * 390, 90 + (i / 4) * 130), 260, k); i += 1
func _ready() -> void:
	var sky := DayNight.new(); add_child(sky); sky.apply(14.0, Vector3.ZERO); var cam := Camera3D.new(); add_child(cam); cam.fov = 30; cam.position = Vector3(0, -.3, 4.2); cam.current = true; var i := 0
	for k in Angling.SEA: var m := MeshInstance3D.new(); m.mesh = Angling.model(k, .42); add_child(m); m.position = Vector3(-1.5 + i * .215, -.52, 0); m.rotation.y = PI * .5 - .3; i += 1
	var l := CanvasLayer.new(); add_child(l); var p := Page.new(); p.size = Vector2(1600, 560); l.add_child(p)
	for q in 6: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/fishes.png"); print("LOG ok"); get_tree().quit()
