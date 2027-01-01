class_name HardContact
extends Vg
## Hard Contact: a quick first-person shooter. Five a side, holding ground, gun ladder, and a co-op night shift against the dead.
## opt: mode, map, skill 0 to 1, auto (a bot plays you), mates [names], ranked
class S extends RefCounted: # anybody with a gun, or without one
	var id := 0; var name := ""; var team := 0; var p := Vector3.ZERO; var vy := 0.0; var air := false; var yaw := 0.0; var pitch := 0.0; var hp := 100.0; var mhp := 100.0; var dead := 0.0; var body: Node3D; var ap: AnimationPlayer; var gun := "m4"; var mag := 30; var spare := 120; var cd := 0.0; var rel := 0.0; var bot := true; var zed := false; var crouch := 0.0; var v := Vector3.ZERO
	var k := 0; var d := 0; var a := 0; var score := 0; var run := 0; var rung := 0; var hurt_t := 9.0; var by := {}; var path := PackedVector2Array(); var pi := 0; var goal := Vector3.ZERO; var think := 0.0; var foe: S; var saw := 0.0; var lost := 9.0; var last := Vector3.ZERO; var strafe := 1.0; var st := 0.0; var burst := 0.0; var err := Vector2.ZERO; var clip := ""; var fell := 0.0; var stuck := 0.0; var guard := 0.0; var down := 0.0; var help := 0.0; var fast := 1.0; var shown := 0.0; var nade := 1; var foot := 0.0; var boss := false
var map: HcMap; var mode := "tdm"; var all: Array[S] = []; var me: S; var clock := 0.0; var phase := "menu"; var stage: Node3D; var sk := .5
var side := [0, 0]; var goal_n := 40; var limit := 480.0; var pts := [0.0, 0.0, 0.0]; var own := [-1, -1, -1]; var flags := []; var dom_t := 0.0
var guns := ["m4", "pistol"]; var gi := 0; var store := {}; var perk: Array = ["quick", "hands"]; var fit := {}; var ci := 0; var slot_ := "main"; var tuned := {}; var vm: Node3D; var vgun: Node3D; var flash: Node3D; var kick := Vector2.ZERO; var kv := Vector2.ZERO; var bob := 0.0; var sway := Vector2.ZERO; var aim := 0.0; var aiming := false; var pull_gun := 0.0; var shake := 0.0; var slide := 0.0; var trail := []; var puffs := []; var nades := []; var hitm := 0.0; var hitk := false; var hurt_from := []; var red := 0.0; var streak := []; var radar := 0.0; var drone: Node3D; var drone_t := 0.0; var drone_cd := 0.0; var strike := []; var simple := true; var board := false; var auto_t := 0.0; var die_by := ""; var firing := false; var marks: MultiMeshInstance3D; var mk := 0
var wave := 0; var due := 0; var rest_ := 0.0; var cash := 500; var crates := []; var drops := []; var best_run := 0; var dealt := 0.0; var shots := 0; var hits := 0; var heads := 0; var near := {}; var made := {}; var end_t := 0.0; var won := false; var page := "play"; var pick_gun := 0; var tc := [Color("7fb8ff"), Color("ff8a78")]

# ------------------------------------------------------------ what's been earned
static func rec() -> Dictionary:
	if not G.s.has("hc"): G.s.hc = {xp = 0, lv = 1, main = "m4", side = "pistol", perk = "quick", kills = {}, camo = {}, simple = true}
	return G.s.hc
static func kits() -> Array: ## the five classes. An old save's guns and perk become the first
	var r := rec()
	if not r.has("cls"):
		r.cls = []; r.ci = 0
		for q in HcData.PRE: r.cls.append({n = q[0], main = q[1] if r.lv >= HcData.G_[q[1]].lv else "m4", side = q[2], fit = {}, perk = q[4].filter(func(x): return r.lv >= HcData.PERK[x][2])})
		r.cls[0].main = r.main; r.cls[0].side = r.side; if r.perk is String and not r.perk in r.cls[0].perk: r.cls[0].perk.push_front(r.perk); r.cls[0].perk = r.cls[0].perk.slice(0, 2)
	return r.cls
func wear(i: int) -> void: ## this class from here on
	var c: Dictionary = kits()[i]; ci = i; rec().ci = i; guns = [c.main, c.side]; perk = c.perk.duplicate(); fit = c.fit.duplicate(); tuned.clear()
func gun(u: S) -> Dictionary: ## the numbers for what's in somebody's hands
	if u != me or mode == "gun" or u.gun != kits()[ci].main: return HcData.G_[u.gun]
	if tuned.is_empty(): tuned = HcData.built(u.gun, fit)
	return tuned
func build() -> void:
	float_look = true; levels = true; sk = o.get("skill", .5); var q := rec(); simple = q.simple; mode = o.get("mode", "tdm"); kits(); wear(clampi(int(q.ci), 0, 4))
	if o.has("mode") or o.get("auto", false): start(mode, o.get("map", HcMap.NAMES.keys()[R.randi() % 3]))
	else: modal = true; _foyer()
func _foyer() -> void: # the gun you're holding, turning on a stand
	phase = "menu"; modal = true; if stage: stage.free()
	stage = Node3D.new(); vp.add_child(stage); env.background_color = Color("141c28"); env.fog_enabled = false; cam.fov = 40; cam.transform = Transform3D(Basis(), Vector3(-.12 if size.x / K() > 1250.0 else .0, .06, 1.75 if size.x / K() > 1250.0 else 2.7)).looking_at(Vector3(-.12 if size.x / K() > 1250.0 else .0, .02, 0)); var lamp := OmniLight3D.new(); lamp.light_energy = 1.4; lamp.omni_range = 5.0; lamp.position = Vector3(.4, .9, 1.4); stage.add_child(lamp); _stand(); tune("battle", -20.0)
func _stand() -> void:
	if vgun and is_instance_valid(vgun): vgun.free()
	var g: Dictionary = HcData.G_[guns[pick_gun]]; vgun = Node3D.new(); stage.add_child(vgun); var m := Toys.make(g.m, {}, camo(guns[pick_gun])); vgun.add_child(m); m.scale = Vector3.ONE * float(g.s); m.position.x = -float(g.s) * (1.0 if pick_gun == 0 else .5)
func camo(g: String) -> Color: var c: Color = HcData.CAMO[rec().camo.get(g, "plain")][1]; return Color(c.r * 2.1, c.g * 2.0, c.b * 1.9) # the packs paint guns nearly black
# ------------------------------------------------------------ putting a match together
func start(m: String, where: String) -> void:
	mode = m; phase = "play"; modal = false; if stage: stage.free()
	stage = Node3D.new(); vp.add_child(stage); map = HcMap.make(where); map.draw(stage, sun.shadow_enabled); env.background_mode = Environment.BG_SKY; var sk_ := Sky.new(); var pm := ProceduralSkyMaterial.new(); sk_.sky_material = pm; sk_.radiance_size = Sky.RADIANCE_SIZE_32; env.sky = sk_; var top: Color = map.sky[0]; var hor: Color = map.sky[1]
	if mode == "dead": top = Color("0a1428"); hor = Color("2a3f58"); sun.light_color = Color("9fc0ff"); sun.light_energy = .5; env.ambient_light_color = Color("7f94c0"); env.ambient_light_energy = .62
	if mode != "dead": # a low sun through dust
		top = top.lerp(Color("6d7480"), .62); hor = hor.lerp(Color("e0bd8a"), .62); sun.light_color = Color("ffd9a0"); sun.light_energy = 1.35; sun.rotation_degrees = Vector3(-34, 38, 0); env.ambient_light_color = Color("8f97ab"); env.ambient_light_energy = .58
	env.adjustment_enabled = true; env.adjustment_contrast = 1.14; env.adjustment_saturation = .80; env.adjustment_brightness = .98
	pm.sky_top_color = top; pm.sky_horizon_color = hor; pm.ground_horizon_color = hor; pm.ground_bottom_color = hor; pm.sun_angle_max = 6.0; env.fog_enabled = true; env.fog_light_color = hor; env.fog_density = .011 if mode != "dead" else .024; env.fog_sky_affect = .35
	sun.directional_shadow_max_distance = 34.0; cam.fov = 72; var tg := tags(9); var mates: Array = o.get("mates", []); all.clear(); side = [0, 0]; clock = 0.0; own = [-1, -1, -1]; pts = [0.0, 0.0, 0.0]
	var n := 10 if mode in ["tdm", "dom"] else (8 if mode == "gun" else 3); goal_n = {tdm = 50, dom = 200, gun = 8, dead = 999}[mode]; limit = 480.0 if mode != "dead" else 99999.0
	for i in n:
		var u := S.new(); u.id = i; u.team = 0 if mode == "dead" else (i if mode == "gun" else (0 if i < 5 else 1)); u.name = "" if i == 0 else (mates[i - 1] if i - 1 < mates.size() and mode != "gun" else tg[i - 1]); u.bot = i > 0 or o.get("auto", false); u.gun = "smg" if mode == "gun" else (["m4", "smg", "ak", "shotgun", "m4"][i % 5] if i else guns[0])
		if i == 0: me = u; u.name = "You" if o.get("tag", "") == "" else o.tag
		_dress(u); all.append(u); spawn(u)
	if mode == "dom": for i in 3: var p: Vector3 = map.points[i]; var d := Toys.disc(stage, 2.6, p + Vector3(0, .03, 0), Toys.flat(Color(1, 1, 1, .22), true, true)); var pole := Toys.disc(stage, .04, p + Vector3(0, 1.4, 0), Toys.flat(Color("d0d4da")), 2.8); var cl := Toys.box(stage, Vector3(.9, .55, .03), p + Vector3(.48, 2.5, 0), Toys.flat(Color.WHITE, true)); flags.append([d, cl]); pole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if mode == "dead":
		rest_ = 6.0; cash = 500; var L := [["GUN CRATE", 950, "gun"], ["AMMO", 400, "ammo"], ["ARMOUR", 1500, "armour"]]
		for i in 3: var p: Vector3 = map.hot[i * 2]; var bx := Toys.box(stage, Vector3(1.0, .7, .6), p + Vector3(0, .35, 0), HcMap.surf("wood")); var gl := Toys.box(stage, Vector3(1.04, .08, .64), p + Vector3(0, .72, 0), Toys.flat([Color("ffd34d"), Color("7fd1ff"), Color("8ce86a")][i], true)); crates.append([p, L[i], bx, gl])
	marks = MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var qd := QuadMesh.new(); qd.size = Vector2(.13, .13); mm.mesh = qd; mm.instance_count = 48; for i in 48: mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ZERO), Vector3.ZERO))
	marks.multimesh = mm; marks.material_override = Toys.flat(Color(.05, .05, .06, .75), true, true); marks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; stage.add_child(marks); me.body.visible = false; store.clear()
	vm = Node3D.new(); cam.add_child(vm); var lamp := OmniLight3D.new(); lamp.light_energy = .55; lamp.omni_range = 1.4; lamp.position = Vector3(-.25, .35, .15); lamp.shadow_enabled = false; cam.add_child(lamp); equip(0 if mode != "gun" else 0); say(HcData.MODE[mode][0], UI.ACID, 2.6, HcData.MODE[mode][1]); _fit(); tune("battle", -24.0)
func _dress(u: S) -> void:
	if u.body: u.body.queue_free()
	var t := Color.WHITE; if mode == "gun": t = Color.from_hsv(u.id / 8.0, .35, 1.0)
	elif mode != "dead": t = Color(.72, .92, 1.35) if u.team == 0 else Color(1.45, .74, .66)
	u.body = _troop("s_troop", t); stage.add_child(u.body); u.ap = Toys.player(u.body); u.ap.playback_default_blend_time = .12; for c in ["Idle", "Idle_Shoot", "Run", "Run_Gun", "Jump_Idle"]: u.ap.get_animation(c).loop_mode = Animation.LOOP_LINEAR
	_show_gun(u)
func _edge() -> Texture2D: ## clear in the middle, thick at the rim
	if not made.has("edge"):
		var g_ := Gradient.new(); g_.set_color(0, Color(1, 1, 1, 0)); g_.set_color(1, Color(1, 1, 1, 1)); g_.set_offset(0, .55); g_.add_point(.80, Color(1, 1, 1, .28)); var x := GradientTexture2D.new(); x.gradient = g_; x.width = 256; x.height = 128; x.fill = GradientTexture2D.FILL_RADIAL; x.fill_from = Vector2(.5, .5); x.fill_to = Vector2(1.02, 1.02); made.edge = x
	return made.edge
func _troop(n: String, t: Color) -> Node3D: ## a soldier, or what's left of one, in a uniform that's seen some weather
	var o := Toys.make(n, {}, t)
	if made.get("cloth") == null: var s := Shader.new(); s.code = CLOTH; made.cloth = s
	for m: MeshInstance3D in Toys.all(o):
		var gear := m.name != "Body"; var k := "cloth %s %s %s" % [n, gear, t.to_html()]
		if not made.has(k): var q := ShaderMaterial.new(); q.shader = made.cloth; q.set_shader_parameter("team", t); q.set_shader_parameter("tex", load(Toys.T + ("troop_gear.png" if gear else "troop.png"))); q.set_shader_parameter("dead", 1.0 if n == "s_undead" else 0.0); made[k] = q
		m.set_surface_override_material(0, made[k])
	if n == "s_undead": # eyes you can see coming in the dark
		var sk_: Skeleton3D = o.find_children("*", "Skeleton3D", true, false)[0]; var tr := Transform3D(); var q: Node = sk_; var hd := sk_.find_bone("HEAD")
		while q != o: tr = (q as Node3D).transform * tr; q = q.get_parent()
		var at_ := BoneAttachment3D.new(); at_.bone_name = "HEAD"; sk_.add_child(at_)
		for x in [-.055, .055]:
			var e := Toys.box(at_, Vector3(.045, .020, .02), Vector3.ZERO, Toys.flat(Color("ff7a2a") if t.r < 1.2 else Color("ff2a1a"), true)); e.transform = (tr * sk_.get_bone_global_rest(hd)).affine_inverse() * Transform3D(Basis(), Vector3(x, 1.655, .143)); e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return o
const CLOTH := "shader_type spatial; render_mode specular_disabled, diffuse_lambert_wrap; uniform sampler2D tex : source_color, filter_nearest; uniform vec4 team = vec4(1.0); uniform float dead = 0.0; float h(vec2 p){ return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); } float n2(vec2 p){ vec2 i = floor(p), f = fract(p); f = f*f*(3.0-2.0*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); } void fragment(){ vec3 c = texture(tex, UV).rgb; float vis = smoothstep(.10,.25,c.b-c.r); float l = dot(c, vec3(.3,.6,.1)); vec2 u = UV*vec2(64.0,32.0); float g = n2(u*1.3)*.5+n2(u*5.0)*.3+n2(u*17.0)*.2; vec3 tint = normalize(team.rgb+.001)*1.732; vec3 k = c*mix(vec3(1.0), tint, .55)*vec3(.80,.82,.74); k = mix(k, k*vec3(.55,.62,.50)+vec3(.0,.012,.0), dead*.8); k *= .52+.80*g; k = mix(k, vec3(.055,.050,.042), smoothstep(.60,.80,n2(u*.55+9.0))*.45); float up = (INV_VIEW_MATRIX*vec4(NORMAL,0.0)).y; k *= mix(.70,1.08,smoothstep(-1.0,1.0,up)); k = mix(k, k+vec3(.10,.085,.06), pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),3.0)); vec3 v = dead > .5 ? vec3(1.0,.32,.10) : tint*vec3(.9); ALBEDO = mix(k, vec3(.02), vis); EMISSION = v*vis*(.55+.35*dead); ROUGHNESS = 1.0; }"
func _show_gun(u: S) -> void:
	for q in ["AK", "SMG", "Shotgun", "Sniper"]: var n := Toys.find(u.body, q); if n: n.visible = q == gun(u).body
func spawn(u: S) -> void:
	var l: Array = map.spawn[u.team] if mode in ["tdm", "dom"] else (map.hot + map.spawn[0] + map.spawn[1]); var bst := Vector3.ZERO; var bs := -1e9
	if mode == "dead": l = map.points
	for q: Vector3 in l:
		var s := R.randf() * 6.0; for e in all: if e != u and e.dead <= 0.0: var ds := e.p.distance_to(q); if e.team != u.team: s += minf(ds, 26.0) - (30.0 if ds < 12.0 else 0.0)
		elif ds < 1.2: s -= 8.0
		if s > bs: bs = s; bst = q
	u.p = bst + Vector3(R.randf_range(-.5, .5), 0, R.randf_range(-.5, .5)); if map.blocked(u.p, .36, 1.7): u.p = bst
	u.yaw = atan2(bst.x, bst.z); u.pitch = 0.0; u.hp = u.mhp; u.dead = 0.0; u.down = 0.0; u.vy = 0.0; u.v = Vector3.ZERO; u.path = PackedVector2Array(); u.foe = null; u.run = 0; u.rel = 0.0; u.guard = 1.6; u.clip = ""; u.by.clear(); u.nade = 2 if u == me and "deep" in perk else 1
	if mode == "gun": u.gun = HcData.LADDER[mini(u.rung, 7)]
	u.mag = gun(u).mag; u.spare = gun(u).spare
	if u == me and vm: store.clear(); equip(0)
	if u != me: u.body.visible = true; u.body.rotation = Vector3.ZERO
func lay() -> void:
	b("fire", Vector2(150, 190), 58, "", "g_cross", Color("ff8a5a")); b("ads", Vector2(150, 330), 38, "", "g_ads", Color("7fd1ff")); b("jump", Vector2(46, 210), 36, "", "jump", Color("e8edf2")); b("duck", Vector2(52, 104), 36, "", "g_duck", Color("e8edf2")); b("rel", Vector2(280, 118), 33, "", "g_reload", Color("e8edf2")); b("nade", Vector2(290, 220), 33, "", "g_nade", Color("8ce86a")); b("swap", Vector2(385, 84), 32, "", "swap", Color("ffd34d")); b("use", Vector2(300, 330), 40, "USE", "pick", UI.ACID); b("strk", Vector2(60, 330), 36, "", "star", UI.ACID)
	pads = {"rt": "fire", "lt": "ads", JOY_BUTTON_A: "jump", JOY_BUTTON_B: "duck", JOY_BUTTON_X: "rel", JOY_BUTTON_Y: "swap", JOY_BUTTON_RIGHT_SHOULDER: "nade", JOY_BUTTON_LEFT_SHOULDER: "use", JOY_BUTTON_DPAD_UP: "strk", JOY_BUTTON_RIGHT_STICK: "stab"}; feed_at = Vector2(12, 92)
func equip(i: int) -> void:
	if me == null: return
	if mode != "gun":
		if not store.is_empty() or i != gi: store[gi] = [me.mag, me.spare]
		gi = i; me.gun = guns[i]; var g0: Dictionary = gun(me); if store.has(i): me.mag = store[i][0]; me.spare = store[i][1]
		else: me.mag = g0.mag; me.spare = int(g0.spare * (1.4 if "deep" in perk else 1.0))
		store[i] = [me.mag, me.spare]
	me.rel = 0.0; pull_gun = 1.0; aiming = false; _hold(); _show_gun(me)
func _hold() -> void: # the gun in front of you, and the gloves on it
	for c in vm.get_children(): c.free()
	var g: Dictionary = gun(me); vgun = Node3D.new(); vm.add_child(vgun); var m := Toys.make(g.m, {}, camo(me.gun)); vgun.add_child(m); m.rotation.y = PI * .5; m.scale = Vector3.ONE * float(g.s); var glove := Toys.flat(Color("2e3742")); var sl := Toys.flat(Color("4c6a8c")); var skin := Toys.flat(Color("e8b898")); var short: bool = me.gun in HcData.SIDE
	_mitt(vgun, Vector3(.004, -.055, .0), Vector3(.13, -.30, .40), glove, sl, skin); _mitt(vgun, Vector3(-.012, -.055, -.02) if short else Vector3(0, -.035, -.24 if me.gun != "smg" else -.18), Vector3(-.20, -.30, .24), glove, sl, skin)
	if not g.has("scope") and not short and me.gun != "shotgun": # a little window to look through
		var y := _top(); var dk := Toys.flat(Color("15191f")); for s in [-1.0, 1.0]: Toys.box(vgun, Vector3(.004, .034, .018), Vector3(s * .017, y + .017, -.02), dk)
		Toys.box(vgun, Vector3(.038, .004, .018), Vector3(0, y + .034, -.02), dk); Toys.box(vgun, Vector3(.038, .006, .05), Vector3(0, y, -.01), dk)
	flash = Node3D.new(); vgun.add_child(flash); flash.position = Vector3(0, .02, -float(g.s) * {m4 = 3.7, ak = 3.3, bullpup = 2.8, smg = 2.3, shotgun = 4.5, sniper = 5.1, pistol = 1.6, revolver = 1.4}[me.gun]); for i in 3: var f := Toys.box(flash, Vector3(.02 if i else .05, .10 if i else .05, .10), Vector3.ZERO, Toys.flat(Color("ffe08a"), true)); f.rotation.z = i * PI / 3.0
	flash.visible = false; for q: MeshInstance3D in Toys.all(vm): q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _top() -> float: return {m4 = .118, ak = .10, bullpup = .165, smg = .15, shotgun = .055, sniper = .085, pistol = .115, revolver = .115}[me.gun]
func _mitt(to: Node3D, at_: Vector3, off: Vector3, glove: Material, sl: Material, _skin: Material) -> void:
	var h := Toys.ball(to, .040, at_, glove); h.scale = Vector3(.85, 1.05, 1.1); for i in 3: var f := Toys.ball(to, .017, at_ + Vector3(-.022 * signf(off.x), .022 - i * .021, -.022), glove, 8); f.scale = Vector3(1.4, .8, 1.5)
	for q in [[.10, .034, glove], [.32, .045, sl]]:
		var c := CapsuleMesh.new(); c.radius = q[1]; c.height = .16 if q[0] < .2 else .42; c.radial_segments = 12; c.rings = 3; var n := MeshInstance3D.new(); n.mesh = c; n.material_override = q[2]; to.add_child(n); var d := off.normalized(); n.transform = Transform3D(Basis(Quaternion(Vector3.UP, d)), at_ + d * float(q[0]))
# ------------------------------------------------------------ every moment
func tick(d: float) -> void:
	if phase == "menu":
		if vgun: vgun.rotation.y = sin(t * .5) * .7
		return
	if phase == "end":
		end_t += d; _eyes(d); return
	clock += d; if me.bot: _bot(me, d)
	else: _drive(d)
	for u in all: if u != me: _bot(u, d)
	for u in all: _live(u, d)
	_eyes(d); _things(d); if mode == "dom": _hold_line(d)
	if mode == "dead": _night(d)
	near.clear(); if mode == "dead" and me.dead <= 0.0 and me.down <= 0.0: _nearby()
	for q in btn:
		match q.id:
			"nade": q.n = me.nade; q.off = me.nade <= 0
			"use": q.hide = near.is_empty(); q.off = near.is_empty(); q.tx = near.get("t", "USE")
			"strk": q.hide = streak.is_empty(); q.off = streak.is_empty(); q.tx = "" if streak.is_empty() else HcData.STREAK.filter(func(z): return z[0] == streak[-1])[0][2]
			"rel": q.cd = me.rel / float(gun(me).rel); q["left"] = ""
			"swap": q.hide = mode == "gun"; q.off = mode == "gun"
	if mode != "dead" and phase == "play" and clock > limit: _whistle()
func _drive(d: float) -> void: ## you
	var u := me; if u.dead > 0.0 or u.down > 0.0: look = Vector2.ZERO; return
	var g: Dictionary = gun(u); var sens := .0031 * (1.0 / (1.0 + aim * (float(g.zoom) - 1.0))) * float(o.get("sens", 1.0)); var lk := look; look = Vector2.ZERO
	var on_ := _over(u, kind([3.6, 2.6, 1.9])); if on_ and (not joyed or joy[5] > .1 or aiming): # sticks to people a little, on glass or on a pad
		sens *= .62; var c := _chest(on_) - eye(u); var ty := atan2(-c.x, -c.z); var tp := atan2(c.y, Vector2(c.x, c.z).length()); var k := (1.6 + aim * 2.4) * kind([2.3, 1.5, 1.0]) * d; u.yaw = lerp_angle(u.yaw, ty, k); u.pitch = lerpf(u.pitch, tp, k * .7)
	u.yaw = wrapf(u.yaw - lk.x * sens, -PI, PI); u.pitch = clampf(u.pitch - lk.y * sens, -1.4, 1.4); sway = sway.lerp((lk * .0016).limit_length(.05), minf(1.0, d * 10.0))
	var f := Vector3(-sin(u.yaw), 0, -cos(u.yaw)); var r := Vector3(-f.z, 0, f.x); var run := stick.length() > .92 and stick.y < -.6 and not aiming and not firing and u.crouch < .5; var sp := 5.0 * float(g.walk) * (1.1 if "quick" in perk else 1.0) * (1.42 if run else 1.0) * lerpf(1.0, .62, aim) * lerpf(1.0, .5, u.crouch if slide <= 0.0 else 0.0)
	var want := (r * stick.x - f * stick.y) * sp; if slide > 0.0: slide -= d; want = f * lerpf(4.0, 9.5, clampf(slide / .6, 0, 1))
	u.v = u.v.lerp(want, minf(1.0, d * (14.0 if not u.air else 3.0)))
	firing = held.has("fire"); if simple and not firing and not run and u.rel <= 0.0: # lets your thumbs get on with moving
		if _over(u, (.55 if not g.has("scope") else .3) * kind([1.7, 1.25, 1.0])) and (not g.has("scope") or aim > .9): auto_t += d
		else: auto_t = 0.0
		firing = auto_t > .13
	if firing and (g.auto or held.has("fire") and not made.get("shot", false) or simple and auto_t > .13): if shoot(u): made.shot = true
	aim = move_toward(aim, 1.0 if aiming and u.rel <= 0.0 else 0.0, d / float(g.tin)); if u.mag <= 0 and u.rel <= 0.0 and u.cd <= 0.0: _reload(u)
func down(id: String) -> void:
	if phase != "play" or me.dead > 0.0 or me.down > 0.0: return
	match id:
		"fire": made.shot = false
		"ads": aiming = not aiming or held["ads"][0] < 0
		"jump": if not me.air: me.vy = 5.6; me.air = true; made.duck = false; snd("dash", 1.5, -16.0)
		"duck":
			made.duck = not made.get("duck", false); if made.duck and me.v.length() > 5.6 and not me.air: slide = .62; snd("dash", .8, -8.0)
		"rel": _reload(me)
		"swap": if mode != "gun": equip(1 - gi)
		"nade": _lob(me)
		"use": if not near.is_empty(): (near.f as Callable).call()
		"strk": _call_in()
		"stab": pass
func up(id: String, _g: Vector2, _s: float) -> void: if id == "ads" and joyed: aiming = false
func eye(u: S) -> Vector3: return u.p + Vector3(0, lerpf(1.55, .95, u.crouch), 0)
func _chest(u: S) -> Vector3: return u.p + Vector3(0, (.55 if u.zed and u.down > 0.0 else lerpf(1.05, .7, u.crouch)), 0)
func fwd(u: S) -> Vector3: return Vector3(-sin(u.yaw) * cos(u.pitch), sin(u.pitch), -cos(u.yaw) * cos(u.pitch))
func _over(u: S, w: float) -> S: ## who your sights are on, near enough. w: how wide a miss still counts, in body widths
	var a := eye(u); var f := fwd(u); var bst: S = null; var bs := 1e9
	for e in all:
		if e.team == u.team or e.dead > 0.0: continue
		var v := _chest(e) - a; var L := v.length(); if L > 48.0: continue
		var off := (v - f * v.dot(f)); if v.dot(f) < 0.0 or Vector2(Vector2(off.x, off.z).length(), off.y * .5).length() > .36 * w * (1.0 if L > 4 else 1.5): continue
		if off.length() + L * .02 < bs and map.sees(a, _chest(e)): bs = off.length() + L * .02; bst = e
	return bst
func _live(u: S, d: float) -> void: ## what's true of everyone: gravity, wounds, standing up again
	u.cd = maxf(0.0, u.cd - d); u.hurt_t += d; u.guard = maxf(0.0, u.guard - d); u.shown = maxf(0.0, u.shown - d)
	if u.dead > 0.0:
		u.fell += d; if u.fell > 2.2: u.body.visible = false
		if u.zed:
			if u.fell > 2.4: u.body.queue_free(); all.erase(u)
			return
		if mode == "dead": return # back when the night's over
		u.dead -= d; if u.dead <= 0.0:
			if u == me and made.has("next"): wear(int(made.next)); made.erase("next"); store.clear(); gi = 0
			spawn(u)
		return
	if u.down > 0.0: _fallen(u, d); return
	if u.rel > 0.0: u.rel -= d; if u.rel <= 0.0: var g: Dictionary = gun(u); var n := mini(int(g.mag) - u.mag, u.spare) if u == me and mode != "gun" else int(g.mag) - u.mag; u.mag += n; if u == me and mode != "gun": u.spare -= n
	if u.hurt_t > (2.0 if u == me and "grit" in perk else 4.0) and u.hp < u.mhp and not u.zed: u.hp = minf(u.mhp, u.hp + d * 38.0)
	var want_c := 1.0 if (u == me and not u.bot and made.get("duck", false)) else (u.crouch if u.bot and false else 0.0); if not u.bot: u.crouch = move_toward(u.crouch, want_c, d * 6.0)
	var was := u.p; u.p = map.move(u.p, u.v * d, .34, 1.7 if u.crouch < .5 else 1.1, .5 if not u.air else .25); var fl := map.floor_at(u.p, .16)
	if u.air or u.p.y > fl + .55:
		u.air = true; u.vy -= 15.0 * d; u.p.y += u.vy * d; if u.p.y <= fl and u.vy <= 0.0: u.p.y = fl; u.air = false; u.vy = 0.0; if u == me: snd("land", 1.0, -12.0); kv.x -= 14.0
	else: u.p.y = move_toward(u.p.y, fl, d * 5.0)
	var mv := (u.p - was); mv.y = 0.0; var sp := mv.length() / maxf(d, .001); u.foot += mv.length(); if u.foot > 2.1 and not u.air: u.foot = 0.0; if u == me: snd("step", R.randf_range(.85, 1.1), -17.0)
	elif u.p.distance_to(me.p) < 13.0 and u.team != me.team: snd("step", .8, -14.0 - u.p.distance_to(me.p) * .9); if "eyes" in perk: u.shown = maxf(u.shown, .8)
	if u == me: bob += mv.length() * 2.6; if not o.get("auto", false): return
	if u.body and u.body.visible: # the body
		u.body.position = u.p; u.body.rotation.y = u.yaw + PI; var c := ""
		if u.zed: c = u.clip if u.cd > .55 and u.clip == "Idle_Attack" else ("Run_Arms" if u.fast > 1.1 else "Walk") if sp > .3 else "Idle"
		else: c = "Jump_Idle" if u.air else ("Run_Gun" if sp > .8 else ("Idle_Shoot" if u.foe else "Idle"))
		if c != u.clip and u.ap.has_animation(c): u.clip = c; u.ap.play(c)
		u.ap.speed_scale = clampf(sp / (4.6 if not u.zed else (1.5 if u.fast <= 1.1 else 3.6)), .7, 1.6) if c.begins_with("Run") or c == "Walk" else 1.0
# ------------------------------------------------------------ shooting
func _reload(u: S) -> void:
	var g: Dictionary = gun(u); if u.rel > 0.0 or u.mag >= int(g.mag) or (u == me and mode != "gun" and u.spare <= 0): return
	u.rel = float(g.rel) * (.67 if u == me and "hands" in perk else 1.0); if u == me: snd("ui", .7, -6.0); aiming = aiming and joyed
func shoot(u: S) -> bool:
	if u.cd > 0.0 or u.rel > 0.0 or u.dead > 0.0 or u.down > 0.0: return false
	if u.mag <= 0: _reload(u); return false
	var g: Dictionary = gun(u); u.mag -= 1; u.cd = g.gap; u.guard = 0.0; u.shown = 1.2 if u != me or fit.get("barrel", "") != "hush" or g != tuned else 0.0; var from := eye(u); var mine: bool = u == me and not o.get("auto", false); var wide: float = g.hip * lerpf(1.0, .5, u.crouch) * (1.0 + u.v.length() * .10) * (1.6 if u.air else 1.0); if mine: wide = lerpf(wide, .12 if not g.has("pel") else wide * .7, aim); shots += 1
	else: wide = 0.0 if not g.has("pel") else 3.0
	var pels: int = g.get("pel", 1); var got := {}
	for i in pels:
		var a := R.randf() * TAU; var w := deg_to_rad(wide) * sqrt(R.randf()); var y := u.yaw + (u.err.x if not mine else 0.0) + cos(a) * w; var pt := u.pitch + (u.err.y if not mine else 0.0) + sin(a) * w; var dir := Vector3(-sin(y) * cos(pt), sin(pt), -cos(y) * cos(pt)); var far := map.ray(from, dir, 90.0); var hit: S = null; var head := false
		for e in all:
			if e.team == u.team or e.dead > 0.0: continue
			var r := _body_ray(e, from, dir); if r.x > 0.0 and r.x < far: far = r.x; hit = e; head = r.y > .5
		var end := from + dir * far; if i < 4: _tracer(u, end)
		if hit:
			var dm := lerpf(g.dmg, g.far, clampf((far - float(g.r0)) / (float(g.r1) - float(g.r0)), 0, 1)) * ((1.45 if not g.has("scope") else 2.0) if head else 1.0); var q: Array = got.get(hit, [0.0, false]); q[0] += dm; q[1] = q[1] or head; got[hit] = q; if i < 3: _puff(end, Color("8a1a14") if not hit.zed else Color("5a6a2a"), 5)
		elif far < 88.0:
			if i < 3: _puff(end, Color("d8d0c0"), 3)
			_mark(end, dir)
	for e: S in got: hurt(e, got[e][0], u, got[e][1]); if mine: hits += 1
	if mine:
		var c := .75 if "calm" in perk else 1.0; kv += Vector2(float(g.kick.x) * (1.0 - aim * .25), R.randf_range(-1, 1) * float(g.kick.y)) * 16.0 * c; pull_gun = maxf(pull_gun, .0); made.kb = 1.0; flash.visible = true; flash.rotation.z = R.randf() * TAU; flash.scale = Vector3.ONE * R.randf_range(.7, 1.3); made.fl = .035
		snd("shoot", {m4 = 1.0, ak = .78, smg = 1.25, bullpup = .9, shotgun = .5, sniper = .42, pistol = 1.15, revolver = .6}[u.gun], -4.0)
	else: var ds := u.p.distance_to(me.p); if ds < 40.0: snd("shoot", .9 if u.gun != "shotgun" else .5, -11.0 - ds * .45)
	return true
func _body_ray(e: S, a: Vector3, d: Vector3) -> Vector2: ## [how far, 1 if it was the head]
	var hh := lerpf(1.50, .98, e.crouch) * (1.5 if e.boss else 1.0); var c := e.p + Vector3(0, hh, 0) - a; var th := c.dot(d); var rr := .27 * (1.5 if e.boss else 1.0); var m := (c - d * th).length_squared(); if th > 0.0 and m < rr * rr: return Vector2(th - sqrt(rr * rr - m), 1)
	var dx := Vector2(d.x, d.z); var L := dx.length_squared(); if L < .0001: return Vector2(-1, 0)
	var r := .34 * (1.5 if e.boss else 1.0); var o2 := Vector2(a.x - e.p.x, a.z - e.p.z); var bb := o2.dot(dx) / L; var q := bb * bb - (o2.length_squared() - r * r) / L; if q < 0.0: return Vector2(-1, 0)
	var s := -bb - sqrt(q); if s < 0.0: return Vector2(-1, 0)
	var y := a.y + d.y * s - e.p.y; return Vector2(s, 0) if y > 0.0 and y < hh - .1 else Vector2(-1, 0)
func hurt(e: S, dm: float, by: S, head := false, how := "") -> void:
	if e.dead > 0.0 or e.guard > 0.0 or (e.down > 0.0 and not e.zed) or phase != "play": return
	if e == me and "thick" in perk: dm *= .86
	if e == me and by and by != me: dm *= kind([.55, .8, 1.0])
	elif by == me: dm *= kind([1.35, 1.15, 1.0])
	if mode == "dead" and by and by.zed == false and e.zed and by == me: cash += 10
	e.hp -= dm; e.hurt_t = 0.0; if by: e.by[by] = clock; if by.bot and by.team == me.team and mode == "dead": dm *= .6
	if by == me: hitm = .22; hitk = false; dealt += dm; if head: made.head = clock
	if by == me: snd("hit", 1.5 if head else 1.1, -7.0)
	if e == me: red = minf(1.0, red + dm / 60.0); shake = maxf(shake, .3); snd("hurt", 1.0, -8.0); if by: hurt_from.append([by.p, 1.2])
	if e.bot and by and (e.foe == null or R.randf() < .3) and not e.zed: e.foe = by; e.last = by.p; e.lost = 0.0; e.saw = maxf(e.saw, .15)
	if e.hp > 0.0: return
	if mode == "dead" and not e.zed: # down, not out
		e.down = 24.0; e.help = 0.0; e.hp = 0.0; e.v = Vector3.ZERO; e.ap.play("Duck"); e.clip = "Duck"; aiming = false; snd("downed", 1.0, -4.0); news("%s down" % ("You're" if e == me else e.name + "'s"), UI.CORAL); return
	_die(e, by, head, how)
func _die(e: S, by: S, head: bool, how: String) -> void:
	e.dead = 3.2; e.fell = 0.0; e.d += 1; e.hp = 0.0; e.foe = null; if e != me or o.get("auto", false): e.ap.play("Death", .05); e.ap.speed_scale = 1.3
	else: e.body.visible = false; aiming = false; made.duck = false; die_by = by.name if by and by != me else "yourself"
	for a in e.by: if a != by and clock - e.by[a] < 6.0 and a.team != e.team: a.a += 1; a.score += 40; if a == me: _pop("ASSIST", 40)
	if by == null or by == e: news("%s had an accident" % e.name, Color("c8ccd2")); return
	by.k += 1; by.run += 1; by.score += 100; if e.zed: _zed_down(e, by, head); return
	news("%s  %s  %s" % [by.name, how if how != "" else HcData.G_[by.gun].n + ("  (head)" if head else ""), e.name], tc[0] if by.team == me.team else tc[1])
	if by == me:
		hitk = true; hitm = .4; var r := rec(); if how == "": r.kills[by.gun] = int(r.kills.get(by.gun, 0)) + 1
		if "scav" in perk and mode != "gun": me.spare += int(ceilf(float(gun(me).mag) * .5))
		_pop("HEADSHOT" if head else "KILL", 125 if head else 100); if head: heads += 1
		best_run = maxi(best_run, me.run); snd("kill", 1.0, -5.0); var quick: float = made.get("lk", -9.0); made.lk = clock; made.multi = int(made.get("multi", 1)) + 1 if clock - quick < 4.0 else 1
		if made.multi > 1: say(["", "", "DOUBLE", "TRIPLE", "FOUR IN A ROW", "THE WHOLE TEAM"][mini(made.multi, 5)], UI.ACID, 1.1); snd("big_kill", 1.0, -5.0)
		for s in HcData.STREAK: if me.run == s[1] - int("keen" in perk) and mode != "gun": streak.append(s[0]); say(s[2] + " READY", Color("7fd1ff"), 1.6, s[3]); snd("level_up", 1.0, -6.0)
	match mode:
		"tdm": side[by.team] += 1; if side[by.team] >= goal_n: _whistle()
		"gun":
			by.rung += 1; if by.rung >= 8: _whistle(); return
			by.gun = HcData.LADDER[by.rung]; by.mag = HcData.G_[by.gun].mag; by.rel = 0.0; _show_gun(by); if by == me: equip(0); say(HcData.G_[by.gun].n.to_upper(), UI.ACID, 1.0, "%d of 8" % (by.rung + 1))
var pops := []
func _pop(s: String, n: int) -> void: pops.push_front([s, n, 0.0]); if pops.size() > 4: pops.pop_back()
# ------------------------------------------------------------ grenades and the rest
func _lob(u: S) -> void:
	if u.nade <= 0 or u.dead > 0.0: return
	u.nade -= 1; var n := Toys.make("p_grenade"); n.scale = Vector3.ONE * .7; stage.add_child(n); var f := fwd(u); var x := {n = n, p = eye(u) + f * .5, v = f * 15.0 + Vector3(0, 3.4, 0) + u.v * .4, t = 1.9, by = u}; if map.ray(eye(u), f, .6) < .55: x.p = eye(u)
	nades.append(x); if u == me: snd("dash", 1.2, -6.0); pull_gun = maxf(pull_gun, .7)
func boom(p: Vector3, r: float, dm: float, by: S, how: String) -> void:
	_puff(p, Color("ffb03a"), 16, 7.0); _puff(p + Vector3(0, .4, 0), Color("4a4640"), 12, 4.0, 1.1); var fl := Toys.ball(stage, r * .5, p, Toys.flat(Color(1, .85, .5, .8), true, true)); trail.append([fl, .12, "ball"]); var ds := me.p.distance_to(p); snd("impact", .5, 0.0 - ds * .3); shake = maxf(shake, clampf(1.4 - ds / 14.0, 0, 1))
	for e in all.duplicate(): if e.dead <= 0.0 and (e.team != by.team or e == by): var L := _chest(e).distance_to(p); if L < r and map.sees(p + Vector3(0, .3, 0), _chest(e)): hurt(e, dm * (1.0 - .7 * L / r) * (.5 if e == by else 1.0), by, false, how)
func _call_in() -> void:
	if streak.is_empty(): return
	var s: String = streak.pop_back(); match s:
		"radar": radar = 18.0; say("SPOTTER UP", Color("7fd1ff"), 1.2); snd("boss", 1.6, -8.0)
		"strike":
			var a := eye(me); var f := fwd(me); var q := a + f * map.ray(a, f, 60.0); say("DANGER CLOSE", UI.CORAL, 1.2); var ax := Vector3(f.x, 0, f.z).normalized(); for i in 6: strike.append([q + ax * (i - 2) * 3.0 + Vector3(R.randf_range(-1, 1), 0, R.randf_range(-1, 1)), 1.2 + i * .22])
			snd("dash", .4, 0.0)
		"drone":
			drone_t = 26.0; if drone == null: drone = Node3D.new(); stage.add_child(drone); var m := Toys.flat(Color("39424e")); Toys.box(drone, Vector3(.7, .22, .9), Vector3.ZERO, m); Toys.box(drone, Vector3(.1, .1, .7), Vector3(0, -.2, .3), Toys.flat(Color("20262e"))); Toys.ball(drone, .09, Vector3(0, 0, .48), Toys.flat(Color("7fd1ff"), true)); for x in [-1, 1]: for z in [-1, 1]: Toys.disc(drone, .34, Vector3(x * .55, .16, z * .5), Toys.flat(Color(.8, .9, 1.0, .35), true, true)); Toys.box(drone, Vector3(.45, .05, .06), Vector3(x * .4, .05, z * .4), m)
			drone.position = me.p + Vector3(0, 6, 0); say("DRONE OUT", Color("7fd1ff"), 1.2)
func _things(d: float) -> void:
	for x in nades.duplicate():
		x.t -= d; x.v.y -= 14.0 * d; var L: float = x.v.length() * d
		if L > .001:
			var dir: Vector3 = x.v.normalized(); if map.ray(x.p, dir, L + .1) < L + .09: # off the walls
				var nx := map.ray(x.p, Vector3(signf(dir.x), 0, 0), absf(x.v.x) * d + .1) < absf(x.v.x) * d + .1; var nz := map.ray(x.p, Vector3(0, 0, signf(dir.z)), absf(x.v.z) * d + .1) < absf(x.v.z) * d + .1; if nx: x.v.x *= -.45
				if nz: x.v.z *= -.45
				if not nx and not nz: x.v = Vector3(x.v.x * .6, absf(x.v.y) * .35, x.v.z * .6)
				if absf(x.v.y) > 1.0: snd("step", 1.8, -10.0)
			else: x.p += x.v * d
		x.p.y = maxf(x.p.y, .06); x.n.position = x.p; x.n.rotation += Vector3(6, 3, 0) * d * minf(1.0, x.v.length() * .3); if x.t <= 0.0: x.n.queue_free(); nades.erase(x); boom(x.p, 5.6, 150.0, x.by, "Grenade")
	for x in strike.duplicate(): x[1] -= d; if x[1] <= 0.0: strike.erase(x); boom(Vector3(x[0].x, map.floor_at(x[0] + Vector3(0, 3, 0), .1, 9.0) + .1, x[0].z), 5.4, 190.0, me, "Air strike")
	radar = maxf(0.0, radar - d)
	if drone_t > 0.0 and drone:
		drone_t -= d; drone_cd -= d; var tg: S = null; var bd := 34.0; for e in all: if e.team != me.team and e.dead <= 0.0: var L := e.p.distance_to(drone.position); if L < bd and map.sees(drone.position, _chest(e)): bd = L; tg = e
		var to := (tg.p if tg else me.p) + Vector3(sin(clock * .6) * 4.0, 6.0, cos(clock * .6) * 4.0); drone.position = drone.position.lerp(to, d * 1.1); if tg: var v := tg.p - drone.position; drone.rotation.y = lerp_angle(drone.rotation.y, atan2(v.x, v.z), d * 6.0); if drone_cd <= 0.0: drone_cd = .16; _line(drone.position, _chest(tg), Color("7fd1ff")); hurt(tg, 11.0, me, false, "Drone"); snd("shoot", 1.6, -14.0)
		if drone_t <= 0.0: drone.queue_free(); drone = null
	for x in trail.duplicate():
		x[1] -= d; if x[1] <= 0.0: x[0].queue_free(); trail.erase(x)
		elif x[2] == "ball": x[0].scale += Vector3.ONE * d * 9.0
	for x in puffs.duplicate():
		x.t -= d; if x.t <= 0.0: x.n.queue_free(); puffs.erase(x); continue
		x.v.y -= 9.0 * d * x.g; for i in x.l.size(): x.l[i] += (x.w[i] as Vector3) * d; x.w[i].y -= 9.0 * d * x.g; x.n.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, i * 1.3).scaled(Vector3.ONE * x.s * minf(1.0, x.t * 4.0)), x.l[i]))
	for q in pops: q[2] += d
	pops = pops.filter(func(q): return q[2] < 1.6); hitm = maxf(0.0, hitm - d); red = maxf(0.0, red - d * .7); for q in hurt_from: q[1] -= d
	hurt_from = hurt_from.filter(func(q): return q[1] > 0.0); if made.get("fl", 0.0) > 0.0: made.fl -= d; if made.fl <= 0.0 and flash: flash.visible = false
func _puff(p: Vector3, c: Color, n: int, sp := 2.6, life := .4) -> void:
	if puffs.size() > 26 or headless() or p.distance_to(cam.global_position) < .9: return
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var bx := BoxMesh.new(); bx.size = Vector3.ONE; mm.mesh = bx; mm.instance_count = n; var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = Toys.flat(c, true); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(p - Vector3.ONE * 6, Vector3.ONE * 12); stage.add_child(mi); var l := []; var w := []
	for i in n: l.append(p); w.append(Vector3(R.randf_range(-1, 1), R.randf_range(-.2, 1.2), R.randf_range(-1, 1)) * sp)
	for i in n: mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * .001), p))
	puffs.append({n = mi, l = l, w = w, v = Vector3.ZERO, t = life, g = 1.0 if life < 1.0 else -.12, s = .05 if sp < 4.0 else (.22 if life < 1.0 else .5)})
func _mark(p: Vector3, d: Vector3) -> void:
	var n := Vector3.ZERO; for a in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.BACK, Vector3.FORWARD]: if d.dot(a) < -.05 and map.ray(p + a * .06, -a, .2) < .08: n = a; break
	if n == Vector3.ZERO: return
	var bs := Basis.looking_at(-n, Vector3.UP if absf(n.y) < .5 else Vector3.RIGHT); marks.multimesh.set_instance_transform(mk % 48, Transform3D(bs, p + n * .012)); mk += 1
func _tracer(u: S, to: Vector3) -> void:
	var from := eye(u) - Vector3(0, .22, 0) + fwd(u) * .7; if u == me and not o.get("auto", false): from = cam.global_position + cam.global_basis * Vector3(.10 * (1.0 - aim), -.07, -.9)
	_line(from, to, Color("ffe9a8") if u.team == me.team else Color("ffb08a"))
func _line(a: Vector3, b_: Vector3, c: Color) -> void:
	if headless() or trail.size() > 30 or a.distance_to(b_) < 1.5: return
	var L := a.distance_to(b_); var n := Toys.box(stage, Vector3(.018, .018, L), (a + b_) * .5, Toys.flat(Color(c, .55), true, true)); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.look_at_from_position((a + b_) * .5, b_, Vector3.UP if absf((b_ - a).normalized().y) < .98 else Vector3.RIGHT); trail.append([n, .045, "line"])
func _eyes(d: float) -> void: ## the camera, and the gun bobbing about in front of it
	kv -= kv * minf(1.0, d * 9.0); kick += kv * d; kick -= kick * minf(1.0, d * 5.0); shake = maxf(0.0, shake - d * 1.8); var u := me
	if not u.bot: u.pitch = clampf(u.pitch + deg_to_rad(kv.x * d * .55), -1.4, 1.4); u.yaw += deg_to_rad(kv.y * d * .5)
	var g: Dictionary = gun(u); var z := lerpf(1.0, g.zoom, aim * aim * (3.0 - 2.0 * aim)); cam.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(36.0)) / z)) + (4.0 if slide > 0.0 else 0.0)
	var e := eye(u); if u.dead > 0.0: e = u.p + Vector3(0, lerpf(1.5, .35, clampf(u.fell * 2.5, 0, 1)), 0)
	elif u.down > 0.0: e = u.p + Vector3(0, .55, 0)
	var sh := Vector3(R.randf_range(-1, 1), R.randf_range(-1, 1), R.randf_range(-1, 1)) * shake * .05; cam.position = cam.position.lerp(e, 1.0) + sh; cam.rotation = Vector3(u.pitch + deg_to_rad(kick.x * .45) + sh.y * .4, u.yaw + deg_to_rad(kick.y * .4), (.5 if u.dead > 0.0 else 0.0) + (.05 if slide > 0.0 else 0.0) - stick.x * .012)
	if vm == null or vgun == null or not is_instance_valid(vgun): return
	vm.visible = u.dead <= 0.0 and not (g.has("scope") and aim > .85) and not o.get("auto", false); pull_gun = move_toward(pull_gun, 0.0, d * 3.4); made.kb = move_toward(made.get("kb", 0.0), 0.0, d * 9.0); var k: float = made.kb; var mov := clampf(u.v.length() / 6.0, 0, 1) * (1.0 - aim * .85); var run := mov > .95 and u.v.length() > 6.1 and slide <= 0.0; made.run = move_toward(made.get("run", 0.0), 1.0 if run else 0.0, d * 6.0); var rl := 0.0; if u.rel > 0.0: var f := 1.0 - u.rel / float(g.rel); rl = clampf(sin(clampf(f, 0, 1) * PI) * 1.6, 0, 1)
	var hip := Vector3(.135, -.165, -.40); var ads := Vector3(0, -_top() - .017, -.36); if u.gun in HcData.SIDE: ads.y = -_top() - .004; ads.z = -.46
	elif u.gun == "shotgun": ads.y = -_top() - .012
	var p := hip.lerp(ads, aim * aim * (3.0 - 2.0 * aim)); p += Vector3(sin(bob) * .011, -absf(cos(bob)) * .012, 0) * mov + Vector3(sin(t * 1.3) * .0016, sin(t * 1.9) * .0022, 0) * (1.0 - aim * .7) + Vector3(-sway.x, sway.y, 0) * .5 + Vector3(0, .004, .035 if u.gun != "sniper" else .07) * k * (1.0 - aim * .5) + Vector3(-.03, -.10, .03) * rl + Vector3(0, -.24, .05) * pull_gun * pull_gun + Vector3(-.02, -.03, .02) * made.run
	vgun.scale = Vector3.ONE * lerpf(.86, 1.0, aim); vgun.position = p; vgun.rotation = Vector3(k * .05 * (1.0 - aim * .6) - rl * .35 - pull_gun * .6 - made.run * .15, sway.x * 1.4 + made.run * .55 + rl * .25, sway.x * -1.5 + rl * .5 + made.run * .1)
# ------------------------------------------------------------ the others
func _bot(u: S, d: float) -> void:
	if u.dead > 0.0 or u.down > 0.0: u.v = Vector3.ZERO; return
	if u.zed: _shamble(u, d); return
	u.think -= d; u.st -= d; u.lost += d; var q := foes_at(sk) if u.team != me.team else (sk if o.get("auto", false) else mates_at(lerpf(.35, .75, sk * .6 + .2)) * .88); if u == me: q = o.get("dull", sk)
	if mode == "dead": q = .5
	if u.think <= 0.0: # look about
		u.think = R.randf_range(.16, .28); var bst: S = null; var bs := 1e9; var a := eye(u); var f := fwd(u)
		for e in all:
			if e.team == u.team or e.dead > 0.0 or e.down > 0.0 and not e.zed: continue
			var v := _chest(e) - a; var L := v.length(); if L > 42.0: continue
			var c := (v / L).dot(f); if c < .35 and L > 3.5 and e.shown <= 0.0 and e != u.foe: continue
			var s := L * (1.0 if e != u.foe else .7) - (4.0 if e.hp < 50 else 0.0); if s < bs and map.sees(a, _chest(e)): bs = s; bst = e
		if bst: if u.foe != bst: u.saw = 0.0; u.err = Vector2(R.randf_range(-1, 1), R.randf_range(-.5, .5)) * lerpf(.16, .06, q)
		if bst: u.foe = bst; u.lost = 0.0; u.last = bst.p
		elif u.lost > 2.5: u.foe = null
	if u.foe and u.foe.dead > 0.0: u.foe = null
	var g: Dictionary = gun(u); var mv := Vector3.ZERO; var sp := 4.7 * float(g.walk)
	if u.foe and u.lost < .5:
		u.saw += d; var v := _chest(u.foe) - eye(u); var L := v.length(); var ty := atan2(-v.x, -v.z); var tp := atan2(v.y, Vector2(v.x, v.z).length()); var k := minf(1.0, d * lerpf(5.0, 11.0, q)); u.yaw = lerp_angle(u.yaw, ty, k); u.pitch = lerpf(u.pitch, tp, k)
		var least := lerpf(.052, .013, q) * (1.0 + u.foe.v.length() * .10); if u.err.length() > least: u.err = u.err.move_toward(Vector2.ZERO, d * lerpf(.045, .15, q))
		elif R.randf() < d * 6.0: u.err = Vector2(R.randf_range(-1, 1), R.randf_range(-1, 1)) * least * 1.8
		if u.st <= 0.0: u.st = R.randf_range(.4, 1.1); u.strafe = [-1.0, 1.0, 0.0][R.randi() % 3]; u.burst = R.randf_range(.3, .9)
		var r := Vector3(-v.z, 0, v.x).normalized(); mv = r * u.strafe * .6; var ideal := {shotgun = 5.0, smg = 9.0, sniper = 24.0}.get(u.gun, 14.0) as float; if L > ideal * 1.4: mv += Vector3(v.x, 0, v.z).normalized() * .7
		elif L < ideal * .4: mv -= Vector3(v.x, 0, v.z).normalized() * .5
		u.burst -= d; if u.saw > lerpf(.80, .26, q) and u.burst > -lerpf(.45, .12, q) and absf(angle_difference(u.yaw, ty)) < .16: if u.burst > 0.0 and (g.auto or R.randf() < d * 9.0): shoot(u)
		if u.burst < -lerpf(.45, .12, q): u.burst = R.randf_range(.3, .9)
		if u.nade > 0 and L > 9.0 and L < 20.0 and R.randf() < d * .05: u.pitch += .12; _lob(u)
		mv *= sp * .72; u.path = PackedVector2Array()
	else:
		u.pitch = lerpf(u.pitch, 0.0, d * 3.0); u.err = Vector2.ZERO
		if u.pi >= u.path.size(): _where(u)
		if u.pi < u.path.size():
			var c := u.path[u.pi]; var v := Vector3(c.x - u.p.x, 0, c.y - u.p.z); if v.length() < .45: u.pi += 1
			else:
				mv = v.normalized() * sp * 1.08; u.yaw = lerp_angle(u.yaw, atan2(-v.x, -v.z), minf(1.0, d * 6.0))
				if u.v.length() > .5 and u.hurt_t > 0.0: var was: Vector3 = u.last if false else u.goal; u.stuck = u.stuck + d if made.get(u, u.p).distance_to(u.p) < .02 else 0.0; made[u] = u.p; if u.stuck > .5: u.stuck = 0.0; u.path = PackedVector2Array(); if was != Vector3.ZERO: u.st = 0.0
	if u.mag <= 0: _reload(u)
	for e in all: if e != u and e.dead <= 0.0 and not e.zed: var v := u.p - e.p; v.y = 0; if v.length() < .7 and v.length() > .01: mv += v.normalized() * 1.6
	u.v = u.v.lerp(mv, minf(1.0, d * 9.0))
func _where(u: S) -> void: ## somewhere sensible to go
	var g := Vector3.ZERO
	if u.foe and u.lost < 2.5: g = u.last
	elif mode == "dom":
		var bs := 1e9; for i in 3: var s: float = u.p.distance_to(map.points[i]) + R.randf() * 16.0 + (22.0 if own[i] == u.team and pts[i] * (1 if u.team == 0 else -1) > .95 else 0.0); if s < bs: bs = s; g = map.points[i]
		g += Vector3(R.randf_range(-1.4, 1.4), 0, R.randf_range(-1.4, 1.4))
	elif mode == "dead":
		var fr: S = null; for e in all: if not e.zed and e.down > 0.0 and e != u: fr = e
		g = fr.p if fr else me.p + Vector3(R.randf_range(-5, 5), 0, R.randf_range(-5, 5)); if u == me: g = map.hot[R.randi() % map.hot.size()]
	else:
		g = map.hot[R.randi() % map.hot.size()]; if R.randf() < .5: var bd := 1e9; for e in all: if e.team != u.team and e.dead <= 0.0: var L := e.p.distance_to(u.p) + R.randf() * 14.0; if L < bd: bd = L; g = e.p
	u.goal = g; u.path = map.path(u.p, g); u.pi = 1 if u.path.size() > 1 else 0
# ------------------------------------------------------------ holding ground
func _hold_line(d: float) -> void:
	for i in 3:
		var n := [0, 0]; for u in all: if u.dead <= 0.0 and Vector2(u.p.x - map.points[i].x, u.p.z - map.points[i].z).length() < 2.9 and absf(u.p.y - map.points[i].y) < 1.6: n[u.team] += 1
		var was: int = own[i]; if n[0] != n[1] and (n[0] == 0 or n[1] == 0): pts[i] = clampf(pts[i] + (d / 5.0) * (1.0 + .4 * (maxi(n[0], n[1]) - 1)) * (1.0 if n[0] > 0 else -1.0), -1.0, 1.0)
		if pts[i] >= 1.0: own[i] = 0
		elif pts[i] <= -1.0: own[i] = 1
		elif own[i] == 0 and pts[i] < 0.0 or own[i] == 1 and pts[i] > 0.0: own[i] = -1
		if own[i] != was:
			var c: Color = Color.WHITE if own[i] < 0 else tc[own[i]]; flags[i][0].material_override = Toys.flat(Color(c, .3), true, true); flags[i][1].material_override = Toys.flat(c, true)
			if own[i] >= 0: news("%s has %s" % ["Your team" if own[i] == 0 else "The other team", "ABC"[i]], c); snd("confirm" if own[i] == 0 else "downed", 1.0, -7.0)
			for u in all: if own[i] == u.team and u.p.distance_to(map.points[i]) < 3.2: u.score += 150; if u == me: _pop("FLAG " + "ABC"[i], 150)
	dom_t += d; if dom_t >= 1.5: dom_t = 0.0; for i in 3: if own[i] >= 0: side[own[i]] += 1
	if side[0] >= goal_n or side[1] >= goal_n: _whistle()
# ------------------------------------------------------------ the dead shift
func _night(d: float) -> void:
	var zs := 0; for u in all: if u.zed and u.dead <= 0.0: zs += 1
	if due <= 0 and zs == 0:
		if rest_ <= 0.0 and wave > 0: rest_ = 9.0; say("MORNING", UI.ACID, 2.0, "Night %d done" % wave); snd("level_up"); cash += 100 * wave
		for u in all: if u.dead > 0.0 and not u.zed: u.dead = 0.0; spawn(u); u.body.visible = u != me; news(u.name + " is back", tc[0])
		rest_ -= d; if rest_ <= 0.0: wave += 1; due = 6 + wave * 3; say("NIGHT %d" % wave, UI.CORAL, 2.2); snd("boss", .8, -3.0); if wave % 5 == 0: _rise(true)
	elif due > 0 and zs < 11: made.zt = made.get("zt", 0.0) - d; if made.zt <= 0.0: made.zt = maxf(.35, 1.6 - wave * .1); due -= 1; _rise(false)
	for x in drops.duplicate():
		x[2] -= d; x[0].rotation.y += d * 2.0; if x[2] <= 0.0: x[0].queue_free(); drops.erase(x); continue
		if me.p.distance_to(x[0].position) < 1.6 and me.dead <= 0.0: x[0].queue_free(); drops.erase(x); snd("gem"); match x[1]:
			"MAX AMMO": store.clear(); me.mag = gun(me).mag; me.spare = gun(me).spare; me.nade = 2; say("MAX AMMO", UI.ACID, 1.4)
			"ONE HIT": made.one = clock + 20.0; say("ONE HIT", UI.CORAL, 1.4, "Twenty seconds")
			"CLEAR OUT": say("CLEAR OUT", UI.ACID, 1.4); for z in all.duplicate(): if z.zed and z.dead <= 0.0 and not z.boss: _die(z, me, false, "")
func _rise(boss: bool) -> void:
	var l: Array = map.spawn[0] + map.spawn[1]; var p: Vector3 = l[R.randi() % l.size()]; for i in 6: if p.distance_to(me.p) < 10.0: p = l[R.randi() % l.size()]
	var z := S.new(); z.zed = true; z.team = 1; z.name = "the dead"; z.p = p; z.boss = boss; z.fast = 1.0 if R.randf() > wave * .09 - .1 else 1.8; z.mhp = 70.0 + wave * 22.0; if boss: z.mhp *= 14.0; z.fast = 1.3
	z.hp = z.mhp; z.body = _troop("s_undead", Color(.86, .95, .84) if not boss else Color(1.5, .55, .5)); stage.add_child(z.body); z.body.scale = Vector3.ONE * (1.5 if boss else 1.0); z.ap = Toys.player(z.body); z.ap.playback_default_blend_time = .15; for c in ["Idle", "Walk", "Run_Arms"]: z.ap.get_animation(c).loop_mode = Animation.LOOP_LINEAR
	all.append(z)
func _shamble(u: S, d: float) -> void:
	u.think -= d; if u.think <= 0.0: # the closest warm one
		u.think = R.randf_range(.4, .8); var bd := 1e9; u.foe = null; for e in all: if not e.zed and e.dead <= 0.0 and e.down <= 0.0: var L := e.p.distance_to(u.p); if L < bd: bd = L; u.foe = e
		if u.foe: if map.sees(u.p + Vector3(0, .7, 0), _chest(u.foe)) and absf(u.foe.p.y - u.p.y) < .6 and bd < 12.0: u.path = PackedVector2Array([Vector2(u.foe.p.x, u.foe.p.z)]); u.pi = 0
		else: u.path = map.path(u.p, u.foe.p); u.pi = 1 if u.path.size() > 1 else 0
	var mv := Vector3.ZERO; if u.foe and u.p.distance_to(u.foe.p) < (1.35 if not u.boss else 2.0):
		var v := u.foe.p - u.p; u.yaw = lerp_angle(u.yaw, atan2(-v.x, -v.z), minf(1.0, d * 8.0)); if u.cd <= 0.0: u.cd = 1.15; u.saw = .4; u.clip = "Idle_Attack"; u.ap.play("Idle_Attack", .08, 1.6)
	elif u.pi < u.path.size(): var c := u.path[u.pi]; var v := Vector3(c.x - u.p.x, 0, c.y - u.p.z); if v.length() < .5: u.pi += 1
	else: mv = v.normalized() * 1.75 * u.fast * (1.0 + wave * .03); u.yaw = lerp_angle(u.yaw, atan2(-v.x, -v.z), minf(1.0, d * 6.0))
	if u.saw > 0.0: u.saw -= d; if u.saw <= 0.0 and u.foe and u.p.distance_to(u.foe.p) < (1.8 if not u.boss else 2.6): hurt(u.foe, 34.0 if not u.boss else 60.0, u)
	for e in all: if e != u and e.zed and e.dead <= 0.0: var v := u.p - e.p; v.y = 0; if v.length() < .62 and v.length() > .01: mv += v.normalized() * .9
	u.v = u.v.lerp(mv, minf(1.0, d * 6.0)); if made.get("one", -1.0) > clock and not u.boss: u.hp = minf(u.hp, 1.0)
func _zed_down(e: S, by: S, head: bool) -> void:
	if by == me: hitk = true; hitm = .3; cash += 100 if head else 60; _pop("HEAD" if head else "KILL", 100 if head else 60); snd("kill", .8, -8.0); if head: heads += 1
	if by == me: var r := rec(); r.kills[by.gun] = int(r.kills.get(by.gun, 0)) + 1
	if R.randf() < .045 or e.boss: var w: String = ["MAX AMMO", "ONE HIT", "CLEAR OUT"][R.randi() % 3]; var n := Toys.box(stage, Vector3(.4, .4, .4), e.p + Vector3(0, .8, 0), Toys.flat({"MAX AMMO": Color("7fd1ff"), "ONE HIT": Color("ff6a5a"), "CLEAR OUT": Color("ffd34d")}[w], true)); n.rotation.x = .6; drops.append([n, w, 18.0])
func _fallen(u: S, d: float) -> void: ## on the floor, waiting for somebody
	u.down -= d; var got := false; for e in all: if not e.zed and e != u and e.dead <= 0.0 and e.down <= 0.0 and e.p.distance_to(u.p) < 1.8 and (e != me or held.has("use") or e.bot): got = true
	u.help = u.help + d if got else maxf(0.0, u.help - d); if u != me or o.get("auto", false): u.body.position = u.p
	if u.help > 3.0: u.down = 0.0; u.hp = 60.0; u.guard = 1.5; u.clip = ""; news("%s back up" % ("You're" if u == me else u.name + "'s"), tc[0]); snd("revive")
	elif u.down <= 0.0: u.dead = 1.0; u.fell = 0.0; u.d += 1; news("%s gone till morning" % ("You're" if u == me else u.name + "'s"), UI.CORAL)
	var up_ := 0; for e in all: if not e.zed and e.dead <= 0.0 and e.down <= 0.0: up_ += 1
	if up_ == 0: _whistle()
func _nearby() -> void:
	for e in all: if e != me and not e.zed and e.down > 0.0 and e.p.distance_to(me.p) < 1.9: near = {t = "HELP UP", f = func(): pass}; return
	for c in crates: if (c[0] as Vector3).distance_to(me.p) < 2.1: near = {t = "%s  %d" % [c[1][0], c[1][1]], f = _buy.bind(c[1])}; return
func _buy(q: Array) -> void:
	if cash < q[1]: say("NEED %d" % q[1], UI.CORAL, .8); snd("downed", 1.4, -8.0); return
	if q[2] == "armour" and me.mhp > 100.0: say("ALREADY WEARING IT", Color.WHITE, .8); return
	cash -= q[1]; snd("coin"); match q[2]:
		"gun": var l := HcData.MAIN.filter(func(x): return x != guns[0] and x != guns[1]); store.erase(gi); guns[gi] = l[R.randi() % l.size()]; var keep := gi; gi = 1 - gi; store[1 - keep] = store.get(1 - keep, [me.mag, me.spare]); var other: Array = store[1 - keep]; equip(keep); store[1 - keep] = other; store[keep] = [me.mag, me.spare]; say(HcData.G_[guns[gi]].n.to_upper(), UI.ACID, 1.4)
		"ammo": me.mag = gun(me).mag; me.spare = gun(me).spare; me.nade = 2; say("STOCKED UP", UI.ACID, 1.0)
		"armour": me.mhp = 200.0; me.hp = 200.0; say("PADDED", UI.ACID, 1.0)
# ------------------------------------------------------------ full time
func _whistle() -> void:
	if phase != "play": return
	phase = "end"; end_t = 0.0; firing = false; aiming = false; held.clear(); modal = true; zi = 0; var l := all.filter(func(u): return not u.zed); l.sort_custom(func(a, b_): return a.score > b_.score)
	won = side[0] > side[1] if mode in ["tdm", "dom"] else (me.rung >= 8 if mode == "gun" else wave >= 6); made.best = l[0]; var xp := int(me.score * .6 + (300 if won else 120) + wave * 60); var r := rec(); r.xp += xp; made.xp = xp; made.lv0 = r.lv; while r.xp >= HcData.need(r.lv): r.xp -= HcData.need(r.lv); r.lv += 1
	snd("level_up" if won else "downed"); if o.get("auto", false): _out()
func _out() -> void: finish({win = won, k = me.k, d = me.d, a = me.a, score = side.duplicate(), mode = mode, wave = wave, mvp = made.best == me, best = made.best.name, secs = clock, heads = heads, dealt = int(dealt), run = best_run, game = "hc", board = all.filter(func(u): return not u.zed).map(func(u): return [u.name, u.k, u.d, u.score])})
func quit_() -> void:
	if phase == "menu": finish({quit = true, seen = true}); return
	super.quit_()
func pauses() -> Array: return ([["NEXT CLASS: %s" % kits()[int(made.get("next", ci))].n, func(): made.next = (int(made.get("next", ci)) + 1) % 5]] if mode in ["tdm", "dom"] and phase == "play" else []) + [["SHOOTS BY ITSELF: %s" % ("ON" if simple else "OFF"), func(): simple = not simple; rec().simple = simple], ["LOOK SPEED: %s" % {.7: "SLOW", 1.0: "NORMAL", 1.5: "FAST"}.get(o.get("sens", 1.0), "NORMAL"), func(): o.sens = {.7: 1.0, 1.0: 1.5, 1.5: .7}.get(o.get("sens", 1.0), 1.0)]]
func back() -> void:
	if phase == "menu":
		if page != "play": page = "play"
		else: quit_()
	elif phase == "end": _out()
# ------------------------------------------------------------ on the glass
func paint(c: Control) -> void:
	match phase:
		"menu": _menu(c)
		"play": _glass(c)
		"end": _full(c)
func _menu(c: Control) -> void:
	var k := K(); var m := UI.margin() * .6 + 18 * k; var r := rec(); tx(c, Vector2(m, 62 * k), "HARD CONTACT", 44, Color("ff8a5a")); tx(c, Vector2(m, 88 * k), "Level %d   %d / %d" % [r.lv, r.xp, HcData.need(r.lv)], 18, Color("b9c6da"), 0, UI.F_BOLD); bar(c, Rect2(m, 98 * k, 240 * k, 6 * k), r.xp / float(HcData.need(r.lv)), Color("ff8a5a"))
	var tabs := [["play", "PLAY"], ["gun", "LOADOUT"]]; for i in 2: ib(c, Rect2(size.x - m - (2 - i) * 170 * k, 30 * k, 156 * k, 46 * k), tabs[i][1], func(): page = tabs[i][0]; zi = 0; Au.play("tick"), Color("c8552f") if page == tabs[i][0] else Color("1d2738"), "", false, 22)
	if page == "play":
		var ks := HcData.MODE.keys(); var w := minf(400 * k, size.x * .42); var h := minf(92 * k, (size.y - 230 * k) / 4.0 - 10 * k); for i in 4: var q: String = ks[i]; ib(c, Rect2(m, 130 * k + i * (h + 10 * k), w, h), HcData.MODE[q][0], func(): mode = q, Color("35506e") if mode == q else Color("1d2738"), HcData.MODE[q][1], mode == q, 24)
		tx(c, Vector2(size.x - m, 122 * k), "WHERE", 18, Color("8fa3bf"), 2); var mp: String = made.get("map", "any"); var l := ["any"] + HcMap.NAMES.keys(); for i in 4: var q: String = l[i]; ib(c, Rect2(size.x - m - 270 * k, 134 * k + i * 58 * k, 270 * k, 50 * k), HcMap.NAMES.get(q, "SURPRISE ME"), func(): made.map = q, Color("35506e") if mp == q else Color("1d2738"), "", mp == q, 20)
		ib(c, Rect2(size.x - m - 270 * k, size.y - 96 * k, 270 * k, 70 * k), "DEPLOY", func(): start(mode, mp if mp != "any" else HcMap.NAMES.keys()[R.randi() % 3]), Color("d9691f"), "", false, 32)
	else:
		_kit(c, k, m, r)
	ib(c, Rect2(m, size.y - 72 * k, 130 * k, 46 * k), "BACK", back, Color("2a3648"), "", false, 20)
func _kit(c: Control, k: float, m: float, r: Dictionary) -> void: ## five classes across the top, what's in this one down the side, and what else it could be on the right
	var C: Dictionary = kits()[ci]; var cw := minf(190 * k, (size.x - m * 2) / 5.0)
	for i in 5: ib(c, Rect2(m + i * cw, 112 * k, cw - 8 * k, 46 * k), kits()[i].n, func(): _cls(i), Color("c8552f") if i == ci else Color("1d2738"), HcData.G_[kits()[i].main].n, false, 18)
	var P: Array = C.perk; var rows := [["main", "MAIN", HcData.G_[C.main].n], ["sight", "SIGHT", ""], ["barrel", "BARREL", ""], ["grip", "GRIP", ""], ["mag", "MAGAZINE", ""], ["side", "SIDEARM", HcData.G_[C.side].n], ["p0", "FIRST PERK", HcData.PERK[P[0]][0] if P.size() > 0 else "NONE"], ["p1", "SECOND PERK", HcData.PERK[P[1]][0] if P.size() > 1 else "NONE"], ["paint", "PAINT", HcData.CAMO[r.camo.get(guns[pick_gun], "plain")][0].to_upper()]]
	for i in rows.size():
		var q: Array = rows[i]; if HcData.FIT.has(q[0]): q[2] = HcData.FIT[q[0]].get(C.fit.get(q[0], ""), HcData.FIT[q[0]].values()[0])[0]
		var y := 168 * k + i * 48 * k; var in_ := 22 * k if HcData.FIT.has(q[0]) else 0.0; ib(c, Rect2(m + in_, y, 260 * k - in_, 43 * k), (q[2] as String).to_upper(), func(): _slot(q[0]), Color("35506e") if slot_ == q[0] else Color("1d2738"), q[1], slot_ == q[0], 18)
	var x := size.x - m - 340 * k; var g: String = guns[pick_gun]; var gd := HcData.built(g, C.fit) if pick_gun == 0 else HcData.G_[g] as Dictionary; var g0: Dictionary = HcData.G_[g]; tx(c, Vector2(x, 194 * k), gd.n.to_upper(), 28); tx(c, Vector2(x + 340 * k, 194 * k), gd.kind, 15, Color("b9c6da"), 2, UI.F_BOLD, 0)
	var st := func(z: Dictionary) -> Array: return [["DAMAGE", z.dmg * z.get("pel", 1) / 125.0], ["RATE", .066 / float(z.gap)], ["RANGE", float(z.r1) / 75.0], ["CONTROL", 1.0 - float(z.kick.x) / 5.0], ["SPEED", (float(z.walk) - .7) / .48], ["MAGAZINE", float(z.mag) / 88.0]]
	var s1: Array = st.call(gd); var s0: Array = st.call(g0)
	for i in 6: var bx := x + (i % 2) * 174 * k; var by := 214 * k + i / 2 * 24 * k; tx(c, Vector2(bx, by + 8 * k), s1[i][0], 13, Color("8fa3bf"), 0, UI.F_BOLD, 0); var W := 80.0 * k; c.draw_rect(Rect2(bx + 84 * k, by, W, 8 * k), Color(1, 1, 1, .12)); var a := clampf(s0[i][1], 0, 1); var b := clampf(s1[i][1], 0, 1); c.draw_rect(Rect2(bx + 84 * k, by, W * minf(a, b), 8 * k), Color("ff8a5a")); c.draw_rect(Rect2(bx + 84 * k + W * minf(a, b), by, W * absf(a - b), 8 * k), Color("8ce86a") if b > a else Color(.9, .2, .2, .6))
	var opt := [] # [name, line, open?, chosen?, what it does]
	if slot_ in ["main", "side"]:
		for q: String in (HcData.MAIN if slot_ == "main" else HcData.SIDE): opt.append([HcData.G_[q].n, HcData.G_[q].blurb, HcData.G_[q].lv, C[slot_] == q, func(): C[slot_] = q])
	elif HcData.FIT.has(slot_):
		var F: Dictionary = HcData.FIT[slot_]; for q: String in F: opt.append([F[q][0], F[q][1], F[q][2], C.fit.get(slot_, F.keys()[0]) == q, func(): C.fit[slot_] = q])
	elif slot_ == "paint":
		for q: String in HcData.CAMO: opt.append([HcData.CAMO[q][0], "%d kills with this gun" % HcData.CAMO[q][2] if HcData.CAMO[q][2] > 0 else "As issued", -HcData.CAMO[q][2], r.camo.get(g, "plain") == q, func(): r.camo[g] = q])
	else:
		var at_ := int(slot_ == "p1"); for q: String in HcData.PERK: opt.append([HcData.PERK[q][0], HcData.PERK[q][1], HcData.PERK[q][2], q in P, func(): _perk(C, q, at_)])
	var two := opt.size() > 6; var ow := 166.0 * k if two else 340.0 * k
	for i in opt.size():
		var q: Array = opt[i]; var ok: bool = r.lv >= q[2] if q[2] >= 0 else int(r.kills.get(g, 0)) >= -q[2]; if q[2] == 0: ok = true
		var R_ := Rect2(x + (i % 2 if two else 0) * 174 * k, 292 * k + (i / 2 if two else i) * 56 * k, ow, 50 * k); ib(c, R_, q[0], func(): if ok: q[4].call(); wear(ci); _stand(); Au.play("tick"), (Color("35506e") if q[3] else Color("1d2738")) if ok else Color("12161f"), q[1] if ok else ("Level %d" % q[2] if q[2] > 0 else "%d of %d kills" % [int(r.kills.get(g, 0)), -q[2]]), q[3], 18)
func _cls(i: int) -> void:
	wear(i); pick_gun = 0; if slot_ == "side": slot_ = "main"
	_stand(); Au.play("tick")
func _slot(q: String) -> void: slot_ = q; pick_gun = 1 if q == "side" else (pick_gun if q == "paint" else 0); _stand(); Au.play("tick")
func _perk(C: Dictionary, q: String, at_: int) -> void: ## two, and never the same one twice
	var P: Array = C.perk; while P.size() < 2: P.append("")
	if q in P: var j := P.find(q); P[j] = P[at_]
	P[at_] = q; C.perk = P.filter(func(z): return z != "")
func _glass(c: Control) -> void:
	var k := K(); var mid := size * .5; var g: Dictionary = gun(me); var L := UI.margin() * .6 + 12 * k
	c.draw_texture_rect(_edge(), Rect2(Vector2.ZERO, size), false, Color(.03, .03, .05, .55))
	if red > 0.0 or me.hp < me.mhp * .4: var a := clampf(red * .5 + (1.0 - me.hp / (me.mhp * .4) if me.hp < me.mhp * .4 else 0.0) * .4, 0, .6); c.draw_texture_rect(_edge(), Rect2(Vector2.ZERO, size), false, Color(.62, .03, .03, a * 1.5))
	for e in all: # names, and who needs a hand
		if e == me or e.dead > 0.0 or e.zed: continue
		var hp := e.p + Vector3(0, 2.15, 0); if not seen(hp): continue
		var s := at(hp); var L2 := e.p.distance_to(me.p)
		if e.team == me.team:
			tx(c, s, e.name, 13, Color(tc[0], .85) if e.down <= 0.0 else UI.CORAL, 1, UI.F_BOLD, 4); if e.down > 0.0: bar(c, Rect2(s + Vector2(-26, 6) * k, Vector2(52, 5) * k), e.help / 3.0 if e.help > 0.0 else e.down / 24.0, UI.ACID if e.help > 0.0 else UI.CORAL)
		elif made.get("ov") == e and L2 < 40.0: tx(c, s, e.name, 13, tc[1], 1, UI.F_BOLD, 4)
	made.ov = _over(me, .7) if Engine.get_process_frames() % 6 == 0 else made.get("ov")
	if mode == "dom": for i in 3: var fp: Vector3 = map.points[i] + Vector3(0, 3.3, 0); if seen(fp): var s := at(fp); s = s.clamp(Vector2(60, 90) * k, size - Vector2(60, 60) * k); var cl: Color = Color.WHITE if own[i] < 0 else tc[own[i]]; c.draw_circle(s, 15 * k, Color(0, 0, 0, .55), true, -1, true); c.draw_arc(s, 15 * k, -PI * .5, -PI * .5 + TAU * absf(pts[i]), 24, tc[0] if pts[i] > 0 else tc[1], 4 * k, true); tx(c, s + Vector2(0, 6 * k), "ABC"[i], 17, cl, 1)
	if mode == "dead":
		for q in crates: var s3: Vector3 = q[0] + Vector3(0, 1.3, 0); if seen(s3) and s3.distance_to(me.p) < 16.0: tx(c, at(s3), q[1][0], 14, UI.ACID, 1, UI.F_BOLD, 4)
		for q in drops: if seen(q[0].position): tx(c, at(q[0].position + Vector3(0, .5, 0)), q[1], 16, UI.ACID, 1)
	if g.has("scope") and aim > .85 and me.dead <= 0.0: # down the scope
		var R0 := size.y * .43; c.draw_arc(mid, R0 + size.x, 0, TAU, 80, Color.BLACK, size.x * 2.0); c.draw_arc(mid, R0, 0, TAU, 80, Color(.1, .1, .12), 8 * k, true); c.draw_line(mid - Vector2(R0, 0), mid + Vector2(R0, 0), Color(0, 0, 0, .8), 1.6 * k); c.draw_line(mid - Vector2(0, R0), mid + Vector2(0, R0), Color(0, 0, 0, .8), 1.6 * k); c.draw_circle(mid, 2.4 * k, UI.CORAL)
	elif me.dead <= 0.0 and me.down <= 0.0: # crosshair, or the dot in the sight
		var hot: bool = made.get("ov") != null; var cc := UI.CORAL if hot else Color(1, 1, 1, .9)
		if aim > .8: c.draw_circle(mid, 3.0 * k, Color("ff3a2a"), true, -1, true); c.draw_circle(mid, 6.0 * k, Color(1, .2, .1, .25), true, -1, true)
		else: var gap := (6.0 + float(g.hip) * 3.4 + me.v.length() * 1.4 + float(made.get("kb", 0.0)) * 6.0) * k * (1.0 - aim * .7); for q in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: c.draw_line(mid + q * gap, mid + q * (gap + 9 * k), Color(0, 0, 0, .5), 4.4 * k); c.draw_line(mid + q * gap, mid + q * (gap + 9 * k), cc, 2.2 * k)
	if hitm > 0.0: var hc := UI.CORAL if hitk else Color.WHITE; for q in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]: c.draw_line(mid + q * 8 * k, mid + q * (17 if hitk else 14) * k, hc, 2.6 * k, true)
	for q in hurt_from: var v: Vector3 = q[0] - me.p; var a := atan2(-v.x, -v.z) - me.yaw; var dr := Vector2(-sin(a), -cos(a)); var an := dr.angle(); c.draw_arc(mid, 96 * k, an - .28, an + .28, 14, Color(1, .2, .15, clampf(q[1], 0, 1) * .85), 9 * k, true)
	for i in pops.size(): var q: Array = pops[i]; var a := clampf((1.6 - q[2]) * 3.0, 0, 1); tx(c, mid + Vector2(74 * k, (44 + i * 24) * k), "%s  +%d" % [q[0], q[1]], 19, Color(UI.ACID if i == 0 else Color.WHITE, a), 0, UI.F_BOLD, 5)
	_radar(c, Vector2(L + 72 * k, 86 * k), 70 * k)
	var tl := Vector2(size.x * .5, 0); if mode == "dead": tx(c, tl + Vector2(0, 40 * k), "NIGHT %d" % wave if wave > 0 else "GET READY", 28, UI.CORAL, 1); tx(c, Vector2(L, 192 * k), "%d" % cash, 28, UI.ACID)
	elif mode == "gun": var ld := me; for u in all: if u.rung > ld.rung: ld = u
	if mode == "gun": var ld2: S = all.reduce(func(a, u): return u if u.rung > a.rung else a, me); tx(c, tl + Vector2(0, 38 * k), "GUN %d of 8" % (me.rung + 1), 26, UI.ACID, 1); tx(c, tl + Vector2(0, 60 * k), "%s leads on %d" % [ld2.name, ld2.rung + 1], 15, Color("d0d8e4"), 1, UI.F_BOLD)
	if mode in ["tdm", "dom"]:
		var s := maxi(0, int(limit - clock)); tx(c, tl + Vector2(0, 34 * k), "%d:%02d" % [s / 60, s % 60], 22, Color.WHITE, 1); for i in 2: var x := tl.x + (i * 2 - 1) * 112 * k; bar(c, Rect2(x - 62 * k, 20 * k, 124 * k, 20 * k), side[i] / float(goal_n), Color(tc[i], .75)); tx(c, Vector2(x, 37 * k), str(side[i]), 20, Color.WHITE, 1)
	var am := Vector2(size.x - UI.margin() * .6 - 20 * k, size.y - 18 * k); tx(c, am, "%s   %d / %s" % [g.n, me.mag, str(me.spare) if mode != "gun" else "-"], 24, UI.CORAL if me.mag <= int(g.mag) * .25 else Color.WHITE, 2)
	var hx := size.x * .5 - 130 * k; bar(c, Rect2(hx, size.y - 30 * k, 260 * k, 10 * k), me.hp / me.mhp, Color("8ce86a") if me.hp > me.mhp * .5 else (Color("ffd34d") if me.hp > me.mhp * .25 else UI.CORAL)); if radar > 0.0: tx(c, Vector2(L, 176 * k), "SPOTTER %d" % int(radar), 14, Color("7fd1ff"), 0, UI.F_BOLD)
	if me.dead > 0.0 and mode != "dead": tx(c, mid + Vector2(0, -40 * k), "Killed by " + die_by, 26, UI.CORAL, 1); tx(c, mid + Vector2(0, -8 * k), "Back in %d" % int(ceilf(me.dead)), 20, Color.WHITE, 1, UI.F_BOLD)
	if me.dead > 0.0 and mode in ["tdm", "dom"]: # change your mind about what to bring
		var nx := int(made.get("next", ci)); var cw := minf(168 * k, (size.x - 60 * k) / 5.0); for i in 5: var q: Dictionary = kits()[i]; ib(c, Rect2(mid.x - cw * 2.5 + i * cw, mid.y + 22 * k, cw - 8 * k, 56 * k), q.n, func(): made.next = i; Au.play("tick"), Color("35506e") if nx == i else Color(.11, .15, .22, .9), HcData.G_[q.main].n, nx == i, 19)
	if me.dead > 0.0 and mode != "dead": pass
	elif me.dead > 0.0: tx(c, mid, "Back in the morning", 26, UI.CORAL, 1)
	elif me.down > 0.0: tx(c, mid + Vector2(0, -30 * k), "DOWN", 40, UI.CORAL, 1); bar(c, Rect2(mid.x - 90 * k, mid.y, 180 * k, 10 * k), me.help / 3.0 if me.help > 0.0 else me.down / 24.0, UI.ACID if me.help > 0.0 else UI.CORAL); tx(c, mid + Vector2(0, 34 * k), "Somebody's coming" if me.help <= 0.0 else "Being helped up", 17, Color.WHITE, 1, UI.F_BOLD)
func _radar(c: Control, o0: Vector2, r: float) -> void:
	c.draw_circle(o0, r, Color(.04, .07, .11, .66), true, -1, true); var s := r / 21.0; var f := func(p: Vector3) -> Vector2: return Vector2(p.x - me.p.x, p.z - me.p.z).rotated(me.yaw) * s
	for i in map.lo.size():
		if map.hi[i].y < 1.0 or map.lo[i].y > 1.4: continue
		var a := map.lo[i]; var b_ := map.hi[i]; if minf(absf((a.x + b_.x) * .5 - me.p.x), 99) - (b_.x - a.x) * .5 > 20.0 or absf((a.z + b_.z) * .5 - me.p.z) - (b_.z - a.z) * .5 > 20.0: continue
		var q := PackedVector2Array(); for v in [Vector3(a.x, 0, a.z), Vector3(b_.x, 0, a.z), Vector3(b_.x, 0, b_.z), Vector3(a.x, 0, b_.z)]: q.append(f.call(v))
		var cl := Geometry2D.intersect_polygons(q, _ring(r)); for z in cl: var pz := PackedVector2Array(); for v in z: pz.append(v + o0)
		if cl.size() > 0 and cl[0].size() > 2: var pz := PackedVector2Array(); for v in cl[0]: pz.append(v + o0)
		var pz2 := PackedVector2Array(); if cl.size() > 0 and cl[0].size() > 2: for v in cl[0]: if pz2.is_empty() or pz2[-1].distance_to(v + o0) > .6: pz2.append(v + o0)
		if cl.size() > 0 and cl[0].size() > 2 and pz2.size() > 2 and not Geometry2D.triangulate_polygon(pz2).is_empty(): c.draw_colored_polygon(pz2, Color(.55, .64, .76, .55))
	if mode == "dom": for i in 3: var v: Vector2 = f.call(map.points[i]); v = v.limit_length(r - 8); tx(c, o0 + v + Vector2(0, 5), "ABC"[i], 13, Color.WHITE if own[i] < 0 else tc[own[i]], 1)
	for u in all:
		if u.dead > 0.0 or u == me: continue
		if u.team != me.team and not (radar > 0.0 or u.shown > 0.0 or u.zed): continue
		var v: Vector2 = f.call(u.p); if v.length() > r - 4: if u.zed: continue
		v = v.limit_length(r - 5); c.draw_circle(o0 + v, 4.2 * K(), tc[0] if u.team == me.team else Color("ff4a3a"), true, -1, true)
	var k := K(); c.draw_colored_polygon(PackedVector2Array([o0 + Vector2(0, -8) * k, o0 + Vector2(6, 7) * k, o0 + Vector2(-6, 7) * k]), UI.ACID); c.draw_arc(o0, r, 0, TAU, 48, Color(1, 1, 1, .35), 2.0, true)
var _rg := PackedVector2Array()
func _ring(r: float) -> PackedVector2Array:
	if _rg.is_empty(): for i in 24: _rg.append(Vector2.from_angle(i * TAU / 24.0) * r)
	return _rg
func _full(c: Control) -> void:
	var k := K(); c.draw_rect(Rect2(Vector2.ZERO, size), Color(.03, .05, .09, .78)); var m := size.x * .5; var ttl := ("VICTORY" if won else ("DRAW" if side[0] == side[1] and mode != "gun" else "DEFEAT")) if mode != "dead" else "%d NIGHT%s" % [maxi(0, wave - 1), "" if wave == 2 else "S"]; tx(c, Vector2(m, 74 * k), ttl, 56, UI.ACID if won else UI.CORAL, 1)
	if mode in ["tdm", "dom"]: tx(c, Vector2(m, 104 * k), "%d  to  %d" % [side[0], side[1]], 24, Color.WHITE, 1)
	var l := all.filter(func(u): return not u.zed); l.sort_custom(func(a, b_): return (a.team < b_.team) if a.team != b_.team and mode != "gun" else a.score > b_.score); var w := minf(720 * k, size.x * .8); var x := m - w * .5; var rh := minf(33 * k, (size.y - 290 * k) / (l.size() + 1)); var y := 134 * k
	for q in [["PLAYER", .03], ["KILLS", .55], ["DEATHS", .69], ["ASSISTS", .83], ["SCORE", .97]]: tx(c, Vector2(x + w * q[1], y), q[0], 13, Color("8fa3bf"), 0 if q[1] < .1 else 2, UI.F_BOLD, 0)
	for i in l.size(): var u: S = l[i]; var r := Rect2(x, y + 8 * k + i * rh, w, rh - 3 * k); c.draw_rect(r, Color("2f5f94") if u == me else (Color("1c2f47") if u.team == me.team or mode == "gun" else Color("472026"))); var ty := r.end.y - rh * .28; tx(c, Vector2(x + w * .03, ty), u.name, 17, UI.ACID if made.best == u else Color.WHITE, 0, UI.F_BOLD, 0); for q in [[u.k, .55], [u.d, .69], [u.a, .83], [u.score, .97]]: tx(c, Vector2(x + w * q[1], ty), str(q[0]), 17, Color.WHITE, 2, UI.F_BOLD, 0)
	var rr := rec(); var by := size.y - 118 * k; tx(c, Vector2(x, by), "Level %d" % rr.lv + ("   NEW LEVEL" if rr.lv > made.lv0 else ""), 20, UI.ACID if rr.lv > made.lv0 else Color.WHITE); tx(c, Vector2(x + w, by), "+%d XP" % made.xp, 20, Color("ff8a5a"), 2); bar(c, Rect2(x, by + 10 * k, w, 8 * k), rr.xp / float(HcData.need(rr.lv)) * clampf(end_t, 0, 1), Color("ff8a5a"))
	var op := []; for q in HcData.G_: if HcData.G_[q].lv > made.lv0 and HcData.G_[q].lv <= rr.lv: op.append(HcData.G_[q].n)
	for q in HcData.PERK: if HcData.PERK[q][2] > made.lv0 and HcData.PERK[q][2] <= rr.lv: op.append(HcData.PERK[q][0].capitalize())
	if not op.is_empty(): tx(c, Vector2(x, by + 40 * k), "Unlocked: " + ", ".join(op), 16, UI.ACID, 0, UI.F_BOLD)
	ib(c, Rect2(m + w * .5 - 220 * k, size.y - 66 * k, 220 * k, 50 * k), "DONE", _out, Color("d9691f"), "", false, 24)
