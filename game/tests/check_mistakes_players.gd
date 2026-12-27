extends SceneTree
## Check: game 10, "Spot the mistakes", with 1 to 4 players (docs/PLAYERS-PLAN.md). Run from the game folder:
##   godot --headless --path . --script res://tests/check_mistakes_players.gd
## 1 player: the pets walk round as before. 2 to 4: the pets are dealt round the kids (each kid's corner the same:
## pets either side of their label tray, tags inside their own slice, upright for them, the mistakes spread round,
## nothing overlapping), and every level can be won by team play (labels carried to the pets or photo that need
## them, every kid checking their pets). More team play: check_mistakes_team.gd. Seeded. Exits with code 1 if a
## check fails.

const ROUNDS := 12

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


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


## Team play: every label to what needs it, then every kid taps their pets not checked yet.
func play_team() -> void:
	if level.level_no == 2:
		for i in level.parade.size():
			await tap(level.pet_pos(i))
	for c in level.labels.duplicate():
		var kind: String = c.item["kind"]
		var to := Vector2.INF
		if level.level_no == 2:
			for m in level.memory.size():
				if level.memory[m][0] == kind and level.memory[m][1] != kind:
					to = level.mem_tag_pos(m)
		else:
			for i in level.parade.size():
				if level.parade[i] == kind and level.tags[i] != kind:
					to = level.pet_pos(i)
					break
		if to != Vector2.INF:
			await drag(c.position, to)
	for i in level.parade.size():
		if not level.checked.has(i):
			await tap(level.pet_pos(i))


func tap(pos: Vector2) -> void:
	for pressed in [true, false]:
		var e := InputEventScreenTouch.new()
		e.index = 1
		e.position = level.to_global(pos)
		e.pressed = pressed
		level._input(e)
	await frames(2)


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait_until(cond: Callable, max_frames := 6000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


func wrong_pets() -> Array:
	var out := []
	for i in level.parade.size():
		if level.tags[i] != level.parade[i]:
			out.append(i)
	return out


func start(n: int) -> void:
	level.level_no = n
	level.stage = ""
	level._start_level(n)
	await frames(1)


func seat_of_pet(i: int) -> int:
	return Players.seat_of(level.pet_pos(i))


## The dealt layout of the open level, for np players: true if it is fair and tidy.
func layout_ok(np: int) -> Array:
	var why := []
	var per := []
	var wrong_per := []
	for s in np:
		per.append(0)
		wrong_per.append(0)
	for i in level.parade.size():
		var s := seat_of_pet(i)
		per[s] += 1
		if level.tags[i] != level.parade[i]:
			wrong_per[s] += 1
		if Players.seat_of(level.tag_pos(i)) != s:
			why.append("tag %d not in its pet's slice" % i)
		if not is_equal_approx(level.up_at(level.pet_pos(i)), Players.facing(s)):
			why.append("pet %d not upright for its kid" % i)
		for j in level.parade.size():
			if j > i and level.pet_pos(i).distance_to(level.pet_pos(j)) < level.PET_R * 2.0 + 20.0:
				why.append("pets %d and %d too close" % [i, j])
	# Trays at each seat, labels inside a tray, nothing on top of anything else.
	var things := []   # [where, radius, what]
	for i in level.parade.size():
		things.append([level.pet_pos(i), level.PET_R, "pet %d" % i])
		things.append([level.tag_pos(i), level.TAG_SIZE, "tag %d" % i])
	for s in np:
		things.append([level.tray_pos(s), level.TRAY_DEPTH, "tray %d" % s])
		things.append([Players.light_pos(s, level.LIGHT_AT), Players.LIGHT_R, "light %d" % s])
		if Players.seat_of(level.tray_pos(s)) != s:
			why.append("tray %d not at its kid's seat" % s)
	for a in HomeButton.SPOT_ANGLES:
		things.append([BeltLevel.CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R, "house"])
	for a in things.size():
		for b in range(a + 1, things.size()):
			if (things[a][0] as Vector2).distance_to(things[b][0]) < things[a][1] + things[b][1] + 4.0:
				why.append("%s and %s overlap" % [things[a][2], things[b][2]])
	var per_tray := {}
	for c in level.labels:
		var s := Players.seat_of(c.position)
		per_tray[s] = per_tray.get(s, 0) + 1
		if c.position.distance_to(level.tray_pos(s)) > level.TRAY_HALF:
			why.append("a label outside its tray")
		for i in level.parade.size():
			if c.position.distance_to(level.pet_pos(i)) < level.PET_R + level.LABEL_R:
				why.append("a label on pet %d" % i)
	if per_tray.values().any(func(v): return v > 2):
		why.append("more than 2 labels in a tray %s" % [per_tray])
	if per.max() - per.min() > 1:
		why.append("pets not shared evenly %s" % [per])
	if wrong_per.max() - wrong_per.min() > 1:
		why.append("mistakes not spread %s" % [wrong_per])
	return why


func _initialize() -> void:
	seed(1010)
	Engine.time_scale = 4.0
	BeltLevel.shared_turn = 0.0
	Players.reset()
	level = load("res://scripts/game_mistakes.gd").new()
	root.add_child(level)
	await frames(5)
	check(not level.multi(), "1 player: no dealing, the pets walk round as before")
	var t0: float = level.turn
	await frames(20)
	check(level.turn > t0, "1 player: the parade walks")
	level.queue_free()
	await frames(2)

	for np in [2, 3, 4]:
		Players.setup(np, PI / 2.0)
		level = load("res://scripts/game_mistakes.gd").new()
		root.add_child(level)
		await frames(5)
		for n in [1, 2, 3]:
			var problems := []
			for r in ROUNDS:
				await start(n)
				problems.append_array(layout_ok(np))
			check(problems.is_empty(), "%d players, level %d: %d rounds dealt fairly, each kid's pets and tray in their slice, upright, nothing overlapping%s" %
				[np, n, ROUNDS, "" if problems.is_empty() else " " + str(problems.slice(0, 3))])
		var where: Array = range(level.parade.size()).map(func(i): return level.pet_pos(i))
		await frames(30)
		check(range(level.parade.size()).all(func(i): return level.pet_pos(i) == where[i]), "%d players: the pets stay put (no walking)" % np)

		# Play a whole game by team play.
		level.restart()
		await frames(3)
		await play_team()
		check(await wait_until(func(): return level.stage == "level_done"), "%d players: level 1 won" % np)
		check(await wait_until(func(): return level.level_no == 2 and level.stage == "play"), "%d players: level 2 starts" % np)
		await play_team()
		check(await wait_until(func(): return level.stage == "level_done"), "%d players: level 2 won" % np)
		check(await wait_until(func(): return level.level_no == 3 and level.stage == "play"), "%d players: level 3 starts" % np)
		await play_team()
		check(await wait_until(func(): return level.stage == "done"), "%d players: level 3 won, the game is done" % np)
		level.queue_free()
		await frames(2)

	Players.reset()
	print("game 10 players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
