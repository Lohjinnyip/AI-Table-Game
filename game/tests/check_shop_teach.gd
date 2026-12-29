extends SceneTree
## Check: the fruit shop's "whose example", "It looked like this one!" and the robot's first go (the user, 29 Dec 2026,
## from test shots: "go with seat colours, keep the words, build it"). With 2 to 4 players, each memory knows the seat
## of the kid who taught it (1 player: none). In level 1, before anything is taught, the robot has a go: it picks a fruit
## that isn't an apple for an apple customer, the customer says no, and that teaches it nothing; the guided round waits
## for it. When it serves, that customer comes back first. After a wrong serve, the memory that fooled it glows (the
## one it chose by), once said in words. Levels 2 and 3 have no first go. Run from the game folder:
##   godot --headless --path . --script res://tests/check_shop_teach.gd
## Exits with code 1 if a check fails.

const SHOP := "res://scripts/level_shop.gd"
const MORE := "res://scripts/level_shop_more.gd"
const RULE := "res://scripts/level_shop_rule.gd"
const SHOP_SCRIPT := preload("res://scripts/level_shop.gd")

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


## Kid at seat `b` (finger b + 1) hands `card` to the customer in front of them.
func hand(card, b: int) -> void:
	var to: Vector2 = level.spot_pos(b)
	touch(b + 1, card.position, true)
	drag(b + 1, card.position.lerp(to, 0.5))
	drag(b + 1, to)
	touch(b + 1, to, false)
	await frames(30)


## Each kid serves the customer at their own spot what they want while the kids teach. Returns served per spot.
func teach_all() -> Array:
	var served_at := []
	for b in level.spot_n:
		served_at.append(0)
	var guard := 0
	var turn := 0
	while level.phase == level.Phase.TEACH and guard < 160:
		guard += 1
		var served := false
		for k in level.spot_n:
			var b: int = (k + turn) % level.spot_n
			if not level.is_waiting(b) or level.customers[b]["state"] != "wait":
				continue
			for c in level.belt:
				if c.state == "belt" and not c.tweened and level.wants(c.item, level.customers[b]["want"]):
					await hand(c, b)
					served_at[b] += 1
					served = true
					turn = b + 1
					break
			if served:
				break
		if not served:
			await frames(10)
	return served_at


func make(path: String, n: int) -> Node2D:
	Players.setup(n, PI / 2.0)
	var l: Node2D = load(path).new()
	l.fixed = true
	level = l
	root.add_child(l)
	return l


func drop_level() -> void:
	level.queue_free()
	await frames(3)


func play_level1(n: int) -> void:
	var tag := "level 1, %d player%s" % [n, "" if n == 1 else "s"]
	make(SHOP, n)
	await frames(2)
	var marks := level.get_children().filter(func(c): return c is SeatMarks)
	check(marks.size() == (0 if n == 1 else 1), "%s: %s" % [tag, "no edge dots" if n == 1 else "each kid's colour dot at their edge"])
	# The robot's first go.
	check(await wait_until(func(): return level.first_go["step"] != "wait", 2000), "%s: the robot has its first go" % tag)
	var fg: Dictionary = level.first_go
	check(fg["step"] == "think" and is_instance_valid(fg["card"]) and not fg["card"].item["apple"] and fg["card"].question,
		"%s: it picks a fruit that isn't an apple, unsure (?)" % tag)
	var spot: int = fg["spot"]
	check(level.customers[spot] != null and level.customers[spot]["want"] == "apple", "%s: for an apple customer" % tag)
	check(not level._hand_ready(), "%s: the guided round waits for it" % tag)
	check(await wait_until(func(): return level.first_go["step"] in ["no", "done"]), "%s: it hands the fruit over" % tag)
	check(level.customers[spot] != null and level.customers[spot]["state"] == "no", "%s: the customer says no" % tag)
	check(level.learner.examples.is_empty() and level.wrong == 0, "%s: its guess teaches it nothing and isn't a wrong serve" % tag)
	check(await wait_until(func(): return level.first_go["step"] == "done"), "%s: then the kids' turn" % tag)
	check(level._hand_ready(), "%s: the guided round may go on" % tag)
	check(fg.has("kind") and fg.has("animal"), "%s: it remembers what it picked and for whom" % tag)

	# Kids teach: each memory knows whose it is (2 to 4 players).
	var served_at := await teach_all()
	var seats_ok := true
	var seen := {}
	for e in level.learner.examples:
		if n == 1:
			seats_ok = seats_ok and not e.has("seat")
		else:
			seats_ok = seats_ok and e.has("seat") and e["seat"] >= 0 and e["seat"] < n
			seen[e.get("seat", -1)] = true
	check(seats_ok, "%s: %s" % [tag, "no memory has a seat" if n == 1 else "every memory has the seat that taught it"])
	if n > 1:
		var all_seats := true
		for b in n:
			all_seats = all_seats and (served_at[b] == 0 or seen.has(b))
		check(all_seats, "%s: each kid who taught has memories in their colour" % tag)

	# The robot serves: the first-go customer comes back first.
	check(await wait_until(func(): return level.phase == level.Phase.TRY, 1500), "%s: the robot serves" % tag)
	check(await wait_until(func():
		for cu in level.customers:
			if cu != null and cu.get("back", false):
				return true
		return false, 1500), "%s: the first-go customer comes back" % tag)
	var back_b := -1
	for b in level.spot_n:
		if level.customers[b] != null and level.customers[b].get("back", false):
			back_b = b
	check(back_b >= 0 and level.customers[back_b]["animal"] == fg["animal"], "%s: the same animal" % tag)
	check(await wait_until(func(): return not level.serves[0].is_empty()), "%s: the robot serves someone" % tag)
	check(level.serves[0].get("spot", -1) == back_b, "%s: that customer first" % tag)
	check(await wait_until(func(): return level.first_go.has("right") or level.robots[0].why != null, 2000),
		"%s: it serves them (right, or shows why not)" % tag)

	# A wrong serve: a look-alike by the next apple customer the robot picks. The memory it chose by glows.
	var fooled := await wait_until(func():
		if level.robots[0].why != null:
			return true
		if level.serves[0].is_empty():
			_plant_look_alike()
		return false, 4000)
	check(fooled, "%s: a wrong serve shows the memory that fooled it" % tag)
	if fooled:
		var why = level.robots[0].why
		check(level.learner.examples.any(func(e): return is_same(e, why)), "%s: it is one of its memories" % tag)
		check(why["label"] == true, "%s: an apple memory (it served the look-alike as an apple)" % tag)
		check(level._why_said, "%s: it says so (once a round)" % tag)
		check(level._memory_spot(0, why) != Vector2.INF, "%s: the dashed line has somewhere to go" % tag)
		check(await wait_until(func(): return level.robots[0].why == null, 600), "%s: the glow ends" % tag)
	# The win: the thought shows its first go and now.
	check(await wait_until(func(): return level.phase == level.Phase.DONE, 6000), "%s: the level is won" % tag)
	check(level._talk_thought().is_valid(), "%s: the win has a thought picture" % tag)
	check(level.first_go.has("right") or not level._last_right.is_empty(), "%s: with a right serve to show" % tag)
	await drop_level()


## Turns the shelf fruit nearest the robot's next apple customer into one it would take for an apple but isn't.
func _plant_look_alike() -> void:
	var b: int = level._spot_for(0)
	if b < 0:
		return
	var near = null
	for c in level.belt:
		if c.state == "belt" and (near == null or c.position.distance_to(level.spot_pos(b)) < near.position.distance_to(level.spot_pos(b))):
			near = c
	if near == null or (not near.item["apple"] and level.learner.predict(near.item)["label"]):
		return
	for k in ["cherry", "tomato", "rambutan", "strawberry", "peach", "ball", "pear", "orange"]:
		var it := Items.make(k)
		if level.learner.predict(it)["label"]:
			near.item = it
			return


func no_first_go(path: String, name: String) -> void:
	make(path, 2)
	await frames(60)
	check(level.first_go["step"] == "done" and not level.first_go.has("kind"), "%s: no first go" % name)
	await drop_level()


func _initialize() -> void:
	Engine.time_scale = 8.0
	seed(2026)
	SHOP_SCRIPT.first_go_on = true
	for lang in ["en", "ms", "zh"]:
		check(TalkLines.text("training.why", "say", lang) != "", "the words in %s" % lang)
	check(TalkLines.text("training.why", "say", "ms") != TalkLines.text("training.why", "say", "en"), "Malay has its own words")
	for n in [1, 2, 3, 4]:
		await play_level1(n)
	await no_first_go(MORE, "level 2")
	await no_first_go(RULE, "level 3")
	SHOP_SCRIPT.first_go_on = false
	Players.reset()
	print("shop teach checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
