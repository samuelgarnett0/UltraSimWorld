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
	body = build(m); spin.add_child(body); t = 0.0; push = 0.0; yaw = -.9 # comes round to face you, and lingers there
	var bb := box(body); if m.begins_with("car:"): var L: Dictionary = Car.info[m.get_slice(":", 1)]; bb = AABB(Vector3(-L.W * .5, 0, -L.L * .5), Vector3(L.W, L.H, L.L)) # not the beams of its headlights
	var c := bb.get_center(); var r := maxf(Vector2(bb.size.x, bb.size.z).length() * .5, .001); var k := minf(1.20 / r, 1.62 / maxf(bb.size.y, .001)); low = .5 + minf(.47, bb.size.y * k * .5 * .98 + .06); body.scale = Vector3.ONE * k; body.position = -c * k
	if m.begins_with("f:") and bb.size.y < bb.size.x * .3: yaw = -.6
var flat := false # a card shows its face and only rocks
static func build(m: String) -> Node3D:
	var n := Node3D.new(); var k := m.get_slice(":", 1); var l := []
	if m.begins_with("bike:"): var r := Rides.new(); r.make(k); n.add_child(r); r.set_process(false); return n
	if m.begins_with("car:"): var c := Car.make(k, m.get_slice(":", 2)); c.process_mode = Node.PROCESS_MODE_DISABLED; n.add_child(c); return n
	if m.begins_with("box:"): return _case(k)
	if m.begins_with("card:"): return Album.model([int(k), int(m.get_slice(":", 2)), 9.0, int(m.get_slice(":", 3)) if m.count(":") > 2 else 0])
	if m.begins_with("r:"): l.append(["rooms", k, 0.0])
	elif m.begins_with("f:"):
		var q := Plan.mesh_of(k)
		if q == "": q = "crate"
		if q[0] == "*": for p in Plan.KITS[q.substr(1)]: l.append(["rooms", p[0], p[1]])
		else: l.append(["rooms", q, 0.0])
	else: l.append(["goods", m, 0.0])
	for q in l:
		if Street._index(q[0]).man.get(q[1]) == null: push_warning("no model for " + str(q[1])); q[0] = "goods"; q[1] = "fixit"
		var i := MeshInstance3D.new(); i.mesh = Street.mesh(q[0], q[1]); i.position.x = q[2]; n.add_child(i); i.rotation.y = PI / 2 if q[1] == "bread" else 0.0 # a loaf is read from the side
		if q[0] == "rooms": for s in i.mesh.get_surface_count(): if i.mesh.surface_get_material(s) == Mats.named("street"): i.set_surface_override_material(s, paint())
	return n
static func _case(g: String) -> Node3D: ## a game in its case, cover to the front
	var n := Node3D.new(); var b := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(.140, .180, .014); b.mesh = bm; b.position.y = .09; b.material_override = _flat(Color({hc = "1f3f78", tc = "1f3f78", bb = "e8604a"}.get(g, "2b2440"))); n.add_child(b)
	var f := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(.129, .172); f.mesh = q; f.position = Vector3(0, .09, -.0073); f.rotation.y = PI; var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/games/t/box_%s.webp" % g); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; f.material_override = m; n.add_child(f); return n
static func box(n: Node3D) -> AABB: ## of everything inside, in n's own space
	var o := AABB(); var first := true
	for i: Node in n.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = (i as MeshInstance3D).mesh.get_aabb(); var x := Transform3D.IDENTITY; var p: Node = i
		while p != n: x = (p as Node3D).transform * x; p = p.get_parent()
		b = x * b; o = b if first else o.merge(b); first = false
	return o
## ------------------------------------------------ the shelf itself: everything there is, standing in rows with its price under it. Tap one to take it down
signal chose(i: int)
var rack: Node3D; var racking := false; var cells := []; var row := 0.0; var row_to := 0.0; var rows := 0; var dragged := 0.0; var cols := 4; var still := 0; const CW := .62; const CH := .66
static func rackable(its: Array) -> bool: return its.size() >= 4 and its.all(func(q): return str(q.get("m", "")) != "" and not str(q.get("m", "")).get_slice(":", 0) in ["f", "car", "bike"])
static func _flat(c: Color) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 1.0; m.metallic_specular = 0.0; m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON; return m
const FIN := {wood = ["6b452e", "b98a5c", "f2e6cc"], fridge = ["6f9fb8", "c4d8e2", "eef8fc"], dark = ["18222f", "2c3c4e", "bfeaf2"], white = ["6c98a8", "c2d2d6", "f4f8f8"], steel = ["6d5a4c", "b9c2c7", "f3dfae"], paint = ["3f6a78", "e2d3b4", "f6f1e4"]} # back, boards, price strip
static func finish(k: String) -> String:
	for q in [["dark", "vape offie club music arcade tech phones mobile"], ["white", "costless chemist sweets icecream pharmacy hospital vet whitegoods"], ["steel", "chippy kebab curry pizza cafe pub kipper kiosk butcher"], ["paint", "charity books news flowers surf pets toys"]]: if k in (q[1] as String).split(" "): return q[0]
	return "wood"
func stock(its: Array, fin: String) -> void:
	if rack: rack.queue_free()
	rack = Node3D.new(); vp.add_child(rack); cells = []; cols = 3 if its.size() <= 6 else 4; rows = ceili(its.size() / float(cols)); var wide := cols * CW + .10; var F: Array = FIN[fin]; var wood := _flat(Color(F[0])); var board := _flat(Color(F[1])); var strip := _flat(Color(F[2]))
	var slab := func(p: Vector3, z: Vector3, m: Material) -> void: var b := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = z; b.mesh = bm; b.position = p; b.material_override = m; rack.add_child(b)
	var full := maxi(rows, 2 if its.size() <= 6 else 3); var hi := full * CH; slab.call(Vector3(0, -hi * .5 + CH * .5, .36), Vector3(wide, hi + 1.2, .04), wood)
	for s in [-1, 1]: slab.call(Vector3(s * (wide * .5 + .03), -hi * .5 + CH * .5, .06), Vector3(.06, hi + 1.2, .64), board)
	for r in range(-1, full + 1): slab.call(Vector3(0, -r * CH - .30, .06), Vector3(wide, .035, .60), board); slab.call(Vector3(0, -r * CH - .305, -.25), Vector3(wide, .085, .012), strip)
	for i in its.size():
		var x := (cols * .5 - .5 - i % cols) * CW; var y := -(i / cols) * CH - .282; var one := build(its[i].m); var bb := box(one); var k := minf(.44 / maxf(bb.size.x, .001), minf(.47 / maxf(bb.size.y, .001), .40 / maxf(bb.size.z, .001))); var card: bool = str(its[i].m).begins_with("card:"); var c := Node3D.new(); c.position = Vector3(x, y, 0); rack.add_child(c)
		var c0 := bb.get_center(); var deep := clampi(int(.40 / maxf(bb.size.z * k, .10)), 1, 3) if not card else 1; var thin: bool = bb.size.x * k < .20
		for d in deep: # more of the same behind it, and beside it if it's a narrow thing
			for q in ([-.5, .5] if thin else [0.0]):
				var n: Node3D = one if d == 0 and q <= 0.0 else one.duplicate(); n.scale = Vector3.ONE * k; n.position = Vector3(-c0.x * k + q * maxf(bb.size.x * k + .02, .10), -bb.position.y * k, -c0.z * k - .21 + bb.size.z * k * .5 + d * (bb.size.z * k + .012)); c.add_child(n)
		var pr := Label3D.new(); pr.text = str(its[i].get("right", "")).get_slice("  ", 0).left(12); pr.font = UI.F_BOLD; pr.font_size = 44; pr.outline_size = 0; pr.modulate = Color("1b2430") if not its[i].get("off", false) else Color("a03a3a"); pr.pixel_size = .0013; pr.position = Vector3(x, y - .023, -.258); pr.rotation.y = PI; pr.shaded = false; rack.add_child(pr)
		cells.append(c)
	rack.visible = racking; still = 0
func show_rack(on: bool, i := 0) -> void:
	if on and rack == null: return
	racking = on; spin.visible = not on; still = 0
	if rack: rack.visible = on
	if on: row_to = -.5 if rows < 3 else clampf(floorf(i / float(cols)) - 1.0, 0.0, maxf(0.0, rows - 3.0)); row = row_to; low = 2.0; _aim()
	else: vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE; cam.fov = 24; cam.transform = Transform3D(Basis.IDENTITY, Vector3(0, 1.25, -4.55)).looking_at(Vector3.ZERO)
func _aim() -> void: cam.fov = 24; var y := -(row + 1.0) * CH; cam.transform = Transform3D(Basis.IDENTITY, Vector3(0, y + .42, -(4.0 if cols == 3 else 4.95))).looking_at(Vector3(0, y - .02, 0))
func _rack(d: float) -> void:
	if absf(row_to - row) > .002: row = lerpf(row, row_to, 1.0 - exp(-d * 12.0)); _aim(); still = 0
	still += 1; vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if still < 6 else SubViewport.UPDATE_DISABLED # nothing moves, so nothing is drawn
func _at(p: Vector2) -> int: ## which thing is under a finger
	var v := Vector2(vp.size); var k := minf(size.x / v.x, size.y / v.y); var q := (p - (size - v * k) * .5) / k; var best := -1; var bd := 1e9
	for i in cells.size():
		var a := cam.unproject_position(cells[i].position + Vector3(CW * .5, -.04, -.1)); var b := cam.unproject_position(cells[i].position + Vector3(-CW * .5, CH - .05, -.1)); var r := Rect2(a, Vector2.ZERO).expand(b)
		if r.has_point(q) and r.get_center().distance_to(q) < bd: bd = r.get_center().distance_to(q); best = i
	return best
func _process(d: float) -> void:
	if racking: _rack(d); return
	t += d; push = lerpf(push, 0.0, 1.0 - exp(-d * 2.2)); yaw += d * (.55 + push); var k := 1.0 - pow(1.0 - clampf(t * 3.4, 0, 1), 3); spin.rotation = Vector3(0, (sin(yaw * .9) * .62 if flat else yaw - .72 * sin(yaw)), 0); spin.scale = Vector3.ONE * (.72 + .28 * k); spin.position.y = -.10 * (1.0 - k)
func _gui_input(e: InputEvent) -> void:
	if racking:
		if e is InputEventMouseMotion and e.button_mask & 1:
			dragged += absf(e.relative.x) + absf(e.relative.y); if rows > 3: row_to = clampf(row_to - e.relative.y * 3.2 / size.y, 0.0, rows - 3.0)
		elif e is InputEventMouseButton and e.button_index == 1:
			if e.pressed: dragged = 0.0
			elif dragged < 14.0:
				var i := _at(e.position); if i >= 0: chose.emit(i)
			elif rows > 3: row_to = roundf(row_to)
		return
	if e is InputEventMouseMotion and e.button_mask & 1: push = clampf(push + e.relative.x * .05, -9.0, 9.0); yaw += e.relative.x * .006
