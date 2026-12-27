extends SceneTree
## Check: game 14 (picnic) with 1 to 4 players (docs/PLAYERS-PLAN.md). Part 1 lays out many random picnics for each
## player count and level and checks where things go: one mat per player in their own slice and upright for them,
## their share of the food plates in their slice, nothing overlapping; with 1 player, the same four mats and plates
## as always. Part 2 plays a whole game for each count with simulated touches, every player taking turns.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_suggest_players.gd
## Exits with code 1 if a check fails. Seeded.

const ROUNDS := 20   # random picnics laid out per count and level in part 1
const PLATE_R := 47.0
const POM := 7.0     # the mat's pom-poms stick out this far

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


func carry(c: Card, to: Vector2) -> void:
	await wait_until(func(): return c.position.distance_to(c.target_pos) < 8.0 and level._grabbable().has(c), 600)
	touch(1, c.position, true)
	drag(1, c.position.lerp(to, 0.5))
	await frames(2)
	drag(1, to)
	await frames(2)
	touch(1, to, false)
	await frames(2)


## Player i puts a food from their own slice (not already on their mat) on their mat.
func serve_own(i: int) -> bool:
	var have: Array = level.kinds_on(i)
	for c in level.foods:
		if Players.seat_of(c.position) == i and not c.item["kind"] in have:
			await carry(c, level.mat_pos(i))
			return true
	return false


func tip(i: int) -> Card:
	await wait_until(func(): return level.mats[i]["tip"] != null, 600)
	return level.mats[i]["tip"]


## Where things are for the current layout; "" when all is well, else what is wrong.
func layout_problem(n: int) -> String:
	var mats: int = level.mats.size()
	if n == 1:
		if level.mat_angles != level.MAT_ANGLES or level.food_angles != level.FOOD_ANGLES or level.friend_angles != level.FRIEND_ANGLES:
			return "1 player: not the usual four mats and plates"
		return ""
	if mats != n:
		return "%d mats for %d players" % [mats, n]
	var share := Players.share(level.FOOD_ANGLES.size())
	var plates: Array = []
	for j in level.food_angles.size():
		plates.append(level.food_pos(j))
	for i in n:
		var m: Vector2 = level.mat_pos(i)
		if Players.seat_of(m) != i:
			return "mat %d is not in its player's slice" % i
		if absf(angle_difference(level.facing(m), Players.facing(i))) > 0.01:
			return "mat %d is not upright for its player" % i
		if Players.seat_of(level.tip_pos(i)) != i:
			return "mat %d's suggestions don't come in its player's slice" % i
		var own := plates.filter(func(p): return Players.seat_of(p) == i).size()
		if own != share[i]:
			return "player %d has %d plates, not %d" % [i, own, share[i]]
		for p in plates:
			if (p as Vector2).distance_to(m) < level.MAT_SIZE + POM + PLATE_R:
				return "a plate touches mat %d" % i
	for a in plates.size():
		if (plates[a] as Vector2).distance_to(BeltLevel.CENTRE) + PLATE_R > BeltLevel.TABLE_R - 20.0:
			return "a plate is off the table"
		for b in range(a + 1, plates.size()):
			if (plates[a] as Vector2).distance_to(plates[b]) < PLATE_R * 2.0:
				return "two plates touch"
	if level.level_no == 2:
		for f in level.friends.size():
			var q: Vector2 = level.friend_pos(f)
			for i in n:
				if q.distance_to(level.mat_pos(i)) < level.MAT_SIZE + POM + level.FRIEND_SIZE:
					return "a friend's blanket touches mat %d" % i
			for p in plates:
				if q.distance_to(p) < level.FRIEND_SIZE + PLATE_R:
					return "a friend's blanket touches a plate"
			for g in range(f + 1, level.friends.size()):
				if q.distance_to(level.friend_pos(g)) < level.FRIEND_SIZE * 2.0:
					return "two friends' blankets touch"
	return ""


func _initialize() -> void:
	seed(1414)
	var script: GDScript = load("res://scripts/game_suggest.gd")

	# ---------------------------------------------------------------- part 1: where things go
	level = script.new()
	root.add_child(level)
	await frames(5)
	for n in [1, 2, 3, 4]:
		Players.setup(n, PI / 2.0)
		for lv in [1, 2, 3]:
			var problem := ""
			for r in ROUNDS:
				level.level_no = lv
				level._start_level(lv)
				problem = layout_problem(n)
				if problem != "":
					break
			check(problem == "", "%d player%s, level %d: %s" % [n, "" if n == 1 else "s", lv,
				problem if problem != "" else "every player has a mat and plates in their own slice, upright, nothing overlapping"])
	level.queue_free()
	await frames(2)

	# ---------------------------------------------------------------- part 2: whole games, every player taking turns
	Engine.time_scale = 6.0
	for n in [1, 2, 3, 4]:
		Players.setup(n, PI / 2.0)
		level = script.new()
		root.add_child(level)
		await frames(10)
		var ok := true
		var why := ""
		for lv in [1, 2, 3]:
			if not ok:
				break
			var kids := mini(n, level.mats.size())
			for i in kids:   # everyone puts something on their mat
				if not await serve_own(i):
					ok = false
					why = "level %d: player %d has no food in their slice to start with" % [lv, i]
			if lv == 3 and ok:   # level 3 needs a "no, thanks" (with 2 to 4 players, one from every mat)
				for i in (range(kids) if n > 1 else [kids - 1]):
					var t: Card = await tip(i)
					if t == null:
						ok = false
						why = "level 3: no suggestion came"
					else:
						await carry(t, BeltLevel.CENTRE + Vector2.from_angle(Players.seats[i]) * 40.0)   # handed back to the robot: no, thanks
			var turn := kids - 1 if lv == 3 and n == 1 else 0
			for y in (6 if n == 1 else kids * level.YES_TO_WIN + 2):
				if not ok or level.stage != "play":
					break
				var i := turn % kids
				var t: Card = await tip(i)
				if t == null:
					ok = false
					why = "level %d: no suggestion came for player %d" % [lv, i]
					break
				if Players.seat_of(t.position) != i:
					ok = false
					why = "level %d: player %d's suggestion is outside their slice" % [lv, i]
					break
				await carry(t, level.mat_pos(i))
				turn += 1
			ok = ok and await wait_until(func(): return level.stage in ["level_done", "done"], 300)
			if not ok and why == "":
				why = "level %d was not won" % lv
			if ok and lv < 3:
				ok = await wait_until(func(): return level.level_no == lv + 1 and level.stage == "play", 900)
				if not ok:
					why = "level %d didn't start" % (lv + 1)
		check(ok, "%d player%s: a whole game can be won, everyone taking turns%s" % [n, "" if n == 1 else "s", "" if ok else " (" + why + ")"])
		level.queue_free()
		await frames(2)
	# ---------------------------------------------------------------- part 3: every kid finishes their part
	# With 2 to 4 players one fast kid can't end the level alone: each mat needs its own yeses (level 3: after its own
	# no), and each seat's light shows whether its part is done.
	for n in [2, 3, 4]:
		Players.setup(n, PI / 2.0)
		level = script.new()
		root.add_child(level)
		await frames(10)
		for lv in [1, 3]:
			level.level_no = lv
			level._start_level(lv)
			await frames(2)
			var alone_ok := true
			if lv == 3:   # seat 0 says no once, then yes
				await serve_own(0)
				var t0: Card = await tip(0)
				await carry(t0, BeltLevel.CENTRE + Vector2.from_angle(Players.seats[0]) * 40.0)
			else:
				await serve_own(0)
			for y in level.YES_TO_WIN + 2:   # seat 0 alone says yes, more than enough times
				var t: Card = await tip(0)
				if t == null or level.stage != "play":
					break
				await carry(t, level.mat_pos(0))
			await frames(10)
			var lights: Array = level.part_lights()
			alone_ok = level.stage == "play" and lights[0] and not lights.slice(1).any(func(x): return x)
			check(alone_ok, "%d players, level %d: one fast kid alone can't end it; only their light is on (%s)" % [n, lv, lights])
			for i in range(1, n):   # now everyone else does their part
				await serve_own(i)
				if lv == 3:
					var tn: Card = await tip(i)
					await carry(tn, BeltLevel.CENTRE + Vector2.from_angle(Players.seats[i]) * 40.0)
				for y in level.YES_TO_WIN:
					var t: Card = await tip(i)
					if t == null or level.stage != "play":
						break
					await carry(t, level.mat_pos(i))
				if i < n - 1:
					check(level.stage == "play", "%d players, level %d: still playing until the last kid is done (after %d)" % [n, lv, i + 1])
			check(await wait_until(func(): return level.stage in ["level_done", "done"], 300),
				"%d players, level %d: when every light is on, the level is won" % [n, lv])
		level.queue_free()
		await frames(2)
	Engine.time_scale = 1.0
	Players.reset()
	print("game 14 players checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
