class_name PixelArt
extends RefCounted
## Real pixel art for the pixel look (pixel_screen.gd; the user, 28 Dec 2026: "start redrawing the robot"). A picture
## is built pixel by pixel at the table's art size (one pixel here = one art pixel = 2 x 2 screen pixels), from
## simple shapes given in game units: every pixel whose middle is inside a shape takes that shape's colour, so edges
## are hard steps, never blended. Each shape is lit from the top left in a few flat tones (light, base, shadow) and
## gets a one-pixel border on its inside edge in its darkest tone (a soft, coloured outline, like hand-made pixel
## art). Later shapes go over earlier ones, borders and all.
## Built once (while a level opens: GDScript works pixel by pixel, a moment on the table) and kept as a texture.
## Draw it with draw() at exactly ART game units per pixel, on a canvas item that uses layer() (sharp pixels on the
## screen's art-pixel grid, also when the picture moves or turns).

const ART := PixelScreen.ART_PX / float(PixelScreen.GAME.x)   # art pixels per game unit (640 / 1080)
const LIGHT := Vector3(-0.5, -0.62, 0.6)   # towards the light (top left, in front), in a shape's own frame
const SHADER := preload("res://shaders/pixel_art.gdshader")

static var _material: ShaderMaterial        # shared by every pixel art layer (see layer)
static var _material2: ShaderMaterial       # the same for pixel stamps (2 x 2 texels per art pixel; see layer)
static var _material3: ShaderMaterial       # the same for Baked pictures (2 x 2 texels per art pixel, always one)

var size: Vector2i                    # pixels
var origin: Vector2                   # where game (0, 0) is, in pixels (the picture's middle)
var img: Image


## A picture `half` game units each side of (0, 0).
func _init(half: Vector2) -> void:
	size = Vector2i(ceili(half.x * ART) * 2 + 2, ceili(half.y * ART) * 2 + 2)
	origin = Vector2(size) / 2.0
	img = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)


## Four tones made from one colour: [light, base, shadow, border]. The border is darker and a little warmer, so
## outlines look soft, not black.
static func tones(base: Color) -> Array:
	var border := base.darkened(0.5)
	border.h = fposmod(border.h - 0.03, 1.0)
	border.s = minf(1.0, border.s * 1.15 + 0.08)
	var light := base.lightened(0.26)
	light.h = fposmod(light.h + 0.01, 1.0)   # light leans warm-yellow, shadow warm-pink: cuter than plain darker
	var shadow := base.darkened(0.12)
	shadow.h = fposmod(shadow.h - 0.02, 1.0)
	shadow.s = minf(1.0, shadow.s * 1.12)
	return [light, base, shadow, border]


## A filled ellipse at `c` (game units), radii rx, ry, turned by `rot`. `t`: tones() (or one Color: flat, no
## border). shine: a small light spot on the top left.
func ellipse(c: Vector2, rx: float, ry: float, t: Variant, rot := 0.0, shine := false) -> void:
	_shape(c, Vector2(rx, ry), rot, t, func(q: Vector2) -> float:
		return q.length_squared(), shine)


## A filled rectangle (game units) with round corners of `radius`.
func rrect(r: Rect2, radius: float, t: Variant, shine := false) -> void:
	var half := r.size / 2.0
	var rad := minf(radius, minf(half.x, half.y))
	_shape(r.get_center(), half, 0.0, t, func(q: Vector2) -> float:
		# q is in -1..1 across the box; work in game units for the corner test.
		var p := Vector2(absf(q.x) * half.x, absf(q.y) * half.y)
		var inner := half - Vector2(rad, rad)
		var d := (p - inner).max(Vector2.ZERO)
		return 0.0 if d == Vector2.ZERO else (d.length() / rad) ** 2, shine)


## A filled circle.
func circle(c: Vector2, r: float, t: Variant, shine := false) -> void:
	ellipse(c, r, r, t, 0.0, shine)


## A box centred on `c`, `w` and `h` each side of it, with round corners (like Mascots._box).
func box(c: Vector2, w: float, h: float, radius: float, t: Variant, shine := false) -> void:
	rrect(Rect2(c - Vector2(w, h), Vector2(w, h) * 2.0), minf(radius, minf(w, h) * 0.75), t, shine)


## A filled polygon (game units), its corners rounded by `round_by` (like Things._soft_poly).
func poly(pts: PackedVector2Array, t: Variant, round_by := 0.0, shine := false) -> void:
	var shape := pts
	if round_by > 0.0:
		var inner := Geometry2D.offset_polygon(pts, -round_by, Geometry2D.JOIN_MITER)
		if not inner.is_empty():
			var out := Geometry2D.offset_polygon(inner[0], round_by, Geometry2D.JOIN_ROUND)
			if not out.is_empty():
				shape = out[0]
	var lo := shape[0]
	var hi := shape[0]
	for p in shape:
		lo = lo.min(p)
		hi = hi.max(p)
	var c := (lo + hi) / 2.0
	var half := ((hi - lo) / 2.0).max(Vector2.ONE)
	_shape(c, half, 0.0, t, func(q: Vector2) -> float:
		return 0.0 if Geometry2D.is_point_in_polygon(c + q * half, shape) else 2.0, shine)


## A thick arc round `c` of radius `r`, from angle a0 to a1, `width` thick.
func arc(c: Vector2, r: float, a0: float, a1: float, width: float, t: Variant) -> void:
	var reach := r + width / 2.0
	_shape(c, Vector2(reach, reach), 0.0, t, func(q: Vector2) -> float:
		var g := q * reach
		if absf(g.length() - r) > width / 2.0:
			return 2.0
		var a := fposmod(g.angle() - a0, TAU)
		return 0.0 if a <= a1 - a0 else 2.0, false)


## A thick line (game units) in one flat colour, with a border in `edge` (or none).
func line(a: Vector2, b: Vector2, width: float, col: Color, edge := Color(0, 0, 0, 0)) -> void:
	var lo := (a.min(b) - Vector2.ONE * width) * ART + origin
	var hi := (a.max(b) + Vector2.ONE * width) * ART + origin
	var inside := {}
	for y in range(maxi(0, floori(lo.y)), mini(size.y, ceili(hi.y) + 1)):
		for x in range(maxi(0, floori(lo.x)), mini(size.x, ceili(hi.x) + 1)):
			var g := (Vector2(x + 0.5, y + 0.5) - origin) / ART
			if Geometry2D.get_closest_point_to_segment(g, a, b).distance_to(g) <= width / 2.0:
				inside[Vector2i(x, y)] = true
	for p in inside:
		var edge_px := edge.a > 0.0 and not (inside.has(p + Vector2i.LEFT) and inside.has(p + Vector2i.RIGHT)
			and inside.has(p + Vector2i.UP) and inside.has(p + Vector2i.DOWN))
		img.set_pixelv(p, edge if edge_px else col)


## Sets one pixel (game units), for small hand-placed details.
func dot(g: Vector2, col: Color) -> void:
	var p := Vector2i((g * ART + origin).floor())
	if p.x >= 0 and p.y >= 0 and p.x < size.x and p.y < size.y:
		img.set_pixelv(p, img.get_pixelv(p).blend(col))


## The picture as a texture.
func texture() -> ImageTexture:
	return ImageTexture.create_from_image(img)


## Makes `ci` a pixel art layer: sharp square pixels on the screen's art-pixel grid (pixel_art.gdshader). `texels`:
## texture texels per art pixel (1 for PixelArt pictures, 2 for pixel stamps, 3 for Baked pictures: 2, always one).
## Stamps and Baked pictures are filtered linearly: the shader finds their edges from how much each texel is covered.
static func layer(ci: CanvasItem, texels := 1) -> void:
	ci.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if texels == 1 else CanvasItem.TEXTURE_FILTER_LINEAR
	ci.material = material(texels)


## The shared pixel art material (for textures with `texels` texels per art pixel; 3: Baked pictures).
static func material(texels := 1) -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = SHADER
		_material2 = ShaderMaterial.new()
		_material2.shader = SHADER
		_material2.set_shader_parameter("texels", 2)
		_material3 = ShaderMaterial.new()
		_material3.shader = SHADER
		_material3.set_shader_parameter("texels", 2)
		_material3.set_shader_parameter("marked", false)
	return _material3 if texels == 3 else (_material2 if texels == 2 else _material)


## Sets how many screen pixels one art pixel is (pixel_screen.gd, when the window changes size).
static func set_block(px: float) -> void:
	material().set_shader_parameter("block", maxf(px, 1.0))
	_material2.set_shader_parameter("block", maxf(px, 1.0))
	_material3.set_shader_parameter("block", maxf(px, 1.0))


## Draws `tex` (made by a PixelArt) centred on `at` in `ci`'s current transform, one pixel per art pixel.
static func draw(ci: CanvasItem, tex: Texture2D, at := Vector2.ZERO) -> void:
	var s := Vector2(tex.get_size()) / ART
	ci.draw_texture_rect(tex, Rect2(at - s / 2.0, s), false)


## Fills one shape. `inside` maps a point in the shape's own frame (scaled to -1..1 across) to a value <= 1 inside.
func _shape(c: Vector2, half: Vector2, rot: float, t: Variant, inside: Callable, shine: bool) -> void:
	var reach := maxf(half.x, half.y) + 1.0
	var lo := (c - Vector2.ONE * reach) * ART + origin
	var hi := (c + Vector2.ONE * reach) * ART + origin
	var flat := t is Color
	var tn: Array = [t, t, t, t] if flat else t
	var pix := {}
	for y in range(maxi(0, floori(lo.y)), mini(size.y, ceili(hi.y) + 1)):
		for x in range(maxi(0, floori(lo.x)), mini(size.x, ceili(hi.x) + 1)):
			var g := (Vector2(x + 0.5, y + 0.5) - origin) / ART - c
			var q := g.rotated(-rot) / half
			var v: float = inside.call(q)
			if v <= 1.0:
				pix[Vector2i(x, y)] = q
	for p in pix:
		var q: Vector2 = pix[p]
		var col: Color = tn[1]
		if not flat:
			var border := not (pix.has(p + Vector2i.LEFT) and pix.has(p + Vector2i.RIGHT) and pix.has(p + Vector2i.UP)
				and pix.has(p + Vector2i.DOWN))
			if border:
				col = tn[3]
			else:
				# Light from the top left: each shape is shaded as if round (a dome over its outline), so the light
				# and shadow follow its shape in a few flat tones.
				var z := sqrt(maxf(0.0, 1.0 - minf(1.0, q.length_squared())))
				var lit := Vector3(q.x, q.y, z).normalized().dot(LIGHT.normalized())
				if lit > 0.8:
					col = tn[0]
				elif lit < 0.22:
					col = tn[2]
				if shine and q.distance_to(Vector2(-0.45, -0.5)) < 0.17:
					col = tn[0].lightened(0.55)
		if col.a < 1.0:
			col = img.get_pixelv(p).blend(col)
		img.set_pixelv(p, col)
