extends SceneTree
## Check: world 10, "Pet show", as a play space (scripts/play_mistakes.gd). The parade walks from the start; kids check
## tags, answer the robot's "?", fix its wrong photos; each wish comes true and the show grows (a new look, the rosette
## box, the brush, the show jump); the toys work; a messy kid can't get it stuck; restart; and it never stalls, alone
## or with 2 to 4 players. Run from the game folder:
##   godot --headless --path . --script res://tests/check_play_mistakes.gd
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


func tap(pos: Vector2) -> void:
	touch(7, pos, true)
	touch(7, pos, false)
	await frames(4)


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
	await frames(20)


## Nothing over the show jump (a tap there would pet the pet passing over it).
func jump_clear() -> bool:
	return level.choices.is_empty() and range(level.pets.size()).all(
		func(i): return level.pet_pos(i).distance_to(level.jump_pos()) > 80.0 and level.tag_pos(i).distance_to(level.jump_pos()) > 80.0)


func ready_pet(i: int) -> bool:
	return level.pets[i]["in"] >= 1.0


## One helpful move a kid would make for the wish now. Returns whether there was one.
func help_once() -> bool:
	for i in level.choices:
		var k: int = level.choices[i]["opts"].find(level.pets[i]["kind"])
		await tap(level.option_pos(i, k))
		return true
	match level.wish_type:
		"check":
			for i in level.pets.size():
				if ready_pet(i) and not level.pets[i]["checked"]:
					await tap(level.pet_pos(i))
					return true
		"ask":
			for i in level.pets.size():
				if ready_pet(i) and level.tags[i] == "?":
					await tap(level.pet_pos(i))
					return true
		"photo":
			for i in level.pets.size():   # spot it on the pet first, as a kid would
				var j: int = level.used[i]
				if ready_pet(i) and j >= 0 and level.photos[j]["robot_wrong"] and level.pets[i]["mark"] != "spotted":
					await tap(level.pet_pos(i))
					return true
			for j in level.photos.size():
				if level.photos[j]["robot_wrong"] and level.photos[j]["fly_t"] >= 1.0:
					await tap(level.label_pos(j))
					return true
	return false


## Plays until the wish comes true and the show has grown. Returns whether it grew.
func play_wish() -> bool:
	var was: int = level.grow
	for guard in 600:
		if level.grow > was:
			return true
		var did := false
		if level.play == "play":
			did = await help_once()
		if not did:
			await frames(10)
	return level.grow > was


## A messy kid: random taps on pets, wrong picture choices, photo labels turned to wrong names.
func mess(n: int) -> void:
	for step in n:
		var r := randi() % 3
		if not level.choices.is_empty():
			var i: int = level.choices.keys()[0]
			var opts: Array = level.choices[i]["opts"]
			var k := randi() % opts.size()
			await tap(level.option_pos(i, k))
		elif r == 0 and not level.photos.is_empty():
			var j: int = randi() % level.photos.size()
			if level.photos[j]["fly_t"] >= 1.0:
				await tap(level.label_pos(j))
		else:
			await tap(level.pet_pos(randi() % level.pets.size()))


func _initialize() -> void:
	Engine.time_scale = 8.0
	seed(11)
	Players.setup(1, PI / 2.0)
	level = load("res://scripts/play_mistakes.gd").new()
	root.add_child(level)
	await frames(30)
	check(level.pets.size() == 7 and level.grow == 0 and level.toys.is_empty(), "it opens with 7 pets on parade and no toys yet")
	check(level.wish_type == "check" and level.wish_total == 4, "the first wish: check my tags (4 dots)")
	var wrong := 0
	for i in level.pets.size():
		if level.tags[i] != level.pets[i]["kind"]:
			wrong += 1
	check(wrong >= 1, "the robot has made %d mistake(s) from its photos" % wrong)
	var t0: float = level.turn
	await frames(30)
	check(level.turn != t0, "the parade walks from the start")
	var hand: Dictionary = level._tutorial_move()
	check(level._tutorial_on() and hand.has("at"), "the hint hand shows tapping a pet")

	# A tap on a pet: a hop, and a check (right: tick; wrong look-alike: fixed and a new photo).
	var wi := -1
	for i in level.pets.size():
		if level.tags[i] != level.pets[i]["kind"] and level.tags[i] != "?":
			wi = i
			break
	if wi >= 0:
		var photos_before: int = level.photos.size()
		var spotted: bool = level.used[wi] >= 0 and level.photos[level.used[wi]]["kind"] == level.pets[wi]["kind"]
		await tap(level.pet_pos(wi))
		check(level.pets[wi]["hop_at"] > 0.0 and level.pets[wi]["checked"], "a tapped pet hops and is checked")
		if spotted:
			check(level.pets[wi]["mark"] == "spotted", "a wrong tag from a wrongly named photo is spotted")
		else:
			check(level.tags[wi] == level.pets[wi]["kind"] and level.photos.size() >= mini(photos_before + 1, level.MEM_MAX),
				"a wrong tag from a look-alike photo is fixed, and the robot keeps a photo of it")
		check(level.wish_done == 1, "checking a pet fills a dot")
	check(not level._guide_taught() or level._tutorial_move().is_empty(), "after the first step, the hand waits")

	# The wishes: five in a row, the show growing each time.
	var types := [level.wish_type]
	var looks := [level.look]
	for w in 5:
		if w == 1:
			await mess(14)   # a messy kid first: wrong answers, wrong names; it must still come true
		var grew := await play_wish()
		check(grew, "wish %d (%s) came true" % [w + 1, types[-1]])
		if not grew:
			break
		types.append(level.wish_type)
		looks.append(level.look)
		check(level.wish_done == 0 and level.play == "play" and level.wish_type != types[-2],
			"then a new wish (%s), not the same as the last" % level.wish_type)
		await frames(5)
		if w == 0:
			check(level.toys.has("rosettes") and level.rosettes.size() == 3, "after the first wish: the rosette box")
		if w == 1:
			check(level.toys.has("brush") and level.brush != null, "after the second wish: the brush")
		if w == 2:
			check(level.toys.has("jump"), "after the third wish: the show jump")
	check("ask" in types and "photo" in types and "check" in types, "every kind of wish came: %s" % [types])
	check(looks[0] != looks[1] and looks[1] != looks[2], "the show changes look as it grows: %s" % [looks])

	# The rosettes: one carried to a pet, it wears it (and the box fills again); dropped elsewhere, it goes home.
	await wait_until(func(): return level.play == "play" and range(level.pets.size()).all(func(i): return ready_pet(i)), 600)
	var r = level.rosettes[0]
	await carry(2, r, level.pet_pos(0))
	check(level.pets[0]["rosette"] >= 0, "a rosette carried to a pet: it wears it")
	check(await wait_until(func(): return level.rosettes.size() == 3, 300), "a new rosette comes to the box")
	r = level.rosettes[0]
	var home: Vector2 = level.rosette_home(r.item["home"])
	await carry(2, r, level.CENTRE + Vector2(0, 120))
	await frames(30)
	check(r.position.distance_to(home) < 10.0, "a rosette let go elsewhere glides home")

	# The brush: carried over a pet, the pet shines.
	var b = level.brush
	touch(3, b.position, true)
	for f in 20:
		drag(3, b.position.lerp(level.pet_pos(1), 0.3))
		await process_frame
	for f in 10:
		drag(3, level.pet_pos(1))
		await process_frame
	check(level.time - level.pets[1]["shine_at"] < 1.0, "the brush over a pet: it shines")
	touch(3, level.pet_pos(1), false)
	await frames(40)
	check(b.position.distance_to(level.slot_pos(level.toy_slot("brush"))) < 10.0, "the brush goes back to its mat")

	# The jump: a tap raises it; a pet walking over it hops.
	await wait_until(jump_clear, 4000)
	await tap(level.jump_pos())
	check(level.time - level.jump_raised_at < 1.0, "a tap on the jump raises it")
	var hops := {}
	for i in level.pets.size():
		hops[i] = level.pets[i]["hop_at"]
	check(await wait_until(func(): return range(level.pets.size()).any(func(i): return level.pets[i]["hop_at"] > hops[i]), 4000),
		"a pet walking over the jump hops")

	# The pictures: every wish cloud state, and every pet's pictures, were queued early (early_pics) or made already.
	# (Headless runs make only a few stamps, so this checks they were asked for in time, not that they were drawn.)
	var queued := {}
	for pic in level._early:
		queued[pic[0]] = true
	var need: Array[String] = []
	for d in level.wish_total + 1:
		need.append(level._wish_key(d))
	for kind in level.show_kinds():
		need.append_array(["pmis pet " + kind, "mis photo " + kind, "pmis pick " + kind, level._tag_key(kind, level.TAG_SIZE)])
	var missing := need.filter(func(k): return not queued.has(k) and not Stamp.has(k))
	check(missing.is_empty(), "every picture of the wish and the pets was made early %s" % [missing])

	# An idle table: a fresh show.
	level.restart()
	await frames(10)
	check(level.grow == 0 and level.toys.is_empty() and level.rosettes.is_empty() and level.brush == null
		and level.wish_type == "check" and level.wish_done == 0, "restart: a fresh show")
	level.queue_free()
	await frames(5)

	# 2 to 4 players: the wishes still come true, and the toys stand apart from each other and the photos.
	for players in [2, 3, 4]:
		Players.setup(players, PI / 2.0)
		level = load("res://scripts/play_mistakes.gd").new()
		root.add_child(level)
		await frames(20)
		var ok := true
		for w in 2:
			ok = ok and await play_wish()
		check(ok, "%d players: two wishes came true" % players)
		var spots: Array = level.photo_slots()
		var apart: bool = level.toy_slot("rosettes") != level.toy_slot("brush") and not spots.has(level.toy_slot("brush")) \
			and not spots.has(level.toy_slot("rosettes")) and spots.size() == level.MEM_MAX
		check(apart and level.toys.has("brush"), "%d players: rosette box and brush in their own places" % players)
		level.queue_free()
		await frames(5)
	print("play mistakes checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
