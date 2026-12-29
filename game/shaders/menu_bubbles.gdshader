shader_type canvas_item;
render_mode blend_premul_alpha;   // the sheet (a viewport) holds colours times alpha
// The menu's world bubbles with the pixel look (menu.gd): each bubble's finished pixel picture (one texel per art
// pixel, made once) glides and turns smoothly at the screen's full size over the pixel view (PixelScreen.top). Its
// pixels move with it, like a sticker sliding, so they never re-step: on the art-pixel grid a turning bubble either
// rippled ("like a wave") or, kept on the grid, jumped a pixel at a time ("shaking"; the user, 29 Dec 2026, picked
// this). Each art pixel stays a solid square; only the one screen pixel on its border blends with the next (as
// pixel.gdshader does for the view), and colours get the view's boost so the bubbles match everything else.
// Things the menu draws over the bubbles still cover them, as with the titles (menu_titles.gdshader).

uniform float saturation = 1.15;   // as pixel.gdshader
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
	vec2 size = vec2(textureSize(TEXTURE, 0));
	vec2 u = UV * size;                          // in art pixels
	vec2 per = max(fwidth(u), vec2(1e-4));       // art pixels per screen pixel (about 0.5 on the table)
	vec2 cell = floor(u);
	vec2 d = u - cell - 0.5;                     // from the art pixel's middle, -0.5 to 0.5
	vec2 edge = max(vec2(0.5) - 0.5 * per, vec2(0.0));   // inside this, the pixel's own colour
	vec2 t = (d - clamp(d, -edge, edge)) / per;          // the border screen pixel: part way to the next pixel
	vec4 c = texture(TEXTURE, (cell + 0.5 + t) / size);  // read blended (linear)
	float l = dot(c.rgb, vec3(0.3, 0.59, 0.11));
	c.rgb = clamp(mix(vec3(l), c.rgb, saturation), 0.0, c.a);
	float k = fade;
	if (distance(world, gear_a) < gear_r || distance(world, gear_b) < gear_r) {
		k = 0.0;
	}
	vec2 q = world - panel_at;
	float cs = cos(panel_rot);
	float sn = sin(panel_rot);
	q = vec2(cs * q.x + sn * q.y, -sn * q.x + cs * q.y);   // into the panel's own frame
	if (abs(q.x) < panel_half.x && abs(q.y) < panel_half.y) {
		k *= 1.0 - panel_k;
	}
	COLOR = c * k;
}
