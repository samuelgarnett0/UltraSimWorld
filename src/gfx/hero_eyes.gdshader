shader_type spatial;
// Eyes, lashes, brows and mouth: crisp drawn layers that show through the fringe a little.
render_mode cull_disabled, specular_disabled, shadows_disabled;
stencil_mode write, compare_always, 3; // no pen lines over the eyes: they are drawn already
#include "res://src/gfx/people.gdshaderinc"
#include "res://src/gfx/second_face.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 gaze = vec2(0.0);
uniform vec3 fwd = vec3(0.0, 0.0, -1.0); // which way the face points, and its up, so the mouth can follow the lips
uniform vec3 upw = vec3(0.0, 1.0, 0.0);
uniform float second = 0.0;
uniform vec4 flash : source_color = vec4(0.0);
varying flat float part; // 0 white 2 iris 3 lash 4 brow, and the mouth (tools/art/hero/mouth.py): 5 hollow 6 teeth 7 tongue 8 lip line 9 line between clenched teeth
void vertex() {
	part = CUSTOM0.x; vec3 eye = (inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	if (part == 2.0) VERTEX.xy += gaze * vec2(0.006, 0.004);
	if (part > 4.5) { // hung from the lips
		vec3 f = normalize((inverse(MODEL_MATRIX) * vec4(fwd, 0.0)).xyz), u = normalize((inverse(MODEL_MATRIX) * vec4(upw, 0.0)).xyz); vec2 a = second_face(CUSTOM0.yz) * second; VERTEX += f * a.x + u * a.y;
		if (part > 7.5) VERTEX += u * CUSTOM0.w * clamp(length(eye - VERTEX) / PROJECTION_MATRIX[1][1] / VIEWPORT_SIZE.y * 1.1 - 0.00035, 0.0, 0.0022); // a line is never thinner than about a dot of the picture
	}
	VERTEX += normalize(eye - VERTEX) * (part == 2.0 ? 0.0008 : (part == 3.0 ? 0.0016 : (part == 4.0 ? 0.0022 : 0.0)));
}
void fragment() {
	vec4 t = vec4(1.0);
	if (part > 7.5) t.rgb = part > 8.5 ? vec3(0.42, 0.32, 0.36) : vec3(0.075, 0.026, 0.018);
	else if (part > 6.5) t.rgb = vec3(0.66, 0.175, 0.168);
	else if (part > 5.5) { float e = fwidth(UV.y) + 0.002; t.rgb = mix(vec3(0.90, 0.92, 0.96), vec3(0.60, 0.60, 0.72), smoothstep(0.30 + e, 0.30 - e, UV.y)); } // the top lip's shade across the teeth
	else if (part > 4.5) t.rgb = mix(vec3(0.045, 0.008, 0.014), vec3(0.115, 0.018, 0.026), smoothstep(0.25, 0.85, UV.y));
	else { t = texture(tex, UV); if (t.a < 0.42) discard; }
	ALBEDO = t.rgb * (part == 2.0 ? mix(vec3(1.00, 0.90, 0.88), vec3(1.0), second) : vec3(part == 0.0 ? 1.16 : 0.94)); ROUGHNESS = 1.0; NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 0.3, 0.0, 0.0)).xyz + VIEW);
	EMISSION = mix(part == 2.0 ? t.rgb * mix(0.06, 0.45, night) : vec3(0.0), flash.rgb, flash.a);
}
void light() { DIFFUSE_LIGHT += LIGHT_COLOR / PI * (LIGHT_IS_DIRECTIONAL ? 0.86 * SUN_SHARE : ATTENUATION * 0.7) * (1.0 - flash.a); }
