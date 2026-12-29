shader_type spatial;
render_mode cull_disabled;
// The deeper it is, the less of the ground shows through; at the shore it thins away to nothing.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture;
uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform float unheld = 0.0;          // 1: nothing stands in the western gap, and UV.x says how far down the water has run
uniform float unit = 1.0;            // metres to one unit of depth: small on the table
varying vec3 wp;
varying vec3 lp;
void vertex() { VERTEX.y = mix(VERTEX.y, UV.x, unheld); lp = VERTEX; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float gap_at(vec2 uv, mat4 ip, float z) {
	vec4 v = ip * vec4(uv * 2.0 - 1.0, texture(depth_tex, uv).r, 1.0);
	return (z - v.z / v.w) / unit;
}
void fragment() {
	vec2 u = lp.xz * 0.035;
	float e = 0.02;
	float t = TIME * 0.012;
	float h0 = texture(noise, u + t).r + texture(noise, u * 2.3 - t * 1.6).r;
	float hx = texture(noise, u + vec2(e, 0) + t).r + texture(noise, (u + vec2(e, 0)) * 2.3 - t * 1.6).r;
	float hz = texture(noise, u + vec2(0, e) + t).r + texture(noise, (u + vec2(0, e)) * 2.3 - t * 1.6).r;
	vec3 wn = normalize(vec3((h0 - hx) * 0.3, 1.0, (h0 - hz) * 0.3));
	float slant = max(abs(normalize(wp - CAMERA_POSITION_WORLD).y), 0.12);
	float gap = gap_at(SCREEN_UV, INV_PROJECTION_MATRIX, VERTEX.z);
	vec2 bent = SCREEN_UV + wn.xz * 0.05 * clamp(gap * slant * 0.5, 0.0, 1.0);
	float g2 = gap_at(bent, INV_PROJECTION_MATRIX, VERTEX.z);
	if (g2 < 0.0) { bent = SCREEN_UV; g2 = gap; }        // never bend something nearer into the water
	float deep = max(g2 * slant, 0.0);                    // straight down, roughly
	float shore = smoothstep(0.0, 0.5, gap * slant);
	vec3 see = exp(-deep * vec3(0.75, 0.42, 0.40));
	NORMAL = normalize((VIEW_MATRIX * vec4(mix(vec3(0.0, 1.0, 0.0), wn, shore), 0.0)).xyz);
	EMISSION = texture(screen, bent).rgb * see * mix(1.0, 0.9, shore);
	ALBEDO = vec3(0.028, 0.06, 0.058) * (1.0 - see.g);
	float line = smoothstep(0.35, 0.0, abs(gap * slant - 0.22 - 0.25 * (h0 - 1.0))) * smoothstep(0.95, 1.25, h0 + 0.1);
	ALBEDO = mix(ALBEDO, vec3(0.5, 0.52, 0.5), line * 0.22);
	ROUGHNESS = 0.07;
	SPECULAR = 0.55 * shore;
	ALPHA = smoothstep(0.0, 0.12, gap * slant);
}
