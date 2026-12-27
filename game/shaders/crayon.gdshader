shader_type canvas_item;
// Soft crayon look for the whole screen (art style A, README section 3).
// Reads what the game drew and adds crayon texture: waxy diagonal streaks, paper specks and a soft, uneven fill.
// Outlines are OFF (outlines = 0): the user found that at a laptop window size (~750 px) they made the text smudgy
// and the small fruit hard to see, and picked "no outlines, just the crayon texture" (23 Dec 2026). The outline code
// is kept, switched off, in case it is wanted again (it then costs 8 more screen reads per pixel).
// The picture shimmers only slightly: the user found 8 changes a second with a bigger wobble too jittery (it hurt to
// look at), and no shimmer at all too still. About 3 small changes a second is the agreed middle.
// Keep the wobble small and long, so things moving on the belt don't ripple as they pass through it.
// Cost: 1 screen read and 1 read of the baked grain per pixel, in half precision where it can be, and only inside the
// round table (crayon_layer.gd). The wobble is worked out at the corners of crayon_layer.gd's grid (vertex()) and
// blended in between, not per pixel. The real table (Mali-G52, 1280 x 1280) has almost no GPU time to spare: on
// 24 Dec 2026 this pass was the last thing keeping the worlds under 57 fps. Measure there before adding anything.

// Switched-off parts, left out of the compiled shader (even switched off by a uniform they cost time on the table).
// Define one to compile it back in, then turn it on with its uniform.
// #define OUTLINES   // crayon outlines (outlines, outline_px, edge_threshold, line_grain, line_tint): 8 more screen reads
// #define ROUGH      // a fine, rough crayon edge (rough_px, rough_scale): 1 more noise read

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform vec4 ink : source_color = vec4(0.29, 0.23, 0.2, 1.0);  // #4A3B33
uniform vec4 paper : source_color = vec4(1.0, 0.98, 0.94, 1.0);
uniform float outlines = 0.0;         // 0 = no outlines (the user's pick), 1 = full crayon outlines
uniform float outline_px = 3.0;       // outline thickness, in game pixels (the table is 1080 across). The user found
                                      // ~4 px on both sides of an edge too thick and 1.8 too thin; 3 is the middle.
uniform float edge_threshold = 0.17;  // how different two colours must be to get a line between them
uniform float wobble_px = 0.3;        // long, slow bends in lines (0.9 looked like bumps along straight edges)
uniform float wobble_scale = 0.006;   // size of the bends (smaller = longer, gentler waves)
uniform float rough_px = 0.0;         // fine, rough crayon edge: lines stay straight overall but are rough up close
uniform float rough_scale = 0.45;     // size of the roughness (bigger = finer)
uniform float boil_fps = 3.0;         // how often the wobble changes (0 = still; don't go much above 3, see above).
                                      // Read by crayon_layer.gd, which moves wob_seed.
uniform float tooth = 0.14;           // strength of the paper specks
uniform float line_grain = 0.5;       // how grainy and broken lines are, like wax skipping over paper (0 = solid)
uniform float line_tint = 0.65;       // outline colour: 0 = one dark brown for all, 1 = a darker shade of each object
uniform float wax = 0.16;             // streaky, waxy colour inside shapes, with paper showing between strokes
uniform float texture_every = 2.0;    // seconds between gentle redraws of the crayon grain and streaks (0 = never).
                                      // The user asked for the texture to jitter "from time to time, not too fast",
                                      // first tried at 1.5 s, then asked for about 2 s. Read by crayon_layer.gd.
uniform float strength = 1.0;         // 0 = off, 1 = full crayon
uniform vec2 shift_px = vec2(0.0);    // set by crayon_layer.gd: where the grain is shifted to now (screen pixels)
uniform vec2 wob_seed = vec2(0.0);    // set by crayon_layer.gd: the wobble's spot in noise_tex (boil_fps times a second)

// Random numbers come from a small texture of random bytes (made once by crayon_layer.gd), not from hashing maths:
// on the table's Mali-G52 the hashing (about 34 hashes per pixel) took ~55 ms a frame at 1280 x 1280, which alone
// held the game at 14 fps. Each channel is an independent random value per texel, so the grain looks the same.
uniform sampler2D noise_tex : filter_linear, repeat_enable;
const float NOISE_N = 256.0;   // noise_tex is NOISE_N x NOISE_N
uniform sampler2D grain_tex : filter_nearest, repeat_enable;   // the baked paper grain (crayon_grain.gdshader)
uniform vec2 grain_size = vec2(1.0);   // grain_tex's size in pixels

// Four independent random values in [0, 1) for the lattice cell containing p (like the old hash(floor(p))).
vec4 hash4(vec2 p) {
	return texture(noise_tex, (floor(p) + 0.5) / NOISE_N);
}

// Smooth value noise, four independent channels, in one texture read: the linear filter blends the 4 corner values,
// and moving the sample point by the smoothstep curve makes the blend smooth like the old noise().
vec4 noise4(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return texture(noise_tex, (i + u + 0.5) / NOISE_N);
}

varying vec2 wob;   // the wobble, worked out at each corner of crayon_layer.gd's grid and blended in between

void vertex() {
	// VERTEX is in game pixels (the crayon layer is not moved or scaled). The bends are very long and gentle
	// (wobble_scale), so working them out every ~40 game pixels and blending looks the same as per pixel.
	wob = textureLod(noise_tex, VERTEX * (wobble_scale / NOISE_N) + wob_seed, 0.0).rg - 0.5;
}

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE;
	// Work in game pixels, so lines keep the same size next to the objects whatever the window or screen size.
	float k = min(1.0 / px.x, 1.0 / px.y) / 1080.0;   // screen pixels per game pixel
	vec2 shift = wob * 2.0 * wobble_px;
#ifdef ROUGH
	vec2 pos = SCREEN_UV / px / k;   // this pixel, in game pixels
	float frame = boil_fps > 0.0 ? floor(TIME * boil_fps) : 0.0;
	vec2 seed = vec2(frame * 17.13, frame * 31.7);
	shift += (noise4(pos * rough_scale + seed * 3.1).ba - 0.5) * 2.0 * rough_px;
#endif
	vec2 uv = SCREEN_UV + shift * k * px;

	mediump vec3 c = texture(screen_tex, uv).rgb;
	mediump float lum = dot(c, vec3(0.3, 0.59, 0.11));
	// Now and then the crayon texture is "redrawn": the grain and streaks move to a new spot on the paper
	// (texture_every; crayon_layer.gd moves shift_px). The grain (specks, streaks, fill, bumps) is baked once into
	// grain_tex by crayon_grain.gdshader, at the screen's own pixel size, and only read here, shifted by whole
	// pixels so it stays sharp.
	mediump vec4 grain = texture(grain_tex, (SCREEN_UV / px + shift_px) / grain_size);

	// Paper tooth: light specks, stronger on bright colours, none on the black outside the table.
	mediump float bright = smoothstep(0.2, 0.35, lum);   // no streaks on the dark outside the table or the robot's screen
	mediump vec3 col = mix(c, paper.rgb, grain.r * tooth * bright);
	// Waxy streaks: crayon strokes go one way (here diagonally), with paper showing a little between them.
	col = mix(col, paper.rgb, wax * grain.g * bright);
	col *= 0.97 + 0.03 * grain.b;   // soft, uneven crayon fill

#ifdef OUTLINES
	vec2 o = outline_px * k * px;
	// The line goes only on the lighter side of an edge, i.e. just outside a shape, so small things (cherries,
	// seeds, eyes) keep their full size. Looking at half and full distance makes the line solid from the shape's
	// edge outwards (with one sample it was a thin line with a gap). Next to something very dark (the robot's
	// screen, about 0.25) there is no line: the dark part is line enough.
	vec2 dirs[4] = {vec2(-1.0, 0.0), vec2(1.0, 0.0), vec2(0.0, -1.0), vec2(0.0, 1.0)};
	float edge = 0.0;
	float darkest = 1.0;
	vec3 shape = ink.rgb;   // the colour of the shape this line outlines
	for (int i = 0; i < 4; i++) {
		for (int j = 1; j <= 2; j++) {
			vec3 nc = texture(screen_tex, uv + dirs[i] * o * (float(j) * 0.5)).rgb;
			float nl = dot(nc, vec3(0.3, 0.59, 0.11));
			darkest = min(darkest, nl);
			float d = distance(c, nc) * step(nl, lum + 0.01);
			if (d > edge) {
				edge = d;
				shape = nc;
			}
		}
	}
	edge *= step(0.33, darkest);
	float line = smoothstep(edge_threshold, edge_threshold + 0.08, edge) * 0.92 * outlines;
	// Crayon skips over the paper's bumps, so lines are grainy and a little broken.
	line *= 1.0 - line_grain * smoothstep(0.55, 1.0, grain.a);
	vec3 line_col = mix(ink.rgb, shape * 0.55, line_tint);   // a darker shade of the object, like a coloured crayon
	col = mix(col, line_col, line * ink.a);
#endif

	if (strength < 1.0) {
		col = mix(texture(screen_tex, SCREEN_UV).rgb, col, strength);
	}
	COLOR = vec4(col, 1.0);
}
