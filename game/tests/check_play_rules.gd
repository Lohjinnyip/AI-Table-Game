extends SceneTree
## Check: world 1, "Two cooks", as a play space (scripts/play_rules.gd). Kids stack sandwiches on the robot's teaching
## plate and it cooks in their style; the bell makes both cooks cook; a delivery stops the rule cook with a "?" while
## the robot copes; the wishes (a style, the rule cook, customers) come true and the kitchen grows (a new look and
## pantry, the toaster, the cafe); the toys work; the hint hand; restart; never stuck, alone or with 2 to 4 players
## (wishes played by machine, with random kid noise in between). Run from the game folder:
##   godot --headless --path . --script res://tests/check_play_rules.gd
## Exits with code 1 if a check fails.

const Play := preload("res://scripts/play_rules.gd")
const Rules := preload("res://scripts/level_rules.gd")

var failed := 0
var level: Node2D
var rng := RandomNumberGenerator.new()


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


func carry(i: int, from: Vector2, to: Vector2) -> void:
	touch(i, from, true)
	await frames(2)
	drag(i, from.lerp(to, 0.5))
	await frames(2)
	drag(i, to)
	await frames(3)
	touch(i, to, false)
	await frames(6)


func bring(kind: String, to: Vector2) -> void:
	await carry(1, level.bin_pos(level.pantry.find(kind)), to)


func roles(layers: Array) -> Array:
	return layers.map(func(k): return Rules.INGREDIENTS[k]["role"])


func first_of(role: String) -> String:
	for k in level.pantry:
		if Rules.INGREDIENTS[k]["role"] == role:
			return k
	return ""


func cooked() -> void:
	await frames(3)
	await wait_until(func(): return level.phase != Rules.Phase.COOK and level._flying == 0, 1500)


## Does one move from the level's next_move (what the hint hand would show), as a kid's finger would.
func do_move(m: Dictionary) -> void:
	if m.has("at"):
		await tap(2, m["at"])
	elif m.has("from"):
		await carry(2, m["from"], m["to"])


## A random thing a kid might do: drop an ingredient on a step, the teaching plate or the table; rub out a step; ring.
func noise() -> void:
	match rng.randi() % 6:
		0:
			await carry(3, level.bin_pos(rng.randi() % level.pantry.size()), level.step_pos(rng.randi() % 4))
		1:
			await carry(3, level.bin_pos(rng.randi() % level.pantry.size()), level.show_pos())
		2:
			await tap(3, level.step_pos(rng.randi() % 4))
		3:
			await tap(3, BeltLevel.CENTRE)
		4:
			await carry(3, level.bin_pos(rng.randi() % level.pantry.size()), BeltLevel.CENTRE + Vector2.from_angle(rng.randf() * TAU) * 200.0)
		_:
			await tap(3, level.robot.position)


## Plays until the current wish comes true and the kitchen has grown, by the hint hand's moves (with some kid noise).
## Returns whether it grew.
var play_made := []   # pictures made during play (not as the kitchen opened or grew): should stay empty


func play_wish(noisy := true) -> bool:
	var was: int = level.grow
	await frames(40)   # (the new wish's pictures are made as it starts)
	var keys: Array = Stamp._cache.keys()
	var cheered := false
	for guard in 300:
		if level.play == "cheer" and not cheered:
			cheered = true
			play_made.append_array(Stamp._cache.keys().filter(func(k): return not k in keys))
		if level.grow > was:
			return true
		if noisy and rng.randf() < 0.15 and level.play == "play":
			await noise()
		var m: Dictionary = level.next_move()
		if m.is_empty():
			await frames(8)
			continue
		await do_move(m)
		await frames(2)
	return level.grow > was


## Nothing overlaps and everything is on the table (the toys' and cafe's places too, even before they come).
func layout_ok(n: int) -> bool:
	var spots := []
	for i in level.bin_angles.size():
		spots.append(["bin", level.bin_pos(i), Rules.BIN_SIZE])
	var ks: float = level.ks
	var mid: Vector2 = (level.step_pos(0) + level.step_pos(3)) / 2.0
	spots.append(["card", mid, 0.0])
	for i in Rules.LAYERS:
		spots.append(["step", level.step_pos(i), Rules.STEP_R * ks])
	for side in [true, false]:
		spots.append(["plate", level.plate_pos(side), Rules.PLATE_R * ks])
	spots.append(["teach", level.show_pos(), Rules.PLATE_R * ks])
	spots.append(["rule cook", level.kit(Rules.RULE_AT), 62.0 * ks])
	spots.append(["robot", level.robot.position, Robot.BODY_R * ks])
	for i in Rules.SHOWN_MAX:
		spots.append(["memory", level.memory_pos(i), 34.0 * (1.0 if n < 3 else 0.58)])
	spots.append(["bell", BeltLevel.CENTRE, Rules.BELL_R])
	spots.append(["toaster", level.toaster_pos(), 56.0 * ks])
	spots.append(["customer", level.cust_pos(), 60.0 * level.cust_scale()])
	spots.append(["bubble", level.order_pos(), 62.0 * level.cust_scale()])
	spots.append(["wish", level.wish_pos(), 56.0 * level.wish_scale()])
	for a in HomeButton.SPOT_ANGLES:
		spots.append(["house", BeltLevel.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R])
	var ok := true
	for i in spots.size():
		if spots[i][1].distance_to(BeltLevel.CENTRE) + spots[i][2] > BeltLevel.TABLE_R - 4.0:
			ok = false
			print("   off the table: %s" % spots[i][0])
		for j in range(i + 1, spots.size()):
			if spots[i][2] == 0.0 or spots[j][2] == 0.0:
				continue
			if spots[i][1].distance_to(spots[j][1]) < spots[i][2] + spots[j][2] + 2.0:
				ok = false
				print("   overlap: %s and %s" % [spots[i][0], spots[j][0]])
	return ok


func _initialize() -> void:
	Engine.time_scale = 8.0
	seed(11)
	rng.seed = 5
	BeltLevel.shared_turn = 0.0
	Players.setup(1, PI / 2.0)
	level = Play.new()
	root.add_child(level)
	await frames(60)
	var keys_open := Stamp._cache.keys()

	# Opening: everything out, the card written, nothing grown, the first wish a sandwich style.
	check(layout_ok(1), "1 player: nothing overlaps, everything on the table (toaster and cafe places too)")
	check(level.grow == 0 and level.toys.is_empty() and level.wish["kind"] == "style" and level.wish["pattern"] in Play.STYLES.slice(0, Play.EASY),
		"it opens with no toys; the first wish is an easy sandwich style %s" % [level.wish.get("pattern")])
	check(not level.card.has("") and level.card.all(func(k): return k in level.pantry), "the rule cook's card comes written: %s" % [level.card])
	check(level.pantry.size() == 8 and level.learner.shown.is_empty(), "8 bins, and the robot knows nothing yet")
	var hand: Dictionary = level._tutorial_move()
	check(level._tutorial_on() and hand.has("from") and hand["to"] == level.show_pos(),
		"the hint hand shows the first step at once: an ingredient onto the teaching plate")
	check(level.robot_would_make().is_empty(), "with no examples the robot makes nothing")

	# The bell with nothing learned: the rule cook makes its card's sandwich; the robot doesn't cook.
	await tap(0, BeltLevel.CENTRE)
	check(level.phase == Rules.Phase.COOK and level.cook_rule and not level.cook_robot, "the bell: the rule cook cooks, the robot has nothing to copy yet")
	await cooked()
	check(level.rule_plate == level.card and level.rule_stuck < 0, "the rule cook made exactly its card: %s" % [level.rule_plate])

	# Teach: four layers make a sandwich; the robot keeps it and makes one itself, in the same style.
	var green := first_of("green")
	var sweet := first_of("sweet")
	var taught := ["bread", green, sweet, "bread"]
	for k in taught:
		await bring(k, level.show_pos())
	check(level.learner.shown.size() == 1 and level.show_plate.is_empty() and level.taught == 1,
		"four layers on the teaching plate: the robot keeps the sandwich")
	check(level.phase == Rules.Phase.COOK and level.cook_robot and not level.cook_rule, "and at once cooks one itself (the rule cook rests)")
	await cooked()
	check(roles(level.robot_plate) == roles(taught), "the robot's sandwich is in the kids' style: %s" % [level.robot_plate])
	check(level._tutorial_move().is_empty(), "once a sandwich is shown, the hand waits (no progress for %d s first)" % Play.PLAY_HINT_AFTER)
	level.goal_at = level.time - Play.PLAY_HINT_AFTER - 1.0
	check(not level._tutorial_move().is_empty(), "after a quiet while it hints again")

	# A tap on the teaching plate takes its top layer off; a tap on a step rubs it out; an ingredient re-writes it.
	await bring(green, level.show_pos())
	await tap(0, level.show_pos())
	check(level.show_plate.is_empty(), "a tap on the teaching plate takes the top layer off")
	var step2: String = level.card[2]
	await tap(0, level.step_pos(2))
	check(level.card[2] == "", "a tap on a step rubs it out")
	await bring(step2, level.step_pos(2))
	check(level.card[2] == step2, "an ingredient dropped on a step writes it")

	# A delivery: something on the card runs out, another of its kind comes; the rule cook stops at it, the robot copes.
	var before: Array = level.pantry.duplicate()
	level.deliver(true)
	var gone := ""
	for i in before.size():
		if before[i] != level.pantry[i]:
			gone = before[i]
			check(roles([before[i]]) == roles([level.pantry[i]]), "a delivery swaps %s for %s (the same kind)" % [before[i], level.pantry[i]])
	check(gone in level.card, "the delivery took something the rule cook's card names (%s)" % gone)
	await tap(0, BeltLevel.CENTRE)
	await cooked()
	check(level.rule_stuck >= 0 and level.card[level.rule_stuck] == gone, "the rule cook stops with a \"?\" at %s" % gone)
	check(level.robot_plate.size() == 4 and roles(level.robot_plate) == roles(taught) and level.robot_plate.all(func(k): return k in level.pantry),
		"the robot makes one in the same style with what there is: %s" % [level.robot_plate])
	var fix: Dictionary = level.next_move() if level.wish["kind"] == "rule" else level._card_fix(["bread", "green", "protein", "bread"])
	await do_move(fix)
	check(level.rule_stuck < 0 and level.card.all(func(k): return k in level.pantry), "the card fixed with what came instead: %s" % [level.card])

	# Sandwiches can be picked up: one to the robot (it eats it), one back on its plate.
	await tap(0, BeltLevel.CENTRE)
	await cooked()
	var rp: Array = level.robot_plate.duplicate()
	await carry(4, level.plate_pos(false), level.robot.position)
	await frames(10)
	check(level.robot_plate.is_empty() and level.loose.is_empty() and not level.resting.any(func(c): return c is Play.PlaySandwichCard),
		"a finished sandwich picked up off the plate and given to the robot: it eats it (%s)" % [rp])
	var rule_sw: Array = level.rule_plate.duplicate()
	await carry(4, level.plate_pos(true), level.plate_pos(true) + Vector2(4, 0))
	await frames(10)
	check(level.rule_plate == rule_sw, "picked up and put back: it goes back on its plate")

	# (Headless runs draw nothing, so this needs a window run: godot --path . --script res://tests/check_play_rules.gd)
	if DisplayServer.get_name() != "headless":
		var made: Array = Stamp._cache.keys().filter(func(k): return not k in keys_open)
		check(made.is_empty(), "no picture was made during all that play (teaching, cooking, a delivery, pickups): %s" % [made])

	# Five wishes in a row, by the hint hand's moves (with random kid noise between).
	var kinds := [level.wish["kind"]]
	var decos := [level.deco]
	for w in 5:
		var grew := await play_wish()
		check(grew, "wish %d (%s) came true; the kitchen grew" % [w + 1, kinds[-1]])
		if not grew:
			break
		kinds.append(level.wish["kind"])
		decos.append(level.deco)
		check(level.dots == 0 and level.play == "play" and level.pantry.size() == 8, "a new wish (%s) with no dots, a new pantry" % level.wish["kind"])
		if w == 0:
			check(level.toys.has("toaster") and not level.toys.has("cafe"), "after the first wish: the toaster")
		if w == 1:
			check(level.toys.has("cafe"), "after the second wish: the cafe")
	if DisplayServer.get_name() != "headless":
		check(play_made.is_empty(), "no picture was made during play in those wishes (customers, toaster, deliveries): %s" % [play_made])
	check(kinds.slice(0, 3) == ["style", "rule", "cafe"], "the wishes vary: %s" % [kinds])
	var no_repeat := true
	for i in range(1, kinds.size()):
		if kinds[i] == kinds[i - 1]:
			no_repeat = false
	check(no_repeat, "never the same kind of wish twice in a row")
	check(decos[0] != decos[1] and decos[1] != decos[2] and decos[2] != decos[3], "the kitchen changes look as it grows: %s" % [decos])

	# The toaster: a sandwich in, a toasted one out; the robot eats it.
	await wait_until(func(): return level.phase != Rules.Phase.COOK and level.play == "play", 1500)
	if level.learner.shown.is_empty():
		for k in ["bread", first_of("green"), first_of("protein"), "bread"]:
			await bring(k, level.show_pos())
	else:
		await tap(0, BeltLevel.CENTRE)
	await cooked()
	var sw: Array = level.robot_plate.duplicate()
	await carry(4, level.plate_pos(false), level.toaster_pos())
	await frames(5)
	check(not level.toast.is_empty(), "a sandwich dropped on the toaster goes in (%s)" % [sw])
	var toasted = null
	await wait_until(func(): return level.toast.is_empty(), 600)
	for c in level.resting:
		if c is Play.PlaySandwichCard and c.item["toasted"]:
			toasted = c
	check(toasted != null and toasted.item["sandwich"] == sw, "out pops the same sandwich, toasted")
	if toasted != null:
		await frames(20)
		await carry(4, toasted.position, level.robot.position)
		await frames(10)
		check(not is_instance_valid(toasted) or not level.resting.has(toasted), "the robot eats the toasted sandwich")
	await bring(first_of("sweet"), level.toaster_pos())
	await frames(10)
	check(level.toast.is_empty() and level.resting.size() >= 1, "an ingredient on the toaster hops back out (only sandwiches go in)")

	# The cafe: a wrong sandwich, a puzzled customer (it stays on the table); the right one, a happy customer.
	check(await wait_until(func(): return level.cust_here(), 1200), "a customer sits at the cafe with an order")
	var want: Array = level.cust["order"]
	var wrong := ["bread", "bread", "bread", "bread"]
	level.rule_plate.assign(wrong)
	level.rule_stuck = -1
	await wait_until(func(): return level.phase != Rules.Phase.COOK, 1500)
	await carry(4, level.plate_pos(true), level.cust_pos())
	await frames(10)
	check(level.cust["state"] in ["unsure", "wait"] and level.resting.any(func(c): return c is Play.PlaySandwichCard and c.item["sandwich"] == wrong),
		"a sandwich without their order: a puzzled customer, and the sandwich stays on the table")
	var right := ["bread"] + want + (["bread"] if want.size() == 2 else [])
	level.rule_plate.assign(right)
	await carry(4, level.plate_pos(true), level.cust_pos())
	await frames(10)
	check(level.cust.is_empty() or level.cust["state"] in ["happy", "leave"], "their order: a happy customer")

	# Restart (a table left alone): a fresh kitchen.
	level.restart()
	await frames(10)
	check(level.grow == 0 and level.toys.is_empty() and level.learner.shown.is_empty() and level.wish["kind"] == "style" and level.cust.is_empty(),
		"restart: a fresh kitchen")
	level.queue_free()
	await frames(5)

	# 2 to 4 players: the layout, and two wishes in a row (three, to see the cafe come).
	for players in [2, 3, 4]:
		BeltLevel.shared_turn = 0.0
		Players.setup(players, PI / 2.0)
		level = Play.new()
		root.add_child(level)
		await frames(20)
		check(layout_ok(players), "%d players: nothing overlaps, everything on the table" % players)
		var ok := true
		for w in 3:
			ok = ok and await play_wish()
		check(ok and level.grow == 3 and level.toys.size() == 2, "%d players: three wishes came true (toaster and cafe came)" % players)
		level.queue_free()
		await frames(5)
	print("two cooks play checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
