class_name Cab
extends SubViewport
## A fruit machine you could kick: the cabinet, the glass, the buttons that go down when they are pressed, and three real drums behind the window on the old ones.
## The glass and the sign over it are drawn by whoever owns it, through `face` and `sign_`.
const PW := 1.6; const PH := 1.0
static var made := "" ## who built it. They all have their own idea of tasteful
static var sheet: Texture2D; static var ix := {}; static var across := 8
var skin := "video"; var hue := Color("2f7fb8"); var cam: Camera3D; var face: Glass; var sign_: Glass; var btn := {}; var drums := []; var lamps := []; var lever: Node3D; var led: Array = []; var t := 0.0; var root: Node3D; var pull_ := 0.0; var shake := 0.0; var note: MeshInstance3D; var win_lit := 0.0
class Glass extends SubViewport: ## a pane, drawn on by hand
	var c: Control; var f: Callable
	func _init(sz: Vector2i, fn: Callable) -> void:
		size = sz; f = fn; transparent_bg = true; disable_3d = true; render_target_update_mode = SubViewport.UPDATE_ALWAYS; c = Control.new(); c.size = sz; c.draw.connect(func(): f.call(c)); add_child(c)
	var layers := []
	func over(fn: Callable, clip := Rect2()) -> void: # another sheet on top; clip: nothing outside this shows
		var k := Control.new(); k.size = size; k.draw.connect(func(): fn.call(k)); layers.append(k)
		if clip.has_area(): var h := Control.new(); h.position = clip.position; h.size = clip.size; h.clip_contents = true; k.position = -clip.position; h.add_child(k); add_child(h)
		else: add_child(k)
	func again() -> void:
		c.queue_redraw(); for k in layers: k.queue_redraw()

static func art() -> void:
	if sheet: return
	sheet = load("res://assets/slots/sym.webp"); var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/slots/sym.json")); ix = j.at; across = int(j.w)
static func reg(s: String) -> Rect2: var i := int(ix.get(s, 0)); return Rect2(i % across * 192, i / across * 192, 192, 192)
static func sym(c: CanvasItem, s: String, r: Rect2, m := Color.WHITE) -> void: c.draw_texture_rect_region(sheet, r, reg(s), m)
static func flat(c: Color, tex: Texture2D = null, add := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = c
	if tex: m.albedo_texture = tex; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if add: m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return m
func _pane(sz: Vector2, at: Vector3, m: Material, rx := 0.0) -> MeshInstance3D:
	var q := QuadMesh.new(); q.size = sz; var n := MeshInstance3D.new(); n.mesh = q; n.material_override = m; n.position = at; n.rotation.x = rx; root.add_child(n); return n

func _init(sk: String, h: Color, draw_face: Callable, draw_sign: Callable) -> void:
	skin = sk; hue = h; art(); own_world_3d = true; transparent_bg = true; msaa_3d = Viewport.MSAA_4X; render_target_update_mode = SubViewport.UPDATE_ALWAYS; root = Node3D.new(); add_child(root)
	face = Glass.new(Vector2i(1280, 800), draw_face); sign_ = Glass.new(Vector2i(1280, 200), draw_sign); add_child(face); add_child(sign_)
	cam = Camera3D.new(); add_child(cam); _aim(); size_changed.connect(_aim); var e := Environment.new(); e.background_mode = Environment.BG_CLEAR_COLOR; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("a9b8d6"); e.ambient_light_energy = .95; cam.environment = e
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-52, -28, 0); s.light_energy = .95; s.light_color = Color("fff1dc"); add_child(s)
	_shell(); _pane(Vector2(PW, PH), Vector3(0, 0, .004), flat(Color.WHITE, face.get_texture())); _pane(Vector2(PW, .25), Vector3(0, .665, .055), flat(Color.WHITE, sign_.get_texture()), .16)
	if skin != "video": _pane(Vector2(PW, PH), Vector3(0, 0, .012), _shine()) # light sliding over real glass
	var g := QuadMesh.new(); g.size = Vector2(2.6, 1.3); note = null
func _aim() -> void: ## the whole machine in view, whatever shape the phone is folded into
	var a := float(size.x) / maxf(1.0, size.y); cam.fov = maxf(31.0, rad_to_deg(2.0 * atan(1.04 / (2.92 * a)))); cam.look_at_from_position(Vector3(0, .36, 3.10), Vector3(0, .005, 0))
func _shine() -> StandardMaterial3D: var g := Gradient.new(); g.colors = PackedColorArray([Color(1, 1, 1, .11), Color(1, 1, 1, .05), Color(1, 1, 1, 0), Color(1, 1, 1, 0), Color(1, 1, 1, .05), Color(1, 1, 1, 0)]); g.offsets = PackedFloat32Array([0, .16, .165, .60, .605, .72]); var x := GradientTexture2D.new(); x.gradient = g; x.fill_from = Vector2(0, .1); x.fill_to = Vector2(1, .72); x.width = 128; x.height = 128; var m := flat(Color.WHITE, x, true); return m
func _shell() -> void:
	var m := MK.new(); var body: Color = {mech = Color("6a3b22"), glass = Color("20242f"), dot = Color("b9ac92"), video = {"SALT & SIX": Color("6b3a20"), "KOBO ELECTRONICS": Color("e4e9f2"), "BALDWIN": Color("7a1626")}.get(made, Color("16233f"))}[skin]; var trim: Color = {mech = Color("d8b45a"), glass = Color("c4ccd6"), dot = Color("5b554c"), video = {"SALT & SIX": Color("e0b04a"), "KOBO ELECTRONICS": hue.lightened(.1), "BALDWIN": Color("e8c060")}.get(made, Color("c2cddc"))}[skin]; var x := PW * .5
	for s: float in [-1.0, 1.0]:
		m.box(Vector3(s * (x + .075), -.10, -.10), Vector3(.11, 1.95, .50), body); m.box(Vector3(s * (x + .018), 0, .035), Vector3(.036, PH + .04, .09), trim) # cheeks, and the bright edge of the glass
		m.box(Vector3(s * (x + .075), -.70, .20), Vector3(.11, .30, .42), body.darkened(.12))
	m.box(Vector3(0, PH * .5 + .022, .035), Vector3(PW + .07, .044, .09), trim); m.box(Vector3(0, -PH * .5 - .022, .035), Vector3(PW + .07, .044, .09), trim)
	m.box(Vector3(0, .66, -.09), Vector3(PW + .04, .30, .24), body.darkened(.1)); m.box(Vector3(0, .815, .01), Vector3(PW + .26, .05, .40), trim if skin != "video" else body.lightened(.1)); m.box(Vector3(0, 0, -.62), Vector3(PW, PH, .04), Color("10131d"))
	# the shelf the buttons live on, sloping towards him, and the belly under it
	var d0 := Vector3(-x, -.555, .06); var d1 := Vector3(x, -.555, .06); var d2 := Vector3(x, -.785, .39); var d3 := Vector3(-x, -.785, .39); var dc: Color = {mech = Color("8a1f2a"), glass = Color("2c3346"), dot = Color("cfc3a8"), video = {"SALT & SIX": Color("4a2614"), "KOBO ELECTRONICS": Color("c4ccda"), "BALDWIN": Color("4c0e18")}.get(made, Color("1d2c4c"))}[skin]; m.quad(d3, d2, d1, d0, dc); m.box(Vector3(0, -.82, .39), Vector3(PW + .26, .07, .05), trim); m.box(Vector3(0, -1.14, .27), Vector3(PW, .60, .22), body.darkened(.18))
	if skin == "mech": for i in 9: m.ball(Vector3(-x + .1 + i * (PW - .2) / 8.0, .848, .20), Vector3(.022, .022, .022), Color("ffe6a0"), 8, 6)
	if skin == "video":
		for s: float in [-1.0, 1.0]: # a bright edge up each cheek, a stripe of its own colour, and somewhere for the noise to come out
			m.box(Vector3(s * (x + .134), .02, .155), Vector3(.020, 1.66, .016), trim); m.box(Vector3(s * (x + .018), .66, .05), Vector3(.03, .30, .10), trim)
			for q in 5: m.box(Vector3(s * (x - .10), -.868 - q * .020, .385), Vector3(.17, .008, .02), Color("0c1020"))
		m.box(Vector3(0, .533, .06), Vector3(PW, .020, .05), hue.lightened(.15)); m.box(Vector3(0, -.533, .075), Vector3(PW, .018, .05), hue.lightened(.15)); m.box(Vector3(0, -.868, .385), Vector3(.66, .06, .03), hue); m.box(Vector3(0, -.868, .404), Vector3(.60, .036, .01), trim)
	var b := MeshInstance3D.new(); b.mesh = m.commit(Mats.toon(.0045)); root.add_child(b)
	if skin == "video" or skin == "glass": # strips of light down both sides and over the top
		for s: float in [-1.0, 1.0]: for i in 12: var q := _pane(Vector2(.030, .100), Vector3(s * (x + .098), -.62 + i * .125, .155), flat(hue)); led.append(q)
	elif skin == "mech":
		for i in 9: var q := _pane(Vector2(.10, .10), Vector3(-x + .1 + i * (PW - .2) / 8.0, .85, .225), flat(Color("ffd98a"), _soft(), true)); led.append(q)
		lever = Node3D.new(); lever.position = Vector3(x + .20, -.10, .02); root.add_child(lever); var l := MK.new(); l.cyl(Vector3.ZERO, Vector3(.02, .52, .06), .020, .015, 14, Color("d5dbe2")); l.ball(Vector3(.02, .56, .065), Vector3(.058, .058, .058), Color("d8323c"), 18, 12); l.cyl(Vector3(-.07, 0, 0), Vector3(.035, 0, 0), .055, .050, 18, Color("b9c2cc")); var li := MeshInstance3D.new(); li.mesh = l.commit(Mats.toon(.0045)); lever.add_child(li)
static var _dot: GradientTexture2D
static func _soft() -> Texture2D:
	if _dot == null: _dot = GradientTexture2D.new(); var g := Gradient.new(); g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, .35), Color(1, 1, 1, 0)]); g.offsets = PackedFloat32Array([0, .35, 1]); _dot.gradient = g; _dot.fill = GradientTexture2D.FILL_RADIAL; _dot.fill_from = Vector2(.5, .5); _dot.fill_to = Vector2(1, .5); _dot.width = 64; _dot.height = 64
	return _dot

## A button on the shelf. u: across, 0 to 1; big ones are round and stand proud
func button(k: String, tx: String, u: float, w: float, c: Color, big := false) -> void:
	if btn.has(k): btn[k].node.queue_free()
	var n := Node3D.new(); n.position = Vector3((u - .5) * PW, -.670, .225); n.rotation.x = atan2(.23, .33); root.add_child(n); var base := MK.new(); var cap := MK.new()
	if big: base.cyl(Vector3(0, -.01, 0), Vector3(0, .022, 0), w * .5 + .020, w * .5 + .014, 40, Color("c9d2dc")); cap.cyl(Vector3(0, .01, 0), Vector3(0, .056, 0), w * .5, w * .455, 40, Color.WHITE)
	else: base.box(Vector3(0, .004, 0), Vector3(w + .026, .024, .216), Color("aeb8c6")); cap.box(Vector3(0, .032, 0), Vector3(w, .05, .19), Color.WHITE, Vector2(.93, .90))
	var bi := MeshInstance3D.new(); bi.mesh = base.commit(Mats.toon(.0045)); n.add_child(bi); var ci := MeshInstance3D.new(); var cm := StandardMaterial3D.new(); cm.albedo_color = c; cm.emission_enabled = true; cm.emission = c; cm.roughness = .35; cm.metallic_specular = .6; ci.mesh = cap.commit(cm); ci.material_override = cm; cm.next_pass = Mats.ink(.0045); var sh := _pane(Vector2(w * .86, .040) if not big else Vector2(w * .5, .034), Vector3(0, .0578, -.066 if not big else -w * .30), flat(Color(1, 1, 1, .34), _soft() if big else null)); root.remove_child(sh); sh.rotation.x = -PI * .5; ci.add_child(sh); (sh.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; n.add_child(ci)
	var l := Label3D.new(); l.text = tx; l.font = UI.F_TITLE; l.font_size = 72; l.pixel_size = minf(.00100 if big else .00082, (w * (.74 if big else .88)) / maxf(1.0, UI.F_TITLE.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 72).x)); l.outline_size = 14; l.modulate = Color("fffaf0"); l.outline_modulate = Color(.04, .06, .14, .85); l.rotation.x = -PI * .5; l.position = Vector3(0, .0625, .014); l.scale = Vector3(1, 1.45, 1); l.render_priority = 3; l.outline_render_priority = 2; ci.add_child(l)
	btn[k] = {node = n, cap = ci, mat = cm, col = c, lab = l, on = true, down = 0.0, blink = false, w = w, big = big}
func label(k: String, tx: String) -> void: if btn.has(k): var l: Label3D = btn[k].lab; if l.text != tx: l.text = tx; l.pixel_size = minf(.00100 if btn[k].big else .00082, (float(btn[k].w) * (.74 if btn[k].big else .88)) / maxf(1.0, UI.F_TITLE.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 72).x))
func lit(k: String, on: bool, blink := false) -> void: if btn.has(k): btn[k].on = on; btn[k].blink = blink
func press(k: String) -> void: btn[k].down = 1.0
## which button is under this point of the picture
func hit(p: Vector2) -> String:
	var best := ""; var bd := 1e9
	for k in btn: var b: Dictionary = btn[k]; var o: Vector3 = b.node.global_position; var c := cam.unproject_position(o); var hx := absf(cam.unproject_position(o + Vector3(float(b.w) * .5, 0, 0)).x - c.x) * 1.12 + 8.0; var hy := hx if b.big else size.y * .078; var v := p - c; if absf(v.x) < hx and absf(v.y) < hy and v.length() < bd: bd = v.length(); best = k
	return best
func on_face(p: Vector2) -> Vector2: ## the same, on the glass: in its own 1280 by 800, or nowhere
	var a := cam.unproject_position(Vector3(-PW * .5, PH * .5, 0)); var b := cam.unproject_position(Vector3(PW * .5, -PH * .5, 0)); var q := (p - a) / (b - a) * Vector2(1280, 800); return q
## three drums with the reel bands glued round them
func reels(strips: Array, xs: Array, w: float, cell: float) -> void:
	for d in drums: d.queue_free()
	drums.clear()
	for i in strips.size():
		var n: int = strips[i].size(); var im := Image.create(192, 192 * n, false, Image.FORMAT_RGBA8); im.fill(Color("f7efdc")); var src := sheet.get_image(); if src.is_compressed(): src.decompress()
		src.convert(Image.FORMAT_RGBA8)
		for k in n: im.fill_rect(Rect2i(0, k * 192, 192, 2), Color("dccfb0")); im.blend_rect(src, Rect2i(reg(strips[i][k])), Vector2i(0, k * 192))
		im.generate_mipmaps(); var rad := cell * .5 / tan(PI / n); var mk := SurfaceTool.new(); mk.begin(Mesh.PRIMITIVE_TRIANGLES); var sub := 3
		for k in n * sub:
			var a0 := TAU * (k - sub * .5) / (n * sub); var a1 := TAU * (k + 1 - sub * .5) / (n * sub); var P := func(a: float, x: float) -> Vector3: return Vector3(x, -sin(a) * rad, cos(a) * rad)
			for q: Array in [[a0, -1.0, 0.0], [a0, 1.0, 0.0], [a1, 1.0, 1.0], [a0, -1.0, 0.0], [a1, 1.0, 1.0], [a1, -1.0, 1.0]]: mk.set_uv(Vector2((q[1] + 1.0) * .5, (k + q[2]) / float(n * sub))); mk.set_normal(Vector3(0, -sin(q[0]), cos(q[0]))); mk.add_vertex(P.call(q[0], q[1] * w * .5))
		var mm := StandardMaterial3D.new(); mm.albedo_texture = ImageTexture.create_from_image(im); mm.roughness = .8; mm.cull_mode = BaseMaterial3D.CULL_DISABLED; mm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; var d := MeshInstance3D.new(); d.mesh = mk.commit(); d.material_override = mm; d.position = Vector3(xs[i], .0, -rad - .035); d.set_meta("n", n); root.add_child(d); drums.append(d)
func turn(i: int, stop: float) -> void: var d: MeshInstance3D = drums[i]; d.rotation.x = -TAU * stop / float(d.get_meta("n")) ## which stop is in the middle
func _process(d: float) -> void:
	t += d; pull_ = maxf(0.0, pull_ - d * 2.2); shake = maxf(0.0, shake - d * 2.6); win_lit = maxf(0.0, win_lit - d)
	root.position = Vector3(sin(t * 61.0), sin(t * 47.0), 0) * .006 * shake
	if lever: lever.rotation.x = sin(clampf(pull_, 0, 1) * PI) * 1.25
	for i in led.size():
		var m: StandardMaterial3D = led[i].material_override
		if skin == "mech": m.albedo_color = Color("ffcf70") * (1.0 if (int(t * (9.0 if win_lit > 0.0 else 2.2)) + i) % 3 != 0 else .22)
		else: var k := .5 + .5 * sin(t * (9.0 if win_lit > 0.0 else 1.6) - (i % 12) * .55); m.albedo_color = hue.lightened(.25).lerp(Color("fff6da") if win_lit > 0.0 else hue.darkened(.45), k)
	for k in btn:
		var b: Dictionary = btn[k]; b.down = maxf(0.0, b.down - d * 5.5); (b.cap as Node3D).position.y = -.026 * sin(clampf(b.down, 0, 1) * PI); var on: bool = b.on and (not b.blink or fmod(t, .5) < .30); var m: StandardMaterial3D = b.mat; m.albedo_color = (b.col as Color) if on else (b.col as Color).darkened(.62).lerp(Color("4a5268"), .35); m.emission_energy_multiplier = .42 if on else .02; (b.lab as Label3D).modulate.a = 1.0 if b.on else .45
