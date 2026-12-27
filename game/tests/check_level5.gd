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
			"line":
				p = Vector2(t - 0.5, 0.0)
		p += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 0.04
		pts.append(at + (p * size).rotated(turn))
	return pts


func tap(p: Vector2) -> void:
	touch(0, p, true)
	await frames(2)
	touch(0, p, false)
	await frames(2)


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
	level.fixed = true   # rain first, swirl for rain... (check_weather_random covers the random set-ups)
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

	check(level.round_i == 0 and level.weathers == ["rain", "sun"], "round 1 (easy): two weathers, rain and sun")
	await draw_moves([shape("swirl", 0.3, 220, 0.0)])
	check(mem.count("rain") == 1, "a drawn move is remembered for rain")
	await tap(level.icon_pos("sun"))
	check(level.teaching == "sun", "tapping sun teaches sun instead")
	await tap(level.icon_pos("rainbow"))
	check(level.teaching == "sun", "the rainbow isn't in round 1: tapping where it will be does nothing")
	await draw_moves([shape("zigzag", 1.0, 260, 0.4)])
	await draw_moves([shape("zigzag", 4.2, 220, 3.0)])
	check(mem.count("sun") == 2 and level.teaching == "rain", "two zigzags for sun, then back to rain")
	await draw_moves([shape("swirl", 2.0, 260, 1.0)])
	check(level.stage == "play" and mem.examples.size() == 4, "both weathers taught: time to play")

	# Play: moves drawn from other sides of the table, at other sizes, make their weather.
	await draw_moves([shape("swirl", 2.8, 180, 2.2)])
	check(level.made["rain"] == 1 and mem.examples[level.match_i]["weather"] == "rain", "a swirl from another side makes rain")
	await draw_moves([shape("zigzag", 5.5, 300, 4.0)])
	check(level.made["sun"] == 1, "a zigzag makes sunshine")
	# A move it was never shown: it asks, kids teach it, and then it knows it.
	await draw_moves([shape("line", 1.2, 260, 0.7)])
	check(not level.pending.is_empty() and level.spells == 2, "a straight line it never saw gets a \"?\" (not taken for the zigzag)")
	await tap(level.icon_pos("sun"))
	check(level.pending.is_empty() and mem.count("sun") == 3 and level.made["sun"] == 2, "tapping sun teaches it the line, and the sun comes out")
	await draw_moves([shape("line", 5.2, 220, 2.0)])
	check(level.made["sun"] == 3, "now a line makes sunshine too")
	check(await wait_until(func(): return level.stage == "done"), "after 4 weathers round 1 is done: the robot dances")
	check(await wait_until(func(): return level.stage == "teach" and level.round_i == 1, 3000), "then round 2 starts by itself")

	# Round 2 (medium): the rainbow joins; the robot keeps what it learned.
	check(level.weathers == ["rain", "sun", "rainbow"] and level.teaching == "rainbow" and mem.examples.size() == 5,
		"round 2: the rainbow joins, it asks for rainbow moves and still remembers the rest")
	check(level.spells == 0 and level.made["sun"] == 0, "a new round counts from zero")
	await draw_moves([shape("arch", 3.5, 240, 0.2)])
	await draw_moves([shape("arch", 5.0, 200, 2.5)])
	check(level.stage == "play" and mem.count("rainbow") == 2, "two arches for the rainbow: play")
	await draw_moves([shape("arch", 0.8, 230, 5.0)])
	check(level.made["rainbow"] == 1, "an arch makes a rainbow")
	await draw_moves([shape("swirl", 1.6, 240, 0.5), shape("zigzag", 4.7, 240, 1.5)])
	check(level.made["rain"] == 1 and level.made["sun"] == 1, "two kids drawing at once both make weather")
	await draw_moves([shape("swirl", 4.0, 220, 1.0)])
	await draw_moves([shape("arch", 2.2, 250, 3.3)])
	check(await wait_until(func(): return level.stage == "done"), "after 5 weathers round 2 is done")
	await wait_until(func(): return level.phase_time > 2.2)
	await tap(level.CENTRE)
	check(level.stage == "teach" and level.round_i == 2, "tapping the dancing robot starts the next round")

	# Round 3 (hard): snow joins: four weathers to tell apart.
	check(level.weathers.size() == 4 and level.teaching == "snow", "round 3 (hard): snow joins, four weathers")
	await draw_moves([shape("circle", 0.5, 230, 0.0)])
	await draw_moves([shape("circle", 3.6, 210, 1.5)])
	check(level.stage == "play" and mem.count("snow") == 2, "two circles for snow: play")
	await draw_moves([shape("circle", 2.0, 250, 4.0)])
	check(level.made["snow"] == 1, "a circle makes snow")
	await draw_moves([shape("arch", 4.4, 230, 1.0)])
	await draw_moves([shape("zigzag", 0.7, 250, 2.0)])
	await draw_moves([shape("swirl", 5.6, 230, 3.0)])
	check(level.made["rainbow"] == 1 and level.made["sun"] == 1 and level.made["rain"] == 1, "all four weathers still work in the hard round")
	await draw_moves([shape("circle", 1.1, 200, 5.0)])
	await draw_moves([shape("swirl", 3.0, 250, 0.3)])
	check(await wait_until(func(): return level.stage == "done"), "after 6 weathers round 3 is done")
	check(await wait_until(func(): return finished[0], 8000), "after the hard round the level says it is finished, so the world can move on")

	level.restart()
	await frames(5)
	check(level.stage == "teach" and mem.examples.is_empty() and level.spells == 0 and level.round_i == 0 and level.weathers.size() == 2,
		"restart (a table left alone): round 1 again, easy, empty memory")

	# World 2's stage 6 (hard): all four weathers at once, three moves each, then 8 weathers to make.
	root.remove_child(level)
	level.queue_free()
	level = load("res://scripts/level_weather.gd").new()
	level.fixed = true
	level.hard = true
	var hard_done := [false]
	level.finished.connect(func(): hard_done[0] = true)
	root.add_child(level)
	await frames(10)
	mem = level.memory
	check(level.stage == "teach" and level.weathers.size() == 4 and level.teaching == "rain" and level.each() == 3,
		"stage 6: four weathers from the start, three moves each to teach")
	var kinds := {"rain": "swirl", "sun": "zigzag", "rainbow": "arch", "snow": "circle"}
	var side := 0.3
	for w in ["rain", "sun", "rainbow", "snow"]:
		if level.teaching != w:
			await tap(level.icon_pos(w))
		for k in 3:
			await draw_moves([shape(kinds[w], side, 220 + 15 * k, side * 1.7)])
			side += 0.9
	check(level.stage == "play" and mem.examples.size() == 12, "twelve moves taught: play (%s, %d)" % [level.stage, mem.examples.size()])
	for k in 8:
		var w: String = ["rain", "sun", "rainbow", "snow"][k % 4]
		await draw_moves([shape(kinds[w], 0.5 + k * 0.8, 230, k * 0.9)])
	check(level.spells >= level.SPELLS_HARD and level.made.values().all(func(x): return x > 0) or level.spells >= level.MAX_HARD,
		"stage 6: %d weathers made, every kind" % level.spells)
	check(await wait_until(func(): return level.stage == "done"), "stage 6 is done after %d weathers" % level.SPELLS_HARD)
	check(await wait_until(func(): return hard_done[0], 8000), "and says it is finished, so the world plays stage 6 again")

	print("level 5 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
