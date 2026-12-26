shader_type spatial;
// Shop glass: a cool film with soft painted streaks of sky over the real room behind it.
render_mode blend_mix, cull_back, depth_draw_never, shadows_disabled, unshaded;
global uniform float night;
varying float id;
varying vec3 wn;
void vertex() { id = CUSTOM0.r; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec3 dir = (INV_VIEW_MATRIX * vec4(-VIEW, 0.0)).xyz; float side = dot(dir, vec3(wn.z, 0.0, -wn.x)); float fr = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	float s = (UV.x * 0.80 + UV.y * 0.55 + side * 1.1 + id * 3.0) * 0.55; float f = fract(s); float b = smoothstep(0.30, 0.36, f) * smoothstep(0.66, 0.58, f) + 0.7 * smoothstep(0.74, 0.77, f) * smoothstep(0.86, 0.83, f);
	float day = 1.0 - night; ALBEDO = mix(vec3(0.36, 0.47, 0.53), vec3(0.66, 0.76, 0.80), clamp(b * 0.7 + fr, 0.0, 1.0)) * mix(0.10, 1.0, day);
	ALPHA = clamp(0.13 + 0.17 * b + 0.50 * fr, 0.0, 0.80) * mix(0.35, 1.0, day);
}
