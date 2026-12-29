shader_type sky;
// Never seen directly: this is only what the iron reflects.
uniform float heart = 0.0;
uniform float level = 0.0;
uniform float above = 100.0;
uniform float ambient = 0.0;
uniform vec3 to = vec3(0.0, 0.7, 0.7);
void sky() {
	vec3 d = EYEDIR;
	float a = max(dot(d, normalize(to)), 0.0);
	vec3 c = vec3(1.0, 0.36, 0.09) * heart * (smoothstep(0.62, 0.85, a) * 1.5 + pow(a, 3.0) * 0.35);
	float u = d.y * 6.0 + 1.5;                       // ribs, as bands of light round the walls
	float band = smoothstep(0.32, 0.5, abs(fract(u) - 0.5)) * smoothstep(0.95, 0.6, abs(d.y));
	float on = max(step(floor(u + 0.5), level), step(above, floor(u + 0.5)));
	c += vec3(1.0, 0.45, 0.14) * band * on * 0.8;
	c += vec3(0.10, 0.13, 0.20) * ambient * smoothstep(-0.4, 0.9, d.y) * 0.8 + vec3(0.03, 0.012, 0.004) * heart;
	COLOR = c;
}
