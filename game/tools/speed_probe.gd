extends Node
## Speed check on the real table: run tools/speed_check.ps1, which puts this into a copy of the game (never into the
## real game: tools/ is left out of exports). It opens each world with each player count, plays along by dragging a
## card (or a random spot) toward the middle every 1.2 s, and counts frames by real time between finished frames.
## It prints SPEED lines that speed_check.ps1 reads.
##
## Why real time: Godot smooths `delta`, so a dropped frame (35 ms on the table's 57 Hz screen) shows there as ~27 ms.
## The user's rule (25 Dec 2026): a hitch is fine while a level opens or the stage changes, never during play. So the
## first SKIP seconds of each case and AFTER_STAGE seconds after a stage change are not counted.
##
## The "How to play" demo (28 Dec 2026): while `level.demo_blocks()` is true, kids' touches wait, so the probe drags
## nothing then; those frames are counted on their own ("demo": the hand playing and the banner at each seat is play
## time too, so it must be smooth). A case measures SECONDS - SKIP seconds of kids' play after the demo, but gives up
## waiting for the demo after DEMO_MAX seconds (with a note).

const WORLDS := []        # world ids from Menu.WORLDS ("next", "make", ...); empty: every world
const PLAYERS := [1, 4]
const LEVEL := 1          # 1: as the world opens; higher: jumps to that level where the world allows it (see _jump)
const SECONDS := 16.0     # per case
const SKIP := 3.0         # seconds not counted after opening
const AFTER_STAGE := 2.0  # seconds not counted after a stage change
const BEFORE_STAGE := 0.5 # ... and before it (the win that ends a stage may hitch a moment before the stage moves on)
const SLOW_MS := 26.0     # a frame longer than this missed a screen refresh (17.5 ms at 57 Hz)
const DEMO_MAX := 30.0    # longest wait for the demo to let kids play, per case

var _cases := []
var _i := -1
var _t := 0.0
var _last_post := 0
var _quiet_until := 0.0
var _recent := []          # slow frames of the last BEFORE_STAGE seconds: [t, held, microseconds]
var _stage: Variant = null
var _real := {}            # true (a card held), false (idle) or "demo" (touches wait) -> [frames, microseconds, slow]
var _kids_t := 0.0         # seconds counted while kids could play (not the demo)
var _pre := 0
var _t0 := 0
var _stamps := 0
var _note := ""
var _drag_t := -1.0
var _drag_from := Vector2.ZERO
var _drag_to := Vector2.ZERO
var _next_drag := SKIP


func _ready() -> void:
	for w in Menu.WORLDS:
		if w.has("scene") and (WORLDS.is_empty() or w["id"] in WORLDS):
			for n in PLAYERS:
				_cases.append({"name": "%s %dp" % [w["id"], n], "scene": w["scene"], "players": n})
	process_priority = -1000   # first in each frame, so _t0 marks the frame's start
	RenderingServer.frame_pre_draw.connect(func(): _pre = Time.get_ticks_usec())
	RenderingServer.frame_post_draw.connect(_post)
	print("SPEED start cases=%d level=%d seconds=%.0f" % [_cases.size(), LEVEL, SECONDS])


func _game() -> Node:
	return get_tree().current_scene


## After each finished frame: count it, and describe it if it was slow.
func _post() -> void:
	var now := Time.get_ticks_usec()
	var made := maxi(0, Stamp.count() - _stamps)   # new pictures (stamps) this frame
	_stamps = Stamp.count()
	if _last_post > 0 and _i >= 0 and _i < _cases.size() and _t > SKIP and _t > _quiet_until:
		var demo := _demo()
		var held: Variant = "demo" if demo != "" else _drag_t >= 0.0
		var r: Array = _real[held]
		var us := now - _last_post
		r[0] += 1
		r[1] += us
		if us > SLOW_MS * 1000.0:
			r[2] += 1
			_recent.append([_t, held, us])
			# script_ms: the frame's game code and drawing commands (the rest of a slow frame is the GPU or waiting).
			print("SPEED SLOW %s t=%.2f ms=%.1f held=%s new_pictures=%d script_ms=%.1f%s" % [_cases[_i]["name"], _t,
				us / 1000.0, held, made, (_pre - _t0) / 1000.0, (" demo=" + demo) if demo != "" else ""])
	_last_post = now
	while not _recent.is_empty() and _recent[0][0] < _t - BEFORE_STAGE:
		_recent.pop_front()


func _process(delta: float) -> void:
	_t0 = Time.get_ticks_usec()
	if _game() == null or not ("world" in _game()):
		return
	if _i < 0:
		_i = 0
		if _cases.is_empty():
			print("SPEED done (no world matched)")
		else:
			_open()
		return
	if _i >= _cases.size():
		return
	_t += delta
	if _t > SKIP and _t > _quiet_until and _demo() == "":
		_kids_t += delta
	_watch_stage()
	_play(delta)
	if _kids_t >= SECONDS - SKIP or _t >= SECONDS + DEMO_MAX:
		if _kids_t < SECONDS - SKIP:
			_note = ("%s," % _note if _note != "" else "") + "demo_still_on_after_%.0fs" % _t
		_report()
		_i += 1
		if _i < _cases.size():
			_open()
		else:
			print("SPEED done")


func _open() -> void:
	_t = 0.0
	_quiet_until = 0.0
	_recent.clear()
	_stage = null
	_note = ""
	_real = {true: [0, 0, 0], false: [0, 0, 0], "demo": [0, 0, 0]}
	_kids_t = 0.0
	_drag_t = -1.0
	_next_drag = SKIP
	_game().show_menu()
	_game()._open(_cases[_i]["scene"], _cases[_i]["players"], PI / 2.0)
	if LEVEL > 1:
		_jump.call_deferred()


## Opens level LEVEL: world 2 (`_start(index)`) and the games built on PlayLevel (`_start_level(n)`). Other worlds
## have their own way of moving on; they are measured at level 1, with a note.
func _jump() -> void:
	var w: Node = _game().world
	if w == null:
		return
	if w.has_method("_start") and "LEVELS" in w:
		w._start(clampi(LEVEL - 1, 0, w.LEVELS.size() - 1))
	elif w.has_method("_start_level") and "level_no" in w:
		var n: int = mini(LEVEL, w.level_count()) if w.has_method("level_count") else LEVEL
		w.level_no = n
		w.phase_time = 0.0
		w._start_level(n)
	else:
		_note = "level_%d_not_reachable_measured_level_1" % LEVEL


## The demo's state while it makes kids' touches wait ("look", "play", "after"); "" when kids can play.
func _demo() -> String:
	var w: Node = _game().world if _game() != null and "world" in _game() else null
	if w != null and w.has_method("demo_blocks") and w.demo_blocks():
		return str(w.demo) if "demo" in w else "on"
	return ""


## A stage change may hitch (allowed): the next AFTER_STAGE seconds are not counted.
func _watch_stage() -> void:
	var w: Node = _game().world
	var s: Variant = w.stage_no() if w != null and w.has_method("stage_no") else null
	if _stage != null and s != _stage:
		_quiet_until = _t + AFTER_STAGE
		print("SPEED NOTE %s stage %s -> %s at t=%.1f (%.1f s before and %.0f s after not counted)" % [_cases[_i]["name"],
			_stage, s, _t, BEFORE_STAGE, AFTER_STAGE])
		for f in _recent:   # slow frames just before: the stage ending, not play
			var r: Array = _real[f[1]]
			r[0] -= 1
			r[1] -= f[2]
			r[2] -= 1
			print("SPEED NOTE %s the slow frame at t=%.2f was the stage change: not counted" % [_cases[_i]["name"], f[0]])
		_recent.clear()
	_stage = s


func _report() -> void:
	var held: Array = _real[true]
	var idle: Array = _real[false]
	var demo: Array = _real["demo"]
	print("SPEED RESULT %s held_fps=%s idle_fps=%s slow_held=%d slow_idle=%d demo_fps=%s slow_demo=%d stage=%s%s" % [
		_cases[_i]["name"], _fps(held), _fps(idle), held[2], idle[2], _fps(demo), demo[2],
		"-" if _stage == null else str(_stage), (" note=" + _note) if _note != "" else ""])


func _fps(r: Array) -> String:
	return "%.1f" % (r[0] * 1e6 / r[1]) if r[1] > 0 else "-"


func _screen(at_canvas: Vector2) -> Vector2:
	return get_viewport().get_screen_transform() * at_canvas


## Plays along like a child: every 1.2 s, presses on a card (or a random spot), drags it 60% of the way to the
## middle over 0.6 s and lets go. Nothing while the demo makes touches wait (a drag already going is let go).
func _play(delta: float) -> void:
	if _demo() != "":
		if _drag_t >= 0.0:
			var let_go := InputEventScreenTouch.new()
			let_go.index = 0
			let_go.position = _drag_from.lerp(_drag_to, clampf(_drag_t / 0.6, 0.0, 1.0))
			let_go.pressed = false
			Input.parse_input_event(let_go)
			_drag_t = -1.0
		_next_drag = maxf(_next_drag, _t + 0.3)
		return
	if _drag_t >= 0.0:
		_drag_t += delta
		var k := clampf(_drag_t / 0.6, 0.0, 1.0)
		var d := InputEventScreenDrag.new()
		d.index = 0
		d.position = _drag_from.lerp(_drag_to, k)
		d.relative = (_drag_to - _drag_from) * delta / 0.6
		Input.parse_input_event(d)
		if k >= 1.0:
			var up := InputEventScreenTouch.new()
			up.index = 0
			up.position = d.position
			up.pressed = false
			Input.parse_input_event(up)
			_drag_t = -1.0
		return
	if _t < _next_drag:
		return
	_next_drag = _t + 1.2
	var cards := []
	for n in _game().world.find_children("*", "Node2D", true, false):
		if n is Card and n.is_visible_in_tree():
			cards.append(n)
	var centre := _screen(Vector2(540, 540))
	if not cards.is_empty():
		_drag_from = _screen(cards[randi() % cards.size()].get_global_transform_with_canvas().origin)
	else:
		_drag_from = _screen(Vector2(540, 540) + Vector2.from_angle(randf() * TAU) * randf_range(150, 420))
	_drag_to = _drag_from.lerp(centre, 0.6)
	var down := InputEventScreenTouch.new()
	down.index = 0
	down.position = _drag_from
	down.pressed = true
	Input.parse_input_event(down)
	_drag_t = 0.0
