class_name CrayonLayer
extends CanvasLayer
## Puts the soft crayon look (shaders/crayon.gdshader) over everything drawn below it.
## It only changes how things look: touches pass straight through it.
## On a PC, press C to switch it off and on to compare.
##
## Speed (measured on the real table, Mali-G52 at 1280 x 1280, 24 Dec 2026): the crayon pass alone once took ~55 ms a
## frame. Now the paper grain is baked once into a texture (crayon_grain.gdshader, again when the window changes size),
## and the pass covers only the round table, not the dark corners, where it showed nothing anyway.

const SHADER := preload("res://shaders/crayon.gdshader")
const GRAIN_SHADER := preload("res://shaders/crayon_grain.gdshader")
const CENTRE := Vector2(540, 540)
const COVER_R := 548.0   # the table (r 540) and a little past it; every level keeps what matters inside (README 5)
const GRID := 40.0   # game pixels between the mesh's inner corners (see _ready)
const GRAIN_SPARE := 51.0   # game pixels of extra grain, for the shift every texture_every seconds (up to 50)

var _rect: Polygon2D   # the crayon pass, a circle over the table
var _mat: ShaderMaterial
var _grain_vp: SubViewport
var _grain_rect: ColorRect
var _tframe := -1.0


func _ready() -> void:
	layer = 100
	_grain_vp = SubViewport.new()
	_grain_vp.disable_3d = true
	_grain_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_grain_rect = ColorRect.new()
	var gm := ShaderMaterial.new()
	gm.shader = GRAIN_SHADER
	_grain_rect.material = gm
	_grain_vp.add_child(_grain_rect)
	add_child(_grain_vp)
	# The circle is a mesh of small triangles (the rim plus a grid every GRID game pixels inside), so the shader can
	# work out its gentle wobble once per corner (vertex()) instead of once per pixel: cheaper on the table's GPU.
	_rect = Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 96:
		pts.append(CENTRE + Vector2.from_angle(i * TAU / 96.0) * COVER_R)
	var n := int(COVER_R / GRID)
	for y in range(-n, n + 1):
		for x in range(-n, n + 1):
			var p := Vector2(x, y) * GRID
			if p.length() < COVER_R - GRID * 0.5:
				pts.append(CENTRE + p)
	var tris := Geometry2D.triangulate_delaunay(pts)
	var polys := []
	for t in range(0, tris.size(), 3):
		polys.append(PackedInt32Array([tris[t], tris[t + 1], tris[t + 2]]))
	_rect.polygon = pts
	_rect.polygons = polys
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_mat.set_shader_parameter("noise_tex", noise_texture())
	_mat.set_shader_parameter("grain_tex", _grain_vp.get_texture())
	_rect.material = _mat
	add_child(_rect)
	get_viewport().size_changed.connect(_bake_grain)
	_bake_grain()


## Bakes the grain at the screen's own pixel size, so each grain texel is one screen pixel (sharp, like before).
func _bake_grain() -> void:
	var game := get_viewport().get_visible_rect().size   # 1080 x 1080
	var screen := Vector2(get_window().size)
	var k := maxf(0.25, minf(screen.x / game.x, screen.y / game.y))   # screen pixels per game pixel
	var size := Vector2i(((game + Vector2.ONE * GRAIN_SPARE) * k).ceil())
	_grain_vp.size = size
	_grain_rect.size = Vector2(size)
	var gm := _grain_rect.material as ShaderMaterial
	gm.set_shader_parameter("size_px", Vector2(size))
	gm.set_shader_parameter("px_per_game", k)
	_mat.set_shader_parameter("grain_size", Vector2(size))
	_grain_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	_tframe = -1.0   # work the grain's shift out again for the new size


## Things that change only a few times a second are worked out here once, not for every pixel: the wobble's spot
## (boil_fps times a second) and the grain's shift (every texture_every seconds), as in crayon.gdshader.
func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var boil := _default("boil_fps", 3.0)
	var every := _default("texture_every", 2.0)
	var frame := floorf(t * boil) if boil > 0.0 else 0.0
	_mat.set_shader_parameter("wob_seed", Vector2(fmod(frame * 17.13, 256.0), fmod(frame * 31.7, 256.0)) / 256.0)
	var tframe := floorf(t / every) if every > 0.0 else 0.0
	if tframe != _tframe:
		_tframe = tframe
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(int(tframe))
		var k := get_viewport().get_visible_rect().size
		var scale := maxf(0.25, minf(get_window().size.x / k.x, get_window().size.y / k.y))
		_mat.set_shader_parameter("shift_px", (Vector2(rng.randf(), rng.randf()) * 50.0 * scale).floor())


## A uniform's value in crayon.gdshader (its default, unless this layer's material sets it). `fallback` when there
## is no renderer to ask (headless checks).
func _default(uniform_name: String, fallback: float) -> float:
	var v: Variant = _mat.get_shader_parameter(uniform_name)
	if v == null:
		v = RenderingServer.shader_get_parameter_default(SHADER.get_rid(), uniform_name)
	return float(v) if v is float or v is int else fallback


## The shader's random numbers: 256 x 256 texels, each channel an independent random byte (see crayon.gdshader).
## Made once, at the start, from fast random bytes.
static func noise_texture() -> ImageTexture:
	var n := 256
	var img := Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, Crypto.new().generate_random_bytes(n * n * 4))
	return ImageTexture.create_from_image(img)


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_C:
		_rect.visible = not _rect.visible
