extends SceneTree
## Check: world 2, level 2, "More examples, better robot" in the fruit shop, with simulated touches. Run from the
## game folder:
##   godot --headless --path . --script res://tests/check_shop_more.gd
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


func hand(card, b: int) -> void:
	var to: Vector2 = level.spot_pos(b)
	touch(1, card.position, true)
	drag(1, card.position.lerp(to, 0.5))
	drag(1, to)
	touch(1, to, false)
	await frames(30)


## Serve waiting customers what they want, until `until` is true.
func serve_until(until: Callable) -> void:
	var guard := 0
	while not until.call() and guard < 80:
		guard += 1
		var served := false
		for b in 2:
			if level.is_waiting(b):
				for c in level.belt:
					if c.state == "belt" and not c.tweened and level.wants(c.item, level.customers[b]["want"]):
						await hand(c, b)
						served = true
						break
			if served:
				break
		if not served:
			await frames(10)


func _initialize() -> void:
	Engine.time_scale = 8.0
	level = load("res://scripts/level_shop_more.gd").new()
	level.fixed = true   # any fruit, as before: tests/check_shop_random.gd covers the random stocks
	root.add_child(level)
	check(await wait_until(func(): return level.is_waiting(0) or level.is_waiting(1)), "customers come; two robot helpers")
	check(not level._tutorial_on(), "no tutorial hand on level 2")
	check(level.robots.size() == 2 and level.stage == "teach_both", "both robots watch at first")

	await serve_until(func(): return level.stage != "teach_both")
	check(level.stage == "teach_b" and level.learners[0].examples.size() == 2, "after 2 fruits, robot A naps")
	check(await wait_until(func(): return level.asleep(0), 300), "robot A is asleep")

	await serve_until(func(): return level.stage != "teach_b")
	check(level._full(1) and level.learners[0].examples.size() == 2, "robot B saw 4 of each; A still only 2")
	check(await wait_until(func(): return level.stage == "race"), "the race: both robots serve")
	check(await wait_until(func(): return level.stage == "after_race", 12000), "each robot served 3 customers")
	var a: int = level.star_count(0)
	var b: int = level.star_count(1)
	print("      race stars: A %d, B %d" % [a, b])
	check(b >= a, "the robot that saw more examples got at least as many stars")

	check(await wait_until(func(): return level.stage == "teach_a"), "catch up: robot B naps, A learns")
	await serve_until(func(): return level.stage != "teach_a")
	check(level._full(0), "robot A saw 4 of each too")
	check(await wait_until(func(): return level.stage == "done", 12000), "rematch done")
	print("      rematch stars: A %d, B %d" % [level.star_count(0), level.star_count(1)])
	check(level.robots[0].celebrate and level.robots[1].celebrate, "both robots celebrate")

	level.restart()
	await frames(10)
	check(level.stage == "teach_both" and level.learners[0].examples.is_empty() and level.learners[1].examples.is_empty(), "restart: a fresh shop")
	print("shop level 2 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
