shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A sea of cloud, from act one's. `front` is how far out from the head it has been blown away; what was there is heaped up at the edge.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture;
uniform vec3 air = vec3(0.7);
uniform vec3 to_sun = vec3(0.0, 1.0, 0.0);
uniform float front = 0.0;
uniform float fade = 1.0;
uniform float hole = 0.0;              // half the width of an opening in the head, which no cloud gets into
const float TOP = -62.0;
const float DEEP = 120.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float heap(vec2 p, float lod) {
	float t = TIME * 0.0005;
	float a = textureLod(noise, p * 0.00033 + t, lod).r;
	float b = textureLod(noise, p * 0.0013 - t * 1.7, lod + 1.5).r;
	float c = textureLod(noise, p * 0.0052 + t * 3.0, lod + 3.0).r;
	return clamp((a - 0.32) * 1.7 + (abs(b - 0.5) - 0.12) * 0.9 + (c - 0.5) * 0.25, 0.0, 1.0);
}
float roof(vec2 p, float lod) {
	float k = (length(p) - front) / (120.0 + front * 0.05);
	float wall = front > 1.0 ? exp(-k * k) * 55.0 : 0.0;
	return TOP - DEEP * (1.0 - heap(p, lod)) + wall * heap(p * 2.0, lod);
}
void fragment() {
	vec3 eye = CAMERA_POSITION_WORLD;
	vec3 d = normalize(wp - eye);
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_tex, SCREEN_UV).r, 1.0);
	float solid = length(v.xyz / v.w);
	if (d.y > -0.0003) discard;
	float high = TOP + (front > 1.0 ? 55.0 : 0.0);
	float t0 = max((high - eye.y) / d.y, 0.0);
	float gone = 0.0;
	if (front > 1.0) {                                  // the way out of the cleared circle
		float A = dot(d.xz, d.xz); float B = dot(eye.xz, d.xz); float C = dot(eye.xz, eye.xz) - front * front;
		float D = B * B - A * C;
		if (D > 0.0) gone = (-B + sqrt(D)) / max(A, 1e-6);
	}
	t0 = max(t0, gone);
	float foot = TOP - DEEP - 60.0;
	if (eye.y + d.y * t0 < foot) discard;
	float t1 = min((TOP - DEEP - eye.y) / d.y, t0 + 2400.0);
	t1 = max(t1, t0 + 1.0);
	float lod = clamp(log2(t0 / 900.0), 0.0, 6.0);
	float st = (t1 - t0) / 40.0;
	float t = t0 + st * 0.5;
	float hit = t1;
	vec3 p = eye + d * t1;
	for (int i = 0; i < 40; i++) {
		vec3 q = eye + d * t;
		float under = roof(q.xz, lod) - q.y;
		if (under > 0.0) {
			vec3 q0 = q - d * st;
			float u0 = q0.y - roof(q0.xz, lod);
			hit = t - st * clamp(under / max(under + u0, 0.001), 0.0, 1.0);
			p = eye + d * hit;
			break;
		}
		t += st;
	}
	if (max(abs(p.x), abs(p.z)) < hole) discard;
	float h = heap(p.xz, lod);
	vec2 s = normalize(to_sun.xz + vec2(0.0001));
	float shade = clamp(0.62 + (h - heap(p.xz + s * 150.0, lod)) * 2.4 + (h - heap(p.xz + s * 40.0, lod)) * 1.6, 0.0, 1.25);
	vec3 lit = mix(vec3(0.42, 0.48, 0.58), vec3(1.0, 0.94, 0.85), shade) * mix(0.62, 1.0, h);
	lit += vec3(0.35, 0.26, 0.15) * pow(max(dot(d, normalize(to_sun)), 0.0), 6.0) * h;
	ALBEDO = mix(lit * 0.92, air, clamp(1.0 - exp(-hit * 0.00006), 0.0, 0.9));
	ALPHA = clamp((solid - hit) / (14.0 + hit * 0.01), 0.0, 1.0) * fade;
}
