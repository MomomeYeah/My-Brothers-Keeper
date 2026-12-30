shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.82, 0.55);
uniform float power = 0.0;
uniform float tall = 17.0;
uniform float rising = 0.0;             // 1 when the light comes up from below and is lost in the air
varying float h;
void vertex() { h = VERTEX.y / tall + 0.5; }
void fragment() {
	float edge = clamp(dot(NORMAL, VIEW), 0.0001, 1.0);
	ALBEDO = tint * power * pow(edge, 2.6) * mix(mix(0.10, 0.45, h), 0.6 * pow(clamp(1.0 - h, 0.0, 1.0), 1.5), rising);
	ALPHA *= mix(1.0, smoothstep(2.0, 22.0, length(VERTEX)) * 0.85 + 0.15, rising);      // thin from close by, or it hides the console
}
