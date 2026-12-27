extends SceneTree
## Check: world 5, "Test and fix" as dress for the weather, played with simulated touches. Run from the game folder:
##   godot --headless --path . --script res://tests/check_testing.gd
## Exits with code 1 if a check fails.

const TestFix := preload("res://scripts/level_testfix.gd")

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


func wait_until(cond: Callable, limit: float) -> bool:
	var start := Time.get_ticks_msec()
	while not cond.call():
		if (Time.get_ticks_msec() - start) * Engine.time_scale > limit * 1000.0:
			return false
		await process_frame
	return true


func carry(i: int, card: Card, to: Vector2) -> void:
	var from := card.position
	touch(i, from, true)
	drag(i, from.lerp(to, 0.5))
	await frames(2)
	drag(i, to)
	await frames(2)
	touch(i, to, false)


func tap(i: int, p: Vector2) -> void:
	touch(i, p, true)
	touch(i, p, false)


func shelf_cards() -> Array:
	var out := []
	for c in level.shelf:
		if c != null and is_instance_valid(c) and c.state == "shelf":
			out.append(c)
	return out


func last_score() -> int:
	var n := 0
	for r in level.runs[-1]:
		if r:
			n += 1
	return n


func memory_of(weather: String) -> Array:
	var out := []
	for e in level.memory:
		if e["weather"] == weather:
			out.append(e["item"]["kind"])
	return out


## A shelf piece of `kind` (any colour). If none is there, a piece that wouldn't help is shown on a doll of its own
## right weather (one more right example never hurts) to make room, and the shelf refills. Null if none comes.
func shelf_card_of(kind: String) -> Card:
	for n in 40:
		for c in shelf_cards():
			if c.item["kind"] == kind:
				return c
		var spare: Card = null
		for c in shelf_cards():
			if not level.helps(c.item):
				spare = c
				break
		if spare == null:
			return null
		var keep: String = level.doll_weather
		tap(9, level.button_pos(Clothes.weather_of(spare.item)))
		var sid := spare.get_instance_id()
		await carry(1, spare, TestFix.DOLL)
		await wait_until(func(): return not is_instance_id_valid(sid), 3.0)
		tap(9, level.button_pos(keep))
		await wait_until(func(): return shelf_cards().size() == TestFix.SHELF_ANGLES.size(), 5.0)
	return null


## Runs the test (pull a lever) and waits for it to end.
func run_test() -> void:
	tap(3, level.lever_pos(0))
	await wait_until(func(): return level.phase != TestFix.Phase.RUN, 30.0)


## Dresses the kids' doll for `weather` with these kinds (each must come to the shelf).
func dress(weather: String, kinds: Array) -> bool:
	tap(2, level.button_pos(weather))
	for k in kinds:
		var c: Card = await shelf_card_of(k)
		if c == null:
			print("      (no ", k, " came to the shelf)")
			return false
		if level.doll_weather != weather:
			tap(2, level.button_pos(weather))
		var cid := c.get_instance_id()
		await carry(1, c, TestFix.DOLL)
		await wait_until(func(): return not is_instance_id_valid(cid), 3.0)
	return true


func _initialize() -> void:
	Engine.time_scale = 8.0
	level = load("res://scripts/level_testfix.gd").new()
	level.fixed = true   # the hand-picked rounds (VARIANTS); random rounds are checked in check_testing_random
	root.add_child(level)
	await frames(5)

	check(memory_of("snow").is_empty() and memory_of("sun").size() == 3 and memory_of("rain").size() == 3,
		"round 1: the robot was shown sun and rain clothes, never snow")
	check(level.days.size() == 5 and shelf_cards().size() == 6 and level.runs.is_empty() and not level.show_baskets,
		"5 test days, 6 pieces on the wardrobe shelf, no runs yet, no baskets")

	# Everything fits: windows, lamps, levers, shelf, the kids' doll and its buttons, the robot's memory, and the
	# house buttons stay clear of each other and inside the table.
	var spots := []   # [centre, radius, name]
	for i in 5:
		spots.append([level.day_pos(i), TestFix.WINDOW.x / 2.0 + 6.0, "window %d" % i])   # side by side: their width
	for i in 2:
		spots.append([level.lever_pos(i), TestFix.LEVER_SIZE + 22.0, "lever %d" % i])
	for i in TestFix.SHELF_ANGLES.size():
		spots.append([level.shelf_pos(i), Card.SIZE / 2.0 + 4.0, "shelf %d" % i])
	spots.append([TestFix.DOLL, TestFix.DOLL_R * 1.1, "doll"])
	for w in Clothes.WEATHERS:
		spots.append([level.button_pos(w), TestFix.BUTTON_R, "button " + w])
		spots.append([level.memory_sign_pos(w), 22.0, "memory sign " + w])
	spots.append([TestFix.CENTRE, Robot.BODY_R, "robot"])
	for a in HomeButton.SPOT_ANGLES:
		spots.append([HomeButton.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R, "house"])
	var clashes := []
	for i in spots.size():
		if (spots[i][0] as Vector2).distance_to(TestFix.CENTRE) + spots[i][1] > TestFix.TABLE_R - 2.0:
			clashes.append(spots[i][2] + " off the table")
		for j in range(i + 1, spots.size()):
			if (spots[i][0] as Vector2).distance_to(spots[j][0]) < spots[i][1] + spots[j][1]:
				clashes.append(spots[i][2] + " / " + spots[j][2])
	for row in TestFix.LAMP_ROWS:
		for i in 5:
			for w in Clothes.WEATHERS:
				if level.lamp_pos(row, i).distance_to(level.memory_sign_pos(w)) < 10.0 + 22.0:
					clashes.append("lamp / memory sign")
	check(clashes.is_empty(), "the layout is clear " + str(clashes))

	check(level.score_now() == 3 and level.wrong_weathers() == ["snow"], "round 1 starts at 3 of 5: the snow days")
	check(level.outfit("snow").is_empty(), "the robot has nothing it thinks is for snow")
	var helpful := shelf_cards().filter(func(c): return level.helps(c.item))
	check(helpful.size() >= 2, "the shelf holds at least two pieces that would help (%d)" % helpful.size())
	check(level._tutorial_on() and level._tutorial_move() == {"at": level.lever_pos(0)},
		"tutorial hand, round 1: first it shows pulling the lever")

	# A test run: the robot dresses each day, snow dolls stay empty, a row of lamps.
	tap(3, level.lever_pos(0))
	await frames(2)
	check(level.phase == TestFix.Phase.RUN, "pulling a lever starts a test run")
	tap(3, level.lever_pos(1))
	check(level.runs.size() == 1, "pulling a lever during a run doesn't start another")
	await wait_until(func(): return level.phase != TestFix.Phase.RUN, 30.0)
	var snow_days := []
	for i in 5:
		if level.days[i] == "snow":
			snow_days.append(i)
	check(level.runs.size() == 1 and level.runs[0] == [true, false, true, false, true],
		"run 1: right, wrong (snow), right, wrong (snow), right " + str(level.runs))
	check(snow_days.all(func(i): return level.dressed[i].is_empty() and Clothes.feel_for(level.dressed[i], "snow") == "chilly"),
		"the snow dolls stay undressed and look chilly")
	check(Clothes.feel_for(level.dressed[0], "sun") == "" and level.dressed[0].size() == 3,
		"the sun doll wears three sun pieces")

	check(level._tutorial_move() == {"at": level.button_pos("snow")}, "tutorial hand: after a run, it taps the snow button")
	# Dressing the kids' doll: pick snow, put on a hat and a coat; the robot remembers them for snow.
	tap(2, level.button_pos("snow"))
	check(level.doll_weather == "snow", "tapping the snow button sets the kids' doll's weather")
	var hand: Dictionary = level._tutorial_move()
	check(hand.has("card") and level.helps(hand["card"].item) and hand["to"].distance_to(TestFix.DOLL) < TestFix.DOLL_HIT,
		"tutorial hand: then it drags a helpful piece onto the doll")
	var ok := await dress("snow", ["woolhat"])
	check(ok and level.worn.has("head") and memory_of("snow") == ["woolhat"], "a wool hat on the snow doll: the robot remembers it for snow")
	check(level.outfit("snow").has("head") and not level.outfit("snow").has("body"), "now the robot has a snow hat but no snow coat")
	tap(4, Clothes.wear_pos("head", TestFix.DOLL, TestFix.DOLL_R))
	check(not level.worn.has("head") and memory_of("snow") == ["woolhat"], "tapping the hat takes it off; the robot still remembers it")
	await run_test()
	check(last_score() == 3, "one snow piece isn't enough: still 3 of 5")
	ok = await dress("snow", ["puffycoat", "snowboots"])
	check(ok and level.score_now() == 5, "a snow coat and boots too: the robot would dress every day right")
	tap(2, level.button_pos("sun"))
	check(level.worn.is_empty() and level.doll_weather == "sun", "changing the weather takes the doll's clothes off")
	await run_test()
	check(last_score() == 5 and level.runs.size() == 3, "run 3: all five dolls dressed right " + str(level.runs))
	check(level.phase == TestFix.Phase.DONE and level.robot.celebrate, "the round is done: the robot dances")

	# Round 2 (medium): snow boots missing. Only a finished round moves on.
	level._done()
	await frames(3)
	check(level.variant == 1, "a finished round moves on to round 2")
	check(level.score_now() == 3 and level.outfit("snow").has("head") and not level.outfit("snow").has("feet"),
		"round 2 starts at 3 of 5: no snow boots")
	check(not level._tutorial_on(), "no tutorial hand in round 2")
	ok = await dress("snow", ["snowboots"])
	check(ok, "snow boots came to the shelf")
	await run_test()
	check(last_score() == 5 and level.phase == TestFix.Phase.DONE, "round 2: snow boots fix it " + str(level.runs))

	# Round 3 (hard): the sun hat and the wellies missing, two subtle misses on two kinds of day.
	level._done()
	await frames(3)
	check(level.variant == 2 and level.score_now() == 2 and not level.outfit("sun").has("head")
		and not level.outfit("rain").has("feet") and level.outfit("rain").has("body"),
		"round 3 starts at 2 of 5: no sun hat, no wellies")
	ok = await dress("sun", ["sunhat"])
	check(ok, "a sun hat came to the shelf")
	await run_test()
	check(last_score() == 3, "the sun hat fixes the sun day only: 3 of 5")
	ok = await dress("rain", ["wellies"])
	check(ok, "wellies came to the shelf")
	await run_test()
	check(last_score() == 5 and level.phase == TestFix.Phase.DONE, "round 3: the wellies too, all five right " + str(level.runs))
	level._done()
	await frames(3)
	check(level.top and level.variant == 2, "after the hard round, the top stage (stage 4)")
	level._done()
	await frames(3)
	check(level.top and level.variant == 2, "after the top stage, the top stage again")
	level.restart()   # what a table left alone does
	await frames(3)
	check(level.variant == 0, "a table left alone starts easy again (not one round harder)")

	# The robot keeps only two per weather and place; a mistake is learned like anything else.
	level.restart()
	await frames(3)
	for n in 3:
		level._remember(Clothes.make("woolhat"), "snow")
	check(memory_of("snow").size() == 2, "only two remembered pieces per weather and place")
	level._remember(Clothes.make("tshirt"), "snow")
	check("tshirt" in memory_of("snow"), "a t-shirt shown for snow is remembered for snow (it learns what it is shown)")

	print("testing checks: ", "all passed" if failed == 0 else "%d failed" % failed)
	quit(1 if failed > 0 else 0)
