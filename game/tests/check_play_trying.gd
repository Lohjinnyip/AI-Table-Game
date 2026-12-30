extends SceneTree
## Check: world 7 as a play space (scripts/play_trying.gd). The pup tries from the first second; kids pat it, feed it,
## and drag the treat and puddles about; the treat on the wish spot and three short ways make each wish come true, and
## the rug grows (new looks; toy blocks, a tunnel, a ball); the toys work; the hint hand shows the first step and then
## only after HINT_AFTER seconds; it never gets stuck, alone (5 wishes in a row, one with a kid moving the puddles about
## all the while) or with 2 to 4 players (2 wishes each); an idle table's restart gives a fresh rug. Run from the game
## folder:
##   godot --headless --path . --script res://tests/check_play_trying.gd
## Exits with code 1 if a check fails.

const WISH_GAME_SECONDS := 600.0   # a wish that takes longer than this (game time) has stalled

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


## Carries `card` to `to` with finger i (slowly, so it isn't a flick; the level isn't turned).
func carry(i: int, card, to: Vector2) -> void:
	var from: Vector2 = card.position
	touch(i, from, true)
	for k in range(1, 6):
		drag(i, from.lerp(to, k / 5.0))
		await frames(1)
	await frames(8)
	touch(i, to, false)
	await frames(20)


## Plays until the wish comes true and the rug has grown: a kid puts the treat on the wish spot whenever it isn't
## there (and, with `naughty`, keeps moving a puddle about too). Returns whether it grew within WISH_GAME_SECONDS.
func play_wish(naughty := false) -> bool:
	var was: int = level.grow
	var t0: float = level.time
	var next_mess: float = t0 + 6.0
	while level.grow == was and level.time - t0 < WISH_GAME_SECONDS:
		if level.play == "play" and level.treat.state == "belt" and level.treat_cell() != level.spot \
				and level.pup_cell != level.spot:
			await carry(3, level.treat, level.cell_pos(level.spot))
		elif naughty and level.play == "play" and level.time > next_mess and not level.puddles.is_empty():
			next_mess = level.time + 6.0
			var p = level.puddles[randi() % level.puddles.size()]
			var tiles: Array = level._rug_tiles()
			await carry(4, p, level.cell_pos(tiles[randi() % tiles.size()]))
		else:
			await frames(10)
	return level.grow > was


## Puts the pup on tile `from` (a fresh try) and takes one step `a`; returns where it ended up.
func step_from(from: Vector2i, a: int) -> Vector2i:
	level._new_try()
	level.pup_cell = from
	level.pup_pos = level.cell_pos(from)
	level.path.clear()
	level.path.append(from)
	level.step_to(a)
	var at: Vector2i = level.pup_cell
	level._new_try()
	return at


## A free tile next to `c` and the step from it onto c, or [] if none.
func beside(c: Vector2i) -> Array:
	for a in 4:
		var n: Vector2i = c - level.DIRS[a]
		if level.on_rug(n) and n != level.start_cell and not n in level.puddle_cells() and not n in level.block_cells() \
				and not n in level.tunnel_cells() and n != level.treat_cell():
			return [n, a]
	return []


func _initialize() -> void:
	Engine.time_scale = 8.0
	seed(77)
	Players.setup(1, PI / 2.0)
	level = load("res://scripts/play_trying.gd").new()
	root.add_child(level)
	await frames(20)
	check(level.grow == 0 and level.owned.is_empty() and level.blocks.is_empty() and level.tunnels.is_empty() and level.ball == null,
		"it opens with no new toys yet")
	check(level.treat_cell() != level.spot and level.puddles.size() >= 1 and not level.spot in level.SPOT_OFF,
		"the treat starts off the wish spot, with a puddle on the rug")
	check(await wait_until(func(): return level.steps > 0 or level.tries > 0, 600), "the pup starts trying by itself")
	var hand: Dictionary = level._tutorial_move()
	check(level._tutorial_on() and hand.get("card") == level.treat and hand.get("to") == level.cell_pos(level.spot),
		"the hint hand shows dragging the treat onto the wish spot")
	check(range(level.WISH_DOTS + 1).all(func(w): return Stamp.has(level._wish_key(w))), "the wish cloud's pictures are made as it opens")

	# A pat: hearts, and a little reward for the step it just took.
	await wait_until(func(): return level.resting <= 0.0 and not level.trip.is_empty() and not level.trip[-1][4], 600)
	var t: Array = level.trip[-1]
	var qa: float = level.q[t[0] * 4 + t[1]]
	var pats: float = level.pat_at
	level.pat()
	check(level.pat_at > pats and level.q[t[0] * 4 + t[1]] > qa, "a pat: hearts, and the step it just took is worth more")
	pats = level.pat_at
	await wait_until(func(): return level.resting > 0.0, 600)
	var pp: Vector2 = level.pup_pos
	touch(1, pp, true)
	touch(1, pp, false)
	check(level.pat_at > pats, "a tap on the pup pats it")

	# A puddle can't go on the wish spot, nor block the way.
	var pd = level.puddles[0]
	var slot0: int = pd.slot
	await carry(2, pd, level.cell_pos(level.spot))
	check(pd.slot == slot0, "a puddle let go on the wish spot goes back")
	var open_ok := true
	for c in level._rug_tiles():
		if level.can_put(pd, c):
			var was: int = pd.slot
			pd.slot = level.idx(c)
			open_ok = open_ok and level.shortest() >= 0 and level.steps_between(level.start_cell, level.spot, level.puddle_cells()) >= 0
			pd.slot = was
	check(open_ok, "a puddle may only go where the pup still has a way to the treat and to the spot")

	# Feeding: the treat dropped on the pup (out on the rug) is eaten, and pops back to its tile.
	await wait_until(func(): return level.resting <= 0.0 and level.pup_cell != level.start_cell and level.pup_cell != level.treat_cell(), 1200)
	var tslot: int = level.treat.slot
	var fed: float = level.pat_at
	touch(2, level.treat.position, true)
	for k in 8:
		drag(2, level.treat.position.lerp(level.pup_pos, (k + 1) / 8.0))
		await frames(1)
	drag(2, level.pup_pos)
	touch(2, level.pup_pos, false)
	await frames(10)
	check(level.pat_at > fed and level.treat.slot == tslot, "the treat dropped on the pup: it eats it, and the treat goes back")

	# The first step: the treat onto the spot.
	await carry(3, level.treat, level.cell_pos(level.spot))
	check(level.treat_cell() == level.spot and level.on_spot_once, "the treat goes on the wish spot")
	check(level._tutorial_move().is_empty(), "with the treat on the spot, the hand rests")

	# Five wishes in a row, the rug growing each time (one with a kid moving the puddles about all the while).
	var spots := [level.spot]
	var looks := [level._look()]
	for w in 5:
		var tries0: int = level.tries
		var grew := await play_wish(w == 3)
		check(grew, "wish %d came true (%s), learned in %d tries" % [w + 1, "puddles moved about" if w == 3 else "a short way three times", level.tries - tries0])
		if not grew:
			break
		spots.append(level.spot)
		looks.append(level._look())
		check(level.wish == 0 and level.play == "play" and level.treat_cell() != level.spot, "wish %d: a new spot, dots empty" % (w + 2))
		# (made or queued to be made: headless runs never count a frame as drawn, so Stamp makes no more after the first)
		check(range(level.WISH_DOTS + 1).all(func(k): return Stamp.has(level._wish_key(k)) \
				or level._early.any(func(p): return p[0] == level._wish_key(k))),
			"wish %d: its cloud pictures are made as it grows (early_pics)" % (w + 2))
		var hint: Dictionary = level._tutorial_move()
		level.goal_at -= level.HINT_AFTER + 1.0
		var hint2: Dictionary = level._tutorial_move()
		check(hint.is_empty() and hint2.get("card") == level.treat, "wish %d: the hand hints only after %d s with no progress" % [w + 2, level.HINT_AFTER])
		level.goal_at = level.time
		if w == 0:
			check(level.owned == ["blocks"] and level.blocks.size() == 2, "after the first wish: toy blocks")
			var b: Vector2i = level.block_cells()[0]
			var nb := beside(b)
			level.bump_at = -9.0
			check(not nb.is_empty() and step_from(nb[0], nb[1]) == nb[0] and level.bump_at > 0.0,
				"the pup bonks into the blocks and stays put")
			check(not b in level.way_between(level.start_cell, level.spot, level.puddle_cells()), "the short way goes round the blocks")
		if w == 1:
			check(level.owned.has("tunnel") and level.tunnel_cells().size() == 2, "after the second wish: a tunnel")
			var tun: Array[Vector2i] = level.tunnel_cells()
			var none: Array[Vector2i] = []
			var walls: Array[Vector2i] = []
			walls.append_array(level.puddle_cells())
			walls.append_array(level.block_cells())
			check(level.bfs_steps(level.start_cell, level.spot, walls, tun) <= level.bfs_steps(level.start_cell, level.spot, walls, none) - 2,
				"its first wish needs the tunnel: a shortcut")
			var nt := beside(tun[0])
			check(not nt.is_empty() and step_from(nt[0], nt[1]) == tun[1], "into one end of the tunnel, out of the other")
		if w == 2:
			check(level.ball != null, "after the third wish: a ball")
			await frames(30)
			var bp: Vector2 = level.ball.position
			touch(5, bp, true)
			touch(5, bp, false)
			check(level.ball.state == "roll", "a tap on the ball rolls it")
			await wait_until(func(): return level.ball.state == "rest", 3000)
			bp = level.ball.position
			check(bp.distance_to(level.CENTRE) < level.RIM_IN, "it slows down and stops, inside the rim")
			bp = level.CENTRE + Vector2(-60, 440)   # (on the floor, clear of the rug's pieces)
			level.ball.position = bp
			level.ball.target_pos = bp
			Engine.time_scale = 1.0   # (a flick is measured in real time)
			touch(5, bp, true)
			for k in range(1, 5):
				await frames(1)
				drag(5, bp + Vector2(30 * k, 0))
			touch(5, bp + Vector2(120, 0), false)
			Engine.time_scale = 8.0
			check(level.ball.state == "roll" and level.ball_vel.x > 0.0, "a flick throws it that way")
			await wait_until(func(): return level.ball.state == "rest", 3000)
		if w == 3:
			check(level.owned.size() == 3, "after the fourth wish: no more new toys, just a new look and spot")
	check(spots.size() == 6 and range(5).all(func(i): return spots[i] != spots[i + 1]), "each wish a new spot: %s" % [spots])
	check(range(5).all(func(i): return looks[i] != looks[i + 1]), "the rug changes look as it grows")

	# An idle table: a fresh rug.
	level.restart()
	await frames(1)   # (straight away: the pup tries from the first second, so a few frames later it knows a step)
	var empty := true
	for v in level.q:
		empty = empty and v == 0.0
	check(level.grow == 0 and level.owned.is_empty() and level.blocks.is_empty() and level.tunnels.is_empty() and level.ball == null and empty,
		"restart: a fresh rug, and the pup knows nothing yet")
	level.queue_free()
	await frames(5)

	# 2 to 4 players: the wishes still come true.
	for players in [2, 3, 4]:
		Players.setup(players, PI / 2.0)
		level = load("res://scripts/play_trying.gd").new()
		root.add_child(level)
		await frames(10)
		var ok := true
		for w in 2:
			ok = ok and await play_wish()
		check(ok and level.grow == 2 and level.tunnels.size() == 2, "%d players: two wishes came true (blocks and tunnel here)" % players)
		level.queue_free()
		await frames(5)
	print("trying play checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
