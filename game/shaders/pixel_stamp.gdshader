shader_type canvas_item;
render_mode blend_disabled;
// Pixel art from a drawn picture (stamp.gd, the pixel look; the user, 28 Dec 2026: "go ahead with the pieces in pixel
// art"): every moving picture (pieces, cards, critters, vehicles...) is painted at 2 x 2 texels per art pixel, then
// this second pass turns each 2 x 2 into one art pixel in the robots' style (pixel_art.gd):
//   - the colour most like the rest of the 2 x 2, or a much darker one if there is one (so small eyes, legs and
//     thin dark lines keep at least one art pixel instead of disappearing);
//   - a soft outline one art pixel wide round the shape, in a darker, warmer tone of the colour inside it (not on
//     lines only one art pixel thin: those would turn into a dotted dark line);
//   - each patch of one colour shaded as if round, lit from the top left: light, base and shadow tones. Small dots
//     inside a patch (a pineapple's) don't cut it up; very light patches (cards, paper) aren't shaded, as other
//     things drawn on them would cut them into odd shadows;
//   - see-through parts (soft shadows, glows) stay flat, their see-through-ness in 4 steps.
// The texture painted (TEXTURE) has its colours multiplied by alpha; this pass divides it back out (as the plain
// copy pass does). Stamps sit on their page in even places with gaps between them (stamp.gd), so 2 x 2 blocks line
// up and a shape's neighbours are never another stamp.

const float SAME = 0.12;    // how close two colours must be to count as one patch
const int REACH = 14;       // art pixels looked along for the edge of a patch (for the shading)
const int SKIP = 2;         // art pixels of another colour looked past (small dots inside a patch)
const float SOLID = 0.5;    // alpha from which an art pixel is part of a shape
const float PALE = 0.86;    // patches lighter than this aren't shaded

vec4 un(vec4 t) {
	return t.a > 0.0 ? vec4(t.rgb / t.a, t.a) : vec4(0.0);
}

float lum(vec3 c) {
	return dot(c, vec3(0.3, 0.59, 0.11));
}

// One art pixel from its 2 x 2 texels: rgb (alpha divided out) and the average alpha.
vec4 pick(vec4 a, vec4 b, vec4 c, vec4 d) {
	vec4 t[4] = {un(a), un(b), un(c), un(d)};
	float al = (t[0].a + t[1].a + t[2].a + t[3].a) * 0.25;
	int best = 0;
	float bs = 1e9;
	bool found = false;
	for (int i = 0; i < 4; i++) {
		if (t[i].a < 0.5) { continue; }
		float s = 0.0;
		for (int j = 0; j < 4; j++) {
			if (t[j].a >= 0.5) { s += distance(t[i].rgb, t[j].rgb); }
		}
		if (!found || s < bs) { bs = s; best = i; found = true; }
	}
	if (!found) {   // nothing solid: the most solid texel
		for (int i = 1; i < 4; i++) {
			if (t[i].a > t[best].a) { best = i; }
		}
	}
	vec3 col = t[best].rgb;
	for (int i = 0; i < 4; i++) {   // a much darker solid texel wins: small dark details survive
		if (t[i].a >= 0.5 && lum(t[i].rgb) < lum(col) - 0.3) { col = t[i].rgb; }
	}
	return vec4(col, al);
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

// The tones of PixelArt.tones(): darkened or lightened like Color.darkened / lightened, with the same hue shifts.
vec3 tone(vec3 c, float dark, float light, float hue, float sat_mul, float sat_add) {
	vec3 rgb = c * (1.0 - dark);
	rgb = rgb + (vec3(1.0) - rgb) * light;
	vec3 h = rgb2hsv(rgb);
	h.x = fract(h.x + hue);
	h.y = min(1.0, h.y * sat_mul + sat_add);
	return hsv2rgb(h);
}

void fragment() {
	ivec2 size = textureSize(TEXTURE, 0);
	ivec2 hi = size - ivec2(1);
	ivec2 cell = ivec2(floor(UV * vec2(size))) >> 1;
	#define AT(q) pick(texelFetch(TEXTURE, clamp((q) * 2, ivec2(0), hi), 0), texelFetch(TEXTURE, clamp((q) * 2 + ivec2(1, 0), ivec2(0), hi), 0), texelFetch(TEXTURE, clamp((q) * 2 + ivec2(0, 1), ivec2(0), hi), 0), texelFetch(TEXTURE, clamp((q) * 2 + ivec2(1, 1), ivec2(0), hi), 0))
	vec4 me = AT(cell);
	if (me.a < 0.06) {
		COLOR = vec4(0.0);
	} else if (me.a < SOLID) {
		COLOR = vec4(me.rgb, floor(me.a * 4.0 + 0.5) / 4.0);   // soft shadows and glows: flat, in 4 steps
	} else {
		bool l = AT(cell + ivec2(-1, 0)).a < SOLID;
		bool r = AT(cell + ivec2(1, 0)).a < SOLID;
		bool u = AT(cell + ivec2(0, -1)).a < SOLID;
		bool d = AT(cell + ivec2(0, 1)).a < SOLID;
		bool thin = (l && r) || (u && d);
		vec3 col = me.rgb;
		if ((l || r || u || d) && !thin) {
			col = tone(me.rgb, 0.5, 0.0, -0.03, 1.15, 0.08);   // the outline
		} else if (!thin && lum(me.rgb) < PALE) {
			// How far the patch reaches towards the light (top left) and away from it: where this art pixel sits
			// across it, as on a dome.
			int up = 0;
			int miss = 0;
			for (int k = 1; k <= REACH; k++) {
				vec4 n = AT(cell - ivec2(k, k));
				if (n.a < SOLID) { break; }
				if (distance(n.rgb, me.rgb) > SAME) {
					miss++;
					if (miss > SKIP) { break; }
				} else {
					up = k;
					miss = 0;
				}
			}
			int down = 0;
			miss = 0;
			for (int k = 1; k <= REACH; k++) {
				vec4 n = AT(cell + ivec2(k, k));
				if (n.a < SOLID) { break; }
				if (distance(n.rgb, me.rgb) > SAME) {
					miss++;
					if (miss > SKIP) { break; }
				} else {
					down = k;
					miss = 0;
				}
			}
			float span = float(up + down + 1);
			float t = (float(up) + 0.5) / span;
			if (span >= 5.0) {
				if (t < 0.28) {
					col = tone(me.rgb, 0.0, 0.26, 0.01, 1.0, 0.0);    // light
				} else if (t > 0.74) {
					col = tone(me.rgb, 0.12, 0.0, -0.02, 1.12, 0.0);  // shadow
				}
			}
		}
		COLOR = vec4(col, 1.0);
	}
}
