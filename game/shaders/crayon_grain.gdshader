shader_type canvas_item;
// Bakes the crayon paper grain once into a texture (crayon_layer.gd), so crayon.gdshader only has to read it.
// The maths is the crayon shader's original grain (art style A, README section 3), unchanged; doing it every frame
// for every pixel took ~55 ms a frame on the real table's Mali-G52 at 1280 x 1280 (measured 24 Dec 2026).
// Channels: r = paper speck, g = waxy streak, b = soft uneven fill, a = paper bumps (for outlines, if turned on).

uniform vec2 size_px;            // the texture's size, in its own pixels
uniform float px_per_game = 1.0; // texture pixels per game pixel (the screen's scale)

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
			mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void fragment() {
	vec2 tpos = UV * size_px / px_per_game;   // this texel, in game pixels
	float speck = smoothstep(0.72, 0.92, hash(floor(tpos * 0.7)));
	vec2 sp = vec2(tpos.x + tpos.y, tpos.x - tpos.y) * 0.7071;
	float streak = smoothstep(0.55, 0.9, noise(vec2(sp.x * 0.9, sp.y * 0.08)));
	float fill = noise(tpos * 0.35);
	float bumps = hash(floor(tpos * 0.8)) * 0.6 + noise(tpos * 0.25) * 0.4;
	COLOR = vec4(speck, streak, fill, bumps);
}
