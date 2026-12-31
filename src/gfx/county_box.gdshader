shader_type spatial;
// Houses and towers seen from far away: plain blocks with a hint of windows, gone by the time the real ones are up.
render_mode cull_back, shadows_disabled, specular_disabled;
uniform vec4 haze : source_color = vec4(0.78, 0.87, 0.92, 0.5);
global uniform float night;
varying vec3 q; varying vec3 n;
void vertex() { float d = distance(MODEL_MATRIX[3].xz, CAMERA_POSITION_WORLD.xz); q = (MODEL_MATRIX * vec4(VERTEX, 0.0)).xyz; n = abs(NORMAL); VERTEX *= step(318.0, d); }
void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(2.2)); if (n.y > 0.5) c = pow(vec3(0.36, 0.37, 0.42), vec3(2.2)); else { float u = length(q.xz); float w = step(0.45, fract(q.y / 3.0)) * step(0.4, fract(u / 2.6)); float id = fract(sin(floor(q.y / 3.0) * 41.3 + floor(u / 2.6) * 17.7) * 4375.5); c = mix(c, vec3(0.10, 0.13, 0.19), w * 0.55 * (1.0 - night)); EMISSION = vec3(1.0, 0.72, 0.36) * w * night * step(0.6, id) * 0.8; }
	ALBEDO = c; ROUGHNESS = 1.0; FOG = vec4(haze.rgb, haze.a * mix(0.55, 1.12, smoothstep(220.0, 1300.0, -VERTEX.z)));
}
void light() { DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(0.34, 1.0, smoothstep(0.05, 0.35, dot(NORMAL, LIGHT))) * ATTENUATION; }
