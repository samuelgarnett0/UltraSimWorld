class_name Store
extends Control
## Buying anything, anywhere: the list on one half of the screen, and on the other the shop itself, out of focus, with the thing you are
## looking at turning slowly in front of it. Stays open while you buy:   var s := Store.open("Bakery", "...");  while true: var i := await s.pick(items); ...;  s.shut()
## An item: {t name, sub one line, m model (see Turn), right price, tags ["+20 food", ...], off, tick, n how many are in the basket, col}
signal got(i: int)
static var last: ImageTexture # the picture behind, in case one shop screen opens out of another
var title := ""; var sub := ""; var hue := UI.TEAL; var items := []; var at := 0; var turn: Turn; var list: VBoxContainer; var sc: ScrollContainer; var btns := []; var buy: UI.Btn; var back: UI.Btn; var extra := []; var more := []; var t := 0.0; var foot := ""; var bg: TextureRect; var verb := "BUY"; var blurb: Label; var shelf: UI.Btn; var racked := false; var stocked := []; var fin := ""

static func open(a: String, b := "", h := UI.TEAL) -> Store:
	var s := Store.new(); s.title = a; s.sub = b; s.hue = h
	if not UI.auto.is_empty(): return s
	s.modulate.a = 0.0; var over: bool = UI.depth == 0; UI._open(s); s.set_meta("opening", true)
	if over: s._snap()
	else: s._ready_now()
	return s
func _snap() -> void: # one still picture of the shop, made small and soft. Nothing behind it has to be drawn again until you leave
	await RenderingServer.frame_post_draw
	if not is_instance_valid(self): return
	var im := get_viewport().get_texture().get_image()
	if im and im.get_width() > 8: last = soft(im)
	_ready_now()
static func soft(im: Image) -> ImageTexture: ## the same picture, out of focus
	im.convert(Image.FORMAT_RGB8); var w := im.get_width(); var h := im.get_height()
	while im.get_width() > 260: im.shrink_x2()
	im.resize(maxi(8, 44 * w / maxi(w, h)), maxi(8, 44 * h / maxi(w, h)), Image.INTERPOLATE_BILINEAR); im.resize(im.get_width() * 6, im.get_height() * 6, Image.INTERPOLATE_CUBIC); return ImageTexture.create_from_image(im)
func _ready_now() -> void:
	set_meta("covers", true); modulate.a = 1.0
	if not UI.hush: UI.shush(); set_meta("held", true)
	bg = TextureRect.new(); bg.texture = last; bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.show_behind_parent = true; bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bg); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	turn = Turn.new(); add_child(turn); turn.chose.connect(_from_shelf); shelf = UI.Btn.new("THE SHELF"); shelf.visible = false; shelf.pressed.connect(_to_shelf); add_child(shelf)
	sc = ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.scroll_deadzone = 14; sc.get_v_scroll_bar().modulate.a = 0; add_child(sc); list = VBoxContainer.new(); list.size_flags_horizontal = Control.SIZE_EXPAND_FILL; list.add_theme_constant_override("separation", 4); sc.add_child(list)
	blurb = UI.label("", UI.F_BODY, 19, UI.PAPER, true); add_child(blurb)
	buy = UI.Btn.new("BUY"); buy.col = UI.ACID; buy.pressed.connect(func(): if not items.is_empty() and not items[at].get("off", false) and not _poor(items[at]): got.emit(at)); add_child(buy)
	back = UI.Btn.new("LEAVE IT"); back.pressed.connect(func(): got.emit(-1)); add_child(back)
	_place(); if not items.is_empty(): _fill()
	Au.play("open")
func _place() -> void:
	if sc == null: return
	var s := size if size.x > 8 else UI.size(); var m := UI.margin(); var half := s.x * .5
	sc.position = Vector2(m, 124); sc.size = Vector2(half - m - 14, s.y - 124 - 84); back.position = Vector2(m, s.y - 74); back.size = Vector2(190, 60)
	var sy := minf((half - 30.0) / 1.302, s.y * .64); turn.size = Vector2(sy * 1.302, sy); turn.position = Vector2(half + (half - turn.size.x) * .5 + 8, maxf(4.0, s.y * .33 - sy * .5)); var y := _namey(); shelf.size = Vector2(176, 50); shelf.position = Vector2(s.x - m - 176, 22)
	if racked: turn.size = Vector2(half - 16, s.y - 190); turn.position = Vector2(half + 12, 88)
	blurb.position = Vector2(half + 40, y + 74); blurb.size = Vector2(half - 80, 60); buy.size = Vector2(minf(330, half - 60), 70); buy.position = Vector2(s.x - UI.margin() - buy.size.x, s.y - 84)
	_line_up()
func _line_up() -> void: ## the extra buttons that are showing: beside the main one if they fit, or on a row above it
	if buy == null: return
	var s := size if size.x > 8 else UI.size(); var half := s.x * .5; var on := more.filter(func(b): return b.visible); var n := on.size(); if n == 0: return
	var room := buy.position.x - half - 24.0; var up := room < n * 176.0; var bw := minf(230.0, (half - 60.0) / n - 8.0) if up else 170.0
	for i in n: var b: UI.Btn = on[i]; b.size = Vector2(bw, 56); b.position = Vector2(s.x - UI.margin() - (n - i) * (bw + 8.0) + 8.0, s.y - 152) if up else Vector2(half + 24 + i * 176, s.y - 78)
func _namey() -> float: return turn.position.y + turn.size.y + 6.0
func _notification(w: int) -> void: if w == NOTIFICATION_RESIZED: _place()
## Shows these items and waits: the number of the one bought, -1 to leave, or -2, -3 ... for the extra buttons
func pick(its: Array, o := {}) -> int:
	if not UI.auto.is_empty(): var a = UI.auto.pop_front(); await UI.get_tree().process_frame; return a if a is int else -1
	if not is_inside_tree(): return -1
	while bg == null: await UI.get_tree().process_frame
	items = its; if o.get("buy", false): for q in items: if str(q.get("right", "")).begins_with("£"): q.cost = str(q.right).substr(1).replace(",", "").to_float()
	foot = o.get("foot", ""); verb = o.get("verb", "BUY"); if o.has("at"): at = o.at
	at = clampi(at, 0, maxi(0, items.size() - 1)); back.t = o.get("leave", "LEAVE"); back.queue_redraw()
	if extra != o.get("more", []):
		extra = o.get("more", []); for b in more: b.queue_free()
		more = []
		for i in extra.size(): var b := UI.Btn.new(extra[i]); b.pressed.connect(func(): got.emit(-2 - i)); add_child(b); more.append(b)
		_place()
	fin = o.get("fin", ""); _restock(o.get("rack", true)); _fill(); return await got
func _restock(ok: bool) -> void: ## everything on one shelf, to look along before looking at any one thing
	var now := items.map(func(q): return str(q.get("m", "")) + str(q.get("right", ""))); if now == stocked: return
	var first := stocked.is_empty(); stocked = now
	if not ok or not Turn.rackable(items): racked = false; shelf.visible = false; turn.show_rack(false); _place(); return
	turn.stock(items, fin if fin != "" else Turn.finish(G.world.in_key if G.world else "")); if first: racked = true
	turn.show_rack(racked, at); _place()
func _from_shelf(i: int) -> void:
	if i >= items.size(): return
	Au.play("tick"); racked = false; turn.show_rack(false); turn.what = "?"; at = i; t = maxf(t, 1.0); _place(); _fill(); sc.ensure_control_visible(btns[at])
func _to_shelf() -> void: racked = true; turn.show_rack(true, at); _place(); _look(); Au.play("back")
func shut() -> void: if is_inside_tree(): UI._close(self)
func _fill() -> void:
	var same: bool = btns.size() == items.size()
	if not same:
		for b in btns: b.queue_free()
		btns = []
		for i in items.size(): var b := UI.Btn.new(); b.mouse_filter = Control.MOUSE_FILTER_PASS; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.big = 24; b.custom_minimum_size = Vector2(120, 70); b.pressed.connect(_tap.bind(i)); list.add_child(b); btns.append(b)
	for i in items.size():
		var it: Dictionary = items[i]; var b: UI.Btn = btns[i]; b.t = (it.t as String).to_upper(); b.right = it.get("right", ""); b.sub = it.get("sub", ""); b.off = it.get("off", false); b.tick = it.get("tick", false) or int(it.get("n", 0)) > 0
		if int(it.get("n", 0)) > 0: b.right = "x%d   %s" % [it.n, b.right]
		b.lit = i == at and not racked; b.col = it.get("col", UI.PAPER); b.poor = _poor(it); b.queue_redraw()
	_look()
static func _poor(it: Dictionary) -> bool: return float(it.get("cost", 0.0)) > 0.0 and not G.can_pay(it.cost) ## he can look, but he can't have it
func _tap(i: int) -> void:
	if racked: _from_shelf(i); return
	if at == i and not items[i].get("off", false) and not _poor(items[i]) and t > .3: got.emit(i); return # a second tap on the same thing buys it
	at = i; t = maxf(t, 1.0); for j in btns.size(): btns[j].lit = j == at; btns[j].queue_redraw()
	_look()
func _look() -> void:
	if items.is_empty(): turn.show_it(""); buy.visible = false; blurb.text = ""; shelf.visible = false; return
	for i in more.size(): more[i].visible = _fits(str(extra[i]).get_slice(" ", 0))
	_line_up()
	shelf.visible = turn.rack != null and not racked and Turn.rackable(items)
	if racked: buy.visible = false; blurb.text = ""; queue_redraw(); return
	var it: Dictionary = items[at]; turn.show_it(it.get("m", "")); buy.visible = true; buy.off = it.get("off", false) or _poor(it); buy.t = "CAN'T AFFORD IT" if _poor(it) else it.get("verb", verb); buy.right = it.get("right", ""); buy.queue_redraw(); var inf: String = it.get("info", ""); blurb.text = inf if inf != it.get("sub", "") else "" # never the same words twice
	queue_redraw()
func _fits(w: String) -> bool: ## is this extra button any use for what he's looking at?
	if not w in ["SLIP", "PUT", "UP"]: return true
	if racked: return false
	var it: Dictionary = items[at]; if w == "SLIP" and it.get("open", false): return false # nobody hides a sofa, or a plate of chips behind a counter
	return int(it.get("n", 0)) > 0 if w == "PUT" else not it.get("off", false) and it.get("right", "") != "FREE"
static var _sh: GradientTexture2D
static func _shade() -> Texture2D: # the soft shadow under whatever is turning
	if _sh == null: _sh = GradientTexture2D.new(); _sh.fill = GradientTexture2D.FILL_RADIAL; _sh.fill_from = Vector2(.5, .5); _sh.fill_to = Vector2(1.0, .5); _sh.width = 128; _sh.height = 128; var g := Gradient.new(); g.offsets = PackedFloat32Array([0.0, .45, 1.0]); g.colors = PackedColorArray([Color(0, 0, .03, .46), Color(0, 0, .03, .26), Color(0, 0, .03, 0)]); _sh.gradient = g
	return _sh
func _process(d: float) -> void: t += d; queue_redraw()
func _draw() -> void:
	if sc == null: return
	var s := size; var e := 1.0 - pow(1.0 - clampf(t * 3.4, 0, 1), 3); var half := s.x * .5; var sl := s.y * .10; var x := half * e
	draw_rect(Rect2(half, 0, half, s.y), Color(UI.NAVY, .18))
	draw_polygon(PackedVector2Array([Vector2(half, s.y * .55), Vector2(s.x, s.y * .55), s, Vector2(half, s.y)]), PackedColorArray([Color(UI.NAVY, 0), Color(UI.NAVY, 0), Color(UI.NAVY, .92), Color(UI.NAVY, .92)]))
	if not racked: var c := turn.position + turn.size * Vector2(.5, turn.low); var sw := turn.size.x * .78; draw_texture_rect(_shade(), Rect2(c - Vector2(sw, sw * .26) * .5, Vector2(sw, sw * .26)), false)
	draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(x + sl * .5, 0), Vector2(x - sl * .5, s.y), Vector2(0, s.y)]), Color(UI.NAVY, .97)); draw_colored_polygon(PackedVector2Array([Vector2(x + sl * .5, 0), Vector2(x + sl * .5 + 7, 0), Vector2(x - sl * .5 + 7, s.y), Vector2(x - sl * .5, s.y)]), UI.ACID)
	draw_polygon(PackedVector2Array([Vector2(0, s.y * .4), Vector2(x, s.y * .4), Vector2(x - sl * .4, s.y), Vector2(0, s.y)]), PackedColorArray([Color(hue, 0), Color(hue, 0), Color(hue.darkened(.2), .55), Color(hue.darkened(.4), .8)]))
	var fs := 40; while fs > 22 and UI.F_TITLE.get_string_size(title.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > half - UI.margin() - 60: fs -= 2
	UI.bar(self, Rect2(0, 20, (UI.margin() + UI.F_TITLE.get_string_size(title.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 44) * e, 56), Color(0, 0, 0, .97), 1, UI.ACID); UI.ransom(self, title.to_upper(), Vector2(UI.margin() + 4, 62), fs, 5, [UI.PAPER], clampf(t * 2.6, 0, 1))
	draw_string(UI.F_BOLD, Vector2(UI.margin() + 6, 108), sub, HORIZONTAL_ALIGNMENT_LEFT, half - UI.margin() - 40, 18, Color("a9dbe3"))
	var ft := foot if foot != "" else "Cash %s    Bank %s" % [G.gbp(G.s.cash), G.gbp(G.s.bank)]; draw_string(UI.F_BOLD, Vector2(UI.margin() + 204, s.y - 38), ft, HORIZONTAL_ALIGNMENT_LEFT, half - UI.margin() - 240, 18, UI.PAPER)
	if items.is_empty(): return
	if racked: UI.bar(self, Rect2(half + 44, 26, 366, 42), Color(0, 0, 0, .92), 1, Color(UI.ACID, .9)); draw_string(UI.F_BOLD, Vector2(half + 62, 54), "Tap something to take it down", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UI.PAPER); return
	var it: Dictionary = items[at]; var y := _namey(); var nm: String = str(it.get("head", it.t)).to_upper(); var ns := 34; while ns > 18 and UI.F_TITLE.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, ns).x > half - 90: ns -= 2
	UI.bar(self, Rect2(half + 24, y - 8, (UI.F_TITLE.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, ns).x + 50) * e, 44), Color(0, 0, 0, .92), 1, Color(UI.ACID, .9)); draw_string(UI.F_TITLE, Vector2(half + 40, y + 26), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, ns, UI.PAPER)
	var tx := half + 40.0
	for g: String in it.get("tags", []):
		var gw := UI.F_BOLD.get_string_size(g, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 20; if tx + gw > s.x - 20: break
		UI.slab(self, Rect2(tx, y + 44, gw, 25), Color(UI.CORAL if g.begins_with("-") else UI.TEAL, .92), 7); draw_string(UI.F_BOLD, Vector2(tx + 10, y + 62), g, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, UI.PAPER); tx += gw + 6
