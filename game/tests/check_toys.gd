extends SceneTree
## Check: the small toys in every game (docs/TOY-PLAY-IDEAS.md C, D and H; the user, 28 Dec 2026): a quick tap on a
## piece makes it answer (hop, jelly or sway, by its set) and the third tap in a row pops it (a slow spin); a real
## drag is not a poke; a finger dragged on the robot tips it like a roly-poly toy, and let go it rocks back upright;
## each poke of a streak giggles a little bigger. Run from the game folder:
##   godot --headless --path . --script res://tests/check_toys.gd
## TOYS_ONLY="13 " runs one game. Exits with code 1 if a check fails.

const GAMES := [
	["1 rules", "res://world_rules.tscn"], ["2 fruit shop", "res://main.tscn"], ["3 clues", "res://world_clues.tscn"],
	["4 garden", "res://world_missing.tscn"], ["5 doll", "res://world_testing.tscn"], ["6 train", "res://world_next.tscn"],
	["7 puppy", "res://world_trying.tscn"], ["8 rock pool", "res://world_questions.tscn"],
	["9 road", "res://world_helpers.tscn"], ["10 pet show", "res://world_mistakes.tscn"],
	["11 meadow", "res://world_groups.tscn"], ["12 art", "res://world_draw.tscn"], ["13 critters", "res://world_make.tscn"],
	["14 picnic", "res://world_suggest.tscn"], ["15 toy room", "res://world_free.tscn"],
]

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func touch(i: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = level.to_global(pos)
	e.pressed = pressed
	level._input(e)


func drag(i: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = level.to_global(pos)
	level._input(e)


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait_until(cond: Callable, max_frames := 600) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


func _belt_level(n: Node) -> Node:
	if n is BeltLevel:
		return n
	for c in n.get_children():
		var b := _belt_level(c)
		if b != null:
			return b
	return null


## A piece kids can pick up, resting where it should be, away from the robot and other pieces.
func _resting_piece() -> Card:
	for c in level._grabbable():
		if not is_instance_valid(c) or c.tweened or c.position.distance_to(c.target_pos) > 3.0:
			continue
		if c.position.distance_to(level._robots()[0].position) < Robot.BODY_R + BeltLevel.GRAB_R:
			continue
		if level._card_at(c.position) != c:
			continue
		return c
	# None to pick up right now: a card a tap would poke (BeltLevel._poke_at: the nearest card under the finger).
	var cards := []
	for ch in level.get_children():
		if ch is Card and ch.visible and not ch.tweened and ch.is_inside_tree():
			cards.append(ch)
	for c in cards:
		if c.position.distance_to(level._robots()[0].position) < Robot.BODY_R + BeltLevel.GRAB_R:
			continue
		if level._card_at(c.position) != null or level._robots()[0].memory_at(c.position) >= 0:
			continue
		var nearest := true
		for o in cards:
			if o != c and o.position.distance_to(c.position) < 1.0:
				nearest = false
		if nearest:
			return c
	return null


func tap(p: Vector2) -> void:
	touch(3, p, true)
	await frames(1)
	touch(3, p, false)
	await frames(1)


func _initialize() -> void:
	Engine.time_scale = 1.0
	# What each set does when poked.
	var cc := Card.new()
	cc.item = {"kind": "blob"}
	var kinds := [cc.toy_kind()]
	cc.item = {"kind": "cupcake"}
	kinds.append(cc.toy_kind())
	cc.item = {"kind": "daisy"}
	kinds.append(cc.toy_kind())
	cc.item = {"kind": "apple"}
	kinds.append(cc.toy_kind())
	cc.free()
	check(kinds == ["hop", "jelly", "sway", "jelly"], "critters hop, sweets and fruit squish, flowers sway (%s)" % [kinds])

	var only := OS.get_environment("TOYS_ONLY")
	for g in GAMES:
		if only != "" and not (g[0] + " ").begins_with(only):
			continue
		var name: String = g[0]
		seed(5)
		Players.setup(1, PI / 2.0)
		var world: Node = load(g[1]).instantiate()
		root.add_child(world)
		await frames(3)
		if world.has_method("_start") and g[1].ends_with("main.tscn"):
			world._start(0)
			await frames(3)
		level = _belt_level(world)
		if level == null:
			check(false, "%s: opens" % name)
			continue
		await wait_until(func(): return level.demo == "", 3000)   # the "How to play" demo first
		await frames(20)
		var c: Card = null
		for f in 600:
			c = _resting_piece()
			if c != null:
				break
			await process_frame
		if c == null:   # (game 1 before an ingredient is taken; games 4, 10, 12: their plants, pets and drawings aren't pieces)
			print("skip  %s: no piece on the table to poke as it opens" % name)
		else:
			var home := c.target_pos
			await tap(c.position)
			var first: bool = c._toy_streak == 1 or c._spin > 0.0
			check(first and c.target_pos.distance_to(home) < 4.0, "%s: a quick tap on a piece: it answers (%s) and stays put" % [name, c.toy_kind()])
			await tap(c.position)
			await tap(c.position)
			check(is_instance_valid(c) and c._spin > 0.0, "%s: the third tap in a row pops it (a slow spin)" % name)
			# A real drag is not a poke.
			await wait_until(func(): return is_instance_valid(c) and c._spin == 0.0 and level._grabbable().has(c), 300)
			if is_instance_valid(c) and level._grabbable().has(c):
				var from := c.position
				var streak: int = c._toy_streak
				touch(3, from, true)
				await frames(2)
				var to := from.lerp(level.CENTRE, 0.25)
				drag(3, from.lerp(to, 0.5))
				await frames(2)
				drag(3, to)
				await frames(2)
				touch(3, to, false)
				await frames(2)
				check(not is_instance_valid(c) or (c._toy_streak == streak and c._spin == 0.0), "%s: a drag is not a poke" % name)
		# The robot tips like a roly-poly toy, and rocks back.
		var r: Robot = level._robots()[0]
		await frames(30)
		var at := r.position + Vector2(0, -20).rotated(r.rotation)
		touch(4, at, true)
		await frames(2)
		var side := Vector2(1, 0).rotated(r._face)
		for k in 6:
			drag(4, at + side * (25.0 * (k + 1)))
			await frames(2)
		await frames(10)
		var tipped := r.lean()
		touch(4, at + side * 150.0, false)
		var most := 0.0
		var back := false
		var t0: float = r._t
		while r._t - t0 < 8.0:   # (game time: it rocks a few times in about 4 s)
			await process_frame
			most = maxf(most, absf(r.lean()))
			if r.lean() == 0.0:
				back = true
				break
		check(tipped > 0.15 and most <= Robot.LEAN_MAX + 0.01, "%s: a finger dragged on the robot tips it (%.2f)" % [name, tipped])
		check(back, "%s: let go, it rocks back upright" % name)
		world.queue_free()
		await frames(3)
		level = null
	# Each poke of a streak giggles a little bigger (then the dizzy spell, as before).
	var rb := Robot.new()
	root.add_child(rb)
	await frames(1)
	var amounts := []
	for k in 4:
		rb.set_mood("giggle", 0.6)
		amounts.append(rb._bounce_amount)
	rb.set_mood("giggle", 0.6)
	check(amounts[0] < amounts[1] and amounts[1] < amounts[3] and rb.mood() == "dizzy",
		"each poke of a streak giggles bigger %s, the fifth is dizzy" % [amounts])
	rb.queue_free()
	Players.reset()
	print("toy checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
