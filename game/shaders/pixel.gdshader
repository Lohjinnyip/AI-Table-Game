shader_type canvas_item;
// The pixel look, second step (pixel_screen.gd): the game, drawn at full size (TEXTURE), shown on the whole screen in
// square art pixels of `block` x `block` screen pixels (2 x 2 on the table), the same size and grid as the
// characters' pixel art (pixel_art.gd). `art` (pixel_pick.gdshader) holds one finished pixel per art pixel (colour
// picked, edges hardened, colours boosted) and whether it holds fine detail. Fine detail (letters, small eyes, thin
// lines) and the art pixels round it are shown at full size, so text stays easy to read and small things don't break
// up (the user, 28 Dec 2026). This pass runs for every screen pixel, so it only copies: all the colour work is done
// once per art pixel in pixel_pick (doing it here cost about 15 ms a frame on the table, 29 Dec 2026).
// In a window that isn't a whole number of screen pixels per art pixel, pixel borders are blended over one screen
// pixel so all pixels look the same size (the user saw a wavy mosaic on the PC, 28 Dec 2026).

uniform float on = 1.0;             // 0: the pixel look is off: show the game as it is
uniform float block = 2.0;          // screen pixels per art pixel (pixel_screen.gd)
uniform sampler2D art : filter_nearest;
uniform sampler2D art_smooth : filter_linear;   // the same texture, read blended: one read tells if any of 4 holds detail
uniform float saturation = 1.15;    // the colour boost (as pixel_pick's), for fine detail shown as drawn
uniform float fine = 1.0;           // 1 = fine detail at full size (0: everything in art pixels)

void fragment() {
	vec3 col;
	if (on > 0.5) {
		ivec2 size = textureSize(TEXTURE, 0);
		ivec2 hi = textureSize(art, 0) - ivec2(1);
		vec2 u = UV * vec2(size) / block;                    // in art pixels
		ivec2 cell = ivec2(floor(u));
		vec4 c = texelFetch(art, clamp(cell, ivec2(0), hi), 0);
		float detail = c.a;
		if (fine > 0.5) {
			// It or a neighbour holds fine detail: two blended reads, each at the corner shared by 4 art pixels,
			// cover it and the 8 round it but two corners (5 reads before; this pass runs for every screen pixel).
			vec2 asz = vec2(hi + ivec2(1));
			detail = max(detail, max(texture(art_smooth, vec2(cell) / asz).a, texture(art_smooth, vec2(cell + ivec2(1)) / asz).a) * 8.0);
		}
		if (fine > 0.5 && detail > 0.5) {
			col = texture(TEXTURE, UV).rgb;   // fine detail, or next to it: as drawn, with the colour boost
			float l = dot(col, vec3(0.3, 0.59, 0.11));
			col = clamp(mix(vec3(l), col, saturation), 0.0, 1.0);
		} else if (abs(block - round(block)) < 0.01) {
			col = c.rgb;   // a whole number of screen pixels per art pixel (2 on the table): plain square pixels
		} else {
			// Not a whole number (a PC window of another size): plain nearest pixels would come out 1 or 2 screen
			// pixels wide, a ragged mosaic that ripples as things move. Each art pixel stays solid and only the one
			// screen pixel on its border blends with the next, so every pixel looks the same size.
			vec2 b = floor(u - 0.5);
			vec2 t = clamp((u - 0.5 - b - 0.5) * block + 0.5, 0.0, 1.0);
			ivec2 k = ivec2(b);
			vec3 c00 = texelFetch(art, clamp(k, ivec2(0), hi), 0).rgb;
			vec3 c10 = texelFetch(art, clamp(k + ivec2(1, 0), ivec2(0), hi), 0).rgb;
			vec3 c01 = texelFetch(art, clamp(k + ivec2(0, 1), ivec2(0), hi), 0).rgb;
			vec3 c11 = texelFetch(art, clamp(k + ivec2(1, 1), ivec2(0), hi), 0).rgb;
			col = mix(mix(c00, c10, t.x), mix(c01, c11, t.x), t.y);
		}
	} else {
		col = texture(TEXTURE, UV).rgb;
	}
	COLOR = vec4(col, 1.0);
}
