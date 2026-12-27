class_name Tome extends MeshInstance3D
## An open book held between two hands, with a page that turns now and then in time with the reading clip.
const COL := ["9c3f3a", "2f5f7d", "3f6b4a", "c98a34", "5a4778", "23303f"]
var leaf: MeshInstance3D; var who: Human; var lh := -1
static func make(h: Human) -> Tome:
	var b := Tome.new(); b.who = h; var m := MK.new(); var c := Color(COL.pick_random()); var pg := Color("f3eddd")
	for s: float in [-1.0, 1.0]: # built in thin slats so each half curls down into the spine
		for q in 5: var x := s * (.012 + q * .023); var y := .010 * sin((q + .5) / 5.0 * PI) ; m.box(Vector3(x, y, 0), Vector3(.0238, .009, .172), pg.darkened(.02 * (4 - q)))
		m.box(Vector3(s * .062, -.007, 0), Vector3(.124, .006, .186), c)
		for q in 7: m.box(Vector3(s * .062, .0168, -.060 + q * .020), Vector3(.074 if q % 3 != 2 else .048, .0008, .004), Color("8b8f98"))
	b.mesh = m.commit(Mats.toon(.002)); b.top_level = true
	var l := MK.new(); l.box(Vector3(.055, 0, 0), Vector3(.108, .0016, .168), pg); b.leaf = MeshInstance3D.new(); b.leaf.mesh = l.commit(Mats.toon(.0015)); b.leaf.position.y = .016; b.add_child(b.leaf)
	b.lh = h.skel.find_bone("ha_l"); return b
func _process(_d: float) -> void:
	if who == null or not is_visible_in_tree(): return
	var s := who.global_basis.y.length(); var B := who.global_basis.orthonormalized(); var b := who.skel.global_transform * who.skel.get_bone_global_pose(lh) * Vector3(0, -.085, -.02) # it rests in the left hand; the right one is free to turn the page
	var Y := (B.y * .80 + B.z * .60).normalized(); global_transform = Transform3D(Basis(B.x, Y, B.x.cross(Y)) * s, b + (B.x * .105 + Y * .016) * s)
	var k := smoothstep(.80, .92, who.ap.current_animation_position / maxf(.1, who.ap.current_animation_length)) if who.cur == "read" else 0.0; leaf.rotation.z = PI * k; leaf.visible = k > .01 and k < .99
