extends SceneTree
## Check: game 9, "Tiny helpers", random parades (fixed = false). Run from the game folder:
##   godot --headless --path . --script res://tests/check_helpers_random.gd
## 50 parades per level: right size, fair mix, never three of a home in a row, solvable by the simple wiring, and in
## level 3 the robot's learning settles. Then three whole random runs played with simulated touches.
## Exits with code 1 if a check fails.

const RUNS := 50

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


func set_weights(homes: Array, wired: bool) -> void:
	level.homes.assign(homes)
	level.w.clear()
	for h in homes:
		var v := [0, 0, 0, 0, 0]
		if wired:
			v[{"road": 0, "sky": 1, "sea": 3}[h]] = 1
		level.w[h] = v


## Level 3 without the screen: the robot judges each vehicle in turn; a wrong one is taught its home.
## Returns how many times it was taught before it got the whole parade right in a row (-1 if it never did).
func learn_steps(parade: Array) -> int:
	set_weights(level.HOMES, false)
	var streak := 0
	var taught := 0
	var i := 0
	while i < 400:
		var k: String = parade[i % parade.size()]
		i += 1
		if level.decide(k) == level.TRUE_HOME[k]:
			streak += 1
			if streak >= parade.size():
				return taught
		else:
			level.learn(k, level.TRUE_HOME[k])
			taught += 1
			streak = 0
	return -1


func _initialize() -> void:
	Engine.time_scale = 4.0
	level = load("res://scripts/game_helpers.gd").new()
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(10)
	check(not level.fixed, "random parades are the default")

	var every_vehicle := true
	for k in Things.SETS["vehicles"]:
		every_vehicle = every_vehicle and level.TRUE_HOME.has(k)
	check(every_vehicle, "every vehicle in the set has a home (%d)" % level.TRUE_HOME.size())

	for n in [1, 2, 3]:
		var size_ok := true
		var mix_ok := true
		var row_ok := true
		var solve_ok := true
		var seen := {}
		var worst := 0
		for r in RUNS:
			var p: Array[String] = level.make_parade(n)
			seen[",".join(p)] = true
			var kinds := {}
			for k in p:
				kinds[k] = true
			size_ok = size_ok and p.size() == level.PARADE_SIZE[n] and kinds.size() == p.size()
			var by := {"road": 0, "sky": 0, "sea": 0}
			var big_ground := false
			for k in p:
				by[level.TRUE_HOME[k]] += 1
				if level.TRUE_HOME[k] != "sky" and level.inputs_of(k)[4] == 1:
					big_ground = true
			if n == 1:
				mix_ok = mix_ok and by["sky"] == 2 and big_ground
			else:
				mix_ok = mix_ok and by["road"] >= 1 and by["sky"] >= 1 and by["sea"] >= 1
			row_ok = row_ok and not level._three_in_a_row(p)
			# the simple wiring routes every vehicle of this parade
			set_weights(["sky"] if n == 1 else level.HOMES, true)
			level.level_no = n
			for k in p:
				solve_ok = solve_ok and level.is_right(k, level.decide(k))
			if n == 3:
				var t := learn_steps(p)
				if t < 0:
					solve_ok = false
				worst = maxi(worst, t)
		check(size_ok, "level %d: %d different vehicles in each of %d parades" % [n, level.PARADE_SIZE[n], RUNS])
		check(mix_ok, "level %d: a fair mix (%s)" % [n, "2 that fly, 2 that don't, one of them big" if n == 1 else "all three homes"])
		check(row_ok, "level %d: never three of the same home in a row" % n)
		check(solve_ok, "level %d: every parade can be won%s" % [n, "" if n < 3 else " (the robot learns; worst %d lessons)" % worst])
		check(seen.size() >= RUNS / 2, "level %d: parades differ from run to run (%d different of %d)" % [n, seen.size(), RUNS])

	# Three whole random runs, played like a kid would.
	for run in 3:
		level.restart()
		await frames(5)
		check(level.level_no == 1 and level.parade.size() == 4, "run %d: level 1 starts with 4 vehicles" % (run + 1))
		await set_wire("sky", "wings", 1)
		check(await wait_until(func(): return level.stage == "level_done"), "run %d: level 1 won with wings -> sky" % (run + 1))
		check(await wait_until(func(): return level.level_no == 2 and level.stage == "play" and level.homes.size() == 3), "run %d: level 2 starts" % (run + 1))
		check(level.parade.size() == 6, "run %d: level 2 has 6 vehicles" % (run + 1))
		await set_wire("road", "wheels", 1)
		await set_wire("sky", "wings", 1)
		await set_wire("sea", "water", 1)
		check(await wait_until(func(): return level.stage == "level_done"), "run %d: level 2 won" % (run + 1))
		check(await wait_until(func(): return level.level_no == 3 and level.stage == "play"), "run %d: level 3 starts" % (run + 1))
		check(level.parade.size() == 8, "run %d: level 3 has 8 vehicles" % (run + 1))
		var taught := 0
		while level.stage == "play" and taught < 40:
			await wait_until(func(): return level.stage != "play" or level.step == "fix", 4000)
			if level.stage != "play":
				break
			var kind: String = level.vehicle.item["kind"]
			await move(level.vehicle, level.home_pos(level.TRUE_HOME[kind]))
			taught += 1
		check(level.stage in ["level_done", "done"], "run %d: level 3 the robot learns (kids helped %d times)" % [run + 1, taught])
		check(await wait_until(func(): return level.top and level.stage == "play", 8000) and level.parade.size() == level.PARADE_TOP
			and not finished[0], "run %d: then the top stage, %d vehicles (never finished)" % [run + 1, level.PARADE_TOP])

	print("game 9 random checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
