extends SceneTree
## Check: level 4 ("copy me") with simulated touches. Kids drive the cart round the road in different styles, and
## the robot's cart copies each style on a new road. Run from the game folder:
##   godot --headless --path . --script res://tests/check_level4.gd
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


func wait_until(cond: Callable, max_frames := 20000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## Drives one lap: the finger stays `s_at.call(how far along)` px across the road. Like kids passing the cart
## round the table, a different finger takes over every quarter lap.
func drive(s_at: Callable) -> void:
	await wait_until(func(): return level.morph >= 1.0, 600)
	var start: float = level.START
	var along := 0.0
	var finger := -1
	while level.stage == "teach" and along < TAU + 0.5:
		var who := int(along / (TAU / 4.0))
		if who != finger:
			if finger >= 0:
				touch(finger, level.cart.position, false)
			finger = who
			touch(finger, level.cart.position, true)
		along += 0.04
		drag(finger, level.point(start + along, s_at.call(along)))
		await frames(1)
	touch(finger, level.cart.position, false)


## How many times the robot's cart crossed the middle of the road in its lap.
func crossings() -> int:
	var n := 0
	var log: Array[float] = level.bot_log
	for i in range(1, log.size()):
		if signf(log[i]) != signf(log[i - 1]) and absf(log[i] - log[i - 1]) > 4.0:
			n += 1
	return n


func biggest_swing() -> float:
	var m := 0.0
	for s in level.bot_log:
		m = maxf(m, absf(s))
	return m


func robot_lap() -> bool:
	return await wait_until(func(): return level.stage == "after")


func _initialize() -> void:
	Engine.time_scale = 4.0
	level = load("res://scripts/level_drive.gd").new()
	level.fixed = true   # the hand-picked roads (check_drive_random covers the random ones)
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(20)
	var W: float = level.ROAD_W
	check(level.stage == "teach" and level.memory.size() == 0 and level.cart.position.distance_to(level.point(level.START, 0)) < 20,
		"the cart waits on the start line, and the robot remembers nothing yet")

	# The cart can't jump: a finger on the far side of the table only pulls it a little way along the road.
	var before: float = level.cart_theta
	touch(0, level.cart.position, true)
	drag(0, level.CENTRE + (level.CENTRE - level.cart.position))
	await frames(1)
	check(absf(level.cart_theta - before) <= level.MAX_TURN + 0.001, "the cart moves along the road, never jumping across the table")
	touch(0, level.cart.position, false)
	level.restart()
	await frames(5)

	# Round 1: careful driving, a small wobble around the middle.
	await drive(func(a): return 9.0 * sin(a * 9.0))
	check(level.memory.size() >= 60, "the robot remembered %d moments from one lap" % level.memory.size())
	check(level.stage in ["lap_done", "robot"], "a full lap ends the kids' turn")
	check(await robot_lap(), "the robot's cart drives a lap of the new road by itself")
	check(level.road == level.ROADS[1], "the robot drives a different road from the one it was shown")
	check(level.results[0] >= 0.9, "careful driving, careful robot: %d%% of its lap on the road" % roundi(level.results[0] * 100))
	var careful_swing := biggest_swing()

	# Round 2: zigzag driving.
	check(await wait_until(func(): return level.stage == "teach" and level.round_no == 2, 600), "round 2 starts")
	check(level.memory.size() == 0, "the robot forgets, ready to be taught again")
	await drive(func(a): return 0.85 * W * (2.0 * absf(2.0 * fposmod(a / 0.7, 1.0) - 1.0) - 1.0))
	check(await robot_lap(), "the robot drives again")
	var zig := crossings()
	check(zig >= 6 and biggest_swing() >= 0.6 * W and biggest_swing() > careful_swing + 10.0,
		"zigzag driving, zigzag robot: crossed the middle %d times, swung %d px" % [zig, roundi(biggest_swing())])
	# Round 3 (hard): four deep wiggles, and the robot's road bends out where the kids' road bent in.
	check(await wait_until(func(): return level.stage == "teach" and level.round_no == 3, 600), "round 3 starts")
	check(level.wiggliness(level.ROADS[4]) > level.wiggliness(level.ROADS[2]) and level.road_gap(level.ROADS[4], level.ROADS[5]) > level.road_gap(level.ROADS[2], level.ROADS[3]),
		"round 3 is the hardest: the wiggliest road, and the robot's road is the most different")
	await drive(func(a): return 9.0 * sin(a * 9.0))
	check(await robot_lap(), "the robot drives round 3")
	check(level.results[2] >= 0.9, "careful driving, careful robot even on a very different road: %d%% on the road" % roundi(level.results[2] * 100))
	check(await wait_until(func(): return level.stage == "done", 600), "after round 3 the level is done")
	check(await wait_until(func(): return finished[0], 6000), "the level says it is finished, so the world can move on")

	# Grass driving: out onto the grass and round the lap there. The robot copies the mistake.
	level.restart()
	await frames(5)
	check(level.round_no == 1 and level.stage == "teach" and level.memory.size() == 0, "restart: round 1, empty memory")
	await drive(func(a): return minf(a / 0.5, 1.0) * (W + 25.0))
	check(await robot_lap(), "the robot drives after the grass lap")
	check(level.results[0] <= 0.4, "grass driving, grass robot: only %d%% of its lap on the road" % roundi(level.results[0] * 100))

	print("level 4 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
