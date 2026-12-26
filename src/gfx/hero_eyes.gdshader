shader_type spatial;
// Eyes, lashes, brows and mouth: crisp drawn layers that show through the fringe a little.
render_mode cull_disabled, specular_disabled, shadows_disabled;
#include "res://src/gfx/people.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 gaze = vec2(0.0);
uniform vec4 flash : source_color = vec4(0.0);
varying flat float part; // 0 white 1 mouth 2 iris 3 lash 4 brow
void vertex() {
	part = CUSTOM0.x; vec3 eye = (inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	if (part == 2.0) VERTEX.xy += gaze * vec2(0.006, 0.004);
	VERTEX += normalize(eye - VERTEX) * (part == 2.0 ? 0.0008 : (part == 3.0 ? 0.0016 : (part == 4.0 ? 0.0022 : 0.0)));
}
void fragment() {
	vec4 t = texture(tex, UV); if (t.a < 0.42) discard;
	ALBEDO = t.rgb * (part == 2.0 ? vec3(1.00, 0.90, 0.88) : vec3(part == 0.0 ? 1.16 : 0.94)); ROUGHNESS = 1.0; NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 0.3, 0.0, 0.0)).xyz + VIEW);
	EMISSION = mix(part == 2.0 ? t.rgb * mix(0.06, 0.45, night) : vec3(0.0), flash.rgb, flash.a);
}
void light() { DIFFUSE_LIGHT += LIGHT_COLOR / PI * (LIGHT_IS_DIRECTIONAL ? 0.86 * SUN_SHARE : ATTENUATION * 0.7) * (1.0 - flash.a); }
