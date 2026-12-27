extends SceneTree
## Check: game 10, "Spot the mistakes", all three hand-made levels (fixed = true) with simulated taps. Run from the game folder:
##   godot --headless --path . --script res://tests/check_mistakes.gd
## Exits with code 1 if a check fails.

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func tap(pos: Vector2) -> void:
	for pressed in [true, false]:
		var e := InputEventScreenTouch.new()
		e.index = 1
		e.position = pos
		e.pressed = pressed
		level._input(e)
	await frames(3)


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait_until(cond: Callable, max_frames := 6000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


func wrong_pets() -> Array:
	var out := []
	for i in level.parade.size():
		if level.tags[i] != level.parade[i]:
			out.append(i)
	return out


func _initialize() -> void:
	Engine.time_scale = 4.0
	level = load("res://scripts/game_mistakes.gd").new()
	level.fixed = true   # the old hand-made levels; check_mistakes_random plays the random ones
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(10)

	# Level 1: three wrong tags to find.
	check(level.level_no == 1 and wrong_pets().size() == 3, "level 1: the robot tagged 8 pets with 3 mistakes")
	var t0: float = level.turn
	await frames(30)
	check(level.turn > t0, "the parade walks slowly round")
	await tap(level.pet_pos(0))
	check(level.found == 0 and level.marks[0]["kind"] == "tick", "a right tag gets a tick, nothing found")
	for i in wrong_pets():
		await tap(level.tag_pos(i))
	check(level.found == 3 and wrong_pets().is_empty(), "tapping the three wrong pets fixes them")
	check(await wait_until(func(): return level.stage == "level_done"), "all mistakes found: level won")

	# Level 2: a wrong photo in memory makes every cat a bunny.
	check(await wait_until(func(): return level.level_no == 2 and level.stage == "play"), "level 2: the robot's memory photos")
	var w := wrong_pets()
	check(w.size() == 3 and w.all(func(i): return level.parade[i] == "cat" and level.tags[i] == "bunny"), "every cat gets a bunny tag")
	await tap(level.pet_pos(w[0]))
	check(level.marks[w[0]]["kind"] == "spotted" and level.used[w[0]] == 1, "a spotted mistake points to the photo the robot used")
	check(level.stage == "play" and wrong_pets().size() == 3, "spotting doesn't fix it")
	for n in 5:
		await tap(level.mem_tag_pos(1))
	check(level.memory[1][1] == "cat", "tapping the photo's label changes it to cat")
	check(wrong_pets().is_empty(), "the robot now tags every cat right")
	check(await wait_until(func(): return level.stage == "level_done"), "level 2 won")

	# Level 3: the robot asks when it is unsure.
	check(await wait_until(func(): return level.level_no == 3 and level.stage == "play"), "level 3: the robot only knows furry pets")
	check(level.tags.count("?") == 5, "it asks about the 5 pets it doesn't know")
	t0 = level.turn
	await frames(30)
	check(level.turn == t0, "the parade waits while the robot asks")
	await tap(level.pet_pos(1))
	check(level.picking == 1, "tapping a \"?\" pet opens the picture choices")
	await tap(level.pick_pos(level.PETS.find("cat")))
	check(level.tags[1] == "cat" and level.tags[6] == "cat", "a wrong answer: the robot believes it, for both goldfish")
	await tap(level.pet_pos(6))
	await tap(level.pick_pos(level.PETS.find("goldfish")))
	check(level.tags[1] == "goldfish" and level.tags[6] == "goldfish", "the kids correct it: both goldfish right")
	await tap(level.pet_pos(3))
	await tap(level.pick_pos(level.PETS.find("bird")))
	check(level.tags[7] == "bird", "teaching one bird: the other bird gets the right tag too")
	await tap(level.pet_pos(5))
	await tap(level.pick_pos(level.PETS.find("turtle")))
	check(wrong_pets().is_empty() and not ("?" in level.tags), "every pet tagged right")
	check(await wait_until(func(): return level.stage == "done"), "the game is done")
	check(await wait_until(func(): return level.top and level.stage == "play", 8000) and level.stage_no() == 4 and not finished[0],
		"after the last level the top stage (stage 4) starts; the game never ends by itself")

	level.restart()
	await frames(5)
	check(level.level_no == 1 and level.found == 0, "restart: back to level 1")
	print("game 10 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
