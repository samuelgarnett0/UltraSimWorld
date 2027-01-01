extends Node
## Interface toolkit: slanted slabs, cut-out lettering, dialogue, menus, splashes and wipes. All await-able.

const F_TITLE := preload("res://assets/fonts/title.tres")
const F_BODY := preload("res://assets/fonts/body.tres")
const F_BOLD := preload("res://assets/fonts/bold.tres")
const F_HAND := preload("res://assets/fonts/hand.tres")
const NAVY := Color("0e1824"); const INK := Color("040506"); const CORAL := Color("d9535b"); const ACID := Color("5cc4d1"); const TEAL := Color("3f93bd"); const PAPER := Color("f6f9fb"); const MUTE := Color("8797a6"); const BLUE := Color("2d7fa6"); const DEEP := Color("173247")
## Pad ring colours, in order: A, X, Y, B.
const RING := [Color("7fc561"), Color("4a97e0"), Color("e0ae48"), Color("d0484f")]

var hud: CanvasLayer; var menus: CanvasLayer; var fx: CanvasLayer; var toasts: CanvasLayer
var pad: Pad
var toast_box: VBoxContainer
var joy: Gamepad
var depth := 0           # open menus; the pad sleeps while > 0
var wipe: Wipe
var auto := []           # scripted answers for automated tests

var xp: XpBar
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hud = _layer(5); menus = _layer(10); toasts = _layer(15); fx = _layer(20)
	pad = Pad.new(); pad.set_anchors_preset(Control.PRESET_FULL_RECT); hud.add_child(pad); hud.visible = false
	joy = Gamepad.new(); joy.set_anchors_preset(Control.PRESET_FULL_RECT); fx.add_child(joy)
	toast_box = VBoxContainer.new(); toasts.add_child(toast_box); toast_box.set_anchors_preset(Control.PRESET_CENTER_TOP); toast_box.position = Vector2(0, 86); toast_box.add_theme_constant_override("separation", 6); toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wipe = Wipe.new(); wipe.set_anchors_preset(Control.PRESET_FULL_RECT); wipe.mouse_filter = Control.MOUSE_FILTER_IGNORE; fx.add_child(wipe)
	xp = XpBar.new(); xp.set_anchors_preset(Control.PRESET_FULL_RECT); toasts.add_child(xp)
	G.toast.connect(news); G.xp_gain.connect(_xp)

func _layer(n: int) -> CanvasLayer: var l := CanvasLayer.new(); l.layer = n; add_child(l); return l
func size() -> Vector2: return get_viewport().get_visible_rect().size
func margin() -> float:
	if OS.get_name() != "Android": return 28.0
	var sa := DisplayServer.get_display_safe_area(); var ws := DisplayServer.window_get_size(); var k := size().x / maxf(1, ws.x)
	return clampf(maxf(sa.position.x, ws.x - sa.end.x) * k + 14.0, 28.0, 90.0)

# ------------------------------------------------------------ drawing kit
static func slab(ci: CanvasItem, r: Rect2, col: Color, skew := 14.0, shadow := Color(0, 0, 0, 0), off := Vector2(6, 6)) -> void:
	if r.size.y < 1.0 or r.size.x <= skew + 1.0: return # nothing to see yet
	skew = minf(skew, r.size.y * .42); var p := PackedVector2Array([r.position + Vector2(skew, 0), Vector2(r.end.x, r.position.y), r.end - Vector2(skew, 0), Vector2(r.position.x, r.end.y)])
	if shadow.a > 0:
		var q := PackedVector2Array(); for v in p: q.append(v + off * .7)
		ci.draw_colored_polygon(q, shadow)
	ci.draw_colored_polygon(p, col); p.append(p[0]); ci.draw_polyline(p, col, 1.0, true)

## A black bar growing out of the screen's edge, cut on the slant, with an optional cyan edge.
static func bar(ci: CanvasItem, r: Rect2, col := Color(0, 0, 0, .97), side := 1, edge := Color(0, 0, 0, 0), cut := .30) -> void:
	var k := r.size.y * cut; var p: PackedVector2Array; if r.size.x < k + 2.0 or r.size.y < 1.0: return # still sliding in
	if side > 0: p = PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), Vector2(r.end.x - k, r.end.y), Vector2(r.position.x, r.end.y)])
	else: p = PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x + k, r.end.y)])
	if edge.a > 0:
		var e := 4.0; var q: PackedVector2Array
		if side > 0: q = PackedVector2Array([Vector2(r.position.x, r.end.y), Vector2(r.end.x - k, r.end.y), Vector2(r.end.x, r.position.y + 1), Vector2(r.end.x + e, r.position.y + 1), Vector2(r.end.x - k + e, r.end.y + e), Vector2(r.position.x, r.end.y + e)])
		else: q = PackedVector2Array([Vector2(r.end.x, r.end.y), Vector2(r.position.x + k, r.end.y), Vector2(r.position.x, r.position.y + 1), Vector2(r.position.x - e, r.position.y + 1), Vector2(r.position.x + k - e, r.end.y + e), Vector2(r.end.x, r.end.y + e)])
		ci.draw_colored_polygon(q, edge); q.append(q[0]); ci.draw_polyline(q, edge, 1.0, true)
	ci.draw_colored_polygon(p, col); p.append(p[0]); ci.draw_polyline(p, col, 1.0, true)

## Big lettering: each character slides up into place, one after another.
static func ransom(ci: CanvasItem, text: String, pos: Vector2, sz: int, _seed := 3, cols := [PAPER, NAVY, ACID], t := 1.0) -> float:
	var x := pos.x
	for i in text.length():
		var ch := text[i]; var w := F_TITLE.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x; var k := clampf(t * (text.length() + 5) * .8 - i * .8, 0, 1) if t < 1.0 else 1.0; k = 1.0 - pow(1.0 - k, 3)
		if k > .01 and ch != " ": ci.draw_string(F_TITLE, Vector2(x, pos.y + (1.0 - k) * sz * .5), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, Color(cols[0], k))
		x += w
	return x - pos.x

static func dots(ci: CanvasItem, r: Rect2, col: Color, step := 14.0, grow := 1) -> void:
	var y := r.position.y; var row := 0
	while y < r.end.y:
		var k := (y - r.position.y) / r.size.y; if grow < 0: k = 1.0 - k
		var x := r.position.x + (step * .5 if row % 2 else 0.0); var rad := step * .46 * k
		if rad > .8:
			while x < r.end.x: ci.draw_circle(Vector2(x, y), rad, col); x += step
		y += step * .86; row += 1

static func star(ci: CanvasItem, c: Vector2, r: float, col: Color, rot := 0.0, n := 5, inner := .45) -> void:
	if r < .5: return
	var p := PackedVector2Array()
	for i in n * 2: var a := rot - PI / 2 + PI * i / n; p.append(c + Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * inner))
	ci.draw_colored_polygon(p, col)

static func label(t: String, f: Font, sz: int, col: Color, wrap := false) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", sz); l.add_theme_color_override("font_color", col); l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

# ------------------------------------------------------------ widgets
class Btn extends Button:
	var t := ""; var sub := ""; var right := ""; var col := UI.PAPER; var fg := UI.NAVY; var off := false; var big := 30; var hot := UI.ACID; var k := 0.0; var idx := 0; var bar := -1.0; var face := {}; var tick := false
	var poor := false # the price in red: he hasn't got it
	var lit := false # the one being looked at
	var two := false # a long line may run onto a second
	func _init(tt := "", s := "", r := "") -> void:
		t = tt; sub = s; right = r; flat = true; focus_mode = Control.FOCUS_NONE
		for n in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]: add_theme_stylebox_override(n, StyleBoxEmpty.new())
		custom_minimum_size = Vector2(120, 70 if s != "" else 54)
	func _ready() -> void: button_down.connect(func(): Au.play("tick")); set_process(true)
	func _process(d: float) -> void:
		var w := 1.0 if button_pressed or (is_hovered() and not DisplayServer.is_touchscreen_available()) else 0.0
		if absf(k - w) > .01: k = lerpf(k, w, 1.0 - exp(-d * 22)); queue_redraw()
	func _draw() -> void:
		var r := Rect2(Vector2(2 + k * 10, 3), size - Vector2(18, 10)); var ac := UI.ACID if col == UI.PAPER else col; var strong := col != UI.PAPER and sub == "" and right == ""; var bg := Color(0, 0, 0, .90).lerp(ac, k)
		if lit and not off: bg = Color(UI.BLUE.darkened(.18), .98).lerp(ac, k)
		var f := UI.PAPER.lerp(UI.INK, k if ac.get_luminance() > .2 else 0.0)
		if off: bg = Color(.07, .09, .12, .80); f = UI.MUTE; ac = Color(UI.MUTE, .5)
		UI.bar(self, r, bg, 1, Color(ac, 1.0 if strong or lit or k > .05 else .0), .26); draw_rect(Rect2(r.position, Vector2(5, r.size.y)), ac if k < .5 else UI.INK)
		var ix := 22.0 if not tick or not face.is_empty() else 46.0
		if not face.is_empty(): ix = 84.0; Faces.disc(self, Vector2(r.position.x + 44, r.get_center().y), 27.0, face, t, hot if hot is Color else UI.ACID, 1.0 if not off else .5); if Faces.of(face) == null: queue_redraw()
		if bar >= 0.0: draw_rect(Rect2(r.position + Vector2(5, r.size.y - 5), Vector2((r.size.x - 20) * clampf(bar, .02, 1), 5)), ac if k < .5 else UI.INK)
		var fs := mini(big, 27); var room := r.size.x - 22 - ix; var rw := UI.F_TITLE.get_string_size(right, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x if right != "" else 0.0
		while fs > 13 and UI.F_TITLE.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room - rw - 8: fs -= 1
		var y := r.position.y + (r.size.y * .5 + fs * .36 if sub == "" else 7 + fs * .92)
		if two and fs < 19: draw_multiline_string(UI.F_BOLD, Vector2(r.position.x + ix, r.position.y + 20), t, HORIZONTAL_ALIGNMENT_LEFT, room, 17, 2, f)
		else: draw_string(UI.F_TITLE, Vector2(r.position.x + ix, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, f)
		if sub != "":
			var ss := 17
			while ss > 11 and UI.F_BODY.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, ss).x > room: ss -= 1
			draw_string(UI.F_BODY, Vector2(r.position.x + ix, r.end.y - 11), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, ss, Color(f, .80))
		if right != "": draw_string(UI.F_TITLE, Vector2(r.end.x - rw - 24, r.position.y + (r.size.y * .5 + 8 if sub == "" else 31)), right, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, (UI.CORAL if poor else (UI.ACID if col == UI.PAPER else col).lerp(UI.INK, k)) if not off else UI.MUTE)
		if tick: var c := Vector2(r.position.x + (26.0 if face.is_empty() else 66.0), r.position.y + (r.size.y * .5 if face.is_empty() else 12.0)); draw_circle(c, 9, UI.ACID, true, -1, true); draw_polyline(PackedVector2Array([c + Vector2(-4, 0), c + Vector2(-1, 4), c + Vector2(5, -4)]), UI.INK, 2.5, true)

class Backdrop extends Control:
	var hue := UI.BLUE; var t := 0.0; var title := ""; var sub := ""; var dim := .0; var plain := false
	var after := Pace.me != null and Pace.me.covered # opened straight from another menu: the town is already out of sight
	func solid() -> bool: return after or t > .55 # nothing behind shows through, so the town need not be drawn
	func _process(d: float) -> void: t += d; queue_redraw()
	func _draw() -> void:
		var s := size; var e := 1.0 - pow(1.0 - clampf(t * 3.2, 0, 1), 3); var hu := hue if hue != UI.PAPER else UI.BLUE
		draw_rect(Rect2(Vector2.ZERO, s), Color(UI.NAVY, 1.0 if plain or after else lerpf(.90, 1.0, smoothstep(.10, .45, t))))
		var a0 := s.x * (1.25 - .67 * e); var a1 := s.x * (1.05 - .67 * e)
		draw_polygon(PackedVector2Array([Vector2(a0, 0), Vector2(s.x, 0), Vector2(s.x, s.y), Vector2(a1, s.y)]), PackedColorArray([hu.darkened(.20), hu.darkened(.05), hu.darkened(.55), hu.darkened(.62)]))
		draw_colored_polygon(PackedVector2Array([Vector2(a0 - 7, 0), Vector2(a0, 0), Vector2(a1, s.y), Vector2(a1 - 7, s.y)]), UI.ACID); draw_colored_polygon(PackedVector2Array([Vector2(a0 - 26, 0), Vector2(a0 - 23, 0), Vector2(a1 - 23, s.y), Vector2(a1 - 26, s.y)]), Color(UI.ACID, .45))
		for i in 4: var q := s.x * (.70 + i * .085) + fmod(t * 9.0, 40.0); draw_colored_polygon(PackedVector2Array([Vector2(q + s.y * .28, 0), Vector2(q + s.y * .28 + 22, 0), Vector2(q + 22, s.y), Vector2(q, s.y)]), Color(1, 1, 1, .035))
		UI.dots(self, Rect2(s.x * .66, s.y * .60, s.x * .34, s.y * .40), Color(UI.INK, .30), 16)
		if title != "": var fs := 46 if title.length() < 20 else 36; var tw := UI.F_TITLE.get_string_size(title.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x; UI.bar(self, Rect2(0, 24, (UI.margin() + tw + 48) * e, 62), Color(0, 0, 0, .97), 1, UI.ACID); UI.ransom(self, title.to_upper(), Vector2(UI.margin() + 4, 72), fs, 5, [UI.PAPER], clampf(t * 2.6, 0, 1))
		if sub != "": draw_string(UI.F_BOLD, Vector2(UI.margin() + 6, 118), sub, HORIZONTAL_ALIGNMENT_LEFT, s.x * .6, 20, Color("a9dbe3", clampf(t * 3 - .5, 0, 1)))

class Band extends Control: ## coloured slash behind the speaker
	var col := UI.BLUE; var t := 0.0
	func _process(d: float) -> void: t += d; queue_redraw()
	func _draw() -> void:
		var s := size; var k := 1.0 - pow(1.0 - clampf(t * 4, 0, 1), 3)
		draw_colored_polygon(PackedVector2Array([Vector2(0, s.y - 300 * k), Vector2(s.x, s.y - 190 * k), Vector2(s.x, s.y), Vector2(0, s.y)]), Color(UI.DEEP, .90)); draw_colored_polygon(PackedVector2Array([Vector2(0, s.y - 306 * k), Vector2(s.x, s.y - 196 * k), Vector2(s.x, s.y - 190 * k), Vector2(0, s.y - 300 * k)]), UI.ACID); UI.dots(self, Rect2(0, s.y - 150, s.x, 150), Color(UI.INK, .30), 16)

## A live 3D character cut out over the interface.
class Stage extends TextureRect:
	var vp: SubViewport; var h: Human; var cam: Camera3D
	func _init(look: Dictionary, close := false) -> void:
		vp = SubViewport.new(); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_DISABLED; vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA; vp.size = Vector2i(1080, 1350); vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE; add_child(vp)
		h = Human.make(look); vp.add_child(h); h.studio(Vector3(-.62, .62, -.60)); if h is Hero: h.live = false
		cam = Camera3D.new(); vp.add_child(cam); cam.fov = 26
		var e := Environment.new(); e.background_mode = Environment.BG_CLEAR_COLOR; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("aebccd"); e.ambient_light_energy = 1.15; cam.environment = e
		var ink := MeshInstance3D.new(); ink.mesh = QuadMesh.new(); var im := ShaderMaterial.new(); im.shader = Mats.shader("ink"); im.render_priority = 100; var ih := ShaderMaterial.new(); ih.shader = Mats.shader("ink_hair"); ih.render_priority = 100; im.next_pass = ih; var ik := ShaderMaterial.new(); ik.shader = Mats.shader("ink_skin"); ik.render_priority = 100; ih.next_pass = ik; ink.material_override = im; ink.extra_cull_margin = 16000.0; vp.add_child(ink)
		var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-35, 150, 0); s.light_energy = .82; s.light_color = Color("fff6ea"); vp.add_child(s)
		frame(close); texture = vp.get_texture(); expand_mode = TextureRect.EXPAND_IGNORE_SIZE; stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; mouse_filter = Control.MOUSE_FILTER_IGNORE
	func frame(close: bool) -> void:
		var k := h.scale.y
		if close: cam.look_at_from_position(Vector3(-.34, 1.62 * k, -1.75), Vector3(0, 1.50 * k, 0))
		else: cam.look_at_from_position(Vector3(-.7, 1.35 * k, -4.6), Vector3(0, .94 * k, 0))

class Wipe extends Control:
	var closing := true
	var t := -1.0:
		set(v): t = v; queue_redraw()
	func _draw() -> void:
		if t < 0: return
		var s := size; var cols := [UI.ACID, UI.BLUE, UI.PAPER, UI.INK]; var sl := s.y * .35
		for i in 4:
			var k := clampf(t * 1.75 - i * .22, 0, 1); k = 1.0 - pow(1.0 - k, 3); var x := (s.x + sl) * k
			if closing: draw_colored_polygon(PackedVector2Array([Vector2(-sl, 0), Vector2(x, 0), Vector2(x - sl, s.y), Vector2(-sl * 2, s.y)]), cols[i])
			else:
				var j := 3 - i; var kk := clampf(t * 1.75 - i * .22, 0, 1); kk = kk * kk; var xx := (s.x + sl) * kk
				if kk < 1.0: draw_colored_polygon(PackedVector2Array([Vector2(xx, 0), Vector2(s.x + sl, 0), Vector2(s.x + sl, s.y), Vector2(xx - sl, s.y)]), cols[j])

func close_wipe(d := .42) -> void:
	Au.play("wipe"); wipe.closing = true; var tw := create_tween(); tw.tween_method(func(v): wipe.t = v, 0.0, 1.0, d); await tw.finished
func open_wipe(d := .42) -> void:
	wipe.closing = false; var tw := create_tween(); tw.tween_method(func(v): wipe.t = v, 0.0, 1.0, d); await tw.finished; wipe.t = -1; wipe.queue_redraw()

func _open(node: Control) -> void:
	if Handset.on and node != Handset.on and Handset.on.visible and node.has_meta("covers"): Handset.on.visible = false; node.set_meta("under", true)
	if node.has_meta("covers") and not hush: shush(); node.set_meta("held", true) # gossip waits behind anything that fills the screen
	depth += 1; node.set_anchors_preset(Control.PRESET_FULL_RECT); menus.add_child(node); hud.visible = false; node.set_meta("sz", size())
	if not node.has_method("_place"): node.resized.connect(_refit.bind(node))
func _refit(node: Control) -> void: ## folding or unfolding mid-menu: stretch loose widgets to the new shape
	var o: Vector2 = node.get_meta("sz"); var r := node.size / o
	if node.size.x < 10 or r.is_equal_approx(Vector2.ONE): return
	node.set_meta("sz", node.size)
	for c in node.get_children():
		if not (c is Control) or c.anchor_right != 0.0: continue
		var low: bool = c.position.y + c.size.y > o.y * .62; c.position.x *= r.x; c.size.x *= r.x
		if c is ScrollContainer: c.size.y = node.size.y - c.position.y - 20
		elif c is Stage: c.size.y *= r.y; c.position.y = node.size.y - c.size.y
		elif low: c.position.y += node.size.y - o.y # keep its distance from the bottom edge
func _close(node: Control) -> void:
	if node.has_meta("under") and Handset.on: Handset.on.visible = true
	if node.has_meta("held"): unhush()
	depth -= 1; node.queue_free(); if depth <= 0: depth = 0; hud.visible = G.world != null and G.world.live; pad.reset()

# ------------------------------------------------------------ menus
## items: [{t, sub, right, off, bar, tick, col}]. Returns the chosen index, or -1 for back.
func menu(title: String, items: Array, o := {}) -> int:
	if not auto.is_empty():
		var a = auto.pop_front(); await get_tree().process_frame; return a if a is int else -1
	if Handset.on and Handset.on.visible and Handset.on.up >= 1.0: return await Handset.on.menu(title, items, o) # he has his phone out: it opens on there
	var held := not hush; if held: shush() # gossip can wait until this is closed
	var root := Control.new(); _open(root); var bd := Backdrop.new(); bd.set_anchors_preset(Control.PRESET_FULL_RECT); bd.title = title; bd.sub = o.get("sub", ""); bd.hue = o.get("hue", BLUE); bd.plain = o.get("plain", false); root.add_child(bd)
	var m := margin(); var sz := size(); var top := 136.0 if bd.sub != "" else 108.0
	if o.has("look"): # character on the right
		var st := Stage.new(o.look, o.get("close", false)); root.add_child(st); st.size = Vector2(sz.x * .46, sz.y * (.98 if not o.get("close", false) else .9)); st.position = Vector2(sz.x * .54 + 200, sz.y - st.size.y); var tw := st.create_tween(); tw.tween_property(st, "position:x", sz.x * .54, .35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if o.has("anim"): st.h.play(o.anim); st.h.hold({phone = "phone", call = "handset", smoke = "cig"}.get(o.anim, ""))
	if o.get("gauges", false): var ga := Gauges.new(); ga.right = true; ga.side = sz.x * .40; root.add_child(ga)
	if o.has("info"):
		var iw := sz.x * .36; var pn := _paper(o.info, Vector2(iw, 0)); root.add_child(pn); pn.position = Vector2(sz.x - iw - m, 120 if not o.has("look") else sz.y - 240); pn.rotation = 0.0
	var sc := ScrollContainer.new(); root.add_child(sc); sc.position = Vector2(m, top); sc.size = Vector2(sz.x * o.get("w", .52), sz.y - top - 20); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.scroll_deadzone = 14; sc.get_v_scroll_bar().modulate.a = 0
	var cols: int = o.get("cols", 1); var gr := GridContainer.new(); gr.columns = cols; gr.size_flags_horizontal = Control.SIZE_EXPAND_FILL; gr.add_theme_constant_override("h_separation", 4); gr.add_theme_constant_override("v_separation", 5); sc.add_child(gr)
	var done := [false, -1]; var i := 0
	for it in items:
		var b := Btn.new(it.get("t", ""), it.get("sub", ""), it.get("right", "")); b.off = it.get("off", false); b.bar = it.get("bar", -1.0); b.tick = it.get("tick", false); if it.has("face"): b.face = it.face
		if it.has("col"): b.col = it.col
		if it.has("fg"): b.fg = it.fg
		b.hot = it.get("hot", bd.hue if bd.hue != PAPER else ACID); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.mouse_filter = Control.MOUSE_FILTER_PASS; var n := i
		b.pressed.connect(func():
			if done[0]: return
			if b.off: Au.play("no"); return
			Au.play("ok"); done[1] = n; done[0] = true)
		gr.add_child(b); b.modulate.a = 0; var tw := b.create_tween(); tw.tween_interval(minf(.035 * i, .4)); tw.tween_property(b, "modulate:a", 1.0, .14); i += 1
	if o.get("back", true): _back(root, func(): if not done[0]: Au.play("back"); done[0] = true)
	Au.play("open")
	while not done[0]: await get_tree().process_frame
	_close(root); if held: unhush()
	return done[1]

func _back(root: Control, f: Callable) -> void:
	var b := Btn.new("BACK"); b.col = ACID; b.big = 24; b.size = Vector2(132, 50); b.position = Vector2(size().x - 132 - margin() * .7, 14); b.pressed.connect(f); root.add_child(b); root.set_meta("back", f)

func _paper(text: String, sz: Vector2) -> Control:
	var p := MarginContainer.new(); p.custom_minimum_size = Vector2(sz.x, 0); for k in ["left", "right"]: p.add_theme_constant_override("margin_" + k, 26)
	p.add_theme_constant_override("margin_top", 20); p.add_theme_constant_override("margin_bottom", 22); var l := label(text, F_BODY, 21, PAPER, true); l.custom_minimum_size.x = sz.x - 54; p.add_child(l); p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.draw.connect(func(): bar(p, Rect2(Vector2.ZERO, p.size), Color(.02, .035, .05, .93), 1, ACID, .0); p.draw_rect(Rect2(0, 0, 5, p.size.y), ACID))
	return p

func yes(title: String, info: String, y := "DO IT", n := "NAH", hue := BLUE) -> bool: return await menu(title, [{t = y}, {t = n}], {info = info, back = false, hue = hue, w = .44}) == 0
func note(title: String, info: String, hue := TEAL) -> void: await menu(title, [{t = "RIGHT THEN"}], {info = info, back = false, hue = hue, w = .40})

# ------------------------------------------------------------ dialogue
class TalkBox extends Control:
	var nm := ""; var col := UI.BLUE; var full := ""; var shown := 0.0; var t := 0.0; var st: Stage; var wide := false
	func _process(d: float) -> void: t += d; shown = minf(full.length(), shown + d * 52); queue_redraw()
	func _draw() -> void:
		var s := size; var m := UI.margin(); var y := s.y - 212.0; var k := 1.0 - pow(1.0 - clampf(t * 4, 0, 1), 3); var x0 := m + (s.x * .27 if st else 0.0)
		var a := Vector2(x0 - 16, y + 24); var w := (s.x - x0 - m + 10) * k; var h := 160.0
		if w < 160.0: return
		draw_colored_polygon(PackedVector2Array([a, a + Vector2(w, 0), a + Vector2(w - 44, h), a + Vector2(26, h), a + Vector2(14, 112), a + Vector2(-40, 126), a + Vector2(5, 70)]), Color(0, 0, 0, .94))
		draw_colored_polygon(PackedVector2Array([a + Vector2(26, h), a + Vector2(w - 44, h), a + Vector2(w, 0), a + Vector2(w + 6, 0), a + Vector2(w - 39, h + 6), a + Vector2(27, h + 6)]), UI.ACID)
		draw_multiline_string(UI.F_BODY, a + Vector2(38, 56), full.substr(0, int(shown)), HORIZONTAL_ALIGNMENT_LEFT, w - 104, 26, 4, UI.PAPER)
		if nm != "":
			var nw := UI.F_TITLE.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 56; UI.bar(self, Rect2(a + Vector2(16, -26), Vector2(nw * k, 38)), UI.INK, 1, UI.ACID); draw_string(UI.F_TITLE, a + Vector2(34, 1), nm, HORIZONTAL_ALIGNMENT_LEFT, nw * k, 24, UI.PAPER)
		if shown >= full.length(): var b := absf(sin(t * 5)) * 6; draw_colored_polygon(PackedVector2Array([a + Vector2(w - 78, 122 + b), a + Vector2(w - 56, 122 + b), a + Vector2(w - 67, 136 + b)]), UI.ACID)

var heard = null; var asked = null # tests listen in here
## What people call whoever is playing. Only words said TO the player: never their own choices.
const HERS := [["Good lad", "Good lass"], [", sir.", ", miss."], [", sir,", ", miss,"], [", sir?", ", miss?"], ["Sir, ", "Miss, "], ["young man", "young lady"], ["usual meals lad", "usual meals lass"], ["what an engine costs, boy.", "what an engine costs, girl."]]
func to_you(s: String) -> String:
	if not G.s.get("look") is Dictionary or int(G.s.look.get("sex", 0)) != 1: return s
	for q in HERS: if s.contains(q[0]): s = s.replace(q[0], q[1])
	return s
func talk(nm: String, lines: Array, o := {}) -> int:
	lines = lines.map(func(l): return to_you(l) if l is String else l)
	if heard != null: heard.append_array(lines)
	if asked != null: asked.append_array(o.get("choices", []).map(func(c): return c if c is String else c.t))
	## Plays lines, then optional choices. Returns the choice index.
	if not auto.is_empty():
		var a = auto.pop_front(); await get_tree().process_frame; return a if a is int else 0
	var live: Human = G.world.talking if G.world and is_instance_valid(G.world.talking) else null
	var root := Control.new(); _open(root); var bx := TalkBox.new(); bx.nm = nm; bx.wide = live != null; bx.col = o.get("col", BLUE); bx.set_anchors_preset(Control.PRESET_FULL_RECT); bx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bn := Band.new(); bn.col = bx.col; bn.set_anchors_preset(Control.PRESET_FULL_RECT); bn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if live:
		bn.free(); live.emote(o.get("mood", .2)); if o.has("feel"): live.express(o.feel)
		if o.has("body") and live.flex: live.flex.act(o.body, .9)
	else: root.add_child(bn)
	if o.has("look") and live == null:
		var st := Stage.new(o.look, true); bx.st = st; var sz := size(); st.size = Vector2(sz.y * .74, sz.y * .92); st.position = Vector2(-300, sz.y - st.size.y); root.add_child(st)
		st.create_tween().tween_property(st, "position:x", margin() - sz.y * .13, .3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); st.h.play(o.get("anim", "talk")); st.h.emote(o.get("mood", 0.0)); if o.has("feel"): st.h.express(o.feel)
	root.add_child(bx)
	var tap := [false]; root.gui_input.connect(func(e): if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed: tap[0] = true)
	for i in lines.size():
		bx.full = lines[i]; bx.shown = 0; if live and is_instance_valid(live) and live.cur in ["idle", "idle2", "foldarms", "listen", "talk"]: live.play("talk")
		tap[0] = false; var bl := 0.0
		while true:
			await get_tree().process_frame; var dt := get_process_delta_time()
			if bx.shown < bx.full.length():
				bl -= dt; if bl < 0: bl = .075; Au.play("blip", [.8, 1.0, 1.25, .65][int(o.look.voice) if o.has("look") and o.look.has("voice") else 1])
				if bx.st: bx.st.h.talk(.12)
				elif live and is_instance_valid(live): live.talk(.12)
			if tap[0]:
				tap[0] = false
				if bx.shown < bx.full.length(): bx.shown = bx.full.length()
				else: Au.play("tick"); break
			if bx.shown >= bx.full.length() and i == lines.size() - 1 and o.has("choices"): break
	var res := 0
	if o.has("choices"):
		var done := [-1]; var n := 0; var sz := size(); var tall: Array = o.choices.map(func(c): return 60.0 if c is String else 78.0); var yy: float = maxf(16.0, (sz.y - 196 - tall.reduce(func(a, b): return a + b, 0.0)) * .62)
		for c in o.choices:
			var b := Btn.new(c if c is String else c.t); b.big = 27; b.size = Vector2(minf(620, sz.x * .52), 62); b.position = Vector2(sz.x - b.size.x - margin() + n * 14 - 20, sz.y - 262 - (o.choices.size() - n) * 68)
			if live: b.big = 23; b.size = Vector2(clampf(sz.x * .44, 380, 600), tall[n]); b.position = Vector2(sz.x - b.size.x - margin(), yy); yy += tall[n]
			if c is Dictionary: b.sub = c.tag; b.hot = c.hue; b.col = c.hue; b.off = c.off; b.disabled = c.off; b.two = live != null
			root.add_child(b); var q := n
			b.pressed.connect(func(): if done[0] < 0: Au.play("ok"); done[0] = q); b.modulate.a = 0; b.create_tween().tween_property(b, "modulate:a", 1.0, .15).set_delay(n * .06); n += 1
		while done[0] < 0: await get_tree().process_frame
		res = done[0]
	if live and is_instance_valid(live) and live.cur == "talk": live.play("idle")
	_close(root); return res

# ------------------------------------------------------------ feedback
class ToastSlab extends Control:
	var txt := ""; var col := UI.ACID; var t := 0.0; var icon := ""
	var rows := []; var life := 3.2
	func _init(s: String, c: Color) -> void: # long ones fold, so they never run under the map or the job
		txt = s; col = c; var w := 0.0; var l := ""; var wide := clampf(UI.size().x - 860.0, 380.0, 560.0); life = 3.2 + maxf(0.0, s.length() - 45) * .035
		for x in s.split(" "):
			var n := x if l == "" else l + " " + x; if l != "" and UI.F_BOLD.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x > wide: rows.append(l); l = x
			else: l = n
		rows.append(l); for r in rows: w = maxf(w, UI.F_BOLD.get_string_size(r, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x)
		custom_minimum_size = Vector2(w + 58, 14 + 28 * rows.size()); mouse_filter = Control.MOUSE_FILTER_IGNORE; size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	func _process(d: float) -> void: 
		t += d; queue_redraw()
		if t > life: queue_free()
	func _draw() -> void:
		var k := 1.0 - pow(1.0 - clampf(t * 5, 0, 1), 3); var a := clampf((life - t) * 4, 0, 1); draw_set_transform(Vector2((1 - k) * 160, 0), 0, Vector2.ONE); UI.bar(self, Rect2(Vector2(0, 2), Vector2(size.x - 10, size.y - 8)), Color(UI.INK, .94 * a), 1, Color(col, a))
		for i in rows.size(): draw_string(UI.F_BOLD, Vector2(24, 27 + 28 * i), rows[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(UI.PAPER, a))

## News of the world, as opposed to what he has just done: it waits until the phone is back in his pocket
var hush := false; var waiting := []
func news(t: String, c := ACID) -> void:
	if not hush: toast(t, c); return
	waiting.append([t, c]); if waiting.size() > 3: waiting.pop_front()
func shush() -> void: # what is already up steps aside too
	hush = true
	for q in toast_box.get_children():
		if q.t < 2.4: waiting.append([q.txt, q.col])
		q.queue_free()
func unhush() -> void:
	hush = false; var l := waiting; waiting = []; for q in l: toast(q[0], q[1])
func toast(t: String, c := ACID) -> void:
	while toast_box.get_child_count() > 3: var q := toast_box.get_child(0); toast_box.remove_child(q); q.queue_free()
	toast_box.add_child(ToastSlab.new(to_you(t), c)); toast_box.reset_size(); toast_box.position.x = (size().x - toast_box.size.x) * .5

func _xp(k: String, amt: int, up: bool) -> void:
	xp.gain(k, amt, up)
	if up: Au.play("level"); toast("%s LEVEL %d%s" % [DB.SKILLS[k][0].to_upper(), G.lvl(k), _new_unlock(k) + (" - AN ABILITY TO LEARN, IN SKILLS" if G.lvl(k) in Perk.AT else "")], Color(DB.SKILLS[k][2]))
func _new_unlock(k: String) -> String:
	for u in DB.UNLOCKS[k]: if u[0] == G.lvl(k) and u[0] > 1: return " - " + u[1]
	return ""

class Splash extends Control:
	var a := ""; var b := ""; var col := UI.ACID; var t := 0.0
	func _process(d: float) -> void: t += d; queue_redraw()
	func _draw() -> void:
		var s := size; var k := 1.0 - pow(1.0 - clampf(t * 5, 0, 1), 3); var y := s.y * .5
		var c := UI.BLUE if col == UI.NAVY else col; draw_rect(Rect2(Vector2.ZERO, s), Color(UI.INK, .55 * k)); var h := 96.0 * k; var sl := 46.0; if h < 1.0: return
		draw_colored_polygon(PackedVector2Array([Vector2(0, y - h + sl - 9), Vector2(s.x, y - h - sl - 9), Vector2(s.x, y - h - sl), Vector2(0, y - h + sl)]), c); draw_colored_polygon(PackedVector2Array([Vector2(0, y - h + sl), Vector2(s.x, y - h - sl), Vector2(s.x, y + h - sl), Vector2(0, y + h + sl)]), Color(0, 0, 0, .95)); draw_colored_polygon(PackedVector2Array([Vector2(0, y + h + sl), Vector2(s.x, y + h - sl), Vector2(s.x, y + h - sl + 9), Vector2(0, y + h + sl + 9)]), c)
		var fs := 104
		while fs > 36 and UI.F_TITLE.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > s.x * .84: fs -= 4
		var w := UI.F_TITLE.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x; UI.ransom(self, a, Vector2((s.x - w) * .5, y + fs * .22), fs, 8, [UI.PAPER], clampf(t * 2.4, 0, 1))
		var bw := UI.F_BOLD.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x; draw_string(UI.F_BOLD, Vector2((s.x - bw) * .5, y + 74), b, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(c.lightened(.25), clampf(t * 3 - 1, 0, 1)))

func splash(a: String, b := "", col := ACID, secs := 1.8) -> void:
	if not auto.is_empty(): secs = .1
	var sp := Splash.new(); sp.a = a.to_upper(); sp.b = b; sp.col = col; _open(sp); var t := 0.0; Au.play("slam"); var skip := [false]; sp.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: skip[0] = true)
	while t < secs and not (skip[0] and t > .6): await get_tree().process_frame; t += get_process_delta_time()
	_close(sp)

func report(title: String, rows: Array, hue := TEAL, sub := "") -> void:
	var it := []
	for r in rows: it.append({t = r[0], right = (r[1] if r[1] is String else ("" if absf(r[1]) < .005 else ("+" if r[1] > 0 else "") + G.gbp(r[1]))), col = PAPER if not (r[1] is float and r[1] < 0) else CORAL})
	it.append({t = "CONTINUE", col = ACID}); await menu(title, it, {back = false, hue = hue, sub = sub, w = .66})

## Passing time, shown as a Persona-style calendar strip.
class Passing extends Control:
	var txt := ""; var t := 0.0; var a := 0.0; var b := 0.0; var day := 0; var dur := 1.6
	func _process(d: float) -> void: t += d; queue_redraw()
	func _draw() -> void:
		var s := size; draw_rect(Rect2(Vector2.ZERO, s), UI.NAVY); var k := smoothstep(0.0, 1.0, clampf(t / dur, 0, 1)); var m := lerpf(a, b, k); var dd := day + int(m / 1440.0); var c := s * .5
		draw_colored_polygon(PackedVector2Array([Vector2(0, c.y - 40), Vector2(s.x, c.y - 170), Vector2(s.x, c.y + 60), Vector2(0, c.y + 190)]), UI.DEEP); UI.dots(self, Rect2(0, 0, s.x, c.y - 120), Color(UI.TEAL, .25), 24, -1)
		for i in range(-3, 4):
			var x := c.x + (i - fmod(m / 1440.0, 1.0) + .5) * 190.0; var dt: Array = G.date(maxi(0, dd + i)); if dd + i < 0: continue
			var on: bool = i == 0; draw_set_transform(Vector2(x, c.y - (x - c.x) * .10 + 8), -.10, Vector2.ONE * (1.35 if on else 1.0)); UI.slab(self, Rect2(-66, -74, 128, 148), UI.PAPER if on else UI.INK, 12, Color(0, 0, 0, .5)); var cc: Color = UI.INK if on else UI.PAPER
			if dt[2] in ["SAT", "SUN"]: cc = UI.BLUE if on else UI.ACID
			draw_string(UI.F_BOLD, Vector2(-44, -42), dt[1] + " " + dt[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 21, cc); draw_string(UI.F_TITLE, Vector2(-40 if dt[0] > 9 else -22, 46), str(dt[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 78, cc)
		draw_set_transform(Vector2.ZERO); var hh := int(fmod(m, 1440.0) / 60); var mm := int(fmod(m, 60.0)); UI.ransom(self, "%02d:%02d" % [hh, mm], Vector2(c.x - 118, s.y - 74), 84, 2, [UI.PAPER, UI.INK, UI.TEAL]); draw_string(UI.F_HAND, Vector2(UI.margin() + 10, 80), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, UI.ACID)

func pass_time(txt: String, mins: float, rest := {}) -> void:
	var p := Passing.new(); p.txt = txt; p.a = G.s.min; p.b = G.s.min + mins; p.day = G.s.day; p.dur = clampf(.9 + mins / 500.0, 1.0, 2.2) if auto.is_empty() else .05; p.set_meta("film", true); _open(p); Au.play("time"); Au.during(txt, p.dur); await get_tree().create_timer(p.dur + .25).timeout
	var reps := []
	var cb := func(r): reps.append(r)
	G.day_started.connect(cb); G.advance(mins, false, rest); G.day_started.disconnect(cb)
	if G.world: G.world.refresh()
	_close(p)
	for r in reps: if r.lines.size() > 0: await report("The Morning Post", r.lines, BLUE, "%s %d %s" % [G.date()[2], G.date()[0], G.date()[1]])
