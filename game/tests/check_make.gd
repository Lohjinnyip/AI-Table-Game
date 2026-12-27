extends SceneTree
## Check: game 13, "Make something new", all three levels with simulated touches. Run from the game folder:
##   godot --headless --path . --script res://tests/check_make.gd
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


func carry(c: Card, to: Vector2) -> void:
	await wait_until(func(): return c.position.distance_to(c.target_pos) < 8.0 and level._grabbable().has(c), 600)
	touch(1, c.position, true)
	drag(1, c.position.lerp(to, 0.5))
	await frames(2)
	drag(1, to)
	await frames(2)
	touch(1, to, false)
	await frames(2)


## Feeds the robot two critters and waits for the hatching.
func feed(a: Card, b: Card) -> void:
	var before: int = level.hatches
	await carry(a, level.plate_pos(0))
	await carry(b, level.plate_pos(1))
	await wait_until(func(): return level.hatches > before or level.stage != "play", 600)


## A card on the table that looks like this [kind, paint, hat].
func find(look: Array) -> Card:
	for c in level.shelf + level.hatched:
		if c != null and is_instance_valid(c) and level.looks(c.item) == look:
			return c
	return null


## Grants the current wish: finds two critters on the table whose mix makes it, and feeds them in.
func grant() -> bool:
	var pair: Array = level._helpful_pair()
	if pair.is_empty():
		return false
	var before: int = level.granted
	await feed(pair[0], pair[1])
	return level.granted > before or level.stage != "play"


func _initialize() -> void:
	Engine.time_scale = 4.0
	level = load("res://scripts/game_make.gd").new()
	level.fixed = true   # the hand-made levels; check_make_random plays the random ones
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(30)

	# Layout: shelf, eggs, plates, wish clouds, the robot with its level dots, and the house buttons.
	var spots := []
	for j in level.SHELF_ANGLES.size():
		spots.append([level.shelf_pos(j), Card.SIZE * level.CARD_SCALE * 0.62])
	for j in level.EGG_ANGLES.size():
		spots.append([level.egg_pos(j), 48.0])
	for k in 2:
		spots.append([level.plate_pos(k), level.PLATE_SIZE + 6.0])
		spots.append([level.wish_pos(k), level.WISH_SIZE])
	for a in HomeButton.SPOT_ANGLES:
		spots.append([BeltLevel.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R])
	spots.append([BeltLevel.CENTRE, 140.0])
	var clear := true
	for i in spots.size():
		for j in range(i + 1, spots.size()):
			if spots[i][0].distance_to(spots[j][0]) < spots[i][1] + spots[j][1] + 4.0:
				clear = false
				print("   overlap: %s and %s" % [spots[i][0] - BeltLevel.CENTRE, spots[j][0] - BeltLevel.CENTRE])
	check(clear, "shelf, eggs, plates, wish clouds, the robot and the house buttons don't overlap")

	# The robot's mixes: every new mix of two critters' looks, never a copy of either.
	var m: Array = level.mixes(level.make_critter("blob", "pink", "party"), level.make_critter("spiky", "blue", "bow"))
	check(m.size() == 6 and not ["blob", "pink", "party"] in m and ["spiky", "pink", "party"] in m,
		"two critters that differ in shape, colour and hat make six new ones, and no copies")
	check(level.mixes(level.make_critter("blob", "pink", "none"), level.make_critter("blob", "pink", "none")).is_empty(),
		"two critters that look the same make nothing new")

	# Level 1: feed two, see what hatches.
	check(level.level_no == 1 and level.shelf.size() == 6 and level.wish().is_empty(), "level 1: six critters on the shelf, no wish")
	var a: Card = find(["blob", "pink", "none"])
	var b: Card = find(["spiky", "blue", "none"])
	await carry(a, level.plate_pos(0))
	check(level.on_plate[0] == a and level.hatches == 0, "one critter on a plate: the robot waits for a second")
	await carry(b, level.plate_pos(0))
	check(level.on_plate[0] == b and a.target_pos == level.shelf_pos(level.shelf.find(a)), "a second one on the same plate swaps the first back")
	await carry(a, BeltLevel.CENTRE + Vector2(300, 60))
	check(a.target_pos.distance_to(BeltLevel.CENTRE + Vector2(300, 60)) < 60.0 and a in level.resting,
		"let go on the open table, a critter stays put (for another kid to carry on)")
	await carry(a, level.shelf_pos(level.shelf.find(a)) + Vector2(20, 10))
	check(a.target_pos == level.shelf_pos(level.shelf.find(a)) and not a in level.resting, "let go by its shelf place, it goes home")
	await carry(a, level.plate_pos(1))
	await wait_until(func(): return level.hatches == 1, 600)
	var made := []
	for c in level.hatched:
		if c != null:
			made.append(level.looks(c.item))
	check(made.size() == 2 and ["spiky", "pink", "none"] in made and ["blob", "blue", "none"] in made,
		"they hatch two new critters: a pink spiky and a blue blob")
	check(level.on_plate == [null, null] and a.target_pos == level.shelf_pos(level.shelf.find(a)), "the two critters go back to the shelf")
	# A hatched critter can be fed back in.
	await feed(level.hatched[0], find(["trio", "orange", "none"]))
	check(await wait_until(func(): return level.level_no == 2 and level.stage == "play", 900), "two hatchings: level 2")

	# Level 2: wishes.
	check(level.wish() == ["spiky", "pink", "none"] and find(level.wish()) == null, "level 2: the wish is a critter that isn't on the shelf")
	await feed(find(["fluff", "yellow", "none"]), find(["wiggle", "purple", "none"]))
	check(level.granted == 0 and level.wish_i == 0, "a pair that can't make it: new critters, but the wish waits")
	var ok := true
	for k in 3:
		ok = ok and await grant()
	check(ok, "the right pairs make each wish come true")
	check(await wait_until(func(): return level.level_no == 3 and level.stage == "play", 900), "three wishes: level 3")

	# Level 3: hats too.
	check(level.shelf.all(func(c): return c.item.has("hat")) and level.wish() == ["fluff", "purple", "party"], "level 3: critters with hats, and a wish with a hat")
	ok = true
	for k in 3:
		ok = ok and await grant()
	check(ok, "every wish can be made from two critters on the table")
	check(await wait_until(func(): return level.stage == "done", 900), "three wishes: the last level is done")
	check(await wait_until(func(): return level.top and level.stage == "play", 6000) and level.stage_no() == 4 and not finished[0],
		"after the last level the top stage (stage 4) starts; the game never ends by itself")

	level.restart()
	await frames(5)
	check(level.level_no == 1 and level.stage == "play" and level.hatches == 0, "restart: back to level 1")
	print("game 13 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
