extends SceneTree
## Check: game 7, "Learn by trying", team play with 2 to 4 players (the user, 24 Dec 2026: "both": pass to each other,
## and everyone has a part). The kids build the pup's world together: each kid's light turns on when all their pieces
## are in their outlines, and the pup only starts trying when every light is on. So one kid alone (or all but one)
## can never get the pup going or end the level; a piece passed from one kid to another through the middle clicks in;
## and once all are in, every level ends.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_trying_team.gd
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


## Finger i picks up whatever is at `from`, carries it to `to` and lets go there.
func carry(i: int, from: Vector2, to: Vector2) -> void:
	touch(i, from, true)
	await frames(1)
	drag(i, from.lerp(to, 0.5))
	await frames(1)
	drag(i, to)
	await frames(1)
	touch(i, to, false)
	await frames(2)


## Puts seat s's pieces into open outlines of their kind.
func place_seat(s: int) -> void:
	for p in level.parts.duplicate():
		if level.part_seat[p] != s or level.placed.has(p):
			continue
		var to: Vector2i = level.outline_for(p)
		p.target_pos = level.cell_pos(to)
		level._drop(p, -1)


## Runs the level's own step for `seconds` of game time (no frames needed).
func run_for(seconds: float) -> void:
	var t := 0.0
	while t < seconds and level.stage == "play":
		level._play_step(0.1)
		t += 0.1


func play_out() -> bool:
	var guard := 0
	while level.stage == "play" and guard < 50000:
		level._play_step(0.1)
		guard += 1
	return level.stage in ["level_done", "done"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(7007)
	var C := BeltLevel.CENTRE
	for n in [2, 3, 4]:
		Players.setup(n, PI / 2.0)
		level = load("res://scripts/game_trying.gd").new()
		root.add_child(level)
		await frames(3)
		for lv in [1, 2, 3]:
			var tag := "%d players, level %d" % [n, lv]
			level.level_no = lv
			level.stage = ""
			level._start_level(lv)
			await frames(2)
			check(level.lights().size() == n and level.lights().all(func(l): return not l) and level.waiting(),
				"%s: every kid's light starts off, and the pup waits" % tag)

			# One kid alone: their light turns on, but the pup still waits and the level can't end.
			place_seat(0)
			run_for(60.0)
			check(level.seat_done(0) and level.lights().count(true) == 1, "%s: one kid's pieces in: only their light is on" % tag)
			check(level.waiting() and level.tries == 0 and level.pup_cell == level.start_cell and level.stage == "play",
				"%s: one kid alone can't get the pup going or end the level (a minute later)" % tag)

			# All but the last kid: still waiting.
			for s in range(1, n - 1):
				place_seat(s)
			run_for(30.0)
			check(level.waiting() and level.tries == 0 and level.stage == "play" and not level.seat_done(n - 1),
				"%s: all but one kid: the pup still waits" % tag)

			# The last kid's piece is passed: their tray -> a tile in the middle (it lies there) -> a friend carries it in.
			var p = level.parts.filter(func(q): return level.part_seat[q] == n - 1 and not level.placed.has(q))[0]
			var mid := Vector2i(-1, -1)
			var best := INF
			for y in level.GRID:
				for x in level.GRID:
					var c := Vector2i(x, y)
					var d: float = level.cell_pos(c).distance_to(C)
					if level.on_rug(c) and not level._taken(c, p) and not level._any_open_outline(c) and d < best:
						best = d
						mid = c
			await carry(1, p.position, level.cell_pos(mid))
			check(p.slot == level.idx(mid) and not level.placed.has(p), "%s: a piece let go in the middle lies there" % tag)
			var t0: float = level.time
			while level.time - t0 < 1.0:   # it settles on the tile
				await process_frame
			var to: Vector2i = level.outline_for(p)
			await carry(2, level.cell_pos(mid), level.cell_pos(to))
			check(level.placed.has(p), "%s: another kid carries it on into its outline: it clicks in" % tag)
			place_seat(n - 1)
			check(level.lights().all(func(l): return l) and not level.waiting(), "%s: every piece in: every light on" % tag)
			run_for(5.0)
			check(level.tries > 0 or level.steps > 0, "%s: ...and the pup starts trying" % tag)
			check(play_out(), "%s: ...and the level ends (%d tries)" % [tag, level.tries])
		level.queue_free()
		await frames(2)
	Players.reset()
	print("game 7 team checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
