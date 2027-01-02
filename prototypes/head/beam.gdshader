shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
// A beam of energy between two sockets: white-hot down the middle, with ripples running along it.
uniform vec3 color : source_color = vec3(0.25, 0.75, 1.0);
uniform float power = 1.0;
varying float along;
void vertex() { along = (MODEL_MATRIX * vec4(VERTEX, 1.0)).x * 0.11 + VERTEX.y * 9.0; }
void fragment() {
	float f = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float r = 0.75 + 0.25 * sin(along * 6.0 - TIME * 21.0) * sin(along * 2.3 + TIME * 8.0);
	ALBEDO = (color * pow(f, 1.5) * 1.1 + vec3(1.0) * pow(f, 9.0) * 1.4) * r * power * smoothstep(2.0, 26.0, length(VERTEX));          // thin near you, so that it never hides what it holds
}
