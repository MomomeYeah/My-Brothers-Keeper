shader_type spatial;
// A heart of riveted iron plates. Molten metal shows through the seams, and each beat pushes the plates apart.
uniform float fill = 0.0;          // 0 empty, 1 full: how high the metal has risen inside
uniform float beat = 0.0;
uniform float fine = 1.0;          // more, smaller plates
uniform float swell = 1.0;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec3 op;
varying vec3 on_;
vec3 hash(vec3 p) {
	p = vec3(dot(p, vec3(127.1, 311.7, 74.7)), dot(p, vec3(269.5, 183.3, 246.1)), dot(p, vec3(113.5, 271.9, 124.6)));
	return fract(sin(p) * 43758.5453);
}
void vertex() {
	op = VERTEX; on_ = NORMAL;
	VERTEX *= 1.0 + beat * 0.03 * swell;
	VERTEX += NORMAL * beat * 0.22 * swell;
}
// distance to the nearest edge between plates, and a number for the plate
vec2 plates(vec3 q) {
	vec3 c = floor(q); vec3 f = fract(q);
	float a = 9.0; float b = 9.0; float id = 0.0;
	for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) for (int z = -1; z <= 1; z++) {
		vec3 g = vec3(float(x), float(y), float(z));
		vec3 h = hash(c + g);
		float d = length(g + h * 0.8 + 0.1 - f);
		if (d < a) { b = a; a = d; id = h.x; } else if (d < b) { b = d; }
	}
	return vec2(b - a, id);
}
void fragment() {
	vec3 q = op * vec3(0.42, 0.34, 0.42) * fine;
	vec2 big = plates(q);
	float edge = big.x; float id = big.y;
	float n = texture(noise, op.xy * 0.13 + op.z * 0.09).r;
	float small = 1.0;
	if (fine > 1.2) {                  // a second, finer layer of plates, for a heart hundreds of metres tall
		vec2 s2 = plates(q * 4.3 + 7.0);
		small = mix(0.62, 1.0, smoothstep(0.02, 0.10, s2.x)) * mix(0.8, 1.12, s2.y);
		n = mix(n, texture(noise, op.xy * 0.9 + op.z * 0.6).r, 0.4);
	}
	float seam = smoothstep(0.04 + beat * 0.07, 0.0, edge - n * 0.02);
	float bevel = smoothstep(0.05, 0.2, edge);
	float level = mix(-11.0, 9.5, fill);
	float hot = smoothstep(level + 0.8, level - 0.8, op.y + n * 1.5) * step(0.001, fill);
	float line = exp(-abs(op.y + n * 1.5 - level) * 0.9) * step(0.001, fill) * step(fill, 0.995);
	ALBEDO = vec3(0.34, 0.28, 0.24) * mix(0.5, 1.4, n) * mix(0.55, 1.0, id) * mix(0.35, 1.0, bevel) * small;
	METALLIC = 0.55; ROUGHNESS = mix(0.35, 0.6, n);
	vec3 col = mix(vec3(1.0, 0.13, 0.015), vec3(1.0, 0.5, 0.14), clamp(hot * (0.35 + beat * 0.5), 0.0, 1.0));
	EMISSION = col * (seam * (0.05 + beat * 0.35 + hot * (1.7 + beat * 3.5)) + hot * (0.035 + beat * 0.10) + line * 0.7);
}
