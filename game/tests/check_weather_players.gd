extends SceneTree
## Check: world 2 level 5 ("magic moves") with 1 to 4 players (docs/PLAYERS-PLAN.md). One player plays as before.
## With 2 to 4 each kid gets a hint mat in front of them, upright for them and clear of everything else; kids at
## every seat teach moves drawn upright for themselves, moves drawn from other seats (so turned) make the right
## weather, and the level finishes. Run from the game folder:
##   godot --headless --path . --script res://tests/check_weather_players.gd
## Exits with code 1 if a check fails. Seeded.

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


## A wobbly hand-drawn move of `kind`, drawn by the kid at seat i: in front of them, upright for them.
func seat_move(kind: String, i: int, size: float) -> PackedVector2Array:
	var at: Vector2 = level.CENTRE + Vector2.from_angle(Players.seats[i]) * 350.0
	var pts := PackedVector2Array()
	for k in 41:
		var t := k / 40.0
		var p := Vector2.ZERO
		match kind:
			"swirl":
				# Drawn from the middle out: its first point sits near the middle, which used to make the learner
				# miss it about 1 time in 9 (MoveLearner._gap now also tries the best-fitting turn).
				p = Vector2.from_angle(t * TAU * 2.3) * (0.15 + 0.85 * t) * 0.5
			"zigzag":
				p = Vector2(t - 0.5, (absf(fposmod(t * 4.0, 2.0) - 1.0) - 0.5) * 0.45)
			"circle":
				p = Vector2.from_angle(t * TAU * 0.95) * 0.45
			_:
				p = Vector2(cos(PI - PI * t), -sin(PI * t)) * 0.5
		p += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 0.04
		pts.append(at + (p * size).rotated(Players.facing(i)))
	return pts


func tap(p: Vector2) -> void:
	touch(0, p, true)
	await frames(2)
	touch(0, p, false)
	await frames(2)


func draw_move(pts: PackedVector2Array) -> void:
	touch(10, pts[0], true)
	await frames(1)
	for k in range(1, pts.size()):
		drag(10, pts[k])
		await frames(1)
	touch(10, pts[pts.size() - 1], false)
	await frames(2)


## What's in the way of kid i's hint mat ("" if nothing).
func mat_trouble(i: int) -> String:
	var p: Vector2 = level.seat_hint_pos(i)
	var r: float = level.SEAT_HINT_SIZE
	if p.distance_to(level.CENTRE) + r > level.TABLE_R - 20.0:
		return "off the table"
	for a in HomeButton.SPOT_ANGLES:
		if p.distance_to(HomeButton.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R) < r + HomeButton.R + 6.0:
			return "on a house button"
	for w in level.WEATHERS:
		if p.distance_to(level.icon_pos(w)) < r + level.ICON_SIZE + 6.0:
			return "on the %s picture" % w
		for total in [level.EACH, level.MAX_EACH]:
			for rank in total:
				if p.distance_to(level.slot_pos(w, rank, total)) < r + level.MEM_SIZE + 4.0:
					return "on a remembered move"
	if p.distance_to(level.pending_pos()) < r + 40.0 + 6.0:
		return "on the \"?\" bubble"
	for j in level.players:
		if j != i and p.distance_to(level.seat_hint_pos(j)) < 2.0 * r + 6.0:
			return "on another kid's mat"
	return ""


func _initialize() -> void:
	seed(2026)
	for n in range(1, 5):
		Players.setup(n, PI / 2.0)
		level = load("res://scripts/level_weather.gd").new()
		level.fixed = n % 2 == 1   # hand-picked set-ups with 1 and 3 players, random ones with 2 and 4
		root.add_child(level)
		await frames(10)
		var tag := "%d player%s: " % [n, "" if n == 1 else "s"]
		check(level.players == n, tag + "the level reads the player count")
		if n >= 2:
			var trouble := ""
			var upright := true
			for i in n:
				var t := mat_trouble(i)
				if t != "" and trouble == "":
					trouble = "seat %d: %s" % [i + 1, t]
				if Vector2.DOWN.rotated(Players.facing(i)).dot(Vector2.from_angle(Players.seats[i])) < 0.99:
					upright = false
			check(trouble == "", tag + "each kid's hint mat is clear of everything %s" % trouble)
			check(upright, tag + "each hint mat is upright for its kid (its bottom towards their edge)")
		# Each round (easy, medium, hard): kids take turns teaching the new weather, each drawing the suggested move
		# upright for themselves; then each weather's move drawn by a kid at another seat (so turned another way)
		# makes that weather.
		var k := 0
		for r in 3:
			var guard := 0
			while level.stage == "teach" and guard < 12:
				guard += 1
				await draw_move(seat_move(level.moves[level.teaching], k % n, randf_range(200.0, 260.0)))
				k += 1
			check(level.stage == "play" and level.weathers.all(func(x): return level.memory.count(x) >= level.EACH),
				tag + "round %d: every weather taught, by kids at %d seat%s" % [r + 1, n, "" if n == 1 else "s"])
			var right := true
			var asked := 0
			for m in level.SPELLS_TO_FINISH[r]:
				var w: String = level.weathers[m % level.weathers.size()]
				var before: Dictionary = level.made.duplicate()
				await draw_move(seat_move(level.moves[w], (m + 1) % n, randf_range(200.0, 280.0)))
				if not level.pending.is_empty():   # a shaky move it isn't sure of: the kid taps the weather they meant
					asked += 1
					await tap(level.icon_pos(w))
				for x in level.made:
					if level.made[x] != before[x] + (1 if x == w else 0):
						right = false
			check(right and asked <= 1, tag + "round %d: moves drawn from every seat make their own weather, never another (asked %d)" % [r + 1, asked])
			check(await wait_until(func(): return level.stage == "done"), tag + "round %d is done" % (r + 1))
			if r < 2:
				await wait_until(func(): return level.stage == "teach", 4000)
		level.queue_free()
		await frames(2)
	Players.reset()
	print("weather players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
