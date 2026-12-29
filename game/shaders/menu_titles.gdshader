shader_type canvas_item;
render_mode blend_premul_alpha;   // Baked's texture holds colours times alpha
// The menu's world names with the pixel look (menu.gd): drawn smooth at the screen's full size, over the pixel view
// (PixelScreen.top; the user, 29 Dec 2026: art size, "keep the menu titles smooth"). Things the menu draws over the
// names still cover them: the two gear buttons and the open settings panel cut a hole, and veils over the menu
// (settings, the player picker) fade them (`fade`).

uniform vec2 gear_a = vec2(-1000.0);
uniform vec2 gear_b = vec2(-1000.0);
uniform float gear_r = 34.0;
uniform vec2 panel_at = vec2(-1000.0);   // the open panel's middle, turn, half size and how far it has faded in
uniform float panel_rot = 0.0;
uniform vec2 panel_half = vec2(0.0);
uniform float panel_k = 0.0;
uniform float fade = 1.0;

varying vec2 world;   // in game coordinates

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	float k = fade;
	if (distance(world, gear_a) < gear_r || distance(world, gear_b) < gear_r) {
		k = 0.0;
	}
	vec2 q = world - panel_at;
	float c = cos(panel_rot);
	float s = sin(panel_rot);
	q = vec2(c * q.x + s * q.y, -s * q.x + c * q.y);   // into the panel's own frame
	if (abs(q.x) < panel_half.x && abs(q.y) < panel_half.y) {
		k *= 1.0 - panel_k;
	}
	COLOR = texture(TEXTURE, UV) * k;
}
