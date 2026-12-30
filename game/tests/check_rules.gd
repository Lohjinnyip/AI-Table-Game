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


## A finger picks up what lies at `from` and carries it to `to`.
func carry(i: int, from: Vector2, to: Vector2) -> void:
	touch(i, from, true)
	await frames(2)
	drag(i, from.lerp(to, 0.5))
	await frames(2)
	drag(i, to)
	await frames(3)
	touch(i, to, false)
	await frames(4)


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


## The first pantry ingredient of `role` (bins in order).
func first_of(role: String) -> String:
	for k in level.pantry:
		if Rules.INGREDIENTS[k]["role"] == role:
			return k
	return ""


## Plays round `r`: write the card (bread, something green, a protein, bread), show the robot the sandwiches it needs,
## then ring; each delivery takes away what the card names and the rule cook stops, until the card is fixed with
## what came instead. `swaps`: how many fillings each delivery is expected to change.
func play_round(r: int, swaps: Array) -> void:
	var recipe := ["bread", first_of("green"), first_of("protein"), "bread"]
	for i in Rules.LAYERS:
		if level.card[i] == "":
			await bring(recipe[i], level.step_pos(i))
	check(level.card == recipe, "round %d: the card says %s" % [r + 1, str(recipe)])
	for s in level.need_shown():
		await show_sandwich(recipe)
	check(level.all_set() and level.learner.shown.size() == level.need_shown(),
		"round %d: with the card written and %d sandwich(es) shown, the bell is ready" % [r + 1, level.need_shown()])
	for d in swaps.size():
		var before: Array = level.pantry.duplicate()
		await tap(0, BeltLevel.CENTRE)
		var changed := 0
		for i in before.size():
			if before[i] != level.pantry[i]:
				changed += 1
				if Rules.INGREDIENTS[before[i]]["role"] != Rules.INGREDIENTS[level.pantry[i]]["role"]:
					changed = -99
		check(level.phase == Rules.Phase.COOK and changed == swaps[d],
			"round %d, bell %d: the delivery changes %d filling(s) for another of the same kind (%s -> %s)" % [r + 1, d + 1, swaps[d], str(before), str(level.pantry)])
		await wait_until(func(): return level.phase != Rules.Phase.COOK, 1500)
		check(level.phase == Rules.Phase.RESULTS and level.rule_stuck >= 1 and level.rule_stuck <= 2,
			"round %d, bell %d: the rule cook stops at an ingredient its card names that is gone" % [r + 1, d + 1])
		check(roles(level.robot_plate) == ["bread", "green", "protein", "bread"],
			"round %d, bell %d: the robot makes one in the kids' style with what there is (%s)" % [r + 1, d + 1, str(level.robot_plate)])
		for i in Rules.LAYERS:   # fix the card: what came instead of each gone ingredient
			if not level.card[i] in level.pantry:
				await bring(level.swapped[level.card[i]], level.step_pos(i))
	await tap(0, BeltLevel.CENTRE)
	await wait_until(func(): return level.phase != Rules.Phase.COOK, 1500)
	check(level.phase == Rules.Phase.DONE and roles(level.rule_plate) == ["bread", "green", "protein", "bread"] and level.robot.celebrate
		and level.deliveries == swaps.size(),
		"round %d: with the card fixed, both cooks make a sandwich: the round is done (%d bells)" % [r + 1, swaps.size() + 1])


## The robot's style check from the first round, kept: it used what is like the gone green thing.
func check_robot_style() -> void:
	check(level.robot_plate.size() == 4 and Rules.INGREDIENTS[level.robot_plate[1]]["role"] == "green",
		"the robot cooked with the new green thing it was never shown (%s)" % str(level.robot_plate))


## The round is done: poke the robot to go on (as kids would), and wait for the next round to start.
func next_round() -> void:
	await wait_until(func(): return level.phase_time > 2.5, 400)
	await tap(3, level.robot.position)
	await frames(2)


## Plays round `r` quickly (whatever it asks), then goes on.
func next_round_from(r: int) -> void:
	await play_round(r, Rules.LEVELS[r]["swaps"])
	await next_round()


## Plays one run of the job. `vague`: the first customer is asked for one filling only (the robot guesses the other,
## and a wrong guess comes back). Then the tutorial hand's moves (_job_move) serve everyone: put the fillings on the
## ticket, ring, hand the sandwich over, or give it back when it's not what was asked. Returns whether all were served.
func play_job(vague: bool, say := true) -> bool:
	await wait_until(func(): return level.cust_here(), 300)
	if vague:
		var want: Array = level.orders[0]
		await bring(want[0], level.slot_pos(0))
		check(level.ticket == [want[0], ""], "job: a filling dropped on the ticket asks for it (%s)" % want[0])
		await bring("bread", level.slot_pos(1))
		check(level.ticket[1] == "", "job: bread doesn't go on the ticket (the robot adds it by itself)")
		await tap(0, BeltLevel.CENTRE)
		await wait_until(func(): return level.phase != Rules.Phase.COOK, 1500)
		check(level.dish_ready and level.guessed and level.robot_plate.size() == 4 and level.robot_plate[1] == want[0],
			"job: one slot asked, one left empty: the robot makes it with a guess for the empty one (%s)" % str(level.robot_plate))
		var right: bool = level.dish_right()
		await carry(2, level.plate_pos(false), level.cust_pos())
		await frames(20)
		if right:
			check(level.cust_state in ["happy", "leave"], "job: its guess was what they wanted: a happy customer")
		else:
			check(level.cust_state in ["unsure", "wait"] and not level.dish_ready and level.robot_plate.is_empty(),
				"job: handed something else, the customer looks puzzled and the sandwich goes back to the robot")
	var mixes := 0
	var backs := 0
	var guard := 0
	while level.served < Rules.JOB_CUSTOMERS and level.phase != Rules.Phase.DONE and guard < 60:
		guard += 1
		if not level.cust_here() or level.phase == Rules.Phase.COOK:
			await frames(5)
			continue
		var m: Dictionary = level._job_move()
		if m.is_empty():
			await frames(5)
			continue
		if m.has("at"):
			await tap(0, m["at"])
			await wait_until(func(): return level.phase != Rules.Phase.COOK, 1500)
			if level.mixed:
				mixes += 1
				if say:
					check(not level.dish_right(), "job: the robot mixed up two of a kind (%s for %s)" % [str(level.robot_plate), str(level.orders[level.served])])
		else:
			var to: Vector2 = m["to"]
			if to.distance_to(level.robot.position) < 5.0:
				backs += 1
			await carry(2, m["from"], to)
			await frames(10)
	await wait_until(func(): return level.phase == Rules.Phase.DONE, 600)
	var ok: bool = level.phase == Rules.Phase.DONE and level.served == Rules.JOB_CUSTOMERS and level.robot.celebrate
	if say:
		check(ok and level.job_made.size() == Rules.JOB_CUSTOMERS, "job: every customer served, the robot dances")
		check(mixes == 1 and backs >= 1, "job: one mix-up a run (%d), caught and given back (%d)" % [mixes, backs])
	elif mixes > 1:
		ok = false
	return ok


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

	# Every round's pantry is dealt at random: bread on both sides (bins 0 and 4) and one green, one red, two proteins
	# and two sweet things, shuffled.
	var dealt := {}
	var deal_ok := true
	for k in 60:
		var p: Array = Rules.deal_pantry()
		dealt[str(p)] = true
		var count := {}
		for x in p:
			var r: String = Rules.INGREDIENTS[x]["role"]
			count[r] = count.get(r, 0) + 1
		if p.size() != 8 or p[0] != "bread" or p[4] != "bread" or count != {"bread": 2, "green": 1, "red": 1, "protein": 2, "sweet": 2}:
			deal_ok = false
			print("   bad pantry: %s" % str(p))
	check(deal_ok and dealt.size() > 20, "pantries are random (%d different in 60), always bread on both sides and every kind of filling" % dealt.size())

	# Round 1 is easy: bread already on the card's top and bottom, one sandwich to show, one change in the delivery.
	check(level.round_i == 0 and level.phase == Rules.Phase.SETUP and level.card == ["bread", "", "", "bread"]
		and level.learner.shown.is_empty() and level.need_shown() == 1,
		"round 1 (easy): the bread is already on the card, and the robot needs one sandwich")
	await tap(0, BeltLevel.CENTRE)
	check(level.phase == Rules.Phase.SETUP and level.step_wobble[1] > 0.0 and level.show_wobble > 0.0,
		"the bell waits until the card is written and the robot has seen a sandwich (what's missing wiggles)")
	var green := first_of("green")
	await bring(green, level.step_pos(1))
	check(level.card[1] == green, "an ingredient dropped on a step writes that step")
	await tap(0, level.step_pos(1))
	check(level.card[1] == "", "tapping a written step rubs it out")
	# Let go on the open table, an ingredient stays there: a teammate (another finger) carries it on (the user: small
	# kids can't reach across the table). Near the bell it moves off it; let go on the pantry, it goes back.
	var mid: Vector2 = BeltLevel.CENTRE + Vector2(-60, 140)
	await bring(green, mid)
	await frames(20)
	check(level.loose.is_empty() and level.resting.size() == 1 and level.resting[0].position.distance_to(mid) < 12.0
		and level.card == ["bread", "", "", "bread"] and level.show_plate.is_empty(),
		"an ingredient let go on the open table stays where it was put")
	await carry(2, mid, level.step_pos(1))
	check(level.card[1] == green and level.resting.is_empty(), "a teammate picks it up there and writes the step with it")
	await tap(0, level.step_pos(1))
	await bring(first_of("sweet"), BeltLevel.CENTRE + Vector2(10, 20))
	await frames(30)
	var r: Card = level.resting[0] if level.resting.size() == 1 else null
	check(r != null and r.position.distance_to(BeltLevel.CENTRE) >= Rules.REST_CLEAR - 2.0, "let go on the bell, it moves off it (the bell keeps its taps)")
	if r != null:
		await carry(2, r.position, level.bin_pos(0))
		await frames(20)
	check(level.resting.is_empty() and level.loose.is_empty(), "let go on the pantry, it goes back")
	for k in Rules.RESTING_MAX + 2:
		await bring(first_of("sweet"), BeltLevel.CENTRE + Vector2.from_angle(k * 0.7) * 180.0)
	await frames(30)
	check(level.resting.size() == Rules.RESTING_MAX, "at most %d lie about (the oldest goes back)" % Rules.RESTING_MAX)
	for c in level.resting.duplicate():
		await carry(2, c.position, level.bin_pos(0))
	check(level.resting.is_empty(), "(tidied up)")
	await play_round(0, [1])
	await check_robot_style()

	# The robot really copies the style it was shown: a sweet style gives sweet sandwiches.
	var l := Rules.SandwichLearner.new()
	l.shown = [["bread", "jam", "banana", "bread"], ["bread", "jam", "banana", "bread"]]
	var sweet := l.make(["bread", "honey", "strawberry", "egg", "cucumber"])
	check(roles(sweet) == ["bread", "sweet", "sweet", "bread"],
		"shown jam and banana sandwiches, it makes sweet ones from honey and strawberries when that's what there is (%s)" % str(sweet))

	# Round 2 is medium: an empty card, two sandwiches, two changes at once. Round 3 is hard: two changes, then one
	# more on the next bell (the rule cook gets stuck twice).
	await next_round()
	check(level.round_i == 1 and level.look == (level.look_base + 1) % (Rules.LOOKS.size() - 1) and level.card == ["", "", "", ""]
		and level.learner.shown.is_empty() and level.need_shown() == 2,
		"round 2 (medium): a new pantry and look, an empty card, a robot that starts over and needs two sandwiches")
	await play_round(1, [2])
	await next_round()
	check(level.round_i == 2 and level.card == ["", "", "", ""] and level.need_shown() == 2, "round 3 (hard): an empty card again")
	await play_round(2, [2, 1])

	# After the hard round, the top stage: the job (customers; the kids ask on the robot's ticket and check what it
	# makes), again and again; a table left alone starts easy (a new kid may have walked up).
	await next_round()
	check(level.round_i == 3 and level.job and level.learner.shown.size() == 2 and level.orders.size() == Rules.JOB_CUSTOMERS,
		"after round 3, the job (stage 4): the robot keeps the 2 sandwiches it was taught, %d customers" % Rules.JOB_CUSTOMERS)
	await play_job(true)
	await next_round()
	check(level.round_i == 3 and level.job and level.served == 0, "after the job, the job again with new customers")
	await play_job(false)
	# Many runs, played by the tutorial hand's moves only: never stuck, every order makeable, one mix-up per run.
	var stuck := 0
	var orders_seen := {}
	for run in 12:
		await next_round()
		for o in level.orders:
			orders_seen[str(o)] = true
		if not await play_job(false, false):
			stuck += 1
	check(stuck == 0 and orders_seen.size() > 15, "12 more runs: never stuck (%d), orders vary (%d different)" % [stuck, orders_seen.size()])
	level.restart()
	check(level.round_i == 0 and level.card == ["bread", "", "", "bread"], "a table left alone (restart) starts easy again")
	print("rules-or-learning checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
