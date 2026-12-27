class_name Brew extends MeshInstance3D
## A mug that stays level in the hand, whatever the wrist is doing, and tips when it gets to the mouth.
const COL := ["dfe6ea", "2f8f9d", "c4553d", "f0c75a", "3f5a86", "f4f1ea"]
static func make() -> Brew:
	var b := Brew.new(); var m := MK.new(); var c := Color(COL.pick_random()); var H := .046
	m.cyl(Vector3(0, -H, 0), Vector3(0, H, 0), .034, .038, 14, c); m.cyl(Vector3(0, H, 0), Vector3(0, H + .001, 0), .034, .034, 14, Color("6b4128"))
	var last := Vector3(.034, .026, 0) # the handle, on the palm side
	for i in range(1, 7): var a := PI * i / 6.0; var p := Vector3(.034 + sin(a) * .030, cos(a) * .026, 0); m.cyl(last, p, .006, .006, 6, c.darkened(.06)); last = p
	b.mesh = m.commit(Mats.toon(.003)); b.top_level = true; return b
func _process(_d: float) -> void:
	var hd := get_parent() as Node3D; if hd == null or not is_visible_in_tree(): return
	var who := hd.get_parent(); while who and not who is Human: who = who.get_parent()
	if who == null: return
	var B: Basis = (who as Node3D).global_basis; var s := B.y.length(); B = B.orthonormalized(); var at := hd.global_transform * Vector3(-.012, -.088, -.018); var tip := smoothstep(1.32, 1.46, (B.transposed() * (at - (who as Node3D).global_position)).y / s)
	global_transform = Transform3D(B * Basis(Vector3.UP, -.7) * Basis(Vector3.RIGHT, .62 * tip) * Basis.from_scale(Vector3.ONE * .88), at + B * Vector3(-.040, 0, -.022) * s)
