class_name Stadium
extends Node3D
## A match you can look at: the ground, the crowd and everybody on the pitch, following a Pitch about. grand: a proper stadium, or a park pitch if not.
const TURF := "shader_type spatial; render_mode specular_disabled, diffuse_lambert_wrap; uniform vec2 h = vec2(50.0, 32.0); uniform vec4 box = vec4(16.5, 20.0, 5.5, 9.2); uniform vec3 a : source_color = vec3(.29,.47,.26); uniform vec3 b : source_color = vec3(.35,.54,.30); uniform float worn = 0.0; uniform float mow = 5.0; uniform float shine = 0.0; varying vec3 q; void vertex(){ q = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; } float ln(float d, float w){ float f = fwidth(d); return 1.0 - smoothstep(.06, .06 + max(f, .012), abs(d)); } float n2(vec2 p){ return fract(sin(dot(floor(p), vec2(12.98,78.23))) * 43758.5); } void fragment(){ vec2 p = q.xz; vec2 s = abs(p); float st = step(.5, fract(p.x / (mow * 2.0))); vec3 c = mix(a, b, st); c *= .95 + .06 * step(.5, fract(p.y / (mow * 2.0))) + .05 * n2(p * 3.0); float w = worn * smoothstep(7.0, .0, length(vec2(h.x - 2.0 - s.x, p.y))) + worn * .5 * smoothstep(6.0, .0, length(p)); c = mix(c, vec3(.42,.36,.22), clamp(w, 0.0, .8)); float l = 0.0; float ins = step(s.x, h.x + .06) * step(s.y, h.y + .06); l = max(l, ln(s.x - h.x, .06)); l = max(l, ln(s.y - h.y, .06)); l = max(l, ln(p.x, .06)); l = max(l, ln(length(p) - 9.15 * h.x / 50.0, .06)); l = max(l, 1.0 - smoothstep(.14, .2, length(p))); vec2 e = vec2(h.x - s.x, s.y); for (int i = 0; i < 2; i++){ vec2 bb = i == 0 ? box.xy : box.zw; l = max(l, ln(e.x - bb.x, .06) * step(e.y, bb.y + .06)); l = max(l, ln(e.y - bb.y, .06) * step(e.x, bb.x + .06)); } float sp = 11.0 * h.x / 50.0; l = max(l, 1.0 - smoothstep(.12, .18, length(e - vec2(sp, 0.0)))); l = max(l, ln(length(e - vec2(sp, 0.0)) - 9.15 * h.x / 50.0, .06) * step(box.x, e.x)); l = max(l, ln(length(vec2(e.x, h.y - s.y)) - 1.0, .06)); ALBEDO = mix(c, vec3(.93), l * ins * .92); ROUGHNESS = 1.0 - shine * .5; }"
const FANS := "shader_type spatial; render_mode cull_disabled, specular_disabled, diffuse_lambert_wrap; uniform float joy = 0.0; uniform float side = 0.0; varying vec3 col; void vertex(){ float r = INSTANCE_CUSTOM.x; float mine = 1.0 - step(.02, abs(INSTANCE_CUSTOM.y - side)); float up = max(0.0, sin(TIME * (6.0 + r * 5.0) + r * 40.0)); VERTEX.y += up * (.04 + joy * mine * .42) ; VERTEX.y += joy * mine * .22 * step(1.5, UV2.x) * up; col = mix(COLOR.rgb, vec3(.93,.76,.63) * mix(.45, 1.05, INSTANCE_CUSTOM.z), step(.5, UV2.x)); } void fragment(){ ALBEDO = col; }"
var g: Pitch; var h := []; var ball: Node3D; var blobs: MultiMesh; var ring: MeshInstance3D; var ring2: MeshInstance3D; var fans := []; var joy := 0.0; var seen_ := []; var kits := []; var rec := []; var rt := 0.0; var play := -1.0; var boards := []; var grand := true; var bodies := true; var roll := Basis(); var rl := {}
func lay(p: Pitch, kits_: Array, o := {}) -> void: ## kits_: two of {a b c s pat k}. o: grand, night, rain, crowd 0 to 1, hero: {side, i, look}
	g = p; kits = kits_; grand = o.get("grand", true); PitchMoves.lend(); var hl := p.hl; var hw := p.hw; var t := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(hl * 2 + (26 if grand else 60), hw * 2 + (22 if grand else 60)); t.mesh = q; var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = TURF; m.set_shader_parameter("h", Vector2(hl, hw)); m.set_shader_parameter("box", Vector4(p.bx, p.bw, p.bx / 3.0, p.gw + 5.5 * hl / 50.0)); m.set_shader_parameter("worn", 0.0 if grand else .8); m.set_shader_parameter("mow", hl / 10.0)
	if o.get("rain", false): m.set_shader_parameter("a", Color("3a6b38")); m.set_shader_parameter("b", Color("437a41"))
	elif not grand: m.set_shader_parameter("a", Color("5c8a48")); m.set_shader_parameter("b", Color("639250"))
	t.material_override = m; add_child(t); var bare: bool = o.get("bare", false); if bare: t.queue_free() # there is a real ground under it already
	if not bare: for s in [-1.0, 1.0]: _goal(s)
	var white := Toys.flat(Color("f2f2ee")); if not bare: for x in [-1, 1]: for z in [-1, 1]: Toys.box(self, Vector3(.05, 1.5, .05), Vector3(x * hl, .75, z * hw), white); Toys.box(self, Vector3(.42, .28, .02), Vector3(x * hl - .22 * x, 1.34, z * hw), Toys.flat(Color(kits[0].a) if x < 0 else Color("ffd34d")))
	if grand: _bowl(o)
	ball = Node3D.new(); add_child(ball); var bm := SphereMesh.new(); bm.radius = .155; bm.height = .31; bm.radial_segments = 14; bm.rings = 7; var bi := MeshInstance3D.new(); bi.mesh = bm; var bs := ShaderMaterial.new(); bs.shader = Shader.new(); bs.shader.code = "shader_type spatial; render_mode specular_disabled; varying vec3 v; void vertex(){ v = normalize(VERTEX); } void fragment(){ vec3 a = abs(v); float d = max(max(a.x, a.y), a.z); float e = max(max(abs(dot(v, vec3(.577))), abs(dot(v, vec3(-.577,.577,.577)))), max(abs(dot(v, vec3(.577,-.577,.577))), abs(dot(v, vec3(.577,.577,-.577))))); ALBEDO = mix(vec3(.96), vec3(.12,.14,.2), max(step(.94, d), step(.95, e))); EMISSION = ALBEDO * .15; }"; bi.material_override = bs; ball.add_child(bi)
	blobs = MultiMesh.new(); blobs.transform_format = MultiMesh.TRANSFORM_3D; var bq := PlaneMesh.new(); bq.size = Vector2(1.15, 1.15); blobs.mesh = bq; blobs.instance_count = p.all.size() + 1; var mi := MultiMeshInstance3D.new(); mi.multimesh = blobs; var bl := ShaderMaterial.new(); bl.shader = Shader.new(); bl.shader.code = "shader_type spatial; render_mode unshaded, depth_draw_never, blend_mix; void fragment(){ float d = length(UV - .5) * 2.0; ALBEDO = vec3(.03,.07,.05); ALPHA = smoothstep(1.0, .1, d) * .52; }"; mi.material_override = bl; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3(-70, -1, -50), Vector3(140, 4, 100)); add_child(mi)
	ring = _ring(Color("5ff0ff"), .52); ring2 = _ring(Color("ffffff"), .42); var r := RandomNumberGenerator.new(); r.seed = hash([kits[0].a, kits[1].a, p.T[0][0].nm]); var he: Dictionary = o.get("hero", {})
	for x: Pitch.P in p.all:
		seen_.append(x.actn); if not bodies: continue
		var l: Dictionary = Pitch.look(r, kits[x.side], x.num, x.role == "k", o.get("sex", 0)); var n: Human
		if he.get("side", -1) == x.side and he.get("i", -1) == x.i: n = Human.make(he.look, 0)
		else: n = Human.make(l, 1); n.close_ok = false
		add_child(n); n.position = x.pos; n.rotation.y = x.yaw; h.append(n)
func _ring(c: Color, r: float) -> MeshInstance3D: var q := TorusMesh.new(); q.inner_radius = r - .07; q.outer_radius = r; q.rings = 28; q.ring_segments = 3; var n := MeshInstance3D.new(); n.mesh = q; n.scale.y = .12; n.material_override = Toys.flat(Color(c, .9), true, true); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n); return n
func _goal(s: float) -> void:
	var w := Toys.flat(Color("f6f6f2")); var x := s * g.hl; var gw := g.gw; var gh := g.gh; for z in [-1, 1]: var c := CylinderMesh.new(); c.top_radius = .06; c.bottom_radius = .06; c.height = gh; c.radial_segments = 8; c.rings = 1; var n := MeshInstance3D.new(); n.mesh = c; n.material_override = w; n.position = Vector3(x, gh * .5, z * gw); add_child(n)
	Toys.box(self, Vector3(.12, .12, gw * 2 + .12), Vector3(x, gh, 0), w); var L := PackedVector3Array(); var d := 1.8; var nz := int(gw * 5.0); var ny := int(gh * 5.0)
	for i in nz + 1: var z := lerpf(-gw, gw, float(i) / nz); L.append_array([Vector3(x, gh, z), Vector3(x + s * d * .55, gh - .06, z), Vector3(x + s * d * .55, gh - .06, z), Vector3(x + s * d, 0, z)])
	for i in ny + 1: var y := lerpf(0, gh - .06, float(i) / ny); var bx_ := lerpf(d, d * .55, y / gh); L.append_array([Vector3(x + s * bx_, y, -gw), Vector3(x + s * bx_, y, gw)]); for z in [-gw, gw]: L.append_array([Vector3(x, y, z), Vector3(x + s * bx_, y, z)])
	for i in 6: var xx := x + s * d * i / 6.0; var top_ := gh if i < 3 else lerpf(gh, 0, (i - 3) / 3.0); for z in [-gw, gw]: L.append_array([Vector3(xx, 0, z), Vector3(xx, top_, z)]); if i < 4: L.append_array([Vector3(xx, gh - .02, -gw), Vector3(xx, gh - .02, gw)])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = L; var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, a); var n := MeshInstance3D.new(); n.mesh = am; n.material_override = Toys.flat(Color(1, 1, 1, .42), true, true); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
	var st := Toys.flat(Color("c9ced6")); for z in [-1, 1]: Toys.box(self, Vector3(.05, gh - .1, .05), Vector3(x + s * d * .8, (gh - .1) * .5, z * gw), st)
const SPONSOR := ["FRESH & SAVE", "SALTWIRE ELECTRICS", "COSTLESS", "PEBBLE PHONES", "HARBOUR INN", "DAZZA'S VANS", "GULL & CO", "BIG KETTLE TEA", "QUIET CARRIAGE", "PASTY LINE", "UMBRELLA HUT", "TOLLGATE TYRES"]
func _bowl(o: Dictionary) -> void:
	var hl := g.hl; var hw := g.hw; var con := Toys.flat(Color("9aa3b0")); var seat := Toys.flat(Color(kits[0].a).lerp(Color("5a6478"), .35).darkened(.1)); var roof := Toys.flat(Color("dfe4ea")); var dark := Toys.flat(Color("2b3242")); var spots := []; var r := RandomNumberGenerator.new(); r.seed = 4; var full: float = o.get("crowd", .86)
	var tiers := 13; for s in 4: # both long sides, both ends
		var long := s < 2; var sg := 1.0 if s % 2 == 0 else -1.0; var w := (hl * 2 + 6.0) if long else (hw * 2 + 4.0); var off := (hw + 6.5) if long else (hl + 8.5); if long and sg > 0: continue # the camera sits on this side
		var n3 := Node3D.new(); add_child(n3); n3.position = Vector3(0, 0, sg * off) if long else Vector3(sg * off, 0, 0); n3.rotation.y = (0.0 if sg > 0 else PI) if long else sg * PI * .5
		Toys.box(n3, Vector3(w, 1.2, .3), Vector3(0, .6, 0), con); for i in tiers: var y := 1.0 + i * .52 + (1.4 if i > 6 else 0.0); var z := .7 + i * .86; Toys.box(n3, Vector3(w, .5, .88), Vector3(0, y - .1, z), con if i % 2 else seat); var cnt := int(w / .74); for j in cnt: if r.randf() < full and not absf(fposmod(j * .74, 14.0) - 7.0) < .5: spots.append([n3.transform * Transform3D(Basis(Vector3.UP, r.randf_range(-.3, .3)).scaled(Vector3.ONE * r.randf_range(.9, 1.1)), Vector3((j - cnt * .5) * .74 + r.randf_range(-.08, .08), y + .15, z)), s])
		Toys.box(n3, Vector3(w, 1.35, .2), Vector3(0, 1.0 + 6.9 * .52, .7 + 6.6 * .86), dark); Toys.box(n3, Vector3(w + 1, 11.6, .4), Vector3(0, 5.4, 12.3), Toys.flat(Color("6b7688"))); var rf := Toys.box(n3, Vector3(w + 2, .35, 10.6), Vector3(0, 11.8, 7.9), roof); rf.rotation.x = -.09; Toys.box(n3, Vector3(w + 2, .8, .25), Vector3(0, 12.0, 2.55), Toys.flat(Color(kits[0].a))); for i in int(w / 16) + 1: Toys.box(n3, Vector3(.25, 11, .25), Vector3(-w * .5 + i * 16.0 + 2, 6, 9.6), con)
	for i in 14: # the boards round the edge
		var c := [Color("173a5e"), Color("7a2230"), Color("e8c23a"), Color("1f5f4a"), Color("f2f2ee"), Color("4a2f6a")][i % 6] as Color; var b := Toys.box(self, Vector3(9.4, .9, .12), Vector3(-hl - 2 + (i % 11) * 10.0, .45, -hw - 3.6) if i < 11 else Vector3(0, -9, 0), Toys.flat(c)); if i > 10: b.free(); continue
		var t := Label3D.new(); t.text = SPONSOR[i % SPONSOR.size()]; t.font = UI.F_TITLE; t.font_size = 96; t.pixel_size = .0072; t.outline_size = 0; t.modulate = Color.WHITE if c.get_luminance() < .5 else Color("1c2230"); t.position = b.position + Vector3(0, 0, .08); add_child(t)
	for s in [-1, 1]: for i in 4: var c := [Color("e8c23a"), Color("173a5e"), Color("1f5f4a"), Color("7a2230")][i] as Color; Toys.box(self, Vector3(.12, .9, 10.0), Vector3(s * (hl + 4.6), .45, (i - 1.5) * 13.0 + (0 if absf(i - 1.5) > 1 else signf(i - 1.5) * 2)), Toys.flat(c))
	for x in [-1, 1]: for z in [-1]: Toys.box(self, Vector3(.7, 26, .7), Vector3(x * (hl + 14), 13, z * (hw + 14)), con); var p := Toys.box(self, Vector3(6, 4, .5), Vector3(x * (hl + 14), 27, z * (hw + 14)), Toys.flat(Color("fff8e0") if o.get("night", false) else Color("c9d2dc"), o.get("night", false))); p.rotation = Vector3(.35, -x * .7, 0)
	var fan := _fan(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = fan; mm.instance_count = spots.size(); var A := Color(kits[0].a); var B := Color(kits[1].a)
	for i in spots.size(): var home: bool = spots[i][1] != 2 or r.randf() < .06; var c := A if home else B; var x := r.randf(); c = c if x < .55 else (Color(kits[0 if home else 1].b) if x < .72 else [Color("2c3444"), Color("e6e2d8"), Color("6a7488"), Color("8a5a4a"), Color("40604f")][r.randi() % 5]); mm.set_instance_transform(i, spots[i][0]); mm.set_instance_color(i, c.darkened(r.randf() * .15)); mm.set_instance_custom_data(i, Color(r.randf(), 0.0 if home else 1.0, r.randf(), 0))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; var fm := ShaderMaterial.new(); fm.shader = Shader.new(); fm.shader.code = FANS; mi.material_override = fm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi); fans = [fm]
func _fan() -> ArrayMesh: ## somebody a long way off: a body, a head, two arms. UV2.x says which
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in [[Vector3(.42, .62, .26), Vector3(0, .36, 0), 0.0], [Vector3(.22, .25, .22), Vector3(0, .82, 0), 1.0], [Vector3(.10, .42, .12), Vector3(-.27, .46, -.05), 2.0], [Vector3(.10, .42, .12), Vector3(.27, .46, -.05), 2.0]]:
		var s: Vector3 = q[0] * .5; var c: Vector3 = q[1]; for f in [[Vector3.FORWARD, Vector3.RIGHT, Vector3.UP], [Vector3.RIGHT, Vector3.BACK, Vector3.UP], [Vector3.LEFT, Vector3.FORWARD, Vector3.UP], [Vector3.UP, Vector3.RIGHT, Vector3.BACK]]:
			var n: Vector3 = f[0]; var u: Vector3 = f[1]; var v: Vector3 = f[2]; for k in [[-1, -1], [1, 1], [1, -1], [-1, -1], [-1, 1], [1, 1]]: st.set_normal(n); st.set_uv2(Vector2(q[2], 0)); st.add_vertex(c + (n + u * k[0] + v * k[1]) * s)
	var m := st.commit(); return m
# ------------------------------------------------------------ every frame
func show_(d: float) -> void: ## put everybody where the match says they are
	if play >= 0.0: _again(d); return
	joy = maxf(0.0, joy - d * .22); for f in fans: f.set_shader_parameter("joy", clampf(joy, 0, 1))
	var i := 0; for p: Pitch.P in g.all:
		var y := .012; blobs.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * (0.0 if p.off else 1.0)), Vector3(p.pos.x, y, p.pos.z)))
		if bodies: _move(p, h[i], i, d)
		i += 1
	var bp := g.bp; blobs.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * clampf(.42 - bp.y * .02, .12, .42)), Vector3(bp.x, .014, bp.z))); var v := g.spin; if v.length() > .3: roll = Basis(v.cross(Vector3.DOWN).normalized(), v.length() * d / .125 * .8).orthonormalized() * roll if absf(v.normalized().y) < .99 else roll; roll = roll.orthonormalized()
	ball.position = bp + Vector3(0, .015, 0); ball.basis = roll; ring.visible = g.me != null and g.human >= 0 and not g.over and not g.me.off and g.phase != "goal"; if ring.visible: ring.position = g.me.pos + Vector3(0, .03, 0)
	var to = g.hot.get("to"); ring2.visible = g.human >= 0 and to is Pitch.P and to.side == g.human and to != g.me and g.own == null; if ring2.visible: ring2.position = to.pos + Vector3(0, .03, 0)
	rt -= d; if rt <= 0.0 and bodies: rt = 1.0 / 30.0; _keep()
func _move(p: Pitch.P, n: Human, i: int, _d: float) -> void:
	n.visible = not p.off; if p.off: return
	n.position = p.pos; n.rotation.y = p.yaw; if p.actn != seen_[i]: seen_[i] = p.actn; if n.ap.has_animation(p.act): n.play(p.act, p.acts, true); return
	var on := n.cur.begins_with("f_") or n.cur in ["trip", "trip_up"]; if on and not n.cur in PitchMoves.LOOP and n.ap.is_playing() and not (p.st == "" and n.cur in ["f_slide", "f_dive", "f_dive_l", "f_low", "f_low_l"] and p.v.length() > 1.5): return
	if n.cur == "trip" and p.st == "down": n.play("trip_up", 1.2, true); return
	var v := p.v.length(); if g.phase == "goal" and g.hot.has("joy"):
		var j: Pitch.P = g.hot.joy
		if p == j:
			if v > 2.0: n.play("f_wing", clampf(v / 5.0, .7, 1.4))
			elif not rl.has(g.goals.size()): rl[g.goals.size()] = true; n.play("f_knees", 1.0, true)
			return
		if j and p.side == j.side and v < 1.0: n.play("cheer"); return
		if j and p.side != j.side and v < .6 and i % 3 == 0: n.play("sad"); return
	if g.over and v < .5: n.play("cheer" if g.winner() == p.side else ("sad" if g.winner() >= 0 else "stand_a")); return
	if g.phase == "set" and g.dead.get("k", "") == "thr" and g.dead.by == p and g.dead.get("ready", false): n.play("f_in", .001); return
	if p.has_meta("wall") and v < .5: n.play("f_wall"); return
	if p.role == "k" and v < 1.2 and g.phase in ["play", "pens", "set"] and absf(g.bp.x - g.goal(p.side).x) < 34.0 and g.own != p: n.play("f_ready"); return
	if v < .35: n.play("idle" if n.stand == "" else "idle"); return
	n.go(v)
func _keep() -> void:
	var s := [g.bp, roll]; for i in h.size(): var n: Human = h[i]; s.append(n.position); s.append(n.rotation.y); s.append(n.cur); s.append(n.ap.current_animation_position if n.ap.is_playing() else 0.0)
	rec.append(s); if rec.size() > 30 * 9: rec.pop_front()
var stop_ := 0
func again(secs := 4.0, till := 0.0) -> void: play = maxf(0.0, rec.size() - secs * 30.0); stop_ = rec.size() - int(till * 30.0); ring.visible = false; ring2.visible = false ## show it once more
func _again(d: float) -> void:
	play += d * 30.0 * .55; var k := int(play); if k >= rec.size() - 1 or k >= stop_: play = -1.0; for n: Human in h: n.cur = ""
	if play < 0.0: return
	var a: Array = rec[k]; var b: Array = rec[k + 1]; var f := play - k; ball.position = (a[0] as Vector3).lerp(b[0], f) + Vector3(0, .015, 0); ball.basis = a[1]
	for i in h.size(): var n: Human = h[i]; var o := 2 + i * 4; n.position = (a[o] as Vector3).lerp(b[o], f); n.rotation.y = lerp_angle(a[o + 1], b[o + 1], f); blobs.set_instance_transform(i, Transform3D(Basis(), Vector3(n.position.x, .012, n.position.z))); if n.cur != a[o + 2]: n.play(a[o + 2], 1.0, true)
	for i in h.size(): var n: Human = h[i]; var o := 2 + i * 4; if n.ap.current_animation != "" and n.cur == a[o + 2]: n.ap.speed_scale = 0.0; n.ap.seek(minf(a[o + 3], n.ap.current_animation_length - .001), true)
	blobs.set_instance_transform(h.size(), Transform3D(Basis().scaled(Vector3.ONE * .4), Vector3(ball.position.x, .014, ball.position.z))); if play >= rec.size() - 2: play = -1.0; for n: Human in h: n.cur = ""
