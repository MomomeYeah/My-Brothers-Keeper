shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Cloud filling the low ground: the view ray is walked through a layer of heaped-up vapour, lit from the sun's side.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture;
uniform vec3 air = vec3(0.7);
uniform float sun = 1.0;
uniform vec3 to_sun = vec3(0.0, 1.0, 0.0);
uniform mat4 home = mat4(1.0);          // for a world that turns: all of this is worked out as if it had not
const float TOP = -10.0;
const float DEEP = 26.0;
varying vec3 wp;
void vertex() { wp = (home * MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float heap(vec2 p, float lod) {
	float t = TIME * 0.0006;
	float a = textureLod(noise, p * 0.0011 + t, lod).r;
	float b = textureLod(noise, p * 0.0046 - t * 1.7, lod + 2.0).r;
	float c = textureLod(noise, p * 0.017 + t * 3.0, lod + 4.0).r;
	return clamp((a - 0.32) * 1.7 + (abs(b - 0.5) - 0.12) * 0.9 + (c - 0.5) * 0.22, 0.0, 1.0);       // 0 trough, 1 crest
}
void fragment() {
	vec3 eye = (home * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	vec3 d = normalize(wp - eye);
	if (d.y > -0.0004) discard;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_tex, SCREEN_UV).r, 1.0);
	float solid = length(v.xyz / v.w);
	float t0 = max((TOP - eye.y) / d.y, 0.0);
	float t1 = min((TOP - DEEP - eye.y) / d.y, t0 + 900.0);
	float lod = clamp(log2(t0 / 260.0), 0.0, 6.0);
	float st = (t1 - t0) / 22.0;
	float t = t0 + st * 0.5;
	float hit = t1;
	vec3 p = eye + d * t1;
	for (int i = 0; i < 22; i++) {
		vec3 q = eye + d * t;
		float under = TOP - DEEP * (1.0 - heap(q.xz, lod)) - q.y;
		if (under > 0.0) {
			vec3 q0 = q - d * st;
			float u0 = q0.y - (TOP - DEEP * (1.0 - heap(q0.xz, lod)));
			hit = t - st * clamp(under / max(under + u0, 0.001), 0.0, 1.0);
			p = eye + d * hit;
			break;
		}
		t += st;
	}
	float h = heap(p.xz, lod);
	vec2 s = normalize(to_sun.xz + vec2(0.0001));
	float shade = clamp(0.62 + (h - heap(p.xz + s * 45.0, lod)) * 2.4 + (h - heap(p.xz + s * 12.0, lod)) * 1.6, 0.0, 1.25);
	vec3 lit = mix(vec3(0.42, 0.48, 0.58), vec3(1.0, 0.95, 0.87), shade * mix(0.35, 1.0, sun)) * mix(0.62, 1.0, h);
	float glow = pow(max(dot(d, normalize(to_sun)), 0.0), 6.0);
	lit += vec3(0.35, 0.26, 0.15) * glow * sun * h;
	lit *= mix(0.25, 0.92, max(sun, length(air) * 0.4));
	ALBEDO = mix(lit, air, clamp(1.0 - exp(-hit * 0.00042), 0.0, 0.85));
	ALPHA = clamp((solid - hit) / (9.0 + hit * 0.01), 0.0, 1.0);          // thins out against anything standing in it
}
