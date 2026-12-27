extends SceneTree
## Check: game 14, things stay put (the user, 24 Dec 2026: small kids relay things through the middle of the big
## table). A food let go on the grass stays there and can be picked up again; let go on the cloth it goes back to its
## plate; on the robot it is nudged off; at most RESTING_MAX foods lie about. A suggestion let go on the grass stays
## (still waiting), on another mat goes back beside its own mat, on the robot is "no, thanks", on its mat is "yes".
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_suggest_stay.gd
## Exits with code 1 if a check fails.

var failed := 0
var level: Node2D
const C := Vector2(540, 540)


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


func settled(c: Card) -> bool:
	return is_instance_valid(c) and c.position.distance_to(c.target_pos) < 8.0


## Picks up `c`, carries it to `to` and lets go there (optionally checking something while it is held).
func carry(c: Card, to: Vector2, while_held := Callable()) -> bool:
	await wait_until(func(): return settled(c) and level._grabbable().has(c), 600)
	touch(1, c.position, true)
	drag(1, c.position.lerp(to, 0.5))
	await frames(2)
	drag(1, to)
	await frames(2)
	var held_ok := true
	if while_held.is_valid():
		held_ok = while_held.call()
	touch(1, to, false)
	await frames(2)
	return held_ok


## A spot on the open grass: between the mats, clear of the robot and the cloth.
func grass(deg: float, r := 240.0) -> Vector2:
	return C + Vector2.from_angle(deg_to_rad(deg)) * r


func fresh() -> void:
	level.level_no = 1
	level._start_level(1)
	await frames(20)


func _initialize() -> void:
	Engine.time_scale = 4.0
	seed(14)
	Players.reset()
	level = load("res://scripts/game_suggest.gd").new()
	level.fixed = true
	root.add_child(level)
	await frames(30)

	# A food let go on the grass stays there, and is still the plate's food.
	await fresh()
	var f: Card = level.foods[0]
	await carry(f, grass(45.0))
	await wait_until(func(): return settled(f), 300)
	check(f.position.distance_to(grass(45.0)) < 10.0 and f in level.resting and level.foods[0] == f,
		"a food let go on the grass stays where it was let go")
	check(level._grabbable().has(f), "...and anyone can pick it up again")
	check(level.mat_at(f.position) < 0 and level.mats.all(func(d): return d["cards"].is_empty()), "...without going on any mat")

	# Relay: picked up from the grass and let go further on, it stays there too.
	await carry(f, grass(135.0))
	await wait_until(func(): return settled(f), 300)
	check(f.position.distance_to(grass(135.0)) < 10.0 and level.resting.count(f) == 1,
		"relayed: picked up again and let go further on, it stays there")

	# Let go on the robot: nudged off it, so the robot's taps stay free.
	await carry(f, C + Vector2(12, 8))
	await wait_until(func(): return settled(f), 300)
	check(f.target_pos.distance_to(C) >= level.REST_CLEAR - 1.0 and f.position.distance_to(C) > level.NO_R and f in level.resting,
		"a food let go on the robot is nudged off it (%d px from the middle)" % int(f.target_pos.distance_to(C)))

	# Let go back on the cloth: it goes home to its plate.
	await carry(f, level.food_pos(0) + Vector2(10, 0).rotated(0.7))
	await wait_until(func(): return settled(f), 300)
	check(f.position.distance_to(level.food_pos(0)) < 10.0 and not f in level.resting,
		"let go on the cloth, a food goes back to its plate")
	await carry(f, level.food_pos(3))
	await wait_until(func(): return settled(f), 300)
	check(f.position.distance_to(level.food_pos(0)) < 10.0, "...its own plate, even let go by another plate")

	# From the grass onto a mat: it goes on the mat and a fresh food comes to its plate.
	await carry(f, grass(-45.0))
	await carry(f, level.mat_pos(0))
	await frames(10)
	check(f in level.mats[0]["cards"] and not f in level.resting and level.foods[0] != f
		and level.foods[0].item["kind"] == f.item["kind"], "from the grass onto a mat: on the mat, and a fresh one on its plate")

	# At most RESTING_MAX foods lie about: one more and the oldest goes home.
	await fresh()
	var spots := [30.0, 60.0, 120.0, 150.0, 210.0, 240.0, 300.0]
	var laid: Array[Card] = []
	for k in spots.size():
		var c: Card = level.foods[k]
		laid.append(c)
		await carry(c, grass(spots[k]))
	await frames(30)
	check(level.resting.size() == level.RESTING_MAX, "at most %d foods lie on the grass (%d)" % [level.RESTING_MAX, level.resting.size()])
	await wait_until(func(): return settled(laid[0]), 300)
	check(laid[0].position.distance_to(level.food_pos(0)) < 10.0 and not laid[0] in level.resting,
		"one more, and the oldest goes back to its plate")
	check(laid[6].position.distance_to(grass(spots[6])) < 10.0, "...the newest stays where it was let go")

	# A suggestion let go on the grass stays there, still waiting for a yes or a no.
	await fresh()
	await carry(level.foods[0], level.mat_pos(0))
	await wait_until(func(): return level.mats[0]["tip"] != null, 600)
	var t: Card = level.mats[0]["tip"]
	var ring_shown := await carry(t, grass(40.0, 210.0), func(): return level.tip_held())
	check(ring_shown, "while a suggestion is carried, the robot shows where no, thanks goes")
	await frames(60)
	check(is_instance_valid(t) and not t.tweened and level.mats[0]["tip"] == t and level.mats[0]["no"].is_empty()
		and t.position.distance_to(grass(40.0, 210.0)) < 10.0, "a suggestion let go on the grass stays there, still waiting")
	check(not level.tip_held(), "...and the ring goes once it is let go")
	check(level._grabbable().has(t), "...and can be picked up again")

	# On another kid's mat: back beside its own mat.
	await carry(t, level.mat_pos(2))
	await wait_until(func(): return settled(t), 300)
	check(level.mats[0]["tip"] == t and t.position.distance_to(level.tip_pos(0)) < 10.0 and level.mats[2]["cards"].is_empty(),
		"a suggestion let go on another mat goes back beside its own mat")

	# On the robot: no, thanks.
	var said: String = t.item["kind"]
	await carry(t, C + Vector2(20, -10))
	await frames(5)
	check(said in level.mats[0]["no"] and level.mats[0]["tip"] != t and level.yes == 0,
		"a suggestion handed back to the robot: no, thanks, and the robot remembers")

	# The next one: relayed over the grass, then onto its mat: yes, please.
	await wait_until(func(): return level.mats[0]["tip"] != null, 600)
	var t2: Card = level.mats[0]["tip"]
	await carry(t2, grass(-40.0, 210.0))
	await carry(t2, level.mat_pos(0))
	await frames(5)
	check(level.yes == 1 and t2 in level.mats[0]["cards"], "relayed over the grass, then onto its mat: yes, please")

	print("game 14 stays-put checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
