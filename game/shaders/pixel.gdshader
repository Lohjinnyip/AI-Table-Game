shader_type canvas_item;
// The pixel look (pixel_screen.gd): the game, drawn one pixel per art pixel (TEXTURE, 640 x 640 on the table), shown
// on the whole screen with each art pixel a square of `block` x `block` screen pixels (2 x 2 on the table), and the
// colour boost. This pass runs for every screen pixel, so it is one texture read and a few sums (on the table's GPU,
// more work here cost about 15 ms a frame, 29 Dec 2026).
// In a window that isn't a whole number of screen pixels per art pixel, only the one screen pixel on a pixel's border
// blends with the next, so all pixels look the same size (plain nearest pixels come out 1 or 2 screen pixels wide, a
// ragged mosaic that ripples as things move: the user saw a wavy mosaic on the PC, 28 Dec 2026). With a whole number
// (the table) every screen pixel lands on the middle of its art pixel, so nothing blends.

uniform float on = 1.0;             // 0: the pixel look is off: show the game as it is
uniform float block = 2.0;          // screen pixels per art pixel (pixel_screen.gd)
uniform float saturation = 1.15;    // 1 = colours as drawn; more is brighter, more toy-like (the user picked look "F")

void fragment() {
	vec3 col;
	if (on > 0.5) {
		vec2 size = vec2(textureSize(TEXTURE, 0));
		vec2 u = UV * size;                          // in art pixels
		vec2 cell = floor(u);
		vec2 d = u - cell - 0.5;                     // from the art pixel's middle, -0.5 to 0.5
		vec2 edge = vec2(0.5 - 0.5 / block);         // inside this, the pixel's own colour
		vec2 t = (d - clamp(d, -edge, edge)) * block;   // the border screen pixel: part way to the next pixel
		col = texture(TEXTURE, (cell + 0.5 + t) / size).rgb;   // the texture is read blended (linear)
		float l = dot(col, vec3(0.3, 0.59, 0.11));
		col = clamp(mix(vec3(l), col, saturation), 0.0, 1.0);
	} else {
		col = texture(TEXTURE, UV).rgb;
	}
	COLOR = vec4(col, 1.0);
}
