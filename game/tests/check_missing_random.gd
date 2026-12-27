extends SceneTree
## Check: world 4's random rounds (fixed off). Run from the game folder:
##   godot --headless --path . --script res://tests/check_missing_random.gd
## Part 1: 50 random set-ups per round, each played through again here (fresh cards, like a new run): nothing that
## isn't the robot's job gets watered, some of its own go dry (round 2: two colours), and showing what the garden
## hides waters them all. Part 2: eight real rounds played with simulated touches, to the end.
## Exits with code 1 if a check fails.

const Garden := preload("res://scripts/level_garden.gd")

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


## Plays set-up `r` the way the game does, with fresh cards. "" if it plays right, else what went wrong.
func play_setup(g, r: Dictionary, n: int) -> String:
	var l := Learner.new()
	l.learn_clues = true
	for sp in r["apples"]:
		l.add(g._probe_item(sp, r), true)
	for sp in r["nots"]:
		l.add(g._probe_item(sp, r), false)
	var dry: Array = []
	var colours := {}
	var right := 0
	for sp in r["tests"]:
		var it: Dictionary = g._probe_item(sp, r)
		var yes: bool = l.predict(it)["label"]
		if not it["apple"] and yes:
			return "watered %s, not its job" % sp
		if it["apple"] and yes:
			right += 1
		elif it["apple"]:
			dry.append(it)
			colours[sp] = true
	if right < 1:
		return "watered none of its own"
	if dry.is_empty():
		return "nothing went dry"
	if colours.size() < [1, 2, 3][n]:
		return "too few colours went dry"
	# Kids show what they find, in any order: each time, the first hidden vegetable that helps.
	var pool: Array = r["garden"].duplicate()
	pool.shuffle()
	var shows := 0
	while not dry.is_empty() and shows < 6:
		var used := -1
		for i in pool.size():
			var it: Dictionary = g._probe_item(pool[i], r)
			var trial := Learner.new()
			trial.learn_clues = true
			trial.examples = l.examples.duplicate()
			trial.add(it, it["apple"])
			if dry.any(func(d): return trial.predict(d)["label"]):
				l.add(it, it["apple"])
				used = i
				break
		if used < 0:
			return "no hidden vegetable helps (%d still dry)" % dry.size()
		pool.remove_at(used)
		shows += 1
		dry = dry.filter(func(d): return not l.predict(d)["label"])
	return "" if dry.is_empty() else "still dry after 6 shows"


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


func wait_until(cond: Callable, limit: float) -> bool:
	var start := Time.get_ticks_msec()
	while not cond.call():
		if (Time.get_ticks_msec() - start) * Engine.time_scale > limit * 1000.0:
			return false
		await process_frame
	return true


func carry(i: int, card: Card, to: Vector2) -> void:
	touch(i, card.position, true)
	drag(i, card.position.lerp(to, 0.5))
	await frames(2)
	drag(i, to)
	await frames(2)
	touch(i, to, false)


func loose_cards() -> Array:
	var out := []
	for s in level.spots:
		if s["card"] != null and is_instance_valid(s["card"]):
			out.append(s["card"])
	return out


## One real round: the robot waters, some go dry, kids shake the garden and show whatever helps until all are watered.
func play_round() -> bool:
	var tgt: String = level.target()
	var n: int = level.variant
	if not await wait_until(func(): return level.phase == level.Phase.FIND, 60.0):
		check(false, "round %d (%s): some plants go dry" % [n + 1, tgt])
		return false
	var dry: Array = level.dry_plants()
	var only_target := true
	var colours := {}
	for i in dry:
		only_target = only_target and level.plants[i]["item"]["apple"]
		colours[level.plants[i]["item"]["spec"]] = true
	for pl in level.plants:
		if pl["state"] == "watered":
			only_target = only_target and pl["item"]["apple"]
	var ok: bool = only_target and level.results.count("right") >= 1 and colours.size() >= [1, 2, 3][n]
	var shows := 0
	var guard := 0
	while level.phase == level.Phase.FIND and guard < 40:
		guard += 1
		var helper = null
		for c in loose_cards():
			if c.state == "loose" and level.helps_item(c.item):
				helper = c
				break
		if helper == null:
			# Like kids: show the robot one of the vegetables already out (it is remembered, nothing gets watered),
			# which lets that place drop what else it hides, then shake everything again.
			var cards := loose_cards().filter(func(c): return c.state == "loose")
			if guard > 1 and not cards.is_empty():
				await carry(2, cards[guard % cards.size()], level.CENTRE)
				await frames(20)
			for i in level.spots.size():
				level.shake(i)
			await frames(20)
			continue
		await carry(1, helper, level.CENTRE)
		shows += 1
		await frames(10)
		await wait_until(func(): return level.phase != level.Phase.FIND or (level.step == "" and level.queue.is_empty()), 15.0)
	var done: bool = await wait_until(func(): return level.phase == level.Phase.DONE, 60.0)
	check(ok and done and level.results.count("fixed") >= 1,
		"round %d (%s): only its own go dry (%d, %d colours), %d shown, all watered" % [n + 1, tgt, dry.size(), colours.size(), shows]
		+ ("" if ok and done and level.results.count("fixed") >= 1 else "  [only_target %s, results %s, done %s, phase %s, setup %s]"
			% [only_target, level.results, done, level.phase, level.setup]))
	return done


func _initialize() -> void:
	var g = Garden.new()
	for n in 3:
		var bad := 0
		var targets := {}
		var why := {}
		for i in 50:
			var r: Dictionary = g.make_round(n, "")
			targets[r["target"]] = true
			var w := play_setup(g, r, n)
			if w != "":
				bad += 1
				why[w] = why.get(w, 0) + 1
		# Played again here with fresh cards; a rare miss is the cards' colour noise (restart re-checks the real cards).
		check(bad <= 2, "round %d: 50 random set-ups play right with fresh cards (%d missed: %s)" % [n + 1, bad, why])
		check(targets.size() >= (4 if n < 2 else 2), "round %d: different vegetables from run to run (%d kinds)" % [n + 1, targets.size()])
	var a: Dictionary = g.make_round(0, "corn")
	check(a["target"] != "corn", "a new round is never about the last round's vegetable")
	g.free()

	Engine.time_scale = 6.0
	level = Garden.new()
	root.add_child(level)
	await frames(5)
	check(not level.fixed and level.setup.has("target"), "random rounds by default")
	var last := ""
	for k in 8:
		if k > 0:
			last = level.target()
			level._done()   # a finished round moves on: easy, medium, hard, then the top stage again and again
			await frames(5)
			check(level.variant == mini(k, 2) and level.top == (k >= 3),
				"round %d of the visit is %s" % [k + 1, "the top stage (stage 4)" if k >= 3 else "round %d" % (k + 1)])
			check(level.target() != last, "next round: a different vegetable (%s after %s)" % [level.target(), last])
		if not await play_round():
			break
	print("missing-random checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
