class_name Radar
extends Control
## The map in the corner, seen from behind and above like a model on a table: streets lie flat, buildings stand up. Tap it for the big map, hold it to look closer or further.
## The buildings are found by the graphics chip, a few steps along each line of sight through a small picture of how tall everything is, so nothing is sorted or rebuilt as he moves.
const W := 268.0; const H := 172.0; const TOP := 20.0; const TILT := .80; const FAR := 236.0 # px, px, px, how steeply it looks down, and how far back the eye sits (px)
const ZOOM := [.74, 1.30, .42]; const TALL := 32.0; const HP := 1792
static var tall: ImageTexture
const CODE := """shader_type canvas_item; render_mode unshaded;
uniform sampler2D map : filter_linear, repeat_disable; uniform sampler2D tall : filter_linear, repeat_disable; uniform sampler2D map2 : filter_linear, repeat_disable; uniform sampler2D tall2 : filter_linear, repeat_disable;
uniform vec2 at; uniform vec2 turn; uniform vec2 hub; uniform float k = .6; uniform float back = 236.0; uniform float tilt = .8; uniform float span = 1500.0; uniform float alpha = 1.0; uniform vec3 far_col : source_color;
varying vec2 p;
void vertex() { p = VERTEX; }
vec2 uv(vec2 q) { return at + vec2(turn.x * q.x - turn.y * q.y, turn.y * q.x + turn.x * q.y) / span; }
const float SEAM = 0.0111111; // where the town's sheet stops and the county's carries on
vec2 up(vec2 u) { return (u * 1800.0 + vec2(-780.0 + 1000.0, -620.0 + 2800.0)) / vec2(4400.0, 2210.0); }
float hgt(vec2 q) { vec2 u = uv(q); return (u.y < SEAM ? textureLod(tall2, up(u), 0.0).r : textureLod(tall, u, 0.0).r) * 32.0; }
void fragment() {
	float s = sin(tilt); float c = cos(tilt); vec2 e = (hub - p) / back; float D = back / k;
	vec3 dir = vec3(-e.x, c + e.y * s, -s + e.y * c); vec3 eye = vec3(0.0, -c * D, s * D);
	float down = max(.02, -dir.z); float t0 = (eye.z - 24.0) / down; float t1 = eye.z / down; vec3 q = eye + dir * t1; float hit = 0.0; float a = t0; float b = t1;
	for (int i = 1; i <= 16; i++) { float t = mix(t0, t1, float(i) / 16.0); vec3 r = eye + dir * t; if (hgt(vec2(r.x, -r.y)) > r.z + .3 && i < 16) { b = t; hit = 1.0; break; } a = t; }
	vec3 col;
	if (hit > .5) {
		for (int i = 0; i < 4; i++) { float m = (a + b) * .5; vec3 r = eye + dir * m; if (hgt(vec2(r.x, -r.y)) > r.z + .3) b = m; else a = m; }
		q = eye + dir * b; vec2 g = vec2(q.x, -q.y); float h = hgt(g + normalize(dir.xy * vec2(1.0, -1.0)) * 1.6); float roof = smoothstep(1.6, .7, h - q.z);
		float gx = hgt(g + vec2(1.2, 0.0)) - hgt(g - vec2(1.2, 0.0)); float gy = hgt(g + vec2(0.0, 1.2)) - hgt(g - vec2(0.0, 1.2)); float side = clamp(gx / (abs(gx) + abs(gy) + .01), -1.0, 1.0);
		vec3 wall = mix(vec3(.20, .29, .41), vec3(.38, .48, .60), .5 + .5 * side) * mix(.72, 1.0, clamp(q.z / 7.0, 0.0, 1.0));
		col = mix(wall, vec3(.90, .94, .97) + .03 * clamp((h - 8.0) / 12.0, 0.0, 1.0), roof);
	} else { vec2 g = vec2(q.x, -q.y); vec2 u = uv(g); col = u.y < SEAM ? textureLod(map2, up(u), 0.0).rgb : textureLod(map, u, 0.0).rgb; float sh = hgt(g + vec2(-3.0, 1.6)); col *= sh > 2.5 ? .74 : .95; }
	float d = length(q.xy) * k; col = mix(col, far_col, smoothstep(170.0, 400.0, d) * .9); COLOR = vec4(col, alpha * COLOR.a);
}"""
## The brick's version of it: a lit green screen, north at the top. Roads are the brightest thing, buildings are plain mid-green blocks, water is striped, and only he, the way there and what he's after are black
const OLD := """shader_type canvas_item; render_mode unshaded;
uniform sampler2D map : filter_linear, repeat_disable; uniform sampler2D tall : filter_linear, repeat_disable; uniform sampler2D map2 : filter_linear, repeat_disable; uniform sampler2D tall2 : filter_linear, repeat_disable; uniform vec2 at; uniform vec2 box; uniform float cell = 2.0; uniform float k = .74; uniform float span = 1500.0;
varying vec2 p;
void vertex() { p = VERTEX; }
float hgt(vec2 u, vec2 u2, bool far) { return far ? textureLod(tall2, u2, 0.0).r : textureLod(tall, u, 0.0).r; }
void fragment() {
	vec2 c = floor((p - box * .5) / cell); vec2 step_ = vec2(cell / k / span); vec2 g = floor(at / step_) + c; vec2 u = (g + .5) * step_; const vec2 M = vec2(1800.0 / 4400.0, 1800.0 / 2210.0); vec2 u2 = (u * 1800.0 + vec2(220.0, 2180.0)) / vec2(4400.0, 2210.0); bool far = u.y < .0111111;
	vec3 m = far ? textureLod(map2, u2, 0.0).rgb : textureLod(map, u, 0.0).rgb; float road = step(.90, min(m.r, min(m.g, m.b))); if (far && m.b > m.r + .25 && m.b > m.g + .1) road = 1.0;
	float on = step(.07, hgt(u, u2, far)); vec2 d = step_ * 1.0; float lid = 1.0 - on * step(.07, hgt(u + vec2(0.0, d.y), u2 + vec2(0.0, d.y) * M, far)) * step(.07, hgt(u + vec2(d.x, 0.0), u2 + vec2(d.x, 0.0) * M, far));
	vec3 col = mix(vec3(.576, .706, .275), vec3(.835, .925, .478), road);
	if (m.b > m.r + .10 && m.b > m.g + .015 && road < .5) col = mix(vec3(.49, .635, .30), vec3(.64, .765, .36), step(3.0, mod(g.y, 6.0)));
	col = mix(col, mix(vec3(.345, .459, .165), vec3(.235, .329, .11), lid), on); COLOR = vec4(col, COLOR.a);
}"""
const PAPER := Color("e4f5a0"); const INK := Color("0c1504") # what the marks are drawn in: a pale edge round solid black
const LCD := Vector2(228, 152); const RIM := Vector2(11, 10); const DOT := 3.0; const FINE := 2.0; var old := false; var mat2: ShaderMaterial
func _style() -> void: ## which phone he has decides which map he gets
	var o := int(G.s.get("phone", 0)) == 0; if o == old and mat2: return
	old = o
	if mat2 == null: mat2 = ShaderMaterial.new(); var s := Shader.new(); s.code = OLD; mat2.shader = s; mat2.set_shader_parameter("box", LCD); mat2.set_shader_parameter("cell", FINE); mat2.set_shader_parameter("span", TownMap.R.size.x)
	ground.material = mat2 if old else mat; ground.position = RIM if old else Vector2.ZERO; over.position = ground.position; queue_redraw(); ground.queue_redraw(); over.queue_redraw()
static func _plate(ci: CanvasItem, b: Rect2, r: float, c: Color) -> void: var sb := StyleBoxFlat.new(); sb.bg_color = c; sb.set_corner_radius_all(int(r)); sb.anti_aliasing = true; ci.draw_style_box(sb, b)
func _floor() -> void:
	if old: ground.draw_rect(Rect2(Vector2.ZERO, LCD), Color.WHITE)
	else: ground.draw_colored_polygon(shape(3.0), Color.WHITE)
func _case() -> void:
	if not old: draw_colored_polygon(shape(0.0), Color(.01, .015, .025, .97)); return
	var all := LCD + RIM * 2.0; _plate(self, Rect2(Vector2.ZERO, all + Vector2(0, 3)), 15, Color("1b3347")); _plate(self, Rect2(Vector2.ZERO, all), 15, Color("2f5470")); _plate(self, Rect2(Vector2(2, 2), all - Vector2(4, 6)), 13, Color("3f6a88")); _plate(self, Rect2(RIM - Vector2(6, 6), LCD + Vector2(12, 12)), 8, Color("0d1720"))
## A mark in square dots: rows of a little picture, hung on the same grid as the map
func _bits(o: Control, at: Vector2, rows: Array) -> void:
	var c := Vector2(roundf(at.x / DOT), roundf(at.y / DOT)); var h: int = rows.size(); var w_: int = (rows[0] as String).length()
	for y in h:
		for x in w_: if rows[y][x] != ".": o.draw_rect(Rect2((c + Vector2(x - w_ / 2, y - h / 2)) * DOT, Vector2(DOT, DOT)), INK if rows[y][x] == "#" else PAPER)
func _old_at(p: Vector3) -> Vector2: return LCD * .5 + Vector2(p.x - me.x, p.z - me.z) * k
func _old_rim(p: Vector3) -> Vector2:
	var g := _old_at(p) - LCD * .5; var q := LCD * .5 - Vector2(14, 14); var f := maxf(absf(g.x) / q.x, absf(g.y) / q.y); return LCD * .5 + (g / f if f > 1.0 else g)
const ARROW := ["...ooo...", "..oo#oo..", "..o###o..", ".oo###oo.", ".o#####o.", "oo#####oo", "o###o###o", "o##ooo##o", "ooooooooo"]
func _marks_old(w: World) -> void:
	var o := over; var t: float = UI.pad.t; var b := Rect2(Vector2.ZERO, LCD).grow(-DOT); var way: PackedVector3Array = Gps.now(w)
	for pass_ in 2: # a pale edge first, then black over it, so it reads across anything
		for i in way.size() - 1:
			var a := _old_at(way[i]); var e := _old_at(way[i + 1]); if not b.grow(200).has_point(a) and not b.grow(200).has_point(e): continue
			var n := int(a.distance_to(e) / 2.0) + 1
			for j in n: var v := (a.lerp(e, float(j) / n) / 2.0).round() * 2.0; if b.has_point(v): o.draw_rect(Rect2(v - Vector2.ONE * (4.0 if pass_ == 0 else 2.0), Vector2.ONE * (8.0 if pass_ == 0 else 4.0)), PAPER if pass_ == 0 else INK)
	if int(t * 4.0) % 2:
		for c in w.pcars + w.cops: if c.visible: var v := _old_at(c.global_position); if b.has_point(v): _bits(o, v, ["ooooo", "o#o#o", "oo#oo", "o#o#o", "ooooo"])
	var home: Dictionary = w.town.places.get("flat", {}); if not home.is_empty(): var v := _old_at(home.pos); if b.grow(-10).has_point(v): _bits(o, v, ["...o...", "..o#o..", ".o###o.", "o#####o", "o##o##o", "o##o##o", "ooooooo"])
	for p: Vector3 in Guide.pounds(w): _bits(o, _old_rim(p), ["ooooooo", "oo###oo", "oo#oooo", "o####oo", "oo#oooo", "o#####o", "ooooooo"])
	for e in w.owned(): var v := _old_at(e[0]); if b.grow(-10).has_point(v): _bits(o, v, ["ooooooo", "oo###oo", "o#ooo#o", "o#####o", "o##o##o", "ooooooo"] if e[1] == "car" else ["ooooooo", "ooo#o#o", "oo###oo", "o#o#o#o", "o#ooo#o", "ooooooo"])
	var gm := w.goal_mark(); if not w.to_goal(): gm = Vector3.INF # one square looks much like another on this screen, so only the one being followed
	if gm != Vector3.INF and fmod(t, 1.0) < .68: _bits(o, _old_rim(gm), ["ooooooo", "o#####o", "o#ooo#o", "o#o#o#o", "o#ooo#o", "o#####o", "ooooooo"])
	var wp := w.own_mark(); if gm == Vector3.INF and wp != Vector3.INF and fmod(t + .5, 1.0) < .68: _bits(o, _old_rim(wp), ["ooooooo", "o#ooo#o", "oo#o#oo", "ooo#ooo", "oo#o#oo", "o#ooo#o", "ooooooo"])
	var dir := posmod(roundi(-w.player_yaw() / (PI * .5)), 4); var rows: Array = ARROW # up, right, down, left
	for i in dir:
		var nx := []
		for y in 9:
			var l := ""
			for x in 9: l += rows[8 - x][y]
			nx.append(l)
		rows = nx
	_bits(o, LCD * .5, rows); _bits(o, Vector2(LCD.x - 12, 14), ["ooooooo", "o#ooo#o", "o##oo#o", "o#o#o#o", "o#oo##o", "o#ooo#o", "ooooooo"])
var ground: Control; var over: Control; var mat: ShaderMaterial; var slide := 0.0; var k := .74; var yaw := 0.0; var me := Vector3.ZERO; var tick := 0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE; set_anchors_preset(Control.PRESET_FULL_RECT); ground = Control.new(); over = Control.new(); mat = ShaderMaterial.new(); var s := Shader.new(); s.code = CODE; mat.shader = s; ground.material = mat
	for c: Control in [ground, over]: c.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(c)
	ground.draw.connect(_floor); over.draw.connect(_marks); draw.connect(_case)
	mat.set_shader_parameter("hub", hub()); mat.set_shader_parameter("tilt", TILT); mat.set_shader_parameter("back", FAR); mat.set_shader_parameter("span", TownMap.R.size.x); mat.set_shader_parameter("far_col", Color("7fa6bd"))
## Leaning like every other panel in the game
static func shape(i: float) -> PackedVector2Array: return PackedVector2Array([Vector2(i, i), Vector2(W - i * 1.2, i), Vector2(W - 34.0 - i * .9, H - i), Vector2(i, H - i)])
static func hub() -> Vector2: return Vector2(W * .46, H * .70)
static func make(t: Town) -> void: ## how tall everything is, as a small grey picture
	if tall: return
	var im := Image.create_empty(HP, HP, false, Image.FORMAT_L8); var z := HP / TownMap.R.size.x
	for b in t.buildings:
		if not TownMap.R.has_point(Vector2(b.pos.x, b.pos.z)): continue # the county has a picture of its own
		var c := (Vector2(b.pos.x, b.pos.z) - TownMap.R.position) * z; var v := clampf(float(b.get("h", 7.0)), 3.0, 23.0) / TALL; var pl := TownMap.plan(b, z, c); var bx := Rect2(c, Vector2.ZERO); for q in pl: bx = bx.expand(q)
		for y in range(maxi(0, floori(bx.position.y)), mini(HP, ceili(bx.end.y))): for x in range(maxi(0, floori(bx.position.x)), mini(HP, ceili(bx.end.x))): if Geometry2D.is_point_in_polygon(Vector2(x + .5, y + .5), pl): im.set_pixel(x, y, Color(v, v, v))
	tall = ImageTexture.create_from_image(im)
## Where a spot in the town falls on the little map. z of the answer: how far in front of the eye (below nothing means behind it)
func on(p: Vector3, up := 0.0) -> Vector3:
	var g := Vector2(p.x - me.x, p.z - me.z).rotated(yaw); var D := FAR / k; var s := sin(TILT); var c := cos(TILT); var f := -g.y; var dep := f * c - up * s + D
	if dep < D * .12: return Vector3(0, 0, -1)
	return Vector3(hub().x + FAR * g.x / dep, hub().y - FAR * (f * s + up * c) / dep, dep / D)
func has(q: Vector3, pad := 7.0) -> bool: return q.z > 0.0 and q.y > pad and q.y < H - pad and q.x > pad and q.x < W - pad - 34.0 * q.y / H
## Goals off the edge stay on the rim, pointing the way
func rim(p: Vector3) -> Vector2:
	var q := on(p); if has(q, 9.0): return Vector2(q.x, q.y)
	var g := Vector2(p.x - me.x, p.z - me.z).rotated(yaw).normalized(); var b := hub(); var lo := 0.0; var hi := 400.0
	for i in 12:
		var m := (lo + hi) * .5; var v := b + g * m
		if has(Vector3(v.x, v.y, 1.0), 9.0): lo = m
		else: hi = m
	return b + g * lo

func tend(w: World, e: float, mode: String, d: float) -> void:
	visible = e > .01; if not visible or w == null or not w.live: return
	if not TownMap.tex: TownMap.make(w.town)
	_style(); make(w.town); if mat.get_shader_parameter("map") != TownMap.tex: mat.set_shader_parameter("map", TownMap.tex); mat.set_shader_parameter("tall", tall); for q: ShaderMaterial in [mat, mat2]: q.set_shader_parameter("map2", TownMap.county()); q.set_shader_parameter("tall2", load("res://assets/land/tall.png"))
	position = Vector2(UI.margin() - 4 - (1.0 - e) * (W + 80.0), TOP); var want: float = ZOOM[int(G.settings.get("mapz", 0)) % 3] * (1.0 if mode == "foot" else .72); k = lerpf(k, want, 1.0 - exp(-7.0 * d)); yaw = w.cam_yaw; me = w.outside_pos()
	if old: mat2.set_shader_parameter("map", TownMap.tex); mat2.set_shader_parameter("tall", tall); mat2.set_shader_parameter("at", TownMap.uv(me)); k = [.80, 1.33, .50][int(G.settings.get("mapz", 0)) % 3] * (1.0 if mode == "foot" else .75); mat2.set_shader_parameter("k", k); yaw = 0.0; over.queue_redraw(); return
	mat.set_shader_parameter("at", TownMap.uv(me)); mat.set_shader_parameter("turn", Vector2(cos(-yaw), sin(-yaw))); mat.set_shader_parameter("k", k); over.queue_redraw()
func zoom() -> void: G.settings.mapz = (int(G.settings.get("mapz", 0)) + 1) % 3; G.save_settings(); Au.play("whoosh", 1.5, -14)

func _marks() -> void:
	var w: World = G.world; if w == null or not w.live or not TownMap.tex: return
	if old: _marks_old(w); return
	var o := over; var edge := shape(3.0); var t: float = UI.pad.t
	var way: PackedVector3Array = Gps.now(w)
	if way.size() > 1:
		var run := PackedVector2Array(); var hue: Color = Gps.GOAL if w.to_goal() else UI.ACID
		for i in way.size() - 1: # cut fine, so lines lie on the ground and never run through the eye
			var n := clampi(int(way[i].distance_to(way[i + 1]) / 14.0) + 1, 1, 24)
			for j in n + int(i == way.size() - 2):
				var q := on(way[i].lerp(way[i + 1], float(j) / n))
				if q.z > 0.0 and absf(q.x) < 900.0 and q.y < 700.0: run.append(Vector2(q.x, q.y))
				else: Gps.draw(o, run, edge, hue, 3.8); run = PackedVector2Array()
		Gps.draw(o, run, edge, hue, 3.8)
	var near := []; var shown := [hub()]
	for id in w.town.places: if TownMap.KIND.has(id): var dd: float = w.town.places[id].pos.distance_squared_to(me); if dd < 160000.0: near.append([dd, id])
	near.sort_custom(func(x, y): return x[0] < y[0])
	for e in near:
		var q := on(w.town.places[e[1]].pos, 5.0); var v := Vector2(q.x, q.y); if not has(q) or q.z > 2.6 or shown.any(func(x): return x.distance_to(v) < 21.0): continue
		shown.append(v); TownMap.icon(o, TownMap.KIND[e[1]], v, 7.4 * clampf(1.25 / q.z, .72, 1.1))
	if k > .6:
		for e in w.town.shops:
			if e.k == "empty" or e.pos.distance_squared_to(me) > 14400.0: continue
			var q := on(e.pos, 4.0); var v := Vector2(q.x, q.y); if has(q) and not shown.any(func(x): return x.distance_to(v) < 16.0): shown.append(v); TownMap.shop_icon(o, e.k, v, 5.4)
	for id in G.s.props: var q := on(w.town.buildings[int(id)].door, 4.0); if has(q): TownMap.icon(o, "home", Vector2(q.x, q.y), 6.4, Color.WHITE, UI.BLUE)
	for c in w.pcars + w.cops: if c.visible: var q := on(c.global_position); if has(q, 5.0): o.draw_circle(Vector2(q.x, q.y), 5, Color.WHITE); o.draw_circle(Vector2(q.x, q.y), 3.8, Color("2f6fe0") if int(t * 4) % 2 else UI.CORAL)
	for e in Motors.keys(): var q := on(Vector3(e.x, 0, e.z)); if has(q, 9.0): var v := Vector2(q.x, q.y); o.draw_circle(v, 9.4, Color.WHITE, true, -1, true); o.draw_circle(v, 8.0, Color("20507a"), true, -1, true); Icons.put(o, "key", v, 5.6)
	for p: Vector3 in Guide.pounds(w):
		var q := on(p); var v := Vector2(q.x, q.y) if has(q, 9.0) else rim(p); Guide.pound(o, v, 8.0)
	for e in w.owned(): var q := on(e[0]); if has(q, 8.0): TownMap.ride(o, e[1], Vector2(q.x, q.y), 8.0 if e[3] else 6.6, e[3])
	if w.cabs.b and w.cabs.b.visible and w.cabs.st in ["come", "stand"]: var q := on(w.cabs.b.global_position); TownMap.ride(o, "taxi", Vector2(q.x, q.y) if has(q, 8.0) else rim(w.cabs.b.global_position), 8.4, true)
	for c: Vector3 in w.tales.calls(): var q := on(c); if has(q, 7.0): Gps.diamond(o, Vector2(q.x, q.y), 5.2, Color("bfeaf2")) # somebody wants a word
	var gm := w.goal_mark(); if gm != Vector3.INF: Gps.diamond(o, rim(gm), 6.6)
	var wp := w.own_mark(); if wp != Vector3.INF: TownMap.pin(o, rim(wp), 7.0, UI.INK, UI.ACID)
	var h: float = yaw - w.player_yaw(); var ar := PackedVector2Array(); for v in [Vector2(0, -12), Vector2(8.6, 9), Vector2(0, 4.6), Vector2(-8.6, 9)]: var r: Vector2 = v.rotated(h); ar.append(hub() + Vector2(r.x, r.y * .78))
	o.draw_colored_polygon(ar, Color.WHITE); ar.append(ar[0]); o.draw_polyline(ar, Color.BLACK, 2.0, true)
	var n := rim(me + Vector3(0, 0, -9000)); o.draw_circle(n, 9.0, Color(0, 0, 0, .9), true, -1, true); o.draw_string(UI.F_TITLE, n + Vector2(-4.6, 5.2), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UI.PAPER)
	edge.append(edge[0]); o.draw_polyline(PackedVector2Array([Vector2(W - 2, 2), Vector2(W - 36, H - 1), Vector2(0, H - 1)]), UI.ACID, 3.0, true)

## The optional line across the top: which way he is facing, and where things are along it
static func line(ci: CanvasItem, w: World, s: Vector2) -> void:
	var hw := 190.0; var c := Vector2(s.x * .5, 20.0); var face := fposmod(rad_to_deg(-w.cam_yaw), 360.0); var px := hw / 62.0
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-hw - 14, 0), c + Vector2(hw + 14, 0), c + Vector2(hw + 4, 30), c + Vector2(-hw - 4, 30)]), Color(.01, .015, .025, .72))
	for a in range(0, 360, 15):
		var d := wrapf(a - face, -180.0, 180.0); if absf(d) > 60.0: continue
		var x := c.x + d * px; var fade := clampf((62.0 - absf(d)) / 16.0, 0.0, 1.0)
		if a % 45 == 0: var n: String = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"][a / 45]; var big := a % 90 == 0; var z := 19 if big else 14; ci.draw_string(UI.F_TITLE, Vector2(x - UI.F_TITLE.get_string_size(n, 0, -1, z).x * .5, c.y + 22), n, HORIZONTAL_ALIGNMENT_LEFT, -1, z, Color(UI.PAPER if big else Color("9fdde6"), fade))
		else: ci.draw_line(Vector2(x, c.y + 11), Vector2(x, c.y + 19), Color(UI.PAPER, .45 * fade), 1.6, true)
	var here := w.outside_pos()
	for e in [[w.own_mark(), 1], [w.goal_mark(), 0]]:
		if e[0] == Vector3.INF: continue
		var v: Vector3 = e[0] - here; var x := c.x + clampf(wrapf(rad_to_deg(atan2(v.x, -v.z)) - face, -180.0, 180.0), -60.0, 60.0) * px
		if e[1] == 1: TownMap.pin(ci, Vector2(x, c.y + 37), 6.0, UI.INK, UI.ACID)
		else: Gps.diamond(ci, Vector2(x, c.y + 34), 6.0)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-6, -2), c + Vector2(6, -2), c + Vector2(0, 6)]), UI.ACID)
