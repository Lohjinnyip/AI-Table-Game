extends SceneTree
## Check: game 8, "Yes or no?", with new animals every run. 50 random picks per level must be sortable by the game's
## own routing, differ from run to run, and grow from 2 to 3 to 4 animals; then one random game is played through
## with simulated touches. Run from the game folder:
##   godot --headless --path . --script res://tests/check_questions_random.gd
## Exits with code 1 if a check fails.

const Q := preload("res://scripts/game_questions.gd")
const RUNS := 50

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


func move(p: Node2D, to: Vector2) -> void:
	await wait_until(func(): return p in level._grabbable(), 1200)
	await frames(10)
	touch(1, p.position, true)
	drag(1, p.position.lerp(to, 0.5))
	drag(1, to)
	touch(1, to, false)
	await frames(3)


func stone(q: String) -> Node2D:
	for s in level.stones:
		if s.kind == q and s.slot == -1:
			return s
	return null


func example(kind: String) -> Node2D:
	for c in level.examples:
		if c.item["kind"] == kind:
			return c
	return null


## Every animal that swims ends in the pool that wants it.
func all_route_right() -> bool:
	for k in level.swim_order:
		if level.pools[level.route(k)[1]][1] != k:
			return false
	return true


## The questions the kids would use on levels 1 and 2: [root question, second fork's question or ""].
func kid_questions() -> Array:
	var p: Array = level.pools.map(func(x): return x[1])
	if level.level_no == 1:
		return [Q.splitter([p[0]], [p[1]]), ""]
	return [Q.splitter([p[0]], [p[1], p[2]]), Q.splitter([p[1]], [p[2]])]


## A way of placing the four animals that the robot can sort.
func working_way(kinds: Array) -> Array:
	for a in 4:
		for b in 4:
			for c in 4:
				for d in 4:
					var w := [kinds[a], kinds[b], kinds[c], kinds[d]]
					if a != b and a != c and a != d and b != c and b != d and c != d and Q.robot_can_sort(w):
						return w
	return []


func _initialize() -> void:
	Engine.time_scale = 4.0
	level = Q.new()
	root.add_child(level)
	await frames(5)

	var clear: Array = Q.clear_kinds()
	check(clear.size() >= 10 and not clear.has("jellyfish"), "%d sea animals have clear answers (jellyfish does not)" % clear.size())

	for n in [1, 2, 3]:
		var seen := {}
		var sortable := true
		var sizes_ok := true
		var clear_only := true
		var swim_ok := true
		for r in RUNS:
			level.level_no = n
			level._start_level(n)
			var kinds: Array = level.example_kinds.duplicate()
			sizes_ok = sizes_ok and kinds.size() == n + 1
			for k in kinds:
				clear_only = clear_only and clear.has(k)
			swim_ok = swim_ok and level.swim_order.size() == 2 * kinds.size()
			var key := kinds.duplicate()
			key.sort()
			seen[",".join(key)] = true
			if n < 3:
				var qs := kid_questions()
				if qs[0] == "" or (n == 2 and qs[1] == ""):
					sortable = false
					continue
				level._put(level._stone(qs[0]), "root")
				if n == 2:
					level._put(level._stone(qs[1]), "b")
				sortable = sortable and all_route_right()
			else:
				var way := working_way(kinds)
				var ways: int = Q.ways_that_work(kinds)
				if way.is_empty() or ways >= 24:
					sortable = false
					continue
				for i in 4:
					level.pools[i][1] = way[i]
				level._robot_chooses()
				sortable = sortable and all_route_right()
		check(sizes_ok and swim_ok, "level %d: %d animals each run, each swims twice" % [n, n + 1])
		check(clear_only, "level %d: only animals with clear answers" % n)
		check(sortable, "level %d: all %d random picks can be sorted%s" % [n, RUNS,
			" (and some ways of placing them don't work)" if n == 3 else ""])
		check(seen.size() >= 8, "level %d: different animals from run to run (%d different picks in %d runs)" % [n, seen.size(), RUNS])

	# One whole random game, played with touches.
	level.restart()
	await frames(5)
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	for n in [1, 2]:
		check(await wait_until(func(): return level.level_no == n and level.stage == "play"), "level %d starts (%s)" % [n, ", ".join(level.example_kinds)])
		var qs := kid_questions()
		await move(stone(qs[0]), level.stone_pos("root"))
		if n == 2:
			await move(stone(qs[1]), level.stone_pos("b"))
		check(await wait_until(func(): return level.stage == "level_done"), "level %d: \"%s\" sorts every animal" % [n, " then ".join(qs.filter(func(q): return q != ""))])
	check(await wait_until(func(): return level.level_no == 3 and level.stage == "play"), "level 3 starts (%s)" % ", ".join(level.example_kinds))
	var way := working_way(level.example_kinds)
	for i in 4:
		await move(example(way[i]), level.pools[i][0])
	check(level.pools_chosen(), "kids put the four animals in the pools")
	check(await wait_until(func(): return level.stage == "done"), "the robot's questions sort every animal: game done")
	check(await wait_until(func(): return level.top and level.stage == "play", 8000) and not finished[0],
		"then the top stage (stage 4), never finished")
	var hard_ways: int = level.ways_that_work(level.example_kinds)
	check(hard_ways > 0 and hard_ways <= level.HARD_WAYS and level.swim_order.size() == 12,
		"the top stage: animals the robot can sort only %d ways, each swimming three times" % hard_ways)

	print("game 8 random checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
