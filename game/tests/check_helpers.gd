extends SceneTree
## Check: game 9, "Tiny helpers", all three levels with simulated touches. Run from the game folder:
##   godot --headless --path . --script res://tests/check_helpers.gd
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


## Taps a wire's knob until it shows `want` (none 0, thin 1, thick 2, against -1).
func set_wire(h: String, input: String, want: int) -> void:
	var i: int = level.INPUTS.find(input)
	for n in 4:
		if level.w[h][i] == want:
			return
		touch(1, level.knob_pos(h, i), true)
		touch(1, level.knob_pos(h, i), false)
		await frames(2)


func move(c: Node2D, to: Vector2) -> void:
	touch(1, c.position, true)
	drag(1, c.position.lerp(to, 0.5))
	drag(1, to)
	touch(1, to, false)
	await frames(3)


func _initialize() -> void:
	Engine.time_scale = 4.0
	level = load("res://scripts/game_helpers.gd").new()
	level.fixed = true   # this check follows the old hand-made parade; check_helpers_random covers random ones
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(10)
	check(level.level_no == 1 and level.homes == ["sky"], "level 1: one helper, the sky")

	# The helpers' sums.
	check(level.inputs_of("plane") == [0, 1, 0, 0, 1], "a plane: wings and big (its little wheels don't count)")
	check(level.inputs_of("boat") == [0, 0, 1, 1, 1], "a boat: sail, water, big")
	check(level.decide("plane") == "", "no wires yet: no helper lights")

	# Level 1: "big" also lights it for the bus: wrong. Wings works.
	await set_wire("sky", "big", 1)
	check(level.w["sky"][4] == 1, "tapping a knob makes a thin green wire")
	check(level.decide("bus") == "sky", "big -> sky: the bus would fly too")
	await set_wire("sky", "big", 2)
	await set_wire("sky", "big", -1)
	check(level.w["sky"][4] == -1, "more taps: thick, then red (against)")
	await set_wire("sky", "big", 0)
	await set_wire("sky", "wings", 1)
	check(level.decide("plane") == "sky" and level.decide("bus") == "" and level.decide("boat") == "", "wings -> sky: only the plane flies")
	check(await wait_until(func(): return level.stage == "level_done"), "every vehicle goes the right way: level won")

	# Level 2: three helpers.
	check(await wait_until(func(): return level.level_no == 2 and level.stage == "play" and level.homes.size() == 3), "level 2: road, sky and sea helpers")
	await set_wire("sky", "wings", 1)
	await set_wire("road", "big", 1)
	check(level.decide("plane") == "?", "big -> road: the plane lights two helpers and can't choose")
	await set_wire("road", "big", 0)
	await set_wire("road", "wheels", 1)
	await set_wire("sea", "water", 1)
	var all_right := true
	for k in level.TRUE_HOME:
		all_right = all_right and level.decide(k) == level.TRUE_HOME[k]
	check(all_right, "wheels -> road, wings -> sky, water -> sea: every vehicle has one home")
	check(await wait_until(func(): return level.stage == "level_done"), "a whole parade goes right: level won")

	# Level 3: the robot sets its own wires; kids drag what it gets wrong.
	check(await wait_until(func(): return level.level_no == 3 and level.stage == "play"), "level 3: the robot sets the wires")
	check(level.w["road"] == [0, 0, 0, 0, 0], "it starts with no wires")
	var taught := 0
	while level.stage == "play" and taught < 30:
		await wait_until(func(): return level.stage != "play" or level.step == "fix", 3000)
		if level.stage != "play":
			break
		var kind: String = level.vehicle.item["kind"]
		await move(level.vehicle, level.home_pos(level.TRUE_HOME[kind]))
		taught += 1
	check(level.stage in ["level_done", "done"], "the robot learns every vehicle (kids helped %d times)" % taught)
	check(taught >= 2, "it needed the kids' help first")
	check(level.w["sky"][1] >= 1 and level.w["road"][0] >= 1, "it wired wings -> sky and wheels -> road itself")
	check(await wait_until(func(): return level.top and level.stage == "play", 8000) and level.stage_no() == 4 and not finished[0],
		"after the last level the top stage (stage 4) starts; the game never ends by itself")

	level.restart()
	await frames(5)
	check(level.level_no == 1 and level.w["sky"] == [0, 0, 0, 0, 0], "restart: back to level 1, no wires")
	print("game 9 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
