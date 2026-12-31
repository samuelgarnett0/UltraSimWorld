shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
#include "bedsoft.gdshaderinc"
uniform float width = 0.0045;
uniform vec4 ink : source_color = vec4(0.03, 0.03, 0.09, 1.0);
void vertex() {
	vec3 v_ = VERTEX; vec3 n_ = NORMAL; soften(v_, n_); VERTEX = v_; NORMAL = n_;
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	float d = clamp(-v.z, 1.0, 14.0);
	VERTEX += NORMAL * width * (0.55 + d * 0.16) * (1.0 - UV2.y);
}
void fragment() { ALBEDO = mix(ink.rgb, COLOR.rgb * 0.18, 0.45); }
