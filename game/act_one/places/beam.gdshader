shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.82, 0.55);
uniform float power = 0.0;
uniform float tall = 17.0;
varying float h;
void vertex() { h = VERTEX.y / tall + 0.5; }
void fragment() {
	float edge = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = tint * power * pow(edge, 2.6) * mix(0.10, 0.45, h);
}
