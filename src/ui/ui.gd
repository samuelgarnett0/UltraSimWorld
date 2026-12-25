extends Node
## Interface toolkit: slanted slabs, cut-out lettering, dialogue, menus, splashes and wipes. All await-able.

const F_TITLE := preload("res://assets/fonts/anton.woff2")
const F_BODY := preload("res://assets/fonts/barlow.woff2")
const F_BOLD := preload("res://assets/fonts/barlow_xb.woff2")
const F_HAND := preload("res://assets/fonts/marker.woff2")
const NAVY := Color("0b1029"); const INK := Color("060817"); const CORAL := Color("ff4f5e"); const ACID := Color("ffe11a"); const TEAL := Color("19d3c5"); const PAPER := Color("f7f1e3"); const MUTE := Color("8e97c0")

var hud: CanvasLayer; var menus: CanvasLayer; var fx: CanvasLayer; var toasts: CanvasLayer
var pad: Pad
var toast_box: VBoxContainer
var depth := 0           # open menus; the pad sleeps while > 0
var wipe: Wipe
var auto := []           # scripted answers for automated tests

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hud = _layer(5); menus = _layer(10); toasts = _layer(15); fx = _layer(20)
	pad = Pad.new(); pad.set_anchors_preset(Control.PRESET_FULL_RECT); hud.add_child(pad); hud.visible = false
	toast_box = VBoxContainer.new(); toasts.add_child(toast_box); toast_box.set_anchors_preset(Control.PRESET_CENTER_TOP); toast_box.position = Vector2(0, 86); toast_box.add_theme_constant_override("separation", 6); toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wipe = Wipe.new(); wipe.set_anchors_preset(Control.PRESET_FULL_RECT); wipe.mouse_filter = Control.MOUSE_FILTER_IGNORE; fx.add_child(wipe)
	G.toast.connect(toast); G.xp_gain.connect(_xp)

func _layer(n: int) -> CanvasLayer: var l := CanvasLayer.new(); l.layer = n; add_child(l); return l
func size() -> Vector2: return get_viewport().get_visible_rect().size
func margin() -> float:
	if OS.get_name() != "Android": return 28.0
	var sa := DisplayServer.get_display_safe_area(); var ws := DisplayServer.window_get_size(); var k := size().x / maxf(1, ws.x)
	return clampf(maxf(sa.position.x, ws.x - sa.end.x) * k + 14.0, 28.0, 90.0)

# ------------------------------------------------------------ drawing kit
static func slab(ci: CanvasItem, r: Rect2, col: Color, skew := 14.0, shadow := Color(0, 0, 0, 0), off := Vector2(6, 6)) -> void:
	var p := PackedVector2Array([r.position + Vector2(skew, 0), Vector2(r.end.x + skew * .4, r.position.y - skew * .12), r.end + Vector2(-skew * .6, 0), Vector2(r.position.x, r.end.y + skew * .10)])
	if shadow.a > 0:
		var q := PackedVector2Array()
		for v in p: q.append(v + off)
		ci.draw_colored_polygon(q, shadow)
	ci.draw_colored_polygon(p, col)

static func ransom(ci: CanvasItem, text: String, pos: Vector2, sz: int, seed := 3, cols := [PAPER, NAVY, CORAL], t := 1.0) -> float:
	## Cut-out lettering, each character pasted at its own angle.
	var r := RandomNumberGenerator.new(); r.seed = seed + text.length(); var x := pos.x
	for i in text.length():
		var ch := text[i]; if ch == " ": x += sz * .34; continue
		var k := clampf(t * (text.length() + 4) - i, 0, 1) if t < 1.0 else 1.0
		var s := int(sz * r.randf_range(.86, 1.14)); var w := F_TITLE.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
		var a := r.randf_range(-.10, .10) + (1.0 - k) * .8; var mode := r.randi() % 4; var c := Vector2(x + w * .5, pos.y - s * .42 + r.randf_range(-.04, .04) * sz)
		ci.draw_set_transform(c, a, Vector2.ONE * k)
		var box := Rect2(-w * .5 - s * .06, -s * .56, w + s * .12, s * 1.08); var fg: Color = cols[0]
		if mode == 1: ci.draw_rect(Rect2(box.position + Vector2(4, 4), box.size), cols[2]); ci.draw_rect(box, cols[0]); fg = cols[1]
		elif mode == 2: ci.draw_rect(box, cols[2]); fg = cols[0]
		else: ci.draw_string_outline(F_TITLE, Vector2(-w * .5, s * .40), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, s, int(s * .22), cols[1])
		ci.draw_string(F_TITLE, Vector2(-w * .5, s * .40), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, s, fg); x += w + s * .10
	ci.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE); return x - pos.x

static func dots(ci: CanvasItem, r: Rect2, col: Color, step := 14.0, grow := 1) -> void:
	var y := r.position.y; var row := 0
	while y < r.end.y:
		var k := (y - r.position.y) / r.size.y; if grow < 0: k = 1.0 - k
		var x := r.position.x + (step * .5 if row % 2 else 0.0); var rad := step * .46 * k
		if rad > .8:
			while x < r.end.x: ci.draw_circle(Vector2(x, y), rad, col); x += step
		y += step * .86; row += 1

static func star(ci: CanvasItem, c: Vector2, r: float, col: Color, rot := 0.0, n := 5, inner := .45) -> void:
	var p := PackedVector2Array()
	for i in n * 2: var a := rot - PI / 2 + PI * i / n; p.append(c + Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * inner))
	ci.draw_colored_polygon(p, col)

static func label(t: String, f: Font, sz: int, col: Color, wrap := false) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", sz); l.add_theme_color_override("font_color", col); l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

# ------------------------------------------------------------ widgets
class Btn extends Button:
	var t := ""; var sub := ""; var right := ""; var col := UI.PAPER; var fg := UI.NAVY; var off := false; var big := 30; var hot := UI.CORAL; var k := 0.0; var idx := 0; var bar := -1.0; var tick := false
	func _init(tt := "", s := "", r := "") -> void:
		t = tt; sub = s; right = r; flat = true; focus_mode = Control.FOCUS_NONE
		for n in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]: add_theme_stylebox_override(n, StyleBoxEmpty.new())
		custom_minimum_size = Vector2(120, 70 if s != "" else 54)
	func _ready() -> void: button_down.connect(func(): Au.play("tick")); set_process(true)
	func _process(d: float) -> void:
		var w := 1.0 if button_pressed or (is_hovered() and not DisplayServer.is_touchscreen_available()) else 0.0
		if absf(k - w) > .01: k = lerpf(k, w, 1.0 - exp(-d * 22)); queue_redraw()
	func _draw() -> void:
		var r := Rect2(Vector2(2 + k * 12, 3), size - Vector2(18, 9)); var bg := col.lerp(hot, k); var f := fg.lerp(UI.PAPER, k)
		if off: bg = Color("2a3058"); f = UI.MUTE
		UI.slab(self, r, bg, 12.0, Color(0, 0, 0, .55), Vector2(5, 5))
		if bar >= 0.0: UI.slab(self, Rect2(r.position + Vector2(0, r.size.y - 7), Vector2(r.size.x * clampf(bar, .02, 1), 7)), hot, 2.0)
		var fs := big; var room := r.size.x - 44; var rw := UI.F_TITLE.get_string_size(right, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x if right != "" else 0.0
		while fs > 14 and UI.F_TITLE.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room - rw - 8: fs -= 1
		var y := r.position.y + (r.size.y * .5 + fs * .37 if sub == "" else 6 + fs * .88)
		draw_string(UI.F_TITLE, Vector2(r.position.x + 24, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, f)
		if sub != "":
			var ss := 17
			while ss > 11 and UI.F_BODY.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, ss).x > room - rw * .3: ss -= 1
			draw_string(UI.F_BODY, Vector2(r.position.x + 21, r.end.y - 9), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, ss, Color(f, .78))
		if right != "": draw_string(UI.F_TITLE, Vector2(r.end.x - rw - 18, r.position.y + (r.size.y * .5 + 9 if sub == "" else 30)), right, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, f if not off else UI.MUTE)
		if tick: UI.star(self, Vector2(r.position.x + 4, r.position.y + 6), 13, UI.ACID, .3)

class Backdrop extends Control:
	var hue := UI.CORAL; var t := 0.0; var title := ""; var sub := ""; var dim := .0; var plain := false
	func _process(d: float) -> void: t += d; queue_redraw()
	func _draw() -> void:
		var s := size; var e := 1.0 - pow(1.0 - clampf(t * 3.2, 0, 1), 3)
		draw_rect(Rect2(Vector2.ZERO, s), Color(UI.NAVY, .90 if not plain else 1.0))
		draw_colored_polygon(PackedVector2Array([Vector2(s.x * (1.25 - .67 * e), 0), Vector2(s.x, 0), Vector2(s.x, s.y), Vector2(s.x * (1.05 - .67 * e), s.y)]), hue)
		draw_colored_polygon(PackedVector2Array([Vector2(s.x * (1.25 - .67 * e) - 26, 0), Vector2(s.x * (1.25 - .67 * e) - 10, 0), Vector2(s.x * (1.05 - .67 * e) - 10, s.y), Vector2(s.x * (1.05 - .67 * e) - 40, s.y)]), UI.PAPER)
		UI.dots(self, Rect2(s.x * .62, s.y * .55, s.x * .38, s.y * .45), Color(UI.NAVY, .28), 20)
		for i in 5: UI.star(self, Vector2(fmod(i * 317.0 + t * (12 + i * 5), s.x + 120) - 60, 90 + i * 137 % int(maxf(200, s.y - 80))), 16 + i * 9, Color(UI.PAPER, .07), t * .3 + i)
		if title != "": UI.ransom(self, title.to_upper(), Vector2(UI.margin() + 4, 82), 58 if title.length() < 15 else 44, 5, [UI.PAPER, UI.NAVY, hue if hue != UI.PAPER else UI.CORAL], clampf(t * 2.6, 0, 1))
		if sub != "": draw_string(UI.F_BOLD, Vector2(UI.margin() + 6, 118), sub, HORIZONTAL_ALIGNMENT_LEFT, s.x * .6, 21, Color(UI.PAPER, clampf(t * 3 - .5, 0, 1)))

class Band extends Control: ## coloured slash behind the speaker
	var col := UI.CORAL; var t := 0.0
	func _process(d: float) -> void: t += d; queue_redraw()
	func _draw() -> void:
		var s := size; var k := 1.0 - pow(1.0 - clampf(t * 4, 0, 1), 3)
		draw_colored_polygon(PackedVector2Array([Vector2(0, s.y - 290 * k), Vector2(s.x, s.y - 170 * k), Vector2(s.x, s.y), Vector2(0, s.y)]), Color(col, .92)); UI.dots(self, Rect2(0, s.y - 150, s.x, 150), Color(UI.INK, .25), 18)

## A live 3D character cut out over the interface.
class Stage extends TextureRect:
	var vp: SubViewport; var h: Human; var cam: Camera3D
	func _init(look: Dictionary, close := false) -> void:
		vp = SubViewport.new(); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; vp.size = Vector2i(720, 900); vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE; add_child(vp)
		h = Human.make(look); vp.add_child(h); cam = Camera3D.new(); vp.add_child(cam); cam.fov = 26
		var e := Environment.new(); e.background_mode = Environment.BG_CLEAR_COLOR; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("8f8ae0"); e.ambient_light_energy = .8; cam.environment = e
		var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-35, 150, 0); s.light_energy = 1.15; s.light_color = Color("fff2dc"); vp.add_child(s)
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
		var s := size; var cols := [UI.ACID, UI.CORAL, UI.PAPER, UI.NAVY]; var sl := s.y * .35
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
func _close(node: Control) -> void: depth -= 1; node.queue_free(); if depth <= 0: depth = 0; hud.visible = G.world != null and G.world.live; pad.reset()

# ------------------------------------------------------------ menus
## items: [{t, sub, right, off, bar, tick, col}]. Returns the chosen index, or -1 for back.
func menu(title: String, items: Array, o := {}) -> int:
	if not auto.is_empty():
		var a = auto.pop_front(); await get_tree().process_frame; return a if a is int else -1
	var root := Control.new(); _open(root); var bd := Backdrop.new(); bd.set_anchors_preset(Control.PRESET_FULL_RECT); bd.title = title; bd.sub = o.get("sub", ""); bd.hue = o.get("hue", CORAL); bd.plain = o.get("plain", false); root.add_child(bd)
	var m := margin(); var sz := size(); var top := 136.0 if bd.sub != "" else 108.0
	if o.has("look"): # character on the right
		var st := Stage.new(o.look, o.get("close", false)); root.add_child(st); st.size = Vector2(sz.x * .46, sz.y * (.98 if not o.get("close", false) else .9)); st.position = Vector2(sz.x * .54 + 200, sz.y - st.size.y); var tw := st.create_tween(); tw.tween_property(st, "position:x", sz.x * .54, .35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if o.has("anim"): st.h.play(o.anim); st.h.hold({phone = "phone", smoke = "cig"}.get(o.anim, ""))
	if o.has("info"):
		var iw := sz.x * .36; var pn := _paper(o.info, Vector2(iw, 0)); root.add_child(pn); pn.position = Vector2(sz.x - iw - m, 120 if not o.has("look") else sz.y - 240); pn.rotation = .012
	var sc := ScrollContainer.new(); root.add_child(sc); sc.position = Vector2(m, top); sc.size = Vector2(sz.x * o.get("w", .52), sz.y - top - 20); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.scroll_deadzone = 14; sc.get_v_scroll_bar().modulate.a = 0
	var cols: int = o.get("cols", 1); var gr := GridContainer.new(); gr.columns = cols; gr.size_flags_horizontal = Control.SIZE_EXPAND_FILL; gr.add_theme_constant_override("h_separation", 4); gr.add_theme_constant_override("v_separation", 5); sc.add_child(gr)
	var done := [false, -1]; var i := 0
	for it in items:
		var b := Btn.new(it.get("t", ""), it.get("sub", ""), it.get("right", "")); b.off = it.get("off", false); b.bar = it.get("bar", -1.0); b.tick = it.get("tick", false); if it.has("col"): b.col = it.col
		if it.has("fg"): b.fg = it.fg
		b.hot = it.get("hot", bd.hue if bd.hue != PAPER else CORAL); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.mouse_filter = Control.MOUSE_FILTER_PASS; var n := i
		b.pressed.connect(func():
			if done[0]: return
			if b.off: Au.play("no"); return
			Au.play("ok"); done[1] = n; done[0] = true)
		gr.add_child(b); b.modulate.a = 0; var tw := b.create_tween(); tw.tween_interval(minf(.035 * i, .4)); tw.tween_property(b, "modulate:a", 1.0, .14); i += 1
	if o.get("back", true): _back(root, func(): if not done[0]: Au.play("back"); done[0] = true)
	Au.play("open")
	while not done[0]: await get_tree().process_frame
	_close(root); return done[1]

func _back(root: Control, f: Callable) -> void:
	var b := Btn.new("BACK"); b.col = ACID; b.big = 24; b.size = Vector2(132, 50); b.position = Vector2(size().x - 132 - margin() * .7, 14); b.pressed.connect(f); root.add_child(b); root.set_meta("back", f)

func _paper(text: String, sz: Vector2) -> Control:
	var p := MarginContainer.new(); p.custom_minimum_size = Vector2(sz.x, 0); for k in ["left", "right"]: p.add_theme_constant_override("margin_" + k, 26)
	p.add_theme_constant_override("margin_top", 20); p.add_theme_constant_override("margin_bottom", 22); var l := label(text, F_BODY, 21, NAVY, true); l.custom_minimum_size.x = sz.x - 54; p.add_child(l); p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.draw.connect(func():
		var s := p.size; var q := PackedVector2Array([Vector2(0, 6), Vector2(s.x, 0)]); var r := RandomNumberGenerator.new(); r.seed = 4; var x := s.x
		while x > 0: q.append(Vector2(x, s.y - r.randf_range(0, 9))); x -= 17
		q.append(Vector2(0, s.y - 4)); var sh := PackedVector2Array(); for v in q: sh.append(v + Vector2(8, 8))
		p.draw_colored_polygon(sh, Color(0, 0, 0, .5)); p.draw_colored_polygon(q, PAPER); p.draw_rect(Rect2(s.x * .4, -9, 76, 20), Color(ACID, .85)))
	return p

func yes(title: String, info: String, y := "DO IT", n := "NAH", hue := CORAL) -> bool: return await menu(title, [{t = y}, {t = n}], {info = info, back = false, hue = hue, w = .44}) == 0
func note(title: String, info: String, hue := TEAL) -> void: await menu(title, [{t = "RIGHT THEN"}], {info = info, back = false, hue = hue, w = .40})

# ------------------------------------------------------------ dialogue
class TalkBox extends Control:
	var nm := ""; var col := UI.CORAL; var full := ""; var shown := 0.0; var t := 0.0; var st: Stage
	func _process(d: float) -> void: t += d; shown = minf(full.length(), shown + d * 52); queue_redraw()
	func _draw() -> void:
		var s := size; var m := UI.margin(); var y := s.y - 212.0; var k := 1.0 - pow(1.0 - clampf(t * 4, 0, 1), 3); var x0 := m + (s.x * .27 if st else 0.0)
		var a := Vector2(x0 - 16, y + 24); var w := s.x - x0 - m
		draw_colored_polygon(PackedVector2Array([a + Vector2(8, 10), a + Vector2(w + 12, 0), a + Vector2(w - 14, 172), a + Vector2(26, 166), a + Vector2(18, 118), a + Vector2(-34, 128), a + Vector2(14, 84)]), Color(0, 0, 0, .55))
		draw_colored_polygon(PackedVector2Array([a, a + Vector2(w, -10), a + Vector2(w - 24, 160), a + Vector2(16, 154), a + Vector2(9, 106), a + Vector2(-46, 116), a + Vector2(6, 70)]), UI.INK)
		draw_multiline_string(UI.F_BODY, a + Vector2(36, 54), full.substr(0, int(shown)), HORIZONTAL_ALIGNMENT_LEFT, w - 90, 28, 4, UI.PAPER)
		if nm != "":
			var nw := UI.F_TITLE.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x + 46; draw_set_transform(a + Vector2(18, -22), -.045); UI.slab(self, Rect2(0, 0, nw, 40), UI.PAPER, 10, UI.INK, Vector2(5, 5)); draw_string(UI.F_TITLE, Vector2(24, 31), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, UI.INK); draw_set_transform(Vector2.ZERO)
		if shown >= full.length(): var b := absf(sin(t * 5)) * 6; draw_colored_polygon(PackedVector2Array([a + Vector2(w - 70, 122 + b), a + Vector2(w - 46, 122 + b), a + Vector2(w - 58, 138 + b)]), UI.ACID)

func talk(nm: String, lines: Array, o := {}) -> int:
	## Plays lines, then optional choices. Returns the choice index.
	if not auto.is_empty():
		var a = auto.pop_front(); await get_tree().process_frame; return a if a is int else 0
	var root := Control.new(); _open(root); var bx := TalkBox.new(); bx.nm = nm; bx.col = o.get("col", CORAL); bx.set_anchors_preset(Control.PRESET_FULL_RECT); bx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bn := Band.new(); bn.col = bx.col; bn.set_anchors_preset(Control.PRESET_FULL_RECT); bn.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(bn)
	if o.has("look"):
		var st := Stage.new(o.look, true); bx.st = st; var sz := size(); st.size = Vector2(sz.y * .74, sz.y * .92); st.position = Vector2(-300, sz.y - st.size.y); root.add_child(st)
		st.create_tween().tween_property(st, "position:x", margin() - sz.y * .13, .3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); st.h.play(o.get("anim", "talk")); st.h.emote(o.get("mood", 0.0))
	root.add_child(bx)
	var tap := [false]; root.gui_input.connect(func(e): if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed: tap[0] = true)
	for i in lines.size():
		bx.full = lines[i]; bx.shown = 0; tap[0] = false; var bl := 0.0
		while true:
			await get_tree().process_frame; var dt := get_process_delta_time()
			if bx.shown < bx.full.length():
				bl -= dt; if bl < 0: bl = .075; Au.play("blip", [.8, 1.0, 1.25, .65][int(o.look.voice) if o.has("look") and o.look.has("voice") else 1])
				if bx.st: bx.st.h.talk(.12)
			if tap[0]:
				tap[0] = false
				if bx.shown < bx.full.length(): bx.shown = bx.full.length()
				else: Au.play("tick"); break
			if bx.shown >= bx.full.length() and i == lines.size() - 1 and o.has("choices"): break
	var res := 0
	if o.has("choices"):
		var done := [-1]; var n := 0; var sz := size()
		for c in o.choices:
			var b := Btn.new(c); b.big = 27; b.size = Vector2(minf(620, sz.x * .52), 62); b.position = Vector2(sz.x - b.size.x - margin() + n * 14 - 20, sz.y - 262 - (o.choices.size() - n) * 68); b.rotation = -.018; root.add_child(b); var q := n
			b.pressed.connect(func(): if done[0] < 0: Au.play("ok"); done[0] = q); b.modulate.a = 0; b.create_tween().tween_property(b, "modulate:a", 1.0, .15).set_delay(n * .06); n += 1
		while done[0] < 0: await get_tree().process_frame
		res = done[0]
	_close(root); return res

# ------------------------------------------------------------ feedback
class ToastSlab extends Control:
	var txt := ""; var col := UI.ACID; var t := 0.0; var icon := ""
	func _init(s: String, c: Color) -> void: txt = s; col = c; var w := UI.F_BOLD.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 56; custom_minimum_size = Vector2(w, 42); mouse_filter = Control.MOUSE_FILTER_IGNORE; size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	func _process(d: float) -> void: 
		t += d; queue_redraw()
		if t > 3.2: queue_free()
	func _draw() -> void:
		var k := 1.0 - pow(1.0 - clampf(t * 5, 0, 1), 3); var a := clampf((3.2 - t) * 4, 0, 1); draw_set_transform(Vector2((1 - k) * 160, 0), 0, Vector2.ONE); UI.slab(self, Rect2(Vector2(0, 2), Vector2(size.x - 10, 36)), Color(UI.INK, .92 * a), 10, Color(col, a), Vector2(-5, 4)); draw_string(UI.F_BOLD, Vector2(26, 29), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(UI.PAPER, a))

func toast(t: String, c := ACID) -> void:
	while toast_box.get_child_count() > 3: var q := toast_box.get_child(0); toast_box.remove_child(q); q.queue_free()
	toast_box.add_child(ToastSlab.new(t, c)); toast_box.reset_size(); toast_box.position.x = (size().x - toast_box.size.x) * .5

func _xp(k: String, amt: int, up: bool) -> void:
	pad.xp_pop(k, amt)
	if up: Au.play("level"); toast("%s LEVEL %d%s" % [DB.SKILLS[k][0].to_upper(), G.lvl(k), _new_unlock(k)], Color(DB.SKILLS[k][2]))
func _new_unlock(k: String) -> String:
	for u in DB.UNLOCKS[k]: if u[0] == G.lvl(k) and u[0] > 1: return " - " + u[1]
	return ""

class Splash extends Control:
	var a := ""; var b := ""; var col := UI.CORAL; var t := 0.0
	func _process(d: float) -> void: t += d; queue_redraw()
	func _draw() -> void:
		var s := size; var k := 1.0 - pow(1.0 - clampf(t * 5, 0, 1), 3); var y := s.y * .5
		draw_rect(Rect2(Vector2.ZERO, s), Color(UI.INK, .72 * k)); draw_colored_polygon(PackedVector2Array([Vector2(0, y - 100 * k + 46), Vector2(s.x, y - 150 * k - 20), Vector2(s.x, y + 100 * k - 26), Vector2(0, y + 150 * k + 26)]), col); draw_colored_polygon(PackedVector2Array([Vector2(0, y + 150 * k + 34), Vector2(s.x, y + 100 * k - 18), Vector2(s.x, y + 100 * k - 6), Vector2(0, y + 150 * k + 54)]), UI.PAPER)
		for i in 9: UI.star(self, Vector2(fmod(i * 211.0 + t * 90, s.x + 100) - 50, y - 90 + (i * 61) % 190), 22 + i * 3, Color(UI.INK, .16), t + i)
		var fs := 118
		while fs > 40 and UI.F_TITLE.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * 1.16 > s.x * .86: fs -= 6
		var w := UI.F_TITLE.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + a.length() * fs * .10; UI.ransom(self, a, Vector2((s.x - w) * .5, y + 40), fs, 8, [UI.PAPER, UI.INK, UI.ACID if col != UI.ACID else UI.CORAL], clampf(t * 2.4, 0, 1))
		var bw := UI.F_BOLD.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x; draw_string(UI.F_BOLD, Vector2((s.x - bw) * .5, y + 96), b, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(UI.INK if col != UI.NAVY else UI.PAPER, clampf(t * 3 - 1, 0, 1)))

func splash(a: String, b := "", col := CORAL, secs := 1.8) -> void:
	if not auto.is_empty(): secs = .1
	var sp := Splash.new(); sp.a = a.to_upper(); sp.b = b; sp.col = col; _open(sp); var t := 0.0; Au.play("slam"); var skip := [false]; sp.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: skip[0] = true)
	while t < secs and not (skip[0] and t > .6): await get_tree().process_frame; t += get_process_delta_time()
	_close(sp)

func report(title: String, rows: Array, hue := TEAL, sub := "") -> void:
	var it := []
	for r in rows: it.append({t = r[0], right = (r[1] if r[1] is String else ("" if absf(r[1]) < .005 else ("+" if r[1] > 0 else "") + G.gbp(r[1]))), col = PAPER if not (r[1] is float and r[1] < 0) else Color("ffc4c4")})
	it.append({t = "CONTINUE", col = ACID}); await menu(title, it, {back = false, hue = hue, sub = sub, w = .66})

## Passing time, shown as a Persona-style calendar strip.
class Passing extends Control:
	var txt := ""; var t := 0.0; var a := 0.0; var b := 0.0; var day := 0; var dur := 1.6
	func _process(d: float) -> void: t += d; queue_redraw()
	func _draw() -> void:
		var s := size; draw_rect(Rect2(Vector2.ZERO, s), UI.NAVY); var k := smoothstep(0.0, 1.0, clampf(t / dur, 0, 1)); var m := lerpf(a, b, k); var dd := day + int(m / 1440.0); var c := s * .5
		draw_colored_polygon(PackedVector2Array([Vector2(0, c.y - 40), Vector2(s.x, c.y - 170), Vector2(s.x, c.y + 60), Vector2(0, c.y + 190)]), UI.CORAL); UI.dots(self, Rect2(0, 0, s.x, c.y - 120), Color(UI.TEAL, .25), 24, -1)
		for i in range(-3, 4):
			var x := c.x + (i - fmod(m / 1440.0, 1.0) + .5) * 190.0; var dt: Array = G.date(maxi(0, dd + i)); if dd + i < 0: continue
			var on: bool = i == 0; draw_set_transform(Vector2(x, c.y - (x - c.x) * .10 + 8), -.10, Vector2.ONE * (1.35 if on else 1.0)); UI.slab(self, Rect2(-66, -74, 128, 148), UI.PAPER if on else UI.INK, 12, Color(0, 0, 0, .5)); var cc: Color = UI.INK if on else UI.PAPER
			if dt[2] in ["SAT", "SUN"]: cc = UI.CORAL if on else UI.TEAL
			draw_string(UI.F_BOLD, Vector2(-44, -42), dt[1] + " " + dt[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 21, cc); draw_string(UI.F_TITLE, Vector2(-40 if dt[0] > 9 else -22, 46), str(dt[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 78, cc)
		draw_set_transform(Vector2.ZERO); var hh := int(fmod(m, 1440.0) / 60); var mm := int(fmod(m, 60.0)); UI.ransom(self, "%02d:%02d" % [hh, mm], Vector2(c.x - 118, s.y - 74), 84, 2, [UI.PAPER, UI.INK, UI.TEAL]); draw_string(UI.F_HAND, Vector2(UI.margin() + 10, 80), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, UI.ACID)

func pass_time(txt: String, mins: float, rest := {}) -> void:
	var p := Passing.new(); p.txt = txt; p.a = G.s.min; p.b = G.s.min + mins; p.day = G.s.day; p.dur = clampf(.9 + mins / 500.0, 1.0, 2.2) if auto.is_empty() else .05; _open(p); Au.play("time"); await get_tree().create_timer(p.dur + .25).timeout
	var reps := []
	var cb := func(r): reps.append(r)
	G.day_started.connect(cb); G.advance(mins, false, rest); G.day_started.disconnect(cb)
	if G.world: G.world.refresh()
	_close(p)
	for r in reps: if r.lines.size() > 0: await report("The Morning Post", r.lines, CORAL, "%s %d %s" % [G.date()[2], G.date()[0], G.date()[1]])
