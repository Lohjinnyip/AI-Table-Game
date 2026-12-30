extends SceneTree
## Check: world 9 as a play space (scripts/play_helpers.gd). Vehicles keep pulling in; the hint hand shows the first
## fix; knobs change wires any time; a wrong home says no and teaches nothing; a fix teaches (the wires change); each
## wish comes true (the helpers get the wished kind right by themselves) and the station grows (harbour, airport, rush
## hour); wishes vary their home and vehicles, and all 12 vehicles come; the toys work; restart; and it never gets
## stuck, alone or with 2 to 4 players. Run from the game folder:
##   godot --headless --path . --script res://tests/check_play_helpers.gd
## Exits with code 1 if a check fails.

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


func tap(i: int, pos: Vector2) -> void:
	touch(i, pos, true)
	touch(i, pos, false)
	await frames(2)


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait_until(cond: Callable, max_frames := 3000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## Carries `card` to `to` with finger i (the level isn't turned, so level and screen places are the same).
func carry(i: int, card, to: Vector2) -> void:
	touch(i, card.position, true)
	drag(i, card.position.lerp(to, 0.5))
	drag(i, to)
	await frames(3)
	touch(i, to, false)
	await frames(8)


func waiting() -> bool:
	var v = level.vehicle
	return v != null and is_instance_valid(v) and level.step == "fix" and not v.tweened


## Plays until the wish comes true and the station has grown: kids take every vehicle that waits for help to its
## right home (the robot learns from each). Returns whether it grew.
func play_wish() -> bool:
	var was: int = level.grow
	for guard in 900:
		if level.grow > was:
			return true
		if waiting():
			var v = level.vehicle
			await carry(3, v, level.drop_spot(level.TRUE_HOME[v.item["kind"]]))
		else:
			await frames(6)
	return level.grow > was


func _initialize() -> void:
	Engine.time_scale = 8.0
	seed(9)
	Players.setup(1, PI / 2.0)
	level = load("res://scripts/play_helpers.gd").new()
	root.add_child(level)
	await frames(5)
	check(level.vehicle != null and level.deck.size() == 2 and level.toys.is_empty() and level.grow == 0,
		"it opens busy: a vehicle at the station, two waiting, no toys yet")
	var first_kind: String = level.vehicle.item["kind"]
	check(first_kind == level.wish_kinds[0], "the first vehicle is the wished one (%s)" % first_kind)
	check(level.decide(first_kind) != level.TRUE_HOME[first_kind], "the robot's fresh wires get it wrong (%s -> %s)" % [first_kind, level.decide(first_kind)])

	# A knob tap changes a wire at once.
	var before: int = level.w["road"][2]
	await tap(1, level.wire_spot("road", 2))
	check(level.w["road"][2] != before and level.wire_taps == 1, "a knob tap changes its wire, any time")
	await tap(1, level.wire_spot("road", 2))
	await tap(1, level.wire_spot("road", 2))
	await tap(1, level.wire_spot("road", 2))
	check(level.w["road"][2] == before, "four taps go round to the same wire")

	# The first fix: the hint hand shows it.
	check(await wait_until(waiting, 900), "the first vehicle waits for help")
	var hand: Dictionary = level._tutorial_move()
	check(level._tutorial_on() and hand.has("card") and hand["card"] == level.vehicle, "the hint hand shows taking it home")

	# A wrong home: a bonk, back where it was, nothing learned.
	var v = level.vehicle
	var right: String = level.TRUE_HOME[v.item["kind"]]
	var wrong := "road" if right != "road" else "sea"
	var w_before: Dictionary = level.w.duplicate(true)
	await carry(1, v, level.drop_spot(wrong))
	check(level.teach_count == 0 and level.w == w_before and level.step == "fix", "a wrong home says no and teaches nothing")
	await carry(1, v, level.drop_spot(right))
	check(level.teach_count == 1 and level.w != w_before, "the right home: the robot nudges its wires (%s)" % [level.w])
	check(level._tutorial_move().is_empty(), "right after a fix, no hint")
	level.goal_at = level.time - level.HINT_AFTER - 1.0
	check(await wait_until(func(): return waiting() or level.grow > 0, 900), "another vehicle waits")
	if waiting():
		check(level._tutorial_move().has("card"), "after %d s with no progress the hand hints again" % level.HINT_AFTER)

	# Five wishes in a row, the station growing each time.
	var homes_first := [level.TRUE_HOME[level.wish_kinds[0]]]
	var looks := [level.look]
	for w in 5:
		var grew := await play_wish()
		check(grew, "wish %d %s came true" % [w + 1, level.wish_log[w]])
		if not grew:
			break
		homes_first.append(level.TRUE_HOME[level.wish_kinds[0]])
		looks.append(level.look)
		check(level.wish == 0 and level.play == "play" and level.wish_kinds.all(func(k): return level.decide(k) != level.TRUE_HOME[k]),
			"the next wish %s starts on fresh wires that get it wrong" % [level.wish_kinds])
		if w == 0:
			check(level.toys.has("harbour") and level.toys.size() == 1, "after the first wish: the harbour")
			var n: int = level.deck.size()
			await tap(5, level.toys["harbour"]["pos"])
			check(level.TRUE_HOME[level.deck[0].item["kind"]] == "sea" and level.deck.size() == n, "tap the lighthouse: a boat or submarine joins the line")
		if w == 1:
			check(level.toys.has("airport"), "after the second wish: the airport")
			await tap(5, level.toys["airport"]["pos"])
			check(level.TRUE_HOME[level.deck[0].item["kind"]] == "sky", "tap the tower: a flyer joins the line")
		if w == 2:
			check(level.toys.has("rush") and level.deck_n == 3, "after the third wish: rush hour (a longer line, a traffic light)")
			await wait_until(func(): return level.vehicle != null and level.step == "show", 600)
			await tap(5, level.toys["rush"]["pos"])
			check(level.light_red > 0.0, "tap the traffic light: red")
			await frames(30)
			check(level.step == "show" or level.step == "fix", "on red the vehicle waits at the station")
			await tap(5, level.toys["rush"]["pos"])
			check(level.light_red == 0.0, "tap again: green")
		if w >= 1:
			check(homes_first[-1] != homes_first[-2], "each wish a different home: %s" % [homes_first])
	check(level.wish_log.size() >= 4 and level.wish_log[2].size() == 2 and level.wish_need >= 4,
		"wishes grow: more kinds and dots (%s, now %d dots)" % [level.wish_log, level.wish_need])
	check(looks[0] != looks[1] and looks[1] != looks[2], "the station changes look as it grows: %s" % [looks])
	check(level.seen.size() == 12, "all 12 vehicles came by: %s" % [level.seen.keys()])

	# A quick tap on a waiting vehicle (it hops and honks; it doesn't move).
	var d = level.deck[0]
	var at: Vector2 = d.target_pos
	await tap(6, d.position)
	check(is_instance_valid(d) and d.target_pos == at, "a tap on a waiting vehicle: a honk and a hop, it stays in line")

	# An idle table: a fresh station.
	level.restart()
	await frames(10)
	check(level.grow == 0 and level.toys.is_empty() and level.teach_count == 0 and level.deck_n == 2 and level.wish_log.size() == 1,
		"restart: a fresh station")
	level.queue_free()
	await frames(5)

	# Different visits start with different homes and vehicles.
	var firsts := {}
	for s in 6:
		seed(100 + s)
		Players.setup(1, PI / 2.0)
		var l = load("res://scripts/play_helpers.gd").new()
		root.add_child(l)
		firsts[l.wish_kinds[0]] = l.TRUE_HOME[l.wish_kinds[0]]
		l.queue_free()
		await frames(2)
	var first_homes := {}
	for k in firsts:
		first_homes[firsts[k]] = true
	check(firsts.size() >= 3 and first_homes.size() >= 2,
		"each visit a new first wish: %s" % [firsts])

	# 2 to 4 players: the toys stand clear, and the wishes still come true.
	for players in [2, 3, 4]:
		Players.setup(players, PI / 2.0)
		seed(20 + players)
		level = load("res://scripts/play_helpers.gd").new()
		root.add_child(level)
		await frames(5)
		var ok := true
		for w in 3:
			var grew := await play_wish()
			ok = ok and grew
		check(ok, "%d players: three wishes came true" % players)
		var clear := true
		for t in level.toys:
			if t != "rush" and level.toy_room(level.toys[t]["pos"], t) < 50.0:
				clear = false
				print("      %s room %.0f" % [t, level.toy_room(level.toys[t]["pos"], t)])
		check(clear and level.toys.size() == 3, "%d players: the toys stand clear of the pads, wires and parked vehicles" % players)
		var b0: int = level.w["sea"][0]
		await tap(1, level.wire_spot("sea", 0))
		check(level.w["sea"][0] != b0, "%d players: a knob on a kid's pad changes its wire" % players)
		level.queue_free()
		await frames(5)
	print("helpers play checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
