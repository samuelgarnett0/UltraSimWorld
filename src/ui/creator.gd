class_name Creator
extends Control
## Character creator. The same screen runs the barber and the clothes shop with fewer tabs.

signal done(ok: bool)
const TABS := {
	BODY = [["seg", "sex", ["Him", "Her"]], ["sl", "height", "Height"], ["sl", "weight", "Weight"], ["sl", "muscle", "Muscle"], ["sw", "skin", "Skin", "SKINS"], ["st", "voice", "Voice", "VOICE_N"]],
	FACE = [["st", "eyes", "Eyes", "EYE_N"], ["sw", "eye_col", "Eye colour", "EYES"], ["st", "brow", "Brows", "BROW_N"], ["sl", "jaw", "Jaw"], ["sl", "mouth", "Mouth"], ["st", "detail", "Details", "DETAIL_N"], ["st", "makeup", "Make-up", "MAKEUP_N"], ["st", "glasses", "Glasses", "GLASS_N"]],
	HAIR = [["st", "hair", "Style", "HAIR_N"], ["sw", "hair_col", "Colour", "HAIRS"], ["st", "beard", "Beard", "BEARD_N"]],
	TOP = [["st", "top", "Top", "TOP_N"], ["sw", "top_col", "Main colour", "CLOTH"], ["sw", "top_col2", "Second colour", "CLOTH"], ["st", "hat", "Headwear", "HAT_N"], ["sw", "hat_col", "Hat colour", "CLOTH"]],
	BOTTOM = [["st", "legs", "Bottoms", "LEG_N"], ["sw", "legs_col", "Colour", "CLOTH"], ["st", "shoes", "Shoes", "SHOE_N"], ["sw", "shoes_col", "Shoe colour", "CLOTH"]]}
var look := {}; var tabs := []; var tab := 0; var ok_t := "DONE"; var st: UI.Stage; var bd: UI.Backdrop; var body: VBoxContainer; var sc: ScrollContainer; var spin := .35; var drag := false; var dirty := false; var close := 0.0; var tb := []; var over := false

static func open(l: Dictionary, kind := "all", ok := "DONE"):
	## Returns the finished look, or null if they backed out.
	if not UI.auto.is_empty(): UI.auto.pop_front(); await UI.get_tree().process_frame; return l.duplicate()
	var c := Creator.new(); c.look = l.duplicate(); c.ok_t = ok; c.tabs = {hair = ["HAIR"], clothes = ["TOP", "BOTTOM"]}.get(kind, ["BODY", "FACE", "HAIR", "TOP", "BOTTOM"]); UI._open(c); c._setup(kind); Au.play("open")
	var r: bool = await c.done; var out = c.look if r else null; UI._close(c); return out

func _setup(kind: String) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP; bd = UI.Backdrop.new(); bd.set_anchors_preset(Control.PRESET_FULL_RECT); bd.title = {all = "Who are you?", hair = "Fade Away", clothes = "New outfit"}[kind]; bd.plain = true; bd.hue = UI.CORAL if kind == "all" else UI.TEAL; bd.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bd)
	st = UI.Stage.new(look); add_child(st); body = VBoxContainer.new(); sc = ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.scroll_deadzone = 14; sc.get_v_scroll_bar().modulate.a = 0; sc.add_child(body); body.size_flags_horizontal = Control.SIZE_EXPAND_FILL; body.add_theme_constant_override("separation", 7); add_child(sc)
	for i in tabs.size():
		var b := UI.Btn.new(tabs[i]); b.big = 24; var k := i; b.pressed.connect(func(): tab = k; Au.play("ok"); _fill()); add_child(b); tb.append(b)
	var d := UI.Btn.new(ok_t); d.col = UI.ACID; d.big = 34; d.pressed.connect(func(): _end(true)); d.name = "ok"; add_child(d)
	var r := UI.Btn.new("RANDOM"); r.big = 25; r.col = UI.TEAL; r.name = "rnd"; r.pressed.connect(_random); add_child(r); r.visible = kind == "all"
	UI._back(self, func(): _end(false)); resized.connect(_place); _fill(); _place.call_deferred()
func _end(v: bool) -> void:
	if over: return
	over = true; Au.play("ok" if v else "back"); done.emit(v)
func _place() -> void:
	var s := size; var m := UI.margin(); var lw := s.x * .56 - m
	for i in tb.size(): tb[i].size = Vector2(lw / tb.size() + 6, 50); tb[i].position = Vector2(m + i * lw / tb.size(), 104)
	sc.position = Vector2(m, 164); sc.size = Vector2(lw, s.y - 178); st.size = Vector2(s.x * .44, s.y * .98); st.position = Vector2(s.x * .56, s.y * .01)
	get_node("ok").size = Vector2(230, 66); get_node("ok").position = Vector2(s.x - m - 230, s.y - 82); get_node("rnd").size = Vector2(150, 52); get_node("rnd").position = Vector2(s.x - m - 390, s.y - 74)
func _random() -> void:
	var r := RandomNumberGenerator.new(); r.randomize(); var x: int = look.sex; look = Look.random(r); look.sex = x
	if x == 1: look.beard = 0
	dirty = true; Au.play("ok"); _fill()

func _fill() -> void:
	for c in body.get_children(): body.remove_child(c); c.queue_free()
	for i in tb.size(): tb[i].col = UI.ACID if i == tab else UI.PAPER; tb[i].queue_redraw()
	st.frame(tabs[tab] in ["FACE", "HAIR"])
	for r in TABS[tabs[tab]]:
		if r[1] == "beard" and look.sex == 1 and tabs.size() > 1: continue
		match r[0]:
			"seg": var h := HBoxContainer.new(); body.add_child(h); _segs(h, r)
			"sl": _slider(r)
			"st": _stepper(r)
			"sw": _swatch(r)
func _segs(h: HBoxContainer, r: Array) -> void:
	for i in r[2].size():
		var b := UI.Btn.new(r[2][i].to_upper()); b.col = UI.ACID if look[r[1]] == i else UI.PAPER; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; var k: int = i
		b.mouse_filter = Control.MOUSE_FILTER_PASS; b.pressed.connect(func(): look[r[1]] = k; look.beard = 0 if k == 1 else look.beard; look.hair = (8 if k == 1 else 2); dirty = true; Au.play("ok"); _fill()); h.add_child(b)
class Bar extends Control: ## slanted slider that shares touches with the scroll list
	var nm := ""; var v := .5; signal moved(x: float)
	func _init(n: String, x: float) -> void: nm = n; v = x; custom_minimum_size = Vector2(100, 58); mouse_filter = Control.MOUSE_FILTER_STOP
	func _gui_input(e: InputEvent) -> void:
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventMouseMotion and e.button_mask): v = clampf((e.position.x - 190) / (size.x - 230), 0, 1); moved.emit(v); queue_redraw(); accept_event()
	func _draw() -> void:
		var w := size.x - 230; UI.slab(self, Rect2(0, 4, size.x - 16, 48), Color(UI.INK, .85), 10); draw_string(UI.F_TITLE, Vector2(24, 38), nm.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 25, UI.PAPER); UI.slab(self, Rect2(190, 24, w, 10), Color(UI.PAPER, .25), 3); UI.slab(self, Rect2(190, 24, maxf(8, w * v), 10), UI.CORAL, 3); UI.star(self, Vector2(190 + w * v, 28), 20, UI.ACID, .2)
func _slider(r: Array) -> void:
	var b := Bar.new(r[2], look[r[1]]); b.moved.connect(func(x): look[r[1]] = x; dirty = true); body.add_child(b)
func _stepper(r: Array) -> void:
	var names: Array = _const(r[3]); var h := HBoxContainer.new(); body.add_child(h); var mid := UI.Btn.new(names[look[r[1]]].to_upper(), r[2]); mid.big = 27; mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL; mid.mouse_filter = Control.MOUSE_FILTER_PASS
	var go := func(d: int):
		look[r[1]] = posmod(look[r[1]] + d, names.size())
		if r[1] == "hat" and look.hat == 7: look.hat = posmod(7 + d, names.size()) # police issue only
		mid.t = names[look[r[1]]].to_upper(); mid.queue_redraw(); dirty = true; Au.play("tick")
	var a := UI.Btn.new("<"); a.custom_minimum_size = Vector2(84, 62); a.col = UI.TEAL; a.big = 36; a.pressed.connect(func(): go.call(-1)); h.add_child(a); h.add_child(mid); mid.pressed.connect(func(): go.call(1)); var b := UI.Btn.new(">"); b.custom_minimum_size = Vector2(84, 62); b.col = UI.TEAL; b.big = 36; b.pressed.connect(func(): go.call(1)); h.add_child(b)
static func _const(n: String) -> Array: return {SKINS = Look.SKINS, HAIRS = Look.HAIRS, EYES = Look.EYES, CLOTH = Look.CLOTH, HAIR_N = Look.HAIR_N, TOP_N = Look.TOP_N, LEG_N = Look.LEG_N, SHOE_N = Look.SHOE_N, HAT_N = Look.HAT_N, GLASS_N = Look.GLASS_N, BEARD_N = Look.BEARD_N, EYE_N = Look.EYE_N, BROW_N = Look.BROW_N, DETAIL_N = Look.DETAIL_N, MAKEUP_N = Look.MAKEUP_N, VOICE_N = Look.VOICE_N}[n]
class Swatch extends Control:
	var cols := []; var sel := 0; var nm := ""; signal picked(i: int)
	func per() -> int: return maxi(1, int((size.x - 30) / 58))
	func _init(n: String, c: Array, s: int) -> void: nm = n; cols = c; sel = s; mouse_filter = Control.MOUSE_FILTER_PASS; resized.connect(func(): custom_minimum_size.y = 36 + ceil(float(cols.size()) / per()) * 50)
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			var i := int((e.position.y - 30) / 50) * per() + int((e.position.x - 10) / 58)
			if e.position.y > 30 and i >= 0 and i < cols.size(): sel = i; picked.emit(i); queue_redraw()
	func _draw() -> void:
		draw_string(UI.F_TITLE, Vector2(8, 22), nm.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UI.PAPER)
		for i in cols.size():
			var p := Vector2(10 + (i % per()) * 58, 32 + int(i / per()) * 50)
			if i == sel: UI.slab(self, Rect2(p - Vector2(5, 5), Vector2(60, 52)), UI.ACID, 10)
			UI.slab(self, Rect2(p, Vector2(50, 42)), Color(cols[i]), 9, Color(0, 0, 0, .5), Vector2(3, 3))
func _swatch(r: Array) -> void:
	var s := Swatch.new(r[2], _const(r[3]), look[r[1]]); s.custom_minimum_size.y = 140; s.picked.connect(func(i): look[r[1]] = i; dirty = true; Au.play("tick")); body.add_child(s)
func _gui_input(e: InputEvent) -> void: if e is InputEventMouseMotion and e.button_mask and e.position.x > size.x * .56: spin -= e.relative.x * .012
func _process(d: float) -> void:
	if not st: return
	if dirty: dirty = false; st.h.build(look); st.frame(tabs[tab] in ["FACE", "HAIR"])
	st.h.rotation.y = lerp_angle(st.h.rotation.y, spin, 1.0 - exp(-d * 10))
