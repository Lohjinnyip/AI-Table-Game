extends SceneTree
## Check: game 13, "Make something new", random levels (fixed = false). Run from the game folder:
##   godot --headless --path . --script res://tests/check_make_random.gd
## 50 random levels of each kind: the shelf and wishes follow the rules and every wish can be made from two shelf
## critters; runs differ; later levels are harder. Then a few whole games are played with simulated touches.
## Exits with code 1 if a check fails.

const Make := preload("res://scripts/game_make.gd")
const RUNS := 50
const PLAYS := 3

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


func feed(a: Card, b: Card) -> void:
	var before: int = level.hatches
	await carry(a, level.plate_pos(0))
	await carry(b, level.plate_pos(1))
	await wait_until(func(): return level.hatches > before or level.stage != "play", 600)


func grant() -> bool:
	var pair: Array = level._helpful_pair()
	if pair.is_empty():
		return false
	var before: int = level.granted
	await feed(pair[0], pair[1])
	return level.granted > before or level.stage != "play"


## Can this look be made by feeding the robot two of these shelf looks?
func makeable(w: Array, shelf: Array) -> bool:
	for i in shelf.size():
		for j in range(i + 1, shelf.size()):
			var a: Array = shelf[i]
			var b: Array = shelf[j]
			if w in Make.mixes({"kind": a[0], "paint": a[1], "hat": a[2]}, {"kind": b[0], "paint": b[1], "hat": b[2]}):
				return true
	return false


func _initialize() -> void:
	Engine.time_scale = 4.0

	# 1. The random levels themselves.
	for n in [1, 2, 3]:
		var rules_ok := true
		var makeable_ok := true
		var seen := {}
		var kinds_seen := {}
		var hat_wishes := 0
		for r in RUNS:
			var lv: Dictionary = Make.make_level(n)
			var shelf: Array = lv["shelf"]
			var wishes: Array = lv["wishes"]
			seen[str(shelf)] = true
			var looks_differ := true
			for i in shelf.size():
				kinds_seen[shelf[i][0]] = true
				for j in range(i + 1, shelf.size()):
					if shelf[i] == shelf[j]:
						looks_differ = false
			var ok: bool = shelf.size() == Make.SHELF_SIZE[n - 1] and wishes.size() == Make.WISH_COUNT[n - 1] and looks_differ
			for l in shelf:
				ok = ok and Things.SETS["critters"].has(l[0]) and Make.PAINTS.has(l[1])
				ok = ok and ((l[2] == "none") if n < 3 else (l[2] == "none" or Make.HATS.has(l[2])))
			for k in wishes.size():
				var w: Array = wishes[k]
				ok = ok and not w in shelf and wishes.find(w) == k
				if w[2] != "none":
					hat_wishes += 1
				if not makeable(w, shelf):
					makeable_ok = false
			if n == 3:
				var hats := 0
				for l in shelf:
					if l[2] != "none":
						hats += 1
				ok = ok and hats >= 3
			if not ok:
				rules_ok = false
				print("   level %d: %s / %s" % [n, shelf, wishes])
		check(rules_ok, "level %d: the shelf has %d different critters, %d different wishes, none on the shelf"
			% [n, Make.SHELF_SIZE[n - 1], Make.WISH_COUNT[n - 1]])
		check(makeable_ok, "level %d: every wish is a mix of two critters on the shelf (%d runs)" % [n, RUNS])
		check(seen.size() >= RUNS - 2, "level %d: runs differ (%d different shelves in %d)" % [n, seen.size(), RUNS])
		check(kinds_seen.size() == Things.SETS["critters"].size(), "level %d: all %d critters turn up" % [n, kinds_seen.size()])
		if n == 3:
			check(hat_wishes >= RUNS * 2, "level 3: most wishes need a hat (%d of %d)" % [hat_wishes, RUNS * 4])
	check(Make.WISH_COUNT[0] < Make.WISH_COUNT[1] and Make.WISH_COUNT[1] < Make.WISH_COUNT[2], "more wishes each level: 0, 3, 4")

	# 2. Whole games with random levels, played with touches.
	for play in PLAYS:
		level = Make.new()
		var finished := [false]
		level.finished.connect(func(): finished[0] = true)
		root.add_child(level)
		await frames(30)
		var ok: bool = not level.fixed and level.level_no == 1 and level.shelf.size() == 6
		var a: Card = level.shelf[0]
		var b: Card = level.shelf[1]
		await feed(a, b)
		await feed(level.shelf[2], level.shelf[3])
		ok = ok and await wait_until(func(): return level.level_no == 2 and level.stage == "play", 900)
		ok = ok and level.shelf.size() == 8
		for k in 3:
			ok = ok and await grant()
		ok = ok and await wait_until(func(): return level.level_no == 3 and level.stage == "play", 900)
		ok = ok and level.shelf.size() == 6 and level.lv["wishes"].size() == 4
		for k in 4:
			ok = ok and await grant()
		ok = ok and await wait_until(func(): return level.stage == "done", 900)
		ok = ok and await wait_until(func(): return level.top and level.stage == "play", 6000) and not finished[0]
		ok = ok and level.lv["wishes"].size() == level.WISH_TOP
		check(ok, "random game %d: two hatchings, three wishes, four wishes with hats, then the top stage: six" % (play + 1))
		level.queue_free()
		await frames(3)

	print("game 13 random checks: %s" % ("all passed" if failed == 0 else "%d failed" % failed))
	quit(1 if failed > 0 else 0)
