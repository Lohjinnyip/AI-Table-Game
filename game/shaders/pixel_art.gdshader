shader_type canvas_item;
// Pixel art pictures (pixel_art.gd), drawn on the screen's art-pixel grid: each block of `block` x `block` screen
// pixels (2 x 2 on the table) shows one picture pixel, so the picture stays clean square pixels when it moves,
// squashes or turns (smooth sampling made it blurry: the user, 28 Dec 2026).
// Turned pixel art gets stray pixels along its outlines with plain sharp sampling (a ragged, hairy edge). So the
// picture is first enlarged 4 x with Scale2x, twice (a pixel-art enlarger that keeps edges hard and rounds the
// steps of diagonal lines), and each block takes the colour of that enlarged picture under its middle: the idea of
// RotSprite, worked out here for each block instead of on a stored picture.

uniform float block = 2.0;   // screen pixels per art pixel (pixel_screen.gd keeps it up to date)

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

bool same(vec4 a, vec4 b) {
	return all(lessThan(abs(a - b), vec4(0.004)));
}

// Scale2x: the colour of corner `q` (0 or 1 each way) of pixel P, from its neighbours above (A), right (B), left (C)
// and below (D).
vec4 epx(vec4 P, vec4 A, vec4 B, vec4 C, vec4 D, ivec2 q) {
	if (q.x == 0 && q.y == 0) { return (same(C, A) && !same(C, D) && !same(A, B)) ? A : P; }
	if (q.x == 1 && q.y == 0) { return (same(A, B) && !same(A, C) && !same(B, D)) ? B : P; }
	if (q.x == 0) { return (same(D, C) && !same(D, B) && !same(C, A)) ? C : P; }
	return (same(B, D) && !same(B, A) && !same(D, C)) ? D : P;
}

// A picture pixel from `n`, the 5 x 5 picture pixels round pixel `c`.
vec4 at(vec4 n[25], ivec2 c, ivec2 t) {
	ivec2 d = t - c + ivec2(2);
	return n[d.y * 5 + d.x];
}

// One pixel of the picture enlarged 2 x.
vec4 x2(vec4 n[25], ivec2 c, ivec2 p) {
	ivec2 t = p >> 1;
	return epx(at(n, c, t), at(n, c, t + ivec2(0, -1)), at(n, c, t + ivec2(1, 0)), at(n, c, t + ivec2(-1, 0)),
		at(n, c, t + ivec2(0, 1)), p - t * 2);
}

// One pixel of the picture enlarged 4 x (Scale2x of the 2 x picture).
vec4 x4(vec4 n[25], ivec2 c, ivec2 p) {
	ivec2 t = p >> 1;
	return epx(x2(n, c, t), x2(n, c, t + ivec2(0, -1)), x2(n, c, t + ivec2(1, 0)), x2(n, c, t + ivec2(-1, 0)),
		x2(n, c, t + ivec2(0, 1)), p - t * 2);
}

void fragment() {
	vec2 f = FRAGCOORD.xy;
	vec2 off = (floor(f / block) + 0.5) * block - f;   // from this screen pixel to its block's middle
	vec2 uv = UV + dFdx(UV) * off.x + dFdy(UV) * off.y;
	ivec2 size = textureSize(TEXTURE, 0);
	ivec2 p = ivec2(floor(uv * vec2(size) * 4.0));   // the pixel of the 4 x picture under the block's middle
	ivec2 c = p >> 2;                                 // the picture pixel it is in
	vec4 n[25];
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			ivec2 t = c + ivec2(x, y);
			bool outside = t.x < 0 || t.y < 0 || t.x >= size.x || t.y >= size.y;
			n[(y + 2) * 5 + x + 2] = outside ? vec4(0.0) : texelFetch(TEXTURE, t, 0);
		}
	}
	COLOR = x4(n, c, p) * tint;
}
