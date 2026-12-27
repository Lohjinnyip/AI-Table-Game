extends SceneTree
## Check: world 3, "Find the clues" (the busy board of clue switches), with simulated touches. Run from the game folder:
##   godot --headless --path . --script res://tests/check_clues.gd
## Exits with code 1 if a check fails.

const Clues := preload("res://scripts/level_clues.gd")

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


func tap(i: int, p: Vector2) -> void:
	touch(i, p, true)
	touch(i, p, false)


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


## Tap the switch for `clue` on board `board` (0 = top, 1 = bottom).
func flip(clue: String, board := 0) -> void:
	tap(0, level.switch_pos(board, ClueLearner.CLUES.find(clue)))


## Turn switches on or off so that exactly `want` are on.
func set_clues(want: Array) -> void:
	for clue in ClueLearner.CLUES:
		if level.learner.on.get(clue, false) != (clue in want):
			flip(clue)


## Score of every mix of switches in the current round: [all on, best mix with colour on, perfect mixes].
func every_mix() -> Array:
	var keep: Dictionary = level.learner.on.duplicate()
	var all_on := 0
	var colour_best := 0
	var perfect := 0
	for mask in 64:
		level.learner.on = {}
		for b in 6:
			if mask & (1 << b):
				level.learner.on[ClueLearner.CLUES[b]] = true
		var s: int = level.score()
		if mask == 63:
			all_on = s
		if level.learner.on.get("colour", false):
			colour_best = maxi(colour_best, s)
		if s == 8:
			perfect += 1
	level.learner.on = keep
	return [all_on, colour_best, perfect]


func _initialize() -> void:
	Engine.time_scale = 4.0
	level = load("res://scripts/level_clues.gd").new()
	level.fixed = true   # the hand-made rounds; random rounds are checked in check_clues_random.gd
	root.add_child(level)
	await frames(30)

	# Layout: switches, sorted bugs, signs and the house buttons don't overlap.
	var spots := []
	for b in 2:
		for i in 6:
			spots.append([level.switch_pos(b, i), Clues.SWITCH_SIZE])
	for apple in [true, false]:
		for n in 8:
			spots.append([level.side_pos(apple, n), Card.SIZE / 2.0 * Clues.CARD_SCALE])
		spots.append([level.sign_pos(apple), 40.0])
	for a in HomeButton.SPOT_ANGLES:
		spots.append([BeltLevel.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R])
	var clear := true
	for i in spots.size():
		for j in range(i + 1, spots.size()):
			if spots[i][0].distance_to(spots[j][0]) < spots[i][1] + spots[j][1] + 4.0:
				clear = false
				print("   overlap: %s and %s" % [spots[i][0] - BeltLevel.CENTRE, spots[j][0] - BeltLevel.CENTRE])
		if spots[i][0].distance_to(BeltLevel.CENTRE) - spots[i][1] < Robot.MEMORY_R + 30.0:
			clear = false
	check(clear, "switches, bugs, signs and house buttons don't overlap, and stay clear of the robot's memory")

	# Every round is a real puzzle (checked for all 64 mixes of switches).
	for r in 3:
		var mix := every_mix()
		check(mix[0] < 8 and mix[1] < 8 and mix[2] > 0,
			"round %d: all switches on gets some wrong (%d of 8), colour on never gets all 8, %d mixes do" % [r + 1, mix[0], mix[2]])
		level._done()   # a finished round moves on (restart alone starts easy)
		await frames(2)
	# After round 3 comes the top stage (stage 4): round 3's board again, and after it the top stage again.
	check(level.top and level.round_i == 2, "after round 3: the top stage (stage 4)")
	level._done()
	await frames(2)
	check(level.top and level.round_i == 2, "after the top stage: the top stage again")
	level.restart()   # a table left alone (or a new visit) starts easy
	await frames(2)
	check(not level.top and level.round_i == 0, "a fresh start goes back to round 1")

	check(level.learner.on == {"colour": true} and level.score() < 8, "the robot starts out looking only at colour")
	var wrong_shown: int = level.bugs.filter(func(c): return c.question).size()
	check(wrong_shown == 8 - level.score(), "bugs on the wrong side show a '?'")
	await frames(40)
	var on_sides := true
	for c in level.bugs:
		var apple: bool = level.learner.predict(c.item)["label"]
		on_sides = on_sides and (c.position.x < BeltLevel.CENTRE.x) == apple
	check(on_sides, "the bugs lie on the side the robot chose: the bug to find left, the rest right")

	# Flipping a switch re-sorts straight away; both boards work the same switches.
	var before: int = level.score()
	flip("shell", 1)
	check(level.learner.on.get("shell", false) and level.flips == 1, "tapping a switch on the bottom board turns its clue on")
	flip("shell", 0)
	check(not level.learner.on.get("shell", false), "the same switch on the top board turns it off again")
	check(level.score() == before, "...and the robot is back where it was")

	# Bugs can't be dragged: they only squish when poked.
	var f: Card = level.bugs[0]
	touch(1, f.position, true)
	check(level.touches[1]["card"] == null and f.is_squishing(), "a bug only squishes when poked")
	touch(1, f.position, false)

	# Hint: after a while, the switch that would help most wiggles.
	var hinted := await wait_until(func(): return level.switch_wobble.values().any(func(w): return w > 0.0), 30.0)
	check(hinted, "after a while without progress, a helpful switch wiggles")

	# Solving: colour off, spots on gets all eight right, and the round ends.
	set_clues(["spots"])
	check(level.score() == 8 and level.phase == Clues.Phase.DONE, "colour off and spots on: all eight on their right sides")
	check(level.robot.celebrate, "the robot dances and its memory parades")
	await wait_until(func(): return level.phase_time > 2.5, 5.0)
	tap(2, BeltLevel.CENTRE)
	await frames(3)
	check(level.round_i == 1 and level.phase == Clues.Phase.SORT and level.learner.on == {"colour": true},
		"tapping the robot starts the next round (bees), colour on again")

	# A table left alone (or a fresh visit) always opens on the easy round.
	level.restart()
	await frames(2)
	check(level.round_i == 0, "a restart that isn't a finished round starts easy again")

	print("find-the-clues checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
