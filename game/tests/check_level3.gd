extends SceneTree
## Check: level 3 ("you pick the rule") played start to finish with simulated touches. Run from the game folder:
##   godot --headless --path . --script res://tests/check_level3.gd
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


## Drags something from where it is to `to` with touch number i, in a few steps.
func move(i: int, from: Vector2, to: Vector2) -> void:
	touch(i, from, true)
	drag(i, from.lerp(to, 0.5))
	drag(i, to)
	touch(i, to, false)


func token_rules() -> Array:
	return level.tokens.map(func(t): return t.rule)


## Drags the token for rule r into the robot.
func choose(r: String) -> void:
	for t in level.tokens:
		if t.rule == r:
			move(1, t.position, level.CENTRE)
			return


func token(r: String) -> Card:
	for t in level.tokens:
		if t.rule == r:
			return t
	return null


## Tosses the token for rule r: picks it up, carries it 100 px toward the middle, and lets go while moving at
## `speed`, aimed `miss` px to one side of the robot's middle. (The check sets the finger's speed directly: at 8x
## speed the frames are too far apart for the level to measure it.)
func toss(r: String, speed: float, miss: float) -> void:
	var t := token(r)
	var from: Vector2 = t.position
	var p := from.lerp(level.CENTRE, 100.0 / from.distance_to(level.CENTRE))
	touch(2, from, true)
	drag(2, p)
	var aim: Vector2 = level.CENTRE + (level.CENTRE - p).orthogonal().normalized() * miss
	level.touches[2]["vel"] = (aim - p).normalized() * speed
	level.touches[2]["vel_at"] = level.time
	touch(2, p, false)


## Teaches the robot (correctly) until it starts trying new cards. Like a kid, it sorts any card the robot still
## needs: a "no" card when no "yes" card is on the belt, which also makes the belt top up.
func teach_round() -> void:
	var guard := 0
	while level.phase == level.Phase.TEACH and level.stage == "play" and guard < 60:
		guard += 1
		var pick = null
		for card in level.belt:
			var yes: bool = card.item["apple"]
			if card.state == "belt" and not card.tweened and level.learner.count(yes) < 3:
				pick = card
				break
		if pick == null:
			await frames(10)
			continue
		move(3, pick.position, level.basket_pos(pick.item["apple"]))
		await frames(15)


func wait_until(cond: Callable, max_frames := 6000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


func belt_follows_rule() -> bool:
	for card in level.belt:
		var kind: String = card.item["kind"]
		if kind in level.SKIP[level.rule] or card.item["apple"] != level.is_yes(level.rule, kind):
			return false
	return true


func _initialize() -> void:
	Engine.time_scale = 8.0
	level = load("res://scripts/level_rule.gd").new()
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(30)
	check(level.tokens.size() == 3 and level.belt.is_empty() and level.rule == "", "3 rule tokens on the belt, no cards, no rule yet")
	check(level.learner.learn_clues, "the robot works out which clues matter")

	# A token dropped on empty table goes back to the belt.
	var t0 = level.tokens[0]
	move(1, t0.position, level.CENTRE + Vector2(0, 330))
	await frames(5)
	check(level.stage == "choose" and t0.state == "belt" and level.rule == "", "a token dropped away from the robot goes back to the belt")

	# Round 1: drag "round" into the robot.
	choose("round")
	await frames(5)
	check(level.rule == "round" and level.tokens.is_empty(), "dragging the round token into the robot chooses the round rule")
	check(await wait_until(func(): return level.stage == "play" and level.belt.size() == 8, 600), "then 8 cards come round")
	check(belt_follows_rule(), "every card's answer follows the round rule, with no hard-to-call cards")

	await teach_round()
	check(level.learner.count(true) >= 3 and level.learner.count(false) >= 3, "robot learned 3 round and 3 not-round")
	check(await wait_until(func(): return level.stage == "between"), "robot sorts its new cards, then round 1 ends")
	var right1: int = level.results.count("right")
	check(level.results.size() == level.RULE_TESTS, "robot sorted %d new cards in round 1" % level.RULE_TESTS)

	# Round 2: the robot forgets, and only the two other rules come round.
	check(await wait_until(func(): return level.stage == "choose" and level.round_no == 2, 600), "round 2 starts")
	check(level.learner.examples.is_empty(), "the robot empties its memory for the new rule")
	var left := token_rules()
	left.sort()
	check(left == ["leaf", "red"], "only the two other rules come round (%s)" % [left])
	# Tossing: a hard swipe at the robot, or a gentle toss that would miss it, slides back; a gentle toss counts.
	toss("leaf", 3000.0, 0.0)
	await frames(5)
	check(level.stage == "choose" and level.rule == "" and token("leaf").state == "belt", "a hard swipe at the robot slides back")
	toss("leaf", 1200.0, 150.0)
	await frames(5)
	check(level.stage == "choose" and level.rule == "" and token("leaf").state == "belt", "a gentle toss that misses the robot slides back")
	toss("red", 1200.0, 20.0)
	await frames(5)
	check(level.rule == "red" and level.tokens.is_empty(), "a gentle toss at the robot chooses the red rule")
	check(await wait_until(func(): return level.stage == "play" and level.belt.size() == 8, 600), "then cards come round")
	check(belt_follows_rule(), "every card's answer follows the red rule")
	await teach_round()
	check(await wait_until(func(): return level.phase == level.Phase.TRY and level.tests.size() > 0, 600), "robot tries new cards")
	var show: String = level.showcase_kind
	check(show != "" and level.tests[0]["kind"] == show and level.is_yes("round", show) != level.is_yes("red", show),
		"the first new card flips between the rules (%s)" % show)

	check(await wait_until(func(): return level.phase == level.Phase.DONE), "round 2 ends and the level is done")
	var right2: int = level.results.count("right")
	check(right1 + right2 >= 5, "the robot learned both rules: %d of 8 new cards right first time" % (right1 + right2))
	check(await wait_until(func(): return finished[0], 3000), "the level says it is finished, so the world can move on")

	# Idle reset: back to choosing, with all 3 rules.
	level.restart()
	await frames(10)
	check(level.round_no == 1 and level.stage == "choose" and level.tokens.size() == 3, "restart: round 1, 3 rule tokens again")

	print("level 3 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
