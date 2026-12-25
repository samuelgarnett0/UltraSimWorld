shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
uniform float width = 1.0;
uniform vec4 ink : source_color = vec4(0.02, 0.02, 0.04, 1.0);
void vertex() { float d = -(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z; VERTEX += NORMAL * width * 0.00040 * clamp(d, 0.6, 6.0) * CUSTOM0.a; }
void fragment() { ALBEDO = ink.rgb; }
