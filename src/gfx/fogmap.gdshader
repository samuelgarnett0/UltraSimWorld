shader_type canvas_item;
// Map sheet with everything you have not seen inked out. The edge of what you know breaks up into print dots.
uniform sampler2D sheet : filter_linear, repeat_disable;
uniform sampler2D seen : filter_linear, repeat_disable;
uniform sampler2D sheet2 : filter_linear, repeat_disable; // the county, north of the town's own sheet
uniform sampler2D seen2 : filter_linear, repeat_disable;
uniform vec4 two = vec4(0.0);    // from town sheet to county sheet: times xy, plus zw. Nothing: there is no second sheet
uniform float seam = -9.0;       // above this the county's sheet is the one to look at
uniform vec2 c = vec2(0.5);      // sheet position in the middle of the screen, 0..1
uniform vec2 span = vec2(0.2);   // how much of the sheet the screen covers, 0..1
uniform vec2 px = vec2(1280.0, 720.0);
uniform float t = 0.0;
uniform float open = 1.0;        // 0..1 opening sweep
float h2(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float ns(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
vec3 paper(vec2 u) { if (two.x > 0.0 && u.y < seam) { vec2 v = clamp(u * two.xy + two.zw, vec2(0.0), vec2(1.0)); return textureLod(sheet2, v, 0.0).rgb; } return textureLod(sheet, u, 0.0).rgb; }
float known(vec2 u) { if (two.x > 0.0 && u.y < seam) { vec2 v = u * two.xy + two.zw; vec2 f = step(vec2(0.0), v) * step(v, vec2(1.0)); return textureLod(seen2, v, 0.0).r * f.x * f.y; } vec2 e = step(vec2(0.0), u) * step(u, vec2(1.0)); return textureLod(seen, u, 0.0).r * e.x * e.y; }
float inside(vec2 u) { vec2 e = step(vec2(0.0), u) * step(u, vec2(1.0)); float a = e.x * e.y; if (two.x > 0.0) { vec2 v = u * two.xy + two.zw; vec2 f = step(vec2(0.0), v) * step(v, vec2(1.0)); a = max(u.y < seam ? 0.0 : a, u.y < seam ? f.x * f.y : 0.0); } return a; }
void fragment() {
	vec2 q = UV - 0.5, u = c + q * span, s = span / px; // s: sheet units per pixel
	vec3 m = vec3(0.0); for (int i = 0; i < 4; i++) m += paper(u + s * (vec2(float(i & 1), float(i >> 1)) - 0.5) * 0.66) * 0.25;
	// dots stay put on the paper while you drag it
	vec2 g = u / s / 9.0; float row = floor(g.y); g.x += 0.5 * mod(row, 2.0); vec2 id = floor(g), f = fract(g) - 0.5; vec2 cu = (id + 0.5 - vec2(0.5 * mod(row, 2.0), 0.0)) * 9.0 * s;
	float k = known(cu), dotr = smoothstep(0.03, 0.80, k) * 0.86; float aa = 1.2 / 9.0; float on = max(smoothstep(dotr + aa, dotr - aa, length(f)) * step(0.02, k), smoothstep(0.86, 0.97, known(u)));
	float lm = dot(m, vec3(0.30, 0.55, 0.15)); // not been there yet: the lie of the land, faded to a dull grey
	float fog = ns(u / s * 0.006 + vec2(t * 0.03, 0.0)) * 0.6 + ns(u / s * 0.017 - vec2(t * 0.02, t * 0.015)) * 0.4;
	vec3 dark = mix(vec3(0.006, 0.010, 0.016), vec3(0.030, 0.052, 0.074), fog * fog * 1.3);
	vec2 gl = abs(fract(u / s / 96.0 + 0.5) - 0.5) * 96.0; dark += vec3(0.05, 0.13, 0.16) * 0.55 * max(smoothstep(1.1, 0.3, gl.x), smoothstep(1.1, 0.3, gl.y)) * (0.4 + fog);
	dark = vec3(0.178, 0.190, 0.202) + (mix(0.40, lm, inside(u)) - 0.5) * vec3(0.30, 0.31, 0.32) + (fog - 0.5) * 0.02;
	vec3 col = mix(dark, m * mix(0.80, 1.0, smoothstep(0.5, 1.0, k)), on);
	float sweep = smoothstep(open * 1.5 - 0.35, open * 1.5, length(q * vec2(px.x / px.y, 1.0))); col = mix(col, dark, sweep * (1.0 - step(0.999, open)));
	col *= 1.0 - 0.35 * smoothstep(0.35, 0.80, length(q)); COLOR = vec4(col, 1.0);
}
