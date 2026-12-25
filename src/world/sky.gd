class_name DayNight
extends Node3D
## Sun, sky, ambient light, rain. Keyframed palettes give each hour its own poster-like mood.

var sun: DirectionalLight3D
var we: WorldEnvironment
var env: Environment
var sm: ShaderMaterial
var omnis := []
var rain: GPUParticles3D
var wet := 0.0
var rainy := 0.0
var indoor := false
var town: Town

const K := [ # hour, top, mid, low, sun colour, sun energy, ambient, amb energy, night
	[0.0, "0b0f35", "1c1d5c", "3a2a78", "8f9dff", .42, "3b3f9a", .62, 1.0],
	[5.0, "141a4a", "3b2f78", "a0508a", "8f9dff", .40, "4a479c", .62, 1.0],
	[6.6, "3c5fae", "f08a86", "ffd08a", "ffb27a", .95, "7a76c4", .70, .35],
	[8.5, "2f7fd0", "8fd0ea", "fff0cf", "fff0d6", 1.28, "8b93d8", .72, 0.0],
	[13.0, "1f74d2", "7cc8ee", "e9f6f4", "fffaf0", 1.36, "8f9be0", .74, 0.0],
	[16.2, "2f78c8", "a8d0e0", "ffe6b8", "ffe6bc", 1.25, "8b8ed2", .72, 0.0],
	[18.2, "3a3f9c", "ff6f7a", "ffb45a", "ff9a5a", 1.05, "7a68be", .70, .30],
	[19.6, "1b1c5a", "7a3a8c", "ff6a6f", "c58aff", .55, "54499f", .68, .85],
	[21.0, "0b0f35", "1c1d5c", "3a2a78", "8f9dff", .42, "3b3f9a", .62, 1.0],
	[24.0, "0b0f35", "1c1d5c", "3a2a78", "8f9dff", .42, "3b3f9a", .62, 1.0]]

func _ready() -> void:
	sun = DirectionalLight3D.new(); add_child(sun)
	sun.shadow_enabled = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 85.0; sun.directional_shadow_split_1 = .22; sun.shadow_bias = .06; sun.shadow_normal_bias = 1.6; sun.light_angular_distance = 0.0
	we = WorldEnvironment.new(); env = Environment.new(); we.environment = env; add_child(we)
	sm = ShaderMaterial.new(); sm.shader = Mats.shader("sky")
	var s := Sky.new(); s.sky_material = sm; s.radiance_size = Sky.RADIANCE_SIZE_32; s.process_mode = Sky.PROCESS_MODE_REALTIME if false else Sky.PROCESS_MODE_INCREMENTAL
	env.background_mode = Environment.BG_SKY; env.sky = s
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.glow_enabled = true; env.glow_intensity = .55; env.glow_strength = .9; env.glow_bloom = .02; env.glow_hdr_threshold = 1.0; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_depth_begin = 140.0; env.fog_depth_end = 1500.0; env.fog_density = .75; env.fog_sky_affect = 0.0; env.fog_sun_scatter = 0.0
	env.adjustment_enabled = true; env.adjustment_saturation = 1.12; env.adjustment_contrast = 1.04
	for i in 4:
		var o := OmniLight3D.new(); o.omni_range = 9.0; o.light_color = Color("ffa050"); o.light_energy = 0.0; o.shadow_enabled = false; add_child(o); omnis.append(o)
	rain = GPUParticles3D.new(); rain.amount = 700; rain.lifetime = .7; rain.visibility_aabb = AABB(Vector3(-15, -12, -15), Vector3(30, 24, 30)); rain.local_coords = false
	var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = Vector3(13, .5, 13); pm.direction = Vector3(.12, -1, 0); pm.spread = 1.0; pm.initial_velocity_min = 17; pm.initial_velocity_max = 21; pm.gravity = Vector3.ZERO
	rain.process_material = pm
	var q := QuadMesh.new(); q.size = Vector2(.018, .85); var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color(.8, .9, 1, .42); mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y; q.material = mt
	rain.draw_pass_1 = q; rain.emitting = false; rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(rain)

func apply(hour: float, focus: Vector3) -> void:
	var i := 0
	while i < K.size() - 2 and hour >= K[i + 1][0]: i += 1
	var a: Array = K[i]; var b: Array = K[i + 1]; var t := clampf((hour - a[0]) / maxf(.01, b[0] - a[0]), 0, 1)
	var mx := func(n: int) -> Color: return Color(a[n]).lerp(Color(b[n]), t)
	var night: float = lerpf(a[8], b[8], t); var g := rainy
	var grey := Color("8a94a8").lerp(Color("1a1d3c"), night)
	sm.set_shader_parameter("top", mx.call(1).lerp(grey, g * .7)); sm.set_shader_parameter("mid", mx.call(2).lerp(grey.lightened(.15), g * .75)); sm.set_shader_parameter("low", mx.call(3).lerp(grey.lightened(.3), g * .7))
	var cl: Color = mx.call(3).lerp(Color.WHITE, .55 * (1.0 - night)); if night > .6: cl = mx.call(2).lightened(.18)
	sm.set_shader_parameter("cloud", cl.lerp(grey.lightened(.2), g * .8)); sm.set_shader_parameter("cloud_sh", mx.call(2).lerp(Color("6a62b0"), .45).lerp(grey.darkened(.15), g * .7))
	sm.set_shader_parameter("cover", lerpf(.46, .95, g)); sm.set_shader_parameter("stars", smoothstep(.6, 1.0, night) * (1.0 - g)); sm.set_shader_parameter("moon", smoothstep(.7, 1.0, night) * (1.0 - g)); sm.set_shader_parameter("sun_col", mx.call(4) * (1.0 - g))
	var day_t := clampf((hour - 5.6) / 14.4, 0, 1); var az := lerpf(-1.25, 1.35, day_t); var el := sin(day_t * PI) * .85 + .16
	var dir := Vector3(-sin(az), 0, .55).normalized() * cos(el) + Vector3(0, sin(el), 0)
	if night > .7: dir = Vector3(.55, .62, .35).normalized()
	sm.set_shader_parameter("sun", dir if night <= .7 else Vector3(0, -1, 0))
	sun.look_at_from_position(focus + dir * 40.0, focus, Vector3.UP)
	sun.light_color = mx.call(4).lerp(Color("c8d0e8"), g * .8); sun.light_energy = lerpf(a[5], b[5], t) * lerpf(1.0, .45, g)
	env.ambient_light_color = mx.call(6).lerp(Color("8a94b8"), g * .4 * (1.0 - night)); env.ambient_light_energy = lerpf(a[7], b[7], t) * lerpf(1.0, 1.15, g)
	env.fog_light_color = mx.call(3).lerp(mx.call(2), .4).lerp(grey, g * .8); env.fog_depth_begin = lerpf(140, 40, g); env.fog_depth_end = lerpf(1500, 520, g)
	if indoor:
		sun.light_energy = .75; sun.light_color = Color("fff0d8"); sun.look_at_from_position(focus + Vector3(5, 12, 4), focus, Vector3.UP); env.ambient_light_color = Color("a09ad0"); env.ambient_light_energy = .85; night = 0.0
		env.background_mode = Environment.BG_COLOR; env.background_color = Color("0b1029"); env.fog_enabled = false
	else: env.background_mode = Environment.BG_SKY; env.fog_enabled = true
	var sm2 := Mats.named("sea"); sm2.set_shader_parameter("tint", mx.call(2).lerp(mx.call(3), .3) * .75); sm2.set_shader_parameter("tint_amt", smoothstep(.0, .35, night) * (1.0 - smoothstep(.7, 1.0, night)) * .6)
	RenderingServer.global_shader_parameter_set("night", night)
	RenderingServer.global_shader_parameter_set("wet", 0.0 if indoor else wet)
	rain.emitting = rainy > .35 and not indoor; rain.global_position = focus + Vector3(0, 9, 0)
	_omnis(focus, night if not indoor else 0.0)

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
