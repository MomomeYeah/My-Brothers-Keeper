shader_type spatial;
// The land far below. Its colours are in the mesh: burnt near the robot, healed further off. COLOR.a is how burnt, for the cracks.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 lp;
void vertex() { lp = VERTEX; }
void fragment() {
	float a = texture(noise, lp.xz * 0.00045).r;
	float b = texture(noise, lp.xz * 0.0031).r;
	float c = texture(noise, lp.xz * 0.017).r;
	float e = texture(noise, lp.xz * 0.0012 + 0.3).r;
	float w = fwidth(e) * 1.5;                          // thinner than a pixel: spread out and fainter, so that it does not sparkle
	float crack = (1.0 - smoothstep(0.004, 0.022 + w, abs(e - 0.5) + abs(c - 0.5) * 0.02)) * 0.02 / (0.02 + w);
	ALBEDO = COLOR.rgb * (0.3 + 0.4 * b + 0.3 * c) * mix(1.0, 0.35, crack * COLOR.a);
	EMISSION = vec3(1.0, 0.3, 0.06) * crack * smoothstep(0.55, 1.0, COLOR.a) * smoothstep(0.5, 0.7, a) * 1.2;
	ROUGHNESS = 1.0;
}
