shader_type spatial;
render_mode cull_back;
// Thousands of hanging rooms. `wave` is how far the lights have spread from the player's level.
uniform float wave = -50.0;
varying float cy;
varying flat vec4 rnd;
varying vec3 lp;
varying vec3 ln;
void vertex() {
	cy = MODEL_MATRIX[3].y;
	rnd = INSTANCE_CUSTOM;
	lp = VERTEX; ln = NORMAL;
}
void fragment() {
	vec3 base = mix(vec3(0.20, 0.23, 0.26), vec3(0.32, 0.33, 0.34), rnd.x);
	vec2 uv = abs(ln.z) > 0.5 ? lp.xy : (abs(ln.x) > 0.5 ? lp.zy : lp.xz);
	vec2 g = abs(fract(uv / vec2(4.0, 2.5)) - 0.5);
	float aa = clamp(1.0 - fwidth(uv.x) * 0.5, 0.0, 1.0);
	base *= mix(1.0, 0.6 + 0.4 * step(max(g.x, g.y), 0.47), aa);
	float win = step(0.5, ln.z) * step(abs(lp.y - 0.4), 1.6) * step(abs(lp.x), 10.5) * step(0.12, abs(fract(lp.x / 3.5) - 0.5));
	float dist = abs(cy) + rnd.y * 60.0;
	float on = smoothstep(0.0, 25.0, wave - dist);
	float front = exp(-pow((wave - dist) / 40.0, 2.0)) * step(0.0, wave);
	vec3 cold = vec3(0.35, 0.6, 0.75) * step(0.72, rnd.z) * 0.35;
	vec3 warm = mix(vec3(1.0, 0.62, 0.28), vec3(1.0, 0.8, 0.5), rnd.x) * 2.6;
	ALBEDO = base;
	ROUGHNESS = 0.8;
	EMISSION = win * (mix(cold, warm, on) + front * vec3(2.0, 1.8, 1.4)) + (1.0 - win) * on * vec3(0.05, 0.03, 0.015);
}
