class_name Amount
extends Control
## How much? A number pad for putting in any sum at once. `await Amount.ask("Put money in", 340.0)` gives the sum, or -1 for never mind.
signal done(v: float)
var title := ""; var most := 0.0; var least := .1; var sub := ""; var s := ""; var keys := []; var panel := Rect2(); var bad := 0.0; var t := 0.0
static func ask(ti: String, most_: float, least_ := .1, sub_ := "") -> float:
	if not UI.auto.is_empty(): return float(UI.auto.pop_front())
	var a := Amount.new(); a.title = ti; a.most = floorf(most_ * 100.0 + .01) / 100.0; a.least = least_; a.sub = sub_; a.mouse_filter = Control.MOUSE_FILTER_STOP; UI._open(a); a.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); a._lay(); a.resized.connect(a._lay)
	var v: float = await a.done; UI._close(a); return v
func val() -> float: return s.to_float()
func _lay() -> void:
	for q in get_children(): q.queue_free()
	var z := UI.size() if size.x < 10.0 else size; var k := clampf(z.y / 720.0, .7, 1.4); var w := minf(760.0 * k, z.x - UI.margin() * 2.0); var h := minf(560.0 * k, z.y - 24.0); panel = Rect2((z - Vector2(w, h)) * .5, Vector2(w, h)); var x := panel.position.x + w * .46; var y := panel.position.y + 22 * k; var cw := (w * .54 - 22 * k) / 3.0; var ch := (h - 44 * k) / 5.0
	var put := func(tx: String, r: Rect2, f: Callable, c: Color, big: float) -> void: var b := UI.Btn.new(tx); b.big = int(big); b.col = c; b.pressed.connect(f); add_child(b); b.position = r.position; b.size = r.size
	for i in 12: var q: String = ["1", "2", "3", "4", "5", "6", "7", "8", "9", ".", "0", "DEL"][i]; put.call(q, Rect2(x + (i % 3) * cw, y + (i / 3) * ch, cw, ch), _key.bind(q), UI.PAPER, 30 * k)
	put.call("PUT IT IN", Rect2(x, y + ch * 4, cw * 2, ch), _ok, UI.ACID, 26 * k); put.call("NO", Rect2(x + cw * 2, y + ch * 4, cw, ch), func(): done.emit(-1.0), UI.CORAL, 26 * k)
	var l: Array = [10.0, 50.0, 100.0, 500.0].filter(func(v): return v <= most and v >= least); l = l.slice(-3); var ql := l.map(func(v): return [G.gbp(v), v]); ql.append(["HALF", floorf(most * .5)]); ql.append(["ALL OF IT", most]); var qw := (w * .46 - 34 * k) / 2.0; var qh := minf(ch * .78, 62 * k); var y1 := panel.end.y - 20 * k - qh * ceilf(ql.size() / 2.0)
	for i in ql.size(): var v: float = ql[i][1]; put.call(ql[i][0], Rect2(panel.position.x + 18 * k + (i % 2) * qw, y1 + (i / 2) * qh, qw, qh), func(): s = ("%.2f" % v).trim_suffix(".00"); Au.play("tick"); queue_redraw(), UI.PAPER, 21 * k)
	queue_redraw()
func _key(q: String) -> void:
	if q == "DEL": s = s.left(-1)
	elif q == ".": s += "." if not s.contains(".") else ""
	elif s.length() < 9 and not (s.contains(".") and s.get_slice(".", 1).length() >= 2): s = q if s == "0" else s + q
	if val() > most: s = ("%.2f" % most).trim_suffix(".00"); bad = .5
	queue_redraw()
func _ok() -> void:
	if val() < least or val() > most + .001: bad = .5; Au.play("no"); queue_redraw(); return
	done.emit(snappedf(val(), .01))
func _process(d: float) -> void: if bad > 0.0: bad -= d; queue_redraw()
func _unhandled_key_input(e: InputEvent) -> void:
	if not e.is_pressed(): return
	if e is InputEventKey: var c := char(e.unicode); if c in "0123456789." and c != "": _key(c)
	if e is InputEventKey and e.keycode == KEY_BACKSPACE: _key("DEL")
	elif e is InputEventKey and e.keycode in [KEY_ENTER, KEY_KP_ENTER]: _ok()
func _draw() -> void:
	var k := clampf(size.y / 720.0, .7, 1.4); draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, .62)); UI.bar(self, panel, Color(.02, .03, .05, .97), 1, UI.ACID, .05); var x := panel.position.x + 24 * k; var y := panel.position.y
	draw_string(UI.F_TITLE, Vector2(x, y + 52 * k), title.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, panel.size.x * .44, int(30 * k), Color.WHITE)
	draw_multiline_string(UI.F_BODY, Vector2(x, y + 82 * k), sub if sub != "" else "You've got %s" % G.gbp(most), HORIZONTAL_ALIGNMENT_LEFT, panel.size.x * .42, int(19 * k), 2, Color("b9c6d2"))
	var z := 60.0 * k; var tx := "£" + (s if s != "" else "0"); while z > 24.0 and UI.F_TITLE.get_string_size(tx, 0, -1, int(z)).x > panel.size.x * .41: z -= 4.0
	draw_string(UI.F_TITLE, Vector2(x, y + 182 * k), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z), UI.CORAL if bad > 0.0 else UI.ACID); draw_rect(Rect2(x, y + 196 * k, panel.size.x * .41, 3), Color(1, 1, 1, .25))
