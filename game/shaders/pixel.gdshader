shader_type canvas_item;
// The pixel look, second step (pixel_screen.gd): the game, drawn at full size (TEXTURE), shown on the whole screen in
// square art pixels of `block` x `block` screen pixels (2 x 2 on the table), the same size and grid as the
// characters' pixel art (pixel_art.gd). `art` (pixel_pick.gdshader) holds one pixel per art pixel: its colour (one
// drawn pixel, never a blend: drawing the game small and doubling it blurred edges and text) and whether it holds
// fine detail. Fine detail (letters, small eyes, thin lines) and the art pixels round it are shown at full size, so
// text stays easy to read and small things don't break up (the user, 28 Dec 2026). Also a small colour boost (look
// "F", crisp and brighter) and, with `crisp`, soft edge pixels take the colour of the neighbour they are nearest to.

uniform float on = 1.0;             // 0: the pixel look is off: show the game as it is
uniform float block = 2.0;          // screen pixels per art pixel (pixel_screen.gd)
uniform sampler2D art : filter_nearest;
uniform float saturation = 1.15;    // 1 = colours as drawn; more is brighter, more toy-like
uniform float crisp = 1.0;          // 1 = hard edges: a blended edge pixel takes its nearest neighbour's colour
uniform float crisp_edge = 0.12;    // how different the sides must be to count as an edge
uniform float fine = 1.0;           // 1 = fine detail at full size (0: everything in art pixels)

void fragment() {
	vec3 col;
	if (on > 0.5) {
		ivec2 size = textureSize(TEXTURE, 0);
		ivec2 hi = textureSize(art, 0) - ivec2(1);
		ivec2 cell = ivec2(floor(UV * vec2(size) / block));   // which art pixel
		vec4 c = texelFetch(art, clamp(cell, ivec2(0), hi), 0);
		vec4 n0 = texelFetch(art, clamp(cell + ivec2(-1, 0), ivec2(0), hi), 0);
		vec4 n1 = texelFetch(art, clamp(cell + ivec2(1, 0), ivec2(0), hi), 0);
		vec4 n2 = texelFetch(art, clamp(cell + ivec2(0, -1), ivec2(0), hi), 0);
		vec4 n3 = texelFetch(art, clamp(cell + ivec2(0, 1), ivec2(0), hi), 0);
		if (fine > 0.5 && max(max(c.a, n0.a), max(max(n1.a, n2.a), n3.a)) > 0.5) {
			col = texture(TEXTURE, UV).rgb;   // fine detail, or next to it: as drawn
		} else {
			col = c.rgb;
			if (crisp > 0.0) {
				float spread = max(max(distance(n0.rgb, n1.rgb), distance(n2.rgb, n3.rgb)),
					max(distance(n0.rgb, n2.rgb), distance(n1.rgb, n3.rgb)));
				vec3 best = n0.rgb;
				float bd = distance(col, n0.rgb);
				float dd = distance(col, n1.rgb); if (dd < bd) { bd = dd; best = n1.rgb; }
				dd = distance(col, n2.rgb); if (dd < bd) { bd = dd; best = n2.rgb; }
				dd = distance(col, n3.rgb); if (dd < bd) { bd = dd; best = n3.rgb; }
				col = mix(col, best, step(crisp_edge, spread) * crisp);
			}
		}
		if (saturation != 1.0) {
			float l = dot(col, vec3(0.3, 0.59, 0.11));
			col = clamp(mix(vec3(l), col, saturation), 0.0, 1.0);
		}
	} else {
		col = texture(TEXTURE, UV).rgb;
	}
	COLOR = vec4(col, 1.0);
}
