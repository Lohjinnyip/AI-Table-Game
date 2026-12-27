extends SceneTree
## Check: game 9, "stays put" (the user, 24 Dec 2026): in level 3 a vehicle let go on the open table, not on a home,
## stays there for anyone to pick up and carry on; by the station or off the table it goes back. Run from the game
## folder:
##   godot --headless --path . --script res://tests/check_helpers_stay.gd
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


func wait_until(cond: Callable, max_frames := 6000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


func move(c: Node2D, to: Vector2) -> void:
	touch(1, c.position, true)
	drag(1, c.position.lerp(to, 0.5))
	drag(1, to)
	touch(1, to, false)
	await frames(3)


func _initialize() -> void:
	Engine.time_scale = 4.0
	seed(909)
	Players.reset()
	var C := BeltLevel.CENTRE
	level = load("res://scripts/game_helpers.gd").new()
	root.add_child(level)
	await frames(10)
	level.level_no = 3
	level._start_level(3)
	check(await wait_until(func(): return level.step == "fix"), "level 3: the robot gets a vehicle wrong and waits")
	var v: Card = level.vehicle
	var kind: String = v.item["kind"]
	var mid: Vector2 = level.clear_spot(C + Vector2(-230, 60))
	await move(v, mid)
	await frames(20)
	check(v.target_pos.distance_to(mid) < 2.0 and level.step == "fix" and level._grabbable().has(v),
		"let go on the open table, the vehicle stays there, and anyone can pick it up")
	await move(v, v.position + Vector2(5, 5))   # a tap-and-let-go where it lies: still there
	check(v.target_pos.distance_to(mid + Vector2(5, 5)) < 8.0, "picked up and put down again, it stays")

	await move(v, level.ROBOT_AT)
	var clear := true
	for o in level.keep_off():
		clear = clear and v.target_pos.distance_to(o[0]) >= o[1] - 0.5
	check(clear, "let go on the robot, it rests just off it (and off the station, homes and house buttons)")

	await move(v, C + Vector2(0, -600))
	var back: Vector2 = level.home_pos(level.answer) if level.answer in level.homes else level.STATION
	check(v.target_pos == back, "let go off the table, it goes back where it was")

	await move(v, level.STATION + Vector2(10, 20))
	check(v.target_pos == back, "let go by the station, it goes back too")

	await move(v, mid)
	await move(v, level.home_pos(level.TRUE_HOME[kind]))
	check(level.step == "done", "relayed through the middle to its right home: the robot learns it")

	# A whole level 3, every fix relayed through the middle first.
	var taught := 1
	while level.stage == "play" and taught < 40:
		await wait_until(func(): return level.stage != "play" or level.step == "fix", 3000)
		if level.stage != "play":
			break
		var c: Card = level.vehicle
		await move(c, level.clear_spot(C + Vector2(240, 40)))
		await move(c, level.home_pos(level.TRUE_HOME[c.item["kind"]]))
		taught += 1
	check(level.stage in ["level_done", "done"], "level 3 is won with every vehicle relayed through the middle (%d fixes)" % taught)
	print("game 9 stays-put checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
