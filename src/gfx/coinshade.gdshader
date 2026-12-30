shader_type spatial;
// The dark a coin leaves on whatever it is lying on.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
void fragment() { float r = length(UV - 0.5) * 2.0; ALBEDO = vec3(0.02, 0.015, 0.05); ALPHA = 0.62 * (1.0 - smoothstep(0.62, 1.0, r)); }
