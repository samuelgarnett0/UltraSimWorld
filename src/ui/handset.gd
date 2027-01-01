class_name Handset
extends Control
## His phone, held up in front of his own eyes: the real hand and the real phone, with a screen that works.
##   var h := await Handset.open(world);  var i := await h.home(items);  ...  every UI.menu opened meanwhile lands on the phone's own screen;  await h.shut()
## Three phones: 0 a brick with a green screen and big square letters, 1 and 2 smartphones with icons, swiping and a widget of how you are.
static var on: Handset
static var rig: UI.Stage; static var rig_key := "" # the hand is kept between uses, it takes a moment to build
signal done(i: int)
const WIDE := .0170 # how much further each way the folding one opens, to his left
const TILT := [.62, .62, .62]
const NIGHT := Color("0b1424"); const CARD := Color("16263d"); const EDGE := Color("2a4568"); const SOFT := Color("9db4c9")
const GREEN := Color("8fae3c"); const GREEN2 := Color("7d9b30"); const DARK := Color("1c2a0e")
const APP := {"DOORSTEP": ["food", "d98a2f"], "ODD JOBS": ["wrench", "4f8f4a"], "STATS": ["stats", "2f9fb4"], "MAP": ["map", "3b8f6b"], "PEOPLE": ["people", "4f7fd0"], "TAXI": ["car", "c9a227"], "INJURY LINE": ["people", "3f9f8c"], "PLANS": ["clock", "7a6fd0"], "FROM HOME": ["biz", "d98a3f"], "TWO'S COMPANY": ["people", "c25a82"], "BILLS": ["home", "4a7f6a"], "BATTERY": ["batt", "5d8f3a"], "MISSIONS": ["flag", "c9793c"], "HELP": ["study", "2f9f7a"], "STORIES": ["talk", "b0533f"], "SKILLS": ["star", "b8932f"], "BAG": ["pack", "7b62b8"], "WORK": ["work", "4a6a8c"], "SETTINGS": ["cog", "56657a"], "SWAPSHOP": ["swap", "2f9f7c"], "HOMEFINDER": ["home", "c25a62"], "KIPSTER": ["home", "d0567a"], "TILLROLL": ["biz", "a8628f"], "SIDE GIG": ["laptop", "4b6fc4"], "GULL LINE": ["bus", "2f6fa8"], "SHIFTWORK": ["work", "c9793c"], "FULL TIME": ["trophy", "3b8f6b"], "WALLFLOWER": ["deco", "c25a82"], "APP STORE": ["store", "2a87d8"], "WORM": ["worm", "5f8a35"]}
const DOCK := ["PEOPLE", "MAP", "MISSIONS", "BAG"]
var wide := false; var w: World; var kind := 0; var pic: Control; var scr: Control; var thumb: TextureRect; var S := 1.0; var k := 1.0 # S picture dots in a metre, k size of the lettering
var page := {}; var prev := {}; var slide := 1.0; var way := 1; var trail := []; var going := false; var hands := false # hands: somebody is waiting for a tap
var finger := -1; var p0 := Vector2.ZERO; var pl := Vector2.ZERO; var moved := 0.0; var drag := ""; var vel := 0.0; var hit := -1; var hx := 0.0; var hy := 0.0; var t := 0.0; var up := 0.0; var dive := false; var cam0 := []; var pit := 0.0; var key_t := {}; var portrait: UI.Stage; var lit := 0.0; var thumb_x := 1.0; var dab := 0.0; var bg: TextureRect; var over_ := 0.0; var below := 0.0; var aimed := false # over_: how much phone there is above the top of the screen, below: how far down it has to go to be out of sight

var bars: Gauges
static func open(ww: World) -> Handset:
	if not UI.auto.is_empty() or on: return null
	var h := Handset.new(); h.w = ww; h.kind = mini(1, int(G.s.phone)); h.wide = Bills.fold(); on = h; await h._in(); return h
## It went out of his pocket and across the pavement. The brick doesn't care
static func drop(chance: float) -> void:
	if Bills.tough() or randf() > chance or int(G.s.get("crack", 0)) >= 3: return
	G.s.crack = int(G.s.get("crack", 0)) + 1; G.s.crack_at = randi() % 1000; Au.play("glass", 1.7, -12); UI.toast("Your phone hit the ground. The screen's cracked" if G.s.crack == 1 else "Your phone hit the ground again", UI.CORAL)
func _in() -> void:
	# down behind his eyes while he lifts it, then the street goes soft
	UI.shush(); var p := w.player; UI._open(self); set_meta("film", true); mouse_filter = Control.MOUSE_FILTER_STOP; Au.play("open"); dive = p.car == null and not w.rides.on and w.live and w.cam_over == null and p.visible and G.settings.get("dive", true)
	if dive:
		pit = w.cam_pitch; var b := Basis(Vector3.UP, w.cam_yaw) * Basis(Vector3.RIGHT, -.38); var eye := p.global_position + Vector3(0, 1.60, 0) + Basis(Vector3.UP, w.cam_yaw) * Vector3(0, 0, -.10)
		if Settle.on.is_empty(): p.h.play("phone")
		else: # from the bed, the settee or the bench, the way he's lying or sitting
			p.h.play(Settle.phone()); await get_tree().create_timer(.45).timeout; var hd: Transform3D = p.h.skel.global_transform * (p.h as Hero).bone("head"); eye = hd * Vector3(0, .085, -.16); b = hd.basis.orthonormalized() * Basis(Vector3.RIGHT, -.10)
		cam0 = [w.cam.global_transform, w.cam.fov]; var e := 0.0
		while e < 1.0:
			await get_tree().process_frame; e = minf(1.0, e + get_process_delta_time() / .30); var s := e * e * (3.0 - 2.0 * e); var x := (cam0[0] as Transform3D).interpolate_with(Transform3D(b, eye), s); w.cam_over = [x, lerpf(cam0[1], 60.0, s)]; w.cam.global_transform = x; w.cam.fov = lerpf(cam0[1], 60.0, s); if s > .72: p.h.visible = false
	var im: Image
	if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; im = get_viewport().get_texture().get_image()
	if im and im.get_width() > 8: Store.last = Store.soft(im)
	bg = TextureRect.new(); bg.texture = Store.last; bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; bg.modulate = Color(.62, .68, .78, 0.0); add_child(bg); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pic = Control.new(); pic.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(pic); _rig(); scr = Control.new(); scr.clip_contents = true; scr.mouse_filter = Control.MOUSE_FILTER_IGNORE; scr.draw.connect(_paint); pic.add_child(scr); _thumb(); _place()
	pic.draw.connect(_keys); create_tween().tween_property(bg, "modulate:a", 1.0, .16); var wt := 0
	while not aimed and wt < 12: wt += 1; await get_tree().process_frame # not a glimpse of it before the hand is in place
	if not is_inside_tree() or on != self: return
	var tw := create_tween(); tw.tween_method(func(v: float): up = v; pic.position.y = below * (1.0 - v), 0.0, 1.0, .36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); create_tween().tween_property(self, "lit", 1.0, .22).set_delay(.20); create_tween().tween_callback(func(): if on == self: set_meta("covers", true)).set_delay(.22)
func shut() -> void:
	UI.hush = false; UI.unhush()
	if not is_inside_tree(): on = null; return
	Au.play("back"); hands = false; if bars: bars.queue_free(); bars = null
	remove_meta("covers"); if is_instance_valid(w) and w.pace: w.pace._process(0.0)
	if dive and is_instance_valid(w): # back out over his shoulder while the phone goes down
		if not Settle.on.is_empty(): w.player.h.play(Settle.rest())
		w.player.h.visible = true; w.cam_over = null; w.cam_d = .5; w.cam_pitch = -.62; var tq := w.create_tween(); tq.tween_property(w, "cam_pitch", pit, .42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var tw := create_tween().set_parallel(true); tw.tween_property(pic, "position:y", below, .24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN); tw.tween_property(bg, "modulate:a", 0.0, .20).set_delay(.04); await tw.finished; on = null; pic.remove_child(rig); UI._close(self)

# ------------------------------------------------------------ the hand and the phone
func _rig() -> void:
	var key := str(int(G.s.phone), hash(G.s.look))
	if rig == null or not is_instance_valid(rig) or rig_key != key:
		if rig and is_instance_valid(rig): rig.queue_free()
		rig = UI.Stage.new(G.s.look); rig_key = key; rig.stretch_mode = TextureRect.STRETCH_SCALE; rig.h.play("fp"); rig.h.hold("phone"); var m := rig.h.held as MeshInstance3D; m.mesh = _model(kind)
		if kind == 0: rig.h.fing.grip = "brick"; m.transform = brick_at() # it has a grip of its own: narrower, thicker, held low down
		else: rig.h.fing.grip = "flat" if wide else "glass"; m.transform = m.transform.orthonormalized() * Transform3D(Basis(Vector3.BACK, TILT[kind]), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(0, .012, 0)) # the arm comes up from the lower right
	pic.add_child(rig); rig.show_behind_parent = true; rig.position = Vector2.ZERO
static func _pill(w: float, h: float, r: float, at := Vector2.ZERO) -> PackedVector2Array: # the same way round as Props' one, with rounder corners
	var o := PackedVector2Array(); var n := 9 if r > .003 else 4
	for q in 4:
		var c := Vector2([1, -1, -1, 1][q] * (w - r), [1, 1, -1, -1][q] * (h - r)); for i in n + 1: o.append(at + c + Vector2.from_angle(PI * .5 * (q + float(i) / n)) * r)
	return o
static func _pebble(m: MK) -> PackedVector2Array: # the brick: ours, not anybody else's. Fat, blue, rounder at the bottom than the top, a stub of an aerial. Gives back the shape of its screen
	var g := PackedVector2Array()
	var A := _pill(.0245, .058, .0115, Vector2(0, 0)); var B := _pill(.0225, .056, .0100); var C := _pill(.0212, .0547, .0090); var body := Color("2f5470"); var plate := Color("3f6a88"); var edge := Color("223f57")
	Props._band(m, B, -.0044, A, -.0015, edge); Props._band(m, A, -.0015, A, .0085, body); Props._band(m, A, .0085, B, .0120, body); Props._band(m, B, .0120, C, .0128, plate); Props._face(m, B, -.0044, edge, false); Props._face(m, C, .0128, plate)
	m.cyl(Vector3(-.0165, .055, .004), Vector3(-.0165, .069, .004), .0052, .0042, 14, edge) # aerial
	Props._face(m, _pill(.0204, .0178, .0050, Vector2(0, .0220)), .0131, Color("101820")); g = _pill(.0179, .0153, .0010, Vector2(0, .0220))
	for i in 3: Props._face(m, _pill(.0014, .0014, .0013, Vector2(-.0050 + i * .0050, .0490)), .0131, Color("16242f")) # earpiece
	var key := func(x: float, y: float, a: float, b: float, r: float, c: Color) -> void: var o := _pill(a, b, r, Vector2(x, y)); var q := _pill(a - .0009, b - .0009, r * .8, Vector2(x, y)); Props._band(m, o, .0128, q, .0146, c.darkened(.22)); Props._face(m, q, .0146, c)
	key.call(0.0, -.0052, .0088, .0032, .0030, Color("6fb3c9")); key.call(-.0148, -.0052, .0042, .0028, .0024, Color("c9d3d8")); key.call(.0148, -.0052, .0042, .0028, .0024, Color("c9d3d8"))
	for e in [-1.0, 1.0]: m.tri(Vector3(.0148 * e - .0016, -.0052 + e * .0010, .0148), Vector3(.0148 * e + .0016, -.0052 + e * .0010, .0148), Vector3(.0148 * e, -.0052 - e * .0014, .0148), Color("20323f"))
	Props._face(m, _pill(.0040, .0005, .0004, Vector2(0, -.0052)), .0148, Color("dff3f8"))
	for r in 4: for c in 3: key.call(-.0136 + c * .0136, -.0152 - r * .0096, .0056, .0033, .0028, Color("d5dde0"))
	return g
## The same phone in his hand out in the world: a dim green screen with something written on it
static var _brickm: ArrayMesh
static func pebble(says := "") -> MeshInstance3D:
	if _brickm == null:
		var m := MK.new(); var g := _pebble(m); Props._face(m, g, .0135, Color("9fc97a")); _brickm = m.commit(Mats.toon())
	var o := MeshInstance3D.new(); o.mesh = _brickm; _print(o); if says != "": write(o, says)
	return o
static func write(o: Node3D, says: String) -> void: var l := Label3D.new(); l.text = says; l.font = UI.F_BOLD; l.font_size = 64; l.pixel_size = .00016; l.position = Vector3(0, .0220, .0139); l.modulate = Color("16240f"); l.outline_size = 0; l.shaded = false; o.add_child(l)
static func brick_at() -> Transform3D: return (Fingers.place("brick") as Transform3D).orthonormalized() * Transform3D(Basis.IDENTITY, Vector3(0, .018, 0))
func _model(n: int) -> ArrayMesh:
	var m := MK.new(); var g := PackedVector2Array()
	if n == 0: g = _pebble(m)
	else:
		var ex := WIDE if wide else 0.0; var o0 := Vector2(-ex, 0); var chunk: bool = int(G.s.phone) == 2; var rd: float = .0010 if not chunk else -.0015
		var A := _pill(.0355 + ex, .0735, .0100 + rd, o0); var B := _pill(.0347 + ex, .0727, .0092 + rd, o0); var C := _pill(.0337 + ex, .0717, .0082, o0); var rim := Color(Bills.phone()[5])
		Props._band(m, B, -.0044, A, -.0028, rim.darkened(.2)); Props._band(m, A, -.0028, A, .0026, rim); Props._band(m, A, .0026, B, .0038, rim.lightened(.12)); Props._band(m, B, .0038, C, .0043, Color("0a0c11")); Props._face(m, B, -.0044, Color("1b2230"), false); Props._face(m, C, .0043, Color("07080c")); g = _pill(.03205 + ex, .07005, .0064, o0)
		if chunk: # a rubber bumper all the way round, fatter at the corners, with grips down the sides
			var J := _pill(.0368, .0748, .0112, o0); var rub := Color("23272b"); Props._band(m, A, -.0050, J, -.0040, rub); Props._band(m, J, -.0040, J, .0032, rub); Props._band(m, J, .0032, A, .0042, rub.lightened(.10))
			for cx in [-1, 1]: for cy in [-1, 1]: m.cyl(Vector3(cx * .0262, cy * .0640, -.0056), Vector3(cx * .0262, cy * .0640, .0041), .0131, .0126, 22, rub)
			for cx in [-1, 1]: for i in 7: m.box(Vector3(cx * .0370, -.030 + i * .0055, -.0004), Vector3(.0012, .0022, .0056), rim)
		if int(G.s.phone) == 4: for cx in [-1, 1]: m.box(Vector3(cx * .0357, 0, -.0002), Vector3(.0014, .0110, .0080), rim.lightened(.3)) # the hinge
		if wide: for cy in [-1, 1]: m.box(Vector3(-ex, cy * .0738, -.0002), Vector3(.0110, .0014, .0080), rim.lightened(.35))
		m.box(Vector3(.0361, .020, -.0002), Vector3(.0012, .014, .0030), rim.darkened(.1)); m.box(Vector3(.0361, .042, -.0002), Vector3(.0012, .008, .0030), rim.darkened(.1))
	var o: ArrayMesh = m.commit(Mats.toon()); var q := MK.new(); Props._face(q, g, .0135 if n == 0 else .0045, Color.GREEN); var key := StandardMaterial3D.new(); key.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; key.albedo_color = Color(0, 1, 0); var a: ArrayMesh = q.commit(key); o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a.surface_get_arrays(0)); o.surface_set_material(o.get_surface_count() - 1, key); return o
static func _print(on_: Node3D) -> void: # what is written on the brick's keys
	var put := func(s: String, x: float, y: float, z: float, h: float, c: Color) -> void: var l := Label3D.new(); l.text = s; l.font = UI.F_BOLD; l.font_size = 96; l.pixel_size = h / 96.0; l.position = Vector3(x, y, z); l.modulate = c; l.outline_size = 0; l.shaded = false; l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; on_.add_child(l)
	for r in 4: for c in 3: put.call("123456789*0#"[r * 3 + c], -.0136 + c * .0136, -.0152 - r * .0096, .0149, .0056, Color("20323f"))
	put.call("PEBBLE", 0.0, .0416, .0131, .0036, Color("cfe0ea"))
const KEYED := "shader_type canvas_item; uniform vec2 pix; uniform float back = 1.0; uniform vec2 reg; float solid(sampler2D t, vec2 u) { vec4 c = texture(t, u); return 1.0 - clamp(c.g - max(c.r, c.b), 0.0, 1.0); } void fragment() { vec2 uv = UV; float R = reg.x; float mid = reg.y + (reg.x - reg.y) * 0.38; bool off = false; if (uv.x > mid) { uv.x = R - (R - uv.x) * back; off = uv.x < mid; if (off) uv.x = mid; } vec4 c = texture(TEXTURE, uv); float a = 1.0 - clamp(c.g - max(c.r, c.b), 0.0, 1.0); vec3 k = (c.rgb - vec3(0.0, 1.0 - a, 0.0)) / max(a, 0.02); float s = 0.0; for (int i = 0; i < 12; i++) { float t = float(i) * 2.4; s += solid(TEXTURE, uv + vec2(9.0, -7.0) * pix + vec2(cos(t), sin(t)) * sqrt(float(i) + 0.5) * 3.2 * pix); } s = off ? 0.0 : s / 12.0 * 0.42; float o = a + s * (1.0 - a); COLOR = vec4(mix(vec3(0.0), clamp(k, 0.0, 1.0), a / max(o, 0.001)), o); }"
func _thumb() -> void: # his thumb, in front of the glass
	var sh := Shader.new(); sh.code = KEYED; var mt := ShaderMaterial.new(); mt.shader = sh; thumb = TextureRect.new(); thumb.texture = AtlasTexture.new(); thumb.material = mt; thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE; pic.add_child(thumb)
func _place() -> void:
	if scr == null: return
	var s := size; var half: Vector2 = Vector2(.0322 + (WIDE if wide else 0.0), .0702) if kind > 0 else Vector2(.0180, .0154); var mid := Vector2(-WIDE if wide else 0.0, 0) if kind > 0 else Vector2(0, .0220); var front: float = .0043 if kind > 0 else .0133
	var W := clampf(s.x * .40, 430.0, 500.0) if kind > 0 else clampf(s.x * .42, 470.0, 560.0); W = minf(W, s.y * .72)
	if wide: W = minf(s.x * .62, W * half.x / .0322)
	if kind > 0 and s.y > 900.0: W = minf(W, (s.y - 74.0) * half.x / .0735)
	if kind == 0: W = floorf(W / 120.0) * 120.0 if W >= 480.0 else 480.0
	S = W / (half.x * 2.0); k = W / (480.0 * (half.x / .0322 if wide else 1.0)); var H := half.y * 2.0 * S; var top := maxf(22.0 + (.0735 - half.y) * S, (s.y - H) * .5) if kind > 0 else maxf(46.0, (s.y - H) * .16)
	pic.size = s; var tall := (.0735 if kind > 0 else .0705) - mid.y; var at_top := top + H * .5 - tall * S; over_ = ceilf(maxf(0.0, -at_top) + 10.0); below = s.y - at_top + 24.0; pic.position = Vector2(0, below * (1.0 - up)); scr.position = Vector2(roundf((s.x - W) * .5), roundf(top)); scr.size = Vector2(W, minf(H, s.y - top)); scr.queue_redraw(); pic.queue_redraw()
	# the camera is put exactly in front of the glass, so the drawn screen and the modelled one are the same thing
	var res := clampf(float(get_window().size.x) / s.x, 1.0, 2.2); var whole := s + Vector2(0, over_); rig.position = Vector2(0, -over_); rig.size = whole; rig.vp.size = Vector2i(whole * res); rig.vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if thumb: var at: AtlasTexture = thumb.texture; at.atlas = rig.vp.get_texture(); at.region = Rect2((scr.position + Vector2(0, over_)) * res, scr.size * res); thumb.position = scr.position; thumb.size = scr.size; (thumb.material as ShaderMaterial).set_shader_parameter("pix", Vector2.ONE / Vector2(rig.vp.size) * res); (thumb.material as ShaderMaterial).set_shader_parameter("reg", Vector2((scr.position.x + scr.size.x) / s.x, scr.position.x / s.x))
	if kind == 0:
		if bars == null: bars = Gauges.new(); add_child(bars)
		bars.side = scr.position.x - half.x * .35 * S
	_aim_later(mid, front, (top + H * .5 - (s.y - over_) * .5) / S)
func _aim_later(mid: Vector2, front: float, off: float) -> void:
	var h := rig.h; h.ap.speed_scale = 1.0; h.play("fp", 1.0, true); h.ap.advance(1.0); h.ap.advance(.01); h.ap.speed_scale = 0.0
	for i in 3: await get_tree().process_frame
	if not is_instance_valid(self) or not is_instance_valid(rig): return
	var x := h.held.global_transform.orthonormalized(); var d := .42; rig.cam.global_transform = Transform3D(x.basis, x.origin + x.basis * Vector3(mid.x, mid.y + off, front + d)); rig.cam.near = .20; rig.cam.fov = rad_to_deg(2.0 * atan((size.y + over_) / S * .5 / d))
	if OS.has_environment("SHOT"): print("LOG held ", x.origin, " cam ", rig.cam.position, " fov ", rig.cam.fov)
	rig.vp.render_target_update_mode = SubViewport.UPDATE_ONCE # a still hand costs nothing
	if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw
	aimed = true
func _notification(n: int) -> void:
	if n == NOTIFICATION_RESIZED and scr: _place()

# ------------------------------------------------------------ pages
func home(items: Array) -> int: ## the first page: which of these was opened, -1 to put it away
	going = false; var bk := not trail.is_empty(); trail = []; _go({k = "home", items = items, y = 0.0, sel = page.get("hsel", 0) if kind == 0 else 0}, -1 if bk else (0 if page.is_empty() else 1)); return await _wait()
func menu(title: String, items: Array, o: Dictionary) -> int:
	if going: await get_tree().process_frame; return -1
	var at := trail.find(title); var same: bool = page.get("title", "") == title; var d := 0 if same else (-1 if at >= 0 else 1)
	if at >= 0: trail.resize(at + 1)
	else: trail.append(title)
	var q := {k = "list", title = title, items = items, o = o, y = page.get("y", 0.0) if same else 0.0, sel = clampi(_first(items, int(o.get("at", page.get("sel", 0) if same else 0))), 0, maxi(0, items.size() - 1)), face = o.get("look", {}) if kind > 0 else {}, back = o.get("back", true)}
	_go(q, d); return await _wait()
func _first(items: Array, i: int) -> int: # the brick starts on something that can be chosen
	for n in items.size(): var j := (i + n) % items.size(); if not items[j].get("off", false): return j
	return i
func _wait() -> int: hands = true; var i: int = await done; hands = false; return i
func _tell(i: int) -> void: if hands: hands = false; dab = 1.0; Au.play("tick" if i >= 0 else "back", 1.2 if kind == 0 else 1.0); done.emit.call_deferred(i)
func _go(q: Dictionary, d: int) -> void:
	prev = page if d != 0 else {}; page = q; way = d; slide = 0.0 if d != 0 else 1.0; hit = -1; vel = 0.0
	if portrait: portrait.queue_free(); portrait = null
	if not (q.get("face", {}) as Dictionary).is_empty(): portrait = UI.Stage.new(q.face, true); portrait.vp.size = Vector2i(480, 600); portrait.h.play("idle"); scr.add_child(portrait); portrait.size = Vector2(152, 190) * k; portrait.visible = false
	if scr: scr.queue_redraw()
func quiet() -> bool: return slide >= 1.0 and absf(vel) < 4.0 and lit >= 1.0
func _process(d: float) -> void:
	t += d; if scr == null: return
	var live := not quiet() or finger >= 0 or absf(hx - roundf(hx)) > .001
	if slide < 1.0: slide = minf(1.0, slide + d * (4.6 if kind > 0 and not Bills.saver() else 30.0))
	if finger < 0 and page.has("y"):
		var lim := _most(); if absf(vel) > 4.0: page.y += vel * d; vel *= exp(-d * 4.2)
		if page.y < 0.0 or page.y > lim: page.y = lerpf(page.y, clampf(page.y, 0.0, lim), 1.0 - exp(-d * 16.0)); vel *= exp(-d * 14.0); live = true
		hx = lerpf(hx, clampf(roundf(hx), 0.0, 1.0), 1.0 - exp(-d * 14.0))
	if not Faces.q.is_empty() or Faces.busy: live = true # pictures still coming
	if fmod(t, 1.0) < d: live = true # the clock
	if portrait: portrait.position = Vector2(scr.size.x - portrait.size.x - 8 * k, 42 * k - float(page.get("y", 0.0))) + Vector2((1.0 - _ez(slide)) * scr.size.x * way, 0); portrait.visible = true
	for q in key_t.keys(): key_t[q] -= d; pic.queue_redraw(); if key_t[q] <= 0.0: key_t.erase(q)
	dab = maxf(0.0, dab - d * 5.0); var want := (1.0 if page.get("k", "") == "home" else 1.95) - sin(dab * PI) * .16
	if absf(want - thumb_x) > .002 or dab > 0.0: thumb_x = lerpf(thumb_x, want, 1.0 - exp(-d * 13.0)); (thumb.material as ShaderMaterial).set_shader_parameter("back", thumb_x if kind > 0 else 1.0)
	if live: scr.queue_redraw()
func _most() -> float: return maxf(0.0, float(page.get("h", 0.0)) - scr.size.y + 110.0 * k) if kind > 0 else 0.0
func _ez(x: float) -> float: return 1.0 - pow(1.0 - x, 3)

# ------------------------------------------------------------ fingers
func _gui_input(e: InputEvent) -> void:
	if scr == null or up < .9: return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		var p: Vector2 = e.position - pic.position - scr.position
		if e.pressed: finger = 0; p0 = p; pl = p; moved = 0.0; drag = ""; vel = 0.0; hit = _at(p); hy = page.get("y", 0.0); scr.queue_redraw()
		else: _lift(p)
	elif e is InputEventMouseMotion and finger >= 0:
		var p: Vector2 = e.position - pic.position - scr.position; var dv := p - pl; pl = p; moved += dv.length()
		if drag == "" and p.distance_to(p0) > 14.0: drag = "h" if absf(p.x - p0.x) > absf(p.y - p0.y) * 1.2 else "v"; hit = -1
		if kind > 0 and drag == "v" and page.k == "list" and p0.y < scr.size.y - 34 * k: page.y -= dv.y * (1.0 if page.y >= 0.0 and page.y <= _most() else .4); vel = lerpf(vel, -(e as InputEventMouseMotion).velocity.y, .5)
		elif kind > 0 and drag == "h" and page.k == "home": hx = clampf(hx - dv.x / scr.size.x, -.15, 1.15)
		scr.queue_redraw()
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: vel = 700.0 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -700.0
func _lift(p: Vector2) -> void:
	if finger < 0: return
	finger = -1; var d := p - p0; scr.queue_redraw(); var inside := Rect2(Vector2(-30, -30), scr.size + Vector2(60, 60)).has_point(p0)
	if kind == 0: _brick(p, d); return
	if moved < 16.0:
		if hit >= 0 and hit == _at(p): _press(hit)
		elif hit == -2: _tell(-1) # the arrow at the top
		elif not inside and page.k == "home": _tell(-1)
		elif not inside: _tell(-1)
		hit = -1; return
	hit = -1
	if p0.y > scr.size.y - 40 * k and d.y < -40.0: _homeward(); return # up from the bottom edge
	if drag == "h" and page.k == "home": hx = clampf(roundf(hx - signf(d.x) * .28 * float(absf(d.x) > 50.0)), 0, 1) if absf(d.x) > 50.0 else roundf(hx)
	elif drag == "h" and absf(d.x) > 90.0 and d.x > 0.0 and page.get("back", true): _tell(-1) # swiped back
func _homeward() -> void:
	if page.k == "home": _tell(-1)
	else: going = true; _tell(-1)
func _press(i: int) -> void:
	var its: Array = page.items; if i >= its.size(): return
	page.hsel = i
	if its[i].get("off", false): Au.play("no"); return
	page.sel = i; _tell(i)
func _at(p: Vector2) -> int: ## what is under the finger. -2 the back arrow
	for r in page.get("zones", []): if (r[0] as Rect2).has_point(p): return r[1]
	return -1

# ------------------------------------------------------------ drawing
func _paint() -> void:
	if page.is_empty(): return
	if kind == 0: _green(); return
	var s := scr.size; scr.draw_rect(Rect2(Vector2.ZERO, s), NIGHT); var e := _ez(slide)
	if slide < 1.0 and not prev.is_empty(): scr.draw_set_transform(Vector2(-s.x * (e if way > 0 else -e) * (.35 if way > 0 else 1.0), 0)); if way > 0: _page(prev, false)
	scr.draw_set_transform(Vector2(s.x * (1.0 - e) * (1.0 if way > 0 else -.35), 0) if slide < 1.0 else Vector2.ZERO); _page(page, true)
	if slide < 1.0 and way < 0 and not prev.is_empty(): scr.draw_set_transform(Vector2(s.x * e, 0)); _page(prev, false)
	scr.draw_set_transform(Vector2.ZERO); _bar(); _crease(); scr.draw_rect(Rect2(s.x * .5 - 62 * k, s.y - 12 * k, 124 * k, 5 * k), Color(1, 1, 1, .7)); _cracks()
	if lit < 1.0: scr.draw_rect(Rect2(Vector2.ZERO, s), Color(0, 0, 0, 1.0 - lit))
func _crease() -> void: # where it folds
	var s := scr.size
	if wide: for i in 7: scr.draw_rect(Rect2(s.x * .5 - (7 - i) * 2.0 * k, 0, (7 - i) * 4.0 * k, s.y), Color(1, 1, 1, .010) if i % 2 else Color(0, 0, 0, .030))
	elif int(G.s.phone) == 4: for i in 7: scr.draw_rect(Rect2(0, s.y * .5 - (7 - i) * 2.0 * k, s.x, (7 - i) * 4.0 * k), Color(1, 1, 1, .010) if i % 2 else Color(0, 0, 0, .035))
	if Bills.saver(): scr.draw_rect(Rect2(Vector2.ZERO, s), Color(0, 0, 0, .28))
func _txt(f: Font, p: Vector2, s: String, z: float, col := UI.PAPER, wd := -1.0, al := HORIZONTAL_ALIGNMENT_LEFT) -> void: scr.draw_string(f, p, s, al, wd, int(z * k), col)
func _tw(f: Font, s: String, z: float) -> float: return f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * k)).x
func _card(r: Rect2, col: Color, rad := 14.0, edge := Color.TRANSPARENT) -> void:
	var b := StyleBoxFlat.new(); b.bg_color = col; b.set_corner_radius_all(int(rad * k)); b.anti_aliasing = true; if edge.a > 0.0: b.border_color = edge; b.set_border_width_all(2)
	scr.draw_style_box(b, r)
func _bar() -> void: # time, signal, battery
	var s := scr.size; var h := G.h(); _txt(UI.F_BOLD, Vector2(26 * k, 29 * k), G.clock(), 18); _lens()
	for i in 4: scr.draw_rect(Rect2(s.x - (92 - i * 7) * k, (27 - 4 - i * 3.4) * k, 4.6 * k, (4 + i * 3.4) * k), UI.PAPER if i < 3 else Color(1, 1, 1, .3))
	var b := maxf(.04, Bills.bars()); var r := Rect2(s.x - 54 * k, 14 * k, 26 * k, 13 * k); scr.draw_rect(r, UI.PAPER, false, 1.6); scr.draw_rect(Rect2(r.end.x + 1, r.position.y + 4 * k, 2.4 * k, 5 * k), UI.PAPER); scr.draw_rect(Rect2(r.position + Vector2(2.6, 2.6), Vector2((r.size.x - 5.2) * b, r.size.y - 5.2)), UI.PAPER if b > .2 else UI.CORAL)
func _lens() -> void: # every make cuts the camera out of the glass its own way
	var s := scr.size; var c := Vector2(s.x * .5, 20 * k)
	match int(G.s.phone):
		1: scr.draw_colored_polygon(PackedVector2Array([Vector2(c.x - 26 * k, 0), Vector2(c.x + 26 * k, 0), Vector2(c.x + 15 * k, 9 * k), Vector2(c.x + 9 * k, 20 * k), Vector2(c.x, 24 * k), Vector2(c.x - 9 * k, 20 * k), Vector2(c.x - 15 * k, 9 * k)]), Color.BLACK); scr.draw_circle(Vector2(c.x, 13 * k), 4.5 * k, Color("16243a"), true, -1, true)
		2: scr.draw_rect(Rect2(0, 0, s.x, 5 * k), Color.BLACK); _card(Rect2(c - Vector2(42, 20) * k, Vector2(84, 22) * k), Color.BLACK, 6); scr.draw_circle(c + Vector2(-26, -9) * k, 5 * k, Color("26364a"), true, -1, true); _card(Rect2(c + Vector2(-10, -11) * k, Vector2(38, 4) * k), Color("2c3138"), 2)
		3: _card(Rect2(c - Vector2(46, 12) * k, Vector2(92, 25) * k), Color.BLACK, 13); scr.draw_circle(c + Vector2(32, 0) * k, 6 * k, Color("14263c"), true, -1, true); scr.draw_circle(c + Vector2(31, -1.5) * k, 2 * k, Color("4a7fa8"), true, -1, true)
		5: scr.draw_circle(Vector2(s.x * .75, 20 * k), 7 * k, Color.BLACK, true, -1, true)
		_: scr.draw_circle(c, 6 * k, Color.BLACK, true, -1, true)
func _wall(s: Vector2) -> void: # and comes with its own wallpaper
	var P: Array = Bills.phone()[6]; var hi := Color(P[1]).lightened(.22); var off := hx * 26.0
	match int(G.s.phone):
		2: # contour lines, like a walker's map
			for i in 9: var pts := PackedVector2Array(); for j in 41: var a := TAU * j / 40.0; var r := (60.0 + i * 46.0) * k * (1.0 + .16 * sin(a * 3.0 + i * .35) + .09 * sin(a * 5.0 - i * .5)); pts.append(Vector2(s.x * .66 - off, s.y * .60) + Vector2(cos(a), sin(a) * 1.25) * r); if j == 40: scr.draw_polyline(pts, Color(hi, .30 - i * .022), 2.0 * k, true)
		3: # rings of light coming up over the sea
			for i in 6: scr.draw_circle(Vector2(s.x * .5 - off, s.y * .74), (330.0 - i * 52.0) * k, Color(hi, .055 + i * .012), true, -1, true)
			scr.draw_rect(Rect2(0, s.y * .74, s.x, s.y * .26), Color(Color(P[2]), .82)); for i in 7: var ww := s.x * (.62 - i * .075); scr.draw_rect(Rect2(s.x * .5 - off - ww * .5, s.y * (.75 + i * .022), ww, 3.0 * k), Color(hi, .34 - i * .035))
		4: # petals
			var c := Vector2(s.x * .5 - off, s.y * .56); for i in 6: var a := i * TAU / 6.0 + .26; scr.draw_circle(c + Vector2(cos(a), sin(a)) * 104 * k, 108 * k, Color(hi, .09), true, -1, true); scr.draw_arc(c + Vector2(cos(a), sin(a)) * 104 * k, 108 * k, 0, TAU, 48, Color(hi, .16), 2.0 * k, true)
			scr.draw_circle(c, 40 * k, Color(hi, .16), true, -1, true)
		5: # long swells, right across both halves
			for i in 6:
				var pts := PackedVector2Array(); for j in 33: var x := s.x * j / 32.0; pts.append(Vector2(x, s.y * (.42 + i * .10) + sin(x / s.x * 5.2 + i * .9 + hx) * 46.0 * k))
				pts.append(s); pts.append(Vector2(0, s.y)); scr.draw_colored_polygon(pts, Color(Color(P[1]).lerp(Color(P[2]), i / 6.0), .30))
		_: for i in 4: var y := s.y * (.30 + i * .20) - off; scr.draw_colored_polygon(PackedVector2Array([Vector2(0, y + 150 * k), Vector2(s.x, y - 60 * k), Vector2(s.x, y - 60 * k + (22 + i * 16) * k), Vector2(0, y + (172 + i * 16) * k)]), Color(.36, .82, .95, .10 - i * .018))
func _page(q: Dictionary, front: bool) -> void:
	if q.k == "home": _home(q, front)
	else: _list(q, front)
const NEED := [["hp", "HEALTH", "ff6b72"], ["hunger", "HUNGER", "f0a24a"], ["energy", "ENERGY", "f3d55b"], ["hygiene", "HYGIENE", "63c9e8"], ["social", "SOCIAL", "b58cf0"], ["temp", "TEMPERATURE", "6fdc9a"]]
static func level(q: String) -> float: return clampf(Coat.now() / 100.0 if q == "temp" else (float(G.s[q]) if q in ["hp", "stam"] else float(G.s.needs[q])) / 100.0, 0.0, 1.0)
func _home(q: Dictionary, front: bool) -> void:
	var s := scr.size; var z := []; var x0 := -hx * s.x; var its: Array = q.items; var idx := {}; for i in its.size(): idx[its[i].t] = i
	# wallpaper: blues, cut on the slant
	scr.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(s.x, 0), s, Vector2(0, s.y)]), PackedColorArray((Bills.phone()[6] as Array).map(func(c): return Color(c))))
	_wall(s); var m := 20.0 * k
	# how you are, on a card at the very top. Tap it for the whole page
	var wd := Rect2(x0 + m, 46 * k, s.x - m * 2, 196 * k); var on_: bool = front and hit == idx.get("STATS", -9); _card(wd, Color(.03, .07, .13, .80 if not on_ else .95), 20, Color(.45, .85, .95, .35)); var d: Array = G.date()
	_txt(UI.F_TITLE, wd.position + Vector2(18, 50) * k, G.clock(), 42); _txt(UI.F_BOLD, wd.position + Vector2(18, 74) * k, "%s %d %s" % [d[2], d[0], d[1]], 16, SOFT); var a := G.gbp(G.s.cash); var b := "%s in the bank" % G.gbp(G.s.bank)
	_txt(UI.F_TITLE, Vector2(wd.end.x - 18 * k - _tw(UI.F_TITLE, a, 30), wd.position.y + 44 * k), a, 30, UI.ACID); _txt(UI.F_BOLD, Vector2(wd.end.x - 18 * k - _tw(UI.F_BOLD, b, 15), wd.position.y + 74 * k), b, 15, SOFT)
	for i in 6:
		var c := Vector2(wd.position.x + (18 + (i % 2) * (wd.size.x / k * .5 - 6)) * k, wd.position.y + (100 + (i / 2) * 31) * k); var v := level(NEED[i][0]); var bw := wd.size.x * .5 - 30 * k; var col := Color(NEED[i][2]); if NEED[i][0] == "temp": col = Coat.colour()
		elif v < .25: col = UI.CORAL
		_txt(UI.F_BOLD, c + Vector2(0, 9) * k, NEED[i][1], 13, SOFT); var n := "%d" % roundi(v * 100) if NEED[i][0] != "temp" else Coat.word().to_upper(); _txt(UI.F_BOLD, c + Vector2(bw - _tw(UI.F_BOLD, n, 13), 9 * k), n, 13); _card(Rect2(c + Vector2(0, 14) * k, Vector2(bw, 7 * k)), Color(1, 1, 1, .13), 4); if v > .02: _card(Rect2(c + Vector2(0, 14) * k, Vector2(maxf(7 * k, bw * v), 7 * k)), col, 4)
	if idx.has("STATS"): z.append([wd, idx.STATS])
	# apps
	var dock := s.y - 112 * k; var cols := 6 if wide else 4; var cell := (s.x - m * 2) / float(cols); var n := 0
	for it in its:
		if it.t in DOCK or it.t == "STATS": continue
		var c := Vector2(x0 + m + cell * (n % cols + .5), 300 * k + (n / cols) * 112 * k); n += 1; if c.y > dock - 60 * k: break
		_icon(it, c, front, idx[it.t]); z.append([Rect2(c - Vector2(cell * .5, 44 * k), Vector2(cell, 104 * k)), idx[it.t]])
	# today: the other page
	_today(Vector2(x0 + s.x, 0), s)
	_card(Rect2(m * .6, dock, s.x - m * 1.2, 92 * k), Color(1, 1, 1, .12), 26)
	cell = (s.x - m * 2) / 4.0
	for i in 4: if idx.has(DOCK[i]): var c := Vector2(m + cell * (i + .5), dock + 46 * k); _icon(its[idx[DOCK[i]]], c, front, idx[DOCK[i]], false); z.push_front([Rect2(c - Vector2(cell * .5, 46 * k), Vector2(cell, 92 * k)), idx[DOCK[i]]])
	for i in 2: scr.draw_circle(Vector2(s.x * .5 + (i - .5) * 16 * k, dock - 14 * k), 4.0 * k, Color(1, 1, 1, .95 if roundi(hx) == i else .35), true, -1, true)
	q.zones = z
func _icon(it: Dictionary, c: Vector2, front: bool, i: int, label := true) -> void:
	var A: Array = APP.get(it.t, ["list", "56657a"]); var rd: float = [18.0, 18.0, 8.0, 20.0, 34.0, 24.0][int(G.s.phone)]; var r := 34.0 * k * (.92 if front and hit == i else 1.0); var col := Color(A[1]); _card(Rect2(c - Vector2(r, r - 3 * k), Vector2(r, r) * 2.0), col.darkened(.45), rd); _card(Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), col, rd)
	if rd < 30.0: var q := clampf(1.0 - rd / 34.0 * .52, .3, .9); scr.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * q, -r), c + Vector2(r * .5, -r), c + Vector2(-r, r * .5), c + Vector2(-r, -r * q)]), Color(1, 1, 1, .13))
	else: scr.draw_arc(c, r * .86, PI * 1.05, PI * 1.75, 18, Color(1, 1, 1, .22), 2.5 * k, true)
	Icons.put(scr, A[0], c, r * .66, Color.WHITE)
	if it.get("dot", 0) > 0: scr.draw_circle(c + Vector2(r * .82, -r * .82), 12 * k, UI.CORAL, true, -1, true); _txt(UI.F_BOLD, c + Vector2(r * .82 - 5 * k, -r * .82 + 6 * k), str(it.dot), 15)
	if label: var nm: String = (it.t as String).capitalize(); _txt(UI.F_BOLD, c + Vector2(-_tw(UI.F_BOLD, nm, 14) * .5, r + 20 * k), nm, 14)
func _today(o: Vector2, s: Vector2) -> void: # what is coming up
	var m := 20.0 * k; var y := 58.0 * k; _txt(UI.F_TITLE, o + Vector2(m, y + 26 * k), "TODAY", 32); y += 48 * k
	for q in Phone.today():
		var ln := UI.F_BODY.get_multiline_string_size(q[2], HORIZONTAL_ALIGNMENT_LEFT, s.x - m * 2 - 78 * k, int(17 * k)).y; var h := maxf(72 * k, ln + 46 * k); if y + h > s.y - 140 * k: break
		_card(Rect2(o + Vector2(m, y), Vector2(s.x - m * 2, h)), Color(.03, .07, .13, .78), 16); var c := o + Vector2(m + 34 * k, y + 36 * k); scr.draw_circle(c, 21 * k, Color(APP.get(q[0], ["", "2f9fb4"])[1]), true, -1, true); Icons.put(scr, APP.get(q[0], ["today"])[0], c, 13 * k)
		_txt(UI.F_BOLD, o + Vector2(m + 66 * k, y + 27 * k), q[1], 17); scr.draw_multiline_string(UI.F_BODY, o + Vector2(m + 66 * k, y + 48 * k), q[2], HORIZONTAL_ALIGNMENT_LEFT, s.x - m * 2 - 78 * k, int(17 * k), 4, SOFT); y += h + 10 * k
func _list(q: Dictionary, front: bool) -> void:
	var s := scr.size; var o: Dictionary = q.o; var m := 18.0 * k; var y: float = -q.y; var z := []; var face: bool = not (q.get("face", {}) as Dictionary).is_empty(); var tw := s.x - m * 2 - (150 * k if face else 0.0)
	scr.draw_rect(Rect2(Vector2.ZERO, s), NIGHT); scr.draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(s.x, 0), Vector2(s.x, (190 if face else 96) * k + y), Vector2(0, (250 if face else 132) * k + y)]) if (190 if face else 96) * k + y > 2.0 else PackedVector2Array([Vector2.ZERO, Vector2(1, 0), Vector2(0, 1)]), Color("17456e"))
	y += 52 * k; var ti: String = q.title; var ts := 30.0; while ts > 18.0 and UI.F_TITLE.get_multiline_string_size(ti.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, tw, int(ts * k)).y > ts * k * 2.7: ts -= 2.0
	if q.get("back", true): scr.draw_polyline(PackedVector2Array([Vector2(m + 13 * k, y + 2 * k), Vector2(m + 3 * k, y + 12 * k), Vector2(m + 13 * k, y + 22 * k)]), UI.ACID, 4 * k, true); _txt(UI.F_BOLD, Vector2(m + 24 * k, y + 19 * k), "BACK", 18, UI.ACID); y += 36 * k; z.append([Rect2(0, 30 * k - q.y, 150 * k, 58 * k), -2])
	var th := UI.F_TITLE.get_multiline_string_size(ti.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, tw, int(ts * k)).y; scr.draw_multiline_string(UI.F_TITLE, Vector2(m, y + ts * k * .86), ti.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, tw, int(ts * k), 3, UI.PAPER); y += th + 4 * k
	for tx in [o.get("sub", "")]: if tx is String and tx != "": var h := UI.F_BODY.get_multiline_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, tw, int(17 * k)).y; scr.draw_multiline_string(UI.F_BODY, Vector2(m, y + 16 * k), tx, HORIZONTAL_ALIGNMENT_LEFT, tw, int(17 * k), 6, Color("c4d8e6")); y += h + 6 * k
	if face: y = maxf(y, 232 * k - q.y)
	y += 10 * k
	if str(o.get("info", "")) != "": var tx: String = o.info; var h := UI.F_BODY.get_multiline_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, s.x - m * 2 - 32 * k, int(19 * k)).y; _card(Rect2(m, y, s.x - m * 2, h + 28 * k), CARD, 14); scr.draw_multiline_string(UI.F_BODY, Vector2(m + 16 * k, y + 14 * k + 16 * k), tx, HORIZONTAL_ALIGNMENT_LEFT, s.x - m * 2 - 32 * k, int(19 * k), -1, UI.PAPER); y += h + 40 * k
	for i in q.items.size():
		var it: Dictionary = q.items[i]; var r_: String = str(it.get("right", "")); var rw := _tw(UI.F_BOLD, r_, 18) if r_ != "" else 0.0; var fx: float = 58 * k if it.has("face") else 0.0; var lw := s.x - m * 2 - 34 * k - fx - (rw + 14 * k if rw > 0 else 0.0) - (26 * k if it.get("tick", false) else 0.0)
		var t1 := UI.F_BOLD.get_multiline_string_size(it.get("t", ""), HORIZONTAL_ALIGNMENT_LEFT, lw, int(19 * k)).y; var su := str(it.get("sub", "")); var t2 := UI.F_BODY.get_multiline_string_size(su, HORIZONTAL_ALIGNMENT_LEFT, s.x - m * 2 - 34 * k - fx, int(16 * k)).y if su != "" else 0.0; var bar: float = it.get("bar", -1.0); var h := maxf(68 * k if fx > 0.0 else 52 * k, t1 + t2 + 26 * k + (13 * k if bar >= 0 else 0.0))
		if y + h > 0.0 and y < s.y:
			var off: bool = it.get("off", false); var al := .45 if off else 1.0; var dn: bool = front and hit == i and not off; _card(Rect2(m, y, s.x - m * 2, h), (EDGE if dn else CARD) if not off else Color(CARD, .6), 13); var ac: Color = it.get("hot", o.get("hue", UI.ACID)) if bar >= 0 or not it.has("col") else it.col; _card(Rect2(m, y + 10 * k, 4 * k, h - 20 * k), Color(ac.lerp(UI.ACID, .25), al), 2)
			if fx > 0.0: Faces.disc(scr, Vector2(m + 39 * k, y + h * .5 - (4 * k if bar >= 0 else 0.0)), 23 * k, it.face, it.get("t", ""), ac.lerp(UI.ACID, .25), al)
			var ty := y + (h - t1 - t2 - (13 * k if bar >= 0 else 0.0)) * .5; scr.draw_multiline_string(UI.F_BOLD, Vector2(m + 17 * k + fx, ty + 16 * k), it.get("t", ""), HORIZONTAL_ALIGNMENT_LEFT, lw, int(19 * k), 3, Color(UI.PAPER, al))
			if su != "": scr.draw_multiline_string(UI.F_BODY, Vector2(m + 17 * k + fx, ty + t1 + 14 * k), su, HORIZONTAL_ALIGNMENT_LEFT, s.x - m * 2 - 34 * k - fx, int(16 * k), 5, Color(SOFT, al))
			if rw > 0: _txt(UI.F_BOLD, Vector2(s.x - m - 15 * k - rw - (26 * k if it.get("tick", false) else 0.0), ty + 17 * k), r_, 18, Color(UI.ACID, al))
			if it.get("tick", false): var c := Vector2(s.x - m - 22 * k, ty + 11 * k); scr.draw_polyline(PackedVector2Array([c + Vector2(-8, 0) * k, c + Vector2(-2, 6) * k, c + Vector2(8, -7) * k]), Color("7fe0a0", al), 3.4 * k, true)
			if bar >= 0: var br := Rect2(m + 17 * k, y + h - 17 * k, s.x - m * 2 - 34 * k, 6 * k); _card(br, Color(1, 1, 1, .12), 3); if bar > .02: _card(Rect2(br.position, Vector2(maxf(6 * k, br.size.x * minf(bar, 1.0)), br.size.y)), Color(ac.lightened(.15), al), 3)
			z.append([Rect2(m, y, s.x - m * 2, h), i])
		y += h + 8 * k
	q.h = y + q.y; q.zones = z
func _cracks() -> void: # where it hit the pavement
	var n: int = G.s.get("crack", 0); if n <= 0: return
	var r := RandomNumberGenerator.new(); r.seed = 7 + int(G.s.get("crack_at", 0)); var s := scr.size
	for c in mini(n, 3):
		var o := Vector2(s.x * (.80 if (c + r.seed) % 2 == 0 else .16), s.y * [.24, .74, .48][c]) + Vector2(r.randf_range(-30, 30), r.randf_range(-30, 30)); var rays := []; var m := 9 + n * 2
		for i in m:
			var a := TAU * (i + r.randf_range(-.3, .3)) / m; var p := o; var L := r.randf_range(90, 300) * k * (1.0 + .25 * n); var pts := PackedVector2Array([p]); while L > 0.0: var st := r.randf_range(20, 52) * k; a += r.randf_range(-.26, .26); p += Vector2.from_angle(a) * st; L -= st; pts.append(p)
			rays.append(pts); scr.draw_polyline(pts, Color(0, 0, 0, .55), 2.6 * k, true); scr.draw_polyline(PackedVector2Array(Array(pts).map(func(v): return v + Vector2(1, 1))), Color(.86, .95, 1, .62), 1.2 * k, true)
		for ring in 2: for i in m: var a: PackedVector2Array = rays[i]; var b: PackedVector2Array = rays[(i + 1) % m]; if r.randf() < .72 and a.size() > ring + 1 and b.size() > ring + 1: scr.draw_line(a[ring + 1], b[ring + 1], Color(.86, .95, 1, .50), 1.1 * k, true)
		scr.draw_circle(o, 5 * k, Color(.9, .97, 1, .6), true, -1, true)

# ------------------------------------------------------------ the brick
func _dot() -> float: return scr.size.x / 120.0
func _g(x: float, y: float, s: String, col := DARK) -> void: Lcd.put(scr, Vector2(x, y) * _dot(), s, _dot(), col)
func _b(x: float, y: float, a: float, b: float, col := DARK) -> void: var d := _dot(); scr.draw_rect(Rect2(Vector2(x, y) * d, Vector2(a, b) * d), col)
func _green() -> void:
	var s := scr.size; var d := _dot(); var rows := int(s.y / d); scr.draw_rect(Rect2(Vector2.ZERO, s), GREEN); var h := G.h(); var z := []
	if page.k != "worm": for i in 3: _b(2 + i * 3, 7 - i * 2, 2, 1 + i * 2)
	var clock := G.clock(); if page.k != "worm": _g(60 - clock.length() * 3, 1, clock)
	_b(105, 1, 12, 7); _b(106, 2, 10, 5, GREEN); _b(117, 3, 1, 3); var bt := ceilf(Bills.bars() * 4.0); for i in int(bt): _b(107 + i * 2.25, 3, 1.5, 3)
	_b(0, 9, 120, 1)
	if page.k == "worm": _worm(); _b(0, rows - 9.0, 120, 9.5); _g(95, rows - 8.0, "BACK", GREEN); page.zones = [[Rect2(s.x * .55, s.y - 12 * d, s.x * .45, 12 * d), -2]]; return
	var y := 12.0; var foot := rows - 9.0; var its: Array = page.items; var sel: int = page.sel; var info: PackedStringArray = []
	if page.k == "home":
		var dt: Array = G.date(); _g(2, y, "%s %d %s" % [(dt[2] as String).substr(0, 3), dt[0], (dt[1] as String).substr(0, 3)]); var c := G.gbp(G.s.cash); _g(119 - c.length() * 6, y, c); y += 10
	else:
		_b(0, 10, 120, 9); var ti := Lcd.fit(page.title, 19); _g(60 - ti.length() * 3, 11, ti, GREEN); y = 21; var a := str(page.o.get("info", "")); if a == "": a = ""
		if a != "":
			var l := Lcd.wrap(a, 20); var room := maxi(2, int((foot - y - its.size() * 9 - 3) / 8.0)); var from := clampi(int(page.get("ty", 0)), 0, maxi(0, l.size() - room)); page.ty = from; page.tmax = maxi(0, l.size() - room)
			for i in mini(room, l.size() - from): _g(1, y, l[from + i]); y += 8
			if from < page.tmax: _g(113, y - 8, "~")
			y += 2
	var it: Dictionary = its[sel] if sel < its.size() else {}; var su := str(it.get("sub", "")); var need := Lcd.wrap(su, 20) if su != "" else PackedStringArray(); var sh := mini(need.size(), 3) * 8.0 + (3.0 if su != "" else 0.0); var room := maxi(1, int((foot - y - _under(its)) / 9.0)); var top := clampi(sel - room / 2, 0, maxi(0, its.size() - room))
	for i in range(top, mini(top + room, its.size())):
		var q: Dictionary = its[i]; var hot := i == sel; var fg := GREEN if hot else DARK; if hot: _b(0, y - 1, 120 if its.size() <= room else 116, 9)
		var r_ := str(q.get("right", "")); if q.get("tick", false): r_ += "*"
		var nm: String = q.get("t", ""); var bar: float = q.get("bar", -1.0); var maxn := 19 - (r_.length() + 1 if r_ != "" else 0); if bar >= 0: maxn = mini(maxn, 9); r_ = ""
		if q.get("off", false): nm = "(" + Lcd.fit(nm, maxn - 2) + ")"
		_g(2, y, _slip(nm, maxn) if hot else Lcd.fit(nm, maxn), fg); if r_ != "": _g((119 if its.size() <= room else 115) - r_.length() * 6, y, r_, fg)
		if bar >= 0: for b in 10: _b(60 + b * 5.4, y + (0.0 if b < roundi(bar * 10) else 5.0), 4.2, 7.0 if b < roundi(bar * 10) else 2.0, fg)
		z.append([Rect2(0, (y - 1) * d, s.x, 9 * d), i]); y += 9
	if its.size() > room: _b(118, 21 if page.k != "home" else 22, 1, room * 9.0); var bh := maxf(5.0, room * 9.0 * room / its.size()); _b(117, (21 if page.k != "home" else 22) + (room * 9.0 - bh) * top / maxf(1.0, its.size() - room), 3, bh)
	if su != "": var sy := foot - sh; _b(0, sy, 120, 1); var from := int(t / 2.2) % maxi(1, need.size() - 2) if need.size() > 3 else 0; for i in mini(3, need.size() - from): _g(1, sy + 2 + i * 8, need[from + i])
	_b(0, foot, 120, 9.5); _g(2, foot + 1, "SELECT", GREEN); var bk := "BACK" if page.k != "home" else "PUT AWAY"; if page.get("back", true): _g(119 - bk.length() * 6, foot + 1, bk, GREEN)
	z.append([Rect2(0, (foot - 1) * d, s.x * .45, 12 * d), -3]); z.append([Rect2(s.x * .55, (foot - 1) * d, s.x * .45, 12 * d), -2]); page.zones = z
	for x in range(0, 121): scr.draw_rect(Rect2(x * d - .5, 0, 1, s.y), Color(GREEN2, .35)) # you can see the dots
	for yy in range(0, rows + 1): scr.draw_rect(Rect2(0, yy * d - .5, s.x, 1), Color(GREEN2, .35))
	scr.draw_rect(Rect2(0, 0, s.x, 4), Color(0, 0, 0, .22)); scr.draw_rect(Rect2(0, 0, 4, s.y), Color(0, 0, 0, .16))
	if lit < 1.0: scr.draw_rect(Rect2(Vector2.ZERO, s), Color(DARK, 1.0 - lit))
func _under(its: Array) -> float: # the tallest description any of these has
	if page.has("und"): return page.und
	var n := 0; for q in its: if str(q.get("sub", "")) != "": n = maxi(n, mini(3, Lcd.wrap(str(q.sub), 20).size()))
	page.und = n * 8.0 + (3.0 if n > 0 else 0.0); return page.und
func _slip(s: String, n: int) -> String: # a long line creeps along while it is chosen
	if s.length() <= n: return s
	var i := int(fmod(t * 3.0, s.length() - n + 6)); return s.substr(clampi(i - 2, 0, s.length() - n), n)
func _spots() -> Dictionary: ## where the real buttons are, in the picture
	var c := scr.position + Vector2(scr.size.x * .5, .0154 * S); var P := func(x: float, y: float) -> Vector2: return c + Vector2(x, .0220 - y) * S
	return {ok = [P.call(0.0, -.0052), Vector2(.0088, .0036) * S], up = [P.call(-.0148, -.0052), Vector2(.0046, .0042) * S], down = [P.call(.0148, -.0052), Vector2(.0046, .0042) * S], keys = P}
func _keys() -> void: # what is printed on them
	if kind != 0 or scr == null: return
	var q := _spots()
	for n in key_t: if q.has(n): var hs: Vector2 = q[n][1]; var sb := StyleBoxFlat.new(); sb.bg_color = Color(0, 0, 0, .25); sb.set_corner_radius_all(int(hs.y * .8)); pic.draw_style_box(sb, Rect2(q[n][0] - hs, hs * 2.0))
func _brick(p: Vector2, d: Vector2) -> void:
	if page.k == "worm":
		var v := d; if d.length() < 24.0: var c := Vector2(pic.size.x * .5, _spots().keys.call(0.0, -.0152 - .0096).y); v = p + scr.position - c; if _at(p) == -2: page.quit = true; return
		page.turn = (Vector2i(int(signf(v.x)), 0) if absf(v.x) > absf(v.y) else Vector2i(0, int(signf(v.y)))); return
	var its: Array = page.items; var n := maxi(1, its.size())
	if d.length() > 40.0 and absf(d.y) > absf(d.x): _move(-int(signf(d.y)) * maxi(1, int(absf(d.y) / 90.0))); return # a flick scrolls
	if d.length() > 90.0 and d.x > 0.0: _tell(-1); return
	var q := _spots(); var at := p + scr.position
	for e in ["ok", "up", "down"]:
		if not Rect2(q[e][0] - q[e][1] * 1.25, q[e][1] * 2.5).has_point(at): continue
		key_t[e] = .14; Au.play("beep", 1.6 if e == "ok" else 1.9, -14)
		if e == "ok": _press(page.sel)
		else: _move(-1 if e == "up" else 1)
		return
	match _at(p):
		-3: _press(page.sel)
		-2: if page.get("back", true): _tell(-1)
		-1: if not Rect2(pic.size.x * .5 - .0245 * S, 0, .049 * S, pic.size.y).has_point(at): _tell(-1) # beside the phone: put it away, or go back
		var i:
			if i == page.sel or n == 1: _press(i)
			else: page.sel = i; Au.play("tick", 1.4, -8)
func _move(v: int) -> void:
	if int(page.get("tmax", 0)) > 0 and (v > 0 and int(page.ty) < int(page.tmax) or v < 0 and int(page.ty) > 0): page.ty = int(page.ty) + v; Au.play("tick", 1.4, -8); return
	page.sel = posmod(page.sel + v, maxi(1, page.items.size())); page.hsel = page.sel; Au.play("tick", 1.4, -8); scr.queue_redraw()
## The game that came with it. Drag, or use the number keys: 2 up, 8 down, 4 left, 6 right
func worm() -> void:
	_go({k = "worm", items = [], sel = 0, title = "Worm"}, 1); var c := Vector2i(28, 19); var body := [Vector2i(8, 8), Vector2i(7, 8), Vector2i(6, 8)]; var dir := Vector2i.RIGHT; var food := Vector2i(16, 9); var pts := 0; var acc := 0.0; page.w = {b = body, f = food, n = 0, c = c}; page.turn = dir; var alive := true; hands = false; page.quit = false
	while alive and not page.get("quit", false) and is_inside_tree():
		await get_tree().process_frame; acc += get_process_delta_time(); if acc < maxf(.085, .20 - pts * .004): continue
		acc = 0.0; var want: Vector2i = page.turn; if want + dir != Vector2i.ZERO: dir = want
		var h: Vector2i = body[0] + dir; if h.x < 0 or h.y < 0 or h.x >= c.x or h.y >= c.y or h in body.slice(0, -1): alive = false; Au.play("no", .8, -6); break
		body.push_front(h)
		if h == food:
			pts += 1; Au.play("beep", 1.4 + pts * .02, -12); food = Vector2i(randi() % c.x, randi() % c.y); while food in body: food = Vector2i(randi() % c.x, randi() % c.y)
		else: body.pop_back()
		page.w = {b = body, f = food, n = pts, c = c}; scr.queue_redraw()
	var best: int = G.s.flags.get("worm", 0); G.s.flags.worm = maxi(best, pts); trail.append("Worm"); going = false; if not page.get("quit", false): await UI.menu("Game over", [{t = "OK"}], {info = "You ate %d.%s" % [pts, " Your best yet!" if pts > best else " Best: %d" % maxi(best, pts)]})
func _worm() -> void:
	var q: Dictionary = page.w; var x0 := 4.0; var y0 := 13.0; _b(x0 - 2, y0 - 2, 115, 1); _b(x0 - 2, y0 + 76, 115, 1); _b(x0 - 2, y0 - 2, 1, 79); _b(x0 + 113, y0 - 2, 1, 79)
	for b in q.b: _b(x0 + b.x * 4, y0 + b.y * 4, 3.4, 3.4)
	_b(x0 + q.f.x * 4 + 1, y0 + q.f.y * 4, 1.6, 3.6); _b(x0 + q.f.x * 4, y0 + q.f.y * 4 + 1, 3.6, 1.6); _g(2, 1, "%04d" % int(q.n))
