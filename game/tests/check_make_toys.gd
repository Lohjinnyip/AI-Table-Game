extends SceneTree
## Check: game 13's toy play (docs/TOY-PLAY-IDEAS.md): new critters come in eggs that kids crack open with three taps
## (or that open by themselves), a wish comes true when its egg opens, the level waits for the eggs, a quick tap on a
## critter makes it hop (a toy poke, shared by every game), and opened hatchlings potter about their nests. Run from the game folder:
##   godot --headless --path . --script res://tests/check_make_toys.gd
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


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait_until(cond: Callable, max_frames := 3000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


func carry(c: Card, to: Vector2) -> void:
	await wait_until(func(): return c.position.distance_to(c.target_pos) < 8.0 and level._grabbable().has(c), 600)
	touch(1, c.position, true)
	drag(1, c.position.lerp(to, 0.5))
	await frames(2)
	drag(1, to)
	await frames(2)
	touch(1, to, false)
	await frames(2)


func feed(a: Card, b: Card) -> void:
	var before: int = level.hatches
	await carry(a, level.plate_pos(0))
	await carry(b, level.plate_pos(1))
	await wait_until(func(): return level.hatches > before or level.stage != "play", 600)


func find(look: Array) -> Card:
	for c in level.shelf + level.hatched:
		if c != null and is_instance_valid(c) and level.looks(c.item) == look:
			return c
	return null


func tap(p: Vector2) -> void:
	touch(2, p, true)
	await frames(1)
	touch(2, p, false)
	await frames(1)


## Waits for the fed critters to be back on the shelf (on the way, one may pass over a nest and catch a tap).
func settle() -> void:
	await wait_until(func(): return level.shelf.all(func(c): return c.position.distance_to(c.target_pos) < 4.0), 600)


func new_eggs() -> Array:
	var out := []
	for j in level.EGG_ANGLES.size():
		if level.sealed[j]:
			out.append(j)
	return out


func _initialize() -> void:
	Engine.time_scale = 4.0
	level = load("res://scripts/game_make.gd").new()
	level.fixed = true
	root.add_child(level)
	await frames(30)
	await wait_until(func(): return level.demo == "", 3000)   # the "How to play" demo plays first

	# Jelly poke: picked up and let go at once, where it was.
	var a: Card = find(["blob", "pink", "none"])
	var home: Vector2 = level.shelf_pos(level.shelf.find(a))
	await wait_until(func(): return a.position.distance_to(a.target_pos) < 2.0, 600)
	touch(1, a.position, true)
	await frames(1)
	touch(1, a.position, false)
	await frames(1)
	check(a.target_pos == home and not a in level.on_plate and not a in level.resting and a.is_squishing()
		and a._toy_streak == 1, "a quick tap on a critter: it hops (a toy poke) and stays home")

	# Hatching: the new critters come in sealed eggs, hidden and out of reach.
	await feed(a, find(["spiky", "blue", "none"]))
	var eggs := new_eggs()
	var hidden := true
	for j in eggs:
		hidden = hidden and not level.hatched[j].visible and not level._grabbable().has(level.hatched[j])
	check(level.hatches == 1 and eggs.size() == 2 and hidden, "the robot's two new critters come in new eggs, still closed")

	# Press, press, press.
	await settle()
	var j0: int = eggs[0]
	await tap(level.egg_pos(j0))
	await tap(level.egg_pos(j0))
	check(level.sealed[j0] and level.egg_taps[j0] == 2, "two taps crack the egg but it stays closed")
	await tap(level.egg_pos(j0))
	check(not level.sealed[j0] and level.hatched[j0].visible and level._grabbable().has(level.hatched[j0]),
		"the third tap pops it open: the critter is out, and kids can pick it up")
	check(level.stage == "play" and level.level_no == 1, "one hatching isn't a level yet")

	# The other egg opens by itself.
	var j1: int = eggs[1]
	check(await wait_until(func(): return not level.sealed[j1], 900), "an egg nobody taps opens by itself")

	# Hatchlings potter about their nests.
	var moved := false
	var near := true
	for k in 200:
		await process_frame
		for j in [j0, j1]:
			var c: Card = level.hatched[j]
			var d: float = c.target_pos.distance_to(level.egg_pos(j))
			moved = moved or d > 1.0
			near = near and d <= level.HOP_R + 1.0
	check(moved and near, "opened hatchlings hop about, never far from their nests")

	# The second hatching wins level 1, but only once its eggs are open.
	await feed(find(["fluff", "yellow", "none"]), find(["wiggle", "purple", "none"]))
	check(level.hatches == 2 and level.stage == "play" and not new_eggs().is_empty(),
		"the second hatching: the level waits while its eggs are closed")
	await settle()
	for j in new_eggs():
		for t in 3:
			await tap(level.egg_pos(j))
	check(await wait_until(func(): return level.level_no == 2 and level.stage == "play", 900),
		"every egg open: on to level 2")

	# A wish comes true when its egg opens.
	await wait_until(func(): return level.demo == "", 3000)
	var pair: Array = level._helpful_pair()
	await feed(pair[0], pair[1])
	var hit := -1
	for j in new_eggs():
		if level.egg_hit[j]:
			hit = j
	check(hit >= 0 and level.granted == 1 and level.hatched[hit].glow == 0.0, "the wished-for critter waits in its egg")
	await settle()
	for t in 3:
		await tap(level.egg_pos(hit))
	check(level.hatched[hit].visible and level.hatched[hit].glow > 0.0 and level.wish_wobble > 0.0,
		"cracked open, it glows and the wish comes true")

	print("game 13 toy checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
