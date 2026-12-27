extends SceneTree
## Check: world 2, level 3, "You pick the rule" in the fruit shop, with simulated touches. Run from the game folder:
##   godot --headless --path . --script res://tests/check_shop_rule.gd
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


func move(card, to: Vector2) -> void:
	touch(1, card.position, true)
	drag(1, card.position.lerp(to, 0.5))
	drag(1, to)
	touch(1, to, false)
	await frames(30)


func token(r: String):
	for t in level.tokens:
		if t.rule == r:
			return t
	return null


func serve_until(until: Callable) -> void:
	var guard := 0
	while not until.call() and guard < 80:
		guard += 1
		var served := false
		for b in 2:
			if level.is_waiting(b) and level.phase == level.Phase.TEACH:
				for c in level.belt:
					if c.state == "belt" and not c.tweened and level.wants(c.item, level.customers[b]["want"]):
						await move(c, level.spot_pos(b))
						served = true
						break
			if served:
				break
		if not served:
			await frames(10)


func play_round(r: String) -> void:
	check(await wait_until(func(): return level.stage == "choose" and token(r) != null), "rule tokens on the shelf, no customers")
	await move(token(r), level.CENTRE)
	check(level.rule == r, "dropping \"%s\" on the robot chooses it" % r)
	check(await wait_until(func(): return level.stage == "play" and (level.is_waiting(0) or level.is_waiting(1))), "customers come")
	var yes_ok := true
	for c in level.belt:
		yes_ok = yes_ok and c.item["apple"] == level.is_yes(r, c.item["kind"])
	check(yes_ok, "fruit on the shelf follows the rule")
	await serve_until(func(): return level.phase != level.Phase.TEACH)
	check(await wait_until(func(): return level.phase == level.Phase.TRY), "the robot serves \"%s\" customers" % r)
	check(await wait_until(func(): return level.stage in ["between", "done"], 12000), "it served 3 right (%d \"no thanks\")" % level.wrong)


func _initialize() -> void:
	Engine.time_scale = 8.0
	level = load("res://scripts/level_shop_rule.gd").new()
	level.fixed = true   # any fruit, as before: tests/check_shop_random.gd covers the random stocks
	root.add_child(level)
	await frames(20)
	check(level.tokens.size() == 3 and level.belt.is_empty(), "three rule tokens, no fruit yet")
	check(not level._tutorial_on(), "no tutorial hand on level 3")
	# A hard swipe at the robot slides back.
	var t = token("round")
	t.position = level.CENTRE + Vector2(0, 300)
	t.target_pos = t.position
	level.toss_vel = Vector2(0, -2600)
	level._drop(t, -1)
	level.toss_vel = Vector2.ZERO
	check(level.rule == "" and t.state == "belt", "a hard swipe doesn't choose")

	await play_round("red")
	check(await wait_until(func(): return level.stage == "choose" and level.round_no == 2), "round 2: the robot forgets, two rules left")
	check(level.learner.examples.is_empty() and level.tokens.size() == 2 and token("red") == null, "memory empty, red is used")
	await play_round("leaf")
	check(level.stage == "done" and level.phase == level.Phase.DONE, "two rules taught: done")

	level.restart()
	await frames(10)
	check(level.stage == "choose" and level.tokens.size() == 3 and level.round_no == 1, "restart: three rules again")
	print("shop level 3 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
