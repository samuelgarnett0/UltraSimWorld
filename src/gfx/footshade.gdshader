shader_type spatial;
// The soft dark patch where somebody stands, so that feet sit on the ground and no bright ring shows round them
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled, fog_disabled;
void vertex() { vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); v.xyz *= 1.0 - 0.012; POSITION = PROJECTION_MATRIX * v; } // a touch nearer the eye: clear of cobbles, kerbs and slopes
void fragment() { float d = length(UV - 0.5) * 2.0; float s = 1.0 - smoothstep(0.15, 1.0, d); ALBEDO = vec3(0.030, 0.024, 0.060); ALPHA = s * 0.46; }
