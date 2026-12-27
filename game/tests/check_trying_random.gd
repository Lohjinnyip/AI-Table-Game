extends SceneTree
## Check: game 7, "Learn by trying", random layouts. Every run puts the start, the treat and the puddles somewhere new;
## this plays 50 random layouts per level and checks each one is fair (a way through, the puddles really in the way,
## harder each level) and that the pup learns it by itself (not just by running out of tries).
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_trying_random.gd
## Exits with code 1 if a check fails.

const RUNS := 50
## At least this share of runs must end by learning (a short way twice), not by MAX_TRIES. The pup sometimes settles
## on a longer way and runs out of tries; that is the learner, not the layout: the old hand-made layout learns in
## about 80 to 97 of 100 runs, random layouts in about 83 to 84 (probe, 23 Dec 2026). The game still ends then.
const LEARN_RATE := 0.7

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func on_rim(c: Vector2i) -> bool:
	return c.x == 0 or c.y == 0 or c.x == level.GRID - 1 or c.y == level.GRID - 1


## Plays the current level to its end without waiting for frames. True if the pup learned it (streak), not timed out.
func play_out() -> bool:
	var guard := 0
	while level.stage == "play" and guard < 50000:
		level._take_step()
		guard += 1
	return level.streak >= 2


func _initialize() -> void:
	level = load("res://scripts/game_trying.gd").new()
	root.add_child(level)
	for f in 5:
		await process_frame
	check(not level.fixed, "random layouts are the default")
	seed(2026)   # the pup explores at random: a fixed seed plays the same 150 runs every time, so this never flakes
	var none: Array[Vector2i] = []
	var avg := {}
	for n in [1, 2, 3]:
		var fair := 0
		var learned := 0
		var seen := {}
		var total_steps := 0
		var total_tries := 0
		for i in RUNS:
			level.level_no = n
			level._start_level(n)
			var st: Vector2i = level.start_cell
			var tr: Vector2i = level.treat_cell()
			var pud: Array[Vector2i] = level.puddle_cells()
			var spec: Array = level.LAYOUT[n]
			var d0: int = level.steps_between(st, tr, none)
			var d1: int = level.shortest()
			var ok: bool = on_rim(st) and st != tr and level.on_rug(st) and level.on_rug(tr)
			ok = ok and d0 >= spec[0] and d0 <= spec[1]
			ok = ok and pud.size() >= spec[2] and pud.size() <= spec[3]
			ok = ok and not st in pud and not tr in pud
			if pud.is_empty():
				ok = ok and d1 == d0
			else:
				ok = ok and d1 > d0 and d1 <= d0 + level.DETOUR_MAX
			if n == 3:
				var mv: Vector2i = level.moved_to
				var dm: int = level.steps_between(st, mv, pud)
				ok = ok and mv != tr and not mv in pud and mv != st and dm >= 5 and dm <= 10
				ok = ok and absi(mv.x - tr.x) + absi(mv.y - tr.y) >= level.MOVE_FAR
			if ok:
				fair += 1
			seen[[st, tr, pud]] = true
			total_steps += d1
			var won := play_out()
			if n == 3:
				won = won and level.moved
			if won:
				learned += 1
			total_tries += level.tries
		avg[n] = float(total_steps) / RUNS
		check(fair == RUNS, "level %d: all %d random layouts are fair (%d)" % [n, RUNS, fair])
		check(seen.size() >= RUNS * 0.8, "level %d: layouts differ from run to run (%d different of %d)" % [n, seen.size(), RUNS])
		check(learned >= RUNS * LEARN_RATE, "level %d: the pup learned it by itself in %d of %d runs (avg %.1f tries, way %.1f steps)" %
			[n, learned, RUNS, float(total_tries) / RUNS, avg[n]])
	check(avg[2] > avg[1] and avg[3] >= avg[2] - 0.5, "later levels have longer ways (%.1f, %.1f, %.1f steps)" % [avg[1], avg[2], avg[3]])

	# Starting a level again gives a new layout, and the fixed switch still gives the old one.
	level.fixed = true
	var lay: Dictionary = level.make_layout(2)
	check(lay["start"] == level.START and lay["treat"] == level.TREAT_AT and lay["puddles"].size() == 3, "fixed = true gives the hand-made layout")
	level.fixed = false
	print("game 7 random checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
