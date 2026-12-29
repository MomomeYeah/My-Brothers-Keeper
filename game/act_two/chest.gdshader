shader_type spatial;
render_mode cull_disabled;
// Stone and iron inside the chest: the simple look. The realistic one is surface_real.gdshader, with the same inputs.
#include "res://act_two/glow.gdshaderinc"
uniform vec3 color : source_color = vec3(0.4);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float tile = 0.1;
uniform float rough = 0.9;
uniform float metal = 0.0;
varying vec3 wp;
varying vec3 wn;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
	vec3 a = abs(wn);
	vec2 uv = a.y > a.x && a.y > a.z ? wp.xz : (a.x > a.z ? wp.zy : wp.xy);
	float n1 = texture(noise, uv * tile).r * 0.6 + texture(noise, uv * tile * 6.1 + 0.3).r * 0.4;
	n1 = mix(n1, texture(noise, uv * tile / k * 0.6).r, k > 1.5 ? 0.45 : 0.0);
	vec3 c = color * mix(0.55, 1.4, n1);
	vec3 n = normalize(wn) * (FRONT_FACING ? 1.0 : -1.0);
	ALBEDO = c * seen; ROUGHNESS = rough; METALLIC = metal;
	EMISSION = c * glow(wp, n) * seen;
}
