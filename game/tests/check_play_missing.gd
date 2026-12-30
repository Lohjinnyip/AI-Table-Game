extends SceneTree
## Check: world 4 as a play space (scripts/play_missing.gd). The robot leaves the look it never saw dry, kids show it
## one (or water it while it watches), it waters that look by itself and each wish comes true; the garden grows (a
## sprinkler and a bed, flowers, a scarecrow and a bed); what's missing varies (colour, size, shape); the first-step
## hint; restart; it never gets stuck, alone or with 2 to 4 players. Run from the game folder:
##   godot --headless --path . --script res://tests/check_play_missing.gd
## Exits with code 1 if a check fails.

var failed := 0
var level: Node2D
var spot_turn := 0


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


func tap(i: int, pos: Vector2) -> void:
	touch(i, pos, true)
	touch(i, pos, false)
	await frames(2)


## Carries `card` to `to` with finger i (the level isn't turned, so level and screen places are the same).
func carry(i: int, card, to: Vector2) -> void:
	touch(i, card.position, true)
	drag(i, card.position.lerp(to, 0.5))
	drag(i, to)
	await frames(3)
	touch(i, to, false)
	await frames(20)


func loose_with(spec: String):
	for c in level.cards:
		if is_instance_valid(c) and c.state == "loose" and not c.tweened and c.item["spec"] == spec:
			return c
	return null


func free_plot() -> int:
	for k in level.plots.size():
		if not level.plot_taken(k):
			return k
	return -1


## Kids do one thing towards the wish, as a child following the cloud would.
func kids_act() -> void:
	if level.play != "play":
		return
	if level.need_teach():
		var c = level._helper_card()
		if c != null:
			await carry(3, c, level.CENTRE)
			return
		spot_turn += 1
		await tap(4, level.spot_pos(spot_turn % level.spots.size()))
		return
	# It knows: more of the missing look in the beds give it more to water.
	var m = loose_with(level.wish["missing"])
	var k := free_plot()
	if m != null and k >= 0:
		await carry(3, m, level.plots[k]["pos"])
		return
	spot_turn += 1
	if spot_turn % 3 == 0:
		await tap(4, level.spot_pos(spot_turn % level.spots.size()))


func play_wish() -> bool:
	var was: int = level.grow
	for guard in 700:
		if level.grow > was:
			return true
		await kids_act()
		await frames(12)
	return level.grow > was


func _initialize() -> void:
	Engine.time_scale = 8.0
	seed(int(OS.get_environment("CHECK_SEED")) if OS.get_environment("CHECK_SEED") != "" else 11)   # (another seed: CHECK_SEED=n)
	Players.setup(1, PI / 2.0)
	level = load("res://scripts/play_missing.gd").new()
	root.add_child(level)
	await frames(5)
	var w: Dictionary = level.wish
	check(level.plants.size() == 6 and level.cans.size() == 1 and level.toys.is_empty() and level.grow == 0,
		"it opens: 6 plants, a watering can, no toys yet")
	check(w["type"] in ["colour", "size", "shape"] and w["nots"].size() == 3, "the first wish: %s %s missing (%s)" % [w["target"], w["type"], w["missing"]])
	check(level.robot.has_method("_paint_mem") and level.robot.design == "can", "the robot is Drizzle, with shape looks in its memory")
	check(range(level.plots.size()).any(func(k): return not level.plot_taken(k)), "there are empty spots to plant in")

	# The robot waters what it knows and leaves the look it never saw dry.
	check(await wait_until(func(): return level.need_teach()), "the robot leaves one of its own dry")
	await wait_until(func(): return level.plants.all(func(p): return p["state"] != "new"), 1500)
	var dry_ok := true
	var seen_ok := true
	for pl in level.plants:
		if pl["state"] == "dry":
			dry_ok = dry_ok and pl["item"]["spec"] == w["missing"]
		if pl["item"]["spec"] == w["seen"]:
			seen_ok = seen_ok and pl["state"] in ["watered", "thirsty"]
	check(dry_ok and seen_ok, "dry: only the missing look; the look it saw gets water")

	# The first step: the hand shows shaking a tree, then showing the robot what popped out.
	await wait_until(func(): return level._hand_ready())
	var hand: Dictionary = level._tutorial_move()
	check(level._tutorial_on() and hand.has("at") and level.spot_at(hand["at"]) >= 0, "the hint hand shows tapping a tree first")
	await tap(5, hand["at"])
	await frames(10)
	hand = level._tutorial_move()
	check(hand.has("card") and hand["to"] == level.CENTRE and hand["card"].item["spec"] == w["missing"],
		"out pops the look it needs, and the hand shows carrying it to the robot")
	var mem: int = level.learner.examples.size()
	await carry(6, hand["card"], level.CENTRE)
	check(level.taught == 1 and level.learner.examples.size() == mem + 1, "shown to the robot: it remembers it")
	check(await wait_until(func(): return level.dots >= 1, 1500), "the robot waters the look it learned by itself: a dot")
	check(level._tutorial_move().is_empty(), "after that the hand waits (hints only after a quiet while)")

	# Five wishes in a row, the garden growing.
	var types := [w["type"]]
	var targets := [w["target"]]
	var looks := [level.look]
	for n in 5:
		var plots_before: int = level.plots.size()
		var grew := await play_wish()
		check(grew, "wish %d (%s, %s) came true" % [n + 1, targets[-1], types[-1]])
		if not grew:
			break
		types.append(level.wish["type"])
		targets.append(level.wish["target"])
		looks.append(level.look)
		check(level.dots == 0 and level.play == "play" and level.learner.count(true) == 3, "the robot starts on %s (%s missing) with a fresh memory" % [level.wish["target"], level.wish["type"]])
		match n:
			0:
				check(level.toys.has("sprinkler") and level.plots.size() == plots_before + 2, "after the first wish: a sprinkler and a new bed")
				var sp: Vector2 = level.toys["sprinkler"]["pos"]
				var before: int = level.kid_waters
				await tap(7, sp)
				check(await wait_until(func(): return level.kid_waters > before, 400), "the sprinkler waters the plants near it")
			1:
				check(level.toys.has("flowers"), "after the second wish: a flower patch")
				await tap(7, level.bud_pos(2))
				check(await wait_until(func(): return level.buds.any(func(b): return b["open"] > 0.9), 300), "a tap on a bud: it blooms")
			2:
				check(level.toys.has("scarecrow") and level.plots.size() == plots_before + 2, "after the third wish: a scarecrow and another bed")
				await tap(7, level.toys["scarecrow"]["pos"])
				check(level.birds.any(func(b): return b > -1.0), "a tap on the scarecrow: the birds fly off")
				check(await wait_until(func(): return level.birds.all(func(b): return b == -1.0), 600), "and land again")
	var three := types.slice(0, 3)
	check("colour" in three and "size" in three and "shape" in three, "what's missing varies: %s" % [types])
	var differ := true
	for i in range(1, targets.size()):
		differ = differ and targets[i] != targets[i - 1]
	check(differ, "a new vegetable each wish: %s" % [targets])
	check(looks[0] != looks[1] and looks[1] != looks[2], "a new look each time: %s" % [looks])

	# The watering can: held over a dry plant of its own, it pours; the robot watching learns that look.
	check(await wait_until(func(): return level.need_teach() or level.play != "play", 2500), "a plant of its own is dry again")
	if level.need_teach():
		var i: int = level._target_dry()[0]
		var can = level.cans[0]
		var taught: int = level.taught
		var to: Vector2 = level.plant_pos(i)
		touch(8, can.position, true)
		drag(8, can.position.lerp(to, 0.5))
		drag(8, to)
		var poured := await wait_until(func(): return level.plants[i]["state"] == "watered", 300)
		touch(8, to, false)
		await frames(10)
		check(poured and level.taught == taught + 1, "the watering can waters it, and the robot learns from watching")
		check(can.state == "loose" and can.position.distance_to(level.CENTRE) < level.TABLE_R, "the can stays where it was let go")

	# Planting: a vegetable let go on an empty spot grows there.
	await tap(4, level.spot_pos(0))
	await frames(10)
	var c = null
	for cc in level.cards:
		if is_instance_valid(cc) and cc.state == "loose":
			c = cc
	var k := free_plot()
	if c != null and k >= 0:
		var n_plants: int = level.plants.size()
		await carry(3, c, level.plots[k]["pos"])
		check(level.plants.size() == n_plants + 1 and level.plot_taken(k), "a vegetable planted in an empty spot grows there")
	else:
		check(false, "a vegetable and an empty spot to plant it in")

	# An idle table: a fresh garden.
	level.restart()
	await frames(10)
	check(level.grow == 0 and level.toys.is_empty() and level.cards.is_empty() and level.taught == 0
		and level.plots.size() == 8 and level.learner.examples.size() == 6, "restart: a fresh garden")
	level.queue_free()
	await frames(5)

	# 2 to 4 players: a can at every seat, plants for everyone, and the wishes still come true.
	for players in [2, 3, 4]:
		Players.setup(players, PI / 2.0)
		level = load("res://scripts/play_missing.gd").new()
		root.add_child(level)
		await frames(5)
		check(level.cans.size() == players, "%d players: a can at every seat" % players)
		var ok := true
		for n in 2:
			ok = ok and await play_wish()
		check(ok, "%d players: two wishes came true" % players)
		var clear := true
		for t in level.toys.values():
			for cn in level.cans:
				clear = clear and t["pos"].distance_to(cn.position) > 80.0
			for pl in level.plots:
				clear = clear and t["pos"].distance_to(pl["pos"]) > 80.0
		check(clear, "%d players: the toys stand clear of the beds and cans" % players)
		level.queue_free()
		await frames(5)
	print("play missing checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
