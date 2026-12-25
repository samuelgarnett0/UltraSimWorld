shader_type spatial;
render_mode cull_disabled, ambient_light_disabled;
stencil_mode write, compare_always, 0;
uniform vec4 base : source_color; uniform vec4 shade : source_color; uniform vec4 lite : source_color; uniform vec4 sheen : source_color = vec4(0.42, 0.52, 0.70, 1.0); uniform vec4 deep : source_color = vec4(0.045, 0.05, 0.10, 1.0);
varying vec4 vc; // depth under the hair above, strand id, along, outline
varying flat float sid;
void vertex() { vc = CUSTOM0; sid = floor(CUSTOM0.g * 997.0 + 0.5) / 997.0; }
float h1(float x) { return fract(sin(x * 91.7) * 4375.5); }
void fragment() { ALBEDO = base.rgb * (0.86 + 0.30 * sid); ROUGHNESS = 1.0; SPECULAR = 0.0; }
void light() {
	float id = sid, x = UV.x, el = UV.y * 90.0, t = vc.b;
	float nl = dot(NORMAL, LIGHT) + (vc.r - 1.0) * 1.1 + (h1(id * 3.0) - 0.5) * 0.18;
	float aa = fwidth(nl);
	vec3 c = mix(deep.rgb, ALBEDO, smoothstep(0.02 - aa, 0.02 + aa, nl));
	c = mix(c, ALBEDO * 1.45, smoothstep(0.80 - aa, 0.80 + aa, nl) * 0.55); // lit tops
	// ink between and inside the strands
	float wx = fwidth(x) * 0.7 + 0.02;
	float ink = smoothstep(0.86 - wx, 0.86 + wx, abs(x));
	float x0 = (h1(id * 7.0) - 0.5) * 0.9, x2 = (h1(id * 13.0) - 0.5) * 1.1;
	ink = max(ink, (1.0 - smoothstep(0.05, 0.05 + wx, abs(x - x0))) * step(0.25 + 0.3 * h1(id * 5.0), t) * step(t, 0.95) * step(0.35, h1(id * 43.0)));
	ink = max(ink, (1.0 - smoothstep(0.03, 0.03 + wx, abs(x - x2))) * step(t, 0.35 + 0.4 * h1(id * 17.0)) * step(0.6, h1(id * 41.0)));
	// broken, pointed light streaks in two bands round the head
	float saw = 1.0 - abs(fract(x * 0.9 + id * 5.0) * 2.0 - 1.0); saw = pow(saw, 1.5);
	float c1 = 47.0 + (h1(id * 11.0) - 0.5) * 13.0, a1 = (5.0 + 12.0 * h1(id * 19.0)) * saw;
	float st = step(abs(el - c1 - x * 3.0) , a1) * step(0.25, h1(id * 23.0));
	float c3 = 13.0 + (h1(id * 29.0) - 0.5) * 22.0, a3 = (4.0 + 8.0 * h1(id * 31.0)) * saw;
	float s3 = step(abs(el - c3 + x * 2.0), a3) * step(0.55, h1(id * 37.0));
	float lit = smoothstep(-0.15, 0.10, nl) * smoothstep(0.55, 0.75, vc.r);
	c = mix(c, sheen.rgb * (0.80 + 0.35 * id), st * lit);
	c = mix(c, sheen.rgb * 0.62, s3 * lit * (1.0 - st));
	c = mix(c, deep.rgb * 0.45, ink * 0.92);
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 bk = normalize((VIEW_MATRIX * vec4(-0.75, 0.35, 0.62, 0.0)).xyz);
	c += lite.rgb * smoothstep(0.62, 0.68, 1.0 - nv) * smoothstep(0.15, 0.3, dot(NORMAL, bk)) * 0.30 * smoothstep(0.7, 0.9, vc.r);
	DIFFUSE_LIGHT += c / max(ALBEDO, vec3(0.001));
}
