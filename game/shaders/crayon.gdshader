shader_type canvas_item;
// Soft crayon look for the whole screen (art style A, README section 3).
// Reads what the game drew and adds crayon texture: waxy diagonal streaks, paper specks and a soft, uneven fill.
// Outlines are OFF (outlines = 0): the user found that at a laptop window size (~750 px) they made the text smudgy
// and the small fruit hard to see, and picked "no outlines, just the crayon texture" (23 Dec 2026). The outline code
// is kept, switched off, in case it is wanted again (it then costs 8 more screen reads per pixel).
// The picture shimmers only slightly: the user found 8 changes a second with a bigger wobble too jittery (it hurt to
// look at), and no shimmer at all too still. About 3 small changes a second is the agreed middle.
// Keep the wobble small and long, so things moving on the belt don't ripple as they pass through it.
// Cost: 1 screen read with outlines off (9 with them on) and some hashing per pixel, light enough for a modest Android GPU.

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
uniform float boil_fps = 3.0;         // how often the wobble changes (0 = still; don't go much above 3, see above)
uniform float tooth = 0.14;           // strength of the paper specks
uniform float line_grain = 0.5;       // how grainy and broken lines are, like wax skipping over paper (0 = solid)
uniform float line_tint = 0.65;       // outline colour: 0 = one dark brown for all, 1 = a darker shade of each object
uniform float wax = 0.16;             // streaky, waxy colour inside shapes, with paper showing between strokes
uniform float texture_every = 2.0;    // seconds between gentle redraws of the crayon grain and streaks (0 = never).
                                      // The user asked for the texture to jitter "from time to time, not too fast",
                                      // first tried at 1.5 s, then asked for about 2 s.
uniform float strength = 1.0;         // 0 = off, 1 = full crayon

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
	vec2 px = SCREEN_PIXEL_SIZE;
	// Work in game pixels, so lines keep the same size next to the objects whatever the window or screen size.
	float k = min(1.0 / px.x, 1.0 / px.y) / 1080.0;   // screen pixels per game pixel
	vec2 pos = SCREEN_UV / px / k;   // this pixel, in game pixels
	float frame = boil_fps > 0.0 ? floor(TIME * boil_fps) : 0.0;
	vec2 seed = vec2(frame * 17.13, frame * 31.7);
	vec2 wob = vec2(noise(pos * wobble_scale + seed), noise(pos * wobble_scale + seed + 71.3)) - 0.5;
	vec2 rough = vec2(noise(pos * rough_scale + seed * 3.1), noise(pos * rough_scale + seed * 3.1 + 19.7)) - 0.5;
	vec2 uv = SCREEN_UV + (wob * 2.0 * wobble_px + rough * 2.0 * rough_px) * k * px;

	vec3 c = texture(screen_tex, uv).rgb;
	float lum = dot(c, vec3(0.3, 0.59, 0.11));
	vec2 o = outline_px * k * px;
	// The line goes only on the lighter side of an edge, i.e. just outside a shape, so small things (cherries,
	// seeds, eyes) keep their full size. Looking at half and full distance makes the line solid from the shape's
	// edge outwards (with one sample it was a thin line with a gap). Next to something very dark (the robot's
	// screen, about 0.25) there is no line: the dark part is line enough.
	vec2 dirs[4] = {vec2(-1.0, 0.0), vec2(1.0, 0.0), vec2(0.0, -1.0), vec2(0.0, 1.0)};
	float edge = 0.0;
	float darkest = 1.0;
	vec3 shape = ink.rgb;   // the colour of the shape this line outlines
	for (int i = 0; i < (outlines > 0.0 ? 4 : 0); i++) {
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
	// Now and then the crayon texture is "redrawn": the grain and streaks move to a new spot on the paper.
	float tframe = texture_every > 0.0 ? floor(TIME / texture_every) : 0.0;
	vec2 tpos = pos + vec2(hash(vec2(tframe, 1.3)), hash(vec2(tframe, 7.1))) * 50.0;
	// Crayon skips over the paper's bumps, so lines are grainy and a little broken.
	float bumps = hash(floor(tpos * 0.8)) * 0.6 + noise(tpos * 0.25) * 0.4;
	line *= 1.0 - line_grain * smoothstep(0.55, 1.0, bumps);
	vec3 line_col = mix(ink.rgb, shape * 0.55, line_tint);   // a darker shade of the object, like a coloured crayon

	// Paper tooth: light specks, stronger on bright colours, none on the black outside the table.
	float bright = smoothstep(0.2, 0.35, lum);   // no streaks on the dark outside the table or the robot's screen
	float speck = smoothstep(0.72, 0.92, hash(floor(tpos * 0.7))) * tooth;
	vec3 col = mix(c, paper.rgb, speck * bright);
	// Waxy streaks: crayon strokes go one way (here diagonally), with paper showing a little between them.
	vec2 sp = vec2(tpos.x + tpos.y, tpos.x - tpos.y) * 0.7071;
	float streak = noise(vec2(sp.x * 0.9, sp.y * 0.08));
	col = mix(col, paper.rgb, wax * smoothstep(0.55, 0.9, streak) * bright);
	col *= 0.97 + 0.03 * noise(tpos * 0.35);   // soft, uneven crayon fill
	col = mix(col, line_col, line * ink.a);

	vec3 plain = texture(screen_tex, SCREEN_UV).rgb;
	COLOR = vec4(mix(plain, col, strength), 1.0);
}
