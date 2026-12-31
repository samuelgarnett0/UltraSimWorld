class_name DayNight
extends Node3D
## Sun, sky, ambient light, rain. Keyframed palettes give each hour its own poster-like mood.

var sun: DirectionalLight3D
var we: WorldEnvironment
var env: Environment
var sm: ShaderMaterial
var omnis := []
var rain: GPUParticles3D; var roofs: GPUParticlesCollisionHeightField3D # what is overhead, looked at again every few steps, so nothing falls through a porch
var ink: MeshInstance3D # pen lines, drawn over the picture
var wet := 0.0
var rainy := 0.0
var indoor := false
var town: Town

const K := [ # hour, top, mid, low, sun colour, sun energy, ambient, amb energy, night
	[0.0, "0a1430", "13264c", "23486c", "a4c0f0", .34, "3f5a88", 1.05, 1.0],
	[5.0, "14264a", "2b466f", "5f7f9c", "a4c0f0", .32, "4a6690", 1.05, 1.0],
	[6.6, "7ba3c4", "c9d3d8", "f3dcc4", "ffd9b0", .40, "c4c4cc", 1.0, .30],
	[8.5, "b4d3e2", "d2e4eb", "eef4f6", "fff0da", .42, "d4d4d8", 1.0, 0.0],
	[13.0, "aed0e2", "d0e4ec", "eff5f7", "fff8ec", .46, "d8d9dc", 1.0, 0.0],
	[17.8, "bcd7e3", "d4e6ec", "eef4f5", "fff1dc", .43, "d8d5d3", 1.0, 0.0],
	[19.3, "7f9dc0", "d2c5c6", "f5d2ac", "ffbe80", .50, "b4aeba", 1.02, .22],
	[20.3, "2b4775", "6d7fa0", "d09a90", "c4a8c8", .34, "7484ae", 1.05, .72],
	[21.4, "0a1430", "13264c", "23486c", "a4c0f0", .34, "3f5a88", 1.05, 1.0],
	[24.0, "0a1430", "13264c", "23486c", "a4c0f0", .34, "3f5a88", 1.05, 1.0]]

func _ready() -> void:
	sun = DirectionalLight3D.new(); add_child(sun)
	sun.shadow_enabled = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 85.0; sun.directional_shadow_split_1 = .22; sun.shadow_bias = .06; sun.shadow_normal_bias = 1.6; sun.light_angular_distance = 0.0; sun.shadow_blur = 1.6
	we = WorldEnvironment.new(); env = Environment.new(); we.environment = env; add_child(we)
	sm = ShaderMaterial.new(); sm.shader = Mats.shader("sky"); sm.set_shader_parameter("noise", load("res://assets/town/cloud.png"))
	var s := Sky.new(); s.sky_material = sm; s.radiance_size = Sky.RADIANCE_SIZE_32; s.process_mode = Sky.PROCESS_MODE_REALTIME if false else Sky.PROCESS_MODE_INCREMENTAL
	env.background_mode = Environment.BG_SKY; env.sky = s
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.glow_enabled = true; env.glow_intensity = .55; env.glow_strength = .9; env.glow_bloom = .02; env.glow_hdr_threshold = 1.0; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_depth_begin = 18.0; env.fog_depth_end = 520.0; env.fog_depth_curve = .85; env.fog_density = .88; env.fog_sky_affect = 0.0; env.fog_sun_scatter = 0.0
	env.adjustment_enabled = false
	for i in 4:
		var o := OmniLight3D.new(); o.omni_range = 9.0; o.light_color = Color("ffa050"); o.light_energy = 0.0; o.shadow_enabled = false; add_child(o); omnis.append(o)
	rain = GPUParticles3D.new(); rain.amount = 900; rain.lifetime = .7; rain.visibility_aabb = AABB(Vector3(-15, -12, -15), Vector3(30, 24, 30)); rain.local_coords = false
	var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = Vector3(13, .5, 13); pm.direction = Vector3(.12, -1, 0); pm.spread = 1.0; pm.initial_velocity_min = 17; pm.initial_velocity_max = 21; pm.gravity = Vector3.ZERO
	rain.process_material = pm
	var q := QuadMesh.new(); q.size = Vector2(.018, .85); var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color(.8, .9, 1, .42); mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y; q.material = mt
	ink = MeshInstance3D.new(); ink.mesh = QuadMesh.new(); var im := ShaderMaterial.new(); im.shader = Mats.shader("ink"); im.render_priority = 100; var ih := ShaderMaterial.new(); ih.shader = Mats.shader("ink_hair"); ih.render_priority = 100; im.next_pass = ih; var ik := ShaderMaterial.new(); ik.shader = Mats.shader("ink_skin"); ik.render_priority = 100; ih.next_pass = ik; ink.material_override = im; ink.extra_cull_margin = 16000.0; ink.layers = 1 << 19; ink.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(ink)
	rain.draw_pass_1 = q; rain.emitting = false; rain.fixed_fps = 30; rain.collision_base_size = .02; pm.collision_mode = ParticleProcessMaterial.COLLISION_HIDE_ON_CONTACT; roofs = GPUParticlesCollisionHeightField3D.new(); roofs.size = Vector3(36, 40, 36); roofs.resolution = GPUParticlesCollisionHeightField3D.RESOLUTION_256; roofs.update_mode = GPUParticlesCollisionHeightField3D.UPDATE_MODE_WHEN_MOVED; roofs.heightfield_mask = 1; roofs.visible = false; add_child(roofs); rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(rain)

## The colour grade (tools/art/grade.py): day, dusk, night, rain and indoors, mixed on another thread whenever the mix has moved on.
const CUBE := 17
static var _looks: PackedByteArray
var _lut: ImageTexture3D; var _mix := []; var _job := -1; var _made: PackedByteArray
func _grade(hour: float, night: float) -> void:
	if _job >= 0:
		if not WorkerThreadPool.is_task_completed(_job): return
		WorkerThreadPool.wait_for_task_completion(_job); _job = -1; _lay()
	var dusk := maxf(smoothstep(16.6, 18.6, hour) * (1.0 - smoothstep(20.4, 21.4, hour)), smoothstep(5.2, 6.0, hour) * (1.0 - smoothstep(6.8, 8.2, hour))); var g := rainy * (1.0 - night * .6)
	var m := [0.0, 0.0, 0.0, 0.0, 1.0] if indoor else [(1.0 - dusk) * (1.0 - night) * (1.0 - g), dusk * (1.0 - night) * (1.0 - g), night * (1.0 - g), g, 0.0]
	if not _mix.is_empty(): var d := 0.0; for i in 5: d = maxf(d, absf(float(m[i]) - float(_mix[i]))); if d < .04: return
	var first: bool = _mix.is_empty() or (_mix[4] != m[4]); _mix = m; if _looks.is_empty(): _looks = FileAccess.get_file_as_bytes("res://assets/town/grade.bin")
	if first: _blend(m); _lay()
	else: _job = WorkerThreadPool.add_task(_blend.bind(m))
func _blend(m: Array) -> void:
	var n := CUBE * CUBE * CUBE * 3; var use := []; for i in 5: if m[i] > .01: use.append(i)
	if use.size() == 1: _made = _looks.slice(use[0] * n, (use[0] + 1) * n); return
	var o := PackedByteArray(); o.resize(n); var sum := 0.0; for i in use: sum += m[i]
	for k in n:
		var v := 0.0
		for i: int in use: v += _looks[i * n + k] * m[i]
		o[k] = roundi(v / sum)
	_made = o
func _lay() -> void:
	var l: Array[Image] = []; var n := CUBE * CUBE * 3; for i in CUBE: l.append(Image.create_from_data(CUBE, CUBE, false, Image.FORMAT_RGB8, _made.slice(i * n, (i + 1) * n)))
	if _lut == null: _lut = ImageTexture3D.new(); _lut.create(Image.FORMAT_RGB8, CUBE, CUBE, CUBE, false, l); env.adjustment_enabled = true; env.adjustment_color_correction = _lut
	else: _lut.update(l)
func _exit_tree() -> void: if _job >= 0: WorkerThreadPool.wait_for_task_completion(_job); _job = -1

## Every frame: only what has to follow him or move with the wind. The light itself is worked out a few times a second, the sky every couple of seconds.
var _next := 0.0
var _sky := 0.0
var _hour := -99.0
var _rain := -1.0
func follow(dt: float, hour: float, focus: Vector3) -> void:
	_blow = fmod(_blow + dt, 40000.0); RenderingServer.global_shader_parameter_set("drift", _blow); _next -= dt; _sky -= dt
	if _next <= 0.0 or absf(hour - _hour) > .05: _next = .2; apply(hour, focus, _sky <= 0.0 or absf(hour - _hour) > .05 or absf(rainy - _rain) > .03)
	rain.global_position = focus + Vector3(0, 9, 0)
var _blow := randf() * 900.0
func apply(hour: float, focus: Vector3, full := true) -> void:
	var i := 0
	while i < K.size() - 2 and hour >= K[i + 1][0]: i += 1
	var a: Array = K[i]; var b: Array = K[i + 1]; var t := clampf((hour - a[0]) / maxf(.01, b[0] - a[0]), 0, 1)
	var mx := func(n: int) -> Color: return Color(a[n]).lerp(Color(b[n]), t)
	var night: float = lerpf(a[8], b[8], t); var g := rainy
	var grey := Color("8a94a8").lerp(Color("1a1d3c"), night)
	if full:
		_sky = 2.0; _hour = hour; _rain = rainy
		sm.set_shader_parameter("top", mx.call(1).lerp(grey, g * .7)); sm.set_shader_parameter("mid", mx.call(2).lerp(grey.lightened(.15), g * .75)); sm.set_shader_parameter("low", mx.call(3).lerp(grey.lightened(.3), g * .7))
		var cl: Color = mx.call(3).lerp(Color.WHITE, .55 * (1.0 - night)); if night > .6: cl = mx.call(2).lightened(.18)
		sm.set_shader_parameter("cloud", cl.lerp(grey.lightened(.2), g * .8)); sm.set_shader_parameter("cloud_sh", mx.call(2).lerp(mx.call(1), .35).lerp(grey.darkened(.15), g * .7))
		sm.set_shader_parameter("cover", lerpf(.55, 1.0, g)); sm.set_shader_parameter("stars", smoothstep(.6, 1.0, night) * (1.0 - g)); sm.set_shader_parameter("moon", smoothstep(.7, 1.0, night) * (1.0 - g)); sm.set_shader_parameter("sun_col", mx.call(4) * (1.0 - g))
	var day_t := clampf((hour - 5.6) / 14.8, 0, 1); var az := lerpf(-1.15, -.62, day_t) # the light always comes over the bay, so the high street keeps its long soft shadows
	var el := sin(day_t * PI) * .85 + .16
	var dir := Vector3(-sin(az), 0, .72).normalized() * cos(el) + Vector3(0, sin(el), 0)
	if night > .7: dir = Vector3(.55, .62, .35).normalized()
	if full: sm.set_shader_parameter("sun", dir if night <= .7 else Vector3(0, -1, 0))
	sun.look_at_from_position(focus + dir * 40.0, focus, Vector3.UP)
	sun.light_color = mx.call(4).lerp(Color("c8d0e8"), g * .8); sun.light_energy = lerpf(a[5], b[5], t) * lerpf(1.0, .45, g)
	env.ambient_light_color = mx.call(6).lerp(Color("8a94b8"), g * .4 * (1.0 - night)); env.ambient_light_energy = lerpf(a[7], b[7], t) * lerpf(1.0, 1.15, g)
	env.fog_light_color = mx.call(3).lerp(mx.call(2), .45).lerp(grey, g * .8); env.fog_depth_begin = lerpf(lerpf(28, 40, night), 8, g); env.fog_depth_end = lerpf(lerpf(lerpf(520, 1100, smoothstep(-420.0, -640.0, focus.z)), 800, night), 220, g); Downs.air(env.fog_light_color, lerpf(.52, .95, g))
	if indoor:
		var dk := smoothstep(.3, .9, night); sun.light_energy = lerpf(.95, .22, dk); sun.light_color = Color("fff0d8").lerp(Color("9fb8e0"), dk); sun.look_at_from_position(focus + Vector3(-6.0, 10, 1.6), focus, Vector3.UP); env.ambient_light_color = Color("b9c6d2").lerp(Color("6f7fa6"), dk); env.ambient_light_energy = lerpf(.92, .74, dk); night = 0.0
		env.background_mode = Environment.BG_COLOR; env.background_color = Color("0b1029"); env.fog_enabled = false
	else: env.background_mode = Environment.BG_SKY; env.fog_enabled = true
	RenderingServer.global_shader_parameter_set("sunward", sun.global_basis.z); _grade(hour, lerpf(a[8], b[8], t))
	env.glow_enabled = G.settings.quality > 0 and (night > .05 or indoor) # nothing shines brightly enough by day to need it
	if full: var sm2 := Mats.named("sea"); sm2.set_shader_parameter("tint", mx.call(2).lerp(mx.call(3), .3) * .75); sm2.set_shader_parameter("tint_amt", smoothstep(.0, .35, night) * (1.0 - smoothstep(.7, 1.0, night)) * .6)
	RenderingServer.global_shader_parameter_set("night", night)
	RenderingServer.global_shader_parameter_set("wet", 0.0 if indoor else wet)
	rain.emitting = rainy > .35 and not indoor; rain.amount_ratio = lerpf(.16, 1.0, smoothstep(.45, 1.0, rainy)); roofs.visible = rain.emitting
	if rain.emitting: _roofs(focus)
	rain.global_position = focus + Vector3(0, 9, 0)
	_omnis(focus, night if not indoor else 0.0)

func _roofs(f: Vector3) -> void:
	var at := Vector3(snappedf(f.x, 5.0), snappedf(f.y, 4.0), snappedf(f.z, 5.0)); if at != roofs.global_position: roofs.global_position = at
func _omnis(p: Vector3, night: float) -> void:
	if not town: return
	if night < .2:
		for o in omnis: o.visible = false
		return
	var best := []
	for l in town.lamps:
		var d := l.distance_squared_to(p)
		if d < 1400.0: best.append([d, l])
	best.sort_custom(func(x, y): return x[0] < y[0])
	for i in 4:
		omnis[i].visible = i < best.size()
		if i < best.size(): omnis[i].position = best[i][1] - Vector3(0, .9, 0); omnis[i].light_energy = night * 1.5 * smoothstep(1400.0, 500.0, best[i][0])
