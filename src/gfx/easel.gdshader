shader_type canvas_item;
// A painting half done: pencil on canvas where the brush hasn't been, wet line where it is going, paint where it has.
uniform sampler2D art : filter_linear_mipmap;
uniform sampler2D mask : filter_linear;
uniform float dusk = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float g(vec2 p) { return dot(textureLod(art, p, 1.0).rgb, vec3(.3, .59, .11)); }
void fragment() {
	vec2 e = vec2(1.0 / 640.0, 1.0 / 480.0); float rough = (n(UV * vec2(150.0, 60.0)) - .5) * .5 + (n(UV * vec2(40.0, 220.0)) - .5) * .35;
	float m = texture(mask, UV).r; float d = length(vec2(g(UV + e * vec2(1, 0)) - g(UV - e * vec2(1, 0)), g(UV + e * vec2(0, 1)) - g(UV - e * vec2(0, 1))));
	float weave = .5 + .25 * sin(UV.x * 900.0) + .25 * sin(UV.y * 680.0); vec3 paper = vec3(.955, .935, .885) - weave * .025; float grain = .55 + .45 * n(UV * vec2(420.0, 320.0));
	vec3 bare = mix(paper, vec3(.33, .35, .40), smoothstep(.05, .22, d) * .62 * grain); vec3 paint = texture(art, UV).rgb;
	bare = mix(bare, paint, .06); float wet = smoothstep(.16, .30, m + rough * .12) * (1.0 - smoothstep(.62, .80, m)); vec3 c = mix(bare, mix(paint, vec3(.16, .50, .68), .72), wet);
	c = mix(c, paint - weave * .012, smoothstep(.60, .74, m + rough * .28)); c *= mix(vec3(1.0), vec3(.62, .60, .82), dusk * .55); COLOR = vec4(c, 1.0);
}
