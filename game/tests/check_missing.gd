extends SceneTree
## Check: world 4, "Missing examples" (the robot gardener), played with simulated touches. Run from the game folder:
##   godot --headless --path . --script res://tests/check_missing.gd
## Exits with code 1 if a check fails.

const Garden := preload("res://scripts/level_garden.gd")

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


## Waits (in game seconds) until `cond` is true or `limit` seconds pass. Returns whether it came true.
func wait_until(cond: Callable, limit: float) -> bool:
	var start := Time.get_ticks_msec()
	while not cond.call():
		if (Time.get_ticks_msec() - start) * Engine.time_scale > limit * 1000.0:
			return false
		await process_frame
	return true


## Drag a card from where it is to `to` with touch i, and let go there.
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


## Plays one round: the robot waters, some plants go dry, kids hunt and show it the missing kind.
func play_round() -> void:
	var tgt: String = level.target()
	check(await wait_until(func(): return level.phase == level.Phase.WATER, 10.0), "%s round: the robot starts watering" % tgt)
	check(level.plants.size() == 6 and not level.show_baskets, "six plants in two beds, no baskets")
	check(await wait_until(func(): return level.phase == level.Phase.FIND, 60.0), "after one round of watering, some plants are dry")
	var dry: Array = level.dry_plants()
	var all_target := true
	for i in dry:
		all_target = all_target and level.plants[i]["item"]["apple"]
	check(not dry.is_empty() and all_target, "only %s it hasn't seen are dry (%d)" % [tgt, dry.size()])
	var seen_ok := true
	for pl in level.plants:
		if pl["state"] == "watered":
			seen_ok = seen_ok and pl["item"]["apple"]
	check(seen_ok and level.results.count("right") >= 1, "the %s it knows got watered" % tgt)

	# A vegetable that doesn't help: shown to the robot, it is remembered, and nothing gets watered.
	var shown := false
	var guard := 0
	while not shown and guard < 12:
		guard += 1
		for i in level.spots.size():
			level.shake(i)
		await frames(20)
		for c in loose_cards():
			if not level.helps_item(c.item) and not c.item["apple"]:
				var before: int = level.learner.examples.size()
				var what: String = c.item["spec"]
				await carry(1, c, level.CENTRE)
				await frames(30)
				check(level.learner.examples.size() == before + 1 and level.dry_plants().size() == dry.size(),
					"showing a %s: remembered, nothing changes" % what)
				shown = true
				break

	# Find something that helps, and show it.
	guard = 0
	var helper = null
	while helper == null and guard < 20:
		guard += 1
		for c in loose_cards():
			if level.helps_item(c.item):
				helper = c
				break
		if helper == null:
			for i in level.spots.size():
				level.shake(i)
			await frames(20)
	check(helper != null, "the garden hides a vegetable that helps")
	if helper != null:
		var spec: String = helper.item["spec"]
		await carry(2, helper, level.CENTRE)
		check(await wait_until(func(): return level.dry_plants().size() < dry.size(), 10.0), "showing %s: the robot waters a dry plant" % spec)
	check(await wait_until(func(): return level.phase == level.Phase.DONE, 60.0), "every %s is watered: done (%s)" % [tgt, level.results])
	check(level.results.count("fixed") >= 1, "the kids' example fixed at least one")


func _initialize() -> void:
	Engine.time_scale = 6.0
	seed(4242)   # the cards' small colour changes, the same every run
	level = Garden.new()
	level.fixed = true   # the hand-picked rounds (VARIANTS); random rounds are checked in check_missing_random
	root.add_child(level)
	await frames(5)
	await play_round()
	var first: String = level.target()
	level._done()   # a finished round moves on
	await frames(5)
	check(level.target() != first and level.phase == level.Phase.INTRO and level.variant == 1, "next round (medium): a different vegetable")
	await play_round()
	var second: String = level.target()
	level._done()
	await frames(5)
	check(level.target() != second and level.variant == 2, "then the hard round: a different vegetable")
	await play_round()
	check(level.dry_plants().is_empty() and level.phase == level.Phase.DONE, "the hard round gets done too")
	level._done()
	await frames(5)
	check(level.top and level.variant == 2, "after the hard round, the top stage (stage 4)")
	level._done()
	await frames(5)
	check(level.top and level.variant == 2, "after the top stage, the top stage again")
	level.restart()   # what a table left alone does
	await frames(5)
	check(level.variant == 0, "a table left alone starts easy again (not one round harder)")
	print("missing-examples checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
