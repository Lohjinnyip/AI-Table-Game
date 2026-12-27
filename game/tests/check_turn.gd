extends SceneTree
## Check: turning the game (rest a finger on the rim 0.3 s, then drag) and the belt (rest on an empty spot of it 0.1 s,
## then drag), one finger at a time, never by accident; and the secret (half a turn in one go: a dizzy robot). Run from the game folder:
##   godot --headless --path . --script res://tests/check_turn.gd

var failed := 0
var level: BeltLevel


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func touch(i: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = pos
	e.pressed = pressed
	root.push_input(e, true)


func drag(i: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = pos
	root.push_input(e, true)


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait(seconds: float) -> void:
	var start := level.time
	while level.time - start < seconds:
		await process_frame


func at(a: float, r: float) -> Vector2:
	return BeltLevel.CENTRE + Vector2.from_angle(a) * r


## Drag finger i round the centre from angle a0 by da, at radius r, in small steps.
func swing(i: int, a0: float, da: float, r: float) -> void:
	for k in range(1, 11):
		drag(i, at(a0 + da * k / 10.0, r))
		await frames(1)


## An angle on the belt with no card near it (a gap), in screen terms.
func belt_gap() -> float:
	for k in 72:
		var a := k * TAU / 72.0
		var local := level.to_local(at(a, BeltLevel.BELT_R))
		if level._card_at(local) == null and level.belt.all(func(c): return c.position.distance_to(local) > 110.0):
			return a
	return 0.0


func _initialize() -> void:
	BeltLevel.shared_turn = 0.0
	level = load("res://scripts/level_shop.gd").new()
	root.add_child(level)
	await frames(30)
	var rim := 0.9   # an angle clear of the house buttons
	var rim_r := 520.0

	# A quick drag on the rim does nothing: the finger has to rest first.
	touch(0, at(rim, rim_r), true)
	await frames(2)
	await swing(0, rim, 0.4, rim_r)
	touch(0, at(rim + 0.4, rim_r), false)
	check(is_zero_approx(level.board_turn), "a quick drag on the rim doesn't turn the game")

	# Rest on the rim, then drag: the whole game turns with the finger.
	touch(0, at(rim, rim_r), true)
	await wait(0.6)
	check(level.turners["board"] == 0, "a finger resting on the rim a moment gets ready to turn the game")
	touch(1, at(rim + 2.0, rim_r), true)
	await wait(0.6)
	check(level.turners["board"] == 0 and not level.touches[1].has("turn"), "a second finger on the rim can't turn it too")
	await swing(0, rim, 1.4, rim_r)
	check(absf(level.board_turn - 1.4) < 0.02 and is_equal_approx(level.rotation, level.board_turn),
		"dragging turns the whole game round the centre (%.2f of 1.4)" % level.board_turn)
	touch(0, at(rim + 1.4, rim_r), false)
	touch(1, at(rim + 2.0, rim_r), false)
	await frames(2)
	check(level.turners["board"] == -1, "letting go stops the finger turning it")
	await wait(0.6)
	check(is_equal_approx(level.board_turn, PI / 2.0),
		"then it eases square to the nearest quarter turn (%.2f of %.2f)" % [level.board_turn, PI / 2.0])

	# The turned game still answers touches in the right place: grab a belt card where it is on screen.
	await wait(0.5)
	var c: Card = null
	for b in level.belt:
		if b.state == "belt" and not b.tweened:
			c = b
			break
	var on_screen := level.to_global(c.position)
	touch(2, on_screen, true)
	await frames(2)
	check(level.touches[2]["card"] == c, "in a turned game, touching a card where it shows picks up that card")
	await wait(0.7)
	check(level.turners["belt"] == -1 and level.turners["board"] == -1, "a finger holding a card never turns anything")
	touch(2, on_screen, false)
	await frames(5)

	# Rest on an empty spot of the belt, then drag: the belt turns.
	var g := belt_gap()
	var before := {}
	for b in level.belt:
		before[b] = b.belt_angle
	touch(3, at(g, BeltLevel.BELT_R), true)
	await wait(0.6)
	check(level.turners["belt"] == 3, "a finger resting on an empty spot of the belt gets ready to turn it")
	var t0 := level.time
	await swing(3, g, 0.6, BeltLevel.BELT_R)
	var moved := true
	for b in level.belt:
		if before.has(b) and b.state == "belt":
			var own: float = BeltLevel.BELT_SPEED * (level.time - t0 + 0.0)
			moved = moved and absf(b.belt_angle - before[b] - 0.6) < 0.12 + own
	check(moved and is_equal_approx(level.board_turn, PI / 2.0), "dragging turns the belt's cards with the finger, not the game")
	touch(3, at(g + 0.6, BeltLevel.BELT_R), false)

	# A small turn doesn't make the robot dizzy; the secret: half way round in one go does.
	var robot: Robot = level._robots()[0]
	await wait(3.0)
	touch(4, at(rim, rim_r), true)
	await wait(0.4)
	await swing(4, rim, 1.0, rim_r)
	check(robot.mood() != "dizzy", "a small turn doesn't make the robot dizzy")
	await swing(4, rim + 1.0, 2.0, rim_r)
	check(robot.mood() == "dizzy", "the secret: turning the game half way round in one go makes the robot dizzy")
	touch(4, at(rim + 3.0, rim_r), false)
	await wait(0.6)
	check(is_equal_approx(level.board_turn, snappedf(level.board_turn, PI / 2.0)), "after any turn the game ends up square")

	# With 2 or more players the rim never turns the game (it would carry every kid's slice away); belts still turn.
	Players.setup(2, PI / 2.0)
	var turn_before := level.board_turn
	touch(5, at(rim, rim_r), true)
	await wait(0.6)
	await swing(5, rim, 0.6, rim_r)
	check(level.turners["board"] == -1 and is_equal_approx(level.board_turn, turn_before), "with 2 players, resting on the rim doesn't turn the game")
	touch(5, at(rim + 0.6, rim_r), false)
	await frames(2)
	Players.reset()

	# The menu starts the next visitors unturned; a world keeps its turn from level to level.
	check(is_equal_approx(BeltLevel.shared_turn, level.board_turn) and not is_zero_approx(level.board_turn),
		"the turn is kept for the world's next level")
	var menu: Node2D = load("res://scripts/menu.gd").new()
	root.add_child(menu)
	await frames(2)
	check(is_zero_approx(BeltLevel.shared_turn), "the menu sets it back for the next visitors")
	print("turning checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)