extends SceneTree
## Looks for ground laid on ground: sheets so close together that a phone cannot tell which is on top
func _init() -> void: go.call_deferred()
func go() -> void:
	await process_frame; var mn = load("res://src/main.tscn").instantiate() if ResourceLoader.exists("res://src/main.tscn") else null; if mn: root.add_child(mn)
	await process_frame; var G = root.get_node("G"); for i in 60: await process_frame
	var W = mn.world
	var T = W.town; var grid := {}; var nt := 0; var who := []
	for mi: MeshInstance3D in T.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null: continue
		var xf := mi.global_transform; var bb := xf * mi.get_aabb(); if absf(bb.get_center().x) > 220 or absf(bb.get_center().z) > 260: continue
		who.append(mi); var wi := who.size() - 1
		for s in mi.mesh.get_surface_count():
			if mi.mesh is ArrayMesh and mi.mesh.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES: continue
			var a := mi.mesh.surface_get_arrays(s); var V: PackedVector3Array = a[0]; var I = a[Mesh.ARRAY_INDEX]; var n: int = I.size() if I != null and I.size() else V.size()
			var u2 = a[Mesh.ARRAY_TEX_UV2]
			for i in range(0, n - 2, 3):
				var ia: int = I[i] if I != null and I.size() else i; var ib: int = I[i + 1] if I != null and I.size() else i + 1; var ic: int = I[i + 2] if I != null and I.size() else i + 2
				var p := xf * V[ia]; var q := xf * V[ib]; var r := xf * V[ic]; var nn := (q - p).cross(r - p); if nn.length() < .0004 or absf(nn.normalized().y) < .9: continue
				var g: float = T.height((p.x + q.x + r.x) / 3.0, (p.z + q.z + r.z) / 3.0); if absf((p.y + q.y + r.y) / 3.0 - g) > .5: continue
				nt += 1; var st: float = floorf(u2[ia].x + .5) if u2 != null and u2.size() else -1.0; var rec := [p, q, r, wi, st, nn.y < 0.0]
				for x in range(floori(minf(p.x, minf(q.x, r.x)) / 4.0), floori(maxf(p.x, maxf(q.x, r.x)) / 4.0) + 1): for z in range(floori(minf(p.z, minf(q.z, r.z)) / 4.0), floori(maxf(p.z, maxf(q.z, r.z)) / 4.0) + 1): grid.get_or_add(Vector2i(x, z), []).append(rec)
	print("tris ", nt, " cells ", grid.size()); var R := RandomNumberGenerator.new(); R.seed = 2; var bad := {}; var eg := {}; var keys := grid.keys(); var hits := 0
	for k in 60000:
		var c: Vector2i = keys[R.randi() % keys.size()]; var x := (c.x + R.randf()) * 4.0; var z := (c.y + R.randf()) * 4.0; var ys := []
		for t in grid[c]:
			var A: Vector3 = t[0]; var B: Vector3 = t[1]; var C: Vector3 = t[2]; var d := (B.z - C.z) * (A.x - C.x) + (C.x - B.x) * (A.z - C.z); if absf(d) < 1e-9: continue
			var l1 := ((B.z - C.z) * (x - C.x) + (C.x - B.x) * (z - C.z)) / d; var l2 := ((C.z - A.z) * (x - C.x) + (A.x - C.x) * (z - C.z)) / d; if l1 < 0 or l2 < 0 or l1 + l2 > 1: continue
			ys.append([l1 * A.y + l2 * B.y + (1.0 - l1 - l2) * C.y, t[4], t[3]])
		if ys.size() < 2: continue
		ys.sort_custom(func(a, b): return a[0] > b[0]); var gap: float = ys[0][0] - ys[1][0]
		if gap < .014: hits += 1; var id := "%s over %s" % [_n(who[ys[0][2]], ys[0][1]), _n(who[ys[1][2]], ys[1][1])]; bad[id] = bad.get(id, 0) + 1; if not eg.has(id): eg[id] = [snappedf(x, .1), snappedf(z, .1), snappedf(gap * 1000.0, .1)]
	print("points with a sheet under 14 mm: ", hits, " of 60000"); var ks := bad.keys(); ks.sort_custom(func(a, b): return bad[a] > bad[b])
	for k in ks.slice(0, 40): print("LOG ", bad[k], "  ", k, "  e.g. ", eg[k])
	quit()
func _n(m: MeshInstance3D, st: float) -> String:
	var q := m.get_parent().name if str(m.name).begins_with("@") else m.name; var mt: Material = m.material_override if m.material_override else m.get_active_material(0); var sh := (mt as ShaderMaterial).shader.resource_path.get_file() if mt is ShaderMaterial and (mt as ShaderMaterial).shader else "std"
	return "%s/%s:%d" % [str(q).left(14), sh, int(st)]
