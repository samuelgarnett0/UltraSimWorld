shader_type spatial;
// Soft contact shade drawn over the ground. UV2.x 0 = strip fading along UV.y, 1 = round blob.
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled, fog_disabled;
varying flat float k;
void vertex() { k = UV2.x; vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); v.xyz *= 1.0 - 0.0014; POSITION = PROJECTION_MATRIX * v; } // always clear of the ground it lies on
void fragment() { float d = k > 0.5 ? length(UV - 0.5) * 2.0 : UV.y; float s = 1.0 - smoothstep(0.10, 1.0, d); ALBEDO = vec3(0.030, 0.020, 0.075); ALPHA = s * COLOR.r * 0.55; }
