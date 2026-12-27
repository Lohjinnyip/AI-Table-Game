extends SceneTree
## Check: game 12, "Draw and guess", with 1 to 4 players (docs/PLAYERS-PLAN.md). Run from the game folder:
##   godot --headless --path . --script res://tests/check_draw_players.gd
## For each count: 1 player has the four pads as always; 2 to 4 players have one pad each, in their own slice and
## upright for them, with nothing overlapping. Then a whole run is played (all three levels) with each kid drawing on
## their own pad. Seeded. Exits with code 1 if a check fails.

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


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait_until(cond: Callable, max_frames := 3000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## Draws `kind` neatly on pad `pad` with finger `finger` (the outline, a little wobbly).
func draw_doodle(finger: int, pad: int, kind: String) -> void:
	for line in level.OUTLINES[kind]:
		var pts := []
		for k in range(line.size() - 1):
			var a: Vector2 = line[k]
			var b: Vector2 = line[k + 1]
			var n := maxi(1, int(a.distance_to(b) / 8.0))
			for j in n:
				pts.append(a.lerp(b, float(j) / n) + Vector2(randf_range(-2, 2), randf_range(-2, 2)))
		pts.append(line[line.size() - 1])
		touch(finger, level.from_pad(pad, pts[0]), true)
		for q in pts.slice(1):
			drag(finger, level.from_pad(pad, q))
		touch(finger, level.from_pad(pad, pts[pts.size() - 1]), false)
		await frames(1)


## Plays the current level to its end: each kid draws on their own pad what it shows, turn by turn.
func play_level(n: int) -> bool:
	for t in 40:
		if level.level_no != n or level.stage != "play":
			break
		var i: int = t % level.pads.size()
		await wait_until(func(): return level.pads[i]["result"] == "" or level.stage != "play", 600)   # the last result shown
		if level.stage == "play" and level.level_no == n and level.pads[i]["result"] == "":
			await draw_doodle(i + 1, i, level.pads[i]["target"])
			await wait_until(func(): return level.pads[i]["result"] != "" or level.stage != "play", 600)
	return await wait_until(func(): return level.level_no > n or level.stage == "done", 900)


func _initialize() -> void:
	seed(1212)
	Engine.time_scale = 4.0
	for np in [1, 2, 3, 4]:
		Players.setup(np, PI / 2.0)
		level = load("res://scripts/game_draw.gd").new()
		root.add_child(level)
		await frames(10)
		# Layout, for each level's look.
		var ok := true
		for lvl in [1, 2, 3]:
			if lvl > 1:
				level.level_no = lvl
				level._start_level(lvl)
				await frames(2)
			if np == 1:
				ok = ok and level.pads.size() == 4
				for i in 4:
					ok = ok and level.pad_pos(i).is_equal_approx(BeltLevel.CENTRE + Vector2.from_angle(deg_to_rad(level.PAD_ANGLES[i])) * level.PAD_R)
			else:
				ok = ok and level.pads.size() == np
				for i in np:
					var p: Vector2 = level.pad_pos(i)
					ok = ok and Players.seat_of(p) == i and absf(angle_difference(level.facing(p), Players.facing(i))) < 0.01
					for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(0, 1.3)]:   # corners and crayons
						ok = ok and Players.seat_of(level.from_pad(i, c * level.PAD_HALF)) == i
			# Nothing overlaps: pads (with crayons and the guess bubble), art things, the robot and its dots, house buttons.
			var spots := []
			for i in level.pads.size():
				spots.append([level.pad_pos(i), level.PAD_HALF * 1.42])
			for a in level.desk_angles():
				spots.append([BeltLevel.CENTRE + Vector2.from_angle(a) * level.DESK_R, 50.0])
			for a in HomeButton.SPOT_ANGLES:
				spots.append([BeltLevel.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R])
			spots.append([BeltLevel.CENTRE, 140.0])
			for i in spots.size():
				ok = ok and (spots[i][0] as Vector2).distance_to(BeltLevel.CENTRE) + spots[i][1] < BeltLevel.TABLE_R
				for j in range(i + 1, spots.size()):
					if spots[i][0].distance_to(spots[j][0]) < spots[i][1] + spots[j][1] - 30.0:   # pads are square: a little slack
						ok = false
						print("   overlap (%d players, level %d): %s and %s" % [np, lvl, spots[i][0] - BeltLevel.CENTRE, spots[j][0] - BeltLevel.CENTRE])
		check(ok, "%d player%s: %s" % [np, "" if np == 1 else "s",
			"the four pads as always" if np == 1 else "one pad each, in their own slice and upright for them, nothing overlapping"])
		level.queue_free()
		await frames(2)
		# A whole run, everyone drawing on their own pad.
		level = load("res://scripts/game_draw.gd").new()
		root.add_child(level)
		await frames(10)
		var won := await play_level(1)
		won = won and await wait_until(func(): return level.level_no == 2 and level.stage == "play", 900)
		won = won and await play_level(2)
		won = won and await wait_until(func(): return level.level_no == 3 and level.stage == "play", 900)
		won = won and await play_level(3)
		if not won or level.stage != "done":
			print("   stuck: level %d, stage %s, traced %d, right %d, new_right %s, known %s, new %s, pads %s" % [level.level_no, level.stage, level.traced, level.right, level.new_right, level.known, level.new_kinds, level.pads.map(func(d): return [d["target"], d["result"]])])
		check(won and level.stage == "done", "%d player%s: a whole run finishes all three levels" % [np, "" if np == 1 else "s"])
		level.queue_free()
		await frames(2)
	# Every kid finishes their part: with 2 to 4 players one fast kid can't end a level alone (each pad needs its own
	# trace / right guess), and each seat's light shows its part.
	for np in [2, 3, 4]:
		Players.setup(np, PI / 2.0)
		level = load("res://scripts/game_draw.gd").new()
		root.add_child(level)
		await frames(10)
		for t in 8:   # level 1: only pad 0 traces, again and again
			if level.stage != "play" or (level.traced >= level.known.size() and level.known.all(func(k): return level.memory.knows(k))):
				break
			await wait_until(func(): return level.pads[0]["result"] == "", 600)
			await draw_doodle(1, 0, level.pads[0]["target"])
			await wait_until(func(): return level.pads[0]["result"] != "", 600)
		await wait_until(func(): return level.pads[0]["result"] == "", 600)
		var lights: Array = level.part_lights()
		check(level.stage == "play" and level.level_no == 1 and level.traced >= level.known.size() and lights[0] \
			and not lights.slice(1).any(func(x): return x),
			"%d players, level 1: one kid tracing every outline doesn't end it; only their light is on (%s)" % [np, lights])
		for i in range(1, np):
			await wait_until(func(): return level.pads[i]["result"] == "", 600)
			await draw_doodle(i + 1, i, level.pads[i]["target"])
			await wait_until(func(): return level.pads[i]["result"] != "" or level.stage != "play", 600)
			if i < np - 1:
				await wait_until(func(): return level.pads[i]["result"] == "", 600)
				check(level.stage == "play", "%d players, level 1: still playing until the last kid's pad is done (after %d)" % [np, i + 1])
		check(await wait_until(func(): return level.level_no == 2 or level.stage != "play", 900),
			"%d players, level 1: every light on, level won" % np)
		level.queue_free()
		await frames(2)
	Players.reset()
	Engine.time_scale = 1.0
	print("game 12 players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
