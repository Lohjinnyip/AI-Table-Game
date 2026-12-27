extends SceneTree
## Check: world 3's random rounds (level_clues.gd make_round). Run from the game folder:
##   godot --headless --path . --script res://tests/check_clues_random.gd
## For each round (1, 2, 3) it makes RUNS random rounds and checks that each is a fair puzzle at that difficulty,
## that they vary, and that a real level plays them: the robot starts wrong and the right switches solve it.
## Exits with code 1 if a check fails.

const Clues := preload("res://scripts/level_clues.gd")
const RUNS := 50

var failed := 0


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func frames(n: int) -> void:
	for f in n:
		await process_frame


func _initialize() -> void:
	for li in 3:
		var fair := 0
		var random := 0
		var right_size := 0
		var tries := 0
		var targets := {}
		var pairs := {}
		var three_kinds := 0
		var t0 := Time.get_ticks_msec()
		for run in RUNS:
			var r: Dictionary = Clues.make_round(li)
			if r.has("tries"):
				random += 1
				tries += r["tries"]
			if Clues.fair(r, li):
				fair += 1
			if r["bugs"].size() == Clues.BUGS_IN[li]:
				right_size += 1
			targets[r["target"]] = true
			var kinds := {}
			for it in r["bugs"]:
				kinds[it["kind"]] = true
			if kinds.size() == 3:
				three_kinds += 1
			var ks: Array = kinds.keys()
			ks.sort()
			pairs[str(ks)] = true
		var ms := Time.get_ticks_msec() - t0
		check(random == RUNS, "round %d: a random round was found every time (%d of %d, %.1f tries on average, %d ms for %d)"
			% [li + 1, random, RUNS, tries / maxf(1.0, random), ms, RUNS])
		check(fair == RUNS, "round %d: every round is fair at its difficulty (%d of %d)" % [li + 1, fair, RUNS])
		check(right_size == RUNS, "round %d: %d bugs on the table every time" % [li + 1, Clues.BUGS_IN[li]])
		check(targets.size() >= (6 if li < 2 else 4) and pairs.size() >= 15,   # round 3: few bugs have two different look-alikes
			"round %d: the rounds vary (%d different bugs to find, %d different mixes)" % [li + 1, targets.size(), pairs.size()])
		if li == 2:
			check(three_kinds == RUNS, "round 3: three kinds of bug on the table, so two clues are needed")

	# A real level plays random rounds: the robot starts out wrong, and switching on a perfect mix solves it.
	var level: Node2D = Clues.new()
	root.add_child(level)
	await frames(5)
	var played := true
	for k in 6:   # two times through the three rounds
		var li: int = level.round_i
		var scores: Array[int] = Clues.judge(level.cur)
		var n: int = level.bugs.size()
		var start_wrong: bool = level.score() < n and level.learner.on == {"colour": true}
		var mask := scores.find(n)
		for b in ClueLearner.CLUES.size():
			level.learner.on[ClueLearner.CLUES[b]] = bool(mask & (1 << b))
		var solved: bool = level.score() == n
		if not (start_wrong and solved and n == Clues.BUGS_IN[li] and level.cur.has("tries")):
			played = false
			print("   round %d: start wrong %s, solved %s, %d bugs" % [li + 1, start_wrong, solved, n])
		level._done()   # the next round
		await frames(2)
	check(played, "a real level plays the random rounds in order (1, 2, 3, then again), each starts wrong and can be solved")

	print("random clues checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
