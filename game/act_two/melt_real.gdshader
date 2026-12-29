shader_type spatial;
render_mode cull_disabled;
// The realistic look for molten metal: a skin that cools, cracks and is carried along, over something far hotter. Same inputs as melt.gdshader.
uniform float len = 1.0;
uniform float lo = 0.0;
uniform float hi = 0.0;
uniform float cool = 0.0;
uniform float set_a = 1.0;         // and this stretch of it is hard, whatever the rest is doing. Off while a is more than b
uniform float set_b = 0.0;
uniform float grain = 0.25;
uniform float power = 5.0;
uniform bool hollow = false;
uniform bool rib = false;
uniform float front = -100.0;
uniform float across = 0.0;        // metres from side to side, if it is known
uniform float speed = 1.0;
uniform bool tank = false;         // it goes all the way round, so it has no edges to cool at, and has to be bright enough to read from anywhere
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D tex_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
// what iron looks like as it gets hotter: 0 is black, 1 is nearly white
vec3 heat(float t) {
	t = clamp(t, 0.0, 1.2);
	vec3 c = mix(vec3(0.0), vec3(0.42, 0.018, 0.001), smoothstep(0.0, 0.3, t));
	c = mix(c, vec3(1.0, 0.11, 0.008), smoothstep(0.25, 0.55, t));
	c = mix(c, vec3(1.0, 0.38, 0.06), smoothstep(0.5, 0.8, t));
	return mix(c, vec3(1.0, 0.72, 0.32), smoothstep(0.78, 1.15, t));
}
float bubbles(vec2 q) { return texture(noise, q).r * 0.55 + texture(noise, q * 2.7 + 0.31).r * 0.3 + texture(noise, q * 7.3 + 0.17).r * 0.15; }
void fragment() {
	float s = UV.x * len;
	float w = max(fwidth(s), 0.0001);
	// the front of it is ragged, not cut straight across
	float rag = (texture(noise, vec2(UV.y * 0.35, TIME * 0.05)).r - 0.5) * 1.6 * min(1.0, len / 8.0) + (abs(UV.y - 0.5) * abs(UV.y - 0.5)) * -1.6 * min(1.0, len / 8.0);
	float b = hi + (hi < len ? rag : 0.0);
	float in_ = smoothstep(lo - w, lo + w, s) * (1.0 - smoothstep(b - w, b + w, s)) * step(lo + 0.001, hi);
	if (hollow && in_ < 0.5) discard;
	float g = grain * 1.5;
	float wide = across > 0.0 ? across * g : 0.6;
	vec2 q = vec2(s * g, (UV.y - 0.5) * wide);
	float mid = tank ? 1.0 : 1.0 - pow(abs(UV.y * 2.0 - 1.0), 2.5);       // it runs fastest down the middle
	float go = TIME * 0.11 * speed * (1.0 - cool);
	float set_ = max(cool, 0.85 * step(set_a, set_b) * smoothstep(set_a - 4.0, set_a, s) * (1.0 - smoothstep(set_b, set_b + 4.0, s)));
	vec2 bend = vec2(texture(noise, q * 0.6 - vec2(go * 0.5, 0.0)).r, texture(noise, q * 0.6 + vec2(0.4 - go * 0.5, 0.7)).r) - 0.5;
	vec2 f = q + bend * 0.35 - vec2(go, 0.0);
	float n = bubbles(f);
	float plate = texture(noise, f * 1.3 + 0.5).r * 0.65 + texture(noise, f * 3.9 + 0.2).r * 0.35;
	float skin = smoothstep(0.46, 0.60, plate + (1.0 - mid) * 0.12) * (tank ? 0.3 : 0.75);       // where a dark skin has formed
	float crack = smoothstep(0.045, 0.0, abs(n - 0.5)) + smoothstep(0.02, 0.0, abs(plate - 0.5)) * 0.6;
	float lip = smoothstep(5.0, 0.0, hi - s) * step(hi, len) * (1.0 - set_);
	float t_run = mix(0.98 - 0.25 * (1.0 - mid) + (n - 0.5) * 0.55, 0.42 + crack * 0.35, skin) + lip * 0.2;
	float t_set = crack * 0.40 * (0.6 + 0.4 * sin(TIME * 0.7 + s)) + 0.10 * (n - 0.35);
	float t = mix(t_run, t_set, smoothstep(0.0, 1.0, set_));
	EMISSION = heat(t) * power * mix(0.25, 1.0, smoothstep(0.2, 0.9, t)) * 1.15 * in_;
	// the skin, and the iron it turns into
	vec2 e = vec2(0.012, 0.0);
	vec2 d = vec2(bubbles(f + e.xy) - n, bubbles(f + e.yx) - n) / e.x;
	vec2 uv = vec2(s, (UV.y - 0.5) * max(across, 1.0)) / 1.6;
	vec3 iron = texture(tex_c, uv).rgb;
	vec3 bn = texture(tex_n, uv).xyz * 2.0 - 1.0;
	float gone = smoothstep(0.35, 1.0, set_);
	ALBEDO = mix(vec3(0.025, 0.02, 0.018), iron * 0.75 * (0.6 + 0.8 * n), gone) * mix(1.0, 0.45, crack * set_);
	METALLIC = mix(0.0, 0.55, gone);
	ROUGHNESS = mix(mix(0.32, 0.75, skin), 0.55 + 0.3 * n, gone);
	SPECULAR = 0.5;
	vec3 a = normalize(dFdx(VERTEX) * dFdy(UV.y) - dFdy(VERTEX) * dFdx(UV.y) + vec3(1e-6));      // along it
	vec3 o = normalize(cross(NORMAL, a));
	vec2 bump = -d * mix(0.10 + 0.10 * skin, 0.05, gone) + bn.xy * gone * 0.9;
	NORMAL = normalize(NORMAL + a * bump.x + o * bump.y);
}
