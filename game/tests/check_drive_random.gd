extends SceneTree
## Check: level 4 ("copy me") with random roads (fixed off). Every run's roads fit the table, climb up hill (round 2
## wigglier, and the robot's road further from the one it was shown), differ from run to run, and still teach the
## same thing: careful driving makes a careful robot on every random road. Run from the game folder:
##   godot --headless --path . --script res://tests/check_drive_random.gd
## Exits with code 1 if a check fails. Seeded, so it plays the same runs every time.

const SETS := 500
const PLAYS := 3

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


## Drives one careful lap (as check_level4): a small wobble round the middle, a new finger every quarter lap.
func drive() -> void:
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
		drag(finger, level.point(start + along, 9.0 * sin(along * 9.0)))
		await frames(1)
	touch(finger, level.cart.position, false)


func _initialize() -> void:
	seed(2026)
	var D = load("res://scripts/level_drive.gd")
	var reach: float = D.ROAD_R + D.WIGGLE_MAX + D.ROAD_W + D.GRASS
	check(reach <= 450.0 and reach < HomeButton.SPOT_R - HomeButton.R - 4.0,
		"the widest road and its grass stay inside %d px, clear of the house buttons" % roundi(reach))

	var fit := 0
	var fallback := 0
	var up_wig := 0
	var up_gap := 0
	var seen := {}
	var wig1 := 0.0
	var wig2 := 0.0
	for i in SETS:
		var r: Array = D.make_roads()
		if r == D.ROADS:
			fallback += 1
		if r.all(func(s): return D.road_fits(s)):
			fit += 1
		if D.wiggliness(r[2]) > D.wiggliness(r[0]) and D.wiggliness(r[3]) > D.wiggliness(r[1]) \
				and D.wiggliness(r[4]) > D.wiggliness(r[2]) and D.wiggliness(r[5]) > D.wiggliness(r[3]):
			up_wig += 1
		if D.road_gap(r[2], r[3]) > D.road_gap(r[0], r[1]) and D.road_gap(r[4], r[5]) > D.road_gap(r[2], r[3]):
			up_gap += 1
		wig1 += D.wiggliness(r[0]) + D.wiggliness(r[1])
		wig2 += D.wiggliness(r[2]) + D.wiggliness(r[3])
		seen[str(r.map(func(s): return [s[0], snappedf(s[1], 0.1), snappedf(s[2], 1.0)]))] = true
	check(fallback == 0, "every random set of roads was made new (%d fell back to the hand-picked ones)" % fallback)
	check(fit == SETS, "all %d random sets fit the table: inside the rim, clear of the robot, no bend too tight" % fit)
	check(up_wig == SETS, "up hill: each round's roads wiggle more than the last in %d of %d sets (average %d, then %d)"
		% [up_wig, SETS, roundi(wig1 / SETS / 2.0), roundi(wig2 / SETS / 2.0)])
	check(up_gap == SETS, "up hill: each round the robot's road is further from the one it was shown, in %d of %d sets" % [up_gap, SETS])
	check(seen.size() >= SETS - 5, "roads differ from run to run (%d different of %d)" % [seen.size(), SETS])

	# Real play on random roads: careful driving still makes a careful robot, every round.
	Engine.time_scale = 4.0
	level = load("res://scripts/level_drive.gd").new()
	root.add_child(level)
	await frames(10)
	var played := {}
	for run in PLAYS:
		if run > 0:
			level.restart()
			await frames(5)
		played[str(level.roads)] = true
		for rnd in 3:
			await drive()
			check(await wait_until(func(): return level.stage == "after"), "run %d round %d: the robot drives its lap" % [run + 1, rnd + 1])
			check(level.road == level.roads[rnd * 2 + 1], "run %d round %d: on this run's robot road" % [run + 1, rnd + 1])
			check(level.results[rnd] >= 0.9, "run %d round %d: careful driving, careful robot: %d%% of its lap on the road"
				% [run + 1, rnd + 1, roundi(level.results[rnd] * 100)])
			if rnd < 2:
				check(await wait_until(func(): return level.stage == "teach" and level.round_no == rnd + 2, 600), "run %d: round %d starts" % [run + 1, rnd + 2])
	check(played.size() == PLAYS, "each restart gets new roads (%d different of %d)" % [played.size(), PLAYS])

	print("drive random checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
