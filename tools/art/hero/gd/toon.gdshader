shader_type spatial;
render_mode cull_disabled, ambient_light_disabled;
uniform vec4 base : source_color = vec4(1.0);
uniform vec4 shade : source_color = vec4(0.5);
uniform vec4 lite : source_color = vec4(0.0);
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float use_tex = 0.0;
uniform float soft = 0.05;
uniform float edge = 0.10;
uniform float rim = 0.35;
uniform float gloss = 0.0;
uniform vec4 gloss_col : source_color = vec4(1.0);
uniform float half = 0.0; // printed dots where light turns to shade
uniform float kind = 0.0; // 0 cloth, 1 skin, 2 hair, 3 flat
varying vec4 vc; varying vec3 opos;
void vertex() { vc = CUSTOM0; opos = VERTEX; }
void fragment() {
	vec3 b = base.rgb;
	if (use_tex > 0.5) { vec4 t = texture(tex, UV); b *= t.rgb; if (t.a < 0.5) discard; }
	ALBEDO = b; ROUGHNESS = 1.0; SPECULAR = 0.0;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	if (kind > 2.5) { ALBEDO = vec3(0.0); EMISSION = b; }
}
void light() {
	float nl = dot(NORMAL, LIGHT) + (vc.r - 1.0) * 0.6;
	float a = ATTENUATION;
	if (kind < 2.5) {
		float l = smoothstep(edge - soft, edge + soft, nl) * smoothstep(0.35, 0.65, a);
		if (half > 0.5) { vec2 q = mat2(vec2(0.707, 0.707), vec2(-0.707, 0.707)) * FRAGCOORD.xy / 7.0; float dots = length(fract(q) - 0.5); float tone = smoothstep(edge + 0.30, edge, nl) * smoothstep(0.35, 0.65, a); l = min(l, mix(1.0, 0.35, step(dots, tone * 0.42) * step(0.08, tone))); }
		vec3 c = mix(ALBEDO * shade.rgb, ALBEDO, l);
		float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
		vec3 up = normalize((VIEW_MATRIX * vec4(-0.75, 0.25, 0.62, 0.0)).xyz); // back light
		float r = smoothstep(0.62, 0.70, 1.0 - nv) * smoothstep(0.15, 0.30, dot(NORMAL, up));
		c += lite.rgb * r * rim;
		if (gloss > 0.0) { float h = dot(NORMAL, normalize(LIGHT + VIEW)); c += gloss_col.rgb * smoothstep(1.0 - gloss, 1.0 - gloss + 0.02, h) * l; }
		DIFFUSE_LIGHT += c / max(ALBEDO, vec3(0.001)) ;
	}
}
