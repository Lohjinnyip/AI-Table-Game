extends SceneTree
## Check: world 2, level 1, "The fruit shop", played start to finish with simulated touches. Run from the game folder:
##   godot --headless --path . --script res://tests/check_shop.gd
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


func hand(i: int, card, b: int) -> void:
	var to: Vector2 = level.spot_pos(b)
	touch(i, card.position, true)
	drag(i, card.position.lerp(to, 0.5))
	drag(i, to)
	touch(i, to, false)
	await frames(30)


## A belt card the customer at spot b wants (or, with `wrong`, one they don't).
func card_for(b: int, wrong := false):
	for c in level.belt:
		if c.state == "belt" and not c.tweened and level.wants(c.item, level.customers[b]["want"]) != wrong:
			return c
	return null


func _initialize() -> void:
	Engine.time_scale = 8.0
	level = load("res://scripts/level_shop.gd").new()
	level.fixed = true   # any fruit, as before: tests/check_shop_random.gd covers the random stocks
	root.add_child(level)
	check(await wait_until(func(): return level.is_waiting(0) and level.is_waiting(1)), "two customers walk up and wait")
	check(not level.show_baskets and level.belt.size() == 8, "no baskets: fruit on the shelf, customers instead")
	var hand: Dictionary = level._tutorial_move()
	check(level._tutorial_on() and hand.has("card") and level.belt.has(hand["card"])
		and [0, 1].any(func(b): return hand["to"] == level.spot_pos(b) and level.wants(hand["card"].item, level.customers[b]["want"])),
		"tutorial hand (level 1): it hands a customer the fruit they want")

	# A wrong fruit: the customer says no thanks, the fruit goes back, and the robot still learns from it.
	var b0: int = 0 if level.customers[0]["want"] == "apple" else 1
	var wrong = card_for(b0, true)
	await hand(1, wrong, b0)
	check(level.customers[b0]["state"] in ["no", "wait"] and wrong in level.belt, "the wrong fruit: \"no thanks\", back on the shelf")
	check(level.learner.examples.size() == 1 and level.learner.examples[0]["label"] == wrong.item["apple"], "the robot remembers it")

	# A fruit dropped on the empty table goes back to the shelf.
	var c = level.belt[0]
	touch(2, c.position, true)
	touch(2, level.CENTRE + Vector2(0, 330), false)
	check(c.state == "belt" and c in level.belt, "a fruit let go on the table goes back to the shelf")

	# Serve customers until the robot has 3 of each.
	var guard := 0
	var happy := 0
	while level.phase == level.Phase.TEACH and guard < 60:
		guard += 1
		var served := false
		for b in 2:
			if level.is_waiting(b):
				var want = card_for(b)
				if want != null:
					await hand(3, want, b)
					happy += 1
					served = true
					break
		if not served:
			await frames(10)
	check(happy >= 3, "kids served %d customers what they wanted" % happy)
	check(level.learner.count(true) >= 3 and level.learner.count(false) >= 3, "the robot saw 3 apples and 3 other fruits")
	check(await wait_until(func(): return level.phase == level.Phase.TRY), "the robot starts serving")
	check(not level._tutorial_on(), "no tutorial hand while the robot serves")
	check(await wait_until(func(): return level.customers.any(func(cu): return cu != null and cu["want"] == "apple" and cu["state"] == "wait")), "apple customers come")

	# The robot serves by itself; "no thanks" teaches it.
	check(await wait_until(func(): return level.phase == level.Phase.DONE, 12000), "the robot served %d apples right (%d \"no thanks\")" % [level.right, level.wrong])
	check(level.right >= level.TRY_RIGHT, "4 right serves")
	print("      results: %s" % [level.results])

	level.restart()
	await frames(10)
	check(level.phase == level.Phase.TEACH and level.learner.examples.is_empty(), "restart: a fresh shop")
	print("shop checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
