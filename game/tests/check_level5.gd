extends SceneTree
## Check: level 5 ("magic moves") with simulated fingers drawing moves. Run from the game folder:
##   godot --headless --path . --script res://tests/check_level5.gd
## Exits with code 1 if a check fails.

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func touch(i: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = pos
	e.pressed = pressed
	level._input(e)


func drag(i: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = pos
	level._input(e)


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait_until(cond: Callable, max_frames := 6000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## A wobbly hand-drawn move: kind, centred at angle `side` round the table, `size` wide, turned by `turn`.
func shape(kind: String, side: float, size: float, turn: float) -> PackedVector2Array:
	var at: Vector2 = level.CENTRE + Vector2.from_angle(side) * 370.0
	var pts := PackedVector2Array()
	for i in 41:
		var t := i / 40.0
		var p := Vector2.ZERO
		match kind:
			"swirl":
				p = Vector2.from_angle(t * TAU * 2.3) * (0.15 + 0.85 * t) * 0.5
			"zigzag":
				p = Vector2(t - 0.5, (absf(fposmod(t * 4.0, 2.0) - 1.0) - 0.5) * 0.45)
			"arch":
				p = Vector2(cos(PI - PI * t), -sin(PI * t)) * 0.5
			"circle":
				p = Vector2.from_angle(t * TAU) * 0.5
		p += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 0.04
		pts.append(at + (p * size).rotated(turn))
	return pts


## Draws one or more moves at the same time, one finger each, then lifts the fingers.
func draw_moves(moves: Array) -> void:
	for f in moves.size():
		touch(10 + f, moves[f][0], true)
	await frames(1)
	for i in range(1, 41):
		for f in moves.size():
			drag(10 + f, moves[f][i])
		await frames(1)
	for f in moves.size():
		touch(10 + f, moves[f][40], false)
	await frames(2)


func _initialize() -> void:
	seed(7)
	level = load("res://scripts/level_weather.gd").new()
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(10)
	var mem = level.memory
	check(level.stage == "teach" and level.teaching == "rain" and mem.examples.is_empty(), "teaching rain first, nothing remembered yet")

	touch(0, level.CENTRE + Vector2(300, 200), true)
	await frames(2)
	touch(0, level.CENTRE + Vector2(300, 200), false)
	await frames(2)
	check(mem.examples.is_empty(), "a tap is not a move")

	await draw_moves([shape("swirl", 0.3, 220, 0.0)])
	check(mem.count("rain") == 1, "a drawn move is remembered for rain")
	await draw_moves([shape("swirl", 2.0, 260, 1.0)])
	check(mem.count("rain") == 2 and level.teaching == "sun", "two moves for rain, then it asks for sun")

	touch(0, level.icon_pos("rainbow"), true)
	await frames(2)
	touch(0, level.icon_pos("rainbow"), false)
	await frames(2)
	check(level.teaching == "rainbow", "tapping the rainbow teaches the rainbow instead")
	await draw_moves([shape("arch", 3.5, 240, 0.2)])
	await draw_moves([shape("arch", 5.0, 200, 2.5)])
	check(mem.count("rainbow") == 2 and level.teaching == "sun", "two arches for the rainbow, then back to sun")
	await draw_moves([shape("zigzag", 1.0, 260, 0.4)])
	await draw_moves([shape("zigzag", 4.2, 220, 3.0)])
	check(level.stage == "play" and mem.examples.size() == 6, "all three weathers taught: time to play")

	# Play: moves drawn from other sides of the table, at other sizes, make their weather.
	await draw_moves([shape("swirl", 2.8, 180, 2.2)])
	check(level.made["rain"] == 1 and mem.examples[level.match_i]["weather"] == "rain", "a swirl from another side makes rain")
	await draw_moves([shape("zigzag", 5.5, 300, 4.0)])
	check(level.made["sun"] == 1, "a zigzag makes sunshine")
	await draw_moves([shape("arch", 0.8, 230, 5.0)])
	check(level.made["rainbow"] == 1, "an arch makes a rainbow")
	await draw_moves([shape("swirl", 1.6, 240, 0.5), shape("zigzag", 4.7, 240, 1.5)])
	check(level.made["rain"] == 2 and level.made["sun"] == 2, "two kids drawing at once both make weather")

	# A move it was never shown: it asks, kids teach it, and then it knows it.
	await draw_moves([shape("circle", 3.0, 240, 0.0)])
	check(not level.pending.is_empty() and level.spells == 5, "a circle it never saw gets a \"?\", and no weather")
	touch(0, level.icon_pos("sun"), true)
	await frames(2)
	touch(0, level.icon_pos("sun"), false)
	await frames(2)
	check(level.pending.is_empty() and mem.count("sun") == 3 and level.made["sun"] == 3, "tapping sun teaches it the circle, and the sun comes out")
	await draw_moves([shape("circle", 5.2, 200, 2.0)])
	check(level.made["sun"] == 4, "now a circle makes sunshine too")

	check(await wait_until(func(): return level.stage == "done"), "after 6 weathers the level is done")
	check(await wait_until(func(): return finished[0], 8000), "the level says it is finished, so the world can move on")

	level.restart()
	await frames(5)
	check(level.stage == "teach" and mem.examples.is_empty() and level.spells == 0, "restart: teaching again, empty memory")

	print("level 5 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
