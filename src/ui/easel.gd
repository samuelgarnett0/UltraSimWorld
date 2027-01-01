class_name Easel
extends Control
## Painting. Two ways to do it: block in a real view of the town, shape by shape, while the light goes and a bluebottle walks across the wet paint;
## or a blank canvas and whatever is in your head. Either way it can be sold afterwards.
signal done(q: float)
const VIEWS := [["Clock tower, early", "The seafront with nobody in the way"], ["The helter-skelter", "Red and white, and a queue"], ["St Mary Street at night", "All the lights but yours"], ["The last of the sun", "Umbrellas after teatime"], ["Bunting in the square", "It's up all year"], ["The Nothe light", "Red bands, pale evening"], ["Portland Bill", "Three towers of weather and one of brick"], ["Harbour, first thing", "Before the boats have any opinions"]]
const GW := 112; const GH := 84 # squares in the canvas while blocking in
const PIC := Vector2i(768, 576)
const PAL := ["f6f3ea", "1c2027", "8a8f98", "7a4b2c", "c98a5a", "f2c79c", "d3262f", "f0752f", "f6c43a", "6fae4b", "24603f", "7cc6d8", "2f6fb8", "243a78", "7a56a8", "e58ab0"]
const TOOLS := [["ROUND", .5], ["BRISTLE", .9], ["SPONGE", 1.0], ["KNIFE", .8], ["WASH", 1.4]]
var mode := "view"; var nth := 0; var t := 0.0; var btns := {}; var over := false; var lost := 3; var light := 95.0; var pct := 0.0; var say := ""; var say_t := 0.0
var g := PackedByteArray() # 0 bare, 1 painted, 2 wet line
var im: Image; var mask: ImageTexture; var mat: ShaderMaterial; var rect: ColorRect
var at := Vector2(0, 0); var dir := Vector2.ZERO; var trail := []; var thumb := Vector2.INF; var bugs := []; var fresh := 0.0; var step_t := 0.0
# the blank canvas
var vp: SubViewport; var ink: Dabs; var strokes := []; var cur := []; var col := Color("2f6fb8"); var shade := 0; var tool := 0; var width := 26.0; var used := {}

static func mine() -> Array:
	if not G.s.has("art"): G.s.art = []
	return G.s.art
static func home(w: World) -> void: ## stood at the easel in his own front room
	while true:
		var it := [{t = "PAINT THE TOWN", sub = "Pick a view and block it in before the light goes. About two hours"}, {t = "BLANK CANVAS", sub = "Paint whatever you like, for as long as you like"}, {t = "YOUR WORK", sub = "%d finished" % mine().size() if not mine().is_empty() else "Nothing yet", off = mine().is_empty()}]
		var i := await UI.menu("The easel", it, {hue = UI.TEAL, sub = "Art %d. %s" % [G.lvl("art"), standing()]}); if i < 0: return
		if i < 2 and float(G.s.needs.energy) < 8.0: await UI.note("Too tired", "You'd fall asleep on the canvas, and it's been done."); continue
		match i:
			0:
				var n := unlocked(); var j := await UI.menu("What are you painting?", range(VIEWS.size()).map(func(q): return {t = (VIEWS[q][0] as String).to_upper(), sub = VIEWS[q][1] if q < n else "Needs Art %d" % (q * 3 - 5), off = q >= n}), {hue = UI.TEAL}); if j < 0: continue
				await paint(w, "view", j)
			1: await paint(w, "free", 0)
			2: await gallery(w)
static func unlocked() -> int:
	var n := 0
	for q in VIEWS.size(): if G.lvl("art") >= q * 3 - 5: n = q + 1
	return n
static func standing() -> String: var l := G.lvl("art"); return "Nobody has seen your work" if l < 5 else ("People stop and look" if l < 15 else ("They ask if you do commissions" if l < 30 else ("Collectors know your name" if l < 50 else "There's a waiting list")))
static func worth(p: Dictionary) -> float: ## what it would fetch on a fair day, by the painter's name as it stands today
	return snappedf(Perk.w("ar_eye", 1.12) * (9.0 + pow(float(G.lvl("art")), 1.55) * 1.5) * (.3 + float(p.q) * .95) * (1.0 if p.k == "view" else .85), 1.0)
static func paint(w: World, m: String, n: int) -> void:
	if not UI.auto.is_empty(): finish(m, n, .8, ""); await UI.pass_time("Painting", 120, {}); return
	var e := Easel.new(); e.mode = m; e.nth = n; e.set_meta("covers", true); UI._open(e); Au.play("open"); e.start(); var q: float = await e.done; var file := ""
	if q >= 0.0 and m == "free": file = e.keep()
	UI._close(e); if q < 0.0: return
	await UI.pass_time("Painting", 120 if m == "view" else 90, {fun = 10.0, energy = -5.0, hygiene = -2.0}); Outfit.soil(4.0); finish(m, n, q, file); var p: Dictionary = mine()[-1]
	await UI.splash(p.nm, "%s. Worth about %s" % [verdict(q), G.gbp(worth(p))], UI.TEAL, 1.8)
static func verdict(q: float) -> String: return "The bin men might take it" if q < .3 else ("It's a start" if q < .5 else ("You'd hang that" if q < .7 else ("That's good. That's really good" if q < .9 else "You stand back and don't say anything")))
static func finish(m: String, n: int, q: float, file: String) -> void:
	var c := int(G.s.get("artn", 0)) + 1; G.s.artn = c; var nm: String = VIEWS[n][0] if m == "view" else ["Untitled no. %d", "Study no. %d", "Tuesday, no. %d", "What the kettle said, no. %d", "Composition %d"][c % 5] % c
	mine().append({nm = nm, k = m, v = n, q = q, f = file, ask = 0.0, day = int(G.s.day)}); G.add_xp("art", 40.0 + q * 90.0); G.s.needs.fun = minf(100, float(G.s.needs.fun) + 8)
static func pic(p: Dictionary) -> Texture2D:
	if p.k == "view": return load("res://assets/art/view_%d.webp" % int(p.v))
	var i := Image.load_from_file("user://art/%s.webp" % p.f) if p.f != "" and FileAccess.file_exists("user://art/%s.webp" % p.f) else null
	return ImageTexture.create_from_image(i) if i else load("res://assets/art/view_0.webp")

# ------------------------------------------------------------ looking at them, and selling them
static func gallery(w: World = null) -> void:
	if not UI.auto.is_empty(): UI.auto.pop_front(); return
	var a := Wall.new(); a.home = w.in_home if Hung.here(w) else -1; a.set_meta("covers", true); UI._open(a); Au.play("open"); await a.done; UI._close(a)
	if a.moved: await w.rebuild_home()
class Wall extends Control: ## one at a time, in a frame, on a gallery wall
	signal done
	var i := 0; var t := 0.0; var tx := {}; var home := -1; var moved := false
	func _ready() -> void: set_anchors_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; i = Easel.mine().size() - 1
	func _process(d: float) -> void: t += d; queue_redraw()
	func _b(k: int) -> Rect2: return Rect2(size.x - UI.margin() - 118, 22, 118, 50) if k == 0 else Rect2(UI.margin(), size.y - 84, 232, 56) if k == 3 else Rect2(UI.margin() if k == 1 else size.x - UI.margin() - 70, size.y * .5 - 40, 70, 80)
	func _gui_input(e: InputEvent) -> void:
		if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
		if _b(0).has_point(e.position): Au.play("back"); done.emit()
		elif home != -1 and _b(3).has_point(e.position):
			var p: Dictionary = Easel.mine()[i]; if str(p.get("hung", "")) == str(home): p.erase("hung"); Au.play("tick")
			elif Hung.up(home).size() >= 12: UI.toast("There's no wall left.", UI.CORAL)
			else: p.hung = str(home); p.ask = 0.0; Au.play("knock", 1.3, -6); Au.play("good", 1.0, -6)
			moved = true
		elif e.position.x < size.x * .3: i = posmod(i - 1, Easel.mine().size()); t = 0.0; Au.play("tick")
		elif e.position.x > size.x * .7: i = posmod(i + 1, Easel.mine().size()); t = 0.0; Au.play("tick")
	func _draw() -> void:
		var s := size; draw_rect(Rect2(Vector2.ZERO, s), Color("dfe3e4")); draw_rect(Rect2(0, s.y * .86, s.x, s.y * .14), Color("8c7a66")); draw_rect(Rect2(0, s.y * .845, s.x, s.y * .018), Color("f4f5f5"))
		if Easel.mine().is_empty(): return
		var p: Dictionary = Easel.mine()[i]
		if not tx.has(i): tx[i] = Easel.pic(p)
		var h := s.y * .56; var z := Vector2(h * 4 / 3, h); var r := Rect2(Vector2((s.x - z.x) * .5, s.y * .15), z); var e := 1.0 - pow(1.0 - clampf(t * 4, 0, 1), 3)
		draw_rect(Rect2(r.position + Vector2(-10, 4), z + Vector2(36, 36)), Color(0, 0, 0, .16)); draw_rect(r.grow(18), Color("20242b")); draw_rect(r.grow(12), Color("2f353f")); draw_rect(r.grow(8), Color("f6f4ee")); draw_texture_rect(tx[i], r, false, Color(1, 1, 1, e))
		UI.bar(self, Rect2(0, 24, UI.margin() + 230, 60), Color(0, 0, 0, .97), 1, UI.ACID); draw_string(UI.F_TITLE, Vector2(UI.margin(), 66), "YOUR WORK", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, UI.PAPER)
		var cd := Rect2(r.end.x - 250, r.end.y + 34, 268, 62); draw_rect(cd, Color("f9f9f7")); draw_string(UI.F_BOLD, cd.position + Vector2(12, 26), p.nm, HORIZONTAL_ALIGNMENT_LEFT, 246, 20, UI.INK); draw_string(UI.F_BODY, cd.position + Vector2(12, 49), "Oil on canvas. %s" % (G.gbp(Easel.worth(p)) if float(p.ask) <= 0.0 else "For sale at " + G.gbp(p.ask)), HORIZONTAL_ALIGNMENT_LEFT, 246, 17, Color("4a4f57"))
		UI.bar(self, _b(0), Color(0, 0, 0, .97), 1, UI.ACID); draw_string(UI.F_BOLD, _b(0).position + Vector2(0, 33), "BACK", HORIZONTAL_ALIGNMENT_CENTER, 118, 22, UI.PAPER)
		if home != -1: UI.bar(self, _b(3), Color(0, 0, 0, .97), 1, UI.ACID); draw_string(UI.F_BOLD, _b(3).position + Vector2(0, 37), "TAKE IT DOWN" if str(p.get("hung", "")) == str(home) else "HANG IT UP", HORIZONTAL_ALIGNMENT_CENTER, 232, 23, UI.PAPER)
		if Easel.mine().size() > 1: for k in [1, 2]: var c := _b(k).get_center(); var x := -1.0 if k == 1 else 1.0; draw_circle(c, 32, Color(0, 0, 0, .92)); draw_polyline(PackedVector2Array([c + Vector2(-6 * x, -12), c + Vector2(8 * x, 0), c + Vector2(-6 * x, 12)]), UI.ACID, 5.0, true)
static func shop() -> void: ## the art shop on the phone
	while true:
		var up := mine().filter(func(p): return float(p.ask) > 0.0); var it := mine().map(func(p): return {t = p.nm, sub = "Worth about %s" % G.gbp(worth(p)), right = "ON AT " + G.gbp(p.ask) if float(p.ask) > 0.0 else "", tick = float(p.ask) > 0.0})
		if it.is_empty(): await UI.note("Wallflower", "Nothing to hang yet. Buy an easel at the gallery on the High Street, or second-hand, and paint something."); return
		var i := await UI.menu("Wallflower", it, {hue = Color("c25a82"), sub = "%d of %d hung in your shop. They keep a tenth. %s sold so far" % [up.size(), room(), int(G.s.get("artsold", 0))]}); if i < 0: return
		var p: Dictionary = mine()[i]; var v := worth(p); var full: bool = float(p.ask) <= 0.0 and up.size() >= room()
		var o := [{t = "GOING CHEAP", right = G.gbp(v * .75), sub = "Gone by the end of tomorrow, most likely", off = full}, {t = "FAIR PRICE", right = G.gbp(v), sub = "Give it a few days", off = full}, {t = "BELIEVE IN YOURSELF", right = G.gbp(v * 1.6), sub = "It might take a while. It might take for ever", off = full}, {t = "TAKE IT DOWN", off = float(p.ask) <= 0.0}]
		var j := await UI.menu(p.nm, o, {hue = Color("c25a82"), w = .56, sub = "The shop is full. Sell one first." if full else "A buyer pays the postage"}); if j < 0: continue
		p.erase("hung"); p.ask = 0.0 if j == 3 else snappedf(v * [.75, 1.0, 1.6][j], 1.0); Au.play("tick" if j == 3 else "good")
static func room() -> int: return 3 + int(Perk.p("ar_shop", 3.0)) + G.lvl("art") / 10
static func day(rep: Dictionary) -> void: ## at midnight: did anybody buy one?
	for p in mine().duplicate():
		if float(p.ask) <= 0.0: continue
		var c := clampf(.55 * pow(worth(p) / maxf(1.0, float(p.ask)), 2.6), .02, .85)
		if randf() < c: var got := snappedf(float(p.ask) * .9, .01); G.s.bank += got; G.s.artsold = int(G.s.get("artsold", 0)) + 1; G.add_xp("business", 20); bin(p); rep.lines.append(["Sold online: " + str(p.nm), got])
static func bin(p: Dictionary) -> void:
	mine().erase(p); if p.f != "" and FileAccess.file_exists("user://art/%s.webp" % p.f): DirAccess.remove_absolute("user://art/%s.webp" % p.f)
static func show_her() -> void: ## Cordelia at the gallery: hard to please, pays on the spot, one a day
	if mine().is_empty(): await UI.talk("CORDELIA", ["Bring me something. A painting, darling, not an opinion.", "There are easels by the door. A hundred and ten pounds, and worth it if you are."], {col = UI.TEAL}); return
	if int(G.s.flags.get("cord", -1)) == int(G.s.day): await UI.talk("CORDELIA", ["One a day. I have to look at them afterwards, you know."], {col = UI.TEAL}); return
	var i := await UI.menu("Show Cordelia", mine().map(func(p): return {t = p.nm, sub = verdict(p.q)}), {hue = UI.TEAL}); if i < 0: return
	var p: Dictionary = mine()[i]; G.s.flags.cord = int(G.s.day)
	if float(p.q) < .5 or G.lvl("art") < 3: G.add_xp("art", 30); await UI.talk("CORDELIA", ["No.", "But I looked at it for eleven seconds, and I don't usually." if float(p.q) >= .4 else "The canvas is a nice size. Hold on to that."], {col = UI.TEAL}); return
	var v := snappedf(worth(p) * 1.15, 1.0); var y := await UI.talk("CORDELIA", ["Hm. Turn it to the light.", "%s. It'll hang by the window until somebody with a boat sees it." % G.gbp(v)], {choices = ["Sold.", "I'll keep it."], col = UI.TEAL}); if y != 0: return
	G.earn(v); G.add_xp("art", 25); G.add_xp("charisma", 10); G.s.artsold = int(G.s.get("artsold", 0)) + 1; bin(p); Au.play("notes")

# ------------------------------------------------------------ the painting screen
func _place() -> void: pass
func _canvas() -> Rect2: ## four by three, left of the paints
	var m := UI.margin(); var side := 330.0; var a := Vector2(size.x - m * 2 - side - 46, size.y - 84); var h := minf(a.y, a.x * .75); return Rect2(Vector2(m + 22 + (a.x - h * 4 / 3) * .5, (size.y - h) * .5 - 4), Vector2(h * 4 / 3, h))
func start() -> void:
	mouse_filter = MOUSE_FILTER_STOP; set_anchors_preset(PRESET_FULL_RECT); size = UI.size(); rect = ColorRect.new(); rect.mouse_filter = MOUSE_FILTER_IGNORE
	if mode == "view":
		g.resize(GW * GH); g.fill(0); for x in GW: g[x] = 1; g[(GH - 1) * GW + x] = 1
		for y in GH: g[y * GW] = 1; g[y * GW + GW - 1] = 1
		at = Vector2(GW / 2, GH - 1); light = 95.0 + Perk.p("ar_light", 20.0) + G.lvl("art") * .4; for i in 1 + int(nth >= 3) + int(nth >= 6): bugs.append({p = Vector2(GW * (.35 + .3 * i / 2.0), GH * .4), v = Vector2.from_angle(randf() * TAU) * (15.0 + nth * 1.6), w = randf() * 9})
		im = Image.create(GW, GH, false, Image.FORMAT_R8); mask = ImageTexture.create_from_image(im); mat = ShaderMaterial.new(); mat.shader = preload("res://src/gfx/easel.gdshader"); mat.set_shader_parameter("art", load("res://assets/art/view_%d.webp" % nth)); mat.set_shader_parameter("mask", mask); rect.material = mat; _bake(); say = "Drag to lead the brush. Close off a shape to paint it in"; say_t = 6.0
	else:
		vp = SubViewport.new(); vp.size = PIC; vp.disable_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(vp); ink = Dabs.new(); ink.vp = vp; vp.add_child(ink); mat = ShaderMaterial.new(); mat.shader = preload("res://src/gfx/canvas.gdshader"); mat.set_shader_parameter("art", vp.get_texture()); rect.material = mat
	add_child(rect); rect.show_behind_parent = false; _process(0.0)
func _bake() -> void:
	var b := PackedByteArray(); b.resize(GW * GH); var n := 0
	for i in g.size(): b[i] = 255 if g[i] == 1 else (128 if g[i] == 2 else 0); n += int(g[i] == 1)
	pct = clampf((n - (GW + GH) * 2.0) / float((GW - 2) * (GH - 2)), 0, 1); im.set_data(GW, GH, false, Image.FORMAT_R8, b); mask.update(im)
func _cell(p: Vector2) -> int: return int(p.y) * GW + int(p.x)
func _close() -> void: ## the line has come home: paint everything the flies can't reach
	for q in trail: g[_cell(q)] = 1
	trail.clear(); var seen := PackedByteArray(); seen.resize(g.size()); var st := []
	for b in bugs: var c := _cell((b.p as Vector2).floor()); if g[c] == 0: st.append(c); seen[c] = 1
	while not st.is_empty():
		var c: int = st.pop_back(); for o in [1, -1, GW, -GW]: var e: int = c + o; if e >= 0 and e < g.size() and seen[e] == 0 and g[e] == 0: seen[e] = 1; st.append(e)
	var was := pct; for i in g.size(): if g[i] == 0 and seen[i] == 0: g[i] = 1
	_bake(); fresh = 1.0; Au.play("paper", 1.0, -1)
	if pct - was > .12: say = ["Lovely", "That's the shape of it", "Big and brave", "Don't touch it again"].pick_random(); say_t = 1.4
	if pct >= .985: _end(1.0)
func _smudge() -> void:
	for q in trail: g[_cell(q)] = 0
	at = trail[0]; var c := Vector2.ZERO; trail.clear(); lost -= 1; dir = c; thumb = Vector2.INF; _bake(); Au.play("no"); say = "The fly walked through it" if lost > 0 else "That's enough flies for one day"; say_t = 1.8
	for o in [Vector2.ZERO, Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var q: Vector2 = at + o; if q.x >= 0 and q.y >= 0 and q.x < GW and q.y < GH and g[_cell(q)] == 1: at = q; break
	if lost <= 0: _end(pct)
func _end(p: float) -> void:
	if over: return
	over = true; Au.play("good" if p > .5 else "tick"); var q := clampf(p * 1.05 - .05, 0, 1); for i in g.size(): g[i] = 1
	if p >= .3: _bake() # he tidies up what's left
	say = verdict(q); say_t = 9.0; await get_tree().create_timer(1.8).timeout; done.emit(q)
func _tick() -> void: ## one square
	if dir == Vector2.ZERO: return
	var n := at + dir; if n.x < 0 or n.y < 0 or n.x >= GW or n.y >= GH: return
	var c := g[_cell(n)]
	if c == 2: return # not back over the wet
	at = n
	if c == 0:
		if trail.is_empty(): trail.append(n - dir); 
		g[_cell(n)] = 2; trail.append(n); im.set_pixel(int(n.x), int(n.y), Color(.5, 0, 0)); mask.update(im)
	elif trail.size() > 1: _close(); dir = Vector2.ZERO if not is_finite(thumb.x) else dir
	else: trail.clear()
func _process(d: float) -> void:
	t += d; say_t -= d; fresh = maxf(0, fresh - d * 2); var r := _canvas(); rect.position = r.position; rect.size = r.size; queue_redraw()
	if mode != "view" or over: return
	mat.set_shader_parameter("dusk", clampf(1.0 - light / 30.0, 0, 1)); if t < 1.0: return
	light -= d; if light <= 0.0: _end(pct); return
	step_t += d * 34.0
	while step_t >= 1.0: step_t -= 1.0; _tick()
	for b in bugs:
		b.w += d * 7.0; var v: Vector2 = (b.v as Vector2).rotated(sin(b.w) * .5); var n: Vector2 = b.p + v * d; var hx := g[_cell(Vector2(clampf(n.x, 0, GW - 1), b.p.y).floor())]; var hy := g[_cell(Vector2(b.p.x, clampf(n.y, 0, GH - 1)).floor())]
		if hx == 2 or hy == 2: if trail.size() > 1: _smudge(); return
		if hx == 1: b.v.x *= -1.0; n.x = b.p.x
		if hy == 1: b.v.y *= -1.0; n.y = b.p.y
		if g[_cell(n.clamp(Vector2.ONE, Vector2(GW - 2, GH - 2)).floor())] == 0: b.p = n
		else: b.v = (b.v as Vector2).rotated(.7)
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			for k in btns: if (btns[k] as Rect2).has_point(e.position): _press(k); return
			if mode == "view": thumb = e.position
			else: _dab(e.position, true)
		else:
			if mode == "view": thumb = Vector2.INF; dir = Vector2.ZERO
			elif not cur.is_empty(): cur = []; ink.flatten()
	elif e is InputEventMouseMotion:
		if mode == "view" and is_finite(thumb.x):
			var v: Vector2 = e.position - thumb
			if v.length() > 16.0: dir = Vector2(signf(v.x), 0) if absf(v.x) > absf(v.y) else Vector2(0, signf(v.y)); thumb = e.position - v.normalized() * 16.0
		elif mode == "free" and not cur.is_empty(): _dab(e.position, false)
func _unhandled_input(e: InputEvent) -> void: if e.is_action_pressed("ui_cancel") and not over: _press("back")
func tint() -> Color: return col.lerp(Color("fffdf6"), shade * .24) if shade > 0 else col.lerp(Color("10131c"), -shade * .24)
func _dab(p: Vector2, first: bool) -> void:
	var r := _canvas(); var q := (p - r.position) / r.size * Vector2(PIC)
	if first:
		if not r.has_point(p): return
		cur = [tool, tint(), width * float(TOOLS[tool][1]), PackedVector2Array([q]), randi() % 9999]; strokes.append(cur); used[col.to_html()] = 1; ink.begin(cur); return
	var l: PackedVector2Array = cur[3]; if l[-1].distance_to(q) < 2.0: return
	l.append(q); cur[3] = l; ink.more()
func effort() -> float: ## nobody can judge a painting, but they can tell if you tried
	var sq := {}; var n := 0.0
	for s in strokes: var l: PackedVector2Array = s[3]; n += l.size(); for p in l: var k := int(maxf(1, s[2] / 40.0)); for x in range(-k, k + 1): for y in range(-k, k + 1): sq[Vector2i(p / 40.0) + Vector2i(x, y)] = 1
	return clampf(minf(1, sq.size() / 230.0) * .45 + minf(1, used.size() / 6.0) * .2 + minf(1, strokes.size() / 45.0) * .2 + minf(1, n / 1400.0) * .15, 0, 1)
func keep() -> String:
	var tx := vp.get_texture(); var i := tx.get_image() if tx else null; if i == null or i.is_empty(): return ""
	i.resize(512, 384, Image.INTERPOLATE_LANCZOS); i.convert(Image.FORMAT_RGB8); DirAccess.make_dir_recursive_absolute("user://art"); var f := "p%d_%d" % [int(G.s.day), Time.get_ticks_msec()]; i.save_webp("user://art/%s.webp" % f, true, .86); return f
func _press(k: String) -> void:
	if over: return
	Au.play("tick")
	if k == "back":
		if t < 3.0 or (mode == "free" and strokes.is_empty()): done.emit(-1.0); return
		if mode == "view": _end(pct)
		else: over = true; done.emit(effort())
	elif k == "undo":
		if ink.back(): strokes.pop_back()
	elif k.begins_with("c"): col = Color(PAL[int(k.substr(1))]); shade = 0
	elif k.begins_with("t"): tool = int(k.substr(1))
	elif k.begins_with("w"): width = [9.0, 26.0, 64.0][int(k.substr(1))]
	elif k.begins_with("s"): shade = int(k.substr(1)) - 2
func _txt(p: Vector2, s: String, z: int, c := UI.PAPER, f := UI.F_BOLD, w := -1.0, al := HORIZONTAL_ALIGNMENT_LEFT) -> void: draw_string(f, p, s, al, w, z, c)
func _pill(k: String, r: Rect2, s: String, on := false) -> void: btns[k] = r; UI.bar(self, r, UI.ACID if on else Color(0, 0, 0, .97), 1, UI.ACID, .16); _txt(r.position + Vector2(0, r.size.y * .5 + 7), s, 19, UI.INK if on else UI.PAPER, UI.F_BOLD, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
func _draw() -> void:
	btns = {}; var s := size; var r := _canvas(); var e := 1.0 - pow(1.0 - clampf(t * 3, 0, 1), 3); draw_rect(Rect2(Vector2.ZERO, s), Color("26313f")); UI.dots(self, Rect2(0, s.y * .55, s.x * .5, s.y * .45), Color(UI.INK, .30), 16)
	draw_colored_polygon(PackedVector2Array([Vector2(s.x - 330, 0), Vector2(s.x, 0), Vector2(s.x, s.y), Vector2(s.x - 390, s.y)]), UI.NAVY)
	var wd := Color("a9713f"); var dk := Color("7b4e2a"); var ln := Color("1a120c") # the easel itself, behind
	var fl := s.y - 26.0; draw_rect(Rect2(0, fl - 60, s.x, s.y), Color("1c2531")); draw_colored_polygon(PackedVector2Array([Vector2(0, fl - 60), Vector2(s.x, fl - 60), Vector2(s.x, fl - 57), Vector2(0, fl - 57)]), Color("3a485a"))
	for sd: float in [-1.0, 1.0]: # two splayed legs, and the paint that has landed round them
		var tp := Vector2(r.get_center().x + sd * 30, -20); var ft := Vector2(r.get_center().x + sd * minf(r.size.x * .46, (fl + 20) * .42), fl); var nr := (ft - tp).normalized().orthogonal(); draw_colored_polygon(PackedVector2Array([tp - nr * 13, tp + nr * 13, ft + nr * 13, ft - nr * 13]), ln); draw_colored_polygon(PackedVector2Array([tp - nr * 11, tp + nr * 11, ft + nr * 11, ft - nr * 11]), wd); draw_colored_polygon(PackedVector2Array([tp + nr * 4, tp + nr * 11, ft + nr * 11, ft + nr * 4]), dk)
	for i in 14: var h := hash(i * 77); draw_circle(Vector2(r.position.x + float(h % 1000) / 1000.0 * r.size.x, fl - 40 + float((h / 1000) % 60)), 2.0 + float(h % 5), Color(Color(PAL[h % 16]), .55))
	for q in [[r.position.x + r.size.x * .5 - 13, 0.0, 26.0, s.y - 46.0]]: draw_rect(Rect2(q[0], q[1], q[2], q[3]).grow(2), ln); draw_rect(Rect2(q[0], q[1], q[2], q[3]), wd); draw_rect(Rect2(q[0] + 18, q[1], 8, q[3]), dk)
	draw_rect(Rect2(r.position + Vector2(8, 10), r.size + Vector2(8, 8)), Color(0, 0, 0, .35)); draw_rect(r.grow(9), ln); draw_rect(r.grow(7), Color("e9e2d2"))
	var lg := Rect2(r.position.x - 24, r.end.y + 8, r.size.x + 48, 17); draw_rect(lg.grow(2), ln); draw_rect(lg, wd); draw_rect(Rect2(lg.position + Vector2(0, 11), Vector2(lg.size.x, 6)), dk)
	var x := s.x - 330 + 26.0; var wd2 := 330.0 - 26 - UI.margin() * .5; UI.bar(self, Rect2(x - 6, 22, 178, 52), Color(0, 0, 0, .97), 1, UI.ACID); _txt(Vector2(x + 8, 58), "THE EASEL", 27, UI.PAPER, UI.F_TITLE); _pill("back", Rect2(x + 184, 22, wd2 - 184, 52), "DONE" if t > 3.0 else "BACK")
	if mode == "view": _draw_view(r, x, wd2)
	else: _draw_free(r, x, wd2)
	if say_t > 0.0 and say != "": var f := clampf(say_t * 3, 0, 1); var z := UI.F_BOLD.get_string_size(say, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 40; var b := Rect2(r.position.x + r.size.x * .5 - z * .5, r.position.y + 14, z, 42); UI.bar(self, b, Color(0, 0, 0, .9 * f), 1, Color(UI.ACID, f), .16); over_text(b, f)
func over_text(b: Rect2, f: float) -> void: _txt(b.position + Vector2(0, 28), say, 21, Color(1, 1, 1, f), UI.F_BOLD, b.size.x, HORIZONTAL_ALIGNMENT_CENTER)
func _draw_view(_r: Rect2, x: float, wd: float) -> void:
	_txt(Vector2(x, 116), VIEWS[nth][0], 23, UI.ACID); _txt(Vector2(x, 160), "%d%%" % int(pct * 100), 44, UI.PAPER, UI.F_TITLE); _txt(Vector2(x + 96, 158), "painted", 20, UI.MUTE)
	draw_rect(Rect2(x, 174, wd, 12), Color(1, 1, 1, .12)); draw_rect(Rect2(x, 174, wd * pct, 12), UI.ACID)
	_txt(Vector2(x, 226), "THE LIGHT", 18, UI.MUTE); draw_rect(Rect2(x, 236, wd, 12), Color(1, 1, 1, .12)); draw_rect(Rect2(x, 236, wd * clampf(light / 95.0, 0, 1), 12), Color("f6c43a") if light > 20 else UI.CORAL)
	_txt(Vector2(x, 288), "PATIENCE", 18, UI.MUTE); for i in 3: Icons.put(self, "style" if false else "star", Vector2(x + 18 + i * 42, 314), 17, Color("f6c43a") if i < lost else Color(1, 1, 1, .15))
	if size.y > 470: var tip := ["Lead the brush out from the edge", "and back to it. What you close off", "is painted in. Mind the flies while", "the line's still wet."]; for i in 4: _txt(Vector2(x, 372 + i * 25), tip[i], 18, UI.MUTE, UI.F_BODY)
func _draw_free(_r: Rect2, x: float, wd: float) -> void:
	var c := wd / 4.0; var ch := minf(46.0, (size.y - 330) / 4.0)
	for i in 16: var q := Rect2(x + (i % 4) * c, 88 + (i / 4) * ch, c - 6, ch - 6); btns["c%d" % i] = q; draw_rect(q.grow(3 if Color(PAL[i]) == col else 1), UI.ACID if Color(PAL[i]) == col else UI.INK); draw_rect(q, Color(PAL[i]))
	var y := 88 + ch * 4 + 8; var was := shade
	for i in 5: shade = i - 2; var q := Rect2(x + i * wd / 5.0, y, wd / 5.0 - 4, 32); btns["s%d" % i] = q; draw_rect(q.grow(3 if was == shade else 1), UI.ACID if was == shade else UI.INK); draw_rect(q, tint())
	shade = was; y += 46; for i in 5: _pill("t%d" % i, Rect2(x + (i % 2) * wd * .5, y + (i / 2) * 44, wd * .5 - 6, 38), TOOLS[i][0], tool == i)
	_pill("undo", Rect2(x + wd * .5, y + 88, wd * .5 - 6, 38), "UNDO"); y += 142
	for i in 3: var q := Rect2(x + i * wd / 3.0, y, wd / 3.0 - 6, 52); btns["w%d" % i] = q; UI.bar(self, q, UI.TEAL if width == [9.0, 26.0, 64.0][i] else Color(0, 0, 0, .97), 1, UI.ACID, .12); draw_circle(q.get_center(), [4.0, 10.0, 19.0][i], tint())

# over the canvas, so it is drawn by a child
func _ready() -> void: var o := Over.new(); o.e = self; o.z_index = 1; o.mouse_filter = MOUSE_FILTER_IGNORE; o.set_anchors_preset(PRESET_FULL_RECT); add_child(o)
class Over extends Control: ## the brush, the flies
	var e: Easel
	func _process(_d: float) -> void: queue_redraw()
	func _draw() -> void:
		if e.mode != "view" or e.over: return
		var r := e._canvas(); var k := r.size / Vector2(Easel.GW, Easel.GH)
		for b in e.bugs:
			var p: Vector2 = r.position + b.p * k; var a: float = (b.v as Vector2).rotated(sin(b.w) * .5).angle(); draw_circle(p + Vector2(3, 4), 7.0, Color(0, 0, 0, .25)); draw_set_transform(p, a); var fl := sin(e.t * 90.0) * 3.0
			for q in 3: for z: float in [-1.0, 1.0]: draw_line(Vector2(-4 + q * 4, 0), Vector2(-7 + q * 7, z * 10), Color("14171d"), 1.6, true)
			draw_colored_polygon(PackedVector2Array([Vector2(3, 0), Vector2(-15, -9 - fl), Vector2(-17, -2)]), Color(.85, .93, 1, .7)); draw_colored_polygon(PackedVector2Array([Vector2(3, 0), Vector2(-15, 9 + fl), Vector2(-17, 2)]), Color(.85, .93, 1, .7))
			draw_circle(Vector2(-4, 0), 6.0, Color("1f4a5c")); draw_circle(Vector2(-6, -2), 2.4, Color("4f9ab0")); draw_circle(Vector2(5, 0), 4.6, Color("15181f")); draw_circle(Vector2(7, -3), 2.2, Color("a03030")); draw_circle(Vector2(7, 3), 2.2, Color("a03030")); draw_set_transform(Vector2.ZERO)
		var c := r.position + (e.at + Vector2(.5, .5)) * k; var h := Vector2(.62, -.78) # a brush held over the wet end
		draw_line(c + Vector2(4, 6), c + h * 60 + Vector2(10, 14), Color(0, 0, 0, .22), 9.0, true); draw_line(c + h * 14, c + h * 92, Color("1a120c"), 12.0, true); draw_line(c + h * 26, c + h * 90, Color("d9973f"), 8.0, true); draw_line(c + h * 14, c + h * 30, Color("c9d2da"), 9.0, true)
		draw_colored_polygon(PackedVector2Array([c, c + h * 9 + Vector2(6, 5), c + h * 18 + Vector2(4, 3), c + h * 18 - Vector2(4, 3), c + h * 9 - Vector2(6, 5)]), Color("3a2a20")); draw_circle(c, 3.6, UI.ACID)

class Dabs extends Node2D: ## the marks themselves. Each stroke is kept, so it can be taken back; old ones are pressed flat into a picture when there get to be a lot
	static var tips := []
	var vp: SubViewport; var base: Texture2D; var n := 0; var lim := 7000 # what has been flattened, and how many marks have gone on since
	func _ready() -> void:
		if tips.is_empty(): _make()
	static func _make() -> void:
		var r := RandomNumberGenerator.new(); r.seed = 11; var n := FastNoiseLite.new(); n.frequency = .09; n.seed = 4
		for k in 5:
			var im := Image.create(64, 64, false, Image.FORMAT_LA8); var br := []; for i in 64: br.append(r.randf())
			for y in 64:
				for x in 64:
					var p := Vector2(x - 31.5, y - 31.5) / 32.0; var a := 0.0; var d := p.length()
					match k:
						0: a = smoothstep(1.0, .72, d)
						1: a = smoothstep(1.0, .8, absf(p.y)) * smoothstep(1.0, .3, absf(p.x) * 2.4) * smoothstep(.28, .62, (br[y] + br[(y / 2) * 2]) * .5 + .12)
						2: a = smoothstep(1.0, .7, d) * (1.0 if n.get_noise_2d(x * 3.2, y * 3.2) > .08 else 0.0)
						3: a = smoothstep(1.0, .92, absf(p.y)) * smoothstep(.34, .22, absf(p.x)) * (.82 + .18 * br[y])
						4: a = smoothstep(1.0, .2, d) * .16
					im.set_pixel(x, y, Color(1, 1, 1, a))
			im.generate_mipmaps(); tips.append(ImageTexture.create_from_image(im))
	func _draw() -> void: draw_rect(Rect2(Vector2.ZERO, Vector2(Easel.PIC)), Color("f4efe3")); _base()
	func _base() -> void: if base: draw_texture_rect(base, Rect2(Vector2.ZERO, Vector2(Easel.PIC)), false)
	func _show() -> void: vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	func begin(s: Array) -> void: var k := Stroke.new(); k.s = s; add_child(k); _show()
	func more() -> void: (get_child(-1) as Stroke).queue_redraw(); _show()
	func back() -> bool:
		if get_child_count() == 0: return false
		var k := get_child(-1); remove_child(k); k.queue_free(); _show(); return true
	func flatten() -> void:
		n = 0; for k in get_children(): n += (k as Stroke).marks
		if n < lim or DisplayServer.get_name() == "headless": return
		var old := get_children(); _show(); await RenderingServer.frame_post_draw
		if not is_inside_tree() or get_child_count() != old.size(): return # started another; wait for the next lift
		base = ImageTexture.create_from_image(vp.get_texture().get_image())
		for k in old: remove_child(k); k.queue_free()
		queue_redraw(); _show()
class Stroke extends Node2D:
	var s := []; var marks := 0
	func _draw() -> void:
		var l: PackedVector2Array = s[3]; var tx: Texture2D = Dabs.tips[s[0]]; var c: Color = s[1]; var w: float = s[2]; marks = 0
		for i in l.size():
			var a := l[maxi(0, i - 1)]; var b := l[i]; var n := maxi(1, ceili(a.distance_to(b) / maxf(1.5, w * (.13 if s[0] != 2 else .35)))); var an := (b - a).angle() if i > 0 else ((l[1] - l[0]).angle() if l.size() > 1 else 0.0)
			for z in n:
				var p := a.lerp(b, (z + 1.0) / n); var h := hash([s[4], int(p.x), int(p.y)]); var v := (h % 100) / 100.0 - .5; var cc := c.lightened(v * .10) if v > 0 else c.darkened(-v * .10); marks += 1
				draw_set_transform(p, an if s[0] in [1, 3] else float(h % 628) / 100.0); draw_texture_rect(tx, Rect2(-Vector2(w, w) * .5, Vector2(w, w)), false, cc)
