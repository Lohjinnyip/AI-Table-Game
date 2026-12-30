extends SceneTree
## Check: world 5 as a play space (scripts/play_testing.gd). Kids dress the doll, the robot keeps every piece as an
## example and dresses the test dolls when a lever is pulled (or by itself); all five right makes the wish come true and
## the room grows (a new look, a new place, the mirror, the chest); the toys work; the hint hand; restart; and it never
## gets stuck, alone (five wishes in a row, with silly outfits shown on the way) or with 2 to 4 players (two each).
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_play_testing.gd
## Exits with code 1 if a check fails.

const PlayTesting := preload("res://scripts/play_testing.gd")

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


func tap(i: int, p: Vector2) -> void:
	touch(i, p, true)
	touch(i, p, false)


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
	var from: Vector2 = card.position
	touch(i, from, true)
	drag(i, from.lerp(to, 0.5))
	await frames(2)
	drag(i, to)
	await frames(2)
	touch(i, to, false)
	await frames(4)


func helpful_card():
	for c in level._grabbable():
		if not c.tweened and level.helps(c.item):
			return c
	return null


## Puts `card` on kid `seat`'s doll for weather `w` (tapping the weather first). Returns whether it went on.
func put_on(card, w: String, seat := 0) -> bool:
	if level.doll_weathers[seat] != w:
		tap(2, level.button_pos(w, seat))
		await frames(2)
	var id: int = card.get_instance_id()
	await carry(1, card, level.doll_pos(seat))
	return await wait_until(func(): return not is_instance_id_valid(id), 300)


## Runs a test (pulls lever 0) and waits for it to end.
func run_test() -> void:
	tap(3, level.lever_pos(0))
	await wait_until(func(): return level.phase != PlayTesting.Phase.RUN, 3000)


## Plays until the wish comes true and the room has grown, as kids who fix what the test shows: put a piece that helps
## on the doll for its weather, and test again once nothing is left to fix. Returns whether it grew.
func play_wish() -> bool:
	var was: int = level.grow
	for guard in 200:
		if level.grow > was:
			return true
		if level.play != "play" or level.phase != PlayTesting.Phase.READY:
			await frames(10)
			continue
		if level.needs().is_empty():
			await run_test()
			await frames(5)
			continue
		var c = helpful_card()
		if c == null:
			await frames(20)
			continue
		await put_on(c, Clothes.weather_of(c.item))
	return level.grow > was


## Toys stand clear of the dolls, the weather buttons, the shelf, the levers and the windows.
func toys_clear() -> bool:
	for t in level.toys.values():
		var p: Vector2 = t["pos"]
		var r: float = level.toy_r()
		for seat in level.doll_count():
			if p.distance_to(level.doll_pos(seat)) < r + level.doll_r():
				return false
			for w in Clothes.WEATHERS:
				if p.distance_to(level.button_pos(w, seat)) < r + level.button_r():
					return false
		for i in level.shelf_spots.size():
			if p.distance_to(level.shelf_pos(i)) < r + level.SLOT_R - 10.0:
				return false
		for i in level.lever_spots.size():
			if p.distance_to(level.lever_pos(i)) < r + level.LEVER_SIZE:
				return false
		for i in level.DAY_COUNT:
			if level.window_gap(i, p) < r * 0.6:
				return false
		for o in level.toys.values():
			if o != t and p.distance_to(o["pos"]) < r * 2.0:
				return false
	return true


func _initialize() -> void:
	Engine.time_scale = 8.0
	seed(11)
	Players.setup(1, PI / 2.0)
	level = PlayTesting.new()
	root.add_child(level)
	await frames(10)
	check(level.grow == 0 and level.toys.is_empty() and level.place == "park", "it opens at the park, with no toys yet")
	check(level.days.size() == 5 and not level.needs().is_empty() and level.best == 0,
		"five test days, a robot with gaps (%d pieces to fix), and no dots yet" % level.needs().size())
	check(level.shelf.all(func(c): return c != null) and helpful_card() != null, "the wardrobe is full and has a piece that helps")
	var hand: Dictionary = level._tutorial_move()
	check(level._tutorial_on() and hand.has("at") and hand["at"] == level.lever_pos(0), "the hint hand shows pulling the lever first")

	# The first test: the robot dresses its dolls and some come out wrong.
	await run_test()
	check(level.runs.size() == 1 and level.best < 5 and level.best == level.runs[0].count(true),
		"the first test: %d of 5 dressed right, the dots show it" % level.best)
	hand = level._tutorial_move()
	check(not hand.is_empty() and level.runs.size() < 2, "the guided round goes on: it shows the weather or a piece that helps")

	# Silly outfits teach silly things, and a better example puts them right.
	var wrong = null
	for c in level._grabbable():
		if Clothes.weather_of(c.item) != "snow":
			wrong = c
			break
	var kind: String = wrong.item["kind"]
	await put_on(wrong, "snow")
	check(level.memory.any(func(m): return m["item"]["kind"] == kind and m["weather"] == "snow")
		and not level.memory.any(func(m): return m["item"]["kind"] == kind and m["weather"] != "snow"),
		"a %s shown on a snowy doll: the robot now thinks it's for snow" % kind)
	check(level.taught_since_run > 0, "something new was shown since the test")
	var runs_before: int = level.runs.size()
	check(await wait_until(func(): return level.phase == PlayTesting.Phase.RUN or level.runs.size() > runs_before, 600),
		"left alone, the robot pulls the lever itself")
	await wait_until(func(): return level.phase != PlayTesting.Phase.RUN, 3000)

	# Five wishes in a row, the room growing each time.
	var places := [level.place]
	var looks := [level.look]
	var dayss := [level.days.duplicate()]
	var stars := [level.star]
	for w in 5:
		var grew := await play_wish()
		check(grew, "wish %d (%s, %s) came true: all five test dolls dressed right" % [w + 1, places[-1], stars[-1]])
		if not grew:
			break
		places.append(level.place)
		looks.append(level.look)
		dayss.append(level.days.duplicate())
		stars.append(level.star)
		check(level.best == 0 and level.runs.is_empty() and level.play == "play" and not level.needs().is_empty(),
			"a new trip to the %s: new days, no dots, a robot with new gaps" % level.place)
		if w == 0:
			check(level.toys.has("mirror") and not level.toys.has("chest"), "after the first wish: the mirror")
		if w == 1:
			check(level.toys.has("chest"), "after the second wish: the dress-up chest")
		check(level._tutorial_move().is_empty(), "right after a wish the hand waits")
	check(places.slice(0, 4) == ["park", "beach", "mountain", "town"], "each wish a new place: %s" % [places])
	check(looks[0] != looks[1] and looks[1] != looks[2] and looks[2] != looks[3], "the room changes look as it grows: %s" % [looks])
	var differ := true
	for i in range(1, dayss.size()):
		differ = differ and dayss[i] != dayss[i - 1]
	check(differ, "the test days change every wish")
	for i in dayss.size():
		var ws: Array = PlayTesting.PLACE_WEATHERS[places[i]]
		differ = differ and dayss[i].all(func(d): return d in ws)
	check(differ, "every day suits its place (no snow at the beach)")
	check(toys_clear(), "the toys stand clear of the doll, the shelf, the levers and the windows")

	# The hint: after the guided round, only after 20 s with no progress.
	check(level._tutorial_move().is_empty() or level.time - level.goal_at >= PlayTesting.PLAY_HINT_AFTER, "no hint while kids are busy")
	level.goal_at = level.time - PlayTesting.PLAY_HINT_AFTER - 1.0
	check(not level._tutorial_move().is_empty(), "after 20 s with no progress, the hand hints")

	# The mirror: tap, the doll spins in it and shows how it would feel outside.
	var mp: Vector2 = level.toys["mirror"]["pos"]
	level.worns[0] = {}
	tap(5, mp)
	await frames(2)
	check(level.toys["mirror"]["t"] < PlayTesting.TWIRL_SECONDS and level.toys["mirror"]["feel"] != "",
		"the mirror: the doll spins, and with nothing on it would feel %s" % level.toys["mirror"]["feel"])
	var dw: String = level.doll_weathers[0]
	var outfit := {}
	for k in Clothes.KINDS:
		if Clothes.KINDS[k]["weather"] == dw:
			outfit[Clothes.KINDS[k]["slot"]] = Clothes.plain(k)
	level.worns[0] = outfit
	await frames(30)
	tap(5, mp)
	await frames(2)
	check(level.toys["mirror"]["feel"] == "", "dressed right for %s: the mirror sparkles" % dw)

	# The chest: tap, a surprise piece hops out onto the table, for anyone to put on.
	var n: int = level.resting.size()
	tap(6, level.toys["chest"]["pos"])
	await frames(20)
	check(level.resting.size() == mini(n + 1, level.RESTING_MAX) and level.resting[-1].state == "rest",
		"the chest: a surprise piece hops out onto the table")
	var surprise = level.resting[-1]
	var sk: String = surprise.item["kind"]
	await put_on(surprise, Clothes.weather_of(surprise.item))
	check(level.memory.any(func(m): return m["item"]["kind"] == sk), "a chest piece put on the doll is an example too")

	# An idle table: a fresh room.
	level.restart()
	await frames(10)
	check(level.grow == 0 and level.toys.is_empty() and level.place == "park" and level.runs.is_empty() and level.resting.is_empty(),
		"restart: a fresh room")
	level.queue_free()
	await frames(5)

	# 2 to 4 players: a doll at every seat, the toys clear of them, and the wishes still come true.
	for players in [2, 3, 4]:
		Players.setup(players, PI / 2.0)
		level = PlayTesting.new()
		root.add_child(level)
		await frames(10)
		var ok := true
		for w in 2:
			ok = ok and await play_wish()
		check(ok and level.doll_count() == players, "%d players: two wishes came true" % players)
		check(level.toys.size() == 2 and toys_clear(), "%d players: both toys stand clear of every corner" % players)
		level.queue_free()
		await frames(5)
	print("play testing checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
