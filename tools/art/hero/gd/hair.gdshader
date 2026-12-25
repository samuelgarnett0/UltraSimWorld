shader_type spatial;
render_mode cull_disabled, ambient_light_disabled;
stencil_mode write, compare_always, 0;
uniform vec4 base : source_color; uniform vec4 shade : source_color; uniform vec4 lite : source_color; uniform vec4 sheen : source_color = vec4(0.30, 0.36, 0.52, 1.0);
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform float use_tex = 0.0;
varying vec4 vc;
void vertex() { vc = CUSTOM0; }
void fragment() { ALBEDO = use_tex > 0.5 ? texture(tex, UV).rgb * (0.94 + 0.12 * vc.g) : base.rgb * (0.90 + 0.20 * vc.g); ROUGHNESS = 1.0; SPECULAR = 0.0; }
void light() {
	float nl = dot(NORMAL, LIGHT) + (vc.r - 1.0) * 0.75;
	float l = smoothstep(-0.06, -0.01, nl);
	vec3 c = mix(ALBEDO * shade.rgb, ALBEDO, l);
	if (use_tex < 0.5) c *= mix(vec3(1.0), vec3(0.42, 0.42, 0.52), smoothstep(0.74, 0.92, abs(UV.x)) * step(0.02, vc.b));
	vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	float h = dot(NORMAL, normalize(VIEW + up * 0.85 + LIGHT * 0.35)) + (vc.g - 0.5) * 0.055 - abs(UV.x) * 0.045;
	float band = smoothstep(0.955, 0.962, h) * step(0.18, UV.y) * step(UV.y, 0.80);
	c = mix(c, sheen.rgb, band * (use_tex > 0.5 ? 0.0 : 0.75) * (0.35 + 0.65 * l));
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 bk = normalize((VIEW_MATRIX * vec4(-0.75, 0.35, 0.62, 0.0)).xyz);
	c += lite.rgb * smoothstep(0.60, 0.66, 1.0 - nv) * smoothstep(0.15, 0.3, dot(NORMAL, bk)) * 0.5 * smoothstep(0.62, 0.9, vc.r);
	DIFFUSE_LIGHT += c / max(ALBEDO, vec3(0.001));
}
