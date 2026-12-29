shader_type spatial;
render_mode cull_disabled;
// The realistic look for iron, bone and cloth: a scanned surface, laid on from three sides so that nothing stretches, once at its own
// size and once far larger, so that a wall hundreds of metres high still has something on it. Same inputs as chest.gdshader, and more.
#include "res://act_two/glow.gdshaderinc"
uniform vec3 color : source_color = vec3(0.4);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_a : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rust_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float size = 2.0;          // metres to a tile
uniform float wide = 14.0;         // and how many times bigger the second one is
uniform float mean = 0.1;          // the scan's average brightness, taken out so that `color` decides
uniform float hue = 0.5;           // how much of the scan's own colour to keep
uniform float bump = 1.0;
uniform float shine = 0.7;         // how metallic
uniform float rough_by = 1.0;
uniform float rust = 0.5;
uniform float soft = 0.0;          // cloth: a pale edge where the threads catch the light
uniform float lift = 1.0;
uniform float broad = 1.0;         // how much the bigger layer shows: none for tread plate, or it grows giant treads
varying vec3 wp;
varying vec3 lp;                   // the object's own metres: the platform rises, and its surface has to go with it
varying vec3 ln;
varying float own;                 // a little different for each copy of a thing
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	lp = VERTEX * vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	ln = NORMAL;
	own = fract(sin(float(INSTANCE_ID) * 12.9898) * 43758.5453);
	lp += own * 7.0;
}
vec3 three(sampler2D t, vec3 p, vec3 w) {
	vec3 c = vec3(0.0);
	if (w.x > 0.02) c += texture(t, vec2(p.z, -p.y)).rgb * w.x;
	if (w.y > 0.02) c += texture(t, p.xz).rgb * w.y;
	if (w.z > 0.02) c += texture(t, vec2(p.x, -p.y)).rgb * w.z;
	return c;
}
// how far the scan tips the surface, in the object's own directions
vec3 tilt(vec3 p, vec3 w) {
	vec3 c = vec3(0.0);
	if (w.x > 0.02) { vec2 b = texture(tex_n, vec2(p.z, -p.y)).xy * 2.0 - 1.0; c += vec3(0.0, b.y, b.x) * w.x; }
	if (w.y > 0.02) { vec2 b = texture(tex_n, p.xz).xy * 2.0 - 1.0; c += vec3(b.x, 0.0, -b.y) * w.y; }
	if (w.z > 0.02) { vec2 b = texture(tex_n, vec2(p.x, -p.y)).xy * 2.0 - 1.0; c += vec3(b.x, b.y, 0.0) * w.z; }
	return c;
}
void fragment() {
	vec3 n = normalize(ln);
	float side = FRONT_FACING ? 1.0 : -1.0;
	vec3 w = pow(abs(n), vec3(6.0)); w /= w.x + w.y + w.z;
	vec3 p = lp / size;
	vec3 q = p / wide + 0.37;
	float away = length(VERTEX);
	float close = 1.0 - smoothstep(size * 40.0, size * 130.0, away);
	// two big layers, turned and sized so that they never line up, or a wall this large shows the scan repeating
	vec3 q2 = vec3(q.x * 0.8 - q.y * 0.6, q.x * 0.6 + q.y * 0.8, q.z) * 0.31 + 0.13;
	vec3 big = mix(vec3(mean), mix(three(tex_c, q, w), three(tex_c, q2, w), 0.55), broad);
	vec3 c = big;
	vec3 arm = three(tex_a, q, w);
	vec3 t = (tilt(q, w) * 0.6 + tilt(q2, w) * 0.5) * broad;
	if (close > 0.0) {
		vec3 c1 = three(tex_c, p, w);
		vec3 a1 = three(tex_a, p, w);
		c = mix(c, c1 * mix(1.0, dot(big, vec3(0.3, 0.6, 0.1)) / mean, 0.55), close);
		arm = mix(arm, vec3(a1.r * mix(1.0, arm.r, 0.4), a1.gb), close);
		t += tilt(p, w) * close;
	}
	float lum = dot(c, vec3(0.3, 0.6, 0.1));
	c = mix(vec3(lum), c, hue) / mean * color;
	// weather: patches, and runs down anything upright
	vec2 g = w.x > w.z ? lp.zy : lp.xy;
	float n1 = texture(noise, lp.xz * 0.021 + lp.y * 0.017).r;
	float n2 = texture(noise, g * 0.17 + lp.z * 0.05).r;
	float run = texture(noise, vec2(g.x * 0.45, g.y * 0.022)).r;
	float wear = 1.0 - COLOR.a;                       // the corners of things, rubbed bright
	float old = rust * smoothstep(0.42, 0.72, n1 * 0.4 + n2 * 0.35 + run * 0.4 * (1.0 - w.y) + (1.0 - arm.r) * 0.35 - wear * 0.25);
	if (rust > 0.0) {
		vec3 r = three(rust_c, lp / 2.2, w);
		c = mix(c, r / 0.07 * mix(vec3(0.075, 0.05, 0.036), color * 0.5, 0.35), old * 0.8);
	}
	c *= (0.7 + 0.6 * n1) * (0.9 + 0.2 * own) * lift;
	c = mix(c, color * 1.9, wear * 0.55 * step(0.01, shine));
	float hard = shine * (1.0 - old * 0.85);
	vec3 nn = normalize(n * side + t * bump);
	vec3 wn = normalize(MODEL_NORMAL_MATRIX * nn);
	vec3 eye = normalize(CAMERA_POSITION_WORLD - wp);
	float ro = clamp(mix(arm.g * rough_by, 0.92, old * 0.8) - wear * 0.2, 0.12, 1.0);
	ALBEDO = min(c, vec3(0.9)) * seen;
	METALLIC = hard;
	ROUGHNESS = ro;
	SPECULAR = 0.45;
	float fold = soft > 0.5 ? COLOR.r : 1.0;          // only robes say how deep their folds are; elsewhere COLOR.r can be anything
	AO = arm.r * fold; AO_LIGHT_AFFECT = mix(0.35, 0.8, soft);
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	vec3 lit = c * glow(wp, wn) * mix(0.45, 1.0, arm.r) * fold;
	// cloth has a lit side and a dark side, or its folds would vanish in light that comes from everywhere
	lit *= mix(1.0, 0.22 + 1.0 * pow(clamp(dot(wn, normalize(normalize(hpos - wp) + vec3(0.0, 0.7, 0.0))) * 0.5 + 0.5, 0.0, 1.0), 1.6), soft);
	// the heart, shining in the metal
	vec3 to = normalize(hpos - wp);
	float s = pow(max(dot(wn, normalize(to + eye)), 0.0), mix(90.0, 5.0, sqrt(ro)));
	float r2 = length(hpos - wp) / hs;
	lit += WARM * heart * s * (1.0 - ro) * mix(0.25, 1.6, hard) * (0.4 + c * 2.0) / (1.0 + r2 * r2 / 1500.0);
	float rim = pow(1.0 - clamp(dot(wn, eye), 0.0, 1.0), 3.0);
	lit += soft * rim * c * (glow(wp, eye * -0.4 + wn) + 0.04) * 1.2;
	EMISSION = lit * seen;
}
