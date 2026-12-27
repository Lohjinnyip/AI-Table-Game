extends SceneTree
## Check: game 12, "Draw and guess", all three levels, drawing with simulated fingers. Run from the game folder:
##   godot --headless --path . --script res://tests/check_draw.gd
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


func wait_until(cond: Callable, max_frames := 3000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## Draws `kind` on pad `pad` with finger `finger`, the way a kid might: smaller or bigger, a bit off centre,
## slightly turned and wobbly (`messy` 0 = exactly on the outline).
func draw_doodle(finger: int, pad: int, kind: String, messy := 1.0) -> void:
	var sc := 1.0 - 0.2 * messy * randf()
	var off := Vector2(randf_range(-12, 12), randf_range(-12, 12)) * messy
	var turn := randf_range(-0.12, 0.12) * messy
	for line in level.OUTLINES[kind]:
		var pts := []
		for k in range(line.size() - 1):
			var a: Vector2 = line[k]
			var b: Vector2 = line[k + 1]
			var n := maxi(1, int(a.distance_to(b) / 8.0))
			for j in n:
				pts.append(a.lerp(b, float(j) / n))
		pts.append(line[line.size() - 1])
		var first := true
		for q in pts:
			var local: Vector2 = (q * sc).rotated(turn) + off + Vector2(randf_range(-3, 3), randf_range(-3, 3)) * messy
			var p: Vector2 = level.from_pad(pad, local)
			if first:
				touch(finger, p, true)
				first = false
			else:
				drag(finger, p)
		touch(finger, level.from_pad(pad, (pts[pts.size() - 1] * sc).rotated(turn) + off), false)
		await frames(1)


## Waits for pad `pad`'s result, then returns it ("right" or "wrong") and the robot's guess.
func result_of(pad: int) -> Array:
	await wait_until(func(): return level.pads[pad]["result"] != "", 900)
	var r := [level.pads[pad]["result"], level.pads[pad]["guess"]]
	await wait_until(func(): return level.pads[pad]["result"] == "" or level.stage != "play", 900)
	return r


func _initialize() -> void:
	randomize()
	Engine.time_scale = 4.0
	level = load("res://scripts/game_draw.gd").new()
	level.fixed = true   # the old doodles and order (check_draw_random covers random runs)
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(20)

	# Layout: pads (with their crayons and guess bubbles), the robot and its level dots, the house buttons.
	var spots := []
	for i in 4:
		spots.append([level.pad_pos(i), level.PAD_HALF * 1.42])
		spots.append([level.from_pad(i, Vector2(0, level.PAD_HALF + 30)), 30.0])
		spots.append([level.from_pad(i, Vector2(0, -level.PAD_HALF - 40)), 34.0])
	for a in HomeButton.SPOT_ANGLES:
		spots.append([BeltLevel.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R])
	spots.append([BeltLevel.CENTRE, 140.0])
	var clear := true
	for i in spots.size():
		for j in range(i + 1, spots.size()):
			if i / 3 == j / 3 and i < 12:
				continue   # a pad's own crayons and bubble sit on it
			if spots[i][0].distance_to(spots[j][0]) < spots[i][1] + spots[j][1] + 4.0:
				clear = false
				print("   overlap: %s and %s" % [spots[i][0] - BeltLevel.CENTRE, spots[j][0] - BeltLevel.CENTRE])
	var inside := true
	for i in 4:
		for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			inside = inside and level.from_pad(i, c * level.PAD_HALF).distance_to(BeltLevel.CENTRE) < BeltLevel.TABLE_R - 30.0
	check(clear and inside, "pads, crayons, bubbles, the robot and the house buttons don't overlap; pads fit on the table")

	# Level 1: trace the outlines.
	check(level.level_no == 1 and level.pads.map(func(d): return d["target"]) == ["house", "tree", "kite", "house"],
		"level 1: four pads with outlines to trace (house, tree, kite, house)")
	var p0: Vector2 = level.from_pad(0, Vector2(-30, 30))
	touch(1, p0, true)
	drag(1, p0 + Vector2(40, 0).rotated(level.facing(level.pad_pos(0))))
	touch(1, p0 + Vector2(40, 0).rotated(level.facing(level.pad_pos(0))), false)
	await frames(2)
	check(level.pads[0]["strokes"].size() == 1 and level.pads[0]["result"] == "", "a short line stays on the pad; not traced yet")
	var wiped := false   # (where the wipe falls depends on the drawing's jitter, so watch for it, not a count after)
	for k in 8:
		var had: int = level.pads[3]["strokes"].size()
		await draw_doodle(2, 3, "kite", 2.0)   # lots of lines that aren't the house
		await frames(20)
		wiped = wiped or level.pads[3]["strokes"].size() <= had
	check(wiped, "a big scribble on a pad wipes it for a fresh page")
	await draw_doodle(1, 0, "house", 0.3)
	await wait_until(func(): return level.pads[0]["result"] != "", 120)
	check(level.pads[0]["result"] == "right" and level.memory.knows("house"), "tracing the house: it comes alive, and the robot keeps the drawing")
	await draw_doodle(1, 1, "tree", 0.3)
	await draw_doodle(3, 2, "kite", 0.3)
	await wait_until(func(): return level.pads[2]["result"] != "", 120)
	check(level.memory.knows("tree") and level.memory.knows("kite"), "two people trace at once on their own pads")
	check(await wait_until(func(): return level.level_no == 2 and level.stage == "play", 900), "the robot has seen all three: level 2")

	# Level 2: the robot guesses free drawings from the traced ones.
	check(level.pads.all(func(d): return d["target"] in level.known), "level 2: each pad shows a known picture to draw")
	for i in 4:
		await draw_doodle(i, i, level.pads[i]["target"], 1.0)
	check(await wait_until(func(): return level.level_no == 3 and level.stage == "play", 900),
		"four free drawings (a house, a tree, a kite, a house): at least three right, so level 3")

	# Level 3: something it has never seen. First wrong, then it learns.
	check(level.pads[0]["target"] == "umbrella" and level.pads[1]["target"] == "cup", "level 3: draw an umbrella and a cup")
	await draw_doodle(0, 0, "umbrella", 1.0)
	var u: Array = await result_of(0)
	check(u[0] == "wrong" and u[1] in level.known, "a first umbrella: the robot guesses something it knows (%s)" % u[1])
	await draw_doodle(1, 1, "cup", 1.0)
	var c: Array = await result_of(1)
	check(c[0] == "wrong", "a first cup: wrong too (%s)" % c[1])
	check(level.memory.knows("umbrella") and level.memory.knows("cup"), "but it keeps both drawings with their names")
	var later := []
	for t in 6:
		if level.stage != "play":
			break
		var i := t % 4
		var kind: String = level.pads[i]["target"]
		await draw_doodle(0, i, kind, 1.0)
		var r: Array = await result_of(i)
		later.append("%s %s" % [kind, r[0]])
	print("   level 3 later: %s" % [later])
	check(await wait_until(func(): return level.stage == "done", 900), "once shown, it gets an umbrella and a cup right: the last level is done")
	check(await wait_until(func(): return level.top and level.stage == "play", 6000) and level.stage_no() == 4 and not finished[0],
		"after the last level the top stage (stage 4) starts; the game never ends by itself")

	level.restart()
	await frames(5)
	check(level.level_no == 1 and level.stage == "play" and level.memory.examples.is_empty(), "restart: back to level 1, the robot has forgotten")
	print("game 12 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
