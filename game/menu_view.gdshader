shader_type canvas_item;
// The start menu's background: a camera turning inside a box of six pictures. No 3D is drawn, so it runs on almost anything.
uniform samplerCube view : filter_linear, repeat_disable;
uniform float yaw = 0.0;       // which way it looks; 0 is north, and it grows turning right
uniform float aspect = 1.7778;
uniform float lens = 0.7265;   // tan of half the height of the view: 72 degrees, as in the game

void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * vec2(aspect, -1.0) * lens;
	float c = cos(yaw), s = sin(yaw);
	// z is the other way round from the game's, because cubemaps are left-handed
	vec3 col = textureLod(view, vec3(p.x * c + s, p.y, c - p.x * s), 0.0).rgb;
	// darker behind the words
	float shade = mix(0.62, 0.22, smoothstep(0.0, 1.0, length((UV - 0.5) * vec2(1.35, 1.1))));
	float grain = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) - 0.5;      // too fine to see; keeps the sky free of bands
	COLOR = vec4(mix(col, vec3(0.03, 0.04, 0.047), shade) + grain / 255.0, 1.0);
}
