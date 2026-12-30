shader_type spatial;
// Struck coins, hundreds in one go. INSTANCE_CUSTOM: how tarnished, which face, how far down the pile, spare
render_mode unshaded, cull_back;
uniform sampler2D face : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 base : source_color = vec3(0.79, 0.46, 0.25);
uniform float tail = 1.0; uniform float mill = 0.0; uniform vec3 glow : source_color = vec3(0.5, 0.2, 0.6);
varying vec3 ax; varying vec3 az; varying vec3 up_; varying vec4 me; varying vec3 wn; varying vec3 wp;
void vertex() { ax = normalize(MODEL_MATRIX[0].xyz); up_ = normalize(MODEL_MATRIX[1].xyz); az = normalize(MODEL_MATRIX[2].xyz); me = INSTANCE_CUSTOM; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 n = wn; float h = 0.75; float edge = step(1.5, UV.x); vec3 V = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	if (edge < 0.5) { vec2 u = UV; if (wn.y * up_.y < 0.0 || dot(wn, up_) < 0.0) u.x = 1.0 - u.x; vec3 m = texture(face, vec2((clamp(u.x, 0.004, 0.996) + (me.y > 0.5 ? tail : 0.0)) / 3.0, u.y)).rgb; h = m.b; n = normalize(wn + ax * (m.r - 0.5) * 2.6 + az * (m.g - 0.5) * 2.6); }
	else if (mill > 0.5) h = 0.45 + 0.5 * step(0.5, fract(UV.x * 24.0));
	vec3 L = normalize(vec3(-0.35, 0.85, 0.45)); float d = clamp(dot(n, L), 0.0, 1.0); vec3 r = reflect(-V, n);
	vec3 c = base * mix(1.0, 0.55, me.x * me.x); c = mix(c, c * vec3(0.72, 0.80, 0.70), step(0.86, me.x) * 0.7); // the odd green one
	float env = smoothstep(0.55, 0.62, r.y) * 0.30 + smoothstep(0.86, 0.93, r.y + r.x * 0.25) * 0.55; // the strip light in the roof, and its edge
	vec3 k = c * (0.30 + 0.62 * smoothstep(0.1, 0.95, d)) * mix(0.62, 1.0, h) + mix(c, vec3(1.0, 0.97, 0.9), 0.45) * env * (1.0 - me.x * 0.75) + glow * 0.16 * smoothstep(0.2, 0.9, abs(r.x));
	k += vec3(1.0, 0.95, 0.85) * pow(clamp(dot(n, normalize(L + V)), 0.0, 1.0), 60.0) * 0.7 * (1.0 - me.x * 0.6);
	if (edge < 0.5) { float q = length(UV - 0.5) * 2.0; k *= 1.0 - 0.45 * smoothstep(0.955, 1.0, q); }
	ALBEDO = k * me.z;
}
