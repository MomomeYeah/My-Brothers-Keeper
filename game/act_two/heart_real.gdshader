shader_type spatial;
// The realistic look for the heart: cast plates, riveted and rusted, standing proud of deep seams. Same inputs as heart.gdshader.
uniform float fill = 0.0;
uniform float beat = 0.0;
uniform float fine = 1.0;
uniform float swell = 1.0;
uniform float big = 16.0;          // metres to one of the mesh's own units
uniform float dim = 1.0;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D tex_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_a : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rust_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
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
// xyz: the way to the nearest seam, w: how far it is. id: a number for the plate
vec4 plates(vec3 q, out float id) {
	vec3 c = floor(q); vec3 f = fract(q);
	float a = 9.0; vec3 ra = vec3(0.0); vec3 ca = vec3(0.0);
	for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) for (int z = -1; z <= 1; z++) {
		vec3 g = vec3(float(x), float(y), float(z));
		vec3 h = hash(c + g);
		vec3 r = g + h * 0.8 + 0.1 - f;
		float d = dot(r, r);
		if (d < a) { a = d; ra = r; ca = g; id = h.x; }
	}
	vec4 best = vec4(0.0, 0.0, 0.0, 9.0);
	for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) for (int z = -1; z <= 1; z++) {
		vec3 g = vec3(float(x), float(y), float(z));
		vec3 r = g + hash(c + g) * 0.8 + 0.1 - f;
		vec3 e = r - ra;
		if (dot(e, e) < 0.0001) continue;
		vec3 u = normalize(e);
		float d = dot(0.5 * (ra + r), u);
		if (d < best.w) best = vec4(u, d);
	}
	return best;
}
vec3 three(sampler2D t, vec3 p, vec3 w) { return texture(t, p.zy).rgb * w.x + texture(t, p.xz).rgb * w.y + texture(t, p.xy).rgb * w.z; }
vec3 tilt(vec3 p, vec3 w) {
	vec2 a = texture(tex_n, p.zy).xy * 2.0 - 1.0; vec2 b = texture(tex_n, p.xz).xy * 2.0 - 1.0; vec2 c = texture(tex_n, p.xy).xy * 2.0 - 1.0;
	return vec3(0.0, a.y, a.x) * w.x + vec3(b.x, 0.0, b.y) * w.y + vec3(c.x, c.y, 0.0) * w.z;
}
vec3 heat(float t) {
	t = clamp(t, 0.0, 1.2);
	vec3 c = mix(vec3(0.0), vec3(0.42, 0.018, 0.001), smoothstep(0.0, 0.3, t));
	c = mix(c, vec3(1.0, 0.11, 0.008), smoothstep(0.25, 0.55, t));
	c = mix(c, vec3(1.0, 0.38, 0.06), smoothstep(0.5, 0.8, t));
	return mix(c, vec3(1.0, 0.72, 0.32), smoothstep(0.78, 1.15, t));
}
void fragment() {
	vec3 n = normalize(on_);
	vec3 w = pow(abs(n), vec3(5.0)); w /= w.x + w.y + w.z;
	vec3 wob = (vec3(texture(noise, op.yz * 0.11).r, texture(noise, op.zx * 0.11).r, texture(noise, op.xy * 0.11).r) - 0.5) * 0.35;
	vec3 q = op * vec3(0.42, 0.34, 0.42) * fine + wob;
	float id;
	vec4 e = plates(q, id);
	vec3 to_seam = normalize(e.xyz - n * dot(e.xyz, n) + vec3(1e-5));
	float n1 = texture(noise, op.xy * 0.13 + op.z * 0.09).r;
	float n2 = texture(noise, op.zy * 0.7 + op.x * 0.4).r;
	float wide_ = texture(noise, op.zx * 0.05 + op.y * 0.031).r;       // some seams gape and some are nearly shut
	float gap = 0.008 + 0.034 * smoothstep(0.35, 0.7, wide_) + beat * 0.03 + (n2 - 0.5) * 0.012;
	float px = max(length(fwidth(q)), 0.0001);
	float seam = 1.0 - smoothstep(gap - px * 0.5, gap + px, e.w);
	float lipped = 1.0 - smoothstep(gap, gap + 0.045, e.w);            // the bevel round each plate
	float band = smoothstep(gap + 0.13, gap + 0.115, e.w) * (1.0 - lipped);   // a flat strap inside it, which the rivets go through
	// rivets, spaced along the strap
	vec3 along = normalize(cross(n, to_seam));
	float s = dot(q, along) / 0.075;
	vec2 rv = vec2((fract(s) - 0.5) * 0.075, e.w - gap - 0.08);
	float rr = length(rv) / 0.017;
	float near = clamp(1.4 - px * 60.0, 0.0, 1.0);
	float riv = (1.0 - smoothstep(0.85, 1.0, rr)) * near;
	float id2;
	vec4 e2 = fine > 1.2 ? plates(q * 3.1 + 7.0, id2) : vec4(0.0, 0.0, 0.0, 1.0);      // smaller sheets within each plate
	if (fine <= 1.2) id2 = 0.5;
	float joint = (1.0 - smoothstep(0.012, 0.03 + px * 3.0, e2.w)) * (1.0 - band) * (1.0 - lipped);
	vec3 p = op * big;
	vec3 c = three(tex_c, p / 4.0, w) * 0.6 + three(tex_c, p / 37.0, w) * 0.6;
	vec3 arm = three(tex_a, p / 4.0, w);
	float run = texture(noise, vec2((op.x + op.z) * 0.9, op.y * 0.05)).r;
	float old = smoothstep(0.45, 0.8, n1 * 0.45 + n2 * 0.3 + run * 0.35 + (1.0 - arm.r) * 0.3 + joint * 0.15);
	vec3 rust = three(rust_c, p / 9.0, w);
	float lum = dot(c, vec3(0.3, 0.6, 0.1));
	vec3 col = mix(vec3(lum), c, 0.35) / 0.12 * vec3(0.19, 0.165, 0.15) * mix(0.65, 1.2, id) * mix(0.85, 1.12, id2);
	col = mix(col, rust * vec3(1.5, 1.25, 1.1), old * 0.85);
	float soot = smoothstep(gap + 0.22, gap, e.w);                      // blackened by the heat
	col *= (1.0 - 0.75 * soot * (1.0 - riv)) * (1.0 - 0.5 * joint);
	float level = mix(-11.0, 9.5, fill);
	float hot = smoothstep(level + 0.8, level - 0.8, op.y + n1 * 1.5) * step(0.001, fill);
	float line = exp(-abs(op.y + n1 * 1.5 - level) * 0.9) * step(0.001, fill) * step(fill, 0.995);
	// how hot it is down in the seam: brightest at the bottom, and it moves
	float churn = texture(noise, op.xy * 0.5 + vec2(TIME * 0.02, op.z * 0.4 - TIME * 0.035)).r;
	float deep = 1.0 - clamp(e.w / max(gap, 0.001), 0.0, 1.0);
	float t = (0.10 + beat * 0.3) + hot * (0.42 + deep * 0.3 + (churn - 0.5) * 0.9 + (wide_ - 0.5) * 0.6 + beat * 0.4);
	vec3 fire = heat(t) * seam * (0.4 + hot * (2.4 + beat * 3.0));
	// its light on the sides of the plates, and through the thin edges
	float lick = lipped * (1.0 - seam) * (0.35 + 0.65 * hot);
	fire += vec3(1.0, 0.2, 0.03) * lick * (0.05 + hot * (0.35 + beat * 0.9));
	fire += vec3(1.0, 0.16, 0.02) * soot * (1.0 - seam) * hot * (0.035 + beat * 0.16) + vec3(1.0, 0.2, 0.03) * line * 0.5;
	fire += col * vec3(1.0, 0.36, 0.1) * hot * (0.16 + beat * 0.35);
	ALBEDO = min(col, vec3(0.8)) * (1.0 - seam);
	METALLIC = 0.75 * (1.0 - old * 0.8) * (1.0 - seam);
	ROUGHNESS = clamp(mix(arm.g * 0.65 + 0.06 * id, 0.9, old * 0.8), 0.2, 1.0);
	EMISSION = fire * dim;
	AO = mix(1.0, 0.35, soot) * arm.r;
	vec3 tip = to_seam * (lipped * 1.1 - riv * rv.y / 0.017 * -0.0) + tilt(p / 4.0, w) * 0.8 + tilt(p / 37.0, w) * 0.7;
	tip += (along * rv.x - to_seam * rv.y) / 0.017 * riv * 0.8;
	tip += (hash(vec3(id * 91.0)) - 0.5) * 0.16 + (hash(vec3(id2 * 57.0)) - 0.5) * 0.05;       // no two plates lie quite flat
	vec3 nn = normalize(n + tip * (1.0 - seam));
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(MODEL_NORMAL_MATRIX * nn), 0.0)).xyz);
}
