extends SceneTree
## Check: world 2 level 4 ("copy me") with 1 to 4 players (docs/PLAYERS-PLAN.md). One player plays as before. With
## 2 to 4 the lap is a relay: hand-over marks where the slices meet (clear of the start line, the robot, its lap
## ring and the house buttons, on every road), each kid grabs the cart when it reaches their slice and drives it on,
## their slice's edge glows while it's their turn, and the robot still drives its lap. Run from the game folder:
##   godot --headless --path . --script res://tests/check_drive_players.gd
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


func wait_until(cond: Callable, max_frames := 20000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## The points of the hand-over mark at angle b that must stay clear of things: the chalk line's ends, and the
## pennant's foot, top and tip.
func mark_points(b: float) -> Array[Vector2]:
	var W: float = level.ROAD_W
	var foot: Vector2 = level.point(b, -W - 12.0)
	var up: Vector2 = (level.CENTRE - foot).normalized()
	var top := foot + up * 26.0
	return [level.point(b, -W), level.point(b, W), foot, top, top + up.rotated(PI / 2.0) * 16.0]


## What's wrong with the marks on the current road ("" if nothing).
func mark_trouble() -> String:
	var houses: Array[Vector2] = []
	for a in HomeButton.SPOT_ANGLES:
		houses.append(HomeButton.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R)
	for b in level.borders:
		if absf(angle_difference(b, level.START)) < 0.5:
			return "a mark on the start line"
		for p in mark_points(b):
			var r: float = p.distance_to(level.CENTRE)
			if r > level.TABLE_R - 40.0:
				return "a mark off the table"
			if r < 112.0 + 5.0 + 10.0:
				return "a mark on the robot's lap ring"
			for h in houses:
				if p.distance_to(h) < HomeButton.R + 8.0:
					return "a mark on a house button"
	return ""


## Drives one lap as a relay: whoever's slice the cart is in grabs it (their own finger) and drives it on.
## Returns {seats: the seats that drove, grabbed: every grab took the cart, glow: seats whose edge glowed alone during
## their turn}.
func relay_lap() -> Dictionary:
	await wait_until(func(): return level.morph >= 1.0, 600)
	var start: float = level.START
	var along := 0.0
	var finger := -1
	var out := {"seats": [], "grabbed": true, "glow": []}
	while level.stage == "teach" and along < TAU + 0.5:
		var seat: int = Players.seat_of(level.cart.position)
		if seat != finger:
			if finger >= 0:
				touch(finger, level.cart.position, false)
				await frames(1)
			finger = seat
			touch(finger, level.cart.position, true)
			if not level.touches.has(finger) or level.touches[finger]["card"] != level.cart:
				out["grabbed"] = false
			if not seat in out["seats"]:
				out["seats"].append(seat)
		along += 0.04
		drag(finger, level.point(start + along, 9.0 * sin(along * 9.0)))
		await frames(1)
		var g: Array[float] = level.relay_glow
		if g[seat] > 0.9 and range(g.size()).all(func(k): return k == seat or g[k] < 0.1) and not seat in out["glow"]:
			out["glow"].append(seat)
	touch(finger, level.cart.position, false)
	return out


func _initialize() -> void:
	seed(2026)
	Engine.time_scale = 4.0
	for n in range(1, 5):
		Players.setup(n, PI / 2.0)
		level = load("res://scripts/level_drive.gd").new()
		level.fixed = true
		root.add_child(level)
		await frames(10)
		var tag := "%d player%s: " % [n, "" if n == 1 else "s"]
		if n == 1:
			check(level.players == 1 and level.borders.is_empty() and level.relay_seat() == -1,
				tag + "no hand-over marks and no relay glow (as before)")
		else:
			check(level.players == n and level.borders.size() == n, tag + "%d hand-over marks" % level.borders.size())
			var between := true
			for b in level.borders:
				if Players.seat_of(level.CENTRE + Vector2.from_angle(b - 0.1) * 300.0) == Players.seat_of(level.CENTRE + Vector2.from_angle(b + 0.1) * 300.0):
					between = false
			check(between, tag + "each mark is where two kids' slices meet")
			# The marks stay clear on the hand-picked roads and on many random ones.
			var shapes: Array = level.ROADS.duplicate()
			for k in 30:
				shapes += level.make_roads()
			var trouble := ""
			for sh in shapes:
				level.road = sh
				level.morph = 1.0
				trouble = mark_trouble()
				if trouble != "":
					break
			check(trouble == "", tag + "the marks are clear on %d roads %s" % [shapes.size(), trouble])
			level.restart()
			await frames(5)
		# A lap, driven by each kid in turn (with 1 player, the one kid all the way).
		var lap := await relay_lap()
		check(lap["seats"].size() == n and lap["grabbed"], tag + "every kid's finger took the cart in their slice: seats %s" % [lap["seats"]])
		check(level.memory.size() >= 60 and level.stage in ["lap_done", "robot"], tag + "the relay lap ends the kids' turn (%d moments remembered)" % level.memory.size())
		if n >= 2:
			check(lap["glow"].size() == n, tag + "each kid's slice edge glowed while the cart was theirs: %s" % [lap["glow"]])
		check(await wait_until(func(): return level.stage == "after"), tag + "the robot drives its lap")
		check(level.results[0] >= 0.9, tag + "careful relay driving, careful robot: %d%% on the road" % roundi(level.results[0] * 100))
		check(await wait_until(func(): return level.relay_glow.all(func(g): return g < 0.01), 600),
			tag + "no glow while the robot drives")
		level.queue_free()
		await frames(2)
	Players.reset()
	print("drive players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
