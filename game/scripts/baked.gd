class_name Baked
extends Node2D
## Draws something once into a texture, then shows only that texture: one draw call a frame instead of hundreds.
##
## Why: on the real table (Mali-G52, 1280 x 1280, 24 Dec 2026) the menu ran at 8 fps because it rebuilt about 42,000
## shapes in GDScript every frame. Things that don't change, or that only move or turn as one piece, can be drawn
## once here and then moved by moving this node. Call rebake() when what it shows changes (a new language, say).
##
## `paint` is called with the CanvasItem to draw on, in game coordinates (the 1080 x 1080 table). Only the part of the
## table inside `area` is kept. This node sits at `origin`, so turning it (rotation) turns the picture round `origin`.
## The texture is made at the screen's real resolution, so it stays as sharp as drawing live.

var paint: Callable
var area: Rect2
var origin: Vector2
## Optional: show only the ring between ring.x and ring.y game pixels from ring_centre (ring.x 0 = a whole disc),
## when the picture has nothing outside it. Each shown pixel costs GPU time on the table, and a full-screen picture
## that is see-through in the middle or the corners still costs every pixel. Set before adding to the tree.
var ring := Vector2.ZERO
var ring_centre := Vector2(540, 540)
## Optional, with `ring`: a second band (inner and outer distance) shown as well, round the same centre.
var ring_also := Vector2.ZERO
var _vp: SubViewport
var _painter: Node2D
var _sprite: Sprite2D
var _shape: Polygon2D   # instead of _sprite, when `ring` is set
var _scale := 1.0


func _init(paint_fn: Callable, area_rect := Rect2(0, 0, 1080, 1080), origin_pos := Vector2.ZERO) -> void:
	paint = paint_fn
	area = area_rect
	origin = origin_pos
	position = origin_pos


func _ready() -> void:
	_vp = SubViewport.new()
	_vp.transparent_bg = true
	_vp.disable_3d = true
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_painter = Node2D.new()
	_painter.draw.connect(func(): paint.call(_painter))
	_vp.add_child(_painter)
	var tex: Texture2D = _vp.get_texture()
	add_child(_vp)
	# The viewport holds colours already multiplied by their alpha (soft edges, see-through shadows): show it
	# that way, or see-through parts come out too dark.
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	if ring.y > 0.0:
		_shape = Polygon2D.new()
		_shape.texture = tex
		_shape.material = mat
		add_child(_shape)
	else:
		_sprite = Sprite2D.new()
		_sprite.centered = false
		_sprite.texture = tex
		_sprite.material = mat
		add_child(_sprite)
	get_viewport().size_changed.connect(rebake)
	rebake()


## Draw it again (on the next frame).
func rebake() -> void:
	if _vp == null:
		return
	var win := get_viewport().get_visible_rect().size   # the game's size (1080 x 1080)
	var screen := Vector2(get_viewport().get_texture().get_size())   # its real pixels
	_scale = maxf(0.25, minf(screen.x / win.x, screen.y / win.y))   # pixels per game pixel
	_vp.size = Vector2i((area.size * _scale).ceil())
	_vp.canvas_transform = Transform2D(0.0, Vector2(_scale, _scale), 0.0, -area.position * _scale)
	if "oversampling_override" in _vp:
		_vp.oversampling_override = _scale   # letters drawn at the real screen size, so they stay sharp
	if _shape != null:
		_lay_out_ring()
	else:
		_sprite.position = area.position - origin
		_sprite.scale = Vector2.ONE / _tex_scale()
	_painter.queue_redraw()
	_vp.render_target_update_mode = SubViewport.UPDATE_ONCE


## Texels of the shown texture per game pixel.
func _tex_scale() -> float:
	return _scale


## The ring (or disc) as small triangles, each corner showing the texture's pixel under it; ring_also too.
func _lay_out_ring() -> void:
	var n := 96
	var pts := PackedVector2Array()
	var polys := []
	for band in ([ring, ring_also] if ring_also.y > 0.0 else [ring]):
		var b: Vector2 = band
		var first := pts.size()
		for i in n:
			var d := Vector2.from_angle(i * TAU / n)
			pts.append(ring_centre + d * b.y)
			if b.x > 0.0:
				pts.append(ring_centre + d * b.x)
		if b.x <= 0.0:
			pts.append(ring_centre)
		for i in n:
			var j := (i + 1) % n
			if b.x > 0.0:
				polys.append(PackedInt32Array([first + i * 2, first + j * 2, first + j * 2 + 1]))
				polys.append(PackedInt32Array([first + i * 2, first + j * 2 + 1, first + i * 2 + 1]))
			else:
				polys.append(PackedInt32Array([first + i, first + j, first + n]))
	var uv := PackedVector2Array()
	var local := PackedVector2Array()
	for p in pts:
		uv.append((p - area.position) * _tex_scale())   # in texture pixels
		local.append(p - origin)
	_shape.polygon = local
	_shape.uv = uv
	_shape.polygons = polys
