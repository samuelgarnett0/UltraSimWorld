shader_type spatial;
render_mode unshaded, cull_back;
// One of his own paintings on a wall. It goes down with the wall it hangs on. UV.x below zero is the frame.
global uniform float night;
uniform sampler2D art : source_color, filter_linear_mipmap;
uniform float inside = 1.0;
instance uniform float lop = 1000000.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (wp.y > lop) discard;
	vec3 c = UV.x < -0.5 ? COLOR.rgb : texture(art, UV).rgb;
	ALBEDO = c * mix(vec3(0.96), inside > 0.5 ? vec3(0.80, 0.70, 0.56) : vec3(0.42, 0.46, 0.62), night);
}
