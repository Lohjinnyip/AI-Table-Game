extends SceneTree
## Check: level 5 ("magic moves") with random set-ups (fixed off). Every run deals the weathers to the picture
## places, gives each a different suggested move and a new teaching order; the set-ups differ from run to run, the
## pictures stay clear of each other and of the house buttons, and kids who copy the suggested moves can play the
## level to the end. Run from the game folder:
##   godot --headless --path . --script res://tests/check_weather_random.gd
## Exits with code 1 if a check fails. Seeded, so it plays the same runs every time.

const DEALS := 300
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


func wait_until(cond: Callable, max_frames := 6000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## A wobbly hand-drawn move (as check_level5), centred at angle `side` round the table.
func shape(kind: String, side: float, size: float, turn: float) -> PackedVector2Array:
	var at: Vector2 = level.CENTRE + Vector2.from_angle(side) * 370.0
	var pts := PackedVector2Array()
	for i in 41:
		var t := i / 40.0
		var p := Vector2.ZERO
		match kind:
			"swirl":
				p = Vector2.from_angle(t * TAU * 2.3) * (0.15 + 0.85 * t) * 0.5
			"zigzag":
				p = Vector2(t - 0.5, (absf(fposmod(t * 4.0, 2.0) - 1.0) - 0.5) * 0.45)
			"circle":
				p = Vector2.from_angle(t * TAU * 0.95) * 0.45
			_:
				p = Vector2(cos(PI - PI * t), -sin(PI * t)) * 0.5
		p += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 0.04
		pts.append(at + (p * size).rotated(turn))
	return pts


func tap(p: Vector2) -> void:
	touch(0, p, true)
	await frames(2)
	touch(0, p, false)
	await frames(2)


func draw_move(pts: PackedVector2Array) -> void:
	touch(10, pts[0], true)
	await frames(1)
	for i in range(1, pts.size()):
		drag(10, pts[i])
		await frames(1)
	touch(10, pts[pts.size() - 1], false)
	await frames(2)


func deal_key() -> String:
	return str([level.angles, level.moves, level.order])


func is_perm(a: Array, b: Array) -> bool:
	var x := a.duplicate()
	var y := b.duplicate()
	x.sort()
	y.sort()
	return x == y


func _initialize() -> void:
	seed(2026)
	level = load("res://scripts/level_weather.gd").new()
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(10)
	var W: Array = level.WEATHERS

	# Many deals: always a fair deal (each weather one place, one move, once in the order), and they vary.
	var good := 0
	var keys := {}
	var firsts := {}
	var move_for := {}
	for i in DEALS:
		level._deal()
		if is_perm(level.angles.values(), level.ICON_ANGLES.values()) and is_perm(level.angles.keys(), W) \
				and is_perm(level.moves.values(), level.MOVES) and is_perm(level.order, W):
			good += 1
		keys[deal_key()] = true
		firsts[level.order[0]] = true
		move_for[level.moves["rain"]] = true
	check(good == DEALS, "every deal gives each weather its own place, its own suggested move and one turn (%d of %d)" % [good, DEALS])
	check(keys.size() >= 100, "set-ups differ from run to run (%d different of %d)" % [keys.size(), DEALS])
	check(firsts.size() == 4 and move_for.size() == 4, "any weather can come first, and rain's move can be any of the four")

	# The picture places (the same four every deal): clear of each other, the "?" bubble and the house buttons.
	var pos: Array = level.ICON_ANGLES.values().map(func(a): return level.CENTRE + Vector2.from_angle(a) * level.ICON_R)
	var clear := true
	for i in pos.size():
		if pos[i].distance_to(level.pending_pos()) < level.ICON_SIZE + 40.0 + 10.0:
			clear = false
		for j in range(i + 1, pos.size()):
			if pos[i].distance_to(pos[j]) < 2.0 * level.ICON_SIZE + 20.0:
				clear = false
	# Every memory slot, for every weather (the last deal covers all four places), at every fill.
	for a in HomeButton.SPOT_ANGLES:
		var hb: Vector2 = HomeButton.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R
		for w in W:
			if level.icon_pos(w).distance_to(hb) < HomeButton.R + level.ICON_SIZE + 10.0:
				clear = false
			for total in range(level.EACH, level.MAX_EACH * 2 + 1):
				for rank in total:
					if level.slot_pos(w, rank, total).distance_to(hb) < HomeButton.R + level.MEM_SIZE + 10.0:
						clear = false
	check(clear, "weather pictures and memory slots are clear of each other, the \"?\" bubble and the house buttons")

	# Real play: kids copy the suggested moves, in the order asked, then play every weather, through the three rounds.
	var played := {}
	for run in PLAYS:
		finished[0] = false
		level.restart()
		await frames(5)
		played[deal_key()] = true
		check(level.teaching == level.order[0] and level.weathers.size() == 2, "run %d: round 1 has two weathers, and it asks for %s first" % [run + 1, level.order[0]])
		var side := 0.4
		for r in 3:
			check(level.round_i == r and level.weathers.size() == level.ROUND_SIZES[r], "run %d: round %d has %d weathers" % [run + 1, r + 1, level.ROUND_SIZES[r]])
			var guard := 0
			while level.stage == "teach" and guard < 12:
				guard += 1
				side += 1.3
				await draw_move(shape(level.moves[level.teaching], side, randf_range(200, 260), randf() * TAU))
			check(level.stage == "play" and level.weathers.all(func(x): return level.memory.count(x) >= level.EACH),
				"run %d round %d: every weather taught (the new one only), time to play" % [run + 1, r + 1])
			var all_right := true
			var asked := 0
			for k in level.SPELLS_TO_FINISH[r]:
				var w: String = level.weathers[k % level.weathers.size()]
				var before: Dictionary = level.made.duplicate()
				side += 1.1
				await draw_move(shape(level.moves[w], side, randf_range(180, 300), randf() * TAU))
				if not level.pending.is_empty():   # a shaky move it isn't sure of: the kid taps the weather they meant
					asked += 1
					await tap(level.icon_pos(w))
				for x in level.made:
					if level.made[x] != before[x] + (1 if x == w else 0):
						all_right = false
			check(all_right and asked <= 1, "run %d round %d: each suggested move makes its own weather, never another, from any side, any size (asked %d)" % [run + 1, r + 1, asked])
			check(await wait_until(func(): return level.stage == "done"), "run %d: round %d is done" % [run + 1, r + 1])
			if r < 2:
				check(await wait_until(func(): return level.stage == "teach" and level.round_i == r + 1, 4000), "run %d: round %d starts" % [run + 1, r + 2])
		check(await wait_until(func(): return finished[0], 8000), "run %d: after the hard round the level says it is finished" % (run + 1))
	check(played.size() >= 2, "restarts get new set-ups (%d different of %d)" % [played.size(), PLAYS])

	print("weather random checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
