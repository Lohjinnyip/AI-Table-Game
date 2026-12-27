extends SceneTree
## Check: world 1, "Two cooks", with 1 to 4 players (docs/PLAYERS-PLAN.md). 1 or 2 kids: the two long shelves, top
## and bottom (4 bins each side with 2). 3 or 4 kids: each kid has their own short shelf of bins at their edge, upright
## for them; the cooks, the recipe card, the teaching plate and the bell stay shared in the middle. Nothing overlaps
## (bins, worktops, plates, the robot's memory, the house buttons), and a round can still be won.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_rules_players.gd
## Exits with code 1 if a check fails.

const Rules := preload("res://scripts/level_rules.gd")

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


func wait_until(cond: Callable, max_frames := 2000) -> bool:
	var guard := 0
	while not cond.call() and guard < max_frames:
		guard += 1
		await process_frame
	return cond.call()


## A circle (p, r) and a worktop (the box under a cook) overlap?
func on_worktop(p: Vector2, r: float, at: Vector2) -> bool:
	var q := p - (BeltLevel.CENTRE + at)
	var nearest := Vector2(clampf(q.x, -125.0, 125.0), clampf(q.y, -290.0, 290.0))
	return q.distance_to(nearest) < r


## Where the wooden shelves (shelf_spans, as _draw_shelf draws them: BIN_R plus or minus half the plank width) run over a worktop (its rounded box) or a house button. Returns the angles, rounded.
func shelf_overlaps() -> Array:
	var out := []
	var half := Rules.BIN_SIZE * 2.4 / 2.0 + 5.0
	for s in level.shelf_spans():
		var a: float = s[0]
		while a <= s[1]:
			for k in 5:
				var p: Vector2 = Vector2.from_angle(deg_to_rad(a)) * (level.bin_r - half + k * half / 2.0)
				var hit := false
				if level.many:   # (3 or 4 kids: one round counter in the middle)
					hit = p.length() < Rules.COUNTER_R + 4.0
				else:
					for at in [Rules.RULE_AT, Rules.ROBOT_AT]:
						var q: Vector2 = p - at
						if q.distance_to(Vector2(clampf(q.x, -95.0, 95.0), clampf(q.y, -260.0, 260.0))) < 30.0:
							hit = true
				for h in HomeButton.SPOT_ANGLES:
					if p.distance_to(Vector2.from_angle(h) * HomeButton.SPOT_R) < HomeButton.R:
						hit = true
				if hit and not roundi(a) in out:
					out.append(roundi(a))
			a += 1.0
	return out


func _initialize() -> void:
	Engine.time_scale = 4.0
	BeltLevel.shared_turn = 0.0
	var C := BeltLevel.CENTRE
	for n in [1, 2, 3, 4]:
		Players.setup(n, PI / 2.0)
		level = Rules.new()
		root.add_child(level)
		await frames(10)
		var tag := "%d player%s" % [n, "" if n == 1 else "s"]

		# Layout.
		var spots := []
		for i in level.bin_angles.size():
			spots.append([level.bin_pos(i), Rules.BIN_SIZE, "bin %d" % i])
		for i in Rules.LAYERS:
			spots.append([level.step_pos(i), Rules.STEP_R * level.ks, "step"])
		for side in [true, false]:
			spots.append([level.plate_pos(side), Rules.PLATE_R * level.ks, "plate"])
		spots.append([level.show_pos(), Rules.PLATE_R * level.ks, "teaching plate"])
		spots.append([level.kit(Rules.RULE_AT), 72.0 * level.ks, "rule cook"])
		spots.append([level.robot.position, Robot.BODY_R * level.ks, "robot"])
		for i in Rules.MEMORY_ANGLES.size():
			spots.append([level.memory_pos(i), 34.0 * (0.58 if n >= 3 else 1.0), "memory"])
		spots.append([C, Rules.BELL_R, "bell"])
		for a in HomeButton.SPOT_ANGLES:
			spots.append([C + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R, "house"])
		var clear := true
		for i in spots.size():
			if spots[i][0].distance_to(C) + spots[i][1] > BeltLevel.TABLE_R - 4.0:
				clear = false
				print("   off the table: %s" % spots[i][2])
			for j in range(i + 1, spots.size()):
				if spots[i][0].distance_to(spots[j][0]) < spots[i][1] + spots[j][1] + 4.0:
					clear = false
					print("   overlap: %s and %s" % [spots[i][2], spots[j][2]])
		for i in level.bin_angles.size():
			if level.many:
				if level.bin_pos(i).distance_to(C) - Rules.BIN_SIZE < Rules.COUNTER_R:
					clear = false
					print("   bin %d on the counter" % i)
				continue
			for at in [Rules.RULE_AT, Rules.ROBOT_AT]:
				if on_worktop(level.bin_pos(i), Rules.BIN_SIZE, at):
					clear = false
					print("   bin %d on a worktop" % i)
		if level.many:   # everything shared on the counter (the card's paper too), the bins off it
			var on := true
			for sp in spots:
				if sp[2] in ["step", "plate", "teaching plate", "rule cook", "robot", "memory", "bell"] and sp[0].distance_to(C) + sp[1] > Rules.COUNTER_R - 8.0:
					on = false
					print("   off the counter: %s" % sp[2])
			var mid: Vector2 = (level.step_pos(0) + level.step_pos(Rules.LAYERS - 1)) / 2.0
			for corner in [Vector2(-150, -48), Vector2(150, -48), Vector2(-150, 64), Vector2(150, 64)]:
				if (mid + corner * level.ks).distance_to(C) > Rules.COUNTER_R - 8.0:
					on = false
					print("   the card's paper runs off the counter")
			check(on, "%s: the shared kitchen (cooks, card, plates, memory, bell) all sits on the round counter" % tag)
		check(clear, "%s: nothing overlaps (bins, worktops, plates, memory, house buttons), all on the table" % tag)
		var bad := shelf_overlaps()
		check(bad.is_empty(), "%s: the wooden shelves stay off the worktops and the house buttons %s" % [tag, "" if bad.is_empty() else str(bad)])

		# Whose bins.
		var per := []
		per.resize(n)
		per.fill(0)
		var upright := true
		for i in level.bin_angles.size():
			var p: Vector2 = level.bin_pos(i)
			var s := Players.seat_of(p)
			per[s] += 1
			if n >= 3 and absf(angle_difference(level.facing(p), Players.facing(s))) > deg_to_rad(50.0):
				upright = false
		match n:
			1:
				check(per == [8], "%s: the whole pantry is theirs" % tag)
			2:
				check(per == [4, 4], "%s: a long shelf of 4 bins each, top and bottom" % tag)
			_:
				# "Same corner each": the same shelf at every seat, the same bins at the same places from it.
				var k_each: int = level.bin_angles.size() / n
				var same := per.all(func(k): return k == k_each)
				for s in n:
					for j in k_each:
						var off := angle_difference(Players.seats[s], deg_to_rad(level.bin_angles[s * k_each + j]))
						var off0 := angle_difference(Players.seats[0], deg_to_rad(level.bin_angles[j]))
						if absf(off - off0) > 0.01:
							same = false
				check(same and upright and k_each == (3 if n == 3 else 2),
					"%s: every kid has the same shelf (%d bins) at the same place by their seat, upright for them %s" % [tag, k_each, per])
				var spans: Array = level.shelf_spans()
				check(spans.size() == n and spans.all(func(sp): return is_equal_approx(sp[1] - sp[0], spans[0][1] - spans[0][0])),
					"%s: one shelf each, all the same length" % tag)
				if n == 3:
					check(range(3).all(func(s): return level.pantry[s * 3] == "bread"), "%s: every kid's shelf starts with bread" % tag)

		# Play a round with only the bins (following what the tutorial hand would show), and note whose bins fed it.
		var used := {}
		var guard := 0
		while level.phase != Rules.Phase.DONE and guard < 60:
			guard += 1
			await wait_until(func(): return level.phase != Rules.Phase.COOK and level._flying == 0, 1500)
			if level.phase == Rules.Phase.DONE:
				break
			var mv: Dictionary = level._tutorial_move()
			if mv.has("at"):
				touch(1, mv["at"], true)
				touch(1, mv["at"], false)
				await frames(4)
			elif mv.has("from"):
				used[Players.seat_of(mv["from"])] = true
				touch(1, mv["from"], true)
				await frames(2)
				drag(1, (mv["from"] as Vector2).lerp(mv["to"], 0.5))
				await frames(2)
				drag(1, mv["to"])
				await frames(3)
				touch(1, mv["to"], false)
				await frames(4)
			else:
				await frames(10)
		check(level.phase == Rules.Phase.DONE, "%s: the round can be won (both cooks make a sandwich)" % tag)
		if n >= 3:
			check(used.size() >= 2, "%s: the sandwiches need ingredients from more than one kid's bins" % tag)
		root.remove_child(level)
		level.queue_free()
		await frames(2)
	Players.reset()
	print("world 1 players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
