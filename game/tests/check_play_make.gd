extends SceneTree
## Check: world 13 as a play space (scripts/play_make.gd). Kids feed the robot two critters and new mixes hatch;
## the wish cloud's dots fill as the robot sees each part; a robot that has only seen some parts tries and gets it
## wrong; one that has seen all makes the wish by itself; each wish comes true and the hatchery grows (a new look, the
## paint pots, the hat stand, the playground); the toys work; the hint hand shows the first step and then waits; no
## card or wish picture is made during play; restart; and it never gets stuck, alone or with 2 to 4 players.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_play_make.gd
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


func ok(c) -> bool:
	return c != null and is_instance_valid(c) and not c.is_queued_for_deletion()


## Carries `c` to `to` with finger i (the level isn't turned, so level and screen places are the same).
func carry(i: int, c, to: Vector2) -> void:
	await wait_until(func(): return not ok(c) or (c.position.distance_to(c.target_pos) < 6.0 and level._grabbable().has(c)), 600)
	if not ok(c) or not level._grabbable().has(c):
		return
	touch(i, c.position, true)
	drag(i, c.position.lerp(to, 0.5))
	await frames(2)
	drag(i, to)
	await frames(2)
	touch(i, to, false)
	await frames(3)


func tap(i: int, p: Vector2) -> void:
	touch(i, p, true)
	await frames(1)
	touch(i, p, false)
	await frames(2)


func feed(a, b) -> bool:
	var before: int = level.hatches
	await carry(1, a, level.plate_pos(0))
	await carry(1, b, level.plate_pos(1))
	return await wait_until(func(): return level.hatches > before or level.play != "play", 900)


func crack_all() -> void:
	for guard in 12:
		var e: int = level.sealed.find(true)
		if e < 0:
			return
		for k in level.EGG_TAPS:
			await tap(2, level.egg_pos(e))


func find_pair() -> Array:
	var all: Array = level._grabbable()
	for i in all.size():
		for j in range(i + 1, all.size()):
			if level.want in level.mixes(all[i].item, all[j].item):
				return [all[i], all[j]]
	return []


func first(arr: Array, pred: Callable):
	for x in arr:
		if pred.call(x):
			return x
	return arr[0] if not arr.is_empty() else null


## New keys of pictures this world owns (cards, its own stamps) made since `before`.
func new_pics(before: Dictionary) -> Array:
	var out := []
	for k in Stamp._cache.keys():
		var s := str(k)
		if before.has(s):
			continue
		if s.begins_with("card ") or s.begins_with("play make") or (s.begins_with("make ") and not s.begins_with("make thought")):
			out.append(s)
	return out


func snapshot() -> Dictionary:
	var d := {}
	for k in Stamp._cache.keys():
		d[str(k)] = true
	return d


## Plays until the wish comes true and the hatchery has grown, as kids who follow the cloud would: two that make it to
## the plates; else a colour or hat from the pots or pegs; else critters with parts the robot hasn't seen (it then
## makes the wish by itself). Returns whether it grew. `pics` collects pictures made during play.
func play_wish(pics := []) -> bool:
	var was: int = level.grow
	var before := {}
	for guard in 150:
		if level.grow > was:
			return true
		if level.play != "play":
			before = {}
			await frames(10)
			continue
		if before.is_empty() and level._early.is_empty() and level._early_cards.is_empty():
			before = snapshot()
		elif not before.is_empty():
			for k in new_pics(before):
				if not k in pics:
					pics.append(k)
		if level.think_in > 0.0 or level.robot_think > 0.0:
			await frames(5)
			continue
		if level.sealed.has(true):
			await crack_all()
			continue
		var pair := find_pair()
		if not pair.is_empty():
			await feed(pair[0], pair[1])
			continue
		var w: Array = level.want
		var all: Array = level._grabbable()
		if not all.any(func(c): return c.item["paint"] == w[1]) and level.toys.has("pots") and w[1] in level.pot_paints:
			await carry(2, first(all, func(c): return c.item["kind"] == w[0]), level.opt_pos("pots", level.pot_paints.find(w[1])))
			continue
		if w[2] != "none" and not all.any(func(c): return c.item["hat"] == w[2]) and level.toys.has("hats"):
			await carry(2, first(all, func(c): return c.item["paint"] == w[1]), level.opt_pos("hats", level.HATS.find(w[2])))
			continue
		var step: Array = level.next_step()
		if step.is_empty() or level.dots() >= level._parts().size():
			await frames(20)   # (the robot has seen it all: it makes it by itself)
			continue
		var useful := []
		for i in level._parts():
			if level.seen[i].has(w[i]):
				continue
			for c in all:
				if level.looks(c.item)[i] == w[i] and not c in useful:
					useful.append(c)
					break
		if useful.size() < 2:
			useful.append(first(all, func(c): return not c in useful))
		await feed(useful[0], useful[1])
		await frames(5)
	return level.grow > was


func layout_ok(players: int) -> void:
	var bad := []
	for j in level.NESTS:
		var p: Vector2 = level.egg_pos(j)
		for k in 2:
			if p.distance_to(level.plate_pos(k)) < 50.0 + level.PLATE_SIZE + 4.0:
				bad.append("nest %d on plate %d" % [j, k])
		for i in level._cloud_count():
			if p.distance_to(level.cloud_pos(i)) < 50.0 + level.CLOUD_CLEAR:
				bad.append("nest %d on cloud %d" % [j, i])
	var size: float = level.TOY_SIZE
	var inner: float = level.SHELF_R - 55.0   # the shelf's inner edge
	for name in level.TOYS:   # each toy on the floor, clear of the shelf, nests, plates, clouds, "How to play" and the others
		var t: Vector2 = level.toy_pos(name)
		if t.distance_to(level.CENTRE) + size > inner:
			bad.append("%s on the shelf" % name)
		for o in 3:
			if level.opt_pos(name, o).distance_to(t) + 26.0 > size:
				bad.append("%s's pot or peg %d outside it" % [name, o])
		for j in level.NESTS:
			if t.distance_to(level.egg_pos(j)) < size + 50.0:
				bad.append("%s on nest %d" % [name, j])
		for k in 2:
			if t.distance_to(level.plate_pos(k)) < size + level.PLATE_SIZE + 4.0:
				bad.append("%s on plate %d" % [name, k])
		for i in level._cloud_count():
			if t.distance_to(level.cloud_pos(i)) < size + level.CLOUD_CLEAR:
				bad.append("%s on cloud %d" % [name, i])
		for s in Players.seats:
			if t.distance_to(level.CENTRE + Vector2.from_angle(s) * HowToPlay.R) < size + HowToPlay.HEIGHT:
				bad.append("%s on How to play" % name)
		for other in level.TOYS:
			if other != name and t.distance_to(level.toy_pos(other)) < size * 2.0:
				bad.append("%s on %s" % [name, other])
	for q in level.shelf_spots:
		for a in HomeButton.SPOT_ANGLES:
			if q.distance_to(level.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R) < HomeButton.R + 50.0:
				bad.append("a shelf critter on a house button")
	for i in level._cloud_count():
		for k in 2:
			if level.cloud_pos(i).distance_to(level.plate_pos(k)) < level.PLATE_SIZE + 76.0:
				bad.append("cloud %d on plate %d" % [i, k])
		if Players.count > 1 and level.cloud_pos(i).distance_to(level.CENTRE) < Robot.BODY_R + 75.0 * WishCloud.SCALE:
			bad.append("cloud %d on the robot" % i)
	check(bad.is_empty() and level.shelf.size() == level.N_SHELF and level._cloud_count() == players,
		"%d players: nests, plates, clouds, toys and shelf clear of each other %s" % [players, bad])


func _initialize() -> void:
	Engine.time_scale = 8.0
	seed(13)
	Players.setup(1, PI / 2.0)
	level = load("res://scripts/play_make.gd").new()
	root.add_child(level)
	await frames(20)
	layout_ok(1)
	var shelf_looks: Array = level.shelf.map(func(c): return level.looks(c.item))
	check(level.toys.is_empty() and level.grow == 0 and level.wish_type == "mix" and not level.want in shelf_looks,
		"it opens with no toys yet, wishing for a mix not on the shelf: %s" % [level.want])
	check(level.dots() == 0 and level._parts().size() == 2, "the cloud's two dots are empty")
	var hand: Dictionary = level._tutorial_move()
	check(level._tutorial_on() and hand.has("card") and (hand["to"] == level.plate_pos(0) or hand["to"] == level.plate_pos(1)),
		"the hint hand shows putting a critter on a plate")

	# Toys to poke from the start: a gift box rattles, an empty nest's egg wobbles.
	await tap(3, level.toy_pos("pots"))
	check(level.gift_wobble[0] > 0.0, "a tap on a gift box: it rattles")
	await tap(3, level.egg_pos(3))
	check(level.nest_wobble[3] > 0.0, "a tap on a waiting egg: it wobbles")

	# The robot only partly taught: a pair with the wish's shape but not its colour. It tries, and gets it wrong.
	var w: Array = level.want
	var all: Array = level._grabbable()
	var a = first(all, func(c): return c.item["kind"] == w[0] and c.item["paint"] != w[1])
	var b = first(all, func(c): return c != a and c.item["paint"] != w[1] and not w in level.mixes(a.item, c.item) \
		and not level.mixes(a.item, c.item).is_empty())
	check(a.item["kind"] == w[0] and b != a, "a pair with the wish's shape, not its colour")
	Engine.time_scale = 1.0   # (so a slow frame on a busy machine can't let the eggs open by themselves first)
	await feed(a, b)
	check(level.hatches == 1 and level.sealed.has(true), "fed two: the robot thinks, and new eggs come")
	check(level.dots() == 1 and level.seen_v > 0, "the robot saw the shape: one dot filled")
	var e: int = level.sealed.find(true)
	var inside = level.hatched[e]
	for k in level.EGG_TAPS:
		await tap(2, level.egg_pos(e))
	check(not level.sealed[e] and inside.visible, "press, press, press: the egg cracks open and a new critter pops out")
	check(not level.looks(inside.item) in [level.looks(a.item), level.looks(b.item)], "the new one is a mix, not a copy")
	Engine.time_scale = 8.0
	await frames(30)
	inside.squish(0.0)
	await tap(4, inside.position)
	check(inside.is_squishing(), "a tap on the hatchling: it hops")
	await crack_all()
	var guide_taught: bool = level._guide_taught()
	check(guide_taught and level._tutorial_move().is_empty(), "after the first round the hand waits")
	check(await wait_until(func(): return level.robot_makes >= 1, 1500), "the robot tries the wish by itself from what it saw")
	check(await wait_until(func(): return level.misses >= 1, 1500), "it got it wrong (it never saw the colour): oops")
	var wrong = null
	for c in level.hatched:
		if ok(c) and c.item["kind"] == w[0] and c.item["paint"] != w[1]:
			wrong = c
	check(wrong != null, "its try has the right shape and a colour it has seen")

	# The hint after a quiet while.
	level.goal_at = level.time - 30.0
	level.last_touch = level.time - 5.0
	check(await wait_until(func(): return level.hand.showing, 300), "20 s with no progress and a quiet table: the hand hints")

	# The wishes: five in a row, the hatchery growing each time.
	var types := [level.wish_type]
	var wants := [level.want.duplicate()]
	var looks := [level.look]
	var pics := []
	for n in 5:
		var grew := await play_wish(pics if n >= 1 else [])
		check(grew, "wish %d (%s %s) came true" % [n + 1, types[-1], wants[-1]])
		if not grew:
			break
		types.append(level.wish_type)
		wants.append(level.want.duplicate())
		looks.append(level.look)
		check(level.dots() == 0 and level.play == "play" and not level.want in level.shelf.map(func(c): return level.looks(c.item)),
			"a new wish not on the new shelf: %s" % [level.want])
		if n == 0:
			check(level.toys.has("pots") and not level.toys.has("hats") and level.pot_paints.size() == 3, "after wish 1: paint pots")
		if n == 1:
			check(level.toys.has("hats") and not level.toys.has("park"), "after wish 2: the hat stand")
		if n == 2:
			check(level.toys.has("park"), "after wish 3: the playground")
	check(types.slice(0, 4) == ["mix", "mix", "paint", "hat"], "wishes grow harder: %s" % [types])
	var all_new := true
	for i in range(1, wants.size()):
		all_new = all_new and wants[i] != wants[i - 1]
	check(all_new, "each wish a new critter")
	check(looks[0] != looks[1] and looks[1] != looks[2] and looks[2] != looks[3], "the hatchery changes look as it grows: %s" % [looks])
	check(pics.is_empty(), "no card or wish picture made during play %s" % [pics])

	# The paint pots: a shelf critter goes in, comes out that colour; the shelf gets one back.
	await wait_until(func(): return level.play == "play" and level.sealed.find(true) < 0, 600)
	var j := 0
	var c0 = level.shelf[j]
	var o := 0
	while level.pot_paints[o] == c0.item["paint"]:
		o += 1
	await carry(5, c0, level.opt_pos("pots", o))
	check(ok(c0) and c0.item["paint"] == level.pot_paints[o] and c0 in level.loose, "a critter in a paint pot: it comes out %s" % level.pot_paints[o])
	check(ok(level.shelf[j]) and level.shelf[j] != c0 and level.looks(level.shelf[j].item) == level.deal["shelf"][j],
		"its shelf place gets the same critter back")
	# The hat stand.
	var c1 = level.shelf[1]
	var h: String = level.HATS[0] if c1.item["hat"] != level.HATS[0] else level.HATS[1]
	await carry(5, c1, level.opt_pos("hats", level.HATS.find(h)))
	check(ok(c1) and c1.item["hat"] == h, "a critter on a peg: it wears the %s hat" % h)
	# The playground.
	await carry(5, c0, level.toy_pos("park"))
	check(c0 in level.park and not c0 in level.loose, "a critter dropped in the playground stays there")
	await carry(5, c1, level.toy_pos("park"))
	await frames(40)
	c1.squish(0.0)
	await carry(5, c0, c0.position)
	check(c1.is_squishing(), "poke one in the playground: they all hop")
	var g: int = level.grow
	level._cheer([])   # (a wish comes true now: the kids' play above might well have fed these two in again)
	await wait_until(func(): return level.grow > g, 900)
	check(level.grow == g + 1 and c0 in level.park and ok(c0), "the playground keeps its critters when the hatchery grows")

	# An idle table: a fresh hatchery.
	level.restart()
	await frames(10)
	check(level.grow == 0 and level.toys.is_empty() and level.park.is_empty() and level.loose.is_empty() and level.hatches == 0,
		"restart: a fresh hatchery")
	level.queue_free()
	await frames(5)

	# 2 to 4 players: everything clear of everything, a cloud for each kid, and the wishes still come true.
	for players in [2, 3, 4]:
		Players.setup(players, PI / 2.0)
		level = load("res://scripts/play_make.gd").new()
		root.add_child(level)
		await frames(20)
		layout_ok(players)
		var good := true
		for n in 3:
			good = good and await play_wish()
		check(good and level.toys.size() == 3, "%d players: three wishes came true, all three toys came" % players)
		level.queue_free()
		await frames(5)
	Players.setup(1, PI / 2.0)
	print("play make checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
