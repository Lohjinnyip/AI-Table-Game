shader_type canvas_item;
// Pixel art pictures (pixel_art.gd), drawn on the screen's art-pixel grid: each block of `block` x `block` screen
// pixels (2 x 2 on the table) shows one picture pixel, so the picture stays clean square pixels when it moves,
// squashes or turns (smooth sampling made it blurry: the user, 28 Dec 2026).
// Turned pixel art gets stray pixels along its outlines with plain sharp sampling (a ragged, hairy edge). So the
// picture is first enlarged 4 x with Scale2x, twice (a pixel-art enlarger that keeps edges hard and rounds the
// steps of diagonal lines), and each block takes the colour of that enlarged picture under its middle: the idea of
// RotSprite, worked out here for each block instead of on a stored picture.

uniform float block = 2.0;   // screen pixels per art pixel (pixel_screen.gd keeps it up to date)
uniform int texels = 1;      // texture texels per art pixel each way: 1 for PixelArt pictures, 2 for pixel stamps
                             // (stamp.gd stores each art pixel as 2 x 2 texels, in even places) and Baked pictures
uniform bool marked = true;  // with texels = 2: only textures 2 more than a multiple of 4 each way are stamps (below);
                             // false for Baked pictures, which are always one
// With texels = 2 this is the material of an ordinary canvas item that also draws pixel stamps (stamp.gd), so its
// other drawing comes here too: plain shapes (a 1 x 1 white texture) and letters (a font's texture, a power of two
// big). Stamp textures are the only ones 2 more than a multiple of 4 each way (stamp.gd makes them so); anything
// else is drawn as normal (missing that, the robot's smile vanished: 28 Dec 2026).
// Stamps and Baked pictures (texels = 2, made by pixel_stamp.gdshader) are drawn another way: their alpha says how
// much of each texel the shape covers, so the shape's edge is found under each block's middle to within half an art
// pixel, whatever the angle, and the outline (one art pixel, a darker warmer tone of the colour inside) and flat
// shadows are added here, on the screen's grid. Enlarged and turned, an outline made in the picture came out in
// uneven, jagged runs that crawled as things turned (the user, 29 Dec 2026: "not a straight line and instead of
// multiple straight lines combine into one big line that causes the pixel to look wavey and jittery"). This needs
// the canvas item's texture filter to be linear (PixelArt.layer does it); it is also far cheaper than Scale2x.

const float SOLID = 0.5;    // covered this much, a block is part of the shape
const float SHADOW = 0.25;  // covered less than SOLID but at least this much, and nothing empty near: a flat shadow
const float PALE = 0.86;    // shapes lighter than this get a lighter warm outline (cards, paper)

varying vec4 tint;

float lum(vec3 c) {
	return dot(c, vec3(0.3, 0.59, 0.11));
}

vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

vec3 hsv2rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

// The outline's colour for a shape of colour `c` (as pixel_stamp.gdshader's tones): darker and warmer, lighter
// round something very light.
vec3 outline_of(vec3 c) {
	bool pale = lum(c) >= PALE;
	vec3 h = rgb2hsv(c * (pale ? 0.7 : 0.5));
	h.x = fract(h.x - 0.03);
	h.y = min(1.0, h.y * 1.15 + (pale ? 0.12 : 0.08));
	return hsv2rgb(h);
}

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

// Picture pixel `t` from `v`, its texel (read clamped): see-through outside the picture.
vec4 inside(vec4 v, ivec2 t, ivec2 size) {
	return (t.x < 0 || t.y < 0 || t.x >= size.x || t.y >= size.y) ? vec4(0.0) : v;
}

void fragment() {
	vec2 f = FRAGCOORD.xy;
	vec2 off = (floor(f / block) + 0.5) * block - f;   // from this screen pixel to its block's middle
	vec2 dx = dFdx(UV) * block;   // one block across and down, in the picture (worked out here, outside any branch:
	vec2 dy = dFdy(UV) * block;   // a GPU's derivatives aren't reliable inside one that differs from pixel to pixel)
	vec2 uv = UV + dx * (off.x / block) + dy * (off.y / block);
	ivec2 full = textureSize(TEXTURE, 0);
	if (texels > 1 && marked && (full.x % 4 != 2 || full.y % 4 != 2)) {
		COLOR = texture(TEXTURE, UV) * tint;   // not a stamp
	} else if (texels > 1) {
		// A stamp or Baked picture: the shape's edge from how much it covers (linear filtering), the colour of the
		// texel under the block's middle, the outline from the blocks beside it.
		ivec2 hi = full - ivec2(1);
		float m = texture(TEXTURE, uv).a;
		if (m < SHADOW) {
			COLOR = vec4(0.0);   // see-through (most of a big picture): nothing else read
		} else {
			vec4 col = texelFetch(TEXTURE, clamp(ivec2(floor(uv * vec2(full))), ivec2(0), hi), 0);
			bool shadow = m < SOLID;
			if (col.a < SOLID || shadow) {
				// Right on the edge the texel under the middle may be empty (then take the most covered of the 2 x 2
				// the edge was worked out from); a shadow needs to know none of them is empty.
				ivec2 q = ivec2(floor(uv * vec2(full) - 0.5));
				vec4 t00 = texelFetch(TEXTURE, clamp(q, ivec2(0), hi), 0);
				vec4 t10 = texelFetch(TEXTURE, clamp(q + ivec2(1, 0), ivec2(0), hi), 0);
				vec4 t01 = texelFetch(TEXTURE, clamp(q + ivec2(0, 1), ivec2(0), hi), 0);
				vec4 t11 = texelFetch(TEXTURE, clamp(q + ivec2(1, 1), ivec2(0), hi), 0);
				if (col.a < SOLID) {
					vec4 bt = t00;
					if (t10.a > bt.a) { bt = t10; }
					if (t01.a > bt.a) { bt = t01; }
					if (t11.a > bt.a) { bt = t11; }
					col.rgb = bt.rgb;
				}
				// A soft shadow (one flat, even step); not the soft edge of a shape (with an empty texel beside it).
				shadow = shadow && min(min(t00.a, t10.a), min(t01.a, t11.a)) >= 0.2;
				if (m < SOLID && !shadow) {
					col = vec4(0.0);
				}
			}
			if (m >= SOLID) {
				bool l = texture(TEXTURE, uv - dx).a < SOLID;
				bool r = texture(TEXTURE, uv + dx).a < SOLID;
				bool u = texture(TEXTURE, uv - dy).a < SOLID;
				bool d = texture(TEXTURE, uv + dy).a < SOLID;
				bool thin = (l && r) || (u && d);   // a line one block thin: no outline (it would turn into dots)
				COLOR = vec4((l || r || u || d) && !thin ? outline_of(col.rgb) : col.rgb, 1.0) * tint;
			} else {
				COLOR = shadow ? vec4(col.rgb, 0.45) * tint : vec4(0.0);
			}
		}
	} else {
		// A PixelArt picture (one texel per art pixel): the pixel of the 4 x picture under the block's middle.
		// The texture is read directly each time (no array of neighbours: on the table's Mali GPU a local array
		// spills to slow memory for every pixel).
		#define PX(t) inside(texelFetch(TEXTURE, clamp((t), ivec2(0), full - ivec2(1)), 0), (t), full)
		#define X2(q) epx(PX((q) >> 1), PX(((q) >> 1) + ivec2(0, -1)), PX(((q) >> 1) + ivec2(1, 0)), PX(((q) >> 1) + ivec2(-1, 0)), PX(((q) >> 1) + ivec2(0, 1)), (q) - ((q) >> 1) * 2)
		ivec2 p = ivec2(floor(uv * vec2(full) * 4.0));   // the pixel of the 4 x picture (Scale2x twice)
		ivec2 t = p >> 1;
		COLOR = epx(X2(t), X2(t + ivec2(0, -1)), X2(t + ivec2(1, 0)), X2(t + ivec2(-1, 0)), X2(t + ivec2(0, 1)), p - t * 2) * tint;
	}
}
