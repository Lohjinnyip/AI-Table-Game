extends SceneTree
## Check: the Pok Pok play ideas (everything answers a poke, squash and stretch, throwing, hidden surprises,
## sounds, a done screen without words). Run from the game folder:
##   godot --headless --path . --script res://tests/check_play.gd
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


func wait(seconds: float) -> void:
	var start: float = level.time
	while level.time - start < seconds:
		await process_frame


## Picks up a belt card and parks it on the table below the robot, slowly (no throw yet).
func park(i: int, card) -> Vector2:
	var spot: Vector2 = level.CENTRE + Vector2(0, 300)
	touch(i, card.position, true)
	drag(i, spot)
	await wait(0.4)
	return spot


func _initialize() -> void:
	Engine.time_scale = 1.0
	level = load("res://scripts/level_shop.gd").new()
	root.add_child(level)
	await frames(20)
	while not (level.is_waiting(0) and level.is_waiting(1)):   # the shop's two customers stand where baskets were
		await process_frame
	var robot: Robot = level.robot

	# Picking up: the card squishes, and there is a sound.
	var sounds := Sfx.count
	var a = level.belt[0]
	touch(0, a.position, true)
	check(a.lifted and a.is_squishing() and Sfx.count > sounds and Sfx.last == "pop",
		"picking up a card squishes it and makes a sound")
	var spot: Vector2 = level.CENTRE + Vector2(0, 300)
	drag(0, spot)
	await wait(0.4)

	# Let go slowly away from the baskets: the card goes back to the belt, nothing is learned.
	touch(0, spot, false)
	await wait(0.3)
	check(a.state == "belt" and level.learner.examples.is_empty(), "a card put down slowly away from the baskets goes back")

	# A quick flick toward the right basket throws the card into it.
	var b = level.belt[1]
	spot = await park(1, b)
	var b_item: Dictionary = b.item   # the card is gone once it lands in the basket
	var dir: Vector2 = (level.basket_pos(b_item["apple"]) - spot).normalized()
	var at := spot
	for k in 4:   # 40 px every 0.02 s (about 2000 px/s), then let go: a flick
		at += dir * 40.0
		drag(1, at)
		var step_at: float = level.time
		while level.time - step_at < 0.02:
			await process_frame
	touch(1, at, false)
	await wait(0.6)
	check(level.learner.examples.size() == 1 and level.learner.examples[0]["item"] == b_item,
		"a quick flick toward a basket throws the card in")

	# Poke a remembered picture: it hops and the robot looks at it.
	if level.learner.examples.is_empty():
		check(false, "poking a remembered picture (skipped: nothing learned)")
	else:
		var mem: Vector2 = robot.position + robot.memory_pos(0)
		touch(2, mem, true)
		touch(2, mem, false)
		check(level.learner.examples[0].has("poked") and robot.look_at_pos.distance_to(mem) < 1.0,
			"poking a remembered picture makes it hop, and the robot looks at it")

	# Hidden surprise: poke the robot 5 times quickly and it gets dizzy.
	for k in 5:
		touch(3, level.CENTRE, true)
		touch(3, level.CENTRE, false)
		await frames(2)
	check(robot.mood() == "dizzy", "5 quick pokes make the robot dizzy")
	await wait(2.6)

	# Hidden surprise: a finger resting on the robot makes it purr; lifting it stops.
	touch(4, level.CENTRE + Vector2(10, 10), true)
	await wait(1.2)
	check(robot.mood() == "purr", "a finger resting on the robot makes it purr")
	touch(4, level.CENTRE + Vector2(10, 10), false)
	await wait(0.6)
	check(robot.mood() != "purr", "lifting the finger stops the purring")

	# Teach the rest quickly, then poke the robot's test card while it thinks: the card only wiggles.
	Engine.time_scale = 8.0
	var guard := 0
	while level.phase == level.Phase.TEACH and guard < 60:
		guard += 1
		var need_apple: bool = level.learner.count(true) < 3
		var pick = null
		for card in level.belt:
			if card.state == "belt" and not card.tweened and card.item["apple"] == need_apple:
				pick = card
				break
		var spot_b := 0 if level.is_waiting(0) else (1 if level.is_waiting(1) else -1)
		if pick != null and spot_b >= 0:
			var to: Vector2 = level.spot_pos(spot_b)
			touch(5, pick.position, true)
			drag(5, to)
			touch(5, to, false)
		await frames(15)
	guard = 0
	while not (level.phase == level.Phase.TRY and level.serves[0].get("step", "") == "think") and guard < 4000:
		guard += 1
		await process_frame
	var tc = level.serves[0]["card"]
	touch(6, tc.position, true)
	check(tc.is_squishing() and level.touches[6]["card"] == null and tc.state == "picked",
		"poking a card that can't be picked up makes it squish, and it isn't picked up")
	touch(6, tc.position, false)

	# Done screen: no words; the robot's memory pictures parade around it.
	guard = 0
	while level.phase != level.Phase.DONE and guard < 4000:
		guard += 1
		await process_frame
	check(level.phase == level.Phase.DONE and robot.celebrate, "when the round is done, the robot's pictures parade")
	level.restart()
	check(not robot.celebrate, "a new round stops the parade")

	print("play checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
