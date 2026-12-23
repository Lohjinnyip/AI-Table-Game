extends SceneTree
## Check: game 15, "Free play" as a sandbox (move things, the robot's live loops, teaching reactions), with
## simulated touches. Run from the game folder:
##   godot --headless --path . --script res://tests/check_free.gd
## Exits with code 1 if a check fails. Seeded, so a failure can be run again the same way.

const Free := preload("res://scripts/game_free.gd")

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


func wait_until(cond: Callable, max_frames := 2000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## Carries from `from` to `to` with finger 1 and lets go.
func carry(from: Vector2, to: Vector2) -> void:
	touch(1, from, true)
	await frames(2)
	drag(1, from.lerp(to, 0.5))
	await frames(2)
	drag(1, to)
	await frames(2)
	touch(1, to, false)
	await frames(3)


func move(c: Card, to: Vector2) -> void:
	await wait_until(func(): return c.position.distance_to(c.target_pos) < 6.0, 300)
	await carry(c.position, to)
	await wait_until(func(): return c.position.distance_to(c.target_pos) < 3.0, 300)


func in_one_group(a: Card, b: Card) -> bool:
	for g in level.live_groups():
		if a in g and b in g:
			return true
	return false


func set_of(c: Card) -> String:
	return Things.KINDS[c.item["kind"]]["set"]


func _initialize() -> void:
	seed(15)
	Engine.time_scale = 4.0
	level = Free.new()
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(30)
	var C: Vector2 = BeltLevel.CENTRE

	# The floor: sixteen things from four games, two kinds each, two of each kind, apart and clear of the stones.
	var kinds := {}
	var sets := {}
	for c in level.things:
		kinds[c.item["kind"]] = kinds.get(c.item["kind"], 0) + 1
		sets[set_of(c)] = true
	check(level.things.size() == 16 and sets.size() == 4 and kinds.size() == 8 and kinds.values().all(func(n): return n == 2),
		"sixteen things: four games, two kinds each, two of each")
	var apart := true
	for c in level.things:
		var r: float = c.target_pos.distance_to(C)
		apart = apart and r >= level.FIELD_IN - 1.0 and r <= level.FIELD_OUT + 1.0
		for d in level.things:
			if c != d and c.target_pos.distance_to(d.target_pos) < level.THING_GAP - 1.0:
				apart = false
	var far: float = level.FIELD_OUT + Card.SIZE * level.THING_SCALE / 2.0
	var near: float = level.FIELD_IN - Card.SIZE * level.THING_SCALE / 2.0
	check(apart and far < HomeButton.SPOT_R - HomeButton.R and near > level.STONE_R + level.STONE_SIZE,
		"things lie apart, clear of the house buttons and the stones")

	# Live loops: two of a kind put together get a loop; pulled apart, it goes.
	var a: Card = level.things[0]
	var twin: Card = level.things.filter(func(c): return c != a and c.item["kind"] == a.item["kind"])[0]
	var spot: Vector2 = C + Vector2(0, -320)
	for c in level.things:   # clear the spot first
		if c != a and c != twin and c.target_pos.distance_to(spot) < 260.0:
			await move(c, C + (c.target_pos - C).rotated(PI))
	await move(a, spot + Vector2(-50, 0))
	await move(twin, spot + Vector2(50, 0))
	check(await wait_until(func(): return in_one_group(a, twin), 120), "two alike things put together: the robot loops them")
	check(await wait_until(func(): return level.loops_shown.values().any(func(l): return l["alpha"] > 0.9), 200),
		"the loop shows (eases in)")
	await move(twin, C + Vector2(0, 320))
	check(await wait_until(func(): return not in_one_group(a, twin), 120), "pulled apart: no loop")
	check(await wait_until(func(): return level.loops_shown.values().all(func(l): return not l["alive"]) \
		or not level.live_groups().any(func(g): return a in g), 200), "its loop fades away")
	# Together but not alike (another game's thing): no loop.
	var other: Card = level.things.filter(func(c): return set_of(c) != set_of(a))[0]
	await move(other, spot + Vector2(50, 0))
	await frames(40)
	check(not in_one_group(a, other) and Free.unlike(a.item, other.item) >= level.ALIKE,
		"together but not alike (another game): no loop")

	# Teaching a reaction: drag the dance stone onto a thing.
	var dance_stone: int = level.REACTIONS.find("dance")
	var before_stones: int = level.get_children().filter(func(n): return n is Card).size()
	await carry(level.stone_pos(dance_stone), a.position)
	check(a.reaction == "dance" and a.taught, "the dance stone dropped on a thing: it dances")
	check(level.guess_for(twin) == "dance", "the robot guesses: the thing just like it dances too")
	var unlike_ones: Array = level.things.filter(func(c): return not c.taught and Free.unlike(c.item, a.item) >= level.SPREAD_MAX)
	check(not unlike_ones.is_empty() and unlike_ones.all(func(c): return level.guess_for(c) == ""),
		"things that look like nothing taught get no reaction")
	check(twin.reaction == "" and await wait_until(func(): return twin.reaction == "dance", 200),
		"the guesses come one by one, not all at once")
	check(await wait_until(func(): return level.get_children().filter(func(n): return n is Card).size() == before_stones, 120),
		"the carried stone goes; the stones round the robot stay")
	# Teach the twin something else: the robot changes its mind about the rest.
	await carry(level.stone_pos(level.REACTIONS.find("nap")), twin.position)
	check(twin.reaction == "nap" and twin.taught and a.reaction == "dance", "teach the twin to nap: it naps, the first still dances")
	# A stone dropped on the empty floor does nothing.
	var reactions_before: Array = level.things.map(func(c): return level.guess_for(c))
	await carry(level.stone_pos(level.REACTIONS.find("spin")), C + Vector2(0, 200).rotated(2.0))
	await frames(5)
	check(level.things.map(func(c): return level.guess_for(c)) == reactions_before, "a stone dropped on nothing changes nothing")

	# Calm motion: dancing sways a little, slowly; nothing jumps.
	await wait_until(func(): return not a.is_squishing(), 100)
	var lo := INF
	var hi := -INF
	var fastest := 0.0
	var last: float = a.rotation
	var base: float = level.facing(a.target_pos)
	for f in 120:
		await process_frame
		var d := wrapf(a.rotation - base, -PI, PI)
		lo = minf(lo, d)
		hi = maxf(hi, d)
		fastest = maxf(fastest, absf(wrapf(a.rotation - last, -PI, PI)))
		last = a.rotation
	check(hi - lo > 0.1 and hi - lo < 0.45, "dancing sways a little (%.2f rad)" % (hi - lo))
	check(fastest < 0.1, "and slowly (at most %.3f rad a frame at 4x speed)" % fastest)

	# A sandbox: nothing to finish.
	await frames(300)
	check(level.stage == "play" and not finished[0], "nothing to finish: it keeps playing")

	# Every run puts other things out.
	var first_sets: Array = level.sets.duplicate()
	var differs := false
	for i in 4:
		level.restart()
		await frames(3)
		if level.sets != first_sets:
			differs = true
	check(differs, "a replay puts out other things")
	check(level.things.all(func(c): return c.reaction == "") and not level.played, "restart: a fresh floor")
	print("game 15 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
