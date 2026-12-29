shader_type spatial;
// Stone and iron inside the chest. The molten light is worked out here instead of with real lights, so it can
// run the whole length of the hall and up every rib for almost nothing. The hall runs towards -z.
uniform vec3 color : source_color = vec3(0.4);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float tile = 0.1;
uniform float rough = 0.9;
uniform float metal = 0.0;
uniform float front = -100.0;      // how far along the hall the ribs have caught
uniform float chan = -100.0;       // how far the metal beside the walkway has run
uniform float heart = 0.0;
uniform vec3 heart_pos = vec3(0.0, 0.0, 24.0);
const vec3 WARM = vec3(1.0, 0.42, 0.13);
varying vec3 wp;
varying vec3 wn;
varying float worn;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	worn = INSTANCE_CUSTOM.x;
}
vec3 glow(vec3 p, vec3 n) {
	float d = -p.z;
	float l = 0.0;
	vec3 v = heart_pos - p;
	float r = length(v);
	l += heart * 1.6 / (1.0 + r * r / 3600.0) * (0.25 + 0.75 * max(dot(n, v / r), 0.0));
	float base = floor(d / 50.0) * 50.0;
	float climb = clamp(abs(p.x) / 282.0, 0.0, 1.0) * 90.0;
	for (int i = 0; i < 2; i++) {
		float zr = base + float(i) * 50.0;
		if (zr < 0.0) continue;
		float on = smoothstep(0.0, 34.0, front - zr - climb);
		float dz = zr - d;
		vec3 dir = normalize(vec3(-sign(p.x) * 9.0, 9.0, -dz));
		l += on * 1.5 / (1.0 + dz * dz / 160.0) * (0.3 + 0.7 * max(dot(n, dir), 0.0));
	}
	vec2 c = vec2(sign(p.x) * 7.0, -2.0) - p.xy;
	float q = length(c);
	l += smoothstep(0.0, 18.0, chan - d) * 1.5 / (1.0 + q * q / 90.0) * (0.25 + 0.75 * max(dot(n.xy, c / max(q, 0.01)), 0.0));
	return WARM * l * (1.0 + 0.07 * sin(TIME * 0.9 + p.z * 0.01));
}
void fragment() {
	vec3 a = abs(wn);
	vec2 uv = a.y > a.x && a.y > a.z ? wp.xz : (a.x > a.z ? wp.zy : wp.xy);
	float k = texture(noise, uv * tile).r * 0.6 + texture(noise, uv * tile * 6.1 + 0.3).r * 0.4;
	vec3 c = color * mix(0.55, 1.4, k) * mix(1.0, 0.45 + 0.4 * k, worn);
	ALBEDO = c;
	ROUGHNESS = rough;
	METALLIC = metal;
	EMISSION = c * glow(wp, normalize(wn));
}
