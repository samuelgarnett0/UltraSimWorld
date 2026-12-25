shader_type spatial;
// Ink line round characters: constant weight on screen up close, thinning far away.
render_mode cull_front, unshaded, shadows_disabled;
uniform float width = 1.0;
uniform vec4 ink : source_color = vec4(0.025, 0.02, 0.05, 1.0);
void vertex() {
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	float d = clamp(-v.z, 0.5, 12.0);
	VERTEX += NORMAL * width * 0.00085 * (1.3 + d * 0.8) * (1.0 - UV2.y);
	if (abs(floor(floor(UV2.x + 0.5) / 64.0) - 5.0) < 0.5) VERTEX += normalize(VERTEX - (inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xyz) * 0.012;
}
void fragment() { ALBEDO = ink.rgb; }
