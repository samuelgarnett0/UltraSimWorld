shader_type spatial;
// A hood: the coat's own cloth outside, dark lining inside.
render_mode cull_disabled, specular_disabled;
#include "res://src/gfx/people.gdshaderinc"
uniform vec4 base : source_color = vec4(0.2, 0.25, 0.35, 1.0);
uniform vec3 sh3 = vec3(0.0);
void fragment() {
	vec3 n = NORMAL; vec3 wn = (INV_VIEW_MATRIX * vec4(n, 0.0)).xyz, vw = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz, K = key_dir(vw);
	float nv = clamp(dot(n, VIEW), 0.0, 1.0); bool lining = !FRONT_FACING; vec3 c = base.rgb * COLOR.rgb;
	if (lining) ALBEDO = base.rgb * vec3(0.30, 0.31, 0.40);
	else { ALBEDO = cloth_tone(c, form(dot(wn, K) * 0.5 + 0.5, 0.5, 0.35)); EMISSION = rim(c, wn, K, nv, 1.0) * 0.4 * mix(1.0, 0.35, night); }
	ROUGHNESS = 1.0; AO = 1.0; AO_LIGHT_AFFECT = 0.0;
}
void light() {
	float at = LIGHT_IS_DIRECTIONAL ? (1.0 - sh3.z) * mix(0.72, 1.0, smoothstep(-0.55, 0.35, dot(NORMAL, LIGHT))) : ATTENUATION * smoothstep(-0.30, 0.55, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * at * (LIGHT_IS_DIRECTIONAL ? SUN_SHARE : 1.0);
}
