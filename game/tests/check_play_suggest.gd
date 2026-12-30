extends SceneTree
## Check: world 14 as a play space (scripts/play_suggest.gd). Kids put food on mats, nibble it, say yes and no to the
## robot's suggestions; the robot learns; each wish comes true and the picnic grows (basket, jug, friends, ants, kite);
## the toys work; the first step is shown and later hints wait; restart; it never gets stuck, alone or with 2 to 4
## players. Run from the game folder:
##   godot --headless --path . --script res://tests/check_play_suggest.gd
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


func tap(at: Vector2) -> void:
	touch(7, at, true)
	touch(7, at, false)
	await frames(3)


## Carries `card` to `to` with finger i (the level isn't turned, so level and screen places are the same).
func carry(i: int, card, to: Vector2) -> void:
	await wait_until(func(): return not is_instance_valid(card) or (card.position.distance_to(card.target_pos) < 8.0
		and level._grabbable().has(card)), 600)
	if not is_instance_valid(card) or not level._grabbable().has(card):
		return
	touch(i, card.position, true)
	drag(i, card.position.lerp(to, 0.5))
	await frames(2)
	drag(i, to)
	await frames(3)
	touch(i, to, false)
	await frames(10)


func food_of(pick: Callable):
	for c in level.foods:
		if is_instance_valid(c) and not c.tweened and pick.call(c.item["kind"]):
			return c
	return null


## One move of a kid playing for the wish: a suggestion that fits onto its mat, one that doesn't back to the robot;
## a mat with nothing of the wish gets a food of the wish from the cloth. Returns whether it did something.
func play_move() -> bool:
	for i in level.mats.size():
		var t = level.mats[i]["tip"]
		if t != null and is_instance_valid(t) and not t.tweened and t.position.distance_to(t.target_pos) < 8.0:
			if level.fits(t.item["kind"]):
				await carry(3, t, level.mat_pos(i))
			else:
				await carry(3, t, level.CENTRE + Vector2(20, 10))
			return true
	for i in level.mats.size():
		var m: Dictionary = level.mats[i]
		if (Players.count > 1 or i == level.hint_mat()) and not (m["likes"] as Array).any(level.fits):
			var have: Array = level.kinds_on(i)
			var f = food_of(func(k): return level.fits(k) and not k in have)
			if f != null:
				await carry(3, f, level.mat_pos(i))
				return true
	return false


func play_wish() -> bool:
	var was: int = level.grow
	for guard in 500:
		if level.grow > was:
			return true
		var did := false
		if level.play == "play":
			did = await play_move()
		if not did:
			await frames(10)
	return level.grow > was


func _initialize() -> void:
	Engine.time_scale = 8.0
	seed(14)
	Players.setup(1, PI / 2.0)
	level = load("res://scripts/play_suggest.gd").new()
	root.add_child(level)
	await frames(10)
	check(level.foods.size() == 8 and level.mats.size() == 4, "the picnic is out: 8 foods on plates, 4 mats")
	check(level.toys.is_empty() and level.grow == 0 and level.cat in level.CATS, "no toys yet; the robot wishes for %s food" % level.cat)
	var fit_kinds: Array = level.CATS[level.cat]
	check(fit_kinds.all(func(k): return k in level.edge), "every food of the wish is on the cloth")
	await wait_until(func(): return not level.talk.reading(), 1500)
	var hand: Dictionary = level._tutorial_move()
	check(level._tutorial_on() and hand.has("card") and level.mat_at(hand["to"]) == level.hint_mat(),
		"the first step is shown: a food onto the bottom mat")

	# A food onto the mat: the robot suggests one more beside it.
	var bm: int = level.hint_mat()
	var f = food_of(func(k): return level.fits(k))
	var fk: String = f.item["kind"]
	await carry(1, f, level.mat_pos(bm))
	check(level.kinds_on(bm) == [fk] and fk in level.mats[bm]["likes"], "a food put on the mat: the robot notes it's liked")
	check(level.foods.all(func(c): return is_instance_valid(c) and not c.tweened), "its plate gets a fresh food")
	check(await wait_until(func(): return level.mats[bm]["tip"] != null, 600), "the robot suggests one more beside the mat")
	var t = level.mats[bm]["tip"]
	check(t.target_pos.distance_to(level.tip_pos(bm)) < 1.0 and t.target_pos.distance_to(level.CENTRE + WishCloud.AT) > 110.0,
		"the suggestion sits beside its mat, clear of the wish cloud")
	var tk: String = t.item["kind"]
	var most := ""
	for k in level.edge_kinds():
		if k != fk and (most == "" or level.alike(k, fk) > level.alike(most, fk)):
			most = k
	check(tk == most, "it suggests the food most like what's on the mat (%s for %s)" % [tk, fk])

	# Yes, please.
	var yes_before: int = level.yes
	await carry(1, t, level.mat_pos(bm))
	check(level.yes == yes_before + 1 and level.mats[bm]["hearts"] == 1 and tk in level.kinds_on(bm), "yes, please: on the mat, a heart")
	# No, thanks: the robot learns and doesn't push it again straight away.
	check(await wait_until(func(): return level.mats[bm]["tip"] != null, 600), "the next suggestion comes")
	hand = level._tutorial_move()
	check(hand.get("to", Vector2.ZERO) == level.CENTRE, "the guided round shows handing one back (no, thanks)")
	t = level.mats[bm]["tip"]
	var nk: String = t.item["kind"]
	await carry(1, t, level.CENTRE + Vector2(15, 0))
	check(nk in level.mats[bm]["no"] and level._said_no(), "no, thanks: the robot remembers %s on the mat's edge" % nk)
	check(await wait_until(func(): return level.mats[bm]["tip"] != null, 600) and level.mats[bm]["tip"].item["kind"] != nk,
		"and suggests something else next")
	check(level._guide_taught(), "the guided round is done after a yes and a no")
	level.goal_at = level.time
	check(level._tutorial_move().is_empty(), "after it, no hint while kids are busy")
	level.goal_at = level.time - level.HINT_WAIT - 1.0
	check(not level._tutorial_move().is_empty(), "a hint after %d s with no progress" % int(level.HINT_WAIT))

	# A nibble: three taps on a food on the mat and it's eaten.
	var on_mat = level.mats[bm]["cards"][0]
	await tap(on_mat.position)
	check(on_mat.item.get("bites", 0) == 1, "a tap on a food on the mat: a nibble")
	await tap(on_mat.position)
	await tap(on_mat.position)
	check(not on_mat in level.mats[bm]["cards"], "three nibbles: eaten up")

	# A food let go on the grass stays there.
	f = food_of(func(k): return true)
	var grass: Vector2 = level.CENTRE + Vector2(-60, 200)
	await carry(2, f, grass)
	check(f in level.resting and f.target_pos.distance_to(grass) < 2.0, "a food let go on the grass stays there")

	# Five wishes in a row, the picnic growing each time.
	var cats := [level.cat]
	var looks := [level.look]
	for w in 5:
		var grew := await play_wish()
		check(grew, "wish %d (%s, %d dots) came true" % [w + 1, cats[-1], level.NEED[w]])
		if not grew:
			break
		cats.append(level.cat)
		looks.append(level.look)
		var toy: String = level.TOYS_IN_ORDER[w]
		check(level.toys.has(toy), "after wish %d: %s" % [w + 1, toy])
		check(level.wish == 0 and level.mats.all(func(d): return d["likes"].is_empty()) and level.CATS[level.cat].all(func(k): return k in level.edge),
			"a new picnic for %s, with all its foods on the cloth" % level.cat)
		if w == 0:
			# The basket: a tap, a food hops out onto the grass; it can go on a mat; dropped on the basket it goes in.
			await frames(40)
			var n: int = level.extras.size()
			await tap(level.toys["basket"]["pos"])
			check(level.extras.size() == n + 1, "a tap on the basket: a food hops out")
			var e = level.extras[-1]
			await carry(4, e, level.mat_pos(bm))
			check(not e in level.extras and e in level.mats[bm]["cards"], "the basket's food goes on a mat")
			f = food_of(func(k): return true)
			await carry(4, f, level.toys["basket"]["pos"])
			check(not f in level.foods and level.foods.all(is_instance_valid), "food dropped on the basket is packed away (the plate refills)")
		if w == 1:
			# The jug: a tap pours a glass; to the robot it's drunk; let go on the grass it stays.
			await frames(40)
			await tap(level.toys["jug"]["pos"])
			check(await wait_until(func(): return level.glasses.size() == 1, 600), "a tap on the jug pours a glass of lemonade")
			await carry(4, level.glasses[0], level.CENTRE + Vector2(0, 20))
			check(level.glasses.is_empty(), "lemonade for the robot: it drinks it")
			await tap(level.toys["jug"]["pos"])
			await wait_until(func(): return level.glasses.size() == 1, 600)
			var g = level.glasses[0]
			await carry(4, g, level.CENTRE + Vector2(170, -60))
			check(g in level.glasses and g.target_pos.distance_to(level.CENTRE + Vector2(170, -60)) < 2.0, "a glass let go on the grass stays")
			await carry(4, g, level.mat_pos(bm))
			check(level.glasses.is_empty(), "lemonade for a mat: drunk")
		if w == 2:
			check(level.friends_on and level.friends.size() == 4, "pet friends with their picnics")
			# People like you: a mat sharing a friend's likes is suggested what the friend liked.
			var fr: Dictionary = level.friends[0]
			var mi: int = (bm + 2) % level.mats.size()
			level.mats[mi]["likes"].assign([fr["likes"][0], fr["likes"][1]])
			var sug: String = level.suggestion(mi)
			check(level.mats[mi]["via"] != "" and level.mats[mi]["from"] >= 0, "people like you: the idea for %s came from a %s" % [sug, level.mats[mi]["via"]])
			level.mats[mi]["likes"].clear()
			await tap(level.friend_pos(0))
			check(level.pet_hop.has(0), "a tap on a pet friend: it hops")
		if w == 3:
			f = food_of(func(k): return true)
			await carry(2, f, level.CENTRE + Vector2(-190, 90))
			check(await wait_until(func(): return level.ants["state"] == "carry", 1500), "ants come for a food left on the grass")
			check(await wait_until(func(): return level.ants["state"] in ["leave", "off"] and not f in level.resting, 1500)
				and is_instance_valid(f) and f.target_pos.distance_to(level.food_pos(level.foods.find(f))) < 2.0, "and carry it home to its plate")
		if w == 4:
			await tap(level.toys["kite"]["pos"])
			check(level.toys["kite"]["loop"] >= 0.0, "a tap on the kite: a loop")
			var kp: Vector2 = level.toys["kite"]["pos"]
			check(range(level.mats.size()).all(func(i): return level.mat_pos(i).distance_to(kp) > 130.0), "the kite flies clear of the mats")
	check(cats[0] != cats[1] and cats[1] != cats[2] and cats[2] != cats[3], "each wish a different kind of food: %s" % [cats])
	check(looks[0] != looks[1] and looks[1] != looks[2], "the picnic changes look as it grows: %s" % [looks])

	# An idle table: a fresh picnic.
	level.restart()
	await frames(10)
	check(level.grow == 0 and level.toys.is_empty() and level.glasses.is_empty() and level.extras.is_empty() and not level.friends_on
		and level.mats.all(func(d): return d["cards"].is_empty()), "restart: a fresh picnic")
	level.queue_free()
	await frames(5)

	# 2 to 4 players: a mat at every seat, the toys clear of the mats, and the wishes still come true.
	for players in [2, 3, 4]:
		Players.setup(players, PI / 2.0)
		level = load("res://scripts/play_suggest.gd").new()
		root.add_child(level)
		await frames(10)
		var ok := true
		for w in 2:
			ok = ok and await play_wish()
		check(ok and level.mats.size() == players, "%d players: two wishes came true" % players)
		var clear := true
		for toy in ["basket", "jug"]:
			for i in level.mats.size():
				if level.mat_pos(i).distance_to(level.toys[toy]["pos"]) < 140.0 or level.tip_pos(i).distance_to(level.toys[toy]["pos"]) < 90.0:
					clear = false
		check(clear and level.toys.size() == 2, "%d players: basket and jug stand clear of the mats and suggestions" % players)
		level.queue_free()
		await frames(5)
	print("play suggest checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
