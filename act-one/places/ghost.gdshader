shader_type spatial;
// Where a piece would lie: a faint amber shape, clearer at its edges, slowly breathing.
render_mode unshaded, blend_mix, depth_draw_always, cull_back, shadows_disabled, fog_disabled;
uniform bool hollow = false;         // leaves its depth and no colour
uniform float power = 1.0;
uniform vec3 tint : source_color = vec3(1.0, 0.66, 0.26);
void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	ALBEDO = tint * (0.75 + 0.7 * rim);
	ALPHA = clamp(power, 0.0, 1.3) * (0.34 + 0.4 * rim) * (0.88 + 0.12 * sin(TIME * 3.0)) * (hollow ? 0.0 : 1.0);
}
