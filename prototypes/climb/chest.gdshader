shader_type spatial;
render_mode cull_disabled;
// Stone and iron inside the upright chest. The light of the ribs and the heart is worked out here, as in forge/hall.gdshader.
uniform vec3 color : source_color = vec3(0.4);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float tile = 0.1;
uniform float rough = 0.9;
uniform float metal = 0.0;
uniform float level = 0.0;         // how many ribs have been lit, counted from the bottom
uniform float above = 100.0;       // and every rib from this one up, for light that runs down from the top
uniform float drop = 16.0;         // how far the ribs slope down on their way to the front
uniform float seen = 1.0;          // the figures in The Ascent are kept dark until the end
uniform float heart = 0.0;
uniform float middle = 0.0;        // The Ascent: light down the middle, on the spine behind and the breastbone in front
uniform float k = 1.0;             // how much bigger the chest is than it was first built
uniform vec3 off = vec3(0.0);
uniform vec3 hpos = vec3(0.0, 52.0, 48.0);
uniform float hs = 1.0;            // and the heart
uniform float wave = -100.0;       // each beat's light, spreading out from the heart
uniform float wave_amp = 0.0;
const vec3 WARM = vec3(1.0, 0.42, 0.13);
varying vec3 wp;
varying vec3 wn;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
vec3 glow(vec3 w, vec3 n) {
	vec3 v = (hpos - w) / hs;
	float r = length(v);
	vec3 p = (w - off) / k;
	float l = heart * 1.7 / (1.0 + r * r / 1500.0) * (0.3 + 0.7 * max(dot(n, v / r), 0.0));
	vec2 q = vec2(p.x / 90.0, (p.z - 20.0) / 85.0);
	float narrow = 1.0 - 0.58 * pow(clamp((p.y - 40.0) / 160.0, 0.0, 1.0), 1.6);
	float wall = smoothstep(0.55, 1.02, length(q) / narrow);
	float t = atan(abs(q.x), q.y) / 2.92;
	float u = (p.y + 40.0 + drop * t * t) / 26.0;
	for (int j = 0; j < 2; j++) {
		float i = floor(u) + float(j);
		if (i < 0.0) continue;
		float on = max(clamp(level - i, 0.0, 1.0), clamp(i - above + 1.0, 0.0, 1.0));
		float dy = (u - i) * 26.0;
		l += on * (wall * 0.95 / (1.0 + dy * dy / 40.0) + 0.10);
	}
	float in_line = exp(-p.x * p.x / (q.y > 0.0 ? 800.0 : 420.0)) * max(smoothstep(0.6, 0.95, abs(q.y) / narrow), smoothstep(165.0, 190.0, p.y));
	l += middle * in_line * min(heart * 2.0, 1.0) * (0.35 + 0.75 * max(dot(n, normalize(vec3(0.0, 60.0, 20.0) - p)), 0.0));
	float d = (length(w - hpos) / k - wave) / 16.0;
	float push = wave_amp * exp(-d * d);
	l = l * (1.0 + push * 1.1) + push * heart * 0.22 * wall;
	return WARM * l;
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
