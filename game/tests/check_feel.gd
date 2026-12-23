extends SceneTree
## Check: the small touches that make the table feel alive (ideas taken from Pok Pok). Run from the game folder:
##   godot --headless --path . --script res://tests/check_feel.gd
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


func _initialize() -> void:
	Engine.time_scale = 4.0
	level = load("res://scripts/level_shop.gd").new()
	root.add_child(level)
	await frames(20)
	while not (level.is_waiting(0) and level.is_waiting(1)):   # the shop's two customers stand where baskets were
		await process_frame

	# Picking up a card: it rises (bigger shadow) and both customers say "hand it here".
	var c = level.belt[0]
	var away: Vector2 = level.CENTRE + Vector2(0, 360)
	touch(0, c.position, true)
	drag(0, away)
	await wait(0.5)
	check(c.lifted and c.lift > 0.99, "a held card is lifted")
	check(level.basket_open[0] > 0.99 and level.basket_open[1] > 0.99, "both baskets open while a card is held")
	check(level.basket_hover[0] < 0.01 and level.basket_hover[1] < 0.01, "no basket is hovered while the card is away from them")

	# Over the right-hand customer: only that one opens further.
	drag(0, level.basket_pos(false))
	await wait(0.3)
	check(level.basket_hover[1] > 0.99 and level.basket_hover[0] < 0.01, "only the basket under the card opens further")

	# Let go away from the baskets: the card goes back down and the baskets close.
	drag(0, away)
	touch(0, away, false)
	await wait(0.5)
	check(not c.lifted and c.lift < 0.01, "a card let go goes back down")
	check(level.basket_open[0] < 0.01 and level.basket_open[1] < 0.01, "the baskets close when nobody holds a card")

	# Teach one card so the robot has something to polish, then leave the table alone.
	var t = level.belt[1]
	touch(1, t.position, true)
	touch(1, level.spot_pos(0), false)
	await wait(0.5)
	var robot: Robot = level.robot
	var seen := {}
	var start: float = level.time
	while level.time - start < 40.0:
		if robot.idle_act() != "":
			seen[robot.idle_act()] = true
		await process_frame
	check(seen.size() >= 2, "left alone, the robot does little things by itself (%s)" % [seen.keys()])

	# Any touch near the robot stops what it is doing, so it can watch the player.
	while robot.idle_act() == "":
		await process_frame
	touch(2, level.CENTRE + Vector2(250, 250), true)
	check(robot.idle_act() == "", "a touch stops the idle action")
	touch(2, level.CENTRE + Vector2(250, 250), false)

	print("feel checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
