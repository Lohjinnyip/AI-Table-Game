extends SceneTree
## Check: game 8, "Yes or no?", all three levels with simulated touches. Run from the game folder:
##   godot --headless --path . --script res://tests/check_questions.gd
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


func move(p: Node2D, to: Vector2) -> void:
	await wait_until(func(): return p in level._grabbable(), 1200)
	await frames(10)
	touch(1, p.position, true)
	drag(1, p.position.lerp(to, 0.5))
	drag(1, to)
	touch(1, to, false)
	await frames(3)


func stone(q: String) -> Node2D:
	for s in level.stones:
		if s.kind == q:
			return s
	return null


func example(kind: String) -> Node2D:
	for c in level.examples:
		if c.item["kind"] == kind:
			return c
	return null


func _initialize() -> void:
	Engine.time_scale = 4.0
	level = load("res://scripts/game_questions.gd").new()
	level.fixed = true   # the old hand-made pools; check_questions_random covers the random ones
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(10)
	check(level.level_no == 1 and level.stones.size() == 5 and not level.all_forks_full(), "level 1: five question stones, an empty fork")

	# Level 1: "claws?" sends the crabs to the fish pool: wrong. "fins?" works.
	await move(stone("claws"), level.stone_pos("root"))
	check(level.forks["root"]["stone"] == stone("claws"), "a stone dropped on the fork stays there")
	check(await wait_until(func(): return level.result == "wrong"), "\"has claws?\" sends the animals the wrong way")
	await wait_until(func(): return level.result == "")
	await move(stone("fins"), level.stone_pos("root"))
	check(level.forks["root"]["stone"] == stone("fins") and stone("claws").slot == -1, "another stone swaps in; the old one goes back")
	check(await wait_until(func(): return level.stage == "level_done"), "\"has fins?\": fish one way, crabs the other: level won")

	# Level 2: two questions.
	check(await wait_until(func(): return level.level_no == 2 and level.stage == "play"), "level 2: two forks")
	await move(stone("points"), level.stone_pos("root"))
	await move(stone("claws"), level.stone_pos("b"))
	check(await wait_until(func(): return level.stage == "level_done"), "\"points?\" then \"claws?\" sorts starfish, crabs and fish")

	# Level 3: the robot chooses its own questions from the kids' examples.
	check(await wait_until(func(): return level.level_no == 3 and level.stage == "play"), "level 3: the robot will ask")
	for pair in [["fish", 0], ["crab", 1], ["octopus", 2], ["starfish", 3]]:
		await move(example(pair[0]), level.pools[pair[1]][0])
	check(level.pools_chosen(), "kids put one of each animal in a pool")
	check(await wait_until(func(): return level.result == "wrong"), "no question splits fish and crab from octopus and starfish: some go wrong")
	check(await wait_until(func(): return level.need_change and not level.swimming), "the robot waits for the kids to try another way")
	for pair in [["starfish", 1], ["crab", 2], ["octopus", 3]]:
		await move(example(pair[0]), level.pools[pair[1]][0])
	check(level.pools.map(func(p): return p[1]) == ["fish", "starfish", "crab", "octopus"], "kids moved the animals round")
	check(await wait_until(func(): return level.all_forks_full()), "the robot chooses its questions again")
	check(level.forks["root"]["stone"].kind == "legs" and level.forks["a"]["stone"].kind == "fins", "it asks \"legs?\" first, then \"fins?\"")
	check(await wait_until(func(): return level.stage == "done"), "every animal reaches its pool: the game is done")
	check(await wait_until(func(): return level.top and level.stage == "play", 8000) and level.stage_no() == 4 and not finished[0],
		"after the last level the top stage (stage 4) starts; the game never ends by itself")

	level.restart()
	await frames(5)
	check(level.level_no == 1 and not level.all_forks_full(), "restart: back to level 1")
	print("game 8 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
