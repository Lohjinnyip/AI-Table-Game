extends SceneTree
## Check: game 14's random picnics. Part 1 makes many cloths and friend groups per level and checks the rules;
## part 2 plays RUNS whole games (all three levels) with simulated touches, a new random picnic each time.
## Run from the game folder:
##   godot --headless --path . --script res://tests/check_suggest_random.gd
## Exits with code 1 if a check fails.

const MAKE := 300   # cloths made per level in part 1
const RUNS := 50    # whole games played in part 2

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


func serve(kind: String, i: int) -> void:
	for c in level.foods:
		if c.item["kind"] == kind:
			await carry(c, level.mat_pos(i))
			return


func tip(i: int) -> Card:
	await wait_until(func(): return level.mats[i]["tip"] != null, 600)
	return level.mats[i]["tip"]


## Says yes to mat i's next suggestion; returns its kind ("" if none came).
func say_yes(i: int) -> String:
	var c: Card = await tip(i)
	if c == null:
		return ""
	var k: String = c.item["kind"]
	await carry(c, level.mat_pos(i))
	return k


func say_no(i: int) -> String:
	var c: Card = await tip(i)
	if c == null:
		return ""
	var k: String = c.item["kind"]
	await carry(c, BeltLevel.CENTRE + Vector2.from_angle(deg_to_rad(level.MAT_ANGLES[i]) + 0.5) * 40.0)   # handed back to the robot
	return k


func _initialize() -> void:
	var script: GDScript = load("res://scripts/game_suggest.gd")
	var food: Array = Things.SETS["food"]

	# ---------------------------------------------------------------- part 1: the rules of a random picnic
	for n in [1, 2, 3]:
		var size_ok := true
		var unique_ok := true
		var side_ok := true
		var near_ok := true
		var friends_ok := true
		var seen := {}
		for _m in MAKE:
			var e: Array = script.make_edge(n)
			seen[str(e)] = true
			if e.size() != 8 or not e.all(func(k): return k in food):
				size_ok = false
			var u := []
			for k in e:
				if not k in u:
					u.append(k)
			if u.size() != script.UNIQUE[n - 1]:
				unique_ok = false
			for j in e.size():
				if e[j] == e[(j + 1) % e.size()]:
					side_ok = false
			if n == 3:
				var near := false
				for a in u.size():
					for b in range(a + 1, u.size()):
						if -script.alike(u[a], u[b]) < script.NEAR:
							near = true
				if not near:
					near_ok = false
			var fr: Array = script.make_friends(u)
			var pets := {}
			var liked := {}
			var groups := {}
			for d in fr:
				pets[d["pet"]] = true
				if d["pet"] in script.NOT_FRIENDS or not d["pet"] in Things.SETS["pets"]:
					friends_ok = false
				var likes: Array = d["likes"]
				var lu := {}
				for k in likes:
					lu[k] = true
					liked[k] = true
					if not k in u:
						friends_ok = false
				if likes.size() != 3 or lu.size() != 3:
					friends_ok = false
				var key := likes.duplicate()
				key.sort()
				groups[str(key)] = true
			if fr.size() != 4 or pets.size() != 4 or groups.size() != 4 or liked.size() != u.size():
				friends_ok = false
		check(size_ok, "level %d: 8 places, all picnic foods" % n)
		check(unique_ok, "level %d: %d different foods on the cloth" % [n, script.UNIQUE[n - 1]])
		check(side_ok, "level %d: no food next to itself" % n)
		check(near_ok, "level %d: two look-alike foods on the cloth" % n if n == 3 else "level %d: (look-alikes only in level 3)" % n)
		check(friends_ok, "level %d: four different pets, three different favourites each, all from the cloth, every food someone's favourite" % n)
		check(seen.size() > MAKE / 2, "level %d: the cloth changes from run to run (%d different of %d)" % [n, seen.size(), MAKE])

	# ---------------------------------------------------------------- part 2: whole games
	Engine.time_scale = 6.0
	level = script.new()
	var finished := [false]
	level.finished.connect(func(): finished[0] = true)
	root.add_child(level)
	await frames(20)
	var won := 0
	var on_cloth := true
	var friend_tip := true
	var no_moves_on := true
	var cloths := {}
	for run in RUNS:
		if run > 0:
			level.restart()
			await frames(5)
		finished[0] = false
		var ok := true
		# Level 1: one food on a mat, then three yeses.
		cloths[str(level.edge)] = true
		await serve(level.edge[run % 8], 0)
		for y in 3:
			var k := await say_yes(0)
			if k == "":
				ok = false
				break
			if not k in level.edge:
				on_cloth = false
		ok = ok and await wait_until(func(): return level.level_no == 2 and level.stage == "play", 900)
		# Level 2: one food, the robot follows the most alike friend.
		if ok:
			var first: String = level.edge[(run + 3) % 8]
			await serve(first, 1)
			var t: Card = await tip(1)
			var f: int = level.mats[1]["friend"]
			if t == null or f < 0 or not t.item["kind"] in level.friends[f]["likes"]:
				friend_tip = false
			for y in 3:
				var k := await say_yes(1)
				if k == "":
					ok = false
					break
				if not k in level.edge:
					on_cloth = false
			ok = ok and await wait_until(func(): return level.level_no == 3 and level.stage == "play", 900)
		# Level 3: a no first, then three yeses.
		if ok:
			await serve(level.edge[(run + 5) % 8], 2)
			var said := await say_no(2)
			var t2: Card = await tip(2)
			if said == "" or t2 == null or t2.item["kind"] == said:
				no_moves_on = false
			for y in 3:
				var k := await say_yes(2)
				if k == "":
					ok = false
					break
				if not k in level.edge:
					on_cloth = false
			ok = ok and await wait_until(func(): return level.stage == "done", 900)
		if ok:
			won += 1
		else:
			print("   run %d stuck at level %d (%s)" % [run, level.level_no, str(level.edge)])
	check(on_cloth, "every suggestion is a food on the cloth")
	check(friend_tip, "level 2: the robot suggests a favourite of the friend most like your mat")
	check(no_moves_on, "level 3: after a no, the robot suggests something else")
	check(won == RUNS, "all three levels finished in %d of %d random games" % [won, RUNS])
	check(cloths.size() > RUNS / 2, "the cloth was different from game to game (%d different of %d)" % [cloths.size(), RUNS])
	print("game 14 random checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
