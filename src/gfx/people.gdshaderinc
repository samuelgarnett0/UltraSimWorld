// One light for everybody. The form of a person is painted in from the sun's side whether or not the sun reaches them, so nobody ever looks flat;
// shade shifts in hue as well as value, edges towards the light catch it, and faces stay clear.
global uniform float night;
global uniform vec3 sunward; // world direction towards the sun or moon
uniform vec3 own_key = vec3(0.0); // portraits bring their own
vec3 key_dir(vec3 vw) { return normalize((dot(own_key, own_key) > 0.01 ? own_key : sunward) + vw * 0.42 + vec3(0.0, 0.22, 0.0)); }
// 0 in shade to 1 in light: a drawn edge with a painted roll either side
float form(float k, float cut_, float soft_) { float e = fwidth(k) + 0.025; return smoothstep(cut_ - e, cut_ + e, k) * soft_ + smoothstep(cut_ - 0.45, cut_ + 0.75, k) * (1.0 - soft_); }
vec3 cloth_tone(vec3 c, float f) { float l = dot(c, vec3(0.3, 0.6, 0.1)); vec3 sh = mix(vec3(0.56, 0.58, 0.76), vec3(0.62, 0.62, 0.74), l); return c * mix(sh, vec3(1.13, 1.11, 1.07), f) + 0.010 * f; }
vec3 skin_tone(vec3 c, float f, float k, float cut_) { float l = dot(c, vec3(0.3, 0.6, 0.1)); vec3 sh = mix(vec3(0.60, 0.50, 0.56), vec3(0.85, 0.66, 0.66), smoothstep(0.05, 0.65, l)); float glow_ = smoothstep(cut_ - 0.16, cut_ - 0.01, k) * (1.0 - smoothstep(cut_ + 0.01, cut_ + 0.14, k)); return c * mix(sh, vec3(1.24, 1.21, 1.18), f) * mix(vec3(1.0), vec3(1.10, 0.90, 0.84), glow_ * 0.8); }
// Skin as it is drawn: a flat clear light tone, one shade tone, a warm line where they meet.
vec3 skin_flat(vec3 c, float lit, float edge_) { float l = dot(c, vec3(0.3, 0.6, 0.1)); vec3 sh = mix(vec3(0.62, 0.50, 0.54), vec3(0.86, 0.67, 0.62), smoothstep(0.03, 0.55, l)); return c * mix(sh, vec3(1.0), lit) * mix(vec3(1.0), vec3(1.0, 0.86, 0.80), edge_); }
// a thin bright edge on the side the light comes from, a dimmer blue one opposite
vec3 rim(vec3 c, vec3 wn, vec3 K, float nv, float ao) { float side = dot(wn, K); float e = 1.0 - nv; float a = min(fwidth(e) * 0.7 + 0.01, 0.07); return ((c * 0.55 + 0.055) * smoothstep(0.60 - a, 0.60 + a, e) * smoothstep(0.12, 0.45, side) + (c * 0.22 + vec3(0.010, 0.018, 0.032)) * smoothstep(0.66 - a, 0.66 + a, e) * smoothstep(0.0, -0.5, side)) * ao; }
const float SUN_SHARE = 0.55; // how much of the real sun is added over the painted form
// Nails, drawn on the back of each fingertip. u: x across (-1 to 1), y back from the tip in nail lengths; 9 where there is none.
// The few pen strokes on a bare foot, drawn into the skin itself so they stay clean at any size. p: x inwards to outwards, y up, z heel to toe, in metres
float stroke(vec2 p, vec2 a, vec2 b, vec2 c, float w) { // a bent stroke through three points, thin at both ends
	vec2 ab = b - a, bc = c - b; float t = clamp(dot(p - a, ab) / dot(ab, ab), 0.0, 1.0), u = clamp(dot(p - b, bc) / dot(bc, bc), 0.0, 1.0); float d0 = length(p - a - ab * t), d1 = length(p - b - bc * u); float at = d0 < d1 ? t * 0.5 : 0.5 + u * 0.5;
	float d = min(d0, d1), px = max(length(fwidth(p)) * 0.7, 1e-6); float r = w * sin(3.1416 * clamp(at, 0.04, 0.96)); return smoothstep(r + px, r - px, d) * min(1.0, r / px * 1.4);
}
float footlines(vec3 p, float nv) { // nv: how squarely that bit of skin faces us
	if (p.y > 0.11) return 0.0;
	float s = 0.0;
	if (p.y > 0.0165 && p.z > 0.070) { // up from between the toes
		s = max(s, stroke(p.xz, vec2(-0.0105, 0.1255), vec2(-0.0109, 0.1095), vec2(-0.0112, 0.1005), 0.00095));
		s = max(s, stroke(p.xz, vec2(0.0051, 0.1212), vec2(0.0042, 0.1052), vec2(0.0037, 0.0962), 0.00090));
		s = max(s, stroke(p.xz, vec2(0.0191, 0.1128), vec2(0.0177, 0.0968), vec2(0.0168, 0.0878), 0.00090));
		s = max(s, stroke(p.xz, vec2(0.0313, 0.1020), vec2(0.0291, 0.0860), vec2(0.0278, 0.0770), 0.00085));
	}
	if (p.y > 0.055 && abs(p.x) > 0.012) { // the ankle bone, from the side and from the front
		float o = p.x > 0.0 ? 0.0 : 0.006; s = max(s, stroke(p.zy, vec2(-0.0195 + o, 0.0930 + o), vec2(-0.0215 + o, 0.0780 + o), vec2(-0.0180 + o, 0.0640 + o), 0.0011) * smoothstep(0.35, 0.60, nv) * step(p.z, 0.0));
		s = max(s, stroke(vec2(abs(p.x), p.y), vec2(0.0222, 0.0990 + o), vec2(0.0182, 0.0860 + o), vec2(0.0192, 0.0720 + o), 0.0014) * smoothstep(0.96, 0.84, nv) * step(0.0, p.z));
	}
	return s * 0.92;
}
vec3 nails(vec3 c, vec2 u, vec4 paint) {
	vec2 q = vec2(u.x / 0.62, (u.y - 0.52) / 0.50); float r = pow(abs(q.x), 2.6) + pow(abs(q.y), 2.6); float e = fwidth(r) * 0.8 + 0.02; float far = smoothstep(0.35, 1.2, fwidth(u.y)); float in_ = smoothstep(1.0 + e, 1.0 - e, r);
	float line = smoothstep(1.0 + e, 1.0, r) * smoothstep(0.62 - e, 0.80, r); c = mix(c, mix(mix(c, vec3(1.0, 0.90, 0.88), 0.42), paint.rgb * (1.0 + 0.35 * smoothstep(0.34, 0.28, length(vec2(q.x + 0.32, q.y + 0.25)))), paint.a), in_ * (1.0 - far * (1.0 - paint.a * 0.6))); return mix(c, c * vec3(0.66, 0.46, 0.44), line * (1.0 - far) * 0.75);
}

// The part of a hand that has gone through a pocket's opening. at: where the opening is (w 1 while in use), in_: which way in
uniform vec4 pocket_at[2];
uniform vec3 pocket_in[2];
bool in_pocket(vec3 p) { for (int i = 0; i < 2; i++) { vec3 d = p - pocket_at[i].xyz; if (pocket_at[i].w > 0.5 && dot(d, d) < 0.055 && dot(d, pocket_in[i]) > 0.0) return true; } return false; }
// The opening itself: a pen line and the shade under it, 0 to 1
float slit(vec3 p) { float s = 0.0; for (int i = 0; i < 2; i++) { vec3 d = p - pocket_at[i].xyz; float a = dot(d, pocket_in[i]); float l = length(d - pocket_in[i] * a); s = max(s, pocket_at[i].w * smoothstep(0.075, 0.066, l) * max(smoothstep(0.0032, 0.0016, abs(a)), 0.45 * smoothstep(-0.012, 0.0, a) * step(a, 0.0))); } return s; }
