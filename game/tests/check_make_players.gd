extends SceneTree
## Check: game 13, "Make something new", with 1 to 4 players (docs/PLAYERS-PLAN.md). Run from the game folder:
##   godot --headless --path . --script res://tests/check_make_players.gd
## For each count and several random levels: 1 player is laid out as always; with 2 to 4 players every kid has their
## own part of the shelf (shared out evenly) and their own wish cloud, in their slice and upright for them, nothing
## overlaps, and every wish can be made. Then a whole run is played to the end. Seeded. Exits with code 1 if a check fails.

const RUNS := 5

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


func carry(c: Card, to: Vector2) -> void:
	await wait_until(func(): return c.position.distance_to(c.target_pos) < 8.0 and level._grabbable().has(c), 600)
	touch(1, c.position, true)
	drag(1, c.position.lerp(to, 0.5))
	await frames(2)
	drag(1, to)
	await frames(2)
	touch(1, to, false)
	await frames(2)


func feed(a: Card, b: Card) -> void:
	var before: int = level.hatches
	await carry(a, level.plate_pos(0))
	await carry(b, level.plate_pos(1))
	await wait_until(func(): return level.hatches > before or level.stage != "play", 600)
	# The new critters come in eggs (toy play): nobody taps them here, so they open by themselves.
	await wait_until(func(): return not level.sealed.has(true) or level.stage != "play", 900)


## Can this look be made by feeding the robot two of these shelf looks?
func makeable(w: Array, shelf: Array) -> bool:
	for i in shelf.size():
		for j in range(i + 1, shelf.size()):
			var a: Array = shelf[i]
			var b: Array = shelf[j]
			if w in level.mixes({"kind": a[0], "paint": a[1], "hat": a[2]}, {"kind": b[0], "paint": b[1], "hat": b[2]}):
				return true
	return false


## The layout of the level now: [ok, why].
func layout_ok(np: int) -> Array:
	var n_shelf: int = level.shelf.size()
	if np == 1:
		for j in n_shelf:
			if not level.shelf_pos(j).is_equal_approx(BeltLevel.CENTRE + Vector2.from_angle(deg_to_rad(level.SHELF_ANGLES[j])) * level.SHELF_R):
				return [false, "1 player: shelf place %d moved" % j]
		if level.plate_angles != level.PLATE_ANGLES:
			return [false, "1 player: plates moved"]
		return [true, ""]
	var share := Players.share(n_shelf)
	var counts := []
	counts.resize(np)
	counts.fill(0)
	for j in n_shelf:
		var p: Vector2 = level.shelf_pos(j)
		var s := Players.seat_of(p)
		counts[s] += 1
		if absf(angle_difference(level.facing(p), Players.facing(s))) > PI / np:
			return [false, "shelf critter %d isn't upright for its kid" % j]
	if counts != share:
		return [false, "shelf shared %s, not %s" % [counts, share]]
	var w: Array = level.lv["wishes"]
	if not w.is_empty():
		if w.size() < np:
			return [false, "fewer wishes than kids"]
		for s in np:
			if level.wish_of(s).is_empty() or Players.seat_of(level.wish_pos(s)) != s:
				return [false, "seat %d has no wish cloud in front of them" % s]
	# Nothing overlaps: shelf, eggs, plates, wish clouds, the robot, the house buttons.
	var spots := []
	for j in n_shelf:
		spots.append([level.shelf_pos(j), Card.SIZE * level.CARD_SCALE * 0.62])
	for j in level.EGG_ANGLES.size():
		spots.append([level.egg_pos(j), 48.0])
	for k in 2:
		spots.append([level.plate_pos(k), level.PLATE_SIZE + 6.0])
	if not w.is_empty():
		for s in np:
			spots.append([level.wish_pos(s), level.WISH_SIZE])
	for a in HomeButton.SPOT_ANGLES:
		spots.append([BeltLevel.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R])
	spots.append([BeltLevel.CENTRE, 140.0])
	for i in spots.size():
		for j in range(i + 1, spots.size()):
			if spots[i][0].distance_to(spots[j][0]) < spots[i][1] + spots[j][1] + 4.0:
				return [false, "overlap: %s and %s" % [spots[i][0] - BeltLevel.CENTRE, spots[j][0] - BeltLevel.CENTRE]]
	return [true, ""]


func _initialize() -> void:
	seed(1313)
	Engine.time_scale = 4.0
	for np in [1, 2, 3, 4]:
		Players.setup(np, PI / 2.0)
		level = load("res://scripts/game_make.gd").new()
		root.add_child(level)
		await frames(10)
		var ok := true
		var why := ""
		for run in RUNS:
			for lvl in [1, 2, 3]:
				level.level_no = lvl
				level._start_level(lvl)
				await frames(2)
				var r := layout_ok(np)
				if not r[0]:
					ok = false
					why = "level %d: %s" % [lvl, r[1]]
				var looks := []
				for c in level.shelf:
					looks.append(level.looks(c.item))
				for wsh in level.lv["wishes"]:
					if not makeable(wsh, looks) or wsh in looks:
						ok = false
						why = "level %d: a wish can't be made" % lvl
		check(ok, "%d player%s, %d random runs: %s%s" % [np, "" if np == 1 else "s", RUNS,
			"laid out as always" if np == 1 else "own shelf part and own wish for each kid, nothing overlapping, every wish can be made",
			"" if ok else " (%s)" % why])
		level.queue_free()
		await frames(2)
		# A whole run to the end.
		level = load("res://scripts/game_make.gd").new()
		root.add_child(level)
		await frames(10)
		var guard := 0
		while level.stage != "done" and guard < 40:
			guard += 1
			await wait_until(func(): return level.stage in ["play", "done"], 900)
			if level.stage == "done":
				break
			var pair: Array = level._helpful_pair()
			if pair.is_empty():
				break
			await feed(pair[0], pair[1])
		check(level.stage == "done", "%d player%s: a whole run finishes all three levels (%d feeds)" % [np, "" if np == 1 else "s", guard])
		level.queue_free()
		await frames(2)
	# Every kid finishes their part: with 2 to 4 players one fast kid can't end a level alone, and each seat's light
	# shows its part (level 1: a critter of theirs fed in; level 2: all their wishes hatched).
	for np in [2, 3, 4]:
		Players.setup(np, PI / 2.0)
		level = load("res://scripts/game_make.gd").new()
		root.add_child(level)
		await frames(10)
		# Level 1: only seat 0's critters, fed again and again.
		level.level_no = 1
		level._start_level(1)
		await frames(2)
		var mine: Array = level.shelf.filter(func(c): return Players.seat_of(level.home_of(c)) == 0)
		for k in 3:
			await feed(mine[0], mine[1])
		var lights: Array = level.part_lights()
		check(level.stage == "play" and level.hatches >= level.HATCHES_TO_WIN and lights[0] \
			and not lights.slice(1).any(func(x): return x),
			"%d players, level 1: %d hatchings from one kid's critters don't end it; only their light is on (%s)" % [np, level.hatches, lights])
		for sidx in range(1, np):
			var theirs: Array = level.shelf.filter(func(c): return Players.seat_of(level.home_of(c)) == sidx)
			await feed(theirs[0], mine[0])
			if sidx < np - 1:
				check(level.stage == "play", "%d players, level 1: still playing until the last kid's critter is fed (after %d)" % [np, sidx + 1])
		check(await wait_until(func(): return level.stage != "play", 300), "%d players, level 1: every light on, level won" % np)
		# Level 2: seat 0's wishes all hatched first.
		level.level_no = 2
		level._start_level(2)
		await frames(2)
		var guard := 0
		while not level.part_done(0) and guard < 10:
			guard += 1
			var w: Array = level.wish_of(0)
			var pair := []
			for i in level.shelf.size():
				for j in range(i + 1, level.shelf.size()):
					if pair.is_empty() and w in level.mixes(level.shelf[i].item, level.shelf[j].item) \
							and not level.wish_of(1) in level.mixes(level.shelf[i].item, level.shelf[j].item):
						pair = [level.shelf[i], level.shelf[j]]
			if pair.is_empty():
				break
			await feed(pair[0], pair[1])
		lights = level.part_lights()
		var others_open: bool = range(1, np).any(func(x): return not level.part_done(x))
		check(level.stage == "play" and lights[0] and others_open,
			"%d players, level 2: one kid's wishes all hatched don't end it (lights %s)" % [np, lights])
		guard = 0
		while level.stage == "play" and guard < 20:
			guard += 1
			var pair2: Array = level._helpful_pair()
			if pair2.is_empty():
				break
			await feed(pair2[0], pair2[1])
		check(level.stage != "play" and level.part_lights().all(func(x): return x),
			"%d players, level 2: when every kid's wishes have hatched, it's won" % np)
		level.queue_free()
		await frames(2)
	Players.reset()
	Engine.time_scale = 1.0
	print("game 13 players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
