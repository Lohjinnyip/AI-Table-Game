extends SceneTree
## Check: level 1 played start to finish with simulated touches. Run from the game folder:
##   godot --headless --path . --script res://tests/check_level1.gd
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


## Drag a belt card into the right basket with touch number i.
func teach_one(i: int, card) -> void:
	var to: Vector2 = level.basket_pos(card.item["apple"])
	touch(i, card.position, true)
	drag(i, card.position.lerp(to, 0.5))
	drag(i, to)
	touch(i, to, false)


func _initialize() -> void:
	Engine.time_scale = 8.0
	level = load("res://scripts/level_teach.gd").new()
	root.add_child(level)
	await frames(30)
	check(level.belt.size() == 8, "8 cards on the belt at start")

	# Two players at once: grab two cards with two touches, and drop both in their right baskets.
	var a = level.belt[0]
	var b = level.belt[4]
	touch(0, a.position, true)
	touch(1, b.position, true)
	check(level.touches[0]["card"] == a and level.touches[1]["card"] == b, "two touches hold two different cards")
	touch(0, level.basket_pos(a.item["apple"]), false)
	touch(1, level.basket_pos(b.item["apple"]), false)
	await frames(20)
	check(level.learner.examples.size() == 2, "both drops were learned")

	# A card dropped on empty table goes back to the belt.
	var c = level.belt[0]
	touch(2, c.position, true)
	touch(2, level.CENTRE + Vector2(0, 360), false)
	check(c.state == "belt" and c in level.belt, "a card dropped outside the baskets returns to the belt")

	# Teach until the robot has 3 of each, then it should start trying by itself.
	var guard := 0
	while level.phase == level.Phase.TEACH and guard < 40:
		guard += 1
		# Like a kid, sort any kind the robot still needs (a not-apple when no apple is on the belt).
		var pick = null
		for card in level.belt:
			if card.state == "belt" and not card.tweened and level.learner.count(card.item["apple"]) < 3:
				pick = card
				break
		if pick == null:
			await frames(10)
			continue
		teach_one(3, pick)
		await frames(15)
	check(level.learner.count(true) >= 3 and level.learner.count(false) >= 3, "robot has 3 apples and 3 not-apples")
	await frames(60)
	check(level.phase == level.Phase.TRY, "robot moves on to trying new cards")

	# Let the robot sort all 5 cards (mistakes fix themselves after a few seconds).
	guard = 0
	while level.phase != level.Phase.DONE and guard < 4000:
		guard += 1
		await process_frame
	check(level.phase == level.Phase.DONE, "robot sorted all 5 new cards")
	check(level.results.size() == 5, "5 results recorded (%s)" % [level.results])

	# A cup left on the table: a touch that never moves stops holding its card.
	level.restart()
	await frames(20)
	var cup_card = level.belt[2]
	touch(5, cup_card.position, true)
	await frames(10)
	var start: float = level.time
	while level.time - start < level.STUCK_SECONDS + 1.0:
		await process_frame
	check(level.touches[5]["ignored"] and level.touches[5]["card"] == null and cup_card.state == "belt",
		"a still touch (cup) lets go of its card after %d s" % level.STUCK_SECONDS)
	touch(5, cup_card.position, false)

	# Nobody touches for a minute: the level resets itself.
	var any = level.belt[0]
	teach_one(6, any)
	await frames(15)
	start = level.time
	while level.time - start < level.IDLE_RESET + 1.0:
		await process_frame
	check(level.learner.examples.is_empty() and level.phase == level.Phase.TEACH, "resets after %d s with no touches" % level.IDLE_RESET)

	print("level 1 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
