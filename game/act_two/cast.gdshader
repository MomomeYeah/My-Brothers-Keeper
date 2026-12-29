shader_type spatial;
// Metal that is still hot from the mould: brightest where it faces you, darker and crusted towards the edges.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 color : source_color = vec3(0.2, 0.17, 0.15);
uniform float heat = 0.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float n = texture(noise, vec2(wp.x + wp.z, wp.y) * 0.45).r * 0.6 + texture(noise, vec2(wp.x - wp.z, wp.y) * 1.7).r * 0.4;
	float f = pow(clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.4);
	float h = heat * mix(0.12, 1.0, f) * smoothstep(0.25, 0.7, n + 0.12);
	ALBEDO = color; ROUGHNESS = 0.75;
	EMISSION = mix(vec3(0.9, 0.09, 0.01), vec3(1.0, 0.42, 0.09), clamp(h, 0.0, 1.0)) * h * 1.7;
}
