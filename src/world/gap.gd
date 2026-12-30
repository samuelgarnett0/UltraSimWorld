class_name Gap
extends Node3D
## The dim room behind a back window, there only while somebody climbs in. The hole itself is part of the house: see Backs.opening.

static func open(parent: Node3D, x: Transform3D, size: Vector2, sill: float, sd := 0) -> Gap: ## x: middle of the opening, -z out of the house
	var g := Gap.new(); parent.add_child(g); g.global_transform = x;
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var W := .86; var H := 2.45; var D := 2.3; var z := .11
	for q: Array in [[Vector3.UP, Vector3(-W, 0, z), Vector3(W, 0, z), Vector3(W, 0, D), Vector3(-W, 0, D)], [Vector3.DOWN, Vector3(-W, H, z), Vector3(W, H, z), Vector3(W, H, D), Vector3(-W, H, D)], [Vector3.FORWARD, Vector3(-W, 0, D), Vector3(W, 0, D), Vector3(W, H, D), Vector3(-W, H, D)], [Vector3.RIGHT, Vector3(-W, 0, z), Vector3(-W, 0, D), Vector3(-W, H, D), Vector3(-W, H, z)], [Vector3.LEFT, Vector3(W, 0, z), Vector3(W, 0, D), Vector3(W, H, D), Vector3(W, H, z)]]:
		for i: int in [1, 2, 3, 1, 3, 4]: st.set_normal(q[0]); st.add_vertex(q[i])
	var r := MeshInstance3D.new(); r.mesh = st.commit(); r.position.y = -sill - size.y * .5; r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var rm := ShaderMaterial.new(); rm.shader = Mats.shader("recess"); r.material_override = rm; g.add_child(r)
	rm.set_shader_parameter("paper", Color(["7f8f94", "a08f78", "8f7f8c", "7c8f7c", "a59a86"][sd % 5])); rm.set_shader_parameter("boards", Color(["6e4f36", "5a4632", "7b6148"][sd % 3]))
	return g
