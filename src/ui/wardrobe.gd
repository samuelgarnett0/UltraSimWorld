class_name Wardrobe
extends Control
## The changing room. Aethel stands in the shop (or at home) and every tap goes straight onto him: turn him with a finger, buy what you like, save whole outfits.
signal done
const PARTS := [["OUTFITS", ""], ["SAVED", ""], ["JACKET", "jacket"], ["PIPING", "trim"], ["T-SHIRT", "tee"], ["TROUSERS", "trousers"], ["TRAINERS", "trainers"], ["BAG", "bag"]]
var w: World; var shop := true; var hairdo := false; var was := {}; var fit := {}; var tab := 0; var tabs := []; var tiles := []; var scroll: ScrollContainer; var grid: GridContainer; var buy: UI.Btn; var keep: UI.Btn; var t := 0.0; var yaw := 0.0; var spin := 0.0; var over: Control; var quip := ""; var quip_t := 0.0; var drag := false; var origin := Vector3.ZERO; var back_to := Vector3.ZERO; var base_yaw := 0.0; var pop := 0.0

static func open(ww: World, in_shop := true, hair := false) -> void:
	if not UI.auto.is_empty(): return
	var m := Wardrobe.new(); m.w = ww; m.shop = in_shop; m.hairdo = hair; UI._open(m); Au.play("open"); await m.done; ww.cam_over = null; UI._close(m)
static func owned(k: String, i: int) -> bool: return i == 0 or int(G.s.look.get("fit", {}).get(k, 0)) == i or (G.s.get("own", []) as Array).has("%s%d" % [k, i]) or Look.FIT[k][i][2] == 0
static func cost(f: Dictionary) -> float: # only what is not already yours
	var c := 0.0
	for k in f: if not owned(k, int(f[k])): c += Look.FIT[k][int(f[k])][2]
	return snappedf(G.haggle(c), 1)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP; was = G.s.look.get("fit", {}).duplicate(); fit = was.duplicate(); var p := w.player; back_to = p.global_position; if shop and w.inside and w.inside.stage != null: p.global_position = World.IN + w.inside.stage
	origin = p.global_position; p.velocity = Vector3.ZERO; p.h.flex.stop(); p.h.hold(""); p.h.play("idle"); base_yaw = p.rotation.y; yaw = 0.0
	over = Control.new(); over.set_anchors_preset(Control.PRESET_FULL_RECT); over.mouse_filter = Control.MOUSE_FILTER_IGNORE; over.draw.connect(_paint); add_child(over)
	scroll = ScrollContainer.new(); scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; scroll.scroll_deadzone = 14; scroll.get_v_scroll_bar().modulate.a = 0; add_child(scroll); grid = GridContainer.new(); grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL; grid.add_theme_constant_override("h_separation", 8); grid.add_theme_constant_override("v_separation", 8); scroll.add_child(grid)
	if not hairdo:
		for i in PARTS.size(): var b := UI.Btn.new(PARTS[i][0]); b.big = 19; b.pressed.connect(_tab.bind(i)); add_child(b); tabs.append(b)
	buy = UI.Btn.new("WEAR IT"); buy.big = 25; buy.col = UI.ACID; buy.pressed.connect(_buy); add_child(buy); keep = UI.Btn.new("SAVE OUTFIT"); keep.big = 21; keep.pressed.connect(_keep); keep.visible = not hairdo; add_child(keep)
	UI._back(self, _leave); _cam(); _tab(0); _say("Mirror's there. Take your time. We shut at six." if shop else "Your own clothes. Mostly your own.")
func _say(s: String) -> void: quip = s; quip_t = 0.0
func _leave() -> void:
	G.s.look.fit = was; w.player.h.build(G.s.look); w.player.rotation.y = base_yaw; w.player.global_position = back_to; w.player.arm(); done.emit()
func _cam() -> void: # look for the side with the most room, then stand him left of the panel
	var p := origin; var best := 0.0; var dir := Vector3.BACK
	for i in 12: var d := Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 12.0); var hit := w.ray(p + Vector3(0, 1.2, 0), p + Vector3(0, 1.2, 0) + d * 5.0); var L: float = 5.0 if hit.is_empty() else (hit.position - p).length(); if L + d.z * .4 > best: best = L + d.z * .4; dir = d
	if shop and w.inside and w.inside.stage != null: dir = Vector3(-.12, 0, 1).normalized() if not hairdo else Vector3(.1, 0, 1).normalized(); best = 4.0
	var dist := clampf(best - .35, 1.9, 3.7) if not hairdo else 1.25; var side := dir.cross(Vector3.UP); var tgt := p + Vector3(0, .92 if not hairdo else 1.58, 0); var fv := 34.0 if dist > 3.0 else 44.0; if hairdo: fv = 30.0
	var hw := tan(deg_to_rad(fv * .5)) * dist * (size.x / maxf(1.0, size.y)); var sh := side * hw * (.38 if size.x > size.y * 1.15 else .30); var e := p + dir * dist + Vector3(0, 1.12 if not hairdo else 1.62, 0); w.cam_over = [Transform3D(Basis(), e - sh).looking_at(tgt - sh), fv]; base_yaw = atan2(-dir.x, -dir.z); w.player.rotation.y = base_yaw

func _tab(i: int) -> void: tab = i; Au.play("tick"); _fill()
func _fill() -> void:
	for c in grid.get_children(): c.queue_free()
	tiles = []; scroll.scroll_vertical = 0
	if hairdo: for i in Look.FIT.hair.size(): _tile("hair", i)
	elif tab == 0: for i in Look.OUTFITS.size(): _tile("*", i)
	elif tab == 1:
		var S: Array = G.s.get("outfits", [])
		for i in S.size(): _tile("+", i)
	else: for i in Look.FIT[PARTS[tab][1]].size(): _tile(PARTS[tab][1], i)
	for i in tabs.size(): tabs[i].col = UI.ACID if i == tab else UI.PAPER; tabs[i].queue_redraw()
func _tile(k: String, i: int) -> void:
	var b := Tile.new(); b.k = k; b.i = i; b.own = self; b.flat = true; b.focus_mode = Control.FOCUS_NONE; b.mouse_filter = Control.MOUSE_FILTER_PASS; b.custom_minimum_size = Vector2(150, 92); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for n in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]: b.add_theme_stylebox_override(n, StyleBoxEmpty.new())
	b.pressed.connect(_pick.bind(k, i)); grid.add_child(b); tiles.append(b)
func set_of(k: String, i: int) -> Dictionary:
	if k == "*": return Look.OUTFITS[i][2]
	if k == "+": return G.s.outfits[i][1]
	return {k: i}
func _pick(k: String, i: int) -> void:
	var f := set_of(k, i); for q in f: fit[q] = int(f[q])
	Au.play("whoosh", 1.25, -6); Au.play("ok"); pop = 1.0; spin = TAU; var l: Dictionary = G.s.look.duplicate(true); l.fit = fit.duplicate(); w.player.h.build(l)
	if k == "*": _say(Look.OUTFITS[i][1])
	elif k == "+": _say("An old favourite.")
	else: _say([["That's you, that is.", "Ooh. Bold.", "My ex had that. No, it's nice."], ["Hm. Turn round. ... Hm.", "Goes with your face.", "Very now. Whenever now is."]][randi() % 2].pick_random())
	w.player.h.flex.act(["dust", "roll", "nod", "stretch"].pick_random(), .8); w.player.h.express(["smirk", "smile", "think"].pick_random())
func _buy() -> void:
	var c := cost(fit); if c > 0 and not G.can_pay(c): UI.toast("You need " + G.gbp(c), UI.CORAL); Au.play("no"); return
	if c > 0: G.pay(c); G.add_xp("charisma", 15); G.s.needs.fun = minf(100, G.s.needs.fun + 12); Au.play("cash")
	if not G.s.has("own"): G.s.own = []
	for k in fit: var id := "%s%d" % [k, int(fit[k])]; if not G.s.own.has(id): G.s.own.append(id)
	was = fit.duplicate(); UI.toast("New threads." if c > 0 else "Changed.", UI.ACID); w.player.h.express("grin"); G.save(); _leave()
func _keep() -> void:
	if cost(fit) > 0: UI.toast("Buy it first, then save it.", UI.CORAL); Au.play("no"); return
	if not G.s.has("outfits"): G.s.outfits = []
	for o in G.s.outfits: if o[1].hash() == fit.hash(): UI.toast("Already saved."); return
	if G.s.outfits.size() >= 12: G.s.outfits.pop_front()
	var nm := "Outfit %d" % (G.s.outfits.size() + 1)
	for o in Look.OUTFITS: if o[2].keys().all(func(q): return int(o[2][q]) == int(fit.get(q, 0))): nm = o[0]
	G.s.outfits.append([nm, fit.duplicate()]); UI.toast("Saved: " + nm, UI.ACID); G.save(); if tab == 1: _fill()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton: drag = e.pressed
	elif e is InputEventMouseMotion and drag: yaw += e.relative.x * .011; spin = 0.0
func _panel() -> Rect2: var pw := clampf(size.x * .44, 430, 760); return Rect2(size.x - pw, 0, pw, size.y)
func _process(d: float) -> void:
	t += d; quip_t += d; pop = maxf(0.0, pop - d * 2.6); var st := minf(absf(spin), d * 8.5 * clampf(absf(spin) / 1.6, .25, 1.0)); spin -= st; if spin > 0.0 or st > 0.0: yaw += st
	w.player.rotation.y = base_yaw + yaw; w.player.global_position = origin; w.player.h.flex.aim = null
	var P := _panel(); var m := UI.margin(); var x := P.position.x + 26; var wd := P.size.x - 26 - m * .6; var y := 96.0
	if not hairdo:
		var n := 4; for i in tabs.size(): var b: UI.Btn = tabs[i]; b.size = Vector2(wd / n + 8, 44); b.position = Vector2(x + (i % n) * wd / n, y + (i / n) * 44)
		y += 96.0
	scroll.position = Vector2(x, y); scroll.size = Vector2(wd, size.y - y - 84); grid.columns = 2 if wd < 520 or tab == 0 and wd < 660 else 3; var c := cost(fit); buy.t = "WEAR IT" if c <= 0 else "BUY " + G.gbp(c); buy.off = c > 0 and not G.can_pay(c); buy.size = Vector2(wd * .54, 62); buy.position = Vector2(x + wd * .46, size.y - 74); keep.size = Vector2(wd * .46, 62); keep.position = Vector2(x, size.y - 74); buy.queue_redraw(); over.queue_redraw()
	if size != _ls: _ls = size; _cam()
var _ls := Vector2.ZERO
func _paint() -> void:
	var o := over; var P := _panel(); var e := 1.0 - pow(1.0 - clampf(t * 3.4, 0, 1), 3); var x := size.x - P.size.x * e; var m := UI.margin()
	o.draw_colored_polygon(PackedVector2Array([Vector2(x + 34, 0), Vector2(size.x + 2, 0), Vector2(size.x + 2, size.y), Vector2(x - 6, size.y)]), Color(0, 0, 0, .93)); o.draw_colored_polygon(PackedVector2Array([Vector2(x + 27, 0), Vector2(x + 34, 0), Vector2(x - 6, size.y), Vector2(x - 13, size.y)]), UI.ACID); UI.dots(o, Rect2(x + 60, size.y * .62, P.size.x, size.y * .4), Color(UI.TEAL, .16), 15)
	var ti := "THE BARBER'S CHAIR" if hairdo else ("CHANGING ROOM" if shop else "WARDROBE"); UI.bar(o, Rect2(0, 24, (m + UI.F_TITLE.get_string_size(ti, HORIZONTAL_ALIGNMENT_LEFT, -1, 38).x + 44) * e, 58), Color(0, 0, 0, .97), 1, UI.ACID); UI.ransom(o, ti, Vector2(m, 67), 38, 5, [UI.PAPER], clampf(t * 3.0, 0, 1))
	if quip_t < 5.0: # what the assistant makes of it
		var a := clampf(quip_t * 6, 0, 1) * clampf((5.0 - quip_t) * 3, 0, 1); var s := quip.substr(0, int(quip_t * 46)); var qw := UI.F_BODY.get_string_size(quip, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 44; UI.bar(o, Rect2(0, size.y - 66, minf(m + qw, x - 30), 40), Color(0, 0, 0, .90 * a), 1, Color(UI.ACID, a)); o.draw_string(UI.F_BODY, Vector2(m, size.y - 39), s, HORIZONTAL_ALIGNMENT_LEFT, x - 60 - m, 20, Color(UI.PAPER, a))
	if pop > 0.0: var c := Vector2(x * .5, size.y * .52); for i in 9: var an := i * TAU / 9.0 + .3; var r0 := size.y * (.30 + (1.0 - pop) * .16); o.draw_line(c + Vector2(cos(an), sin(an)) * r0, c + Vector2(cos(an), sin(an)) * (r0 + size.y * .10 * pop), Color(UI.ACID, pop), 5.0, true)
	if tab == 1 and not hairdo and G.s.get("outfits", []).is_empty(): o.draw_string(UI.F_BODY, Vector2(scroll.position.x + 8, scroll.position.y + 34), "Nothing saved yet. Buy a look, then save it here.", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, UI.MUTE)

class Tile extends Button:
	var k := ""; var i := 0; var own: Wardrobe; var h := 0.0
	func _process(d: float) -> void: h = lerpf(h, 1.0 if button_pressed else 0.0, 1.0 - exp(-d * 20)); queue_redraw()
	func _draw() -> void:
		if size.x < 60.0: return
		var f := own.set_of(k, i); var on: bool = f.keys().all(func(q): return int(own.fit.get(q, 0)) == int(f[q])); var nm: String = Look.OUTFITS[i][0] if k == "*" else (G.s.outfits[i][0] if k == "+" else Look.FIT[k][i][0]); var c := Wardrobe.cost(f); var r := Rect2(Vector2(2, 2), size - Vector2(4, 4)); var sk := 12.0
		var q := PackedVector2Array([r.position + Vector2(sk, 0), Vector2(r.end.x, r.position.y), r.end - Vector2(sk, 0), Vector2(r.position.x, r.end.y)]); draw_colored_polygon(q, Color("16222e").lerp(Color("1f4552"), h) if not on else Color("17414c")); var n := f.size(); var j := 0
		var cs := []
		for p in ["jacket", "trim", "tee", "trousers", "trainers", "bag", "hair"]: if f.has(p): cs.append(_col(p, int(f[p])))
		for col in cs: # swatches
			var a := r.position.x + sk + j * (r.size.x - sk) / cs.size(); var b := r.position.x + sk + (j + 1) * (r.size.x - sk) / cs.size(); var hh := r.size.y * .46; var dx := sk * .46
			if col[0].a > 0: draw_colored_polygon(PackedVector2Array([Vector2(a, r.position.y), Vector2(b, r.position.y), Vector2(b - dx, r.position.y + hh), Vector2(a - dx, r.position.y + hh)]), col[0])
			if col.size() > 1: for u in 4: var y := r.position.y + 5 + u * hh / 4.0; draw_line(Vector2(a - dx * u * .25 + 2, y), Vector2(b - dx * u * .25 - 2, y), col[1], 3.0 if n == 1 else 2.0)
			j += 1
		var pq := q.duplicate(); pq.append(q[0]); draw_polyline(pq, UI.ACID if on else Color(1, 1, 1, .14), 3.0 if on else 1.5, true); var fs := 18
		while fs > 11 and UI.F_BOLD.get_string_size(nm.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x - 26: fs -= 1
		draw_string(UI.F_BOLD, Vector2(r.position.x + 12, r.end.y - 28), nm.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.PAPER); draw_string(UI.F_BOLD, Vector2(r.position.x + 10, r.end.y - 9), "YOURS" if c <= 0 else G.gbp(c), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, UI.MUTE if c <= 0 else UI.ACID)
	func _col(p: String, n: int) -> Array:
		var e: Array = Look.FIT[p][n]
		if p == "hair": return [Color(e[1][0]) if e[1].size() == 2 else Color("26304a"), Color(e[1][1]) if e[1].size() == 2 else Color("5b7ba8")]
		var sl: int = {jacket = 0, trim = 2, tee = 3, trousers = 4, trainers = 5, bag = 10}[p]; var c := Color(0, 0, 0, 0) if e[1].get(sl, "x") == "" else Color(e[1].get(sl, Hero.colours()[sl])); return [c, Color(e[3][2], .8)] if e.size() > 3 else [c]
