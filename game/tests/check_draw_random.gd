extends SceneTree
## Check: game 12, "Draw and guess", with its doodles picked at random each run (fixed = false). Run from the game folder:
##   godot --headless --path . --script res://tests/check_draw_random.gd
## Part 1 picks doodles for many runs and checks the rules of the pick. Part 2 plays each level's learning with the
## robot's own eyes (DoodleLearner) for 50 runs. Part 3 plays a few whole runs with simulated fingers.
## Exits with code 1 if a check fails.

const DL := preload("res://scripts/doodle_learner.gd")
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


func wait_until(cond: Callable, max_frames := 3000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## A kid's drawing of `kind` in a pad's own frame, as strokes (same wobble as check_draw's draw_doodle).
func strokes_of(outlines: Dictionary, kind: String, messy: float) -> Array:
	var sc := 1.0 - 0.2 * messy * randf()
	var off := Vector2(randf_range(-12, 12), randf_range(-12, 12)) * messy
	var turn := randf_range(-0.12, 0.12) * messy
	var out := []
	for line in outlines[kind]:
		var pts := PackedVector2Array()
		for k in range(line.size() - 1):
			var a: Vector2 = line[k]
			var b: Vector2 = line[k + 1]
			var n := maxi(1, int(a.distance_to(b) / 8.0))
			for j in n:
				pts.append((a.lerp(b, float(j) / n) * sc).rotated(turn) + off + Vector2(randf_range(-3, 3), randf_range(-3, 3)) * messy)
		pts.append((line[line.size() - 1] * sc).rotated(turn) + off)
		out.append(pts)
	return out


## Draws `kind` on pad `pad` with finger `finger`, like check_draw's draw_doodle.
func draw_doodle(finger: int, pad: int, kind: String, messy := 1.0) -> void:
	for st in strokes_of(level.OUTLINES, kind, messy):
		var first := true
		for q in st:
			var p: Vector2 = level.from_pad(pad, q)
			if first:
				touch(finger, p, true)
				first = false
			else:
				drag(finger, p)
		touch(finger, level.from_pad(pad, st[st.size() - 1]), false)
		await frames(1)


func result_of(pad: int) -> Array:
	await wait_until(func(): return level.pads[pad]["result"] != "", 900)
	var r := [level.pads[pad]["result"], level.pads[pad]["guess"]]
	await wait_until(func(): return level.pads[pad]["result"] == "" or level.stage != "play", 900)
	return r


func _initialize() -> void:
	randomize()
	var g = load("res://scripts/game_draw.gd").new()   # not on the table: only its picking and outlines
	var outlines: Dictionary = g.OUTLINES
	var pics := {}
	for k in outlines:
		pics[k] = DL.picture(outlines[k])

	# Part 1: the picks.
	check(outlines.size() == 12 and Things.SETS["doodles"].all(func(k): return outlines.has(k)),
		"every doodle in the doodles set has an outline (%d)" % outlines.size())
	var rules_ok := true
	var near_ok := true
	var known_sets := {}
	var new_sets := {}
	var seen := {}
	for r in 200:
		g.pick_doodles()
		var kn: Array = g.known
		var nw: Array = g.new_kinds
		var ok: bool = kn.size() == 3 and nw.size() == 2 and kn.all(func(k): return k in g.TRACE_OK)
		for a in kn + nw:
			if (kn + nw).count(a) != 1:
				ok = false
		ok = ok and g._apart(kn, pics) and g._apart(nw, pics)
		if not ok:
			rules_ok = false
			print("   bad pick: ", kn, nw)
		# each new doodle is among the NEAR_PICK outlines nearest a known one
		var rest: Array = outlines.keys().filter(func(k): return not (k in kn))
		rest.sort_custom(func(a, b): return g._near_known(a, pics) < g._near_known(b, pics))
		var limit: float = g._near_known(rest[g.NEAR_PICK - 1], pics)
		for k in nw:
			if g._near_known(k, pics) > limit + 0.0001:
				near_ok = false
		var kk := kn.duplicate()
		kk.sort()
		known_sets[str(kk)] = true
		new_sets[str(nw)] = true
		for k in kn + nw:
			seen[k] = true
	check(rules_ok, "200 picks: 3 known from the easy-to-trace outlines and 2 new, all different and clearly apart")
	check(near_ok, "the new doodles are always among the outlines nearest a known one (they look a bit alike)")
	check(known_sets.size() >= 20 and new_sets.size() >= 15,
		"runs differ: %d different known sets and %d new pairs in 200 runs" % [known_sets.size(), new_sets.size()])
	check(seen.size() == 12, "every doodle turns up in some run (%d of 12)" % seen.size())
	g.fixed = true
	g.pick_doodles()
	check(g.known == ["house", "tree", "kite"] and g.new_kinds == ["umbrella", "cup"], "fixed = true picks the old doodles")
	g.free()

	# Part 2: 50 runs of the robot's learning, level by level, with its own eyes.
	g = load("res://scripts/game_draw.gd").new()
	var l1_ok := 0
	var l2_ok := 0
	var l3_ok := 0
	var l3_first_wrong := true
	var l3_tries := []
	for r in RUNS:
		g.pick_doodles()
		var m := DL.new()
		for k in g.known:   # level 1: one traced drawing of each known doodle
			m.add(strokes_of(outlines, k, 0.3), k)
		l1_ok += 1 if g.known.all(func(k): return m.knows(k)) else 0
		var right := 0   # level 2: free drawings, turn by turn, until three are right (at most 8)
		for t in 8:
			var k: String = g.known[t % 3]
			var s := strokes_of(outlines, k, 1.0)
			if m.guess(s)["label"] == k:
				right += 1
			m.add(s, k)
			if right >= 3:
				break
		l2_ok += 1 if right >= 3 else 0
		var got := {}   # level 3: new doodles; the first guess can't be right, then it learns
		var tries := 0
		for t in 12:
			var k: String = g.new_kinds[t % 2]
			var s := strokes_of(outlines, k, 1.0)
			var guess: String = m.guess(s)["label"]
			if not m.knows(k) and guess == k:
				l3_first_wrong = false
			if guess == k:
				got[k] = true
			m.add(s, k)
			tries += 1
			if got.size() >= 2:
				break
		l3_tries.append(tries)
		l3_ok += 1 if got.size() >= 2 else 0
	print("   level 3 drawings needed: %s" % [l3_tries])
	check(l1_ok == RUNS, "level 1: after tracing, the robot knows all three doodles (%d of %d runs)" % [l1_ok, RUNS])
	check(l2_ok >= RUNS - 1, "level 2: three right guesses within 8 drawings (%d of %d runs)" % [l2_ok, RUNS])
	check(l3_first_wrong, "level 3: the robot never gets a new doodle right before it has seen one")
	check(l3_ok >= RUNS - 1, "level 3: it learns both new doodles within 12 drawings (%d of %d runs)" % [l3_ok, RUNS])
	g.free()

	# Part 3: whole runs with simulated fingers, doodles picked at random.
	Engine.time_scale = 4.0
	var plays_ok := 0
	var PLAYS := 4
	for play in PLAYS:
		level = load("res://scripts/game_draw.gd").new()
		root.add_child(level)
		await frames(20)
		var ok := true
		var kn: Array = level.known
		ok = ok and level.pads.all(func(d): return d["target"] in kn)
		for t in 16:   # level 1: trace whatever each pad shows
			if level.level_no != 1:
				break
			var i := t % 4
			if level.pads[i]["result"] == "":
				await draw_doodle(0, i, level.pads[i]["target"], 0.3)
			await frames(30)
		ok = ok and await wait_until(func(): return level.level_no == 2 and level.stage == "play", 900)
		for t in 12:   # level 2
			if level.level_no != 2:
				break
			var i := t % 4
			if level.pads[i]["result"] == "" and level.stage == "play":
				await draw_doodle(0, i, level.pads[i]["target"], 1.0)
				await result_of(i)
		ok = ok and await wait_until(func(): return level.level_no == 3 and level.stage == "play", 900)
		var nw: Array = level.new_kinds
		ok = ok and level.pads.all(func(d): return d["target"] in nw)
		var firsts := []
		for t in 16:   # level 3
			if level.stage != "play":
				break
			var i := t % 4
			if level.pads[i]["result"] == "":
				var k: String = level.pads[i]["target"]
				var first: bool = not level.memory.knows(k)
				await draw_doodle(0, i, k, 1.0)
				var r: Array = await result_of(i)
				if first:
					firsts.append(r[0])
		ok = ok and firsts.all(func(x): return x == "wrong")
		ok = ok and await wait_until(func(): return level.stage == "done", 900)
		print("   play %d: known %s, new %s -> %s" % [play + 1, kn, nw, "done" if ok else "STUCK at level %d" % level.level_no])
		plays_ok += 1 if ok else 0
		level.queue_free()
		await frames(2)
	check(plays_ok == PLAYS, "whole runs with random doodles finish all three levels (%d of %d)" % [plays_ok, PLAYS])

	print("game 12 random checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
