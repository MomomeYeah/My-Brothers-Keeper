shader_type spatial;
render_mode cull_disabled;
// Grass. Either laid on the ground using a map of the valley (red = height, green = how much grass grows there),
// or rooted where it was planted. Each clump has its own distance at which it goes, so there is never an edge.
// INSTANCE_CUSTOM: how much grass the ground needs for it to grow, its tone, and its rank (0 is seen from furthest off).
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D ground : filter_linear, repeat_disable;
uniform vec4 area;                  // x0, z0, width, depth covered by the map
uniform vec3 eye;
uniform vec2 reach = vec2(20.0, 60.0);     // thinning starts, last clump gone
uniform vec2 inner = vec2(0.0);            // closer than this another kind of grass takes over
uniform float spread = 0.0;                // the ones left standing far off grow wider, to cover for the rest
uniform bool rooted = false;
varying float tone;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	float grow = 1.0;
	if (!rooted) {
		vec2 uv = (o.xz - area.xy) / area.zw;
		vec4 g = textureLod(ground, uv, 0.0);
		o.y = g.r - 0.02;
		grow = step(INSTANCE_CUSTOM.x, g.g) * step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
	}
	float d = rooted ? distance(o, eye) : distance(o.xz, eye.xz);
	float last = mix(reach.x, reach.y, pow(1.0 - INSTANCE_CUSTOM.z, 1.0 / 0.6));
	grow *= 1.0 - smoothstep(last * 0.72, last, d);
	if (inner.y > 0.0) { float from = mix(inner.x, inner.y, fract(INSTANCE_CUSTOM.y * 7.31)); grow *= smoothstep(from * 0.7, from, d); }
	vec3 v = (mat3(MODEL_MATRIX) * VERTEX) * grow;
	v.xz *= 1.0 + spread * smoothstep(reach.x, reach.y, d);
	float s = sin(TIME * 1.5 + o.x * 0.15 + o.z * 0.2) * 0.10 + sin(TIME * 3.3 + o.x * 0.8 + v.z * 3.0) * 0.03;
	v.x += s * v.y;
	v.z += s * 0.4 * v.y;
	VERTEX = v + o;
	NORMAL = normalize(mix(vec3(0.0, 1.0, 0.0), mat3(MODEL_MATRIX) * NORMAL, 0.25));
	tone = INSTANCE_CUSTOM.y;
	MODELVIEW_MATRIX = VIEW_MATRIX;
	MODELVIEW_NORMAL_MATRIX = mat3(VIEW_MATRIX);
	if (grow < 0.01) VERTEX = vec3(0.0, -900.0, 0.0);
}
void fragment() {
	vec4 q = texture(tex, UV);
	vec2 w = fwidth(UV) * vec2(textureSize(tex, 0));
	if (q.a < 0.5 / sqrt(max(1.0, max(w.x, w.y)))) discard;
	vec3 c = max(q.rgb, vec3(0.055, 0.065, 0.02));     // no black seed heads
	c *= mix(vec3(0.85, 1.05, 0.7), vec3(1.25, 1.1, 0.75), tone);
	if (rooted) c *= 0.8;
	ALBEDO = c;
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
	BACKLIGHT = c * 0.7;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
