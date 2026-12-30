class_name Toys
extends RefCounted
## The models the video games are made of (assets/games). One of each is loaded and kept while a game is on; everything shares a few small pictures.
const M := "res://assets/games/m/"; const T := "res://assets/games/t/"
static var _sc := {}; static var _mt := {}; static var _lib := {}; static var _ms := {}
static func have(n: String) -> bool: return ResourceLoader.exists(M + n + ".glb")
static func scene(n: String) -> PackedScene:
	if not _sc.has(n): _sc[n] = load(M + n + ".glb")
	return _sc[n]
static func drop() -> void: _sc.clear(); _mt.clear(); _lib.clear(); _ms.clear() ## the game is off: give all of it back
## One material for each picture. `tint` washes it with a colour, for teams and rarer skins.
static func mat(tex: String, tint := Color.WHITE) -> StandardMaterial3D:
	var k := "%s %s" % [tex, tint.to_html()]
	if not _mt.has(k):
		var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = 1.0; m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED; m.albedo_color = tint; m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON if false else BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
		if tex != "plain" and ResourceLoader.exists(T + tex + ".png"): m.albedo_texture = load(T + tex + ".png"); m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_mt[k] = m
	return _mt[k]
static func all(n: Node, o := []) -> Array:
	if n is MeshInstance3D: o.append(n)
	for c in n.get_children(): all(c, o)
	return o
static func paint(n: Node, swap := {}, tint := Color.WHITE) -> void:
	for m: MeshInstance3D in all(n):
		for i in m.mesh.get_surface_count():
			var nm: String = m.get_meta("t%d" % i) if m.has_meta("t%d" % i) else (m.mesh.surface_get_material(i).resource_name if m.mesh.surface_get_material(i) else "plain"); m.set_meta("t%d" % i, nm); m.set_surface_override_material(i, mat(swap.get(nm, nm), tint))
static func make(n: String, swap := {}, tint := Color.WHITE) -> Node3D:
	var o: Node3D = scene(n).instantiate(); paint(o, swap, tint); return o
static func find(n: Node, nm: String) -> Node: return n.find_child(nm, true, false)
static func player(n: Node) -> AnimationPlayer: var l := n.find_children("*", "AnimationPlayer", true, false); return l[0] if l.size() > 0 else null
## The clips that go with a body: "a" for people, "l" for the big ones.
static func clips(set_: String) -> AnimationLibrary:
	if _lib.has(set_): return _lib[set_]
	var L := AnimationLibrary.new(); var bone := {}; var bod := scene("h_knight" if set_ == "a" else "h_brute").instantiate(); var bs: Skeleton3D = bod.find_children("*", "Skeleton3D", true, false)[0]
	for i in bs.get_bone_count(): bone[bs.get_bone_name(i).replace(".", "_")] = bs.get_bone_name(i)
	bod.free()
	for f in (["a_general", "a_move", "a_adv", "a_melee", "a_ranged"] if set_ == "a" else ["l_general", "l_move", "l_melee"]):
		var s := scene(f).instantiate(); var p := player(s)
		for q in p.get_animation_list():
			var a: Animation = p.get_animation(q).duplicate(); var nm := (q as String).get_slice("/", (q as String).get_slice_count("/") - 1); if nm.begins_with("Idle") or nm.begins_with("Running") or nm.begins_with("Walking") or nm.contains("Spinning") or nm == "Melee_Blocking" or nm == "Ranged_Magic_Spellcasting": a.loop_mode = Animation.LOOP_LINEAR
			for i in range(a.get_track_count() - 1, -1, -1): # the clip files have loose joints, the bodies have bones: match them up by name
				var pt := a.track_get_path(i); var j := str(pt.get_concatenated_subnames()); if j == "": j = str(pt.get_name(pt.get_name_count() - 1))
				j = j.replace(".", "_"); if bone.has(j): a.track_set_path(i, NodePath("Skeleton3D:" + bone[j]))
				else: a.remove_track(i)
			if not L.has_animation(nm): L.add_animation(nm, a)
		s.free()
	_lib[set_] = L; return L
static func hero(n: String, swap := {}, tint := Color.WHITE) -> Node3D: ## somebody from the fantasy packs, ready to move. get_meta("ap") plays the clips
	var o := make(n, swap, tint); var sk: Skeleton3D = o.find_children("*", "Skeleton3D", true, false)[0]; var ap := AnimationPlayer.new(); sk.get_parent().add_child(ap); ap.root_node = NodePath(".."); ap.add_animation_library("", clips("l" if n in ["h_brute", "m_golem"] else "a")); ap.playback_default_blend_time = .14; o.set_meta("ap", ap); o.set_meta("sk", sk); return o
static func arm(o: Node3D, w: String, side := "r") -> Node3D: ## put something in a hand
	var sk: Skeleton3D = o.get_meta("sk"); var b := BoneAttachment3D.new(); sk.add_child(b); b.bone_name = "handslot." + side if sk.find_bone("handslot." + side) >= 0 else "handslot_" + side; var m := make(w); b.add_child(m); return m
static func one(n: String) -> Array: ## a model squashed to [mesh, transform] pairs, for planting hundreds at once
	if _ms.has(n): return _ms[n]
	var s := scene(n).instantiate(); var o := []
	for m: MeshInstance3D in all(s):
		var x := Transform3D.IDENTITY; var p: Node = m
		while p is Node3D: x = (p as Node3D).transform * x; p = p.get_parent()
		o.append([m.mesh, x, m.mesh.surface_get_material(0).resource_name])
	s.free(); _ms[n] = o; return o
static func many(to: Node, n: String, at: Array, tint := Color.WHITE, swap := {}) -> void:
	if at.is_empty(): return
	for q in one(n):
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = q[0]; mm.instance_count = at.size(); for i in at.size(): mm.set_instance_transform(i, (at[i] as Transform3D) * (q[1] as Transform3D))
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = mat(swap.get(q[2], q[2]), tint); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; to.add_child(mi)
static func flat(c: Color, glow := false, alpha := false) -> StandardMaterial3D:
	var k := "f%s%s%s" % [c.to_html(), glow, alpha]
	if not _mt.has(k):
		var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 1.0; m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		if glow: m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if alpha: m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		_mt[k] = m
	return _mt[k]
static func box(to: Node, sz: Vector3, at: Vector3, m: Material) -> MeshInstance3D: var b := BoxMesh.new(); b.size = sz; var n := MeshInstance3D.new(); n.mesh = b; n.material_override = m; n.position = at; to.add_child(n); return n
static func ball(to: Node, r: float, at: Vector3, m: Material, seg := 12) -> MeshInstance3D: var b := SphereMesh.new(); b.radius = r; b.height = r * 2; b.radial_segments = seg; b.rings = seg / 2; var n := MeshInstance3D.new(); n.mesh = b; n.material_override = m; n.position = at; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; to.add_child(n); return n
static func disc(to: Node, r: float, at: Vector3, m: Material, h := .02) -> MeshInstance3D: var b := CylinderMesh.new(); b.top_radius = r; b.bottom_radius = r; b.height = h; b.radial_segments = 24; b.rings = 1; var n := MeshInstance3D.new(); n.mesh = b; n.material_override = m; n.position = at; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; to.add_child(n); return n
