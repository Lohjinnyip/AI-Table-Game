extends SceneTree
## Check: things let go on the open table stay put (worlds 4 and 5; the user, 24 Dec 2026: kids are small and the
## table is big, so a kid carries a thing as far as they reach and lets go, and another kid picks it up and carries
## it on). With 1 to 4 players:
## - world 5 (dress for the weather): a piece let go on the open table stays where it was let go (clear of the robot
##   and the other tap spots), its shelf place fills again, and another kid picks it up and puts it on a doll; with
##   2 to 4 players one kid hands it through the middle and another kid (opposite, or the next one) reaches it from
##   their own edge and puts it on their own doll (a small kid reaches from the edge to about the middle); a piece let go back by the shelf goes home; a resting piece put back on the
##   shelf is put away; at most RESTING_MAX lie about; a new round clears them.
## - world 4 (missing examples): a vegetable let go on the open table stays there (still its hiding place's one out),
##   clear of the robot, the hiding places and the plants; let go back by its hiding place, it goes back to where it
##   landed; carried on to the robot, it is shown to it.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_rest.gd
## Exits with code 1 if a check fails. Seeded.

const TestFix := preload("res://scripts/level_testfix.gd")
const Garden := preload("res://scripts/level_garden.gd")
const REACH := 555.0   # a small kid, from their edge to about the middle (540 px = 30 cm), and a little lean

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


func game_wait(t: float) -> void:
	var t0: float = level.time
	while level.time - t0 < t:
		await process_frame


func wait_until(cond: Callable, limit: float) -> bool:
	var t0: float = level.time
	while not cond.call():
		if level.time - t0 > limit:
			return false
		await process_frame
	return true


## A slow carry (no flick): picked up, moved in steps, held still a moment, let go.
func carry(i: int, card: Card, to: Vector2) -> void:
	var from := card.position
	touch(i, from, true)
	for k in range(1, 5):
		drag(i, from.lerp(to, k / 4.0))
		await frames(2)
	await game_wait(0.2)
	touch(i, to, false)
	await frames(2)


func edge_of(seat: int) -> Vector2:
	return BeltLevel.CENTRE + Vector2.from_angle(Players.seats[seat]) * BeltLevel.TABLE_R


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(2026)
	Engine.time_scale = 4.0
	for n in range(1, 5):
		await _check_testfix(n)
	for n in range(1, 5):
		await _check_garden(n)
	Players.reset()
	print("rest checks: " + ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)


# ---------------------------------------------------------------- world 5

func _check_testfix(n: int) -> void:
	Players.setup(n, PI / 2.0)
	BeltLevel.shared_turn = Players.turn
	level = TestFix.new()
	level.fixed = true
	root.add_child(level)
	await frames(5)
	var who := "dress-up, %d player%s" % [n, "" if n == 1 else "s"]
	# 1 player: the piece farthest from the doll, carried to beside the robot. 2 to 4: kid 1 hands a piece through
	# the middle, towards the kid opposite (or the next one).
	var giver := 0
	var taker := n / 2
	var doll: Vector2 = level.doll_pos(taker)
	var far: Card = null
	var far_i := -1
	for j in level.shelf.size():
		var c = level.shelf[j]
		if c == null or not is_instance_valid(c) or level.shelf_seat[j] != giver:
			continue
		if far == null or c.position.distance_to(doll) > far.position.distance_to(doll):
			far = c
			far_i = j
	var toward := Vector2.from_angle(Players.seats[giver]) + Vector2.from_angle(Players.seats[taker])
	if n == 1 or toward.length() < 0.1:
		toward = (doll - TestFix.CENTRE).normalized().orthogonal()
		if toward.dot(far.position - TestFix.CENTRE) < 0.0:
			toward = -toward
	var let_go: Vector2 = TestFix.CENTRE + toward.normalized() * 120.0
	await carry(0, far, let_go)
	check(far in level.resting and far.state == "rest", who + ": a piece let go by the robot stays on the table")
	check(level.shelf[far_i] != far, who + ": it has left its shelf place")
	await game_wait(TestFix.REFILL_SECONDS + 0.5)
	var at := far.position
	var want: Vector2 = RestSpot.clear(let_go, level._rest_blocks())
	check(at.distance_to(want) < 4.0, who + ": it lies where it was let go, just clear of what takes taps (%.0f px from where it was let go)" % at.distance_to(let_go))
	check(at.distance_to(TestFix.CENTRE) >= TestFix.REST_CLEAR - 1.0, who + ": clear of the robot")
	check(level.shelf[far_i] != null and is_instance_valid(level.shelf[far_i]), who + ": its shelf place fills again")
	await game_wait(1.0)
	check(far.position.distance_to(at) < 2.0, who + ": it stays put")
	if n > 1:
		check(edge_of(giver).distance_to(at) <= REACH, who + ": kid 1 reached it from their edge (%.0f px)" % edge_of(giver).distance_to(at))
		check(edge_of(taker).distance_to(at) <= REACH, who + ": kid %d reaches it from theirs (%.0f px)" % [taker + 1, edge_of(taker).distance_to(at)])
	var fid := far.get_instance_id()
	var taught: int = level.taught
	await carry(1, far, doll)   # another kid carries it on
	await wait_until(func(): return not is_instance_id_valid(fid), 3.0)
	check(not is_instance_id_valid(fid) and level.taught == taught + 1, who + ": another kid picks it up and puts it on the doll")
	check(level.resting.is_empty(), who + ": nothing is left lying about")

	# Let go by its own shelf place: it goes home.
	await game_wait(TestFix.REFILL_SECONDS + 0.5)
	var j0 := -1
	for j in level.shelf.size():
		if level.shelf[j] != null and is_instance_valid(level.shelf[j]):
			j0 = j
			break
	var home: Card = level.shelf[j0]
	await carry(0, home, level.shelf_pos(j0).lerp(TestFix.CENTRE, 0.08))
	await game_wait(0.6)
	check(level.shelf[j0] == home and home.state == "shelf" and home.position.distance_to(level.shelf_pos(j0)) < 8.0,
		who + ": a piece let go by its shelf place goes back")

	# A resting piece put back on the shelf is put away.
	await carry(0, home, let_go)
	var hid := home.get_instance_id()
	check(home in level.resting, who + ": (rested again)")
	await carry(1, home, level.shelf_pos(j0))
	await game_wait(0.5)
	check(not is_instance_id_valid(hid) and level.resting.is_empty(), who + ": a resting piece put back on the shelf is put away")

	# Let go right on the robot: nudged off it. Then at most RESTING_MAX lie about.
	for k in TestFix.RESTING_MAX + 3:
		await game_wait(TestFix.REFILL_SECONDS + 0.3)
		var c: Card = null
		for s in level.shelf:
			if s != null and is_instance_valid(s) and s.state == "shelf":
				c = s
				break
		if c == null:
			continue
		await carry(0, c, TestFix.CENTRE + Vector2(6.0 * k, 4.0))
	await game_wait(0.5)
	check(level.resting.size() <= TestFix.RESTING_MAX and level.resting.size() >= TestFix.RESTING_MAX - 1,
		who + ": at most %d lie about (%d)" % [TestFix.RESTING_MAX, level.resting.size()])
	check(level.resting.all(func(c): return c.position.distance_to(TestFix.CENTRE) >= TestFix.REST_CLEAR - 2.0),
		who + ": pieces let go on the robot are nudged off it")
	check(level.resting.all(func(c): return level.lever_spots.all(func(l): return c.position.distance_to(l) >= TestFix.LEVER_HIT)),
		who + ": and off the levers")
	level.restart()
	await frames(3)
	check(level.resting.is_empty(), who + ": a new round clears them")
	level.queue_free()
	await frames(3)


# ---------------------------------------------------------------- world 4

func _check_garden(n: int) -> void:
	Players.setup(n, PI / 2.0)
	BeltLevel.shared_turn = Players.turn
	level = Garden.new()
	level.fixed = true
	root.add_child(level)
	await frames(5)
	var who := "garden, %d player%s" % [n, "" if n == 1 else "s"]
	var i := -1
	for k in level.spots.size():
		if not level.spots[k]["items"].is_empty():
			i = k
			break
	level.shake(i)
	var c: Card = level.spots[i]["card"]
	await game_wait(1.0)
	# Carried a little way round the table, between the robot and the beds: it stays there.
	var a: float = level.spots[i]["angle"] + 0.5
	var let_go: Vector2 = Garden.CENTRE + Vector2.from_angle(a) * (Garden.SHOW_R + 40.0)
	await carry(0, c, let_go)
	await game_wait(1.0)
	var at := c.position
	var want: Vector2 = RestSpot.clear(let_go, level._rest_blocks())
	check(is_instance_valid(c) and c.state == "loose" and at.distance_to(want) < 4.0,
		who + ": a vegetable let go on the open table stays there (%.0f px from where it was let go)" % at.distance_to(let_go))
	check(level._spot_of(c) == i, who + ": it is still its hiding place's one out")
	check(at.distance_to(Garden.CENTRE) > Garden.SHOW_R, who + ": clear of the robot")
	check(range(level.plants.size()).all(func(p): return at.distance_to(level.plant_pos(p)) >= Garden.PLANT_R),
		who + ": not on a plant")
	await game_wait(1.0)
	check(c.position.distance_to(at) < 2.0, who + ": it stays put")
	# Back by its hiding place: back to where it landed.
	await carry(1, c, level.spot_pos(i))
	await game_wait(1.0)
	check(c.position.distance_to(level.rest_pos(i)) < 4.0, who + ": let go by its hiding place, it goes back to where it landed")
	# Rest it again, then carry it on to the robot: shown to it.
	await carry(0, c, let_go)
	var cid := c.get_instance_id()
	var taught: int = level.taught
	await carry(1, c, Garden.CENTRE)
	await wait_until(func(): return not is_instance_id_valid(cid), 3.0)
	check(not is_instance_id_valid(cid) and level.taught == taught + 1 and level.spots[i]["card"] == null,
		who + ": carried on to the robot, it is shown to it")
	level.queue_free()
	await frames(3)
