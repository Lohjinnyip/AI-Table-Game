extends SceneTree
## Check: world 8 as a play space (scripts/play_questions.gd). Animals flow from the cave, wait at an empty fork, kids
## lift them into pools (examples), the robot finds the questions itself and puts its stones out, a wrong one learns,
## a wrong kid's stone gives way, each wish comes true and the pool grows (more forks, new looks, the bubble clam, the
## boat, the lighthouse); wishes vary; it never gets stuck, alone or with 2 to 4 players. Run from the game folder:
##   godot --headless --path . --script res://tests/check_play_questions.gd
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


func wait_until(cond: Callable, max_frames := 4000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


func carry(i: int, card, to: Vector2) -> void:
	var from: Vector2 = card.position
	touch(i, from, true)
	drag(i, from.lerp(to, 0.5))
	drag(i, to)
	await frames(3)
	touch(i, to, false)
	await frames(10)


func tap(i: int, at: Vector2) -> void:
	touch(i, at, true)
	touch(i, at, false)
	await frames(3)


## What a kid does, one step: a lost animal home; else an animal whose pool the robot hasn't seen yet into its pool.
func kid_step() -> bool:
	if level.play != "play":
		return false
	for a in level.animals:
		if a["state"] == "lost" and not a["c"].tweened and a["c"].position.distance_to(a["rest"]) < 20.0:
			await carry(3, a["c"], level.pools[level.pool_of(a["kind"])][0])
			return true
	for a in level.animals:
		var rp: int = level.pool_of(a["kind"])
		if a["state"] in ["wait", "swim"] and level.residents[rp] == 0 and not a["c"].tweened \
				and a["c"].position.distance_to(level.cave) > 40.0:
			await carry(3, a["c"], level.pools[rp][0])
			return true
	return false


## Plays until the wish comes true and the pool has grown. Returns whether it grew.
func play_wish() -> bool:
	var was: int = level.grow
	for guard in 3000:
		if level.grow > was:
			return true
		if not await kid_step():
			await frames(8)
	return level.grow > was


func _initialize() -> void:
	Engine.time_scale = 8.0
	seed(11)
	Players.setup(1, PI / 2.0)
	var scr = load("res://scripts/play_questions.gd")
	if scr == null or not scr.can_instantiate():
		print("FAIL  the play script loads")
		quit(1)
		return
	level = scr.new()
	root.add_child(level)
	await frames(5)
	check(level.grow == 0 and level.forks.size() == 1 and level.pools.size() == 2 and level.toys.is_empty(),
		"it opens with one fork, two pools, no toys yet")
	check(level.stones.size() == 3 and level.forks["root"]["stone"] == null, "three question stones in the tray, the fork empty")
	check(await wait_until(func(): return level.animals.size() >= 2), "animals swim out of the cave from the start")
	check(await wait_until(func(): return level.animals.any(func(a): return a["state"] == "wait")), "with no stone, they wait at the fork")
	# The hand: the robot's lines first, then lifting a waiting animal into its pool.
	await wait_until(func(): return not level.talk.reading(), 6000)
	var hand: Dictionary = level._tutorial_move()
	var hand_ok: bool = hand.has("card") and level._info(hand["card"]) != null
	if hand_ok:
		var rp: int = level.pool_of(level._info(hand["card"])["kind"])
		hand_ok = (hand["to"] as Vector2).distance_to(level.pools[rp][0]) < 1.0
	check(hand_ok, "the hint hand shows lifting a waiting animal into its pool")
	# A wrong pool: "?" and out it hops.
	var a0 = null
	for a in level.animals:
		if a["state"] == "wait":
			a0 = a
			break
	var wrong_p: int = 1 - level.pool_of(a0["kind"])
	await carry(1, a0["c"], level.pools[wrong_p][0])
	check(a0["state"] == "lost" and a0["c"].question, "an animal in the wrong pool says \"?\" and hops out")
	check(level.residents[wrong_p] == 0, "it doesn't live there")
	# Carried home: an example. Then one in the other pool, and the robot puts its own stone out.
	await carry(1, a0["c"], level.pools[level.pool_of(a0["kind"])][0])
	check(level.residents[level.pool_of(a0["kind"])] == 1 and level.arrivals.max() == 0, "carried home: it lives there (an example, not a swim home)")
	check(level._tutorial_move().is_empty(), "after a step, the hand waits (HINT_AFTER)")
	level.goal_at = level.time - level.HINT_AFTER - 1.0
	await wait_until(func(): return level.animals.any(func(a): return a["state"] == "wait"), 2000)
	check(not level._tutorial_move().is_empty(), "after a long quiet spell, the hand hints again")
	var other: int = 1 - level.pool_of(a0["kind"])
	check(await wait_until(func():
		for a in level.animals:
			if a["state"] in ["wait", "swim"] and level.pool_of(a["kind"]) == other and a["c"].position.distance_to(level.cave) > 40.0:
				return true
		return false), "an animal for the other pool comes")
	for a in level.animals:
		if a["state"] in ["wait", "swim"] and level.pool_of(a["kind"]) == other and a["c"].position.distance_to(level.cave) > 40.0:
			await carry(1, a["c"], level.pools[other][0])
			break
	check(await wait_until(func(): return level.forks["root"]["stone"] != null and level.by_robot.has(level.forks["root"]["stone"]), 1500),
		"with an example in each pool, the robot finds a question and puts its own stone on the fork")
	var rq: String = level.forks["root"]["stone"].kind
	check(level.answer(level.pools[0][1], rq) and not level.answer(level.pools[1][1], rq), "its question (%s) splits them" % rq)
	check(await wait_until(func(): return level.arrivals.max() >= 1, 3000), "animals now swim home through the fork by themselves")

	# A kid's stone that doesn't fit: two wrong ways and it rolls home; the robot takes the fork back.
	var bad = null
	for s in level.stones:
		if not level.by_robot.has(s) and not (level.answer(level.pools[0][1], s.kind) and not level.answer(level.pools[1][1], s.kind)):
			bad = s
			break
	if bad != null:
		await carry(2, bad, level.stone_pos("root"))
		check(level.forks["root"]["stone"] == bad, "a kid drops a stone on the fork: it takes the robot's place")
		check(await wait_until(func(): return level.forks["root"]["stone"] != bad, 4000), "it sent animals the wrong way: it rolls home")
		check(await wait_until(func(): return level.forks["root"]["stone"] != null, 3000), "and the robot puts its question back")
	# A lost one nobody carries hops home by itself.
	var lost_any := false
	for a in level.animals:
		if a["state"] == "lost":
			lost_any = true
	if lost_any:
		check(await wait_until(func(): return not level.animals.any(func(a): return a["state"] == "lost"), 3000), "a lost animal nobody carries hops home by itself")

	# The wishes: at least 6 in a row, alone.
	var seen := []
	var fork_counts := []
	var first_kinds: Array = level.wish_kinds.duplicate()
	seen.append(first_kinds)
	fork_counts.append(level.forks.size())
	var looks := [level.look]
	for w in 6:
		var grew := await play_wish()
		check(grew, "wish %d (%s, %d forks) came true" % [w + 1, ",".join(seen[-1]), fork_counts[-1]])
		if not grew:
			break
		seen.append(level.wish_kinds.duplicate())
		fork_counts.append(level.forks.size())
		looks.append(level.look)
		check(level.residents.max() == 0 and level.arrivals.max() == 0 and level.forks.values().all(func(f): return f["stone"] == null),
			"the next wish starts with empty pools and forks")
		if w == 0:
			check(level.toys.has("bubbles") and level.forks.size() == 2 and level.pools.size() == 3,
				"after the first wish: two forks, three pools, and the bubble clam")
			var cp: Vector2 = level.toys["bubbles"]["pos"]
			await frames(20)
			var n: int = level.bubble_list.size()
			await tap(5, cp)
			check(level.bubble_list.size() > n, "a tap on the clam: bubbles (%d -> %d)" % [n, level.bubble_list.size()])
			await frames(10)
			# (a bubble with no animal or the robot under it: a finger there picks the animal up first)
			var free_b := func():
				for bb in level.bubble_list:
					var bp: Vector2 = level._bubble_pos(bb)
					if bp.distance_to(level.CENTRE) > 110.0 and level.animals.all(func(a): return a["c"].position.distance_to(bp) > 95.0):
						return bb
				return null
			await wait_until(func(): return free_b.call() != null, 600)
			var b = free_b.call()
			if b != null:
				await tap(5, level._bubble_pos(b))
			check(b != null and not level.bubble_list.has(b), "a tap on a bubble pops it")
		if w == 1:
			check(level.toys.has("boat") and level.boat != null and level.forks.size() == 3 and level.pools.size() == 4,
				"after the second wish: three forks, four pools, and the boat")
			await wait_until(func(): return level.boat.position.distance_to(level.boat.home) < 4.0, 600)
			var to: Vector2 = level.boat.home.lerp(level.CENTRE, 0.35)
			await carry(6, level.boat, to)
			await frames(20)
			check(level.boat.position.distance_to(level.boat.home) > 40.0, "the boat can be dragged about and stays where it's left")
			check(level.boat.toy_poke() == "boat", "a tap on the boat: toot")
		if w == 2:
			check(level.toys.has("lighthouse"), "after the third wish: the lighthouse")
			await tap(5, level.toys["lighthouse"]["pos"])
			check(level.beam_on, "a tap on the lighthouse: its light sweeps round")
			var a1: float = level.beam_a
			await frames(30)
			check(level.beam_a != a1, "the beam turns slowly")
			var lp: Vector2 = level.toys["lighthouse"]["pos"]
			check(level.stones.all(func(s): return s.home.distance_to(lp) > 90.0), "the lighthouse is clear of the stones")
		var clear := true
		for t in level.toys:
			var p: Vector2 = level.toys[t]["pos"]
			for s in level.stones:
				if s.home.distance_to(p) < 70.0:
					clear = false
			for pl in level.pools:
				if pl[0].distance_to(p) < level.POOL_R + 30.0:
					clear = false
		check(clear, "the toys stand clear of the pools and stones (wish %d)" % (w + 2))
	var different := true
	for i in range(1, seen.size()):
		if seen[i] == seen[i - 1]:
			different = false
	check(different, "each wish brings other animals: %s" % [seen])
	var kinds := {}
	for s in seen:
		for k in s:
			kinds[k] = true
	check(kinds.size() >= 6, "many sea animals over the wishes (%d kinds)" % kinds.size())
	check(fork_counts.slice(0, 3) == [1, 2, 3], "the tree grows: %s" % [fork_counts])
	check(looks[0] != looks[1] and looks[1] != looks[2], "the tide changes look: %s" % [looks])

	# Restart: a fresh pool.
	level.restart()
	await frames(10)
	check(level.grow == 0 and level.toys.is_empty() and level.boat == null and level.residents.max() == 0
		and level.forks.size() == 1, "restart: a fresh rock pool")
	level.queue_free()
	await frames(5)

	# 2 to 4 players: the stones dealt to every kid in their own slice, and two wishes each.
	for players in [2, 3, 4]:
		Players.setup(players, PI / 2.0)
		level = load("res://scripts/play_questions.gd").new()
		root.add_child(level)
		await frames(5)
		var seats := {}
		for s in level.stones:
			seats[Players.seat_of(s.home)] = true
		check(seats.size() == mini(players, level.stones.size()), "%d players: every kid has stones in front of them" % players)
		var ok := true
		for w in 2:
			ok = ok and await play_wish()
		check(ok, "%d players: two wishes came true" % players)
		var clear := true
		for t in level.toys:
			for s in level.stones:
				if s.home.distance_to(level.toys[t]["pos"]) < 70.0:
					clear = false
		check(clear, "%d players: the toys stand clear of the kids' stones" % players)
		level.queue_free()
		await frames(5)
	print("play questions checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
