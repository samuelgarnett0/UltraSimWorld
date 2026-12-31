class_name Boostball
extends Vg
## Boostball: football, but everybody's a car with a rocket up it. You can drive up the walls, jump twice, flip into the ball and fly if you've the fuel.
## opt: size 1 to 3 a side, skill 0 to 1, auto, mates [names], ranked, mins
const W := 46.0; const L := 70.0; const H := 15.0; const CR := 5.0; const GW := 14.0; const GH := 5.4; const GD := 5.0; const TOP := 21.0; const MAX := 33.0; const RIDE := .42; const STEP := 1.0 / 60.0
const CARS := {race = ["Whippet", "c_race", 1], hatchback_sports = ["Boy Racer", "c_hatchback_sports", 1], taxi = ["Meter Running", "c_taxi", 2], sedan_sports = ["Company Car", "c_sedan_sports", 3], van = ["No Tools Left Overnight", "c_van", 5], police = ["Panda", "c_police", 7], tractor = ["Harvest", "c_tractor", 9], suv_luxury = ["School Run", "c_suv_luxury", 11], firetruck = ["Blue Watch", "c_firetruck", 14], race_future = ["Tomorrow", "c_race_future", 18]}
const PAINT := {team = ["Team", Color.WHITE, 1], lime = ["Lime", Color("9be04a"), 2], pink = ["Rock", Color("ff7fc0"), 4], night = ["Midnight", Color("3a3f5e"), 6], cream = ["Custard", Color("ffe08a"), 10], gold = ["Trophy", Color("e8b02a"), 15]}
const FLAME := {gas = ["Gas", Color("ffb04a"), 1], blue = ["Pilot Light", Color("5fc8ff"), 3], green = ["Swamp", Color("8cff5a"), 5], pink = ["Candyfloss", Color("ff7ad0"), 8], white = ["Snow", Color("ffffff"), 12]}
const MODE := {match_ = ["MATCH", "Four minutes. Most goals wins."], moon = ["SUNDAY ON THE MOON", "Hardly any gravity and an enormous ball."], free = ["PRACTICE", "Just you, a ball and all the fuel you want."]}
class Racer extends RefCounted:
	var id := 0; var name := ""; var team := 0; var p := Vector3.ZERO; var v := Vector3.ZERO; var b := Basis(); var w := Vector3.ZERO; var node: Node3D; var wheels := []; var fire: Node3D; var ring: Node3D; var on := false; var fuel := 34.0; var thr := 0.0; var steer := 0.0; var pitch := 0.0; var roll := 0.0; var boost := false; var drift := false; var jumps := 0; var air := 0.0; var flip := 0.0; var fax := Vector3.ZERO; var spin := 0.0; var lie := 0.0; var gone := 0.0; var hitcd := 0.0
	var goals := 0; var saves := 0; var assists := 0; var shots := 0; var touch := 0; var score := 0; var bot := true; var think := 0.0; var aim := Vector3.ZERO; var want := 0.0; var go := false; var role := 0; var jt := 0.0; var err := Vector2.ZERO; var flash := 0.0; var stuck := 0.0; var fl_t := 0.0
var cars: Array[Racer] = []; var me: Racer; var bp := Vector3.ZERO; var bv := Vector3.ZERO; var bw := Vector3.ZERO; var br := 1.55; var ball: Node3D; var shade: Node3D; var guide := []; var stage: Node3D; var phase := "menu"; var mode := "match_"; var side := [0, 0]; var left := 240.0; var ot := false; var count := 0.0; var acc := 0.0; var grav := 11.0; var sk := .5; var size_ := 2; var pads_ := []; var padm: MultiMeshInstance3D; var path := []; var pt := 0.0
var ballcam := true; var cp := Vector3.ZERO; var cl := Vector3.ZERO; var rec_ := []; var rep := -1.0; var rep_i := 0; var last: Racer; var prev: Racer; var last_t := -9.0; var scorer: Racer; var sparks := []; var made := {}; var page := "play"; var end_t := 0.0; var won := false; var shake := 0.0; var clock := 0.0; var tc := [Color("4fa8ff"), Color("ff9a3a")]; var turn := 0.0
static func rec() -> Dictionary:
	if not G.s.has("bb"): G.s.bb = {xp = 0, lv = 1, car = "race", paint = "team", flame = "gas", goals = 0, saves = 0, played = 0}
	return G.s.bb
static func need(lv: int) -> int: return 400 + lv * 180
func build() -> void:
	levels = true; sk = o.get("skill", .5); size_ = o.get("size", 2); made.map = 0; if o.has("size") or o.get("auto", false): start(o.get("mode", "match_"))
	else: _garage()
# ------------------------------------------------------------ the garage
func _garage() -> void:
	phase = "menu"; modal = true; if stage: stage.free()
	stage = Node3D.new(); vp.add_child(stage); env.background_mode = Environment.BG_COLOR; env.background_color = Color("150c34"); cam.fov = 38; cam.transform = Transform3D(Basis(), Vector3(0, 1.9, 6.6)).looking_at(Vector3(0, .55, 0)); Toys.disc(stage, 2.4, Vector3(0, -.06, 0), Toys.flat(Color("241a4c")), .12); Toys.disc(stage, 2.5, Vector3(0, -.08, 0), Toys.flat(Color("ff4fa8"), true), .1); _show(); tune("battle", -20.0)
func _show() -> void:
	if made.has("car") and is_instance_valid(made.car): made.car.free()
	var r := rec(); made.car = _model(r.car, r.paint, 0, r.flame, true); stage.add_child(made.car)
func _model(car: String, paint_: String, team: int, flame: String, lit := false) -> Node3D:
	var h := Node3D.new(); var tint: Color = PAINT[paint_][1]; if paint_ == "team": tint = tc[team]
	var m := Toys.make(CARS[car][1]); h.add_child(m); m.name = "m"; _spray(m, tint); h.set_meta("wheels", ["front-left", "front-right", "back-left", "back-right"].map(func(q): return Toys.find(m, "wheel-" + q))); var f := Node3D.new(); h.add_child(f); f.position = Vector3(0, .42, -1.42); var c: Color = FLAME[flame][1]
	for q in [[.24, 1.0, .55], [.13, .62, 1.0]]: var cy := CylinderMesh.new(); cy.top_radius = 0.0; cy.bottom_radius = q[0]; cy.height = q[1]; cy.radial_segments = 10; cy.rings = 1; var n := MeshInstance3D.new(); n.mesh = cy; n.material_override = Toys.flat(Color(c if q[2] < 1.0 else c.lerp(Color.WHITE, .7), q[2]), true, true); n.rotation.x = -PI * .5; n.position.z = -q[1] * .5; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; f.add_child(n)
	f.visible = lit; h.set_meta("fire", f); return h
func _spray(m: Node3D, c: Color) -> void: ## whatever's brightly painted takes the colour; glass, tyres and chrome stay as they are
	var bd: MeshInstance3D = Toys.find(m, "body"); if bd == null: return
	var s: Shader = made.get("spray"); if s == null: s = Shader.new(); s.code = "shader_type spatial; render_mode specular_disabled, diffuse_lambert_wrap; uniform sampler2D t : source_color, filter_linear_mipmap; uniform vec3 c : source_color; void fragment(){ vec3 a = texture(t, UV).rgb; float hi = max(a.r, max(a.g, a.b)); float lo = min(a.r, min(a.g, a.b)); float s = (hi-lo)/max(hi,.01); float k = a.b > max(a.r,a.g)*1.02 ? smoothstep(.6,.72,s) : smoothstep(.25,.5,s); ALBEDO = mix(a * .7, c * (.40 + hi*.70), k); float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2); vec3 g = mix(c, vec3(1.0), .25); EMISSION = g * f * 1.1 + c * k * .16; ROUGHNESS = 1.0; }"; made.spray = s
	for i in bd.mesh.get_surface_count():
		var q := ShaderMaterial.new(); q.shader = s; q.set_shader_parameter("t", (bd.get_surface_override_material(i) as StandardMaterial3D).albedo_texture); q.set_shader_parameter("c", c); bd.set_surface_override_material(i, q)
# ------------------------------------------------------------ the ground
func start(m: String) -> void:
	mode = m; phase = "count"; modal = false; if stage: stage.free()
	stage = Node3D.new(); vp.add_child(stage); grav = 11.0 if m != "moon" else 5.0; br = 1.55 if m != "moon" else 2.1; _ground(); cam.fov = 74; env.background_mode = Environment.BG_SKY; var s := Sky.new(); s.sky_material = _dusk(m == "moon"); s.radiance_size = Sky.RADIANCE_SIZE_32; env.sky = s
	sun.light_color = Color("c9b8ff"); sun.light_energy = .75; env.ambient_light_color = Color("8f86d8"); sun.directional_shadow_max_distance = 60.0; env.ambient_light_energy = .85
	ball = Node3D.new(); stage.add_child(ball); var bm := Toys.ball(ball, br, Vector3.ZERO, _ball_skin(), 32); bm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON; shade = Toys.disc(stage, br * .9, Vector3(0, .04, 0), Toys.flat(Color(1, 1, 1, .20), true, true)); for i in 2: guide.append(Toys.disc(stage, .5, Vector3.ZERO, Toys.flat(Color(1, 1, 1, .5), true, true)))
	for g in guide: g.visible = false
	cars.clear(); side = [0, 0]; clock = 0.0; ot = false; left = float(o.get("mins", 4)) * 60.0; var n := size_ if m != "free" else 1; var tg := tags(6); var mates: Array = o.get("mates", []); var r := rec(); var ks := CARS.keys()
	for i in (n * 2 if m != "free" else 1):
		var c := Racer.new(); c.id = i; c.team = 0 if i < n else 1; c.bot = i > 0 or o.get("auto", false); c.name = (o.tag if o.get("tag", "") != "" else "You") if i == 0 else (mates[i - 1] if i - 1 < mates.size() and i < n else tg[i]); var car: String = r.car if i == 0 else ks[R.randi() % ks.size()]
		c.node = _model(car, r.paint if i == 0 else "team", c.team, r.flame if i == 0 else FLAME.keys()[R.randi() % 5]); c.wheels = c.node.get_meta("wheels"); c.fire = c.node.get_meta("fire"); stage.add_child(c.node); c.ring = Toys.disc(stage, 1.0, Vector3.ZERO, Toys.flat(Color(tc[c.team], .45), true, true)); cars.append(c); if i == 0: me = c
	_kick(); say(MODE[m][0], UI.ACID, 1.6, MODE[m][1]); _fit(); tune("battle", -24.0)
static func _dusk(moon: bool) -> ShaderMaterial: ## a sunset off a record sleeve
	var s := Shader.new(); s.code = "shader_type sky; uniform vec3 top : source_color; uniform vec3 mid : source_color; uniform vec3 low : source_color; uniform vec3 s1 : source_color; uniform vec3 s2 : source_color; float h(vec2 p){ return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); } void sky(){ float y = EYEDIR.y; vec3 c = mix(low, mid, smoothstep(0.0, .16, y)); c = mix(c, top, smoothstep(.10, .55, y)); float a = atan(EYEDIR.x, abs(EYEDIR.z)); vec2 q = vec2(a, asin(clamp(y, -1.0, 1.0)) - .27); float d = length(q); if (!AT_CUBEMAP_PASS) { float st = smoothstep(.0, .012, abs(fract(q.y * 17.0) - .5) - .5 + clamp(.62 + q.y * 1.6, .12, 1.0) * .5 ); float disc = smoothstep(.262, .256, d); c = mix(c, mix(s2, s1, smoothstep(-.24, .24, q.y)), disc * (q.y > .10 ? 1.0 : st)); vec2 g = floor(vec2(atan(EYEDIR.x, EYEDIR.z) * 60.0, y * 70.0)); c += vec3(.8, .85, 1.0) * step(.985, h(g)) * smoothstep(.45, .1, length(fract(vec2(atan(EYEDIR.x, EYEDIR.z) * 60.0, y * 70.0)) - .5)) * smoothstep(.15, .5, y) * (1.0 - disc); float b = floor(atan(EYEDIR.x, EYEDIR.z) * 26.0); float hh = .05 + .15 * h(vec2(b, 3.0)) * h(vec2(b, 9.0)) ; if (y < hh) { c = mix(top * .55, low, .10); vec2 w = vec2(atan(EYEDIR.x, EYEDIR.z) * 156.0, y * 130.0); if (h(floor(w)) > .72 && fract(w.x) > .3 && fract(w.y) > .4) c = mix(s1, s2, h(floor(w) + 4.0)) * .75; } } c += s2 * .20 * exp(-d * 4.0); COLOR = c; }"
	var m := ShaderMaterial.new(); m.shader = s; var C := ["120a34", "5a1f8a", "ff4f9a", "ffd95a", "ff3f8e"] if not moon else ["050a20", "10356a", "2fb8c8", "eafcff", "7fd8ff"]
	for i in 5: m.set_shader_parameter(["top", "mid", "low", "s1", "s2"][i], Color(C[i]))
	return m
func _ball_skin() -> ShaderMaterial:
	var s := Shader.new(); s.code = "shader_type spatial; render_mode specular_disabled; varying vec3 q; void vertex(){ q = normalize(VERTEX); } void fragment(){ vec3 a = abs(q); float best = 0.0; float two = 0.0; const float g = 1.618034; vec3 v[6] = vec3[6](vec3(0.0,1.0,g),vec3(0.0,1.0,-g),vec3(1.0,g,0.0),vec3(1.0,-g,0.0),vec3(g,0.0,1.0),vec3(g,0.0,-1.0)); for(int i=0;i<6;i++){ float d = abs(dot(q, normalize(v[i]))); if(d>best){ two=best; best=d; } else if(d>two){ two=d; } } float pent = smoothstep(.935,.942,best); float seam = 1.0-smoothstep(.0,.016,best-two); vec3 c = mix(vec3(.80,.82,.92), vec3(.10,.09,.20), pent); float rim = smoothstep(.018,.0,abs(best-.938)); float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5); ALBEDO = c*c; EMISSION = c*c*.20 + vec3(.25,.95,1.0)*(seam*(1.0-pent)*.9 + rim) + vec3(.6,.4,1.0)*f*.6; ROUGHNESS = 1.0; }"
	var m := ShaderMaterial.new(); m.shader = s; return m
## How far outside the walls a point is (minus: inside), and which way is out. A big box with every edge rounded, plus a box behind each goal mouth.
func sd(p: Vector3) -> Array:
	var c := Vector3(p.x, p.y - H * .5, p.z); var q := c.abs() - Vector3(W * .5 - CR, H * .5 - CR, L * .5 - CR); var d: float; var n: Vector3
	if q.x > 0.0 or q.y > 0.0 or q.z > 0.0: var m := Vector3(maxf(q.x, 0), maxf(q.y, 0), maxf(q.z, 0)); var ln := m.length(); d = ln - CR; n = m / ln * Vector3(signf(c.x), signf(c.y), signf(c.z))
	elif q.y > q.x and q.y > q.z: d = q.y - CR; n = Vector3(0, signf(c.y), 0)
	elif q.x > q.z: d = q.x - CR; n = Vector3(signf(c.x), 0, 0)
	else: d = q.z - CR; n = Vector3(0, 0, signf(c.z))
	if absf(p.z) > L * .5 - 6.0 and absf(p.x) < GW * .5 and p.y < GH:
		var dx := absf(p.x) - GW * .5; var dt := p.y - GH; var db := -p.y; var dz := absf(p.z) - L * .5 - GD; var g := maxf(maxf(dx, dt), maxf(db, dz)); if g < d: d = g; n = Vector3(signf(p.x), 0, 0) if g == dx else (Vector3.UP if g == dt else (Vector3.DOWN if g == db else Vector3(0, 0, signf(p.z))))
	return [d, n]
func _ground() -> void:
	var fl := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(W, L + GD * 2.0); fl.mesh = pl; fl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var s := Shader.new()
	s.code = "shader_type spatial; render_mode specular_disabled; uniform vec3 a : source_color; uniform vec3 b : source_color; varying vec3 q; float ln(float d, float w){ float f = fwidth(d)*.8; float x = abs(d); return 1.0-smoothstep(w-f, w+f, x) + exp(-max(x-w,0.0)*2.4)*.34; } float grid(vec2 p, float s){ vec2 g = abs(fract(p/s-.5)-.5)*s; vec2 f = fwidth(p); vec2 l = (1.0-smoothstep(vec2(.02), vec2(.03)+f, g))*clamp(.09/(f+.02),0.0,1.0); return max(l.x,l.y); } void vertex(){ q = VERTEX; } void fragment(){ vec2 p = q.xz; float e = smoothstep(2.0, 36.0, abs(p.y)); vec3 t = mix(vec3(.55,.35,1.0), p.y > 0.0 ? a : b, e); vec3 c = mix(vec3(.020,.016,.060), t*.12, e); vec3 g = t*(grid(p,2.0)*.34+grid(p,8.0)*.30); float l = max(ln(p.y,.12), ln(length(p)-6.5,.12)); l = max(l, max(ln(abs(p.y)-%f,.16)*step(abs(p.x),%f), max(ln(abs(p.x)-11.0,.11)*step(24.0,abs(p.y))*step(abs(p.y),%f), ln(abs(p.y)-24.0,.11)*step(abs(p.x),11.0)))); if(abs(p.y)>%f){ g = t*.45; } ALBEDO = c*3.0; EMISSION = c + g + mix(t, vec3(1.0), .45)*l*.95; ROUGHNESS = 1.0; }" % [L * .5, GW * .5, L * .5, L * .5]
	var m := ShaderMaterial.new(); m.shader = s; m.set_shader_parameter("a", tc[0]); m.set_shader_parameter("b", tc[1]); fl.material_override = m; stage.add_child(fl) # you shoot towards orange, up the pitch
	# the walls: walk round the edge, and up it
	var rim := []; var hx := W * .5 - CR; var hz := L * .5 - CR
	for i in 13: rim.append([Vector3(hx, 0, hz * (1.0 - i / 6.0)), Vector3.RIGHT])
	for i in range(1, 9): var a := i * PI / 16.0; rim.append([Vector3(hx, 0, -hz), Vector3(cos(a), 0, -sin(a))])
	for x in [hx * .8, GW * .5, GW * .25, 0.0, -GW * .25, -GW * .5, -hx * .8, -hx]: rim.append([Vector3(x, 0, -hz), Vector3.FORWARD])
	for i in range(1, 9): var a := i * PI / 16.0; rim.append([Vector3(-hx, 0, -hz), Vector3(-sin(a), 0, -cos(a))])
	for i in range(1, 13): rim.append([Vector3(-hx, 0, -hz * (1.0 - i / 6.0)), Vector3.LEFT])
	for i in range(1, 9): var a := i * PI / 16.0; rim.append([Vector3(-hx, 0, hz), Vector3(-cos(a), 0, sin(a))])
	for x in [-hx * .8, -GW * .5, -GW * .25, 0.0, GW * .25, GW * .5, hx * .8, hx]: rim.append([Vector3(x, 0, hz), Vector3.BACK])
	for i in range(1, 9): var a := i * PI / 16.0; rim.append([Vector3(hx, 0, hz), Vector3(sin(a), 0, cos(a))])
	var up_ := []; for i in 7: var a := -PI * .5 + i * PI / 12.0; up_.append([cos(a), CR + sin(a) * CR])
	up_.append([1.0, GH]); up_.append([1.0, 7.6]); up_.append([1.0, H - CR]); for i in range(1, 5): var a := i * PI / 12.0; up_.append([cos(a), H - CR + sin(a) * CR])
	var solid := SurfaceTool.new(); solid.begin(Mesh.PRIMITIVE_TRIANGLES); var glass := SurfaceTool.new(); glass.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rim.size() - 1: for j in up_.size() - 1:
		var A: Array = rim[i]; var B: Array = rim[i + 1]; var hole: bool = absf(A[0].z) == hz and absf(B[0].z) == hz and A[1].x == 0.0 and B[1].x == 0.0 and absf(A[0].x) <= GW * .5 + .01 and absf(B[0].x) <= GW * .5 + .01 and up_[j + 1][1] <= GH + .01; if hole: continue
		var q := [A[0] + A[1] * up_[j][0] * CR + Vector3(0, up_[j][1], 0), B[0] + B[1] * up_[j][0] * CR + Vector3(0, up_[j][1], 0), B[0] + B[1] * up_[j + 1][0] * CR + Vector3(0, up_[j + 1][1], 0), A[0] + A[1] * up_[j + 1][0] * CR + Vector3(0, up_[j + 1][1], 0)]; var st := solid if j < 6 else glass
		for k in [0, 1, 2, 0, 2, 3]:
			var v: Vector3 = q[k]; var t := clampf(v.z / (L * .5), -1, 1); var c: Color = Color("aeb9c8").lerp(tc[0] if t > 0 else tc[1], .35 + absf(t) * .5); st.set_color(Color(c * (.55 + .45 * clampf(v.y / 5.0, 0, 1)), 1.0) if j < 6 else Color(c.lightened(.3), .13 if j != 6 else .42)); st.set_normal(-(A[1] as Vector3) if j >= 6 else (Vector3.UP * (1.0 - up_[j][0]) - A[1] * up_[j][0]).normalized()); st.add_vertex(v)
	var W_ := "shader_type spatial; render_mode specular_disabled, cull_disabled%s; varying vec3 q; void vertex(){ q = VERTEX; } float gl(float x, float s){ float g = abs(fract(x/s-.5)-.5)*s; float f = fwidth(x); return (1.0-smoothstep(.03,.04+f,g))*clamp(.12/(f+.02),0.0,1.0); } void fragment(){ vec3 c = COLOR.rgb*COLOR.rgb; float g = max(gl(q.y,1.5), max(gl(q.x,4.0)*step(abs(q.x),%f), gl(q.z,4.0)*step(abs(q.z),%f)));"
	var sm := ShaderMaterial.new(); sm.shader = Shader.new(); sm.shader.code = W_ % ["", hx, hz] + " ALBEDO = c*.16; EMISSION = c*.05 + c*g*.75; ROUGHNESS = 1.0; }"; var gm := ShaderMaterial.new(); gm.shader = Shader.new(); gm.shader.code = W_ % [", unshaded, blend_add, depth_draw_never", hx, hz] + " ALBEDO = c*(.05 + g*.30 + (COLOR.a > .3 ? .35 : 0.0)); ALPHA = .8; }"
	for q in [[solid, sm], [glass, gm]]: var mi := MeshInstance3D.new(); mi.mesh = q[0].commit(); mi.material_override = q[1]; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; stage.add_child(mi)
	for s2 in [-1.0, 1.0]: # goals: posts that glow, a net
		var c: Color = tc[0] if s2 > 0 else tc[1]; var g := Toys.flat(c.lightened(.35), true); var z: float = s2 * L * .5
		for x in [-1.0, 1.0]: Toys.box(stage, Vector3(.35, GH, .35), Vector3(x * GW * .5, GH * .5, z), g)
		Toys.box(stage, Vector3(GW + .35, .35, .35), Vector3(0, GH, z), g); var net := Toys.flat(Color(c, .22), true, true); Toys.box(stage, Vector3(GW, GH, .05), Vector3(0, GH * .5, z + s2 * GD), Toys.flat(c.darkened(.45))); for x in [-1.0, 1.0]: Toys.box(stage, Vector3(.05, GH, GD), Vector3(x * GW * .5, GH * .5, z + s2 * GD * .5), net)
		Toys.box(stage, Vector3(GW, .05, GD), Vector3(0, GH, z + s2 * GD * .5), net)
	# the stands
	var st_ := Toys.flat(Color("1a1436") if mode != "moon" else Color("101c3a")); var ne := [Toys.flat(Color("ff4fa8"), true), Toys.flat(Color("4fe8ff"), true)]; for q in [[W * .5 + 1.2, 0, 0], [L * .5 + GD + 1.2, 1, 0]]:
		for s3 in [-1.0, 1.0]: for r in 6: var ln: float = (L if q[1] == 0 else W) + 8.0; var off: float = q[0] + 1.0 + r * 1.7; Toys.box(stage, Vector3(1.8, .8 + r * 1.2, ln) if q[1] == 0 else Vector3(ln, .8 + r * 1.2, 1.8), Vector3(s3 * off, (.8 + r * 1.2) * .5, 0) if q[1] == 0 else Vector3(0, (.8 + r * 1.2) * .5, s3 * off), st_).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; if r % 2 == 1: var hy: float = .8 + r * 1.2; Toys.box(stage, Vector3(.10, .12, ln) if q[1] == 0 else Vector3(ln, .12, .10), Vector3(s3 * (off - .92), hy, 0) if q[1] == 0 else Vector3(0, hy, s3 * (off - .92)), ne[r / 2 % 2]).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var bx := CapsuleMesh.new(); bx.radius = .34; bx.height = 1.3; bx.radial_segments = 6; bx.rings = 1; mm.mesh = bx; mm.instance_count = 1100
	for i in 1100: var r := R.randi() % 6; var end := R.randf() < .36; var s4 := -1.0 if R.randf() < .5 else 1.0; var y := .8 + r * 1.2 + .5; var u := R.randf_range(-.5, .5); var p := Vector3(s4 * (W * .5 + 2.2 + r * 1.7), y, u * (L + 6.0)) if not end else Vector3(u * (W + 6.0), y, s4 * (L * .5 + GD + 2.2 + r * 1.7)); mm.set_instance_transform(i, Transform3D(Basis(), p)); mm.set_instance_color(i, (tc[0] if p.z > R.randf_range(-24, 24) else tc[1]).lerp(Color.from_hsv(R.randf(), .4, .95), R.randf() * .8))
	var cr := MultiMeshInstance3D.new(); cr.multimesh = mm; var cmat := ShaderMaterial.new(); var cs := Shader.new(); cs.code = "shader_type spatial; render_mode specular_disabled; uniform float jump = .06; void vertex(){ float r = fract(sin(float(INSTANCE_ID)*12.9898)*43758.5); VERTEX.y += abs(sin(TIME*(5.0+r*4.0)+r*20.0))*jump; } void fragment(){ vec3 c = COLOR.rgb; float r = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6); ALBEDO = c*c*.35; EMISSION = c*c*r*.55; ROUGHNESS = 1.0; }"; cmat.shader = cs; cr.material_override = cmat; cr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; stage.add_child(cr); made.crowd = cmat
	# fuel: big ones in the corners and halfway, little ones all over
	pads_.clear(); for q in [[18, 0], [17, 27], [-17, 27]]: for s5 in [-1, 1]: pads_.append([Vector3(q[0] * s5, 0, q[1] * s5), true, 0.0])
	for q in [[0, 12], [7, 17], [-7, 17], [0, 24], [12, 9], [-12, 9], [19, 13], [-19, 13], [8, 29], [-8, 29], [9, 0]]: for s6 in [-1, 1]: pads_.append([Vector3(q[0] * (s6 if q[1] == 0 else 1), 0, q[1] * s6), false, 0.0])
	var pm := MultiMesh.new(); pm.transform_format = MultiMesh.TRANSFORM_3D; pm.use_colors = true; var cy := CylinderMesh.new(); cy.top_radius = .8; cy.bottom_radius = 1.0; cy.height = .16; cy.radial_segments = 16; cy.rings = 1; pm.mesh = cy; pm.instance_count = pads_.size() + 6; padm = MultiMeshInstance3D.new(); padm.multimesh = pm; var pmat := StandardMaterial3D.new(); pmat.vertex_color_use_as_albedo = true; pmat.vertex_color_is_srgb = true; pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; padm.material_override = pmat; padm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; stage.add_child(padm)
	for i in pads_.size(): _pad(i)
func _pad(i: int) -> void:
	var q: Array = pads_[i]; var big_: bool = q[1]; var up_: bool = q[2] <= 0.0; padm.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(1.6, 1, 1.6) if big_ else Vector3(.62, .6, .62)), q[0] + Vector3(0, .05, 0))); padm.multimesh.set_instance_color(i, (Color("ffd84a") if big_ else Color("ffb03a")) if up_ else Color("3a4250"))
	if big_: padm.multimesh.set_instance_transform(pads_.size() + i, Transform3D(Basis().scaled(Vector3(.62, 6.4, .62) if up_ else Vector3.ONE * .001), q[0] + Vector3(0, 1.1, 0))); padm.multimesh.set_instance_color(pads_.size() + i, Color("fff0a0"))
func lay() -> void:
	b("boost", Vector2(150, 118), 56, "", "g_boost", Color("ffb04a")); b("jump", Vector2(270, 90), 46, "", "jump", Color("8ce86a")); b("drift", Vector2(262, 206), 36, "", "drift", Color("7fd1ff")); b("cam", Vector2(56, 246), 30, "", "g_ball", Color("e8edf2")); pads = {"rt": "gas", "lt": "rev", JOY_BUTTON_A: "jump", JOY_BUTTON_B: "boost", JOY_BUTTON_X: "drift", JOY_BUTTON_Y: "cam", JOY_BUTTON_RIGHT_SHOULDER: "boost", JOY_BUTTON_LEFT_SHOULDER: "drift"}; feed_at = Vector2(12, 92)
# ------------------------------------------------------------ kick-off
func _kick() -> void:
	bp = Vector3(0, br + .02, 0); bv = Vector3.ZERO; bw = Vector3.ZERO; phase = "count"; count = 3.0 if mode != "free" else .4; rec_.clear(); last = null; prev = null; path.clear(); var sp := [[Vector2(0, 24)], [Vector2(9, 17), Vector2(0, 27)], [Vector2(11, 15), Vector2(-11, 15), Vector2(0, 27)]][clampi(size_ - 1, 0, 2)] as Array; if mode == "free": sp = [Vector2(0, 14)]
	for c in cars: var i := c.id % size_ if mode != "free" else 0; var s := 1.0 if c.team == 0 else -1.0; var q: Vector2 = sp[i]; c.p = Vector3(q.x * s, RIDE, q.y * s); c.b = Basis.looking_at(Vector3(c.p.x, 0, c.p.z).normalized(), Vector3.UP); c.v = Vector3.ZERO; c.w = Vector3.ZERO; c.fuel = 34.0; c.jumps = 0; c.flip = 0.0; c.gone = 0.0; c.air = 0.0; c.lie = 0.0; c.node.visible = true; c.think = R.randf() * .2 * (1.2 - sk); c.go = false; c.on = true
	cp = me.p + Vector3(0, 3, 8); cl = bp
# ------------------------------------------------------------ every moment
func tick(d: float) -> void:
	if phase == "menu":
		if made.has("car") and is_instance_valid(made.car): made.car.rotation.y += d * .7
		return
	if phase == "end": end_t += d; _look(d); return
	if rep >= 0.0: _replay(d); return
	clock += d
	if phase == "count":
		var was := ceili(count); count -= d; if count > 0.0 and ceili(count) != was and mode != "free": snd("ui", 1.0, -4.0)
		if count <= 0.0: phase = "play"; snd("confirm", 1.2, -2.0); if mode != "free": say("GO", UI.ACID, .7)
	elif phase == "scored":
		count -= d; if count <= 0.0: if rec_.size() > 60 and not headless() and not o.get("auto", false): rep = 0.0; rep_i = maxi(0, rec_.size() - 260); say("REPLAY", Color.WHITE, 1.2, scorer.name if scorer else ""); return
		else: _next()
	acc += d; var n := 0
	while acc >= STEP and n < 4: acc -= STEP; n += 1; _step(STEP)
	if phase == "play" and mode != "free":
		if not ot: left -= d
		if left <= 0.0 and not ot and bp.y < br + .3 or left < -6.0 and not ot:
			if side[0] != side[1]: _whistle()
			else: ot = true; made.ot0 = clock; say("NEXT GOAL WINS", UI.CORAL, 2.0); snd("boss"); _kick()
	_look(d); _fx(d); shake = maxf(0.0, shake - d * 2.0)
func _next() -> void:
	rep = -1.0; if ot or left <= 0.0: _whistle()
	else: _kick()
func _step(d: float) -> void:
	var live := phase != "count"; pt -= d; if pt <= 0.0: pt = .12; _foresee()
	for c in cars:
		if c.gone > 0.0:
			c.gone -= d; if c.gone <= 0.0: var s := 1.0 if c.team == 0 else -1.0; c.p = Vector3(R.randf_range(-10, 10), RIDE, s * 30.0); c.b = Basis.looking_at(Vector3(0, 0, -s), Vector3.UP); c.v = Vector3.ZERO; c.w = Vector3.ZERO; c.fuel = 34.0; c.node.visible = true; c.on = true
			continue
		if c.bot: _brain(c, d)
		elif c == me: _hands(c)
		if live: _drive(c, d)
	if live: _ball(d); _bumps()
	for i in pads_.size():
		var q: Array = pads_[i]
		if q[2] > 0.0:
			q[2] -= d; if q[2] <= 0.0: _pad(i)
		else: for c in cars: if c.gone <= 0.0 and c.fuel < 100.0 and c.p.y < 1.4 and Vector2(c.p.x - q[0].x, c.p.z - q[0].z).length() < (2.1 if q[1] else 1.5): c.fuel = 100.0 if q[1] else minf(100.0, c.fuel + 12.0); q[2] = 10.0 if q[1] else 4.0; _pad(i); if c == me: snd("gem" if q[1] else "coin", 1.0, -8.0); break
	if live and not headless(): rec_.append([bp, ball.basis, cars.map(func(c): return [c.p, c.b, c.boost and c.fuel > 0, c.gone > 0.0])]); if rec_.size() > 420: rec_ = rec_.slice(120)
func _hands(c: Racer) -> void:
	if not joyed and point() and c.on: _point(c); return
	c.steer = clampf(stick.x * 1.15, -1, 1); c.pitch = stick.y; c.drift = held.has("drift"); c.boost = held.has("boost"); c.roll = 0.0
	if joyed: c.thr = maxf(0.0, joy[5]) - maxf(0.0, joy[4])
	else: c.thr = 0.0 if stick.length() < .18 and not c.boost else (-1.0 if stick.y > .72 else 1.0)
	if c.drift and not c.on: c.roll = c.steer
static func point() -> bool: return int(G.settings.get("vgsteer", 0)) == 0
func _point(c: Racer) -> void: ## push the stick the way you want to go on the screen, and the car sorts out how
	c.pitch = 0.0; c.roll = 0.0; c.boost = held.has("boost"); c.drift = held.has("drift"); c.steer = 0.0; c.thr = 1.0 if c.boost else 0.0; if stick.length() < .18: return
	var f := cam.global_basis.z * -1.0; f.y = 0.0; if f.length() < .05: f = c.b.z
	f = f.normalized(); var r := Vector3(-f.z, 0, f.x); var go := (r * stick.x - f * stick.y).normalized(); var tb := bp - c.p; tb.y = 0.0; var help := kind([.75, .4, 0.0]); var sp := c.v.length()
	if help > 0.0 and phase == "play" and tb.length() > 1.0 and go.dot(tb.normalized()) > .80 and not path.is_empty(): # meant for the ball: line it up with their goal
		var hit: Vector3 = path[-1][0]; for x in path: if c.p.distance_to(x[0]) / maxf(17.0, sp) <= float(x[1]) + .08: hit = x[0]; break
		var own := 1.0 if c.team == 0 else -1.0; var gl := Vector3(0, 0, -own * (L * .5 + 1.0)); var gd := Vector3(gl.x - hit.x, 0, gl.z - hit.z).normalized(); var to := hit - gd * (br + minf(5.0, tb.length() * .3) * maxf(0.0, gd.dot(tb.normalized()))) - c.p; to.y = 0.0
		if to.length() > .5: go = go.lerp(to.normalized(), help).normalized()
	var l := go * c.b; var a := atan2(-l.x, l.z); c.steer = clampf(a * 2.4, -1, 1); c.thr = 1.0; if absf(a) > 1.2 and sp > 9.0: c.drift = true
	if absf(a) > 2.5 and sp < 7.0: c.thr = -1.0; c.steer = -c.steer
func down(id: String) -> void:
	match id:
		"jump":
			if phase in ["play", "scored"]:
				var s := Vector2(stick.x, stick.y); var tb := bp - me.p; if lvl() < 2 and not me.on and me.jumps == 1 and tb.length() < 6.5: var lb := tb * me.b; s = Vector2(clampf(-lb.x * .5, -1, 1), -signf(lb.z)).normalized() # the second one goes into the ball
				_jump(me, s)
		"cam": ballcam = not ballcam; Au.play("tick")
func _jump(c: Racer, s: Vector2) -> void:
	if c.gone > 0.0: return
	if c.lie > .1 and not c.on: c.v.y = 5.0; c.w = c.b.z * 7.0 * (1.0 if c.b.x.y > 0 else -1.0); c.lie = 0.0; return # on its roof: roll it over
	if c.on:
		c.v += c.b.y * 7.4; c.on = false; c.jumps = 1; c.air = 0.0; c.p += c.b.y * .12; if c == me: snd("dash", 1.3, -8.0)
	elif c.jumps < 2 and (c.jumps == 1 and c.air < 1.5 or c.jumps == 0):
		c.jumps = 2
		if s.length() < .4:
			c.v += Vector3.UP * 6.6; if c == me: snd("dash", 1.6, -8.0)
		else:
			var f := Vector3(c.b.z.x, 0, c.b.z.z).normalized(); var r := Vector3(-f.z, 0, f.x); var dir := (r * s.x - f * s.y).normalized(); c.v += dir * 9.5; c.v.y = maxf(c.v.y * .3, 0.0); c.flip = .62; c.fax = Vector3.UP.cross(dir).normalized(); if c == me: snd("dash", 1.0, -3.0)
			if c.v.length() > MAX: c.v = c.v.normalized() * MAX
func _drive(c: Racer, d: float) -> void:
	c.hitcd = maxf(0.0, c.hitcd - d); c.flash = maxf(0.0, c.flash - d); var q := sd(c.p); var n: Vector3 = -q[1]; var gap: float = -q[0]; var f := c.b.z; var fueled := c.boost and (c.fuel > 0.0 or mode == "free"); if fueled and mode != "free": c.fuel = maxf(0.0, c.fuel - 30.0 * d)
	var can := gap < RIDE + .22 and c.b.y.dot(n) > .45 and (c.jumps == 0 or c.air > .16) and c.flip <= 0.0 or c.on and gap < RIDE + .3
	if can and c.v.dot(n) < 3.5:
		c.on = true; c.air = 0.0; c.jumps = 0; c.lie = 0.0; c.w = Vector3.ZERO; c.p += n * (RIDE - gap) * minf(1.0, d * 24.0); var up_ := c.b.y.lerp(n, minf(1.0, d * 18.0)).normalized(); f = (f - up_ * f.dot(up_)).normalized(); var r := f.cross(up_).normalized() # right-hand side
		var vn := c.v.dot(n); c.v -= n * vn; var vf := c.v.dot(f); var vs := c.v.dot(r); var turn_ := c.steer * lerpf(3.3, 1.75, clampf(absf(vf) / MAX, 0, 1)) * clampf(absf(vf) / 5.0, 0, 1) * signf(vf) * (1.55 if c.drift else 1.0); c.spin = lerpf(c.spin, turn_, d * 12.0); f = f.rotated(up_, -c.spin * d); r = f.cross(up_).normalized()
		var top := TOP; if fueled: top = MAX
		if c.thr != 0.0 or fueled: var push := (c.thr if not fueled else 1.0); if signf(push) != signf(vf) and absf(vf) > .5: vf += push * 42.0 * d
		elif absf(vf) < top: vf = clampf(vf + push * (lerpf(19.0, 5.0, clampf(absf(vf) / TOP, 0, 1)) + (21.0 if fueled else 0.0)) * d, -14.0, top)
		if c.thr == 0.0 and not fueled: vf = move_toward(vf, 0.0, 9.0 * d)
		if absf(vf) > top: vf = move_toward(vf, top * signf(vf), 6.0 * d)
		vs *= exp(-(3.0 if c.drift else 13.0) * d); c.v = f * vf + r * vs; if n.y < .85: c.v += Vector3.DOWN * grav * .55 * d; c.v -= n * 2.0 * d; if n.y < .3 and absf(vf) < 4.0: c.on = false; c.v += n * 2.0 # not fast enough to stay up there
		c.b = Basis(up_.cross(f).normalized(), up_, f)
	else:
		c.on = false; c.air += d; c.v.y -= grav * d; if fueled: c.v += f * 24.0 * d
		if c.v.length() > MAX: c.v = c.v.normalized() * MAX
		if c.flip > 0.0:
			c.flip -= d; c.w = c.fax * 10.2; if c.flip < .3: c.v.y += grav * d * .6
			if c.flip <= 0.0: c.w *= .1
		else:
			var r := f.cross(c.b.y); var want := Vector3.ZERO
			if c.drift: want = -f * -c.steer * 5.6 + r * c.pitch * 4.2
			else: want = -c.b.y * c.steer * 3.6 + r * c.pitch * 4.2
			if absf(c.steer) + absf(c.pitch) < .15 and (not joyed or c.bot): want = c.b.y.cross(Vector3.UP) * 4.0 # finds its feet when you leave it alone
			c.w = c.w.lerp(want, minf(1.0, d * 6.0))
		if c.w.length() > .001: c.b = c.b.rotated(c.w.normalized(), c.w.length() * d).orthonormalized()
		if gap < RIDE + .1: # come down on something other than wheels
			c.p += n * (RIDE + .1 - gap); var vn := c.v.dot(n); if vn < 0.0: c.v -= n * vn * 1.25; c.v *= exp(-2.0 * d)
			if c.b.y.dot(n) > .2: c.jumps = 0; c.b = Basis(c.b.get_rotation_quaternion().slerp(Basis(n.cross(f - n * f.dot(n)).normalized(), n, (f - n * f.dot(n)).normalized()).get_rotation_quaternion(), minf(1.0, d * 9.0)))
			elif c.v.length() < 5.0: c.lie += d; if c.lie > .9: _jump(c, Vector2.ZERO)
	c.p += c.v * d; q = sd(c.p); if q[0] > -.2: c.p -= q[1] * (q[0] + .2); var vo: float = c.v.dot(q[1]); if vo > 0.0: c.v -= q[1] * vo * 1.1
func _ball(d: float) -> void:
	bv.y -= grav * d; bv *= exp(-.028 * d); if bv.length() > 46.0: bv = bv.normalized() * 46.0
	bp += bv * d; var q := sd(bp); if q[0] > -br: var n: Vector3 = q[1]; bp -= n * (q[0] + br); var vn := bv.dot(n); if vn > 0.0: bv -= n * vn * (1.62 if vn > 1.2 else 1.0); var tan_ := bv - n * bv.dot(n); bv -= tan_ * minf(1.0, .32 * d) + tan_ * (.05 if vn > 2.0 else 0.0); bw = bw.lerp((-n).cross(tan_) / br, .25); if vn > 5.0: snd("step", .6, -14.0 + vn * .5)
	if bw.length() > .01: ball.basis = ball.basis.rotated(bw.normalized(), minf(bw.length(), 20.0) * d).orthonormalized()
	if phase == "play" and absf(bp.z) > L * .5 + br * .8: _goal(0 if bp.z < 0.0 else 1)
	for c in cars:
		if c.gone > 0.0: continue
		var o0 := c.p + c.b.y * .34; var l := (bp - o0) * c.b; var e := Vector3(.68, .42, 1.34); var near := Vector3(clampf(l.x, -e.x, e.x), clampf(l.y, -e.y, e.y), clampf(l.z, -e.z, e.z)); var v := l - near; var ds := v.length(); if ds > br: continue
		var n := (c.b * (v / ds)) if ds > .01 else Vector3.UP; bp += n * (br - ds); var at_ := c.b * near; var cv := c.v + c.w.cross(at_); var rel := bv - cv; var vn := rel.dot(n)
		if vn < 0.0:
			bv -= n * vn * 1.32; c.v += n * vn * .10; if c.hitcd <= 0.0:
				c.hitcd = .12; var k := bp - c.p; k.y *= .40; var f := c.b.z; k = (k - f * k.dot(f) * .30).normalized(); bv += k * minf(-vn, 38.0) * .50; _touch(c, -vn)
func _touch(c: Racer, hard: float) -> void:
	bw += Vector3(bv.z, 0, -bv.x) * .1; c.touch += 1; if last != c: prev = last; last = c
	last_t = clock; snd("hit" if hard < 14.0 else "impact", R.randf_range(.8, 1.0), -14.0 + minf(hard, 30.0) * .42); if hard > 9.0: _burst(bp - (bp - c.p).normalized() * br, Color.WHITE, 8, hard * .3); if c == me: shake = minf(1.0, hard / 34.0)
	var own := 1.0 if c.team == 0 else -1.0 # your goal is at +z
	if hard > 5.0 and mode != "free": # was it going in, before or now?
		var th := _heading(); if th == 1 - c.team and clock - float(made.get("sh%d" % c.id, -9.0)) > 2.0: made["sh%d" % c.id] = clock; c.shots += 1; c.score += 20; if c == me: news("Shot on goal  +20", UI.ACID)
		if made.get("dang", -1) == c.team and th != c.team and bp.z * own > 20.0:
			c.saves += 1; c.score += 60; made.dang = -1; if c == me: say("SAVE", Color("7fd1ff"), 1.0); snd("level_up", 1.2, -6.0)
		else: news("%s saved it" % c.name, tc[c.team])
	path.clear(); pt = 0.0
func _heading() -> int: ## whose goal it's flying into: 0 yours, 1 theirs, -1 neither
	if absf(bv.z) < 7.0: return -1
	var g := L * .5 * signf(bv.z); var tt := (g - bp.z) / bv.z; if tt < 0.0 or tt > 2.6: return -1
	var x := bp.x + bv.x * tt; var y := bp.y + bv.y * tt - .5 * grav * tt * tt; return (0 if bv.z > 0 else 1) if absf(x) < GW * .5 - .4 and y < GH - .5 else -1
func _bumps() -> void:
	var h := _heading(); if h >= 0: made.dang = h
	elif absf(bv.z) < 4.0: made.dang = -1
	for i in cars.size(): for j in range(i + 1, cars.size()):
		var a := cars[i]; var c := cars[j]; if a.gone > 0.0 or c.gone > 0.0: continue
		var v := c.p - a.p; var ds := v.length(); if ds > 2.0 or ds < .01: continue
		var n := v / ds; a.p -= n * (2.0 - ds) * .5; c.p += n * (2.0 - ds) * .5; var vn := (c.v - a.v).dot(n); if vn > 0.0: continue
		for q in [[a, c, n], [c, a, -n]]: if q[0].team != q[1].team and q[0].v.length() > 30.0 and q[0].b.z.dot(q[2]) > .7 and phase == "play": _wreck(q[1], q[0]); break
		a.v += n * vn * .85; c.v -= n * vn * .85; if -vn > 6.0: snd("impact", .9, -14.0 - minf(a.p.distance_to(me.p), 30) * .3)
func _wreck(c: Racer, by: Racer) -> void:
	if c.gone > 0.0: return
	c.gone = 2.6; c.node.visible = false; c.fire.visible = false; by.score += 25; _burst(c.p, Color("ffb03a"), 18, 9.0); _burst(c.p, Color("4a4640"), 12, 5.0); snd("impact", .5, -2.0 - c.p.distance_to(me.p) * .3); news("%s wrote off %s" % [by.name, c.name], tc[by.team])
func _goal(t: int) -> void:
	if mode == "free": side[0] += 1; snd("big_kill"); _burst(bp, tc[1 - t], 26, 14.0); _kick(); return
	side[t] += 1; scorer = last if last and last.team == t else (prev if prev and prev.team == t else null); phase = "scored"; count = 2.2; var ow := "" if scorer == last else "OWN GOAL"
	if scorer: scorer.goals += 1; scorer.score += 100; if scorer == last and prev and prev != scorer and prev.team == t: prev.assists += 1; prev.score += 50
	say("GOAL" if ow == "" else ow, tc[t], 2.0, scorer.name if scorer and ow == "" else (last.name if last else "")); news("%s scores" % (scorer.name if scorer else ["Blue", "Orange"][t]), tc[t]); snd("big_kill", .8, 0.0); snd("level_up" if t == 0 else "downed", 1.0, -4.0); shake = 1.0; for c in [tc[t], Color.WHITE]: _burst(bp, c, 30, 15.0)
	made.crowd.set_shader_parameter("jump", .9); for c in cars: var v := c.p - bp; if v.length() < 14.0: c.v += v.normalized() * 14.0 + Vector3.UP * 5.0; c.on = false; c.jumps = 1; c.air = .3; c.w = Vector3(R.randf_range(-4, 4), 0, R.randf_range(-4, 4))
	if scorer == me: var r := rec(); r.goals += 1
	ball.visible = false; bp = Vector3(0, -30, 0) if false else bp; bv = Vector3.ZERO
# ------------------------------------------------------------ how the others drive
func _foresee() -> void:
	path.clear(); var p := bp; var v := bv; var d := .05
	for i in 60:
		v.y -= grav * d; p += v * d; var q := sd(p); if q[0] > -br: p -= q[1] * (q[0] + br); var vn := v.dot(q[1]); if vn > 0.0: v -= q[1] * vn * 1.6
		if i % 3 == 2: path.append([p, (i + 1) * d])
func _brain(c: Racer, d: float) -> void:
	var q := foes_at(sk) if c.team != me.team else mates_at(lerpf(.4, .8, sk)); if c == me: q = o.get("dull", sk)
	if o.get("auto", false) and c.team == me.team: q = o.get("mine", sk)
	c.think -= d; c.jt = maxf(0.0, c.jt - d); var own := 1.0 if c.team == 0 else -1.0; var gl := Vector3(0, 1.5, -own * (L * .5 + 1.0)); var home := Vector3(0, 0, own * L * .5)
	if c.think <= 0.0 and path.size() > 0:
		c.think = lerpf(.30, .07, q); var rank := 0; var mine := _reach(c); for e in cars: if e != c and e.team == c.team and e.gone <= 0.0 and _reach(e) + (_after(e) if e == me and not me.bot else 0.0) < mine: rank += 1
		c.role = rank; c.err = Vector2(R.randf_range(-1, 1), R.randf_range(-1, 1)) * lerpf(3.4, .5, q)
		var hit: Array = path[-1]; for x in path: if (x[0] as Vector3).y < br + lerpf(.8, 1.6, q) and c.p.distance_to(x[0]) / maxf(17.0, c.v.length()) <= float(x[1]) + .08: hit = x; break
		var bq: Vector3 = hit[0]; var tm: float = hit[1]
		if rank == 0 or c.p.distance_to(bp) < 6.0 and rank < 2: # go and hit it
			var aim_ := gl + Vector3(c.err.x, 0, 0); var danger := bq.z * own > L * .5 - 16.0; var dir := Vector3(aim_.x - bq.x, 0, aim_.z - bq.z).normalized(); if danger: dir = Vector3(bq.x - home.x, 0, bq.z - home.z).normalized() * .8 + dir * .2 # just get it out
			var side_ := Vector3(bq.x - c.p.x, 0, bq.z - c.p.z).normalized().dot(dir.normalized()); var tgt := bq - dir.normalized() * (br + .5)
			if side_ < .1: var off := Vector3(-dir.z, 0, dir.x) * signf((c.p - bq).dot(Vector3(-dir.z, 0, dir.x)) + .01); tgt = bq - dir.normalized() * 9.0 + off * 6.0 # wrong side of it: go round
			elif side_ < .85: tgt = bq - dir.normalized() * (br + minf(7.0, c.p.distance_to(bq) * .42))
			c.aim = tgt; var need_ := Vector2(tgt.x - c.p.x, tgt.z - c.p.z).length() / maxf(tm, .05); c.want = clampf(need_, 12.0, MAX); c.go = c.want > TOP - 1.0 and R.randf() < q + .35
		elif rank == 1 and size_ > 1: # hang about for the pass, or go and fill up
			c.aim = Vector3(clampf(-bp.x * .6, -13, 13), 0, bp.z + own * 14.0); c.want = 17.0; c.go = false; if c.fuel < 40.0: var pd := _fuel(c, 24.0); if pd != Vector3.ZERO: c.aim = pd; c.want = TOP
		else: c.aim = Vector3(clampf(bp.x * .3, -5, 5), 0, own * (L * .5 - 5.0)); c.want = 16.0; c.go = false; if c.fuel < 30.0 and bp.z * own < 0.0: var pd := _fuel(c, 16.0); if pd != Vector3.ZERO: c.aim = pd
	var goal_ := c.aim; if absf(c.p.z) > L * .5 - .8 and (absf(goal_.x) > GW * .5 - 1.5 or absf(goal_.z) < L * .5 - 1.0): goal_ = Vector3(clampf(c.p.x, -GW * .5 + 2.4, GW * .5 - 2.4) * .8, 0, signf(c.p.z) * (L * .5 - 6.0)) # in the net: out the front first
	c.aim.z = clampf(c.aim.z, -L * .5 + 1.2, L * .5 - 1.2); c.aim.x = clampf(c.aim.x, -W * .5 + 1.5, W * .5 - 1.5); if absf(c.p.z) <= L * .5 - .8: goal_ = c.aim
	var l := (goal_ - c.p) * c.b; var a := atan2(-l.x, l.z); var ds := Vector2(l.x, l.z).length(); var sp := c.v.length()
	c.steer = clampf(a * 2.4, -1, 1); c.pitch = 0.0; c.drift = absf(a) > 1.25 and sp > 9.0 and c.on; c.thr = 1.0; c.boost = false; if absf(a) > 2.5 and ds < 7.0: c.thr = -1.0; c.steer = -c.steer
	if sp > c.want + 1.5 and c.role > 0 or ds < 3.0 and c.role > 1: c.thr = 0.0 if sp < 6.0 else -.4
	if c.role == 0 and phase == "play" and clock > 0: c.boost = c.go and absf(a) < .35 and c.fuel > 0.0 and sp < MAX - .8 and (c.on or c.b.z.y > .1)
	if not c.on: c.steer = 0.0 # rights itself
	var tb := bp - c.p; var td := tb.length(); var fa := Vector3(c.b.z.x, 0, c.b.z.z).normalized().dot(Vector3(tb.x, 0, tb.z).normalized()); var cl_ := (c.v - bv).dot(tb.normalized())
	if c.role == 0 and phase == "play": # leave the ground for it
		if c.on and c.jt <= 0.0 and fa > .86 and cl_ > 5.0 and td < cl_ * .34 + 2.2 and R.randf() < lerpf(.10, .5, q): if bp.y > br + .7 and bp.y < 5.0 or td < 4.4 and tb.normalized().dot(Vector3(0, 0, -own)) > .3: _jump(c, Vector2.ZERO); c.jt = 1.3; c.fl_t = clampf((td - 2.7) / maxf(cl_, 6.0), .06, .42)
		if not c.on and c.jumps == 1 and c.fl_t > 0.0: c.fl_t -= d; if c.fl_t <= 0.0 and td < 5.2: var lb := tb * c.b; _jump(c, Vector2(clampf(-lb.x * .5, -1, 1), -1).normalized())
		if not c.on and q > .72 and bp.y > 4.0 and c.fuel > 15.0 and c.flip <= 0.0 and td < 13.0: var u := (tb + bv * .3 + Vector3.UP * 2.0).normalized(); c.w = c.b.z.cross(u) * 5.0; c.boost = c.b.z.dot(u) > .8 # up after it
	if c.on and sp < 1.2 and phase == "play" and c.thr != 0.0:
		c.stuck += d; if c.stuck > 1.0: c.stuck = 0.0; c.v += -c.b.z * 8.0; c.think = .0
	else: c.stuck = 0.0
func _after(c: Racer) -> float: var tb := bp - c.p; return .1 if tb.length() < 15.0 and c.v.dot(tb.normalized()) > 7.0 else 1.8 ## you only count as going for it when you are
func _reach(c: Racer) -> float: var own := 1.0 if c.team == 0 else -1.0; return (c.p.distance_to(bp) + (6.0 if (c.p.z - bp.z) * own < -1.0 else 0.0)) / maxf(14.0, c.v.length())
func _fuel(c: Racer, far: float) -> Vector3:
	var bs := far; var r := Vector3.ZERO; for q in pads_: if q[2] <= 0.0: var ds := c.p.distance_to(q[0]) * (.6 if q[1] else 1.0); if ds < bs: bs = ds; r = q[0]
	return r
# ------------------------------------------------------------ what you see
func _look(d: float) -> void:
	ball.position = bp; if phase in ["play", "count"]: ball.visible = true
	shade.position = Vector3(bp.x, .05, bp.z); shade.visible = ball.visible and bp.y > br + .4; shade.scale = Vector3.ONE * clampf(1.4 - bp.y * .04, .7, 1.4)
	for c in cars: _place(c, d)
	if o.get("auto", false) and headless(): return
	var f := Vector3(c_fwd(me).x, 0, c_fwd(me).z).normalized(); var tb := bp - me.p; var want: Vector3; var at_: Vector3; var fast := clampf(me.v.length() / MAX, 0, 1)
	if ballcam and phase != "end": var fl := Vector3(tb.x, 0, tb.z); fl = fl.normalized() if fl.length() > 1.0 else f; want = me.p - fl * (6.6 + fast * .8) + Vector3(0, 2.9 - clampf(tb.y * .09, 0, 1.6), 0); var ld := tb.normalized(); ld.y = clampf(ld.y, -.2, .42); at_ = me.p + ld * 9.0 + Vector3(0, 1.0, 0)
	else: want = me.p - f * (6.4 + fast * .8) + Vector3(0, 2.8, 0); at_ = me.p + f * 8.0 + Vector3(0, .8, 0)
	var q := sd(want); if q[0] > -.5: want -= q[1] * (q[0] + .5)
	cp = cp.lerp(want, 1.0 - exp(-d * 9.0)); cl = cl.lerp(at_, 1.0 - exp(-d * 13.0)); cam.position = cp + Vector3(R.randf_range(-1, 1), R.randf_range(-1, 1), 0) * shake * .12; if cp.distance_to(cl) > .5: cam.look_at(cl, Vector3.UP)
	cam.fov = lerpf(cam.fov, 70.0 + fast * 14.0 + (4.0 if me.boost and me.fuel > 0 else 0.0), d * 5.0); made.crowd.set_shader_parameter("jump", move_toward(float(made.crowd.get_shader_parameter("jump") if made.crowd.get_shader_parameter("jump") != null else .06), .06, d * .3))
func c_fwd(c: Racer) -> Vector3: return c.b.z if absf(c.b.z.y) < .9 else -c.b.y * signf(c.b.z.y)
func _place(c: Racer, d: float) -> void:
	c.node.transform = Transform3D(c.b, c.p - c.b.y * RIDE); c.fire.visible = c.boost and (c.fuel > 0.0 or mode == "free") and c.gone <= 0.0 and phase != "count"; c.fire.scale = Vector3(1, 1, R.randf_range(.8, 1.25)); c.ring.visible = c.gone <= 0.0; c.ring.position = Vector3(c.p.x, .035, c.p.z); var vf := c.v.dot(c.b.z); made["w%d" % c.id] = made.get("w%d" % c.id, 0.0) + vf * d / .3
	for i in 4: var w: Node3D = c.wheels[i]; if w: w.rotation = Vector3(made["w%d" % c.id], -c.steer * .42 if i < 2 else 0.0, 0)
	if c.fire.visible and c == me and fmod(t, .12) < d: snd("dash", .5, -20.0)
	if c.fire.visible and sparks.size() < 16 and R.randf() < d * 16.0: _burst(c.p - c.b.z * 1.7, FLAME[rec().flame][1] if c == me else Color("ffb04a"), 2, 1.2, .3)
func _burst(p: Vector3, c: Color, n: int, sp: float, life := .7) -> void:
	if headless() or sparks.size() > 24: return
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var bx := BoxMesh.new(); mm.mesh = bx; mm.instance_count = n; var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = Toys.flat(c, true); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(p - Vector3.ONE * 20, Vector3.ONE * 40); stage.add_child(mi); var l := []; var v := []; for i in n: l.append(p); v.append(Vector3(R.randf_range(-1, 1), R.randf_range(-.3, 1), R.randf_range(-1, 1)) * sp)
	for i in n: mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * .01), p))
	sparks.append([mi, l, v, life, life, .16 + sp * .012])
func _fx(d: float) -> void:
	for x in sparks.duplicate():
		x[3] -= d; if x[3] <= 0.0: x[0].queue_free(); sparks.erase(x); continue
		for i in x[1].size(): x[2][i].y -= 8.0 * d; x[1][i] += x[2][i] * d; x[0].multimesh.set_instance_transform(i, Transform3D(Basis(Vector3(1, 1, 0).normalized(), i + x[3] * 6.0).scaled(Vector3.ONE * x[5] * x[3] / x[4]), x[1][i]))
func _replay(d: float) -> void: # the last few seconds again, from the stands
	rep += d * 60.0 * .85; var i := rep_i + int(rep); if i >= rec_.size() or rec_.is_empty(): ball.visible = true; _next(); return
	var q: Array = rec_[i]; ball.visible = true; ball.position = q[0]; ball.basis = q[1]; shade.position = Vector3(q[0].x, .05, q[0].z)
	for j in cars.size(): var c := cars[j]; var x: Array = q[2][j]; c.node.visible = not x[3]; c.node.transform = Transform3D(x[1], x[0] - x[1].y * RIDE); c.fire.visible = x[2]; c.ring.position = Vector3(x[0].x, .035, x[0].z)
	var g := 1.0 if rec_[-1][0].z > 0 else -1.0; var fr := Vector3(15.0 * signf(rec_[rep_i][0].x + .01), 6.5, g * 12.0); cam.position = fr; cam.look_at((q[0] as Vector3) * Vector3(1, .8, 1), Vector3.UP); cam.fov = 48.0; cp = me.p + Vector3(0, 3, 8)
func tapped(_p: Vector2) -> void: if rep >= 0.0: ball.visible = true; _next()
# ------------------------------------------------------------ full time
func _whistle() -> void:
	if phase == "end": return
	phase = "end"; end_t = 0.0; rep = -1.0; held.clear(); modal = true; zi = 0; won = side[0] > side[1]; var l := cars.duplicate(); l.sort_custom(func(a, b_): return a.score > b_.score); l = l.filter(func(c): return c.team == (0 if won else 1)); made.best = l[0]; var r := rec(); r.played += 1; r.saves += me.saves; made.xp = me.score + (260 if won else 110); made.lv0 = r.lv; r.xp += made.xp; while r.xp >= need(r.lv): r.xp -= need(r.lv); r.lv += 1
	snd("level_up" if won else "downed"); if o.get("auto", false): _out()
func _out() -> void: finish({win = won, k = me.goals, d = 0, a = me.assists, saves = me.saves, shots = me.shots, score = side.duplicate(), mvp = made.best == me, best = made.best.name, secs = clock, game = "bb", ot = ot, board = cars.map(func(c): return [c.name, c.goals, c.assists, c.saves, c.shots, c.touch, c.score])})
func quit_() -> void:
	if phase == "menu" or mode == "free": finish({quit = true, seen = true, free = true}); return
	super.quit_()
func pauses() -> Array: return ([["START AGAIN", _kick]] if mode == "free" else []) + [["STEERING: " + ("POINT WHERE TO GO" if point() else "LEFT AND RIGHT"), func(): G.settings.vgsteer = 1 if point() else 0; G.save_settings(); pause()]]
func back() -> void:
	if phase == "menu":
		if page != "play": page = "play"
		else: quit_()
	elif phase == "end": _out()
func paint(c: Control) -> void:
	match phase:
		"menu": _menu(c)
		"end": _full(c)
		_: _glass(c)
func _menu(c: Control) -> void:
	var k := K(); var m := UI.margin() * .6 + 18 * k; var r := rec(); tx(c, Vector2(m, 62 * k), "BOOSTBALL", 44, tc[0]); tx(c, Vector2(m, 88 * k), "Level %d   %d / %d" % [r.lv, r.xp, need(r.lv)], 18, Color("b9c6da"), 0, UI.F_BOLD); bar(c, Rect2(m, 98 * k, 240 * k, 6 * k), r.xp / float(need(r.lv)), tc[0])
	var tb := [["play", "PLAY"], ["car", "GARAGE"]]; for i in 2: ib(c, Rect2(size.x - m - (2 - i) * 170 * k, 30 * k, 156 * k, 46 * k), tb[i][1], func(): page = tb[i][0]; zi = 0, Color("2a74b8") if page == tb[i][0] else Color("1d2738"), "", false, 22)
	if page == "play":
		var ks := MODE.keys(); for i in 3: var q: String = ks[i]; ib(c, Rect2(m, 136 * k + i * 96 * k, 330 * k, 84 * k), MODE[q][0], func(): mode = q, Color("35506e") if mode == q else Color("1d2738"), MODE[q][1], mode == q, 23)
		if mode != "free": tx(c, Vector2(size.x - m, 126 * k), "HOW MANY A SIDE", 18, Color("8fa3bf"), 2); for i in 3: ib(c, Rect2(size.x - m - (3 - i) * 86 * k, 138 * k, 78 * k, 70 * k), str(i + 1), func(): size_ = i + 1, Color("35506e") if size_ == i + 1 else Color("1d2738"), "", size_ == i + 1, 34)
		tx(c, Vector2(size.x - m, 246 * k), "%d goals   %d saves   %d games" % [r.goals, r.saves, r.played], 16, Color("8fa3bf"), 2, UI.F_BOLD); ib(c, Rect2(size.x - m - 270 * k, size.y - 96 * k, 270 * k, 70 * k), "KICK OFF", func(): start(mode), Color("2a74b8"), "", false, 32)
	else:
		var ks := CARS.keys(); for i in ks.size(): var q: String = ks[i]; var ok: bool = r.lv >= CARS[q][2]; ib(c, Rect2(m + (i % 2) * 176 * k, 124 * k + i / 2 * 66 * k, 168 * k, 58 * k), CARS[q][0], func(): if ok: r.car = q; _show(), (Color("35506e") if r.car == q else Color("1d2738")) if ok else Color("12161f"), "" if ok else "Level %d" % CARS[q][2], r.car == q, 18)
		var x := size.x - m - 330 * k; for g in [["PAINT", PAINT, "paint", 140], ["FLAME", FLAME, "flame", 330]]: tx(c, Vector2(x, g[3] * k), g[0], 16, Color("8fa3bf"), 0, UI.F_BOLD, 0); var gs: Array = g[1].keys(); for i in gs.size(): var q: String = gs[i]; var ok: bool = r.lv >= g[1][q][2]; ib(c, Rect2(x + (i % 3) * 112 * k, (g[3] + 10 + i / 3 * 62) * k, 104 * k, 54 * k), g[1][q][0], func(): if ok: r[g[2]] = q; _show(), (Color("35506e") if r[g[2]] == q else Color("1d2738")) if ok else Color("12161f"), "" if ok else "Level %d" % g[1][q][2], r[g[2]] == q, 16)
	ib(c, Rect2(m, size.y - 72 * k, 130 * k, 46 * k), "BACK", back, Color("2a3648"), "", false, 20)
func _glass(c: Control) -> void:
	var k := K(); var mid := size.x * .5
	if rep >= 0.0: for y in [0.0, size.y - 60 * k]: c.draw_rect(Rect2(0, y, size.x, 60 * k), Color.BLACK)
	if rep >= 0.0: tx(c, Vector2(mid, size.y - 22 * k), "Tap to skip", 18, Color("b9c6da"), 1, UI.F_BOLD); return
	if mode != "free":
		var s := maxi(0, ceili(left)); c.draw_colored_polygon(PackedVector2Array([Vector2(mid - 58 * k, 0), Vector2(mid + 58 * k, 0), Vector2(mid + 48 * k, 46 * k), Vector2(mid - 48 * k, 46 * k)]), Color(.03, .05, .09, .8)); tx(c, Vector2(mid, 33 * k), "%d:%02d" % [s / 60, s % 60] if not ot else "+%d:%02d" % [int(clock - made.ot0) / 60, int(clock - made.ot0) % 60], 26, Color.WHITE if left > 30 or ot else UI.CORAL, 1)
		for i in 2: var x := mid + (i * 2 - 1) * 92 * k; c.draw_colored_polygon(PackedVector2Array([Vector2(x - 36 * k, 0), Vector2(x + 36 * k, 0), Vector2(x + 30 * k, 40 * k), Vector2(x - 30 * k, 40 * k)]), Color(tc[i].darkened(.25), .92)); tx(c, Vector2(x, 32 * k), str(side[i]), 30, Color.WHITE, 1)
	var q := bt("boost"); if not q.is_empty(): var f := me.fuel / 100.0 if mode != "free" else 1.0; c.draw_arc(q.p, q.r + 9 * k, PI * .75, PI * 2.25, 40, Color(0, 0, 0, .5), 9 * k, true); c.draw_arc(q.p, q.r + 9 * k, PI * .75, PI * .75 + PI * 1.5 * f, 40, Color("ffb04a") if f > .2 else UI.CORAL, 7 * k, true); tx(c, q.p + Vector2(0, q.r + 30 * k), str(int(f * 100)), 22, Color.WHITE, 1)
	for e in cars: if e != me and e.gone <= 0.0: var hp := e.p + Vector3(0, 1.9, 0); if seen(hp): tx(c, at(hp), e.name, 13, Color(tc[e.team], .9), 1, UI.F_BOLD, 4)
	var sb := at(bp) if seen(bp) else Vector2(-1, -1); if not Rect2(Vector2.ZERO, size).has_point(sb) and ball.visible: # which way it is, when it isn't in front of you
		var v := cam.global_basis.inverse() * (bp - cam.global_position); var dr := Vector2(v.x, -v.y + (absf(v.z) * .3 if v.z > 0 else 0.0)).normalized(); var p := size * .5 + dr * minf(size.x, size.y) * .36; c.draw_colored_polygon(PackedVector2Array([p + dr * 22 * k, p + dr.orthogonal() * 13 * k, p - dr.orthogonal() * 13 * k]), Color.WHITE)
	if phase == "count" and mode != "free" and count > 0.0: tx(c, Vector2(mid, size.y * .46), str(ceili(count)), 96, Color.WHITE, 1, null, 14)
	if not me.on and me.lie > .3: tx(c, Vector2(mid, size.y * .7), "JUMP to roll over", 20, UI.ACID, 1, UI.F_BOLD)
	if me.gone > 0.0: tx(c, Vector2(mid, size.y * .5), "WRITTEN OFF", 40, UI.CORAL, 1); tx(c, Vector2(mid, size.y * .5 + 30 * k), "New one in %d" % ceili(me.gone), 20, Color.WHITE, 1, UI.F_BOLD)
	if clock < 9.0 and rec().played < 2 and not joyed: tx(c, Vector2(mid, size.y - 60 * k), "Jump twice while pushing the stick to flip into the ball", 18, UI.ACID, 1, UI.F_BOLD)
func _full(c: Control) -> void:
	var k := K(); c.draw_rect(Rect2(Vector2.ZERO, size), Color(.03, .05, .09, .74)); var m := size.x * .5; tx(c, Vector2(m, 78 * k), "VICTORY" if won else "DEFEAT", 56, UI.ACID if won else UI.CORAL, 1); tx(c, Vector2(m, 108 * k), "%d  to  %d%s" % [side[0], side[1], "   after extra time" if ot else ""], 24, Color.WHITE, 1); var l := cars.duplicate(); l.sort_custom(func(a, b_): return (a.team < b_.team) if a.team != b_.team else a.score > b_.score); var w := minf(720 * k, size.x * .8); var x := m - w * .5
	for q in [["PLAYER", .03], ["GOALS", .52], ["ASSISTS", .64], ["SAVES", .75], ["SHOTS", .86], ["SCORE", .98]]: tx(c, Vector2(x + w * q[1], 142 * k), q[0], 13, Color("8fa3bf"), 0 if q[1] < .1 else 2, UI.F_BOLD, 0)
	for i in l.size(): var u: Racer = l[i]; var r := Rect2(x, 152 * k + i * 42 * k, w, 38 * k); c.draw_rect(r, (tc[u.team] as Color).darkened(.62 if u != me else .35)); tx(c, Vector2(x + w * .03, r.end.y - 12 * k), u.name, 19, UI.ACID if made.best == u else Color.WHITE, 0, UI.F_BOLD, 0); for q in [[u.goals, .52], [u.assists, .64], [u.saves, .75], [u.shots, .86], [u.score, .98]]: tx(c, Vector2(x + w * q[1], r.end.y - 12 * k), str(q[0]), 19, Color.WHITE, 2, UI.F_BOLD, 0)
	var rr := rec(); var by := size.y - 118 * k; tx(c, Vector2(x, by), "Level %d" % rr.lv + ("   NEW LEVEL" if rr.lv > made.lv0 else ""), 20, UI.ACID if rr.lv > made.lv0 else Color.WHITE); tx(c, Vector2(x + w, by), "+%d XP" % made.xp, 20, tc[0], 2); bar(c, Rect2(x, by + 10 * k, w, 8 * k), rr.xp / float(need(rr.lv)) * clampf(end_t, 0, 1), tc[0]); var op := []
	for g in [CARS, PAINT, FLAME]: for q in g: if g[q][2] > made.lv0 and g[q][2] <= rr.lv: op.append(g[q][0])
	if not op.is_empty(): tx(c, Vector2(x, by + 40 * k), "Unlocked: " + ", ".join(op), 16, UI.ACID, 0, UI.F_BOLD)
	ib(c, Rect2(m + w * .5 - 220 * k, size.y - 66 * k, 220 * k, 50 * k), "DONE", _out, Color("2a74b8"), "", false, 24)
