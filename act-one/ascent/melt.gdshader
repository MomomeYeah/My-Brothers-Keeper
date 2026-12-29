shader_type spatial;
render_mode cull_disabled;
// Molten metal along a path. UV.x runs 0 to 1 over `len` metres, and the stretch from lo to hi is full.
uniform float len = 1.0;
uniform float lo = 0.0;
uniform float hi = 0.0;
uniform float cool = 0.0;          // 1 is set hard, with a little heat left in the cracks
uniform float set_a = 1.0;         // and this stretch of it is hard, whatever the rest is doing. Off while a is more than b
uniform float set_b = 0.0;
uniform float grain = 0.25;        // noise per metre
uniform float power = 5.0;
uniform bool hollow = false;       // show nothing where there is no metal, instead of a dry channel
uniform float speed = 1.0;         // which way it runs, and how fast
uniform bool rib = false;          // the veins on the ribs: driven by `front`, from world position
uniform float front = -100.0;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float s = UV.x * len;
	float a = lo; float b = hi;
	if (rib) { a = -1.0; b = front + wp.z; s = UV.x * 135.0; }
	float w = max(fwidth(s), 0.0001);
	float in_ = smoothstep(a - w, a + w, s) * (1.0 - smoothstep(b - w, b + w, s)) * step(a + 0.001, b);
	if (hollow && in_ < 0.5) discard;
	vec2 q = vec2(s * grain, UV.y * 0.6);
	float run = TIME * 0.12 * speed * (1.0 - cool);
	float set_ = max(cool, 0.85 * step(set_a, set_b) * smoothstep(set_a - 4.0, set_a, s) * (1.0 - smoothstep(set_b, set_b + 4.0, s)));
	float n = texture(noise, q - vec2(run, 0.0)).r * 0.6 + texture(noise, q * 3.1 - vec2(run * 1.7, 0.2)).r * 0.4;
	float cracks = smoothstep(0.06, 0.0, abs(n - 0.5));
	float hot = mix(0.45 + n * 0.9, cracks * 0.35, set_);
	float lip = smoothstep(6.0, 0.0, b - s) * (1.0 - set_);
	vec3 c = mix(vec3(1.0, 0.13, 0.015), vec3(1.0, 0.55, 0.16), clamp(hot - 0.35 + lip * 0.5, 0.0, 1.0));
	ALBEDO = mix(vec3(0.03), vec3(0.13, 0.12, 0.115) * (0.6 + n), set_);
	ROUGHNESS = 0.8;
	EMISSION = c * power * (hot + lip) * in_;
}
