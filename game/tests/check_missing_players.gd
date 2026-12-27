extends SceneTree
## Check: world 4, the robot gardener, with 1 to 4 players (docs/PLAYERS-PLAN.md). For each count: every kid has
## hiding places in front of them, nothing overlaps, and kids playing from their own seats (shaking their own
## hiding places and showing the robot what pops out) get the round done. Run from the game folder:
##   godot --headless --path . --script res://tests/check_missing_players.gd
## Exits with code 1 if a check fails. Seeded.

const Garden := preload("res://scripts/level_garden.gd")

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


func wait_until(cond: Callable, limit: float) -> bool:
	var start := Time.get_ticks_msec()
	while not cond.call():
		if (Time.get_ticks_msec() - start) * Engine.time_scale > limit * 1000.0:
			return false
		await process_frame
	return true


func carry(i: int, card: Card, to: Vector2) -> void:
	touch(i, card.position, true)
	drag(i, card.position.lerp(to, 0.5))
	await frames(2)
	drag(i, to)
	await frames(2)
	touch(i, to, false)


func tap(i: int, p: Vector2) -> void:
	touch(i, p, true)
	await frames(1)
	touch(i, p, false)
	await frames(1)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(2026)
	Engine.time_scale = 8.0
	for n in range(1, 5):
		Players.setup(n, PI / 2.0)
		level = Garden.new()
		root.add_child(level)
		await frames(5)
		var who := "%d player%s" % [n, "" if n == 1 else "s"]

		# Layout: the old one for 1 or 2 players; a ring for 3 or 4.
		check(level.ring == (n >= 3), who + ": " + ("plants in a ring" if n >= 3 else "the two side beds"))
		if n <= 2:
			check(level.spots.map(func(s): return s["angle"]) == Garden.SPOTS.map(func(s): return s["angle"]),
				who + ": the hiding places are where they always were")
		var per_seat := []
		for i in n:
			per_seat.append(0)
		for i in level.spots.size():
			per_seat[Players.seat_of(level.spot_pos(i))] += 1
		check(per_seat.all(func(k): return k >= 1), who + ": every kid has hiding places in front of them " + str(per_seat))

		# Nothing overlaps: hiding places, where their vegetables land, plants, the robot's patio, house buttons.
		var clashes := []
		for i in level.spots.size():
			var sp: Vector2 = level.spot_pos(i)
			var rest: Vector2 = level.rest_pos(i)
			if sp.distance_to(Garden.CENTRE) + Garden.SPOT_R > Garden.TABLE_R - 2.0:
				clashes.append("spot %d off the table" % i)
			for j in level.plants.size():
				if rest.distance_to(level.plant_pos(j)) < 140.0:
					clashes.append("vegetable from spot %d lands on plant %d" % [i, j])
				if sp.distance_to(level.plant_pos(j)) < Garden.SPOT_R + Garden.PLANT_R + 20.0:
					clashes.append("spot %d / plant %d" % [i, j])
			for j in range(i + 1, level.spots.size()):
				if sp.distance_to(level.spot_pos(j)) < 2.0 * Garden.SPOT_R + 20.0:
					clashes.append("spot %d / spot %d" % [i, j])
				if rest.distance_to(level.rest_pos(j)) < 100.0:
					clashes.append("vegetables of spots %d and %d" % [i, j])
			for a in HomeButton.SPOT_ANGLES:
				if sp.distance_to(HomeButton.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R) < Garden.SPOT_R + HomeButton.R + 6.0:
					clashes.append("spot %d / house button" % i)
		for j in level.plants.size():
			for k in range(j + 1, level.plants.size()):
				if level.plant_pos(j).distance_to(level.plant_pos(k)) < 2.0 * Garden.PLANT_R + 10.0:
					clashes.append("plant %d / plant %d" % [j, k])
			if level.plant_pos(j).distance_to(Garden.CENTRE) < Robot.MEMORY_R + Garden.PLANT_R:
				clashes.append("plant %d / the robot's memory" % j)
		check(clashes.is_empty(), who + ": nothing overlaps " + str(clashes))

		# Play round 1 from the kids' own seats: each kid shakes only their own hiding places and shows the robot
		# what pops out in front of them. The round gets done.
		check(await wait_until(func(): return level.phase in [Garden.Phase.FIND, Garden.Phase.DONE], 120.0),
			who + ": the robot waters, then the kids' turn")
		var used := []
		for i in n:
			used.append(false)
		for step in 60:
			if level.phase == Garden.Phase.DONE:
				break
			if not level.step == "" or not level.queue.is_empty():
				await frames(5)
				continue
			var moved := false
			for i in level.spots.size():   # a vegetable that's out: the kid in front of it shows it to the robot
				var c: Card = level.spots[i]["card"]
				if c != null and is_instance_valid(c) and c.state == "loose":
					var seat: int = Players.seat_of(level.spot_pos(i))
					used[seat] = true
					await carry(seat, c, Garden.CENTRE)
					moved = true
					break
			if not moved:   # otherwise shake a place that still hides something that would help
				for i in level.spots.size():
					if level._spot_helps(i) != "" or (step > 20 and not level.spots[i]["items"].is_empty()):
						await tap(Players.seat_of(level.spot_pos(i)), level.spot_pos(i))
						break
			await frames(20)
		check(await wait_until(func(): return level.phase == Garden.Phase.DONE, 120.0),
			who + ": kids playing from their own seats get the round done " + str(level.results))
		level.queue_free()
		await frames(3)
	Players.reset()
	print("missing-players checks: " + ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
