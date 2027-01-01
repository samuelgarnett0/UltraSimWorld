class_name Kit
extends Node3D
## Places copies of the modelled town parts (assets/town/kit.bin) as instanced cells that switch off with distance.

const CELL := 50.0
const FAR := {"b:contain_r": 200.0, "r:canopy": 260.0, "b:fuelroof": 300.0, "b:fuelshop": 260.0, "b:fuelpole": 260.0, "b:fuelpump": 130.0, "r:evc": 110.0, "r:signalbox": 260.0, "r:platlamp": 170.0, "r:clockpost": 130.0, "r:plat1": 110.0, "r:plat2": 110.0, "b:contain_b": 200.0, "b:contain_y": 200.0, "b:contain_g": 200.0, "b:contain_w": 200.0, "b:dockcrane": 420.0, "b:coaster": 420.0, "b:dockdoor": 150.0, "b:floodmast": 200.0, "b:gatehut": 120.0, "b:stacker": 110.0, "b:lorry": 160.0, "b:lobsterpots": 60.0, "s:wallvent": 45.0, "c:ply": 110.0, "c:ply_t": 110.0, "c:screen": 110.0, "c:doorsteel": 110.0, "c:doorply": 110.0, "c:throw1": 110.0, "c:throw2": 110.0, "c:throw3": 110.0, "c:flytip": 80.0, "c:cracks": 34.0, "c:weeds": 40.0, "c:tag4": 45.0, "s:lamppost": 180.0, "v:shelter": 150.0, "v:shelter2": 150.0, "s:yacht": 330.0, "s:trawler": 330.0, "s:dinghy": 200.0, "s:marquee": 260.0, "s:clocktower": 420.0, "s:signpost": 110.0, "s:pillarbox": 110.0, "s:trolleys": 60.0, "s:rollcage": 60.0, "s:lowcage": 60.0, "s:tub": 80.0, "lamp": 170.0, "lamp_vic": 190.0, "tree_a": 62.0, "tree_b": 62.0, "tree_c": 62.0, "tree_d": 62.0, "tree_e": 62.0, "tree_f": 62.0, "tree_p": 75.0, "bed": 120.0, "lavender": 45.0, "hut": 170.0, "kiosk": 150.0, "boat": 130.0, "shelter": 130.0, "phonebox": 110.0, "stack": 110.0, "deckchair": 95.0, "lifeguard": 170.0, "parapet": 110.0, "win_geo": 95.0, "flag": 120.0}
const SHADOW := ["lamp", "lamp_vic", "tree_a", "tree_b", "tree_c", "tree_d", "tree_e", "tree_f", "tree_p", "bed", "hut", "kiosk", "shelter", "phonebox", "postbox", "bench", "awning", "stack", "balcony", "parasol", "deckchair", "boat", "cafeset", "bin_", "wheelie", "lifeguard", "planter", "cornice", "banner", "door_house", "signal", "sign_way", "bikes", "aboard", "rail", "cabinet"]
static var man := {}
static var _base := 0
static var _m := {}
var q := {} # [cell, part] -> list of [transform, tint, seed]

static func _open() -> FileAccess:
	var f := FileAccess.open("res://assets/town/kit.bin", FileAccess.READ)
	if man.is_empty():
		var n := f.get_32(); man = JSON.parse_string(f.get_buffer(n).get_string_from_utf8()); _base = 4 + n
	return f

static func mesh(nm: String) -> ArrayMesh:
	if _m.has(nm): return _m[nm]
	if nm[1] == ":": _m[nm] = Street.mesh({s = "bits", v = "bus", c = "court", r = "rail"}.get(nm[0], "backs"), nm.substr(2)); return _m[nm]
	var f := _open(); var e: Dictionary = man[nm]; f.seek(_base + int(e.o))
	var raw := f.get_buffer(int(e.z)).decompress(int(e.n), FileAccess.COMPRESSION_DEFLATE)
	var g := func(k: String) -> PackedByteArray: return raw.slice(int(e.a[k][0]), int(e.a[k][0]) + int(e.a[k][1]))
	var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = g.call("V").to_vector3_array(); a[Mesh.ARRAY_NORMAL] = g.call("N").to_vector3_array(); a[Mesh.ARRAY_COLOR] = g.call("C").to_color_array()
	a[Mesh.ARRAY_TEX_UV] = g.call("U").to_vector2_array(); a[Mesh.ARRAY_TEX_UV2] = g.call("K").to_vector2_array(); a[Mesh.ARRAY_INDEX] = g.call("I").to_int32_array()
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], Street.orders(e.a, "", g)); m.surface_set_material(0, Mats.named("kit")); _m[nm] = m
	return m

const FIRM := {wheelie = Vector3(.56, 1.02, .70), planter = Vector3(1.4, .84, .54)} # parts you bump into; runs of hedge and railing get one long box each
var town: Town; static var tell = null; static var all = null # tests listen in here
func put(nm: String, xf: Transform3D, tint := Color.WHITE, sd := .5) -> void:
	if Town.mouth(xf.origin): return
	if FIRM.has(nm): var z: Vector3 = FIRM[nm] * xf.basis.get_scale(); town.col_box(xf.origin + Vector3(0, z.y * .5, 0), z, xf.basis.orthonormalized().get_euler().y)
	if tell != null and (nm.begins_with("win_") or nm.begins_with("door_") or nm.begins_with("bay") or nm in ["b:backdoor", "b:patiodoor", "b:ext", "b:conserv", "b:backframe", "b:backframe_m"]): tell.append([nm, xf])
	xf = Hill.lift(xf); Touch.note(nm, xf)
	if all != null: all.append([nm, xf])
	var k := [Vector2i(floori(xf.origin.x / CELL), floori(xf.origin.z / CELL)), nm]
	if not q.has(k): q[k] = []
	q[k].append([xf, tint, sd])

const WALL := ["win_", "door_", "shop_", "pilaster", "cornice", "gutter", "pipe", "dish", "alarm", "acunit", "quoins", "band", "awning", "c:screen", "c:ply", "c:door", "c:cracks", "c:tag"]
func flush() -> void:
	for k in q:
		var nm: String = k[1]; var far: float = 0.0 if nm.begins_with("tree_") else float(FAR.get(nm, 72.0)); _mm(nm, q[k], far) # trees are always there: they have simpler drawing orders of their own
	q.clear()
## The mesh with its own reach built into the material
static var _r := {}
static func reaching(nm: String, far: float) -> ArrayMesh:
	if far <= 0.0: return mesh(nm)
	if not _r.has(nm):
		var m: ArrayMesh = mesh(nm).duplicate(); var wall := WALL.any(func(p): return nm.begins_with(p))
		for i in m.get_surface_count(): m.surface_set_material(i, Mats.upto(m.surface_get_material(i), far, wall))
		_r[nm] = m
	return _r[nm]
func _process(_d: float) -> void:
	var cam := get_viewport().get_camera_3d(); if cam: RenderingServer.global_shader_parameter_set("eye_at", cam.global_position)

func _mm(nm: String, rows: Array, to: float) -> void:
	var c := Vector3.ZERO
	for r in rows: c += r[0].origin
	c /= rows.size()
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = reaching(nm, to); mm.instance_count = rows.size()
	for i in rows.size():
		var x: Transform3D = rows[i][0]; x.origin -= c; mm.set_instance_transform(i, x)
		var t: Color = rows[i][1].srgb_to_linear(); mm.set_instance_custom_data(i, Color(t.r, t.g, t.b, rows[i][2]))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.position = c; mi.set_meta("nm", nm)
	if to > 0.0: # the lot is put away once the nearest of them is out of reach
		var rad := 0.0; for r in rows: rad = maxf(rad, r[0].origin.distance_to(c))
		mi.visibility_range_end = to + rad
	if not (nm in SHADOW or nm.begins_with("s:") or nm.begins_with("v:")): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	if Clatter.T.has(nm): for i in rows.size(): Clatter.note(nm, mi, i, rows[i][0])
