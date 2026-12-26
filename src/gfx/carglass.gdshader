shader_type spatial;
// Car windows: smoked, with slanted streaks of sky, and whoever is driving behind them.
render_mode blend_mix, cull_back, depth_draw_never, shadows_disabled, unshaded;
global uniform float night;
uniform sampler2D mask : filter_linear_mipmap, repeat_disable;
varying vec3 wn;
void vertex() { wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	if (texture(mask, UV).r < 0.5) discard;
	vec3 rv = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz; float fr = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	float f = fract(UV.x * 5.0 + UV.y * 3.0 + (rv.x + rv.z) * 0.7); float b = smoothstep(0.34, 0.39, f) * smoothstep(0.68, 0.62, f) + 0.7 * smoothstep(0.76, 0.79, f) * smoothstep(0.87, 0.84, f); float sky = smoothstep(0.02, 0.10, rv.y);
	float day = 1.0 - night; ALBEDO = mix(vec3(0.020, 0.034, 0.048), mix(vec3(0.30, 0.42, 0.50), vec3(0.62, 0.74, 0.80), fr), clamp((b * 0.55 + 0.25) * sky + fr * 0.8, 0.0, 1.0)) * mix(0.20, 1.0, day);
	ALPHA = clamp(0.40 + 0.20 * b * sky + 0.45 * fr, 0.0, 0.92);
}
