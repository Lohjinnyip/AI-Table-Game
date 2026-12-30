class_name Stamp
extends RefCounted
## A still picture drawn once into a small texture and then shown with one draw command a frame, wherever it goes.
##
## Why: on the real table (Mali-G52, 1280 x 1280, 24 Dec 2026) the worlds ran at 12-25 fps because their moving things
## (wagons, fruit, critters, signs...) were rebuilt from dozens of little shapes in GDScript every frame. A thing that
## only moves, turns or fades as one piece can be a stamp: its shapes are drawn once, then the picture is moved.
## (Scenery that never moves at all goes in BeltLevel's baked scenery instead.)
##
## Stamp.draw(ci, key, half, paint, at, rot): `paint` is a Callable(ci) that draws the picture centred on (0, 0) in game
## pixels, inside the box from -half to +half, and must not call draw_set_transform (use paint_transform). `key` names the picture: the same
## key always means the same picture (put everything that changes how it looks into the key). The texture is made at
## the screen's real resolution, so it stays as sharp as drawing live. Until it is ready (its first frame or two) the
## picture is drawn directly, so it never blinks; whatever drew it that way is redrawn once it is ready, so things
## that only redraw on change (cards, pieces) don't stay on the slow drawing.

const PAD := 3.0          # game pixels of room round the picture, so soft edges are not cut off
const READY_AFTER := 2    # frames until the texture has been drawn
const MAKE_PER_FRAME := 2  # new stamps made in one frame at most, so a burst of new pictures is spread over frames
                           # (the rest draw directly meanwhile)
const PAGE := 1024        # small stamps share pages of this many pixels square (see Page)
const BIG := 400          # a stamp bigger than this (screen pixels, either way) gets its own two viewports instead
const GAP := 2            # pixels between stamps on a page
const FORGET_AFTER := 1200 # frames (~20 s) a stamp may go unused before it is freed, so the cache doesn't keep growing

static var _cache := {}   # key -> Entry
static var _holder: Node
static var _unpremul: Shader
static var _scale := 1.0        # screen pixels per game pixel, worked out once a frame
static var _scale_frame := -1
static var _pending: Array = []   # entries not ready yet that something drew directly (see _check_pending)
static var _made_frame := -1
static var _made_count := 0
static var _more_frame := -1   # the frame allow_more() was called for
static var _more := 0
static var _swept_at := 0
static var _drew_at := {}   # instance id of each canvas item that drew stamps -> the last frame it did (its latest drawing)
static var _page: Page          # the page new small stamps go on
static var _unfinished: Array = []   # entries whose painting nodes are still there (freed once ready)
static var _keep := {}   # keys not freed for being unused (see keep) -> the instance id they are kept for (0: always)
static var _warm: Array = []   # pictures to make on a quiet frame (see warm): [key, half, paint, canvas item id]
static var _warm_keys := {}
static var _paint_xf := Transform2D.IDENTITY   # where a picture being drawn directly sits (see paint_transform)
const WARM_QUIET := 3     # frames with no new stamp before warm() makes one (and between two of them)
static var _clear_mat: ShaderMaterial
static var _unpremul_mat: ShaderMaterial

## The pixel look (pixel_screen.gd; the user, 28 Dec 2026: "go ahead with the pieces in pixel art"): every stamp is
## made as pixel art (pixel_stamp.gdshader): painted at 2 x 2 texels per art pixel, whatever the screen, then each
## 2 x 2 turned into one art pixel with an outline and shading, like the robots. Not these, by the start of their
## key: pictures of words (they must stay easy to read) and soft glows.
const PIXEL_SHADER := preload("res://shaders/pixel_stamp.gdshader")
const PIXEL_PLAIN := ["how to play", "hand ring", "hand dot", "part light", "robot talk", "players ask"]
static var _pixel_mat: ShaderMaterial
static var _pix_page: Page      # the page new small pixel stamps go on (even places, so 2 x 2 blocks line up)


## A page of small stamps (cards, items, robot parts...). Making a stamp with its own viewports cost ~10-15 ms on the
## table (new render targets every time), a stutter whenever new pictures appeared during play (picking up a card
## made one per lift step). On a page, making one only adds a few nodes that paint its spot once; the page's two
## viewports (the same two passes as a big stamp) stay. Stamps on one page also share a texture, so they batch.
class Page:
	var paint: SubViewport   # first pass (inside copy)
	var copy: SubViewport    # second pass: the finished pictures
	var tex: Texture2D
	var x := GAP
	var y := GAP
	var row := 0              # height of the current row
	var size := PAGE          # its texture's size: PAGE, or PAGE + 2 for pixel stamps (see _new_page)
	var live := 0             # entries on this page

	## The top-left of a free spot `px` big, or (-1, -1) when the page is full. Spots are never reused (a page is
	## freed when all its stamps are), so a new spot is always clear.
	func place(px: Vector2i) -> Vector2i:
		if x + px.x + GAP > PAGE:
			x = GAP
			y += row + GAP
			row = 0
		if y + px.y + GAP > PAGE or px.x + 2 * GAP > PAGE:
			return Vector2i(-1, -1)
		var at := Vector2i(x, y)
		x += px.x + GAP
		row = maxi(row, px.y)
		return at

	func redraw() -> void:
		paint.render_target_update_mode = SubViewport.UPDATE_ONCE
		copy.render_target_update_mode = SubViewport.UPDATE_ONCE


class Entry:
	var tex: Texture2D
	var half: Vector2     # the box the picture fits in, PAD included
	var made_at := 0      # Engine.get_frames_drawn() when made
	var scale := 1.0      # screen pixels per game pixel it was made at
	var pix := false      # made as pixel art (see PIXEL_SHADER)
	var first: SubViewport   # the first pass, freed once the picture is finished
	var copy: Sprite2D
	var vp: SubViewport      # the second pass, which holds the finished picture (a big stamp's own)
	var page: Page           # or the page it is on (a small stamp)
	var src := Rect2()       # its pixels in tex
	var uv := Rect2(0, 0, 1, 1)   # the same, as a part of tex (0..1)
	var temp: Array = []     # a small stamp's painting nodes, freed once it is ready
	var waiting: Array[int] = []   # instance ids of canvas items that drew it directly while it wasn't ready
	var used_at := 0      # the last frame it was drawn
	var users := {}       # instance id of each canvas item that drew it -> the frame it did

	func ready() -> bool:
		return Engine.get_frames_drawn() - made_at >= READY_AFTER


## Draws the stamp `key` at `at`, turned by `rot` (radians), stretched by `size` (x and y) and tinted by `modulate`.
## Leaves the canvas item's transform reset afterwards.
static func draw(ci: CanvasItem, key: String, half: Vector2, paint: Callable, at: Vector2, rot := 0.0,
		modulate := Color.WHITE, size := Vector2.ONE) -> void:
	draw_xf(ci, key, half, paint, Transform2D(rot, size, 0.0, at), modulate)


## For a `paint` Callable that draws part of its picture scaled or turned: `xf` on top of where the picture sits
## (a plain draw_set_transform would lose that while the picture is still drawn directly). IDENTITY goes back.
static func paint_transform(ci: CanvasItem, xf: Transform2D) -> void:
	ci.draw_set_transform_matrix(_paint_xf * xf)


## Like paint_transform, but what follows (paint_transform calls too) stays inside `xf` until pop_paint_transform
## is given what this returns (WishCloud: a whole cloud drawn bigger, its picture and all).
static func push_paint_transform(ci: CanvasItem, xf: Transform2D) -> Transform2D:
	var old := _paint_xf
	_paint_xf = old * xf
	ci.draw_set_transform_matrix(_paint_xf)
	return old


static func pop_paint_transform(ci: CanvasItem, old: Transform2D) -> void:
	_paint_xf = old
	ci.draw_set_transform_matrix(old)


## Like draw(), placed by a whole transform (for a picture inside something turned and squashed).
static func draw_xf(ci: CanvasItem, key: String, half: Vector2, paint: Callable, xf: Transform2D,
		modulate := Color.WHITE) -> void:
	var e: Entry = _cache.get(key)
	var screen := _want_scale(ci, key) if e == null or e.pix else _screen_scale(ci)
	var frame := Engine.get_frames_drawn()
	if e == null or not is_equal_approx(e.scale, screen):
		if frame != _made_frame:
			_made_frame = frame
			_made_count = 0
		if _made_count >= MAKE_PER_FRAME + (_more if _more_frame == frame else 0):   # made later: draw it directly for now, and redraw next frame
			ci.draw_set_transform_matrix(xf)
			if modulate.a > 0.999:
				_paint_xf = xf
				paint.call(ci)
				_paint_xf = Transform2D.IDENTITY
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_later(ci)
			return
		_made_count += 1
		e = _make(ci, key, half, paint, screen)
	e.used_at = frame
	var who := ci.get_instance_id()
	e.users[who] = frame
	_drew_at[who] = frame
	ci.draw_set_transform_matrix(xf)
	if e.ready():
		if e.pix and ci.material == null:
			# Shown on the art-pixel grid (PixelArt.layer), so a moving or turning piece keeps clean whole art
			# pixels instead of rippling as the screen cuts it up anew each frame. (Plain shapes this canvas item
			# draws, and its letters, come out as before: see pixel_art.gdshader.)
			PixelArt.layer(ci, 2)
		ci.draw_texture_rect_region(e.tex, Rect2(-e.half, e.half * 2.0), e.src, modulate)
	else:
		if modulate.a > 0.999:   # direct drawing can't be faded: a faded stamp waits for its texture instead
			_paint_xf = xf
			paint.call(ci)
			_paint_xf = Transform2D.IDENTITY
		var id := ci.get_instance_id()
		if not e.waiting.has(id):
			e.waiting.append(id)
			if not _pending.has(e):
				_pending.append(e)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Like draw(), for a picture that is a ring round (0, 0) with nothing outside it: only the ring between radius
## `inner` and `outer` is drawn, so its empty middle costs no GPU time (a big turning ring, like a shelf).
static func draw_ring(ci: CanvasItem, key: String, half: Vector2, paint: Callable, at: Vector2, rot: float,
		inner: float, outer: float, modulate := Color.WHITE) -> void:
	draw_parts(ci, key, half, paint, at, rot, [["ring", inner, outer]], modulate)


## Like draw(), drawing only the parts of the picture that have something in them (each pixel drawn costs GPU time on
## the table, even a see-through one). Each part, round (0, 0) before turning:
##   ["ring", inner, outer]: the ring between two radii.
##   ["spokes", count, from, to, width, first_angle]: `count` straight strips, evenly round, from radius `from` to `to`.
## Parts must not overlap (a pixel drawn twice would be twice as strong where the picture is see-through).
static func draw_parts(ci: CanvasItem, key: String, half: Vector2, paint: Callable, at: Vector2, rot: float,
		parts: Array, modulate := Color.WHITE) -> void:
	var e: Entry = _cache.get(key)
	if e == null or not e.ready():
		draw(ci, key, half, paint, at, rot, modulate)   # makes it (drawn directly until ready)
		return
	e.used_at = Engine.get_frames_drawn()
	var who := ci.get_instance_id()
	e.users[who] = e.used_at
	_drew_at[who] = e.used_at
	var mesh_key := "%s %s %s %s" % [parts, e.half, modulate, e.uv]
	var mesh: Array = _meshes.get(mesh_key, [])
	if mesh.is_empty():   # worked out once per set of parts (and tint)
		var pts := PackedVector2Array()
		var idx := PackedInt32Array()
		# Where a strip meets a ring, both use the same corner points, so no pixel along the join is drawn twice.
		var cuts := {}   # radius -> extra angles a ring with that edge needs
		for part in parts:
			if part[0] == "spokes":
				for r in [part[2], part[3]]:
					var list: Array = cuts.get(r, [])
					for i in part[1]:
						var a: float = part[5] + i * TAU / part[1]
						var da := asin(part[4] / 2.0 / r)
						list.append_array([a - da, a + da])
					cuts[r] = list
		for part in parts:
			if part[0] == "ring":
				var r0: float = part[1]
				var r1: float = part[2]
				var angles := []
				for i in 96:
					angles.append(i * TAU / 96)
				for a in cuts.get(r0, []) + cuts.get(r1, []):
					angles.append(fposmod(a, TAU))
				angles.sort()
				var n := angles.size()
				var o := pts.size()
				for a in angles:
					pts.append(_on_circle(a, r1))
					pts.append(_on_circle(a, r0))
				for i in n:
					var j := (i + 1) % n
					idx.append_array([o + i * 2, o + j * 2, o + j * 2 + 1, o + i * 2, o + j * 2 + 1, o + i * 2 + 1])
			elif part[0] == "spokes":
				var count: int = part[1]
				var r0: float = part[2]
				var r1: float = part[3]
				var width: float = part[4]
				var first: float = part[5]
				for i in count:
					var a := first + i * TAU / count
					var d0 := asin(width / 2.0 / r0)
					var d1 := asin(width / 2.0 / r1)
					var o := pts.size()
					pts.append_array([_on_circle(fposmod(a - d0, TAU), r0), _on_circle(fposmod(a - d1, TAU), r1),
						_on_circle(fposmod(a + d1, TAU), r1), _on_circle(fposmod(a + d0, TAU), r0)])
					idx.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
		var uvs := PackedVector2Array()
		var cols := PackedColorArray()
		for p in pts:
			uvs.append(e.uv.position + (p + e.half) / (e.half * 2.0) * e.uv.size)
			cols.append(modulate)
		mesh = [idx, pts, cols, uvs]
		_meshes[mesh_key] = mesh
	if e.pix and ci.material == null:
		PixelArt.layer(ci, 2)   # on the art-pixel grid, as in draw_xf
	ci.draw_set_transform(at, rot, Vector2.ONE)
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), mesh[0], mesh[1], mesh[2], mesh[3],
		PackedInt32Array(), PackedFloat32Array(), e.tex.get_rid())
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func _on_circle(angle: float, r: float) -> Vector2:
	return Vector2.from_angle(angle) * r


## Whether the stamp `key` has its finished texture (drawing it now costs one draw call).
static func is_ready(key: String) -> bool:
	var e: Entry = _cache.get(key)
	return e != null and e.ready()


## Whether the stamp `key` is made (or being made).
static func has(key: String) -> bool:
	return _cache.has(key)


## Never free the stamp `key` for being unused: for a picture needed now and then during play whose making would be
## a hitch then (a card's lift steps). With `owner`, only while that object is there (then it is forgotten as usual).
## Clear() still frees it.
static func keep(key: String, owner: Object = null) -> void:
	_keep[key] = 0 if owner == null else owner.get_instance_id()


## Lets `n` more new stamps than MAKE_PER_FRAME be made this frame: only while a level opens, where a hitch is
## allowed. Many in one frame cost far less than the same spread over frames, as a page is redrawn once a frame
## however many go on it (54 frames of two took ~4.5 s on the table; 28 Dec 2026).
static func allow_more(n: int) -> void:
	_more_frame = Engine.get_frames_drawn()
	_more = n


## Make the stamp `key` soon, on a quiet frame (no other stamp made for a few frames, one at a time), and keep it
## while `ci` is there, so the moment it is first shown doesn't make it: a card's lifted face, made while the card
## still rests (each card is its own picture, so it can't be made when the level opens). Nothing is drawn now.
static func warm(ci: CanvasItem, key: String, half: Vector2, paint: Callable) -> void:
	if _cache.has(key) or _warm_keys.has(key):
		return
	_warm_keys[key] = true
	_warm.append([key, half, paint, ci.get_instance_id()])


## On a quiet frame, makes the next picture warm() asked for (called before anything draws this frame).
static func _make_warm() -> void:
	var frame := Engine.get_frames_drawn()
	if frame - _made_frame < WARM_QUIET:
		return
	while not _warm.is_empty():
		var w: Array = _warm.pop_front()
		_warm_keys.erase(w[0])
		var ci := instance_from_id(w[3]) as CanvasItem
		if ci == null or not ci.is_inside_tree() or not (w[2] as Callable).is_valid() or _cache.has(w[0]):
			continue
		_made_frame = frame
		_made_count = 1
		_make(ci, w[0], w[1], w[2], _want_scale(ci, w[0]))
		_cache[w[0]].used_at = frame
		keep(w[0], ci)
		return


## Free the stamp `key` now (one whose painting can no longer happen, so it isn't kept half made).
static func forget(key: String) -> void:
	var e: Entry = _cache.get(key)
	if e == null:
		return
	_free(e)
	_cache.erase(key)
	_keep.erase(key)
	_pending.erase(e)


## Whether the stamp `key` is still kept (see keep).
static func _kept(key: String) -> bool:
	if not _keep.has(key):
		return false
	var id: int = _keep[key]
	if id == 0 or is_instance_id_valid(id):
		return true
	_keep.erase(key)
	return false


static var _later_ids: Array[int] = []
static var _to_free: Array[String] = []   # stamps unused for a while, freed a few a frame (see _check_pending)
const FREE_PER_FRAME := 4
static var _meshes := {}   # meshes for draw_parts, by parts (and tint)


## Redraw `ci` next frame (it drew a stamp that wasn't made yet).
static func _later(ci: CanvasItem) -> void:
	var id := ci.get_instance_id()
	if not _later_ids.has(id):
		_later_ids.append(id)


## Once a frame: redraw whatever drew a stamp directly, now that its texture is ready (or now that it can be made),
## and now and then free stamps that haven't been drawn for a while.
static func _check_pending() -> void:
	for e: Entry in _unfinished.duplicate():
		if e.ready():
			_finish(e)
	for id in _later_ids:
		var c := instance_from_id(id) as CanvasItem
		if c != null:
			c.queue_redraw()
	_later_ids.clear()
	_make_warm()
	for e: Entry in _pending.duplicate():
		if not e.ready():
			continue
		for id in e.waiting:
			var ci := instance_from_id(id) as CanvasItem
			if ci != null:
				ci.queue_redraw()
		e.waiting.clear()
		_pending.erase(e)
	var frame := Engine.get_frames_drawn()
	if frame - _swept_at > FORGET_AFTER:
		_swept_at = frame
		for id in _drew_at.keys():
			if not is_instance_id_valid(id):
				_drew_at.erase(id)
		for k in _cache.keys():
			var old: Entry = _cache[k]
			if frame - old.used_at > FORGET_AFTER and old.waiting.is_empty() and not _shown(old) and not _kept(k):
				_to_free.append(k)
	# A few a frame: freeing ~100 at once (and the pages they emptied) was a missed frame on the table (30 Dec 2026).
	var freed := 0
	while not _to_free.is_empty() and freed < FREE_PER_FRAME:
		var k: String = _to_free.pop_back()
		var old: Entry = _cache.get(k)
		if old != null and frame - old.used_at > FORGET_AFTER and old.waiting.is_empty() and not _shown(old) \
				and not _kept(k):
			_free(old)
			_cache.erase(k)
			freed += 1


## Whether something still shows the stamp: a canvas item whose latest drawing drew it (a card that sits still keeps
## showing its stamp without drawing again, so its texture must stay).
static func _shown(e: Entry) -> bool:
	for id in e.users:
		if _drew_at.get(id, -1) == e.users[id]:
			return true
	return false


## Forget every stamp (after a change that alters many pictures at once, like the language).
static func clear() -> void:
	for e: Entry in _cache.values():
		_free(e)
	_cache.clear()
	_to_free.clear()
	_pending.clear()
	_drew_at.clear()
	_warm.clear()
	_warm_keys.clear()
	for pg: Page in [_page, _pix_page]:
		if pg != null and pg.live == 0 and is_instance_valid(pg.copy):
			pg.copy.queue_free()
	_page = null
	_pix_page = null


## A finished picture no longer needs what painted it.
static func _finish(e: Entry) -> void:
	if e.first != null:   # a big stamp's first pass
		e.copy.texture = null
		e.first.queue_free()
		e.first = null
	for n in e.temp:
		if is_instance_valid(n):
			n.queue_free()
	e.temp.clear()
	_unfinished.erase(e)


static func _free(e: Entry) -> void:
	_finish(e)
	if e.page != null:
		e.page.live -= 1
		if e.page.live <= 0 and e.page != _page and e.page != _pix_page and is_instance_valid(e.page.copy):
			e.page.copy.queue_free()   # its first pass is inside it
		e.page = null
	elif is_instance_valid(e.vp):
		e.vp.queue_free()   # the first pass and the copy are inside it


static func count() -> int:
	return _cache.size()


## Whether the stamp `key` is made as pixel art (see PIXEL_SHADER).
static func _pixel(key: String) -> bool:
	if not PixelScreen.on:
		return false
	for k in PIXEL_PLAIN:
		if key.begins_with(k):
			return false
	return true


## Texels per game pixel to make the stamp `key` at: the screen's own, or for pixel art 2 per art pixel.
static func _want_scale(ci: CanvasItem, key: String) -> float:
	return 2.0 * PixelArt.ART if _pixel(key) else _screen_scale(ci)


static func _screen_scale(ci: CanvasItem) -> float:
	var f := Engine.get_frames_drawn()
	if f != _scale_frame:
		_scale_frame = f
		var win := ci.get_viewport().get_visible_rect().size   # the game's size (1080 x 1080)
		var screen := Vector2(ci.get_window().size)
		_scale = maxf(0.25, minf(screen.x / win.x, screen.y / win.y))
	return _scale


## Two passes. The first draws the picture onto a see-through texture, where colours come out multiplied by their
## alpha; the second copies it with the alpha divided back out, so the picture can be drawn with ordinary blending
## among the live drawing. The first pass sits inside the second, so Godot draws it first in the same frame.
static func _make(ci: CanvasItem, key: String, half: Vector2, paint: Callable, scale: float) -> Entry:
	if _holder == null or not is_instance_valid(_holder):
		_holder = Node.new()
		_holder.name = "Stamps"
		ci.get_tree().root.add_child(_holder)
		if not ci.get_tree().process_frame.is_connected(_check_pending):
			ci.get_tree().process_frame.connect(_check_pending)
	if _unpremul == null:
		_unpremul = Shader.new()
		# A see-through texel takes the colour of its most solid neighbour: smoothing the picture as it is drawn
		# mixes neighbouring texels, and black there would show as a dark rim round every stamp.
		_unpremul.code = """shader_type canvas_item;
render_mode blend_disabled;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a <= 0.0) {
		vec4 best = vec4(0.0);
		for (int y = -1; y <= 1; y++) {
			for (int x = -1; x <= 1; x++) {
				vec4 n = texture(TEXTURE, UV + vec2(float(x), float(y)) * TEXTURE_PIXEL_SIZE);
				if (n.a > best.a) { best = n; }
			}
		}
		COLOR = vec4(best.a > 0.0 ? best.rgb / best.a : vec3(0.0), 0.0);
	} else {
		COLOR = vec4(c.rgb / c.a, c.a);
	}
}
"""
	if _pixel_mat == null:
		_pixel_mat = ShaderMaterial.new()
		_pixel_mat.shader = PIXEL_SHADER
	var e := Entry.new()
	e.half = half + Vector2(PAD, PAD)
	e.scale = scale
	e.pix = _pixel(key)
	e.made_at = Engine.get_frames_drawn()
	var px := Vector2i((e.half * 2.0 * scale).ceil())
	if e.pix:   # whole art pixels, and 2 more than a multiple of 4 each way (how pixel_art.gdshader tells a stamp)
		px = (px + Vector2i.ONE) / 2 * 2
		px += Vector2i(2 if px.x % 4 == 0 else 0, 2 if px.y % 4 == 0 else 0)
		e.half = Vector2(px) / scale / 2.0
	e.src = Rect2(Vector2.ZERO, Vector2(px))
	var old: Entry = _cache.get(key)
	if old != null:
		_free(old)
	_cache[key] = e
	_unfinished.append(e)
	if px.x <= BIG and px.y <= BIG:
		_make_on_page(e, px, paint, scale)
		return e
	var second := SubViewport.new()
	second.size = px
	second.transparent_bg = true
	second.disable_3d = true
	second.render_target_update_mode = SubViewport.UPDATE_ONCE
	var first := SubViewport.new()
	first.size = px
	first.transparent_bg = true
	first.disable_3d = true
	first.render_target_update_mode = SubViewport.UPDATE_ONCE
	if "oversampling_override" in first:
		first.oversampling_override = scale   # letters drawn at the real screen size, so they stay sharp
	var painter := Node2D.new()
	painter.position = Vector2(px) / 2.0
	painter.scale = Vector2(scale, scale)
	painter.draw.connect(func(): if paint.is_valid(): paint.call(painter))
	first.add_child(painter)
	second.add_child(first)
	var copy := Sprite2D.new()
	copy.centered = false
	copy.texture = first.get_texture()
	copy.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST   # texel for texel
	if e.pix:
		copy.material = _pixel_mat
	else:
		var mat := ShaderMaterial.new()
		mat.shader = _unpremul
		copy.material = mat
	second.add_child(copy)
	_holder.add_child(second)
	e.first = first
	e.copy = copy
	e.vp = second
	e.tex = second.get_texture()
	return e


## A small stamp: painted once into a free spot on a page (the same two passes, sharing the page's viewports).
static func _make_on_page(e: Entry, px: Vector2i, paint: Callable, scale: float) -> void:
	var at := Vector2i(-1, -1)
	var cur := _pix_page if e.pix else _page
	if cur != null and is_equal_approx(cur.paint.oversampling_override if "oversampling_override" in cur.paint
			else scale, scale):
		at = cur.place(px)
	if at.x < 0:   # a new page (the full one stays while stamps on it are still used)
		var full := cur
		cur = _new_page(scale, e.pix)
		if e.pix:
			_pix_page = cur
		else:
			_page = cur
		if full != null and full.live <= 0 and is_instance_valid(full.copy):
			full.copy.queue_free()
		at = cur.place(px)
	var pg := cur
	pg.live += 1
	e.page = pg
	e.tex = pg.tex
	e.src = Rect2(Vector2(at), Vector2(px))
	e.uv = Rect2(Vector2(at) / pg.size, Vector2(px) / pg.size)
	# The first pass: the spot cleared, then the picture, clipped to the spot so it can't spill onto its neighbours.
	var spot := Control.new()
	spot.position = Vector2(at)
	spot.size = Vector2(px)
	spot.clip_contents = true
	spot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var wipe := ColorRect.new()
	wipe.size = Vector2(px)
	wipe.material = _clear_mat
	wipe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spot.add_child(wipe)
	var painter := Node2D.new()
	painter.position = Vector2(px) / 2.0
	painter.scale = Vector2(scale, scale)
	painter.draw.connect(func(): if paint.is_valid(): paint.call(painter))
	spot.add_child(painter)
	pg.paint.add_child(spot)
	# The second pass: just this spot copied, with the alpha divided back out.
	var copy := Sprite2D.new()
	copy.texture = pg.paint.get_texture()
	copy.region_enabled = true
	copy.region_rect = e.src
	copy.centered = false
	copy.position = Vector2(at)
	copy.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	copy.material = _pixel_mat if e.pix else _unpremul_mat
	pg.copy.add_child(copy)
	e.temp = [spot, copy]
	pg.redraw()


## A pixel page is PAGE + 2 texels square (stamps still fill only PAGE of it): 2 more than a multiple of 4, which
## is how pixel_art.gdshader tells stamp textures from the letters and plain shapes drawn beside them.
static func _new_page(scale: float, pix := false) -> Page:
	if _clear_mat == null:
		var sh := Shader.new()
		sh.code = "shader_type canvas_item;\nrender_mode blend_disabled;\nvoid fragment() { COLOR = vec4(0.0); }\n"
		_clear_mat = ShaderMaterial.new()
		_clear_mat.shader = sh
		_unpremul_mat = ShaderMaterial.new()
		_unpremul_mat.shader = _unpremul
	var pg := Page.new()
	pg.size = PAGE + 2 if pix else PAGE
	pg.copy = SubViewport.new()
	pg.paint = SubViewport.new()
	for vp: SubViewport in [pg.copy, pg.paint]:
		vp.size = Vector2i(pg.size, pg.size)
		vp.transparent_bg = true
		vp.disable_3d = true
		vp.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE   # cleared once; after that each spot is painted once
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	if "oversampling_override" in pg.paint:
		pg.paint.oversampling_override = scale
	pg.copy.add_child(pg.paint)
	_holder.add_child(pg.copy)
	pg.tex = pg.copy.get_texture()
	return pg
