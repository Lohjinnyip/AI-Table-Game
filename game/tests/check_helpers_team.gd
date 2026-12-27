extends SceneTree
## Check: game 9, "Tiny helpers", team play with 2 to 4 players (the user, 24 Dec 2026: "both": everyone has a part,
## and kids pass things to each other). Run from the game folder:
##   godot --headless --path . --script res://tests/check_helpers_team.gd
## Levels 1–2: each kid's light; the vehicle only goes when every light is on, so one fast kid can't end a level alone;
## changing a wire puts its kid's light out; a vehicle that goes wrong puts every light out. Level 3: a vehicle to fix
## parks by a kid (in turn), and is carried to the gate of its right home, often on another kid's pad: let go in the
## middle on the way, it stays there. Seeded. Exits with code 1 if a check fails.

var failed := 0
var level: Node2D


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok:
		failed += 1


func touch(pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 1
	e.position = level.to_global(pos)
	e.pressed = pressed
	level._input(e)


func drag(pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = 1
	e.position = level.to_global(pos)
	level._input(e)


func tap(pos: Vector2) -> void:
	touch(pos, true)
	touch(pos, false)
	await frames(2)


func carry(from: Vector2, to: Vector2) -> void:
	touch(from, true)
	await frames(1)
	for k in 6:
		drag(from.lerp(to, (k + 1) / 6.0))
		await frames(1)
	touch(to, false)
	await frames(3)


func frames(n: int) -> void:
	for f in n:
		await process_frame


func wait_until(cond: Callable, max_frames := 6000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## Game seconds.
func wait_s(s: float) -> void:
	var t0: float = level.time
	while level.time - t0 < s:
		await process_frame


func set_wire(h: String, i: int, want: int) -> void:
	for n in 4:
		if level.w[h][i] == want:
			return
		await tap(level.wire_spot(h, i))


func lights_on(seats: Array) -> void:
	for s in seats:
		await tap(level.light_pos(s))


func _initialize() -> void:
	seed(4242)
	Engine.time_scale = 4.0
	BeltLevel.shared_turn = 0.0
	for np in [2, 3, 4]:
		Players.setup(np, PI / 2.0)
		level = load("res://scripts/game_helpers.gd").new()
		root.add_child(level)
		await frames(5)
		var wings: int = level.INPUTS.find("wings")

		# Level 1, one fast kid: kid 1 sets every wire it can reach and taps its light. Nothing goes.
		for i in level.pad_inputs(0):
			await set_wire("sky", i, 1 if i == wings else 0)
		await lights_on([0])
		await wait_s(level.SHOW_SECONDS * 4.0)
		check(level.stage == "play" and level.parade_i == 1 and level.step == "show",
			"%d players, level 1: one kid alone (wires and light) can't end the level: the vehicle waits" % np)

		# Every wire right, every light but the last: still waiting.
		for i in level.INPUTS.size():
			await set_wire("sky", i, 1 if i == wings else 0)
		var all_but_last: Array = range(np - 1)
		await lights_on(all_but_last)
		await wait_s(level.SHOW_SECONDS * 4.0)
		check(level.parade_i == 1 and level.step == "show" and not level.parts_in[np - 1],
			"%d players, level 1: every wire right but one light out: the robot still waits" % np)

		# Changing a wire puts its own kid's light out, and only theirs.
		var other: int = level.owners[wings]
		var probe: int = level.pad_inputs(other).filter(func(i): return i != wings)[0] if level.pad_inputs(other).size() > 1 else wings
		await lights_on([other])
		var before: Array = level.parts_in.duplicate()
		await tap(level.wire_spot("sky", probe))
		var after: Array = level.parts_in.duplicate()
		var only_theirs: bool = not after[other]
		for s in np:
			if s != other:
				only_theirs = only_theirs and after[s] == before[s]
		check(only_theirs, "%d players: changing a wire puts that kid's light out, and only theirs" % np)
		await set_wire("sky", probe, 1 if probe == wings else 0)

		# Every light on: the parade runs and level 1 is won.
		await lights_on(range(np))
		check(level.parts_in.all(func(on): return on), "%d players: every kid tapped their light" % np)
		check(await wait_until(func(): return level.stage == "level_done"), "%d players: every light on, the parade runs and level 1 is won" % np)

		# Level 2: a vehicle that goes wrong puts every light out.
		check(await wait_until(func(): return level.level_no == 2 and level.stage == "play"), "%d players: level 2 starts" % np)
		await lights_on(range(np))
		check(await wait_until(func(): return level.parade_i > 1 or not level.parts_in.all(func(on): return on), 3000)
			and not level.parts_in.any(func(on): return on),
			"%d players, level 2: with no wires the first vehicle goes wrong, and every light goes out" % np)
		await set_wire("road", 0, 1)
		await set_wire("sky", 1, 1)
		await set_wire("sea", 3, 1)
		await lights_on([0])
		await wait_s(level.SHOW_SECONDS * 4.0)
		var waited: bool = level.stage == "play" and level.step == "show"
		await lights_on(range(np))
		check(waited and await wait_until(func(): return level.stage == "level_done"),
			"%d players, level 2: one light isn't enough; every light on and the wires right, it is won" % np)

		# Level 3: pass to each other.
		check(await wait_until(func(): return level.level_no == 3 and level.stage == "play"), "%d players: level 3 starts" % np)
		check(level.gate_spots().size() >= 3, "%d players, level 3: the home gates are dealt round the kids" % np)
		var parked_ok := true
		var stayed_ok := true
		var passes := 0
		var gate_elsewhere := true
		var fixes := 0
		while level.stage == "play" and fixes < 40:
			await wait_until(func(): return level.stage != "play" or level.step == "fix", 4000)
			if level.stage != "play":
				break
			await frames(20)
			var v: Card = level.vehicle
			var fx: int = level.fixer
			parked_ok = parked_ok and v.target_pos == level.park_pos(fx) and Players.seat_of(v.target_pos) == fx \
				and level._grabbable().has(v)
			var right: String = level.TRUE_HOME[v.item["kind"]]
			var gate := []
			for g in level.gate_spots():
				if g[0] == right and (gate.is_empty() or g[2] == fx):
					gate = g
			gate_elsewhere = gate_elsewhere and gate[2] != fx
			if gate[2] != fx:
				# Kid fx can't reach across: they slide it to the middle, and the gate's kid takes it from there.
				var mid: Vector2 = level.CENTRE + (v.position - level.CENTRE).normalized() * 160.0
				await carry(v.position, mid)
				await frames(10)
				stayed_ok = stayed_ok and v.target_pos.distance_to(level.clear_spot(mid)) < 2.0 and level.step == "fix"
				passes += 1
			await carry(v.position, gate[1])
			fixes += 1
		check(parked_ok, "%d players, level 3: a vehicle to fix parks by a kid, in their slice, ready to carry" % np)
		check(gate_elsewhere, "%d players, level 3: a vehicle to fix never parks by its own right gate, so it is always handed over" % np)
		check(stayed_ok and passes >= 1, "%d players, level 3: passed through the middle %d times; let go there, it stays" % [np, passes])
		check(level.stage in ["level_done", "done"], "%d players, level 3: the robot learns (%d fixes)" % [np, fixes])
		level.queue_free()
		await frames(2)

	Players.reset()
	print("game 9 team checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
