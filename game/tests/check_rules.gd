extends SceneTree
## Check: world 1, "Rules or learning?" as two cooks (a rule cook with a recipe card, a robot cook that learns the
## kids' sandwich style). Run from the game folder:
##   godot --headless --path . --script res://tests/check_rules.gd
## Exits with code 1 if a check fails.

const Rules := preload("res://scripts/level_rules.gd")

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func touch(i: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = level.to_global(pos)
	e.pressed = pressed
	level._input(e)


func drag(i: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = level.to_global(pos)
	level._input(e)


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait_until(cond: Callable, max_frames := 2000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


func tap(i: int, p: Vector2) -> void:
	touch(i, p, true)
	touch(i, p, false)
	await frames(2)


## Take `kind` from the pantry (the first bin holding it) and carry it to `to`.
func bring(kind: String, to: Vector2) -> void:
	var b: int = level.pantry.find(kind)
	var from: Vector2 = level.bin_pos(b)
	touch(1, from, true)
	await frames(2)
	drag(1, from.lerp(to, 0.5))
	await frames(2)
	drag(1, to)
	await frames(3)
	touch(1, to, false)
	await frames(2)


func roles(layers: Array) -> Array:
	return layers.map(func(k): return Rules.INGREDIENTS[k]["role"])


func show_sandwich(layers: Array) -> void:
	for k in layers:
		var n: int = level.show_plate.size()
		var shown: int = level.learner.shown.size()
		await bring(k, level.show_pos())
		await wait_until(func(): return level.show_plate.size() > n or level.learner.shown.size() > shown, 200)


func _initialize() -> void:
	Engine.time_scale = 4.0
	BeltLevel.shared_turn = 0.0
	level = Rules.new()
	root.add_child(level)
	await frames(20)

	# Layout: bins, recipe steps, plates, the teaching plate, the cooks, the robot's memory, the bell, the house
	# buttons: nothing overlaps, all inside the table.
	var spots := []
	for i in Rules.BIN_ANGLES.size():
		spots.append([level.bin_pos(i), Rules.BIN_SIZE])
	for i in Rules.LAYERS:
		spots.append([level.step_pos(i), Rules.STEP_R])
	for side in [true, false]:
		spots.append([level.plate_pos(side), Rules.PLATE_R])
	spots.append([level.show_pos(), Rules.PLATE_R])
	spots.append([BeltLevel.CENTRE + Rules.RULE_AT, 72.0])
	spots.append([BeltLevel.CENTRE + Rules.ROBOT_AT, Robot.BODY_R])
	for i in Rules.MEMORY_ANGLES.size():
		spots.append([level.memory_pos(i), 34.0])
	spots.append([BeltLevel.CENTRE, Rules.BELL_R])
	for a in HomeButton.SPOT_ANGLES:
		spots.append([BeltLevel.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R])
	var clear := true
	for i in spots.size():
		if spots[i][0].distance_to(BeltLevel.CENTRE) + spots[i][1] > BeltLevel.TABLE_R - 4.0:
			clear = false
			print("   off the table: %s" % [spots[i][0] - BeltLevel.CENTRE])
		for j in range(i + 1, spots.size()):
			if spots[i][0].distance_to(spots[j][0]) < spots[i][1] + spots[j][1] + 4.0:
				clear = false
				print("   overlap: %s and %s" % [spots[i][0] - BeltLevel.CENTRE, spots[j][0] - BeltLevel.CENTRE])
	check(clear, "nothing on the table overlaps, and everything is on it")

	check(level.phase == Rules.Phase.SETUP and level.card == ["", "", "", ""] and level.learner.shown.is_empty(),
		"round 1: an empty recipe card and a robot that hasn't seen a sandwich")
	await tap(0, BeltLevel.CENTRE)
	check(level.phase == Rules.Phase.SETUP and level.step_wobble[0] > 0.0 and level.show_wobble > 0.0,
		"the bell waits until the card is written and the robot has seen sandwiches (what's missing wiggles)")

	# Write the recipe card: drag ingredients onto its steps. A tap rubs a step out.
	await bring("cheese", level.step_pos(0))
	check(level.card[0] == "cheese", "an ingredient dropped on a step writes that step")
	await tap(0, level.step_pos(0))
	check(level.card[0] == "", "tapping a written step rubs it out")
	var recipe := ["bread", "lettuce", "cheese", "bread"]
	for i in Rules.LAYERS:
		await bring(recipe[i], level.step_pos(i))
	check(level.card == recipe, "the card says: bread, lettuce, cheese, bread")
	await bring("jam", BeltLevel.CENTRE + Vector2(-60, 140))
	await frames(20)
	check(level.loose.is_empty() and level.card == recipe and level.show_plate.is_empty(),
		"an ingredient let go anywhere else goes back to the pantry")

	# Show the robot two sandwiches in the same style.
	await show_sandwich(recipe)
	check(level.learner.shown.size() == 1 and level.show_plate.is_empty(), "four layers on the teaching plate: the robot keeps the sandwich")
	await show_sandwich(recipe)
	check(level.all_set(), "with the card written and two sandwiches shown, the bell is ready")

	# Ring: the delivery has no lettuce or cheese today. The rule cook stops; the robot uses what is like them.
	await tap(0, BeltLevel.CENTRE)
	check(level.phase == Rules.Phase.COOK and not "lettuce" in level.pantry and "cucumber" in level.pantry
		and not "cheese" in level.pantry and "egg" in level.pantry, "the bell: today's delivery has cucumber and egg instead of lettuce and cheese")
	await wait_until(func(): return level.phase != Rules.Phase.COOK, 1500)
	check(level.rule_stuck == 1 and level.rule_plate == ["bread"], "the rule cook follows its card and stops at the lettuce it can't find")
	check(roles(level.robot_plate) == ["bread", "green", "protein", "bread"] and "cucumber" in level.robot_plate,
		"the robot makes a sandwich in the kids' style with what there is: bread, something green, a filling, bread (%s)" % str(level.robot_plate))
	check(level.phase == Rules.Phase.RESULTS, "then it waits: fix the card and ring again")

	# Fix the card with the new ingredients and ring again: both cooks finish, and the round is done.
	await bring("cucumber", level.step_pos(1))
	await bring("egg", level.step_pos(2))
	await tap(0, BeltLevel.CENTRE)
	await wait_until(func(): return level.phase != Rules.Phase.COOK, 1500)
	check(level.phase == Rules.Phase.DONE and level.rule_plate == ["bread", "cucumber", "egg", "bread"] and level.robot.celebrate,
		"with the card fixed, both cooks make a sandwich: the round is done")

	# The robot really copies the style it was shown: a sweet style gives sweet sandwiches.
	var l := Rules.SandwichLearner.new()
	l.shown = [["bread", "jam", "banana", "bread"], ["bread", "jam", "banana", "bread"]]
	var sweet := l.make(["bread", "honey", "strawberry", "egg", "cucumber"])
	check(roles(sweet) == ["bread", "sweet", "sweet", "bread"],
		"shown jam and banana sandwiches, it makes sweet ones from honey and strawberries when that's what there is (%s)" % str(sweet))

	# Round 2: another pantry and look, an empty card, a robot that starts over.
	await wait_until(func(): return level.phase_time > 2.5, 400)
	await tap(3, level.robot.position)
	check(level.round_i == 1 and level.look == 1 and level.card == ["", "", "", ""] and level.learner.shown.is_empty()
		and "honey" in level.pantry, "round 2: a new pantry and look, an empty card, a robot that starts over")

	print("rules-or-learning checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
