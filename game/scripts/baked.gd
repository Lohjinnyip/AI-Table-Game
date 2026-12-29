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
## Optional, set before adding to the tree: with the pixel look on, make the picture as pixel art (as Stamp does,
## pixel_stamp.gdshader) at one texel per art pixel, and show it on the art-pixel grid (PixelArt.layer), so when
## it turns it moves in clean whole art pixels instead of rippling (the user, 28 Dec 2026: moving things looked "like a
## constant wave", especially the menu's turning rings), with its edges and outline worked out on the screen's grid
## (pixel_art.gdshader; the user, 29 Dec 2026: lines looked like "multiple straight lines combine into one big line").
## Turned, it is drawn at art-pixel size into a view of its own (`_turned`, one pixel per art pixel), which the stage
## then shows upright, a plain copy: the pixel work runs once per art pixel instead of for each of its 2 x 2 screen
## pixels, and a big turned texture is read 4 times less (on the table this picture cost 40% of a frame, 29 Dec 2026).
var pixel_art := false
var _pix := false        # pixel_art, with the pixel look on when made
var _copy: SubViewport   # pixel art: the picture turned into art pixels (one texel each)
var _turned: SubViewport # pixel art: the picture as it is turned now, one pixel per art pixel, the whole table
var _pivot: Node2D       # in _turned: follows this node's place and turn
var _show: Polygon2D     # pixel art: shows _turned on the stage, upright
var _shown_at := Vector2.INF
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
	_pix = pixel_art and PixelScreen.on
	var tex: Texture2D = _vp.get_texture()
	var mat: Material
	if _pix:
		# The painting sits inside the copy, so Godot paints it first in the same frame.
		_copy = SubViewport.new()
		_copy.transparent_bg = true
		_copy.disable_3d = true
		_copy.render_target_update_mode = SubViewport.UPDATE_DISABLED
		_copy.add_child(_vp)
		var conv := Sprite2D.new()
		conv.centered = false
		conv.scale = Vector2(0.5, 0.5)   # each 2 x 2 texels painted becomes one art pixel; its alpha says how much of
		# it the shape covers, so the screen finds smooth edges when it turns (one texel per art pixel: a bigger texture
		# cost the table's GPU too much to read as it turned, 29 Dec 2026)
		conv.texture = _vp.get_texture()
		conv.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var cm := ShaderMaterial.new()
		cm.shader = Stamp.PIXEL_SHADER
		cm.set_shader_parameter("per_texel", false)
		conv.material = cm
		_copy.add_child(conv)
		add_child(_copy)
		tex = _copy.get_texture()
		var tm := PixelArt.material(3).duplicate() as ShaderMaterial
		tm.set_shader_parameter("block", 1.0)   # in _turned, one pixel is one art pixel
		mat = tm
		_turned = SubViewport.new()
		_turned.transparent_bg = true
		_turned.disable_3d = true
		_turned.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(_turned)
		_turned.canvas_transform = Transform2D(0.0, Vector2(PixelArt.ART, PixelArt.ART), 0.0, Vector2.ZERO)
		_pivot = Node2D.new()
		_turned.add_child(_pivot)
		_show = Polygon2D.new()
		_show.top_level = true   # upright, in the stage's own place: only the picture inside _turned turns
		_show.texture = _turned.get_texture()
		_show.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var sm := CanvasItemMaterial.new()
		sm.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA   # _turned holds colours times alpha (shadows)
		_show.material = sm
		add_child(_show)
	else:
		add_child(_vp)
		# The viewport holds colours already multiplied by their alpha (soft edges, see-through shadows): show it
		# that way, or see-through parts come out too dark.
		var cim := CanvasItemMaterial.new()
		cim.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
		mat = cim
	var holder: Node = _pivot if _pix else self
	if ring.y > 0.0:
		_shape = Polygon2D.new()
		_shape.texture = tex
		_shape.material = mat
		holder.add_child(_shape)
	else:
		_sprite = Sprite2D.new()
		_sprite.centered = false
		_sprite.texture = tex
		_sprite.material = mat
		holder.add_child(_sprite)
	if _pix:
		(_shape if _shape != null else _sprite).texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR   # (see PixelArt.layer)
	get_viewport().size_changed.connect(rebake)
	rebake()


## Pixel art: the picture inside _turned follows this node's place and turn; _turned only works while it shows.
func _process(_delta: float) -> void:
	if not _pix:
		return
	var on := is_visible_in_tree()
	_turned.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	if not on:
		return
	var xf := get_global_transform()
	_pivot.transform = xf
	var at := xf * (ring_centre - origin)
	if not at.is_equal_approx(_shown_at):
		_shown_at = at
		_lay_out_show(at)


## The upright shape that shows _turned on the stage: the ring (or disc) round `at`, or the whole table.
func _lay_out_show(at: Vector2) -> void:
	var pts := PackedVector2Array()
	var polys := []
	if ring.y > 0.0:
		var n := 96
		for i in n:
			var d := Vector2.from_angle(i * TAU / n)
			pts.append(at + d * ring.y)
			if ring.x > 0.0:
				pts.append(at + d * ring.x)
		if ring.x <= 0.0:
			pts.append(at)
		for i in n:
			var j := (i + 1) % n
			if ring.x > 0.0:
				polys.append(PackedInt32Array([i * 2, j * 2, j * 2 + 1]))
				polys.append(PackedInt32Array([i * 2, j * 2 + 1, i * 2 + 1]))
			else:
				polys.append(PackedInt32Array([i, j, n]))
	else:
		var w := Vector2(_turned.size) / PixelArt.ART
		pts = PackedVector2Array([Vector2.ZERO, Vector2(w.x, 0), w, Vector2(0, w.y)])
		polys.append(PackedInt32Array([0, 1, 2, 3]))
	var uv := PackedVector2Array()
	for p in pts:
		uv.append(p * PixelArt.ART)   # in _turned's pixels
	_show.polygon = pts
	_show.uv = uv
	_show.polygons = polys


## Draw it again (on the next frame).
func rebake() -> void:
	if _vp == null:
		return
	var win := get_viewport().get_visible_rect().size   # the game's size (1080 x 1080)
	var screen := Vector2(get_window().size)
	_scale = maxf(0.25, minf(screen.x / win.x, screen.y / win.y))   # screen pixels per game pixel
	if _pix:
		_scale = 2.0 * PixelArt.ART   # 2 x 2 texels painted per art pixel, on every screen
	_vp.size = Vector2i((area.size * _scale / 2.0).ceil()) * 2 if _pix else Vector2i((area.size * _scale).ceil())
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
	if _pix:
		_copy.size = _vp.size / 2
		_copy.render_target_update_mode = SubViewport.UPDATE_ONCE
		var game := get_viewport().get_visible_rect().size
		_turned.size = Vector2i((game * PixelArt.ART).ceil())
		_shown_at = Vector2.INF   # laid out again


## Texels of the shown texture per game pixel.
func _tex_scale() -> float:
	return _scale / 2.0 if _pix else _scale


## The ring (or disc) as small triangles, each corner showing the texture's pixel under it.
func _lay_out_ring() -> void:
	var n := 96
	var pts := PackedVector2Array()
	var polys := []
	for i in n:
		var d := Vector2.from_angle(i * TAU / n)
		pts.append(ring_centre + d * ring.y)
		if ring.x > 0.0:
			pts.append(ring_centre + d * ring.x)
	if ring.x <= 0.0:
		pts.append(ring_centre)
	for i in n:
		var j := (i + 1) % n
		if ring.x > 0.0:
			polys.append(PackedInt32Array([i * 2, j * 2, j * 2 + 1]))
			polys.append(PackedInt32Array([i * 2, j * 2 + 1, i * 2 + 1]))
		else:
			polys.append(PackedInt32Array([i, j, n]))
	var uv := PackedVector2Array()
	var local := PackedVector2Array()
	for p in pts:
		uv.append((p - area.position) * _tex_scale())   # in texture pixels
		local.append(p - origin)
	_shape.polygon = local
	_shape.uv = uv
	_shape.polygons = polys
