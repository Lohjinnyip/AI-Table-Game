extends SceneTree
## Check: game 7, "Learn by trying", stays put (the user, 24 Dec 2026: small kids relay things through the middle).
## - The treat and puddles always sit on a tile: let go on the floor they go to the free tile nearest where they were
##   let go (not back across the table); on a taken tile (the start, the robot) they go back as before.
## - 2 to 4 players: a piece not yet in (in a kid's tray) let go on the floor stays there (off the rug, off the house
##   buttons); let go on a free rug tile it lies there; anyone can pick it up again and carry it on into its outline;
##   let go by its tray slot it goes home; on the wrong kind of outline or a taken tile it goes back where it was.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_trying_stay.gd
## Exits with code 1 if a check fails. Seeded.

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func frames(n: int) -> void:
	for i in n:
		await process_frame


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


## A finger picks up whatever is at `from`, carries it to `to` and lets go there.
func carry(from: Vector2, to: Vector2) -> void:
	touch(1, from, true)
	await frames(1)
	drag(1, from.lerp(to, 0.5))
	await frames(1)
	drag(1, to)
	await frames(1)
	touch(1, to, false)
	await frames(2)


func start(n: int) -> void:
	level.level_no = n
	level.stage = ""
	level._start_level(n)
	level.resting = 1.0e6   # the pup waits: these checks are about the pieces


## A floor spot in seat 0's slice, beside their tray: clear of the rug, the trays and the house buttons.
func floor_spot() -> Vector2:
	var a: float = Players.seats[0] + 0.6
	return BeltLevel.CENTRE + Vector2.from_angle(a) * 410.0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(77)
	var C := BeltLevel.CENTRE

	# 1 player: the treat and puddles always sit on a tile.
	Players.setup(1, PI / 2.0)
	level = load("res://scripts/game_trying.gd").new()
	root.add_child(level)
	await frames(3)
	start(1)
	await frames(2)
	var drop := C + Vector2.from_angle(PI * 0.62) * 470.0
	check(level.rug_gap(drop) > 0.0, "the test spot is on the floor")
	var want: Vector2i = level._free_tile_near(drop, level.treat)
	await carry(level.treat.position, drop)
	check(level.treat_cell() == want and level.cell_pos(want).distance_to(drop) < level.CELL * 2.0,
		"the treat let go on the floor goes to the free tile nearest where it was let go")
	var at: Vector2i = level.treat_cell()
	await carry(level.treat.position, level.cell_pos(level.start_cell))
	check(level.treat_cell() == at, "let go on the start mat, it goes back to its tile (as before)")
	await carry(level.treat.position, C)
	check(level.treat_cell() == at, "let go on the robot, it goes back to its tile (as before)")
	start(2)
	await frames(2)
	var pud = level.puddles[0]
	drop = C + Vector2.from_angle(-PI * 0.4) * 470.0
	await carry(pud.position, drop)
	var cells: Array = level.puddle_cells()
	check(level.rug_gap(level.cell_pos(level.cell_of(pud.slot))) <= 0.0 \
		and level.steps_between(level.start_cell, level.treat_cell(), cells) >= 0 \
		and level.cell_pos(level.cell_of(pud.slot)).distance_to(drop) < level.CELL * 2.5,
		"a puddle let go on the floor goes to a free tile near there, and the pup still has a way")
	check(level.parts.is_empty(), "with 1 player there are no trays")
	level.queue_free()
	await frames(2)

	# 2 to 4 players: pieces not yet in stay where they are let go, for anyone to carry on.
	for n in [2, 3, 4]:
		Players.setup(n, PI / 2.0)
		var tag := "%d players" % n
		level = load("res://scripts/game_trying.gd").new()
		root.add_child(level)
		await frames(3)
		start(2)
		await frames(20)
		var spot := floor_spot()
		check(level.rug_gap(spot) > level.SLOT_R, "%s: the test spot is open floor" % tag)
		var mine: Array = level.parts.filter(func(q): return level.part_seat[q] == 0)
		var b = mine[0]
		await carry(b.position, spot)
		await frames(30)
		check(b.state == "rest" and b.slot == -1 and b.target_pos.distance_to(spot) < 60.0 and not level.placed.has(b),
			"%s: a piece let go on the floor stays there" % tag)
		check(level.rug_gap(b.target_pos) >= level.SLOT_R and b.target_pos.distance_to(C) <= level.RIM_IN - level.SLOT_R,
			"%s: ...on the floor, inside the rim" % tag)
		var clear := true
		for a in HomeButton.SPOT_ANGLES:
			clear = clear and b.target_pos.distance_to(C + Vector2.from_angle(a) * HomeButton.SPOT_R) >= HomeButton.R + level.SLOT_R
		check(clear, "%s: ...clear of the house buttons" % tag)
		await frames(60)
		check(b.position.distance_to(b.target_pos) < 3.0, "%s: it stays still" % tag)

		# Anyone picks it up again; on a free rug tile (not an outline) it lies there.
		var lie := Vector2i(-1, -1)
		for y in level.GRID:
			for x in level.GRID:
				var c := Vector2i(x, y)
				if level.on_rug(c) and not level._taken(c, b) and not level._any_open_outline(c) and lie == Vector2i(-1, -1) \
						and level.cell_pos(c).distance_to(C) < 200.0:
					lie = c
		await carry(b.position, level.cell_pos(lie))
		check(b.slot == level.idx(lie) and not level.placed.has(b) and b.state == "belt", "%s: on a free rug tile it lies there" % tag)
		var t0: float = level.time
		while level.time - t0 < 1.5:
			await process_frame
		check(b.position.distance_to(level.cell_pos(lie)) < 4.0, "%s: ...and stays still there (%.0f px)" % [tag, b.position.distance_to(level.cell_pos(lie))])

		# The wrong kind of outline: back where it was (the tile).
		var wrong := Vector2i(-1, -1)
		for o in level.outlines:
			if o[1] != b.kind:
				wrong = o[0]
		await carry(b.position, level.cell_pos(wrong))
		check(b.slot == level.idx(lie) and not level.placed.has(b), "%s: on the wrong kind of outline it goes back where it was" % tag)

		# Carried on into its outline: it clicks in.
		var to: Vector2i = level.outline_for(b)
		await carry(b.position, level.cell_pos(to))
		check(level.placed.has(b) and b.slot == level.idx(to), "%s: carried on into its outline, it clicks in" % tag)
		check(not b in level._grabbable(), "%s: ...and stays (nobody can take it out again)" % tag)

		# Let go by its tray slot: it goes home.
		var other = level.parts.filter(func(q): return not level.placed.has(q))[0]
		await carry(other.position, spot)
		await carry(other.position, level.part_home[other] + Vector2(12, 0))
		t0 = level.time
		while level.time - t0 < 1.5:
			await process_frame
		check(other.slot == -1 and other.state == "belt" and other.position.distance_to(other.home) < 4.0,
			"%s: let go by its tray slot, it goes home" % tag)

		# A new level clears everything that lay about.
		start(3)
		await frames(5)
		check(level.parts.all(func(q): return q.slot == -1 and q.state == "belt" and not level.placed.has(q)),
			"%s: a new level puts every piece back in the trays" % tag)
		level.queue_free()
		await frames(2)
	Players.reset()
	print("game 7 stays-put checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
