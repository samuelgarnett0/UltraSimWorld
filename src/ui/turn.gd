class_name Turn
extends TextureRect
## One thing for sale, turning slowly in good light. Drag a finger across it to spin it round.
## Names: "eggs" a small thing (assets/street/goods.bin), "f:sofa" furniture, "bike:scoot" something with wheels, "car:hatch" a car.
var vp: SubViewport; var cam: Camera3D; var spin: Node3D; var body: Node3D; var what := "?"; var t := 0.0; var yaw := .5; var push := 0.0; var fade := 1.0; var low := .8 # how far down the picture the thing's underside is
const PAL := ["5b86a0", "d8c8a8", "a9794c", "dfe4e2", "d98a4a", "4a3a30"]
static var _st: ShaderMaterial
static func paint() -> ShaderMaterial:
	if _st == null:
		_st = Mats.named("street").duplicate(); var c := []; for q in PAL: c.append(Color(q))
		_st.set_shader_parameter("pal", c)
	return _st
func _init() -> void:
	vp = SubViewport.new(); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; vp.size = Vector2i(1120, 860); vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE; add_child(vp)
	spin = Node3D.new(); vp.add_child(spin); cam = Camera3D.new(); cam.fov = 24; vp.add_child(cam); cam.transform = Transform3D(Basis.IDENTITY, Vector3(0, 1.25, -4.55)).looking_at(Vector3(0, 0, 0))
	var e := Environment.new(); e.background_mode = Environment.BG_CLEAR_COLOR; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("b4c2d2"); e.ambient_light_energy = 1.0; cam.environment = e
	var ink := MeshInstance3D.new(); ink.mesh = QuadMesh.new(); var im := ShaderMaterial.new(); im.shader = Mats.shader("ink"); im.render_priority = 100; ink.material_override = im; ink.extra_cull_margin = 16000.0; vp.add_child(ink)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-42, 152, 0); s.light_energy = .95; s.light_color = Color("fff4e4"); vp.add_child(s)
	texture = vp.get_texture(); expand_mode = TextureRect.EXPAND_IGNORE_SIZE; stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; mouse_filter = Control.MOUSE_FILTER_STOP
func show_it(m: String) -> void:
	flat = m.begins_with("card:"); if flat: yaw = 0.4
	if m == what: return
	what = m; if body: body.queue_free(); body = null
	if m == "": return
	body = build(m); spin.add_child(body); t = 0.0; push = 0.0; yaw = .55
	var bb := box(body); if m.begins_with("car:"): var L: Dictionary = Car.info[m.get_slice(":", 1)]; bb = AABB(Vector3(-L.W * .5, 0, -L.L * .5), Vector3(L.W, L.H, L.L)) # not the beams of its headlights
	var c := bb.get_center(); var r := maxf(Vector2(bb.size.x, bb.size.z).length() * .5, .001); var k := minf(1.20 / r, 1.62 / maxf(bb.size.y, .001)); low = .5 + minf(.47, bb.size.y * k * .5 * .98 + .06); body.scale = Vector3.ONE * k; body.position = -c * k
	if m.begins_with("f:") and bb.size.y < bb.size.x * .3: yaw = .3
var flat := false # a card shows its face and only rocks
static func build(m: String) -> Node3D:
	var n := Node3D.new(); var k := m.get_slice(":", 1); var l := []
	if m.begins_with("bike:"): var r := Rides.new(); r.make(k); n.add_child(r); r.set_process(false); return n
	if m.begins_with("car:"): var c := Car.make(k, m.get_slice(":", 2)); c.process_mode = Node.PROCESS_MODE_DISABLED; n.add_child(c); return n
	if m.begins_with("card:"): return Album.model([int(k), int(m.get_slice(":", 2)), 9.0, int(m.get_slice(":", 3)) if m.count(":") > 2 else 0])
	if m.begins_with("f:"):
		var q := Plan.mesh_of(k)
		if q == "": q = "crate"
		if q[0] == "*": for p in Plan.KITS[q.substr(1)]: l.append(["rooms", p[0], p[1]])
		else: l.append(["rooms", q, 0.0])
	else: l.append(["goods", m, 0.0])
	for q in l:
		if Street._index(q[0]).man.get(q[1]) == null: push_warning("no model for " + str(q[1])); q[0] = "goods"; q[1] = "fixit"
		var i := MeshInstance3D.new(); i.mesh = Street.mesh(q[0], q[1]); i.position.x = q[2]; n.add_child(i)
		if q[0] == "rooms": for s in i.mesh.get_surface_count(): if i.mesh.surface_get_material(s) == Mats.named("street"): i.set_surface_override_material(s, paint())
	return n
static func box(n: Node3D) -> AABB: ## of everything inside, in n's own space
	var o := AABB(); var first := true
	for i: Node in n.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = (i as MeshInstance3D).mesh.get_aabb(); var x := Transform3D.IDENTITY; var p: Node = i
		while p != n: x = (p as Node3D).transform * x; p = p.get_parent()
		b = x * b; o = b if first else o.merge(b); first = false
	return o
func _process(d: float) -> void:
	t += d; push = lerpf(push, 0.0, 1.0 - exp(-d * 2.2)); yaw += d * (.55 + push); var k := 1.0 - pow(1.0 - clampf(t * 3.4, 0, 1), 3); spin.rotation = Vector3(0, (sin(yaw * .9) * .62 if flat else yaw), 0); spin.scale = Vector3.ONE * (.72 + .28 * k); spin.position.y = -.10 * (1.0 - k)
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & 1: push = clampf(push + e.relative.x * .05, -9.0, 9.0); yaw += e.relative.x * .006
