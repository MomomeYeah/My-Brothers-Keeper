shader_type spatial;
// Old iron: riveted plates, worn bright at the edges, rust gathering in the seams and running down. Inputs as shared/stone.gdshader.
uniform vec3 color : source_color = vec3(0.3);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec2 block = vec2(3.0, 2.0);
uniform bool world = false;
varying vec3 lp;
varying vec3 ln;
void vertex() {
	lp = world ? (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz : VERTEX;
	ln = world ? normalize(MODEL_NORMAL_MATRIX * NORMAL) : NORMAL;
}
void fragment() {
	vec3 n = normalize(ln);
	vec3 an = abs(n);
	vec3 U; vec3 V; vec2 uv;
	if (an.y > an.x && an.y > an.z) { uv = lp.xz; U = vec3(1, 0, 0); V = vec3(0, 0, 1); }
	else if (an.x > an.z) { uv = lp.zy; U = vec3(0, 0, 1); V = vec3(0, 1, 0); }
	else { uv = lp.xy; U = vec3(1, 0, 0); V = vec3(0, 1, 0); }
	float a = texture(noise, uv * 0.11).r;
	float b = texture(noise, uv * 0.47 + 0.3).r;
	float c = texture(noise, uv * 2.1 + 0.7).r;
	float run = texture(noise, vec2(uv.x * 0.9, uv.y * 0.07)).r;
	vec2 cell = abs(fract(uv / block) - 0.5);
	vec2 e = (0.5 - cell) * block;                       // distance to the nearest seam
	float px = max(fwidth(uv.x), fwidth(uv.y)) + 0.0001;
	float near = clamp(1.0 - px * 9.0, 0.0, 1.0);        // small detail melts away with distance
	float seam = 1.0 - smoothstep(0.012, 0.03 + px, min(e.x, e.y));
	vec2 rv = vec2(1.0);                                  // rivets in a row either side of each seam
	if (e.x < 0.24) rv = vec2(e.x - 0.12, (fract(uv.y / 0.33) - 0.5) * 0.33);
	else if (e.y < 0.24) rv = vec2((fract(uv.x / 0.33) - 0.5) * 0.33, e.y - 0.12);
	float rr = length(rv);
	float riv = (1.0 - smoothstep(0.036, 0.042 + px, rr)) * near;
	float rust = smoothstep(0.50, 0.74, a * 0.5 + b * 0.35 + run * 0.35 - 0.08 + seam * 0.18 + (1.0 - smoothstep(0.05, 0.1, rr)) * 0.07 * near);
	vec3 metal = mix(color * 0.75, color * 1.5, b * 0.6 + c * 0.4);
	vec3 rc = mix(vec3(0.10, 0.045, 0.025), vec3(0.30, 0.13, 0.055), c * 0.7 + b * 0.4);
	ALBEDO = mix(metal, rc, rust * 0.85) * (1.0 - 0.6 * seam) * mix(1.0, 1.25, riv);
	METALLIC = mix(0.72, 0.05, rust);
	ROUGHNESS = clamp(mix(0.38 + 0.25 * c, 0.9, rust), 0.2, 1.0);
	SPECULAR = 0.5;
	float h = 0.02;
	float cx = texture(noise, (uv + vec2(h, 0.0)) * 2.1 + 0.7).r - c;
	float cy = texture(noise, (uv + vec2(0.0, h)) * 2.1 + 0.7).r - c;
	vec2 tilt = -vec2(cx, cy) * (0.5 + 1.6 * rust) * near + rv / 0.04 * riv * 0.7 * step(rr, 0.045);
	vec3 nn = normalize(n + U * tilt.x + V * tilt.y);
	vec3 vn = world ? nn : MODEL_NORMAL_MATRIX * nn;
	NORMAL = normalize((VIEW_MATRIX * vec4(vn, 0.0)).xyz);
}
