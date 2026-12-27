extends SceneTree
## Check: game 11, "Find the groups" as draw loops, all three levels with simulated touches. Run from the game folder:
##   godot --headless --path . --script res://tests/check_groups.gd
## Exits with code 1 if a check fails. Seeded, so a failure can be run again the same way.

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


func tap(i: int, p: Vector2) -> void:
	touch(i, p, true)
	touch(i, p, false)
	await frames(2)


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait_until(cond: Callable, max_frames := 3000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## Drags a plant to `to` and lets go.
func move(c: Card, to: Vector2) -> void:
	await wait_until(func(): return c.position.distance_to(c.target_pos) < 6.0, 300)
	touch(1, c.position, true)
	drag(1, c.position.lerp(to, 0.5))
	await frames(2)
	drag(1, to)
	await frames(2)
	touch(1, to, false)
	await wait_until(func(): return c.position.distance_to(c.target_pos) < 3.0, 300)


## Draws a loop with a finger: a circle round `mid`.
func loop(mid: Vector2, r: float, closed := true) -> void:
	var turn := TAU if closed else PI
	touch(2, mid + Vector2(r, 0), true)
	for k in range(1, 25):
		drag(2, mid + Vector2.from_angle(turn * k / 24.0) * r)
		await frames(1)
	touch(2, mid + Vector2.from_angle(turn) * r, false)
	await frames(2)


## Where kind number `k` (of `n`) is gathered for level 1.
func spot(k: int, n: int) -> Vector2:
	return BeltLevel.CENTRE + Vector2.from_angle(-PI / 2.0 + k * TAU / n) * 300.0


## Puts every plant of each kind together, round spot(k).
func gather() -> void:
	var n: int = level.kinds.size()
	for k in n:
		var spec: String = level.kinds[k]
		var mine: Array = level.plants.filter(func(c): return c.item["spec"] == spec)
		for j in mine.size():
			await move(mine[j], spot(k, n) + Vector2.from_angle(j * TAU / mine.size()) * 44.0)


func kids_loops() -> int:
	return level.loops.filter(func(l): return l["fade"] < 0.0).size()


func _initialize() -> void:
	seed(11)
	Engine.time_scale = 4.0
	level = load("res://scripts/game_groups.gd").new()
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(20)

	# Layout: plants lie apart, clear of the robot and the house buttons.
	var apart := true
	for c in level.plants:
		var r: float = c.position.distance_to(BeltLevel.CENTRE)
		apart = apart and r >= level.FIELD_IN - 1.0 and r <= level.FIELD_OUT + 1.0
		for d in level.plants:
			if c != d and c.target_pos.distance_to(d.target_pos) < level.PLANT_GAP - 1.0:
				apart = false
	var far: float = level.FIELD_OUT + Card.SIZE * level.PLANT_SCALE / 2.0
	check(apart and far < HomeButton.SPOT_R - HomeButton.R, "level 1: plants lie apart on the lawn, clear of the house buttons")
	check(level.level_no == 1 and level.kinds.size() == 3 and level.plants.size() == 9, "level 1: three kinds, nine plants")
	var first_kinds: Array = level.kinds.duplicate()

	# Drawing: a short line is not a loop, a loop round nothing or a mix fades.
	await loop(BeltLevel.CENTRE + Vector2(0, -300), 60.0, false)
	check(kids_loops() == 0, "an open line is not a loop")
	await gather()
	var n: int = level.kinds.size()
	var mixed_mid: Vector2 = (spot(0, n) + spot(1, n)) / 2.0
	await loop(mixed_mid, spot(0, n).distance_to(spot(1, n)) / 2.0 + 70.0)
	check(kids_loops() == 0, "a loop round a mix fades away")
	await wait_until(func(): return level.loops.is_empty(), 300)

	# A loop round one kind (all of it) glows.
	await loop(spot(0, n), 140.0)
	var spec0: String = level.kinds[0]
	var glowing: bool = level.plants.filter(func(c): return c.item["spec"] == spec0).all(func(c): return c.glow > 0.0)
	check(kids_loops() == 1 and glowing, "a loop round all of one kind stays, and its plants bloom")
	check(level.plants.filter(func(c): return c.item["spec"] != spec0).all(func(c): return c.glow == 0.0), "other plants don't bloom")
	# Moving a plant of another kind into it turns it into a mix: it fades.
	var stranger: Card = level.plants.filter(func(c): return c.item["spec"] == level.kinds[1])[0]
	var home: Vector2 = stranger.position
	await move(stranger, spot(0, n))
	await frames(5)
	check(kids_loops() == 0, "a plant of another kind moved in: the loop fades")
	await move(stranger, home)
	await wait_until(func(): return level.loops.is_empty(), 300)
	for k in n:
		await loop(spot(k, n), 140.0)
	check(await wait_until(func(): return level.stage == "level_done", 600), "every kind in its own loop: level 1 done")

	# Level 2: the robot draws the loops. A harder field: one kind more.
	check(await wait_until(func(): return level.level_no == 2 and level.stage == "play", 900), "level 2 starts")
	check(level.kinds.size() == 4 and level.plants.size() == 12, "level 2: four kinds, twelve plants (one more than level 1)")
	await tap(3, level.stone_pos(2, 0))
	check(not level.grouping.is_empty() or not level.robot_loops.is_empty(), "tap the two-dot stone: the robot starts grouping")
	await wait_until(func(): return level.grouping.is_empty(), 900)
	await frames(5)
	check(level.robot_loops.size() == 2 and level.stage == "play", "two loops: kinds get mixed, not done yet")
	await tap(3, level.stone_pos(4, 1))
	await wait_until(func(): return level.grouping.is_empty(), 900)
	await frames(5)
	var pure := true
	for lp in level.robot_loops:
		var specs := {}
		for i in lp["members"]:
			specs[level.plants[i].item["spec"]] = true
		pure = pure and specs.size() == 1
		for i in lp["members"]:   # the plants really stand inside their loop
			pure = pure and level.plants[i].target_pos.distance_to(lp["centre"]) < lp["radius"]
	check(level.robot_loops.size() == 4 and pure, "four loops: every kind in its own loop, the plants inside it")
	check(await wait_until(func(): return level.stage == "level_done", 600), "level 2 done")

	# Level 3: loops by what?
	check(await wait_until(func(): return level.level_no == 3 and level.stage == "play", 900), "level 3 starts")
	var shapes := {}
	var paints := {}
	for k in level.kinds:
		shapes[k.get_slice(":", 0)] = true
		paints[k.get_slice(":", 1)] = true
		check(float(Things.KINDS[k.get_slice(":", 0)]["clues"][1]) >= 1.0, "level 3: %s is a flower" % k.get_slice(":", 0))
	check(shapes.size() == 2 and paints.size() == 2 and level.plants.size() == 12, "level 3: two flowers in two colours")
	await tap(3, level.sign_pos("colour"))
	await wait_until(func(): return level.grouping.is_empty(), 900)
	await frames(5)
	var by_colour := true
	for lp in level.robot_loops:
		var vals := {}
		for i in lp["members"]:
			vals[level.plants[i].item["spec"].get_slice(":", 1)] = true
		by_colour = by_colour and vals.size() == 1 and lp["members"].size() == 6
	check(level.robot_loops.size() == 2 and by_colour, "by colour: one loop per colour, six each")
	check(level.stage == "play", "one way tried: not done yet")
	await tap(3, level.sign_pos("shape"))
	await wait_until(func(): return level.grouping.is_empty(), 900)
	await frames(5)
	var by_shape := true
	for lp in level.robot_loops:
		var vals := {}
		for i in lp["members"]:
			vals[level.plants[i].item["spec"].get_slice(":", 0)] = true
		by_shape = by_shape and vals.size() == 1
	check(by_shape, "by shape: one loop per flower")
	check(await wait_until(func(): return level.stage == "done", 900), "both ways tried: the last level is done")
	check(await wait_until(func(): return level.top and level.stage == "play", 6000) and level.stage_no() == 4 and not finished[0],
		"after the last level the top stage (stage 4) starts; the game never ends by itself")

	# Replays pick other plants.
	var differs := false
	for i in 5:
		level.restart()
		await frames(3)
		if level.kinds != first_kinds:
			differs = true
	check(differs, "a replay picks other plants")
	check(level.level_no == 1 and level.stage == "play" and level.loops.is_empty() and level.robot_loops.is_empty(), "restart: back to level 1")
	print("game 11 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
