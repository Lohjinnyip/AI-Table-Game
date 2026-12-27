extends SceneTree
## Check: game 10, "Spot the mistakes", with new random levels (fixed = false, as in play). Makes RUNS levels of
## each number, checks each one keeps its level's rules and can be finished with taps, then plays one whole random
## game through to the end. Run from the game folder:
##   godot --headless --path . --script res://tests/check_mistakes_random.gd
## Exits with code 1 if a check fails.

const RUNS := 50

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func tap(pos: Vector2) -> void:
	for pressed in [true, false]:
		var e := InputEventScreenTouch.new()
		e.index = 1
		e.position = pos
		e.pressed = pressed
		level._input(e)
	await frames(2)


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait_until(cond: Callable, max_frames := 6000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


func wrong_pets() -> Array:
	var out := []
	for i in level.parade.size():
		if level.tags[i] != level.parade[i]:
			out.append(i)
	return out


func start(n: int) -> void:
	level.level_no = n
	level._start_level(n)
	await frames(1)


## The pets on show: SHOW different pets from the pets set, clues apart, and the parade only uses them.
func show_ok() -> bool:
	var pets: Array = level.PETS
	if pets.size() != level.SHOW:
		return false
	for i in pets.size():
		if not pets[i] in Things.SETS["pets"]:
			return false
		for j in pets.size():
			if i != j and level.distance(pets[i], pets[j]) < level.APART:
				return false
	return level.parade.size() == 8 and level.parade.all(func(k): return k in pets)


## Taps the pet, then the picture of what it really is (level 3).
func teach(i: int) -> void:
	await tap(level.pet_pos(i))
	await tap(level.pick_pos(level.PETS.find(level.parade[i])))


## Plays the open level to all-right with taps, the way a kid would. True if it ends with every tag right.
func solve(n: int) -> bool:
	match n:
		1:
			for i in wrong_pets():
				await tap(level.tag_pos(i))
			return level.found == level.to_find and wrong_pets().is_empty()
		2:
			var w: Array = wrong_pets()
			await tap(level.pet_pos(w[0]))
			var m: int = level.used[w[0]]
			for k in level.PETS.size():
				if level.memory[m][1] == level.memory[m][0]:
					break
				await tap(level.mem_tag_pos(m))
			return wrong_pets().is_empty()
		_:
			for guard in 8:
				var ask: int = level.tags.find("?")
				if ask < 0:
					break
				await teach(ask)
			return wrong_pets().is_empty() and not ("?" in level.tags)


func _initialize() -> void:
	level = load("res://scripts/game_mistakes.gd").new()
	root.add_child(level)
	await frames(5)
	check(not level.fixed, "random levels are the default")

	var shows := {}
	var seen := {}
	for n in [1, 2, 3]:
		var ok_show := true
		var ok_rule := true
		var ok_solve := true
		for r in RUNS:
			await start(n)
			ok_show = ok_show and show_ok()
			var key: String = ",".join(level.PETS.duplicate().map(func(k): return k))
			shows[key] = true
			for k in level.PETS:
				seen[k] = true
			var w: Array = wrong_pets()
			match n:
				1:
					# 3 wrong tags, each an obvious mistake (a pet that looks nothing alike).
					ok_rule = ok_rule and w.size() == 3 and level.to_find == 3 \
						and w.all(func(i): return level.distance(level.parade[i], level.tags[i]) >= level.FAR)
				2:
					# Every wrong tag is the same look-alike mix-up: the closest pair on show, from one photo.
					var a: String = level.parade[w[0]] if not w.is_empty() else ""
					var b: String = level.tags[w[0]] if not w.is_empty() else ""
					var closest := INF
					for x in level.PETS:
						for y in level.PETS:
							if x != y:
								closest = minf(closest, level.distance(x, y))
					ok_rule = ok_rule and w.size() == 3 and level.distance(a, b) <= level.ALIKE \
						and is_equal_approx(level.distance(a, b), closest) \
						and w.all(func(i): return level.parade[i] == a and level.tags[i] == b and level.used[i] == level.used[w[0]])
				3:
					# It asks about some pets and is never sure and wrong; the pets it asks about are far from every
					# other pet on show, so teaching one never makes a sure wrong guess about another.
					var far_apart := true
					for i in w:
						for k in level.PETS:
							if k != level.parade[i] and level.distance(level.parade[i], k) <= level.UNSURE:
								far_apart = false
					ok_rule = ok_rule and level.tags.count("?") >= 2 and level.memory.size() in [2, 3] \
						and w.all(func(i): return level.tags[i] == "?") and far_apart
			var solved: bool = await solve(n)
			if not solved and ok_solve:
				print("      not solved: level %d, pets %s, parade %s, tags %s" % [n, level.PETS, level.parade, level.tags])
			ok_solve = ok_solve and solved
		check(ok_show, "level %d: %d runs, each with 6 different pets on show, clues apart" % [n, RUNS])
		check(ok_rule, "level %d: every run keeps the level's rules" % n)
		check(ok_solve, "level %d: every run can be finished with taps" % n)
	check(shows.size() >= 40, "the pets on show change from run to run (%d different shows in %d levels)" % [shows.size(), RUNS * 3])
	check(seen.size() == 12, "all 12 pets turn up (%d)" % seen.size())

	# One whole random game, played to the end.
	Engine.time_scale = 4.0
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	level.restart()
	await frames(3)
	for n in [1, 2, 3]:
		check(await wait_until(func(): return level.level_no == n and level.stage == "play"), "whole game: level %d starts" % n)
		check(await solve(n), "whole game: level %d all right" % n)
		check(await wait_until(func(): return level.stage == ("done" if n == 3 else "level_done")), "whole game: level %d won" % n)
	check(await wait_until(func(): return level.top and level.stage == "play", 8000) and not finished[0],
		"whole game: then the top stage (stage 4), never finished")
	check(level.memory.size() <= 2, "the top stage: the robot knows only %d pets" % level.memory.size())
	check(await solve(3), "whole game: the top stage all right")
	check(await wait_until(func(): return level.stage == "done"), "whole game: the top stage won")
	check(await wait_until(func(): return level.top and level.stage == "play"), "whole game: the top stage again")
	print("game 10 random checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
