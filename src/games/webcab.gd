class_name WebCab
extends Cab
## The same game in a browser: no cabinet and nothing to lean on. The game fills the page, with a round spin icon, the stake between a minus and a plus,
## and everything else as an icon. Wide screens have them down the right like a phone held sideways, squarer ones along the bottom.
var own: Fruity; var ui: Control; var F := Rect2(); var R := {}; var turn_ := 0.0; var behind: MeshInstance3D
const HID := ["note", "games", "collect"]

func _init(sk: String, h: Color, draw_face: Callable, draw_sign: Callable) -> void:
	super(sk, h, draw_face, draw_sign)
	for i in range(1, root.get_child_count()): (root.get_child(i) as Node3D).visible = false
	ui = Control.new(); ui.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.draw.connect(_draw_ui); add_child(ui)
func _shell() -> void: pass
func back(tex: Texture2D) -> void: ## the same picture behind it all, out of focus and dark
	behind = _pane(Vector2(8.0, 5.0), Vector3(0, 0, -1.0), flat(Color(.36, .38, .52), tex)); (behind.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
func _aim() -> void:
	if cam == null: return
	var v := Vector2(size); var wide := v.x / v.y > 1.62; R = {}
	var pills: Array = btn.keys().filter(func(k): return _pill(k)); var extra := v.y * .085 if not pills.is_empty() else 0.0
	if wide:
		var h := minf(v.y * .90 - extra, (v.x * .76) / 1.6); F = Rect2(0, 0, h * 1.6, h); F.position = Vector2(v.x * .40 - F.size.x * .5, (v.y - extra - h) * .5); F.position.x = maxf(F.position.x, v.x * .015)
		var x := (F.end.x + v.x) * .5; var r := minf(v.y * .135, (v.x - F.end.x) * .30); R.go = [Vector2(x, v.y * .47), r]
		R.auto = [Vector2(x - r * .72, v.y * .215), r * .42]; R.info = [Vector2(x + r * .72, v.y * .215), r * .42]; R.stake = [Vector2(x, v.y * .76), r * .62]; R.less = [Vector2(x - r * 1.20, v.y * .76), r * .40]; R.more = [Vector2(x + r * 1.20, v.y * .76), r * .40]
	else:
		var top := v.y * .085; var h := minf(v.x * .98 / 1.6, v.y * .70 - extra); F = Rect2((v.x - h * 1.6) * .5, top, h * 1.6, h); var y := (F.end.y + extra + v.y) * .5; var r := minf((v.y - F.end.y - extra) * .43, v.x * .085)
		R.go = [Vector2(v.x * .5, y), r]; R.stake = [Vector2(v.x * .20, y), r * .72]; R.less = [Vector2(v.x * .20 - r * 1.38, y), r * .44]; R.more = [Vector2(v.x * .20 + r * 1.38, y), r * .44]; R.auto = [Vector2(v.x * .74, y), r * .52]; R.info = [Vector2(v.x * .88, y), r * .52]
	for i in pills.size(): var w := F.size.x / maxf(5.0, pills.size()); R[pills[i]] = [Vector2(F.get_center().x + (i - (pills.size() - 1) * .5) * w, F.end.y + extra * .52), Vector2(w * .90, extra * .78)]
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = v.y / F.size.y; var o := (F.get_center() - v * .5) / F.size.y; cam.transform = Transform3D(Basis(), Vector3(-o.x, o.y, 3.0))
	if ui: ui.size = v; ui.queue_redraw()
func _pill(k: String) -> bool: return not k in HID and not k in ["go", "stake", "less", "more", "auto", "info"]
func button(k: String, tx: String, _u: float, w: float, c: Color, big := false) -> void:
	if btn.has(k): btn[k].node.queue_free()
	var n := Node.new(); add_child(n); btn[k] = {node = n, col = c, tx = tx, on = true, down = 0.0, blink = false, w = w, big = big}; _aim()
func label(k: String, tx: String) -> void: if btn.has(k): btn[k].tx = tx
func _paying() -> bool: return own != null and own is Digi and btn.has("collect") and btn.collect.on and own.mode in ["won", "double", "ask"]
func hit(p: Vector2) -> String:
	if _paying() and R.has("auto") and p.distance_to(R.go[0] + _take()) < R.go[1] * .62: return "collect"
	for k: String in R:
		if not btn.has(k): continue
		if R[k][1] is Vector2:
			if Rect2(R[k][0] - R[k][1] * .5, R[k][1]).grow(6).has_point(p): return k
		elif k == "stake":
			if absf(p.x - R[k][0].x) < R[k][1] * 1.15 and absf(p.y - R[k][0].y) < R[k][1]: return k
		elif p.distance_to(R[k][0]) < R[k][1] * 1.18: return k
	return ""
func _take() -> Vector2: return Vector2(0, -R.go[1] * 1.75) if R.go[0].x > F.end.x else Vector2(R.go[1] * 1.75, 0)
func _process(d: float) -> void:
	t += d; shake = maxf(0.0, shake - d * 2.6); win_lit = maxf(0.0, win_lit - d); root.position = Vector3(sin(t * 61.0), sin(t * 47.0), 0) * .006 * shake
	for k in btn: btn[k].down = maxf(0.0, btn[k].down - d * 5.5)
	turn_ += d * (7.0 if own and own.busy else .35); ui.queue_redraw()
func _tx(s: String, p: Vector2, z: float, c := Color("fff6da"), wide := 0.0) -> void:
	var f: Font = UI.F_TITLE; var zi := maxi(6, int(z)); var l := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, zi).x
	if wide > 0.0 and l > wide: zi = maxi(6, int(zi * wide / l)); l = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, zi).x
	ui.draw_string(f, p + Vector2(-l * .5, zi * .36), s, HORIZONTAL_ALIGNMENT_LEFT, -1, zi, c)
func _disc(k: String, o: Vector2, r: float, c: Color) -> float:
	var b: Dictionary = btn[k]; r *= 1.0 - .09 * sin(clampf(b.down, 0, 1) * PI); var a := 1.0 if b.on else .40
	ui.draw_circle(o + Vector2(0, r * .07), r * 1.04, Color(0, 0, 0, .45 * a), true, -1, true); ui.draw_circle(o, r, Color(c.darkened(.35), a), true, -1, true); ui.draw_circle(o - Vector2(0, r * .03), r * .93, Color(c, a), true, -1, true); ui.draw_arc(o, r * .985, 0, TAU, 64, Color(1, 1, 1, .55 * a), maxf(1.5, r * .035), true); return r
func _draw_ui() -> void:
	if own == null or own.s == null or not R.has("go"): return
	var ink := Color("0b1226"); var v := Vector2(size); var wide: bool = R.go[0].x > F.end.x
	ui.draw_rect(F.grow(v.y * .004), Color(1, 1, 1, .30), false, maxf(1.5, v.y * .004))
	if not wide: _tx(String(own.s.m.name), Vector2(v.x * .36, v.y * .043), v.y * .040, Color("ffe28a"), v.x * .6)
	# spin
	if btn.has("go"):
		var auto: int = own.auto_; var tx: String = btn.go.tx; var go_ := Color("24b563") if auto <= 0 else Color("e2483f"); var o: Vector2 = R.go[0]; var puls: float = 1.0 + (.03 * sin(t * 4.0) if not own.busy else 0.0); ui.draw_circle(o, float(R.go[1]) * 1.13 * puls, Color(1, 1, 1, .13), true, -1, true); var r := _disc("go", o, R.go[1], go_)
		if auto > 0: ui.draw_rect(Rect2(o - Vector2(.24, .42) * r, Vector2(.48, .48) * r), Color.WHITE); _tx("%d LEFT" % auto, o + Vector2(0, r * .44), r * .26, Color.WHITE)
		elif not tx in ["START", "SPIN"]: _tx(tx, o, r * .52, Color.WHITE, r * 1.5)
		else:
			for i in 2: # two arrows chasing each other round
				var a0 := turn_ + PI * i; var a1 := a0 + PI * .70; var q := r * .52; ui.draw_arc(o, q, a0, a1, 28, Color.WHITE, r * .135, true)
				var e := o + Vector2.from_angle(a1) * q; var f := Vector2.from_angle(a1 + PI * .5); var n := Vector2.from_angle(a1); ui.draw_colored_polygon(PackedVector2Array([e + n * r * .20, e + f * r * .30, e - n * r * .20]), Color.WHITE)
			
	if btn.has("stake"):
		var o: Vector2 = R.stake[0]; var r: float = R.stake[1]; var a := 1.0 if btn.stake.on else .5; var sb := StyleBoxFlat.new(); sb.bg_color = Color(ink, .85); sb.set_corner_radius_all(int(r * .4)); sb.set_border_width_all(maxi(1, int(r * .05))); sb.border_color = Color(1, 1, 1, .35); ui.draw_style_box(sb, Rect2(o - Vector2(r * 1.12, r * .68), Vector2(r * 2.24, r * 1.36)))
		_tx("STAKE", o - Vector2(0, r * .36), r * .30, Color(.66, .76, .92, a)); _tx(G.gbp(own.stake()), o + Vector2(0, r * .18), r * .56, Color(1, .96, .85, a), r * 1.9)
	for k in ["less", "more"]: if btn.has(k): var r := _disc(k, R[k][0], R[k][1], Color("f2b51c")); var o: Vector2 = R[k][0]; var c := Color(ink, 1.0 if btn[k].on else .5); ui.draw_rect(Rect2(o - Vector2(.46, .10) * r, Vector2(.92, .20) * r), c); if k == "more": ui.draw_rect(Rect2(o - Vector2(.10, .46) * r, Vector2(.20, .92) * r), c)
	if btn.has("auto"): var r := _disc("auto", R.auto[0], R.auto[1], Color("2f7fd6")); var o: Vector2 = R.auto[0]; ui.draw_colored_polygon(PackedVector2Array([o + Vector2(-.26, -.38) * r, o + Vector2(.42, 0) * r, o + Vector2(-.26, .38) * r]), Color.WHITE); _tx("AUTO", o + Vector2(0, r * 1.38), r * .46)
	if btn.has("info"): var r := _disc("info", R.info[0], R.info[1], Color("5d6b86")); _tx("i", R.info[0], r * 1.15, Color.WHITE); _tx("PAYS", R.info[0] + Vector2(0, r * 1.38), r * .46)
	for k: String in R:
		if not R[k][1] is Vector2: continue
		var b: Dictionary = btn[k]; var z: Vector2 = R[k][1]; var on: bool = b.on and (not b.blink or fmod(t, .5) < .32); var sb := StyleBoxFlat.new(); sb.bg_color = Color(b.col) if on else Color("2a3348"); sb.set_corner_radius_all(int(z.y * .42)); ui.draw_style_box(sb, Rect2(R[k][0] - z * .5, z)); _tx(b.tx, R[k][0], z.y * .50, ink if on and Color(b.col).get_luminance() > .5 else Color(1, 1, 1, 1.0 if b.on else .45), z.x * .88)
	if _paying(): var o: Vector2 = R.go[0] + _take(); var r: float = R.go[1] * .56; _disc("collect", o, r, Color("f2b51c")); _tx("TAKE", o, r * .50, ink)
