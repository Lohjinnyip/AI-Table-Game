extends Node2D
## Touch test for the round table.
## Draws the visible circle, shows every touch, and reports frame rate and device info,
## so we can check the real hardware before building the game.

const STILL_SECONDS := 5.0   # a touch that hasn't moved for this long is marked "still" (a cup? an elbow?)
const STILL_RADIUS := 12.0   # pixels a touch may wander and still count as not moving
const LOAD_LEVELS := [0, 300, 1500]   # moving dots drawn each frame, to see how frame rate holds up
const FRAME_WINDOW := 180   # frames kept for the "worst frame" number (about 3 s at 60 fps)
const BUTTON_OFFSET := Vector2(0, 300)
const BUTTON_RADIUS := 70.0

const COLORS := [
	Color("ff6b6b"), Color("ffd93d"), Color("6bcb77"), Color("4d96ff"), Color("c77dff"),
	Color("ff9f45"), Color("2ec4b6"), Color("f15bb5"), Color("9bf6ff"), Color("caffbf"),
]

var touches := {}   # touch index -> {pos, anchor, start, still_since}
var max_touches := 0
var total_touches := 0
var load_index := 0
var dots: Array[Vector3] = []   # x = angle, y = distance from centre, z = speed
var frame_times: Array[float] = []
var font: Font
var device_info := ""


func _ready() -> void:
	font = ThemeDB.fallback_font
	RenderingServer.set_default_clear_color(Color("2a1215"))
	device_info = _read_device_info()


func _read_device_info() -> String:
	var size := DisplayServer.screen_get_size()
	var lines := [
		"Model: %s" % OS.get_model_name(),
		"OS: %s %s" % [OS.get_name(), OS.get_version()],
		"Screen: %d x %d, %d dpi" % [size.x, size.y, DisplayServer.screen_get_dpi()],
		"GPU: %s" % RenderingServer.get_video_adapter_name(),
		"CPU cores: %d" % OS.get_processor_count(),
	]
	var mem := OS.get_memory_info()
	if mem.get("physical", -1) > 0:
		lines.append("RAM: %.1f GB" % (mem["physical"] / 1073741824.0))
	return "\n".join(lines)


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


func _centre() -> Vector2:
	return get_viewport_rect().size / 2.0


func _radius() -> float:
	var s := get_viewport_rect().size
	return minf(s.x, s.y) / 2.0


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			var now := _now()
			touches[t.index] = {"pos": t.position, "anchor": t.position, "start": now, "still_since": now}
			total_touches += 1
			max_touches = maxi(max_touches, touches.size())
			if t.position.distance_to(_centre() + BUTTON_OFFSET) <= BUTTON_RADIUS:
				_next_load()
		else:
			touches.erase(t.index)
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if touches.has(d.index):
			var info: Dictionary = touches[d.index]
			info["pos"] = d.position
			if d.position.distance_to(info["anchor"]) > STILL_RADIUS:
				info["anchor"] = d.position
				info["still_since"] = _now()


func _next_load() -> void:
	load_index = (load_index + 1) % LOAD_LEVELS.size()
	dots.clear()
	var r := _radius()
	for i in LOAD_LEVELS[load_index]:
		dots.append(Vector3(randf() * TAU, randf_range(r * 0.15, r * 0.95), randf_range(-1.5, 1.5)))
	frame_times.clear()


func _process(delta: float) -> void:
	frame_times.append(delta)
	if frame_times.size() > FRAME_WINDOW:
		frame_times.pop_front()
	for i in dots.size():
		dots[i].x += dots[i].z * delta
	queue_redraw()


func _draw() -> void:
	var c := _centre()
	var r := _radius()
	var now := _now()

	# The visible circle. Anything in the dark red corners is hidden on a round screen.
	draw_circle(c, r, Color("101418"))
	for f in [0.25, 0.5, 0.75]:
		draw_arc(c, r * f, 0, TAU, 96, Color(1, 1, 1, 0.08), 2.0)
	draw_arc(c, r - 2, 0, TAU, 128, Color(1, 1, 1, 0.9), 4.0)
	for k in 24:
		var dir := Vector2.from_angle(k * TAU / 24.0)
		var inner := r - (40.0 if k % 6 == 0 else 20.0)
		draw_line(c + dir * inner, c + dir * (r - 4), Color(1, 1, 1, 0.5), 3.0)
	_text("Corners: hidden on a round screen?", Vector2(20, 40), 22, Color(1, 0.6, 0.6, 0.8), HORIZONTAL_ALIGNMENT_LEFT, 400)

	# Load dots.
	for d in dots:
		draw_circle(c + Vector2.from_angle(d.x) * d.y, 5.0, Color(0.5, 0.7, 1.0, 0.5))

	# Centre panel: frame rate, touch counts, device info.
	var worst := 0.0
	for ft in frame_times:
		worst = maxf(worst, ft)
	draw_circle(c + Vector2(0, -60), 230.0, Color(0.06, 0.08, 0.09, 0.85))   # backing so text stays readable over the dots
	var fps := Engine.get_frames_per_second()
	var fps_colour := Color("6bcb77") if fps >= 55 else (Color("ffd93d") if fps >= 30 else Color("ff6b6b"))
	_text("%d fps" % fps, c + Vector2(0, -170), 72, fps_colour)
	_text("Worst frame (last 3 s): %.0f ms" % (worst * 1000.0), c + Vector2(0, -125), 24, Color(1, 1, 1, 0.8))
	_text("Touches now: %d    Most at once: %d    Total: %d" % [touches.size(), max_touches, total_touches], c + Vector2(0, -80), 28, Color.WHITE)
	draw_multiline_string(font, c + Vector2(-300, -30), device_info, HORIZONTAL_ALIGNMENT_CENTER, 600, 22, -1, Color(1, 1, 1, 0.65))

	# Load button.
	var b := c + BUTTON_OFFSET
	draw_circle(b, BUTTON_RADIUS, Color(1, 1, 1, 0.12))
	draw_arc(b, BUTTON_RADIUS, 0, TAU, 64, Color(1, 1, 1, 0.6), 3.0)
	_text("Load", b + Vector2(0, -6), 28, Color.WHITE)
	_text("%d dots" % LOAD_LEVELS[load_index], b + Vector2(0, 26), 22, Color(1, 1, 1, 0.75))

	# Touches.
	for index in touches:
		var info: Dictionary = touches[index]
		var p: Vector2 = info["pos"]
		var still: bool = now - info["still_since"] >= STILL_SECONDS
		var col: Color = Color(0.55, 0.55, 0.55) if still else COLORS[index % COLORS.size()]
		var outside := p.distance_to(c) > r
		draw_line(c, p, Color(col, 0.25), 2.0)
		draw_circle(p, 60.0, Color(col, 0.25))
		draw_arc(p, 60.0, 0, TAU, 48, col, 5.0)
		var label := "#%d  %.0f s" % [index, now - info["start"]]
		if still:
			label += "  still"
		if outside:
			label += "  outside circle"
		_text(label, p + Vector2(0, -78), 26, col)


func _text(s: String, pos: Vector2, size: int, col: Color, align := HORIZONTAL_ALIGNMENT_CENTER, width := 800.0) -> void:
	var x := pos.x - width / 2.0 if align == HORIZONTAL_ALIGNMENT_CENTER else pos.x
	draw_string(font, Vector2(x, pos.y), s, align, width, size, col)
