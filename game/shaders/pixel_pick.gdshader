shader_type canvas_item;
render_mode blend_disabled;   // rgb and the detail flag (a) are written as they are
// The pixel look, first step (pixel_screen.gd): one pixel here for each art pixel. It reads the game, drawn at full
// size (TEXTURE), and gives each art pixel:
//   rgb: the drawn pixel at its corner (never a blend of several, so nothing is blurry);
//   a:   1 if the art pixel holds fine detail, else 0. Fine detail is a dark line or dot a few screen pixels thin,
//        darker than what is on both sides of it: the strokes of letters, small dark eyes. Drawn in square
//        art pixels these broke up or disappeared (the user, 28 Dec 2026: "texts dont need to be too pixelated so its
//        not hard to read", "some assest are too small like their eyes to the point its eyes are starting to
//        disappear"), so the screen (pixel.gdshader) shows them at full size instead.
// The colour is finished here, once per art pixel (a blended edge pixel takes its nearest neighbour's colour, then
// the colour boost), so the screen pass only copies it: on the table's weak GPU, that work for every screen pixel
// (4 times as many) cost about 15 ms a frame (29 Dec 2026).

uniform float block = 2.0;         // screen pixels per art pixel
uniform float saturation = 1.15;    // 1 = colours as drawn; more is brighter, more toy-like (look "F")
uniform float crisp = 1.0;          // 1 = hard edges: a blended edge pixel takes its nearest neighbour's colour
uniform float crisp_edge = 0.12;    // how different the sides must be to count as an edge
uniform sampler2D stage_smooth : filter_linear;   // the same texture as TEXTURE, read blended (4 pixels in one read)
uniform float detail_min = 0.09;   // how much darker than both sides a thin line must be
uniform float dark_max = 0.55;     // and how dark it must be itself: only dark strokes (letters, small dark eyes)
                                   // stay at full size; light lines (rims, shines, a robot's glowing eyes) are
                                   // pixelated like the rest, and don't flip between the two as things move

float lum(vec3 c) {
	return dot(c, vec3(0.3, 0.59, 0.11));
}

void fragment() {
	ivec2 size = textureSize(TEXTURE, 0);
	ivec2 hi = size - ivec2(1);
	vec2 cell = floor(UV * vec2(size) / block);
	// The first screen pixel inside this art pixel (rounded up: rounded down, a window that isn't a whole number of
	// screen pixels per art pixel sometimes read the art pixel before, which broke outlines into dashes as things
	// moved). The same pixel as before on the table (exactly 2).
	ivec2 b = ivec2(ceil(cell * block - 0.001));
	// Most art pixels are one flat, light colour: they need two reads (the corner pixel, and the 2 x 2 blended in one
	// read); more only near dark lines (fine detail) and edges (crisp). This pass runs for every art pixel, every
	// frame, on the table's weak GPU (it cost 20% of a frame with 16 reads each). No arrays: on the table's Mali GPU
	// they spill to slow memory for every pixel.
	#define AT(q) texelFetch(TEXTURE, clamp((q), ivec2(0), hi), 0).rgb
	#define PAIR(x, y) lum(texture(stage_smooth, vec2(x, y) / vec2(size)).rgb)
	vec3 col = AT(b);   // the colour: the drawn pixel at the corner
	vec2 mid = vec2(b) + 1.0;   // the corner shared by the art pixel's 2 x 2 screen pixels
	vec3 avg = texture(stage_smooth, mid / vec2(size)).rgb;
	// Fine detail: the 2 x 2 holds a thin dark line or dot (2 to 5 screen pixels across): it is darker than both
	// sides, left and right or above and below (each side 2 screen pixels, blended in one read).
	float c = min(lum(col), lum(avg));
	float fine = 0.0;
	if (c < dark_max) {
		float l = PAIR(mid.x - 1.5, mid.y);
		float r = PAIR(mid.x + 2.5, mid.y);
		float u = PAIR(mid.x, mid.y - 1.5);
		float w = PAIR(mid.x, mid.y + 2.5);
		fine = max(min(l, r), min(u, w)) - c;   // both sides lighter: a dark stroke
	}
	// With `crisp`, a blended edge pixel takes the colour of the neighbour it is nearest to (the neighbours' corners,
	// read the same way). Not in a flat 2 x 2 (its corner is no blend; a line one art pixel thin stays itself).
	#define CORNER(dc) AT(ivec2(ceil((cell + (dc)) * block - 0.001)))
	if (crisp > 0.0 && distance(col, avg) > 0.03) {
		vec3 n0 = CORNER(vec2(-1.0, 0.0));
		vec3 n1 = CORNER(vec2(1.0, 0.0));
		vec3 n2 = CORNER(vec2(0.0, -1.0));
		vec3 n3 = CORNER(vec2(0.0, 1.0));
		float spread = max(max(distance(n0, n1), distance(n2, n3)), max(distance(n0, n2), distance(n1, n3)));
		if (spread >= crisp_edge) {
			vec3 best = n0;
			float bd = distance(col, n0);
			float dd = distance(col, n1); if (dd < bd) { bd = dd; best = n1; }
			dd = distance(col, n2); if (dd < bd) { bd = dd; best = n2; }
			dd = distance(col, n3); if (dd < bd) { bd = dd; best = n3; }
			col = mix(col, best, crisp);
		}
	}
	if (saturation != 1.0) {
		float l = lum(col);
		col = clamp(mix(vec3(l), col, saturation), 0.0, 1.0);
	}
	COLOR = vec4(col, step(detail_min, fine));
}
