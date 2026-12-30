extends SceneTree
## Check: world 2 as a play space (scripts/level_shop_play.gd). Kids serve customers, the robot learns and serves, each
## wish comes true and the shop grows (a new fruit, a new look, the blender, the tree); the toys work; it never gets
## stuck, alone or with 2 to 4 players. Run from the game folder:
##   godot --headless --path . --script res://tests/check_shop_play.gd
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


## Carries `card` to `to` with finger i (the level isn't turned, so level and screen places are the same).
func carry(i: int, card, to: Vector2) -> void:
	touch(i, card.position, true)
	drag(i, card.position.lerp(to, 0.5))
	drag(i, to)
	await frames(3)
	touch(i, to, false)
	await frames(30)


func card_for(b: int):
	for c in level.belt:
		if c.state == "belt" and not c.tweened and level.wants(c.item, level.customers[b]["want"]):
			return c
	return null


## Kids serve one waiting customer the right fruit, if they can. Returns whether they did.
func serve_one(only_others := false) -> bool:
	for b in level.spot_n:
		if level.is_waiting(b) and not (only_others and level.customers[b]["want"] == "apple"):
			var c = card_for(b)
			if c != null:
				await carry(3, c, level.spot_pos(b))
				return true
	return false


## Plays until the wish comes true and the shop has grown: kids serve until the robot is ready, then only the
## customers it doesn't serve (other fruit). Returns whether it grew.
func play_wish() -> bool:
	var was: int = level.grow
	for guard in 400:
		if level.grow > was:
			return true
		var did := false
		if level.play == "play":
			did = await serve_one(level.ready_to_serve())
		if not did:
			await frames(20)
	return level.grow > was


func _initialize() -> void:
	Engine.time_scale = 8.0
	seed(7)
	Players.setup(1, PI / 2.0)
	level = load("res://scripts/level_shop_play.gd").new()
	root.add_child(level)
	check(await wait_until(func(): return level.is_waiting(0) and level.is_waiting(1)), "two customers walk up and wait")
	check(level.toys.is_empty() and level.grow == 0 and level.fruit in level.FRUITS, "it opens with no toys yet, learning %s" % level.fruit)
	check(level.belt.any(func(c): return c.item["apple"]) and level.belt.any(func(c): return not c.item["apple"]),
		"the shelf has the fruit to learn and others")
	check(level.customers.any(func(cu): return cu["want"] == "apple") and level.customers.any(func(cu): return cu["want"] != "apple"),
		"one customer wants the fruit to learn, the other another fruit")
	var hand: Dictionary = level._tutorial_move()
	check(level._tutorial_on() and hand.has("card"), "the hint hand shows serving the first customer")

	# A wrong fruit: a polite no, back on the shelf, and the robot still learns from it.
	var b0: int = 0 if level.customers[0]["want"] == "apple" else 1
	var wrong = null
	for c in level.belt:
		if c.state == "belt" and not level.wants(c.item, "apple"):
			wrong = c
			break
	await carry(1, wrong, level.spot_pos(b0))
	check(wrong in level.belt and level.learner.examples.size() == 1, "a wrong fruit: \"no thanks\", back on the shelf, and the robot saw it")

	# The wishes: every fruit once, the shop growing each time.
	var fruits := [level.fruit]
	var looks := [level.look]
	for w in 5:
		var right_before: int = level.wish
		var grew := await play_wish()
		check(grew, "wish %d (%s) came true: the robot served %d right by itself" % [w + 1, fruits[-1], level.WISH_RIGHT])
		if not grew:
			break
		fruits.append(level.fruit)
		looks.append(level.look)
		check(level.learner.examples.is_empty() and level.wish == 0 and level.play == "play", "the robot starts on %s with an empty memory" % level.fruit)
		if w == 0:
			check(level.toys.has("blender") and not level.toys.has("tree"), "after the first wish: the blender")
			var bp: Vector2 = level.toys["blender"]["pos"]
			check(level.crate_angles.all(func(a): return (level.CENTRE + Vector2.from_angle(a) * level.CRATE_R).distance_to(bp) > 150.0),
				"no crate under the blender")
			check(range(level.spot_n).all(func(b): return level.spot_pos(b).distance_to(bp) > 180.0), "the blender is clear of the customers")
		if w == 1:
			check(level.toys.has("tree"), "after the second wish: the tree")
		if level.fruit != "apple":
			var plain := []
			for lk in level.LOOKS[level.fruit]:
				plain.append(lk[0])
			await frames(5)
			var dealt: Array = level.belt.filter(func(c): return c.item["apple"])
			check(not dealt.is_empty() and dealt.all(func(c): return c.item["kind"] == level.fruit and c.item["plain_colour"] in plain),
				"%s comes in its own looks (%d on the shelf)" % [level.fruit, dealt.size()])
	var five := fruits.slice(0, 5)
	five.sort()
	check(five == ["apple", "banana", "grapes", "orange", "pear"], "each wish a new fruit: %s" % [fruits])
	check(looks[0] != looks[1] and looks[1] != looks[2], "the shop changes look as it grows: %s" % [looks])

	# The blender: a fruit in, juice out; juice to a customer makes them happy; juice to the robot, it drinks it.
	var bp: Vector2 = level.toys["blender"]["pos"]
	var f = null
	for c in level.belt:
		if c.state == "belt":
			f = c
			break
	await carry(2, f, bp)
	check(not is_instance_valid(f) or not level.belt.has(f), "a fruit dropped on the blender goes in")
	check(await wait_until(func(): return level.juices.size() == 1, 600), "out comes a glass of juice")
	await frames(30)
	var j = level.juices[0]
	check(await wait_until(func(): return range(level.spot_n).any(func(b): return level.is_waiting(b)), 1200), "a customer waits")
	var bj := -1
	for b in level.spot_n:
		if level.is_waiting(b):
			bj = b
			break
	await carry(4, j, level.spot_pos(bj))
	check(level.juices.is_empty() and level.customers[bj]["state"] in ["happy", "leave"], "juice for a customer: hearts")
	for c in level.belt:
		if c.state == "belt":
			f = c
			break
	await carry(2, f, bp)
	await wait_until(func(): return level.juices.size() == 1, 600)
	await frames(30)
	await carry(4, level.juices[0], level.CENTRE + Vector2(10, 0))
	check(level.juices.is_empty(), "juice for the robot: it drinks it")
	for c in level.belt:
		if c.state == "belt":
			f = c
			break
	await carry(2, f, bp)
	await wait_until(func(): return level.juices.size() == 1, 600)
	await frames(30)
	j = level.juices[0]
	await carry(4, j, level.CENTRE + Vector2(-170, -170))
	check(j in level.juices and j.state == "juice", "juice let go on the floor stays there, to pick up again")

	# The tree: a tap, a fruit drops onto the shelf.
	var n: int = level.belt.size()
	var tp: Vector2 = level.toys["tree"]["pos"]
	touch(5, tp, true)
	touch(5, tp, false)
	await frames(3)
	check(level.belt.size() == n + 1 or n >= level.BELT_MAX, "a tap on the tree drops a fruit onto the shelf (%d -> %d)" % [n, level.belt.size()])

	# An idle table: a fresh shop.
	level.restart()
	await frames(10)
	check(level.grow == 0 and level.toys.is_empty() and level.juices.is_empty() and level.learner.examples.is_empty(), "restart: a fresh shop")
	level.queue_free()
	await frames(5)

	# 2 to 4 players: customers at every seat, the toys clear of them, and the wishes still come true.
	for players in [2, 3, 4]:
		Players.setup(players, PI / 2.0)
		level = load("res://scripts/level_shop_play.gd").new()
		root.add_child(level)
		await wait_until(func(): return range(level.spot_n).all(func(b): return level.is_waiting(b)))
		var ok := true
		for w in 2:
			ok = ok and await play_wish()
		check(ok and level.spot_n == players, "%d players: two wishes came true" % players)
		var clear := true
		for t in level.toys.values():
			for b in level.spot_n:
				if level.spot_pos(b).distance_to(t["pos"]) < 150.0:
					clear = false
		check(clear and level.toys.size() == 2, "%d players: both toys stand clear of the customers" % players)
		level.queue_free()
		await frames(5)
	print("shop play checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
