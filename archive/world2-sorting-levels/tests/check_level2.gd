extends SceneTree
## Check: level 2 ("more examples, better robot") played start to finish with simulated touches.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_level2.gd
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


## Drags a belt card of the wanted kind (apple or not) into its right basket. Returns false if none is free.
func teach(want_apple: bool) -> bool:
	for card in level.belt:
		if card.state == "belt" and not card.tweened and card.item["apple"] == want_apple:
			var to: Vector2 = level.basket_pos(want_apple)
			touch(3, card.position, true)
			drag(3, card.position.lerp(to, 0.5))
			touch(3, to, false)
			return true
	return false


## Teaches robot r (correctly) until the level leaves `phase`. Like a kid, it sorts any kind the robot still
## needs: a not-apple when no apple is on the belt, which also makes the belt top up.
func teach_robot(r: int, phase: int) -> void:
	var guard := 0
	while level.phase == phase and guard < 60:
		guard += 1
		var taught := false
		for want_apple in [true, false]:
			if level.learners[r].count(want_apple) < level.WANT_EACH and teach(want_apple):
				taught = true
				break
		if not taught:
			await frames(10)
			continue
		await frames(15)


func wait_for_phase(phase: int, max_frames := 6000) -> bool:
	var guard := 0
	while level.phase != phase and guard < max_frames:
		guard += 1
		await process_frame
	return level.phase == phase


func _initialize() -> void:
	Engine.time_scale = 8.0
	level = load("res://scripts/level_more.gd").new()
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(30)
	check(level.belt.size() == 8 and level.robots.size() == 2, "8 cards on the belt and 2 robots at start")

	# The first 2 examples go to both robots, then robot A naps.
	teach(true)
	await frames(15)
	teach(false)
	await frames(15)
	check(level.learners[0].examples.size() == 2 and level.learners[1].examples.size() == 2, "both robots learned the first 2 cards")
	await frames(40)
	check(level.phase == level.Phase.TEACH_B and level.robots[0].mood() == "sleep", "robot A naps after 2 examples")

	# Poking the napping robot makes it stir, but it keeps napping.
	touch(1, level.robots[0].position, true)
	touch(1, level.robots[0].position, false)
	check(level.robots[0].mood() == "stir", "poking the napping robot makes it stir")
	await frames(40)
	check(level.robots[0].mood() == "sleep", "then it goes back to sleep")

	# Kids keep teaching robot B only.
	await teach_robot(1, level.Phase.TEACH_B)
	check(level.learners[0].examples.size() == 2, "robot A still knows only 2 examples")
	check(level.learners[1].count(true) >= 4 and level.learners[1].count(false) >= 4, "robot B learned 4 of each")

	# Race: both robots sort the same 4 new cards.
	check(await wait_for_phase(level.Phase.RACE, 600), "the race starts")
	check(level.robots[0].mood() != "sleep", "robot A woke up for the race")
	check(await wait_for_phase(level.Phase.AFTER_RACE), "the race finishes")
	var a: int = level.star_count(0)
	var b: int = level.star_count(1)
	check(level.stars[0].size() == 4 and level.stars[1].size() == 4, "each robot answered 4 race cards")
	check(b > a, "the robot with more examples got more stars (B %d, A %d)" % [b, a])

	# Catch up: robot B naps, kids teach robot A.
	check(await wait_for_phase(level.Phase.TEACH_A, 600), "then kids teach robot A")
	await frames(40)
	check(level.robots[1].mood() == "sleep", "robot B naps while robot A learns")
	var b_examples: int = level.learners[1].examples.size()
	await teach_robot(0, level.Phase.TEACH_A)
	check(level.learners[1].examples.size() == b_examples, "robot B learned nothing while napping")
	check(level.learners[0].count(true) >= 4 and level.learners[0].count(false) >= 4, "robot A learned 4 of each")

	# Rematch: both robots now do well.
	check(await wait_for_phase(level.Phase.DONE), "the rematch finishes")
	check(level.stars[0].size() == 3 and level.stars[1].size() == 3, "each robot answered 3 rematch cards")
	check(level.star_count(0) >= 2, "with more examples, robot A gets at least 2 of 3 (got %d)" % level.star_count(0))
	var guard := 0
	while not finished[0] and guard < 3000:
		guard += 1
		await process_frame
	check(finished[0], "the level says it is finished, so the world can move on")

	# A cup left on the table lets go of its card.
	level.restart()
	await frames(20)
	var cup_card = level.belt[2]
	touch(5, cup_card.position, true)
	var start: float = level.time
	while level.time - start < level.STUCK_SECONDS + 1.0:
		await process_frame
	check(level.touches[5]["ignored"] and cup_card.state == "belt", "a still touch (cup) lets go of its card")
	touch(5, cup_card.position, false)

	print("level 2 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
