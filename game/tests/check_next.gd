extends SceneTree
## Check: game 6, "What comes next?", all three levels with simulated touches. Run from the game folder:
##   godot --headless --path . --script res://tests/check_next.gd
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


func wait_until(cond: Callable, max_frames := 3000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## Drags a card of this kind onto the glowing wagon.
func load_wagon(kind: String) -> void:
	await wait_until(func(): return level._grabbable().any(func(c): return c.item["kind"] == kind), 600)
	for c in level._grabbable():
		if c.item["kind"] == kind:
			var to: Vector2 = level.wagon_pos(level.next_i)
			touch(1, c.position, true)
			drag(1, c.position.lerp(to, 0.5))
			drag(1, to)
			touch(1, to, false)
			await frames(3)
			return


func _initialize() -> void:
	Engine.time_scale = 4.0
	level = load("res://scripts/game_next.gd").new()
	level.fixed = true   # the hand-made patterns and deals; check_next_random covers the random ones
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(20)
	check(level.level_no == 1 and level.next_i == level.SHOWN, "level 1: a pattern on the train, the next wagon waiting")

	# Level 1: the wrong shape bounces back; the right ones fill the wagons.
	await load_wagon("heart")
	check(level.next_i == level.SHOWN, "the wrong shape doesn't go in")
	for p in level.PATTERNS.size():
		var pat: Array = level.PATTERNS[p]
		for f in level.FILLS:
			await load_wagon(pat[level.next_i % pat.size()])
		await wait_until(func(): return level.pattern_i > p or level.stage != "play", 600)
	check(await wait_until(func(): return level.level_no == 2 and level.stage == "play", 600), "three patterns done: level 2")

	# Level 2: the robot guesses before each wagon. A repeated pattern makes it right more and more.
	check(level.guess == "", "the robot has seen nothing yet, so it doesn't guess")
	var seq := ["star", "moon", "heart"]
	for i in level.WAGONS:
		await load_wagon(seq[i % 3])
	check(level.stars.size() >= 6, "with a repeated pattern the robot guessed %d of %d wagons" % [level.stars.size(), level.WAGONS])
	check(not (0 in level.stars) and (level.WAGONS - 1) in level.stars, "wrong at first, right by the end")
	check(await wait_until(func(): return level.level_no == 3 and level.stage == "play", 600), "a full train: level 3")

	# Level 3: once the pattern has gone round twice, the robot can finish the train, continuing it.
	for k in ["circle", "circle", "triangle", "circle", "circle", "triangle"]:
		await load_wagon(k)
	check(str(level.memory.continue_from(level.history(), 3)) == str(["circle", "circle", "triangle"]), "its faint guesses continue the pattern")
	var engine: Vector2 = level.engine_pos()
	touch(2, engine, true)
	touch(2, engine, false)
	check(await wait_until(func(): return level.next_i >= level.WAGONS, 600), "tapping the engine lets the robot finish the train")
	var kinds: Array = level.wagons.map(func(w): return w["kind"])
	check(kinds == ["circle", "circle", "triangle", "circle", "circle", "triangle", "circle", "circle", "triangle", "circle"], "it kept the pattern going")
	check(await wait_until(func(): return level.stage == "done", 600), "the last level is done")
	# After the last level: the top stage (stage 4), level 3's train again, harder, and again after that (never
	# finished: only the house button or 10 idle minutes end it).
	check(await wait_until(func(): return level.top and level.stage == "play", 600) and level.level_no == 3
		and level.stage_no() == 4 and level.next_i == 0, "after the last level, the top stage (stage 4) starts")
	check(level.autofill_after() == level.AUTOFILL_AFTER_TOP, "the top stage: the robot needs %d wagons first" % level.AUTOFILL_AFTER_TOP)
	for k in ["circle", "circle", "triangle", "circle"]:
		await load_wagon(k)
	touch(2, engine, true)
	touch(2, engine, false)
	await frames(10)
	check(not level.autofill, "after 4 wagons the engine doesn't start the robot yet")
	await load_wagon("circle")
	touch(2, engine, true)
	touch(2, engine, false)
	check(await wait_until(func(): return level.stage == "done", 900), "after 5 it finishes the train: the top stage is won")
	check(await wait_until(func(): return level.top and level.stage == "play" and level.next_i == 0, 600),
		"and the top stage starts again")
	check(not finished[0], "the game never ends by itself")

	level.restart()
	await frames(5)
	check(level.level_no == 1 and level.stage == "play" and level.pattern_i == 0, "restart: back to level 1")
	print("game 6 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
