shader_type canvas_item;
// Game 15's sand tray (scripts/game_free.gd): TEXTURE holds the sand's heights (0.5 = flat), and this shades them
// as soft sand lit from the top left, so grooves, ridges, holes and heaps show. Kept cheap for the table's GPU
// (README "Drawing rule"): four texture reads a pixel, no loops. The robot's cushion in the middle is drawn here too,
// so the middle of the table is drawn once.

uniform vec4 sand : source_color = vec4(0.925, 0.851, 0.69, 1.0);
uniform float texel = 0.0052;      // one height cell, in UV
uniform float cushion_r = 198.0;   // game pixels
uniform float sand_r = 462.0;

const vec3 CUSHION = vec3(0.886, 0.918, 0.933);
const vec3 CUSHION_EDGE = vec3(0.788, 0.839, 0.867);
const vec3 STITCH = vec3(0.682, 0.749, 0.788);

varying vec2 lp;   // game pixels from the table's centre

void vertex() {
	lp = VERTEX - vec2(540.0);
}

void fragment() {
	float d = length(lp);
	if (d < cushion_r + 2.5) {
		vec3 c = CUSHION;
		if (d > cushion_r - 2.5) {
			c = CUSHION_EDGE;
		} else if (abs(d - (cushion_r - 12.0)) < 1.3 && fract(atan(lp.y, lp.x) * 6.3662) < 0.5) {
			c = STITCH;   // 40 short stitches round the cushion
		}
		COLOR = vec4(c, 1.0);
	} else {
		float hl = texture(TEXTURE, UV - vec2(texel, 0.0)).r;
		float hr = texture(TEXTURE, UV + vec2(texel, 0.0)).r;
		float hu = texture(TEXTURE, UV - vec2(0.0, texel)).r;
		float hd = texture(TEXTURE, UV + vec2(0.0, texel)).r;
		float h = (hl + hr + hu + hd) * 0.25;
		// a slope rising to the right or down faces the light (top left): lighter; falling away: darker
		float lit = (hr - hl + hd - hu) * 0.5;
		vec3 c = sand.rgb * (0.84 + 0.32 * h) + vec3(lit * 1.8);
		c *= 1.0 - 0.09 * smoothstep(sand_r - 16.0, sand_r, d);                   // shade by the frame
		c *= 1.0 - 0.08 * (1.0 - smoothstep(cushion_r + 2.5, cushion_r + 14.0, d));   // and round the cushion
		COLOR = vec4(c, 1.0);
	}
}
