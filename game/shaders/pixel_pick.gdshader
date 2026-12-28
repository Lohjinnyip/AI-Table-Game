shader_type canvas_item;
render_mode blend_disabled;   // rgb and the detail flag (a) are written as they are
// The pixel look, first step (pixel_screen.gd): one pixel here for each art pixel. It reads the game, drawn at full
// size (TEXTURE), and gives each art pixel:
//   rgb: the drawn pixel at its corner (never a blend of several, so nothing is blurry);
//   a:   1 if the art pixel holds fine detail, else 0. Fine detail is a line or dot a few screen pixels thin, darker or
//        lighter than what is on both sides of it: the strokes of letters, small eyes, thin lines. Drawn in square
//        art pixels these broke up or disappeared (the user, 28 Dec 2026: "texts dont need to be too pixelated so its
//        not hard to read", "some assest are too small like their eyes to the point its eyes are starting to
//        disappear"), so the screen (pixel.gdshader) shows them at full size instead.

uniform float block = 2.0;         // screen pixels per art pixel
uniform float detail_min = 0.09;   // how much darker or lighter than both sides a thin line must be

float lum(vec3 c) {
	return dot(c, vec3(0.3, 0.59, 0.11));
}

// How much pixel (i, j) of the art pixel's 2 x 2 stands out as part of a thin line or dot (2 to 5 screen pixels
// across), 0 if it doesn't. `hr`: brightness along its two rows (x from -3 to 4); `vc`: down its two columns.
float thin(float hr[16], float vc[16], int i, int j) {
	float c = hr[j * 8 + i + 3];
	float best = 0.0;
	for (int d = 2; d <= 3; d++) {
		float l = hr[j * 8 + i + 3 - d] - c;
		float r = hr[j * 8 + i + 3 + d] - c;
		float u = vc[i * 8 + j + 3 - d] - c;
		float w = vc[i * 8 + j + 3 + d] - c;
		if (l * r > 0.0) { best = max(best, min(abs(l), abs(r))); }   // both sides lighter, or both darker
		if (u * w > 0.0) { best = max(best, min(abs(u), abs(w))); }
	}
	return best;
}

void fragment() {
	ivec2 size = textureSize(TEXTURE, 0);
	ivec2 hi = size - ivec2(1);
	vec2 cell = floor(UV * vec2(size) / block);
	ivec2 b = ivec2(cell * block);
	float hr[16];
	float vc[16];
	for (int k = 0; k < 8; k++) {
		for (int m = 0; m < 2; m++) {
			hr[m * 8 + k] = lum(texelFetch(TEXTURE, clamp(b + ivec2(k - 3, m), ivec2(0), hi), 0).rgb);
			vc[m * 8 + k] = lum(texelFetch(TEXTURE, clamp(b + ivec2(m, k - 3), ivec2(0), hi), 0).rgb);
		}
	}
	float fine = max(max(thin(hr, vc, 0, 0), thin(hr, vc, 1, 0)), max(thin(hr, vc, 0, 1), thin(hr, vc, 1, 1)));
	COLOR = vec4(texelFetch(TEXTURE, clamp(b, ivec2(0), hi), 0).rgb, step(detail_min, fine));
}
