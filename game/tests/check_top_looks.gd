extends SceneTree
## Check: every game's looks with the top stage (the user, 24 Dec 2026: "need designs for the new stages for each
## world now. then when hit the infinite stage, the designs will randomize in the world"). Levels 1 to 3 keep their
## own look; the top stage shows the game's newest look the first time; each time it starts again it shows a random
## look, never the one just shown, and over many repeats more than one. Each look is drawn, so a broken look shows
## up as a script error. Run from the game folder:
##   godot --headless --path . --script res://tests/check_top_looks.gd
## Exits with code 1 if a check fails.

const REPEATS := 12

var failed := 0


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


## A repeat run: each look differs from the one before, and more than one look turns up.
func _check_repeats(name: String, seen: Array, first_top: int) -> void:
	var differs := true
	var prev := first_top
	var kinds := {}
	for l in seen:
		differs = differs and l != prev
		prev = l
		kinds[l] = true
	check(differs, "%s: each top stage repeat has a different look from the one before (%s)" % [name, str(seen)])
	check(kinds.size() >= 2, "%s: the repeats show more than one look" % name)


func _initialize() -> void:
	seed(7)
	# Games 6 to 14 (PlayLevel): look_index(count).
	var play := [["next", "LOOKS"], ["trying", "LOOKS"], ["questions", "LOOKS"], ["helpers", "LOOKS"],
		["mistakes", "LOOKS"], ["groups", "LAWNS"], ["draw", "PAPERS"], ["make", "FLOORS"], ["suggest", "GRASS"]]
	for gt in play:
		var g = load("res://world_%s.tscn" % gt[0]).instantiate()
		root.add_child(g)
		await process_frame
		var count: int = g.get_script().get_script_constant_map()[gt[1]].size()
		check(count == 4, "game %s: 4 looks (3 levels + the top stage)" % gt[0])
		var own := true
		for n in [1, 2, 3]:
			g.level_no = n
			g.top = false
			own = own and g.look_index(count) == n - 1
		check(own, "game %s: levels 1 to 3 keep their own look" % gt[0])
		g.level_no = g.level_count()
		g._after_last()
		g.queue_redraw()
		await process_frame
		check(g.top and g.look_index(count) == count - 1, "game %s: the first top stage shows the newest look" % gt[0])
		var seen := []
		for r in REPEATS:
			g._after_last()
			g.queue_redraw()
			await process_frame
			seen.append(g.look_index(count))
		_check_repeats("game " + gt[0], seen, count - 1)
		g.restart()
		check(not g.top and g.look_index(count) == 0, "game %s: back to level 1, its own look again" % gt[0])
		g.queue_free()
		await process_frame

	# Games 3, 4 and 5 (and world 1): `look`, stepped with _done() (restart, as a level left on its own does).
	var worlds := [["clues", 4, [0, 1, 2]], ["missing", 4, [0, 1, 2]], ["testing", 4, [0, 1, 2]]]
	for wt in worlds:
		var g = load("res://world_%s.tscn" % wt[0]).instantiate()
		root.add_child(g)
		await process_frame
		var looks := [g.look]
		for k in 2:
			g._done()
			await process_frame
			looks.append(g.look)
		check(looks == wt[2], "world %s: rounds 1 to 3 keep their own looks %s" % [wt[0], str(looks)])
		g._done()
		await process_frame
		check(g.top and g.look == wt[1] - 1, "world %s: the first top stage shows the newest look (%d)" % [wt[0], g.look])
		var seen := []
		for r in REPEATS:
			g._done()
			await process_frame
			seen.append(g.look)
		_check_repeats("world " + wt[0], seen, wt[1] - 1)
		g.queue_free()
		await process_frame

	var rules = load("res://world_rules.tscn").instantiate()
	root.add_child(rules)
	await process_frame
	var older := true
	for k in 3:
		older = older and rules.look < 2
		rules._done()
		await process_frame
	check(older, "world 1: rounds 1 to 3 use the two older kitchens")
	check(rules.round_i == 3 and rules.look == 2, "world 1: the first top stage is the mint kitchen")
	var seen1 := []
	for r in REPEATS:
		rules._done()
		await process_frame
		seen1.append(rules.look)
	_check_repeats("world 1", seen1, 2)
	rules.queue_free()
	await process_frame

	# World 2: stage 6 (a harder magic moves, a fresh level each time): its parasol.
	var w = load("res://main.tscn").instantiate()
	root.add_child(w)
	await process_frame
	w._start(4)
	await process_frame
	check(w.level.parasol == 0, "world 2: stage 5 keeps its cream and lilac parasol")
	w._next()
	await process_frame
	var last: int = w.level.PARASOLS.size() - 1
	check(w.hard and w.level.parasol == last, "world 2: the first stage 6 has the newest parasol")
	var seen2 := []
	for r in REPEATS:
		w._next()
		await process_frame
		seen2.append(w.level.parasol)
	_check_repeats("world 2", seen2, last)
	w.queue_free()
	await process_frame

	print("\ntop stage looks checks: " + ("ALL OK" if failed == 0 else "%d FAILED" % failed))
	quit(1 if failed > 0 else 0)
