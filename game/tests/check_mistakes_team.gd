extends SceneTree
## Check: game 10, "Spot the mistakes", team play with 2 to 4 players (the user, 24 Dec 2026: "both": pass to each
## other, and everyone has a part). Run from the game folder:
##   godot --headless --path . --script res://tests/check_mistakes_team.gd
## The label a kid needs is in a friend's tray; a label let go on open table stays there for anyone to carry on;
## each kid's light turns on when their part is done; the level ends (and in level 2 the robot learns again) only
## when every light is on, so one kid alone can't finish. 1 player: no labels, no lights. Seeded. Exits with code 1
## if a check fails.

const ROUNDS := 4

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait_until(cond: Callable, max_frames := 3000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## Waits `seconds` of game time.
func wait_for(seconds: float) -> void:
	var t0: float = level.time
	while level.time - t0 < seconds:
		await process_frame


func tap(pos: Vector2) -> void:
	for pressed in [true, false]:
		var e := InputEventScreenTouch.new()
		e.index = 1
		e.position = level.to_global(pos)
		e.pressed = pressed
		level._input(e)
	await frames(2)


func drag(from: Vector2, to: Vector2) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 2
	e.position = level.to_global(from)
	e.pressed = true
	level._input(e)
	await frames(2)
	for k in 8:
		var d := InputEventScreenDrag.new()
		d.index = 2
		d.position = level.to_global(from.lerp(to, (k + 1) / 8.0))
		level._input(d)
		await frames(1)
	var u := InputEventScreenTouch.new()
	u.index = 2
	u.position = level.to_global(to)
	u.pressed = false
	level._input(u)
	await frames(3)


func start(n: int) -> void:
	level.level_no = n
	level.stage = "play"
	level._start_level(n)
	await frames(2)


func seat_of_pet(i: int) -> int:
	return Players.seat_of(level.pet_pos(i))


func in_slice(p: Vector2, s: int) -> bool:
	return Players.seat_of(p) == s


## Where label c is needed: a pet (levels 1 and 3) or the wrong photo's label (level 2). INF if nowhere.
func target_of(c: Card) -> Vector2:
	var kind: String = c.item["kind"]
	if level.level_no == 2:
		for m in level.memory.size():
			if level.memory[m][0] == kind and level.memory[m][1] != kind:
				return level.mem_tag_pos(m)
		return Vector2.INF
	for i in level.parade.size():
		if level.parade[i] == kind and level.tags[i] != kind:
			return level.pet_pos(i)
	return Vector2.INF


## Team play: every label to what needs it, then every kid taps their pets not checked yet.
func play_team() -> void:
	if level.level_no == 2:
		for i in level.parade.size():
			await tap(level.pet_pos(i))
	for c in level.labels.duplicate():
		var to := target_of(c)
		if to != Vector2.INF:
			await drag(c.position, to)
	for i in level.parade.size():
		if not level.checked.has(i):
			await tap(level.pet_pos(i))


## One kid alone (seat s): only touches that start and end in their own slice.
func play_alone(s: int) -> void:
	for c in level.labels.duplicate():
		var to := target_of(c)
		if to != Vector2.INF and in_slice(c.position, s) and in_slice(to, s):
			await drag(c.position, to)
	for i in level.parade.size():
		if seat_of_pet(i) == s:
			await tap(level.pet_pos(i))


func _initialize() -> void:
	seed(1000)
	Engine.time_scale = 4.0
	BeltLevel.shared_turn = 0.0

	Players.reset()
	level = load("res://scripts/game_mistakes.gd").new()
	root.add_child(level)
	await frames(5)
	check(not level.multi() and level.labels.is_empty() and level.lights().size() == 1,
		"1 player: no labels to carry, no team lights; it plays as before")
	level.queue_free()
	await frames(2)

	for np in [2, 3, 4]:
		Players.setup(np, PI / 2.0)
		level = load("res://scripts/game_mistakes.gd").new()
		root.add_child(level)
		await frames(5)

		# Level 1: the label a kid needs is in the next kid's tray.
		var friends := true
		for r in ROUNDS:
			await start(1)
			for c in level.labels:
				var to := target_of(c)
				var held_by: int = Players.seat_of(level.label_home[c])
				# useful to someone, and its holder has no wrong pet of that kind (so it must be passed)
				var own_need := false
				for i in level.parade.size():
					if level.parade[i] == c.item["kind"] and level.tags[i] != level.parade[i] and seat_of_pet(i) == held_by:
						own_need = true
				if to == Vector2.INF or own_need:
					friends = false
					print("   label %s held by seat %d (own need %s)" % [c.item["kind"], held_by, own_need])
		check(friends, "%d players, level 1: every label a kid needs is in a friend's tray" % np)

		# One kid alone can't finish: only seat 0's own taps and drags.
		await start(1)
		await play_alone(0)
		await wait_for(level.SETTLE * 3.0)
		check(level.stage == "play" and not level.all_lit(), "%d players, level 1: one kid alone can't end the level" % np)
		var lit: Array = level.lights()
		check(lit.slice(1).all(func(v): return not v), "%d players: the other kids' lights are still off" % np)

		# Passing: a friend puts the label down in the middle; it stays; the kid who needs it carries it on.
		await start(1)
		var c: Card = null
		var need := -1
		for l in level.labels:
			for i in level.parade.size():
				if level.parade[i] == l.item["kind"] and level.tags[i] != l.item["kind"]:
					c = l
					need = i
		var mid: Vector2 = BeltLevel.CENTRE.lerp(level.pet_pos(need), 0.5)
		await drag(c.position, mid)
		await frames(20)
		check(c in level.resting and c.state == "rest" and c.position.distance_to(mid) < 120.0 and c in level._grabbable(),
			"%d players: a label let go on open table stays near there, for anyone to pick up" % np)
		check(level._keep_off(c).all(func(o): return c.target_pos.distance_to(o[0]) >= o[1] + level.LABEL_R - 0.5),
			"%d players: ...clear of the pets, tags, trays, photos and the robot" % np)
		await drag(c.position, level.pet_pos(need))
		check(level.tags[need] == level.parade[need] and level.checked.has(need) and not level.labels.has(c),
			"%d players: carried on to the pet that needs it, it puts the tag right" % np)

		# Home: let go by its tray place, or off the table, a label goes home.
		await start(1)
		var h: Card = level.labels[0]
		var home: Vector2 = level.label_home[h]
		await drag(h.position, home + Vector2(20, 0).rotated(randf() * TAU))
		check(h.state == "home" and h.target_pos == home, "%d players: let go by its tray place, a label goes home" % np)
		await drag(h.position, BeltLevel.CENTRE + (home - BeltLevel.CENTRE).normalized() * 530.0)
		check(h.state == "home" and h.target_pos == home, "%d players: let go off the table, it goes home" % np)
		# A label on a pet that doesn't need it: the pet stays as it was, and the label rests clear of it.
		var right := -1
		for i in level.parade.size():
			if level.tags[i] == level.parade[i] and level.parade[i] != h.item["kind"]:
				right = i
		await drag(h.position, level.pet_pos(right))
		check(level.tags[right] == level.parade[right] and h in level.resting
			and h.target_pos.distance_to(level.pet_pos(right)) >= level.PET_R + level.LABEL_R,
			"%d players: a label on a pet that doesn't need it rests beside it" % np)

		# The robot waits for every light: all done but one right pet unchecked.
		var left := -1
		await start(1)
		for l in level.labels.duplicate():
			await drag(l.position, target_of(l))
		for i in level.parade.size():
			if not level.checked.has(i):
				if left < 0 and seat_of_pet(i) == np - 1:
					left = i
					continue
				await tap(level.pet_pos(i))
		await wait_for(level.SETTLE * 3.0)
		check(left >= 0 and level.stage == "play" and not level.lights()[np - 1] and level.lights().slice(0, np - 1).all(func(v): return v),
			"%d players: with one kid's pet still to check, their light is off and the level waits" % np)
		await tap(level.pet_pos(left))
		check(level.all_lit(), "%d players: checked, every light is on" % np)
		check(await wait_until(func(): return level.stage == "level_done", 600), "%d players: ...and only then the level ends" % np)

		# Level 2: the fixed photo waits for every light before the robot learns again.
		await start(2)
		var wrong := range(level.parade.size()).filter(func(i): return level.tags[i] != level.parade[i])
		var last: int = wrong[0]
		for i in level.parade.size():
			if i != last:
				await tap(level.pet_pos(i))
		for l in level.labels.duplicate():
			await drag(l.position, target_of(l))
		await wait_for(level.SETTLE * 2.0)
		check(level.relearn and level.mistakes() > 0 and level.stage == "play",
			"%d players, level 2: the photo is fixed, but the robot waits for every kid to check their pets" % np)
		await tap(level.pet_pos(last))
		check(await wait_until(func(): return level.mistakes() == 0, 100), "%d players, level 2: every light on, the robot learns again and gets every pet right" % np)
		check(await wait_until(func(): return level.stage == "level_done", 600), "%d players, level 2: won" % np)
		var tapped_label := true
		for r in ROUNDS:
			await start(2)
			for m in level.memory.size():
				await tap(level.mem_tag_pos(m))
			tapped_label = tapped_label and level.memory.any(func(mm): return mm[0] != mm[1])
		check(tapped_label, "%d players, level 2: tapping a photo's label doesn't change it (it needs the label card)" % np)

		# Level 3: tapping a "?" makes its label glow in a friend's tray; given, it teaches the robot.
		await start(3)
		var ask: int = level.tags.find("?")
		await tap(level.pet_pos(ask))
		var kind: String = level.parade[ask]
		var lab: Array = level.labels.filter(func(l): return l.item["kind"] == kind)
		check(level.wants.has(kind) and lab.size() == 1, "%d players, level 3: tapping a \"?\" asks for its label (it glows)" % np)
		var owners := range(level.parade.size()).filter(func(i): return level.parade[i] == kind).map(func(i): return seat_of_pet(i))
		check(owners.size() == np or not Players.seat_of(lab[0].position) in owners,
			"%d players, level 3: the label is with a friend who has no pet like it" % np)
		await drag(lab[0].position, level.pet_pos(ask))
		check(level.tags[ask] == kind and range(level.parade.size()).all(func(i): return level.parade[i] != kind or level.tags[i] == kind),
			"%d players, level 3: given, the robot learns it (and gets the other one like it right too)" % np)

		# Every level can be won, round after round.
		var won := {1: 0, 2: 0, 3: 0}
		for r in ROUNDS:
			for n in [1, 2, 3]:
				await start(n)
				await play_team()
				if await wait_until(func(): return level.stage != "play", 400):
					won[n] += 1
		check(won.values().all(func(v): return v == ROUNDS), "%d players: every level won by team play, %d rounds each %s" % [np, ROUNDS, won])
		level.queue_free()
		await frames(2)

	Players.reset()
	print("game 10 team checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
