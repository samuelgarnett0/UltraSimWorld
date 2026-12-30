shader_type spatial;
render_mode unshaded, cull_back;
// What is outside the window: sky, clouds, the roofs across the way. UV -1..1 over the glass.
global uniform float night;
instance uniform float lop = 1000000.0;
instance uniform float who = 0.0;
varying vec3 wp;
varying vec3 ax;
float h11(float p) { return fract(sin(p * 91.7) * 4375.85); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h11(i.x + i.y * 57.0), h11(i.x + 1.0 + i.y * 57.0), f.x), mix(h11(i.x + i.y * 57.0 + 57.0), h11(i.x + i.y * 57.0 + 58.0), f.x), f.y); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; ax = normalize(mat3(MODEL_MATRIX) * vec3(1.0, 0.0, 0.0)); }
void fragment() {
	float dark = smoothstep(0.0, 0.85, night); float dusk = 4.0 * dark * (1.0 - dark); // it gets dark out there while he is in here
	if (wp.y > lop) discard;
	vec3 d = normalize(wp - CAMERA_POSITION_WORLD); vec3 nn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz); vec3 tg = normalize(cross(vec3(0.0, 1.0, 0.0), nn)); float fw = max(0.15, -dot(d, nn));
	vec2 q = UV * vec2(0.66, 0.64) + vec2(dot(d, tg), d.y) / fw * 0.55; float yy = q.y + 0.42 + UV.y * 0.25; // far things slide against the frame
	vec3 sky = mix(mix(vec3(0.62, 0.80, 0.88), vec3(0.30, 0.58, 0.78), clamp(yy, 0.0, 1.0)), mix(vec3(0.055, 0.085, 0.17), vec3(0.012, 0.022, 0.060), clamp(yy, 0.0, 1.0)), dark);
	sky = mix(sky, mix(vec3(0.98, 0.66, 0.46), vec3(0.42, 0.42, 0.62), clamp(yy, 0.0, 1.0)), dusk * 0.8); float cl = vn(vec2(q.x * 2.2 + who, yy * 5.0)) * 0.65 + vn(vec2(q.x * 5.0 + who, yy * 11.0)) * 0.35; sky = mix(sky, mix(vec3(0.93, 0.96, 0.97), vec3(0.06, 0.09, 0.16), dark), smoothstep(0.52, 0.58, cl) * 0.85);
	float x = q.x * 1.6 + who * 13.0; float id = floor(x); float fx = fract(x) - 0.5; float ht = 0.05 + 0.22 * h11(id); float gable = h11(id + 9.0) > 0.45 ? (0.5 - abs(fx)) * 0.26 : 0.0; vec3 c = sky;
	vec3 wl = mix(vec3(0.42, 0.30, 0.25), vec3(0.62, 0.56, 0.46), h11(id + 3.0)); wl = mix(wl, vec3(0.36, 0.42, 0.46), step(0.7, h11(id + 5.0))); vec3 rf = vec3(0.17, 0.20, 0.25);
	if (yy < ht + gable) c = mix(rf, vec3(0.020, 0.028, 0.055), dark * 0.9);
	if (abs(fx - 0.28) < 0.06 && yy < ht + 0.17 && gable > 0.0) c = mix(wl * 0.8, vec3(0.018, 0.022, 0.045), dark);
	if (yy < ht - 0.06) { c = mix(wl, wl * 0.10, dark); vec2 w = vec2(fract(fx * 2.0 + 0.5) - 0.5, fract((yy - ht) * 4.2) - 0.5); if (abs(w.x) < 0.17 && abs(w.y) < 0.27) c = mix(vec3(0.15, 0.20, 0.25), h11(id * 3.0 + floor(fx * 2.0 + 0.5) + floor((yy - ht) * 4.2) * 7.0) > 0.5 ? vec3(1.0, 0.70, 0.34) : vec3(0.03, 0.04, 0.07), dark); }
	float s = UV.x * 0.7 + UV.y * 0.45 + dot(d, tg) * 0.6; c += vec3(0.12, 0.14, 0.15) * (smoothstep(0.30, 0.33, fract(s)) * smoothstep(0.50, 0.47, fract(s)) + 0.5 * smoothstep(0.55, 0.57, fract(s)) * smoothstep(0.62, 0.60, fract(s))) * mix(1.0, 0.25, dark);
	ALBEDO = c;
}
