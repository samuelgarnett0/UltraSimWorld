shader_type spatial;
// What you see of somebody's dark room through their window. Local space: x across, y up from the floor, z into the room.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
global uniform float night;
uniform vec3 paper : source_color = vec3(0.45, 0.50, 0.52);
uniform vec3 boards : source_color = vec3(0.42, 0.30, 0.20);
varying vec3 p; varying vec3 n;
void vertex() { p = VERTEX; n = NORMAL; }
void fragment() {
	vec3 c;
	if (abs(n.y) > 0.5) { float b = p.x / 0.14; c = p.y < 1.0 ? boards * (0.86 + 0.20 * fract(sin(floor(b) * 91.7) * 4375.5)) * mix(0.55, 1.0, smoothstep(0.02, 0.06, abs(fract(b) - 0.5) * -1.0 + 0.5)) : vec3(0.62); }
	else {
		float u = abs(n.x) > 0.5 ? p.z : p.x; c = paper * (0.94 + 0.10 * step(0.5, fract(u * 5.0))); c = mix(c, vec3(0.80, 0.78, 0.74), step(p.y, 0.16)); c *= mix(0.5, 1.0, smoothstep(0.0, 0.012, abs(p.y - 0.16)));
		if (abs(n.z) > 0.5) { vec2 d = abs(p.xy - vec2(0.36, 1.0)); if (max(d.x - 0.40, d.y - 1.0) < 0.0) { bool in_ = d.x < 0.34 && p.y < 1.94; c = in_ ? mix(vec3(0.05, 0.05, 0.07), vec3(0.42, 0.34, 0.22), smoothstep(1.9, 0.2, p.y) * 0.5) : vec3(0.78, 0.76, 0.72); } } // the hall
	}
	float fall = smoothstep(2.4, -0.2, p.z); float pool = smoothstep(0.75, 0.2, abs(p.x + 0.25 * p.z)) * smoothstep(1.7, 0.3, p.z) * step(p.y, 0.02);
	ALBEDO = c * mix(vec3(0.30, 0.32, 0.40), vec3(0.045, 0.055, 0.10), night) * (0.35 + 0.75 * fall) + c * pool * mix(0.30, 0.04, night);
}
