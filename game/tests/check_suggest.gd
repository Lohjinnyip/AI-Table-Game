extends SceneTree
## Check: game 14, "You might like", all three levels with simulated touches. Run from the game folder:
##   godot --headless --path . --script res://tests/check_suggest.gd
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


## Puts a food of this kind from the edge onto mat `i`.
func serve(kind: String, i: int) -> void:
	for c in level.foods:
		if c.item["kind"] == kind:
			await carry(c, level.mat_pos(i))
			return


## Waits for mat `i`'s suggestion and returns its card.
func tip(i: int) -> Card:
	await wait_until(func(): return level.mats[i]["tip"] != null, 600)
	return level.mats[i]["tip"]


func say_yes(i: int) -> String:
	var c: Card = await tip(i)
	var k: String = c.item["kind"]
	await carry(c, level.mat_pos(i))
	return k


func say_no(i: int) -> String:
	var c: Card = await tip(i)
	var k: String = c.item["kind"]
	await carry(c, BeltLevel.CENTRE + Vector2.from_angle(deg_to_rad(level.MAT_ANGLES[i]) + 0.5) * 40.0)   # handed back to the robot
	return k


func _initialize() -> void:
	Engine.time_scale = 4.0
	level = load("res://scripts/game_suggest.gd").new()
	level.fixed = true   # the old hand-made picnic, so the suggestions below are exact (check_suggest_random plays random ones)
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(30)

	# Layout: food places, mats, suggestions, friends' picnics, the robot with its level dots, the house buttons.
	var spots := []
	for j in level.FOOD_ANGLES.size():
		spots.append([level.food_pos(j), Card.SIZE * level.CARD_SCALE * 0.62])
	for i in 4:
		spots.append([level.mat_pos(i), level.MAT_SIZE + 10.0])   # with its hearts
		spots.append([level.tip_pos(i), Card.SIZE * level.TIP_SCALE * 0.62])
		spots.append([level.friend_pos(i), level.FRIEND_SIZE])
	for a in HomeButton.SPOT_ANGLES:
		spots.append([BeltLevel.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R])
	spots.append([BeltLevel.CENTRE, Robot.BODY_R])
	for side in [-1.0, 1.0]:   # the level dots (as play_level.gd draws them, with the ring round the current one)
		for d in 3:
			var a: float = (PI / 2.0 if side > 0 else -PI / 2.0) + (d - 1) * 0.16 * side
			spots.append([BeltLevel.CENTRE + Vector2.from_angle(a) * 132.0, 10.0, "dot"])
	var clear := true
	for i in spots.size():
		for j in range(i + 1, spots.size()):
			if spots[i].size() > 2 and spots[j].size() > 2:
				continue   # the level dots are one row
			if spots[i][0].distance_to(spots[j][0]) < spots[i][1] + spots[j][1] + 4.0:
				clear = false
				print("   overlap: %s and %s" % [spots[i][0] - BeltLevel.CENTRE, spots[j][0] - BeltLevel.CENTRE])
	check(clear, "food, mats, suggestions, friends' picnics, the robot and the house buttons don't overlap")

	# Level 1: more like this.
	check(level.level_no == 1 and level.mats.all(func(d): return d["tip"] == null), "level 1: empty mats, no suggestions yet")
	var before: int = level.foods.size()
	await serve("noodles", 0)
	check(level.kinds_on(0) == ["noodles"] and level.foods.size() == before and level.foods.all(func(c): return is_instance_valid(c)),
		"noodles on a mat; a fresh bowl takes their place at the edge")
	var t: Card = await tip(0)
	check(t != null and t.item["kind"] == "riceball", "the robot suggests the food most like noodles (a rice ball: %s)" % (t.item["kind"] if t else "none"))
	var k := await say_no(0)
	check(k in level.mats[0]["no"] and not level.kinds_on(0).has(k), "handed back to the robot: no thanks, and the robot remembers")
	var t2: Card = await tip(0)
	check(t2 != null and t2.item["kind"] != k, "its next suggestion is something else (%s)" % t2.item["kind"])
	await say_yes(0)
	check(level.yes == 1 and level.mats[0]["hearts"] == 1, "dragged onto the mat: yes please, and a heart")
	await serve("popsicle", 2)   # someone on the other side
	await say_yes(2)
	await say_yes(0)
	check(await wait_until(func(): return level.level_no == 2 and level.stage == "play", 900), "three yeses: level 2")

	# Level 2: friends like you.
	await serve("noodles", 1)
	var t3: Card = await tip(1)
	check(level.mats[1]["friend"] == 0 and t3.item["kind"] == "sandwich",
		"noodles: the dog's picnic is most like it, so the robot suggests the dog's sandwich")
	await serve("watermelon", 3)
	var t4: Card = await tip(3)
	check(level.mats[3]["friend"] == 2 and t4.item["kind"] == "juice", "watermelon: the bunny's picnic, so its juice")
	await say_yes(1)
	await say_yes(3)
	await say_yes(1)
	check(await wait_until(func(): return level.level_no == 3 and level.stage == "play", 900), "three yeses: level 3")

	# Level 3: a no pushes away things like it.
	await serve("juice", 0)
	var first_card: Card = await tip(0)
	var first: String = first_card.item["kind"]
	var said: String = await say_no(0)
	var after: Array = []
	for k2 in level.edge_kinds():
		if not k2 in level.kinds_on(0) and not k2 in level.mats[0]["no"]:
			after.append(k2)
	# Without the no, the food most like what was said no to would come next; with it, it ranks lower.
	var near := ""
	var near_s := -INF
	for k2 in after:
		var s: float = level.alike(k2, said)
		if s > near_s:
			near_s = s
			near = k2
	var t5: Card = await tip(0)
	print("   juice: suggested %s, said no; next %s (most like %s: %s)" % [first, t5.item["kind"], said, near])
	check(level.yes == 0 and t5.item["kind"] != said, "after a no, the robot suggests something else")
	await say_yes(0)
	check(level.yes_after_no == 1, "a yes after a no counts")
	await say_yes(0)
	await serve("sandwich", 2)
	await say_yes(2)
	check(await wait_until(func(): return level.stage == "done", 900), "three yeses, one after a no: the last level is done")
	check(await wait_until(func(): return level.top and level.stage == "play", 6000) and level.stage_no() == 4 and not finished[0],
		"after the last level the top stage (stage 4) starts; the game never ends by itself")

	level.restart()
	await frames(5)
	check(level.level_no == 1 and level.stage == "play" and level.yes == 0, "restart: back to level 1")
	print("game 14 checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
