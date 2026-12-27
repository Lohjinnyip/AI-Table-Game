extends SceneTree
## Check: game 7, "Learn by trying": the pup really learns from its tries in all three levels.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_trying.gd
## Exits with code 1 if a check fails.
## Uses the fixed (hand-made) layout; check_trying_random checks the random layouts.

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


func wait_until(cond: Callable, max_frames := 30000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		if guard % 600 == 0:
			level.last_touch = level.time   # a kid touches the table now and then while watching
		await process_frame
	return cond.call()


## True if always taking the way the pup rates best, from the start, reaches the treat.
func follows_arrows_to_treat() -> bool:
	var c: Vector2i = level.start_cell
	for i in 30:
		if c == level.treat_cell():
			return true
		var s: int = level.idx(c)
		var best := 0
		for a in range(1, 4):
			if level.q[s * 4 + a] > level.q[s * 4 + best]:
				best = a
		var n: Vector2i = c + level.DIRS[best]
		if level.on_rug(n):
			c = n
	return c == level.treat_cell()


func move_piece(p: Node2D, to: Vector2) -> void:
	touch(1, p.position, true)
	drag(1, to)
	touch(1, to, false)
	await frames(2)


func _initialize() -> void:
	Engine.time_scale = 16.0
	level = load("res://scripts/game_trying.gd").new()
	seed(7)   # the pup explores at random; a fixed seed keeps this check steady (random layouts: check_trying_random)
	level.fixed = true   # the hand-made layout these checks were written for
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(10)
	check(level.level_no == 1 and level.tries == 0 and level.best_value(level.idx(level.start_cell)) == 0.0, "level 1: the pup knows nothing yet")

	# Kids can move the treat, but not onto the start mat.
	var at: Vector2i = level.treat_cell()
	await move_piece(level.treat, level.cell_pos(level.start_cell))
	await frames(20)
	check(level.treat_cell() == at, "the treat can't go on the start mat")

	check(await wait_until(func(): return level.stage == "level_done"), "level 1: the pup learned the way")
	var tries1: int = level.tries
	check(tries1 < level.MAX_TRIES and level.streak >= 2, "it learned from its own tries: %d tries" % tries1)
	check(follows_arrows_to_treat(), "following its arrows from the start leads to the treat")

	check(await wait_until(func(): return level.level_no == 2 and level.stage == "play", 3000), "level 2 starts, with puddles")
	# A puddle can be dragged to another tile.
	var puddle = level.puddles[0]
	var to := Vector2i(2, 0)
	await move_piece(puddle, level.cell_pos(to))
	check(level.cell_of(puddle.slot) == to, "kids can drag a puddle to another tile")
	await move_piece(puddle, level.cell_pos(Vector2i(5, 2)))
	check(await wait_until(func(): return level.stage == "level_done"), "level 2: the pup learned a way round the puddles")
	check(level.tries < level.MAX_TRIES, "it learned in %d tries" % level.tries)
	var wet := false
	for c in level.path:
		if c in level.puddle_cells():
			wet = true
	check(not wet and level.path[-1] == level.treat_cell(), "its last try went round the puddles to the treat")

	check(await wait_until(func(): return level.level_no == 3 and level.stage == "play", 3000), "level 3 starts")
	check(await wait_until(func(): return level.moved), "once it knows the way, the treat rolls to a new tile")
	await wait_until(func(): return level.tries > level._tries_at_move)
	var old_way := false
	for c in level.first_after_move:
		if c.x >= 5:
			old_way = true
	check(old_way, "out of habit, the pup first heads for the old place")
	check(await wait_until(func(): return level.stage == "done"), "then it learns the new way, and the game is done")
	check(await wait_until(func(): return level.top and level.stage == "play", 20000) and level.stage_no() == 4 and not finished[0],
		"after the last level the top stage (stage 4) starts; the game never ends by itself")

	level.restart()
	await frames(5)
	check(level.level_no == 1 and level.tries == 0, "restart: back to level 1")
	print("game 7 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
