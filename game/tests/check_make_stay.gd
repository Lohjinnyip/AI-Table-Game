extends SceneTree
## Check: game 13, "stays put" (the user, 24 Dec 2026): a critter let go on the open table stays there for anyone to
## pick up and carry on; by its shelf place it goes home; at most RESTING_MAX lie about; every wish can still be made.
## For 1 to 4 players. Run from the game folder:
##   godot --headless --path . --script res://tests/check_make_stay.gd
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


func feed(a: Card, b: Card) -> void:
	var before: int = level.hatches
	await carry(a, level.plate_pos(0))
	await carry(b, level.plate_pos(1))
	await wait_until(func(): return level.hatches > before or level.stage != "play", 600)
	# The new critters come in eggs (toy play): nobody taps them here, so they open by themselves.
	await wait_until(func(): return not level.sealed.has(true) or level.stage != "play", 900)


func _initialize() -> void:
	Engine.time_scale = 4.0
	seed(1324)
	var C := BeltLevel.CENTRE
	for np in [1, 2, 3, 4]:
		Players.setup(np, PI / 2.0)
		level = load("res://scripts/game_make.gd").new()
		root.add_child(level)
		await frames(10)
		level.level_no = 2
		level._start_level(2)
		await frames(20)
		var tag := "%d players" % np

		# Let go on the open table: it stays, and another kid can pick it up and carry it on.
		var a: Card = level.shelf[0]
		var spot: Vector2 = level.clear_spot(C + Vector2.from_angle(level.shelf_pos(0).angle_to_point(C) + PI) * 300.0)
		await carry(a, spot)
		check(a.target_pos.distance_to(spot) < 2.0 and a in level.resting and level._grabbable().has(a),
			"%s: a critter let go on the open table stays there, and anyone can pick it up" % tag)
		await carry(a, level.plate_pos(0))
		check(level.on_plate[0] == a and not a in level.resting, "%s: picked up again and carried on to a plate" % tag)
		await carry(a, level.shelf_pos(0) + Vector2(25, -15))
		check(a.target_pos == level.shelf_pos(0) and level.on_plate[0] == null and not a in level.resting,
			"%s: let go by its shelf place, it goes home" % tag)

		# Let go on the robot: nudged off it.
		await carry(a, C + Vector2(5, 10))
		var clear := true
		for o in level.keep_off():
			clear = clear and a.target_pos.distance_to(o[0]) >= o[1] - 0.5
		check(a in level.resting and clear, "%s: let go on the robot, it rests just off it (and off plates, eggs, clouds, house buttons)" % tag)

		# At most RESTING_MAX lie about: the oldest goes home.
		var j := 0
		var oldest: Card = null
		while level.resting.size() < level.RESTING_MAX and j < level.shelf.size():
			var c: Card = level.shelf[j]
			j += 1
			if not c in level.resting:
				await carry(c, level.clear_spot(C + Vector2.from_angle(TAU * j / 8.0 + 0.3) * 300.0))
		check(level.resting.size() == level.RESTING_MAX, "%s: %d critters can rest on the table" % [tag, level.RESTING_MAX])
		oldest = level.resting[0]
		for c in level.shelf:
			if not c in level.resting:
				await carry(c, level.clear_spot(C + Vector2(-60, 280)))
				break
		check(level.resting.size() == level.RESTING_MAX and not oldest in level.resting and oldest.target_pos == level.home_of(oldest),
			"%s: one more, and the oldest goes home (%d at most)" % [tag, level.RESTING_MAX])

		# Every wish can still be made with critters lying about.
		var guard := 0
		while level.stage == "play" and guard < 20:
			guard += 1
			var pair: Array = level._helpful_pair()
			if pair.is_empty():
				break
			await feed(pair[0], pair[1])
		check(level.stage != "play", "%s: every wish is still made with critters resting about (%d feeds)" % [tag, guard])
		level.queue_free()
		await frames(3)
	Players.reset()
	print("game 13 stays-put checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
