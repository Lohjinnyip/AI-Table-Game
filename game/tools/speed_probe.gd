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
## "How to play" (28 Dec 2026, the guided round since): while its words show at the start of a world's first level
## (`level.demo` is "words", a few seconds), the probe drags nothing; those frames are counted on their own ("demo":
## the words at each seat and the ghost hand are play time too, so they must be smooth). A case measures
## SECONDS - SKIP seconds of play after that, but gives up waiting after DEMO_MAX seconds (with a note).

const WORLDS := []        # world ids from Menu.WORLDS and Menu.JAWI_WORLDS ("next", "padan", ...); empty: every world.
                          # Also "menu_ai" and "menu_jawi" (only when named): the menu on that side, its rings spun.
const PLAYERS := [1, 4]
const LEVEL := 1          # 1: as the world opens; higher: jumps to that level where the world allows it (see _jump)
const SECONDS := 16.0     # per case
const SKIP := 3.0         # seconds not counted after opening
const AFTER_STAGE := 2.0  # seconds not counted after a stage change
const BEFORE_STAGE := 0.5 # ... and before it (the win that ends a stage may hitch a moment before the stage moves on)
const SLOW_MS := 26.0     # a frame longer than this missed a screen refresh (17.5 ms at 57 Hz)
const DEMO_MAX := 30.0    # longest wait for the demo to let kids play, per case
const PLAY := ""          # "": drag a piece about (every world). "pour": the sand tray's heaviest water (see _pour_play)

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
var _fingers := {}         # "pour" play: finger index -> where it is held down (screen)
var _plan := {}            # "pour" play: the groove's arc and the other kids' drawing spots
var _phase := ""           # "pour" play: what kid 0 is doing (groove, lift, pick, carry, pour, end), since _phase_at
var _phase_at := 0.0
var _log_until := -1.0     # "pour" play: every frame is printed until then (just after each change of _phase)


func _ready() -> void:
	for w in Menu.WORLDS + Menu.JAWI_WORLDS:
		if w.has("scene") and (WORLDS.is_empty() or w["id"] in WORLDS):
			for n in PLAYERS:
				_cases.append({"name": "%s %dp" % [w["id"], n], "scene": w["scene"], "players": n})
	for side in ["ai", "jawi"]:   # the menu itself, once (its rings turning under a kid's finger)
		if ("menu_" + side) in WORLDS:
			_cases.append({"name": "menu_" + side, "menu": side, "players": 1})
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
				us / 1000.0, held, made, (_pre - _t0) / 1000.0, ((" demo=" + demo) if demo != "" else "") + _play_note()])
		elif _t <= _log_until:
			print("SPEED FRAME %s t=%.2f ms=%.1f script_ms=%.1f%s" % [_cases[_i]["name"], _t, us / 1000.0,
				(_pre - _t0) / 1000.0, _play_note()])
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
	_lift_all()
	_plan = {}
	_phase = ""
	_log_until = -1.0
	_t = 0.0
	_quiet_until = 0.0
	_recent.clear()
	_stage = null
	_note = ""
	_real = {true: [0, 0, 0], false: [0, 0, 0], "demo": [0, 0, 0]}
	_kids_t = 0.0
	_drag_t = -1.0
	_next_drag = SKIP
	if _cases[_i].has("menu"):
		Menu.side = _cases[_i]["menu"]
		_game().show_menu()
		return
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


## "words" while "How to play" shows at the start of the guided round; "" otherwise.
func _demo() -> String:
	var w: Node = _game().world if _game() != null and "world" in _game() else null
	if w != null and "demo" in w and str(w.demo) != "":
		return str(w.demo)
	return ""


## A stage change may hitch (allowed): the next AFTER_STAGE seconds are not counted.
func _watch_stage() -> void:
	var w: Node = _game().world
	var s: Variant = w.stage_no() if w != null and w.has_method("stage_no") else null
	if s != null and "grow" in w:   # a play space: its stage stays the same, a wish coming true (it grows) is the change
		s = "%d.%d" % [s, w.grow]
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
	if PLAY == "pour" and _game().world != null and "pools" in _game().world:
		var most := 0
		for pl in _game().world.pools:
			most = maxi(most, pl["cells"].size())
		_note = ("%s," % _note if _note != "" else "") + "pools_%d_biggest_%d_cells" % [_game().world.pools.size(), most]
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
	if _game().world != null and PLAY == "pour" and "pools" in _game().world:
		_pour_play()
		return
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
	if _game().world == null:   # the menu: a finger turns a ring part of the way round (not a tap: nothing opens)
		var a := randf() * TAU
		var rr := randf_range(160.0, 420.0)
		_drag_from = _screen(Vector2(540, 540) + Vector2.from_angle(a) * rr)
		_drag_to = _screen(Vector2(540, 540) + Vector2.from_angle(a + 0.7) * rr)
		var press := InputEventScreenTouch.new()
		press.index = 0
		press.position = _drag_from
		press.pressed = true
		Input.parse_input_event(press)
		_drag_t = 0.0
		return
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


## "pour" play, the sand tray's heaviest water (28 Dec 2026). Kid 0's finger draws a long groove (an arc about 1.8 rad
## round, 300 px from the middle), then takes the watering can from its tray and pours along the groove until the case
## ends, so one pool keeps growing toward its biggest (POOL_CELLS) and is redrawn often. Kids 1 to 3, if any,
## draw circles in the sand at their own seats all along (four fingers on the sand). All of it counts as "held".
func _pour_play() -> void:
	var w: Node = _game().world
	if _demo() != "":
		_lift_all()
		return
	var u := _kids_t
	if u <= 0.0:
		return
	_drag_t = 0.0
	if _plan.is_empty():
		_plan = _make_plan(w)
	var end := SECONDS - SKIP - 0.5
	var K: Dictionary = w.get_script().get_script_constant_map()   # (game_free.gd has no class_name)
	var can_slot: Vector2 = w.slot_pos(0, (K["SLOTS"] as Array).find("can"))
	var ph := "groove" if u < 2.4 else "lift" if u < 2.6 else "pick" if u < 3.0 else "carry" if u < 3.6 else \
		"pour" if u < end else "end"
	if ph != _phase:
		_phase = ph
		_phase_at = _t
		_log_until = _t + 0.4
	if u < 2.4:
		_finger(1, _arc_at(u / 2.4))
	elif u < 2.6:
		_lift(1)
	elif u < 3.0:
		_finger(1, can_slot)
	elif u < end:
		var k := clampf((u - 3.6) / maxf(end - 4.6, 1.0), 0.0, 1.0)
		var target := _arc_at(0.1 + 0.8 * k)
		var f := target
		for i in 6:   # a held card faces the nearest edge, so the spout turns as the finger moves
			f = target - (K["POUR_AT"] as Vector2).rotated(w.facing(f))
		if u < 3.6:
			f = can_slot.lerp(f, (u - 3.0) / 0.6)
		_finger(1, f)
	else:
		_lift(1)
	var circles: Array = _plan["circles"]
	for s in circles.size():
		if u < end:
			_finger(2 + s, (circles[s] as Vector2) + Vector2.from_angle(u * TAU / 3.0) * 55.0)
		else:
			_lift(2 + s)


## For a "pour" play frame's line: what kid 0 was doing (and for how long), the pools, the last sounds played.
func _play_note() -> String:
	if PLAY == "" or _phase == "":
		return ""
	var w: Node = _game().world
	var cells := 0
	for pl in w.pools:
		cells = maxi(cells, pl["cells"].size())
	var heard: Array = Sfx.recent.slice(maxi(0, Sfx.recent.size() - 3))
	return " play=%s+%.2f pools=%d cells=%d sounds=%s" % [_phase, _t - _phase_at, w.pools.size(), cells,
		",".join(PackedStringArray(heard))]


## Where the groove goes (round kid 0's seat, starting where no piece lies) and where the other kids draw.
func _make_plan(w: Node) -> Dictionary:
	var C: Vector2 = BeltLevel.CENTRE
	var a0: float = (w.slot_pos(0, 0) - C).angle()
	var plan := {"arc": [a0 - 0.9, a0 + 0.9, 300.0], "circles": []}
	for j in 21:
		var am := a0 + (j - 10) * 0.12
		if _clear(w, C + Vector2.from_angle(am - 0.9) * 300.0):
			plan["arc"] = [am - 0.9, am + 0.9, 300.0]
			break
	for s in range(1, _cases[_i]["players"]):
		var a: float = (w.slot_pos(s, 0) - C).angle()
		var c := C + Vector2.from_angle(a) * 330.0
		for j in 21:
			var p := C + Vector2.from_angle(a + (j - 10) * 0.08) * 330.0
			if _clear(w, p + Vector2(55.0, 0.0)):
				c = p
				break
		plan["circles"].append(c)
	return plan


func _clear(w: Node, p: Vector2) -> bool:
	for n in w.find_children("*", "Node2D", true, false):
		if n is Card and n.is_visible_in_tree() and (n as Card).target_pos.distance_to(p) < 60.0:
			return false
	return true


func _arc_at(k: float) -> Vector2:
	var arc: Array = _plan["arc"]
	return BeltLevel.CENTRE + Vector2.from_angle(lerpf(arc[0], arc[1], k)) * float(arc[2])


## Finger `index` held down at `p` (the level's own coordinates): pressed if it wasn't, else dragged there.
func _finger(index: int, p: Vector2) -> void:
	var s := _screen(_game().world.get_global_transform_with_canvas() * p)
	if not _fingers.has(index):
		var down := InputEventScreenTouch.new()
		down.index = index
		down.position = s
		down.pressed = true
		Input.parse_input_event(down)
	else:
		var d := InputEventScreenDrag.new()
		d.index = index
		d.position = s
		d.relative = s - (_fingers[index] as Vector2)
		Input.parse_input_event(d)
	_fingers[index] = s


func _lift(index: int) -> void:
	if _fingers.has(index):
		var up := InputEventScreenTouch.new()
		up.index = index
		up.position = _fingers[index]
		up.pressed = false
		Input.parse_input_event(up)
		_fingers.erase(index)


func _lift_all() -> void:
	for i in _fingers.keys():
		_lift(i)
