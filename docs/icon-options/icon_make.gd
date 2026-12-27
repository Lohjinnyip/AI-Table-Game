extends Node
## Icon options (scratch). Each option is a background layer and a foreground layer at 432 x 432 (Android adaptive
## icon); saves them and a preview sheet (masked to a circle, at 3 sizes).

const S := 432
var out_dir := "res://icon_out/"
var options := ["face", "table", "apple"]


class Layer extends Node2D:
	var fn: Callable
	func _draw() -> void:
		fn.call(self)


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	var sheet := Image.create(3 * 340 + 40, 3 * 0 + 420, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("f3ece2"))
	for k in options.size():
		var o: String = options[k]
		var bg := await _render(Callable(self, "_bg_" + o), false, o)
		var fg := await _render(Callable(self, "_fg_" + o), true, o)
		bg.save_png(out_dir + o + "_background_432.png")
		fg.save_png(out_dir + o + "_foreground_432.png")
		var full: Image = bg.duplicate()
		full.blend_rect(fg, Rect2i(0, 0, S, S), Vector2i.ZERO)
		var main: Image = full.duplicate()
		main.resize(192, 192, Image.INTERPOLATE_LANCZOS)
		main.save_png(out_dir + o + "_main_192.png")
		# What the launcher shows: the middle 288 px, cut to a circle.
		var shown: Image = full.get_region(Rect2i(72, 72, 288, 288))
		for y in 288:
			for x in 288:
				var d := Vector2(x + 0.5 - 144, y + 0.5 - 144).length()
				var a := clampf(144.0 - d, 0.0, 1.0)
				var c: Color = shown.get_pixel(x, y)
				shown.set_pixel(x, y, Color(c, c.a * a))
		var x0 := 20 + k * 340
		for sz in [[288, 20], [96, 318], [48, 318]]:
			var im: Image = shown.duplicate()
			im.resize(sz[0], sz[0], Image.INTERPOLATE_LANCZOS)
			var px: int = x0 + (0 if sz[0] == 288 else (40 if sz[0] == 96 else 190))
			sheet.blend_rect(im, Rect2i(0, 0, sz[0], sz[0]), Vector2i(px, sz[1] + (0 if sz[0] != 48 else 24)))
	sheet.save_png(out_dir + "sheet.png")
	print("ICON done")
	get_tree().quit()


func _render(fn: Callable, transparent: bool, o: String) -> Image:
	var vp := SubViewport.new()
	vp.size = Vector2i(S * 4, S * 4)   # drawn 4x, then shrunk smoothly (no jagged edges)
	vp.transparent_bg = transparent
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var layer := Layer.new()
	layer.fn = fn
	layer.scale = Vector2.ONE * 4.0
	vp.add_child(layer)
	if transparent:
		_add_robots(layer, o)
	for i in 8:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	img.resize(S, S, Image.INTERPOLATE_LANCZOS)
	vp.queue_free()
	return img


func _robot(parent: Node, at: Vector2, size: float, mood: String, look := Vector2.ZERO) -> void:
	var r: Robot = load("res://scripts/robot.gd").new()
	r.position = at
	r.scale = Vector2.ONE * size
	parent.add_child(r)
	r.set_process(false)
	r._mood = mood
	r._mood_left = 99.0
	r._blink = 2.0
	r._t = 0.0
	r.look_at_pos = look if look != Vector2.ZERO else at + Vector2(0, 60)
	r.queue_redraw()


func _add_robots(layer: Node2D, o: String) -> void:
	match o:
		"face":
			_robot(layer, Vector2(216, 232), 1.18, "happy")
		"table":
			_robot(layer, Vector2(216, 226), 0.5, "happy")
		"apple":
			_robot(layer, Vector2(172, 236), 0.88, "idle", Vector2(330, 236))


# --- backgrounds ---

func _bg_face(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, S, S), Color("9cc9e8"))
	for k in 12:
		var t := k / 12.0
		ci.draw_circle(Vector2(216, 216), 216.0 * (1.0 - t), Color("9cc9e8").lerp(Color("fff4e2"), t * 0.8))


func _bg_table(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, S, S), Color("e0bf94"))
	ci.draw_circle(Vector2(216, 216), 128.0, Color("fffaf2"))
	for i in 16:
		var a := i * TAU / 16.0
		ci.draw_arc(Vector2(216, 216), 136.0, a, a + TAU / 16.0 + 0.01, 12,
			Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 16.0)


func _bg_apple(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, S, S), Color("cfe7c6"))
	for k in 10:
		var t := k / 10.0
		ci.draw_circle(Vector2(216, 216), 216.0 * (1.0 - t), Color("cfe7c6").lerp(Color("fffaf2"), t * 0.7))


# --- foregrounds (the robot is a child node, drawn over these) ---

func _card(ci: CanvasItem, at: Vector2, half: float, kind: String, rot := 0.0, ring := Color.TRANSPARENT) -> void:
	ci.draw_set_transform(at, rot, Vector2.ONE)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.08)
	sb.set_corner_radius_all(int(half * 0.35))
	ci.draw_style_box(sb, Rect2(Vector2(-half, -half) + Vector2(0, half * 0.1), Vector2.ONE * half * 2))
	sb.bg_color = Color("fffaf2")
	if ring.a > 0.0:
		sb.border_color = ring
		sb.set_border_width_all(int(half * 0.12))
	ci.draw_style_box(sb, Rect2(-half, -half, half * 2, half * 2))
	var item := {"kind": kind, "apple": kind.begins_with("apple"), "colour": Color.WHITE, "size": 1.0}
	var k: Dictionary = Items.KINDS[kind]
	if k.has("colours"):
		item["colour"] = k["colours"][0]
	elif k.has("colour"):
		item["colour"] = k["colour"]
	Items.draw(ci, item, Vector2.ZERO, half * 0.62)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _fg_face(_ci: CanvasItem) -> void:
	pass


func _fg_table(ci: CanvasItem) -> void:
	var kinds := ["apple_red", "banana", "grapes", "orange", "pear", "strawberry"]
	for i in 6:
		var a := -PI / 2.0 + i * TAU / 6.0 + PI / 6.0
		_card(ci, Vector2(216, 216) + Vector2.from_angle(a) * 94.0, 22.0, kinds[i], a + PI / 2.0)


func _fg_apple(ci: CanvasItem) -> void:
	_card(ci, Vector2(286, 228), 50.0, "apple_red", 0.12, Color("6fa866"))
